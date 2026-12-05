<h2 align="center">🏗️ Interview Questions</h2>


# Insurance Enterprise Data Platform - Interview Q&A

## Table of Contents

1. Project Overview
2. Architecture
3. CDC Concepts
4. Snowflake Concepts
5. dbt Concepts
6. Data Modeling
7. SQL Scenarios
8. Window Functions
9. Performance Questions
10. Client Round Questions



<p align="center">
<img src="https://github.com/vivekvkt/Azure-DataEngineering-Projects-2026/blob/main/Insurance_Enterprise_Data_Platform_v2/architecture/Insurance_Enterprise_Data_Platform_Architecture.png" alt="Insurance Enterprise Data Platform Architecture" width="900">
</p>



<h3 align="center">🏗️ 1. Explain Your Project (Most Important) </h3>


## Q. Explain your Insurance Enterprise Data Platform.

### Answer

I built an end-to-end Insurance Enterprise Data Platform using PostgreSQL, Apache Airflow, Snowflake, dbt, and Power BI.

The source data resides in PostgreSQL. Apache Airflow orchestrates a CDC pipeline using a watermark-based incremental loading strategy. Changed data is loaded into Snowflake Bronze tables.

Snowflake Streams capture the changes automatically and Snowflake Tasks process those changes using MERGE statements.

The Silver layer contains cleaned and deduplicated dimension and fact tables. I implemented ROW_NUMBER-based deduplication to avoid duplicate merge records.

dbt Snapshots are used for SCD Type 2 history tracking and Gold models generate business KPIs.

Finally, Power BI consumes the Gold layer for reporting and dashboards.


<h3 align="center">🏗️ 2. Why CDC? </h3>


## Q. Why didn't you do full load every day?


### Answer


Full loads become expensive and inefficient as data volume increases.

CDC allows us to process only new or changed records.

Benefits:

Less compute cost
Faster execution
Reduced network transfer
Better scalability

<h3 align="center">🏗️ 3. What CDC Strategy Did You Use? </h3>


## Q. Which CDC mechanism did you implement?

### Answer

I used watermark-based CDC.

The source tables contain an updated_at column.

Airflow stores the last processed watermark and extracts only rows with:


updated_at > last_watermark

This provides incremental processing without full table scans.

<h3 align="center">🏗️ 4. What Are Snowflake Streams? </h3>


## Q. Explain Snowflake Streams.


### Answer


Streams are Snowflake objects that track data changes occurring in a table.

They record:

Inserts
Updates
Deletes

Streams allow downstream processes to consume only changed records.


<h3 align="center">🏗️ 5. What Are Snowflake Tasks? </h3>


## Q. Explain Snowflake Tasks.

### Answer

Tasks are Snowflake's scheduling mechanism.

They automate SQL execution on a schedule.

In my project, Tasks read from Streams and populate Silver tables using MERGE statements every 5 minutes.



## Q.6 Difference between Stream and Task?

### Answer

| Stream                    | Task |
|-----------------          |---------|
| Captures changes          | Executes processing |
| CDC object                | Scheduler |
| Stores changed records    | Runs SQL |
| Tracks DML operations     | Automates SQL execution |

### Simple Explanation


Stream = What changed?

Task = What should be done with the change?


Stream = What changed?



Task = What should I do with the change?

## 7. Duplicate Row Problem
### Q.7  What issue did you face?

## Answer

I faced:

Duplicate row detected during DML action

while performing MERGE operations.

### Q.  Why did it happen?

### Answer

Multiple records for the same business key existed inside the Stream.

### Example:

CUSTOMER_ID=1
CUSTOMER_ID=1
CUSTOMER_ID=1

MERGE requires one source record per target key.

## Q. How did you solve it?

### Answer

I added ROW_NUMBER deduplication:

```sql
ROW_NUMBER() OVER
(
PARTITION BY CUSTOMER_ID
ORDER BY UPDATED_AT DESC
)

Then:

WHERE RN = 1

```
which keeps only the latest version.

## 8. Bronze vs Silver vs Gold
### Q.8 Explain Medallion Architecture.
### Answer

### Bronze

Raw data
No transformation

### Silver

Cleaned
Standardized
Deduplicated
Business-ready

### Gold

Aggregated
Analytics Layer
Reporting
KPIs

## 9. What Is SCD Type 2?

### Q.9 Explain SCD Type 2.

### Answer

SCD Type 2 preserves historical versions of records.

### Example:

Customer moves:


New York

to

Mumbai

Instead of overwriting, a new version is inserted.

## 10. How Did You Implement SCD Type 2?
### Answer:

I used dbt Snapshots.
Snapshots create history tables with:

DBT_VALID_FROM
DBT_VALID_TO
DBT_SCD_ID

allowing complete historical tracking.

## 11. Show SCD Example
### Answer:

```text
CUSTOMER_ID | CITY      | VALID_FROM | VALID_TO
-------------------------------------------------
1           | Chicago   | 2026-12-01 | 2026-12-02
1           | Mumbai    | 2026-12-02 | 2026-12-03
1           | Bangalore | 2026-12-03 | NULL
```
Current record:


DBT_VALID_TO IS NULL

## 12. What dbt Tests Did You Create?
### Answer:

I implemented:

Unique Tests
 
Not Null Tests

### Example:

YAML
customer_id:
- unique
- not_null
### Q 13. How Many Tests Passed?
### Answer:

I implemented 20 data quality tests and all tests passed successfully.

## 14. What Gold Models Did You Build?

### Answer
Agent Performance

Total Claims
Total Approved Amount
 
Claim Summary

Claims by Status
Fraud Analytics

Fraud Cases
Fraud Amount
 
Revenue KPIs

Premium Revenue
Coverage Revenue

## 15. Why Snowflake?
### Answer:

Snowflake provides:

- Separation of compute and storage

- Auto-scaling

- Streams and Tasks

- Semi-structured data support

- High concurrency

## 16. What Is the End-to-End Flow?
### Answer:

PostgreSQL
↓
CDC DAG
↓
Bronze
↓
Streams
↓
Tasks
↓
Silver
↓
Snapshots
↓
Gold
↓
Power BI

# Final Round Question

## Q. What are you most proud of in this project?

## Answer:

The most challenging part was implementing CDC using Snowflake Streams and Tasks and handling duplicate records during MERGE operations.

I resolved the issue using ROW_NUMBER-based deduplication and successfully implemented SCD Type 2 history tracking using dbt Snapshots.

This helped me understand enterprise-grade data engineering patterns used in real production environments.


# Project Introduction 


## Q1. Tell me about your latest project.
## Answer :

