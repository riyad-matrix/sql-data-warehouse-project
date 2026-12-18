USE NexusMartDWH;
GO

CREATE OR ALTER PROCEDURE bronze.sp_load_all
    @data_root NVARCHAR(400) = N'/var/opt/mssql/imports/nexusmart'
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @run_id BIGINT, @t0 DATETIME2 = SYSUTCDATETIME(), @total_rows BIGINT = 0, @rows BIGINT = 0;
    DECLARE @sql NVARCHAR(MAX);

    INSERT INTO ops.etl_run_log (layer_name, procedure_name, table_name, status)
    VALUES (N'bronze', N'bronze.sp_load_all', N'ALL_6_TABLES', N'RUNNING');
    SET @run_id = SCOPE_IDENTITY();

    BEGIN TRY
        -- CRM Tables
        TRUNCATE TABLE bronze.crm_cust_info;
        SET @sql = N'BULK INSERT bronze.crm_cust_info FROM ' + QUOTENAME(@data_root + N'/crm/cust_info.csv', '''') +
                   N' WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', ROWTERMINATOR = ''0x0a'', TABLOCK);';
        EXEC sp_executesql @sql;
        SELECT @rows = COUNT_BIG(*) FROM bronze.crm_cust_info; SET @total_rows += @rows;

        TRUNCATE TABLE bronze.crm_prd_info;
        SET @sql = N'BULK INSERT bronze.crm_prd_info FROM ' + QUOTENAME(@data_root + N'/crm/prd_info.csv', '''') +
                   N' WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', ROWTERMINATOR = ''0x0a'', TABLOCK);';
        EXEC sp_executesql @sql;
        SELECT @rows = COUNT_BIG(*) FROM bronze.crm_prd_info; SET @total_rows += @rows;

        TRUNCATE TABLE bronze.crm_sales_details;
        SET @sql = N'BULK INSERT bronze.crm_sales_details FROM ' + QUOTENAME(@data_root + N'/crm/sales_details.csv', '''') +
                   N' WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', ROWTERMINATOR = ''0x0a'', TABLOCK);';
        EXEC sp_executesql @sql;
        SELECT @rows = COUNT_BIG(*) FROM bronze.crm_sales_details; SET @total_rows += @rows;

        -- ERP Tables
        TRUNCATE TABLE bronze.erp_loc_a101;
        SET @sql = N'BULK INSERT bronze.erp_loc_a101 FROM ' + QUOTENAME(@data_root + N'/erp/loc_a101.csv', '''') +
                   N' WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', ROWTERMINATOR = ''0x0a'', TABLOCK);';
        EXEC sp_executesql @sql;
        SELECT @rows = COUNT_BIG(*) FROM bronze.erp_loc_a101; SET @total_rows += @rows;

        TRUNCATE TABLE bronze.erp_cust_az12;
        SET @sql = N'BULK INSERT bronze.erp_cust_az12 FROM ' + QUOTENAME(@data_root + N'/erp/cust_az12.csv', '''') +
                   N' WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', ROWTERMINATOR = ''0x0a'', TABLOCK);';
        EXEC sp_executesql @sql;
        SELECT @rows = COUNT_BIG(*) FROM bronze.erp_cust_az12; SET @total_rows += @rows;

        TRUNCATE TABLE bronze.erp_px_cat_g1v2;
        SET @sql = N'BULK INSERT bronze.erp_px_cat_g1v2 FROM ' + QUOTENAME(@data_root + N'/erp/px_cat_g1v2.csv', '''') +
                   N' WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', ROWTERMINATOR = ''0x0a'', TABLOCK);';
        EXEC sp_executesql @sql;
        SELECT @rows = COUNT_BIG(*) FROM bronze.erp_px_cat_g1v2; SET @total_rows += @rows;

        UPDATE ops.etl_run_log
        SET status = N'SUCCESS',
            rows_loaded = @total_rows,
            duration_sec = DATEDIFF(SECOND, @t0, SYSUTCDATETIME()),
            finished_at = SYSUTCDATETIME()
        WHERE run_id = @run_id;
    END TRY
    BEGIN CATCH
        UPDATE ops.etl_run_log
        SET status = N'FAILED',
            duration_sec = DATEDIFF(SECOND, @t0, SYSUTCDATETIME()),
            error_message = ERROR_MESSAGE(),
            finished_at = SYSUTCDATETIME()
        WHERE run_id = @run_id;
        THROW;
    END CATCH
END;
GO
