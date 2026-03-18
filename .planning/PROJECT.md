# OpenClaw Development Container

## What This Is

A development environment for building and running OpenClaw from source code in a containerized environment. This enables testing patches and modifications to OpenClaw without installing it directly on the host machine, maintaining security isolation while allowing full source-level development.

## Core Value

Developers can build OpenClaw from source with custom patches applied, run it in an isolated container, and iterate quickly by rebuilding when patches change — all without giving OpenClaw direct access to the host system.

## Requirements

### Validated

- ✓ Containerized OpenClaw deployment (from existing codebase) — existing
- ✓ amazee.ai model discovery integration — existing
- ✓ Lagoon platform deployment support — existing
- ✓ Multi-stage Docker builds — existing
- ✓ **BUILD-01**: Create separate Dockerfile for development builds — v0.1
- ✓ **BUILD-02**: Clone OpenClaw from git at specific version/tag during build — v0.1
- ✓ **BUILD-03**: Support applying patches from `patches/` directory before building — v0.1
- ✓ **BUILD-04**: Build OpenClaw from patched source code — v0.1
- ✓ **BUILD-05**: Configure development Docker Compose service — v0.1
- ✓ **BUILD-06**: Document development workflow — v0.1
- ✓ **BUILD-07**: Ensure patches directory structure and naming conventions — v0.1
- ✓ **BUILD-08**: Handle patch application failures gracefully — v0.1
- ✓ **PATCH-01** through **PATCH-05**: Patch management system — v0.1
- ✓ **WORK-01** through **WORK-04**: Development workflow documentation — v0.1
- ✓ **INT-01** through **INT-04**: amazee.ai integration — v0.1
- ✓ **TEST-01** through **TEST-03**: Automated testing — v0.1

### Active

- [ ] Next milestone planning — gather requirements

### Out of Scope

- Live reloading/hot patching (requires full rebuild workflow by design)
- Mounting local source code (using git clone + patches approach instead)
- IDE integration outside container (focus is on containerized build workflow)
- Production deployment of development builds (dev builds are for testing only)

## Current State (v0.1 MVP)

**Shipped:** 2026-03-18

The OpenClaw Development Container v0.1 is complete and fully functional:

- **Dockerfile.dev**: Multi-stage build with OpenClaw source cloning and patch application
- **docker-compose.dev.yml**: Full development orchestration with amazee.ai integration
- **Patch system**: Apply `.patch` and `.diff` files from `patches/` directory in alphabetical order
- **Test suite**: Automated testing for build validation and patch application
- **Documentation**: User guide (README.md) and developer guide (DEVELOPMENT.md)

**Repository Stats:**
- Total lines: ~45,000 (including documentation)
- Commits: 113
- Phases completed: 4
- Plans executed: 11
- v1 requirements: 21/21 complete

## Context

This project extends the existing OpenClaw for Lagoon infrastructure to support development workflows. The patches workflow allows for:
- Testing bug fixes before submitting PRs
- Experimenting with modifications
- Maintaining a set of custom patches for specific needs
- Reproducible builds with known patch sets

## Constraints

- **Security**: Must maintain container isolation (no host machine access)
- **Compatibility**: Development builds must work with existing amazee.ai integration
- **Separation**: Cannot modify existing production Dockerfile or docker-compose.yml
- **Versioning**: Must support building specific OpenClaw versions/tags
- **Patching**: Must handle patch application failures without breaking build

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Separate Dockerfile for dev builds | Keep production Dockerfile clean and stable | ✓ Dockerfile.dev created and working |
| Git clone + patches vs volume mount | Cleaner separation, reproducible builds, works with Lagoon | ✓ Proven reliable workflow |
| Full rebuild on patch changes | Simpler workflow, ensures clean state | ✓ Acceptable for development use |
| Patch files in `patches/` directory | Standard convention, easy to manage | ✓ Convention established |
| Test suite with Docker builds | Validates real scenarios | ✓ scripts/test.sh created |

## Next Milestone Goals

- Consider v2 requirements (ADV-01 through ADV-04)
- User feedback integration
- Performance optimization opportunities

---
*Last updated: 2026-03-18 after v0.1 milestone completion*
