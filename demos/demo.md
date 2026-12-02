# Demo：驾驭 Hermes Agent

本 demo 分两部分，**全部来自本机真实执行**，无编造输出：

- **Part A｜控制面 demo（已跑通）**：证明「装好了、能指挥、能力边界清楚」
- **Part B｜推理 demo（受阻，附原始错误）**：证明「卡在哪、为什么不是配置问题」

复跑脚本：`demos/rerun-demo.ps1`

---

## Part A｜控制面 demo（真实输出）

### A1. 我是谁：版本自证

```powershell
PS> hermes --version
Hermes Agent v0.21.2 (2026.9.11) · upstream 5eb99eb2
Update available — run 'hermes update'
```

### A2. 我在什么形态下运行

```powershell
PS> hermes status
◆ Environment
  Project:      C:\Users\Lenovo\AppData\Local\hermes\hermes-agent
  Python:       3.11.16
  .env file:    ✓ exists
  Model:        accounts/fireworks/models/kimi-k2p6
  Provider:     Fireworks AI

◆ Terminal Backend
  Backend:      local
  Sudo:         ✗ disabled

◆ Gateway Service
  Status:       ✗ stopped
  Manager:      manual process

◆ Scheduled Jobs     Jobs: 0
◆ Sessions           Active: 0
```

完整输出见 `evidence/status.txt`（8272 B）。

### A3. 它会什么：技能清单

```powershell
PS> hermes skills list
0 hub-installed, 51 builtin, 3 local — 54 enabled, 0 disabled
```

节选（按类别）：

| 类别 | 代表技能 |
| --- | --- |
| autonomous-ai-agents | `hermes-agent`、`claude-code`、`codex`、`opencode`、`computer-use` |
| software-development | `github`、`spike`、`systematic-debugging`、`test-driven-development`、`codebase-inspection`、`requesting-code-review` |
| research | `grounded-citations`、`arxiv`、`competitor-news-monitor`、`llm-wiki` |
| productivity | `xlsx`、`docx`、`pdf`、`powerpoint`、`notion`、`google-workspace`、`meeting-action-items` |
| creative | `architecture-diagram`、`p5js`、`manim-video`、`humanizer` |
| web / media / email | `blocked-page-recovery`、`youtube-content`、`gif-search`、`email-inbox-triage` |

本地 3 个（`local` 来源）：`chinese-competition-p…`、`competition-ppt-decks`、`contest-deck` —— 说明技能目录支持本地扩展，不是只能吃内置集。

### A4. 它有没有在偷偷跑活

```powershell
PS> hermes cron list
No scheduled jobs.
Create one with 'hermes cron create ...' or the /cron command in chat.
```

无后台定时任务、无活跃会话 —— 运行形态是「手动拉起、按需执行」，不存在隐形占用。

### A5. 体检：5 项告警 = 5 个可执行待办

```powershell
PS> hermes doctor
Found 5 issue(s) to address:
  1. web workspace has 15 npm vulnerabilities
  2. ui-tui workspace has 6 npm vulnerabilities
  3. Check DEEPSEEK_API_KEY in .env
  4. Check FIREWORKS_API_KEY in .env
  5. Run 'hermes setup' to configure missing API keys for full tool access
```

**这一步是「驾驭」的核心证据**：不是把 CLI 跑起来就算会用，而是能把体检输出翻译成「构建期依赖审计 / 阻断推理的密钥 / 非必需能力缺口」三类优先级不同的动作。完整输出见 `evidence/doctor.txt`（10594 B）。

---

## Part B｜推理 demo（受阻，原始错误）

### B1. 默认模型（Fireworks）

```powershell
PS> hermes -z "用三句话解释：AI Agent 的 tool calling 是什么，为什么它比纯文本生成更适合做工程任务。" --usage-file demos\usage-01.json
HTTP 404: Model not found, inaccessible, and/or not deployed
```

### B2. 换 DeepSeek 复验

```powershell
PS> hermes -z "<同一问题>" --model deepseek-chat --provider deepseek --usage-file demos\usage-01.json
HTTP 401: Authentication Fails, Your api key: ****e4f8 is invalid (request_id: a6293b69-605e-40f6-a9b0-bb7c25a6f5c0)
```

### B3. 绕过 Hermes 直连供应商，排除 CLI 层问题

```powershell
PS> Invoke-RestMethod "https://api.fireworks.ai/inference/v1/models" -Headers @{Authorization="Bearer <FIREWORKS_API_KEY>"}
ERR 远程服务器返回错误: (401) 未经授权。
```

三家交叉验证的结论：

| 层级 | 观察 | 判断 |
| --- | --- | --- |
| CLI 层 | 参数被正确解析、usage 文件被写出 | 正常 |
| Hermes 适配层 | 分别打向 Fireworks 与 DeepSeek，错误码来自上游 | 正常 |
| 供应商层 | Fireworks 401 / DeepSeek 401 / 模型 404 | **密钥本身无效或无模型权限** |

### B4. usage 记录（失败也会落盘，这是可审计性的证据）

```json
{
  "api_calls": 1,
  "completed": false,
  "failed": true,
  "model": null,
  "input_tokens": null,
  "output_tokens": null
}
```

`api_calls=1` 说明请求确实发出去了，`failed=true` 说明在鉴权阶段就返回，没有产生 token 计费。

---

## 补跑 Part B 的方法（一条命令）

换一个有效密钥后执行：

```powershell
powershell -ExecutionPolicy Bypass -File demos/rerun-demo.ps1
```

脚本会：① 跑 `--version` / `status` / `doctor`；② 跑一次 `-z` 提问并写 `demos/usage-02.json`；③ 把三段输出同时追加到 `demos/demo-run.log`。成功时 `usage-02.json` 里会出现真实的 `input_tokens` / `output_tokens` 与 `completed: true`，可直接作为推理 demo 的证据。

---

## 诚实声明

本仓库 **没有** 模型对话的示例输出。原因不是没装好、也不是没配，而是当前两把密钥都被供应商判定无效，无法取得任何真实生成结果。把失败当失败记录，比贴一段来路不明的"示例输出"更符合工程要求；`rerun-demo.ps1` 已把补齐路径缩短为一条命令。
