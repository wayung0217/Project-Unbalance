class_name SimConstants
extends RefCounted

# 來源對照：00 = 00_Project_UNBALANCED_v3.7_Master_Design.md；02 = 02_Act1_Narrative_and_Trigger_Matrix_Q1_Q7_v1.5.yaml
# 標註「待定」者為封版規格未寫死具體數字、先設之可調佔位預設值

# 核心財政常數
const QUARTERLY_SALARY_RM: float = 2500.0
const STARTING_OFF_BALANCE_DEBT_B: float = 120.0
const MIN_CASH_END_B: float = 0.0

# 掛鐘時間軸（自 09:00 起算之累計分鐘整數）
const DAY_START_HOUR: int = 9
const DAY_START_MINUTE: int = 0
const MINUTES_PER_HOUR: int = 60
const BUDGET_ALLOC_DURATION_MIN: int = 90
const MORNING_FILING_DURATION_MIN: int = 60
const DESK_WINDOW_START_MIN: int = 150
const DESK_WINDOW_DURATION_MIN: int = 390
const WORKDAY_END_MIN: int = 540
const DEPUTY_OVERTIME_THRESHOLD_MIN: int = 450
const BUDGET_SUM_TOLERANCE_RATIO: float = 0.0001
const BUDGET_SUM_TOLERANCE_PCT: float = 0.01
const BUDGET_WAR_REDLINE_RATIO: float = 0.30
const BUDGET_WAR_HIGH_RATIO: float = 0.40
const BUDGET_WAR_UNDER_W_DELTA: float = 0.25
const BUDGET_WAR_HIGH_S_DELTA: float = 0.15
const BUDGET_IND_REDLINE_RATIO: float = 0.25
const BUDGET_IND_UNDER_W_DELTA: float = 0.25
const BUDGET_IND_TAX_BONUS_PER_5PCT_B: float = 0.5
const BUDGET_IND_TAX_BONUS_CAP_B: float = 2.0
const BUDGET_RESERVE_BASELINE_RATIO: float = 0.20
const BUDGET_RESERVE_CASH_PER_5PCT_B: float = 1.0
const BUDGET_RESERVE_CASH_CAP_B: float = 6.0
const PHONE_101_TREASURY_BANK_S_DELTA: float = 0.15
const PHONE_101_PROGRESS_IND_S_DELTA: float = 0.10
const PHONE_101_PROGRESS_BANK_W_DELTA: float = 0.10
const PHONE_103_REPORT_AUDITOR_S_DELTA: float = 0.15
const TRUST_CHAR_BERG: String = "berg"
const TRUST_CHAR_MARTIN: String = "martin"
const TRUST_CHAR_DIETRICH: String = "dietrich"
const TRUST_CHAR_KLARA: String = "klara"
const TRUST_CHAR_GEORG: String = "georg"
const TRUST_CHAR_ERICH: String = "erich"
const TRUST_CHAR_SCHMIDT: String = "schmidt"
const TRUST_CHAR_LEHMANN: String = "lehmann"
const TRUST_CHAR_MEYER: String = "meyer"
const TRUST_CHAR_HARTENSTEIN: String = "hartenstein"
const TRUST_CHAR_LINDNER: String = "lindner"
const ALL_TRUST_CHARS: Array[String] = [
	TRUST_CHAR_BERG,
	TRUST_CHAR_MARTIN,
	TRUST_CHAR_DIETRICH,
	TRUST_CHAR_KLARA,
	TRUST_CHAR_GEORG,
	TRUST_CHAR_ERICH,
	TRUST_CHAR_SCHMIDT,
	TRUST_CHAR_LEHMANN,
	TRUST_CHAR_MEYER,
	TRUST_CHAR_HARTENSTEIN,
	TRUST_CHAR_LINDNER,
]
const TRUST_DELTA_PHONE: int = 1
const TRUST_DELTA_KICKBACK_EXPOSED: int = 2
const IND_DELAY_PUSH_W_DELTA: float = 0.25
const WAR_CLEAN_CUT_W_DELTA: float = 0.5
const Q4_WINKLER_APPROVE_AUDIT_PENALTY: float = 6.0
const Q4_WINKLER_APPROVE_BANK_W_DELTA: float = 0.2
const Q4_COAL_BLACK_MARKET_COST_RM: float = 320.0
const Q5_OFF_BALANCE_ENDORSEMENT_CAP_B: float = 200.0
const Q5_IND_RUBBER_PROSECUTE_AUDITOR_S_DELTA: float = 0.4
const Q5_IND_RUBBER_PROSECUTE_IND_W_DELTA: float = 0.6
const Q5_IND_RUBBER_CUT_IND_W_DELTA: float = 0.3
const Q5_IND_RUBBER_APPROVE_HEAVY_CAP_BONUS: float = 15.0
const Q5_RAL_EAST_CUT_WAR_W_DELTA: float = 0.3
const Q6_WOLF_DEST_APPROVE_SHELTER_DELTA: float = 0.3
const Q6_WOLF_DEST_REJECT_W_DELTA: float = 0.25
const Q6_WAR_RESERVE_CUT_W_DELTA: float = 0.4
const Q6_IND_SUBSIDY_PROSECUTE_AUDITOR_S_DELTA: float = 0.4
const Q6_IND_SUBSIDY_PROSECUTE_IND_W_DELTA: float = 0.5
const Q6_IND_SUBSIDY_CUT_IND_W_DELTA: float = 0.25
const Q6_DIETRICH_WALKTHROUGH_DESK_EXPOSURE_DELTA: float = 12.0
const Q6_LEHMANN_SILENT_AID_COST_RM: float = 80.0
const Q6_LINDNER_CLUB_TRUCE_W_REDUCTION: float = 0.2
const Q7_WAR_REDUCE_W_DELTA: float = 0.8
const Q7_WAR_REJECT_W_DELTA: float = 1.2
const Q7_IND_CUT_W_DELTA: float = 0.6
const Q7_AUDIT_CRACK_DELTA: float = 1.0
const Q7_WAR_GREY_PEN_ALLOC_B: float = 45.0
const Q7_IND_GREY_PEN_ALLOC_B: float = 13.5
const ACT1_OVERTIME_COLD_THRESHOLD: int = 3
const KRAUSE_RESENTMENT_LATE_THRESHOLD: int = 3
const KICKBACK_EXPOSED_AUDITOR_S_DELTA: float = 0.4
const KICKBACK_EXPOSED_IND_W_DELTA: float = 0.5
const PROSECUTE_FORFEITURE_BONUS_B: float = 1.5
const DEPUTY_AUDIT_COPY_DOC_ID: String = "RFM-1938-IND-004-A"
const Q1_BASELINE_ARCHIVE_DOC_ID: String = "RFM-1937-IND-001"
const PHONE_102_DISPATCH_CHOICE_ID: String = "DISPATCH_RUHR_AUDIT"

