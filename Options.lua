local _, ns = ...
local L = ns.L

local Options = {}
ns.Options = Options

local MINIMAP_SETTING_VAR = "ENHANCEDGFX_OPT_SHOW_MINIMAP"

Options.registeredByCVar = {}
Options.subCategories = {}
Options.subCatIdMap = {}

local function NotifySetting(variable)
	if variable and Settings and Settings.NotifyUpdate then
		pcall(Settings.NotifyUpdate, variable)
	end
end

local function ToSliderVal(def, cvarVal)
	local Engine = ns.Engine
	local norm = Engine.NormalizeValue(def, cvarVal)
	if def.inverted and def.type == "slider" and def.min ~= nil and def.max ~= nil then
		if def.zeroIsMaxWithAuto then
			if norm == 0 then
				return def.max
			elseif norm == -1 then
				return def.max - 1
			end
			return (def.max - 1) - norm
		end
		return Engine.Round(def.min + def.max - norm, def.precision or 0)
	end
	return norm
end

local function FromSliderVal(def, sliderVal)
	local Engine = ns.Engine
	if def.inverted and def.type == "slider" and def.min ~= nil and def.max ~= nil then
		local num = tonumber(sliderVal)
		if not Engine.IsFiniteNumber(num) then
			return Engine.NormalizeValue(def, def.fallbackDefault)
		end
		if def.zeroIsMaxWithAuto then
			local s = Engine.Round(Engine.Clamp(num, def.min, def.max), 0)
			if s == def.max then
				return 0
			elseif s == def.max - 1 then
				return -1
			end
			return (def.max - 1) - s
		end
		return Engine.NormalizeValue(def, def.min + def.max - num)
	end
	return Engine.NormalizeValue(def, sliderVal)
end

local function BuildTooltip(def)
	local Engine = ns.Engine
	local lines = {
		def.desc,
	}
	if def.inverted and def.type == "slider" then
		table.insert(lines, L["TIP_INVERTED_UX"])
	end
	table.insert(lines, string.format(L["TIP_CONSOLE"], def.cvar))
	table.insert(
		lines,
		string.format(
			L["TIP_DEFAULTS"],
			Engine.GetRawDefaultDisplay(def),
			Engine.FormatForDisplay(def, def.recommended)
		)
	)
	table.insert(lines, string.format(L["TIP_FPS"], ns.FPS_LABELS[def.fpsImpact] or tostring(def.fpsImpact)))
	if def.raidCVar and Engine.IsCVarSupported(def.raidCVar) then
		table.insert(lines, string.format(L["TIP_RAID_CVAR"], def.raidCVar))
	end
	return table.concat(lines, "\n")
end

local function AddSectionHeader(layout, title)
	if layout and CreateSettingsListSectionHeaderInitializer then
		layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(title))
	end
end

local function AddButtonRow(layout, label, buttonText, onClick, tooltip)
	if layout and CreateSettingsButtonInitializer then
		-- 5. Argument zwingend false: verhindert Taint in Blizzards Optionssuche.
		layout:AddInitializer(CreateSettingsButtonInitializer(label, buttonText, onClick, tooltip, false))
	end
end

local function RegisterCVarControl(category, def)
	local Engine = ns.Engine
	local varName = "ENHANCEDGFX_CVAR_" .. string.upper(def.cvar)
	local isSlider = (def.type == "slider")
	local rawDefault = Engine.GetDefaultValue(def)
	local defaultVal = isSlider and ToSliderVal(def, rawDefault) or rawDefault
	local tooltip = BuildTooltip(def)

	local function GetValue()
		local cur = Engine.GetCurrentValue(def)
		return isSlider and ToSliderVal(def, cur) or cur
	end

	local function SetValue(val)
		local target = isSlider and FromSliderVal(def, val) or val
		Engine.ApplyManagedCVar(def, target, true)
	end

	local varType = (def.type == "checkbox") and Settings.VarType.Boolean or Settings.VarType.Number
	local setting = Settings.RegisterProxySetting(category, varName, varType, def.label, defaultVal, GetValue, SetValue)

	if def.type == "checkbox" then
		Settings.CreateCheckbox(category, setting, tooltip)
	elseif def.type == "dropdown" then
		local function GetOptions()
			local container = Settings.CreateControlTextContainer()
			for _, opt in ipairs(def.options) do
				container:Add(opt.value, opt.label, opt.tooltip)
			end
			return container:GetData()
		end
		Settings.CreateDropdown(category, setting, GetOptions, tooltip)
	else
		local sliderOpts = Settings.CreateSliderOptions(def.min, def.max, def.step)
		if MinimalSliderWithSteppersMixin and MinimalSliderWithSteppersMixin.Label then
			sliderOpts:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(v)
				return Engine.FormatForDisplay(def, FromSliderVal(def, v))
			end)
		end
		Settings.CreateSlider(category, setting, sliderOpts, tooltip)
	end

	Options.registeredByCVar[def.cvar] = {
		setting = setting,
		variable = varName,
		def = def,
	}
