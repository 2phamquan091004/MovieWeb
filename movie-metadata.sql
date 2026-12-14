SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF COL_LENGTH('dbo.Movie','Producer') IS NULL
    ALTER TABLE dbo.Movie ADD Producer nvarchar(200) NOT NULL DEFAULT N'';
IF COL_LENGTH('dbo.Movie','ReleaseStatus') IS NULL
    ALTER TABLE dbo.Movie ADD ReleaseStatus varchar(20) NOT NULL DEFAULT 'airing';
IF OBJECT_ID('dbo.CK_Movie_ReleaseStatus','C') IS NULL
    EXEC('ALTER TABLE dbo.Movie ADD CONSTRAINT CK_Movie_ReleaseStatus CHECK (ReleaseStatus IN (''upcoming'',''airing'',''completed'') AND (IsSeries=1 OR ReleaseStatus<>''upcoming''))');
COMMIT;
