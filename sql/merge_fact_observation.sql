MERGE INTO hl7_db.dwh.{{ target_table }} t
USING (
    SELECT
        o.observation_id,
        dp.dim_patient_key,
        dd.dim_date_key,
        o.effective_time,
        o.ingested_at
    FROM hl7_db.stg_fhir.observation o
    LEFT JOIN hl7_db.dwh.dim_patient_scd2 dp
        ON o.patient_ref_id = dp.patient_id
        AND dp.is_current = TRUE
    LEFT JOIN hl7_db.dwh.dim_date dd
        ON TO_NUMBER(TO_CHAR(o.effective_time, 'YYYYMMDD')) = dd.dim_date_key
    WHERE DATE(o.ingested_at) = '{{ execution_date }}'
) s
ON t.observation_id = s.observation_id
WHEN NOT MATCHED THEN
INSERT (
    observation_id,
    dim_patient_key,
    dim_date_key,
    effective_time,
    ingested_at
)
VALUES (
    s.observation_id,
    s.dim_patient_key,
    s.dim_date_key,
    s.effective_time,
    s.ingested_at
);