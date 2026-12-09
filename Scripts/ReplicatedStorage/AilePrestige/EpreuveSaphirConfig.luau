-- EpreuveSaphirConfig : reglages PARTAGES de l'epreuve finale du Salon Saphir (le Coeur de Saphir) - PREPARATION.
-- Epreuve NON PROGRAMMEE. Modele : EpreuveRubis (enchainement des trois jeux du salon, vies partagees, chronometre).
local C = {}

C.ID = "EpreuveSaphir"          -- sauvegarde : AilePrestige.Saphir.EpreuveSaphir (Eveil, Maitre, Recompense, Victoires...)
C.SALON = "Saphir"
C.ATTRIBUT_BORNE = "EPREUVE_SAPHIR"     -- = attribut JeuPrevu du pupitre du sanctuaire
C.JEU_STATS = "epreuvesaphir"
C.TITRE = "LE CŒUR DE SAPHIR"
C.SOUS_TITRE = "Épreuve finale  ·  Salon Saphir  ·  Solo"
C.STATUT = "a_programmer"
C.ETOILES_REQUISES = 15
C.VIES = 3

C.PHASES = {
	{ id = "tactics", nom = "SAPPHIRE TACTICS", talent = "STRATÉGIE" },
	{ id = "network", nom = "AZURE NETWORK", talent = "LOGIQUE" },
	{ id = "control", nom = "SAPPHIRE CONTROL", talent = "MAÎTRISE" },
}

-- premiere reussite : recompenses uniques (plafond economique du casino : 10 000 credits par operation)
C.RECOMPENSE = { credits = 10000, xp = 4000, titre = "Maître Saphir", objet = "aura_saphir" }

C.DIFFICULTES = {
	{ id = "epreuve", nom = "L'ÉPREUVE", texte = "Tactics, Network puis Control  ·  3 vies partagées", couleur = Color3.fromRGB(90, 160, 255) },
}
C.ETOILES = {}

-- record : meilleur temps ; classement : valeur entiere croissante quand le temps baisse (meme principe que le Rubis)
C.RECORD = { valeur = "temps", sens = "min", unite = "secondes", secondaires = { "vies" } }
function C.ValeurClassement(t) return math.max(0, 10000000 - math.floor((t or 0) * 100)) end

return C
