"""Local-engine compatibility shims for running real, dbt-compiled
dbt_databricks model SQL against open-source Apache Spark + Delta instead of
a real Databricks SQL warehouse.

This is test-harness-only code (see migration/TESTING_REPORT.md /
local_test/README.md) -- it is never loaded by the production dbt project
and takes no Databricks workspace action. It exists because three things
domain 1's models use are Databricks-proprietary and have no equivalent in
open-source Spark 3.5 (confirmed empirically, not assumed):

  - `try_variant_get(col, path, type)` / the VARIANT type itself
  - `try_to_date(x[, fmt])`
  - `try_to_number(x)`
  - the `expr::TYPE` postfix cast operator (Spark's SQL parser rejects it
    outright, PARSE_SYNTAX_ERROR, with or without ANSI mode)
  - the `QUALIFY` clause (Spark's SQL parser rejects it outright,
    PARSE_SYNTAX_ERROR -- this is a Databricks SQL / Snowflake extension
    that was never upstreamed into Apache Spark; CLAUDE.md's own conversion
    note "QUALIFY is supported as is" is true for real Databricks SQL but
    confirmed false for open-source Spark 3.5)
  - the quoted-string form of dateadd/datediff's unit argument
    (`dateadd('day', -1, x)`, the form CLAUDE.md's own conversion rule and
    every model in this project use) -- Spark's native dateadd/datediff
    require the unit as an unquoted keyword (DAY, not 'day') and raise
    INVALID_PARAMETER_VALUE.DATETIME_UNIT otherwise; real Databricks SQL
    accepts both forms.

Everything else domain 1's models use (date_format, try_cast,
from_utc_timestamp, coalesce, regexp_replace, lpad, window functions,
3-level catalog.schema.table addressing via the `spark_catalog` catalog)
is native to open-source Spark 3.5 and was NOT shimmed -- it runs exactly
as compiled.
"""
import json
import re
from datetime import datetime, date

# --------------------------------------------------------------------------- #
# ::TYPE cast rewriter -- applied to compiled SQL text before it's sent to
# Spark. Spark has no `::` operator at all; rewrite to CAST(... AS ...).
# --------------------------------------------------------------------------- #

_DOUBLE_COLON = re.compile(r"::\s*([A-Za-z_][A-Za-z0-9_]*)")


def _find_matching_open_paren(sql: str, close_idx: int) -> int:
    """Given the index of a ')' , return the index of its matching '('."""
    depth = 0
    i = close_idx
    while i >= 0:
        if sql[i] == ")":
            depth += 1
        elif sql[i] == "(":
            depth -= 1
            if depth == 0:
                return i
        i -= 1
    raise ValueError("unbalanced parens before ::cast")


_IDENT_CHAR = re.compile(r"[A-Za-z0-9_.`]")


def rewrite_double_colon_casts(sql: str) -> str:
    """Rewrite every `operand::TYPE` to `CAST(operand AS TYPE)`.

    Handles both forms domain 1 uses: a bare/dotted identifier
    (`_FILEDATE::STRING`) and a parenthesized expression
    (`MAX(RUN_TIME)::STRING`). Repeated until no `::` casts remain, since
    rewriting shifts string offsets.
    """
    while True:
        m = _DOUBLE_COLON.search(sql)
        if not m:
            return sql
        type_name = m.group(1)
        before = sql[: m.start()]
        operand_end = len(before)
        if before.rstrip().endswith(")"):
            close_idx = before.rindex(")")
            open_idx = _find_matching_open_paren(before, close_idx)
            # Include a function name immediately before the '(', e.g. the
            # "MAX" in "MAX(RUN_TIME)::STRING" -- otherwise only the
            # argument list would be wrapped, leaving a dangling "MAX".
            name_start = open_idx
            while name_start > 0 and _IDENT_CHAR.match(before[name_start - 1]):
                name_start -= 1
            operand = before[name_start : close_idx + 1]
            prefix = before[:name_start]
        else:
            j = len(before)
            while j > 0 and _IDENT_CHAR.match(before[j - 1]):
                j -= 1
            operand = before[j:]
            prefix = before[:j]
        sql = f"{prefix}CAST({operand} AS {type_name}){sql[m.end():]}"


