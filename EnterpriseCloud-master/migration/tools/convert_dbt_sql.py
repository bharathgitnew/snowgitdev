#!/usr/bin/env python3
"""Mechanically translate dbt_tel (Snowflake) model SQL to dbt_databricks (Delta) SQL.

Applies the syntax rules in the EnterpriseCloud migration spec ("How to convert
dbt SQL") to every .SQL/.sql file in an input directory tree, writes the result
(lowercase .sql extension, same relative path) into an output tree, and prints a
per-file report of any Snowflake-only syntax it could not confidently translate
so those files get manual review instead of being silently passed through.

This is a migration-time tool, not production code: it trades a bit of regex
bluntness for the ability to push through thousands of near-identical bronze
models. Every file it touches still needs a human read before being trusted.

Usage:
    python3 convert_dbt_sql.py <input_dir> <output_dir>
"""
import re
import sys
from pathlib import Path

# --- bronze JSON variant extraction -----------------------------------------
# Snowflake: JSONFIELD:Path::TYPE  ->  Databricks native VARIANT:
#   try_variant_get(JSONFIELD, '$.Path', 'TYPE')
# Also handles chained paths (JSONFIELD:fields:Title::STRING, i.e. navigate into
# "fields" then "Title") by matching the whole :seg:seg:... run as one group and
# splitting it out in the replacement function below, rather than trying to
# capture a variable number of repeats directly in the regex.
VARIANT_CHAIN_RE = re.compile(
    r'\bJSONFIELD((?::(?:"[^"]+"|[A-Za-z_][A-Za-z0-9_]*))+)'
    r'(?:::([A-Za-z0-9_]+(?:\([0-9, ]+\))?))?',
    re.IGNORECASE,
)
VARIANT_SEGMENT_RE = re.compile(r'"([^"]+)"|([A-Za-z_][A-Za-z0-9_]*)')

SNOWFLAKE_TO_SPARK_TYPE = {
    "STRING": "STRING",
    "VARCHAR": "STRING",
    "TEXT": "STRING",
    "NUMBER": "DECIMAL(38,9)",
    "FLOAT": "DOUBLE",
    "DOUBLE": "DOUBLE",
    "BOOLEAN": "BOOLEAN",
    "DATE": "DATE",
    "TIMESTAMP": "TIMESTAMP",
    "TIMESTAMP_NTZ": "TIMESTAMP_NTZ",
    "VARIANT": "STRING",
}


QUOTE_PLACEHOLDER = "\x00Q\x00"  # stands in for " so the later identifier-quote pass
                                  # (which runs after this one) can't mangle the JSON
                                  # path literals this function generates


def convert_variant_paths(sql: str) -> str:
    def repl(m: re.Match) -> str:
        chain, sf_type = m.group(1), m.group(2)
        segments = [a or b for a, b in VARIANT_SEGMENT_RE.findall(chain)]
        variant_type = SNOWFLAKE_TO_SPARK_TYPE.get(sf_type.upper(), sf_type.upper()) if sf_type else "STRING"
        q = QUOTE_PLACEHOLDER
        path = "".join(f"[{q}{seg}{q}]" for seg in segments)
        return f"try_variant_get(JSONFIELD, '${path}', '{variant_type}')"

    return VARIANT_CHAIN_RE.sub(repl, sql)


# --- quoted identifiers -------------------------------------------------------
QUOTED_IDENT_RE = re.compile(r'"([A-Za-z_\[][^"\n]{0,80})"')


def convert_quoted_identifiers(sql: str) -> str:
    return QUOTED_IDENT_RE.sub(lambda m: f"`{m.group(1)}`", sql)


# --- type precision stripping -------------------------------------------------
TIMESTAMP_NTZ_PRECISION_RE = re.compile(r"\bTIMESTAMP_NTZ\s*\(\s*\d+\s*\)", re.IGNORECASE)
TIMESTAMP_PRECISION_RE = re.compile(r"\bTIMESTAMP\s*\(\s*\d+\s*\)", re.IGNORECASE)
DATETIME_RE = re.compile(r"\bDATETIME\b", re.IGNORECASE)
FLOAT_TYPE_RE = re.compile(r"\bFLOAT\b", re.IGNORECASE)


