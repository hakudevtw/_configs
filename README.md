# Haku 的 MacBook 設定

個人 dotfiles 與 AI agent 設定，用來在新的 Mac（公司、個人）上快速還原同一套環境。

## 換電腦或重跑：照這裡做

新電腦、已經在用的電腦、重跑，步驟都一樣。**裝過的會略過，跑幾次都可以**；原本就在的設定檔不會被刪，會先移到 `~/.config/_configs/backup/`。

### 0. 在原本的電腦（公司設定有改過才需要）

```bash
~/Developer/personal/_configs/scripts/setup-work-account.sh --save
```

把公司專用的 Claude 設定存進 Bitwarden，另一台才拿得到。看到 `Saved the work settings` 就完成。

### 1. 在這台電腦：下載並安裝

先裝好 [Homebrew](https://brew.sh)，再打開終端機（用 Ghostty 或內建的「終端機」，**不要在 Claude 裡跑**，中間要輸入密碼）。

第一次：

```bash
mkdir -p ~/Developer/personal
git clone https://github.com/hakudevtw/_configs.git ~/Developer/personal/_configs
cd ~/Developer/personal/_configs && ./install.sh
```

已經有這個 repo：

```bash
cd ~/Developer/personal/_configs && git pull --rebase --autostash && ./install.sh
```

過程中會問：

| 問什麼 | 怎麼回答 |
|---|---|
| `Which machine is this?`（只問第一次） | 公司電腦打 `work`，自己的電腦打 `personal`。只影響裝哪些 app |
| 電腦密碼 | Homebrew 裝 app 用的 |
| GitHub 登入 | 選 GitHub.com → HTTPS → 用瀏覽器登入 |
| Bitwarden 帳號、主密碼 | 用來拿公司金鑰和公司設定 |

### 2. 登入公司的 Claude

**開一個新的終端機視窗**，執行：

```bash
CLAUDE_CONFIG_DIR="$HOME/.claude-work" claude auth login
```

瀏覽器打開後選**公司**帳號。個人帳號在 Claude app 登入。

### 3. 設定 Orca（每台一次，只能手動）

先印出要貼的那一行：

```bash
echo "CLAUDE_CONFIG_DIR=$HOME/.claude-work"
```

在 Orca 按 `⌘ ,` → **Agents** → 展開 **Claude**：

| 欄位 | 改成 |
|---|---|
| Environment | 貼上剛才印出的那一行，前面不能有空格 |
| Arguments | 刪掉 `--dangerously-skip-permissions` |
| Permissions | 不要用 Full access，改用 Claude 自己的設定 |

側欄（只影響顯示）：按 Projects 旁邊的篩選圖示，照下面設。沒列到的維持預設。

| 位置 | 開 | 關 |
|---|---|---|
| Card display | Issues、PR/MR | Project name、Branch / folder path、Notes、Status、Model |
| Card display → More | GitHub、Ports | Linear、Jira、Host、Automation、Orca CLI |
| Filters | | 全部。**Hide CLI-created 不要開**，票是用指令開的，會被藏起來 |
| Customize sidebar | Projects | Bots、Threads |

再按 Projects 旁邊的 **+**，把公司的 repo 一個一個加進來。沒加的 repo，它的票在看板上看不到。

### 4. 確認

```bash
~/Developer/personal/_configs/scripts/check-setup.sh
```

每一項都是 ✅ 就完成了；⚠️ 的那行，`→` 後面就是要跑的指令。最後在 Orca 開一個新的 chat，打 `/ipc:`，有跳出指令就是公司帳號設好了。

### 之後平常怎麼用

| 要做什麼 | 怎麼做 |
|---|---|
| 公司的事 | Orca 開 chat；在終端機就打 `claude-work` |
| 個人的事 | Claude app；在終端機就打 `claude` |
| 公司金鑰換了 | `bw-env --forget work && bw-env work` |
| 改了 `agent-skills/settings.json` | `claude-work-sync` |
| 改了公司設定 `~/.config/_configs/claude-work.settings.json` | `claude-work-sync`，再做一次步驟 0 |
| 另一台要拿新的公司設定 | 在那台 `rm ~/.config/_configs/claude-work.settings.json`，再跑 `./install.sh` |
| 看還缺什麼 | `./scripts/check-setup.sh` |

### 給 Claude：使用者請你幫忙設定這台電腦時

- 先跑 `./scripts/check-setup.sh`（只檢查，不會改東西），再照它列出的 ⚠️ 項目，用上面的步驟帶使用者做。
- **請使用者自己在終端機跑**：`install.sh`、`setup-work-account.sh`、`bw-env`、`gh auth login`、`claude auth login`。它們會問密碼或開瀏覽器，在你的工具裡跑會略過或失敗。不要請使用者把密碼或金鑰貼給你，也不要印出金鑰的值。
- Orca 的設定你改不到，請使用者照步驟 3 手動填。
- `install.sh` 最後寫 `Failed: <腳本>` 時，看那個腳本的錯誤，修好再請使用者重跑整個 `./install.sh`。
- `agent-skills/settings.json` 如果只多了 Orca 的 hook（內容有 `ORCA_`）或 `theme` 變成 `custom:orca`，那是 Orca 自己改的，不是使用者改的；`theme` 要改回 `dark`。
- 這個 repo 是公開的：公司的設定、網址、金鑰都不能寫進來。

其他要手動裝或登入的東西：[手動安裝](#手動安裝)、[登入與 Token 清單](#登入與-token-清單)。`install.sh` 只是依序執行 `scripts/` 裡的腳本，只想更新某一塊時可以單獨跑。

## 目錄結構

```
_configs/
├── install.sh              # 依序執行所有安裝與連結腳本
├── Brewfile*               # App 與命令列工具（共用、依 profile、選用）
├── scripts/                # 單一用途的自動化腳本
├── configs/                # Shell、終端機、git、mise 設定
├── agent-skills/           # [Agent Skills](agent-skills/README.md)
│   ├── AGENTS.md           # 全域規則 → ~/.claude/CLAUDE.md
│   ├── mcp.json            # 全域 MCP server（由 link-agent-config.sh 同步）
│   ├── settings.json       # Claude Code 設定 → ~/.claude/settings.json
│   ├── hooks/              # 危險指令守衛、狀態列 → ~/.claude/hooks
│   ├── .agents/skills/     # 社群 skills（npx skills + skills-lock.json）
│   ├── skills/             # 自己寫的 skills
│   └── skills-lock.json    # 社群 skills 的鎖定版本
├── docs/adr/               # 重大決定的記錄
└── resources/              # TOOLS.md（每個工具怎麼用）與設定清單
```

## 腳本

一個腳本對應一個功能領域，不是一個 app 一個腳本。

| 腳本 | 功能 |
|------|------|
| `install.sh` | 依序執行安裝與連結的腳本 |
| `scripts/brew-install.sh` | 依這台電腦的 profile 安裝 Brewfile 裡的 app 與工具（`--dry-run` 先預覽） |
| `scripts/brew-check.sh` | 列出 Brewfile 標記為「已被取代／不要了」但還裝著的東西；加 `--apply` 會一項一項問你要不要刪 |
| `scripts/install-shell.sh` | Oh My Zsh |
| `scripts/install-claude-code.sh` | Claude Code（官方原生安裝程式） |
| `scripts/install-extensions.sh` | Cursor 擴充套件（清單在 `configs/cursor-extensions.txt`） |
| `scripts/macos-defaults.sh` | macOS 系統設定（`--dry-run` 先預覽；手動的部分見 `resources/SYSTEM_SETTINGS.md`） |
| `scripts/lazygit-sandbox.sh` | 建立練習 lazygit 用的 repo（分支、squash、cherry-pick、會衝突的 rebase） |
| `scripts/raycast/download-video.sh` | Raycast Script Command：用 yt-dlp 下載影片（4K 以內最佳畫質），見 `resources/TOOLS.md` |
| `scripts/link-terminal-config.sh` | Shell（zsh、starship、mise）、git（delta）、終端機（Ghostty）、IINA 快捷鍵、Zed |
| `scripts/link-agent-config.sh` | Claude Code：全域規則、MCP、設定、hooks、skills |
| `scripts/setup-work-account.sh` | 公司帳號的金鑰、設定、plugin（見「公司帳號」） |
| `scripts/sync-work-settings.sh` | 重新合成公司帳號的 `settings.json`（alias：`claude-work-sync`） |
| `scripts/check-setup.sh` | 列出這台還缺什麼，不會改任何東西 |
| `scripts/skill-add.sh`・`skill-update.sh`・`list-skills.sh` | 管理社群 skills（alias：`skill-add`、`skill-update`、`skill-list`） |

## App 與命令列工具（Homebrew）

| 檔案 | 何時安裝 | 內容 |
|------|---------|------|
| `Brewfile` | 每台電腦 | 共用的部分 |
| `Brewfile.personal` | profile 是 `personal` | 只在個人電腦裝的 app |
| `Brewfile.work` | profile 是 `work` | 只在公司電腦裝的 app（Slack、Linear） |
| `Brewfile.optional` | 不會自動安裝 | 想試試看或視情況而定的東西，每一項都附說明 |
| `~/.config/_configs/Brewfile.local` | 只有這台電腦，不進 git | 這台額外要裝的 |

profile 就是 `~/.config/_configs/profile` 裡的那個字。`scripts/brew-install.sh` 會把檔案疊起來、接手（adopt）你手動裝過的 app、最後執行 `mise install`。

Brewfile 的某一行可以加上 `| replaces: 舊工具`。新工具裝好之後，`scripts/brew-check.sh` 會告訴你舊的可以移除。`# obsolete: 名稱` 則是「決定不要了」的東西。名稱可以寫 formula／cask 名、`npm:套件名`、`app:App 名稱`、`path:路徑`。

每個工具怎麼用：[resources/TOOLS.md](resources/TOOLS.md)。

## 清掉舊工具（選用）

`install.sh` 不會刪任何 app。照上面跑完、確認新的都能用之後，想清掉被取代的舊工具才做：

1. `./scripts/brew-check.sh` 列出可以刪的，不會動手。
2. `./scripts/brew-check.sh --apply` 會一項一項問你：app 丟進垃圾桶（可還原），資料夾是**永久刪除**。root 擁有的殘留會問你要不要用 `sudo` 刪。
3. 這幾項先確認再刪：
   - **Docker Desktop**：裡面如果有要留的容器或資料庫，先 `orb docker migrate`。刪它時要你輸入一句確認文字。
   - **Yaak**：請求先匯入 Bruno。
   - **Arc**：書籤和空間在 `~/Library/Application Support/Arc`，刪 app 不會清掉它。

Homebrew 沒辦法接手你手動裝過的 app 時：到「系統設定 → 隱私權與安全性 → App 管理」打開你用的終端機，再重跑。安裝前想先看會裝什麼：`./scripts/brew-install.sh --dry-run`。

## 手動安裝

下面這些 `brew bundle` 做不到，需要你自己來：

- **Homebrew**：在 `install.sh` 之前先裝。
- **App Store 登入**：`mas` 要先登入才能裝 LINE。
- **Claude Code**：`install.sh` 會用官方安裝程式裝，它會自己更新。不要同時裝 brew cask 或 npm 版。
- **Google Antigravity／Antigravity CLI／Gemini app**：沒有套件，要自己下載（選用，見 `Brewfile.optional`）。
- **Karabiner 設定**：`configs/karabiner.json` 是用「複製」的（新電腦第一次由 `link-terminal-config.sh` 複製），不是 symlink，因為 Karabiner 的圖形介面存檔時會把 symlink 換成一般檔案。在圖形介面改完設定後，把 `~/.config/karabiner/karabiner.json` 複製回 `configs/karabiner.json` 再 commit。它只接管外接鍵盤、忽略內建鍵盤，原因見 [resources/TOOLS.md](resources/TOOLS.md)。
- **系統設定**：[resources/SYSTEM_SETTINGS.md](resources/SYSTEM_SETTINGS.md)。

## 登入與 Token 清單

### A. 登入一次就好（不用環境變數，也不會進 repo）

| 項目 | 怎麼做 | 憑證存在哪 |
|------|--------|-----------|
| GitHub（`gh`） | `gh auth login`，選 GitHub.com、HTTPS、用瀏覽器登入 | macOS 鑰匙圈 |
| Figma MCP | 在 Claude Code 輸入 `/mcp`，選 figma 後授權（OAuth，瀏覽器登入） | 由 Claude Code 保管 |
| Figma 桌面 app | 登入 Figma 帳號 | app 自己 |
| Claude（個人） | Claude app 或 `claude`，第一次執行時登入個人帳號 | Claude 自己 |
| Claude（公司） | 見最上面的步驟 2；Orca 用同一份登入 | Claude 自己 |
| Bitwarden | 桌面 app 登入；命令列 `bw login`，`bw unlock` 會給一個暫時的 session key | app／暫時 |
| 其他 app | Raycast、Cursor、Notion、Notion Calendar、Slack、Linear、NordVPN、Discord、LINE、Chrome 同步、App Store | 各 app 自己 |

目前不需要登入的 MCP：`chrome-devtools`、`excalidraw`。

### B. 兩台共用的個人金鑰（放 Bitwarden，用的時候才拿）

個人的放 `env`（目前沒有任何設定需要），公司的放 `env-work`（ipc plugin 要用）。有新的金鑰（例如 API key）要給指令或 MCP 用，就走這個做法，電腦上不留明文檔：

1. 在 Bitwarden 建一個資料夾，名稱叫 `env`（公司的叫 `env-work`；App 或網頁版都可以）。
2. 每個金鑰新增一個「登入」項目：**項目名稱 = 環境變數名稱**（例如 `MY_SERVICE_TOKEN`），**密碼欄 = 值**。
3. 在終端機輸入 `bw-env`（公司的是 `bw-env work`）。第一次會要你登入；之後只有跑過 `bw lock`（或 `bw logout`）才要再輸入主密碼，解鎖的 session key 存在 macOS 鑰匙圈（`bw-env`），新的終端機會直接用它。它會把 `env` 資料夾裡的金鑰載入**目前這個終端機視窗**，只印出名稱，不印出值。值不寫進任何檔案，只在鑰匙圈留一份加密的副本（`bw-env-env`，公司的是 `bw-env-env-work`），新的終端機從這裡讀，不到 0.1 秒；讀完會在背景跟 Bitwarden 同步，所以在 Bitwarden 改的值下一次載入就生效。不想留副本就跑 `bw-env --forget`（公司的加 `work`）。

- 兩台電腦（家裡、公司）都從同一個保險庫取，所以在 Bitwarden 改一次就好。
- `bw-env` 只管到處都要用的金鑰，**不碰專案自己的 `.env`**（那由各專案管理）。
- 公司私有 npm registry 的 token 不放 Bitwarden，依公司規定放 `~/.npmrc`，不進 repo。
- 要讓 Claude Code 看到：個人的先在同一個終端機跑 `bw-env`，再從那裡開 `claude`；公司的不用做任何事，公司帳號的 Claude（Orca 或 `claude-work`）啟動時會自己從鑰匙圈讀。
- 做法在 [configs/bw-env.zsh](configs/bw-env.zsh)，由 `zshrc` 載入。
- 保險庫的資料夾、命名與欄位規則：[resources/BITWARDEN.md](resources/BITWARDEN.md)。

## 機密與每台電腦的差異

這個 repo 裡的一切都是所有 Mac 共用的**共用設定**。**只屬於這台電腦**的值（兩台共用的金鑰請用上一節的 `bw-env`），放在 repo 外面的**機器 overlay**：

```bash
mkdir -p ~/.config/_configs
cp configs/local.zsh.example ~/.config/_configs/local.zsh
chmod 600 ~/.config/_configs/local.zsh
$EDITOR ~/.config/_configs/local.zsh   # 加上：export MY_SERVICE_TOKEN="..."
```

- `~/.zshrc` 最後會載入 `local.zsh`，所以每個新終端機都有這些變數。
- 設定檔只寫變數**名稱**（例如 MCP 設定裡的 `${MY_SERVICE_TOKEN}`），絕不寫值。
- 變數名稱自己取。Claude Code 在遠端 MCP 的 `url`／`headers` 裡會把常見名稱（`ANTHROPIC_API_KEY`、`NPM_TOKEN` 等）換成空字串。
- **從 Dock／Spotlight 開的 app 不會載入 `~/.zshrc`**，看不到這些變數。要用到 `local.zsh` 的值時，從終端機啟動 Claude Code（或 Claude Desktop），否則會是空的。
- `local.zsh` 是純文字（權限 600），已被 gitignore，也已列入 Claude 的 `permissions.deny`，Claude 讀不到它。
- 另外每台電腦有自己的 `profile`、`Brewfile.local`、`mcp.local.json`、`claude-work.settings.json`（見「公司帳號」），都放在同一個資料夾。

## Agent 設定總覽

這個 repo 只針對 Claude Code（終端機、Orca 裡的都是）以及 Claude Desktop 的 MCP。

| 設定 | Claude 的位置 | 在這個 repo |
|------|--------------|------------|
| 全域規則 | `~/.claude/CLAUDE.md` | `agent-skills/AGENTS.md`（symlink） |
| Skills | `~/.claude/skills/` | `agent-skills/.agents/skills/`（社群）＋`agent-skills/skills/`（自訂） |
| MCP | `~/.claude.json`、Claude Desktop 設定 | `agent-skills/mcp.json` 由 `sync-mcp-config.sh` 合併進去；每台電腦專屬的放 `~/.config/_configs/mcp.local.json` |
| 專案規則 | 各專案的 `CLAUDE.md` | 由各專案自己管 |
| 設定 | `~/.claude/settings.json` | `agent-skills/settings.json`（symlink） |
| Hooks | `~/.claude/hooks/` | `agent-skills/hooks/`（symlink） |
| OAuth／登入狀態 | `~/.claude.json` | 留在各台電腦上 |

### 公司帳號

每台電腦都一樣：`~/.claude`（桌面版與 `claude`）是個人帳號，公司帳號放在另一個設定資料夾 `~/.claude-work`，在終端機用 `claude-work` 開；這個終端機還沒載入公司金鑰的話，它會先自動跑 `bw-env work`。

- `link-agent-config.sh` 把同一份全域規則、hooks、skills 連進 `~/.claude-work`；`sync-mcp-config.sh` 把同一組 MCP 寫進 `~/.claude-work/.claude.json`。
- 公司專用的設定（工作用 plugin 的啟用與選項）不進 git，放在 `~/.config/_configs/claude-work.settings.json`。`claude-work-sync` 把 `agent-skills/settings.json` 和它合成 `~/.claude-work/settings.json`（同名設定以它為準，hooks 兩邊都留）；改了其中一個就跑一次，`claude-work` 啟動時也會自己跑。在公司 session 裡改的設定，下次合成會被蓋掉：要留的寫進這個檔。
- 不經過 `claude-work` 也能用（例如 Orca）：把環境變數 `CLAUDE_CONFIG_DIR` 設成 `echo "$HOME/.claude-work"` 印出的完整路徑，前面不能有空格。金鑰由 `claude-work.settings.json` 裡的 `SessionStart` hook 從 Keychain 讀；金鑰換了就跑 `bw-env --forget work && bw-env work`。
- `setup-work-account.sh`（`install.sh` 會跑）從 Bitwarden 拿金鑰和這個檔（`env-work` 資料夾裡的安全筆記 `claude-work.settings.json`），再裝好 plugin。家目錄的路徑寫成 `$HOME/…`，使用者名稱不同也能用。
- 換電腦、改了設定要跑什麼：見最上面的「換電腦或重跑」。

### 安全守衛

`settings.json` 禁止 Claude 讀取 `.env*`、`~/.ssh`、`~/.aws`、`~/.npmrc`、`local.zsh`，並且在每次執行 Bash 前先跑 `hooks/guard-bash.py`：

- **直接拒絕**：對 `/`、`~`、`$HOME` 做遞迴 `rm`；force push 到 `main`／`master`
- **先問你**：`git reset --hard`、`git clean -f`、force push 到其他分支

它看的是指令文字（會穿透 `sudo`、`bash -c`、`$(...)`），所以只是防呆，不是資安邊界：自己寫程式去刪東西是攔不到的。hook 本身出錯時，會改成「先問你」。

另外還有：狀態列（模型、目錄、分支、context %、5 小時額度）、14 個唯讀 MCP 工具的預先放行。

### 管理 skills

社群 skills 透過 `npx skills` 從 GitHub 安裝，版本鎖定在 `agent-skills/skills-lock.json`。自己寫的放 `agent-skills/skills/<名稱>/SKILL.md`，同名時自己的優先。為什麼鎖版本而不用 plugin：[docs/adr/0001-pin-skills-with-lockfile.md](docs/adr/0001-pin-skills-with-lockfile.md)。

```bash
skill-add owner/repo --skill name   # 任何目錄都能跑：裝進 repo 並重新連結
skill-add owner/repo --list         # 只瀏覽某個 repo，不安裝
skill-update                        # 更新所有社群 skills、列出變動、重新連結
skill-list                          # 清單，並檢查 lock／repo／~/.claude/skills 是否一致
```

這些指令不會替你 commit。Skills 是 Claude 會照著執行的指令，所以 `skill-update` 之後請先看 diff（`git diff -- agent-skills/.agents`），再決定 commit 或 `git restore`。自己寫的 skill：建好 `SKILL.md` 後執行 `scripts/link-agent-config.sh`。

## 其他文件

- [resources/TOOLS.md](resources/TOOLS.md)：每個工具是什麼、怎麼用、官方文件連結
- [resources/CHEATSHEET.md](resources/CHEATSHEET.md)：快捷鍵與常用指令速查（herdr、Claude Code、Ghostty、shell）
- [Agent Skills](agent-skills/README.md)：skills 的說明
- [App 清單](resources/APPLICATIONS.md)：Brewfile 以外的 app
- [Bitwarden 整理規則](resources/BITWARDEN.md)：資料夾、命名、欄位
- [Apple 備忘錄使用規則](resources/APPLE_NOTES.md)：資料夾、收集箱流程、每週整理
- [終端機](resources/TERMINAL.md)：手動步驟
- [系統設定](resources/SYSTEM_SETTINGS.md)：macOS 設定檢查表
- [字型](resources/FONTS.md)
- [GLOSSARY.md](GLOSSARY.md)：這個 repo 的用詞定義（給 Claude 讀，英文）

## 外部文件

- [skills.sh](https://skills.sh/)：社群 skills 目錄
- [npx skills CLI](https://github.com/vercel-labs/skills)
- [Claude Code 設定](https://code.claude.com/docs/en/settings)・[skills](https://code.claude.com/docs/en/skills)・[plugins](https://code.claude.com/docs/en/plugins)・[hooks](https://code.claude.com/docs/en/hooks)
- [Agent Skills 標準](https://agents.md/)
