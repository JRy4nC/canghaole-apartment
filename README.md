# 藏好了 · 新布局公寓（Godot 4.5 写实低模 + 光影）

约 75㎡ 三室一厅的 90 年代中国公寓：新布局门洞版确认后，完成 Blender 道具/门窗/床模型、Godot 材质与雨夜灯光、1080p 第一人称光影图。
美术风格统一为 **写实低模 + 哑光 PBR**（不再追求 3A 高模），重点放在材质统一、穿模修正与光影氛围。

## 最终图片（`screenshots/final/`，1920×1080）

| 文件 | 内容 |
|---|---|
| `00_contact_sheet.jpg` | 12 张总览拼图（快速预览用） |
| `01_living_hero.png` | 客厅主视角：吊灯、沙发、茶几、电视墙、雨窗、窗帘、扶手椅 |
| `02_tv_wall.png` | 电视墙：CRT 雪花屏、录像机、机顶盒/电视柜、花瓶、全家福、福字 |
| `03_sofa.png` | 沙发 + 茶几 + 窗外雨夜 |
| `04_window_rain.png` | 南窗雨夜 + 窗帘 |
| `05_foyer.png` | 玄关：入户大门、鞋柜、厨房门 |
| `06_west_hall.png` | 从客厅看西侧暗走廊：边柜、挂钟、1996 挂历、门 |
| `07_east_hall.png` | 东走廊：书房门、主卧门、尽头小窗 |
| `08_sister.png` | 妹妹房：床、格子被、兔子玩偶、窗帘 |
| `09_master.png` | 主卧：木床、暗红被、双枕、雨窗 |
| `10_study.png` | 书房：书架、书桌 |
| `11_kitchen.png` | 厨房：瓷砖墙、操作台、灶台 |
| `12_cutaway.png` | 全屋剖切轴测 |

白模阶段（v0.2 门洞版）图片仍在 `screenshots/01_plan.png` … `11_kitchen.png`，可对照结构。

## 运行 / 重拍

```bash
# 直接打开（默认停在客厅主视角）
/home/codespace/1/tools/Godot_v4.5.1-stable_linux.x86_64 --path .

# 无头 Vulkan (lavapipe) 重拍全部 1080p 最终图 → screenshots/final/
VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json \
xvfb-run -a -s "-screen 0 1920x1080x24" \
/home/codespace/1/tools/Godot_v4.5.1-stable_linux.x86_64 --path . \
  --rendering-driver vulkan --audio-driver Dummy -- --shots

# 只拍某几张 / 快速 960×540 预览
... -- --shots --only=01_living_hero,02_tv_wall
... --resolution 960x540 -- --shots
```

## 场景实现

- 布局：沿用 v0.2 新布局（x 0..10.4 西→东，z 0..7.2 北/入户→南/采光，层高 2.75m，外墙 0.20m，内墙 0.12m）。
- `scripts/refined_scene.gd`：墙体、地面、天花、墙裙/踢脚线/腰线、9 扇门、8 扇窗、窗帘、全屋家具与道具、2D 画作、立柱/边柜/床等摆放与穿模修正。
- `scripts/main.gd`：Environment（ACES、Glow、SSR、SSAO、体积雾）、灯光（吊灯暖光、南窗冷光、CRT 蓝光、各房间补光）、景深、12 个机位。
- `shaders/rain_night.gdshader`：雨夜窗景（雨丝、玻璃水珠、远处零星窗灯）。
- `shaders/crt_static.gdshader`：CRT 雪花屏。
- 材质：全部改用 **Poly Haven CC0 2K PBR 贴图**（triplanar 映射，哑光参数统一：金属度仅保留给五金件，镜面反射压低）；旧工程贴图一张未用。
  - 贴图 slug：`old_wooden_floor_02`、`plastered_wall_02`、`painted_plaster_wall`、`terrazzo_tiles`、`old_mosaic_floor`、`floor_tiles_08`、`dirty_concrete`、`decrepit_wallpaper`、`rosewood_veneer1`、`dark_wood`、`wood_cabinet_worn_long`、`cherry_veneer`、`quatrefoil_jacquard_fabric`、`crepe_satin`、`rough_linen`、`fabric_pattern_07`、`fabric_pattern_05`、`velour_velvet`、`caban`、`floral_jacquard`、`brown_leather` 等，位于 `assets/textures/cc0/<slug>/`。
