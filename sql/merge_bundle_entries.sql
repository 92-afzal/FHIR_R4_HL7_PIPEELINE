MERGE INTO hl7_db.stg_fhir.bundle_entries t
USING (
    SELECT
        r.source_filename,
        r.file_row_number,
        e.index::number AS entry_index,
        r.ingested_at,
        e.value:"fullUrl"::string AS full_url,
        e.value:"resource":"resourceType"::string AS resource_type,
        e.value:"resource":"id"::string AS resource_id,
        e.value:"resource" AS resource_payload
    FROM hl7_db.raw_fhir.fhir_msgs_raw r,
         LATERAL FLATTEN(input => r.paylod:"entry") e
    WHERE DATE(r.ingested_at) = '{{ execution_date }}'
) s
ON t.source_filename = s.source_filename
AND t.file_row_number = s.file_row_number
AND t.entry_index = s.entry_index
WHEN NOT MATCHED THEN
INSERT (
    source_filename,
    file_row_number,
    entry_index,
    ingested_at,
    full_url,
    resource_type,
    resource_id,
    resource_payload
)
VALUES (
    s.source_filename,
    s.file_row_number,
    s.entry_index,
    s.ingested_at,
    s.full_url,
    s.resource_type,
    s.resource_id,
    s.resource_payload
);