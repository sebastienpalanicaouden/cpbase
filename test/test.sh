#!/usr/bin/env bash
# ─────────────────────────────────────────────
#  cpbase test suite
#  Run: bash test/test.sh
# ─────────────────────────────────────────────

set -euo pipefail

CPBASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/cpbase"
PASS=0
FAIL=0

GREEN='\033[0;32m'
RED='\033[0;31m'
BOLD='\033[1m'
RESET='\033[0m'

pass() { echo -e "  ${GREEN}✔${RESET} $*"; (( PASS++ )); }
fail() { echo -e "  ${RED}✖${RESET} $*"; (( FAIL++ )); }

# ── Setup a fake git project ──────────────────
setup() {
  TMP="$(mktemp -d /tmp/cpbase_test_XXXXXX)"

  mkdir -p "$TMP/project/src"
  mkdir -p "$TMP/project/node_modules"
  mkdir -p "$TMP/project/packages/api/tmp"

  echo "console.log('hello')" > "$TMP/project/src/index.js"
  echo "secret=abc123"        > "$TMP/project/.env"
  echo "log stuff"            > "$TMP/project/app.log"
  echo "dep"                  > "$TMP/project/node_modules/lib.js"
  echo "api code"             > "$TMP/project/packages/api/server.js"
  echo "temp data"            > "$TMP/project/packages/api/tmp/scratch.txt"

  cat > "$TMP/project/.gitignore" << 'GITIGNORE'
node_modules/
*.log
.env
GITIGNORE

  cat > "$TMP/project/packages/api/.gitignore" << 'GITIGNORE'
tmp/
GITIGNORE

  cd "$TMP/project"
  git init -q
  git config user.email "test@test.com"
  git config user.name "Test"
  git add .
  git commit -q -m "init"
  cd - > /dev/null
}

cleanup() {
  rm -rf "$TMP"
}

# ── Tests ─────────────────────────────────────
echo ""
echo -e "${BOLD}cpbase test suite${RESET}"
echo ""

setup

DEST="$TMP/output"

# Test 1: basic copy excludes node_modules
bash "$CPBASE" "$TMP/project" "$DEST" > /dev/null 2>&1
if [[ ! -d "$DEST/node_modules" ]]; then
  pass "node_modules excluded"
else
  fail "node_modules should be excluded"
fi

# Test 2: .env excluded by default
if [[ ! -f "$DEST/.env" ]]; then
  pass ".env excluded by default"
else
  fail ".env should be excluded by default"
fi

# Test 3: src/index.js included
if [[ -f "$DEST/src/index.js" ]]; then
  pass "src/index.js included"
else
  fail "src/index.js should be included"
fi

# Test 4: nested gitignore respected (packages/api/tmp excluded)
if [[ ! -d "$DEST/packages/api/tmp" ]]; then
  pass "nested .gitignore respected (packages/api/tmp excluded)"
else
  fail "packages/api/tmp should be excluded by nested .gitignore"
fi

# Test 5: packages/api/server.js included
if [[ -f "$DEST/packages/api/server.js" ]]; then
  pass "packages/api/server.js included"
else
  fail "packages/api/server.js should be included"
fi

# Test 6: *.log excluded
if [[ ! -f "$DEST/app.log" ]]; then
  pass "*.log excluded"
else
  fail "app.log should be excluded"
fi

# Test 7: --env includes .env
rm -rf "$DEST"
bash "$CPBASE" --env "$TMP/project" "$DEST" > /dev/null 2>&1
if [[ -f "$DEST/.env" ]]; then
  pass "--env includes .env"
else
  fail "--env should include .env"
fi

# Test 8: --zip produces a zip file
rm -rf "$DEST"
bash "$CPBASE" --zip "$TMP/project" "$TMP/output" > /dev/null 2>&1
if [[ -f "$TMP/output.zip" ]]; then
  pass "--zip produces a .zip file"
else
  fail "--zip should produce a .zip file"
fi

# Test 9: --git includes .git folder
rm -rf "$DEST"
bash "$CPBASE" --git "$TMP/project" "$DEST" > /dev/null 2>&1
if [[ -d "$DEST/.git" ]]; then
  pass "--git includes .git folder"
else
  fail "--git should include .git folder"
fi

# Test 10: untracked file (no git add) is included
echo "new file" > "$TMP/project/src/new.js"
rm -rf "$DEST"
bash "$CPBASE" "$TMP/project" "$DEST" > /dev/null 2>&1
if [[ -f "$DEST/src/new.js" ]]; then
  pass "untracked-but-not-ignored file included (no git add needed)"
else
  fail "untracked file should be included without git add"
fi

cleanup

# ── Summary ───────────────────────────────────
echo ""
echo -e "  ${BOLD}Results: ${GREEN}${PASS} passed${RESET}, $( [[ $FAIL -gt 0 ]] && echo -e "${RED}${FAIL} failed${RESET}" || echo "${FAIL} failed" )${RESET}"
echo ""

[[ $FAIL -eq 0 ]] && exit 0 || exit 1
