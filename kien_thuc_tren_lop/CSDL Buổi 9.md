
Trong khi xử lý tính năng concurrency. Người ta có thể cho phép chạy song song nhau 

Nhưng bài toán đặt ra. Cho phép xử lý xong xong để tiết kiệm chi phí, tối ưu thời gian ở mức nào để đổi lại sự chính xác của dữ liệu ?


Có 3 lỗi xảy ra khi tuần tự và với 4 mức isolation có thể xử lý được 3 lỗi naỳ. Mỗi mức sẽ có đánh đổi !


### Các lỗi xảy ra
- DIrty reads:
	Xảy ra khi đọc một dữ liệu bẩn, (dirty read), đọc dữ liệu chưa được commit và vẫn đang được sửa
	Nguy hiểm khi commit bị hủy, roll back và dữ liệu ta đọc được là trash !
	
- Repeatable reads
	lỗi khi trogn khi ta đang đọc một thông tin được commit, và đọc lại lần nữa thì thấy khác

	Đây là lỗi missmatch khi có nhiều commit
- Phantom read
	Xảy ra khi ta query một bảng, và nhưng có commit chen giữa và xóa hoặc thêm dữ liệu trong bảng.

	KHiến cho hình thành các dòng ma ??



### Isolation levels

Xét về dữ liệu của ta. Hãy biết là chúng ta muốn đánh đổi hiệu năng concurrency với độ chính xác của dữ liệu là bao nhiêu ?

- READ UNCOMMITTED 
	Mức nhẹ nhất ! thiên full về concurrency, bỏ chính xác của độ thông tin
	Cho phép đọc cả dirty reads ! Nghĩa là dữ liệu có thể bị sai sau đó nếu có roll back uncommited 

	thường dùng cho việc tính avg ( do sai 1 vài count thì không ảnh hưởng tới một pool kết quả lớn lắm !)
- READ COMMITTED 
	Không được dirty read ! Chỉ đọc dữ liệu trước khi commit ( trước snapshot !)
	nghĩa là trong lúc A đang sửa dữ liệu mà chưa commit thì B đọc được bản cũ ở commit trước của dữ liệu này!


	Không đảm bảo serialize ! Những vẫn cho phép song song ! ( nhẹ nhàng hơn ! )

	Độ chính xác của kết quả, vẫn chưa chắc ! Vì khi commit thì dùng dữ liệu của ai ? 
	Và thằng nào đi trước, thằng nào đi sau ?  ( không isolation  )
- REPEATABLE READ 
	là thằng cấp độ cao nhất ! Thiên về độ chính xác của dữ liệu nhất và hạn chế concurrency nhất ! ( đã thỏa cả 2 mức trước )

	Thì cơ bản như thế này, nếu T1 thay đổi, T2 đọc thì nó phải đảm bảo, hoặc T2 đọc trước T1, hoặc đọc sau T1. No in between 

	1 dữ liệu mà đọc nhiều lần thì không được phép thay đổi dữ liệu 
	Vẫn không đảm bảo tính global serializability 

	Vẫn bị phantom tuples !
	Xảy ra, khi T2 có nhiều lệnh đọc, và nó được xếp trước hoặc sau T1. Nhưng thằng T1 nó thay đổi dữ liệu ( thêm hoặc xóa dữ liệu) khiến cho 2 kết quả của t2 trước và sau T1 bị missmatch !

- SERIALLIZE  
	KHông cho concurrecncy, bắt phải rời nhau tuyệt đối, thằng này xong thì mới tới thằng kia !


Bảng so sánh hiệu quả 

| **Mức thiết lập (Isolation Level)** | **Ngăn chặn Dirty Read** | **Ngăn chặn Non-repeatable Read** | **Ngăn chặn Phantom Read** | **Hiệu suất** |
| ----------------------------------- | ------------------------ | --------------------------------- | -------------------------- | ------------- |
| **Read Uncommitted**                | ❌ Không                  | ❌ Không                           | ❌ Không                    | Cao nhất      |
| **Read Committed**                  | ✅ Có                     | ❌ Không                           | ❌ Không                    | Cao           |
| **Repeatable Read**                 | ✅ Có                     | ✅ Có                              | ❌ Không                    | Trung bình    |
| **Serializable**                    | ✅ Có                     | ✅ Có                              | ✅ Có                       | Thấp nhất     |

Default nếu không set thì là serializable, tuy nhiên, đôi khi có một vài thằng database set là repeatable read  ( oracle và mysql )


> [!NOTE] Note ngoài lề
> Oracle là database ngon nhất thế giới, lâu đời nhất
> mysql là opensource ngon nhất hiện tại 



Và chúng ta có thể tối ưu thời gian bằng cách cho phép concurrency, bằng cách set các isolation level yếu hơn ( bảng so sánh ở trên )

Tuy nhiên, đây là trade up giữa consistency & accuracy của dữ liệu cho peformance !



### Read only transaction 
là transaction cho biết là chỉ đọc !

Nó hiểu rằng transaction này không làm thay đổi dữ liệu, nghĩa là mấy thg khác concurrency với thằng này thoải mái, do thằng này không modify dữ liệu mid run 

nghĩa là nếu cả 2 cùng đọc thì cứ concurrency thoải mái ! Trước sau không quan trọng




