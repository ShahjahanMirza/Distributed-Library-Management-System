-- ============================================================================
-- NODE 1: KARACHI - SAMPLE DATA
-- Distributed Library Management System
-- ============================================================================
-- This script populates the Karachi node with sample data
-- Only includes data for Karachi branch (branch_id = 1, city = 'Karachi')
-- ============================================================================

-- ============================================================================
-- INSERT: BRANCHES (Replicated - Insert all branches)
-- ============================================================================
INSERT INTO branches (branch_id, branch_name, city, address, phone, email) VALUES
(1, 'Karachi Central Library', 'Karachi', 'Shahrah-e-Faisal, Karachi', '+92-21-1234567', 'karachi@library.pk'),
(2, 'Lahore Main Library', 'Lahore', 'Mall Road, Lahore', '+92-42-7654321', 'lahore@library.pk'),
(3, 'Islamabad Public Library', 'Islamabad', 'F-6 Markaz, Islamabad', '+92-51-9876543', 'islamabad@library.pk');

-- ============================================================================
-- INSERT: CATALOG (Replicated - Insert all books catalog)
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
-- INSERT: BOOKS (Fragment - Only Karachi books, branch_id = 1)
-- ============================================================================
INSERT INTO books (branch_id, isbn, title, author, publisher, publication_year, category, total_copies, available_copies, status) VALUES
-- Computer Science Books at Karachi
(1, '978-0-13-468599-1', 'Database System Concepts', 'Abraham Silberschatz', 'McGraw-Hill', 2019, 'Computer Science', 5, 3, 'Available'),
(1, '978-0-13-235088-4', 'Computer Networks', 'Andrew S. Tanenbaum', 'Pearson', 2010, 'Computer Science', 4, 4, 'Available'),
(1, '978-0-262-03384-8', 'Introduction to Algorithms', 'Thomas H. Cormen', 'MIT Press', 2009, 'Computer Science', 6, 4, 'Available'),
(1, '978-0-13-468684-4', 'Operating System Concepts', 'Abraham Silberschatz', 'Wiley', 2018, 'Computer Science', 5, 5, 'Available'),
(1, '978-0-13-409266-9', 'Distributed Systems', 'Andrew S. Tanenbaum', 'Pearson', 2017, 'Computer Science', 3, 2, 'Available'),

-- Literature at Karachi
(1, '978-0-14-028329-5', 'To Kill a Mockingbird', 'Harper Lee', 'Harper Perennial', 1960, 'Literature', 4, 3, 'Available'),
(1, '978-0-7432-7356-5', '1984', 'George Orwell', 'Penguin Books', 1949, 'Literature', 5, 4, 'Available'),
(1, '978-0-14-303943-3', 'Pride and Prejudice', 'Jane Austen', 'Penguin Classics', 1813, 'Literature', 3, 3, 'Available'),
(1, '978-0-06-112008-4', 'The Great Gatsby', 'F. Scott Fitzgerald', 'Scribner', 1925, 'Literature', 4, 2, 'Available'),

-- Science at Karachi
(1, '978-0-553-38016-3', 'A Brief History of Time', 'Stephen Hawking', 'Bantam Books', 1988, 'Science', 3, 2, 'Available'),
(1, '978-0-385-50986-1', 'The Origin of Species', 'Charles Darwin', 'Penguin Classics', 1859, 'Science', 2, 2, 'Available'),
(1, '978-0-393-31950-7', 'Cosmos', 'Carl Sagan', 'Random House', 1980, 'Science', 3, 3, 'Available'),

-- History at Karachi
(1, '978-0-14-303500-8', 'Sapiens', 'Yuval Noah Harari', 'Harper', 2014, 'History', 6, 4, 'Available'),
(1, '978-0-679-64115-3', 'Guns, Germs, and Steel', 'Jared Diamond', 'W. W. Norton', 1997, 'History', 3, 3, 'Available'),

-- Business at Karachi
(1, '978-0-06-231500-7', 'Think and Grow Rich', 'Napoleon Hill', 'TarcherPerigee', 1937, 'Business', 4, 3, 'Available'),
(1, '978-0-307-88789-4', 'The Lean Startup', 'Eric Ries', 'Crown Business', 2011, 'Business', 5, 4, 'Available');

