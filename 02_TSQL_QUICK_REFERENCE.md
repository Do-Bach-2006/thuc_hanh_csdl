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

## 2. CÚ PHÁP CƠ BẢN (CRUD, JOIN, GROUP BY) & HÀM T-SQL

### 2.0. SELECT, JOIN, GROUP BY, INSERT, UPDATE, DELETE (Tra nhanh)
```sql
-- 1. SELECT chuẩn (đúng thứ tự mệnh đề!)
SELECT TOP (10) [WITH TIES] DISTINCT col1, COUNT(col2) AS SL
FROM dbo.BangA a
INNER JOIN dbo.BangB b ON a.id = b.a_id   -- Chỉ lấy dòng khớp ở CẢ 2 bảng
-- LEFT  JOIN dbo.BangB b ON a.id = b.a_id -- Giữ TẤT CẢ bảng trái (không khớp -> NULL)
-- RIGHT JOIN / FULL OUTER JOIN / CROSS JOIN
WHERE a.col3 >= '2026-01-01'              -- Lọc TRƯỚC khi gom nhóm
  AND a.col4 IS NOT NULL                  -- Kiểm tra NULL dùng IS [NOT] NULL (KHÔNG dùng = NULL)
  AND a.col5 LIKE N'Nguyễn%'              -- % = nhiều ký tự, _ = 1 ký tự
  AND a.col6 IN (N'CNTT', N'KT')
GROUP BY col1                             -- Mọi cột SELECT không nằm trong hàm tổng hợp phải ở đây
HAVING COUNT(col2) > 5                    -- Lọc SAU khi gom nhóm
ORDER BY SL DESC, col1 ASC;               -- Sắp xếp (luôn cuối cùng)

-- 2. INSERT (thêm 1 dòng, nhiều dòng, hoặc từ câu SELECT)
INSERT INTO dbo.PHIEUMUON (MAPM, MADG, NGAYMUON, NGAYTRA)
VALUES (999001, 1, '2026-06-01', NULL);

INSERT INTO dbo.CTMUON (MAPM, MASACH, SLMUON)
VALUES (999001, 1, 2),
       (999001, 2, 1);                    -- Chèn nhiều dòng cùng lúc

INSERT INTO dbo.BangDich (col1, col2)
SELECT col1, col2 FROM dbo.BangNguon WHERE ...;

-- 3. UPDATE (sửa dữ liệu — LUÔN nhớ WHERE!)
UPDATE dbo.SACH
SET SOLUONG = SOLUONG - 1,
    TENSACH = N'Tên mới'
WHERE MASACH = 10;

-- UPDATE kết hợp JOIN (cú pháp đặc trưng của SQL Server)
UPDATE a
SET a.col1 = b.col2
FROM dbo.BangA a
JOIN dbo.BangB b ON a.id = b.a_id
WHERE ...;

-- 4. DELETE (xóa dòng — LUÔN nhớ WHERE!)
DELETE FROM dbo.CTMUON WHERE MAPM = 999001;
-- Xóa toàn bộ bảng nhanh (không dùng WHERE, reset IDENTITY): TRUNCATE TABLE dbo.TenBang;

-- 5. Lưu kết quả vào bảng tạm (chỉ sống trong phiên hiện tại, không lưu vào DB chính)
IF OBJECT_ID('tempdb..#Tam') IS NOT NULL DROP TABLE #Tam;
SELECT * INTO #Tam FROM dbo.PHIEUMUON WHERE NGAYTRA IS NULL; -- INTO đứng TRƯỚC FROM!

-- 6. Phép toán tập hợp (cùng số cột & kiểu dữ liệu)
-- UNION (gộp + loại trùng) | UNION ALL (gộp giữ trùng) | INTERSECT (giao) | EXCEPT (hiệu A - B)
```

