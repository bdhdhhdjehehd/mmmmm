-- =====================================================================
-- ازريرو مود — JAKO
-- RED VERTICAL LINES + STABILITY + IPAD + MAGIC(LIGHT) + X HIT EFFECT
-- + FPS UNLOCK + GRAPHICS UNLOCK (240 FPS / 160 FOV / Ultra HD)
-- + JAKO guitar 96x54 pixel-art background
-- + PURPLE MENU: ornamented frame + green/red ✕ toggles + gold-corner badge
-- All rights: JAKO
-- =====================================================================

local BRPlayerCharacterBase = {
    ServerRPC = {}, ClientRPC = {}, MulticastRPC = {}, LuaEventContainer = {}
}
function BRPlayerCharacterBase:ctor() end
function BRPlayerCharacterBase:_PostConstruct()
    BRPlayerCharacterBase.__super._PostConstruct(self)
    if Client then self:AddGameTimer(1.0, false, function() end) end
end
function BRPlayerCharacterBase:ReceiveBeginPlay()
    BRPlayerCharacterBase.__super.ReceiveBeginPlay(self)
end

local GameplayData = require("GameLua.GameCore.Data.GameplayData")
local FVector2D    = _G.FVector2D    or import("Vector2D")
local FLinearColor = _G.FLinearColor or import("LinearColor")
local FVector      = _G.FVector      or import("Vector")
local SlateBP, WLL
pcall(function() SlateBP = import("SlateBlueprintLibrary") end)
pcall(function() WLL     = import("WidgetLayoutLibrary") end)

local CFG = {
    Enabled     = true,
    MaxDist     = 400,
    MaxTracked  = 20,
    RenderTick  = 0.033,
    ScanTick    = 0.30,

    LineCol     = { R=220, G=20, B=20, A=240 },
    LineThick   = 2.0,
    LineTopY    = 0,

    iPadOn      = true,
    iPadFOV     = 120,
    iPadTPFOV   = 130,
    iPadTick    = 0.2,
}

_G.PH_FLAGS = _G.PH_FLAGS or { stab = true }

-- ============================ UTIL ============================
local RND = function(v) if v ~= v then return 0 end return math.floor(v + 0.5) end
local function DIST3(a, b)
    local dx, dy, dz = (a.X or 0)-(b.X or 0), (a.Y or 0)-(b.Y or 0), (a.Z or 0)-(b.Z or 0)
    return math.sqrt(dx*dx + dy*dy + dz*dz)
end
local function IsValid(o)
    if o == nil then return false end
    if slua and slua.isValid then
        local ok, v = pcall(slua.isValid, o)
        return ok and v == true
    end
    return true
end
local function KC(r, g, b, a)
    if FLinearColor then return FLinearColor(r, g, b, a) end
    return { R = r, G = g, B = b, A = a }
end
local function V2(x, y)
    if FVector2D then return FVector2D(x, y) end
    return { X = x, Y = y }
end
local function ColToLC(c, alpha)
    return KC(c.R/255, c.G/255, c.B/255, alpha or ((c.A or 255)/255))
end

-- ============================ CANVAS / PROJECT ============================
local Canvas = nil
local ViewW, ViewH = 1920, 1080
local SX, SY, OX, OY = 1, 1, 0, 0
local LastXform = -999

local function GetCanvas()
    if IsValid(Canvas) then return Canvas end
    local root = nil
    pcall(function()
        local T = require("GameLua.Mod.BaseMod.Common.UI.InGameUITools")
        if T and T.GetMainControlBaseUI then root = T.GetMainControlBaseUI() end
    end)
    if not IsValid(root) then return nil end
    local cv = nil
    pcall(function()
        if IsValid(root.CanvasPanel_0)  then cv = root.CanvasPanel_0
        elseif IsValid(root.CanvasPanel_42) then cv = root.CanvasPanel_42 end
    end)
    if IsValid(cv) then Canvas = cv return cv end
    return nil
end

local function UpdateXform(pc)
    local cv = GetCanvas()
    if not IsValid(cv) or not IsValid(pc) then return end
    local now = os.clock()
    if now - LastXform < 0.5 then return end
    LastXform = now
    pcall(function()
        local v = V2(0, 0)
        pc:GetViewportSize(v)
        if v and tonumber(v.X) and v.X > 200 then ViewW, ViewH = v.X, v.Y end
    end)
    local ok = false
    pcall(function()
        if SlateBP and SlateBP.AbsoluteToLocal then
            local cg = cv:GetCachedGeometry()
            if cg then
                local p0 = SlateBP.AbsoluteToLocal(cg, V2(0, 0))
                local p1 = SlateBP.AbsoluteToLocal(cg, V2(100, 100))
                if p0 and p1 and p1.X ~= p0.X and p1.Y ~= p0.Y then
                    SX = (p1.X - p0.X) / 100
                    SY = (p1.Y - p0.Y) / 100
                    OX, OY = p0.X, p0.Y
                    ok = true
                end
            end
        end
    end)
    if not ok then
        local s = 1.0
        pcall(function()
            if WLL and WLL.GetViewportScale then
                local v = WLL.GetViewportScale(pc)
                if tonumber(v) and v > 0 then s = v end
            end
        end)
        SX, SY = 1/s, 1/s
        OX, OY = 0, 0
    end
end

local _pix = V2(0, 0)
local _loc = { X = 0, Y = 0, Z = 0 }
local function Project(pc, world)
    if not IsValid(pc) or not world then return false, 0, 0 end
    _loc.X, _loc.Y, _loc.Z = world.X or 0, world.Y or 0, world.Z or 0
    local ok, res = pcall(function() return pc:ProjectWorldLocationToScreen(_loc, _pix, true) end)
    if not ok then return false, 0, 0 end
    if not (res == true or res == 1) then return false, 0, 0 end
    local px, py = _pix.X, _pix.Y
    if px ~= px or py ~= py then return false, 0, 0 end
    return true, px * SX + OX, py * SY + OY
end

-- ============================ LINE ============================
local function NewLine(z)
    local w = nil
    local cv = GetCanvas()
    if not IsValid(cv) then return nil end
    pcall(function() w = CGame:NewObjectFromPath("/Script/UMG.Border", cv) end)
    if not IsValid(w) then return nil end
    pcall(function()
        w:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
    end)
    local slot = nil
    pcall(function() slot = cv:AddChildToCanvas(w) end)
    if slot then
        pcall(function() slot:SetAutoSize(false) slot:SetZOrder(z or 30) end)
    end
    return { W = w, S = slot, vis = false }
end

local function HideLine(d)
    if d and d.vis and IsValid(d.W) then
        pcall(function() d.W:SetWidgetVisibility(UEnums.ESlateVisibility.Collapsed) end)
        d.vis = false
    end
end

local function DrawVLine(d, x, yTop, yBot, thick, colLC)
    if not d or not IsValid(d.W) or not IsValid(d.S) then return end
    x, yTop, yBot = RND(x), RND(yTop), RND(yBot)
    if yBot < yTop then local tmp = yTop; yTop = yBot; yBot = tmp end
    local len = yBot - yTop
    if len < 1 then HideLine(d) return end
    pcall(function()
        if not d.vis then
            d.W:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
            d.vis = true
        end
        d.W:SetBrushColor(colLC)
        d.S:SetPosition(V2(x - thick * 0.5, yTop))
        d.S:SetSize(V2(thick, len))
    end)
end

-- ============================ DATA ============================
local function GetPC()
    local pc = nil
    pcall(function() pc = GameplayData.GetPlayerController and GameplayData.GetPlayerController() end)
    return IsValid(pc) and pc or nil
end

local function GetMyChar()
    local c = nil
    pcall(function()
        if GameplayData.GetPlayerCharacterSafety then c = GameplayData.GetPlayerCharacterSafety() end
        if not IsValid(c) and GameplayData.GetPlayerCharacter then c = GameplayData.GetPlayerCharacter() end
        if not IsValid(c) and GameplayData.GetLocalCharacter then c = GameplayData.GetLocalCharacter() end
    end)
    return IsValid(c) and c or nil
end

local function GetTeam(pawn)
    local t = nil
    pcall(function()
        if pawn.GetTeamID then t = pawn:GetTeamID() end
        if not t and pawn.TeamID then t = pawn.TeamID end
    end)
    return tonumber(t) or 0
end

local function IsAlive(pawn)
    local alive = true
    pcall(function()
        if pawn.HealthStatus ~= nil then alive = pawn.HealthStatus ~= 2
        elseif pawn.Health then alive = pawn.Health > 0 end
    end)
    return alive
end

local function SafeKey(pawn)
    if not IsValid(pawn) then return nil end
    local k = nil
    pcall(function()
        if pawn.GetPlayerKey then k = pawn:GetPlayerKey() end
        if not k and pawn.PlayerKey then k = pawn.PlayerKey end
        if not k and pawn.GetUniqueID then k = pawn:GetUniqueID() end
    end)
    return k and tostring(k) or tostring(pawn)
end

local function GetBounds(pawn)
    local center, halfH = nil, 85
    local cap = nil
    pcall(function()
        if pawn.GetCapsuleComponent then cap = pawn:GetCapsuleComponent()
        elseif pawn.CapsuleComponent then cap = pawn.CapsuleComponent end
    end)
    if IsValid(cap) then
        pcall(function()
            if cap.K2_GetComponentLocation then center = cap:K2_GetComponentLocation() end
            if cap.GetScaledCapsuleHalfHeight then halfH = cap:GetScaledCapsuleHalfHeight() end
        end)
    end
    if not center then pcall(function() center = pawn:K2_GetActorLocation() end) end
    if not center then return nil end
    if halfH < 10 then halfH = 85 end
    local head = { X = center.X, Y = center.Y, Z = center.Z + halfH }
    local feet = { X = center.X, Y = center.Y, Z = center.Z - halfH }
    return head, feet
