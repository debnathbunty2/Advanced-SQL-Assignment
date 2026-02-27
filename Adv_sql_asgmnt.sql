create database Adv_sql;
use Adv_sql;
CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2)
);

INSERT INTO Products VALUES
(1, 'Keyboard', 'Electronics', 1200),
(2, 'Mouse', 'Electronics', 800),
(3, 'Chair', 'Furniture', 2500),
(4, 'Desk', 'Furniture', 5500);

CREATE TABLE Sales (
    SaleID INT PRIMARY KEY,
    ProductID INT,
    Quantity INT,
    SaleDate DATE,
    FOREIGN KEY (ProductID) REFERENCES Products (ProductID)
);

INSERT INTO Sales VALUES
(1, 1, 4, '2024-01-05'),
(2, 2, 10, '2024-01-06'),
(3, 3, 2, '2024-01-10'),
(4, 4, 1, '2024-01-11');

show tables;
select * from products;
select * from sales;

With CTE_total_revenue as
(
select p.ProductID,p.ProductName,
sum(p.Price * s.Quantity) as TotalRevenue
from products p
join sales s
on p.ProductID=s.ProductID
group by ProductID
)
select ProductName,TotalRevenue from CTE_total_revenue where TotalRevenue > 3000;

select * from products;
select * from sales;
# Create a view named vw_CategorySummary that shows:Category, TotalProducts, AveragePrice
create view vw_CategorySummary as 
select Category,count(ProductName) as TotalProducts, avg(Price) as AvgPrice
from products
group by Category;
select * from vw_CategorySummary;

#Create an updatable view containing ProductID, ProductName, and Price.Then update the price of ProductID = 1 using the view.
select * from products;
create view V_prod_details as
select ProductID,ProductName,Price
from products;
select * from V_prod_details;
update  V_prod_details
set Price = 1300
where ProductID=1;

#Create a stored procedure that accepts a category name and returns all products belonging to that category
select * from products;
DELIMITER //

CREATE PROCEDURE GetProductsByCategory(In cat varchar(50))
BEGIN
    SELECT * FROM Products
    where Category=cat;
END //

DELIMITER ;

call GetProductsByCategory('Furniture');

/*Create an AFTER DELETE trigger on the Products table that archives deleted product rows into a new
table ProductArchive. The archive should store ProductID, ProductName, Category, Price, and DeletedAt
timestamp.*/

select * from products;
create table ProductArchive(
ProductID int primary key auto_increment,
ProductName varchar(50),
Category varchar(50),
Price float,
DeletedAt timestamp );
select * from ProductArchive;

DELIMITER $$
create trigger trg_del_prod 
after delete on products
for each row
begin
insert into ProductArchive values (old.ProductID,old.ProductName,old.Category,old.Price,getdate());
end$$
DELIMITER $$;

DELETE from sales where ProductID=1; # Delete Child Rows First (Manual) as the sales table that reference the ProductID
DELETE from products where ProductID=1;
select * from ProductArchive;



