-- oink.industries
-- lua source: addons/mrp_hangar/lua/mrp_hangar/cl_hangar.lua










local H = MRP_Hangar
local G = H.Geo

 
local WALL_Y = G.bounds[2][2] - 16 - 0.6
local CENTER_X = (G.bounds[1][1] + G.bounds[2][1]) / 2
local TOP_Z = G.bounds[1][3] + 10 + 300  
local ANG = Vector(1, 0, 0):AngleEx(Vector(0, -1, 0))

function H.TitleFor(shell)
	local name = IsValid(shell) and shell:GetNW2String("HangarName", "") or ""
	if name == "" then return "Le repaire de l'organisation" end
	return "Le repaire de " .. name
end

local function painted(col, k)
	return Color(col.r * k, col.g * k, col.b * k, 235)
end

hook.Add("AptInst.DrawTranslucent", "mrp_hangar.Identity", function(shell)
	if shell:GetStyle() ~= H.Style then return end
	local tag = shell:GetNW2String("HangarTag", "")
	local name = shell:GetNW2String("HangarName", "")
	if tag == "" and name == "" then return end

	local col = MRP_Gang and MRP_Gang.Color and MRP_Gang.Color(shell:GetNW2Int("HangarColor", 1)) or MRP.Color.Primary
	local base = shell:GetPos()
	local origin = base + Vector(CENTER_X, WALL_Y, TOP_Z)

	 
	local k = 1 / MRP.S(1)
	cam.Start3D2D(origin, ANG, k)
		local emblem = shell:GetNW2String("HangarEmblem", "")
		local y = 0
		local mat = emblem ~= "" and MRP.Image and MRP.Image(emblem)
		if mat then
			local s = MRP.S(80)
			surface.SetMaterial(mat)
			surface.SetDrawColor(165, 165, 165, 235)
			surface.DrawTexturedRect(-s / 2, 0, s, s)
			y = s + MRP.S(12)
		end
		 
		local m = Matrix()
		m:Translate(Vector(0, y, 0))
		m:Scale(Vector(1.6, 1.6, 1))
		cam.PushModelMatrix(m, true)
			draw.SimpleText(tag, MRP.Font.Hero, 0, 0, painted(col, 0.62), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		cam.PopModelMatrix()
		draw.SimpleText(string.upper(name), MRP.Font.H1, 0, y + MRP.S(76 * 1.6 + 6),
			Color(150, 146, 140, 215), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	cam.End3D2D()
end)

 
 
 
 
 
 
 
hook.Add("RenderScreenspaceEffects", "mrp_hangar.Eclairage", function()
	local shell = AptInst and AptInst.CurrentShell and AptInst.CurrentShell()
	if not shell or shell:GetStyle() ~= H.Style then return end
	local k = H.Cfg and H.Cfg.Eclairage and H.Cfg.Eclairage() or 0
	if k <= 0 then return end
	DrawColorModify({
		["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
		["$pp_colour_brightness"] = 0.05 * k,
		["$pp_colour_contrast"] = 1 + 0.5 * k,
		["$pp_colour_colour"] = 1,
		["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
	})
end)

