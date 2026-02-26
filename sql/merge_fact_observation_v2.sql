MERGE INTO hl7_db.dwh.{{ target_table }} t
USING (

    WITH filtered_obs AS (
        SELECT *
        FROM hl7_db.stg_fhir.observation
        WHERE DATE(ingested_at) = '{{ execution_date }}'
          AND patient_ref_id IS NOT NULL
          AND effective_time IS NOT NULL
    ),
    joined_data AS (
        SELECT
            o.observation_id,
            dp.dim_patient_key,
            dd.dim_date_key,
            o.effective_time,
            o.ingested_at
        FROM filtered_obs o
        INNER JOIN hl7_db.dwh.dim_patient_scd2 dp
            ON o.patient_ref_id = dp.patient_id
           AND dp.is_current = TRUE
        INNER JOIN hl7_db.dwh.dim_date dd
            ON TO_NUMBER(TO_CHAR(o.effective_time, 'YYYYMMDD')) = dd.dim_date_key
    )

    SELECT * FROM joined_data

) s

ON t.observation_id = s.observation_id

WHEN MATCHED THEN UPDATE SET
    dim_patient_key = s.dim_patient_key,
    dim_date_key = s.dim_date_key,
    effective_time = s.effective_time,
    ingested_at = s.ingested_at

WHEN NOT MATCHED THEN INSERT (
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