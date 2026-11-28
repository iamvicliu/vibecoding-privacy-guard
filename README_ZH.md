[English](./README.md) | [简体中文](./README_ZH.md)

# oss-privacy-guard

> 专为开源维护者与 Vibe Coding / AI 编程时代打造的「发布前四步隐私与合规防线」：集发布前核查清单、零依赖一键扫描 CLI、Git `pre-push` 拦截钩子、AI 防呆规则片段与 Agent Skill 于一体。

## 为什么做这套规范（针对 Vibe Coding 时代的真实痛点）

> **核心原则**：只要推到公开仓库的**任意分支或 PR**（哪怕还没合进 `main`），commit 在远端就已经公开可见，而且即便之后 `force-push` 也未必能清掉缓存与抓取器。**必须在 `git push` 之前全仓扫描并清理干净**。

- **专门补上 AI 编程的“回归测试泄密”盲区**：AI 修完实机 bug 写回归单测时，极易把真实聊天原句、个人社交短链或抓包原文直接抄进单测 fixture——既不是 `sk-` 密钥也不是 `/Users/<you>` 路径，传统正则 100% 放行。本工具通过**测试目录外部 URL 白名单硬拦截 + 推前语义 diff 审查**精准堵住该漏洞。
- **零依赖跨平台扫描脚本（`scripts/audit.sh`）**：兼容 macOS 与 Linux 原生命令行工具，自动扫描敏感跟踪文件、AI 工具隐藏目录（`.claude/`、`.cursor/`、`.codex/`、`.vscode/`）、SourceMap（`*.map`）、`>1MB` 大文件、常见密钥/本机路径/个人邮箱、测试外链白名单与 Git noreply 邮箱。
- **即插即用的 AI 防呆规则与 Skill**：可直接复制到 `AGENTS.md` / `CLAUDE.md` / `.cursorrules`，或加载 `skills/oss-privacy-guard/SKILL.md`，让 AI 写测试和推送前自动脱敏自查。

## GitHub 公开发布前「四步隐私与合规核查清单」

### 第一步：文案与体验核查
1. **结构清晰**：README 开头一句话讲清项目定位与差异化；功能亮点与使用场景放前面，技术实现细节放后面（用 `---` 分隔）。
2. **双语规范**：中英文 README 不要在同一行中英混写，建议分文件顶部互链或分章排版（英文在前、中文在后）。
3. **安装无障碍**：写清前置设备/环境、下载与安装步骤；若分发未签名的桌面客户端，顺带说明放行方式（如 macOS「系统设置 → 仍要打开」或 `xattr -dr com.apple.quarantine ...`）。
4. **实事求是**：只在部分设备或平台跑通的，未真机验证的功能用醒目的 `⚠️ 未实测` 单独标注，不与已验证项混排。

### 第二步：隐私与敏感信息核查（个人信息零残留 + Vibe Coding 防呆）
1. **路径与邮箱脱敏**：测试/示例里的本机路径一律用 `/Users/me`、`/Users/chen`、`/home/user` 等占位；示例邮箱用 `alice@example.com` 等虚构地址。
2. **密钥、非标准凭证与私人标识清零**：确保以下内容全仓零残留（示例仅使用明显假占位符）：
   - **常见前缀密钥**：`sk-`、`ghp_`、`xox[baprs]-`、`AKIA...`、`AIza...`、`Bearer ...`、`-----BEGIN ... PRIVATE KEY-----`
   - **无固定前缀凭证**：平台 Cookie、JWT、Session Token、自建服务随机 Token（建议首次公开或大改动前跑全历史熵值扫描 `gitleaks detect --source . --verbose`，并在公开仓库开启 GitHub 的 **Secret Scanning + Push Protection**）
   - **私人与设备信息**：真实公网/内网 IP、私有域名、设备 DID/序列号、公司名、真实人名（含老板/同事）、手机号、社交账号 ID。
3. **私有文件、AI 工具目录与构建产物隔离**：
   - 严禁提交 `.env`、`.db`、`.sqlite`、`.jsonl`、`.log`、`.key`、`.pem`、开发日志/TODO，仅提交 `.env.example` 模板；
   - 严禁提交 AI 编程工具在项目下生成的隐藏目录与配置（`.claude/`、`.cursor/`、`.codex/`、`.vscode/`、本地 MCP 配置）；
   - 严禁提交 `*.map`（SourceMap，可还原源码）、含敏感配置的构建产物、`>1MB` 大文件与 `.DS_Store` / `Thumbs.db`。
