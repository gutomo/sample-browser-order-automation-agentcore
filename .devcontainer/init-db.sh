#!/bin/bash
set -e

# Create database if it doesn't exist
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" <<-EOSQL
    -- Create database
    SELECT 'CREATE DATABASE order_automation'
    WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'order_automation')\gexec

    -- Grant privileges
    GRANT ALL PRIVILEGES ON DATABASE order_automation TO $POSTGRES_USER;
EOSQL

echo "Database 'order_automation' created successfully"
