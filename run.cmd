@REM Customer Service - Build and Run Script for Windows

@echo off
setlocal enabledelayedexpansion

echo ==================================================
echo Spring Boot Customer Microservice - Setup
echo ==================================================
echo.

REM Check Java
echo [*] Checking Java...
java -version
if %errorlevel% neq 0 (
    echo [-] Java not found. Please install Java 17+
    exit /b 1
)

REM Check Maven
echo.
echo [*] Checking Maven...
mvn -v
if %errorlevel% neq 0 (
    echo [-] Maven not found. Please install Maven 3.8+
    exit /b 1
)

REM Build
echo.
echo [*] Building project...
mvn clean install -DskipTests
if %errorlevel% neq 0 (
    echo [-] Build failed
    exit /b 1
)

echo.
echo ==================================================
echo Build successful!
echo ==================================================
echo.
echo To run the application:
echo   mvn spring-boot:run
echo.
echo Or:
echo   java -jar target/customer-service-1.0.0.jar
echo.
