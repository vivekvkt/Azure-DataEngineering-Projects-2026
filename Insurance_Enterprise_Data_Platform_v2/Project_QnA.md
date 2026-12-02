<h2 align="center">🏗️ Interview Questions</h2>

<p align="center">
<img src="https://github.com/vivekvkt/Azure-DataEngineering-Projects-2026/blob/main/Insurance_Enterprise_Data_Platform_v2/architecture/Insurance_Enterprise_Data_Platform_Architecture.png" alt="Insurance Enterprise Data Platform Architecture" width="900">
</p>

1. Explain Your Project (Most Important)
Q. Explain your Insurance Enterprise Data Platform.
Answer

I built an end-to-end Insurance Enterprise Data Platform using PostgreSQL, Apache Airflow, Snowflake, dbt, and Power BI.

The source data resides in PostgreSQL. Apache Airflow orchestrates a CDC pipeline using a watermark-based incremental loading strategy. Changed data is loaded into Snowflake Bronze tables.

Snowflake Streams capture the changes automatically and Snowflake Tasks process those changes using MERGE statements.

The Silver layer contains cleaned and deduplicated dimension and fact tables. I implemented ROW_NUMBER-based deduplication to avoid duplicate merge records.

dbt Snapshots are used for SCD Type 2 history tracking and Gold models generate business KPIs.

Finally, Power BI consumes the Gold layer for reporting and dashboards.

2. Why CDC?
Q. Why didn't you do full load every day?
Answer

Full loads become expensive and inefficient as data volume increases.

CDC allows us to process only new or changed records.

Benefits:

Less compute cost
Faster execution
Reduced network transfer
Better scalability
3. What CDC Strategy Did You Use?
Q. Which CDC mechanism did you implement?
Answer

I used watermark-based CDC.

The source tables contain an updated_at column.

Airflow stores the last processed watermark and extracts only rows with:

SQL
updated_at > last_watermark

This provides incremental processing without full table scans.

4. What Are Snowflake Streams?
Q. Explain Snowflake Streams.
Answer

Streams are Snowflake objects that track data changes occurring in a table.

They record:

Inserts
Updates
Deletes

Streams allow downstream processes to consume only changed records.

5. What Are Snowflake Tasks?
Q. Explain Snowflake Tasks.
Answer

Tasks are Snowflake's scheduling mechanism.

They automate SQL execution on a schedule.

In my project, Tasks read from Streams and populate Silver tables using MERGE statements every 5 minutes.

6. Difference Between Stream and Task
Q. Difference between Stream and Task?
Answer
Stream	Task
Captures changes	Executes processing
CDC object	Scheduler
Stores changed records	Runs SQL
Tracks DML	Automates pipelines

Simple explanation:

Plain Text
Stream = What changed?
 
Task = What should I do with the change?
7. Duplicate Row Problem
Q. What issue did you face?
Answer

I faced:

Plain Text
Duplicate row detected during DML action

while performing MERGE operations.

Q. Why did it happen?
Answer

Multiple records for the same business key existed inside the Stream.

Example:

Plain Text
CUSTOMER_ID=1
CUSTOMER_ID=1
CUSTOMER_ID=1

MERGE requires one source record per target key.

Q. How did you solve it?
Answer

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

8. Bronze vs Silver vs Gold
Q. Explain Medallion Architecture.
Answer
Bronze
Plain Text
Raw data
No transformation
Silver
Plain Text
Cleaned
Standardized
Deduplicated
Business-ready
Gold
Plain Text
Aggregated
Analytics Layer
Reporting
KPIs
9. What Is SCD Type 2?
Q. Explain SCD Type 2.
Answer

SCD Type 2 preserves historical versions of records.

Example:

Customer moves:

Plain Text
New York

to

Plain Text
Mumbai

Instead of overwriting, a new version is inserted.

10. How Did You Implement SCD Type 2?
Answer

I used dbt Snapshots.

Snapshots create history tables with:

Plain Text
DBT_VALID_FROM
DBT_VALID_TO
DBT_SCD_ID

allowing complete historical tracking.

11. Show SCD Example
Answer
Plain Text
Customer_ID City Valid_From Valid_To
 
1 Chicago 2026-12-01 2026-12-02
 
1 Mumbai 2026-12-02 2026-12-03
 
1 Bangalore 2026-12-03 NULL

Current record:

Plain Text
DBT_VALID_TO IS NULL
12. What dbt Tests Did You Create?
Answer

I implemented:

Plain Text
Unique Tests
 
Not Null Tests

Example:

YAML
customer_id:
- unique
- not_null
13. How Many Tests Passed?
Answer

I implemented 20 data quality tests and all tests passed successfully.

14. What Gold Models Did You Build?
Answer
Agent Performance
Plain Text
Total Claims
Total Approved Amount
 
Claim Summary
Plain Text
Claims by Status
Fraud Analytics
Plain Text
Fraud Cases
Fraud Amount
 
Revenue KPIs
Plain Text
Premium Revenue
Coverage Revenue
15. Why Snowflake?
Answer

Snowflake provides:

Separation of compute and storage
Auto-scaling
Streams and Tasks
Semi-structured data support
High concurrency
16. What Is the End-to-End Flow?
Answer
Plain Text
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
Final Client Round Question
Q. What are you most proud of in this project?
Answer

The most challenging part was implementing CDC using Snowflake Streams and Tasks and handling duplicate records during MERGE operations.

I resolved the issue using ROW_NUMBER-based deduplication and successfully implemented SCD Type 2 history tracking using dbt Snapshots.

This helped me understand enterprise-grade data engineering patterns used in real production environments.

Interview Tip

If they ask:

"Did you really build this yourself?"

Confidently explain:

Plain Text
CDC Flow
Streams
Tasks
Deduplication
Snapshots
dbt Tests