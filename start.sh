#!/usr/bin/env bash
# Make 40 empty commits, pushing after each one.
# Usage: ./push40.sh [count]
set -euo pipefail

COUNT="${1:-40}"

die() { echo "Error: $*" >&2; exit 1; }

[[ "$COUNT" =~ ^[1-9][0-9]*$ ]] || die "count must be a positive number"
[[ "$(git rev-parse --is-inside-work-tree 2>/dev/null)" == "true" ]] || die "not inside a Git repository"
branch=$(git symbolic-ref --quiet --short HEAD) || die "detached HEAD, check out a branch first"
git diff --cached --quiet || die "you have staged changes, commit or unstage them first"

# Use the branch's upstream remote if set, otherwise origin
remote=$(git config "branch.$branch.remote" || echo origin)
git remote get-url "$remote" >/dev/null 2>&1 || die "remote '$remote' not found"

for ((i = 1; i <= COUNT; i++)); do
    git commit --quiet --allow-empty -m "Automated push $i/$COUNT"
    git push --quiet -u "$remote" "$branch" || die "push $i failed, stopping"
    echo "Pushed $i/$COUNT"
done

echo "Done: $COUNT pushes to $remote/$branch"
