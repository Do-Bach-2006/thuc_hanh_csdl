# BÀI THỰC HÀNH: PHÂN QUYỀN, THU HỒI, VIEW, SAO LƯU VÀ PHỤC HỒI (QUẢN LÝ THƯ VIỆN)

**Thời gian:** 100 phút · **Tổng điểm:** 10 · **Yêu cầu:** SQL Server 2012 trở lên, SSMS, `sqlcmd` trên cmd (mở bằng quyền Run as administrator).

**Lưu ý chung:**
- Thay `<MSSV>` bằng **đúng MSSV của bạn** ở mọi chỗ. Tên login, role, view và file sao lưu đều có MSSV để tránh trùng với bạn khác.
- Chạy **cả khối lệnh** trong mỗi phần. `CREATE VIEW` và `CREATE PROCEDURE` phải là lệnh đầu tiên của batch, nên tách bằng `GO`.
- Không dùng `CREATE OR ALTER`, `DROP ... IF EXISTS` và `DATEDIFF_BIG`. Dùng `IF OBJECT_ID(...) IS NOT NULL DROP ...`.
- Dán kết quả thật từ SSMS hoặc cmd vào file, không tự điền.

---

## PHẦN 0. CHUẨN BỊ DỮ LIỆU (không tính điểm, nhưng bắt buộc)

Chạy đoạn sau, thay `<MSSV>` bằng MSSV của bạn.

```sql
USE master;
GO
IF DB_ID(N'QLTV_TH') IS NULL CREATE DATABASE QLTV_TH;
GO
USE QLTV_TH;
GO
IF OBJECT_ID(N'dbo.PHIEUMUON', N'U') IS NOT NULL DROP TABLE dbo.PHIEUMUON;
IF OBJECT_ID(N'dbo.DOCGIA', N'U') IS NOT NULL DROP TABLE dbo.DOCGIA;
IF OBJECT_ID(N'dbo.SACH', N'U') IS NOT NULL DROP TABLE dbo.SACH;
CREATE TABLE dbo.SACH (
    MASACH  NVARCHAR(10) NOT NULL PRIMARY KEY,
    TENSACH NVARCHAR(80) NOT NULL,
    SOLUONG INT          NOT NULL CHECK (SOLUONG >= 0)
);
CREATE TABLE dbo.DOCGIA (
    MADG   NVARCHAR(10) NOT NULL PRIMARY KEY,
    HOTEN  NVARCHAR(50) NOT NULL,
    KHOA   NVARCHAR(10) NOT NULL,
    NGAYCAP DATE        NOT NULL
);
CREATE TABLE dbo.PHIEUMUON (
    MAPM    NVARCHAR(10) NOT NULL PRIMARY KEY,
    MADG    NVARCHAR(10) NOT NULL REFERENCES dbo.DOCGIA (MADG),
    NGAYMUON DATE        NOT NULL,
    NGAYTRA  DATE        NULL
);
GO
IF OBJECT_ID(N'dbo.usp_SinhDG', N'P') IS NOT NULL DROP PROCEDURE dbo.usp_SinhDG;
GO
CREATE PROCEDURE dbo.usp_SinhDG @mssv BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @n INT = 200 + CAST(@mssv % 200 AS INT);
    DECLARE @m INT = CAST(@mssv % 1000 AS INT);
    DELETE FROM dbo.PHIEUMUON;
    DELETE FROM dbo.DOCGIA;
    DELETE FROM dbo.SACH;
    INSERT dbo.SACH (MASACH, TENSACH, SOLUONG)
    SELECT CONCAT(N'S', RIGHT(N'0000' + CAST(x.i AS NVARCHAR(4)), 4)),
           CONCAT(N'Sách ', x.i),
           (x.i + @m) % 20
    FROM (SELECT TOP (50) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS i
          FROM sys.all_objects) AS x;
    INSERT dbo.DOCGIA (MADG, HOTEN, KHOA, NGAYCAP)
    SELECT CONCAT(N'DG', RIGHT(N'0000' + CAST(x.i AS NVARCHAR(4)), 4)),
           CONCAT(N'Độc giả ', x.i),
           CHOOSE((x.i + @m) % 4 + 1, N'CNTT', N'KT', N'NN', N'Y'),
           DATEADD(DAY, (x.i + @m) % 300, '2026-01-01')
    FROM (SELECT TOP (@n) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS i
          FROM sys.all_objects a CROSS JOIN sys.all_objects b) AS x;
    INSERT dbo.PHIEUMUON (MAPM, MADG, NGAYMUON, NGAYTRA)
    SELECT CONCAT(N'PM', RIGHT(N'0000' + CAST(x.i AS NVARCHAR(4)), 4)),
           CONCAT(N'DG', RIGHT(N'0000' + CAST(x.i AS NVARCHAR(4)), 4)),
           DATEADD(DAY, (x.i + @m) % 300 + 10, '2026-01-01'),
           CASE WHEN (x.i + @m) % 3 = 0 THEN NULL
                ELSE DATEADD(DAY, (x.i + @m) % 300 + 20, '2026-01-01') END
    FROM (SELECT TOP (@n) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS i
          FROM sys.all_objects a CROSS JOIN sys.all_objects b) AS x;
END
GO
EXEC dbo.usp_SinhDG @mssv = <MSSV>;
GO
SELECT COUNT(*) AS SO_DG,
       CHECKSUM_AGG(CHECKSUM(MADG, HOTEN, KHOA, NGAYCAP)) AS MA_KIEM_TRA_DG
FROM dbo.DOCGIA;
SELECT COUNT(*) AS SO_PM,
       CHECKSUM_AGG(CHECKSUM(MAPM, MADG, NGAYMUON, NGAYTRA)) AS MA_KIEM_TRA_PM
FROM dbo.PHIEUMUON;
SELECT KHOA, COUNT(*) AS SO_DG FROM dbo.DOCGIA GROUP BY KHOA ORDER BY KHOA;
```

