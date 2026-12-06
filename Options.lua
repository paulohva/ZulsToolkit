--------------------------------------------------------------------------------
-- Options > AddOns > Zul's Toolkit: the minimap button, grouping the
-- collection's minimap buttons, and one line per installed addon with a
-- button to its options (or its window). Each addon keeps its own options
-- page: the toolkit only opens it.
-- Nothing here adds search tags or key binding rows: built from addon code
-- they taint the Options search (a lesson from Old Friends List).
--------------------------------------------------------------------------------

local _, ns = ...
local L = ns.L
local Collection = ns.Collection

local Options = {}
ns.Options = Options

local category

local function VarType()
	return Settings.VarType and Settings.VarType.Boolean or "boolean"
end

local function AddHeader(layout, text)
	if CreateSettingsListSectionHeaderInitializer then
		layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(text))
	end
end

local function AddCheckbox(key, name, tooltip, default, get, set)
	local setting = Settings.RegisterProxySetting(category, "ZulsToolkit_" .. key, VarType(), name, default, get, set)
	Settings.CreateCheckbox(category, setting, tooltip)
end

local function AddButton(layout, name, buttonText, onClick, tooltip)
	if not CreateSettingsButtonInitializer then return end
	layout:AddInitializer(CreateSettingsButtonInitializer(name, buttonText, onClick, tooltip, false))
end

local function Build()
	if not (Settings and Settings.RegisterVerticalLayoutCategory and Settings.RegisterAddOnCategory) then return end
	local layout
	category, layout = Settings.RegisterVerticalLayoutCategory(ns.NAME)
	local db = ns.db

	-- each piece on its own, so one API difference doesn't take the whole panel down
	local function Try(fn, ...)
		local ok, err = pcall(fn, ...)
		if not ok and db.debug then ns.Print("settings: %s", tostring(err)) end
	end

	Try(AddButton, layout, L["The collection"], L["Open"], function() ns.Panel.Toggle() end,
		L["The window with every addon of the collection: installed or not, on or off, and their windows and options."])

	Try(AddHeader, layout, L["Minimap"])
	Try(AddCheckbox, "minimap", L["Show minimap button"],
		L["Left-click opens the collection, right-click a menu with each addon's window and options."], true,
		function() return not db.minimapHidden end, function(value) ns.Minimap.SetShown(value, true) end)
	Try(AddCheckbox, "groupButtons", L["Group the collection's minimap buttons"],
		L["Hides the minimap buttons of the collection's addons (ForeverSurvivalBuffs has one): the toolkit's button opens them all. Their own settings don't change: untick this and their buttons come back."],
		false,
		function() return db.groupButtons end, function(value) ns.Minimap.SetGrouped(value) end)

	-- the installed addons, in the collection's order
	local any = false
	for _, entry in ipairs(Collection) do
		local state = Collection.State(entry)
		if state.loaded then
			if not any then
				Try(AddHeader, layout, L["Each addon's options"])
				any = true
			end
			local action = entry.options ~= nil and "Options" or "Open"
			Try(AddButton, layout, entry.title, action == "Options" and L["Options"] or L["Open"],
				function() Collection.Do(action, entry) end, entry.what)
		end
	end

	Settings.RegisterAddOnCategory(category)
end

ns.Listen("LOGIN", function() pcall(Build) end)

-- opens the panel; false when this client has no options panel for addons
function Options.Open()
	if not (category and Settings and Settings.OpenToCategory) then
		ns.Print(L["This game version has no options panel for addons."])
		return false
	end
	if ns.InCombat() then
		ns.Print(L["The options can't be opened in combat."])
		return false
	end
	local id = category.GetID and category:GetID() or category.ID
	return pcall(Settings.OpenToCategory, id) and true or false
end
