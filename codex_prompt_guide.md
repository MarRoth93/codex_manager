# Prompting Guide for GPT-5.2-Codex (and GPT-5.1-Codex Variants)

This guide explains how to prompt **GPT-5.2-Codex**, **GPT-5.1-Codex**, and **GPT-5.1-Codex-Mini** effectively for agentic, real-world software engineering tasks using the **Responses API**.

**Bottom line:** GPT-5-Codex models are *not* drop-in replacements for GPT-5. Prompting must be simpler, tighter, and more deliberate.

---

## When to Use GPT-5-Codex

Use GPT-5-Codex **only** for agentic and interactive coding workflows, such as:

- Feature implementation
- Debugging and refactoring
- Code review
- Test writing
- Repo-scale changes
- Long-running engineering tasks with tool use

Do **not** use it for:
- General chat
- Creative writing
- Non-coding reasoning tasks

---

## Core Principle: Less Is More

GPT-5-Codex is trained for software engineering. Many instructions you used to spell out are already internalized.

**Over-prompting degrades output quality.**

### What this means in practice
- Start with a *minimal* system/developer prompt
- Add guidance only when absolutely necessary
- Avoid verbosity, role-play, or meta instructions
- Do not request preambles or explanations unless needed

---

## Key Model Constraints

- ❌ **Not a drop-in replacement for GPT-5**
- ✅ **Responses API only**
- ❌ **No `verbosity` parameter**
- ❌ **Does not emit preambles**
- ✅ **Optimized for tool-driven coding agents**

If you prompt for preambles, the model may stop early.

---

## Recommended Prompt Structure

### Minimal Developer Prompt (Baseline)

Use this as your starting point:

```text
You are Codex, based on GPT-5. You are running as a coding agent on the user's machine.
````

Only add constraints if the task truly requires them.

---

## Tooling Guidance

### Tools to Provide

Keep tools minimal:

* `shell` (terminal execution)
* `apply_patch` (file edits)

Avoid:

* Large tool descriptions
* Redundant explanations
* Unused tools

### Shell Tool Rules

* Prefer `["bash", "-lc"]`
* Always set `workdir`
* Prefer `rg` / `rg --files` for search
* Avoid `cd` unless necessary

---

## File Editing Best Practices

* Default to **ASCII**
* Add **minimal, high-value comments only**
* Never revert unrelated user changes
* If unexpected changes appear → **STOP and ask**

Use `apply_patch` for all edits to match training distribution.

---

## Planning Behavior

* Skip planning for simple tasks (≈ easiest 25%)
* No single-step plans
* If you plan, update it after completing sub-tasks
* You do **not** need to prompt for planning — it is built-in

---

## Adaptive Reasoning (No Prompting Needed)

GPT-5-Codex automatically adjusts:

* Fast for simple questions
* Deep and tool-driven for complex tasks

Do **not** prompt:

* “Think harder”
* “Be concise”
* “Reason step by step”

---

## Sandbox, Permissions, and Approvals

If not specified, assume:

* `sandbox_mode`: workspace-write
* `network_access`: enabled
* `approval_policy`: on-failure

### Request Escalation When Needed

Examples:

* Writing outside workspace
* Network access (e.g. installing packages)
* GUI apps
* Destructive commands (`rm`, `git reset`)

Always include:

* `with_escalated_permissions: true`
* One-sentence justification

---

## Code Review Mode

When the user asks for a **review**:

* Lead with **findings**, not summaries
* Order issues by severity
* Include file + line references
* Explicitly state if no issues are found
* Mention residual risks or test gaps

---

## Output Style Rules

* Plain text (CLI renders styling)
* Concise, factual, collaborative tone
* Structure only when it improves scanability
* Do not dump large files — reference paths
* Offer next steps briefly, if natural

### File References

* Use inline code for paths
* Include start line (1-based)
* One path per reference
* No URLs or line ranges

Example:

```
src/server/api.ts:42
```

---

## Frontend Steering (Optional)

Only include this if relevant to the repo or task:

```text
Frontend Guidance:
Framework: React + TypeScript
Styling: Tailwind CSS
Components: shadcn/ui
Icons: lucide-react
Animation: Framer Motion
Charts: Recharts
Fonts: Inter, Geist, IBM Plex Sans
```

Keep it short.

---

## Anti-Prompting Checklist

You usually **do NOT need** to prompt for:

* Reasoning style
* Planning
* Code quality
* Testing philosophy
* Aesthetic defaults
* Explanatory preambles

If you feel the urge to add instructions — first try removing them.

---

## Recommended Model Choice

* ✅ **GPT-5.2-Codex** (default, best overall)
* ✅ **GPT-5.1-Codex / Mini** (same prompts, lighter workloads)

Keep the **same harness and prompts** across Codex variants.

---

## Final Advice

Treat GPT-5-Codex like a senior engineer:

* Give it a clear task
* Don’t micromanage
* Let it use tools
* Intervene only when necessary

Minimal input. Maximum leverage.


