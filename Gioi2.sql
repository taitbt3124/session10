CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    stock INT DEFAULT 0
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(id),
    quantity INT DEFAULT 0
);

CREATE OR REPLACE FUNCTION sync_product_stock()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN
        UPDATE products 
        SET stock = stock - NEW.quantity 
        WHERE id = NEW.product_id;
        RETURN NEW;

    ELSIF (TG_OP = 'UPDATE') THEN
        -- Hoàn trả số lượng cũ và trừ đi số lượng mới
        UPDATE products 
        SET stock = stock + OLD.quantity - NEW.quantity 
        WHERE id = NEW.product_id;
        RETURN NEW;

    ELSIF (TG_OP = 'DELETE') THEN
        UPDATE products 
        SET stock = stock + OLD.quantity 
        WHERE id = OLD.product_id;
        RETURN OLD;
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_stock
    AFTER INSERT OR UPDATE OR DELETE ON orders
    FOR EACH ROW
EXECUTE FUNCTION sync_product_stock();

INSERT INTO products (name, stock) VALUES ('iPhone 15', 100), ('Macbook M3', 50);

INSERT INTO orders (product_id, quantity) VALUES (1, 10);

UPDATE orders SET quantity = 15 WHERE id = 1;

DELETE FROM orders WHERE id = 1;

SELECT * FROM products;
