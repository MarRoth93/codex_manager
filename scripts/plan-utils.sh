#!/bin/bash

# Plan Utilities Script
# Safe operations for managing implementation plan files

set -euo pipefail

# Colors for output (disabled if not a terminal)
if [ -t 1 ]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[0;33m'
    BLUE='\033[0;34m'
    NC='\033[0m'
else
    RED=''
    GREEN=''
    YELLOW=''
    BLUE=''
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
    echo -e "${BLUE}$1${NC}"
}

# Display usage
usage() {
    cat << EOF
Usage: $(basename "$0") <command> [options]

Commands:
    validate <plan_file>              Validate plan file structure
    status <plan_file>                Show plan progress summary
    next <plan_file>                  Show next incomplete task
    complete <task_name> <plan_file>  Mark a task as complete
    list <plan_file>                  List all tasks with status

Examples:
    $(basename "$0") validate implementation_plan.md
    $(basename "$0") status implementation_plan.md
    $(basename "$0") next implementation_plan.md
    $(basename "$0") complete "Database Setup" implementation_plan.md
    $(basename "$0") list implementation_plan.md

EOF
    exit 0
}

# Validate plan file exists and has valid structure
cmd_validate() {
    local plan_file="${1:-}"

    if [[ -z "$plan_file" ]]; then
        log_error "Plan file path required"
        echo "Usage: $(basename "$0") validate <plan_file>" >&2
        exit 1
    fi

    if [[ ! -f "$plan_file" ]]; then
        log_error "Plan file not found: $plan_file"
        exit 1
    fi

    if [[ ! -r "$plan_file" ]]; then
        log_error "Plan file not readable: $plan_file"
        exit 1
    fi

    # Check for task markers
    local total_tasks=0
    total_tasks=$(grep -cE '^\s*-\s*\[[ x]\]' "$plan_file" 2>/dev/null) || total_tasks=0

    if [[ "$total_tasks" -eq 0 ]]; then
        log_warn "No task items found in $plan_file"
        echo "Expected format: - [ ] Task Name or - [x] Task Name"
        exit 1
    fi

    local complete_tasks=0
    complete_tasks=$(grep -cE '^\s*-\s*\[x\]' "$plan_file" 2>/dev/null) || complete_tasks=0

    local incomplete_tasks=0
    incomplete_tasks=$(grep -cE '^\s*-\s*\[ \]' "$plan_file" 2>/dev/null) || incomplete_tasks=0

    log_success "Plan file valid: $plan_file"
    echo "  Total tasks: $total_tasks"
    echo "  Completed:   $complete_tasks"
    echo "  Remaining:   $incomplete_tasks"

    exit 0
}

# Show plan progress summary
cmd_status() {
    local plan_file="${1:-}"

    if [[ -z "$plan_file" ]]; then
        log_error "Plan file path required"
        exit 1
    fi

    if [[ ! -f "$plan_file" ]]; then
        log_error "Plan file not found: $plan_file"
        exit 1
    fi

    local total_tasks=0
    total_tasks=$(grep -cE '^\s*-\s*\[[ x]\]' "$plan_file" 2>/dev/null) || total_tasks=0

    local complete_tasks=0
    complete_tasks=$(grep -cE '^\s*-\s*\[x\]' "$plan_file" 2>/dev/null) || complete_tasks=0

    local incomplete_tasks=0
    incomplete_tasks=$(grep -cE '^\s*-\s*\[ \]' "$plan_file" 2>/dev/null) || incomplete_tasks=0

    if [[ "$total_tasks" -eq 0 ]]; then
        echo "No tasks found"
        exit 0
    fi

    local percent
    percent=$((complete_tasks * 100 / total_tasks))

    echo "Plan: $plan_file"
    echo "Progress: $complete_tasks/$total_tasks ($percent%)"

    # Progress bar
    local bar_width=40
    local filled=$((percent * bar_width / 100))
    local empty=$((bar_width - filled))

    printf "["
    printf "%${filled}s" | tr ' ' '#'
    printf "%${empty}s" | tr ' ' '-'
    printf "]\n"

    if [[ "$incomplete_tasks" -eq 0 ]]; then
        log_success "All tasks complete!"
    fi
}

