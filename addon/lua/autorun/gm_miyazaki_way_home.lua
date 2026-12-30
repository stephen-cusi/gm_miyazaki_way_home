-- ============================================================================
-- 《宫崎英高回家的路》 V2 (gm_miyazaki_way_home) - Open-Source Souls Parody
-- Entry point: registers client downloads and loads shared/server/client modules.
-- ============================================================================

if SERVER then
    AddCSLuaFile()
end

if game.GetMap() ~= "gm_miyazaki_way_home" then
    return
end

MWH = MWH or {}

if SERVER then
    AddCSLuaFile("miyazaki_home/sh_config.lua")
    AddCSLuaFile("miyazaki_home/sh_lyrics.lua")
    AddCSLuaFile("miyazaki_home/cl_bgm.lua")
    AddCSLuaFile("miyazaki_home/cl_hud.lua")
    AddCSLuaFile("miyazaki_home/cl_worldfx.lua")
end

include("miyazaki_home/sh_config.lua")
include("miyazaki_home/sh_lyrics.lua")

if SERVER then
    include("miyazaki_home/sv_player.lua")
    include("miyazaki_home/sv_traps.lua")
end

if CLIENT then
    include("miyazaki_home/cl_bgm.lua")
    include("miyazaki_home/cl_hud.lua")
    include("miyazaki_home/cl_worldfx.lua")
end
