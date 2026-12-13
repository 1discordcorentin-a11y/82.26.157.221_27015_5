-- oink.industries
-- lua source: addons/mrp_spawns/lua/mrp_spawns/cl_spawns.lua









local S = MRP_Spawns
local UIT = MRP.PoseUI

local ghosts = {}  

local function ghostFor(model)
	local g = ghosts[model]
	if g ~= nil then return g or nil end

	if not util.IsValidModel(model) then
		ghosts[model] = false
		return
	end

	g = ClientsideModel(model, RENDERGROUP_TRANSLUCENT)

	if not IsValid(g) then
		ghosts[model] = false
		return
	end

	g:SetNoDraw(true)

	local seq = g:LookupSequence("idle_all_01")
	if seq and seq >= 0 then g:ResetSequence(seq) end

	ghosts[model] = g

	return g
end

local function clearGhosts()
	for model, g in pairs(ghosts) do
		if g and IsValid(g) then g:Remove() end
		ghosts[model] = nil
	end
end

 
local function teamOf(kind)
	local command = string.sub(kind.id, #S.KindPrefix + 1)

	for index, job in pairs(RPExtraTeams or {}) do
		if job.command == command then return index end
	end
end

local function isOurs(kindId)
	return string.sub(kindId, 1, #S.KindPrefix) == S.KindPrefix
end

local function drawArrow(pos, yaw, col)
	local size = UIT.PointSize
	local fwd = Angle(0, yaw, 0):Forward()
	local right = Angle(0, yaw, 0):Right()
	local base = pos + Vector(0, 0, 2)

	local tail, neck = base + fwd * size, base + fwd * size * 3.5
	local tip = base + fwd * size * 5
	local w, head = size * 0.35, size * 1.1

	render.SetColorMaterial()

	 
	 
	for _, flip in ipairs({ 1, -1 }) do
		local r = right * flip

		render.DrawQuad(tail - r * w, neck - r * w, neck + r * w, tail + r * w, col)
		render.DrawQuad(neck - r * head, tip, tip, neck + r * head, col)
	end
end

local function hovered(C, r)
	return C.hover and C.hover.kind == r.kind and C.hover.ref == r.ref
end

local function grabbed(C, r)
	return C.grab and C.grab.kind == r.kind and C.grab.ref == r.ref
end

hook.Add("PostDrawTranslucentRenderables", "MRP_Spawns.Draw", function(depth, skybox)
	if depth or skybox then return end

	local P = MRP.Pose
	local C = P and P.C
	if not (C and C.open and C.byId) then return end

	local eye = EyePos()
	local range2 = UIT.MarkRange * UIT.MarkRange
	local drawn = 0

	cam.IgnoreZ(true)

	for _, r in ipairs(P.VisibleRows()) do
		if drawn >= UIT.MarkMax then break end

		local kind = C.byId[r.kind]

		if kind and isOurs(r.kind) and not grabbed(C, r) and r.pos:DistToSqr(eye) < range2 then
			drawn = drawn + 1

			local index = teamOf(kind)
			local col = hovered(C, r) and MRP.Color.Warning or (index and team.GetColor(index)) or MRP.Color.Accent
			local g = kind.model and ghostFor(kind.model)

			if g then
				g:SetRenderOrigin(r.pos)
				g:SetRenderAngles(Angle(0, r.ang.y, 0))
				g:SetupBones()

				render.SetBlend(UIT.GhostAlpha * (hovered(C, r) and 1 or 0.6))
				render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)

				g:DrawModel()

				render.SetColorModulation(1, 1, 1)
				render.SetBlend(1)
			end

			drawArrow(r.pos, r.ang.y, Color(col.r, col.g, col.b, 230))
		end
	end

	cam.IgnoreZ(false)
end)

 
local wasOpen = false

hook.Add("Think", "MRP_Spawns.Release", function()
	local C = MRP.Pose and MRP.Pose.C
	local open = C and C.open or false

	if wasOpen and not open then clearGhosts() end

	wasOpen = open
end)

