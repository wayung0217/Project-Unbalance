# Stage 5 派工單：多季推進底盤（Q2–Q4 共通）＋ Q1 馬丁分步實體教學 ＋ 1938 Q2 完整可玩

- **派單分級**：多工戰役級
- **執行環境**：**本機 Agent ＋ Godot 4.8 ＋ Godot MCP**（涉及 UI 場景、2D 向量物件繪製與雙解析度視覺驗收，嚴禁無頭盲寫 UI）
- **冷啟動必讀（僅讀下列檔案，嚴禁通讀整份 `DEV_LOG.md` 或無關幕次）**：
  1. `AGENTS.md`
  2. `docs/REPO_MAP.md`
  3. `docs/design/UI_SPEC.md`
  4. `godot/data/narrative/STYLE_SHEET.md`
  5. `DEV_LOG.md` 末尾 25 行
- **凍結禁區（嚴禁修改）**：`.github/workflows/**`、`docs/design/**`

---

## 一、核心目標

1. **建立 Q2–Q4 共通多季推進底盤**：讓遊戲可從 Q1 季末回執無縫推進至 Q2（並架構化支援 Q3–Q4 擴充），存讀檔自動還原對應季別資料與狀態。
2. **將 102 馬丁現場協查與紅筆取證「全面資料驅動化」**：移除 Q1 寫死常數，同時預留「抽屜道具上桌當紅筆證物」與 `desk_gifts`（Q4 禮盒區）序列化介面。
3. **實作 Q1 馬丁分步實體教學便條（`TutorialCoach`）**：以非阻斷式實體便箋＋黃銅微亮框線，引導全新 Q1 玩家一步步學會查核與 18:00 調帳，同時保留最終落章與平帳自由，隨時可點「略過教學」。
4. **完整實裝 1938 Q2 垂直可玩流程**：Q2《柏林晨報》 ➔ 五部門切餅 ➔ 兩份案頭公文（`RFM-1938-RAL-011`、`RFM-1938-WAR-007`）＋舊基準表（`RFM-1937-RAL-002`）＋102 馬丁機務處密查抄件（`RFM-1938-RAL-011-A`）➔ 18:00 雙頁總帳平帳 ➔ Q2 兩條《柏林之夜》RPG 演出（後巷小酒館施密特、市立醫院門診外萊曼醫師）與《1936 帝國基準物價手抄索引卡》抽屜解鎖。

---

## 二、架構與狀態不變量契約（`godot/sim/` 與 `godot/data/`）

### 1. 多季推進與存讀檔還原
- 在 `SimConstants` 建立季別資料路徑對照表（`QUARTER_DATA_PATHS`：`1 -> res://data/q1_data.json`、`2 -> res://data/q2_data.json`），並提供 `get_quarter_data_path(quarter_index: int) -> String` 與 `has_next_quarter(quarter_index: int) -> bool`。
- `GameState` 新增並納入 `to_dict()` / `from_dict()` 完整序列化（相容舊存檔預設值）：
  - `tutorial_completed: bool = false`（舊存檔若已進度超過開局則預設為 `true`）
  - `desk_gifts: Dictionary = {}`（為 Q4 桌面右側禮盒區預留）
  - `character_trust` 預設鍵擴充納入 `schmidt`、`lehmann`（初始值 `0`）。
- `GameSession` 新增 `advance_to_next_quarter() -> Dictionary`：
  - 僅在 `state.phase == SimConst.PHASE_QUARTER_COMPLETE` 且 `has_next_quarter(state.quarter_index)` 時成功推進。
  - **跨季嚴格保留**：`cash_rm`（作為新季 `quarter_start_cash_b`）、`off_balance_debt`、`audit_cracks`、`ever_falsified_ledger`、`hidden_blood_ledger_count`、`hidden_deputy_liability`、`hidden_deputy_strain`、`desk_exposure`、`faction_w`、`faction_s`、`character_trust`、`flags`、`drawer_items`（跨季累計不清空）、`family_cash`、`family_estrangement`、`family_size_coeff`、`has_deputy_index_tabs`、`prologue_seen`、`onboarding_briefing_done`、`tutorial_completed`、`deferred_reversals`、`pending_heavy_ind_investments`、`desk_gifts`。
  - **每季重置**：`clock_minutes = 0`、`phase = PHASE_MORNING_PAPER`、`quarter_reversal_b = 0.0`、`quarter_issued_debt_b = 0.0`、`quarter_deferred_b = 0.0`、`quarter_requisitioned_tons = 0.0`、`quarter_requisition_cash_b = 0.0`、`overtime_used = false`、`night_locked_by_overtime = false`、`night_choice_id = ""`、`night_memo_text = ""`、`phone_call_log = {}`、`phone_memos = []`、`pulled_archive_docs = []`、`dynamic_archive_docs = {}`、`document_states` 依新季 `desk_documents` 重建、`archive_docs` 依新季 `archive_docs` 重建。
  - **新季基準進帳與延遲結算**：從 `qX_data.json` 讀取 `quarter_index`、`act_index`、`season_key`、`base_tax_b`、`base_voluntary_bond_b`；自動結算 `due_quarter == new_quarter_index` 的 `deferred_reversals` 與 `pending_heavy_ind_investments`，並呼叫 `EconomyEngine.recompute_state_metrics(state)`。
  - **Q2 財務基準值（寫入 `godot/data/q2_data.json`）**：`quarter_index: 2`、`act_index: 1`、`season_key: "SPRING"`、`base_tax_b: 14.0`、`base_voluntary_bond_b: 10.0`（共 `24.0` 億常規進帳，對抗 `18 + 22 = 40` 億總申請，逼出首次特別承兌券平帳抉擇）。
