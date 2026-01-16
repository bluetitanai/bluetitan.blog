#!/bin/bash
# Part of: Git Worktree + Azure Hybrid Development Setup
# Blog: https://yourblog.com/worktree-azure-hybrid-dev
#
# Removes a git worktree and cleans up associated resources

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Configuration
BASE_BRANCH_DEFAULT="${BASE_BRANCH_DEFAULT:-main}"

# Default values
SLOT=""
KEEP_BRANCH=false
STOP_SERVICES=false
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
        --slot|-s)
            SLOT="$2"
            shift 2
            ;;
        --keep-branch)
            KEEP_BRANCH=true
            shift
            ;;
        --stop-services)
            STOP_SERVICES=true
            shift
            ;;
        --worktrees-dir)
            WORKTREES_DIR="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 --slot N [OPTIONS]"
            echo ""
            echo "Required:"
            echo "  --slot, -s N       Slot number (1, 2, or 3)"
            echo ""
            echo "Options:"
            echo "  --keep-branch      Don't delete the git branch"
            echo "  --stop-services    Stop Docker services for this slot"
            echo "  --worktrees-dir    Directory containing worktrees"
            echo "                     Default: ../${PROJECT_NAME:-MyApp}-worktrees"
            echo ""
            echo "Examples:"
            echo "  $0 --slot 1"
            echo "  $0 --slot 2 --keep-branch"
            echo "  $0 --slot 3 --stop-services"
            exit 0
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            exit 1
            ;;
    esac
done

# Validate required arguments
if [[ -z "$SLOT" ]]; then
    echo -e "${RED}Error: --slot is required${NC}" >&2
    exit 1
fi

# Validate slot
if [[ ! "$SLOT" =~ ^[1-3]$ ]]; then
    echo -e "${RED}Error: Slot must be 1, 2, or 3${NC}" >&2
    exit 1
fi

WORKTREE_PATH="${WORKTREES_DIR}/slot${SLOT}"

# Check if worktree exists
if [[ ! -d "$WORKTREE_PATH" ]]; then
    echo -e "${RED}Error: No worktree found at ${WORKTREE_PATH}${NC}" >&2
    exit 1
fi

# Read worktree info
BRANCH_NAME=""
if [[ -f "$WORKTREE_PATH/.worktree-info" ]]; then
    source "$WORKTREE_PATH/.worktree-info"
fi

echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}  Removing Worktree${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "  Slot:      ${YELLOW}${SLOT}${NC}"
echo -e "  Path:      ${YELLOW}${WORKTREE_PATH}${NC}"
if [[ -n "$BRANCH_NAME" ]]; then
    echo -e "  Branch:    ${YELLOW}${BRANCH_NAME}${NC}"
fi
echo ""

# Stop services if requested
if $STOP_SERVICES; then
    echo -e "${BLUE}Stopping Docker services for slot ${SLOT}...${NC}"
    cd "$PROJECT_ROOT"
    docker compose --profile "slot${SLOT}" down 2>/dev/null || true
    docker compose --profile "slot${SLOT}-api" down 2>/dev/null || true
    echo -e "${GREEN}Services stopped.${NC}"
    echo ""
fi

# Check for uncommitted changes
cd "$WORKTREE_PATH"
if [[ -n $(git status --porcelain) ]]; then
    echo -e "${YELLOW}Warning: Worktree has uncommitted changes:${NC}"
    git status --short
    echo ""
    read -p "Are you sure you want to remove it? Changes will be lost. (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${RED}Aborted.${NC}"
        exit 1
    fi
fi

# Remove worktree
echo -e "${BLUE}Removing worktree...${NC}"
cd "$PROJECT_ROOT"
git worktree remove "$WORKTREE_PATH" --force

# Delete branch if not keeping
if [[ -n "$BRANCH_NAME" ]] && ! $KEEP_BRANCH; then
    echo -e "${BLUE}Deleting branch ${BRANCH_NAME}...${NC}"
    # Check if branch is merged
    if git branch --merged "$BASE_BRANCH_DEFAULT" | grep -q "$BRANCH_NAME"; then
        git branch -d "$BRANCH_NAME" 2>/dev/null || true
        echo -e "${GREEN}Branch deleted (was merged).${NC}"
    else
        echo -e "${YELLOW}Branch ${BRANCH_NAME} is not merged to $BASE_BRANCH_DEFAULT.${NC}"
        read -p "Force delete anyway? (y/N) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            git branch -D "$BRANCH_NAME" 2>/dev/null || true
            echo -e "${GREEN}Branch force deleted.${NC}"
        else
            echo -e "${YELLOW}Branch kept.${NC}"
        fi
    fi
fi

# Clean up env files (generic pattern)
echo -e "${BLUE}Cleaning up environment files...${NC}"
find "$PROJECT_ROOT" -name ".env.slot${SLOT}" -type f -delete 2>/dev/null || true

echo ""
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  Worktree Removed Successfully!${NC}"
echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "  Slot ${SLOT} is now available for a new feature."
echo ""
