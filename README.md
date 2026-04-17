---
title: "README"
author: "David W."
date: "2026-04-17"
output: 
  html_document: 
    keep_md: true
---



## Project Overview
This repository aims to construct a data pipeline with quality assurance designed to ingest, validate, and analyze dataset of Municipal Financial Information Returns (FIR) in Ontario. The project covers fiscal years 2020 through 2025 and may extend to previous years, providing a comprehensive view in provincial municipal level as part of portfolio for illustration purpose.

## Tech Stack
- **Language:** R (tidyverse, pointblank, DBI)
- **Database:** MySQL (via MySQL Workbench)
- **Validation:** MD5 Schema Fingerprinting & RMarkdown DQA Reporting
- **Workflow:** GitFlow (Feature branching via `develop`)

## Data Quality Assurance (DQA)
A primary focus of this project is ensuring **Data Reliability**. Before transformation, every dataset passes through a validation layer:
- **Schema Stability:** Verified with consistency across 6 years using MD5 hashing (`c7db...`).
- **Volume Audit:** Reporting Maturity framework, using 2022 as a reference baseline to track municipal filing lags especially in 2024/2025. 

## Pipeline Architecture 

1. **Extract & Validate:** Automated scripts audit raw zip then CSVs, and plan to generate integrity reports with time stamp (Planned).
2. **Transform (In Progress):** Normalizing Ministry data into a relational format optimized for SQL indexing.
3. **Load:** (Planned) Incremental loading into a structured MySQL database with composite primary keys.

## Key Insights from Audit
- **Peak Reporting:** 2022 represents the "Gold Standard" for data volume (722,178 records).
- **Audit Lag:** 2024 currently shows nearly 84% completeness (is it a standard municipal auditing cycles in Ontario?)
- **Early Ingestion:** 2025 monitoring is active, currently capturing "Early Bird" filings as they are released.

## Project Structure
- `/scripts`: R scripts for each ETL stage with number at suffix.
- `/data/metadata`: CSV tracking data integrity over time.
- `/docs`: RMarkdown files and rendered DQA reports.
- `/output/report`: misc graphs from various reports (currently only DQA)

## Git Workflow 
#### Branch Hierarchy
- main: Production branch; verified, end-to-end stable code. Merges to main only at the end of a full ETL cycle (as if ready for production). 
- develop: Integration hub. All features are merged here first for testing and validation.

#### Self note 
- Always branch off of develop. Use descriptive prefixes (ie. feat/transform-fir, fix/schema-PK-error)
- commit with conventional Commits for clarity: (ie. feat(transform): add ABC logic for XYZ, test(validate): verify row counts match baseline)
- open pull request for mmerge and document what changed and how being tested
- git pull on local once merged is self approved
