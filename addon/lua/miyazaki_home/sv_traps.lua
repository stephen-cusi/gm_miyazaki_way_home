-- ============================================================================
-- 《宫崎英高回家的路》 V2 (gm_miyazaki_way_home) - Server Traps & Map Mechanics
-- ============================================================================

MWH = MWH or {}

local ILLUSORY_OPEN = false
local FRONT_DOOR_OPEN = false
local FRONT_DOOR_BUSY = false
local TRAP_PLANK_BROKEN = false
local TRAP_PLANK_ARMED = false
local ELEV_MAIN_UP = false
local ELEV_MAIN_BUSY = false
local ELEV_SC_DOWN = false
local ELEV_SC_BUSY = false
local ELEV_MAIN_CD = 0
local ELEV_SC_CD = 0
local MIMIC_COOLDOWN = 0

local PENDULUMS = {}
local ACTIVE_ARROWS = {}
local ACTIVE_BOULDERS = {}
local NEXT_ARROW = 0
local NEXT_ARROW_SIDE = 1
local NEXT_BOULDER = 0
local NEXT_STATE_SYNC = 0

local function SpawnPendulums()
    for _, ent in ipairs(PENDULUMS) do
        if IsValid(ent.MWH_Blade) then ent.MWH_Blade:Remove() end
        if IsValid(ent) then ent:Remove() end
    end
    PENDULUMS = {}
    local xs = { 2320, 2176, 2032 }
    for i, x in ipairs(xs) do
        local rod = ents.Create("prop_dynamic")
        if IsValid(rod) then
            rod:SetModel("models/props_c17/signpole001.mdl")
            rod:SetPos(Vector(x, 1344, 300))
            rod:SetAngles(Angle(0, 0, 0))
            rod:SetModelScale(1.75, 0)
            rod:SetColor(Color(115, 118, 128))
            rod:SetSolid(SOLID_NONE)
            rod:Spawn()
            rod.MWH_BaseX = x
            rod.MWH_Phase = (i - 1) * 2.1
            rod.MWH_Pivot = Vector(x, 1344, 396)
            rod.MWH_Length = 158

            -- Spinning Ravenholm steel sawblade at bottom of pendulum!
            local blade = ents.Create("prop_dynamic")
            if IsValid(blade) then
                blade:SetModel("models/props_junk/sawblade001a.mdl")
                blade:SetPos(Vector(x, 1344, 238))
                blade:SetAngles(Angle(90, 90, 0))
                blade:SetColor(Color(215, 220, 232))
                blade:SetSolid(SOLID_NONE)
                blade:Spawn()
                blade:SetModelScale(1.95, 0)
                rod.MWH_Blade = blade
            end
            table.insert(PENDULUMS, rod)
        end
    end
end

local function ClearDynamicHazards()
    for _, a in ipairs(ACTIVE_ARROWS) do if IsValid(a) then a:Remove() end end
    for _, b in ipairs(ACTIVE_BOULDERS) do if IsValid(b) then b:Remove() end end
    ACTIVE_ARROWS = {}
    ACTIVE_BOULDERS = {}
end

MWH.OnTogglePeaceful = ClearDynamicHazards

local function OpenIllusoryWall()
    if ILLUSORY_OPEN then return end
    ILLUSORY_OPEN = true
    local wall = ents.FindByName("wall_illusory_real")[1]
    if IsValid(wall) then
        wall:Fire("Unlock", "", 0)
        wall:Fire("Open", "", 0)
    end
    MWH.PlaySFX(nil, "sfx_bonfire_lit.wav")
    MWH.SendBanner(nil, "shortcut", "HIDDEN WALL OPENED · 发现真隐藏墙壁", "老贼的神秘收藏室已开启！快进去欣赏藏画")
end

local function OpenShortcutGate()
    if MWH.ShortcutOpen then return end
    MWH.ShortcutOpen = true
    local gate = ents.FindByName("door_shortcut_gate")[1]
    if IsValid(gate) then
        gate:Fire("Unlock", "", 0)
        gate:Fire("Open", "", 0)
    end
    MWH.PlaySFX(nil, "sfx_bonfire_lit.wav")
    MWH.SendBanner(nil, "shortcut", "SHORTCUT OPENED · 已开启捷径", "宫崎英高的箱庭美学！起始庭院就在眼前")
