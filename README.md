# Virtual Garden Server

A modern, production-ready Go server with PostgreSQL, Redis, RabbitMQ, GORM ORM, and Atlas migrations.

## 🚀 Features

- **RESTful API** with Gin framework
- **PostgreSQL** database with GORM ORM
- **Redis** caching and session management
- **RabbitMQ** message broker for async processing
- **Atlas** for declarative database migrations
- **Docker Compose** for easy development and deployment
- **CLI tools** with Cobra and Viper
- **Pretty terminal output** with PTerm
- **Health checks** and monitoring
- **Hot reload** development with Air

## 📋 Tech Stack

### Core
- **Go 1.24.5** - Programming language
- **Gin** - HTTP web framework
- **GORM** - ORM library

### Databases & Caching
- **PostgreSQL 17** - Primary database
- **Redis 7** - Cache and session store
- **RabbitMQ 3** - Message broker

### Tools & Libraries
- **Atlas** - Database schema management
- **Cobra** - CLI framework
- **Viper** - Configuration management
- **PTerm** - Terminal UI
- **Testcontainers** - Integration testing

## 🏃 Quick Start

### Prerequisites
- Docker & Docker Compose
- Go 1.24.5+ (for local development)
- Make (optional, for convenience commands)

### Setup

1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd virtual-garden-server
   ```

2. **Configure environment:**
   ```bash
   cp .env.example .env
   # Edit .env with your configuration
   ```

3. **Start all services:**
   ```bash
   make docker-run
   # or
   docker compose up -d --build
   ```

4. **Verify it's running:**
   ```bash
   curl http://localhost:8080/health
   ```

### Access Services

- **Application:** http://localhost:8080
- **RabbitMQ Management:** http://localhost:15672 (admin/rabbitmq_password)
- **PostgreSQL:** localhost:5432
- **Redis:** localhost:6379

## 📚 Documentation

- **[DOCKER.md](DOCKER.md)** - Docker setup and deployment guide
- **[GORM_ATLAS.md](GORM_ATLAS.md)** - GORM ORM and Atlas migrations guide
- **[PACKAGES.md](PACKAGES.md)** - Complete package reference and architecture

## 🛠️ Development

### Makefile Commands

**Build and run:**
```bash
make all          # Build and test
make build        # Build the application
make run          # Run locally (requires local PostgreSQL)
```

**Docker:**
```bash
make docker-run   # Start all services with Docker Compose
make docker-down  # Stop and remove containers
```

**Testing:**
```bash
make test         # Run unit tests
make itest        # Run integration tests
```

**Development:**
```bash
make watch        # Run with live reload (Air)
make clean        # Clean build artifacts
```

### Project Structure

```
virtual-garden-server/
├── cmd/
│   └── api/
│       └── main.go              # Application entry point
├── internal/
│   ├── database/
│   │   ├── database.go          # Database service (pgx)
│   │   ├── gorm.go              # GORM database service
│   │   └── schema/              # Atlas schema definitions
│   │       └── schema.sql
│   ├── models/                  # GORM models
│   │   └── user.go
│   └── server/
│       ├── server.go            # Server setup
│       └── routes.go            # Route definitions
├── migrations/                  # Atlas migration files
├── atlas.hcl                    # Atlas configuration
├── docker-compose.yml           # Docker services
├── Dockerfile                   # Application container
├── .env.example                 # Environment variables template
└── Makefile                     # Build commands
```

## 🔧 Configuration

All configuration is done via environment variables. See `.env.example` for all available options.

### Key Environment Variables

```bash
# Application
PORT=8080

# PostgreSQL
BLUEPRINT_DB_HOST=psql_bp
BLUEPRINT_DB_PORT=5432
BLUEPRINT_DB_DATABASE=virtual_garden
BLUEPRINT_DB_USERNAME=postgres
BLUEPRINT_DB_PASSWORD=your_password

# Redis
REDIS_HOST=redis
REDIS_PORT=6379
REDIS_PASSWORD=redis_password

# RabbitMQ
RABBITMQ_HOST=rabbitmq
RABBITMQ_PORT=5672
RABBITMQ_USER=admin
RABBITMQ_PASSWORD=rabbitmq_password
```

## 🧪 Testing

```bash
# Run all tests
go test ./...

# Run with coverage
go test -cover ./...

# Run integration tests
make itest

# Run specific test
go test -v ./internal/database
```

## 📦 Database Migrations

Using Atlas for schema management:

```bash
# Generate migration
atlas migrate diff migration_name \
  --env docker \
  --to file://internal/database/schema

# Apply migrations
atlas migrate apply --env docker

# Check migration status
atlas migrate status --env docker
```

See [GORM_ATLAS.md](GORM_ATLAS.md) for detailed migration workflows.

## 🐳 Docker Services

The application uses Docker Compose with the following services:

| Service | Image | Port | Purpose |
|---------|-------|------|---------|
| app | Custom | 8080 | Go application |
| psql_bp | postgres:17-alpine | 5432 | PostgreSQL database |
| redis | redis:7-alpine | 6379 | Cache & sessions |
| rabbitmq | rabbitmq:3-management | 5672, 15672 | Message broker |

All services include health checks and automatic restart policies.

## 🔒 Security

- Non-root user in Docker containers
- Password-protected Redis
- Isolated Docker network
- Environment-based secrets
- SQL injection protection via GORM

**⚠️ Important:** Change all default passwords in `.env` before deploying to production!

## 🚢 Deployment

For production deployment:

1. Use Docker secrets or a secrets manager
2. Enable SSL/TLS for all services
3. Configure resource limits
4. Set up monitoring and logging
5. Use a reverse proxy (nginx, Traefik)
6. Regular backups of PostgreSQL data

See [DOCKER.md](DOCKER.md) for detailed deployment instructions.

## 📝 License

[Your License Here]

## 🤝 Contributing

[Your Contributing Guidelines Here]

## 📧 Contact

[Your Contact Information Here]

---

**Built with ❤️ using Go and modern DevOps practices**

