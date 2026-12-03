-- ==========================================
-- LIBRARY MANAGEMENT SYSTEM
-- 03. PRIMARY & FOREIGN KEYS (already mostly in CREATE)
-- Additional FK constraints if needed
-- ==========================================

-- Employees → Branches
ALTER TABLE employees
    ADD CONSTRAINT fk_employees_branch
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
    ON DELETE RESTRICT ON UPDATE CASCADE;

-- Readers → Branches
ALTER TABLE readers
    ADD CONSTRAINT fk_readers_branch
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
    ON DELETE SET NULL ON UPDATE CASCADE;

-- Books → Publishers
ALTER TABLE books
    ADD CONSTRAINT fk_books_publisher
    FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id)
    ON DELETE SET NULL ON UPDATE CASCADE;

-- Books → Categories
ALTER TABLE books
    ADD CONSTRAINT fk_books_category
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
    ON DELETE SET NULL ON UPDATE CASCADE;

-- Book_Authors → Books & Authors
ALTER TABLE book_authors
    ADD CONSTRAINT fk_ba_book
    FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE book_authors
    ADD CONSTRAINT fk_ba_author
    FOREIGN KEY (author_id) REFERENCES authors(author_id)
    ON DELETE CASCADE ON UPDATE CASCADE;

-- Book_Copies → Books & Branches
ALTER TABLE book_copies
    ADD CONSTRAINT fk_copies_book
    FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE book_copies
    ADD CONSTRAINT fk_copies_branch
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
    ON DELETE RESTRICT ON UPDATE CASCADE;

-- Borrowings → Copies, Readers, Employees
ALTER TABLE borrowings
    ADD CONSTRAINT fk_borrowings_copy
    FOREIGN KEY (copy_id) REFERENCES book_copies(copy_id)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE borrowings
    ADD CONSTRAINT fk_borrowings_reader
    FOREIGN KEY (reader_id) REFERENCES readers(reader_id)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE borrowings
    ADD CONSTRAINT fk_borrowings_employee
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
    ON DELETE SET NULL ON UPDATE CASCADE;

-- Reservations
ALTER TABLE reservations
    ADD CONSTRAINT fk_reservations_book
    FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE reservations
    ADD CONSTRAINT fk_reservations_reader
    FOREIGN KEY (reader_id) REFERENCES readers(reader_id)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE reservations
    ADD CONSTRAINT fk_reservations_branch
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
    ON DELETE RESTRICT ON UPDATE CASCADE;

-- Returns
ALTER TABLE returns
    ADD CONSTRAINT fk_returns_borrowing
    FOREIGN KEY (borrowing_id) REFERENCES borrowings(borrowing_id)
    ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE returns
    ADD CONSTRAINT fk_returns_employee
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
    ON DELETE SET NULL ON UPDATE CASCADE;

-- Fines
ALTER TABLE fines
    ADD CONSTRAINT fk_fines_borrowing
    FOREIGN KEY (borrowing_id) REFERENCES borrowings(borrowing_id)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE fines
    ADD CONSTRAINT fk_fines_reader
    FOREIGN KEY (reader_id) REFERENCES readers(reader_id)
    ON DELETE RESTRICT ON UPDATE CASCADE;

-- Payments
ALTER TABLE payments
    ADD CONSTRAINT fk_payments_reader
    FOREIGN KEY (reader_id) REFERENCES readers(reader_id)
    ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE payments
    ADD CONSTRAINT fk_payments_fine
    FOREIGN KEY (fine_id) REFERENCES fines(fine_id)
    ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE payments
    ADD CONSTRAINT fk_payments_employee
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
    ON DELETE SET NULL ON UPDATE CASCADE;
