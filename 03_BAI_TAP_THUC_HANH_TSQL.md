# BÀI TẬP THỰC HÀNH TỔNG HỢP: ÔN THI CSDL (MS SQL SERVER)

**CSDL:** `OnThi_QLTV` · **Công cụ:** SQL Server 2012+ / SSMS / `sqlcmd` · **Thời gian:** ~3–4 tiếng (theo lộ trình `01_LO_TRINH_ON_TAP_CSDL.md`)

**Quy tắc làm bài:**
- Làm tuần tự từng phần từ Phần 0 → Phần 7.
- Không tạo Index nào trước khi hoàn thành bước đo ở **Phần 2.1**.
- Dùng `02_TSQL_QUICK_REFERENCE.md` để tra cú pháp khi cần, nhưng **tự gõ tay** thay vì copy-paste mù quáng để nhớ cú pháp.
- Ghi kết quả thật (Logical reads, thời gian ms, mã lỗi, `%ERRORLEVEL%`) vào comment ngay dưới mỗi câu.

---

## PHẦN 0. KHỞI TẠO CSDL & SINH DỮ LIỆU MẪU (Bắt buộc — chạy ~5–10 giây)

Script dưới đây tạo CSDL `OnThi_QLTV` gồm 4 bảng (`DOCGIA`, `SACH`, `PHIEUMUON`, `CTMUON`) với **200.000 phiếu mượn** — đủ lớn để thấy rõ sự khác biệt của Index nhưng chạy rất nhanh để bạn ôn tập trong 3–4 tiếng.

```sql
USE master;
GO
IF DB_ID(N'OnThi_QLTV') IS NULL CREATE DATABASE OnThi_QLTV;
GO
USE OnThi_QLTV;
GO

IF OBJECT_ID(N'dbo.CTMUON', N'U') IS NOT NULL DROP TABLE dbo.CTMUON;
IF OBJECT_ID(N'dbo.PHIEUMUON', N'U') IS NOT NULL DROP TABLE dbo.PHIEUMUON;
IF OBJECT_ID(N'dbo.SACH', N'U') IS NOT NULL DROP TABLE dbo.SACH;
IF OBJECT_ID(N'dbo.DOCGIA', N'U') IS NOT NULL DROP TABLE dbo.DOCGIA;
IF OBJECT_ID(N'dbo.Numbers', N'U') IS NOT NULL DROP TABLE dbo.Numbers;
GO

CREATE TABLE dbo.DOCGIA (
    MADG    INT           NOT NULL CONSTRAINT PK_DOCGIA PRIMARY KEY,
    HOTEN   NVARCHAR(100) NOT NULL,
    KHOA    NVARCHAR(20)  NOT NULL,
    NGAYDK  DATE          NOT NULL
);

CREATE TABLE dbo.SACH (
    MASACH   INT           NOT NULL CONSTRAINT PK_SACH PRIMARY KEY,
    TENSACH  NVARCHAR(200) NOT NULL,
    THELOAI  NVARCHAR(50)  NOT NULL,
    SOLUONG  INT           NOT NULL CONSTRAINT DF_SACH_SL DEFAULT 0
);

CREATE TABLE dbo.PHIEUMUON (
    MAPM     INT  NOT NULL CONSTRAINT PK_PHIEUMUON PRIMARY KEY,
    MADG     INT  NOT NULL CONSTRAINT FK_PM_DG REFERENCES dbo.DOCGIA(MADG),
    NGAYMUON DATE NOT NULL,
    NGAYTRA  DATE NULL
);

CREATE TABLE dbo.CTMUON (
    MAPM     INT NOT NULL CONSTRAINT FK_CT_PM REFERENCES dbo.PHIEUMUON(MAPM),
    MASACH   INT NOT NULL CONSTRAINT FK_CT_SACH REFERENCES dbo.SACH(MASACH),
    SLMUON   INT NOT NULL CONSTRAINT CK_CT_SL CHECK (SLMUON > 0),
    CONSTRAINT PK_CTMUON PRIMARY KEY (MAPM, MASACH)
);

-- Bảng số 1..200.000
CREATE TABLE dbo.Numbers (n INT NOT NULL CONSTRAINT PK_Numbers PRIMARY KEY);
INSERT INTO dbo.Numbers (n)
SELECT TOP (200000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL))
FROM sys.all_objects a CROSS JOIN sys.all_objects b;

-- 1.000 độc giả
INSERT INTO dbo.DOCGIA (MADG, HOTEN, KHOA, NGAYDK)
SELECT n,
       N'Độc giả ' + CAST(n AS NVARCHAR(10)),
       CHOOSE((n % 4) + 1, N'CNTT', N'KT', N'NN', N'Y'),
       DATEADD(DAY, n % 365, '2025-01-01')
FROM dbo.Numbers WHERE n <= 1000;

-- 500 đầu sách
INSERT INTO dbo.SACH (MASACH, TENSACH, THELOAI, SOLUONG)
SELECT n,
       N'Sách ' + CAST(n AS NVARCHAR(10)),
       CHOOSE((n % 4) + 1, N'Toán', N'Văn', N'Tin', N'Anh'),
       5 + (n % 10)
FROM dbo.Numbers WHERE n <= 500;

-- 200.000 phiếu mượn (độc giả 999 và 1000 cố ý không có phiếu nào để test NOT EXISTS)
INSERT INTO dbo.PHIEUMUON (MAPM, MADG, NGAYMUON, NGAYTRA)
SELECT n,
       (n % 998) + 1,
       DATEADD(DAY, (n * 7) % 365, '2026-01-01'),
       CASE WHEN n % 4 = 0 THEN NULL ELSE DATEADD(DAY, 1 + (n % 30), DATEADD(DAY, (n * 7) % 365, '2026-01-01')) END
FROM dbo.Numbers;

-- Chi tiết mượn (1–2 sách/phiếu)
INSERT INTO dbo.CTMUON (MAPM, MASACH, SLMUON)
SELECT h.n, ((h.n + 37 * k.k) % 500) + 1, 1 + ((h.n + k.k) % 2)
FROM dbo.Numbers h
CROSS JOIN (VALUES (1), (2)) AS k(k)
WHERE k.k <= 1 + (h.n % 2);
GO

-- Ghi lại mã kiểm tra ban đầu
SELECT COUNT(*) AS SO_PM,
       CHECKSUM_AGG(CHECKSUM(MAPM, MADG, NGAYMUON, NGAYTRA)) AS MA_KIEM_TRA_PM
FROM dbo.PHIEUMUON;
```

