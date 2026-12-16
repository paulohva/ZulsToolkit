--------------------------------------------------------------------------------
-- The collection: one entry per addon, data only. Adding an addon to the
-- toolkit is one more entry here (and its slug in .pkgmeta's
-- optional-dependencies).
--
--   addon    : the addon's folder (its .toc name)
--   title    : its name, as on CurseForge and in the game
--   short    : the shortcut after /zul (its own slash command, without the /)
--   command  : its own slash command, shown in the lists
--   slash    : its SlashCmdList key
--   open     : what to pass to its slash command to open its window (nil: no window)
--   options  : what to pass to open its options (nil: no options page)
--   minimap  : global names of its minimap buttons (grouped by the toolkit's)
--   slug     : its CurseForge slug
--   what     : one line about it
--   unlisted : not published yet: in the lists only when it's installed, with its line
--              (Notes) and icon (IconTexture) from its own .toc
--   external : another author's addon the toolkit knows how to open: never mentioned
--              while it isn't installed; installed, it's offered in the options ("Other
--              addons") and joins the collection only when ticked there. Line and icon
--              from its own .toc, as unlisted ones.
--------------------------------------------------------------------------------

local _, ns = ...
local L = ns.L

local Collection = {
	{
		addon = "TurnInTotals",
		title = "Turn-in Totals",
		short = "tit",
		command = "/tit",
		slash = "TURNINTOTALS",
		options = "",
		slug = "turn-in-totals",
		what = L["XP and gold of the quests ready to turn in, above the quest log."],
	},
	{
		addon = "KeepTracking",
		title = "Keep Tracking",
		short = "ktr",
		command = "/ktr",
		slash = "KEEPTRACKING",
		open = "",
		options = "options",
		slug = "keeptracking",
		what = L["Keeps the tracking you choose (Find Herbs, Find Minerals...) on."],
	},
	{
		addon = "DemonGrimoire",
		title = "DemonGrimoire",
		short = "dg",
		command = "/dg",
		slash = "DEMONGRIMOIRE",
		open = "",
		slug = "demongrimoire",
		what = L["Every demon's spells and ranks, without summoning them."],
	},
	{
		addon = "ForeverSurvivalBuffs",
		title = "ForeverSurvivalBuffs",
		short = "fsb",
		command = "/fsb",
		slash = "FOREVERSURVIVALBUFFS",
		open = "",
		options = "options",
		minimap = { "ForeverSurvivalBuffsMinimapButton" },
		slug = "foreversurvivalbuffs",
		what = L["Reminds you of the buffs you're missing: Well Fed, camp, class buffs..."],
	},
	{
		addon = "Refine",
		title = "Refine",
		short = "refine",
		command = "/refine",
		slash = "REFINE",
		open = "ignored",
		slug = "refine",
		what = L["A spellbook button that puts the highest rank of each spell on your bars."],
	},
	{
		addon = "GoldGuide",
		title = "GoldGuide",
		short = "gg",
		command = "/goldguide",
		slash = "GOLDGUIDE",
		open = "",
		options = "opcoes",
		minimap = { "GoldGuideMinimapButton" },
		unlisted = true,
	},
	{
		addon = "WellGeared",
		title = "Well Geared",
		short = "wellgeared",
		command = "/wellgeared",
		slash = "WELLGEARED",
		open = "",
		options = "options",
		minimap = { "WellGearedMinimapButton" },
		unlisted = true,
	},

	-- other authors' addons (see "external" above)
	{
		addon = "EasyRecipe",
		title = "EasyRecipe",
		short = "ezr",
		command = "/ezr",
		slash = "EASYRECIPE",
		open = "book",
		options = "config",
		minimap = { "LibDBIcon10_EasyRecipe" }, -- its LibDBIcon button
		external = true,
	},
}
ns.Collection = Collection

-- the other authors' addons that are installed, in this order: in the collection only when chosen
Collection.External = {}

-- an unlisted or external addon that isn't installed isn't anywhere at all;
-- an external one waits in Collection.External until it's chosen (on login)
for i = #Collection, 1, -1 do
	local entry = Collection[i]
	if entry.unlisted or entry.external then
		local installed = ns.AddOns.Exists(entry.addon)
		if installed then entry.what = ns.AddOns.Metadata(entry.addon, "Notes") or "" end
		if entry.external or not installed then table.remove(Collection, i) end
		if entry.external and installed then table.insert(Collection.External, 1, entry) end
	end
end

local byShort = {}
local function Reindex()
	for short in pairs(byShort) do byShort[short] = nil end
	for _, entry in ipairs(Collection) do byShort[entry.short] = entry end
end
Reindex()

function Collection.IsChosen(entry)
	return ns.db and ns.db.external and ns.db.external[entry.addon] and true or false
end

-- an external addon in or out of the collection (the options' "Other addons")
function Collection.SetExternal(entry, on)
	ns.db.external = ns.db.external or {}
	ns.db.external[entry.addon] = on and true or nil
	local at
	for i, e in ipairs(Collection) do if e == entry then at = i end end
	if on and not at then
		table.insert(Collection, entry)
	elseif not on and at then
		table.remove(Collection, at)
	end
	Reindex()
	if ns.Minimap and ns.Minimap.Regroup then ns.Minimap.Regroup() end
	if ns.Panel then ns.Panel.Refresh() end
end

-- after the saved data is read (Core's login listener runs first): the chosen ones join
ns.Listen("LOGIN", function()
	ns.db.external = ns.db.external or {}
	for _, entry in ipairs(Collection.External) do
		if ns.db.external[entry.addon] then table.insert(Collection, entry) end
	end
	Reindex()
end)

function Collection.Find(short)
	return short and byShort[short:lower()]
end

function Collection.URL(entry)
	return "https://www.curseforge.com/wow/addons/" .. entry.slug
end

-- the addon's icon, from the toolkit's own copy (Media/Collection/<addon>.tga, the same as
-- the addon's Media/Icon.tga): shown whether it's installed or not, and still there when its
-- folder goes away with the game open. When an addon's icon changes, copy it here too.
function Collection.Icon(entry)
	if entry.unlisted or entry.external then
		return ns.AddOns.Metadata(entry.addon, "IconTexture") or "Interface\\Icons\\INV_Misc_QuestionMark"
	end
	return "Interface\\AddOns\\ZulsToolkit\\Media\\Collection\\" .. entry.addon
end

-- puts the addon's icon on a texture. The game's own icons (Interface\Icons, or a file ID)
-- have a dark border drawn in: cut off, so they line up with the collection's, painted to the edge.
function Collection.SetIcon(texture, entry)
	local icon = Collection.Icon(entry)
	texture:SetTexture(icon)
	local gameIcon = type(icon) == "number" or (type(icon) == "string" and icon:lower():find("^interface[\\/]icons[\\/]") ~= nil)
	if gameIcon then
		texture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	else
		texture:SetTexCoord(0, 1, 0, 1)
	end
end

function Collection.State(entry)
	return ns.AddOns.State(entry.addon)
end

-- runs the addon's own slash command with these arguments; false + a message
-- when it can't (not running, or it doesn't answer to that command any more)
function Collection.Run(entry, args)
	local state = Collection.State(entry)
	if not state.loaded then
		return false, (state.exists and L["%s isn't loaded: /zul shows the collection."]
			or L["%s isn't installed: /zul shows the collection."]):format(entry.title)
	end
	local fn = SlashCmdList and SlashCmdList[entry.slash]
	if type(fn) ~= "function" then
		return false, L["%s doesn't answer to %s any more."]:format(entry.title, entry.command)
	end
	local ok, err = pcall(fn, args or "")
	if not ok then geterrorhandler()(err) end
	return true
end

-- an addon without a window opens its options, and one without options its window
function Collection.Open(entry)
	if entry.open ~= nil then return Collection.Run(entry, entry.open) end
	if entry.options ~= nil then return Collection.Options(entry) end
	return false
end

function Collection.Options(entry)
	if entry.options == nil then
		if entry.open ~= nil then return Collection.Run(entry, entry.open) end
		return false
	end
	if ns.InCombat() then return false, L["The options can't be opened in combat."] end
	return Collection.Run(entry, entry.options)
end

-- the same, saying in the chat what went wrong
function Collection.Do(action, entry)
	local ok, err = Collection[action](entry)
	if not ok and err then ns.Print(err) end
	return ok
end
