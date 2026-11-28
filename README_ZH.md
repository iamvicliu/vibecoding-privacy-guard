[English](./README.md) | [简体中文](./README_ZH.md)

# vibecoding-privacy-guard

> 专为 Vibe Coding / AI 编程时代打造的「GitHub 开源前四步隐私与合规防线」：一键拦截 AI 写回归测试时顺手抄进去的真实聊天记录、个人社交短链、私钥、AI 隐藏目录与 SourceMap，配齐核查清单、零依赖扫描脚本、Git `pre-push` 钩子与 Agent 规则模板。

## 为什么做它

> **核心原则**：只要推到公开仓库的**任意分支或 PR**（哪怕还没合进 `main`），记录在远端就已经公开可见；就算事后强推覆盖，也未必能清掉缓存与爬虫备份。**所有检查必须在 `git push` 之前完成**。

- **专治 AI 编程最隐蔽的翻车点**：AI 修完实机 bug 写单元测试时，经常把真实聊天原句或个人短链直接粘进测试样本——既不是 `sk-` 密钥，也不是本机路径，传统正则 100% 放行。这套防线通过**测试目录外部链接白名单硬拦截**和**推前语义审查**直接堵死这个缺口。
- **即拿即用的核查与自动拦截**：包含零依赖命令行扫描脚本、Git 推前拦截钩子、可直接粘进 AI 规则文件的防呆铁律，以及 Agent Skill。

## 让你的 AI 助手一键接入（推荐）

把下面这段话直接发给你常用的 AI 编程助手（Claude Code、Codex、Cursor、Antigravity 等）：

```text
请先阅读 vibecoding-privacy-guard 的 README_ZH.md，把 prompts/AGENTS.snippet.md 的防呆铁律写入当前项目的 AI 规则文件，安装 hooks/pre-push.sample 为 Git pre-push 钩子，并用 scripts/audit.sh --strict 帮我做一次全仓体检。
```

## GitHub 公开发布前「四步隐私与合规核查清单」

### 第一步：文案与体验核查
1. **看懂再看原理**：README 开头一句话讲清痛点与优势；用户怎么用、有什么效果放前面，技术细节与手动命令放后面（用 `---` 分隔）。
2. **双语不混排**：中英文不要在同一行混写，分章排版或拆两份互链文件。
3. **安装无障碍**：写清需要什么设备/环境、安装步骤；如有未签名桌面端，写清放行方式（例如 macOS「系统设置 → 仍要打开」或 `xattr -dr com.apple.quarantine ...`）。
4. **实事求是**：没真机跑通的功能用 `⚠️ 未实测` 明确标出，不与已测项混在一起。

### 第二步：隐私与敏感信息核查（个人信息零残留 + Vibe Coding 防呆）
1. **路径与邮箱脱敏**：示例/测试里的本机路径一律用 `/Users/me`、`/Users/chen`、`/home/user` 等占位；示例邮箱用 `alice@example.com` 等虚构地址。
2. **密钥、非标准凭证与私人标识清零**：确保全仓零残留（示例仅用明显假占位符）：
   - **常见前缀密钥**：`sk-`、`ghp_`、`xox[baprs]-`、`AKIA...`、`AIza...`、`Bearer ...`、`-----BEGIN ... PRIVATE KEY-----`
   - **无固定前缀凭证**：平台 Cookie、JWT、Session Token、随机 Token（建议首次公开或大改动前跑全历史熵值扫描 `gitleaks detect --source . --verbose`，并在 GitHub 仓库开启 **Secret Scanning + Push Protection**）
   - **私人与设备信息**：真实公网/内网 IP、私有域名、设备 DID/序列号、公司名、真实人名、手机号、社交账号 ID。
3. **私有文件、AI 隐藏目录与构建产物隔离**：
   - 严禁提交 `.env`、`.db`、`.sqlite`、`.jsonl`、`.log`、`.key`、`.pem`、开发日志/TODO，仅提交 `.env.example` 模板；
   - 严禁提交 AI 编程工具在项目下生成的隐藏目录与配置（`.claude/`、`.cursor/`、`.codex/`、`.vscode/`、本地 MCP 配置）；
   - 严禁提交 `*.map`（SourceMap，可还原源码）、含敏感信息的构建产物、`>1MB` 大文件与 `.DS_Store` / `Thumbs.db`。
