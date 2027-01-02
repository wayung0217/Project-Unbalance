# DEV_LOG — 《Project: UNBALANCED（無法平帳）》開發進度日誌

> 本檔案僅供製作人掌握里程碑進度，工程代理讀取時僅准讀檔頭與檔尾各 25 行，程式邏輯真相一律以程式碼與 Git 為準。

## Stage 0：倉庫初始化與規範定案
- 初始化全新 Godot 4.8-stable 專案骨架（`godot/`），配置 `1920×1080` 基準視窗與 `1280×720` 低解析度雙閘門設定。
- 定案專案版 `AGENTS.md` 與 `GEMINI_AGENTS.md`，確立 `sim/`、`data/`、`ui/` 邊界與設計紅線。

## Stage 1：地基護欄、紅線 CI 與 1938 Q1 白箱模擬核心
- 建立紅線靜態掃描腳本與倉庫導航索引自動更新腳本，並啟用 GitHub Actions 雲端 CI 自動檢查。
- 完成白箱常數表與 1938 第一季（Q1）靜態劇本資料（兩份公文、基準合約、三線分機電話與《柏林之夜》二選一），玩家可見文字零禁用符號。
- 完成純模擬核心與存讀檔序列化（零介面依賴），涵蓋掛鐘工時、四枚常規章與灰筆、不可逆造假紀錄、跨期遞延與灰筆切分、零審計裂痕免死條件與十八時停筆預設處置，並通過 8 組 Godot 4.8-stable 無頭自動化測試。

## Stage 2：垂直 200% 雙視角辦公室、Q1 案頭互動切片與雙解析度視覺閘門
- 建立集中式視覺主題色票與零圓角正交元件樣式，並實作 `ART-01` 至 `ART-06` 美術無縫掛載器（缺圖時自動繪製合規雙細線印刷佔位標牌，未來補入 PNG 即可自動替換）。
- 完成垂直雙層辦公室主場景（抬頭視角含柏林窗景、歐洲戰略地圖、內部通告欄、機械掛鐘、歷史卷宗櫃與馬丁協查門廊；低頭辦公桌含《柏林晨報》折放、季度切餅令、多紙張自由拖曳置頂、90 度正交紅鉛筆比對、黃色手算便條紙、常駐零劇透 4＋1 印章托盤、黑膠木轉盤電話聯絡卡與十八時停筆／加班抉擇）。
- 擴充紅線靜態掃描至介面與場景目錄，新增雙解析度截圖檢查腳本與主場景實例化煙霧測試，同步更新倉庫導航索引。

## Stage 3：18:00《帝國總務帳簿》三毒藥平帳、Q1《柏林之夜》與本機存讀檔
- 以精裝雙頁《帝國總務帳簿》平帳介面取代臨時交接單，左頁完整列示期初現金、稅收、自願長債、各公文實撥與副手預設標註、到期回沖與期末國庫餘額（未歸零前鎖死不得封冊過季）；右頁提供增發暗債、跨期遞延與強徵民生三組白箱即時試算與登帳入冊操作。
- 完成 Q1《柏林之夜》二選一敘事畫面（回家與餐桌、貝克爾咖啡館）與季末歸檔回執，支援加班鎖死路徑直接進入冷峻夜歸回執，並提供存入卷宗櫃與重開 1938 第一季試玩按鈕。
- 新增純資料本機存讀檔管理器（`SaveManager`，零介面引用）與三組實體檔案槽存讀檔面板，可於抬頭視角、低頭案頭與季末回執隨時存檔、讀檔並重建案頭公文、印章、紅筆實證、電話紀錄與掛鐘狀態。
- 追加存讀檔磁碟寫入讀取刪除測試與 Stage 3 元件無頭煙霧測試，並擴充雙解析度視覺檢查截圖清單納入總帳平帳雙頁與柏林之夜畫面。

## Stage 3.5：斜角透視真實辦公室重構、結構型防 AI Slop 護欄與本機實機打磨
- 徹底淘汰舊版三欄網頁後台與空框寫字佔位，改以兩層場景架構（`OfficePanorama` 斜角辦公室全景＋預設隱藏之 `FocusLayer` 特寫層）與 Godot 2D 向量繪製全部實體物件（護牆板與變色高窗、歐洲戰略地圖、機械指針掛鐘、四格部會卷宗櫃、副手門廊、黑膠木轉盤電話、折疊《柏林晨報》、待審／已批木盤與錯落耳標、總帳本、暗格抽屜、木柄印章、灰筆、紅鉛筆與三人剪影肖像）。
- 印章與紅鉛筆改為僅在點開公文進入審閱桌墊時自桌緣滑出（永不依真假鎖灰）；紅鉛筆連線改動態綁定兩端紙張隨拖曳同步位移，任一紙張收合、歸還或落章送件時即刻清除跨紙連線不留殘影。
- 全面移除手算便條紙與手打數字輸入框，切餅令、核減金額與《帝國總務帳簿》三毒藥皆改用滑桿與刻度按鈕；電話改為頭像加自然雙回合對話；統一卷宗檔號為 `RFM-1937-IND-001` 並修復總帳暫返案頭後重開的軟鎖。
- 升級紅線靜態掃描（封殺表單元件、括號數字、內部代碼與 AI 味術語，並限制一般按鈕／標籤字數），新增大白話測試指南 `docs/TEST_GUIDE.md` 與 12 組無頭自動化測試，並完成 `1920×1080` 與 `1280×720` 雙解析度 7 張關鍵畫面實機截圖與目視修正。

