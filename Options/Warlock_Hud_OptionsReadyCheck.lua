WarlockHudOptionsReadyCheck = {}

local ITEM_ICONS = {
    flask = 13512, spelldamage = 13454, shadow = 9264, fire = 21546,
    owl = 250337, manaregen = 20007, wickedregen = 250336,
    greaterfortitude = 250335, phalanx = 250329, whale = 250348,
    healthstone = 5512, soulstone = 5232,
}

local SPELL_ICONS = {
    armor = 706, int = 1459, motw = 1126, fort = 1243, spirit = 14752,
    kings = 20217, salv = 1038, burningshadow = 18789,
    felstamina = 18790, touchoffire = 18791, felenergy = 18792,
    shards = 1120, demon = 688,
}

local FALLBACK_ICONS = {
    wellfed = "Interface\\Icons\\INV_Misc_Food_15",
    weaponCoating = 135990, petHealth = 132886, fishingrod = 132931,
    demon = 136172,
}

local DISPLAY_CHECKS = {
    consumables = {
        { "wellfed", "Well Fed" }, { "flask", "Flask" },
        { "spelldamage", "Greater Arcane Elixir" },
        { "shadow", "Shadow Power Elixir" }, { "fire", "Fire Power Elixir" },
        { "owl", "Elixir of the Owl" }, { "manaregen", "Mageblood Elixir" },
        { "wickedregen", "Wicked Regeneration Elixir" },
        { "greaterfortitude", "Greater Fortitude Elixir" },
        { "phalanx", "Elixir of the Phalanx" }, { "whale", "Elixir of the Whale" },
        { "weaponCoating", "Weapon Coating" },
    },
    buffs = {
        { "armor", "Demon Armor / Skin" }, { "int", "Arcane Intellect" },
        { "fort", "Power Word: Fortitude" }, { "motw", "Mark of the Wild" },
        { "spirit", "Divine Spirit" }, { "kings", "Blessing of Kings" },
        { "salv", "Blessing of Salvation" },
    },
    warlock = {
        { "shards", "Soul Shards" }, { "demon", "Demon / Sacrifice" },
        { "petHealth", "Pet Health" }, { "healthstone", "Healthstone" },
        { "soulstone", "Assigned Soulstone" },
        { "fishingrod", "Fishing Rod Unequipped" },
        { "burningshadow", "Imp Sacrifice: Burning Shadow" },
        { "felstamina", "Voidwalker Sacrifice: Fel Stamina" },
        { "touchoffire", "Succubus / Incubus Sacrifice: Touch of Fire" },
        { "felenergy", "Felhunter Sacrifice: Fel Energy" },
    },
}

local REQUIRED_GROUPS = {
    { title = "Consumables", keys = {
        { "wellfed", "Well Fed" }, { "flask", "Flask" },
        { "weaponCoating", "Weapon Coating" },
        { "spelldamage", "Greater Arcane Elixir" },
        { "shadow", "Shadow Power Elixir" }, { "fire", "Fire Power Elixir" },
        { "owl", "Elixir of the Owl" }, { "manaregen", "Mageblood Elixir" },
        { "wickedregen", "Wicked Regeneration Elixir" },
        { "greaterfortitude", "Greater Fortitude Elixir" },
        { "phalanx", "Elixir of the Phalanx" }, { "whale", "Elixir of the Whale" },
    } },
    { title = "Buffs", keys = {
        { "armor", "Demon Armor / Skin" }, { "int", "Arcane Intellect" },
        { "fort", "Power Word: Fortitude" }, { "motw", "Mark of the Wild" },
        { "spirit", "Divine Spirit" }, { "kings", "Blessing of Kings" },
        { "salv", "Blessing of Salvation" },
    } },
    { title = "Warlock", keys = {
        { "shards", "Soul Shards" }, { "demon", "Demon / Sacrifice" },
        { "petHealth", "Pet Health" }, { "healthstone", "Healthstone" },
        { "soulstone", "Assigned Soulstone" },
        { "fishingrod", "Fishing Rod Unequipped" },
    } },
}

