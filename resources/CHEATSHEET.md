# 快捷鍵與常用指令速查

只收實際設定過、或每天會用到的。來源標在每一節；工具更新後，以各工具的 help 為準。

## herdr 桌面版（`~/.config/herdr-app/keys.json`）

用法：一個 space ＝ 一個資料夾（repo 或 worktree），一個 tab ＝ 一件事，一個 pane ＝ 一個畫面。關掉視窗，終端機和 agent 會繼續跑。

| 鍵 | 作用 |
|---|---|
| `cmd-n` | 新 space |
| `cmd-t` / `cmd-w` | 開 / 關 tab |
| `F2` / `shift-F2` | 替 tab / space 改名 |
| `cmd-1`～`9` | 跳到第幾個 tab |
| `ctrl-1`～`9` | 跳到第幾個 space |
| `cmd-]` / `cmd-[` | 跳到下一個 / 上一個 agent |
| `cmd-d` / `cmd-shift-d` | 往右 / 往下切畫面 |
| `cmd-alt-方向鍵` | 在畫面之間移動 |
| `cmd-alt-shift-方向鍵` | 交換畫面位置 |
| `cmd-shift-enter` | 放大目前畫面（再按一次還原） |
| `cmd-shift-w` | 關掉目前畫面 |
| `cmd-b` | 收起 / 展開側欄 |
| `cmd-p` | 快速切換 |
| `cmd-shift-p` | 指令面板（忘記快捷鍵時從這裡找） |
| `cmd-shift-l` | 切換版面（`main-chat` ↔ `main`） |
| `cmd-/` | 說明 |
| `cmd-f` | 在終端機裡搜尋 |
| `ctrl-v` | 貼圖片進終端機 |
| `ctrl-shift-j` | Claude 終端機 ↔ 聊天畫面（claude-chat mod） |
| `ctrl-alt-shift-escape` | 改壞時救命：恢復預設版面與快捷鍵 |

公司專案：`cmd-t` 開 Terminal → `bw-env work` → `claude`。從 + 選單直接開 Claude Code 不會帶公司金鑰。

### claude-chat 聊天畫面

| 鍵 | 作用 |
|---|---|
| `Enter` / `shift-Enter` | 送出 / 換行 |
| `ctrl-Enter` | 立刻送出排隊中的訊息 |
| `1`～`9`、`Esc` | 回答權限或問題卡片（輸入框是空的時候） |
| `/` | 指令清單；`/usage` 用量、`/model` 換模型（只改這個 session）、`/tui` 回終端機 |

## Claude Code（終端機）

| 鍵 | 作用 |
|---|---|
| `Esc` | 打斷目前這一輪 |
| `Esc` `Esc` | 回到前面的訊息重來 |
| `shift-tab` | 切換權限模式 |
| `!` 開頭 | 直接跑 shell 指令 |
| `@` | 指定檔案 |
| `/` | 指令與 skill |
| `ctrl-r` | 搜尋輸入歷史 |
| `ctrl-c` 兩次 | 離開 |

常用指令：`claude --resume`（接舊 session）、`claude auth status`（看登入哪個帳號）、`claude doctor`（安裝有問題時）。

## Ghostty（`configs/ghostty`）

| 鍵 | 作用 |
|---|---|
| `alt-`` ` `` | 開關下拉式終端機（任何地方都能叫出） |
| `cmd-shift-r` | 重新載入設定 |

## Shell（`configs/zshrc`）

| 指令 | 作用 |
|---|---|
| `ctrl-r` | fzf 搜尋指令歷史 |
| `ctrl-t` | fzf 找檔案，插入路徑 |
| `alt-c` | fzf 找資料夾並切過去 |
| `z <關鍵字>` / `zi` | zoxide 跳到常去的資料夾 / 用清單選 |
| `bw-env` / `bw-env work` | 從 Bitwarden 載入個人 / 公司金鑰（只在這個終端機） |
| `skill-add` / `skill-update` / `skill-list` | 管理 agent skills |

## 之後補

Raycast、Cursor、Obsidian：先核對你實際改過哪些設定再收進來，不抄預設值。