## Stage 3.6：還原 01 垂直雙視角、情感與報表載體、有效互動與實機試玩體檢
- 還原 `01` 規格的 200% 垂直世界容器 `WorldHost`（1920×2160）：上半部 `HeadUpView` 含左側高窗（天光與遠處屋頂煙囪隨掛鐘與民生物資率變化）、1938 歐洲地圖、動態《總署內部通告欄》、黃銅指針掛鐘與四層部會鐵皮卷宗櫃；下半部 `DeskView` 含折疊《柏林晨報》、黑膠木轉盤電話＋通話備忘便籤條、可翻面《全家福銀框相架》、待審／已批木盤、隨時可 0 分鐘翻閱之《帝國總務帳簿》與實體《桌下木抽屜》，並徹底移除虛構的「馬丁室門」。
- 支援滾輪、`W`/`S`／方向鍵與頂底極簡黃銅視線引導條以 `TRANS_CUBIC` 平滑切換抬頭／低頭視角；開局落在低頭視角並自動展開《柏林晨報》。存檔／讀檔／重開改移回 `ESC` 呼出之 `SystemMenuOverlay`，桌下抽屜還給實體物件（`1930 銀質打火機`、`1936 基準物價索引卡`與四個預留格位）。
- 修正電話重複灰字問題，右側補上零關係形容詞之「人事聯絡卡」與即時「通話備忘條」；接通分機 101／102／103 與副手協查全部接上真實狀態影響（101 影響庇護／戒心、102 可直接把 `RFM-1937-IND-001` 送進案頭審閱區並整合「派馬丁協查」產出 `RFM-1938-IND-004-A` 入工業部卷宗櫃、103 預先報備抽樣增加審計庇護）。
- 切餅令底層與介面同步鎖死合計精確 100%（禁超額歸一化放行），滑桿旁即時以實體單位顯示後果並附「補齊剩餘」「恢復預設」；《帝國總務帳簿》新增可隨時 0 分鐘翻閱的扉頁《前任總主計長交接便箋》＋履歷卡，以及左頁明帳雙池／右頁《四本無法平的帳》2×2 報表；全家福相架翻面會依配給率／強徵／加班動態變換克拉拉短箋；通告欄會隨暗債、審計裂痕與派系摩擦動態釘上紅邊照會與催辦電報。
- 擴充自動化測試至 16 組（全數通過）、靜態紅線掃描 0 violations、更新 `docs/TEST_GUIDE.md` 與 `docs/REPO_MAP.md`，完成 `1920×1080` 與 `1280×720` 共 13 張實機截圖目視檢驗與完整 Q1 模擬試玩，修正桌面側邊漏底與停用按鈕文字對比問題後推送至 `origin/stage-3/office-ui-overhaul`。

## Stage 3.7：實機手感打磨（懷錶、新手引導、穩定紙張、拖曳落章震動、電話回饋與阿拉伯數字統一）
- 低頭視角桌面右下角補齊黃銅《金殼懷錶》（`PocketWatchProp`），附錶鍊、錶冠與與抬頭牆面掛鐘完全同步之真實時針／分針；點擊可查看時間或進入 18:00 封帳選擇。
- 強化新手引導：Q1 首次完成晨間收發進入 11:30 案頭審批時，自動彈出精簡 4 條辦公備忘版《前任總主計長交接便箋》（按「收下便箋」開工）；《帝國總務帳簿》在 Q1 首次打開時預設停在「扉頁交接」，後續打開才回到「總帳四表」。
- 調整待審／已批木盤兩份卷宗耳標水平與垂直錯位（完全內縮不擠邊）；鎖定公文紙張固定尺寸（待審 `590×680` 米白紙＋選中黃銅雙框與「審批中」紙夾，歷史舊檔 `510×520` 藍灰紙＋「歷史舊檔・僅供比對」），選中與接章微光改由上層覆蓋繪製，徹底消除點擊或顯示批註時的尺寸跳動；誤選舊檔時點印章會自動回鎖未批待審公文，拖曳印章放開在舊檔上則彈回並提示「舊檔僅供比對」。
- 桌緣工具改為清晰中文按鈕（`核准`、`核減`、`駁回`、`移送查辦`、`灰色鋼筆`），木柄印章底座與紙面印泥保留德文鋼印主字搭配中文副標；支援按住拖曳半透明印章圖案到公文上放開落章（保留單擊蓋章），並加上 `BUMP!` 壓印動畫（`1.22× → 1.0×`、`0.09s`）、桌面微震（`5px` 雙向衰減 `0.14s`）與 `AudioStreamGenerator` 低頻木章落紙音效（無頭環境安全跳過）。
- 電話通話後即時更新三處實體回饋：右側人事聯絡卡手寫「行政批註」、對話區下方「行政回執」條，以及掛斷後桌面通話備忘條黃銅高光微閃；全遊戲劇本資料與介面文字全面將中文大寫／漢字數字統一為易讀阿拉伯數字。
- 擴充自動化測試至 19 組（全數通過）、靜態紅線掃描 0 violations，完成 `1920×1080` 與 `1280×720` 雙解析度截圖目視檢查並同步 `docs/TEST_GUIDE.md` 與 `docs/REPO_MAP.md`。

## Stage 4.1：《柏林之夜》3 回合炭筆頭像對談重做 ＋ 紅鉛筆遮擋層級修復
- 於 `PortraitSilhouette` 新增三款可無縫替換外部 PNG 之 1930 年代炭筆肖像向量繪製：`klara`（克拉拉，盤髮髮髻與針織開襟領）、`georg`（格奧爾格，圓領工裝與微蓄鬍）、`erich`（埃里希，立領風衣青年工程師），分別對應 `PORTRAIT-KLARA`、`PORTRAIT-GEORG`、`PORTRAIT-ERICH`，並支援縮略與大尺寸等比繪製。
- 將《柏林之夜》升級為 3 回合自然對談流程：選點卡片左側附人物縮略頭像；對談介面採暖黃夜間檯燈紙箋雙欄排版，換人說話時即時切換左側頭像與姓名身分，第 1 輪依白天行為動態插入對應台詞（造假灰筆優先於核減／移送，再落回預設放行），第 2 輪雙選項落定後自動捲動呈現第 3 輪收束兩段對白與不劇透「當晚記要」，季末歸檔回執同步列出當晚去向與記要；全數對白與記要逐字寫入 `godot/data/q1_data.json`。
- 擴充 `GameState.character_trust`（`klara`、`georg`、`erich`）與 `night_memo_text` 完整序列化，於 `GameSession` 新增 `commit_night_dialogue_choice` 與白日分支判定。
- 修復 `RedPencilOverlay` 跨層遮擋瑕疵：當兩張已連線公文上方覆蓋第三張無關公文時，受遮擋之紅線與端點框自動降透為 `alpha = 0.18` 淡痕虛線，移開後即時恢復實色。
- 擴充無頭測試至 24 組（全數通過）、靜態紅線掃描 0 violations、雙解析度截圖擴充至 18 張並完成目視確認，同步更新 `docs/REPO_MAP.md` 與 `docs/TEST_GUIDE.md`。

