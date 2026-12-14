SET XACT_ABORT ON;
IF OBJECT_ID('dbo.MovieLibrary', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.MovieLibrary (
        UserId int NOT NULL,
        MovieId int NOT NULL,
        IsFavorite bit NOT NULL DEFAULT 0,
        SavedAt datetime2 NOT NULL DEFAULT SYSUTCDATETIME(),
        PRIMARY KEY (UserId, MovieId),
        FOREIGN KEY (UserId) REFERENCES dbo.Users(UserId) ON DELETE CASCADE,
        FOREIGN KEY (MovieId) REFERENCES dbo.Movie(MovieId) ON DELETE CASCADE
    );
END;
