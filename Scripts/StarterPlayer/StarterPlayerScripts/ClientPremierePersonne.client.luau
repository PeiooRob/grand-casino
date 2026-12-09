-- ClientPremierePersonne : vue a la premiere personne partout et tout le temps.
-- La souris est liberee automatiquement quand une fenetre du jeu est ouverte, et la touche Alt l'affiche ou la cache a tout moment.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local function forcer()
	player.CameraMode = Enum.CameraMode.LockFirstPerson
	player.CameraMinZoomDistance = 0.5
	player.CameraMaxZoomDistance = 0.5
end
forcer()
player.CharacterAdded:Connect(function() task.wait(0.2); forcer() end)
player:GetPropertyChangedSignal("CameraMode"):Connect(function() if player.CameraMode ~= Enum.CameraMode.LockFirstPerson then forcer() end end)

local FENETRES = { "AnalyseGui", "ArcadeGui", "MissionsGui", "RebirthGui", "ClassementsGui", "CartesGui", "EvenementsGui", "EconomieGui", "DefisGui", "ZonesFenetres", "CompagnonsGui", "AscenseurGui", "CartesMultiGui" }
local gui = Instance.new("ScreenGui"); gui.Name = "PremierePersonneGui"; gui.ResetOnSpawn = false; gui.DisplayOrder = 1; gui.Parent = playerGui
local modal = Instance.new("TextButton"); modal.Name = "LibereSouris"; modal.Text = ""; modal.BackgroundTransparency = 1; modal.Size = UDim2.fromOffset(0, 0); modal.Modal = true; modal.Visible = false; modal.Parent = gui
local astuce = Instance.new("TextLabel"); astuce.AnchorPoint = Vector2.new(0.5, 1); astuce.Position = UDim2.new(0.5, 0, 1, -24); astuce.Size = UDim2.fromOffset(360, 30)
astuce.BackgroundColor3 = Color3.fromRGB(14, 13, 18); astuce.BackgroundTransparency = 0.25; astuce.Font = Enum.Font.GothamBold; astuce.TextScaled = true; astuce.TextColor3 = Color3.fromRGB(226, 200, 150)
astuce.Text = "Alt : souris  ·  touches 1 à 9 : menus"; astuce.Parent = gui
local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0, 8); cr.Parent = astuce
local pad = Instance.new("UIPadding"); pad.PaddingTop = UDim.new(0, 5); pad.PaddingBottom = UDim.new(0, 5); pad.Parent = astuce
astuce.Visible = not UIS.TouchEnabled or UIS.KeyboardEnabled
task.delay(8, function() astuce.Visible = false end)

local altActif = false
local function fenetreOuverte()
	for _, n in ipairs(FENETRES) do
		local g = playerGui:FindFirstChild(n)
		if g and g:IsA("ScreenGui") and g.Enabled then return true end
	end
	return false
end
local function maj()
	modal.Visible = altActif or fenetreOuverte()
end
UIS.InputBegan:Connect(function(io, gp)
	if io.KeyCode == Enum.KeyCode.LeftAlt or io.KeyCode == Enum.KeyCode.RightAlt then
		altActif = not altActif
		maj()
	end
end)
-- surveille l'ouverture et la fermeture des fenetres
local function suivre(g)
	if g:IsA("ScreenGui") and table.find(FENETRES, g.Name) then g:GetPropertyChangedSignal("Enabled"):Connect(function() if not g.Enabled and not fenetreOuverte() then altActif = false end maj() end) end
end
for _, g in ipairs(playerGui:GetChildren()) do suivre(g) end
playerGui.ChildAdded:Connect(suivre)
maj()
