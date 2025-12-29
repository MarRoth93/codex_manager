#!/bin/bash

# Integration tests for the full workflow

# Test configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(dirname "$SCRIPT_DIR")"
CODEX_TASK="$SKILL_DIR/scripts/codex-task.sh"
PLAN_UTILS="$SKILL_DIR/scripts/plan-utils.sh"
FIXTURES_DIR="$SCRIPT_DIR/fixtures"
ORIGINAL_PATH="$PATH"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

# Counters
TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0

# Create temp dir and setup
TEMP_DIR=$(mktemp -d)
trap "rm -rf $TEMP_DIR; export PATH='$ORIGINAL_PATH'" EXIT

# Copy fixtures and mock codex
cp "$FIXTURES_DIR"/*.md "$TEMP_DIR/" 2>/dev/null || true
cp "$FIXTURES_DIR/mock_codex" "$TEMP_DIR/codex"
chmod +x "$TEMP_DIR/codex"
export PATH="$TEMP_DIR:$ORIGINAL_PATH"

# Test helper
run_test() {
    local test_name="$1"
    shift
    local test_func="$1"

    TESTS_RUN=$((TESTS_RUN + 1))
    echo -n "  Testing: $test_name... "

    if $test_func; then
        echo -e "${GREEN}PASS${NC}"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}FAIL${NC}"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
}

# Integration tests
test_full_workflow() {
    # Fresh copy
    cp "$FIXTURES_DIR/sample_plan.md" "$TEMP_DIR/workflow_test.md"

    # 1. Validate
    "$PLAN_UTILS" validate "$TEMP_DIR/workflow_test.md" >/dev/null 2>&1 || return 1

    # 2. Get next task
    local next_task
    next_task=$("$PLAN_UTILS" next "$TEMP_DIR/workflow_test.md" 2>&1)
    [[ "$next_task" == *"Initialize project structure"* ]] || return 1

    # 3. Delegate
    "$CODEX_TASK" -p "$TEMP_DIR/workflow_test.md" "TASK: Initialize project structure" >/dev/null 2>&1 || return 1

    # 4. Mark complete
    "$PLAN_UTILS" complete "Initialize project structure" "$TEMP_DIR/workflow_test.md" >/dev/null 2>&1 || return 1

    # 5. Verify marked
    grep -q '\[x\] Initialize project structure' "$TEMP_DIR/workflow_test.md" || return 1

    return 0
}

test_multiple_tasks() {
    cp "$FIXTURES_DIR/sample_plan.md" "$TEMP_DIR/multi_test.md"

    local tasks=("Initialize project structure" "Configure dependencies")
    for task in "${tasks[@]}"; do
        "$CODEX_TASK" -p "$TEMP_DIR/multi_test.md" "TASK: $task" >/dev/null 2>&1 || return 1
        "$PLAN_UTILS" complete "$task" "$TEMP_DIR/multi_test.md" >/dev/null 2>&1 || return 1
    done

    # Check status shows correct progress
    local status
    status=$("$PLAN_UTILS" status "$TEMP_DIR/multi_test.md" 2>&1)
    [[ "$status" == *"4/9"* ]] || return 1

    return 0
}

test_backup_created() {
    cp "$FIXTURES_DIR/sample_plan.md" "$TEMP_DIR/backup_test.md"

    "$PLAN_UTILS" complete "Initialize project structure" "$TEMP_DIR/backup_test.md" >/dev/null 2>&1

    # Check backup exists
    [[ -f "$TEMP_DIR/backup_test.md.bak" ]] || return 1

    # Check backup has original state
    grep -q '\[ \] Initialize project structure' "$TEMP_DIR/backup_test.md.bak" || return 1

    return 0
}

test_graceful_failure() {
    cp "$FIXTURES_DIR/sample_plan.md" "$TEMP_DIR/fail_test.md"

    # This should fail
    "$PLAN_UTILS" complete "Nonexistent Task" "$TEMP_DIR/fail_test.md" >/dev/null 2>&1 && return 1

    # File should be unchanged
    grep -q '\[ \] Initialize project structure' "$TEMP_DIR/fail_test.md" || return 1

    return 0
}

test_environment_check() {
    # Check should pass with mock codex
    "$CODEX_TASK" --check >/dev/null 2>&1 || return 1

    # Validate should pass
    "$PLAN_UTILS" validate "$TEMP_DIR/sample_plan.md" >/dev/null 2>&1 || return 1

    return 0
}

echo ""
echo -e "${YELLOW}=== Integration Tests ===${NC}"
echo ""

echo "Workflow tests:"
run_test "single task workflow" test_full_workflow
run_test "multiple tasks workflow" test_multiple_tasks
run_test "backup created" test_backup_created
run_test "graceful failure" test_graceful_failure
run_test "environment check" test_environment_check

echo ""
echo -e "${YELLOW}=== Results ===${NC}"
echo "Tests run:    $TESTS_RUN"
echo -e "Tests passed: ${GREEN}$TESTS_PASSED${NC}"
echo -e "Tests failed: ${RED}$TESTS_FAILED${NC}"
echo ""

if [[ $TESTS_FAILED -eq 0 ]]; then
    echo -e "${GREEN}All tests passed!${NC}"
    exit 0
else
    echo -e "${RED}Some tests failed.${NC}"
    exit 1
fi
