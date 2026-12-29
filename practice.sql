USE OnThi_QLTV;

/*
 * Phan 1, truy van co ban 
 * 
 * */


/* CLEAR TEMPORARY TABLE */
IF OBJECT_ID('tempdb..#TABLE_A') IS NOT NULL DROP TABLE #TABLE_A;
IF OBJECT_ID('tempdb..#TABLE_B') IS NOT NULL DROP TABLE #TABLE_B;

SELECT *
INTO #TABLE_A
FROM dbo.PHIEUMUON
WHERE YEAR(NGAYMUON) = 2026 AND MONTH(NGAYMUON) = 3;

SELECT *
INTO #TABLE_B
FROM dbo.PHIEUMUON
WHERE NGAYMUON >= '2026-03-01' AND NGAYMUON < '2026-04-01';



/*tìm độc giả không mượn sách */


SELECT * FROM DOCGIA
WHERE MADG NOT IN (
	SELECT DISTINCT MADG  FROM PHIEUMUON
	WHERE MADG IS NOT NULL
)

SELECT D.* FROM DOCGIA D
WHERE NOT EXISTS (
	SELECT DISTINCT P.MADG FROM PHIEUMUON P
	WHERE D.MADG = P.MADG	
)


/* đếm số sách học giả của mỗi khoa */


SELECT COUNT(PM.MAPM) AS SO_PHIEU_MOI_KHOA, COUNT(DISTINCT DG.MADG) AS SO_LUONG_DOC_GIA_MOI_KHOA,  KHOA  FROM DOCGIA DG JOIN PHIEUMUON PM
ON DG.MADG = PM.MADG
GROUP BY KHOA 
HAVING COUNT(PM.MAPM) > 40000
ORDER BY COUNT(PM.MAPM) DESC

/*SẮP XẾP 3 SÁCH TỒN KHO NHIỀU NHẤT CỦA MỖI LOẠI */

/*IDEA TÌM SỐ SÁCH TỒN KHO BẰNG CÁCH TRRU72 VỚI SỐ LƯỢNG VÀ PHIẾU MƯỢN */

SELECT TOP 3 WITH TIES SUM(S.SOLUONG) AS SO_LUONG_TON_KHO, S.THELOAI FROM SACH S 
GROUP BY S.THELOAI
ORDER BY SUM(S.SOLUONG) DESC 


WITH TongTheoLoai AS (
    SELECT THELOAI, SUM(SOLUONG) AS SO_LUONG_TON_KHO
    FROM dbo.SACH
    GROUP BY THELOAI
),
XepHang AS (
    SELECT THELOAI, SO_LUONG_TON_KHO,
           RANK() OVER (ORDER BY SO_LUONG_TON_KHO DESC) AS rnk
    FROM TongTheoLoai
)
SELECT THELOAI, SO_LUONG_TON_KHO, rnk
FROM XepHang
WHERE rnk <= 3;


/*Ở TRÊN ĐỌC LỘN ĐỀ ! GIỜ GIẢI REAL */

WITH XepHangSach AS (
    SELECT THELOAI,
           MASACH,
           TENSACH,
           SOLUONG,
           DENSE_RANK() OVER (
               PARTITION BY THELOAI
               ORDER BY SOLUONG DESC
           ) AS rnk
    FROM dbo.SACH
)
SELECT THELOAI, MASACH, TENSACH, SOLUONG, rnk
FROM XepHangSach
WHERE rnk <= 3
ORDER BY THELOAI, rnk, MASACH;


/*CÂU 5*/
SELECT dg.KHOA,
       COUNT(pm.MAPM) AS TONG_PHIEU,
       SUM(CASE WHEN pm.NGAYTRA IS NOT NULL THEN 1 ELSE 0 END) AS DA_TRA,
       SUM(CASE WHEN pm.NGAYTRA IS NULL     THEN 1 ELSE 0 END) AS CHUA_TRA,
       CAST(100.0 * SUM(CASE WHEN pm.NGAYTRA IS NULL THEN 1 ELSE 0 END) / COUNT(pm.MAPM) AS DECIMAL(5, 2)) AS TI_LE_CHUA_TRA
