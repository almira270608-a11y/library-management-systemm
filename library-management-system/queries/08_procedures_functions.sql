-- ==========================================
-- LIBRARY MANAGEMENT SYSTEM
-- 08. FUNCTIONS AND PROCEDURES
-- ==========================================

-- 1. Оқырманның қазіргі белсенді қарыз саны
CREATE OR REPLACE FUNCTION get_reader_active_loans(p_reader_id INT)
RETURNS INT
LANGUAGE plpgsql
AS $$
DECLARE
    v_count INT;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM borrowings
    WHERE reader_id = p_reader_id
      AND return_date IS NULL
      AND status IN ('active', 'overdue');

    RETURN v_count;
END;
$$;

-- Тексеру
SELECT get_reader_active_loans(1);


-- 2. Кітаптың қолжетімді даналар саны
CREATE OR REPLACE FUNCTION get_book_available_copies(p_book_id INT)
RETURNS INT
LANGUAGE plpgsql
AS $$
DECLARE
    v_count INT;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM book_copies
    WHERE book_id = p_book_id
      AND status = 'available';

    RETURN v_count;
END;
$$;

-- Тексеру
SELECT get_book_available_copies(1);


-- 3. Оқырманның төленбеген айыппұлдарының жалпы сомасы
CREATE OR REPLACE FUNCTION get_reader_unpaid_fines(p_reader_id INT)
RETURNS NUMERIC
LANGUAGE plpgsql
AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(fine_amount), 0)
    INTO v_total
    FROM fines
    WHERE reader_id = p_reader_id
      AND status = 'unpaid';

    RETURN v_total;
END;
$$;

-- Тексеру
SELECT get_reader_unpaid_fines(8);


-- 4. Кітап атауы бойынша авторлар тізімі (бір жолға біріктіру)
CREATE OR REPLACE FUNCTION get_book_authors(p_book_id INT)
RETURNS TEXT
LANGUAGE sql
AS $$
    SELECT STRING_AGG(a.first_name || ' ' || a.last_name, ', ' ORDER BY ba.author_order)
    FROM book_authors ba
    JOIN authors a ON a.author_id = ba.author_id
    WHERE ba.book_id = p_book_id;
$$;

-- Тексеру
SELECT book_id, title, get_book_authors(book_id) AS authors
FROM books
ORDER BY book_id
LIMIT 10;


-- 5. Процедура: айыппұлды төлеу (fines + payments бірге жаңарады)
CREATE OR REPLACE PROCEDURE pay_fine(
    p_fine_id     INT,
    p_method      VARCHAR DEFAULT 'cash',
    p_employee_id INT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_reader_id INT;
    v_amount    NUMERIC;
    v_status    VARCHAR;
BEGIN
    SELECT reader_id, fine_amount, status
    INTO v_reader_id, v_amount, v_status
    FROM fines
    WHERE fine_id = p_fine_id
    FOR UPDATE;

    IF v_reader_id IS NULL THEN
        RAISE EXCEPTION 'Айыппұл табылмады: %', p_fine_id;
    END IF;

    IF v_status <> 'unpaid' THEN
        RAISE EXCEPTION 'Айыппұл төленбеген күйде емес (статус: %)', v_status;
    END IF;

    INSERT INTO payments (reader_id, fine_id, amount, payment_method, employee_id, receipt_number, notes)
    VALUES (v_reader_id, p_fine_id, v_amount, p_method, p_employee_id,
            'RCP-P-' || LPAD(p_fine_id::text, 5, '0'), 'Айыппұл төлемі (pay_fine)');

    UPDATE fines SET status = 'paid' WHERE fine_id = p_fine_id;
END;
$$;

-- Тексеру (транзакция ішінде, нәтиже сақталмайды)
BEGIN;
DO $$
DECLARE
    v_fine INT;
BEGIN
    SELECT MIN(fine_id) INTO v_fine FROM fines WHERE status = 'unpaid';
    CALL pay_fine(v_fine, 'card', 1);
END;
$$;
SELECT f.fine_id, f.status, p.amount, p.payment_method, p.receipt_number
FROM payments p
JOIN fines f ON f.fine_id = p.fine_id
WHERE p.receipt_number LIKE 'RCP-P-%';
ROLLBACK;
