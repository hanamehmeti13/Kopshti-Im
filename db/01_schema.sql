

DROP DATABASE IF EXISTS [KopshtiIm];
GO

CREATE DATABASE [KopshtiIm];
GO

USE [KopshtiIm];
GO

CREATE TABLE dbo.Teachers (
    TeacherId INT IDENTITY(1,1) NOT NULL,
    FullName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(254) NOT NULL,

    CONSTRAINT PK_Teachers PRIMARY KEY (TeacherId),
    CONSTRAINT UQ_Teachers_Email UNIQUE (Email)
);

CREATE TABLE dbo.[Groups] (
    GroupId INT IDENTITY(1,1) NOT NULL,
    TeacherId INT NOT NULL,
    GroupName NVARCHAR(60) NOT NULL,
    Capacity SMALLINT NOT NULL,

    CONSTRAINT PK_Groups PRIMARY KEY (GroupId),
    CONSTRAINT FK_Groups_Teachers FOREIGN KEY (TeacherId)
        REFERENCES dbo.Teachers (TeacherId),
    CONSTRAINT UQ_Groups_GroupName UNIQUE (GroupName),
    CONSTRAINT CK_Groups_Capacity CHECK (Capacity > 0)
);

CREATE TABLE dbo.Parents (
    ParentId INT IDENTITY(1,1) NOT NULL,
    FullName NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(25) NOT NULL,
    Email NVARCHAR(254) NULL,
    LoginName NVARCHAR(80) NOT NULL,
    PasswordHash NVARCHAR(255) NOT NULL,

    CONSTRAINT PK_Parents PRIMARY KEY (ParentId),
    CONSTRAINT UQ_Parents_LoginName UNIQUE (LoginName)
);

CREATE TABLE dbo.Children (
    ChildId INT IDENTITY(1,1) NOT NULL,
    GroupId INT NOT NULL,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    DateOfBirth DATE NOT NULL,
    EnrollmentDate DATE NOT NULL
        CONSTRAINT DF_Children_EnrollmentDate DEFAULT (CONVERT(DATE, GETDATE())),

    CONSTRAINT PK_Children PRIMARY KEY (ChildId),
    CONSTRAINT FK_Children_Groups FOREIGN KEY (GroupId)
        REFERENCES dbo.[Groups] (GroupId),
    CONSTRAINT CK_Children_EnrollmentDate CHECK (EnrollmentDate >= DateOfBirth)
);

-- A child can have multiple guardians, and a guardian can have multiple children.
CREATE TABLE dbo.ChildParents (
    ChildId INT NOT NULL,
    ParentId INT NOT NULL,

    CONSTRAINT PK_ChildParents PRIMARY KEY (ChildId, ParentId),
    CONSTRAINT FK_ChildParents_Children FOREIGN KEY (ChildId)
        REFERENCES dbo.Children (ChildId),
    CONSTRAINT FK_ChildParents_Parents FOREIGN KEY (ParentId)
        REFERENCES dbo.Parents (ParentId)
);

CREATE TABLE dbo.AttendanceStatuses (
    StatusId TINYINT NOT NULL,
    StatusName NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_AttendanceStatuses PRIMARY KEY (StatusId),
    CONSTRAINT UQ_AttendanceStatuses_StatusName UNIQUE (StatusName)
);

CREATE TABLE dbo.Attendance (
    AttendanceId INT IDENTITY(1,1) NOT NULL,
    ChildId INT NOT NULL,
    TeacherId INT NOT NULL,
    StatusId TINYINT NOT NULL,
    AttendanceDate DATE NOT NULL
        CONSTRAINT DF_Attendance_AttendanceDate DEFAULT (CONVERT(DATE, GETDATE())),

    CONSTRAINT PK_Attendance PRIMARY KEY (AttendanceId),
    CONSTRAINT FK_Attendance_Children FOREIGN KEY (ChildId)
        REFERENCES dbo.Children (ChildId),
    CONSTRAINT FK_Attendance_Teachers FOREIGN KEY (TeacherId)
        REFERENCES dbo.Teachers (TeacherId),
    CONSTRAINT FK_Attendance_AttendanceStatuses FOREIGN KEY (StatusId)
        REFERENCES dbo.AttendanceStatuses (StatusId),
    CONSTRAINT UQ_Attendance_Child_Date UNIQUE (ChildId, AttendanceDate)
);

CREATE TABLE dbo.Fees (
    FeeId INT IDENTITY(1,1) NOT NULL,
    ChildId INT NOT NULL,
    BillingMonth DATE NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    PaidDate DATE NULL,

    CONSTRAINT PK_Fees PRIMARY KEY (FeeId),
    CONSTRAINT FK_Fees_Children FOREIGN KEY (ChildId)
        REFERENCES dbo.Children (ChildId),
    CONSTRAINT UQ_Fees_Child_Month UNIQUE (ChildId, BillingMonth),
    CONSTRAINT CK_Fees_BillingMonth CHECK (DAY(BillingMonth) = 1),
    CONSTRAINT CK_Fees_Amount CHECK (Amount > 0)
);
GO