end

function Options.Init()
	if not (
		Settings
		and Settings.RegisterVerticalLayoutCategory
		and Settings.RegisterAddOnCategory
		and Settings.RegisterAddOnSetting
		and Settings.RegisterProxySetting
		and Settings.CreateCheckbox
		and Settings.CreateDropdown
		and Settings.CreateSlider
		and Settings.CreateSliderOptions
		and Settings.CreateControlTextContainer
	) then
		return
	end

	local Engine = ns.Engine
	local db = Engine.db
	local mainCat, mainLayout = Settings.RegisterVerticalLayoutCategory("EnhancedGFX")
	Options.mainCategory = mainCat

	-- ── 1. Presets & Wiederherstellung ──────────────────────────────────────
	AddSectionHeader(mainLayout, L["OPT_SEC_PRESETS"])
	for _, preset in ipairs(ns.PRESETS) do
		local presetId = preset.id
		AddButtonRow(mainLayout, preset.name, preset.buttonText, function()
			Engine.ApplyPreset(presetId)
		end, preset.desc)
	end

	-- ── 1b. Eigenes Profil & Wetter / Nebel ─────────────────────────────────
	AddSectionHeader(mainLayout, L["OPT_SEC_QUICK_ACTIONS"])
	AddButtonRow(
		mainLayout,
		L["OPT_SAVE_PROFILE"],
		L["OPT_SAVE_PROFILE_BTN"],
		function()
			Engine.SaveUserProfile()
		end,
		L["OPT_SAVE_PROFILE_TIP"]
	)
	AddButtonRow(
		mainLayout,
		L["OPT_LOAD_PROFILE"],
		L["OPT_LOAD_PROFILE_BTN"],
		function()
			Engine.LoadUserProfile()
		end,
		L["OPT_LOAD_PROFILE_TIP"]
	)
	AddButtonRow(
		mainLayout,
		L["OPT_CLEAR_WEATHER"],
		L["OPT_CLEAR_WEATHER_BTN"],
		function()
			Engine.DisableWeatherAndFog()
		end,
		L["OPT_CLEAR_WEATHER_TIP"]
	)

	AddButtonRow(
		mainLayout,
		L["OPT_BACKUP_ROW"],
		L["OPT_BACKUP_BTN"],
		function()
			Engine.RestoreBackup()
		end,
		L["OPT_BACKUP_TIP"]
	)

	AddButtonRow(
		mainLayout,
		L["OPT_RESET_ROW"],
		L["OPT_RESET_BTN"],
		function()
			Engine.ResetToDefaults(nil)
		end,
		L["OPT_RESET_TIP"]
	)

	-- ── 2. Automatik & Schutz ───────────────────────────────────────────────
	AddSectionHeader(mainLayout, L["OPT_SEC_AUTO"])

	local loginSetting = Settings.RegisterAddOnSetting(
		mainCat,
		"ENHANCEDGFX_OPT_APPLY_LOGIN",
		"applyOnLogin",
		db.options,
		Settings.VarType.Boolean,
		L["OPT_APPLY_LOGIN"],
		true
	)
	Settings.CreateCheckbox(mainCat, loginSetting, L["OPT_APPLY_LOGIN_TIP"])

	local protectSetting = Settings.RegisterAddOnSetting(
		mainCat,
		"ENHANCEDGFX_OPT_PROTECT_PRESETS",
		"protectFromPresets",
		db.options,
		Settings.VarType.Boolean,
		L["OPT_PROTECT_PRESETS"],
		true
	)
	Settings.CreateCheckbox(mainCat, protectSetting, L["OPT_PROTECT_PRESETS_TIP"])

	local raidSetting = Settings.RegisterAddOnSetting(
		mainCat,
		"ENHANCEDGFX_OPT_APPLY_RAID",
		"applyToRaid",
		db.options,
		Settings.VarType.Boolean,
		L["OPT_APPLY_RAID"],
		false
	)
	raidSetting:SetValueChangedCallback(function(_, value)
		if value then
			local synced = Engine.SyncOverridesToRaid()
			if synced > 0 then
				Engine.Print(string.format(L["OPT_RAID_SYNCED_MSG"], synced))
			end
		end
	end)
	Settings.CreateCheckbox(mainCat, raidSetting, L["OPT_APPLY_RAID_TIP"])

	local chatSetting = Settings.RegisterAddOnSetting(
		mainCat,
		"ENHANCEDGFX_OPT_CHAT_FEEDBACK",
		"chatFeedback",
		db.options,
		Settings.VarType.Boolean,
		L["OPT_CHAT_FEEDBACK"],
		true
	)
	Settings.CreateCheckbox(mainCat, chatSetting, L["OPT_CHAT_FEEDBACK_TIP"])

	local minimapSetting = Settings.RegisterAddOnSetting(
		mainCat,
		MINIMAP_SETTING_VAR,
		"showMinimapButton",
		db.options,
		Settings.VarType.Boolean,
		L["OPT_SHOW_MINIMAP"],
		true
	)
	minimapSetting:SetValueChangedCallback(function(_, value)
		if ns.Minimap and ns.Minimap.SetShown then
			ns.Minimap.SetShown(value)
		end
	end)
	Settings.CreateCheckbox(mainCat, minimapSetting, L["OPT_SHOW_MINIMAP_TIP"])

	-- ── 3. Kategorien-Direktzugriff ─────────────────────────────────────────
	AddSectionHeader(mainLayout, L["OPT_SEC_CATEGORIES"])
	for _, catDef in ipairs(ns.CATEGORIES) do
		local catId = catDef.id
		AddButtonRow(mainLayout, catDef.name, L["OPT_OPEN_BTN"], function()
			Options.OpenCategory(Options.subCategories[catId])
		end, catDef.desc)
	end

	-- Hauptkategorie registrieren, bevor Unterkategorien angehängt werden.
	Settings.RegisterAddOnCategory(mainCat)

	-- ── 4. Unterkategorien registrieren ─────────────────────────────────────
	if Settings.RegisterVerticalLayoutSubcategory then
		for _, catDef in ipairs(ns.CATEGORIES) do
			local subCat, subLayout = Settings.RegisterVerticalLayoutSubcategory(mainCat, catDef.name)
			Options.subCategories[catDef.id] = subCat
			Options.subCatIdMap[subCat:GetID()] = catDef.id

			local lastSection = nil
			for _, def in ipairs(ns.CVARS) do
				if def.category == catDef.id and Engine.IsCVarSupported(def.cvar) then
					if def.section and def.section ~= lastSection then
						local secLabel = (ns.SECTION_LABELS and ns.SECTION_LABELS[def.section]) or def.section
						AddSectionHeader(subLayout, secLabel)
						lastSection = def.section
					end
					RegisterCVarControl(subCat, def)
				end
			end
		end
	end

	-- ── 5. Blizzards Standard-Button synchronisieren ────────────────────────
	if EventRegistry then
		EventRegistry:RegisterCallback("Settings.Defaulted", function()
			Engine.ClearOverridesForCategory(nil)
			if ns.Minimap and ns.Minimap.Refresh then
				ns.Minimap.Refresh()
			end
		end, mainCat)

		EventRegistry:RegisterCallback("Settings.CategoryDefaulted", function(_, defaultedCat)
			if not defaultedCat then
				return
			end
			local defaultedId = defaultedCat:GetID()
			local catId = Options.subCatIdMap[defaultedId]
			if catId then
				Engine.ClearOverridesForCategory(catId)
			elseif defaultedId == mainCat:GetID() and ns.Minimap and ns.Minimap.Refresh then
				ns.Minimap.Refresh()
			end
		end, mainCat)
	end
