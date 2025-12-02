CREATE DATABASE QL_SIEUTHIMINI_TIEMTAPHOA_TEST
Go
USE QL_SIEUTHIMINI_TIEMTAPHOA
GO
/***************************************
  0) Tạo bảng Audit (nếu chưa có)
****************************************/
IF OBJECT_ID('dbo.EmployeeAudit', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.EmployeeAudit
    (
        AuditId INT IDENTITY(1,1) PRIMARY KEY,
        Username NVARCHAR(100) NOT NULL,
        ActionType NVARCHAR(50) NOT NULL,
        ActionTime DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
        Detail NVARCHAR(MAX) NULL,
        ChangedBy NVARCHAR(100) NULL
    );
END
GO

/***************************************
  1) usp_AddEmployee:
     Thêm đồng thời vào TAIKHOAN + NHANVIEN trong TRANSACTION.
     Nếu có lỗi => rollback.
****************************************/
IF OBJECT_ID('dbo.usp_AddEmployee', 'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_AddEmployee;
GO

CREATE PROCEDURE dbo.usp_AddEmployee
    @Username NVARCHAR(100),
    @Password NVARCHAR(200),
    @Email NVARCHAR(200),
    @MaRole INT,
    @Hoten NVARCHAR(200),
    @GioiTinh NVARCHAR(10), -- 'Nam' hoặc N'Nữ'
    @NgaySinh DATE = NULL,
    @DiaChi NVARCHAR(300) = NULL,
    @Sdt NVARCHAR(50) = NULL,
    @ChucVu NVARCHAR(200) = NULL,
    @Luong DECIMAL(18,2) = NULL,
    @PerformedBy NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;

        -- kiểm tra trùng username
        IF EXISTS (SELECT 1 FROM dbo.TAIKHOAN WHERE Username = @Username)
        BEGIN
            THROW 51000, 'Username đã tồn tại', 1;
        END

        INSERT INTO dbo.TAIKHOAN(Username, Password, Email, MaRole)
        VALUES(@Username, @Password, @Email, @MaRole);

        INSERT INTO dbo.NHANVIEN(Username, Hoten, GioiTinh, Ngaysinh, Diachi, Sdt, Chucvu, Luong)
        VALUES(@Username, @Hoten, @GioiTinh, @NgaySinh, @DiaChi, @Sdt, @ChucVu, @Luong);

        INSERT INTO dbo.EmployeeAudit (Username, ActionType, Detail, ChangedBy)
        VALUES(@Username, 'CREATE', CONCAT('Tạo tài khoản và nhân viên: ', @Hoten), @PerformedBy);

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRAN;

        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrNum INT = ERROR_NUMBER();
        THROW @ErrNum, @ErrMsg, 1;
    END CATCH
END
GO

/***************************************
  2) usp_UpdateSalary:
     Cập nhật lương và lưu audit
****************************************/
IF OBJECT_ID('dbo.usp_UpdateSalary', 'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_UpdateSalary;
GO

CREATE PROCEDURE dbo.usp_UpdateSalary
    @Username NVARCHAR(100),
    @NewSalary DECIMAL(18,2),
    @PerformedBy NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @OldSalary DECIMAL(18,2);

    SELECT @OldSalary = Luong FROM dbo.NHANVIEN WHERE Username = @Username;

    IF @OldSalary IS NULL
    BEGIN
        THROW 51001, 'Nhân viên không tồn tại', 1;
    END

    UPDATE dbo.NHANVIEN
    SET Luong = @NewSalary
    WHERE Username = @Username;

    INSERT INTO dbo.EmployeeAudit (Username, ActionType, Detail, ChangedBy)
    VALUES(@Username, 'UPDATE_SALARY', CONCAT('Lương: ', ISNULL(CONVERT(NVARCHAR(30), @OldSalary), 'NULL'), ' -> ', CONVERT(NVARCHAR(30), @NewSalary)), @PerformedBy);
END
GO

/***************************************
  3) Scalar function: tính tuổi từ Ngày sinh
****************************************/
IF OBJECT_ID('dbo.fn_CalcAge', 'FN') IS NOT NULL
    DROP FUNCTION dbo.fn_CalcAge;
GO

CREATE FUNCTION dbo.fn_CalcAge(@dob DATE)
RETURNS INT
AS
BEGIN
    DECLARE @age INT;
    IF @dob IS NULL
        SET @age = NULL;
    ELSE
        SET @age = DATEDIFF(YEAR, @dob, GETDATE()) 
                   - CASE WHEN DATEFROMPARTS(YEAR(GETDATE()), MONTH(@dob), DAY(@dob)) > GETDATE() THEN 1 ELSE 0 END;
    RETURN @age;
END
GO

/***************************************
  4) Inline table-valued function: tìm bằng tên (LIKE)
****************************************/
IF OBJECT_ID('dbo.ufn_SearchEmployees', 'IF') IS NOT NULL
    DROP FUNCTION dbo.ufn_SearchEmployees;
GO

CREATE FUNCTION dbo.ufn_SearchEmployees(@q NVARCHAR(200))
RETURNS TABLE
AS
RETURN
(
    SELECT nv.Username, nv.Hoten, nv.GioiTinh, nv.Ngaysinh, nv.Diachi, nv.Sdt, nv.Chucvu, nv.Luong, tk.Email, tk.MaRole
    FROM dbo.NHANVIEN nv
    INNER JOIN dbo.TAIKHOAN tk ON nv.Username = tk.Username
    WHERE nv.Hoten LIKE '%' + @q + '%' OR nv.Username LIKE '%' + @q + '%'
);
GO

/***************************************
  5) Trigger: sau khi insert NHANVIEN -> ghi audit
****************************************/
IF OBJECT_ID('dbo.tr_NHANVIEN_AfterInsert_Log', 'TR') IS NOT NULL
    DROP TRIGGER dbo.tr_NHANVIEN_AfterInsert_Log;
GO

CREATE TRIGGER dbo.tr_NHANVIEN_AfterInsert_Log
ON dbo.NHANVIEN
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.EmployeeAudit (Username, ActionType, Detail)
    SELECT i.Username, 'INSERT_NHANVIEN', CONCAT('Tạo nhân viên: ', i.Hoten, ' (', i.Chucvu, ')')
    FROM inserted i;
END
GO

/***************************************
  6) Trigger: ngăn xóa tài khoản admin (INSTEAD OF DELETE)
     Nếu user có MaRole = 1 thì không cho xóa.
****************************************/
IF OBJECT_ID('dbo.tr_TAIKHOAN_PreventAdminDelete', 'TR') IS NOT NULL
    DROP TRIGGER dbo.tr_TAIKHOAN_PreventAdminDelete;
GO

CREATE TRIGGER dbo.tr_TAIKHOAN_PreventAdminDelete
ON dbo.TAIKHOAN
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Nếu trong deleted có admin (MaRole = 1) thì block
    IF EXISTS (
        SELECT 1
        FROM deleted d
        WHERE d.MaRole = 1
    )
    BEGIN
        RAISERROR('Không được phép xóa tài khoản có quyền Admin.', 16, 1);
        RETURN;
    END

    -- Nếu không có admin, thì thực hiện xóa (xóa cả tài khoản)
    DELETE t
    FROM dbo.TAIKHOAN t
    INNER JOIN deleted d ON t.Username = d.Username;
END
GO

/***************************************
  7) Cursor example:
     usp_GiveRaise_Cursor: duyệt tất cả nhân viên, tăng lương theo %
     (ví dụ minh hoạ cursor)
****************************************/
IF OBJECT_ID('dbo.usp_GiveRaise_Cursor', 'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_GiveRaise_Cursor;
GO

CREATE PROCEDURE dbo.usp_GiveRaise_Cursor
    @Percent DECIMAL(5,2), -- ví dụ 5 => 5%
    @PerformedBy NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Username NVARCHAR(100);
    DECLARE @Old DECIMAL(18,2);
    DECLARE @New DECIMAL(18,2);

    DECLARE emp_cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT Username, Luong FROM dbo.NHANVIEN
        WHERE Luong IS NOT NULL;

    OPEN emp_cursor;
    FETCH NEXT FROM emp_cursor INTO @Username, @Old;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @New = ROUND(@Old * (1 + @Percent / 100.0), 2);

        UPDATE dbo.NHANVIEN
        SET Luong = @New
        WHERE Username = @Username;

        INSERT INTO dbo.EmployeeAudit (Username, ActionType, Detail, ChangedBy)
        VALUES(@Username, 'GIVE_RAISE', CONCAT('Tăng ', CONVERT(NVARCHAR(20), @Percent), '%: ', CONVERT(NVARCHAR(30), @Old), ' -> ', CONVERT(NVARCHAR(30), @New)), @PerformedBy);

        FETCH NEXT FROM emp_cursor INTO @Username, @Old;
    END

    CLOSE emp_cursor;
    DEALLOCATE emp_cursor;
END
GO

/***************************************
  8) usp_DeleteEmployeeWithAccount:
     Xóa nhân viên + tài khoản trong 1 TRANSACTION (xóa NHANVIEN trước)
****************************************/
IF OBJECT_ID('dbo.usp_DeleteEmployeeWithAccount', 'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_DeleteEmployeeWithAccount;
GO

CREATE PROCEDURE dbo.usp_DeleteEmployeeWithAccount
    @Username NVARCHAR(100),
    @PerformedBy NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;

        -- đảm bảo tồn tại
        IF NOT EXISTS (SELECT 1 FROM dbo.NHANVIEN WHERE Username = @Username)
        BEGIN
            THROW 51002, 'Nhân viên không tồn tại', 1;
        END

        -- delete child (NHANVIEN) trước
        DELETE FROM dbo.NHANVIEN WHERE Username = @Username;

        -- delete parent (TAIKHOAN)
        DELETE FROM dbo.TAIKHOAN WHERE Username = @Username;

        INSERT INTO dbo.EmployeeAudit (Username, ActionType, Detail, ChangedBy)
        VALUES(@Username, 'DELETE', 'Xóa nhân viên và tài khoản', @PerformedBy);

        COMMIT TRAN;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRAN;

        THROW;
    END CATCH
END
GO
--------------------------
-- DỮ LIỆU ĐỂ LÀM BÀI-----
--------------------------
-- 1) Thêm 1 nhân viên mới (trong transaction)
EXEC dbo.usp_AddEmployee
    @Username = 'testuser1',
    @Password = '12345',
    @Email = 'test1@example.com',
    @MaRole = 2,
    @Hoten = N'Test User 1',
    @GioiTinh = N'Nam',
    @NgaySinh = '1995-01-10',
    @DiaChi = N'Hanoi',
    @Sdt = '0900000001',
    @ChucVu = N'NV',
    @Luong = 8000000,
    @PerformedBy = 'system';

-- 2) Cập nhật lương
EXEC dbo.usp_UpdateSalary @Username = 'testuser1', @NewSalary = 8500000, @PerformedBy = 'admin';

-- 3) Tính tuổi
SELECT dbo.fn_CalcAge('1995-01-10') AS Age;

-- 4) Tìm nhân viên tên 'Test'
SELECT * FROM dbo.ufn_SearchEmployees('Test');

-- 5) Dùng cursor tăng lương tất cả nhân viên 3%
EXEC dbo.usp_GiveRaise_Cursor @Percent = 3, @PerformedBy = 'admin';

-- 6) Xóa an toàn
EXEC dbo.usp_DeleteEmployeeWithAccount @Username = 'testuser1', @PerformedBy = 'admin';

-- 7) Kiểm tra log
SELECT TOP 100 * FROM dbo.EmployeeAudit ORDER BY AuditId DESC;
