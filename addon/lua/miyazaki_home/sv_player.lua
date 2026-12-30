-- ============================================================================
-- 《宫崎英高回家的路》 V2 (gm_miyazaki_way_home) - Server Player & Networking
-- ============================================================================

MWH = MWH or {}

util.AddNetworkString("MWH_Banner")
util.AddNetworkString("MWH_State")
util.AddNetworkString("MWH_Message")
util.AddNetworkString("MWH_OpenBGM")
util.AddNetworkString("MWH_ToggleLyrics")
util.AddNetworkString("MWH_Control")

MWH.Peaceful = false
MWH.ShortcutOpen = false
MWH.OnTogglePeaceful = MWH.OnTogglePeaceful or function() end

function MWH.SendBanner(ply, btype, title, subtitle)
    net.Start("MWH_Banner")
    net.WriteString(btype or "info")
    net.WriteString(title or "")
    net.WriteString(subtitle or "")
    if IsValid(ply) then
        net.Send(ply)
    else
        net.Broadcast()
    end
end

function MWH.SendState(ply)
    if not IsValid(ply) then return end
    net.Start("MWH_State")
    net.WriteInt(ply.MWH_Deaths or 0, 16)
    net.WriteFloat(CurTime() - (ply.MWH_StartTime or CurTime()))
    net.WriteInt(math.Clamp(math.floor(ply.MWH_Poison or 0), 0, 100), 8)
    net.WriteString(ply.MWH_ZoneName or "起始庭院 · 灰烬边缘")
    net.WriteInt(ply.MWH_Bonfire or 1, 8)
    net.WriteBool(MWH.Peaceful)
    net.WriteBool(MWH.ShortcutOpen)
    net.Send(ply)
end

function MWH.PlaySFX(ply, filename)
    if IsValid(ply) then
        ply:SendLua('surface.PlaySound("miyazaki_home/' .. filename .. '")')
    else
        for _, p in ipairs(player.GetAll()) do
            p:SendLua('surface.PlaySound("miyazaki_home/' .. filename .. '")')
        end
    end
end

function MWH.InitPlayer(ply)
    ply.MWH_Deaths = ply.MWH_Deaths or 0
    ply.MWH_StartTime = ply.MWH_StartTime or CurTime()
    ply.MWH_Bonfire = ply.MWH_Bonfire or 1
    ply.MWH_Poison = 0
    ply.MWH_ZoneId = ""
    ply.MWH_ZoneName = MWH.Bonfires[1].name
    ply.MWH_DeathCause = "generic"
    ply.MWH_VisitedZones = ply.MWH_VisitedZones or {}
    ply.MWH_AmbushDone = ply.MWH_AmbushDone or false
    ply.MWH_VictoryDone = ply.MWH_VictoryDone or false
    ply.MWH_MimicSurvived = ply.MWH_MimicSurvived or false
end

function MWH.ResetRun(ply)
    if not IsValid(ply) then return end
    MWH.InitPlayer(ply)
    ply.MWH_Deaths = 0
    ply.MWH_StartTime = CurTime()
    ply.MWH_Bonfire = 1
    ply.MWH_Poison = 0
    ply.MWH_AmbushDone = false
    ply.MWH_VictoryDone = false
    ply.MWH_ZoneId = ""
    ply.MWH_DeathCause = "generic"
    ply:SetHealth(ply:GetMaxHealth())
    ply:SetPos(MWH.Bonfires[1].spawn)
    ply:SetEyeAngles(MWH.Bonfires[1].ang)
    ply:SetLocalVelocity(Vector(0, 0, 0))
    MWH.SendBanner(ply, "info", "RUN RESET · 重新受苦", "计时与死亡次数已归零，祝您回家顺利")
    MWH.SendState(ply)
end

