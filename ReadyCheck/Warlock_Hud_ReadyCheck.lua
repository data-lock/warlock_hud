-- Local ready-check assistant prototype. The test command never starts a
-- Blizzard ready check and never sends messages or changes readiness state.
WarlockHudReadyCheck = {}

local function Safe(value)
    return issecretvalue and issecretvalue(value)
end

local function ReadyStatus(value)
    if value == true then return "READY" end
    if value == false then return "CHECK" end
    return "UNKNOWN"
end

local function UnitExistsSafely(unit)
    if not UnitExists or not UnitIsDeadOrGhost then return nil end
    local ok, exists, dead = pcall(function()
        local present = UnitExists(unit)
        return present, present and UnitIsDeadOrGhost(unit)
    end)
    if not ok or Safe(exists) or Safe(dead) then return nil end
    return exists and not dead or false
end

local function PetHealthStatus()
    if InCombatLockdown() or not UnitHealth or not UnitHealthMax then return nil end
    local ok, health, maximum = pcall(function()
        return UnitHealth("pet"), UnitHealthMax("pet")
    end)
    if not ok or Safe(health) or Safe(maximum)
        or type(health) ~= "number" or type(maximum) ~= "number"
        or maximum <= 0 then return nil end
    return health / maximum > 0.35
end

local function AuraStatus(names, ids)
    if InCombatLockdown() or not C_UnitAuras
        or (C_Secrets and C_Secrets.ShouldAurasBeSecret
            and C_Secrets.ShouldAurasBeSecret()) then return nil end
    if ids and C_UnitAuras.GetPlayerAuraBySpellID then
        for id in pairs(ids) do
            local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, id)
            if not ok or Safe(aura) then return nil end
            if aura then return true end
        end
    end
    if names and C_UnitAuras.GetAuraDataBySpellName then
        for _, name in ipairs(names) do
            local ok, aura = pcall(C_UnitAuras.GetAuraDataBySpellName,
                "player", name, "HELPFUL")
            if not ok or Safe(aura) then return nil end
            if aura then return true end
        end
        return false
    end
    return nil
end

local function ConsumableStatus(key, names, ids)
    if not WarlockHudAPI or not WarlockHudAPI.GetProfile then return nil end
    local profile = WarlockHudAPI.GetProfile()
    if not profile or not profile.enabled or profile.enabled[key] == false then
        return nil
    end
    return AuraStatus(names, ids)
end

local function FishingPoleStatus()
    if InCombatLockdown() or not GetInventoryItemID
        or not C_Item or not C_Item.GetItemInfoInstant then return nil end
    local slot = INVSLOT_MAINHAND or 16
    local ok, itemID = pcall(GetInventoryItemID, "player", slot)
    if not ok or Safe(itemID) then return nil end
    if not itemID then return false end
    local infoOK, _, _, _, _, _, subclass = pcall(C_Item.GetItemInfoInstant, itemID)
    if not infoOK or Safe(subclass) then return nil end
    if type(subclass) ~= "number" then return nil end
    local fishingSubclass = 20
    if Enum and Enum.ItemWeaponSubclass then
        fishingSubclass = Enum.ItemWeaponSubclass.Fishingpole
            or Enum.ItemWeaponSubclass.FishingPole or fishingSubclass
    end
    return subclass == fishingSubclass
end
WarlockHudReadyCheck.GetFishingPoleEquipped = FishingPoleStatus

local function ShardStatus()
    local count = WarlockHudAPI and WarlockHudAPI.GetSoulShardCount
        and WarlockHudAPI.GetSoulShardCount()
    if type(count) ~= "number" or Safe(count) then return nil end
    return count > 0, count
end

local function HealthstoneCount()
    if not C_Item or not C_Item.GetItemCount or not WarlockHudPlayerEffects then
        return nil
    end
    local countTotal = 0
    for _, stone in ipairs(WarlockHudPlayerEffects.Stones or {}) do
        if stone.name == "Healthstone" then
            for _, id in ipairs(stone.ids) do
                local ok, count = pcall(C_Item.GetItemCount, id)
                if not ok or Safe(count) or type(count) ~= "number" then return nil end
                countTotal = countTotal + count
            end
            return countTotal
        end
    end
    return nil
end

