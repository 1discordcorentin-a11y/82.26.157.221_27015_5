-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_context.lua

















local button

 
local function allowed()
	local ply = LocalPlayer()

	if not IsValid(ply) then return false end

	return MRP.HasAccess(ply, "mrp_settings")
end

 
local function ensure()
	if IsValid(button) then return button end

	local menu = g_ContextMenu

	if not IsValid(menu) then return nil end

	button = vgui.Create("MRPButton", menu)
	button:SetLabel("Ouvrir le menu MRP")
	button:SetIcon("settings")
	button:SetVariant("primary")
	button:SetButtonSize("sm")
	button:SizeToLabel()

	button.DoClick = function()
		 
		 
		 
		if IsValid(g_ContextMenu) then g_ContextMenu:Close() end

		RunConsoleCommand("mrp_config")
	end

	return button
end

 
local function place()
	if not IsValid(button) then return end

	button:SizeToLabel()
	button:SetPos(ScrW() / 2 - button:GetWide() / 2, MRP.S(MRP.Space.XL))
end

hook.Add("OnContextMenuOpen", "MRP.ContextButton", function()
	if not allowed() then
		if IsValid(button) then button:SetVisible(false) end

		return
	end

	local panel = ensure()

	if not IsValid(panel) then return end

	panel:SetVisible(true)
	place()
end)

hook.Add("OnContextMenuClose", "MRP.ContextButton", function()
	if IsValid(button) then button:SetVisible(false) end
end)

 
 
hook.Add("OnScreenSizeChanged", "MRP.ContextButton", function()
	if IsValid(button) then place() end
end)

 
 
 
 
 
 
 
 

 
if MRP_Context and MRP_Context.Unprovide then MRP_Context.Unprovide("mrp_core.streamer") end
hook.Remove("Initialize", "MRP.Streamer.Context")

cvars.AddChangeCallback("mrp_streamer", function(_, _, new)
	local on = new == "1"

	MRP.Notify(on and "Mode streamer activé : vos codes et vos numéros ne s'affichent plus sur votre écran."
		or "Mode streamer désactivé.", on and "success" or "info")

	hook.Run("MRP.Streamer", on)
end, "MRP.Streamer")

