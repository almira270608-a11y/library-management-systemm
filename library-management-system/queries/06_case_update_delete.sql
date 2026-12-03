-- ==========================================
-- 06. CASE WHEN + UPDATE + DELETE + ALTER
-- ==========================================

-- ========== CASE WHEN ==========

-- 1. Оқырмандарды сегменттеу (белсенділік бойынша)
SELECT card_number, first_name, last_name,
       CASE 
           WHEN status = 'active' THEN 'Белсенді'
           WHEN status = 'blocked' THEN 'Бұғатталған'
           ELSE 'Белсенді емес'
       END AS status_kz
FROM readers
LIMIT 15;

-- 2. Айыппұл деңгейі
SELECT fine_id, fine_amount,
       CASE 
           WHEN fine_amount < 500 THEN 'Төмен'
           WHEN fine_amount BETWEEN 500 AND 1500 THEN 'Орташа'
           ELSE 'Жоғары'
       END AS fine_level
FROM fines;

-- 3. Кітап даналарының жағдайы
SELECT inventory_number, status,
       CASE status
           WHEN 'available' THEN 'Қолжетімді'
           WHEN 'borrowed' THEN 'Қарызда'
           WHEN 'reserved' THEN 'Брондалған'
           WHEN 'maintenance' THEN 'Жөндеуде'
           WHEN 'lost' THEN 'Жоғалған'
           ELSE 'Басқа'
       END AS status_kz
FROM book_copies
LIMIT 20;

-- 4. Қарыз статусы + мерзім
SELECT borrowing_id, due_date, status,
       CASE 
           WHEN status = 'returned' THEN 'Қайтарылған'
           WHEN status = 'active' AND due_date >= CURRENT_DATE THEN 'Мерзімінде'
           WHEN status = 'active' AND due_date < CURRENT_DATE THEN 'Мерзімі өтіп кеткен (active)'
           WHEN status = 'overdue' THEN 'Кешіктірілген'
           ELSE status
       END AS detailed_status
FROM borrowings
ORDER BY due_date
LIMIT 20;

-- ========== UPDATE ==========

-- 5. Мерзімі өткен қарыздарды 'overdue' деп жаңарту
UPDATE borrowings
SET status = 'overdue'
WHERE status = 'active' 
  AND due_date < CURRENT_DATE
  AND return_date IS NULL;

-- 6. Бұғатталған оқырмандардың статусын тексеру / жаңарту мысалы
-- (тест үшін бір оқырманды белсенді ету)
UPDATE readers
SET status = 'active'
WHERE card_number = 'R-2019-0013'
  AND status = 'blocked';

-- ========== DELETE ==========

-- 7. Ескі жойылған брондауларды өшіру (мысал)
-- DELETE FROM reservations
-- WHERE status = 'expired' AND reservation_date < CURRENT_DATE - INTERVAL '1 year';

-- Қауіпсіз мысал: ештеңе жоймаймыз, тек көрсету
SELECT COUNT(*) AS expired_reservations_to_delete
FROM reservations
WHERE status = 'expired';

-- ========== ALTER TABLE ==========

-- 8. Жаңа баған қосу (мысал)
ALTER TABLE readers
ADD COLUMN IF NOT EXISTS notes TEXT;

-- 9. Баған түрін өзгерту / default қосу
ALTER TABLE borrowings
ALTER COLUMN notes SET DEFAULT '';

-- 10. DROP (мысал – notes бағанын өшіру, егер керек болса)
-- ALTER TABLE readers DROP COLUMN IF EXISTS notes;