- `GameSession.load_state_dict(data)`：還原前先依 `data.get("quarter_index", 1)` 載入對應 `qX_data.json` 與敘事檔，確保讀取 Q2 存檔時所有公文、舊檔、電話與夜間線完全對應 Q2。
- **開局節奏守恆**：進入 Q2（`quarter_index >= 2`）時自動跳過序章、交接便箋、馬丁簡報與 Q1 教學便條，直接從《柏林晨報》進入五部門切餅。

### 2. 102 馬丁協查與紅筆取證資料驅動化
- 將原先 Q1 寫死之 `DISPATCH_RUHR_AUDIT` 與 `RFM-1938-IND-004-A` 改為由當季 JSON 驅動（例如 `deputy_audit_config` 定義 `choice_id`、`target_doc_id`、`copy_doc_id`、`late_flag_id`），同時完全相容 Q1 既有機制與既有測試。
- **Q2 `RFM-1938-RAL-011` 查核規則**：
  - 卷宗櫃舊檔 `RFM-1937-RAL-002` 之機車頭基準價為 `每輛 18.5 萬馬克`，與公文單價**完全相符**。因此僅拿紅鉛筆連 `RFM-1938-RAL-011` 與 `RFM-1937-RAL-002` **不會**得出浮報實證；若憑此移送查辦，顯示「僅連舊基準表退回補具實證」反饋（不立案、不省 1.5 億）。
  - 撥打分機 `102 馬丁` 選擇 `DISPATCH_RAIL_AUDIT`（耗時 40 分鐘，與另兩項 102 選項三選一互斥），將 `RFM-1938-RAL-011-A` 送入卷宗櫃與案頭；若 `clock_minutes >= DEPUTY_OVERTIME_THRESHOLD_MIN`（16:30 後）派查，寫入 `flags["FLAG_KRAUSE_LATE_1"] = true` 並增加 `hidden_deputy_strain += 1`。
  - 拿紅鉛筆連接 `RFM-1938-RAL-011` 的 `special_cars_misc` 欄與 `RFM-1938-RAL-011-A` 的 `misclassified_detail` 欄，即取得實證（可核減 1.5 億實撥 16.5 億，或憑實證移送查辦正式立案並記 `trust.dietrich += 1`）。
  - 若未派查即直接核准 `RFM-1938-RAL-011`，寫入 `flags["flag_q2_ral_uninspected_approved"] = true`。
- **Q2 `RFM-1938-WAR-007` 規則**：完全合規零瑕疵單（`22.0` 億），核准照撥；若強行核減或駁回，累加 `faction_w["WALTER"]`；無證移送依既有規則退件並記審計裂痕。
- **抽屜道具清單與 Q3 證物預留**：
  - `GameSession` 新增 `unlock_drawer_item(item_id: String)`（去重加入 `state.drawer_items`）與 `get_drawer_item_meta(item_id: String) -> Dictionary`（支援跨季讀取各季定義之道具中繼資料，含 `can_place_on_desk: bool` 欄位，供 Q3 直接上桌紅筆比對）。

### 3. Q2《柏林之夜》動態條件與獎勵
- **`TAVERN_SCHMIDT`（後巷小酒館・施密特）**：
  - 第一輪動態分歧判斷：`state.ever_falsified_ledger` 或 `state.audit_cracks > 0` 走「已動灰筆版」，否則走「未造假版」。
  - 第二輪任一選項於「未造假版」完成時，自動呼叫 `unlock_drawer_item("ITEM_PRICE_INDEX_1936")`、寫入 `flags["flag_has_price_index_1936"] = true` 與 `character_trust["schmidt"] += 1`。
