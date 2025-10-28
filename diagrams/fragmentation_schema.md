# Fragmentation Schema Design
## Distributed Library Management System

## Overview of Fragmentation Strategy

Our distributed library system uses **Horizontal Fragmentation** as the primary distribution strategy, with data partitioned across three geographic nodes based on location.

---

## 1. Horizontal Fragmentation

### Books Table Fragmentation

```mermaid
graph TB
    BOOKS[Books Table - Complete]
    
    BOOKS --> F1[Fragment 1 - Node 1<br/>Karachi Branch<br/>WHERE branch_id = 1]
    BOOKS --> F2[Fragment 2 - Node 2<br/>Lahore Branch<br/>WHERE branch_id = 2]
    BOOKS --> F3[Fragment 3 - Node 3<br/>Islamabad Branch<br/>WHERE branch_id = 3]
    
    style BOOKS fill:#ffeb3b
    style F1 fill:#e1f5ff
    style F2 fill:#fff3e0
    style F3 fill:#f3e5f5
```

**Fragmentation Rule:**
```sql
-- Fragment 1 (Karachi)
SELECT * FROM books WHERE branch_id = 1;

-- Fragment 2 (Lahore)
SELECT * FROM books WHERE branch_id = 2;

-- Fragment 3 (Islamabad)
SELECT * FROM books WHERE branch_id = 3;
```

**Rationale:**
- Books are physically located at specific branches
- Queries are typically branch-specific
- Reduces network traffic for local operations
- Improves query performance

---

### Members Table Fragmentation

```mermaid
graph TB
    MEMBERS[Members Table - Complete]
    
    MEMBERS --> M1[Fragment 1 - Node 1<br/>Karachi Members<br/>WHERE city = 'Karachi']
    MEMBERS --> M2[Fragment 2 - Node 2<br/>Lahore Members<br/>WHERE city = 'Lahore']
    MEMBERS --> M3[Fragment 3 - Node 3<br/>Islamabad Members<br/>WHERE city = 'Islamabad']
    
    style MEMBERS fill:#ffeb3b
    style M1 fill:#e1f5ff
    style M2 fill:#fff3e0
    style M3 fill:#f3e5f5
```

**Fragmentation Rule:**
```sql
-- Fragment 1 (Karachi)
SELECT * FROM members WHERE city = 'Karachi';

-- Fragment 2 (Lahore)
SELECT * FROM members WHERE city = 'Lahore';

-- Fragment 3 (Islamabad)
SELECT * FROM members WHERE city = 'Islamabad';
```

**Rationale:**
- Members typically use their local branch
- Registration and profile updates are local operations
- Geographic distribution matches usage patterns

---

### Transactions Table Fragmentation

```mermaid
graph TB
    TRANS[Transactions Table - Complete]
    
    TRANS --> T1[Fragment 1 - Node 1<br/>Karachi Transactions<br/>WHERE branch_id = 1]
    TRANS --> T2[Fragment 2 - Node 2<br/>Lahore Transactions<br/>WHERE branch_id = 2]
    TRANS --> T3[Fragment 3 - Node 3<br/>Islamabad Transactions<br/>WHERE branch_id = 3]
    
    style TRANS fill:#ffeb3b
    style T1 fill:#e1f5ff
    style T2 fill:#fff3e0
    style T3 fill:#f3e5f5
```

**Fragmentation Rule:**
```sql
-- Fragment 1 (Karachi)
SELECT * FROM transactions WHERE branch_id = 1;

-- Fragment 2 (Lahore)
SELECT * FROM transactions WHERE branch_id = 2;

-- Fragment 3 (Islamabad)
SELECT * FROM transactions WHERE branch_id = 3;
```

**Rationale:**
- Transactions occur at specific branches
- Historical data remains at transaction location
- Audit trails are maintained locally

---

### Staff Table Fragmentation

```mermaid
graph TB
    STAFF[Staff Table - Complete]
    
    STAFF --> S1[Fragment 1 - Node 1<br/>Karachi Staff<br/>WHERE branch_id = 1]
    STAFF --> S2[Fragment 2 - Node 2<br/>Lahore Staff<br/>WHERE branch_id = 2]
    STAFF --> S3[Fragment 3 - Node 3<br/>Islamabad Staff<br/>WHERE branch_id = 3]
    
    style STAFF fill:#ffeb3b
    style S1 fill:#e1f5ff
    style S2 fill:#fff3e0
    style S3 fill:#f3e5f5
```

**Fragmentation Rule:**
```sql
-- Fragment 1 (Karachi)
SELECT * FROM staff WHERE branch_id = 1;

-- Fragment 2 (Lahore)
SELECT * FROM staff WHERE branch_id = 2;

-- Fragment 3 (Islamabad)
SELECT * FROM staff WHERE branch_id = 3;
```

---

## 2. Replication Strategy

### Catalog Table (Full Replication)

```mermaid
graph TB
    CATALOG[Catalog Table - Master]
    
    CATALOG --> R1[Replica 1 - Node 1<br/>Complete Catalog]
    CATALOG --> R2[Replica 2 - Node 2<br/>Complete Catalog]
    CATALOG --> R3[Replica 3 - Node 3<br/>Complete Catalog]
    
    R1 -.Sync.-> R2
    R2 -.Sync.-> R3
    R3 -.Sync.-> R1
    
    style CATALOG fill:#4caf50
    style R1 fill:#e1f5ff
    style R2 fill:#fff3e0
    style R3 fill:#f3e5f5
```