def convert_types(sql: str) -> str:
    sql = TIMESTAMP_NTZ_PRECISION_RE.sub("TIMESTAMP_NTZ", sql)
    sql = TIMESTAMP_PRECISION_RE.sub("TIMESTAMP", sql)
    sql = DATETIME_RE.sub("TIMESTAMP", sql)
    sql = FLOAT_TYPE_RE.sub("DOUBLE", sql)
    return sql


# --- simple function rewrites -------------------------------------------------
FUNCTION_REWRITES = [
    (re.compile(r"\bZEROIFNULL\s*\(", re.IGNORECASE), "coalesce("),  # 2nd arg ,0) added separately
    (re.compile(r"\bTRY_TO_NUMBER\b", re.IGNORECASE), "try_to_number"),
    (re.compile(r"\bTRY_TO_DATE\b", re.IGNORECASE), "try_to_date"),
    (re.compile(r"\bREGEXP_SUBSTR\b", re.IGNORECASE), "regexp_extract"),
    (re.compile(r"\bSPLIT_PART\b", re.IGNORECASE), "split_part"),
    # IFF(cond, a, b) and Databricks if(cond, a, b) are the same 3-arg signature:
    # a straight rename, no restructuring needed.
    (re.compile(r"\bIFF\s*\(", re.IGNORECASE), "if("),
    # CONVERT_TIMEZONE's 2-arg (target_tz, ts) and 3-arg (source_tz, target_tz, ts)
    # forms match Databricks' convert_timezone exactly: a straight rename.
    (re.compile(r"\bCONVERT_TIMEZONE\s*\(", re.IGNORECASE), "convert_timezone("),
]


def convert_simple_functions(sql: str) -> str:
    for pattern, repl in FUNCTION_REWRITES:
        sql = pattern.sub(repl, sql)
    return sql


# --- paren/string-aware call parsing (needed for DECODE, LISTAGG, TO_VARCHAR) -
def find_matching_paren(sql: str, open_idx: int) -> int:
    """Given the index of an opening '(', return the index just past its matching ')'."""
    depth = 1
    i = open_idx + 1
    in_string = False
    while i < len(sql) and depth > 0:
        c = sql[i]
        if in_string:
            if c == "'":
                if sql[i : i + 2] == "''":
                    i += 2
                    continue
                in_string = False
        elif c == "'":
            in_string = True
        elif c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
        i += 1
    return i  # one past the matching ')'


def split_top_level_args(argstr: str) -> list[str]:
    """Split a function's argument text on top-level commas (not inside nested
    parens or string literals)."""
    args: list[str] = []
    depth = 0
    in_string = False
    start = 0
    i = 0
    while i < len(argstr):
        c = argstr[i]
        if in_string:
            if c == "'":
                if argstr[i : i + 2] == "''":
                    i += 2
                    continue
                in_string = False
        elif c == "'":
            in_string = True
        elif c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
        elif c == "," and depth == 0:
            args.append(argstr[start:i])
            start = i + 1
        i += 1
    args.append(argstr[start:])
    return [a.strip() for a in args]


def rewrite_calls(sql: str, name: str, rewriter) -> str:
    """Find every top-level call to `name(` (case-insensitive, word boundary) and
    replace it with rewriter(args_list, full_call_text) -> replacement text, or
    None to leave it untouched (e.g. a shape the rewriter doesn't recognize)."""
    pattern = re.compile(r"\b" + name + r"\s*\(", re.IGNORECASE)
    out = []
    i = 0
    while True:
        m = pattern.search(sql, i)
        if not m:
            out.append(sql[i:])
            break
        open_idx = m.end() - 1
        close_idx = find_matching_paren(sql, open_idx)  # one past ')'
        argstr = sql[open_idx + 1 : close_idx - 1]
        full_call = sql[m.start() : close_idx]
        args = split_top_level_args(argstr) if argstr.strip() else []
        replacement = rewriter(args, full_call)
        out.append(sql[i : m.start()])
        out.append(replacement if replacement is not None else full_call)
        i = close_idx
    return "".join(out)


# --- DECODE(expr, v1, r1, v2, r2, ..., [default]) -> CASE expr WHEN v1 THEN r1 ... END
def decode_rewriter(args: list[str], full_call: str) -> str | None:
    if len(args) < 3:
        return None
    expr = args[0]
    pairs = args[1:]
    has_default = len(pairs) % 2 == 1
    default = pairs[-1] if has_default else None
    pairs = pairs[:-1] if has_default else pairs
    clauses = " ".join(f"WHEN {expr} = {v} THEN {r}" for v, r in zip(pairs[0::2], pairs[1::2]))
    tail = f" ELSE {default}" if has_default else ""
    return f"CASE {clauses}{tail} END"


