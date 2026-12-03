-- ==========================================
-- BUSINESS LOGIC: Айыппұл есептеу
-- ==========================================

-- Функция: күндік ставка бойынша айыппұл есептеу
CREATE OR REPLACE FUNCTION calculate_overdue_fine(
    p_borrowing_id INTEGER,
    p_daily_rate NUMERIC DEFAULT 50.00
)
RETURNS NUMERIC AS $$
DECLARE
    v_due_date DATE;
    v_return_date DATE;
    v_days INTEGER;
    v_amount NUMERIC;
BEGIN
    SELECT due_date, COALESCE(return_date, CURRENT_DATE)
    INTO v_due_date, v_return_date
    FROM borrowings
    WHERE borrowing_id = p_borrowing_id;

    IF v_due_date IS NULL THEN
        RETURN 0;
    END IF;

    v_days := v_return_date - v_due_date;
    IF v_days <= 0 THEN
        RETURN 0;
    END IF;

    v_amount := v_days * p_daily_rate;
    RETURN v_amount;
END;
$$ LANGUAGE plpgsql;

-- Мысал: барлық overdue үшін айыппұл құру (егер жоқ болса)
-- INSERT INTO fines (borrowing_id, reader_id, fine_amount, fine_reason, days_overdue)
-- SELECT 
--     b.borrowing_id,
--     b.reader_id,
--     calculate_overdue_fine(b.borrowing_id),
--     'overdue',
--     CURRENT_DATE - b.due_date
-- FROM borrowings b
-- WHERE b.status = 'overdue'
--   AND NOT EXISTS (SELECT 1 FROM fines f WHERE f.borrowing_id = b.borrowing_id);

-- Тест
SELECT borrowing_id, calculate_overdue_fine(borrowing_id) AS calculated_fine
FROM borrowings
WHERE status = 'overdue'
LIMIT 5;
