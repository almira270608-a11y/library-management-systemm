-- ==========================================
-- LIBRARY MANAGEMENT SYSTEM
-- BUSINESS LOGIC 04. КІТАП ДАНАЛАРЫН ТҮГЕНДЕУ (INVENTORY)
-- ==========================================

-- 1. Филиалдар бойынша қор жағдайы
SELECT
    br.branch_name,
    COUNT(*)                                          AS total_copies,
    COUNT(*) FILTER (WHERE bc.status = 'available')   AS available,
    COUNT(*) FILTER (WHERE bc.status = 'borrowed')    AS borrowed,
    COUNT(*) FILTER (WHERE bc.status = 'reserved')    AS reserved,
    COUNT(*) FILTER (WHERE bc.status = 'maintenance') AS maintenance,
    COUNT(*) FILTER (WHERE bc.status = 'lost')        AS lost,
    COUNT(*) FILTER (WHERE bc.status = 'written_off') AS written_off
FROM book_copies bc
JOIN branches br ON br.branch_id = bc.branch_id
GROUP BY br.branch_id, br.branch_name
ORDER BY total_copies DESC;

-- 2. Жағдайы бойынша даналар (condition)
SELECT condition, COUNT(*) AS copies,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS percent
FROM book_copies
GROUP BY condition
ORDER BY copies DESC;

-- 3. Түгендеу кезінде тексерілетін сәйкессіздіктер
--    3.1 Статусы 'borrowed', бірақ ашық қарызы жоқ даналар
SELECT bc.copy_id, bc.inventory_number, bc.status
FROM book_copies bc
WHERE bc.status = 'borrowed'
  AND NOT EXISTS (SELECT 1 FROM borrowings b
                  WHERE b.copy_id = bc.copy_id
                    AND b.return_date IS NULL
                    AND b.status IN ('active', 'overdue'));

--    3.2 Ашық қарызы бар, бірақ статусы 'borrowed' емес даналар
SELECT bc.copy_id, bc.inventory_number, bc.status
FROM book_copies bc
WHERE bc.status <> 'borrowed'
  AND EXISTS (SELECT 1 FROM borrowings b
              WHERE b.copy_id = bc.copy_id
                AND b.return_date IS NULL
                AND b.status IN ('active', 'overdue'));

--    3.3 Бір данада бірнеше ашық қарыз (қате болмауы керек)
SELECT copy_id, COUNT(*) AS open_loans
FROM borrowings
WHERE return_date IS NULL AND status IN ('active', 'overdue')
GROUP BY copy_id
HAVING COUNT(*) > 1
ORDER BY open_loans DESC;

-- 4. Жөндеуге немесе есептен шығаруға үміткер даналар
SELECT bc.inventory_number, bk.title, br.branch_name, bc.condition, bc.status,
       COUNT(b.borrowing_id) AS times_borrowed
FROM book_copies bc
JOIN books bk ON bk.book_id = bc.book_id
JOIN branches br ON br.branch_id = bc.branch_id
LEFT JOIN borrowings b ON b.copy_id = bc.copy_id
WHERE bc.condition IN ('fair', 'poor')
  AND bc.status NOT IN ('lost', 'written_off')
GROUP BY bc.copy_id, bc.inventory_number, bk.title, br.branch_name, bc.condition, bc.status
ORDER BY bc.condition DESC, times_borrowed DESC
LIMIT 20;

-- 5. Жоғалған даналар және олардың құны
SELECT bc.inventory_number, bk.title, br.branch_name, bc.price
FROM book_copies bc
JOIN books bk ON bk.book_id = bc.book_id
JOIN branches br ON br.branch_id = bc.branch_id
WHERE bc.status = 'lost'
ORDER BY bc.price DESC;

-- 6. Процедура: даналарды есептен шығару (write-off)
CREATE OR REPLACE PROCEDURE write_off_copy(p_copy_id INT)
LANGUAGE plpgsql
AS $$
DECLARE
    v_status VARCHAR;
BEGIN
    SELECT status INTO v_status FROM book_copies WHERE copy_id = p_copy_id FOR UPDATE;

    IF v_status IS NULL THEN
        RAISE EXCEPTION 'Дана табылмады: %', p_copy_id;
    ELSIF v_status = 'borrowed' THEN
        RAISE EXCEPTION 'Қарызда тұрған данаға есептен шығару жасауға болмайды';
    END IF;

    UPDATE book_copies SET status = 'written_off' WHERE copy_id = p_copy_id;
END;
$$;

-- 7. Функция: филиалдың қор есебі
CREATE OR REPLACE FUNCTION branch_inventory_report(p_branch_id INT)
RETURNS TABLE (status VARCHAR, copies BIGINT, total_value NUMERIC)
LANGUAGE sql
AS $$
    SELECT bc.status, COUNT(*), COALESCE(SUM(bc.price), 0)
    FROM book_copies bc
    WHERE bc.branch_id = p_branch_id
    GROUP BY bc.status
    ORDER BY COUNT(*) DESC;
$$;

SELECT * FROM branch_inventory_report(1);

-- Тест (транзакция ішінде, нәтиже сақталмайды)
BEGIN;
DO $$
DECLARE
    v_copy INT;
BEGIN
    SELECT copy_id INTO v_copy
    FROM book_copies
    WHERE status = 'available'
    ORDER BY (condition = 'poor') DESC, copy_id
    LIMIT 1;

    CALL write_off_copy(v_copy);
END;
$$;
SELECT status, COUNT(*) AS copies FROM book_copies GROUP BY status ORDER BY status;
ROLLBACK;
