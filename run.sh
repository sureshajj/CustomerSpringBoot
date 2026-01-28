#!/bin/bash

# Customer Service - Build and Run Script for Linux/Mac

echo "=================================================="
echo "Spring Boot Customer Microservice - Setup"
echo "=================================================="
echo ""

# Check Java
echo "✓ Checking Java..."
java -version
if [ $? -ne 0 ]; then
    echo "✗ Java not found. Please install Java 17+"
    exit 1
fi

# Check Maven
echo ""
echo "✓ Checking Maven..."
mvn -v
if [ $? -ne 0 ]; then
    echo "✗ Maven not found. Please install Maven 3.8+"
    exit 1
fi

# Build
echo ""
echo "✓ Building project..."
mvn clean install -DskipTests
if [ $? -ne 0 ]; then
    echo "✗ Build failed"
    exit 1
fi

echo ""
echo "=================================================="
echo "Build successful!"
echo "=================================================="
echo ""
echo "To run the application:"
echo "  mvn spring-boot:run"
echo ""
echo "Or:"
echo "  java -jar target/customer-service-1.0.0.jar"
echo ""