end

local function TriggerElevMain()
    if ELEV_MAIN_BUSY then return end
    local elev = ents.FindByName("elev_main")[1]
    if not IsValid(elev) then return end
    ELEV_MAIN_BUSY = true
    ELEV_MAIN_CD = CurTime() + 5.2
    if ELEV_MAIN_UP then
        elev:Fire("Close", "", 0)
        ELEV_MAIN_UP = false
    else
        elev:Fire("Open", "", 0)
        ELEV_MAIN_UP = true
    end
    timer.Simple(3.4, function() ELEV_MAIN_BUSY = false end)
end

local function TriggerElevShortcut()
    if ELEV_SC_BUSY then return end
    local elev = ents.FindByName("elev_shortcut")[1]
    if not IsValid(elev) then return end
    ELEV_SC_BUSY = true
    ELEV_SC_CD = CurTime() + 5.4
    if ELEV_SC_DOWN then
        elev:Fire("Close", "", 0)
        ELEV_SC_DOWN = false
    else
        elev:Fire("Open", "", 0)
        ELEV_SC_DOWN = true
    end
    timer.Simple(3.6, function() ELEV_SC_BUSY = false end)
end

hook.Add("InitPostEntity", "MWH_Init", function()
    SpawnPendulums()
    timer.Simple(1.0, function()
        for _, name in ipairs({ "fire_spawn", "fire_swamp", "fire_crystal" }) do
            local bf = ents.FindByName(name)[1]
            if IsValid(bf) then bf:Fire("StartFire", "", 0) end
        end
    end)
end)

hook.Add("PostCleanupMap", "MWH_PostCleanup", function()
    SpawnPendulums()
end)

hook.Add("EntityTakeDamage", "MWH_IllusoryHit", function(ent)
    if IsValid(ent) and ent:GetName() == "wall_illusory_real" then
        OpenIllusoryWall()
    end
end)

hook.Add("EntityFireBullets", "MWH_BulletWall", function(_, data)
    if ILLUSORY_OPEN then return end
    local cb = data.Callback
    data.Callback = function(att, tr, dmginfo)
        if IsValid(tr.Entity) and tr.Entity:GetName() == "wall_illusory_real" then
            OpenIllusoryWall()
        end
        if cb then return cb(att, tr, dmginfo) end
    end
    return true
end)