**Replication Type:** Synchronous (Strong Consistency)

**Rationale:**
- Catalog is read frequently from all locations
- Small table size (metadata only)
- Needs to be consistent across all nodes
- Improves search performance

---

### Branches Table (Full Replication)

```mermaid
graph TB
    BRANCHES[Branches Table - Master]
    
    BRANCHES --> B1[Replica 1 - Node 1<br/>All Branches]
    BRANCHES --> B2[Replica 2 - Node 2<br/>All Branches]
    BRANCHES --> B3[Replica 3 - Node 3<br/>All Branches]
    
    B1 -.Sync.-> B2
    B2 -.Sync.-> B3
    B3 -.Sync.-> B1
    
    style BRANCHES fill:#4caf50
    style B1 fill:#e1f5ff
    style B2 fill:#fff3e0
    style B3 fill:#f3e5f5
```

**Replication Type:** Synchronous

**Rationale:**
- Small reference table
- Rarely updated
- Needed for joins and lookups
- Low replication overhead

---

## 3. Fragmentation Completeness & Disjointness

### Completeness Test
**Definition:** Union of all fragments = Original table

```sql
-- Books Table Completeness
SELECT COUNT(*) FROM (
    SELECT * FROM node1.books
    UNION ALL
    SELECT * FROM node2.books
    UNION ALL
    SELECT * FROM node3.books
) AS complete_books;

-- Should equal total books in system
```

### Disjointness Test
**Definition:** Intersection of any two fragments = Empty set

```sql
-- Books Table Disjointness
SELECT COUNT(*) FROM node1.books 
WHERE branch_id IN (2, 3);
-- Should return 0

SELECT COUNT(*) FROM node2.books 
WHERE branch_id IN (1, 3);
-- Should return 0
```

---

## 4. Vertical Fragmentation (Optional Enhancement)

### Books Table - Vertical Split

```mermaid
graph LR
    BOOKS[Books Table]
    
    BOOKS --> V1[Vertical Fragment 1<br/>Frequently Accessed<br/>book_id, title, author,<br/>isbn, available_copies]
    BOOKS --> V2[Vertical Fragment 2<br/>Rarely Accessed<br/>book_id, publisher,<br/>publication_year,<br/>description]
    
    style BOOKS fill:#ffeb3b
    style V1 fill:#c8e6c9
    style V2 fill:#ffccbc
```

**Rationale:**
- Separates hot data (frequently accessed) from cold data
- Improves cache efficiency
- Reduces I/O for common queries

**Implementation:**
```sql
-- Fragment 1: Hot data
CREATE TABLE books_hot AS
SELECT book_id, isbn, title, author, available_copies, status
FROM books;

-- Fragment 2: Cold data
CREATE TABLE books_cold AS
SELECT book_id, publisher, publication_year, category, description
FROM books;
```

---

## 5. Fragmentation Benefits

### Performance Benefits
| Aspect | Improvement |
|--------|-------------|
| Local Queries | 3x faster (no network overhead) |
| Parallel Processing | 3x throughput (3 nodes) |
| Storage | Distributed load |
| Scalability | Linear with nodes |

### Availability Benefits
- **Node Failure**: Other nodes continue operating
- **Maintenance**: Can update one node at a time
- **Load Balancing**: Distribute read queries

### Management Benefits
- **Backup**: Can backup nodes independently
- **Recovery**: Restore individual nodes
- **Monitoring**: Track performance per location

---

## 6. Query Routing Examples

### Local Query (Single Node)
```sql
-- Query: Find books in Karachi
-- Routes to: Node 1 only
SELECT * FROM books WHERE branch_id = 1;
```

### Distributed Query (Multiple Nodes)
```sql
-- Query: Find all books by author "John Doe"
-- Routes to: All 3 nodes
SELECT * FROM books WHERE author = 'John Doe';
-- Results merged from all nodes
```

### Replicated Query (Any Node)
```sql
-- Query: Search catalog
-- Routes to: Local node (any)
SELECT * FROM catalog WHERE title LIKE '%Database%';
```

---

## 7. Fragmentation Schema Summary

| Table | Fragmentation Type | Fragmentation Key | Replication |
|-------|-------------------|-------------------|-------------|
| books | Horizontal | branch_id | No |
| members | Horizontal | city | No |
| transactions | Horizontal | branch_id | No |
| staff | Horizontal | branch_id | No |
| catalog | None | - | Yes (Full) |
| branches | None | - | Yes (Full) |

---

## How to Use This Document

### For Report:
1. Copy the Mermaid diagrams
2. Render at https://mermaid.live/
3. Export as images
4. Include in "Fragmentation Strategy" section
5. Add the SQL examples
6. Include the benefits table

### For Presentation:
- Use diagrams on slides 5-6
- Explain fragmentation rules
- Show completeness/disjointness
- Demonstrate query routing

### For Implementation:
- Follow the fragmentation rules in SQL scripts
- Test completeness and disjointness
- Verify query routing works correctly
