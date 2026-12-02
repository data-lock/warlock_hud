-- Readiness assistant. Real observations come from the shared, guarded aura
-- observer in Warlock_Hud.lua; fixtures use the same row builder and renderer.
WarlockHudReadyCheck = {}

local function IsSecret(value)
    return issecretvalue and issecretvalue(value)
end

local COLORS = {
    ready = { name = "Ready", tooltip = "Required effect or condition confirmed.", color = { 0.35, 0.82, 0.45 }, order = 3 },
    missing = { name = "Missing", tooltip = "Required effect or condition confirmed absent.", color = { 1, 0.3, 0.25 }, order = 1 },
    expiring = { name = "Expiring", tooltip = "Effect is active and below the configured time threshold.", color = { 1, 0.72, 0.2 }, order = 2 },
    unknown = { name = "Unknown", tooltip = "The client cannot safely confirm this check.", color = { 0.72, 0.74, 0.78 }, order = 4 },
    optional = { name = "Optional", tooltip = "This check does not affect the readiness summary.", color = { 0.96, 0.72, 0.24 }, order = 5 },
    notApplicable = { name = "Not Available", tooltip = "No matching group provider was detected; this check is not applicable.", color = { 0.48, 0.68, 0.82 }, order = 6 },
}
local ICON = {
    wellfed = 134062,
    flask = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(13512) or 134821,
    spelldamage = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(13454)
        or "Interface\\Icons\\INV_Potion_25",
    shadow = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(9264)
        or "Interface\\Icons\\INV_Potion_46",
    elixir = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(13454) or 134829,
    owl = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(250337)
        or "Interface\\Icons\\INV_Potion_164",
    manaregen = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(20007)
        or 134856,
    wickedregen = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(250336)
        or "Interface\\Icons\\Trade_Alchemy_DPotion_A22",
    greaterfortitude = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(250335)
        or "Interface\\Icons\\INV_Potion_45",
    phalanx = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(250329)
        or "Interface\\Icons\\Trade_Alchemy_DPotion_A25",
    whale = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(250348)
        or "Interface\\Icons\\INV_Potion_163",
    coating = 135990,
    armor = 136147, int = 136090, motw = 136078, fort = 135987,
    spirit = 135898,
    kings = C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(20217) or 135993,
    salv = C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(1038)
        or "Interface\\Icons\\Spell_Holy_SealOfSalvation",
    burningshadow = C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(18789) or 136172,
    felstamina = C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(18790) or 136172,
    touchoffire = C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(18791) or 136172,
    felenergy = C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(18792) or 136172,
    shards = 134075, demon = 136172, petHealth = 132886,
    healthstone = C_Item and C_Item.GetItemIconByID
        and C_Item.GetItemIconByID(5512) or "Interface\\Icons\\INV_Stone_04",
    soulstone = C_Item and C_Item.GetItemIconByID
        and C_Item.GetItemIconByID(5232) or 136210,
    fishingrod = 132931,
}
local EFFECT_NAMES = {
    spelldamage = "Greater Arcane Elixir", shadow = "Shadow Power Elixir",
    fire = "Fire Power Elixir", owl = "Elixir of the Owl",
    manaregen = "Mageblood Elixir", wickedregen = "Wicked Regeneration Elixir",
    greaterfortitude = "Greater Fortitude Elixir", phalanx = "Elixir of the Phalanx",
    whale = "Elixir of the Whale",
}
local ELIXIR_LABELS = {
    spelldamage = "Greater Arcane", shadow = "Shadow Power", fire = "Fire Power",
    owl = "Owl", manaregen = "Mageblood", wickedregen = "Wicked Regeneration",
    greaterfortitude = "Greater Fortitude", phalanx = "Phalanx", whale = "Whale",
}
local ELIXIR_KEYS = { "spelldamage", "shadow", "fire", "owl", "manaregen",
    "wickedregen", "greaterfortitude", "phalanx", "whale" }
local ELIXIR_KEY_SET = {}
for _, key in ipairs(ELIXIR_KEYS) do ELIXIR_KEY_SET[key] = true end
local SACRIFICE_ROWS = {
    { key = "burningshadow", label = "Burning Shadow", hint = "Imp sacrifice effect." },
    { key = "felstamina", label = "Fel Stamina", hint = "Voidwalker sacrifice effect." },
    { key = "touchoffire", label = "Touch of Fire", hint = "Succubus or Incubus sacrifice effect." },
    { key = "felenergy", label = "Fel Energy", hint = "Felhunter sacrifice effect." },
}
local fixtures = {
    scroll = {},
    observed = {},
    none = { wellfed = "missing", flask = "missing",
        spelldamage = "missing", shadow = "missing", fire = "missing", owl = "missing",
        manaregen = "missing", wickedregen = "missing", greaterfortitude = "missing",
        phalanx = "missing", whale = "missing", weaponCoating = "missing", armor = "missing",
        int = "missing", motw = "missing", fort = "missing", spirit = "missing",
        shards = "missing", demon = "missing", pet = "missing", petHealth = "missing",
        kings = "missing", salv = "missing",
        healthstone = "missing", soulstone = "missing", fishingrod = "missing" },
    no_buffs_rod = {
        wellfed = "missing", flask = "missing", spelldamage = "missing",
        shadow = "missing", fire = "missing", owl = "missing", manaregen = "missing",
        wickedregen = "missing", greaterfortitude = "missing", phalanx = "missing",
        whale = "missing",
        weaponCoating = "missing", armor = "missing", int = "missing",
        motw = "missing", fort = "missing", spirit = "missing",
        kings = "missing", salv = "missing", sacrifice = "missing",
        burningshadow = "missing", felstamina = "missing",
        touchoffire = "missing", felenergy = "missing",
        shards = "missing", demon = "ready", pet = "ready",
        fishingrod = "equipped", allGroupBuffs = true,
    },
    ready = { wellfed = "ready", flask = "ready", spelldamage = "ready",
        weaponCoating = "ready", armor = "ready", int = "ready", motw = "ready",
        fort = "ready", spirit = "ready", kings = "ready", salv = "ready",
        pet = "ready", shards = "ready",
        demon = "ready", petHealth = "ready", healthstone = "ready",
        soulstone = "ready", fishingrod = "ready" },
    flask_elixir_missing = { flask = "ready", spelldamage = "missing" },
    correct_elixir = { spelldamage = "ready" },
    wrong_elixir = { spelldamage = "missing", fire = "ready" },
    multiple = { flask = "ready", spelldamage = "ready" },
    expiring = { wellfed = "expiring", flask = "expiring", spelldamage = "expiring",
        int = "expiring" },
    duration_unavailable = { flask = "duration_unavailable", spelldamage = "duration_unavailable" },
    missing_armor = { armor = "missing" },
    group_buffs = { int = "ready", motw = "ready", fort = "ready", spirit = "ready",
        kings = "ready", salv = "ready" },
    provider_absent = { solo = true },
    solo = { solo = true },
    protected = { wellfed = "unknown", flask = "unknown",
        spelldamage = "unknown", shadow = "unknown", fire = "unknown", owl = "unknown",
        manaregen = "unknown", wickedregen = "unknown", greaterfortitude = "unknown",
        phalanx = "unknown", whale = "unknown",
        armor = "unknown", int = "unknown", motw = "unknown", fort = "unknown",
        spirit = "unknown", kings = "unknown", salv = "unknown" },
    pet_missing = { pet = "missing", petHealth = "unknown", demon = "missing" },
    sacrifice = { pet = "missing", demon = "ready",
        burningshadow = "ready", felstamina = "ready" },
    soulstone_unknown = { soulstone = "unknown" },
    soulstone_unassigned = { soulstone = "unassigned" },
    soulstone_cooldown = { soulstone = "cooldown" },
}

