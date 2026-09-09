# git-alias-pack

Curated git aliases with a small force-push guard. The pack is split into an include file and a wrapper that rejects unsafe force pushes to protected branches.

```sh
git config --global include.path "$PWD/.gitconfig"
```

The guard permits `--force-with-lease` and blocks `--force` or `-f` for `main` and `master` unless `GIT_FORCE_GUARD_ALLOW=1` is set.

Run checks:

```sh
bash tests/test_aliases.sh
bash tests/test_force_guard.sh
```