I developed an end-to-end Insurance Enterprise Data Platform using PostgreSQL, Apache Airflow, Snowflake, dbt, Docker, and Power BI.

The platform uses a CDC-based architecture to ingest incremental changes from PostgreSQL into Snowflake. Airflow orchestrates the extraction process using a watermark-based approach.

The data lands in the Bronze layer, Snowflake Streams capture the changes, and Snowflake Tasks automatically process them into Silver tables using MERGE statements.

I implemented deduplication using ROW_NUMBER(), historical tracking using dbt Snapshots (SCD Type 2), data quality checks using dbt tests, and business-ready Gold models for analytics and reporting.

## 2. End-to-End Architecture
## Q2. Explain your architecture.
## Answer: 

The architecture flow is:


PostgreSQL
↓
Airflow CDC DAG
↓
Snowflake Bronze
↓
Streams
↓
Tasks
↓
Silver
↓
dbt Snapshots
↓
Gold Models
↓
Power BI

Every layer has a specific responsibility.

## 3. Why PostgreSQL?
## Q3. Why did you choose PostgreSQL?
### Answer :

PostgreSQL acted as the operational source system.

It contains transactional insurance data:


Customers
Agents
Policies
Claims

I simulated a real production OLTP database.

## 4. Why Airflow?
## Q4. Why use Airflow?
## Answer :

Airflow is responsible for orchestration.

It manages:

Scheduling
Dependency management
Error handling
Monitoring

In my project Airflow executes the CDC pipeline and loads only incremental changes into Snowflake.

## 5. What CDC Strategy Did You Use?
## Q5. How did you implement CDC?
## Answer :

I implemented watermark-based CDC.

Each source table contains:

SQL
updated_at

I store the last processed watermark and extract only rows where:

SQL
updated_at > last_watermark

This avoids full loads.

Benefits:

Faster execution
Lower cost
Scalable design

## 6. Why Not Full Load?
### Q6. Why not reload tables every day?
### Answer

Full loads become expensive and inefficient for large datasets.

CDC processes only changed records.

Benefits:

Less compute
Less storage movement
Lower cost
Faster processing

## 7. What is the Bronze Layer?
### Q7. Explain the Bronze layer.
### Answer:

Bronze stores raw source data.

Tables:

CUSTOMERS
AGENTS
POLICIES
CLAIMS

No business logic is applied.

The main objective is preserving source data exactly as received.

## 8. What are Snowflake Streams?
### Q8. What are Streams?
### Answer

Streams are change-tracking objects.

They capture:


INSERT
UPDATE
DELETE

events occurring on source tables.

In my project:


CUSTOMER_STREAM
AGENT_STREAM
POLICY_STREAM
CLAIM_STREAM

capture changes from Bronze tables.

## 9. What are Snowflake Tasks?

### Q9. What are Tasks?

### Answer

Tasks are Snowflake schedulers.

They automatically execute SQL statements.

Examples:

LOAD_CUSTOMERS_TASK
LOAD_AGENTS_TASK
LOAD_POLICIES_TASK
LOAD_CLAIMS_TASK

Each task reads from a Stream and merges data into Silver tables.

## 10. Difference Between Stream and Task
### Q10. Stream vs Task?
### Answer

Stream:

Captures changes

Task:

Processes changes

### Simple explanation:

Stream = What changed?
 
Task = What should be done with the change?

## 11. Major Challenge

### Q11. What challenge did you face?

### Answer

I encountered:


- Duplicate row detected during DML action

- while using Snowflake MERGE.

- Multiple rows with the same business key existed in Streams.

### Example:

CUSTOMER_ID = 1
 
CUSTOMER_ID = 1
 
CUSTOMER_ID = 1

- MERGE requires one source row per key.

## 12. How Did You Solve It?
### Answer

I implemented deduplication.

```sql
ROW_NUMBER() OVER
(
PARTITION BY CUSTOMER_ID
ORDER BY UPDATED_AT DESC
) RN

Then I selected:


WHERE RN = 1

```

- Only the latest record is used.

- This completely eliminated duplicate MERGE failures.

## 13. Why ROW_NUMBER?

### Q13. Why ROW_NUMBER?

### Answer

- ROW_NUMBER helps identify duplicate records.

### Example:

```sql
ROW_NUMBER()
OVER
(
PARTITION BY CUSTOMER_ID
ORDER BY UPDATED_AT DESC
)

Latest record receives:


RN = 1

Older versions:


RN > 1

```

are ignored.

## 14. What is Silver Layer?

### Q14. Explain Silver Layer.

### Answer

Silver stores cleaned and standardized business data.

Tables:

DIM_CUSTOMERS
 
DIM_AGENTS
 
DIM_POLICIES
 
FCT_CLAIMS

Characteristics:

Deduplicated
 
Business Friendly
 
Analytics Ready

## 15. What is SCD Type 2?
### Q15. Explain SCD Type 2.
### Answer

- SCD Type 2 preserves historical changes.
-Instead of overwriting old values, a new version is created.

### Example:


Customer 1
 
Chicago
↓
 
Mumbai
↓
 
Bangalore

- All versions remain available.

## 16. How Did You Implement SCD Type 2?

### Answer

Using dbt Snapshots.

Snapshots automatically create history tables.

### Example:


customer_snapshot
 
agent_snapshot
 
policy_snapshot
 
claim_snapshot

## 17. Snapshot Metadata
### Q17. Which snapshot columns are important?
### Answer

dbt automatically creates:

DBT_VALID_FROM
 
DBT_VALID_TO
 
DBT_SCD_ID

Current record:

DBT_VALID_TO IS NULL

## 18. Show Real Snapshot Example
### Answer

My snapshot history looked like:


CUSTOMER_ID
 
Chicago
 
Mumbai
 
Bangalore

Each version had a different validity period.

This confirmed SCD Type 2 behavior.

## 19. What Gold Models Did You Create?
### Answer

I created:

Agent Performance

Claims by Agent
Approved Amount
Claim Summary

Claims by Status
Fraud Analytics

Fraud Cases
Fraud Amount
Revenue KPIs

Premium Revenue
Coverage Revenue

## 20. dbt Tests
### Q20. Which dbt tests did you implement?
### Answer

Implemented:


unique
 
not_null

tests.

### Example:

YAML
customer_id:
- unique
- not_null

## 21. How Many Tests Passed?
## Answer

Final execution:


PASS = 20
 
WARN = 0
 
ERROR = 0
 

## 22. Why Data Quality Tests?

### Answer

To ensure:

No Duplicate Keys
 