# --------------------------------------------------------------------------- #
# UDFs for the Databricks-only functions domain 1's models call.
# --------------------------------------------------------------------------- #

def _resolve_json_path(obj, path: str):
    """Minimal JSONPath subset: `$["key"]`, `$.key`, and chains of either,
    which is everything domain 1's try_variant_get calls use."""
    tokens = re.findall(r'\["([^"]+)"\]|\.([A-Za-z0-9_]+)', path)
    cur = obj
    for bracket_key, dot_key in tokens:
        key = bracket_key or dot_key
        if not isinstance(cur, dict) or key not in cur:
            return None
        cur = cur[key]
    return cur


def try_variant_get_fn(json_str, path, type_str):
    if json_str is None or path is None:
        return None
    try:
        obj = json.loads(json_str)
    except (TypeError, ValueError, json.JSONDecodeError):
        return None
    value = _resolve_json_path(obj, path)
    if value is None:
        return None
    type_str = (type_str or "STRING").upper()
    try:
        if type_str == "STRING":
            return value if isinstance(value, str) else json.dumps(value)
        if type_str in ("INT", "INTEGER", "BIGINT"):
            return int(value)
        if type_str in ("DOUBLE", "FLOAT", "DECIMAL"):
            return float(value)
        if type_str == "BOOLEAN":
            return bool(value)
        return str(value)
    except (TypeError, ValueError):
        return None


_DATE_TOKEN_MAP = [
    ("yyyy", "%Y"), ("MM", "%m"), ("dd", "%d"),
    ("HH", "%H"), ("mm", "%M"), ("ss", "%S"),
]


def _databricks_fmt_to_strptime(fmt: str) -> str:
    out = fmt
    for token, py_token in _DATE_TOKEN_MAP:
        out = out.replace(token, py_token)
    return out


def try_to_date_fn(value, fmt=None):
    if value is None:
        return None
    value = str(value)
    candidate_formats = [_databricks_fmt_to_strptime(fmt)] if fmt else [
        "%Y-%m-%d", "%Y%m%d", "%m/%d/%Y",
    ]
    for py_fmt in candidate_formats:
        try:
            return datetime.strptime(value, py_fmt).date()
        except (ValueError, TypeError):
            continue
    return None


def try_to_number_fn(value):
    if value is None:
        return None
    try:
        return float(str(value).strip())
    except (TypeError, ValueError):
        return None


def register_udfs(spark):
    from pyspark.sql.types import StringType, DateType, DoubleType

    spark.udf.register("try_variant_get", try_variant_get_fn, StringType())
    spark.udf.register("try_to_date_1arg", lambda v: try_to_date_fn(v), DateType())
    spark.udf.register("try_to_date_2arg", lambda v, f: try_to_date_fn(v, f), DateType())
    spark.udf.register("try_to_number", try_to_number_fn, DoubleType())


# --------------------------------------------------------------------------- #
# QUALIFY rewriter -- Apache Spark's open-source SQL parser has no QUALIFY
# clause at all (confirmed empirically: PARSE_SYNTAX_ERROR, with or without
# ANSI mode). Databricks SQL and Snowflake both support it
# (CLAUDE.md: "QUALIFY is supported as is"), and it's used pervasively
# across the project for ROW_NUMBER()-based dedup, so this is a general
# rewriter, not a one-off text edit: `<select-body> QUALIFY <cond>` becomes
# a 3-level nest --
#   SELECT * FROM (
#       SELECT *, <window-expr> AS __qualify_expr
#       FROM (<select-body>) __qualify_base
#   ) __qualify_src WHERE __qualify_expr <op> <value>
# Window functions aren't allowed directly in a WHERE clause, so the window
# expression has to be hoisted into a SELECT list -- but hoisting it into
# the SAME select list as <select-body> (a 2-level nest) breaks when the
# window expression's PARTITION BY / ORDER BY reference a sibling alias
# from that same list (confirmed empirically: Spark rejects that as
# UNSUPPORTED_FEATURE.LATERAL_COLUMN_ALIAS_IN_WINDOW, a narrower restriction
# than its general lateral-alias support). The extra nesting level sidesteps
# that: by the time the window expression runs, DATBI etc. are genuine
# output columns of the `__qualify_base` subquery, not lateral aliases of
# the same SELECT list.
# --------------------------------------------------------------------------- #

