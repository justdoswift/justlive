extends RefCounted

## 熟练度面板的核心：技能数据、每秒结算、存档。
## 只做逻辑，不碰界面，方便 headless 跑测试。

const SAVE_PATH := "user://save.json"
const STARVE_SPEED := 0.1
const DAY_SECONDS := 180.0
const LOG_LIMIT := 30

var save_path := SAVE_PATH
var skills: Array[Dictionary] = []
var food := 0.0
var silver := 0.0
var wood := 0.0
var ore := 0.0
var produce := 0.0
var base_produce := 0.12
var focus := ""
var starved := false
var boost := 2.5
var penalty := 0.5
var drain_coeff := 0.04
var offline_hours := 8.0
var offline_efficiency := 0.7
var saved_at := 0.0
var offline_report := {}
var day := 1
var day_time := 0.0
var log_entries: Array[Dictionary] = []
var expedition_data := {}
var expedition_active := false
var expedition_node := 0
var expedition_resolved := false
var expedition_result := ""
var expedition_last_result := ""
var story_flags := {}
var rng := RandomNumberGenerator.new()
var buildings := {
	"training": 1,
	"hunt": 1,
	"workshop": 1,
	"altar": 1,
	"barracks": 1,
	"gate": 1,
}

func load_balance(path := "res://balance.json") -> void:
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty():
		push_error("读不到 balance.json")
		return
	var data: Dictionary = JSON.parse_string(text)
	food = float(data.get("food_start", 120.0))
	silver = float(data.get("silver_start", 0.0))
	wood = float(data.get("wood_start", 0.0))
	ore = float(data.get("ore_start", 0.0))
	base_produce = float(data.get("food_per_sec", 0.35))
	produce = base_produce * float(buildings.get("hunt", 1))
	boost = float(data.get("focus_boost", 2.5))
	penalty = float(data.get("focus_penalty", 0.5))
	drain_coeff = float(data.get("drain_coeff", 0.04))
	offline_hours = float(data.get("offline_hours", 8.0))
	offline_efficiency = float(data.get("offline_efficiency", 0.7))
	skills.clear()
	for s in data["skills"]:
		var tiers: Array = []
		for t in s["tiers"]:
			tiers.append(float(t))
		skills.append({
			"id": s["id"],
			"name": s["name"],
			"rate": float(s["rate"]),
			"weight": float(s["weight"]),
			"tiers": tiers,
			"tier": 0,
			"progress": 0.0,
			"paused": false,
			"unlocked": s.get("unlock") == null,
			"effect": str(s.get("effect", "")),
			"unlock": s.get("unlock", null),
		})
	if focus == "" and not skills.is_empty():
		focus = skills[0]["id"]
	load_expedition()

func load_expedition(path := "res://data/expedition.json") -> void:
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty():
		push_error("读不到 expedition.json")
		return
	var data = JSON.parse_string(text)
	if data is Dictionary:
		expedition_data = data
	rng.randomize()

func expedition_nodes() -> Array:
	return expedition_data.get("nodes", [])

func expedition_step_cost() -> float:
	return float(expedition_data.get("step_cost", 20.0))

func expedition_node_data(index := -1) -> Dictionary:
	var nodes := expedition_nodes()
	var i := expedition_node if index < 0 else index
	if i < 0 or i >= nodes.size():
		return {}
	return nodes[i]

func expedition_can_start() -> bool:
	return not expedition_active and food >= expedition_step_cost()

func expedition_at_end() -> bool:
	return expedition_node >= expedition_nodes().size() - 1

func start_expedition() -> bool:
	if expedition_active or food < expedition_step_cost():
		return false
	food -= expedition_step_cost()
	expedition_active = true
	expedition_node = 1
	expedition_resolved = false
	expedition_result = ""
	expedition_last_result = ""
	add_log("你带着佛雷德出了城门，往山里去了。")
	save_game()
	return true

func expedition_advance() -> bool:
	if not expedition_active or not expedition_resolved:
		return false
	if expedition_at_end() or food < expedition_step_cost():
		return false
	food -= expedition_step_cost()
	expedition_node += 1
	expedition_resolved = false
	expedition_result = ""
	save_game()
	return true

