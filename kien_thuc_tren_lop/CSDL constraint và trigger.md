- [[#Constraints|Constraints]]
	- [[#Constraints#MySQL Syntax Example|MySQL Syntax Example]]
	- [[#Constraints#Quick Rules to Remember|Quick Rules to Remember]]
- [[#Trigger|Trigger]]
	- [[#Trigger#Demo trigger 1|Demo trigger 1]]
		- [[#Demo trigger 1#Trigger cơ bản|Trigger cơ bản]]
		- [[#Demo trigger 1#Xóa lan truyền|Xóa lan truyền]]
		- [[#Demo trigger 1#reference integrity|reference integrity]]
		- [[#Demo trigger 1#Key integrity|Key integrity]]
		- [[#Demo trigger 1#Specific case trigger|Specific case trigger]]
		- [[#Demo trigger 1#Trigger before|Trigger before]]
		- [[#Demo trigger 1#Trigger phức tạp|Trigger phức tạp]]
	- [[#Trigger#trigger  demo 2|trigger  demo 2]]
		- [[#trigger  demo 2#Self called trigger|Self called trigger]]
		- [[#trigger  demo 2#Chaining trigger|Chaining trigger]]
		- [[#trigger  demo 2#Conflict thứ tự thực thi|Conflict thứ tự thực thi]]
		- [[#trigger  demo 2#Thứ tự thực hiện và immediate effect|Thứ tự thực hiện và immediate effect]]



## Constraints

Integrity constraints: Static check, để đặt các restriction trên các thông tin được phép nhập vào ( mức restriction cao hơn cái cấu trúc và types của bảng )

Tại  sao lại có nó ?
- Tránh data entry error ( insert) khi nhập vào thì đảm bảo trong range cho phép
- Correctness criteria: (updates) khi cập nhật thì thông tin vẫn phải chính xác
- Enforce consistency: Đảm bảo tính vẹn toàn giửa các bảng
- Tell system about data: Để query, xử lý tốt hơn 

Phân loại constraints
- Non null ( k hông thể null)
- Key ( khóa, duy nhất ), có thêm primary key thì không null
- Lưu ý rằng database có thể cho phép các giá trị null trong unique và sẽ không so ánh chúng !
- Referential integrity  ( tính vẹn toàn khi reference)
- Attribute -  based ( constrains của 1 cột, thống nhất 1 cột của các dòng  )
![[screenshot_2026-11-17_09-46-43.png]]


> [!NOTE] Lưu ý về check trong mysql thời điểm có videoi
> Nó không enforce. Nhưng ở  My SQL 8.0.16 trở lên là có rồi !

- Tuple Based ( constraints của 1 dòng, thống nhất các cột của 1 dòng  )
- General  assertion ( common assertion, sử dụng sql để thực hiện constrains lên csdl, bảng, hàng cột) ( không có database nào cho phép ta viết cái query trong check cả ! Nên solution phải là trigger !)


Một chút về referential integrity:
- Đảm bảo tính vẹn toàn khi tham chiếu !
- Những giá trị tham chiếu phải hợp lệ giữa các bảng 
- Foreign key là khóa được ta tham khảo đến ! Bảng cha là gốc, bảng con  reference đến bảng cha, và foreign key là ở bảng con 

Các thông số 
When two attributes are linked via a `FOREIGN KEY` (Referential Integrity) in [Ràng buộc tham chiếu](http://www.youtube.com/watch?v=XQqOOBne164), changes to the **child (referencing) table** (`INSERT`/`UPDATE`) are always rejected if the new value doesn't exist in the parent table [[06:04](https://www.youtube.com/watch?v=XQqOOBne164&t=364)].

  

However, when you **`DELETE`** or **`UPDATE`** a row in the **parent (referenced) table**, you can configure how the database automatically handles linked rows in the child table using `ON DELETE` and `ON UPDATE` actions [[06:26](https://www.youtube.com/watch?v=XQqOOBne164&t=386)]:

  

|**Action**|**Trigger**|**What It Does to Linked Child Rows**|**Common Use Case**|
|---|---|---|---|
|**`RESTRICT`** _(or `NO ACTION`)_|`ON DELETE` / `ON UPDATE`|**Blocks the change** and throws an error if any child rows still reference that parent value [[07:11](https://www.youtube.com/watch?v=XQqOOBne164&t=431)]. _(Default behavior in MySQL)._|Preventing accidental deletion of a parent record (e.g., blocking deletion of a `Student` who still has `Apply` records).|
|**`CASCADE`**|`ON DELETE`|**Deletes** all child rows that reference the deleted parent row (can chain across multiple tables) [[08:20](https://www.youtube.com/watch?v=XQqOOBne164&t=500)].|Dependent records that shouldn't exist alone (e.g., deleting a `College` removes all applications to it).|
|**`CASCADE`**|`ON UPDATE`|**Updates** the foreign key value in all matching child rows to match the new parent value [[09:49](https://www.youtube.com/watch?v=XQqOOBne164&t=589)].|When a parent's primary key changes (e.g., renaming `'Berkeley'` to `'Berserk'` updates every application automatically) [[17:15](https://www.youtube.com/watch?v=XQqOOBne164&t=1035)].|
|**`SET NULL`**|`ON DELETE` / `ON UPDATE`|**Sets the foreign key column to `NULL`** in matching child rows [[07:31](https://www.youtube.com/watch?v=XQqOOBne164&t=451)] _(requires the child column to allow `NULL`)_.|Keeping historical child records even after the parent is removed (e.g., keeping an application record after a `Student` is deleted) [[14:48](https://www.youtube.com/watch?v=XQqOOBne164&t=888)].|
|**`SET DEFAULT`**|`ON DELETE` / `ON UPDATE`|Resets the foreign key column to its predefined `DEFAULT` value _(part of the SQL standard, though MySQL's InnoDB engine rejects it)_.|Reassigning orphaned records to a fallback category or placeholder ID.|

### MySQL Syntax Example

You attach these rules directly to the `FOREIGN KEY` definition when creating or altering the child table [[14:34](https://www.youtube.com/watch?v=XQqOOBne164&t=874)]:

  

SQL

```
CREATE TABLE Apply (
    sID INT,
    cName VARCHAR(100),
    major VARCHAR(100),
    decision VARCHAR(10),

    -- If a Student is deleted, keep the application row but set sID to NULL.
    -- If sID is updated, block it (RESTRICT is implied when ON UPDATE is omitted).
    FOREIGN KEY (sID) REFERENCES Student(sID)
        ON DELETE SET NULL
        ON UPDATE RESTRICT,

    -- If a College name changes, automatically rename it in Apply.
    -- If someone tries to delete a College with active applications, block it.
    FOREIGN KEY (cName) REFERENCES College(cName)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);
```

### Quick Rules to Remember

- **`RESTRICT` vs. `NO ACTION`:** In MySQL, these two keywords are identical—both check the constraint immediately and reject the query if a violation occurs.
    
      
    
- **Dropping Tables:** Even with `CASCADE` enabled, you cannot `DROP TABLE` on a parent table while a child table still has a `FOREIGN KEY` pointing to it; you must drop the child table (or the foreign key constraint) first [[14:05](https://www.youtube.com/watch?v=XQqOOBne164&t=845)].
	Nghỉa là, một khi reference thì không drop dược ! SOlution là drop từ dependecies lên gốc, 2 là drop foreign key, drop reference trước khi drop gốc !

Một vài suy nghĩ & note:
- Restrict là keyword dùng để ngăn chặn không cho thây đổi làm vi phạm cái ràng buộc integrity constraints
- Set null là chỉnh giá trị của con khi bố bị xóa
- Cascade: Cha bị xóa thì xóa luôn con 

Không có giá trị ở khóa ngoại vẫn ok, nhưng nếu có giá trị ở khóa ngoại, mà không có giá trị ở khóa chính thì không ok !

Nếu khóa chính có 2 thuộc tính kết hợp tạo thành thì ở khóa ngoại 2 thuộc tính ấy cũng phải reference combination như cách ở bảng khóa chính có !

VD: a x c , b x c có ở bảng khóa chính
thì a x c, b x c valid ở bảng khóa phụ, a x b thì không !


Lưu ý: cascade khá nguy hiểm !
Khi ta xóa 1 dòng khóa chính thì nó cuốn theo 1 dòng khóa phụ bị xóa, mà dòng khóa phụ ấy cũng bất ngờ xóa 1 dòng khóa phụ khác !.... Dẫn đến 1 chain nguy hiểm ! Mất rất nhiều dữ liệu!
( nếu chưa commit thì còn cứu đươc, nếu đã commit thì thua !)

Khi đang reference mà drop một cách sai thì cũng dẫn đến nguy hiểm !
Khai báo: ( declaration ), 1 lần duy nhất 
- KHai báo ngay khi tạo schema cho bảng  ( check sau khi bulk loading !)
- Thay đởi sau: Check ở DB  hiện tại, ngay sau khi cái constraints này khai báo 


Referencingg có 4 biến, 
cấp độ dòng old/new row

table cũng old/new 

Insert là dòng định thêm vô, ở new, nếu trigger delete, thì dòng định xóa đi là old.


Vậy ở ngữ cảnh này: New table là các dòng định thêm vào, và old table là các dòng định xóa đi

vậy nếu xóa 4, thêm 3 thì sẽ có 3 new và 4 old !
`
Enforce: ( enforce )
- Nếu tất cả dữ liệu trên database đều phải được constrains ! => tất cả modification đều phải check constraints
	- Thứ tự có thể quan trọng ! - 111 cho các SID không gây lỗi do 1 thằng thay đổi trước, thagn82 kia không nhưng + 111 thì có thể, do khi thằng đầu thay đổi, thằng sau tạo lỗi ! 
	
- Chỉ check các modify có liên quan tới constraints
- Constrains trì hoản ( deferred constraints checking ) đôi khi có các sửa đổi vi phạm, nhưng sau khi thành công thì nó sẽ trở nên valid ! ( solution: check trên transaction )
	- Thường thì nó không báo lỗi khi có dữ liệu sai constraints nhập vào !
	- Chỉ khi commit mới check ! 
## Trigger 
Dynamic concept hơn là constraints ! Vì constraints bị động khi có người thay đổi, trigger cho phép kiểm tra điều kiện rồi thực hiện hành động nào đó khi có sự kiện diện ra

Event -> điều kiện -> action rules 


> [!NOTE] thông thường
> Logic trigger ở ngoài thường rất đơn giản, không rắc rối ! Nếu ta làm rắc rối thì sẽ có nhiều case xảy ra => ưu tiên xử lý logic ở code !




Ví dụ: 
Nếu enrollment > 35,000 => reject tất cả các enrollment 

Insert application với GPA > 3.95 => Accept ngay lập tức 


Tại sao sử dụng ?

- Cho phép di chuyển logic từ apps vào dbms ! (mang hệ thống giám sát vào, cho cơ chế if else !)
- Để check constraints ! ( vì không phải event nào cũng nên check constrains) ( tính biểu đạt,  expressive)
	Có thể có logic để sửa chửa ! ( constraints chỉ báo, trigger có thể execute code để sửa !)
 sẽ khác nhau  khi cài đặt giữa các ngôn ngữ sql 

Trong sqllite thì chỉ có trigger cấp độ dòng !



![[screenshot_2026-12-01_09-36-41.png]]

Trigger chạy khi mà avg V của cả bảng T thua avg V của 1 bảng tập hợp các dòng mới thêm vào !

Không có cách nào khác tương đương nếu ta bỏ for each row ! 

Nghĩa là như thế này:

với mỗi dòng mới thêm vào, nếu when thỏa thì dòng mới đó có V += 10

sau đó tiếp tục xử lý với dòng thêm vào mới 
ta cứ cộng từ từ cho tới khi hết dòng thêm vào hoặc là when hết thỏa !


Và ! thay insert bằng update là ra recursion trigger !


vậy, nondeterministic final state nghỉa là  sao ? Nghải là ta không biết, thằng V nào trong các dòng thêm mới sẽ được += 10 !

Do thứ tự bốc là không xác định ! ( tùy vào csdl xác định lúc bốc for each row )


### Demo trigger 1 


so sánh giửa các phiên bản 

![[screenshot_2026-12-01_09-49-38.png]]

immediate là xya3 ra  là chạy luôn, không phải đợi gom lại rồi mới chạy !


- **PostgreSQL:** Đầy đủ chuẩn nhất (có cả `Row/Statement-level` và `Old/New Table`), nhưng cú pháp rườm rà vì phải tách riêng Function và Trigger.
    
- **SQLite:** Siêu tối giản — chỉ hỗ trợ từng dòng (`Row-level`), không có bảng tạm `Old/New Table`. Immediate effect
    
- **MySQL:** Chỉ có `Row-level`, không có `Old/New Table`, cấm trigger tự sửa chính bảng đó, nhưng **đã cho phép nhiều trigger trên cùng một sự kiện** (điểm duy nhất slide cũ đã lỗi thời). Immediate effect


Ta demo với sql lite,

khi ấy có các limit sau :


![[screenshot_2026-12-01_09-53-48.png]]

nghĩa là, sqlite sẽ không co1keyword referencing và old,. new thì hiểu là old new row ( do không có table )

cái action sẽ ở trong 1 khối begin - end


#### Trigger cơ bản

![[screenshot_2026-12-01_09-57-46.png]]

với mỗi dòng mới thêm  ở student, nếu GPA khoảng (3.3,3.6] thì automate cho apply vào standford và MIT  ( New & Old là tự hiểu là row ! không cần for do không support table)


#### Xóa lan truyền 


![[screenshot_2026-12-01_10-01-11.png]]


Sau khi xóa các học sinh ở student, lấy từng row, và xóa sid ở apply luôn !

#### reference integrity 

![[screenshot_2026-12-01_10-04-49.png]]

Khi có update Cname ở college thì cũng phai3 update college name ở các bảng apply 
Việc có thêm cName ở đây cho biết rằng trigger khỉ chạy khi mà cName bị sửa !

#### Key integrity 

![[screenshot_2026-12-01_10-07-31.png]]

khi có insert mới vào college, nếu mà  * cName cũ == cName mới thì ignore 
(do cần đảm bảo cName là duy nhất, key!)

![[screenshot_2026-12-01_10-09-07.png]]

Cái nảy thì đảm bảo là key constraints khi mà có update !
raise(ignore) trong sql lite là ignore lệnh insert/ update !

và khi ta update, insert như thế này, cái lệnh reference integrity ở trên cũng sẽ kích hoạt, đảm bảo tính nhất quán dữ liệu reference 

#### Specific case trigger

![[screenshot_2026-12-01_10-11-36.png]]


Thay đổi tên đại học bằng -Done khi co1 số lượng apply > 10  !

setup scenarios:
- Sử dụng các trigger trước, khi có hs thêm vào = tự thêm apply 


![[screenshot_2026-12-01_10-18-46.png]]

tuy nhiên ! sau khi một vài người mới được thêm vào và tên đổi lại done, các lại có số học sinh tên là MIT lại ?


Ví trigger trên chỉ đếm số hs MIT !

Nên khi MIT > 10, MIT thành MIT-Done

lúc này count MIT lại bằng = và 10 insert  MIT sau sẽ không có chữ DONE, cho tới khi đủ 10 thì lại -Done !

=> insert phải là bội của 10, nếu k thì sẽ có mấy thg lẻ MIT  

#### Trigger before

![[screenshot_2026-12-01_10-25-09.png]]

Trước khi chạy,  insert thì check xem có size trong rnge đk không

Nghỉa là chỉ lấy thằng có sizeHS  từ `[100,5000]`
nếu có thì bo3 qua !

nhưng mà hay ở đây nè


nó chén trước, rồi mới ktra trigger !

Nghĩa là tuy  ngoài đk, cái dữ liệu có thể được chèn vào, kích hoạt trigger  thêm apply rồi bị trigger ignore xóa !

khiến cho ta có thể gặp lỗi không biết ở đâu ! 

#### Trigger phức tạp 

lệnh chạy auto accept

nếu tự động đạt đk thì tự động update decision = Y luôn 
![[screenshot_2026-12-01_10-30-52.png]]




Khi có 1 enrollment update và thay đổ i pở bảng college khiến cho 

Old enrollmen > 160000 ( old  enroll ment trước phải đảm bảo luôn <- 160000)

thì tự  xóa mấy thằng apply EE và tự động doi6993 apply decision từ Y thành U 



![[screenshot_2026-12-01_10-32-21.png]]


### trigger  demo 2

#### Self called trigger

![[screenshot_2026-12-01_10-43-29.png]]

Trigger tự gọi chính nó ( khi có insert thì tự insert thêm cái dữ liệu mới) dẫn đến recursion ! 

![[screenshot_2026-12-01_10-45-28.png]]kết quả không như dự đoán, do sql lite default không cho triggerchạy nhiều lần trong 1 phiên trigger

đổi lại 

`pragma recursive_triggers = onp;` sẽ cho phép trigger vô hạn ( cực k ỳ  nguy hiểm !)

![[screenshot_2026-12-01_10-47-45.png]]

cho đk và test thử insert 1 dòng

chạy ![[screenshot_2026-12-01_10-48-03.png]]và thấy insert 10- dòng cho oti671 hkhi when hết tác dụng !

#### Chaining trigger 

![[screenshot_2026-12-01_10-48-25.png]]
![[screenshot_2026-12-01_10-50-12.png]]

T1 trigger thêm T2 trigger thêm T3 lại trigger thêm T1, khi này, thì phải có đk ở Trigger 3 để tránh bị lặp vô hạn !

![[screenshot_2026-12-01_10-51-28.png]]

khi đủ 100 thì dừng T3 => dừng T1 => dừng T2 

#### Conflict thứ tự thực thi 

![[screenshot_2026-12-01_10-52-12.png]]

Có 2 trigger trên cùng một update 
khi R1 chạy trước thì nó sẽ set A = 2 khiến cho R2 cũng chạy

nhưng nếu R2 chạy trước thì chưa chắc A = 2 ở insert củ T1 nên chưa chăc nó sẽ chạy ! và R1 chạy set A = 2

![[screenshot_2026-12-01_10-53-41.png]]

chạy thử và thấy R2 chạy trước

đổi lại thứ tự code

![[screenshot_2026-12-01_10-54-22.png]]

![[screenshot_2026-12-01_10-54-48.png]]

lần này R1 chạy trước,kéo theo R2 và kq là 3 



> [!NOTE] Trigger trong sql lite
> Nếu có cùng một trrigger, thì thằng nào được define sau cùng sẽ là thằng chạy đầu tiên !

#### Thứ tự thực hiện và immediate effect

![[screenshot_2026-12-01_10-58-31.png]]

![[screenshot_2026-12-01_10-59-18.png]]

insert 0 vào 1

Ta thấy T1 sẽ có 0, T2 cũng chỉ 1, nhưng T3 là 2 và 1 
![[screenshot_2026-12-01_11-00-08.png]]

cho thấy trigger ở R2 chạy trước insert ở R1

![[screenshot_2026-12-01_11-00-25.png]]


t 4 lại lạ lone nữa, 3,2,3 cho thấy là insert trong trigger cuối sẽ được vô trước khi insert ở trigger đầu ( nếu nó ở lượt dưới ! ) 


Check cái insert này 

ta expect là sau khi insert hết mới check và insert avg


![[screenshot_2026-12-01_11-01-27.png]]

![[screenshot_2026-12-01_11-05-07.png]]

t1 sẽ có 4 số 2 được thêm mới

![[screenshot_2026-12-01_11-05-17.png]]

và với mỗi số 2 insert ấy thì nó tính avg rồi bỏ vào cái table 2 => 4 avg !

![[screenshot_2026-12-01_11-05-31.png]]

