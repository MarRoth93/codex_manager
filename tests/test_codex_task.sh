#!/bin/bash

# Test suite for codex-task.sh

# Test configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(dirname "$SCRIPT_DIR")"
CODEX_TASK="$SKILL_DIR/scripts/codex-task.sh"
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

    if [[ -n "$expected_exit" ]] && [[ "$exit_code" -ne "$expected_exit" ]]; then
        passed=false
        echo -e "${RED}FAIL${NC} (exit code: got $exit_code, expected $expected_exit)"
    fi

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
echo -e "${YELLOW}=== codex-task.sh Tests ===${NC}"
echo ""

# Add mock codex to PATH
export PATH="$TEMP_DIR:$ORIGINAL_PATH"

echo "Check command:"
run_test "codex available" \
    "'$CODEX_TASK' --check" \
    "0" "available"

# Test without codex - use a PATH that definitely has no codex
run_test "codex not found" \
    "env PATH='/usr/bin:/bin' '$CODEX_TASK' --check" \
    "1" "not found"

echo ""
echo "Help command:"
run_test "shows usage" \
    "'$CODEX_TASK' --help" \
    "0" "Usage:"

run_test "short flag -h" \
    "'$CODEX_TASK' -h" \
    "0" "Usage:"

echo ""
echo "Validation:"
run_test "missing task" \
    "'$CODEX_TASK'" \
    "1" "No task"

run_test "missing plan file" \
    "'$CODEX_TASK' -p '$TEMP_DIR/nonexistent.md' 'TASK: Test'" \
    "1" "not found"

run_test "invalid timeout" \
    "'$CODEX_TASK' -t abc 'TASK: Test'" \
    "1" "positive integer"

run_test "zero timeout" \
    "'$CODEX_TASK' -t 0 'TASK: Test'" \
    "1" "at least 1"

echo ""
echo "Execution:"
run_test "basic task" \
    "'$CODEX_TASK' -p '$TEMP_DIR/sample_plan.md' 'TASK: Simple task'" \
    "0" "Completed successfully"

run_test "plan reference added" \
    "'$CODEX_TASK' -p '$TEMP_DIR/sample_plan.md' 'TASK: Test task'" \
    "0" "REFERENCE:"

run_test "quiet mode" \
    "'$CODEX_TASK' -q -p '$TEMP_DIR/sample_plan.md' 'TASK: Quiet task'" \
    "0" ""

run_test "task failure" \
    "'$CODEX_TASK' -p '$TEMP_DIR/sample_plan.md' 'TASK: FAIL this task'" \
    "1" ""

run_test "stdin input" \
    "echo 'TASK: From stdin' | '$CODEX_TASK' -p '$TEMP_DIR/sample_plan.md'" \
    "0" "From stdin"

echo ""
echo "Option parsing:"
run_test "unknown option" \
    "'$CODEX_TASK' --unknown" \
    "1" "Unknown option"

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
