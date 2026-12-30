-- ============================================================================
-- 《宫崎英高回家的路》 - Client Souls HUD, Banners, Soapstone UI & Lyrics Ribbon
-- Shared contract (loaded before client modules):
--   MWH.Bonfires, MWH.Messages
--   MWH.GetCurrentLyric() -> curLine, nextLine (provided by cl_bgm.lua)
--   Net messages: MWH_Banner, MWH_State, MWH_Message
-- ============================================================================

if not CLIENT then return end
if game.GetMap() ~= "gm_miyazaki_way_home" then return end

MWH = MWH or {}

surface.CreateFont("MWH_TitleBig",  { font = "SimSun",          size = 56, weight = 700, antialias = true })
surface.CreateFont("MWH_TitleSub",  { font = "Microsoft YaHei", size = 22, weight = 500, antialias = true })
surface.CreateFont("MWH_HUD",       { font = "Microsoft YaHei", size = 18, weight = 600, antialias = true })
surface.CreateFont("MWH_Small",     { font = "Microsoft YaHei", size = 14, weight = 500, antialias = true })
surface.CreateFont("MWH_Lyric",     { font = "SimSun",          size = 28, weight = 700, antialias = true })
surface.CreateFont("MWH_LyricNext", { font = "Microsoft YaHei", size = 15, weight = 500, antialias = true })

local STATE = {
    deaths = 0,
    elapsed = 0,
    poison = 0,
    zone = "起始庭院 · 灰烬边缘",
    bonfire = 1,
    peaceful = false,
    shortcut = false,
}
local BANNER = { active = false, btype = "info", title = "", subtitle = "", start = 0, dur = 4.2 }
local MSG_UI = { active = false, text = "", good = 0, bad = 0, untilT = 0 }

local POS_RADIO          = Vector(-320, -140, 36)
local POS_BTN_PEACEFUL   = Vector(-220, 1020, 774)
local POS_BTN_BGM        = Vector(-268, 1020, 774)
local POS_BTN_RESET      = Vector(-316, 1020, 774)
local POS_SHORTCUT_LEVER = Vector(-142, 422, 0)
local POS_MIMIC_CHEST    = Vector(1024, 1024, 608)
local POS_REAL_WALL      = Vector(784, -1040, 0)

net.Receive("MWH_Banner", function()
    BANNER.btype = net.ReadString()
    BANNER.title = net.ReadString()
    BANNER.subtitle = net.ReadString()
    BANNER.start = CurTime()
    BANNER.dur = (BANNER.btype == "victory" and 7.0) or (BANNER.btype == "died" and 4.5) or 3.8
    BANNER.active = true
end)

net.Receive("MWH_State", function()
    STATE.deaths = net.ReadInt(16)
    STATE.elapsed = net.ReadFloat()
    STATE.poison = net.ReadInt(8)
    STATE.zone = net.ReadString()
    STATE.bonfire = net.ReadInt(8)
    STATE.peaceful = net.ReadBool()
    STATE.shortcut = net.ReadBool()
end)

net.Receive("MWH_Message", function()
    MSG_UI.text = net.ReadString()
    MSG_UI.good = net.ReadInt(32)
    MSG_UI.bad = net.ReadInt(32)
    MSG_UI.untilT = CurTime() + 4.8
    MSG_UI.active = true
end)

local function GetInteractHint(lpPos)
    for _, bf in ipairs(MWH.Bonfires or {}) do
        if lpPos:DistToSqr(bf.pos) < 110 * 110 then
            return "[E] 点燃 / 休息于赐福篝火"
        end
    end
    if lpPos:DistToSqr(POS_RADIO) < 96 * 96 then return "[E] 打开 BGM 点歌台" end
    if lpPos:DistToSqr(POS_BTN_PEACEFUL) < 75 * 75 then return "[E] 切换和平模式" end
    if lpPos:DistToSqr(POS_BTN_BGM) < 75 * 75 then return "[E] 打开 BGM 点歌台" end
    if lpPos:DistToSqr(POS_BTN_RESET) < 75 * 75 then return "[E] 重置受苦计时" end
    if lpPos:DistToSqr(POS_SHORTCUT_LEVER) < 120 * 120 and not STATE.shortcut then return "[E] 开启通往起始庭院的捷径铁门" end
    if lpPos:DistToSqr(POS_MIMIC_CHEST) < 110 * 110 then return "[E] 打开宝箱（真的要开吗？）" end
    if lpPos:DistToSqr(POS_REAL_WALL) < 120 * 120 then return "[E] 触碰可疑墙壁" end
    for _, msg in ipairs(MWH.Messages or {}) do
        if lpPos:DistToSqr(msg.pos) < 92 * 92 then
            return "[E] 阅读地上建言"
        end
    end
    return nil
