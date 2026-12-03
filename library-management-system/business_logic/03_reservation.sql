-- ==========================================
-- LIBRARY MANAGEMENT SYSTEM
-- BUSINESS LOGIC 03. БРОНДАУ
-- ==========================================
-- Ережелер:
--  * Брондау тек қолжетімді данасы жоқ кітапқа жасалады
--  * Бір оқырман бір кітапқа бір ғана 'pending' бронь жасай алады
--  * Бронь мерзімі 7 күн

-- 1. Брондау функциясы (reservation_id қайтарады)
CREATE OR REPLACE FUNCTION create_reservation(
    p_book_id   INT,
    p_reader_id INT,
    p_branch_id INT
)
RETURNS INT
LANGUAGE plpgsql
AS $$
DECLARE
    v_status    VARCHAR;
    v_available INT;
    v_new_id    INT;
BEGIN
    SELECT status INTO v_status FROM readers WHERE reader_id = p_reader_id;
    IF v_status IS DISTINCT FROM 'active' THEN
        RAISE EXCEPTION 'Оқырман белсенді емес немесе табылмады: %', p_reader_id;
    END IF;

    SELECT COUNT(*) INTO v_available
    FROM book_copies
    WHERE book_id = p_book_id AND status = 'available';

    IF v_available > 0 THEN
        RAISE EXCEPTION 'Кітаптың қолжетімді данасы бар (%), брондаудың қажеті жоқ', v_available;
    END IF;

    IF EXISTS (SELECT 1 FROM reservations
               WHERE book_id = p_book_id AND reader_id = p_reader_id AND status = 'pending') THEN
        RAISE EXCEPTION 'Бұл кітапқа бронь бұрын жасалған';
    END IF;

    INSERT INTO reservations (book_id, reader_id, branch_id, reservation_date, expiry_date, status)
    VALUES (p_book_id, p_reader_id, p_branch_id, CURRENT_DATE, CURRENT_DATE + 7, 'pending')
    RETURNING reservation_id INTO v_new_id;

    RETURN v_new_id;
END;
$$;


-- 2. Мерзімі өткен брондауларды жабу
CREATE OR REPLACE PROCEDURE expire_old_reservations()
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE reservations
    SET status = 'expired'
    WHERE status = 'pending'
      AND expiry_date < CURRENT_DATE;
END;
$$;


-- 3. Күтіп тұрған бронь бойынша дана босаған оқырмандар (хабарлама жіберу тізімі)
SELECT
    rs.reservation_id,
    r.card_number,
    r.first_name || ' ' || r.last_name AS reader_name,
    r.phone,
    bk.title,
    rs.expiry_date,
    COUNT(bc.copy_id) AS available_copies
FROM reservations rs
JOIN readers r  ON r.reader_id = rs.reader_id
JOIN books bk   ON bk.book_id = rs.book_id
JOIN book_copies bc ON bc.book_id = rs.book_id AND bc.status = 'available'
WHERE rs.status = 'pending'
  AND rs.expiry_date >= CURRENT_DATE
GROUP BY rs.reservation_id, r.card_number, r.first_name, r.last_name, r.phone, bk.title, rs.expiry_date
ORDER BY rs.expiry_date;


-- 4. Брондау статустары бойынша статистика
SELECT status, COUNT(*) AS reservations_count
FROM reservations
GROUP BY status
ORDER BY reservations_count DESC;


-- ==========================================
-- ТЕСТ (транзакция ішінде, нәтиже сақталмайды)
-- ==========================================
BEGIN;

-- Барлық даналары қарызда тұрған кітапты табамыз
CREATE TEMP TABLE _res_demo ON COMMIT DROP AS
SELECT
    (SELECT b.book_id FROM books b
     WHERE EXISTS (SELECT 1 FROM book_copies c WHERE c.book_id = b.book_id)
       AND NOT EXISTS (SELECT 1 FROM book_copies c WHERE c.book_id = b.book_id AND c.status = 'available')
     ORDER BY b.book_id LIMIT 1) AS book_id,
    NULL::INT AS reader_id;

-- Егер мұндай кітап жоқ болса, тест үшін бір кітаптың даналарын уақытша 'borrowed' етеміз
UPDATE book_copies SET status = 'borrowed'
WHERE book_id = 1 AND status = 'available'
  AND (SELECT book_id FROM _res_demo) IS NULL;

UPDATE _res_demo SET book_id = 1 WHERE book_id IS NULL;

-- Осы кітапқа әлі бронь жасамаған белсенді оқырманды таңдаймыз
UPDATE _res_demo d
SET reader_id = (
    SELECT r.reader_id FROM readers r
    WHERE r.status = 'active'
      AND NOT EXISTS (SELECT 1 FROM reservations x
                      WHERE x.reader_id = r.reader_id AND x.book_id = d.book_id AND x.status = 'pending')
    ORDER BY r.reader_id DESC LIMIT 1
);

SELECT create_reservation((SELECT book_id FROM _res_demo), (SELECT reader_id FROM _res_demo), 1) AS new_reservation_id;

SELECT * FROM reservations ORDER BY reservation_id DESC LIMIT 1;

ROLLBACK;