end

-- ============================ TARGETS ============================
local EnemyCache = {}
local function NewTarget() return { snap = NewLine(30) } end
local function HideTarget(t) if not t then return end HideLine(t.snap) end
local function DestroyTarget(t)
    if not t then return end
    if t.snap and IsValid(t.snap.W) then
        pcall(function() t.snap.W:RemoveFromParent() t.snap.W:ConditionalBeginDestroy() end)
    end
end

-- ============================ SCAN / RENDER ============================
local LastScan, LastRender = -999, -999
local CachedList = {}

local function Scan(pc, myChar, myTeam)
    CachedList = {}
    local pawns = nil
    pcall(function() pawns = Game:GetAllPlayerPawns() end)
    if not pawns then
        pcall(function()
            if GameplayData.GetAllPlayerCharacters then
                pawns = GameplayData.GetAllPlayerCharacters()
            end
        end)
    end
    if not pawns then return end
    local myLoc = nil
    pcall(function() myLoc = myChar:K2_GetActorLocation() end)
    if not myLoc then return end
    for _, p in pairs(pawns) do
        if IsValid(p) and p ~= myChar and IsAlive(p) then
            local t = GetTeam(p)
            if t ~= myTeam or myTeam == 0 then
                local loc = nil
                pcall(function() loc = p:K2_GetActorLocation() end)
                if loc then
                    local d = DIST3(myLoc, loc) / 100
                    if d <= CFG.MaxDist then
                        CachedList[#CachedList + 1] = { pawn = p, dist = d }
                    end
                end
            end
        end
    end
    table.sort(CachedList, function(a, b) return a.dist < b.dist end)
    if #CachedList > CFG.MaxTracked then
        for i = CFG.MaxTracked + 1, #CachedList do CachedList[i] = nil end
    end
end

local function Render(pc, list)
    if not IsValid(pc) then return end
    local active = {}
    local colLC = ColToLC(CFG.LineCol, 1)
    for i = 1, #list do
        local e = list[i]
        local pawn = e.pawn
        local key = SafeKey(pawn)
        if key then
            active[key] = true
            local t = EnemyCache[key]
            if not t then t = NewTarget() EnemyCache[key] = t end
            local head, feet = GetBounds(pawn)
            if head and feet then
                local okH, hx, hy = Project(pc, head)
                if okH then
                    DrawVLine(t.snap, hx, CFG.LineTopY, hy, CFG.LineThick, colLC)
                else
                    HideLine(t.snap)
                end
            else
                HideLine(t.snap)
            end
        end
    end
    for k, t in pairs(EnemyCache) do
        if not active[k] then
            HideTarget(t)
            DestroyTarget(t)
            EnemyCache[k] = nil
        end
    end
end

local function Tick()
    if not CFG.Enabled then
        for _, t in pairs(EnemyCache) do HideTarget(t) end
        return
    end
    local pc = GetPC()
    if not IsValid(pc) then return end
    local myChar = GetMyChar()
    if not IsValid(myChar) then return end
    if not GetCanvas() then return end
    UpdateXform(pc)
    local now = os.clock()
    if now - LastScan >= CFG.ScanTick then
        LastScan = now
        Scan(pc, myChar, GetTeam(myChar))
    end
    if now - LastRender >= CFG.RenderTick then
        LastRender = now
        Render(pc, CachedList)
    end
end

if not _G._PH_REDVLINE_LOOP then
    _G._PH_REDVLINE_LOOP = true
    local ticker = require("common.time_ticker")
    local function loop()
        pcall(Tick)
        ticker.AddTimerOnce(CFG.RenderTick, loop)
    end
    ticker.AddTimerOnce(0.5, loop)
end

-- ============================ STABILITY ============================
local function ApplyStability()
    if _G.PH_FLAGS and _G.PH_FLAGS.stab == false then return end
    local me = GetMyChar()
    if not IsValid(me) then return end
    local wm = me.WeaponManagerComponent
    if not IsValid(wm) then return end
    local wp = wm.CurrentWeaponReplicated
    if not IsValid(wp) then return end
    local sh = wp.ShootWeaponEntityComp
    if not IsValid(sh) then sh = wp.ShootWeaponEntity_GEN_VARIABLE end
    if not IsValid(sh) then sh = wp.ShootWeaponEntity end
    if not IsValid(sh) then return end
    pcall(function()
        if sh.RecoilKick then sh.RecoilKick = 0 end
        if sh.RecoilKickADS then sh.RecoilKickADS = 0 end
        if sh.AccessoriesVRecoilFactor then sh.AccessoriesVRecoilFactor = 0 end
        if sh.AccessoriesHRecoilFactor then sh.AccessoriesHRecoilFactor = 0 end
        if sh.RecoilModifierStand then sh.RecoilModifierStand = 0 end
        if sh.RecoilModifierCrouch then sh.RecoilModifierCrouch = 0 end
        if sh.RecoilModifierProne then sh.RecoilModifierProne = 0 end
        if sh.AnimationKick then sh.AnimationKick = 0 end
        if sh.GameDeviationFactor then sh.GameDeviationFactor = 0 end
        if sh.GameDeviationAccuracy then sh.GameDeviationAccuracy = 0 end
        if sh.SpreadInADS then sh.SpreadInADS = 0 end
        if sh.SpreadInHip then sh.SpreadInHip = 0 end
        if sh.BaseDeviationFactor then sh.BaseDeviationFactor = 0 end
        if sh.BaseDeviationAccuracy then sh.BaseDeviationAccuracy = 0 end
        if sh.DeviationFactor ~= nil then sh.DeviationFactor = 0 end
        if sh.DeviationAccuracy ~= nil then sh.DeviationAccuracy = 0 end
        if sh.AmmoSpreadScale ~= nil then sh.AmmoSpreadScale = 0 end
        if sh.AimSpreadScale ~= nil then sh.AimSpreadScale = 0 end
        local ri = sh.RecoilInfo
        if ri then
            pcall(function() ri.VerticalRecoilMin = 0 end)
            pcall(function() ri.VerticalRecoilMax = 0 end)
            pcall(function() ri.RecoilSpeedVertical = 0 end)
            pcall(function() ri.RecoilSpeedHorizontal = 0 end)
            pcall(function() ri.VerticalRecoveryMax = 0 end)
            pcall(function() ri.RecoilBurst = 0 end)
            pcall(function() ri.RecoilBurstSpeed = 0 end)
        end
    end)
end

if not _G._PH_STAB_LOOP then
    _G._PH_STAB_LOOP = true
    local ticker = require("common.time_ticker")
    local function stabLoop()
        pcall(ApplyStability)
        ticker.AddTimerOnce(0.05, stabLoop)
    end
    ticker.AddTimerOnce(0.3, stabLoop)
end

-- ============================ IPAD VIEW ============================
local LastFOV = -999
local function ApplyiPadFOV()
    if not CFG.iPadOn then return end
    local me = GetMyChar() ; if not IsValid(me) then return end
    pcall(function()
        if me.GetCameraComponent then
            local cam = me:GetCameraComponent()
            if IsValid(cam) then cam:SetFieldOfView(CFG.iPadFOV) end
        end
        local tp = me.ThirdPersonCameraComponent
        if IsValid(tp) then tp:SetFieldOfView(CFG.iPadTPFOV) end
    end)
    pcall(function()
        local pc = GetPC()
        if IsValid(pc) and pc.GetPlayerCameraManager then
            local pcm = pc:GetPlayerCameraManager()
            if IsValid(pcm) and pcm.SetFOV then pcm:SetFOV(CFG.iPadFOV, 0) end
        end
    end)
end

if not _G._PH_IPAD_LOOP then
    _G._PH_IPAD_LOOP = true
    local ticker = require("common.time_ticker")
    local function ipadLoop()
        local now = os.clock()
        if now - LastFOV >= CFG.iPadTick then
            LastFOV = now
            pcall(ApplyiPadFOV)
        end
        ticker.AddTimerOnce(CFG.iPadTick, ipadLoop)
    end
    ticker.AddTimerOnce(0.5, ipadLoop)
end

-- ============================ MAGIC (LIGHT) ============================
local MAGIC = {
    enabled     = true,
    tick        = 0.15,
    fire_speed  = 12000.0,
    gravity     = 0.6,
    lifespan    = 2.0,
    hit_range   = 16000.0,
    pierce      = 1,
    hit_scale   = 1.5,
    blood_scale = 1.5,
}
_G.PH_MagicConfig = MAGIC

local function _magic_get_shoot(me)
    if not IsValid(me) then return nil end
    local wm = me.WeaponManagerComponent
    if not IsValid(wm) then return nil end
    local wp = wm.CurrentWeaponReplicated
    if not IsValid(wp) then return nil end
    local ent = wp.ShootWeaponEntityComp
    if IsValid(ent) then return ent end
    ent = wp.ShootWeaponEntity_GEN_VARIABLE
    if IsValid(ent) then return ent end
    ent = wp.ShootWeaponEntity
    if IsValid(ent) then return ent end
end

local function ApplyMagic()
    if not MAGIC.enabled then return end
    local me = GetMyChar() ; if not IsValid(me) then return end
    pcall(function()
        local sh = _magic_get_shoot(me)
        if not IsValid(sh) then return end
        if sh.BulletFireSpeed ~= nil then sh.BulletFireSpeed = MAGIC.fire_speed end
        if sh.BulletGravityScale ~= nil then sh.BulletGravityScale = MAGIC.gravity end
        if sh.BulletGravityScaleCrouch ~= nil then sh.BulletGravityScaleCrouch = MAGIC.gravity end
        if sh.BulletGravityScaleProne ~= nil then sh.BulletGravityScaleProne = MAGIC.gravity end
        if sh.BulletLifeSpan ~= nil then sh.BulletLifeSpan = MAGIC.lifespan end
        if sh.BulletHitRange ~= nil then sh.BulletHitRange = MAGIC.hit_range end
        if sh.BulletDamageRange ~= nil then sh.BulletDamageRange = MAGIC.hit_range end
        if sh.BulletPierceCount ~= nil then sh.BulletPierceCount = MAGIC.pierce end
        if sh.BulletPenetrateCount ~= nil then sh.BulletPenetrateCount = MAGIC.pierce end
        if sh.ExtraHitPerformScale ~= nil then sh.ExtraHitPerformScale = MAGIC.hit_scale end
        if sh.HitEffectScale ~= nil then sh.HitEffectScale = FVector(MAGIC.hit_scale, MAGIC.hit_scale, MAGIC.hit_scale) end
        if sh.BloodEffectScale ~= nil then sh.BloodEffectScale = FVector(MAGIC.blood_scale, MAGIC.blood_scale, MAGIC.blood_scale) end
    end)
end

if not _G._PH_MAGIC_LOOP then
    _G._PH_MAGIC_LOOP = true
    local ticker = require("common.time_ticker")
    local function magicLoop()
        pcall(ApplyMagic)
        ticker.AddTimerOnce(MAGIC.tick, magicLoop)
    end
    ticker.AddTimerOnce(0.3, magicLoop)
end

-- =====================================================================
-- X HIT EFFECT — JAKO — تكبير تأثير الإصابة + سرعة الطلق
-- =====================================================================
if not _G.__JAKO_X_EFFECT then
    _G.__JAKO_X_EFFECT = true

    _G.XEffectConfig = _G.XEffectConfig or {
        enabled            = true,
        tick               = 0.3,
        extra_hit_scale    = 50.0,
        hit_effect_scale   = 15.0,
        blood_effect_scale = 15.0,
        switch_idle_time   = 0.0,
        bullet_fire_speed  = 99999.0,
    }

    local function _x_vec(s)
        local V3 = _G.FVector or import("Vector")
        if V3 then return V3(s, s, s) end
        return { X = s, Y = s, Z = s }
    end

    local function _x_resolve_player()
        local ok, GDP = pcall(require, "GameLua.GameCore.Data.GameplayData")
        if not ok or not GDP then return nil end
        local pc = GDP.GetPlayerController and GDP.GetPlayerController()
        if IsValid(pc) then
            local p
            pcall(function() p = pc:GetPlayerCharacterSafety() end)
            if IsValid(p) then return p end
        end
        local p2
        pcall(function()
            if GDP.GetPlayerCharacterSafety then p2 = GDP.GetPlayerCharacterSafety()
            elseif GDP.GetPlayerCharacter then p2 = GDP.GetPlayerCharacter() end
        end)
        if IsValid(p2) then return p2 end
        return nil
    end

    local function _x_get_shoot(player)
        if not IsValid(player) then return nil end
        local wm = player.WeaponManagerComponent
        if not IsValid(wm) then return nil end
        local wp = wm.CurrentWeaponReplicated
        if not IsValid(wp) then return nil end
        local ent = wp.ShootWeaponEntityComp
        if IsValid(ent) then return ent end
        ent = wp.ShootWeaponEntity_GEN_VARIABLE
        if IsValid(ent) then return ent end
        ent = wp.ShootWeaponEntity
        if IsValid(ent) then return ent end
        return nil
    end

    local function ApplyXHitEffect()
        local cfg = _G.XEffectConfig
        if not cfg or not cfg.enabled then return end
        pcall(function()
            local player = _x_resolve_player()
            if not IsValid(player) then return end
            local ent = _x_get_shoot(player)
            if not IsValid(ent) then return end

            if ent.ExtraHitPerformScale ~= nil then
                ent.ExtraHitPerformScale = cfg.extra_hit_scale
            end
            if ent.HitEffectScale ~= nil then
                ent.HitEffectScale = _x_vec(cfg.hit_effect_scale)
            end
            if ent.BloodEffectScale ~= nil then
                ent.BloodEffectScale = _x_vec(cfg.blood_effect_scale)
            end
            if ent.SwitchFromBackpackToIdleTime ~= nil then
                ent.SwitchFromBackpackToIdleTime = cfg.switch_idle_time
            end
            if ent.BulletFireSpeed ~= nil then
                ent.BulletFireSpeed = cfg.bullet_fire_speed
            end
        end)
    end

    local function _x_tick()
        if _G.XEffectConfig and _G.XEffectConfig.enabled then
            pcall(ApplyXHitEffect)
        end
        local ok, ticker = pcall(require, "common.time_ticker")
        if ok and ticker and ticker.AddTimerOnce then
            ticker.AddTimerOnce((_G.XEffectConfig and _G.XEffectConfig.tick) or 0.3, _x_tick)
        end
    end

    _x_tick()

    _G.XEffectReset = function()
        _G.XEffectConfig.enabled = false
        _G.__JAKO_X_EFFECT = nil
    end
end

-- =====================================================================
-- FPS UNLOCK + GRAPHICS UNLOCK — 240 FPS / 160 FOV / Ultra HD
-- All rights: JAKO
-- =====================================================================
if not _G.JAKO_FPS_ then _G.JAKO_FPS_ = {} end
if not _JAKO_FPS then _JAKO_FPS = {} end

if not _G.JakoRealNow then
    _G.JakoRealNow = function()
        if os and os.clock then return os.clock() end
        return 0
    end
end

if not _G.JakoNotify then
    _G.JakoNotify = function(msg)
        pcall(function() print("[JAKO] " .. tostring(msg)) end)
    end
end

if not _G.JakoAuthorized then
    _G.JakoAuthorized = function() return true end
end

if _G.JakoOriginalFPS == nil then _G.JakoOriginalFPS = nil end

if not _G.JakoRestoreFPS then
    _G.JakoRestoreFPS = function()
        pcall(function()
            local gi = require("client.common.ui_util").GetGameInstance()
            if gi and _G.JakoOriginalFPS then
                gi:ExecuteCMD("t.MaxFPS", tostring(_G.JakoOriginalFPS))
                gi:ExecuteCMD("r.FrameRateLimit", tostring(_G.JakoOriginalFPS))
            end
        end)
    end
end

_G.JAKO_FPS_.TargetFPS        = _G.JAKO_FPS_.TargetFPS or 240
_G.JAKO_FPS_.UnlockFPS        = _G.JAKO_FPS_.UnlockFPS or true
_G.JAKO_FPS_.EspRefreshRate   = _G.JAKO_FPS_.EspRefreshRate or 0
_JAKO_FPS.GraphicsUnlocked    = false

local function JakoInitGraphicsUnlock()
    if not JakoAuthorized() then return end
    if _JAKO_FPS.GraphicsUnlocked then return end

    pcall(function()
        local SettingCfg = require("client.logic.setting.setting_config")
        local GraphicSettingDB = require("client.slua.umg.NewSetting.GraphicsNew.GraphicSettingDB")
        if SettingCfg then
            if SettingCfg.TpViewValue then SettingCfg.TpViewValue.max = 160 end
            if SettingCfg.FpViewValue then SettingCfg.FpViewValue.max = 160 end
        end
        if GraphicSettingDB and GraphicSettingDB.TpViewValue then
            GraphicSettingDB.TpViewValue.max = 160
        end
    end)

    pcall(function()
        local logic_setting_graphics = require("client.slua.logic.setting.logic_setting_graphics")
        local GSC_FPS   = require("client.slua.umg.NewSetting.GraphicsNew.Comps.GSC_FPS")
        local GSC_FPSFT = require("client.slua.umg.NewSetting.GraphicsNew.Comps.GSC_FPSFT")
        local GraphicSettingDB = require("client.slua.umg.NewSetting.GraphicsNew.GraphicSettingDB")
        local KismetMathLibrary = import("KismetMathLibrary") or _G.KismetMathLibrary
        local FLinearColor      = import("LinearColor")      or _G.FLinearColor

        if logic_setting_graphics then
            local old_SetFPS = logic_setting_graphics.SetFPS
            function logic_setting_graphics.SetFPS(gameInstance, FPSLevel)
                if old_SetFPS then pcall(old_SetFPS, gameInstance, FPSLevel) end
                if FPSLevel == 8 then
                    if _G.JakoOriginalFPS == nil then
                        pcall(function()
                            local lib = import("STExtraBlueprintFunctionLibrary")
                            _G.JakoOriginalFPS = lib.GetConsoleVariableFloatValue("t.MaxFPS")
                        end)
                    end
                    local target = (_G.JAKO_FPS_.TargetFPS or 0) > 0 and _G.JAKO_FPS_.TargetFPS or 240
                    gameInstance:ExecuteCMD("t.MaxFPS", tostring(target))
                    gameInstance:ExecuteCMD("r.FrameRateLimit", tostring(target))
                end
            end
        end

        if GSC_FPS and GSC_FPS.__inner_impl then
            local fps_impl = GSC_FPS.__inner_impl

            function fps_impl:GetMaxFPSLevel() return 8, 8 end

            function fps_impl:InitRealSupportFPS()
                local RealSupportFPS = {}
                for i = 1, 8 do RealSupportFPS[i] = { true, true } end
                if GraphicSettingDB then
                    GraphicSettingDB:UpdateUIData(GraphicSettingDB.RealSupportFPS, RealSupportFPS, false)
                end
                return RealSupportFPS
            end

            function fps_impl:UpdateSelectedFPSState(selectedLevel)
                if not slua.isValid(self.UIRoot) then return end
                local map = { [2]=20, [3]=25, [4]=30, [5]=40, [6]=60, [7]=90, [8]=120 }
                for level = 2, 8 do
                    local name = "NodeFps" .. (map[level] or 120)
                    local widget = self.UIRoot[name]
                    if slua.isValid(widget) then
                        widget:SetIsEnabled(true)
                        pcall(function() widget:SetRenderOpacity(1.0) end)
                        local switcher = self.UIRoot["WidgetSwitcher_" .. level]
                        if slua.isValid(switcher) then
                            switcher:SetActiveWidgetIndex(level == selectedLevel and 0 or 1)
                        end
                    end
                end
            end
        end

        if GSC_FPSFT and GSC_FPSFT.__inner_impl then
            local ft_impl = GSC_FPSFT.__inner_impl
            local NMinFPS, NStep = 90, 5

            local function clamp(v, mn, mx)
                if v < mn then return mn end
                if mx < v then return mx end
                return v
            end

            local function lerp(a, b, t) return a + (b - a) * t end

            local function _getColorByPercent(start, finish, percent)
                if not FLinearColor then return nil end
                return FLinearColor(
                    lerp(start.R, finish.R, percent),
                    lerp(start.G, finish.G, percent),
                    lerp(start.B, finish.B, percent),
                    lerp(start.A, finish.A, percent)
                )
            end

            ft_impl.ShowOrHide = function(self)
                self:SelfHitTestInvisible()
                if self.InitFPSFTSwitch then self:InitFPSFTSwitch() end
            end

            ft_impl.InitFPSFTSwitch = function(self)
                local FPSFineTuneSwitch = GraphicSettingDB:GetUIData(GraphicSettingDB.FPSFineTuneSwitch)
                if self.UIRoot.Setting_Switch then
                    self.UIRoot.Setting_Switch:SetSwitcherEnable2(FPSFineTuneSwitch, true)
                end
                if self.UIRoot.CanvasPanel_8 then
                    self:SetWidgetVisible(self.UIRoot.CanvasPanel_8, FPSFineTuneSwitch)
                end
                if self.UIRoot.WidgetSwitcher_0 then
                    self.UIRoot.WidgetSwitcher_0:SetActiveWidgetIndex(2)
                end
                if self.InitFPSFTValue165 then self:InitFPSFTValue165() end
            end

            ft_impl.InitFPSFTValue165 = function(self)
                local itemRoot = self.UIRoot
                local FPSFineTuneSwitch = GraphicSettingDB:GetUIData(GraphicSettingDB.FPSFineTuneSwitch)
                local FPSFineTuneNum = 240
                if FPSFineTuneSwitch then
                    FPSFineTuneNum = GraphicSettingDB:GetUIData(GraphicSettingDB.FPSFineTuneNum) or 240
                    itemRoot.Slider_screen3:SetLocked(false)
                    if FLinearColor then
                        itemRoot.ProgressBar_screen3:SetFillColorAndOpacity(FLinearColor(1.0, 1.0, 1.0, 1.0))
                        itemRoot.Slider_screen3:SetSliderHandleColor(FLinearColor(1.0, 1.0, 1.0, 1.0))
                    end
                else
                    itemRoot.Slider_screen3:SetLocked(true)
                    if FLinearColor then
                        itemRoot.ProgressBar_screen3:SetFillColorAndOpacity(FLinearColor(1.0, 0.625, 0.6, 1))
                        itemRoot.Slider_screen3:SetSliderHandleColor(FLinearColor(1.0, 0.625, 0.6, 1.0))
                    end
                end
                local FPSFineTunePer = (FPSFineTuneNum - NMinFPS) / (240 - NMinFPS)
                itemRoot.Veihclescreen3:SetText(tostring(FPSFineTuneNum))
                itemRoot.Slider_screen3:SetValue(FPSFineTunePer)
                itemRoot.ProgressBar_screen3:SetPercent(FPSFineTunePer)
                if FLinearColor then
                    local startColor = FLinearColor(1.0, 1.0, 1.0, 1.0)
                    local midColor   = FLinearColor(1.0, 0.54, 0.11, 1.0)
                    local endColor   = FLinearColor(1.0, 0.23, 0.15, 1.0)
                    local sliderColor = FPSFineTunePer < 0.4 and startColor
                        or _getColorByPercent(midColor, endColor, (FPSFineTunePer - 0.4) / 0.6)
                    itemRoot.Slider_screen3:SetSliderHandleColor(sliderColor)
                end
            end

            ft_impl.OnFPSFTValueChange3 = function(self, FPSFineTuneNum)
                GraphicSettingDB:UpdateUIData(GraphicSettingDB.FPSFineTuneNum, FPSFineTuneNum)
                if self.InitFPSFTValue165 then self:InitFPSFTValue165() end
                if self:GetParentUI() then self:GetParentUI():SetDirty(true) end
                local gameInstance = GraphicSettingDB.GetGameInstance and GraphicSettingDB.GetGameInstance()
                if gameInstance then
                    gameInstance:ExecuteCMD("t.MaxFPS", tostring(FPSFineTuneNum))
                    gameInstance:ExecuteCMD("r.FrameRateLimit", tostring(FPSFineTuneNum))
                end
            end

            ft_impl.OnFPSFTSliderValueChange3 = function(self, value)
                if GraphicSettingDB:GetUIData(GraphicSettingDB.FPSFineTuneSwitch) and KismetMathLibrary then
                    local FPSFineTuneNum = KismetMathLibrary.FCeil(value * (240 - NMinFPS) / NStep) * NStep + NMinFPS
                    self:OnFPSFTValueChange3(clamp(FPSFineTuneNum, NMinFPS, 240))
                end
            end

            ft_impl.OnFPSFTAdd               = ft_impl.OnFPSFTAdd3
            ft_impl.OnFPSFTMinus             = ft_impl.OnFPSFTMinus3
            ft_impl.OnFPSFTAdd2              = ft_impl.OnFPSFTAdd3
            ft_impl.OnFPSFTMinus2            = ft_impl.OnFPSFTMinus3
            ft_impl.OnFPSFTSliderValueChange  = ft_impl.OnFPSFTSliderValueChange3
            ft_impl.OnFPSFTSliderValueChange2 = ft_impl.OnFPSFTSliderValueChange3
        end
    end)

    pcall(function()
        local ERQ = import("ERenderQuality")
        local GHU = require("client.slua.umg.NewSetting.GraphicsNew.GraphicHelperUtil")
        local LSG = require("client.slua.logic.setting.logic_setting_graphics")
        local GraphicSettingDB = require("client.slua.umg.NewSetting.GraphicsNew.GraphicSettingDB")
        local GraphicConst = require("client.slua.umg.NewSetting.GraphicsNew.GraphicConst")

        if type(GHU) == "table" and not GHU.JAKO_1 then
            GHU.JAKO_1 = true
            GHU.GetEffectiveQuality = function(targetQuality) return targetQuality end
        end

        if type(LSG) == "table" and not LSG.JAKO_1 then
            LSG.JAKO_1 = true
            LSG.MountQualityPak = function(renderQuality)
                if renderQuality == ERQ.ULTRAHIGHDEFINITION then
                    pcall(LSG.MountPakFile)
                else
                    pcall(LSG.UnmountPakFile)
                end
            end
        end

        local GSC_Quality = require("client.slua.umg.NewSetting.GraphicsNew.Comps.GSC_Quality")
        local q_impl = GSC_Quality and rawget(GSC_Quality, "__inner_impl")
        if q_impl and not q_impl.JAKO_1 then
            q_impl.JAKO_1 = true

            q_impl.OnClickQuality = function(self, quality)
                pcall(function()
                    if _G.sound_config then self:PlayAudio(_G.sound_config.click_v1) end
                end)
                if not GHU.CanChangeArtQuality(quality) then return end
                local function apply(bSave)
                    if not slua.isValid(self.UIRoot) then return end
                    GraphicSettingDB:UpdateSelectedQuality(quality)
                    self:UpdateUI()
                    if bSave then self:GetParentUI():SaveQualityAndFPS() end
                    self:GetParentUI():SetDirty(true)
                end
                if quality == ERQ.VERYSMOOTH then
                    apply(false)
                    return
                end
                local FPSLevel = GraphicSettingDB:GetUIData(GraphicSettingDB.SelectedFPS)
                if (quality == ERQ.HIGHDEFINITIONPLUS or quality == ERQ.ULTRAHIGHDEFINITION
                    or quality == ERQ.HIGHDEFINITION) and FPSLevel == GraphicConst.FPSLevelDef.FPS60
                    or FPSLevel >= GraphicConst.FPSLevelDef.FPS90 then
                    self:ChangeQualityAndFPSConfirm(function() apply(true) end)
                else
                    apply(false)
                end
            end

            local old_UD = q_impl.UpdateDownload
            q_impl.UpdateDownload = function(self, ...)
                if old_UD then pcall(old_UD, self, ...) end
                pcall(function()
                    local gi = slua_GameFrontendHUD:GetGameInstance()
                    if not gi or gi:GetDeviceMaxSupportLevel() >= ERQ.ULTRAHIGHDEFINITION then return end
                    if not GameStatus.IsInLobbyOrMainCity() then return end
                    local PufferConst = require("client.slua.logic.download.puffer_const")
                    local cdh = require("client.slua.common.common_download_handler")
                    cdh.CreateDownloadUIReturnUIBase(
                        PufferConst.ENUM_DownloadType.RES,
                        { "res_baltichd" },
                        self, self.UIRoot.Panel_SuperHigh,
                        { showProgress = true, pos = FVector2D(6, -6), size = 20 }
                    )
                end)
            end
        end

        local GSC_HDR = require("client.slua.umg.NewSetting.GraphicsNew.Comps.GSC_HDR_Item")
        local h_impl = GSC_HDR and rawget(GSC_HDR, "__inner_impl")
        if h_impl and not h_impl.JAKO_1 then
            h_impl.JAKO_1 = true

            h_impl.trySetQuality = function(self, quality, toggleIndex, isFight)
                if not GHU.CanChangeArtQuality(quality) then return end
                local function inner()
                    if isFight then self.curSelectedQuality_Fight = quality
                    else self.curSelectedQuality = quality end
                    self:UpdateHDRQualityAndFPS(quality, isFight)
                    self:switchToggle(toggleIndex, isFight)
                    self:GetParentUI():SetDirty(true)
                end
                if isFight and (quality == ERQ.HIGHDEFINITIONPLUS or quality == ERQ.ULTRAHIGHDEFINITION) then
                    local CommonMsgBoxMgr = require("client.slua.logic.common.logic_common_msg_box")
                    local LU = _G.LocUtil
                    CommonMsgBoxMgr.Show(2,
                        LU and LU.GetLocalizeResStr(101001) or "",
                        LU and LU.GetLocalizeResStr(200000455) or "",
                        inner)
                else
                    inner()
                end
            end
        end

        JakoUltraHDEnsurePak = function()
            pcall(function()
                if _JAKO_FPS.UltraPakRequested then return end
                local cfg = slua_GameFrontendHUD and slua_GameFrontendHUD:GetUserSettings()
                if not cfg or (cfg.BattleRenderQuality ~= ERQ.ULTRAHIGHDEFINITION
                    and cfg.LobbyRenderQuality ~= ERQ.ULTRAHIGHDEFINITION) then
                    return
                end
                local PufferConst = require("client.slua.logic.download.puffer_const")
                local PM = require("client.slua.logic.download.puffer.puffer_manager")
                local st = PM.GetState(PufferConst.ENUM_DownloadType.RES, { "res_baltichd" })
                if st == PufferConst.ENUM_DownloadState.Done then
                    _JAKO_FPS.UltraPakRequested = true
                    return
                end
                _JAKO_FPS.UltraPakRequested = true
                PM.Download(PufferConst.ENUM_DownloadType.RES, { "res_baltichd" }, "JAKOUltraHD", function() end)
            end)
        end
    end)

    _JAKO_FPS.GraphicsUnlocked = true
end

_G.JakoEnforceFPS = function()
    local now = _G.JakoRealNow()
    if now - (_JAKO_FPS.LastFPSEnforce or 0) < 2 then return end
    _JAKO_FPS.LastFPSEnforce = now

    local hud = slua_GameFrontendHUD
    local cfg = hud and hud:GetUserSettings()
    if not cfg then return end

    if cfg.BattleFPS ~= 8 then
        pcall(function() hud:BeginModifyUserSettings() end)
        cfg.BattleFPS = 8
        pcall(function() hud:FinishModifyUserSettings() end)
    end

    local lib = import("STExtraBlueprintFunctionLibrary")
    local cur = lib and lib.GetConsoleVariableFloatValue("t.MaxFPS") or 0
    local target = tonumber(_G.JAKO_FPS_.TargetFPS) or 0
    if target <= 0 then target = 240 end
    if _G.JakoOriginalFPS == nil then _G.JakoOriginalFPS = cur end

    if math.abs(cur - target) > 0.1 then
        local gi = require("client.common.ui_util").GetGameInstance()
        if gi then
            gi:ExecuteCMD("t.MaxFPS", tostring(target))
            gi:ExecuteCMD("r.FrameRateLimit", tostring(target))
        end
    end
end

JakoStartUnlock = function()
    if _G.JAKO_FPS_.UnlockFPS then
        pcall(JakoInitGraphicsUnlock)
        pcall(_G.JakoEnforceFPS)
    end
end

pcall(JakoStartUnlock)

if not JakoMaintenanceTimer then
    JakoMaintenanceTimer = true

    local function maint_once()
        if _G.JAKO_FPS_.UnlockFPS then
            if not (_JAKO_FPS and _JAKO_FPS.GraphicsUnlocked) then pcall(JakoInitGraphicsUnlock) end
            if JakoUltraHDEnsurePak then pcall(JakoUltraHDEnsurePak) end
            pcall(_G.JakoEnforceFPS)
        end
    end

    local started = false
    pcall(function()
        local scheduler = _G.Scheduler or _G.Timer or nil
        if scheduler and scheduler.Add then
            scheduler.Add(2.0, maint_once, true)
            started = true
        end
    end)

    if not started then
        pcall(function()
            local ok, ticker = pcall(require, "common.time_ticker")
            if ok and ticker and ticker.AddTimerOnce then
                local function loop()
                    maint_once()
                    ticker.AddTimerOnce(2.0, loop)
                end
                ticker.AddTimerOnce(2.0, loop)
                started = true
            end
        end)
    end
end

_G.JakoFPSReset = function()
    pcall(function()
        if _G.JakoRestoreFPS then _G.JakoRestoreFPS() end
    end)
    _G.JAKO_FPS_.UnlockFPS = false
end

-- ══════════════════════════════════════════════════════════════════════════════
-- JAKO PIXEL PIPELINE (encode_rects / store_fixed)
-- ══════════════════════════════════════════════════════════════════════════════
if not _G.ImagePipeline then
    local IP = {}

    function IP.encode_rects(index_grid, W, H)
        local rows = {}
        for y = 1, H do
            local runs = {}
            local x = 1
            while x <= W do
                local idx = index_grid[y][x]
                local w = 1
                while x + w <= W and index_grid[y][x + w] == idx do w = w + 1 end
                runs[#runs + 1] = { x = x, w = w, idx = idx }
                x = x + w
            end
            rows[y] = runs
        end
        local rects = {}
        local active = {}
        for y = 1, H do
            local new_active = {}
            for _, run in ipairs(rows[y]) do
                if run.idx > 0 then
                    local key = run.x .. "_" .. run.w .. "_" .. run.idx
                    local prev = active[key]
                    if prev and prev.row + prev.h == y then
                        prev.h = prev.h + 1
                        new_active[key] = prev
                    else
                        if prev then rects[#rects + 1] = prev end
                        new_active[key] = { row = y, col = run.x, w = run.w, h = 1, idx = run.idx }
                    end
                end
            end
            for k, v in pairs(active) do
                if not new_active[k] then rects[#rects + 1] = v end
            end
            active = new_active
        end
        for _, v in pairs(active) do rects[#rects + 1] = v end
        table.sort(rects, function(a, b)
            if a.row ~= b.row then return a.row < b.row end
            return a.col < b.col
        end)
        return rects
    end

    function IP.store_fixed(grid, pal, bg_idx, W, H, z, varName)
        local rects = IP.encode_rects(grid, W, H)
        _G[varName .. "_PAL"] = pal
        _G[varName .. "_BG"]  = pal[bg_idx or 1]
        _G[varName]           = rects
        _G[varName .. "_W"]   = W
        _G[varName .. "_H"]   = H
        _G[varName .. "_Z"]   = z or 20
        return rects
    end

    _G.ImagePipeline = IP
    print("[JAKO] ImagePipeline installed")
end

-- ══════════════════════════════════════════════════════════════════════════════
-- JAKO GUITAR IMAGE — 96x54, 20 colors, RLE rects
-- ══════════════════════════════════════════════════════════════════════════════
if not _G.__JAKO_GUITAR_IMG then
    _G.__JAKO_GUITAR_IMG = true

    local W, H = 96, 54

    local PAL = {
        {  13/255,   7/255,  22/255 },
        {  23/255,  10/255,  38/255 },
        {  48/255,  17/255,  84/255 },
        {  86/255,  30/255, 138/255 },
        {  10/255,   7/255,  14/255 },
        {  46/255,  32/255,  76/255 },
        {  15/255,  11/255,  19/255 },
        {  60/255,  46/255,  78/255 },
        { 208/255, 160/255, 152/255 },
        { 136/255,  94/255, 100/255 },
        { 255/255,  28/255,  44/255 },
        { 255/255, 150/255, 150/255 },
        { 126/255,  10/255,  26/255 },
        { 226/255,  28/255,  44/255 },
        {  26/255,   8/255,  14/255 },
        { 176/255,  22/255,  38/255 },
        {  34/255,  18/255,  26/255 },
        { 162/255, 136/255, 148/255 },
        { 170/255, 100/255, 225/255 },
        { 244/255, 238/255, 242/255 },
    }

    local function paint()
        local g = {}
        for y = 1, H do
            g[y] = {}
            for x = 1, W do g[y][x] = 1 end
        end

        local function setp(x, y, i)
            x, y = math.floor(x + 0.5), math.floor(y + 0.5)
            if x >= 1 and x <= W and y >= 1 and y <= H then g[y][x] = i end
        end

        local function ell(cx, cy, rx, ry, i)
            local y0, y1 = math.floor(cy - ry), math.ceil(cy + ry)
            local x0, x1 = math.floor(cx - rx), math.ceil(cx + rx)
            for y = y0, y1 do
                for x = x0, x1 do
                    if x >= 1 and x <= W and y >= 1 and y <= H then
                        local dx = (x - cx) / rx
                        local dy = (y - cy) / ry
                        if dx * dx + dy * dy <= 1 then g[y][x] = i end
                    end
                end
            end
        end

        local function rect(x0, y0, w, h, i)
            for y = y0, y0 + h - 1 do
                for x = x0, x0 + w - 1 do
                    if x >= 1 and x <= W and y >= 1 and y <= H then g[y][x] = i end
                end
            end
        end

        local function line(x1, y1, x2, y2, i, t)
            t = t or 1
            local steps = math.max(math.abs(x2 - x1), math.abs(y2 - y1), 1)
            for s = 0, steps do
                local f = s / steps
                local x = math.floor(x1 + (x2 - x1) * f + 0.5)
                local y = math.floor(y1 + (y2 - y1) * f + 0.5)
                for dy = 0, t - 1 do
                    for dx = 0, t - 1 do
                        setp(x + dx, y + dy, i)
                    end
                end
            end
        end

        ell(66, 30, 40, 40, 2)
        ell(42, 44, 18, 14, 3)
        ell(46, 48, 10,  8, 4)
        ell(93, 34,  8, 14, 3)
        ell(94, 50,  8,  8, 4)
        ell(68,  8, 14,  8, 3)

        ell(80, 22, 5, 5, 13); ell(81, 21, 3, 3, 14)
        ell(85, 14, 3, 3, 13); setp(86, 13, 14)
        ell(93, 31, 3, 5, 13); ell(93, 33, 2, 2, 14)
        ell(88, 44, 4, 3, 13); ell(90, 44, 2, 2, 14)
        ell(61, 51, 4, 3, 13); ell(62, 52, 2, 2, 14)
        ell(58, 16, 3, 4, 13); setp(57, 15, 14)
        ell(72,  3, 3, 2, 13)

        math.randomseed(20241226)
        for i = 1, 70 do
            local sx = math.random(28, W)
            local sy = math.random(2, H - 2)
            if g[sy][sx] <= 4 then
                g[sy][sx] = (i % 4 == 0) and 14 or 13
            end
        end

        ell(66, 10, 10, 8, 5)
        ell(62,  5,  5, 4, 5)
        ell(70,  4,  5, 4, 5)
        ell(58, 10,  4, 5, 5)
        ell(74,  9,  4, 5, 5)
        ell(77, 13,  3, 4, 5)
        ell(55, 13,  2, 3, 5)
        ell(68,  3, 4, 2, 6)
        ell(73,  5, 3, 3, 6)
        line(75, 3, 81, 11, 19, 1)
        line(80, 12, 80, 17, 19, 1)

        ell(68, 24, 15,  6, 7)
        ell(68, 35, 13, 10, 7)
        ell(70, 47, 13,  8, 7)

        line(54, 22, 52, 33, 7, 6)
        line(52, 33, 55, 43, 7, 6)
        line(55, 23, 53, 32, 8, 1)
        line(82, 22, 86, 34, 7, 6)
        line(85, 35, 79, 35, 7, 5)
        line(83, 23, 87, 33, 8, 1)
        line(86, 23, 89, 32, 19, 1)

        ell(67, 27, 3, 6, 5)
        line(64, 18, 67, 25, 8, 1)
        line(71, 18, 68, 25, 8, 1)
        line(61, 21, 65, 32, 8, 1)
        line(73, 21, 69, 32, 8, 1)
        line(76, 19, 83, 25, 8, 1)
        line(79, 17, 85, 24, 19, 1)
        rect(63, 52, 13, 1, 8)

        rect(65, 16, 4, 3, 10)
        rect(66, 16, 2, 2, 9)
        ell(66, 11, 5, 5, 9)
        ell(62, 12, 2, 3, 10)
        ell(66, 15, 3, 2, 9)

        ell(61,  9, 4, 5, 5)
        ell(58, 12, 3, 4, 5)
        line(65, 4, 65, 9, 5, 1)
        ell(68,  6, 3, 3, 5)
        ell(60, 15, 2, 3, 5)

        rect(67, 10, 5, 1, 5)
        rect(68, 11, 3, 1, 11)
        rect(69, 11, 1, 1, 12)
        setp(67, 12, 13); setp(71, 12, 13)
        rect(62, 12, 2, 1, 5)
        rect(65, 14, 3, 1, 10)

        ell(58, 47, 10, 7, 15)
        ell(62, 40,  4, 4, 15)
        ell(52, 51,  5, 4, 15)
        ell(58, 53,  9, 4, 15)
        ell(55, 49, 4, 3, 16)
        ell(60, 44, 3, 3, 16)
        line(58, 40, 66, 45, 16, 1)
        ell(62, 45, 4, 3, 17)
        rect(57, 48, 3, 2, 8)

        ell(56, 43, 3, 3, 9)
        ell(55, 44, 2, 2, 10)
        line(54, 42, 57, 45, 10, 1)

        line(63, 43, 91, 25, 17, 4)
        line(63, 42, 91, 24, 8, 1)
        for i = 0, 12 do
            local f = i / 12
            setp(63 + (91 - 63) * f, 43 + (25 - 43) * f, 18)
        end
        line(61, 45, 92, 26, 18, 1)

        ell(78, 35, 3, 2.5, 9)
        line(76, 34, 80, 36, 10, 1)
        ell(79, 36, 1.5, 1.5, 10)

        ell(92, 25, 4, 4, 15)
        ell(93, 25, 3, 3, 16)
        setp(95, 22, 18); setp(96, 23, 18)
        setp(96, 25, 18); setp(95, 28, 18)

        ell(51, 49, 2, 3, 14)
        ell(51, 50, 1, 2, 20)
        setp(50, 47, 14); setp(52, 47, 14)

        line(55, 49, 58, 47, 20, 2)
        setp(55, 50, 20); setp(57, 50, 20)
        line(59, 47, 61, 46, 20, 2)
        line(62, 46, 65, 44, 20, 2)
        ell(66, 44, 1.2, 1.2, 20)

        ell(70, 52, 2, 1, 13)
        setp(74, 53, 14)
        ell(88, 36, 2, 2, 13)

        return g
    end

    local rects = _G.ImagePipeline.encode_rects(paint(), W, H)

    _G.JAKO_PAL = PAL
    _G.JAKO_BG  = PAL[1]
    _G.JAKO     = rects
    _G.JAKO_W   = W
    _G.JAKO_H   = H
    _G.JAKO_Z   = 20

    print(string.format("[JAKO] image %dx%d, %d rects, %d colors", W, H, #rects, #PAL))
end

-- ══════════════════════════════════════════════════════════════════════════════
-- DrawBanner
-- ══════════════════════════════════════════════════════════════════════════════
if not _G.__PIXEL_RENDER then
    _G.__PIXEL_RENDER = true

    local _FC2 = _G.FLinearColor or import("LinearColor")
    local _V22 = _G.FVector2D    or import("Vector2D")
    local function _mkc2(r, g, b, a)
        if _FC2 then return _FC2(r, g, b, a or 1) end
        return { R = r, G = g, B = b, A = a or 1 }
    end
    local function _v22(x, y)
        if _V22 then return _V22(x, y) end
        return { X = x, Y = y }
    end
    local function _vk2(o)
        if o == nil then return false end
        if slua and slua.isValid then
            local ok, r = pcall(slua.isValid, o)
            return ok and r == true
        end
        return true
    end

    function _G.DrawBanner(parent, px, py, w, h, z, varName)
        varName = varName or "JAKO"
        local pal = _G[varName .. "_PAL"]
        local bg  = _G[varName .. "_BG"]
        local rcs = _G[varName]
        local W   = _G[varName .. "_W"] or 96
        local H   = _G[varName .. "_H"] or 54
        local Z   = z or _G[varName .. "_Z"] or 20

        if not pal or not rcs then
            print("[JAKO] missing tables for", varName)
            return nil
        end
        local cv = parent
        if not _vk2(cv) then return nil end

        local scaleX = (w and w > 0) and (w / W) or 1
        local scaleY = (h and h > 0) and (h / H) or 1
        px = px or 0
        py = py or 0

        local out = {}

        if bg then
            local b = nil
            pcall(function() b = CGame:NewObjectFromPath("/Script/UMG.Border", cv) end)
            if _vk2(b) then
                pcall(function()
                    b:SetBrushColor(_mkc2(bg[1], bg[2], bg[3], 1))
                    b:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
                end)
                local s
                pcall(function() s = cv:AddChildToCanvas(b) end)
                if s then
                    pcall(function()
                        s:SetAutoSize(false)
                        s:SetPosition(_v22(px, py))
                        s:SetSize(_v22(W * scaleX, H * scaleY))
                        s:SetZOrder(Z)
                    end)
                    out[#out + 1] = b
                end
            end
        end

        for i = 1, #rcs do
            local r = rcs[i]
            if r then
                local c = pal[r.idx] or { 1, 1, 1 }
                local b = nil
                pcall(function() b = CGame:NewObjectFromPath("/Script/UMG.Border", cv) end)
                if _vk2(b) then
                    pcall(function()
                        b:SetBrushColor(_mkc2(c[1], c[2], c[3], 1))
                        b:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
                    end)
                    local s
                    pcall(function() s = cv:AddChildToCanvas(b) end)
                    if s then
                        pcall(function()
                            s:SetAutoSize(false)
                            s:SetPosition(_v22(px + (r.col - 1) * scaleX, py + (r.row - 1) * scaleY))
                            s:SetSize(_v22(math.max(1, r.w * scaleX + 0.5), math.max(1, r.h * scaleY + 0.5)))
                            s:SetZOrder(Z + 1)
                        end)
                        out[#out + 1] = b
                    end
                end
            end
        end

        return out
    end

    print("[JAKO] DrawBanner installed")
end

-- ══════════════════════════════════════════════════════════════════════════════
-- [PURPLE MENU] ازريرو مود — 5 toggles (green/red ✕) + gold-corner badge
-- ══════════════════════════════════════════════════════════════════════════════
if not _G.__PH_PURPLE_MENU then
    _G.__PH_PURPLE_MENU = true

    local C = {
        glow      = {  80,  20, 140, 170 },
        outer     = { 130,  45, 210, 255 },
        rim       = { 190, 110, 255, 255 },
        deep      = {  18,   5,  34, 250 },
        deep2     = {  28,   9,  50, 250 },
        header1   = {  86,  20, 146, 255 },
        header2   = { 148,  54, 226, 255 },
        gold      = { 240, 196,  80, 255 },
        goldDim   = { 170, 120,  40, 255 },
        row       = {  34,  10,  58, 160 },
        rowEdge   = { 110,  50, 170, 130 },
        pillOnBg  = {  26,  74,  46, 245 },
        pillOffBg = {  78,  22,  28, 245 },
        glowOn    = {  90, 255, 150, 230 },
        glowOff   = { 255,  80,  80, 230 },
        xOn       = {  96, 255, 150, 255 },
        xOff      = { 255,  84,  84, 255 },
        text      = { 252, 246, 255, 255 },
        sub       = { 205, 175, 235, 230 },
        trans     = {   0,   0,   0,   0 },
    }

    local _SC = import("SlateColor") or import("/Script/SlateCore/SlateColor")
    local function sc(c)
        local lc = KC(c[1]/255, c[2]/255, c[3]/255, (c[4] or 255)/255)
        if _SC then return _SC(lc) end
        return lc
    end
    local function mix(a, b, t)
        local aa, ab = a[4] or 255, b[4] or 255
        return {
            math.floor(a[1] + (b[1] - a[1]) * t + 0.5),
            math.floor(a[2] + (b[2] - a[2]) * t + 0.5),
            math.floor(a[3] + (b[3] - a[3]) * t + 0.5),
            math.floor(aa   + (ab   - aa  ) * t + 0.5),
        }
    end

    local ITEMS = {
        { key="line",  label="الخط الأحمر",   get=function() return CFG.Enabled end,
          set=function(v) CFG.Enabled = v end },
        { key="ipad",  label="منظور الايباد", get=function() return CFG.iPadOn end,
          set=function(v) CFG.iPadOn = v end },
        { key="magic", label="مجك",           get=function() return MAGIC.enabled end,
          set=function(v) MAGIC.enabled = v end },
        { key="stab",  label="ثبات السلاح",   get=function() return _G.PH_FLAGS.stab end,
          set=function(v) _G.PH_FLAGS.stab = v end },
        { key="xeff",  label="تأثير الإصابة", get=function()
              return _G.XEffectConfig and _G.XEffectConfig.enabled or false
          end,
          set=function(v)
              if _G.XEffectConfig then _G.XEffectConfig.enabled = v end
          end },
    }

    local M = { built=false, visible=true, canvas=nil, widgets={}, pills={}, goldLine=nil }

    local function addW(w, kind)
        if IsValid(w) then M.widgets[#M.widgets + 1] = { w = w, k = kind or "border" } end
        return w
    end

    local function mkBorder(cv, x, y, w, h, col, z)
        local b
        pcall(function() b = CGame:NewObjectFromPath("/Script/UMG.Border", cv) end)
        if not IsValid(b) then return nil end
        pcall(function()
            b:SetBrushColor(KC(col[1]/255, col[2]/255, col[3]/255, (col[4] or 255)/255))
            b:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
        end)
        local s
        pcall(function() s = cv:AddChildToCanvas(b) end)
        if s then
            pcall(function() s:SetAutoSize(false) end)
            pcall(function() s:SetPosition(V2(x, y)) end)
            pcall(function() s:SetSize(V2(w, h)) end)
            pcall(function() s:SetZOrder(z or 9900) end)
        end
        return addW(b, "border")
    end

    local function mkText(cv, x, y, w, h, txt, col, sz, ah, av, z, bold)
        local t
        pcall(function() t = CGame:NewObjectFromPath("/Script/UMG.TextBlock", cv) end)
        if not IsValid(t) then return nil end
        pcall(function()
            t:SetText(txt)
            t:SetWidgetVisibility(UEnums.ESlateVisibility.HitTestInvisible)
            if t.Font then
                local f = t.Font
                f.Size = sz or 14
                if bold then f.TypefaceFontName = "Bold" end
                t.Font = f
            end
            t:SetColorAndOpacity(sc(col))
        end)
        local s
        pcall(function() s = cv:AddChildToCanvas(t) end)
        if s then
            pcall(function() s:SetAutoSize(false) end)
            pcall(function() s:SetPosition(V2(x, y)) end)
            pcall(function() s:SetSize(V2(w, h)) end)
            pcall(function() s:SetAlignment(V2(ah or 0, av or 0.5)) end)
            pcall(function() s:SetZOrder(z or 9901) end)
        end
        return addW(t, "text")
    end

    local function mkButton(cv, x, y, w, h, col, cb, z)
        local b
        pcall(function() b = CGame:NewObjectFromPath("/Script/UMG.Button", cv) end)
        if not IsValid(b) then return nil end
        pcall(function()
            b:SetBackgroundColor(KC(col[1]/255, col[2]/255, col[3]/255, (col[4] or 255)/255))
            b.bIsFocusable = false
            b.IsFocusable = false
        end)
        pcall(function() b.OnPressed:Add(function() cb() end) end)
        local s
        pcall(function() s = cv:AddChildToCanvas(b) end)
        if s then
            pcall(function() s:SetAutoSize(false) end)
            pcall(function() s:SetPosition(V2(x, y)) end)
            pcall(function() s:SetSize(V2(w, h)) end)
            pcall(function() s:SetZOrder(z or 9903) end)
        end
        return addW(b, "button")
    end

    local function mkGradientH(cv, x, y, w, h, c1, c2, steps, z)
        local sw = w / steps
        for i = 0, steps - 1 do
            local col = mix(c1, c2, steps > 1 and (i / (steps - 1)) or 0)
            mkBorder(cv, math.floor(x + sw * i), y, math.ceil(sw) + 1, h, col, z)
        end
    end

    local function mkCorners(cv, x, y, w, h, arm, thick, col, z)
        mkBorder(cv, x,               y,               arm,   thick, col, z)
        mkBorder(cv, x,               y,               thick, arm,   col, z)
        mkBorder(cv, x + w - arm,     y,               arm,   thick, col, z)
        mkBorder(cv, x + w - thick,   y,               thick, arm,   col, z)
        mkBorder(cv, x,               y + h - thick,   arm,   thick, col, z)
        mkBorder(cv, x,               y + h - arm,     thick, arm,   col, z)
        mkBorder(cv, x + w - arm,     y + h - thick,   arm,   thick, col, z)
        mkBorder(cv, x + w - thick,   y + h - arm,     thick, arm,   col, z)
    end

    local function setVisible(v)
        M.visible = v
        for i = 1, #M.widgets do
            local e = M.widgets[i]
            if IsValid(e.w) then
                local vis = UEnums.ESlateVisibility.SelfHitTestInvisible
                if e.k == "button" then vis = UEnums.ESlateVisibility.Visible end
                if not v then vis = UEnums.ESlateVisibility.Collapsed end
                pcall(function() e.w:SetWidgetVisibility(vis) end)
            end
        end
    end

    local function updatePill(key)
        local p = M.pills[key]
        if not p then return end
        local on = p.item.get() and true or false

        local bgCol   = on and C.pillOnBg  or C.pillOffBg
        local glowCol = on and C.glowOn    or C.glowOff
        local xCol    = on and C.xOn       or C.xOff

        if IsValid(p.g) then
            pcall(function()
                p.g:SetBrushColor(KC(glowCol[1]/255, glowCol[2]/255, glowCol[3]/255, (glowCol[4] or 255)/255))
            end)
        end
        if IsValid(p.w) then
            pcall(function()
                p.w:SetBrushColor(KC(bgCol[1]/255, bgCol[2]/255, bgCol[3]/255, (bgCol[4] or 255)/255))
            end)
        end
        if p.txt and IsValid(p.txt) then
            pcall(function() p.txt:SetText("✕") end)
            pcall(function() p.txt:SetColorAndOpacity(sc(xCol)) end)
        end
    end

    local function clearMenu()
        for i = 1, #M.widgets do
            local e = M.widgets[i]
            if IsValid(e.w) then
                pcall(function() e.w:RemoveFromParent() end)
                pcall(function() e.w:ConditionalBeginDestroy() end)
            end
        end
        M.widgets = {} ; M.pills = {} ; M.built = false ; M.goldLine = nil
    end

    local function buildMenu()
        local cv = GetCanvas()
        if not cv then return false end
        if M.built and M.canvas == cv then return true end

        clearMenu()
        M.canvas = cv

        local X, Y = 70, 130
        local W, H = 820, 500
        local HdH = 66
        local FootH = 44
        local PadT = 22
        local RowH = 60
        local RowGap = 16
        local ColW = 360
        local ColGap = 24

        mkBorder(cv, X - 8, Y - 8, W + 16, H + 16, C.glow, 9884)
        mkBorder(cv, X - 4, Y - 4, W + 8,  H + 8,  C.outer, 9886)
        mkBorder(cv, X - 1, Y - 1, W + 2,  H + 2,  C.rim, 9887)
        mkBorder(cv, X,     Y,     W,      H,      C.deep, 9889)
        mkBorder(cv, X + 4, Y + 4, W - 8,  H - 8,  C.deep2, 9889)
        mkBorder(cv, X + 5, Y + 5, W - 10, H - 10, C.deep, 9890)

        mkCorners(cv, X - 4, Y - 4, W + 8, H + 8, 30, 3, C.gold, 9899)

        mkGradientH(cv, X, Y, W, HdH, C.header1, C.header2, 28, 9891)
        mkBorder(cv, X, Y + HdH - 2, W, 2, C.gold, 9892)
        M.goldLine = mkBorder(cv, X, Y + HdH, W, 1, C.goldDim, 9892)

        mkText(cv, X, Y + 2, W, 34, "✦  ازريرو مود  ✦", C.text, 25, 0.5, 0.5, 9900, true)
        mkText(cv, X, Y + 34, W, 22, "✦ JAKO ✦", C.sub, 14, 0.5, 0.5, 9901, true)

        mkButton(cv, X + W - 42, Y + 10, 32, 32, C.trans, function() setVisible(false) end, 9904)
        mkText(cv, X + W - 42, Y + 10, 32, 32, "✕", C.text, 20, 0.5, 0.5, 9905, true)

        local imgVar = _G.PH_MENU_IMG_VAR or "JAKO"
        local banner = _G.DrawBanner and _G.DrawBanner(
            cv,
            X + 5, Y + HdH + 2,
            W - 10, H - HdH - FootH - 4,
            9890, imgVar
        )
        if banner then
            for i = 1, #banner do
                M.widgets[#M.widgets + 1] = { w = banner[i], k = "border" }
            end
        end

        for i = 1, #ITEMS do
            local it = ITEMS[i]
            local colIdx = (i - 1) % 2
            local rowIdx = math.floor((i - 1) / 2)
            local rx = X + 20 + colIdx * (ColW + ColGap)
            local ry = Y + HdH + PadT + rowIdx * (RowH + RowGap)

            mkBorder(cv, rx, ry, ColW, RowH, C.row, 9893)
            mkBorder(cv, rx, ry, 4, RowH, C.goldDim, 9894)
            mkBorder(cv, rx, ry, ColW, 1, C.rowEdge, 9894)
            mkBorder(cv, rx, ry + RowH - 1, ColW, 1, C.rowEdge, 9894)
            mkText(cv, rx + 18, ry, ColW - 96, RowH, it.label, C.text, 17, 0, 0.5, 9895, true)

            local glow = mkBorder(cv, rx + ColW - 50, ry + (RowH - 34) * 0.5, 42, 34, C.trans, 9896)
            local pill = mkBorder(cv, rx + ColW - 46, ry + (RowH - 30) * 0.5, 34, 30, C.pillOnBg, 9897)
            local xtxt = mkText(cv, rx + ColW - 46, ry + (RowH - 30) * 0.5, 34, 30,
                                "✕", C.xOn, 20, 0.5, 0.5, 9898, true)

            M.pills[it.key] = { w = pill, g = glow, txt = xtxt, item = it }

            mkButton(cv, rx, ry, ColW, RowH, C.trans, function()
                local cur = it.get() and true or false
                it.set(not cur)
                updatePill(it.key)
            end, 9899)

            updatePill(it.key)
        end

        local fy = Y + H - FootH
        mkBorder(cv, X, fy, W, 2, C.gold, 9894)
        mkText(cv, X + 16, fy, 200, FootH, "v4.5", C.goldDim, 11, 0, 0.5, 9895, true)
        mkText(cv, X + 80, fy, W - 100, FootH, "JAKO ✦ جميع الحقوق محفوظة", C.sub, 12, 1, 0.5, 9895, false)

        M.built = true
        setVisible(M.visible)
        return true
    end

    -- ══════════════════════════════════════════════════════════════════════════
    -- reopen badge — dark block + gold corner brackets + ✦ JAKO ✦
    -- ══════════════════════════════════════════════════════════════════════════
    local reopenBtn, reopenTxt, reopenFrame = nil, nil, nil
    local reopenParts = {}

    local function clearReopenParts()
        for i = #reopenParts, 1, -1 do
            local w = reopenParts[i]
            if IsValid(w) then
                pcall(function() w:RemoveFromParent() end)
                pcall(function() w:ConditionalBeginDestroy() end)
            end
            reopenParts[i] = nil
        end
        reopenBtn = nil ; reopenTxt = nil ; reopenFrame = nil
    end

    local function ensureReopen()
        local cv = GetCanvas()
        if not cv then return end
        if IsValid(reopenBtn) then return end

        clearReopenParts()

        local BX, BY, BW, BH = 10, 10, 104, 40

        local function mkB(x, y, w, h, col, z)
            local b
            pcall(function() b = CGame:NewObjectFromPath("/Script/UMG.Border", cv) end)
            if not IsValid(b) then return nil end
            pcall(function()
                b:SetBrushColor(KC(col[1]/255, col[2]/255, col[3]/255, (col[4] or 255)/255))
                b:SetWidgetVisibility(UEnums.ESlateVisibility.SelfHitTestInvisible)
            end)
            local s
            pcall(function() s = cv:AddChildToCanvas(b) end)
            if s then
                pcall(function()
                    s:SetAutoSize(false)
                    s:SetPosition(V2(x, y))
                    s:SetSize(V2(w, h))
                    s:SetZOrder(z)
                end)
                reopenParts[#reopenParts + 1] = b
            end
            return b
        end

        mkB(BX - 3, BY - 3, BW + 6, BH + 6, C.glow, 9946)
        mkB(BX - 1, BY - 1, BW + 2, BH + 2, C.goldDim, 9947)
        reopenFrame = mkB(BX, BY, BW, BH, C.deep, 9948)
        mkB(BX + 2, BY + 1, BW - 4, 1, C.goldDim, 9949)

        local arm, th = 12, 2
        mkB(BX,               BY,               arm, th, C.gold, 9952)
        mkB(BX,               BY,               th, arm, C.gold, 9952)
        mkB(BX + BW - arm,    BY,               arm, th, C.gold, 9952)
        mkB(BX + BW - th,     BY,               th, arm, C.gold, 9952)
        mkB(BX,               BY + BH - th,     arm, th, C.gold, 9952)
        mkB(BX,               BY + BH - arm,    th, arm, C.gold, 9952)
        mkB(BX + BW - arm,    BY + BH - th,     arm, th, C.gold, 9952)
        mkB(BX + BW - th,     BY + BH - arm,    th, arm, C.gold, 9952)

        pcall(function()
            reopenBtn = CGame:NewObjectFromPath("/Script/UMG.Button", cv)
            if not IsValid(reopenBtn) then return end
            reopenBtn:SetBackgroundColor(KC(0, 0, 0, 0))
            reopenBtn.bIsFocusable = false
            reopenBtn.IsFocusable = false
            reopenBtn.OnPressed:Add(function() setVisible(not M.visible) end)
            local s = cv:AddChildToCanvas(reopenBtn)
            if s then
                s:SetAutoSize(false)
                s:SetPosition(V2(BX, BY))
                s:SetSize(V2(BW, BH))
                s:SetZOrder(9955)
            end
        end)

        pcall(function()
            reopenTxt = CGame:NewObjectFromPath("/Script/UMG.TextBlock", cv)
            if not IsValid(reopenTxt) then return end
            reopenTxt:SetText("✦ JAKO ✦")
            reopenTxt:SetWidgetVisibility(UEnums.ESlateVisibility.HitTestInvisible)
            if reopenTxt.Font then
                local f = reopenTxt.Font
                f.Size = 15
                f.TypefaceFontName = "Bold"
                reopenTxt.Font = f
            end
            reopenTxt:SetColorAndOpacity(sc(C.gold))
            local s = cv:AddChildToCanvas(reopenTxt)
            if s then
                s:SetAutoSize(false)
                s:SetPosition(V2(BX, BY))
                s:SetSize(V2(BW, BH))
                s:SetAlignment(V2(0.5, 0.5))
                s:SetZOrder(9956)
            end
            reopenParts[#reopenParts + 1] = reopenTxt
        end)
    end

    if not _G.__PH_PM_LOOP then
        _G.__PH_PM_LOOP = true
        local ticker = require("common.time_ticker")
        local function tick()
            pcall(function()
                local cv = GetCanvas()
                if cv and (not M.built or M.canvas ~= cv) then
                    clearReopenParts()
                    buildMenu()
                end
                ensureReopen()
            end)
            ticker.AddTimerOnce(1.0, tick)
        end
        ticker.AddTimerOnce(0.8, tick)
    end

    if not _G.__PH_PM_PULSE then
        _G.__PH_PM_PULSE = true
        local ticker = require("common.time_ticker")
        local function pulse()
            pcall(function()
                if IsValid(M.goldLine) then
                    local t = os.clock()
                    local a = 0.45 + 0.35 * (0.5 + 0.5 * math.sin(t * 2.2))
                    M.goldLine:SetBrushColor(KC(240/255, 196/255, 80/255, a))
                end
            end)
            ticker.AddTimerOnce(0.12, pulse)
        end
        ticker.AddTimerOnce(0.2, pulse)
    end

    _G.PH_MenuShow  = function() setVisible(true) end
    _G.PH_MenuHide  = function() setVisible(false) end
    _G.PH_MenuBuild = function() buildMenu() end
end

-- ============================ CLASS EXPORT ============================
local class          = require("class")
local CCharacterBase = require("GameLua.GameCore.Framework.CharacterBase")
local CBRPlayerCharacterBase = class(CCharacterBase, nil, BRPlayerCharacterBase)
return require("combine_class").DeclareFeature(CBRPlayerCharacterBase, {
    { SkyTransition = "GameLua.Mod.BaseMod.Gameplay.Feature.SkyControl.PlayerCharacterSkyTransitionFeature" },
    { CarryDeadBoxFeature = "GameLua.Mod.Library.GamePlay.Feature.CarryDeadBoxFeature" },
    { SpecialSuitFeature = "GameLua.Mod.Library.GamePlay.Feature.SpecialSuitFeature" },
    { TeleportPawnFeature = "GameLua.Mod.Library.GamePlay.Feature.TeleportPawnFeature" },
    { LifterControl = "GameLua.Mod.BaseMod.Gameplay.Feature.Player.CharacterLifterControlFeature" },
    { FinalKillEffect = "GameLua.Mod.BaseMod.Gameplay.Feature.Player.PlayerCharacterFinalKillEffectFeature" },
    { CampFeature = "GameLua.Mod.BaseMod.GamePlay.Feature.Camp.PlayerCharacterCampFeature" },
    { BuildSkateFeature = "GameLua.Mod.BaseMod.Gameplay.Feature.PlayerCharacterBuildVehicleFeature" },
    { CommonBornlandTransformFeature = "GameLua.Mod.BaseMod.GamePlay.Feature.HeroPropFeature.CommonBornlandTransformFeature" },
    { ParachuteFormation = "GameLua.Mod.BaseMod.Gameplay.Feature.ParachuteFormationFeature" }
}, "BRPlayerCharacterBase")
