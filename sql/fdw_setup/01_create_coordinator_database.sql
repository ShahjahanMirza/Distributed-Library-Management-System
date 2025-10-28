-- ============================================================================
-- FOREIGN DATA WRAPPER SETUP - COORDINATOR DATABASE
-- Distributed Library Management System
-- ============================================================================
-- This creates a coordinator database that can query all 3 distributed nodes
-- Execute this script to set up a centralized view of your distributed system
-- ============================================================================

-- ============================================================================
-- INSTRUCTIONS:
-- ============================================================================
-- 1. Create a new database called 'library_coordinator' in pgAdmin4
-- 2. Connect to library_coordinator database
-- 3. Execute this script
-- 4. Then execute 02_create_foreign_tables.sql
-- 5. Then execute 03_create_unified_views.sql
-- ============================================================================

-- ============================================================================
-- STEP 1: Enable Foreign Data Wrapper Extension
-- ============================================================================
CREATE EXTENSION IF NOT EXISTS postgres_fdw;

-- Verify extension is installed
SELECT * FROM pg_extension WHERE extname = 'postgres_fdw';

-- ============================================================================
-- STEP 2: Create Foreign Servers (Connections to Each Node)
-- ============================================================================

-- Server 1: Karachi Node
CREATE SERVER IF NOT EXISTS karachi_server
FOREIGN DATA WRAPPER postgres_fdw
OPTIONS (
    host 'localhost',
    port '5432',
    dbname 'library_karachi'
);

COMMENT ON SERVER karachi_server IS 'Connection to Karachi distributed node';

-- Server 2: Lahore Node
CREATE SERVER IF NOT EXISTS lahore_server
FOREIGN DATA WRAPPER postgres_fdw
OPTIONS (
    host 'localhost',
    port '5432',
    dbname 'library_lahore'
);

COMMENT ON SERVER lahore_server IS 'Connection to Lahore distributed node';

-- Server 3: Islamabad Node
CREATE SERVER IF NOT EXISTS islamabad_server
FOREIGN DATA WRAPPER postgres_fdw
OPTIONS (
    host 'localhost',
    port '5432',
    dbname 'library_islamabad'
);

COMMENT ON SERVER islamabad_server IS 'Connection to Islamabad distributed node';

-- ============================================================================
-- STEP 3: Create User Mappings
-- ============================================================================
-- IMPORTANT: Replace 'postgres' with your actual PostgreSQL username
-- IMPORTANT: Replace 'your_password' with your actual PostgreSQL password
-- ============================================================================

-- User mapping for Karachi
CREATE USER MAPPING IF NOT EXISTS FOR CURRENT_USER
SERVER karachi_server
OPTIONS (user 'postgres', password 'wasd');

-- User mapping for Lahore
CREATE USER MAPPING IF NOT EXISTS FOR CURRENT_USER
SERVER lahore_server
OPTIONS (user 'postgres', password 'wasd');

-- User mapping for Islamabad
CREATE USER MAPPING IF NOT EXISTS FOR CURRENT_USER
SERVER islamabad_server
OPTIONS (user 'postgres', password 'wasd');

-- ============================================================================
-- VERIFICATION
-- ============================================================================

-- List all foreign servers
SELECT 
    srvname as server_name,
    srvoptions as options
FROM pg_foreign_server
ORDER BY srvname;

-- List all user mappings
SELECT 
    um.umuser::regrole as user_name,
    fs.srvname as server_name,
    um.umoptions as options
FROM pg_user_mapping um
JOIN pg_foreign_server fs ON um.umserver = fs.oid
ORDER BY fs.srvname;

-- ============================================================================
-- SUCCESS MESSAGE
-- ============================================================================
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'COORDINATOR DATABASE - SETUP COMPLETE';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Foreign servers created:';
    RAISE NOTICE '  ✓ karachi_server (library_karachi)';
    RAISE NOTICE '  ✓ lahore_server (library_lahore)';
    RAISE NOTICE '  ✓ islamabad_server (library_islamabad)';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'User mappings created for CURRENT_USER';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Next: Execute 02_create_foreign_tables.sql';
    RAISE NOTICE '========================================';
END $$;
