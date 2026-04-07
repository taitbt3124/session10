
CREATE TABLE customers(
    id serial primary key ,
    name varchar(100),
    credit_limit int
);

CREATE TABLE orders(
    id serial primary key ,
    customer_id int,
    order_amount int
);

CREATE OR REPLACE FUNCTION check_credit_limit()
    RETURNS TRIGGER AS $$
DECLARE
    v_limit NUMERIC;
    v_total NUMERIC;
BEGIN
    SELECT credit_limit INTO v_limit FROM customers WHERE id = NEW.customer_id;
    SELECT COALESCE(SUM(order_amount), 0) INTO v_total FROM orders WHERE customer_id = NEW.customer_id;

    IF (v_total + NEW.order_amount) > v_limit THEN
        RAISE EXCEPTION 'Vuot han muc: Tong % / Toi da %', (v_total + NEW.order_amount), v_limit;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_credit
    BEFORE INSERT ON orders
    FOR EACH ROW
EXECUTE FUNCTION check_credit_limit();

INSERT INTO customers (name, credit_limit) VALUES ('Tran Tai', 10000000);

INSERT INTO orders (customer_id, order_amount) VALUES (1, 6000000);
INSERT INTO orders (customer_id, order_amount) VALUES (1, 3000000);

INSERT INTO orders (customer_id, order_amount) VALUES (1, 2000000);

SELECT * FROM orders;
