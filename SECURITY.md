# 安全

## 密钥

- `system/cloud-asr.json` 与 `%USERPROFILE%\.config\baton-win\cloud-asr.json` 含 **DeepSeek `sk-` 密钥**，已列入 `.gitignore`。
- 仓库内仅提交 `system/cloud-asr.json.example`（占位符）。
- 优先使用环境变量 `DEEPSEEK_API_KEY`，避免把密钥写进多处文件。

## 报告漏洞

<https://github.com/chenweidu666/APP-Baton-Windows/security/advisories/new>