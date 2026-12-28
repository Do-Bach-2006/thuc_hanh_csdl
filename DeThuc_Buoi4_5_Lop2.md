# Đề thực hành Buổi 4–5 (Lớp .2): Index, Transaction, Trigger

**CSDL:** QuanLyThuVien_TH · **Công cụ:** SQL Server + SSMS · **Thời gian:** 120 phút · **Điểm:** 10
**Nộp:** `MSSV_HoTen_DeBuoi45_Lop2.sql`, kèm ảnh execution plan của Q1 trước và sau khi có index.

**Quy tắc:** làm theo đúng thứ tự. Trước mỗi lần chạy, ghi dự đoán vào phiếu. Không tạo index nào trước khi hoàn thành Phần 1.

---

## Phần 0. Tạo dữ liệu mẫu (không tính điểm, nhưng bắt buộc)

Dữ liệu phụ thuộc vào **toàn bộ MSSV** của bạn. Các tham số riêng được lưu vào bảng `ThamSo`:

| Cột | Ý nghĩa |
|---|---|
| MSSV | MSSV bạn đã nhập |
| LECH_NGAY | độ lệch ngày mượn sách (0–364) |
| SO_PM | số phiếu mượn được sinh ra |
| DICH | độ lệch mã sách |
| TU, DEN | khoảng ngày dùng cho Q1 (Phần 1) |
| MADG_Q2 | mã độc giả dùng cho Q2 (Phần 1) |
| MASACH_P | mã sách dùng cho Phần 4 |

Chạy đoạn sau, thay `2251234567` bằng MSSV của bạn. Cần khoảng 2 GB đĩa trống; có thể mất vài chục phút.

