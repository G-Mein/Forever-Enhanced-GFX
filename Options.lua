local _, ns = ...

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

local function BuildTooltip(def)
	local Engine = ns.Engine
	local lines = {
		def.desc,
	}
	if def.inverted then
		table.insert(lines, "|cffffcc00Hinweis: Niedrigerer Wert = höhere Qualität/Details!|r")
	end
	table.insert(lines, "|cff88ccffKonsolenbefehl:|r /console " .. def.cvar .. " <wert>")
	table.insert(
		lines,
		string.format(
			"|cffaaaaaaWoW-Standard:|r %s   |cff55ff99Ultra+-Empfehlung:|r %s",
			Engine.GetRawDefaultDisplay(def),
			Engine.FormatForDisplay(def, def.recommended)
		)
	)
	table.insert(lines, "|cffffd200FPS-Einfluss:|r " .. (ns.FPS_LABELS[def.fpsImpact] or tostring(def.fpsImpact)))
	if def.raidCVar and Engine.IsCVarSupported(def.raidCVar) then
		table.insert(lines, "|cff88ccffRaid-CVar:|r " .. def.raidCVar)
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
	local defaultVal = Engine.GetDefaultValue(def)
	local tooltip = BuildTooltip(def)

	local function GetValue()
		return Engine.GetCurrentValue(def)
	end

	local function SetValue(val)
		Engine.ApplyManagedCVar(def, val, true)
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
				return Engine.FormatForDisplay(def, v)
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
	AddSectionHeader(mainLayout, "Grafik-Presets (1-Klick-Profile)")
	for _, preset in ipairs(ns.PRESETS) do
		local presetId = preset.id
		AddButtonRow(mainLayout, preset.name, preset.buttonText, function()
			Engine.ApplyPreset(presetId)
		end, preset.desc)
	end

	AddButtonRow(
		mainLayout,
		"Ursprüngliche Werte (Backup)",
		"Wiederherstellen",
		function()
			Engine.RestoreBackup()
		end,
		"Stellt exakt die Grafikwerte wieder her, die beim allerersten Start von EnhancedGFX vor jeder Änderung aktiv waren, und löscht gespeicherte Overrides."
	)

	AddButtonRow(
		mainLayout,
		"Alle auf WoW-Standard",
		"Zurücksetzen",
		function()
			Engine.ResetToDefaults(nil)
		end,
		"Setzt alle von EnhancedGFX verwalteten CVars auf die eingebauten Client-Standardwerte zurück."
	)

	-- ── 2. Automatik & Schutz ───────────────────────────────────────────────
	AddSectionHeader(mainLayout, "Automatik & Schutz")

	local loginSetting = Settings.RegisterAddOnSetting(
		mainCat,
		"ENHANCEDGFX_OPT_APPLY_LOGIN",
		"applyOnLogin",
		db.options,
		Settings.VarType.Boolean,
		"Beim Login automatisch anwenden",
		true
	)
	Settings.CreateCheckbox(
		mainCat,
		loginSetting,
		"Wendet alle von dir in EnhancedGFX geänderten oder per Preset gesetzten Werte beim Einloggen automatisch erneut an."
	)

	local protectSetting = Settings.RegisterAddOnSetting(
		mainCat,
		"ENHANCEDGFX_OPT_PROTECT_PRESETS",
		"protectFromPresets",
		db.options,
		Settings.VarType.Boolean,
		"Gegen Grafik-Presets schützen",
		true
	)
	Settings.CreateCheckbox(
		mainCat,
		protectSetting,
		"Wenn ein normales WoW-Grafik-Preset (z. B. Qualitätsstufe 1–10) versteckte CVars überschreibt, stellt EnhancedGFX deine gesetzten Werte nach 1 Sekunde wieder her."
	)

	local raidSetting = Settings.RegisterAddOnSetting(
		mainCat,
		"ENHANCEDGFX_OPT_APPLY_RAID",
		"applyToRaid",
		db.options,
		Settings.VarType.Boolean,
		"Auch auf Raid-Grafik anwenden",
		false
	)
	raidSetting:SetValueChangedCallback(function(_, value)
		if value then
			local synced = Engine.SyncOverridesToRaid()
			if synced > 0 then
				Engine.Print(string.format("%d Einstellung(en) zusätzlich auf Raid-CVars übertragen.", synced))
			end
		end
	end)
	Settings.CreateCheckbox(
		mainCat,
		raidSetting,
		"Spiegelt unterstützte Änderungen automatisch auf die jeweiligen RAID*-CVars (falls getrennte Raid-/Schlachtfeld-Grafikeinstellungen genutzt werden)."
	)

	local chatSetting = Settings.RegisterAddOnSetting(
		mainCat,
		"ENHANCEDGFX_OPT_CHAT_FEEDBACK",
		"chatFeedback",
		db.options,
		Settings.VarType.Boolean,
		"Statusmeldungen im Chat",
		true
	)
	Settings.CreateCheckbox(
		mainCat,
		chatSetting,
		"Zeigt im Chat Hinweise an, wenn Presets angewendet, Werte nach Kampfende nachgeholt oder nach Preset-Wechseln wiederhergestellt werden."
	)

	local minimapSetting = Settings.RegisterAddOnSetting(
		mainCat,
		MINIMAP_SETTING_VAR,
		"showMinimapButton",
		db.options,
		Settings.VarType.Boolean,
		"Minimap-Symbol anzeigen",
		true
	)
	minimapSetting:SetValueChangedCallback(function(_, value)
		if ns.Minimap and ns.Minimap.SetShown then
			ns.Minimap.SetShown(value)
		end
	end)
	Settings.CreateCheckbox(
		mainCat,
		minimapSetting,
		"Zeigt das EnhancedGFX-Symbol mit eigenem Logo am Rand der Minimap an (Linksklick: Einstellungen, Rechtsklick: Status, Ziehen: Position)."
	)

	-- ── 3. Kategorien-Direktzugriff ─────────────────────────────────────────
	AddSectionHeader(mainLayout, "Kategorien (Direktzugriff)")
	for _, catDef in ipairs(ns.CATEGORIES) do
		local catId = catDef.id
		AddButtonRow(mainLayout, catDef.name, "Öffnen", function()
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
						AddSectionHeader(subLayout, def.section)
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
		ns.Engine.Print("Einstellungsfenster kann im Kampf nicht geöffnet werden (/egfx status, diff, info funktionieren weiter).", true)
		return
	end
	local target = cat or Options.mainCategory
	if not (target and Settings and Settings.OpenToCategory) then
		ns.Engine.Print("Blizzard Settings-Menü ist in diesem Client nicht verfügbar.", true)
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
