-- ============================================================================
-- NODE 3: Islamabad - STORED PROCEDURES
-- Distributed Library Management System
-- ============================================================================
-- This script creates stored procedures for common library operations
-- Demonstrates transaction management and concurrency control
-- ============================================================================

-- ============================================================================
-- PROCEDURE: Borrow Book
-- ============================================================================
CREATE OR REPLACE FUNCTION borrow_book(
    p_member_id INT,
    p_book_id INT,
    p_branch_id INT DEFAULT 1
)
RETURNS TABLE (
    success BOOLEAN,
    message TEXT,
    transaction_id INT,
    due_date DATE
) AS $$
DECLARE
    v_available_copies INT;
    v_member_status VARCHAR;
    v_new_transaction_id INT;
    v_due_date DATE;
BEGIN
    -- Start transaction with serializable isolation
    SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
    
    -- Check if member exists and is active
    SELECT status INTO v_member_status
    FROM members
    WHERE member_id = p_member_id;
    
    IF v_member_status IS NULL THEN
        RETURN QUERY SELECT FALSE, 'Member not found'::TEXT, NULL::INT, NULL::DATE;
        RETURN;
    END IF;
    
    IF v_member_status != 'Active' THEN
        RETURN QUERY SELECT FALSE, 'Member account is not active'::TEXT, NULL::INT, NULL::DATE;
        RETURN;
    END IF;
    
    -- Check book availability with row-level lock
    SELECT available_copies INTO v_available_copies
    FROM books
    WHERE book_id = p_book_id AND branch_id = p_branch_id
    FOR UPDATE;
    
    IF v_available_copies IS NULL THEN
        RETURN QUERY SELECT FALSE, 'Book not found at this branch'::TEXT, NULL::INT, NULL::DATE;
        RETURN;
    END IF;
    
    IF v_available_copies <= 0 THEN
        RETURN QUERY SELECT FALSE, 'Book is not available'::TEXT, NULL::INT, NULL::DATE;
        RETURN;
    END IF;
    
    -- Calculate due date (14 days from now)
    v_due_date := CURRENT_DATE + INTERVAL '14 days';
    
    -- Create transaction record
    INSERT INTO transactions (member_id, book_id, branch_id, borrow_date, due_date, status)
    VALUES (p_member_id, p_book_id, p_branch_id, CURRENT_DATE, v_due_date, 'Borrowed')
    RETURNING transactions.transaction_id INTO v_new_transaction_id;
    
    -- Update book availability
    UPDATE books
    SET available_copies = available_copies - 1,
        updated_at = CURRENT_TIMESTAMP
    WHERE book_id = p_book_id AND branch_id = p_branch_id;
    
    RETURN QUERY SELECT TRUE, 'Book borrowed successfully'::TEXT, v_new_transaction_id, v_due_date;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION borrow_book IS 'Borrow a book with concurrency control';

-- ============================================================================
-- PROCEDURE: Return Book
-- ============================================================================
CREATE OR REPLACE FUNCTION return_book(
    p_transaction_id INT
)
RETURNS TABLE (
    success BOOLEAN,
    message TEXT,
    fine_amount DECIMAL
) AS $$
DECLARE
    v_book_id INT;
    v_branch_id INT;
    v_due_date DATE;
    v_days_overdue INT;
    v_fine DECIMAL := 0.00;
    v_status VARCHAR;
BEGIN
    -- Get transaction details
    SELECT book_id, branch_id, due_date, status
    INTO v_book_id, v_branch_id, v_due_date, v_status
    FROM transactions
    WHERE transaction_id = p_transaction_id;
    
    IF v_book_id IS NULL THEN
        RETURN QUERY SELECT FALSE, 'Transaction not found'::TEXT, 0.00::DECIMAL;
        RETURN;
    END IF;
    
    IF v_status = 'Returned' THEN
        RETURN QUERY SELECT FALSE, 'Book already returned'::TEXT, 0.00::DECIMAL;
        RETURN;
    END IF;
    
    -- Calculate fine if overdue (10 PKR per day)
    v_days_overdue := CURRENT_DATE - v_due_date;
    IF v_days_overdue > 0 THEN
        v_fine := v_days_overdue * 10.00;
    END IF;
    
    -- Update transaction
    UPDATE transactions
    SET return_date = CURRENT_DATE,
        fine_amount = v_fine,
        status = 'Returned'
    WHERE transaction_id = p_transaction_id;
    
    -- Update book availability
    UPDATE books
    SET available_copies = available_copies + 1,
        updated_at = CURRENT_TIMESTAMP
    WHERE book_id = v_book_id AND branch_id = v_branch_id;
    
    IF v_fine > 0 THEN
        RETURN QUERY SELECT TRUE, 
            format('Book returned. Fine: PKR %.2f (%s days overdue)', v_fine, v_days_overdue)::TEXT,
            v_fine;
    ELSE
        RETURN QUERY SELECT TRUE, 'Book returned successfully'::TEXT, 0.00::DECIMAL;
    END IF;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION return_book IS 'Return a borrowed book and calculate fines';

