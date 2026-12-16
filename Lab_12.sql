SET @id = (SELECT MIN(book_id) FROM books);
SET @title = NULL, @price = NULL, @stock = NULL;
SELECT title, price, stock INTO @title, @price, @stock
FROM books WHERE book_id = @id;
SELECT @id AS book_id, @title AS title, @price AS price, @stock AS stock;





DROP PROCEDURE IF EXISTS e12_book;
DELIMITER //
CREATE PROCEDURE e12_book(IN p_id INT)
BEGIN
  DECLARE v_title VARCHAR(255);
  DECLARE v_price DECIMAL(10,2);
  DECLARE v_stock INT;
  DECLARE v_found BOOLEAN DEFAULT TRUE;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = FALSE;
  SELECT title, price, stock INTO v_title, v_price, v_stock
  FROM books WHERE book_id = p_id;
  IF v_found THEN
    SELECT p_id AS book_id, v_title AS title, v_price AS price, v_stock AS stock;
  ELSE
    SELECT p_id AS book_id, 'Book not found' AS message;
  END IF;
END //
DELIMITER ;
CALL e12_book(@id);
CALL e12_book(999);










DROP PROCEDURE IF EXISTS e12_stock;
DELIMITER //
CREATE PROCEDURE e12_stock()
BEGIN
  DECLARE done BOOLEAN DEFAULT FALSE;
  DECLARE v_stock INT;
  DECLARE titles, copies INT DEFAULT 0;
  DECLARE cur CURSOR FOR SELECT stock FROM books;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
  OPEN cur;
  read_books: LOOP
    FETCH cur INTO v_stock;
    IF done THEN LEAVE read_books; END IF;
    SET titles = titles + 1;
    SET copies = copies + IFNULL(v_stock, 0);
  END LOOP;
  CLOSE cur;
  SELECT titles, copies;
END //
DELIMITER ;
CALL e12_stock();
SELECT COUNT(*) AS titles, COALESCE(SUM(stock), 0) AS copies FROM books;










DROP PROCEDURE IF EXISTS e12_change;
DELIMITER //
CREATE PROCEDURE e12_change(IN p_id INT, IN p_delta INT)
BEGIN
  UPDATE books SET stock = stock + p_delta
  WHERE book_id = p_id AND CAST(stock AS SIGNED) + p_delta >= 0;
  SELECT ROW_COUNT() AS affected_rows;
END //
DELIMITER ;
SELECT stock FROM books WHERE book_id = 1;
START TRANSACTION;
CALL e12_change(1, 5);        -- expect 1
CALL e12_change(1, -100000);  -- expect 0
ROLLBACK;
SELECT stock FROM books WHERE book_id = 1;  -- same as before










SELECT book_id, stock FROM books WHERE book_id = @id;
START TRANSACTION;
CALL e12_change(@id, 5);        -- expect 1
CALL e12_change(@id, -100000);  -- expect 0
ROLLBACK;
SELECT book_id, stock FROM books WHERE book_id = @id;




SET @t = (SELECT price FROM books ORDER BY price LIMIT 1 OFFSET 2);
CALL e12_price(@t);
SELECT SUM(price < @t) AS below_count, SUM(price >= @t) AS at_or_above FROM books;

-- Revision: added a note for the Experiment 12 commit history test