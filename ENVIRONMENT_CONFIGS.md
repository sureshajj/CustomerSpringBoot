# Environment-Specific PCF Configurations

## Development Environment

**File: manifest-dev.yml**

```yaml
applications:
- name: customer-service-dev
  path: target/customer-service-1.0.0.jar
  memory: 512M
  disk_quota: 1G
  instances: 1
  buildpack: java_buildpack_offline
  
  health-check-type: http
  health-check-http-endpoint: /api/customers/health
  
  env:
    spring_profiles_active: h2
    spring_jpa_hibernate_ddl_auto: create-drop
    logging_level_root: INFO
    logging_level_com_microservice_customer: DEBUG
  
  routes:
  - route: customer-service-dev.apps.yourdomain.com
```

**Deploy:**
```powershell
cf target -o my-org -s development
cf push -f manifest-dev.yml
```

---

## Staging Environment

**File: manifest-staging.yml**

```yaml
applications:
- name: customer-service-staging
  path: target/customer-service-1.0.0.jar
  memory: 768M
  disk_quota: 2G
  instances: 1
  buildpack: java_buildpack_offline
  
  health-check-type: http
  health-check-http-endpoint: /api/customers/health
  health-check-interval: 30
  timeout: 180
  
  env:
    spring_profiles_active: postgres
    spring_jpa_hibernate_ddl_auto: update
    logging_level_root: INFO
    logging_level_com_microservice_customer: DEBUG
    JAVA_OPTS: "-XX:+UseG1GC -XX:+UseStringDeduplication -Dserver.tomcat.threads.max=150"
  
  services:
  - customer-db-staging
  
  routes:
  - route: customer-service-staging.apps.yourdomain.com
```

**Setup:**
```powershell
cf target -o my-org -s staging
cf create-service postgresql11 small customer-db-staging
cf push -f manifest-staging.yml
```

---

## Production Environment

**File: manifest-prod.yml**

```yaml
applications:
- name: customer-service-prod
  path: target/customer-service-1.0.0.jar
  memory: 1G
  disk_quota: 2G
  instances: 2
  buildpack: java_buildpack_offline
  
  health-check-type: http
  health-check-http-endpoint: /api/customers/health
  health-check-interval: 30
  timeout: 180
  
  env:
    spring_profiles_active: postgres
    spring_jpa_hibernate_ddl_auto: update
    logging_level_root: WARN
    logging_level_com_microservice_customer: INFO
    JAVA_OPTS: "-XX:+UseG1GC -XX:+UseStringDeduplication -Dserver.tomcat.threads.max=200 -Dserver.tomcat.accept-count=100"
  
  services:
  - customer-db-prod
  
  routes:
  - route: customer-service.apps.yourdomain.com
  - route: api.yourdomain.com
```

**Setup:**
```powershell
cf target -o my-org -s production
cf create-service postgresql11 large customer-db-prod
cf push -f manifest-prod.yml

# Enable auto-scaling
cf enable-autoscaling customer-service-prod
```

---

## Environment Comparison

| Aspect | Development | Staging | Production |
|--------|-------------|---------|-----------|
| **Database** | H2 (In-memory) | PostgreSQL | PostgreSQL |
| **Instances** | 1 | 1 | 2+ |
| **Memory** | 512M | 768M | 1G+ |
| **Logging** | DEBUG | INFO/DEBUG | WARN/INFO |
| **Data Persistence** | Lost on restart | Persistent | Persistent |
| **Auto-scaling** | No | No | Yes |
| **Health Checks** | Every 30s | Every 30s | Every 30s |
| **Route Pattern** | customer-service-dev | customer-service-staging | customer-service |

---

## Deployment Workflow

### 1. Deploy to Development
```powershell
cd C:\VSC\customer-service
mvn clean package -DskipTests

cf login -a https://api.pcf.yourdomain.com -o my-org -s development
cf push -f manifest-dev.yml

cf logs customer-service-dev --recent
```

### 2. Test in Development
```powershell
# Test health
$url = "https://customer-service-dev.apps.yourdomain.com"
Invoke-WebRequest -Uri "$url/api/customers/health" -UseBasicParsing

# Create test customer
$body = @{firstName="Test";lastName="Dev";email="test@dev.com";phoneNumber="555";address="Dev";city="Dev";country="USA";postalCode="00000"} | ConvertTo-Json
Invoke-WebRequest -Uri "$url/api/customers" -Method Post -ContentType "application/json" -Body $body -UseBasicParsing
```