hook.Add("KeyPress", "MWH_Interact", function(ply, key)
    if key ~= IN_USE or not IsValid(ply) or not ply:Alive() then return end
    local p = ply:GetPos()

    -- 1. Bonfires
    for _, bf in ipairs(MWH.Bonfires) do
        if p:DistToSqr(bf.pos) < 110 * 110 then
            ply.MWH_Bonfire = bf.id
            ply:SetHealth(ply:GetMaxHealth())
            ply.MWH_Poison = 0
            MWH.PlaySFX(ply, "sfx_bonfire_lit.wav")
            MWH.SendBanner(ply, "bonfire", "BONFIRE LIT · 已点燃赐福", bf.name .. "（生命已回满 · 存档点已更新）")
            MWH.SendState(ply)
            return
        end
    end

    -- 2. Spawn BGM Radio
    if p:DistToSqr(Vector(-320, -140, 36)) < 96 * 96 then
        net.Start("MWH_OpenBGM")
        net.Send(ply)
        return
    end

    -- 3. Study 3-Button Console Pedestal inside Miyazaki's House
    if p:DistToSqr(Vector(-220, 1020, 774)) < 75 * 75 then
        MWH.TogglePeaceful()
        return
    elseif p:DistToSqr(Vector(-268, 1020, 774)) < 75 * 75 then
        net.Start("MWH_OpenBGM")
        net.Send(ply)
        return
    elseif p:DistToSqr(Vector(-316, 1020, 774)) < 75 * 75 then
        MWH.ResetRun(ply)
        return
    end

    -- 4. Shortcut Iron Gate (South vs North unlock lever)
    if not MWH.ShortcutOpen then
        if p:DistToSqr(Vector(-64, 320, 0)) < 110 * 110 then
            MWH.PlaySFX(ply, "sfx_locked_door.wav")
            MWH.SendBanner(ply, "info", "不能从这一侧打开", "DOES NOT OPEN FROM THIS SIDE · 请从北侧高架回廊开启捷径")
            return
        elseif p:DistToSqr(Vector(-142, 422, 0)) < 120 * 120 then
            OpenShortcutGate()
            return
        end
    end

    -- 5. Fake Illusory Wall
    if p:DistToSqr(Vector(528, -1100, 0)) < 96 * 96 then
        MWH.PlaySFX(ply, "sfx_locked_door.wav")
        MWH.SendBanner(ply, "info", "骗你的！经典虚假建言", "这只是一堵普通的砖墙（真正隐藏墙在东边 250 米处）")
        return
    end

    -- 6. Real Illusory Wall
    if not ILLUSORY_OPEN and p:DistToSqr(Vector(784, -1040, 0)) < 120 * 120 then
        OpenIllusoryWall()
        return
    end

    -- 7. Mimic Chest
    if p:DistToSqr(Vector(1024, 1024, 608)) < 110 * 110 then
        if CurTime() < MIMIC_COOLDOWN then return end
        MIMIC_COOLDOWN = CurTime() + 4.0
        MWH.PlaySFX(ply, "sfx_mimic_laugh.wav")
        util.ScreenShake(ply:GetPos(), 10, 6, 0.8, 300)
        if not MWH.Peaceful then
            ply.MWH_DeathCause = "mimic"
            ply:TakeDamage(55, game.GetWorld(), game.GetWorld())
            ply:SetVelocity(Vector(0, 260, 220))
        end
        if not ply.MWH_MimicSurvived then
            ply.MWH_MimicSurvived = true
            timer.Simple(1.2, function()
                if IsValid(ply) and ply:Alive() then
                    ply:SetHealth(ply:GetMaxHealth())
                    MWH.SendBanner(ply, "bonfire", "是宝箱怪！没看铁链朝向吗？", "算你命大！已获赠「贪婪者的原谅」生命恢复满血")
                end
            end)
        else
            MWH.SendBanner(ply, "info", "又是宝箱怪！", "你居然还想再开一次？")
        end
        return
    end

    -- 8. Manual Elevator call buttons
    if p:DistToSqr(Vector(1024, 1344, 448)) < 140 * 140 or p:DistToSqr(Vector(1024, 1344, 768)) < 140 * 140 then
        TriggerElevMain()
        return
    end
    if p:DistToSqr(Vector(768, 1344, 448)) < 140 * 140 or p:DistToSqr(Vector(768, 1344, 0)) < 140 * 140 then
        TriggerElevShortcut()
        return
    end

    -- 9. Soapstone Messages
    local nearest, bestD = nil, 96 * 96
    for _, msg in ipairs(MWH.Messages) do
        local d = p:DistToSqr(msg.pos)
        if d < bestD then
            bestD = d
            nearest = msg
        end
    end
    if nearest then
        net.Start("MWH_Message")
        net.WriteString(nearest.text)
        net.WriteInt(nearest.good, 32)
        net.WriteInt(nearest.bad, 32)
        net.Send(ply)
        MWH.PlaySFX(ply, "sfx_area_enter.wav")
    end
end)

