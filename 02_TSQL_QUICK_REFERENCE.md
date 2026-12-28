# TÀI LIỆU TRA CỨU NHANH T-SQL (MS SQL SERVER QUICK REFERENCE)

> Tài liệu tra cứu cú pháp nhanh khi đang code thực hành trên **SQL Server 2012+ / SSMS / `sqlcmd`**.

---

## 1. QUY TẮC BATCH & KIỂM TRA TỒN TẠI (SQL SERVER 2012+)

```sql
-- Tạo DB nếu chưa có
IF DB_ID(N'TenDB') IS NULL CREATE DATABASE TenDB;
GO
USE TenDB;
GO

-- Xóa đối tượng an toàn (KHÔNG dùng DROP ... IF EXISTS nếu yêu cầu 2012+)
-- Type: 'U' = Table, 'V' = View, 'P' = Procedure, 'TR' = Trigger
IF OBJECT_ID(N'dbo.TenBang', N'U') IS NOT NULL DROP TABLE dbo.TenBang;
IF OBJECT_ID(N'dbo.TenView', N'V') IS NOT NULL DROP VIEW dbo.TenView;
IF OBJECT_ID(N'dbo.usp_Ten', N'P') IS NOT NULL DROP PROCEDURE dbo.usp_Ten;
IF OBJECT_ID(N'dbo.trg_Ten', N'TR') IS NOT NULL DROP TRIGGER dbo.trg_Ten;
GO

-- Luôn tách bằng GO trước CREATE VIEW / PROCEDURE / TRIGGER
```

---

## 2. HÀM CƠ BẢN & TRUY VẤN T-SQL

### 2.1. Hàm chuỗi, ngày giờ, chuyển đổi & NULL
| Nhóm | Hàm & Cú pháp | Ví dụ / Ghi chú |
|---|---|---|
| **Chuỗi** | `CONCAT(a, b, ...)` | Nối chuỗi, tự bỏ qua `NULL` |
| | `LEFT(s, n)` / `RIGHT(s, n)` | Cắt `n` ký tự trái/phải |
| | `SUBSTRING(s, start, len)` | Bắt đầu từ vị trí `1` |
| | `LEN(s)` / `LTRIM(s)` / `RTRIM(s)` | Độ dài / bỏ khoảng trắng |
| | `LOWER(s)` / `UPPER(s)` | Chữ thường / chữ hoa |
| | `REPLACE(s, old, new)` | Thay thế chuỗi |
| **Ngày giờ** | `GETDATE()` / `SYSDATETIME()` | Ngày giờ hiện tại (`SYSDATETIME()` chính xác hơn để đo ms) |
| | `DATEADD(unit, n, date)` | `DATEADD(DAY, 14, NGAYMUON)` (`DAY`, `MONTH`, `YEAR`) |
| | `DATEDIFF(unit, start, end)` | `DATEDIFF(MILLISECOND, @t0, SYSDATETIME())` |
| | `YEAR(d)` / `MONTH(d)` / `DAY(d)` | Lấy năm/tháng/ngày (tránh dùng trên cột ở `WHERE` để giữ SARGable) |
| **Chuyển đổi** | `CAST(expr AS type)` | `CAST(n AS NVARCHAR(10))` |
| | `CONVERT(type, expr, style)` | `CONVERT(DATE, '31/12/2026', 103)` (style `103` = `dd/mm/yyyy`) |
| **NULL & Điều kiện** | `ISNULL(a, b)` / `COALESCE(a, b, c)` | Trả về giá trị đầu tiên khác `NULL` |
| | `CASE WHEN cond THEN x ELSE y END` | Rẽ nhánh điều kiện |
| | `CHOOSE(idx, v1, v2, ...)` | Chọn giá trị theo chỉ số 1-based |
| **Kiểm tra dữ liệu** | `CHECKSUM_AGG(CHECKSUM(c1, c2))` | Tạo mã kiểm tra toàn bảng |

