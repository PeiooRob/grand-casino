-- AzureNetworkConfig : reglages PARTAGES d'Azure Network (Salon Saphir, Aile Prestige).
-- Etape 5 du plan (10/12/2026) : difficultes, etoiles, bareme et reglages definitifs de la premiere version.
-- Les montants des etoiles sont INCHANGES (D-42, AN-8). Le jeu reste INVISIBLE tant que STATUT ~= "actif" (etape 12).
-- Archive de la version precedente : ServerStorage.AncienneVersionScripts.AzureNetworkConfig_AvantAzureNetwork.
local C = {}

C.ID = "AzureNetwork"           -- sauvegarde : AilePrestige.Saphir.AzureNetwork
C.SALON = "Saphir"
C.ATTRIBUT_BORNE = "AZURE_NETWORK"      -- = attribut JeuPrevu des bornes de l'Observatoire des Flux
C.JEU_STATS = "azurenetwork"
C.TITRE = "AZURE NETWORK"
C.SOUS_TITRE = "Observatoire des Flux  ·  Salon Saphir  ·  Solo"
C.TALENT = "LOGIQUE"
C.STATUT = "a_programmer"

C.DIFFICULTES = {
	-- (14/12/2026, K-28) textes raccourcis : sur telephone (texte agrandi a 27 px), ils depassaient la carte (440 px)
	{ id = "normal", nom = "NORMAL", texte = "Relier les premiers nœuds", couleur = Color3.fromRGB(140, 235, 255) },
	{ id = "avance", nom = "AVANCÉ", texte = "Flux croisés, relais et échangeurs", couleur = Color3.fromRGB(70, 220, 255) },
	{ id = "expert", nom = "EXPERT", texte = "Pertes d'énergie, nœuds instables", couleur = Color3.fromRGB(40, 150, 240) },
	{ id = "hyper", nom = "HYPER", texte = "Trois phases, avaries annoncées", couleur = Color3.fromRGB(242, 208, 128) },
}

C.ETOILES = {
	{ texte = "Rétablir un réseau Normal ou plus", credits = 500, xp = 200 },
	{ texte = "Rétablir un réseau Avancé ou plus", credits = 1000, xp = 300 },
	{ texte = "Rétablir un réseau Expert ou Hyper", credits = 1800, xp = 500 },
	-- (14/12/2026, K-21) texte raccourci, regle inchangee : exact en Expert, ecart d'au plus 1 en Hyper
	{ texte = "Matériel minimal en Expert (Hyper : à 1 près)", credits = 3000, xp = 750 },
	{ texte = "Hyper : rétablir les trois phases dans le temps imparti", credits = 4800, xp = 1200 },
}

-- record par difficulte : meilleur score ; a part, meilleur temps et plus petit ecart de materiel
C.RECORD = { valeur = "score", sens = "max", unite = "points", secondaires = { "temps", "ecart" } }

-- Reglages du serveur. PROVISOIRES et reglables apres les simulations et les essais reels (D-46, D-47) : limite Hyper, bareme.
C.REGLAGES = {
	QUOTA = 3,                -- modifications autorisees par transition (mode Hyper)
	LIMITE_HYPER = 720,       -- chrono Hyper : 12 min
	TAILLE_RESERVE = 3,       -- cartes preparees a l'avance, par difficulte
	DUREE_MAX = 1800,         -- une partie ne peut pas durer plus de 30 min (toutes difficultes)
	CELEBRATION = 2.5,        -- s apres la victoire avant le bilan
	INTERVALLE_MIN = 0.06,    -- s entre deux intentions acceptees (anti-script)
	TRANCHE_CALCUL = 0.008,   -- s de calcul au plus avant de ceder la main (taches de fond)
	TEMPS_HUMAIN_PAR_ACTION = 0.15, -- reussite plus rapide que 0,15 s par action + 1 s : partie non validee
	ANOMALIES_MAX = 60,       -- intentions malformees au-dela desquelles la partie n'est pas validee
}
-- Bareme PROVISOIRE du score (etape 11 : reglage final)
C.BAREME = {
	base = { normal = 1000, avance = 1500, expert = 2200, hyper = 3000 },
	materielMax = 1500, materielPas = 250, -- 1 500 si materiel minimal, -250 par segment d'ecart
	tempsMax = 1000,                      -- Expert et Hyper seulement
	tRefExpert = 480,                     -- 8 min, ajuste par le facteurTemps de la carte
}
-- Controle de faisabilite (mode Hyper) : principal, puis secours si le principal ne conclut pas (JH-3, 10/12/2026)
C.VERIFICATION = {
	principal = { limiteNoeuds = 400000, capViable = 5000 },
	secours = { limiteNoeuds = 4000000, capViable = 50000 },
}

