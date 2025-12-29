# Anti-Patterns

Common issues to watch for during validation and how to address them.

## 1. Plan Deviation

**Symptoms:**
- Implementation differs from plan specifications
- Features added that weren't requested
- Steps skipped or done out of order

**Detection:**
```bash
# Compare plan requirements to implementation
Read implementation_plan.md
Read src/implemented/file.ts
```

**Resolution:**
```bash
./skills/codex-manager/scripts/codex-task.sh "FIX: Deviation from plan

Plan specifies: [requirement]
Implementation: [what was done]

Correct to match plan exactly."
```

## 2. Scope Creep

**Symptoms:**
- Implementing future tasks while working on current one
- Adding "nice to have" features not in plan
- Modifying files outside current task scope

**Detection:**
```bash
# Check which files changed
git diff --name-only

# Verify against plan scope
Read implementation_plan.md
```

**Resolution:**
```bash
./skills/codex-manager/scripts/codex-task.sh "FIX: Scope exceeded

This task is only: [current task]
Revert changes to: [out of scope files]

Stay within task scope."
```

## 3. Incomplete Work

**Symptoms:**
- TODO comments left in code
- Partial implementations (function shells without logic)
- Missing error handling that was specified
- Unexported functions or missing imports

**Detection:**
```bash
# Find TODOs
grep -rn "TODO\|FIXME\|XXX" src/

# Check for empty blocks
grep -rn "{}" src/

# Verify exports
Read src/index.ts
```

**Resolution:**
```bash
./skills/codex-manager/scripts/codex-task.sh "COMPLETE: [Task]

Missing:
- [TODO 1]
- [TODO 2]

Finish all items. No TODOs allowed."
```

## 4. Over-Engineering

**Symptoms:**
- Unnecessary abstractions (factories, strategies for simple logic)
- Creating utils/helpers for code used once
- Adding configuration options not requested
- Premature optimization

**Detection:**
```bash
# Check for complex patterns
grep -rE "Factory|Builder|Strategy|Singleton" src/

# Check for utility sprawl
find src/ -name "*util*" -o -name "*helper*"

# Compare change size to request
git diff --stat
```

**Resolution:**
```bash
./skills/codex-manager/scripts/codex-task.sh "SIMPLIFY: [File]

Remove:
- [Unnecessary abstraction]
- [Over-engineered pattern]

Keep it simple. Implement exactly what was requested."
```

## 5. Copy-Paste Artifacts

**Symptoms:**
- Duplicated code blocks with slight variations
- Inconsistent naming (mixed camelCase/snake_case)
- Leftover placeholder text (foo, bar, example)
- Wrong variable names from templates

**Detection:**
```bash
# Find placeholders
grep -rnE "foo|bar|example|test123|placeholder" src/

# Check naming consistency in diff
git diff
```

**Resolution:**
```bash
./skills/codex-manager/scripts/codex-task.sh "FIX: Copy-paste artifacts

Issues:
- [Placeholder found]
- [Naming inconsistency]

Clean up. Ensure naming consistency."
```

## 6. Security Issues

**Symptoms:**
- Hardcoded secrets (API keys, passwords)
- Missing input validation
- SQL/command injection vulnerabilities
- Sensitive data in logs or error messages

**Detection:**
```bash
# Find potential secrets
grep -rnEi "password|secret|key|token|api_key" src/

# Find dangerous calls
grep -rnE "eval\(|exec\(|system\(" src/

# Check for direct interpolation in queries
grep -rn "\${" src/
```

**Resolution:**
```bash
./skills/codex-manager/scripts/codex-task.sh "FIX: Security issue

Problem: [Issue description]

Required:
- Move secrets to environment variables
- Add input validation
- Use parameterized queries

Apply security fixes."
```

## 7. Zombie Completion

**Symptoms:**
- Task marked complete but tests fail
- Interface implemented but logic missing
- "Done" claimed but requirements not met

**Detection:**
```bash
# Run tests
npm test

# Verify implementation
Read src/feature/file.ts
```

**Prevention:**
Never mark tasks complete without verification. Use the validation checklist:
- [ ] Requirements from plan implemented
- [ ] Tests pass
- [ ] No TODOs remaining
- [ ] Code review passed

## 8. Missing Integration

**Symptoms:**
- New code not connected to existing system
- Exports missing from index files
- Routes not registered
- Components not imported where needed

**Detection:**
```bash
# Check exports
Read src/index.ts

# Verify imports in consuming code
grep -rn "import.*NewFeature" src/
```

**Resolution:**
```bash
./skills/codex-manager/scripts/codex-task.sh "FIX: Missing integration

Component: [new component]

Missing:
- Export from index
- Import in [consuming file]
- Registration in [router/config]

Complete integration."
```

## Quick Validation Commands

```bash
# All-in-one quality check
npm run lint && npm test && npm run build

# Find incomplete work
grep -rnE "TODO|FIXME|XXX|HACK" src/

# Find potential security issues
grep -rnEi "password|secret|key|token" src/ | grep -v ".test."

# Check file change scope
git diff --name-only

# Verify no placeholder code
grep -rnE "foo|bar|placeholder|example" src/
```

## Validation Workflow

After every Codex task completion:

1. **Read the output** - Check modified files
2. **Run linter** - Catch syntax and style issues
3. **Run tests** - Verify functionality
4. **Check scope** - Ensure only expected files changed
5. **Review quality** - Look for anti-patterns above
6. **Verify plan match** - Does it meet requirements?

Only after all checks pass: mark task complete.
