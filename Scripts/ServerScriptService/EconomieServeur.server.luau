require(script.Parent:WaitForChild("Evenements"))
require(script.Parent:WaitForChild("Prestige"))
require(script.Parent:WaitForChild("Zones"))
require(script.Parent:WaitForChild("Classements"))
require(script.Parent:WaitForChild("EffetsTemporaires"))
require(script.Parent:WaitForChild("Missions"))
require(script.Parent:WaitForChild("Statistiques"))
require(script.Parent:WaitForChild("JournalEconomie"))
-- EconomieServeur : demarre le systeme economique (chargement / sauvegarde des joueurs).
local Profils = require(script.Parent:WaitForChild("Profils"))
local Portefeuille = require(script.Parent:WaitForChild("Portefeuille"))
local Progression = require(script.Parent:WaitForChild("Progression"))
local Recompenses = require(script.Parent:WaitForChild("Recompenses"))
Profils.Demarrer()

-- Passerelle de TEST, creee uniquement dans Studio (jamais en ligne) : permet d'appeler les modules
-- reellement en cours d'execution depuis les outils de verification.
if game:GetService("RunService"):IsStudio() then
	local modules = { Profils = Profils, Portefeuille = Portefeuille, Progression = Progression, Recompenses = Recompenses,
		Quotidien = require(script.Parent:WaitForChild("Quotidien")), Boutique = require(script.Parent:WaitForChild("Boutique")), Cosmetiques = require(script.Parent:WaitForChild("Cosmetiques")) }
	local bf = Instance.new("BindableFunction")
	bf.Name = "TestEconomie"
	bf.OnInvoke = function(nomModule, nomFonction, ...)
		local m = modules[nomModule]
		local f = m and m[nomFonction]
		if type(f) ~= "function" then return nil, "fonction inconnue" end
		return f(...)
	end
	bf.Parent = game.ServerStorage
end
print("[Economie] systeme demarre")
