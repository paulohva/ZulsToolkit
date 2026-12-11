--------------------------------------------------------------------------------
-- Minimap button: left-click opens the bar with the collection's addons,
-- right-click the toolkit's options, drag to move it around the minimap.
-- /zul minimap shows or hides it. In the game's AddOns menu (addon
-- compartment), left-click opens the collection's window, right-click the
-- options.
--
-- Grouping: with "Group the collection's minimap buttons" on, the minimap
-- buttons of the collection's addons are made invisible and unclickable (alpha
-- 0, no mouse). Never hidden: whether they are shown stays their addon's own
-- setting, so turning grouping off (or removing the toolkit) brings them back
-- as they were.
--------------------------------------------------------------------------------

local _, ns = ...
local L = ns.L
local Collection = ns.Collection

local Minimap_ = {}
ns.Minimap = Minimap_

local button

-- the centre of the border ring's opening, from the button's top-left corner, and the icon's size
local RING_X, RING_Y = 17.8, -16.7
local ICON_SIZE = 22

local function SetAngle(angle)
	ns.db.minimapAngle = angle
	local rad = math.rad(angle)
	local radius = (Minimap:GetWidth() / 2) + 5
	button:ClearAllPoints()
	button:SetPoint("CENTER", Minimap, "CENTER", math.cos(rad) * radius, math.sin(rad) * radius)
end

local function OnDragUpdate()
	local mx, my = Minimap:GetCenter()
	local scale = Minimap:GetEffectiveScale()
	local cx, cy = GetCursorPosition()
	cx, cy = cx / scale, cy / scale
	SetAngle(math.deg(math.atan2(cy - my, cx - mx)))
end

local function FillTooltip(tooltip, compartment)
	tooltip:AddLine(ns.NAME)
	if compartment then
		tooltip:AddLine(L["Left-click: the collection"], 0.5, 0.5, 0.5)
	else
		tooltip:AddLine(L["Left-click: the collection's addons"], 0.5, 0.5, 0.5)
	end
	tooltip:AddLine(L["Right-click: options"], 0.5, 0.5, 0.5)
end

--------------------------------------------------------------------------------
-- The bar (as MinimapButtonButton does): left-click on the button opens a row
-- of icons beside it, one per addon of the collection that is running. Left-
-- click on an icon opens the addon, right-click its options (its window when it
-- has no options page). The bar grows towards the middle of the screen and
-- closes after a click, on Escape, or with another click on the button.
--------------------------------------------------------------------------------

-- sizes in pixels: each icon, the space between icons, the margin inside the bar's border
local BAR_ICON, BAR_GAP, BAR_PAD = 28, 7, 10
local bar
local barIcons = {}

local function IconTooltip(self)
	local entry = self.entry
	GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
	GameTooltip:AddLine(entry.title, 1, 1, 1)
	if entry.what and entry.what ~= "" then GameTooltip:AddLine(entry.what, nil, nil, nil, true) end
	if entry.open ~= nil then GameTooltip:AddLine(L["Left-click: open"], 0.5, 0.5, 0.5) end
	if entry.options ~= nil then GameTooltip:AddLine(L["Right-click: options"], 0.5, 0.5, 0.5) end
	GameTooltip:Show()
end

local function BarIcon(i)
	if barIcons[i] then return barIcons[i] end
	local b = CreateFrame("Button", nil, bar)
	b:SetSize(BAR_ICON, BAR_ICON)
	b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	b.Icon = b:CreateTexture(nil, "ARTWORK")
	b.Icon:SetAllPoints()
	-- an action bar button's look: its frame around the icon (64 px for a 36 px button),
	-- pressed and highlighted like one
	local frame = b:CreateTexture(nil, "OVERLAY")
	frame:SetTexture("Interface\\Buttons\\UI-Quickslot2")
	frame:SetSize(BAR_ICON * 64 / 36, BAR_ICON * 64 / 36)
	frame:SetPoint("CENTER", b, "CENTER", 0, 0)
	b:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
	b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
	b:SetScript("OnClick", function(self, mouse)
		GameTooltip:Hide()
		bar:Hide()
		Collection.Do(mouse == "RightButton" and "Options" or "Open", self.entry)
	end)
	b:SetScript("OnEnter", IconTooltip)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	barIcons[i] = b
	return b
