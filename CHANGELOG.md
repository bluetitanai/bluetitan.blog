# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-01-15

### Added
- Initial release of worktree + Azure hybrid development scripts
- `setup-worktree.sh` - Create git worktrees with service profiles
- `list-worktrees.sh` - Show status of all active worktrees
- `remove-worktree.sh` - Safely clean up worktrees
- `detect-service-source.sh` - Detect local vs cloud service configuration
- `generate-env-config.sh` - Generate environment configuration files
- Three service profiles: ui-only (~256MB), api-ui (~512MB), full-stack (~8GB)
- Comprehensive documentation and usage examples
- Complete workflow example for multi-feature development
- Docker Compose integration guide
- Configuration via environment variables
- Input validation and error handling
- Dry-run mode for testing
- JSON output mode for tooling integration
- MIT License

### Documentation
- README.md with complete setup and usage guide
- examples/workflow-example.md with step-by-step walkthrough
- CONTRIBUTING.md with contribution guidelines
- GitHub issue templates (bug report, feature request)
- Pull request template
- This CHANGELOG

## [Unreleased]

### Planned
- Support for additional cloud providers (AWS, GCP)
- IDE integration guides (VS Code, JetBrains)
- CI/CD pipeline examples
- Additional service profiles
- Shell completion scripts
- Automated testing

---

**Legend:**
- `Added` - New features
- `Changed` - Changes in existing functionality
- `Deprecated` - Soon-to-be removed features
- `Removed` - Removed features
- `Fixed` - Bug fixes
- `Security` - Security improvements
