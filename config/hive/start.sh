#!/bin/bash

# Ensure output of the entire script goes to stdout/stderr
# This sends all stdout to a tee and all stderr to stdout for tee to capture
exec > >(tee -a /var/log/startup.log) 2>&1

apt-get update && apt-get install -y net-tools

echo "--------------------------------------------------------"
echo "Starting Hive services setup ($(date))"
echo "--------------------------------------------------------"

POSTGRES_JAR="/opt/hive/lib/postgresql-42.7.5.jar"

# Check if PostgreSQL JDBC driver is already there, download if not
# Using ls /opt/hive/lib/ | grep -q "postgresql" is unreliable if the file is moved later
if [ ! -f "$POSTGRES_JAR" ]; then
    apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*
    echo "Downloading PostgreSQL JDBC driver..."
    # Use -L for redirects, -f for fail fast, -s for silent progress bar
    curl -fSL -o "$POSTGRES_JAR" "https://jdbc.postgresql.org/download/postgresql-42.7.5.jar"
    if [ $? -ne 0 ]; then
        echo "ERROR: Failed to download PostgreSQL JDBC driver!"
        exit 1
    fi
    echo "PostgreSQL JDBC driver downloaded to $POSTGRES_JAR"
else
    echo "PostgreSQL JDBC driver already present at $POSTGRES_JAR"
fi

# Kill any existing HiveServer2 processes
echo "Stopping any existing HiveServer2 processes..."
pkill -f HiveServer2 || true
sleep 3

rm /opt/hive/conf/hiveserver2.pid

if [ ! -f "$SCHEMATOOL_INIT_FLAG" ]; then
    echo "Metastore schema flag not found. Running schematool -initSchema..."
    /opt/hive/bin/schematool -initSchema -dbType postgres -verbose
    if [ $? -eq 0 ]; then
        echo "Metastore schema initialized successfully."
        touch "$SCHEMATOOL_INIT_FLAG" # Create the flag file on success
    else
        echo "ERROR: Metastore schema initialization FAILED! Exiting container."
        exit 1 # Exit with an error so Docker knows this container failed
    fi
else
    echo "Metastore schema already initialized (flag file exists), skipping schematool init."
fi

# Start Metastore service
echo "Starting Hive Metastore..."
mkdir -p /opt/hive/logs
/opt/hive/bin/hive --service metastore &> /opt/hive/logs/metastore.log &

echo "Waiting for Hive Metastore to be ready on port 9083..."

while ! netstat -tuln | grep ':9083 ' > /dev/null; do
  echo "Waiting for metastore port 9083..."
  sleep 2
done

echo "Hive Metastore is ready."

# Start HiveServer2
echo "Starting HiveServer2..."
/opt/hive/bin/hive --service hiveserver2 &> /opt/hive/logs/hiveserver2.out &

# Tail logs
echo "Tailing logs..."
tail -f /opt/hive/logs/hiveserver2.out