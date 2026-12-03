USE [KopshtiIm];
GO

-- VIEW 1: Child roster with class and teacher names.
CREATE OR ALTER VIEW dbo.vw_ClassRoster
AS
SELECT
    c.ChildId,
    c.FirstName,
    c.LastName,
    c.EnrollmentDate,
    g.GroupId,
    g.GroupName,
    t.FullName AS TeacherName
FROM dbo.Children AS c
INNER JOIN dbo.[Groups] AS g ON g.GroupId = c.GroupId
INNER JOIN dbo.Teachers AS t ON t.TeacherId = g.TeacherId;
GO

-- VIEW 2: Monthly fees with a readable payment status.
CREATE OR ALTER VIEW dbo.vw_MonthlyFeeStatus
AS
SELECT
    f.FeeId,
    c.ChildId,
    c.FirstName,
    c.LastName,
    f.BillingMonth,
    f.Amount,
    f.PaidDate,
    CASE WHEN f.PaidDate IS NULL THEN N'Unpaid' ELSE N'Paid' END
        AS PaymentStatus
FROM dbo.Fees AS f
INNER JOIN dbo.Children AS c ON c.ChildId = f.ChildId;
GO

-- CRUD 1: Create a monthly fee.
CREATE OR ALTER PROCEDURE dbo.usp_Fee_Create
    @ChildId INT,
    @BillingMonth DATE,
    @Amount DECIMAL(10,2),
    @FeeId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.Fees (ChildId, BillingMonth, Amount)
    VALUES (@ChildId, @BillingMonth, @Amount);

    SET @FeeId = CONVERT(INT, SCOPE_IDENTITY());
END;
GO

-- CRUD 2: Read a monthly fee.
CREATE OR ALTER PROCEDURE dbo.usp_Fee_Read
    @FeeId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT FeeId, ChildId, FirstName, LastName,
           BillingMonth, Amount, PaidDate, PaymentStatus
    FROM dbo.vw_MonthlyFeeStatus
    WHERE FeeId = @FeeId;
END;
GO

-- CRUD 3: Update the payment date. NULL marks the fee as unpaid.
CREATE OR ALTER PROCEDURE dbo.usp_Fee_Update
    @FeeId INT,
    @PaidDate DATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.Fees
    SET PaidDate = @PaidDate
    WHERE FeeId = @FeeId;

    IF @@ROWCOUNT = 0
        THROW 50001, 'Fee not found.', 1;
END;
GO

-- CRUD 4: Delete an unpaid fee, such as a charge entered by mistake.
CREATE OR ALTER PROCEDURE dbo.usp_Fee_Delete
    @FeeId INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.Fees
    WHERE FeeId = @FeeId
      AND PaidDate IS NULL;

    IF @@ROWCOUNT = 0
        THROW 50002, 'Fee not found or already paid.', 1;
END;
GO

-- BUSINESS PROCEDURE: Enroll a child and link a parent together.
CREATE OR ALTER PROCEDURE dbo.usp_EnrollChild
    @GroupId INT,
    @ParentId INT,
    @FirstName NVARCHAR(50),
    @LastName NVARCHAR(50),
    @DateOfBirth DATE,
    @EnrollmentDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Capacity SMALLINT;
    DECLARE @ChildId INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Serialize enrollment requests for the same class.
        SELECT @Capacity = Capacity
        FROM dbo.[Groups] WITH (UPDLOCK, HOLDLOCK)
        WHERE GroupId = @GroupId;

        IF @Capacity IS NULL
            THROW 50003, 'Class not found.', 1;

        IF NOT EXISTS (
            SELECT 1
            FROM dbo.Parents
            WHERE ParentId = @ParentId
        )
            THROW 50004, 'Parent not found.', 1;

        IF (
            SELECT COUNT(*)
            FROM dbo.Children
            WHERE GroupId = @GroupId
        ) >= @Capacity
            THROW 50005, 'Group is full.', 1;

        INSERT INTO dbo.Children
            (GroupId, FirstName, LastName, DateOfBirth, EnrollmentDate)
        VALUES
            (@GroupId, @FirstName, @LastName, @DateOfBirth, @EnrollmentDate);

        SET @ChildId = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO dbo.ChildParents (ChildId, ParentId)
        VALUES (@ChildId, @ParentId);

        COMMIT TRANSACTION;

        SELECT @ChildId AS EnrolledChildId;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH;
END;
GO

-- REPORT 1: Which children have unpaid fees for December 2026?
SELECT
    c.FirstName,
    c.LastName,
    f.BillingMonth,
    f.Amount AS AmountDue
