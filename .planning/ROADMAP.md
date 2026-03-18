# Project Roadmap: OpenClaw Development Container

## Overview

### Vision Statement
Enable developers to build and run OpenClaw from source with custom patches applied in an isolated, containerized environment. This provides a secure development workflow for testing modifications without exposing the host system, while maintaining compatibility with existing amazee.ai and Lagoon infrastructure.

### Success Criteria
- Developers can clone OpenClaw, apply patches, build, and run in a single command
- Patch application failures are handled gracefully with clear error messages
- Development builds integrate seamlessly with amazee.ai model discovery
- The workflow is documented and reproducible
- No modifications to existing production infrastructure

### Key Constraints
- **Security**: Maintain container isolation, no host machine access
- **Compatibility**: Must work with existing amazee.ai integration
- **Separation**: Cannot modify production Dockerfile or docker-compose.yml
- **Versioning**: Support building specific OpenClaw versions/tags
- **Resilience**: Handle patch failures without breaking builds

---

## Phase 1: Foundation and Build Environment

**Goal:** Establish the basic development container with OpenClaw source cloning and build capabilities

**Duration Estimate:** 2-3 days

### Phase 1 Deliverables

| ID | Deliverable | Description | Success Criteria | Dependencies |
|----|-------------|-------------|------------------|--------------|
| D1.1 | `Dockerfile.dev` | Separate development Dockerfile | Builds successfully, doesn't affect production | None |
| D1.2 | Build arguments | OPENCLAW_VERSION support | Can specify version at build time | D1.1 |
| D1.3 | Git clone logic | Clone OpenClaw at specified tag | Source code present in container | D1.1 |
| D1.4 | Build dependencies | Install required build tools | npm/pnpm available, can install deps | D1.3 |

### Phase 1 Requirements

| Req ID | Requirement | Priority | Est. Effort | Verification |
|--------|-------------|----------|-------------|--------------|
| BUILD-01 | Create `Dockerfile.dev` separate from production | High | 2h | File exists, doesn't modify prod Dockerfile |
| BUILD-02 | Support configurable OpenClaw version via build arg | High | 1h | Can build with --build-arg OPENCLAW_VERSION=x |
| BUILD-03 | Clone OpenClaw from GitHub at specified tag | High | 2h | Source code cloned to /app/openclaw |
| BUILD-04 | Copy patch files from `patches/` directory into build context | High | 1h | Patches directory copied during build |

### Phase 1 Plans

| Plan | File | Wave | Objective | Requirements |
|------|------|------|-----------|--------------|
| 01 | 3/3 | Complete    | 2026-03-18 | BUILD-01, BUILD-02 |
| 02 | 01-02-PLAN.md | Complete    | 2026-03-18 | BUILD-03, BUILD-04 |
| 03 | 01-03-PLAN.md | 2 | Install build dependencies and configure pnpm | BUILD-04 |

**Plans:** 3 plans in 2 waves

### Phase 1 Milestones

| Milestone | Target Date | Key Deliverables | Exit Criteria |
|-----------|-------------|------------------|---------------|
| M1.1 | Day 1 | D1.1, D1.2 | `docker build -f Dockerfile.dev --build-arg OPENCLAW_VERSION=v0.1.0 .` succeeds |
| M1.2 | Day 2 | D1.3, D1.4 | Container has OpenClaw source cloned and build tools installed |
| M1.3 | Day 3 | Phase 1 complete | Can run `docker run` and see source files in container |

---

## Phase 2: Build System Integration

**Goal:** Implement patch application and full OpenClaw build from patched source

**Duration Estimate:** 3-4 days

### Phase 2 Deliverables

| ID | Deliverable | Description | Success Criteria | Dependencies |
|----|-------------|-------------|------------------|--------------|
| D2.1 | Patch application script | Script to apply all patches in order | Applies patches, logs results, handles failures | D1.4 |
| D2.2 | Patch format support | Support .patch and .diff files | Both formats apply correctly | D2.1 |
| D2.3 | Build integration | Build OpenClaw after patching | npm/pnpm build succeeds | D2.2 |
| D2.4 | Error handling | Clear messages for patch failures | Build fails fast with informative errors | D2.1 |
| D2.5 | Empty patches handling | Continue build if no patches | Build succeeds with empty patches directory | D2.1 |

