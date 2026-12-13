-- oink.industries
-- lua source: addons/mrp_radio/lua/mrp_radio/cl_poste.lua







local R = MRP_Radio

local postes = {}

local function track(e)
	if IsValid(e) and e:GetClass() == R.PosteClass then postes[e] = true end
end

hook.Add("OnEntityCreated", "MRP_Radio.Postes", function(e)
	timer.Simple(0, function() track(e) end)
end)
hook.Add("EntityRemoved", "MRP_Radio.Postes", function(e) postes[e] = nil end)
for _, e in ents.Iterator() do track(e) end

R.AddSource("postes", function(out)
	for ent in pairs(postes) do
		if IsValid(ent) and not ent:IsDormant() then
			local id = ent:GetNW2String("MRPRadio", "")
			if id ~= "" then
				out[#out + 1] = {
					key = "poste" .. ent:EntIndex(), station = id,
					pos = ent:WorldSpaceCenter(), gain = 1, range = ent:GetNW2Int("MRPRadioRange", R.PosteRange),
				}
			end
		end
	end
end)

local function near(ent)
	local eye = LocalPlayer():EyePos()
	return IsValid(ent) and eye:DistToSqr(ent:NearestPoint(eye)) <= (R.PosteReach + 40) ^ 2
end

net.Receive("mrp_radio.PosteOpen", function()
	local ent = net.ReadEntity()
	local canControl = net.ReadBool()
	if not IsValid(ent) then return end

	R.OpenPicker({
		title = "Radio", icon = "music",
		subtitle = canControl and "Choisissez ce qui passe ici" or "Réglée par le staff",
		canControl = canControl,
		readOnly = "Cette radio est réglée par le staff. Votre volume, lui, est à vous.",
		current = function() return IsValid(ent) and ent:GetNW2String("MRPRadio", "") or "" end,
		onPick = function(id)
			net.Start("mrp_radio.Poste")
			net.WriteEntity(ent)
			MRP.Net.WriteString(id, 16)
			net.SendToServer()
		end,
		 
		valid = function() return near(ent) end,
	})
end)

