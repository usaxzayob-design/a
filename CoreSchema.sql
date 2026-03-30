-- Core SQL Server schema for HR + restaurant finance system
-- Target: SQL Server 2019+

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- 1) Employees
CREATE TABLE dbo.Employees (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL,
    Department NVARCHAR(100) NULL,
    JobTitle NVARCHAR(100) NULL,
    Phone NVARCHAR(20) NULL,
    Username NVARCHAR(50) NOT NULL,
    PasswordHash NVARCHAR(255) NOT NULL,
    Salary DECIMAL(10,2) NOT NULL CONSTRAINT DF_Employees_Salary DEFAULT (0),
    IsActive BIT NOT NULL CONSTRAINT DF_Employees_IsActive DEFAULT (1),
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_Employees_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT UQ_Employees_Username UNIQUE (Username),
    CONSTRAINT CK_Employees_Salary_NonNegative CHECK (Salary >= 0)
);
GO

-- 2) Attendance
CREATE TABLE dbo.Attendance (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId INT NOT NULL,
    [Date] DATE NOT NULL,
    [Status] NVARCHAR(20) NOT NULL,
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_Attendance_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT FK_Attendance_Employee FOREIGN KEY (EmployeeId) REFERENCES dbo.Employees(Id),
    CONSTRAINT UQ_Attendance_Employee_Date UNIQUE (EmployeeId, [Date]),
    CONSTRAINT CK_Attendance_Status CHECK ([Status] IN (N'حاضر', N'غائب', N'اجازة'))
);
GO

-- 3) SalaryDetails
CREATE TABLE dbo.SalaryDetails (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId INT NOT NULL,
    [Month] INT NOT NULL,
    [Year] INT NOT NULL,
    TotalSalary DECIMAL(10,2) NOT NULL CONSTRAINT DF_SalaryDetails_Total DEFAULT (0),
    Deductions DECIMAL(10,2) NOT NULL CONSTRAINT DF_SalaryDetails_Deductions DEFAULT (0),
    Loans DECIMAL(10,2) NOT NULL CONSTRAINT DF_SalaryDetails_Loans DEFAULT (0),
    Bonuses DECIMAL(10,2) NOT NULL CONSTRAINT DF_SalaryDetails_Bonuses DEFAULT (0),
    Additions DECIMAL(10,2) NOT NULL CONSTRAINT DF_SalaryDetails_Additions DEFAULT (0),
    NetSalary AS (TotalSalary - Deductions - Loans + Bonuses + Additions) PERSISTED,
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_SalaryDetails_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT FK_SalaryDetails_Employee FOREIGN KEY (EmployeeId) REFERENCES dbo.Employees(Id),
    CONSTRAINT UQ_SalaryDetails_Employee_Period UNIQUE (EmployeeId, [Month], [Year]),
    CONSTRAINT CK_SalaryDetails_Month CHECK ([Month] BETWEEN 1 AND 12),
    CONSTRAINT CK_SalaryDetails_Year CHECK ([Year] BETWEEN 2000 AND 2100)
);
GO

-- 4) Restaurants
CREATE TABLE dbo.Restaurants (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Restaurants_IsActive DEFAULT (1),
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_Restaurants_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT UQ_Restaurants_Name UNIQUE (Name)
);
GO

-- 5) DailyAccounts
CREATE TABLE dbo.DailyAccounts (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    RestaurantId INT NOT NULL,
    [Date] DATE NOT NULL,
    Sales DECIMAL(10,2) NOT NULL CONSTRAINT DF_DailyAccounts_Sales DEFAULT (0),
    Expenses DECIMAL(10,2) NOT NULL CONSTRAINT DF_DailyAccounts_Expenses DEFAULT (0),
    Profit AS (Sales - Expenses) PERSISTED,
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_DailyAccounts_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT FK_DailyAccounts_Restaurant FOREIGN KEY (RestaurantId) REFERENCES dbo.Restaurants(Id),
    CONSTRAINT UQ_DailyAccounts_Restaurant_Date UNIQUE (RestaurantId, [Date]),
    CONSTRAINT CK_DailyAccounts_Sales_NonNegative CHECK (Sales >= 0),
    CONSTRAINT CK_DailyAccounts_Expenses_NonNegative CHECK (Expenses >= 0)
);
GO

-- 6) Debts
CREATE TABLE dbo.Debts (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    PersonName NVARCHAR(100) NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    [Date] DATE NOT NULL,
    Notes NVARCHAR(255) NULL,
    Paid BIT NOT NULL CONSTRAINT DF_Debts_Paid DEFAULT (0),
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_Debts_CreatedAt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT CK_Debts_Amount_Positive CHECK (Amount > 0)
);
GO

-- Optional advanced tables
CREATE TABLE dbo.Roles (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    RoleName NVARCHAR(30) NOT NULL UNIQUE
);
GO

CREATE TABLE dbo.AuditLogs (
    Id BIGINT IDENTITY(1,1) PRIMARY KEY,
    UserName NVARCHAR(50) NULL,
    ActionName NVARCHAR(100) NOT NULL,
    EntityName NVARCHAR(100) NULL,
    EntityId NVARCHAR(50) NULL,
    Details NVARCHAR(MAX) NULL,
    CreatedAt DATETIME2 NOT NULL CONSTRAINT DF_AuditLogs_CreatedAt DEFAULT (SYSUTCDATETIME())
);
GO

CREATE INDEX IX_Attendance_Employee_Date ON dbo.Attendance(EmployeeId, [Date]);
CREATE INDEX IX_SalaryDetails_Employee_Year_Month ON dbo.SalaryDetails(EmployeeId, [Year], [Month]);
CREATE INDEX IX_DailyAccounts_Restaurant_Date ON dbo.DailyAccounts(RestaurantId, [Date]);
CREATE INDEX IX_Debts_Paid_Date ON dbo.Debts(Paid, [Date]);
GO
