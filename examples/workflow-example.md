# Complete Workflow Example

This example demonstrates a realistic multi-feature development scenario using git worktrees and hybrid cloud architecture.

## Scenario

You're a full-stack developer working on three features simultaneously:

1. **Feature A**: UI redesign (frontend only)
2. **Feature B**: New API endpoint (backend + frontend)
3. **Feature C**: Quick bugfix (frontend only)

**Goal**: Work on all three without branch switching or running 24GB of services locally.

## Setup

### Step 1: Configure Environment

```bash
# Add to ~/.bashrc or ~/.zshrc
export AZURE_API_URL="https://api.mycompany.com"
export BRANCH_PREFIX="feature"
export BASE_BRANCH_DEFAULT="main"
export PROJECT_NAME="MyApp"

export AUTH_CLIENT_ID="abc123..."
export AUTH_AUTHORITY="https://login.mycompany.com"
export AUTH_SCOPES="openid profile email api"

# Reload shell
source ~/.bashrc
```

### Step 2: Verify Configuration

```bash
# Test with dry-run
cd ~/Projects/MyApp
./blog/scripts/setup-worktree.sh --name test --slot 1 --profile ui-only

# Should show:
# - Branch: feature/test
# - Worktree: ~/Projects/MyApp-worktrees/slot1
# - Ports: UI 4210, API (cloud)
```

## Feature A: UI Redesign

**Profile**: `ui-only` (frontend connects to cloud API)

### Create Worktree

```bash
cd ~/Projects/MyApp

./blog/scripts/setup-worktree.sh \
  --name ui-redesign \
  --slot 1 \
  --profile ui-only \
  --start
```

**Output:**
```
═══════════════════════════════════════════════════════════
  Setting Up Worktree
═══════════════════════════════════════════════════════════

  Feature:     ui-redesign
  Branch:      feature/ui-redesign
  Slot:        1
  Profile:     ui-only
  Base Branch: main
  Worktree:    /home/user/Projects/MyApp-worktrees/slot1

Fetching latest from origin...
Creating worktree...
Generating environment configuration...

═══════════════════════════════════════════════════════════
  Worktree Created Successfully!
═══════════════════════════════════════════════════════════

  Worktree Location:
    /home/user/Projects/MyApp-worktrees/slot1

  Git Branch:
    feature/ui-redesign

  Ports:
    UI:  http://localhost:4210

  Next Steps:

    1. Open a new terminal in the worktree:
       cd /home/user/Projects/MyApp-worktrees/slot1

    2. Start your development environment

    3. Start services with Docker Compose:
       docker compose --profile slot1 up -d

    4. When done, remove the worktree:
       git worktree remove /home/user/Projects/MyApp-worktrees/slot1

═══════════════════════════════════════════════════════════
```

### Start Development

```bash
# Open new terminal
cd ~/Projects/MyApp-worktrees/slot1

# Verify service configuration
../../MyApp/blog/scripts/detect-service-source.sh
```

**Output:**
```
═══════════════════════════════════════════════════════════
  Service Configuration
═══════════════════════════════════════════════════════════
  Slot:     1
  Profile:  ui-only
  Memory:   ~256MB

  Ports:
    UI:     4210

  Services:
    UI:      🟢 LOCAL
    API:     ☁️  CLOUD → https://api.mycompany.com
    Backend: ☁️  CLOUD
═══════════════════════════════════════════════════════════
```

### Work on Feature

```bash
# Make changes
vim ui/src/components/Dashboard.tsx

# Test at http://localhost:4210
# (automatically connects to cloud API)

# Commit when ready
git add .
git commit -m "Redesign dashboard layout"
git push -u origin feature/ui-redesign
```

## Feature B: New API Endpoint

**Profile**: `api-ui` (local API + UI, backend in cloud)

### Create Second Worktree

```bash
cd ~/Projects/MyApp

./blog/scripts/setup-worktree.sh \
  --name api-user-search \
  --slot 2 \
  --profile api-ui \
  --start
```

**Output:**
```
  Feature:     api-user-search
  Branch:      feature/api-user-search
  Slot:        2
  Profile:     api-ui

  Ports:
    UI:  http://localhost:4220
    API: http://localhost:8020
```

### Start Development

```bash
# Open another terminal
cd ~/Projects/MyApp-worktrees/slot2

# Work on API
vim api/routes/users.py

# Work on UI
vim ui/src/services/UserService.ts

# Test at:
# - Frontend: http://localhost:4220
# - API: http://localhost:8020/api/v1/users/search

# Commit
git add .
git commit -m "Add user search API endpoint"
git push -u origin feature/api-user-search
```

## Feature C: Quick Bugfix

**Profile**: `ui-only` (fastest to start)

### Create Third Worktree

```bash
cd ~/Projects/MyApp

./blog/scripts/setup-worktree.sh \
  --name fix-button-alignment \
  --slot 3 \
  --profile ui-only \
  --start
```

### Fix and Ship

```bash
# Open third terminal
cd ~/Projects/MyApp-worktrees/slot3

# Quick fix
vim ui/src/components/Button.css

# Test at http://localhost:4230

# Commit and push
git add .
git commit -m "Fix button alignment on mobile"
git push -u origin feature/fix-button-alignment

# Create PR immediately
gh pr create --base main --title "Fix: Button alignment on mobile" --body "Quick CSS fix"
```

