create schema if not exists silver;

create or replace view silver.stg_categories as
    select trim(categoryid)::int as category_id,
    trim(categoryname)::varchar(50) as category_name,
    trim(description)::text as description
    from bronze.categories;

create or replace view silver.stg_customers as
    select trim(customerid)::int as customer_id,
    trim(customername)::varchar(100) as customer_name,
    trim(contactname)::varchar(100) as contact_name,
    trim(address)::varchar(150) as address,
    trim(city)::varchar(50) as city,
    trim(postalcode)::varchar(20) as postal_code,
    trim(country)::varchar(50) as country
    from bronze.customers;

create or replace view silver.stg_employees as
    select trim(employeeid)::int as employee_id,
    trim(lastname)::varchar(50) as last_name,
    trim(firstname)::varchar(50) as first_name,
    trim(birthdate)::timestamp::date as birth_date,
    trim(photo)::varchar(100) as photo,
    trim(notes)::text as notes
    from bronze.employees;

create or replace view silver.stg_orderdetails as
    select trim(orderdetailid)::int as order_detail_id,
    trim(orderid)::int as order_id,
    trim(productid)::int as product_id,
    trim(quantity)::int as quantity
    from bronze.orderdetails;

create or replace view silver.stg_orders as
    select trim(orderid)::int as order_id,
    trim(customerid)::int as customer_id,
    trim(employeeid)::int as employee_id,
    trim(orderdate)::timestamp as order_date,
    trim(shipperid)::int as shipper_id
    from bronze.orders;

create or replace view silver.stg_products as
    select trim(productid)::int as product_id,
    trim(productname)::varchar(100) as product_name,
    trim(supplierid)::int as supplier_id,
    trim(categoryid)::int as category_id,
    trim(unit)::varchar(50) as unit,
    trim(price)::numeric(10,2) as price
    from bronze.products;

create or replace view silver.stg_shippers as
    select trim(shipperid)::int as shipper_id,
    trim(shippername)::varchar(100) as shipper_name,
    trim(phone)::varchar(30) as phone
    from bronze.shippers;

create or replace view silver.stg_suppliers as
    select trim(supplierid)::int as supplier_id,
    trim(suppliername)::varchar(100) as supplier_name,
    trim(contactname)::varchar(100) as contact_name,
    trim(address)::varchar(150) as address,
    trim(city)::varchar(50) as city,
    trim(postalcode)::varchar(20) as postal_code,
    trim(country)::varchar(50) as country,
    trim(phone)::varchar(30) as phone
    from bronze.suppliers;

select * from silver.stg_orders order by order_id limit 100;