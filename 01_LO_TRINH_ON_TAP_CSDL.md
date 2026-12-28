# LỘ TRÌNH ÔN TẬP THỰC HÀNH CSDL (MS SQL SERVER — BURST 3–4 TIẾNG)

> **Mục tiêu:** Nắm vững cú pháp T-SQL, hiểu bản chất cơ chế bên dưới (Execution Plan, Lock, Trigger multi-row, DCL, View, Backup/Restore) và tự tay chạy trơn tru toàn bộ dạng bài có trong đề thực hành.
>
> **Bộ tài liệu đi kèm:**
> - Tra cứu nhanh cú pháp: `02_TSQL_QUICK_REFERENCE.md`
> - Bài tập thực hành theo từng chặng: `03_BAI_TAP_THUC_HANH_TSQL.md`

---

## 0. QUY TẮC SỐNG CÒN KHI THI THỰC HÀNH SQL SERVER

Trước khi bắt đầu, nhớ kỹ 5 quy tắc lấy từ 2 đề mẫu (`DeThuc_Buoi4_5_Lop2.md` & `DeThuc_PhanQuyen_ThuVien_Lop2.md`):

1. **Tương thích SQL Server 2012+:** Dùng `IF OBJECT_ID(N'dbo.Ten', N'U') IS NOT NULL DROP TABLE dbo.Ten;`. **Không dùng** `CREATE OR ALTER`, `DROP ... IF EXISTS`, `DATEDIFF_BIG`.
2. **Tách batch bằng `GO`:** `CREATE VIEW`, `CREATE PROCEDURE`, `CREATE TRIGGER` bắt buộc phải là câu lệnh đầu tiên của batch.
3. **Phạm vi biến cục bộ (`@var`):** Biến chỉ sống trong một lần chạy batch. Khi chạy có biến, **bôi đen từ `DECLARE` đến hết câu lệnh dùng biến đó**.
4. **Dữ liệu kiểm tra (Checksum):** Luôn ghi lại `COUNT(*)` và `CHECKSUM_AGG(CHECKSUM(...))` ngay sau khi sinh dữ liệu hoặc trước/sau khi backup–restore.
5. **Tạo dữ liệu thật & kết quả thật:** Không tự bịa số liệu logical reads, thời gian ms, mã lỗi hay `%ERRORLEVEL%`.

---

## 1. LỘ TRÌNH BURST 3.5 – 4 TIẾNG (CHIA 6 CHẶNG)

| Chặng | Thời lượng | Chủ đề | Mức độ | Mục tiêu đầu ra |
|---|---:|---|---|---|
| **Chặng 1** | 30 phút | Ôn nhanh Truy vấn T-SQL (Lọc, JOIN, GROUP BY, CTE, Window) | Cơ bản → Khá | Viết mượt truy vấn, tránh bẫy `NULL` & `NOT IN` |
| **Chặng 2** | 40 phút | **Index, Execution Plan & SARGable** | Trọng tâm ★★★ | Đọc được Scan/Seek, Logical reads, Covering Index, viết lại truy vấn SARGable |
| **Chặng 3** | 45 phút | **Transaction, Blocking, Deadlock & `UPDLOCK`** | Trọng tâm ★★★ | Viết `TRY/CATCH` + `TRAN`, tái hiện Blocking & Deadlock (1205), chống âm tồn kho |
| **Chặng 4** | 35 phút | **Trigger (Multi-row) & Stored Procedure** | Trọng tâm ★★★ | Viết `AFTER INSERT`/`UPDATE` dùng bảng `inserted` + `THROW`, xử lý nhiều dòng |
| **Chặng 5** | 45 phút | **Phân quyền (DCL) & View (`WITH CHECK OPTION`)** | Trọng tâm ★★★ | Thành thạo `LOGIN/USER/ROLE`, `GRANT/DENY/REVOKE`, `CASCADE`, `EXECUTE AS`, lỗi 229 & 550 |
| **Chặng 6** | 35 phút | **Backup, Restore & `sqlcmd`** + Ôn câu hỏi ngắn | Trọng tâm ★★★ | Chạy trọn chuỗi Full → Diff → Log → Restore sang DB mới, trả lời chắc câu hỏi lý thuyết |

