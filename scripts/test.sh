#!/bin/bash
# OpenClaw Development Container - Test Suite
# Validates build, patch application, and amazee.ai integration

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
PASSED=0
FAILED=0
START_TIME=$(date +%s)

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_header() {
    echo ""
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

log_info() {
    echo -e "${YELLOW}[INFO]${NC} $1"
}

log_pass() {
    echo -e "${GREEN}[PASS]${NC} $1"
    ((PASSED++)) || true
}

log_fail() {
    echo -e "${RED}[FAIL]${NC} $1"
    ((FAILED++)) || true
}

# Test 1: Build with no patches
test_build_no_patches() {
    local test_start=$(date +%s)
    log_info "Testing Docker build with no patches..."

    if docker build --no-cache -f "$PROJECT_ROOT/Dockerfile.dev" \
        --build-arg OPENCLAW_VERSION=main \
        -t openclaw-test:no-patches \
        "$PROJECT_ROOT" > /tmp/build_no_patches.log 2>&1; then
        local duration=$(($(date +%s) - test_start))
        log_pass "Build with no patches (${duration}s)"
    else
        log_fail "Build with no patches failed"
        tail -50 /tmp/build_no_patches.log
        return 1
    fi
}

# Test 2: Build with valid patches
test_build_valid_patches() {
    local test_start=$(date +%s)
    log_info "Testing Docker build with valid patches..."

    # Copy valid test patch to active patches temporarily
    mkdir -p "$PROJECT_ROOT/patches"
    cp "$PROJECT_ROOT/patches/test/valid.patch" "$PROJECT_ROOT/patches/"

    if docker build --no-cache -f "$PROJECT_ROOT/Dockerfile.dev" \
        --build-arg OPENCLAW_VERSION=main \
        -t openclaw-test:valid-patches \
        "$PROJECT_ROOT" > /tmp/build_valid_patches.log 2>&1; then
        local duration=$(($(date +%s) - test_start))
        log_pass "Build with valid patches (${duration}s)"

        # Verify patch was applied (check build log)
        if grep -q "✓ valid.patch applied successfully" /tmp/build_valid_patches.log; then
            log_pass "Valid patch was applied during build"
        else
            log_fail "Valid patch application not detected in build log"
        fi
    else
        log_fail "Build with valid patches failed"
        tail -50 /tmp/build_valid_patches.log
    fi

    # Clean up test patch
    rm -f "$PROJECT_ROOT/patches/valid.patch"
}

# Test 3: Build with invalid patches (should fail)
test_build_invalid_patches() {
    local test_start=$(date +%s)
    log_info "Testing Docker build with invalid patches (expect failure)..."

    # Copy invalid test patch to active patches temporarily
    mkdir -p "$PROJECT_ROOT/patches"
    cp "$PROJECT_ROOT/patches/test/invalid.patch" "$PROJECT_ROOT/patches/"

    if docker build --no-cache -f "$PROJECT_ROOT/Dockerfile.dev" \
        --build-arg OPENCLAW_VERSION=main \
        -t openclaw-test:invalid-patches \
        "$PROJECT_ROOT" > /tmp/build_invalid_patches.log 2>&1; then
        log_fail "Build with invalid patches should have failed but succeeded"
    else
        local duration=$(($(date +%s) - test_start))
        log_pass "Build correctly failed with invalid patches (${duration}s)"

        # Verify error message is clear
        if grep -q "Patch validation failed\|ERROR" /tmp/build_invalid_patches.log; then
            log_pass "Clear error message for invalid patch"
        fi
    fi

    # Clean up test patch
    rm -f "$PROJECT_ROOT/patches/invalid.patch"
}

# Test 4: amazee.ai integration
test_amazeeai_integration() {
    log_header "amazee.ai Integration Test"

    # Check if credentials are configured
    if [ -z "$AMAZEEAI_API_KEY" ]; then
        # Try to load from .env file
        if [ -f "$PROJECT_ROOT/.env" ]; then
            export $(grep -E '^(AMAZEEAI)' "$PROJECT_ROOT/.env" | xargs) 2>/dev/null || true
        fi
    fi

    if [ -z "$AMAZEEAI_API_KEY" ] || [ -z "$AMAZEEAI_BASE_URL" ]; then
        log_info "AMAZEEAI_API_KEY or AMAZEEAI_BASE_URL not set"
        log_info "Skipping amazee.ai integration test"
        log_info "To run this test, configure .env with your API credentials"
        return 0
    fi

    local test_start=$(date +%s)
    log_info "Testing amazee.ai model discovery..."
    log_info "Base URL: $AMAZEEAI_BASE_URL"

    # Start a temporary container with amazee.ai config
    local container_name="openclaw-test-amazeeai-$$"

    # Build with valid base (no patches needed for integration test)
    if ! docker build --no-cache -f "$PROJECT_ROOT/Dockerfile.dev" \
        --build-arg OPENCLAW_VERSION=main \
        -t openclaw-test:amazeeai \
        "$PROJECT_ROOT" > /tmp/build_amazeeai.log 2>&1; then
        log_fail "Build failed for amazee.ai test"
        tail -30 /tmp/build_amazeeai.log
        return 1
    fi

    # Run container with amazee.ai environment variables
    log_info "Starting container for model discovery..."
    if ! docker run -d \
        --name "$container_name" \
        -e AMAZEEAI_BASE_URL="$AMAZEEAI_BASE_URL" \
        -e AMAZEEAI_API_KEY="$AMAZEEAI_API_KEY" \
        -e AMAZEEAI_DEFAULT_MODEL="${AMAZEEAI_DEFAULT_MODEL:-claude-4-5-sonnet}" \
        -e NODE_ENV=development \
        openclaw-test:amazeeai > /tmp/run_amazeeai.log 2>&1; then
        log_fail "Failed to start container for amazee.ai test"
        cat /tmp/run_amazeeai.log
        return 1
    fi

    # Wait a bit for entrypoint scripts to run
    log_info "Waiting for container initialization..."
    sleep 5

    # Check logs for model discovery
    local logs
    logs=$(docker logs "$container_name" 2>&1)

    if echo "$logs" | grep -q "Discovering models from:"; then
        log_pass "Model discovery initiated"

        # Check if models were discovered
        if echo "$logs" | grep -q "Discovered [0-9]\+ model"; then
            local model_count
            model_count=$(echo "$logs" | grep -oP "Discovered \K[0-9]+(?= model)" | head -1)
            log_pass "Discovered $model_count models from amazee.ai"

            # Check if default model was set
            if echo "$logs" | grep -q "Set default model to:"; then
                log_pass "Default model configured successfully"
            else
                log_info "Default model not set (may not be in available models)"
            fi

            local duration=$(($(date +%s) - test_start))
            log_pass "amazee.ai integration test passed (${duration}s)"
        else
            log_fail "No models discovered - check API credentials"
            echo "$logs" | grep -E "(amazeeai-config|error|Error)" | tail -20
        fi
    else
        log_fail "Model discovery not initiated - check entrypoint scripts"
        echo "$logs" | tail -30
    fi

    # Cleanup
    docker stop "$container_name" > /dev/null 2>&1 || true
    docker rm "$container_name" > /dev/null 2>&1 || true
}

# Cleanup function
cleanup() {
    log_info "Cleaning up test containers and images..."
    docker stop openclaw-test-amazeeai-$$ 2>/dev/null || true
    docker rm openclaw-test-amazeeai-$$ 2>/dev/null || true
    docker rmi -f openclaw-test:no-patches openclaw-test:valid-patches \
        openclaw-test:invalid-patches openclaw-test:amazeeai 2>/dev/null || true
    rm -f "$PROJECT_ROOT/patches/valid.patch" "$PROJECT_ROOT/patches/invalid.patch"
}

# Main
trap cleanup EXIT

log_header "OpenClaw Development Container Tests"
log_info "Project root: $PROJECT_ROOT"
log_info "Started at: $(date)"

test_build_no_patches
test_build_valid_patches
test_build_invalid_patches
test_amazeeai_integration

log_header "Test Summary"
TOTAL_TIME=$(($(date +%s) - START_TIME))
echo "Total time: ${TOTAL_TIME}s"
echo "Passed: $PASSED"
echo "Failed: $FAILED"

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All tests passed${NC}"
    exit 0
else
    echo -e "${RED}✗ Some tests failed${NC}"
    exit 1
fi