---

## PHẦN 1. TRUY VẤN T-SQL CƠ BẢN → NÂNG CAO (Chặng 1 — 30 phút)

Viết truy vấn T-SQL cho các yêu cầu sau trên `OnThi_QLTV`:

1. **Lọc ngày (2 cách):** Đếm số phiếu mượn trong tháng 3 năm 2026 bằng 2 cách: (a) dùng `YEAR()` và `MONTH()`; (b) dùng `>= '2026-03-01' AND < '2026-04-01'`. So sánh kết quả (phải khớp nhau).
2. **Tránh bẫy `NULL` (`NOT EXISTS` / `LEFT JOIN`):** Tìm các độc giả **chưa từng mượn** phiếu nào (kết quả phải ra độc giả `999` và `1000`).
3. **`GROUP BY` + `HAVING`:** Thống kê từng `KHOA` có bao nhiêu độc giả và tổng số phiếu mượn của khoa đó; chỉ lấy các khoa có tổng số phiếu mượn > 40.000, sắp xếp giảm dần.
4. **CTE + Window Function (`DENSE_RANK`):** Với mỗi `THELOAI` sách, tìm **Top 3 đầu sách** có `SOLUONG` tồn kho lớn nhất. (Dùng `WITH ... AS` và `DENSE_RANK() OVER (PARTITION BY THELOAI ORDER BY SOLUONG DESC)`).
5. **Tổng hợp điều kiện (`CASE WHEN`):** Thống kê theo từng khoa: tổng số phiếu, số phiếu **đã trả**, số phiếu **chưa trả** (`NGAYTRA IS NULL`), và **tỉ lệ chưa trả (%)**.

---