## Stage 4.2：獨立文案分檔目錄、開局序章、切餅即時短評、RPG 演出《柏林之夜》、HiDPI 銳利化與鉛字打字機字體
- 將 Q1 全部文案拆分為 `godot/data/narrative/q1/` 下 7 份獨立 JSON 檔（`00_prologue` 至 `06_berlin_night`），`GameSession` 啟動時自動合併載入，並同步強化 `scripts/lint_redlines.py` 對 `godot/data/narrative/` 全目錄套用敘事禁詞與禁用符號檢查。
- 全劇統一短名與上下兩層極簡職階名牌（主角姓氏「韋伯」，電話與《柏林之夜》去除直白親屬標籤；交接便箋抬頭改為「韋伯：」並更新副標與短名落款；聯絡卡檔案標題與公文呈報欄保留全名）。
- 新增 4 頁逐字開局序章《上任第一晨》（深胡桃暗幕配淡黃銅細框，支援點一下補完、再點進下頁與右上角略過，僅於全新 Q1 開局播放一次並納入存讀檔）。
- 升級季初切餅介面為五部門（軍備、重工、鐵路、民生、內政）並加入頂部總註與隨滑桿即時切換的鉛筆手寫色短評。
- 將《柏林之夜》全面改版為全幅夜間場景背景（支援 `BG-HOME-DINNER`、`BG-BECKER-CAFE` 無縫替換 PNG）、放大版炭筆半身立繪與底部經典 RPG 逐字對話框（附繼續三角標、平滑換人淡入與浮層雙選項／當晚記要橫幅）。
- 開啟 HiDPI 支援並將全介面框線預設提高至至少 `2px` 避免縮窗消失；置入開源商用字體 **Noto Serif TC**（鉛字印刷主體）與 **Special Elite**（復古打字機數字與檔號），全面淘汰現代無襯線系統預設字感。
- 擴充無頭測試至 28 組（全數通過）、紅線靜態掃描 0 violations，並完成 `1920×1080` 與 `1280×720` 共 19 張雙解析度實機截圖目視檢查（微調 RPG 立繪與浮層間距消除重疊）。

## Stage 4.3：SSOT 八檔集中、防抖逐字排字、先交接後馬丁簡報與柏林之夜選項強化
- 新增 `godot/data/narrative/q1/07_office_items_and_resume.json` 並清空 `godot/data/q1_data.json` 重複敘事正文，達成 Q1 全 8 份獨立 JSON 唯一真相來源（SSOT）。
- 序章、`MartinBriefingView` 與《柏林之夜》對話框全面強制靠左＋靠上對齊並以 `visible_characters` 預排字，徹底消除逐字顯示時的左右位移與跳行。
- 重排全新 Q1 開局體驗流為「序章 ➔ 交接便箋 ➔ 馬丁切餅簡報（兩句定稿）➔ 切餅帳頁」，新增 `onboarding_briefing_done` 並納入存讀檔序列化，讀檔恢復中途進度不重複觸發。
- 強化《柏林之夜》第 2 輪雙選項按鈕為亮暖羊皮紙底、2px 亮黃銅框（懸停加粗至 4px）、深墨字與 `▸ ` 前綴；餐桌線 `HOME_DINNER` 支援 `round1_dynamic` 陣列，確保灰筆分支依序由克拉拉與格奧爾格露臉發言後才顯示選項。
- 擴充無頭測試至 32 組全綠、紅線靜態掃描 0 violations，完成 `1920×1080` 與 `1280×720` 共 21 張截圖目視檢驗及 A/B/C 三輪完整實機流程試玩，同步更新 `docs/REPO_MAP.md` 與 `docs/TEST_GUIDE.md`。

## Stage 4.4：Q1 文案終審清洗與四幕正史時間線／道具對齊
- 依定稿逐字更新 `godot/data/narrative/q1/` 五份敘事 JSON（`00_prologue`、`03_budget_hints`、`04_dossiers_and_archives`、`05_phone_dialogues`、`07_office_items_and_resume`）：統一引號為「」、將預算表頭改為公文式標題、清除印章說明書腔與提前劇透、統一稱謂為「韋伯」／「總主計長」、修正入部年為 1923 年與盧卡斯出生年為 1926 年。
- 將開局抽屜道具替換為正史物件「舊檔案室黃銅鑰匙」（`ITEM_ARCHIVE_BRASS_KEY`）與「威瑪時期黃銅計算尺」（`ITEM_WEIMAR_SLIDE_RULE`），將 1930 銀質打火機與 1936 基準物價索引卡留回後續季度解鎖，並同步對齊 `main_office.gd` 預設選取 ID 與 `office_props.gd` 的抽屜向量圖示。
- 同步更新 `godot/tests/run_tests.gd` 中對應預算表頭舊字串的斷言，通過紅線靜態掃描（0 violations）與 32 組無頭測試全綠。

## Stage 4.5：Q1 開局補回晨報、卷宗已批狀態與移送反饋、馬丁協查併入 102 電話互斥、時間流逝鐘面回饋
- 調整全新 Q1 開局順序為「序章 ➔ 交接便箋 ➔ 《柏林晨報》 ➔ 馬丁簡報（擴充為 3 句含下午六點封袋提醒）➔ 五部門切餅」，重開本季則跳過前三段直進《柏林晨報》與切餅；定稿文案寫入 `03_budget_hints.json`。
- 更新 `PaperCard` 右上角狀態標籤，未蓋章顯示「審批中」、蓋章後即時切換為沉穩色調之「已核准／已核減／已駁回／已移送／已補登」，並修正公文初次展開因換行計算暫時拉高的高度異常，確保蓋章印記與批註完整露在印章排上方。
- 實作「移送查辦」三態即時物理反饋（文案定稿寫入 `04_dossiers_and_archives.json`）：無證移送印出深紅退件批註並於通告欄釘上迪特里希《無證移送退件警誡單》；僅附 1937 舊表移送顯示核價爭議複核通報（不揭發抽成）；憑 `RFM-1938-IND-004-A` 連線移送才寫入 `flag_ind_kickback_exposed = true`、推升迪特里希信任與工業部敵意並釘上《萊茵工業運輸社立案查辦通報》。
- 移除獨立「派馬丁協查」按鈕，將 `DISPATCH_RUHR_AUDIT` 併入 `102 馬丁` 電話三選一互斥選項（`05_phone_dialogues.json`），派查耗時 40 分鐘並將密查便條送入卷宗櫃與案頭，選任一項後本季 102 即完成不可重覆操作。
- 新增跨視角時間推進鐘面回饋：掛鐘與懷錶指針平滑撥動並泛起短暫黃銅光暈，右上角浮出 1.8 秒自動淡出之暖銅提示條（附同步小鐘圖示與自然中文，無括號數字）。
- 擴充無頭測試至 37 組全綠、紅線靜態掃描 0 violations，完成 `1920×1080` 與 `1280×720` 共 24 張雙解析度截圖目視檢查，同步更新 `docs/REPO_MAP.md` 與 `docs/TEST_GUIDE.md`。

