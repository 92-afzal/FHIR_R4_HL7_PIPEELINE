SELECT
  ABS(a.cnt - b.cnt) AS diff
FROM
  (SELECT COUNT(*) cnt FROM hl7_db.dwh.fact_observation_a) a,
  (SELECT COUNT(*) cnt FROM hl7_db.dwh.fact_observation_b) b;


-- if diff > 0 test fails