### Phase 2 Requirements

| Req ID | Requirement | Priority | Est. Effort | Verification |
|--------|-------------|----------|-------------|--------------|
| BUILD-05 | Apply patches using git apply or patch command | High | 3h | Patches applied before build |
| BUILD-06 | Build OpenClaw from patched source | High | 2h | npm run build succeeds |
| BUILD-07 | Handle patch application failures with clear error messages | High | 2h | Failed patches show which file and line |
| PATCH-01 | Support .patch and .diff file formats | High | 1h | Both extensions recognized and applied |
| PATCH-02 | Apply patches in alphabetical order | Medium | 1h | Order is deterministic |
| PATCH-03 | Validate patch files exist before attempting to apply | Medium | 1h | Checks file existence, permissions |
| PATCH-04 | Log patch application status during build | Medium | 1h | Build output shows patch success/failure |
| PATCH-05 | Continue build if patches directory is empty | Medium | 1h | No error when patches/ is empty or missing |

### Phase 2 Plans

| Plan | File | Wave | Objective | Requirements |
|------|------|------|-----------|--------------|
| 01 | 02-01-PLAN.md | 1 | Create patch application script with validation and error handling | BUILD-05, BUILD-07, PATCH-01, PATCH-02, PATCH-03, PATCH-04, PATCH-05 |
| 02 | 02-02-PLAN.md | 2 | Integrate patch script with Dockerfile.dev and add OpenClaw build | BUILD-06, BUILD-07 |

**Plans:** 2 plans in 2 waves

### Phase 2 Milestones

| Milestone | Target Date | Key Deliverables | Exit Criteria |
|-----------|-------------|------------------|---------------|
| M2.1 | Day 4 | D2.1, D2.2 | Can apply test patches to OpenClaw source |
| M2.2 | Day 5 | D2.3 | `docker build` produces working OpenClaw binary |
| M2.3 | Day 6 | D2.4, D2.5 | Build handles errors gracefully, works with/without patches |
| M2.4 | Day 7 | Phase 2 complete | End-to-end: clone → patch → build works |

---

## Phase 3: Development Workflow Enhancement

**Goal:** Create docker-compose configuration, documentation, and integration with existing systems

**Duration Estimate:** 2-3 days

### Phase 3 Deliverables

| ID | Deliverable | Description | Success Criteria | Dependencies |
|----|-------------|-------------|------------------|--------------|
| D3.1 | `docker-compose.dev.yml` | Dev orchestration file | Services start, network connects | D2.4 |
| D3.2 | amazee.ai integration | Model discovery works in dev | Can list and use models | D3.1 |
| D3.3 | Environment compatibility | Supports same env vars as prod | AMAZEEAI_API_KEY, etc. work | D3.1 |
| D3.4 | SSH/Git integration | Lagoon-style SSH key support | Can access private repos if needed | D3.1 |
| D3.5 | Port exposure | Port 3000 exposed for gateway | Gateway accessible on host | D3.1 |
| D3.6 | Workflow documentation | README with development workflow | Clear instructions for developers | All above |
| D3.7 | Patch examples | Example patches for common mods | At least 2 example patches | D3.6 |

### Phase 3 Requirements

| Req ID | Requirement | Priority | Est. Effort | Verification |
|--------|-------------|----------|-------------|--------------|
| BUILD-08 | Create `docker-compose.dev.yml` for development orchestration | High | 2h | `docker-compose -f docker-compose.dev.yml up` works |
| INT-01 | Development container works with amazee.ai model discovery | High | 2h | Can discover and use models |
| INT-02 | Support same environment variables as production | High | 1h | AMAZEEAI_API_KEY, etc. respected |
| INT-03 | Expose port 3000 for gateway access | High | 30m | Gateway accessible at localhost:3000 |
| INT-04 | Support SSH key and Git integration like production | Medium | 2h | Can mount SSH keys, use git |
| WORK-01 | Document development workflow in README | High | 2h | README has clone → patch → build → run section |
| WORK-02 | Document patch naming conventions | Medium | 1h | Naming convention documented with examples |
| WORK-03 | Provide example patch files | Medium | 2h | 2+ example patches in examples/ or patches/examples/ |
| WORK-04 | Document debugging and troubleshooting | Medium | 2h | Troubleshooting section in README |