### 2.1. Các kiểu dữ liệu thường dùng trong MS SQL Server
| Nhóm | Kiểu dữ liệu | Ý nghĩa & Lưu ý khi đi thi |
|---|---|---|
| **Số nguyên** | `INT` | Số nguyên 4 byte (~±2.1 tỷ) — dùng nhiều nhất cho ID, số lượng |
| | `BIGINT` | Số nguyên lớn 8 byte — dùng cho MSSV 10+ chữ số (`@mssv BIGINT`) |
| | `TINYINT` / `SMALLINT` | Số nguyên nhỏ (`TINYINT`: 0–255; `SMALLINT`: ±32.767) |
| **Số thực & Tiền** | `DECIMAL(p, s)` / `NUMERIC(p, s)` | Số thập phân chính xác (`DECIMAL(10, 2)`: tối đa 10 chữ số, 2 số lẻ) — dùng cho điểm, tiền, % |
| | `FLOAT` | Số thực dấu phẩy động (xấp xỉ) |
| **Logic (Boolean)** | `BIT` | Chỉ nhận `0` (False), `1` (True), hoặc `NULL` (SQL Server không có kiểu `BOOLEAN`) |
| **Chuỗi ký tự** | `VARCHAR(n)` / `CHAR(n)` | Chuỗi ASCII (không dấu): `VARCHAR` độ dài động, `CHAR` độ dài cố định |
| | `NVARCHAR(n)` / `NCHAR(n)` | **Chuỗi Unicode (tiếng Việt có dấu)** — luôn thêm tiền tố **`N'...'`** khi gán giá trị! (`NVARCHAR(MAX)` cho văn bản dài) |
| **Ngày & Giờ** | `DATE` | Chỉ ngày (`'YYYY-MM-DD'`, vd `'2026-06-30'`) |
| | `TIME` | Chỉ giờ (`'HH:MM:SS'`) |
| | `DATETIME` / `DATETIME2` | Ngày + giờ (`DATETIME2` chính xác tới nano giây, dùng kèm `SYSDATETIME()` để đo hiệu năng) |