No Null Business Keys
 
Reliable Reporting

before data reaches Power BI.

## 23. Why Snowflake?
### Answer

I chose Snowflake because it provides:

Separation of Compute and Storage
 
Auto Scaling
 
Streams
 
Tasks
 
High Concurrency
 
Cloud Native Architecture

## 24. Why dbt?

### Answer

### dbt provides:


Version Control
 
SQL Transformations
 
Testing
 
Documentation
 
Snapshots

and follows software engineering practices for analytics.

## 25. Why Power BI?
### Answer

Power BI was used to build business dashboards from Gold models.

Benefits:

Interactive Reporting
 
Real-Time Insights
 
Executive Dashboards

##26. Performance Question

### Q26. How would this scale for millions of records?

### Answer

I would:

- Use CDC instead of Full Loads


- Partition Workloads


- Incremental Models


- Warehouse Scaling


- Automated Monitoring


- The architecture is already based on incremental processing.


## 27. Security Question

### Q27. Did you implement security?

### Answer

Yes.

I implemented:


RBAC

- Role-Based Access Control


- Schema-Level Permissions


- inside Snowflake.


## 28. Monitoring Question

### Q28. How do you monitor failures?

### Answer

Using:

- Airflow DAG Monitoring

- Task History

- Snowflake Query History

- dbt Test Results


## 29. If Starting Again What Would You Improve?

### Answer

I'd add:


- GitHub Actions CI/CD


- Data Freshness Tests


- Great Expectations


- Enterprise Monitoring


- Metadata Management


## 30. Final Client Question

### Q30. What are you most proud of?

### Answer

The most challenging and valuable part was implementing CDC using Snowflake Streams and Tasks.

I encountered duplicate MERGE issues, designed a ROW_NUMBER-based deduplication solution, successfully implemented SCD Type 2 snapshots, and validated the pipeline with 20 passing dbt tests.

The project gave me hands-on experience with enterprise-grade data engineering patterns used in production systems.

5-Minute Interview Summary

If a client says:

"Explain your project in 5 minutes."

Use this:


- PostgreSQL stores insurance data.

- Airflow runs a CDC DAG that extracts only changed records using a watermark strategy.


- The data lands in Snowflake Bronze.


- Snowflake Streams capture changes and Tasks process them automatically.


- Silver layer stores cleaned and deduplicated dimensions and facts.


- dbt Snapshots implement SCD Type 2 historical tracking.


- Gold models generate business KPIs.


- dbt tests ensure data quality.


- Power BI consumes Gold models for reporting.


- I also solved duplicate MERGE issues using ROW_NUMBER-based deduplication


## 1. dbt Snapshot
### Question: What is a dbt snapshot?

A dbt snapshot captures changes in source data over time. It helps implement Slowly Changing Dimension (SCD) Type 2.

For example, suppose an employee's department changes.

Initial source data:

emp_id	    name	 department
---------------------------------
101 	    Vivek	    IT


After some time:

emp_id	    name	department
-------------------------------
101	        Vivek	HR

A snapshot preserves both versions and their validity periods.

### Snapshot SQL example:


```sql

{% snapshot employee_snapshot %}

{{
    config(
        target_schema='snapshots',
        unique_key='emp_id',
        strategy='check',
        check_cols=['department']
    )
}}

SELECT
    emp_id,
    name,
    department
FROM {{ source('raw', 'employee') }}

{% endsnapshot %}

```

### Run the snapshot:
- dbt snapshot


### Important columns generated by dbt include:
- dbt_valid_from
- dbt_valid_to
- dbt_scd_id
- dbt_updated_at

## 2. dbt run

Purpose: Executes models and creates or updates tables/views in the target database.

- dbt run


### Run a particular model:
dbt run --select employee_model


### Example model:

```sql

SELECT
    emp_id,
    name,
    department
FROM {{ source('raw', 'employee') }}

```

### 3. dbt debug
Purpose: Checks whether dbt is configured correctly and can connect to the database. 

- dbt debug


It checks:
- dbt installation
- profiles.yml configuration
- Database connectivity
- Credentials
- Adapter configuration
4. dbt test
Purpose: Validates data quality using tests.

Example:
version: 2

models:
  - name: employee_model

    columns:
      - name: emp_id
        data_tests:
          - unique
          - not_null

      - name: department
        data_tests:
          - not_null


Run:
dbt test


Common tests:
- unique
- not_null
- accepted_values
- relationships
5. dbt build
Purpose: Builds and validates your dbt project in dependency order.

- dbt build


It can execute:
- Models
- Tests
- Snapshots
- Seeds
- It respects dependencies between resources.

### Command	Purpose
- dbt snapshot      >>	Capture historical data changes
- dbt run	          >> Execute models
- dbt debug	        >> Validate configuration and connection
- dbt test	        >> Validate data quality
- dbt build	        >> Build and test project resources

## Important interview question
### Q: What is the difference between dbt run and dbt build?

### Answer:

dbt run executes models only.

dbt build executes selected resources in DAG dependency order, including models, tests, snapshots and seeds, as applicable.

### Q: What is the difference between dbt snapshot and incremental model?
- Snapshot: Tracks historical changes in existing records (SCD Type 2).
- Incremental model: Processes only new or changed records to reduce processing time. It does not automatically preserve historical versions.

### Practical commands to remember
- dbt debug
- dbt deps
- dbt seed
- dbt snapshot
- dbt run
- dbt test
- dbt build
- dbt docs generate
- dbt docs serve

1. dbt debug
Purpose: Checks whether your dbt project is configured correctly and whether dbt can connect to your database.

Command:
dbt debug


What does it check?
- dbt installation.
- dbt_project.yml configuration.
- profiles.yml configuration.
- Database credentials.
- Database connectivity.
- Adapter configuration.
Example:

Suppose your project connects to Snowflake.

Your `profiles.yml` contains:

```yaml
insurance_dbt:

  target: dev

  outputs:

    dev:

      type: snowflake

      account: your_account

      user: your_username

      password: "{{ env_var('DBT_PASSWORD') }}"

      role: ACCOUNTADMIN

      database: INSURANCE_DWH

      warehouse: INSURANCE_WH

      schema: SILVER

      threads: 4
```


Run:

dbt debug


If the credentials and connection are correct, dbt reports successful connection tests.

Interview answer:

"dbt debug is used to validate the dbt project configuration, profile settings and database connectivity before executing transformations."

### 2. dbt deps

- Purpose: Installs external packages and dependencies required by your dbt project.

Command:

dbt deps


Why do we need it?

Sometimes we use third-party dbt packages to avoid writing everything from scratch.

