-- oink.industries
-- lua source: addons/mrp_f4/lua/mrp_f4/cl_open.lua








local CFG = MRP_F4.Config

 
 
 
function MRP_F4.OpenKey()
	local name = input.LookupBinding("gm_showspare2", true)
	if not name then return nil end

	local code = input.GetKeyCode(name)

	return (code and code > 0) and code or nil
end

 
 
 
 
 
 
 
 
 
function MRP_F4.Open(tab)
	 
	 
	 
	 
	local other = hook.Run("MRP_F4.Ouvrir", tab)
	if other ~= nil then return other end

	local frame = MRP_F4.Frame

	 
	 
	if IsValid(frame) and not frame.m_closing then
		frame:MakePopup()
		frame:SetKeyboardInputEnabled(false)
	else
		frame = vgui.Create("MRPF4Frame")
		local w = CFG.Window

		frame:SetResponsiveSize(w.fracW, w.fracH, w.minW, w.minH, w.maxW, w.maxH)
		frame:Open()
	end

	if isstring(tab) and tab ~= "" then frame:ShowTab(tab) end

	return frame
end

function MRP_F4.Close()
	if IsValid(MRP_F4.Frame) then MRP_F4.Frame:Close() end
end

 
 
hook.Add("ShowSpare2", "MRP_F4.Open", function()
	local f = MRP_F4.Frame

	if IsValid(f) then
		if not f.m_closing then f:Close() end
	else
		MRP_F4.Open()
	end

	return true
end)

 
concommand.Add("mrp_f4", function(_, _, args) MRP_F4.Open(args[1]) end, nil,
	"Ouvre le menu F4 de ModernlyRP (argument facultatif : l'onglet)")








 
 
function MRP_F4.ChoosePlayer(title, onChoose)
	local choices = {}

	for _, ply in player.Iterator() do
		if ply ~= LocalPlayer() then
			choices[#choices + 1] = {
				label = ply:Nick(),
				data = ply,
				icon = "user",
			}
		end
	end

	if #choices == 0 then
		return MRP.Notify("Aucun autre joueur connecté.", "warning")
	end

	MRP.Choose(title, choices, function(_, _, ply)
		 
		 
		if not IsValid(ply) then
			return MRP.Notify("Ce joueur n'est plus connecté.", "warning")
		end

		onChoose(ply)
	end)
end