# --- LISTAGG([DISTINCT] expr[, delim]) [WITHIN GROUP (ORDER BY order_expr)] ---
WITHIN_GROUP_RE = re.compile(r"\s*WITHIN\s+GROUP\s*\(", re.IGNORECASE)
ORDER_BY_RE = re.compile(r"ORDER\s+BY\s+", re.IGNORECASE)
OVER_RE = re.compile(r"\s*OVER\s*\(", re.IGNORECASE)


def listagg_rewriter_factory(sql_getter):
    """LISTAGG needs to look past its own closing paren for WITHIN GROUP/OVER, which
    rewrite_calls' generic per-call model doesn't expose -- handled as a dedicated
    pass below instead of via rewrite_calls."""


def convert_listagg(sql: str) -> str:
    pattern = re.compile(r"\bLISTAGG\s*\(", re.IGNORECASE)
    out = []
    i = 0
    while True:
        m = pattern.search(sql, i)
        if not m:
            out.append(sql[i:])
            break
        open_idx = m.end() - 1
        close_idx = find_matching_paren(sql, open_idx)  # one past LISTAGG(...)'s ')'
        argstr = sql[open_idx + 1 : close_idx - 1]

        distinct = False
        a = argstr.strip()
        if re.match(r"(?i)^DISTINCT\s+", a):
            distinct = True
            a = re.sub(r"(?i)^DISTINCT\s+", "", a, count=1)
        args = split_top_level_args(a)
        expr = args[0].strip()
        delim = args[1].strip() if len(args) > 1 else "''"

        rest = sql[close_idx:]
        order_expr = None
        after = close_idx
        wg = WITHIN_GROUP_RE.match(rest)
        if wg:
            wg_open = close_idx + wg.end() - 1
            wg_close = find_matching_paren(sql, wg_open)
            inner = sql[wg_open + 1 : wg_close - 1]
            ob = ORDER_BY_RE.search(inner)
            if ob:
                order_expr = inner[ob.end():].strip()
                # strip a single trailing ASC (DESC flagged for manual, not auto-converted)
                order_expr = re.sub(r"(?i)\s+ASC\s*$", "", order_expr).strip()
            after = wg_close

        over_clause = None
        rest2 = sql[after:]
        ov = OVER_RE.match(rest2)
        if ov:
            ov_open = after + ov.end() - 1
            ov_close = find_matching_paren(sql, ov_open)
            over_clause = sql[after:ov_close].strip()
            after = ov_close

        order_is_desc = order_expr is not None and re.search(r"(?i)\bDESC\b", order_expr)
        ambiguous_distinct_order = (
            distinct and order_expr is not None
            and order_expr.strip().upper() != expr.strip().upper()
        )

        if order_is_desc or ambiguous_distinct_order:
            # Not safely mechanical (DESC needs a custom comparator; DISTINCT +
            # ORDER BY a different column is ambiguous) -- leave untouched so
            # flag_remaining_issues still catches it for manual review.
            out.append(sql[i:close_idx])
            i = close_idx
            continue

        if order_expr is None:
            agg = f"collect_set({expr})" if distinct else f"collect_list({expr})"
            if over_clause:
                agg += f" {over_clause}"
            if distinct:
                replacement = f"array_join({agg}, {delim})"
            else:
                replacement = f"array_join({agg}, {delim})"
        else:
            if distinct:
                # order_expr == expr here (checked above) -> dedupe then sort ascending
                agg = f"collect_set({expr})"
                if over_clause:
                    agg += f" {over_clause}"
                replacement = f"array_join(array_sort({agg}), {delim})"
            else:
                agg = f"collect_list(struct({order_expr} AS ord, {expr} AS val))"
                if over_clause:
                    agg += f" {over_clause}"
                replacement = (
                    f"array_join(transform(array_sort({agg}), s -> s.val), {delim})"
                )

        out.append(sql[i:m.start()])
        out.append(replacement)
        i = after
    return "".join(out)


def convert_decode(sql: str) -> str:
    return rewrite_calls(sql, "DECODE", decode_rewriter)


