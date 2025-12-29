#!/bin/bash

# Codex Task Delegation Script
# Safely delegates tasks to Codex CLI with validation and timeout handling

set -euo pipefail

# Configuration
DEFAULT_TIMEOUT_MIN=30
MAX_TIMEOUT_MIN=45
DEFAULT_PLAN_FILE="implementation_plan.md"

# State
TIMEOUT_MIN="$DEFAULT_TIMEOUT_MIN"
QUIET=false
CHECK_ONLY=false
TASK=""
PLAN_FILE="$DEFAULT_PLAN_FILE"

# Colors for output (disabled if not a terminal)
if [ -t 1 ]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[0;33m'
    NC='\033[0m'
else
    RED=''
    GREEN=''
    YELLOW=''
    NC=''
fi

# Logging functions
log_error() {
    echo -e "${RED}Error:${NC} $1" >&2
}

log_warn() {
    echo -e "${YELLOW}Warning:${NC} $1" >&2
}

log_success() {
    echo -e "${GREEN}$1${NC}"
}

log_info() {
    if [ "$QUIET" = false ]; then
        echo "$1"
    fi
}

# Check if Codex CLI is available
check_codex() {
    if ! command -v codex &> /dev/null; then
        log_error "Codex CLI not found in PATH"
        echo "Install Codex CLI: https://github.com/openai/codex" >&2
        return 1
    fi

    # Verify codex responds
    if ! codex --version &> /dev/null; then
        log_error "Codex CLI found but not responding"
        return 1
    fi

    log_success "Codex CLI available: $(codex --version 2>/dev/null || echo 'version unknown')"
    return 0
}

# Display usage
usage() {
    cat << EOF
Usage: $(basename "$0") [OPTIONS] [task_description]

Delegate tasks to Codex CLI with validation and timeout handling.

OPTIONS:
    -t MINUTES    Timeout in minutes (default: $DEFAULT_TIMEOUT_MIN, max: $MAX_TIMEOUT_MIN)
    -p FILE       Path to plan file (default: $DEFAULT_PLAN_FILE)
    -q            Quiet mode (suppress non-essential output)
    --check       Verify Codex CLI is available and exit
    -h, --help    Show this help message

EXAMPLES:
    # Check Codex availability
    $(basename "$0") --check

    # Simple task delegation
    $(basename "$0") "TASK: Implement user authentication"

    # With custom timeout and plan file
    $(basename "$0") -t 15 -p my_plan.md "TASK: Add API endpoint"

    # From stdin
    echo "TASK: Fix bug in parser" | $(basename "$0")

EOF
    exit 0
}

# Parse arguments
parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -t)
                shift
                TIMEOUT_MIN="${1:-}"
                if [[ -z "$TIMEOUT_MIN" ]]; then
                    log_error "Option -t requires a timeout value"
                    exit 1
                fi
                ;;
            -p)
                shift
                PLAN_FILE="${1:-}"
                if [[ -z "$PLAN_FILE" ]]; then
                    log_error "Option -p requires a file path"
                    exit 1
                fi
                ;;
            -q)
                QUIET=true
                ;;
            --check)
                CHECK_ONLY=true
                ;;
            -h|--help)
                usage
                ;;
            -*)
                log_error "Unknown option: $1"
                echo "Use --help for usage information" >&2
                exit 1
                ;;
            *)
                if [[ -z "$TASK" ]]; then
                    TASK="$1"
                else
                    TASK="$TASK $1"
                fi
                ;;
        esac
        shift
    done
}

# Validate timeout
validate_timeout() {
    if ! [[ "$TIMEOUT_MIN" =~ ^[0-9]+$ ]]; then
        log_error "Timeout must be a positive integer (minutes)"
        exit 1
    fi

    if [[ "$TIMEOUT_MIN" -gt "$MAX_TIMEOUT_MIN" ]]; then
        log_warn "Timeout $TIMEOUT_MIN exceeds maximum. Capping at $MAX_TIMEOUT_MIN minutes."
        TIMEOUT_MIN="$MAX_TIMEOUT_MIN"
    fi

    if [[ "$TIMEOUT_MIN" -lt 1 ]]; then
        log_error "Timeout must be at least 1 minute"
        exit 1
    fi
}

# Validate plan file
validate_plan() {
    if [[ ! -f "$PLAN_FILE" ]]; then
        log_error "Plan file not found: $PLAN_FILE"
        echo "Hint: Create a plan using gemini-manager skill or specify a different file with -p" >&2
        exit 1
    fi

    # Check if plan has any incomplete tasks
    if ! grep -q '\- \[ \]' "$PLAN_FILE"; then
        log_warn "No incomplete tasks found in $PLAN_FILE"
    fi
}

# Get task from stdin if not provided
get_task_from_stdin() {
    if [[ -z "$TASK" ]] && [[ ! -t 0 ]]; then
        TASK=$(cat)
    fi

    if [[ -z "$TASK" ]]; then
        log_error "No task description provided"
        echo "Provide a task as an argument or via stdin" >&2
        echo "Use --help for usage information" >&2
        exit 1
    fi
}

# Build the full task with plan reference
build_task() {
    # Append plan reference for context
    TASK="${TASK}

REFERENCE: Plan file is ${PLAN_FILE}. Read it for full context and requirements."
}

# Execute the codex command
execute_codex() {
    local timeout_sec=$((TIMEOUT_MIN * 60))
    local exit_code=0
    local output=""

    log_info "Delegating task to Codex (timeout: ${TIMEOUT_MIN}m)..."

    if [[ "$QUIET" = true ]]; then
        output=$(timeout "$timeout_sec" codex exec --full-auto "$TASK" 2>/dev/null) || exit_code=$?
    else
        output=$(timeout "$timeout_sec" codex exec --full-auto "$TASK" 2>&1) || exit_code=$?
    fi

    # Handle timeout
    if [[ $exit_code -eq 124 ]]; then
        log_error "Task timed out after ${TIMEOUT_MIN} minutes"
        echo "Consider:"
        echo "  - Breaking the task into smaller parts"
        echo "  - Increasing timeout with -t option"
        exit 124
    fi

    # Output result
    echo "$output"

    return $exit_code
}

# Main execution
main() {
    parse_args "$@"

    # Check-only mode
    if [[ "$CHECK_ONLY" = true ]]; then
        check_codex
        exit $?
    fi

    # Validate Codex is available
    if ! command -v codex &> /dev/null; then
        log_error "Codex CLI not found. Run with --check for details."
        exit 1
    fi

    # Get and validate task
    get_task_from_stdin
    validate_timeout
    validate_plan
    build_task

    # Execute
    execute_codex
}

main "$@"
