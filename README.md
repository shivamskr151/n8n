# n8n Production Setup

Production-ready Docker Compose setup for n8n workflow automation platform with PostgreSQL database.

## Features

- ✅ Production-optimized configuration
- ✅ Custom Dockerfile with security hardening
- ✅ Health checks for all services
- ✅ Resource limits and reservations
- ✅ Security hardening (non-root user, no-new-privileges, tmpfs for temp directories)
- ✅ Logging with rotation (10MB max, 3 files)
- ✅ Isolated bridge network (172.20.0.0/16)
- ✅ Environment variable management via `.env` file
- ✅ Data persistence with named volumes
- ✅ Timezone configuration (Asia/Kolkata)
- ✅ Metrics and monitoring enabled

## Prerequisites

- Docker Engine 20.10+
- Docker Compose 2.0+
- At least 4GB RAM available
- 10GB+ free disk space

## Quick Start

1. **Navigate to the project directory:**

   ```bash
   cd /path/to/n8n
   ```

2. **Generate encryption key:**

   ```bash
   ./generate-key.sh
   ```

   This will generate a secure encryption key. Copy the output and add it to your `.env` file.

3. **Update `.env` file:**
   - Add the generated encryption key to `N8N_ENCRYPTION_KEY`
   - Review and adjust other settings as needed
   - **IMPORTANT:** Change all default passwords in production!
   - Default database credentials: `variphi` / `variphi2024` (CHANGE THESE!)

4. **Start the services:**

   ```bash
   docker-compose up -d --build
   ```

5. **Check service status:**

   ```bash
   docker-compose ps
   docker-compose logs -f n8n
   ```

6. **Access n8n:**
   - Open browser: `http://localhost:5678`
   - Complete the initial setup wizard

## Configuration

### Environment Variables

All configuration is managed through the `.env` file. Key variable categories:

#### Database Configuration

- `POSTGRES_DB`: Database name (default: `n8n_db`)
- `POSTGRES_USER`: Database user (default: `variphi`)
- `POSTGRES_PASSWORD`: Database password (default: `variphi2024`)
- `DB_POSTGRESDB_*`: n8n database connection settings

#### n8n Settings

- `N8N_HOST`: Host address (default: `localhost`)
- `N8N_PORT`: Port number (default: `5678`)
- `N8N_PROTOCOL`: Protocol (default: `http`, use `https` in production)
- `N8N_ENCRYPTION_KEY`: **REQUIRED** - Encryption key for workflow data
- `N8N_LOG_LEVEL`: Logging level (default: `info`)
- `N8N_METRICS`: Enable metrics (default: `true`)
- `N8N_DIAGNOSTICS_ENABLED`: Enable diagnostics (default: `false`)

#### Timezone

- `GENERIC_TIMEZONE`: Timezone (default: `Asia/Kolkata`)
- `TZ`: System timezone (default: `Asia/Kolkata`)

#### Resource Limits

- `POSTGRES_CPU_LIMIT`: PostgreSQL CPU limit (default: `2.0`)
- `POSTGRES_MEMORY_LIMIT`: PostgreSQL memory limit (default: `2G`)
- `POSTGRES_CPU_RESERVATION`: PostgreSQL CPU reservation (default: `0.5`)
- `POSTGRES_MEMORY_RESERVATION`: PostgreSQL memory reservation (default: `512M`)
- `N8N_CPU_LIMIT`: n8n CPU limit (default: `2.0`)
- `N8N_MEMORY_LIMIT`: n8n memory limit (default: `2G`)
- `N8N_CPU_RESERVATION`: n8n CPU reservation (default: `0.5`)
- `N8N_MEMORY_RESERVATION`: n8n memory reservation (default: `512M`)

#### Execution Settings

- `EXECUTIONS_PROCESS`: Execution process mode (default: `main`)
- `EXECUTIONS_MODE`: Execution mode (default: `regular`)
- `QUEUE_BULL_REDIS_HOST`: Redis host for queue (optional, empty by default)
- `QUEUE_BULL_REDIS_PORT`: Redis port (default: `6379`)

### Default Resource Limits

Default resource limits:

- **PostgreSQL:** 2 CPU, 2GB RAM (limit) / 0.5 CPU, 512MB RAM (reservation)
- **n8n:** 2 CPU, 2GB RAM (limit) / 0.5 CPU, 512MB RAM (reservation)