# --- TO_VARCHAR(expr[, format]) -> date_format(expr, fmt) or CAST(expr AS STRING)
def to_varchar_rewriter(args: list[str], full_call: str) -> str | None:
    if len(args) == 1:
        return f"CAST({args[0]} AS STRING)"
    if len(args) == 2:
        fmt_arg = args[1].strip()
        m = re.match(r"^'(.+)'$", fmt_arg, re.DOTALL)
        if m and m.group(1).upper() in DATE_FORMAT_MAP:
            db_fmt = DATE_FORMAT_MAP[m.group(1).upper()]
            return f"date_format({args[0]}, '{db_fmt}')"
    return None  # unrecognized shape -- leave flagged for manual review


def convert_to_varchar(sql: str) -> str:
    return rewrite_calls(sql, "TO_VARCHAR", to_varchar_rewriter)


# --- DATEDIFF('unit', start, end) -> datediff(unit, start, end) -------------
# Databricks' 3-arg datediff requires a bare, singular, unquoted unit keyword
# (day/hour/minute/...), unlike Snowflake which accepts a quoted and/or plural
# unit string. A bare unit already matching that shape is left untouched.
DATEDIFF_UNIT_SINGULAR = {
    "year", "quarter", "month", "week", "day", "hour", "minute", "second",
    "millisecond", "microsecond",
}


def datediff_rewriter(args: list[str], full_call: str) -> str | None:
    if len(args) != 3:
        return None
    unit_arg = args[0].strip()
    m = re.match(r"^'([A-Za-z]+)'$", unit_arg)
    if not m:
        return None
    unit = m.group(1).lower()
    if unit not in DATEDIFF_UNIT_SINGULAR and unit.rstrip("s") in DATEDIFF_UNIT_SINGULAR:
        unit = unit.rstrip("s")
    if unit not in DATEDIFF_UNIT_SINGULAR:
        return None  # unrecognized unit -- leave flagged for manual review
    return f"datediff({unit}, {args[1]}, {args[2]})"


def convert_datediff(sql: str) -> str:
    return rewrite_calls(sql, "DATEDIFF", datediff_rewriter)


def convert_zeroifnull_args(sql: str) -> str:
    """coalesce(x) from ZEROIFNULL(x) needs a second ', 0' argument."""
    out = []
    i = 0
    marker = "coalesce("
    while True:
        idx = sql.find(marker, i)
        if idx == -1:
            out.append(sql[i:])
            break
        out.append(sql[i:idx + len(marker)])
        depth = 1
        j = idx + len(marker)
        start = j
        while j < len(sql) and depth > 0:
            if sql[j] == "(":
                depth += 1
            elif sql[j] == ")":
                depth -= 1
            j += 1
        inner = sql[start:j - 1]
        out.append(f"{inner}, 0)")
        i = j
    return "".join(out)


# --- date format strings (Snowflake -> Java/Databricks pattern letters) ------
DATE_FORMAT_MAP = {
    "YYYYMMDD": "yyyyMMdd",
    "YYYY-MM-DD": "yyyy-MM-dd",
    "MM/DD/YYYY": "MM/dd/yyyy",
    "YYYY/MM/DD": "yyyy/MM/dd",
    "DD-MM-YYYY": "dd-MM-yyyy",
    "YYYYMMDDHH24MISS": "yyyyMMddHHmmss",
    "DD/MM/YYYY": "dd/MM/yyyy",
    "MMDDYY": "MMddyy",
    "YYYY-MM": "yyyy-MM",
    "YYYY/MM": "yyyy/MM",
    "YYYYMMDD-HH24MISS": "yyyyMMdd-HHmmss",
    "YYYY MMMM": "yyyy MMMM",
}


def convert_date_formats(sql: str) -> str:
    for sf_fmt, db_fmt in DATE_FORMAT_MAP.items():
        sql = sql.replace(f"'{sf_fmt}'", f"'{db_fmt}'")
    return sql