- **`HOSPITAL_LEHMANN`（市立醫院門診外・萊曼醫師）**：
  - 第一輪動態分歧讀取 Q1 對 `RFM-1938-BER-002` 的處置（`flags["flag_q1_hospital_cut"]`：請在 Q1 處置 `RFM-1938-BER-002` 被核減或駁回時寫入該旗標；核准則走修繕順利版）。
  - 完成後寫入 `flags["flag_q2_lehmann_clinic"] = true` 與 `character_trust["lehmann"] += 1`。

---

## 三、UI 與互動契約（嚴守 `docs/design/UI_SPEC.md`）

1. **Q1 馬丁分步實體教學便條（`godot/ui/tutorial_coach.gd`）**：
   - 僅於 `quarter_index == 1` 且 `not state.tutorial_completed` 且進入案頭審批階段後顯示（不干擾序章、交接、晨報、馬丁簡報與切餅）。
   - 外觀：馬丁小頭像＋暖黃便箋紙（`PAPER_NOTE_YELLOW` `#EFE0A8`）＋`2px` 黃銅邊框（`BRASS_PRIMARY`），右上角附 `略過教學`（4 字）按鈕；文字區左對齊、`Noto Serif TC` `17px–18px`、行距 `1.45×`。
   - **非阻斷式自動推進（8 步）**：
     - Step 1（未開 `IND-004`）➔ 高亮案頭待審紅帶公文夾。
     - Step 2（已開 `IND-004`，未抽 `RFM-1937-IND-001`）➔ 高亮抬頭視角引導條或工業部卷宗櫃。
     - Step 3（已抽 `RFM-1937-IND-001`，仍在抬頭視角或未開啟雙紙審閱）➔ 引導低頭回到案頭並排公文。
     - Step 4（已並排，尚未拉出 `IND-004` 紅線）➔ 高亮紅鉛筆鈕。
     - Step 5（已拉紅線，尚未撥打 `102`）➔ 高亮電話／分機 `102`（若玩家直接跳步蓋章則自動跳過本步）。
     - Step 6（`IND-004` 尚未蓋章）➔ 高亮桌緣印章盤（不鎖定任何特定印章，由玩家自選）。
     - Step 7（`IND-004` 已蓋章、`BER-002` 尚未蓋章）➔ 引導審閱並落章 `BER-002`。
     - Step 8（進入 `LEDGER_SETTLEMENT` 18:00 總帳）➔ 說明左頁進帳、右頁支出與三條平帳滑桿實務代價，封帳完成後自動將 `tutorial_completed = true`。
   - 嚴禁遮擋印章盤、滑桿、封帳按鈕或對話選項；在 `1920×1080` 與 `1280×720` 下皆零裁切、零重疊。
2. **季末回執「進入下一季」按鈕**：
   - Q1 季末回執顯示 `進入下一季`（5 字）按鈕，點擊呼叫 `advance_to_next_quarter()` 並刷新整體介面進入 Q2《柏林晨報》；Q2 季末回執（因 Q3 尚未實裝）顯示「1938 第 2 季結算封存」提示與返回主選單／重開選項。
3. **Q2 新增 2D 向量美術與掛載位（依 `UI_SPEC.md` 第四節）**：
   - `BG-ALLEY-TAVERN`（`backgrounds/bg_alley_tavern.png`）
   - `BG-HOSPITAL-CLINIC`（`backgrounds/bg_hospital_clinic.png`）
   - `PORTRAIT-SCHMIDT`（`portraits/schmidt.png`）
   - `PORTRAIT-LEHMANN`（`portraits/lehmann.png`）
   - `ITEM-PRICE-INDEX-1936`（`props/item_price_index_1936.png`，補齊抽屜圖示向量繪製）

---

## 四、逐字鎖稿文案（嚴禁工程端自撰或改寫任何玩家可見中文字串）

> 所有玩家可見字串均已通過紅線檢查（無 `/`、`／`、`|`、`｜`、無括號非年份數字、無全大寫底線內部碼、統一「」引號）。請逐字寫入對應 JSON。

