# Virtual Garden Server - Installed Packages Summary

## Overview
This document provides a comprehensive list of all installed packages and services in the Virtual Garden Server project.

---

## Docker Services

### 1. PostgreSQL (`psql_bp`)
- **Image:** `postgres:17-alpine`
- **Purpose:** Primary relational database
- **Port:** 5432 (configurable)
- **Volume:** `psql_volume_bp`
- **Health Check:** `pg_isready`

### 2. Redis (`redis`)
- **Image:** `redis:7-alpine`
- **Purpose:** In-memory cache and session store
- **Port:** 6379 (configurable)
- **Volume:** `redis_volume`
- **Features:** Password authentication, persistence

### 3. RabbitMQ (`rabbitmq`)
- **Image:** `rabbitmq:3-management-alpine`
- **Purpose:** Message broker for async processing
- **Ports:** 
  - 5672 (AMQP)
  - 15672 (Management UI)
- **Volume:** `rabbitmq_volume`
- **Features:** Management UI, default vhost

### 4. Application (`app`)
- **Build:** Custom Dockerfile
- **Purpose:** Main Go application server
- **Port:** 8080 (configurable)
- **Dependencies:** PostgreSQL, Redis, RabbitMQ

---

## Go Packages

### Core Framework & Server
| Package | Version | Purpose |
|---------|---------|---------|
| `github.com/gin-gonic/gin` | v1.11.0 | HTTP web framework |
| `github.com/gin-contrib/cors` | v1.7.6 | CORS middleware |

### Database & ORM
| Package | Version | Purpose |
|---------|---------|---------|
| `github.com/jackc/pgx/v5` | v5.7.6 | PostgreSQL driver (low-level) |
| `gorm.io/gorm` | v1.31.1 | ORM library |
| `gorm.io/driver/postgres` | v1.6.0 | GORM PostgreSQL driver |
| `ariga.io/atlas-go-sdk` | v0.7.2 | Database schema management SDK |

### Caching
| Package | Version | Purpose |
|---------|---------|---------|
| `github.com/redis/go-redis/v9` | v9.17.2 | Redis client |

### Message Queue
| Package | Version | Purpose |
|---------|---------|---------|
| `github.com/rabbitmq/amqp091-go` | v1.10.0 | RabbitMQ AMQP client |

### CLI & Configuration
| Package | Version | Purpose |
|---------|---------|---------|
| `github.com/spf13/cobra` | v1.10.2 | CLI framework |
| `github.com/spf13/viper` | v1.21.0 | Configuration management |
| `github.com/joho/godotenv` | v1.5.1 | Environment variable loader |

### Terminal UI
| Package | Version | Purpose |
|---------|---------|---------|
| `github.com/pterm/pterm` | v0.12.82 | Pretty terminal output |

### Testing
| Package | Version | Purpose |
|---------|---------|---------|
| `github.com/testcontainers/testcontainers-go` | v0.40.0 | Integration testing with containers |
| `github.com/testcontainers/testcontainers-go/modules/postgres` | v0.40.0 | PostgreSQL test containers |

---

## Environment Variables

### Application
```bash
PORT=8080                          # Application server port
```

### PostgreSQL
```bash
BLUEPRINT_DB_HOST=psql_bp          # Database host
BLUEPRINT_DB_PORT=5432             # Database port
BLUEPRINT_DB_DATABASE=virtual_garden  # Database name
BLUEPRINT_DB_USERNAME=postgres     # Database username
BLUEPRINT_DB_PASSWORD=***          # Database password
BLUEPRINT_DB_SCHEMA=public         # Database schema
```

### Redis
```bash
REDIS_HOST=redis                   # Redis host
REDIS_PORT=6379                    # Redis port
REDIS_PASSWORD=***                 # Redis password
REDIS_DB=0                         # Redis database number
```

### RabbitMQ
```bash
RABBITMQ_HOST=rabbitmq             # RabbitMQ host
RABBITMQ_PORT=5672                 # AMQP port
RABBITMQ_USER=admin                # RabbitMQ username
RABBITMQ_PASSWORD=***              # RabbitMQ password
RABBITMQ_VHOST=/                   # RabbitMQ virtual host
RABBITMQ_MGMT_PORT=15672           # Management UI port
```

---

## Package Purposes & Use Cases

### 1. **Gin Framework**
- Fast HTTP router and middleware
- RESTful API development
- Request/response handling
- JSON serialization

**Example:**
```go
router := gin.Default()
router.GET("/api/users", getUsersHandler)
router.POST("/api/users", createUserHandler)
```

### 2. **GORM**
- Object-Relational Mapping
- Database migrations
- Query building
- Associations and relationships

**Example:**
```go
db := database.GetGorm()
var users []models.User
db.Where("active = ?", true).Find(&users)
```

### 3. **Redis**
- Session management
- Caching frequently accessed data
- Rate limiting
- Real-time analytics

**Example:**
```go
rdb := redis.NewClient(&redis.Options{
    Addr: "redis:6379",
    Password: os.Getenv("REDIS_PASSWORD"),
})
rdb.Set(ctx, "key", "value", time.Hour)
```

### 4. **RabbitMQ**
- Asynchronous task processing
- Event-driven architecture
- Message queuing
- Microservices communication

**Example:**
```go
conn, _ := amqp091.Dial("amqp://user:pass@rabbitmq:5672/")
ch, _ := conn.Channel()
ch.Publish("", "queue_name", false, false, amqp091.Publishing{
    Body: []byte("message"),
})
```

