local addonName, ns = ...

local Engine = ns.Engine
local Options = ns.Options

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
pcall(frame.RegisterEvent, frame, "CVAR_UPDATE")

frame:SetScript("OnEvent", function(self, event, arg1)
	if event == "ADDON_LOADED" then
		if arg1 == addonName then
			self:UnregisterEvent("ADDON_LOADED")
			Engine.InitDB()
			Options.Init()
			if ns.Minimap and ns.Minimap.Init then
				ns.Minimap.Init()
			end
		end
	elseif event == "PLAYER_LOGIN" then
		if ns.Minimap and ns.Minimap.UpdatePosition then
			ns.Minimap.UpdatePosition()
		end
		if Engine.db and type(Engine.db.options) == "table" and Engine.db.options.applyOnLogin then
			Engine.ApplyAllOverrides(true)
			-- Zweiter verzögerter Durchlauf fängt verspätete Account-Sync-CVars ab.
			C_Timer.After(5, function()
				if Engine.db and type(Engine.db.options) == "table" and Engine.db.options.applyOnLogin then
					Engine.ApplyAllOverrides(true)
				end
			end)
		end
	elseif event == "PLAYER_ENTERING_WORLD" then
		if ns.Minimap and ns.Minimap.UpdatePosition then
			ns.Minimap.UpdatePosition()
		end
	elseif event == "PLAYER_REGEN_ENABLED" then
		Engine.FlushPending()
	elseif event == "CVAR_UPDATE" then
		if not Engine.applying
			and Engine.db
			and type(Engine.db.options) == "table"
			and Engine.db.options.protectFromPresets
			and type(arg1) == "string"
			and ns.WATCHED_PRESET_CVARS[string.lower(arg1)]
			and type(Engine.db.overrides) == "table"
			and next(Engine.db.overrides) ~= nil
		then
			Engine.ScheduleReapply(1.0)
		end
	end
end)

local function PrintHelp()
	Engine.Print("Befehle:", true)
	print("  |cff00ccff/egfx|r — Öffnet Optionen -> AddOns -> EnhancedGFX")
	print("  |cff00ccff/egfx preset <name>|r — Aktiviert: ultra, max, balanced, performance")
	print("  |cff00ccff/egfx status|r — Zeigt unterstützte CVars, Overrides und Schutzoptionen")
	print("  |cff00ccff/egfx diff|r — Zeigt alle Werte, die vom WoW-Standard abweichen")
	print("  |cff00ccff/egfx info <cvar>|r — Erklärt einen CVar inkl. Standard & Empfehlung")
	print("  |cff00ccff/egfx backup|r — Stellt Ursprungswerte vor EnhancedGFX wieder her")
	print("  |cff00ccff/egfx reset|r — Setzt alle verwalteten CVars auf WoW-Standard")
	print("  |cff00ccff/egfx minimap|r — Blendet das Minimap-Symbol ein oder aus")
end

local function PrintDiff()
	local diffs = 0
	for _, def in ipairs(ns.CVARS) do
		if Engine.IsCVarSupported(def.cvar) then
			local rawCur = Engine.pending[def.cvar] ~= nil and Engine.pending[def.cvar] or Engine.GetRawCVar(def.cvar)
			local rawDef = Engine.GetRawCVarDefault(def.cvar)
			local targetDef = (rawDef ~= nil and Engine.Trim(tostring(rawDef)) ~= "")
				and rawDef
				or Engine.FormatForCVar(def, def.fallbackDefault)
			if rawCur ~= nil and not Engine.AreRawValuesEqual(def, rawCur, targetDef) then
				diffs = diffs + 1
				print(string.format(
					"  |cff88ccff%s|r (%s): |cffffff00%s|r (Standard: %s)",
					def.cvar,
					def.label,
					Engine.FormatRawForDisplay(def, rawCur, def.fallbackDefault),
					Engine.GetRawDefaultDisplay(def)
				))
			end
		end
	end
	if diffs == 0 then
		Engine.Print("Alle unterstützten CVars stehen aktuell auf WoW-Standard.", true)
	else
		Engine.Print(string.format("%d CVar(s) weichen vom WoW-Standard ab.", diffs), true)
	end
end

local function PrintInfo(query)
	local lowerQuery = string.lower(query)
	local def = ns.CVAR_BY_LOWER[lowerQuery]
	if not def then
		Engine.Print("Unbekannter CVar: " .. query .. " (Tipp: z. B. /egfx info groundEffectDensity)", true)
		return
	end
	local supported = Engine.IsCVarSupported(def.cvar)
	Engine.Print(string.format("%s (|cff88ccff%s|r)", def.label, def.cvar), true)
	if def.raidCVar and lowerQuery == string.lower(def.raidCVar) then
		print("  |cff88ccffHinweis:|r Raid-Spiegel-CVar für " .. def.cvar .. ".")
	end
	print("  " .. def.desc)
	if def.inverted then
		print("  |cffffcc00Hinweis: Niedrigerer Wert = höhere Qualität/Details!|r")
	end
	if supported then
		print(string.format(
			"  Aktuell: |cffffff00%s|r | WoW-Standard: %s | Empfehlung: |cff55ff99%s|r",
			Engine.FormatForDisplay(def, Engine.GetCurrentValue(def)),
			Engine.GetRawDefaultDisplay(def),
			Engine.FormatForDisplay(def, def.recommended)
		))
	else
		print("  |cffff6666In diesem Client nicht verfügbar.|r")
	end
	print("  FPS-Einfluss: " .. (ns.FPS_LABELS[def.fpsImpact] or tostring(def.fpsImpact)))
	print("  Konsole: |cff88ccff/console " .. def.cvar .. " " .. Engine.FormatForCVar(def, def.recommended) .. "|r")
end

SLASH_ENHANCEDGFX1 = "/egfx"
SLASH_ENHANCEDGFX2 = "/enhancedgfx"
SlashCmdList["ENHANCEDGFX"] = function(msg)
	local input = Engine.Trim(msg)
	if input == "" then
		Options.Open()
		return
	end

	local cmd, rest = input:match("^(%S+)%s*(.*)$")
	cmd = string.lower(cmd or "")
	rest = Engine.Trim(rest or "")

	if cmd == "preset" then
		if rest == "" then
			Engine.Print("Verfügbare Presets: ultra, max, balanced, performance", true)
		else
			Engine.ApplyPreset(string.lower(rest))
		end
	elseif cmd == "reset" then
		Engine.ResetToDefaults(nil)
	elseif cmd == "backup" then
		Engine.RestoreBackup()
	elseif cmd == "status" then
		Engine.PrintStatus()
	elseif cmd == "diff" then
		PrintDiff()
	elseif cmd == "minimap" then
		if Options and Options.ToggleMinimap then
			local nextShown = Options.ToggleMinimap()
			if nextShown ~= nil then
				Engine.Print(nextShown and "Minimap-Symbol eingeblendet." or "Minimap-Symbol ausgeblendet.", true)
			end
		end
	elseif cmd == "info" then
		if rest == "" then
			Engine.Print("Verwendung: /egfx info <CVar-Name>", true)
		else
			PrintInfo(rest)
		end
	elseif cmd == "help" or cmd == "?" then
		PrintHelp()
	else
		Engine.Print("Unbekannter Befehl '" .. cmd .. "'.", true)
		PrintHelp()
	end
end
