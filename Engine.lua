local _, ns = ...
local L = ns.L

local Engine = {}
ns.Engine = Engine

local GetCVarSafe = (C_CVar and C_CVar.GetCVar) or GetCVar
local GetCVarDefaultSafe = (C_CVar and C_CVar.GetCVarDefault) or GetCVarDefault
local SetCVarSafe = (C_CVar and C_CVar.SetCVar) or SetCVar

Engine.supported = {}
Engine.supportedCount = 0
Engine.unsupportedCount = 0
Engine.pending = {}
Engine.applying = false
Engine.combatNotified = false
Engine.reapplyToken = 0
Engine.DEFAULT_MINIMAP_ANGLE = 230

local function IsFiniteNumber(n)
	return type(n) == "number" and n == n and math.abs(n) ~= math.huge
end
Engine.IsFiniteNumber = IsFiniteNumber

local function IsInCombat()
	return InCombatLockdown and InCombatLockdown() and true or false
end

function Engine.Trim(str)
	if type(str) ~= "string" then
		return ""
	end
	if strtrim then
		return strtrim(str)
	end
	return (str:gsub("^%s+", ""):gsub("%s+$", ""))
end

function Engine.Print(msg, force)
	local db = Engine.db
	if not force and db and type(db.options) == "table" and db.options.chatFeedback == false then
		return
	end
	print("|cff00ccffEnhancedGFX:|r " .. tostring(msg))
end

function Engine.Round(val, precision)
	local p = precision or 0
	local mult = 10 ^ p
	local r = math.floor(val * mult + 0.5) / mult
	if math.abs(r) < 1e-9 then
		r = 0
	end
	return r
end

function Engine.Clamp(val, minVal, maxVal)
	if minVal ~= nil and val < minVal then
		return minVal
	end
	if maxVal ~= nil and val > maxVal then
		return maxVal
	end
	return val
end

function Engine.GetRawCVar(cvar)
	if not GetCVarSafe or type(cvar) ~= "string" then
		return nil
	end
	local ok, val = pcall(GetCVarSafe, cvar)
	if ok then
		return val
	end
	return nil
end

function Engine.GetRawCVarDefault(cvar)
	if not GetCVarDefaultSafe or type(cvar) ~= "string" then
		return nil
	end
	local ok, val = pcall(GetCVarDefaultSafe, cvar)
	if ok then
		return val
	end
	return nil
end

function Engine.IsCVarSupported(cvar)
	if type(cvar) ~= "string" then
		return false
	end
	if Engine.supported[cvar] == nil then
		Engine.supported[cvar] = (Engine.GetRawCVar(cvar) ~= nil)
	end
	return Engine.supported[cvar]
end

local function SnapToDropdown(def, numVal)
	if not (def.options and def.options[1]) then
		return numVal
	end
	local bestVal = def.options[1].value
	local bestDist = math.huge
	for _, opt in ipairs(def.options) do
		local dist = math.abs(numVal - opt.value)
		if dist < bestDist then
			bestDist = dist
			bestVal = opt.value
		end
	end
	return bestVal
end

function Engine.NormalizeValue(def, val)
	if def.type == "checkbox" then
		if type(val) == "boolean" then
			return val
		end
		if IsFiniteNumber(val) then
			return val ~= 0
		end
		if type(val) == "string" then
			local s = string.lower(Engine.Trim(val))
			local num = tonumber(s)
			if IsFiniteNumber(num) then
				return num ~= 0
			end
			if s == "true" then
				return true
			end
			if s == "false" then
				return false
			end
		end
		return def.fallbackDefault == true
	end

	if def.type == "dropdown" then
		local num = tonumber(val)
		if not IsFiniteNumber(num) then
			num = tonumber(def.fallbackDefault) or 0
		end
		return SnapToDropdown(def, num)
	end

	local num = tonumber(val)
	if not IsFiniteNumber(num) then
		num = tonumber(def.fallbackDefault) or def.min or 0
	end
	num = Engine.Clamp(num, def.min, def.max)
	return Engine.Round(num, def.precision or 0)
