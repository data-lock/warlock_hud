local frames, textures = {}, {}
local reads, queries, anchors = 0, 0, 0
local profile = { enabled = {} }
WarlockHudAPI = { GetProfile = function() return profile end, IsAddonEnabled = function() return true end }
function InCombatLockdown() return false end
local m = {}
local function widget() return setmetatable({width=100, shown=true}, {__index=m}) end
function CreateFrame()
    local f = widget()
    frames[#frames+1] = f
    return f
end
function m:CreateTexture()
    local t = widget()
    textures[#textures+1] = t
    return t
end
function m:GetWidth() reads = reads + 1; return self.width end
function m:GetHeight() reads = reads + 1; return 10 end
function m:SetPoint(_, _, _, x) anchors = anchors + 1; self.x = x end
function m:SetScript(k, f) self[k] = f end
function m:IsShown() return self.shown end
function m:Hide() self.shown = false end
function m:SetShown(v) self.shown = v end
for name in ("RegisterEvent RegisterUnitEvent SetWidth SetSize SetHeight SetColorTexture ClearAllPoints SetAllPoints SetFrameLevel SetFrameStrata"):gmatch("%S+") do m[name] = function() end end

TargetFrameHealthBar = widget()
dofile("Nameplates/Warlock_Hud_Nameplates.lua")
WarlockHudRefreshNameplates()
local observer = frames[#frames]
assert(observer.OnSizeChanged and not observer.OnUpdate)
assert(textures[1].x == 20 and textures[3].x == 35)
profile.enabled.executeMarker, profile.enabled.executeMarker35 = false, false
WarlockHudRefreshNameplates()
local before = reads
TargetFrameHealthBar.width = 200
observer:OnSizeChanged()
assert(reads == before and not textures[1].shown)
profile.enabled.executeMarker35 = true
WarlockHudRefreshNameplates()
assert(textures[3].shown and textures[3].x == 70)
TargetFrameHealthBar.width = 300
observer:OnSizeChanged()
assert(textures[3].x == 105)

PlayerCastingBarFrame = widget()
local spell
function UnitChannelInfo()
    queries = queries + 1
    if spell then return "channel", nil, nil, nil, nil, nil, nil, spell end
end
dofile("SpellFeedback/Warlock_Hud_ChannelTicks.lua")
local driver = frames[#frames]
driver:OnEvent("PLAYER_ENTERING_WORLD")
assert(not driver.OnUpdate)
for _, id in ipairs({689, 5740}) do
    spell = id
    driver:OnEvent("UNIT_SPELLCAST_CHANNEL_START", "player", nil, id)
    local overlay = frames[#frames]
    assert(overlay.shown)
    local at = anchors
    driver:OnUpdate(0.2)
    assert(anchors == at)
    PlayerCastingBarFrame.width = PlayerCastingBarFrame.width + 10
    driver:OnUpdate(0.2)
    assert(anchors == at + 4)
    spell = nil
    driver:OnEvent("UNIT_SPELLCAST_CHANNEL_STOP", "player")
    assert(not driver.OnUpdate and not overlay.shown)
end
profile.enabled.channelTicks = false
before = queries
driver:OnEvent("UNIT_SPELLCAST_CHANNEL_START", "player", nil, 689)
if driver.OnUpdate then driver:OnUpdate(1) end
assert(queries == before)
print("Marker polling regression checks passed")