## PHẦN 2. INDEX, EXECUTION PLAN & SARGABLE (Chặng 2 — 40 phút)

### 2.1. Đo trước khi có Index
Bật Actual Execution Plan (`Ctrl + M`) và chạy **cả khối** cho từng câu Q1, Q2, Q3:

```sql
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

-- Q1: Lọc theo khoảng ngày mượn
SELECT COUNT(*) AS SL
FROM dbo.PHIEUMUON
WHERE NGAYMUON >= '2026-03-01' AND NGAYMUON < '2026-04-01';

-- Q2: Lọc theo mã độc giả
SELECT COUNT(*) AS SL
FROM dbo.PHIEUMUON
WHERE MADG = 123;

-- Q3: Lọc phiếu trả trễ > 14 ngày (Non-SARGable)
SELECT COUNT(*) AS SL
FROM dbo.PHIEUMUON
WHERE NGAYTRA IS NOT NULL AND DATEDIFF(DAY, NGAYMUON, NGAYTRA) > 14;
```

> **Bài tập:** Ghi dự đoán (Scan hay Seek?) và kết quả thực tế (Plan, Logical reads, Thời gian ms) trước khi sang bước 2.2.

### 2.2. Tạo Index và đo lại
```sql
CREATE NONCLUSTERED INDEX IX_PM_NGAYMUON ON dbo.PHIEUMUON (NGAYMUON) INCLUDE (NGAYTRA);
CREATE NONCLUSTERED INDEX IX_PM_MADG     ON dbo.PHIEUMUON (MADG);
```

1. Chạy lại Q1, Q2, Q3, ghi lại Plan mới và Logical reads mới. Tính `%` giảm logical reads: `(trước - sau) / trước * 100`.
2. **Phân tích Q3:**
   - Tại sao Q3 không làm `Index Seek` được dù `IX_PM_NGAYMUON` có chứa cả `NGAYMUON` và `NGAYTRA`?
   - Viết lại điều kiện `WHERE` của Q3 theo dạng `NGAYTRA > DATEADD(DAY, 14, NGAYMUON)` và đo lại. Quan sát Plan (`Index Scan` trên `IX_PM_NGAYMUON` thay vì `Clustered Index Scan`) và so sánh Logical reads.
3. **Đo chi phí ghi (Write overhead):** Chạy đoạn chèn 20.000 dòng dưới đây **khi có 2 Index** và **sau khi tạm `DROP` 2 Index** (rồi tạo lại). Tính xem Index làm chậm thao tác `INSERT` bao nhiêu `%`:

```sql
DECLARE @t0 DATETIME2 = SYSDATETIME();
INSERT INTO dbo.PHIEUMUON (MAPM, MADG, NGAYMUON, NGAYTRA)
SELECT 900000 + n, 1, '2026-06-01', NULL FROM dbo.Numbers WHERE n <= 20000;
SELECT DATEDIFF(MILLISECOND, @t0, SYSDATETIME()) AS InsertMs;
DELETE FROM dbo.PHIEUMUON WHERE MAPM >= 900000;
```

---

## PHẦN 3. TRANSACTION, BLOCKING, DEADLOCK & `UPDLOCK` (Chặng 3 — 45 phút)

Mở **2 cửa sổ Query** trong SSMS, đặt tên là **A** và **B** (cùng chọn `USE OnThi_QLTV;`). Dùng sách thử nghiệm `MASACH = 10` (và `MASACH = 11` cho Deadlock).

1. **Không có Transaction:** Ở cửa sổ A, xem `SOLUONG` sách 10, rồi chạy:
   ```sql
   UPDATE dbo.SACH SET SOLUONG = SOLUONG - 1 WHERE MASACH = 10;
   INSERT INTO dbo.CTMUON (MAPM, MASACH, SLMUON) VALUES (-1, 10, 1); -- Cố tình lỗi FK 547
   ```
   Kiểm tra lại `SOLUONG` sách 10. Điều gì bất thường đã xảy ra? (Nhớ cộng lại 1 sau khi quan sát).

