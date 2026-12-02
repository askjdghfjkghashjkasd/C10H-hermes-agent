# C10H · 安装并驾驭 Hermes —— 交付索引

**学号**：2025105400130
**挑战**：C10H 安装并驾驭 Hermes
**结论一句话**：Hermes 已完整安装并可被 CLI 正常调度，但**推理链路当前不可用**——`.env` 里两把 API key 是同一个无效值，实测 5 次调用全部失败。安装是"已完成"，"驾驭"卡在一把有效 key 上，我没有用编造的运行结果掩盖这一点。

## 交付物

| 文件 | 内容 | 性质 |
|---|---|---|
| `2025105400130_C10H_Hermes安装与配置记录.md` | 版本、安装方式、目录结构、config.yaml 全量解读、组件状态 | 客观事实 |
| `2025105400130_C10H_排错与能力实测.md` | 6 次真实调用记录、根因三角验证、能力边界清单、P3394 接入路径 | 实测证据 |
| `2025105400130_C10H_AI日志.md` | 与 AI 协作过程、3 次 AI 判断错误及纠偏 | 过程记录 |
| `probe/` | 探测脚本与命令输出原始文件 | 原始证据 |

## 核心发现（三条）

1. **安装是完整的，不是残缺的**：v0.21.2，git 方式安装，Python 3.11.16，60+ 子命令，配置版本 v44，状态库 2.4MB（有历史会话）。
2. **推理链路是断的**：`DEEPSEEK_API_KEY` 与 `FIREWORKS_API_KEY` 值完全相同（前缀 `sk-b1…e4f8`，35 字符），DeepSeek 与 Fireworks 官方接口双双返回 401 "api key invalid"。这不是模型名问题，是 key 本身无效。
3. **"驾驭"已到的边界**：配置层完全可控（status/config/doctor 均可调度），任务层被 key 卡死。免密钥通路 `opencode-free` 的 4 个模型实测也不可用（1 个返回 400，3 个超时无响应）。

## 恢复"驾驭"的三条路径（任选其一）

- **A 换一把有效 key**：编辑 `C:\Users\Lenovo\AppData\Local\hermes\.env`，替换 `DEEPSEEK_API_KEY`（与 `FIREWORKS_API_KEY` 不要复用同一个值）。改完后跑 `hermes -z "1+1=?"` 应输出 `2`。
- **B 走 OAuth 免 key**：`hermes portal`（Nous Portal）或 `hermes model` 选 OpenAI Codex / Qwen OAuth，当前四类 OAuth 全部 `not logged in`。
- **C 换已部署的模型**：`hermes model` 里选一个当前账号真实可用的部署，而不是配置里写的 `accounts/fireworks/models/kimi-k2p6`（该模型 404）。

## 本交付未做的事（如实说明）

- **未修改用户的持久配置**。所有模型切换都用 `--provider` / `-m` 单次生效，`config.yaml` 与 `.env` 保持原样。改别人的凭据需要本人授权。
- **未启动 P3394 网关**。Hermes 以 `P3394_AGENT=hermes` 注册后，CogSeed 会把它当对等 Agent 派任务；但 key 无效时它收到任务也只会返回推理错误。此时启动等于挂一个必然失败的节点，故只交付接入路径（见排错文档 §4），待 key 到位后 3 条命令即可联通。
- **未做 `hermes update`**。版本提示有可用更新，但更新会改动 git 安装目录；在推理链路未通前升级，无法验证升级是否成功，属于徒增变量。
