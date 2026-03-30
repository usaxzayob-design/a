USE RestaurantSystem;
GO

-- Prevent duplicate attendance for the same employee/day
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'UQ_Att'
      AND object_id = OBJECT_ID('dbo.Attendance')
)
BEGIN
    ALTER TABLE dbo.Attendance
    ADD CONSTRAINT UQ_Att UNIQUE (EmployeeId, [Date]);
END;
GO

-- Optional: enforce known statuses
IF NOT EXISTS (
    SELECT 1
    FROM sys.check_constraints
    WHERE name = 'CK_Attendance_Status'
)
BEGIN
    ALTER TABLE dbo.Attendance
    ADD CONSTRAINT CK_Attendance_Status
    CHECK ([Status] IN (N'حاضر', N'غائب', N'اجازة'));
END;
GO

-- Salary table index for monthly retrieval
IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_Salaries_Employee_Month_Year'
      AND object_id = OBJECT_ID('dbo.Salaries')
)
BEGIN
    CREATE INDEX IX_Salaries_Employee_Month_Year
        ON dbo.Salaries (EmployeeId, [Month], [Year]);
END;
GO

-- Monthly attendance summary helper view
CREATE OR ALTER VIEW dbo.vwMonthlyAttendanceSummary
AS
SELECT
    a.EmployeeId,
    YEAR(a.[Date]) AS [Year],
    MONTH(a.[Date]) AS [Month],
    SUM(CASE WHEN a.[Status] = N'حاضر' THEN 1 ELSE 0 END) AS PresentDays,
    SUM(CASE WHEN a.[Status] = N'غائب' THEN 1 ELSE 0 END) AS AbsenceDays,
    SUM(CASE WHEN a.[Status] = N'اجازة' THEN 1 ELSE 0 END) AS LeaveDays
FROM dbo.Attendance a
GROUP BY a.EmployeeId, YEAR(a.[Date]), MONTH(a.[Date]);
GO
