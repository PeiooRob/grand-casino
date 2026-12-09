-- JardinJeux : jeux du Jardin du Casino. AUCUNE MISE : on joue pour le plaisir.
--  * echecs geants (clic piece puis case ; aucune regle imposee, bouton de remise en place),
--  * chasse aux 12 lanternes et coffre du labyrinthe (petites recompenses repetables : rendement decroissant commun),
--  * manege (le moteur est physique ; le serveur garde le controle du mouvement).
-- Les rebonds des trampolines sont gerees cote joueur (ClientJardin).
local Players = game:GetService("Players")
local CS = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local Recompenses = require(script.Parent:WaitForChild("Recompenses"))

local remotes = Instance.new("Folder"); remotes.Name = "JardinRemotes"; remotes.Parent = RS
local Msg = Instance.new("RemoteEvent"); Msg.Name = "Msg"; Msg.Parent = remotes
local function dire(p, txt) if p and p.Parent then Msg:FireClient(p, txt) end end

local jardin = workspace:WaitForChild("Ville"):WaitForChild("JardinJeux")

-- ===== manege : le serveur garde la main sur la physique =====
for _, plateau in ipairs(CS:GetTagged("PlateauManege")) do
	pcall(function() plateau:SetNetworkOwner(nil) end)
end

-- ===== chasse aux lanternes =====
local TOTAL = 12
local trouvees, derniereRecompense, dernierCoffre = {}, {}, {}
local function recompenser(p, credits, xp, raison, texte)
	local donne = Recompenses.Donner(p, credits, xp, raison)
	if donne and donne > 0 then dire(p, texte:format(donne)) else dire(p, "Plafond horaire de sécurité atteint : réessayez plus tard.") end
end
local function brancherLanterne(zone)
	if zone:GetAttribute("Branchee") then return end
	zone:SetAttribute("Branchee", true)
	local orbe = zone.Parent and zone.Parent:FindFirstChild("Orbe")
	zone.Touched:Connect(function(hit)
		local p = Players:GetPlayerFromCharacter(hit.Parent)
		if not p or zone:GetAttribute("Prise") then return end
		zone:SetAttribute("Prise", true)
		if orbe then orbe.Transparency = 1 end
		trouvees[p] = (trouvees[p] or 0) + 1
		local n = trouvees[p]
		dire(p, ("Lanterne %d/%d"):format(n, TOTAL))
		if n >= TOTAL then
			trouvees[p] = 0
			if os.clock() - (derniereRecompense[p] or -1e9) > 600 then
				derniereRecompense[p] = os.clock()
				recompenser(p, 400, 80, "arcade:chasse_lanternes", "Bravo ! Toutes les lanternes : +%d Crédits")
			else
				dire(p, "Bravo ! Récompense déjà reçue récemment : revenez dans quelques minutes.")
			end
		end
		task.delay(45, function() zone:SetAttribute("Prise", nil); if orbe then orbe.Transparency = 0 end end)
	end)
end
for _, z in ipairs(CS:GetTagged("LanterneJardin")) do brancherLanterne(z) end
CS:GetInstanceAddedSignal("LanterneJardin"):Connect(brancherLanterne)
Players.PlayerRemoving:Connect(function(p) trouvees[p] = nil; derniereRecompense[p] = nil; dernierCoffre[p] = nil end)

-- ===== coffre du labyrinthe =====
local function brancherCoffre(zone)
	if zone:GetAttribute("Branchee") then return end
	zone:SetAttribute("Branchee", true)
	zone.Touched:Connect(function(hit)
		local p = Players:GetPlayerFromCharacter(hit.Parent)
		if not p then return end
		if os.clock() - (dernierCoffre[p] or -1e9) < 600 then return end
		dernierCoffre[p] = os.clock()
		recompenser(p, 250, 50, "arcade:labyrinthe", "Vous avez trouvé le coffre du labyrinthe ! +%d Crédits")
	end)
end
for _, z in ipairs(CS:GetTagged("TresorLabyrinthe")) do brancherCoffre(z) end
CS:GetInstanceAddedSignal("TresorLabyrinthe"):Connect(brancherCoffre)

