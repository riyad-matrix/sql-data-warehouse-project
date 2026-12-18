USE NexusMartDWH;
GO

SELECT * FROM ops.vw_quality_summary ORDER BY check_name;
SELECT TOP 10 * FROM ops.etl_run_log ORDER BY run_id DESC;