*(Tổng thời gian: ~3 giờ 50 phút, đã tính 10–15 phút nghỉ ngắn giữa chừng để não không bị quá tải.)*

---

## 2. CHECKLIST KIẾN THỨC CHI TIẾT THEO TỪNG CHẶNG

### Chặng 1 (0:00 – 0:30): Truy vấn T-SQL cốt lõi
- [ ] **Lọc & kiểu dữ liệu:** `WHERE`, `BETWEEN`, `LIKE`, `IS NULL` / `IS NOT NULL`, `TOP (N)`, `ORDER BY`.
- [ ] **Tránh bẫy `NULL`:** Không dùng `NOT IN (subquery)` khi cột có thể `NULL` → ưu tiên `NOT EXISTS` hoặc `LEFT JOIN ... IS NULL`.
- [ ] **Gom nhóm:** `GROUP BY`, `HAVING`, `COUNT(*)`, `COUNT(DISTINCT ...)`, `AVG`, `SUM`.
- [ ] **Subquery, CTE & Window Functions:** `WITH cte AS (...)`, `RANK() OVER (ORDER BY ...)`, `DENSE_RANK() OVER (PARTITION BY ... ORDER BY ...)`, `ROW_NUMBER()`.
- [ ] **Chuyển đổi & xử lý chuỗi/ngày:** `CAST`, `CONVERT`, `CONCAT`, `DATEADD`, `DATEDIFF`, `CASE WHEN`, `COALESCE` / `ISNULL`.

> **Thực hành ngay:** Làm **Phần 0 & Phần 1** trong `03_BAI_TAP_THUC_HANH_TSQL.md`.

---

### Chặng 2 (0:30 – 1:10): Index & Đo hiệu năng ★★★
- [ ] **Bật đo lường:** `SET STATISTICS IO ON;` và `SET STATISTICS TIME ON;` (xem tab *Messages* trong SSMS).
- [ ] **Bật Execution Plan:** Nhấn `Ctrl + M` (*Include Actual Execution Plan*) trong SSMS.
- [ ] **Phân biệt toán tử:**
  - `Clustered Index Scan` / `Table Scan`: đọc toàn bộ bảng → `logical reads` rất lớn.
  - `Index Seek`: đi theo cây B-Tree đến đúng vùng dữ liệu → `logical reads` giảm mạnh.
  - `Key Lookup`: tìm thấy ở Nonclustered Index nhưng phải nhảy về Clustered Index để lấy cột thiếu.
- [ ] **Covering Index:** `CREATE NONCLUSTERED INDEX IX_... ON Bang(CotLoc) INCLUDE (CotPhu);` giúp tránh `Key Lookup`.
- [ ] **SARGable (Search ARGument-able):**
  - **Sai (Non-SARGable):** bọc cột trong hàm, vd `YEAR(NGAYMUON) = 2026` hoặc `DATEDIFF(DAY, NGAYMUON, NGAYTRA) > 14`.
  - **Đúng (SARGable):** giữ nguyên cột ở một vế, vd `NGAYMUON >= '2026-01-01' AND NGAYMUON < '2027-01-01'` hoặc `NGAYTRA > DATEADD(DAY, 14, NGAYMUON)`.
  - *Lưu ý quan trọng:* So sánh giữa 2 cột cùng bảng (`NGAYTRA > DATEADD(DAY, 14, NGAYMUON)`) vẫn cần duyệt qua các dòng của index (`Index Scan` trên Covering Index thay vì `Clustered Index Scan` toàn bảng) → vẫn giảm mạnh `logical reads` vì Index nhỏ hơn bảng gốc rất nhiều.