# 案頭動作耗時（分鐘整數）
const TIME_READ_DOCUMENT_MIN: int = 0
const TIME_BURN_DRAWER_NOTE_MIN: int = 0
const TIME_RED_PENCIL_MIN: int = 30
const TIME_PHONE_CALL_MIN: int = 30
const TIME_ARCHIVE_WITH_INDEX_MIN: int = 15
const TIME_ARCHIVE_NO_INDEX_MIN: int = 35
const TIME_DEPUTY_AUDIT_MIN: int = 40

# 4＋1 印章耗時（分鐘整數）
const STAMP_DURATION_BY_ACT_MIN: Dictionary = {
	1: 60,
	2: 75,
	3: 85,
	4: 95,
}
const GREY_PEN_DURATION_MIN: int = 115

# 白箱公式係數
const INFLATION_BASE: float = 1.0
const INFLATION_LINEAR_COEFF: float = 0.0008
const INFLATION_QUAD_COEFF: float = 0.0000012
const DEFERRED_AUDIT_COEFF: float = 0.15
const DEFERRED_REVERSAL_DELAY_QUARTERS: int = 2
const DEFERRED_REVERSAL_MULT: float = 1.2
const REQUISITION_CIVIL_TONS_PER_UNIT: float = 100.0
const REQUISITION_CASH_B_PER_UNIT: float = 10.0
const RATION_MIN: float = 0.15
const RATION_MAX: float = 1.0
const SEASON_COEFF_SPRING_SUMMER: float = 1.0
const SEASON_COEFF_EARLY_SPRING: float = 1.2
const SEASON_COEFF_AUTUMN: float = 1.0
const SEASON_COEFF_WINTER: float = 1.5
const FAM_BASE_BASKET_RM: float = 1400.0
const BLACK_MARKET_SCARCITY_COEFF: float = 0.8
const DEFAULT_FAMILY_SIZE_COEFF: float = 1.0
const RISK_BASE_MULT: float = 1.0
const MIN_RISK_SCORE: float = 0.0
const WAR_PRESSURE_ENDGAME_THRESHOLD: float = 1000.0
const WAR_PRESSURE_K_BY_ACT: Dictionary = {
	1: 1.0,
	2: 1.2,
	3: 1.5,
	4: 2.0,
}