function MWH.TogglePeaceful()
    MWH.Peaceful = not MWH.Peaceful
    if MWH.Peaceful then
        if MWH.OnTogglePeaceful then
            MWH.OnTogglePeaceful()
        end
        for _, p in ipairs(player.GetAll()) do
            p.MWH_Poison = 0
            p:SetWalkSpeed(200)
            p:SetRunSpeed(400)
        end
        MWH.SendBanner(nil, "info", "PEACEFUL MODE · 和平建造模式已开启", "毒池、大弓、锯锤、巨石已全部暂停，请放心搭建")
    else
        MWH.SendBanner(nil, "info", "SOULS MODE · 受苦模式已恢复", "宫崎英高的陷阱重新运转！")
    end
    for _, p in ipairs(player.GetAll()) do
        MWH.SendState(p)
    end
end

hook.Add("PlayerInitialSpawn", "MWH_InitialSpawn", function(ply)
    MWH.InitPlayer(ply)
    timer.Simple(2.5, function()
        if IsValid(ply) then
            MWH.SendBanner(ply, "area", "宫崎英高回家的路", "跟随金色赐福微光前进 · [M] 点歌台 · [E] 交互")
            MWH.SendState(ply)
        end
    end)
end)

hook.Add("PlayerSpawn", "MWH_PlayerSpawn", function(ply)
    MWH.InitPlayer(ply)
    local bf = MWH.Bonfires[ply.MWH_Bonfire or 1] or MWH.Bonfires[1]
    timer.Simple(0.05, function()
        if IsValid(ply) and ply:Alive() then
            ply:SetPos(bf.spawn + Vector(math.random(-14, 14), math.random(-14, 14), 0))
            ply:SetEyeAngles(bf.ang)
            ply:SetWalkSpeed(200)
            ply:SetRunSpeed(400)
            ply.MWH_Poison = 0
            ply.MWH_DeathCause = "generic"
        end
    end)
end)

hook.Add("PlayerDeath", "MWH_PlayerDeath", function(ply)
    MWH.InitPlayer(ply)
    ply.MWH_Deaths = (ply.MWH_Deaths or 0) + 1
    local cause = ply.MWH_DeathCause or "generic"
    if ply:GetPos().z < -420 then cause = "abyss" end
    local list = MWH.DeathTaunts[cause] or MWH.DeathTaunts.generic
    MWH.PlaySFX(ply, "sfx_you_died.wav")
    MWH.SendBanner(ply, "died", "YOU DIED · 菜", list[math.random(1, #list)])
    MWH.SendState(ply)
end)

hook.Add("PlayerSay", "MWH_ChatCommands", function(ply, text)
    local low = string.Trim(string.lower(text))
    if low == "!bgm" or low == "/bgm" then
        net.Start("MWH_OpenBGM")
        net.Send(ply)
        return ""
    elseif low == "!lyrics" or low == "/lyrics" or low == "!lrc" then
        net.Start("MWH_ToggleLyrics")
        net.Send(ply)
        return ""
    elseif low == "!reset" or low == "/reset" then
        MWH.ResetRun(ply)
        return ""
    elseif low == "!peaceful" or low == "/peaceful" then
        MWH.TogglePeaceful()
        return ""
    elseif low == "!checkpoint" or low == "/checkpoint" then
        local bf = MWH.Bonfires[ply.MWH_Bonfire or 1] or MWH.Bonfires[1]
        ply:SetPos(bf.spawn)
        ply:SetEyeAngles(bf.ang)
        ply:SetLocalVelocity(Vector(0, 0, 0))
        MWH.SendBanner(ply, "info", "已返回赐福篝火", bf.name)
        return ""
    end
end)

net.Receive("MWH_Control", function(_, ply)
    if not IsValid(ply) then return end
    local cmd = net.ReadString()
    if cmd == "reset" then
        MWH.ResetRun(ply)
    elseif cmd == "peaceful" then
        MWH.TogglePeaceful()
    elseif cmd == "checkpoint" then
        local bf = MWH.Bonfires[ply.MWH_Bonfire or 1] or MWH.Bonfires[1]
        ply:SetPos(bf.spawn)
        ply:SetEyeAngles(bf.ang)
        ply:SetLocalVelocity(Vector(0, 0, 0))
    end
end)
