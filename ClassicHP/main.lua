local sillyBossVictoryText = PersistentDB:GetBool("sillyBossVictoryText") or false
local redrawnHoverEntityHP = false
local redrawnTargetEntityHP = false
local redrawnBossHP = false
local cachedHoverEntityHP = tostring(0)
local cachedTargetEntityHP = tostring(0)
local cachedBossHP = tostring(0)

local function IterateAndFind(parent, index) 
    local count, found = 0, nil; 
    parent:IterateDynamicComponents(function(child) count = count + 1; if count == index then found = child end end); 
    return found 
end; 

local function FormatNumber(num)
    local formattedNum = num
    if string.len(num) >= 4 then
        if string.len(num) >= 7 then -- If scaled HP is at least 1 million. Because HP is scaled down, it only goes up to 214.7m, not an issue.
            local digitGroup1 = math.floor(num / 1000000)
            local digitGroup2 = math.floor((num % 1000000) / 1000)
            local digitGroup3 = num % 1000
            formattedNum = digitGroup1 .. "," .. string.format("%03d", digitGroup2) .. "," .. string.format("%03d", digitGroup3)
        else
            formattedNum = math.floor(num / 1000) .. "," .. string.format("%03d", num % 1000)
        end
    end
    return formattedNum
end

local function IsHealthBarRitual()
    if ui.Interfaces:GetComponent(id.Component.ACTIVITY_PROGRESS_BAR__PROGRESS_BAR_FILL) == nil then
	    return false
	end
    return ui.Interfaces:GetComponent(id.Component.ACTIVITY_PROGRESS_BAR__PROGRESS_BAR_FILL).rgba == 0x6A5ACDFF
end

local function GetPlayerDisplayedHP()
    -- We get current and maximum HP and divide by 10.
    local displayedCurrentHP = FormatNumber(math.floor(var.VarPlayer["LIFEPOINTS"].value / 10))
    local displayedMaxHP = FormatNumber(math.floor(var.VarPlayer["MAXLIFEPOINTS"].value / 10))
    if var.VarPlayer["LIFEPOINTS"].value > 0 and var.VarPlayer["LIFEPOINTS"].value < 10 then -- Edge-case scenario.
        displayedCurrentHP = 1
    end
    return displayedCurrentHP .. "/" .. displayedMaxHP
end

local function UpdateClassicHPDisplay()
    -- Don't run the code if Player is on Classic (Legacy) Combat Mode.
    if var.VarPlayer["TOPLEVEL_V2_LEGACY_COMBAT"].value == 1 then
        return
    end
    -- We cosmetically alter displayed player HP.
    IterateAndFind(ui.Interfaces:GetComponent(id.Component.TOPLEVEL_V2_COMBAT_BAR__PLAYER_HEALTH_BAR), 9).content = GetPlayerDisplayedHP()
    -- Next, we also cosmetically alter displayed target HP.
    if ui.Interfaces:GetComponent(id.Component.TOPLEVEL_V2_TARGET_INFO__ENTITY_HEALTH_LEFT) ~= nil then
        if ui.Interfaces:GetComponent(id.Component.TOPLEVEL_V2_TARGET_INFO__ENTITY_HEALTH_LEFT).visible == false then
            return
        end
        local displayedEntityHP
        if redrawnTargetEntityHP == false then
            redrawnTargetEntityHP = true
            local entityHP = ui.Interfaces:GetComponent(id.Component.TOPLEVEL_V2_TARGET_INFO__ENTITY_HEALTH_LEFT).content:gsub(",", "") -- Make sure to strip commas.
            if tonumber(entityHP) ~= nil then
                displayedEntityHP = tostring(FormatNumber(math.floor(tonumber(entityHP) / 10)))
                cachedTargetEntityHP = displayedEntityHP
            else
                displayedEntityHP = "N/A"
            end
        else
            displayedEntityHP = cachedTargetEntityHP
        end
        if displayedEntityHP ~= nil then
            ui.Interfaces:GetComponent(id.Component.TOPLEVEL_V2_TARGET_INFO__ENTITY_HEALTH_LEFT).content = displayedEntityHP
        else
            displayedEntityHP = "N/A"
        end
    end
	-- Alter loadout
    if ui.Interfaces:GetComponent(id.Component.TOPLEVEL_V2_PARENT_SUBOVERLAY_WORN_STATS__HEALTH_TITLE_TEXT) ~= nil then
        ui.Interfaces:GetComponent(id.Component.TOPLEVEL_V2_PARENT_SUBOVERLAY_WORN_STATS__HEALTH_TITLE_TEXT).content = "HP"
    end
	if ui.Interfaces:GetComponent(id.Component.TOPLEVEL_V2_PARENT_SUBOVERLAY_WORN_STATS__HEALTH_TITLE_TEXT) ~= nil then
        ui.Interfaces:GetComponent(id.Component.TOPLEVEL_V2_PARENT_SUBOVERLAY_WORN_STATS__HEALTH_VALUE_TEXT).content = GetPlayerDisplayedHP()
	end
    -- We can't forget hover-over entity HP either.
    if ui.Interfaces:GetComponent(id.Component.TOPLEVEL_V2_HOVER_TARGET__ENTITY_HEALTH_LEFT) ~= nil then
        if ui.Interfaces:GetComponent(id.Component.TOPLEVEL_V2_HOVER_TARGET__ENTITY_HEALTH_LEFT).visible == false then
            return
        end
        local displayedEntityHP
        if redrawnHoverEntityHP == false then
            redrawnHoverEntityHP = true
            local entityHP = ui.Interfaces:GetComponent(id.Component.TOPLEVEL_V2_HOVER_TARGET__ENTITY_HEALTH_LEFT).content:gsub(",", "") -- Make sure to strip commas.
            if tonumber(entityHP) ~= nil then
                displayedEntityHP = tostring(FormatNumber(math.floor(tonumber(entityHP) / 10)))
                cachedHoverEntityHP = displayedEntityHP
            else
                displayedEntityHP = "N/A"
            end
        else
            displayedEntityHP = cachedHoverEntityHP
        end
        if displayedEntityHP ~= nil then
            ui.Interfaces:GetComponent(id.Component.TOPLEVEL_V2_HOVER_TARGET__ENTITY_HEALTH_LEFT).content = displayedEntityHP
        end
    end
    -- Finally, cosmetically alter boss health bar.
    if ui.Interfaces:GetComponent(id.Component.ACTIVITY_PROGRESS_BAR__TOOLTIP_PROGRESS_AMOUNT) ~= nil then
        if ui.Interfaces:GetComponent(id.Component.ACTIVITY_PROGRESS_BAR__TOOLTIP_PROGRESS_AMOUNT).visible == false then
            return
        end
        if IsHealthBarRitual() then
            displayedBossHP = nil
            return
        end
        local displayedBossHP
        if redrawnBossHP == false then
            redrawnBossHP = true
            local entityHP = ui.Interfaces:GetComponent(id.Component.ACTIVITY_PROGRESS_BAR__TOOLTIP_PROGRESS_AMOUNT).content:gsub(",", "") -- Make sure to strip commas.
            if tonumber(entityHP) ~= nil then
                displayedBossHP = tostring(FormatNumber(math.floor(tonumber(entityHP) / 10)))
                cachedBossHP = displayedBossHP
            else
                if sillyBossVictoryText == true then
                    cachedBossHP = "PWN3D!"
                    displayedBossHP = "PWN3D!"
                else
                    cachedBossHP = "0"
                    displayedBossHP = "0"
                end
            end
        else
            displayedBossHP = cachedBossHP
        end
        if displayedBossHP ~= nil then
            ui.Interfaces:GetComponent(id.Component.ACTIVITY_PROGRESS_BAR__TOOLTIP_PROGRESS_AMOUNT).content = displayedBossHP
        end
    end
