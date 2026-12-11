--------------------------------------------------------------------------------
-- /zul: the collection's window, its list in the chat, and shortcuts to each
-- addon's own command (/zul ktr options = /ktr options). The addons' own
-- commands stay as they are.
--------------------------------------------------------------------------------

local _, ns = ...
local L = ns.L
local Collection = ns.Collection

local GREEN, ORANGE, GREY, RED, YELLOW = "|cff33dd33", "|cffff9933", "|cff999999", "|cffff5555", "|cffffd100"

local function StateWord(state)
	if not state.exists then return RED .. L["not installed"] .. "|r" end
	if state.loaded and state.enabled then return GREEN .. L["on"] .. "|r" end
	if state.loaded then return ORANGE .. L["off after /reload"] .. "|r" end
	if not state.enabled then return GREY .. L["off"] .. "|r" end
	return ORANGE .. L["on after /reload"] .. "|r"
end

local function List()
	ns.Print(L["the collection:"])
	for _, entry in ipairs(Collection) do
		local state = Collection.State(entry)
		local name = state.version and (entry.title .. " " .. state.version) or entry.title
		local tail = state.exists and entry.command or Collection.URL(entry)
		print(("  %s  %s  %s"):format(YELLOW .. name .. "|r", StateWord(state), tail))
	end
end

local function Help()
	ns.Print(L["commands:"])
	print("  /zul  " .. L["the collection's window"])
	print("  /zul list  " .. L["the collection in the chat"])
	print("  /zul options  " .. L["the toolkit's options"])
	print("  /zul minimap  " .. L["show or hide the minimap button"])
	print("  /zul diag  " .. L["what the toolkit sees (for bug reports)"])
	local shorts = {}
	for _, entry in ipairs(Collection) do table.insert(shorts, entry.short) end
	print(("  /zul <%s> ...  %s"):format(table.concat(shorts, "|"), L["the same as the addon's own command"]))
end

local function Yes(v) return v and (GREEN .. "yes|r") or (RED .. "no|r") end

local function Diag()
	local version = ns.AddOns.Metadata("ZulsToolkit", "Version") or "?"
	ns.Print("diag, version %s, client %s (%s)", version, tostring((GetBuildInfo())), tostring(select(4, GetBuildInfo())))
	print(YELLOW .. "API|r")
	local api = ns.AddOns.API()
	local names = {}
	for name in pairs(api) do table.insert(names, name) end
	table.sort(names)
	for _, name in ipairs(names) do print(("  %s: %s"):format(name, Yes(api[name]))) end
	print(("  Settings: %s   MenuUtil: %s   UnitName: %s"):format(Yes(Settings and Settings.RegisterVerticalLayoutCategory),
		Yes(MenuUtil and MenuUtil.CreateContextMenu), tostring((UnitName("player")))))

	print(YELLOW .. "Addons|r")
	for _, entry in ipairs(Collection) do
		local s = Collection.State(entry)
		print(("  %s: exists %s, loaded %s, enabled %s, reason %s, version %s, %s %s"):format(entry.addon,
			Yes(s.exists), Yes(s.loaded), Yes(s.enabled), tostring(s.reason), tostring(s.version),
			entry.command, Yes(SlashCmdList and type(SlashCmdList[entry.slash]) == "function")))
	end

	if #Collection.External > 0 then
		print(YELLOW .. "Other addons|r")
		for _, entry in ipairs(Collection.External) do
			print(("  %s: chosen %s"):format(entry.addon, Yes(Collection.IsChosen(entry))))
		end
	end

	print(YELLOW .. "Minimap|r")
	print(("  own button: %s, grouping: %s"):format(Yes(ns.Minimap.IsShown()), Yes(ns.db.groupButtons)))
	for _, child in ipairs(ns.Minimap.ChildButtons()) do
		local f = child.frame
		if f then
			print(("  %s: shown %s, alpha %.2f, mouse %s, protected %s"):format(child.name, Yes(f:IsShown()),
				f:GetAlpha(), Yes(f:IsMouseEnabled()), Yes(f.IsProtected and f:IsProtected())))
		else
			print(("  %s: %s"):format(child.name, GREY .. "not made" .. "|r"))
		end
	end
end

local COMMANDS = {
	[""] = function() ns.Panel.Toggle() end,
	list = List,
	options = function() ns.Options.Open() end,
	config = function() ns.Options.Open() end,
	minimap = function() ns.Minimap.SetShown(not ns.Minimap.IsShown()) end,
	diag = Diag,
	help = Help,
	["?"] = Help,
}

SLASH_ZULSTOOLKIT1 = "/zul"
SLASH_ZULSTOOLKIT2 = "/zulstoolkit"
SlashCmdList.ZULSTOOLKIT = function(msg)
	if not ns.db then return end
	local cmd, rest = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
	cmd = (cmd or ""):lower()
	local fn = COMMANDS[cmd]
	if fn then return fn() end
	local entry = Collection.Find(cmd)
	if entry then
		local ok, err = Collection.Run(entry, rest)
		if not ok and err then ns.Print(err) end
		return
	end
	Help()
end
