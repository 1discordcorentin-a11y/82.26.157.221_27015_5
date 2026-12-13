-- oink.industries
-- lua source: addons/mrp_contenu/lua/mrp_contenu/cl_contenu.lua












local C = MRP_Contenu

local NOTIF = "mrp_contenu"
local ATTENTE_DEPART = 15       
local ATTENTE_CALME_MAX = 120   
local REESSAI = 60              

local file_attente, total, faits = {}, 0, 0
local echecs, montes = {}, 0
local lance, pret, synchro = false, false, false
local dernierTir = 0

local function monte(id)
	for _, a in ipairs(engine.GetAddons()) do
		if a.wsid == id then return a.mounted == true, a.title end
	end
	return false
end

local function rapport(id, dl, mt, ok, n)
	net.Start("mrp_contenu.Rapport")
	net.WriteString(id)
	net.WriteFloat(dl or -1)
	net.WriteFloat(mt or -1)
	net.WriteBool(ok)
	net.WriteUInt(math.Clamp(n or 0, 0, 65535), 16)
	net.SendToServer()
end

local function avancee()
	if not MRP.NotifyProgress then return end
	MRP.NotifyProgress(NOTIF, ("Contenu du serveur : paquet %d sur %d"):format(math.min(faits + 1, total), total),
		total > 0 and faits / total or 0, { title = "Téléchargement", icon = "box", silent = true })
end

local function calme()
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() then return true end  
	if me:InVehicle() or me:GetNWInt("GlideSeatIndex", 0) > 0 then return false end
	return CurTime() - dernierTir > 5
end

hook.Add("CreateMove", "MRP_Contenu.Tir", function(cmd)
	if bit.band(cmd:GetButtons(), IN_ATTACK) ~= 0 then dernierTir = CurTime() end
end)

local suivant

local function fin()
	if MRP.NotifyKill then MRP.NotifyKill(NOTIF) end

	if montes > 0 and MRP.Notify then
		MRP.Notify({ title = "Contenu", text = "Tout le contenu du serveur est chargé.", kind = "success", icon = "box", life = 6 })
	end

	if #echecs > 0 then
		local col = MRP.Settings.Get(C.ID, "collection") or ""
		local url = "https://steamcommunity.com/sharedfiles/filedetails/?id=" .. (string.match(col, "%d+") or "")
		local msg = "Une partie du contenu n'a pas pu se télécharger. Pour l'avoir à coup sûr, abonne-toi à la collection du serveur : " .. url
		if MRP.Notify then MRP.Notify({ title = "Contenu incomplet", text = msg, kind = "warning", life = 20 }) end
		chat.AddText(msg)
	end

	print(("[mrp_contenu] terminé : %d monté(s), %d échec(s)"):format(montes, #echecs))
end

local function monter(id, path, tDl)
	local t0 = SysTime()
	local ok, fichiers = game.MountGMA(path)
	local tMt = SysTime() - t0
	local n = istable(fichiers) and #fichiers or 0

	print(("[mrp_contenu] %s %s en %.2f s (%d fichiers, téléchargé en %.1f s)"):format(id, ok and "monté" or "REFUSÉ", tMt, n, tDl))
	rapport(id, tDl, tMt, ok, n)

	if ok then
		montes = montes + 1
		hook.Run("MRP_Contenu.Monte", id, fichiers)
	else
		echecs[#echecs + 1] = id
	end

	faits = faits + 1
	suivant()
end

local function telecharger(id, essai)
	local t0 = SysTime()

	steamworks.DownloadUGC(id, function(path)
		local tDl = SysTime() - t0

		if not path then
			if essai < 2 then
				timer.Simple(REESSAI, function() telecharger(id, essai + 1) end)
				return
			end
			print(("[mrp_contenu] %s : téléchargement impossible"):format(id))
			rapport(id, tDl, -1, false, 0)
			echecs[#echecs + 1] = id
			faits = faits + 1
			return suivant()
		end

		if not MRP.Settings.Get(C.ID, "calme") then return monter(id, path, tDl) end

		local depuis = CurTime()
		local nom = "MRP_Contenu.Calme." .. id
		timer.Create(nom, 1, 0, function()
			if calme() or CurTime() - depuis > ATTENTE_CALME_MAX then
				timer.Remove(nom)
				monter(id, path, tDl)
			end
		end)
	end)
end

function suivant()
	local id = table.remove(file_attente, 1)
	if not id then return fin() end

	avancee()
	telecharger(id, 1)
end

local function lancer()
	if lance or not (pret and synchro) or not C.Actif() then return end
	lance = true

	for _, id in ipairs(C.Liste("ids_jeu")) do
		if not monte(id) then file_attente[#file_attente + 1] = id end
	end

	total = #file_attente
	if total == 0 then return end

	print(("[mrp_contenu] %d paquet(s) à télécharger en jeu"):format(total))
	timer.Simple(ATTENTE_DEPART, suivant)
end

hook.Add("InitPostEntity", "MRP_Contenu.Lancer", function()
	pret = true
	lancer()

	 
	 
	timer.Simple(60, function()
		synchro = true
		lancer()
	end)
end)

hook.Add("MRP.SettingsSynced", "MRP_Contenu.Lancer", function()
	synchro = true
	lancer()
end)

 
if IsValid(LocalPlayer()) and MRP.Settings.Get(C.ID, "ids_jeu") then
	pret, synchro = true, true
end

 
function C.Diagnostic()
	local ok, ko = 0, {}
	print("[mrp_contenu] État du contenu :")
	for _, groupe in ipairs({ { "ids_connexion", "connexion" }, { "ids_jeu", "en jeu" } }) do
		for _, id in ipairs(C.Liste(groupe[1])) do
			local m, titre = monte(id)
			if m then ok = ok + 1 else ko[#ko + 1] = id end
			print(("  %-11s %-10s %s  %s"):format(id, groupe[2], m and "monté" or "ABSENT", titre or ""))
		end
	end
	if #file_attente > 0 then print(("  %d paquet(s) encore en file"):format(#file_attente)) end

	if MRP.Notify then
		MRP.Notify({
			title = "Mon contenu",
			text = #ko == 0 and ("Les %d paquets sont montés."):format(ok)
				or ("%d paquet(s) monté(s), %d absent(s) : le détail est dans la console."):format(ok, #ko),
			kind = #ko == 0 and "success" or "warning", icon = "box", life = 8,
		})
	end
end