local function Profile()
    return WarlockHudAPI and WarlockHudAPI.GetProfile and WarlockHudAPI.GetProfile()
end

local function MockSnapshot(key, real, explicitMode)
    local fixture = WarlockHudReadyCheck.mockFixture
    local mode = explicitMode or (fixture and fixtures[fixture] and fixtures[fixture][key])
    if mode == nil then return real end
    if mode == "unknown" then return { known = false } end
    if mode == "missing" then return { known = true, active = false } end
    local remaining = mode == "expiring" and 120 or 2520
    if mode == "duration_unavailable" then remaining = nil end
    local names = {
        flask = "Flask of Supreme Power", spelldamage = "Greater Arcane Elixir",
        shadow = "Elixir of Shadow Power", fire = "Elixir of Fire Power",
        owl = "Elixir of the Owl", manaregen = "Greater Mageblood Elixir",
        wickedregen = "Elixir of Wicked Regeneration",
        greaterfortitude = "Elixir of Greater Fortitude",
        phalanx = "Elixir of the Phalanx", whale = "Elixir of the Whale",
        wellfed = "Well Fed",
        armor = "Demon Armor", int = "Arcane Intellect", motw = "Mark of the Wild",
        fort = "Power Word: Fortitude", spirit = "Divine Spirit",
        kings = "Blessing of Kings", salv = "Blessing of Salvation",
        burningshadow = "Burning Shadow", felstamina = "Fel Stamina",
        touchoffire = "Touch of Fire", felenergy = "Fel Energy",
        sacrifice = "Demonic Sacrifice", shards = "Soul Shards above reserve",
        healthstone = "Healthstone carried", soulstone = "Assigned recipient covered",
        weaponCoating = "Wizard Oil active", petHealth = "Above 35%",
        fishingrod = "No fishing rod equipped",
    }
    return { known = true, aura = { active = true, name = names[key] or key,
        remaining = remaining, durationUnavailable = remaining == nil, icon = ICON[key] } }
end

local function Observe(key)
    local api = WarlockHudAPI
    local snapshot = api and api.ObserveReadyCheckEffect
        and api.ObserveReadyCheckEffect(key) or { known = false }
    return MockSnapshot(key, snapshot)
end

local function FormatAura(aura)
    if not aura then return nil end
    local duration = aura.remaining
    local timeLabel
    if type(duration) == "number" then
        timeLabel = duration >= 3600 and (math.floor(duration / 3600) .. "h")
            or duration >= 60 and (math.floor(duration / 60) .. "m")
            or (math.floor(duration) .. "s")
    elseif aura.durationUnavailable then
        timeLabel = "duration unavailable"
    end
    return (aura.name or "Active") .. (timeLabel and (" · " .. timeLabel) or "")
end

local function AsRow(key, label, snapshot, required, detail, icon, hint)
    local rowIcon = icon
    if not ELIXIR_KEY_SET[key] and snapshot and snapshot.aura then
        rowIcon = snapshot.aura.icon or icon
    end
    if not required then
    return { key = key, label = label, state = "optional",
            detail = detail or (snapshot and FormatAura(snapshot.aura)),
            icon = rowIcon,
            hint = hint, counted = false }
    end
    if not snapshot or not snapshot.known then
        return { key = key, label = label, state = "unknown", detail = detail,
            icon = icon, hint = hint, counted = true }
    end
    local aura = snapshot.aura
    if not aura then
        return { key = key, label = label, state = "missing", detail = detail,
            icon = icon, hint = hint, counted = true }
    end
    local duration = aura.remaining
    local threshold = ((Profile() or {}).readyCheck or {}).expiringMinutes or 5
    local state = type(duration) == "number" and duration < threshold * 60
        and "expiring" or "ready"
    return { key = key, label = label, state = state,
        detail = FormatAura(aura), icon = rowIcon,
        hint = hint, counted = true }
end

local function SafePet()
    if not UnitExists or not UnitIsDeadOrGhost then return nil end
    local ok, exists, dead = pcall(function()
        local present = UnitExists("pet")
        return present, present and UnitIsDeadOrGhost("pet")
    end)
    if not ok or IsSecret(exists) or IsSecret(dead) then return nil end
    return exists and not dead or false
