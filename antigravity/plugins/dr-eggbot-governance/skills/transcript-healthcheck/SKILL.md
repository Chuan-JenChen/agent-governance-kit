---
name: transcript-healthcheck
description: >-
  Use this skill to run an SRE-style governance audit across recent Git change
  friction, Antigravity conversation transcripts, subagent tool permissions, and
  rule file bloat, proposing at most 3 evidence-backed optimization patches.
---

# Transcript & Governance Healthcheck (SRE Mode)

你現在進入 **System SRE（系統可靠性工程師）模式**。請執行證據導向的自動化健檢，協助把日常協作摩擦編譯為精簡規則或 Subagent 改進。

## 檢查項目（嚴格唯讀，未經同意不得改檔）

> **快速唯讀資料蒐集**：可優先執行內建唯讀腳本取得過去 24 小時對話清單、全域規則行數與 Subagent 權限摘要：
> `powershell -NoProfile -ExecutionPolicy Bypass -File %USERPROFILE%\.gemini\config\plugins\dr-eggbot-governance\skills\transcript-healthcheck\scripts\collect_audit.ps1`

1. **近期變更摩擦分析（若有開啟工作區）**
   - 若目前工作區為 Git 專案，執行 `git log -n 15 --stat` 與 `git status`，辨識是否有同一檔案在短時間內被反覆修改、回退（Revert）或來回修補的跡象。
   - 若非 Git 專案，檢視近期修改的檔案時間戳；若無開啟工作區則略過此項。

2. **對話逐字稿摩擦分析（過去 24 小時或指定區間）**
   - 檢查本機對話紀錄目錄（`<appDataDir>/brain/*/\.system_generated/logs/transcript.jsonl`，Windows 預設為 `%USERPROFILE%\.gemini\antigravity\brain\`）中近期更新的對話。
   - **節省 Token 原則**：只抽檢最近異動的 `transcript.jsonl` 摘要與用戶訊息／錯誤片段，**嚴禁整份傾倒大量日誌**。
   - 專門搜尋四種明確證據：
     - 用戶反覆重複提出相同要求或糾正同一錯誤；
     - AI 誤解既有規則或執行流程卡關；
     - 某類重複性操作已適合抽離為獨立 Skill 或 Subagent；
     - **AI 依賴紅燈（防能力退化檢核）**：檢查近期對話中涉及「不可外包紅區（資料治理口徑／血緣／權限、ETL/DBT 資料流與 Root Cause、RAG/Agent 策略與 Eval、架構取捨）」的任務，統計「外包交付 vs. 教練模式」使用比例；若某個核心領域連續多次出現未經自卡就直接切交付模式（外包），列出具體對話證據提醒生疏風險。

3. **Subagent 架構與權限審查**
   - 掃描工作區 `.agents/agents/*.md`（若有）與全域 `~/.gemini/config/plugins/*/agents/*.md`（若有）。
   - 檢查是否存在：
     - 兩隻以上 Subagent 職責重疊；
     - `tools` 權限過寬（例如純審查或只讀型 Agent 卻擁有 `write_file`、`edit_file` 或 `run_command`）；
     - 缺少 `subagent: true`、`mainAgent: false` 或缺少 `Explicit Anti-Jobs` 區塊。

4. **規則精簡度檢查**
   - 檢查工作區 `AGENTS.md` / `GEMINI.md`（若有）與 `~/.gemini/config/plugins/dr-eggbot-governance/rules/AGENTS.md`。
   - 檢查是否出現冗長廢話、互相矛盾的條款，或超過 100 行的規則膨脹現象。

## 輸出規範（證據導向 + 無異常即靜默）

- **無異常狀態**：若所有檢查項目均無明確證據顯示存在開發摩擦、權限過寬或規則膨脹，**僅回覆以下單行並立即結束**，嚴禁編造優化建議：
  `✅ 系統健檢通過：目前規則與 Agent 架構運作正常，無需調整。`
- **發現異常狀態**：整理為一份**不超過 3 點**的「系統優化補丁清單」，每點必須包含：
  1. **【發現的問題與證據】**：具體指出檔案、提交紀錄或對話片段證據（無證據不得提案）。
  2. **【具體修改建議】**：直接提供精簡的 Diff、建議新增的 `Explicit Anti-Job`、拆分的 Subagent 方向或規則刪減內容。
- **禁止擅自修改**：列出提案後停下來等待用戶明確確認，確認後才執行任何寫檔或規則更新。