FROM dbo.Fees AS f
INNER JOIN dbo.Children AS c ON c.ChildId = f.ChildId
WHERE f.BillingMonth = '20261201'
  AND f.PaidDate IS NULL
ORDER BY c.LastName, c.FirstName;

-- REPORT 2: What was each child's attendance status on December 1?
SELECT
    r.GroupName,
    r.FirstName,
    r.LastName,
    COALESCE(s.StatusName, N'Not recorded') AS AttendanceStatus
FROM dbo.vw_ClassRoster AS r
LEFT JOIN dbo.Attendance AS a
    ON a.ChildId = r.ChildId
   AND a.AttendanceDate = '20261201'
LEFT JOIN dbo.AttendanceStatuses AS s ON s.StatusId = a.StatusId
WHERE r.EnrollmentDate <= '20261201'
ORDER BY r.GroupName, r.LastName, r.FirstName;

-- REPORT 3: Which children were absent at least twice in December?
SELECT
    c.ChildId,
    c.FirstName,
    c.LastName,
    COUNT(*) AS AbsenceCount
FROM dbo.Attendance AS a
INNER JOIN dbo.Children AS c ON c.ChildId = a.ChildId
INNER JOIN dbo.AttendanceStatuses AS s ON s.StatusId = a.StatusId
WHERE s.StatusName = N'Absent'
  AND a.AttendanceDate >= '20261201'
  AND a.AttendanceDate < '20270101'
GROUP BY c.ChildId, c.FirstName, c.LastName
HAVING COUNT(*) >= 2
ORDER BY AbsenceCount DESC, c.ChildId;

-- REPORT 4: How many places are available in each class?
;WITH ClassHeadcounts AS (
    SELECT GroupId, COUNT(*) AS EnrolledCount
    FROM dbo.Children
    GROUP BY GroupId
)
SELECT
    g.GroupName,
    g.Capacity,
    COALESCE(h.EnrolledCount, 0) AS EnrolledCount,
    g.Capacity - COALESCE(h.EnrolledCount, 0) AS AvailablePlaces
FROM dbo.[Groups] AS g
LEFT JOIN ClassHeadcounts AS h ON h.GroupId = g.GroupId
ORDER BY g.GroupName;

-- REPORT 5: What is the latest attendance entry for each child?
;WITH RankedAttendance AS (
    SELECT
        ChildId,
        AttendanceDate,
        StatusId,
        ROW_NUMBER() OVER (
            PARTITION BY ChildId
            ORDER BY AttendanceDate DESC
        ) AS RowNumber
    FROM dbo.Attendance
)
SELECT
    c.FirstName,
    c.LastName,
    a.AttendanceDate,
    s.StatusName
FROM RankedAttendance AS a
INNER JOIN dbo.Children AS c ON c.ChildId = a.ChildId
INNER JOIN dbo.AttendanceStatuses AS s ON s.StatusId = a.StatusId
WHERE a.RowNumber = 1
ORDER BY c.LastName, c.FirstName;
GO

-- DEMO 1: Create, read, update, and delete a temporary fee.
DECLARE @DemoFeeId INT;

EXEC dbo.usp_Fee_Create
    @ChildId = 1,
    @BillingMonth = '20270101',
    @Amount = 120.00,
    @FeeId = @DemoFeeId OUTPUT;

EXEC dbo.usp_Fee_Read @FeeId = @DemoFeeId;

EXEC dbo.usp_Fee_Update @FeeId = @DemoFeeId, @PaidDate = '20270105';
EXEC dbo.usp_Fee_Read @FeeId = @DemoFeeId;

EXEC dbo.usp_Fee_Update @FeeId = @DemoFeeId, @PaidDate = NULL;
EXEC dbo.usp_Fee_Delete @FeeId = @DemoFeeId;
GO

-- DEMO 2: Enroll a child in Class D and link an existing parent.
EXEC dbo.usp_EnrollChild
    @GroupId = 4,
    @ParentId = 1,
    @FirstName = N'Mira',
    @LastName = N'Dema',
    @DateOfBirth = '20220510',
    @EnrollmentDate = '20261203';
GO

-- DEMO 3: A nonexistent parent should cause enrollment to fail.
BEGIN TRY
    EXEC dbo.usp_EnrollChild
        @GroupId = 4,
        @ParentId = 999,
        @FirstName = N'Test',
        @LastName = N'Child',
        @DateOfBirth = '20220510',
        @EnrollmentDate = '20261203';

    THROW 50006, 'Demo failed: enrollment should have been rejected.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 50004
        THROW;

    SELECT ERROR_MESSAGE() AS ExpectedFailure;
END CATCH;
GO
