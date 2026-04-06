# TheLook Ecommerce — ELT Pipeline

## Overview

Pipeline ELT (Extract, Load, Transform) untuk dataset publik **TheLook Ecommerce** dari Google BigQuery ke PostgreSQL, dengan transformasi menggunakan dbt dan orkestrasi menggunakan Apache Airflow.

## Arsitektur

```
Google BigQuery (Public Dataset)
        ↓
   [Airflow DAG 1]
   Extract & Load
        ↓
PostgreSQL — Schema: raw
        ↓
   [Airflow DAG 2]
   dbt Transform
        ↓
PostgreSQL — Schema: stg_thelook (staging)
        ↓
PostgreSQL — Schema: dwh_thelook (data warehouse)
```

## Tech Stack

| Tool | Versi | Fungsi |
|------|-------|--------|
| Apache Airflow | 2.7.1 | Orkestrasi pipeline |
| dbt-postgres | latest | Transformasi data |
| PostgreSQL | 15 | Data warehouse |
| Docker | - | Containerisasi |
| Google BigQuery | - | Sumber data |

## Source Data

Dataset publik: `bigquery-public-data.thelook_ecommerce`

| Tabel | Deskripsi |
|-------|-----------|
| `users` | Data profil pengguna |
| `orders` | Data pesanan |
| `order_items` | Data item per pesanan |
| `products` | Data produk |
| `inventory_items` | Data inventory |
| `distribution_centers` | Data pusat distribusi |
| `events` | Data event/aktivitas pengguna |

## Pipeline

### DAG 1 — Ingestion (`dag_1_dags_gb_to_postgres`)
- Membuat schema `raw`, `stg_thelook`, `dwh_thelook` di PostgreSQL
- Extract semua tabel dari BigQuery public dataset
- Load ke schema `raw` di PostgreSQL
- Trigger DAG 2 setelah selesai

### DAG 2 — Transformation (`dag_2_tranformation_dbt`)
- Menjalankan `dbt run` untuk transformasi staging dan marts
- Menjalankan `dbt test` untuk validasi data

## dbt Models

### Staging (`stg_thelook` schema)
Model staging melakukan rename kolom dan seleksi kolom dari raw tables.

| Model | Source |
|-------|--------|
| `stg_user` | `raw.users` |
| `stg_orders` | `raw.orders` |
| `stg_orders_items` | `raw.order_items` |
| `stg_product` | `raw.products` |
| `stg_inventory_items` | `raw.inventory_items` |
| `stg_distribution_center` | `raw.distribution_centers` |
| `stg_event` | `raw.events` |

### Marts (`dwh_thelook` schema)

| Model | Tipe | Deskripsi |
|-------|------|-----------|
| `dim_users` | Dimensi | Data pengguna |
| `dim_product` | Dimensi | Data produk + distribution center |
| `dim_inventory_items` | Dimensi | Data inventory |
| `dim_orders_items` | Dimensi | Data item pesanan |
| `fact_orders` | Fact | Agregasi pesanan (revenue, total item) |

## Struktur Project

```
thelook_ecommers/
├── airflow/
│   ├── dags/
│   │   ├── gb_to_postgres_dags.py   # DAG 1: Ingestion
│   │   └── dbt_runner_dags.py       # DAG 2: Transformation
├── thelook_ecommers_dbt/
│   └── models/
│       ├── staging/
│       └── marts/
├── config/
│   └── gcp-key.json
├── docker-compose.yml
├── Dockerfile
├── .env
└── requirements.txt
```

## Setup

### Prerequisites
- Docker & Docker Compose
- GCP Service Account dengan role `BigQuery Job User` dan `BigQuery Data Viewer`

### Konfigurasi

1. Isi `.env`:
```env
POSTGRES_USER=postgres
POSTGRES_PASSWORD=your_password
POSTGRES_DB=thelook_ecommers
BQ_PROJECT_ID=your_gcp_project_id
BQ_DATASET=thelook_ecommerce
```

2. Taruh GCP service account key di `config/gcp-key.json`

### Menjalankan

```bash
docker-compose up -d --build
```

Buka Airflow UI: `http://localhost:8080` (admin/admin)

Setup koneksi di `Admin → Connections`:

**postgres_default:**
- Host: `postgres-database`, Schema: `thelook_ecommers`, Login: `postgres`, Port: `5432`

**google_cloud_default:**
- Project Id: `your_gcp_project_id`, Keyfile Path: `/opt/airflow/config/gcp-key.json`

Trigger `dag_1_dags_gb_to_postgres`.

### Verifikasi

```bash
docker exec -it postgres_developement psql -U postgres -d thelook_ecommers -c "SELECT COUNT(*) FROM raw.users;"
docker exec -it postgres_developement psql -U postgres -d thelook_ecommers -c "SELECT COUNT(*) FROM dwh_thelook.fact_orders;"
```
