# Testing: OpenClaw for Lagoon

**Generated:** 2026-03-17

## Overview

This is an infrastructure/configuration project with **no automated test suite**. Testing is done manually through local development and deployment verification.

## Testing Strategy

### Local Development Testing

**Prerequisites:**
- Docker and Docker Compose installed
- `.env` file configured from `.env.example`

**Steps:**

1. **Build Container:**
   ```bash
   docker-compose build
   ```

2. **Start Services:**
   ```bash
   docker-compose up -d
   ```

3. **View Logs:**
   ```bash
   docker-compose logs -f openclaw-gateway
   ```

4. **Connect to Container:**
   ```bash
   docker compose exec openclaw-gateway bash
   ```

5. **Verify Dashboard URL:**
   - Check logs for dashboard URL with token
   - Or run: `echo $OPENCLAW_GATEWAY_TOKEN`

6. **Test OpenClaw:**
   ```bash
   openclaw --version
   openclaw devices list
   ```

### Manual Verification Checklist

#### Container Startup

- [ ] Container builds without errors
- [ ] Container starts successfully
- [ ] Entrypoint scripts execute in order
- [ ] No errors in startup logs
- [ ] OpenClaw gateway starts on port 3000

#### Configuration

- [ ] `openclaw.json` is generated
- [ ] Models are discovered from amazee.ai
- [ ] Gateway token is set
- [ ] SSH key is configured (if provided)
- [ ] Shell customization is active

#### Integration Tests

**amazee.ai:**
- [ ] Model discovery works
- [ ] Default model is configured
- [ ] API calls succeed

**Slack (if configured):**
- [ ] Bot connects to Slack
- [ ] Messages are received
- [ ] Device pairing works

**Git (if SSH key configured):**
- [ ] SSH key permissions are 600
- [ ] Git clone works
- [ ] Git push works (if write access)

#### Shell Environment

- [ ] Custom prompt displays correctly
- [ ] Welcome message shows on login
- [ ] Dashboard URL is displayed
- [ ] `openclaw` command is in PATH

## Verification Commands

### Container Health

```bash
# Check container status
docker-compose ps

# Check logs
docker-compose logs openclaw-gateway

# Test gateway port
curl http://localhost:3000
```

### Configuration Verification

```bash
# SSH into container
docker compose exec openclaw-gateway bash

# Check OpenClaw config
cat /home/.openclaw/openclaw.json | jq '.'

# Check SSH key
ls -la /home/.ssh/
stat -c '%a' /home/.ssh/key  # Should be 600

# Check OpenClaw version
openclaw --version

# Check gateway status
openclaw gateway status
```

### Lagoon Deployment Testing

**Pre-deployment:**
- [ ] Environment variables configured in Lagoon
- [ ] Routes configured
- [ ] Persistent storage configured

**Post-deployment:**
- [ ] Container starts in Lagoon
- [ ] Can SSH via `lagoon ssh`
- [ ] Dashboard accessible via route
- [ ] Device pairing works

## Testing Environment Variables

### Minimal Config (Required)

```bash
AMAZEEAI_BASE_URL=https://llm.us104.amazee.ai
AMAZEEAI_API_KEY=your-api-key
AMAZEEAI_DEFAULT_MODEL=claude-4-5-sonnet
```

### Full Config (With Optional Features)

```bash
# Required
AMAZEEAI_BASE_URL=https://llm.us104.amazee.ai
AMAZEEAI_API_KEY=your-api-key
AMAZEEAI_DEFAULT_MODEL=claude-4-5-sonnet

# Optional - Slack
SLACK_BOT_TOKEN=xoxb-...
SLACK_APP_TOKEN=xapp-...

# Optional - Git
SSH_PRIVATE_KEY=-----BEGIN OPENSSH PRIVATE KEY-----\n...

# Optional - Custom token
OPENCLAW_GATEWAY_TOKEN=custom-token
```

## Common Issues and Debugging

### Issue: Container won't start

**Check:**
```bash
docker-compose logs openclaw-gateway
```

**Common causes:**
- Missing required environment variables
- Invalid API key
- Port conflict on 3000

### Issue: Model discovery fails

**Check:**
```bash
# In container
curl -H "Authorization: Bearer $AMAZEEAI_API_KEY" \
  "$AMAZEEAI_BASE_URL/v1/model/info"
```

### Issue: SSH key not working

**Check:**
```bash
# In container
ls -la /home/.ssh/
cat /home/.ssh/key | head -1  # Should show key header
```

### Issue: Shell customization not loading

**Check:**
```bash
# In container
cat /home/.bashrc
cat /home/.bashrc.d/openclaw-prompt.sh
source /home/.bashrc
```

## Regression Testing

When making changes, verify:

1. **Build still works:**
   ```bash
   docker-compose build --no-cache
   ```

2. **Fresh start works:**
   ```bash
   docker-compose down -v
   docker-compose up -d
   ```

3. **Entrypoints execute correctly:**
   - Check log output
   - Verify config files generated
   - Check permissions

4. **Integration still works:**
   - Test amazee.ai connection
   - Test dashboard access
   - Test device pairing

## Load Testing

Not applicable for this infrastructure project. Performance testing would be done at the OpenClaw application level, not the container configuration level.

## Security Testing

### Secrets Handling

- [ ] No secrets in Docker image layers
- [ ] SSH key permissions are 600
- [ ] Environment variables not logged
- [ ] Config file has appropriate permissions

### Network Security

- [ ] Gateway auth token required
- [ ] CORS configured for allowed origins only
- [ ] No exposed ports besides 3000

## CI/CD Testing

No automated CI/CD pipeline is configured for this repository. Testing is manual:

1. Local Docker Compose testing
2. Lagoon deployment to dev environment
3. Verification in Lagoon
4. Promotion to production

## Documentation Testing

- [ ] README instructions are accurate
- [ ] Example commands work
- [ ] Environment variable examples are correct
- [ ] Links are valid