-- ===== echecs geants =====
local echecs = jardin:WaitForChild("Echecs")
local plateforme = echecs:WaitForChild("Plateforme")
local cx, cz = plateforme.Position.X, plateforme.Position.Z
local function caseXZ(i, j) return cx - 17.5 + i * 5, cz - 17.5 + j * 5 end
local pieces = {}
for _, m in ipairs(CS:GetTagged("PieceEchecs")) do pieces[#pieces + 1] = m end
local selection, dernierClic, cimetiere = {}, {}, { B = 0, N = 0 }
local function pieceEn(i, j)
	for _, m in ipairs(pieces) do if m:GetAttribute("I") == i and m:GetAttribute("J") == j then return m end end
end
local function placer(m, i, j)
	local x, z = caseXZ(i, j)
	local pos = m.PrimaryPart.Position
	m:PivotTo(m:GetPivot() + Vector3.new(x - pos.X, 0, z - pos.Z))
	m:SetAttribute("I", i); m:SetAttribute("J", j)
end
local function versCimetiere(m)
	local camp = m:GetAttribute("Camp")
	cimetiere[camp] += 1
	local k = cimetiere[camp]
	local x = cx + ((camp == "B") and -24.2 or 24.2)
	local z = cz - 20 + ((k - 1) % 16) * 2.6
	local pos = m.PrimaryPart.Position
	m:PivotTo(m:GetPivot() + Vector3.new(x - pos.X, 0, z - pos.Z))
	m:SetAttribute("I", -1); m:SetAttribute("J", -1)
end
local function deselect(p)
	local m = selection[p]
	if m then local h = m:FindFirstChild("SelectionPiece"); if h then h:Destroy() end end
	selection[p] = nil
end
local function select(p, m)
	deselect(p)
	selection[p] = m
	local h = Instance.new("Highlight"); h.Name = "SelectionPiece"; h.FillColor = Color3.fromRGB(255, 214, 90); h.OutlineColor = Color3.new(1, 1, 1); h.FillTransparency = 0.35; h.Parent = m
end
local function present(p)
	local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return false end
	if (hrp.Position - Vector3.new(cx, hrp.Position.Y, cz)).Magnitude > 70 then return false end
	local t = os.clock()
	if t - (dernierClic[p] or 0) < 0.15 then return false end
	dernierClic[p] = t
	return true
end
local function brancherPiece(m)
	for _, part in ipairs(m:GetDescendants()) do
		local cd = part:IsA("ClickDetector") and part
		if cd then
			cd.MouseClick:Connect(function(p)
				if not present(p) then return end
				local sel = selection[p]
				if not sel or not sel.Parent then select(p, m); return end
				if sel == m then deselect(p); return end
				if sel:GetAttribute("Camp") == m:GetAttribute("Camp") then select(p, m); return end
				local i, j = m:GetAttribute("I"), m:GetAttribute("J")
				versCimetiere(m); placer(sel, i, j); deselect(p)
			end)
		end
	end
end
for _, m in ipairs(pieces) do brancherPiece(m) end
for _, c in ipairs(CS:GetTagged("CaseEchecs")) do
	local cd = c:FindFirstChildOfClass("ClickDetector")
	if cd then
		cd.MouseClick:Connect(function(p)
			if not present(p) then return end
			local sel = selection[p]
			if not sel or not sel.Parent then return end
			local i, j = c:GetAttribute("I"), c:GetAttribute("J")
			local occ = pieceEn(i, j)
			if occ and occ ~= sel then
				if occ:GetAttribute("Camp") == sel:GetAttribute("Camp") then return end
				versCimetiere(occ)
			end
			placer(sel, i, j); deselect(p)
		end)
	end
end
local function remettre()
	for p in pairs(selection) do deselect(p) end
	cimetiere.B, cimetiere.N = 0, 0
	for _, m in ipairs(pieces) do placer(m, m:GetAttribute("InitI"), m:GetAttribute("InitJ")) end
end
local dernierReset = 0
for _, bouton in ipairs(CS:GetTagged("ResetEchecs")) do
	local pp = bouton:FindFirstChildOfClass("ProximityPrompt")
	if pp then pp.Triggered:Connect(function() if os.clock() - dernierReset > 3 then dernierReset = os.clock(); remettre() end end) end
end
Players.PlayerRemoving:Connect(function(p) deselect(p); dernierClic[p] = nil end)
print("[Jardin] jeux prets : " .. #pieces .. " pieces d'echecs, " .. #CS:GetTagged("LanterneJardin") .. " lanternes")
