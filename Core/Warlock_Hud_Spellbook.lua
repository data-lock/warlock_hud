-- Spellbook and talent availability checks shared by HUD features.
WarlockHudSpellbook = {}

local function KnownSpellID(spellID)
    local checker = C_SpellBook and C_SpellBook.IsSpellKnown or IsPlayerSpell
    if not checker then return nil end
    local ok, known = pcall(checker, spellID)
    if not ok or (issecretvalue and issecretvalue(known)) then return nil end
    return known and true or false
end

local function KnownSpell(spell)
    local checked = false
    for _, spellID in ipairs(spell.ids) do
        local known = KnownSpellID(spellID)
        if known then return true end
        if known == false then checked = true end
    end
    local currentID = C_Spell and C_Spell.GetSpellIDForSpellIdentifier
        and C_Spell.GetSpellIDForSpellIdentifier(spell.name)
    if currentID then
        local known = KnownSpellID(currentID)
        if known then return true end
        if known == false then checked = true end
    end
    return not checked
end

local function LearnedAnySpell(names, spellIDs)
    local checker = C_SpellBook and C_SpellBook.IsSpellKnown or IsPlayerSpell
    if not checker then return false end
    local function IsKnown(spellID)
        if type(spellID) ~= "number"
            or (issecretvalue and issecretvalue(spellID)) then return false end
        return KnownSpellID(spellID) == true
    end
    if type(names) == "table" and C_Spell
        and C_Spell.GetSpellIDForSpellIdentifier then
        for _, name in ipairs(names) do
            local ok, spellID = pcall(C_Spell.GetSpellIDForSpellIdentifier, name)
            if ok and IsKnown(spellID) then return true end
        end
    end
    if type(spellIDs) == "table" then
        for _, spellID in ipairs(spellIDs) do
            if IsKnown(spellID) then return true end
        end
    end
    -- Unknown or unavailable spellbook results stay hidden until confirmed.
    return false
end

local function KnowsDemonicBrand()
    -- Passive talents may not be reported as known spellbook spells. Prefer
    -- the active talent group's learned rank when the talent API is present.
    local localized = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(1293695)
    if GetNumTalents and GetTalentInfo then
        local ok, count = pcall(GetNumTalents, 2)
        if ok and type(count) == "number" then
            for index = 1, count do
                local found, name, _, _, _, rank = pcall(GetTalentInfo, 2, index)
                if found and name and (name == localized or name == "Demonic Brand") then
                    return type(rank) == "number" and rank > 0
                end
            end
        end
    end
    return KnownSpellID(1293695) == true
end

local function KnowsShadowAndFlame()
    -- The talent and its passive override are not always exposed as learned
    -- spellbook entries, so prefer the active Destruction talent group.
    if KnownSpellID(426316) == true or KnownSpellID(426449) == true then
        return true
    end
    local talentName = "Shadow and Flame"
    if C_Spell and C_Spell.GetSpellName then
        local ok, localizedName = pcall(C_Spell.GetSpellName, 426316)
        if ok and localizedName and (not issecretvalue or not issecretvalue(localizedName)) then
            talentName = localizedName
        end
    end
    if GetNumTalents and GetTalentInfo then
        local ok, count = pcall(GetNumTalents, 3)
        if ok and type(count) == "number" then
            for index = 1, count do
                local found, name, _, _, _, rank = pcall(GetTalentInfo, 3, index)
                if found and name == talentName then
                    return type(rank) == "number" and rank > 0
                end
            end
        end
    end
    return false
end

local function KnowsImprovedShadowBolt()
    -- This passive talent applies a separate target aura. Check the active
    -- Destruction tree so the target slot only appears for talented builds.
    if KnownSpellID(17793) == true then return true end
    local talentName = "Improved Shadow Bolt"
    if C_Spell and C_Spell.GetSpellName then
        local ok, localizedName = pcall(C_Spell.GetSpellName, 17793)
        if ok and localizedName and (not issecretvalue or not issecretvalue(localizedName)) then
            talentName = localizedName
        end
    end
    if GetNumTalents and GetTalentInfo then
        local ok, count = pcall(GetNumTalents, 3)
        if ok and type(count) == "number" then
            for index = 1, count do
                local found, name, _, _, _, rank = pcall(GetTalentInfo, 3, index)
                if found and name == talentName then
                    return type(rank) == "number" and rank > 0
                end
            end
        end
    end
    return false
end

local function ConflagrateSpellID()
    local spellID = C_Spell and C_Spell.GetSpellIDForSpellIdentifier
        and C_Spell.GetSpellIDForSpellIdentifier("Conflagrate")
    if spellID and KnownSpellID(spellID) == true then return spellID end
    for _, rankID in ipairs({ 18932, 18931, 18930, 17962, 1293818, 1293817 }) do
        if KnownSpellID(rankID) == true then return rankID end
    end
end

local function PetSpellID(spellName)
    if not UnitExists or not UnitExists("pet") or not C_SpellBook
        or not C_SpellBook.HasPetSpells
        or not C_SpellBook.GetSpellBookItemInfo then return nil end
    local count = C_SpellBook.HasPetSpells()
    local bank = Enum and Enum.SpellBookSpellBank
        and Enum.SpellBookSpellBank.Pet
    if type(count) ~= "number" or count < 1 or bank == nil then return nil end
    local baseID, localized
    for _, ability in ipairs(WarlockHudPlayerEffects.PetCooldowns) do
        if ability.name == spellName then
            baseID = ability.baseID
            localized = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(baseID)
            break
        end
    end
    for slot = 1, count do
        local info = C_SpellBook.GetSpellBookItemInfo(slot, bank)
        local name = info and info.name
        if name then
            name = name:gsub("%s*%([Rr]ank%s*%d+%)$", "")
        end
        local spellID = info and (info.spellID or info.actionID)
        if type(spellID) == "number" then
            local rankName = localized and C_Spell.GetSpellName(spellID)
            if spellID == baseID or (localized and (name == localized or rankName == localized))
                or (name and name:lower() == spellName:lower()) then return spellID end
        end
    end
end

local function CastSpellTexture(spell, currentID)
    if not spell or not C_Spell or not C_Spell.GetSpellTexture then return nil end
    local identifiers = {}
    if currentID then identifiers[#identifiers + 1] = currentID end
    identifiers[#identifiers + 1] = spell.name
    for _, id in ipairs(spell.ids) do identifiers[#identifiers + 1] = id end
    for _, identifier in ipairs(identifiers) do
        local ok, texture = pcall(C_Spell.GetSpellTexture, identifier)
        if ok and texture and (not issecretvalue or not issecretvalue(texture))
            and texture ~= 134400
            and (type(texture) ~= "string"
                or not texture:lower():find("questionmark", 1, true)) then
            return texture
        end
    end
end

WarlockHudSpellbook.KnownSpellID = KnownSpellID
WarlockHudSpellbook.KnownSpell = KnownSpell
WarlockHudSpellbook.LearnedAnySpell = LearnedAnySpell
WarlockHudSpellbook.KnowsDemonicBrand = KnowsDemonicBrand
WarlockHudSpellbook.KnowsShadowAndFlame = KnowsShadowAndFlame
WarlockHudSpellbook.KnowsImprovedShadowBolt = KnowsImprovedShadowBolt
WarlockHudSpellbook.ConflagrateSpellID = ConflagrateSpellID
WarlockHudSpellbook.PetSpellID = PetSpellID
WarlockHudSpellbook.CastSpellTexture = CastSpellTexture
