-- ============================================================================
-- 《宫崎英高回家的路》 - Client BGM Jukebox & Synchronized Lyrics Controller
-- Shared contract (loaded before client modules):
--   MWH.Tracks                  -> array of { id, name, path, lyricsKey?, custom? }
--   MWH.GetLyricAt(key, posSec) -> curLine, nextLine
--   Net messages: MWH_OpenBGM, MWH_ToggleLyrics, MWH_Control
-- ============================================================================

if not CLIENT then return end
if game.GetMap() ~= "gm_miyazaki_way_home" then return end

MWH = MWH or {}

local BGM_CHAN = nil
local BGM_VOL = math.Clamp(tonumber(cookie.GetString("mwh_bgm_vol", "0.42")) or 0.42, 0, 1)
local BGM_TRACK = tonumber(cookie.GetString("mwh_bgm_track_v2", "1")) or 1
local LYRICS_ON = (cookie.GetString("mwh_lyrics_on_v2", "0") == "1")
local BGM_PAUSED = false
local BGM_IS_URL = false
local BGM_REQUEST_ID = 0
local BGM_FRAME = nil
local BGM_LRC_BTN = nil

local function GetTrackById(idx)
    local tracks = MWH.Tracks or {}
    if tracks[idx] and tracks[idx].id == idx then
        return tracks[idx]
    end
    for _, tr in ipairs(tracks) do
        if tr.id == idx then
            return tr
        end
    end
    return tracks[idx]
end

local function GetLyricsButtonText()
    return LYRICS_ON and "同步歌词：已开启  [点击或按 L 切换]" or "同步歌词：已关闭  [点击或按 L 切换]"
end

function MWH.FindCustomBGM()
    for _, ext in ipairs({ "mp3", "wav", "ogg" }) do
        local p = "sound/miyazaki_home/custom_bgm." .. ext
        if file.Exists(p, "GAME") then
            return p
        end
    end
    return nil
end

function MWH.StopBGM()
    BGM_REQUEST_ID = BGM_REQUEST_ID + 1
    if IsValid(BGM_CHAN) then
        BGM_CHAN:Stop()
    end
    BGM_CHAN = nil
    BGM_IS_URL = false
end

function MWH.GetCurrentLyric()
    if not LYRICS_ON or BGM_PAUSED or BGM_IS_URL or not IsValid(BGM_CHAN) then
        return nil, nil
    end
    local tr = GetTrackById(BGM_TRACK)
    if not tr or not tr.lyricsKey or not MWH.GetLyricAt then
        return nil, nil
    end
    local len = BGM_CHAN:GetLength()
    local pos = BGM_CHAN:GetTime() or 0
    if len and len > 1 then
        pos = pos % len
    end
    return MWH.GetLyricAt(tr.lyricsKey, pos)
end

function MWH.ToggleLyrics()
    LYRICS_ON = not LYRICS_ON
    cookie.Set("mwh_lyrics_on_v2", LYRICS_ON and "1" or "0")
    if IsValid(BGM_LRC_BTN) then
        BGM_LRC_BTN:SetText(GetLyricsButtonText())
    end
    chat.AddText(
        Color(246, 214, 132), "[同步歌词] ",
        Color(240, 240, 240), LYRICS_ON and "已开启（按 [L] 随时关闭）" or "已关闭（按 [L] 随时开启）"
    )
end

function MWH.PlayBGMTrack(idx, silent)
    local tr = GetTrackById(idx)
    if not tr then return end

    BGM_TRACK = tr.id
    BGM_PAUSED = false
    cookie.Set("mwh_bgm_track_v2", tostring(tr.id))
    MWH.StopBGM()

    local path = tr.custom and MWH.FindCustomBGM() or tr.path
    if not path or not file.Exists(path, "GAME") then
        if not silent then
            chat.AddText(
                Color(255, 190, 90), "[宫崎英高回家的路] ",
                Color(240, 240, 240),
                "未检测到本地 custom_bgm.mp3/.wav/.ogg！可运行仓库中的 scripts/import_bgm.ps1 一键导入 B 站原版 BGM（开源合规不内嵌版权音频）。"
            )
        end
        return
    end

    local reqId = BGM_REQUEST_ID
    sound.PlayFile(path, "noplay", function(chan, _, errName)
        if not IsValid(chan) then
            if not silent then
                chat.AddText(Color(255, 120, 90), "[BGM 播放失败] ", tostring(errName))
            end
            return
        end
        if reqId ~= BGM_REQUEST_ID then
            chan:Stop()
            return
        end
        BGM_CHAN = chan
        BGM_IS_URL = false
        chan:EnableLooping(true)
        chan:SetVolume(BGM_VOL)
        chan:Play()
    end)
