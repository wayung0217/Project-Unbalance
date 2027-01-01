# Stage 6.5 派工單：Q1–Q4 實機試玩除蟲、防 Slop 文案修訂與全按鈕體檢

> **適用專案**：《Project: UNBALANCED（無法平帳）》（Godot 4.8-stable, GDScript, GL Compatibility 2D）
> **發單角色**：系統架構師 ＋ UI/UX 總監 ＋ 文案總編
> **觸發來源**：製作人完成 Q1–Q4 首次實機試玩後之真實問題清單。本次不新增季度，專注徹底清零體感 Bug、畫面錯位、跨季殘留與 AI 腔文案。

---

## 一、Q1–Q2 文案逐字修正（嚴禁改寫）

### 1.1 `godot/data/narrative/q1/03_budget_hints.json`
- 將 `martin_budget_briefing` 第 3 句（索引 `[2]`）逐字改為：
  `對了，收發處六點鎖袋。今天桌上有兩份單子，翻舊檔跟打電話都佔工夫，請您注意。`

### 1.2 `godot/data/narrative/q1/08_tutorial_coach.json`
- 全部 8 步全面去說明書化，逐字替換為以下短句：
  - `OPEN_FIRST_DOC`：`桌上這疊先看四年計畫署那份鋼構案，點紅帶公文夾攤開吧。`
  - `PULL_ARCHIVE`：`鋼管每噸 1180 馬克，看著偏貴。抬頭開牆邊工業部卷宗櫃，抽 1937 年基準表來對。`
  - `ARRANGE_DESK`：`舊基準表送上桌了。低頭回案頭，把兩張紙並排擺好。`
  - `RED_PENCIL_LINK`：`拿桌緣紅鉛筆，先點公文單價，再點舊表基準價，劃條紅線留作實證。`
  - `CALL_MARTIN_102`：`想查這每噸 180 馬克進了誰的口袋，撥黑電話分機 102 叫我去魯爾辦事處調底單。`
  - `STAMP_FIRST_DOC`：`憑證齊了。拉出印章盤，核減、移送還是放行，由您落章。`
  - `REVIEW_CLEAN_DOC`：`第二份市立醫院修繕單我看過，銀碼跟簽章都合規，直接落章就行。`
  - `BALANCE_LEDGER`：`六點了，得把《帝國總務帳簿》簽封。左頁是進帳和今天批出的銀碼，右頁三條路您自己權衡，赤字抹平就能封冊。`

### 1.3 `godot/data/narrative/q2/05_phone_dialogues.json`
- 分機 `103`（迪特里希）選項 `PROBE_SPECIAL_BILLS_AUDIT` 修正系統詞穿幫：
  - `reply_followup`：`只要內閣簽了發債授權令，特別承兌券在法條上就站得住腳，我們院裡沒理由立案。但跨期遞延不一樣——把今年欠的債推到兩季後，那才是我們盯死的硬毛病。`
  - `contact_note`：`迪特里希底線：特別承兌券合規不立案，跨期遞延必盯`
  - `memo`：`迪特里希確認特別承兌券法條合規，但嚴盯跨期遞延。`

---

## 二、四項必修復 UI 與功能 Bug

### 2.1 徹底消滅「進案頭半屏大黃紙」與「教學便條四角亂跳」
- **根因**：`tutorial_coach.gd` 在 `_note_panel` 尚未完成自動換行寬度排版前呼叫 `get_combined_minimum_size().y`，導致首幀高度暴衝遮住半邊螢幕；且 `main_office.gd` 為各步驟指定了 6 組不同座標，視覺跳動極亂。
- **修復規格**：
  1. `godot/ui/tutorial_coach.gd`：
     - 先明確鎖定 `_narrative_body_lbl` 有效寬度（`note_width - 140.0`），並將 `_note_panel` 高度強制夾在安全區間（緊湊模式固定 `76.0`～`92.0`，一般模式固定 `86.0`～`104.0`，**絕對上限 `108.0px`**），確保第一幀即精準定高，絕不出現半屏大黃紙。
  2. `godot/ui/main_office.gd` `_evaluate_tutorial_coach()`：
     - **固定單一穩定位置**：
       - 在案頭審閱、卷宗櫃、電話、辦公室低頭／抬頭等所有步驟中，教學便條統一固定在**畫面底部中央偏左之固定安全橫條**（或頂部同一安全橫條），**切換步驟時便條停在原地不動、不四角亂飛**，僅平滑更新文字與目標元素的黃銅微亮框（僅 18:00 總帳因底部有「封冊過季」按鈕而維持貼齊頂部 `y = 6.0` 緊湊橫條）。
       - 請於 `1920×1080` 與 `1280×720` 實測驗證便條在所有步驟中皆不遮擋公文卡、分頁列、印章盤、掛鐘與抬頭低頭按鈕。

### 2.2 抬頭／低頭切換提示大幅強化
- **修復規格（`godot/ui/main_office.gd`）**：
  - `_view_guide_up_btn` 與 `_view_guide_down_btn` 放大至 `custom_minimum_size = Vector2(380.0, 46.0)`，水平居中對齊。
  - 強化視覺對比：深胡桃底色 ＋ `2px` 亮黃銅邊框（`BRASS_HOVER`）＋ 柔和低頻呼吸微光（僅在無全螢幕遮罩時運作），確保首次遊玩一眼看見。
  - 文案更新為直覺導引（符合自然中文無括號數字紅線）：
    - 低頭時上方按鈕：`▲ 抬頭看牆面　卷宗櫃・掛鐘・通告欄`
    - 抬頭時下方按鈕：`▼ 低頭回案頭　公文・電話・總務帳簿`
  - 支援鍵盤快捷鍵：`W`／`↑` 切抬頭，`S`／`↓` 切低頭（僅於未開啟任何全螢幕 Focus 面板與系統選單時生效）。

