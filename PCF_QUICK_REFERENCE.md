# PCF Deployment Quick Reference

## Files Created

1. **manifest.yml** - PCF deployment configuration
2. **PCF_DEPLOYMENT_GUIDE.md** - Complete deployment guide
3. **This file** - Quick reference

## One-Command Deployment

```powershell
# Build and deploy to PCF
cd C:\VSC\customer-service
mvn clean package -DskipTests
cf login
cf push -f manifest.yml
```

## Essential PCF Commands

```powershell
# Authentication
cf login -a <API_ENDPOINT> -u <USERNAME> -p <PASSWORD>
cf logout

# Deployment
cf push -f manifest.yml           # Deploy with manifest
cf push customer-service          # Deploy specific app
cf push customer-service -i 2     # Deploy with 2 instances

# View Status
cf apps                           # List all apps
cf app customer-service           # Single app details
cf logs customer-service --recent # View logs
cf events customer-service        # View events

# Scaling
cf scale customer-service -i 3    # 3 instances
cf scale customer-service -m 1G   # 1GB memory
cf restart customer-service       # Restart app

# Services (Database)
cf services                                          # List services
cf create-service postgres11 small customer-db       # Create PostgreSQL
cf bind-service customer-service customer-db         # Connect to app
cf unbind-service customer-service customer-db       # Disconnect

# Maintenance
cf restage customer-service       # Rebuild & restart
cf delete customer-service        # Delete app
cf env customer-service           # View environment variables
cf set-env customer-service KEY VALUE  # Set variable
```

## Configuration in manifest.yml

| Setting | Value | Purpose |
|---------|-------|---------|
| `name` | customer-service | App name in PCF |
| `path` | target/customer-service-1.0.0.jar | JAR location |
| `memory` | 512M | RAM allocation |
| `instances` | 1 | Number of app instances |
| `routes` | customer-service.apps.yourdomain.com | Public URL |
| `health-check-http-endpoint` | /api/customers/health | Health monitoring |
| `spring_profiles_active` | h2 or postgres | Database profile |

## Environment Variables

```yaml
env:
  spring_profiles_active: h2                    # Use H2 database
  spring_profiles_active: postgres              # Use PostgreSQL
  spring_jpa_hibernate_ddl_auto: create-drop    # Recreate schema
  spring_jpa_hibernate_ddl_auto: update         # Add columns only
  logging_level_root: INFO                      # Root log level
  logging_level_com_microservice_customer: DEBUG # App log level
```

## Database Setup (PostgreSQL)

```powershell
# Step 1: Create service
cf create-service postgresql11 small customer-db-prod

# Step 2: Update manifest.yml
# Uncomment services section and add:
# services:
# - customer-db-prod

# Step 3: Deploy
cf push -f manifest.yml

# Step 4: Verify connection
cf logs customer-service --recent | Select-String "database" 
```

## Troubleshooting

| Issue | Command |
|-------|---------|
| App won't start | `cf logs customer-service --recent` |
| Out of memory | `cf scale customer-service -m 1G` |
| Port conflict | Check other apps on same org/space |
| Database error | Verify service binding: `cf services` |
| Health check failing | Ensure `/api/customers/health` endpoint exists |

## API Endpoints After Deployment

```
Health:     https://customer-service.apps.yourdomain.com/api/customers/health
Get All:    https://customer-service.apps.yourdomain.com/api/customers
Get By ID:  https://customer-service.apps.yourdomain.com/api/customers/{id}
Get By Email: https://customer-service.apps.yourdomain.com/api/customers/email/{email}
Create:     https://customer-service.apps.yourdomain.com/api/customers (POST)
Update:     https://customer-service.apps.yourdomain.com/api/customers/{id} (PUT)
Delete:     https://customer-service.apps.yourdomain.com/api/customers/{id} (DELETE)
```

## Useful Aliases (Optional PowerShell)

```powershell
# Add to PowerShell profile ($PROFILE)
Set-Alias -Name cfpush -Value {cf push -f manifest.yml}
Set-Alias -Name cflogs -Value {cf logs customer-service --recent}
Set-Alias -Name cfapp -Value {cf app customer-service}

# Usage:
cfpush
cflogs
cfapp
```

## Common Scenarios

### Deploy Development Version (H2)
```powershell
cf target -o my-org -s development
cf push customer-service-dev -f manifest.yml
```

### Deploy Production Version (PostgreSQL + HA)
```powershell
cf create-service postgres11 large customer-db-prod
cf target -o my-org -s production

# Edit manifest.yml:
# - name: customer-service-prod
#   instances: 2
#   memory: 1G
#   env:
#     spring_profiles_active: postgres
#   services:
#   - customer-db-prod

cf push -f manifest.yml
```

### Scale to 3 Instances
```powershell
cf scale customer-service -i 3
cf app customer-service  # Verify
```

### Update Code and Redeploy
```powershell
mvn clean package -DskipTests
cf push -f manifest.yml  # Automatically restarts app
```

### Monitor Real-time
```powershell
cf logs customer-service  # Ctrl+C to exit
```

### Zero-Downtime Update (Blue-Green)
```powershell
# Deploy as new instance
cf push customer-service-v2 -f manifest.yml

# Test new version
# When ready, add route and remove old
cf map-route customer-service-v2 apps.yourdomain.com --hostname customer-service
cf delete customer-service
```

## Performance Expectations

| Operation | Time |
|-----------|------|
| First push | 2-3 minutes |
| Subsequent push | 1-2 minutes |
| Health check | Every 30 seconds |
| Instance startup | ~4-5 seconds |
| Scaling (add instance) | ~30-60 seconds |

## Support Resources

- PCF CLI Docs: https://docs.cloudfoundry.org/cf-cli/
- Spring Boot PCF: https://spring.io/blog/2015/10/13/boot-up-cloud-foundry-applications-quickly
- Your PCF Admin Contact: [Add contact info]
- PCF Docs: https://docs.pivotal.io/pivotalcf/

---

**Ready to deploy? Start with:**
```powershell
cf login
cf push -f manifest.yml
```