Adjust in `.env` based on your workload.

### Dockerfile

The project includes a custom Dockerfile that:

- Uses `n8nio/n8n:latest` as base image
- Creates and secures the `.n8n` directory with proper permissions (700)
- Runs as non-root user (`node`)
- Includes healthcheck configuration
- Sets up proper directory structure for data persistence

### Security Best Practices

1. **Change default passwords** in `.env`
2. **Set strong encryption key** (`N8N_ENCRYPTION_KEY`)
3. **Use HTTPS** in production (set `N8N_PROTOCOL=https`)
4. **Restrict network access** (use reverse proxy like nginx)
5. **Regular backups** of volumes
6. **Keep images updated** regularly

## Maintenance

### View Logs

```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f n8n
docker-compose logs -f postgres
```

### Backup Database

```bash
docker-compose exec postgres pg_dump -U variphi n8n_db > backup_$(date +%Y%m%d_%H%M%S).sql
```

### Restore Database

```bash
docker-compose exec -T postgres psql -U variphi n8n_db < backup_file.sql
```

### Generate Encryption Key

```bash
./generate-key.sh
```

This script generates a secure base64-encoded encryption key using OpenSSL. **Important:** Save this key securely - you'll need it to decrypt your workflows!

### Update Services

```bash
docker-compose pull
docker-compose up -d --build
```

### Stop Services

```bash
docker-compose down
```

### Remove All Data (⚠️ Destructive)

```bash
docker-compose down -v
```

## Monitoring

### Health Checks

Services include health checks that can be monitored:

```bash
docker-compose ps
```

### Metrics

n8n metrics are enabled by default (`N8N_METRICS=true`). Access at:

- Metrics endpoint: `http://localhost:5678/metrics`

### Network

Services run on an isolated bridge network (`n8n-network`) with subnet `172.20.0.0/16`.

## Troubleshooting

### Service won't start

1. Check logs: `docker-compose logs [service-name]`
2. Verify `.env` file has all required variables
3. Check disk space: `df -h`
4. Verify ports are not in use: `netstat -tulpn | grep 5678`

### Database connection errors

1. Ensure PostgreSQL is healthy: `docker-compose ps postgres`
2. Check database credentials in `.env`
3. Verify network connectivity: `docker-compose exec n8n ping postgres`

### Performance issues

1. Increase resource limits in `.env`
2. Check system resources: `docker stats`
3. Review n8n execution logs
4. Consider adding Redis for queue management

## Production Deployment

### Recommended Setup

1. **Use a reverse proxy** (nginx/traefik) for HTTPS
2. **Set up automated backups** (cron job + pg_dump)
3. **Enable monitoring** (Prometheus/Grafana)
4. **Use secrets management** (Docker secrets, Vault, etc.)
5. **Implement log aggregation** (ELK, Loki, etc.)
6. **Set up alerts** for service failures

### Example nginx Configuration

```nginx
server {
    listen 443 ssl http2;
    server_name your-domain.com;
    
    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;
    
    location / {
        proxy_pass http://localhost:5678;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

## Project Structure

```text
n8n/
├── docker-compose.yml    # Main orchestration file
├── Dockerfile            # Custom n8n image with security hardening
├── generate-key.sh       # Script to generate encryption key
├── .env                  # Environment variables (create from template)
└── README.md            # This file
```

## Volumes

The setup creates two named volumes for data persistence:

- `postgres_data`: PostgreSQL database files
- `n8n_data`: n8n workflow data and user files (`/home/node/.n8n`)

## Security Features

1. **Non-root execution**: n8n runs as `node` user
2. **No new privileges**: `no-new-privileges:true` prevents privilege escalation
3. **Tmpfs for temp directories**: `/tmp` and `/var/tmp` use tmpfs for security
4. **File permissions**: `.n8n` directory has restricted permissions (700)
5. **Isolated network**: Services communicate on isolated bridge network
6. **Log rotation**: Logs are rotated (max 10MB, 3 files)
7. **Health checks**: Both services have health checks for monitoring

## License

This setup is for deploying n8n. n8n itself is licensed under the [Sustainable Use License](https://github.com/n8n-io/n8n/blob/master/LICENSE.md).
