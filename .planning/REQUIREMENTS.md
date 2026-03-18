# Requirements: OpenClaw Development Container

**Defined:** 2026-03-17
**Core Value:** Developers can build OpenClaw from source with custom patches applied, run it in an isolated container, and iterate quickly by rebuilding when patches change

## v1 Requirements

### Build System

- [x] **BUILD-01**: Create `Dockerfile.dev` (or `Builder.dockerfile`) separate from production Dockerfile
- [x] **BUILD-02**: Support configurable OpenClaw version via Docker build argument (`OPENCLAW_VERSION`)
- [x] **BUILD-03**: Clone OpenClaw from GitHub at specified tag/version during Docker build
- [x] **BUILD-04**: Copy patch files from `patches/` directory into build context
- [x] **BUILD-05**: Apply patches using `git apply` or `patch` command before building
- [x] **BUILD-06**: Build OpenClaw from patched source using npm/pnpm
- [x] **BUILD-07**: Handle patch application failures with clear error messages
- [x] **BUILD-08**: Create `docker-compose.dev.yml` for development orchestration

### Patch Management

- [x] **PATCH-01**: Support `.patch` and `.diff` file formats
- [x] **PATCH-02**: Apply patches in alphabetical order for consistency
- [x] **PATCH-03**: Validate patch files exist before attempting to apply
- [x] **PATCH-04**: Log patch application status (success/failure) during build
- [x] **PATCH-05**: Continue build if patches directory is empty (no patches to apply)

### Development Workflow

- [x] **WORK-01**: Document development workflow in README (clone → patch → build → run)
- [x] **WORK-02**: Document patch naming conventions and examples
- [x] **WORK-03**: Provide example patch files for common modifications
- [x] **WORK-04**: Document debugging and troubleshooting steps

### Integration

- [x] **INT-01**: Development container must work with existing amazee.ai model discovery
- [x] **INT-02**: Development container must support same environment variables as production
- [x] **INT-03**: Development container must expose port 3000 for gateway access
- [x] **INT-04**: Support SSH key and Git integration like production container

## v2 Requirements

### Advanced Features

- **ADV-01**: Support multiple OpenClaw versions side-by-side
- **ADV-02**: Cache layer optimization for faster rebuilds
- **ADV-03**: Hot-reload for development (watch mode)
- **ADV-04**: Integrated debugging support (source maps, debugger)

### Testing

- **TEST-01**: Automated tests for patch application
- **TEST-02**: CI/CD pipeline for development container builds
- **TEST-03**: Integration tests with amazee.ai

## Out of Scope

| Feature | Reason |
|---------|--------|
| Live reloading/hot patching | Full rebuild workflow chosen for simplicity and clean state |
| Mounting local source code | Using git clone + patches approach for reproducibility |
| IDE integration outside container | Focus is on containerized build workflow |
| Production deployment of dev builds | Dev builds are explicitly for testing only |
| Multi-architecture builds | x86_64/amd64 only for initial implementation |
| Windows native support | Linux/macOS focus, Windows via WSL2 |

## Traceability

| Requirement | Phase | Status |
|-------------|-------|--------|
| BUILD-01 | Phase 1 | Complete |
| BUILD-02 | Phase 1 | Complete |
| BUILD-03 | Phase 1 | Complete |
| BUILD-04 | Phase 1 | Complete |
| BUILD-05 | Phase 2 | Complete |
| BUILD-06 | Phase 2 | Complete |
| BUILD-07 | Phase 2 | Complete |
| BUILD-08 | Phase 3 | Complete |
| PATCH-01 | Phase 2 | Complete |
| PATCH-02 | Phase 2 | Complete |
| PATCH-03 | Phase 2 | Complete |
| PATCH-04 | Phase 2 | Complete |
| PATCH-05 | Phase 2 | Complete |
| WORK-01 | Phase 3 | Complete |
| WORK-02 | Phase 3 | Complete |
| WORK-03 | Phase 3 | Complete |
| WORK-04 | Phase 3 | Complete |
| INT-01 | Phase 3 | Complete |
| INT-02 | Phase 3 | Complete |
| INT-03 | Phase 3 | Complete |
| INT-04 | Phase 3 | Complete |
| TEST-01 | Phase 4 | Complete |
| TEST-02 | Phase 4 | Complete |
| TEST-03 | Phase 4 | Complete |

**Coverage:**
- v1 requirements: 22 total
- Mapped to phases: 22
- Unmapped: 0 ✓

---
*Requirements defined: 2026-03-17*
*Last updated: 2026-03-18 after Phase 4 completion*