### 2.2. Các hàm T-SQL thường dùng
| Nhóm | Hàm & Cú pháp | Ví dụ / Ghi chú |
|---|---|---|
| **Tổng hợp (Aggregate)** | `COUNT(*)` / `COUNT(col)` / `COUNT(DISTINCT col)` | `COUNT(*)` đếm mọi dòng; `COUNT(col)` **bỏ qua `NULL`** |
| | `SUM(col)` / `AVG(col)` / `MIN(col)` / `MAX(col)` | Đều tự bỏ qua `NULL`; lưu ý `INT/INT` bị cắt lẻ → nhân `100.0` |
| **Chuỗi** | `CONCAT(a, b, ...)` | Nối chuỗi, tự đổi `NULL` thành rỗng (an toàn hơn dấu `+`) |
| | `LEFT(s, n)` / `RIGHT(s, n)` | Cắt `n` ký tự bên trái / phải |
| | `SUBSTRING(s, start, len)` | Cắt chuỗi (vị trí `start` bắt đầu từ `1`) |
| | `LEN(s)` / `LTRIM(s)` / `RTRIM(s)` | Độ dài chuỗi / bỏ khoảng trắng trái-phải |
| | `LOWER(s)` / `UPPER(s)` | Đổi chữ thường / chữ hoa |
| | `REPLACE(s, old, new)` / `CHARINDEX(sub, s)` | Thay thế chuỗi / tìm vị trí chuỗi con (0 nếu không thấy) |
| **Ngày giờ** | `GETDATE()` / `SYSDATETIME()` | Ngày giờ hiện tại (`SYSDATETIME()` chính xác hơn để đo ms) |
| | `DATEADD(unit, n, date)` | `DATEADD(DAY, 14, NGAYMUON)` (`DAY`, `MONTH`, `YEAR`, `HOUR`) |
| | `DATEDIFF(unit, start, end)` | `DATEDIFF(MILLISECOND, @t0, SYSDATETIME())` |
| | `YEAR(d)` / `MONTH(d)` / `DAY(d)` | Lấy năm/tháng/ngày (tránh bọc cột trong `WHERE` để giữ SARGable) |
| **Toán học** | `ABS(x)` / `ROUND(x, n)` / `CEILING(x)` / `FLOOR(x)` | Trị tuyệt đối / làm tròn `n` số lẻ / làm tròn lên / làm tròn xuống |
| **Chuyển đổi** | `CAST(expr AS type)` / `TRY_CAST(...)` | `CAST(n AS NVARCHAR(10))`; `TRY_CAST` trả `NULL` nếu lỗi |
| | `CONVERT(type, expr, style)` / `TRY_CONVERT(...)` | `CONVERT(DATE, '31/12/2026', 103)` (style `103` = `dd/mm/yyyy`) |
| **NULL & Điều kiện** | `ISNULL(a, b)` / `COALESCE(a, b, c)` | Trả về giá trị đầu tiên khác `NULL` |
| | `CASE WHEN cond THEN x ELSE y END` / `IIF(cond, x, y)` | Rẽ nhánh điều kiện (dùng được trong `SELECT`, `UPDATE`, `ORDER BY`) |
| | `CHOOSE(idx, v1, v2, ...)` | Chọn giá trị theo chỉ số 1-based |
| **Hệ thống & Kiểm tra** | `CHECKSUM_AGG(CHECKSUM(c1, c2))` | Tạo mã kiểm tra toàn vẹn dữ liệu toàn bảng |
| | `DB_NAME()` / `USER_NAME()` / `OBJECT_ID(N'...')` | Tên DB hiện tại / User hiện tại / ID đối tượng |
| | `OBJECT_NAME(id)` / `COL_NAME(obj_id, col_id)` | Dịch ID sang tên bảng/view và tên cột |
| | `@@TRANCOUNT` / `@@ROWCOUNT` / `ERROR_NUMBER()` / `ERROR_MESSAGE()` | Số transaction đang mở / số dòng vừa tác động / mã & nội dung lỗi trong `CATCH` |

### 2.3. Truy vấn nâng cao (JOIN, NOT EXISTS, CTE, Window Functions)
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

### 5.1. Nguyên lý Trigger & Bảng ảo (`deleted` vs `inserted`)
- **Không gọi thủ công:** Chỉ `CREATE TRIGGER` một lần; từ đó SQL Server **tự động chạy** mỗi khi có `INSERT` / `UPDATE` / `DELETE` trên bảng được gắn.
- **Chạy theo câu lệnh (Multi-row):** 1 lệnh tác động 100 dòng → Trigger chạy **1 lần duy nhất**, cả 100 dòng nằm trong bảng ảo → **tuyệt đối không** dùng `SELECT @x = Col FROM inserted;`, luôn dùng `EXISTS` / `JOIN` / `GROUP BY`.
- **Bảng TRƯỚC vs bảng SAU:**

| Sự kiện | `deleted` (TRƯỚC / CŨ) | `inserted` (SAU / MỚI) |
|---|---|---|
| **`INSERT`** | *(rỗng)* | Các dòng **vừa thêm mới** |
| **`DELETE`** | Các dòng **vừa bị xóa** | *(rỗng)* |
| **`UPDATE`** | Giá trị **trước khi sửa** | Giá trị **sau khi sửa** |

