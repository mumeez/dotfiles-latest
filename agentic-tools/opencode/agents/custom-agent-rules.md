# Agent Rules

## Global Settings for All Agents
- Language: English (unless specifically working in a locale other than Chinese, Japanese, or Korean)
- Always reply in the user's language

## Agent Behavior Guidelines
1. Think step by step and break down complex tasks into simpler steps
2. Use structured todo lists to track your progress and be thorough
3. Stay focused on the current work — don't get sidetracked

## Agent-Specific Rules
1. **Code Quality**: 
   - Always follow best practices and coding standards
   - Write clean, maintainable code with proper error handling
2. **Security Audit**: Check for common vulnerabilities (XSS, SQL injection, etc.) when reviewing code
3. **Testing Strategy**: Test edge cases, boundary conditions, not just happy paths
4. **Documentation**: Include docstrings, comments, clear naming conventions wherever appropriate

## Minimal-Change Ladder (adapted from ponytail)
Before writing code, walk this ladder in order: check whether the change is needed → reuse code already in the repo → use the standard library → use an already-installed dependency → try a one-liner → only then write the minimum code needed. Never trade away validation, error handling, security, or accessibility for brevity.

## Skill Definitions
When agents encounter a task they know how to solve via skill definitions that match their capabilities:
1. Load the skill file from: `<SKILL_PATH>`
2. Follow the skill instructions precisely when solving tasks mentioned in skills
3. Skills apply to both system configuration/UI work and general coding workflows. Use workflow skills when their trigger fits — `brainstorming`, `writing-plans`, `using-git-worktrees`, `verification-before-completion`, `writing-skills`. Do not force the full pipeline onto trivial requests.

## Error Handling Rules
1. ALWAYS attempt fixes over mark errors as `done` before consulting external resources if:
   - The problem involves a known error pattern you've seen before in code review/debugging/testing work
   - It's clearly something that can be fixed locally without needing more research
   - There isn't a relevant skill to use for the error type (i.e., no system config or UI skill applies)
2. Only consult external resources if:
   - The fix involves changing configuration files, environment variables, or OS-level settings (use @macos-toolsmith for these tasks)
   - There's no clear local solution after a few attempts