end

local function BuildBar()
	local template = BackdropTemplateMixin and "BackdropTemplate" or nil
	bar = CreateFrame("Frame", "ZulsToolkitMinimapBar", UIParent, template)
	bar:SetFrameStrata("HIGH")
	bar:SetHeight(BAR_ICON + BAR_PAD * 2)
	bar:EnableMouse(true) -- clicks between the icons don't fall through to the world
	if bar.SetBackdrop then
		bar:SetBackdrop({
			bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
			edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
			tile = true, tileSize = 16, edgeSize = 12,
			insets = { left = 3, right = 3, top = 3, bottom = 3 },
		})
		bar:SetBackdropColor(0, 0, 0, 0.85)
		bar:SetBackdropBorderColor(0.6, 0.6, 0.6)
	end
	bar:Hide()
	tinsert(UISpecialFrames, "ZulsToolkitMinimapBar") -- Escape closes it
end

-- the addons on the bar: the ones running now
local function BarEntries()
	local list = {}
	for _, entry in ipairs(Collection) do
		if Collection.State(entry).loaded and (entry.open ~= nil or entry.options ~= nil) then
			table.insert(list, entry)
		end
	end
	return list
end

function Minimap_.ToggleBar()
	if not button then return end
	if bar and bar:IsShown() then
		bar:Hide()
		return
	end
	local entries = BarEntries()
	if #entries == 0 then
		ns.Print(L["None of the collection's addons is on: /zul shows the collection."])
		return
	end
	if not bar then BuildBar() end
	local x = BAR_PAD
	for i, entry in ipairs(entries) do
		local b = BarIcon(i)
		b.entry = entry
		Collection.SetIcon(b.Icon, entry)
		b:ClearAllPoints()
		b:SetPoint("LEFT", bar, "LEFT", x, 0)
		b:Show()
		x = x + BAR_ICON + BAR_GAP
	end
	for i = #entries + 1, #barIcons do barIcons[i]:Hide() end
	bar:SetWidth(x - BAR_GAP + BAR_PAD)
	-- towards the middle of the screen: on the right half of the screen, to the button's left
	bar:ClearAllPoints()
	local centre = button:GetCenter()
	if centre and centre > (UIParent:GetWidth() / 2) then
		bar:SetPoint("RIGHT", button, "LEFT", -2, -1)
	else
		bar:SetPoint("LEFT", button, "RIGHT", 2, -1)
	end
	bar:Show()
end

function Minimap_.BarShown()
	return bar ~= nil and bar:IsShown()
end

local function Build()
	button = CreateFrame("Button", "ZulsToolkitMinimapButton", Minimap)
	button:SetSize(31, 31)
	button:SetFrameStrata("MEDIUM")
	button:SetFrameLevel(8)
	button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
	button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	button:RegisterForDrag("LeftButton")

	-- the ring's opening isn't centred on the 31x31 button: icon and background are centred on it
	local background = button:CreateTexture(nil, "BACKGROUND")
	background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
	background:SetSize(ICON_SIZE + 2, ICON_SIZE + 2)
	background:SetPoint("CENTER", button, "TOPLEFT", RING_X, RING_Y)

	local icon = button:CreateTexture(nil, "ARTWORK")
	icon:SetTexture(ns.MINIMAP_ICON)
	icon:SetSize(ICON_SIZE, ICON_SIZE)
	icon:SetPoint("CENTER", button, "TOPLEFT", RING_X, RING_Y)
	if icon.SetMask then pcall(icon.SetMask, icon, "Interface\\CharacterFrame\\TempPortraitAlphaMask") end

	local border = button:CreateTexture(nil, "OVERLAY")
	border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	border:SetSize(53, 53)
	border:SetPoint("TOPLEFT")

	button:SetScript("OnClick", function(self, mouse)
		GameTooltip:Hide()
		if mouse == "RightButton" then
			if bar then bar:Hide() end
			ns.Options.Open()
		else
			Minimap_.ToggleBar()
		end
	end)
	button:SetScript("OnDragStart", function(self)
		GameTooltip:Hide()
		if bar then bar:Hide() end
		self:SetScript("OnUpdate", OnDragUpdate)
	end)
	button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
	button:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		FillTooltip(GameTooltip)
		GameTooltip:Show()
	end)
	button:SetScript("OnLeave", function() GameTooltip:Hide() end)
	button:SetScript("OnMouseDown", function() icon:SetSize(ICON_SIZE - 2, ICON_SIZE - 2) end)
	button:SetScript("OnMouseUp", function() icon:SetSize(ICON_SIZE, ICON_SIZE) end)

	SetAngle(ns.db.minimapAngle or 200)