- [ ] **Đánh đổi Đọc vs Ghi (Read/Write Trade-off):** Mỗi khi `INSERT/UPDATE/DELETE`, SQL Server phải cập nhật thêm tất cả Nonclustered Index → ghi chậm hơn.

> **Thực hành ngay:** Làm **Phần 2** trong `03_BAI_TAP_THUC_HANH_TSQL.md`.

---

### Chặng 3 (1:10 – 1:55): Transaction, Blocking, Deadlock & Locking ★★★
- [ ] **Atomicity:** Mọi thao tác trong nghiệp vụ (vd: trừ `SACH.SOLUONG` + thêm `CTMUON`) phải cùng thành công hoặc cùng hủy.
- [ ] **Mẫu chuẩn `TRY...CATCH`:**
  ```sql
  BEGIN TRY
      BEGIN TRAN;
      -- Các lệnh DML
      COMMIT TRAN;
  END TRY
  BEGIN CATCH
      IF @@TRANCOUNT > 0 ROLLBACK TRAN;
      THROW;
  END CATCH;
  ```
- [ ] **Blocking (Khóa chờ):**
  - Session A chạy `BEGIN TRAN; UPDATE ...` mà chưa `COMMIT` → giữ **Exclusive Lock (X-Lock)** trên dòng đó.
  - Session B chạy `SELECT ...` (mức cô lập mặc định `READ COMMITTED`) cần **Shared Lock (S-Lock)** → bị chặn (waiting) cho đến khi A `COMMIT` hoặc `ROLLBACK`.
  - Nếu A quên `COMMIT` lâu (vd 5 phút): B treo suốt 5 phút, các session khác đụng dòng đó cũng xếp hàng chờ, log giao dịch tăng, hệ thống nghẽn.
- [ ] **Deadlock (Mã lỗi `1205`):**
  - A giữ khóa X chờ Y; B giữ khóa Y chờ X → vòng chờ vô hạn.
  - SQL Server phát hiện sau vài giây, chọn 1 bên làm **deadlock victim**, tự `ROLLBACK` bên đó và trả về lỗi `1205`.
  - **Cách phòng tránh:** Luôn truy cập/khóa tài nguyên theo cùng một thứ tự cố định (vd: khóa `MASACH` nhỏ trước, lớn sau).
- [ ] **Chống Race Condition bằng `WITH (UPDLOCK)`:**
  - Khi cần "đọc để kiểm tra rồi cập nhật" (check-then-act, vd: kiểm tra `SOLUONG > 0` rồi trừ 1), dùng `SELECT @sl = SOLUONG FROM SACH WITH (UPDLOCK) WHERE MASACH = @s;`.
  - `UPDLOCK` ngăn 2 transaction cùng đọc thấy `SOLUONG = 1` rồi cả hai cùng trừ thành `-1`.

> **Thực hành ngay:** Làm **Phần 3** trong `03_BAI_TAP_THUC_HANH_TSQL.md`.

---

### Chặng 4 (1:55 – 2:30): Trigger & Stored Procedure ★★★
- [ ] **Bảng ảo trong Trigger SQL Server:**
  - `inserted`: chứa các dòng mới được `INSERT` hoặc giá trị **sau khi** `UPDATE`.
  - `deleted`: chứa các dòng bị `DELETE` hoặc giá trị **trước khi** `UPDATE`.
- [ ] **Bắt buộc xử lý nhiều dòng (Multi-row):**
  - Một câu lệnh `INSERT` hoặc `UPDATE` có thể tác động 100 dòng cùng lúc, nhưng Trigger chỉ chạy **1 lần duy nhất** cho cả câu lệnh đó.
  - Luôn kiểm tra bằng `IF EXISTS (SELECT 1 FROM inserted ...)` hoặc `JOIN` với `inserted` + `GROUP BY`, tuyệt đối không gán `SELECT @a = Col FROM inserted`.
