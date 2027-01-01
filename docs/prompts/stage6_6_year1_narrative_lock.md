# Stage 6.6 派工單：1938 第一年（Q1–Q4）全庫文案精修、設定一致性封版與兩項小外觀順修

> **適用專案**：《Project: UNBALANCED（無法平帳）》（Godot 4.8-stable, GDScript, GL Compatibility 2D）
> **發單角色**：系統架構師 ＋ UI/UX 總監 ＋ 文案總編
> **實作紅線**：
> 1. 本單所有中文文案皆經雙技能（`unbalance-narrative` ＋ `chinese-dialogue-editor`）與製作人審定，請 **100% 逐字照抄**，嚴禁自行增刪改寫。
> 2. 結案單次 commit 時，請將本機未提交之 `GEMINI_AGENTS.md`、`docs/prompts/stage6_5_polish_and_bugfix.md` 與 `docs/prompts/stage6_6_year1_narrative_lock.md` 一併納入提交，讓工作區完全乾淨。

---

## 一、跨季設定穿幫、名牌違規與格式分裂統一（必修 6 項）

### 1.1 貝爾格次長全名修正（`q3/05_phone_dialogues.json`、`q4/05_phone_dialogues.json`）
- 分機 `101` 的 `"contact_card_title"` 由誤植之 `"卡爾・貝爾格"` 統一修正為 `"康拉德・馮・貝爾格"`（對齊 `STYLE_SHEET.md` 與 Q1–Q2）。

### 1.2 `STYLE_SHEET.md` 兩層名牌職階紅線統一
- **克拉拉**（`q4/06_berlin_night.json`）：所有 `"speaker_role": "妻子"` 全數改為 `"音樂教師"`（嚴禁直白親屬標籤）；去處 `"title"` 由 `"回家・冬煤抉擇（克拉拉）"` 改為 `"回家・冷爐與冬煤"`。
- **迪特里希**（`q3/05_phone_dialogues.json`、`q3/06_berlin_night.json`、`q4/05_phone_dialogues.json`）：所有 `"role_title"`／`"speaker_role"` 由 `"審計院複核官"` 統一改回 `"審計稽核官"`（5 字，對齊 Q1–Q2）。
- **梅耶**（`q4/06_berlin_night.json`）：所有 `"speaker_role"` 由 `"柏林日報校對"` 改回 `"報社校對"`（4 字，對齊 `STYLE_SHEET.md`）。

### 1.3 Q3–Q4 五部門切餅短名與色票對齊 Q1–Q2（`q3/03_budget_hints.json`、`q4/03_budget_hints.json`）
- 保留各季 `baseline_pct` 與 `low/mid/high` 文字不變，僅將五部門 `label` 與 `accent` 統一回 Q1–Q2 標準：
  - `WAR`：`label = "軍備"`，`accent = "#8C2D28"`
  - `IND`：`label = "重工"`，`accent = "#35516B"`
  - `RAL`：`label = "鐵路"`，`accent = "#6E5A35"`
  - `CIV`：`label = "民生"`，`accent = "#26533D"`
  - `BER`：`label = "內政"`，`accent = "#4A2B4F"`

### 1.4 清除 Q3–Q4 對白多餘外層引號 `「」` 與劇本舞台括號
- **`q3/05_phone_dialogues.json` 與 `q4/05_phone_dialogues.json`**：將所有 `opening`、`choices[].label`、`reply_followup`、`reply_followup_late` 最外層多包的一對 `「` 與 `」` 剝除（內嵌引用如 `「辦事識大體」` 保留，與 Q1–Q2 格式完全一致）。
- **剝除《柏林之夜》對話框內的劇本舞台動作括號與外層引號**：
  - `q3/06_berlin_night.json` `TAVERN_SCHMIDT_Q3` 選項 `ASK_1936_INDEX_Q3` 之 `if_clean` 回覆逐字改為：
    `早替你抄好一份了。這本活頁夾裡記著 1936 年鐵路、燃煤跟五金的乾淨底價，塞進抽屜，以後比對單據省得滿樓跑。`
  - `q4/06_berlin_night.json` `HOME_WINTER_COAL` 選項 `ENDURE_COLD` 回覆逐字改為：
    `……好，我去把盧卡斯房門縫塞上舊報紙。`
  - `q4/06_berlin_night.json` `PRESS_TAVERN_MEYER` 選項 `READ_DELETED_PROOF` 回覆逐字改為：
    `沒改單價，更省事——經濟部直接把市面斷貨的進口黃油、豬油跟精肉從物價指數權重籃裡刪掉了，換成馬鈴薯跟燕麥。明早報紙照樣印「物價指數平穩」。`

