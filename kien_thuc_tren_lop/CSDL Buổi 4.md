
## Indexes 

Một cấu trúc dữ liệu để hỗ trợ giải thuật tìm kiếm 

Thay vì scan tứng bảng thì chúng dùng thuật toán để tìm nhanh các dữ liệu dựa trên index của ta !



1 cột và 1 cột vị trí của nó tiêu biểu là số trang 
-> des để tìm kiếm nhị phân 

![[Ví dụ về index.png]]



Bên dưới indexes

- Hashing phù hợp cho so sánh bằng ( chính xác )
	- Độ phức tạp tìm kiếm là O(1)
- Balanced tree ( B tree, B+ tree) phù hợp cho tìm kiếm so sánh nhỏ hơn, lớn hơn 1 trong 1 khoảng
	- Độ phức tạp tìm kiếm là O(log)

[(37) B-Trees and B+ Trees Explained: Database Indexing for Beginners - YouTube](https://www.youtube.com/watch?v=JWSObwhGGxY)

Một câu lệnh 
```
Select sID
From student
WHere sNAme = 'Mary' and GPA > 3.9

```


Có một vài database tự động xây index trên các khóa chính ! ( primary key , thì hiểu là duy nhất, không null) và đôi khi là các cột có từ khóa unique

Nghĩa là: 1 bảng có index hay không ? THì primary key 100% ! còn lại thì không biết, muốn thì ta phải tự tạo !

Lợi: Tìm kiếm và query nhanh
Hại: Tốn bộ nhớ, cập nhật index chậm !

Index thường cho phép truy cập bảng theo thứ tự sorted order ! Theo thứ tự của các cột được sử dụng làm  chỉ mục !

Query planning & optimization ! ( đây là một chủ đề sâu khi thiết kế databases. )

Học CNTT thì phải hiểu ở bên dưới làm gì thì ta mới quản lý được nó !
Query processing 
Query processor 
	Tiếp cận 1 query -> check syntax -> Xử lý phân rã câu lệnh thành những phép toán để thực hiện ( trước và sau )
	Khi đụng apply
	```
	select sName, cName 
	from student, apply
	Student.sID = Apply.sID
	``` 
	Thì hiểu là có phép kết 2 bảng và chọn trên điều kiện sID của 2 bảng !
		Sau đó là phép chiếu để lấy các cột sName, cName
	Cây sẽ phân rã thành 1 sơ đồ thuật toán 



Sau đó, đi qua 1 bộ query optimization. Biến đổi cái cây query vừa tạo ở trên thành một cây tương đương với thời gian tối ưu nhất ( hoặc bộ nhớ thấp nhất)

Cuối cùng là execute !




### COns của index 
- **Extra space:** KHi xây thêm index thì phải có bộ nhớ để keep track các dữ liệu, nhưng đây là chi phí lề, không đáng kể do dữ liệu rẻ 
- **Index Creation:** Tốn chi phí khi ta phải tính toán dữ liệu và điền chỉ mục ( medium ), Thêm index mới ! 
- **Index maintenance** ( khi thay đổi dữ liệu index thì phải build lại cây index ) -> Không hợp cho các thuộc tính thay đổi nhiều. Đây là chi phí đánh đổi nhiều nhất khiến cho index mất giá trị và là cons nếu dùng sai 




CHỉ mục chỉ có ý nghĩa khi:
- Size của table và layout đủ lớn để query optimize có thật sự ý nghĩa !
- Data distribution ( dữ liệu tụ nhiều ở  đâu ? Để tìm kiếm ở đâu ?)
- SỐ lần Query vs Số lần update ! ( nếu query nhiều mà update ít => Indexes )


Physical design advisors

input: database statis tic và workload
Output: Recommened indexes

( đề cho dữ liệu thống kê và tần xuất khai thác dữ liệu, và ta người dùng  để thiết kế các cái index )


Trình thiết kế query optimizer

database statis tic
query or update 
indexes

=> Output ra estimated cost ( chi phí ước lượng tốt nhất ở thời điểm hiện tại !)

![[Mô hình physical design advisor.png]]

thì làm thế nào để thiết kế và đưa ra best execution time ??


nó sẽ thử các setup index khả thi với mỗi setup thì nó sẽ chạy các query hoặc là update ( không nhất thiết chạy trên database mả test thử )

Check xem thằng nào có cost tốt nhất ! Và output cái execution plan đó ra !

cú pháp tạo index:
- `create index indexname on T(a)` index trên 1 attribute
- `create index indexname on T(A1,A2,...,An)` index trên nhiều attribute
- `create unique index indexname on T(a)` cài index và thuộc tính unique lên trên một attribute, nếu có tuple khiến cho dữ liệu duplicate thì trả về lỗi !
- `drop index indexname` Xóa index


index là một trong cách chính để tăng tốc query
persistence và được lưu trữ với database
Và vấn đề của index khi  đưa vào implementation ( nhưng bài học thì tập trung nhiều vào người dùng/ ứng dụng hơn !)
## Transaction 

Cái này xuất hiện nhằm tránh trường hợp đang chuyển tiền thì cúp điện, mất kết nối 

nếu chỉ dùng để cập nhật xuông ( trừ tiền) mà bên kia cúp điện, không  cập nật thì sao ?


Cơ chế này giống tạo log  trên server ! KHi một thằng đã thực hiện thì nó ghi trước xuống nhật ký trước khi thực hiện lệnh ( write ahead login )

Khi ấy thì, sync giữa 2 thằng, và một thằng ghi rồi, mà chưa chuyển ( do gì gì đó ) thì sau recover, đọc log nó sẽ chuyển !


NÓi về cơ sở dự liệu, hay ho nhất ở transaction và indexes

### Concurrent database access

Lỡ trong trường hợp, database có nhiều người truy cập cùng một lúc thì sao ? 
Cùng select, cùng update và query ở cùng một thời điểm !


Thì nó sẽ xử lý dữ liệu như thế nào ?


Mục tiêu của concurrent:
- Chạy các lệnh sql theo tuần tự khiến cho nó như đang ở trong một môi trường isolation ! ( không có người nảo khác modify !)
  Nghĩa là, khi đang chạy thì lock database, không cho người khác làm chung !
  
- Tuy nhiên, cũng phải cho nhiều người làm cùng một lúc ! Concurrency, multi thread, concurrency, I/O asynchronous
	Nghãi là vẫn có cho phép người khác tạo request, có điều lock và chờ theo thứ tự ??


Chống được system failure !

Lỡ đang load 1 đống dữ liệu lên thì crash ? Hay là đang xử lý dữ liệu, thay đổi dữ liệu bảng thì cooked ?


Sử dụng transaction 

- Chạy như ở môi trường isolation
- Nếu hệ thống fail thì transaction phải thay đổi xong 100% hoặc là không thay đổi gì cả !
- Transaction chậy tự đồng khi sql statement được query
- Khi commit thì một transaction kết thúc và transaction mới bắt đầu 
- Transaction hiện tại cũng end khi database bị terminated
- Autocommit tự động cho các statement thành transaction !

![[Sơ đồ commit, transaction.png]]