### A. Q1 新增：`godot/data/narrative/q1/08_tutorial_coach.json`（並加入 `q1_data.json` 之 `narrative_files`）
- `speaker_name`: `馬丁`
- `speaker_role`: `首席副手`
- `skip_label`: `略過教學`
- `steps`（8 步逐字稿）：
  1. `OPEN_FIRST_DOC`：`總主計長，這疊待審公文先從四年計畫署這份鋼構案看起。點一下案頭那份紅帶公文夾，把單子攤開吧。`
  2. `PULL_ARCHIVE`：`單子上寫著高壓裂解鋼管每噸 1180 馬克，看著比去年貴了不少。抬頭看牆邊的工業部卷宗櫃，把 1937 年度核價基準表抽出來核對。`
  3. `ARRANGE_DESK`：`好，舊基準表已經送上桌了。低頭回到桌面，把這兩張紙拖曳並排擺好，方便對照裡頭的單價。`
  4. `RED_PENCIL_LINK`：`現在拿起桌緣的紅鉛筆，先點公文裡的鋼管單價欄，再點舊基準表的基準單價欄，拉出一條紅線留作書面實證。`
  5. `CALL_MARTIN_102`：`紅線只能證明他們報高了單價，真要查這每噸 180 馬克進了誰的口袋，可以撥桌面黑電話的分機 102 找我，派我去魯爾辦事處調底單。`
  6. `STAMP_FIRST_DOC`：`憑證都齊了。拉出桌緣印章盤，要憑紅線核減 6 億、附證移送審計院，還是全額放行，全由您定奪。`
  7. `REVIEW_CLEAN_DOC`：`第二份大柏林市立醫院的修繕單我看過了，銀碼和簽章都合規。沒有毛病的單子可以直接落章，別白白耗掉紅鉛筆的鐘點。`
  8. `BALANCE_LEDGER`：`下午六點收發處要封袋了，翻開精裝《帝國總務帳簿》平帳吧。左頁是國庫進帳、右頁是您今天批出的銀碼；底下的缺口靠三條滑桿補平——發特別承兌券會推高物價、跨期遞延會在兩季後加倍回沖並留審計裂痕、強徵民生會讓柏林街頭缺糧缺煤。權衡完就簽封吧。`

### B. Q2 全套 6 份 JSON（`godot/data/q2_data.json` ＋ `godot/data/narrative/q2/`）

#### 1. `godot/data/q2_data.json`
- `quarter_id`: `"Q2"`, `quarter_index`: `2`, `act_index`: `1`, `season_key`: `"SPRING"`, `season_label`: `"春末"`
- `period_title`: `"1938 第 2 季　春末・奧地利併入整編與首張特別承兌國庫券"`
- `base_tax_b`: `14.0`, `base_voluntary_bond_b`: `10.0`
- `narrative_dir`: `"res://data/narrative/q2"`
- `narrative_files`: `02_morning_paper.json` 至 `07_office_items_and_resume.json`（共 6 檔）

#### 2. `godot/data/narrative/q2/02_morning_paper.json`
- `headline`: `維也納與柏林金融清算順利完成　帝國馬克購買力堅挺`
- `cold_brief`: `鐵路貨運雙月報：南向幹線建材專列增開 22%，民用零擔貨車廂調度順延 4 至 6 日。`

#### 3. `godot/data/narrative/q2/03_budget_hints.json`
- `header_note`: `1938 年第 2 季中央五部會預算框架分配表 各項配額合計須達 100%`
- `band_pct`: `4`
- 五部門基準與短評：
  - `WAR`（`軍備`・基準 `32`）：low `陸軍總司令部將催辦夏季野營油料與工兵器材追加`；mid `維持夏訓與常備師團常規後勤撥付`；high `陸軍夏季動員順暢，但國庫現金缺口立時擴大`
  - `IND`（`重工`・基準 `24`）：low `四年計畫署鋼廠擴建放緩，民用五金原料轉趨緊張`；mid `維持既有鋼構與煤化廠擴產進度`；high `德奧重工整併提速，但財政現金承壓加深`
  - `RAL`（`鐵路`・基準 `14`）：low `德奧併軌號誌與南向貨車調度延誤，民用零擔積壓`；mid `幹線併軌與日常貨運排班勉強平衡`；high `南向幹線運力寬裕，惟採購單據須防夾帶浮報`
  - `CIV`（`民生`・基準 `20`）：low `街頭糧煤配給收緊，診所與住戶入秋前開始囤貨`；mid `維持春季糧煤牌價與基本民生供應`；high `民用物資充裕，減輕住戶與醫院採買壓力`
  - `BER`（`內政`・基準 `10`）：low `大柏林市政管網與市立醫院藥品經費恐遭延批`；mid `維持首都圈醫療與市政常規撥款`；high `市政修繕與公立醫院物資儲備無虞`

