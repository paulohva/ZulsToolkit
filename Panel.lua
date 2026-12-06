--------------------------------------------------------------------------------
-- The collection's window (/zul, the minimap button, the AddOns menu): one row
-- per addon with its icon, name, version and state, a check box to turn it on
-- or off for this character, and buttons to open its window and options. An
-- addon that isn't installed gets a CurseForge button that shows its link.
--------------------------------------------------------------------------------

local _, ns = ...
local L = ns.L
local Collection = ns.Collection

local Panel = {}
ns.Panel = Panel

local WIDTH = 500
local ROW_HEIGHT = 54
local BUTTON_WIDTH = 78

local GREEN, ORANGE, GREY, RED = "|cff33dd33", "|cffff9933", "|cff999999", "|cffff5555"

local window
local rows = {}
local footer = {}

-- the state line of a row, coloured
local function StateText(state)
	if not state.exists then return RED .. L["Not installed"] .. "|r" end
	if state.loaded and state.enabled then return GREEN .. L["On"] .. "|r" end
	if state.loaded then return ORANGE .. L["Turns off on the next /reload"] .. "|r" end
	if not state.enabled then return GREY .. L["Off"] .. "|r" end
	if state.reason and state.reason ~= "DISABLED" then
		local why = _G["ADDON_" .. state.reason] or state.reason
		return RED .. L["Not loaded: %s"]:format(why) .. "|r"
	end
	return ORANGE .. L["Turns on on the next /reload"] .. "|r"
end

local function SmallButton(parent, text, onClick)
	local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	b:SetSize(BUTTON_WIDTH, 22)
	b:SetText(text)
	b:SetScript("OnClick", onClick)
	return b
end

local function ShowLink(entry)
	local box = footer.link
	box.label:SetText(L["%s on CurseForge (Ctrl+C to copy):"]:format(entry.title))
	box:SetText(Collection.URL(entry))
	box.url = box:GetText()
	box:Show()
	box:SetFocus()
	box:HighlightText()
	Panel.Refresh()
end

local function Row(i)
	if rows[i] then return rows[i] end
	local inset = window.Inset or window
	local row = CreateFrame("Frame", nil, inset)
	row:SetHeight(ROW_HEIGHT)
	row:SetPoint("LEFT", inset, "LEFT", 6, 0)
	row:SetPoint("RIGHT", inset, "RIGHT", -6, 0)

	row.Icon = row:CreateTexture(nil, "ARTWORK")
	row.Icon:SetSize(38, 38)
	row.Icon:SetPoint("LEFT", row, "LEFT", 2, 0)

	-- fixed columns, whatever the addon has: check box, Open, Options (or CurseForge)
	row.Options = SmallButton(row, L["Options"], function(self)
		window:Hide()
		Collection.Do("Options", self:GetParent().entry)
	end)
	row.Options:SetPoint("RIGHT", row, "RIGHT", 0, 0)
	row.Open = SmallButton(row, L["Open"], function(self)
		window:Hide()
		Collection.Do("Open", self:GetParent().entry)
	end)
	row.Open:SetPoint("RIGHT", row, "RIGHT", -(BUTTON_WIDTH + 4), 0)
	row.Get = SmallButton(row, "CurseForge", function(self) ShowLink(self:GetParent().entry) end)
	row.Get:SetPoint("RIGHT", row, "RIGHT", 0, 0)

	row.Check = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
	row.Check:SetSize(26, 26)
	row.Check:SetPoint("RIGHT", row, "RIGHT", -(BUTTON_WIDTH * 2 + 4 + 6), 0)
	row.Check:SetScript("OnClick", function(self)
		local entry = self:GetParent().entry
		if not ns.AddOns.SetEnabled(entry.addon, self:GetChecked()) then
			ns.Print(L["The game didn't let %s be turned on or off."]:format(entry.title))
		end
		Panel.Refresh()
	end)
	row.Check:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["On for this character"], 1, 1, 1)
		GameTooltip:AddLine(L["Takes effect on the next /reload."], nil, nil, nil, true)
		GameTooltip:Show()
	end)
	row.Check:SetScript("OnLeave", function() GameTooltip:Hide() end)

	row.Title = row:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	row.Title:SetPoint("TOPLEFT", row.Icon, "TOPRIGHT", 8, 1)
	row.Title:SetJustifyH("LEFT")
	row.Version = row:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
	row.Version:SetPoint("BOTTOMLEFT", row.Title, "BOTTOMRIGHT", 6, 0)
	row.What = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	row.What:SetPoint("TOPLEFT", row.Title, "BOTTOMLEFT", 0, -3)
	row.What:SetPoint("RIGHT", row.Check, "LEFT", -6, 0)
	row.What:SetJustifyH("LEFT")
	row.What:SetWordWrap(false)
	row.State = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	row.State:SetPoint("TOPLEFT", row.What, "BOTTOMLEFT", 0, -3)
	row.State:SetJustifyH("LEFT")

	-- the addon's notes from its .toc, on the icon
	row:EnableMouse(true)
	row:SetScript("OnEnter", function(self)
		local entry = self.entry
		GameTooltip:SetOwner(self.Icon, "ANCHOR_LEFT")
		GameTooltip:AddLine(entry.title, 1, 1, 1)
		GameTooltip:AddLine(ns.AddOns.Metadata(entry.addon, "Notes") or entry.what, nil, nil, nil, true)
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L["Command: %s"]:format(entry.command), 0.5, 0.8, 1)
		GameTooltip:Show()
	end)
	row:SetScript("OnLeave", function() GameTooltip:Hide() end)

	rows[i] = row
	return row
