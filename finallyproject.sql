CREATE DATABASE store
GO
use store
GO
--tabels--
CREATE table customer
(
    customerID INT PRIMARY KEY IDENTITY(1,1) NOT NULL,
    firstname VARCHAR(20) NOT NULL,
    lastname VARCHAR(20) NOT NULL,
    phonenumber NVARCHAR(11),
    [address] NVARCHAR(40),
    job NVARCHAR(40)
);
CREATE table product
(
    productID int PRIMARY KEY IDENTITY(100,1) NOT NULL,
    name VARCHAR(50),
    price money NOT NULL,
    explain NVARCHAR(100),
    stock BIT NOT NULL
);
CREATE TABLE ORDERS
(
    ORDERID int PRIMARY KEY IDENTITY(1000,1) NOT NULL,
    customerID INT,
    productID INT,
    GROUPID INT,
    STATUS BIT,
    DATETIME DATETIME DEFAULT GETDATE()
);
CREATE TABLE orderdetails
(
    productID INT,
    ORDERID INT,
    COUNT INT,
    price money
);
CREATE TABLE groups
(
    groupsID int PRIMARY KEY IDENTITY(50,1),
    name VARCHAR(30),
    explain VARCHAR(30)
);
--relationes--
ALTER TABLE ORDERS
add CONSTRAINT FK_orders_customer FOREIGN KEY (customerID)
REFERENCES customer(customerid)

alter TABLE orderdetails
add CONSTRAINT FK_orderdetails_orders FOREIGN KEY (ORDERid)
REFERENCES ORDERS(ORDERid)

alter TABLE orderdetails
add CONSTRAINT FK_orderdetails_product FOREIGN KEY (productID)
REFERENCES product(productID)

ALTER TABLE product
ADD groupsID INT 

ALTER TABLE product
ADD CONSTRAINT FK_product_groups FOREIGN KEY (groupsID)
REFERENCES groups(groupsID)
--values--
INSERT into customer
VALUES('mojtaba','tohid','09905293871','valiasr','programmer'),
('alireza','ahmadian','09905678970','hor','employee'),
('alimohamad','ahmadivand','09905678980','kjl','police'),
('mohamadali','alipor','09905678470','jahad','firefighter'),
('ali','rasoli','09902678970','fatemi','police')

INSERT into groups
VALUES('labaniat','lorem'),('hobobat','lorem'),('poroteiny','lorem'),('sayer','lorem')

INSERT into product
VALUES ('khame',95000,'lorem',0,51),('lobia',95000,'lorem',1,52),('morgh',95000,'lorem',0,53),('pofak',95000,'lorem',1,54)

INSERT into ORDERS(customerID,productID,GROUPID,[STATUS])
VALUES(2,103,51,1),(3,103,51,0),(4,104,52,1),(5,105,53,0)

INSERT into orderdetails
VALUES(102,1001,3,28500),(104,1003,7,28500),(105,1004,8,30000),(103,1002,9,123456)

--selects--
select * from ORDERS
SELECT * from customer
select * from product
SELECT * from groups
SELECT * FROM orderdetails
--updates--
UPDATE customer
set firstname='hamid'
WHERE customerID=2

UPDATE product
SET name='nokhod'
WHERE productID=104

UPDATE orderdetails
set count=6
WHERE ORDERID=1003
--delete--
delete from customer
where customerID=2
--index--
CREATE NONCLUSTERED INDEX IX_product_ID_name
on product(productID,NAME)
INCLUDE(stock)

create NONCLUSTERED INDEX IX_customer_name
on customer(firstname,lastname)
INCLUDE(phonenumber)

CREATE UNIQUE NONCLUSTERED INDEX ix_orders_ID
on ORDERS(ORDERID)

CREATE CLUSTERED INDEX ix_order_ID
ON orderdetails(ORDERID)

CREATE NONCLUSTERED INDEX ix_order_ID2
ON orderdetails(ORDERID)
INCLUDE(COUNT)

alter index ix_order_ID
on orderdetails reorganize

alter index ix_order_ID
on orderdetails rebuild




--help--
EXEC sp_help 'customer'