### 2.2. Truy vấn nâng cao (JOIN, NOT EXISTS, CTE, Window Functions)
```sql
-- Tránh bẫy NULL khi lọc "chưa có trong bảng khác": ưu tiên NOT EXISTS
SELECT d.MADG, d.HOTEN
FROM dbo.DOCGIA d
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.PHIEUMUON pm WHERE pm.MADG = d.MADG
);

-- CTE + Window Function (RANK / DENSE_RANK / ROW_NUMBER)
WITH ThongKe AS (
    SELECT THELOAI, MASACH, SOLUONG,
           DENSE_RANK() OVER (PARTITION BY THELOAI ORDER BY SOLUONG DESC) AS rnk
    FROM dbo.SACH
)
SELECT * FROM ThongKe WHERE rnk <= 3;

-- Lấy Top N (SQL Server dùng TOP, không dùng LIMIT)
SELECT TOP (5) * FROM dbo.SACH ORDER BY SOLUONG DESC;
```

---

## 3. INDEX & ĐO HIỆU NĂNG

```sql
-- Bật đo số trang đọc (logical reads) và thời gian CPU/Elapsed
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
-- Tắt sau khi đo:
-- SET STATISTICS IO OFF; SET STATISTICS TIME OFF;

-- Tạo Nonclustered Index thường
CREATE NONCLUSTERED INDEX IX_PM_MADG ON dbo.PHIEUMUON (MADG);

-- Tạo Covering Index (thêm cột INCLUDE để tránh Key Lookup)
CREATE NONCLUSTERED INDEX IX_PM_NGAYMUON
ON dbo.PHIEUMUON (NGAYMUON)
INCLUDE (NGAYTRA);

-- Xóa Index
DROP INDEX IX_PM_MADG ON dbo.PHIEUMUON;

-- Đo thời gian thực thi bằng T-SQL (ms)
DECLARE @t0 DATETIME2 = SYSDATETIME();
-- ... câu lệnh cần đo ...
SELECT DATEDIFF(MILLISECOND, @t0, SYSDATETIME()) AS ElapsedMs;
```

### Quy tắc viết lại SARGable
| Non-SARGable (tránh) | SARGable (nên dùng) |
|---|---|
| `WHERE YEAR(NGAYMUON) = 2026` | `WHERE NGAYMUON >= '2026-01-01' AND NGAYMUON < '2027-01-01'` |
| `WHERE DATEDIFF(DAY, NGAYMUON, NGAYTRA) > 14` | `WHERE NGAYTRA > DATEADD(DAY, 14, NGAYMUON)` |
| `WHERE HOTEN LIKE N'%An'` | `WHERE HOTEN LIKE N'An%'` (chỉ prefix mới dùng được Index Seek) |
| `WHERE SOLUONG + 1 > 10` | `WHERE SOLUONG > 9` |

---

## 4. TRANSACTION, ERROR HANDLING & LOCKING

```sql
-- Mẫu chuẩn Transaction + TRY/CATCH
BEGIN TRY
    BEGIN TRAN;

    -- Đọc kèm UPDLOCK để tránh race condition (check-then-act)
    DECLARE @sl INT;
    SELECT @sl = SOLUONG
    FROM dbo.SACH WITH (UPDLOCK)
    WHERE MASACH = @masach;

    IF @sl IS NULL OR @sl <= 0
    BEGIN
        ROLLBACK TRAN;
        THROW 50010, N'Sách đã hết, không thể mượn.', 1;
    END;

    UPDATE dbo.SACH SET SOLUONG = SOLUONG - 1 WHERE MASACH = @masach;
    INSERT INTO dbo.CTMUON (MAPM, MASACH, SLMUON) VALUES (@mapm, @masach, 1);

    COMMIT TRAN;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRAN;
    -- Xem thông tin lỗi nếu cần: ERROR_NUMBER(), ERROR_MESSAGE()
    THROW;
END CATCH;
```

---

## 5. TRIGGER & STORED PROCEDURE (T-SQL)

### 5.1. Trigger `AFTER INSERT` / `AFTER UPDATE` (Xử lý nhiều dòng)
```sql
IF OBJECT_ID(N'dbo.trg_TenTrigger', N'TR') IS NOT NULL DROP TRIGGER dbo.trg_TenTrigger;
GO
CREATE TRIGGER dbo.trg_TenTrigger
ON dbo.TenBang
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Luôn kiểm tra trên tập hợp bảng ảo inserted (không gán biến đơn!)
    IF EXISTS (
        SELECT 1
        FROM inserted i
        WHERE i.SOLUONG < 0
    )
    BEGIN
        ROLLBACK TRAN;
        THROW 50002, N'Số lượng sách không được âm.', 1;
    END;
END;
GO
```