end

function Panel.Refresh()
	if not (window and window:IsShown()) then return end
	local inset = window.Inset or window
	local anyReload = false
	for i, entry in ipairs(Collection) do
		local row, state = Row(i), Collection.State(entry)
		row.entry = entry
		row:ClearAllPoints()
		row:SetPoint("TOPLEFT", inset, "TOPLEFT", 6, -4 - (i - 1) * ROW_HEIGHT)
		row:SetPoint("RIGHT", inset, "RIGHT", -6, 0)
		row.Icon:SetTexture(Collection.Icon(entry))
		row.Icon:SetDesaturated(not state.loaded)
		row.Title:SetText(entry.title)
		row.Version:SetText(state.version or "")
		row.What:SetText(entry.what)
		row.State:SetText(StateText(state))
		row.Check:SetShown(state.exists)
		row.Check:SetChecked(state.enabled and true or false)
		row.Open:SetShown(state.loaded and entry.open ~= nil)
		row.Options:SetShown(state.loaded and entry.options ~= nil)
		row.Get:SetShown(not state.exists)
		row:Show()
		anyReload = anyReload or ns.AddOns.NeedsReload(state)
	end

	-- below the list: the reload button when something changes on /reload, the link box when asked
	local y = -4 - #Collection * ROW_HEIGHT - 6
	footer.reload:SetShown(anyReload)
	if anyReload then
		footer.reload:ClearAllPoints()
		footer.reload:SetPoint("TOPRIGHT", inset, "TOPRIGHT", -6, y)
		footer.reloadText:Show()
		y = y - 30
	else
		footer.reloadText:Hide()
	end
	if footer.link:IsShown() then
		footer.link.label:ClearAllPoints()
		footer.link.label:SetPoint("TOPLEFT", inset, "TOPLEFT", 12, y)
		footer.link:ClearAllPoints()
		footer.link:SetPoint("TOPLEFT", footer.link.label, "BOTTOMLEFT", 4, -4)
		footer.link:SetPoint("RIGHT", inset, "RIGHT", -12, 0)
		footer.link.label:Show()
		y = y - 44
	else
		footer.link.label:Hide()
	end
	-- title bar and help line above the list (the inset starts ~64 below the top), a border below it
	window:SetHeight(64 + 8 - y)
end

