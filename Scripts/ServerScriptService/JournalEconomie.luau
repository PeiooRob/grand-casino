-- JournalEconomie : totaux des Credits crees et depenses, par source (arcade:memoire, quotidien, boutique...).
--  * en memoire pour ce serveur (depuis son demarrage)
--  * cumules par jour dans un DataStore (toutes les 5 min et a la fermeture), pour l'outil d'analyse
-- Ne decide de rien : il ne fait qu'observer les operations du Portefeuille.
local DSS = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local M = {}
local NOM_STORE = "EconomieJournal_v1"
local INTERVALLE = 300
local session = { debut = os.time(), sources = {}, cree = 0, depense = 0 }
local enAttente = {}      -- increments pas encore ecrits dans le DataStore

local function source(type_)
	type_ = tostring(type_ or "inconnu")
	local a, b = type_:match("^([^:]+):?([^:]*)")
	if b and b ~= "" then return a .. ":" .. b end
	return a or type_
end

function M.Noter(type_, gagne, depense, detail)
	gagne, depense = tonumber(gagne) or 0, tonumber(depense) or 0
	if gagne <= 0 and depense <= 0 then return end
	-- le detail (ex. "arcade:memoire:defi") est plus precis que le type general (ex. "Arcade")
	-- source = type d'operation + detail lisible (ex. "Arcade · Labyrinthe des haies"), sans le suffixe du defi
	local d = (type(detail) == "string") and detail:gsub("%s*%(D[ée]fi%)", "") or ""
	local src = source(type_) .. ((d ~= "" and #d <= 40 and not d:find("%d%d%d")) and (" · " .. d) or "")
	for _, t in ipairs({ session.sources, enAttente }) do
		local e = t[src] or { c = 0, d = 0, n = 0 }
		e.c += gagne; e.d += depense; e.n += 1
		t[src] = e
	end
	session.cree += gagne; session.depense += depense
end

local function jour(t) return os.date("!%Y%m%d", t or os.time()) end

function M.Vider()
	local lot = enAttente
	if next(lot) == nil then return true end
	enAttente = {}
	local ok, err = pcall(function()
		DSS:GetDataStore(NOM_STORE):UpdateAsync("Jour_" .. jour(), function(ancien)
			local rec = type(ancien) == "table" and ancien or { sources = {} }
			rec.sources = rec.sources or {}
			for src, e in pairs(lot) do
				local r = rec.sources[src] or { c = 0, d = 0, n = 0 }
				r.c += e.c; r.d += e.d; r.n += e.n
				rec.sources[src] = r
			end
			return rec
		end)
	end)
	if not ok then
		-- on remet le lot en attente pour le prochain essai
		for src, e in pairs(lot) do
			local r = enAttente[src] or { c = 0, d = 0, n = 0 }
			r.c += e.c; r.d += e.d; r.n += e.n
			enAttente[src] = r
		end
		return false, tostring(err)
	end
	return true
end

function M.Session() return session end

-- lecture des derniers jours (pour l'outil d'analyse)
function M.Jours(n)
	local out = {}
	local store = DSS:GetDataStore(NOM_STORE)
	for i = 0, (n or 7) - 1 do
		local cle = "Jour_" .. jour(os.time() - i * 86400)
		local ok, rec = pcall(function() return store:GetAsync(cle) end)
		out[#out + 1] = { jour = cle:sub(6), ok = ok, sources = ok and type(rec) == "table" and rec.sources or {} }
	end
	return out
end

task.spawn(function()
	while true do task.wait(INTERVALLE); M.Vider() end
end)
game:BindToClose(function() M.Vider() end)

return M
