-- ClientEmotes : emotes debloquees (calendrier de connexion). Touche B : Applaudir.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local ANIMS = { applaudir = { R15 = "rbxassetid://507770677", R6 = "rbxassetid://129423030" } }
local enCours = nil
local function possede(nom)
	local l = player:GetAttribute("CasinoEmotes") or ""
	for x in tostring(l):gmatch("[^,]+") do if x == nom then return true end end
	return false
end
UIS.InputBegan:Connect(function(io, gp)
	if gp or io.KeyCode ~= Enum.KeyCode.B or not possede("applaudir") then return end
	local ch = player.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if not animator then return end
	if enCours then enCours:Stop() end
	local a = Instance.new("Animation")
	a.AnimationId = (hum.RigType == Enum.HumanoidRigType.R15) and ANIMS.applaudir.R15 or ANIMS.applaudir.R6
	enCours = animator:LoadAnimation(a)
	enCours:Play()
	task.delay(3, function() if enCours then enCours:Stop() end end)
end)
