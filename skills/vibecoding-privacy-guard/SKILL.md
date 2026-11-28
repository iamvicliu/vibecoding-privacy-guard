---
name: vibecoding-privacy-guard
description: 当准备将项目开源到 GitHub、推送公开分支/PR、发布 Release、做隐私脱敏体检，或给任意 Git 仓库安装 pre-push 门禁时触发（Audit any Git repo for privacy, secrets, AI hidden dirs, and open-source readiness before pushing）。
---

# VibeCoding Privacy Guard（开源前隐私与合规防线）

每次新建公开仓库、向公开分支/PR 推送、发布 Release，或对任意项目做公开发布体检时，按本流程执行。

## 一、定位本地审计工具（按优先级）

1. **优先调用全局命令**：`privacy-guard --repo <target-repo> --strict`（或 `vibecoding-privacy-guard`）。
2. **其次读取全局环境变量**：
   - `bash "$VIBECODING_PRIVACY_GUARD_SCRIPT" --repo <target-repo> --strict`
   - 或 `bash "$VIBECODING_PRIVACY_GUARD_DIR/scripts/audit.sh" --repo <target-repo> --strict`
3. **回退到仓库自身路径**：在 `vibecoding-privacy-guard` 仓内直接运行 `bash scripts/audit.sh --repo <target-repo> --strict`。

> 若以上均尚未安装，引导用户在该工具仓根目录执行一次 `bash scripts/install-local.sh` 即可全局生效。

## 二、标准执行 4 步

1. **Step 1：自动化硬扫描**
   - 运行 `privacy-guard --repo <target-repo> --strict`（若仅在仓内调用则用 `"$VIBECODING_PRIVACY_GUARD_SCRIPT"`）。
   - 按项目实际情况组合常用参数：
     - `--extra-regex '<private-domain|did>'`：补充项目特有私密域名或设备标识正则。
     - `--allow-domains '<domain1|domain2>'`：在测试/示例外链白名单中额外放行已核实的域名。
     - `--ignore-path '<path-regex>'`：仅跳过 Check 1（如团队刻意共享的 `.vscode/`）与 Check 2（合法大文件），**绝不跳过 Check 3 密钥与 Check 4 外链检查**。
     - `--allow-secret-regex '<safe-line-regex>'`：仅放行已人工审核确认的代码判断句（如 PEM 头检测语句）或合成脱敏用例假串。
     - `--gitleaks`：若本机已安装 `gitleaks`，顺带执行全历史高熵扫描。

2. **Step 2：推前语义隐私审查（必须手动通读）**
   - 正则无法识别粘贴进测试或文档的真实自然语言对话、隐含真实身份的上下文或截图角落信息。
   - 通读 `git -C <target-repo> diff origin/main...HEAD`（或已暂存 / 新提交的改动）：
     - 核查单元测试、Mock、Fixture 与示例文档中**零真实用户输入原话**、**零个人社交主页/短链**、**零真实业务账号或内部项目代号**；
     - 核查截图仅使用演示数据，角落无私人账号/IP/浏览器标签页，并剥离敏感图片 EXIF。

3. **Step 3：四步开源合规复核**
   - **文案与双语**：功能与用户视角在前、技术细节用 `---` 隔开放后；公开仓 `README.md` 与 GitHub `About` 简介默认使用纯简体中文，顶部放 `[English](./README_EN.md)` 纯英文切换，严禁中英混杂；未在真机实测的组合必须标 `⚠️ 未实测`。
   - **隐私清零**：零真实家目录路径、个人邮箱、API 密钥、Cookie/JWT、私有 IP/域名、AI 隐藏目录（`.claude/`、`.cursor/`、`.codex/`、`.vscode/`）、SourceMap（`*.map`）及真实 `.env` 文件；测试/示例目录外链严格受白名单约束。
   - **版权与商标**：保留上游 `LICENSE` 与商标声明，涉及第三方设备或品牌时注明无官方关联。
   - **标识与卫生**：应用标识与 URL Scheme 小写一致；Git 提交邮箱使用 GitHub `noreply` 地址。

4. **Step 4：按需为项目安装 `pre-push` 门禁**
   - 标准 Git 仓：
     ```bash
     cp "$VIBECODING_PRIVACY_GUARD_DIR/hooks/pre-push.sample" <target-repo>/.git/hooks/pre-push
     chmod +x <target-repo>/.git/hooks/pre-push
     ```
   - 如目标仓将 `VIBECODING_PRIVACY_GUARD_SCRIPT` 写成当前已安装路径且仅单仓自定义参数，保留原有清晰拦截逻辑；若目标仓使用自定义 `core.hooksPath`（如 `.vite-hooks/_`），把钩子放到对应调度目录并将自定义 `pre-push` 加入 `.git/info/exclude`，避免污染工作区。

## 三、交付前红线

- 任何公开提交、推送、修改仓库描述/Topics 或发布 Release 前，先列出扫描通过汇总（`PASS/WARN/FAIL`）、待改动文件清单与核心 Diff 摘要请用户确认后再推送。
