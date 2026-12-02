extends SceneTree

## headless 自检：数值、解锁、存档。

const Game := preload("res://scripts/game.gd")

var failed := false

func _init() -> void:
	var g = Game.new()
	g.save_path = "user://sim_save.json"
	g.load_balance()
	g.focus = "archery"

	# 1) 一阶：五艺全开就吃紧，猎场 LV.1 喂不饱，得先扩建
	var food0: float = g.food
	var expected: float = g.produce - g.total_drain()
	for i in 60:
		g.tick(1.0)
	var arch := g.find("archery")
	print("一阶 60s：食物 %.1f → %.1f（每秒 %+.3f），箭术 %.0f" % [food0, g.food, expected, arch["progress"]])
	check(absf((g.food - food0) - expected * 60.0) < 0.5, "食物收支对不上：预期 %+.3f/秒" % expected)
	check(arch["progress"] > 0.0, "专注的技能要涨")
	check(expected < 0.0, "一阶五艺全开就该缺粮，实际 %+.3f/秒" % expected)
	g.food = 1000.0
	g.upgrade_hunt()
	g.upgrade_hunt()
	var net_after: float = g.produce - g.total_drain()
	print("猎场扩到 LV.3：净额 %+.3f/秒" % net_after)
	check(net_after > 0.0, "扩建两级后要能转正，实际 %+.3f" % net_after)

	# 1b) 手动点击：一次 +1，跨过上限会升阶
	var before: float = arch["progress"]
	g.train("archery")
	check(absf(arch["progress"] - (before + 1.0)) < 0.001, "点一次要 +1 熟练度")
	g.train("archery")
	g.train("archery")
	check(absf(arch["progress"] - (before + 3.0)) < 0.001, "点三次要 +3")
	print("手动点击 3 次：%.0f → %.0f" % [before, arch["progress"]])

	# 6b) 停练：不涨也不吃粮，点一下就恢复
	var sword := g.find("sword")
	var drain_before: float = g.total_drain()
	var sword_prog: float = sword["progress"]
	g.set_paused("sword", true)
	check(g.speed(sword) == 0.0, "停练后不该再涨")
	check(g.total_drain() < drain_before, "停练后消耗要降")
	var drain_paused: float = g.total_drain()
	for i in 10:
		g.tick(1.0)
	check(absf(sword["progress"] - sword_prog) < 0.001, "停练期间熟练度不该动")
	g.train("sword")
	check(not sword["paused"], "点一下要恢复修习")
	check(g.speed(sword) > 0.0, "恢复后要重新涨")
	print("停练：消耗 %.3f → %.3f，恢复后正常" % [drain_before, drain_paused])

	# 6c) 专注的技能满阶后，其余技能不该继续吃惩罚
	var focus_dummy := g.find("riding")
	focus_dummy["tier"] = focus_dummy["tiers"].size()
	g.focus = "riding"
	check(absf(g.speed(g.find("brawl")) - float(g.find("brawl")["rate"])) < 0.001, "专注满阶后其余技能应回到 1.0 倍")
	focus_dummy["tier"] = 0
	g.focus = "archery"

	# 2) 五艺没满时呼吸法不出现
	check(not g.find("breathing")["unlocked"], "五艺没满之前不该解锁")

	# 3) 五艺练满 → 呼吸法解锁
	for id in ["archery", "sword", "riding", "brawl", "dance"]:
		var s := g.find(id)
		s["tier"] = s["tiers"].size()
		s["progress"] = 0.0
	g.unlock_all()
	print("五艺满后，呼吸法解锁 =", g.find("breathing")["unlocked"])
	check(g.find("breathing")["unlocked"], "五艺全极限要解锁呼吸法")

	# 4) 呼吸法阶位门槛：1000 → 5000 → 10000
	var b := g.find("breathing")
	check(g.cap(b) == 1000.0, "一阶上限 1000，实际 %s" % g.cap(b))
	b["progress"] = 999.0
	g.tick(1.0)
	check(b["tier"] == 1, "跨过 1000 要升二阶")
	check(g.cap(b) == 5000.0, "二阶上限 5000，实际 %s" % g.cap(b))
	print("呼吸法升到 %d 阶，上限 %.0f" % [b["tier"] + 1, g.cap(b)])

	# 5) 二阶之后消耗压过产出，食物开始掉
	var drain2: float = g.total_drain()
	var food2: float = g.food
	for i in 60:
		g.tick(1.0)
	print("二阶 60s：消耗 %.3f/秒，食物 %.1f → %.1f" % [drain2, food2, g.food])
	check(drain2 > g.produce, "二阶以后消耗要压过产出，否则没有卡点")
	check(g.food < food2, "二阶食物应该在掉")

	# 6) 断粮：速度降到 10%
	g.starved = true
	var slow: float = g.speed(b)
	g.starved = false
	var full: float = g.speed(b)
	print("断粮速度 %.2f / 正常 %.2f" % [slow, full])
	check(slow < full * 0.2, "断粮要明显降速")

	# 7) 存档往返
	g.save_game()
	var g2 = Game.new()
	g2.save_path = "user://sim_save.json"
	g2.load_balance()
	g2.load_game()
	check(g2.find("breathing")["tier"] == b["tier"], "阶位要存回来")
	check(g2.find("breathing")["unlocked"], "解锁状态要存回来")
	print("存档往返 OK：食物 %.1f，呼吸法 %d 阶" % [g2.food, g2.find("breathing")["tier"] + 1])

	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))

	# 8) 猎场：产出随等级线性涨，扩建吃存粮，满级封顶
	var h = Game.new()
	h.save_path = "user://sim_hunt.json"
	h.load_balance()
	check(h.hunt_level() == 1, "猎场初始应为 LV.1")
	check(absf(h.produce - 0.12) < 0.001, "LV.1 产出应为 0.12，实际 %.2f" % h.produce)
	var f0: float = h.food
	check(h.upgrade_hunt(), "第一级应能扩建")
	check(h.hunt_level() == 2, "扩建后应为 LV.2")
	check(absf(h.food - (f0 - 30.0)) < 0.01, "LV.2 应扣 30 食物，实际扣 %.1f" % (f0 - h.food))
	check(absf(h.produce - 0.24) < 0.001, "LV.2 产出应为 0.24，实际 %.2f" % h.produce)
	h.food = 10.0
	check(not h.can_upgrade_hunt(), "存粮不足时不该能扩建")
	check(not h.upgrade_hunt(), "存粮不足时扩建应失败")
	check(h.hunt_level() == 2, "失败不应改等级")
	h.food = 100000.0
	for i in 8:
		h.upgrade_hunt()
	check(h.hunt_level() == 10, "应能扩到 LV.10，实际 LV.%d" % h.hunt_level())
	check(not h.can_upgrade_hunt(), "满级不该继续扩建")
	check(absf(h.produce - 1.20) < 0.001, "满级产出应为 1.20，实际 %.2f" % h.produce)
	print("猎场：LV.1 0.12/秒 → LV.10 1.20/秒，扩建扣粮正常")
	h.save_game()
	var h2 = Game.new()
	h2.save_path = "user://sim_hunt.json"
	h2.load_balance()
	h2.load_game()
	check(h2.hunt_level() == 10, "猎场等级要存回来")
	check(absf(h2.produce - 1.20) < 0.001, "读档后产出要对")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(h.save_path))

	# 9) 出征：主线「狼群」五节点、事件、铁戒、回师
	var e = Game.new()
	e.save_path = "user://sim_exp.json"
	e.load_balance()
	e.food = 200.0
	e.silver = 0.0
	check(e.expedition_nodes().size() == 5, "出征应有 5 个节点")
	check(e.start_expedition(), "食物够时应能出发")
	check(e.expedition_node == 1, "出发后应到第 1 个节点")
	check(absf(e.food - 180.0) < 0.01, "出发应扣 20 食物，实际 %.1f" % e.food)
	var n1: Dictionary = e.expedition_node_data()
	var c1: Array = n1["event"]["choices"]
	check(c1.size() == 3, "事件应有三选一")
	check(not e.expedition_choice_affordable({"effects": {"silver": -8}}), "银币不足时不该能付银币")
	check(not e.expedition_choice_affordable({"effects": {"food": -9999}}), "食物不足时不该能选")
	check(e.expedition_choice_affordable({"effects": {"food": -1}}), "食物够时应能选")
	e.rng.seed = 7
	e.expedition_choose(1)
	check(e.expedition_resolved, "选完应标记已处理")
	check(e.expedition_result != "", "选完应有结果文本")
	var f_before: float = e.food
	check(e.expedition_advance(), "处理完应能继续深入")
	check(e.expedition_node == 2, "应到第 2 个节点")
	check(e.food <= f_before - 20.0 + 0.01, "深入应扣 20 食物")
	e.expedition_choose(1)
	check(e.expedition_resolved, "狼王坡事件应能处理")
	check(e.expedition_advance(), "应能到狼穴")
	e.expedition_choose(0)
	check(e.story_flags.has("ring"), "取铁戒应记下 flag")
	check(e.silver >= 327.0, "取铁戒应得 327 银币，实际 %.0f" % e.silver)
	check(e.expedition_advance(), "应能到魔铠")
	var armor_choices: Array = e.expedition_node_data()["event"]["choices"]
	check(e.expedition_choice_affordable(armor_choices[1]), "有铁戒时才能举戒")
	e.expedition_choose(1)
	check(e.expedition_at_end(), "魔铠应是最后一个节点")
	e.finish_expedition()
	check(not e.expedition_active, "回师后应结束出征")
	check(e.expedition_last_result != "", "回师应保留战报")
	print("出征：五节点跑通，取铁戒得 %d 银币，回师正常" % int(e.silver))
	e.save_game()
	var e2 = Game.new()
	e2.save_path = "user://sim_exp.json"
	e2.load_balance()
	e2.load_game()
	check(not e2.expedition_active, "出征状态要存回来")
	check(e2.story_flags.has("ring"), "剧情 flag 要存回来")
	check(absf(e2.silver - e.silver) < 0.01, "银币要存回来")
	var e3 = Game.new()
	e3.save_path = "user://sim_exp2.json"
	e3.load_balance()
	e3.start_expedition()
	e3.retreat_expedition()
	check(not e3.expedition_active, "撤退应结束出征")
	check(e3.expedition_last_result != "", "撤退应留战报")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(e.save_path))

	# 10) 离线结算：3 小时按实际算，超过 8 小时按 8 小时封顶
	var o = Game.new()
	o.save_path = "user://sim_offline.json"
	o.load_balance()
	o.seed_log()
	o.focus = "archery"
	o.food = 5000.0
	o.save_game()
	_patch_saved_at(o.save_path, 3.0 * 3600.0)
	var o2 = Game.new()
	o2.save_path = "user://sim_offline.json"
	o2.load_balance()
	o2.load_game()
	var rep: Dictionary = o2.offline_report
	print("离线 3 小时：食物 %+.0f，%s" % [float(rep.get("food", 0.0)), str(rep.get("gains", {}))])
	check(absf(float(rep.get("elapsed", 0.0)) - 3.0 * 3600.0) < 1.0, "离线时长应按实际算")
	check(not bool(rep.get("capped", false)), "3 小时不该触发上限")
	check(o2.rank(o2.find("archery")) > 0.0, "离线要涨熟练度")

	_patch_saved_at(o.save_path, 30.0 * 3600.0)
	var o3 = Game.new()
	o3.save_path = "user://sim_offline.json"
	o3.load_balance()
	o3.load_game()
	print("离线 30 小时：按 %.0f 小时结算" % (float(o3.offline_report.get("elapsed", 0.0)) / 3600.0))
	check(absf(float(o3.offline_report.get("elapsed", 0.0)) - 8.0 * 3600.0) < 1.0, "超过 8 小时要按 8 小时算")
	check(bool(o3.offline_report.get("capped", false)), "要标记触发上限")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(o.save_path))

	if failed:
		printerr("有检查没过")
		quit(1)
	else:
		print("全部通过")
		quit(0)

## 把存档里的 saved_at 往前拨，模拟「关掉很久」。
func _patch_saved_at(path: String, seconds_ago: float) -> void:
	var raw = JSON.parse_string(FileAccess.get_file_as_string(path))
	raw["saved_at"] = Time.get_unix_time_from_system() - seconds_ago
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(raw))
	f.close()

func check(ok: bool, msg: String) -> void:
	if ok:
		return
	failed = true
	printerr("失败：", msg)
