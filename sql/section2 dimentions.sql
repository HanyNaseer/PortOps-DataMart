-- ============================================================
--  SECTION 2 — MART DIMENSIONS
-- ============================================================

USE dw_PortOps
GO
-- 2.0 Schema
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'mart')
    EXEC ('CREATE SCHEMA mart')
GO

-- ----------------------------------------------------------
-- 2.1 dim_date
-- ----------------------------------------------------------
IF OBJECT_ID('mart.dim_date', 'U') IS NULL
BEGIN
    CREATE TABLE mart.dim_date (
        [date_key]            INT           NOT NULL,
        [full_date]           DATE          NOT NULL,
        [day_of_month]        TINYINT       NOT NULL,
        [month_num]           TINYINT       NOT NULL,
        [month_name]          NVARCHAR(20)  NOT NULL,
        [quarter_num]         TINYINT       NOT NULL,
        [year_num]            SMALLINT      NOT NULL,
        -- Fiscal 
        [fiscal_year]         SMALLINT      NOT NULL,
        [fiscal_quarter_num]  TINYINT       NOT NULL,
        [fiscal_quarter_name] NVARCHAR(15)  NOT NULL,   

        CONSTRAINT PK_dim_date PRIMARY KEY CLUSTERED ([date_key])
    )
END
GO

-- Seed 
IF NOT EXISTS (SELECT 1 FROM mart.dim_date)
BEGIN
    ;WITH date_spine AS (
        SELECT CAST('2020-01-01' AS DATE) AS d
        UNION ALL
        SELECT DATEADD(DAY, 1, d)
        FROM   date_spine
        WHERE  d < '2030-12-31'
    )
    INSERT INTO mart.dim_date (
        [date_key], [full_date], [day_of_month],
        [month_num], [month_name], [quarter_num], [year_num],
        [fiscal_year], [fiscal_quarter_num], [fiscal_quarter_name]
    )
    SELECT
        CONVERT(INT, FORMAT(d, 'yyyyMMdd')),
        d,
        DAY(d),
        MONTH(d),
        DATENAME(MONTH, d),
        DATEPART(QUARTER, d),
        YEAR(d),
        -- Fiscal Year
        CASE WHEN MONTH(d) >= 4 THEN YEAR(d) + 1 ELSE YEAR(d) END,
        -- Fiscal Quarter
        CASE
            WHEN MONTH(d) IN (4,5,6)    THEN 1
            WHEN MONTH(d) IN (7,8,9)    THEN 2
            WHEN MONTH(d) IN (10,11,12) THEN 3
            ELSE                             4
        END,
        -- Fiscal Quarter Name
        CONCAT(
            'FQ',
            CASE
                WHEN MONTH(d) IN (4,5,6)    THEN 1
                WHEN MONTH(d) IN (7,8,9)    THEN 2
                WHEN MONTH(d) IN (10,11,12) THEN 3
                ELSE                             4
            END,
            ' FY',
            CASE WHEN MONTH(d) >= 4 THEN YEAR(d) + 1 ELSE YEAR(d) END
        )
    FROM date_spine
    OPTION (MAXRECURSION 5000)
END
GO

-- ----------------------------------------------------------
-- 2.2 dim_terminal  (Type 1)
-- ----------------------------------------------------------
IF OBJECT_ID('mart.dim_terminal', 'U') IS NULL
BEGIN
    CREATE TABLE mart.dim_terminal (
        [terminal_sk]           INT           NOT NULL IDENTITY(1,1),
        [terminal_id]           NVARCHAR(100) NOT NULL,
        [terminal_code]         NVARCHAR(100) NOT NULL,
        [terminal_name]         NVARCHAR(100) NOT NULL,
        [zone]                  NVARCHAR(100) NULL,
        [terminal_type]         NVARCHAR(100) NULL,
        [row_inserted_datetime] DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),
        [row_updated_datetime]  DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_dim_terminal PRIMARY KEY CLUSTERED ([terminal_sk])
    )

    SET IDENTITY_INSERT mart.dim_terminal ON
    INSERT INTO mart.dim_terminal
        ([terminal_sk],[terminal_id],[terminal_code],[terminal_name],[zone],[terminal_type])
    VALUES
        (-1, 'UNKNOWN', 'UNKNOWN', 'Unknown Terminal', 'Unknown', 'Unknown')
    SET IDENTITY_INSERT mart.dim_terminal OFF
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'UQ_dim_terminal_id'
    AND object_id = OBJECT_ID('mart.dim_terminal')
)
    CREATE UNIQUE NONCLUSTERED INDEX UQ_dim_terminal_id
        ON mart.dim_terminal ([terminal_id])
GO

