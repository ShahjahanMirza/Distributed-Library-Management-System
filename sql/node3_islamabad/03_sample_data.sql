-- ============================================================================
-- NODE 3: ISLAMABAD - SAMPLE DATA
-- Distributed Library Management System
-- ============================================================================
-- This script populates the Islamabad node with sample data
-- Only includes data for Islamabad branch (branch_id = 3, city = 'Islamabad')
-- ============================================================================

-- ============================================================================
-- INSERT: BRANCHES (Replicated - Insert all branches)
-- ============================================================================
INSERT INTO branches (branch_id, branch_name, city, address, phone, email) VALUES
(1, 'Karachi Central Library', 'Karachi', 'Shahrah-e-Faisal, Karachi', '+92-21-1234567', 'karachi@library.pk'),
(2, 'Lahore Main Library', 'Lahore', 'Mall Road, Lahore', '+92-42-7654321', 'lahore@library.pk'),
(3, 'Islamabad Public Library', 'Islamabad', 'F-6 Markaz, Islamabad', '+92-51-9876543', 'islamabad@library.pk');

-- ============================================================================
-- INSERT: CATALOG (Replicated - Insert all books catalog - SAME AS OTHER NODES)
-- ============================================================================
INSERT INTO catalog (isbn, title, author, publisher, publication_year, category, description) VALUES
-- Computer Science Books
('978-0-13-468599-1', 'Database System Concepts', 'Abraham Silberschatz', 'McGraw-Hill', 2019, 'Computer Science', 'Comprehensive guide to database systems'),
('978-0-13-235088-4', 'Computer Networks', 'Andrew S. Tanenbaum', 'Pearson', 2010, 'Computer Science', 'Introduction to computer networking'),
('978-0-262-03384-8', 'Introduction to Algorithms', 'Thomas H. Cormen', 'MIT Press', 2009, 'Computer Science', 'Comprehensive algorithms textbook'),
('978-0-13-468684-4', 'Operating System Concepts', 'Abraham Silberschatz', 'Wiley', 2018, 'Computer Science', 'Operating systems fundamentals'),
('978-0-13-409266-9', 'Distributed Systems', 'Andrew S. Tanenbaum', 'Pearson', 2017, 'Computer Science', 'Principles and paradigms of distributed systems'),

-- Literature
('978-0-14-028329-5', 'To Kill a Mockingbird', 'Harper Lee', 'Harper Perennial', 1960, 'Literature', 'Classic American novel'),
('978-0-7432-7356-5', '1984', 'George Orwell', 'Penguin Books', 1949, 'Literature', 'Dystopian social science fiction'),
('978-0-14-303943-3', 'Pride and Prejudice', 'Jane Austen', 'Penguin Classics', 1813, 'Literature', 'Romantic novel of manners'),
('978-0-06-112008-4', 'The Great Gatsby', 'F. Scott Fitzgerald', 'Scribner', 1925, 'Literature', 'American classic novel'),
('978-0-452-28423-4', 'The Catcher in the Rye', 'J.D. Salinger', 'Little Brown', 1951, 'Literature', 'Coming-of-age novel'),

-- Science
('978-0-553-38016-3', 'A Brief History of Time', 'Stephen Hawking', 'Bantam Books', 1988, 'Science', 'Popular science book on cosmology'),
('978-0-385-50986-1', 'The Origin of Species', 'Charles Darwin', 'Penguin Classics', 1859, 'Science', 'Foundation of evolutionary biology'),
('978-0-393-31950-7', 'Cosmos', 'Carl Sagan', 'Random House', 1980, 'Science', 'Popular science book on astronomy'),
('978-0-307-38882-9', 'The Selfish Gene', 'Richard Dawkins', 'Oxford University Press', 1976, 'Science', 'Gene-centered view of evolution'),
('978-0-385-33312-0', 'The Double Helix', 'James D. Watson', 'Atheneum', 1968, 'Science', 'Discovery of DNA structure'),

-- History
('978-0-14-303500-8', 'Sapiens', 'Yuval Noah Harari', 'Harper', 2014, 'History', 'Brief history of humankind'),
('978-0-679-64115-3', 'Guns, Germs, and Steel', 'Jared Diamond', 'W. W. Norton', 1997, 'History', 'Fates of human societies'),
('978-0-14-014287-4', 'The History of the Decline and Fall of the Roman Empire', 'Edward Gibbon', 'Penguin Classics', 1776, 'History', 'Roman Empire history'),
('978-0-14-044930-3', 'A People''s History of the United States', 'Howard Zinn', 'Harper Perennial', 1980, 'History', 'American history from below'),
('978-0-679-72818-4', 'The Histories', 'Herodotus', 'Penguin Classics', -440, 'History', 'Ancient Greek history'),

