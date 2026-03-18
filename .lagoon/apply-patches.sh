#!/bin/sh
# Apply patches to OpenClaw source code
# Usage: /lagoon/apply-patches.sh
# Applies all .patch and .diff files from /patches in alphabetical order

set -e

# Configuration
PATCHES_DIR="/patches"
SOURCE_DIR="/src/openclaw"
SCRIPT_NAME="apply-patches"

# Logging functions
log_info() {
    echo "[${SCRIPT_NAME}] $1"
}

log_error() {
    echo "[${SCRIPT_NAME}] ERROR: $1" >&2
}

log_success() {
    echo "[${SCRIPT_NAME}] ✓ $1"
}

# Validation
check_directories() {
    if [ ! -d "$SOURCE_DIR" ]; then
        log_error "Source directory does not exist: $SOURCE_DIR"
        exit 1
    fi

    if [ ! -d "$PATCHES_DIR" ]; then
        log_info "Patches directory does not exist: $PATCHES_DIR"
        log_info "No patches to apply"
        exit 0
    fi
}

# Find all patch files
find_patches() {
    find "$PATCHES_DIR" -maxdepth 1 -type f \( -name "*.patch" -o -name "*.diff" \) | sort
}

# Apply a single patch
apply_patch() {
    patch_file="$1"
    patch_name=$(basename "$patch_file")

    log_info "Applying: $patch_name"

    # Validate patch first
    if ! git -C "$SOURCE_DIR" apply --check "$patch_file" 2>&1; then
        log_error "Patch validation failed for: $patch_name"
        log_error "The patch may be incompatible with the current OpenClaw version"
        exit 1
    fi

    # Apply the patch
    if git -C "$SOURCE_DIR" apply "$patch_file" 2>&1; then
        log_success "$patch_name applied successfully"
    else
        log_error "Failed to apply patch: $patch_name"
        exit 1
    fi
}

# Main execution
main() {
    log_info "Starting patch application..."

    check_directories

    # Find all patches
    patches=$(find_patches)

    # Check if any patches found
    if [ -z "$patches" ]; then
        log_info "No patches to apply"
        exit 0
    fi

    # Count patches
    patch_count=$(echo "$patches" | wc -l)
    log_info "Found $patch_count patch(es) to apply"

    # Apply each patch
    current=0
    echo "$patches" | while IFS= read -r patch_file; do
        current=$((current + 1))
        log_info "[$current/$patch_count] Processing $(basename "$patch_file")"
        apply_patch "$patch_file"
    done

    log_success "All patches applied successfully"
}

main "$@"
