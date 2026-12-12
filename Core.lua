--------------------------------------------------------------------------------
-- Zul's Toolkit: core (namespace, printing, saved data, events) and the
-- addon state of each addon of the collection.
--
-- The toolkit never changes the addons of the collection: it only reads their
-- state with the game's AddOns API, calls their slash commands
-- (SlashCmdList) and, when asked to group the minimap buttons, makes their
-- minimap button invisible from the outside.
--------------------------------------------------------------------------------

local ADDON, ns = ...
local L = ns.L

ns.NAME = "Zul's Toolkit"
ns.ACCENT = "ffd100" -- Blizzard gold
ns.ICON = "Interface\\AddOns\\ZulsToolkit\\Media\\Icon"
-- the window's round portrait only shows the middle of its texture: the logo smaller, on its own background
ns.PORTRAIT = "Interface\\AddOns\\ZulsToolkit\\Media\\Portrait"
-- the minimap button's ring hides the icon's edges: the logo a little smaller, centred
ns.MINIMAP_ICON = "Interface\\AddOns\\ZulsToolkit\\Media\\Minimap"

function ns.Print(fmt, ...)
	local msg = select("#", ...) > 0 and fmt:format(...) or tostring(fmt)
	DEFAULT_CHAT_FRAME:AddMessage("|cff" .. ns.ACCENT .. ns.NAME .. "|r: " .. msg)
end

-- calls fn(...) and returns its results, or nothing on error
function ns.Call(fn, ...)
	if type(fn) ~= "function" then return end
	local results = { pcall(fn, ...) }
	if not results[1] then return end
	return unpack(results, 2, table.maxn(results))
end

function ns.InCombat()
	return (InCombatLockdown and InCombatLockdown()) and true or false
end

--------------------------------------------------------------------------------
-- Events: ns.Listen("LOGIN", fn) and ns.Listen(event, fn)
--------------------------------------------------------------------------------

local listeners = {}
local events = CreateFrame("Frame")

function ns.Listen(event, fn)
	local name = event == "LOGIN" and "PLAYER_LOGIN" or event
	if not listeners[name] then
		listeners[name] = {}
		events:RegisterEvent(name)
	end
	table.insert(listeners[name], fn)
end

events:SetScript("OnEvent", function(_, event, ...)
	for _, fn in ipairs(listeners[event] or {}) do
		local ok, err = pcall(fn, ...)
		if not ok then geterrorhandler()(err) end
	end
end)

--------------------------------------------------------------------------------
-- Saved data
--------------------------------------------------------------------------------

local DEFAULTS = {
	minimapHidden = false,
	minimapAngle = 200,
	groupButtons = true,
}

-- first of the PLAYER_LOGIN listeners: the files after this one listen later
ns.Listen("LOGIN", function()
	ZulsToolkitDB = ZulsToolkitDB or {}
	ns.db = ZulsToolkitDB
	for key, value in pairs(DEFAULTS) do
		if ns.db[key] == nil then ns.db[key] = value end
	end
	-- grouping was off by default before 1.4.2 (saved as false, never chosen): on once, unless the
	-- toolkit's own button is hidden (then the bar is out of reach); ticked off later, it stays off
	if not ns.db.groupDefaultOn then
		ns.db.groupDefaultOn = true
		if not ns.db.minimapHidden then ns.db.groupButtons = true end
	end
end)

--------------------------------------------------------------------------------
-- The game's AddOns API, old and new names (WoW: Forever has C_AddOns, the
-- globals are a fallback). The old GetAddOnEnableState took the character first.
--------------------------------------------------------------------------------

local AddOns = {}
ns.AddOns = AddOns

local C = C_AddOns or {}
local GetInfo = C.GetAddOnInfo or GetAddOnInfo
local IsLoaded = C.IsAddOnLoaded or IsAddOnLoaded
local GetMetadata = C.GetAddOnMetadata or GetAddOnMetadata
local Enable = C.EnableAddOn or EnableAddOn
local Disable = C.DisableAddOn or DisableAddOn

local function EnableState(name, character)
	if C.GetAddOnEnableState then return ns.Call(C.GetAddOnEnableState, name, character) end
	if GetAddOnEnableState then return ns.Call(GetAddOnEnableState, character, name) end
end

function AddOns.API()
	return {
		C_AddOns = C_AddOns ~= nil,
		GetAddOnInfo = GetInfo ~= nil,
		IsAddOnLoaded = IsLoaded ~= nil,
		GetAddOnMetadata = GetMetadata ~= nil,
		EnableAddOn = Enable ~= nil,
		DisableAddOn = Disable ~= nil,
		GetAddOnEnableState = (C.GetAddOnEnableState or GetAddOnEnableState) ~= nil,
		ReloadUI = ReloadUI ~= nil,
	}
end

function AddOns.Metadata(name, field)
	local value = ns.Call(GetMetadata, name, field)
	if value == "" then return nil end
	return value
end

-- the character whose AddOns list we change (the one playing)
local function Character()
	return (UnitName("player"))
end

-- the addon is in the AddOns folder
function AddOns.Exists(name)
	if C.DoesAddOnExist then return ns.Call(C.DoesAddOnExist, name) and true or false end
	local _, title, _, _, reason = ns.Call(GetInfo, name)
	return title ~= nil and reason ~= "MISSING"
end

-- state of one addon:
--   exists  : in the AddOns folder
--   loaded  : running now
--   enabled : on in this character's AddOns list (what the next /reload loads)
--   reason  : why the game didn't load it (DISABLED, INTERFACE_VERSION, DEP_MISSING...)
function AddOns.State(name)
	local state = { exists = AddOns.Exists(name) }
	if not state.exists then return state end
	state.loaded = ns.Call(IsLoaded, name) and true or false
	local enableState = EnableState(name, Character())
	if type(enableState) == "number" then
		state.enabled = enableState > 0
	else
		state.enabled = state.loaded
	end
	state.reason = select(5, ns.Call(GetInfo, name))
	state.version = AddOns.Metadata(name, "Version")
	return state
end

-- the next /reload will change something: on but not running, or running but off
function AddOns.NeedsReload(state)
	if not state.exists then return false end
	if state.loaded and not state.enabled then return true end
	return state.enabled and not state.loaded and (state.reason == nil or state.reason == "DISABLED")
end

-- turns an addon on or off in this character's AddOns list (takes effect on /reload)
function AddOns.SetEnabled(name, on)
	local fn = on and Enable or Disable
	if not fn then return false end
	return pcall(fn, name, Character())
end
