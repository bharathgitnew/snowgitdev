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
VARIANT_PATH_RE = re.compile(
    r'\bJSONFIELD:(?:"([^"]+)"|([A-Za-z_][A-Za-z0-9_]*))::([A-Za-z0-9_]+(?:\([0-9, ]+\))?)',
    re.IGNORECASE,
)
# JSONFIELD:key used without a trailing ::TYPE cast (e.g. inside TRIM(...)); default to STRING,
# matching Snowflake's implicit variant-to-string behavior in that position.
VARIANT_PATH_NO_CAST_RE = re.compile(
    r'\bJSONFIELD:(?:"([^"]+)"|([A-Za-z_][A-Za-z0-9_]*))(?!::)', re.IGNORECASE
)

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
        path = m.group(1) if m.group(1) is not None else m.group(2)
        sf_type = m.group(3).upper()
        variant_type = SNOWFLAKE_TO_SPARK_TYPE.get(sf_type, sf_type)
        q = QUOTE_PLACEHOLDER
        return f"try_variant_get(JSONFIELD, '$[{q}{path}{q}]', '{variant_type}')"

    sql = VARIANT_PATH_RE.sub(repl, sql)

    def repl_no_cast(m: re.Match) -> str:
        path = m.group(1) if m.group(1) is not None else m.group(2)
        q = QUOTE_PLACEHOLDER
        return f"try_variant_get(JSONFIELD, '$[{q}{path}{q}]', 'STRING')"

    return VARIANT_PATH_NO_CAST_RE.sub(repl_no_cast, sql)


# --- quoted identifiers -------------------------------------------------------
QUOTED_IDENT_RE = re.compile(r'"([A-Za-z_][A-Za-z0-9_$ ]*)"')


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
]


def convert_simple_functions(sql: str) -> str:
    for pattern, repl in FUNCTION_REWRITES:
        sql = pattern.sub(repl, sql)
    return sql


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
}


def convert_date_formats(sql: str) -> str:
    for sf_fmt, db_fmt in DATE_FORMAT_MAP.items():
        sql = sql.replace(f"'{sf_fmt}'", f"'{db_fmt}'")
    return sql


# --- detection of leftover Snowflake-only syntax ------------------------------
FLAG_PATTERNS = {
    "IFF(": re.compile(r"\bIFF\s*\(", re.IGNORECASE),
    "DECODE(": re.compile(r"\bDECODE\s*\(", re.IGNORECASE),
    "NVL2(": re.compile(r"\bNVL2\s*\(", re.IGNORECASE),
    "LISTAGG": re.compile(r"\bLISTAGG\b", re.IGNORECASE),
    "LATERAL FLATTEN": re.compile(r"\bLATERAL\s+FLATTEN\b", re.IGNORECASE),
    "PARSE_JSON": re.compile(r"\bPARSE_JSON\b", re.IGNORECASE),
    "CONVERT_TIMEZONE": re.compile(r"\bCONVERT_TIMEZONE\b", re.IGNORECASE),
    "TO_VARCHAR(": re.compile(r"\bTO_VARCHAR\s*\(", re.IGNORECASE),
    "unmapped ::cast on JSONFIELD": re.compile(r"JSONFIELD[:`\"][^,\n]*::", re.IGNORECASE),
    "unmapped JSONFIELD:": re.compile(r"\bJSONFIELD:", re.IGNORECASE),
    "remaining double-quoted ident": re.compile(r'"[A-Za-z_]'),
    "unmapped date format": re.compile(r"'(?:YYYY|MM|DD)[-/A-Z0-9]*'"),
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
