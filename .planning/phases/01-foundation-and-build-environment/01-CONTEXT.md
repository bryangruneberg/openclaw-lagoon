# Phase 1: Foundation and Build Environment - Context

**Gathered:** 2026-03-17
**Status:** Ready for planning

<domain>
## Phase Boundary

Establish the basic development container with OpenClaw source cloning and build capabilities. This phase delivers a working Dockerfile.dev that can clone OpenClaw from GitHub at a specific version, apply patches, and build from source.

**Out of scope for this phase:**
- docker-compose.dev.yml (Phase 3)
- amazee.ai integration testing (Phase 3)
- Documentation beyond basic comments (Phase 3-4)
- Patch application logic (Phase 2)

</domain>

<decisions>
## Implementation Decisions

### Dockerfile Structure
- **Filename:** `Dockerfile.dev` (not Builder.dockerfile)
- **Build approach:** Single-stage build (simpler for development workflow)
- **Base image:** `node:22-bookworm` (full image with build tools, matches production builder stage)
- **Build context:** Minimal - only copy `patches/` directory and necessary scripts (faster builds)

### Source Directory Layout
- **Source location:** `/src/openclaw` (cloned from GitHub)
- **Patches location:** `/patches` (copied from build context)
- **Workspace:** Match production at `/home/.openclaw` (maintains compatibility with existing infrastructure)

### Build Tool Preferences
- **Package manager:** pnpm (OpenClaw's preferred, faster than npm)
- **Install method:** Local node_modules build (not global install)
- **Build commands:**
  1. `pnpm install` - Install dependencies
  2. `pnpm ui:build` - Build UI (auto-installs UI deps on first run)
  3. `pnpm build` - Build the project
- **Source:** OpenClaw repository cloned from `https://github.com/openclaw/openclaw.git`

### Development vs Production Parity
- **Parity level:** Match production closely (ensures amazee.ai integration works)
- **User:** Same as production (UID 10000, `openclaw` user)
- **Entrypoint system:** Use Lagoon entrypoints (`/lagoon/entrypoints.sh` with numbered scripts)
  - This enables automatic SSH key setup (05-ssh-key.sh pattern)
  - Enables amazee.ai config generation (60-amazeeai-config.sh pattern)
- **Port:** 3000 (same as production OpenClaw gateway)
- **Environment:** Support same environment variables as production (AMAZEEAI_*, etc.)

### Version Control
- **Build argument:** `OPENCLAW_VERSION` (git tag or branch)
- **Default version:** Should match current production (2026.3.8 as of now)
- **Clone depth:** Use shallow clone (`--depth 1`) for faster builds, or full clone if patches need history

### Claude's Discretion
- Exact layer ordering in Dockerfile (follow Docker best practices)
- Specific apt packages to install (beyond git, pnpm requirements)
- Build cache optimization strategies
- Error handling specifics for git clone failures
- Whether to include health checks in the Dockerfile

</decisions>

<specifics>
## Specific Ideas

- Build should fail fast if git clone fails (clear error message)
- Build should fail fast if pnpm install fails
- Build should continue successfully even if patches directory is empty (no patches to apply yet - that's Phase 2)
- Keep build output verbose enough to debug issues but not overwhelming
- Consider using BuildKit mount for SSH keys if private repos needed (but OpenClaw is public)

</specifics>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Build Process
- OpenClaw npm package page — Documents build from source process: `pnpm install`, `pnpm ui:build`, `pnpm build`
- Repository: `https://github.com/openclaw/openclaw.git`

### Existing Infrastructure
- `.planning/codebase/CONVENTIONS.md` — Shell scripting and Dockerfile conventions
- `.planning/codebase/STACK.md` — Technology stack and base images
- `Dockerfile` (production) — Reference for:
  - Multi-stage pattern (though dev uses single-stage)
  - Base image choices
  - User/group creation (UID 10000)
  - Entrypoint system setup
  - Environment variables
  - Lagoon integration patterns

### Configuration Patterns
- `.lagoon/60-amazeeai-config.sh` — Example of entrypoint script pattern
- `.lagoon/entrypoints.sh` — Entrypoint orchestration
- `.lagoon/fix-permissions` — Permission fixing utility

### Requirements
- `.planning/REQUIREMENTS.md` — Phase 1 requirements (BUILD-01 through BUILD-04)

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- **Production Dockerfile:** Can copy user creation, entrypoint setup, and environment variable patterns
- **`.lagoon/entrypoints.sh`:** Entrypoint orchestration system to reuse
- **`fix-permissions` utility:** Already exists for setting correct ownership

### Established Patterns
- **Numbered entrypoint scripts:** 05-ssh-key.sh, 50-shell-config.sh, 60-amazeeai-config.sh
- **Non-root user:** UID 10000, GID 0 (openclaw user, root group membership)
- **Multi-stage builds:** Production uses builder + runtime stages (dev uses single-stage for simplicity)
- **Docker conventions:** Group commands in RUN statements, clean up apt lists, use specific tags not `latest`

### Integration Points
- **Entrypoint system:** New dev entrypoint scripts should go in `/lagoon/entrypoints/` (numbered pattern)
- **Environment variables:** Must support AMAZEEAI_BASE_URL, AMAZEEAI_API_KEY, AMAZEEAI_DEFAULT_MODEL
- **Volume mounts:** Production uses `./.local:/home/.openclaw` for persistence
- **Port exposure:** Must expose 3000 for gateway access

### Differences from Production
- Production installs from npm (`npm install -g openclaw`), dev builds from source
- Production uses `--ignore-scripts` to skip native builds, dev needs full build
- Dev needs git and build tools in final image, production removes them

</code_context>

<deferred>
## Deferred Ideas

- **docker-compose.dev.yml** — Belongs in Phase 3 (Development Workflow Enhancement)
- **Patch application script** — Belongs in Phase 2 (Build System Integration)
- **Example patches** — Belongs in Phase 3
- ** amazee.ai integration testing** — Belongs in Phase 3
- **Documentation** — Belongs in Phase 3-4

</deferred>

---

*Phase: 01-foundation-and-build-environment*
*Context gathered: 2026-03-17*
