# Git Worktree + Azure Hybrid Development

A lightweight approach to parallel feature development using git worktrees and hybrid cloud architecture. Run 3-4 development instances simultaneously with minimal local memory (256MB-512MB per instance) by offloading heavy services to cloud infrastructure.

## 🎯 The Problem

Traditional parallel development approaches:
- **Separate clones**: Wastes disk space, requires separate setups
- **Branch switching**: Loses IDE state, requires rebuilds
- **Full local stack**: 8GB+ per instance = unsustainable for multiple features

**Result**: Most developers work sequentially, context-switching between features.

## ✨ The Solution

**Git Worktrees + Service Profiles + Cloud Offloading**

- **Git worktrees**: Multiple working directories, one repository
- **Service profiles**: Choose local vs cloud services per instance
- **Port isolation**: Each worktree gets unique ports (4210, 4220, 4230)
- **Memory efficiency**: 256MB (ui-only) to 8GB (full-stack)

## 📊 Memory Comparison

| Profile | Local Services | Cloud Services | Memory | Best For |
|---------|----------------|----------------|--------|----------|
| **ui-only** | UI | API + Backend | ~256MB | UI/frontend work |
| **api-ui** | UI + API | Backend | ~512MB | API development |
| **full-stack** | All | None | ~8GB+ | Offline, backend work |

## 🚀 Quick Start

### Prerequisites

- Git 2.5+ (for worktree support)
- Docker and Docker Compose
- Cloud API endpoint (Azure, AWS, or similar)
- Bash shell (Linux, macOS, WSL on Windows)

### Configuration

Set environment variables for your environment:

```bash
# Azure API endpoint (or your cloud provider)
export AZURE_API_URL="https://your-api.example.com"

# Branch naming convention (default: feature)
export BRANCH_PREFIX="feature"

# Base branch for new worktrees (default: main)
export BASE_BRANCH_DEFAULT="main"

# Project name for worktree directory (default: MyApp)
export PROJECT_NAME="YourProject"

# Authentication (customize for your IdP)
export AUTH_CLIENT_ID="your-client-id"
export AUTH_AUTHORITY="https://your-auth-provider.com"
export AUTH_SCOPES="openid profile email"
```

Add to your `.bashrc` or `.zshrc` for persistence.

### Installation

1. Clone or copy the scripts to your project:

```bash
mkdir -p blog/scripts
# Copy scripts from this repository
```

2. Make scripts executable:

```bash
chmod +x blog/scripts/*.sh
```