local function BuildRows()
    local rows = {}
    local function Add(label, status, detail)
        rows[#rows + 1] = { label = label, status = ReadyStatus(status), detail = detail }
    end
    local profile = WarlockHudAPI and WarlockHudAPI.GetProfile
        and WarlockHudAPI.GetProfile()
    local readyCheck = WarlockHudReadyCheck.currentReadyStatus
    if readyCheck == "ready" then Add("Ready check response", true, "You are marked ready.")
    elseif readyCheck == "notready" then Add("Ready check response", false, "You are marked not ready.")
    elseif readyCheck == "waiting" then Add("Ready check response", nil, "Waiting for your response.") end
    local wellFedIDs = WarlockHudPlayerEffects and WarlockHudPlayerEffects.WellFedIDs
    if profile and profile.enabled then
        if profile.enabled.wellfed ~= false then
            Add("Well Fed", ConsumableStatus("wellfed", { "Well Fed", "Satt" }, wellFedIDs))
        end
        Add("Flask of Supreme Power", ConsumableStatus("flask", { "Flask of Supreme Power" },
            { [17628] = true }), "Optional; depends on raid and encounter.")
        Add("Spell damage elixir", ConsumableStatus("spelldamage",
            { "Lesser Arcane Elixir", "Arcane Elixir", "Greater Arcane Elixir" },
            { [1250971] = true, [439959] = true, [11390] = true, [16889] = true }),
            "Use instead of a flask when appropriate.")
        Add("Shadow Power elixir", ConsumableStatus("shadow",
            { "Elixir of Shadow Power", "Shadow Power" }, { [11474] = true }),
            "Build and encounter dependent.")
        Add("Fire Power elixir", ConsumableStatus("fire",
            { "Elixir of Firepower", "Greater Firepower", "Fire Power" },
            { [7844] = true, [26276] = true }), "Build and encounter dependent.")
        Add("Mageblood / mana regeneration", ConsumableStatus("manaregen",
            { "Mageblood", "Mana Regeneration", "Minor Mageblood Elixir",
                "Lesser Mageblood Elixir", "Greater Mageblood Elixir" },
            { [1250942] = true, [1250944] = true, [24363] = true }), "Optional sustain.")
    end

    local coating
    if profile and profile.enabled and profile.enabled.wizardoil ~= false
        and WarlockHudAPI and (WarlockHudAPI.GetWeaponCoating
            or WarlockHudAPI.GetWeaponCoatingStatus) then
        local coatingReader = WarlockHudAPI.GetWeaponCoating
            or WarlockHudAPI.GetWeaponCoatingStatus
        coating = coatingReader()
    end
    if profile and profile.enabled and profile.enabled.wizardoil ~= false then
        local coatingActive = (coating == "oil" or coating == "firestone"
            or coating == "spellstone") and true or coating == false and false or nil
        Add("Weapon coating", coatingActive,
            "Wizard Oil, Firestone, or Spellstone; depends on weapon/build.")
    end

    if profile and profile.enabled and profile.enabled.fishingrod ~= false then
        local fishingRod = WarlockHudReadyCheck.GetFishingPoleEquipped()
        local fishingClear
        if fishingRod ~= nil then fishingClear = not fishingRod end
        Add("Fishing rod", fishingClear,
            fishingRod == true and "Unequip before combat." or "Main hand checked.")
    end
    local shards, shardCount = ShardStatus()
    Add("Soul Shards", shards, shardCount and (shardCount .. " carried") or nil)
    local pet = UnitExistsSafely("pet")
    local sacrifice
    if pet == false then
        sacrifice = AuraStatus({ "Burning Shadow", "Fel Stamina", "Touch of Fire",
            "Fel Energy" }, { [18789] = true, [18790] = true, [18791] = true, [18792] = true })
    end
    local demonReady
    if pet == true then demonReady = true
    elseif pet == false then demonReady = sacrifice end
    Add("Demon or sacrifice", demonReady,
        pet == true and "Demon active." or "No active demon; sacrifice aura checked.")
    local petHealth
    if pet == true then petHealth = PetHealthStatus()
    elseif pet == false then petHealth = true end
    Add("Pet health", petHealth, "Above the addon's 35% low-health alert.")
    local soulstoneStatus = WarlockHudSoulstoneWarningState
        and WarlockHudSoulstoneWarningState.status
    if WarlockHudSoulstoneWarningState then
        Add("Assigned Soulstone", soulstoneStatus,
            "Uses the addon's current recipient check when available.")
    end
    local healthstoneCount = HealthstoneCount()
    local hasHealthstone
    if healthstoneCount ~= nil then hasHealthstone = healthstoneCount > 0 end
    Add("Healthstone", hasHealthstone,
        healthstoneCount ~= nil and (healthstoneCount .. " carried; trade tracking is not a raid requirement.")
            or "Item count unavailable.")

    if profile and profile.enabled and profile.enabled.soullink ~= false then
        Add("Soul Link", AuraStatus({ "Soul Link" }, { [25228] = true, [19028] = true }))
    end
    return rows
end

local window
local function EnsureWindow()
    if window then return window end
    window = CreateFrame("Frame", "WarlockHudReadyCheckWindow", UIParent,
        "BackdropTemplate")
    window:SetSize(330, 340)
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    window:SetMovable(true)
    window:EnableMouse(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", window.StopMovingOrSizing)
    window:SetBackdrop({ bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", tile = true,
        tileSize = 32, edgeSize = 20, insets = { left = 5, right = 5, top = 5, bottom = 5 } })
    window:SetBackdropColor(0, 0, 0, 0.95)

    local title = window:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", window, "TOP", 0, -16)
    title:SetText("Warlock Ready Check (Mock)")
    window.title = title
    local status = window:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    status:SetPoint("TOP", title, "BOTTOM", 0, -6)
    window.status = status

    local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", window, "TOPRIGHT", -2, -2)
    local scrollTemplate = BackdropTemplateMixin and "UIPanelScrollFrameTemplate, BackdropTemplate"
        or "UIPanelScrollFrameTemplate"
    local scroll = CreateFrame("ScrollFrame", nil, window, scrollTemplate)
    scroll:SetPoint("TOPLEFT", window, "TOPLEFT", 12, -62)
    scroll:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", -30, 48)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(275, 560)
    scroll:SetScrollChild(content)
    window.content = content
    local refresh = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    refresh:SetSize(90, 22)
    refresh:SetPoint("BOTTOM", window, "BOTTOM", 0, 14)
    refresh:SetText("Refresh")
    refresh:SetScript("OnClick", function() WarlockHudReadyCheck.Refresh() end)
    window.rows = {}
    for index = 1, 24 do
        local line = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        line:SetJustifyH("LEFT")
        line:SetPoint("TOPLEFT", content, "TOPLEFT", 4, -4 - (index - 1) * 22)
        line:SetWidth(268)
        line:SetWordWrap(true)
        window.rows[index] = line
    end
    return window
end

function WarlockHudReadyCheck.Refresh()
    if not window then return end
    local rows = BuildRows()
    for index, line in ipairs(window.rows) do
        local row = rows[index]
        if row then
            local color = row.status == "READY" and "ff55dd77"
                or row.status == "CHECK" and "ffff5555" or "ffffcc55"
            line:SetText("|c" .. color .. "[" .. row.status .. "]|r " .. row.label
                .. (row.detail and "  |cffaaaaaa" .. row.detail .. "|r" or ""))
            line:Show()
        else
            line:Hide()
        end
    end
end

local function OnReadyCheckStarted(initiator, duration, mock)
    WarlockHudReadyCheck.currentReadyStatus = nil
    WarlockHudReadyCheck.isMock = mock == true
    local frame = EnsureWindow()
    local safeInitiator = not Safe(initiator) and initiator or "Unknown"
    local safeDuration = not Safe(duration) and type(duration) == "number"
        and duration or nil
    frame.status:SetText((mock and "Local preview" or "Ready check started")
        .. " - " .. tostring(safeInitiator or "Unknown")
        .. (safeDuration and (" - " .. tostring(math.floor(safeDuration + 0.5)) .. "s") or ""))
    WarlockHudReadyCheck.Refresh()
    frame:Show()
end

local function RefreshReadyStatus()
    if not GetReadyCheckStatus then
        WarlockHudReadyCheck.currentReadyStatus = nil
    else
        local ok, status = pcall(GetReadyCheckStatus, "player")
        WarlockHudReadyCheck.currentReadyStatus = ok and not Safe(status)
            and status or nil
    end
    WarlockHudReadyCheck.Refresh()
end

function WarlockHudReadyCheck.StartTest()
    OnReadyCheckStarted(UnitName and UnitName("player") or "Test Player", 30, true)
end

local events = CreateFrame("Frame")
events:RegisterEvent("READY_CHECK")
events:RegisterEvent("READY_CHECK_CONFIRM")
events:RegisterEvent("READY_CHECK_FINISHED")
events:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
events:RegisterUnitEvent("UNIT_AURA", "player", "pet")
events:RegisterEvent("BAG_UPDATE_DELAYED")
events:RegisterUnitEvent("UNIT_PET", "player")
events:RegisterUnitEvent("UNIT_HEALTH", "pet")
events:SetScript("OnEvent", function(_, event, ...)
    if event == "READY_CHECK" then
        OnReadyCheckStarted(...)
        RefreshReadyStatus()
    elseif event == "READY_CHECK_CONFIRM" then
        if not WarlockHudReadyCheck.isMock then RefreshReadyStatus() end
    elseif event == "READY_CHECK_FINISHED" then
        if not WarlockHudReadyCheck.isMock and window and window:IsShown() then
            window.status:SetText("Ready check finished - local checklist remains open.")
        end
        if not WarlockHudReadyCheck.isMock then
            WarlockHudReadyCheck.currentReadyStatus = nil
            WarlockHudReadyCheck.Refresh()
        end
    elseif window and window:IsShown() then
        WarlockHudReadyCheck.Refresh()
    end
end)
