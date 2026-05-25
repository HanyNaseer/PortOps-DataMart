-- ============================================================
--  SECTION 3 — MART FACTS
-- ============================================================
USE dw_PortOps
GO
-- ----------------------------------------------------------
-- 3.1 fact_vessel_call
-- ----------------------------------------------------------
IF OBJECT_ID('mart.fact_vessel_call', 'U') IS NULL
BEGIN
    CREATE TABLE mart.fact_vessel_call (
        -- Surrogate Key
        [vessel_call_sk]      INT           NOT NULL IDENTITY(1,1),
        -- Dimension FKs
        [arrival_date_key]    INT           NOT NULL DEFAULT 19000101,
        [departure_date_key]  INT           NOT NULL DEFAULT 19000101,
        [customer_sk]         INT           NOT NULL DEFAULT -1,
        [terminal_sk]         INT           NOT NULL DEFAULT -1,
        -- Degenerate Dimensions
        [vessel_call_id]      NVARCHAR(100) NOT NULL,
        [vessel_name]         NVARCHAR(200) NULL,
        [voyage_no]           NVARCHAR(100) NULL,
        [status]              NVARCHAR(100) NULL,
        -- Timestamps
        [eta]                 DATETIME2(0)  NULL,
        [ata]                 DATETIME2(0)  NULL,
        [atd]                 DATETIME2(0)  NULL,
        -- Measures
        [total_moves_planned] INT           NULL,
        [total_moves_actual]  INT           NULL,
        [moves_variance]      INT           NULL,
        [berth_delay_hours]   DECIMAL(10,2) NULL,
        [berth_stay_hours]    DECIMAL(10,2) NULL,
        [vessel_call_count]   TINYINT       NOT NULL DEFAULT 1,
        -- ETL Metadata
        [stg_batch_id]        INT           NULL,
        [row_inserted_datetime] DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_fact_vessel_call   PRIMARY KEY CLUSTERED ([vessel_call_sk]),
        CONSTRAINT FK_fvc_arrival_date   FOREIGN KEY ([arrival_date_key])   REFERENCES mart.dim_date     ([date_key]),
        CONSTRAINT FK_fvc_departure_date FOREIGN KEY ([departure_date_key]) REFERENCES mart.dim_date     ([date_key]),
        CONSTRAINT FK_fvc_customer       FOREIGN KEY ([customer_sk])        REFERENCES mart.dim_customer ([customer_sk]),
        CONSTRAINT FK_fvc_terminal       FOREIGN KEY ([terminal_sk])        REFERENCES mart.dim_terminal ([terminal_sk]),
        -- Check Constraints
        CONSTRAINT CK_fvc_berth_stay     CHECK ([berth_stay_hours]   >= 0),
        CONSTRAINT CK_fvc_moves_planned  CHECK ([total_moves_planned] >= 0),
        CONSTRAINT CK_fvc_moves_actual   CHECK ([total_moves_actual]  >= 0)
    )
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_fvc_arrival_date'
    AND object_id = OBJECT_ID('mart.fact_vessel_call')
)
    CREATE NONCLUSTERED INDEX IX_fvc_arrival_date
        ON mart.fact_vessel_call ([arrival_date_key])
        INCLUDE ([terminal_sk], [customer_sk], [berth_delay_hours], [berth_stay_hours])
GO

