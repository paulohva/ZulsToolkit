--------------------------------------------------------------------------------
-- Minimap button: left-click opens the collection, right-click a menu with
-- each installed addon's window and options, drag to move it around the
-- minimap. /zul minimap shows or hides it. The same two clicks work from the
-- game's AddOns menu (addon compartment).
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

local function FillTooltip(tooltip)
	tooltip:AddLine(ns.NAME)
	tooltip:AddLine(L["Left-click: the collection"], 0.5, 0.5, 0.5)
	tooltip:AddLine(L["Right-click: each addon's window and options"], 0.5, 0.5, 0.5)
end

function Minimap_.OpenMenu(owner)
	if not (MenuUtil and MenuUtil.CreateContextMenu) then
		ns.Panel.Toggle()
		return
	end
	MenuUtil.CreateContextMenu(owner, function(_, root)
		root:CreateTitle(ns.NAME)
		for _, entry in ipairs(Collection) do
			if Collection.State(entry).loaded then
				if entry.open ~= nil and entry.options ~= nil then
					local sub = root:CreateButton(entry.title)
					sub:CreateButton(L["Open"], function() Collection.Do("Open", entry) end)
					sub:CreateButton(L["Options"], function() Collection.Do("Options", entry) end)
				else
					root:CreateButton(entry.title, function() Collection.Do("Open", entry) end)
				end
			end
		end
		root:CreateDivider()
		root:CreateButton(L["The collection"], function() ns.Panel.Toggle() end)
		root:CreateButton(SETTINGS or L["Options..."], function() ns.Options.Open() end)
		root:CreateButton(L["Hide minimap button"], function() Minimap_.SetShown(false) end)
	end)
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
		if mouse == "RightButton" then Minimap_.OpenMenu(self) else ns.Panel.Toggle() end
	end)
	button:SetScript("OnDragStart", function(self)
		GameTooltip:Hide()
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
	for _, child in ipairs(Minimap_.ChildButtons()) do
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

function ZulsToolkit_OnAddonCompartmentClick(_, mouse, menuButton)
	if mouse == "RightButton" then
		Minimap_.OpenMenu(menuButton or UIParent)
	else
		ns.Panel.Toggle()
	end
end

function ZulsToolkit_OnAddonCompartmentEnter(_, owner)
	GameTooltip:SetOwner(owner, "ANCHOR_LEFT")
	FillTooltip(GameTooltip)
	GameTooltip:Show()
end

function ZulsToolkit_OnAddonCompartmentLeave()
	GameTooltip:Hide()
end
