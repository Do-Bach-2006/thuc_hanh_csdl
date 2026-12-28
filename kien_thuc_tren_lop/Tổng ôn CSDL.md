
Các kiến thức cần ôn:
- Mô hình csdl
- Query cơ bản đến nâng cao
- Biến bảng và phép toán tập hợp
- Phép kết
- Các truy vấn phụ trong where, from select
- Phép nhóm (aggregation )
- NULL
- Cập nhật dữ liệu
- Phép kết, chọn & chiếu & theta kết & đại số quan hệ  & giá trị trùng lặp & tích decrates ( mấy cái này full lý thuyết nên ghi là chính ! )
- Phép tập hợp, kết tự nhiên, đổi tên 
- Index
- transaction
- Constraint & trigger
- View
- Authorize 

## Tổng ôn 


### Query cơ bản
- để cho lấy giá trị duy nhất thì ta dùng distinct 
-  a not in 1 mảng thì phải đảm bảo rằng mảng ấy là mảng không null !
  còn nếu sẽ có null thì tốt hơn hết nên là ( not exists ) ( check xem bảng chính có các phần từ không thuộc bảng subquery !)
- Quy tắc sống còn khi dùng group by **cột nào đứng ở** `SELECT` **mà không nằm trong hàm tính toán thì bắt buộc phải nằm trong** `GROUP BY`

#### Case when

dùng để check nhanh dữ liệu, nếu đúng đk thì lấy giá trị này, sai thì lấy giá trị kia 
`( a>b )?x:y` là `CASE WHEN a > b THEN x ELSE y`


```SQL
-- Trong SELECT (hiển thị)
SELECT SLMUON,
       CASE WHEN SLMUON > 120 THEN 120 ELSE SLMUON END AS SL_HOP_LE
FROM dbo.CTMUON;

-- Hoặc dùng thẳng trong UPDATE (sửa dữ liệu)
UPDATE dbo.CTMUON
SET SLMUON = CASE WHEN SLMUON > 120 THEN 120 ELSE SLMUON END;

```