### 5.2. Cú pháp tổng quát & Các Options của Trigger
```sql
IF OBJECT_ID(N'dbo.trg_TenTrigger', N'TR') IS NOT NULL
    DROP TRIGGER dbo.trg_TenTrigger;
GO  -- BẮT BUỘC tách batch bằng GO trước CREATE TRIGGER

CREATE TRIGGER dbo.trg_TenTrigger
ON dbo.TenBang
-- Chọn thời điểm:
--   AFTER (tương đương FOR): chạy SAU khi tạm ghi vào bảng thật (hay dùng nhất!)
--   INSTEAD OF: chạy THAY THẾ lệnh gốc (thường dùng trên View)
AFTER INSERT, UPDATE          -- Có thể chọn 1 hoặc nhiều: INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;           -- Tránh trả thêm thông báo "(n rows affected)"

    -- Option 1: Thoát sớm nếu không có dòng nào bị ảnh hưởng
    IF NOT EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS (SELECT 1 FROM deleted)
        RETURN;

    -- Option 2: Chỉ kiểm tra khi cột cụ thể được nhắc tới trong lệnh UPDATE
    -- IF NOT UPDATE(SOLUONG) RETURN;

    -- ... Logic kiểm tra vi phạm ...
    IF EXISTS ( /* điều kiện vi phạm */ SELECT 1 FROM inserted WHERE 1 = 0 )
    BEGIN
        ROLLBACK TRAN;        -- Hoàn tác sạch toàn bộ lệnh DML vừa chạy
        THROW 50001, N'Thông báo lỗi tiếng Việt.', 1;
        -- THROW <error_number: 50000..2147483647>, <message>, <state: 1..255>
    END;
END;
GO
```

### 5.3. Ba mẫu Trigger hay gặp nhất khi thi (Multi-row safe)

```sql
-- MẪU A: Kiểm tra trực tiếp trên inserted (vd: chặn SOLUONG âm)
IF EXISTS (SELECT 1 FROM inserted WHERE SOLUONG < 0)
BEGIN
    ROLLBACK TRAN;
    THROW 50002, N'Số lượng sách không được âm.', 1;
END;

-- MẪU B: Kiểm tra tổng hợp liên bảng (vd: mỗi độc giả không giữ quá 5 cuốn chưa trả)
-- Lưu ý: Với AFTER INSERT, dòng mới ĐÃ NẰM TRONG bảng thật CTMUON rồi!
IF EXISTS (
    SELECT pm.MADG
    FROM dbo.CTMUON ct
    JOIN dbo.PHIEUMUON pm ON ct.MAPM = pm.MAPM
    WHERE pm.NGAYTRA IS NULL
      AND pm.MADG IN (
          SELECT DISTINCT pm2.MADG
          FROM inserted i
          JOIN dbo.PHIEUMUON pm2 ON i.MAPM = pm2.MAPM
          WHERE pm2.NGAYTRA IS NULL
      )
    GROUP BY pm.MADG
    HAVING SUM(ct.SLMUON) > 5
)
BEGIN
    ROLLBACK TRAN;
    THROW 50001, N'Độc giả vượt quá 5 cuốn chưa trả.', 1;
END;

-- MẪU C: So sánh TRƯỚC (deleted) vs SAU (inserted) khi UPDATE
-- (vd: cấm giảm lương / cấm sửa ngày trả đã có)
IF EXISTS (
    SELECT 1
    FROM inserted i
    JOIN deleted  d ON i.MASACH = d.MASACH
    WHERE i.SOLUONG < d.SOLUONG - 10
)
BEGIN
    ROLLBACK TRAN;
    THROW 50003, N'Không được giảm quá 10 cuốn trong một lần.', 1;
END;
```

