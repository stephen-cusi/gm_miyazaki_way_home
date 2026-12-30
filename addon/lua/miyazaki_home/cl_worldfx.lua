-- ============================================================================
-- 《宫崎英高回家的路》 - Client World Visual FX
-- Shared contract (loaded before client modules):
--   MWH.Messages -> array of { pos, text, good, bad }
-- ============================================================================

if not CLIENT then return end
if game.GetMap() ~= "gm_miyazaki_way_home" then return end

MWH = MWH or {}

local SOAP_MAT = Material("miyazaki_home/decal_soapstone")
local SOAP_OFFSET = Vector(0, 0, 1.5)
local SOAP_ANG = Angle(0, 0, 0)

local GRACE_CHECK_POS = Vector(-100, -160, 0)
local GRACE_ORIGIN = Vector(-256, 0, 48)
local GRACE_TARGET = Vector(192, -384, 52)
local GRACE_DIR = (GRACE_TARGET - GRACE_ORIGIN):GetNormalized()

local CRYSTAL_CHECK_POS = Vector(512, 1280, 768)
local CRYSTAL_VEL = Vector(0, 0, -28)

-- Pulsing 3D2D orange soapstone markers within 1100u
hook.Add("PostDrawTranslucentRenderables", "MWH_DrawSoapstones", function(isDrawingDepth, isDrawingSkybox)
    if isDrawingDepth or isDrawingSkybox then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local lpPos = lp:GetPos()
    local pulse = 0.72 + math.sin(CurTime() * 3.2) * 0.25
    local alpha = math.floor(220 * pulse)

    for _, msg in ipairs(MWH.Messages or {}) do
        if lpPos:DistToSqr(msg.pos) < 1100 * 1100 then
            cam.Start3D2D(msg.pos + SOAP_OFFSET, SOAP_ANG, 0.12)
                surface.SetMaterial(SOAP_MAT)
                surface.SetDrawColor(255, 200, 100, alpha)
                surface.DrawTexturedRect(-180, -90, 360, 180)
            cam.End3D2D()
        end
    end
end)

-- Particle effects: Guidance of Grace golden stream + Crystal Invisible Bridge cyan sparkles
local NEXT_SPARK = 0
local EMITTER = nil

hook.Add("Think", "MWH_WorldParticles", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local now = CurTime()
    if now < NEXT_SPARK then return end
    NEXT_SPARK = now + 0.08

    if not IsValid(EMITTER) then
        EMITTER = ParticleEmitter(vector_origin)
        if not IsValid(EMITTER) then return end
    end

    local lpPos = lp:GetPos()

    -- Guidance of Grace golden stream (Bonfire #1 -> Zone 2 archway)
    if lpPos:DistToSqr(GRACE_CHECK_POS) < 1200 * 1200 then
        local p = EMITTER:Add("sprites/light_glow02_add", GRACE_ORIGIN + VectorRand() * 10)
        if p then
            p:SetVelocity(GRACE_DIR * math.Rand(150, 210) + Vector(0, 0, math.Rand(-6, 12)))
            p:SetDieTime(2.6)
            p:SetStartAlpha(190)
            p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(6, 11))
            p:SetEndSize(2)
            p:SetColor(255, 214, 112)
        end
    end

    -- Crystal Invisible Bridge cyan sparkles across the 3 L-shape bridge segments
    if lpPos:DistToSqr(CRYSTAL_CHECK_POS) < 1400 * 1400 then
        local seg = math.random(1, 3)
        local sx, sy
        if seg == 1 then
            sx, sy = math.Rand(408, 888), math.Rand(1296, 1392)
        elseif seg == 2 then
            sx, sy = math.Rand(408, 504), math.Rand(1128, 1288)
        else
            sx, sy = math.Rand(136, 408), math.Rand(1128, 1224)
        end
        local p = EMITTER:Add("sprites/light_glow02_add", Vector(sx, sy, math.Rand(772, 818)))
        if p then
            p:SetVelocity(CRYSTAL_VEL)
            p:SetDieTime(1.6)
            p:SetStartAlpha(220)
            p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(5, 10))
            p:SetEndSize(2)
            p:SetColor(115, 224, 255)
        end
    end
end)
