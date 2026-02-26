SELECT
    ABS(a.avg_val - b.avg_val) AS diff
FROM
(
    SELECT AVG(value_quantity) avg_val
    FROM hl7_db.dwh.fact_observation_a
) a,
(
    SELECT AVG(value_quantity) avg_val
    FROM hl7_db.dwh.fact_observation_b
) b;

-- You can allow tolerance later if needed.