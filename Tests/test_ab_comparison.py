import os
import snowflake.connector
import pytest

def run_sql(file_path):
    with open(file_path) as f:
        sql = f.read()

    conn = snowflake.connector.connect(
        user="muhammad",
        password=os.getenv("SNOWFLAKE_PASSWORD"),
        account="SGFQAIB-UE00408",
        warehouse="HL7_WH",
        database="HL7_DB",
        schema="DWH"
    )

    cur = conn.cursor()
    cur.execute(sql)
    result = cur.fetchone()[0]
    cur.close()
    conn.close()

    return result


def test_row_count_match():
    diff = run_sql("tests/sql/ab_row_count_check.sql")
    assert diff == 0


def test_data_match():
    diff = run_sql("tests/sql/ab_data_diff_check.sql")
    assert diff == 0