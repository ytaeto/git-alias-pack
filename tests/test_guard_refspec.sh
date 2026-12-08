#!/usr/bin/env bash
set -u

repo_root=$(cd "$(dirname "$0")/.." && pwd)
guard="$repo_root/bin/git-force-guard.sh"
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
failures=0

run_check() {
  expected="$1"
  shift
  if "$@" >"$tmpdir/out" 2>"$tmpdir/err"; then
    actual=0
  else
    actual=$?
  fi
  if [ "$actual" -ne "$expected" ]; then
    echo "FAIL expected $expected got $actual for $*"
    failures=$((failures + 1))
    return
  fi
  echo "ok $*"
}

run_check 1 env GIT_FORCE_GUARD_DRY_RUN=1 "$guard" origin +main --force
run_check 1 env GIT_FORCE_GUARD_DRY_RUN=1 "$guard" origin :main --force
run_check 0 env GIT_FORCE_GUARD_DRY_RUN=1 "$guard" origin +feature/topic --force

if [ "$failures" -ne 0 ]; then
  echo "$failures refspec checks failed"
  exit 1
fi

echo "all refspec checks passed"