-- ============================================================================
-- PROCEDURE: Search Books
-- ============================================================================
CREATE OR REPLACE FUNCTION search_books(
    p_search_term VARCHAR,
    p_search_type VARCHAR DEFAULT 'title'
)
RETURNS TABLE (
    book_id INT,
    title VARCHAR,
    author VARCHAR,
    category VARCHAR,
    available_copies INT,
    total_copies INT
) AS $$
BEGIN
    IF p_search_type = 'title' THEN
        RETURN QUERY
        SELECT b.book_id, b.title, b.author, b.category, b.available_copies, b.total_copies
        FROM books b
        WHERE b.title ILIKE '%' || p_search_term || '%'
        ORDER BY b.title;
    ELSIF p_search_type = 'author' THEN
        RETURN QUERY
        SELECT b.book_id, b.title, b.author, b.category, b.available_copies, b.total_copies
        FROM books b
        WHERE b.author ILIKE '%' || p_search_term || '%'
        ORDER BY b.author, b.title;
    ELSIF p_search_type = 'category' THEN
        RETURN QUERY
        SELECT b.book_id, b.title, b.author, b.category, b.available_copies, b.total_copies
        FROM books b
        WHERE b.category ILIKE '%' || p_search_term || '%'
        ORDER BY b.category, b.title;
    ELSE
        RETURN QUERY
        SELECT b.book_id, b.title, b.author, b.category, b.available_copies, b.total_copies
        FROM books b
        WHERE b.title ILIKE '%' || p_search_term || '%'
           OR b.author ILIKE '%' || p_search_term || '%'
        ORDER BY b.title;
    END IF;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION search_books IS 'Search books by title, author, or category';