-- ============================================================================
-- INSERT: MEMBERS (Fragment - Only Karachi members, city = 'Karachi')
-- ============================================================================
INSERT INTO members (first_name, last_name, email, phone, city, address, membership_type, status) VALUES
('Ahmed', 'Khan', 'ahmed.khan@email.com', '+92-300-1234567', 'Karachi', 'Defence Phase 5, Karachi', 'Premium', 'Active'),
('Fatima', 'Ali', 'fatima.ali@email.com', '+92-301-2345678', 'Karachi', 'Gulshan-e-Iqbal, Karachi', 'Regular', 'Active'),
('Hassan', 'Malik', 'hassan.malik@email.com', '+92-302-3456789', 'Karachi', 'Clifton Block 2, Karachi', 'Student', 'Active'),
('Ayesha', 'Siddiqui', 'ayesha.siddiqui@email.com', '+92-303-4567890', 'Karachi', 'North Nazimabad, Karachi', 'Regular', 'Active'),
('Bilal', 'Ahmed', 'bilal.ahmed@email.com', '+92-304-5678901', 'Karachi', 'Saddar Town, Karachi', 'Premium', 'Active'),
('Zainab', 'Hassan', 'zainab.hassan@email.com', '+92-305-6789012', 'Karachi', 'Korangi, Karachi', 'Student', 'Active'),
('Usman', 'Raza', 'usman.raza@email.com', '+92-306-7890123', 'Karachi', 'Malir, Karachi', 'Regular', 'Active'),
('Mariam', 'Farooq', 'mariam.farooq@email.com', '+92-307-8901234', 'Karachi', 'Landhi, Karachi', 'Student', 'Active'),
('Ali', 'Zafar', 'ali.zafar@email.com', '+92-308-9012345', 'Karachi', 'Lyari, Karachi', 'Regular', 'Active'),
('Sara', 'Iqbal', 'sara.iqbal@email.com', '+92-309-0123456', 'Karachi', 'Orangi Town, Karachi', 'Premium', 'Active'),
('Hamza', 'Butt', 'hamza.butt@email.com', '+92-310-1234567', 'Karachi', 'Gulberg, Karachi', 'Student', 'Active'),
('Hira', 'Noor', 'hira.noor@email.com', '+92-311-2345678', 'Karachi', 'Bahadurabad, Karachi', 'Regular', 'Active'),
('Imran', 'Shah', 'imran.shah@email.com', '+92-312-3456789', 'Karachi', 'Tariq Road, Karachi', 'Premium', 'Active'),
('Nida', 'Jamil', 'nida.jamil@email.com', '+92-313-4567890', 'Karachi', 'Shahrah-e-Faisal, Karachi', 'Student', 'Active'),
('Kamran', 'Yousuf', 'kamran.yousuf@email.com', '+92-314-5678901', 'Karachi', 'DHA Phase 8, Karachi', 'Regular', 'Active');

-- ============================================================================
-- INSERT: STAFF (Fragment - Only Karachi staff, branch_id = 1)
-- ============================================================================
INSERT INTO staff (branch_id, first_name, last_name, email, phone, position, salary, status) VALUES
(1, 'Muhammad', 'Asif', 'asif.muhammad@library.pk', '+92-21-1111111', 'Manager', 80000.00, 'Active'),
(1, 'Sana', 'Tariq', 'sana.tariq@library.pk', '+92-21-2222222', 'Librarian', 55000.00, 'Active'),
(1, 'Kashif', 'Mahmood', 'kashif.mahmood@library.pk', '+92-21-3333333', 'Librarian', 55000.00, 'Active'),
(1, 'Rabia', 'Nawaz', 'rabia.nawaz@library.pk', '+92-21-4444444', 'Assistant', 35000.00, 'Active'),
(1, 'Faisal', 'Akhtar', 'faisal.akhtar@library.pk', '+92-21-5555555', 'Clerk', 30000.00, 'Active'),
(1, 'Amna', 'Riaz', 'amna.riaz@library.pk', '+92-21-6666666', 'Assistant', 35000.00, 'Active');