-- ----------------------------------------------------------
-- 3.2 fact_container_movement
-- ----------------------------------------------------------
IF OBJECT_ID('mart.fact_container_movement', 'U') IS NULL
BEGIN
    CREATE TABLE mart.fact_container_movement (
        -- Surrogate Key
        [movement_sk]          BIGINT        NOT NULL IDENTITY(1,1),
        -- Dimension FKs
        [date_key]             INT           NOT NULL DEFAULT 19000101,
        [customer_sk]          INT           NOT NULL DEFAULT -1,
        [terminal_sk]          INT           NOT NULL DEFAULT -1,
        [equipment_sk]         INT           NOT NULL DEFAULT -1,
        [shift_sk]             INT           NOT NULL DEFAULT -1,
        -- Degenerate Dimensions
        [movement_id]          NVARCHAR(100) NOT NULL,
        [vessel_call_id]       NVARCHAR(100) NULL,
        [container_no]         NVARCHAR(100) NULL,
        [container_size]       NVARCHAR(50)  NULL,
        [move_type]            NVARCHAR(100) NULL,
        [is_reefer]            BIT           NULL,
        -- Timestamps
        [move_start_time]      DATETIME2(0)  NULL,
        [move_end_time]        DATETIME2(0)  NULL,
        -- Measures
        [crane_cycle_seconds]  INT           NULL,
        [weight_tons]          DECIMAL(10,2) NULL,
        [move_count]           TINYINT       NOT NULL DEFAULT 1,
        -- ETL Metadata
        [stg_batch_id]         INT           NULL,
        [row_inserted_datetime] DATETIME2(0) NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_fact_container_movement PRIMARY KEY CLUSTERED ([movement_sk]),
        CONSTRAINT FK_fcm_date      FOREIGN KEY ([date_key])     REFERENCES mart.dim_date      ([date_key]),
        CONSTRAINT FK_fcm_customer  FOREIGN KEY ([customer_sk])  REFERENCES mart.dim_customer  ([customer_sk]),
        CONSTRAINT FK_fcm_terminal  FOREIGN KEY ([terminal_sk])  REFERENCES mart.dim_terminal  ([terminal_sk]),
        CONSTRAINT FK_fcm_equipment FOREIGN KEY ([equipment_sk]) REFERENCES mart.dim_equipment ([equipment_sk]),
        CONSTRAINT FK_fcm_shift     FOREIGN KEY ([shift_sk])     REFERENCES mart.dim_shift     ([shift_sk]),
        -- Check Constraints
        CONSTRAINT CK_fcm_move_count       CHECK ([move_count]           >= 0),
        CONSTRAINT CK_fcm_weight_tons      CHECK ([weight_tons]          >= 0),
        CONSTRAINT CK_fcm_cycle_seconds    CHECK ([crane_cycle_seconds]  >= 0)
    )
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_fcm_date'
    AND object_id = OBJECT_ID('mart.fact_container_movement')
)
    CREATE NONCLUSTERED INDEX IX_fcm_date
        ON mart.fact_container_movement ([date_key])
        INCLUDE ([customer_sk], [terminal_sk], [move_type], [crane_cycle_seconds], [move_count])
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_fcm_customer'
    AND object_id = OBJECT_ID('mart.fact_container_movement')
)
    CREATE NONCLUSTERED INDEX IX_fcm_customer
        ON mart.fact_container_movement ([customer_sk], [date_key])
GO

-- ----------------------------------------------------------
-- 3.3 fact_gate_transaction
-- ----------------------------------------------------------
IF OBJECT_ID('mart.fact_gate_transaction', 'U') IS NULL
BEGIN
    CREATE TABLE mart.fact_gate_transaction (
        -- Surrogate Key
        [gate_txn_sk]              BIGINT        NOT NULL IDENTITY(1,1),
        -- Dimension FKs
        [gate_in_date_key]         INT           NOT NULL DEFAULT 19000101,
        [gate_out_date_key]        INT           NOT NULL DEFAULT 19000101,
        [customer_sk]              INT           NOT NULL DEFAULT -1,
        [terminal_sk]              INT           NOT NULL DEFAULT -1,
        -- Degenerate Dimensions
        [gate_txn_id]              NVARCHAR(100) NOT NULL,
        [truck_plate]              NVARCHAR(100) NULL,
        [container_no]             NVARCHAR(100) NULL,
        [direction]                NVARCHAR(50)  NULL,
        [shift_id]                 NVARCHAR(100) NULL,
        -- Timestamps
        [gate_in_time]             DATETIME2(0)  NULL,
        [gate_out_time]            DATETIME2(0)  NULL,
        -- Measures
        [truck_turnaround_minutes] DECIMAL(10,2) NULL,
        [transaction_count]        TINYINT       NOT NULL DEFAULT 1,
        -- ETL Metadata
        [stg_batch_id]             INT           NULL,
        [row_inserted_datetime]    DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),

        CONSTRAINT PK_fact_gate_transaction PRIMARY KEY CLUSTERED ([gate_txn_sk]),
        CONSTRAINT FK_fgt_in_date  FOREIGN KEY ([gate_in_date_key])  REFERENCES mart.dim_date    ([date_key]),
        CONSTRAINT FK_fgt_out_date FOREIGN KEY ([gate_out_date_key]) REFERENCES mart.dim_date    ([date_key]),
        CONSTRAINT FK_fgt_customer FOREIGN KEY ([customer_sk])       REFERENCES mart.dim_customer ([customer_sk]),
        CONSTRAINT FK_fgt_terminal FOREIGN KEY ([terminal_sk])       REFERENCES mart.dim_terminal ([terminal_sk]),
        -- Check Constraints
        CONSTRAINT CK_fgt_turnaround CHECK ([truck_turnaround_minutes] >= 0)
    )
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_fgt_gate_in_date'
    AND object_id = OBJECT_ID('mart.fact_gate_transaction')
)
    CREATE NONCLUSTERED INDEX IX_fgt_gate_in_date
        ON mart.fact_gate_transaction ([gate_in_date_key])
        INCLUDE ([customer_sk], [terminal_sk], [truck_turnaround_minutes], [transaction_count])
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_fgt_gate_out_date'
    AND object_id = OBJECT_ID('mart.fact_gate_transaction')
)
    CREATE NONCLUSTERED INDEX IX_fgt_gate_out_date
        ON mart.fact_gate_transaction ([gate_out_date_key])
        INCLUDE ([customer_sk], [truck_turnaround_minutes], [transaction_count])
GO


