---
name: claude-desktop-sk-login
description: >-
  通过开启 Claude Desktop（Electron 客户端）开发者模式（DevTools）手动写入 sessionKey（sk）Cookie 登录桌面端，支持 macOS 与 Windows 一键无损开关 developer_settings.json、参数校验与登录排错。用于 /claude-desktop-sk-login，或用户要求用 sk / sessionKey 登录 Claude 桌面端、开启/关闭 Claude Desktop DevTools 时。
---

# Claude Desktop SK Login（开发者工具写入 sessionKey 登录）

帮助进阶用户在 **macOS** 或 **Windows** 的 Claude Desktop 客户端中安全开启开发者模式（`developer_settings.json`），并通过 Chromium DevTools 写入 `sessionKey` Cookie 完成登录，同时提供一键关闭与高频排错。

## 安全与边界

1. **绝不索要或落盘明文 `sk`**：不要让用户把 `sk-ant-sid01-...` 发到聊天里，也不要写入日志或脚本；只指导用户在本机 DevTools 界面里自己粘贴。
2. **无损修改配置文件**：开启或关闭 `allowDevTools` 时，必须读取并保留原有 `developer_settings.json` 的其他字段，不能粗暴覆盖，并在修改前留备份。
3. **如实告知适用范围与风险**：本方法依赖 Electron `allowDevTools`，适合熟悉终端和本地配置目录的进阶用户自用；登录前须保持代理全局 + TUN 且固定节点出口；官方客户端更新可能调整开发者开关行为。

## 关键路径与快捷键

| 平台 | `developer_settings.json` 路径 | 打开 DevTools | 刷新窗口 |
| --- | --- | --- | --- |
| macOS | `~/Library/Application Support/Claude/developer_settings.json` | `Option + Command + Shift + I` | `Command + R` |
| Windows | `%APPDATA%\Claude\developer_settings.json` | `Ctrl + Shift + Alt + I` | `Ctrl + R` |

## 执行流程

### 1. 彻底退出 Claude Desktop 并开启 `allowDevTools`

先提醒用户彻底退出 Claude Desktop（macOS `Cmd+Q`；Windows 托盘右键 Quit），再按系统执行自带脚本（无损合并 JSON，不破坏已有配置）：

- **macOS / Linux**：
  ```bash
  bash scripts/toggle-devtools.sh on
  ```
- **Windows (PowerShell)**：
  ```powershell
  powershell -ExecutionPolicy Bypass -File scripts/toggle-devtools.ps1 on
  ```

检查当前状态：`toggle-devtools.sh status` / `toggle-devtools.ps1 status`。

### 2. 打开正确的 DevTools 窗口并定位 Cookies

1. 重新启动 Claude Desktop，停留在登录页（`Get started` 或 `claude.ai/login`）。
2. 按快捷键打开开发者工具（或通过顶部菜单栏 `Developer -> Toggle Developer Tools`）。
3. **选对窗口**：如果同时弹出两个 DevTools 窗口（外层壳与内层网页），只操作标题包含 `https://claude.ai/login`（或 `claude.ai`）的窗口。
4. 依次进入 `Application -> Storage -> Cookies -> https://claude.ai`。

### 3. 写入 `sessionKey` Cookie 并刷新

在右侧 Cookie 列表底部空白行双击 `Name` 列新增（已有 `sessionKey` 则直接双击 `Value` 替换），逐项确认：

| 列名 | 填写值 | 说明 |
| --- | --- | --- |
| `Name` | `sessionKey` | 区分大小写，`K` 大写 |
| `Value` | 完整 `sk-ant-sid01-...` | 首尾无空格、引号或换行 |
| `Domain` | `.claude.ai` | 开头带点 |
| `Path` | `/` | 根路径 |
| `Expires / Max-Age` | `2027-12-31T00:00:00.000Z` | 设未来时间，避免留 `Session` 重启掉登 |
| `HttpOnly` | 勾选 `✓` | 建议勾选 |
| `Secure` | 勾选 `✓` | **必须勾选** |
| `SameSite` | `Lax` | 与同域 Cookie 一致 |

按回车保存后切回 Claude 主窗口，按 `Cmd+R`（macOS）或 `Ctrl+R`（Windows）刷新（未自动跳转则彻底退出重启客户端）。

### 4. 登录完成后关闭开发者模式（可选）

登录态保存在客户端本地，关闭开发者模式不会掉登录：

- macOS：`bash scripts/toggle-devtools.sh off`
- Windows：`powershell -ExecutionPolicy Bypass -File scripts/toggle-devtools.ps1 off`

## 高频排查

- **快捷键打不开 DevTools**：确认写入前客户端已彻底退出；确认文件名是 `developer_settings.json`（Windows 防止变成 `.json.txt`）；确认 JSON 语法合法。
- **Cookies 里找不到 `https://claude.ai`**：选错了外层壳 DevTools 窗口；在主窗口点一下 `Get started` 加载登录页后，切到标题含 `https://claude.ai` 的 DevTools 窗口。
- **刷新仍回登录页**：检查 `Name` 拼写、`Secure` 是否勾选、`Value` 是否有多余空格；确认 `sk` 未被 `Log out` 作废；确认代理已开全局 + TUN。
- **重启客户端掉登录**：`Expires / Max-Age` 留成了 `Session`，改为未来 ISO 时间即可。
- **登录后 403 / 频繁校验**：出口 IP 与原环境不一致或节点风控，切回稳定独享节点或改用邮箱接码登录。
