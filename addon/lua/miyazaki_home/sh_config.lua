-- ============================================================================
-- 《宫崎英高回家的路》 V2 (gm_miyazaki_way_home) - Shared Configuration
-- ============================================================================

MWH = MWH or {}

MWH.Bonfires = {
    { id = 1, name = "起始庭院 · 灰烬篝火", pos = Vector(-256, 0, 0),    spawn = Vector(-340, 0, 20),    ang = Angle(0, 0, 0) },
    { id = 2, name = "毒沼泽中央 · 受苦孤岛", pos = Vector(1344, 128, -236), spawn = Vector(1344, 52, -216), ang = Angle(0, 90, 0) },
    { id = 3, name = "结晶回廊 · 月光阳台", pos = Vector(1168, 1344, 768), spawn = Vector(1132, 1292, 788), ang = Angle(0, 180, 0) },
}

MWH.Messages = {
    { pos = Vector(-140, 0, 2),       text = "前面有绝景！建议先抬头看看东北方山顶那栋发光的豪宅", good = 9999, bad = 12 },
    { pos = Vector(180, 140, 2),      text = "宫崎英高之家就在上面……但你得先绕整个毒沼泽一圈", good = 8848, bad = 77 },
    { pos = Vector(-64, 316, 2),      text = "不能从这一侧打开（经典箱庭，两小时后你会从对面笑出声）", good = 11451, bad = 4 },
    { pos = Vector(48, -108, 2),      text = "前面有强敌「大树守卫」，但是……其实你可以直接绕过去", good = 6666, bad = 23 },
    { pos = Vector(200, -456, 2),     text = "小心拐角！老贼的怜悯从来不包含盲区", good = 4396, bad = 111 },
    { pos = Vector(200, -960, 2),     text = "前方有老六，请做好受苦心理准备", good = 7200, bad = 45 },
    { pos = Vector(528, -1100, 2),    text = "前面有隐藏墙壁！（信我，打一下试试）", good = 1024, bad = 19198 },
    { pos = Vector(784, -1072, 2),    text = "前方才是真正的隐藏墙壁！请按 [E] 或挥拳击打", good = 9527, bad = 3 },
    { pos = Vector(1088, -640, -196), text = "前面有毒沼泽！别怕，落水也能沿着木坡或爬梯回来", good = 5555, bad = 18 },
    { pos = Vector(1096, -340, -206), text = "前方木板看起来很结实，相信它！", good = 114, bad = 1919 },
    { pos = Vector(1344, 210, -236),  text = "“我就是忍不住想做毒沼泽。” —— 宫崎英高", good = 99999, bad = 0 },
    { pos = Vector(2560, 320, 74),    text = "注意银骑士大弓！靠柱子掩护，看准间隔冲刺", good = 6480, bad = 19 },
    { pos = Vector(2380, 1344, 194),  text = "前面需要观察节奏！三道大锯摆锤没有你想的那么可怕", good = 3344, bad = 56 },
    { pos = Vector(1820, 1344, 224),  text = "小心巨石！快躲进左右两侧的蓝色凹槽里", good = 8080, bad = 15 },
    { pos = Vector(1024, 1236, 450),  text = "电梯踩上去会自动升降！中途往南看还有秘密", good = 7777, bad = 9 },
    { pos = Vector(1024, 1086, 610),  text = "小心宝箱！仔细看铁链方向……哦这里根本没画铁链", good = 6688, bad = 42 },
    { pos = Vector(860, 1344, 770),   text = "前面有隐形道路！跟着蓝白色晶尘走，相信光", good = 12345, bad = 2 },
    { pos = Vector(44, 1184, 770),    text = "前方就是宫崎英高之家了！穿越雾门，回家睡觉吧", good = 99999, bad = 1 },
}

