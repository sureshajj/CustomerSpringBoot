# SETUP INSTRUCTIONS

## Prerequisites
1. **Java 17+** - Download from https://www.oracle.com/java/technologies/javase/jdk17-archive-downloads.html
2. **Maven 3.8+** - Download from https://maven.apache.org/download.cgi
3. **PostgreSQL 12+** - Download from https://www.postgresql.org/download/
4. **Docker & Docker Compose** (Optional) - Download from https://www.docker.com/products/docker-desktop

## Installation Steps

### Step 1: Install Java (if not already installed)
```
1. Download JDK 17 from Oracle or use OpenJDK
2. Install and verify: java -version
3. Set JAVA_HOME environment variable
```

### Step 2: Install Maven (if not already installed)
```
1. Download Maven from https://maven.apache.org/
2. Extract to a folder (e.g., C:\maven or /opt/maven)
3. Add Maven bin folder to PATH environment variable
4. Verify: mvn -version
```

### Step 3: Setup PostgreSQL Database

#### Option A: Using Docker Compose (Recommended)
```bash
cd customer-service
docker-compose up -d
```

#### Option B: Manual PostgreSQL Installation
1. Download and install PostgreSQL from https://www.postgresql.org/
2. During installation, set:
   - Username: postgres
   - Password: postgres
   - Port: 5432
3. Open pgAdmin or psql command line
4. Create database:
   ```sql
   CREATE DATABASE customer_db;
   ```

### Step 4: Build the Project
```bash
cd customer-service
mvn clean install
```

### Step 5: Run the Application
```bash
# Using Maven
mvn spring-boot:run

# Or using JAR file (after building)
java -jar target/customer-service-1.0.0.jar
```

## Verification

Once the application is running, test connectivity:

### Health Check
```bash
curl http://localhost:8080/api/customers/health
```

Expected response:
```
Customer Service is running
```

### Create a Test Customer
```bash
curl -X POST http://localhost:8080/api/customers \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "John",
    "lastName": "Doe",
    "email": "john@example.com",
    "phoneNumber": "1234567890",
    "address": "123 Main St",
    "city": "New York",
    "country": "USA",
    "postalCode": "10001"
  }'
```

### Retrieve All Customers
```bash
curl http://localhost:8080/api/customers
```

## Troubleshooting

### Maven not found
- Install Maven and add to PATH
- Restart terminal/IDE after setting PATH

### Database connection failed
- Ensure PostgreSQL is running
- Check credentials: postgres/postgres
- Create customer_db database
- Verify port 5432 is accessible

### Port 8080 already in use
- Change port in `application.yml`: `server.port: 8081`

### Java version mismatch
- Project requires Java 17+
- Check: `java -version`
- Update JAVA_HOME if needed

## Project Layout
```
customer-service/
├── src/
│   ├── main/java/com/microservice/customer/
│   │   ├── controller/         # REST API endpoints
│   │   ├── service/            # Business logic
│   │   ├── entity/             # JPA entities
│   │   ├── repository/         # Data access layer
│   │   ├── dto/                # Data transfer objects
│   │   └── CustomerServiceApplication.java
│   ├── main/resources/
│   │   └── application.yml     # Application config
│   └── test/
├── pom.xml                      # Maven dependencies
├── docker-compose.yml           # Docker setup
├── setup.bat                    # Windows setup script
├── setup.sh                     # Linux/Mac setup script
└── README.md                    # Full documentation
```

## API Endpoints Summary
- GET `/api/customers` - List all customers
- GET `/api/customers/{id}` - Get customer by ID
- GET `/api/customers/email/{email}` - Get customer by email
- POST `/api/customers` - Create new customer
- PUT `/api/customers/{id}` - Update customer
- DELETE `/api/customers/{id}` - Delete customer
- GET `/api/customers/health` - Health check