FROM dbo.DOCGIA dg
JOIN dbo.PHIEUMUON pm ON dg.MADG = pm.MADG
GROUP BY dg.KHOA;


-- Trong SELECT (hiển thị)
SELECT SLMUON,
       CASE WHEN SLMUON > 120 THEN 120 ELSE SLMUON END AS SL_HOP_LE
FROM dbo.CTMUON;

-- Hoặc dùng thẳng trong UPDATE (sửa dữ liệu)
UPDATE dbo.CTMUON
SET SLMUON = CASE WHEN SLMUON > 120 THEN 120 ELSE SLMUON END;


/* chương 4, tập về trigger 
 * 
 * 
 * 
 * */



CREATE TRIGGER dbo.trg_SACH_KhongAm
ON dbo.SACH
AFTER  UPDATE
AS
BEGIN
    SET NOCOUNT ON; /*KHÔNG LOG THÔNG BÁO BAO NHIÊU HÀNG BỊ ẢNH HƯỞNG*/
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


/*ta bỏ  trong IF EXIST để kiểm tra ! Chỉ cần một dòng có SOLUONG < 0 thì  roll back luôn*/
/*không có trigger dạng dòng cho MSSQL ! Và chỉ có 2 bảng INSERTED và DELETED cho old và new !*/
/**/


/*ĐẦU TIÊN, TA QUERY TRƯỚC RA LIST BỊ BLOCK !!*/
SELECT SUM(SLMUON) AS SO_SACH_MUON, PM.MADG FROM PHIEUMUON PM JOIN CTMUON CTM 
ON PM.MAPM = CTM.MAPM
WHERE PM.NGAYTRA IS NULL 
GROUP BY PM.MADG
HAVING SUM(SLMOUN) >= 5 

/* Mỗi độc giả không được giữ quá 5 cuốn (SUM(SLMUON) > 5) thuộc các phiếu có NGAYTRA IS NULL.*/




	
CREATE TRIGGER dbo.trg_CTMUON_GioiHan5Cuon_6 
ON dbo.CTMUON
AFTER INSERT
AS
BEGIN
	SET NOCOUNT ON;
	/*IDEA BAN ĐẦU, CÓ BLOCKLIST, RỒI CHECK CÁC DÒNG INSERT XEM CÓ TRONG BLOCKLIST KHÔNG*/
	/*TUY NHIÊN, CÁCH ẤY CHƯA TỐI ƯU LẮM ! tẠI SAO KHÔNG CREATE BLOCKED LIST VỚI ĐÁM INSERT TỪ ĐẦU ?
	 * 
	 *  NẾU LIST TỒN TẠI THÌ BLOCK	 * 
	 * 
	 * 
	 * LƯU Ý, NHỚ JOIN TỪ DANH SÁCH INSERT VÀ BẢNG CŨ ĐỂ CÓ ĐỦ DỮ LIỆU MÀ SUM ! 
	 * */
	
	IF EXISTS (
	    SELECT PM.MADG
	    FROM dbo.PHIEUMUON PM
	    JOIN dbo.CTMUON CTM ON PM.MAPM = CTM.MAPM   -- <-- ĐỔI TỪ INSERTED SANG BẢNG THẬT CTMUON!
	    WHERE PM.NGAYTRA IS NULL
	      AND PM.MADG IN (                           -- <-- Dùng INSERTED ở đây để chỉ check người vừa mượn
	          SELECT DISTINCT PM2.MADG -- JOIN CẢ BẢNG INSERT VÀ BẢNG CŨ ĐỂ CÓ THỂ SUM ĐÚNG !
	          FROM inserted I
	          JOIN dbo.PHIEUMUON PM2 ON I.MAPM = PM2.MAPM
	      )
	    GROUP BY PM.MADG
	    HAVING SUM(CTM.SLMUON) > 5 

/*Ở ĐÂY CHECK >5 SO VỚI QUERY BAN ĐẦU VÌ ĐÂY LÀ  DỰ ĐOÁN AFTER INSERT !
		NGHĨA LÀ LIỆU SAU INSERT NÀY, NÓ CÓ LỚN HƠN 5 K ?
		**/

	)
	BEGIN
	    ROLLBACK TRAN;
	    THROW 50001, N'KHÔNG ĐƯỢC MƯỢN QUÁ 5 CUỐN', 1;
	END;
	