- 2D 道具（全家福、福字、囍、1996 挂历、挂钟表盘、月份牌、报纸、儿童画、蕾丝、青花瓷纹）由 `tools/gen_2d_art.py` / `tools/gen_porcelain.py` 程序化生成，位于 `assets/textures/gen/`。

## 高模/低模资产库（可复用）

- 资产目录：`highpoly/<name>/`，每个目录含 `*.blend`（源文件）、`*.glb`（Godot 可导入，已复制到 `assets/models/`）、`preview.png`（Cycles 预览）。
- 生成脚本：`tools/blender/asset_*.py` + `tools/blender/bl_common.py`，全部通过 Blender `bpy` 脚本化重建。
- Blender 4.5.18 已放在持久目录：`/home/codespace/tools/blender/blender`（不在 repo 内，避免 1.2GB 进仓库；`/tmp` 会被容器重启清空，不要放这里）。
- 重建示例：
  ```bash
  /home/codespace/tools/blender/blender -b --factory-startup -P tools/blender/asset_bed.py
  ```

| 资产 | 目录 | 三角面 | 说明 |
|---|---|---|---|
| CRT 电视 | `crt_tv` | 18k | 弧面屏、旋钮、喇叭格栅、兔耳天线 |
| 老式拨盘电话 | `rotary_phone` | 42k | 转盘孔圈、听筒、螺旋电话线 |
| 搪瓷杯 | `enamel_mug` | 11k | 双壁口沿、蓝边、掉瓷斑 |
| 保温瓶 | `thermos` | 19k | 红漆瓶身、镀铬肩/盖、金环、提手 |
| 青花瓷花瓶 | `porcelain_vase` | 12k | 车削轮廓 + 程序化青花 UV 贴图 |
| 搪瓷吊灯 | `hanging_lamp` | 13k | 墨绿外壳 + 白内壁 + 灯泡 + 吊线 |
| 吊扇 | `ceiling_fan` | 9k | 4 叶木扇 + 金属电机 + 拉绳 |
| 室内木门 | `door_interior` | 11k | 门框 + 可旋转门扇（原点在合页）+ 黄铜把手 |
| 入户门 | `door_entrance` | 13k | 深色钢木门、猫眼、大锁板 |
| 三人沙发 | `sofa` | 11k | 木框、卷扶手、坐垫/靠垫 |
| 茶几 | `coffee_table` | 8k | 红木、束腰、下层板 |
| 扶手椅 | `armchair` | 9k | 木扶手 + 软垫 |
| 电视柜 / 边柜 / 鞋柜 | `tv_cabinet` / `sideboard` / `shoe_cabinet` | 7k / 9k / 6k | 倒角、门板、抽屉、黄铜五金 |
| 花架盆栽 | `plant` | 37k | 木架 + 青花盆 + 15 片叶 |
| 窗帘 | `curtain` | 29k | 褶皱布片（Solidify+Subsurf） |
| 单人床 / 双人床 | `bed_single` / `bed_double` | 5k / 6k | 床架、床头板、床垫、枕头、垂坠被子（非方块） |
| 窗（8 种尺寸） | `windows/` | 2–3k | 窗框、窗棂、玻璃/封板、窗台 |

## 已修正问题（相对上一轮）

- 删除空气中的悬浮粒子（之前的“白色方块”是粒子 billboard 被放大导致过曝）。
- 材质统一为哑光：木/布/墙面降低镜面、提高粗糙度；金属仅保留黄铜/镀铬且降低反射强度；CRT 由银色塑料改为深色外壳；窗帘改亚麻质感。
- 穿模修正：客厅扶手椅/盆栽/茶几/边柜重新排位；主卧衣柜移到北墙、床靠东墙、梳妆台靠西墙（避免床尾插进衣柜、床头柜插进梳妆台）；妹妹房相机移出衣柜；厨房相机移出操作台。
- 床重做：Blender 生成带床架/床头板/床垫/柔软被子/枕头的单人床与双人床，替换原来的纯方块床。
- CRT 电视原点修正，雪花屏与屏幕对齐；窗景雨丝、远景灯火重做。
- 妹妹房兔子玩偶改成球体拼接的布偶，不再像瓶子。
