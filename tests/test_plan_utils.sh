#!/bin/bash

# Test suite for plan-utils.sh

# Test configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(dirname "$SCRIPT_DIR")"
PLAN_UTILS="$SKILL_DIR/scripts/plan-utils.sh"
FIXTURES_DIR="$SCRIPT_DIR/fixtures"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

# Counters
TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0

# Create temp dir
TEMP_DIR=$(mktemp -d)
trap "rm -rf $TEMP_DIR" EXIT

# Copy fixtures
cp "$FIXTURES_DIR"/*.md "$TEMP_DIR/" 2>/dev/null || true

# Test helper
run_test() {
    local test_name="$1"
    local test_cmd="$2"
    local expected_exit="$3"
    local expected_output="$4"

    TESTS_RUN=$((TESTS_RUN + 1))

    echo -n "  Testing: $test_name... "

    local output
    local exit_code=0
    output=$(eval "$test_cmd" 2>&1) || exit_code=$?

    local passed=true

    # Check exit code if specified
    if [[ -n "$expected_exit" ]] && [[ "$exit_code" -ne "$expected_exit" ]]; then
        passed=false
        echo -e "${RED}FAIL${NC} (exit code: got $exit_code, expected $expected_exit)"
    fi

    # Check output contains expected string if specified
    if [[ -n "$expected_output" ]] && [[ "$output" != *"$expected_output"* ]]; then
        passed=false
        echo -e "${RED}FAIL${NC} (output missing: $expected_output)"
    fi

    if $passed; then
        echo -e "${GREEN}PASS${NC}"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
}

echo ""
echo -e "${YELLOW}=== plan-utils.sh Tests ===${NC}"
echo ""

echo "Validate command:"
run_test "valid plan file" \
    "'$PLAN_UTILS' validate '$TEMP_DIR/sample_plan.md'" \
    "0" "Plan file valid"

run_test "missing file" \
    "'$PLAN_UTILS' validate '$TEMP_DIR/nonexistent.md'" \
    "1" "not found"

run_test "empty plan" \
    "'$PLAN_UTILS' validate '$TEMP_DIR/empty_plan.md'" \
    "1" "No task items"

run_test "no arguments" \
    "'$PLAN_UTILS' validate" \
    "1" "required"

echo ""
echo "Status command:"
run_test "shows progress" \
    "'$PLAN_UTILS' status '$TEMP_DIR/sample_plan.md'" \
    "0" "Progress:"

run_test "completed plan" \
    "'$PLAN_UTILS' status '$TEMP_DIR/completed_plan.md'" \
    "0" "100%"

echo ""
echo "Next command:"
run_test "finds incomplete task" \
    "'$PLAN_UTILS' next '$TEMP_DIR/sample_plan.md'" \
    "0" "Initialize project structure"

run_test "completed plan" \
    "'$PLAN_UTILS' next '$TEMP_DIR/completed_plan.md'" \
    "0" "No incomplete"

echo ""
echo "Complete command:"

# Test complete - need fresh copy for each test
cp "$FIXTURES_DIR/sample_plan.md" "$TEMP_DIR/test_complete.md"
run_test "marks task complete" \
    "'$PLAN_UTILS' complete 'Initialize project structure' '$TEMP_DIR/test_complete.md'" \
    "0" "Marked complete"

run_test "creates backup" \
    "test -f '$TEMP_DIR/test_complete.md.bak' && echo 'backup exists'" \
    "0" "backup exists"

run_test "already completed" \
    "'$PLAN_UTILS' complete 'Create README file' '$TEMP_DIR/sample_plan.md'" \
    "0" "already"

run_test "nonexistent task" \
    "'$PLAN_UTILS' complete 'Nonexistent Task' '$TEMP_DIR/sample_plan.md'" \
    "1" "not found"

echo ""
echo "List command:"
run_test "shows all tasks" \
    "'$PLAN_UTILS' list '$TEMP_DIR/sample_plan.md'" \
    "0" "Initialize project structure"

echo ""
echo "Help command:"
run_test "shows usage" \
    "'$PLAN_UTILS' --help" \
    "0" "Usage:"

run_test "unknown command" \
    "'$PLAN_UTILS' unknown" \
    "1" "Unknown command"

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
