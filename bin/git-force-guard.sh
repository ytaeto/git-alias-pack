#!/usr/bin/env bash
set -u

usage() {
  cat <<'EOF'
Usage: git-force-guard.sh [git push options] <remote> [<refspec>...]

Blocks --force and -f pushes to protected branches. --force-with-lease is
allowed because it refuses to overwrite unseen remote work.
EOF
}

positional=()
parse_options=1
for arg in "$@"; do
  if [ "$parse_options" -eq 1 ]; then
    case "$arg" in
      --)
        parse_options=0
        continue
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      -f|--force)
        is_force=1
        continue
        ;;
      -*)
        continue
        ;;
    esac
  fi
  positional+=("$arg")
done

is_force=${is_force:-0}

if [ "${#positional[@]}" -eq 0 ]; then
  usage >&2
  exit 2
fi

targets=("${positional[@]:1}")

if [ "${#targets[@]}" -eq 0 ]; then
  current=$(git symbolic-ref --quiet --short HEAD 2>/dev/null || true)
  if [ -n "$current" ]; then
    targets=("$current")
  fi
fi

protected="${GIT_FORCE_GUARD_PROTECTED:-main master}"
read -r -a protected_list <<< "$protected"

is_protected() {
  branch="$1"
  for name in "${protected_list[@]}"; do
    if [ "$branch" = "$name" ]; then
      return 0
    fi
  done
  return 1
}

run_push() {
  if [ "${GIT_FORCE_GUARD_DRY_RUN:-0}" = "1" ]; then
    printf '%s' 'git push'
    for arg in "$@"; do
      printf ' %s' "$arg"
    done
    echo
    return 0
  fi
  exec git push "$@"
}

if [ "$is_force" -eq 0 ]; then
  run_push "$@"
fi

for target in "${targets[@]}"; do
  branch="$target"
  case "$branch" in
    +*)
      branch="${branch#+}"
      ;;
  esac
  case "$branch" in
    *:*)
      branch="${branch##*:}"
      ;;
  esac
  branch="${branch#refs/heads/}"
  if [ -z "$branch" ]; then
    continue
  fi
  if ! is_protected "$branch"; then
    continue
  fi
  if [ "${GIT_FORCE_GUARD_ALLOW:-0}" = "1" ]; then
    echo "git-force-guard: allowing force push to $branch because GIT_FORCE_GUARD_ALLOW=1" >&2
    continue
  fi
  echo "git-force-guard: refusing force push to protected branch $branch" >&2
  echo "Use --force-with-lease, or set GIT_FORCE_GUARD_ALLOW=1 for a deliberate override." >&2
  exit 1
done

run_push "$@"
