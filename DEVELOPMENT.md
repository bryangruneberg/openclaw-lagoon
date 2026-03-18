# Development Guide

This document provides internal development documentation for the OpenClaw Development Container project. It complements the user-facing [README.md](README.md) with testing procedures, advanced troubleshooting, and architectural details.

**Target audience:** Project contributors and maintainers  
**User documentation:** See [README.md](README.md) for usage instructions

---

## Testing

The project includes an automated test suite to validate the development container build process and amazee.ai integration.

### Running Tests

Execute the full test suite:

```bash
./scripts/test.sh
```

This will run:
1. **Build test (no patches)** - Validates baseline Docker build
2. **Build test (valid patches)** - Validates patch application works
3. **Build test (invalid patches)** - Validates patch failures are handled
4. **amazee.ai integration test** - Validates model discovery (requires API credentials)

### Test Requirements

- Docker 20.10+ with BuildKit enabled
- Docker daemon running
- For amazee.ai tests: Valid API credentials in `.env` file

### Test Output

The test script provides colored output:
- `[PASS]` - Test completed successfully
- `[FAIL]` - Test failed (see output for details)
- `[INFO]` - Informational messages

Example output:
```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  OpenClaw Development Container Tests
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[INFO] Testing Docker build with no patches...
[PASS] Build with no patches (245s)
[INFO] Testing Docker build with valid patches...
[PASS] Build with valid patches (189s)
[PASS] Valid patch was applied during build
...
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Test Summary
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Total time: 512s
Passed: 5
Failed: 0
✓ All tests passed
```

### Test Fixtures

Test patches are located in `patches/test/`:
- `valid.patch` - Applies cleanly to package.json
- `invalid.patch` - Targets nonexistent file (should fail)

These are used by the test suite to validate patch handling.

### Adding New Tests

To add a new test case:

1. **For patch tests**: Add test function to `scripts/test-patches.sh`
2. **For build tests**: Add test function to `scripts/test.sh`
3. **For test fixtures**: Add patch files to `patches/test/`

Test function template:
```bash
test_my_feature() {
    local test_start=$(date +%s)
    log_info "Testing my feature..."

    # Your test logic here
    if [ success_condition ]; then
        local duration=$(($(date +%s) - test_start))
        log_pass "My feature works (${duration}s)"
    else
        log_fail "My feature failed"
    fi
}
```

Follow the existing patterns for:
- Using `log_info`, `log_pass`, `log_fail` for output
- Recording timing with `test_start` and `duration`
- Cleaning up any resources created
- Returning appropriate exit codes

---

## Architecture

### Container Structure

The development container is built from `Dockerfile.dev` with this layer structure:

```
1. Base image (node:22-bookworm)
   ↓
2. System packages (git, tini, ssh, build tools)
   ↓
3. User setup (openclaw:10000, permissions)
   ↓
4. pnpm installation
   ↓
5. Lagoon scripts copy (.lagoon/)
   ↓
6. Patches copy (patches/)
   ↓
7. OpenClaw clone (git clone --depth 1)
   ↓
8. Patch application (.lagoon/apply-patches.sh)
   ↓
9. Dependency install (pnpm install)
   ↓
10. Build (pnpm build)
```

### Patch Application Flow

```
Dockerfile.dev
    ↓
COPY patches/ /patches/
    ↓
RUN /lagoon/apply-patches.sh
    ↓
find /patches -name "*.patch" -o -name "*.diff"
    ↓
for each patch:
    git apply --check (validate)
    git apply (apply)
    ↓
Continue build...
```

### Entrypoint System

The container uses Lagoon's entrypoint pattern:

- `/lagoon/entrypoints.sh` - Main entrypoint (called by tini)
- `/lagoon/entrypoints/*.sh` - Individual setup scripts
  - `05-ssh-key.sh` - SSH key setup
  - `50-shell-config.sh` - Shell customization
  - `60-amazeeai-config.sh` - Model discovery

Scripts are executed in alphabetical order.

---

## Advanced Troubleshooting

### Build Performance

**Slow builds:**
- First build downloads base image (~500MB)
- Subsequent builds use layer cache
- Use `docker build --no-cache` only when debugging layer issues
- Consider Docker BuildKit for parallel layer builds: `DOCKER_BUILDKIT=1`

**Build timing by stage:**
1. System packages: ~30s
2. pnpm install: ~20s
3. Git clone: ~10s (shallow clone with --depth 1)
4. Patch application: ~5s
5. OpenClaw pnpm install: ~60s
6. OpenClaw build: ~120s