### 1.5 公文落章批註（`stamp_texts`）全面去系統黑話（改回純官僚公文批示）
- **`q3/04_dossiers_and_archives.json`**：
  - `RFM-1938-IND-019`：
    - `reduce`: `核減西線築城特別徵調補償款 6 億馬克，實撥 22 億馬克。`
    - `reject`: `駁回西部築城特別徵調補償案，本季不予動支國庫現金。`
  - `RFM-1938-BER-014`：
    - `reduce`: `核減北部省區與大柏林冬季儲煤統購款 2.4 億馬克，實撥 5.6 億馬克。`
    - `reject`: `駁回冬季民用與公立醫院儲煤提前統購案，本季不予預撥。`
- **`q4/04_dossiers_and_archives.json`**：
  - `RFM-1938-BER-023`（徹底清除「零裂痕／提高戒心／造假紀錄」系統詞）：
    - `approve`: `准予備查：同意大柏林市政道路結餘款 1.2 億馬克流用冬季醫療與社福供暖科目。`
    - `reduce`: `依預算法專款專用條款核減至零，原道路工程結餘款悉數繳回國庫。`
    - `reject`: `依預算法專款專用條款駁回流用核備表，原道路工程結餘款悉數繳回國庫。`
    - `prosecute`: `附專款專用條款比對實證，移送帝國審計院第二複核庭立案查辦違規改列科目。`
    - `grey_pen`: `以灰色鋼筆批註改列「寒害防疫臨時供暖科目」歸檔，免辦理次年現金回沖。`
  - `RFM-1938-WAR-021`：
    - `reduce`: `核減蘇台德接收部隊冬防與編裝追加款 4 億馬克，實撥 28 億馬克。`
    - `reject`: `駁回蘇台德接收部隊冬季駐防追加統籌案，本季不予動支。`

### 1.6 地名譯名與相框日期重複修正
- `godot/ui/berlin_night_view.gd`：將 `"總帳封冊。離開威爾海姆街前，今晚去哪裡？"` 改為 `"總帳封冊。離開威廉街前，今晚去哪裡？"`。
- `q3/07_office_items_and_resume.json` `family_photo_back_note.body` 去掉開頭重複日期，改為：
  `夏末的柏林還熱，格奧爾格下午來家裡吃飯，說他們小五金廠這季領到的型鋼只剩去年的七成。盧卡斯把舊課本捆好，準備開學。`
- `q4/07_office_items_and_resume.json` `family_photo_back_note.body` 去掉開頭重複日期，改為：
  `柏林入冬後連著下了三天凍雨。盧卡斯 12 歲生日只烤了半條黑麥蘋果卷，街口煤棧清晨五點就排到轉角。`

---

## 二、Q1–Q4 角色對白與序章去 AI 味精修（逐字鎖稿 10 項）

### 2.1 `q1/00_prologue.json`（第 2、3 頁精修，第 1、4 頁維持不動）
- `pages[1]`：`前任總主計長克萊斯特昨晚突然調去統計局，桌上的茶還沒涼。今早次長貝爾格把你叫進這間屋子，要你接手剩下的爛帳。`
- `pages[2]`：`這份差事每季死薪水 2500 馬克，依法凍漲。城裡的肉價和煤價每個月都在暗處往上爬，家裡還有克拉拉和剛上中學的盧卡斯要養。`