func expedition_choice_affordable(choice: Dictionary) -> bool:
	if choice.has("require") and not story_flags.has(str(choice["require"])):
		return false
	var branch: Dictionary = choice
	if choice.has("chance"):
		branch = choice.get("success", {})
	var eff: Dictionary = branch.get("effects", {})
	if float(eff.get("food", 0.0)) < 0.0 and food + float(eff.get("food", 0.0)) < 0.0:
		return false
	if float(eff.get("silver", 0.0)) < 0.0 and silver + float(eff.get("silver", 0.0)) < 0.0:
		return false
	return true

func expedition_choose(index: int) -> void:
	if not expedition_active or expedition_resolved:
		return
	var node := expedition_node_data()
	var ev: Dictionary = node.get("event", {})
	var choices: Array = ev.get("choices", [])
	if index < 0 or index >= choices.size():
		return
	var choice: Dictionary = choices[index]
	if not expedition_choice_affordable(choice):
		return
	var branch: Dictionary = choice
	if choice.has("chance"):
		branch = choice["success"] if rng.randf() < float(choice["chance"]) else choice["failure"]
	var eff: Dictionary = branch.get("effects", {})
	apply_effects(eff)
	expedition_result = str(branch.get("result", ""))
	expedition_resolved = true
	if bool(eff.get("retreat", false)):
		_end_expedition()
	else:
		add_log(expedition_result)
	save_game()

func finish_expedition() -> void:
	if not expedition_active:
		return
	_end_expedition()

func retreat_expedition() -> void:
	if not expedition_active:
		return
	expedition_last_result = "你带着佛雷德撤回了黑水谷。"
	_end_expedition()

func _end_expedition() -> void:
	expedition_last_result = expedition_result if expedition_result != "" else expedition_last_result
	expedition_result = ""
	expedition_active = false
	expedition_node = 0
	expedition_resolved = false
	add_log(expedition_last_result)
	save_game()

func apply_effects(effects: Dictionary) -> void:
	food = maxf(0.0, food + float(effects.get("food", 0.0)))
	silver = maxf(0.0, silver + float(effects.get("silver", 0.0)))
	wood = maxf(0.0, wood + float(effects.get("wood", 0.0)))
	ore = maxf(0.0, ore + float(effects.get("ore", 0.0)))
	var skill_eff = effects.get("skill", {})
	if skill_eff is Dictionary:
		for id in skill_eff.keys():
			var s := find(str(id))
			if not s.is_empty() and s["unlocked"] and not maxed(s):
				s["progress"] += float(skill_eff[id])
				advance(s)
	var flag := str(effects.get("flag", ""))
	if flag != "":
		story_flags[flag] = true

func find(id: String) -> Dictionary:
	for s in skills:
		if s["id"] == id:
			return s
	return {}

func maxed(s: Dictionary) -> bool:
	return s["tier"] >= s["tiers"].size()

func cap(s: Dictionary) -> float:
	return 0.0 if maxed(s) else s["tiers"][s["tier"]]

func speed(s: Dictionary) -> float:
	if not s["unlocked"] or maxed(s) or s["paused"]:
		return 0.0
	# 专注的技能满阶或停练了，其余技能不再吃惩罚
	var f := find(focus)
	var focus_live: bool = not f.is_empty() and not maxed(f) and not f["paused"]
	var mult: float = boost if s["id"] == focus else (penalty if focus_live else 1.0)
	if starved:
		mult *= STARVE_SPEED
	return s["rate"] * mult

## 每秒消耗的食物：阶位越高越能吃。停练的技能不练也不吃。
func drain(s: Dictionary) -> float:
	if not s["unlocked"] or maxed(s) or s["paused"]:
		return 0.0
	var tier: float = s["tier"] + 1
	return drain_coeff * tier * tier * s["weight"]

func total_drain() -> float:
	var sum := 0.0
	for s in skills:
		sum += drain(s)
	return sum

