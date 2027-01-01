# Stage 6.7：1938 第一年（Q1–Q4）獨立冷讀終版文案鎖稿

> 對應專案：《Project: UNBALANCED（無法平帳）》  
> 適用基線：`origin/main`（`5fc3461`，Stage 6.6 已合併）  
> 性質：**純文案逐字鎖稿＋防呆測試補強**（不改動任何玩法數值、UI 座標或美術資產）  
> 紅線重申：本單內所有引號框定的中文文案皆為製作人審定之**逐字定稿**，請 100% 逐字落檔，**嚴禁自行潤飾、改寫或增刪**。

---

## 一、1938 Q1 逐字修正（6 檔）

### 1. `godot/data/narrative/q1/01_handover_note.json`
- `handover_note.body` 僅替換第 2 段後半與第 4 段「灰筆」句，其餘段落保持原樣，完整定稿如下：
  - 第 2 段後半：將 `另外得先交底：冶金研究公司名下的梅福券，這個季度一過就撞上 120 億馬克上限了，上面不讓贖回，只能暗地無限展期；往後所有補不上的現金窟窿，都得換個「特別承兌國庫券」的名目繼續往外發，壓進同一本暗帳裡。` 改為：
    > `還有樁事得先交底。冶金研究公司名下的梅福券，過完這季就撞上 120 億馬克上限了。上面不讓贖回，只能暗地展期；往後補不上的現金窟窿，全得換個「特別承兌國庫券」的名目繼續往外發，壓進同一本暗帳裡。`
  - 第 4 段：將 `灰筆能把缺口換個科目塞進暗帳，讓六點鐘的總表看起來乾乾淨淨。` 改為：
    > `真要應付上頭，就拿它批個改列科目，把缺口挪進暗帳，讓六點鐘的總表看著乾淨。`

### 2. `godot/data/narrative/q1/03_budget_hints.json`
- `martin_budget_briefing[0]` 改為：
  > `早安，總主計長。克萊斯特先生留下的便箋您看過了吧？今天的《柏林晨報》和這季五個部會的預算配額表，我都擱在您桌上了。`
- `budget_hints.departments` 中 `department_id == "CIV"` 的 `low` 改為：
  > `糧煤配給收緊，倒春寒期間住戶與醫院供暖承壓`

### 3. `godot/data/narrative/q1/04_dossiers_and_archives.json`
- `deputy_audit_copy_doc.fields.batch_subcontract_count.label` 改為：
  > `推算同批次抽成總額`
- `desk_documents` 中 `doc_id == "RFM-1938-BER-002"` 的 `presenter_name` 改為：
  > `格哈德・溫克勒（首都圈市政財務科）`

### 4. `godot/data/narrative/q1/05_phone_dialogues.json`
- `phone_extensions["102"].routing_note` 改為：
  > `承辦卷宗索引預標、收發封袋與跨部會現場調卷。`
- `phone_extensions["102"].choices` 中 `choice_id == "ASK_PREDECESSOR"` 的 `reply_followup` 改為：
  > `他最後一晚把所有灰筆底稿都燒了，只留了一句——「四年計畫署的帳不是算錯，是有人在中間抽成」。您要是真碰上平不了的盤，別一個人扛，讓我去查。`

### 5. `godot/data/narrative/q1/06_berlin_night.json`
- `HOME_DINNER.round1_dynamic.if_grey_pen_used[1].text`（格奧爾格）改為：
  > `妹夫，剛上任頭一天就忙成這樣？我那小廠今年訂單排到夏天本來挺好，可商工總會都在傳，今年薄鐵皮會越來越緊。`
- `BECKER_CAFE.round1_opening.text`（埃里希）改為：
  > `坐，老闆娘漢娜聽說你升了總主計長，特地從櫃檯後頭掏出最後半罐真巴西豆，還多切了兩塊鮮奶油蛋糕。怎麼樣，坐進克萊斯特那間老屋子，感覺比在工科大學熬夜畫圖還累吧？`
- `BECKER_CAFE.round1_dynamic.if_ind_cut_or_prosecute.text`（埃里希）改為：
  > `我們工程處下午已經在傳了，說威廉街來了位硬骨頭，頭一天就敢拿四年計畫署的鋼管單價開刀。林德納那幫人平時在工地上橫慣了，這回總算踢到鐵板。`

