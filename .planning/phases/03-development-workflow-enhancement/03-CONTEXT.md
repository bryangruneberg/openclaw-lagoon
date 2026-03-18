# Phase 3: Development Workflow Enhancement - Context

**Gathered:** 2026-03-18
**Status:** Ready for planning

<domain>
## Phase Boundary

Create docker-compose configuration, documentation, and integration with existing systems. This phase delivers:
- `docker-compose.dev.yml` for development orchestration
- Documentation in README for development workflow
- Example patches in `patches/examples/`
- amazee.ai integration verified working in dev environment
- Port 3000 exposed and accessible

**Out of scope for this phase:**
- Automated testing (Phase 4)
- CI/CD pipeline (Phase 4)
- Advanced debugging tools (Phase 4)
- Multiple OpenClaw versions support (v2 requirement)

</domain>

<decisions>
## Implementation Decisions

### Docker Compose Structure
- **Service name:** `openclaw-gateway` (same as production for consistency)
- **Volume mounts:** Mount `patches/` directory as volume for easier patch editing
  - Allows editing patches without rebuilding image (still requires rebuild to apply)
  - Faster iteration when developing patches
- **Build trigger:** `docker-compose up` builds automatically on first run
  - Simpler user experience, no separate build step needed
  - Subsequent runs use cached image unless --build flag provided

### Documentation Scope
- **Example patches location:** `patches/examples/`
  - Keep examples with patches but separate from active patches
  - Logical grouping, easy to find
- **Troubleshooting level:** Basic common issues only
  - Patch application failures
  - Build errors
  - Port conflicts
  - Not comprehensive debug guide (Phase 4 will add detailed troubleshooting)

### Environment Variable Handling
- **Pattern:** Use `.env` file (consistent with production docker-compose.yml)
- **Build argument:** Support `OPENCLAW_VERSION` in docker-compose.dev.yml
- **Required vars:** AMAZEEAI_BASE_URL, AMAZEEAI_API_KEY, AMAZEEAI_DEFAULT_MODEL
- **Optional vars:** Any other OpenClaw environment variables

### SSH/Git Integration
- **Primary approach:** Focus on public repos (HTTPS clone)
  - OpenClaw is public, no SSH needed for standard use
  - Simpler documentation, less security concerns
- **Advanced users:** Can mount SSH keys if needed for private forks
  - Document as optional advanced workflow
  - Use standard Lagoon pattern: `~/.ssh:/home/.ssh`

### amazee.ai Integration
- **Auto-discovery:** Must work identically to production
- **Script:** Reuse `.lagoon/60-amazeeai-config.sh` entrypoint
- **Timing:** Runs on container startup (entrypoint system)
- **Requirements:** Same environment variables as production

### Port and Network
- **Port exposure:** 3000 (same as production)
- **Host port mapping:** 3000:3000 (standard localhost:3000 access)
- **Network:** Default docker-compose network (no custom network needed)

### Claude's Discretion
- Exact compose file structure and ordering
- Specific volume mount paths and permissions
- README section organization and formatting
- Example patch content and complexity
- Exact wording in documentation

</decisions>

<specifics>
## Specific Ideas

- README should have clear "Quick Start" section for impatient developers
- Example patches should be simple but useful (e.g., config change, logging enhancement)
- Document the "edit patch → rebuild → test" iteration loop explicitly
- Include a simple "hello world" patch as first example
- Show how to verify patches were applied (check build output)

</specifics>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Existing Infrastructure
- `.planning/phases/01-foundation-and-build-environment/01-CONTEXT.md` — Phase 1 decisions (Dockerfile structure, ports, env vars)
- `.planning/phases/02-build-system-integration/02-CONTEXT.md` — Phase 2 decisions (patch application, build process)
- `docker-compose.yml` — Production compose file to use as template
- `Dockerfile.dev` — Current development Dockerfile (completed in Phases 1-2)
- `patches/README.md` — Existing patch naming conventions
- `.lagoon/60-amazeeai-config.sh` — amazee.ai integration script

### Requirements
- `.planning/REQUIREMENTS.md` — Phase 3 requirements:
  - BUILD-08: Create docker-compose.dev.yml
  - INT-01: amazee.ai model discovery integration
  - INT-02: Support same environment variables as production
  - INT-03: Expose port 3000
  - INT-04: SSH key and Git integration
  - WORK-01 through WORK-04: Documentation requirements

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- **`docker-compose.yml`**: Template for docker-compose.dev.yml structure
- **`.lagoon/60-amazeeai-config.sh`**: amazee.ai integration already works, just needs verification in dev
- **`Dockerfile.dev`**: Build process complete, ready for compose integration
- **`patches/README.md`**: Naming conventions already documented
- **`README.md`**: Has production install docs — add dev workflow section

### Established Patterns
- **Service naming:** Production uses `openclaw-gateway`
- **Volume mounts:** Production uses `./.local:/home/.openclaw` for persistence
- **Environment files:** Production uses `.env` file
- **Port mapping:** Production exposes 3000:3000
- **Entrypoint system:** Scripts in `.lagoon/entrypoints/` orchestrated by `entrypoints.sh`

### Integration Points
- **Docker Compose → Dockerfile.dev**: Compose must reference correct dockerfile
- **Compose → patches/**: Volume mount for patch directory
- **Compose → .env**: Environment file loading
- **README → docker-compose.dev.yml**: Document compose workflow
- **README → patches/examples/**: Reference example patches

### Differences from Production
- Dev uses `Dockerfile.dev` (builds from source), prod uses `Dockerfile` (installs from npm)
- Dev mounts `patches/` volume, prod doesn't have patches
- Dev builds during compose up, prod uses pre-built image

</code_context>

<deferred>
## Deferred Ideas

- **Advanced troubleshooting guide** — Belongs in Phase 4 (Testing and Documentation)
- **Automated tests for patches** — Belongs in Phase 4
- **CI/CD pipeline** — Belongs in Phase 4 or future milestone
- **Multiple OpenClaw versions** — v2 requirement (ADV-01)
- **Hot-reload/watch mode** — Out of scope per PROJECT.md
- **Production deployment of dev builds** — Explicitly out of scope

</deferred>

---

*Phase: 03-development-workflow-enhancement*
*Context gathered: 2026-03-18*
