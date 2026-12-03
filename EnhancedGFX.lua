local addonName, ns = ...
local L = ns.L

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
	Engine.Print(L["SLASH_HELP_HEADER"], true)
	print(L["SLASH_HELP_OPEN"])
	print(L["SLASH_HELP_PRESET"])
	print(L["SLASH_HELP_SAVE"])
	print(L["SLASH_HELP_LOAD"])
	print(L["SLASH_HELP_CLEARWEATHER"])
	print(L["SLASH_HELP_STATUS"])
	print(L["SLASH_HELP_DIFF"])
	print(L["SLASH_HELP_INFO"])
	print(L["SLASH_HELP_BACKUP"])
	print(L["SLASH_HELP_RESET"])
	print(L["SLASH_HELP_MINIMAP"])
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
					L["SLASH_DIFF_LINE"],
					def.cvar,
					def.label,
					Engine.FormatRawForDisplay(def, rawCur, def.fallbackDefault),
					Engine.GetRawDefaultDisplay(def)
				))
			end
		end
	end
	if diffs == 0 then
		Engine.Print(L["SLASH_DIFF_NONE"], true)
	else
		Engine.Print(string.format(L["SLASH_DIFF_COUNT"], diffs), true)
	end
end

local function PrintInfo(query)
	local lowerQuery = string.lower(query)
	local def = ns.CVAR_BY_LOWER[lowerQuery]
	if not def then
		Engine.Print(string.format(L["SLASH_INFO_UNKNOWN"], query), true)
		return
	end
	local supported = Engine.IsCVarSupported(def.cvar)
	Engine.Print(string.format("%s (|cff88ccff%s|r)", def.label, def.cvar), true)
	if def.raidCVar and lowerQuery == string.lower(def.raidCVar) then
		print(string.format(L["SLASH_INFO_RAID_NOTE"], def.cvar))
	end
	print("  " .. def.desc)
	if def.inverted then
		print("  " .. L["TIP_INVERTED_UX"])
	end
	if supported then
		print(string.format(
			L["SLASH_INFO_CURRENT"],
			Engine.FormatForDisplay(def, Engine.GetCurrentValue(def)),
			Engine.GetRawDefaultDisplay(def),
			Engine.FormatForDisplay(def, def.recommended)
		))
	else
		print(L["SLASH_INFO_UNSUPPORTED"])
	end
	print(string.format(L["SLASH_INFO_FPS"], ns.FPS_LABELS[def.fpsImpact] or tostring(def.fpsImpact)))
	print(string.format(L["SLASH_INFO_CONSOLE"], def.cvar, Engine.FormatForCVar(def, def.recommended)))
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
			Engine.Print(L["SLASH_PRESET_USAGE"], true)
		else
			Engine.ApplyPreset(string.lower(rest))
		end
	elseif cmd == "save" or cmd == "speichern" then
		Engine.SaveUserProfile()
	elseif cmd == "load" or cmd == "laden" then
		Engine.LoadUserProfile()
	elseif cmd == "clearweather" or cmd == "noweather" or cmd == "nofog" then
		Engine.DisableWeatherAndFog()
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
				Engine.Print(nextShown and L["SLASH_MINIMAP_SHOWN"] or L["SLASH_MINIMAP_HIDDEN"], true)
			end
		end
	elseif cmd == "info" then
		if rest == "" then
			Engine.Print(L["SLASH_INFO_USAGE"], true)
		else
			PrintInfo(rest)
		end
	elseif cmd == "help" or cmd == "?" then
		PrintHelp()
	else
		Engine.Print(string.format(L["SLASH_UNKNOWN_CMD"], cmd), true)
		PrintHelp()
	end
end
