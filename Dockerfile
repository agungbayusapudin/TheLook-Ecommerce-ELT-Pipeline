FROM apache/airflow:2.7.1-python3.11 AS base

USER airflow

RUN pip install --no-cache-dir \
    apache-airflow-providers-google \
    apache-airflow-providers-postgres \
    dbt-postgres \
    pandas \
    pandas-gbq \
    sqlalchemy \
    pyarrow