### Phase 3 Plans

| Plan | File | Wave | Objective | Requirements | Status |
|------|------|------|-----------|--------------|--------|
| 01 | 03-01-PLAN.md | 1 | Create docker-compose.dev.yml with service config, ports, volumes, and environment variables | BUILD-08, INT-02, INT-03, INT-04 | ✅ Complete |
| 02 | 03-02-PLAN.md | 2 | Create example patches and update README with development workflow documentation | WORK-01, WORK-02, WORK-03, WORK-04, INT-01 | ✅ Complete |

**Plans:** 2 plans in 2 waves

### Phase 3 Milestones

| Milestone | Target Date | Key Deliverables | Exit Criteria |
|-----------|-------------|------------------|---------------|
| M3.1 | Day 8 | D3.1 | `docker-compose -f docker-compose.dev.yml build` succeeds |
| M3.2 | Day 9 | D3.2, D3.3, D3.4, D3.5 | amazee.ai integration works, env vars respected, port accessible |
| M3.3 | Day 10 | D3.6, D3.7 | Documentation complete with examples |
| M3.4 | Day 11 | Phase 3 complete | Developer can follow README and get working dev environment |

---

## Phase 4: Testing and Documentation

**Goal:** Validate the complete workflow, add automated testing, and finalize documentation

**Duration Estimate:** 2-3 days

### Phase 4 Deliverables

| ID | Deliverable | Description | Success Criteria | Dependencies |
|----|-------------|-------------|------------------|--------------|
| D4.1 | Build tests | Verify build process works | Automated test passes | All Phase 3 |
| D4.2 | Patch tests | Test patch application scenarios | Tests for valid, invalid, empty patches | D4.1 |
| D4.3 | Integration tests | Test amazee.ai integration | Model discovery works end-to-end | D4.2 |
| D4.4 | Final documentation | Complete project docs | All docs reviewed and updated | All above |
| D4.5 | Cleanup and optimization | Final review and fixes | No TODOs, all tests pass | D4.4 |

### Phase 4 Requirements

| Req ID | Requirement | Priority | Est. Effort | Verification |
|--------|-------------|----------|-------------|--------------|
| TEST-01 | Automated tests for patch application | Medium | 4h | Test script validates patch scenarios |
| TEST-02 | Build validation tests | Medium | 3h | CI can verify Dockerfile builds |
| TEST-03 | Integration tests with amazee.ai | Low | 4h | End-to-end test with mock API |

### Phase 4 Plans

| Plan | File | Wave | Objective | Requirements | Status |
|------|------|------|-----------|--------------|--------|
| 01 | 04-01-PLAN.md | 1 | Create test suite for patch application and Docker build validation | TEST-01, TEST-02 | Ready |
| 02 | 04-02-PLAN.md | 1 | Add amazee.ai integration testing to test suite | TEST-03 | Ready |
| 03 | 04-03-PLAN.md | 2 | Create DEVELOPMENT.md with testing guide and architecture documentation | TEST-01, TEST-02, TEST-03 | Ready |
| 04 | 04-04-PLAN.md | 2 | Final review, requirements update, and artifact verification | TEST-01, TEST-02, TEST-03 | Ready |

**Plans:** 4 plans in 2 waves

### Phase 4 Milestones

| Milestone | Target Date | Key Deliverables | Exit Criteria |
|-----------|-------------|------------------|---------------|
| M4.1 | Day 12 | D4.1, D4.2 | Test suite validates builds and patches |
| M4.2 | Day 13 | D4.3 | Integration tests pass |
| M4.3 | Day 14 | D4.4, D4.5 | All documentation complete, tests passing |
| M4.4 | Day 15 | Phase 4 complete | Project ready for use, all acceptance criteria met |

---

## Cross-Cutting Concerns

### Testing Strategy
- **Unit tests**: Patch application script logic
- **Integration tests**: Full build pipeline from clone to running container
- **End-to-end tests**: amazee.ai model discovery workflow
- **Manual validation**: Developer workflow walkthrough