end

function MWH.PlayBGMUrl(url)
    url = string.Trim(url or "")
    if url == "" then return end

    MWH.StopBGM()
    BGM_PAUSED = false
    BGM_IS_URL = true

    local reqId = BGM_REQUEST_ID
    sound.PlayURL(url, "noplay", function(chan, _, errName)
        if not IsValid(chan) then
            if reqId == BGM_REQUEST_ID then
                BGM_IS_URL = false
            end
            chat.AddText(Color(255, 120, 90), "[网络音频失败] ", tostring(errName))
            return
        end
        if reqId ~= BGM_REQUEST_ID then
            chan:Stop()
            return
        end
        BGM_CHAN = chan
        BGM_IS_URL = true
        chan:SetVolume(BGM_VOL)
        chan:Play()
        chat.AddText(Color(150, 235, 140), "[BGM] ", Color(240, 240, 240), "已开始播放网络音频！")
    end)
end

function MWH.OpenBGMMenu()
    if IsValid(BGM_FRAME) then
        BGM_FRAME:Close()
        return
    end

    local fr = vgui.Create("DFrame")
    BGM_FRAME = fr
    fr:SetSize(520, 510)
    fr:Center()
    fr:SetTitle("《宫崎英高回家的路》点歌台 & 地图控制  [M]")
    fr:MakePopup()
    fr.OnClose = function()
        BGM_LRC_BTN = nil
    end
    fr.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(20, 18, 24, 244))
        surface.SetDrawColor(214, 174, 86, 220)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
    end

    local y = 38
    for _, tr in ipairs(MWH.Tracks or {}) do
        local btn = vgui.Create("DButton", fr)
        btn:SetPos(20, y)
        btn:SetSize(480, 34)
        local label = tr.name
        if tr.custom then
            label = MWH.FindCustomBGM() and (tr.name .. " [已就绪]") or (tr.name .. " [待导入]")
        end
        btn:SetText(label)
        btn:SetFont("MWH_Small")
        btn:SetTextColor(Color(255, 240, 200))
        btn.Paint = function(s, w, h)
            local sel = (BGM_TRACK == tr.id and not BGM_PAUSED and not BGM_IS_URL)
            local col = sel and Color(118, 82, 28, 240) or (s:IsHovered() and Color(64, 54, 42, 240) or Color(38, 34, 40, 240))
            draw.RoundedBox(5, 0, 0, w, h, col)
            surface.SetDrawColor(sel and Color(255, 212, 102) or Color(120, 98, 60))
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end
        btn.DoClick = function()
            MWH.PlayBGMTrack(tr.id, false)
        end
        y = y + 40
    end

    local lrcBtn = vgui.Create("DButton", fr)
    BGM_LRC_BTN = lrcBtn
    lrcBtn:SetPos(20, y + 4)
    lrcBtn:SetSize(480, 32)
    lrcBtn:SetText(GetLyricsButtonText())
    lrcBtn:SetFont("MWH_Small")
    lrcBtn:SetTextColor(Color(255, 232, 158))
    lrcBtn.Paint = function(s, w, h)
        local col = LYRICS_ON
            and (s:IsHovered() and Color(96, 72, 32, 240) or Color(72, 54, 26, 240))
            or (s:IsHovered() and Color(58, 50, 44, 240) or Color(38, 34, 40, 240))
        draw.RoundedBox(5, 0, 0, w, h, col)
        surface.SetDrawColor(LYRICS_ON and Color(235, 196, 98, 210) or Color(120, 98, 60, 190))
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end
    lrcBtn.DoClick = function()
        MWH.ToggleLyrics()
    end
    y = y + 42

    local volSlider = vgui.Create("DNumSlider", fr)
    volSlider:SetPos(20, y + 4)
    volSlider:SetSize(480, 28)
    volSlider:SetText("BGM 音量")
    volSlider:SetMin(0)
    volSlider:SetMax(1)
    volSlider:SetDecimals(2)
    volSlider:SetValue(BGM_VOL)
    volSlider.OnValueChanged = function(_, val)
        BGM_VOL = math.Clamp(tonumber(val) or 0, 0, 1)
        cookie.Set("mwh_bgm_vol", tostring(BGM_VOL))
        if IsValid(BGM_CHAN) then
            BGM_CHAN:SetVolume(BGM_VOL)
        end
    end
    y = y + 42

    local urlEntry = vgui.Create("DTextEntry", fr)
    urlEntry:SetPos(20, y)
    urlEntry:SetSize(360, 28)
    urlEntry:SetPlaceholderText("粘贴 MP3/OGG 直链 URL 进行流式播放...")
    local urlBtn = vgui.Create("DButton", fr)
    urlBtn:SetPos(388, y)
    urlBtn:SetSize(112, 28)
    urlBtn:SetText("播放 URL")
    urlBtn.DoClick = function()
        MWH.PlayBGMUrl(urlEntry:GetValue())
    end
    y = y + 38

    local pBtn = vgui.Create("DButton", fr)
    pBtn:SetPos(20, y)
    pBtn:SetSize(234, 32)
    pBtn:SetText("暂停 / 恢复 BGM")
    pBtn.DoClick = function()
        if not IsValid(BGM_CHAN) then
            MWH.PlayBGMTrack(BGM_TRACK, false)
            return
        end
        if BGM_PAUSED then
            BGM_CHAN:Play()
            BGM_PAUSED = false
        else
            BGM_CHAN:Pause()
            BGM_PAUSED = true
        end
    end
    local sBtn = vgui.Create("DButton", fr)
    sBtn:SetPos(266, y)
    sBtn:SetSize(234, 32)
    sBtn:SetText("静音停止")
    sBtn.DoClick = function()
        MWH.StopBGM()
        BGM_PAUSED = true
    end
    y = y + 44

    local peaceBtn = vgui.Create("DButton", fr)
    peaceBtn:SetPos(20, y)
    peaceBtn:SetSize(154, 34)
    peaceBtn:SetText("切换和平模式")
    peaceBtn.DoClick = function()
        net.Start("MWH_Control")
        net.WriteString("peaceful")
        net.SendToServer()
    end
    local cpBtn = vgui.Create("DButton", fr)
    cpBtn:SetPos(183, y)
    cpBtn:SetSize(154, 34)
    cpBtn:SetText("回最近篝火")
    cpBtn.DoClick = function()
        net.Start("MWH_Control")
        net.WriteString("checkpoint")
        net.SendToServer()
    end
    local rstBtn = vgui.Create("DButton", fr)
    rstBtn:SetPos(346, y)
    rstBtn:SetSize(154, 34)
    rstBtn:SetText("重置受苦计时")
    rstBtn.DoClick = function()
        net.Start("MWH_Control")
        net.WriteString("reset")
        net.SendToServer()
    end
