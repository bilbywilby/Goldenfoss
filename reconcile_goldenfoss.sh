#!/usr/bin/env bash
set -euo pipefail

TARGET_REPO="https://github.com/bilbywilby/Goldenfoss.git"
STAGE_DIR="$HOME/goldenfoss-staging"
LOG_DIR="$HOME/.audit_logs"
TS=$(date +"%Y%m%d_%H%M%S")

echo "🚀 [1/4] Initializing Staging Directory..."
mkdir -p "$STAGE_DIR" "$LOG_DIR"
cd "$STAGE_DIR"

if [ ! -d ".git" ]; then
    git init -b main
    git remote add origin "$TARGET_REPO"
else
    git remote set-url origin "$TARGET_REPO"
fi

echo "🔒 [2/4] Enforcing Strict Security Exclusions (.gitignore)..."
cat << 'GITIGNORE_EOF' > .gitignore
.env
.env.*
*.log
*.tgz
*.tar.gz
*.xml
github_deploy/
.git-credentials
.pypirc
.npmrc
__pycache__/
node_modules/
GITIGNORE_EOF

echo "📤 [3/4] Preparing Safe Commit Payload..."
git add -A

if git diff --cached --quiet; then
    echo "ℹ️ No new uncommitted changes found in staging."
else
    git commit -m "feat(fortress): reconcile home workspace into Goldenfoss repository [$TS]"
    echo "🚀 [4/4] Pushing to Remote Origin..."
    git push -u origin main
fi

echo "✅ Reconciliation and Push Complete!"