## Stage 5：多季推進底盤 ＋ Q1 馬丁分步實體教學 ＋ 1938 Q2 完整可玩
- 建立 Q2–Q4 共通多季推進底盤：`SimConstants` 納入季別資料路徑對照表，`GameState` 擴充並完整序列化 `tutorial_completed`、`desk_gifts` 與 `character_trust`（新增 `schmidt`、`lehmann`），`GameSession` 實作 `advance_to_next_quarter()` 與依存檔季別自動還原資料檔。
- 將 102 馬丁現場協查、紅筆取證與移送查辦全面資料驅動化（`deputy_audit_config`），並新增跨季抽屜道具解鎖與中繼查詢（含 `can_place_on_desk` 預留 Q3 證物上桌）。
- 實作 Q1 馬丁非阻斷式 8 步實體教學便條（`godot/ui/tutorial_coach.gd`＋`08_tutorial_coach.json`），附黃銅微亮框與「略過教學」按鈕；案頭與 18:00 總帳採緊湊佈局零遮擋。
- 完成 1938 Q2 全套 6 份鎖稿敘事 JSON（`q2_data.json`＋`godot/data/narrative/q2/`）：Q2《柏林晨報》、五部門切餅、`RFM-1938-RAL-011`／`WAR-007`／`RAL-002`／`RAL-011-A` 查核鏈、102 派查 `DISPATCH_RAIL_AUDIT`、以及《柏林之夜》施密特（後巷小酒館，清白版解鎖《1936 帝國基準物價手抄索引卡》）與萊曼醫師（市立醫院，回應 Q1 醫院修繕處置）兩條 RPG 演出與對應 2D 向量美術；卷宗櫃擴充 `RAL 鐵路總局` 抽屜、季末回執加入「進入下一季」按鈕。
- 擴充無頭測試至 42 組全綠、紅線靜態掃描 0 violations，完成 `1920×1080` 與 `1280×720` 共 34 張雙解析度實機截圖目視檢查（修正教學便條緊湊模式與過期提示條遮擋），同步更新 `docs/REPO_MAP.md` 與 `docs/TEST_GUIDE.md`。

## Stage 6：1938 Q3＋Q4 合併包（跨季物價卡紅筆、特別罰款入庫、桌面禮盒與溫克勒四態案）
- 完成引擎底盤擴充與 Q1 教學便條單行順修：`SimConstants` 註冊 Q3／Q4 路徑、新增 `TRUST_CHAR_MEYER` 與 Q4 溫克勒／冬煤常數；`GameState` 與 `EconomyEngine` 支援 `quarter_special_levy_b`／`quarter_special_levy_label` 特別歲入無聲入帳；`08_tutorial_coach.json` 之 `BALANCE_LEDGER` 逐字對齊定稿。
- 完成 1938 Q3（盛夏）與 Q4（嚴冬）全套鎖稿 JSON（`q3_data.json`、`q4_data.json`、`godot/data/narrative/q3/`、`q4/`）：包含 Q3 `RFM-1938-RAL-018` 雙路徑取證（持 `ITEM_PRICE_INDEX_1936` 可自抽屜「攤上案頭」免派查直接紅筆實證，或走 102 `DISPATCH_COAL_FREIGHT_AUDIT` 派馬丁抄件）、Q3 `IND-019` 全額核准跨季生成 Q4 桌面禮盒 `LINDNER_CIGAR_BOX`（核減則釘上抗議電報）、Q3 條件補訪施密特與馬丁壓榨分歧。
- 完成 Q4 十一月特別財產罰款首期歲入 `+2.5` 億無聲列於總帳左頁、桌面右側 2D 向量林德納雪茄木盒（含「收進抽屜」／「留在桌面」）、溫克勒 `RFM-1938-BER-023` 四態處置光譜（核准／灰筆／駁回／附 `BER-001` 移送）、回家冬煤三態抉擇（條件顯示林德納煙煤提貨券並寫入 `TRIG_ACT1_LINDNER_FAVOR`）與梅耶後巷酒館（`FLAG_MEYER_TRUST_SEED`），並補齊 5 項 2D 向量美術資源掛載。
- 修正 `PaperCard` 對非整數請款額（`12.4` 億／`1.2` 億）之小數顯示；通過紅線靜態掃描（0 violations）、48 組無頭測試全綠，並完成 `1920×1080` 與 `1280×720` 共 44 張雙解析度實機截圖目視檢查（含 Stage 6 新增 `34`～`43` 共 10 張）。

## Stage 6.5：Q1–Q4 實機試玩除蟲、防 Slop 文案修訂與全按鈕體檢
- 逐字套用 Q1–Q2 三份定稿文案修正：`03_budget_hints.json` 馬丁簡報第 3 句、`08_tutorial_coach.json` 全部 8 步去說明書短句、以及 Q2 `05_phone_dialogues.json` 迪特里希 `PROBE_SPECIAL_BILLS_AUDIT` 消除「裂痕」系統詞穿幫。
- 徹底修復教學便條首幀半屏大黃紙與四角亂跳：先鎖定內文寬度並強制將高度夾在緊湊 `76–92px`／一般 `86–104px`（上限 `108px`）；將所有步驟統一固定在底部安全錨點 `(360, 834)`（僅 18:00 總帳維持頂部 `y = 6`），並微調電話疊層高度與邊距避免與固定教學條重疊。
- 大幅強化抬頭／低頭導引按鈕（`380×46` 水平置中、深胡桃底＋`2px` 黃銅微光呼吸框，顯示「▲ 抬頭看牆面　卷宗櫃・掛鐘・通告欄」與「▼ 低頭回案頭　公文・電話・總務帳簿」），並補上存讀檔面板開啟時忽略 `W`／`S` 快捷鍵之防呆。
- 下移《柏林之夜》第 2 輪選項框與第 3 輪記要框，底對齊於對話框上方安全距（避開左側角色名牌），並同步修復記要框首幀高度誤膨脹與顯示順序。
- 徹底修復跨季電話殘留：`advance_to_next_quarter()` 與 `_setup_initial_state()` 明確清空 `phone_memos`、所有 `PHONE_NOTE_*`／`PHONE_RECEIPT_*` 旗標與 `MARTIN_LATE_DISPATCH_REPLY`。
- 新增 3 組 Stage 6.5 專項回歸測試（共 51 組全綠）、`lint_redlines.py` 0 violations，重拍並目視複檢 `1920×1080`／`1280×720` 雙解析度截圖，同步更新 `docs/REPO_MAP.md`、`docs/TEST_GUIDE.md` 與 `DEV_LOG.md`。