local GROUP_BUFFS = {
    { "int", "Arcane Intellect" }, { "fort", "Power Word: Fortitude" },
    { "motw", "Mark of the Wild" }, { "spirit", "Divine Spirit" },
    { "kings", "Blessing of Kings" }, { "salv", "Blessing of Salvation" },
}

local function IconForKey(key)
    local itemID = ITEM_ICONS[key]
    if itemID and C_Item and C_Item.GetItemIconByID then
        local icon = C_Item.GetItemIconByID(itemID)
        if icon then return icon end
    end
    local spellID = SPELL_ICONS[key]
    if spellID and C_Spell and C_Spell.GetSpellTexture then
        local icon = C_Spell.GetSpellTexture(spellID)
        if icon then return icon end
    end
    return FALLBACK_ICONS[key] or "Interface\\Icons\\INV_Misc_QuestionMark"
end

function WarlockHudOptionsReadyCheck.Build(context)
    local root = context.Panel("Warlock HUD - Ready Check", false)
    local Text, Check, Button = context.Text, context.Check, context.Button
    local Profile, MarkChanged = context.Profile, context.MarkChanged

    Text(root,
        "Choose what Warlock HUD checks when a ready check starts, and which results appear in the window.",
        20, -50, "GameFontHighlightSmall")
    Text(root,
        "Runs alongside Blizzard's ready check. Warlock HUD does not automatically answer Ready or Not Ready.",
        20, -68, "GameFontHighlightSmall")
    Check(root, 20, -91, "Enable Ready Check",
        function() return Profile().readyCheck.enabled end,
        function(value) Profile().readyCheck.enabled = value end,
        "When disabled, the companion window stays closed and new ready checks are ignored.",
        false)

    local scroll = CreateFrame("ScrollFrame", nil, root, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", root, "TOPLEFT", 12, -122)
    scroll:SetPoint("BOTTOMRIGHT", root, "BOTTOMRIGHT", -28, 12)
    scroll:EnableMouseWheel(true)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(660, 1000)
    scroll:SetScrollChild(content)
    scroll:SetScript("OnSizeChanged", function(self)
        local width = self:GetWidth()
        if width and width > 0 then content:SetWidth(width) end
    end)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local current = self:GetVerticalScroll()
        local maximum = math.max(0, content:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(maximum, current - delta * 36)))
    end)

    local cursor = -12
    local function Section(title, description)
        Text(content, title, 20, cursor, "GameFontNormal")
        cursor = cursor - 23
        if description then
            Text(content, description, 20, cursor, "GameFontHighlightSmall")
            cursor = cursor - 22
        end
    end

    local function AddDropdown(parent, x, y, width, choices, getter, setter, tooltip)
        local dropdown = CreateFrame("Frame", nil, parent, "UIDropDownMenuTemplate")
        dropdown:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y + 15)
        UIDropDownMenu_SetWidth(dropdown, width)

        local function CurrentValue()
            -- Blizzard may initialize the dropdown while this options file is
            -- loading, before the addon has normalized the current profile.
            local profile = Profile()
            if not profile or type(profile.readyCheck) ~= "table" then
                return choices[1].value
            end
            local ok, value = pcall(getter)
            return ok and value ~= nil and value or choices[1].value
        end
        local function CurrentLabel()
            local value = CurrentValue()
            for _, choice in ipairs(choices) do
                if choice.value == value then return choice.label end
            end
            return choices[1].label
        end
        local function Refresh()
            UIDropDownMenu_SetText(dropdown, CurrentLabel())
        end
        UIDropDownMenu_Initialize(dropdown, function(_, level)
            for _, choice in ipairs(choices) do
                local selectedValue = choice.value
                local info = UIDropDownMenu_CreateInfo()
                info.text = choice.label
                info.checked = CurrentValue() == selectedValue
                info.func = function()
                    setter(selectedValue)
                    CloseDropDownMenus()
                    MarkChanged(false)
                end
                UIDropDownMenu_AddButton(info, level)
            end
        end)
        context.refreshers[#context.refreshers + 1] = Refresh
        if tooltip then
            dropdown:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(tooltip)
                GameTooltip:Show()
            end)
            dropdown:SetScript("OnLeave", function() GameTooltip:Hide() end)
        end
        Refresh()
        return dropdown
    end

    local function OptionRow(item, x, y, columnWidth)
        local key, label = item[1], item[2]
        local row = CreateFrame("Frame", nil, content)
        row:SetPoint("TOPLEFT", content, "TOPLEFT", x, y)
        row:SetSize(columnWidth, 30)
        local icon = row:CreateTexture(nil, "ARTWORK")
        icon:SetSize(18, 18)
        icon:SetPoint("LEFT", row, "LEFT", 1, 0)
        icon:SetTexture(IconForKey(key))
        local dropdownX = columnWidth - 145
        local text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        text:SetPoint("LEFT", icon, "RIGHT", 6, 0)
        text:SetPoint("RIGHT", row, "LEFT", dropdownX - 4, 0)
        text:SetJustifyH("LEFT")
        text:SetWordWrap(false)
        text:SetText(label)
        row:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(label)
            GameTooltip:AddLine("Display preference for this check.", 0.85, 0.85, 0.85, true)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        local dropdown = AddDropdown(row, dropdownX, -2, 78, {
            { value = "auto", label = "Auto" },
            { value = "show", label = "Show" },
            { value = "hide", label = "Hide" },
        }, function()
            return Profile().readyCheck.display[key] or "auto"
        end, function(value)
            if value == "auto" then
                Profile().readyCheck.display[key] = nil
            else
                Profile().readyCheck.display[key] = value
            end
        end, "Auto follows the normal Ready Check visibility rules. Show forces the row when applicable. Hide removes it.")
        dropdown:SetFrameLevel(row:GetFrameLevel() + 2)
    end

    Section("General", "Choose when the window opens and how expiry warnings affect readiness.")
    local generalChecks = {
        { "autoOpen", "Open during Blizzard ready checks" },
        { "expiringBlocks", "Expiring effects count as blocking" },
        { "showOptional", "Show optional and not-available checks" },
    }
    for index, item in ipairs(generalChecks) do
        local column = (index - 1) % 2
        local line = math.floor((index - 1) / 2)
        local key, label = item[1], item[2]
        Check(content, 22 + column * 325, cursor - line * 30, label,
            function() return Profile().readyCheck[key] == true end,
            function(value) Profile().readyCheck[key] = value end,
            nil, false)
    end
    cursor = cursor - 2 * 30 - 6

    Text(content, "Expiring soon", 22, cursor, "GameFontHighlight")
    AddDropdown(content, 128, cursor + 3, 112, {
        { value = 1, label = "1 minute" }, { value = 3, label = "3 minutes" },
        { value = 5, label = "5 minutes" }, { value = 10, label = "10 minutes" },
        { value = 15, label = "15 minutes" },
    }, function() return Profile().readyCheck.expiringMinutes end,
    function(value) Profile().readyCheck.expiringMinutes = value end,
    "Effects below this duration are marked Expiring.")
    Text(content, "Preview", 360, cursor, "GameFontHighlight")
    local preview = Button(content, "Open Preview", 414, cursor + 2, 130, function()
        if WarlockHudReadyCheck then WarlockHudReadyCheck.StartTest() end
    end)
    preview:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Open Ready Check Preview")
        GameTooltip:AddLine("Uses the existing local mock preview; it does not start a Blizzard ready check.",
            1, 1, 1, true)
        GameTooltip:Show()
    end)
    preview:SetScript("OnLeave", function() GameTooltip:Hide() end)
    cursor = cursor - 34

    Section("Required Checks",
        "Required checks affect your overall readiness. Unchecked checks may still appear as optional information.")
    local requiredColumnWidth = (content:GetWidth() - 55) / 2
    for _, group in ipairs(REQUIRED_GROUPS) do
        Text(content, group.title, 24, cursor, "GameFontNormalSmall")
        cursor = cursor - 23
        local columns = 2
        for index, item in ipairs(group.keys) do
            local key, label = item[1], item[2]
            local column = (index - 1) % columns
            local line = math.floor((index - 1) / columns)
            Check(content, 24 + column * requiredColumnWidth,
                cursor - line * 29, label,
                function() return Profile().readyCheck.required[key] == true end,
                function(value)
                    Profile().readyCheck.required[key] = value
                end, nil, false)
        end
        cursor = cursor - math.ceil(#group.keys / columns) * 29 - 9
    end

    Text(content, "Group buff applicability", 24, cursor, "GameFontNormalSmall")
    cursor = cursor - 21
    Text(content,
        "With provider uses party or raid composition to decide if each buff applies.",
        24, cursor, "GameFontHighlightSmall")
    cursor = cursor - 25
    for index, item in ipairs(GROUP_BUFFS) do
        local key, label = item[1], item[2]
        local y = cursor - (index - 1) * 34
        Text(content, label, 24, y - 3, "GameFontHighlightSmall")
        AddDropdown(content, 250, y, 112, {
            { value = "provider", label = "With provider" },
            { value = "always", label = "Always" },
            { value = "never", label = "Never" },
        }, function() return Profile().readyCheck.groupBuffs[key] end,
        function(value) Profile().readyCheck.groupBuffs[key] = value end,
        "Choose when this group buff is considered applicable.")
    end
    cursor = cursor - #GROUP_BUFFS * 34 - 10

    Text(content, "Warlock readiness details", 24, cursor, "GameFontNormalSmall")
    cursor = cursor - 25
    Text(content, "Soul shard reserve", 24, cursor - 3, "GameFontHighlightSmall")
    AddDropdown(content, 194, cursor, 105, {
        { value = 0, label = "0 shards" }, { value = 4, label = "4 shards" },
        { value = 8, label = "8 shards" }, { value = 12, label = "12 shards" },
        { value = 16, label = "16 shards" },
    }, function() return Profile().readyCheck.shardReserve end,
    function(value) Profile().readyCheck.shardReserve = value end,
    "Soul Shards must be above this reserve to count as ready.")
    cursor = cursor - 34

    Section("Display Preferences",
        "Display controls decide which rows you see, independently of whether they affect readiness.")
    local columnWidth = (content:GetWidth() - 55) / 2
    for _, group in ipairs({
        { key = "consumables", title = "Consumables" },
        { key = "buffs", title = "Buffs" },
        { key = "warlock", title = "Warlock" },
    }) do
        Text(content, group.title, 24, cursor, "GameFontNormalSmall")
        cursor = cursor - 25
        local entries = DISPLAY_CHECKS[group.key]
        for index, item in ipairs(entries) do
            local column = (index - 1) % 2
            local line = math.floor((index - 1) / 2)
            OptionRow(item, 24 + column * columnWidth, cursor - line * 31, columnWidth)
        end
        cursor = cursor - math.ceil(#entries / 2) * 31 - 9
    end

    local actionsY = cursor - 4
    Button(content, "Restore Automatic Display", 24, actionsY, 190, function()
        local display = Profile().readyCheck.display
        for _, group in pairs(DISPLAY_CHECKS) do
            for _, item in ipairs(group) do display[item[1]] = nil end
        end
        MarkChanged(false)
    end)
    context.ResetPageButton(content, "Ready Check", function()
        Profile().readyCheck = context.DefaultProfile().readyCheck
        MarkChanged(false)
    end, 445, actionsY)
    cursor = actionsY - 38

    content:SetHeight(math.max(1, -cursor + 8))
    scroll:SetVerticalScroll(0)
    return root
end