Ghi lại `SO_DG`, `MA_KIEM_TRA_DG`, `SO_PM`, `MA_KIEM_TRA_PM` và số độc giả theo từng khoa vào đầu file bài làm.

---

## PHẦN 1. PHÂN QUYỀN (2.5 điểm)

Ví dụ MSSV `25520123` thì login là `TV_25520123`.

1. **(0.5đ)** Tạo login SQL Server `TV_<MSSV>`, mật khẩu do bạn đặt. Tạo user cùng tên trong database `QLTV_TH`.
2. **(0.5đ)** Cấp `SELECT` và `INSERT` trên `dbo.PHIEUMUON` cho `TV_<MSSV>`. Kiểm thử bằng `EXECUTE AS USER`: `SELECT`, `INSERT` chạy được; `DELETE` báo lỗi 229. Ghi lại lỗi.
3. **(1.0đ)** Tạo role `R_TV_<MSSV>`, thêm `TV_<MSSV>` vào role. Thực hiện:
   - Cấp riêng `DELETE` trên `dbo.PHIEUMUON` cho `TV_<MSSV>`.
   - Cấp cho role `UPDATE (SOLUONG)` trên `dbo.SACH`.
   - `DENY DELETE` trên `dbo.PHIEUMUON` cho role `R_TV_<MSSV>`.
   - Kiểm thử: user vẫn không `DELETE` được. Giải thích vì sao `DENY` từ role thắng `GRANT` cấp trực tiếp.
4. **(0.25đ)** Kiểm thử user `UPDATE` được cột `SOLUONG` của `SACH` nhưng không `UPDATE` được cột `TENSACH`.

---

## PHẦN 2. THU HỒI QUYỀN VÀ CHUỖI CẤP QUYỀN (2 điểm)

1. **(0.5đ)** Thu hồi `SELECT` trên `dbo.PHIEUMUON` của `TV_<MSSV>` bằng `REVOKE`. Kiểm thử bằng `EXECUTE AS USER`, ghi lại lỗi.
2. **(0.5đ)** Cấp `SELECT ... WITH GRANT OPTION` cho `TV_<MSSV>`, rồi thu hồi quyền chuyển tiếp bằng `REVOKE GRANT OPTION FOR SELECT ...`. Kiểm tra bằng:

