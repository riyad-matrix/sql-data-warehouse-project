USE master;
GO

IF DB_ID(N'NexusMartDWH') IS NULL
    CREATE DATABASE NexusMartDWH;
GO

USE NexusMartDWH;
GO

IF SCHEMA_ID(N'bronze') IS NULL EXEC(N'CREATE SCHEMA bronze');
IF SCHEMA_ID(N'silver') IS NULL EXEC(N'CREATE SCHEMA silver');
IF SCHEMA_ID(N'gold')   IS NULL EXEC(N'CREATE SCHEMA gold');
IF SCHEMA_ID(N'ops')    IS NULL EXEC(N'CREATE SCHEMA ops');
GO

IF OBJECT_ID(N'ops.etl_run_log', 'U') IS NULL
BEGIN
    CREATE TABLE ops.etl_run_log (
        run_id          BIGINT IDENTITY(1,1) PRIMARY KEY,
        layer_name      NVARCHAR(32)  NOT NULL,
        procedure_name  NVARCHAR(128) NOT NULL,
        table_name      NVARCHAR(128) NULL,
        status          NVARCHAR(16)  NOT NULL,
        rows_loaded     BIGINT        NULL,
        duration_sec    INT           NULL,
        error_message   NVARCHAR(MAX) NULL,
        started_at      DATETIME2     NOT NULL DEFAULT SYSUTCDATETIME(),
        finished_at     DATETIME2     NULL
    );
END;
GO
