CREATE TABLE products(
    id serial primary key ,
    name varchar(100),
    price numeric,
    last_modified date
);

drop table products;

INSERT INTO products(name, price)
values
('Xà phòng',10000),
('Máy tính',20000),
('Bom hạt nhân',100000),
('Tàu vũ trụ',80000),
('Trực thăng',60000);

select *
from products ;

CREATE OR REPLACE FUNCTION update_last_modified()
    RETURNS TRIGGER AS $$
    BEGIN
        NEW.last_modified = current_timestamp;
        RETURN NEW;
    END;
    $$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_last_modified
    BEFORE UPDATE ON products
    FOR EACH ROW
EXECUTE FUNCTION update_last_modified();

update products set price =100 where id =1;