### 6. `godot/data/narrative/q1/07_office_items_and_resume.json`
- `personnel_resume.name_label` 改為：
  > `帝國財政部總主計長　漢斯・韋伯`
- `personnel_resume.note_label` 改為：
  > `職責範圍：統籌全國五部會預算核配、中央專案撥款審批、季末國庫總帳簽封。`

---

## 二、1938 Q2 逐字修正（2 檔）

### 7. `godot/data/narrative/q2/05_phone_dialogues.json`
- `phone_extensions["102"].routing_note` 改為：
  > `承辦卷宗索引預標、收發封袋與跨部會現場調卷。`
- `phone_extensions["102"].choices` 中 `choice_id == "ASK_STERN_RUMOR"` 的 `label` 改為：
  > `上季市立醫院那份修繕單，簽字的還是斯特恩醫師。這兩個月內政部那頭，有傳出醫院換人的風聲嗎？`
- `phone_extensions["103"].choices` 中 `choice_id == "PROBE_RAIL_AUDIT"` 的 `reply_followup` 改為：
  > `單價對得上，代表他們學聰明了，改把行政開銷塞進戰備科目裡。沒拿到機務處原始抄件前，別急著蓋移送；這筆混報你要是睜隻眼閉隻眼放過去，年底抽查的頭一份卷宗，我就先調你們財政部。`

### 8. `godot/data/narrative/q2/06_berlin_night.json`
- `TAVERN_SCHMIDT.round2_options` 中 `option_id == "ASK_1923_INFLATION"`：
  - `replies_by_branch.if_clean[1].text` 改為：
    > `這張 1936 年的手抄物價卡留給你，鎖進右抽屜。現在各部會報價一個比一個敢開，拿舊底價一對就知道誰在灌水。`
  - `replies_by_branch.if_falsified[1].text` 改為：
    > `我手裡原留著一張 1936 年的手抄物價卡，本想交給接任的人。等你哪季把桌上的灰筆印洗乾淨了，再來這張桌子找我喝酒。`
- `TAVERN_SCHMIDT.round2_options` 中 `option_id == "ASK_1936_PRICES"`：
  - `replies_by_branch.if_clean[1].text` 改為：
    > `還好我前年抄了這張 1936 年的手抄物價卡，巴掌大，塞在懷裡正好。既然你還守著不改舊文號的規矩，這張卡歸你了，留著對照各部會的胃口。`
- `HOSPITAL_LEHMANN.round2_options` 中 `option_id == "ASK_WINTER_COAL"`：
  - `label` 改為：
    > `院裡這陣子物資還夠用嗎？下個季度報到財政部來的預訂單，你們最緊的是哪一項？`
  - `replies[0].text` 改為：
    > `進口奎寧的批文剛被壓後一季，這我管不了。真要命的是入冬前那 3000 噸鍋爐無煙煤——只要煤沒斷，老病號和小孩總還扛得住。`
  - `memo` 改為：
    > `你提著止咳合劑走出市立醫院；萊曼接替斯特恩醫師簽發內科單據，並託你下季留心醫院 3000 噸冬煤統購單。`

---

## 三、1938 Q3 逐字修正（3 檔）

### 9. `godot/data/narrative/q3/04_dossiers_and_archives.json`
- `desk_documents` 中 `doc_id == "RFM-1938-BER-014"` 的 `fields.berlin_annex.value_text` 改為：
  > `市立醫院冬季鍋爐無煙煤 3000 噸，折合 6.6 萬馬克，另含威丁區民用儲煤場入冬配額`

### 10. `godot/data/narrative/q3/05_phone_dialogues.json`
- `phone_extensions["101"].line_note` 改為：
  > `分機 101　次長室優先接轉`
- `phone_extensions["102"].opening` 改為：
  > `長官，鐵路局那張煤運結算單裡另列了一筆 2.4 億的樞紐調車費，看著不對勁。手邊要是沒有 1936 年的舊運價底表，我就跑一趟運費覆核科調站務底冊。`