end

-- Auto-start Track 1 (or saved track; falls back to Track 1 if Track 5 lacks custom file)
hook.Add("InitPostEntity", "MWH_ClientStart", function()
    timer.Simple(2.0, function()
        if BGM_TRACK == 5 and not MWH.FindCustomBGM() then
            MWH.PlayBGMTrack(1, true)
        elseif not GetTrackById(BGM_TRACK) then
            MWH.PlayBGMTrack(1, true)
        else
            MWH.PlayBGMTrack(BGM_TRACK, true)
        end
    end)
end)

local M_WAS_DOWN, L_WAS_DOWN = false, false
hook.Add("Think", "MWH_ClientKeys", function()
    if gui.IsGameUIVisible() or vgui.GetKeyboardFocus() then return end

    local mDown = input.IsKeyDown(KEY_M)
    if mDown and not M_WAS_DOWN then
        MWH.OpenBGMMenu()
    end
    M_WAS_DOWN = mDown

    local lDown = input.IsKeyDown(KEY_L)
    if lDown and not L_WAS_DOWN then
        MWH.ToggleLyrics()
    end
    L_WAS_DOWN = lDown
end)

net.Receive("MWH_OpenBGM", MWH.OpenBGMMenu)
net.Receive("MWH_ToggleLyrics", MWH.ToggleLyrics)
