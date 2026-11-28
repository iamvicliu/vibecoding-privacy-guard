#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="."
STRICT=0
RUN_GITLEAKS=0
EXTRA_REGEX=""
ALLOW_DOMAINS=""
IGNORE_PATH=""
ALLOW_SECRET_REGEX=""

usage() {
  cat <<'EOF'
Usage: audit.sh [options]

Options:
  --repo <dir>                Git repository directory to audit (default: current directory)
  --strict                    Exit non-zero on warnings as well as failures
  --extra-regex <regex>       Additional extended regex to scan across tracked files
  --allow-domains <regex>     Additional allowed domain regex in tests/examples URL gate
  --ignore-path <regex>       Path regex excluded from Check 1 & Check 2 only (Check 3/4 still scan)
  --allow-secret-regex <re>   Line regex excluded from Check 3 false-positive hits
  --gitleaks                  Run full git history scan if gitleaks is installed
  -h, --help                  Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo)
      REPO_DIR="${2:-}"
      shift 2
      ;;
    --strict)
      STRICT=1
      shift
      ;;
    --extra-regex)
      EXTRA_REGEX="${2:-}"
      shift 2
      ;;
    --allow-domains)
      ALLOW_DOMAINS="${2:-}"
      shift 2
      ;;
    --ignore-path)
      IGNORE_PATH="${2:-}"
      shift 2
      ;;
    --allow-secret-regex)
      ALLOW_SECRET_REGEX="${2:-}"
      shift 2
      ;;
    --gitleaks)
      RUN_GITLEAKS=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ ! -d "$REPO_DIR" ]]; then
  echo "Repository directory does not exist: $REPO_DIR" >&2
  exit 2
fi

cd "$REPO_DIR"
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Not a git repository: $REPO_DIR" >&2
  exit 2
fi

FAIL_COUNT=0
WARN_COUNT=0
PASS_COUNT=0

report_pass() {
  PASS_COUNT=$((PASS_COUNT + 1))
  printf "[PASS] %s\n" "$1"
}

report_warn() {
  WARN_COUNT=$((WARN_COUNT + 1))
  printf "[WARN] %s\n" "$1"
}

report_fail() {
  FAIL_COUNT=$((FAIL_COUNT + 1))
  printf "[FAIL] %s\n" "$1"
}

echo "=== vibecoding-privacy-guard audit: $(pwd) ==="

# Check 1: Sensitive tracked files, AI tool dirs, sourcemaps, OS junk
SENSITIVE_FILES="$(
  git ls-files \
    | grep -iE '(^|/)\.env($|\.)|\.db$|\.sqlite|\.sqlite3$|\.log$|\.jsonl$|\.key$|\.pem$|\.map$|\.DS_Store$|Thumbs\.db$|(^|/)\.(claude|cursor|codex|vscode)/' \
    | grep -viE '(^|/)\.env(\.[^/]+)?\.(example|sample|template)$' \
    || true
)"
if [[ -n "$IGNORE_PATH" && -n "$SENSITIVE_FILES" ]]; then
  SENSITIVE_FILES="$(printf "%s\n" "$SENSITIVE_FILES" | grep -vE "$IGNORE_PATH" || true)"
fi
if [[ -n "$SENSITIVE_FILES" ]]; then
  report_fail "Check 1 (Sensitive / AI-tool / SourceMap tracked files):"
  printf "%s\n" "$SENSITIVE_FILES"
else
  report_pass "Check 1 (No sensitive files, AI hidden dirs, or SourceMaps tracked)"
fi

# Check 2: Tracked files > 1MB
LARGE_FILES=""
while IFS= read -r -d '' f; do
  if [[ -n "$IGNORE_PATH" ]] && printf "%s\n" "$f" | grep -qE "$IGNORE_PATH"; then
    continue
  fi
  if [[ -f "$f" ]]; then
    sz=$(wc -c < "$f" | tr -d '[:space:]')
    if [[ "$sz" -gt 1048576 ]]; then
      LARGE_FILES="${LARGE_FILES}${f} (${sz} bytes)"$'\n'
    fi
  fi
done < <(git ls-files -z)

if [[ -n "$LARGE_FILES" ]]; then
  report_warn "Check 2 (Tracked files larger than 1MB):"
  printf "%s" "$LARGE_FILES"
else
  report_pass "Check 2 (No tracked files > 1MB)"
fi