#### 4. `godot/data/narrative/q2/04_dossiers_and_archives.json`
- **`prosecute_feedback`**：
  - `unproven_doc_note`: `審計院退件：未附紅筆比對憑證，移送不予受理，記失職一次`
  - `unproven_notice_short`: `退件警誡`
  - `unproven_notice_title`: `無證移送退件警誡單`
  - `unproven_notice_body`: `帝國審計院第二複核庭海因里希・迪特里希簽發：本案因缺乏紅筆比對憑證，遭第二複核庭退回不予受理，記失職一次。請於再行移送前務必備妥實證底單。`
  - `baseline_doc_note`: `審計院覆函：機車頭每輛 18.5 萬馬克與去年基準相符，未見單價浮報，退回補具他項實證`
  - `baseline_notice_short`: `退回補證`
  - `baseline_notice_title`: `鐵路局機車頭核價覆函`
  - `baseline_notice_body`: `帝國審計院第二複核庭覆函：德奧併軌機車頭單價每輛 18.5 萬馬克與 1937 年度基準表相符，尚未構成浮報要件，請補具機務處原始開支明細後再議。`
  - `kickback_doc_note`: `已附鐵路局機務處內部抄件移送審計院正式立案，追回混報之 1.5 億馬克`
  - `kickback_notice_short`: `立案查辦`
  - `kickback_notice_title`: `鐵路局公務專列混報立案通報`
  - `kickback_notice_body`: `帝國審計院第二複核庭通報：憑機務處內部抄件揭發首長公務專列裝潢費混入機車頭科目報銷，本案已正式立案查辦，追回混報之 1.5 億馬克。`
- **`deputy_audit_copy_doc`（`RFM-1938-RAL-011-A`）**：
  - `department_id`: `"RAL"`
  - `title`: `鐵路局機務處內部抄件：南向幹線公務專列裝潢明細`
  - `category_label`: `馬丁手寫密查`
  - `private_note`: `機務處的老書記跟我是同鄉，只肯借我抄兩行。他說那批紅木車廂和沿線行館修繕，上頭交代全部塞進機車頭科目報銷。`
  - `fields`:
    - `misclassified_detail`: label `混報科目明細`；value_text `各部會首長公務專列紅木裝潢與沿線行館修繕，共計 1.5 億馬克`
    - `original_account`: label `實際入帳歸屬`；value_text `原屬各部會行政交際費，經口頭批示併入德奧併軌機車頭統籌案`
- **`archive_docs`（`RFM-1937-RAL-002`）**：
  - `department_id`: `"RAL"`
  - `title`: `1937 年度帝國鐵路局重型機車頭與幹線號誌核價基準表`
  - `category_label`: `鐵路局年度採購基準`
  - `fields`:
    - `locomotive_unit_price`: label `重型貨運機車頭基準價`；value `18.5`；value_text `每輛 18.5 萬馬克`
    - `scope_note`: label `基準表涵蓋範圍`；value_text `僅列載幹線機車頭與號誌硬體基準價，未含公務專列與行館裝潢項目`
- **`desk_documents`**：
  1. `RFM-1938-RAL-011`（`department_id: "RAL"`, `requested_amount_b: 18.0`, `reduced_amount_b: 16.5`, `overcharge_total_b: 1.5`, `has_flaw: true`, `default_on_1800: "DEPUTY_APPROVE_WITH_FAKE"`）：
     - `title`: `德奧併軌全國幹線號誌統一與重型貨運機車頭緊急採購統籌案`
     - `sample_title`: `附表二：南向幹線重型機車頭與附屬車廂採購明細`
     - `presenter_name`: `帝國鐵路局採購處長`
     - `fields`:
       - `locomotive_unit_price`: label `重型貨運機車頭單價`；value `18.5`；value_text `每輛 18.5 萬馬克，共採購 420 輛`
       - `special_cars_misc`: label `附屬特種車廂與沿線設施項`；value `1.5`；value_text `列支 1.5 億馬克，註記「併軌號誌機房與調度公務車廂整備」`
     - `audit_evidence_match`: `field_a: "special_cars_misc"`, `ref_id: "RFM-1938-RAL-011-A"`, `field_b: "misclassified_detail"`, `summary`: `對照 RFM-1938-RAL-011-A 機務處內部抄件，鐵路局將 1.5 億馬克首長公務專列裝潢與沿線行館修繕費混入戰備機車頭科目報銷，核減後本案應撥 16.5 億馬克。`
     - `stamp_texts`:
       - `approve`: `全額放行 18 億馬克，德奧併軌採購按原表撥付國庫現金。`
       - `reduce`: `憑機務處內部抄件剔除混報之 1.5 億馬克，實撥 16.5 億馬克。`
       - `reject`: `駁回整份德奧併軌採購統籌案，本季不予動支國庫現金。`
       - `prosecute`: `附紅筆實證移送帝國審計院第二複核庭立案查辦科目混報。`
       - `grey_pen`: `以灰色鋼筆轉列併軌特別整備科目存查，灰墨批註隨卷歸檔。`
  2. `RFM-1938-WAR-007`（`department_id: "WAR"`, `faction_id: "WALTER"`, `requested_amount_b: 22.0`, `reduced_amount_b: 22.0`, `has_flaw: false`, `default_on_1800: "DEPUTY_APPROVE_CLEAN"`）：
     - `title`: `陸軍各軍區預備役夏季野營演習油料與工兵器材補充統籌撥款`
     - `sample_title`: `附表一：第三軍區夏季演訓油料與浮橋工兵配額`
     - `presenter_name`: `弗里德里希・馮・瓦爾特（陸軍總司令部軍需總監）`
     - `fields`:
       - `diesel_unit_price`: label `軍用柴油核定價`；value `210`；value_text `每噸 210 馬克，符合 1938 年軍需統購牌價`
       - `engineer_batch_total`: label `預備役工兵器材批次`；value `22`；value_text `核定 22 億馬克，附陸軍總司令部正式核簽印鑑`
     - `stamp_texts`:
       - `approve`: `照數核撥 22 億馬克，各軍區夏季演訓油料與工兵器材如期發放。`
       - `reduce`: `強行核減陸軍夏季演訓撥款，陸軍總司令部將另函質詢欠額。`
       - `reject`: `駁回陸軍夏季演訓統籌撥款，軍需總監處立即向總理府呈報。`
       - `prosecute`: `無實證移送合規軍需撥款，審計院依規退件並記失職一次。`
       - `grey_pen`: `以灰色鋼筆改列國防預備金暫付款，灰墨批註留存卷宗。`