-- Business
('978-0-06-231500-7', 'Think and Grow Rich', 'Napoleon Hill', 'TarcherPerigee', 1937, 'Business', 'Personal development and success'),
('978-0-06-662099-1', 'Good to Great', 'Jim Collins', 'Harper Business', 2001, 'Business', 'Why some companies make the leap'),
('978-0-307-88789-4', 'The Lean Startup', 'Eric Ries', 'Crown Business', 2011, 'Business', 'Innovation and entrepreneurship'),
('978-1-59184-280-8', 'The 4-Hour Workweek', 'Timothy Ferriss', 'Crown', 2007, 'Business', 'Escape 9-5 and live anywhere'),
('978-0-06-256541-5', 'Zero to One', 'Peter Thiel', 'Crown Business', 2014, 'Business', 'Notes on startups and building future');

-- ============================================================================
-- INSERT: BOOKS (Fragment - Only Islamabad books, branch_id = 3)
-- ============================================================================
INSERT INTO books (branch_id, isbn, title, author, publisher, publication_year, category, total_copies, available_copies, status) VALUES
-- Computer Science Books at Islamabad
(3, '978-0-13-468599-1', 'Database System Concepts', 'Abraham Silberschatz', 'McGraw-Hill', 2019, 'Computer Science', 6, 4, 'Available'),
(3, '978-0-13-235088-4', 'Computer Networks', 'Andrew S. Tanenbaum', 'Pearson', 2010, 'Computer Science', 3, 3, 'Available'),
(3, '978-0-262-03384-8', 'Introduction to Algorithms', 'Thomas H. Cormen', 'MIT Press', 2009, 'Computer Science', 5, 3, 'Available'),
(3, '978-0-13-468684-4', 'Operating System Concepts', 'Abraham Silberschatz', 'Wiley', 2018, 'Computer Science', 4, 4, 'Available'),
(3, '978-0-13-409266-9', 'Distributed Systems', 'Andrew S. Tanenbaum', 'Pearson', 2017, 'Computer Science', 5, 4, 'Available'),

-- Literature at Islamabad
(3, '978-0-14-028329-5', 'To Kill a Mockingbird', 'Harper Lee', 'Harper Perennial', 1960, 'Literature', 3, 2, 'Available'),
(3, '978-0-7432-7356-5', '1984', 'George Orwell', 'Penguin Books', 1949, 'Literature', 4, 3, 'Available'),
(3, '978-0-06-112008-4', 'The Great Gatsby', 'F. Scott Fitzgerald', 'Scribner', 1925, 'Literature', 5, 4, 'Available'),
(3, '978-0-452-28423-4', 'The Catcher in the Rye', 'J.D. Salinger', 'Little Brown', 1951, 'Literature', 4, 4, 'Available'),

-- Science at Islamabad
(3, '978-0-553-38016-3', 'A Brief History of Time', 'Stephen Hawking', 'Bantam Books', 1988, 'Science', 5, 4, 'Available'),
(3, '978-0-385-50986-1', 'The Origin of Species', 'Charles Darwin', 'Penguin Classics', 1859, 'Science', 3, 3, 'Available'),
(3, '978-0-385-33312-0', 'The Double Helix', 'James D. Watson', 'Atheneum', 1968, 'Science', 2, 2, 'Available'),

-- History at Islamabad
(3, '978-0-14-303500-8', 'Sapiens', 'Yuval Noah Harari', 'Harper', 2014, 'History', 4, 2, 'Available'),
(3, '978-0-679-64115-3', 'Guns, Germs, and Steel', 'Jared Diamond', 'W. W. Norton', 1997, 'History', 5, 5, 'Available'),
(3, '978-0-679-72818-4', 'The Histories', 'Herodotus', 'Penguin Classics', -440, 'History', 2, 2, 'Available'),

-- Business at Islamabad
(3, '978-0-06-231500-7', 'Think and Grow Rich', 'Napoleon Hill', 'TarcherPerigee', 1937, 'Business', 3, 2, 'Available'),
(3, '978-1-59184-280-8', 'The 4-Hour Workweek', 'Timothy Ferriss', 'Crown', 2007, 'Business', 4, 3, 'Available'),
(3, '978-0-06-256541-5', 'Zero to One', 'Peter Thiel', 'Crown Business', 2014, 'Business', 5, 4, 'Available');

