---
name: Bug report
about: Create a report to help us improve
title: '[BUG] '
labels: bug
assignees: ''
---

## Describe the bug
A clear and concise description of what the bug is.

## To Reproduce
Steps to reproduce the behavior:
1. Run command: `./scripts/...`
2. With arguments: `...`
3. See error: `...`

## Expected behavior
A clear and concise description of what you expected to happen.

## Actual behavior
What actually happened (include error messages, unexpected output, etc.)

## Environment
- OS: [e.g., Ubuntu 22.04, macOS 14.0, Windows WSL2]
- Shell: [e.g., bash 5.1, zsh 5.8]
- Git version: [e.g., 2.40.0]
- Docker version: [e.g., 24.0.5]

## Configuration
```bash
# Relevant environment variables (redact sensitive info)
echo $AZURE_API_URL
echo $BRANCH_PREFIX
echo $BASE_BRANCH_DEFAULT
```

## Script output
```bash
# Paste the full command and output
$ ./scripts/setup-worktree.sh --name test --slot 1
...
```

## Additional context
Add any other context about the problem here (screenshots, logs, etc.)
