# Changelog

All notable changes to cpbase are documented here.

## [3.0.0] — 2026-03-08

### Changed
- **Renamed** from `cleancp` → `cpbase`
- **New strategy**: uses `git ls-files` when source is a git repo
  - Respects ALL nested `.gitignore` files at every directory level
  - No need to run `git add` — untracked-but-not-ignored files are included
  - Falls back to rsync + built-in defaults when no git repo is detected

## [2.0.0]

### Added
- Reads root `.gitignore` and converts rules to rsync excludes
- Falls back to built-in defaults when no `.gitignore` found
- `--git` flag to include `.git` folder

## [1.0.0]

### Added
- Initial release as `cleancp`
- `--env` flag to include `.env` files
- `--zip` flag to produce a `.zip` archive
- `--dry-run`, `--tree`, `--verbose` flags
- `-x` / `-X` flags for extra exclusions
- Auto-fallback to `~/.local/bin` when no sudo access