## Stage 6.6：1938 第一年（Q1–Q4）全庫文案精修、設定一致性封版與兩項小外觀順修
- 逐字套用 Q1–Q4 全部定稿文案精修：修正貝爾格全名（`康拉德・馮・貝爾格`）、統一 `STYLE_SHEET.md` 名牌職階（克拉拉改`音樂教師`、迪特里希改`審計稽核官`、梅耶改`報社校對`）、統一 Q3–Q4 五部門切餅短名與色票（`軍備／重工／鐵路／民生／內政`）、清除多餘外層引號 `「」` 與劇本舞台括號、將 Q3–Q4 `stamp_texts` 全面改回純官僚公文批示，並修正`威爾海姆街`→`威廉街`與相框重複日期。
- 逐字精修序章第 2–3 頁、前任交接便箋、馬丁簡報第 2 句、Q1 餐桌與咖啡館對白、Q2 施密特對白、Q3–Q4 馬丁稱呼統一「長官」、Q4 克拉拉冬煤對白與梅耶收尾。
- 完成兩項小外觀順修：`berlin_night_view.gd` 3 選項壓緊垂直內距與間距避免遮擋克拉拉立繪下巴；`office_props.gd` 抬頭牆面卷宗櫃補齊為 5 層抽屜標牌（`IND`、`RAL`、`BER`、`WAR`、`FIN`）。
- 同步更新 2 處既有測試子字串斷言，新增第 52 組跨 Q1–Q4 敘事一致性防呆測試；通過 `lint_redlines.py`（0 violations）、52 組無頭測試全綠與 `1920×1080`／`1280×720` 雙解析度目視複檢（`01`、`42`）。

## Stage 6.7：1938 第一年（Q1–Q4）獨立冷讀終版文案鎖稿
- 逐字套用 15 份 Q1–Q4 敘事 JSON 定稿文案（含 `q4/07_office_items_and_resume.json` 內 `desk_gift_items` 與 `unlockable_drawer_items` 兩處 `LINDNER_CIGAR_BOX` 同步更新），統一「漢斯・韋伯」、`5 噸無煙塊煤提貨券`、`3000 噸`、`奶油`、`抽成`、`預算配額表`等用語，未更動任何玩法數值或 UI 排版。
- 同步更新 `run_tests.gd` 內 `clean Schmidt reply hands over card` 舊子字串斷言（`手抄索引卡` → `手抄物價卡`），並於第 52 組測試擴充全 Q1–Q4 禁詞掃描（`前三幕`、`切餅`、`黃油`、`煙煤提貨券`、`正規績效`）與 `q1/07` 履歷卡、`q2/06` `ASK_WINTER_COAL` 備註守門。
- 通過 `python scripts/lint_redlines.py`（0 violations）與 Godot 4.8 無頭測試 `52/52` 全綠。

## Stage 7：1939 Q5 實裝、央行背書函與格奧爾格求援雙態閉環
- 新增 1939 Q5 全套 7 份逐字鎖稿 JSON（q5_data.json 與 godot/data/narrative/q5/ 6 檔），於 SimConstants 註冊 Q5_DATA_PATH、TRUST_CHAR_HARTENSTEIN 與 Q5 門檻／權重常數，並保留 Q1–Q4 既有鎖稿原封不動。
- 擴充 GameSession：RFM-1939-IND-003 兩階移送（舊檔 RFM-1938-FIN-001 覆函退回補證，馬丁抄件 RFM-1939-IND-003-A 才正式立案查辦）、核減抗議紅電、全額核准排程 Q7 重工產能提升與 Q6 雪茄禮盒防重複標記；RFM-1939-RAL-006 核准／核減與駁回權重；哈爾滕斯坦私宅表外暗帳 200 億分流與 ITEM_HARTENSTEIN_MEMO_DRAFT 解鎖及 0 分鐘不可逆焚毀；HOME_GEORG_PLEA 條件選項過濾；以及相框背面煤荒回流短箋條件切換。
- 新增 3 項無縫換圖 2D 向量美術（BG-HARTENSTEIN-STUDY 格魯內瓦爾德書房夜景、PORTRAIT-HARTENSTEIN 央行副總裁炭筆半身像、抽屜《央行貼現合規背書函》厚棉紙火漆印圖示），並於桌下抽屜新增正交暗紅邊「焚入菸灰缸」按鈕與平靜焚毀提示。
- 通過 scripts/lint_redlines.py（0 violations）、Godot 4.8 無頭測試 58/58 全綠（新增 6 組 Q5 專項測試，並更新 Stage 5 has_next_quarter 邊界斷言至 Q6），以及 1920×1080 與 1280×720 雙解析度 50 張實機截圖目視檢查（含微調書房木箱、檯燈與瓷茶壺位置避免重疊）；同步更新 docs/REPO_MAP.md、docs/TEST_GUIDE.md 與 DEV_LOG.md。

