-- oink.industries
-- lua source: addons/mrp_pass/lua/mrp_pass/cl_f4.lua












MRP_Pass = MRP_Pass or {}

local TAB_ID = "pass"

 
 
 

local PANEL = {}

function PANEL:Init()
	MRP_Pass.UI.Build(self)
end

vgui.Register("MRPPassTab", PANEL, "EditablePanel")

local function addTab()
	if not MRP_F4 or not MRP_F4.AddTab then return end

	MRP_F4.AddTab({
		id    = TAB_ID,
		label = "Passe",
		icon  = "sparkle",
		class = "MRPPassTab",
		order = 4.5,
	})
end

hook.Add("Initialize", "mrp_pass.f4", addTab)

 
addTab()

 
 
 

local frame

function MRP_Pass.OpenWindow()
	if IsValid(frame) then
		frame:Close()
		return
	end

	frame = vgui.Create("MRPFrame")
	MRP_Pass.Window = frame
	frame:SetTitle("Passe de saison")
	frame:SetSubtitle("Jouez, franchissez les paliers, récupérez vos récompenses")
	frame:SetIcon("sparkle")
	frame:SetResponsiveSize(0.66, 0.78, 820, 600, 1400, 920)
	frame:Open()

	MRP_Pass.UI.Build(frame.Body)
end

 
function MRP_Pass.Open()
	if MRP_F4 and MRP_F4.Open then
		return MRP_F4.Open(TAB_ID)
	end

	return MRP_Pass.OpenWindow()
end

concommand.Add("mrp_pass", function() MRP_Pass.Open() end)

 
 
 

local function provide()
	if not MRP_Context or not MRP_Context.Provide then return end

	MRP_Context.Provide("mrp_pass.open", {
		label = "Passe", icon = "sparkle", order = 20,
		run = function() MRP_Pass.Open() end,
	})
end

 
 
hook.Add("Initialize", "mrp_pass.context", function() timer.Simple(0, provide) end)
provide()

