PostgreSQL
      ↓
CDC Airflow DAG
      ↓
Snowflake BRONZE
      ↓
Streams
      ↓
Tasks
      ↓
SILVER

--Test 1: Record Current Counts
--PostgreSQL
SELECT COUNT(*) FROM operational.customers;
SELECT COUNT(*) FROM operational.agents;
SELECT COUNT(*) FROM operational.policies;
SELECT COUNT(*) FROM operational.claims;

--Snowflake Bronze
SELECT COUNT(*) FROM BRONZE.CUSTOMERS;
SELECT COUNT(*) FROM BRONZE.AGENTS;
SELECT COUNT(*) FROM BRONZE.POLICIES;
SELECT COUNT(*) FROM BRONZE.CLAIMS;

--Streams
SELECT COUNT(*) FROM CUSTOMER_STREAM;
SELECT COUNT(*) FROM AGENT_STREAM;
SELECT COUNT(*) FROM POLICY_STREAM;
SELECT COUNT(*) FROM CLAIM_STREAM;

--Silver
SELECT COUNT(*) FROM SILVER.DIM_CUSTOMERS;
SELECT COUNT(*) FROM SILVER.DIM_AGENTS;
SELECT COUNT(*) FROM SILVER.DIM_POLICIES;
SELECT COUNT(*) FROM SILVER.FCT_CLAIMS;

-- potgres
--Test 2: Insert New Customer

INSERT INTO operational.customers
(
 first_name,
 last_name,
 gender,
 date_of_birth,
 email,
 phone,
 address,
 city,
 state,
 zip_code
)
VALUES
(
 'Michael',
 'Brown',
 'Male',
 '1987-05-23',
 'michael.brown@email.com',
 '9991112222',
 '123 Broadway Street',
 'New York',
 'NY',
 '10001'
);

--Test 3: Insert New Agent

INSERT INTO operational.agents
(
 agent_name,
 license_number,
 region,
 phone,
 email,
 hire_date,
 commission_rate
)
VALUES
(
 'Sarah Wilson',
 'LIC99001',
 'North',
 '9991113333',
 'sarah.wilson@insurance.com',
 CURRENT_DATE,
 9.50
);

--Test 4: Run CDC DAG Wait until:SUCCESS

--Test 5: Verify Bronze
SELECT COUNT(*)
FROM BRONZE.CUSTOMERS;

SELECT COUNT(*)
FROM BRONZE.AGENTS;

--Test 6: Verify Streams

SELECT COUNT(*)
FROM CUSTOMER_STREAM;

SELECT COUNT(*)
FROM AGENT_STREAM;

SELECT *
FROM CUSTOMER_STREAM;

SELECT *
FROM AGENT_STREAM;
Check:METADATA$ACTION INSERT


--Test 7: Verify Task Execution
SELECT *
FROM TABLE(
INFORMATION_SCHEMA.TASK_HISTORY()
)
ORDER BY SCHEDULED_TIME DESC;

--Test 8: Verify Silver
SELECT *
FROM SILVER.DIM_CUSTOMERS
ORDER BY CUSTOMER_ID DESC
LIMIT 5;

--Verify: Michael Brown

SELECT *
FROM SILVER.DIM_AGENTS
ORDER BY AGENT_ID DESC
LIMIT 5;
--Sarah Wilson

--PostgreSQL:
--Test 9: Update Existing Customer
UPDATE operational.customers
SET city = 'Houston'
WHERE customer_id = 1;

--Run CDC DAG again.
--Verify Stream:
SELECT *
FROM CUSTOMER_STREAM;

--Verify Silver
SELECT
 customer_id,
 city
FROM SILVER.DIM_CUSTOMERS
WHERE customer_id = 1;
--Houston

--Test 10: Monitoring Validation
--Query History

SELECT *
FROM TABLE(
INFORMATION_SCHEMA.QUERY_HISTORY()
)
ORDER BY START_TIME DESC;

