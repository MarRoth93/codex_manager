# Orchestration Techniques

Advanced techniques for effective task orchestration and quality control.

## Plan Management

### Plan Fidelity

The most important metric is whether the code matches the plan.

<plan_fidelity_principles>
- Read the plan frequently - don't rely on memory
- Reference specific sections when delegating
- Reject implementations that deviate without documented reason
- If deviation is necessary, update the plan first
</plan_fidelity_principles>

### Scope Control

Keep implementations focused on the current task:

- One task at a time by default
- Verify changed files match expected scope
- Revert out-of-scope changes immediately

### Progress Tracking

Use the plan file as the source of truth:

```bash
# Check progress
./skills/codex-manager/scripts/plan-utils.sh status implementation_plan.md

# List all tasks with status
./skills/codex-manager/scripts/plan-utils.sh list implementation_plan.md
```

**Rules:**
- Only mark complete after verification
- Use atomic updates (one task at a time)
- If new work is discovered, add it to the plan

## Quality Control

### The Validation Standard

Before marking any task complete, verify:

1. **Correctness** - Implements what plan specifies
2. **Completeness** - No TODOs, no partial implementations
3. **Quality** - Clean code, proper typing, follows conventions
4. **Safety** - No security issues, proper error handling

### Handling Quality Issues

When implementation is functional but not clean:

```bash
./skills/codex-manager/scripts/codex-task.sh "IMPROVE: [File]

Issues:
- [Specific quality issue 1]
- [Specific quality issue 2]

Refactor to address. Keep logic unchanged."
```

### Handling Deviations

When implementation doesn't match plan:

```bash
./skills/codex-manager/scripts/codex-task.sh "FIX: Deviation from plan

Plan requires: [requirement from plan]
Current implementation: [what was done]

Correct to match plan exactly."
```

## Error Recovery

### Task Failure

If Codex produces errors or incorrect output:

1. Read the error output carefully
2. Identify the root cause
3. Provide more specific instructions
4. Verify the fix

### Repeated Failures

If a task fails multiple times:

1. **Break it down** - Split into smaller subtasks
2. **Add context** - Provide more information about the environment
3. **Be explicit** - Give exact file paths and line numbers
4. **Check environment** - Verify dependencies and permissions

### Timeout Handling

If tasks timeout:

```bash
# Use longer timeout for complex tasks
./skills/codex-manager/scripts/codex-task.sh -t 30 "TASK: [Complex task]

[Details]

Apply changes now."
```

Consider breaking the task into smaller pieces if timeouts persist.

## Rate Limiting

If Codex hits rate limits:

1. Wait for the indicated reset time
2. Reduce prompt verbosity
3. Batch smaller operations when possible
4. Continue with next instruction after reset

## Script Reference

### codex-task.sh

The primary delegation script:

```bash
# Basic usage
./skills/codex-manager/scripts/codex-task.sh "TASK: ..."

# Check Codex availability
./skills/codex-manager/scripts/codex-task.sh --check

# Custom timeout (minutes)
./skills/codex-manager/scripts/codex-task.sh -t 20 "TASK: ..."

# Alternative plan file
./skills/codex-manager/scripts/codex-task.sh -p custom.md "TASK: ..."

# Quiet mode
./skills/codex-manager/scripts/codex-task.sh -q "TASK: ..."
```

### plan-utils.sh

Plan file management:

```bash
# Validate plan structure
./skills/codex-manager/scripts/plan-utils.sh validate implementation_plan.md

# Show progress summary
./skills/codex-manager/scripts/plan-utils.sh status implementation_plan.md

# Get next incomplete task
./skills/codex-manager/scripts/plan-utils.sh next implementation_plan.md

# Mark task complete
./skills/codex-manager/scripts/plan-utils.sh complete "Task Name" implementation_plan.md

# List all tasks
./skills/codex-manager/scripts/plan-utils.sh list implementation_plan.md
```

## Effective Prompting

<codex_prompting_best_practices>
Based on the Codex Prompting Guide:

1. **Minimal prompts** - Less is more; over-prompting degrades quality
2. **Clear action** - Start with action verb (TASK, FIX, TEST)
3. **Specific files** - Include paths when known
4. **No explanations** - Don't explain why; just state what
5. **Trust tools** - Let Codex use its tools autonomously
6. **One task** - One clear task per delegation
</codex_prompting_best_practices>

### Effective Prompt Structure

```
[ACTION]: [Brief description]

[Requirements or context as bullets]

Files: [paths if known]

[Action directive: "Apply now", "Fix now", etc.]
```

### What to Avoid

- Verbose explanations
- Role-play or personality instructions
- Requesting preambles or explanations
- Multiple compound tasks
- Micromanaging tool usage

## Session Continuity

### Starting a New Session

```bash
# Quick status check
./skills/codex-manager/scripts/plan-utils.sh status implementation_plan.md

# Review recent changes
git log --oneline -5

# Read plan for full context
Read implementation_plan.md

# Find where to continue
./skills/codex-manager/scripts/plan-utils.sh next implementation_plan.md
```

### State Persistence

- Git commits track implementation progress
- Plan checkboxes track task completion
- Backup files preserve previous plan states

### Context Recovery

If context is lost:

1. Read `implementation_plan.md` for requirements
2. Check `git log` for recent changes
3. Run `plan-utils.sh status` for progress
4. Read recently modified files for current state
