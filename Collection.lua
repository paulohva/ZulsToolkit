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
}
ns.Collection = Collection

-- an unlisted addon that isn't installed isn't in the collection at all
for i = #Collection, 1, -1 do
	local entry = Collection[i]
	if entry.unlisted then
		if ns.AddOns.Exists(entry.addon) then
			entry.what = ns.AddOns.Metadata(entry.addon, "Notes") or ""
		else
			table.remove(Collection, i)
		end
	end
end

local byShort = {}
for _, entry in ipairs(Collection) do byShort[entry.short] = entry end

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
	if entry.unlisted then
		return ns.AddOns.Metadata(entry.addon, "IconTexture") or "Interface\\Icons\\INV_Misc_QuestionMark"
	end
	return "Interface\\AddOns\\ZulsToolkit\\Media\\Collection\\" .. entry.addon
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
