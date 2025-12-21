# Virtual Garden Server - Docker Setup

## Quick Start

### Prerequisites
- Docker (v20.10 or higher)
- Docker Compose (v2.0 or higher)

### Setup Instructions

1. **Clone the repository** (if you haven't already):
   ```bash
   git clone <repository-url>
   cd virtual-garden-server
   ```

2. **Configure environment variables**:
   ```bash
   cp .env.example .env
   ```
   
   Edit `.env` and update the values as needed:
   - `PORT`: Application port (default: 8080)
   - `BLUEPRINT_DB_DATABASE`: Database name
   - `BLUEPRINT_DB_USERNAME`: Database username
   - `BLUEPRINT_DB_PASSWORD`: Database password (use a strong password!)
   - `BLUEPRINT_DB_SCHEMA`: Database schema (default: public)

3. **Start the services**:
   ```bash
   docker compose up --build
   ```
   
   Or run in detached mode:
   ```bash
   docker compose up -d --build
   ```

4. **Verify the application is running**:
   ```bash
   curl http://localhost:8080/health
   ```

### Available Make Commands

The project includes a Makefile for convenience:

- `make docker-run` - Build and start all services
- `make docker-down` - Stop and remove all containers
- `make build` - Build the Go binary locally
- `make run` - Run the application locally (requires local PostgreSQL)
- `make test` - Run unit tests
- `make itest` - Run integration tests
- `make watch` - Run with live reload (using Air)

### Docker Services

#### Application Service (`app`)
- **Image**: Built from local Dockerfile
- **Port**: 8080 (configurable via `PORT` env var)
- **Health Check**: HTTP GET to `/health` endpoint
- **Dependencies**: Waits for PostgreSQL to be healthy before starting

#### PostgreSQL Service (`psql_bp`)
- **Image**: postgres:17-alpine
- **Port**: 5432 (configurable via `BLUEPRINT_DB_PORT` env var)
- **Volume**: `psql_volume_bp` for data persistence
- **Health Check**: PostgreSQL `pg_isready` command

### Network Architecture

Both services run on a dedicated bridge network (`virtual-garden-network`) for isolated communication:
- The app connects to PostgreSQL using the service name `psql_bp` as hostname
- PostgreSQL is accessible from the host on port 5432 (or custom port)
- The application is accessible from the host on port 8080 (or custom port)

### Dockerfile Details

The Dockerfile uses a multi-stage build:

1. **Builder Stage** (golang:1.25-alpine):
   - Installs build dependencies
   - Downloads Go modules
   - Compiles a static binary with optimizations

2. **Runtime Stage** (alpine:latest):
   - Minimal Alpine Linux base (~5MB)
   - Includes ca-certificates for HTTPS
   - Includes wget for health checks
   - Runs as non-root user (nonroot:nonroot)
   - Only contains the compiled binary

### Troubleshooting

#### Database Connection Issues
If the app can't connect to the database:
1. Check that PostgreSQL is healthy: `docker compose ps`
2. Verify environment variables: `docker compose config`
3. Check logs: `docker compose logs psql_bp`

#### Application Not Starting
1. Check application logs: `docker compose logs app`
2. Verify the health endpoint: `docker compose exec app wget -O- http://localhost:8080/health`
3. Ensure the PORT environment variable matches the exposed port

#### Rebuilding After Code Changes
```bash
docker compose down
docker compose up --build
```

#### Accessing PostgreSQL Directly
```bash
docker compose exec psql_bp psql -U <username> -d <database>
```

### Production Considerations

For production deployments:

1. **Use secrets management** instead of `.env` files
2. **Configure resource limits** in docker-compose.yml:
   ```yaml
   deploy:
     resources:
       limits:
         cpus: '1'
         memory: 512M
   ```
3. **Use a reverse proxy** (nginx, Traefik) for SSL/TLS termination
4. **Set up monitoring** and logging aggregation
5. **Configure backup strategy** for PostgreSQL volumes
6. **Use specific image tags** instead of `latest`

### Development Workflow

For local development with live reload:

```bash
# Start only the database
docker compose up -d psql_bp

# Run the app locally with Air (live reload)
make watch
```

This allows you to develop with live reload while using the containerized database.

### Cleaning Up

To remove all containers, networks, and volumes:
```bash
docker compose down -v
```

**Warning**: This will delete all database data!
