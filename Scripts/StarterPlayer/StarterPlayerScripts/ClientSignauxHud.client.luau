-- ClientSignauxHud : Roblox vide le PlayerGui a chaque reapparition du personnage, ce qui detruisait les signaux
-- d'ouverture des fenetres (boutons REBIRTH, INDEX, QUESTS, LEADERBOARD, ZONES, PETS du HUD).
-- On range chaque signal, des sa creation, dans un ScreenGui qui n'est jamais reinitialise : ses liaisons sont conservees.
local Players = game:GetService("Players")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local NOMS = { OuvrirRebirth = true, OuvrirIndex = true, OuvrirMissions = true, OuvrirClassements = true, OuvrirZones = true, OuvrirCompagnons = true, OuvrirTitres = true }
local abri = playerGui:FindFirstChild("SignauxHud") or Instance.new("ScreenGui")
abri.Name = "SignauxHud"; abri.ResetOnSpawn = false; abri.Enabled = false; abri.Parent = playerGui
local function ranger(x)
	if x:IsA("BindableEvent") and NOMS[x.Name] and x.Parent == playerGui then
		local deja = abri:FindFirstChild(x.Name)
		if deja and deja ~= x then deja:Destroy() end
		x.Parent = abri
	end
end
for _, x in ipairs(playerGui:GetChildren()) do task.defer(ranger, x) end
playerGui.ChildAdded:Connect(function(x) task.defer(ranger, x) end)
