<p align="center"><img src="docs/images/logo.png" width="110" alt="Baton Mi"></p>

# Baton Mi · Windows（G83 本机）

在 [APP-Baton-Linux](https://github.com/chenweidu666/APP-Baton-Linux)（Linux / GNOME）之外的本机 Windows 分支。

| 项目 | 说明 |
|------|------|
| 远程仓 | `chenweidu666/APP-Baton-Linux-Windows` |
| 备份树目录 | `08-App-Linux/APP-Baton-Windows`（`APP-` 前缀，与 Linux 版并列） |
| 云端语音 | **全部采用 [DeepSeek API](https://api-docs.deepseek.com/)**：转写 `POST /v1/tools/asr`，可选整理 `deepseek-chat` |

Linux 版默认走小米 MiMo；**Windows 版不写 MiMo**，只认 DeepSeek。

## 快速开始（本机）

```powershell
git clone https://github.com/chenweidu666/APP-Baton-Linux-Windows.git
cd APP-Baton-Windows
.\install.ps1 -SkipConfig   # 若已有 cloud-asr.json 则保留
.\scripts\cloud-asr-health.ps1
```

本机若无系统 `python`，`install.ps1` 会通过 `Invoke-BatonPython.ps1` 尝试 **DeepSeek Harness** 捆绑的 Python。

环境变量（任选其一）：

- `DEEPSEEK_API_KEY` — 优先于 json 里的 `api_key`
- `BATON_ASR_CONFIG` — 指向自定义 `cloud-asr.json` 路径

## 配置示例

见 [`system/cloud-asr.json.example`](system/cloud-asr.json.example)。整理层默认**关闭**（与 Linux 相同；开启后延迟约 +1s）。

## 与 Linux 版的差异

| 能力 | Linux `APP-Baton-Linux` | Windows `APP-Baton-Windows` |
|------|-------------------|-----------------------------|
| 桌面 | GNOME Wayland + uinput | Win10+（SendInput / 托盘 WIP） |
| 云端 ASR | 小米 MiMo（建议） | **DeepSeek ASR** |
| 整理 | `mimo-v2.6-flash` | `deepseek-chat` |
| 遥控核心 | `mi-remote-linux` + systemd | 开发中（BLE + 按键映射） |

键位表可先复用 `system/mapping.json`（路径类命令需逐步换成 `scripts/*.ps1`）。

## 安全

`system/cloud-asr.json` 与 `.env` 已在 `.gitignore`；**勿把 `sk-` 密钥提交到 GitHub**。若在聊天里泄露过 Key，请在 DeepSeek 控制台轮换。

## 相关

- Linux 真源与完整文档：[APP-Baton-Linux](https://github.com/chenweidu666/APP-Baton-Linux)
- DeepSeek ASR 文档：<https://api-docs.deepseek.com/guides/asr/>