Total: ~4-5 minutes with cache, ~8-10 minutes clean

### Debugging Patch Failures

When a patch fails to apply:

1. **Check patch format:**
   ```bash
   # Validate unified diff format
   head -5 your.patch
   # Should show: ---, +++, @@ lines
   ```

2. **Test patch manually:**
   ```bash
   # Clone OpenClaw separately
   git clone --depth 1 --branch main https://github.com/openclaw/openclaw.git /tmp/oc-test
   cd /tmp/oc-test

   # Try applying patch
   git apply --check /path/to/your.patch
   git apply /path/to/your.patch
   ```

3. **View build context:**
   ```bash
   # Build with progress output
   docker build -f Dockerfile.dev --progress=plain . 2>&1 | tee build.log

   # Search for patch-related output
   grep -A5 -B5 "apply-patches" build.log
   ```

### amazee.ai Integration Issues

**Model discovery fails:**

1. Check environment variables:
   ```bash
   docker run --rm your-image env | grep AMAZEEAI
   ```

2. Verify API connectivity:
   ```bash
   curl -H "Authorization: Bearer $AMAZEEAI_API_KEY" \
        "$AMAZEEAI_BASE_URL/v1/model/info"
   ```

3. Check entrypoint logs:
   ```bash
   docker logs your-container | grep amazeeai-config
   ```

**Common issues:**
- `AMAZEEAI_BASE_URL` has trailing slash (script strips it, but verify)
- API key doesn't have model access
- Network connectivity from container

### Docker Issues

**Permission denied:**
```bash
# Linux: Add user to docker group
sudo usermod -aG docker $USER
# Log out and back in for changes to take effect
```

**Disk space:**
```bash
# Clean up unused images
docker image prune -a

# Clean up build cache
docker builder prune

# See disk usage
docker system df
```

**Build cache invalidation:**
```bash
# Force rebuild without cache
docker build -f Dockerfile.dev --no-cache .

# Target specific stage
docker build -f Dockerfile.dev --target dependencies .
```

---

## Development Workflow

### Making Changes

1. **Test locally first:**
   ```bash
   ./scripts/test.sh
   ```

2. **Verify specific scenario:**
   ```bash
   # Test just the build
   docker build -f Dockerfile.dev --build-arg OPENCLAW_VERSION=main .

   # Test with specific patches
   cp patches/examples/01-hello-world.patch patches/
   docker build -f Dockerfile.dev . && echo "Success"
   rm patches/01-hello-world.patch
   ```

3. **Commit when tests pass:**
   ```bash
   git add .
   git commit -m "feat: description of change"
   ```

### Release Checklist

Before considering a phase complete:

- [ ] All tests pass (`./scripts/test.sh`)
- [ ] No TODO comments in code
- [ ] Documentation updated (if needed)
- [ ] Changes committed to git
- [ ] README.md not modified (user docs are separate)

---

## Phase 4 Completion Notes

**Completed:** 2026-03-18

**Deliverables:**
- ✅ Automated test suite (scripts/test.sh, scripts/test-patches.sh)
- ✅ Test fixtures (patches/test/valid.patch, patches/test/invalid.patch)
- ✅ amazee.ai integration testing
- ✅ DEVELOPMENT.md documentation

**Test Coverage:**
- Patch application scenarios (valid, invalid, empty, multiple)
- Docker build validation (baseline, with patches)
- amazee.ai model discovery integration

**Running Tests:**
```bash
./scripts/test.sh
```

**Next Steps:**
- Project is ready for use
- All v1 requirements complete
- Future enhancements tracked as v2 requirements

---

## Project Structure Reference

```
.
├── .lagoon/                    # Lagoon integration scripts
│   ├── apply-patches.sh        # Patch application script
│   ├── 60-amazeeai-config.sh   # Model discovery
│   ├── entrypoints.sh          # Main entrypoint
│   └── entrypoints/            # Individual setup scripts
├── patches/                    # Patch files
│   ├── test/                   # Test fixtures
│   └── examples/               # Example patches
├── scripts/                    # Development scripts
│   ├── test.sh                 # Main test suite
│   └── test-patches.sh         # Patch test utilities
├── Dockerfile.dev              # Development container
├── docker-compose.dev.yml      # Development orchestration
├── README.md                   # User-facing documentation
└── DEVELOPMENT.md              # This file
```

---

*This document is for project contributors. For usage instructions, see [README.md](README.md).*
