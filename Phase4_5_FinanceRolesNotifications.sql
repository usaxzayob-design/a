USE RestaurantSystem;
GO

IF OBJECT_ID('dbo.Restaurants', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Restaurants (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        Name NVARCHAR(100) NOT NULL,
        CreatedAt DATETIME NOT NULL CONSTRAINT DF_Restaurants_CreatedAt DEFAULT (GETDATE())
    );
END;
GO

IF OBJECT_ID('dbo.DailyFinance', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.DailyFinance (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        RestaurantId INT NOT NULL,
        [Date] DATE NOT NULL,
        Sales DECIMAL(10,2) NOT NULL CONSTRAINT DF_DailyFinance_Sales DEFAULT (0),
        Expenses DECIMAL(10,2) NOT NULL CONSTRAINT DF_DailyFinance_Expenses DEFAULT (0),
        Loans DECIMAL(10,2) NOT NULL CONSTRAINT DF_DailyFinance_Loans DEFAULT (0),
        ExternalExpenses DECIMAL(10,2) NOT NULL CONSTRAINT DF_DailyFinance_External DEFAULT (0),
        NetProfit DECIMAL(10,2) NOT NULL,
        CreatedAt DATETIME NOT NULL CONSTRAINT DF_DailyFinance_CreatedAt DEFAULT (GETDATE()),
        CONSTRAINT FK_DailyFinance_Restaurant FOREIGN KEY (RestaurantId) REFERENCES dbo.Restaurants(Id)
    );
END;
GO

IF OBJECT_ID('dbo.Debts', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Debts (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        Name NVARCHAR(100) NOT NULL,
        Amount DECIMAL(10,2) NOT NULL,
        Paid DECIMAL(10,2) NOT NULL CONSTRAINT DF_Debts_Paid DEFAULT (0),
        [Date] DATE NOT NULL,
        Notes NVARCHAR(255) NULL,
        CreatedAt DATETIME NOT NULL CONSTRAINT DF_Debts_CreatedAt DEFAULT (GETDATE())
    );
END;
GO

IF COL_LENGTH('dbo.Employees', 'Role') IS NULL
BEGIN
    ALTER TABLE dbo.Employees ADD Role NVARCHAR(50) NOT NULL CONSTRAINT DF_Employees_Role DEFAULT (N'User');
END;
GO

IF OBJECT_ID('dbo.Settings', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Settings (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        SiteName NVARCHAR(100) NOT NULL,
        AdminUser NVARCHAR(50) NOT NULL,
        AdminPass NVARCHAR(100) NOT NULL,
        WhatsAppEnabled BIT NOT NULL CONSTRAINT DF_Settings_WhatsAppEnabled DEFAULT (0),
        CreatedAt DATETIME NOT NULL CONSTRAINT DF_Settings_CreatedAt DEFAULT (GETDATE())
    );
END;
GO

IF OBJECT_ID('dbo.Notifications', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Notifications (
        Id INT IDENTITY(1,1) PRIMARY KEY,
        EmployeeId INT NOT NULL,
        Message NVARCHAR(255) NOT NULL,
        [Date] DATETIME NOT NULL CONSTRAINT DF_Notifications_Date DEFAULT (GETDATE()),
        Seen BIT NOT NULL CONSTRAINT DF_Notifications_Seen DEFAULT (0),
        CONSTRAINT FK_Notifications_Employee FOREIGN KEY (EmployeeId) REFERENCES dbo.Employees(Id)
    );
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_DailyFinance_Restaurant_Date' AND object_id = OBJECT_ID('dbo.DailyFinance')
)
BEGIN
    CREATE INDEX IX_DailyFinance_Restaurant_Date ON dbo.DailyFinance(RestaurantId, [Date]);
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Notifications_Employee_Date' AND object_id = OBJECT_ID('dbo.Notifications')
)
BEGIN
    CREATE INDEX IX_Notifications_Employee_Date ON dbo.Notifications(EmployeeId, [Date] DESC);
END;
GO
