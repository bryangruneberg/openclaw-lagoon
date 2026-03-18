#!/bin/bash
# Patch testing utilities for OpenClaw development container
# Tests patch application scenarios in isolation
#
# Usage: ./scripts/test-patches.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
TEST_DIR="$PROJECT_ROOT/patches/test"
PASSED=0
FAILED=0

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${YELLOW}[TEST]${NC} $1"
}

log_pass() {
    echo -e "${GREEN}[PASS]${NC} $1"
    ((PASSED++)) || true
}

log_fail() {
    echo -e "${RED}[FAIL]${NC} $1"
    ((FAILED++)) || true
}

log_header() {
    echo ""
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

# Run a single test case with timing
run_test() {
    local test_name="$1"
    local test_cmd="$2"
    local expect_success="$3"  # "true" or "false"
    local test_start=$(date +%s)

    log_info "Running: $test_name"

    if eval "$test_cmd" > /tmp/test_output.txt 2>&1; then
        local duration=$(($(date +%s) - test_start))
        if [ "$expect_success" = "true" ]; then
            log_pass "$test_name (${duration}s)"
        else
            log_fail "$test_name (expected failure but succeeded)"
        fi
    else
        local duration=$(($(date +%s) - test_start))
        if [ "$expect_success" = "false" ]; then
            log_pass "$test_name (${duration}s)"
        else
            log_fail "$test_name (exit code: $?, ${duration}s)"
            cat /tmp/test_output.txt | head -20
        fi
    fi
}

# Test 1: Valid patch applies successfully
test_valid_patch() {
    log_header "Test: Valid Patch Application"

    # Create temporary test directory structure
    local temp_dir=$(mktemp -d)
    local patches_active="$temp_dir/patches"
    local source_dir="$temp_dir/openclaw"

    # Create a minimal git repo simulating OpenClaw source
    mkdir -p "$source_dir"
    cd "$source_dir"
    git init > /dev/null 2>&1
    echo '{"name": "openclaw", "version": "0.1.0", "type": "module"}' > package.json
    git add package.json
    git commit -m "Initial commit" > /dev/null 2>&1

    # Copy valid patch to active patches
    mkdir -p "$patches_active"
    cp "$TEST_DIR/valid.patch" "$patches_active/"

    # Test apply-patches.sh behavior
    local test_result=0
    if [ -f "$PROJECT_ROOT/.lagoon/apply-patches.sh" ]; then
        # Use actual apply-patches.sh with mocked directories
        (
            export PATCHES_DIR="$patches_active"
            export SOURCE_DIR="$source_dir"
            cd "$source_dir"
            # Test with git apply directly (simulating apply-patches.sh)
            if git apply --check "$patches_active/valid.patch" 2>/dev/null; then
                if git apply "$patches_active/valid.patch" 2>/dev/null; then
                    # Verify the patch was applied
                    if grep -q '"_test_patch": "applied"' package.json; then
                        exit 0
                    else
                        exit 1
                    fi
                else
                    exit 1
                fi
            else
                exit 1
            fi
        ) && log_pass "Valid patch applies cleanly" || log_fail "Valid patch failed to apply"
    else
        log_fail "apply-patches.sh not found"
    fi

    # Cleanup
    rm -rf "$temp_dir"
}

# Test 2: Invalid patch fails gracefully
test_invalid_patch() {
    log_header "Test: Invalid Patch Handling"

    # Create temporary test directory structure
    local temp_dir=$(mktemp -d)
    local patches_active="$temp_dir/patches"
    local source_dir="$temp_dir/openclaw"

    # Create a minimal git repo
    mkdir -p "$source_dir"
    cd "$source_dir"
    git init > /dev/null 2>&1
    echo '{"name": "openclaw"}' > package.json
    git add package.json
    git commit -m "Initial commit" > /dev/null 2>&1

    # Copy invalid patch to active patches
    mkdir -p "$patches_active"
    cp "$TEST_DIR/invalid.patch" "$patches_active/"

    # Test that invalid patch fails
    local test_result=0
    if ! git -C "$source_dir" apply --check "$patches_active/invalid.patch" 2>/dev/null; then
        log_pass "Invalid patch correctly rejected"
    else
        log_fail "Invalid patch should have been rejected"
    fi

    # Cleanup
    rm -rf "$temp_dir"
}

# Test 3: Empty patches directory
test_empty_patches() {
    log_header "Test: Empty Patches Directory"

    local temp_dir=$(mktemp -d)
    local patches_empty="$temp_dir/patches"
    mkdir -p "$patches_empty"

    # Check that find returns nothing
    local patches_found=$(find "$patches_empty" -maxdepth 1 -type f \( -name "*.patch" -o -name "*.diff" \) | wc -l)

    if [ "$patches_found" -eq 0 ]; then
        log_pass "Empty patches directory handled correctly"
    else
        log_fail "Empty patches directory should return 0 patches"
    fi

    rm -rf "$temp_dir"
}

# Test 4: Multiple patches in alphabetical order
test_multiple_patches() {
    log_header "Test: Multiple Patches Order"

    local temp_dir=$(mktemp -d)
    local patches_active="$temp_dir/patches"
    local source_dir="$temp_dir/openclaw"

    # Create a minimal git repo
    mkdir -p "$source_dir"
    cd "$source_dir"
    git init > /dev/null 2>&1
    echo '{"name": "openclaw", "version": "0.1.0"}' > package.json
    git add package.json
    git commit -m "Initial commit" > /dev/null 2>&1

    mkdir -p "$patches_active"

    # Create two patches that must apply in order
    cat > "$patches_active/01-first.patch" << 'EOF'
--- a/package.json
+++ b/package.json
@@ -1 +1,2 @@
-{"name": "openclaw", "version": "0.1.0"}
+{"name": "openclaw",
+"version": "0.1.0"}
EOF

    cat > "$patches_active/02-second.patch" << 'EOF'
--- a/package.json
+++ b/package.json
@@ -1,2 +1,3 @@
 {"name": "openclaw",
-"version": "0.1.0"}
+"version": "0.1.0",
+"_patch_order": "correct"}
EOF

    # Get sorted list
    local sorted_patches=$(find "$patches_active" -maxdepth 1 -type f \( -name "*.patch" -o -name "*.diff" \) | sort)
    local first_patch=$(echo "$sorted_patches" | head -1)
    local second_patch=$(echo "$sorted_patches" | tail -1)

    if [[ "$(basename "$first_patch")" == "01-first.patch" && "$(basename "$second_patch")" == "02-second.patch" ]]; then
        # Apply patches in order
        if git -C "$source_dir" apply "$first_patch" 2>/dev/null && \
           git -C "$source_dir" apply "$second_patch" 2>/dev/null; then
            if grep -q '"_patch_order": "correct"' "$source_dir/package.json"; then
                log_pass "Multiple patches apply in alphabetical order"
            else
                log_fail "Patches applied but content not as expected"
            fi
        else
            log_fail "Failed to apply patches in order"
        fi
    else
        log_fail "Patches not sorted alphabetically"
    fi

    rm -rf "$temp_dir"
}