# Show next incomplete task
cmd_next() {
    local plan_file="${1:-}"

    if [[ -z "$plan_file" ]]; then
        log_error "Plan file path required"
        exit 1
    fi

    if [[ ! -f "$plan_file" ]]; then
        log_error "Plan file not found: $plan_file"
        exit 1
    fi

    local next_task
    next_task=$(grep -m1 -E '^\s*-\s*\[ \]' "$plan_file" 2>/dev/null || echo "")

    if [[ -z "$next_task" ]]; then
        log_success "No incomplete tasks remaining"
        exit 0
    fi

    # Extract task name (remove checkbox prefix)
    local task_name
    task_name=$(echo "$next_task" | sed 's/^\s*-\s*\[ \]\s*//')

    echo "Next task: $task_name"
}

# Mark a task as complete
cmd_complete() {
    local task_name="${1:-}"
    local plan_file="${2:-}"

    if [[ -z "$task_name" ]]; then
        log_error "Task name required"
        echo "Usage: $(basename "$0") complete <task_name> <plan_file>" >&2
        exit 1
    fi

    if [[ -z "$plan_file" ]]; then
        log_error "Plan file path required"
        exit 1
    fi

    if [[ ! -f "$plan_file" ]]; then
        log_error "Plan file not found: $plan_file"
        exit 1
    fi

    if [[ ! -w "$plan_file" ]]; then
        log_error "Plan file not writable: $plan_file"
        exit 1
    fi

    # Escape special regex characters in task name
    local escaped_task
    escaped_task=$(printf '%s\n' "$task_name" | sed 's/[[\.*^$()+?{|]/\\&/g')

    # Check if task exists and is incomplete
    if ! grep -qE "^\s*-\s*\[ \].*${escaped_task}" "$plan_file"; then
        # Check if already complete
        if grep -qE "^\s*-\s*\[x\].*${escaped_task}" "$plan_file"; then
            log_warn "Task already marked complete: $task_name"
            exit 0
        fi
        log_error "Task not found: $task_name"
        echo "Available incomplete tasks:" >&2
        grep -E '^\s*-\s*\[ \]' "$plan_file" | head -5 >&2
        exit 1
    fi

    # Create backup
    local backup_file="${plan_file}.bak"
    cp "$plan_file" "$backup_file"

    # Use temporary file for safe editing
    local temp_file
    temp_file=$(mktemp)

    # Replace first matching incomplete task with complete
    local replaced=false
    while IFS= read -r line; do
        if [[ "$replaced" = false ]] && echo "$line" | grep -qE "^\s*-\s*\[ \].*${escaped_task}"; then
            echo "$line" | sed 's/\[ \]/[x]/'
            replaced=true
        else
            echo "$line"
        fi
    done < "$plan_file" > "$temp_file"

    # Move temp file to plan file
    mv "$temp_file" "$plan_file"

    log_success "Marked complete: $task_name"
    echo "Backup saved: $backup_file"
}

# List all tasks with status
cmd_list() {
    local plan_file="${1:-}"

    if [[ -z "$plan_file" ]]; then
        log_error "Plan file path required"
        exit 1
    fi

    if [[ ! -f "$plan_file" ]]; then
        log_error "Plan file not found: $plan_file"
        exit 1
    fi

    echo "Tasks in $plan_file:"
    echo ""

    local line_num=0
    while IFS= read -r line || [[ -n "$line" ]]; do
        ((line_num++)) || true
        if echo "$line" | grep -qE '^\s*-\s*\[x\]' 2>/dev/null; then
            # Completed task
            local task_name
            task_name=$(echo "$line" | sed 's/^\s*-\s*\[x\]\s*//')
            echo -e "  ${GREEN}[x]${NC} $task_name"
        elif echo "$line" | grep -qE '^\s*-\s*\[ \]' 2>/dev/null; then
            # Incomplete task
            local task_name
            task_name=$(echo "$line" | sed 's/^\s*-\s*\[ \]\s*//')
            echo -e "  ${YELLOW}[ ]${NC} $task_name"
        fi
    done < "$plan_file"
    return 0
}

# Main entry point
main() {
    if [[ $# -eq 0 ]]; then
        usage
    fi

    local command="$1"
    shift

    case "$command" in
        validate)
            cmd_validate "$@"
            ;;
        status)
            cmd_status "$@"
            ;;
        next)
            cmd_next "$@"
            ;;
        complete)
            cmd_complete "$@"
            ;;
        list)
            cmd_list "$@"
            ;;
        -h|--help|help)
            usage
            ;;
        *)
            log_error "Unknown command: $command"
            echo "Use --help for usage information" >&2
            exit 1
            ;;
    esac
}

main "$@"
