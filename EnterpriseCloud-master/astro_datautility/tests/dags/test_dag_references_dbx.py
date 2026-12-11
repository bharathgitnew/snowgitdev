"""Static reference checks for every DAG in dags/dbx/:

1. dag_id matches the file-naming convention (<DAG_ID>_DBX.py).
2. Every trigger_dag_id= target resolves to a real dag_id in dags/dbx/, with
   the one documented exception of SYSTEM_UPDATE_ATLAN (migration/BLOCKERS.md
   #10 / migration/MANUAL_REVIEW.md): driver DAGs that already triggered this
   Snowflake-only Atlan-cataloging DAG are deliberately left pointing at the
   *original* Snowflake-side DAG, not a Databricks copy -- Atlan has no
   Databricks connector registered yet.
3. Every include/Configuration/*.json / *.hvrconfig path referenced exists.

These are compile-time/static checks -- they do not open any connection and
take no Databricks workspace action.
"""
import ast
import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DAGS_DIR = os.path.join(ROOT, "dags", "dbx")

# Known, already-documented exception: driver DAGs intentionally still point
# at the original Snowflake-side SYSTEM_UPDATE_ATLAN DAG (not yet ported --
# see migration/BLOCKERS.md #10, migration/MANUAL_REVIEW.md).
KNOWN_CROSS_PLATFORM_TARGETS = {"SYSTEM_UPDATE_ATLAN"}


def _dag_files():
    return sorted(f for f in os.listdir(DAGS_DIR) if f.endswith(".py"))


def _extract_dag_ids(tree):
    """Collect every dag_id a file defines, covering both the classic
    DAG(dag_id=...) call and the TaskFlow @dag(...) decorator (whose dag_id
    defaults to the decorated function's own name when none is given)."""
    ids = []
    for node in ast.walk(tree):
        if isinstance(node, ast.Call):
            func = node.func
            name = func.id if isinstance(func, ast.Name) else (
                func.attr if isinstance(func, ast.Attribute) else None
            )
            if name in ("dag", "DAG"):
                for kw in node.keywords:
                    if kw.arg == "dag_id" and isinstance(kw.value, ast.Constant) and isinstance(kw.value.value, str):
                        ids.append(kw.value.value)

    for node in ast.walk(tree):
        if isinstance(node, ast.FunctionDef):
            for dec in node.decorator_list:
                dec_call = dec if isinstance(dec, ast.Call) else None
                target = dec_call.func if dec_call else dec
                dec_name = target.id if isinstance(target, ast.Name) else (
                    target.attr if isinstance(target, ast.Attribute) else None
                )
                if dec_name == "dag":
                    has_explicit_id = dec_call and any(kw.arg == "dag_id" for kw in dec_call.keywords)
                    if not has_explicit_id:
                        ids.append(node.name)
    return ids


def _parse_all():
    parsed = {}
    for f in _dag_files():
        path = os.path.join(DAGS_DIR, f)
        src = open(path, encoding="utf-8").read()
        parsed[f] = ast.parse(src, filename=f)
    return parsed


def test_every_dag_id_matches_filename_convention():
    parsed = _parse_all()
    issues = []
    for f, tree in parsed.items():
        stem = f[:-3]
        ids = _extract_dag_ids(tree)
        if not ids:
            issues.append(f"{f}: no dag_id found")
        elif stem not in ids:
            issues.append(f"{f}: dag_id(s) {ids} != filename stem '{stem}'")
    assert not issues, "\n".join(issues)


def test_every_trigger_dag_id_resolves():
    parsed = _parse_all()
    all_dag_ids = set()
    for tree in parsed.values():
        all_dag_ids.update(_extract_dag_ids(tree))

    issues = []
    for f, tree in parsed.items():
        for node in ast.walk(tree):
            if isinstance(node, ast.Call):
                for kw in node.keywords:
                    if kw.arg != "trigger_dag_id":
                        continue
                    if not (isinstance(kw.value, ast.Constant) and isinstance(kw.value.value, str)):
                        issues.append(f"{f}: non-literal trigger_dag_id")
                        continue
                    target = kw.value.value
                    if target in KNOWN_CROSS_PLATFORM_TARGETS:
                        continue
                    if target not in all_dag_ids:
                        issues.append(f"{f}: trigger_dag_id={target!r} does not resolve to any dag_id in dags/dbx/")
    assert not issues, "\n".join(issues)


def test_every_configuration_path_reference_exists():
    import re
    parsed = _parse_all()
    path_pattern = re.compile(r"""['"]([^'"]*(?:Configuration/[^'"]+\.(?:json|hvrconfig)))['"]""")
    issues = []
    checked = set()
    for f in _dag_files():
        src = open(os.path.join(DAGS_DIR, f), encoding="utf-8").read()
        for m in path_pattern.finditer(src):
            rel = m.group(1)
            if rel in checked:
                continue
            checked.add(rel)
            candidates = [rel]
            if rel.startswith("/usr/local/airflow/"):
                candidates.append(os.path.join(ROOT, rel[len("/usr/local/airflow/"):]))
            elif not os.path.isabs(rel):
                candidates.append(os.path.join(ROOT, rel))
                candidates.append(os.path.join(ROOT, "include", rel))
            if not any(os.path.exists(c) for c in candidates):
                issues.append(f"{f}: referenced path not found on disk: {rel}")
    assert checked, "expected to find at least one Configuration/*.json or *.hvrconfig reference"
    assert not issues, "\n".join(issues)
