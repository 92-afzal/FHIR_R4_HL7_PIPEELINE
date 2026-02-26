MERGE INTO hl7_db.stg_fhir.patient t
USING (
    SELECT
        resource_id AS patient_id,
        resource_payload:"gender"::string AS gender,
        resource_payload:"birthDate"::date AS birth_date,
        resource_payload:"name"[0]:"family"::string AS family_name,
        resource_payload:"name"[0]:"given"[0]::string AS given_name,
        resource_payload:"maritalStatus":"text"::string AS marital_status,
        resource_payload:"meta":"lastUpdated"::timestamp_ntz AS last_updated,
        ingested_at
    FROM hl7_db.stg_fhir.bundle_entries
    WHERE resource_type = 'Patient'
      AND DATE(ingested_at) = '{{ execution_date }}'
) s
ON t.patient_id = s.patient_id

WHEN MATCHED THEN UPDATE SET
    gender = s.gender,
    birth_date = s.birth_date,
    family_name = s.family_name,
    given_name = s.given_name,
    marital_status = s.marital_status,
    last_updated = s.last_updated,
    ingested_at = s.ingested_at

WHEN NOT MATCHED THEN INSERT (
    patient_id,
    gender,
    birth_date,
    family_name,
    given_name,
    marital_status,
    last_updated,
    ingested_at
)
VALUES (
    s.patient_id,
    s.gender,
    s.birth_date,
    s.family_name,
    s.given_name,
    s.marital_status,
    s.last_updated,
    s.ingested_at
);