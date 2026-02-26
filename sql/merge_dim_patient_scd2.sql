MERGE INTO hl7_db.dwh.dim_patient_scd2 d
USING (
    SELECT
        patient_id,
        gender,
        birth_date,
        family_name,
        given_name,
        MD5(
            COALESCE(patient_id,'') || '|' ||
            COALESCE(gender,'') || '|' ||
            COALESCE(TO_VARCHAR(birth_date),'') || '|' ||
            COALESCE(family_name,'') || '|' ||
            COALESCE(given_name,'')
        ) AS record_hash,
        CURRENT_TIMESTAMP() AS asof_ts
    FROM hl7_db.stg_fhir.patient
    WHERE DATE(ingested_at) = '{{ execution_date }}'
) s
ON d.patient_id = s.patient_id
AND d.is_current = TRUE
WHEN MATCHED AND d.record_hash <> s.record_hash THEN
    UPDATE SET
        effective_to = s.asof_ts,
        is_current = FALSE
WHEN NOT MATCHED THEN
    INSERT (
        patient_id,
        gender,
        birth_date,
        family_name,
        given_name,
        record_hash,
        effective_from,
        effective_to,
        is_current
    )
    VALUES (
        s.patient_id,
        s.gender,
        s.birth_date,
        s.family_name,
        s.given_name,
        s.record_hash,
        s.asof_ts,
        NULL,
        TRUE
    );