4. **回归用例与 Mock 脱敏铁律**：
   - 严禁把实机复现 bug 时的**真实聊天原句、真实个人主页/社交短链、真实项目名或抓包原文**写进单元测试、Mock、Fixture 或示例文件；
   - 只保留触发 bug 的结构特征（如“短链 + 双空格 + 中文”），链接改为 `https://example.com/u/demo1`，文本改为合成占位句（如 `XYLOPHONE_CANARY_42`、`test-session-uuid-001`）。
5. **测试与示例目录「外部 URL 白名单硬拦截」**：
   - 在测试、Mock、Fixture 与示例文件里出现任何 `http(s)://`，**只允许标准占位/本地白名单**（`localhost`、`127.0.0.1`、`0.0.0.0`、`example.com/org/net`、`www.w3.org`、`json-schema.org`），其余外部域名或短链一律报警清零。

### 第三步：合规与版权核查
1. 保留上游开源协议 `LICENSE` 与原有版权署名，并清晰标注自己的版权行。
2. 涉及第三方硬件、平台或协议时，保留必要商标声明，并在 README 明确写清「本项目与 XX 官方无任何隶属、授权或关联关系」。

### 第四步：品牌与标识一致性核查
1. 仓库名、产品名、包名、URL、自定义协议 scheme（如 `myapp://`）与 bundle ID（如 `com.example.myapp`）保持一致且规范小写。
2. 删掉从脚手架或上游带过来的原 `author`（姓名/邮箱）、赞助链接、无效 CI workflow，检查 Issue 模板与多语言文案无残留旧品牌名。

### 附：推送与发版 4 条防踩坑纪律
1. **提交邮箱用 noreply**：在公开仓配置 GitHub 隐私邮箱（`<id>+<username>@users.noreply.github.com`），绝不把个人邮箱写进公开 commit 历史。
2. **本地私有笔记进 `.git/info/exclude`**：连文件名都不想在 `.gitignore` 里暴露的草稿，写入 `.git/info/exclude`。
3. **把「语义隐私审查」前置到 `git push` 之前**：每次 `git push` 前对着完整改动做一次自然语言通读，排查真实用户输入、私聊文案、个人短链、截图角落（账号、IP、标签页）和图片 EXIF 元数据。
4. **演示数据与发版说明**：公开截图使用合成演示数据；Release 说明只写用户可感知的变化，不夹带本机路径和开发试错流水账。

---

## 技术细节与命令行使用

### 1. 一键扫描本地仓库

```bash
bash /path/to/vibecoding-privacy-guard/scripts/audit.sh --repo /path/to/your-repo
```

常用参数：
- `--strict`：把 Warning（例如未配置 noreply 提交邮箱）也按失败退出。
- `--extra-regex 'private-domain|device-did'`：附加自定义私人关键词专项扫描。
- `--allow-domains 'api\.day\.app|docs\.python\.org'`：在测试或示例文件里额外放行可信域名。
- `--gitleaks`：若本机装有 `gitleaks`，顺带执行全量 Git 历史高熵扫描。

### 2. 安装为 Git `pre-push` 拦截钩子

```bash
cp hooks/pre-push.sample /path/to/your-repo/.git/hooks/pre-push
chmod +x /path/to/your-repo/.git/hooks/pre-push
```

### 3. AI 规则模板与 Agent Skill
- 防呆规则片段：[prompts/AGENTS.snippet.md](./prompts/AGENTS.snippet.md)
- 推前语义隐私审查 Prompt：[prompts/review-prompt.md](./prompts/review-prompt.md)
- Agent Skill：[skills/vibecoding-privacy-guard/SKILL.md](./skills/vibecoding-privacy-guard/SKILL.md)

### 实测矩阵

| 环境 | 状态 |
|---|---|
| macOS（`zsh` / BSD 工具链） + `tests/test_audit.sh` 自测套件 | ✅ 已实测 |
| Linux（`bash` / GNU coreutils） | ⚠️ 语法兼容，未在此环境实测 |
| Windows Git Bash | ⚠️ 未实测 |

### 开源协议

基于 [MIT License](./LICENSE) 开源。