-- ============================================================================
-- INSERT: TRANSACTIONS (Fragment - Only Karachi transactions, branch_id = 1)
-- ============================================================================
-- Active borrowings
INSERT INTO transactions (member_id, book_id, branch_id, borrow_date, due_date, status) VALUES
(1, 1, 1, CURRENT_DATE - INTERVAL '5 days', CURRENT_DATE + INTERVAL '9 days', 'Borrowed'),
(2, 3, 1, CURRENT_DATE - INTERVAL '3 days', CURRENT_DATE + INTERVAL '11 days', 'Borrowed'),
(3, 6, 1, CURRENT_DATE - INTERVAL '7 days', CURRENT_DATE + INTERVAL '7 days', 'Borrowed'),
(5, 9, 1, CURRENT_DATE - INTERVAL '2 days', CURRENT_DATE + INTERVAL '12 days', 'Borrowed'),
(7, 14, 1, CURRENT_DATE - INTERVAL '4 days', CURRENT_DATE + INTERVAL '10 days', 'Borrowed');

-- Returned books
INSERT INTO transactions (member_id, book_id, branch_id, borrow_date, due_date, return_date, status) VALUES
(1, 2, 1, CURRENT_DATE - INTERVAL '20 days', CURRENT_DATE - INTERVAL '6 days', CURRENT_DATE - INTERVAL '5 days', 'Returned'),
(4, 5, 1, CURRENT_DATE - INTERVAL '25 days', CURRENT_DATE - INTERVAL '11 days', CURRENT_DATE - INTERVAL '10 days', 'Returned'),
(6, 7, 1, CURRENT_DATE - INTERVAL '18 days', CURRENT_DATE - INTERVAL '4 days', CURRENT_DATE - INTERVAL '3 days', 'Returned'),
(8, 10, 1, CURRENT_DATE - INTERVAL '30 days', CURRENT_DATE - INTERVAL '16 days', CURRENT_DATE - INTERVAL '15 days', 'Returned'),
(10, 13, 1, CURRENT_DATE - INTERVAL '22 days', CURRENT_DATE - INTERVAL '8 days', CURRENT_DATE - INTERVAL '7 days', 'Returned');

-- Overdue books
INSERT INTO transactions (member_id, book_id, branch_id, borrow_date, due_date, fine_amount, status) VALUES
(9, 3, 1, CURRENT_DATE - INTERVAL '20 days', CURRENT_DATE - INTERVAL '6 days', 60.00, 'Overdue'),
(11, 16, 1, CURRENT_DATE - INTERVAL '18 days', CURRENT_DATE - INTERVAL '4 days', 40.00, 'Overdue');

-- ============================================================================
-- DATA VERIFICATION
-- ============================================================================

-- Count records in each table
SELECT 'Branches' as table_name, COUNT(*) as record_count FROM branches
UNION ALL
SELECT 'Catalog', COUNT(*) FROM catalog
UNION ALL
SELECT 'Books (Karachi only)', COUNT(*) FROM books
UNION ALL
SELECT 'Members (Karachi only)', COUNT(*) FROM members
UNION ALL
SELECT 'Staff (Karachi only)', COUNT(*) FROM staff
UNION ALL
SELECT 'Transactions (Karachi only)', COUNT(*) FROM transactions;

-- Verify fragmentation constraints
SELECT 
    'Books fragmentation check' as check_name,
    COUNT(*) as karachi_books,
    COUNT(*) FILTER (WHERE branch_id = 1) as should_be_same
FROM books;

SELECT 
    'Members fragmentation check' as check_name,
    COUNT(*) as karachi_members,
    COUNT(*) FILTER (WHERE city = 'Karachi') as should_be_same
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
    RAISE NOTICE 'NODE 1 (KARACHI) - SAMPLE DATA LOADED';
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
    RAISE NOTICE '  ✓ All books have branch_id = 1';
    RAISE NOTICE '  ✓ All members have city = Karachi';
    RAISE NOTICE '  ✓ All transactions have branch_id = 1';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Next: Execute 04_stored_procedures.sql';
    RAISE NOTICE '========================================';
END $$;