# 幕次與季數邊界
const FIRST_QUARTER_INDEX: int = 1
const MIN_ACT_INDEX: int = 1
const MAX_ACT_INDEX: int = 4

# Q1 初始數值佔位（待定：對齊 00 v3.7 第一幕赤字封套 15–35 億 RM）
const Q1_START_CASH_B: float = 0.0
const Q1_BASE_TAX_B: float = 10.0
const Q1_BASE_VOLUNTARY_BOND_B: float = 6.0
const Q1_HEAVY_IND_CAP: float = 100.0
const Q1_CIVIL_GOODS_POOL: float = 1000.0
const Q1_CIVIL_NEED_BASE: float = 800.0
const Q1_FAMILY_CASH_START_RM: float = 2500.0

# 審計裂痕與疏離度增量佔位（待定）
const UNPROVEN_PROSECUTE_AUDIT_PENALTY: float = 8.0
const GREY_PEN_AUDIT_PENALTY: float = 10.0
const DEFAULT_DEPUTY_FAKE_AUDIT_PENALTY: float = 6.0
const OVERTIME_ESTRANGEMENT_DELTA: int = 1
const DEPUTY_STRAIN_DELTA: int = 1
const DEPUTY_LIABILITY_DELTA: int = 1
const UNPROVEN_FACTION_W_DELTA: float = 0.5
const PROVEN_PROSECUTE_FACTION_W_DELTA: float = 0.6
const PROVEN_PROSECUTE_AUDITOR_S_DELTA: float = 0.3
const APPROVE_FLAW_LINDNER_S_DELTA: float = 0.2
const APPROVE_FLAW_BANK_W_DELTA: float = 0.2
const REDUCE_FLAW_BANK_S_DELTA: float = 0.2
const SS_OVERDUE_REJECT_W_DELTA: float = 1.0
const DEFAULT_BUDGET_RATIO_MIN: float = 0.0
const DEFAULT_BUDGET_RATIO_MAX: float = 1.0
const DEFAULT_BUDGET_ALLOC_RATIOS: Dictionary = {
	"WAR": 0.35,
	"IND": 0.30,
	"CIVIL": 0.25,
	"RESERVE": 0.10,
}

# 狀態機階段與印章鍵值
const PHASE_MORNING_PAPER: String = "MORNING_PAPER"
const PHASE_BUDGET_ALLOC: String = "BUDGET_ALLOC"
const PHASE_MORNING_FILING: String = "MORNING_FILING"
const PHASE_DESK_REVIEW: String = "DESK_REVIEW"
const PHASE_LEDGER_SETTLEMENT: String = "LEDGER_SETTLEMENT"
const PHASE_BERLIN_NIGHT: String = "BERLIN_NIGHT"
const PHASE_QUARTER_COMPLETE: String = "QUARTER_COMPLETE"

const STAMP_APPROVE: String = "GENEHMIGT"
const STAMP_REDUCE: String = "GEKUERZT"
const STAMP_REJECT: String = "ABGELEHNT"
const STAMP_PROSECUTE: String = "PRUEFUNG"
const STAMP_GREY_PEN: String = "GREY_PEN"

const ALL_STAMPS: Array[String] = [
	STAMP_APPROVE,
	STAMP_REDUCE,
	STAMP_REJECT,
	STAMP_PROSECUTE,
	STAMP_GREY_PEN,
]

