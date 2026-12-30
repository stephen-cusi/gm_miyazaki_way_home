《宫崎英高回家的路》 V2.1 (gm_miyazaki_way_home)
=============================================

启动方式：
1. 打开 Garry's Mod -> 开始新游戏 -> Sandbox -> 选择地图 gm_miyazaki_way_home
2. 或按 `~` 打开控制台输入：map gm_miyazaki_way_home

操作与指令：
- [M] / !bgm        打开 BGM 点歌台与地图控制面板（默认播放原版魂系填词版《三百六十五里路》）
- [L] / !lyrics     开启 / 关闭屏幕下方同步歌词显示（默认关闭，切换后自动保存偏好）
- [E]               点燃篝火 / 阅读地上建言 / 开隐藏墙 / 开宝箱 / 乘电梯 / 交互点歌机 / 操作书房控制台
- !peaceful         切换和平建造模式（暂停毒池、大弓、锯锤、巨石）
- !checkpoint       传送回最近点燃的篝火
- !reset            重置计时与受苦次数并回到起点

模块化 Lua 目录结构：
- lua/autorun/gm_miyazaki_way_home.lua    入口加载器
- lua/miyazaki_home/sh_config.lua         篝火、建言、区域、死亡吐槽、曲目列表
- lua/miyazaki_home/sh_lyrics.lua         同步歌词时间轴与查询函数
- lua/miyazaki_home/sv_player.lua         玩家状态、存档、横幅、聊天指令与网络注册
- lua/miyazaki_home/sv_traps.lua          全部动态机关、交互、电梯、捷径与胜利判定
- lua/miyazaki_home/cl_bgm.lua            音频播放器、点歌台 UI、[M]/[L] 快捷键
- lua/miyazaki_home/cl_hud.lua            魂系 HUD、同步歌词条、建言框、过场横幅
- lua/miyazaki_home/cl_worldfx.lua        3D2D 橙色建言标记、赐福指引微光与隐形桥晶尘