For example:
- dbt_utils
- codegen
- Other community packages.
Example packages.yml:
packages:
  - package: dbt-labs/dbt_utils
    version: [">=1.1.0", "<2.0.0"]


Run:

dbt deps


dbt downloads the required packages into the dbt_packages directory.

Interview answer:

"dbt deps installs external packages defined in packages.yml. These packages provide reusable macros and utilities for dbt transformations."

### 3. dbt seed

- Purpose: Loads CSV files from the seeds directory into database tables.

- Suppose you have a CSV file:

- seeds/country_codes.csv
- country_code,country_name
  IN,India
  US,United States
  UK,United Kingdom


Run:

dbt seed


dbt creates a database table containing this data.

Example resulting table:
country_code	country_name
IN	India
US	United States
UK	United Kingdom

You can also reference the seed inside a model:

SELECT *
FROM {{ ref('country_codes') }}


When do we use it?
- Country codes.
- Status mappings.
- Small reference datasets.
- Static lookup tables.
Interview answer:

"dbt seed loads CSV files into the target database as tables. We use it for small, relatively static reference datasets."

### 4. dbt snapshot

Purpose: Maintains historical records when source data changes.


This is particularly important for SCD Type 2 (Slowly Changing Dimension Type 2).

Suppose an employee changes departments.


### Initial Source Data

| emp_id | name  | department |
|---------|--------|------------|
| 101 | Vivek | IT |

### After Some Time

| emp_id | name  | department |
|---------|--------|------------|
| 101 | Vivek | HR |



If we only use a normal transformation, we may see the latest department, HR.

But with dbt snapshots, we can retain the old IT record and the new HR record.

Example:


```sql

{% snapshot employee_snapshot %}

{{
    config(
        target_schema='SNAPSHOTS',
        unique_key='emp_id',
        strategy='check',
        check_cols=['department']
    )
}}

SELECT
    emp_id,
    name,
    department
FROM {{ source('raw', 'employee') }}

{% endsnapshot %}

```

Run:
dbt snapshot


dbt maintains metadata columns:

Column	Purpose

-  dbt_valid_from	----    When this version became valid
-  dbt_valid_to	    ----    When this version stopped being valid
-  dbt_scd_id	    ----    Unique version identifier
-  dbt_updated_at	----    Timestamp associated with the update

Interview answer:

"dbt snapshots capture historical changes in source records. We use them to implement SCD Type 2 and maintain historical versions of records."

### 5. dbt run

Purpose: Executes dbt models and creates or updates tables and views in the target database.

Command:

dbt run


Suppose your dbt project has the following models:

```text
models/
│
├── staging/
│   ├── stg_customers.sql
│   └── stg_policies.sql
│
└── marts/
    ├── gold_customer_summary.sql
    └── gold_policy_summary.sql
```


Run:

dbt run


dbt executes the models and creates the resulting database objects.

Useful variations:
# Run a particular model
dbt run --select stg_customers

# Run all models in a folder
dbt run --select staging.*

# Run a model and its downstream dependencies
dbt run --select stg_customers+


Interview answer:

"dbt run executes SQL models defined in the dbt project and materializes the transformed data as tables, views or incremental tables in the target database."

### 6. dbt test

-- Purpose: Checks data quality and validates whether transformed data meets defined rules.

Suppose your customer table should have:

- Unique customer IDs.
- No NULL customer IDs.
- Valid customer statuses.

Example schema.yml:
version: 2

models:
  - name: stg_customers
    columns:
      - name: customer_id
        data_tests:
          - unique
          - not_null

      - name: status
        data_tests:
          - accepted_values:
              arguments:
                values: ['ACTIVE', 'INACTIVE']


Run:

dbt test


dbt executes the tests and reports PASS or FAIL.

Four commonly used generic tests:

Test	Purpose
- unique	Checks duplicate values
- not_null	Checks NULL values
- accepted_values	Checks allowed values
- relationships	Checks referential integrity

Example: If customer_id contains duplicate values, the unique test fails.

Interview answer:

"dbt test is used to validate data quality. We define tests such as unique, not_null, accepted_values and relationships to ensure the transformed data is reliable."

### 7. dbt build

Important interview question

- Purpose: Executes and validates multiple dbt resources in dependency order.

Command:
dbt build


Unlike dbt run, it does more than execute models.

It can execute:
1. Seeds.
2. Models.
3. Snapshots.
4. Tests.
The actual execution order follows resource dependencies in the DAG.

Example:

Seed
  |
  v
Staging Model
  |
  v
Silver Model
  |
  v
Gold Model
  |
  v
Data Tests


### Q. Have you used Macros in your project?



- In this project I primarily used dbt sources, snapshots, tests, and models. I understand macros and   where they fit. Macros are used to make SQL logic reusable and avoid duplication. For example, our ROW_NUMBER deduplication logic could be converted into a reusable macro if multiple models required the same implementation.

```text

-- What is a Macro?

Answer:

A dbt Macro is a reusable Jinja-based function that generates SQL dynamically and helps eliminate repetitive logic across models.

```

## Difference Between Macro and Model


| Model | Macro |
|--------|--------|
| Produces table/view | Produces SQL code |
| Executed by `dbt run` | Called by models |
| Stores data | Generates logic |
| Creates objects in warehouse | Reusable template |
| Materializes as table/view/incremental model | Does not create tables directly |
| Contains business transformations | Contains reusable SQL/Jinja logic |
| Located inside `models/` folder | Located inside `macros/` folder |
| Used for data transformation | Used for code reusability |



## Difference between dbt run and dbt build

```text


| Feature | dbt run | dbt build |
|----------|----------|----------|
| Models | ✅ Executes models | ✅ Executes models |
| Tests | ❌ Does not run tests | ✅ Runs associated tests |
| Snapshots | ❌ Not executed | ✅ Can execute snapshots |
| Seeds | ❌ Not executed | ✅ Can execute seeds |
| Primary Use | Model execution | Full build & validation |

```


"dbt build is used to build and test the dbt project. It executes selected resources such as seeds, models, snapshots and tests in dependency order. It also respects test failures and upstream dependencies."

## 8. dbt docs generate

Purpose: Generates documentation for your dbt project.

Command:

dbt docs generate


What does it generate?

- Model documentation.
- Source documentation.
- Column descriptions.
- Model dependencies.
- DAG metadata.
- Test information.
- Database metadata, where available.

Example model documentation:

version: 2

models:
  - name: gold_customer_summary
    description: "Customer-level business summary"

    columns:
      - name: customer_id
        description: "Unique customer identifier"

      - name: total_policies
        description: "Total number of policies owned by customer"