## Checking Status

### List All Worktrees

```bash
cd ~/Projects/MyApp
./blog/scripts/list-worktrees.sh
```

**Output:**
```
═══════════════════════════════════════════════════════════
  Slot 1 - ACTIVE
═══════════════════════════════════════════════════════════
  Feature:  ui-redesign
  Branch:   feature/ui-redesign
  Profile:  ui-only
  Path:     /home/user/Projects/MyApp-worktrees/slot1

  Ports:
    UI:     http://localhost:4210

  Status:
    Changes: ✓ Clean
    UI:      ● Running

═══════════════════════════════════════════════════════════
  Slot 2 - ACTIVE
═══════════════════════════════════════════════════════════
  Feature:  api-user-search
  Branch:   feature/api-user-search
  Profile:  api-ui
  Path:     /home/user/Projects/MyApp-worktrees/slot2

  Ports:
    UI:     http://localhost:4220
    API:    http://localhost:8020

  Status:
    Changes: ⚠ Uncommitted changes
    UI:      ● Running
    API:     ● Running

═══════════════════════════════════════════════════════════
  Slot 3 - ACTIVE
═══════════════════════════════════════════════════════════
  Feature:  fix-button-alignment
  Branch:   feature/fix-button-alignment
  Profile:  ui-only
  Path:     /home/user/Projects/MyApp-worktrees/slot3

  Ports:
    UI:     http://localhost:4230

  Status:
    Changes: ✓ Clean
    UI:      ● Running

═══════════════════════════════════════════════════════════

  Commands:
    Create:  ./blog/scripts/setup-worktree.sh --name FEATURE --slot N
    Remove:  ./blog/scripts/remove-worktree.sh --slot N

```

## Cleanup

### After PR Merged (Feature C)

```bash
# Bugfix was merged, clean up slot 3
./blog/scripts/remove-worktree.sh --slot 3 --stop-services
```

**Output:**
```
═══════════════════════════════════════════════════════════
  Removing Worktree
═══════════════════════════════════════════════════════════
  Slot:      3
  Path:      /home/user/Projects/MyApp-worktrees/slot3
  Branch:    feature/fix-button-alignment

Stopping Docker services for slot 3...
Services stopped.

Removing worktree...
Deleting branch feature/fix-button-alignment...
Branch deleted (was merged).

Cleaning up environment files...

═══════════════════════════════════════════════════════════
  Worktree Removed Successfully!
═══════════════════════════════════════════════════════════

  Slot 3 is now available for a new feature.
```

### Keep Working on Features A & B

```bash
# Slot 1 (Feature A) - still active
cd ~/Projects/MyApp-worktrees/slot1
# Continue UI work...

# Slot 2 (Feature B) - still active
cd ~/Projects/MyApp-worktrees/slot2
# Continue API work...

# Slot 3 - now available for next feature
./blog/scripts/setup-worktree.sh --name next-feature --slot 3
```

## Memory Usage Summary

**This Workflow:**
- Slot 1 (ui-only): ~256MB
- Slot 2 (api-ui): ~512MB
- Slot 3 (ui-only): ~256MB
- **Total**: ~1GB for 3 parallel features

**Traditional Approach (3 full stacks):**
- Instance 1: 8GB
- Instance 2: 8GB
- Instance 3: 8GB
- **Total**: 24GB

**Savings: 96% less memory usage**

## Key Takeaways

1. **Choose the right profile**: ui-only for most frontend work
2. **Use api-ui sparingly**: Only when you need to test API changes
3. **Quick bugfixes are fastest**: Spin up ui-only, fix, ship, tear down
4. **Parallel work is seamless**: No branch switching, no conflicts
5. **Clean up merged features**: Free up slots for new work

## Advanced: Team Collaboration

Multiple developers can use the same approach:

**Developer 1:**
```bash
# Working on authentication
./blog/scripts/setup-worktree.sh --name auth-refactor --slot 1 --profile api-ui
```

**Developer 2:**
```bash
# Working on dashboard
./blog/scripts/setup-worktree.sh --name dashboard-widgets --slot 1 --profile ui-only
```

Both use slot 1 because they're on **different machines**. The slot number is local to each developer's machine.

## Troubleshooting

### "Port 4210 already in use"

```bash
# Check what's using it
lsof -i :4210

# Kill the process or use a different slot
./blog/scripts/setup-worktree.sh --name my-feature --slot 2
```

### "Branch feature/my-feature already exists"

```bash
# Use existing branch
./blog/scripts/setup-worktree.sh --name my-feature --slot 1

# Or delete and recreate
git branch -D feature/my-feature
./blog/scripts/setup-worktree.sh --name my-feature --slot 1
```

### "Cannot connect to API"

Check your cloud API URL:

```bash
echo $AZURE_API_URL
# Should show: https://api.mycompany.com

# Test connectivity
curl $AZURE_API_URL/health
```

## Next Steps

- Integrate with your IDE (VS Code, JetBrains)
- Add shell aliases for faster workflow
- Customize profiles for your stack
- Add more slots (4, 5, 6...) if needed
- Automate PR creation after worktree cleanup