select *
    FROM sys.indexes
    WHERE object_id=object_id('customer')

  SELECT
    OBJECT_NAME(i.object_id) AS TableName,
    i.name AS IndexName,
    ips.avg_fragmentation_in_percent AS Fragmentation
FROM sys.dm_db_index_physical_stats(
    DB_ID(), NULL, NULL, NULL, 'LIMITED'
) ips
JOIN sys.indexes i
    ON ips.object_id = i.object_id
    AND ips.index_id = i.index_id
WHERE i.name IS NOT NULL
ORDER BY Fragmentation DESC;  
------

   select od.ORDERID,
            od.[COUNT],
            od.price,
            o.GROUPID
    INTO in_orders
    from orderdetails as od
   JOIN ORDERS as o
   ON o.ORDERID=od.ORDERID
------

select  g.name,
        g.groupsID,
        SUM(o.[COUNT]) as 'sell count',
        SUM(o.price)   as 'sell amount'
from in_orders as o
JOIN groups as g
on o.GROUPID=g.groupsID
GROUP BY g.name,g.groupsID

select od.ORDERID,
            od.[COUNT],
            od.price,
            o.GROUPID
    from orderdetails as od
   JOIN ORDERS as o
   ON o.ORDERID=od.ORDERID
   WHERE od.[COUNT]>5 AND od.price>3000


   select od.ORDERID,
            od.[COUNT],
            od.price,
            o.GROUPID,
            o.[DATETIME]
    from orderdetails as od
   JOIN ORDERS as o
   ON o.ORDERID=od.ORDERID
   WHERE  [DATETIME] BETWEEN '2026-08-10' and '2026-08-20'

   select od.ORDERID,
            od.[COUNT],
            od.price,
            o.GROUPID,
            o.[STATUS]
    from orderdetails as od
   JOIN ORDERS as o
   ON o.ORDERID=od.ORDERID
   WHERE [STATUS]=1

---------
alter TABLE customer
add DATETIME DATETIME DEFAULT GETDATE()

UPDATE customer
set datetime= GETDATE()

SELECT * from customer
WHERE [datetime] BETWEEN '2026-07-16' and '2026-08-19'

SELECT c.customerID,
        c.firstname,
        c.lastname,
        o.ORDERID
into cu_order        
from customer as c
JOIN ORDERS as o
on c.customerID=o.customerID

select c.customerID,
        c.firstname,
        c.lastname,
        SUM(od.[COUNT]) AS 'sell count',
        sum(od.price) as 'sell price'
 from cu_order as c
JOIN orderdetails as od
on c.ORDERID=od.ORDERID
GROUP BY c.customerID,
        c.firstname,
        c.lastname
HAVING     MAX(od.price)>2000    


select c.customerID,
        c.firstname,
        c.lastname,
        SUM(od.[COUNT]) AS 'sell count',
        sum(od.price) as 'sell price'
 from cu_order as c
JOIN orderdetails as od
on c.ORDERID=od.ORDERID
GROUP BY c.customerID,
        c.firstname,
        c.lastname,
        od.[COUNT]
HAVING     od.[COUNT]>5 
---------
ALTER TABLE product
add COUNT INT

UPDATE product
SET count=3
WHERE productID=102

UPDATE product
SET count=case
        when productID=102 then 3
        when productID=103 then 4
        when productID=104 then 12
        when productID=105 then 16
        when productID=106 then 8
end
WHERE productID in (102,103,104,105,106)  

select * from product
WHERE count<5

SELECT p.*
FROM Product p
WHERE NOT EXISTS (
    SELECT 1
    FROM OrderDetails od
    JOIN Orders o
        ON o.OrderID = od.OrderID
    WHERE od.ProductID = p.ProductID
      AND o.[DATETIME] >= '2026-01-01'
      AND o.[DATETIME] < '2026-02-01'
);



ALTER PROC sp_info
    @customerid INT,
    @sdatetime DATETIME,
    @edatetime DATETIME,
    @status BIT
AS
BEGIN
    BEGIN TRY
        IF NOT EXISTS (
    SELECT 1
    FROM customer
    WHERE customerID = @customerid
)
BEGIN
    THROW 50001, 'ProductID does not exist.', 1;
