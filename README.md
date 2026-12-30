# 宫崎英高回家的路 (gm_miyazaki_way_home) · V2.1 Remaster

> A lovingly cursed Dark Souls / Elden Ring parody sandbox map for **Garry's Mod** — featuring a real reflective/refractive toxic swamp **Water** shader, a **3D Skybox** ring of gothic mountains & distant cathedrals, **Google Nano Banana** dark-fantasy artwork, **Hammer++ / Tools++** LDR+HDR compilation, clean **modular GLua**, default **魂系填词版《三百六十五里路》 BGM**, and toggleable **synchronized lyrics**.

![Cover](addon/maps/thumb/gm_miyazaki_way_home.png)

## 实机截图 / In-Game Screenshots

| 起始庭院 · 灰烬边缘 | 腐败毒沼泽 · 真实反射水面 |
| --- | --- |
| ![Spawn Courtyard](docs/screenshots/mwh_shot_1_spawn.jpg) | ![Poison Swamp](docs/screenshots/mwh_shot_2_swamp.jpg) |

| 亚诺尔隆德 · 大弓屋顶 | 塞恩古城 · 锯锤与巨石长廊 |
| --- | --- |
| ![Anor Londo Buttress](docs/screenshots/mwh_shot_3_buttress.jpg) | ![Sen's Fortress Gallery](docs/screenshots/mwh_shot_4_sens.jpg) |

| 老贼的神秘收藏室（真隐藏墙） | 宫崎英高之家 · 最终归宿 |
| --- | --- |
| ![Secret Shrine Gallery](docs/screenshots/mwh_shot_5_shrine.jpg) | ![Miyazaki's House](docs/screenshots/mwh_shot_6_house.jpg) |

---

## 快速安装 / Installation

将本仓库中的 `addon/` 目录整个复制并重命名为：

```text
<Garry's Mod>/garrysmod/addons/gm_miyazaki_way_home/
```

启动 Garry's Mod → Sandbox → 选择 **`gm_miyazaki_way_home`**，或控制台执行 `map gm_miyazaki_way_home`。

---

## 默认 BGM 与同步歌词 / Default BGM & Synced Lyrics

- **默认曲目**：进图自动循环播放 **`addon/sound/miyazaki_home/bgm_miyazaki_365.wav`**（魂系填词版《三百六十五里路》，173.08s，44.1kHz 立体声）
- **`[L]`** 或聊天 **`!lyrics`** / **`!lrc`**：一键开启/关闭屏幕下方**同步歌词**（**默认关闭**，开启后自动记忆偏好，且智能避让交互提示、毒沼泽腐败条与建言阅读框）
- **`[M]`** 或聊天 **`!bgm`**：打开点歌台面板，可在 5 首曲目间切换（默认曲目 + 3 首原创免版权配乐 + 本地自定义 `custom_bgm.mp3/.wav/.ogg`），支持调节音量、URL 流式播放、和平模式开关、回篝火与重置计时

> 开源提示：代码、脚本、贴图合成工具与 3 首原创配乐采用 MIT 协议；用户提供的 `bgm_miyazaki_365.wav` 版权归原作者所有，如有发布合规需求可将其替换为 `scripts/import_bgm.ps1` 导入的本地音频。

---

## 仓库目录结构 / Repository Structure

```text
D:\project\gmod maps\
├── addon/                               # 即插即用的 Garry's Mod 插件包
│   ├── addon.json
│   ├── README.txt
│   ├── maps/
│   │   ├── gm_miyazaki_way_home.bsp     # 已编译打包 BSP (LDR+HDR, Real Water, 3D Skybox)
│   │   └── thumb/gm_miyazaki_way_home.png
│   ├── lua/
│   │   ├── autorun/gm_miyazaki_way_home.lua  # 入口加载器
│   │   └── miyazaki_home/                    # 模块化 GLua
│   │       ├── sh_config.lua                 # 篝火/建言/区域/死亡吐槽/曲目配置
│   │       ├── sh_lyrics.lua                 # 38 句同步时间轴歌词与查询 helper
│   │       ├── sv_player.lua                 # 玩家状态/存档/横幅/聊天指令/网络注册
│   │       ├── sv_traps.lua                  # 锯锤/大弓/巨石/毒池/隐藏墙/电梯/捷径/胜利
│   │       ├── cl_bgm.lua                    # BASS 音频引擎/点歌台 UI/[M]/[L] 键位
│   │       ├── cl_hud.lua                    # 魂系 HUD/同步歌词条/建言框/过场横幅
│   │       └── cl_worldfx.lua                # 3D2D 建言标记/赐福微光/隐形桥晶尘
│   ├── materials/miyazaki_home/         # 真实 Water 着色器 + 13 个完整 Mipmap VTF v7.2
│   └── sound/miyazaki_home/             # 默认主曲 + 3 首原创配乐 + 7 组魂系音效
├── vmf/gm_miyazaki_way_home.vmf         # Hammer++ (Build 8873) 可编辑地图源文件
├── scripts/                             # VMF/VTF/音频生成、M4A 转码、BGM 导入与校验脚本
├── assets_art/
│   ├── raw_ai/                          # 7 组 Google Nano Banana 原画母版
│   └── composited/                      # 14 张合成后的 V2 源图 PNG
├── docs/screenshots/                    # 6 张 GMod 1280×720 实机无 HUD 截图
├── LICENSE                              # MIT License
└── README.md
```

---

## 操作与指令 / Controls

| 按键 / 指令 | 功能 |
| --- | --- |
| `M` / `!bgm` | 打开 BGM 点歌台与地图控制面板 |
| `L` / `!lyrics` / `!lrc` | 开启 / 关闭同步歌词显示 |
| `E` | 点燃篝火、阅读 18 处发光橙色建言、开隐藏墙、开宝箱、乘电梯、操作书房三键控制台 |
| `!peaceful` | 切换和平建造模式（暂停毒池、大弓、锯锤、巨石） |
| `!checkpoint` | 传送回最近点燃的篝火 |
| `!reset` | 重置计时与受苦次数 |

## 编译说明 / Building with Hammer++ & Tools++

```powershell
vbsp++.exe -game "<GMod>\garrysmod" vmf\gm_miyazaki_way_home.vmf
vvis++.exe -fast -game "<GMod>\garrysmod" vmf\gm_miyazaki_way_home.bsp
vrad.exe -both -game "<GMod>\garrysmod" vmf\gm_miyazaki_way_home.bsp
bspzip.exe -addlist vmf\gm_miyazaki_way_home.bsp pack_list.txt addon\maps\gm_miyazaki_way_home.bsp
```

## 开源协议 / License

本项目代码、程序化构建脚本与原创配乐采用 [MIT License](LICENSE) 开源。
