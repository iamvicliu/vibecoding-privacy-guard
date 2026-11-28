[简体中文](./README.md) | English

# vibecoding-privacy-guard

> A 4-step pre-publish privacy and compliance firewall built for the AI-assisted coding era — blocking real chat snippets, personal short-links, secrets, AI hidden folders, and source maps before they ever touch a public GitHub branch.

## Why This Exists

> **Core rule**: Any commit pushed to **any branch or pull request** of a public GitHub repository is immediately public. Even `force-push` cannot guarantee clearing caches or scrapers. Always audit **before `git push`**.

- **Fixes AI Coding's Blind Spot**: When fixing real bugs, AI assistants love copying verbatim user chats or personal profile short-links into regression unit tests. Traditional regex checks for `sk-` keys or `/Users/<you>` paths miss them completely. This toolkit closes that gap with a **strict external URL allowlist gate inside tests and examples** plus a **pre-push semantic diff review**.
- **Drop-In Toolkit**: Includes a zero-dependency audit CLI (`scripts/audit.sh`), a Git `pre-push` hook, copy-paste AI guardrails, and a reusable agent skill.

## Let Your AI Coding Agent Wire It Up

### Option A: Install as a Global Skill + Global CLI (Once for All Projects)

After cloning this repository locally, paste this into Claude Code, Codex, Cursor, or Antigravity:

```text
Please read vibecoding-privacy-guard/README_EN.md, run bash scripts/install-local.sh to register the global Skill, global command (privacy-guard), and global environment variables on this machine, then verify the installation.
```

Or run the one-line setup yourself in your terminal:

```bash
bash scripts/install-local.sh
```

Once installed, you can use it anywhere on your machine:
- **Run a quick audit in any repo**: `privacy-guard --strict`
- **Invoke the Skill in any AI assistant**: Start a new chat and ask: "Use the vibecoding-privacy-guard skill to audit this repo before publishing."
- **Install a pre-push hook using the global env var**: `cp "$VIBECODING_PRIVACY_GUARD_DIR/hooks/pre-push.sample" .git/hooks/pre-push && chmod +x .git/hooks/pre-push`

### Option B: Onboard a Single Repository Only

Paste this into Claude Code, Codex, Cursor, or Antigravity inside your project:

```text
Please read vibecoding-privacy-guard README_EN.md, add prompts/AGENTS.snippet.md to this project's AI rules file, install hooks/pre-push.sample as the Git pre-push hook, and run scripts/audit.sh --strict to check the whole repository.
```

## The 4-Step Pre-Publish Checklist

### Step 1: Copy & Onboarding Check
1. **User value first, internals second**: Lead with one sentence stating what problem it solves; put features and usage ahead of technical internals (separated by `---`).
2. **Strict single-language README files**: Default `README.md` to clean Chinese (or the primary audience language) with a top link to a separate `README_EN.md`, keeping each file purely in one language with zero mixed-language lines or foreign chat snippets.
3. **Frictionless setup**: Document prerequisites, install steps, and unsigned binary instructions (such as macOS System Settings -> Open Anyway or `xattr -dr com.apple.quarantine ...`).
4. **Honest verification status**: Mark untested setups visibly as untested rather than blending them with verified setups.

### Step 2: Privacy & Sensitive Data Zero-Residue Check
1. **Placeholder paths and emails**: Use `/Users/me`, `/Users/chen`, `/home/user`, and `alice@example.com`.
2. **Keys, non-standard credentials, and private identifiers**: Zero residue of `sk-`, `ghp_`, `xox[baprs]-`, `AKIA...`, `AIza...`, `Bearer ...`, private keys, platform cookies, JWTs, high-entropy tokens (pair with `gitleaks` and GitHub Secret Scanning plus Push Protection), real IPs, private domains, device DIDs/serials, real names, phones, and chat IDs.
3. **Isolate private files, AI folders, and build artifacts**: Never commit `.env`, `.db`, `.sqlite`, `.jsonl`, `.log`, `.key`, `.pem`, `.claude/`, `.cursor/`, `.codex/`, `.vscode/`, local MCP configs, `*.map` source maps, `>1MB` binaries, `.DS_Store`, or `Thumbs.db`. Keep only `.env.example` templates.
4. **Regression Test & Mock Sanitization Rule**: Never copy real bug-reproduction chat logs, personal social links/shorteners, internal project names, or raw captures into tests or mocks. Preserve only the minimal structural bug pattern, replace links with `https://example.com/u/demo1`, and use synthetic placeholders (`XYLOPHONE_CANARY_42`, `test-session-uuid-001`).
5. **External URL Allowlist Gate in Tests & Examples**: Inside `*test*`, `*spec*`, `*mock*`, `*fixture*`, `examples/`, and `*.example`, allow only local/placeholder standard domains (`localhost`, `127.0.0.1`, `0.0.0.0`, `example.com/org/net`, `www.w3.org`, `json-schema.org`) and reject any unexpected external URL.