_QUALIFY_KW = re.compile(r"(?i)\bQUALIFY\b")
_CMP_OPS = ["<=", ">=", "!=", "<>", "=", "<", ">"]


def _enclosing_scope(sql: str, pos: int):
    """Return (open_idx, close_idx) of the nearest enclosing parens around
    `pos` -- open_idx is -1 if `pos` is at the top level (no enclosing
    paren), close_idx is len(sql) if the scope runs to the end."""
    depth = 0
    open_idx = -1
    i = pos - 1
    while i >= 0:
        c = sql[i]
        if c == ")":
            depth += 1
        elif c == "(":
            if depth == 0:
                open_idx = i
                break
            depth -= 1
        i -= 1

    depth = 0
    close_idx = len(sql)
    k = pos
    while k < len(sql):
        c = sql[k]
        if c == "(":
            depth += 1
        elif c == ")":
            if depth == 0:
                close_idx = k
                break
            depth -= 1
        k += 1
    return open_idx, close_idx


def _split_qualify_condition(condition: str):
    """Split `<window-expr> <op> <value>` at the top-level (paren-depth 0)
    comparison operator, longest operators first so `<=` isn't split into
    `<` and `=`."""
    depth = 0
    i = 0
    while i < len(condition):
        c = condition[i]
        if c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
        elif depth == 0:
            for op in _CMP_OPS:
                if condition[i : i + len(op)] == op:
                    return condition[:i].strip(), condition[i:]
        i += 1
    raise ValueError(f"no top-level comparison operator found in QUALIFY condition: {condition!r}")


_WINDOW_KEYWORDS = {
    "partition", "by", "order", "asc", "desc", "over", "nulls", "first",
    "last", "rows", "range", "between", "unbounded", "preceding",
    "following", "current", "row", "and", "or", "not",
}
_SELECT_KW = re.compile(r"(?i)\bSELECT\b")
_FROM_KW = re.compile(r"(?i)\bFROM\b")
_AS_ALIAS = re.compile(r"(?i)\bAS\s+`?([A-Za-z_][A-Za-z0-9_]*)`?\s*$")
_IDENT = re.compile(r"[A-Za-z_][A-Za-z0-9_]*")


def _split_top_level(text: str, sep: str = ","):
    """Split `text` on `sep` at paren-depth 0 only."""
    parts, depth, start = [], 0, 0
    for i, c in enumerate(text):
        if c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
        elif c == sep and depth == 0:
            parts.append(text[start:i])
            start = i + 1
    parts.append(text[start:])
    return parts


def _select_list_span(inner_body: str):
    """Return (select_list_text, from_match) for the top-level SELECT ...
    FROM of `inner_body`."""
    select_m = None
    depth = 0
    for sm in _SELECT_KW.finditer(inner_body):
        segment = inner_body[: sm.start()]
        if segment.count("(") - segment.count(")") == 0:
            select_m = sm
            break
    if select_m is None:
        raise ValueError("could not find a top-level SELECT in QUALIFY's select-body")

    from_match = None
    for fm in _FROM_KW.finditer(inner_body):
        segment = inner_body[: fm.start()]
        if segment.count("(") - segment.count(")") == 0:
            from_match = fm
            break
    if from_match is None:
        raise ValueError("could not find a top-level FROM in QUALIFY's select-body")

    return inner_body[select_m.end() : from_match.start()], from_match


def _produced_names(select_list: str) -> set:
    """Output column names (lowercased) a select list produces, best-effort:
    an explicit `AS name`, else the last dotted segment of a bare column
    reference."""
    names = set()
    for item in _split_top_level(select_list):
        item = item.strip()
        if not item:
            continue
        m = _AS_ALIAS.search(item)
        if m:
            names.add(m.group(1).lower())
            continue
        # Bare passthrough column, e.g. `_FILEDATE` or `t._FILEDATE` -- only
        # treat it as a name if it's a single identifier (no call, no
        # operator), so a computed expression with no alias doesn't get
        # mistaken for a column name.
        if re.fullmatch(r"[A-Za-z_][A-Za-z0-9_.]*", item):
            names.add(item.rsplit(".", 1)[-1].lower())
    return names