### 2.2 `q1/01_handover_note.json`（全文逐字替換 `body`）
```json
"韋伯：\n\n算起來，從 1923 年我們倆在地下室清點麻袋裡的馬克廢票到今天，也整整十五年了。沒想到最後還是把這張椅子留給你。鑰匙在右邊抽屜裡，茶壺底下的水漬我沒來得及擦。\n\n威廉街這間屋子只認兩樣東西：鐘，和紙。內閣收發處每天傍晚六點準時封袋，總理桌上的那頁總表不能見赤字——帳面上差一馬克，明天早上就會有人替你把門反鎖。另外得先交底：冶金研究公司名下的梅福券，這個季度一過就撞上 120 億馬克上限了，上面不讓贖回，只能暗地無限展期；往後所有補不上的現金窟窿，都得換個「特別承兌國庫券」的名目繼續往外發，壓進同一本暗帳裡。\n\n報價單別只看今年送來的那份。去年工業部和內政部的核價底表我都留在牆邊卷宗櫃裡，對不上的數目拿紅鉛筆圈出來，新舊兩張單子釘在一處，審計院才認帳；光靠嘴說，沒人會幫你扛四年計畫署的脾氣。\n\n桌緣那支灰色鋼筆，是我前兩年配的。要是碰上哪筆帳，上面催著放行、底下又實在湊不齊銀子，灰筆能把缺口換個科目塞進暗帳，讓六點鐘的總表看起來乾乾淨淨。但我得提醒你一句——灰筆的墨水透紙背，擦不掉。我就是因為去年秋天替煤化廠多畫了兩筆，這個月才被「平調」去統計局的。\n\n馬丁嘴上不多話，腿腳快，真想摸清底細就讓他跑一趟；只是他小女兒身子弱，過了四點半就別再打發他出門跑遠路了。別在電話裡把話說滿，總機房的線路都是串在一起的。\n\n—— 克萊斯特，1938 年 3 月 30 日夜"
```

### 2.3 `q1/03_budget_hints.json`（馬丁簡報第 2 句精修，第 1、3 句維持不動）
- `martin_budget_briefing[1]`：`十點半前得先把五個部會的季度配額定下來。軍備和重工今年胃口都大；民生那頭要是壓太緊，市面上的糧煤怕又得漲。`

### 2.4 `q1/06_berlin_night.json`（回家晚餐與咖啡館對白精修）
- `HOME_DINNER`：
  - `round1_opening.text`：`門口的煤氣燈我替你留著。今天烤了豬肩肉，慶祝你搬進總主計長室——格奧爾格聽說消息，也拎了兩瓶啤酒過來，剛陪盧卡斯拼完發條火車。`
  - `round1_dynamic.if_ind_approved_default.text`：`我那小廠訂單排到夏天本來是好事，可今天商工總會放風，說四年計畫署剛拿到一大筆鋼構撥款，民用薄鐵皮的報價立馬又跳了兩分。`
  - `round1_dynamic.if_grey_pen_used[1].text`：`妹夫，剛上任頭一天就忙成這樣？我那威丁區五金廠今年訂單排到夏天本來挺好，可商工總會都在傳今年薄鐵皮會越來越緊。`
  - `round2_options` 中 `SHIELD_FAMILY` 第 2 句（克拉拉回覆）`replies[1].text`：`你一不吭聲，我就知道部裡不好待。別想了，這個月教琴的學費剛收齊，家裡帳還平得過去，早點睡吧。`
- `BECKER_CAFE`：
  - `round2_options` 中 `COLD_WATER_REARM` 的 `label`：`少來這套。你接的那幾座新橋墩，承重到底是按民用卡車算的，還是按裝甲履帶車算的？`

### 2.5 `q2/06_berlin_night.json`（施密特對白去攻略腔與去自報履歷）
- `TAVERN_SCHMIDT`：
  - `ASK_1923_INFLATION.label`：`施密特，梅福券 120 億剛封頂，上頭就換個特別承兌券的名目繼續印。你經歷過 23 年那場通膨，看這回撐得住嗎？`
  - `ASK_1923_INFLATION.replies_by_branch.if_clean[1].text`：`這張 1936 年的基準物價手抄索引卡留給你，鎖進右抽屜。現在各部會報價一個比一個敢開，拿舊底價一對就知道誰在灌水。`
  - `ASK_1936_PRICES.replies_by_branch.if_clean[1].text`：`還好我前年抄了這張 1936 年基準物價手抄索引卡，巴掌大，塞在懷裡正好。既然你還守著不改舊文號的規矩，這張卡歸你了，留著對照各部會的胃口。`

