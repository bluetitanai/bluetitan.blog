#!/bin/bash
# Part of: Git Worktree + Azure Hybrid Development Setup
# Blog: https://yourblog.com/worktree-azure-hybrid-dev
#
# This script is provided as-is for educational purposes.
# Customize AZURE_API_URL and branch naming for your environment.
#
# Original use case: Enable parallel development with multiple instances
# using minimal memory by offloading services to cloud infrastructure.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Configuration - CUSTOMIZE THESE FOR YOUR ENVIRONMENT
AZURE_API_URL="${AZURE_API_URL:-https://YOUR-API.azurewebsites.net}"
BRANCH_PREFIX="${BRANCH_PREFIX:-feature}"
BASE_BRANCH_DEFAULT="${BASE_BRANCH_DEFAULT:-main}"

# Default values
FEATURE_NAME=""
SLOT=""
PROFILE="ui-only"
BASE_BRANCH="$BASE_BRANCH_DEFAULT"
START_SERVICES=false
WORKTREES_DIR="${PROJECT_ROOT}/../${PROJECT_NAME:-MyApp}-worktrees"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --name|-n)
            FEATURE_NAME="$2"
            shift 2
            ;;
        --slot|-s)
            SLOT="$2"
            shift 2
            ;;
        --profile|-p)
            PROFILE="$2"
            shift 2
            ;;
        --base-branch|-b)
            BASE_BRANCH="$2"
            shift 2
            ;;
        --start)
            START_SERVICES=true
            shift
            ;;
        --worktrees-dir)
            WORKTREES_DIR="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 --name FEATURE --slot N [OPTIONS]"
            echo ""
            echo "Required:"
            echo "  --name, -n FEATURE    Feature name (used for branch: ${BRANCH_PREFIX}/FEATURE)"
            echo "  --slot, -s N          Slot number (1, 2, or 3)"
            echo ""
            echo "Options:"
            echo "  --profile, -p PROFILE  Service profile (ui-only, api-ui, full-stack)"
            echo "                         Default: ui-only"
            echo "  --base-branch, -b BR   Base branch to create from (default: $BASE_BRANCH_DEFAULT)"
            echo "  --start                Start Docker services after setup"
            echo "  --worktrees-dir DIR    Directory for worktrees"
            echo "                         Default: ../${PROJECT_NAME:-MyApp}-worktrees"
            echo ""
            echo "Profiles:"
            echo "  ui-only     - Local: UI only, Cloud: API + backend (~256MB)"
            echo "  api-ui      - Local: UI + API, Cloud: backend (~512MB)"
            echo "  full-stack  - Local: All services (~8GB+)"
            echo ""
            echo "Examples:"
            echo "  $0 --name auth-fix --slot 1"
            echo "  $0 --name new-feature --slot 2 --profile api-ui --start"
            echo "  $0 --name experiment --slot 3 --base-branch develop"
            echo ""
            echo "Configuration:"
            echo "  Set AZURE_API_URL environment variable for cloud API endpoint"
            echo "  Set BRANCH_PREFIX to customize branch naming (default: feature)"
            exit 0
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            exit 1
            ;;
    esac
done

# Validate required arguments
if [[ -z "$FEATURE_NAME" ]]; then
    echo -e "${RED}Error: --name is required${NC}" >&2
    exit 1
fi

if [[ -z "$SLOT" ]]; then
    echo -e "${RED}Error: --slot is required${NC}" >&2
    exit 1
fi

# Validate slot
if [[ ! "$SLOT" =~ ^[1-3]$ ]]; then
    echo -e "${RED}Error: Slot must be 1, 2, or 3${NC}" >&2
    exit 1
fi

# Validate profile
case "$PROFILE" in
    ui-only|api-ui|full-stack)
        ;;
    *)
        echo -e "${RED}Error: Invalid profile '$PROFILE'. Must be ui-only, api-ui, or full-stack.${NC}" >&2
        exit 1
        ;;
esac

# Check for placeholder configuration
if [[ "$AZURE_API_URL" == "https://YOUR-API.azurewebsites.net" ]]; then
    echo -e "${YELLOW}Warning: AZURE_API_URL is not configured${NC}"
    echo -e "${YELLOW}Set environment variable: export AZURE_API_URL=https://your-api.example.com${NC}"
    echo ""
fi

# Generate branch name
BRANCH_NAME="${BRANCH_PREFIX}/${FEATURE_NAME}"
WORKTREE_PATH="${WORKTREES_DIR}/slot${SLOT}"

echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}  Setting Up Worktree${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "  Feature:     ${GREEN}${FEATURE_NAME}${NC}"
echo -e "  Branch:      ${GREEN}${BRANCH_NAME}${NC}"
echo -e "  Slot:        ${GREEN}${SLOT}${NC}"
echo -e "  Profile:     ${GREEN}${PROFILE}${NC}"
echo -e "  Base Branch: ${GREEN}${BASE_BRANCH}${NC}"
echo -e "  Worktree:    ${GREEN}${WORKTREE_PATH}${NC}"
echo ""

# Check if worktree directory already exists
if [[ -d "$WORKTREE_PATH" ]]; then
    echo -e "${YELLOW}Warning: Worktree directory already exists at ${WORKTREE_PATH}${NC}"
    echo -e "${YELLOW}This slot may already be in use.${NC}"
    echo ""
    read -p "Do you want to remove it and create a new worktree? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Removing existing worktree...${NC}"
        cd "$PROJECT_ROOT"
        git worktree remove "$WORKTREE_PATH" --force 2>/dev/null || rm -rf "$WORKTREE_PATH"
    else
        echo -e "${RED}Aborted.${NC}"
        exit 1
    fi
fi

# Create worktrees directory if it doesn't exist
mkdir -p "$WORKTREES_DIR"

# Fetch latest from origin
echo -e "${BLUE}Fetching latest from origin...${NC}"
cd "$PROJECT_ROOT"
git fetch origin

# Check if branch already exists
if git show-ref --verify --quiet "refs/heads/${BRANCH_NAME}"; then
    echo -e "${YELLOW}Branch ${BRANCH_NAME} already exists locally${NC}"
    BRANCH_EXISTS=true
else
    BRANCH_EXISTS=false
fi

# Create the worktree
echo -e "${BLUE}Creating worktree...${NC}"
if $BRANCH_EXISTS; then
    # Use existing branch
    git worktree add "$WORKTREE_PATH" "$BRANCH_NAME"
else
    # Create new branch from base
    git worktree add -b "$BRANCH_NAME" "$WORKTREE_PATH" "origin/${BASE_BRANCH}"
fi

# Navigate to worktree
cd "$WORKTREE_PATH"

# Create .worktree-profile marker
echo "$PROFILE" > .worktree-profile

# Create .worktree-info file with metadata
cat > .worktree-info <<EOF
# Worktree Information
# Auto-generated by setup-worktree.sh

FEATURE_NAME=$FEATURE_NAME
BRANCH_NAME=$BRANCH_NAME
SLOT=$SLOT
PROFILE=$PROFILE
BASE_BRANCH=$BASE_BRANCH
CREATED_AT=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
MAIN_REPO=$PROJECT_ROOT
EOF

# Generate environment config
echo -e "${BLUE}Generating environment configuration...${NC}"
"$SCRIPT_DIR/generate-env-config.sh" --profile "$PROFILE" --slot "$SLOT" --output "$WORKTREE_PATH"

# Calculate ports
UI_PORT=$((4200 + SLOT * 10))
API_PORT=$((8000 + SLOT * 10))

echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  Worktree Created Successfully!${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "  ${BLUE}Worktree Location:${NC}"
echo -e "    $WORKTREE_PATH"
echo ""
echo -e "  ${BLUE}Git Branch:${NC}"
echo -e "    $BRANCH_NAME"
echo ""
echo -e "  ${BLUE}Ports:${NC}"
echo -e "    UI:  http://localhost:${UI_PORT}"
if [[ "$PROFILE" == "api-ui" || "$PROFILE" == "full-stack" ]]; then
    echo -e "    API: http://localhost:${API_PORT}"
fi
echo ""
echo -e "  ${BLUE}Next Steps:${NC}"
echo ""
echo -e "    1. Open a new terminal in the worktree:"
echo -e "       ${GREEN}cd $WORKTREE_PATH${NC}"
echo ""
echo -e "    2. Start your development environment"
echo ""
echo -e "    3. Start services with Docker Compose:"
if [[ "$PROFILE" == "ui-only" ]]; then
    echo -e "       ${GREEN}docker compose --profile slot${SLOT} up -d${NC}"
else
    echo -e "       ${GREEN}docker compose --profile slot${SLOT}-api up -d${NC}"
fi
echo ""
echo -e "    4. When done, remove the worktree:"
echo -e "       ${GREEN}git worktree remove $WORKTREE_PATH${NC}"
echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"

# Optionally start services
if $START_SERVICES; then
    echo ""
    echo -e "${BLUE}Starting Docker services...${NC}"
    cd "$PROJECT_ROOT"  # Docker compose needs to run from main repo
    if [[ "$PROFILE" == "ui-only" ]]; then
        docker compose --profile "slot${SLOT}" up -d
    else
        docker compose --profile "slot${SLOT}-api" up -d
    fi
    echo -e "${GREEN}Services started!${NC}"
fi