--Task History
SELECT *
FROM TABLE(
INFORMATION_SCHEMA.TASK_HISTORY()
)
ORDER BY SCHEDULED_TIME DESC;

--Pipeline Health
pipeline_health.sql - Verify counts match.

Success Criteria
You pass when:

✅ PostgreSQL receives new record

✅ CDC DAG loads only new/updated data

✅ Bronze updated

✅ Stream detects changes

✅ Task executes

✅ Silver updates automatically

✅ Monitoring shows activity

✅ No manual SQL needed after DAG run

Architecture Proven:
PostgreSQL
      ↓
CDC DAG
      ↓
BRONZE
      ↓
STREAMS
      ↓
TASKS
      ↓
SILVER


-- after chaning duplicacy to deduplicacy in task
--Step 1 - Reset Streams (Recommended)
--Since old duplicate records already exist in streams:
CREATE OR REPLACE STREAM CUSTOMER_STREAM
ON TABLE BRONZE.CUSTOMERS;

CREATE OR REPLACE STREAM AGENT_STREAM
ON TABLE BRONZE.AGENTS;

CREATE OR REPLACE STREAM POLICY_STREAM
ON TABLE BRONZE.POLICIES;

CREATE OR REPLACE STREAM CLAIM_STREAM
ON TABLE BRONZE.CLAIMS;

--Step 2 - Verify Streams Empty
SELECT COUNT(*) FROM CUSTOMER_STREAM;
--0
SELECT COUNT(*) FROM AGENT_STREAM;
--0
SELECT COUNT(*) FROM POLICY_STREAM;
--0
SELECT COUNT(*) FROM CLAIM_STREAM;
--0

--Step 3 - Record Current Counts
--PostgreSQL

SELECT COUNT(*) FROM operational.customers;
--34

SELECT COUNT(*) FROM operational.agents;
--8

SELECT COUNT(*) FROM operational.policies;
--10

SELECT COUNT(*) FROM operational.claims;
--10


-- snowflake
--Bronze
SELECT COUNT(*) FROM BRONZE.CUSTOMERS;
--34

SELECT COUNT(*) FROM BRONZE.AGENTS;
--8

SELECT COUNT(*) FROM BRONZE.POLICIES;
--10

SELECT COUNT(*) FROM BRONZE.CLAIMS;
--10;

---Silver

SELECT COUNT(*) FROM SILVER.DIM_CUSTOMERS;
--64
SELECT COUNT(*) FROM SILVER.DIM_AGENTS;
--13
SELECT COUNT(*) FROM SILVER.DIM_POLICIES;
--20
SELECT COUNT(*) FROM SILVER.FCT_CLAIMS;
--30
-- insert in postgresql
INSERT INTO operational.customers
(
 first_name,
 last_name,
 gender,
 date_of_birth,
 email,
 phone,
 address,
 city,
 state,
 zip_code
)
VALUES
(
 'Alex',
 'Johnson',
 'Male',
 '1990-08-12',
 'alex.johnson@test.com',
 '9000000011',
 '100 Main Street',
 'Seattle',
 'Washington',
 '98101'
);

INSERT INTO operational.agents
(
 agent_name,
 license_number,
 region,
 phone,
 email,
 hire_date,
 commission_rate
)
VALUES
(
 'Laura Green',
 'LIC10001',
 'West',
 '9000000022',
 'laura.green@insurance.com',
 CURRENT_DATE,
 10.5
);


--Step 6 - Run CDC DAG
etl_postgres_to_snowflake_cdc

--Step 7 - Verify Bronze
--Step 7 - Verify Bronze
SELECT COUNT(*) FROM BRONZE.CUSTOMERS;
--35
SELECT COUNT(*) FROM BRONZE.AGENTS;
--10;

--Step 8 - Verify Streams
SELECT COUNT(*) FROM CUSTOMER_STREAM;
--0
SELECT COUNT(*) FROM AGENT_STREAM;
--0


