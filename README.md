# AFD Francophonies Data Pipeline

ETL pipeline for AFD Francophonies project using Apache Airflow and dbt.

##  Project Structure
- `dags/`: Airflow DAG definitions
- `dbt/`: dbt project (transformations)
- `data/`: a csv file which already inserted 

##  Setup
1. Clone repo 
2. Create virtual env: 
   ```bash
   python -m venv venv && source venv/bin/activate