END

IF NOT EXISTS (
    SELECT 1
    FROM ORDERS
    WHERE [DATETIME] BETWEEN @sdatetime and @edatetime
)
BEGIN
    THROW 50002, 'datetime does not exist.', 1;
END
IF @customerid is null OR @edatetime is null OR @sdatetime is null OR @status is null
BEGIN
    THROW 50003,'null does not exists.',1;
END
        BEGIN TRANSACTION
        select o.ORDERID,
        c.customerID,
        c.firstname,
        c.lastname,
        o.[DATETIME],
        p.productID,
        p.name,
        od.[COUNT],
        o.[STATUS]
from customer as c
JOIN ORDERS as o
on c.customerID=o.customerID
JOIN product as p
on  p.productID=o.productID
join orderdetails as od
on od.ORDERID=o.ORDERID
WHERE c.customerID=@customerid AND o.[DATETIME] BETWEEN @sdatetime and @edatetime and o.[STATUS]= @status
        COMMIT TRANSACTION
    END TRY
    BEGIN CATCH
    IF @@TRANCOUNT>0
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
end;    


EXEC sp_info
        @customerid=2,
        @sdatetime='2026-08-02',
        @edatetime='2026-08-20',
        @status=1

--trigger
create TABLE tg_details
(
    LOGID int IDENTITY(1,1) PRIMARY KEY,
    productID INT,
    OrderID INT,
    oldcount INT,
    newcount INT,
    oldprice INT,
    newprice INT
)
ALTER TABLE tg_details
add changby NVARCHAR(40)

SELECT * FROM tg_details

ALTER TABLE tg_details
ADD DATETIME DATETIME DEFAULT GETDATE()

ALTER TRIGGER tg_update_table
on orderdetails
after UPDATE
AS
BEGIN
    set NOCOUNT on;
    if update(price)
    BEGIN
    INSERT into tg_details(productID,OrderID,oldcount,newcount,oldprice,newprice,changby)
    SELECT i.productID as 'productid',
            i.ORDERID as 'orderid',
            d.[COUNT] as 'oldcount',
            i.[COUNT] as 'newcount',
            d.price as 'oldprice',
            i.price as 'newprice',
            SUSER_NAME() as 'changby'
    from inserted as i
    JOIN deleted as d
    on i.ORDERID=d.ORDERID
    WHERE i.price<>d.price
    END
end;

UPDATE orderdetails
set price=case
        when productID=102 THEN 60000
        WHEN productID=103 THEN 90000
        WHEN productID=104 then 70000
end        
where productID in (102,103,104)

CREATE TABLE tg_details_products
(
    logid int IDENTITY(1,1) PRIMARY KEY,
    productID INT,
    name NVARCHAR(30),
    oldprice INT,
    newprice INT,
    explain NVARCHAR(50),
    oldcount INT,
    newcount INT,
    changby NVARCHAR(30),
    datetime DATETIME DEFAULT GETDATE()
)

    select * from details_products

EXEC sp_rename 'tg_details_products', 'details_products'


CREATE TRIGGER tg_details_products
on Product
after UPDATE
AS
BEGIN
    IF UPDATE(COUNT)
    BEGIN
    INSERT into details_products(productID,name,oldprice,newprice,explain,oldcount,newcount,changby)
    SELECT i.productID as 'productid',
            i.name as 'name',
            d.price as 'oldprice',
            i.price as 'newprice',
            i.explain as 'explain',
            d.[COUNT] as 'oldcount',
            i.[COUNT] as 'newcount',
            SUSER_NAME() as 'changby'
    from inserted as i
    JOIN deleted as d
    on i.productID=d.productID
    WHERE i.count<>d.count
    END
end;

update product
set count=case
        when productID=102 then 8
        when productID=103 then 5
        when productID=104 then 13
end
where productID in (102,103,104)     

SELECT name
from sys.databases


BACKUP DATABASE [store]
TO DISK = '/var/opt/mssql/backup/store.bak'
WITH INIT;

RESTORE VERIFYONLY
FROM DISK = '/var/opt/mssql/backup/store.bak';