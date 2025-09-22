#!/usr/bin/env bash
set -euo pipefail

# 🔥 Smart Auto Commit & Push Script for Flutter Projects
# Generates meaningful commit messages based on actual file changes

INTERVAL_SECONDS=${INTERVAL_SECONDS:-60}

cleanup() {
  echo -e "\n🛑 Stopping smart auto-commit script..."
  exit 0
}

trap cleanup SIGINT SIGTERM

current_branch() {
  git rev-parse --abbrev-ref HEAD
}

ensure_repo_ok() {
  # Abort if in the middle of a merge/rebase
  if [ -f .git/MERGE_HEAD ] || [ -f .git/REBASE_HEAD ]; then
    echo "⚠️ Repository in MERGE/REBASE state. Skipping this cycle."
    return 1
  fi
  return 0
}

generate_commit_message() {
  local message=""
  local changed_files
  changed_files=$(git diff --cached --name-only || true)

  # If nothing staged, try to stage summary fallback
  if [ -z "$changed_files" ]; then
    echo "chore: update"
    return 0
  fi

  if echo "$changed_files" | grep -qE "pubspec.yaml|pubspec.lock"; then
    message+="chore(deps): update Flutter dependencies"
  elif echo "$changed_files" | grep -qE "^lib/.*\\.dart$"; then
    if echo "$changed_files" | grep -qE "^lib/(ui|screens|widgets)/"; then
      message+="feat(ui): improve UI components"
    elif echo "$changed_files" | grep -qE "^lib/models/"; then
      message+="feat(models): update data models"
    elif echo "$changed_files" | grep -qE "^lib/services/"; then
      message+="feat(services): update services"
    elif echo "$changed_files" | grep -qE "^lib/(utils|helpers)/"; then
      message+="chore(utils): update utility functions"
    else
      message+="feat: update Dart logic"
    fi
  elif echo "$changed_files" | grep -qE "^assets/images/"; then
    message+="chore(assets): update images"
  elif echo "$changed_files" | grep -qE "^assets/fonts/"; then
    message+="chore(assets): update fonts"
  elif echo "$changed_files" | grep -qE "^assets/"; then
    message+="chore(assets): update assets"
  elif echo "$changed_files" | grep -qE "^test/"; then
    message+="test: add or update test cases"
  elif echo "$changed_files" | grep -qE "^(l10n/|arb/)"; then
    message+="chore(l10n): update localization files"
  elif echo "$changed_files" | grep -qE "^android/"; then
    message+="chore(android): update Android configs"
  elif echo "$changed_files" | grep -qE "^ios/"; then
    message+="chore(ios): update iOS configs"
  elif echo "$changed_files" | grep -qE "\.md$"; then
    message+="docs: update documentation"
  else
    message+="chore: general updates"
  fi

  local file_count
  file_count=$(echo "$changed_files" | sed '/^$/d' | wc -l | tr -d ' ')
  if [ "$file_count" -gt 1 ]; then
    message+=" ($file_count files)"
  fi

  echo "$message"
}

echo "🚀 Starting Smart Auto-Commit Script for Flutter"
echo "ℹ️ Press Ctrl+C to stop anytime"
echo "Initial git status:"
git status -s || true

while true; do
  if ! ensure_repo_ok; then
    sleep "$INTERVAL_SECONDS"; continue
  fi

  if [ -n "$(git status --porcelain)" ]; then
    echo -e "\n📌 $(date +'%Y-%m-%d %H:%M:%S') - Changes detected"
    echo "📦 Staging changes..."
    git add -A

    # Skip commit if nothing was staged (e.g., .gitignore-only changes)
    if [ -z "$(git diff --cached --name-only)" ]; then
      echo "ℹ️ No staged changes after add. Skipping commit."
      sleep "$INTERVAL_SECONDS"; continue
    fi

    commit_msg=$(generate_commit_message)
    echo "📝 Committing with message: $commit_msg"
    git commit -m "$commit_msg" || { echo "⚠️ Nothing to commit"; sleep "$INTERVAL_SECONDS"; continue; }

    BRANCH=$(current_branch)
    echo "🌍 Pushing changes to origin/$BRANCH ..."
    if git remote get-url origin >/dev/null 2>&1; then
      if git push origin "$BRANCH"; then
        echo "✅ Successfully pushed changes"
      else
        echo "⚠️ Push failed. Attempting fallback to auto branch (protected branch or rule violation)."
        AUTO_BRANCH_PREFIX=${AUTO_BRANCH_PREFIX:-auto}
        TS=$(date +'%Y%m%d-%H%M%S')
        AUTO_BRANCH="$AUTO_BRANCH_PREFIX/$BRANCH-$TS"
        # Create a branch at current HEAD without switching
        git branch "$AUTO_BRANCH" HEAD || true
        echo "📤 Pushing to origin/$AUTO_BRANCH ..."
        if git push -u origin "$AUTO_BRANCH"; then
          echo "✅ Pushed to origin/$AUTO_BRANCH"
          if command -v gh >/dev/null 2>&1; then
            echo "🔀 Creating pull request to $BRANCH ..."
            gh pr create -B "$BRANCH" -H "$AUTO_BRANCH" -t "Auto updates ($TS)" -b "Automated updates pushed to $AUTO_BRANCH due to protection on $BRANCH." || true
          else
            echo "ℹ️ Install GitHub CLI (gh) to auto-open PRs, or open one manually from $AUTO_BRANCH -> $BRANCH."
          fi
        else
          echo "❌ Fallback push to $AUTO_BRANCH also failed. Will retry in $INTERVAL_SECONDS seconds..."
        fi
      fi
    else
      echo "⚠️ No 'origin' remote set. Skipping push."
    fi
  else
    echo -n "."
  fi

  sleep "$INTERVAL_SECONDS"
done
