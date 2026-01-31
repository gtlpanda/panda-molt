# OpenClaw Docker Container

Lightweight, secure Docker container for OpenClaw AI assistant.

## Quick Start

1. Generate secure token:
   ```bash
   openssl rand -hex 32
   ```

2. Edit `.env` file and add your token to `OPENCLAW_GATEWAY_TOKEN`

3. Build and start:
   ```bash
   ./scripts/build.sh
   ./scripts/start.sh
   ```

4. Access gateway:
   ```
   http://localhost:18789/?token=YOUR_TOKEN
   ```

## Management Commands

- **Start**: `./scripts/start.sh`
- **Stop**: `./scripts/stop.sh`
- **Logs**: `./scripts/logs.sh`
- **Backup**: `./scripts/backup.sh`

## Security Notes

⚠️ **Docker Socket Warning**: This container requires access to `/var/run/docker.sock` for sandbox operations. This grants root-equivalent access to the host. Run in an isolated environment if possible.

## Health Check

```bash
curl http://localhost:18789/health
```

## Resource Limits

- Memory: 2GB max
- CPU: 2 cores max
- Logs: 30MB total (10MB × 3 files)

## Persistent Data

Data is stored in Docker volumes:
- `openclaw-config`: Configuration and credentials
- `openclaw-workspace`: User files and agent workspace
- `openclaw-npm-cache`: npm cache (optional)

Backup regularly with `./scripts/backup.sh`

## Troubleshooting

### Container won't start
```bash
# Check logs
./scripts/logs.sh

# Check port conflicts
sudo lsof -i :18789
```

### Health check failing
```bash
# Manual test
docker exec openclaw-gateway curl -v http://localhost:18789/health

# Check if gateway is running
docker exec openclaw-gateway ps aux | grep openclaw
```

### Docker socket permission denied
```bash
# Verify docker group membership
docker exec openclaw-gateway groups
# Should include: docker
```

## Additional Hardening (Optional)

### Use Docker Socket Proxy

For enhanced security, use docker-socket-proxy to limit Docker API access:

```yaml
services:
  docker-proxy:
    image: tecnativa/docker-socket-proxy
    environment:
      CONTAINERS: 1
      IMAGES: 1
      POST: 1
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
    networks:
      - openclaw-net

  openclaw:
    # Remove socket mount, use proxy instead
    environment:
      - DOCKER_HOST=tcp://docker-proxy:2375
```

### Use Reverse Proxy with TLS

Add nginx/traefik in front of OpenClaw for:
- HTTPS/TLS encryption
- Rate limiting
- IP whitelisting
- Authentication gateway

## Container Details

- **Base Image**: node:22-slim (240MB)
- **Total Size**: ~350MB
- **Security**: 93% fewer CVEs than full image
- **User**: Non-root (node:1000)
- **Restart Policy**: unless-stopped (survives reboots)

## Verification Checklist

- ✅ Non-root user (node:1000)
- ✅ Minimal base image (node:22-slim)
- ✅ Minimal packages installed
- ✅ AppArmor profile enabled
- ✅ Resource limits configured
- ✅ Log rotation enabled
- ✅ Health checks configured
- ✅ Restart policy for 24/7 operation
- ⚠️ Docker socket mounted (required but risky)

## Notes

- First start may take 60s for initialization
- API keys can be configured via UI after initial setup
- Backups recommended before updates
- Access UI at `http://localhost:18789/?token=YOUR_TOKEN`