### 5.2. Stored Procedure
```sql
IF OBJECT_ID(N'dbo.usp_TenSP', N'P') IS NOT NULL DROP PROCEDURE dbo.usp_TenSP;
GO
CREATE PROCEDURE dbo.usp_TenSP
    @param1 INT,
    @param2 NVARCHAR(50) = N'Default'
AS
BEGIN
    SET NOCOUNT ON;
    -- Thân procedure
END;
GO

-- Gọi Procedure
EXEC dbo.usp_TenSP @param1 = 10;
```

---

## 6. PHÂN QUYỀN (DCL) & VIEW

### 6.1. Login, User, Role
```sql
-- Tạo Login (mức Server)
CREATE LOGIN TV_22512345 WITH PASSWORD = N'Pass@123456', CHECK_POLICY = OFF;

-- Tạo User trong DB hiện tại
CREATE USER TV_22512345 FOR LOGIN TV_22512345;

-- Tạo Role & thêm thành viên
CREATE ROLE R_TV_22512345;
ALTER ROLE R_TV_22512345 ADD MEMBER TV_22512345;
-- Gỡ thành viên: ALTER ROLE R_TV_22512345 DROP MEMBER TV_22512345;

-- Xóa khi cần làm lại (xóa User trước, Login sau)
DROP USER TV_22512345;
DROP LOGIN TV_22512345;
```

### 6.2. `GRANT`, `DENY`, `REVOKE`, `WITH GRANT OPTION`, `CASCADE`
```sql
-- Cấp quyền mức bảng
GRANT SELECT, INSERT ON dbo.PHIEUMUON TO TV_22512345;

-- Cấp quyền mức cột
GRANT UPDATE (SOLUONG) ON dbo.SACH TO R_TV_22512345;

-- Cấm tường minh (DENY luôn thắng GRANT!)
DENY DELETE ON dbo.PHIEUMUON TO R_TV_22512345;

-- Thu hồi quyền (hoặc gỡ bỏ DENY)
REVOKE DELETE ON dbo.PHIEUMUON FROM R_TV_22512345;

-- Cấp quyền kèm quyền chuyển tiếp
GRANT SELECT ON dbo.PHIEUMUON TO TV_22512345 WITH GRANT OPTION;

-- Chỉ thu hồi quyền chuyển tiếp (giữ lại quyền SELECT)
REVOKE GRANT OPTION FOR SELECT ON dbo.PHIEUMUON FROM TV_22512345 CASCADE;

-- Thu hồi toàn bộ chuỗi cấp quyền (bắt buộc có CASCADE nếu đã cấp tiếp)
REVOKE SELECT ON dbo.PHIEUMUON FROM TV_22512345 CASCADE;

-- Cấp/Thu hồi cho PUBLIC
GRANT SELECT ON dbo.DG_CNTT TO public;
REVOKE SELECT ON dbo.DG_CNTT FROM public;

-- Đổi chủ sở hữu (Owner)
ALTER AUTHORIZATION ON OBJECT::dbo.SACH TO dbo;
```

### 6.3. Kiểm thử quyền & Tra cứu System Views
```sql
-- Giả danh User để test
EXECUTE AS USER = N'TV_22512345';
SELECT USER_NAME(); -- kiểm tra đang chạy dưới user nào
-- ... chạy lệnh test ...
REVERT; -- QUAN TRỌNG: nhớ quay lại tài khoản quản trị!

-- Xem danh sách quyền trên một bảng/view
SELECT dp.permission_name, dp.state_desc, pr.name AS grantee
FROM sys.database_permissions dp
JOIN sys.database_principals pr ON dp.grantee_principal_id = pr.principal_id
WHERE dp.major_id = OBJECT_ID(N'dbo.PHIEUMUON');
```

### 6.4. View & `WITH CHECK OPTION`
```sql
IF OBJECT_ID(N'dbo.PM_DATRA', N'V') IS NOT NULL DROP VIEW dbo.PM_DATRA;
GO
CREATE VIEW dbo.PM_DATRA AS
SELECT MAPM, MADG, NGAYMUON, NGAYTRA
FROM dbo.PHIEUMUON
WHERE NGAYTRA IS NOT NULL
WITH CHECK OPTION;
GO
```

---

## 7. BACKUP, RESTORE & `sqlcmd`

