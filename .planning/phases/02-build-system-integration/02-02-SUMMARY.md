# Plan 02-02: Integrate Patch Script with Dockerfile.dev

**Status:** Complete  
**Date:** 2026-03-18  
**Commit:** feat(02-02): integrate patch script into Dockerfile.dev

---

## What Was Built

Updated `Dockerfile.dev` to integrate the patch application script and add OpenClaw build step, creating a fully baked image with compiled binary.

### Key Changes

| Task | Line(s) | Change |
|------|---------|--------|
| Copy patch script | 89-90 | `COPY .lagoon/apply-patches.sh /lagoon/apply-patches.sh` + chmod |
| Apply patches | 126 | `RUN /lagoon/apply-patches.sh` after clone, before USER switch |
| Build OpenClaw | 168 | `RUN pnpm build` after pnpm install |

### Build Pipeline Order

```
1. Install system packages
2. Create user and directories
3. Install pnpm
4. Copy Lagoon scripts (including apply-patches.sh) ← NEW
5. Copy patches/
6. Clone OpenClaw source
7. Apply patches (NEW - after clone, before install)
8. Install dependencies (pnpm install)
9. Build OpenClaw (NEW - pnpm build)
10. Set permissions
```

### Implementation Details

**Patch Application:**
- Runs as root (before `USER openclaw` switch)
- Executed after git clone and permission setting
- Runs before `pnpm install` (patches may modify package.json)
- Fails build immediately if patches fail (fail-fast behavior)

**OpenClaw Build:**
- Runs as `openclaw` user (after USER switch)
- Executed after `pnpm install` (dependencies required)
- Uses patched source from `/src/openclaw`
- Creates compiled binary in the image

## Verification

### Automated Checks
- ✓ Dockerfile copies apply-patches.sh to /lagoon/apply-patches.sh
- ✓ Script is made executable in the container
- ✓ Patch application runs after clone but before USER switch
- ✓ Patch application runs before pnpm install
- ✓ Build runs after pnpm install
- ✓ Build runs as openclaw user

### Build Order Validation

```bash
$ grep -n "apply-patches\|pnpm install\|pnpm build\|USER openclaw" Dockerfile.dev
89:COPY .lagoon/apply-patches.sh /lagoon/apply-patches.sh
90:RUN chmod +x /lagoon/apply-patches.sh
126:RUN /lagoon/apply-patches.sh      # After clone ✓
152:USER openclaw                    # User switch
160:RUN pnpm install                 # After user ✓
168:RUN pnpm build                   # After install ✓
```

### Requirements Coverage

| Requirement | Status | Implementation |
|-------------|--------|----------------|
| BUILD-06 | ✓ | `RUN pnpm build` added |
| BUILD-07 | ✓ | Fails fast if patches fail (apply-patches.sh exits on error) |

## Next Steps

Phase 2 is now complete. The development container will:
1. Clone OpenClaw source at the specified version
2. Apply any patches from the `patches/` directory
3. Install dependencies with pnpm
4. Build OpenClaw from the patched source
5. Produce a fully baked image ready to run

To test: `docker build -f Dockerfile.dev -t openclaw-dev .`
