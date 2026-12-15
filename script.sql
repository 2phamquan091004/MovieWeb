-- MovieWeb / SQL Server. Run this entire file in SSMS with a UTF-8 capable client.
-- Creates a fresh database or upgrades the original MovieWeb schema in place.
USE [master];
GO
IF DB_ID(N'MovieDB') IS NULL
    EXEC(N'CREATE DATABASE [MovieDB]');
GO
USE [MovieDB];
GO
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET XACT_ABORT ON;
IF DB_NAME() <> N'MovieDB' THROW 50000, 'Select MovieDB before running setup.', 1;
BEGIN TRANSACTION;

IF OBJECT_ID('dbo.Users', 'U') IS NULL
    CREATE TABLE dbo.Users (
        UserId int IDENTITY PRIMARY KEY,
        Username varchar(50) NOT NULL,
        PasswordHash varchar(200) NOT NULL,
        FullName nvarchar(100) NULL,
        Email varchar(100) NULL,
        CreatedAt datetime NOT NULL DEFAULT GETDATE()
    );
IF COL_LENGTH('dbo.Users', 'Role') IS NULL
    ALTER TABLE dbo.Users ADD [Role] varchar(20) NOT NULL DEFAULT 'USER';
IF COL_LENGTH('dbo.Users', 'AccountStatus') IS NULL
    ALTER TABLE dbo.Users ADD AccountStatus varchar(10) NOT NULL DEFAULT 'ACTIVE';
IF COL_LENGTH('dbo.Users', 'SessionVersion') IS NULL
    ALTER TABLE dbo.Users ADD SessionVersion int NOT NULL DEFAULT 0;

-- Disabled accounts reserve their identity. Deleted accounts do not.
DECLARE @dropUsers nvarchar(max) = N'';
SELECT @dropUsers += N'ALTER TABLE dbo.Users DROP CONSTRAINT ' + QUOTENAME(name) + N';'
FROM sys.check_constraints
WHERE parent_object_id = OBJECT_ID('dbo.Users') AND definition LIKE '%AccountStatus%'
    AND definition NOT LIKE '%DISABLED%';
SELECT @dropUsers += N'ALTER TABLE dbo.Users DROP CONSTRAINT ' + QUOTENAME(k.name) + N';'
FROM sys.key_constraints k
JOIN sys.index_columns i ON i.object_id=k.parent_object_id AND i.index_id=k.unique_index_id
WHERE k.parent_object_id=OBJECT_ID('dbo.Users') AND k.type='UQ'
    AND COL_NAME(i.object_id,i.column_id) IN ('Username','Email')
    AND i.key_ordinal=1 AND NOT EXISTS (SELECT 1 FROM sys.index_columns x
        WHERE x.object_id=i.object_id AND x.index_id=i.index_id AND x.key_ordinal>1);
EXEC sp_executesql @dropUsers;
IF OBJECT_ID('dbo.CK_Users_Status','C') IS NULL
    EXEC(N'ALTER TABLE dbo.Users ADD CONSTRAINT CK_Users_Status
        CHECK (AccountStatus IN (''ACTIVE'',''BANNED'',''DELETED'',''DISABLED''))');
IF EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.Users')
    AND name='UX_Users_Email' AND filter_definition NOT LIKE '%IS NOT NULL%')
    DROP INDEX UX_Users_Email ON dbo.Users;
IF COLUMNPROPERTY(OBJECT_ID('dbo.Users'),'Email','AllowsNull')=0
    ALTER TABLE dbo.Users ALTER COLUMN Email varchar(100) NULL;
IF COLUMNPROPERTY(OBJECT_ID('dbo.Users'),'FullName','AllowsNull')=0
    ALTER TABLE dbo.Users ALTER COLUMN FullName nvarchar(100) NULL;