### 11. `godot/data/narrative/q3/06_berlin_night.json`
- `CHESS_DIETRICH.body` 改為：
  > `波茨坦廣場旁的老棋社裡，迪特里希已在靠窗那桌擺好了木頭棋盤。`
- `CHESS_DIETRICH.round2_options` 中 `option_id == "ASK_BILL_LEGALITY"`：
  - `replies[0].text` 改為：
    > `法令寫得明白，表外承兌有總理府背書，我們院裡動不了。可跨期遞延不一樣——兩季後帳上回沖對不上，那就是白紙黑字的洞。`
  - `memo` 改為：
    > `迪特里希點破表外承兌與跨期遞延的界線：兩季後帳上回沖對不上，就是白紙黑字的洞。`
- `CHESS_DIETRICH.round2_options` 中 `option_id == "KEEP_BOOKS_BALANCED"` 的 `label` 改為：
  > `我只管把每天進門的單子算平。印油夠不夠，得問央行跟次長。`
- `BEERHALL_MARTIN.round1_dynamic.if_strained.text` 改為：
  > `長官。上回趕外勤把家裡晚飯放涼了，今天本來想趁早去夏洛滕堡替女兒看件羊毛衫，結果一忙又錯過布店打烊。`
- `TAVERN_SCHMIDT_Q3.round1_dynamic.if_clean.text` 改為：
  > `韋伯？上季沒見你過來，我還當你忘了後巷這間小酒館。收發處的小夥子說你查帳沒亂改過一筆歸檔文號。`
- `TAVERN_SCHMIDT_Q3.round2_options` 中 `option_id == "ASK_1936_INDEX_Q3"`：
  - `label` 改為：
    > `前陣子事多抽不開身。今天來是想問，1936 年以前各部會的採購底價表，檔案室還留著嗎？`
  - `replies_by_branch.if_clean[0].text` 改為：
    > `早替你抄好一份了。這張硬卡上記著 1936 年鐵路、燃煤跟五金的乾淨底價，塞進抽屜，以後比對單據省得滿樓跑。`
- `TAVERN_SCHMIDT_Q3.round2_options` 中 `option_id == "CHAT_OLD_RULES_Q3"` 的 `replies_by_branch.if_clean[0].text` 改為：
  > `規矩就一條：別讓單據上的數字自己長腳。這張 1936 年的物價手抄卡你拿去，留著對照各部會的胃口。`

---

## 四、1938 Q4 逐字修正（4 檔）

### 12. `godot/data/narrative/q4/04_dossiers_and_archives.json`
- `deputy_audit_copy_doc.fields.actual_usage_check.value_text` 改為：
  > `1.2 億馬克流用款全數按官方牌價購入無煙塊煤，逐批運抵市立醫院兒科鍋爐房、威丁區孤兒院，以及大柏林各區公立診所、救濟院與市政供暖站，無任何經手人抽成或虛開紀錄`
- `desk_documents` 中 `doc_id == "RFM-1938-WAR-021"` 的 `presenter_name` 改為：
  > `弗里德里希・馮・瓦爾特（陸軍總司令部軍需總監）`

### 13. `godot/data/narrative/q4/05_phone_dialogues.json`
- `phone_extensions["101"].line_note` 改為：
  > `分機 101　次長室優先接轉`
- `phone_extensions["101"].opening` 改為：
  > `韋伯，蘇台德那邊接收完了，瓦爾特將軍的 32 億冬防單子你今天得先批出去。國庫歲入欄多進了一筆 2.5 億的 11 月雜項歲入，那是內政部和稅務署按新令收上來的，別在公文裡多問出處。`
- `phone_extensions["102"].opening` 改為：
  > `長官，溫克勒遞上來那份 1.2 億道路結餘流用案，聽說審計院今早已經盯上了。不過他這人不像是會貪墨的老油條——要我跑一趟市政煤棧，查查這批煤到底進了誰的倉庫嗎？`
- `phone_extensions["103"].choices` 中 `choice_id == "Q4_PROMISE_RULEBOOK"`：
  - `reply_followup` 改為：
    > `那就好。這類違規流用只要附紅筆實證移送過來，院裡年度評核自然會替你記上一筆；要是誰暗地替他改列科目遮過去，底冊上可是擦不掉的。`
  - `contact_note` 改為：
    > `迪特里希明言：附證移送將記評核，暗地改列科目永不抹除`
  - `memo` 改為：
    > `迪特里希：暗地替人改列科目，底冊上可是擦不掉的。`