--Step 9 - Verify Stream Data

SELECT
    CUSTOMER_ID,
    METADATA$ACTION
FROM CUSTOMER_STREAM;
-- empty
SELECT
    AGENT_ID,
    METADATA$ACTION
FROM AGENT_STREAM;
--empty


--Step 11 - Verify Silver
--Step 11 - Verify Silver
SELECT *
FROM SILVER.DIM_CUSTOMERS
WHERE FULL_NAME = 'Alex Johnson';
--35	Alex Johnson	alex.johnson@test.com	9000000011	1990-08-12	Male	Seattle	Washington	98101	1878822-08-12	36	2026-11-30 08:02:44.671
SELECT *
FROM SILVER.DIM_AGENTS
WHERE AGENT_NAME = 'Laura Green';
10	Laura Green	LIC10001	laura.green@insurance.com	9000000022	West	2026-11-30	11	0	2026-11-30 08:03:37.95510
9	Laura Green	LIC10001	laura.green@insurance.com	9000000022	West	2026-11-30	11	0	2026-11-30 08:03:37.955


UPDATE operational.customers
SET city = 'Houston'
WHERE customer_id = 1;

SELECT
 customer_id,
 city
FROM SILVER.DIM_CUSTOMERS
WHERE customer_id = 1;

-- 1	New York1
-- 1	New York

------- Testing part 2-----
-- Testing part 2 --------------------
SELECT
    customer_id,
    city,
    updated_at
FROM operational.customers
WHERE customer_id = 1;
--1	Houston	2026-11-14 21:43:38.677

UPDATE operational.customers
SET
    city='Houston',
    updated_at=CURRENT_TIMESTAMP
WHERE customer_id=1;

-- run dag again 
-- check again
SELECT
    customer_id,
    city
FROM SILVER.DIM_CUSTOMERS
WHERE customer_id=1;

SELECT
    customer_id,
    city
FROM SILVER.DIM_CUSTOMERS
WHERE customer_id=1;
1	Houston
1	Houston



Test SCD Type 2
You already have a perfect test case.
Update PostgreSQL:
UPDATE operational.customers
SET
    city='Chicago',
    updated_at=CURRENT_TIMESTAMP
WHERE customer_id=1;

--Run:CDC DAG

Wait for tasks.
Run:dbt snapshot

Verify History
SELECT
    customer_id,
    city,
    dbt_valid_from,
    dbt_valid_to
FROM SNAPSHOTS.CUSTOMER_SNAPSHOT
WHERE customer_id = 1
ORDER BY dbt_valid_from;


-- Verify Snapshot Metadata
-- Now Perform the Real Snapshot Test
-- You already tested CDC.
-- Now test historical tracking.


-- Step 1
-- Update PostgreSQL:
UPDATE operational.customers
SET
    city = 'Chicago',
    updated_at = CURRENT_TIMESTAMP
WHERE customer_id = 1;

-- Step 2
-- Run CDC DAG
etl_postgres_to_snowflake_cdc

-- Step 3
-- Verify Silver
SELECT
    customer_id,
    city
FROM SILVER.DIM_CUSTOMERS
WHERE customer_id = 1;

-- Step 4
-- Run Snapshot Again
-- Inside dbt container:
dbt snapshot

-- Step 5
-- Check History
SELECT
    customer_id,
    city,
    dbt_valid_from,
    dbt_valid_to
FROM SNAPSHOTS.CUSTOMER_SNAPSHOT
WHERE customer_id = 1
ORDER BY dbt_valid_from;



---first identify duplicates:
SELECT customer_id, COUNT(*)
FROM SILVER.DIM_CUSTOMERS
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT agent_id, COUNT(*)
FROM SILVER.DIM_AGENTS
GROUP BY agent_id
HAVING COUNT(*) > 1;

SELECT policy_id, COUNT(*)
FROM SILVER.DIM_POLICIES
GROUP BY policy_id
HAVING COUNT(*) > 1;

