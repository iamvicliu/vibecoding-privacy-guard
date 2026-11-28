简体中文 | [English](./README_EN.md)

# vibecoding-privacy-guard

> 专为 AI 辅助编程时代打造的「GitHub 开源前四步隐私与合规防线」：自动拦截 AI 写回归测试时顺手抄进去的真实聊天记录、个人社交短链、私钥、AI 隐藏目录与源码映射文件，配齐核查清单、零依赖扫描脚本、Git `pre-push` 钩子与编程助手规则模板。

## 为什么做它

> **核心原则**：只要推到公开仓库的**任意分支或 PR**（哪怕还没合进 `main`），记录在远端就已经公开可见；就算事后强推覆盖，也未必能清掉缓存与抓取备份。**所有检查必须在 `git push` 之前完成**。

- **专治 AI 编程最隐蔽的翻车点**：编程助手修完实机故障写单元测试时，经常把真实聊天原句或个人短链直接粘进测试样本——既不是 `sk-` 密钥，也不是本机路径，传统正则检查完全放行。这套防线通过**测试目录外部链接白名单硬拦截**和**推送前语义审查**直接堵死这个缺口。
- **即拿即用的核查与自动拦截**：包含零依赖命令行扫描脚本、Git 推前拦截钩子、可直接粘进项目规则文件的防呆铁律，以及可复用技能文档。

## 让你的编程助手一键接入（推荐）

### 方式 A：装成「全局技能 + 全局命令」（装一次，所有项目通用）

把本仓库下载到本地后，直接把下面这段话发给你常用的 AI 编程助手：

```text
请先阅读 vibecoding-privacy-guard 的 README.md，运行 bash scripts/install-local.sh 把它安装为本机的全局 Skill、全局命令（privacy-guard）与全局环境变量，并在完成后做一次自测验证。
```

也可以自己在终端执行一条命令完成注册：

```bash
bash scripts/install-local.sh
```

装好之后，全电脑任何目录下都可以直接用：
- **随时一键体检**：切到任意 Git 仓库执行 `privacy-guard --strict`；
- **随时喊助手审查**：在 Claude Code、Codex、Antigravity、Cursor 等助手的新会话里直接说「用 `vibecoding-privacy-guard` 技能审查当前仓库，准备开源」；
- **给新仓库装防推门禁**：直接引用全局变量 `cp "$VIBECODING_PRIVACY_GUARD_DIR/hooks/pre-push.sample" .git/hooks/pre-push && chmod +x .git/hooks/pre-push`。

### 方式 B：只对单个项目接入

如果你只想临时审查手头这一个项目，直接把下面这段话发给 AI 编程助手：

```text
请先阅读 vibecoding-privacy-guard 的 README.md，把 prompts/AGENTS.snippet.md 的防呆铁律写入当前项目的 AI 规则文件，安装 hooks/pre-push.sample 为 Git pre-push 钩子，并用 scripts/audit.sh --strict 帮我做一次全仓体检。
```

## GitHub 公开发布前「四步隐私与合规核查清单」

### 第一步：文案与体验核查
1. **看懂再看原理**：说明文档开头一句话讲清痛点与优势；用户怎么用、有什么效果放前面，技术细节与手动命令放后面（用 `---` 分隔）。
2. **双语不混排**：默认提供纯简体中文 `README.md`，顶部放 `[English](./README_EN.md)` 链接独立纯英文文档；两份文档各自保持单一纯语种，严禁同一行或同一段中英文混杂（英文版也不得夹杂中文对话示例）。
3. **安装无障碍**：写清需要什么设备、前置条件与安装步骤；如有未签名桌面端，写清放行方式（例如 macOS「系统设置 → 仍要打开」或解除隔离属性命令 `xattr -dr com.apple.quarantine ...`）。
4. **实事求是**：没在真机跑通的功能用醒目的 `⚠️ 未实测` 单独标出，不与已测项混在一起。

### 第二步：隐私与敏感信息核查（个人信息零残留 + AI 编程防呆）
1. **路径与邮箱脱敏**：示例或测试里的本机路径一律用 `/Users/me`、`/Users/chen`、`/home/user` 等占位；示例邮箱用 `alice@example.com` 等虚构地址。
2. **密钥、非标准凭证与私人标识清零**：确保全仓零残留（示例仅用明显假占位符）：
   - **常见前缀密钥**：`sk-`、`ghp_`、`xox[baprs]-`、`AKIA...`、`AIza...`、`Bearer ...`、私钥块头；
   - **无固定前缀凭证**：平台 Cookie、JWT、会话令牌、随机口令（建议首次公开或大改动前跑全历史熵值扫描 `gitleaks detect --source . --verbose`，并在 GitHub 仓库开启秘密扫描与推送保护功能）；
   - **私人与设备信息**：真实公网或内网地址、私有域名、设备号与序列号、公司名、真实人名、手机号、社交账号编号。
3. **私有文件、AI 隐藏目录与构建产物隔离**：
   - 严禁提交 `.env`、`.db`、`.sqlite`、`.jsonl`、`.log`、`.key`、`.pem`、开发日志与待办清单，只提交 `.env.example` 模板；
   - 严禁提交编程助手在项目下生成的隐藏目录与配置（`.claude/`、`.cursor/`、`.codex/`、`.vscode/`、本地 MCP 配置）；
   - 严禁提交 `*.map` 源码映射文件、含敏感信息的构建产物、超过 `1MB` 的大文件，以及 `.DS_Store` / `Thumbs.db`。
