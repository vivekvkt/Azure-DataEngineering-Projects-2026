# 🚀 Insurance Enterprise Data Platform v2

### End-to-End Data Engineering Platform using PostgreSQL, Apache Airflow, Snowflake CDC, Streams, Tasks, dbt Snapshots, Data Quality Testing & Power BI

---

## 📌 Project Overview

This project demonstrates an enterprise-grade insurance data platform built using modern Data Engineering practices.

The platform captures incremental changes from PostgreSQL, processes them through Apache Airflow, loads raw data into Snowflake Bronze, automatically propagates changes using Snowflake Streams and Tasks, maintains historical records using dbt Snapshots (SCD Type 2), validates data quality with dbt Tests, and serves business-ready analytics through Gold models for Power BI reporting.



<h2 align="center">🏗️ Architecture</h2>

<p align="center">
<img src="https://github.com/vivekvkt/Azure-DataEngineering-Projects-2026/blob/main/Insurance_Enterprise_Data_Platform_v2/architecture/Insurance_Enterprise_Data_Platform_Architecture.png" alt="Insurance Enterprise Data Platform Architecture" width="900">
</p>

# 📚 Additional Documentation

## 🎯 Project Interview Q&A

This document contains project-specific interview questions and detailed answers covering:

- CDC Architecture
- Watermark Framework
- Snowflake Streams
- Snowflake Tasks
- Deduplication Strategy
- MERGE Operations
- SCD Type 2 Snapshots
- dbt Data Quality Testing
- Gold Layer Models
- Power BI Integration

📄 **Reference Document:** [Project_QnA.md](./Project_QnA.md)


The solution follows the Medallion Architecture:

```text
Bronze → Silver → Gold
```

while implementing:

- CDC (Change Data Capture)
- Watermark-based Incremental Loading
- Snowflake Streams
- Snowflake Tasks
- Automated Deduplication
- SCD Type 2 Historical Tracking
- Data Quality Testing
- Business Analytics Models

---

# 🏗️ Architecture

architecture/Insurance_Enterprise_Data_Platform_v2_Architecture.png

---

# 🔄 End-to-End Data Flow

```text
PostgreSQL
      │
      ▼
Apache Airflow CDC DAG
      │
      ▼
Snowflake Bronze Layer
      │
      ▼
Snowflake Streams
      │
      ▼
Snowflake Tasks
      │
      ▼
Snowflake Silver Layer
      │
      ▼
dbt Snapshots (SCD Type 2)
      │
      ▼
dbt Gold Models
      │
      ▼
dbt Data Quality Tests
      │
      ▼
Power BI Dashboards
```

---

# 📊 Business Domain

The project processes insurance data for:

- Customers
- Agents
- Policies
- Claims

Business use cases include:

- Customer Analytics
- Policy Analytics
- Fraud Detection
- Revenue Analysis
- Agent Performance Tracking
- Claim Processing Analytics

---

# 🏛️ Medallion Architecture

## 🥉 Bronze Layer

### Purpose

Raw ingestion layer.

### Tables

```text
CUSTOMERS
AGENTS
POLICIES
CLAIMS
```

### Features

- Raw data storage
- Incremental CDC loads
- Historical preservation
- Minimal transformation

---

## 🟪 CDC Processing Layer

### Snowflake Streams

```text
CUSTOMER_STREAM
AGENT_STREAM
POLICY_STREAM
CLAIM_STREAM
```

### Purpose

Capture:

```text
INSERT
UPDATE
DELETE
```

events automatically.

---

### Snowflake Tasks

```text
LOAD_CUSTOMERS_TASK
LOAD_AGENTS_TASK
LOAD_POLICIES_TASK
LOAD_CLAIMS_TASK
```

### Features

- Automated execution
- MERGE processing
- Incremental updates
- Deduplication logic

---

### Deduplication Strategy

Implemented using:

```sql
ROW_NUMBER() OVER (
    PARTITION BY BUSINESS_KEY
    ORDER BY UPDATED_AT DESC
)
```

Business keys:

```text
CUSTOMER_ID
AGENT_ID
POLICY_ID
CLAIM_ID
```

This guarantees:

```text
Latest Record Wins
```

and prevents duplicate key issues.

---

## 🥈 Silver Layer

### Purpose

Business-cleaned and conformed data layer.

### Tables

```text
DIM_CUSTOMERS
DIM_AGENTS
DIM_POLICIES
FCT_CLAIMS
```

### Features

- Data cleansing
- Standardization
- CDC processing
- Deduplicated records
- Business transformations

---

## 🕒 Historical Layer (dbt Snapshots)

