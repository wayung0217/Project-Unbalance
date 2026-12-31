# UI_SPEC.md — 《Project: UNBALANCED（無法平帳）》視覺 Token、字體與雙解析度規格契約

本文件為 `docs/design/01_Project_UNBALANCED_v3.7_Office_UI_and_Diegetic_Interactions.md` 之工程落地補充契約，專責鎖定 **色票 Hex、開源字體與字級階梯、元件四態、雙解析度版面安全值，以及 Q1 美術缺圖清單**。不重複抄寫 `01` 已定義之空間架構與道具玩法。

## 一、核心色票（1938 柏林帝國財政部實體參照）

> **紅線**：全專案嚴禁純黑 `#000000` 與純白 `#FFFFFF`；所有文字與底色對比度須達 WCAG ≥ 4.5:1。

| Token 名稱 | Hex 色碼 | 實體用途 |
| :--- | :--- | :--- |
| `BG_WALNUT_DARK` | `#2B1F19` | 胡桃木辦公桌深陰影、場景底襯 |
| `BG_WALNUT_MID` | `#3D2C22` | 胡桃木桌面主色、木框邊緣 |
| `BG_DESK_BLOTTER` | `#24332C` | 案頭中央墨綠皮革寫字墊 |
| `BG_WALL_PANEL` | `#332B24` | 抬頭視角辦公室護牆板底色 |
| `PAPER_DOC` | `#EFE6D5` | 待審中央統籌公文紙（米白陳年紙） |
| `PAPER_NEWSPAPER` | `#E5DEC9` | 《柏林晨報》粗紋新聞紙 |
| `PAPER_LEDGER` | `#EAE0C8` | 精裝雙頁《帝國總務帳簿》內頁 |
| `PAPER_NOTE_YELLOW` | `#EFE0A8` | 案頭真實單位手算便條紙 |
| `CARBON_LIGHT` | `#D8DEE3` | 卷宗櫃抽出之藍灰複寫舊檔 |
| `PAPER_BORDER` | `#B8AA92` | 紙張細邊線、表格格線與折痕 |
| `INK_PRIMARY` | `#231F1D` | 暖炭黑主墨色（公文、報紙、帳簿正文） |
| `INK_SECONDARY` | `#524B45` | 次要印刷墨色（附註、頁碼、日期） |
| `INK_MUTED` | `#787067` | 淡印表頭、底紋格線、浮水印 |
| `INK_ON_DARK` | `#EAE2D3` | 深色木面、皮革墊或黃銅標籤上之淺米字 |
| `BRASS_PRIMARY` | `#A88B53` | 低飽和黃銅（視線引導條、掛鐘外框、拉環） |
| `BRASS_HOVER` | `#C4A76B` | 黃銅懸停微亮狀態 |
| `BRASS_SHADOW` | `#6E5A35` | 黃銅陰影與內凹框線 |
| `STAMP_APPROVE` | `#26533D` | 核准 `GENEHMIGT` 墨綠印泥 |
| `STAMP_REDUCE` | `#35516B` | 核減 `GEKÜRZT` 藍灰印泥 |
| `STAMP_REJECT` | `#8C2D28` | 駁回 `ABGELEHNT` 深紅印泥 |
| `STAMP_PROSECUTE` | `#4A2B4F` | 移送查辦 `PRÜFUNG` 紫黑印泥 |
| `PEN_GREY_INK` | `#4D555B` | ＋1 灰色鋼筆手寫批註墨水 |
| `RED_PENCIL_LINE` | `#B2322A` | 紅鉛筆 90 度正交比對框與連線 |

## 二、字體與雙解析度字級階梯（`1920×1080` 基準與 `1280×720` 閘門）

Godot 4.8 採 `1920×1080` 基準視口＋`canvas_items` 等比縮放（`aspect = keep`），在 `1280×720` 下縮放比為 `0.667×`。為確保 720p 不糊字、不截字，所有基準字級必須守住下表底線：