END

/*TEST TRIGGER */
-- Xem trước số lượng sách 1, 2, 3
SELECT MASACH, SOLUONG FROM dbo.SACH WHERE MASACH IN (1, 2, 3);

-- Test multi-row: cố trừ 100 cuốn trên 3 sách cùng lúc -> PHẢI BÁO LỖI 50002
UPDATE dbo.SACH SET SOLUONG = SOLUONG - 100 WHERE MASACH IN (1, 2, 3);

-- Kiểm tra lại -> Cả 3 cuốn vẫn giữ nguyên số cũ nhờ ROLLBACK TRAN
SELECT MASACH, SOLUONG FROM dbo.SACH WHERE MASACH IN (1, 2, 3);


/* TEST TRIGGER 2 */
-- Dọn dữ liệu test cũ (nếu chạy lại nhiều lần)
DELETE FROM dbo.CTMUON    WHERE MAPM IN (999001, 999002);
DELETE FROM dbo.PHIEUMUON WHERE MAPM IN (999001, 999002);

-- Bước A: Tạo phiếu mượn chưa trả (NGAYTRA = NULL) cho độc giả 999 (đang giữ 0 cuốn)
INSERT INTO dbo.PHIEUMUON (MAPM, MADG, NGAYMUON, NGAYTRA)
VALUES (999001, 999, '2026-06-01', NULL);

-- Bước B: Chèn nhiều dòng cùng lúc: 2 + 2 = 4 cuốn -> PHẢI THÀNH CÔNG
INSERT INTO dbo.CTMUON (MAPM, MASACH, SLMUON)
VALUES (999001, 1, 2),
       (999001, 2, 2);

-- Bước C: Chèn thêm 2 cuốn nữa (tổng thành 6 > 5) -> PHẢI BỊ CHẶN LỖI 50001
INSERT INTO dbo.CTMUON (MAPM, MASACH, SLMUON)
VALUES (999001, 4 , 6 );

-- Bước D: Chèn thêm đúng 1 cuốn (tổng thành 5 <= 5) -> PHẢI THÀNH CÔNG (test biên!)
INSERT INTO dbo.CTMUON (MAPM, MASACH, SLMUON)
VALUES (999001, 3, 1);

-- Bước E: Trả sách phiếu 999001, tạo phiếu mới 999002 rồi mượn lại -> PHẢI THÀNH CÔNG
UPDATE dbo.PHIEUMUON SET NGAYTRA = '2026-06-10' WHERE MAPM = 999001;
INSERT INTO dbo.PHIEUMUON (MAPM, MADG, NGAYMUON, NGAYTRA)
VALUES (999002, 999, '2026-06-11', NULL);
INSERT INTO dbo.CTMUON (MAPM, MASACH, SLMUON)
VALUES (999002, 4, 3);

-- Kiểm tra tổng kết dữ liệu test
SELECT pm.MAPM, pm.MADG, pm.NGAYTRA, ct.MASACH, ct.SLMUON
FROM dbo.PHIEUMUON pm
JOIN dbo.CTMUON ct ON pm.MAPM = ct.MAPM
WHERE pm.MAPM IN (999001, 999002);



/* BẢO CON ai GEN NỘI DUNG DROP TRIGGER !*/

/*CHƯƠNG 5*/

/*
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

 * 
 * */


