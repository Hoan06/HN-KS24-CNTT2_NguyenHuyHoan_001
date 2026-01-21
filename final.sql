create database project_final;

use project_final;

drop table delivery_log;
drop table delivery_orders;
drop table vehicle_details;
drop table shipments;
drop table shippers;

-- Tạo bảng 

-- PHẦN 1: THIẾT KẾ CSDL & CHÈN DỮ LIỆU

-- Lưu thông tin shipper
create table shippers(
	shipper_id int primary key auto_increment,
    shipper_name varchar(100) not null,
    phone varchar(15) unique,
    driver_type varchar(10) not null,
    rating_score float default 5.0
);

-- Lưu thông tin chi tiết phương tiện
create table vehicle_details(
	vehicle_details_id int primary key auto_increment,
    shipper_id int,
    plate_number varchar(100) unique,
    vehicle_type enum('Tải' , 'Xe máy' , 'Container'),
    max_payload int,
    foreign key(shipper_id) references shippers(shipper_id),
    check(max_payload > 0)
);

-- Lưu thông tin các lô hàng
create table shipments(
	shipment_id int primary key auto_increment,
    commodity_name varchar(255),
    actual_weight float,
    price int,
    status enum('In Transit' , 'Delivered' , 'Returned'),
    check(actual_weight > 0)
);

-- Lưu thông tin phiếu điều phối
create table delivery_orders(
	delivery_order_id int primary key auto_increment,
    shipment_id int,
    shipper_id int,
    coordination_time datetime default now(),
    shipping_fee decimal(10,2),
    status_delivery enum('Pending' , 'Processing' , 'Finished'),
    foreign key(shipment_id) references shipments(shipment_id),
    foreign key(shipper_id) references shippers(shipper_id)
);

-- Lưu thông tin lịch sử di chuyển
create table delivery_log(
	delivery_log_id int primary key auto_increment,
    delivery_order_id int,
    position_now varchar(255),
    recording_time datetime,
    note varchar(100),
    foreign key(delivery_order_id) references delivery_orders(delivery_order_id)
);


-- Chèn dữ liệu mẫu vào các bảng
insert into shippers(shipper_name,phone,driver_type,rating_score) values
('Nguyen Van An' , '0901234567' , 'C' , 4.8),
('Tran Thi Binh' , '0912345678' , 'A2' , 5.0),
('Le Hoang Nam' , '0983456789' , 'FC' , 4.2),
('Pham Minh Duc' , '0354567890' , 'B2' , 4.9),
('Hoang Quoc Viet' , '0775678901' , 'C' , 4.7);

insert into vehicle_details(shipper_id,plate_number,vehicle_type,max_payload) values
(1 , '29C-123.45' , 'Tải' , 3500),
(2 , '59A-888.88' , 'Xe máy' , 500),
(3 , '15R-999.99' , 'Container' , 32000),
(4 , '30F-111.22' , 'Tải' , 1500),
(5 , '43C-444.55' , 'Tải' , 5000);

insert into shipments(commodity_name,actual_weight,price,status) values
('Smart TV Samsung 55 inch' , 25.5 , 15000000 , 'In Transit'),
('Laptop Dell XPS' , 2.0 , 35000000 , 'Delivered'),
('Máy nén khí công nghiệp' , 450.0 , 120000000 , 'In Transit'),
('Thùng trái cây nhập khẩu' , 15.0 , 2500000 , 'Returned'),
('Máy giặt LG Inverter' , 70.0 , 9500000 , 'In Transit');

insert into delivery_orders(shipment_id,shipper_id,coordination_time,shipping_fee,status_delivery) values
(1,1,'2024-05-20 08:00:00',2000000,'Processing'),
(2,2,'2024-05-20 09:30:00',3500000,'Finished'),
(3,3,'2024-05-20 10:15:00',2500000,'Processing'),
(4,5,'2024-05-21 07:00:00',1500000,'Finished'),
(5,4,'2024-05-21 08:45:00',2500000,'Pending');

