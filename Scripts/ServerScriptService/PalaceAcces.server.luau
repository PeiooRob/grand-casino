-- PalaceAcces : ascenseur prive (4e etage) vers le Grand Palace, reserve aux joueurs Prestige ; retour ;
-- mur des legendes alimente par le classement Prestige.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Zones = require(script.Parent:WaitForChild("Zones"))
local Classements = require(script.Parent:WaitForChild("Classements"))
local remotes = RS:WaitForChild("VaultRemotes")
local RE_Passage, RE_Message = remotes:WaitForChild("Passage"), remotes:WaitForChild("Message")
local GP = workspace:WaitForChild("GrandCasino"):WaitForChild("GrandPalace")

local HAUT = CFrame.lookAt(Vector3.new(0, 103.5, 58), Vector3.new(0, 103.5, 80))
local BAS = CFrame.lookAt(Vector3.new(0, 83.5, -57), Vector3.new(0, 83.5, -40))
local occupe = {}
local function prompt(part, action, objet)
	local att = Instance.new("Attachment"); att.Parent = part
	local pp = Instance.new("ProximityPrompt"); pp.ActionText = action; pp.ObjectText = objet; pp.KeyboardKeyCode = Enum.KeyCode.E
	pp.MaxActivationDistance = 9; pp.HoldDuration = 0.5; pp.RequiresLineOfSight = false; pp.Parent = att
	return pp
end
local function deplacer(player, cf)
	if occupe[player] then return end
	occupe[player] = true
	RE_Passage:FireClient(player)
	task.wait(0.6)
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if hrp then hrp.CFrame = cf end
	task.wait(0.4)
	occupe[player] = nil
end
prompt(GP:WaitForChild("AscenseurPrive"):WaitForChild("PortesPrivees"), "Monter", "Grand Palace").Triggered:Connect(function(player)
	if Zones.APlace(player, "palace") then deplacer(player, HAUT)
	else RE_Message:FireClient(player, "Ascenseur privé : réservé aux joueurs Prestige. Fais un Rebirth pour y accéder.") end
end)
prompt(GP:WaitForChild("AscenseurRetour"):WaitForChild("PortesAscenseur"), "Redescendre", "Ascenseur").Triggered:Connect(function(player) deplacer(player, BAS) end)

-- mur des legendes
local mur = GP:WaitForChild("Pavillon"):WaitForChild("PanneauLegendes")
local gui = Instance.new("SurfaceGui"); gui.Face = Enum.NormalId.Front; gui.LightInfluence = 0.3; gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize; gui.CanvasSize = Vector2.new(960, 240); gui.Parent = mur
local titre = Instance.new("TextLabel"); titre.Size = UDim2.new(1, 0, 0.2, 0); titre.BackgroundTransparency = 1; titre.Font = Enum.Font.Fondamento; titre.TextScaled = true; titre.TextColor3 = Color3.fromRGB(226, 200, 150); titre.Text = "MUR DES LÉGENDES"; titre.Parent = gui
local liste = Instance.new("TextLabel"); liste.Size = UDim2.new(1, -40, 0.76, 0); liste.Position = UDim2.new(0, 20, 0.22, 0); liste.BackgroundTransparency = 1; liste.Font = Enum.Font.Gotham; liste.TextScaled = true; liste.TextColor3 = Color3.fromRGB(235, 232, 225); liste.TextYAlignment = Enum.TextYAlignment.Top; liste.Parent = gui
local function chiffre(n) local R = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X" }; return R[n] or tostring(n) end
task.spawn(function()
	while true do
		local ok, top = pcall(Classements.Cache, "prestige")
		local lignes = {}
		if ok and type(top) == "table" then
			for i, e in ipairs(top) do
				if i > 10 then break end
				local v = tonumber(e.valeur or e.value or e.score) or 0
				if v > 0 then lignes[#lignes + 1] = ("%d. %s  —  Prestige %s"):format(i, tostring(e.nom or e.name or "?"), chiffre(v)) end
			end
		end
		liste.Text = #lignes > 0 and table.concat(lignes, "      ") or "Aucune légende pour l'instant. Qui sera la toute première ?"
		task.wait(300)
	end
end)
Players.PlayerRemoving:Connect(function(p) occupe[p] = nil end)