4. **回归用例与模拟数据脱敏铁律**：
   - 严禁把实机复现故障时的**真实聊天原句、真实个人主页或社交短链、真实项目名或抓包原文**写进单元测试、模拟数据或示例文件；
   - 只保留触发故障的结构特征（例如“短链 + 双空格 + 中文”），链接改为 `https://example.com/u/demo1`，文本改为合成占位句（例如 `XYLOPHONE_CANARY_42`、`test-session-uuid-001`）。
5. **测试与示例目录「外部链接白名单硬拦截」**：
   - 在测试、模拟数据与示例文件里出现任何网页链接，**只允许标准占位与本地白名单**（`localhost`、`127.0.0.1`、`0.0.0.0`、`example.com/org/net`、`www.w3.org`、`json-schema.org`），其余外部域名或短链一律报警清零。

### 第三步：合规与版权核查
1. 保留上游开源协议 `LICENSE` 与原有版权署名，并清晰标注自己的版权行。
2. 涉及第三方硬件、平台或协议时，保留必要商标声明，并在文档末尾明确写清「本项目与相关官方无任何隶属、授权或关联关系」。

### 第四步：品牌与标识一致性核查
1. 仓库名、产品名、包名、自定义协议前缀（如 `myapp://`）与桌面/移动端应用标识（如 `com.example.myapp`）保持一致且规范小写。
2. 删掉从脚手架或上游带过来的原 `author` 信息、赞助链接、无效自动化配置，检查模板与多语言文案里没有残留旧项目品牌名。

### 附：推送与发版 4 条防踩坑纪律
1. **提交邮箱用隐私地址**：在公开仓配置 GitHub 隐私邮箱（`<id>+<username>@users.noreply.github.com`），绝不把个人邮箱写进公开提交历史。
2. **本地私有笔记写进 `.git/info/exclude`**：连文件名都不想在 `.gitignore` 里暴露的草稿，写入 `.git/info/exclude`。
3. **把「语义隐私审查」前置到推送之前**：每次 `git push` 前对着完整改动做一次自然语言通读，排查真实用户输入、私聊文案、个人短链、截图角落（账号、IP、浏览器标签页）与图片元数据。
4. **演示数据与发版说明**：公开截图使用合成演示数据；发版说明只写用户可感知的变化，不夹带本机路径和开发试错流水账。

---

## 技术细节与命令行使用

### 1. 一键扫描本地仓库

```bash
bash /path/to/vibecoding-privacy-guard/scripts/audit.sh --repo /path/to/your-repo
```

常用参数：
- `--strict`：把警告项（例如未配置隐私提交邮箱）也按失败退出。
- `--extra-regex 'private-domain|device-did'`：附加自定义私人关键词专项扫描。
- `--allow-domains 'api\.day\.app|docs\.python\.org'`：在测试或示例文件里额外放行可信域名。
- `--ignore-path '^(assets/demo\.png|\.vscode/settings\.json)$'`：仅对第 1 项与第 2 项检查放行已人工确认的路径（第 3、4 项仍照常必查）。
- `--allow-secret-regex 'is_pem_header_check|AKIA_DEMO_FIXTURE'`：对第 3 项检查放行已人工核实的无风险代码判断或模拟测试行。
- `--gitleaks`：若本机装有 `gitleaks`，顺带执行全量 Git 历史高熵扫描。

### 2. 安装为 Git `pre-push` 拦截钩子

```bash
cp hooks/pre-push.sample /path/to/your-repo/.git/hooks/pre-push
chmod +x /path/to/your-repo/.git/hooks/pre-push
```

### 3. 配套全局技能（Skill）、安装脚本与规则模板
- **一键本地全局安装**：运行 `bash scripts/install-local.sh` 会自动做三件事（全部幂等、支持重复运行）：
  1. 在 `~/.local/bin` 注册全局命令 `privacy-guard` 与 `vibecoding-privacy-guard`；
  2. 向 `~/.zshrc` / `~/.zprofile`（Linux 下为 `~/.bashrc` / `~/.profile`）追加全局环境变量 `VIBECODING_PRIVACY_GUARD_DIR` 与 `VIBECODING_PRIVACY_GUARD_SCRIPT`；
  3. 自动识别并注册全局 `vibecoding-privacy-guard` 技能（加 `--copy` 参数可复制实体文件，方便多设备工具同步）：

| 编程助手 / 工具 | 全局 Skill 存放目录 | 创建方法 |
|---|---|---|
| **Claude Code** | `~/.claude/skills/vibecoding-privacy-guard/` | 运行 `install-local.sh` 自动安装，或复制本仓 [skills/vibecoding-privacy-guard](./skills/vibecoding-privacy-guard/SKILL.md) 目录到该路径 |
| **Codex** | `~/.codex/skills/vibecoding-privacy-guard/` | 同上 |
| **Antigravity** | `~/.gemini/config/skills/vibecoding-privacy-guard/` | 同上 |
| **通用标准目录（Cursor / 多端共享）** | `~/.agents/skills/vibecoding-privacy-guard/` | 同上 |

- 防呆规则片段：[prompts/AGENTS.snippet.md](./prompts/AGENTS.snippet.md)
- 推前语义隐私审查提示词：[prompts/review-prompt.md](./prompts/review-prompt.md)
- 可复用技能源文件：[skills/vibecoding-privacy-guard/SKILL.md](./skills/vibecoding-privacy-guard/SKILL.md)
- 全局安装脚本：[scripts/install-local.sh](./scripts/install-local.sh)

### 实测矩阵

| 环境 | 状态 |
|---|---|
| macOS（`zsh` / BSD 工具链） + `tests/test_audit.sh` 自测套件 | ✅ 已实测 |
| Linux（`bash` / GNU coreutils） | ⚠️ 语法兼容，未在此环境实测 |
| Windows Git Bash | ⚠️ 未实测 |

### 开源协议

基于 [MIT License](./LICENSE) 开源。