local function BuildFooter(inset)
	footer.reload = SmallButton(inset, L["Reload"], function() ReloadUI() end)
	footer.reload:SetWidth(110)
	footer.reloadText = inset:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	footer.reloadText:SetPoint("RIGHT", footer.reload, "LEFT", -8, 0)
	footer.reloadText:SetText(L["Changes take effect on the next /reload."])

	local box = CreateFrame("EditBox", nil, inset, "InputBoxTemplate")
	box:SetHeight(20)
	box:SetAutoFocus(false)
	box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
	box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
	-- read only: whatever is typed, the link comes back
	box:SetScript("OnTextChanged", function(self, user)
		if user and self.url then
			self:SetText(self.url)
			self:HighlightText()
		end
	end)
	box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
	box.label = inset:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
	box.label:SetJustifyH("LEFT")
	box:Hide()
	footer.link = box
end

local function Build()
	window = CreateFrame("Frame", "ZulsToolkitFrame", UIParent, "ButtonFrameTemplate")
	window:SetSize(WIDTH, 300)
	window:SetFrameStrata("DIALOG")
	window:SetToplevel(true)
	window:SetClampedToScreen(true)
	window:SetMovable(true)
	window:EnableMouse(true)
	window:RegisterForDrag("LeftButton")
	window:SetScript("OnDragStart", window.StartMoving)
	window:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local point, _, relativePoint, x, y = self:GetPoint(1)
		ns.db.windowPos = { point, relativePoint, x, y }
	end)
	local pos = ns.db.windowPos
	if pos then
		window:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
	else
		window:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
	end

	if window.SetTitle then window:SetTitle(ns.NAME)
	elseif window.TitleText then window.TitleText:SetText(ns.NAME) end
	if window.SetPortraitToAsset then pcall(window.SetPortraitToAsset, window, ns.PORTRAIT) end
	if ButtonFrameTemplate_HideButtonBar then pcall(ButtonFrameTemplate_HideButtonBar, window) end

	local help = window:CreateFontString(nil, "ARTWORK", "GameFontNormal")
	help:SetPoint("LEFT", window, "TOPLEFT", 64, -43)
	help:SetPoint("RIGHT", window, "TOPRIGHT", -34, -43)
	help:SetJustifyH("LEFT")
	help:SetWordWrap(false)
	help:SetText(L["The collection:"])

	-- a small, quiet gear under the title bar, as in Keep Tracking: the toolkit's options
	local gear = CreateFrame("Button", nil, window)
	gear:SetSize(16, 16)
	gear:SetPoint("TOPRIGHT", window, "TOPRIGHT", -12, -35)
	local gearIcon = gear:CreateTexture(nil, "ARTWORK")
	gearIcon:SetAllPoints()
	if not (gearIcon.SetAtlas and pcall(gearIcon.SetAtlas, gearIcon, "QuestLog-icon-setting")) then
		gearIcon:SetTexture("Interface\\Buttons\\UI-OptionsButton")
	end
	gearIcon:SetDesaturated(true)
	gear:SetAlpha(0.45)
	gear:SetScript("OnClick", function()
		window:Hide()
		ns.Options.Open()
	end)
	gear:SetScript("OnEnter", function(self)
		self:SetAlpha(1)
		gearIcon:SetDesaturated(false)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Options..."], 1, 1, 1)
		GameTooltip:Show()
	end)
	gear:SetScript("OnLeave", function(self)
		self:SetAlpha(0.45)
		gearIcon:SetDesaturated(true)
		GameTooltip:Hide()
	end)

	-- the template's close button uses HideUIPanel, protected in combat: hide directly
	local close = window.CloseButton or _G["ZulsToolkitFrameCloseButton"]
	if close then close:SetScript("OnClick", function() window:Hide() end) end

	BuildFooter(window.Inset or window)
	window:SetScript("OnShow", Panel.Refresh)
	window:SetScript("OnHide", function() footer.link:Hide() end)
	tinsert(UISpecialFrames, "ZulsToolkitFrame")
	window:Hide()
end

function Panel.Toggle()
	if not ns.db then return end
	if not window then Build() end
	window:SetShown(not window:IsShown())
end

-- an addon loaded on demand, or one turned on or off elsewhere: the window follows
ns.Listen("ADDON_LOADED", function() Panel.Refresh() end)