## Stage 8：1939 Q6（第一幕第 6 季）實裝、首筆血帳、迪特里希巡桌與普魯士俱樂部私宴
- 新增 1939 Q6 全套 7 份逐字鎖稿 JSON（`q6_data.json` 與 `godot/data/narrative/q6/` 6 檔），於 `SimConstants` 註冊 `Q6_DATA_PATH`、`TRUST_CHAR_LINDNER` 與 Q6 權重／曝險常數，並保留 Q1–Q5 既有鎖稿原封不動。
- 擴充 `GameSession`：Q6 跨季雪茄木盒防重複補擺；`RFM-1939-BER-017` 首筆血帳與特別治安機密免附令（紅筆比對 `RFM-1938-FIN-002` 不判浮報、核准計首筆血帳並解鎖 `ITEM_WOLF_DIRECT_CARD`、移送走 `SEAL_EXEMPTION_BLOCKED`）；`RFM-1939-IND-022` 兩階移送與 `RFM-1939-WAR-015` 核減權重不雙倍疊加；`check_q6_dietrich_walkthrough()` 巡桌查雪茄盒冪等曝險與官箴警示紅單；萊曼 3 分支／林德納 4 分支防穿幫與條件選項互斥；相框背面格奧爾格停爐短箋條件切換；並相容 `03_budget_hints.json` 的字典型 `departments` 結構。
- 新增 3 項無縫換圖 2D 向量美術（`BG-PRUSSIAN-CLUB` 普魯士俱樂部深綠呢牌桌夜景、`PORTRAIT-LINDNER` 林德納條紋西裝炭筆立繪、抽屜《沃爾夫直線聯絡箋》冷灰卡紙圖示），並補上 `BG-HOSPITAL-CORRIDOR` 背景映射與通告欄官箴警示紅單。
- 通過 `scripts/lint_redlines.py`（0 violations）、Godot 4.8 無頭測試 64/64 全綠及 `1920×1080` 與 `1280×720` 雙解析度 55 張截圖目視檢查；同步更新 `docs/REPO_MAP.md`、`docs/TEST_GUIDE.md` 與 `DEV_LOG.md`。

## Stage 8.1：公文「三秒掃描」版面重構與案頭即時國庫壓力條（Q1–Q2 先行驗證）
- 在 `GameSession` 新增唯讀 `get_desk_treasury_snapshot(preview_doc_id, preview_stamp_type)` 純查詢函式，即時計算當季進帳、已批支出、結餘／赤字與蓋章前試算（不修改狀態、不扣工時）。
- 重構 `PaperCard` 待審公文為「精簡頂部文號列＋雙欄大案名與印章式要款金額盒（`AmountHeroBox`）＋左右兩欄對照查核表（`DualColFieldButton`）＋底部馬丁鉛筆換算條（`ConsequenceStrip`）」，移除原本 4 條冗餘元資料長條，並對未提供 `short_title` 的 Q3–Q6 公文自動安全 fallback 至原欄位；同時修正首次排版自動換行造成卡片爆高至 1683px 的問題，鎖定在 640px 基準內。
- 在案頭審閱 `top_bar` 嵌入 `DeskTreasuryStrip`，即時顯示進帳、已批、結餘／暗紅赤字態（`#6B1F1C`），並支援滑鼠懸停與拖動印章時於右側預覽蓋章後結餘。
- 依定稿逐字為 Q1–Q2 四份案頭公文（`IND-004`、`BER-002`、`RAL-011`、`WAR-007`）增補 `short_title`、`short_presenter`、`plain_consequence`，完整保留既有欄位不動、嚴禁改動 Q3–Q6 JSON。
- 新增 2 組 Stage 8.1 無頭測試（`66/66` 全綠），通過 `lint_redlines.py`（0 違規）與 `1920×1080`／`1280×720` 雙解析度 `visual_check.py` 實機目視檢查（確認 `09`、`22`、`24`、`29`、`35` 號截圖零爆高、零重疊、不擠壓按鈕），同步更新 `docs/REPO_MAP.md`、`docs/TEST_GUIDE.md` 與 `DEV_LOG.md`。

## Stage 8.2：統一標準六格請款單、Q1–Q2 帝國物價公報、實用單一檔案櫃與紅筆雙向核驗
- 在 `GameSession.red_pencil_compare` 新增 `alt_evidence_matches`（多組實證來源）與 `compliant_checks`（合規核價通過），回傳鍵新增 `verified_clean`（預設 `false`），並於 Q2 `RAL-011` 核對機車頭單價（含 `RFM-1938-PRC-Q2` 與 `RFM-1937-RAL-002`）時同步維持 `baseline_checked = true`；Q1–Q2 四份公文 `document_states` 新增 `verified_clean` 與 `verified_clean_summary` 初始化。
- 依定稿逐字更新 Q1／Q2 `04_dossiers_and_archives.json`（Q3–Q6 原封不動）：首位新增 `PRICE_GAZETTE` 物價公報（`RFM-1938-PRC-Q1`、`RFM-1938-PRC-Q2`，含採購結算通則與官價／市價對照），保留既有 `RFM-1937-IND-001` 與 `RFM-1937-RAL-002` 於第 2 位；四份待審公文統一為標準六格請款單（Hero 申請總額＋固定 5 列：`預算科目`、`主項單價`、`採購規模`、`附加雜項`、`法規會簽`），移除 Q2 `RAL-011` 與 `WAR-007` 之劇透型 `plain_consequence`。
- 升級 `PaperCard`：`StandardFormTable` 外框 `2px`、緊湊印刷表格列（左欄 `106px` `#E6DBC2`＋`1px` 分隔線）並維持 `DESK_CARD_SIZE` `590×680`；新增物價公報結算通則深色字條與三欄表（`品項`、`官方核定牌價`、`本季市面實價`），並維持 `ARCHIVE_CARD_SIZE` `510×540` 以相容既有遮擋層級測試；新增獨立綠色 `VerifiedCleanStrip`（`show_verified_clean`）與紅筆實證列互不遮擋。
- 重構 `main_office.gd` 檔案櫃為單一寬版「本季可查底冊」清單（移除 5 個空部會分頁），依類型顯示 `物價公報`／`馬丁密查`／`部會基準` 徽章並標示 `已在案頭`／`抽出底冊`；接入紅筆雙向回饋（合規顯示綠色「核價相符・無浮報」且不畫紅叉，失手提示「兩欄無直接對應，請換欄比對」），並於重新開卡與 `_sync_all_visuals()` 還原 `verified_clean` 狀態。
- 更新舊版 `ArchiveDrawerBtn_*` 斷言並新增 3 組 Stage 8.2 測試（`69/69` 全綠）；通過 `lint_redlines.py`（0 violations）與 `1920×1080`／`1280×720` 雙解析度目視驗證（含 `09`、`24`、`29` 及新增 `55_stage8_2_archive_cabinet.png`、`56_stage8_2_q1_price_gazette.png`），同步更新 `docs/TEST_GUIDE.md`、`docs/REPO_MAP.md` 與 `DEV_LOG.md`。