### 3. Promote to Staging
```powershell
cf target -o my-org -s staging

# Create database if first time
cf create-service postgresql11 small customer-db-staging

cf push -f manifest-staging.yml

cf logs customer-service-staging --recent
```

### 4. Test in Staging
```powershell
$url = "https://customer-service-staging.apps.yourdomain.com"
Invoke-WebRequest -Uri "$url/api/customers/health" -UseBasicParsing

# Load test here
# Integration tests
# Database tests
```

### 5. Promote to Production
```powershell
cf target -o my-org -s production

# Create database if first time
cf create-service postgresql11 large customer-db-prod

# Blue-Green Deployment
cf push customer-service-blue -f manifest-prod.yml

# Test blue version
# When satisfied:
cf map-route customer-service-blue apps.yourdomain.com --hostname customer-service
cf delete customer-service  # Delete old green version if exists
cf rename customer-service-blue customer-service
```

---

## Environment Variable Configuration

### Development
```yaml
env:
  spring_profiles_active: h2
  logging_level_com_microservice_customer: DEBUG
  logging_level_root: DEBUG
```

### Staging
```yaml
env:
  spring_profiles_active: postgres
  logging_level_com_microservice_customer: DEBUG
  logging_level_root: INFO
```

### Production
```yaml
env:
  spring_profiles_active: postgres
  logging_level_com_microservice_customer: INFO
  logging_level_root: WARN
  JAVA_OPTS: "-XX:+UseG1GC -XX:+UseStringDeduplication -Dserver.tomcat.threads.max=200"
```

---

## Database Configuration Per Environment

### Development (H2)
- **In-memory**: No external dependency
- **DDL**: `create-drop` (recreate schema)
- **Data**: Lost on restart
- **Best for**: Quick testing, no setup needed

### Staging (PostgreSQL)
- **Service Plan**: Small (adequate for 1 instance)
- **DDL**: `update` (preserve data)
- **Data**: Persistent
- **Best for**: Testing with realistic data

### Production (PostgreSQL)
- **Service Plan**: Large (handles 2+ instances)
- **DDL**: `update` (preserve data)
- **Data**: Persistent with backups
- **Best for**: Live users, high availability

---

## Scaling Per Environment

### Development (Minimal)
```powershell
cf scale customer-service-dev -i 1 -m 512M
```

### Staging (Medium)
```powershell
cf scale customer-service-staging -i 1 -m 768M
```

### Production (High Availability)
```powershell
cf scale customer-service-prod -i 2 -m 1G

# Enable auto-scaling
cf enable-autoscaling customer-service-prod

# View scaling status
cf get-scaling-rules-status customer-service-prod
```

---

## Deployment Commands by Environment

### Push to Development
```powershell
cf push -f manifest-dev.yml
```

### Push to Staging
```powershell
cf push -f manifest-staging.yml
```

### Push to Production
```powershell
cf push -f manifest-prod.yml
```

### Push to All Environments (Sequential)
```powershell
# Build once
mvn clean package -DskipTests

# Deploy to each
cf target -o my-org -s development; cf push -f manifest-dev.yml
cf target -o my-org -s staging; cf push -f manifest-staging.yml
# Manual approval before production
cf target -o my-org -s production; cf push -f manifest-prod.yml
```

---

## Monitoring Per Environment

### Development
```powershell
cf logs customer-service-dev --recent -n 100
```

### Staging
```powershell
cf logs customer-service-staging --recent -n 100
cf app customer-service-staging
```

### Production
```powershell
cf logs customer-service-prod --recent -n 100
cf app customer-service-prod
cf stats customer-service-prod
```

---

## Rollback Per Environment

### Development (Quick Rollback)
```powershell
cf restart customer-service-dev
```

### Staging/Production (Blue-Green Rollback)
```powershell
# If blue failed, green still running
cf delete customer-service-blue
cf rename customer-service customer-service-blue
# Deploy new green
cf push -f manifest-prod.yml
```

---

## Checklist Before Production Deployment

- [ ] All tests passing locally
- [ ] JAR built successfully
- [ ] Staging deployment tested
- [ ] Database connectivity verified
- [ ] Health endpoint responding
- [ ] Load tests completed
- [ ] Security review done
- [ ] Credentials not in code
- [ ] Monitoring configured
- [ ] Rollback plan documented
- [ ] Team notified

---

**Ready to deploy? Start with development, then stage, then production.**