- [ ] **Chặn thao tác bằng `THROW`:**
  - `THROW 50001, N'Thông báo lỗi', 1;` (số lỗi user-defined từ `50000` đến `2147483647`).
  - Trong Trigger, khi gặp vi phạm: gọi `ROLLBACK TRAN; THROW 50001, N'...', 1;` (hoặc `THROW` trong batch có `XACT_ABORT`, nhưng viết rõ `ROLLBACK TRAN;` trước `THROW` là an toàn và dễ hiểu nhất trong bài thi).
- [ ] **Stored Procedure:** Khai báo tham số `@param`, `SET NOCOUNT ON;`, gọi bằng `EXEC dbo.usp_Ten @param = ...;`.

> **Thực hành ngay:** Làm **Phần 4** trong `03_BAI_TAP_THUC_HANH_TSQL.md`.

---

### Chặng 5 (2:30 – 3:15): Phân quyền (DCL) & View ★★★
- [ ] **Login vs User vs Role:**
  - `LOGIN`: xác thực vào **SQL Server** (mức Instance).
  - `USER`: ánh xạ Login vào **một Database cụ thể**.
  - `ROLE`: nhóm quyền trong Database để quản lý nhiều User cùng lúc.
- [ ] **3 lệnh phân quyền:**
  - `GRANT`: cấp quyền (mức bảng hoặc mức cột: `GRANT UPDATE (SOLUONG) ON dbo.SACH TO ...`).
  - `DENY`: **cấm tường minh**. `DENY` ở bất kỳ đâu (trực tiếp hoặc qua Role) **luôn thắng** `GRANT`.
  - `REVOKE`: **gỡ bỏ** dòng quyền (`GRANT` hoặc `DENY`) trước đó (không tạo lệnh cấm mới).
- [ ] **Chuỗi cấp quyền (Grant Diagram):**
  - `GRANT SELECT ON ... TO U1 WITH GRANT OPTION;` → U1 được cấp tiếp cho U2.
  - `REVOKE GRANT OPTION FOR SELECT ON ... FROM U1 CASCADE;` → chỉ tước quyền chuyển tiếp (và thu hồi của người U1 đã cấp).
  - `REVOKE SELECT ON ... FROM U1` (không có `CASCADE`) khi U1 đã cấp quyền cho U2 → **SQL Server báo lỗi** (tương tự hành vi `RESTRICT` trong chuẩn SQL, buộc phải thêm `CASCADE`).
  - `REVOKE SELECT ON ... FROM U1 CASCADE;` → thu hồi quyền của U1 **và** tất cả quyền U2 nhận qua U1 (nhưng **không** thu hồi nếu U2 còn nhận quyền đó từ nguồn độc lập khác).
- [ ] **Kiểm thử & Hệ thống:**
  - `EXECUTE AS USER = N'TenUser';` → chạy thử → `REVERT;`.
  - Lỗi thiếu quyền: **Msg `229`**.
  - Tra cứu quyền: `sys.database_permissions` JOIN `sys.database_principals`.
- [ ] **View bảo mật & `WITH CHECK OPTION`:**
  - Chỉ `GRANT` trên View, không `GRANT` trên bảng gốc (dựa vào *Ownership Chaining* khi View và bảng cùng owner `dbo`).
  - `WITH CHECK OPTION`: chặn `INSERT`/`UPDATE` qua View nếu dữ liệu mới không thỏa `WHERE` của View → báo **Msg `550`**.
  - `DELETE` qua View với dòng không nằm trong View → `0 rows affected`, không lỗi.
  - **Updatable View:** Cập nhật/xóa được khi dựa trên 1 bảng gốc, không có `DISTINCT`, `GROUP BY`, `HAVING`, `JOIN`, hàm tổng hợp (`SUM`, `COUNT`...), `TOP`...
