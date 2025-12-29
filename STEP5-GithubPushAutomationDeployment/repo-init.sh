#!/bin/bash

# Exit on any error
set -e

# Check for required argument
if [ -z "$1" ]; then
  echo "Usage: $0 <repo-name>"
  exit 1
fi

REPO_NAME="$1"
GH_USER="$2"

mkdir "./repos" 2>/dev/null || true
CLONE_DIR="./repos/$REPO_NAME"

echo "🚀 Creating private GitHub repo: $REPO_NAME"

# Step 1: Create the private repo without any files
gh repo create "$REPO_NAME" --private --confirm

# Step 2: Clone it locally and init master branch
git clone "https://github.com/${GH_USER}/${REPO_NAME}.git" "$CLONE_DIR"
cd "$CLONE_DIR"

echo "📁 Initializing 'master' branch and adding README"
git checkout -b master
echo "# ${REPO_NAME}" > README.md
git add README.md
git commit -m "Initial commit on master"
git push -u origin master

# Step 3: Set 'master' as the default branch
echo "🔧 Setting 'master' as the default branch on GitHub"
gh api -X PATCH "repos/${GH_USER}/${REPO_NAME}" -f default_branch='master'

# Step 4: Cleanup
cd ..
rm -rf repos
echo "✅ Repo '$REPO_NAME' initialized with 'master' and cleaned up locally."