After running:

dbt docs generate


dbt generates documentation artifacts, including:
target/
    catalog.json
    manifest.json
    index.html


"dbt docs generate generates documentation artifacts containing model metadata, descriptions, sources and dependency information for the dbt project."

## 9. dbt docs serve

Purpose: Starts a local web server to view the generated dbt documentation.

Command:

dbt docs serve


By default, the documentation is available at:

http://localhost:8080

You can open the URL in your browser and explore:
- Models.
- Sources.
- Columns.
- Dependencies.
- DAG lineage.
- Descriptions.



"dbt docs serve starts a local web server to view the documentation generated by dbt docs generate. It allows developers to explore models, metadata and DAG lineage visually."


## 10. Quick revision

- All 9 commands

Command	Simple meaning

- dbt debug	Check configuration and connection

- dbt deps	Install required packages

- dbt seed	Load CSV files into database

- dbt snapshot	Capture historical changes

- dbt run	Execute SQL models

- dbt test	Validate data quality

- dbt build	Build resources and run tests

- dbt docs generate	Generate project documentation

- dbt docs serve	Open documentation in browser

### 11. Real project execution sequence

For your Insurance project using PostgreSQL, Snowflake, Airflow and dbt, a typical workflow would look like this:

dbt execution workflow
1. dbt debug
   
   Verify Snowflake connection.

2. dbt deps
   
   Install required packages.

3. dbt seed
   
   Load reference CSV data.

4. dbt snapshot
   
   Capture historical changes.

5. dbt run
   
   Execute transformation models.

6. dbt test
   
   Validate data quality.

7. dbt build
   
   Execute an integrated build and validation workflow.

8. dbt docs generate
   
   Generate documentation.

9. dbt docs serve
   
   View documentation in the browser.


### ROW_NUMBER vs RANK vs DENSE_RANK


### Sample Dataset

| EMPLOYEE_ID | EMPLOYEE_NAME | DEPARTMENT | SALARY |
|------------|---------------|------------|--------|
| 101 | Vivek | IT | 10000 |
| 102 | Ankit | IT | 9000 |
| 103 | Rahul | IT | 9000 |
| 104 | Mohit | IT | 8000 |
| 105 | Priya | HR | 12000 |
| 106 | Neha | HR | 11000 |
| 107 | Pooja | HR | 11000 |
| 108 | Riya | HR | 10000 |


1. ROW_NUMBER()

```sql

SELECT
employee_name,
salary,
ROW_NUMBER() OVER
(
ORDER BY salary DESC
) AS rn
FROM employee;

```

Output

### ROW_NUMBER() Output

| EMPLOYEE_NAME | SALARY | ROW_NUMBER |
|--------------|--------|------------|
| Priya | 12000 | 1 |
| Neha | 11000 | 2 |
| Pooja | 11000 | 3 |
| Vivek | 10000 | 4 |
| Riya | 10000 | 5 |
| Ankit | 9000 | 6 |
| Rahul | 9000 | 7 |
| Mohit | 8000 | 8 |


- ROW_NUMBER always assigns a unique sequence number.

- Even duplicate salaries receive different numbers.

- Best for deduplication.


2. RANK()

```sql

SELECT
employee_name,
salary,
RANK() OVER
(
ORDER BY salary DESC
) AS rank_no
FROM employee;

```

### RANK() Output

```text

EMPLOYEE_NAME   SALARY   RANK
-----------------------------
Priya           12000      1
Neha            11000      2
Pooja           11000      2
Vivek           10000      4
Riya            10000      4
Ankit            9000      6
Rahul            9000      6
Mohit            8000      8

```

### Explanation

```text
1
2
2
4
4
6
6
8
```

- Ranks are skipped after duplicate values.

Example:

11000 appears twice and both employees get Rank = 2.

Therefore Rank = 3 is skipped.

Similarly, 10000 appears twice and both employees get Rank = 4.

Therefore Rank = 5 is skipped.

RANK skips numbers after ties.

- Rank 3 is skipped.

3. DENSE_RANK()

```sql

SELECT
employee_name,
salary,
DENSE_RANK() OVER
(
ORDER BY salary DESC
) AS dense_rank_no
FROM employee;

```

### DENSE_RANK() Output

```text

EMPLOYEE_NAME   SALARY   DENSE_RANK
-----------------------------------
Priya           12000          1
Neha            11000          2
Pooja           11000          2
Vivek           10000          3
Riya            10000          3
Ankit            9000          4
Rahul            9000          4
Mohit            8000          5

```

### Explanation

```text
1
2
2
3
3
4
4
5
```

```text 

No gaps after duplicate values.

Example:

11000 appears twice and both employees get DENSE_RANK = 2.

The next rank becomes 3.

Similarly, 10000 appears twice and both employees get DENSE_RANK = 3.

The next rank becomes 4.

Unlike RANK(), DENSE_RANK() does not skip numbers.

```

```text 

| Function | Behavior | Example Output |
|----------|----------|----------------|
| ROW_NUMBER() | Always generates unique numbers | 1, 2, 3, 4 |
| RANK() | Skips numbers after duplicates | 1, 2, 2, 4 |
| DENSE_RANK() | Does not skip numbers after duplicates | 1, 2, 2, 3 |

```

- Client Question

Which would you use for second highest salary?

Answer:

DENSE_RANK()

because duplicates are handled correctly.

WHERE dense_rank_no = 2

Neha
Pooja

Which would you use for Deduplication?

Answer

ROW_NUMBER()

It guarantees exactly one record.

ROW_NUMBER()
OVER
(
    PARTITION BY CUSTOMER_ID
    ORDER BY UPDATED_AT DESC
)


4. LAG()

SQL


### LAG() Example

#### SQL

```sql
SELECT
    employee_name,
    salary,
    LAG(salary) OVER
    (
        ORDER BY salary DESC
    ) AS previous_salary
FROM employee;
```

#### Output

```text
EMPLOYEE_NAME   SALARY   PREVIOUS_SALARY
----------------------------------------
Priya           12000    NULL
Neha            11000    12000
Pooja           11000    11000
Vivek           10000    11000
Riya            10000    10000
Ankit            9000    10000
Rahul            9000     9000
Mohit            8000     9000
```

#### Explanation

LAG() returns the value from the previous row within the window.

Example:

```text
Priya -> No previous row -> NULL

Neha  -> Previous salary is 12000

Pooja -> Previous salary is 11000

Vivek -> Previous salary is 11000
```

#### Interview Answer

