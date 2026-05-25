use dw_PortOps

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'audit')
    EXEC('CREATE SCHEMA audit');

IF OBJECT_ID('audit.etl_error_log', 'U') IS NULL
BEGIN
    CREATE TABLE audit.etl_error_log (
        error_id        INT           NOT NULL IDENTITY(1,1),
        package_name    NVARCHAR(200) NULL,
        component_name  NVARCHAR(200) NULL,
        error_desc      NVARCHAR(MAX) NULL,
        rejected_row    NVARCHAR(MAX) NULL,
        error_datetime  DATETIME2(0)  NOT NULL DEFAULT SYSUTCDATETIME(),
        CONSTRAINT PK_etl_error_log PRIMARY KEY (error_id)
    )
END


-- Audit batch log table
IF OBJECT_ID('audit.etl_batch', 'U') IS NULL
BEGIN
    CREATE TABLE audit.etl_batch (
        batch_id            INT           NOT NULL IDENTITY(1,1),
        package_name        NVARCHAR(200) NOT NULL,
        execution_start     DATETIME2(3)  NOT NULL DEFAULT SYSUTCDATETIME(),
        execution_end       DATETIME2(3)  NULL,
        status              NVARCHAR(20)  NOT NULL DEFAULT 'RUNNING',
        rows_extracted      INT           NULL,
        rows_staged         INT           NULL,
        rows_inserted       INT           NULL,
        rows_updated        INT           NULL,
        rows_rejected       INT           NULL,
        error_message       NVARCHAR(MAX) NULL,
        executed_by         NVARCHAR(200) NOT NULL DEFAULT SYSTEM_USER,
        CONSTRAINT PK_etl_batch PRIMARY KEY (batch_id)
    )
END
GO

-- Stored procedure: start a batch
CREATE OR ALTER PROCEDURE audit.usp_batch_start
    @package_name   NVARCHAR(200),
    @batch_id       INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO audit.etl_batch (package_name, status)
    VALUES (@package_name, 'RUNNING');
    SET @batch_id = SCOPE_IDENTITY();
END;
GO

-- Stored procedure: end a batch
CREATE OR ALTER PROCEDURE audit.usp_batch_end
    @batch_id       INT,
    @status         NVARCHAR(20),
    @rows_inserted  INT = NULL,
    @rows_updated   INT = NULL,
    @rows_rejected  INT = NULL,
    @error_message  NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE audit.etl_batch SET
        execution_end   = SYSUTCDATETIME(),
        status          = @status,
        rows_inserted   = @rows_inserted,
        rows_updated    = @rows_updated,
        rows_rejected   = @rows_rejected,
        error_message   = @error_message
    WHERE batch_id = @batch_id;
END;
GO