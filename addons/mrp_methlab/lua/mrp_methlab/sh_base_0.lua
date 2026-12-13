-- oink.industries
-- lua source: addons/mrp_methlab/lua/mrp_methlab/sh_base.lua




MRP_METHLAB.Orig = MRP_METHLAB.Orig or {}    
MRP_METHLAB.F = MRP_METHLAB.F or {}          
MRP_METHLAB.R = MRP_METHLAB.R or {}          
MRP_METHLAB.Pose = MRP_METHLAB.Pose or {}

 
MRP_METHLAB.NET_STAFF = "mrp_methlab.Staff"           
MRP_METHLAB.NET_PARTIE = "mrp_methlab.Partie"         
MRP_METHLAB.NET_REPONSE = "mrp_methlab.Reponse"       

 
MRP_METHLAB.PRIV_ADMIN = "mrp_methlab_admin"

 
 
 
 
 
function MRP_METHLAB.Garder(nom, fn)
	if MRP_METHLAB.Orig[nom] == nil and fn ~= MRP_METHLAB.F[nom] then
		MRP_METHLAB.Orig[nom] = fn
	end

	return MRP_METHLAB.Orig[nom]
end

 
function MRP_METHLAB.Remplacer(nom, tbl, cle, fn)
	MRP_METHLAB.Garder(nom, tbl[cle])
	MRP_METHLAB.F[nom] = fn
	tbl[cle] = fn
end

function MRP_METHLAB.Journal(texte)
	MsgC(Color(237, 107, 82), "[mrp_methlab] ", color_white, texte .. "\n")
end

 
 
 
 
 
function MRP_METHLAB.Attendre(id, etapes, pret)
	local function poser()
		for _, e in ipairs(etapes) do
			local fn = MRP_METHLAB["Poser" .. e]
			local ok, err = pcall(fn)
			MRP_METHLAB.Pose[e] = ok

			if not ok then
				MRP_METHLAB.Journal("echec de la reprise « " .. e .. " » : " .. tostring(err))
			end
		end

		MRP_METHLAB.Journal(id .. " v" .. MRP_METHLAB.Version .. " poses")
	end

	if pret() then return poser() end

	local debut
	local nom = "MRP_Methlab.Attente." .. id

	hook.Add("Think", nom, function()
		debut = debut or SysTime()

		if pret() then
			hook.Remove("Think", nom)
			poser()
			return
		end

		if SysTime() - debut > 120 then
			hook.Remove("Think", nom)
			MRP_METHLAB.Journal("Zero's Methlab 2 introuvable : " .. id .. " non poses")
		end
	end)
end