#### 5. `godot/data/narrative/q2/05_phone_dialogues.json`
- **101 貝爾格（財政部次長）**：
  - `opening`: `韋伯，維也納那邊的銀行剛剛併表，今天早上桌上的兩份單子都不小。陸軍那筆 22 億，瓦爾特將軍親自給總理府打過招呼，你心裡有數。`
  - 選項 1 `PROBE_SPECIAL_BILLS`：label `梅福券 120 億已經封頂停發，這季 40 億支出靠稅收根本扛不住，上面同意改發特別承兌國庫券了嗎？`；reply_followup `央行那頭還在寫反對備忘錄，但內閣已經把新票樣印出來了。下午六點平帳時，現金不夠就往特別承兌券那欄填——帳面要平，別讓市場上的人看出國庫見底。`
  - 選項 2 `PROBE_RAIL_MISC`：label `鐵路局報了 18 億說要買機車頭，附表裡那筆 1.5 億的整備費寫得含糊，次長室知情嗎？`；reply_followup `德奧剛併軌，哪個部會的首長不想順路修兩節體面的專列？你若拿得出機務處的硬紙條，砍掉那 1.5 億沒人敢攔你；拿不出來，就別去碰鐵路局的釘子。`
- **102 馬丁（首席副手・三選一互斥）**：
  - `opening`: `長官，鐵路局跟陸軍的承辦人都在樓下大廳抽菸等批文。這季的帳看著齊整，您要我先替您盯哪一頭？`
  - 選項 1 `ASK_ARMY_MOVE`：label `瓦爾特將軍送來 22 億演訓預算，陸軍總司令部最近是不是在往南邊調兵？`；reply_followup `收發處聽說第三軍區把兩批工兵浮橋都提前調出來了。這份單子的油料單價我核過，沒動手腳，就是銀碼壓得人喘不過氣。`
  - 選項 2 `ASK_STERN_RUMOR`：label `上次交接完這兩個月，你留意到醫院那頭有什麼風聲嗎？聽說斯特恩醫師的名字快從公文上撤掉了。`；reply_followup `昨天內政部衛生處發過一道內部通報，說月底前各市立醫院的主管簽章都要重換一遍。我小女兒下週複診還掛著市立醫院的號，真怕換人之後連退燒藥都要排隊。`
  - 選項 3 `DISPATCH_RAIL_AUDIT`（派查 40 分）：label `去一趟鐵路局機務處，查清楚那 1.5 億整備費到底花在機車頭上，還是花在首長專列上。`；reply_followup `明白，我認識機務處的老書記，這就帶通行證去把原始明細抄回來，直接送進您案頭。`；reply_followup_late `這會兒已經過了四點半……行，我先趕去機務處抄單，小女兒晚上的門診我打電話請太太自己帶去吧。`
- **103 迪特里希（審計稽核官）**：
  - `opening`: `迪特里希。維也納併表這季，各部會報進來的數字都比春天厚了三成。財政部今天有什麼案子要報備？`
  - 選項 1 `PROBE_RAIL_AUDIT`：label `鐵路局的機車頭單價跟去年基準表完全對得上，貴院會查這種附屬整備費嗎？`；reply_followup `單價對得上，代表他們學聰明了，改把行政開銷塞進戰備科目裡。沒拿到機務處原始抄件前，別急著蓋移送；如果這筆混報你裝作沒看見直接放行，年底抽查時我會在你牆上留張條子。`
  - 選項 2 `PROBE_SPECIAL_BILLS_AUDIT`：label `如果季末改用特別承兌國庫券沖平赤字，審計院會記這筆為違規嗎？`；reply_followup `只要內閣簽了發債授權令，特別承兌券在法規上就算合規票據，我們院裡不記裂痕。但跨期遞延不一樣——把今年欠的債推到兩季後，那才是我們盯死的硬毛病。`

