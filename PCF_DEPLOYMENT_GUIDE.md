# PCF (Pivotal Cloud Foundry) Deployment Guide

## Overview

This guide walks you through deploying the Customer Service microservice to Pivotal Cloud Foundry.

## Prerequisites

### 1. Install PCF CLI
```powershell
# Download from: https://github.com/cloudfoundry/cli/releases
# Verify installation
cf --version
```

### 2. PCF Environment Details
- **API Endpoint**: https://api.pcf.yourdomain.com
- **Username**: Your PCF username
- **Password**: Your PCF password
- **Organization**: Your org name
- **Space**: Your space name (e.g., development, staging, production)

## Quick Start Deployment

### Step 1: Build the JAR
```powershell
cd C:\VSC\customer-service
$env:JAVA_HOME = "C:\Java\jdk-17.0.9+8"
$env:Path = "C:\Java\jdk-17.0.9+8\bin;C:\apache-maven-3.9.6\bin;" + $env:Path
mvn clean package -DskipTests
```

### Step 2: Authenticate to PCF
```powershell
cf login -a https://api.pcf.yourdomain.com -u your-username -p your-password -o your-org -s development
```

### Step 3: Deploy to PCF
```powershell
# Single command deployment
cf push -f manifest.yml

# Or specific deployment
cf push customer-service -f manifest.yml
```

### Step 4: Verify Deployment
```powershell
# Check app status
cf apps

# View recent logs
cf logs customer-service --recent

# View app details
cf app customer-service
```

## Deployment Scenarios

### Scenario 1: Development Environment (H2 - Current)

**Features:**
- In-memory database
- Single instance
- 512M memory
- Fast startup

**Manifest Configuration:**
```yaml
applications:
- name: customer-service-dev
  env:
    spring_profiles_active: h2
  memory: 512M
  instances: 1
```

**Deploy:**
```powershell
cf push customer-service-dev -f manifest.yml
```

### Scenario 2: Staging Environment (PostgreSQL)

**Features:**
- Persistent database
- Single instance
- 768M memory
- Production-like configuration

**Setup Database Service:**
```powershell
# Create service instance
cf create-service postgres11 small customer-db-staging

# Wait for service creation
cf services

# Deploy
cf push customer-service-staging -f manifest.yml
```

### Scenario 3: Production Environment (PostgreSQL + HA)

**Features:**
- Persistent database
- 2 instances (high availability)
- 1GB memory per instance
- Load balanced
- Auto-healing

**Setup:**
```powershell
# Create production database
cf create-service postgres11 large customer-db-prod

# Update manifest.yml for production
cf push customer-service-prod -f manifest.yml -i 2

# Configure auto-scaling (if available)
cf enable-autoscaling customer-service-prod
```

## Configuration Details

### Environment Variables

| Variable | Value | Purpose |
|----------|-------|---------|
| `spring_profiles_active` | h2 or postgres | Database profile |
| `spring_jpa_hibernate_ddl_auto` | create-drop or update | Schema management |
| `logging_level_root` | INFO, DEBUG | Root logging level |
| `logging_level_com_microservice_customer` | DEBUG | Application logging |
| `JAVA_OPTS` | Memory & GC settings | JVM configuration |

### Update Environment Variable
```powershell
cf set-env customer-service logging_level_com_microservice_customer DEBUG
cf restage customer-service
```

## Database Setup

### PostgreSQL Service Creation

```powershell
# List available services
cf marketplace

# Create PostgreSQL instance
cf create-service postgresql11 small customer-db

# Bind to application
cf bind-service customer-service customer-db

# Restage to apply binding
cf restage customer-service
```

### Connection String
PCF automatically injects connection details via `VCAP_SERVICES` environment variable.

The application automatically detects and connects to the bound PostgreSQL service.

## Deployment Troubleshooting

### Check Application Logs
```powershell
# Recent logs
cf logs customer-service --recent

# Real-time logs
cf logs customer-service

# Specific number of lines
cf logs customer-service --recent -n 100
```

### Check Application Events
```powershell
cf events customer-service
```

### Restart Application
```powershell
cf restart customer-service
```

### Restage Application (Clear cache, rebuild)
```powershell
cf restage customer-service
```

### View Environment Variables
```powershell
cf env customer-service
```

### Check Disk & Memory Usage
```powershell
cf app customer-service
```

## Scaling

### Horizontal Scaling (More Instances)
```powershell
# Scale to 3 instances
cf scale customer-service -i 3

# Check status
cf app customer-service
```

### Vertical Scaling (More Memory)
```powershell
# Increase memory to 1GB
cf scale customer-service -m 1G

# Restart to apply
cf restart customer-service
```

### Auto-scaling (if available)
```powershell
# Enable auto-scaling
cf enable-autoscaling customer-service

# View scaling policies
cf get-scaling-rules-status customer-service
```

## Health Checks

The application includes a health check endpoint configured in `manifest.yml`:
- **Endpoint**: `/api/customers/health`
- **Port**: 8080
- **Interval**: 30 seconds
- **Timeout**: 180 seconds

PCF will automatically:
- Monitor the health endpoint
- Restart failed instances
- Remove unhealthy instances from load balancer

