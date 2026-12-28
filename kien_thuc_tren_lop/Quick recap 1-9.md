- [[#Các phép join|Các phép join]]
	- [[#Các phép join#1. The Core Join Types|1. The Core Join Types]]
	- [[#Các phép join#2. Decision Tree: Which Join Do I Need?|2. Decision Tree: Which Join Do I Need?]]
	- [[#Các phép join#3. MySQL Quirks to Remember|3. MySQL Quirks to Remember]]
	- [[#Các phép join#Video bài học|Video bài học]]
		- [[#Video bài học#Inner join|Inner join]]
		- [[#Video bài học#Natural join|Natural join]]
		- [[#Video bài học#Using|Using]]
	- [[#Các phép join#Outter join|Outter join]]
		- [[#Outter join#Left outter join|Left outter join]]
		- [[#Outter join#Right outer join|Right outer join]]
		- [[#Outter join#Full outer join|Full outer join]]
- [[#Aggregation functions|Aggregation functions]]
	- [[#Aggregation functions#min|min]]
	- [[#Aggregation functions#max|max]]
	- [[#Aggregation functions#sum|sum]]
	- [[#Aggregation functions#avg|avg]]
	- [[#Aggregation functions#count|count]]
	- [[#Aggregation functions#group by  `<column>`|group by  `<column>`]]
		- [[#group by  `<column>`#1. The `ONLY_FULL_GROUP_BY` Trap (Random Values)|1. The `ONLY_FULL_GROUP_BY` Trap (Random Values)]]
		- [[#group by  `<column>`#2. `WHERE` vs `HAVING` (Filtering at the Wrong Stage)|2. `WHERE` vs `HAVING` (Filtering at the Wrong Stage)]]
		- [[#group by  `<column>`#3. All `NULL`s Collapse into a Single Group|3. All `NULL`s Collapse into a Single Group]]
		- [[#group by  `<column>`#4. Cardinality Explosion (Grouping by Too Many Columns)|4. Cardinality Explosion (Grouping by Too Many Columns)]]
		- [[#group by  `<column>`#5. `COUNT(*)` vs `COUNT(column)` Inside Groups|5. `COUNT(*)` vs `COUNT(column)` Inside Groups]]
		- [[#group by  `<column>`#6. Aggregates Hide Information (The Detail Loss)|6. Aggregates Hide Information (The Detail Loss)]]
	- [[#Aggregation functions#having (condition)|having (condition)]]
- [[#Làm việc với NULL|Làm việc với NULL]]


Để xem giá trị ở các table thì ta ấn vô cái database rồi xem 
![[Pasted image 20260921203333.png]]

nếu chạy mà gặp lỗi no database selected thì chọn data base ở đây 
![[Quick recap 1-9.png]]



- `Distinct` ở select để loại bỏ các kết quả trùng lặp 
 ![[Pasted image 20260921203815.png]]
= là phép join ( ghép 2 cái bảng vào, ghép từng dòng ! )

- `order by < phần tử cần > desc(cao đến thấp)/asc(thấp đến cao)`
![[Pasted image 20260921204528.png]]

Cẩn thận lưu ý rằng, cái order by phải là một thuộc tính được select trong bảng 

- ` where <phần tử> like `wilcard`;
  ![[Pasted image 20260921204848.png]]
là cách để simple string matching với wildcard

- `*` để chọn hết ![[Pasted image 20260921205145.png]]

- Có thể sử dụng phép tính toán với tên cột và rename nó dưới dạng khác ( 2 ví dụ ở đây )
![[Pasted image 20260921205351.png]]

có thể rename để dễ refer 
![[Pasted image 20260921210202.png]]

`union` ở sql default là xóa dup ! Và xóa dup bằng cach1 nào ? Đó chính là sort lại rồi xóa adjacent giống nhau !

Thì union là lấy tất các kết quả !

nhưng mà hệ thống khác ngoài mysql và sql lite ra thì không biết ! ( can't be count on ! )g. Tốt hơn hết cứ order by là ok !


![[Pasted image 20260921210646.png]]
-`intersect` là lệnh lấy phép giao 
![[Quick recap 1-9-1.png]]
tất nhiên ta cũng có thể có thay thế bằng lệnh select với where bình thường 
![[Pasted image 20260921211624.png]]

vẫn bị dup do 1 thằng apply engineer và cs ở các trường khác nhau thì vẫn tính 
![[Pasted image 20260921211744.png]]

- Phép toán loại trừ ( except )
![[Pasted image 20260921211957.png]]
Ở đây ta thấy, đã loại trừ 103 do nó vừa có CS và enngineer ! 
Và noticable là cái thằng a có thể có ở cả 2 clause ! nghĩa là sao ? Nghĩa là 2 cái lệnh select này tách biệt nhau ở phần select, thằng select trên không phạm select dưới và không gây conflict gì cả !


- Sub query 
![[Pasted image 20260921213014.png]]

 như ta thấy, phần highlight trả về một cái danh sách sID
và kết quả của cả script trả về nhựng student có major là CS 

![[Pasted image 20260921213055.png]]

tất nhiên vẫn có work around 
![[Quick recap 1-9-3.png]]

Tuy nhiên, cái này nó nhiều hơn vì select như vầy, ta đang xét: Do ghép từng hàng với từng hàng. Ta sẻ có các kết  quả cùng là tên, cùng CS nhưng khác trường apply ! Còn khi chúng ta chạy cái lệnh ở trên nữa nó là chọn ra những cá nhân sẵn rồi !


> [!WARNING] DUplicate rất là quan trọng !
> Giá trị duplicate đôi khi là đúng vì nó thuộc 2 kết quả ( maybe name, ID) khác nhau ! Nên không phải lúc nào cũng tùy tiện mà dùng distinct được ! 
> 
> Xem 2 ảnh query ở dưới và kết quả của chúng để hiểu

![[Pasted image 20260921214015.png]]


![[Quick recap 1-9-4.png]]

=> Sub queries sẽ tiện hơn trong TH này !

Và cũng nhờ cơ chế subqueries này, ta đã có thể rebuild cái except ở trên với select from thông thường !![[Pasted image 20260921214435.png]]

`not <tên> in` hay `<tên> not in` là như nhau !


- Trong sub queries, chúng ta có thể refer tới biến bên ngoài ![[Pasted image 20260921215357.png]]
Tuy nhiên ta để ý trong sub queries phải có c1.cName != c2.cName  để tránh trường hợp nó query lại chính nó !

lưu ý là `<>` và `!=` là như nhau !

Còn nhiều cách chọn như 
`exist` (tồn tại)
`not exist` ( không tồn tại trong bảng )
`all` đúng với mọi giá trị trong bảng !
`any` đúng với ít nhất 1 giá trị trong bảng

đối với 1 vài DB khác không hỗ trợ `all`, `any` như là sqlite thì làm sao ? Sử dụng `exist` và `not exist` in fact, cần 2 thằng này là đủ rồi ! Vì chúng có thể tái tạo cả `any` và `all`

- Subqueries có the63 được viết ở trong câu lệnh from 
![[Pasted image 20260922080038.png]]
- Subqueries cũng có thể được viết ở dạng select 
	
> [!WARNING] Cẩn thận với subqueries trong select
> select chỉ được chọn duy nhất một cột ! nếu không sẽ báo lỗi ( scalar )
> 
> Và để giải thích logic luôn ! Ở from và where, ta coi sub queries là một cái bảng con để đối chiếu, so sánh hoặc là lấy giá trị. Còn ở select, ta coi subqueries là một cột mới có query riêng của chính nó !
> 
> Riêng thằng where thì khi dùng các toán tử `>` `<` `=` `>=` `<=` thì phải lưu ý sử dụng scalar ( 1 cột )



> [!NOTE] Tóm lại
> Ta có thể hiểu dễ dàng rằng sub queries là một queries con cho phép mình construct một cái bảng nhỏ như ý !


## Các phép join 

 ![[Pasted image 20260922081512.png]]


Plaintext

```
                          ┌───────────────────────────┐
                          │     SQL JOINS (MySQL)     │
                          └─────────────┬─────────────┘
                                        │
    ┌───────────────────┬───────────────┴───────────────┬───────────────────┐
    │                   │                               │                   │
    ▼                   ▼                               ▼                   ▼
[ INNER JOIN ]    [ OUTER JOINS ]               [ CROSS JOIN ]        [ SELF JOIN ]
Only matching     Keep unmatched rows           Cartesian product     Join a table
rows from both    from one or both sides        (All combinations)    to itself
tables                                          (N × M rows)
```

### 1. The Core Join Types

|**Join Type**|**What it returns**|**Syntax Example**|**Unmatched rows become...**|
|---|---|---|---|
|**`INNER JOIN`**|Only rows that match in **both** tables|`A INNER JOIN B ON A.id = B.a_id`|Dropped entirely|
|**`LEFT JOIN`**|**All** rows from A + matches from B|`A LEFT JOIN B ON A.id = B.a_id`|Filled with `NULL` for B's columns|
|**`RIGHT JOIN`**|**All** rows from B + matches from A|`A RIGHT JOIN B ON A.id = B.a_id`|Filled with `NULL` for A's columns|
|**`CROSS JOIN`**|Every row of A paired with every row of B|`A CROSS JOIN B`|N/A (no `ON` condition)|
|**`SELF JOIN`**|Compares rows inside the **same** table|`Emp e1 JOIN Emp e2 ON e1.mgr_id = e2.id`|Depends on `INNER` vs `LEFT`|

### 2. Decision Tree: Which Join Do I Need?

Plaintext

```
Do you need every row from the starting (first) table?
 ├── NO  ──> Do you only want rows that match both sides?
 │            └── YES ──> [ INNER JOIN ]
 │
 └── YES ──> Keep all rows from Table A, even if Table B has no match?
              └── YES ──> [ LEFT JOIN ]

Do you want every possible combination of rows (no matching key)?
 └── YES ──> [ CROSS JOIN ]

Are you comparing parent-child or hierarchy rows inside the exact same table?
 └── YES ──> [ SELF JOIN ] (Use two different aliases, e.g., A as t1 JOIN A as t2)
```

### 3. MySQL Quirks to Remember

- **No native `FULL OUTER JOIN`:** MySQL does not support `FULL OUTER JOIN`. To get all rows from both tables, emulate it using `UNION`:
    
      
    
    SQL
    
    ```
    SELECT * FROM A LEFT JOIN B ON A.id = B.a_id
    UNION
    SELECT * FROM A RIGHT JOIN B ON A.id = B.a_id;
    ```
    
- **Finding Missing / Anti-Matches:** To find records in A that **do not** exist in B, use `LEFT JOIN` + `WHERE ... IS NULL`:
    
      
    
    SQL
    
    ```
    SELECT A.* 
    FROM A 
    LEFT JOIN B ON A.id = B.a_id 
    WHERE B.a_id IS NULL;
    ```
    
- **`JOIN` vs `INNER JOIN`:** In MySQL, writing just `JOIN` or `CROSS JOIN` without an `ON` clause is syntactically equivalent. Writing `JOIN ... ON ...` defaults to an `INNER JOIN`.
    
      
    
- **Shortcut: `USING(col)`:** If the key column names match exactly in both tables, replace `ON A.id = B.id` with `USING (id)`.

### Video bài học
  - Select from where bình thường là cross product join
  - Inner join với điều kiện 
  - Natural join ( join bth nhưn eliminate phần tử trùng lặp )
  - Inner join using ( với attribute ) là inner join cho phép ta lựa các attribute đưa vào join
  - outer join ( left, right, full )

Nhưng chúng đều có thể construct bằng cách lệnh sql cơ bản! TUy nhiên, ta dùng chúng để tiện !


#### Inner join 
`inner join` hay viết tắt là `join` 

Ở hai ảnh dưới, ta thấy `where` là điều kiện, `on` cũng thế ! ( **nhưng khi join thì bắt buộc phải có điều kiện on !**)
![[Pasted image 20260922082625.png]]![[Quick recap 1-9-5.png]]

như ta có thể thấy ở đây, đây là hai phép join lồng nhau ( join 3 bảng )
![[Pasted image 20260922083519.png]]
Để ý kỹ trong subquery có join, ta bắt buộc phải thêm vào điều kiện `on` 


> [!BALLKNOWLEDGE] Có thể bạn không biết 
> Đổi order các phần tử query có thể tối ưu, rút gọn query !



#### Natural join 

là join tự nhiên, theo tự nhiên, ta chỉ quan tâm các kết quả có cùng tên ! Nghĩa là nó <mark style="background: #BBFABBA6;">tự động so giá trị, chỉ lấy thằng cùng ID, cùng tên và loại những thằng COLUMN duplicate !</mark>

![[Pasted image 20260922084416.png]]
ở đây, ta thấy không có lỗi ambigious column nữa ( nhập nhằng column, không biết của thằng nào !)

<mark style="background: #BBFABBA6;">Không khuyến khích bởi dev</mark>
#### Using 

using là câu lệnh cho sql biết là nên chọn những phần tử nào để so khớp ! (có thể chọn nhiều, phân cách bằng dấu phẩy )

Using an toàn hơn natural join vì natural join tự động khớp các thằng giống nhau trong khi using thì nó cho phép ta chọn những phần tử giống nhau 

![[Pasted image 20260922085239.png]]
ở đây, ta thấy nó y như là thằng natural join khi nãy

lưu ý rằng, đã `using()` rồi thì không được dùng `on` nữa ở `inner join` ! Khi này, muốn điều kiện gì thì ta cứ where !
![[Pasted image 20260922085519.png]]


### Outter join 

> [!WARNING] Lưu ý về tính chất giao hoán
> Outer joins are not associative because they **fabricate `NULL` values to preserve non-matching rows**, meaning the grouping order dictates _which_ table gets preserved and _when_ those `NULL`s are introduced. Because SQL treats `NULL = NULL` as unknown (false) rather than equal, changing the order of evaluation alters the data fed into subsequent join conditions, directly changing whether downstream rows match, get turned into `NULL`s, or disappear entirely.


#### Left outter join 
viết tắt là `left join` 

nó lấy tất cả giá trị của thằng bên trái và ghép với bảng bên phải !

Kể cả những giá trị mà bên trái có nhưng bên phải không có cái ghép tương ứng ( ví dụ có student chưa có record apply !) khi ấy, sẽ có giá trị null ( ở ảnh trong video, trống là null !)

![[Pasted image 20260922085727.png]]

![[Pasted image 20260922090401.png]]

tất nhiên, vẫn có thể combine với natural nhưng không khuyến khích !


![[Pasted image 20260922090603.png]]


#### Right outer join 
Như cái left ở trên, nhưng lần này, ta chọn bảng bên phải ( và tất nhiên, left outer join với vị trí hoán đổi cũng có thể xử lý right outer join )

![[Pasted image 20260922091324.png]]

#### Full outer join 

Chọn cả 2 bảng luôn !

tất nhiên, vẫn có thể represent lại chúng 

![[Pasted image 20260922091618.png]]


## Aggregation functions

### min 
### max 
### sum 
### avg
### count 
### group by  `<column>`
ok ! hiểu cơ bản group by ở đây làm gì !

Nó sẽ gom những thằng có chung một thuộc tính cột vào 1 section !

vậy thôi Giống cái layout của google   sheet 
mà 

Group 1 
 tên 1
 tên 2
 ...
mục đích để làm gì ?

Để tính hàm avg, sum, max,... cho từng group !
### having (condition)

Hiểu đơn giản nó như thế này:
`where` là điều kiện cho từng row, ta sẽ dùng để filter
`having` là điều kiện cho từng aggeration, sau khi đã group và tính toán. Thì having sẽ là filter để tìm ra các điều kiện !


### Cần lưu ý khi làm việc với group by và aggregation !  


lưu ý ! 
Here are the top traps and gotchas you need to stay alert for when using AGGREGATION !:

  

#### 1. The `ONLY_FULL_GROUP_BY` Trap (Random Values)

- **The Trap:** Selecting a column that is neither in the `GROUP BY` list nor wrapped in an aggregate function:
    
      
    
    SQL
    
    ```
    -- DANGEROUS / INVALID
    SELECT cName, major, COUNT(*)
    FROM Apply
    GROUP BY cName;
    ```
    
- **What happens:**
    
      
    - In strict SQL (standard MySQL 5.7+ / PostgreSQL / SQLite), this throws an error.
        
          
        
    - In older or non-strict MySQL modes, MySQL silently picks an arbitrary row's `major` to display alongside the count, which can lead to subtle data corruption in reports.
        
          
        
- **The Rule:** If it's in `SELECT`, it must either be in `GROUP BY` or wrapped in an aggregate function (`MAX()`, `MIN()`, `SUM()`, `GROUP_CONCAT()`).
    
      
    

#### 2. `WHERE` vs `HAVING` (Filtering at the Wrong Stage)

- **`WHERE`** filters individual rows **before** groups are created. It cannot see aggregate values.
    
      
    
- **`HAVING`** filters aggregated buckets **after** the group calculations finish.
    

- **The Bug:** Writing `WHERE COUNT(*) > 2` will crash with an invalid use of group function error. Use `HAVING COUNT(*) > 2`.
    
      
    
- **Performance Trap:** Putting a simple row filter like `HAVING state = 'CA'` works, but it's inefficient because the database groups everything first before throwing rows away. Keep standard filters in `WHERE`.
    
      
    

#### 3. All `NULL`s Collapse into a Single Group

- In standard SQL equality, `NULL = NULL` is unknown/false.
    
      
    
- **In `GROUP BY`, however, `NULL` values are treated as equal:** All rows with a `NULL` in the grouping column get grouped together into a single summary bucket.
    
      
    
- If a column has 100 rows with `NULL`, `GROUP BY col` produces one row with `col = NULL` and a `COUNT(*)` of 100.
    
      
    

#### 4. Cardinality Explosion (Grouping by Too Many Columns)

- When you group by multiple columns, SQL creates buckets for every unique combination:
    
      
    
    SQL
    
    ```
    GROUP BY cName, major, decision
    ```
    
- If you group by high-cardinality keys (like timestamps, auto-increment IDs, or full names), the data won't actually collapse—you end up with nearly as many buckets as you had raw rows, causing slow queries and high memory/temp disk usage.
    
      
    

#### 5. `COUNT(*)` vs `COUNT(column)` Inside Groups

- **`COUNT(*)`** counts the total rows assigned to that group, including rows that contain `NULL`s.
    
      
    
- **`COUNT(col)`** counts only rows in that group where `col` is **not `NULL`**.
    
      
    
- This matters significantly when grouping the result of a `LEFT JOIN`:
    
      
    
    SQL
    
    ```
    SELECT c.cName, COUNT(*) AS count_star, COUNT(a.sID) AS count_col
    FROM College c
    LEFT JOIN Apply a ON c.cName = a.cName
    GROUP BY c.cName;
    ```
    
    If a college has no applicants, `COUNT(*)` will output `1` (because the row from `College` exists with `NULL`s padded), whereas `COUNT(a.sID)` correctly outputs `0`.
    
      
    

#### 6. Aggregates Hide Information (The Detail Loss)

- Once you use `GROUP BY`, individual row context is gone. You cannot simultaneously show the overall college GPA alongside each individual applicant's name and test score in a single query level without joining back to the table or switching to **Window Functions** (`OVER (PARTITION BY ...)`).


## Làm việc với NULL

do null là giá trị không biết, thiếu, sao sao đó ! nó sẽ không được đưa vào so sánh mặc định trong where !


vậy cách nào để lấy null ?
- Một là cách lấy bằng so sánh `<cột> is null`
	![[Pasted image 20260922095821.png]]
- Hai là include phép or so sánh một cột không null của row có null ! 
	![[Pasted image 20260922095846.png]]
		Ở đây, ta có thể thấy, kevin có null là do ta đang so sánh or cái sizeHS. Và cái where như kia thì luôn true ! => chọn kevin 
		nó satisfy cái sizeHS chứ null không được tính ở GPA nha !

Cách để làm việc với NULL 


Tuy nhiên, null được include vào select 
![[Pasted image 20260922100216.png]]
nhưng không được include vào aggregation 

![[Pasted image 20260922100239.png]]

Ở trên, select 8 cái, nhưng lúc chạy query thì lại ra có 7 cái !

Điều này chứng minh là gì ? Phải cẩn thận với queries có gía trị null vì nó rất khó đoán !


## THay đổi schema

### Tạo bảng

```
create table <tên bảng>
{
<tên cột 1> <kiểu dữ liệu> [not null], 
<tên cột 1> <kiểu dữ liệu> [not null],
...
dòng cuối là khai báo khóa chính, khóa ngoại, ràng buộc,...
}
```

not null ở trên để đảm bảo giữ liệu không được null, này là optional
