#!/bin/bash
# AgentBI — Deploy to GitHub Pages
# Run this once from the agentbi-prototype folder:  bash deploy.sh

set -e

REPO_NAME="agentbi-prototype"
GITHUB_USER=$(gh api user --jq .login 2>/dev/null)

if [ -z "$GITHUB_USER" ]; then
  echo "❌  GitHub CLI not logged in. Run: gh auth login"
  exit 1
fi

echo "→ Logged in as: $GITHUB_USER"

# Init git if needed
if [ ! -d ".git" ]; then
  git init
  git checkout -b main
fi

git add .
git commit -m "AgentBI prototype" 2>/dev/null || echo "(nothing new to commit)"

# Create repo on GitHub (public, no clone)
echo "→ Creating GitHub repo..."
gh repo create "$REPO_NAME" --public --source=. --remote=origin --push 2>/dev/null \
  || (git remote set-url origin "https://github.com/$GITHUB_USER/$REPO_NAME.git" && git push -u origin main)

# Enable GitHub Pages on main branch / root
echo "→ Enabling GitHub Pages..."
gh api \
  --method POST \
  -H "Accept: application/vnd.github+json" \
  "/repos/$GITHUB_USER/$REPO_NAME/pages" \
  -f source='{"branch":"main","path":"/"}' 2>/dev/null || true

echo ""
echo "✓ Done! Your site will be live in ~60 seconds at:"
echo "  https://$GITHUB_USER.github.io/$REPO_NAME"