### 7.1. Backup (Full → Diff → Log)
```sql
-- 1. Chuyển sang Recovery Model FULL (bắt buộc trước khi Backup Log)
ALTER DATABASE QLTV_TH SET RECOVERY FULL;

-- 2. Full Backup
BACKUP DATABASE QLTV_TH
TO DISK = N'C:\BackupTH\QLTV_FULL.bak'
WITH INIT, CHECKSUM, STATS = 10;

-- 3. Differential Backup
BACKUP DATABASE QLTV_TH
TO DISK = N'C:\BackupTH\QLTV_DIFF.bak'
WITH DIFFERENTIAL, INIT, CHECKSUM, STATS = 10;

-- 4. Transaction Log Backup
BACKUP LOG QLTV_TH
TO DISK = N'C:\BackupTH\QLTV_LOG.trn'
WITH INIT, CHECKSUM;
```

### 7.2. Kiểm tra file Backup & Restore sang DB mới
```sql
-- Kiểm tra metadata, tính toàn vẹn, và tên logical file
RESTORE HEADERONLY   FROM DISK = N'C:\BackupTH\QLTV_FULL.bak';
RESTORE VERIFYONLY   FROM DISK = N'C:\BackupTH\QLTV_FULL.bak' WITH CHECKSUM;
RESTORE FILELISTONLY FROM DISK = N'C:\BackupTH\QLTV_FULL.bak';

-- Restore chuỗi Full -> Diff -> Log sang DB mới
RESTORE DATABASE QLTV_TH_RS
FROM DISK = N'C:\BackupTH\QLTV_FULL.bak'
WITH NORECOVERY,
     MOVE N'QLTV_TH'     TO N'C:\BackupTH\QLTV_TH_RS.mdf',
     MOVE N'QLTV_TH_log' TO N'C:\BackupTH\QLTV_TH_RS_log.ldf',
     REPLACE;

RESTORE DATABASE QLTV_TH_RS
FROM DISK = N'C:\BackupTH\QLTV_DIFF.bak'
WITH NORECOVERY;

RESTORE LOG QLTV_TH_RS
FROM DISK = N'C:\BackupTH\QLTV_LOG.trn'
WITH RECOVERY;
```

### 7.3. Lệnh `sqlcmd` (CMD — Run as administrator)
```bat
:: Kiểm tra kết nối Windows Auth (-S server, -E Windows Auth)
sqlcmd -S . -E

:: Chạy 1 câu lệnh (-Q) và báo lỗi qua ERRORLEVEL (-b)
sqlcmd -S . -E -b -Q "RESTORE VERIFYONLY FROM DISK = N'C:\BackupTH\QLTV_FULL.bak' WITH CHECKSUM"
echo %ERRORLEVEL%

:: Chạy 1 file .sql hỗ trợ UTF-8 tiếng Việt (-f 65001)
sqlcmd -S . -E -d master -i "C:\BaiTH\script.sql" -f 65001 -b
echo %ERRORLEVEL%
```

---

## 8. BẢNG MÃ LỖI SQL SERVER HAY GẶP KHI THI

| Mã lỗi | Ý nghĩa | Ngữ cảnh hay gặp |
|---:|---|---|
| **229** | `The SELECT/DELETE/UPDATE permission was denied...` | User chưa được cấp quyền hoặc bị `DENY` |
| **547** | Vi phạm ràng buộc `FOREIGN KEY` hoặc `CHECK` | Chèn `MAPM = -1` vào `CTMUON`, hoặc cập nhật sai `CHECK` |
| **550** | Vi phạm `WITH CHECK OPTION` của View | `INSERT`/`UPDATE` qua View làm dòng không thỏa điều kiện `WHERE` |
| **1205** | `Transaction was deadlocked... deadlock victim` | Hai session khóa chéo tài nguyên (Deadlock) |
| **3201** | `Cannot open backup device ... Access is denied` | Thư mục backup chưa tồn tại hoặc SQL Server Service không có quyền ghi |
| **4611** | Không thể `REVOKE` khi đã cấp tiếp `WITH GRANT OPTION` | Quên từ khóa `CASCADE` khi `REVOKE` |
| **50000+** | Lỗi do người dùng tự định nghĩa (`THROW 50001, ...`) | Trigger hoặc Stored Procedure chủ động chặn nghiệp vụ |