- [ ] **Lý thuyết ngắn hay hỏi:**
  - **Owner:** Người tạo đối tượng (hoặc chủ schema). Owner có toàn quyền (kể cả `ALTER`, `DROP`, `CONTROL`, chuyển quyền) mà người chỉ được `GRANT` không có. Đổi chủ sở hữu bằng `ALTER AUTHORIZATION ON ... TO ...;`.
  - **`PUBLIC`:** Database role mặc định mà **mọi user** đều thuộc về (không thể gỡ khỏi `PUBLIC`). Cấp quyền cho `PUBLIC` → ai cũng có quyền đó.
  - **Kiến trúc thực tế:** End-user (độc giả) không kết nối trực tiếp vào DB mà đi qua **Ứng dụng / API** (Application Layer). Ứng dụng dùng tài khoản dịch vụ riêng để kết nối DB và tự kiểm soát nghiệp vụ → an toàn, dễ kiểm soát, tránh lộ schema và tránh lạm quyền.

> **Thực hành ngay:** Làm **Phần 5** trong `03_BAI_TAP_THUC_HANH_TSQL.md`.

---

### Chặng 6 (3:15 – 3:50): Backup, Restore & `sqlcmd` ★★★
- [ ] **Điều kiện để Backup Log:** Database phải ở chế độ `FULL` (`ALTER DATABASE TenDB SET RECOVERY FULL;`).
- [ ] **Thứ tự Backup chuẩn:** `FULL` → (thay đổi dữ liệu) → `DIFFERENTIAL` → (thay đổi dữ liệu) → `LOG`.
- [ ] **Kiểm tra file backup:**
  - `RESTORE HEADERONLY`: xem metadata (`BackupType`: `1`=Full, `2`=Log, `5`=Diff; `Position`).
  - `RESTORE VERIFYONLY WITH CHECKSUM`: kiểm tra file backup đọc được và toàn vẹn.
  - `RESTORE FILELISTONLY`: lấy `LogicalName` của file `.mdf` và `.ldf` để dùng cho mệnh đề `MOVE`.
- [ ] **Thứ tự Restore sang DB mới:**
  1. Restore `FULL` với `WITH NORECOVERY, MOVE N'...' TO N'...', REPLACE`
  2. Restore `DIFF` với `WITH NORECOVERY`
  3. Restore `LOG` cuối cùng với `WITH RECOVERY` (mở DB cho phép sử dụng)
- [ ] **Đối chiếu sau Restore:** Chạy `COUNT(*)` và `CHECKSUM_AGG(CHECKSUM(...))` trên DB mới phục hồi, so sánh với bản ghi trước đó.
- [ ] **Dùng `sqlcmd` trên CMD (Run as administrator):**
  - `sqlcmd -S . -E -b -Q "..."` và `echo %ERRORLEVEL%` (`0` = thành công).
  - Chạy file `.sql` có tiếng Việt: `sqlcmd -S . -E -d master -i "path.sql" -f 65001 -b`.
  - Lỗi `Msg 3201` / `Access is denied`: chưa tạo thư mục backup hoặc tài khoản `NT Service\MSSQLSERVER` thiếu quyền ghi.

> **Thực hành ngay:** Làm **Phần 6 & Phần 7** trong `03_BAI_TAP_THUC_HANH_TSQL.md`.

---

## 3. CÁCH HỌC HIỆU QUẢ TRONG 3–4 TIẾNG HÔM NAY

1. **Đừng chỉ đọc lý thuyết:** Mỗi chặng đọc checklist tối đa 5–10 phút, mở `02_TSQL_QUICK_REFERENCE.md` ở một bên màn hình, rồi **gõ và chạy thật** phần tương ứng trong `03_BAI_TAP_THUC_HANH_TSQL.md`.
2. **Tự dự đoán trước khi chạy:** Đặc biệt ở Phần Index (Scan hay Seek?) và Phần Phân quyền (Thành công hay lỗi 229/550?). Dự đoán sai rồi xem kết quả thật sẽ giúp nhớ cực lâu.
3. **15 phút cuối:** Đọc lướt lại phần **Câu hỏi lý thuyết ngắn** (Phần 7) và tập tự viết 3–4 câu trả lời bằng lời của mình.