CREATE LOGIN TV_25520110 WITH PASSWORD = N'Pass@123456', CHECK_POLICY = OFF;

USE OnThi_QLTV; 
GO
CREATE USER TV_25520110 FOR LOGIN TV_25520110; 
/*LỆNH Ở TRÊN, TẠO MỘT USER TRONG DATABASE GẦN NHẤT ĐƯỢC USE ! PHẢI ĐẢM BẢO ĐANG ĐÚNG DATABASE MUỐN USE !*/
/*TẠI SAO USER LẠI ĐƯỢC TRÙNG TÊN VỚI LOGIN NHƯNG ROLE THÌ KHÔNG ? 
 * VÌ CHÚNG Ở 2 LAYER KHÁC NHAU ! lOGIN LÀ LAYER TOÀN HỆ THỐNG, NÊN TÊN CÓ THỂ GIỐNG NHAU, CÒN ROLE VÀ USER LÀ
 * LAYER DATABASE NÊN SẼ CONFLICT NẾU TÊN TRÙNG NHAU
 * 
 * ROLE  ĐỂ LÀM GÌ ? NÓ GIỐNG NHƯ GROUP ẤY, ĐỂ NHÓM NHIỀU USER LẠI VỚI NHAU, QUẢN LÝ CHO EZ !
 * CÓ 1 ROLE ĐẶC BIỆT LÀ PUBLIC, USER NÀO CX MẶC ĐỊNH LÀ Ở PUBLIC, NÊN GRANT QUYỀN CHO PUBLIC = GRANT QUYỀN CHO ALL 
 * */
CREATE ROLE R_TV_25520110;
ALTER ROLE R_TV_25520110 ADD MEMBER TV_25520110;



GRANT SELECT, INSERT ON dbo.PHIEUMUON TO TV_25520110;

EXECUTE AS USER = N'TV_25520110'
SELECT TOP 1 * FROM PHIEUMUON

DELETE FROM dbo.PHIEUMUON WHERE MAPM = 1


REVERT /*KHÔNG CHẠY DƯỚI DANH USER NÀY NỮA ! CAHC1 ĐỂ BIẾT DNA9G LÀ MASTER SELECT USER_NAME() THÌ PHẢI TRẢ VỀ DBO, NẾU KHÔNG 
CỨ REVERT BTH TIẾP !
**/

GRANT DELETE ON dbo.PHIEUMUON TO TV_25520110

DENY DELETE ON dbo.PHIEUMUON TO R_TV_25520110

GRANT UPDATE (SOLUONG),SELECT ON dbo.SACH TO R_TV_25520110 /*TA PHẢI CHO CẢ UPDATE VÀ SELECT ĐỂ CÓ THỂ LẤY THÔNG TIN QUERY ĐƯỢC !*/  



EXECUTE AS USER = N'TV_25520110'
SELECT TOP 1 * FROM PHIEUMUON

DELETE FROM dbo.PHIEUMUON WHERE MAPM = 1
UPDATE dbo.SACH SET SOLUONG = SOLUONG WHERE MASACH = 1
UPDATE dbo.SACH SET TENSACH = N'X' WHERE MASACH = 1;

REVERT 

SELECT USER_NAME()
REVOKE DELETE ON dbo.PHIEUMUON FROM R_TV_25520110 




CREATE LOGIN TV_25520110_2 WITH PASSWORD = N'Pass@123456', CHECK_POLICY = OFF;

USE OnThi_QLTV; 
GO
CREATE USER TV_25520110_2 FOR LOGIN TV_25520110_2; 

GRANT SELECT ON dbo.PHIEUMUON TO TV_25520110 WITH GRANT OPTION;

EXECUTE AS USER = N'TV_25520110';
GRANT SELECT ON dbo.PHIEUMUON TO TV_25520110_2 ;

REVERT;

EXECUTE AS USER = N'TV_25520110_2';
SELECT * FROM PHIEUMUON 