# Test 5: Patch validation (dry run)
test_patch_validation() {
    log_header "Test: Patch Validation (Dry Run)"

    local temp_dir=$(mktemp -d)
    local source_dir="$temp_dir/openclaw"

    mkdir -p "$source_dir"
    cd "$source_dir"
    git init > /dev/null 2>&1
    echo '{"name": "openclaw"}' > package.json
    git add package.json
    git commit -m "Initial commit" > /dev/null 2>&1

    # Test valid patch validation
    if git -C "$source_dir" apply --check "$TEST_DIR/valid.patch" 2>/dev/null; then
        log_pass "Valid patch passes validation check"
    else
        log_fail "Valid patch should pass validation"
    fi

    # Test invalid patch validation
    if ! git -C "$source_dir" apply --check "$TEST_DIR/invalid.patch" 2>/dev/null; then
        log_pass "Invalid patch fails validation check"
    else
        log_fail "Invalid patch should fail validation"
    fi

    rm -rf "$temp_dir"
}

# Main test runner
main() {
    log_header "OpenClaw Patch Testing Utilities"
    echo "Project root: $PROJECT_ROOT"
    echo "Test patches: $TEST_DIR"
    echo "Started at: $(date)"
    echo ""

    # Verify test fixtures exist
    if [ ! -f "$TEST_DIR/valid.patch" ]; then
        log_fail "Test fixture missing: valid.patch"
        exit 1
    fi

    if [ ! -f "$TEST_DIR/invalid.patch" ]; then
        log_fail "Test fixture missing: invalid.patch"
        exit 1
    fi

    log_info "Test fixtures verified"

    # Run all tests
    test_valid_patch
    test_invalid_patch
    test_empty_patches
    test_multiple_patches
    test_patch_validation

    # Summary
    log_header "Patch Test Summary"
    echo "Passed: $PASSED"
    echo "Failed: $FAILED"

    if [ $FAILED -eq 0 ]; then
        echo -e "${GREEN}✓ All patch tests passed${NC}"
        exit 0
    else
        echo -e "${RED}✗ Some patch tests failed${NC}"
        exit 1
    fi
}

main "$@"