-- (14/12/2026, etape 7c, D-56) lignes du BILAN COMMUN de l'Aile (affichage seulement) : le score, les etoiles, les records,
-- les Credits et l'XP restent ceux du moteur commun, inchanges. res = resultat du serveur (AzureNetwork.Resultat).
-- Au plus 5 lignes (place prevue par le bilan commun) ; le code de carte n'apparait qu'ici, apres la cloture.
local RAISONS = { temps = "Temps écoulé", abandon = "Partie abandonnée", duree_max = "Durée maximale atteinte", en_cours = "Partie interrompue" }
function C.Temps(t)
	t = math.max(0, math.floor((t or 0) + 0.5))
	return string.format("%02d:%02d", t // 60, t % 60)
end
-- (14/12/2026, etape 7c) ligne d'information des cartes de difficulte du menu commun (sans elle, le menu ne s'ouvrait pas)
function C.InfoCarte(D)
	if D.id == "hyper" then
		return C.Temps(C.REGLAGES.LIMITE_HYPER) .. "   ·   " .. C.REGLAGES.QUOTA .. " modifications par phase"   -- (K-28) "3 phases" figure deja dans le texte
	elseif D.id == "expert" then
		return "Le temps compte dans le score"
	end
	return "Sans chronomètre"
end
-- (14/12/2026) ligne RECORD des cartes du menu commun. Sans elle, le menu calculait un pourcentage de precision
-- (absente d'Azure Network) et echouait des qu'un record existait.
function C.TexteRecord(r)
	if not r then return nil end
	local s = tostring(math.floor(r.score or 0)):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
	-- (14/12/2026, D-58) ligne courte : sur telephone, l'ancienne ligne "meilleur temps ... · reseau optimal" debordait
	-- sur le texte de la carte des qu'un record existait
	local ecart = r.ecart and ((r.ecart == 0) and "optimal" or ("écart +" .. r.ecart)) or "—"
	return s, C.Temps(r.temps) .. "  ·  " .. ecart
end
-- (14/12/2026, K-22) lettre du losange du bilan, selon l'ecart au materiel minimal d'un reseau REUSSI :
-- S = reseau optimal (ecart 0), A = +1, B = +2 ou +3, C = au-dela. Abandon ou defaite : pas de lettre ("-").
function C.Note(ecart)
	ecart = tonumber(ecart)
	if not ecart then return nil end
	if ecart <= 0 then return "S" elseif ecart <= 1 then return "A" elseif ecart <= 3 then return "B" end
	return "C"
end

-- (14/12/2026, D-58) progression obligatoire des difficultes : NORMAL -> AVANCE -> EXPERT -> HYPER.
-- Lue par le module partage AilePrestige.ProgressionDifficultes (moteur commun et client commun).
--   condition = "victoire" : une victoire VALIDEE par le serveur a une difficulte ouvre la suivante, pour toujours ;
--   recordVictoire = true : les records d'Azure Network n'existent que pour des victoires (conservation des acquis).
C.PROGRESSION = { condition = "victoire", recordVictoire = true }

-- (14/12/2026, K-29, accord du proprietaire) lettre du losange du bilan coloree et animee selon le rang :
-- S or lumineux (reflet, pulsation, eclats), A bleu saphir (leger eclat), B argent, C bronze, « - » gris fixe.
-- Option du client commun, desactivee par defaut : seuls les jeux qui la declarent l'utilisent.
C.NOTES_COULEURS = true

-- (15/12/2026, D-66, accord du proprietaire) options REUTILISABLES du client commun et du serveur commun, activees
-- ici seulement ; un jeu qui ne les declare pas garde exactement le comportement d'avant.
--   TUTO_JOUER_DIRECT : « Jouer directement » (accueil du tutoriel) et « Jouer en Normal » (ecran final) lancent une
--                       vraie partie de cette difficulte (1 = NORMAL), par la demande habituelle : le serveur refait
--                       tous ses controles (acces, borne, distance, progression).
--   BOUTON_REGLES     : bouton RÈGLES du menu commun (touche H, X a la manette) ; panneau fourni par le client du jeu.
--   TUTO_INACTIF, TUTO_MAX : mode "tutoriel" du menu cote serveur (s) : fermeture apres 5 min sans activite ou 30 min
--                       au total ; le serveur borne ces valeurs (au plus 10 min et 1 h).
C.TUTO_JOUER_DIRECT = 1
C.BOUTON_REGLES = true
C.TUTO_INACTIF = 300
C.TUTO_MAX = 1800

-- (14/12/2026, etape 7 bis, maquette 5 validee avec ajustements) assistance visuelle, AFFICHAGE SEULEMENT :
-- aucun effet sur les regles, le score, les etoiles, les recompenses ni la progression. Aucune aide ne donne la solution.
-- Toujours disponibles, quel que soit le niveau : cout, capacite et apercu du conduit, badges dynamiques, legende (touche L),
-- diagnostic complet (touche F, bouton Diagnostic). Reglage du joueur (legende) : "auto" (par defaut), "toujours", "reduites".
--   destinations : surbrillance des destinations compatibles (toutes difficultes en automatique, D du 14/12/2026)
--   consequences : "completes" (source, destination, materiel) ou "materiel" (cout et materiel seulement)
--   etat         : etat du reseau en direct ("phrases", "symboles" ou "aucun")
--   cause        : phrase courte qui explique la regle a l'origine d'une erreur
--   legende      : "ouverte" ou "repliee" au debut de la partie (toujours consultable)
--   bilan        : bilan d'energie (livree, manque, surplus, perdue, bloquee, produite)
--   conseils     : rappel apres RAPPEL s sans action et phrase guidee : reserves au mode Normal dans tous les cas
C.AIDES = {
	NIVEAUX = {
		{ destinations = true, consequences = "completes", etat = "phrases", cause = true, legende = "ouverte", bilan = true, conseils = true },   -- Normal
		{ destinations = true, consequences = "completes", etat = "phrases", cause = true, legende = "repliee", bilan = true, conseils = false },  -- Avance
		{ destinations = true, consequences = "materiel", etat = "symboles", cause = false, legende = "repliee", bilan = true, conseils = false }, -- Expert
		{ destinations = true, consequences = "materiel", etat = "aucun", cause = false, legende = "repliee", bilan = false, conseils = false },   -- Hyper
	},
	REDUITES = { destinations = false, consequences = "materiel", etat = "aucun", cause = false, legende = "repliee", bilan = false, conseils = false },
	RAPPEL = 60,
}

function C.LignesResultats(res)
	local l = {}
	local cout, mini = 0, 0
	for _, ph in ipairs(res.phases or {}) do cout += ph.cout or 0; mini += ph.minimum or 0 end
	local nPh = (res.diff == 4) and 3 or 1
	if res.reussi then
		local ecart = res.ecartTotal or 0
		l[#l + 1] = { "MATÉRIEL UTILISÉ", tostring(cout) .. "   (minimum " .. tostring(mini) .. ")" }
		l[#l + 1] = { "RÉSEAU OPTIMAL", (ecart == 0) and "Distinction obtenue" or ("+" .. ecart .. " au-dessus du minimum") }
		l[#l + 1] = { "TEMPS", C.Temps(res.temps) }
		if nPh > 1 then l[#l + 1] = { "PHASES RÉTABLIES", #(res.phases or {}) .. " / " .. nPh } end
	else
		l[#l + 1] = { "ISSUE", RAISONS[res.raison] or "Réseau non rétabli" }
		l[#l + 1] = { "PHASES RÉTABLIES", #(res.phases or {}) .. " / " .. nPh }
	end
	l[#l + 1] = { "CARTE", tostring(res.code or "—") }
	return l
end

return C
