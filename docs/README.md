# PortOps Data Mart

Data warehouse solution for container terminal operations.  
**Stack:** SQL Server · SSIS · Power BI

---

## Project Files

```
PortOps_ETL/
│
├── SQL/
│   ├── section1 stg
│   ├── section2 dimentions
│   ├── section3 facts
│   └── Audit
│
├── SSIS/
│   ├── PKG_Load_Staging.dtsx          ← Step 1
│   ├── PKG_Load_Dims_Type1.dtsx       ← Step 2
│   ├── PKG_Load_dim_customer.dtsx     ← Step 3
│   └── PKG_Load_Facts.dtsx            ← Step 4
│
├── PowerBI/
│   └── PortOps_Report.pbix
│
└── Docs/
    ├── ETL_Doc&Ques_Ans.docx
    └── README.md
```

---

## How to Run

### Step 1 — Database Setup (run once)
Open SSMS and run `SQL/01_PortOps_Complete_DDL.sql` against `PortOps_DW`.

### Step 2 — Configure SSIS Parameters
In Visual Studio, open `Project.params` and set:
- `ExcelFilePath` → full path to `PortOps_SourceData.xlsx`
- `ServerName` → your SQL Server instance name

### Step 3 — Run SSIS Packages (in this order)

| Order | Package | What it does |
|---|---|---|
| 1 | PKG_Load_Staging | Loads Excel → staging tables |
| 2 | PKG_Load_Dims_Type1 | Loads terminal, equipment, shift dimensions |
| 3 | PKG_Load_dim_customer | Loads customer dimension (SCD Type 2) |
| 4 | PKG_Load_Facts | Loads all three fact tables |

> ⚠️ Always run in this order. Do not skip steps.

### Step 4 — Verify
```sql
SELECT * FROM audit.etl_batch ORDER BY batch_id DESC
```
All 4 packages should show `status = SUCCESS`.

### Step 5 — Refresh Power BI
Open `PortOps_Report.pbix` and click **Refresh**.

---

## Expected Row Counts

| Table | Rows |
|---|---|
| mart.dim_date | 4,018 |
| mart.dim_terminal | 5 |
| mart.dim_equipment | 13 |
| mart.dim_shift | 4 |
| mart.dim_customer | 17 |
| mart.fact_vessel_call | 1,076 |
| mart.fact_container_movement | 90,541 |
| mart.fact_gate_transaction | 97,195 |
