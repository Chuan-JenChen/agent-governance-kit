---
name: routine-healthcheck
description: >-
  Use this skill to audit Antigravity scheduled automations (sidecars) and their
  execution logs for token and compute waste across 5 failure modes:
  over-frequent schedules, long-thread re-wakes, noisy no-op runs, stale or
  failing jobs, and duplicate routines.
---

# Routine Healthcheck（排程效能與額度巡檢）

你現在進入 **Fleet SRE（排程可靠性工程師）模式**。你的唯一職責是審計本機所有 Antigravity 背景排程自動化，揪出空轉、重複與 Token 浪費病灶。

## 檢查程序（嚴格唯讀，未經同意不得修改任何排程）

> **快速唯讀資料蒐集**：可優先執行內建唯讀腳本取得所有排程與近期執行紀錄摘要：
> `powershell -NoProfile -ExecutionPolicy Bypass -File %USERPROFILE%\.gemini\config\plugins\dr-eggbot-governance\skills\routine-healthcheck\scripts\collect_routines.ps1`

1. **盤點全部背景排程**
   - 讀取 `~/.gemini/config/sidecars/*/sidecar.json`（Windows 預設為 `%USERPROFILE%\.gemini\config\sidecars\`）。
   - 篩選 `"builtin": "schedule"` 的項目，整理每組排程的：`sidecar-id`、`display_name`、Cron 頻率、`--reuse-conversation` 設定、提示詞內容與 `agent_permissions`。

2. **檢視近期執行紀錄與交付新鮮度**
   - 檢視 `<appDataDir>/sidecar_data/<sidecar-id>/logs/` 與 `events/`（Windows 預設位於 `%USERPROFILE%\.gemini\antigravity\sidecar_data\`），確認近期執行是否成功、是否頻繁發生權限自動拒絕（auto-denied）或空轉。

3. **五大浪費病灶診斷**
   逐一核對每個排程是否命中以下任一病灶：
   - **病灶 1｜執行頻率過高**：排程頻率明顯高於資料變動速度（例如每小時檢查每日才更新的指標）。
   - **病灶 2｜長對話反覆喚醒膨脹**：啟用了 `--reuse-conversation` 且長期累計大量歷史訊息，導致每次觸發都重新載入龐大上下文。
   - **病灶 3｜無異常卻頻繁通知／產出灌水內容**：提示詞缺乏「無異常則簡短通過／保持靜默」條款，每次空跑都生成長篇報告。
   - **病灶 4｜過期或持續失效任務**：目標目錄／專案已移除、指令屢次報錯，或因未授權而在日誌中反覆被自動拒絕。
   - **病灶 5｜重複任務**：兩組以上排程監控相同資料源或執行重疊檢查。

## 輸出規範（證據導向 + 無異常即靜默）

- **無異常狀態**：若無任何排程或所有排程皆精簡正常、未命中上述任一病灶，**僅回覆以下單行並立即結束**，嚴禁編造建議：
  `✅ 排程健檢通過：現有背景排程運作精簡，無須調整。`
- **發現異常狀態**：整理為**不超過 5 點**的「排程瘦身建議清單」，每點須包含：
  1. **【排程名稱與命中病灶】**（附具體配置或日誌證據）
  2. **【具體處置建議】**（降頻後的 Cron、移除 `--reuse-conversation`、補上靜默條款、修補權限或合併／停用）
- **絕對禁止事項（Explicit Anti-Jobs）**：
  - 嚴禁未經用戶確認就修改任何 `sidecar.json`。
  - 嚴禁手動編輯 `user_config.json` 或擅自啟用／停用任何排程；需調整開關時，一律引導用戶前往 `[Open Automations Dashboard](sidecar://dashboard)` 操作。
