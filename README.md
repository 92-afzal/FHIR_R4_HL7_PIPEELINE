# FHIR R4 Data Lake → Analytics Warehouse Pipeline

## Overview

This project demonstrates an end‑to‑end healthcare data pipeline that
ingests FHIR R4 JSON bundles from Amazon S3, normalizes nested
healthcare resources, and builds a dimensional analytics warehouse in
Snowflake.

The architecture supports: - Incremental processing - SCD Type 2
dimensions - Fact table modeling - Referential integrity validation -
A/B SQL regression testing - Environment-based configuration - CI/CD
readiness

------------------------------------------------------------------------

## Architecture

S3 (FHIR JSON Bundles) → Snowflake External Stage → RAW_FHIR (Variant
storage) → STG_FHIR (Normalized tables) → DWH (Star Schema) → Analytics
Ready

------------------------------------------------------------------------

## Key Features

### 1. FHIR Bundle Parsing

-   Handles deeply nested JSON
-   Extracts Patient, Observation, Encounter references
-   Resolves `urn:uuid` references correctly

### 2. Staging Layer

-   Flattened resource tables
-   Clean reference IDs
-   Structured columns from JSON payloads

### 3. Dimensional Model

-   `dim_patient_scd2` (SCD Type 2)
-   `dim_date`
-   `fact_observation`

### 4. Incremental Processing

-   Parameterized by execution date
-   MERGE-based upserts
-   Idempotent loads

### 5. Data Quality Validation

-   Row count checks
-   Referential integrity validation
-   Orphan fact detection

### 6. A/B Testing Framework

-   Compare two SQL transformation versions
-   MINUS-based regression validation
-   Safe refactoring mechanism

### 7. Environment Configuration

-   dev / test / prod support
-   YAML-driven configuration
-   Secure password via environment variables

------------------------------------------------------------------------

## How to Run

### Install dependencies

``` bash
pip install -r requirements.txt
```

### Set environment variable

Windows:

``` powershell
$Env:SNOWFLAKE_PASSWORD="your_password"
```

Mac/Linux:

``` bash
export SNOWFLAKE_PASSWORD=your_password
```

### Run Pipeline

``` bash
python pipeline.py
```

### Run for specific execution date

``` python
run_pipeline("2026-02-25")
```

------------------------------------------------------------------------

## Validation Queries

Check row counts:

``` sql
SELECT COUNT(*) FROM hl7_db.dwh.fact_observation;
```

Check referential integrity:

``` sql
SELECT COUNT(*)
FROM hl7_db.dwh.fact_observation f
LEFT JOIN hl7_db.dwh.dim_patient_scd2 p
  ON f.dim_patient_key = p.dim_patient_key
WHERE p.dim_patient_key IS NULL;
```

------------------------------------------------------------------------

## Technologies Used

-   Snowflake
-   Python
-   YAML
-   FHIR R4
-   Amazon S3
-   GitHub Actions (CI ready)

------------------------------------------------------------------------

## Author

Generated on 2026-02-26