## Stage 8.2.5：Q1–Q2 審計閉環修正（馬丁便條去 Slop、移送即時回執、外勤直出結論、分部門檔案櫃與跨季歸檔）
- 依定稿逐字更新 Q1–Q2 四份案頭公文 `plain_consequence`、分機 102 對話文案（釐清官價表核減與外勤金流實證定位，並補上 Q2 新進底冊自然過渡）、`RFM-1937-RAL-002` `intake_badge`（「本季收發處新歸檔」），並於 `q1_data.json` 與 `q2_data.json` 增補 `deputy_audit_conclusion`；Q3–Q6 JSON 原封不動。
- 擴充 `GameState` 與 `GameSession`：`_execute_deputy_audit` 查畢直接將 `deputy_audit_conclusion`、`evidence_found = true` 與密查文號自動附卷（免重劃紅線、手動比對仍冪等，並透過 `call_phone` 一併回傳）；新增 `archived_past_documents` 並完整序列化，跨季時自動將已批公文以 `PAST_STAMPED_DOC` 保留原批覆紀錄歸入對應部門檔案櫃。
- 升級 `PaperCard` 與 `main_office.gd`：新增深暖紙底 `DeputyAuditStrip`（左側 `4px` 深紅豎條）於外勤回報後直接掛載結論；新增 `ProsecuteReceiptOverlay`（依五類移送結果切換暗紅／琥珀黃／深藍火漆／深灰頂條與即時後果正文，按「收執歸檔」關閉）及 `移送查辦` 懸停提示條；重構檔案櫃為「預設總覽＋左側 7 顆分部門抽屜附份數（全形空格加份數、無括號數字）＋暖銅色新歸檔標籤」。
- 更新 `stage45_prosecute_three_tier_feedback`、`stage65_q1_to_q4_buttons_and_layout_sweep`、`stage8_2_unified_archive_cabinet_ui` 以對齊 Stage 8.2.5 規則，並新增 3 組專項測試（`72/72` 全綠）；通過 `lint_redlines.py`（0 violations）與 `1920×1080`／`1280×720` 雙解析度截圖目視驗證（含 `21`、`30`、`55`、`56` 及新增 `57`、`58`、`59`），同步更新 `docs/TEST_GUIDE.md`、`docs/REPO_MAP.md` 與 `DEV_LOG.md`。

## Stage 8.3：個人利害開場、馬丁今晨速記、克拉拉家計帳單、雙欄季末回執與移送方案 B 收尾
- **引擎層（方案 B）**：`SimConstants` 新增 `PROSECUTE_FORFEITURE_BONUS_B = 1.5`；`GameState` 新增 `quarter_forfeiture_b` 並完整存讀檔序列化；`EconomyEngine.calc_cash_end_b` 尾端新增預設 `0.0` 之可選參數 `forfeiture_b` 以相容舊呼叫端；`GameSession.apply_stamp` 於 `KICKBACK_EXPOSED` 立案時加發 `+1.5` 億查封罰沒入庫（於回傳字典新增 `forfeiture_b`、推進下一季重置歸零），並即時反映於 `get_desk_treasury_snapshot` 頂部國庫餘額條與結算帳簿。
- **Q1–Q2 文案更新（逐字鎖稿，Q3–Q6 原封不動）**：更新 `q1/00_prologue.json` 四頁個人利害開場、`q1/02_morning_paper.json` 與 `q2/02_morning_paper.json` 新增 `plain_brief`（馬丁今晨局勢速記），並更新 `q1/04_dossiers_and_archives.json` 之 `kickback_notice_body` 與 `RFM-1938-IND-004` 移送落章文案。
- **UI 層收尾與改版**：`PaperCard` 於馬丁外勤 `DeputyAuditStrip` 顯示時自動隱藏重複的「紅筆實證」單行（保留純手動紅筆比對時的顯示）；`main_office.gd` 替換移送回執單 5 條通用文案（去系統黑話與「撥款 0 億馬克」），並於晨報版面新增 `MorningPaperPlainBriefPanel`（Q3–Q6 自動隱藏）；`LedgerSettlementView` 對駁回／移送零撥款項改顯示「停撥」取代 `-0.0`，並新增綠字 `LedgerForfeitureRow`（`審計院查封罰沒入庫 +1.5`）；`BerlinNightView` 季末回執改版為左右雙欄（`ImperialLedgerCol` 帝國明帳總表與 `HouseholdBillCol` 克拉拉手寫家計帳單，移除赤裸「風險總值」改呈人話「審計院存查狀態」，並依當季開支／配給／通膨動態切換 3 檔克拉拉短箋與透支徽章）。
- 更新 `stage42_prologue_four_pages_and_skip` 以對齊新序幕，並新增 3 組 Stage 8.3 專項測試（`75/75` 全綠、無腳本錯誤）；通過 `lint_redlines.py`（0 violations）與 `1920×1080`／`1280×720` 雙解析度截圖目視檢查（確認 `00`、`03`、`17`、`27`、`34`、`57`、`58` 及新增 `60_stage8_3_ledger_forfeiture.png`、`61_stage8_3_dual_receipt_forfeiture.png` 無重疊、無裁切），同步更新 `docs/TEST_GUIDE.md`、`docs/REPO_MAP.md` 與 `DEV_LOG.md`。

