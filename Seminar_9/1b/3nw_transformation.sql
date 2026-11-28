\set ON_ERROR_STOP on
\encoding utf8

create schema if not exists gold;

drop table if exists gold.fact_order_detail;
drop table if exists gold.dim_customer;
drop table if exists gold.dim_employee;
drop table if exists gold.dim_product;
drop table if exists gold.dim_shipper;
drop table if exists gold.dim_order_date;

create table gold.dim_customer (
    customer_id   int primary key,
    customer_name varchar(100) not null,
    contact_name  varchar(100),
    address       varchar(150),
    city          varchar(50),
    postal_code   varchar(20),
    country       varchar(50)
);

create table gold.dim_employee (
    employee_id int primary key,
    first_name  varchar(50) not null,
    last_name   varchar(50) not null,
    full_name   varchar(101) not null,
    birth_date  date
);

create table gold.dim_product (
    product_id           int primary key,
    product_name         varchar(100) not null,
    unit                 varchar(50),
    price                numeric(10,2) not null,
    category_name        varchar(50) not null,
    category_description text,
    supplier_name        varchar(100) not null,
    supplier_city        varchar(50),
    supplier_country     varchar(50)
);

create table gold.dim_shipper (
    shipper_id   int primary key,
    shipper_name varchar(100) not null,
    phone        varchar(30)
);

create table gold.dim_order_date (
    date_id     int primary key,
    full_date   date not null,
    day         int,
    month       int,
    year        int,
    day_of_week int,
    day_name    varchar(10),
    week        int,
    month_name  varchar(10),
    quarter     int
);

create table gold.fact_order_detail (
    order_detail_id int primary key,
    order_id        int not null,
    customer_id     int not null references gold.dim_customer(customer_id),
    employee_id     int not null references gold.dim_employee(employee_id),
    product_id      int not null references gold.dim_product(product_id),
    shipper_id      int not null references gold.dim_shipper(shipper_id),
    date_id         int not null references gold.dim_order_date(date_id),
    quantity        int not null,
    unit_price      numeric(10,2) not null,
    line_total      numeric(12,2) not null
);

create index on gold.fact_order_detail(order_id);
create index on gold.fact_order_detail(customer_id);
create index on gold.fact_order_detail(employee_id);
create index on gold.fact_order_detail(product_id);
create index on gold.fact_order_detail(shipper_id);
create index on gold.fact_order_detail(date_id);

begin;

insert into gold.dim_customer (customer_id, customer_name, contact_name, address, city, postal_code, country)
select c.customer_id, c.customer_name, c.contact_name, c.address, c.city, c.postal_code, c.country
from silver.stg_customers c
order by c.customer_id;

insert into gold.dim_employee (employee_id, first_name, last_name, full_name, birth_date)
select e.employee_id, e.first_name, e.last_name,
       e.first_name || ' ' || e.last_name,
       e.birth_date
from silver.stg_employees e
order by e.employee_id;

insert into gold.dim_product (product_id, product_name, unit, price, category_name, category_description, supplier_name, supplier_city, supplier_country)
select p.product_id, p.product_name, p.unit, p.price,
       coalesce(c.category_name, 'unknown'),
       c.description,
       coalesce(s.supplier_name, 'unknown'),
       s.city,
       s.country
from silver.stg_products p
left join silver.stg_categories c on c.category_id = p.category_id
left join silver.stg_suppliers s  on s.supplier_id = p.supplier_id
order by p.product_id;

insert into gold.dim_shipper (shipper_id, shipper_name, phone)
select sh.shipper_id, sh.shipper_name, sh.phone
from silver.stg_shippers sh
order by sh.shipper_id;

insert into gold.dim_order_date
select
    to_char(d, 'yyyymmdd')::int,
    d::date,
    extract(day from d)::int,
    extract(month from d)::int,
    extract(year from d)::int,
    extract(isodow from d)::int,
    initcap(trim(to_char(d, 'day'))),
    extract(week from d)::int,
    initcap(trim(to_char(d, 'month'))),
    extract(quarter from d)::int
from generate_series(
    (select min(order_date)::date from silver.stg_orders)::timestamp,
    (select max(order_date)::date from silver.stg_orders)::timestamp,
    interval '1 day'
) as gs(d);

insert into gold.fact_order_detail (order_detail_id, order_id, customer_id, employee_id, product_id, shipper_id, date_id, quantity, unit_price, line_total)
select
    od.order_detail_id,
    od.order_id,
    o.customer_id,
    o.employee_id,
    od.product_id,
    o.shipper_id,
    to_char(o.order_date, 'yyyymmdd')::int,
    od.quantity,
    p.price,
    od.quantity * p.price
from silver.stg_orderdetails od
join silver.stg_orders o   on o.order_id = od.order_id
join silver.stg_products p on p.product_id = od.product_id;

commit;

select * from gold.fact_order_detail order by order_detail_id limit 10;