```sql
IF DB_ID(N'QuanLyThuVien_TH') IS NULL CREATE DATABASE QuanLyThuVien_TH;
GO
USE QuanLyThuVien_TH;
GO
IF OBJECT_ID(N'dbo.CTMUON', N'U') IS NOT NULL DROP TABLE dbo.CTMUON;
IF OBJECT_ID(N'dbo.PHIEUMUON', N'U') IS NOT NULL DROP TABLE dbo.PHIEUMUON;
IF OBJECT_ID(N'dbo.SACH', N'U') IS NOT NULL DROP TABLE dbo.SACH;
IF OBJECT_ID(N'dbo.DOCGIA', N'U') IS NOT NULL DROP TABLE dbo.DOCGIA;
IF OBJECT_ID(N'dbo.Numbers', N'U') IS NOT NULL DROP TABLE dbo.Numbers;
IF OBJECT_ID(N'dbo.ThamSo', N'U') IS NOT NULL DROP TABLE dbo.ThamSo;
GO
CREATE TABLE DOCGIA (
    MADG    INT           NOT NULL CONSTRAINT PK_DOCGIA PRIMARY KEY,
    HOTEN   NVARCHAR(100) NOT NULL,
    NGAYDK  DATE          NOT NULL
);
CREATE TABLE SACH (
    MASACH   INT           NOT NULL CONSTRAINT PK_SACH PRIMARY KEY,
    TENSACH  NVARCHAR(200) NOT NULL,
    THELOAI  NVARCHAR(50)  NOT NULL,
    SOLUONG  INT           NOT NULL CONSTRAINT DF_SACH_SL DEFAULT 0
);
CREATE TABLE PHIEUMUON (
    MAPM     INT  NOT NULL CONSTRAINT PK_PHIEUMUON PRIMARY KEY,
    MADG     INT  NOT NULL CONSTRAINT FK_PM_DG REFERENCES DOCGIA(MADG),
    NGAYMUON DATE NOT NULL,
    NGAYTRA  DATE NULL
);
CREATE TABLE CTMUON (
    MAPM     INT NOT NULL CONSTRAINT FK_CT_PM REFERENCES PHIEUMUON(MAPM),
    MASACH   INT NOT NULL CONSTRAINT FK_CT_SACH REFERENCES SACH(MASACH),
    SLMUON   INT NOT NULL CONSTRAINT CK_CT_SL CHECK (SLMUON > 0),
    CONSTRAINT PK_CTMUON PRIMARY KEY (MAPM, MASACH)
);
CREATE TABLE Numbers (n INT NOT NULL CONSTRAINT PK_Numbers PRIMARY KEY);
INSERT INTO Numbers (n)
SELECT TOP (4000000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL))
FROM sys.all_objects a CROSS JOIN sys.all_objects b CROSS JOIN (VALUES (1),(2),(3)) v(x);
GO

IF OBJECT_ID(N'dbo.usp_SinhDuLieu', N'P') IS NOT NULL DROP PROCEDURE dbo.usp_SinhDuLieu;
GO
CREATE PROCEDURE dbo.usp_SinhDuLieu @mssv BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @off   INT = CAST(@mssv % 365 AS INT);
    DECLARE @nPM   INT = 1000000 + CAST(@mssv % 1000 AS INT) * 1000;
    DECLARE @shift INT = CAST((@mssv / 1000) % 500 AS INT);
    DECLARE @from INT = 1, @to INT, @batch INT = 250000;

    IF OBJECT_ID(N'dbo.ThamSo', N'U') IS NOT NULL DROP TABLE dbo.ThamSo;
    CREATE TABLE dbo.ThamSo (
        MSSV      BIGINT NOT NULL,
        LECH_NGAY INT,
        SO_PM     INT,
        DICH      INT,
        TU        DATE,
        DEN       DATE,
        MADG_Q2   INT,
        MASACH_P  INT
    );
    INSERT INTO dbo.ThamSo
    VALUES (@mssv, @off, @nPM, @shift,
            DATEADD(DAY, @off, '2026-03-01'),
            DATEADD(DAY, @off + 30, '2026-03-01'),
            CAST(@mssv % 1000 AS INT) + 1,
            (@shift % 500) + 1);

    INSERT INTO DOCGIA (MADG, HOTEN, NGAYDK)
    SELECT n, N'Độc giả ' + CAST(n AS NVARCHAR(10)), DATEADD(DAY, n % 1000, '2024-01-01')
    FROM Numbers WHERE n <= 1000;

    INSERT INTO SACH (MASACH, TENSACH, THELOAI, SOLUONG)
    SELECT n, N'Sách ' + CAST(n AS NVARCHAR(10)),
           CASE n % 4 WHEN 0 THEN N'Toán' WHEN 1 THEN N'Văn' WHEN 2 THEN N'Tin' ELSE N'Anh' END,
           5 + (n + @shift) % 10
    FROM Numbers WHERE n <= 500;

    WHILE @from <= @nPM
    BEGIN
        SET @to = @from + @batch - 1;
        IF @to > @nPM SET @to = @nPM;
        INSERT INTO PHIEUMUON (MAPM, MADG, NGAYMUON, NGAYTRA)
        SELECT x.n, x.MADG, x.NGAYMUON,
               CASE WHEN x.n % 4 = 0 THEN NULL ELSE DATEADD(DAY, 1 + x.n % 30, x.NGAYMUON) END
        FROM (SELECT n, (n % 1000) + 1 AS MADG,
                     DATEADD(DAY, (n * (7 + @shift) + @off) % 365, '2026-01-01') AS NGAYMUON
              FROM Numbers WHERE n BETWEEN @from AND @to) AS x;
        SET @from = @to + 1;
    END;

    SET @from = 1;
    WHILE @from <= @nPM
    BEGIN
        SET @to = @from + @batch - 1;
        IF @to > @nPM SET @to = @nPM;
        INSERT INTO CTMUON (MAPM, MASACH, SLMUON)
        SELECT h.n, ((h.n + 37 * k.k + @shift) % 500) + 1, 1 + (h.n + k.k + @shift) % 3
        FROM Numbers AS h
        CROSS JOIN (VALUES (1),(2),(3)) AS k(k)
        WHERE h.n BETWEEN @from AND @to AND k.k <= 1 + h.n % 3;
        SET @from = @to + 1;
    END;
END;
GO

-- Thay MSSV của bạn
EXEC dbo.usp_SinhDuLieu @mssv = 2251234567;
GO

-- Mã kiểm tra (nộp kèm bài)
SELECT * FROM ThamSo;
SELECT COUNT(*) AS SO_PHIEU,
       (SELECT COUNT(*) FROM CTMUON) AS SO_CTMUON,
       CHECKSUM_AGG(CHECKSUM(MAPM, NGAYMUON, MADG)) AS MA_KIEM_TRA
FROM PHIEUMUON;
```