REVOKE SELECT ON dbo.PHIEUMUON FROM TV_25520110  ; 

/*SQL Error [4611] [S0001]: To revoke or deny grantable privileges, specify the CASCADE option.

Error position:*/



/*check xem các quyền đang có */

SELECT pr.name                            AS NguoiNhanQuyen,  -- Tên User / Role
       pr.type_desc                       AS Loai,            -- SQL_USER hay DATABASE_ROLE
       dp.state_desc                      AS TrangThai,       -- GRANT / GRANT_WITH_GRANT_OPTION / DENY
       dp.permission_name                 AS Quyen,           -- SELECT / INSERT / UPDATE / DELETE
       OBJECT_NAME(dp.major_id)           AS Bang_Hoac_View,  -- Dịch major_id -> tên bảng/view
       COL_NAME(dp.major_id, dp.minor_id) AS Cot              -- NULL = cả bảng; có tên = quyền mức cột
FROM sys.database_permissions dp
JOIN sys.database_principals pr ON dp.grantee_principal_id = pr.principal_id
WHERE pr.name IN (N'TV_25520110', N'TV2_25520110_2 ', N'R_TV_25520110');     -- Hoặc lọc theo bảng: WHERE dp.major_id = OBJECT_ID(N'dbo.PHIEUMUON')

REVOKE SELECT ON dbo.PHIEUMUON FROM TV_25520110 CASCADE  ; 



/*
 * 
2. **Thu hồi quyền (`REVOKE`) & Chuỗi cấp quyền (`WITH GRANT OPTION` + `CASCADE`):**
   - Gỡ `DENY DELETE` bằng `REVOKE DELETE ON dbo.PHIEUMUON FROM R_TV_TEST;`.
   - Tạo thêm Login & User `TV2_TEST`.
   - Admin cấp `GRANT SELECT ON dbo.PHIEUMUON TO TV_TEST WITH GRANT OPTION;`.
   - Dùng `EXECUTE AS USER = N'TV_TEST';` cấp `GRANT SELECT ON dbo.PHIEUMUON TO TV2_TEST;`, rồi `REVERT;`.
   - Thử chạy `REVOKE SELECT ON dbo.PHIEUMUON FROM TV_TEST;` (không có `CASCADE`) → ghi lại lỗi của SQL Server.
   - Chạy lại với `CASCADE` → kiểm tra bằng truy vấn `sys.database_permissions` xác nhận cả `TV_TEST` và `TV2_TEST` đều mất quyền.


*/








CREATE VIEW dbo.PM_CNTT AS
SELECT * FROM DOCGIA 
WHERE KHOA = N'CNTT'

GRANT SELECT ON PM_CNTT TO TV_25520110 

EXECUTE AS USER = N'TV_25520110'

SELECT * FROM DOCGIA 

REVERT


CREATE VIEW dbo.PM_DATRA AS
SELECT * FROM PHIEUMUON 
WHERE NGAYTRA IS NOT NULL 
WITH CHECK OPTION 

GRANT DELETE,SELECT  ON dbo.PM_DATRA TO TV_25520110 

EXECUTE AS USER = N'TV_25520110'

DELETE FROM PM_DATRA WHERE MAPM = 1 CASCADE 

DELETE FROM PM_DATRA WHERE MAPM = 1

-- 1. Về Admin tạo 2 phiếu test (1 đã trả, 1 chưa trả)
REVERT;
INSERT INTO dbo.PHIEUMUON (MAPM, MADG, NGAYMUON, NGAYTRA)
VALUES (999101, 1, '2026-06-01', '2026-06-10'),  -- Đã trả
       (999102, 1, '2026-06-01', NULL);          -- Chưa trả

-- 2. Giả danh User để test 3 ca
EXECUTE AS USER = N'TV_25520110';

