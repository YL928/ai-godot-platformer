# Godot Roguelike Platformer

一个基于 Godot 4.x 的 Roguelike 平台跳跃游戏，包含 3 个关卡、敌人系统、道具掉落和升级机制。

## 🕹️ 游戏特性

- **3 个关卡**: 炽热沙漠 → 繁茂雨林 → 冰封雪山
- **敌人类型**: 普通敌人、精英敌人、Boss
- **道具系统**: 不同品质的属性提升道具
- **升级系统**: 击败敌人获得经验升级

## 📋 系统要求

- Godot Engine 4.2+
- 支持平台: Windows, macOS, Linux, Web

## 🚀 快速开始

### 1. 下载与安装

```bash
# 克隆项目
git clone <your-repo-url>
cd godot-platformer
```

### 2. 用 Godot 打开项目

1. 下载 Godot 4.2+: https://godotengine.org/download
2. 打开 Godot Engine
3. 点击 "Import" → 选择 `project.godot` 文件
4. 点击 "Import & Edit"

### 3. 运行游戏

在 Godot 中按 `F5` 或点击右上角播放按钮

## 🎮 操作说明

| 按键 | 功能 |
|------|------|
| A / ← | 向左移动 |
| D / → | 向右移动 |
| 空格 / W | 跳跃 |

## 🎯 游戏玩法

1. **探索关卡**: 在每个关卡中击败所有敌人
2. **收集道具**: 敌人掉落不同品质的道具，拾取后获得属性加成
3. **升级角色**: 击败敌人获得经验，升级提升基础属性
4. **击败 Boss**: 第三关末尾有 Boss 战
5. **通关**: 击败所有关卡敌人即通关

### 敌人类型

| 类型 | 颜色 | 血量 | 攻击力 | 经验 |
|------|------|------|--------|------|
| 普通 | 🔴红 | 30 | 10 | 10 |
| 精英 | 🟣紫 | 80 | 20 | 30 |
| Boss | 🔴大红 | 300 | 30 | 100 |

### 掉落道具

| 品质 | 名称 | 效果 | 掉落率 |
|------|------|------|--------|
| 白色 | 强化石 | 攻击+5 | 30% |
| 蓝色 | 敏捷宝石 | 速度+30 | 70% |
| 紫色 | 力量结晶 | 攻击+15 | 100% |

## 📁 项目结构

```
godot-platformer/
├── project.godot          # Godot 项目配置
├── icon.svg               # 项目图标
├── scenes/                # 场景文件
│   ├── main.tscn          # 主游戏场景
│   ├── player.tscn        # 玩家角色
│   ├── enemy.tscn         # 敌人
│   └── item.tscn          # 道具
├── scripts/               # 脚本文件
│   ├── main.gd            # 游戏主逻辑
│   ├── player.gd          # 玩家控制
│   ├── enemy.gd           # 敌人AI
│   └── item.gd            # 道具逻辑
└── assets/                # 资源目录
```

## 🛠️ 导出为 Web 版本

1. 在 Godot 中: `Project` → `Export`
2. 点击 `Add...` → 选择 `Web`
3. 如果提示下载导出模板，点击 "Manage Export Templates" 下载
4. 点击 `Export Project`
5. 选择输出目录，保存为 `index.html`

### Web 部署

导出的文件可部署到任意静态托管:
- GitHub Pages
- Vercel
- Netlify

## 🔧 自定义修改

### 添加新关卡

编辑 `scripts/main.gd` 中的 `biome_data` 字典:

```gdscript
var biome_data = {
    3: {"name": "新关卡", "bg_color": Color(...), "enemy_count": 5}
}
```

### 修改敌人属性

编辑 `scripts/enemy.gd`:

```gdscript
func set_enemy_stats() -> void:
    match enemy_type:
        EnemyType.NORMAL:
            health = 50  # 修改为新值
            damage = 15
```

### 添加新道具

编辑 `scripts/item.gd` 中的 `set_item_properties()` 函数

## ❓ 故障排除

### 游戏无法运行

1. 确认 Godot 版本 ≥ 4.2
2. 检查 `project.godot` 是否损坏
3. 尝试 "Import" 重新导入项目

### 导出 Web 失败

1. 确保已下载导出模板: `Editor` → `Manage Export Templates`
2. 检查是否有编译错误

### 角色无法移动

1. 检查输入映射: `Project` → `Project Settings` → `Input Map`
2. 确认 `move_left`, `move_right`, `jump` 已配置

## 📄 许可证

MIT License

## 👏 致谢

- [Godot Engine](https://godotengine.org/)
- [Game Engine Skill](https://github.com/jhauga/game-engine)
