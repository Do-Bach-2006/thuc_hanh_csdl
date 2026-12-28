Trước khi thiết kế một bảng, ta phải biết là nó lưu những dữ liệu gì ? Và sự thay đổi trong tương lai thì sao ?


> [!NOTE] Lưu ý cú pháp
> Đang dùng MS SQL server ! Nên khi sang các cơ sở khác thì phải lưu ý !
> 
> FIle bài tập 1,2,3 phải là đổi từ mysql qua MS SQL server !


Ví dụ:
- Để lưu tỉnh thì max số là 99 được, nhưng xã thì max số là 9999, có khi lên nhiều hơn,... 
- Năm sinh thì phải dùng int, 4 ký tự ! ( không được dùng date time )
- KHông phải khóa chính thì null được !
- Thường trong 1 bảng thì cột ID có tác dụng có chế độ tự động tăng dần ( automate insert một lượng lớn data ! )
- KHóa chính, khóa ngoại, ràng buộc !

![[CSDL_Thực hành buổi 2.png]]



Tại sao phải tách hóa đơn và chi tiết hóa đơn ?

![[CSDL_Thực hành buổi 2-1.png]]



Vì sản phẩm là một, hóa đơn là 1
và 1 hóa đơn có nhiều sp ! => CTHD dùng để link hóa đơn và sản phẩm !


SỬa bài:

Không nên pad số quá !
ngày tháng thì không nên có time => DATE chứ không datetime
Phải nhất quán ! Tên size 50 thì ở dưới cũng phải thế
Làm việc với thầy thì viết HOA HẾT !


Cách tạo khóa ngoại thì kéo thả bằng GUI của MS SQL server 
khi link vậy thì ta sẽ phải làm như thế nào ?

khi xóa bên này thì cái bảng tham chiếu tới sẽ như thế nào?

no action ( bỏ luôn, mồ côi)
Cascade ( xóa luôn)
set Null  ( để mồ côi )
set default ( gán giá trị mặc định )


update cũng như thế !