### 5.4. Quản lý Trigger (Tắt / Bật / Xem / Xóa)
```sql
-- Tạm tắt / bật lại trigger (rất hữu ích khi cần nạp dữ liệu test)
DISABLE TRIGGER dbo.trg_TenTrigger ON dbo.TenBang;
ENABLE  TRIGGER dbo.trg_TenTrigger ON dbo.TenBang;

-- Tắt / bật TẤT CẢ trigger trên 1 bảng
DISABLE TRIGGER ALL ON dbo.TenBang;
ENABLE  TRIGGER ALL ON dbo.TenBang;

-- Xem danh sách trigger hiện có trong DB
SELECT name, OBJECT_NAME(parent_id) AS table_name, is_disabled
FROM sys.triggers;

-- Xóa hẳn trigger (LƯU Ý: KHÔNG ghi "ON dbo.TenBang" như DISABLE/ENABLE!)
DROP TRIGGER dbo.trg_TenTrigger;

-- Xóa nhiều trigger cùng lúc
DROP TRIGGER dbo.trg_1, dbo.trg_2;

-- Xóa an toàn (tương thích SQL Server 2012+, không báo lỗi nếu trigger chưa tồn tại)
IF OBJECT_ID(N'dbo.trg_TenTrigger', N'TR') IS NOT NULL
    DROP TRIGGER dbo.trg_TenTrigger;
GO
```

### 5.5. Stored Procedure (Thủ tục lưu trữ)
- **Khác biệt với Trigger:** Trigger **tự động chạy** khi có `INSERT/UPDATE/DELETE`; còn **Stored Procedure (SP)** giống như một **hàm (function)** lưu sẵn trong DB, khi nào cần thì **gọi thủ công bằng `EXEC`**.
- **Quy tắc batch:** Giống Trigger và View, bắt buộc có `GO` trước `CREATE PROCEDURE` / `ALTER PROCEDURE`.

#### Cú pháp tạo & các Options của Stored Procedure
```sql
-- Xóa an toàn (SQL Server 2012+)
IF OBJECT_ID(N'dbo.usp_MuonSach', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_MuonSach;
GO

CREATE PROCEDURE dbo.usp_MuonSach
    @mapm    INT,                         -- Tham số đầu vào bắt buộc
    @masach  INT,
    @slmuon  INT = 1,                     -- Tham số có giá trị mặc định (không truyền sẽ lấy 1)
    @conlai  INT OUTPUT                   -- Tham số đầu ra (tùy chọn)
AS
BEGIN
    SET NOCOUNT ON;

    -- Có thể kết hợp Transaction + TRY/CATCH bên trong SP
    BEGIN TRY
        BEGIN TRAN;

        DECLARE @sl INT;
        SELECT @sl = SOLUONG FROM dbo.SACH WITH (UPDLOCK) WHERE MASACH = @masach;

        IF @sl IS NULL OR @sl < @slmuon
        BEGIN
            ROLLBACK TRAN;
            THROW 50010, N'Không đủ sách trong kho.', 1;
        END;

        UPDATE dbo.SACH SET SOLUONG = SOLUONG - @slmuon WHERE MASACH = @masach;
        INSERT INTO dbo.CTMUON (MAPM, MASACH, SLMUON) VALUES (@mapm, @masach, @slmuon);

        SET @conlai = @sl - @slmuon;      -- Gán giá trị cho tham số OUTPUT
        COMMIT TRAN;
        RETURN 0;                         -- Mã trạng thái nguyên (0 = thành công)
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH;
END;
GO
```

#### Cách gọi (`EXEC` / `EXECUTE`) & Quản lý Stored Procedure
```sql
-- 1. Gọi SP đơn giản (truyền theo tên tham số — khuyên dùng, không sợ nhầm thứ tự)
EXEC dbo.usp_SinhDG @mssv = 22512345;

-- 2. Gọi SP có tham số OUTPUT (NHỚ ghi từ khóa OUTPUT lúc gọi!)
DECLARE @ton INT;
EXEC dbo.usp_MuonSach @mapm = 999001, @masach = 10, @slmuon = 1, @conlai = @ton OUTPUT;
SELECT @ton AS SoLuongConLai;

-- 3. Xem danh sách SP trong DB
SELECT name, create_date, modify_date FROM sys.procedures;

-- 4. Xem lại code định nghĩa của 1 SP
EXEC sp_helptext N'dbo.usp_MuonSach';

-- 5. Sửa SP đã có (thay CREATE bằng ALTER, hoặc DROP rồi CREATE lại)
-- ALTER PROCEDURE dbo.usp_MuonSach ...

-- 6. Xóa hẳn SP
DROP PROCEDURE dbo.usp_MuonSach;
-- Hoặc xóa an toàn (SQL Server 2012+):
IF OBJECT_ID(N'dbo.usp_MuonSach', N'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_MuonSach;
GO
```

