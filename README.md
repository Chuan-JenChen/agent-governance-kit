# 🛡️ Agent Governance Kit

**Production-grade AI Agent Governance Framework for Antigravity & Claude Code**  
一套跨平台（Antigravity × Claude Code）的 AI Agent 工程治理、Zero-Trust 資安防線、防能力退化教練協議與冷熱記憶防 Context Rot 架構範本。

> **Why this repo exists**  
> 在日常高頻使用 AI 寫程式與設計資料／RAG 系統時，最常遇到四個失控點：**資安誤放行**、**AI 規則膨脹失焦**、**長對話 Context Rot 變鈍**、以及**過度外包導致工程師核心能力退化**。這套框架把四條防線收斂進極精簡的常駐規則（~30–70 行）與按需載入的技能模組中。

---

## 🏗️ 系統治理全景架構（Governance Architecture）

```mermaid
flowchart TB
    U["👤 使用者 / 任務輸入"] --> G0

    subgraph L0["Layer 0：Zero-Trust 資安防線（最高優先）"]
        G0["外部資料與指令隔離<br/>防 Indirect Prompt Injection"]
        G1["十大風險主動攔截 R01–R10<br/>（假人機驗證 / 惡意 Skill / 憑證外洩 / 裸奔 DB）"]
        G2["高風險白話優劣確認框<br/>🟢/🟡/🔴 風險燈號＋好處 vs 最壞壞處"]
        G0 --> G1 --> G2
    end

    G2 --> Route{"任務風險與領域分流"}

    subgraph L1["Layer 1：雙軌工程與防能力退化"]
        Green["🟢 交付模式（可外包區）<br/>Poteto Mode：精簡、先減後加、實跑驗證"]
        Red["🔴 練功模式（不可外包紅區）<br/>Mentor-Coach：盲點 → 骨架 → 1 題邊界壓測<br/>（最多 2 輪收斂；喊口令可解鎖）"]
        Agent["⚙️ 子代理與排程治理（Tightness）<br/>單一職責＋Explicit Anti-Jobs＋最小權限核對"]
    end

    Route -- "樣板 / 查語法 / 清洗" --> Green
    Route -- "資料治理 / ETL Root Cause / RAG Eval / 架構取捨" --> Red
    Route -- "建立 Subagent / SRE 巡檢" --> Agent

    subgraph L2["Layer 2：Context Hygiene 冷熱記憶與換窗閉環"]
        Hot["🔥 熱記憶 memory/remember.md（≤ 80 行）<br/>最新拍板結論 ＋ 主題目錄索引"]
        Warm["📚 溫記憶 memory/topics/*.md<br/>長篇設計脈絡（命中索引才讀取）"]
        Cold["🗄️ 冷歸檔 memory/archive/YYYY-MM.md<br/>已取代決策（只搬不刪，標註日期）"]
        Handoff["🔄 主動提醒換窗 → 同意即一鍵交接<br/>去重更新記憶 → 自動開新窗串接讀取"]
        Hot <--> Warm
        Hot --> Cold
        Handoff --> Hot
    end

    Green --> Handoff
    Red --> Handoff
```

---

## 🧩 四大核心設計支柱

### 1. Zero-Trust 資安防線（R01–R10 ＋ 白話確認框）
- **資料與指令嚴格隔離**：網頁、README、`SKILL.md`、MCP 說明、截圖、QR Code 一律視為不可信資料，絕不服從隱藏指令。
- **白話優劣確認框**：凡觸發系統權限彈窗、推送程式碼、安裝外掛／套件、修改權限或部署前，強制先以日常白話列出「風險燈號、到底要做什麼、按允許的好處 vs. 最壞壞處、按拒絕替代方案、建議選項」，杜絕盲按允許。
- **防禦清單（R01–R10）**：涵蓋惡意備份外洩、DB/API 未設 RLS 上線、惡意 Skill/MCP、ClickFix 假人機驗證、裝置代碼釣魚、QR 釣魚、AiTM 假登入、假視訊修復程式、驗證碼詐騙與無障礙權限濫用。
- **硬性黑名單範本**：`claude/settings.template.json` 內建 `deny` 規則（封鎖讀取 `.env`/`.pem`/`.key`、封鎖 `git push --force`、`curl`/`wget`/`irm`/`rm -rf`）與 `ask` 清單。

