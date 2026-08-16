#!/usr/bin/env bash
set -eu

repo_root=$(cd "$(dirname "$0")/.." && pwd)
aliases="$repo_root/git/aliases.gitconfig"
failures=0

check_alias() {
  name="$1"
  if git config -f "$aliases" --get "alias.$name" >/dev/null; then
    echo "ok alias.$name"
  else
    echo "FAIL missing alias.$name"
    failures=$((failures + 1))
  fi
}

check_alias st
check_alias lg
check_alias unstage
check_alias push-safe

if git config -f "$aliases" --get alias.push-safe | grep -q 'git-force-guard.sh'; then
  echo "ok push-safe points at guard"
else
  echo "FAIL push-safe does not point at guard"
  failures=$((failures + 1))
fi

if git config -f "$repo_root/.gitconfig" --get include.path | grep -q 'git/aliases.gitconfig'; then
  echo "ok include path"
else
  echo "FAIL include path"
  failures=$((failures + 1))
fi

if [ "$failures" -ne 0 ]; then
  echo "$failures alias checks failed"
  exit 1
fi

echo "all alias checks passed"
