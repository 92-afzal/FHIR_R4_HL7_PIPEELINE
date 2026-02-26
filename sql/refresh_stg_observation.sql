MERGE INTO hl7_db.stg_fhir.observation t
USING (
    SELECT
        resource_id AS observation_id,

        REPLACE(
                resource_payload:"subject":"reference"::string,
                'urn:uuid:',
                ''
            ) AS patient_ref_id,

        REPLACE(
                resource_payload:"encounter":"reference"::string,
                'urn:uuid:',
                ''
            ) AS encounter_ref_id,

        resource_payload:"status"::string AS status,

        resource_payload:"category"[0]:"coding"[0]:"system"::string AS category_system,
        resource_payload:"category"[0]:"coding"[0]:"code"::string AS category_code,
        resource_payload:"category"[0]:"coding"[0]:"display"::string AS category_display,

        resource_payload:"code":"coding"[0]:"system"::string AS obs_system,
        resource_payload:"code":"coding"[0]:"code"::string AS obs_code,
        resource_payload:"code":"coding"[0]:"display"::string AS obs_display,
        resource_payload:"code":"text"::string AS obs_text,

        resource_payload:"effectiveDateTime"::timestamp_ntz AS effective_time,
        resource_payload:"issued"::timestamp_ntz AS issued_time,
        resource_payload:"meta":"lastUpdated"::timestamp_ntz AS last_updated,

        source_filename,
        ingested_at,

        resource_payload AS observation_payload

    FROM hl7_db.stg_fhir.bundle_entries
    WHERE resource_type = 'Observation'
      AND DATE(ingested_at) = '{{ execution_date }}'
) s

ON t.observation_id = s.observation_id

WHEN MATCHED THEN UPDATE SET
    patient_ref_id = s.patient_ref_id,
    encounter_ref_id = s.encounter_ref_id,
    status = s.status,
    category_system = s.category_system,
    category_code = s.category_code,
    category_display = s.category_display,
    obs_system = s.obs_system,
    obs_code = s.obs_code,
    obs_display = s.obs_display,
    obs_text = s.obs_text,
    effective_time = s.effective_time,
    issued_time = s.issued_time,
    last_updated = s.last_updated,
    source_filename = s.source_filename,
    ingested_at = s.ingested_at,
    observation_payload = s.observation_payload

WHEN NOT MATCHED THEN INSERT (
    observation_id,
    patient_ref_id,
    encounter_ref_id,
    status,
    category_system,
    category_code,
    category_display,
    obs_system,
    obs_code,
    obs_display,
    obs_text,
    effective_time,
    issued_time,
    last_updated,
    source_filename,
    ingested_at,
    observation_payload
)
VALUES (
    s.observation_id,
    s.patient_ref_id,
    s.encounter_ref_id,
    s.status,
    s.category_system,
    s.category_code,
    s.category_display,
    s.obs_system,
    s.obs_code,
    s.obs_display,
    s.obs_text,
    s.effective_time,
    s.issued_time,
    s.last_updated,
    s.source_filename,
    s.ingested_at,
    s.observation_payload
);