hook.Add("Think", "MWH_MainLoop", function()
    local now = CurTime()
    local dt = FrameTime()

    -- Animate Sen's Sawblade Pendulums (rod aligned dead-center to hub, zero pillar clip!)
    if not MWH.Peaceful then
        for _, pend in ipairs(PENDULUMS) do
            if IsValid(pend) then
                local ang = math.sin(now * 1.85 + pend.MWH_Phase) * 0.54
                local by = pend.MWH_Pivot.y + math.sin(ang) * pend.MWH_Length
                local bz = pend.MWH_Pivot.z - math.cos(ang) * pend.MWH_Length
                local bpos = Vector(pend.MWH_BaseX, by, bz)
                pend:SetPos(Vector(pend.MWH_BaseX, (pend.MWH_Pivot.y + by) * 0.5, (pend.MWH_Pivot.z + bz) * 0.5))
                pend:SetAngles(Angle(0, 0, -math.deg(ang)))
                if IsValid(pend.MWH_Blade) then
                    pend.MWH_Blade:SetPos(bpos)
                    pend.MWH_Blade:SetAngles(Angle(now * 320, 90, 90 + math.deg(ang)))
                end
                for _, ply in ipairs(player.GetAll()) do
                    if ply:Alive() and ply:GetPos():DistToSqr(bpos) < 52 * 52 and (ply.MWH_PendCD or 0) < now then
                        ply.MWH_PendCD = now + 0.7
                        ply.MWH_DeathCause = "pendulum"
                        ply:TakeDamage(28, game.GetWorld(), game.GetWorld())
                        local dir = (math.cos(now * 1.85 + pend.MWH_Phase) >= 0) and 1 or -1
                        ply:SetVelocity(Vector(0, dir * 480, 220))
                        util.ScreenShake(ply:GetPos(), 8, 5, 0.4, 200)
                    end
                end
            end
        end

        -- Anor Londo Greatarrows
        if now >= NEXT_ARROW then
            NEXT_ARROW = now + 3.2
            NEXT_ARROW_SIDE = -NEXT_ARROW_SIDE
            local startPos, targetPos
            if NEXT_ARROW_SIDE > 0 then
                startPos = Vector(2112, 768, 290)
                targetPos = Vector(2560, 768, 152)
            else
                startPos = Vector(2944, 960, 290)
                targetPos = Vector(2560, 960, 178)
            end
            local dir = (targetPos - startPos):GetNormalized()
            local arrow = ents.Create("prop_dynamic")
            if IsValid(arrow) then
                arrow:SetModel("models/props_c17/signpole001.mdl")
                arrow:SetPos(startPos)
                arrow:SetAngles(dir:Angle() + Angle(90, 0, 0))
                arrow:SetColor(Color(255, 160, 60))
                arrow:SetSolid(SOLID_NONE)
                arrow:Spawn()
                arrow.MWH_Dir = dir
                arrow.MWH_Speed = 960
                arrow.MWH_Die = now + 2.2
                util.SpriteTrail(arrow, 0, Color(255, 140, 40), false, 16, 1, 0.45, 1 / 17, "trails/laser.vmt")
                sound.Play("miyazaki_home/sfx_arrow_whoosh.wav", targetPos, 95, 100, 0.85)
                table.insert(ACTIVE_ARROWS, arrow)
            end
        end
        for i = #ACTIVE_ARROWS, 1, -1 do
            local a = ACTIVE_ARROWS[i]
            if not IsValid(a) or now > a.MWH_Die then
                if IsValid(a) then a:Remove() end
                table.remove(ACTIVE_ARROWS, i)
            else
                local np = a:GetPos() + a.MWH_Dir * (a.MWH_Speed * dt)
                local tr = util.TraceLine({ start = a:GetPos(), endpos = np, mask = MASK_SOLID_BRUSHONLY })
                if tr.Hit then
                    sound.Play("physics/metal/metal_solid_impact_hard1.wav", tr.HitPos, 80, 100, 0.7)
                    a:Remove()
                    table.remove(ACTIVE_ARROWS, i)
                else
                    a:SetPos(np)
                    for _, ply in ipairs(player.GetAll()) do
                        if ply:Alive() and (ply:GetPos() + Vector(0, 0, 36)):DistToSqr(np) < 46 * 46 then
                            ply.MWH_DeathCause = "arrow"
                            ply:TakeDamage(24, game.GetWorld(), game.GetWorld())
                            ply:SetVelocity(a.MWH_Dir * 600 + Vector(0, 0, 260))
                            util.ScreenShake(ply:GetPos(), 9, 6, 0.45, 220)
                            a:Remove()
                            table.remove(ACTIVE_ARROWS, i)
                            break
                        end
                    end
                end
            end
        end

        -- Sen's Enclosed Rolling Boulder
        if now >= NEXT_BOULDER then
            NEXT_BOULDER = now + 5.6
            local b = ents.Create("prop_dynamic")
            if IsValid(b) then
                b:SetModel("models/props_canal/rock_riverbed01a.mdl")
                b:SetPos(Vector(1208, 1344, 488))
                b:SetModelScale(1.65, 0)
                b:SetSolid(SOLID_NONE)
                b:Spawn()
                b.MWH_T = 0
                sound.Play("ambient/atmosphere/terrain_rumble1.wav", Vector(1500, 1344, 340), 95, 100, 0.7)
                table.insert(ACTIVE_BOULDERS, b)
            end
        end
        for i = #ACTIVE_BOULDERS, 1, -1 do
            local b = ACTIVE_BOULDERS[i]
            if not IsValid(b) then
                table.remove(ACTIVE_BOULDERS, i)
            else
                b.MWH_T = b.MWH_T + dt / 3.2
                if b.MWH_T >= 1.0 then
                    b:Remove()
                    table.remove(ACTIVE_BOULDERS, i)
                else
                    local bx = Lerp(b.MWH_T, 1208, 1896)
                    local bz = Lerp(b.MWH_T, 480, 240)
                    local bp = Vector(bx, 1344, bz)
                    b:SetPos(bp)
                    b:SetAngles(Angle(b.MWH_T * 900, 0, 0))
                    for _, ply in ipairs(player.GetAll()) do
                        if ply:Alive() and (ply:GetPos() + Vector(0, 0, 32)):DistToSqr(bp) < 66 * 66 and (ply.MWH_BldCD or 0) < now then
                            ply.MWH_BldCD = now + 0.8
                            ply.MWH_DeathCause = "boulder"
                            ply:TakeDamage(30, game.GetWorld(), game.GetWorld())
                            ply:SetVelocity(Vector(520, 0, 240))
                            util.ScreenShake(ply:GetPos(), 11, 7, 0.5, 260)
                        end
                    end
                end
            end
        end
    end

    -- Per-player checks
    for _, ply in ipairs(player.GetAll()) do
        if not IsValid(ply) or not ply:Alive() then continue end
        local p = ply:GetPos()

        -- Automatic step-on elevator activation
        if now > ELEV_MAIN_CD and not ELEV_MAIN_BUSY then
            if p.x > 968 and p.x < 1080 and p.y > 1288 and p.y < 1400 then
                if (not ELEV_MAIN_UP and math.abs(p.z - 448) < 28) or (ELEV_MAIN_UP and math.abs(p.z - 768) < 28) then
                    TriggerElevMain()
                end
            end
        end
        if now > ELEV_SC_CD and not ELEV_SC_BUSY then
            if p.x > 712 and p.x < 824 and p.y > 1288 and p.y < 1400 then
                if (not ELEV_SC_DOWN and math.abs(p.z - 448) < 28) or (ELEV_SC_DOWN and math.abs(p.z - 0) < 28) then
                    TriggerElevShortcut()
                end
            end
        end

        -- Zone discovery
        for _, z in ipairs(MWH.Zones) do
            if z.test(p) then
                if ply.MWH_ZoneId ~= z.id then
                    ply.MWH_ZoneId = z.id
                    ply.MWH_ZoneName = z.name
                    if not ply.MWH_VisitedZones[z.id] then
                        ply.MWH_VisitedZones[z.id] = true
                        MWH.PlaySFX(ply, "sfx_area_enter.wav")
                        MWH.SendBanner(ply, "area", z.name, "区域已发现")
                    end
                end
                break
            end
        end

        -- Zone 2 Blind-Corner Ambush crate
        if not MWH.Peaceful and not ply.MWH_AmbushDone and p:DistToSqr(Vector(200, -1040, 24)) < 105 * 105 then
            ply.MWH_AmbushDone = true
            local crate = ents.Create("prop_physics")
            if IsValid(crate) then
                crate:SetModel("models/props_junk/wood_crate001a.mdl")
                crate:SetPos(Vector(320, -1096, 52))
                crate:Spawn()
                local ph = crate:GetPhysicsObject()
                if IsValid(ph) then ph:SetVelocity(Vector(-620, 40, 140)) end
                timer.Simple(6, function() if IsValid(crate) then crate:Remove() end end)
            end
            ply.MWH_DeathCause = "ambush"
            MWH.SendBanner(ply, "info", "拐角老六突袭！", "我就知道你会直接冲过来！")
        end

        -- Zone 3 Collapsing Trap Plank
        if not MWH.Peaceful and not TRAP_PLANK_BROKEN and not TRAP_PLANK_ARMED then
            if p.x > 1040 and p.x < 1152 and p.y > -288 and p.y < -160 and math.abs(p.z - (-208)) < 28 then
                TRAP_PLANK_ARMED = true
                sound.Play("physics/wood/wood_strain2.wav", Vector(1096, -224, -208), 85, 95, 0.9)
                MWH.SendBanner(ply, "info", "脚下的木板发出吱呀声……", "快跑！（旁边就有浅水斜坡能爬回来）")
                timer.Simple(0.85, function()
                    local plank = ents.FindByName("plank_trap_swamp")[1]
                    if IsValid(plank) then
                        plank:SetNotSolid(true)
                        plank:SetNoDraw(true)
                    end
                    TRAP_PLANK_BROKEN = true
                    TRAP_PLANK_ARMED = false
                    timer.Simple(8.0, function()
                        local pl = ents.FindByName("plank_trap_swamp")[1]
                        if IsValid(pl) then
                            pl:SetNotSolid(false)
                            pl:SetNoDraw(false)
                        end
                        TRAP_PLANK_BROKEN = false
                    end)
                end)
            end
        end

        -- Zone 3 Poison Swamp shallow wading check
        local inSwamp = (not MWH.Peaceful) and p.x > 512 and p.x < 2304 and p.y > -576 and p.y < 896 and p.z < -274
        if inSwamp then
            ply:SetWalkSpeed(120)
            ply:SetRunSpeed(190)
            ply.MWH_Poison = math.min(100, (ply.MWH_Poison or 0) + dt * 24)
            if ply.MWH_Poison >= 100 and (ply.MWH_PsnTick or 0) < now then
                ply.MWH_PsnTick = now + 1.1
                ply.MWH_DeathCause = "poison"
                ply:TakeDamage(5, game.GetWorld(), game.GetWorld())
            end
        else
            ply:SetWalkSpeed(200)
            ply:SetRunSpeed(400)
            ply.MWH_Poison = math.max(0, (ply.MWH_Poison or 0) - dt * 20)
        end

        -- Zone 8 Front Door Fake-Out!
        if not FRONT_DOOR_OPEN and not FRONT_DOOR_BUSY and p:DistToSqr(Vector(-10, 1184, 780)) < 110 * 110 then
            FRONT_DOOR_BUSY = true
            MWH.PlaySFX(ply, "sfx_locked_door.wav")
            MWH.SendBanner(ply, "info", "不能从这一侧打开", "DOES NOT OPEN FROM THIS SIDE")
            timer.Simple(1.5, function()
                FRONT_DOOR_OPEN = true
                FRONT_DOOR_BUSY = false
                local d = ents.FindByName("door_miyazaki_front")[1]
                if IsValid(d) then
                    d:Fire("Unlock", "", 0)
                    d:Fire("Open", "", 0)
                end
                local fg = ents.FindByName("brush_fog_gate")[1]
                if IsValid(fg) then fg:SetNoDraw(true) end
                MWH.PlaySFX(nil, "sfx_bonfire_lit.wav")
                MWH.SendBanner(nil, "shortcut", "开玩笑的，欢迎回家！", "雾门已消散 · 请进屋休息")
            end)
        end

        -- Zone 8 Victory inside Miyazaki Manor!
        if not ply.MWH_VictoryDone and p.z >= 760 and p.x >= -560 and p.x <= -120 and p.y >= 912 and p.y <= 1392 then
            ply.MWH_VictoryDone = true
            local deaths = ply.MWH_Deaths or 0
            local elapsed = math.floor(now - (ply.MWH_StartTime or now))
            local rank = (deaths == 0) and "薪王（无伤传说）" or (deaths <= 3) and "褪色者（资深老Ass）" or (deaths <= 10) and "不死人（越挫越勇）" or "老贼严选快乐沙包"
            MWH.PlaySFX(ply, "sfx_victory.wav")
            MWH.SendBanner(ply, "victory", "HOME RESTORED · 终于回到家了", string.format("耗时 %02d:%02d  ·  受苦 %d 次  ·  评价：%s", math.floor(elapsed / 60), elapsed % 60, deaths, rank))
        end
    end

    if now >= NEXT_STATE_SYNC then
        NEXT_STATE_SYNC = now + 0.35
        for _, ply in ipairs(player.GetAll()) do
            MWH.SendState(ply)
        end
    end
end)
