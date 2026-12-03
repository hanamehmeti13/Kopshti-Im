USE [KopshtiIm];
GO

SET XACT_ABORT ON;
BEGIN TRANSACTION;

-- 1. Teachers
INSERT INTO dbo.Teachers (FullName, Email)
VALUES
    (N'Elira Hoxha', N'elira@example.com'),
    (N'Arben Krasniqi', N'arben@example.com'),
    (N'Besa Gashi', N'besa@example.com'),
    (N'Drita Berisha', N'drita@example.com');

-- 2. Classes
INSERT INTO dbo.[Groups] (TeacherId, GroupName, Capacity)
VALUES
    (1, N'Class A', 10),
    (2, N'Class B', 8),
    (3, N'Class C', 10),
    (4, N'Class D', 7);

-- 3. Parents and guardians
-- The placeholder password values are for database testing only.
INSERT INTO dbo.Parents (FullName, Phone, Email, LoginName, PasswordHash)
VALUES
    (N'Arta Dema', N'000-000-0001', N'arta@example.com', N'arta.dema', N'DEMO-NO-LOGIN'),
    (N'Luan Kola', N'000-000-0002', N'luan@example.com', N'luan.kola', N'DEMO-NO-LOGIN'),
    (N'Nora Leka', N'000-000-0003', N'nora@example.com', N'nora.leka', N'DEMO-NO-LOGIN'),
    (N'Ilir Shala', N'000-000-0004', N'ilir@example.com', N'ilir.shala', N'DEMO-NO-LOGIN'),
    (N'Jona Rexha', N'000-000-0005', NULL, N'jona.rexha', N'DEMO-NO-LOGIN'),
    (N'Agon Morina', N'000-000-0006', N'agon@example.com', N'agon.morina', N'DEMO-NO-LOGIN'),
    (N'Era Rama', N'000-000-0007', N'era@example.com', N'era.rama', N'DEMO-NO-LOGIN'),
    (N'Valon Sopa', N'000-000-0008', N'valon@example.com', N'valon.sopa', N'DEMO-NO-LOGIN'),
    (N'Vesa Aliu', N'000-000-0009', N'vesa@example.com', N'vesa.aliu', N'DEMO-NO-LOGIN'),
    (N'Fidan Nika', N'000-000-0010', N'fidan@example.com', N'fidan.nika', N'DEMO-NO-LOGIN');

-- 4. Children
-- Class A has 3 children, Class B has 4, Class C has 3, and Class D is empty.
INSERT INTO dbo.Children (GroupId, FirstName, LastName, DateOfBirth, EnrollmentDate)
VALUES
    (1, N'Lina', N'Dema', '20220412', '20260901'),
    (1, N'Bora', N'Kola', '20220308', '20260901'),
    (1, N'Dion', N'Leka', '20220918', '20260901'),
    (2, N'Ari', N'Dema', '20230514', '20260901'),
    (2, N'Lea', N'Shala', '20230221', '20260901'),
    (2, N'Rin', N'Rexha', '20230707', '20260901'),
    (2, N'Dea', N'Morina', '20230316', '20260915'),
    (3, N'Alma', N'Rama', '20210522', '20260901'),
    (3, N'Jon', N'Sopa', '20211110', '20260901'),
    (3, N'Ema', N'Aliu', '20210729', '20261001');

-- 5. Guardian links
-- Arta is linked to Lina and Ari. Lina has two linked guardians.
INSERT INTO dbo.ChildParents (ChildId, ParentId)
VALUES
    (1, 1),
    (1, 10),
    (2, 2),
    (3, 3),
    (4, 1),
    (5, 4),
    (6, 5),
    (7, 6),
    (8, 7),
    (9, 8),
    (10, 9);

-- 6. Attendance statuses
INSERT INTO dbo.AttendanceStatuses (StatusId, StatusName)
VALUES
    (1, N'Present'),
    (2, N'Absent'),
    (3, N'Excused');

-- 7. Daily attendance
-- Ema has no entry on December 1. Bora is absent on both days.
INSERT INTO dbo.Attendance (ChildId, TeacherId, StatusId, AttendanceDate)
VALUES
    (1,  1, 1, '20261201'),
    (2,  1, 2, '20261201'),
    (3,  1, 1, '20261201'),
    (4,  2, 1, '20261201'),
    (5,  2, 3, '20261201'),
    (6,  2, 1, '20261201'),
    (7,  2, 1, '20261201'),
    (8,  3, 1, '20261201'),
    (9,  3, 1, '20261201'),
    (1,  1, 1, '20261202'),
    (2,  1, 2, '20261202'),
    (4,  2, 1, '20261202'),
    (10, 3, 1, '20261202');

-- 8. Monthly fees
-- NULL in PaidDate means the fee is unpaid.
INSERT INTO dbo.Fees (ChildId, BillingMonth, Amount, PaidDate)
VALUES
    (1,  '20261201', 120.00, '20261201'),
    (2,  '20261201', 120.00, NULL),
    (3,  '20261201', 120.00, '20261202'),
    (4,  '20261201', 110.00, '20261201'),
    (5,  '20261201', 110.00, NULL),
    (6,  '20261201', 110.00, '20261202'),
    (7,  '20261201', 110.00, NULL),
    (8,  '20261201', 130.00, '20261201'),
    (9,  '20261201', 130.00, '20261202'),
    (10, '20261201', 130.00, NULL);

COMMIT TRANSACTION;
GO