```sql
SELECT dp.permission_name, dp.state_desc, pr.name AS grantee
FROM sys.database_permissions dp
JOIN sys.database_principals pr ON dp.grantee_principal_id = pr.principal_id
WHERE dp.major_id = OBJECT_ID(N'dbo.PHIEUMUON');
```

3. **(0.5đ)** Gỡ `DENY DELETE` ở Phần 1 bằng `REVOKE DELETE ON dbo.PHIEUMUON FROM R_TV_<MSSV>`. Kiểm thử user xóa được dòng test `PMTEST` vừa thêm, rồi xóa dòng đó bằng tài khoản quản trị. Viết 3–4 câu so sánh `REVOKE` và `DENY`.
4. **(0.5đ)** Chuỗi cấp quyền và `CASCADE`. Admin tạo login và user `TV2_<MSSV>`, cấp lại `SELECT ... WITH GRANT OPTION` trên `dbo.PHIEUMUON` cho `TV_<MSSV>`. Dùng `EXECUTE AS USER = N'TV_<MSSV>'` để cấp `SELECT` cho `TV2_<MSSV>`, rồi `REVERT`. Thử `REVOKE SELECT ON dbo.PHIEUMUON FROM TV_<MSSV>` không có `CASCADE` và ghi lại kết quả thật của SQL Server. Sau đó chạy lại với `CASCADE`, rồi kiểm tra bằng truy vấn ở item 2 rằng `TV2_<MSSV>` đã mất quyền.

---

## PHẦN 3. SAO LƯU VÀ PHỤC HỒI (2.5 điểm)

**Chuẩn bị (cmd, quyền admin, xem Phụ lục):**

a. **Kết nối vào SQL Server.** Dùng SSMS (Server name `.`, Windows Authentication), hoặc gõ `sqlcmd -S . -E` để kiểm tra kết nối. Mỗi lệnh trong chế độ tương tác kết thúc bằng dòng `GO`, và gõ `EXIT` để thoát.

b. **Tạo thư mục lưu file sao lưu:**

```bat
mkdir C:\BackupTH
```

1. **(0.5đ)** Đặt database sang chế độ phục hồi đầy đủ, rồi sao lưu toàn bộ:

```sql
ALTER DATABASE QLTV_TH SET RECOVERY FULL;
BACKUP DATABASE QLTV_TH
TO DISK = N'C:\BackupTH\QLTV_TH_<MSSV>_FULL.bak'
WITH INIT, CHECKSUM, STATS = 10;
```

2. **(0.5đ)** Cập nhật ngày trả rồi sao lưu khác biệt, sau đó cập nhật tiếp rồi sao lưu log:

```sql
UPDATE dbo.PHIEUMUON SET NGAYTRA = '2026-06-30' WHERE NGAYTRA IS NULL AND MAPM <= N'PM0010';
BACKUP DATABASE QLTV_TH TO DISK = N'C:\BackupTH\QLTV_TH_<MSSV>_DIFF.bak'
WITH DIFFERENTIAL, INIT, CHECKSUM, STATS = 10;

UPDATE dbo.SACH SET SOLUONG = SOLUONG + 5 WHERE MASACH <= N'S0005';
BACKUP LOG QLTV_TH TO DISK = N'C:\BackupTH\QLTV_TH_<MSSV>_LOG.trn'
WITH INIT, CHECKSUM;
```

Ghi lại `MA_KIEM_TRA_PM` của bảng `PHIEUMUON` ngay sau bước này.

3. **(0.5đ)** Kiểm tra file `FULL` bằng `sqlcmd` từ cmd:

```bat
sqlcmd -S . -E -b -Q "RESTORE HEADERONLY FROM DISK = N'C:\BackupTH\QLTV_TH_<MSSV>_FULL.bak'"
sqlcmd -S . -E -b -Q "RESTORE VERIFYONLY FROM DISK = N'C:\BackupTH\QLTV_TH_<MSSV>_FULL.bak' WITH CHECKSUM"
echo %ERRORLEVEL%
```

Ghi lại `BackupType`, `Position` và `%ERRORLEVEL%` (0 là thành công).

