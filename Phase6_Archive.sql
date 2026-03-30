USE RestaurantSystem;
GO

IF OBJECT_ID('dbo.Archive', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Archive (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        [Month] INT NOT NULL,
        [Year] INT NOT NULL,
        [Data] NVARCHAR(MAX) NOT NULL,
        CreatedAt DATETIME NOT NULL CONSTRAINT DF_Archive_CreatedAt DEFAULT (GETDATE())
    );
END;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_Archive_Year_Month'
      AND object_id = OBJECT_ID('dbo.Archive')
)
BEGIN
    CREATE INDEX IX_Archive_Year_Month ON dbo.Archive([Year], [Month]);
END;
GO
