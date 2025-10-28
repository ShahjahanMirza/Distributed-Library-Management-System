-- ============================================================================
-- NODE 3: Islamabad - REPLICATION SETUP
-- Distributed Library Management System
-- ============================================================================
-- This script sets up replication triggers and functions
-- Simulates synchronous replication for catalog and branches tables
-- ============================================================================

-- ============================================================================
-- REPLICATION LOG TABLE
-- ============================================================================
-- Tracks all changes to replicated tables for synchronization
CREATE TABLE IF NOT EXISTS replication_log (
    log_id SERIAL PRIMARY KEY,
    table_name VARCHAR(50) NOT NULL,
    operation VARCHAR(10) NOT NULL,
    record_id INT NOT NULL,
    data JSONB,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    synced_to_lahore BOOLEAN DEFAULT FALSE,
    synced_to_islamabad BOOLEAN DEFAULT FALSE
);

COMMENT ON TABLE replication_log IS 'Tracks changes to replicated tables for synchronization';

-- ============================================================================
-- FUNCTION: Log Catalog Changes
-- ============================================================================
CREATE OR REPLACE FUNCTION log_catalog_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO replication_log (table_name, operation, record_id, data)
        VALUES ('catalog', 'INSERT', NEW.catalog_id, row_to_json(NEW)::jsonb);
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO replication_log (table_name, operation, record_id, data)
        VALUES ('catalog', 'UPDATE', NEW.catalog_id, row_to_json(NEW)::jsonb);
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO replication_log (table_name, operation, record_id, data)
        VALUES ('catalog', 'DELETE', OLD.catalog_id, row_to_json(OLD)::jsonb);
    END IF;
    
    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- FUNCTION: Log Branch Changes
-- ============================================================================
CREATE OR REPLACE FUNCTION log_branch_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO replication_log (table_name, operation, record_id, data)
        VALUES ('branches', 'INSERT', NEW.branch_id, row_to_json(NEW)::jsonb);
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO replication_log (table_name, operation, record_id, data)
        VALUES ('branches', 'UPDATE', NEW.branch_id, row_to_json(NEW)::jsonb);
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO replication_log (table_name, operation, record_id, data)
        VALUES ('branches', 'DELETE', OLD.branch_id, row_to_json(OLD)::jsonb);
    END IF;
    
    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- TRIGGERS: Catalog Replication
-- ============================================================================
DROP TRIGGER IF EXISTS trg_catalog_insert ON catalog;
CREATE TRIGGER trg_catalog_insert
    AFTER INSERT ON catalog
    FOR EACH ROW
    EXECUTE FUNCTION log_catalog_changes();

DROP TRIGGER IF EXISTS trg_catalog_update ON catalog;
CREATE TRIGGER trg_catalog_update
    AFTER UPDATE ON catalog
    FOR EACH ROW
    EXECUTE FUNCTION log_catalog_changes();

DROP TRIGGER IF EXISTS trg_catalog_delete ON catalog;
CREATE TRIGGER trg_catalog_delete
    AFTER DELETE ON catalog
    FOR EACH ROW
    EXECUTE FUNCTION log_catalog_changes();

-- ============================================================================
-- TRIGGERS: Branches Replication
-- ============================================================================
DROP TRIGGER IF EXISTS trg_branches_insert ON branches;
CREATE TRIGGER trg_branches_insert
    AFTER INSERT ON branches
    FOR EACH ROW
    EXECUTE FUNCTION log_branch_changes();

DROP TRIGGER IF EXISTS trg_branches_update ON branches;
CREATE TRIGGER trg_branches_update
    AFTER UPDATE ON branches
    FOR EACH ROW
    EXECUTE FUNCTION log_branch_changes();

DROP TRIGGER IF EXISTS trg_branches_delete ON branches;
CREATE TRIGGER trg_branches_delete
    AFTER DELETE ON branches
    FOR EACH ROW
    EXECUTE FUNCTION log_branch_changes();

