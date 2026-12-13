-- oink.industries
-- lua source: addons/mrp_tabac/lua/mrp_tabac/cl_tabac.lua






local T = MRP_Tabac

include("mrp_tabac/cl_fumee.lua")

 
 
net.Receive("mrp_tabac.Effet", function()
	local w, kind = net.ReadEntity(), net.ReadUInt(2)
	local duration, number, pos = net.ReadUInt(8) / 50, net.ReadUInt(32), net.ReadVector()

	if not IsValid(w) then return end

	if w.MRPCigarette and T.Cig.Event then
		T.Cig.Event(w, kind, duration, number, false, pos)
	elseif w.MRPVape and T.Vape.Souffle then
		T.Vape.Souffle(w, kind, duration)
	end
end)

 
function T.Flou()
	T.FlouJusqua = CurTime() + 2
end

hook.Add("RenderScreenspaceEffects", "mrp_tabac.Toux", function()
	local remaining = (T.FlouJusqua or 0) - CurTime()

	if remaining > 0 then DrawMotionBlur(0.12, math.Clamp(remaining / 2, 0, 1) * 0.65, 0.01) end
end)

 
 
 
 
 
 
 
T.ReposCuisse = 0.6       
T.ReposAuDessus = 4.5     

function T.ReposMain(p, matrices)
	if not T.AMoto(p) then return end

	local th = p:LookupBone("ValveBiped.Bip01_R_Thigh")
	local ca = p:LookupBone("ValveBiped.Bip01_R_Calf")
	local mt, mc = th and matrices[th], ca and matrices[ca]
	if not mt or not mc then return end

	return LerpVector(T.ReposCuisse, mt:GetTranslation(), mc:GetTranslation())
		+ p:GlideGetVehicle():GetUp() * T.ReposAuDessus
end

 
 
 
 
 
local brasLoin = setmetatable({}, { __mode = "k" })    
local brasImage = setmetatable({}, { __mode = "k" })   

 
function T.BrasCalcules(p)
	local frame = FrameNumber()

	if brasImage[p] ~= frame then
		brasImage[p] = frame

		local d = T.Num("bras_distance")
		local d2 = p:GetPos():DistToSqr(EyePos())

		if brasLoin[p] then
			if d2 < (d * 0.9) ^ 2 then brasLoin[p] = nil end
		elseif d2 > d * d then
			brasLoin[p] = true
		end
	end

	return not brasLoin[p]
end

