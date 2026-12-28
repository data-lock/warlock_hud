"""Run with: uv run --with lupa python tests/multitarget_smoke.py"""

from pathlib import Path
from lupa.lua51 import LuaRuntime

lua = LuaRuntime(unpack_returned_tuples=True)
lua.execute(r'''
frames = {}
topFrames = {}
plates = {}
mobTargets = {}
dead = {}
health = {}
maximum = {}
dots = {}
auraChecks = 0
trace = {}
WarlockHudTraceHUD = function(message) trace[#trace + 1] = message end
traceOpened = false
WarlockHudOpenDebugTrace = function() traceOpened = true end
chat = {}
print = function(message) chat[#chat + 1] = message end
combat = false
profile = { multiDotEnabled = true, multiDotSize = 24,
    dotTimerMilliseconds = true,
    enabled = { executeMarker = true },
    mainOrder = {'immolate', 'corruption', 'bane', 'curse', 'drain', 'siphonlife', 'demonicbrand'} }
brandKnown = false
WarlockHudRowVisibility = { KnowsDemonicBrand = function() return brandKnown end }
cursorX, cursorY = 500, 500
GetCursorPosition = function() return cursorX, cursorY end
WarlockHudAPI = {
    MainKeys = {'corruption', 'bane', 'curse', 'drain', 'immolate', 'siphonlife', 'demonicbrand'},
    Spells = {
        {name='Corruption', slot=1, ids={172}},
        {name='Bane of Agony', slot=2, ids={980}},
        {name='Curse of Weakness', slot=3, ids={702}},
        {name='Drain Life', slot=4, ids={689}},
        {name='Immolate', slot=5, ids={348}},
        {name='Siphon Life', slot=6, ids={18265}},
        {name='Demonic Brand', slot=7, ids={1293696}, talentEffect=true},
    },
    GetDotDefaultSpell = function() return nil end,
    GetMultiTargetEffectOrder = function()
        local keys = {}
        for _, key in ipairs(profile.mainOrder) do
            if key == 'demonicbrand' then
                if brandKnown and profile.enabled['Demonic Brand'] ~= false
                    and profile.enabled.demonicbrand ~= false then
                    keys[#keys + 1] = key
                end
            elseif profile.enabled[key] ~= false then
                keys[#keys + 1] = key
            end
        end
        return keys
    end,
    GetProfile = function() return profile end,
    InitializeProfiles = function() end,
    IsAddonEnabled = function() return true end,
}
WarlockHudEffects = { Spells = WarlockHudAPI.Spells }
GetTime = function() return 0 end
UIParent = { GetWidth = function() return 1200 end,
    GetHeight = function() return 800 end,
    GetEffectiveScale = function() return 1 end }
InCombatLockdown = function() return combat end
C_Secrets = { ShouldAurasBeSecret = function() return false end }
issecretvalue = function(value) return value == 'SECRET' end
C_AddOns = { IsAddOnLoaded = function() return true end,
    LoadAddOn = function() return true end }
C_Spell = { GetSpellTexture = function() return 123 end }
CurveConstants = { ScaleTo100 = {} }
UnitHealth = function(unit) return health[unit] or 80 end
UnitHealthMax = function(unit) return maximum[unit] or 100 end
UnitHealthPercent = function(unit, predicted, curve)
    assert(curve == CurveConstants.ScaleTo100)
    return (health[unit] or 80) / (maximum[unit] or 100) * 100
end
C_UnitAuras = { GetAuraDataBySpellID = function(unit, id)
    auraChecks = auraChecks + 1
    if unit == 'nameplate5' and id == 172 then return 'SECRET' end
    if dots[unit] == id then return {} end
end }
UnitExists = function(unit)
    return unit == 'player' or plates[unit] ~= nil or mobTargets[unit] ~= nil
end
attackability = {}
UnitCanAttack = function(player, unit)
    if attackability[unit] ~= nil then return attackability[unit] end
    return player == 'player' and UnitExists(unit)
end
UnitIsDeadOrGhost = function(unit) return dead[unit] == true end
UnitName = function(unit) return plates[unit] end
targetUnit = 'nameplate2'
UnitIsUnit = function(unit, other)
    if mobTargets[unit] then return mobTargets[unit] == other end
    if other == 'target' then return unit == targetUnit end
    if unit == 'target' then return other == targetUnit end
    return unit == other
end
UnitThreatSituation = function(member, unit)
    if member == 'player' and unit == 'nameplate5' then return 'SECRET' end
    if member == 'player' and unit == 'nameplate2' then return 0 end
end
raidMarkers = {}
GetRaidTargetIndex = function(unit) return raidMarkers[unit] end
SetRaidTargetIconTexture = function(texture, index)
    if index == 'SECRET' then texture:SetTexCoord(0.25, 0.5, 0, 0.25) end
end
guids = {}
UnitGUID = function(unit) return guids[unit] end
portraitCalls = 0
SetPortraitTexture = function(texture, unit)
    portraitCalls = portraitCalls + 1
    texture.portraitUnit = unit
    texture.texture = 'portrait:' .. unit
end
instanceType = 'none'
IsInInstance = function() return instanceType ~= 'none', instanceType end
raiding = false
IsInRaid = function() return raiding end
grouped = false
IsInGroup = function() return grouped end
local methods = {}
setmetatable(methods, { __index = function()
    return function() end
end })
function methods:CreateAnimationGroup() return CreateFrame('AnimationGroup', nil, self) end
function methods:CreateAnimation() return CreateFrame('Animation', nil, self) end
function methods:Play() self.playing = true end
function methods:Stop() self.playing = false end
function methods:SetText(value) self.text = value end
function methods:SetFormattedText(pattern, ...)
    self.text = string.format(pattern, ...)
end
function methods:SetTextColor(...) self.textColor = {...} end
function methods:SetFont(path, size, flags) self.font = {path, size, flags} end
function methods:SetCountdownFont(value) self.countdownFont = value end
function methods:SetCountdownMillisecondsThreshold(value) self.millisecondsThreshold = value end
function methods:GetCountdownFontString()
    if not rawget(self, 'countdownText') then
        self.countdownText = CreateFrame('FontString', nil, self)
    end
    return self.countdownText
end
function methods:SetApplicationCount(value) self.applicationCount = value end
function methods:SetShown(value) self.shown = value end
function methods:SetColorTexture(...) self.color = {...} end
function methods:SetStatusBarTexture(texture)
    self.statusBarTexture = { source = texture }
end
function methods:GetStatusBarTexture() return self.statusBarTexture end
function methods:SetTexture(value)
    self.texture = value
    if value == nil then self.portraitUnit = nil end
end
function methods:GetTexture() return rawget(self, 'texture') end
function methods:SetTexCoord(...) self.texCoord = {...} end
function methods:SetSize(w, h) self.width, self.height = w, h end
function methods:SetHeight(h) self.height = h end
function methods:SetMinMaxValues(minimum, maximumValue)
    self.minimum, self.maximum = minimum, maximumValue
end
function methods:SetValue(value)
    self.value = value
    if self.kind == 'Slider' and self.scripts.OnValueChanged then
        self.scripts.OnValueChanged(self, value)
    end
end
function methods:GetValue() return rawget(self, 'value') or 0 end
function methods:SetScrollChild(child) self.scrollChild = child end
function methods:SetVerticalScroll(value) self.scrollOffset = value end
function methods:SetWidth(w) self.width = w end
function methods:SetAlpha(value) self.alpha = value end
function methods:ClearAllPoints() self.point = nil end
function methods:SetPoint(...) self.point = {...} end
function methods:GetSize() return self.width, self.height end
function methods:GetWidth() return self.width end
function methods:GetEffectiveScale() return 1 end
function methods:SetScale(value) self.scale = value end
function methods:GetFrameLevel() return 1 end
function methods:IsProtected() return rawget(self, 'protected') == true end
function methods:GetCenter() return 600, 400 end
function methods:GetLeft() return self.point and self.point[4] end
function methods:GetTop() return self.point and self.point[5] end
function methods:SetAttribute(key, value) self.attributes[key] = value end
function methods:SetFrameRef(key, value) self.frameRefs = rawget(self, 'frameRefs') or {}; self.frameRefs[key] = value end
function methods:GetFrameRef(key) return self.frameRefs[key] end
function methods:Hide() self.shown = false end
function methods:Show() self.shown = true end
function methods:SetDurationCooldown(value) self.cooldown = value end
function methods:SetScript(key, value) self.scripts[key] = value end
function methods:RegisterEvent(event)
    self.registered = rawget(self, 'registered') or {}
    self.registered[event] = true
end
function methods:RegisterUnitEvent(event)
    self:RegisterEvent(event)
end
function methods:HookScript(key, value) self.scripts[key] = value end
function methods:RegisterForClicks(...) self.clicks = {...} end
function methods:EnableMouse(value) self.mouse = value end
function methods:IsShown() return self.shown end
function methods:IsMouseOver() return rawget(self, 'mouseOver') == true end
function methods:CreateTexture() return CreateFrame('Texture', nil, self) end
function methods:CreateFontString() return CreateFrame('FontString', nil, self) end
function methods:AddAuraSlot(key, filter, options)
    self.slots[#self.slots + 1] = {key, filter, options}
    local aura = CreateFrame('AuraButton', nil, self)
    options.initializeFrame(aura)
end
function methods:UpdateAllAuras()
    self.auraRefreshes = (rawget(self, 'auraRefreshes') or 0) + 1
end
function CreateFrame(kind, name, parent)
    local frame = setmetatable({kind=kind, parent=parent, attributes={},
        scripts={}, slots={}, children={}}, {__index=methods})
    if parent then
        parent.children = parent.children or {}
        parent.children[#parent.children + 1] = frame
    end
    if name then frames[name] = frame end
    if kind == 'Frame' and not parent then
        eventFrame = frame
        topFrames[#topFrames + 1] = frame
    end
    return frame
end
CreateFont = function(name) return CreateFrame('Font', name) end
RegisterStateDriver = function(button, state, condition)
    button.driver = {state, condition}
    if state == 'visibility' then button:SetShown(combat) end
end
UnregisterStateDriver = function(button, state)
    if state == 'visibility' then button.driver = nil end
end
''')
lua.execute(Path("MultiTarget/Warlock_Hud_MultiTargetIdentity.lua").read_text(encoding="utf-8"))
lua.execute(Path("MultiTarget/Warlock_Hud_MultiTargetLayout.lua").read_text(encoding="utf-8"))
lua.execute(Path("MultiTarget/Warlock_Hud_MultiTargetAuras.lua").read_text(encoding="utf-8"))
lua.execute(Path("MultiTarget/Warlock_Hud_MultiTargetProbe.lua").read_text(encoding="utf-8"))
lua.execute(Path("MultiTarget/Warlock_Hud_MultiTargetDamage.lua").read_text(encoding="utf-8"))
lua.execute(Path("Core/Warlock_Hud_Fonts.lua").read_text(encoding="utf-8"))
lua.execute(Path("Core/Warlock_Hud_WindowChrome.lua").read_text(encoding="utf-8"))
lua.execute(Path("MultiTarget/Warlock_Hud_MultiTarget.lua").read_text(encoding="utf-8"))
lua.execute(r'''
local function FireEvent(event, ...)
    eventFrame.scripts.OnEvent(nil, event, ...)
    eventFrame.scripts.OnUpdate(eventFrame, 0.15)
end
FireEvent('PLAYER_LOGIN')
local root = frames.WarlockHudMultiTargetWindow
assert(root and root.shown == true, table.concat(chat, '; '))
local viewport = frames.WarlockHudMultiTargetScroll
local scroll = frames.WarlockHudMultiTargetScrollBar
local function Display(i) return viewport.scrollChild.children[i] end
local function FindText(text)
    for _, child in ipairs(root.children) do
        if child.text == text then return child end
    end
end
assert(FindText('Multi-Target DoTs (view only)'))
local status = FindText('No engaged or dotted targets')
assert(status.text == 'No engaged or dotted targets')
local move = frames.WarlockHudMultiTargetMove
move.scripts.OnDragStart()
move.scripts.OnDragStop()
assert(profile.multiDotX == 0.5 and profile.multiDotY == 0.5)
local resize = frames.WarlockHudMultiTargetResize
resize.scripts.OnDragStart()
cursorX, cursorY = 550, 500
resize.scripts.OnUpdate()
assert(root.width > 430 and root.height == 420)
cursorY = 460
resize.scripts.OnUpdate()
resize.scripts.OnDragStop()
assert(root.width > 430 and root.height > 420)
assert(profile.multiDotWidth == root.width and profile.multiDotHeight == root.height)
assert(root.point[1] == 'CENTER')
local left, top = root.point[4], root.point[5]
combat = true
local beforeWidth, beforeHeight = root:GetSize()
resize.scripts.OnDragStart()
cursorX, cursorY = cursorX + 30, cursorY - 30
resize.scripts.OnUpdate()
resize.scripts.OnDragStop()
assert(profile.multiDotWidth == root.width and profile.multiDotHeight == root.height)
assert(root.width == beforeWidth and root.height == beforeHeight)
assert(root.point[4] == left and root.point[5] == top)
move.scripts.OnDragStart()
cursorX, cursorY = cursorX + 40, cursorY - 20
move.scripts.OnDragStop()
assert(root.point[4] == left and root.point[5] == top)
combat = false
local close = frames.WarlockHudMultiTargetClose
assert(close.scripts.OnClick)
for i = 1, 16 do
    assert(frames['WarlockHudMultiTarget' .. i] == nil)
    local display = Display(i)
    assert(display.kind == 'Frame' and display.parent == viewport.scrollChild)
    assert(display.alpha == 0)
    local container
    for _, child in ipairs(display.children) do
        if child.kind == 'Frame' then
            for _, grandchild in ipairs(child.children) do
                if grandchild.kind == 'AuraContainer' then
                    container = grandchild
                end
            end
        end
    end
    assert(container and #container.slots == 6)
    assert(container.slots[1][1] == 'Corruption')
    assert(container.slots[4][1] == 'Drain Life')
    for _, aura in ipairs(container.children) do
        assert(aura.cooldown and aura.cooldown.kind == 'Cooldown')
        assert(aura.cooldown.countdownFont == 'WarlockHudMultiDotCountdownFont')
        assert(aura.cooldown.millisecondsThreshold == 10)
    end
end
assert(frames.WarlockHudMultiDotCountdownFont.font[2] == 10)
local firstDisplay = Display(1)
local firstContainer
for _, child in ipairs(firstDisplay.children[15].children) do
    if child.kind == 'AuraContainer' then firstContainer = child end
end
assert(firstContainer.children[1].point[4] > 0) -- DoT icons stay inside the row
assert(firstContainer.children[6].point[4] + firstContainer.children[6].width
    <= firstDisplay.width - 3)
profile.mainOrder = {'corruption', 'immolate', 'bane', 'curse', 'drain', 'siphonlife', 'demonicbrand'}
assert(WarlockHudMultiTarget.Refresh() == true)
assert(firstContainer.children[1].point[4] < 335) -- reordered spell moves into the first slot
do
    local originalIpairs = ipairs
    local walks = 0
    ipairs = function(list)
        walks = walks + 1
        return originalIpairs(list)
    end
    eventFrame.scripts.OnEvent(nil, 'NAME_PLATE_UNIT_ADDED', 'nameplate17')
    eventFrame.scripts.OnEvent(nil, 'NAME_PLATE_UNIT_REMOVED', 'nameplate80')
    eventFrame.scripts.OnEvent(nil, 'UNIT_PORTRAIT_UPDATE', 'nameplate80')
    eventFrame.scripts.OnEvent(nil, 'UNIT_THREAT_LIST_UPDATE', 'nameplate17')
    eventFrame.scripts.OnEvent(nil, 'UNIT_THREAT_SITUATION_UPDATE', 'nameplate80')
    ipairs = originalIpairs
    assert(walks == 0, 'untracked plate event walked a list')
    plates.nameplate16, dots.nameplate16 = 'Boundary Mob', 172
    FireEvent('NAME_PLATE_UNIT_ADDED', 'nameplate16')
    assert(Display(16).mtdRow.present)
    plates.nameplate16, dots.nameplate16 = nil, nil
    FireEvent('NAME_PLATE_UNIT_REMOVED', 'nameplate16')
    assert(not Display(16).mtdRow.present)
end
plates.nameplate2 = 'First Mob'
raidMarkers.nameplate2 = 8
FireEvent('NAME_PLATE_UNIT_ADDED', 'nameplate2')
assert(status.text == '1 engaged or dotted target')
local display = Display(2)
assert(display.mtdRow.threatLabel.text == 'LOW')
local fullNameWidth = display.mtdRow.name.width
profile.multiDotThreatIndicator = false
WarlockHudMultiTarget.UpdateAppearance()
assert(display.mtdRow.threatLabel.shown == false and display.mtdRow.threatDot.shown == false)
assert(display.mtdRow.name.width <= fullNameWidth)
profile.multiDotThreatIndicator = true
WarlockHudMultiTarget.UpdateAppearance()
assert(display.mtdRow.threatLabel.shown == true and display.mtdRow.threatDot.shown == true)
assert(display.point[5] == 0)
assert(display.alpha == 1)
assert(display.mtdRow.icons.alpha == 1)
assert(display.children[1].color[1] < 0.1) -- row stays dark when selected
assert(display.mtdRow.target.color[4] == 0.95) -- narrow selection accent
assert(display.mtdRow.target.width == 4 and display.mtdRow.target.height == 25)
local portrait = display.children[2]
assert(portrait.point[4] == 8)
local warning = display.children[3]
local cover = display.children[4]
local marker = cover.children[1]
assert(warning.portraitUnit == 'nameplate2')
assert(cover.statusBarTexture.portraitUnit == 'nameplate2')
assert(portrait.portraitUnit == 'nameplate2')
assert(marker.shown == true and marker.texCoord[1] == 0.75)
local firstPortraitCalls = portraitCalls
raidMarkers.nameplate2 = 1
FireEvent('RAID_TARGET_UPDATE')
assert(marker.shown == true and marker.texCoord[1] == 0)
raidMarkers.nameplate2 = nil
guids.nameplate2 = 'Creature-test-2'
raidMarkers['Creature-test-2'] = 8
FireEvent('RAID_TARGET_UPDATE')
assert(marker.shown == true and marker.texCoord[1] == 0.75)
raidMarkers['Creature-test-2'] = nil
guids.nameplate2 = nil
raidMarkers.nameplate2 = 'SECRET'
FireEvent('RAID_TARGET_UPDATE')
assert(marker.shown == true and marker.texCoord[1] == 0.25)
assert(WarlockHudMultiTarget.ProbeRunning() == false)
raidMarkers.nameplate2 = 1
assert(portraitCalls == firstPortraitCalls) -- routine updates keep the portrait
FireEvent('UNIT_PORTRAIT_UPDATE', 'nameplate2')
assert(portraitCalls == firstPortraitCalls + 3)
firstPortraitCalls = portraitCalls
local row = display.mtdRow
local bar = row.healthBar
assert(bar.point[4] == 0) -- health bar reaches the row's right edge
local name = display.mtdRow.name
local tickOutline, tick = row.executeOutline, row.executeLine
local healthEdge, damageEdge = row.healthEdge, row.damageEdge
local healthText = row.healthText
assert(healthText.point[2] == display and healthText.point[3] == 'TOPRIGHT'
    and healthText.point[4] == 0 and healthText.point[5] == -22)
assert(name.text == 'First Mob')
assert(bar.children[1].color[1] < 0.1) -- depleted bar track is dark
assert(tickOutline.width == 4 and tickOutline.height == 15)
assert(tick.width == 2 and tick.height == 15)
assert(healthEdge.point[2] == bar.statusBarTexture)
assert(damageEdge.point[2] == row.immolateMarker.statusBarTexture)
assert(row.immolateMarker.width == root.width - 64)
assert(row.siphonMarker.width == root.width - 64)
assert(row.baneMarker.width == root.width - 64)
assert(row.damageMarker.width == root.width - 64)
assert(damageEdge.alpha == 0)
assert(tick.point[4] == (root.width - 64) * 0.2)
assert(tick.color[1] == 0.78 and tick.shown == true)
profile.enabled.executeMarker = false
assert(WarlockHudMultiTarget.Refresh() == true)
assert(tick.shown == false and tickOutline.shown == false)
profile.enabled.executeMarker = true
assert(WarlockHudMultiTarget.Refresh() == true)
assert(tick.shown == true and tickOutline.shown == true)
assert(healthText.text == '80 80%')
assert(bar.kind == 'StatusBar' and bar.value == 80 and bar.maximum == 100)
assert(WarlockHudMultiTarget.DamageDebugRunning() == true)
WarlockHudMultiTarget.ToggleDamageDebug()
assert(status.text == '1 engaged or dotted target')
assert(healthText.text == '80 80%')
WarlockHudMultiTarget.ToggleDamageDebug()
assert(healthText.text == '80 80%')
assert(trace[#trace]:find('health=80/100', 1, true))
assert(trace[#trace]:find('total 0.0%', 1, true))
chat = {}
health.nameplate2 = 45
maximum.nameplate2 = 150
guids.nameplate2 = 'Creature-health-test'
FireEvent('UNIT_FLAGS', 'nameplate2')
local healthAuraChecks = auraChecks
FireEvent('UNIT_HEALTH', 'nameplate2')
assert(name.text == 'First Mob')
assert(healthText.text == '45 30%')
assert(bar.value == 45 and bar.maximum == 150)
assert(auraChecks == healthAuraChecks, 'stable health update repeated aura checks')
guids.nameplate2 = nil
assert(portraitCalls == firstPortraitCalls)
WarlockHudMultiTarget.Debug()
assert(trace[#trace]:find('nameplate2 = First Mob; relevant=true', 1, true))
WarlockHudMultiTarget.PrintTargets()
assert(traceOpened and trace[#trace]:find('Multi-Target: nameplate2 = First Mob; GUID=', 1, true))
assert(trace[#trace]:find('; direct marker=', 1, true))
assert(#chat == 0)
WarlockHudMultiTarget.Probe('on')
assert(WarlockHudMultiTarget.ProbeRunning() == true)
assert(trace[#trace]:find('hostile tokens currently resolved', 1, true))
WarlockHudMultiTarget.Probe('off')
assert(WarlockHudMultiTarget.ProbeRunning() == false)
plates.nameplate3 = 'Dotted Mob'
dots.nameplate3 = 172
FireEvent('NAME_PLATE_UNIT_ADDED', 'nameplate3')
local dottedDisplay = Display(3)
local rowStep = 43
assert(dottedDisplay.point[5] == -rowStep)
assert(dottedDisplay.mtdRow.name.text == 'Dotted Mob')
assert(status.text == '2 engaged or dotted targets')
local perf = WarlockHudMultiTarget.Performance(true)
FireEvent('UNIT_HEALTH', 'target')
FireEvent('UNIT_AURA', 'raid32target')
FireEvent('UNIT_TARGET', 'raidpet32')
assert(perf.damage == 0, 'unit refresh duplicated the scheduled damage pass')
assert(perf.layouts == 0, 'stable unit updates triggered a layout pass')
assert(perf.full == 0 and perf.identities == 2, 'unit events refreshed unrelated identities')
WarlockHudMultiTarget.Performance(false)
plates.nameplate4 = 'Idle Mob'
FireEvent('NAME_PLATE_UNIT_ADDED', 'nameplate4')
local idleDisplay = Display(4)
assert(idleDisplay.alpha == 0 and idleDisplay.mtdRow.name.text == '')
targetUnit = 'nameplate4'
FireEvent('PLAYER_TARGET_CHANGED')
assert(idleDisplay.alpha == 0) -- selecting an idle mob is not combat evidence
targetUnit = 'nameplate2'
FireEvent('PLAYER_TARGET_CHANGED')
assert(status.text == '2 engaged or dotted targets')
mobTargets.nameplate4target = 'player'
FireEvent('UNIT_TARGET', 'nameplate4')
assert(idleDisplay.alpha == 1)
-- Targeting the player is engagement evidence even when combat hides hostility.
combat = true
attackability.nameplate4 = 'SECRET'
FireEvent('UNIT_FLAGS', 'nameplate4')
assert(idleDisplay.alpha == 1)
-- A readable friendly result must also clear an already visible combat row.
attackability.nameplate4 = false
FireEvent('UNIT_FLAGS', 'nameplate4')
assert(idleDisplay.alpha == 0 and idleDisplay.mtdRow.name.text == '',
    'friendly nameplate targeting the player remained visible')
attackability.nameplate4 = nil
combat = false
mobTargets.nameplate4target = nil
FireEvent('UNIT_TARGET', 'nameplate4')
assert(idleDisplay.alpha == 0)
grouped = true
mobTargets.party1target = 'nameplate4'
guids.nameplate4 = 'Creature-group-test'
guids.party1target = 'Creature-group-test'
FireEvent('UNIT_TARGET', 'party1')
assert(idleDisplay.alpha == 1)
local partyDisplay = Display(18)
assert(partyDisplay.alpha == 0) -- nameplate copy wins the GUID dedupe
guids.party1target = nil
guids.nameplate4 = nil
mobTargets.party1target = nil
grouped = false
FireEvent('UNIT_TARGET', 'party1')
assert(idleDisplay.alpha == 0)
plates.party1target = 'Group-only Mob'
guids.party1target = 'Creature-party-only'
grouped = true
FireEvent('UNIT_TARGET', 'party1')
assert(partyDisplay.alpha == 1)
assert(partyDisplay.mtdRow.name.text == 'Group-only Mob')
-- Simulate a full raid in a battleground. Mode is opt-in and scoped to PvP.
raiding = true
plates.raid40target = 'Raid-only Mob'
guids.raid40target = 'Creature-raid-only'
local raidDisplay = Display(61)
instanceType = 'pvp'
FireEvent('GROUP_ROSTER_UPDATE')
FireEvent('PLAYER_ENTERING_WORLD')
assert(raidDisplay.alpha == 1)
profile.multiDotPvpMode = true
assert(WarlockHudMultiTarget.Refresh() == true)
FireEvent('PLAYER_ENTERING_WORLD')
assert(raidDisplay.alpha == 0)
assert(display.alpha == 1 and dottedDisplay.alpha == 1)
local savedUnitIsUnit, savedUnitExists = UnitIsUnit, UnitExists
local groupCalls = 0
local function CountGroupCall(unit)
    if unit:match('^party') or unit:match('^raid') then groupCalls = groupCalls + 1 end
end
UnitIsUnit = function(unit, other)
    CountGroupCall(unit)
    CountGroupCall(other)
    return savedUnitIsUnit(unit, other)
end
UnitExists = function(unit)
    CountGroupCall(unit)
    return savedUnitExists(unit)
end
local auraChecksBeforePvp = auraChecks
FireEvent('UNIT_TARGET', 'raid40')
assert(auraChecks == auraChecksBeforePvp)
FireEvent('PLAYER_TARGET_CHANGED')
assert(groupCalls == 0)
UnitIsUnit, UnitExists = savedUnitIsUnit, savedUnitExists

combat = true
mobTargets.nameplate4target = 'player'
attackability.nameplate4 = 'SECRET'
FireEvent('UNIT_FLAGS', 'nameplate4')
assert(idleDisplay.alpha == 1)
attackability.nameplate4 = false
FireEvent('UNIT_FLAGS', 'nameplate4')
assert(idleDisplay.alpha == 0)
combat = false
mobTargets.nameplate4target = nil
attackability.nameplate4 = nil

instanceType = 'arena'
FireEvent('PLAYER_ENTERING_WORLD')
assert(raidDisplay.alpha == 0)
instanceType = 'raid'
FireEvent('PLAYER_ENTERING_WORLD')
assert(raidDisplay.alpha == 1)
plates.raid40target, guids.raid40target = nil, nil
raiding = false
profile.multiDotPvpMode = false
instanceType = 'none'
FireEvent('PLAYER_ENTERING_WORLD')
plates.party1target = nil
guids.party1target = nil
grouped = false
FireEvent('GROUP_ROSTER_UPDATE')
assert(partyDisplay.alpha == 0)
plates.target = 'Player-only target'
dots.target = 172
targetUnit = 'target'
FireEvent('PLAYER_TARGET_CHANGED')
assert(Display(17).alpha == 1)
plates.target = nil
dots.target = nil
targetUnit = 'nameplate2'
FireEvent('PLAYER_TARGET_CHANGED')
assert(Display(17).alpha == 0)
plates.party4target = 'Fifth member target'
grouped = true
FireEvent('UNIT_TARGET', 'party4')
assert(Display(21).alpha == 1)
plates.party4target = nil
grouped = false
FireEvent('GROUP_ROSTER_UPDATE')
plates.raid40target = 'Last raid member target'
raiding = true
FireEvent('UNIT_TARGET', 'raid40')
assert(Display(61).alpha == 1)
plates.raid40target = nil
raiding = false
FireEvent('GROUP_ROSTER_UPDATE')
-- A DoT makes an otherwise idle row visible, and clearing it hides the row.
dots.nameplate4 = 172
FireEvent('UNIT_AURA', 'nameplate4')
assert(idleDisplay.alpha == 1 and idleDisplay.point[5] == -2 * rowStep)
assert(status.text == '3 engaged or dotted targets')
dots.nameplate4 = nil
FireEvent('UNIT_AURA', 'nameplate4')
assert(idleDisplay.alpha == 0 and idleDisplay.children[12].text == '')
assert(status.text == '2 engaged or dotted targets')
plates.nameplate5 = 'Unreadable Mob'
FireEvent('NAME_PLATE_UNIT_ADDED', 'nameplate5')
local unknownDisplay = Display(5)
assert(unknownDisplay.alpha == 0 and unknownDisplay.children[12].text == '')
assert(status.text == '2 engaged or dotted targets')
plates.nameplate2 = nil
local reusedContainer
for _, child in ipairs(display.children[15].children) do
    if child.kind == 'AuraContainer' then reusedContainer = child end
end
assert(reusedContainer)
local refreshesBeforeReuse = rawget(reusedContainer, 'auraRefreshes') or 0
FireEvent('NAME_PLATE_UNIT_REMOVED', 'nameplate2')
assert((rawget(reusedContainer, 'auraRefreshes') or 0) == refreshesBeforeReuse + 1)
assert(name.text == '')
assert(display.alpha == 0)
assert(rawget(portrait, 'portraitUnit') == nil and marker.shown == false)
assert(bar.value == 0)
assert(healthText.text == '')
assert(status.text == '1 engaged or dotted target')
assert(dottedDisplay.point[5] == 0)
plates.nameplate2 = 'Second Mob'
raidMarkers.nameplate2 = nil
FireEvent('NAME_PLATE_UNIT_ADDED', 'nameplate2')
assert((rawget(reusedContainer, 'auraRefreshes') or 0) == refreshesBeforeReuse + 2)
assert(name.text == 'Second Mob' and healthText.text == '45 30%')
assert(portrait.portraitUnit == 'nameplate2' and marker.shown == false)
assert(portraitCalls > firstPortraitCalls)
dead.nameplate2 = true
FireEvent('UNIT_HEALTH', 'nameplate2')
assert(name.text == '' and status.text == '1 engaged or dotted target')
assert(dottedDisplay.point[5] == 0) -- surviving rows compact after death
dead.nameplate2 = false
FireEvent('UNIT_FLAGS', 'nameplate2')
assert(name.text == 'Second Mob' and healthText.text == '45 30%')
assert(dottedDisplay.point[5] == -rowStep)
combat = true
local dottedPosition = dottedDisplay.point[5]
FireEvent('UNIT_AURA', 'nameplate3')
assert(dottedDisplay.alpha == 1) -- keep a previously confirmed DoT row
dead.nameplate2 = true
FireEvent('UNIT_HEALTH', 'nameplate2')
assert(display.alpha == 0 and dottedDisplay.point[5] == 0)
dead.nameplate2 = false
FireEvent('UNIT_FLAGS', 'nameplate2')
assert(dottedDisplay.point[5] == dottedPosition)
plates.nameplate2 = nil
FireEvent('NAME_PLATE_UNIT_REMOVED', 'nameplate2')
assert(name.text == '' and dottedDisplay.point[5] == 0)
plates.nameplate2 = 'Second Mob'
FireEvent('NAME_PLATE_UNIT_ADDED', 'nameplate2')
assert(dottedDisplay.point[5] == dottedPosition)
health.nameplate2 = 'SECRET'
FireEvent('UNIT_HEALTH', 'nameplate2')
assert(name.text == 'Second Mob')
assert(healthText.text == '')
health.nameplate2 = 45
local previousChecks = auraChecks
FireEvent('UNIT_AURA', 'nameplate4')
assert(auraChecks == previousChecks)
assert(WarlockHudMultiTarget.Toggle() == false)
assert(profile.multiDotEnabled == true and root.shown == true)
close.scripts.OnClick()
assert(profile.multiDotEnabled == true and root.shown == true)
combat = false
close.scripts.OnClick()
assert(profile.multiDotEnabled == false)
WarlockHudMultiTarget.Refresh()
assert(root.shown == false)
FireEvent('PLAYER_REGEN_ENABLED')
assert(root.shown == false)
assert(dottedDisplay.alpha == 1) -- safely rechecked after combat
profile.multiDotEnabled = true
assert(WarlockHudMultiTarget.Refresh() == true)
mobTargets.nameplate5target = 'player' -- its DoT probe is intentionally restricted
for i = 1, 16 do
    local unit = 'nameplate' .. i
    plates[unit] = 'Mob ' .. i
    dots[unit] = 172
    FireEvent('NAME_PLATE_UNIT_ADDED', unit)
end
assert(status.text == '16 engaged or dotted targets')
assert(Display(16).alpha == 1) -- nameplate16 is the last visible row
plates.target = 'Overflow target'
dots.target = 172
targetUnit = 'target'
FireEvent('PLAYER_TARGET_CHANGED')
assert(Display(17).alpha == 0) -- seventeenth candidate waits
plates.nameplate1 = nil
FireEvent('NAME_PLATE_UNIT_REMOVED', 'nameplate1')
assert(Display(17).alpha == 1)
assert(status.text == '16 engaged or dotted targets')
local priorWidth = root.width
resize.scripts.OnDragStart()
cursorY = cursorY + 1000
resize.scripts.OnUpdate()
resize.scripts.OnDragStop()
assert(root.height == 150 and viewport.height == 93)
assert(root.width == priorWidth)
assert(profile.multiDotHeight == 150)
assert(scroll.shown == true and scroll.maximum == 16 * 43 - 93)
combat = true
scroll:SetValue(58)
assert(viewport.scrollOffset == 58)
for i = 2, 16 do
    local unit = 'nameplate' .. i
    plates[unit] = nil
    FireEvent('NAME_PLATE_UNIT_REMOVED', unit)
end
assert(scroll.shown == false and viewport.scrollOffset == 0)
combat = false
assert(WarlockHudMultiTarget.Toggle() == true)
assert(profile.multiDotEnabled == false and root.shown == false)
assert(WarlockHudMultiTarget.Toggle() == true)
assert(profile.multiDotEnabled == true and root.shown == true)
profile.multiDotAlpha = 0.6
profile.multiDotBackgroundAlpha = 0.4
profile.multiDotBorderAlpha = 0
profile.multiDotHideOutOfCombat = true
assert(WarlockHudMultiTarget.UpdateAppearance() == true)
assert(root.alpha == 1 and root.shown == false)
assert(WarlockHudMultiTarget.CloseButton:IsShown() == false)
root.mouseOver = true
root.scripts.OnEnter()
assert(WarlockHudMultiTarget.CloseButton:IsShown() == true)
root.mouseOver = false
root.scripts.OnLeave()
assert(WarlockHudMultiTarget.CloseButton:IsShown() == false)
assert(root.driver[1] == 'visibility' and root.driver[2] == '[combat]show;hide')
combat = true
root:SetShown(true) -- the client applies the secure visibility driver
FireEvent('PLAYER_REGEN_DISABLED')
assert(root.shown == true)
combat = false
root:SetShown(false)
FireEvent('PLAYER_REGEN_ENABLED')
assert(root.shown == false)
close.scripts.OnClick()
assert(profile.multiDotEnabled == false)
profile.multiDotEnabled = true
profile.multiDotHideOutOfCombat = false
brandKnown = true
assert(WarlockHudMultiTarget.Refresh() == true)
assert(root.shown == false) -- retired window and its native slots are hidden
local function LatestWindow()
    local foundRoot, foundViewport
    for _, child in ipairs(UIParent.children) do
        for _, descendant in ipairs(child.children or {}) do
            if descendant.kind == 'ScrollFrame' then
                foundRoot, foundViewport = child, descendant
            end
        end
    end
    return foundRoot, foundViewport
end
local brandedRoot, brandedViewport = LatestWindow()
assert(brandedRoot and brandedViewport)
local brandedDisplay = brandedViewport.scrollChild.children[1]
local brandedContainer = brandedDisplay.mtdRow.auras
assert(brandedContainer and #brandedContainer.slots == 7)
local brandButton
for index, slot in ipairs(brandedContainer.slots) do
    if slot[1] == 'Demonic Brand' then brandButton = brandedContainer.children[index] end
end
assert(brandButton and brandButton.applicationCount)
assert(brandButton.applicationCount.point[1] == 'TOPLEFT')
assert(brandButton.cooldown.millisecondsThreshold == 10)
assert(brandButton.cooldown.countdownText.point[1] == 'CENTER')
assert(brandButton.cooldown.countdownText.point[4] == 3)
assert(brandedContainer.point[4] + brandedContainer.width
    <= brandedDisplay.width - 3)
plates.nameplate3 = 'Other Branded Mob'
dots.nameplate3 = 172
FireEvent('NAME_PLATE_UNIT_ADDED', 'nameplate3')
plates.nameplate2 = 'Branded Mob'
dots.nameplate2 = 172
FireEvent('NAME_PLATE_UNIT_ADDED', 'nameplate2')
local brandedSecond = brandedViewport.scrollChild.children[2]
local brandedThird = brandedViewport.scrollChild.children[3]
assert(brandedSecond.alpha == 1 and brandedSecond.mtdRow.name.text == 'Branded Mob')
assert(brandedThird.point[5] == -43)
plates.nameplate2 = nil
dots.nameplate2 = nil
FireEvent('NAME_PLATE_UNIT_REMOVED', 'nameplate2')
assert(brandedSecond.alpha == 0 and brandedSecond.mtdRow.name.text == '')
assert(brandedThird.point[5] == 0)
table.insert(WarlockHudAPI.MainKeys, 'extra')
table.insert(WarlockHudAPI.Spells, {name='Extra Effect', slot=8, ids={123456}})
table.insert(profile.mainOrder, 'extra')
assert(WarlockHudMultiTarget.Refresh() == true)
local expandedRoot, expandedViewport = LatestWindow()
assert(expandedRoot ~= brandedRoot)
local expandedDisplay = expandedViewport.scrollChild.children[1]
local expandedContainer = expandedDisplay.mtdRow.auras
assert(expandedContainer and #expandedContainer.slots == 8)
assert(expandedContainer.point[4] + expandedContainer.width
    <= expandedDisplay.width - 3)
profile.enabled.immolate = false
profile.enabled.curse = false
profile.enabled.drain = false
assert(WarlockHudMultiTarget.Refresh() == true)
local compactRoot, compactViewport = LatestWindow()
assert(compactRoot ~= expandedRoot)
local compactDisplay = compactViewport.scrollChild.children[1]
local compactContainer = compactDisplay.mtdRow.auras
assert(compactContainer and #compactContainer.slots == 5)
assert(compactContainer.point[4] + compactContainer.width
    <= compactDisplay.width - 3)
profile.enabled['Demonic Brand'] = false
assert(WarlockHudMultiTarget.Refresh() == true)
local noBrandRoot, noBrandViewport = LatestWindow()
assert(noBrandRoot ~= compactRoot)
local noBrandContainer
for _, child in ipairs(noBrandViewport.scrollChild.children[1].children[15].children) do
    if child.kind == 'AuraContainer' then noBrandContainer = child end
end
assert(noBrandContainer and #noBrandContainer.slots == 4)
profile.enabled['Demonic Brand'] = nil
profile.enabled.demonicbrand = false
assert(WarlockHudMultiTarget.Refresh() == true)
local noBrandRowRoot, noBrandRowViewport = LatestWindow()
assert(noBrandRowRoot == noBrandRoot)
local noBrandRowContainer
for _, child in ipairs(noBrandRowViewport.scrollChild.children[1].children[15].children) do
    if child.kind == 'AuraContainer' then noBrandRowContainer = child end
end
assert(noBrandRowContainer and #noBrandRowContainer.slots == 4)
profile.dotTimerMilliseconds = false
assert(WarlockHudMultiTarget.Refresh() == true)
local secondsRoot, secondsViewport = LatestWindow()
assert(secondsRoot ~= noBrandRowRoot)
local secondsContainer
for _, child in ipairs(secondsViewport.scrollChild.children[1].children[15].children) do
    if child.kind == 'AuraContainer' then secondsContainer = child end
end
assert(secondsContainer and #secondsContainer.slots == 4)
for _, aura in ipairs(secondsContainer.children) do
    assert(aura.cooldown.millisecondsThreshold == 0)
end
profile.dotTimerMilliseconds = true
assert(WarlockHudMultiTarget.Refresh() == true)
local decimalsRoot, decimalsViewport = LatestWindow()
assert(decimalsRoot ~= secondsRoot)
local decimalsContainer
for _, child in ipairs(decimalsViewport.scrollChild.children[1].children[15].children) do
    if child.kind == 'AuraContainer' then decimalsContainer = child end
end
for _, aura in ipairs(decimalsContainer.children) do
    assert(aura.cooldown.millisecondsThreshold == 10)
end
-- A lost nameplate keeps a separate grey row while its estimated DoT lasts.
local damageDriver
for _, frame in ipairs(topFrames) do
    local registered = rawget(frame, 'registered')
    if registered and registered.UNIT_SPELLCAST_SUCCEEDED then
        damageDriver = frame
    end
end
assert(damageDriver)
C_Spell.GetSpellDescription = function(id)
    if id == 172 then return 'Deals 223 Shadow damage over 18 sec' end
end
local clock = 0
GetTime = function() return clock end
plates.target = nil
FireEvent('PLAYER_TARGET_CHANGED')
plates.nameplate2 = 'Lost Mob'
dots.nameplate2 = 172
guids.nameplate2 = 'Creature-lost-2'
guids.target = 'Creature-lost-2'
FireEvent('NAME_PLATE_UNIT_ADDED', 'nameplate2')
assert(decimalsViewport.scrollChild.children[2].children[12].text == 'Lost Mob')
combat = true
damageDriver.scripts.OnEvent(nil, 'UNIT_SPELLCAST_SUCCEEDED', 'player', nil, 172)
assert(trace[#trace]:find('Multi-Target damage: Corruption', 1, true),
    tostring(trace[#trace]))
plates.nameplate2 = nil
dots.nameplate2 = nil
guids.nameplate2 = nil
FireEvent('NAME_PLATE_UNIT_REMOVED', 'nameplate2')
local ghost = decimalsViewport.scrollChild.children[62]
assert(ghost.alpha == 0.55 and ghost.children[12].text == 'Lost Mob',
    tostring(ghost.alpha) .. '/' .. tostring(ghost.children[12].text)
    .. '/' .. tostring(status.text))
assert(ghost.children[7].text == '45 30% (DoT 223)')
assert(ghost.children[5].value == 45 and ghost.children[5].maximum == 150)
assert(ghost.children[2].texture == 'portrait:nameplate2')
assert(ghost.children[3].alpha == 0)
assert(ghost.children[15].children[1].shown == false)
local activeSnapshotIcon = false
for _, icon in ipairs(ghost.children[15].children) do
    if icon.alpha == 0.9 then activeSnapshotIcon = true end
end
assert(activeSnapshotIcon)
plates.target = 'Lost Mob'
dots.target = 172
targetUnit = 'target'
FireEvent('PLAYER_TARGET_CHANGED')
assert(ghost.alpha == 0) -- live target token takes over
plates.target = nil
dots.target = nil
guids.target = nil
targetUnit = 'nameplate2'
FireEvent('PLAYER_TARGET_CHANGED')
assert(ghost.alpha == 0.55) -- lost again
clock = 19
eventFrame.scripts.OnUpdate(nil, 0.21)
assert(ghost.alpha == 0) -- estimate expired
clock = 20
plates.nameplate2 = 'Lost Mob'
dots.nameplate2 = 172
guids.nameplate2 = 'Creature-lost-2'
guids.target = 'Creature-lost-2'
FireEvent('NAME_PLATE_UNIT_ADDED', 'nameplate2')
assert(decimalsViewport.scrollChild.children[2].children[12].text == 'Lost Mob',
    tostring(decimalsViewport.scrollChild.children[2].alpha) .. '/'
    .. tostring(decimalsViewport.scrollChild.children[2].children[12].text))
assert(guids.nameplate2 == 'Creature-lost-2')
damageDriver.scripts.OnEvent(nil, 'UNIT_SPELLCAST_SUCCEEDED', 'player', nil, 172)
plates.nameplate2 = nil
dots.nameplate2 = nil
guids.nameplate2 = nil
FireEvent('NAME_PLATE_UNIT_REMOVED', 'nameplate2')
assert(ghost.alpha == 0.55, tostring(ghost.alpha) .. '/'
    .. tostring(ghost.children[12].text) .. '/' .. tostring(status.text))
plates.nameplate4 = 'Second Lost'
mobTargets.nameplate4target = 'player'
guids.nameplate4 = 'Creature-lost-4'
guids.target = 'Creature-lost-4'
FireEvent('NAME_PLATE_UNIT_ADDED', 'nameplate4')
damageDriver.scripts.OnEvent(nil, 'UNIT_SPELLCAST_SUCCEEDED', 'player', nil, 172)
plates.nameplate4 = nil
mobTargets.nameplate4target = nil
guids.nameplate4 = nil
FireEvent('NAME_PLATE_UNIT_REMOVED', 'nameplate4')
local secondGhost = decimalsViewport.scrollChild.children[63]
assert(ghost.alpha == 0.55 and secondGhost.alpha == 0.55)
assert(ghost.children[12].text == 'Lost Mob'
    and secondGhost.children[12].text == 'Second Lost')
plates.nameplate2 = 'Lost Mob'
guids.nameplate2 = 'Creature-lost-2'
FireEvent('NAME_PLATE_UNIT_ADDED', 'nameplate2')
dead.nameplate2 = true
FireEvent('UNIT_FLAGS', 'nameplate2')
plates.nameplate2 = nil
guids.nameplate2 = nil
FireEvent('NAME_PLATE_UNIT_REMOVED', 'nameplate2')
assert(ghost.children[12].text ~= 'Lost Mob' or ghost.alpha == 0)
assert(secondGhost.children[12].text ~= 'Lost Mob' or secondGhost.alpha == 0)
assert((ghost.alpha == 0.55 and ghost.children[12].text == 'Second Lost')
    or (secondGhost.alpha == 0.55 and secondGhost.children[12].text == 'Second Lost'))
combat = false
FireEvent('PLAYER_REGEN_ENABLED')
assert(ghost.alpha == 0)
assert(secondGhost.alpha == 0)
-- Two independent expiry estimates, an early refresh, and token reuse.
do
    local timer
    C_Timer = { NewTimer = function(delay, callback)
        timer = { at = clock + delay, callback = callback, Cancel = function() end }
        return timer
    end }
    clock = 0
    profile.enabled.immolate, profile.enabled.curse = true, true
    profile.multiDotExpiryWarnings = true
    profile.multiDotShowIcons = true
    assert(WarlockHudMultiTarget.Refresh())
    local _, view = LatestWindow()
    local a, b = view.scrollChild.children[1].mtdRow, view.scrollChild.children[2].mtdRow
    for i, row in ipairs({a,b}) do
        plates[row.unit], guids[row.unit], dots[row.unit], dead[row.unit] = 'Mob '..i, 'guid'..i, 172, nil
        FireEvent('NAME_PLATE_UNIT_ADDED', row.unit)
    end
    WarlockHudMultiTarget.RecordExpiry('guid1', 'corruption', 'Corruption', 18)
    clock = 5
    WarlockHudMultiTarget.RecordExpiry('guid2', 'corruption', 'Corruption', 23)
    assert(timer.at == 15)
    clock = 15
    timer.callback()
    assert(a.flashSlots.corruption.phase == 'yellow' and not b.flashSlots.corruption.phase)
    WarlockHudMultiTarget.RecordExpiry('guid1', 'corruption', 'Corruption', 33)
    assert(not a.flashSlots.corruption.phase and timer.at == 20)
    clock = 20
    timer.callback()
    assert(not a.flashSlots.corruption.phase and b.flashSlots.corruption.phase == 'yellow')
    clock = 23
    timer.callback()
    assert(b.flashSlots.corruption.phase == 'red')
    guids[b.unit] = 'replacement'
    FireEvent('NAME_PLATE_UNIT_ADDED', b.unit)
    assert(not b.flashSlots.corruption.phase and not b.flashSlots.corruption.red.playing)
    clock = 30
    timer.callback()
    assert(a.flashSlots.corruption.phase == 'yellow' and not b.flashSlots.corruption.phase)
    clock = 33
    timer.callback()
    assert(a.flashSlots.corruption.phase == 'red' and timer.at == 35)
    clock = 35
    timer.callback()
    assert(not a.flashSlots.corruption.phase and not a.flashSlots.corruption.red.playing)
    profile.baneFlashSeconds, profile.curseFlashSeconds = 5, 0
    local record = WarlockHudMultiTarget.RecordExpiry
    record('guid1', 'bane', 'Bane of Agony', 40)
    record('replacement', 'bane', 'Bane of Agony', 40)
    record('guid1', 'curse', 'Curse of Weakness', 37)
    record('guid1', 'immolate', 'Immolate', 38)
    assert(a.flashSlots.bane.phase == 'yellow' and b.flashSlots.bane.phase == 'yellow')
    assert(a.flashSlots.immolate.phase == 'yellow' and not a.flashSlots.curse.phase)
    record('guid1', 'bane', 'Bane of Doom', 95)
    assert(not a.flashSlots.bane.phase and b.flashSlots.bane.phase == 'yellow')
    profile.curseFlashSeconds = 2
    record('guid1', 'curse', 'Curse of Exhaustion', 37)
    assert(a.flashSlots.curse.phase == 'yellow')
    record('guid1', 'bane', 'Bane of Havoc', 39)
    record('replacement', 'bane', 'Bane of Havoc', 39)
    assert(not a.flashSlots.bane.phase and b.flashSlots.bane.phase == 'yellow')
end
''')

