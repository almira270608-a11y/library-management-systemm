-- ==========================================
-- LIBRARY MANAGEMENT SYSTEM
-- BUSINESS LOGIC 01. КІТАП БЕРУ ЖӘНЕ ҚАЙТАРУ
-- ==========================================
-- Ережелер:
--  * Оқырман статусы 'active' болуы керек
--  * Дана статусы 'available' болуы керек
--  * Бір оқырманда ең көбі 5 ашық қарыз
--  * Төленбеген айыппұл 3000 тг-ден аспауы керек
--  * Қайтару мерзімі әдетте 14 күн; кеш қайтарса 50 тг/күн айыппұл

-- 1. Кітап беру процедурасы
CREATE OR REPLACE PROCEDURE borrow_book(
    p_copy_id     INT,
    p_reader_id   INT,
    p_employee_id INT,
    p_days        INT DEFAULT 14
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_reader_status VARCHAR;
    v_copy_status   VARCHAR;
    v_open_loans    INT;
    v_unpaid        NUMERIC;
BEGIN
    SELECT status INTO v_reader_status
    FROM readers WHERE reader_id = p_reader_id;

    IF v_reader_status IS NULL THEN
        RAISE EXCEPTION 'Оқырман табылмады: %', p_reader_id;
    ELSIF v_reader_status <> 'active' THEN
        RAISE EXCEPTION 'Оқырман билеті белсенді емес (статус: %)', v_reader_status;
    END IF;

    SELECT status INTO v_copy_status
    FROM book_copies WHERE copy_id = p_copy_id
    FOR UPDATE;

    IF v_copy_status IS NULL THEN
        RAISE EXCEPTION 'Кітап данасы табылмады: %', p_copy_id;
    ELSIF v_copy_status <> 'available' THEN
        RAISE EXCEPTION 'Дана қолжетімсіз (статус: %)', v_copy_status;
    END IF;

    SELECT COUNT(*) INTO v_open_loans
    FROM borrowings
    WHERE reader_id = p_reader_id
      AND return_date IS NULL
      AND status IN ('active', 'overdue');

    IF v_open_loans >= 5 THEN
        RAISE EXCEPTION 'Лимит асып кетті: оқырманда % ашық қарыз бар', v_open_loans;
    END IF;

    SELECT COALESCE(SUM(fine_amount), 0) INTO v_unpaid
    FROM fines
    WHERE reader_id = p_reader_id AND status = 'unpaid';

    IF v_unpaid >= 3000 THEN
        RAISE EXCEPTION 'Төленбеген айыппұл тым көп: % тг', v_unpaid;
    END IF;

    INSERT INTO borrowings (copy_id, reader_id, employee_id, borrow_date, due_date, status)
    VALUES (p_copy_id, p_reader_id, p_employee_id, CURRENT_DATE, CURRENT_DATE + p_days, 'active');

    UPDATE book_copies SET status = 'borrowed' WHERE copy_id = p_copy_id;
END;
$$;


-- 2. Кітап қайтару процедурасы (қажет болса айыппұл автоматты қосылады)
CREATE OR REPLACE PROCEDURE return_book(
    p_borrowing_id INT,
    p_employee_id  INT,
    p_condition    VARCHAR DEFAULT 'good'      -- good / fair / poor
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_copy_id   INT;
    v_reader_id INT;
    v_due_date  DATE;
    v_return    DATE;
    v_days_late INT;
BEGIN
    SELECT copy_id, reader_id, due_date, return_date
    INTO v_copy_id, v_reader_id, v_due_date, v_return
    FROM borrowings
    WHERE borrowing_id = p_borrowing_id
    FOR UPDATE;

    IF v_copy_id IS NULL THEN
        RAISE EXCEPTION 'Қарыз жазбасы табылмады: %', p_borrowing_id;
    END IF;

    IF v_return IS NOT NULL THEN
        RAISE EXCEPTION 'Бұл кітап бұрын қайтарылған (%)', v_return;
    END IF;

    INSERT INTO returns (borrowing_id, return_date, employee_id, condition_on_return)
    VALUES (p_borrowing_id, CURRENT_DATE, p_employee_id, p_condition);

    UPDATE borrowings
    SET return_date = CURRENT_DATE,
        status = 'returned'
    WHERE borrowing_id = p_borrowing_id;

    -- Нашар жағдайдағы дана жөндеуге жіберіледі
    UPDATE book_copies
    SET status = CASE WHEN p_condition = 'poor' THEN 'maintenance' ELSE 'available' END,
        condition = CASE WHEN p_condition IN ('fair', 'poor') THEN p_condition ELSE condition END
    WHERE copy_id = v_copy_id;

    -- Кешіккені үшін айыппұл (50 тг/күн)
    v_days_late := CURRENT_DATE - v_due_date;
    IF v_days_late > 0 THEN
        INSERT INTO fines (borrowing_id, reader_id, fine_amount, fine_reason, fine_date, status, days_overdue)
        VALUES (p_borrowing_id, v_reader_id, v_days_late * 50, 'overdue', CURRENT_DATE, 'unpaid', v_days_late);
    END IF;

    -- Зақымдалған кітап үшін айыппұл
    IF p_condition = 'poor' THEN
        INSERT INTO fines (borrowing_id, reader_id, fine_amount, fine_reason, fine_date, status, days_overdue)
        VALUES (p_borrowing_id, v_reader_id, 1500, 'damaged', CURRENT_DATE, 'unpaid', 0);
    END IF;
END;
$$;


-- ==========================================
-- ТЕСТ (транзакция ішінде, нәтиже сақталмайды)
-- ==========================================
BEGIN;

DO $$
DECLARE
    v_copy   INT;
    v_reader INT;
    v_borrow INT;
BEGIN
    -- Қолжетімді дана мен жарамды оқырманды таңдау
    SELECT copy_id INTO v_copy
    FROM book_copies WHERE status = 'available' ORDER BY copy_id LIMIT 1;

    SELECT r.reader_id INTO v_reader
    FROM readers r
    WHERE r.status = 'active'
      AND NOT EXISTS (SELECT 1 FROM fines f WHERE f.reader_id = r.reader_id AND f.status = 'unpaid')
    ORDER BY r.reader_id LIMIT 1;

    -- 1) Кітап беру
    CALL borrow_book(v_copy, v_reader, 1, 14);
    SELECT MAX(borrowing_id) INTO v_borrow FROM borrowings;
    RAISE NOTICE 'Берілді: borrowing_id=%, copy_id=%, reader_id=%', v_borrow, v_copy, v_reader;

    -- 2) Мерзімін 20 күн кешіктіріп қайтарғандай етіп көрсету
    UPDATE borrowings
    SET borrow_date = CURRENT_DATE - 34, due_date = CURRENT_DATE - 20
    WHERE borrowing_id = v_borrow;

    CALL return_book(v_borrow, 1, 'good');
    RAISE NOTICE 'Қайтарылды: borrowing_id=%', v_borrow;
END;
$$;

-- Нәтиже: соңғы қарыз, оның айыппұлы және дананың статусы
SELECT b.borrowing_id, b.borrow_date, b.due_date, b.return_date, b.status
FROM borrowings b ORDER BY b.borrowing_id DESC LIMIT 1;

SELECT f.fine_id, f.fine_amount, f.fine_reason, f.days_overdue, f.status
FROM fines f ORDER BY f.fine_id DESC LIMIT 1;   -- күтілетіні: 1000 тг (20 күн x 50)

ROLLBACK;