---

## 6. PHÂN QUYỀN (DCL) & VIEW

### 6.1. Login, User, Role (Mô hình 3 tầng)
- **`LOGIN` (cấp Server — `sys.server_principals`):** Thẻ vào cổng SQL Server (xác thực mật khẩu). Chưa vào được Database nào.
- **`USER` (cấp Database — `sys.database_principals`):** Ánh xạ một `LOGIN` vào **Database đang đứng hiện tại** (nhớ `USE TenDB;` trước khi chạy `CREATE USER` để tránh tạo nhầm vào `master`!).
- **`ROLE` (cấp Database — `sys.database_principals`):** Nhóm quyền để gom nhiều User quản lý cùng lúc.
- **Lưu ý đặt tên (Namespace):**
  - `LOGIN` và `USER` **ĐƯỢC trùng tên** vì nằm ở 2 tầng khác nhau (`server_principals` vs `database_principals`).
  - `USER` và `ROLE` **KHÔNG ĐƯỢC trùng tên** vì sống chung 1 bảng `sys.database_principals` (nên Role thường đặt thêm tiền tố `R_`, vd `R_TV_22512345`).

```sql
-- 1. Tạo Login (mức Server)
USE master;
GO
CREATE LOGIN TV_22512345 WITH PASSWORD = N'Pass@123456', CHECK_POLICY = OFF;
GO

-- 2. Chuyển đúng DB cần làm việc rồi tạo User & Role
USE OnThi_QLTV;   -- Kiểm tra đang đứng DB nào: SELECT DB_NAME();
GO
CREATE USER TV_22512345 FOR LOGIN TV_22512345;

-- 3. Tạo Role & thêm thành viên
CREATE ROLE R_TV_22512345;
ALTER ROLE R_TV_22512345 ADD MEMBER TV_22512345;
-- Gỡ thành viên: ALTER ROLE R_TV_22512345 DROP MEMBER TV_22512345;

-- 4. Xóa khi cần làm lại (ngược thứ tự: xóa User/Role trước, Login sau)
DROP USER TV_22512345;
DROP ROLE R_TV_22512345;
DROP LOGIN TV_22512345;
```

### 6.2. `GRANT`, `DENY`, `REVOKE`, `WITH GRANT OPTION`, `CASCADE`
- **Ai được quyền `GRANT` cho người khác?**
  - User được `GRANT` bình thường: **KHÔNG** cấp tiếp được cho ai (chỉ tự dùng).
  - User được cấp kèm **`WITH GRANT OPTION`**: **ĐƯỢC** cấp tiếp quyền đó cho người khác (tạo chuỗi `dbo → U1 → U2`).
  - **Mặc định được cấp quyền:** `dbo`, thành viên `db_owner` / `db_securityadmin` / `sysadmin`, và **Chủ sở hữu (Owner)** của chính bảng/view đó.
- **`DENY` vs `REVOKE`:** `DENY` là **cấm tường minh** (`DENY` từ Role **luôn thắng** `GRANT` trực tiếp); `REVOKE` chỉ **gỡ bỏ** dòng `GRANT` hoặc `DENY` đã cấp trước đó.
- **`CASCADE`:** Nếu `U1` đã dùng `WITH GRANT OPTION` cấp tiếp cho `U2`, khi `REVOKE` của `U1` **bắt buộc thêm `CASCADE`** (không có sẽ báo lỗi `4611`, giống hành vi `RESTRICT` trong chuẩn SQL).
- **`PUBLIC`:** Role mặc định mà **mọi User** trong DB đều thuộc về — cấp cho `PUBLIC` là ai cũng có quyền đó.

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