deferred = LuaRuntime(unpack_returned_tuples=True)
deferred.execute(r'''
WarlockHudAPI = { GetProfile = function() return { multiDotEnabled = true } end,
    InitializeProfiles = function() end, IsAddonEnabled = function() return true end,
    MainKeys = {'corruption', 'bane', 'curse', 'drain', 'immolate', 'siphonlife'},
    Spells = {}, GetDotDefaultSpell = function() return nil end,
    GetMultiTargetEffectOrder = function() return {} end }
WarlockHudMultiTargetDamage = { New = function()
    return { Update = function() end, Clear = function() end }
end }
combat = true
InCombatLockdown = function() return combat end
C_Secrets = { ShouldAurasBeSecret = function() return false end }
CreateFrame = function()
    return { RegisterEvent = function() end, SetScript = function(self, _, fn) self.event = fn end }
end
''')
deferred.execute(Path("MultiTarget/Warlock_Hud_MultiTargetIdentity.lua").read_text(encoding="utf-8"))
deferred.execute(Path("MultiTarget/Warlock_Hud_MultiTargetLayout.lua").read_text(encoding="utf-8"))
deferred.execute(Path("MultiTarget/Warlock_Hud_MultiTargetAuras.lua").read_text(encoding="utf-8"))
deferred.execute(Path("MultiTarget/Warlock_Hud_MultiTargetProbe.lua").read_text(encoding="utf-8"))
deferred.execute(Path("Core/Warlock_Hud_Fonts.lua").read_text(encoding="utf-8"))
deferred.execute(Path("MultiTarget/Warlock_Hud_MultiTarget.lua").read_text(encoding="utf-8"))
deferred.execute("assert(WarlockHudMultiTarget.Refresh() == false)")
print("Multi-target fixed-token smoke tests OK")