DELETE FROM dbo.PM_DATRA  WHERE MAPM = 999101;   -- Phải THÀNH CÔNG (1 row affected)
DELETE FROM dbo.PM_DATRA  WHERE MAPM = 999102;   -- Ra 0 rows affected (KHÔNG báo lỗi!)
DELETE FROM dbo.PHIEUMUON WHERE MAPM = 999102;   -- Phải báo lỗi 229 (cấm đụng bảng gốc)

-- 3. Quay lại Admin & test WITH CHECK OPTION (lỗi 550)
REVERT;
INSERT INTO dbo.PM_DATRA (MAPM, MADG, NGAYMUON, NGAYTRA)
VALUES (999103, 1, '2026-06-01', NULL);          -- Phải báo lỗi 550!

/*LÝ DO LỖI: ĐÃ WITH CHECKOPTION THÌ TA NHÉT VÀO MỘT CÁI PHẢI DÚNG VỚI SELECT CỦA VIEW ! sAI THÌ KHÔNG ĐƯỢC ! ( SELECT VIEW LÀ NOT NULL MÀ TA NHÉT VÀO NULL )=> SAI  */


/*SQL Error [550] [S0001]: The attempted insert or update failed because the target view either specifies WITH CHECK OPTION or spans a view that specifies WITH CHECK OPTION and one or more rows resulting from the operation did not qualify under the CHECK OPTION constraint.*/

/*
3. **Phân quyền qua View & `WITH CHECK OPTION`:**
   - Tạo View `dbo.DG_CNTT` lọc độc giả `KHOA = N'CNTT'`. Cấp `SELECT` trên View cho `TV_TEST` (không cấp quyền trên bảng `DOCGIA`). Test bằng `EXECUTE AS USER`: đọc View được, đọc `DOCGIA` lỗi **229**.
   - Tạo View `dbo.PM_DATRA` lọc `NGAYTRA IS NOT NULL` kèm `WITH CHECK OPTION`. Cấp `DELETE` trên View cho `TV_TEST` (nhớ `REVOKE` quyền trực tiếp trên `PHIEUMUON` trước nếu còn).
   - Test `DELETE` 1 phiếu đã trả qua View (thành công), `DELETE` 1 phiếu chưa trả qua View (`0 rows affected`, không lỗi), và `DELETE` trực tiếp `dbo.PHIEUMUON` (lỗi **229**).
   - Dùng tài khoản admin thử `INSERT INTO dbo.PM_DATRA (MAPM, MADG, NGAYMUON, NGAYTRA) VALUES (999999, 1, '2026-06-01', NULL);` → ghi lại **lỗi 550**.

 * 
 * 
 * */




/* CLEAR TEMPORARY TABLE */
IF OBJECT_ID('tempdb..#TABLE_A') IS NOT NULL DROP TABLE #TABLE_A;
IF OBJECT_ID('tempdb..#TABLE_B') IS NOT NULL DROP TABLE #TABLE_B;


/*so sánh giữa A và B cơ bản !*/
SELECT 'In_A_Only' AS DiffSource, *
FROM (
    SELECT * FROM #TABLE_A
    EXCEPT
    SELECT * FROM #TABLE_B
) a
UNION ALL
SELECT 'In_B_Only' AS DiffSource, *
FROM (
    SELECT * FROM #TABLE_B
    EXCEPT
    SELECT * FROM #TABLE_A
) b;

-- 1. Xem số dòng thật (phải > 0 và bằng nhau)
SELECT (SELECT COUNT(*) FROM #TABLE_A) AS SL_A,
       (SELECT COUNT(*) FROM #TABLE_B) AS SL_B;
       
       
 -- 2. Bôi đen chạy riêng câu so sánh EXCEPT
SELECT 'In_A_Only' AS DiffSource, * FROM (SELECT * FROM #TABLE_A EXCEPT SELECT * FROM #TABLE_B) a
UNION ALL
SELECT 'In_B_Only' AS DiffSource, * FROM (SELECT * FROM #TABLE_B EXCEPT SELECT * FROM #TABLE_A) b;