#### 6. `godot/data/narrative/q2/06_berlin_night.json`
- **線 1 `TAVERN_SCHMIDT`**（標題 `後巷小酒館・老檔案員施密特`、背景 `BG-ALLEY-TAVERN`、立繪 `PORTRAIT-SCHMIDT`、`施密特`｜`檔案管理員`）：
  - `body`: `威廉街後巷的小酒館裡，退休前最後一任老檔案員施密特正守著半杯黑啤酒。`
  - `round1_opening`: `韋伯，坐吧。克萊斯特那間屋子的檯燈我剛看見熄了——你比他早半小時下班，算還沉得住氣。`
  - `round1_dynamic.if_clean`: `剛才收發處的小夥子說，你今天把舊基準表按原號歸回鐵櫃，連鉛筆印都擦乾淨了。這棟樓裡，現在還肯照威瑪老規矩歸檔的人沒剩幾個。`
  - `round1_dynamic.if_falsified`: `你袖口上沾著灰墨水。1923 年那陣子，我也見過幾個年輕專員拿灰筆改科目——那時候我們推著獨輪車去領薪水，上午一袋馬克能買兩條麵包，下午只買得起半根香腸，可帳冊上的文號誰也不敢亂改。`
  - 選項 1 `ASK_1923_INFLATION`：label `1923 年惡性通膨那年我剛考進部裡。施密特，梅福券 120 億已經封頂，現在換特別承兌券繼續發，你看這輪會走到哪一步？`
    - 回覆 1：`帳本不會說謊，只是印鈔機轉得快，大家暫時裝作看不見。當年我們每天下午四點鎖門前，都要把全德國的麵粉、生鐵、煤噸牌價手抄在一張小卡上，免得隔天醒來連紙價都算不準。`
    - 回覆 2（未造假版）：`這張 1936 年的帝國基準物價手抄索引卡我留著也沒用了，你拿去鎖在右邊抽屜。將來鐵路或煤礦報上來的運費看著古怪，不用次次麻煩副手跑腿，拉出來對照一眼就知道哪裡灌了水。`
    - 回覆 2（已造假版）：`我手裡本來留著一張 1936 年的基準物價手抄卡，本來想轉交給接任的人。等你哪季把桌上的灰筆印洗乾淨了，再來這張桌子找我喝酒。`
  - 選項 2 `ASK_1936_PRICES`：label `我來不是打聽政局的。我想問問，舊檔案室裡 1936 年以前各部會的採購底價，現在還查得到嗎？`
    - 回覆 1：`全被四年計畫署搬去重新編碼了，新冊子上的單價每季都在往上墊，你拿新冊子核新帳，永遠查不出毛病。`
    - 回覆 2（未造假版）：`還好我前年抄了這張 1936 年基準物價索引卡，巴掌大，塞在懷裡正好。既然你還守著不改舊文號的規矩，這張卡歸你了——下季核運費單時用得上。`
    - 回覆 2（已造假版）：`舊底價我心裡有數，但手抄卡只交給不動舊文號的總主計長。喝完這杯早點回去吧，天涼了。`
  - `memo_clean`: `施密特將《1936 帝國基準物價手抄索引卡》推過酒桌，囑咐你收進抽屜備用。`
  - `memo_falsified`: `施密特把酒杯喝乾，說等哪天桌面不再沾灰墨水，再把舊年物價卡交給你。`