### Step 3: License & Trademark Compliance
1. Keep upstream `LICENSE` and copyright attribution intact and state your own copyright clearly.
2. Preserve required trademark notices and declare clearly that the project is **not affiliated with, endorsed by, or connected to** the official vendor or platform.

### Step 4: Brand & Identifier Consistency
1. Keep repo name, product name, package name, lowercase URL scheme (`myapp://`), and lowercase bundle ID (`com.example.myapp`) consistent.
2. Clean leftover upstream `author`, `funding`, unused CI workflows, and stale brand names in templates or localization files.

### Plus: 4 Publishing Hygiene Disciplines
1. **Use GitHub noreply commit emails**: `<id>+<username>@users.noreply.github.com`.
2. **Hide personal local notes**: Add private draft filenames to `.git/info/exclude`.
3. **Move Semantic Privacy Review BEFORE `git push`**: Read the full diff before pushing any branch to catch real user phrasing, personal links, screenshot corners (account tabs/IPs), and image EXIF metadata.
4. **Demo data & Release notes**: Use synthetic demo data in screenshots and keep release notes user-focused.

---

## Technical Details & CLI Usage

### 1. Run One-Click Audit

```bash
bash /path/to/vibecoding-privacy-guard/scripts/audit.sh --repo /path/to/your-repo
```

Useful flags:
- `--strict`: Treat warnings (such as non-noreply commit email) as failures.
- `--extra-regex 'my-domain|my-device-id'`: Scan for project-specific private identifiers.
- `--allow-domains 'api\.day\.app|docs\.python\.org'`: Allow additional trusted domains in tests/examples.
- `--ignore-path '^(assets/demo\.png|\.vscode/settings\.json)$'`: Exclude reviewed safe paths from Check 1 & Check 2 only (Check 3/4 still scan them).
- `--allow-secret-regex 'is_pem_header_check|AKIA_DEMO_FIXTURE'`: Exclude reviewed safe Check 3 code checks or synthetic test lines.
- `--gitleaks`: Run full Git history scanning if `gitleaks` is installed.

### 2. Install Git `pre-push` Hook

```bash
cp hooks/pre-push.sample /path/to/your-repo/.git/hooks/pre-push
chmod +x /path/to/your-repo/.git/hooks/pre-push
```

### 3. Global Agent Skill, Installer & Rule Templates
- **One-Command Global Setup**: Running `bash scripts/install-local.sh` is idempotent and configures three things:
  1. Symlinks global commands `privacy-guard` and `vibecoding-privacy-guard` in `~/.local/bin`;
  2. Appends `VIBECODING_PRIVACY_GUARD_DIR` and `VIBECODING_PRIVACY_GUARD_SCRIPT` to `~/.zshrc` / `~/.zprofile` (or `~/.bashrc` / `~/.profile` on Linux);
  3. Registers `vibecoding-privacy-guard` as a global Skill across detected tools (pass `--copy` to copy files instead of symlinking):

| AI Coding Assistant / Tool | Global Skill Path | How to Create |
|---|---|---|
| **Claude Code** | `~/.claude/skills/vibecoding-privacy-guard/` | Installed automatically by `install-local.sh`, or copy [skills/vibecoding-privacy-guard](./skills/vibecoding-privacy-guard/SKILL.md) there |
| **Codex** | `~/.codex/skills/vibecoding-privacy-guard/` | Same as above |
| **Antigravity** | `~/.gemini/config/skills/vibecoding-privacy-guard/` | Same as above |
| **Shared Standard Directory (Cursor / multi-agent)** | `~/.agents/skills/vibecoding-privacy-guard/` | Same as above |

- Rule snippet: [prompts/AGENTS.snippet.md](./prompts/AGENTS.snippet.md)
- Semantic diff review prompt: [prompts/review-prompt.md](./prompts/review-prompt.md)
- Agent Skill source: [skills/vibecoding-privacy-guard/SKILL.md](./skills/vibecoding-privacy-guard/SKILL.md)
- Local global installer: [scripts/install-local.sh](./scripts/install-local.sh)

### Tested Matrix

| Environment | Status |
|---|---|
| macOS (`zsh` / BSD tools) + `tests/test_audit.sh` self-test suite | Verified |
| Linux (`bash` / GNU coreutils) | Compatible, untested here |
| Windows Git Bash | Untested |

### License

Licensed under the [MIT License](./LICENSE).
