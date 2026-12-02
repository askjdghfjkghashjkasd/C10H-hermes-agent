# C10H 安装并驾驭 Hermes Agent

本仓库是 C10H 挑战的交付物，记录一次在本机（Windows）真实完成的 **Hermes Agent 安装 → 配置核对 → 诊断 → 控制面驾驭** 全过程，并如实记录模型推理链路受阻的原因与复跑方式。

## 交付物索引

| 要求 | 文件 | 说明 |
| --- | --- | --- |
| 安装记录 | `docs/安装记录.md` | 版本、安装目录、安装方式、运行时依赖、可复核命令 |
| 配置说明 | `docs/配置说明.md` | `config.yaml` 脱敏结构、provider/model、插件与消息平台状态、密钥状态表 |
| demo | `demos/demo.md` + `demos/rerun-demo.ps1` | 控制面 demo 的真实输出；一条命令即可在本机复跑 |
| AI 日志 | `docs/AI日志.md` | AI 参与了什么、哪一步被卡住、如何定位与修正 |
| 附加 | `docs/AAR.md`、`evidence/` | 复盘与原始证据（doctor / status 原始输出） |

## 关键结论（先看这里）

1. **安装可用**：Hermes Agent `v0.21.2 (2026.9.11) · upstream 5eb99eb2`，git 方式安装，Python `3.11.16`，`hermes doctor` 的 Python 环境、配置版本、目录结构、外部工具项全部通过。
2. **控制面可用**：`--version` / `status` / `doctor` / `skills list` / `cron list` 均能真实执行并返回结构化结果（54 个技能已启用、0 个定时任务）。
3. **推理链路不可用（如实记录）**：两个已配置的模型供应商密钥都被**对方服务器**判定无效：
   - Fireworks：`HTTP 404: Model not found, inaccessible, and/or not deployed`
   - DeepSeek：`HTTP 401: Authentication Fails, Your api key: ****e4f8 is invalid`
   因此本仓库**没有**伪造的模型对话输出；demo 分「控制面（已跑通）」与「推理（受阻，附原始错误码）」两部分，补一个有效密钥后可用 `demos/rerun-demo.ps1` 直接补齐推理 demo。
4. **驾驶结论**：Hermes 的价值在于「CLI 是控制面、技能是能力边界、网关与服务是运行形态」。本次通过 `doctor` 的 5 项告警反推出「密钥 / 可选依赖 / 构建期依赖审计」三类待办，这比跑通一次对话更能说明是否真正掌控了这套 Agent。

## 目录结构

```
C10H-hermes-agent/
├─ README.md
├─ docs/
│  ├─ 安装记录.md
│  ├─ 配置说明.md
│  ├─ AI日志.md
│  └─ AAR.md
├─ demos/
│  ├─ demo.md              # 控制面 demo 真实输出 + 推理受阻记录
│  ├─ rerun-demo.ps1       # 一键复跑
│  └─ usage-01.json        # hermes --usage-file 产出的 usage 记录
└─ evidence/
   ├─ doctor.txt           # hermes doctor 原始输出（10594 B）
   └─ status.txt           # hermes status 原始输出（8272 B）
```

## 复现

```powershell
# 1. 版本与安装位置
hermes --version

# 2. 配置与环境诊断（原始输出已存 evidence/doctor.txt）
hermes doctor

# 3. 运行形态与能力清单
hermes status
hermes skills list
hermes cron list

# 4. 补齐推理 demo（需先换一个有效密钥）
powershell -ExecutionPolicy Bypass -File demos/rerun-demo.ps1
```

> 密钥不进入仓库。`config.yaml` 与 `.env` 中的敏感值在文档中一律脱敏为 `<REDACTED>`。
