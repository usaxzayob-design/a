-- Minimal schema matching requested steps
CREATE DATABASE RestaurantSystem;
GO

USE RestaurantSystem;
GO

CREATE TABLE Employees (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(100),
    Department NVARCHAR(100),
    JobTitle NVARCHAR(100),
    Phone NVARCHAR(20),
    Username NVARCHAR(50),
    Password NVARCHAR(100),
    Salary DECIMAL(10,2),
    CreatedAt DATETIME DEFAULT GETDATE()
);
GO

CREATE TABLE Attendance (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId INT,
    [Date] DATE,
    [Status] NVARCHAR(20),
    FOREIGN KEY (EmployeeId) REFERENCES Employees(Id)
);
GO

CREATE TABLE Salaries (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId INT,
    [Month] INT,
    [Year] INT,
    BaseSalary DECIMAL(10,2),
    Deductions DECIMAL(10,2),
    Loans DECIMAL(10,2),
    Bonuses DECIMAL(10,2),
    Additions DECIMAL(10,2),
    NetSalary DECIMAL(10,2),
    FOREIGN KEY (EmployeeId) REFERENCES Employees(Id)
);
GO