end

local function ResetRedrawDebounce()
    redrawnHoverEntityHP = false
    redrawnTargetEntityHP = false
    redrawnBossHP = false
end

local function ProcessVariableChange(event)
    --print(tostring(event.var.id))
    --print("Var: " .. tostring(event.var) .. ", Old: " .. tostring(event.oldValue) .. ", New: " .. tostring(event.newValue))
    if event.var.id == var.VarClient.COMBATV2_TARGET_SIDE_PANEL_HEALTH.id then
	    print("Enemy HP changed: " .. event.oldValue .. " -> " .. event.newValue)
	end
end

--[[ SETTINGS ]]--
local function ToggleSillyBossVictory(check, ticked)
    PersistentDB:SetBool("sillyBossVictoryText", check.value)
	sillyBossVictoryText = PersistentDB:GetBool("sillyBossVictoryText")
end

local function PopulateSettingsLayer(event)
    local rootLayer = event.component
    local titleText = ui.Text.new(rootLayer)
    titleText:SetPos(10, 10)
    titleText:SetSize(190, 30)
    titleText.content = "EoClassic     Ver 0.4.2"
    titleText.font = id.Font.MUSEO_SANS_15PT_REGULAR
	
	local sillyBossWinToggle = ui.Check.new(rootLayer)
    sillyBossWinToggle:SetPos(10, 50)
    sillyBossWinToggle:SetSize(150, 30)
    sillyBossWinToggle.label = "Silly Boss Victory"
	sillyBossWinToggle.alignment = ui.CheckAlignMode.LEFT
    sillyBossWinToggle.stylesheetID = id.StyleSheet.BUTTON_DEFAULT
	sillyBossWinToggle.value = sillyBossVictoryText
	
	local noticeText = ui.Text.new(rootLayer)
    noticeText:SetPos(10, 100)
    noticeText:SetSize(190, 60)
    noticeText.content = "Notice: Hitsplats are not yet implemented so please wait until API is updated to allow for that."
    noticeText.font = id.Font.MUSEO_SANS_15PT_REGULAR
	
	sillyBossWinToggle:Subscribe(ui.Hook.ONBUTTONPRESSED, ToggleSillyBossVictory)
end

--[[ Hook ALL the events! ]]--
Event.Draw.Subscribe("ClassicHP_UpdatePlayerHP", UpdateClassicHPDisplay)
Event.ServerLogic.Subscribe("ClassicHP_HandleCombatTick", ResetRedrawDebounce)
Event.VarTransmit.Subscribe("ClassicHP_HandleVariableChange", ProcessVariableChange)
Event.ContentLayerReady.Subscribe("ClassicHP_PluginSettings", PopulateSettingsLayer)