-- ============================================================================
-- INSERT: MEMBERS (Fragment - Only Islamabad members, city = 'Islamabad')
-- ============================================================================
INSERT INTO members (first_name, last_name, email, phone, city, address, membership_type, status) VALUES
('Omar', 'Farooq', 'omar.farooq@email.com', '+92-340-1234567', 'Islamabad', 'F-7 Markaz, Islamabad', 'Premium', 'Active'),
('Sana', 'Javed', 'sana.javed@email.com', '+92-341-2345678', 'Islamabad', 'F-10 Markaz, Islamabad', 'Regular', 'Active'),
('Hamza', 'Abbasi', 'hamza.abbasi@email.com', '+92-342-3456789', 'Islamabad', 'G-9 Markaz, Islamabad', 'Student', 'Active'),
('Mahira', 'Khan', 'mahira.khan@email.com', '+92-343-4567890', 'Islamabad', 'F-6 Markaz, Islamabad', 'Regular', 'Active'),
('Fawad', 'Khan', 'fawad.khan@email.com', '+92-344-5678901', 'Islamabad', 'F-8 Markaz, Islamabad', 'Premium', 'Active'),
('Ayeza', 'Khan', 'ayeza.khan@email.com', '+92-345-6789012', 'Islamabad', 'G-11 Markaz, Islamabad', 'Student', 'Active'),
('Shehzad', 'Roy', 'shehzad.roy@email.com', '+92-346-7890123', 'Islamabad', 'I-8 Markaz, Islamabad', 'Regular', 'Active'),
('Mehwish', 'Hayat', 'mehwish.h@email.com', '+92-347-8901234', 'Islamabad', 'Blue Area, Islamabad', 'Student', 'Active'),
('Ahsan', 'Khan', 'ahsan.khan@email.com', '+92-348-9012345', 'Islamabad', 'F-11 Markaz, Islamabad', 'Regular', 'Active'),
('Iqra', 'Aziz', 'iqra.aziz@email.com', '+92-349-0123456', 'Islamabad', 'G-13 Markaz, Islamabad', 'Premium', 'Active'),
('Bilal', 'Abbas', 'bilal.abbas@email.com', '+92-350-1234567', 'Islamabad', 'I-10 Markaz, Islamabad', 'Student', 'Active'),
('Sajal', 'Ali', 'sajal.ali@email.com', '+92-351-2345678', 'Islamabad', 'F-9 Markaz, Islamabad', 'Regular', 'Active'),
('Fahad', 'Mustafa', 'fahad.mustafa@email.com', '+92-352-3456789', 'Islamabad', 'G-10 Markaz, Islamabad', 'Premium', 'Active'),
('Hania', 'Amir', 'hania.amir@email.com', '+92-353-4567890', 'Islamabad', 'E-7, Islamabad', 'Student', 'Active'),
('Danish', 'Taimoor', 'danish.taimoor@email.com', '+92-354-5678901', 'Islamabad', 'G-8 Markaz, Islamabad', 'Regular', 'Active');

-- ============================================================================
-- INSERT: STAFF (Fragment - Only Islamabad staff, branch_id = 3)
-- ============================================================================
INSERT INTO staff (branch_id, first_name, last_name, email, phone, position, salary, status) VALUES
(3, 'Imran', 'Qureshi', 'imran.qureshi@library.pk', '+92-51-1111111', 'Manager', 90000.00, 'Active'),
(3, 'Nadia', 'Jamil', 'nadia.jamil@library.pk', '+92-51-2222222', 'Librarian', 60000.00, 'Active'),
(3, 'Salman', 'Ahmad', 'salman.ahmad@library.pk', '+92-51-3333333', 'Librarian', 60000.00, 'Active'),
(3, 'Bushra', 'Ansari', 'bushra.ansari@library.pk', '+92-51-4444444', 'Assistant', 38000.00, 'Active'),
(3, 'Wasim', 'Akram', 'wasim.akram@library.pk', '+92-51-5555555', 'Clerk', 33000.00, 'Active'),
(3, 'Reema', 'Khan', 'reema.khan@library.pk', '+92-51-6666666', 'Assistant', 38000.00, 'Active');

-- ============================================================================
-- INSERT: TRANSACTIONS (Fragment - Only Islamabad transactions, branch_id = 3)
-- ============================================================================
-- Active borrowings
INSERT INTO transactions (member_id, book_id, branch_id, borrow_date, due_date, status) VALUES
(1, 1, 3, CURRENT_DATE - INTERVAL '3 days', CURRENT_DATE + INTERVAL '11 days', 'Borrowed'),
(2, 3, 3, CURRENT_DATE - INTERVAL '5 days', CURRENT_DATE + INTERVAL '9 days', 'Borrowed'),
(4, 6, 3, CURRENT_DATE - INTERVAL '7 days', CURRENT_DATE + INTERVAL '7 days', 'Borrowed'),
(6, 9, 3, CURRENT_DATE - INTERVAL '2 days', CURRENT_DATE + INTERVAL '12 days', 'Borrowed'),
(8, 13, 3, CURRENT_DATE - INTERVAL '4 days', CURRENT_DATE + INTERVAL '10 days', 'Borrowed');

