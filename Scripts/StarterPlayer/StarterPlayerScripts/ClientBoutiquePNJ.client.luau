-- ClientBoutiquePNJ : bulle de dialogue du vendeur, puis ouverture de l'onglet Boutique du menu.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local player = Players.LocalPlayer
RS:WaitForChild("BoutiqueRemotes"):WaitForChild("Accueil").OnClientEvent:Connect(function(pnj, phrase)
	local tete = pnj and pnj:FindFirstChild("Head")
	if tete then pcall(function() TextChatService:DisplayBubble(tete, phrase) end) end
	task.wait(0.8)
	local evt = player.PlayerGui:FindFirstChild("OuvrirMenuCasino")
	if evt then evt:Fire("Boutique") end
end)
