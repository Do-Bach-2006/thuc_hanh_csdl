Cơ sở dữ liệu thì auto, tất cả chỉ có các yêu tố:
- Tránh sai lệch dữ liệu
- Đảm bảo tính nhất quán dữ liệu
- Ràng buộc toàn vẹn

Làm dư thì không sao, nhưng làm thiếu thì chắc chắn bị trừ điểm 


vậy design cái constraint là 1 transaction ! 
cập nhật cả mã hóa đơn và chi tiết hóa đơn trong một transaction để đảm bảo, insert 1 thằng thì thằng còn lại cũng có insert ! CHứ đặt trigger A để làm B, A sẽ được thêm vào, nhưng chưa chắc trigger B thực hiện thành công ( condition, error,...)


quan trọng:
- Trigger, transaction
- FUnction , store procedure ( viết hàm xử lý )


Design, index:
- bộ index 3 khác bộ index 2, khác index 1 thuộc tính !
Vậy nên khi làm index phải chú ý, t\a muốn tìm bộ 2, bộ 1,, hay cả 1 và 2?


nhớ câu này: Nếu nhanh tìm kiếm thì thêm dô phải chậm ! => Index tìm nhanh nhưng thêm vào chậm !



Để biết nhanh hay chậm, phải thử với dữ liệu trên khoảng vài triệu dòng, lúc ấy mới thấy difference giữa index và chưa index.