2. **Có Transaction (`TRY...CATCH`):** Bọc 2 câu trên vào `BEGIN TRY ... BEGIN TRAN ... COMMIT ... END TRY BEGIN CATCH ... ROLLBACK ... END CATCH`. Chạy lại và kiểm tra `SOLUONG` sách 10 có được khôi phục nguyên vẹn không.

3. **Tái hiện Blocking (Tranh chấp khóa):**
   - Cửa sổ A: chạy `BEGIN TRAN; UPDATE dbo.SACH SET SOLUONG = SOLUONG - 1 WHERE MASACH = 10;` (**chưa** `COMMIT`).
   - Cửa sổ B: chạy `SELECT SOLUONG FROM dbo.SACH WHERE MASACH = 10;`. Quan sát B bị treo (Executing...).
   - Chờ 5–10 giây rồi chạy `ROLLBACK TRAN;` ở cửa sổ A. Quan sát B lập tức trả kết quả.

4. **Tái hiện Deadlock (Lỗi `1205`):**
   - Bước 1 (A): `BEGIN TRAN; UPDATE dbo.SACH SET SOLUONG = SOLUONG WHERE MASACH = 10;`
   - Bước 2 (B): `BEGIN TRAN; UPDATE dbo.SACH SET SOLUONG = SOLUONG WHERE MASACH = 11;`
   - Bước 3 (A): `UPDATE dbo.SACH SET SOLUONG = SOLUONG WHERE MASACH = 11;` (A chờ B)
   - Bước 4 (B): `UPDATE dbo.SACH SET SOLUONG = SOLUONG WHERE MASACH = 10;` (B chờ A → **Deadlock!**)
   - Ghi lại **mã lỗi** nhận được. Nhớ `ROLLBACK TRAN;` ở cửa sổ còn lại!

5. **Viết Transaction mượn sách an toàn (`WITH (UPDLOCK)`):**
   Viết đoạn code mượn 1 cuốn sách `@masach = 10` cho phiếu mượn mới (tự tạo 1 `PHIEUMUON` hợp lệ trước):
   - Mở `BEGIN TRAN`.
   - Đọc `SOLUONG` với `WITH (UPDLOCK)`.
   - Nếu `SOLUONG <= 0` → `ROLLBACK TRAN` và `THROW 50010, N'Hết sách', 1;`.
   - Nếu còn → trừ `SOLUONG` đi 1, `INSERT` vào `CTMUON`, `COMMIT TRAN`.

---

## PHẦN 4. TRIGGER (MULTI-ROW) & STORED PROCEDURE (Chặng 4 — 35 phút)

1. **Trigger `AFTER UPDATE` trên `SACH` (Chặn tồn kho âm):**
   - Viết trigger `dbo.trg_SACH_KhongAm` (`AFTER UPDATE` trên `dbo.SACH`).
   - Nếu có bất kỳ dòng nào trong `inserted` có `SOLUONG < 0` → `ROLLBACK TRAN;` và `THROW 50002, N'Số lượng sách không được âm.', 1;`.
   - **Kiểm thử multi-row:** Chạy 1 câu lệnh cập nhật nhiều dòng:
     `UPDATE dbo.SACH SET SOLUONG = SOLUONG - 100 WHERE MASACH IN (1, 2, 3);`
     Đảm bảo bị chặn và cả 3 cuốn đều không bị đổi.

2. **Trigger `AFTER INSERT` trên `CTMUON` (Giới hạn mượn tối đa 5 cuốn chưa trả):**
   - Ràng buộc: Mỗi độc giả không được giữ quá **5 cuốn** (`SUM(SLMUON) > 5`) thuộc các phiếu có `NGAYTRA IS NULL`.
   - Viết trigger `dbo.trg_CTMUON_GioiHan5Cuon` (`AFTER INSERT` trên `dbo.CTMUON`) **xử lý được nhiều dòng** bằng cách `JOIN` bảng `inserted` với `PHIEUMUON` để tìm danh sách `MADG` bị ảnh hưởng, rồi tính tổng `SLMUON` chưa trả của các `MADG` đó.
   - Nếu vi phạm → `ROLLBACK TRAN;` và `THROW 50001, N'Độc giả vượt quá 5 cuốn đang mượn.', 1;`.
   - **Kiểm thử:**
     - Tạo 1 phiếu mượn mới (`NGAYTRA = NULL`) cho độc giả `999` (chưa mượn cuốn nào).
     - Chèn 2 dòng vào `CTMUON` (tổng 4 cuốn) → thành công.
     - Chèn thêm 1 dòng 2 cuốn (tổng 6 cuốn) → phải bị chặn với lỗi `50001`.
     - Cập nhật `NGAYTRA = GETDATE()` cho phiếu đó, tạo phiếu mới rồi mượn lại → thành công.

