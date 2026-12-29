# 快捷鍵與常用指令速查

只收實際設定過、或每天會用到的。來源標在每一節；工具更新後，以各工具的 help 為準。

## herdr 日常怎麼用

一個 space ＝ 一個資料夾，一個 tab ＝ 一件事，一個 pane ＝ 一個畫面。公司專案怎麼跑一張票，看 ipc-workflow 的說明。

```
專案 A          ← 專案主資料夾：規劃、問問題
  └ 分支 x      ← 一個 worktree 一個 space（用 Open worktree 打開，排在專案底下）
專案 B
```

- **開工**：在要用的 space 按 + → 公司專案選「Claude (work)」（跑 `claude-work`，會自動先跑 `bw-env work`），個人專案選「Claude Code」；或 `cmd-t` 開 Terminal 自己打。接舊的加 `--resume`。每個新 tab、每個切出來的畫面都是新的 shell，金鑰要重新載入。
- **tab 什麼時候開**：tab ＝ 同時進行的事。一個 space 通常一個 tab 就夠；要同時做另一件事、另外問問題才多開。跑 dev server、`git log`、測試監看用 `cmd-d` 在同一個 tab 切畫面。
- **context 太高**：不用開新 tab，在同一個 tab `/clear`（或 `/exit` 再 `claude`）。最好在一個段落做完時清；中途要清，先請它把決定和下一步寫進檔案。狀態列的 `ctx` 超過一半左右就是好時機；不清的話會自動壓縮，但細節會變模糊。
- **找誰在等我**：左下 Agents 的「Needs you」，或 `cmd-]` / `cmd-[` 逐一跳。
- **收尾**：一件事做完就關 tab；分支合併後就關掉那個 worktree 的 space。
- **關掉視窗或 herdr 更新**：終端機和 Claude 會繼續跑，打開就接回來。
- **重開機、登出**：版面還在，但 Claude 停了。每個 tab 跑 `claude --resume`（公司專案 `claude-work --resume`），從清單選回原本的 session。
- **`--resume` 前先看 `pwd`**：在別的資料夾接回 session，space 會記錯資料夾。
- **看 git**：右側面板（tab 列上的按鈕）有 Files、Changes、Graph（git 提交圖）。
- **herdr 更新後**：版面 `work` 是從內建 main 複製再改的（tab 列多 Graph 按鈕與 `cmd-shift-g`、右側面板多 git-graph、`cmd-shift-e` 用 Zed 打開），複製的版面不會跟著更新。更新說明提到 main 版面或 tab 列改版時，跑 `~/Developer/personal/_configs/configs/herdr/rebuild-work-layout.sh`：從新的 main 做出 `work-new` 並切過去，看過沒問題就把舊的 `layouts/work.json` 移走、`work-new.json` 改名成 `work.json`。main 改太多、script 找不到要改的地方時會停下來說找不到什麼。
- **改了 herdr 設定**（版面、mod、快捷鍵）：同一次把改動收進 `configs/herdr/`（patch 或 script）並更新這一節。
- **desktop 什麼時候用**：要內建瀏覽器預覽、開分支 session 或 artifact 時。同一個帳號可以兩邊混用，但同一個 session 不要兩邊同時開。

## herdr 桌面版快捷鍵（`~/.config/herdr-app/keys.json`）

關掉視窗，終端機和 agent 會繼續跑。Graph 來自第三方 mod（見 [TOOLS.md](TOOLS.md)），版面是 `work`（做法見上面「herdr 更新後」）；舊版面 `main-graph` 還在，`cmd-shift-l` 可切換。

| 鍵 | 作用 |
|---|---|
| `cmd-n` | 新 space |
| `cmd-t` / `cmd-w` | 開 / 關 tab |
| `F2` / `shift-F2` | 替 tab / space 改名 |
| `cmd-1`～`9` | 跳到第幾個 tab |
| `ctrl-1`～`9` | 跳到第幾個 space |
| `cmd-alt-]` / `cmd-alt-[` | 下一個 / 上一個 space |
| `cmd-]` / `cmd-[` | 跳到下一個 / 上一個 agent |
| `cmd-d` / `cmd-shift-d` | 往右 / 往下切畫面 |
| `cmd-alt-方向鍵` | 在畫面之間移動 |
| `cmd-alt-shift-方向鍵` | 交換畫面位置 |
| `cmd-shift-enter` | 放大目前畫面（再按一次還原） |
| `cmd-shift-w` | 關掉目前畫面 |
| `cmd-b` | 收起 / 展開側欄 |
| `cmd-p` | 快速切換 |
| `cmd-shift-p` | 指令面板（忘記快捷鍵時從這裡找） |
| `cmd-shift-l` | 切換版面 |
| `cmd-shift-g` | 開 / 關右側的 Graph（只在 `work` 版面） |
| `cmd-shift-e` | 用 Zed 打開目前 space 的資料夾（只在 `work` 版面） |
| `cmd-/` | 說明 |
| `cmd-f` | 在終端機裡搜尋 |
| `ctrl-v` | 貼圖片進終端機 |
| `ctrl-alt-shift-escape` | 改壞時救命：恢復預設版面與快捷鍵 |

公司專案：+ 選單選「Claude (work)」，或 `cmd-t` 開 Terminal → `claude-work`。+ 選單的「Claude Code」是個人帳號，不會帶公司金鑰。「Claude (work)」來自 `~/.config/herdr-app/programs.json`（`_configs/configs/herdr/programs.json` 的複本，改了要兩邊一起改）。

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

常用指令：`claude --resume`（接舊 session）、`claude auth status`（看登入哪個帳號）、`claude doctor`（安裝有問題時）。`claude` 是個人帳號，`claude-work` 是公司帳號（設定在 `~/.claude-work`），後面接的參數一樣。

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
| `claude-work` | 用公司帳號開 Claude Code（沒載入公司金鑰會先自動載入） |
| `claude-work-sync` | 改了共用或公司專用的 Claude 設定後，重新合成公司帳號的設定 |
| `skill-add` / `skill-update` / `skill-list` | 管理 agent skills |

## 之後補

Raycast、Cursor、Obsidian：先核對你實際改過哪些設定再收進來，不抄預設值。