-- ----------------------------------------------------------
-- 2.3 dim_equipment  (Type 1)
-- ----------------------------------------------------------
IF OBJECT_ID('mart.dim_equipment', 'U') IS NULL
BEGIN
    CREATE TABLE mart.dim_equipment (
        [equipment_sk]          INT           NOT NULL IDENTITY(1,1),
        [equipment_id]          NVARCHAR(100) NOT NULL,
        [equipment_code]        NVARCHAR(100) NOT NULL,
        [equipment_type]        NVARCHAR(100) NOT NULL,
        [terminal_sk]           INT           NOT NULL DEFAULT -1,
        [capacity_tons]         DECIMAL(10,2) NULL,       
        [acquired_date]         DATE          NULL,        
        [status]                NVARCHAR(50)  NULL,
        [row_inserted_datetime] DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),
        [row_updated_datetime]  DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_dim_equipment  PRIMARY KEY CLUSTERED ([equipment_sk]),
        CONSTRAINT FK_equipment_term FOREIGN KEY ([terminal_sk])
            REFERENCES mart.dim_terminal ([terminal_sk])
    )

    SET IDENTITY_INSERT mart.dim_equipment ON
    INSERT INTO mart.dim_equipment
        ([equipment_sk],[equipment_id],[equipment_code],[equipment_type],[terminal_sk])
    VALUES
        (-1, 'UNKNOWN', 'UNKNOWN', 'Unknown', -1)
    SET IDENTITY_INSERT mart.dim_equipment OFF
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'UQ_dim_equipment_id'
    AND object_id = OBJECT_ID('mart.dim_equipment')
)
    CREATE UNIQUE NONCLUSTERED INDEX UQ_dim_equipment_id
        ON mart.dim_equipment ([equipment_id])
GO

-- ----------------------------------------------------------
-- 2.4 dim_shift  (Type 1)
-- ----------------------------------------------------------
IF OBJECT_ID('mart.dim_shift', 'U') IS NULL
BEGIN
    CREATE TABLE mart.dim_shift (
        [shift_sk]              INT           NOT NULL IDENTITY(1,1),
        [shift_id]              NVARCHAR(100) NOT NULL,
        [shift_code]            NVARCHAR(100) NOT NULL,
        [shift_name]            NVARCHAR(100) NOT NULL,
        [start_time]            TIME(0)       NULL,
        [end_time]              TIME(0)       NULL,
        [row_inserted_datetime] DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),
        [row_updated_datetime]  DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_dim_shift PRIMARY KEY CLUSTERED ([shift_sk])
    )

    SET IDENTITY_INSERT mart.dim_shift ON
    INSERT INTO mart.dim_shift
        ([shift_sk],[shift_id],[shift_code],[shift_name])
    VALUES
        (-1, 'UNKNOWN', 'UNKNOWN', 'Unknown Shift')
    SET IDENTITY_INSERT mart.dim_shift OFF
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'UQ_dim_shift_id'
    AND object_id = OBJECT_ID('mart.dim_shift')
)
    CREATE UNIQUE NONCLUSTERED INDEX UQ_dim_shift_id
        ON mart.dim_shift ([shift_id])
GO

-- ----------------------------------------------------------
-- 2.5 dim_customer  (SCD Type 2)
-- ----------------------------------------------------------
IF OBJECT_ID('mart.dim_customer', 'U') IS NULL
BEGIN
    CREATE TABLE mart.dim_customer (
        [customer_sk]           INT           NOT NULL IDENTITY(1,1),
        -- Natural Key
        [customer_id]           NVARCHAR(100) NOT NULL,
        -- Type 1
        [customer_code]         NVARCHAR(100) NOT NULL,
        [customer_name]         NVARCHAR(100) NOT NULL,
        [country]               NVARCHAR(100) NOT NULL,
        [active_flag]           BIT           NOT NULL DEFAULT 1,
        [onboarded_date]        DATE          NULL,
        -- Type 2
        [customer_tier]         NVARCHAR(50)  NOT NULL,
        [credit_limit]          DECIMAL(18,2) NOT NULL,
        -- SCD Control
        [effective_from]        DATE          NOT NULL,
        [effective_to]          DATE          NOT NULL DEFAULT '9999-12-31',
        [is_current]            BIT           NOT NULL DEFAULT 1,
        -- Metadata
        [row_inserted_datetime] DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),
        [row_updated_datetime]  DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_dim_customer PRIMARY KEY CLUSTERED ([customer_sk])
    )

    SET IDENTITY_INSERT mart.dim_customer ON
    INSERT INTO mart.dim_customer (
        [customer_sk],[customer_id],[customer_code],[customer_name],
        [country],[active_flag],[customer_tier],[credit_limit],
        [effective_from],[effective_to],[is_current]
    )
    VALUES (
        -1,'UNKNOWN','UNKNOWN','Unknown Customer',
        'Unknown',0,'UNKNOWN',0,
        '1900-01-01','9999-12-31',1
    )
    SET IDENTITY_INSERT mart.dim_customer OFF
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_dim_customer_id_current'
    AND object_id = OBJECT_ID('mart.dim_customer')
)
    CREATE NONCLUSTERED INDEX IX_dim_customer_id_current
        ON mart.dim_customer ([customer_id], [is_current])
        INCLUDE ([customer_sk], [customer_tier], [credit_limit])
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_dim_customer_id_dates'
    AND object_id = OBJECT_ID('mart.dim_customer')
)
    CREATE NONCLUSTERED INDEX IX_dim_customer_id_dates
        ON mart.dim_customer ([customer_id], [effective_from], [effective_to])
GO