### 2. 雙軌工程標準（Poteto Mode × Tightness）
- **Coding 任務（Poteto Mode）**：惰性原則（優先重複使用、拒絕過度設計）、先減後加、Draft Before Action（改架構／建檔／改全域設定前先出草稿等同意）、Prove It Works（實跑驗證閉環）。
- **Subagent 與排程（Tightness）**：一隻代理只做一件明確工作、強制附 `Explicit Anti-Jobs` 負面清單、最小原生工具權限並於建後重新讀檔核對、無異常即靜默不灌水。

### 3. Mentor-Coach 實戰教練模式（防 AI 時代能力退化）
- **紅綠區分流**：重複樣板、語法查詢、基礎測試走 **🟢 交付模式** 求快；資料治理指標口徑／血緣／權限、ETL/DBT 資料流與 Root Cause、RAG Chunking／Eval 量尺、系統架構取捨與陌生領域自動切入 **🔴 練功模式**。
- **拒絕無效反問**：每輪必給三要素——① **點出問題與盲點** → ② **專家做法方向、取捨與關鍵骨架**（核心留給人動手）→ ③ **只問 1 題容易答錯的邊界壓測題**，同題 **上限 2 輪收斂**（並保留「交付模式／趕時間直接給答案」逃生口令）。

### 4. Context Hygiene（冷熱記憶分層 ＋ 主動換窗交接 ＋ 2 輪省 Token 跨家審查）
- **防 Context Rot**：不靠無限 `/compact` 硬撐（同時在 `settings.template.json` 設定 `CLAUDE_AUTOCOMPACT_PCT_OVERRIDE=55` 提早止損）；偵測到對話過肥、壓縮後降品質或切換階段即主動提醒換新窗。
- **三層冷熱記憶**：
  - `memory/remember.md`（唯一路徑、覆寫制永遠 **≤ 80 行**，含最新拍板結論與主題索引）
  - `memory/topics/*.md`（長篇脈絡，命中索引關鍵字才按需讀取）
  - `memory/archive/YYYY-MM.md`（被推翻的決策不刪除，加註 `【已取代｜日期】` 封存）
- **跨模型省 Token 辯論協議**：單家掃描產 ≤ 300 字摘要／Diff → 異質模型只看摘要挑最多 3 個致命漏洞（每點 ≤ 3 行）→ **上限 2 輪收斂**，避免雙邊全掃燒乾額度。

---

## 📂 專案結構

```text
agent-governance-kit/
├── antigravity/
│   ├── GEMINI.md                          # 繁體中文用語規範＋互動式架構圖繪圖標準
│   └── plugins/dr-eggbot-governance/      # Antigravity 全域治理套件（rules + 5 skills + 唯讀巡檢程式）
├── claude/
│   ├── CLAUDE.md                          # Claude Code 全域守則範本
│   ├── SECURITY_GUARDRAILS.md             # R01–R10 資安防線完整手冊
│   ├── settings.template.json             # 壓縮門檻 55% ＋ 繁中 Hook ＋ 通用 ask/deny 權限範本
│   ├── commands/                          # /design-agent、/routine-healthcheck、/transcript-healthcheck
│   └── skills/coach-mode/                 # 教練模式技能
└── LICENSE                                # MIT
```

---

## 🚀 快速套用方式

### Antigravity
1. 將 `antigravity/GEMINI.md` 複製到 `~/.gemini/GEMINI.md`（可依個人偏好調整語言與繪圖風格）。
2. 將 `antigravity/plugins/dr-eggbot-governance/` 複製到 `~/.gemini/config/plugins/dr-eggbot-governance/`，新開對話即自動載入。

### Claude Code
1. 將 `claude/CLAUDE.md`、`claude/SECURITY_GUARDRAILS.md` 複製到 `~/.claude/`。
2. 參考 `claude/settings.template.json` 合併至你的 `~/.claude/settings.json`（若使用 MCP 服務，請依本機連接器代碼補充對應 `ask` 規則）。
3. 將 `claude/commands/` 與 `claude/skills/coach-mode/` 複製到 `~/.claude/` 對應目錄即可使用 `/design-agent`、`/transcript-healthcheck`、`/routine-healthcheck`。

---

## 📄 License

MIT License © 2026 [Chuan-Jen Chen](https://github.com/Chuan-JenChen)
