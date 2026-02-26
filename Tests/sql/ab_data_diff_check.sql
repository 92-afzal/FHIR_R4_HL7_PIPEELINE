SELECT COUNT(*) AS diff_count
FROM (
    SELECT * FROM hl7_db.dwh.fact_observation_a
    MINUS
    SELECT * FROM hl7_db.dwh.fact_observation_b
);


-- If diff_count > 0, test fails.