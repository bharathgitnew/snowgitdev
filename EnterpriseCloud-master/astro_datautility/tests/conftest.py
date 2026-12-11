import os
import sys

# Make `include.Python.dbx....` importable the same way it resolves under
# /usr/local/airflow in the real deployment: the project root on sys.path.
PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if PROJECT_ROOT not in sys.path:
    sys.path.insert(0, PROJECT_ROOT)