IF OBJECT_ID('dbo.CK_Users_Profile','C') IS NULL
    EXEC(N'ALTER TABLE dbo.Users ADD CONSTRAINT CK_Users_Profile
        CHECK (Role = ''STAFF'' OR (FullName IS NOT NULL AND Email IS NOT NULL))');
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.Users') AND name='UX_Users_Email')
    EXEC(N'CREATE UNIQUE INDEX UX_Users_Email ON dbo.Users(Email) WHERE Email IS NOT NULL AND AccountStatus <> ''DELETED''');
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.Users') AND name='UX_Users_Username')
    EXEC(N'CREATE UNIQUE INDEX UX_Users_Username ON dbo.Users(Username) WHERE AccountStatus <> ''DELETED''');

IF OBJECT_ID('dbo.Movie', 'U') IS NULL
    CREATE TABLE dbo.Movie (
        MovieId int IDENTITY PRIMARY KEY,
        Title nvarchar(200) NOT NULL,
        Description nvarchar(max) NULL,
        ReleaseYear int NULL,
        PosterUrl varchar(500) NULL,
        Actors nvarchar(500) NULL,
        IsSeries bit NOT NULL DEFAULT 0,
        CreatedAt datetime NOT NULL DEFAULT GETDATE()
    );
IF COL_LENGTH('dbo.Movie', 'IsApproved') IS NULL
    ALTER TABLE dbo.Movie ADD IsApproved bit NOT NULL DEFAULT 0;
IF COL_LENGTH('dbo.Movie', 'ViewCount') IS NULL
    ALTER TABLE dbo.Movie ADD ViewCount int NOT NULL DEFAULT 0;
IF COL_LENGTH('dbo.Movie', 'Producer') IS NULL
    ALTER TABLE dbo.Movie ADD Producer nvarchar(200) NOT NULL DEFAULT N'';
IF COL_LENGTH('dbo.Movie', 'ReleaseStatus') IS NULL
    ALTER TABLE dbo.Movie ADD ReleaseStatus varchar(20) NOT NULL DEFAULT 'airing';
IF OBJECT_ID('dbo.CK_Movie_ReleaseStatus', 'C') IS NULL
    EXEC(N'ALTER TABLE dbo.Movie ADD CONSTRAINT CK_Movie_ReleaseStatus CHECK (
        ReleaseStatus IN (''upcoming'', ''airing'', ''completed'')
        AND (IsSeries = 1 OR ReleaseStatus <> ''upcoming''))');

IF OBJECT_ID('dbo.Episode', 'U') IS NULL
    CREATE TABLE dbo.Episode (
        EpisodeId int IDENTITY PRIMARY KEY,
        MovieId int NOT NULL REFERENCES dbo.Movie(MovieId),
        EpisodeNumber int NOT NULL,
        Title nvarchar(200) NULL,
        VideoUrl varchar(500) NOT NULL,
        CONSTRAINT UQ_Episode_Movie_Number UNIQUE (MovieId, EpisodeNumber)
    );

IF OBJECT_ID('dbo.Genre', 'U') IS NULL
    CREATE TABLE dbo.Genre (
        GenreId int IDENTITY PRIMARY KEY,
        Name nvarchar(50) NOT NULL
    );
IF COL_LENGTH('dbo.Genre', 'Category') IS NULL
    ALTER TABLE dbo.Genre ADD Category varchar(20) NOT NULL DEFAULT 'elements';

IF OBJECT_ID('dbo.Movie_Genre', 'U') IS NULL
    CREATE TABLE dbo.Movie_Genre (
        MovieId int NOT NULL REFERENCES dbo.Movie(MovieId),
        GenreId int NOT NULL REFERENCES dbo.Genre(GenreId),
        PRIMARY KEY (MovieId, GenreId)
    );

IF OBJECT_ID('dbo.WatchHistory', 'U') IS NULL
    CREATE TABLE dbo.WatchHistory (
        UserId int NOT NULL REFERENCES dbo.Users(UserId),
        MovieId int NOT NULL REFERENCES dbo.Movie(MovieId),
        EpisodeNumber int NOT NULL,
        WatchedAt datetime NOT NULL DEFAULT GETDATE(),
        PRIMARY KEY (UserId, MovieId)
    );

IF OBJECT_ID('dbo.MovieLibrary', 'U') IS NULL
    CREATE TABLE dbo.MovieLibrary (
        UserId int NOT NULL REFERENCES dbo.Users(UserId) ON DELETE CASCADE,
        MovieId int NOT NULL REFERENCES dbo.Movie(MovieId) ON DELETE CASCADE,
        IsFavorite bit NOT NULL DEFAULT 0,
        SavedAt datetime2 NOT NULL DEFAULT SYSUTCDATETIME(),
        PRIMARY KEY (UserId, MovieId)
    );

IF OBJECT_ID('dbo.MovieRating', 'U') IS NULL
    CREATE TABLE dbo.MovieRating (
        MovieId int NOT NULL REFERENCES dbo.Movie(MovieId) ON DELETE CASCADE,
        UserId int NOT NULL REFERENCES dbo.Users(UserId) ON DELETE CASCADE,
        Stars tinyint NOT NULL CHECK (Stars BETWEEN 1 AND 5),
        PRIMARY KEY (MovieId, UserId)
    );

-- Compile the insert after Category has been added to existing installations.
CREATE TABLE #MovieWebGenres (Name nvarchar(50), Category varchar(20));
INSERT INTO #MovieWebGenres (Name, Category) VALUES
    (N'Phim người đóng', 'representation'),
    (N'Phim hoạt hình', 'representation'),
    (N'Khác', 'representation'),
    (N'Phim chiếu rạp', 'release'),
    (N'Phim dài tập', 'release'),
    (N'Khác', 'release'),
    (N'Phim Âu Mĩ', 'origin'),
    (N'Phim Nhật Bản', 'origin'),
    (N'Phim Việt', 'origin'),
    (N'Khác', 'origin'),
    (N'Hành Động', 'elements'),
    (N'Siêu nhân', 'elements'),
    (N'Tình cảm', 'elements'),
    (N'Tâm lí - Chính kịch', 'elements'),
    (N'Phiêu lưu', 'elements'),
    (N'Hài kịch', 'elements'),
    (N'Kinh dị', 'elements'),
    (N'Trinh thám', 'elements'),
    (N'Khoa học viễn tưởng (Sci-fi)', 'elements'),
    (N'Khoa học giả tưởng', 'elements'),
    (N'Hình sự', 'elements'),
    (N'Lịch sử', 'elements'),
    (N'Cổ trang', 'elements'),
    (N'Chiến tranh', 'elements'),
    (N'Thể thao', 'elements');


EXEC(N'INSERT INTO dbo.Genre (Name, Category)
    SELECT t.Name, t.Category FROM #MovieWebGenres t
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.Genre g WHERE g.Name = t.Name AND g.Category = t.Category
    )');
DROP TABLE #MovieWebGenres;
COMMIT TRANSACTION;
GO
