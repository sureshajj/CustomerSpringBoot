#!/bin/bash

echo "========================================"
echo "Customer Microservice - Setup Script"
echo "========================================"
echo ""

echo "Checking Java installation..."
java -version
if [ $? -ne 0 ]; then
    echo "ERROR: Java is not installed or not in PATH"
    exit 1
fi
echo ""

echo "Checking Maven installation..."
mvn -version
if [ $? -ne 0 ]; then
    echo ""
    echo "WARNING: Maven is not installed. Please install Maven from https://maven.apache.org/"
    echo "After installation, run: mvn clean install"
    exit 1
fi
echo ""

echo "Building the project..."
mvn clean install -DskipTests
if [ $? -ne 0 ]; then
    echo "ERROR: Maven build failed"
    exit 1
fi
echo ""

echo "========================================"
echo "Setup completed successfully!"
echo "========================================"
echo ""
echo "Next steps:"
echo "1. Ensure PostgreSQL is running on localhost:5432"
echo "2. Create database 'customer_db' with user 'postgres' and password 'postgres'"
echo "3. Run: java -jar target/customer-service-1.0.0.jar"
echo ""
