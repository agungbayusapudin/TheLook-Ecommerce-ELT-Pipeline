from airflow import DAG
from datetime import datetime, timedelta
from airflow.operators.bash import BashOperator

default_args = {
    'owner': 'agung_bayu',
    'depends_on_past': False,
    'email_on_failure':False,
    'retries':1,
    'retry_delay': timedelta(minutes=5)
}

with DAG(
    dag_id='dag_2_tranformation_dbt',
    description='Preprocessing Data Use DBT',
    schedule_interval=None,
    start_date=datetime(2026,3,19),
    catchup=False,
    default_args=default_args,
    tags=['dbt', 'thelook']
) as dags:
    
    dbt_task = BashOperator(
        task_id='run_transformation_dbt',
        bash_command= 'cd /opt/airflow/thelook_ecommers_dbt && dbt run --profiles-dir /opt/airflow/thelook_ecommers_dbt'
    )

    dbt_test_task = BashOperator(
        task_id='run_test_transformation_dbt',
        bash_command='cd /opt/airflow/thelook_ecommers_dbt && dbt test --profiles-dir /opt/airflow/thelook_ecommers_dbt'
    )

    dbt_task >> dbt_test_task