-- Strict non-overlapping zone priority order
MWH.Zones = {
    { id = "house",    name = "宫崎英高之家 · 最终归宿",   test = function(p) return p.z >= 720 and p.x >= -660 and p.x < 132 and p.y >= 750 and p.y <= 1590 end },
    { id = "crystal",  name = "结晶天桥 · 隐形之路",       test = function(p) return p.z >= 720 and p.x >= 132 and p.x <= 1280 and p.y >= 1060 and p.y <= 1620 end },
    { id = "mimic",    name = "电梯暗室 · 宝箱怪藏身处",   test = function(p) return p.x >= 870 and p.x <= 1180 and p.y >= 860 and p.y <= 1264 and p.z >= 560 and p.z <= 810 end },
    { id = "elevator", name = "箱庭竖井 · 双重升降梯",     test = function(p) return p.x >= 620 and p.x <= 1160 and p.y >= 1200 and p.y <= 1480 and p.z >= 360 and p.z < 730 end },
    { id = "sens",     name = "塞恩古城 · 锯锤与巨石长廊", test = function(p) return p.x >= 1120 and p.x <= 2740 and p.y >= 1100 and p.y <= 1620 and p.z >= 140 end },
    { id = "buttress", name = "亚诺尔隆德 · 大弓屋顶",     test = function(p) return p.x >= 2380 and p.y >= 120 and p.y <= 1230 and p.z >= 0 end },
    { id = "shortcut", name = "高架回廊 · 通往起始铁门",   test = function(p) return p.z >= -40 and p.z < 200 and ((p.x >= 660 and p.x <= 860 and p.y >= 380 and p.y <= 1300) or (p.x >= -160 and p.x <= 720 and p.y >= 365 and p.y <= 575)) end },
    { id = "swamp",    name = "腐败毒沼泽 · 宫崎英高的最爱", test = function(p) return p.x >= 460 and p.x <= 2460 and p.y >= -600 and p.y <= 960 and p.z < -80 end },
    { id = "alley",    name = "老贼小巷 · 拐角与隐藏墙",   test = function(p) return p.y <= -384 and p.x >= 80 and p.x <= 1220 and p.z >= -210 end },
    { id = "spawn",    name = "起始庭院 · 灰烬边缘",       test = function(p) return p.x < 300 and p.y > -420 and p.y < 420 and p.z > -120 and p.z < 300 end },
}

MWH.DeathTaunts = {
    abyss    = { "您已摔入无尽深渊（经典重力杀，宫崎英高最强Boss）", "脚滑了吗？下次记得少按一下W", "重力：战绩 1 - 0，从不失手" },
    poison   = { "毒沼泽亲切地拥抱了你", "宫崎英高：我就是忍不住想做毒沼泽", "血条：我先下班了，你自己慢慢走" },
    arrow    = { "你被银骑士的大弓送回了篝火", "这把雨伞式大弓的物理击飞还满意吗？", "贴着柱子跑，别跟射手对狙" },
    boulder  = { "塞恩古城巨石：滴滴，借过一下！", "侧边凹槽白修了是吧？", "滚石疗法，专治各种不服" },
    pendulum = { "大锯摆锤：修剪一下您的发型", "差零点一秒就能过去，真可惜呢", "古城的钟摆从不怜悯赶路人" },
    mimic    = { "是宝箱怪！开盖即食，惊不惊喜？", "贪婪是原罪，尤其是电梯半路上的宝箱", "老贼的笑容逐渐放肆" },
    ambush   = { "拐角必有老六，诚不我欺", "下次转弯记得先探头看一眼", "恭喜达成成就：盲区初体验" },
    generic  = { "受苦是魂学的一部分", "菜，就多练", "不要放弃，骷髅！" },
}

MWH.Tracks = {
    { id = 1, name = "① 宫崎英高回家的路（原版魂系填词 · 默认）", path = "sound/miyazaki_home/bgm_miyazaki_365.wav", lyricsKey = "bgm_miyazaki_365", hasLyrics = true },
    { id = 2, name = "② 三百六十五里受苦路（开源免版权原创编曲）", path = "sound/miyazaki_home/bgm_365_journey.wav" },
    { id = 3, name = "③ 薪王下班路（魂系钢琴与教堂钟声）",         path = "sound/miyazaki_home/bgm_souls_piano.wav" },
    { id = 4, name = "④ 毒沼泽史诗 Boss 战（管风琴与战鼓）",       path = "sound/miyazaki_home/bgm_boss_epic.wav" },
    { id = 5, name = "⑤ 本地自定义音频 (custom_bgm.mp3/.wav/.ogg)", custom = true },
}
