# Workflows

Detailed workflow patterns for orchestrating implementation through Codex CLI.

## Primary Workflow: Plan Execution

This is the standard workflow when an `implementation_plan.md` exists.

### Phase 1: Environment Setup

Before starting, validate the environment:

```bash
# Verify Codex is available
./skills/codex-manager/scripts/codex-task.sh --check

# Validate plan structure
./skills/codex-manager/scripts/plan-utils.sh validate implementation_plan.md

# Check current progress
./skills/codex-manager/scripts/plan-utils.sh status implementation_plan.md
```

### Phase 2: Task Selection

Read the plan and identify the next task:

```bash
# Quick check for next task
./skills/codex-manager/scripts/plan-utils.sh next implementation_plan.md

# Full context read
Read implementation_plan.md
```

### Phase 3: Context Gathering

Before delegating, understand the current state:

```bash
# Read files that will be modified
Read src/relevant/file.ts

# Check existing patterns
Grep "pattern" src/
```

### Phase 4: Delegation

Delegate with a minimal, clear prompt:

```bash
./skills/codex-manager/scripts/codex-task.sh "TASK: [Task from plan]

Requirements:
- [Extracted from plan]

Files: [paths]

Apply changes now."
```

### Phase 5: Validation

After Codex completes, verify the output:

```bash
# Read modified files
Read src/modified/file.ts

# Run verification commands if applicable
Bash: npm run lint
Bash: npm test
```

**Validation Checklist:**
- [ ] Matches plan requirements
- [ ] No incomplete implementations (TODOs)
- [ ] Follows project conventions
- [ ] No security issues
- [ ] Tests pass (if applicable)

### Phase 6: Correction (If Needed)

If validation fails:

```bash
./skills/codex-manager/scripts/codex-task.sh "FIX: [Issue]

Expected: [from plan]
Actual: [what was done]

Correct now."
```

Return to Phase 5.

### Phase 7: Update Plan

After successful validation:

```bash
./skills/codex-manager/scripts/plan-utils.sh complete "Task Name" implementation_plan.md
```

### Phase 8: Continue

Check for remaining tasks and loop:

```bash
./skills/codex-manager/scripts/plan-utils.sh next implementation_plan.md
```

Return to Phase 2 if tasks remain.

## Verification Patterns

### For New Files

After Codex creates a new file:

1. Verify file exists at correct path
2. Check exports and structure
3. Validate syntax (lint)
4. Confirm project conventions followed

### For Modifications

After Codex modifies existing code:

1. Verify changes match request
2. Check for unintended side effects
3. Confirm existing functionality preserved
4. Validate imports updated if needed

### For Deletions

After Codex removes code:

1. Confirm file/code removed
2. Check for broken imports
3. Verify references updated
4. Run tests to catch breaks

## Escalation Patterns

### Task Failure: Be More Specific

If Codex produces incorrect output, provide more detail:

```bash
./skills/codex-manager/scripts/codex-task.sh "TASK: Exact change needed

File: src/utils/helper.ts
Line: 42
Change: const result = data.map(x => x.id)
To: const result = data.filter(x => x.active).map(x => x.id)

Apply this exact change."
```

### Task Failure: Add Context

If Codex seems confused about the environment:

```bash
./skills/codex-manager/scripts/codex-task.sh "TASK: [Task]

Context:
- React 18 with TypeScript
- Using React Query for data fetching
- Functional components with hooks

Requirements:
- [Requirements]

Apply changes now."
```

### Task Failure: Break Down

If task is too complex, split into smaller tasks:

```bash
# Instead of one complex task, delegate multiple simple ones
./skills/codex-manager/scripts/codex-task.sh "TASK: Create User model

File: src/models/User.ts
Fields: id, email, name, createdAt

Apply now."

# Verify, then continue
./skills/codex-manager/scripts/codex-task.sh "TASK: Create User repository

File: src/repositories/UserRepository.ts
Operations: findById, create, update

Apply now."
```

## Complex Task Coordination

For large tasks spanning multiple files:

### 1. Map Dependencies

Understand the order of operations:
- Models first (no dependencies)
- Utilities second (depend on models)
- Components third (depend on utilities)
- Routes/Pages last (depend on components)

### 2. Incremental Delegation

Complete one layer at a time with verification gates:

```
Models → Verify → Utilities → Verify → Components → Verify → Integration
```

### 3. Integration Testing

After all tasks complete:

```bash
./skills/codex-manager/scripts/codex-task.sh "TEST: Run full verification

Commands:
- npm run lint
- npm test
- npm run build

Report any failures."
```

## Session State Management

<state_tracking_guidelines>
- Use git commits to track progress across sessions
- The plan file's checkboxes are the source of truth
- Read relevant files at session start to rebuild context
- Use plan-utils.sh status to quickly assess progress
</state_tracking_guidelines>

### Starting a New Session

```bash
# Check where we left off
./skills/codex-manager/scripts/plan-utils.sh status implementation_plan.md

# Review recent changes
git log --oneline -10
git diff HEAD~1

# Read plan for context
Read implementation_plan.md

# Continue from next incomplete task
./skills/codex-manager/scripts/plan-utils.sh next implementation_plan.md
```
