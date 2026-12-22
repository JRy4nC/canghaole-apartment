# 藏好了 · 客厅白模（v0.2 门洞版）

Godot 4.5 Forward+ 结构白模。按新布局重建为约 75㎡ 的三室一厅，本版**只做墙体、门洞、窗洞和标注**：门都是空洞口（蓝色洞口框 + 门槛线），没有门扇，也没有家具。

## 运行 / 重拍截图

```bash
# 直接打开（默认停在 03_living_south 视角）
/home/codespace/1/tools/Godot_v4.5.1-stable_linux.x86_64 --path .

# 无头 Vulkan (lavapipe) 重拍全部截图 → screenshots/
VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json \
xvfb-run -a -s "-screen 0 1920x1080x24" \
/home/codespace/1/tools/Godot_v4.5.1-stable_linux.x86_64 --path . \
  --rendering-driver vulkan --audio-driver Dummy -- --shots

# 只拍某几张
... -- --shots --only=01_plan,02_cutaway
```

## 截图

| 文件 | 内容 |
|---|---|
| `screenshots/01_plan.png` | 俯视正交平面（房间 / 门洞 / 窗洞标注 + 右侧尺寸与门窗表） |
| `screenshots/02_cutaway.png` | 剖切轴测（天花隐藏、墙体压到 34%） |
| `screenshots/03_living_south.png` | 客厅南望：南窗 + 西走廊门洞 |
| `screenshots/04_living_north.png` | 客厅北望：过厅门洞 + 东走廊门洞 + 大门/楼廊 |
| `screenshots/05_foyer.png` | 玄关：大门 + 厨房门 + 厨房北窗 |
| `screenshots/06_west_hall.png` | 西走廊：第三间房门 + 卫生间门 |
| `screenshots/07_east_hall.png` | 东走廊：书房门 + 主卧门 + 东端小窗 |
| `screenshots/08_sister.png` | 妹妹房：南窗 |
| `screenshots/09_master.png` | 主卧：南窗 |
| `screenshots/10_study.png` | 书房：东窗 |
| `screenshots/11_kitchen.png` | 厨房：北窗 |

## 坐标与尺寸

- 坐标：x 0..10.4（西→东），y 向上，z 0..7.2（北/入户 → 南/采光），单位米。
- 总占地 10.4 × 7.2 ≈ 74.9㎡；层高 2.75 m；外墙 0.20 m；内墙 0.12 m；地面 1 m 网格。

| 空间 | 宽×深 (m) | 面积 | 开口 / 窗 |
|---|---|---|---|
| 客厅 | 3.6×4.2 | 15.1㎡ | 南窗 2.2×1.6；北接过厅门洞 1.2×2.2；西接西走廊门洞 0.9×2.2；东接东走廊门洞 0.8×2.2 |
| 妹妹房 | 3.3×3.2 | 10.6㎡ | 北墙妹妹房门 0.8×2.05；南窗 1.5×1.5 |
| 主卧 | 3.5×3.2 | 11.2㎡ | 北墙主卧门 0.8×2.05；南窗 1.8×1.5 |
| 书房 | 2.3×3.0 | 6.9㎡ | 南墙书房门 0.8×2.05；东窗 1.2×1.4 |
| 厨房 | 2.2×3.0 | 6.6㎡ | 西墙厨房门 0.8×2.05；北窗 1.4×1.4 |
| 卫生间 | 2.2×2.0 | 4.4㎡ | 东墙卫生间门 0.8×2.05；西墙高窗 0.5×0.5 |
| 第三间房（储藏/小黑屋） | 2.2×2.0 | 4.4㎡ | 东墙门 0.8×2.0；西墙高窗 0.6×0.5（封板） |
| 玄关 | 2.6×2.0 | 5.2㎡ | 北墙大门 1.0×2.05 |
| 小过厅 | 2.6×1.0 | 2.6㎡ | 南侧过厅门洞 1.2×2.2 |
| 西走廊（暗走廊） | 1.1×4.0 | 4.4㎡ | 东接客厅；西侧卫生间门、第三间房门；南端妹妹房门 |
| 东走廊 | 3.5×1.0 | 3.5㎡ | 西接客厅；北侧书房门；南侧主卧门；东端小窗 0.5×0.6 |

## 文件结构

- `scripts/whitebox.gd` — 全部墙体、门窗洞口、标注（程序化，无外部模型）
- `scripts/main.gd` — 环境、灯光、相机、平面图 overlay、截图流程
- `shaders/floor_grid.gdshader` — 1 m 世界网格地面
- `assets/fonts/WenQuanYiZenHei.ttc` — 中文标注字体（系统自带）
