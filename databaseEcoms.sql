show databases
CREATE DATABASE ecommerce;
USE ecommerce;

show tables
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100),
  email VARCHAR(100) UNIQUE,
  password VARCHAR(255)
);

CREATE TABLE products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(200),
  price DECIMAL(10,2),
  image_url TEXT
);

CREATE TABLE cart (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  product_id INT,
  quantity INT
);

INSERT INTO products (name, price, image_url) VALUES
('Laptop', 50000, 'https://via.placeholder.com/150'),
('Phone', 20000, 'https://via.placeholder.com/150'),
('Headphones', 2000, 'https://via.placeholder.com/150');

select * from cart
select * from users

#///////////changes made in cart
ALTER TABLE cart ADD UNIQUE (user_id, product_id);

#///////////changes made in products
ALTER TABLE products ADD Column stock int default 10;

#//////////changes made in cart
ALTER TABLE cart
DROP PRIMARY KEY,
DROP COLUMN id,
ADD PRIMARY KEY (user_id, product_id);


CREATE TABLE orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT,
  product_id INT,
  quantity INT,
  order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


#//////////logs added for implemeting triggers
CREATE TABLE logs (
  id INT AUTO_INCREMENT PRIMARY KEY,
  message TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



#//////////signup procedure
DELIMITER //
CREATE PROCEDURE Signup(
  IN p_name VARCHAR(100),
  IN p_email VARCHAR(100),
  IN p_password VARCHAR(100)
)
BEGIN
  INSERT INTO users(name, email, password)
  VALUES(p_name, p_email, p_password);
END //
DELIMITER ;


#//////////login procedure
DELIMITER //
CREATE PROCEDURE Login(
  IN p_email VARCHAR(100),
  IN p_password VARCHAR(100)
)
BEGIN
  SELECT * FROM users
  WHERE email = p_email AND password = p_password;
END //
DELIMITER ;


#//////////add to cart procedure
DELIMITER //
CREATE PROCEDURE AddToCart(
  IN p_user_id INT,
  IN p_product_id INT,
  IN p_quantity INT
)
BEGIN
  DECLARE count_val INT;

  SELECT COUNT(*) INTO count_val
  FROM cart
  WHERE user_id = p_user_id AND product_id = p_product_id;

  IF count_val > 0 THEN
    UPDATE cart
    SET quantity = quantity + p_quantity
    WHERE user_id = p_user_id AND product_id = p_product_id;
  ELSE
    INSERT INTO cart(user_id, product_id, quantity)
    VALUES(p_user_id, p_product_id, p_quantity);
  END IF;
END //
DELIMITER ;



#///////////////get cart procudure
DELIMITER //
CREATE PROCEDURE GetCart(IN p_user_id INT)
BEGIN
  SELECT p.id, p.name, p.price, p.image_url, c.quantity
  FROM cart c
  JOIN products p ON c.product_id = p.id
  WHERE c.user_id = p_user_id;
END //
DELIMITER ;



#////////////update quantity procedure
DELIMITER //
CREATE PROCEDURE UpdateQuantity(
  IN p_user_id INT,
  IN p_product_id INT,
  IN p_quantity INT
)
BEGIN
  IF p_quantity <= 0 THEN
    DELETE FROM cart
    WHERE user_id = p_user_id AND product_id = p_product_id;
  ELSE
    UPDATE cart
    SET quantity = p_quantity
    WHERE user_id = p_user_id AND product_id = p_product_id;
  END IF;
END //
DELIMITER ;



#///////////checkout  used  cursor, loop, exception
DELIMITER //
CREATE PROCEDURE Checkout(IN p_user_id INT)
BEGIN
  DECLARE done INT DEFAULT 0;
  DECLARE pid INT;
  DECLARE qty INT;

  DECLARE cur CURSOR FOR
    SELECT product_id, quantity FROM cart WHERE user_id = p_user_id;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

  START TRANSACTION;

  OPEN cur;

  read_loop: LOOP
    FETCH cur INTO pid, qty;

    IF done THEN
      LEAVE read_loop;
    END IF;

    INSERT INTO orders(user_id, product_id, quantity)
    VALUES(p_user_id, pid, qty);

  END LOOP;

  CLOSE cur;

  DELETE FROM cart WHERE user_id = p_user_id;

  COMMIT;
END //
DELIMITER ;


#///////////Trigger for cart insertion
DELIMITER //
CREATE TRIGGER cart_insert_log
AFTER INSERT ON cart
FOR EACH ROW
BEGIN
  INSERT INTO logs(message)
  VALUES(CONCAT('User ', NEW.user_id, ' added product ', NEW.product_id));
END //
DELIMITER ;



#///////////Reduces stock after order
DELIMITER //
CREATE TRIGGER reduce_stock
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
  UPDATE products
  SET stock = stock - NEW.quantity
  WHERE id = NEW.product_id;
END //
DELIMITER ;



SHOW PROCEDURE STATUS WHERE Db = 'ecommerce';
SHOW TRIGGERS;
SHOW CREATE PROCEDURE AddToCart;


select * from users
select * from cart