```text
LAG() is used to compare the current row with the previous row.

Common use cases:

- Previous Month Sales
- Previous Day Revenue
- Customer Activity Comparison
- Trend Analysis
- Change Detection
```

Trend Analysis

Previous Month Revenue

Previous Day Sales

### LEAD() Example

#### SQL

```sql
SELECT
    employee_name,
    salary,
    LEAD(salary) OVER
    (
        ORDER BY salary DESC
    ) AS next_salary
FROM employee;
```

#### Output

```text
EMPLOYEE_NAME   SALARY   NEXT_SALARY
------------------------------------
Priya           12000    11000
Neha            11000    11000
Pooja           11000    10000
Vivek           10000    10000
Riya            10000     9000
Ankit            9000     9000
Rahul            9000     8000
Mohit            8000     NULL
```

#### Explanation

LEAD() returns the value from the next row within the window.

Example:

```text
Priya -> Next salary is 11000

Neha  -> Next salary is 11000

Pooja -> Next salary is 10000

Mohit -> No next row -> NULL
```

#### Common Use Cases

```text
Forecasting

Month-over-Month Analysis

Future Comparison

Next Transaction Analysis

Future Revenue Comparison

Customer Journey Analysis
```

#### Interview Answer

```text
LEAD() is used when we need to compare the current row with the next row.

It is commonly used in forecasting, trend analysis, next-period comparisons, and customer behavior analysis.
```

### FIRST_VALUE() Example

#### SQL

```sql
SELECT
    employee_name,
    salary,
    FIRST_VALUE(salary)
    OVER
    (
        ORDER BY salary DESC
    ) AS highest_salary
FROM employee;
```

#### Output

```text
EMPLOYEE_NAME   SALARY   HIGHEST_SALARY
---------------------------------------
Priya           12000          12000
Neha            11000          12000
Pooja           11000          12000
Vivek           10000          12000
Riya            10000          12000
Ankit            9000          12000
Rahul            9000          12000
Mohit            8000          12000
```

#### Explanation

```text
FIRST_VALUE() returns the first value from the window.

Since the data is ordered by SALARY DESC,

the first value is always 12000.

Therefore every row gets 12000 as HIGHEST_SALARY.
```

#### Common Use Cases

```text
Highest Salary Analysis

Top Revenue Analysis

Best Selling Product

Maximum Value Comparison
```

---

### LAST_VALUE() Example

#### SQL

```sql
SELECT
    employee_name,
    salary,
    LAST_VALUE(salary)
    OVER
    (
        ORDER BY salary DESC
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND UNBOUNDED FOLLOWING
    ) AS lowest_salary
FROM employee;
```

#### Output

```text
EMPLOYEE_NAME   SALARY   LOWEST_SALARY
--------------------------------------
Priya           12000          8000
Neha            11000          8000
Pooja           11000          8000
Vivek           10000          8000
Riya            10000          8000
Ankit            9000          8000
Rahul            9000          8000
Mohit            8000          8000
```

#### Explanation

```text
LAST_VALUE() returns the last value from the window.

The lowest salary is 8000.

Therefore every row gets 8000 as LOWEST_SALARY.
```

#### Common Use Cases

```text
Minimum Salary Analysis

Lowest Revenue Comparison

Worst Performing Product

Bottom Ranked Records
```

---

### NTILE() Example

#### SQL

```sql
SELECT
    employee_name,
    salary,
    NTILE(4)
    OVER
    (
        ORDER BY salary DESC
    ) AS quartile
FROM employee;
```

#### Output

```text
EMPLOYEE_NAME   SALARY   QUARTILE
---------------------------------
Priya           12000        1
Neha            11000        1
Pooja           11000        2
Vivek           10000        2
Riya            10000        3
Ankit            9000        3
Rahul            9000        4
Mohit            8000        4
```

#### Explanation

```text
NTILE(4) divides the dataset into 4 equal groups.

Quartile 1 = Highest values

Quartile 4 = Lowest values
```

#### Common Use Cases

```text
Customer Segmentation

Risk Categories

Quartile Analysis

Revenue Classification

Sales Performance Grouping

Credit Score Classification
```

#### Interview Answer

```text
NTILE() is used when we need to divide records into equal-sized groups.

For example:

Top 25% Customers
Top 25% Products
High Risk vs Low Risk Segments
```

Most Important Client Question

Q. You have 100 million records and duplicate business keys. Which window function would you use?

Answer

 
ROW_NUMBER()

Example:

```sql

ROW_NUMBER()
OVER
(
PARTITION BY CUSTOMER_ID
ORDER BY UPDATED_AT DESC
)

```

Reason:

 
RANK and DENSE_RANK may return multiple rows.

ROW_NUMBER guarantees exactly one latest record.

Therefore it is the best choice for CDC deduplication and MERGE operations.

use ROW_NUMBER()?

Answer

No, I would not use ROW_NUMBER() unless there is a business requirement.

Because:

 
- ROW_NUMBER()

- RANK()

- DENSE_RANK()


are window functions.

Window functions require:

Sorting

Partitioning

Additional compute

On 100 million records, unnecessary window functions increase processing time and cost.

Scenario 1: No Duplicates

Suppose:

 
CUSTOMER_ID


1
2
3
4
5

All records are already unique.

Then:

SQL
SELECT *
FROM CUSTOMER;

is better than:

```sql

SELECT *,
ROW_NUMBER() OVER (
PARTITION BY CUSTOMER_ID
ORDER BY UPDATED_AT DESC
) RN
FROM CUSTOMER;

```

because the second query performs unnecessary work.

Client Follow-up Question

Q. Then when should ROW_NUMBER be used?

Answer

Use ROW_NUMBER() when:

 
Need Deduplication


Need Latest Record


Need Top N Records


Need First Record Per Group

Examples:

```sql

ROW_NUMBER()
OVER
(
PARTITION BY CUSTOMER_ID
ORDER BY UPDATED_AT DESC
)

```

Keep latest customer record.

Scenario 2: Need Top Employee Per Department

Use ROW_NUMBER

```sql

SELECT *
FROM
(
SELECT *,
ROW_NUMBER() OVER
(
PARTITION BY DEPARTMENT
ORDER BY SALARY DESC
) RN
FROM EMPLOYEE
)
WHERE RN = 1;

```

Scenario 3: Need Second Highest Salary

Use DENSE_RANK

```sql

SELECT *
FROM
(
SELECT *,
DENSE_RANK() OVER
(
ORDER BY SALARY DESC
) DR
FROM EMPLOYEE
)
WHERE DR = 2;

```

Scenario 4: Need Salary Ranking