## Stage 8.3.5：案頭速算單、馬丁獨立便條、切餅四軌實感與 Q1–Q2 文案清洗
- **晨報純淨化與馬丁獨立便條**：移除晨報內嵌 `MorningPaperPlainBriefPanel`，於 `DeskView` 右上角新增可互動實體物件 `DeskMartinBriefNote`（黃色便條、紅圖釘與摺角造型），收起晨報後自動彈出 `MartinBriefOverlay`（0 分鐘不耗工時），收妥後可隨時重開查看（Q3–Q6 自動隱藏且不彈出）。
- **撤除頂部 HUD 條改設可拖曳《國庫速算單》**：移除 `top_bar` 之 `DeskTreasuryStrip`，在案頭審閱右側新增可自由拖曳與收合之紙本 `DeskCalcSheet`；擴充 `GameSession.get_desk_treasury_snapshot` 拆分上季結轉盈餘、本季稅收與公債、儲備機動調撥、特別徵收、查封罰沒與遞延回沖，懸停印章時僅於 `CalcPreviewRow` 顯示單案加減（附鐵證移送顯示 `此案停撥，追繳 +1.5 億` 且預計結餘正確加回）不混淆總額。
- **公文靜態備註清洗**：清空 Q2 `RFM-1938-RAL-011` 與 `RFM-1938-WAR-007` 之 `plain_consequence`（`PaperCard` 自動隱藏無留白）；Q1 `RFM-1938-IND-004` 與 `RFM-1938-BER-002`（派工單誤植為 `BER-009`）改為純背景提醒，保留馬丁現場核查後的 `DeputyAuditStrip`。
- **切餅令方案 A 與四軌即時回饋**：新增 `SimConstants` 切餅常數、`GameState.quarter_reserve_cash_b`／`next_quarter_ind_tax_bonus_b`（完整序列化），`EconomyEngine.calc_cash_end_b` 尾端追加預設 `0.0` 之 `reserve_cash_b`；軍工低於三成記不滿並於通告欄釘上紅邊照會 `陸軍質詢`（達四成換庇護），重工低於兩成五記不滿並釘紅邊照會 `擴產抗議`（高於三成轉下季稅收增額），儲備高於一成立刻折算本季機動現金入庫並同步顯示於 `DeskCalcSheet` 與 `LedgerSettlementView` 左頁；四軌滑桿下方即時顯示白話後果文字。
- **定稿文案逐字套用**：更新 Q1 三分支與 Q2 相架背面克拉拉短箋，以及 Q1 貝克爾咖啡館 `TOAST_OLD_FRIEND` 埃里希首條回覆。
- **驗證與活文件**：更新受影響舊斷言並新增 3 組 Stage 8.3.5 專項測試（`78/78` 全綠、零腳本錯誤）；通過 `lint_redlines.py`（0 violations）與 `1920×1080`／`1280×720` 雙解析度截圖目視檢查（含 `02`、`03`、`07`、`09`、`29` 及新增 `62`、`63`、`64` 無重疊、無裁切），同步更新 `docs/TEST_GUIDE.md`、`docs/REPO_MAP.md` 與 `DEV_LOG.md`。

## Stage 8.4：Gate B 截圖毛邊清理、Q3–Q6 獨立馬丁便條與 Q1–Q6 鎖稿文案清洗
- **Gate B 介面與互動收尾**：切餅面板改名為「季度預算配置」與「簽發分配令」，合計 100% 時「補齊剩餘」呈灰階停用態，右欄文案去重複並補上季家計單位；速算單折疊鈕統一為「收合」；公文附鐵證或馬丁外勤結論後自動隱藏重複黃框舊註；印章與紅鉛筆新增黃銅高亮預覽外框；移送查辦浮動提示精簡去重；馬丁便條彈窗頂部升級為自繪立體圓形紅圖釘。
- **Q3–Q6 同步開啟獨立《馬丁便條》**：補齊 Q1–Q6 全部 6 季 `02_morning_paper.json` 定稿 `plain_brief`，Q3–Q6 關閉晨報後同樣 0 分鐘自動彈出《馬丁便條》且案頭右上角便條常駐可重開。
- **Q1–Q6 雙技能盲檢文案逐字修復**：依定稿清單逐字更新 Q1–Q6 交接便箋、預算標註（補齊逗號與季節一致性）、Q1 卷宗清除內部註記、Q2 `RAL-011` 補齊量級說明、各季電話與《柏林之夜》對話潤飾，並修正 Q5 哈爾滕斯坦公開長債尾盤 `35 億` 為 `3.5 億`。
- **驗證與活文件**：更新受影響斷言並新增 `stage8_4_copy_polish_and_ui_sweep` 專項測試（`79/79` 全綠、零腳本錯誤）；通過 `lint_redlines.py`（0 violations）與 `1920×1080`／`1280×720` 雙解析度自動截圖檢查（重點目視 `62`、`63`、`64`、`28`、`09`、`29` 無裁切、無重疊）；同步更新 `docs/TEST_GUIDE.md`、`docs/REPO_MAP.md` 與 `DEV_LOG.md`。

## Stage 9：Q7（1939 年第 3 季・第一幕終局）實作與 Stage 8.4 遺留收尾
- **Stage 8.4 遺留 4 項收尾**：預算面板右欄 `RAL`（幹線運力與基建）與 `BER`（市政日常與防空）改為獨立判定超額併入機動儲備；`CIV` 右欄改稱「自家開銷」；Q1／Q2 馬丁外勤結論砍除說明書式結尾；馬丁切餅簡報按鈕正名為「展開預算表」。
- **Q7 第一幕終局數值與 6 份逐字鎖稿文案**：註冊 `q7_data.json`（1939 年第 3 季、常規稅收 14 億、自願公債 1.5 億）與 `godot/data/narrative/q7/` 下 6 份定稿 JSON，並相容載入 Q7 純字串相框短箋與 `office_desk_items` 抽屜道具。
- **Q7 雙公文因果與夜間終局**：實作 `RFM-1939-WAR-029`（特別動員令 55 億，核減 45 億／灰筆在途暫付款／無證移送退件）與 `RFM-1939-IND-031`（全國五金廠強制整併 16 億，依 `FLAG_GEORG_SHOP_ALIVE_Q7` 動態切換 A／B 分流文案、核准吞併、核減／駁回保廠、灰筆改列與無證移送退件）；實作第一幕累計加班冷淡（`FLAG_ACT1_OVERTIME_COLD_KLARA` 與 `——K.` 相框短箋）及馬丁累計怨懟（`FLAG_KRAUSE_RESENTMENT_1`）；維持 Q7 加班跳過《柏林之夜》完全無事前預警，拜訪貝克爾咖啡館可取得 `ITEM_ERICH_LIGHTER_1930`，回家線第 2 輪同步使用 `replies_cold` 確保情緒一致。
- **夜間角色與回執年份修正**：補繪 `erich_uniform` 與 `hannah` 炭筆立繪、`ITEM_ERICH_LIGHTER_1930` 銀質打火機圖示與 `HOME_KLARA_PANTRY` 儲藏室夜景（層架避開桌面瓶身）；修復 `BerlinNightView` 切換 `BECKER_CAFE_ERICH_FAREWELL` 時未匹配 `default` 分支導致殘留前一場林德納台詞的缺陷；修正季末回執年份公式並在 Q7 結算後安全呈現「第一幕完結　檔案已封存」。
- **驗證與活文件**：更新受影響舊斷言並新增 `stage9_q7_act1_finale` 專項測試（`80/80` 全綠、零腳本錯誤）；通過 `lint_redlines.py`（0 violations）與 `1920×1080`／`1280×720` 雙解析度截圖檢查（目視確認 `28`、`63` 及新增 `65`～`68` 無裁切、無重疊、無殘留台詞）；同步更新 `docs/TEST_GUIDE.md`、`docs/REPO_MAP.md` 與 `DEV_LOG.md`。
