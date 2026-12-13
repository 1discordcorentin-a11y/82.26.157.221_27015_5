-- oink.industries
-- lua source: addons/mrp_perf/lua/mrp_perf/cl_entries.lua



















local P = MRP_Perf

concommand.Add("mrp_perf", function() P.Open() end)

local LABEL = "Performances"

 
 
 

if MRP_F4 and MRP_F4.AddAction and MRP_F4.Config and MRP_F4.Config.Actions then
	local known = false

	 
	for _, action in ipairs(MRP_F4.Config.Actions) do
		if action.mrpPerf then known = true break end
	end

	if not known then
		MRP_F4.AddAction({
			mrpPerf = true,
			category = "Général", label = LABEL, icon = "gauge",
			canSee = function() return P.ModuleOn() end,
			run = function()
				if MRP_F4.Close then MRP_F4.Close() end
				P.Open()
			end,
		})
	end
end

 
 
 

if MRP_Pause and MRP_Pause.AddOption and MRP_Pause.AddOptionSection then
	 
	 
	if MRP_Pause.AddEntry then
		MRP_Pause.AddEntry({
			id = "perf", group = "links", order = 50,
			label = LABEL, icon = "gauge", hint = "Plus d'images par seconde : niveaux, réglages, mesure.",
			canSee = function() return P.ModuleOn() end,
			run = function() P.Open() end,
		})
	end

	MRP_Pause.AddOptionSection("perf", LABEL, 25)

	MRP_Pause.AddOption({
		id = "perf", section = "perf", kind = "button", order = 10,
		label = LABEL, help = "Plus d'images par seconde : niveaux, réglages, mesure.",
		button = "Ouvrir", icon = "gauge",
		canSee = function() return P.ModuleOn() end,
		run = function()
			if MRP_Pause.Close then MRP_Pause.Close(true) end
			P.Open()
		end,
	})
end

 
 
 

local KEY_ID = "perf_open"
local keyVar = CreateClientConVar("mrp_perf_key", "0", true, false,
	"Touche qui ouvre la fenêtre Performances (0 : aucune)")

local function registerKey()
	if not (MRP.Keys and MRP.Keys.Register) then return end

	MRP.Keys.Register({
		id = KEY_ID, group = "Général", label = "Ouvrir Performances",
		help = "Plus d'images par seconde : niveaux, réglages, mesure.",
		convar = "mrp_perf_key", order = 90,
	})
end

registerKey()
hook.Add("InitPostEntity", "MRP_Perf.Key", registerKey)

 
hook.Add("PlayerButtonDown", "MRP_Perf.Key", function(ply, button)
	local key = keyVar:GetInt()

	if key <= 0 or button ~= key or ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
	if gui.IsGameUIVisible() or IsValid(vgui.GetKeyboardFocus()) or ply:IsTyping() then return end
	if not P.ModuleOn() then return end

	if P.IsOpen() then P.Close() else P.Open() end
end)

