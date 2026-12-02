# AI 日志（C10H）

> 时间：2026-12-02 · 环境：Windows / PowerShell / Hermes Agent v0.21.2
> 记录方式：按「我让 AI 做什么 → AI 实际做了什么 → 结果 → 修正」逐条留痕。

## 1. 任务拆解（AI 先出计划，人再决定）

我给 AI 的原始要求是：「装好 Hermes Agent 并给出安装记录、配置说明、demo、AI 日志」。

AI 先把它拆成四步，而不是立刻开跑：

| 步骤 | 目标 | 判定标准 |
| --- | --- | --- |
| S1 | 确认是否已安装、版本与安装方式 | `hermes --version` 有版本号且与安装目录一致 |
| S2 | 核对配置：模型/provider/密钥/插件 | 能从 `config.yaml` 与 `status` 读出完整链路 |
| S3 | 跑一次最小推理 demo | 返回真实回答 + usage 记录 |
| S4 | 体检并写文档 | `doctor` 输出能翻译成可执行待办 |

这个拆法的价值：**S3 是唯一会因外部依赖（密钥）失败的步骤**，把它单独隔离，即使失败也不会阻塞 S1/S2/S4 的交付。

## 2. 执行记录

### 2.1 S1 安装核查

- AI 动作：定位可执行文件、读版本、核对安装目录结构。
- 实测：`hermes.exe` 47616 B；`v0.21.2 (2026.9.11) · upstream 5eb99eb2`；安装方式 `git`；Python `3.11.16`。
- 结论：已安装且一致，无需重装。

### 2.2 S2 配置核对

- AI 动作：读 `config.yaml` 模型段；读 `.env` 的**变量名与长度**（不输出值）；跑 `hermes status`。
- 实测：`model.default = accounts/fireworks/models/kimi-k2p6`、`provider = fireworks`、`base_url = https://api.fireworks.ai/inference/v1`、`api_mode = chat_completions`；`.env` 中 `FIREWORKS_API_KEY` 与 `DEEPSEEK_API_KEY` 各 35 字符。
- 我在这里要求 AI 做了一件关键的事：**只报变量名和长度，不许把密钥贴进聊天或文档**。AI 照做，并在文档里统一用 `<REDACTED>`。

### 2.3 S3 推理 demo —— 本次唯一的失败点

三次尝试，逐级排除：

| # | 动作 | 结果 | AI 的判断 |
| --- | --- | --- | --- |
| 1 | `hermes -z "<提问>" --usage-file demos\usage-01.json` | `HTTP 404: Model not found, inaccessible, and/or not deployed` | 可能是模型名写错或账号无该模型权限 |
| 2 | 换 `--model deepseek-chat --provider deepseek` | `HTTP 401: Authentication Fails, Your api key: ****e4f8 is invalid` | 换 provider 后仍未通过鉴权 → 指向密钥本身 |
| 3 | 绕过 Hermes，直连 `GET /inference/v1/models` | `401 未经授权` | **排除 Hermes 适配层问题，确认是供应商侧拒绝** |

- `usage-01.json` 落盘内容：`api_calls=1`、`failed=true`、`completed=false`、tokens 全为 `null` —— 证明请求发出过、在鉴权阶段失败、无计费。
- 我在这里做了一个决定：**不接受 AI 用"示意性输出"顶替 demo**。理由是一次没跑通的调用，用编造的回答填上，等于把未知伪装成已知。
- 因此最终交付里，demo 分成「Part A 控制面（真实跑通）」与「Part B 推理（真实失败 + 原始错误）」两部分，并附 `rerun-demo.ps1`，换密钥后一条命令补齐。

### 2.4 S4 体检

- AI 动作：跑 `hermes doctor`，把输出整理成 5 项 issue 并按「是否阻断运行」分类。
- 结果：③④（两个密钥）阻断推理；①②是构建期 npm 审计，不影响运行；⑤是可选项缺口。
- AI 额外做了 `hermes skills list`（54 enabled / 0 disabled）与 `hermes cron list`（0 jobs），用来证明「能力边界」和「没有隐形后台任务」。

## 3. AI 的两次自我修正

### 修正一：不再用「重装」解释一切

第一轮 AI 倾向于建议 `hermes update` / 重装来解决 404。核对后发现：`doctor` 已判定版本文件一致、虚拟环境正常、配置版本最新（v44），问题在鉴权不在安装。**修正动作**：把「重装」从建议里删掉，改为「换 provider / 换密钥 → `hermes doctor` 复验」。

### 修正二：把 demo 从「一次对话」改成「可复跑的脚本」

最初的 demo 设想是贴一段终端对话。失败后改为 `rerun-demo.ps1`：脚本自动跑 4 条命令、写 `usage-02.json`、并在末尾直接打印 `PASS/FAIL` 判定。这样交付的不只是「我跑过」，而是「任何人都能在自己机器上验证」。

## 4. AI 参与度评估

| 环节 | AI 贡献 | 人类判断点 |
| --- | --- | --- |
| 拆解 | 高：把 4 类交付物映射到 4 个可验证步骤 | 认可拆解，追加「demo 必须真实」约束 |
| 执行 | 高：命令编写、输出解析、错误归因 | 无 |
| 决策 | 中：给出候选方案（换 provider / 重装 / 换密钥） | **决定不编造 demo**，改为部分交付 + 复跑脚本 |
| 文档 | 高：结构化整理 doctor/status 输出、脱敏 | 抽查脱敏是否彻底 |

## 5. 复盘要点

1. **失败要留下错误码**：`404` 与 `401` 是两个完全不同的故障域，贴原文比转述"跑不通"有用得多。
2. **隔离会失败的步骤**：S3 单独成段，失败不污染 S1/S2/S4。
3. **脱敏是硬约束**：AI 读 `.env` 时只允许报变量名与长度。
4. **可复跑 > 一次性证据**：脚本比截图更能证明「这套东西真的能跑」。
