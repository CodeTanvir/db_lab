-- Experiment 12
-- Task 1: Book lookup using session variables

USE library_lab;

SET @book_id = 1;
SET @title = NULL;
SET @price = NULL;
SET @stock = NULL;

SELECT title, price, stock
INTO @title, @price, @stock
FROM books
WHERE book_id = @book_id;

SELECT @book_id AS book_id,
       @title AS title,
       @price AS price,
       @stock AS stock;


-- Task 2: Stored procedure for book lookup

DELIMITER //

CREATE PROCEDURE e12_book_lookup(IN p_book_id INT)
BEGIN
    DECLARE v_title VARCHAR(255);
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_stock INT;
    DECLARE v_found BOOLEAN DEFAULT TRUE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_found = FALSE;

    SELECT title, price, stock
    INTO v_title, v_price, v_stock
    FROM books
    WHERE book_id = p_book_id;

    IF v_found THEN
        SELECT p_book_id AS book_id,
               v_title AS title,
               v_price AS price,
               v_stock AS stock;
    ELSE
        SELECT p_book_id AS book_id,
               'Book not found' AS message;
    END IF;
END //


-- Task 3: Cursor to count books and total stock

CREATE PROCEDURE e12_book_cursor()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_stock INT DEFAULT 0;
    DECLARE v_book_count INT DEFAULT 0;
    DECLARE v_total_stock INT DEFAULT 0;

    DECLARE book_cursor CURSOR FOR
        SELECT stock FROM books;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = TRUE;

    OPEN book_cursor;

    read_books: LOOP
        FETCH book_cursor INTO v_stock;

        IF v_done THEN
            LEAVE read_books;
        END IF;

        SET v_book_count = v_book_count + 1;
        SET v_total_stock = v_total_stock + IFNULL(v_stock, 0);
    END LOOP;

    CLOSE book_cursor;

    SELECT v_book_count AS total_books,
           v_total_stock AS total_stock;
END //

DELIMITER ;


-- Task 2 tests
CALL e12_book_lookup(1);
CALL e12_book_lookup(99999);

-- Task 3 test
CALL e12_book_cursor();
