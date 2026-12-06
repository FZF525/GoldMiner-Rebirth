# 黄金矿工：中文扩展版

> 基于 [GoldMiner-Rebirth](https://github.com/zzxzzk115/GoldMiner-Rebirth)（作者 Lazy_V，MIT 许可）的中文改版。
> **中文化部分已被原作者合并进上游主分支**（PR [#9](https://github.com/zzxzzk115/GoldMiner-Rebirth/pull/9)）；
> 本仓库在此基础上继续扩展了玩法，即下面的「扩展版」。

## 下载

Windows：到 [Releases](https://github.com/FZF525/GoldMiner-Rebirth/releases) 下载 `GoldMiner-Windows.zip`，解压后双击 `GoldMiner.exe`，无需安装。

## 截图

| 主菜单 | 商店 |
|---|---|
| ![主菜单](docs/pr-8/menu.png) | ![商店](docs/pr-8/shop.png) |

![目标页](docs/pr-8/goal.png)

## 扩展版多了什么

| 系统 | 内容 |
|---|---|
| 材料经济 | 铁 / 铜 / 煤三种材料，**单局结算**，用来换永久强化与消耗品 |
| 商店 | 13 件商品：钻石抛光、点石成金、水晶骨、稳定炸弹、冷冻箱、钩爪强化、九折卡、勘探器… |
| 刷新格 | 货架第 5 格固定为「刷新」，价格 200 / 400 / 900，每次进店最多 3 次 |
| 关卡 | 31 张主题化关卡，第 11 关起随机抽取，另有 4% 概率的彩蛋关 |
| 新物件 | 铁矿、铜矿、煤、欠条、铁鼠、铜鼠、大石头、头骨、水晶骨 |
| 难度 | 标题界面可选：宽松 / 标准 / 硬核 |
| 存档 | 每关结束自动保存，菜单里「继续游戏」 |
| 语言 | 标题界面可切中文 / English |

## 操作

| 场景 | 按键 |
|---|---|
| 菜单 | ↑ ↓ 选择，← → 切换难度或语言，回车确认 |
| 关卡内 | **↓ / J / K** 放钩，**↑ / U / I** 用炸弹，**F** 用冷冻箱，**空格** 达标后提前过关 |
| 商店 | **← →** 选择，**回车** 购买，**空格** 离店 |

## 存档位置

`%APPDATA%\goldminer-rebirth\savedata.txt`

只保存最高分、最高关卡；金币、材料、钩爪等级、勘探器都是单局的。

## 许可

- 代码：MIT（原作者 Lazy_V，见 `LICENSE`）
- 字体：Ark Pixel / Fusion Pixel（SIL OFL 1.1）、Kurland（SIL OFL 1.1）
- 运行时：LÖVE 11.4（zlib）

非官方粉丝重制，仅供学习交流，请勿用于商业用途。
