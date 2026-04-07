import os
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.providers.postgres.operators.postgres import PostgresOperator
from airflow.operators.trigger_dagrun import TriggerDagRunOperator
from datetime import datetime, timedelta
from airflow.providers.google.cloud.hooks.bigquery import BigQueryHook
from airflow.providers.postgres.hooks.postgres import PostgresHook
from sqlalchemy import create_engine

default_args = {
    'owner': 'agung_bayu',
    'depends_on_past': False,
    'email_on_failure': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=5)
}

BQ_DATASET = os.environ.get('BQ_DATASET', 'thelook_ecommerce')
BQ_PROJECT_ID = os.environ.get('BQ_PROJECT_ID', 'coba-84b60')

TABLES = ['users', 'orders', 'distribution_centers', 'events', 'inventory_items', 'order_items', 'products']


def ingest_table(table_name: str):
    bq_hook = BigQueryHook(gcp_conn_id='google_cloud_default', use_legacy_sql=False)
    pg_hook = PostgresHook(postgres_conn_id='postgres_default')

    client = bq_hook.get_client(project_id=BQ_PROJECT_ID)
    df = client.query(f'SELECT * FROM `bigquery-public-data.{BQ_DATASET}.{table_name}`').to_dataframe(
        create_bqstorage_client=False
    )

    conn = pg_hook.get_connection('postgres_default')
    engine = create_engine(f'postgresql+psycopg2://{conn.login}:{conn.password}@{conn.host}:{conn.port}/{conn.schema}')
    df.to_sql(table_name, engine, schema='raw', if_exists='replace', index=False, chunksize=100)


with DAG(
    dag_id='dag_1_dags_gb_to_postgres',
    default_args=default_args,
    description='Pipeline ELT dari BQ ke raw postgres ke dwh postgres',
    schedule_interval=None,
    start_date=datetime(2026, 3, 19),
    catchup=False,
    tags=['ingestion_thelook', 'thelook']
) as dag:

    create_schema = PostgresOperator(
        task_id='create_raw_schema',
        postgres_conn_id='postgres_default',
        sql='''
            CREATE SCHEMA IF NOT EXISTS raw;
            CREATE SCHEMA IF NOT EXISTS stg_thelook;
            CREATE SCHEMA IF NOT EXISTS dwh_thelook;
        '''
    )

    ingest_tasks = []
    for table in TABLES:
        task = PythonOperator(
            task_id=f'ingest_{table}_data',
            python_callable=ingest_table,
            op_kwargs={'table_name': table},
        )
        ingest_tasks.append(task)

    trigger_dbt = TriggerDagRunOperator(
        task_id='trigger_dbt_transformation',
        trigger_dag_id='dag_2_tranformation_dbt',
        wait_for_completion=False,
        poke_interval=30,
        retries=0
    )

    create_schema >> ingest_tasks >> trigger_dbt
