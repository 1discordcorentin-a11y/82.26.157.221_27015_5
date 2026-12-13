-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/mrp_fentanyl/cl_shop.lua








local F = MRP_Fentanyl

 
 
 
local S = F.ClientState or {}
F.ClientState = S

local function closeFrame()
	if IsValid(S.frame) then S.frame:Close() end
end

local function newFrame(title, subtitle)
	closeFrame()

	local frame = vgui.Create("MRPFrame")
	S.frame = frame
	frame:SetTitle(title)
	frame:SetSubtitle(subtitle)
	frame:SetResponsiveSize(0.3, 0.6, 460, 420, 640, 760)
	frame:Open()

	local scroll = vgui.Create("MRPScrollPanel", frame.Body)
	scroll:Dock(FILL)

	return frame, scroll
end

local function row(scroll, label, meta, icon, onClick)
	local r = scroll:Add("MRPListItem")
	r:Dock(TOP)
	r:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
	r:SetLabel(label)
	r:SetMeta(meta)
	r:SetIcon(icon)
	r.DoClick = onClick
	return r
end

 
 
 

net.Receive("mrp_fentanyl.Buyer", function()
	local npc = net.ReadEntity()
	local n = net.ReadUInt(6)
	local list = {}

	for i = 1, n do
		list[i] = { ent = net.ReadEntity(), price = net.ReadUInt(20) }
	end

	if not IsValid(npc) then return end

	local demand = math.floor(npc:CurrentDemand())
	local frame, scroll = newFrame("Acheteur", ("« J'en prends %d, pas un de plus. »"):format(demand))

	 
	 
	 
	 
	 
	local think = frame.Think
	function frame:Think(...)
		if think then think(self, ...) end
		local me = LocalPlayer()
		if not IsValid(npc) or not IsValid(me) or not me:Alive() then self:Close() end
	end

	local shown = 0

	for _, s in ipairs(list) do
		local e = s.ent
		if IsValid(e) then
			shown = shown + 1

			local dose = F.Doses[e:GetDose()] and string.lower(F.Doses[e:GetDose()].name) or "?"
			local label = ("%d cachets, dosage %s, qualité %d %%"):format(e:GetUnits(), dose, math.floor(e:GetQuality() + 0.5))
			local sold = math.min(demand, e:GetUnits())

			local r = row(scroll, label, MRP.Money(s.price) .. " / u", "medkit", function()
				net.Start("mrp_fentanyl.Sell")
					net.WriteEntity(npc)
					net.WriteEntity(e)
				net.SendToServer()
				closeFrame()
			end)

			if sold < 1 then r:SetMuted(true) end
		end
	end

	if shown == 0 then
		local empty = scroll:Add("MRPEmptyState")
		empty:Dock(TOP)
		empty:SetIcon("bag")
		empty:SetTitle("Rien à vendre")
		empty:SetDescription("Posez vos sachets devant lui, puis reparlez-lui.")
	end
end)

