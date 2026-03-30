USE RestaurantSystem;
GO

IF COL_LENGTH('dbo.Salaries', 'AbsenceDays') IS NULL
BEGIN
    ALTER TABLE dbo.Salaries ADD AbsenceDays INT NOT NULL CONSTRAINT DF_Salaries_AbsenceDays DEFAULT (0);
END;
GO

IF COL_LENGTH('dbo.Salaries', 'LeaveDays') IS NULL
BEGIN
    ALTER TABLE dbo.Salaries ADD LeaveDays INT NOT NULL CONSTRAINT DF_Salaries_LeaveDays DEFAULT (0);
END;
GO

IF COL_LENGTH('dbo.Salaries', 'DailySalary') IS NULL
BEGIN
    ALTER TABLE dbo.Salaries ADD DailySalary DECIMAL(10,2) NULL;
END;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_Salaries_Employee_Period'
      AND object_id = OBJECT_ID('dbo.Salaries')
)
BEGIN
    CREATE INDEX IX_Salaries_Employee_Period ON dbo.Salaries(EmployeeId, [Year], [Month]);
END;
GO
