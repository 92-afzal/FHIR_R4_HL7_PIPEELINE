import os

def test_sql_files_exist():
    for root, dirs, files in os.walk("sql"):
        for f in files:
            assert f.endswith(".sql")