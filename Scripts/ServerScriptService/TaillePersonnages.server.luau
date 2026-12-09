-- TaillePersonnages : agrandit chaque personnage a l'echelle du casino (reglage CasinoConfig.TAILLE_PERSO).
local Players = game:GetService("Players")
local CFG = require(game:GetService("ReplicatedStorage"):WaitForChild("CasinoConfig"))
local function appliquer(char)
	local f = CFG.TAILLE_PERSO or 1
	if f == 1 then return end
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then return end
	task.wait(0.3)
	local ok, err = pcall(function() char:ScaleTo(f) end)
	if not ok then warn("[Taille] echec : " .. tostring(err)) end
	char:SetAttribute("Echelle", f)
end
local function brancher(p)
	p.CharacterAppearanceLoaded:Connect(appliquer)
	if p.Character and p:HasAppearanceLoaded() then task.spawn(appliquer, p.Character) end
end
for _, p in ipairs(Players:GetPlayers()) do brancher(p) end
Players.PlayerAdded:Connect(brancher)
