-- ==========================================
-- LIBRARY MANAGEMENT SYSTEM
-- 05. INDEXES
-- ==========================================

-- Readers
CREATE INDEX idx_readers_card_number ON readers(card_number);
CREATE INDEX idx_readers_status ON readers(status);
CREATE INDEX idx_readers_last_name ON readers(last_name);

-- Books
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_isbn ON books(isbn);
CREATE INDEX idx_books_category ON books(category_id);
CREATE INDEX idx_books_publisher ON books(publisher_id);

-- Book copies
CREATE INDEX idx_copies_book ON book_copies(book_id);
CREATE INDEX idx_copies_branch ON book_copies(branch_id);
CREATE INDEX idx_copies_status ON book_copies(status);
CREATE INDEX idx_copies_inventory ON book_copies(inventory_number);

-- Borrowings
CREATE INDEX idx_borrowings_reader ON borrowings(reader_id);
CREATE INDEX idx_borrowings_copy ON borrowings(copy_id);
CREATE INDEX idx_borrowings_status ON borrowings(status);
CREATE INDEX idx_borrowings_due_date ON borrowings(due_date);
CREATE INDEX idx_borrowings_borrow_date ON borrowings(borrow_date);

-- Reservations
CREATE INDEX idx_reservations_reader ON reservations(reader_id);
CREATE INDEX idx_reservations_book ON reservations(book_id);
CREATE INDEX idx_reservations_status ON reservations(status);

-- Fines
CREATE INDEX idx_fines_reader ON fines(reader_id);
CREATE INDEX idx_fines_status ON fines(status);
CREATE INDEX idx_fines_date ON fines(fine_date);

-- Payments
CREATE INDEX idx_payments_reader ON payments(reader_id);
CREATE INDEX idx_payments_date ON payments(payment_date);

-- Authors
CREATE INDEX idx_authors_last_name ON authors(last_name);

-- Book authors
CREATE INDEX idx_book_authors_author ON book_authors(author_id);