end

function Options.ToggleMinimap()
	local db = ns.Engine and ns.Engine.db
	if not (db and type(db.options) == "table") then
		return nil
	end
	local nextShown = (db.options.showMinimapButton == false)
	db.options.showMinimapButton = nextShown
	if ns.Minimap and ns.Minimap.SetShown then
		ns.Minimap.SetShown(nextShown)
	end
	NotifySetting(MINIMAP_SETTING_VAR)
	return nextShown
end

function Options.RefreshAllSettings()
	for _, info in pairs(Options.registeredByCVar) do
		NotifySetting(info.variable)
	end
end

function Options.OpenCategory(cat)
	if InCombatLockdown and InCombatLockdown() then
		ns.Engine.Print(L["OPT_COMBAT_OPEN_ERR"], true)
		return
	end
	local target = cat or Options.mainCategory
	if not (target and Settings and Settings.OpenToCategory) then
		ns.Engine.Print(L["OPT_SETTINGS_UNAVAILABLE"], true)
		return
	end
	local id = target:GetID()
	-- Doppelter Aufruf behebt sporadisches No-Op beim erstmaligen Öffnen nach /reload.
	pcall(Settings.OpenToCategory, id)
	pcall(Settings.OpenToCategory, id)
end

function Options.Open()
	Options.OpenCategory(Options.mainCategory)
end
