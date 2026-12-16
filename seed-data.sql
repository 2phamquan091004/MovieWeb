-- MovieWeb: du lieu demo day du cho cac nhanh chuc nang hien tai.
-- Chay TOAN BO script.sql truoc, sau do TOAN BO file nay trong SSMS (UTF-8).
-- Database: MovieDB, khop DBContext.java. Khong tao database/schema o day.
-- Tai khoan co tien to mw_demo_; mat khau chung: Demo@123 (PBKDF2-SHA256).
-- Phim co tien to [DemoFull]; producer marker: MovieWeb Demo Full.
-- Chay lai khong them trung. KHONG reset thay doi khi demo; xem DEMO.md.
-- Khong xoa hay cap nhat du lieu co san. Xung dot danh tinh se rollback.
-- Media: tu cung cap C:/MovieVideos/demo-full.mp4 de phat video va tua.
-- Khong tao/tai media. demo-full-missing.mp4 co y de trong de thu loi 404.
USE [MovieDB];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;

IF DB_NAME() <> N'MovieDB'
    THROW 51100, 'Select MovieDB before running seed-data.sql.', 1;
IF @@TRANCOUNT <> 0
    THROW 51101, 'Finish the existing transaction before running this file.', 1;
IF OBJECT_ID(N'dbo.Users', N'U') IS NULL
    OR OBJECT_ID(N'dbo.Movie', N'U') IS NULL
    OR OBJECT_ID(N'dbo.Episode', N'U') IS NULL
    OR OBJECT_ID(N'dbo.Genre', N'U') IS NULL
    OR OBJECT_ID(N'dbo.Movie_Genre', N'U') IS NULL
    OR OBJECT_ID(N'dbo.WatchHistory', N'U') IS NULL
    OR OBJECT_ID(N'dbo.MovieLibrary', N'U') IS NULL
    OR OBJECT_ID(N'dbo.MovieRating', N'U') IS NULL
    THROW 51102, 'Missing schema. Run script.sql first.', 1;

BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @LockResult int;
    EXEC @LockResult = sys.sp_getapplock
        @Resource = N'MovieWeb:demo-full:v1', @LockMode = 'Exclusive',
        @LockOwner = 'Transaction', @LockTimeout = 10000;
    IF @LockResult < 0
        THROW 51103, 'Another demo seed is running. Retry later.', 1;

    DECLARE @Now datetime2 = SYSUTCDATETIME();
    -- Verified against util.PasswordUtil.verify("Demo@123", hash).
    DECLARE @Hash varchar(200) = '120000:uhxJ6R6C81x7L02c+atiPQ==:BTvAJ3/DqqnqECH8kX/dJLylhscD3C2jpdhTuT7z2Aw=';
    DECLARE @Users TABLE (
        UserKey int PRIMARY KEY, Username varchar(50) NOT NULL,
        [Role] varchar(20) NOT NULL, AccountStatus varchar(10) NOT NULL,
        FullName nvarchar(100) NULL, Email varchar(100) NULL
    );
    INSERT INTO @Users (UserKey, Username, [Role], AccountStatus)
    VALUES
        (1, 'mw_demo_admin', 'ADMIN', 'ACTIVE'),
        (2, 'mw_demo_staff', 'STAFF', 'ACTIVE'),
        (3, 'mw_demo_user', 'USER', 'ACTIVE'),
        (4, 'mw_demo_user_banned', 'USER', 'BANNED'),
        (5, 'mw_demo_user_disabled', 'USER', 'DISABLED'),
        (6, 'mw_demo_user_deleted', 'USER', 'DELETED'),
        (7, 'mw_demo_staff_banned', 'STAFF', 'BANNED'),
        (8, 'mw_demo_staff_disabled', 'STAFF', 'DISABLED'),
        (9, 'mw_demo_staff_deleted', 'STAFF', 'DELETED'),
        (10, 'mw_demo_admin_banned', 'ADMIN', 'BANNED'),
        (11, 'mw_demo_admin_disabled', 'ADMIN', 'DISABLED'),
        (12, 'mw_demo_admin_deleted', 'ADMIN', 'DELETED'),
        (13, 'mw_demo_admin_spare', 'ADMIN', 'ACTIVE'),
        (14, 'mw_demo_empty', 'USER', 'ACTIVE'),
        (15, 'mw_demo_review_a', 'USER', 'ACTIVE'),
        (16, 'mw_demo_review_b', 'USER', 'ACTIVE'),
        (17, 'mw_demo_action', 'USER', 'ACTIVE'),
        (18, 'mw_demo_selfdelete', 'USER', 'ACTIVE'),
        (19, 'mw_demo_staff_action', 'STAFF', 'ACTIVE');
    UPDATE @Users SET
        FullName = CASE WHEN [Role] = 'STAFF' THEN NULL ELSE N'Tài khoản mẫu ' + CONVERT(nvarchar(10), UserKey) END,
        Email = CASE WHEN [Role] = 'STAFF' THEN NULL ELSE Username + '@example.test' END;

    -- Include DELETED rows: they too must not be duplicated on a second run.
    IF EXISTS (
        SELECT 1 FROM dbo.Users u JOIN @Users s
            ON u.Username = s.Username OR (s.Email IS NOT NULL AND u.Email = s.Email)
        WHERE u.Username <> s.Username
            OR u.PasswordHash COLLATE Latin1_General_100_BIN2 <> @Hash COLLATE Latin1_General_100_BIN2
            OR u.[Role] <> s.[Role] OR u.AccountStatus <> s.AccountStatus
            OR ISNULL(u.Email, '') <> ISNULL(s.Email, '')
    )
        THROW 51104, 'A demo identity already exists with different credentials/status/profile. No data changed; see DEMO.md.', 1;
    IF EXISTS (
        SELECT s.UserKey FROM @Users s JOIN dbo.Users u ON u.Username = s.Username
        GROUP BY s.UserKey HAVING COUNT(*) > 1
    )
        THROW 51105, 'Duplicate demo usernames, including deleted accounts. Use a clean demo database.', 1;

    INSERT INTO dbo.Users (Username, PasswordHash, FullName, Email, [Role], AccountStatus, SessionVersion, CreatedAt)
    SELECT s.Username, @Hash, s.FullName, s.Email, s.[Role], s.AccountStatus, 0,
        DATEADD(day, -40 + s.UserKey, @Now)
    FROM @Users s
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Users u WHERE u.Username = s.Username);
    DECLARE @UserMap TABLE (UserKey int PRIMARY KEY, UserId int NOT NULL);
    INSERT INTO @UserMap
    SELECT s.UserKey, u.UserId FROM @Users s JOIN dbo.Users u ON u.Username = s.Username;

    -- Each base becomes one single movie AND one series: 16 approved of each.
    -- Every base includes Hanh Dong, so genre pagination also has > 12 results.
    DECLARE @Base TABLE (
        BaseKey int PRIMARY KEY, Label nvarchar(120), PosterUrl varchar(500),
        Representation nvarchar(50), ReleaseType nvarchar(50), Origin nvarchar(50),
        Element nvarchar(50)
    );
    INSERT INTO @Base VALUES
        (1, N'Bình minh', 'images/Suzume.jpg', N'Phim hoạt hình', N'Phim chiếu rạp', N'Phim Nhật Bản', N'Hành Động'),
        (2, N'Người hùng', 'images/Spider-Man%20Into%20the%20Spider-Verse%20Japdub%20.jpg', N'Phim hoạt hình', N'Phim chiếu rạp', N'Phim Âu Mĩ', N'Siêu nhân'),
        (3, N'Ngày trở về', 'images/pacific-rim-poster1-1.jpg', N'Phim người đóng', N'Phim chiếu rạp', N'Phim Việt', N'Tình cảm'),
        (4, N'Gia đình', 'images/shinkamenrider_4.webp', N'Phim người đóng', N'Phim chiếu rạp', N'Khác', N'Tâm lí - Chính kịch'),
        (5, N'Qua miền gió', 'images/Yuru%20Camp.jpg', N'Phim hoạt hình', N'Phim chiếu rạp', N'Phim Nhật Bản', N'Phiêu lưu'),
        (6, N'Nụ cười', 'images/Inu_OH.jpg', N'Phim người đóng', N'Phim chiếu rạp', N'Phim Việt', N'Hài kịch'),
        (7, N'Đêm bí ẩn', 'images/Chernobyl%20HBO.jpg', N'Phim người đóng', N'Phim chiếu rạp', N'Phim Âu Mĩ', N'Kinh dị'),
        (8, N'Vụ án cuối', 'images/Van_bai_lat_ngua.jpg', N'Phim người đóng', N'Phim chiếu rạp', N'Phim Việt', N'Trinh thám'),
        (9, N'Đến tương lai', 'images/pacific-rim-poster1-1.jpg', N'Phim người đóng', N'Phim chiếu rạp', N'Phim Âu Mĩ', N'Khoa học viễn tưởng (Sci-fi)'),
        (10, N'Vùng đất phép', 'images/Suzume.jpg', N'Phim hoạt hình', N'Phim chiếu rạp', N'Phim Nhật Bản', N'Khoa học giả tưởng'),
        (11, N'Theo dấu', 'images/kamen-rider-shin-prologue.jpg', N'Phim người đóng', N'Phim chiếu rạp', N'Phim Âu Mĩ', N'Hình sự'),
        (12, N'Dấu xưa', 'images/Inu_OH.jpg', N'Phim người đóng', N'Phim chiếu rạp', N'Phim Việt', N'Lịch sử'),
        (13, N'Kinh thành', 'images/Van_bai_lat_ngua.jpg', N'Phim người đóng', N'Phim chiếu rạp', N'Khác', N'Cổ trang'),
        (14, N'Ngày hòa bình', 'images/Chernobyl%20HBO.jpg', N'Phim người đóng', N'Phim chiếu rạp', N'Phim Âu Mĩ', N'Chiến tranh'),
        (15, N'Về đích', 'images/Yuru%20Camp.jpg', N'Phim hoạt hình', N'Phim chiếu rạp', N'Phim Nhật Bản', N'Thể thao'),
        (16, N'O''Brien <bản mẫu> & bạn bè', 'images/Reply%201988.jpg', N'Khác', N'Khác', N'Khác', N'Phiêu lưu');

    DECLARE @Movies TABLE (
        MovieKey int PRIMARY KEY, Title nvarchar(200) NOT NULL,
        Description nvarchar(max), ReleaseYear int, PosterUrl varchar(500), Actors nvarchar(500),
        IsSeries bit, IsApproved bit, ViewCount int, ReleaseStatus varchar(20),
        Representation nvarchar(50), ReleaseType nvarchar(50), Origin nvarchar(50),
        Element1 nvarchar(50), Element2 nvarchar(50), VideoUrl varchar(500), EpisodeCount int
    );
    INSERT INTO @Movies
    SELECT b.BaseKey + v.OffsetKey,
        N'[DemoFull] Hành trình ' + b.Label + CASE WHEN v.IsSeries = 1 THEN N' - Bộ' ELSE N' - Lẻ' END,
        N'Nội dung hư cấu phục vụ demo. ' + b.Label + N'. Dùng để thử tìm kiếm có/không dấu, bộ lọc và hiển thị tiếng Việt.',
        2000 + b.BaseKey, b.PosterUrl, N'Diễn viên A, Diễn viên B', v.IsSeries, 1,
        CASE WHEN b.BaseKey = 1 THEN 0 ELSE b.BaseKey * 137 + v.OffsetKey END,
        CASE WHEN v.IsSeries = 1 AND b.BaseKey % 3 = 1 THEN 'upcoming'
             WHEN b.BaseKey % 3 = 2 THEN 'airing' ELSE 'completed' END,
        b.Representation,
        CASE WHEN v.IsSeries = 1 THEN N'Phim dài tập' ELSE b.ReleaseType END,
        b.Origin, N'Hành Động', b.Element, 'videos/demo-full.mp4',
        CASE WHEN v.IsSeries = 1 AND b.BaseKey % 3 = 1 THEN 0
             WHEN v.IsSeries = 1 AND b.BaseKey % 2 = 0 THEN 5
             WHEN v.IsSeries = 1 THEN 3 ELSE 1 END
    FROM @Base b CROSS JOIN (VALUES (0, 0), (16, 1)) v(OffsetKey, IsSeries);

    INSERT INTO @Movies VALUES
        (33, N'[DemoFull] Chờ duyệt - Lẻ', N'Không xuất hiện trong danh sách công khai; admin/staff có thể duyệt.',
         2025, 'images/shinkamenrider_4.webp', N'Diễn viên mẫu', 0, 0, 0, 'completed',
         N'Phim người đóng', N'Phim chiếu rạp', N'Phim Nhật Bản', N'Hành Động', N'Siêu nhân', 'videos/demo-full.mp4', 1),
        (34, N'[DemoFull] Chờ duyệt - Bộ', N'Dùng để duyệt, bỏ duyệt, sửa và thêm/xóa tập.',
         2026, 'images/Yuru%20Camp.jpg', N'Diễn viên mẫu', 1, 0, 0, 'airing',
         N'Phim hoạt hình', N'Phim dài tập', N'Phim Nhật Bản', N'Phiêu lưu', N'Hài kịch', 'videos/demo-full.mp4', 3),
        (35, N'[DemoFull] Thiếu file video', N'Có tập trong database nhưng thiếu file trên ổ đĩa; yêu cầu video trả 404.',
         2024, 'images/pacific-rim-poster1-1.jpg', N'Diễn viên mẫu', 0, 1, 0, 'completed',
         N'Phim người đóng', N'Phim chiếu rạp', N'Phim Âu Mĩ', N'Hành Động', N'Phiêu lưu', 'videos/demo-full-missing.mp4', 1),
        (36, N'[DemoFull] Đang chiếu chưa có tập', N'Phim bộ được duyệt, đang chiếu nhưng chưa upload tập; trang xem trả 404.',
         2026, 'images/Yuru%20Camp.jpg', N'Diễn viên mẫu', 1, 1, 0, 'airing',
         N'Phim hoạt hình', N'Phim dài tập', N'Phim Nhật Bản', N'Phiêu lưu', N'Hài kịch', 'videos/demo-full.mp4', 0),
        (37, N'[DemoFull] Chưa có poster và diễn viên', NULL,
         2020, '', NULL, 0, 1, 1, 'completed',
         N'Khác', N'Khác', N'Khác', N'Tình cảm', N'Hài kịch', 'videos/demo-full.mp4', 1),
        (38, N'[DemoFull] Tiêu đề dài: Hành trình qua những miền ký ức, những thành phố xa lạ và lời hẹn trở về trong ánh bình minh của một ngày mới cùng những người bạn thân thiết',
         N'Dùng để quan sát xuống dòng, bố cục card và trang chi tiết khi tiêu đề dài.',
         2026, 'images/Reply%201988.jpg', N'Diễn viên mẫu', 0, 1, 15, 'completed',
         N'Phim người đóng', N'Phim chiếu rạp', N'Phim Việt', N'Tình cảm', N'Tâm lí - Chính kịch', 'videos/demo-full.mp4', 1);

    -- Producer is an ownership marker, with three suffixes to exercise producer filters.
    IF EXISTS (
        SELECT 1 FROM dbo.Movie m JOIN @Movies s ON s.Title = m.Title
        WHERE m.Producer <> N'MovieWeb Demo Full / ' + CASE s.MovieKey % 3 WHEN 0 THEN N'Việt' WHEN 1 THEN N'Nhật' ELSE N'Âu Mĩ' END
            OR m.IsSeries <> s.IsSeries OR m.ReleaseStatus <> s.ReleaseStatus
    )
        THROW 51106, 'A demo title is already used or its type/status was edited. No data changed; see DEMO.md.', 1;
    IF EXISTS (
        SELECT s.MovieKey FROM @Movies s JOIN dbo.Movie m ON m.Title = s.Title
        GROUP BY s.MovieKey HAVING COUNT(*) > 1
    )
        THROW 51107, 'Duplicate demo movie titles. Use a clean demo database.', 1;

    INSERT INTO dbo.Movie (Title, Description, ReleaseYear, PosterUrl, Actors,
        IsSeries, IsApproved, ViewCount, Producer, ReleaseStatus, CreatedAt)
    SELECT s.Title, s.Description, s.ReleaseYear, s.PosterUrl, s.Actors,
        s.IsSeries, s.IsApproved, s.ViewCount,
        N'MovieWeb Demo Full / ' + CASE s.MovieKey % 3 WHEN 0 THEN N'Việt' WHEN 1 THEN N'Nhật' ELSE N'Âu Mĩ' END,
        s.ReleaseStatus, DATEADD(hour, -100 + s.MovieKey, @Now)
    FROM @Movies s WHERE NOT EXISTS (SELECT 1 FROM dbo.Movie m WHERE m.Title = s.Title);
    DECLARE @MovieMap TABLE (MovieKey int PRIMARY KEY, MovieId int NOT NULL);
    INSERT INTO @MovieMap
    SELECT s.MovieKey, m.MovieId FROM @Movies s JOIN dbo.Movie m ON m.Title = s.Title;

    DECLARE @Genres TABLE (MovieKey int, Name nvarchar(50), Category varchar(20));
    INSERT INTO @Genres
    SELECT DISTINCT m.MovieKey, v.Name, v.Category FROM @Movies m
    CROSS APPLY (VALUES
        (m.Representation, 'representation'), (m.ReleaseType, 'release'),
        (m.Origin, 'origin'), (m.Element1, 'elements'), (m.Element2, 'elements')
    ) v(Name, Category);
    IF EXISTS (
        SELECT 1 FROM @Genres s WHERE
            (SELECT COUNT(*) FROM dbo.Genre g WHERE g.Name = s.Name AND g.Category = s.Category) <> 1
    )
        THROW 51108, 'A required genre is missing or duplicated. Check script.sql first.', 1;
    INSERT INTO dbo.Movie_Genre (MovieId, GenreId)
    SELECT map.MovieId, g.GenreId FROM @Genres s
    JOIN @MovieMap map ON map.MovieKey = s.MovieKey
    JOIN dbo.Genre g ON g.Name = s.Name AND g.Category = s.Category
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.Movie_Genre mg WHERE mg.MovieId = map.MovieId AND mg.GenreId = g.GenreId
    );

    INSERT INTO dbo.Episode (MovieId, EpisodeNumber, Title, VideoUrl)
    SELECT map.MovieId, n.EpisodeNumber,
        CASE WHEN s.IsSeries = 1 THEN N'Tập mẫu ' + CONVERT(nvarchar(10), n.EpisodeNumber) ELSE N'Phim mẫu' END,
        s.VideoUrl
    FROM @Movies s JOIN @MovieMap map ON map.MovieKey = s.MovieKey
    CROSS JOIN (VALUES (1), (2), (3), (4), (5)) n(EpisodeNumber)
    WHERE n.EpisodeNumber <= s.EpisodeCount
        AND NOT EXISTS (SELECT 1 FROM dbo.Episode e WHERE e.MovieId = map.MovieId AND e.EpisodeNumber = n.EpisodeNumber);

    DECLARE @Library TABLE (UserKey int, MovieKey int, IsFavorite bit, DaysAgo int, PRIMARY KEY (UserKey, MovieKey));
    INSERT INTO @Library VALUES
        (3, 1, 1, 8), (3, 18, 1, 2), (3, 19, 0, 4), (3, 17, 0, 1),
        (15, 2, 1, 5), (16, 3, 0, 3), (17, 34, 1, 7), (18, 1, 1, 1);
    -- Key 34 is pending: stays in storage, is hidden by LibraryDAO until approved.
    INSERT INTO dbo.MovieLibrary (UserId, MovieId, IsFavorite, SavedAt)
    SELECT u.UserId, m.MovieId, s.IsFavorite, DATEADD(day, -s.DaysAgo, @Now)
    FROM @Library s JOIN @UserMap u ON u.UserKey = s.UserKey JOIN @MovieMap m ON m.MovieKey = s.MovieKey
    WHERE NOT EXISTS (SELECT 1 FROM dbo.MovieLibrary l WHERE l.UserId = u.UserId AND l.MovieId = m.MovieId);

    DECLARE @History TABLE (UserKey int, MovieKey int, EpisodeNumber int, HoursAgo int, PRIMARY KEY (UserKey, MovieKey));
    INSERT INTO @History VALUES
        (3, 1, 1, 72), (3, 18, 2, 2), (3, 19, 3, 24),
        (15, 2, 1, 6), (16, 3, 1, 12), (18, 1, 1, 1);
    INSERT INTO dbo.WatchHistory (UserId, MovieId, EpisodeNumber, WatchedAt)
    SELECT u.UserId, m.MovieId, s.EpisodeNumber, DATEADD(hour, -s.HoursAgo, @Now)
    FROM @History s JOIN @UserMap u ON u.UserKey = s.UserKey JOIN @MovieMap m ON m.MovieKey = s.MovieKey
    JOIN dbo.Episode e ON e.MovieId = m.MovieId AND e.EpisodeNumber = s.EpisodeNumber
    WHERE NOT EXISTS (SELECT 1 FROM dbo.WatchHistory h WHERE h.UserId = u.UserId AND h.MovieId = m.MovieId);

    DECLARE @Ratings TABLE (UserKey int, MovieKey int, Stars tinyint, PRIMARY KEY (UserKey, MovieKey));
    INSERT INTO @Ratings VALUES
        (3, 1, 5), (15, 1, 2), (16, 1, 3), -- 3 votes, average 3.3 on screen.
        (15, 2, 1), (16, 2, 4),           -- 2 votes, average 2.5; main user has not voted.
        (3, 3, 4), (3, 18, 5), (18, 3, 5);
    INSERT INTO dbo.MovieRating (MovieId, UserId, Stars)
    SELECT m.MovieId, u.UserId, s.Stars
    FROM @Ratings s JOIN @UserMap u ON u.UserKey = s.UserKey JOIN @MovieMap m ON m.MovieKey = s.MovieKey
    WHERE NOT EXISTS (SELECT 1 FROM dbo.MovieRating r WHERE r.MovieId = m.MovieId AND r.UserId = u.UserId);

    -- Validate fixture relationships before committing even when seeding an existing DB.
    IF (SELECT COUNT(*) FROM @UserMap) <> 19 OR (SELECT COUNT(*) FROM @MovieMap) <> 38
        THROW 51109, 'Unexpected demo identity mapping count.', 1;
    IF EXISTS (
        SELECT 1 FROM @History s JOIN @MovieMap m ON m.MovieKey = s.MovieKey
        WHERE NOT EXISTS (SELECT 1 FROM dbo.Episode e WHERE e.MovieId = m.MovieId AND e.EpisodeNumber = s.EpisodeNumber)
    )
        THROW 51110, 'A demo history entry references a missing episode.', 1;

    COMMIT TRANSACTION;
    PRINT N'Đã seed: 19 tài khoản, 38 phim (36 được duyệt ở lần chạy đầu).';
    PRINT N'Mật khẩu chung: Demo@123. Xem DEMO.md để chọn tài khoản và kịch bản.';
    PRINT N'Cần video thật C:/MovieVideos/demo-full.mp4. File demo-full-missing.mp4 cố ý để thiếu.';
    SELECT s.UserKey, u.UserId, s.Username, s.[Role], s.AccountStatus, s.Email
    FROM @Users s JOIN @UserMap u ON u.UserKey = s.UserKey ORDER BY s.UserKey;
    SELECT s.MovieKey, m.MovieId, actual.Title, actual.IsSeries, actual.IsApproved, actual.ReleaseStatus,
        (SELECT COUNT(*) FROM dbo.Episode e WHERE e.MovieId = m.MovieId) AS EpisodeCount
    FROM @Movies s JOIN @MovieMap m ON m.MovieKey = s.MovieKey
    JOIN dbo.Movie actual ON actual.MovieId = m.MovieId ORDER BY s.MovieKey;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