### 2.3 柏林之夜對話選項下移至視覺自然區
- **根因**：`berlin_night_view.gd:145` 將 `_dialogue_choices_box` 寫死在螢幕最頂端 `y = 96.0`，離底部對話框（`DIALOGUE_BOX_Y`）過遠。
- **修復規格（`godot/ui/berlin_night_view.gd`）**：
  - 將 `_dialogue_choices_box` 下移並改為**底對齊於對話框上方安全距**（選項框底緣對齊 `DIALOGUE_BOX_Y - 26.0`，依 2 個或 3 個選項動態計算 `position.y`，約落在 `y = 480.0`～`680.0` 之間；水平寬度約 `1080.0` 居中或微偏右側，避免壓住左側 `RpgNameplatePanel` 角色名牌）。
  - 同步檢查 `_memo_panel`（Round 3 歸檔備忘卡）也調整至視覺舒適之中下／中置高度，不再孤懸於 `y = 96.0` 頂端。

### 2.4 徹底修復 Q2–Q4 電話殘留上一季內容（功能 Bug）
- **根因**：`game_session.gd` 的 `advance_to_next_quarter()` 跨季時漏清了 `state.phone_memos`、以及 `state.flags` 中以 `PHONE_NOTE_`／`PHONE_RECEIPT_` 開頭的單季暫存鍵與 `MARTIN_LATE_DISPATCH_REPLY`。
- **修復規格（`godot/sim/game_session.gd` ＋ `godot/ui/main_office.gd`）**：
  - 於 `advance_to_next_quarter()` 跨季重設段中明確清空：
    1. `state.phone_memos.clear()`
    2. 遍歷 `state.flags.keys()`，移除所有以 `"PHONE_NOTE_"` 或 `"PHONE_RECEIPT_"` 開頭之鍵值
    3. `state.flags.erase("MARTIN_LATE_DISPATCH_REPLY")`
  - 保留所有跨季劇情旗標、信任值與 `phone_call_log`（因 `call_key` 已含 `quarter_index` 前綴，跨季自然隔離）。
  - 確認 `main_office.gd` `_on_advance_next_quarter()` 呼叫 `_refresh_phone_view()` 後，Q2／Q3／Q4 電話介面完全顯示當季分機與空白紀錄。

---

## 三、全按鈕與全畫面主動體檢（清理隱藏 Bug）

請主動針對 Q1–Q4 進行一輪全面功能與畫面排雷，並將檢查固化為自動化回歸測試：
1. **在 `godot/tests/run_tests.gd` 新增至少 3 組 Stage 6.5 專項測試**（使全組測試達 51+ 組全綠）：
   - **測試 A（跨季電話徹底清零）**：在 Q1 撥通 101、16:30 後派查 102（產生 `MARTIN_LATE_DISPATCH_REPLY`）、撥通 103，進入 Q2 後驗證 `phone_memos` 為空、`get_phone_contact_note("101"/"102"/"103")` 為空、`get_phone_receipt("101"/"102"/"103")` 為空、`MARTIN_LATE_DISPATCH_REPLY` 不存在，且 Q2 電話介面顯示 Q2 開場詞而非 Q1 殘留。
   - **測試 B（教學便條首幀高度鎖死與單一穩定位置）**：實例化 `MainOffice` 進入 Q1 案頭首幀，立即斷言 `TutorialCoach.get_note_rect().size.y <= 112.0`（徹底封殺半屏大黃紙），並驗證從 `OPEN_FIRST_DOC` 推進至 `RED_PENCIL_LINK` 過程中便條位置穩定不亂跳。
   - **測試 C（Q1–Q4 全按鈕互動與畫面座標體檢）**：實際觸發抬頭／低頭按鈕與 `W/S` 快捷鍵、卷宗櫃所有部門切換、抽屜道具開啟／攤上案頭、林德納雪茄木盒「收進抽屜／留在桌面」、柏林之夜 2 選項與 3 選項座標斷言（`choices_box.position.y >= 380.0` 且底緣不壓到對話框與名牌）、以及 Q1➔Q4 存讀檔後所有面板開啟無報錯。
2. **主動修復排雷發現的任何隱藏問題**：若體檢過程發現其他按鈕無反應、文字截斷、跨季殘留（例如通告欄舊季紅電未區分、未讀黃銅閃光殘留等），一併修淨並於結案回報列出。
3. **驗證與交付**：
   - `python scripts/lint_redlines.py` ➔ `0 violations`。
   - Godot 4.8 無頭測試全組通過。
   - `python scripts/visual_check.py --resolutions 1920x1080,1280x720` 全組重拍，親自目視複檢 `24`、`25`、`30`、`31`、`35`、`39`、`42`、`43` 等所有受影響畫面確認零重疊、零大黃紙、選項高度自然。
   - 同步更新 `docs/REPO_MAP.md`、`docs/TEST_GUIDE.md`、`DEV_LOG.md`，單次 commit 並 push 至 `origin/main`。
