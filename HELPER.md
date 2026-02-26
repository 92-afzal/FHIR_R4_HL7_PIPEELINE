# HELPER.md

## Full Project Explanation

This document explains every major step implemented in the FHIR R4
pipeline.

------------------------------------------------------------------------

## 1. Raw Layer (RAW_FHIR)

FHIR JSON bundles are loaded into Snowflake using:

-   External Stage
-   Storage Integration
-   VARIANT column storage

Table: `fhir_msgs_raw`

Purpose: Store raw JSON without transformation.

------------------------------------------------------------------------

## 2. Bundle Flattening

FHIR bundles contain multiple resources inside `entry[]`.

We created: `bundle_entries`

This extracts: - resource_type - resource_id - resource_payload -
source_filename - ingested_at

------------------------------------------------------------------------

## 3. Staging Layer (STG_FHIR)

### Patient

-   Extracted demographic fields
-   Implemented MERGE logic

### Observation

-   Resolved `urn:uuid:` references
-   Extracted category, code, timestamps
-   Stored original payload for traceability

------------------------------------------------------------------------

## 4. Dimension Layer

### dim_patient_scd2

-   Implements SCD Type 2
-   Tracks historical changes
-   Uses record hash comparison
-   Maintains effective_from / effective_to

### dim_date

-   Calendar-based dimension

------------------------------------------------------------------------

## 5. Fact Layer

`fact_observation`

Contains: - observation_id - dim_patient_key - dim_date_key -
effective_time - ingested_at

Built using MERGE for incremental safety.

------------------------------------------------------------------------

## 6. Referential Integrity Fix

Problem: Observation references were in `urn:uuid:` format.

Solution: Stripped prefix using: REPLACE(reference, 'urn:uuid:', '')

Validated using orphan join checks.

------------------------------------------------------------------------

## 7. A/B Testing

We created: - fact_observation_a - fact_observation_b

Compared using:

SELECT \* FROM A MINUS SELECT \* FROM B

Ensured 0 differences.

------------------------------------------------------------------------

## 8. Idempotency Validation

Re-ran pipeline for same date. Confirmed row counts did not increase.

------------------------------------------------------------------------

## 9. Production Considerations

-   Environment-based configuration
-   Logging
-   Validation on failure
-   CI-ready structure
-   Regression-safe refactoring

------------------------------------------------------------------------

## What This Project Demonstrates

-   Healthcare interoperability knowledge
-   Nested JSON parsing
-   Reference resolution
-   Dimensional modeling
-   SCD Type 2 handling
-   Incremental ETL design
-   Snowflake optimization patterns
-   Data quality validation
-   Regression testing strategy

------------------------------------------------------------------------

Generated on 2026-02-26
