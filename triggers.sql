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