---

## Phần 1. Trước khi có index (20 phút · 1 điểm)

Chọn và chạy **cả khối** (từ `SET STATISTICS` đến hết truy vấn cần đo), vì các biến chỉ tồn tại trong lần chạy đó:

```sql
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
DECLARE @tu DATE, @den DATE, @madg INT;
SELECT @tu = TU, @den = DEN, @madg = MADG_Q2 FROM ThamSo;
```

Chạy ba truy vấn sau và điền bảng, **chưa có index nào ngoài khóa chính**:

- **Q1:** `SELECT COUNT(*) AS SL FROM PHIEUMUON WHERE NGAYMUON >= @tu AND NGAYMUON < @den;`
- **Q2:** `SELECT COUNT(*) FROM PHIEUMUON WHERE MADG = @madg;`
- **Q3:** `SELECT COUNT(*) FROM PHIEUMUON WHERE NGAYTRA IS NOT NULL AND DATEDIFF(DAY, NGAYMUON, NGAYTRA) > 14;`

Mỗi truy vấn chạy ba lần, lấy giá trị giữa. Ghi **trước khi chạy**: dự đoán Scan hay Seek.

| Truy vấn | Dự đoán (Scan/Seek) | Plan thực tế | Logical reads (trước) | Thời gian ms (trước) |
|---|---|---|---|---|
| Q1 | | | | |
| Q2 | | | | |
| Q3 | | | | |

---

## Phần 2. Tạo index và đo lại (20 phút · 3 điểm)

Tạo hai index:

```sql
CREATE NONCLUSTERED INDEX IX_PM_NGAYMUON ON PHIEUMUON(NGAYMUON) INCLUDE (NGAYTRA);
CREATE NONCLUSTERED INDEX IX_PM_MADG ON PHIEUMUON(MADG);
```

Chạy lại Q1, Q2, Q3 với cùng tham số, ghi sau khi có index:

| Truy vấn | Plan thực tế | Logical reads (sau) | Thời gian ms (sau) |
|---|---|---|---|
| Q1 | | | |
| Q2 | | | |
| Q3 | | | |

Trả lời:

1. Q3 không dùng được index dù có cột `NGAYTRA` trong index. Vì sao? Viết lại điều kiện để index có thể được dùng và đo lại.
2. Ghi số liệu chèn 20.000 phiếu mượn khi có hai index và khi không có index. Index làm chậm ghi bao nhiêu phần trăm?

```sql
DECLARE @t0 DATETIME2 = SYSDATETIME();
INSERT INTO PHIEUMUON (MAPM, MADG, NGAYMUON, NGAYTRA)
SELECT 9000000 + n, 1, '2026-06-01', NULL FROM Numbers WHERE n <= 20000;
SELECT DATEDIFF(MILLISECOND, @t0, SYSDATETIME()) AS ms;
DELETE FROM PHIEUMUON WHERE MAPM >= 9000000;
```

---

## Phần 3. Bảng so sánh trước và sau index (10 phút · đã gộp vào điểm Phần 2)

Điền sau khi hoàn thành Phần 1 và 2. Tính tỉ lệ giảm logical reads: `(trước − sau) / trước × 100`.

| Truy vấn | Logical reads trước | Logical reads sau | Giảm (%) | Thời gian trước (ms) | Thời gian sau (ms) | Plan đổi từ → sang |
|---|---|---|---|---|---|---|
| Q1 | | | | | | |
| Q2 | | | | | | |
| Q3 | | | | | | |

---

## Phần 4. Transaction (40 phút · 3 điểm)

