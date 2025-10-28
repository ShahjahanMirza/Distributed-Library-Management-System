# Foreign Data Wrapper (FDW) Setup Guide

## Overview
This setup creates a **coordinator database** that provides a unified view of all 3 distributed nodes (Karachi, Lahore, Islamabad) without moving any data.

---

## 📋 Prerequisites

- All 3 distributed databases must be set up and running:
  - `library_karachi`
  - `library_lahore`
  - `library_islamabad`
- PostgreSQL username and password

---

## 🚀 Setup Steps (15 minutes)

### Step 1: Create Coordinator Database (2 min)

1. Open **pgAdmin4**
2. Right-click **Databases** → **Create** → **Database**
3. Name it: `library_coordinator`
4. Click **Save**

---

### Step 2: Update User Credentials (1 min)

**IMPORTANT:** Before running the scripts, you need to update your PostgreSQL credentials.

1. Open `sql/fdw_setup/01_create_coordinator_database.sql`
2. Find this section (around line 60):

```sql
-- User mapping for Karachi
CREATE USER MAPPING IF NOT EXISTS FOR CURRENT_USER
SERVER karachi_server
OPTIONS (user 'postgres', password 'your_password');
```

3. Replace:
   - `'postgres'` with your PostgreSQL username (usually `postgres`)
   - `'your_password'` with your actual PostgreSQL password

4. Do the same for all 3 user mappings (Karachi, Lahore, Islamabad)

---

### Step 3: Execute Setup Scripts (12 min)

#### Script 1: Create Coordinator Database (3 min)

1. In pgAdmin4, click on `library_coordinator` database
2. Open **Query Tool** (Tools → Query Tool)
3. Open file: `sql/fdw_setup/01_create_coordinator_database.sql`
4. Click **Execute** (F5)

**Expected Output:**
```
NOTICE: COORDINATOR DATABASE - SETUP COMPLETE
NOTICE: Foreign servers created:
NOTICE:   ✓ karachi_server (library_karachi)
NOTICE:   ✓ lahore_server (library_lahore)
NOTICE:   ✓ islamabad_server (library_islamabad)
```

#### Script 2: Create Foreign Tables (5 min)

1. Still in `library_coordinator` database Query Tool
2. Open file: `sql/fdw_setup/02_create_foreign_tables.sql`
3. Click **Execute** (F5)

**Expected Output:**
```
NOTICE: FOREIGN TABLES CREATED SUCCESSFULLY
NOTICE: Foreign tables created:
NOTICE:   Books: books_karachi, books_lahore, books_islamabad
NOTICE:   Members: members_karachi, members_lahore, members_islamabad
```

#### Script 3: Create Unified Views (4 min)

1. Still in `library_coordinator` database Query Tool
2. Open file: `sql/fdw_setup/03_create_unified_views.sql`
3. Click **Execute** (F5)

**Expected Output:**
```
NOTICE: UNIFIED VIEWS CREATED SUCCESSFULLY
NOTICE: Views created:
NOTICE:   ✓ all_books - All books from all nodes
NOTICE:   ✓ all_members - All members from all nodes
NOTICE:   ✓ system_statistics - Comprehensive stats
```

---

## ✅ Verification

Run these queries in `library_coordinator` database:

### Test 1: System Statistics
```sql
SELECT * FROM system_statistics;
```

**Expected Result:**
| branch_name | unique_books | total_copies | total_members | total_transactions |
|-------------|--------------|--------------|---------------|-------------------|
| Karachi Central Library | 16 | ~70 | 15 | 12 |
| Lahore Main Library | 17 | ~75 | 15 | 12 |
| Islamabad Public Library | 18 | ~65 | 15 | 12 |

### Test 2: All Books
```sql
SELECT source_node, COUNT(*) as book_count
FROM all_books
GROUP BY source_node;
```

**Expected Result:**
- Karachi: 16 books
- Lahore: 17 books
- Islamabad: 18 books
- **Total: 51 books**

### Test 3: Books by Category
```sql
SELECT * FROM books_by_category;
```

Shows all books grouped by category across all nodes.

---

## 🎯 Useful Queries

### Query 1: Total System Overview
```sql
SELECT 
    (SELECT COUNT(*) FROM all_books) as total_books,
    (SELECT SUM(total_copies) FROM all_books) as total_copies,
    (SELECT COUNT(*) FROM all_members) as total_members,
    (SELECT COUNT(*) FROM all_staff) as total_staff,
    (SELECT COUNT(*) FROM all_transactions) as total_transactions;
```

### Query 2: Find All Copies of a Book
```sql
SELECT 
    b.branch_name,
    bk.title,
    bk.total_copies,
    bk.available_copies
FROM all_books bk
JOIN branches b ON bk.branch_id = b.branch_id
WHERE bk.title LIKE '%Database%'
ORDER BY b.branch_name;
```

### Query 3: Most Active Members
```sql
SELECT * FROM member_activity
ORDER BY total_borrows DESC
LIMIT 10;
```

### Query 4: Popular Books
```sql
SELECT * FROM popular_books
LIMIT 10;
```

### Query 5: All Overdue Books
```sql
SELECT * FROM overdue_books_system
ORDER BY days_overdue DESC;
```

---

## 🔍 What You Can Now Do

With the coordinator database, you can:

✅ **Query all nodes from one place**
```sql
SELECT * FROM all_books WHERE author LIKE '%Silberschatz%';
```

✅ **Get system-wide statistics**
```sql
SELECT * FROM system_statistics;
```

✅ **Find books across all branches**
```sql
SELECT title, COUNT(*) as branch_count, SUM(total_copies) as total_copies
FROM all_books
GROUP BY title
HAVING COUNT(*) > 1;
```

✅ **Analyze member activity across all cities**
```sql
SELECT city, COUNT(*) as members, AVG(total_borrows) as avg_borrows
FROM member_activity
GROUP BY city;
```

---

## 📸 Great Screenshots to Take

1. **System Statistics View**
   ```sql
   SELECT * FROM system_statistics;
   ```

2. **All Books Count by Node**
   ```sql
   SELECT source_node, COUNT(*) FROM all_books GROUP BY source_node;
   ```

3. **Books by Category (System-Wide)**
   ```sql
   SELECT * FROM books_by_category;
   ```

4. **Popular Books Across All Branches**
   ```sql
   SELECT * FROM popular_books LIMIT 10;
   ```

---

## 🛠️ Troubleshooting

### Error: "extension postgres_fdw does not exist"
**Solution:** Make sure you're running the script in the `library_coordinator` database, not one of the node databases.

### Error: "password authentication failed"
**Solution:** Update the password in `01_create_coordinator_database.sql` with your actual PostgreSQL password.

### Error: "could not connect to server"
**Solution:** Make sure all 3 node databases (Karachi, Lahore, Islamabad) are running and accessible.

### Error: "relation does not exist"
**Solution:** Make sure you executed the scripts in order (01, then 02, then 03).

---

## 📝 For Your Report

You can now say:

> "We implemented PostgreSQL Foreign Data Wrappers (FDW) to create a coordinator database that provides transparent access to all distributed nodes. This allows system-wide queries while maintaining the distributed architecture. The coordinator database includes unified views for books, members, transactions, and comprehensive statistics across all branches."

---

## 🎉 Success!

If all queries work, you now have:
- ✅ 3 distributed nodes (Karachi, Lahore, Islamabad)
- ✅ 1 coordinator database (library_coordinator)
- ✅ Ability to query all data from one place
- ✅ System-wide statistics and analytics

**Your distributed database system is now complete with centralized querying capability!**
