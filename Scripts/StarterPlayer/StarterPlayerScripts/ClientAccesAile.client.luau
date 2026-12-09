-- ClientAccesAile : portes des salons de l'Aile Prestige chez CE joueur (ouvertes s'il a l'acces, voile solide sinon)
-- et avis d'acces (salon debloque, acces refuse). Le serveur (AccesAilePrestige) decide ; ce script n'affiche que l'etat.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local joueur = Players.LocalPlayer

-- couleur du voile de chaque salon (attribut "Salon" de la porte)
local VOILES = {
	Rubis = { couleur = Color3.fromRGB(200, 30, 60) },
	Saphir = { couleur = Color3.fromRGB(50, 110, 255) },
}

local portes = {}  -- [part] = salon

local function chercherPortes()
	local gc = workspace:FindFirstChild("GrandCasino")
	local ap = gc and gc:FindFirstChild("AilePrestige")
	local pt = ap and ap:FindFirstChild("Portes")
	if not pt then return end
	for _, d in ipairs(pt:GetDescendants()) do
		if d:IsA("BasePart") and d:GetAttribute("Salon") and not portes[d] then portes[d] = d:GetAttribute("Salon") end
	end
end

local function acces()
	local t = {}
	for s in string.gmatch(joueur:GetAttribute("AileAcces") or "", "[^,]+") do t[s] = true end
	return t
end

local function appliquer()
	local a = acces()
	for p, salon in pairs(portes) do
		if p.Parent then
			if a[salon] then
				p.CanCollide = false
				p.Transparency = 1
			else
				p.CanCollide = true
				p.Material = Enum.Material.Neon
				p.Color = (VOILES[salon] or VOILES.Saphir).couleur
				p.Transparency = 0.55
			end
		else
			portes[p] = nil
		end
	end
end

-- avis a l'ecran
local gui = Instance.new("ScreenGui")
gui.Name = "AvisAccesAile"
gui.ResetOnSpawn = false
gui.DisplayOrder = 40
gui.Parent = joueur:WaitForChild("PlayerGui")
local cadre = Instance.new("Frame")
cadre.AnchorPoint = Vector2.new(0.5, 0)
cadre.Position = UDim2.new(0.5, 0, 0, -120)
cadre.Size = UDim2.new(0.62, 0, 0, 64)
cadre.BackgroundColor3 = Color3.fromRGB(10, 20, 58)
cadre.BackgroundTransparency = 0.08
cadre.Parent = gui
Instance.new("UICorner", cadre).CornerRadius = UDim.new(0, 12)
local trait = Instance.new("UIStroke", cadre)
trait.Color = Color3.fromRGB(214, 172, 84); trait.Thickness = 2
local lim = Instance.new("UISizeConstraint", cadre)
lim.MaxSize = Vector2.new(640, 90)
local texte = Instance.new("TextLabel")
texte.BackgroundTransparency = 1
texte.Size = UDim2.new(1, -24, 1, -12)
texte.Position = UDim2.fromOffset(12, 6)
texte.TextWrapped = true
texte.TextScaled = true
texte.FontFace = Font.new("rbxasset://fonts/families/JosefinSans.json", Enum.FontWeight.SemiBold)
texte.TextColor3 = Color3.fromRGB(242, 230, 200)
texte.Parent = cadre
Instance.new("UITextSizeConstraint", texte).MaxTextSize = 22

local jeton = 0
local function avis(msg, couleur)
	jeton += 1
	local j = jeton
	texte.Text = msg
	trait.Color = couleur or Color3.fromRGB(214, 172, 84)
	TweenService:Create(cadre, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, 0, 0, 70) }):Play()
	task.delay(4, function()
		if j == jeton then TweenService:Create(cadre, TweenInfo.new(0.3), { Position = UDim2.new(0.5, 0, 0, -120) }):Play() end
	end)
end

local remotes = RS:WaitForChild("AilePrestige"):WaitForChild("Remotes")
remotes:WaitForChild("AccesAile").OnClientEvent:Connect(function(d)
	if type(d) ~= "table" then return end
	if d.type == "debloque" then
		avis(tostring(d.nom or d.salon) .. " débloqué – accès acquis définitivement", Color3.fromRGB(120, 175, 255))
	elseif d.type == "refus" then
		avis(tostring(d.texte or "Accès réservé."), Color3.fromRGB(230, 90, 110))
	end
end)

joueur:GetAttributeChangedSignal("AileAcces"):Connect(appliquer)
task.spawn(function()
	while true do
		chercherPortes()
		appliquer()
		task.wait(4)
	end
end)