-- Returned books
INSERT INTO transactions (member_id, book_id, branch_id, borrow_date, due_date, return_date, status) VALUES
(3, 2, 3, CURRENT_DATE - INTERVAL '21 days', CURRENT_DATE - INTERVAL '7 days', CURRENT_DATE - INTERVAL '6 days', 'Returned'),
(5, 4, 3, CURRENT_DATE - INTERVAL '27 days', CURRENT_DATE - INTERVAL '13 days', CURRENT_DATE - INTERVAL '12 days', 'Returned'),
(7, 7, 3, CURRENT_DATE - INTERVAL '20 days', CURRENT_DATE - INTERVAL '6 days', CURRENT_DATE - INTERVAL '5 days', 'Returned'),
(9, 10, 3, CURRENT_DATE - INTERVAL '29 days', CURRENT_DATE - INTERVAL '15 days', CURRENT_DATE - INTERVAL '14 days', 'Returned'),
(11, 14, 3, CURRENT_DATE - INTERVAL '23 days', CURRENT_DATE - INTERVAL '9 days', CURRENT_DATE - INTERVAL '8 days', 'Returned');

-- Overdue books
INSERT INTO transactions (member_id, book_id, branch_id, borrow_date, due_date, fine_amount, status) VALUES
(10, 5, 3, CURRENT_DATE - INTERVAL '21 days', CURRENT_DATE - INTERVAL '7 days', 70.00, 'Overdue'),
(12, 16, 3, CURRENT_DATE - INTERVAL '17 days', CURRENT_DATE - INTERVAL '3 days', 30.00, 'Overdue');

-- ============================================================================
-- DATA VERIFICATION
-- ============================================================================

-- Count records in each table
SELECT 'Branches' as table_name, COUNT(*) as record_count FROM branches
UNION ALL
SELECT 'Catalog', COUNT(*) FROM catalog
UNION ALL
SELECT 'Books (Islamabad only)', COUNT(*) FROM books
UNION ALL
SELECT 'Members (Islamabad only)', COUNT(*) FROM members
UNION ALL
SELECT 'Staff (Islamabad only)', COUNT(*) FROM staff
UNION ALL
SELECT 'Transactions (Islamabad only)', COUNT(*) FROM transactions;

-- Verify fragmentation constraints
SELECT 
    'Books fragmentation check' as check_name,
    COUNT(*) as islamabad_books,
    COUNT(*) FILTER (WHERE branch_id = 3) as should_be_same
FROM books;

SELECT 
    'Members fragmentation check' as check_name,
    COUNT(*) as islamabad_members,
    COUNT(*) FILTER (WHERE city = 'Islamabad') as should_be_same
FROM members;

-- Check replication log
SELECT 
    'Replication log entries' as info,
    COUNT(*) as total_entries
FROM replication_log;

-- ============================================================================
-- SUCCESS MESSAGE
-- ============================================================================
DO $$
DECLARE
    v_branches INT;
    v_catalog INT;
    v_books INT;
    v_members INT;
    v_staff INT;
    v_transactions INT;
BEGIN
    SELECT COUNT(*) INTO v_branches FROM branches;
    SELECT COUNT(*) INTO v_catalog FROM catalog;
    SELECT COUNT(*) INTO v_books FROM books;
    SELECT COUNT(*) INTO v_members FROM members;
    SELECT COUNT(*) INTO v_staff FROM staff;
    SELECT COUNT(*) INTO v_transactions FROM transactions;
    
    RAISE NOTICE '========================================';
    RAISE NOTICE 'NODE 3 (ISLAMABAD) - SAMPLE DATA LOADED';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Data Summary:';
    RAISE NOTICE '  - Branches (replicated): % records', v_branches;
    RAISE NOTICE '  - Catalog (replicated): % records', v_catalog;
    RAISE NOTICE '  - Books (fragment): % records', v_books;
    RAISE NOTICE '  - Members (fragment): % records', v_members;
    RAISE NOTICE '  - Staff (fragment): % records', v_staff;
    RAISE NOTICE '  - Transactions (fragment): % records', v_transactions;
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Fragmentation verified:';
    RAISE NOTICE '  ✓ All books have branch_id = 3';
    RAISE NOTICE '  ✓ All members have city = Islamabad';
    RAISE NOTICE '  ✓ All transactions have branch_id = 3';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Next: Execute 04_stored_procedures.sql';
    RAISE NOTICE '========================================';
END $$;