SELECT claim_id, COUNT(*)
FROM SILVER.FCT_CLAIMS
GROUP BY claim_id
HAVING COUNT(*) > 1;



--clean reset of Silver + Snapshots, then reload from Bronze once. 
--This gives you a clean SCD Type 2 foundation


--Step 1: Backup Silver Tables (Optional)
CREATE OR REPLACE TABLE SILVER.DIM_CUSTOMERS_BKP AS
SELECT * FROM SILVER.DIM_CUSTOMERS;

CREATE OR REPLACE TABLE SILVER.DIM_AGENTS_BKP AS
SELECT * FROM SILVER.DIM_AGENTS;

CREATE OR REPLACE TABLE SILVER.DIM_POLICIES_BKP AS
SELECT * FROM SILVER.DIM_POLICIES;

CREATE OR REPLACE TABLE SILVER.FCT_CLAIMS_BKP AS
SELECT * FROM SILVER.FCT_CLAIMS;

--Verify:
SELECT COUNT(*) FROM SILVER.DIM_CUSTOMERS_BKP;
SELECT COUNT(*) FROM SILVER.DIM_AGENTS_BKP;
SELECT COUNT(*) FROM SILVER.DIM_POLICIES_BKP;
SELECT COUNT(*) FROM SILVER.FCT_CLAIMS_BKP;

--Step 2: Verify Current Duplicates

SELECT CUSTOMER_ID, COUNT(*)
FROM SILVER.DIM_CUSTOMERS
GROUP BY CUSTOMER_ID
HAVING COUNT(*) > 1;

SELECT AGENT_ID, COUNT(*)
FROM SILVER.DIM_AGENTS
GROUP BY AGENT_ID
HAVING COUNT(*) > 1;

SELECT POLICY_ID, COUNT(*)
FROM SILVER.DIM_POLICIES
GROUP BY POLICY_ID
HAVING COUNT(*) > 1;

SELECT CLAIM_ID, COUNT(*)
FROM SILVER.FCT_CLAIMS
GROUP BY CLAIM_ID
HAVING COUNT(*) > 1;

Step 3: Suspend Tasks

Prevent reloads while cleaning.

ALTER TASK INSURANCE_DWH.BRONZE.LOAD_CUSTOMERS_TASK SUSPEND;

ALTER TASK INSURANCE_DWH.BRONZE.LOAD_AGENTS_TASK SUSPEND;

ALTER TASK INSURANCE_DWH.BRONZE.LOAD_POLICIES_TASK SUSPEND;

ALTER TASK INSURANCE_DWH.BRONZE.LOAD_CLAIMS_TASK SUSPEND;

SELECT CURRENT_DATABASE();
--INSURANCE_DWH

SELECT CURRENT_SCHEMA();
--SNAPSHOTS

Verify:
SHOW TASKS;

--Step 4: Remove Snapshot Tables
--If snapshots were created with duplicate data:
DROP TABLE IF EXISTS SNAPSHOTS.CUSTOMER_SNAPSHOT;

DROP TABLE IF EXISTS SNAPSHOTS.AGENT_SNAPSHOT;

DROP TABLE IF EXISTS SNAPSHOTS.POLICY_SNAPSHOT;

DROP TABLE IF EXISTS SNAPSHOTS.CLAIM_SNAPSHOT;

--Step 5: Truncate Silver
TRUNCATE TABLE SILVER.DIM_CUSTOMERS;

TRUNCATE TABLE SILVER.DIM_AGENTS;

TRUNCATE TABLE SILVER.DIM_POLICIES;

TRUNCATE TABLE SILVER.FCT_CLAIMS;

Verify:
SELECT COUNT(*) FROM SILVER.DIM_CUSTOMERS;
SELECT COUNT(*) FROM SILVER.DIM_AGENTS;
SELECT COUNT(*) FROM SILVER.DIM_POLICIES;
SELECT COUNT(*) FROM SILVER.FCT_CLAIMS;

