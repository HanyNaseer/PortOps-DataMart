-- ============================================================
--  SECTION 1 — STAGING LAYER
-- ============================================================

--1.0 Create Database
IF NOT EXISTS (SELECT 1 FROM sys.databases WHERE name = 'dw_PortOps')
BEGIN
    EXEC ('CREATE DATABASE dw_PortOps')
END
GO

USE dw_PortOps
GO
-- 1.1 Schema
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'stg')
	BEGIN
		EXEC ('CREATE SCHEMA stg')
	END
GO

-- ----------------------------------------------------------
-- 1.2 stg_container_movements
-- ----------------------------------------------------------
IF OBJECT_ID('stg.stg_container_movements', 'U') IS NULL
BEGIN
    CREATE TABLE stg.stg_container_movements (
        [movement_id]       NVARCHAR(100) NULL,
        [vessel_call_id]    NVARCHAR(100) NULL,
        [container_no]      NVARCHAR(100) NULL,
        [container_size]    NVARCHAR(100) NULL,
        [move_type]         NVARCHAR(100) NULL,
        [equipment_id]      NVARCHAR(100) NULL,
        [shift_id]          NVARCHAR(100) NULL,
        [customer_id]       NVARCHAR(100) NULL,
        [terminal_id]       NVARCHAR(100) NULL,
        [move_start_time]   NVARCHAR(100) NULL,
        [move_end_time]     NVARCHAR(100) NULL,
        [is_reefer]         NVARCHAR(100) NULL,
        [weight_tons]       NVARCHAR(100) NULL,
        [stg_load_datetime] DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),
        [stg_batch_id]      INT           NULL
    )
END
GO

-- ----------------------------------------------------------
-- 1.3 stg_vessel_calls
-- ----------------------------------------------------------
IF OBJECT_ID('stg.stg_vessel_calls', 'U') IS NULL
BEGIN
    CREATE TABLE stg.stg_vessel_calls (
        [vessel_call_id]      NVARCHAR(100) NULL,
        [vessel_name]         NVARCHAR(100) NULL,
        [voyage_no]           NVARCHAR(100) NULL,
        [customer_id]         NVARCHAR(100) NULL,
        [terminal_id]         NVARCHAR(100) NULL,
        [eta]                 NVARCHAR(100) NULL,
        [ata]                 NVARCHAR(100) NULL,
        [atd]                 NVARCHAR(100) NULL,
        [total_moves_planned] NVARCHAR(100) NULL,
        [total_moves_actual]  NVARCHAR(100) NULL,
        [status]              NVARCHAR(100) NULL,
        [stg_load_datetime]   DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),
        [stg_batch_id]        INT           NULL
    )
END
GO

-- ----------------------------------------------------------
-- 1.4 stg_gate_transactions
-- ----------------------------------------------------------
IF OBJECT_ID('stg.stg_gate_transactions', 'U') IS NULL
BEGIN
    CREATE TABLE stg.stg_gate_transactions (
        [gate_txn_id]       NVARCHAR(100) NULL,
        [truck_plate]       NVARCHAR(100) NULL,
        [container_no]      NVARCHAR(100) NULL,
        [customer_id]       NVARCHAR(100) NULL,
        [terminal_id]       NVARCHAR(100) NULL,
        [direction]         NVARCHAR(100) NULL,
        [gate_in_time]      NVARCHAR(100) NULL,
        [gate_out_time]     NVARCHAR(100) NULL,
        [shift_id]          NVARCHAR(100) NULL,
        [stg_load_datetime] DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),
        [stg_batch_id]      INT           NULL
    )
END
GO

-- ----------------------------------------------------------
-- 1.5 stg_customers
-- ----------------------------------------------------------
IF OBJECT_ID('stg.stg_customers', 'U') IS NULL
BEGIN
    CREATE TABLE stg.stg_customers (
        [customer_id]       NVARCHAR(100) NULL,
        [customer_code]     NVARCHAR(100) NULL,
        [customer_name]     NVARCHAR(100) NULL,
        [country]           NVARCHAR(100) NULL,
        [customer_tier]     NVARCHAR(100) NULL,
        [credit_limit]      NVARCHAR(100) NULL,
        [active_flag]       NVARCHAR(100) NULL,
        [onboarded_date]    NVARCHAR(100) NULL,
        [stg_load_datetime] DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),
        [stg_batch_id]      INT           NULL
    )
END
GO

-- ----------------------------------------------------------
-- 1.6 stg_customer_history
-- ----------------------------------------------------------
IF OBJECT_ID('stg.stg_customer_history', 'U') IS NULL
BEGIN
    CREATE TABLE stg.stg_customer_history (
        [customer_id]       NVARCHAR(100) NULL,
        [effective_from]    NVARCHAR(100) NULL,
        [effective_to]      NVARCHAR(100) NULL,
        [customer_tier]     NVARCHAR(100) NULL,
        [credit_limit]      NVARCHAR(100) NULL,
        [change_reason]     NVARCHAR(100) NULL,
        [stg_load_datetime] DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),
        [stg_batch_id]      INT           NULL
    )
END
GO

-- ----------------------------------------------------------
-- 1.7 stg_terminals
-- ----------------------------------------------------------
IF OBJECT_ID('stg.stg_terminals', 'U') IS NULL
BEGIN
    CREATE TABLE stg.stg_terminals (
        [terminal_id]       NVARCHAR(100) NULL,
        [terminal_code]     NVARCHAR(100) NULL,
        [terminal_name]     NVARCHAR(100) NULL,
        [zone]              NVARCHAR(100) NULL,
        [terminal_type]     NVARCHAR(100) NULL,
        [stg_load_datetime] DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),
        [stg_batch_id]      INT           NULL
    )
END
GO

-- ----------------------------------------------------------
-- 1.8 stg_equipment
-- ----------------------------------------------------------
IF OBJECT_ID('stg.stg_equipment', 'U') IS NULL
BEGIN
    CREATE TABLE stg.stg_equipment (
        [equipment_id]      NVARCHAR(100) NULL,
        [equipment_code]    NVARCHAR(100) NULL,
        [equipment_type]    NVARCHAR(100) NULL,
        [terminal_id]       NVARCHAR(100) NULL,
        [capacity_tons]     NVARCHAR(100) NULL,
        [acquired_date]     NVARCHAR(100) NULL,
        [status]            NVARCHAR(100) NULL,
        [stg_load_datetime] DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),
        [stg_batch_id]      INT           NULL
    )
END
GO

-- ----------------------------------------------------------
-- 1.9 stg_shifts
-- ----------------------------------------------------------
IF OBJECT_ID('stg.stg_shifts', 'U') IS NULL
BEGIN
    CREATE TABLE stg.stg_shifts (
        [shift_id]          NVARCHAR(100) NULL,
        [shift_code]        NVARCHAR(100) NULL,
        [shift_name]        NVARCHAR(100) NULL,
        [start_time]        NVARCHAR(100) NULL,
        [end_time]          NVARCHAR(100) NULL,
        [stg_load_datetime] DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),
        [stg_batch_id]      INT           NULL
    )
END
GO
