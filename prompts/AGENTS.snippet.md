[English](#english) | [简体中文](#简体中文)

# AI Coding Guardrail Snippet

Copy either section below into `AGENTS.md`, `CLAUDE.md`, or `.cursorrules`.

## English

> **Public Repo Privacy & Regression Test Rule:**
> 1. Never copy real user chat transcripts, personal social profile URLs or shorteners, internal project names, or raw production captures into unit tests, mocks, fixtures, or `.example` templates.
> 2. Keep only the minimal structural shape needed to reproduce a bug (for example, "short URL + double space + CJK text"), and replace every external URL with `https://example.com/...` and text with synthetic placeholders.
> 3. Before pushing any branch or PR to a public repository, run `vibecoding-privacy-guard/scripts/audit.sh --strict` and perform a semantic review of the full `git diff` to ensure zero real user inputs or private links remain.

## 简体中文

> **回归用例脱敏与推前隐私审查铁律：**
> 1. 严禁把真实聊天记录、真实个人主页/社交短链、真实项目名或实机抓包原文直接写进单元测试、Mock、Fixture 与 `.example` 模板。
> 2. 构造回归测试时只保留触发 bug 的结构特征（如“短链 + 双空格 + 中文”），链接一律改为 `https://example.com/...`，文本一律改为合成占位句。
> 3. 任何推往公开仓库分支或 PR 的操作，必须在 `git push` 之前跑完 `vibecoding-privacy-guard/scripts/audit.sh --strict`，并对完整 `git diff` 做一次语义隐私自查，确认无疑似真实用户输入、私域链接或敏感截图细节后再推送。
