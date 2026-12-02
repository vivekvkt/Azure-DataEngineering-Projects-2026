<h2 align="center">🏗️ Interview Questions</h2>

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

SQL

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

###Answer

I added ROW_NUMBER deduplication:

SQL
ROW_NUMBER() OVER
(
PARTITION BY CUSTOMER_ID
ORDER BY UPDATED_AT DESC
)

Then:

SQL
WHERE RN = 1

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

|Customer_ID        |City       |Valid_From   |Valid_To
 
1                   Chicago      2026-12-01     2026-12-02
 
1                   Mumbai       2026-12-02     2026-12-03
 
1                   Bangalore    2026-12-03     NULL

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
## 13. How Many Tests Passed?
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

SQL
ROW_NUMBER() OVER
(
PARTITION BY CUSTOMER_ID
ORDER BY UPDATED_AT DESC
) RN

Then I selected:

SQL
WHERE RN = 1
 

- Only the latest record is used.

- This completely eliminated duplicate MERGE failures.

## 13. Why ROW_NUMBER?

### Q13. Why ROW_NUMBER?

### Answer

- ROW_NUMBER helps identify duplicate records.

### Example:

SQL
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

##21. How Many Tests Passed?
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

Use CDC instead of Full Loads
 
Partition Workloads
 
Incremental Models
 
Warehouse Scaling
 
Automated Monitoring
 

The architecture is already based on incremental processing.

## 27. Security Question

### Q27. Did you implement security?

### Answer

Yes.

I implemented:


RBAC
 
Role-Based Access Control
 
Schema-Level Permissions

inside Snowflake.

## 28. Monitoring Question

### Q28. How do you monitor failures?

### Answer

Using:

Airflow DAG Monitoring
 
Task History
 
Snowflake Query History
 
dbt Test Results

## 29. If Starting Again What Would You Improve?

### Answer

I'd add:


GitHub Actions CI/CD
 
Data Freshness Tests
 
Great Expectations
 
Enterprise Monitoring
 
Metadata Management

##30. Final Client Question

### Q30. What are you most proud of?

### Answer

The most challenging and valuable part was implementing CDC using Snowflake Streams and Tasks.

I encountered duplicate MERGE issues, designed a ROW_NUMBER-based deduplication solution, successfully implemented SCD Type 2 snapshots, and validated the pipeline with 20 passing dbt tests.

The project gave me hands-on experience with enterprise-grade data engineering patterns used in production systems.

5-Minute Interview Summary

If a client says:

"Explain your project in 5 minutes."

Use this:


PostgreSQL stores insurance data.
 
Airflow runs a CDC DAG that extracts only changed records using a watermark strategy.
 
The data lands in Snowflake Bronze.
 
Snowflake Streams capture changes and Tasks process them automatically.
 
Silver layer stores cleaned and deduplicated dimensions and facts.
 
dbt Snapshots implement SCD Type 2 historical tracking.
 
Gold models generate business KPIs.
 
dbt tests ensure data quality.
 
Power BI consumes Gold models for reporting.
 
I also solved duplicate MERGE issues using ROW_NUMBER-based deduplication