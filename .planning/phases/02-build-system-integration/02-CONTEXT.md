# Phase 2: Build System Integration - Context

**Gathered:** 2026-03-18
**Status:** Ready for planning

<domain>
## Phase Boundary

Implement patch application and full OpenClaw build from patched source. This phase delivers:
- Patch application script that applies all patches in alphabetical order
- Integration with Dockerfile.dev to apply patches during build
- OpenClaw build from patched source using pnpm
- Error handling for patch failures with clear messages

**Out of scope for this phase:**
- Example patches (Phase 3)
- docker-compose.dev.yml orchestration (Phase 3)
- amazee.ai integration testing (Phase 3)
- Documentation beyond inline comments (Phase 3-4)

</domain>

<decisions>
## Implementation Decisions

### Patch Application Method
- **Standalone script file** at `.lagoon/apply-patches.sh`
- Called from Dockerfile.dev during build process
- Separates concerns: Dockerfile orchestrates, script handles logic
- Easier to test and debug independently

### Patch Failure Handling
- **Fail fast immediately** — stop build on first patch failure
- Developer gets immediate feedback about invalid patches
- Ensures only valid patches make it into builds
- Build output shows which patch failed and why

### Build Timing
- **Build during Docker build** — compile OpenClaw in Dockerfile
- Creates fully baked image with compiled binary
- Instant container startup (no compile wait time)
- Follows Docker best practices for immutable images

### Patch Validation
- **Thorough validation** using `git apply --check` before applying
- Validates patch format and applicability before attempting
- Provides clear error messages about what's wrong
- Prevents confusing partial-application states

### Patch Ordering
- **Alphabetical order** (already established in Phase 1 README)
- Use numbered prefixes for explicit ordering: `01-fix.patch`, `02-feature.patch`
- Deterministic and predictable application order

### File Format Support
- Support both `.patch` and `.diff` extensions
- Process all files matching either extension
- Log which format each file uses for clarity

### Empty Patches Handling
- Continue build if patches directory is empty or contains no valid patches
- Log "No patches to apply" message for visibility
- Not an error condition — optional patch workflow

### Claude's Discretion
- Exact shell script implementation details
- Specific error message formatting
- Build output verbosity level
- Whether to support patch series dependencies
- Build cache optimization strategies

</decisions>

<specifics>
## Specific Ideas

- Patch script should show progress: "Applying 01-fix.patch... ✓" 
- Failed patches should show the git apply error output for debugging
- Consider color coding in output (green ✓, red ✗) if terminal supports it
- Build should fail with clear exit code for CI/CD integration
- Patch application happens after git clone but before pnpm install (order matters)

</specifics>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Existing Infrastructure
- `.planning/phases/01-foundation-and-build-environment/01-CONTEXT.md` — Phase 1 decisions (directory structure, pnpm, build approach)
- `Dockerfile.dev` — Current state of development Dockerfile
- `.planning/codebase/CONVENTIONS.md` — Shell scripting and Dockerfile conventions
- `patches/README.md` — Naming conventions already established

### Existing Patterns (from Phase 1)
- `.lagoon/` directory pattern — Other entrypoint scripts live here
- Numbered entrypoint scripts (05-ssh-key.sh, 60-amazeeai-config.sh) — Similar naming scheme for apply-patches.sh
- Lagoon entrypoint system — Scripts called from entrypoints.sh orchestration

### Requirements
- `.planning/REQUIREMENTS.md` — Phase 2 requirements:
  - BUILD-05: Apply patches using git apply or patch command
  - BUILD-06: Build OpenClaw from patched source
  - BUILD-07: Handle patch failures with clear messages
  - PATCH-01 through PATCH-05: Patch management requirements

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- **`.lagoon/entrypoints.sh`**: Entrypoint orchestration system to extend
- **`fix-permissions` utility**: Already exists for setting correct ownership
- **Phase 1 Dockerfile.dev**: Has git, pnpm, and source cloning in place

### Established Patterns
- **Numbered entrypoint scripts**: 05-ssh-key.sh, 50-shell-config.sh, 60-amazeeai-config.sh
- Use similar pattern: `.lagoon/70-apply-patches.sh` (70 = after config, before app start)
- Scripts are executable and source-able from entrypoints.sh

### Integration Points
- **Entrypoint system**: New script should go in `/lagoon/entrypoints/` (numbered 70 pattern)
- **Dockerfile.dev**: Add RUN command to call patch script after clone, before build
- **Build order**: git clone → apply patches → pnpm install → pnpm build

### Current State
- `/src/openclaw` has cloned source (Phase 1 complete)
- `/patches` directory exists with .gitkeep and README.md
- pnpm is installed and configured
- Build dependencies are ready

</code_context>

<deferred>
## Deferred Ideas

- **Example patches** — Belongs in Phase 3 (Development Workflow Enhancement)
- **Patch testing framework** — Belongs in Phase 4 (Testing and Documentation)
- **Multiple OpenClaw versions** — v2 requirement (ADV-01)
- **Hot reload/watch mode** — Out of scope per PROJECT.md

</deferred>

---

*Phase: 02-build-system-integration*
*Context gathered: 2026-03-18*