### 2.6 `q3/05_phone_dialogues.json`（馬丁與迪特里希去說明書附身＋統一稱呼「長官」）
- 分機 `102` `opening`：`長官，鐵路局那張煤運結算單多列了 2.4 億樞紐調車費。手邊要是查不到 36 年以前的舊運價底表，我就跑一趟運費覆核科把站務底冊抄回來。`
- 分機 `103` `opening`：`韋伯，入秋了，上半年壓在在途科目裡的舊帳這季都得見真章。今天桌上的單子還順手嗎？`
- 同步將 `q3/06_berlin_night.json` `BEERHALL_MARTIN` 兩段 `round1_dynamic` 開頭的 `"總主計長"` 改為 `"長官"`，以及 `q4/05_phone_dialogues.json` 分機 `102` `opening` 開頭的 `"總主計長，"` 改為 `"長官，"`（全劇馬丁對韋伯口頭稱呼統一為「長官」）。

### 2.7 `q4/06_berlin_night.json`（克拉拉去旁白腔＋梅耶修正錯量詞與冷勁收尾）
- `HOME_WINTER_COAL`：
  - `body`：`凍雨打在公寓窗玻璃上，盧卡斯裹著舊毛毯坐在冷透的爐邊。`
  - `round1_dynamic.if_q3_coal_cut.text`：`回來了？爐子快滅了，配售站下午只肯給半筐碎煤。盧卡斯咳了半晚上，剛睡下。我白天經過夏洛滕堡，看見斯特恩醫師家的診所櫥窗已經釘上木板，門口貼著拍賣條。`
- `PRESS_TAVERN_MEYER`：
  - `DECLINE_CENSORED_PROOF.replies[0].text`：`放心，廢稿我不會塞進你口袋。只是想看看，威廉街管總帳的人還記不記得街上黃油賣多少錢。改天再喝。`

---

## 三、兩項小外觀順修與自動化測試固化

1. **兩項小外觀順修**：
   - `godot/ui/berlin_night_view.gd`：3 個選項時微調按鈕垂直內距與間距（壓緊約 `20–24px`），讓 `42_q4_night_winter_coal_3opts.png` 最上方選項不再遮到克拉拉立繪下巴。
   - `godot/ui/office_props.gd`：抬頭牆面實體卷宗櫃 `ArchiveProp` 向量外觀補齊為 5 層抽屜標牌（`IND`、`RAL`、`BER`、`WAR`、`FIN`），與點開後的 5 個部會抽屜完全一致。
2. **自動化測試更新與結構防呆固化（`godot/tests/run_tests.gd`）**：
   - 同步更新因本單定稿精修而變動之 2 處既有子字串斷言（`martin briefing line 2` 改驗 `"季度配額"`；`Klara opening` 改驗 `"格奧爾格"`）。
   - **新增 1 組跨 Q1–Q4 全庫敘事一致性測試**（使全組測試達 **52 組全綠**）：自動掃描 Q1–Q4 全部敘事 JSON，強制斷言：
     1. 所有名牌 `speaker_role`／`role_title` 不含直白親屬詞（`妻`、`子`），且迪特里希統一為 `審計稽核官`、梅耶統一為 `報社校對`、貝爾格 `contact_card_title` 統一為 `康拉德・馮・貝爾格`。
     2. 所有電話與《柏林之夜》台詞不帶首尾多餘外層 `「...」`、不含全形舞台動作括號 `（...）`。
     3. 所有 `stamp_texts` 不含系統黑話（`裂痕`、`戒心`、`敵意`、`造假紀錄`）。
     4. Q1–Q4 `03_budget_hints.json` 五部門 `label` 統一為 `軍備／重工／鐵路／民生／內政`。
3. **驗證與單次乾淨提交**：
   - `python scripts/lint_redlines.py`（0 violations）、52 組無頭測試全綠、雙解析度重拍並親自目視確認 `01`（5 層卷宗櫃）與 `42`（3 選項不遮克拉拉下巴）等畫面無誤。
   - 更新 `DEV_LOG.md`、`TEST_GUIDE.md`，連同本機未提交之 `GEMINI_AGENTS.md`、`stage6_5_polish_and_bugfix.md`、`stage6_6_year1_narrative_lock.md` 單次 commit 並推送至 `origin/main`。
