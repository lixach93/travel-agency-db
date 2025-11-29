-- Drop for rerun
drop schema if exists orders cascade;
create schema orders;

SET search_path TO orders;
-- Drop for rerun
drop table if exists orders cascade;
drop table if exists products cascade;
drop table if exists orders_items cascade;

-- создаем 3 таблицы соответствующие заданию
create table orders
(
    o_id       serial primary key,
    order_date date not null
);

create table products
(
    p_name text primary key,
    price  money not null
);

--устанавливаем delete cascade только на order_id - так как в дальнейшем нужно будет удалить заказ
create table order_items
(
    order_id     int references orders (o_id) ON DELETE CASCADE,
    product_name text references products (p_name),
    amount       numeric(7, 2) not null default 7 check ( amount > 0 ),
    primary key (order_id, product_name)
);

--заполняем значениями
insert into orders.orders (order_date)
values ('2024-12-01'),
       ('2025-05-30');

insert into orders.products (p_name, price)
values ('p1', 22),
       ('p2', 199);

insert into orders.order_items (order_id, product_name)
values (1, 'p1'),
       (1, 'p2');

insert into orders.order_items (order_id, product_name, amount)
values (2, 'p1', 3),
       (2, 'p2', 5);

-- MIGRATION

-- добавляем новые поля согласно заданию
alter table orders.products add column p_id serial;
alter table orders.order_items add column price money not null default 0;
alter table orders.order_items add column total money not null  default 0;
alter table orders.order_items add column product_id serial;

--обновляем product_id в order_items беря значения из products
update orders.order_items oi
set product_id = p.p_id
from products p
where oi.product_name = p.p_name;

-- удаляем constraints на order_items
alter table orders.order_items drop constraint order_items_pkey;
alter table orders.order_items
    drop constraint if exists order_items_product_name_fkey;

-- удаляем constraint на orders.products
alter table orders.products
    drop constraint if exists products_pkey;

-- устанавливаем constraint на products && order_items
alter table orders.products
    add constraint products_p_name_unique unique (p_name);
alter table orders.products
    alter column p_name set not null;
alter table orders.products
    add constraint products_pkey primary key (p_id);

alter table orders.order_items
    add constraint order_items_product_fk
        foreign key (product_id)
            references products (p_id);


alter table orders.order_items
    add constraint order_items_pkey primary key (order_id, product_id);

-- удаляем  неисползованное поле
alter table orders.order_items
    drop column product_name;


-- копируем цены из products в order_items по product_id -> p_id
update orders.order_items oi
set price = p.price
from products p
where oi.product_id = p.p_id;


-- заполняем total = amount * price -- без where ( задание учебное) - нужно выбрать опцию EXECUTE
UPDATE orders.order_items
SET total = (amount * price)
where total is distinct from (amount * price);

--добавляем констрайнт
alter table orders.order_items
    add constraint order_items_total_check check (total = amount * price);


--4 задание
--4.1
update orders.products
set p_name = 'product1'
where p_name = 'p1';

--4.2
delete from orders.order_items
where order_id = 1
  and product_id = (
    select p_id from orders.products where p_name = 'p2'
);

--4.3
delete from orders.orders where o_id = 2;

--4.4
UPDATE orders.products
SET price = 5
WHERE p_name = 'product1';


UPDATE orders.order_items oi
SET price = 5,
    total = (amount * 5)
WHERE product_id = (
    SELECT p_id FROM orders.products WHERE p_name = 'product1'
);

--4.5
INSERT INTO orders.orders (order_date)
VALUES (CURRENT_DATE);

INSERT INTO orders.order_items (order_id, product_id, amount, price, total)
SELECT
    currval(pg_get_serial_sequence('orders', 'o_id')),  -- последний добавленный заказ
    p.p_id,
    3,
    p.price,
    (3 * p.price)
FROM orders.products p
WHERE p.p_name = 'product1';
