-- ClientAscenseursCabines (J2, D-77) : messages des ascenseurs collectifs (choix, refus, cabine complete,
-- inactivite, portes, secours). Le tableau mural, les indicateurs, les portes animees et les sons viendront en J3.
-- Le serveur ne bloque jamais les commandes du joueur : rien a rendre ici en cas d'interruption.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local joueur = Players.LocalPlayer
local remotes = RS:WaitForChild("AscenseurRemotes")
local RE_Retour = remotes:WaitForChild("Retour")
local RE_Trajet = remotes:WaitForChild("Trajet")

local NOIR, OR, BLANC, ROUGE = Color3.fromRGB(14, 13, 18), Color3.fromRGB(226, 186, 92), Color3.fromRGB(240, 236, 228), Color3.fromRGB(200, 60, 70)
local ALERTES = { refus = true, retour = true, portes = true, complet = true, secours = true, inactif = true }

local gui = Instance.new("ScreenGui")
gui.Name = "AscenseurMessages"
gui.ResetOnSpawn = false
gui.DisplayOrder = 46
gui.Parent = joueur:WaitForChild("PlayerGui")

local cadre = Instance.new("Frame")
cadre.AnchorPoint = Vector2.new(0.5, 0)
cadre.Position = UDim2.new(0.5, 0, 0, 140)
cadre.Size = UDim2.new(0.9, 0, 0, 44)
cadre.BackgroundColor3 = NOIR
cadre.BackgroundTransparency = 0.08
cadre.Visible = false
cadre.Parent = gui
Instance.new("UICorner", cadre).CornerRadius = UDim.new(0, 12)
local trait = Instance.new("UIStroke")
trait.Color = OR
trait.Thickness = 2
trait.Parent = cadre
local taille = Instance.new("UISizeConstraint")
taille.MaxSize = Vector2.new(440, 44)
taille.Parent = cadre
local texte = Instance.new("TextLabel")
texte.BackgroundTransparency = 1
texte.Size = UDim2.new(1, -24, 1, -12)
texte.Position = UDim2.fromOffset(12, 6)
texte.Font = Enum.Font.GothamBold
texte.TextScaled = true
texte.TextColor3 = BLANC
texte.Parent = cadre

local jeton = 0
local function afficher(t, alerte)
	jeton += 1
	local j = jeton
	texte.Text = t
	trait.Color = alerte and ROUGE or OR
	cadre.Visible = true
	task.delay(3, function()
		if j == jeton then cadre.Visible = false end
	end)
end

RE_Retour.OnClientEvent:Connect(function(m)
	if type(m) == "table" and type(m.texte) == "string" then afficher(m.texte, ALERTES[m.code]) end
end)

-- au depart, l'ancien menu des etages se referme s'il etait reste ouvert
RE_Trajet.OnClientEvent:Connect(function(m)
	if type(m) ~= "table" then return end
	if m.etape == "depart" then
		local g = joueur.PlayerGui:FindFirstChild("AscenseurGui")
		if g then g.Enabled = false end
	end
end)
