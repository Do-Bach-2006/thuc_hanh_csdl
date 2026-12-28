
## Giới thiệu SQL 
- Bắt đầu đơn giản nhưng bây giờ được hỗ trợ toàn cầu và được sử dụng bởi nhiều database 
- Develop tính năng theo thời gian !
- Video học sẽ dùng SQL2  và SQL 3
- SQL có thể dùng nhiều cách:
	- promtp qua GUI ( dạy học để viết ngôn ngữ SQL)
	- Embed vào phần mềm ( phổ biến nhất )
- Rõ ràng và không cần phải sử dụng mệnh đề quan hệ !


các định nghĩa thường dùng 
### DDL ( data definition language)
- Tạo bảng
- Drop bảng

### DML ( data manipulation language )
#### Query: select 
![](Pasted%20image%2020260914212115.png)

Cách để đọc nó đúng đắn ! 


Nên băt đầu từ đâu ? với điều kiện  gì ? Và trình bày những kết quả gì ?
#### Modify 
-  Insert
- Delete
- Update



### Và các lệnh khác


## Những câu lệnh SQL cơ bản 

Demo trong bài học:

COllege ( **CName**, State, enrollment )
Student( **sID**, sName, GPA, sizeHS )
Apply( **sID, cName, major**, decision )

thêm keyword distinct sau select để loại bỏ các phần tử bị trùng ! Phân biệt bằng cú pháp: "<tên  bảng muốn lấy>.<thuộc tính>"

Cẩn thận khi lấy ra phần tử có ở 2 bảng ! Khi ấy, chúng ta dể bị trùng và phải xử lý bằng cách "<bảng chỉ định>.<phần tử lấy>"



Sắp xếp bằng lệnh `order by < phần tử > desc, enrollment` 

khi thêm desc thì nó xếp giảm dần, k thì mặc định là tăng dần 
ở đây đang là 2 cái mục tiêu để sort ! Đầu tiên là sort theo phần tử giảm dần ! Sau đó ! nếu cùng rank thì sort theo enrollment tăng dần !

`like` là toán tử string matching (wildcard pattern matching)

select `*` là chọn hết !

Có thể sử dụng phép toán với query !

( do có thêm as <tên> nên cột hiển thị ra tên, nếu không thì mặc định là phép toán !)

![](Pasted%20image%2020260915082403.png)



## Biến bảng và các phép toán tập hợp !



Có thể đăt tên bảng là gì đó để gọn mà refer 
 ở hình này, ta thấy student được sử dụng thay thế bằng s1, s2 ! 


![](Pasted%20image%2020260915084021.png)

ngoài ra, toán tử `<>` nghĩa là không phải ! ( khác, hay là not match )


phép toán `union` loại duplicate và auto sort !
Union all sẽ lấy hết và không sort ! Nên ta phải order by để lấy được !

Intersect là phép toán dùng để lấy giao giữa 2 table

![](Pasted%20image%2020260915103749.png)

Tuy nhiên, có một vài database server không hỗ trợ nó nên  ta  phải dùng alternative query !

![](Pasted%20image%2020260915104004.png)


Except là phép toán loại !

![](Pasted%20image%2020260915104344.png)

Lấy những thằng cóa CS và loại đi những thằng có EE


tất nhiên, vẫn có database không hỗ trợ và ta phải chạy alternative ! ( nhưng hiện tại học tới đây thì chưa thể làm được ! )

3. Cheat Sheet: MySQL & MariaDB Syntax

Because MySQL and MariaDB share almost identical syntax, you can use the exact same code for both.

🛠️ DDL (Data Definition Language)

_Used to build or change the structure of your database (Tables, Databases, Indexes)._

sql

```
-- 1. Create a new database
CREATE DATABASE company_db;

-- 2. Switch to the database (or select it in DBeaver's top toolbar)
USE company_db;

-- 3. Create a table
CREATE TABLE employees (
    id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    hire_date DATE,
    salary DECIMAL(10, 2)
);

-- 4. Alter a table (Add a column)
ALTER TABLE employees ADD COLUMN email VARCHAR(100);
```

Use code with caution.

📊 DML (Data Manipulation Language)

_Used to manage the actual data inside your structures (Rows, Records)._

sql

```
-- 1. Insert data (Create)
INSERT INTO employees (first_name, last_name, hire_date, salary, email)
VALUES ('Jane', 'Doe', '2026-01-15', 75000.00, 'jane.doe@example.com');

-- 2. Query data (Read)
SELECT * FROM employees WHERE salary >= 50000;

-- 3. Update data (Update)
UPDATE employees 
SET salary = 80000.00 
WHERE id = 1;

-- 4. Delete data (Delete)
DELETE FROM employees 
WHERE id = 1;
```

Use code with caution.

💡 Pro-Tip for DBeaver Beginners

Look at the **top toolbar** of your SQL Editor. You will see two dropdown menus. Ensure they show the correct **Connection** and **Active Schema/Database** before running DML queries, or you might accidentally run data commands against the wrong database!

Would you like help writing a **specific table schema** or a complex **JOIN query** for your project?

AI can make mistakes, so double-check responses

[[Quick recap 1-9]]