const REGULAR_STAMPS: Array[String] = [
	STAMP_APPROVE,
	STAMP_REDUCE,
	STAMP_REJECT,
	STAMP_PROSECUTE,
]

const SEASON_EARLY_SPRING: String = "EARLY_SPRING"
const SEASON_SPRING: String = "SPRING"
const SEASON_SUMMER: String = "SUMMER"
const SEASON_AUTUMN: String = "AUTUMN"
const SEASON_WINTER: String = "WINTER"

const FACTION_BANK: String = "HARTENSTEIN"
const FACTION_INDUSTRY: String = "LINDNER"
const FACTION_MILITARY: String = "WALTER"
const FACTION_SECURITY: String = "WOLF"

const ALL_FACTIONS: Array[String] = [
	FACTION_BANK,
	FACTION_INDUSTRY,
	FACTION_MILITARY,
	FACTION_SECURITY,
]

const DEFAULT_ON_1800_DEPUTY_FAKE: String = "DEPUTY_APPROVE_WITH_FAKE"
const DEFAULT_ON_1800_DEPUTY_CLEAN: String = "DEPUTY_APPROVE_CLEAN"
const DEFAULT_ON_1800_RETURN_DEFERRED: String = "RETURN_DEFERRED"
const DEFAULT_ON_1800_SS_OVERDUE_REJECT: String = "SS_OVERDUE_REJECT"

const Q1_DATA_PATH: String = "res://data/q1_data.json"
const Q2_DATA_PATH: String = "res://data/q2_data.json"
const Q3_DATA_PATH: String = "res://data/q3_data.json"
const Q4_DATA_PATH: String = "res://data/q4_data.json"
const Q5_DATA_PATH: String = "res://data/q5_data.json"
const Q6_DATA_PATH: String = "res://data/q6_data.json"
const Q7_DATA_PATH: String = "res://data/q7_data.json"
const QUARTER_DATA_PATHS: Dictionary = {
	1: Q1_DATA_PATH,
	2: Q2_DATA_PATH,
	3: Q3_DATA_PATH,
	4: Q4_DATA_PATH,
	5: Q5_DATA_PATH,
	6: Q6_DATA_PATH,
	7: Q7_DATA_PATH,
}


static func get_quarter_data_path(quarter_index: int) -> String:
	return str(QUARTER_DATA_PATHS.get(quarter_index, ""))


static func has_next_quarter(quarter_index: int) -> bool:
	return QUARTER_DATA_PATHS.has(quarter_index + 1)

