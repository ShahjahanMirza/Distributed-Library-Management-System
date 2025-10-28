-- ============================================================================
-- NODE 3: Islamabad - TRIGGERS
-- Distributed Library Management System
-- ============================================================================
-- This script creates triggers for data integrity and automation
-- ============================================================================

-- ============================================================================
-- TRIGGER: Update Book Timestamp
-- ============================================================================
CREATE OR REPLACE FUNCTION update_book_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_update_book_timestamp ON books;
CREATE TRIGGER trg_update_book_timestamp
    BEFORE UPDATE ON books
    FOR EACH ROW
    EXECUTE FUNCTION update_book_timestamp();

COMMENT ON FUNCTION update_book_timestamp IS 'Automatically update timestamp on book changes';

-- ============================================================================
-- TRIGGER: Update Catalog Timestamp
-- ============================================================================
CREATE OR REPLACE FUNCTION update_catalog_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_update_catalog_timestamp ON catalog;
CREATE TRIGGER trg_update_catalog_timestamp
    BEFORE UPDATE ON catalog
    FOR EACH ROW
    EXECUTE FUNCTION update_catalog_timestamp();

-- ============================================================================
-- TRIGGER: Auto-update Overdue Status
-- ============================================================================
CREATE OR REPLACE FUNCTION check_overdue_status()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'Borrowed' AND NEW.due_date < CURRENT_DATE THEN
        NEW.status = 'Overdue';
        NEW.fine_amount = (CURRENT_DATE - NEW.due_date) * 10.00;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_check_overdue ON transactions;
CREATE TRIGGER trg_check_overdue
    BEFORE INSERT OR UPDATE ON transactions
    FOR EACH ROW
    EXECUTE FUNCTION check_overdue_status();

COMMENT ON FUNCTION check_overdue_status IS 'Automatically mark transactions as overdue and calculate fines';

-- ============================================================================
-- TRIGGER: Validate Book Availability
-- ============================================================================
CREATE OR REPLACE FUNCTION validate_book_availability()
RETURNS TRIGGER AS $$
DECLARE
    v_available INT;
BEGIN
    SELECT available_copies INTO v_available
    FROM books
    WHERE book_id = NEW.book_id AND branch_id = NEW.branch_id;
    
    IF v_available IS NULL THEN
        RAISE EXCEPTION 'Book not found at this branch';
    END IF;
    
    IF v_available <= 0 AND NEW.status = 'Borrowed' THEN
        RAISE EXCEPTION 'Book is not available for borrowing';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_validate_availability ON transactions;
CREATE TRIGGER trg_validate_availability
    BEFORE INSERT ON transactions
    FOR EACH ROW
    WHEN (NEW.status = 'Borrowed')
    EXECUTE FUNCTION validate_book_availability();

COMMENT ON FUNCTION validate_book_availability IS 'Validate book availability before creating transaction';

-- ============================================================================
-- TRIGGER: Prevent Negative Available Copies
-- ============================================================================
CREATE OR REPLACE FUNCTION prevent_negative_copies()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.available_copies < 0 THEN
        RAISE EXCEPTION 'Available copies cannot be negative';
    END IF;
    
    IF NEW.available_copies > NEW.total_copies THEN
        RAISE EXCEPTION 'Available copies cannot exceed total copies';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_prevent_negative_copies ON books;
CREATE TRIGGER trg_prevent_negative_copies
    BEFORE INSERT OR UPDATE ON books
    FOR EACH ROW
    EXECUTE FUNCTION prevent_negative_copies();

COMMENT ON FUNCTION prevent_negative_copies IS 'Ensure book copy counts are valid';

-- ============================================================================
-- TRIGGER: Log Member Registration
-- ============================================================================
CREATE TABLE IF NOT EXISTS member_audit_log (
    log_id SERIAL PRIMARY KEY,
    member_id INT,
    action VARCHAR(20),
    old_status VARCHAR(20),
    new_status VARCHAR(20),
    changed_by VARCHAR(100),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION log_member_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO member_audit_log (member_id, action, new_status)
        VALUES (NEW.member_id, 'REGISTERED', NEW.status);
    ELSIF TG_OP = 'UPDATE' AND OLD.status != NEW.status THEN
        INSERT INTO member_audit_log (member_id, action, old_status, new_status)
        VALUES (NEW.member_id, 'STATUS_CHANGE', OLD.status, NEW.status);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_log_member_changes ON members;
CREATE TRIGGER trg_log_member_changes
    AFTER INSERT OR UPDATE ON members
    FOR EACH ROW
    EXECUTE FUNCTION log_member_changes();

COMMENT ON FUNCTION log_member_changes IS 'Audit log for member status changes';

-- ============================================================================
-- TRIGGER: Sync Catalog with Books
-- ============================================================================
CREATE OR REPLACE FUNCTION sync_catalog_on_book_insert()
RETURNS TRIGGER AS $$
BEGIN
    -- If book's ISBN not in catalog, add it
    IF NOT EXISTS (SELECT 1 FROM catalog WHERE isbn = NEW.isbn) THEN
        INSERT INTO catalog (isbn, title, author, publisher, publication_year, category)
        VALUES (NEW.isbn, NEW.title, NEW.author, NEW.publisher, NEW.publication_year, NEW.category);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_sync_catalog ON books;
CREATE TRIGGER trg_sync_catalog
    BEFORE INSERT ON books
    FOR EACH ROW
    EXECUTE FUNCTION sync_catalog_on_book_insert();

COMMENT ON FUNCTION sync_catalog_on_book_insert IS 'Automatically add new books to catalog';

-- ============================================================================
-- VERIFICATION
-- ============================================================================

-- List all triggers
SELECT 
    trigger_name,
    event_manipulation,
    event_object_table,
    action_timing
FROM information_schema.triggers
WHERE trigger_schema = 'public'
    AND event_object_table IN ('books', 'members', 'transactions', 'catalog')
ORDER BY event_object_table, trigger_name;

-- List trigger functions
SELECT 
    routine_name,
    routine_type
FROM information_schema.routines
WHERE routine_schema = 'public'
    AND (routine_name LIKE '%timestamp%' 
         OR routine_name LIKE '%overdue%'
         OR routine_name LIKE '%availability%'
         OR routine_name LIKE '%negative%'
         OR routine_name LIKE '%member%'
         OR routine_name LIKE '%catalog%')
    AND routine_type = 'FUNCTION'
ORDER BY routine_name;

-- ============================================================================
-- SUCCESS MESSAGE
-- ============================================================================
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'NODE 3 (ISLAMABAD) - TRIGGERS CREATED';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Triggers created:';
    RAISE NOTICE '  1. Update book timestamp';
    RAISE NOTICE '  2. Update catalog timestamp';
    RAISE NOTICE '  3. Auto-update overdue status';
    RAISE NOTICE '  4. Validate book availability';
    RAISE NOTICE '  5. Prevent negative copies';
    RAISE NOTICE '  6. Log member changes';
    RAISE NOTICE '  7. Sync catalog with books';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Features demonstrated:';
    RAISE NOTICE '  ✓ Data integrity enforcement';
    RAISE NOTICE '  ✓ Automatic calculations';
    RAISE NOTICE '  ✓ Audit logging';
    RAISE NOTICE '  ✓ Data synchronization';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'NODE 3 (ISLAMABAD) SETUP COMPLETE!';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Now setup Node 2 (Lahore) and Node 3 (Islamabad)';
    RAISE NOTICE 'using their respective SQL scripts';
    RAISE NOTICE '========================================';
END $$;

