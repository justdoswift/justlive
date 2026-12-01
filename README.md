# 黑水谷 · justlive

一个《巫师》同人味的放置游戏：把「熟练度面板」和「城堡经营」绑在一起。

Godot 4.7 · MIT · 中文

![城堡](docs/castle.png)

## 现在能玩什么

- **城堡**：3×3 房间、资源条、谷中记事、当前目标；训练场和猎场可以进入。
- **训练场**：骑士五艺 + 黑蛇呼吸法，熟练度自动增长；点击一次 +1，点一行切换专注（该技能 ×2.5，其余 ×0.5）。
- **猎场**：食物产出随等级线性增长，扩建消耗存粮，10 级封顶。
- **食物**：训练消耗食物，断粮时训练降到 10%——经营和练功抢同一口锅。
- **存档**：自动保存到 `user://save.json`，关掉再开继续。

| 训练场 | 猎场 |
| --- | --- |
| ![训练场](docs/training.png) | ![猎场](docs/hunt.png) |

## 运行

### 下载

[**Releases**](https://github.com/justdoswift/justlive/releases/latest) 里的 macOS 包是**未签名**的：解压后右键点 `黑水谷.app` → 打开。第一次会被 Gatekeeper 拦一下，属正常。

### 从源码

1. 安装 [Godot 4.7](https://godotengine.org/download)。
2. 用 Godot 导入本目录的 `project.godot`。
3. F5。

## 开发

```
balance.json            食物、技能、上限等数值
scripts/game.gd         纯逻辑：熟练度、食物、猎场、存档
scripts/main.gd         全部界面（城堡 / 训练场 / 猎场）
scripts/pixel_icon.gd   16×16 点阵图标，代码里直接画
scripts/sim.gd          headless 自检
```

自检：

```bash
godot --headless --path . --script res://scripts/sim.gd
```

它会检查食物收支、点击 +1、五艺解锁呼吸法、阶位门槛、断粮降速、猎场扩建与读档，不碰玩家存档。

## 路线

- M6 出征：节点地图 + 羊皮纸事件卡（三选一）
- M7 回合战斗：敌我单位 + 战报
- M8 秘药与呼吸法二阶

## 字体

界面使用 **思源宋体 SC** 的子集，按 SIL OFL 1.1 的要求改名为 `Heishuigu Serif`，许可证见 [`assets/fonts/OFL.txt`](assets/fonts/OFL.txt)。

## 许可

[MIT](LICENSE)
