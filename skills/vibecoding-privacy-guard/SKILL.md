---
name: vibecoding-privacy-guard
description: Audit any Git repository for public open-source readiness using the 4-step privacy, license, branding, and Vibe Coding test-fixture sanitization guardrails before committing or pushing.
---

# VibeCoding Privacy Guard

Run this checklist and audit script before creating a public GitHub repository, pushing a branch/PR, or publishing a release.

## Execution Workflow

1. **Automated Scan First**:
   Run `bash <repo-or-install-dir>/scripts/audit.sh --repo <target-repo> --strict` (optionally pass `--extra-regex` for project-specific domains/device IDs and `--gitleaks` if installed).
2. **Semantic Diff Privacy Review (Pre-Push Gate)**:
   Regex cannot catch natural-language personal chat transcripts pasted into tests or docs. Inspect `git diff origin/main...HEAD` (or staged diff) line by line:
   - Ensure unit tests, mocks, fixtures, and examples contain **zero** real user chat snippets, personal social short-links, or real production captures.
   - Ensure screenshots use demo data and strip unnecessary EXIF metadata.
3. **4-Step Verification**:
   - **Copy & Onboarding**: Features before internals, clean bilingual separation, clear install/quarantine instructions, explicit `⚠️ Untested` labels for unverified setups.
   - **Privacy**: Zero real home paths, personal emails, keys, cookies/JWTs, private IPs/domains, AI tool dirs (`.claude/`, `.cursor/`, `.codex/`, `.vscode/`), SourceMaps (`*.map`), or `.env` files.
   - **Compliance**: Preserve upstream `LICENSE`/copyright/trademarks and include a clear non-affiliation disclaimer.
   - **Branding & Hygiene**: Unified identifiers, lowercase schemes/bundle IDs, removed upstream `author`/`funding`, and GitHub `noreply` commit email.
4. **Present Summary Before Push**:
   Present the file list, audit results, and exact diff summary to the user before creating a public repo or pushing to `origin`.
