[English](./README.md) | [简体中文](./README_ZH.md)

# oss-privacy-guard

> A 4-step pre-publish privacy, security, license, and branding firewall built for open-source maintainers and the Vibe Coding era — combining a battle-tested checklist, a zero-dependency audit CLI, a Git `pre-push` hook, AI coding rules, and an agent skill.

## Why This Exists

> **Core rule**: Any commit pushed to **any branch or PR** of a public GitHub repository is immediately visible to the world. Even `force-push` cannot guarantee removal from caches, mirrors, or scrapers. Always audit **before `git push`**.

- **Catches What Regex Misses in AI Coding**: AI coding assistants frequently copy real chat snippets, personal social short-links, or production captures straight into regression unit tests and mocks. `oss-privacy-guard` pairs a strict test/mock external URL allowlist scanner with a pre-push semantic diff review prompt.
- **Zero-Dependency Shell Auditor (`scripts/audit.sh`)**: Works out of the box on macOS (`zsh` / BSD tools) and Linux (`bash` / GNU tools), checking tracked sensitive files, AI tool directories (`.claude/`, `.cursor/`, `.codex/`, `.vscode/`), SourceMaps (`*.map`), >1 MB binaries, secrets, home paths, personal emails, test-fixture external URLs, and Git noreply email hygiene.
- **Drop-In AI Rules & Agent Skill**: Copy ready-made rules into `AGENTS.md`, `CLAUDE.md`, or `.cursorrules`, or load `skills/oss-privacy-guard/SKILL.md` so your coding agent sanitizes fixtures automatically and checks the full diff before pushing.

## The 4-Step Pre-Publish Checklist

### Step 1: Copy & Onboarding Check
1. **Features first, internals second**: State the project's positioning and differentiation in one sentence at the top of the README; put features and use cases before technical details (separated by `---`).
2. **Clean bilingual formatting**: Never mix English and Chinese on the same line; split into separate sections (English first, Chinese second) or separate files linked at the top.
3. **Frictionless installation**: Document prerequisites, download targets, install paths, and unsigned binary steps (e.g., macOS System Settings -> Open Anyway or `xattr -dr com.apple.quarantine ...`).
4. **Honest verification status**: Mark untested hardware, OSes, or optional paths visibly with `⚠️ Untested`; never mix them with verified claims.

### Step 2: Privacy & Sensitive Data Zero-Residue Check
1. **Placeholder paths and emails**: Replace local home paths with placeholders (`/Users/me`, `/Users/chen`, `/home/user`) and test emails with fictional addresses (`alice@example.com`).
2. **Keys, non-standard credentials, and private identifiers**: Ensure zero residue of prefixed tokens (`sk-`, `ghp_`, `xox[baprs]-`, `AKIA...`, `AIza...`, `Bearer ...`, `-----BEGIN ... PRIVATE KEY-----`) as well as non-prefixed platform cookies, JWTs, high-entropy tokens, real public/LAN IPs, private domains, device DIDs/serial numbers, real names, phone numbers, and chat IDs. Enable GitHub **Secret Scanning + Push Protection** and run full-history entropy checks (`gitleaks detect --source . --verbose`) before first public release.
3. **Isolate private files, AI directories, and build artifacts**: Never commit `.env`, `.db`, `.sqlite`, `.jsonl`, `.log`, `.key`, `.pem`, dev notes, `.claude/`, `.cursor/`, `.codex/`, `.vscode/`, local MCP configs, `*.map` (SourceMaps), `>1MB` binaries, `.DS_Store`, or `Thumbs.db`. Keep only `.env.example` templates.
4. **Regression Test & Mock Sanitization Rule**: Never copy real bug-reproduction chat logs, personal profile/short URLs, internal project names, or raw packet captures into tests or mocks. Preserve only the structural bug pattern (e.g., short URL + double space + CJK text), replace URLs with `https://example.com/u/demo1`, and use synthetic text (`XYLOPHONE_CANARY_42`, `test-session-uuid-001`).
5. **External URL Allowlist Gate in Tests & Examples**: Inside `*test*`, `*spec*`, `*mock*`, `*fixture*`, `examples/`, and `*.example`, allow only local/placeholder standard domains (`localhost`, `127.0.0.1`, `0.0.0.0`, `example.com/org/net`, `www.w3.org`, `json-schema.org`) and fail on any unexpected external URL or shortener.

### Step 3: License & Trademark Compliance
1. Keep upstream `LICENSE` files and copyright notices intact for MIT/OSS derivatives, and state your own copyright clearly (`Based on ..., MIT License`).
2. Preserve required upstream trademark notices and state explicitly in the README that your project is **not affiliated with, endorsed by, or connected to** the upstream vendor or official platform.

### Step 4: Brand & Identifier Consistency
1. Unify repository names, product names, package names, custom URL schemes (lowercase, e.g., `myapp://`), and bundle IDs (lowercase, e.g., `com.example.myapp`).
2. Strip leftover scaffold/upstream `author` metadata, `funding` links, unused CI workflows, and stale brand references in issue templates or i18n files.

### Plus: 4 Publishing Hygiene Disciplines
1. **Commit with a noreply address**: Configure `<id>+<username>@users.noreply.github.com` locally so your personal email is never baked into public commits.
2. **Hide personal local notes**: Put local-only scratch filenames into `.git/info/exclude` instead of leaking filenames in `.gitignore`.
3. **Move Semantic Privacy Review BEFORE `git push`**: Review the full `git diff origin/main...HEAD` for natural-language leaks (real chat phrasing, personal links, screenshot corners with account tabs/IPs, and image EXIF metadata) prior to pushing any branch.
4. **Demo data & Release notes**: Use synthetic demo data for screenshots; keep release notes focused on user-visible changes rather than local paths or debugging journals.

---

## Quick Start

### 1. Run One-Click Audit on Any Repository

```bash
bash /path/to/oss-privacy-guard/scripts/audit.sh --repo /path/to/your-repo
```

Useful flags:
- `--strict`: Treat warnings (such as missing noreply author email) as failures.
- `--extra-regex 'my-domain|my-device-id'`: Scan for project-specific private identifiers.
- `--allow-domains 'docs\.python\.org|api\.day\.app'`: Allow additional trusted documentation/API domains in tests or examples.
- `--gitleaks`: Also run full Git history scanning if `gitleaks` is installed.

### 2. Install as a Git `pre-push` Hook

```bash
cp hooks/pre-push.sample /path/to/your-repo/.git/hooks/pre-push
chmod +x /path/to/your-repo/.git/hooks/pre-push
```

### 3. Add AI Coding Guardrails & Review Prompts

- Append [prompts/AGENTS.snippet.md](./prompts/AGENTS.snippet.md) to your `AGENTS.md`, `CLAUDE.md`, or `.cursorrules`.
- Use [prompts/review-prompt.md](./prompts/review-prompt.md) before pushing public branches or opening PRs.
- Load [skills/oss-privacy-guard/SKILL.md](./skills/oss-privacy-guard/SKILL.md) as an agent skill.

## Tested Matrix

| Environment | Status |
|---|---|
| macOS (`zsh` / BSD tools) + `bash` self-test suite (`tests/test_audit.sh`) | ✅ Verified |
| Linux (`bash` / GNU coreutils) | ⚠️ Compatible, untested here |
| Windows Git Bash | ⚠️ Untested |

## License

Licensed under the [MIT License](./LICENSE).