4. **回归用例与 Mock 脱敏铁律（防 AI 抄入真实聊天/短链）**：
   - 严禁把实机复现 bug 时的**真实聊天原句、真实个人社交主页/短链、真实项目名或抓包原文**写进单元测试、Mock、Fixture 或示例文件；
   - 构造回归用例只保留触发 bug 的结构特征（如“短链 + 双空格 + 中文”），链接改为 `https://example.com/u/demo1`，文本改为合成占位句（如 `XYLOPHONE_CANARY_42`、`test-session-uuid-001`）。
5. **测试与示例目录「外部 URL 白名单硬拦截」**：
   - 在 `*test*`、`*spec*`、`*mock*`、`*fixture*`、`examples/`、`*.example` 中出现任何 `http(s)://`，**只允许标准占位/本地白名单**（`localhost`、`127.0.0.1`、`0.0.0.0`、`example.com/org/net`、`www.w3.org`、`json-schema.org`），其他任何外部域名或短链一律报警清零。

### 第三步：合规与版权核查
1. **许可证与署名**：基于 MIT 等开源项目二次开发时，保留上游 `LICENSE` 与原有版权署名，并清晰标注自己的版权行（`Based on ...`）。
2. **商标与非官方声明**：涉及第三方硬件、平台、品牌或协议时，保留必要商标声明，并在 README 明确写清「本项目与 XX 官方无任何隶属、授权或关联关系」，不冒充官方或暗示认可。

### 第四步：品牌与标识一致性核查
1. **全仓标识统一**：仓库名、产品名、包名、URL、自定义协议 scheme（如 `myapp://`）与 bundle ID（如 `com.example.myapp`）保持一致且规范小写。
2. **清理模板残留**：删掉从上游或脚手架带过来的原 `author`（姓名/邮箱）、赞助链接（`funding`）、无效 CI workflow，检查 Issue 模板与多语言文案里没有残留其他项目品牌。

### 附：推送与发版 4 条防踩坑纪律
1. **提交邮箱用 noreply**：在公开仓配置 GitHub 隐私邮箱（`<id>+<username>@users.noreply.github.com`），避免把私人邮箱永久写进公开 commit 记录。
2. **本地私有笔记进 `.git/info/exclude`**：不想公开、甚至不想在 `.gitignore` 里暴露文件名的本地草稿/日志，写入 `.git/info/exclude` 隐藏。
3. **把「语义隐私审查」前置到 `git push` 之前**：不要等提完 PR 再审——每次 `git push` 前专门对着待推 `git diff` 做一次自然语言通读，排查正则抓不住的疑似真实用户输入、私聊文案、个人短链、真实业务名，以及截图角落残留（账号、IP、标签页）和图片 EXIF 元数据。
4. **演示数据与发版说明**：公开截图使用合成演示数据；Release 说明只写用户可感知的变化，不夹带本机路径和开发试错流水账。

---

## 快速开始

### 1. 一键审计任意本地 Git 仓库

```bash
bash /path/to/oss-privacy-guard/scripts/audit.sh --repo /path/to/your-repo
```

常用参数：
- `--strict`：把 Warning（例如未配置 noreply 提交邮箱）也按失败处理（返回非零退出码）。
- `--extra-regex 'private-domain|device-did'`：附加自定义私人关键词专项扫描。
- `--allow-domains 'api\.day\.app|docs\.python\.org'`：在测试或示例文件里额外放行可信域名。
- `--gitleaks`：若本机安装有 `gitleaks`，顺带执行全量 Git 历史高熵扫描。

### 2. 安装为 Git `pre-push` 自动拦截钩子

```bash
cp hooks/pre-push.sample /path/to/your-repo/.git/hooks/pre-push
chmod +x /path/to/your-repo/.git/hooks/pre-push
```

### 3. 接入 AI 编程规则与 Agent Skill

- 把 [prompts/AGENTS.snippet.md](./prompts/AGENTS.snippet.md) 复制到你的 `AGENTS.md`、`CLAUDE.md` 或 `.cursorrules`。
- 每次推公开分支或发 PR 前，让 AI 执行一次 [prompts/review-prompt.md](./prompts/review-prompt.md) 做自然语言语义审查。
- 或将 [skills/oss-privacy-guard/SKILL.md](./skills/oss-privacy-guard/SKILL.md) 装为 Agent Skill。

## 实测矩阵

| 环境 | 状态 |
|---|---|
| macOS（`zsh` / BSD 工具链） + `tests/test_audit.sh` 自测套件 | ✅ 已实测 |
| Linux（`bash` / GNU coreutils） | ⚠️ 语法兼容，未在此环境实测 |
| Windows Git Bash | ⚠️ 未实测 |

## 开源协议

基于 [MIT License](./LICENSE) 开源。
