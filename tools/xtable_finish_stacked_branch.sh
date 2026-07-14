#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
  cat <<USAGE
Usage: bash tools/xtable_finish_stacked_branch.sh <completed-branch> [next-branch]

This script tags the completed branch state, merges it into master, tags the
merged master state, pushes master and both tags, and optionally creates the
next branch from updated master.
USAGE
  exit 1
fi

featureBranch="$1"
newBranch="${2:-}"
completeTag="${featureBranch}-complete"
mergedTag="${featureBranch}-merged-to-master"
tagMessage="Complete xtable Stage 2 characterisation tests

- Add exact-output characterisation tests for core print.xtable rendering
- Preserve current behaviour before later internal refactoring
- Keep the existing script-style test workflow and avoid production-code changes"

if [[ -n "$(git status --porcelain)" ]]; then
  echo "Working tree is not clean. Commit or stash changes before running this script."
  git status --short
  exit 1
fi

git fetch origin --prune

git checkout "${featureBranch}"
git pull --ff-only origin "${featureBranch}"
git push origin "${featureBranch}"

if ! git rev-parse "${completeTag}" >/dev/null 2>&1; then
  if git ls-remote --exit-code --tags origin "refs/tags/${completeTag}" >/dev/null 2>&1; then
    git fetch origin "refs/tags/${completeTag}:refs/tags/${completeTag}"
  else
    git tag -a "${completeTag}" -m "${tagMessage}"
  fi
fi

git checkout master
git pull --ff-only origin master
git merge --no-ff "${featureBranch}"

if ! git rev-parse "${mergedTag}" >/dev/null 2>&1; then
  if git ls-remote --exit-code --tags origin "refs/tags/${mergedTag}" >/dev/null 2>&1; then
    git fetch origin "refs/tags/${mergedTag}:refs/tags/${mergedTag}"
  else
    git tag -a "${mergedTag}" -m "${tagMessage}"
  fi
fi

git push origin "${featureBranch}"
git push origin master
git push origin "${completeTag}"
git push origin "${mergedTag}"

if [[ -n "${newBranch}" ]]; then
  git checkout -b "${newBranch}"
  git push -u origin "${newBranch}"
fi
