--!strict
-- SiegesHall (D-74, 15/12/2026) : places assises du mobilier du hall.
-- Chaque Seat porte l'étiquette « SiegeHall » et CanTouch = false : passer à côté ne fait jamais asseoir.
-- L'invite n'apparaît que face à l'assise (vue directe exigée : rien à travers le dossier).
-- On s'assoit par l'invite « S'asseoir » (ProximityPrompt), on se relève en sautant.
-- Le serveur vérifie la distance, la place libre et l'état du personnage.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local DISTANCE_INVITE = 6
local DISTANCE_MAX = 9
local DELAI = 0.6

local dernierAppel: { [Player]: number } = {}
local branches: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any

local function brancher(objet: Instance)
	if not objet:IsA("Seat") or branches[objet] then
		return
	end
	branches[objet] = true
	local siege = objet :: Seat
	siege.CanTouch = false

	local attache = siege:FindFirstChild("PointInvite") :: Attachment?
	if not attache then
		local a = Instance.new("Attachment")
		a.Name = "PointInvite"
		a.Position = Vector3.new(0, 0.6, -(siege.Size.Z / 2 - 0.35))
		a.Parent = siege
		attache = a
	end
	local invite = Instance.new("ProximityPrompt")
	invite.ActionText = "S'asseoir"
	invite.ObjectText = if siege:GetAttribute("Meuble") == "Canape_M1" then "Canapé" else "Banquette"
	invite.HoldDuration = 0
	invite.MaxActivationDistance = DISTANCE_INVITE
	invite.RequiresLineOfSight = true
	invite.Parent = attache

	local function majInvite()
		invite.Enabled = siege.Occupant == nil
	end
	siege:GetPropertyChangedSignal("Occupant"):Connect(majInvite)
	majInvite()

	invite.Triggered:Connect(function(joueur: Player)
		local maintenant = os.clock()
		if (dernierAppel[joueur] or 0) + DELAI > maintenant then
			return
		end
		dernierAppel[joueur] = maintenant
		if siege.Occupant ~= nil or siege.Disabled or not siege:IsDescendantOf(workspace) then
			return
		end
		local perso = joueur.Character
		local hum = perso and perso:FindFirstChildOfClass("Humanoid")
		local racine = perso and perso:FindFirstChild("HumanoidRootPart")
		if not hum or not racine or not racine:IsA("BasePart") or hum.Health <= 0 or hum.SeatPart ~= nil then
			return
		end
		if (racine.Position - siege.Position).Magnitude > DISTANCE_MAX then
			return
		end
		siege:Sit(hum)
	end)
end

for _, objet in CollectionService:GetTagged("SiegeHall") do
	task.spawn(brancher, objet)
end
CollectionService:GetInstanceAddedSignal("SiegeHall"):Connect(brancher)
Players.PlayerRemoving:Connect(function(joueur)
	dernierAppel[joueur] = nil
end)
