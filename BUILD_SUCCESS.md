# Customer Microservice - Setup Complete ✅

## Environment Setup Summary

### Successfully Installed:
- **JDK 17.0.9** - Located at: `C:\Java\jdk-17.0.9+8`
- **Maven 3.9.6** - Located at: `C:\apache-maven-3.9.6`
- **Spring Boot 3.2.0** - Microservice Framework
- **PostgreSQL Driver** - Ready for database connections

### Build Status: ✅ SUCCESS
```
[INFO] BUILD SUCCESS
[INFO] Total time: 19.625 s
[INFO] Finished at: 2026-01-28T10:49:40-06:00
```

## Project Artifact
- **JAR File**: `C:\VSC\customer-service\target\customer-service-1.0.0.jar`
- **Original JAR**: `C:\VSC\customer-service\target\customer-service-1.0.0.jar.original`

## Environment Variables (Set for Current Session)
```
JAVA_HOME=C:\Java\jdk-17.0.9+8
PATH=C:\Java\jdk-17.0.9+8\bin;C:\apache-maven-3.9.6\bin;...
```

## Persistent Environment Setup (For Future Sessions)
The following have been configured in Windows User Environment Variables:
- `JAVA_HOME` → `C:\Java\jdk-17.0.9+8`
- `PATH` → Includes `C:\Java\jdk-17.0.9+8\bin`

**Note**: Restart PowerShell/Command Prompt to use these permanently.

## Next Steps

### 1. Set Up PostgreSQL Database
```bash
# Option A: Using Docker
docker run --name postgres-db -e POSTGRES_DB=customer_db -e POSTGRES_PASSWORD=postgres -p 5432:5432 -d postgres:16-alpine

# Option B: Manual Installation
# Download from: https://www.postgresql.org/download/windows/
# Create database: CREATE DATABASE customer_db;
```

### 2. Run the Microservice
```bash
# Set environment for this session
$env:JAVA_HOME = "C:\Java\jdk-17.0.9+8"
$env:Path = "C:\Java\jdk-17.0.9+8\bin;$env:Path"

# Option A: Using Maven
cd C:\VSC\customer-service
mvn spring-boot:run

# Option B: Using JAR directly
java -jar C:\VSC\customer-service\target\customer-service-1.0.0.jar
```

### 3. Test the API
```bash
# Health check
curl http://localhost:8080/api/customers/health

# Create a customer
curl -X POST http://localhost:8080/api/customers \
  -H "Content-Type: application/json" \
  -d "{\"firstName\":\"John\",\"lastName\":\"Doe\",\"email\":\"john@example.com\",\"phoneNumber\":\"1234567890\"}"

# Get all customers
curl http://localhost:8080/api/customers
```

## API Endpoints Available
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/customers` | List all customers |
| GET | `/api/customers/{id}` | Get customer by ID |
| GET | `/api/customers/email/{email}` | Get customer by email |
| POST | `/api/customers` | Create new customer |
| PUT | `/api/customers/{id}` | Update customer |
| DELETE | `/api/customers/{id}` | Delete customer |
| GET | `/api/customers/health` | Health check |

## Database Configuration
- **URL**: `jdbc:postgresql://localhost:5432/customer_db`
- **Username**: `postgres`
- **Password**: `postgres`
- **DDL Mode**: `update` (auto-creates tables)

## Project Structure
```
customer-service/
├── src/
│   ├── main/java/com/microservice/customer/
│   │   ├── controller/          # REST endpoints
│   │   ├── service/             # Business logic
│   │   ├── entity/              # JPA entities
│   │   ├── repository/          # Data access
│   │   ├── dto/                 # DTOs
│   │   └── CustomerServiceApplication.java
│   └── main/resources/
│       └── application.yml      # Configuration
├── target/
│   └── customer-service-1.0.0.jar   # Built artifact
├── pom.xml                      # Maven dependencies
├── docker-compose.yml           # Docker setup
└── README.md                    # Full documentation
```

## Troubleshooting

### Port 8080 Already in Use
Edit `application.yml`:
```yaml
server:
  port: 8081  # Change to any available port
```

### Database Connection Issues
1. Ensure PostgreSQL is running
2. Verify credentials in `application.yml`
3. Create `customer_db` database
4. Check port 5432 is accessible

### JDK/Maven Not Found (New Terminal)
Run these commands in new terminal:
```powershell
$env:JAVA_HOME = "C:\Java\jdk-17.0.9+8"
$env:Path = "C:\Java\jdk-17.0.9+8\bin;C:\apache-maven-3.9.6\bin;$env:Path"
```

## Documentation Files
- [README.md](c:\VSC\customer-service\README.md) - Full API documentation
- [SETUP.md](c:\VSC\customer-service\SETUP.md) - Installation guide
- [QUICK_START.md](c:\VSC\customer-service\QUICK_START.md) - Quick reference

---
**Setup Completed**: January 28, 2026
**Build Status**: ✅ SUCCESS
**Ready to Deploy**: Yes
