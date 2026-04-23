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


#///////////remove from cart procedure
DELIMITER //
CREATE PROCEDURE RemoveFromCart(
  IN p_user_id INT,
  IN p_product_id INT
)
BEGIN
  DELETE FROM cart
  WHERE user_id = p_user_id
  AND product_id = p_product_id;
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