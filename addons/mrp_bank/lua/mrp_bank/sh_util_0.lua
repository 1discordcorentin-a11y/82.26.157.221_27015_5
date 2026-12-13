-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/sh_util.lua








local L = MRP_Bank.Limits

 
MRP_Bank.NET = {
	State    = "MRP_Bank.State",      
	History  = "MRP_Bank.History",    
	Result   = "MRP_Bank.Result",     
	Action   = "MRP_Bank.Action",     
	Key      = "MRP_Bank.Key",        
	Balance  = "MRP_Bank.Balance",    
	Hack     = "MRP_Bank.Hack",       
	Alert    = "MRP_Bank.Alert",      
	Terminal = "MRP_Bank.Terminal",   
	Admin    = "MRP_Bank.Admin",      
	Search   = "MRP_Bank.Search",     
	Counter  = "MRP_Bank.Counter",    
	Offer    = "MRP_Bank.Offer",      
	Convoy   = "MRP_Bank.Convoy",     
	Staff    = "MRP_Bank.Staff",      
	VanChoice = "MRP_Bank.VanChoice",  
}

 
 
 
function MRP_Bank.ParseAmount(value)
	if isnumber(value) then
		if value ~= value or value <= 0 or value ~= math.floor(value) then return nil end
		if value > L.MaxAmount then return nil end

		return value
	end

	if not isstring(value) then return nil end

	local digits = value:gsub("[%s\194\160]", "")

	if not digits:match("^%d+$") or #digits > 12 then return nil end

	local n = tonumber(digits)

	if not n or n <= 0 or n > L.MaxAmount then return nil end

	return n
end

 
function MRP_Bank.FormatNumber(number)
	number = tostring(number or "")

	if #number ~= L.NumberDigits then return number end

	return number:sub(1, 4) .. " " .. number:sub(5)
end

 
function MRP_Bank.CleanNumber(value)
	if not isstring(value) then return nil end

	local digits = value:gsub("%D", "")

	if #digits ~= L.NumberDigits then return nil end

	return digits
end

 
function MRP_Bank.HasRight(mask, key)
	local bit_ = MRP_Bank.Right[key]

	return bit_ ~= nil and bit.band(tonumber(mask) or 0, bit_) ~= 0
end

 
function MRP_Bank.AllRights()
	local mask = 0

	for _, v in pairs(MRP_Bank.Right) do mask = bit.bor(mask, v) end

	return mask
end

 
function MRP_Bank.CleanMemo(text)
	if not isstring(text) then return "" end

	if MRP.CleanLine then return MRP.CleanLine(text, L.MemoMax) end

	return string.sub((text:gsub("[%c]", "")), 1, L.MemoMax)
end

 
function MRP_Bank.CheckName(text)
	if not isstring(text) then return nil, "Nom invalide." end

	local name = MRP.CleanLine and MRP.CleanLine(text, L.NameMax) or text
	name = string.Trim(name)

	local len = utf8.len(name) or #name

	if len < L.NameMin then
		return nil, ("Le nom doit faire au moins %d caractères."):format(L.NameMin)
	end

	if len > L.NameMax then
		return nil, ("Le nom ne doit pas dépasser %d caractères."):format(L.NameMax)
	end

	return name
end

 
 
 
 
function MRP_Bank.IsPolice(ply)
	if not IsValid(ply) or not ply.isCP or not ply:isCP() then return false end

	local ok, mayor = pcall(ply.isMayor, ply)

	return not (ok and mayor)
end

 
 
function MRP_Bank.PoliceOnDuty()
	if MRP.Jobs and MRP.Jobs.PoliciersEnService then return MRP.Jobs.PoliciersEnService() end

	local n = 0

	for _, ply in player.Iterator() do
		if MRP_Bank.IsPolice(ply) then n = n + 1 end
	end

	return n
end

 
 
 
 
 
 
 
function MRP_Bank.CanRob(ply)
	if MRP.Jobs and MRP.Jobs.Peut then return MRP.Jobs.Peut(ply, "braquer") end
	return not MRP_Bank.IsPolice(ply)
end

function MRP_Bank.IsBanker(ply)
	if not IsValid(ply) or not ply.getJobTable then return false end

	local ok, job = pcall(ply.getJobTable, ply)

	return ok and istable(job) and job.mrpBanker == true or false
end

 
function MRP_Bank.IsConvoy(ply)
	if not IsValid(ply) or not ply.getJobTable then return false end

	local ok, job = pcall(ply.getJobTable, ply)

	return ok and istable(job) and job.mrpConvoy == true or false
end

function MRP_Bank.ConvoysOnline()
	local out = {}

	for _, ply in player.Iterator() do
		if MRP_Bank.IsConvoy(ply) then out[#out + 1] = ply end
	end

	return out
end

function MRP_Bank.BankersOnline()
	local out = {}

	for _, ply in player.Iterator() do
		if MRP_Bank.IsBanker(ply) then out[#out + 1] = ply end
	end

	return out
end

 
MRP_Bank.TxLabel = {
	deposit      = "Dépôt",
	withdraw     = "Retrait",
	transfer_out = "Virement émis",
	transfer_in  = "Virement reçu",
	fee          = "Frais",
	salary       = "Salaire",
	interest     = "Intérêts",
	savings_in   = "Vers le livret",
	savings_out  = "Depuis le livret",
	payment_out  = "Paiement par carte",
	payment_in   = "Encaissement",
	admin        = "Correction",
	opening      = "Ouverture",
	import       = "Reprise ch_atm",
	loan_in      = "Prêt accordé",
	loan_pay     = "Remboursement de prêt",
	commission   = "Commission",
	convoy       = "Convoyage",
	service      = "Service au guichet",
	close        = "Clôture",
	gold_pack    = "Achat en Gold",
	gold_back    = "Achat en Gold repris",
	api          = "Opération",
}