-- ============================================================================
-- FUNCTION: Get Pending Replication Changes
-- ============================================================================
CREATE OR REPLACE FUNCTION get_pending_replications(target_node VARCHAR)
RETURNS TABLE (
    log_id INT,
    table_name VARCHAR,
    operation VARCHAR,
    record_id INT,
    data JSONB,
    change_timestamp TIMESTAMP
) AS $$
BEGIN
    IF target_node = 'lahore' THEN
        RETURN QUERY
        SELECT rl.log_id, rl.table_name, rl.operation, rl.record_id, rl.data, rl.timestamp AS change_timestamp
        FROM replication_log rl
        WHERE rl.synced_to_lahore = FALSE
        ORDER BY rl.log_id;
    ELSIF target_node = 'islamabad' THEN
        RETURN QUERY
        SELECT rl.log_id, rl.table_name, rl.operation, rl.record_id, rl.data, rl.timestamp AS change_timestamp
        FROM replication_log rl
        WHERE rl.synced_to_islamabad = FALSE
        ORDER BY rl.log_id;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- FUNCTION: Mark Replication as Synced
-- ============================================================================
CREATE OR REPLACE FUNCTION mark_replication_synced(
    p_log_id INT,
    p_target_node VARCHAR
)
RETURNS VOID AS $$
BEGIN
    IF p_target_node = 'lahore' THEN
        UPDATE replication_log
        SET synced_to_lahore = TRUE
        WHERE log_id = p_log_id;
    ELSIF p_target_node = 'islamabad' THEN
        UPDATE replication_log
        SET synced_to_islamabad = TRUE
        WHERE log_id = p_log_id;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- FUNCTION: Check Replication Status
-- ============================================================================
CREATE OR REPLACE FUNCTION check_replication_status()
RETURNS TABLE (
    target_node VARCHAR,
    pending_changes BIGINT,
    last_sync_time TIMESTAMP
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        'Lahore'::VARCHAR as target_node,
        COUNT(*) FILTER (WHERE synced_to_lahore = FALSE) as pending_changes,
        MAX(timestamp) FILTER (WHERE synced_to_lahore = TRUE) as last_sync_time
    FROM replication_log
    UNION ALL
    SELECT 
        'Islamabad'::VARCHAR as target_node,
        COUNT(*) FILTER (WHERE synced_to_islamabad = FALSE) as pending_changes,
        MAX(timestamp) FILTER (WHERE synced_to_islamabad = TRUE) as last_sync_time
    FROM replication_log;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- VIEW: Replication Summary
-- ============================================================================
CREATE OR REPLACE VIEW v_replication_summary AS
SELECT 
    table_name,
    operation,
    COUNT(*) as operation_count,
    MAX(timestamp) as last_operation
FROM replication_log
GROUP BY table_name, operation
ORDER BY table_name, operation;

COMMENT ON VIEW v_replication_summary IS 'Summary of replication operations by table and operation type';

-- ============================================================================
-- VERIFICATION
-- ============================================================================

-- Check if replication log table exists
SELECT 
    'Replication log table created' as status,
    COUNT(*) as record_count
FROM replication_log;

-- Check triggers
SELECT 
    trigger_name,
    event_manipulation,
    event_object_table
FROM information_schema.triggers
WHERE trigger_schema = 'public'
    AND event_object_table IN ('catalog', 'branches')
ORDER BY event_object_table, trigger_name;

-- Check functions
SELECT 
    routine_name,
    routine_type
FROM information_schema.routines
WHERE routine_schema = 'public'
    AND routine_name LIKE '%replication%' OR routine_name LIKE '%log_%'
ORDER BY routine_name;

-- ============================================================================
-- SUCCESS MESSAGE
-- ============================================================================
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'NODE 3 (ISLAMABAD) - REPLICATION SETUP COMPLETE';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Replication components created:';
    RAISE NOTICE '  - replication_log table';
    RAISE NOTICE '  - Catalog replication triggers (3)';
    RAISE NOTICE '  - Branches replication triggers (3)';
    RAISE NOTICE '  - Replication management functions (4)';
    RAISE NOTICE '  - Replication summary view';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Replicated tables:';
    RAISE NOTICE '  - catalog (full replication)';
    RAISE NOTICE '  - branches (full replication)';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Next: Execute 03_sample_data.sql';
    RAISE NOTICE '========================================';
END $$;