4. **(0.5đ)** Phục hồi sang database mới `QLTV_TH_RS_<MSSV>`. Xem tên file logic bằng `RESTORE FILELISTONLY FROM DISK = ...`, rồi chạy:

```sql
RESTORE DATABASE QLTV_TH_RS_<MSSV>
FROM DISK = N'C:\BackupTH\QLTV_TH_<MSSV>_FULL.bak'
WITH NORECOVERY,
     MOVE N'<LOGICAL_DATA>' TO N'C:\BackupTH\QLTV_TH_RS_<MSSV>.mdf',
     MOVE N'<LOGICAL_LOG>'  TO N'C:\BackupTH\QLTV_TH_RS_<MSSV>_log.ldf',
     REPLACE;
RESTORE DATABASE QLTV_TH_RS_<MSSV> FROM DISK = N'C:\BackupTH\QLTV_TH_<MSSV>_DIFF.bak' WITH NORECOVERY;
RESTORE LOG QLTV_TH_RS_<MSSV> FROM DISK = N'C:\BackupTH\QLTV_TH_<MSSV>_LOG.trn' WITH RECOVERY;
```

5. **(0.5đ)** Tính `COUNT(*)` và `CHECKSUM_AGG(...)` của `PHIEUMUON` trong `QLTV_TH_RS_<MSSV>`, so với giá trị đã ghi ở bước 2. Ghi kết luận khớp hay không và vì sao.

---

## PHẦN 4. CÂU HỎI NGẮN (1 điểm)

Trả lời bằng 3–5 câu cho mỗi ý.

a. **(0.25đ)** Chủ sở hữu (owner) của bảng hoặc view là ai khi đối tượng được tạo? Owner có quyền gì mà người được cấp quyền không có? Nêu công dụng của `ALTER AUTHORIZATION` (không cần chạy).

b. **(0.5đ)** Vẽ sơ đồ grant diagram từ Phần 2 item 4 (admin → `TV_<MSSV>` → `TV2_<MSSV>`). Giải thích `CASCADE` thu hồi những quyền nào và không thu hồi quyền nào. Nêu kết quả thật khi `REVOKE` không có `CASCADE` và so với lựa chọn mặc định `RESTRICT` trong chuẩn SQL.

c. **(0.25đ)** Đối tượng `PUBLIC` là gì? Nếu cấp `SELECT` trên view cho `PUBLIC`, những ai được đọc? Nêu cách thu hồi.

d. **(0.25đ)** Trong một hệ thống thật, quyền nằm ở đâu? Độc giả thường không được cấp quyền trực tiếp trên CSDL, mà truy cập qua module hoặc phần mềm lớp trên. Mô tả chuỗi quyền từ độc giả đến ứng dụng, thủ thư và CSDL, và nêu vì sao không nên cấp quyền thẳng cho độc giả.

---

## PHẦN 5. PHÂN QUYỀN QUA VIEW (2 điểm)

Mục tiêu: user chỉ được xem độc giả thuộc khoa CNTT, và chỉ được xóa phiếu mượn đã trả. Không cấp quyền trực tiếp trên bảng.

1. **(0.75đ)** Tạo view `dbo.DG_CNTT` gồm độc giả thuộc khoa `CNTT`. Cấp `SELECT` trên view cho `TV_<MSSV>`. Kiểm thử bằng `EXECUTE AS USER`: đếm số dòng xem được có khớp với số độc giả khoa CNTT không. Thử `SELECT` từ `dbo.DOCGIA` và ghi lại lỗi. Sau đó cấp `SELECT` trên view cho `PUBLIC`, tạo user `TV3_<MSSV>` không được cấp quyền nào khác, kiểm tra user này đọc được view, rồi `REVOKE SELECT ON dbo.DG_CNTT FROM public`.

```sql
IF OBJECT_ID(N'dbo.DG_CNTT', N'V') IS NOT NULL DROP VIEW dbo.DG_CNTT;
GO
CREATE VIEW dbo.DG_CNTT AS
SELECT d.MADG, d.HOTEN, d.KHOA, d.NGAYCAP
FROM dbo.DOCGIA d
WHERE d.KHOA = N'CNTT';
```