# Check 3: Common secrets, personal home paths, personal emails, plus optional extra regex
SECRET_PATTERN='(sk-[A-Za-z0-9]{16,}|ghp_[A-Za-z0-9]{20,}|xox[baprs]-[A-Za-z0-9-]{10,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{35}|BEGIN [A-Z ]*PRIVATE KEY|Bearer [A-Za-z0-9._-]{20,}|/Users/[A-Za-z0-9._-]+|/home/[A-Za-z0-9._-]+|@(gmail|qq|163|126|icloud)\.com)' # audit:ignore
SECRET_HITS="$(
  git grep -nIE "$SECRET_PATTERN" -- . 2>/dev/null \
    | grep -v 'audit:ignore' \
    | grep -viE '/(Users|home)/(me|chen|user|yourname|username|example|alice|bob|demo|test|tester|author|someone|resumer|dev|placeholder|you|<you>|a|x)(/|$|[^A-Za-z0-9._-])' \
    | grep -viE 'AKIAIOSFODNN7EXAMPLE|AKIAABCDEFGHIJKLMNOP|ghp_abcdef|example\.com' \
    || true
)"
if [[ -n "$ALLOW_SECRET_REGEX" && -n "$SECRET_HITS" ]]; then
  SECRET_HITS="$(printf "%s\n" "$SECRET_HITS" | grep -vE "$ALLOW_SECRET_REGEX" || true)"
fi

EXTRA_HITS=""
if [[ -n "$EXTRA_REGEX" ]]; then
  EXTRA_HITS="$(
    git grep -nIE "$EXTRA_REGEX" -- . 2>/dev/null || true
  )"
fi

if [[ -n "$SECRET_HITS" || -n "$EXTRA_HITS" ]]; then
  report_fail "Check 3 (Potential secrets, private paths, personal emails, or extra regex hits):"
  [[ -n "$SECRET_HITS" ]] && printf "%s\n" "$SECRET_HITS"
  [[ -n "$EXTRA_HITS" ]] && printf "%s\n" "$EXTRA_HITS"
else
  report_pass "Check 3 (No common secrets, real local home paths, or personal emails found)"
fi

# Check 4: Non-allowlisted external URLs inside tests, mocks, fixtures, examples
BASE_ALLOWED_DOMAINS='localhost|([A-Za-z0-9.-]+\.)?localhost|127\.0\.0\.1|0\.0\.0\.0|([A-Za-z0-9.-]+\.)?example\.(com|org|net)|([A-Za-z0-9.-]+\.)?(example|test|invalid)|www\.w3\.org|json-schema\.org|www\.apple\.com/DTDs/[A-Za-z0-9._-]+'
if [[ -n "$ALLOW_DOMAINS" ]]; then
  COMBINED_ALLOW="${BASE_ALLOWED_DOMAINS}|${ALLOW_DOMAINS}"
else
  COMBINED_ALLOW="${BASE_ALLOWED_DOMAINS}"
fi

TEST_FILES=()
while IFS= read -r tf; do
  [[ -n "$tf" ]] && TEST_FILES+=("$tf")
done < <(
  git ls-files \
    | grep -iE '(^|/)(tests?|specs?|__tests__|__mocks__|mocks?|fixtures?|examples?|e2e)/|(^|/)([^/]*[._-])?(test|spec|mock|fixture)([._-][^/]*)?\.[^/]+$|(^|/)(test|spec|mock|fixture)_[^/]+$|\.example$' \
    || true
)

URL_HITS=""
if [[ "${#TEST_FILES[@]}" -gt 0 ]]; then
  URL_HITS="$(
    git grep -nIE 'https?://[^"'\'' )>]+' -- "${TEST_FILES[@]}" 2>/dev/null \
      | grep -ivE "https?://(${COMBINED_ALLOW})([:/?#\$\"' )>]|$)" \
      || true
  )"
fi

if [[ -n "$URL_HITS" ]]; then
  report_fail "Check 4 (Non-allowlisted external URLs found in tests/examples):"
  printf "%s\n" "$URL_HITS"
else
  report_pass "Check 4 (Test & example external URL allowlist clean)"
fi

# Check 5: Git commit author email noreply check
USER_EMAIL="$(git config user.email 2>/dev/null || true)"
if [[ "$USER_EMAIL" =~ ^[0-9]+\+[^@]+@users\.noreply\.github\.com$ || "$USER_EMAIL" =~ ^[^@]+@users\.noreply\.github\.com$ ]]; then
  report_pass "Check 5 (Git user.email uses GitHub noreply: $USER_EMAIL)"
else
  report_warn "Check 5 (Git user.email is not a GitHub noreply address: '${USER_EMAIL:-<unset>}')"
fi

# Check 6: Optional gitleaks history scan
if [[ "$RUN_GITLEAKS" -eq 1 ]]; then
  if command -v gitleaks >/dev/null 2>&1; then
    if gitleaks detect --source . --no-banner; then
      report_pass "Check 6 (gitleaks full history scan clean)"
    else
      report_fail "Check 6 (gitleaks detected issues in repository history)"
    fi
  else
    report_warn "Check 6 (gitleaks requested but not installed)"
  fi
fi

echo "=== Summary: PASS=${PASS_COUNT} WARN=${WARN_COUNT} FAIL=${FAIL_COUNT} ==="

if [[ "$FAIL_COUNT" -gt 0 ]]; then
  exit 1
fi
if [[ "$STRICT" -eq 1 && "$WARN_COUNT" -gt 0 ]]; then
  exit 1
fi
exit 0