3. Customize Docker Compose profiles (see [Docker Setup](#docker-compose-setup) below)

## 📖 Usage

### Create a Worktree

```bash
# Basic usage (ui-only profile, connects to cloud API)
./blog/scripts/setup-worktree.sh --name my-feature --slot 1

# API development (local API + UI)
./blog/scripts/setup-worktree.sh --name api-refactor --slot 2 --profile api-ui

# Full stack (all services local)
./blog/scripts/setup-worktree.sh --name backend-work --slot 3 --profile full-stack

# Auto-start services
./blog/scripts/setup-worktree.sh --name quick-fix --slot 1 --start
```

**Options:**
- `--name FEATURE`: Feature name (becomes `feature/FEATURE` branch)
- `--slot N`: Slot number (1, 2, or 3)
- `--profile PROFILE`: Service profile (ui-only, api-ui, full-stack)
- `--base-branch BRANCH`: Base branch to create from (default: main)
- `--start`: Auto-start Docker services
- `--worktrees-dir DIR`: Custom worktree directory

### List Worktrees

```bash
# Human-readable output
./blog/scripts/list-worktrees.sh

# JSON output for tooling
./blog/scripts/list-worktrees.sh --json
```

**Shows:**
- Active worktrees per slot (1-3)
- Branch, feature name, profile
- Port assignments (UI, API)
- Service status (running/stopped)
- Uncommitted changes

### Check Service Configuration

```bash
# Detect service sources (local vs cloud)
cd ../YourProject-worktrees/slot1
../../YourProject/blog/scripts/detect-service-source.sh

# JSON output
./blog/scripts/detect-service-source.sh --json
```

### Remove a Worktree

```bash
# Basic removal (deletes branch if merged)
./blog/scripts/remove-worktree.sh --slot 1

# Keep the branch
./blog/scripts/remove-worktree.sh --slot 2 --keep-branch

# Stop services and remove
./blog/scripts/remove-worktree.sh --slot 3 --stop-services
```

## 🐳 Docker Compose Setup

Configure Docker Compose to support slot-based profiles. Add to your `docker-compose.yml`:

```yaml
services:
  # Slot 1 - UI only
  ui-slot1:
    build: ./ui
    profiles: ["slot1"]
    ports:
      - "4210:4201"  # External:Internal
    environment:
      - ENV_FILE=/app/.env.slot1
    volumes:
      - ./ui/.env.slot1:/app/.env.slot1

  # Slot 1 - API (for api-ui profile)
  api-slot1:
    build: ./api
    profiles: ["slot1-api"]
    ports:
      - "8010:8000"
    environment:
      - ENV_FILE=/app/.env.slot1

  # Repeat for slot2 (ports 4220, 8020) and slot3 (ports 4230, 8030)
```

**Start services:**

```bash
# UI-only profile
docker compose --profile slot1 up -d

# API + UI profile
docker compose --profile slot1-api up -d

# Stop services
docker compose --profile slot1 down
```

## 🏗️ Architecture

```
Main Repository
├── blog/scripts/          # These scripts
├── ui/                    # UI service
├── api/                   # API service
└── docker-compose.yml

Worktrees Directory (../YourProject-worktrees/)
├── slot1/                 # Worktree 1
│   ├── .worktree-info     # Metadata (feature, branch, slot, profile)
│   ├── .worktree-profile  # Profile marker (ui-only, api-ui, full-stack)
│   ├── ui/.env.slot1      # UI environment config
│   └── [source code]      # Your code on feature branch
├── slot2/                 # Worktree 2
└── slot3/                 # Worktree 3
```

## 🔧 Customization

### Branch Naming

Change the branch prefix:

```bash
export BRANCH_PREFIX="dev"  # Results in: dev/my-feature
```

### Port Allocation

Ports are calculated as: `BASE_PORT + (SLOT * 10)`

Default base ports:
- UI: 4200 (slot1=4210, slot2=4220, slot3=4230)
- API: 8000 (slot1=8010, slot2=8020, slot3=8030)

To change, modify the scripts:

```bash
# In setup-worktree.sh, list-worktrees.sh, etc.
UI_PORT=$((YOUR_BASE_PORT + SLOT * 10))
API_PORT=$((YOUR_BASE_PORT + SLOT * 10))
```

### Service Profiles

Define your own profiles in `detect-service-source.sh` and `generate-env-config.sh`:

```bash
case "$PROFILE" in
    ui-only)
        # Customize what runs locally vs cloud
        ;;
    api-ui)
        ;;
    custom-profile)
        # Add your own profile
        ;;
esac
```

### Environment Templates

Customize `.env` generation in `generate-env-config.sh`:

```bash
# Add your own environment variables
UI_ENV_CONTENT="
# Your custom config
MY_SERVICE_URL=...
MY_API_KEY=...
"
```

## 📝 Complete Workflow Example

See [examples/workflow-example.md](examples/workflow-example.md) for a step-by-step walkthrough.

## 🎓 How It Works

### Git Worktrees

Git worktrees create additional working directories linked to the same repository. Each worktree:
- Has its own branch checked out
- Shares the same `.git` directory (saves space)
- Allows independent work without branch switching

```bash
# Main repo on 'main' branch
cd ~/Projects/MyApp

# Create worktree on 'feature/auth' branch
git worktree add ../MyApp-worktrees/slot1 -b feature/auth

# Now you have two working directories:
# ~/Projects/MyApp           -> main branch
# ~/Projects/MyApp-worktrees/slot1 -> feature/auth branch
```

### Service Profiles

Each worktree can run a different service profile:

- **Slot 1** (ui-only): UI connects to cloud API → 256MB memory
- **Slot 2** (api-ui): UI + API local, backend in cloud → 512MB
- **Slot 3** (full-stack): All services local → 8GB+

This allows:
- **Parallel work**: Different developers, different features
- **Resource optimization**: Use cloud for heavy services
- **Flexibility**: Choose profile based on task

### Port Isolation

Each slot gets unique ports to prevent conflicts:

| Slot | UI Port | API Port |
|------|---------|----------|
| 1 | 4210 | 8010 |
| 2 | 4220 | 8020 |
| 3 | 4230 | 8030 |

## ❓ Troubleshooting

### "Branch already exists"

If the branch exists locally, the script will use it:

```bash
# Force create from fresh base branch
git branch -D feature/my-feature
./blog/scripts/setup-worktree.sh --name my-feature --slot 1
```

### "Slot already in use"

Remove the existing worktree first:

```bash
./blog/scripts/remove-worktree.sh --slot 1
```

### Environment Variables Not Set

Add to your shell profile:

```bash
# ~/.bashrc or ~/.zshrc
export AZURE_API_URL="https://your-api.example.com"
export AUTH_CLIENT_ID="your-client-id"
export AUTH_AUTHORITY="https://your-auth-provider.com"
```

Then reload:

```bash
source ~/.bashrc
```

### Docker Services Not Starting

Check Docker Compose profiles:

```bash
# List all profiles
docker compose config --profiles

# Verify slot1 profile exists
docker compose --profile slot1 config
```

### Ports Already in Use

Check what's using the port:

```bash
# Linux/macOS
lsof -i :4210

# Windows
netstat -ano | findstr :4210
```

Then stop the conflicting service or use a different slot.

## 🤝 Contributing

These scripts are provided as educational examples. Feel free to adapt them to your needs:

1. Fork and customize for your stack
2. Add support for additional service profiles
3. Integrate with your CI/CD pipeline
4. Extend for 4+ parallel worktrees

## 📜 License

MIT License - use freely in your projects.

## 🔗 Resources

- [Git Worktree Documentation](https://git-scm.com/docs/git-worktree)
- [Docker Compose Profiles](https://docs.docker.com/compose/profiles/)
- [Original Blog Post](https://yourblog.com/worktree-azure-hybrid-dev)

## 💡 Tips

1. **Start with ui-only**: Most frontend work doesn't need local API
2. **Use api-ui for API dev**: Only run API locally when needed
3. **Reserve full-stack**: For backend or offline work only
4. **Clean up regularly**: Remove merged worktrees to free disk space
5. **Automate with aliases**: Add shell aliases for common commands

```bash
# Add to ~/.bashrc or ~/.zshrc
alias wt-create='./blog/scripts/setup-worktree.sh'
alias wt-list='./blog/scripts/list-worktrees.sh'
alias wt-remove='./blog/scripts/remove-worktree.sh'
alias wt-detect='./blog/scripts/detect-service-source.sh'
```

## 📊 Results

**Before (Sequential Development):**
- One feature at a time
- 8GB memory per instance
- Context switching overhead
- Branch switching friction

**After (Parallel with Worktrees + Cloud):**
- 3-4 features simultaneously
- 256MB-512MB per instance (ui-only, api-ui)
- No context switching
- No branch conflicts
- Total: 768MB-1.5GB for 3 instances vs 24GB for 3 full stacks

**Memory savings: ~95%**