end

local function PetHealth()
    if not UnitHealthPercent or not CurveConstants or not CurveConstants.ScaleTo100 then
        return nil
    end
    local ok, percent = pcall(UnitHealthPercent, "pet", false,
        CurveConstants.ScaleTo100)
    if not ok or IsSecret(percent) or type(percent) ~= "number" then return nil end
    return percent > 35
end

local function SafeInventoryFishingPole()
    if InCombatLockdown() or not GetInventoryItemID or not C_Item
        or not C_Item.GetItemInfoInstant then return nil end
    local ok, itemID = pcall(GetInventoryItemID, "player", INVSLOT_MAINHAND or 16)
    if not ok or IsSecret(itemID) then return nil end
    if not itemID then return false end
    local good, _, _, _, _, _, _, subclass = pcall(C_Item.GetItemInfoInstant, itemID)
    if not good or IsSecret(subclass) or type(subclass) ~= "number" then return nil end
    local fishing = Enum and Enum.ItemWeaponSubclass
        and (Enum.ItemWeaponSubclass.Fishingpole or Enum.ItemWeaponSubclass.FishingPole) or 20
    return subclass == fishing
end

local function ShardSnapshot()
    local count = WarlockHudAPI and WarlockHudAPI.GetSoulShardCount
        and WarlockHudAPI.GetSoulShardCount()
    if type(count) ~= "number" or IsSecret(count) then return nil end
    return count
end

local function HealthstoneCount()
    if not C_Item or not C_Item.GetItemCount or not WarlockHudPlayerEffects then return nil end
    for _, stone in ipairs(WarlockHudPlayerEffects.Stones or {}) do
        if stone.name == "Healthstone" then
            local count = 0
            for _, id in ipairs(stone.ids) do
                local ok, amount = pcall(C_Item.GetItemCount, id)
                if not ok or IsSecret(amount) or type(amount) ~= "number" then return nil end
                count = count + amount
            end
            return count
        end
    end
end

local function SoulstoneInventoryState()
    if not C_Item or not C_Item.GetItemCount or not WarlockHudPlayerEffects then
        return nil, nil
    end
    local soulstone
    for _, stone in ipairs(WarlockHudPlayerEffects.Stones or {}) do
        if stone.name == "Soulstone" then soulstone = stone; break end
    end
    if not soulstone then return nil, nil end

    local count, ready = 0, nil
    for _, itemID in ipairs(soulstone.ids) do
        local ok, amount = pcall(C_Item.GetItemCount, itemID)
        if not ok or IsSecret(amount) or type(amount) ~= "number" then
            return nil, nil
        end
        count = count + amount
        if amount > 0 and ready == nil then
            if not C_Item.GetItemCooldown or not GetTime then return count, nil end
            local good, start, duration = pcall(C_Item.GetItemCooldown, itemID)
            if not good or IsSecret(start) or IsSecret(duration)
                or type(start) ~= "number" or type(duration) ~= "number" then
                return count, nil
            end
            ready = duration <= 0 or start + duration <= GetTime()
        end
    end
    return count, ready
end

local function ApplicableGroup(key, mode)
    local fixture = WarlockHudReadyCheck.mockFixture
        and fixtures[WarlockHudReadyCheck.mockFixture]
    if WarlockHudReadyCheck.mockFixture == "ready"
        or WarlockHudReadyCheck.mockFixture == "group_buffs" then
        return mode ~= "never"
    end
    if fixture and fixture.solo then return mode == "always" end
    if fixture and fixture.allGroupBuffs then return mode ~= "never" end
    if mode == "never" then return false end
    if mode == "always" then return true end
    return WarlockHudAPI and WarlockHudAPI.ReadyCheckGroupProvider
        and WarlockHudAPI.ReadyCheckGroupProvider(key) == true or false
end