-- ============================================================================
-- PROCEDURE: Get Member Borrowing History
-- ============================================================================
CREATE OR REPLACE FUNCTION get_member_history(
    p_member_id INT
)
RETURNS TABLE (
    transaction_id INT,
    book_title VARCHAR,
    borrow_date DATE,
    due_date DATE,
    return_date DATE,
    fine_amount DECIMAL,
    status VARCHAR
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        t.transaction_id,
        b.title,
        t.borrow_date,
        t.due_date,
        t.return_date,
        t.fine_amount,
        t.status
    FROM transactions t
    JOIN books b ON t.book_id = b.book_id
    WHERE t.member_id = p_member_id
    ORDER BY t.borrow_date DESC;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION get_member_history IS 'Get borrowing history for a member';

-- ============================================================================
-- PROCEDURE: Get Overdue Books
-- ============================================================================
CREATE OR REPLACE FUNCTION get_overdue_books()
RETURNS TABLE (
    transaction_id INT,
    member_name VARCHAR,
    member_email VARCHAR,
    book_title VARCHAR,
    due_date DATE,
    days_overdue INT,
    fine_amount DECIMAL
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        t.transaction_id,
        m.first_name || ' ' || m.last_name AS member_name,
        m.email,
        b.title,
        t.due_date,
        (CURRENT_DATE - t.due_date)::INT AS days_overdue,
        ((CURRENT_DATE - t.due_date) * 10.00)::DECIMAL AS fine_amount
    FROM transactions t
    JOIN members m ON t.member_id = m.member_id
    JOIN books b ON t.book_id = b.book_id
    WHERE t.status IN ('Borrowed', 'Overdue')
      AND t.due_date < CURRENT_DATE
    ORDER BY t.due_date;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION get_overdue_books IS 'Get list of overdue books with fines';

-- ============================================================================
-- PROCEDURE: Get Branch Statistics
-- ============================================================================
CREATE OR REPLACE FUNCTION get_branch_statistics(
    p_branch_id INT DEFAULT 1
)
RETURNS TABLE (
    metric VARCHAR,
    value BIGINT
) AS $$
BEGIN
    RETURN QUERY
    SELECT 'Total Books'::VARCHAR, COUNT(*)::BIGINT FROM books WHERE branch_id = p_branch_id
    UNION ALL
    SELECT 'Available Books'::VARCHAR, SUM(available_copies)::BIGINT FROM books WHERE branch_id = p_branch_id
    UNION ALL
    SELECT 'Borrowed Books'::VARCHAR, COUNT(*)::BIGINT FROM transactions WHERE branch_id = p_branch_id AND status = 'Borrowed'
    UNION ALL
    SELECT 'Total Members'::VARCHAR, COUNT(*)::BIGINT FROM members WHERE city = (SELECT city FROM branches WHERE branch_id = p_branch_id)
    UNION ALL
    SELECT 'Active Transactions'::VARCHAR, COUNT(*)::BIGINT FROM transactions WHERE branch_id = p_branch_id AND status IN ('Borrowed', 'Overdue')
    UNION ALL
    SELECT 'Overdue Books'::VARCHAR, COUNT(*)::BIGINT FROM transactions WHERE branch_id = p_branch_id AND status = 'Overdue';
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION get_branch_statistics IS 'Get statistical summary for a branch';

-- ============================================================================
-- PROCEDURE: Add New Book
-- ============================================================================
CREATE OR REPLACE FUNCTION add_new_book(
    p_isbn VARCHAR,
    p_title VARCHAR,
    p_author VARCHAR,
    p_publisher VARCHAR,
    p_publication_year INT,
    p_category VARCHAR,
    p_total_copies INT DEFAULT 1,
    p_branch_id INT DEFAULT 1
)
RETURNS TABLE (
    success BOOLEAN,
    message TEXT,
    book_id INT
) AS $$
DECLARE
    v_new_book_id INT;
    v_catalog_exists BOOLEAN;
BEGIN
    -- Check if book exists in catalog
    SELECT EXISTS(SELECT 1 FROM catalog WHERE isbn = p_isbn) INTO v_catalog_exists;
    
    -- If not in catalog, add it
    IF NOT v_catalog_exists THEN
        INSERT INTO catalog (isbn, title, author, publisher, publication_year, category)
        VALUES (p_isbn, p_title, p_author, p_publisher, p_publication_year, p_category);
    END IF;
    
    -- Add book to branch inventory
    INSERT INTO books (branch_id, isbn, title, author, publisher, publication_year, category, total_copies, available_copies)
    VALUES (p_branch_id, p_isbn, p_title, p_author, p_publisher, p_publication_year, p_category, p_total_copies, p_total_copies)
    RETURNING books.book_id INTO v_new_book_id;
    
    RETURN QUERY SELECT TRUE, 'Book added successfully'::TEXT, v_new_book_id;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION add_new_book IS 'Add a new book to branch inventory';

-- ============================================================================
-- VERIFICATION
-- ============================================================================

-- List all stored procedures
SELECT 
    routine_name,
    routine_type,
    data_type as return_type
FROM information_schema.routines
WHERE routine_schema = 'public'
    AND routine_type = 'FUNCTION'
    AND routine_name IN (
        'borrow_book', 'return_book', 'search_books', 
        'get_member_history', 'get_overdue_books', 
        'get_branch_statistics', 'add_new_book'
    )
ORDER BY routine_name;

-- ============================================================================
-- SUCCESS MESSAGE
-- ============================================================================
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'NODE 3 (ISLAMABAD) - STORED PROCEDURES CREATED';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Procedures created:';
    RAISE NOTICE '  1. borrow_book() - Borrow a book';
    RAISE NOTICE '  2. return_book() - Return a book';
    RAISE NOTICE '  3. search_books() - Search books';
    RAISE NOTICE '  4. get_member_history() - Member history';
    RAISE NOTICE '  5. get_overdue_books() - Overdue list';
    RAISE NOTICE '  6. get_branch_statistics() - Branch stats';
    RAISE NOTICE '  7. add_new_book() - Add new book';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Features demonstrated:';
    RAISE NOTICE '  ✓ Transaction management';
    RAISE NOTICE '  ✓ Concurrency control (locks)';
    RAISE NOTICE '  ✓ Business logic encapsulation';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Next: Execute 05_triggers.sql';
    RAISE NOTICE '========================================';
END $$;