## Testing Deployed Application

### Get Application URL
```powershell
cf app customer-service
# Look for "routes:" section
```

### Test Health Endpoint
```powershell
$appUrl = "https://customer-service.apps.yourdomain.com"
Invoke-WebRequest -Uri "$appUrl/api/customers/health" -UseBasicParsing
```

### Test API Endpoints
```powershell
$baseUrl = "https://customer-service.apps.yourdomain.com/api/customers"

# Get all customers
Invoke-WebRequest -Uri $baseUrl -UseBasicParsing

# Create customer
$body = @{
    firstName="John"
    lastName="Doe"
    email="john@example.com"
    phoneNumber="555-1234"
    address="123 Main"
    city="Springfield"
    country="USA"
    postalCode="12345"
} | ConvertTo-Json

Invoke-WebRequest -Uri $baseUrl -Method Post -ContentType "application/json" -Body $body -UseBasicParsing
```

## Advanced Configuration

### Blue-Green Deployment (Zero Downtime)

```powershell
# Deploy new version as "customer-service-green"
cf push customer-service-green -f manifest.yml

# Test the new version
# Once satisfied, map routes
cf map-route customer-service-green apps.yourdomain.com --hostname customer-service

# Remove old version from route
cf unmap-route customer-service apps.yourdomain.com --hostname customer-service

# Delete old version
cf delete customer-service
```

### Multiple Regions

Create separate manifest files for each region:

**manifest-us-west.yml**
```yaml
applications:
- name: customer-service-us-west
  routes:
  - route: customer-service-us-west.apps.yourdomain.com
```

**manifest-eu-central.yml**
```yaml
applications:
- name: customer-service-eu-central
  routes:
  - route: customer-service-eu.apps.yourdomain.com
```

Deploy to each region:
```powershell
cf target -s us-west
cf push -f manifest-us-west.yml

cf target -s eu-central
cf push -f manifest-eu-central.yml
```

## Security Best Practices

### 1. Use Service Credentials
```powershell
# Store credentials in environment, not in manifest
cf set-env customer-service DB_PASSWORD $(Read-Host -AsSecureString)
```

### 2. Use Network Policies
```powershell
# Restrict traffic between apps
cf add-network-policy customer-service customer-ui --protocol tcp --port 8080
```

### 3. Application Security Group (ASG)
```powershell
# Ensure proper ASGs are configured by your PCF admin
cf security-groups
```

## Performance Tuning

### JVM Options in manifest.yml
```yaml
env:
  JAVA_OPTS: "-XX:+UseG1GC -XX:+UseStringDeduplication -Dserver.tomcat.threads.max=200 -Dserver.tomcat.accept-count=100"
```

### Database Connection Pool
- Default HikariCP settings included
- Adjust based on load testing

### Memory Configuration
- Development: 512M
- Staging: 768M
- Production: 1G+

## Monitoring & Logging

### PCF Built-in Monitoring
```powershell
# View app metrics (if available)
cf top

# View app status
cf app customer-service

# Detailed statistics
cf stats customer-service
```

### Centralized Logging
PCF automatically aggregates logs. Access via:
- PCF Apps Manager UI
- Command line: `cf logs customer-service`
- Syslog drain (if configured)

## Rollback Procedure

### Quick Rollback (Keep Failed Version)
```powershell
# Check deployment history
cf events customer-service

# If push failed, previous version still running
# Restart old version
cf restart customer-service
```

### Full Rollback (Delete Current, Use Previous)
```powershell
# Delete current
cf delete customer-service

# Push previous version
cf push customer-service -f manifest.yml
```

## Useful Commands Summary

```powershell
# Deployment
cf push -f manifest.yml              # Deploy
cf restage customer-service          # Rebuild without changing code
cf restart customer-service          # Restart (keep running)

# Information
cf apps                              # List apps
cf app customer-service              # App details
cf logs customer-service --recent    # Recent logs

# Scaling
cf scale customer-service -i 3       # 3 instances
cf scale customer-service -m 1G      # 1GB memory

# Services
cf services                          # List services
cf create-service postgres11 small customer-db  # Create service
cf bind-service customer-service customer-db    # Bind service

# Cleanup
cf delete customer-service           # Delete app
cf delete-service customer-db        # Delete service
```

## Next Steps

1. **Prepare PCF Environment**
   - Get PCF API endpoint from your admin
   - Obtain credentials

2. **Build Application**
   ```powershell
   mvn clean package -DskipTests
   ```

3. **Configure manifest.yml**
   - Update route hostname
   - Set correct org/space
   - Choose database profile (h2 or postgres)

4. **First Deployment**
   ```powershell
   cf login
   cf push -f manifest.yml
   ```

5. **Verify Deployment**
   ```powershell
   cf app customer-service
   cf logs customer-service --recent
   ```

6. **Test Application**
   - Visit health endpoint
   - Test API endpoints
   - Verify database connectivity

---

**Status**: Ready for PCF deployment  
**Supported Platforms**: Pivotal Cloud Foundry, Cloud Foundry, Tanzu Application Service  
**Java Version**: 17 (compatible with java_buildpack)