insert into delivery_log(delivery_order_id,position_now,recording_time,note) values
(1,'Kho tổng (Hà Nội)' , '2021-05-15 08:15:00' , 'Rời kho'),
(1,'Trạm thu phí Phủ Lý' , '2021-05-17 10:00:00' , 'Đang giao'),
(2,'Quận 1, TP.HCM' , '2024-05-19 10:30:00' , 'Đã đến điểm đích'),
(3,'Cảng Hải Phòng' , '2024-05-20 11:00:00' , 'Rời kho'),
(4,'Kho hoàn hàng (Đà Nẵng)' , '2024-05-21 14:00:00' , 'Đã nhập kho trả hàng');


-- a. Viết câu lệnh tăng phí vận chuyển thêm 10% 
-- cho tất cả các phiếu điều phối có trạng thái 'Finished' và có trọng lượng hàng hóa lớn hơn 100kg

update delivery_orders d
join shipments s on d.shipment_id = s.shipment_id
set shipping_fee = shipping_fee + shipping_fee * 0.9
where d.status_delivery = 'Finished' and s.actual_weight > 100;

-- test a
insert into delivery_orders(shipment_id,shipper_id,coordination_time,shipping_fee,status_delivery) value
(3,1,'2024-05-20 08:30:00' , 400000 , 'Finished');

-- b. Viết câu lệnh xóa các bản ghi trong nhật ký di chuyển (Delivery_Log) có thời điểm ghi nhận trước ngày 17/05/2024.
delete from delivery_log 
where recording_time < '2024-05-17';


-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN (15 ĐIỂM)

-- Câu 1: Liệt kê danh sách các phương tiện Biển số xe, Loại xe, 
-- Trọng tải tối đa có trọng tải trên 5.000kg hoặc thuộc loại xe 'Container' nhưng có trọng tải dưới 2.000kg.
select plate_number 'Biển số xe' , vehicle_type 'Loại xe' , max_payload 'Trọng lượng tối đa' from vehicle_details
where max_payload > 5000 or ( vehicle_type = 'Container' and max_payload < 2000 );

-- test điều kiện 2
insert into vehicle_details(shipper_id,plate_number,vehicle_type,max_payload) value
(2,'59A-111.11' , 'Container' , 1900);

-- Câu 2 (5đ): Lấy Họ tên, Số điện thoại của tài xế có Điểm đánh giá từ 4.5 đến 5.0 và Số điện thoại bắt đầu bằng '090'.
select shipper_name 'Tên shipper' , phone 'Số điện thoại' from shippers 
where ( rating_score between 4.5 and 5.0 ) and phone like ('090%');

-- Câu 3 (5đ): Viết truy vấn để hiển thị danh sách các vận đơn ở trang thứ 2(giả sử mỗi trang có 2 đơn),
-- với điều kiện danh sách gốc được sắp xếp giảm dần theo Giá trị hàng hóa.
select shipment_id 'ID shipment' , commodity_name 'Tên hàng hóa' , actual_weight 'Trọng lượng thực tế' ,
 price 'Giá trị đơn hàng' , status 'Trạng thái' from shipments
order by price desc
limit 2 offset 2;



-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO (20 ĐIỂM)
-- Câu 1 (6đ): Viết lệnh hiển thị thông tin đơn hàng gồm:
-- Họ tên tài xế, Mã vận đơn, Tên hàng hóa, Phí vận chuyển và Ngày điều phối.
select sp.shipper_name 'Họ tên tài xế' , d.shipment_id 'Mã vận đơn' , s.commodity_name 'Tên hàng hóa' , 
d.shipping_fee 'Phí vận chuyển' , d.coordination_time 'Ngày điều phối' from delivery_orders d
join shipments s on d.shipment_id = s.shipment_id
join shippers sp on d.shipper_id = sp.shipper_id;


-- Câu 2 (7đ): Tính tổng Phí vận chuyển của mỗi tài xế. Chỉ lấy các tài xế có tổng Phí vận chuyển lớn hơn 3.000.000 VNĐ
select shipper_id 'Mã tài xế' , sum(shipping_fee) 'Tổng phí vận chuyển' from delivery_orders 
group by shipper_id
having sum(shipping_fee) > 3000000;


-- Câu 3 (7đ): Tìm thông tin những tài xế có trung bình Điểm đánh giá cao nhất.
select shipper_name 'Họ tên tài xế' , rating_score 'Điểm đánh giá' from shippers
where rating_score = (
	select rating_score from shippers
	order by rating_score desc
	limit 1
);


-- PHẦN 4: INDEX VÀ VIEW (10 ĐIỂM)