---

## PHẦN 5. PHÂN QUYỀN (DCL) & VIEW (Chặng 5 — 45 phút)

*(Thay `TEST` bằng MSSV của bạn nếu muốn luyện đúng phong cách đề thi.)*

1. **Login, User, Role & Quyền mức bảng/cột:**
   - Tạo Login `TV_TEST` (mật khẩu `Pass@123456`, `CHECK_POLICY = OFF`) và User `TV_TEST` trong `OnThi_QLTV`.
   - Cấp `SELECT`, `INSERT` trên `dbo.PHIEUMUON` cho `TV_TEST`.
   - Kiểm thử bằng `EXECUTE AS USER = N'TV_TEST';`: chạy `SELECT TOP 1` (được), thử `DELETE` (lỗi **229**). Chạy `REVERT;`.
   - Tạo Role `R_TV_TEST`, thêm `TV_TEST` vào Role.
   - Cấp trực tiếp `DELETE` trên `dbo.PHIEUMUON` cho `TV_TEST`, nhưng `DENY DELETE` trên `dbo.PHIEUMUON` cho `R_TV_TEST`.
   - Cấp quyền mức cột `UPDATE (SOLUONG)` trên `dbo.SACH` cho `R_TV_TEST`.
   - Kiểm thử bằng `EXECUTE AS USER`:
     - `DELETE` trên `PHIEUMUON` vẫn bị chặn (vì `DENY` từ Role thắng `GRANT` trực tiếp!).
     - `UPDATE dbo.SACH SET SOLUONG = SOLUONG WHERE MASACH = 1;` thành công, còn `UPDATE dbo.SACH SET TENSACH = N'X' WHERE MASACH = 1;` báo lỗi **229**.
     - Nhớ `REVERT;`.

2. **Thu hồi quyền (`REVOKE`) & Chuỗi cấp quyền (`WITH GRANT OPTION` + `CASCADE`):**
   - Gỡ `DENY DELETE` bằng `REVOKE DELETE ON dbo.PHIEUMUON FROM R_TV_TEST;`.
   - Tạo thêm Login & User `TV2_TEST`.
   - Admin cấp `GRANT SELECT ON dbo.PHIEUMUON TO TV_TEST WITH GRANT OPTION;`.
   - Dùng `EXECUTE AS USER = N'TV_TEST';` cấp `GRANT SELECT ON dbo.PHIEUMUON TO TV2_TEST;`, rồi `REVERT;`.
   - Thử chạy `REVOKE SELECT ON dbo.PHIEUMUON FROM TV_TEST;` (không có `CASCADE`) → ghi lại lỗi của SQL Server.
   - Chạy lại với `CASCADE` → kiểm tra bằng truy vấn `sys.database_permissions` xác nhận cả `TV_TEST` và `TV2_TEST` đều mất quyền.

3. **Phân quyền qua View & `WITH CHECK OPTION`:**
   - Tạo View `dbo.DG_CNTT` lọc độc giả `KHOA = N'CNTT'`. Cấp `SELECT` trên View cho `TV_TEST` (không cấp quyền trên bảng `DOCGIA`). Test bằng `EXECUTE AS USER`: đọc View được, đọc `DOCGIA` lỗi **229**.
   - Tạo View `dbo.PM_DATRA` lọc `NGAYTRA IS NOT NULL` kèm `WITH CHECK OPTION`. Cấp `DELETE` trên View cho `TV_TEST` (nhớ `REVOKE` quyền trực tiếp trên `PHIEUMUON` trước nếu còn).
   - Test `DELETE` 1 phiếu đã trả qua View (thành công), `DELETE` 1 phiếu chưa trả qua View (`0 rows affected`, không lỗi), và `DELETE` trực tiếp `dbo.PHIEUMUON` (lỗi **229**).
   - Dùng tài khoản admin thử `INSERT INTO dbo.PM_DATRA (MAPM, MADG, NGAYMUON, NGAYTRA) VALUES (999999, 1, '2026-06-01', NULL);` → ghi lại **lỗi 550**.

