## 📂 Project Structure

```text
Insurance_Enterprise_Data_Platform_v2
│
├── airflow-docker/
│   ├── config/
│   ├── dags/
│   ├── logs/
│   ├── plugins/
│   ├── .env
│   ├── airflow_command.txt
│   ├── docker_command.txt
│   ├── docker-compose.yml
│   ├── Dockerfile
│   ├── requirements.txt
│   └── snowflake_debug.sql
│
├── dbt_insurance/
│   ├── models/
│   ├── snapshots/
│   ├── tests/
│   ├── macros/
│   ├── seeds/
│   ├── analyses/
│   ├── dbt_project.yml
│   └── packages.yml
│
├── architecture/
│   ├── current_architecture.png
│   ├── future_architecture.png
│   ├── bronze_layer.md
│   ├── silver_layer.md
│   ├── gold_layer.md
│   ├── streams_architecture.md
│   ├── tasks_architecture.md
│   └── enterprise_architecture.md
│
├── snowflake/
│   ├── 01_bronze_layer/
│   ├── 02_streams/
│   ├── 03_tasks/
│   ├── 04_silver_layer/
│   ├── 05_gold_layer/
│   ├── 06_rbac/
│   ├── 07_monitoring/
│   ├── 08_cost_optimization/
│   └── 09_data_sharing/
│
├── sql/
│   ├── insurance_postgres_source_setup.sql
│   ├── bronze_tables.sql
│   ├── stream_creation.sql
│   ├── task_creation.sql
│   ├── monitoring_queries.sql
│   ├── rbac.sql
│   └── cost_analysis.sql
│
├── powerbi/
│   ├── executive_dashboard.pbix
│   ├── claims_dashboard.pbix
│   ├── fraud_dashboard.pbix
│   └── screenshots/
│
├── documentation/
│   ├── guide.md
│   ├── setup_guide.md
│   ├── troubleshooting.md
│   ├── snowflake_handbook.md
│   ├── streams_guide.md
│   ├── tasks_guide.md
│   ├── incremental_dbt_guide.md
│   └── snapshot_guide.md
│
├── screenshots/
│
├── .gitignore
│
└── README.md
```