end

hook.Add("HUDPaint", "MWH_DrawHUD", function()
    local drawhud = GetConVar("cl_drawhud")
    if drawhud and not drawhud:GetBool() then return end

    local sw, sh = ScrW(), ScrH()
    local mins = math.floor(STATE.elapsed / 60)
    local secs = math.floor(STATE.elapsed % 60)

    -- Top-left Souls status card
    draw.RoundedBox(6, 18, 18, 340, 98, Color(14, 12, 18, 200))
    surface.SetDrawColor(214, 174, 86, 170)
    surface.DrawOutlinedRect(18, 18, 340, 98, 1)
    draw.SimpleText(STATE.zone, "MWH_HUD", 30, 26, Color(255, 228, 152))
    draw.SimpleText(string.format("受苦次数：%d    计时：%02d:%02d", STATE.deaths, mins, secs), "MWH_Small", 30, 54, Color(235, 230, 220))
    draw.SimpleText(string.format("篝火 #%d  |  %s  |  %s", STATE.bonfire, STATE.peaceful and "和平模式" or "受苦模式", STATE.shortcut and "捷径已开" or "铁门锁闭"), "MWH_Small", 30, 74, Color(195, 186, 162))
    draw.SimpleText("[M] 点歌台   [L] 歌词开关   [E] 交互", "MWH_Small", 30, 92, Color(155, 182, 210))

    -- Bottom-center [E] interact hint
    local lp = LocalPlayer()
    local hasHint = false
    if IsValid(lp) and lp:Alive() then
        local hint = GetInteractHint(lp:GetPos())
        if hint then
            hasHint = true
            draw.RoundedBox(5, sw * 0.5 - 150, sh - 86, 300, 32, Color(14, 12, 18, 210))
            surface.SetDrawColor(214, 174, 86, 180)
            surface.DrawOutlinedRect(sw * 0.5 - 150, sh - 86, 300, 32, 1)
            draw.SimpleText(hint, "MWH_Small", sw * 0.5, sh - 70, Color(255, 234, 176), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- Optional synchronized Souls-styled lyrics ribbon (auto-offsets above interact hint / poison / soapstone)
    local msgShowing = MSG_UI.active and CurTime() < MSG_UI.untilT
    local curLine, nxtLine = nil, nil
    if MWH.GetCurrentLyric then
        curLine, nxtLine = MWH.GetCurrentLyric()
    end
    if curLine then
        local ly = sh - 72
        if msgShowing then
            ly = sh - 306
        elseif STATE.poison > 0 then
            ly = sh - 228
        elseif hasHint then
            ly = sh - 156
        end
        local lw = 560
        surface.SetFont("MWH_Lyric")
        local curW = surface.GetTextSize(curLine)
        if curW + 64 > lw then
            lw = curW + 64
        end
        if nxtLine then
            surface.SetFont("MWH_LyricNext")
            local nxtW = surface.GetTextSize(nxtLine)
            if nxtW + 64 > lw then
                lw = nxtW + 64
            end
        end
        local lh = nxtLine and 64 or 42
        local lx = (sw - lw) * 0.5
        draw.RoundedBox(6, lx, ly, lw, lh, Color(12, 10, 14, 168))
        surface.SetDrawColor(214, 174, 86, 120)
        surface.DrawRect(lx + 40, ly + 1, lw - 80, 1)
        surface.DrawRect(lx + 40, ly + lh - 2, lw - 80, 1)
        draw.SimpleText(curLine, "MWH_Lyric", sw * 0.5 + 1, ly + 21, Color(0, 0, 0, 215), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(curLine, "MWH_Lyric", sw * 0.5, ly + 20, Color(255, 228, 148, 250), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if nxtLine then
            draw.SimpleText(nxtLine, "MWH_LyricNext", sw * 0.5, ly + 46, Color(224, 214, 192, 178), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end

    -- Poison buildup bar
    if STATE.poison > 0 then
        local bw, bh = 360, 18
        local bx, by = (sw - bw) * 0.5, sh - 135
        draw.RoundedBox(4, bx - 4, by - 24, bw + 8, bh + 32, Color(14, 18, 14, 210))
        draw.SimpleText("TOXIC / 毒沼泽腐败值", "MWH_Small", sw * 0.5, by - 20, Color(148, 255, 118), TEXT_ALIGN_CENTER)
        surface.SetDrawColor(45, 70, 42, 220)
        surface.DrawRect(bx, by, bw, bh)
        surface.SetDrawColor(102, 235, 76, 255)
        surface.DrawRect(bx, by, bw * (STATE.poison / 100), bh)
        surface.SetDrawColor(180, 255, 150, 220)
        surface.DrawOutlinedRect(bx, by, bw, bh, 1)
    end

    -- Soapstone reading box
    if msgShowing then
        local mw, mh = 600, 112
        local mx, my = (sw - mw) * 0.5, sh - 230
        draw.RoundedBox(6, mx, my, mw, mh, Color(16, 12, 10, 235))
        surface.SetDrawColor(235, 148, 46, 235)
        surface.DrawOutlinedRect(mx, my, mw, mh, 2)
        draw.SimpleText("「" .. MSG_UI.text .. "」", "MWH_HUD", sw * 0.5, my + 30, Color(255, 236, 186), TEXT_ALIGN_CENTER)
        draw.SimpleText(string.format("好评 %d    ·    差评 %d    （经典魂学建言）", MSG_UI.good, MSG_UI.bad), "MWH_Small", sw * 0.5, my + 72, Color(255, 168, 72), TEXT_ALIGN_CENTER)
    end

    -- Cinematic Souls banners (area, died, bonfire, shortcut, victory, info)
    if BANNER.active then
        local t = CurTime() - BANNER.start
        if t >= BANNER.dur then
            BANNER.active = false
        else
            local a = 1.0
            if t < 0.45 then
                a = t / 0.45
            elseif t > BANNER.dur - 0.7 then
                a = (BANNER.dur - t) / 0.7
            end
            a = math.Clamp(a, 0, 1)

            local bandH = (BANNER.btype == "died" or BANNER.btype == "victory") and 164 or 124
            local by = sh * 0.40 - bandH * 0.5
            surface.SetDrawColor(0, 0, 0, math.floor(215 * a))
            surface.DrawRect(0, by, sw, bandH)

            local colTitle = Color(246, 214, 132, math.floor(255 * a))
            local colRule = Color(214, 174, 82, math.floor(220 * a))
            if BANNER.btype == "died" then
                colTitle = Color(218, 40, 36, math.floor(255 * a))
                colRule = Color(180, 32, 28, math.floor(220 * a))
            elseif BANNER.btype == "bonfire" or BANNER.btype == "victory" then
                colTitle = Color(255, 224, 108, math.floor(255 * a))
            elseif BANNER.btype == "shortcut" then
                colTitle = Color(148, 232, 255, math.floor(255 * a))
                colRule = Color(110, 200, 240, math.floor(220 * a))
            end

            surface.SetDrawColor(colRule)
            surface.DrawRect(sw * 0.2, by + bandH * 0.58, sw * 0.6, 2)
            draw.SimpleText(BANNER.title, "MWH_TitleBig", sw * 0.5, by + bandH * 0.31, colTitle, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(BANNER.subtitle, "MWH_TitleSub", sw * 0.5, by + bandH * 0.77, Color(235, 228, 214, math.floor(255 * a)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end)
