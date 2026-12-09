-- Registre des salons de l'Aile Prestige (serveur ET client).
-- Chaque salon est decrit par UN module de configuration place a cote de ce registre (Rubis, Saphir, ...).
-- Ajouter un salon = ajouter son module ici ; aucun changement du moteur central n'est necessaire.
--
-- Champs d'un salon (voir Rubis / Saphir) :
--   id, nom, ordre                    identifiant (= nom du dossier Workspace.GrandCasino.AilePrestige.Salons.<id>), nom affiche, ordre
--   acces = { niveau, prestige, maitrise }   niveau OU prestige ; ET (facultatif) maitrise du salon indique
--   heritage                          true : un joueur ayant deja joue dans ce salon garde son acces (sauvegardes anterieures)
--   jeux = { { id, config, client, statut }, ... }   modules ReplicatedStorage.AilePrestige.<config>/<client>
--   epreuve = { id, config, client, statut }        epreuve finale du sanctuaire (facultatif)
--   etoilesParJeu                     etoiles permanentes par jeu (5)
--   maitrise = { titre, objet }       recompenses exclusives de l'epreuve (montants : config de l'epreuve, champ RECOMPENSE)
--   attributs                         prefixe des attributs de progression publies au joueur (ex. "Rubis" -> RubisEtoiles)
--   monde = { volume = { x0, x1, z0, z1, y0, y1 }, retour = Vector3, regard = Vector3, porte = nom }
--   theme = { principal, sombre, clair, accent }    couleurs de reference des interfaces du salon
-- statut d'un jeu : "actif" (module serveur + client en service) ou "a_programmer" (configuration seulement)
local AP = script.Parent.Parent

local R = {}
R.VERSION_DONNEES = 1   -- version du champ de sauvegarde AilePrestige (voir DonneesAile.Migrer)

local salons, ordre, parJeu = {}, {}, {}

for _, m in ipairs(script.Parent:GetChildren()) do
	if m:IsA("ModuleScript") and m ~= script then
		local ok, cfg = pcall(require, m)
		if ok and type(cfg) == "table" then
			cfg.id = cfg.id or m.Name
			salons[cfg.id] = cfg
			ordre[#ordre + 1] = cfg.id
		else
			warn("[AilePrestige] configuration de salon illisible : " .. m.Name, cfg)
		end
	end
end
table.sort(ordre, function(a, b) return (salons[a].ordre or 99) < (salons[b].ordre or 99) end)

for _, id in ipairs(ordre) do
	local S = salons[id]
	for i, j in ipairs(S.jeux or {}) do parJeu[j.id] = { salon = id, index = i, jeu = j } end
	if S.epreuve then parJeu[S.epreuve.id] = { salon = id, index = 0, jeu = S.epreuve, epreuve = true } end
end

-- ================= LECTURE =================
function R.Salon(id) return salons[id] end
function R.Ordre() return table.clone(ordre) end
function R.InfoJeu(jeuId) return parJeu[jeuId] end
function R.SalonDuJeu(jeuId) local p = parJeu[jeuId]; return p and p.salon end

-- identifiants des jeux (hors epreuve) d'un salon, dans l'ordre d'affichage
function R.JeuxDuSalon(id)
	local S, l = salons[id], {}
	if S then for _, j in ipairs(S.jeux or {}) do l[#l + 1] = j.id end end
	return l
end

function R.EtoilesTotales(id)
	local S = salons[id]
	return S and (#(S.jeux or {}) * (S.etoilesParJeu or 5)) or 0
end

-- module de configuration partage d'un jeu (ReplicatedStorage.AilePrestige.<config>)
function R.ConfigJeu(jeuId)
	local p = parJeu[jeuId]
	local m = p and p.jeu.config and AP:FindFirstChild(p.jeu.config)
	if not m then return nil end
	local ok, c = pcall(require, m)
	return ok and c or nil
end

-- recompenses exclusives de l'epreuve finale (montants lus dans la configuration de l'epreuve)
function R.Maitrise(id)
	local S = salons[id]
	if not (S and S.epreuve) then return nil end
	local c = R.ConfigJeu(S.epreuve.id)
	local rec = c and c.RECOMPENSE or {}
	return { titre = rec.titre or (S.maitrise and S.maitrise.titre), objet = rec.objet or (S.maitrise and S.maitrise.objet),
		credits = rec.credits, xp = rec.xp, etoilesRequises = c and c.ETOILES_REQUISES or R.EtoilesTotales(id) }
end

-- texte des conditions d'acces (messages de refus)
function R.TexteConditions(id)
	local S = salons[id]
	if not S then return "Accès réservé." end
	local a = S.acces or {}
	local t = "niveau " .. tostring(a.niveau) .. " ou un Prestige"
	if a.maitrise then
		local m = R.Maitrise(a.maitrise)
		t = "(" .. t .. ") et le titre « " .. tostring(m and m.titre or ("Maître " .. a.maitrise)) .. " »"
	end
	return S.nom .. " : " .. t .. " requis."
end

-- verification de coherence (appelee au demarrage du noyau) : renvoie la liste des anomalies
function R.Verifier()
	local pb, vus = {}, {}
	for _, id in ipairs(ordre) do
		local S = salons[id]
		if not (S.nom and S.acces and S.acces.niveau and S.acces.prestige) then pb[#pb + 1] = id .. " : nom ou acces incomplet" end
		if S.acces and S.acces.maitrise and not salons[S.acces.maitrise] then pb[#pb + 1] = id .. " : maitrise requise d'un salon inconnu" end
		local liste = table.clone(S.jeux or {})
		if S.epreuve then liste[#liste + 1] = S.epreuve end
		for _, j in ipairs(liste) do
			if vus[j.id] then pb[#pb + 1] = "jeu en double : " .. j.id end
			vus[j.id] = true
			if j.config and not AP:FindFirstChild(j.config) then pb[#pb + 1] = j.id .. " : configuration " .. j.config .. " absente" end
			if j.statut == "actif" and j.client and not AP:FindFirstChild(j.client) then pb[#pb + 1] = j.id .. " : client " .. j.client .. " absent" end
		end
	end
	return pb
end

return R
