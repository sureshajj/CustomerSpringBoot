# Customer Microservice

A Spring Boot microservice for managing customer information with PostgreSQL as the backend database.

## Features
- CRUD operations for customers
- RESTful API endpoints
- JPA/Hibernate ORM
- PostgreSQL database integration
- Docker support for easy deployment

## Prerequisites
- Java 17 or higher
- Maven 3.8+
- Docker & Docker Compose (optional, for containerized PostgreSQL)
- PostgreSQL 12+ (if not using Docker)

## Getting Started

### 1. Start PostgreSQL Database

#### Option A: Using Docker Compose (Recommended)
```bash
docker-compose up -d
```

#### Option B: Manual PostgreSQL Installation
Create a database named `customer_db` with user `postgres` and password `postgres`.

### 2. Build the Application
```bash
mvn clean install
```

### 3. Run the Application
```bash
mvn spring-boot:run
```

The application will start on `http://localhost:8080`

## API Endpoints

### Get All Customers
```
GET /api/customers
```

### Get Customer by ID
```
GET /api/customers/{id}
```

### Get Customer by Email
```
GET /api/customers/email/{email}
```

### Create Customer
```
POST /api/customers
Content-Type: application/json

{
  "firstName": "John",
  "lastName": "Doe",
  "email": "john.doe@example.com",
  "phoneNumber": "+1234567890",
  "address": "123 Main St",
  "city": "New York",
  "country": "USA",
  "postalCode": "10001"
}
```

### Update Customer
```
PUT /api/customers/{id}
Content-Type: application/json

{
  "firstName": "Jane",
  "lastName": "Doe",
  "email": "jane.doe@example.com",
  "phoneNumber": "+1234567890",
  "address": "123 Main St",
  "city": "New York",
  "country": "USA",
  "postalCode": "10001"
}
```

### Delete Customer
```
DELETE /api/customers/{id}
```

### Health Check
```
GET /api/customers/health
```

## Project Structure
```
customer-service/
├── src/
│   ├── main/
│   │   ├── java/com/microservice/customer/
│   │   │   ├── controller/      # REST Controllers
│   │   │   ├── service/         # Business Logic
│   │   │   ├── entity/          # JPA Entities
│   │   │   ├── repository/      # Data Access Layer
│   │   │   ├── dto/             # Data Transfer Objects
│   │   │   └── CustomerServiceApplication.java
│   │   └── resources/
│   │       └── application.yml  # Configuration
│   └── test/                     # Unit Tests
├── pom.xml                       # Maven Configuration
└── docker-compose.yml            # Docker Compose Setup
```

## Database Schema
The application automatically creates the `customers` table with the following columns:
- `id` (Primary Key, Auto-increment)
- `first_name` (Required)
- `last_name` (Required)
- `email` (Required, Unique)
- `phone_number`
- `address`
- `city`
- `country`
- `postal_code`

## Testing with cURL

### Create a Customer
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

### Get All Customers
```bash
curl http://localhost:8080/api/customers
```

### Update a Customer
```bash
curl -X PUT http://localhost:8080/api/customers/1 \
  -H "Content-Type: application/json" \
  -d '{
    "firstName": "Jane",
    "lastName": "Doe",
    "email": "jane@example.com",
    "phoneNumber": "0987654321",
    "address": "456 Oak Ave",
    "city": "Boston",
    "country": "USA",
    "postalCode": "02101"
  }'
```

### Delete a Customer
```bash
curl -X DELETE http://localhost:8080/api/customers/1
```

## Configuration

Key configuration in `application.yml`:
- Database URL: `jdbc:postgresql://localhost:5432/customer_db`
- Database User: `postgres`
- Database Password: `postgres`
- Server Port: `8080`
- JPA DDL: `update` (automatically updates schema)

## Stopping the Application

### Stop Docker Container
```bash
docker-compose down
```

### Stop Spring Boot Application
Press `Ctrl+C` in the terminal where the application is running.

## Troubleshooting

### Database Connection Error
- Ensure PostgreSQL is running
- Check database credentials in `application.yml`
- Verify PostgreSQL is listening on port 5432

### Port Already in Use
- Change the port in `application.yml` under `server.port`
- Or find and stop the process using port 8080

### Maven Build Issues
```bash
mvn clean install -U
```

## Future Enhancements
- Add input validation with Jakarta Bean Validation
- Implement pagination and filtering
- Add API documentation with Swagger/OpenAPI
- Implement JWT authentication
- Add unit and integration tests
- Add logging and monitoring
- Implement caching strategies