-- Câu 1 (5đ): Tạo một Composite Index tên idx_shipment_status_value trên bảng Shipments gồm hai cột: Trạng thái và Giá trị hàng hóa.
create index idx_shipment_status_value 
on shipments(status,price);

--  Câu 2 (5đ): Tạo một View tên vw_driver_performance hiển thị: Họ tên tài xế,
--  Tổng số chuyến hàng đã nhận và Tổng doanh thu phí vận chuyển (không tính các đơn bị 'Cancelled').

create view vw_driver_performance as
select s.shipper_name 'Họ tên tài xế' , count(delivery_order_id) 'Tổng số chuyến hàng' , sum(shipping_fee) 'Tổng phí vận chuyển' from shippers s
join delivery_orders d on s.shipper_id = d.shipper_id
group by s.shipper_name;

select * from vw_driver_performance;


-- PHẦN 5: TRIGGER (10 ĐIỂM)
--  Câu 1 (5đ): Viết Trigger trg_after_delivery_finish. Khi Trạng thái phiếu được cập nhật  sang 'Finished',
--  tự động ghi một dòng vào Delivery_Log với ghi chú: 
-- 'Delivery Completed Successfully', Vị trí hiện tại: ghi là 'Tại điểm đích' và Thời điểm ghi nhận: Thời gian hiện tại.

delimiter //
create trigger trg_after_delivery_finish
after update on delivery_orders
for each row
begin
	if (old.status_delivery = 'Finished') then
		insert into delivery_log(delivery_order_id,position_now,recording_time,note) value
		(new.delivery_order_id,'Tại điểm đích',now(),'Delivery Completed Successfully');
    end if;
end //

drop trigger trg_after_delivery_finish;

-- test trigger
update delivery_orders
set status_delivery = 'Finished'
where delivery_order_id = 1;

--   - Câu 2 (5đ): Viết Trigger trg_update_driver_rating. Mỗi khi một phiếu điều phối mới được thêm vào với trạng thái 'Finished', 
-- tự động cộng 0.1 điểm vào rating của tài xế đó (tối đa không quá 5.0).

delimiter //
create trigger trg_update_driver_rating
after insert on delivery_orders
for each row
begin
	declare checkRating float;
	if (new.status_delivery = 'Finished') then
		select rating_score into checkRating from shippers where shipper_id = new.shipper_id;
        if checkRating < 5.0 then
			update shippers
			set	rating_score = rating_score + 0.1
			where shipper_id = new.shipper_id;
        end if;
    end if;
end //

drop trigger trg_update_driver_rating;

-- test trigger câu 2 hợp lệ
insert into delivery_orders(shipment_id,shipper_id,coordination_time,shipping_fee,status_delivery) values
(1,1,'2024-05-20 08:01:00',2000000,'Finished');

-- test trigger câu 2 không hợp lệ
insert into delivery_orders(shipment_id,shipper_id,coordination_time,shipping_fee,status_delivery) values
(1,2,'2024-05-20 09:01:00',2000000,'Finished');



-- PHẦN 6: STORED PROCEDURE (20 ĐIỂM)
--   - Câu 1 (10đ): Viết Procedure sp_check_payload_status nhận vào Mã phương tiện. Trả về tham số OUT message:
 --   - 'Quá tải' nếu trọng tải thực tế của vận đơn > trọng tải tối đa của xe.
 --   - 'Đầy tải' nếu trọng tải thực tế = trọng tải tối đa.
  --  - 'An toàn' nếu trọng tải thực tế < trọng tải tối đa.
  
delimiter //
create procedure sp_check_payload_status(shipment_id_in int , vehicle_detail_in int , out inform varchar(100))
begin
	declare checkVehicle int;
	declare checkShipment int;
	select max_payload into checkVehicle from vehicle_details where vehicle_detail_in = vehicle_details_id;
	select actual_weight into checkShipment from shipments where shipment_id_in = shipment_id;
    if checkShipment > checkVehicle then
		set inform = 'Quá tải';
	end if;
	if checkShipment = checkVehicle then
		set inform = 'Đầy tải';
	end if;
	if checkShipment < checkVehicle then
		set inform = 'An toàn';
	end if;
end //

-- test 
call sp_check_payload_status(3,3,@inform);
select @inform;





