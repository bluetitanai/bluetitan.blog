#!/bin/bash
# Part of: Git Worktree + Azure Hybrid Development Setup
# Blog: https://yourblog.com/worktree-azure-hybrid-dev
#
# Lists all active worktrees and their status

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

JSON_OUTPUT=false
WORKTREES_DIR="${PROJECT_ROOT}/../${PROJECT_NAME:-MyApp}-worktrees"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --json)
            JSON_OUTPUT=true
            shift
            ;;
        --worktrees-dir)
            WORKTREES_DIR="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [--json]"
            echo ""
            echo "Options:"
            echo "  --json              Output in JSON format"
            echo "  --worktrees-dir     Directory containing worktrees"
            echo "                      Default: ../${PROJECT_NAME:-MyApp}-worktrees"
            exit 0
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            exit 1
            ;;
    esac
done

cd "$PROJECT_ROOT"

# Get git worktree list
WORKTREE_LIST=$(git worktree list --porcelain 2>/dev/null || echo "")

if $JSON_OUTPUT; then
    echo "{"
    echo '  "worktrees": ['
    FIRST=true
fi

# Check each slot
for SLOT in 1 2 3; do
    WORKTREE_PATH="${WORKTREES_DIR}/slot${SLOT}"
    UI_PORT=$((4200 + SLOT * 10))
    API_PORT=$((8000 + SLOT * 10))

    if [[ -d "$WORKTREE_PATH" ]]; then
        # Worktree exists
        BRANCH_NAME=""
        FEATURE_NAME=""
        PROFILE=""
        CREATED_AT=""

        # Read worktree info
        if [[ -f "$WORKTREE_PATH/.worktree-info" ]]; then
            source "$WORKTREE_PATH/.worktree-info"
        fi

        # Get profile from marker file
        if [[ -f "$WORKTREE_PATH/.worktree-profile" ]]; then
            PROFILE=$(cat "$WORKTREE_PATH/.worktree-profile")
        fi

        # Get current branch from git
        CURRENT_BRANCH=$(cd "$WORKTREE_PATH" && git branch --show-current 2>/dev/null || echo "unknown")

        # Check for uncommitted changes
        HAS_CHANGES=false
        if [[ -n $(cd "$WORKTREE_PATH" && git status --porcelain 2>/dev/null) ]]; then
            HAS_CHANGES=true
        fi

        # Check if Docker services are running (generic container name pattern)
        UI_RUNNING=false
        API_RUNNING=false
        if docker ps --format '{{.Names}}' 2>/dev/null | grep -q "ui.*slot${SLOT}\|slot${SLOT}.*ui"; then
            UI_RUNNING=true
        fi
        if docker ps --format '{{.Names}}' 2>/dev/null | grep -q "api.*slot${SLOT}\|slot${SLOT}.*api"; then
            API_RUNNING=true
        fi

        if $JSON_OUTPUT; then
            if ! $FIRST; then echo ","; fi
            FIRST=false
            cat <<EOF
    {
      "slot": $SLOT,
      "active": true,
      "path": "$WORKTREE_PATH",
      "branch": "$CURRENT_BRANCH",
      "feature": "$FEATURE_NAME",
      "profile": "$PROFILE",
      "ports": {"ui": $UI_PORT, "api": $API_PORT},
      "has_changes": $HAS_CHANGES,
      "services": {"ui_running": $UI_RUNNING, "api_running": $API_RUNNING}
    }
EOF
        else
            echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
            echo -e "  ${GREEN}Slot $SLOT${NC} - ${CYAN}ACTIVE${NC}"
            echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
            echo -e "  Feature:  ${GREEN}${FEATURE_NAME:-unknown}${NC}"
            echo -e "  Branch:   ${GREEN}${CURRENT_BRANCH}${NC}"
            echo -e "  Profile:  ${GREEN}${PROFILE:-unknown}${NC}"
            echo -e "  Path:     ${WORKTREE_PATH}"
            echo ""
            echo -e "  Ports:"
            echo -e "    UI:     http://localhost:${UI_PORT}"
            if [[ "$PROFILE" == "api-ui" || "$PROFILE" == "full-stack" ]]; then
                echo -e "    API:    http://localhost:${API_PORT}"
            fi
            echo ""
            echo -e "  Status:"
            if $HAS_CHANGES; then
                echo -e "    Changes: ${YELLOW}⚠ Uncommitted changes${NC}"
            else
                echo -e "    Changes: ${GREEN}✓ Clean${NC}"
            fi
            if $UI_RUNNING; then
                echo -e "    UI:      ${GREEN}● Running${NC}"
            else
                echo -e "    UI:      ${RED}○ Stopped${NC}"
            fi
            if [[ "$PROFILE" == "api-ui" || "$PROFILE" == "full-stack" ]]; then
                if $API_RUNNING; then
                    echo -e "    API:     ${GREEN}● Running${NC}"
                else
                    echo -e "    API:     ${RED}○ Stopped${NC}"
                fi
            fi
            echo ""
        fi
    else
        # Slot is available
        if $JSON_OUTPUT; then
            if ! $FIRST; then echo ","; fi
            FIRST=false
            cat <<EOF
    {
      "slot": $SLOT,
      "active": false,
      "ports": {"ui": $UI_PORT, "api": $API_PORT}
    }
EOF
        else
            echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
            echo -e "  ${YELLOW}Slot $SLOT${NC} - Available"
            echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
            echo -e "  Ports: UI ${UI_PORT}, API ${API_PORT}"
            echo ""
        fi
    fi
done

if $JSON_OUTPUT; then
    echo ""
    echo "  ]"
    echo "}"
else
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "  ${CYAN}Commands:${NC}"
    echo -e "    Create:  ${GREEN}./blog/scripts/setup-worktree.sh --name FEATURE --slot N${NC}"
    echo -e "    Remove:  ${GREEN}./blog/scripts/remove-worktree.sh --slot N${NC}"
    echo ""
fi