local function BuildRows()
    local config = (Profile() or {}).readyCheck or {}
    local required = config.required or {}
    local display = config.display or {}
    local fixture = WarlockHudReadyCheck.mockFixture
        and fixtures[WarlockHudReadyCheck.mockFixture]
    local sections = {
        { key = "consumables", title = "Consumables", rows = {} },
        { key = "buffs", title = "Buffs", rows = {} },
        { key = "warlock", title = "Warlock", rows = {} },
    }
    local sectionByKey = {}
    for _, entry in ipairs(sections) do sectionByKey[entry.key] = entry end
    local function Add(section, key, label, snap, isRequired, detail, icon, hint)
        local target = sectionByKey[section]
        if not target then return end
        if display[key] == "hide" then return end
        local row = AsRow(key, label,
            snap, isRequired, detail, icon, hint)
        target.rows[#target.rows + 1] = row
        return row
    end

    local wellfed = Observe("wellfed")
    Add("consumables", "wellfed", "Well Fed", wellfed, required.wellfed,
        nil, ICON.wellfed, "Any recognized food buff satisfies this check.")

    local flask = Observe("flask")
    Add("consumables", "flask", "Flask", flask, required.flask,
        nil, ICON.flask, "Recognized flask effects are matched through tracked consumables.")

    for _, key in ipairs(ELIXIR_KEYS) do
        local snapshot = Observe(key)
        if fixture and fixture[key] then
            snapshot = MockSnapshot(key, snapshot, fixture[key])
        end
        Add("consumables", key, ELIXIR_LABELS[key], snapshot, required[key],
            nil, ICON[key] or ICON.elixir,
            "Tracks " .. EFFECT_NAMES[key] .. " independently.")
    end

    local coatingReader = WarlockHudAPI and (WarlockHudAPI.GetWeaponCoating
        or WarlockHudAPI.GetWeaponCoatingStatus)
    local coating, coatingMs
    if coatingReader and not InCombatLockdown() then coating, coatingMs = coatingReader() end
    if WarlockHudReadyCheck.mockFixture then
        local mode = fixtures[WarlockHudReadyCheck.mockFixture].weaponCoating
        if mode == "ready" then coating, coatingMs = "oil", nil
        elseif mode == "missing" then coating, coatingMs = false, nil end
    end
    local coatingSnap
    if coating == "oil" or coating == "spellstone" or coating == "firestone" then
        coatingSnap = { known = true, aura = { active = true,
            name = coating == "oil" and "Wizard Oil" or coating == "spellstone"
                and "Spellstone" or "Firestone",
            icon = ICON.coating, remaining = type(coatingMs) == "number"
                and coatingMs / 1000 or nil } }
    elseif coating == false then coatingSnap = { known = true, active = false }
    else coatingSnap = { known = false } end
    Add("consumables", "weaponCoating", "Weapon Coating", coatingSnap,
        required.weaponCoating, nil, ICON.coating,
        "Wizard Oil and weapon stones are detected by the existing enchant reader.")

    Add("warlock", "armor", "Demon Armor / Skin", Observe("armor"), required.armor,
        nil, ICON.armor)
    local groupDefinitions = {
        { "int", "Intellect", ICON.int }, { "motw", "Mark of the Wild", ICON.motw },
        { "fort", "Fortitude", ICON.fort }, { "spirit", "Divine Spirit", ICON.spirit },
        { "kings", "Blessing of Kings", ICON.kings },
        { "salv", "Blessing of Salvation", ICON.salv },
    }
    for _, entry in ipairs(groupDefinitions) do
        local mode = (config.groupBuffs or {})[entry[1]] or "provider"
        local applies = ApplicableGroup(entry[1], mode)
        local snap = Observe(entry[1])
        local isRequired = applies and required[entry[1]] ~= false
        local row = Add("buffs", entry[1], entry[2], snap, isRequired,
            not applies and "No matching provider detected" or nil,
            entry[3],
            "Group availability controls whether this check applies; it does not prove the provider can cast it.")
        if row and not applies then row.state = "notApplicable" end
    end

    local shards = ShardSnapshot()
    if fixture and fixture.shards == "ready" then
        shards = (config.shardReserve or 8) + 1
    elseif fixture and fixture.shards == "missing" then
        shards = config.shardReserve or 8
    elseif fixture and fixture.shards == "unknown" then shards = nil end
    local shardSnap = shards and { known = true,
        aura = shards > (config.shardReserve or 8) and { active = true,
            name = tostring(shards) .. " carried", icon = ICON.shards } or nil }
        or { known = false }
    if shardSnap.known and not shardSnap.aura then shardSnap.active = false end
    Add("warlock", "shards", "Soul Shards", shardSnap, required.shards,
        shards and (shards .. " carried · reserve " .. (config.shardReserve or 8)) or nil,
        ICON.shards, "Must be above the configured reserve.")

    local pet = SafePet()
    if fixture and fixture.pet == "missing" then pet = false elseif fixture and fixture.pet == "ready" then pet = true end
    local demonSnap
    if pet == true then demonSnap = { known = true, aura = { active = true,
        name = "Demon active", icon = ICON.demon } }
    elseif pet == false then demonSnap = Observe("sacrifice")
    else demonSnap = { known = false } end
    if fixture and fixture.demon == "missing" then demonSnap = { known = true, active = false }
    elseif fixture and fixture.demon == "ready" then
        demonSnap = MockSnapshot("demon", demonSnap, "ready")
    end
    Add("warlock", "demon", "Demon / Sacrifice", demonSnap, required.demon,
        nil, ICON.demon, "An active demon or recognized Demonic Sacrifice effect satisfies this check.")

    local sacrificeTalent = WarlockHudAPI and WarlockHudAPI.KnowsDemonicSacrificeTalent
        and WarlockHudAPI.KnowsDemonicSacrificeTalent() == true
    if sacrificeTalent or display.burningshadow == "show"
        or display.felstamina == "show" or display.touchoffire == "show"
        or display.felenergy == "show" then
        for _, entry in ipairs(SACRIFICE_ROWS) do
            if sacrificeTalent or display[entry.key] == "show" then
            local snapshot = Observe(entry.key)
            local detail = not sacrificeTalent and "Requires Demonic Sacrifice talent"
                or snapshot.aura and FormatAura(snapshot.aura)
                or snapshot.known and "Not active" or "Cannot verify safely"
            local row = Add("warlock", entry.key, entry.label, snapshot, false,
                detail, ICON[entry.key], entry.hint)
            if row and not sacrificeTalent then row.state = "notApplicable" end
            end
        end
    end

    local sacrificed = pet == false and demonSnap.aura ~= nil
    local petHealth
    if pet == false then petHealth = false
    elseif pet == true then petHealth = PetHealth() end
    if fixture and fixture.petHealth == "ready" then petHealth = true
    elseif fixture and fixture.petHealth == "missing" then petHealth = false
    elseif fixture and fixture.petHealth == "unknown" then petHealth = nil end
    local petSnap = petHealth == nil and { known = false }
        or petHealth and { known = true, aura = { active = true,
            name = "Above 35%", icon = ICON.petHealth } }
        or { known = true, active = false }
    local petHealthDetail = pet == false and "No active pet"
        or petHealth == false and "Below 35%"
        or petHealth == nil and pet == true
            and "Health is protected; status icon follows the native 35% threshold"
    local petHealthRow = Add("warlock", "petHealth", "Pet Health", petSnap,
        required.petHealth and not sacrificed,
        petHealthDetail, ICON.petHealth)
    if petHealthRow and petHealth == nil and pet == true and petHealthRow.counted then
        petHealthRow.nativePetHealth = true
        petHealthRow.counted = false
    end

    local healthstones = HealthstoneCount()
    if fixture and fixture.healthstone == "ready" then healthstones = 1
    elseif fixture and fixture.healthstone == "missing" then healthstones = 0
    elseif fixture and fixture.healthstone == "unknown" then healthstones = nil end
    local healthstoneSnap = healthstones == nil and { known = false }
        or healthstones > 0 and { known = true, aura = { active = true,
            name = tostring(healthstones) .. " carried", icon = ICON.healthstone } }
        or { known = true, active = false }
    Add("warlock", "healthstone", "Healthstone", healthstoneSnap,
        required.healthstone, nil, ICON.healthstone)

    local soulstoneWarning = WarlockHudSoulstoneWarningState or {}
    local soulstoneTarget
    if WarlockHudSoulstoneAssignmentTarget then
        soulstoneTarget = WarlockHudSoulstoneAssignmentTarget()
    else
        soulstoneTarget = soulstoneWarning.target
    end
    local soulstoneStatus = soulstoneWarning.status
    local soulstoneCount, soulstoneCooldownReady = SoulstoneInventoryState()
    if soulstoneCount == nil and type(soulstoneWarning.owned) == "boolean" then
        soulstoneCount = soulstoneWarning.owned and 1 or 0
    end
    if soulstoneCooldownReady == nil and type(soulstoneWarning.ready) == "boolean" then
        soulstoneCooldownReady = soulstoneWarning.ready
    end
    if not soulstoneTarget then soulstoneStatus = nil end
    if fixture and fixture.soulstone == "unassigned" then
        soulstoneTarget, soulstoneStatus = nil, nil
        soulstoneCount, soulstoneCooldownReady = 1, true
    elseif fixture and fixture.soulstone == "cooldown" then
        soulstoneTarget, soulstoneStatus = nil, nil
        soulstoneCount, soulstoneCooldownReady = 1, false
    end

    local soulstoneSnap, soulstoneDetail = { known = false }, nil
    local soulstoneRequired = required.soulstone
    if soulstoneTarget then
        if soulstoneStatus == true then
            soulstoneSnap = { known = true, aura = { active = true,
                name = "Assigned recipient covered", icon = ICON.soulstone } }
        elseif soulstoneStatus == false and soulstoneWarning.ready == true then
            soulstoneSnap = { known = true, active = false }
            soulstoneDetail = "Assigned recipient is missing Soulstone"
        end
    elseif soulstoneCooldownReady == true then
        soulstoneSnap = { known = true, active = false }
        soulstoneRequired = true
        soulstoneDetail = soulstoneCount and soulstoneCount > 0
            and "Unassigned · ready to cast" or "No Soulstone carried · ready to cast"
    elseif soulstoneCount and soulstoneCount > 0 and soulstoneCooldownReady == false then
        soulstoneSnap = { known = true, aura = { active = true,
            name = "Soulstone on cooldown", icon = ICON.soulstone } }
        soulstoneDetail = "No assignment; Soulstone is on cooldown"
    end
    soulstoneSnap = MockSnapshot("soulstone", soulstoneSnap)
    Add("warlock", "soulstone", "Assigned Soulstone", soulstoneSnap,
        soulstoneRequired, soulstoneDetail, ICON.soulstone,
        "Soulstone is missing when ready to cast, whether unassigned or absent from inventory.")

    if required.fishingrod or display.fishingrod == "show" then
        local fishing = SafeInventoryFishingPole()
        if fixture and (fixture.fishingrod == "equipped" or fixture.fishingrod == "missing") then
            fishing = true
        elseif fixture and (fixture.fishingrod == "unequipped" or fixture.fishingrod == "ready") then
            fishing = false
        end
        local snap = fishing == nil and { known = false }
            or fishing and { known = true, active = false }
            or { known = true, aura = { active = true, name = "No fishing rod equipped",
                icon = ICON.fishingrod } }
        Add("warlock", "fishingrod", "Fishing Rod", snap, true,
            fishing and "Unequip before combat" or nil, ICON.fishingrod)
    end

    -- Display overrides affect visibility only; they never fabricate readiness.
    -- Sacrifice rows can be forced visible for testing; observations remain real.
    for _, section in ipairs(sections) do
        for _, row in ipairs(section.rows) do
            if display[row.key] == "show"
                and (row.state == "optional" or row.state == "notApplicable") then
                row.counted = false
            end
        end
    end

    local totals = { ready = 0, missing = 0, expiring = 0, unknown = 0,
        notAvailable = 0 }
    if WarlockHudReadyCheck.mockFixture == "scroll" then
        local states = { "ready", "missing", "expiring", "unknown", "optional", "notApplicable" }
        local icons = { 134400, 136197, 132864, 136116, 134829 }
        local names = { "Consumables", "Buffs", "Warlock" }
        for index = 1, 30 do
            local section = sections[((index - 1) % #sections) + 1]
            local state = states[((index - 1) % #states) + 1]
            local counted = state ~= "optional" and state ~= "notApplicable"
            section.rows[#section.rows + 1] = {
                key = "scrollPreview" .. index,
                label = "Preview check " .. string.format("%02d", index),
                detail = names[((index - 1) % #names) + 1]
                    .. " · Long localized preview effect · 42m",
                state = state, icon = icons[((index - 1) % #icons) + 1],
                counted = counted,
                hint = "Synthetic row used only to verify Ready Check scrolling.",
            }
        end
    end
    for _, section in ipairs(sections) do
        table.sort(section.rows, function(a, b)
            return COLORS[a.state].order < COLORS[b.state].order
        end)
        for _, row in ipairs(section.rows) do
            if row.nativePetHealth then
                totals.nativePetHealth = true
            elseif row.state == "notApplicable" then
                if config.showOptional or display[row.key] == "show" then
                    totals.notAvailable = totals.notAvailable + 1
                end
            elseif row.counted then
                totals[row.state] = (totals[row.state] or 0) + 1
            end
        end
    end
    return sections, totals
end

local window
local ROW_HEIGHT, SECTION_HEIGHT = 32, 22
local DISPLAY_LABELS = {
    wellfed = "Well Fed", flask = "Flask",
    spelldamage = "Greater Arcane", shadow = "Shadow Power",
    fire = "Fire Power", owl = "Owl", manaregen = "Mageblood",
    wickedregen = "Wicked Regen", greaterfortitude = "Greater Fortitude",
    phalanx = "Phalanx", whale = "Whale",
    weaponCoating = "Weapon", armor = "Armor", int = "Int",
    motw = "MOTW", fort = "Fort", spirit = "Spirit",
    kings = "Kings", salv = "Salv",
    burningshadow = "Burning Shadow", felstamina = "Fel Stamina",
    touchoffire = "Touch of Fire", felenergy = "Fel Energy",
    shards = "Shards", demon = "Demon/Sac", petHealth = "Pet HP",
    healthstone = "Healthstone", soulstone = "Soulstone", fishingrod = "Rod",
}
local STATUS_TEXTURES = {
    ready = "Interface\\AddOns\\Warlock_Hud\\Textures\\ReadyCheck\\Ready.tga",
    missing = "Interface\\AddOns\\Warlock_Hud\\Textures\\ReadyCheck\\Missing.tga",
    expiring = "Interface\\AddOns\\Warlock_Hud\\Textures\\ReadyCheck\\Expiring.tga",
    unknown = "Interface\\AddOns\\Warlock_Hud\\Textures\\ReadyCheck\\Unknown.tga",
    optional = "Interface\\AddOns\\Warlock_Hud\\Textures\\ReadyCheck\\Optional.tga",
    notApplicable = "Interface\\AddOns\\Warlock_Hud\\Textures\\ReadyCheck\\NotApplicable.tga",
}

local function CreatePetThresholdCurve(ready)
    if not C_CurveUtil or not C_CurveUtil.CreateColorCurve or not CreateColor
        or not Enum or not Enum.LuaCurveType then return nil end
    local ok, curve = pcall(C_CurveUtil.CreateColorCurve)
    if not ok or not curve then return nil end
    local lowAlpha, highAlpha = ready and 0 or 1, ready and 1 or 0
    local configured = pcall(function()
        curve:SetType(Enum.LuaCurveType.Linear)
        curve:AddPoint(0, CreateColor(1, 1, 1, lowAlpha))
        curve:AddPoint(0.35, CreateColor(1, 1, 1, lowAlpha))
        curve:AddPoint(0.36, CreateColor(1, 1, 1, highAlpha))
        curve:AddPoint(1, CreateColor(1, 1, 1, highAlpha))
    end)
    return configured and curve or nil
end

local PET_READY_CURVE = CreatePetThresholdCurve(true)
local PET_MISSING_CURVE = CreatePetThresholdCurve(false)

local function SetNativePetStatusAlpha(icon, curve)
    if not UnitHealthPercent or not curve then return false end
    local ok, color = pcall(UnitHealthPercent, "pet", false, curve)
    if not ok or not color or not color.GetRGBA then return false end
    local readOK, _, _, _, alpha = pcall(color.GetRGBA, color)
    if not readOK then return false end
    -- Alpha may be protected; SetAlpha is a native sink that accepts it safely.
    icon:SetAlpha(alpha)
    icon:Show()
    return true
end

local function CreateRow(parent)
    local row = CreateFrame("Frame", nil, parent)
    row:SetHeight(ROW_HEIGHT)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(22, 22)
    row.icon:SetPoint("LEFT", row, "LEFT", 4, 0)
    row.statusIcon = row:CreateTexture(nil, "OVERLAY")
    row.statusIcon:SetSize(16, 16)
    row.statusIcon:SetPoint("LEFT", row, "LEFT", 4, 0)
    row.petReadyIcon = row:CreateTexture(nil, "OVERLAY")
    row.petReadyIcon:SetSize(16, 16)
    row.petReadyIcon:SetPoint("CENTER", row.statusIcon, "CENTER")
    row.petReadyIcon:SetTexture(STATUS_TEXTURES.ready)
    row.petMissingIcon = row:CreateTexture(nil, "OVERLAY")
    row.petMissingIcon:SetSize(16, 16)
    row.petMissingIcon:SetPoint("CENTER", row.statusIcon, "CENTER")
    row.petMissingIcon:SetTexture(STATUS_TEXTURES.missing)
    row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.label:SetPoint("LEFT", row.icon, "RIGHT", 5, 0)
    row.label:SetPoint("RIGHT", row.statusIcon, "LEFT", -4, 0)
    row.label:SetJustifyH("LEFT")
    row.label:SetWordWrap(false)
    row.background = row:CreateTexture(nil, "BACKGROUND")
    row.background:SetAllPoints(row)
    row.gridRight = row:CreateTexture(nil, "BORDER")
    row.gridRight:SetPoint("TOPRIGHT", row, "TOPRIGHT", -1, 0)
    row.gridRight:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -1, 0)
    row.gridRight:SetWidth(1)
    row.gridRight:SetColorTexture(0.82, 0.68, 0.38, 0.10)
    row.gridBottom = row:CreateTexture(nil, "BORDER")
    row.gridBottom:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
    row.gridBottom:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 0, 0)
    row.gridBottom:SetHeight(1)
    row.gridBottom:SetColorTexture(0.82, 0.68, 0.38, 0.10)
    row:EnableMouse(true)
    row:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.rowLabel or "")
        if self.rowDetail and self.rowDetail ~= "" then
            GameTooltip:AddLine(self.rowDetail, 0.85, 0.85, 0.85, true)
        end
        local state = self.rowState and COLORS[self.rowState]
        if state then GameTooltip:AddLine(state.name, 1, 1, 1, true) end
        if self.hint then GameTooltip:AddLine(self.hint, 1, 1, 1, true) end
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return row
end

local function CreateSection(parent)
    local section = CreateFrame("Frame", nil, parent)
    section.header = section:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    section.header:SetPoint("TOPLEFT", section, "TOPLEFT", 2, 0)
    section.header:SetTextColor(1, 0.82, 0.2)
    section.divider = section:CreateTexture(nil, "ARTWORK")
    section.divider:SetPoint("LEFT", section.header, "RIGHT", 8, 0)
    section.divider:SetPoint("RIGHT", section, "RIGHT", -4, 0)
    section.divider:SetHeight(1)
    section.divider:SetColorTexture(0.65, 0.5, 0.25, 0.35)
    section.rows = {}
    return section
end

local function EnsureWindow()
    if window then return window end
    window = CreateFrame("Frame", "WarlockHudReadyCheckWindow", UIParent)
    window:SetSize(560, 390)
    window:SetResizable(false)
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    window:SetClampedToScreen(true)
    window:SetMovable(true)
    window:EnableMouse(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", window.StopMovingOrSizing)
    WarlockHudWindowChrome.SetBackground(window, 0.92)
    WarlockHudWindowChrome.AddBorder(window)

    window.title = window:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    window.title:SetPoint("TOPLEFT", window, "TOPLEFT", 14, -10)
    window.title:SetText("Warlock Ready Check")
    window.combatWarning = window:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    window.combatWarning:SetPoint("TOPRIGHT", window, "TOPRIGHT", -38, -14)
    window.combatWarning:SetWidth(310)
    window.combatWarning:SetJustifyH("RIGHT")
    window.combatWarning:SetTextColor(1, 0.72, 0.2)
    window.combatWarning:SetWordWrap(false)
    window.summary = CreateFrame("Frame", nil, window)
    window.summary:SetPoint("TOPLEFT", window.title, "BOTTOMLEFT", 0, -4)
    window.summary:SetSize(window:GetWidth() - 32, 16)
    window.summary.chips = {}
    for _, key in ipairs({ "ready", "missing", "expiring", "unknown", "notAvailable" }) do
        local chip = window.summary:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        chip:SetJustifyH("LEFT")
        window.summary.chips[key] = chip
    end
    window.summary.nativeChips = {}
    for _, key in ipairs({ "ready", "missing" }) do
        local chip = window.summary:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        chip:SetJustifyH("LEFT")
        window.summary.nativeChips[key] = chip
    end
    WarlockHudWindowChrome.CreateCloseButton(window, function() window:Hide() end)

    window.content = CreateFrame("Frame", nil, window)
    window.content:SetPoint("TOPLEFT", window, "TOPLEFT", 14, -58)
    window.content:SetSize(window:GetWidth() - 28, 1)
    window.sections = {}

    window.close = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    window.close:SetSize(100, 24)
    window.close:SetPoint("BOTTOM", window, "BOTTOM", 0, 9)
    window.close:SetText("Close")
    WarlockHudWindowChrome.StyleButton(window.close)
    window.close:SetScript("OnClick", function() window:Hide() end)
    window:SetScript("OnSizeChanged", function()
        if window.readyCheckLayoutReady and not window.autoSizing then
            WarlockHudReadyCheck.Refresh()
        end
    end)
    window.readyCheckLayoutReady = true
    return window
end

local function RenderRow(widget, row, width)
    local visual = COLORS[row.state]
    widget:SetSize(width, ROW_HEIGHT)
    widget:ClearAllPoints()
    widget.icon:SetTexture(row.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    widget.label:SetText(DISPLAY_LABELS[row.key] or row.label or "")
    local statusTexture = STATUS_TEXTURES[row.state]
    if statusTexture then widget.statusIcon:SetTexture(statusTexture)
    else widget.statusIcon:SetTexture(nil) end
    widget.statusIcon:SetVertexColor(1, 1, 1)
    widget.statusIcon:SetShown(true)
    widget.petReadyIcon:Hide()
    widget.petMissingIcon:Hide()
    if row.key == "petHealth" and row.state == "unknown" then
        widget.statusIcon:Hide()
        local nativeStatusAvailable = SetNativePetStatusAlpha(widget.petReadyIcon,
            PET_READY_CURVE)
            and SetNativePetStatusAlpha(widget.petMissingIcon, PET_MISSING_CURVE)
        if not nativeStatusAvailable then
            widget.petReadyIcon:Hide()
            widget.petMissingIcon:Hide()
            widget.statusIcon:Show()
        end
    end
    widget.icon:ClearAllPoints()
    widget.icon:SetPoint("LEFT", widget.statusIcon, "RIGHT", 4, 0)
    widget.label:ClearAllPoints()
    widget.label:SetPoint("LEFT", widget.icon, "RIGHT", 5, 0)
    widget.label:SetPoint("RIGHT", widget, "RIGHT", -1, 0)
    widget.rowLabel, widget.rowDetail = row.label, row.detail
    widget.rowState, widget.hint = row.state, row.hint
    widget.background:SetColorTexture(visual.color[1], visual.color[2], visual.color[3],
        row.state == "ready" and 0.045
            or row.state == "missing" and 0.065
            or row.state == "expiring" and 0.06
            or row.state == "optional" and 0.018
            or row.state == "unknown" and 0.025 or 0.02)
    widget:SetAlpha(row.state == "ready" and 0.88 or row.state == "optional" and 0.82 or 1)
    widget:Show()
end

local function RenderSection(data, y, width)
    local display = ((Profile() or {}).readyCheck or {}).display or {}
    local view = window.sections[data.key]
    if not view then
        view = CreateSection(window.content)
        window.sections[data.key] = view
    end
    view:ClearAllPoints()
    view:SetPoint("TOPLEFT", window.content, "TOPLEFT", 0, -y)
    view:SetWidth(width)
    view.header:SetText(data.title)
    -- Keep cells wide enough for their icon and short label at the minimum
    -- window width; only the cells' width changes while the window is resized.
    local columns = 3
    local cellWidth = width / columns
    local visibleRows = 0
    for _, rowData in ipairs(data.rows) do
        if (rowData.state ~= "optional" and rowData.state ~= "notApplicable")
            or ((Profile() or {}).readyCheck or {}).showOptional
            or display[rowData.key] == "show" then
            visibleRows = visibleRows + 1
            local row = view.rows[visibleRows]
            if not row then row = CreateRow(view); view.rows[visibleRows] = row end
            RenderRow(row, rowData, cellWidth)
            local cell = visibleRows - 1
            local column = cell % columns
            local line = math.floor(cell / columns)
            row:SetPoint("TOPLEFT", view, "TOPLEFT", column * cellWidth,
                -(SECTION_HEIGHT + line * ROW_HEIGHT))
        end
    end
    for index = visibleRows + 1, #view.rows do view.rows[index]:Hide() end
    local height = SECTION_HEIGHT + math.ceil(visibleRows / columns) * ROW_HEIGHT
    view:SetHeight(height)
    view:Show()
    return height + 10
end

function WarlockHudReadyCheck.Refresh()
    if not window then return end
    local inCombat = InCombatLockdown and InCombatLockdown() or false
    window.combatWarning:SetText(inCombat
        and "In combat: aura checks may show Unknown" or "")
    if inCombat then window.combatWarning:Show()
    else window.combatWarning:Hide() end
    window.summary:SetWidth(math.max(300, window:GetWidth() - 32))
    local sections, totals = BuildRows()
    local config = (Profile() or {}).readyCheck or {}
    local display = config.display or {}
    local summaryWidth = math.max(300, window.summary:GetWidth())
    local chipWidth, x = summaryWidth / 5, 0
    for _, key in ipairs({ "ready", "missing", "expiring", "unknown", "notAvailable" }) do
        local colorKey = key == "notAvailable" and "notApplicable" or key
        local chip = window.summary.chips[key]
        chip:ClearAllPoints()
        chip:SetPoint("LEFT", window.summary, "LEFT", x, 0)
        chip:SetWidth(chipWidth)
        chip:SetText(totals[key] .. " " .. COLORS[colorKey].name)
        chip:SetTextColor(unpack(COLORS[colorKey].color))
        chip:SetAlpha(1)
        local nativeChip = window.summary.nativeChips[key]
        if nativeChip then
            nativeChip:ClearAllPoints()
            nativeChip:SetPoint("LEFT", window.summary, "LEFT", x, 0)
            nativeChip:SetWidth(chipWidth)
            nativeChip:SetTextColor(unpack(COLORS[colorKey].color))
            nativeChip:Hide()
        end
        x = x + chipWidth
    end

    local width = math.max(250, window:GetWidth() - 28)
    window.content:SetWidth(width)
    local offset = 0
    for _, section in ipairs(sections) do
        local visible = false
        for _, row in ipairs(section.rows) do
            if (row.state ~= "optional" and row.state ~= "notApplicable")
                or config.showOptional or display[row.key] == "show" then
                visible = true; break
            end
        end
        local view = window.sections[section.key]
        if visible then offset = offset + RenderSection(section, offset, width)
        elseif view then view:Hide() end
    end
    window.content:SetHeight(math.max(1, offset))
    local desiredHeight = math.max(280, offset + 101)
    if math.abs(window:GetHeight() - desiredHeight) > 0.5 then
        window.autoSizing = true
        window:SetHeight(desiredHeight)
        window.autoSizing = false
    end

    local nativePetStatus = false
    if totals.nativePetHealth then
        local readyChip = window.summary.nativeChips.ready
        local missingChip = window.summary.nativeChips.missing
        readyChip:SetText((totals.ready + 1) .. " " .. COLORS.ready.name)
        missingChip:SetText((totals.missing + 1) .. " " .. COLORS.missing.name)
        local readyOK = SetNativePetStatusAlpha(readyChip, PET_READY_CURVE)
        local missingOK = SetNativePetStatusAlpha(missingChip, PET_MISSING_CURVE)
        local readyBaseOK = SetNativePetStatusAlpha(window.summary.chips.ready,
            PET_MISSING_CURVE)
        local missingBaseOK = SetNativePetStatusAlpha(window.summary.chips.missing,
            PET_READY_CURVE)
        nativePetStatus = readyOK and missingOK and readyBaseOK and missingBaseOK
        if not nativePetStatus then
            for _, key in ipairs({ "ready", "missing" }) do
                window.summary.chips[key]:SetAlpha(1)
                window.summary.nativeChips[key]:Hide()
            end
            totals.unknown = totals.unknown + 1
            window.summary.chips.unknown:SetText(totals.unknown .. " " .. COLORS.unknown.name)
        end
    end
end

function WarlockHudReadyCheck.RefreshIfShown()
    if not window or not window:IsShown() then return end
    local config = (Profile() or {}).readyCheck or {}
    if config.enabled == false then window:Hide(); return end
    WarlockHudReadyCheck.Refresh()
end
local function Start(initiator, duration, mock)
    local config = (Profile() or {}).readyCheck or {}
    if config.enabled == false then return end
    if not mock and not config.autoOpen then return end
    WarlockHudReadyCheck.currentReadyStatus = nil
    WarlockHudReadyCheck.isMock = mock == true
    local frame = EnsureWindow()
    WarlockHudReadyCheck.Refresh()
    frame:Show()
end

function WarlockHudReadyCheck.StartTest(fixture)
    if fixture and not fixtures[fixture] then
        print("Warlock HUD ready-check fixtures: " .. table.concat((function()
            local names = {}; for name in pairs(fixtures) do names[#names + 1] = name end
            table.sort(names); return names
        end)(), ", "))
        return
    end
    WarlockHudReadyCheck.mockFixture = fixture or "observed"
    Start(UnitName and UnitName("player") or "Test Player", 30, true)
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("READY_CHECK")
eventFrame:RegisterEvent("READY_CHECK_CONFIRM")
eventFrame:RegisterEvent("READY_CHECK_FINISHED")
eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
eventFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
eventFrame:RegisterUnitEvent("UNIT_AURA", "player", "pet")
eventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
eventFrame:RegisterUnitEvent("UNIT_PET", "player")
eventFrame:RegisterUnitEvent("UNIT_HEALTH", "pet")
eventFrame:SetScript("OnEvent", function(_, event, ...)
    if event == "READY_CHECK" then
        WarlockHudReadyCheck.mockFixture = nil
        Start(...)
    elseif event == "READY_CHECK_CONFIRM" or event == "READY_CHECK_FINISHED" then
        if window and window:IsShown() then
            WarlockHudReadyCheck.Refresh()
        end
    elseif window and window:IsShown() then
        WarlockHudReadyCheck.Refresh()
    end
end)