end

function Engine.ParseRawValue(def, raw)
	if raw == nil then
		return nil
	end
	if def.type == "checkbox" then
		local s = Engine.Trim(tostring(raw))
		if s == "" then
			return nil
		end
		local num = tonumber(s)
		if IsFiniteNumber(num) then
			return num ~= 0
		end
		local lower = string.lower(s)
		if lower == "true" then
			return true
		end
		if lower == "false" then
			return false
		end
		return nil
	end

	local num = tonumber(raw)
	if not IsFiniteNumber(num) then
		return nil
	end
	return Engine.NormalizeValue(def, num)
end

function Engine.FormatForCVar(def, val)
	local norm = Engine.NormalizeValue(def, val)
	if def.type == "checkbox" then
		return norm and "1" or "0"
	end
	local prec = def.precision or 0
	if prec <= 0 then
		return string.format("%d", Engine.Round(norm, 0))
	end
	return string.format("%." .. prec .. "f", norm)
end

local function FormatParsedValue(def, val)
	if def.type == "checkbox" then
		return val and L["VAL_ON"] or L["VAL_OFF"]
	end
	if def.type == "dropdown" then
		if def.options then
			for _, opt in ipairs(def.options) do
				if opt.value == val then
					return opt.label
				end
			end
		end
		return tostring(val)
	end
	if def.percentScale then
		return string.format("%.0f%%", val * 100)
	end

	local prec = def.precision or 0
	local rounded = Engine.Round(val, prec)
	local numText = (prec <= 0)
		and string.format("%d", rounded)
		or string.format("%." .. prec .. "f", rounded)

	if def.valueLabels and def.valueLabels[rounded] ~= nil then
		local label = def.valueLabels[rounded]
		if string.sub(label, 1, #numText) == numText then
			return label
		end
		return numText .. " (" .. label .. ")"
	end
	if def.unit then
		return numText .. def.unit
	end
	return numText
end

function Engine.FormatForDisplay(def, val)
	return FormatParsedValue(def, Engine.NormalizeValue(def, val))
end

function Engine.FormatRawForDisplay(def, raw, fallbackVal)
	if raw == nil or (type(raw) == "string" and Engine.Trim(raw) == "") then
		return Engine.FormatForDisplay(def, fallbackVal)
	end
	if def.type == "checkbox" then
		local b = Engine.ParseRawValue(def, raw)
		if b ~= nil then
			return FormatParsedValue(def, b)
		end
		return tostring(raw)
	end
	local num = tonumber(raw)
	if not IsFiniteNumber(num) then
		return tostring(raw)
	end
	return FormatParsedValue(def, num)
end

function Engine.GetDefaultValue(def)
	local rawDef = Engine.GetRawCVarDefault(def.cvar)
	local parsed = Engine.ParseRawValue(def, rawDef)
	if parsed ~= nil then
		return parsed
	end
	return Engine.NormalizeValue(def, def.fallbackDefault)
end

function Engine.GetRawDefaultDisplay(def)
	return Engine.FormatRawForDisplay(def, Engine.GetRawCVarDefault(def.cvar), def.fallbackDefault)
end

function Engine.GetCurrentValue(def)
	local pending = Engine.pending[def.cvar]
	if pending ~= nil then
		local parsedPending = Engine.ParseRawValue(def, pending)
		if parsedPending ~= nil then
			return parsedPending
		end
	end
	local raw = Engine.GetRawCVar(def.cvar)
	local parsed = Engine.ParseRawValue(def, raw)
	if parsed ~= nil then
		return parsed
	end
	return Engine.GetDefaultValue(def)
end

function Engine.AreRawValuesEqual(def, rawA, rawB)
	if rawA == nil or rawB == nil then
		return false
	end
	if def.type == "checkbox" then
		local bA = Engine.ParseRawValue(def, rawA)
		local bB = Engine.ParseRawValue(def, rawB)
		if bA ~= nil and bB ~= nil then
			return bA == bB
		end
	end
	local numA = tonumber(rawA)
	local numB = tonumber(rawB)
	if IsFiniteNumber(numA) and IsFiniteNumber(numB) then
		return math.abs(numA - numB) < 1e-4
	end
	return tostring(rawA) == tostring(rawB)
end

local function AreCVarValuesEquivalent(currentRaw, targetStr)
	local curStr = tostring(currentRaw)
	if curStr == targetStr then
		return true
	end
	local curNum = tonumber(curStr)
	local tgtNum = tonumber(targetStr)
	if IsFiniteNumber(curNum) and IsFiniteNumber(tgtNum) then
		return math.abs(curNum - tgtNum) < 1e-4
	end
	return false
end

function Engine.WriteCVarSafe(cvar, rawStr, silent)
	if not SetCVarSafe or type(cvar) ~= "string" then
		return false, "no_api"
	end
	if not Engine.IsCVarSupported(cvar) then
		return false, "unsupported"
	end

	local current = Engine.GetRawCVar(cvar)
	if current == nil then
		return false, "unsupported"
	end

	local strVal = tostring(rawStr)
	if AreCVarValuesEquivalent(current, strVal) then
		Engine.pending[cvar] = nil
		return true, "unchanged"
	end

	if IsInCombat() then
		Engine.pending[cvar] = strVal
		if not silent and not Engine.combatNotified then
			Engine.combatNotified = true
			Engine.Print(L["ENG_COMBAT_LOCK"])
		end
		return false, "combat"
	end

	Engine.pending[cvar] = nil
	Engine.applying = true
	local ok, result = pcall(SetCVarSafe, cvar, strVal)
	Engine.applying = false

	if ok and result ~= false then
		return true, "applied"
	end
	return false, "error"
end

function Engine.ApplyManagedCVar(def, value, saveOverride, silent)
	local norm = Engine.NormalizeValue(def, value)
	local db = Engine.db
	if saveOverride and db and type(db.overrides) == "table" then
		db.overrides[def.cvar] = norm
	end

	local rawStr = Engine.FormatForCVar(def, norm)
	local ok, status = Engine.WriteCVarSafe(def.cvar, rawStr, silent)

	if db and type(db.options) == "table" and db.options.applyToRaid and def.raidCVar and Engine.IsCVarSupported(def.raidCVar) then
		db.raidMirrored = true
		Engine.WriteCVarSafe(def.raidCVar, rawStr, silent)
	end

	return ok, status
end

function Engine.SyncOverridesToRaid()
	local db = Engine.db
	if not (db and type(db.options) == "table" and db.options.applyToRaid and type(db.overrides) == "table") then
		return 0
	end
	local count = 0
	for _, def in ipairs(ns.CVARS) do
		local ov = db.overrides[def.cvar]
		if ov ~= nil and def.raidCVar and Engine.IsCVarSupported(def.raidCVar) then
			local rawStr = Engine.FormatForCVar(def, ov)
			local ok, status = Engine.WriteCVarSafe(def.raidCVar, rawStr)
			if ok and status == "applied" then
				count = count + 1
			end
			db.raidMirrored = true
		end
	end
	return count
end

function Engine.InitDB()
	if type(EnhancedGFXDB) ~= "table" then
		EnhancedGFXDB = {}
	end
	local db = EnhancedGFXDB
	Engine.db = db

	if type(db.options) ~= "table" then
		db.options = {}
	end
	if db.options.applyOnLogin == nil then db.options.applyOnLogin = true end
	if db.options.protectFromPresets == nil then db.options.protectFromPresets = true end
	if db.options.applyToRaid == nil then db.options.applyToRaid = false end
	if db.options.chatFeedback == nil then db.options.chatFeedback = true end
	if type(db.options.showMinimapButton) ~= "boolean" then db.options.showMinimapButton = true end
	if not IsFiniteNumber(db.options.minimapAngle) then db.options.minimapAngle = Engine.DEFAULT_MINIMAP_ANGLE end

	if type(db.overrides) ~= "table" then
		db.overrides = {}
	end
	if db.backup ~= nil and type(db.backup) ~= "table" then
		db.backup = nil
	end
	if db.userProfile ~= nil and type(db.userProfile) ~= "table" then
		db.userProfile = nil
	end

	local sup, unSup = 0, 0
	for _, def in ipairs(ns.CVARS) do
		local isOk = (Engine.GetRawCVar(def.cvar) ~= nil)
		Engine.supported[def.cvar] = isOk
		if isOk then
			sup = sup + 1
		else
			unSup = unSup + 1
		end
		if def.raidCVar then
			Engine.supported[def.raidCVar] = (Engine.GetRawCVar(def.raidCVar) ~= nil)
		end
	end
	Engine.supportedCount = sup
	Engine.unsupportedCount = unSup

	if db.backup == nil then
		local snap = {}
		for _, def in ipairs(ns.CVARS) do
			if Engine.supported[def.cvar] then
				local raw = Engine.GetRawCVar(def.cvar)
				if raw ~= nil then
					snap[def.cvar] = tostring(raw)
				end
			end
			if def.raidCVar and Engine.supported[def.raidCVar] then
				local rraw = Engine.GetRawCVar(def.raidCVar)
				if rraw ~= nil then
					snap[def.raidCVar] = tostring(rraw)
				end
			end
		end
		db.backup = snap
	end
end

function Engine.ApplyAllOverrides(silent)
	local db = Engine.db
	if not (db and type(db.overrides) == "table") or next(db.overrides) == nil then
		return 0, 0
	end

	local applied, queued = 0, 0
	for _, def in ipairs(ns.CVARS) do
		local ov = db.overrides[def.cvar]
		if ov ~= nil and Engine.IsCVarSupported(def.cvar) then
			local ok, status = Engine.ApplyManagedCVar(def, ov, false, silent)
			if ok and status == "applied" then
				applied = applied + 1
			elseif status == "combat" then
				queued = queued + 1
			end
		end
	end

	if applied > 0 and ns.Options and ns.Options.RefreshAllSettings then
		ns.Options.RefreshAllSettings()
	end
	if not silent and applied > 0 then
		Engine.Print(string.format(L["ENG_OVERRIDES_RESTORED"], applied))
	end
	return applied, queued
end

function Engine.FlushPending()
	if not IsInCombat() then
		Engine.combatNotified = false
	end
	if next(Engine.pending) == nil or IsInCombat() then
		return
	end

	local toFlush = {}
	for cvar, rawStr in pairs(Engine.pending) do
		toFlush[cvar] = rawStr
	end

	local applied = 0
	for cvar, rawStr in pairs(toFlush) do
		if IsInCombat() then
			break
		end
		Engine.pending[cvar] = nil
		local ok, status = Engine.WriteCVarSafe(cvar, rawStr)
		if ok and status == "applied" then
			applied = applied + 1
		end
	end

	if applied > 0 then
		if ns.Options and ns.Options.RefreshAllSettings then
			ns.Options.RefreshAllSettings()
		end
		Engine.Print(string.format(L["ENG_PENDING_APPLIED"], applied))
	end
end

function Engine.ScheduleReapply(delay)
	local db = Engine.db
	if not (db and type(db.options) == "table" and db.options.protectFromPresets) then
		return
	end
	if type(db.overrides) ~= "table" or next(db.overrides) == nil then
		return
	end

	local token = (Engine.reapplyToken or 0) + 1
	Engine.reapplyToken = token
	C_Timer.After(delay or 1.0, function()
		if Engine.reapplyToken ~= token then
			return
		end
		if not (Engine.db and type(Engine.db.options) == "table" and Engine.db.options.protectFromPresets) then
			return
		end
		Engine.ApplyAllOverrides(false)
	end)
end

local function ApplyValueMap(valueMap)
	local applied, queued, skipped = 0, 0, 0
	for _, def in ipairs(ns.CVARS) do
		local target = valueMap[def.cvar]
		if target ~= nil then
			if Engine.IsCVarSupported(def.cvar) then
				local ok, status = Engine.ApplyManagedCVar(def, target, true)
				if ok then
					applied = applied + 1
				elseif status == "combat" then
					queued = queued + 1
				end
			else
				skipped = skipped + 1
			end
		end
	end

	if ns.Options and ns.Options.RefreshAllSettings then
		ns.Options.RefreshAllSettings()
	end

	local note = ""
	if queued > 0 then
		note = note .. string.format(L["ENG_NOTE_COMBAT"], queued)
	end
	if skipped > 0 then
		note = note .. string.format(L["ENG_NOTE_SKIPPED"], skipped)
	end
	return applied, queued, skipped, note
end

function Engine.ApplyPreset(presetId)
	local preset = ns.PRESET_BY_ID[presetId]
	if not preset then
		Engine.Print(string.format(L["ENG_UNKNOWN_PRESET"], tostring(presetId)), true)
		return false
	end

	local applied, _, _, note = ApplyValueMap(preset.values)
	Engine.Print(string.format(L["ENG_PRESET_APPLIED"], preset.name, applied, note))
	return true
end

function Engine.HasUserProfile()
	local db = Engine.db
	if not (db and type(db.userProfile) == "table") then
		return false
	end
	for _, def in ipairs(ns.CVARS) do
		if db.userProfile[def.cvar] ~= nil and Engine.IsCVarSupported(def.cvar) then
			return true
		end
	end
	return false
end

function Engine.SaveUserProfile()
	local db = Engine.db
	if not db then
		return false
	end
	local profile = {}
	local count = 0
	for _, def in ipairs(ns.CVARS) do
		if Engine.IsCVarSupported(def.cvar) then
			profile[def.cvar] = Engine.GetCurrentValue(def)
			count = count + 1
		end
	end
	if count == 0 then
		Engine.Print(L["ENG_NO_PROFILE"], true)
		return false
	end
	db.userProfile = profile
	Engine.Print(string.format(L["ENG_PROFILE_SAVED"], count), true)
	return true
end

function Engine.LoadUserProfile()
	local db = Engine.db
	if not Engine.HasUserProfile() then
		Engine.Print(L["ENG_NO_PROFILE"], true)
		return false
	end
	local applied, queued, _, note = ApplyValueMap(db.userProfile)
	if applied == 0 and queued == 0 then
		Engine.Print(L["ENG_NO_PROFILE"], true)
		return false
	end
	Engine.Print(string.format(L["ENG_PROFILE_LOADED"], applied, note), true)
	return true
end

function Engine.DisableWeatherAndFog()
	local values = ns.WEATHER_FOG_DISABLE_VALUES
	if type(values) ~= "table" then
		return false
	end
	local applied, _, _, note = ApplyValueMap(values)
	Engine.Print(string.format(L["ENG_WEATHER_CLEARED"], applied, note), true)
	return true
end

function Engine.RestoreBackup()
	local db = Engine.db
	if not (db and type(db.backup) == "table") then
		Engine.Print(L["ENG_NO_BACKUP"], true)
		return false
	end

	db.overrides = {}
	Engine.pending = {}

	local restored, queued = 0, 0
	for _, def in ipairs(ns.CVARS) do
		if Engine.IsCVarSupported(def.cvar) and db.backup[def.cvar] ~= nil then
			local ok, status = Engine.WriteCVarSafe(def.cvar, db.backup[def.cvar])
			if ok and status == "applied" then
				restored = restored + 1
			elseif status == "combat" then
				queued = queued + 1
			end
		end
		if def.raidCVar and Engine.IsCVarSupported(def.raidCVar) and db.backup[def.raidCVar] ~= nil then
			local _, rStatus = Engine.WriteCVarSafe(def.raidCVar, db.backup[def.raidCVar])
			if rStatus == "combat" then
				queued = queued + 1
			end
		end
	end
	if queued == 0 then
		db.raidMirrored = nil
	end

	if ns.Options and ns.Options.RefreshAllSettings then
		ns.Options.RefreshAllSettings()
	end

	if queued > 0 then
		Engine.Print(string.format(L["ENG_BACKUP_COMBAT"], restored, queued))
	else
		Engine.Print(string.format(L["ENG_BACKUP_DONE"], restored))
	end
	return true
end

local function ClearEntryState(def, db, silent)
	if db and type(db.overrides) == "table" then
		db.overrides[def.cvar] = nil
	end
	if def.raidCVar
		and Engine.IsCVarSupported(def.raidCVar)
		and db
		and ((type(db.options) == "table" and db.options.applyToRaid) or db.raidMirrored)
	then
		local rDef = Engine.GetRawCVarDefault(def.raidCVar)
		if rDef ~= nil and Engine.Trim(tostring(rDef)) ~= "" then
			local _, rStatus = Engine.WriteCVarSafe(def.raidCVar, tostring(rDef), silent)
			return rStatus
		end
	end
	return nil
end

function Engine.ResetToDefaults(categoryId, silent)
	local db = Engine.db
	local resetCount, queued = 0, 0

	for _, def in ipairs(ns.CVARS) do
		if categoryId == nil or def.category == categoryId then
			local rStatus = ClearEntryState(def, db, silent)
			if rStatus == "combat" then
				queued = queued + 1
			end
			if Engine.IsCVarSupported(def.cvar) then
				local rawDef = Engine.GetRawCVarDefault(def.cvar)
				local target = (rawDef ~= nil and Engine.Trim(tostring(rawDef)) ~= "")
					and tostring(rawDef)
					or Engine.FormatForCVar(def, def.fallbackDefault)
				local ok, status = Engine.WriteCVarSafe(def.cvar, target, silent)
				if ok and status == "applied" then
					resetCount = resetCount + 1
				elseif status == "combat" then
					queued = queued + 1
				end
			end
		end
	end
	if categoryId == nil and db and queued == 0 then
		db.raidMirrored = nil
	end

	if ns.Options and ns.Options.RefreshAllSettings then
		ns.Options.RefreshAllSettings()
	end

	if not silent then
		if queued > 0 then
			Engine.Print(string.format(L["ENG_RESET_COMBAT"], resetCount, queued))
		else
			Engine.Print(string.format(L["ENG_RESET_DONE"], resetCount))
		end
	end
	return true
end

function Engine.ClearOverridesForCategory(categoryId)
	local db = Engine.db
	if not db then
		return
	end
	if type(db.overrides) ~= "table" then
		db.overrides = {}
	end

	local queued = 0
	for _, def in ipairs(ns.CVARS) do
		if categoryId == nil or def.category == categoryId then
			if ClearEntryState(def, db, false) == "combat" then
				queued = queued + 1
			end
		end
	end
	if categoryId == nil and queued == 0 then
		db.raidMirrored = nil
	end
end

function Engine.GetOverrideCount()
	local db = Engine.db
	local count = 0
	if db and type(db.overrides) == "table" then
		for _ in pairs(db.overrides) do
			count = count + 1
		end
	end
	return count
end

function Engine.PrintStatus()
	local db = Engine.db
	local opt = (db and type(db.options) == "table" and db.options) or {}
	Engine.Print(string.format(
		L["ENG_STATUS_LINE1"],
		Engine.supportedCount or 0,
		Engine.unsupportedCount or 0,
		Engine.GetOverrideCount(),
		Engine.HasUserProfile() and L["VAL_SHORT_ON"] or L["VAL_SHORT_OFF"]
	), true)
	Engine.Print(string.format(
		L["ENG_STATUS_LINE2"],
		opt.applyOnLogin and L["VAL_SHORT_ON"] or L["VAL_SHORT_OFF"],
		opt.protectFromPresets and L["VAL_SHORT_ON"] or L["VAL_SHORT_OFF"],
		opt.applyToRaid and L["VAL_SHORT_ON"] or L["VAL_SHORT_OFF"]
	), true)
end
