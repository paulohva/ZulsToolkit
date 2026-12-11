--------------------------------------------------------------------------------
-- Options > AddOns > Zul's Toolkit: the minimap button, grouping the
-- collection's minimap buttons, the other authors' addons to bring in (only the
-- supported ones that are installed), and a button to the window of each
-- installed addon that has no options page (DemonGrimoire, Refine).
--
-- The category is made as this file loads and shared as the global
-- ZulsToolkit_SettingsCategory: the collection's addons that have options put
-- their page under it when they find it (each has "## OptionalDeps:
-- ZulsToolkit", so the toolkit loads first), and on their own otherwise. The
-- toolkit's own controls are added on login, once its saved data is read.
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

local layout

-- the category, empty, right away
local function Register()
	if not (Settings and Settings.RegisterVerticalLayoutCategory and Settings.RegisterAddOnCategory) then return end
	category, layout = Settings.RegisterVerticalLayoutCategory(ns.NAME)
	Settings.RegisterAddOnCategory(category)
	ZulsToolkit_SettingsCategory = category
end
pcall(Register)

local function Build()
	if not (category and layout) then return end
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
		L["Left-click opens a bar with the collection's addons (left-click on one opens it, right-click its options); right-click opens these options."], true,
		function() return not db.minimapHidden end, function(value) ns.Minimap.SetShown(value, true) end)
	Try(AddCheckbox, "groupButtons", L["Group the collection's minimap buttons"],
		L["Hides the minimap buttons of the collection's addons (ForeverSurvivalBuffs and GoldGuide have one): the toolkit's bar opens them all. Their own settings don't change: untick this and their buttons come back."],
		false,
		function() return db.groupButtons end, function(value) ns.Minimap.SetGrouped(value) end)

	-- other authors' addons the toolkit supports, only those installed: each one chosen by hand
	if #Collection.External > 0 then
		Try(AddHeader, layout, L["Other addons"])
		for _, entry in ipairs(Collection.External) do
			Try(AddCheckbox, "external_" .. entry.addon, L["Show %s in the toolkit"]:format(entry.title),
				L["%s isn't part of Zul's Toolkit: ticked, it's in the minimap bar and the collection's window, and its minimap button is grouped with the others."]:format(entry.title),
				false,
				function() return Collection.IsChosen(entry) end, function(value) Collection.SetExternal(entry, value) end)
		end
	end

	-- the installed addons without an options page (the others are pages under this one)
	local any = false
	for _, entry in ipairs(Collection) do
		if entry.options == nil and entry.open ~= nil and Collection.State(entry).loaded then
			if not any then
				Try(AddHeader, layout, L["Each addon's window"])
				any = true
			end
			Try(AddButton, layout, entry.title, L["Open"], function() Collection.Do("Open", entry) end, entry.what)
		end
	end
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
