extends Node

# 游戏全局常量

# ===== 稀有度 =====
enum Rarity { N, R, SR, SSR, UR }

const RARITY_NAMES: Dictionary = {
	Rarity.N: "N",
	Rarity.R: "R",
	Rarity.SR: "SR",
	Rarity.SSR: "SSR",
	Rarity.UR: "UR"
}

const RARITY_COLORS: Dictionary = {
	Rarity.N: "#C0C0C0",
	Rarity.R: "#4488FF",
	Rarity.SR: "#CC44FF",
	Rarity.SSR: "#FF8800",
	Rarity.UR: "#FF4488"
}

# ===== 卡牌类型 =====
enum CardType { BUFF, DEBUFF, RULE, SKILL }

# ===== 货币类型 =====
enum CurrencyType { COINS, DIAMONDS, SCORE, STARDUST }

# ===== 关卡类型 =====
enum StageType { NORMAL, BOSS, COLLECT, TIMED, HIDDEN }

# ===== 效果类型 =====
enum EffectType {
	MODIFY_GRAVITY,
	MODIFY_SPEED,
	MODIFY_ATTACK,
	MODIFY_HP,
	MODIFY_JUMP,
	UNLOCK_DOUBLE_JUMP,
	UNLOCK_DASH_ATTACK,
	UNLOCK_WALL_JUMP,
	RULE_NO_ATTACK,
	RULE_NO_JUMP,
	RULE_NO_TOUCH_GROUND,
	RULE_REVERSE_CONTROL,
	RULE_VISION_LIMIT,
	SPAWN_EXTRA_ENEMIES,
	SPAWN_OBSTACLES,
	SPAWN_PLATFORMS,
	BONUS_SCORE,
	BONUS_COINS,
	EXTRA_LIFE
}

# ===== 关卡结算条件倍率 =====
const SCORE_MULTIPLIERS: Dictionary = {
	"hit_10": 1.1,
	"hit_30": 1.2,
	"hit_50": 1.5,
	"no_damage": 1.5,
	"speedrun": 1.3,
	"full_collect": 1.2,
	"debuff_card": 1.5,
	"no_card": 2.0
}

# ===== 输入动作 =====
const ACTION_MOVE_LEFT: String = "ui_left"
const ACTION_MOVE_RIGHT: String = "ui_right"
const ACTION_JUMP: String = "jump"
const ACTION_ATTACK: String = "attack"
const ACTION_SKILL: String = "skill"
const ACTION_DASH: String = "dash"
const ACTION_INTERACT: String = "interact"

# ===== 场景路径 =====
const SCENE_TITLE: String = "res://scenes/TitleScene.tscn"
const SCENE_DRAW_CARD: String = "res://scenes/DrawCardScene.tscn"
const SCENE_BATTLE: String = "res://scenes/BattleScene.tscn"
const SCENE_RESULT: String = "res://scenes/ResultScene.tscn"
const SCENE_SHOP: String = "res://scenes/ShopScene.tscn"
const SCENE_GACHA: String = "res://scenes/GachaScene.tscn"
const SCENE_COLLECTION: String = "res://scenes/CollectionScene.tscn"
const SCENE_WORLD_MAP: String = "res://scenes/WorldMapScene.tscn"

# ===== 物理常量 =====
const GRAVITY: float = 1200.0
const PLAYER_SPEED: float = 200.0
const PLAYER_JUMP_VELOCITY: float = -400.0
const DASH_DISTANCE: float = 80.0
const DASH_DURATION: float = 0.13

# ===== 存档 =====
const SAVE_PATH: String = "user://save.dat"
const SAVE_VERSION: int = 1