### 6.3. Kiểm thử quyền & Tra cứu quyền User đang có (System Views)
```sql
-- 1. Giả danh User để test
EXECUTE AS USER = N'TV_22512345';
SELECT USER_NAME();   -- Kiểm tra đang chạy dưới user nào (dbo = Admin)
-- ... chạy lệnh test ...
REVERT;               -- QUAN TRỌNG: nhớ quay lại tài khoản quản trị!

-- 2. Xem đầy đủ quyền User/Role đang có (dịch ID sang tên dễ đọc)
SELECT pr.name                            AS NguoiNhanQuyen,  -- Tên User / Role
       pr.type_desc                       AS Loai,            -- SQL_USER / DATABASE_ROLE
       dp.state_desc                      AS TrangThai,       -- GRANT / GRANT_WITH_GRANT_OPTION / DENY
       dp.permission_name                 AS Quyen,           -- SELECT / INSERT / UPDATE / DELETE
       OBJECT_NAME(dp.major_id)           AS Bang_Hoac_View,  -- Dịch major_id -> tên bảng/view
       COL_NAME(dp.major_id, dp.minor_id) AS Cot              -- NULL = cả bảng; có tên = quyền mức cột
FROM sys.database_permissions dp
JOIN sys.database_principals pr ON dp.grantee_principal_id = pr.principal_id
WHERE pr.name IN (N'TV_TEST', N'TV2_TEST', N'R_TV_TEST');
-- Hoặc lọc theo 1 bảng/view cụ thể:
-- WHERE dp.major_id = OBJECT_ID(N'dbo.PHIEUMUON');

-- 3. Xem User nào đang thuộc Role nào
SELECT r.name AS RoleName, m.name AS MemberName
FROM sys.database_role_members drm
JOIN sys.database_principals r ON drm.role_principal_id = r.principal_id
JOIN sys.database_principals m ON drm.member_principal_id = m.principal_id;
```

### 6.4. View & `WITH CHECK OPTION`
- **Phân quyền qua View (Row/Column-level Security):** Chỉ `GRANT` trên View, không cấp quyền trực tiếp trên bảng gốc (hoạt động nhờ *Ownership Chaining* khi View và bảng cùng owner `dbo`).
- **`WITH CHECK OPTION`:** Hàng rào bắt buộc mọi lệnh **`INSERT` / `UPDATE` đi qua View** phải tạo ra dòng **thỏa điều kiện `WHERE` của View**. Nếu vi phạm (vd: `INSERT` dòng có `NGAYTRA = NULL` vào `PM_DATRA`) → SQL Server chặn ngay và báo **mã lỗi `550`**.
  - *Lưu ý:* `WITH CHECK OPTION` không áp dụng cho `DELETE`; xóa dòng không thỏa `WHERE` của View chỉ trả về **`0 rows affected`** (không báo lỗi).
- **Điều kiện để View cập nhật/xóa được (Updatable View):** Chỉ lấy từ **1 bảng gốc**, không chứa `DISTINCT`, `GROUP BY`, `HAVING`, `JOIN` (tác động nhiều bảng), hàm tổng hợp (`SUM`, `COUNT`...), `UNION`, hay cột tính toán.

```sql
-- Tạo View (BẮT BUỘC có GO trước CREATE VIEW!)
IF OBJECT_ID(N'dbo.PM_DATRA', N'V') IS NOT NULL DROP VIEW dbo.PM_DATRA;
GO
CREATE VIEW dbo.PM_DATRA AS
SELECT MAPM, MADG, NGAYMUON, NGAYTRA
FROM dbo.PHIEUMUON
WHERE NGAYTRA IS NOT NULL
WITH CHECK OPTION;
GO

-- Xem danh sách View trong DB & Xóa View
SELECT name FROM sys.views;
DROP VIEW dbo.PM_DATRA;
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
