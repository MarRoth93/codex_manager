# Command Templates

Prompt templates optimized for Codex CLI based on the Codex Prompting Guide principles.

<codex_prompting_principles>
- Less is more: Over-prompting degrades output quality
- Keep prompts minimal and task-focused
- Avoid verbosity, role-play, or meta instructions
- Do not request preambles or explanations unless needed
- Give clear tasks and let Codex use its tools autonomously
</codex_prompting_principles>

## Task Delegation Templates

### Standard Implementation

For implementing a feature or task from the plan:

```bash
./skills/codex-manager/scripts/codex-task.sh "TASK: [Task name]

Requirements:
- [Requirement 1]
- [Requirement 2]

Files: [file paths]

Apply changes now."
```

### Bug Fix

For correcting issues in existing code:

```bash
./skills/codex-manager/scripts/codex-task.sh "FIX: [Issue description]

File: [path]
Current: [what it does]
Expected: [what it should do]

Fix now."
```

### Refactoring

For improving code quality without changing behavior:

```bash
./skills/codex-manager/scripts/codex-task.sh "REFACTOR: [Component name]

File: [path]
Issues:
- [Issue 1]
- [Issue 2]

Improve quality. Keep behavior unchanged."
```

### Test Creation

For adding tests:

```bash
./skills/codex-manager/scripts/codex-task.sh "TEST: [Function/module name]

File: [path to code]
Framework: [jest/pytest/etc]
Coverage: [what to test]

Write tests now."
```

## Correction Templates

### Plan Deviation

When implementation doesn't match plan requirements:

```bash
./skills/codex-manager/scripts/codex-task.sh "FIX: Deviation from plan.

Plan requires: [requirement]
Implemented: [what was done]

Correct to match plan."
```

### Quality Issues

When code works but has quality problems:

```bash
./skills/codex-manager/scripts/codex-task.sh "IMPROVE: [File path]

Issues:
- [Quality issue 1]
- [Quality issue 2]

Refactor. Keep logic unchanged."
```

### Incomplete Implementation

When work is not finished:

```bash
./skills/codex-manager/scripts/codex-task.sh "COMPLETE: [Task name]

Missing:
- [Missing item 1]
- [Missing item 2]

Finish implementation."
```

## Plan Management

### Mark Task Complete

Use the plan utilities script for safe updates:

```bash
./skills/codex-manager/scripts/plan-utils.sh complete "Task Name" implementation_plan.md
```

### Check Progress

```bash
./skills/codex-manager/scripts/plan-utils.sh status implementation_plan.md
```

### Find Next Task

```bash
./skills/codex-manager/scripts/plan-utils.sh next implementation_plan.md
```

## Environment Validation

### Check Codex Availability

```bash
./skills/codex-manager/scripts/codex-task.sh --check
```

### Validate Plan File

```bash
./skills/codex-manager/scripts/plan-utils.sh validate implementation_plan.md
```

## Advanced Usage

### Custom Timeout

For long-running tasks (max 45 minutes):

```bash
./skills/codex-manager/scripts/codex-task.sh -t 20 "TASK: [Complex task]

[Details]

Apply changes now."
```

### Alternative Plan File

```bash
./skills/codex-manager/scripts/codex-task.sh -p custom_plan.md "TASK: [Task name]

[Details]

Apply changes now."
```

### Quiet Mode

Suppress non-essential output:

```bash
./skills/codex-manager/scripts/codex-task.sh -q "TASK: [Task]

Apply changes now."
```

## Template Best Practices

<template_guidelines>
1. Start with action verb: TASK, FIX, REFACTOR, TEST, IMPROVE, COMPLETE
2. Include specific file paths when known
3. List requirements as bullet points
4. End with clear action directive: "Apply changes now", "Fix now", etc.
5. Omit explanations of why - Codex doesn't need motivation
6. One task per delegation - avoid compound instructions
7. Trust Codex to use tools appropriately
</template_guidelines>
