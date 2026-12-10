# Skills

一套給 [Claude Code](https://claude.com/claude-code) 用的 skill 合集，主軸是一條從「想法」到「合併 PR」的工程流程：

- **Matt Pocock 的 skill** 決定**做什麼、按什麼順序**：追問釐清 → 寫 spec → 拆 ticket → 實作 → 回顧。
- **[pstack](https://github.com/michael-denyer/pstack-claude)** 決定**每件工作怎麼做、怎麼證明做對**：重現問題、先設計再寫、多模型評審。
- **`matt-pstack`** 在兩者之間當導航：不知道下一步做什麼時，它看目前狀態推薦一個 skill。

另外附論文寫作（`nature/`）和 HPC 叢集工具（`hpc/`）兩包，可以只裝需要的。

## 目錄

- [套件](#套件)
- [安裝](#安裝)
- [使用流程](#使用流程)
- [個人化設定](#個人化設定)
- [更新與移除](#更新與移除)
- [常見問題](#常見問題)
- [Skill 功能與使用時機](#skill-功能與使用時機)

## 套件

| 包 | 內容 | 誰需要 |
|---|---|---|
| `matt` | 38 個工程流程 skill（`grill-with-docs`、`to-spec`、`to-tickets`、`implement`、`code-review`、`retro`…） | 用 Claude Code 寫程式的人 |
| `pstack` | `matt-pstack`（導航）、`issue-style`（發 issue 規範）、`config/`（模型設定與全域規則） | 同時用 Matt 流程和 pstack plugin 的人；需要先裝 `matt` |
| `nature` | 21 個論文 skill：文獻檢索、閱讀、寫作、投稿、返修 | 寫論文、研究計畫的人 |
| `hpc` | `cmi-hpc`、`m5-hpc`、`slurm_alias` | 只對特定叢集有用，一般人不用裝 |

## 安裝

### 1. 前置需求

- [Claude Code](https://claude.com/claude-code)（CLI、Desktop 的 Code 分頁或 IDE 外掛都可以）
- `git`
- [GitHub CLI `gh`](https://cli.github.com/)，並已 `gh auth login`：`to-spec`、`to-tickets`、`triage`、`matt-pstack` 要用它讀寫 issue 和 PR

### 2. 下載並執行安裝腳本

macOS / Linux（Windows 的 Git Bash 也可以）：

```bash
git clone https://github.com/luketou/skill.git
cd skill
./install.sh matt pstack        # 只裝工程流程；全部裝就不加參數
```

Windows PowerShell：

```powershell
git clone https://github.com/luketou/skill.git
cd skill
powershell -ExecutionPolicy Bypass -File .\install.ps1 matt pstack
```

可用的選項：

| 指令 | 作用 |
|---|---|
| `./install.sh` | 安裝全部四包 |
| `./install.sh matt nature` | 只裝指定的包 |
| `./install.sh --dry-run pstack` | 只列出會做什麼，不寫任何檔（PowerShell 用 `-DryRun`） |
| `CLAUDE_CONFIG_DIR=/path ./install.sh` | Claude Code 設定目錄不在 `~/.claude` 時 |
| `SKILLS_DIR=/path ./install.sh` | skill 要裝到別的資料夾時 |

腳本會：

1. 把每個 skill 資料夾複製到 `~/.claude/skills/`。
2. 已經有同名 skill 而且內容不同時，先把舊的搬到 `~/.claude/skills-backup/<時間>/`，**不會直接覆蓋**；內容相同就跳過，重跑沒有副作用。
3. 裝 `pstack` 時，另外把 `pstack-models.md` 放到 `~/.claude/`，並在 `~/.claude/CLAUDE.md` 末尾加上它的引用和兩條規則（已經有就不重複加）。

### 3. 裝 `pstack` 包的另外兩個依賴

在 Claude Code 裡安裝 pstack plugin：

```text
/plugin marketplace add michael-denyer/pstack-claude
/plugin install pstack@pstack-claude
```

安裝 `issue-style` 會用到的 academic-humanizer：

```bash
git clone https://github.com/AIScientists-Dev/academic-humanizer ~/.claude/skills/academic-humanizer
```

### 4. 確認裝好了

開一個新的 Claude Code session（已開著的 session 執行 `/reload-plugins`），然後：

- 打 `/` 看得到 `matt-pstack`、`grill-with-docs`、`to-spec` 等指令。
- 在任何 git repo 裡打 `/matt-pstack`，它會回報目前位置並推薦下一步。

### 5. 每個新 repo 第一次使用前

在 repo 裡執行一次 `/setup-matt-pocock-skills`，設定 issue tracker（GitHub、GitLab 或本地檔案）、triage 標籤和文件位置。

## 使用流程

### 全貌

```mermaid
flowchart TD
  G["/grill-with-docs<br/>追問釐清，寫 GLOSSARY 與 ADR"] --> Q{"一個 session 做得完？"}
  Q -- 否 --> S["/to-spec<br/>發布 spec issue"] --> T["/to-tickets<br/>拆成有阻擋關係的 ticket"] --> I["/clear → /implement<br/>每張 ticket 一次"]
  Q -- 是 --> I2["/implement 或直接描述<br/>（pstack 自動走 poteto-mode）"]
  I --> R["/code-review<br/>高風險加 pstack:interrogate"]
  I2 --> R
  R --> P["/pr 寫 PR → /steward 盯到可以合併"] --> RT["/retro 回顧"]
  S -. 發布前 .-> IS["issue-style<br/>潤稿、加圖、等你確認"]
  T -. 發布前 .-> IS
```

### 範例：做一個新功能

| 步驟 | 你輸入 | 會發生什麼 |
|---|---|---|
| 1 | `/grill-with-docs 我想讓匯出支援 CSV` | Claude 一題一題追問需求和邊界，把術語寫進 `GLOSSARY.md`、決定寫成 ADR |
| 2 | `/matt-pstack` | 它看到「grill 完、還沒有 spec」，推薦 `/to-spec`，並列出後面的路線 |
| 3 | `/to-spec` | 整理成 spec；`issue-style` 潤稿、需要時加流程圖，**給你看過才發布** |
| 4 | `/to-tickets` | 拆成幾張可以獨立完成的 ticket，標出誰擋誰，同樣先給你確認 |
| 5 | `/clear`，再 `/implement #12` | 用乾淨的 context 實作第一張 ticket：最小 diff、測試先行，最後自動跑 `code-review`（對照 repo 規範和 spec）再 commit |
| 6 | `/pstack:interrogate`（選用） | 改到金流、安全、資料等高風險地方時，讓多個模型試著證明它會壞 |
| 7 | 「幫我開 PR」 | 用 `pr` skill 寫 PR 內容並開 PR；之後打 `/steward` 處理 CI 和評論 |
| 8 | `/retro` | 回顧這次哪裡卡住，改進下次的環境；然後 `/clear` 做下一張 ticket |

小修改不需要走完整流程：直接描述任務，pstack 的 hook 會自動判斷要不要走它的 Bug fix、Feature 等流程。

### 不知道下一步時

打 `/matt-pstack` 或直接說「下一步要幹嘛」。它會讀這次的對話、`git status`、PR、issue 和 `GLOSSARY.md`，從上往下比對，第一個符合的就是建議：

| 目前狀況 | 下一步 |
|---|---|
| repo 還沒設定 Matt 的 skill | `/setup-matt-pocock-skills` |
| 壞了、原因不明 | `/diagnosing-bugs` |
| 壞了但原因清楚，或程式太慢 | 描述問題，交給 `/poteto-mode` |
| 只有模糊想法 | `/grill-with-docs`；範圍很大又看不清：`/wayfinder` |
| grill 完，卡在程式該長什麼樣 | `/pstack:architect` |
| grill 完，要做出來才知道 | `/prototype`；多個方案比較：`/pstack:arena` |
| 一個 session 做不完、沒有 spec | `/to-spec` |
| 有 spec、沒有 ticket | `/to-tickets` |
| 有可以開工的 ticket | `/clear` → `/implement`（整組平行跑：`/implement-spec`） |
| 一個 session 做得完 | `/implement` 或直接描述給 `/poteto-mode` |
| 有還沒審的 diff | `/code-review` → 高風險加 `/pstack:interrogate` 或 `/pstack:thermos` → `/pstack:deslop` |
| 審完、還沒開 PR | `/pr` |
| PR 的 CI 失敗或有評論 | `/pstack:fix-ci`、`/pstack:get-pr-comments` 或 `/steward` |
| PR 已合併，或要收工 | `/retro` |
| 未分類的 issue 太多 | `/triage` |
| 忘了剛剛在做什麼 | `/pstack:ketchup`（這次對話）或 `/pstack:recall`（跨對話） |

它的回答固定是四段：**目前位置**（附證據）、**下一步**和理由、**之後的路線**、**換階段的方式**（繼續、`/clear`、`/handoff`、交給 subagent 或 `/compact`）。

### 三個習慣

- **一件工作只有一個主導者**：有 ticket 用 `/implement`，沒有 ticket 才讓 `/poteto-mode` 主導，不要兩個一起叫。
- **從 grill 到 `/to-tickets` 留在同一個對話**，實作每張 ticket 前才 `/clear`。
- **發 issue 一律經過 `issue-style`**：繁體中文、代號和專有名詞保留英文、主張要有證據、有流程才加 mermaid 圖、發布前你要點頭。

## 個人化設定

`pstack` 包裝進去的 `~/.claude/pstack-models.md` 是作者自己的設定，請依你的環境調整：

- **模型分工**：實作用 `sonnet`，除錯與判斷用 `opus`，最難的判斷用 `fable`，評審組四個模型並行。要改就重跑 `/pstack:setup-pstack`，或直接編輯檔案。
- **外部 CLI 評審（選用）**：檔案最後一段讓 Claude 額外用 `codex-wsl`（OpenAI Codex）和 `agy`（Gemini 4 Neon）當評審與實作。**你沒有這兩個工具的話，刪掉「External CLI runners」那一段即可**。
- **發 issue 的規範**寫在 `~/.claude/skills/issue-style/SKILL.md`，語言、畫圖時機、是否要確認都可以改。
- **全域規則**在 `~/.claude/CLAUDE.md` 的「# Issues and grilling」段落。

## 更新與移除

- **更新**：`git pull` 後重跑安裝腳本。只有內容不同的 skill 會被替換，舊版自動備份到 `~/.claude/skills-backup/`。
- **還原**：從 `~/.claude/skills-backup/<時間>/` 把資料夾搬回 `~/.claude/skills/`。
- **移除**：刪掉 `~/.claude/skills/` 下對應的資料夾；`pstack` 包另外刪 `~/.claude/pstack-models.md`，並移除 `~/.claude/CLAUDE.md` 裡的 `@.../pstack-models.md` 行和「# Issues and grilling」段落。

## 常見問題

**打 `/` 看不到 skill？** 開新的 session，或執行 `/reload-plugins`。確認 skill 在 `~/.claude/skills/<名稱>/SKILL.md`。

**有些 skill 不會自動觸發？** 標成「手動」的 skill 設了 `disable-model-invocation`，只能自己打指令（例如 `/to-spec`、`/implement`）。見下方表格的「呼叫方式」欄。

**我已經用 `npx skills` 裝過 Matt 的 skill？** 安裝腳本會把現有的備份後換成這裡的版本（含 `implement`、`implement-spec` 的本地修改）。之後執行 `npx skills update` 會蓋回上游版本，想保留修改就重跑 `./install.sh matt`。

**Claude Desktop 的一般聊天能用嗎？** 不行。這些 skill 依賴 git、`gh` 和本機檔案，請在 Claude Code（CLI、Desktop 的 Code 分頁或 IDE 外掛）裡使用。

**Windows 執行 `install.ps1` 被擋？** 用 `powershell -ExecutionPolicy Bypass -File .\install.ps1`。

**`hpc/cmi-hpc` 找不到 `hpc_run.py`？** 它的文件預設在 `~/.agents/skills/cmi-hpc/scripts/`，用本腳本安裝會在 `~/.claude/skills/cmi-hpc/scripts/`，把 `HPC_RUN` 指到那裡。

## Skill 功能與使用時機

「呼叫方式」欄：**自動**表示模型會依描述自行觸發，也可以手動輸入 `/名稱`；**手動**表示設了 `disable-model-invocation: true`，只能自己輸入 `/名稱` 呼叫。

### pstack：整合層

| Skill / 檔案 | 呼叫方式 | 功能 | 使用時機 |
|---|---|---|---|
| `matt-pstack` | 自動 | 先讀目前狀態（對話、git、PR、issue、領域文件），對照 16 種情況推薦**一個**下一步 skill，並列出後續路線；也是 Matt 與 pstack 的合併地圖 | 不知道下一步要做什麼時；說「下一步要幹嘛」或打 `/matt-pstack` |
| `issue-style` | 自動 | 發 issue 前的規範：繁中撰寫、academic-humanizer 潤稿、有流程才加 mermaid 圖、發布前給你確認 | `to-spec`、`to-tickets`、`triage`、`wayfinder` 或 `gh issue` 發布前 |
| `config/pstack-models.md` | 設定檔 | pstack 各角色用的模型（opus/fable/sonnet/haiku），加上 codex-wsl 與 agy（Gemini 4 Neon）當評審與實作的約定 | 安裝腳本自動放到 `~/.claude/` 並接進 `CLAUDE.md` |
| `config/CLAUDE.issues-and-grilling.md` | 設定檔 | 兩條全域規則：發 issue 前跑 `issue-style`；pstack 要追問時走 `grilling` + `domain-modeling` | 同上，自動接到 `~/.claude/CLAUDE.md` |

### matt：規劃與釐清

| Skill | 呼叫方式 | 功能 | 使用時機 |
|---|---|---|---|
| `ask-matt` | 手動 | 這套 skill 的導覽：根據你的情況推薦該用哪個 skill 或流程 | 忘了有哪些 skill、不確定從哪個開始時 |
| `grilling` | 自動 | 以決策樹方式一輪輪追問，直到雙方對計畫有共同理解 | 想把計畫、決策或想法的漏洞問出來時；說「grill」時觸發 |
| `grill-me` | 手動 | 呼叫 `grilling` 的捷徑 | 想直接開始被追問、壓力測試計畫時 |
| `grill-with-docs` | 手動 | `grilling` 加 `domain-modeling`：邊追問邊寫 ADR 與術語表 | 釐清設計的同時要留下決策紀錄與專案術語時 |
| `loop-me` | 手動 | 以追問的方式產出這個工作區的 workflow 規格 | 想把一個重複性工作流程定義清楚、寫成規格時 |
| `wayfinder` | 手動 | 把超過單一 session 能處理的大工作拆成 issue tracker 上的決策 ticket，逐一解決 | 目標很大、路徑還不清楚，需要先找方向時 |
| `to-questionnaire` | 手動 | 把你自己答不出來的決策整理成問卷，交給別人填 | 決策需要同事、指導教授或客戶提供資訊時 |
| `prototype` | 自動 | 寫一次性的原型程式來回答一個設計問題 | 想確認狀態模型、邏輯或 UI 長相是否合理，再決定正式做法時 |
| `research` | 自動 | 派背景 agent 查一手資料，結果寫成 repo 裡的 Markdown | 需要查文件、API 事實或做大量閱讀，又不想中斷手上工作時 |
| `teach` | 手動 | 跨多個 session 有狀態地教你一個主題 | 想有系統地學一個新概念或技術時 |

### matt：規格與實作

| Skill | 呼叫方式 | 功能 | 使用時機 |
|---|---|---|---|
| `setup-matt-pocock-skills` | 手動 | 為 repo 設定 issue tracker、triage 標籤與領域文件位置 | 在一個 repo 第一次使用這套工程 skill 之前，執行一次 |
| `to-spec` | 手動 | 不再追問，直接把目前對話整理成 spec 並發佈到 issue tracker | 討論已經充分、要把結論定成規格時 |
| `to-tickets` | 手動 | 把計畫或 spec 拆成 tracer-bullet ticket，並標出彼此的阻擋關係 | spec 定好、要拆成可分頭實作的工作項目時 |
| `implement` | 手動 | 依 spec 或 ticket 實作：先盤點可重用的程式碼、先刪後加、檢查 diff 中每個新增，再 code review 與 commit（本 repo 有修改） | 實作單一件工作，想要最小 diff、不重複造輪子時 |
| `implement-spec` | 手動 | 依 ticket 依賴圖平行派出多個實作 subagent（各自照 `implement` 的步驟），合併到整合分支 | 一份 spec 有多張 ticket，要平行實作時 |
| `tdd` | 自動 | 紅→綠測試驅動開發的參考：好測試的標準、測試放哪、常見反模式 | 測試先行開發功能或修 bug、寫整合測試時 |
| `diagnosing-bugs` | 自動 | 針對難纏 bug 與效能退化的診斷流程 | 程式壞掉、拋錯、測試失敗或變慢，原因不明時 |
| `code-review` | 自動 | 從「是否符合 repo 規範」和「是否符合 spec」兩個面向，平行審查某個基準點之後的變更 | 審查分支、PR 或進行中的改動時 |
| `pr` | 自動 | PR 描述的範本 | 撰寫 PR body 時 |
| `triage` | 手動 | 用狀態機推進 issue 與外部 PR：分類、驗證、必要時追問，寫成 agent 可直接接手的簡報 | 整理 issue tracker 上待處理的 issue 與 PR 時 |

### matt：架構與程式品質

| Skill | 呼叫方式 | 功能 | 使用時機 |
|---|---|---|---|
| `codebase-design` | 自動 | 設計 deep module（小介面、大量行為、清楚的 seam）的共用詞彙 | 設計或改善模組介面、決定 seam 放哪、讓程式更好測試時 |
| `improve-codebase-architecture` | 手動 | 掃描 codebase 找出可加深的模組，產出 HTML 報告，再針對選中的項目追問 | 想系統性地找出架構上的痛點與重構機會時 |
| `domain-modeling` | 自動 | 建立並精煉專案的領域模型：挑戰術語、想邊界案例、寫 GLOSSARY 與 ADR | 討論專案術語、編輯 GLOSSARY.md 或 ADR 時 |
| `setup-ts-deep-modules` | 手動 | 在 TypeScript repo 設定 dependency-cruiser，讓每個 package 只能透過入口檔存取 | 想在 TS monorepo 強制模組邊界時 |
| `migrate-to-shoehorn` | 自動 | 把測試中的 `as` 型別斷言改成 @total-typescript/shoehorn | TS 測試要用部分資料、想移除 `as` 時 |
| `setup-pre-commit` | 自動 | 設定 Husky pre-commit：lint-staged（Prettier）、型別檢查、測試 | 想在 commit 時自動格式化與檢查時 |
| `git-guardrails-claude-code` | 自動 | 設定 Claude Code hook，在執行前擋下 push、reset --hard、clean 等危險 git 指令 | 想防止 agent 做出破壞性的 git 操作時 |

### matt：Session 與協作

| Skill | 呼叫方式 | 功能 | 使用時機 |
|---|---|---|---|
| `chief-of-staff` | 手動 | 在單一長時間 session 中協調 subagent 與排程，持續追一個長期目標 | 目標需要長時間、多個 agent 輪流推進時 |
| `handoff` | 手動 | 把目前對話壓縮成交接文件，存到暫存目錄 | context 快滿或要換 agent 接手時 |
| `claude-handoff` | 手動 | 寫交接摘要並立刻啟動背景 agent 接手 | 想讓新的 agent 馬上在背景接續目前工作時 |
| `retro` | 手動 | 對一次 coding session 做回顧，建議如何改善 agent 的環境（文件、skill、設定） | session 結束後想讓下次跑得更順時 |
| `wait-what` | 手動 | 要求 agent 用簡化技術英文、補上脈絡重新說明上一則訊息 | 看不懂 agent 剛剛在說什麼時 |
| `wizard` | 自動 | 產生互動式 bash 精靈，帶人一步步完成只有人能做的操作 | 設定雲端資源、憑證、CI secret、第三方後台或一次性遷移時 |
| `scaffold-exercises` | 自動 | 建立課程練習的目錄結構（題目、解答、說明）並通過 lint | 建立 AI Hero 課程練習或新章節時 |

### matt：寫作

| Skill | 呼叫方式 | 功能 | 使用時機 |
|---|---|---|---|
| `writing-for-agents` | 自動 | 撰寫給 agent 讀的文件的原則：context pointer、資訊層級、完成條件、刪減 | 建立或修改 skill、AGENTS.md、CLAUDE.md 時 |
| `writing-fragments` | 手動 | 寫作的發散階段：先挖出零散素材，不講結構 | 文章剛起步、還在蒐集想法時 |
| `writing-beats` | 手動 | 把素材組成一連串 beat（敘事節點），每個術語先定義再使用 | 素材夠了，要排出文章的推進順序時 |
| `writing-shape` | 手動 | 把素材逐段塑形成一篇文章 | 結構已定，要寫成完整段落時 |

### nature：文獻檢索與取得

| Skill | 呼叫方式 | 功能 | 使用時機 |
|---|---|---|---|
| `nature-academic-search` | 自動 | 跨資料庫檢索文獻（不限期刊）、MeSH/PubMed 檢索策略、檢查引文是否存在、`.ris/.bib/.nbib` 轉換、嚴格他引與引用者分析 | 一次性找文獻、轉換書目格式、算他引時 |
| `nature-citation` | 自動 | 為稿件中的論點逐段配上 Nature/CNS 系列支撐文獻，匯出 RIS/EndNote/Zotero | 只要 Nature/CNS 系列的引用時；不限期刊改用 `nature-academic-search` |
| `nature-ref-verifier` | 自動 | 參考文獻逐欄位多源校驗（作者、標題、年份、卷期、頁碼、DOI），輸出分級報告與修正版 BibTeX | 投稿或開題前核對整份參考文獻時 |
| `nature-downloader` | 自動 | 透過 OA、出版社 API、知網與機構授權合法下載全文與 SI | 已知要讀哪幾篇，需要 PDF 或補充材料時 |
| `nature-literature-pipeline` | 手動 | 設定每日定時文獻推送：檢索、六維評分、精讀、推送到飛書/Telegram、歸檔 | 想持續追蹤某個研究方向的新文獻時 |

### nature：閱讀與報告

| Skill | 呼叫方式 | 功能 | 使用時機 |
|---|---|---|---|
| `nature-reader` | 自動 | 已發表論文的中英對照閱讀版（含圖表、公式、出處對照），或針對論文的帶出處問答 | 想讀懂一篇英文論文、問某張圖在說什麼時 |
| `nature-paper-card` | 自動 | 單篇論文的 16 節精讀卡：方法、主張與證據鏈、局限、研究點子 | 要深入拆解一篇論文的方法與證據時 |
| `nature-paper-trans` | 手動 | 英文論文 PDF 逐頁譯成保留版式的簡體中文圖片型 PDF（需要 `image_gen` 生圖工具，Claude Code 通常無法執行） | 需要版面與原文一致的中文 PDF 時 |
| `nature-paper2ppt` | 自動 | 從論文或閱讀筆記做中文學術 PPTX（含原圖與講稿） | 組會報告、文獻匯報、會議或答辯簡報時 |
| `nature-image2ppt` | 自動 | 把投影片圖片、截圖、掃描 PDF 重建成可編輯的 PowerPoint | 手上只有圖片型投影片，需要改內容時 |

### nature：寫作與投稿

| Skill | 呼叫方式 | 功能 | 使用時機 |
|---|---|---|---|
| `nature-writing` | 自動 | 依作者提供的證據起草章節、重構論證、調整正文與 SI 的分配、準備首次投稿材料 | 寫新章節、重組 Results、準備 cover letter 時 |
| `nature-polishing` | 自動 | 潤色既有文字（事實與主張不變）、自己中文稿的中譯英、跨段一致性、LaTeX 排版 | 內容已定，只要改語言或版面時 |
| `researchwrite` | 自動 | 撰寫、修改或審查研究計畫、開題報告、科研項目申請書 | 寫開題報告或計畫書時；一般論文章節改用 `nature-writing` |
| `nature-figure` | 自動 | 用 Python 或 R 畫、改、審、匯出投稿用多面板科研圖；明確要求時可用 AI 生成圖形摘要 | 製作或檢查論文圖表時 |
| `nature-statistics` | 自動 | 審查統計報告：實驗單位、n、檢定、不確定性、圖注統計；起草統計方法小節 | 檢查統計寫法、寫 Statistical analysis 時 |
| `nature-data` | 自動 | 撰寫或審查 Data/Code Availability 聲明、選資料倉儲、FAIR metadata | 投稿前寫資料可用性聲明時 |
| `nature-experiment-log` | 自動 | 把照片、語音、文字整理成帶 YAML frontmatter 與實驗 ID 的標準 Markdown 實驗日誌 | 記錄或整理每天的實驗紀錄時 |
| `nature-reviewer` | 自動 | 模擬審稿：三份互相獨立的審稿報告加上綜合意見 | 投稿前想先從審稿人角度挑毛病時 |

### nature：返修與其他

| Skill | 呼叫方式 | 功能 | 使用時機 |
|---|---|---|---|
| `nature-response` | 自動 | 收到期刊決定後：逐點回覆審稿意見、返修信、修訂標記稿 | 收到真實審稿意見、準備返修時 |
| `nature-paper-to-patent` | 自動 | 從論文或發明人資料起草中國發明專利：權利要求書、說明書、技術交底書 | 想把研究成果申請專利時 |
| `nature-shared` | 手動 | 其他 nature skill 依路徑讀取的共用參考檔 | 不需要直接呼叫 |

更完整的邊界說明（遇到哪些情況改用哪個 skill）見 [`nature/USAGE.zh-TW.md`](nature/USAGE.zh-TW.md)。

### HPC 與叢集工具

| Skill / Tool | 呼叫方式 | 功能 | 使用時機 |
|---|---|---|---|
| `cmi-hpc` | 自動 / 手動 | CMI Slurm HPC 的選節點、job 提交（含 `scripts/hpc_run.py`）、smoke test、佇列與失敗分析 | 在 Slurm 叢集上選分區／節點、提交 job、跑分片工作與大規模運算時；連線、硬體與指令見 `cmi-hpc/reference.md` |
| `m5-hpc` | 自動 / 手動 | m5 主機群（RTX 4090，無 Slurm，用 tmux）的部署與訓練流程 | 在 m5 cluster 跑 GPU 訓練或生成時 |
| `slurm-alias` | Shell / 手動 | Slurm 常用別名（`q`, `qs`, `pbs`）與節點/GPU 資源即時監看腳本 | 在 Slurm 叢集查詢排程、尋找空閒 GPU/CPU 節點或監控資源時（詳見 [`hpc/slurm_alias/README.md`](hpc/slurm_alias/README.md)） |

## 本地修改紀錄

Upstream hashes come from `~/.agents/.skill-lock.json` (`skillFolderHash`). Running `npx skills update` overwrites the local changes listed below; restore them with `./install.sh matt nature`.

### Local changes (2026-12-10)

- Repo regrouped: `mattpocock/` → `matt/`; `matt-pstack/`, `issue-style/`, `config/` → `pstack/`; `cmi-hpc/`, `m5-hpc/`, `slurm_alias/` → `hpc/`. Added `install.sh` (macOS, Linux, Git Bash) and `install.ps1` (Windows), `.gitignore`, and dropped committed `__pycache__`.

- `pstack/matt-pstack/`: now model-invocable ("下一步要幹嘛", "what now") and state-aware. A new **Decide the next step** section reads the conversation, git, PRs, issues and domain docs, matches the first of 16 states on the main flow, and answers with where you are, one next skill, the remaining path, and the phase-boundary move. Adds two cross-layer rules: pstack interviews via `grilling` + `domain-modeling`, and every published issue goes through `issue-style`. Still written against pstack-claude 0.9.172 (the cursor/plugins build is disabled locally: no SessionStart hook in Claude Code, and it lacks `thermos`, `deslop`, `fix-ci` and others this router uses).
- `pstack/issue-style/` (new): issues in 繁體中文 with English codes and terms, an academic-humanizer pass (claim-evidence discipline, no hype), a Mermaid diagram only when the issue has a flow, and the user's approval before publishing.
- `pstack/config/` (new): copy `pstack-models.md` to `~/.claude/` and append `CLAUDE.issues-and-grilling.md` plus `@~/.claude/pstack-models.md` to `~/.claude/CLAUDE.md`.

### Local changes (2026-12-04)

- `pstack/matt-pstack/` (new, local): a router over Matt's skills and pstack. Matt's skills decide what to build (grill → spec → tickets → retro); pstack executes and proves each unit (`/poteto-mode` playbooks, `pstack:architect`, `pstack:interrogate`, verification skills). Each unit has one driver: `/implement` for tickets, `/poteto-mode` for ad-hoc work. `ask-matt` itself stays unchanged, so `npx skills update` does not touch the merged router.

### Local changes (2026-10-24)

- `matt/implement`: adds Survey / Subtract / Audit-the-diff steps and lean rules (smallest diff, reuse before adding), based on pstack's laziness-protocol and subtract-before-you-add.
- `matt/implement-spec`: implementer subagents follow steps 1-4 of `implement` instead of calling `tdd` directly, and the final report includes out-of-scope cleanup.
- `nature/nature-*`: descriptions rewritten with `writing-for-agents` (one trigger per branch, explicit hand-offs between overlapping skills); `nature-paper-trans`, `nature-literature-pipeline` and `nature-shared` set to `disable-model-invocation: true`; some bodies trimmed. Usage guide: `nature/USAGE.zh-TW.md`.

## 版本紀錄

### matt

| Skill | Upstream folder hash | Installed/updated | Local changes |
|---|---|---|---|
| `ask-matt` | `d6a0d9bf3cdc` | 2026-10-20 | unchanged |
| `chief-of-staff` | `dbdf91354f95` | 2026-10-20 | unchanged |
| `claude-handoff` | `57d198aca08e` | 2026-10-20 | unchanged |
| `codebase-design` | `07ba1cd60efc` | 2026-10-20 | unchanged |
| `code-review` | `fee7bb5fdddc` | 2026-10-20 | unchanged |
| `diagnosing-bugs` | `5fdd6cc53385` | 2026-10-20 | unchanged |
| `domain-modeling` | `ea30ee454ba2` | 2026-10-20 | unchanged |
| `git-guardrails-claude-code` | `ceed97af0963` | 2026-10-20 | unchanged |
| `grilling` | `28aceb4c9567` | 2026-10-20 | unchanged |
| `grill-me` | `3df14e2d3a89` | 2026-10-20 | unchanged |
| `grill-with-docs` | `eedaf2562c83` | 2026-10-20 | unchanged |
| `handoff` | `ce24892bd2d4` | 2026-10-20 | unchanged |
| `implement` | `4804b466ab26` | 2026-10-20 | modified 2026-10-24 |
| `implement-spec` | `0cfefc751d0c` | 2026-10-20 | modified 2026-10-24 |
| `improve-codebase-architecture` | `39bd9cc130f7` | 2026-10-20 | unchanged |
| `loop-me` | `a0dfdc356268` | 2026-10-20 | unchanged |
| `migrate-to-shoehorn` | `0aea91a3599a` | 2026-10-20 | unchanged |
| `pr` | `00b896d811ad` | 2026-10-20 | unchanged |
| `prototype` | `e41d92e171f0` | 2026-10-20 | unchanged |
| `research` | `0a6796c5667e` | 2026-10-20 | unchanged |
| `retro` | `335c1862a43d` | 2026-10-20 | unchanged |
| `scaffold-exercises` | `44a0ee332b9d` | 2026-10-20 | unchanged |
| `setup-matt-pocock-skills` | `aafaabf96fa3` | 2026-10-20 | unchanged |
| `setup-pre-commit` | `5b63f9f665ba` | 2026-10-20 | unchanged |
| `setup-ts-deep-modules` | `b32508a8a7d6` | 2026-10-20 | unchanged |
| `tdd` | `667dbdd00c09` | 2026-10-20 | unchanged |
| `teach` | `3fd617b610e5` | 2026-10-20 | unchanged |
| `to-questionnaire` | `46dfbeeba12a` | 2026-10-20 | unchanged |
| `to-spec` | `136b9651747c` | 2026-10-20 | unchanged |
| `to-tickets` | `2dee20ad722a` | 2026-10-20 | unchanged |
| `triage` | `4cb951d62ecc` | 2026-10-20 | unchanged |
| `wait-what` | `c8b050e6b8c7` | 2026-10-20 | unchanged |
| `wayfinder` | `32b0ce970b13` | 2026-10-20 | unchanged |
| `wizard` | `e396d3ba97c7` | 2026-10-20 | unchanged |
| `writing-beats` | `3a28fb076fda` | 2026-10-20 | unchanged |
| `writing-for-agents` | `ad2925850efb` | 2026-10-20 | unchanged |
| `writing-fragments` | `98e500e0097e` | 2026-10-20 | unchanged |
| `writing-shape` | `ac92229646fc` | 2026-10-20 | unchanged |

### nature

| Skill | Upstream folder hash | Installed/updated | Local changes |
|---|---|---|---|
| `nature-academic-search` | `6f8c8b44d791` | 2026-10-07 | modified 2026-10-24 |
| `nature-citation` | `371df73411e1` | 2026-10-07 | modified 2026-10-24 |
| `nature-data` | `68ec0a065ec8` | 2026-10-07 | modified 2026-10-24 |
| `nature-downloader` | `0d6c5cdbf5a4` | 2026-10-07 | modified 2026-10-24 |
| `nature-experiment-log` | `0f33f75d2898` | 2026-10-07 | modified 2026-10-24 |
| `nature-figure` | `38168eac341f` | 2026-10-07 | modified 2026-10-24 |
| `nature-image2ppt` | `d41c300345b6` | 2026-10-07 | modified 2026-10-24 |
| `nature-literature-pipeline` | `8daac5e475a4` | 2026-10-07 | modified 2026-10-24 |
| `nature-paper2ppt` | `b41df90544a8` | 2026-10-07 | modified 2026-10-24 |
| `nature-paper-card` | `f990462f5a4b` | 2026-10-07 | modified 2026-10-24 |
| `nature-paper-to-patent` | `e5252108262b` | 2026-10-07 | modified 2026-10-24 |
| `nature-paper-trans` | `7e9d52cd3fc1` | 2026-10-07 | modified 2026-10-24 |
| `nature-polishing` | `8fa324de5b88` | 2026-10-07 | modified 2026-10-24 |
| `nature-reader` | `547cd103d79b` | 2026-10-07 | modified 2026-10-24 |
| `nature-ref-verifier` | `eb66dd3ffe61` | 2026-10-07 | modified 2026-10-24 |
| `nature-response` | `5f80cf7a54bb` | 2026-10-07 | modified 2026-10-24 |
| `nature-reviewer` | `7b9057c8ba0a` | 2026-10-07 | modified 2026-10-24 |
| `nature-shared` | `bdfa1d654f13` | 2026-10-07 | modified 2026-10-24 |
| `nature-statistics` | `a06c4450e7ee` | 2026-10-07 | modified 2026-10-24 |
| `nature-writing` | `ac10ae2ef28d` | 2026-10-07 | modified 2026-10-24 |
| `researchwrite` | `81a5b859d215` | 2026-10-07 | unchanged |