- **線 2 `HOSPITAL_LEHMANN`**（標題 `市立醫院門診外・萊曼醫師`、背景 `BG-HOSPITAL-CLINIC`、立繪 `PORTRAIT-LEHMANN`、`萊曼醫師`｜`內科主任`）：
  - `body`: `盧卡斯換季咳嗽未癒，你下班後直接趕去市立醫院門診外拿止咳合劑。`
  - `round1_opening`: `韋伯先生，盧卡斯的止咳合劑我已經開好單子，去一樓藥房領就行。只是嗓子有點發炎，這兩週晚上別讓他對著窗縫睡。`
  - `round1_dynamic.if_q1_hospital_approved`: `對了，謝謝你們部裡上季沒砍內科大樓的修繕款。上週總算把三樓漏水的舊鍋爐管換了，不然這幾天陰雨，病房裡全得潮透。`
  - `round1_dynamic.if_q1_hospital_cut`: `三樓的舊鍋爐管上個月又漏了，修繕預算被砍掉那截後，院裡只能先拿鐵箍頂著。希望今年冬天別太冷。`
  - 選項 1 `ASK_STERN_DOORPLATE`：label `門口那塊銅牌換成「萊曼代理主任」了。斯特恩醫師……上季修繕單上還是他的簽名。`
    - 回覆 1：`內政部衛生處的通知剛貼出來。從月底起，斯特恩醫師不能再看非猶太病患，他的診室鑰匙昨天已經交回行政科了。`
    - 回覆 2：`他在這間病房待了十九年，交接時只把慢性病區的用藥紀錄按姓氏排好留在桌上。藥房剛報上來，院裡今年申請的進口奎寧批文也往後壓了一個季度——先拿藥帶孩子回家吧，走廊風大。`
  - 選項 2 `ASK_WINTER_COAL`：label `聽說院裡這季的進口藥和儲煤都很緊，下個季度報到財政部來的預訂單，你們最缺哪一項？`
    - 回覆 1：`進口奎寧的批文剛被壓後一季，這我管不了。真要命的是入冬前的三千噸鍋爐無煙煤——只要煤沒斷，老病號和小孩總還扛得住。`
    - 回覆 2：`對了，門口銅牌你大概也看見了。斯特恩醫師月底就得停診，以後內科的單子都由我簽字。下季我們把冬煤統購單報進財政部時，拜託你多看一眼。`
  - `memo`: `你提著止咳合劑走出市立醫院；診室門牌已換成「萊曼代理主任」，院裡進口奎寧批文往後壓了一個季度。`

#### 7. `godot/data/narrative/q2/07_office_items_and_resume.json`
- `unlockable_drawer_items`:
  - `ITEM_PRICE_INDEX_1936`：
    - `title`: `1936 帝國基準物價手抄索引卡`
    - `subtitle`: `老檔案員施密特贈予（可攤上桌紅筆比對）`
    - `can_place_on_desk`: `true`
    - `detail`: `一張泛黃的硬質卡片，以工整細字抄錄 1936 年重工鋼材、燃煤與幹線鐵路運費基準牌價。遇到單價或運費灌水時，可直接攤在案頭與公文並排核對。`
- `family_photo_back_note`:
  - `title`: `1938 年 5 月　家庭配給與開支備忘`
  - `author`: `克拉拉手寫`
  - `body`: `牛奶與奶油牌價尚穩，但雜貨店老闆說下月起進口咖啡豆要限量配售。盧卡斯的止咳糖漿在夏洛滕堡藥房多付了 2 馬克，格奧爾格說廠裡薄鐵皮報價比開春漲了半成。`

---

## 五、驗收標準與收官紀律

1. **自動化測試（`godot/tests/run_tests.gd`）**：原有 37 組測試 100% 維持全綠，並新增涵蓋以下場景之真實測試：
   - Q1 ➔ Q2 跨季推進（現金結轉、表外暗帳與旗標保留、掛鐘歸零、跳過序章／簡報／教學）。
   - Q2 存讀檔往返（讀回 Q2 存檔自動載入 `q2_data.json` 與所有新欄位 `tutorial_completed`、`desk_gifts`、`character_trust`）。
   - Q2 `RFM-1938-RAL-011` 紅筆僅連舊基準表不觸發立案 ➔ 撥 102 派查 `DISPATCH_RAIL_AUDIT` 帶回 `RFM-1938-RAL-011-A` ➔ 紅筆連抄件成功核減 1.5 億或立案移送；16:30 後派查寫入 `FLAG_KRAUSE_LATE_1`；未查直接放行寫入 `flag_q2_ral_uninspected_approved`。
   - Q2《柏林之夜》施密特線（清白版解鎖 `ITEM_PRICE_INDEX_1936` vs 造假版不解鎖）與萊曼線（反應 Q1 醫院修繕處置）。
   - Q1 馬丁教學便條步驟自動推進與「略過教學」序列化。
2. **紅線掃描**：執行 `python scripts/lint_redlines.py` 必須為 **0 violations**。
3. **雙解析度實機截圖目視檢查（`1920×1080` 與 `1280×720`）**：
   - 必檢畫面：Q1 馬丁教學便條（案頭查核＋18:00 總帳調帳）、Q1 季末回執「進入下一季」、Q2《柏林晨報》、Q2 五部門切餅、Q2 案頭 `RAL-011` 與馬丁抄件紅筆並排、Q2 電話 102、Q2《柏林之夜》小酒館（施密特）與市立醫院（萊曼）、Q2 抽屜解鎖《1936 基準物價索引卡》。
   - 確認零裁切、零重疊、零孤兒換行、所有邊框 `≥ 2px`、無現代系統彈窗感。
4. **活文件與單次推送**：執行 `python scripts/gen_repo_map.py` 更新 `docs/REPO_MAP.md`，同步更新 `docs/TEST_GUIDE.md`，於 `DEV_LOG.md` 末尾追加 Stage 5 白話紀錄，完成所有驗證後執行單次 `git push`。
