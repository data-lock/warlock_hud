-- Exercise both summon modules through chat, roster, timer, and combat events.
local handlers, buttons, labels = {}, {}, {}
local combat, now = false, 10
local units = { player = "Caster", party1 = "Alice", party2 = "Bob" }
local pending = {}
local profile = { summonKeywords = "123" }
WarlockHudAPI = {
    GetProfile = function() return profile end, IsAddonEnabled = function() return true end,
}
function GetTime() return now end
function InCombatLockdown() return combat end
function IsInGroup() return true end
function IsInRaid() return false end
function GetNumSubgroupMembers() return 2 end
function UnitGUID(unit) return units[unit] end
function UnitName(unit) return units[unit] end
function UnitClass() return "Mage", "MAGE" end
C_IncomingSummon = { IncomingSummonStatus = function(unit) return pending[units[unit]] and 1 or 0 end }

local methods = {}
local function widget() return setmetatable({}, { __index = methods }) end
function methods:RegisterEvent(event) handlers[event] = self end
function methods:SetScript(event, fn) self[event] = fn end
methods.HookScript = methods.SetScript
function methods:CreateTexture() return widget() end
function methods:CreateFontString()
    local label = widget()
    labels[#labels + 1] = label
    return label
end
function methods:SetText(text) self.text = text end
function methods:SetAttribute(key, value) assert(not combat); self[key] = value end
function methods:GetWidth() return 410 end
function methods:GetFrameLevel() return 1 end
for name in ('SetSize SetFrameStrata SetClampedToScreen SetMovable SetResizable SetResizeBounds EnableMouse RegisterForDrag SetPoint SetFrameLevel SetAllPoints SetTexture SetScrollChild SetWidth SetHeight SetShadowColor SetShadowOffset SetScale ClearAllPoints Hide Show SetColorTexture SetJustifyH SetTextColor SetRotation RegisterForClicks SetEnabled UpdateScrollChildRect SetShown'):gmatch('%S+') do
    methods[name] = function() end
end
function CreateFrame(_, name, _, template)
    local f = widget()
    if name then _G[name] = f end
    if template == "SecureActionButtonTemplate" then buttons[#buttons + 1] = f end
    return f
end
UIParent = widget()
WarlockHudWindowChrome = { Apply = widget, StyleButton = function() end }
local function fire(event, ...)
    local f = handlers[event]
    f:OnEvent(event, ...)
end
local function labelWith(text)
    for _, label in ipairs(labels) do if label.text == text then return label end end
    error("missing label: " .. text)
end
dofile("Summons/Warlock_Hud_SummonQueue.lua")
dofile("Summons/Warlock_Hud_SummonQueueUI.lua")
fire("CHAT_MSG_PARTY", "123 plz", "Alice")
assert(#WarlockHudGetSummonQueue() == 0)
profile.summonSearchMessage = true
profile.summonKeywords = "sum, 123"
fire("CHAT_MSG_PARTY", "summer 1234", "Alice")
assert(#WarlockHudGetSummonQueue() == 0)
fire("CHAT_MSG_PARTY", "could I get a SUM?", "Alice")
assert(#WarlockHudGetSummonQueue() == 1)
now = 20
fire("CHAT_MSG_PARTY", "123 plz", "Bob")
local aliceTime = labelWith("00:10")
local header = labelWith("2 summons in queue")
units.party1, units.party2 = "Bob", "Alice"
fire("GROUP_ROSTER_UPDATE")
buttons[1]:PostClick()
assert(WarlockHudConsumeSummonQueueRecipient() == "Alice")
pending.Bob = true
fire("INCOMING_SUMMON_CHANGED")
WarlockHudSummonQueueWindow:OnUpdate(1)
assert(header.text == "2 summons in queue; 1 summon pending")
combat = true
WarlockHudRemoveSummonRequest("Alice")
now = 30
WarlockHudSummonQueueWindow:OnUpdate(1)
assert(aliceTime.text == "00:20")
combat = false
fire("PLAYER_REGEN_ENABLED")
assert(aliceTime.text == "00:10" and header.text == "1 summon in queue; 1 summon pending")
pending.Bob = false
fire("INCOMING_SUMMON_CHANGED")
WarlockHudSummonQueueWindow:OnUpdate(1)
assert(header.text == "1 summon in queue")
print("Summon queue regression checks passed")