--Step 6: Reset Streams

CREATE OR REPLACE STREAM CUSTOMER_STREAM
ON TABLE BRONZE.CUSTOMERS;

CREATE OR REPLACE STREAM AGENT_STREAM
ON TABLE BRONZE.AGENTS;

CREATE OR REPLACE STREAM POLICY_STREAM
ON TABLE BRONZE.POLICIES;

CREATE OR REPLACE STREAM CLAIM_STREAM
ON TABLE BRONZE.CLAIMS;

--Verify:
SELECT COUNT(*) FROM CUSTOMER_STREAM;
SELECT COUNT(*) FROM AGENT_STREAM;
SELECT COUNT(*) FROM POLICY_STREAM;
SELECT COUNT(*) FROM CLAIM_STREAM;

Step 7: Seed Silver From Bronze
Customers

INSERT INTO SILVER.DIM_CUSTOMERS
(
    CUSTOMER_ID,
    FULL_NAME,
    EMAIL,
    PHONE,
    DATE_OF_BIRTH,
    GENDER,
    CITY,
    STATE,
    ZIP_CODE,
    REGISTRATION_DATE,
    AGE,
    LOADED_AT
)
SELECT
    CUSTOMER_ID,
    CONCAT(FIRST_NAME,' ',LAST_NAME),
    EMAIL,
    PHONE,
    DATE_OF_BIRTH,
    GENDER,
    CITY,
    STATE,
    ZIP_CODE,
    CREATED_AT::DATE,
    DATEDIFF(YEAR, DATE_OF_BIRTH, CURRENT_DATE()),
    CURRENT_TIMESTAMP()
FROM BRONZE.CUSTOMERS;

INSERT INTO SILVER.DIM_AGENTS
(
    AGENT_ID,
    AGENT_NAME,
    LICENSE_NUMBER,
    EMAIL,
    PHONE,
    REGION,
    HIRE_DATE,
    COMMISSION_RATE,
    TENURE_YEARS,
    LOADED_AT
)
SELECT
    AGENT_ID,
    AGENT_NAME,
    LICENSE_NUMBER,
    EMAIL,
    PHONE,
    REGION,
    HIRE_DATE,
    COMMISSION_RATE,
    DATEDIFF(YEAR, HIRE_DATE, CURRENT_DATE()),
    CURRENT_TIMESTAMP()
FROM BRONZE.AGENTS;


INSERT INTO SILVER.DIM_POLICIES
(
    POLICY_ID,
    CUSTOMER_ID,
    AGENT_ID,
    POLICY_NUMBER,
    POLICY_TYPE,
    COVERAGE_AMOUNT,
    PREMIUM_AMOUNT,
    START_DATE,
    END_DATE,
    STATUS,
    IS_ACTIVE,
    LOADED_AT
)
SELECT
    POLICY_ID,
    CUSTOMER_ID,
    AGENT_ID,
    POLICY_NUMBER,
    POLICY_TYPE,
    COVERAGE_AMOUNT,
    PREMIUM_AMOUNT,
    START_DATE,
    END_DATE,
    POLICY_STATUS,
    CASE
        WHEN END_DATE >= CURRENT_DATE()
         AND POLICY_STATUS='ACTIVE'
        THEN TRUE
        ELSE FALSE
    END,
    CURRENT_TIMESTAMP()
FROM BRONZE.POLICIES;


