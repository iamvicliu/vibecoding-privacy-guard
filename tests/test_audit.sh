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

# Case 6: Compound .env.*.example passes --strict, while real .env.development.local fails Check 1
R6="$(make_repo compound_env_example)"
echo "API_URL=http://localhost:8788" > "$R6/.env.development.local.example"
git -C "$R6" add .env.development.local.example
if ! bash "$AUDIT_SH" --repo "$R6" --strict >/dev/null 2>&1; then
  echo "FAIL Case 6a: .env.development.local.example should pass --strict"
  exit 1
fi
echo "SECRET_TOKEN=local-only" > "$R6/.env.development.local"
git -C "$R6" add -f .env.development.local
if bash "$AUDIT_SH" --repo "$R6" >/dev/null 2>&1; then
  echo "FAIL Case 6b: tracked .env.development.local should be blocked"
  exit 1
fi
echo "PASS Case 6: compound .env.*.example allowed while real .env.*.local blocked"

# Case 7: Extended placeholder home paths pass --strict, while real user paths fail Check 3
R7="$(make_repo placeholder_paths)"
cat > "$R7/tests/test_paths.py" <<'EOF'
P1 = "/Users/demo/proj"
P2 = "/Users/a/shot.png"
P3 = "/home/tester/app"
EOF
git -C "$R7" add tests/test_paths.py
if ! bash "$AUDIT_SH" --repo "$R7" --strict >/dev/null 2>&1; then
  echo "FAIL Case 7a: placeholder paths should pass --strict"
  exit 1
fi
REAL_USER="alex"
printf 'P_REAL = "/Users/%s/proj"\n' "$REAL_USER" >> "$R7/tests/test_paths.py"
git -C "$R7" add tests/test_paths.py
if bash "$AUDIT_SH" --repo "$R7" >/dev/null 2>&1; then
  echo "FAIL Case 7b: real user path should be blocked"
  exit 1
fi
echo "PASS Case 7: placeholder home paths allowed while real user path blocked"

# Case 8: Non-test filenames containing 'testflight' skip Check 4, while true test files trigger Check 4
R8="$(make_repo testflight_filename)"
mkdir -p "$R8/scripts"
URL_SCHEME="https"
HOST_APPLE="api.appstoreconnect.""apple.com"
printf 'API_BASE = "%s://%s/v1"\n' "$URL_SCHEME" "$HOST_APPLE" > "$R8/scripts/sync_testflight.py"
git -C "$R8" add scripts/sync_testflight.py
if ! bash "$AUDIT_SH" --repo "$R8" --strict >/dev/null 2>&1; then
  echo "FAIL Case 8a: non-test script named sync_testflight.py should not trigger Check 4"
  exit 1
fi
printf 'export const BASE = "%s://%s/v1";\n' "$URL_SCHEME" "$HOST_APPLE" > "$R8/tests/api.test.ts"
git -C "$R8" add tests/api.test.ts
if bash "$AUDIT_SH" --repo "$R8" >/dev/null 2>&1; then
  echo "FAIL Case 8b: real test file with non-allowlisted URL should fail Check 4"
  exit 1
fi
echo "PASS Case 8: testflight non-test file clean while true test file URL caught"

# Case 9: RFC 2606 .test / .example domains pass --strict, while spoofing prefix domain fails Check 4
R9="$(make_repo rfc2606_domains)"
cat > "$R9/tests/test_urls.py" <<'EOF'
U1 = "https://hub.test/api"
U2 = "https://stored.example/s/1"
EOF
git -C "$R9" add tests/test_urls.py
if ! bash "$AUDIT_SH" --repo "$R9" --strict >/dev/null 2>&1; then
  echo "FAIL Case 9a: RFC 2606 .test and .example domains should pass --strict"
  exit 1
fi
SPOOF_SCHEME="https"
SPOOF_HOST="example.com"".evil.org"
printf 'U3 = "%s://%s/x"\n' "$SPOOF_SCHEME" "$SPOOF_HOST" >> "$R9/tests/test_urls.py"
git -C "$R9" add tests/test_urls.py
if bash "$AUDIT_SH" --repo "$R9" >/dev/null 2>&1; then
  echo "FAIL Case 9b: spoofed domain example.com.evil.org must be blocked"
  exit 1
fi
echo "PASS Case 9: RFC 2606 domains allowed and prefix-spoof domain blocked"

