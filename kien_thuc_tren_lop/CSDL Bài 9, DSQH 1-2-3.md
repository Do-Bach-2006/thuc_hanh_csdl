
## Cập nhật và thay đổi dữ liệu

### Insert

có 2 cách

```
insert into table values(A1,A2,A3,...An)

insert into table <select state ment> ( với điều kiện là select statement phải trả về tuple ứng với các attribute có trong bảng )
```

![[Code insert test.png]]

![[CSDL Bài 9, DSQH 1-2-3.png]]
Như ta có thể thấy, dòng 13, UIT đã được thêm vào !

Ví dụ câu lệnh thêm vào một đống giá trị dựa vào sub query !

đầu tiên, ta có query lấy các student chưa có apply vào đâu hết



![[Modify để giá trị cái bảng ứng với cái bảng apply.png]]

![[CSDL Bài 9, DSQH 1-2-3-1.png]]
như ta đã thấy, ở đây, kết quả cho ra đúng với các thông tin thuộc tính mà bảng apply cần !

nếu ta select thiếu, chắc chắn sẽ có lỗi !

![[Lỗi khi tạo thiếu cột để insert.png]]


sửa lại, và ta đã insert thành công !

![[CSDL Bài 9, DSQH 1-2-3-2.png]]

![[4 apply vô CS của UIT đã có mặt !.png]]

### Delete 

`Delete from table where condition`

### Update
```
update table
set Attr = expression
where  condition 

```


Đổi lại decision Y thành N 

![[Đổi lại !.png]]
Thay giá trị của thuộc tính attr bằng 1 giá trị expression  



> [!NOTE] Lưu ý với update và delete !
> Nếu không có điều kiện where thì nó sẽ apply hết tất cả các row !
> 
> Drop table là cook luôn cái bảng trong khi ấy, xóa mà không có điều kiện row thì vẫn giữ cấu trúc bảng !


## Relational algebras ( phép kết, phép chọn và phép chiếu !)


- Select operator: ( ký hiệu là dấu sigma )
	Dùng để lọc ra các thông tin từ 1 bảng ta vừa lấy !
	Nếu có  thêm điều kiện thì phải bỏ nó vô chỉ số nhở ở dưới !
	Phép hội (and) và phép tuyển (or)
		![[ký hiệu ví dụ phép select.png]]

- Project operator
	Sẽ pick 1 vài cột theo ý của ta ( khác với select, select nó pick hàng nào đó, còn thằng này pick cột nào đó !)
	![[Ví dụ phép chiếu.png]]

Công thức chung là số cột ta select ( tham số nhỏ ở dưới) và nó sẹ select tất cả các hàng, nhưng chỉ có các cột được chọn

Như ví dụ ở trên thì ta select 2 cột !]



Vậy pick cột và hàng cùng 1 lúc như thế nào?

chúng ta có thể kết hợp chúng lồng nhau, vì mỗi một bài toán là một relation có thể được chọn
![[Kết hợp chọn và chiếu lồng nhau.png]]

Như ví dụ ở trên, ta đang pick cột sID và sName ra khỏi 1 bảng gồm những record có student GPA > 3.7


Các giá trị trùng lặp !

Trong sql thì chúng ta quan tâm tới dạng multi set ! ( nghĩa là query đúng thì cứ ra thôi !)

Còn trong toán thì nó dựa vào các tập (sets) và định nghĩa của set là default loại các phần tử trùng ( chỉ có duy nhất 1 giá trị !)



### Tích đề các (descartes)

là  cross product của 2 cái bảng !

![[CSDL Bài 9, DSQH 1-2-3-4.png]]

Khi tích decartes thì gộp hết các attribute của 2 bảng vào 1 tule 1 ( nếu có duplicate thì phân chia bằng cái tên bảng trước )

Nếu student có S bộ và apply có A bộ thì kết quả của tích decartes sẽ cho ra `S*A`  bộ !

Nghĩa là hiểu đơn giản như này: Với mỗi dòng bảng này thì nó sẽ dán với tất cả các dòng ở bảng khác


![[Một vì dụ sử dụng tích decartes và lọc.png]]


Ở đây có 3 queries lồng nhau !

Cái trong cùng là tích decartes của 2 bảng student và apply để biết học sinh nào apply !
cái query ngoài ( select sigma ) thì dùng để chọn chỉ các cột có cùng apply sID và student sID ( để tránh các combination dư thừa) cũng như để lọc thông tin như đề yêu cầu

cuối  cùng thì cái pi chọn ngoài để lấy đúng 2 cột là Tên và GPA !


### Theta join ( theta kết )

![[Công thức về theta join.png]]

Công thức đơn giản, là tích đề cartes và lấy điều kiện theta, thế thôi !

Và đơn giản thì nó là join !


![[CSDL Bài 9, DSQH 1-2-3-5.png]]