### Purpose

Maintain full history using Slowly Changing Dimensions (SCD Type 2).

### Snapshots

```text
customer_snapshot
agent_snapshot
policy_snapshot
claim_snapshot
```

### Tracking Columns

```text
DBT_VALID_FROM
DBT_VALID_TO
DBT_SCD_ID
```

### Example

```text
Customer 1

Chicago
      ↓

Mumbai
      ↓

Bangalore
```

All historical versions remain available.

---

## 🥇 Gold Layer

### Purpose

Business-ready analytics layer.

### Models

#### agent_performance

Measures:

- Total Claims
- Claim Amount
- Approved Amount

---

#### claim_summary

Measures:

- Claims by Status
- Total Claim Amount
- Total Approved Amount

---

#### fraud_analytics

Measures:

- Fraud Cases
- Fraud Amount
- Average Fraud Loss

---

#### revenue_kpis

Measures:

- Premium Revenue
- Coverage Amount
- Policy Counts

---

# ⚙️ Airflow Implementation

### CDC DAG Features

- Incremental Extraction
- Watermark Tracking
- Automated Scheduling
- Error Handling
- Monitoring Support

### Source Tracking Column

```text
updated_at
```

### Benefits

- Reduced processing time
- Lower Snowflake compute cost
- Faster pipeline execution

---

# 🧪 Data Quality Framework

Implemented using dbt tests.

### Test Types

```text
Unique Tests
Not Null Tests
```

### Validated Entities

```text
CUSTOMER_ID
AGENT_ID
POLICY_ID
CLAIM_ID
```

### Latest Results

```text
PASS = 20
WARN = 0
ERROR = 0
```

---

# 🛠️ Technology Stack

| Technology | Purpose |
|------------|----------|
| PostgreSQL | Source Database |
| Apache Airflow | Workflow Orchestration |
| Snowflake | Cloud Data Warehouse |
| Snowflake Streams | CDC Processing |
| Snowflake Tasks | Automation Layer |
| dbt | Transformations |
| dbt Snapshots | SCD Type 2 |
| Python | ETL Development |
| SQL | Data Processing |
| Docker | Containerization |
| Power BI | Visualization |

---

# 📂 Project Structure

```text
Insurance_Enterprise_Data_Platform_v2

│
├── airflow-docker
│   ├── dags
│   ├── plugins
│   └── docker-compose.yml
│
├── dbt_insurance
│   │
│   ├── models
│   │   ├── sources.yml
│   │   ├── schema.yml
│   │   ├── silver
│   │   └── gold
│   │
│   ├── snapshots
│   │   ├── customer_snapshot.sql
│   │   ├── agent_snapshot.sql
│   │   ├── policy_snapshot.sql
│   │   └── claim_snapshot.sql
│   │
│   └── dbt_project.yml
│
├── architecture
│
├── powerbi
│
└── README.md
```

---

# ▶️ Running dbt

### Validate Project

```bash
dbt parse
```

### Execute Models

```bash
dbt run
```

### Run Snapshots

```bash
dbt snapshot
```

### Execute Data Quality Tests

```bash
dbt test
```

### Generate Documentation

```bash
dbt docs generate
```

### Serve Documentation

```bash
dbt docs serve
```

---

# 📈 Power BI Dashboards

Power BI connects directly to Gold models.

Dashboards include:

- Executive Dashboard
- Claims Dashboard
- Revenue Dashboard
- Fraud Analytics Dashboard
- Agent Performance Dashboard

---

# ✅ Key Achievements

- CDC Architecture Implementation
- Incremental Loading Framework
- Snowflake Streams & Tasks
- Automated Deduplication
- SCD Type 2 Historical Tracking
- Medallion Architecture
- Gold Analytics Layer
- Data Quality Framework
- RBAC Security
- Monitoring Framework
- Dockerized Environment

---

# 🚀 Future Enhancements

- GitHub Actions CI/CD
- Automated Snapshot Scheduling
- Data Freshness Monitoring
- Great Expectations Integration
- Data Lineage & Metadata
- Enterprise Monitoring Dashboard
- Power BI Deployment Pipeline

---

# 👨‍💻 Author

**Vivek Tiwari**

**Python Data Engineer | Azure Data Engineer**

### Skills

- Python
- SQL
- Apache Airflow
- Snowflake
- Snowflake Streams
- Snowflake Tasks
- dbt
- PostgreSQL
- Docker
- Power BI
- Azure Data Factory
- Azure Databricks
- Azure Synapse Analytics

---

⭐ If you found this project useful, consider giving it a Star on GitHub!