# Case 10: --ignore-path skips Check 1/2 only (Check 3 still catches secrets), --allow-secret-regex filters Check 3
R10="$(make_repo ignore_and_allow_secret)"
mkdir -p "$R10/.claude/skills"
echo "# shared skill" > "$R10/.claude/skills/demo.md"
git -C "$R10" add -f .claude/skills/demo.md
if ! bash "$AUDIT_SH" --repo "$R10" --strict --ignore-path '^\.claude/skills/' >/dev/null 2>&1; then
  echo "FAIL Case 10a: --ignore-path should allow clean .claude/skills/ file in Check 1"
  exit 1
fi
SK_PRE="sk-"
SK_SUF="9876543210abcdef9876"
printf 'KEY = "%s%s"\n' "$SK_PRE" "$SK_SUF" >> "$R10/.claude/skills/demo.md"
git -C "$R10" add -f .claude/skills/demo.md
if bash "$AUDIT_SH" --repo "$R10" --ignore-path '^\.claude/skills/' >/dev/null 2>&1; then
  echo "FAIL Case 10b: --ignore-path must NOT bypass Check 3 secret scan"
  exit 1
fi
R10_ALLOW="$(make_repo allow_secret_regex)"
PK_HEADER="BEGIN PRIVATE ""KEY"
printf 'if "%s" in text:\n    pass\n' "$PK_HEADER" > "$R10_ALLOW/src/check.py"
git -C "$R10_ALLOW" add src/check.py
if bash "$AUDIT_SH" --repo "$R10_ALLOW" >/dev/null 2>&1; then
  echo "FAIL Case 10c: private key check string should fail without --allow-secret-regex"
  exit 1
fi
if ! bash "$AUDIT_SH" --repo "$R10_ALLOW" --strict --allow-secret-regex "if \"$PK_HEADER\" in text:" >/dev/null 2>&1; then
  echo "FAIL Case 10d: --allow-secret-regex should allow verified safe check line"
  exit 1
fi
echo "PASS Case 10: --ignore-path scoped to Check 1/2 and --allow-secret-regex verified"

# Case 11: install-local.sh idempotently installs global CLI, env vars, and multi-agent Skills
FAKE_HOME="${TMP_BASE}/fake_home"
mkdir -p "$FAKE_HOME/.claude" "$FAKE_HOME/.codex" "$FAKE_HOME/.gemini/config" "$FAKE_HOME/.agents"
HOME="$FAKE_HOME" bash "${ROOT_DIR}/scripts/install-local.sh" >/dev/null
HOME="$FAKE_HOME" bash "${ROOT_DIR}/scripts/install-local.sh" >/dev/null
for skill_dir in ".claude/skills" ".codex/skills" ".gemini/config/skills" ".agents/skills"; do
  if [[ ! -f "${FAKE_HOME}/${skill_dir}/vibecoding-privacy-guard/SKILL.md" ]]; then
    echo "FAIL Case 11a: missing Skill at ${FAKE_HOME}/${skill_dir}/vibecoding-privacy-guard/SKILL.md"
    exit 1
  fi
done
if ! "${FAKE_HOME}/.local/bin/privacy-guard" --repo "$R1" --strict >/dev/null 2>&1; then
  echo "FAIL Case 11b: installed global privacy-guard CLI failed on clean repo"
  exit 1
fi
ENV_COUNT="$(grep -c 'VIBECODING_PRIVACY_GUARD_DIR=' "${FAKE_HOME}/.zshrc" || true)"
if [[ "$ENV_COUNT" -ne 1 ]]; then
  echo "FAIL Case 11c: expected 1 VIBECODING_PRIVACY_GUARD_DIR entry in .zshrc, got $ENV_COUNT"
  exit 1
fi
echo "PASS Case 11: install-local.sh idempotency, multi-agent Skills, CLI, and env vars verified"

# Case 12: Apple official plist DTD is allowlisted while other www.apple.com URLs remain blocked
R12="$(make_repo apple_dtd)"
mkdir -p "$R12/examples"
cat > "$R12/examples/demo.plist.example" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict></dict></plist>
PLIST
git -C "$R12" add examples/demo.plist.example
if ! bash "$AUDIT_SH" --repo "$R12" --strict >/dev/null 2>&1; then
  echo "FAIL Case 12a: official Apple plist DTD URL should be allowlisted in Check 4"
  exit 1
fi
printf '<!-- %s://www.apple.com/account -->\n' "$URL_SCHEME" >> "$R12/examples/demo.plist.example"
git -C "$R12" add examples/demo.plist.example
if bash "$AUDIT_SH" --repo "$R12" --strict >/dev/null 2>&1; then
  echo "FAIL Case 12b: non-DTD www.apple.com URL should still be blocked in Check 4"
  exit 1
fi
echo "PASS Case 12: Apple plist DTD allowlist scoped cleanly without opening www.apple.com"

echo "ALL_TESTS_PASSED"