INSERT INTO SILVER.FCT_CLAIMS
(
    CLAIM_ID,
    POLICY_ID,
    CUSTOMER_ID,
    AGENT_ID,
    CLAIM_DATE,
    INCIDENT_DATE,
    PROCESSED_DATE,
    CLAIM_AMOUNT,
    APPROVED_AMOUNT,
    CLAIM_STATUS,
    IS_FRAUDULENT,
    PROCESSING_TIME_DAYS,
    LOADED_AT
)
SELECT
    C.CLAIM_ID,
    C.POLICY_ID,
    C.CUSTOMER_ID,
    P.AGENT_ID,
    C.CLAIM_DATE,
    C.INCIDENT_DATE,
    C.PROCESSED_DATE,
    C.CLAIM_AMOUNT,
    C.APPROVED_AMOUNT,
    C.CLAIM_STATUS,
    C.FRAUD_FLAG,
    DATEDIFF(
        DAY,
        C.INCIDENT_DATE,
        C.PROCESSED_DATE
    ),
    CURRENT_TIMESTAMP()
FROM BRONZE.CLAIMS C
LEFT JOIN BRONZE.POLICIES P
ON C.POLICY_ID = P.POLICY_ID;

--Step 8: Verify No Duplicates
--Run all four:

SELECT CUSTOMER_ID, COUNT(*)
FROM SILVER.DIM_CUSTOMERS
GROUP BY CUSTOMER_ID
HAVING COUNT(*) > 1;

SELECT AGENT_ID, COUNT(*)
FROM SILVER.DIM_AGENTS
GROUP BY AGENT_ID
HAVING COUNT(*) > 1;

SELECT POLICY_ID, COUNT(*)
FROM SILVER.DIM_POLICIES
GROUP BY POLICY_ID
HAVING COUNT(*) > 1;

SELECT CLAIM_ID, COUNT(*)
FROM SILVER.FCT_CLAIMS
GROUP BY CLAIM_ID
HAVING COUNT(*) > 1;
--Expected:0

--Step 9: Resume Tasks

ALTER TASK LOAD_CUSTOMERS_TASK RESUME;

ALTER TASK LOAD_AGENTS_TASK RESUME;

ALTER TASK LOAD_POLICIES_TASK RESUME;

ALTER TASK LOAD_CLAIMS_TASK RESUME;

--Step 10: Run Snapshots Fresh
--Inside dbt:
-- if models remove then use
dbt parse
dbt snapshot
dbt test
--for gold layer run
dbt run
-- then check the table
SELECT * FROM GOLD.AGENT_PERFORMANCE;

SELECT * FROM GOLD.CLAIM_SUMMARY;

SELECT * FROM GOLD.FRAUD_ANALYTICS;

SELECT * FROM GOLD.REVENUE_KPIS;

--Step 11: Verify Snapshot Tables
SHOW TABLES IN SCHEMA SNAPSHOTS;

SELECT *
FROM SNAPSHOTS.CUSTOMER_SNAPSHOT
LIMIT 10;


---One Final End-to-End Business Test
--Update PostgreSQL:
UPDATE operational.customers
SET
    city='Bangalore',
    updated_at=CURRENT_TIMESTAMP
WHERE customer_id=1;

--Then run:
1. Airflow CDC DAG
2. dbt snapshot
3. dbt run
4. dbt test

--Then check:

SELECT
    customer_id,
    city,
    dbt_valid_from,
    dbt_valid_to
FROM SNAPSHOTS.CUSTOMER_SNAPSHOT
WHERE customer_id = 1
ORDER BY dbt_valid_from;

--1	Chicago	2026-12-01 12:09:39.364	2026-12-01 14:50:41.6021
--1	Mumbai	2026-12-01 14:50:41.602	2026-12-01 15:00:02.475
--1	Bangalore	2026-12-01 15:00:02.475	

--Current Project Status
Airflow

✅ CDC DAG
✅ Watermark Logic
✅ Incremental Loading
Snowflake

✅ Bronze
✅ Streams
✅ Tasks
✅ Deduplication
✅ Silver
dbt

✅ Sources
✅ Snapshots
✅ SCD Type 2
✅ Gold Models
✅ Data Quality Tests
Quality

✅ PASS=20 tests
✅ unique tests
✅ not_null tests

-- remaining work
Phase 8
Power BI Dashboard

Phase 9
CI/CD Pipeline

Phase 10
Project Documentation

Phase 11
Architecture Diagram