def _referenced_identifiers(expr: str) -> list:
    """Identifier-like tokens in a window expression that look like column
    references rather than function calls or window-clause keywords."""
    out, seen = [], set()
    for m in _IDENT.finditer(expr):
        tok = m.group(0)
        tail = expr[m.end() :].lstrip()
        if tail.startswith("("):
            continue  # function call, e.g. ROW_NUMBER(, MAX(
        if tok.lower() in _WINDOW_KEYWORDS:
            continue
        low = tok.lower()
        if low not in seen:
            seen.add(low)
            out.append(tok)
    return out


def rewrite_qualify(sql: str) -> str:
    while True:
        m = _QUALIFY_KW.search(sql)
        if not m:
            return sql
        open_idx, close_idx = _enclosing_scope(sql, m.start())
        inner_body = sql[open_idx + 1 : m.start()] if open_idx >= 0 else sql[:m.start()]
        condition = sql[m.end() : close_idx]
        window_expr, cmp_tail = _split_qualify_condition(condition)

        # QUALIFY, like WHERE/HAVING, has visibility into every column of
        # its FROM clause, not just the ones named in the SELECT list --
        # confirmed necessary here: this model's QUALIFY ORDER BY references
        # `_UPLOADDATE`, a raw source column the SELECT list never projects
        # under any name. __qualify_base must expose it too, or the window
        # expression (now evaluated one level up, see module docstring)
        # can't resolve it. Added as a plain passthrough, only for names the
        # select list doesn't already produce, to avoid duplicate-column
        # ambiguity errors later when that name is referenced by itself.
        select_list, from_match = _select_list_span(inner_body)
        produced = _produced_names(select_list)
        missing = [ident for ident in _referenced_identifiers(window_expr) if ident.lower() not in produced]
        if missing:
            inner_body = (
                inner_body[: from_match.start()].rstrip()
                + "\n,\n" + ",\n".join(missing) + "\n    "
                + inner_body[from_match.start() :]
            )

        replacement = (
            "(SELECT * FROM (\n"
            f"SELECT *, {window_expr} AS __qualify_expr\n"
            f"FROM ({inner_body}) __qualify_base\n"
            f") __qualify_src WHERE __qualify_expr{cmp_tail})"
        )

        replace_start = open_idx if open_idx >= 0 else 0
        replace_end = close_idx + 1 if close_idx < len(sql) else close_idx
        sql = sql[:replace_start] + replacement + sql[replace_end:]


_QUOTED_DATE_UNIT = re.compile(r"\b(dateadd|datediff)\(\s*'([A-Za-z]+)'\s*,", re.IGNORECASE)


def rewrite_quoted_date_units(sql: str) -> str:
    """dateadd/datediff's unit argument is written as a quoted string
    literal throughout this project (CLAUDE.md: "DATEADD(part, n, d) ->
    dateadd(part, n, d)"), which real Databricks SQL accepts -- confirmed
    empirically that open-source Spark's dateadd/datediff do NOT: it raises
    INVALID_PARAMETER_VALUE.DATETIME_UNIT unless the unit is an unquoted
    keyword (DAY, not 'day'). Local-engine-only text fix: drop the quotes."""
    return _QUOTED_DATE_UNIT.sub(lambda m: f"{m.group(1)}({m.group(2)},", sql)


def adapt_sql_for_local_spark(sql: str) -> str:
    """Apply every local-engine rewrite needed to run real compiled
    dbt_databricks SQL text against open-source Spark."""
    sql = rewrite_double_colon_casts(sql)
    sql = rewrite_qualify(sql)
    sql = rewrite_quoted_date_units(sql)
    # try_to_date has both a 1-arg and 2-arg form in real usage; Spark UDFs
    # are fixed-arity, so dispatch at the text level.
    sql = re.sub(r"\btry_to_date\(([^,()]+)\)", r"try_to_date_1arg(\1)", sql)
    sql = re.sub(r"\btry_to_date\(([^,()]+),\s*'([^']*)'\)", r"try_to_date_2arg(\1, '\2')", sql)
    return sql
