-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_cctv/cl_menu.lua










local C = MRP_CCTV
local NET = C.Net

local frame
local preview    
local ghost

local function send(action, ent, write)
	net.Start(NET.Act)
	MRP.Net.WriteString(action, 16)
	net.WriteEntity(ent)
	if write then write() end
	net.SendToServer()
end

local function open(cam)
	if IsValid(frame) then frame:Remove() end
	preview = nil

	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Caméra de surveillance")
	frame:SetSubtitle("Son nom s'affiche sur les moniteurs de la propriété")
	frame:SetResponsiveSize(0.24, 0.26, 420, 260, 560, 320)

	frame.Think = function(self)
		if not IsValid(cam) or LocalPlayer():GetPos():DistToSqr(cam:GetPos()) > 250 * 250 then self:Close() end
	end

	local name = vgui.Create("MRPTextEntry", frame.Body)
	name:Dock(TOP)
	name:SetIcon("edit")
	name:SetPlaceholder("Entrée, salon, garage…")
	name:SetValue(cam:GetLabel())

	 
	 
	local gap = MRP.S(MRP.Space.LG)

	 
	 
	local turn = vgui.Create("MRPSlider", frame.Body)
	turn:Dock(TOP)
	turn:DockMargin(0, gap, 0, 0)
	turn:SetLabel("Orientation")
	turn:SetMin(0)
	turn:SetMax(359)
	turn:SetSuffix("°")
	turn:SetValue(math.Round(cam:GetAngles().y % 360) % 360, true)
	turn.OnValueChanged = function(_, v) preview = { cam = cam, yaw = v } end
	turn.OnValueCommitted = function(_, v)
		send("turn", cam, function() net.WriteFloat(v) end)
		 
		timer.Simple(0.6, function()
			if preview and preview.yaw == v then preview = nil end
		end)
	end

	local actions = vgui.Create("MRPRow", frame.Body)
	actions:Dock(TOP)
	actions:DockMargin(0, gap, 0, 0)
	actions:SetAlign("right")

	local unmount = actions:Add("MRPButton")
	unmount:SetVariant("ghost")
	unmount:SetLabel("Décrocher")
	unmount:SizeToLabel()
	unmount.DoClick = function()
		send("unmount", cam)
		frame:Close()
	end

	local save = actions:Add("MRPButton")
	save:SetLabel("Enregistrer")
	save:SizeToLabel()
	save.DoClick = function()
		local value = string.Trim(name:GetValue() or "")

		if value ~= "" and value ~= cam:GetLabel() then
			send("rename", cam, function() MRP.Net.WriteString(value, C.NameMax * 4) end)
		end

		frame:Close()
	end

	name.OnEnter = function() save:DoClick() end

	 
	actions:SetTall(save:GetTall())
	frame:SetTall(frame:HeaderHeight() + frame:BodyPadding() * 2 + name:GetTall() + gap + turn:GetTall() + gap + save:GetTall())
	frame:Center()
	frame:Open()
end

 
 
hook.Add("PostDrawTranslucentRenderables", "mrp_cctv.turn", function(depth, sky)
	if depth or sky then return end

	local cam = preview and preview.cam
	if not IsValid(cam) or not IsValid(frame) then
		if IsValid(ghost) then ghost:Remove() ghost = nil end
		return
	end

	if not IsValid(ghost) then
		ghost = ClientsideModel(C.CameraModel, RENDERGROUP_TRANSLUCENT)
		if not IsValid(ghost) then return end
		ghost:SetNoDraw(true)
	end

	local pos, ang = cam:GetPos(), Angle(0, preview.yaw, 0)
	local col = C.CheckLens(pos, ang, cam) and MRP.Color.Success or MRP.Color.Danger

	ghost:SetPos(pos)
	ghost:SetAngles(ang)

	render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
	render.SetBlend(0.55)
	ghost:DrawModel()
	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)

	local eye, dir = C.EyeAt(pos, ang)
	render.DrawLine(eye, eye + dir * 90, col, true)
end)

net.Receive(NET.Menu, function()
	local cam = net.ReadEntity()
	if IsValid(cam) and cam:GetClass() == C.CameraClass then open(cam) end
end)

