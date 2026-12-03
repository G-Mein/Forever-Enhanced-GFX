local _, ns = ...

local Engine = ns.Engine
local Options = ns.Options

local MinimapMod = {}
ns.Minimap = MinimapMod

local BUTTON_NAME = "EnhancedGFXMinimapButton"
local LOGO_TEXTURE = "Interface\\AddOns\\EnhancedGFX\\logo"
local RADIUS_PADDING = 5
local CORNER_INSET = 10

local MINIMAP_SHAPES = {
	["ROUND"]                 = { true,  true,  true,  true  },
	["SQUARE"]                = { false, false, false, false },
	["CORNER-TOPLEFT"]        = { false, false, false, true  },
	["CORNER-TOPRIGHT"]       = { false, false, true,  false },
	["CORNER-BOTTOMLEFT"]     = { false, true,  false, false },
	["CORNER-BOTTOMRIGHT"]    = { true,  false, false, false },
	["SIDE-LEFT"]             = { false, true,  false, true  },
	["SIDE-RIGHT"]            = { true,  false, true,  false },
	["SIDE-TOP"]              = { false, false, true,  true  },
	["SIDE-BOTTOM"]           = { true,  true,  false, false },
	["TRICORNER-TOPLEFT"]     = { false, true,  true,  true  },
	["TRICORNER-TOPRIGHT"]    = { true,  false, true,  true  },
	["TRICORNER-BOTTOMLEFT"]  = { true,  true,  false, true  },
	["TRICORNER-BOTTOMRIGHT"] = { true,  true,  true,  false },
}

local button

local function GetSavedAngle()
	local db = Engine.db
	if db and type(db.options) == "table" and Engine.IsFiniteNumber(db.options.minimapAngle) then
		return db.options.minimapAngle % 360
	end
	return Engine.DEFAULT_MINIMAP_ANGLE
end

local function ShouldShow()
	local db = Engine.db
	if db and type(db.options) == "table" and db.options.showMinimapButton == false then
		return false
	end
	return true
end

local function PlaceAtAngle(target, angle)
	if not (target and Minimap) then
		return
	end
	local rad = math.rad(angle)
	local x = math.cos(rad)
	local y = math.sin(rad)

	local q = 1
	if x < 0 then q = q + 1 end
	if y > 0 then q = q + 2 end

	local shape = (type(GetMinimapShape) == "function" and GetMinimapShape()) or "ROUND"
	local quadTable = MINIMAP_SHAPES[shape] or MINIMAP_SHAPES["ROUND"]

	local rawW = Minimap.GetWidth and Minimap:GetWidth() or 140
	local rawH = Minimap.GetHeight and Minimap:GetHeight() or 140
	local halfW = (Engine.IsFiniteNumber(rawW) and rawW > 0 and rawW or 140) / 2 + RADIUS_PADDING
	local halfH = (Engine.IsFiniteNumber(rawH) and rawH > 0 and rawH or 140) / 2 + RADIUS_PADDING

	if quadTable[q] then
		x = x * halfW
		y = y * halfH
	else
		local diagW = math.sqrt(2 * halfW * halfW) - CORNER_INSET
		local diagH = math.sqrt(2 * halfH * halfH) - CORNER_INSET
		x = math.max(-halfW, math.min(x * diagW, halfW))
		y = math.max(-halfH, math.min(y * diagH, halfH))
	end

	target:ClearAllPoints()
	target:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function FollowCursor(self)
	if not Minimap then
		return
	end
	local centerX, centerY = Minimap:GetCenter()
	local scale = Minimap:GetEffectiveScale()
	local cursorX, cursorY = GetCursorPosition()
	if not (
		Engine.IsFiniteNumber(centerX)
		and Engine.IsFiniteNumber(centerY)
		and Engine.IsFiniteNumber(scale)
		and scale > 0
		and Engine.IsFiniteNumber(cursorX)
		and Engine.IsFiniteNumber(cursorY)
	) then
		return
	end

	local angle = math.deg(math.atan2(cursorY / scale - centerY, cursorX / scale - centerX)) % 360
	if Engine.IsFiniteNumber(angle) then
		self.dragAngle = angle
		PlaceAtAngle(self, angle)
	end
end

local function Press(self)
	if not self.isDown and self.Icon then
		self.isDown = true
		self.Icon:AdjustPointsOffset(1, -1)
	end
end

local function Release(self)
	if self.isDown and self.Icon then
		self.isDown = false
		self.Icon:AdjustPointsOffset(-1, 1)
	end
end

local function StopDrag(self)
	local wasDragging = self.dragging and true or false
	self:SetScript("OnUpdate", nil)
	self:UnlockHighlight()
	self.dragging = false
	self.dragAngle = nil
	return wasDragging
end

