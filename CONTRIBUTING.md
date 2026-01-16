# Contributing to Worktree Azure Hybrid Development

Thank you for your interest in contributing! This project aims to help developers work more efficiently using git worktrees and hybrid cloud architecture.

## How to Contribute

### Reporting Issues

If you find a bug or have a feature request:

1. Check if the issue already exists in [Issues](../../issues)
2. If not, create a new issue with:
   - Clear title and description
   - Steps to reproduce (for bugs)
   - Expected vs actual behavior
   - Your environment (OS, shell, Git version, Docker version)

### Suggesting Enhancements

We welcome suggestions for:
- New service profiles
- Additional cloud providers (AWS, GCP, etc.)
- Script improvements
- Documentation improvements
- IDE integrations

### Pull Requests

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/my-enhancement`)
3. Make your changes
4. Test your changes:
   ```bash
   # Test help output
   ./scripts/setup-worktree.sh --help

   # Test with dry-run
   ./scripts/generate-env-config.sh --profile ui-only --slot 1 --dry-run

   # Test validation
   ./scripts/setup-worktree.sh --name test --slot 5  # Should error
   ```
5. Update documentation if needed
6. Commit your changes (`git commit -m 'Add feature: description'`)
7. Push to your fork (`git push origin feature/my-enhancement`)
8. Open a Pull Request

## Development Guidelines

### Shell Scripts

- Use `#!/bin/bash` shebang
- Set `set -e` for error handling
- Validate all required arguments
- Use colored output for readability:
  - Red (`$RED`) for errors
  - Green (`$GREEN`) for success
  - Yellow (`$YELLOW`) for warnings
  - Blue (`$BLUE`) for info
- Add `--help` flag to all scripts
- Include clear error messages

### Documentation

- Keep README.md up to date
- Add examples for new features
- Use clear, concise language
- Include troubleshooting tips

### Testing

Before submitting a PR, test:
- Help output (`--help` flag)
- Input validation (invalid slots, profiles, etc.)
- Dry-run mode (where applicable)
- Error handling (missing arguments, invalid paths)
- Clean exit codes

### Code Style

- Use 4-space indentation
- Keep lines under 100 characters where practical
- Use descriptive variable names
- Add comments for complex logic
- Follow existing patterns in the codebase

## Adding New Features

### New Service Profiles

To add a profile (e.g., `database-only`):

1. Update `detect-service-source.sh`:
   ```bash
   case "$PROFILE" in
       # ... existing profiles ...
       database-only)
           UI_LOCAL=false
           API_LOCAL=false
           DATABASE_LOCAL=true
           # ... configuration ...
           ;;
   esac
   ```

2. Update `generate-env-config.sh`:
   ```bash
   case "$PROFILE" in
       # ... existing profiles ...
       database-only)
           # Generate appropriate .env content
           ;;
   esac
   ```

3. Update documentation in README.md
4. Add examples to `examples/workflow-example.md`

### New Cloud Providers

To support AWS, GCP, or other providers:

1. Add environment variable (e.g., `AWS_API_URL`, `GCP_API_URL`)
2. Update scripts to handle the new variable
3. Add documentation for configuration
4. Add examples

## Documentation

### README Structure

- Quick Start (minimal steps to get running)
- Detailed Setup (configuration, customization)
- Usage (command examples)
- Troubleshooting
- Advanced topics

### Examples

Show real-world scenarios:
- Multi-feature development
- Team collaboration
- CI/CD integration
- IDE setup

## Questions?

- Open a [Discussion](../../discussions) for questions
- Check existing [Issues](../../issues) for common problems
- See [docs/](docs/) for internal development docs

## Code of Conduct

Be respectful and constructive. We're all here to learn and improve our development workflows.

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