---

## PHẦN 6. BACKUP, RESTORE & `sqlcmd` (Chặng 6 — 35 phút)

Mở **CMD bằng quyền Run as administrator**, tạo thư mục `mkdir C:\BackupOnThi`.

1. Chuyển `OnThi_QLTV` sang `RECOVERY FULL` và chạy **Full Backup** ra `C:\BackupOnThi\OnThi_FULL.bak` (`WITH INIT, CHECKSUM, STATS = 10`).
2. Cập nhật dữ liệu: `UPDATE dbo.PHIEUMUON SET NGAYTRA = '2026-06-30' WHERE NGAYTRA IS NULL AND MAPM <= 20;`, sau đó chạy **Differential Backup** ra `C:\BackupOnThi\OnThi_DIFF.bak`.
3. Cập nhật tiếp: `UPDATE dbo.SACH SET SOLUONG = SOLUONG + 5 WHERE MASACH <= 5;`, sau đó chạy **Log Backup** ra `C:\BackupOnThi\OnThi_LOG.trn`.
   - **Ghi lại ngay:** `COUNT(*)` và `CHECKSUM_AGG(CHECKSUM(MAPM, MADG, NGAYMUON, NGAYTRA))` của `dbo.PHIEUMUON`.
4. Trên CMD, dùng `sqlcmd` kiểm tra file `FULL`:
   ```bat
   sqlcmd -S . -E -b -Q "RESTORE HEADERONLY FROM DISK = N'C:\BackupOnThi\OnThi_FULL.bak'"
   sqlcmd -S . -E -b -Q "RESTORE VERIFYONLY FROM DISK = N'C:\BackupOnThi\OnThi_FULL.bak' WITH CHECKSUM"
   echo %ERRORLEVEL%
   ```
5. Dùng `RESTORE FILELISTONLY` xem tên logical file, rồi **Restore chuỗi Full → Diff → Log** sang database mới `OnThi_QLTV_RS` (nhớ `WITH NORECOVERY` cho Full & Diff, `MOVE ... TO ...`, `REPLACE`, và `WITH RECOVERY` cho Log cuối).
6. Tính lại `COUNT(*)` và `CHECKSUM_AGG(...)` của `OnThi_QLTV_RS.dbo.PHIEUMUON` và đối chiếu với bước 3.

---

## PHẦN 7. TỰ KIỂM TRA CÂU HỎI LÝ THUYẾT NGẮN (15 phút cuối)

Tập trả lời ngắn gọn (3–4 câu/ý) các câu chắc chắn hay xuất hiện trong phần tự luận của đề:

1. **So sánh `REVOKE` và `DENY`.** Tại sao `DENY` trên Role lại thắng `GRANT` cấp trực tiếp cho User?
2. **Giải thích `CASCADE` vs `RESTRICT`** khi `REVOKE` quyền đã được cấp `WITH GRANT OPTION`. Vẽ sơ đồ `Admin → U1 → U2`.
3. **`WITH CHECK OPTION` ngăn điều gì?** Điều kiện để một View cập nhật/xóa được (Updatable View) là gì?
4. **Owner của bảng/view là ai?** Owner có quyền gì đặc biệt? `ALTER AUTHORIZATION` dùng để làm gì?
5. **Role `PUBLIC` là gì?** Tại sao trong thực tế không cấp quyền DB trực tiếp cho người dùng cuối (độc giả) mà đi qua lớp ứng dụng?
6. **Tại sao Index làm chậm `INSERT`/`UPDATE`/`DELETE`?** Khi nào một câu `WHERE` không dùng được `Index Seek`?
7. **Điều gì xảy ra nếu một giao dịch `UPDATE` quên `COMMIT` trong 5 phút?** Deadlock xảy ra khi nào và SQL Server xử lý ra sao?
