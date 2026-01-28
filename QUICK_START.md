# Quick Start Guide

## System Requirements
- **Java 17+** (JDK, not JRE)
- **Maven 3.8+**
- **PostgreSQL 12+** or Docker

## Installation Issues & Solutions

### Issue 1: "No compiler is provided in this environment"
**Cause**: Running Java Runtime Environment (JRE) instead of JDK
**Solution**: 
1. Download JDK 17+ from: https://www.oracle.com/java/technologies/javase/jdk17-archive-downloads.html
2. Or use OpenJDK: https://adoptium.net/temurin/releases/?version=17
3. Unzip to a location (e.g., `C:\jdk-17.0.9+9`)
4. Set environment variables:
   - `JAVA_HOME=C:\jdk-17.0.9+9`
   - Add `C:\jdk-17.0.9+9\bin` to `PATH`
5. Restart PowerShell/terminal

### Issue 2: Maven not found
**Solution**:
1. Download Maven 3.9.x from: https://maven.apache.org/download.cgi
2. Unzip (e.g., to `C:\apache-maven-3.9.6`)
3. Add to PATH: `C:\apache-maven-3.9.6\bin`
4. Restart PowerShell/terminal
5. Verify: `mvn -version`

### Issue 3: PostgreSQL connection failed
**Solution A - Using Docker (Recommended)**:
```bash
docker run --name postgres-db -e POSTGRES_DB=customer_db -e POSTGRES_PASSWORD=postgres -p 5432:5432 -d postgres:16-alpine
```

**Solution B - Manual PostgreSQL Setup**:
1. Install PostgreSQL from: https://www.postgresql.org/download/windows/
2. During installation, set password to: `postgres`
3. Open pgAdmin or psql
4. Create database:
   ```sql
   CREATE DATABASE customer_db;
   ```

## Building & Running

### Option 1: Using Maven directly
```bash
cd c:\VSC\customer-service
mvn clean install
mvn spring-boot:run
```

### Option 2: Using generated JAR
```bash
cd c:\VSC\customer-service
mvn clean install
java -jar target/customer-service-1.0.0.jar
```

### Option 3: Using provided scripts
```bash
# Windows
run.cmd

# Linux/Mac
./run.sh
```

## Verifying Setup

Once running, test the endpoints:

```bash
# Health check
curl http://localhost:8080/api/customers/health

# Create customer
curl -X POST http://localhost:8080/api/customers \
  -H "Content-Type: application/json" \
  -d "{\"firstName\":\"John\",\"lastName\":\"Doe\",\"email\":\"john@example.com\",\"phoneNumber\":\"1234567890\"}"

# Get all customers
curl http://localhost:8080/api/customers
```

## Port Configuration

If port 8080 is already in use, modify `application.yml`:
```yaml
server:
  port: 8081  # Change to any available port
```

## Logs

Logs will appear in console. To change log level in `application.yml`:
```yaml
logging:
  level:
    root: INFO  # Change to DEBUG for more detailed logs
```

## Troubleshooting

| Problem | Solution |
|---------|----------|
| `mvn: command not found` | Add Maven to PATH |
| `javac: command not found` | Install JDK (not JRE) |
| Database connection refused | Ensure PostgreSQL is running |
| Port 8080 in use | Change port in application.yml |
| Build fails with compilation errors | Check Java version: `java -version` |

## Next Steps
- Add API documentation with Swagger/OpenAPI
- Implement input validation
- Add error handling
- Create integration tests
- Deploy to Docker/Kubernetes