## 手动点击：一次加一点，前期靠这个攒参与感。停练中点了就重新开始练。
func train(id: String) -> void:
	var s := find(id)
	if s.is_empty() or not s["unlocked"] or maxed(s):
		return
	s["paused"] = false
	s["progress"] += 1.0
	advance(s)

## 停练：不再涨熟练度，也不再吃粮。
func set_paused(id: String, on: bool) -> void:
	var s := find(id)
	if s.is_empty() or not s["unlocked"] or maxed(s) or bool(s["paused"]) == on:
		return
	s["paused"] = on
	add_log("「%s」%s。" % [s["name"], "停练，省下口粮" if on else "重新开始修习"])
	save_game()

## 累计熟练度：跨阶之后也能衡量总进度（离线结算用）。
func rank(s: Dictionary) -> float:
	var sum := 0.0
	for i in int(s["tier"]):
		sum += float(s["tiers"][i])
	return sum + float(s["progress"])

## 跨过当前阶位上限就升阶，可能连升。
func advance(s: Dictionary) -> void:
	while not maxed(s) and s["progress"] >= cap(s):
		s["progress"] -= cap(s)
		s["tier"] += 1
		if maxed(s):
			add_log("「%s」一阶圆满。" % s["name"])
		else:
			add_log("「%s」突破至 %d 阶。" % [s["name"], s["tier"] + 1])

## 猎场：等级越高，食物产出越高；扩建吃存粮，和训练抢同一口锅。
func hunt_level() -> int:
	return int(buildings.get("hunt", 1))

func hunt_max_level() -> int:
	return 10

func hunt_cost() -> float:
	if hunt_level() >= hunt_max_level():
		return 0.0
	return ceilf(30.0 * pow(1.55, hunt_level() - 1))

func hunt_next_rate() -> float:
	if hunt_level() >= hunt_max_level():
		return produce
	return base_produce * float(hunt_level() + 1)

func can_upgrade_hunt() -> bool:
	return hunt_level() < hunt_max_level() and food >= hunt_cost()

func upgrade_hunt() -> bool:
	if not can_upgrade_hunt():
		return false
	var cost := hunt_cost()
	food -= cost
	buildings["hunt"] = hunt_level() + 1
	recalc_produce()
	add_log("猎场扩建至 LV.%d，食物 +%.2f / 秒。" % [hunt_level(), produce])
	save_game()
	return true

func recalc_produce() -> void:
	produce = base_produce * float(hunt_level())

func tick(delta: float) -> void:
	var drain_now := 0.0
	for s in skills:
		if not s["unlocked"] or maxed(s):
			continue
		s["progress"] += speed(s) * delta
		drain_now += drain(s)
		advance(s)
	food += produce * delta - drain_now * delta
	starved = food <= 0.0
	if food < 0.0:
		food = 0.0
	day_time += delta
	while day_time >= DAY_SECONDS:
		day_time -= DAY_SECONDS
		day += 1
	unlock_all()

func add_log(text: String) -> void:
	log_entries.push_front({"day": day, "text": text})
	if log_entries.size() > LOG_LIMIT:
		log_entries.resize(LOG_LIMIT)

func seed_log() -> void:
	log_entries.clear()
	add_log("你接手了这座只剩断墙的谷地。")
	add_log("猎场里还剩两头瘦鹿，够撑几天。")
	add_log("训练场的木桩没烂透，还能用。")

## 满足解锁条件的技能出现（五艺全极限 → 黑蛇呼吸法）。
func unlock_all() -> void:
	for s in skills:
		if s["unlocked"]:
			continue
		var rule = s["unlock"]
		if rule == null or not (rule is Dictionary):
			continue
		var need: Array = rule.get("all_maxed", [])
		var ok := true
		for id in need:
			var other := find(str(id))
			if other.is_empty() or not maxed(other):
				ok = false
				break
		if ok:
			s["unlocked"] = true
			add_log("「%s」已解锁。" % s["name"])

