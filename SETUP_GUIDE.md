# Complete Setup Guide for pgAdmin4

## Prerequisites
- PostgreSQL installed with pgAdmin4
- Windows operating system

## Step 1: Open pgAdmin4

1. Launch pgAdmin4 from Start Menu
2. You'll see the pgAdmin4 interface
3. Expand "Servers" in the left panel
4. You should see "PostgreSQL [version]"
5. Right-click and connect (enter your password if prompted)

**📸 SCREENSHOT 1: Take a screenshot of pgAdmin4 main interface**

---

## Step 2: Create Three Databases (Simulating 3 Distributed Nodes)

### Create Database 1: Karachi Node
1. Right-click on "Databases"
2. Select "Create" → "Database"
3. Database name: `library_karachi`
4. Owner: postgres (default)
5. Click "Save"

### Create Database 2: Lahore Node
1. Right-click on "Databases"
2. Select "Create" → "Database"
3. Database name: `library_lahore`
4. Owner: postgres (default)
5. Click "Save"

### Create Database 3: Islamabad Node
1. Right-click on "Databases"
2. Select "Create" → "Database"
3. Database name: `library_islamabad`
4. Owner: postgres (default)
5. Click "Save"

**📸 SCREENSHOT 2: Take a screenshot showing all 3 databases created**

---

## Step 3: Setup Node 1 (Karachi)

1. Click on `library_karachi` database
2. Click on "Tools" → "Query Tool" (or press Alt+Shift+Q)
3. Open file: `sql/node1_karachi/01_schema.sql`
4. Copy all content and paste into Query Tool
5. Click the ⚡ "Execute" button (or press F5)
6. You should see "Query returned successfully"

**📸 SCREENSHOT 3: Schema creation success message**

7. Repeat for these files in order:
   - `02_replication_setup.sql`
   - `03_sample_data.sql`
   - `04_stored_procedures.sql`
   - `05_triggers.sql`

8. Verify tables created:
   - Expand `library_karachi` → Schemas → public → Tables
   - You should see: books, members, transactions, catalog, staff, branches

**📸 SCREENSHOT 4: Tables list in Karachi node**

---

## Step 4: Setup Node 2 (Lahore)

1. Click on `library_lahore` database
2. Open Query Tool
3. Execute files from `sql/node2_lahore/` in order:
   - `01_schema.sql`
   - `02_replication_setup.sql`
   - `03_sample_data.sql`
   - `04_stored_procedures.sql`
   - `05_triggers.sql`

**📸 SCREENSHOT 5: Tables list in Lahore node**

---

## Step 5: Setup Node 3 (Islamabad)

1. Click on `library_islamabad` database
2. Open Query Tool
3. Execute files from `sql/node3_islamabad/` in order:
   - `01_schema.sql`
   - `02_replication_setup.sql`
   - `03_sample_data.sql`
   - `04_stored_procedures.sql`
   - `05_triggers.sql`

**📸 SCREENSHOT 6: Tables list in Islamabad node**

---

## Step 6: Verify Data Distribution

### Check Karachi Node
```sql
-- In library_karachi Query Tool
SELECT 'Karachi Books' as node, COUNT(*) FROM books;
SELECT 'Karachi Members' as node, COUNT(*) FROM members;
SELECT 'Karachi Transactions' as node, COUNT(*) FROM transactions;
```

**📸 SCREENSHOT 7: Data counts in Karachi**

### Check Lahore Node
```sql
-- In library_lahore Query Tool
SELECT 'Lahore Books' as node, COUNT(*) FROM books;
SELECT 'Lahore Members' as node, COUNT(*) FROM members;
SELECT 'Lahore Transactions' as node, COUNT(*) FROM transactions;
```

**📸 SCREENSHOT 8: Data counts in Lahore**

### Check Islamabad Node
```sql
-- In library_islamabad Query Tool
SELECT 'Islamabad Books' as node, COUNT(*) FROM books;
SELECT 'Islamabad Members' as node, COUNT(*) FROM members;
SELECT 'Islamabad Transactions' as node, COUNT(*) FROM transactions;
```

**📸 SCREENSHOT 9: Data counts in Islamabad**

---

## Step 7: Verify Replication

Check that catalog table is replicated on all nodes:

```sql
-- Run on each database
SELECT COUNT(*) as total_catalog_entries FROM catalog;
```

All three should return the same count (proving replication).

**📸 SCREENSHOT 10: Catalog counts showing replication**

---

## Step 8: Test Distributed Queries

1. Open `sql/distributed_queries.sql`
2. These queries demonstrate cross-node operations
3. Execute each query and observe results

**📸 SCREENSHOT 11-15: Results of distributed queries**

---

## Step 9: Test Concurrency Control

1. Open `sql/test_cases.sql`
2. Find the "Concurrency Test" section
3. Execute concurrent transaction examples

**📸 SCREENSHOT 16: Concurrent transaction results**

---

## Step 10: Test Fault Tolerance

### Backup a Database
1. Right-click on `library_karachi`
2. Select "Backup"
3. Filename: `karachi_backup.sql`
4. Format: Plain
5. Click "Backup"

**📸 SCREENSHOT 17: Backup dialog**

### Simulate Node Failure
1. Right-click on `library_karachi`
2. Select "Disconnect Database"
3. Try to query from Lahore and Islamabad (they still work!)

**📸 SCREENSHOT 18: Other nodes working while one is down**

### Restore Database
1. Right-click on `library_karachi`
2. Select "Restore"
3. Select the backup file
4. Click "Restore"

**📸 SCREENSHOT 19: Restore success**

---

## Step 11: Performance Analysis

Run the query optimization examples:

```sql
-- In any database
EXPLAIN ANALYZE
SELECT * FROM books WHERE title LIKE '%Database%';
```

**📸 SCREENSHOT 20: Query execution plan**

---

## Troubleshooting

### Issue: "relation does not exist"
- Make sure you're connected to the correct database
- Verify schema was created successfully

### Issue: "permission denied"
- Run pgAdmin4 as administrator
- Check database owner permissions

### Issue: Scripts fail to execute
- Execute scripts in the correct order (01, 02, 03...)
- Check for error messages in the output panel

---

## Summary Checklist

- ✅ 3 databases created
- ✅ All schemas created on all nodes
- ✅ Sample data loaded
- ✅ Stored procedures and triggers created
- ✅ Data distribution verified
- ✅ Replication verified
- ✅ Distributed queries tested
- ✅ Concurrency control tested
- ✅ Fault tolerance tested
- ✅ 20+ screenshots captured

**You're now ready to compile your report and presentation!**