### Documentation Needs
| Document | Purpose | Location |
|----------|---------|----------|
| README.md | Developer getting started guide | Repository root |
| PATCHES.md | Patch creation and naming conventions | docs/ or repository root |
| EXAMPLES.md | Example patches with explanations | examples/ |
| TROUBLESHOOTING.md | Common issues and solutions | docs/ |

### Integration Points
| System | Integration | Verification |
|--------|-------------|--------------|
| amazee.ai | Model discovery via environment variables | Can list available models |
| Lagoon | SSH key mounting, container orchestration | Works with .lagoon.yml |
| Docker Compose | Service orchestration | `docker-compose up` works |

### Risk Mitigation
| Risk | Impact | Mitigation |
|------|--------|------------|
| OpenClaw build complexity | High | Start with working build process, test early |
| Patch format inconsistencies | Medium | Support both .patch and .diff, validate early |
| amazee.ai API changes | Medium | Use existing integration patterns from production |
| Build time concerns | Low | Accept full rebuild workflow by design |

---

## Dependencies and External Factors

### External Dependencies
| Dependency | Purpose | Version/Constraint |
|------------|---------|-------------------|
| OpenClaw repository | Source code to build | Any tagged version |
| Node.js/npm | Build tooling | Match OpenClaw requirements |
| Git | Source cloning | Any recent version |
| Docker | Container runtime | 20.10+ |
| Docker Compose | Orchestration | 2.0+ |

### Integration Points with Existing Systems
| System | Integration Point | Notes |
|--------|-------------------|-------|
| amazee.ai | Environment variables (AMAZEEAI_*) | Reuse existing 60-amazeeai-config.sh patterns |
| Lagoon | .lagoon.yml, SSH keys | Compatible with existing setup |
| Production OpenClaw container | Separate build, same runtime | Don't modify prod Dockerfile |

### Assumptions
- OpenClaw follows standard npm/pnpm build process
- Patches are valid and apply cleanly to specified version
- Docker and Docker Compose are available on developer machines
- amazee.ai API remains compatible with existing integration

---

## Resource Requirements

### Skills Needed
- Docker and Docker Compose expertise
- Shell scripting (POSIX sh)
- Git workflows and patch management
- Basic Node.js/npm knowledge
- Understanding of Lagoon platform (helpful)

### Tools and Infrastructure
- Docker 20.10+ with BuildKit
- Docker Compose 2.0+
- Git 2.30+
- Node.js 22+ (for testing)
- Access to OpenClaw GitHub repository

### External Services
- amazee.ai API (for integration testing)
- GitHub (for OpenClaw source)
- Docker Hub or registry (for base images)

---

## Timeline Summary

| Phase | Duration | Key Deliverables | Cumulative Progress |
|-------|----------|------------------|---------------------|
| Phase 1 | 2-3 days | Dockerfile.dev, cloning, build env | 25% |
| Phase 2 | 3-4 days | Patch system, build integration | 50% |
| Phase 3 | 2-3 days | docker-compose.dev.yml, docs | 75% |
| Phase 4 | 2-3 days | Testing, final docs | 100% |
| **Total** | **9-13 days** | | |

---

## Success Metrics

### Quantitative Metrics
| Metric | Target | Measurement |
|--------|--------|-------------|
| Build success rate | 100% | Automated tests pass |
| Patch application success | >95% | Valid patches apply cleanly |
| Build time | <10 min | From clean to running container |
| Documentation coverage | 100% | All features documented |

### Qualitative Metrics
- Developer can go from zero to running custom OpenClaw in <30 minutes
- Patch failures are immediately obvious and actionable
- amazee.ai integration works identically to production
- No impact on existing production infrastructure

### Definition of Done
- [ ] All 22 v1 requirements implemented and verified
- [ ] Documentation complete and reviewed
- [ ] Tests passing (unit, integration, e2e)
- [ ] Example patches provided and tested
- [ ] README walkthrough validated by fresh developer
- [ ] No TODOs or known issues in code
- [ ] Committed to repository with clean history

---

*Roadmap created: 2026-03-17*
*Version: 1.0*
*Requirements source: REQUIREMENTS.md (22 v1 requirements)*