### 5. **Cobra**
- CLI command structure
- Subcommands and flags
- Help generation
- Command validation

**Example:**
```go
var rootCmd = &cobra.Command{
    Use:   "app",
    Short: "Virtual Garden Server",
}
rootCmd.Execute()
```

### 6. **Viper**
- Configuration file management (JSON, YAML, TOML)
- Environment variable binding
- Remote config (etcd, Consul)
- Live watching and reloading

**Example:**
```go
viper.SetConfigName("config")
viper.AddConfigPath(".")
viper.ReadInConfig()
port := viper.GetInt("server.port")
```

### 7. **PTerm**
- Colored terminal output
- Progress bars
- Spinners and tables
- Interactive prompts

**Example:**
```go
pterm.Success.Println("Operation completed!")
pterm.Error.Println("Something went wrong")
```

### 8. **Atlas**
- Declarative schema management
- Automatic migration generation
- Schema versioning
- Database inspection and validation

**Example:**
```bash
atlas migrate diff add_users_table \
  --env docker \
  --to file://internal/database/schema
```

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│                     Client Requests                      │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
         ┌───────────────────────┐
         │   Gin HTTP Server     │
         │   (Port 8080)         │
         └───────────┬───────────┘
                     │
        ┌────────────┼────────────┐
        │            │            │
        ▼            ▼            ▼
   ┌────────┐  ┌─────────┐  ┌──────────┐
   │ GORM   │  │  Redis  │  │ RabbitMQ │
   │   ORM  │  │  Cache  │  │  Queue   │
   └────┬───┘  └─────────┘  └──────────┘
        │
        ▼
   ┌──────────┐
   │PostgreSQL│
   │ Database │
   └──────────┘
```

---

## Quick Start Commands

### Start All Services
```bash
docker compose up -d
```

### View Logs
```bash
# All services
docker compose logs -f

# Specific service
docker compose logs -f app
docker compose logs -f redis
docker compose logs -f rabbitmq
```

### Access Services

**Application:**
```bash
curl http://localhost:8080/health
```

**PostgreSQL:**
```bash
docker compose exec psql_bp psql -U postgres -d virtual_garden
```

**Redis:**
```bash
docker compose exec redis redis-cli -a redis_password
```

**RabbitMQ Management UI:**
```
http://localhost:15672
Username: admin
Password: rabbitmq_password
```

### Run Migrations
```bash
# Generate migration
docker compose exec app atlas migrate diff migration_name \
  --env docker

# Apply migrations
docker compose exec app atlas migrate apply --env docker
```

---

## Development Workflow

1. **Start Services:**
   ```bash
   make docker-run
   ```

2. **Run with Live Reload:**
   ```bash
   make watch
   ```

3. **Run Tests:**
   ```bash
   make test
   ```

4. **Run Integration Tests:**
   ```bash
   make itest
   ```

5. **Stop Services:**
   ```bash
   make docker-down
   ```

---

## Documentation

- **Docker Setup:** See [DOCKER.md](DOCKER.md)
- **GORM & Atlas:** See [GORM_ATLAS.md](GORM_ATLAS.md)
- **API Documentation:** (To be added)

---

## Next Steps

1. **Implement Authentication:**
   - JWT tokens
   - Session management with Redis
   - Password hashing (bcrypt)

2. **Add Background Jobs:**
   - Worker processes with RabbitMQ
   - Scheduled tasks
   - Email notifications

3. **Implement Caching:**
   - Redis caching layer
   - Cache invalidation strategies
   - Session storage

4. **Add Monitoring:**
   - Prometheus metrics
   - Health check endpoints
   - Logging aggregation

5. **API Development:**
   - RESTful endpoints
   - Request validation
   - Error handling
   - Rate limiting

---

## Package Update Commands

```bash
# Update all packages
go get -u ./...

# Update specific package
go get -u github.com/gin-gonic/gin

# Tidy dependencies
go mod tidy

# Verify dependencies
go mod verify
```

---

## Troubleshooting

### Redis Connection Issues
```bash
# Test connection
docker compose exec redis redis-cli -a redis_password ping

# Check logs
docker compose logs redis
```

### RabbitMQ Connection Issues
```bash
# Check status
docker compose exec rabbitmq rabbitmqctl status

# List queues
docker compose exec rabbitmq rabbitmqctl list_queues
```

### Database Migration Issues
```bash
# Check migration status
docker compose exec app atlas migrate status --env docker

# Inspect current schema
docker compose exec app atlas schema inspect --env docker
```

---

## Security Notes

1. **Change Default Passwords:** Update all passwords in `.env` file
2. **Use Secrets Management:** For production, use Docker secrets or vault
3. **Enable SSL/TLS:** Configure SSL for PostgreSQL and Redis in production
4. **Network Isolation:** Services communicate via internal Docker network
5. **Non-Root User:** Application runs as non-root user in container

---

## Performance Optimization

1. **Connection Pooling:** Configured in GORM and pgx
2. **Redis Caching:** Cache frequently accessed data
3. **Database Indexing:** Use Atlas to manage indexes
4. **Query Optimization:** Use GORM's preloading to avoid N+1 queries
5. **Async Processing:** Offload heavy tasks to RabbitMQ workers

---

Last Updated: 2025-12-21
