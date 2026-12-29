CREATE TABLE customers (customer_id INTEGER PRIMARY KEY, country TEXT NOT NULL);
CREATE TABLE products (product_id INTEGER PRIMARY KEY, category TEXT NOT NULL,
                       price REAL NOT NULL, cost REAL NOT NULL);
CREATE TABLE orders (order_id INTEGER PRIMARY KEY,
                     customer_id INTEGER NOT NULL REFERENCES customers,
                     order_date TEXT NOT NULL, promised_date TEXT NOT NULL, delivery_date TEXT);
CREATE TABLE order_items (order_id INTEGER NOT NULL REFERENCES orders,
                          product_id INTEGER NOT NULL REFERENCES products, quantity INTEGER NOT NULL);
CREATE INDEX ix_orders_customer ON orders(customer_id, order_date);
CREATE INDEX ix_items_order ON order_items(order_id);