local function ShowTooltip(owner, canDrag)
	if not (GameTooltip and owner) then
		return
	end
	GameTooltip:SetOwner(owner, "ANCHOR_LEFT")
	GameTooltip:SetText("|cff00ccffEnhanced|rGFX", 1, 1, 1)
	GameTooltip:AddLine(string.format("|cffffffffAktive Overrides:|r %d", Engine.GetOverrideCount()))
	GameTooltip:AddLine("|cffaaaaaaLinksklick: Einstellungen öffnen|r")
	GameTooltip:AddLine("|cffaaaaaaRechtsklick: Status im Chat anzeigen|r")
	if canDrag then
		GameTooltip:AddLine("|cffaaaaaaLinksklick ziehen: Symbol verschieben|r")
	end
	GameTooltip:Show()
end

local function HandleClick(mouseButton)
	local btn = (type(mouseButton) == "table" and mouseButton.buttonName) or mouseButton
	if btn == "RightButton" then
		Engine.PrintStatus()
	elseif Options and Options.Open then
		Options.Open()
	end
end

function MinimapMod.UpdatePosition()
	if button and not button.dragging then
		PlaceAtAngle(button, GetSavedAngle())
	end
end

function MinimapMod.SetShown(shown)
	if button then
		local visible = shown and true or false
		if visible then
			MinimapMod.UpdatePosition()
		end
		button:SetShown(visible)
	end
end

function MinimapMod.Refresh()
	if button then
		MinimapMod.UpdatePosition()
		button:SetShown(ShouldShow())
	end
end

function MinimapMod.Init()
	if not Minimap or button then
		return
	end

	local btn = CreateFrame("Button", BUTTON_NAME, Minimap)
	btn:SetSize(31, 31)
	btn:SetFrameStrata("MEDIUM")
	btn:SetFixedFrameStrata(true)
	btn:SetFrameLevel(8)
	btn:SetFixedFrameLevel(true)
	btn:SetHighlightTexture(136477) -- Interface\Minimap\UI-Minimap-ZoomButton-Highlight
	btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	btn:RegisterForDrag("LeftButton")

	local bg = btn:CreateTexture(nil, "BACKGROUND")
	bg:SetSize(24, 24)
	bg:SetTexture(136467) -- Interface\Minimap\UI-Minimap-Background
	bg:SetPoint("CENTER")
	btn.Background = bg

	local icon = btn:CreateTexture(nil, "ARTWORK")
	icon:SetSize(18, 18)
	icon:SetPoint("CENTER")
	icon:SetTexture(LOGO_TEXTURE)
	icon:SetTexCoord(0.04, 0.96, 0.04, 0.96)
	btn.Icon = icon

	local border = btn:CreateTexture(nil, "OVERLAY")
	border:SetSize(50, 50)
	border:SetTexture(136430) -- Interface\Minimap\MiniMap-TrackingBorder
	border:SetPoint("TOPLEFT", btn, "TOPLEFT")
	btn.Border = border

	btn:SetScript("OnClick", function(_, mouseButton)
		HandleClick(mouseButton)
	end)
	btn:SetScript("OnMouseDown", Press)
	btn:SetScript("OnMouseUp", Release)
	btn:SetScript("OnHide", function(self)
		if StopDrag(self) then
			MinimapMod.UpdatePosition()
		end
		Release(self)
	end)
	btn:SetScript("OnEnter", function(self)
		if not self.dragging then
			ShowTooltip(self, true)
		end
	end)
	btn:SetScript("OnLeave", function()
		if GameTooltip then
			GameTooltip:Hide()
		end
	end)
	btn:SetScript("OnDragStart", function(self)
		self.dragging = true
		self.dragAngle = GetSavedAngle()
		self:LockHighlight()
		if GameTooltip then
			GameTooltip:Hide()
		end
		self:SetScript("OnUpdate", FollowCursor)
	end)
	btn:SetScript("OnDragStop", function(self)
		local finalAngle = self.dragAngle
		StopDrag(self)
		if Engine.IsFiniteNumber(finalAngle) and Engine.db and type(Engine.db.options) == "table" then
			Engine.db.options.minimapAngle = finalAngle
		end
		MinimapMod.UpdatePosition()
	end)

	if Minimap.HookScript then
		Minimap:HookScript("OnSizeChanged", function()
			MinimapMod.UpdatePosition()
		end)
	end

	button = btn
	MinimapMod.Refresh()
end

function EnhancedGFX_OnAddonCompartmentClick(_, mouseButton)
	HandleClick(mouseButton)
end

function EnhancedGFX_OnAddonCompartmentEnter(_, menuButton)
	ShowTooltip(menuButton, false)
end

function EnhancedGFX_OnAddonCompartmentLeave()
	if GameTooltip then
		GameTooltip:Hide()
	end
end