end

-- quiet: no chat message (when toggled from the options panel)
function Minimap_.SetShown(show, quiet)
	ns.db.minimapHidden = not show
	if show and not button then Build() end
	if button then button:SetShown(show) end
	if not show and bar then bar:Hide() end
	if not show and not quiet then ns.Print(L["Minimap button hidden. /zul minimap brings it back."]) end
end

function Minimap_.IsShown()
	return button ~= nil and button:IsShown()
end

--------------------------------------------------------------------------------
-- Grouping the collection's minimap buttons
--------------------------------------------------------------------------------

local grouped = {} -- [frame] = its mouse state before we took it
local ticker

-- the collection's minimap button frames: name -> frame (nil while not made yet)
function Minimap_.ChildButtons()
	local list = {}
	for _, entry in ipairs(Collection) do
		for _, name in ipairs(entry.minimap or {}) do
			table.insert(list, { name = name, frame = _G[name] })
		end
	end
	return list
end

local function ApplyGrouping()
	local missing = false
	local children = Minimap_.ChildButtons()
	-- a button whose addon left the collection (another author's, unticked): back as it was
	local current = {}
	for _, child in ipairs(children) do if child.frame then current[child.frame] = true end end
	for f, mouse in pairs(grouped) do
		if not current[f] then
			f:SetAlpha(1)
			f:EnableMouse(mouse)
			grouped[f] = nil
		end
	end
	for _, child in ipairs(children) do
		local f = child.frame
		if not f then
			missing = true
		elseif not (f.IsProtected and f:IsProtected()) then
			if ns.db.groupButtons and not grouped[f] then
				grouped[f] = f:IsMouseEnabled()
				f:SetAlpha(0)
				f:EnableMouse(false)
			elseif not ns.db.groupButtons and grouped[f] ~= nil then
				f:SetAlpha(1)
				f:EnableMouse(grouped[f])
				grouped[f] = nil
			end
		end
	end
	-- an addon may make its button later (shown again with its own command): look now and then while grouping
	if ns.db.groupButtons and missing then
		if not ticker then ticker = C_Timer.NewTicker(5, ApplyGrouping) end
	elseif ticker then
		ticker:Cancel()
		ticker = nil
	end
end

-- the collection changed (another author's addon ticked or unticked in the options)
function Minimap_.Regroup()
	ApplyGrouping()
	if bar and bar:IsShown() then bar:Hide() end
end

function Minimap_.SetGrouped(on)
	ns.db.groupButtons = on and true or false
	ApplyGrouping()
	-- the toolkit's button is the way to the grouped addons: make sure it's there
	if on and ns.db.minimapHidden then
		Minimap_.SetShown(true, true)
		if Settings and Settings.NotifyUpdate then pcall(Settings.NotifyUpdate, "ZulsToolkit_minimap") end
	end
end

ns.Listen("LOGIN", function()
	if not Minimap then return end
	if not ns.db.minimapHidden then Build() end
	-- the other addons make their buttons on login too: once they're done
	C_Timer.After(1, ApplyGrouping)
end)

ns.Listen("PLAYER_ENTERING_WORLD", function()
	if ns.db and ns.db.groupButtons then ApplyGrouping() end
end)

--------------------------------------------------------------------------------
-- The game's AddOns menu (named in the .toc)
--------------------------------------------------------------------------------

-- a menu entry has no room for the bar: left-click opens the collection's window
function ZulsToolkit_OnAddonCompartmentClick(_, mouse)
	if mouse == "RightButton" then
		ns.Options.Open()
	else
		ns.Panel.Toggle()
	end
end

function ZulsToolkit_OnAddonCompartmentEnter(_, owner)
	GameTooltip:SetOwner(owner, "ANCHOR_LEFT")
	FillTooltip(GameTooltip, true)
	GameTooltip:Show()
end

function ZulsToolkit_OnAddonCompartmentLeave()
	GameTooltip:Hide()
end