2. **(0.75đ)** Tạo view `dbo.PM_DATRA` gồm các phiếu mượn đã trả (`NGAYTRA IS NOT NULL`), dùng `WITH CHECK OPTION`. Cấp riêng quyền `DELETE` trên view cho `TV_<MSSV>` (không cấp quyền trên `PHIEUMUON`). Kiểm thử bằng `EXECUTE AS USER`:
   - `DELETE` một phiếu đã trả qua view: thành công, ghi số dòng ảnh hưởng.
   - `DELETE` một phiếu chưa trả qua view: số dòng ảnh hưởng là 0. Giải thích vì sao không báo lỗi.
   - `DELETE FROM dbo.PHIEUMUON ...` trực tiếp: báo lỗi 229.

```sql
IF OBJECT_ID(N'dbo.PM_DATRA', N'V') IS NOT NULL DROP VIEW dbo.PM_DATRA;
GO
CREATE VIEW dbo.PM_DATRA AS
SELECT MAPM, MADG, NGAYMUON, NGAYTRA
FROM dbo.PHIEUMUON
WHERE NGAYTRA IS NOT NULL
WITH CHECK OPTION;
```

3. **(0.25đ)** Với view `PM_DATRA` có `WITH CHECK OPTION`, dùng tài khoản quản trị thử `INSERT dbo.PM_DATRA` với `NGAYTRA = NULL`. Ghi lại lỗi (mã 550) và giải thích `WITH CHECK OPTION` ngăn điều gì.

4. **(0.25đ)** Trả lời: vì sao view `PM_DATRA` vẫn cho phép `DELETE` mà không cần `DISTINCT`, `GROUP BY` hay `JOIN`? Điều kiện nào làm một view cập nhật được?

---

## PHỤ LỤC. HƯỚNG DẪN CHẠY LỆNH QUA CMD

1. **Mở cmd bằng quyền admin:** nhấn Start, gõ `cmd`, chuột phải chọn *Run as administrator*.
2. **Kiểm tra sqlcmd:** gõ `sqlcmd -?`. Nếu báo không nhận diện lệnh, gọi `sqlcmd.exe` bằng đường dẫn đầy đủ trong thư mục `Tools\Binn` của SQL Server.
3. **Tham số:** `-S` tên server (`.` hoặc `.\SQLEXPRESS`), `-E` xác thực Windows, `-d` database, `-b` trả về mã lỗi khi có lỗi, `-i` chạy file `.sql`, `-o` ghi kết quả ra file.
4. **Chạy file `.sql`:** lưu khối lệnh bằng Notepad (encoding UTF-8, *Save as type: All files*), ví dụ `C:\BaiTH\p3.sql`, rồi gõ:

```bat
sqlcmd -S . -E -d master -i "C:\BaiTH\p3.sql" -b
echo %ERRORLEVEL%
```

Cách nhanh: gõ `sqlcmd -S . -E -d master -i ` (có khoảng trắng cuối), kéo file vào cửa sổ cmd, rồi nhấn Enter. Nếu chữ tiếng Việt bị lỗi font, thêm `-f 65001`.

5. **Lỗi `Msg 3201` hoặc `Access is denied`:** thư mục `C:\BackupTH` phải tồn tại và tài khoản dịch vụ SQL Server (thường là `NT Service\MSSQLSERVER`) phải có quyền ghi vào thư mục đó.
6. **Kiểm tra kết quả:** ngay sau mỗi lệnh, gõ `echo %ERRORLEVEL%`. Giá trị `0` là thành công.

---

## NỘP BÀI

1. File `.sql` chứa toàn bộ lệnh đã chạy, có ghi chú kết quả và câu trả lời.
2. Các giá trị kiểm tra: `SO_DG`, `MA_KIEM_TRA_DG`, `SO_PM`, `MA_KIEM_TRA_PM`, số độc giả theo khoa, nội dung `HEADERONLY`, `VERIFYONLY`, `%ERRORLEVEL%`.
3. Đặt tên file: `<MSSV>_PhanQuyenBackup_ThuVien.sql`.
4. Không cần nộp file `.bak`, `.trn`.
