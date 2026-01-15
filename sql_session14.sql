create database using_transaction_cntt01;
use using_transaction_cntt01;
create table students(
	id int auto_increment primary key,
    full_name varchar(50),
    gender bit,
    birthday date,
    address varchar(200),
    class_name varchar(100)
);

-- cài đặt transaction trong 1 thủ tục
delimiter //
create procedure insert_with_transaction()
begin
	declare continue handler for sqlexception
    begin
		rollback;
	end;    
  
    start transaction;    
    insert into students(full_name,gender,birthday,address,class_name) values
    ('Nguyễn Tuấn Anh',1,'2005-12-21','Hà Nội','CNTT01');
    insert into students(full_name,gender,birthday,address,class_name) values
    ('Lê Thuý Hiền',0,'2005-03-05','Phú Thọ','CNTT01');
    insert into students(full_name,gender,birthday,address,class_name) values
    ('Trần Đăng Quang',1,'2005-13-45','Ninh Bình','CNTT01');
    commit;
end //
delimiter ;

-- test
call insert_with_transaction();

select * from students;

-- Cài đặt lại thủ tục có sử dụng transaciton nhưng các hành động đúng hết
delimiter //
create procedure insert_with_transaction_success()
begin
	declare continue handler for sqlexception
    begin
		rollback;
	end;    
  
    start transaction;    
    insert into students(full_name,gender,birthday,address,class_name) values
    ('Nguyễn Tuấn Anh',1,'2005-12-21','Hà Nội','CNTT01');
    insert into students(full_name,gender,birthday,address,class_name) values
    ('Lê Thuý Hiền',0,'2005-03-05','Phú Thọ','CNTT01');
    insert into students(full_name,gender,birthday,address,class_name) values
    ('Trần Đăng Quang',1,'2005-11-25','Ninh Bình','CNTT01');
    commit;    
end //
delimiter ;

-- test
call insert_with_transaction_success();

select * from students;


-- [Bài tập 1] Quản lý chuyển tiền giữa các tài khoản 
create table accounts(
	account_id int auto_increment primary key,
    account_name varchar(50),
    balance decimal(10,2)
);

insert into accounts (account_name, balance) values 
('Nguyễn Văn An', 1000.00),
('Trần Thị Bảy', 500.00);

-- Thủ tục chuyển khoản có sử dụng giao dịch
delimiter //
create procedure transfer_money(
	from_account int,
    to_account  int,
    amount  decimal(10,2)
)
begin
	declare from_account_check int;
    declare to_account_check int;
    declare balance_check int;    
	-- declare continue handler for sqlexception
--     begin		
-- 		 rollback;    
-- 	end;
    
    select balance into balance_check from accounts where account_id = from_account;
    select account_id into from_account_check from accounts where account_id = from_account;
    select account_id into to_account_check from accounts where account_id = to_account;
	
    -- check xem số tài khoản chuyển có tồn tại hay không?
    if from_account_check is null then
		signal sqlstate '45000' set message_text='Tài khoản chuyển không tồn tại!';
    end if;
    -- check số tài khoản nhận có tồn tại hay không?
    if to_account_check is null then
		signal sqlstate '45000' set message_text='Tài khoản nhận không tồn tại!';
    end if;
    -- check số dư xem có đủ hay không?
    if balance_check<amount then
		signal sqlstate '45000' set message_text='Số dư trong tài khoản chuyển không đủ';
        rollback;
    end if;
    
	start transaction;   
    update account set balance = balance - amount where account_id = from_account;
    update account set balance = balance + amount where account_id = to_account;
    commit;
	select 'Chuyển tiền thành công' as 'Kết quả';
end //
delimiter ;

-- test
call transfer_money(1,2,2000);

call transfer_money(10,2,2000);

call transfer_money(1,20,2000);

select * from accounts;


select * from accounts where account_id = 1 and balance>2000;

-- [Bài tập 2] Xử lý đặt hàng và cập nhật tồn kho
create table products(
	product_id int auto_increment primary key,
    product_name varchar(50),
    price decimal(10,2) check(price>=0),
    stock int check (stock>=0)
);

create table orders(
	order_id int auto_increment primary key,
    product_id int references product(product_id),
    quantity int check(quantity>0),
    total_price decimal(10,2) check(total_price>0)
);

insert into products (product_name, price, stock) values
('Laptop Dell', 1500.00, 10),
('iPhone 13', 1200.00, 8),
('Samsung TV', 800.00, 5),
('AirPods Pro', 250.00, 20),
('MacBook Air', 1300.00, 7);

-- cài đặt store procedure
delimiter //
create procedure proc_order(
	p_product_id  int,
    p_quantity  int
)
begin
	declare stock_check int;
    declare buy_price decimal(10,2);
    declare product_id_check int;
    
    select stock into stock_check from products where product_id = p_product_id;
    select price into buy_price from products where product_id = p_product_id;
    select product_id into product_id_check from products where product_id = p_product_id;
    
    if stock_check<p_quantity then
		signal sqlstate '45000' set message_text='Số lượng tồn kho không đủ!';
    end if;
    
    if product_id_check is null then
		signal sqlstate '45000' set message_text='Mã sản phẩm mua không tồn tại!';
    end if;
    
    start transaction;
    -- Thêm dl vào orders
    insert into orders(product_id,quantity,total_price) values
    (p_product_id,p_quantity,p_quantity*buy_price);
    -- Cập nhật lại số lượng
    update products set stock = stock - p_quantity where product_id = p_product_id;
    commit;
    select 'Đặt hàng thành công!' as 'Kết quả';
end //
delimiter ;

-- test
call proc_order(10,5);
call proc_order(1,500);
call proc_order(1,3);

select * from products;

-- DEMO BÀI THỰC HÀNH
-- 1. Tạo bảng Users (Người dùng)

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    total_posts INT DEFAULT 0
);

 

-- 2. Tạo bảng Posts (Bài viết)
CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    content TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)

);

-- 3. Tạo dữ liệu mẫu
INSERT INTO users (username, total_posts) VALUES ('nguyen_van_a', 0);
INSERT INTO users (username, total_posts) VALUES ('le_thi_b', 0);

-- sp_create_post
delimiter //
create procedure sp_create_post(
	p_user_id int,
    p_content  text
)
begin
	declare user_id_check int;
    declare username varchar(50);
    
    select user_id into user_id from users where user_id = p_user_id ;
    select user_name into username from users where user_id = p_user_id ;
    
	if p_content is null or p_content = ' ' or length(p_content)=0 then
		signal sqlstate '45000' set message_text = 'Nội dung bài viết không được để trống';
    end if;
    
    if user_id_check is null then
		signal sqlstate '45000' set message_text = 'Mã người viết bài không tồn tại!';
    end if;
    
    start transaction;
		insert into posts(user_id,content) values (p_user_id,p_content);
        update users set total_posts = total_posts + 1 where user_id = p_user_id;
    commit;
    select concat(username,' đăng bài thành công!') as 'Kết quả';
end //
delimiter ;

-- test
call sp_create_post(10,'Bài đăng của ông Nguyễn Văn A');
call sp_create_post(10,' ');
call sp_create_post(1,'Bài đăng của ông Nguyễn Văn A');

select * from posts;
select * from users;