# --- detection of leftover Snowflake-only syntax ------------------------------
FLAG_PATTERNS = {
    "DECODE(": re.compile(r"\bDECODE\s*\(", re.IGNORECASE),
    "NVL2(": re.compile(r"\bNVL2\s*\(", re.IGNORECASE),
    "LISTAGG": re.compile(r"\bLISTAGG\b", re.IGNORECASE),
    "LATERAL FLATTEN": re.compile(r"\bLATERAL\s+FLATTEN\b", re.IGNORECASE),
    "PARSE_JSON": re.compile(r"\bPARSE_JSON\b", re.IGNORECASE),
    "TO_VARCHAR(": re.compile(r"\bTO_VARCHAR\s*\(", re.IGNORECASE),
    "unmapped ::cast on JSONFIELD": re.compile(r"JSONFIELD[:`\"][^,\n]*::", re.IGNORECASE),
    "unmapped JSONFIELD:": re.compile(r"\bJSONFIELD:", re.IGNORECASE),
    "remaining double-quoted ident": re.compile(r'"[A-Za-z_]'),
    # Requires >=3 more chars after the YYYY/MM/DD prefix, so bare date-part
    # literals (DATEADD('DD', ...)) and incidental strings (Incoterms 'DDP')
    # don't false-positive.
    "unmapped date format": re.compile(r"'(?:YYYY|MM|DD)[-/A-Z0-9]{3,}'"),
    "unmapped DATEDIFF unit": re.compile(r"\bDATEDIFF\s*\(\s*'", re.IGNORECASE),
}


def flag_remaining_issues(sql: str) -> list[str]:
    return [name for name, pattern in FLAG_PATTERNS.items() if pattern.search(sql)]


JINJA_BLOCK_RE = re.compile(r"\{\{.*?\}\}|\{%.*?%\}", re.DOTALL)


def mask_jinja(sql: str) -> tuple[str, list[str]]:
    """Jinja expressions/statements (e.g. {{ source("X", "Y") }}) use Jinja string
    quoting, not SQL identifier quoting -- none of the SQL-dialect regexes below
    should ever touch what's inside {{ }} / {% %}. Swap each block out for an
    opaque placeholder, to be restored verbatim once the SQL-level passes are done."""
    blocks: list[str] = []

    def stash(m: re.Match) -> str:
        blocks.append(m.group(0))
        return f"\x00J{len(blocks) - 1}\x00"

    return JINJA_BLOCK_RE.sub(stash, sql), blocks


def unmask_jinja(sql: str, blocks: list[str]) -> str:
    for i, block in enumerate(blocks):
        sql = sql.replace(f"\x00J{i}\x00", block)
    return sql


def convert_sql(sql: str) -> tuple[str, list[str]]:
    """Returns (converted SQL, jinja_blocks) with Jinja blocks and QUOTE_PLACEHOLDER
    still masked out, so callers can run flag_remaining_issues on a string that
    only contains real SQL-level content before finalize_sql() restores both."""
    sql, jinja_blocks = mask_jinja(sql)
    sql = convert_variant_paths(sql)
    sql = convert_types(sql)
    sql = convert_simple_functions(sql)
    sql = convert_zeroifnull_args(sql)
    sql = convert_decode(sql)
    sql = convert_to_varchar(sql)
    sql = convert_datediff(sql)
    sql = convert_listagg(sql)
    sql = convert_date_formats(sql)
    sql = convert_quoted_identifiers(sql)
    return sql, jinja_blocks


def finalize_sql(sql: str, jinja_blocks: list[str]) -> str:
    sql = unmask_jinja(sql, jinja_blocks)
    return sql.replace(QUOTE_PLACEHOLDER, '"')


def main(argv: list[str]) -> int:
    if len(argv) != 3:
        print(__doc__)
        return 2
    input_dir, output_dir = Path(argv[1]), Path(argv[2])
    files = sorted(list(input_dir.rglob("*.SQL")) + list(input_dir.rglob("*.sql")))
    if not files:
        print(f"No .SQL/.sql files found under {input_dir}")
        return 1

    flagged_files = []
    for src in files:
        rel = src.relative_to(input_dir)
        dest = output_dir / rel.with_suffix(".sql")
        dest.parent.mkdir(parents=True, exist_ok=True)
        original = src.read_text()
        converted, jinja_blocks = convert_sql(original)
        issues = flag_remaining_issues(converted)
        if issues:
            flagged_files.append((rel, issues))
        dest.write_text(finalize_sql(converted, jinja_blocks))

    print(f"Converted {len(files)} files -> {output_dir}")
    if flagged_files:
        print(f"\n{len(flagged_files)} file(s) need manual review:")
        for rel, issues in flagged_files:
            print(f"  {rel}: {', '.join(issues)}")
    else:
        print("No remaining flagged Snowflake-only syntax detected.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