### 14. `godot/data/narrative/q4/06_berlin_night.json`
- `HOME_WINTER_COAL.round1_dynamic.if_q3_coal_approved.text` 改為：
  > `回來了？今天零下八度，這季家裡吃穿用度加上買煤和過冬菜，一共花了 2100 多馬克，配售站也開始限量登記了。對了，我下午去夏洛滕堡教琴，經過斯特恩醫師家，診所櫥窗全釘上木板貼了拍賣條。`
- `HOME_WINTER_COAL.round2_options` 中 `option_id == "USE_LINDNER_VOUCHER"`：
  - `label` 改為：
    > `別花現金買黑市煤了。林德納早上送來的雪茄盒底下夾著一張 5 噸無煙塊煤提貨券，明早我拿去領。`
  - `replies[0].text` 改為：
    > `林德納？四年計畫署那位處長？……這 5 噸煤收下去，他下回遞單子來你怎麼回絕？算了，先讓孩子屋裡暖起來吧。`
  - `memo` 改為：
    > `動用了林德納雪茄木盒底層的 5 噸無煙塊煤提貨券，克拉拉擔憂這筆人情債不好還。`
- `PRESS_TAVERN_MEYER.body` 改為：
  > `印刷機在牆外低鳴，《柏林日報》校對梅耶把一份油墨未乾的長條紙摺在袖口裡。`
- `PRESS_TAVERN_MEYER.round2_options` 中 `option_id == "READ_DELETED_PROOF"` 的 `replies[0].text` 改為：
  > `沒改單價，更省事——經濟部直接把市面斷貨的進口奶油、豬油跟精肉從物價指數權重籃裡刪掉了，換成馬鈴薯跟燕麥。明早報紙照樣印「物價指數平穩」。`
- `PRESS_TAVERN_MEYER.round2_options` 中 `option_id == "DECLINE_CENSORED_PROOF"` 的 `replies[0].text` 改為：
  > `放心，廢稿我不會塞進你口袋。只是想看看，威廉街管總帳的人還記不記得街上奶油賣多少錢。改天再喝。`

### 15. `godot/data/narrative/q4/07_office_items_and_resume.json`
- `desk_gift_items[0]` 與 `unlockable_drawer_items[0]`（兩處 `LINDNER_CIGAR_BOX` 同步更新）：
  - `subtitle` 改為：
    > `四年計畫署赫爾曼・林德納致意　底層夾 5 噸無煙塊煤提貨券`
  - `detail` 改為：
    > `四年計畫署赫爾曼・林德納致意。紅木盒內排著十二支哈瓦那雪茄，絨布襯底壓著一張「大柏林工業燃料配給站 5 噸無煙塊煤提貨券」。可收進桌下抽屜，或留在桌面。`

---

## 五、防呆測試與交付驗收

1. **同步既有測試子字串斷言（如有）**：檢查 `godot/tests/run_tests.gd` 是否有比對本次修改之舊句（如 `預算切餅表`、`煙煤提貨券`、`黃油` 等），若有請同步更新為新定稿。
2. **擴充 `stage66_year1_narrative_consistency_lock` 守門詞**：在既有的第 52 組測試中，補入全 Q1–Q4 玩家可見字串禁詞掃描：`前三幕`、`切餅`、`黃油`、`煙煤提貨券`、`正規績效`，以及檢查 `q1/07` 履歷卡含 `漢斯・韋伯` 且不含 `明暗帳`、`q2/06` `ASK_WINTER_COAL` `memo` 含 `3000 噸`。
3. **驗收必跑**：
   - `python scripts/lint_redlines.py` 必須 `0 violations`。
   - Godot 4.8 無頭測試 `tests/run_tests.gd` 必須 `52/52` 全綠（本次未動 UI 座標，可免重跑全量 44 張截圖）。
   - 更新 `DEV_LOG.md`，單次 commit（一併納入本派工單 `docs/prompts/stage6_7_year1_final_copy_lock.md`）推送至 `origin/main`，回報確認工作區乾淨。
