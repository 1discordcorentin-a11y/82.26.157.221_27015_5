-- oink.industries
-- lua source: addons/mrp_props/lua/mrp_props/sh_reglages.lua










if not (MRP and MRP.Settings and MRP.Settings.Register) then return end

local S = MRP.Settings
local ID = "mrp_props"
local NET = "mrp_props.Staff"

S.Addon(ID, "Props", "Les modèles que les joueurs peuvent poser (menu Q), et ceux interdits à tous.", "box")

local function reg(def) S.Register(ID, def) end

if CLIENT then
	local attente = {}

	local function envoyer(geste, ecrire)
		net.Start(NET)
			MRP.Net.WriteString(geste, 16)
			if ecrire then ecrire() end
		net.SendToServer()
	end

	net.Receive(NET, function()
		local quoi = net.ReadString()
		local data = MRP.Net.ReadTable()
		local f = attente[quoi]
		attente[quoi] = nil
		if f and istable(data) then f(data) end
	end)

	local function court(modele) return string.GetFileFromFilename(modele) or modele end

	 
	function MRP_Props.StaffAjouter()
		attente.categories = function(cats)
			local choix = {}
			for _, c in ipairs(cats) do choix[#choix + 1] = { label = c.nom, icon = "box", data = c } end
			choix[#choix + 1] = { label = "Nouvelle catégorie…", icon = "plus", data = false }

			MRP.Choose("Dans quelle catégorie ?", choix, function(_, _, cat)
				local function titre(nomCat, titres)
					local t = { { label = "Sans intertitre", icon = "close", data = "" } }
					for _, x in ipairs(titres or {}) do t[#t + 1] = { label = x, icon = "layers", data = x } end
					t[#t + 1] = { label = "Nouvel intertitre…", icon = "plus", data = false }

					MRP.Choose("Sous quel intertitre ?", t, function(_, _, x)
						local function go(it)
							envoyer("ajouter", function() MRP.Net.WriteString(nomCat, 64) MRP.Net.WriteString(it or "", 64) end)
						end
						if x == false then
							MRP.Prompt("Nouvel intertitre", "Son titre, sous lequel le prop se range.", go, { placeholder = "Ex. : Chaises" })
						else
							go(x)
						end
					end, { subtitle = "Le prop visé se range dans « " .. nomCat .. " »." })
				end

				if cat == false then
					MRP.Prompt("Nouvelle catégorie", "Son nom, comme il paraîtra dans le menu Q.", function(nom)
						nom = string.Trim(tostring(nom or ""))
						if nom ~= "" then titre(nom, {}) end
					end, { placeholder = "Ex. : Mobilier - Bureau" })
				else
					titre(cat.nom, cat.titres)
				end
			end, { subtitle = "Gardez le prop visé : c'est lui qui est ajouté." })
		end

		envoyer("categories")
	end

	 
	function MRP_Props.StaffGerer()
		local choix = {}
		for _, cat in ipairs(MRP_Props.Listes or {}) do
			for _, e in ipairs(cat.contenu or {}) do
				if isstring(e) then
					choix[#choix + 1] = { label = cat.nom .. " : " .. court(e), search = e, data = e }
				end
			end
		end

		if #choix == 0 then return MRP.Notify("Les listes ne sont pas encore arrivées.", "warning") end

		MRP.ChooseMany("Props autorisés", choix, function(gardes)
			envoyer("garder", function() MRP.Net.WriteTable(gardes) end)
		end, { subtitle = "Décochez ce qui ne doit plus se poser, puis Enregistrer.", confirmLabel = "Enregistrer",
			checked = function() return true end, allowEmpty = true, placeholder = "Rechercher un modèle..." })
	end

	 
	function MRP_Props.StaffLever()
		MRP.Prompt("Chercher un interdit", "Une partie du chemin du modèle (2 lettres au moins).", function(q)
			attente.interdits = function(liste)
				if #liste == 0 then return MRP.Notify("Aucun interdit ne correspond.", "info") end

				local choix = {}
				for _, x in ipairs(liste) do choix[#choix + 1] = { label = court(x.modele) .. "  (" .. x.motif .. ")", search = x.modele, data = x.modele } end

				MRP.ChooseMany("Lever l'interdiction", choix, function(lever)
					envoyer("lever", function() MRP.Net.WriteTable(lever) end)
				end, { subtitle = "Un modèle levé n'est plus refusé, mais reste hors liste : visez-le ensuite pour l'ajouter.",
					confirmLabel = "Lever" })
			end

			envoyer("chercher", function() MRP.Net.WriteString(tostring(q or ""), 48) end)
		end, { placeholder = "Ex. : barrel" })
	end
end

local function geste(nom)
	return CLIENT and function() if MRP_Props[nom] then MRP_Props[nom]() end end or nil
end

S.Section(ID, "gestes", "Les listes",
	"Un prop s'ajoute en le visant (le staff qui pose hors liste peut poser n'importe quel modèle, puis le viser). "
	.. "Tout change tout de suite : le menu Q des joueurs se met à jour à sa prochaine ouverture.")

reg({
	key = "ajouter", type = "action",
	label = "Ajouter le prop visé",
	help = "Visez le prop, puis choisissez sa catégorie et son intertitre. Un prop interdit visé est autorisé à la place.",
	button = "Ajouter", icon = "plus", variant = "primary",
	onClick = geste("StaffAjouter"),
})

reg({
	key = "retirer", type = "action",
	label = "Retirer le prop visé",
	help = "Il ne se pose plus (sauf pour le staff hors liste). Ceux déjà posés restent.",
	button = "Retirer", icon = "close",
	onClick = CLIENT and function()
		net.Start(NET) MRP.Net.WriteString("retirer", 16) net.SendToServer()
	end or nil,
})

reg({
	key = "interdire", type = "action",
	label = "Interdire le prop visé",
	help = "Refusé à tous, staff compris (un modèle qui explose, hors gabarit, qui fait planter).",
	button = "Interdire", icon = "lock",
	onClick = CLIENT and function()
		MRP.Prompt("Interdire le prop visé", "Pourquoi ? (gardé avec l'interdiction)", function(motif)
			net.Start(NET) MRP.Net.WriteString("interdire", 16) MRP.Net.WriteString(tostring(motif or ""), 64) net.SendToServer()
		end, { placeholder = "Ex. : hors gabarit" })
	end or nil,
})

reg({
	key = "gerer", type = "action",
	label = "Gérer les props autorisés",
	help = "Toute la liste en cases cochées : décocher retire.",
	button = "Ouvrir", icon = "layers",
	onClick = geste("StaffGerer"),
})

reg({
	key = "lever", type = "action",
	label = "Lever une interdiction",
	help = "Chercher parmi les modèles interdits et lever ceux qui ne doivent plus l'être.",
	button = "Chercher", icon = "search",
	onClick = geste("StaffLever"),
})