Dùng hai cửa sổ query, đặt tên **A** và **B**. Lấy sách thử nghiệm từ bảng `ThamSo`, và chạy khối khai báo `@s` cùng với câu lệnh đi kèm (biến chỉ tồn tại trong lần chạy đó):

```sql
DECLARE @s INT;
SELECT @s = MASACH_P FROM ThamSo;
```

Nghiệp vụ: **mượn sách** gồm trừ `SACH.SOLUONG` và thêm dòng vào `CTMUON`.

1. **Không transaction.** Ở A, chạy `UPDATE SACH SET SOLUONG = SOLUONG - 1 WHERE MASACH = @s;`, rồi `INSERT INTO CTMUON (MAPM, MASACH, SLMUON) VALUES (-1, @s, 1);` (lỗi khóa ngoại). Kiểm tra số lượng sách và ghi lại.
2. **Có transaction.** Bọc hai câu trên trong `BEGIN TRY`, `BEGIN TRAN`, `COMMIT`, và `BEGIN CATCH` có `ROLLBACK`. Ghi lại số lượng sách sau khi chạy.
3. **Tranh chấp dòng.** A: `BEGIN TRAN; UPDATE SACH SET SOLUONG = SOLUONG - 1 WHERE MASACH = @s;` không COMMIT. B: `SELECT SOLUONG FROM SACH WHERE MASACH = @s;`. Ghi B bị chặn bao lâu (giây), rồi COMMIT ở A và quan sát B.
4. **Deadlock.** A mượn sách X rồi Y. B mượn sách Y rồi X (trong hai transaction). Ghi mã lỗi nhận được và giải thích vì sao xảy ra.
5. **Mượn không âm.** Viết một transaction mượn một cuốn: đọc số lượng (`WITH (UPDLOCK)`), nếu bằng 0 thì hủy toàn bộ, nếu còn thì trừ số lượng và thêm dòng `CTMUON`.

---

## Phần 5. Trigger (20 phút · 2 điểm)

**Ràng buộc 1:** mỗi độc giả không được đang giữ quá **5 cuốn** chưa trả. Một cuốn được tính là đang giữ khi dòng `CTMUON` thuộc phiếu có `NGAYTRA IS NULL`.

**Ràng buộc 2:** `SACH.SOLUONG` không được âm.

1. Viết trigger `AFTER INSERT` trên `CTMUON` để chặn mượn khi vi phạm ràng buộc 1, bằng `THROW 50001`. Trigger phải xử lý được câu lệnh nhiều dòng.
2. Viết trigger `AFTER UPDATE` trên `SACH` để chặn ràng buộc 2, bằng `THROW 50002`.
3. Kiểm thử và ghi kết quả: chọn một độc giả đang giữ dưới 5 cuốn và mượn thêm đến khi bị chặn; trả sách (đặt `NGAYTRA`) rồi mượn lại được; cố đặt `SOLUONG` âm; cập nhật nhiều dòng `SACH` bằng một câu lệnh.

---

## Phần 6. Câu hỏi phân biệt (10 phút · 1 điểm)

Trả lời bằng số liệu của chính bạn:

1. Dựa vào bảng Phần 3, index nào giúp Q2 nhiều nhất? Vì sao index đó không giúp Q3?
2. Trong Phần 4 mục 3, B bị chặn bao lâu? Nếu A quên COMMIT trong 5 phút thì điều gì xảy ra?

---

## Nộp bài

File `MSSV_HoTen_DeBuoi45_Lop2.sql` gồm:

1. MSSV đã dùng, kết quả `SELECT * FROM ThamSo` và mã kiểm tra;
2. Các truy vấn, index, transaction và trigger đã viết;
3. Số liệu Phần 1, 2, 3 ghi trong comment;
4. Trả lời câu hỏi phân tích của Phần 2 và Phần 6;
5. Nhật ký AI nếu có dùng AI.

Bài không đạt nếu mã kiểm tra không khớp với MSSV đã khai, hoặc số liệu không khớp khi GV chạy lại.
