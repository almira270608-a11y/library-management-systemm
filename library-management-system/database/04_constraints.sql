-- ==========================================
-- LIBRARY MANAGEMENT SYSTEM
-- 04. ADDITIONAL CONSTRAINTS
-- ==========================================

-- Due date must be after borrow date
ALTER TABLE borrowings
    ADD CONSTRAINT chk_borrow_due_date
    CHECK (due_date >= borrow_date);

-- Return date cannot be before borrow date
ALTER TABLE borrowings
    ADD CONSTRAINT chk_return_after_borrow
    CHECK (return_date IS NULL OR return_date >= borrow_date);

-- Fine amount must be positive
ALTER TABLE fines
    ADD CONSTRAINT chk_fine_amount_positive
    CHECK (fine_amount > 0);

-- Payment amount must be positive
ALTER TABLE payments
    ADD CONSTRAINT chk_payment_amount_positive
    CHECK (amount > 0);

-- Publication year reasonable
ALTER TABLE books
    ADD CONSTRAINT chk_publication_year
    CHECK (publication_year IS NULL OR (publication_year >= 1400 AND publication_year <= EXTRACT(YEAR FROM CURRENT_DATE) + 1));

-- Author birth/death years
ALTER TABLE authors
    ADD CONSTRAINT chk_author_years
    CHECK (death_year IS NULL OR birth_year IS NULL OR death_year >= birth_year);

-- Reservation expiry after reservation date
ALTER TABLE reservations
    ADD CONSTRAINT chk_reservation_dates
    CHECK (expiry_date IS NULL OR expiry_date >= reservation_date);

-- Inventory number format (simple)
-- (can be extended with more complex checks)