Use RANK

```sql

SELECT *,
RANK() OVER
(
ORDER BY SALARY DESC
) RANK_NO
FROM EMPLOYEE;

```

Best Interview Answer

If the client asks:

You have 100 million records and there are no duplicates. Will you use ROW_NUMBER?

Answer:

No. If the data is already unique and there is no requirement for ranking, deduplication, or top-N selection, I would avoid ROW_NUMBER because window functions introduce sorting and partitioning overhead. For large datasets, I prefer the simplest query that satisfies the requirement. I use ROW_NUMBER only when deduplication or latest-record selection is required.




Q. You have 100 million records and there are NO duplicates. How would you optimize the query?

❌ Not Recommended

If data is already unique:

SQL

SELECT *,
ROW_NUMBER() OVER
(
PARTITION BY CUSTOMER_ID
ORDER BY UPDATED_AT DESC
) AS RN
FROM CUSTOMER;

Reason:

 
Unnecessary Sort
Unnecessary Partition
High Compute Cost
More Memory Usage

For 100M rows this becomes expensive.

Scenario 1: Data Already Unique

Suppose:

 
CUSTOMER_ID

1
2
3
4
...
100 Million Records

Then use:

```sql

SELECT
CUSTOMER_ID,
CUSTOMER_NAME,
UPDATED_AT
FROM CUSTOMER;

```

This is the most efficient solution.

Scenario 2: Incremental CDC Processing (Your Project)

Instead of scanning 100M records:


```sql

SELECT *
FROM CUSTOMER
WHERE UPDATED_AT > :LAST_WATERMARK;

```

This is what you implemented.

Interview Answer

For large datasets I avoid full table scans. I would use incremental extraction using an UPDATED_AT watermark so that only changed records are processed.

Example:

```sql

SELECT *
FROM CUSTOMERS
WHERE UPDATED_AT > :LAST_PROCESSED_TIMESTAMP;

```

Scenario 3: Find Latest Record But No Duplicates

Suppose customer records are unique and you want the latest update:

```sql

SELECT *
FROM CUSTOMER
ORDER BY UPDATED_AT DESC
LIMIT 1;

```

Don't use:

ROW_NUMBER()

unless required.

Scenario 4: Need Top 10 Highest Salaries

Use:

```sql

SELECT *
FROM EMPLOYEE
ORDER BY SALARY DESC
LIMIT 10;

Better than:


SELECT *
FROM
(
SELECT *,
ROW_NUMBER() OVER
(
ORDER BY SALARY DESC
) RN
FROM EMPLOYEE
)
WHERE RN <= 10;


```

for simple top-N retrieval.

Scenario 5: Duplicates Exist

Now ROW_NUMBER becomes useful.

```sql

SELECT *
FROM
(
SELECT *,
ROW_NUMBER() OVER
(
PARTITION BY CUSTOMER_ID
ORDER BY UPDATED_AT DESC
) RN
FROM CUSTOMER
)
WHERE RN = 1;

```

This is exactly what you implemented in Snowflake Tasks.

Interview Gold Answer


We have 100 million records. Which is better: ROW_NUMBER, RANK, DENSE_RANK?

Answer:

It depends on the business requirement.

If records are already unique, I would not use any ranking function because window functions require sorting and add processing overhead.

For CDC deduplication I would use ROW_NUMBER because it guarantees exactly one record per business key.

For salary ranking I would use RANK or DENSE_RANK.

For second-highest salary I prefer DENSE_RANK because it handles ties without gaps.

My primary principle is: use the simplest query that satisfies the business requirement.




Q. Why Streams Instead of Querying Bronze Directly?
Answer

Snowflake Streams capture only the data that has changed since the last consumption.

Benefits
Processes only changed records
Reduces compute cost
Eliminates unnecessary full table scans
Improves CDC efficiency
Supports near real-time processing
Interview Answer

I used Streams because they automatically track INSERT, UPDATE, and DELETE operations. Instead of scanning the entire Bronze table repeatedly, downstream processes consume only changed records, making the CDC pipeline more efficient and cost-effective.

### Q. Why Tasks Instead of Airflow for the Silver Layer?

Answer

- Apache Airflow and Snowflake Tasks serve different purposes.

- Airflow	Snowflake Tasks

- Workflow Orchestration	Data Processing Automation

- Manages External Systems	Runs Inside Snowflake

- Handles Scheduling Across Platforms	Executes SQL Near Data

- Ideal for Ingestion	Ideal for Transformations

-  Airflow orchestrates the overall pipeline, while Snowflake Tasks process data inside Snowflake. 
-  This reduces data movement, lowers latency, and leverages Snowflake compute resources efficiently.

### Q. What Happens If a Task Fails?

Answer

- A failed task stops processing until the issue is resolved.

- Monitoring Options

- Task History

- Query History

- Information Schema Views

- Account Usage Views

- Recovery Approach

1. Review Task History
2. Check Error Message
3. Fix SQL Logic
4. Resume or Re-run Task


If a Task fails, I investigate the failure using Task History and Query History. After identifying the root cause, I fix the issue and rerun the task. Snowflake provides detailed execution logs which make troubleshooting straightforward.

### Q. Why MERGE Instead of INSERT?

Answer

MERGE supports multiple operations in a single statement.

MERGE Capabilities
INSERT
UPDATE
DELETE (optional)

Example

```sql

MERGE INTO TARGET T
USING SOURCE S
ON T.CUSTOMER_ID = S.CUSTOMER_ID

WHEN MATCHED THEN
UPDATE SET T.NAME = S.NAME

WHEN NOT MATCHED THEN
INSERT
(
CUSTOMER_ID,
NAME
)
VALUES
(
S.CUSTOMER_ID,
S.NAME
);

```
### Answer

MERGE is ideal for CDC pipelines because it can insert new records and update existing records in a single operation, eliminating the need for separate INSERT and UPDATE statements.

### Q. Difference Between Fact and Dimension Tables?

### Answer

| Dimension Table | Fact Table |
|----------------|------------|
| Stores descriptive information | Stores measurable events |
| Contains attributes | Contains metrics |
| Usually smaller in size | Usually larger in size |
| Used for filtering and grouping | Used for aggregations and calculations |
| Example: Customers | Example: Claims |
| Example: Agents | Example: Transactions |
| Example: Policies | Example: Sales |

### Project Example

| Dimension Tables | Fact Tables |
|------------------|------------|
| DIM_CUSTOMERS | FCT_CLAIMS |
| DIM_AGENTS | Claim Metrics |
| DIM_POLICIES | Claim Amount |
| Customer Attributes | Business Transactions |

