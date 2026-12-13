-- oink.industries
-- lua source: addons/mrp_interrupteurs/lua/mrp_interrupteurs/cl_interrupteurs.lua











local I = MRP_Interrupteurs
local S = MRP.Settings

 
 
 

 
 
hook.Add("MRP_F4.JobBlock", "MRP_Interrupteurs", function(job)
	if I.MetierFerme(job) then return I.Message() end
end)

 
 
 

function I.DemanderRenvoi()
	MRP.Confirm("Vider les métiers fermés",
		"Les joueurs qui occupent un métier fermé repartent au métier de base. Le staff en passe-droit n'est pas touché.",
		function()
			net.Start("mrp_interrupteurs.Renvoyer")
			net.SendToServer()
		end)
end

 
 
 

 
local KEYS = { enabled = true, actif = true, active = true }

local function interrupteursDesAddons()
	local out = {}

	for _, addon in ipairs(S.List) do
		if addon ~= I.ADDON then
			local defs = {}

			for _, key in ipairs(S.Order[addon] or {}) do
				local def = S.Def(addon, key)

				if def and def.type == "bool" and not def.hidden and KEYS[key] then
					defs[#defs + 1] = def
				end
			end

			if #defs > 0 then
				local meta = S.Addons[addon] or {}
				out[#out + 1] = { addon = addon, title = meta.title or addon, defs = defs }
			end
		end
	end

	table.sort(out, function(a, b) return string.lower(a.title) < string.lower(b.title) end)

	return out
end

local frame

function I.OuvrirVue()
	if IsValid(frame) then frame:Remove() end

	local UI = MRP.ConfigUI

	if not (UI and UI.Build and UI.SettingBinding) then
		MRP.Notify("Les cartes de mrp_config ne sont pas chargées.", "warning")
		return
	end

	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Interrupteurs des addons")
	frame:SetSubtitle("Les cases « Activer… » de chaque addon, au même endroit")
	frame:SetVeil(false)
	frame:SetResponsiveSize(0.42, 0.8, 560, 520, 820, 980)
	frame:Open()

	local scroll = frame.Body:Add("MRPScrollPanel")
	scroll:Dock(FILL)

	local handles = {}
	local groups = interrupteursDesAddons()

	if #groups == 0 then
		local empty = scroll:Add("MRPLabel")
		empty:Dock(TOP)
		empty:SetRole("Body")
		empty:SetText("Aucun addon ne déclare d'interrupteur.")
		return
	end

	for _, g in ipairs(groups) do
		local title = scroll:Add("MRPSectionTitle")
		title:Dock(TOP)
		title:DockMargin(0, MRP.S(MRP.Space.MD), 0, MRP.S(MRP.Space.XS))
		title:SetText(g.title)

		for _, def in ipairs(g.defs) do
			local h = UI.Build(scroll, def, UI.SettingBinding(g.addon, def))

			if h then handles[g.addon .. "." .. def.key] = h end
		end
	end

	 
	 
	hook.Add("MRP.SettingChanged", "MRP_Interrupteurs.Vue", function(addon, key)
		local h = handles[addon .. "." .. key]
		if h and h:IsValid() then h:Sync() end
	end)

	hook.Add("MRP.SettingsSynced", "MRP_Interrupteurs.Vue", function()
		for _, h in pairs(handles) do
			if h:IsValid() then h:Sync() end
		end
	end)

	 
	 
	local guard = frame.Body:Add("Panel")
	guard:SetSize(0, 0)
	guard:SetVisible(false)
	guard.OnRemove = function()
		hook.Remove("MRP.SettingChanged", "MRP_Interrupteurs.Vue")
		hook.Remove("MRP.SettingsSynced", "MRP_Interrupteurs.Vue")
	end
end