func save_game() -> void:
	var data := {
		"food": food, "silver": silver, "wood": wood, "ore": ore,
		"focus": focus, "day": day, "day_time": day_time,
		"buildings": buildings, "log": log_entries, "skills": {},
		"saved_at": Time.get_unix_time_from_system(),
		"expedition": {
			"active": expedition_active, "node": expedition_node,
			"resolved": expedition_resolved, "result": expedition_result,
			"last": expedition_last_result,
		},
		"flags": story_flags,
	}
	for s in skills:
		data["skills"][s["id"]] = {"tier": s["tier"], "progress": s["progress"], "paused": s["paused"]}
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f == null:
		push_error("存档写不了")
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.close()

func load_game() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var text := FileAccess.get_file_as_string(save_path)
	var data = JSON.parse_string(text)
	if not (data is Dictionary):
		return
	food = float(data.get("food", food))
	silver = float(data.get("silver", silver))
	wood = float(data.get("wood", wood))
	ore = float(data.get("ore", ore))
	focus = str(data.get("focus", focus))
	day = int(data.get("day", day))
	day_time = float(data.get("day_time", day_time))
	var saved_buildings = data.get("buildings", null)
	if saved_buildings is Dictionary:
		for k in buildings.keys():
			buildings[k] = int(saved_buildings.get(k, buildings[k]))
	recalc_produce()
	log_entries.clear()
	var saved_log = data.get("log", null)
	if saved_log is Array:
		for entry in saved_log:
			if entry is Dictionary:
				log_entries.append({"day": int(entry.get("day", 1)), "text": str(entry.get("text", ""))})
	if log_entries.is_empty():
		seed_log()
	var saved_exp = data.get("expedition", null)
	if saved_exp is Dictionary:
		expedition_active = bool(saved_exp.get("active", false))
		expedition_node = int(saved_exp.get("node", 0))
		expedition_resolved = bool(saved_exp.get("resolved", false))
		expedition_result = str(saved_exp.get("result", ""))
		expedition_last_result = str(saved_exp.get("last", ""))
	story_flags.clear()
	var saved_flags = data.get("flags", null)
	if saved_flags is Dictionary:
		for k in saved_flags.keys():
			if bool(saved_flags[k]):
				story_flags[str(k)] = true
	var saved: Dictionary = data.get("skills", {})
	for s in skills:
		var one = saved.get(s["id"], null)
		if one is Dictionary:
			s["tier"] = int(one.get("tier", 0))
			s["progress"] = float(one.get("progress", 0.0))
			s["paused"] = bool(one.get("paused", false))
	saved_at = float(data.get("saved_at", 0.0))
	if saved_at > 0.0:
		settle_offline(Time.get_unix_time_from_system() - saved_at)
	unlock_all()

## 关掉再回来：按 8 小时上限、70% 效率把这段时间跑一遍。
## 直接走 tick()，断粮、升阶、解锁都跟在线时一样。
func settle_offline(elapsed: float) -> void:
	offline_report = {}
	if elapsed < 60.0:
		return
	var capped := minf(elapsed, offline_hours * 3600.0)
	var total := capped * offline_efficiency
	if total < 30.0:
		return
	var before := {}
	for s in skills:
		before[s["id"]] = rank(s)
	var food_before := food
	var t := 0.0
	while t < total:
		var dt: float = minf(60.0, total - t)
		tick(dt)
		t += dt
	var gains := {}
	for s in skills:
		var d: float = rank(s) - float(before[s["id"]])
		if d >= 1.0:
			gains[str(s["name"])] = d
	offline_report = {
		"elapsed": capped,
		"capped": elapsed > offline_hours * 3600.0,
		"food": food - food_before,
		"gains": gains,
	}
	if not gains.is_empty() or absf(food - food_before) >= 1.0:
		add_log("你离开的这段时间，谷里没出乱子。")

func reset() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	load_balance()
	for k in buildings.keys():
		buildings[k] = 1
	recalc_produce()
	day = 1
	day_time = 0.0
	saved_at = 0.0
	offline_report = {}
	expedition_active = false
	expedition_node = 0
	expedition_resolved = false
	expedition_result = ""
	expedition_last_result = ""
	story_flags.clear()
	seed_log()