| 層級用途 | 指定開源字體 | `1920×1080` 基準字級 | `1280×720` 實效字高 | 排版規則 |
| :--- | :--- | :--- | :--- | :--- |
| 報紙頭條與章節標題 | `Noto Serif TC` Bold | `34px`（副標 `24px`） | `≥ 22px` | 嚴禁斜線與直線分隔符 |
| 公文抬頭與部門主標 | `Noto Serif TC` SemiBold | `24px` | `≥ 16px` | 雙細線框內置中或左對齊 |
| 公文正文、電話與短箋 | `Noto Serif TC` Regular | `18px`（下限 `17px`） | `≥ 12px` | 行距 `1.45×`，禁單字孤兒換行 |
| 帳簿數字、文號與手算便條 | `JetBrains Mono` Regular／Bold | `18px–22px` | `≥ 12px` | 等寬對齊小數點與千分位 |
| 4＋1 印章德文主字 | `Noto Serif` Bold | `22px`（字距 `+2px`） | `≥ 14px` | 全大寫＋雙層正交外框 |
| 最小輔助標註（頁碼、日期） | `Noto Serif TC` Regular | `15px`（全專案絕對下限） | `≥ 10px` | 嚴禁低於 `15px` 基準值 |

## 三、實體元件四態、轉場與正交紀律

1. **轉場曲線**：垂直 `200%` 抬頭／低頭切換與報紙折放僅限 `Tween.TRANS_CUBIC` 或 `Tween.TRANS_QUART`（`0.28s–0.42s` 沉穩減速），**嚴禁 `TRANS_BOUNCE` 與 `TRANS_ELASTIC`**。
2. **元件四態（嚴禁霓虹發光、圓角卡片與現代陰影）**：
   * **Normal**：`1px–2px` 實線正交外框（`PAPER_BORDER` 或 `BRASS_SHADOW`），零圓角（`corner_radius = 0`）。
   * **Hover**：黃銅元件切換 `BRASS_HOVER`；紙張可查核欄位僅顯示極淡紅鉛筆角標或 `1px` 虛線框，**絕不預先高亮答案欄位**。
   * **Pressed**：實體下沉位移 `+2px`（印章落章瞬壓＋半透明印泥疊加）。
   * **Disabled**：僅限不可操作系統空態（如未進入審閱模式），降低不透明度至 `0.45`；**`4＋1` 印章托盤永不依公文真假隱藏或鎖灰**。
3. **版面安全邊界**：
   * 四邊安全內距（Safe Margin）：`1920×1080` 基準固定 `32px`。
   * 多紙張自由拖曳：紙張外框四邊夾緊於案頭可視區內，至少保留 `120px` 可抓握邊緣，點擊即 `move_to_front()`。
   * 紅鉛筆對帳連線：嚴格由最多 3 段 100% 水平與垂直線段構成（折角 90 度），線寬 `3px`（`RED_PENCIL_LINE`）。

## 四、Q1 垂直切片美術缺圖清單（Art Gap List）與原型佔位原則

在製作人提供最終外部美術資產前，Q1 切片禁止使用亮色純色方塊或 Emoji 湊合；工程端一律以**上表專屬色票 ＋ `1px–2px` 雙細線正交框 ＋ 繁體中文印刷體標牌**作為合規原型佔位，並對接下方固定資產路徑以便後續無縫替換：

| 編號 | 資產用途 | 固定路徑（`godot/assets/`） | 建議基準尺寸 | 原型期佔位規範 |
| :--- | :--- | :--- | :--- | :--- |
| `ART-01` | 低頭胡桃木桌面與墨綠皮革墊底圖 | `desk/desk_surface.png` | `1920×1080` | `BG_WALNUT_MID` 桌板＋中央 `BG_DESK_BLOTTER` 雙線框 |
| `ART-02` | 抬頭辦公室護牆板與窗框背景 | `office/head_up_wall.png` | `1920×1080` | `BG_WALL_PANEL` 分區配置 5 大物件正交框 |
| `ART-03` | Q1《柏林晨報》炭筆水洗紀實插畫 | `paper/q1_morning_illus.png` | `640×360` | `PAPER_NEWSPAPER` 雙細線圖框＋靜態印刷圖說 |
| `ART-04` | 1938 歐洲戰略與鐵路地圖底圖 | `office/europe_map_1938.png` | `960×640` | `PAPER_LEDGER` 底色＋正交鐵路折線框 |
| `ART-05` | 黑膠木轉盤電話與聯絡卡夾圖示 | `props/phone_and_cards.png` | `320×260` | `BG_WALNUT_DARK`＋`BRASS_PRIMARY` 撥盤幾何線稿 |
| `ART-06` | 4＋1 木柄印章與灰色鋼筆圖示組 | `props/stamps_tray_set.png` | 各 `128×128` | 對應印泥色 `2px` 雙線框＋德文大寫章面 |
