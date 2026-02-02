-- ============================================
-- FinPath - Database Initialization
-- ============================================

-- Create extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Grant privileges
GRANT ALL PRIVILEGES ON DATABASE finpath TO finpath;

-- Log initialization
DO $$
BEGIN
    RAISE NOTICE 'FinPath database initialized successfully';
END $$;
