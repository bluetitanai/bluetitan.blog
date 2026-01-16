#!/bin/bash
# Part of: Git Worktree + Azure Hybrid Development Setup
# Blog: https://yourblog.com/worktree-azure-hybrid-dev
#
# Detects service sources based on current worktree profile and slot
#
# Outputs which services are local vs cloud for the current configuration.
# Used by other scripts to determine environment configuration.

set -e

# Configuration - CUSTOMIZE FOR YOUR ENVIRONMENT
AZURE_API_URL="${AZURE_API_URL:-https://YOUR-API.azurewebsites.net}"

# Default values
SLOT=""
PROFILE=""
JSON_OUTPUT=false

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --slot)
            SLOT="$2"
            shift 2
            ;;
        --profile)
            PROFILE="$2"
            shift 2
            ;;
        --json)
            JSON_OUTPUT=true
            shift
            ;;
        -h|--help)
            echo "Usage: $0 [--json] [--slot N] [--profile PROFILE]"
            echo ""
            echo "Options:"
            echo "  --slot N       Slot number (1, 2, or 3)"
            echo "  --profile P    Profile name (ui-only, api-ui, full-stack)"
            echo "  --json         Output in JSON format"
            echo ""
            echo "Profiles:"
            echo "  ui-only     - Local: UI only, Cloud: API + backend (~256MB)"
            echo "  api-ui      - Local: UI + API, Cloud: backend (~512MB)"
            echo "  full-stack  - Local: All services (~8GB+)"
            echo ""
            echo "Configuration:"
            echo "  Set AZURE_API_URL environment variable for cloud API endpoint"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Try to detect slot from environment or worktree path
if [[ -z "$SLOT" ]]; then
    if [[ -n "$WORKTREE_SLOT" ]]; then
        SLOT="$WORKTREE_SLOT"
    elif [[ "$PWD" =~ worktrees/slot([0-9]+) ]]; then
        SLOT="${BASH_REMATCH[1]}"
    fi
fi

# Try to detect profile from environment or .worktree-profile file
if [[ -z "$PROFILE" ]]; then
    if [[ -n "$WORKTREE_PROFILE" ]]; then
        PROFILE="$WORKTREE_PROFILE"
    elif [[ -f ".worktree-profile" ]]; then
        PROFILE=$(cat .worktree-profile)
    fi
fi

# Default to ui-only if not specified
PROFILE="${PROFILE:-ui-only}"

# Validate profile
case "$PROFILE" in
    ui-only|api-ui|full-stack)
        ;;
    *)
        echo "Error: Invalid profile '$PROFILE'. Must be ui-only, api-ui, or full-stack." >&2
        exit 1
        ;;
esac

# Calculate ports based on slot
if [[ -n "$SLOT" ]]; then
    UI_PORT=$((4200 + SLOT * 10))    # 4210, 4220, 4230
    API_PORT=$((8000 + SLOT * 10))   # 8010, 8020, 8030
else
    UI_PORT=4201   # Default UI port
    API_PORT=8000  # Default API port
fi

# Determine service sources based on profile
case "$PROFILE" in
    ui-only)
        UI_LOCAL=true
        API_LOCAL=false
        BACKEND_LOCAL=false
        API_URL="$AZURE_API_URL"
        ;;
    api-ui)
        UI_LOCAL=true
        API_LOCAL=true
        BACKEND_LOCAL=false
        API_URL="http://localhost:$API_PORT"
        ;;
    full-stack)
        UI_LOCAL=true
        API_LOCAL=true
        BACKEND_LOCAL=true
        API_URL="http://localhost:$API_PORT"
        ;;
esac

# Estimate memory usage
case "$PROFILE" in
    ui-only)
        MEMORY_MB=256
        ;;
    api-ui)
        MEMORY_MB=512
        ;;
    full-stack)
        MEMORY_MB=8192
        ;;
esac

# Output results
if $JSON_OUTPUT; then
    cat <<EOF
{
  "slot": ${SLOT:-null},
  "profile": "$PROFILE",
  "ports": {
    "ui": $UI_PORT,
    "api": $API_PORT
  },
  "services": {
    "ui": {"local": $UI_LOCAL},
    "api": {"local": $API_LOCAL, "url": "$API_URL"},
    "backend": {"local": $BACKEND_LOCAL}
  },
  "memory_mb": $MEMORY_MB
}
EOF
else
    echo "═══════════════════════════════════════════════════════════"
    echo "  Service Configuration"
    echo "═══════════════════════════════════════════════════════════"
    if [[ -n "$SLOT" ]]; then
        echo "  Slot:     $SLOT"
    fi
    echo "  Profile:  $PROFILE"
    echo "  Memory:   ~${MEMORY_MB}MB"
    echo ""
    echo "  Ports:"
    echo "    UI:     $UI_PORT"
    if $API_LOCAL; then
        echo "    API:    $API_PORT"
    fi
    echo ""
    echo "  Services:"
    echo "    UI:      $(if $UI_LOCAL; then echo '🟢 LOCAL'; else echo '☁️  CLOUD'; fi)"
    echo "    API:     $(if $API_LOCAL; then echo '🟢 LOCAL'; else echo '☁️  CLOUD → '$API_URL; fi)"
    echo "    Backend: $(if $BACKEND_LOCAL; then echo '🟢 LOCAL'; else echo '☁️  CLOUD'; fi)"
    echo "═══════════════════════════════════════════════════════════"
fi
