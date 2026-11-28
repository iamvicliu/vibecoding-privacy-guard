#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
AUDIT_SH="${ROOT_DIR}/scripts/audit.sh"
TMP_BASE="$(mktemp -d)"

cleanup() {
  rm -rf "$TMP_BASE"
}
trap cleanup EXIT

make_repo() {
  local name="$1"
  local email="${2:-1000000+demo@users.noreply.github.com}"
  local dir="${TMP_BASE}/${name}"
  mkdir -p "$dir/src" "$dir/tests"
  git -C "$dir" init -b main >/dev/null 2>&1
  git -C "$dir" config user.name "Demo Maintainer"
  git -C "$dir" config user.email "$email"
  echo "print('hello')" > "$dir/src/main.py"
  cat > "$dir/tests/test_sample.py" <<'EOF'
DEMO_URL = "https://example.com/u/demo1"
LOCAL_URL = "http://127.0.0.1:8080/healthz"
DEMO_PATH = "/Users/me/workspace/demo"
DEMO_EMAIL = "alice@example.com"
EOF
  git -C "$dir" add .
  git -C "$dir" commit -m "init clean repo" >/dev/null 2>&1
  echo "$dir"
}

echo "Running vibecoding-privacy-guard self-tests..."

# Case 1: Clean repo passes --strict
R1="$(make_repo clean_repo)"
if ! bash "$AUDIT_SH" --repo "$R1" --strict; then
  echo "FAIL Case 1: clean repo should pass --strict"
  exit 1
fi
echo "PASS Case 1: clean repo passes --strict"

# Case 2: Non-allowlisted external URL inside tests fails Check 4
R2="$(make_repo test_url_leak)"
LEAK_SCHEME="https"
LEAK_HOST="social-short.demo"
printf 'REAL_LINK = "%s://%s/u/abc123"\n' "$LEAK_SCHEME" "$LEAK_HOST" >> "$R2/tests/test_sample.py"
git -C "$R2" add tests/test_sample.py
if bash "$AUDIT_SH" --repo "$R2" >/dev/null 2>&1; then
  echo "FAIL Case 2: external URL inside tests should be blocked"
  exit 1
fi
echo "PASS Case 2: non-allowlisted test URL blocked"

# Case 3: Tracked .env or AI hidden dir fails Check 1
R3="$(make_repo hidden_dir_leak)"
mkdir -p "$R3/.claude"
echo "SECRET=demo" > "$R3/.env"
echo '{"ok":true}' > "$R3/.claude/settings.json"
git -C "$R3" add -f .env .claude/settings.json
if bash "$AUDIT_SH" --repo "$R3" >/dev/null 2>&1; then
  echo "FAIL Case 3: tracked .env / .claude dir should fail"
  exit 1
fi
echo "PASS Case 3: tracked .env and AI hidden directory blocked"

# Case 4: Synthetic secret prefix and personal email fail Check 3
R4="$(make_repo secret_leak)"
PREFIX="sk-"
SUFFIX="1234567890abcdef1234"
printf 'API_KEY = "%s%s"\n' "$PREFIX" "$SUFFIX" > "$R4/src/config.py"
git -C "$R4" add src/config.py
if bash "$AUDIT_SH" --repo "$R4" >/dev/null 2>&1; then
  echo "FAIL Case 4: secret pattern should be blocked"
  exit 1
fi
echo "PASS Case 4: secret pattern blocked"

# Case 5: Non-noreply email fails --strict (warns without --strict)
R5="$(make_repo email_warn_repo "demo@""gmail.com")"
if ! bash "$AUDIT_SH" --repo "$R5" >/dev/null 2>&1; then
  echo "FAIL Case 5a: non-strict should pass with warning"
  exit 1
fi
if bash "$AUDIT_SH" --repo "$R5" --strict >/dev/null 2>&1; then
  echo "FAIL Case 5b: --strict should fail on non-noreply email"
  exit 1
fi
echo "PASS Case 5: non-noreply email warning and strict escalation verified"

echo "ALL_TESTS_PASSED"