const METADATA: Dictionary = {
	"QUARTERLY_SALARY_RM": {"purpose": "主角凍漲文官死薪水", "unit": "RM", "source": "已定（00 v3.7 §1）"},
	"STARTING_OFF_BALANCE_DEBT_B": {"purpose": "1938 Q1 梅福券封頂展期底倉", "unit": "億 RM", "source": "已定（00 v3.7 §2.1）"},
	"BUDGET_ALLOC_DURATION_MIN": {"purpose": "09:00 至 10:30 季初切餅耗時", "unit": "分鐘", "source": "已定（00 v3.7 §3）"},
	"MORNING_FILING_DURATION_MIN": {"purpose": "10:30 至 11:30 晨間收發核對耗時", "unit": "分鐘", "source": "已定（00 v3.7 §3）"},
	"DESK_WINDOW_DURATION_MIN": {"purpose": "11:30 至 18:00 案頭審批窗口", "unit": "分鐘", "source": "已定（00 v3.7 §3）"},
	"TIME_READ_DOCUMENT_MIN": {"purpose": "閱讀報紙公文與帳簿耗時", "unit": "分鐘", "source": "已定（00 v3.7 §3）"},
	"TIME_RED_PENCIL_MIN": {"purpose": "紅筆比對耗時（成敗皆扣）", "unit": "分鐘", "source": "已定（00 v3.7 §3）"},
	"TIME_PHONE_CALL_MIN": {"purpose": "不可逆轉盤電話耗時", "unit": "分鐘", "source": "已定（00 v3.7 §3）"},
	"TIME_ARCHIVE_WITH_INDEX_MIN": {"purpose": "有索引籤翻卷宗櫃耗時", "unit": "分鐘", "source": "已定（00 v3.7 §3）"},
	"TIME_ARCHIVE_NO_INDEX_MIN": {"purpose": "無索引籤翻卷宗櫃耗時", "unit": "分鐘", "source": "已定（00 v3.7 §3）"},
	"TIME_DEPUTY_AUDIT_MIN": {"purpose": "副手跨部會協查耗時", "unit": "分鐘", "source": "已定（00 v3.7 §3）"},
	"STAMP_DURATION_BY_ACT_MIN": {"purpose": "四枚常規印章按幕次耗時", "unit": "分鐘", "source": "已定（00 v3.7 §4）"},
	"GREY_PEN_DURATION_MIN": {"purpose": "灰色鋼筆全劇固定耗時", "unit": "分鐘", "source": "已定（00 v3.7 §4）"},
	"INFLATION_LINEAR_COEFF": {"purpose": "通膨曲線一次項係數", "unit": "1/億 RM", "source": "已定（00 v3.7 §2.1）"},
	"INFLATION_QUAD_COEFF": {"purpose": "通膨曲線二次項係數", "unit": "1/(億 RM)^2", "source": "已定（00 v3.7 §2.1）"},
	"DEFERRED_AUDIT_COEFF": {"purpose": "跨期遞延審計裂痕係數", "unit": "裂痕/億 RM", "source": "已定（00 v3.7 §2.1）"},
	"DEFERRED_REVERSAL_DELAY_QUARTERS": {"purpose": "跨期遞延回沖延遲", "unit": "季", "source": "已定（00 v3.7 §2.1）"},
	"DEFERRED_REVERSAL_MULT": {"purpose": "跨期遞延回沖倍率", "unit": "倍率", "source": "已定（00 v3.7 §2.1）"},
	"REQUISITION_CIVIL_TONS_PER_UNIT": {"purpose": "強徵變現民生單位", "unit": "萬噸", "source": "已定（00 v3.7 §2.1）"},
	"REQUISITION_CASH_B_PER_UNIT": {"purpose": "強徵變現現金", "unit": "億 RM", "source": "已定（00 v3.7 §2.1）"},
	"RATION_MIN": {"purpose": "官方配給率下限", "unit": "比率", "source": "已定（00 v3.7 §2.1）"},
	"RATION_MAX": {"purpose": "官方配給率上限", "unit": "比率", "source": "已定（00 v3.7 §2.1）"},
	"SEASON_COEFF_EARLY_SPRING": {"purpose": "早春季節需求係數", "unit": "倍率", "source": "已定（00 v3.7 §2.1）"},
	"SEASON_COEFF_SPRING_SUMMER": {"purpose": "春夏季節需求係數", "unit": "倍率", "source": "已定（00 v3.7 §2.1）"},
	"SEASON_COEFF_AUTUMN": {"purpose": "秋季需求係數", "unit": "倍率", "source": "待定（暫取 1.0）"},
	"SEASON_COEFF_WINTER": {"purpose": "嚴冬季節需求係數", "unit": "倍率", "source": "已定（00 v3.7 §2.1）"},
	"FAM_BASE_BASKET_RM": {"purpose": "家庭季度基準消費籃", "unit": "RM", "source": "已定（00 v3.7 §2.1）"},
	"BLACK_MARKET_SCARCITY_COEFF": {"purpose": "黑市稀缺溢價係數", "unit": "倍率", "source": "已定（00 v3.7 §2.1）"},
	"WAR_PRESSURE_K_BY_ACT": {"purpose": "各幕戰局壓力換算係數", "unit": "倍率", "source": "待定（00 v3.7 僅列符號）"},
	"Q1_START_CASH_B": {"purpose": "Q1 季初國庫結餘", "unit": "億 RM", "source": "待定"},
	"Q1_BASE_TAX_B": {"purpose": "Q1 常規稅收", "unit": "億 RM", "source": "待定"},
	"Q1_BASE_VOLUNTARY_BOND_B": {"purpose": "Q1 自願長債額度", "unit": "億 RM", "source": "待定"},
	"Q1_HEAVY_IND_CAP": {"purpose": "Q1 重工產能上限", "unit": "萬噸", "source": "待定"},
	"Q1_CIVIL_GOODS_POOL": {"purpose": "Q1 民生物資池", "unit": "萬噸", "source": "待定"},
	"Q1_CIVIL_NEED_BASE": {"purpose": "Q1 民生基準需求", "unit": "萬噸", "source": "待定"},
	"Q1_FAMILY_CASH_START_RM": {"purpose": "Q1 家庭初始現金", "unit": "RM", "source": "待定"},
	"UNPROVEN_PROSECUTE_AUDIT_PENALTY": {"purpose": "無證誤蓋移送審計裂痕增量", "unit": "裂痕點", "source": "待定"},
	"GREY_PEN_AUDIT_PENALTY": {"purpose": "灰色鋼筆審計裂痕增量", "unit": "裂痕點", "source": "待定"},
	"DEFAULT_DEPUTY_FAKE_AUDIT_PENALTY": {"purpose": "18:00 代簽浮報審計裂痕增量", "unit": "裂痕點", "source": "待定"},
	"OVERTIME_ESTRANGEMENT_DELTA": {"purpose": "單次加班家庭疏離增量", "unit": "點", "source": "待定"},
	"DEPUTY_STRAIN_DELTA": {"purpose": "16:30 後派協查怨懟增量", "unit": "點", "source": "待定"},
	"DEPUTY_LIABILITY_DELTA": {"purpose": "18:00 代簽浮報把柄增量", "unit": "點", "source": "待定"},
	"BUDGET_SUM_TOLERANCE_RATIO": {"purpose": "切餅令比例合計誤差容忍上限", "unit": "比率", "source": "已定（Stage 3.6）"},
	"BUDGET_SUM_TOLERANCE_PCT": {"purpose": "切餅令百分比合計誤差容忍上限", "unit": "百分點", "source": "已定（Stage 3.6）"},
	"BUDGET_WAR_REDLINE_RATIO": {"purpose": "軍工切餅紅線門檻", "unit": "比率", "source": "已定（Stage 8.3.5 方案 A）"},
	"BUDGET_WAR_HIGH_RATIO": {"purpose": "軍工切餅超標換庇護門檻", "unit": "比率", "source": "已定（Stage 8.3.5 方案 A）"},
	"BUDGET_WAR_UNDER_W_DELTA": {"purpose": "軍工切餅低於紅線戒心增量", "unit": "戒心點", "source": "已定（Stage 8.3.5 方案 A）"},
	"BUDGET_WAR_HIGH_S_DELTA": {"purpose": "軍工切餅達四成庇護增量", "unit": "庇護點", "source": "已定（Stage 8.3.5 方案 A）"},
	"BUDGET_IND_REDLINE_RATIO": {"purpose": "重工切餅紅線門檻", "unit": "比率", "source": "已定（Stage 8.3.5 方案 A）"},
	"BUDGET_IND_UNDER_W_DELTA": {"purpose": "重工切餅低於紅線戒心增量", "unit": "戒心點", "source": "已定（Stage 8.3.5 方案 A）"},
	"BUDGET_IND_TAX_BONUS_PER_5PCT_B": {"purpose": "重工高於三成每五百分點下季稅收增額", "unit": "億 RM", "source": "已定（Stage 8.3.5 方案 A）"},
	"BUDGET_IND_TAX_BONUS_CAP_B": {"purpose": "重工擴產下季稅收增額上限", "unit": "億 RM", "source": "已定（Stage 8.3.5 方案 A）"},
	"BUDGET_RESERVE_BASELINE_RATIO": {"purpose": "鐵路與內政合計之機動儲備基準線比例", "unit": "比率", "source": "已定（Stage 8.3.5b）"},
	"BUDGET_RESERVE_CASH_PER_5PCT_B": {"purpose": "儲備高於兩成每五百分點本季機動預備金", "unit": "億 RM", "source": "已定（Stage 8.3.5 方案 A）"},
	"BUDGET_RESERVE_CASH_CAP_B": {"purpose": "本季儲備機動預備金上限", "unit": "億 RM", "source": "已定（Stage 8.3.5 方案 A）"},
	"PHONE_101_TREASURY_BANK_S_DELTA": {"purpose": "分機 101 確認歸零紅線增補銀行庇護", "unit": "庇護點", "source": "待定"},
	"PHONE_101_PROGRESS_IND_S_DELTA": {"purpose": "分機 101 順應擴產回報增補實業庇護", "unit": "庇護點", "source": "待定"},
	"PHONE_101_PROGRESS_BANK_W_DELTA": {"purpose": "分機 101 順應擴產回報增補銀行戒心", "unit": "戒心點", "source": "待定"},
	"PHONE_103_REPORT_AUDITOR_S_DELTA": {"purpose": "分機 103 主動報備抽樣增補審計庇護", "unit": "庇護點", "source": "待定"},
	"TRUST_DELTA_PHONE": {"purpose": "電話選項提升個人信任增量", "unit": "信任點", "source": "已定（Stage 3.8）"},
	"TRUST_DELTA_KICKBACK_EXPOSED": {"purpose": "憑密查揭發抽成並移送查辦提升審計院信任增量", "unit": "信任點", "source": "待定（Stage 3.8）"},
	"IND_DELAY_PUSH_W_DELTA": {"purpose": "壓下四年計畫署急件造成工業部戒心增量", "unit": "戒心點", "source": "待定（Stage 3.8）"},
	"KICKBACK_EXPOSED_AUDITOR_S_DELTA": {"purpose": "揭發空殼代理行後增補審計庇護", "unit": "庇護點", "source": "待定（Stage 3.8）"},
	"KICKBACK_EXPOSED_IND_W_DELTA": {"purpose": "揭發空殼代理行後額外推升工業部敵意", "unit": "戒心點", "source": "待定（Stage 4.5）"},
	"PROSECUTE_FORFEITURE_BONUS_B": {"purpose": "附鐵證移送正式立案之審計院查封罰沒入庫金額", "unit": "億 RM", "source": "已定（Stage 8.3 方案 B）"},
	"WAR_CLEAN_CUT_W_DELTA": {"purpose": "核減或駁回合規軍方撥款造成陸軍戒心增量", "unit": "戒心點", "source": "已定（Stage 6）"},
	"Q4_WINKLER_APPROVE_AUDIT_PENALTY": {"purpose": "Q4 直接核准溫克勒違規流用案之審計裂痕增量", "unit": "裂痕點", "source": "已定（Stage 6）"},
	"Q4_WINKLER_APPROVE_BANK_W_DELTA": {"purpose": "Q4 直接核准溫克勒違規流用案造成銀行派戒心增量", "unit": "戒心點", "source": "已定（Stage 6）"},
	"Q4_COAL_BLACK_MARKET_COST_RM": {"purpose": "Q4 回家冬煤抉擇購買黑市好煤支出", "unit": "RM", "source": "已定（Stage 6）"},
	"Q5_OFF_BALANCE_ENDORSEMENT_CAP_B": {"purpose": "Q5 哈爾滕斯坦簽發貼現合規背書函之表外暗帳門檻（120 億底倉＋80 億上限）", "unit": "億 RM", "source": "已定（Stage 7）"},
	"Q5_IND_RUBBER_PROSECUTE_AUDITOR_S_DELTA": {"purpose": "Q5 憑抄件移送合成橡膠虛列案之審計庇護增量", "unit": "庇護點", "source": "已定（Stage 7）"},
	"Q5_IND_RUBBER_PROSECUTE_IND_W_DELTA": {"purpose": "Q5 憑抄件移送合成橡膠虛列案之重工戒心增量", "unit": "戒心點", "source": "已定（Stage 7）"},
	"Q5_IND_RUBBER_CUT_IND_W_DELTA": {"purpose": "Q5 核減或駁回合成橡膠擔保案之重工戒心增量", "unit": "戒心點", "source": "已定（Stage 7）"},
	"Q5_IND_RUBBER_APPROVE_HEAVY_CAP_BONUS": {"purpose": "Q5 全額核准合成橡膠案後於 Q7 兌現之重工產能上限提升", "unit": "萬噸", "source": "已定（Stage 7）"},
	"Q5_RAL_EAST_CUT_WAR_W_DELTA": {"purpose": "Q5 核減或駁回東部鐵路案之陸軍戒心增量", "unit": "戒心點", "source": "已定（Stage 7）"},
	"Q6_WOLF_DEST_APPROVE_SHELTER_DELTA": {"purpose": "Q6 核准沃爾夫特別營區磚廠擔保案之黨衛軍庇護增量", "unit": "庇護點", "source": "已定（Stage 8）"},
	"Q6_WOLF_DEST_REJECT_W_DELTA": {"purpose": "Q6 駁回或核減沃爾夫特別營區磚廠擔保案之黨衛軍戒心增量", "unit": "戒心點", "source": "已定（Stage 8）"},
	"Q6_WAR_RESERVE_CUT_W_DELTA": {"purpose": "Q6 核減或駁回第三軍區戰備儲備案之陸軍戒心增量", "unit": "戒心點", "source": "已定（Stage 8）"},
	"Q6_IND_SUBSIDY_PROSECUTE_AUDITOR_S_DELTA": {"purpose": "Q6 憑抄件移送外匯補貼虛列案之審計庇護增量", "unit": "庇護點", "source": "已定（Stage 8）"},
	"Q6_IND_SUBSIDY_PROSECUTE_IND_W_DELTA": {"purpose": "Q6 憑抄件移送外匯補貼虛列案之重工戒心增量", "unit": "戒心點", "source": "已定（Stage 8）"},
	"Q6_IND_SUBSIDY_CUT_IND_W_DELTA": {"purpose": "Q6 核減或駁回外匯補貼總表之重工戒心增量", "unit": "戒心點", "source": "已定（Stage 8）"},
	"Q6_DIETRICH_WALKTHROUGH_DESK_EXPOSURE_DELTA": {"purpose": "Q6 迪特里希巡桌查見案頭未收之雪茄木盒曝險增量", "unit": "曝險點", "source": "已定（Stage 8）"},
	"Q6_LEHMANN_SILENT_AID_COST_RM": {"purpose": "Q6 市立醫院夜訪處方箋下匿名捐助現金", "unit": "RM", "source": "已定（Stage 8）"},
	"Q6_LINDNER_CLUB_TRUCE_W_REDUCTION": {"purpose": "Q6 普魯士俱樂部緩和重工配額之林德納戒心減量", "unit": "戒心點", "source": "已定（Stage 8）"},
	"Q7_WAR_REDUCE_W_DELTA": {"purpose": "Q7 核減特別動員令二線後備建制之陸軍敵對增量", "unit": "戒心點", "source": "已定（Stage 9）"},
	"Q7_WAR_REJECT_W_DELTA": {"purpose": "Q7 駁回特別動員令之陸軍敵對增量", "unit": "戒心點", "source": "已定（Stage 9）"},
	"Q7_IND_CUT_W_DELTA": {"purpose": "Q7 分流 B 核減或駁回五金廠整併之林德納敵對增量", "unit": "戒心點", "source": "已定（Stage 9）"},
	"Q7_AUDIT_CRACK_DELTA": {"purpose": "Q7 特別動員令與五金廠整併灰筆或無證移送審計裂痕增量", "unit": "裂痕點", "source": "已定（Stage 9）"},
	"Q7_WAR_GREY_PEN_ALLOC_B": {"purpose": "Q7 特別動員令灰筆轉列在途暫付款後當季實撥額", "unit": "億 RM", "source": "已定（Stage 9）"},
	"Q7_IND_GREY_PEN_ALLOC_B": {"purpose": "Q7 五金廠整併灰筆改列防空保留廠後當季實撥額", "unit": "億 RM", "source": "已定（Stage 9）"},
	"ACT1_OVERTIME_COLD_THRESHOLD": {"purpose": "第一幕累計加班觸發克拉拉冷淡分流門檻", "unit": "次", "source": "已定（Stage 9）"},
	"KRAUSE_RESENTMENT_LATE_THRESHOLD": {"purpose": "累計超時外勤觸發馬丁怨懟旗標門檻", "unit": "次", "source": "已定（Stage 9）"},
}