### Answer

A Dimension table contains descriptive business information such as customer details, agent details, or policy information.

A Fact table contains measurable business events such as claims, transactions, revenue, or sales.

In my project:

- `DIM_CUSTOMERS` stores customer information.
- `DIM_AGENTS` stores agent information.
- `DIM_POLICIES` stores policy information.
- `FCT_CLAIMS` stores claim transactions and business metrics.

Fact tables are typically larger and contain numerical measures, while Dimension tables provide context for analysis.

Answer

Dimension tables store descriptive business attributes, whereas Fact tables store measurable business transactions and metrics.

### Q. Why Did You Choose SCD Type 2 Instead of Type 1?

### Answer

The business requirement was to preserve historical data.

| SCD Type 1 | SCD Type 2 |
|------------|------------|
| Overwrites old values | Preserves old values |
| No history maintained | Full history maintained |
| Stores current state only | Stores all versions |
| Simpler implementation | More suitable for auditing |
| Historical data is lost | Historical data is retained |
| Good for current-state reporting | Good for trend and historical analysis |

### Example

Suppose a customer changes city:

```text
Customer 1

Chicago
    ↓

Mumbai
    ↓

Bangalore

With SCD Type 2:

All three versions are preserved.

```
### Answer

I selected SCD Type 2 because business users needed historical tracking. Type 1 would overwrite previous values and lose change history.

### Q. Difference Between dbt Snapshot and Incremental Model?

### Answer

| dbt Snapshot | Incremental Model |
|-------------|------------------|
| Preserves history | Does not preserve history |
| Implements SCD Type 2 | Optimizes processing |
| Creates multiple versions of a record | Maintains only the latest version |
| Used for auditing and compliance | Used for performance optimization |
| Tracks changes over time | Processes only new or changed records |
| Stores historical data | Stores current data state |
| Useful for trend analysis | Useful for faster data loading |

### Example

#### dbt Snapshot

Customer changes city:

```text
Chicago
   ↓
Mumbai
   ↓
Bangalore


Answer :

Snapshots are used when history must be preserved. Incremental models are used when only new or changed records need processing for performance optimization.
```

### SQL Scenario Questions

### Q. Find Nth Highest Salary

```sql

SELECT *
FROM
(
SELECT *,
DENSE_RANK() OVER
(
ORDER BY SALARY DESC
) AS DR
FROM EMPLOYEE
)
WHERE DR = N;
```

Answer:

DENSE_RANK is preferred because it handles duplicate salaries correctly without skipping ranks.

```sql

### Q. Running Total

SELECT
EMPLOYEE_ID,
SALARY,
SUM(SALARY)
OVER
(
ORDER BY EMPLOYEE_ID
) AS RUNNING_TOTAL
FROM EMPLOYEE;
```

Answer

Running totals are commonly used in financial reporting, sales trend analysis, and cumulative KPI calculations.

### Q. Difference Between WHERE and HAVING?

### Answer

| WHERE | HAVING |
|--------|--------|
| Filters rows before aggregation | Filters rows after aggregation |
| Cannot use aggregate functions directly | Can use aggregate functions |
| Executes before GROUP BY | Executes after GROUP BY |
| Works on individual rows | Works on grouped data |
| Used to filter source records | Used to filter aggregated results |

### Example Using WHERE

```sql
SELECT *
FROM EMPLOYEE
WHERE SALARY > 10000;

```


Example

```sql

SELECT *
FROM EMPLOYEE
WHERE SALARY > 10000;


SELECT DEPARTMENT,
COUNT(*)
FROM EMPLOYEE
GROUP BY DEPARTMENT
HAVING COUNT(*) > 5;

```

### Answer

WHERE filters individual records before grouping, whereas HAVING filters aggregated results after GROUP BY execution.

### Q. Difference Between CTE and Subquery?

### Answer

| CTE (Common Table Expression) | Subquery |
|------------------------------|----------|
| Improves readability | Can become complex for large queries |
| Can be referenced multiple times | Typically used once |
| Easier to debug and maintain | Harder to debug |
| Better for complex transformations | Better for simple logic |
| Improves query organization | Query can become nested |
| Defined using WITH clause | Written inside SELECT, FROM, or WHERE clause |
| Preferred in ETL/Data Engineering projects | Often used for simple filtering |

### CTE Example 1

```sql
WITH HIGH_SALARY_EMPLOYEES AS
(
    SELECT *
    FROM EMPLOYEE
    WHERE SALARY > 10000
)
SELECT *
FROM HIGH_SALARY_EMPLOYEES;

```

### CTE Example 2

```sql
WITH HIGH_SALARY AS
(
SELECT *
FROM EMPLOYEE
WHERE SALARY > 10000
)
SELECT *
FROM HIGH_SALARY;


```
Answer

I prefer CTEs for complex transformations because they improve readability and maintainability.

### Q. Delete Duplicate Records Using ROW_NUMBER()

```sql
WITH CTE AS
(
SELECT *,
ROW_NUMBER() OVER
(
PARTITION BY CUSTOMER_ID
ORDER BY UPDATED_AT DESC
) AS RN
FROM CUSTOMER
)
DELETE FROM CTE
WHERE RN > 1;
```

ROW_NUMBER is the safest approach for duplicate removal because it guarantees exactly one surviving record for each business key.



### Q. Why Did You Use ROW_NUMBER() Instead of RANK() or DENSE_RANK()?

### Answer

| Function | Returns Exactly One Record Per Group? | Suitable for Deduplication? |
|----------|--------------------------------------|-----------------------------|
| ROW_NUMBER() | ✅ Yes | ✅ Yes |
| RANK() | ❌ No | ❌ No |
| DENSE_RANK() | ❌ No | ❌ No |

### Example Dataset

| CUSTOMER_ID | UPDATED_AT |
|------------|------------|
| 1 | 2026-12-01 10:00:00 |
| 1 | 2026-12-01 12:00:00 |
| 1 | 2026-12-01 14:00:00 |

### ROW_NUMBER()

```sql
SELECT
    CUSTOMER_ID,
    UPDATED_AT,
    ROW_NUMBER() OVER
    (
        PARTITION BY CUSTOMER_ID
        ORDER BY UPDATED_AT DESC
    ) AS RN
FROM CUSTOMER;
```


### Answer

In my Snowflake CDC implementation, I used ROW_NUMBER because it guarantees exactly one latest record per business key. RANK and DENSE_RANK can return multiple records when ties exist, which would cause MERGE failures. This was the exact solution I implemented to resolve duplicate-row errors in Snowflake Tasks.