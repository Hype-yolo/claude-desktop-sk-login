# Claude Desktop SK Login（Skill & 教程）

通过开启 **Claude Desktop（Electron 客户端）** 的开发者模式（DevTools），手动向 `https://claude.ai` 写入 `sessionKey`（`sk`）Cookie 直接登录桌面端。同时提供一个可直接安装到 **Claude Code / Codex / Antigravity / Cursor** 的 Agent Skill 与 macOS / Windows 无损一键开关脚本。

> **适用范围与风险提示**
> - 本方法适合熟悉终端与本机配置目录的进阶用户自用；普通用户建议优先使用邮箱验证码或原账号正常登录。
> - `sessionKey` 等同于账号完整登录凭证，**严禁**发给陌生人、提交到公开仓库或截图外泄。
> - 登录前请保持代理开启 **全局 + TUN（虚拟网卡）** 并固定出口地区；客户端更新后官方可能调整 `allowDevTools` 行为。

![Claude Desktop DevTools Cookies 参考界面](assets/devtools-cookies.png)

---

## 一键安装为 Agent Skill

```bash
git clone https://github.com/Hype-yolo/claude-desktop-sk-login.git ~/.agents/skills/claude-desktop-sk-login
```

安装后在支持 Agent Skills 的工具里直接说「帮我用 sk 登录 Claude 桌面端」或「开启 Claude 桌面端开发者模式」即可自动调用。

---

## 快速上手（3 步）

### 第一步：彻底退出客户端并开启开发者模式

先彻底退出 Claude Desktop（macOS `Cmd+Q`；Windows 在右下角系统托盘右键退出），再运行脚本无损开启 `allowDevTools`（会保留 `developer_settings.json` 里原有配置并自动备份 `.bak`）：

- **macOS**：
  ```bash
  bash scripts/toggle-devtools.sh on
  ```
- **Windows (PowerShell)**：
  ```powershell
  powershell -ExecutionPolicy Bypass -File scripts/toggle-devtools.ps1 on
  ```

<details>
<summary>不想跑脚本？手动写入命令</summary>

**macOS（终端）**：
```bash
DIR="$HOME/Library/Application Support/Claude"
mkdir -p "$DIR"
printf '{"allowDevTools": true}\n' > "$DIR/developer_settings.json"
```

**Windows（PowerShell）**：
```powershell
$f = "$env:APPDATA\Claude\developer_settings.json"
New-Item -ItemType Directory -Force (Split-Path $f) | Out-Null
'{"allowDevTools": true}' | Set-Content -Encoding UTF8 $f
```

</details>

### 第二步：打开正确的 DevTools 窗口定位 Cookies

1. 重新打开 Claude Desktop，停留在登录首页（`Get started` / `claude.ai/login`）。
2. 按快捷键打开 DevTools：
   - **macOS**：`Option + Command + Shift + I`
   - **Windows**：`Ctrl + Shift + Alt + I`
3. **选对窗口（关键）**：若弹出两个 DevTools 窗口，看标题栏，**只操作标题包含 `https://claude.ai/login`（或 `claude.ai`）的那一个**。
4. 点击顶部 **Application** → 左侧展开 **Storage → Cookies** → 选中 **`https://claude.ai`**。

### 第三步：写入 `sessionKey` 并刷新登录

在右侧 Cookie 列表底部空白行双击 `Name` 新增（已有旧 `sessionKey` 则直接双击 `Value` 替换），按表填写后回车保存：

| 列名 | 填写值 | 说明 |
| --- | --- | --- |
| `Name` | `sessionKey` | 严格区分大小写，`K` 大写 |
| `Value` | 完整 `sk-ant-sid01-...` | 首尾不要多带空格、引号或换行 |
| `Domain` | `.claude.ai` | 开头带点 |
| `Path` | `/` | 保持根路径 |
| `Expires / Max-Age` | `2027-12-31T00:00:00.000Z` | 设未来日期，留 `Session` 重启会掉登 |
| `HttpOnly` | 勾选 `✓` | 建议勾选 |
| `Secure` | 勾选 `✓` | **必须勾选**，否则 HTTPS 不生效 |
| `SameSite` | `Lax` | 与同域其他 Cookie 一致 |

切回主窗口按 `Cmd+R`（macOS）或 `Ctrl+R`（Windows）刷新（若未自动跳转，彻底退出后重新打开客户端即可）。

### 登录完成后关闭开发者模式（可选）

```bash
# macOS
bash scripts/toggle-devtools.sh off

# Windows (PowerShell)
powershell -ExecutionPolicy Bypass -File scripts/toggle-devtools.ps1 off
```

> 关闭开发者模式不会清除已写入的登录态。

---

## 常见问题排查

| 现象 | 排查与处理方式 |
| --- | --- |
| 按快捷键打不开 DevTools | 确认修改前已彻底退出客户端；检查文件名是否为 `developer_settings.json`（Windows 注意别存成 `.json.txt`）；检查 JSON 语法。 |
| Cookies 里找不到 `https://claude.ai` | 选错了外层壳 DevTools 窗口。先在主窗口点一下 `Get started` 加载登录页，再切到标题含 `https://claude.ai` 的 DevTools 窗口。 |
| 刷新后仍跳回登录页 | 检查 `Name` 是否为 `sessionKey`、`Secure` 是否勾选、`Value` 首尾有无空格；确认 `sk` 未被点过 `Log out`；确认代理已开全局 + TUN。 |
| 重启客户端掉登录 | `Expires / Max-Age` 留成了 `Session`，改为未来 ISO 日期（如 `2027-12-31T00:00:00.000Z`）。 |
| 登录后 403 / 频繁校验 | 当前出口 IP 与原号环境差异过大或节点风控，切回稳定独享节点或改用邮箱接码正常登录。 |

---

## 目录结构

```text
claude-desktop-sk-login/
├── SKILL.md                    # Agent Skill 定义（Claude Code / Codex / Antigravity 通用）
├── README.md                   # 中文教程与速查文档
├── scripts/
│   ├── toggle-devtools.sh      # macOS / Linux 一键无损开关 allowDevTools
│   └── toggle-devtools.ps1     # Windows PowerShell 一键无损开关 allowDevTools
├── assets/
│   └── devtools-cookies.png    # 脱敏后的 DevTools Cookies 参考截图
└── LICENSE                     # MIT License
```

## License

[MIT](LICENSE)
