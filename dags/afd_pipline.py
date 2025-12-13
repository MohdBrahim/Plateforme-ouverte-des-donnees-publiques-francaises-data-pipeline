from datetime import datetime, timedelta
from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.models import Variable

# Optional: use Airflow Variables for paths (set in UI: Admin > Variables)
DBT_PROJECT_DIR = Variable.get(
    "DBT_PROJECT_DIR", 
    default_var="/home/toni/Desktop/afd_francophonies_projects"
)
DBT_PROFILES_DIR = Variable.get(
    "DBT_PROFILES_DIR", 
    default_var="/home/toni/.dbt"
)

default_args = {
    "owner": "afd_meal",
    "depends_on_past": False,
    "email_on_failure": False,
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
    "execution_timeout": timedelta(minutes=30),
}

with DAG(
    dag_id="afd_francophonies_pipeline",
    default_args=default_args,
    description="Automated dbt pipeline for AFD francophone projects",
    schedule="@weekly",  # or "0 6 * * 1" for Mondays at 6 AM
    start_date=datetime(2025, 12, 1),
    catchup=False,
    tags=["afd", "francophonie", "dbt"],
) as dag:

    dbt_run = BashOperator(
    task_id="dbt_run",
    bash_command="cd /home/toni/Desktop/afd_francophonies_projects && dbt run",
    )
    dbt_test = BashOperator(
        task_id="dbt_test",
        bash_command=f"""
        export DBT_PROFILES_DIR='{DBT_PROFILES_DIR}'
        cd '{DBT_PROJECT_DIR}' && \\
        dbt test --target dev
        """,
    )

    # Optional: docs
    dbt_docs = BashOperator(
        task_id="dbt_docs_generate",
        bash_command=f"""
        export DBT_PROFILES_DIR='{DBT_PROFILES_DIR}'
        cd '{DBT_PROJECT_DIR}' && \\
        dbt docs generate --target dev
        """,
    )

    # Dependencies
    dbt_run >> dbt_test >> dbt_docs
