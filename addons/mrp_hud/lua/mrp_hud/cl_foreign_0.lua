-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/cl_foreign.lua






















local FOREIGN = {
	 
	 
	 
	UTimeMain = true,
}

 
local function neutralize()
	local done = 0

	for _, panel in ipairs(vgui.GetWorldPanel():GetChildren()) do
		if IsValid(panel) and FOREIGN[panel:GetName()]
			and (panel:IsMouseInputEnabled() or panel:IsKeyboardInputEnabled()) then

			panel:SetMouseInputEnabled(false)
			panel:SetKeyboardInputEnabled(false)

			done = done + 1
		end
	end

	return done
end













local function sweep()
	neutralize()

	for _, delay in ipairs({ 1, 5, 20 }) do
		timer.Simple(delay, neutralize)
	end
end

hook.Add("InitPostEntity", "MRP_HUD.Foreign", sweep)

sweep()





concommand.Add("mrp_hud_foreign", function()
	MsgC(MRP.Color.Primary, "[mrp_hud] ", color_white, "panels racine qui prennent la souris\n")

	for _, panel in ipairs(vgui.GetWorldPanel():GetChildren()) do
		if IsValid(panel) and panel:IsVisible() and panel:IsMouseInputEnabled() then
			local x, y = panel:GetPos()
			local w, h = panel:GetSize()

			MsgC(FOREIGN[panel:GetName()] and MRP.Color.Warning or MRP.Color.TextMuted,
				("  %-18s "):format(panel:GetName()),
				color_white, ("%d,%d  %dx%d\n"):format(x, y, w, h))
		end
	end

	MsgC(MRP.Color.TextMuted, ("  %d panel(s) neutralise(s) a l'instant\n")
		:format(neutralize()))
end, nil, "Liste les panels racine qui captent la souris, et neutralise les etrangers connus")

