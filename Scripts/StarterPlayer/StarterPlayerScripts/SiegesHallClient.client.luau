--!strict
-- SiegesHallClient (D-74, 15/12/2026) : complète le script serveur SiegesHall.
-- L'invite « S'asseoir » d'une place n'est active, pour ce joueur, que s'il se tient devant l'assise
-- (jamais derrière un dossier), qu'il n'est pas déjà assis et que la place est libre.
-- Changement local, rien n'est envoyé au serveur.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local joueur = Players.LocalPlayer
local PORTEE = 12
local PERIODE = 0.2

while true do
	task.wait(PERIODE)
	local perso = joueur.Character
	local racine = perso and perso:FindFirstChild("HumanoidRootPart")
	local humanoide = perso and perso:FindFirstChildOfClass("Humanoid")
	local dejaAssis = humanoide ~= nil and humanoide.SeatPart ~= nil
	if racine and racine:IsA("BasePart") then
		for _, objet in CollectionService:GetTagged("SiegeHall") do
			if objet:IsA("Seat") and objet:IsDescendantOf(workspace) then
				local attache = objet:FindFirstChild("PointInvite")
				local invite = attache and attache:FindFirstChildOfClass("ProximityPrompt")
				if invite then
					local ecart = racine.Position - objet.Position
					if ecart.Magnitude < PORTEE then
						invite.Enabled = objet.Occupant == nil and not dejaAssis and ecart:Dot(objet.CFrame.LookVector) > 0
					end
				end
			end
		end
	end
end
