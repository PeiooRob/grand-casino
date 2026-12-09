-- BoutiquePNJ : Vincent, le vendeur de la boutique du hall. "Parler" -> phrase d'accueil + ouverture de la boutique.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local remotes = RS:FindFirstChild("BoutiqueRemotes") or Instance.new("Folder"); remotes.Name = "BoutiqueRemotes"; remotes.Parent = RS
local RE = remotes:FindFirstChild("Accueil") or Instance.new("RemoteEvent"); RE.Name = "Accueil"; RE.Parent = remotes

local PHRASES = {
	"Bonsoir ! Bienvenue à la boutique du Grand Casino.",
	"Un costume pour briller ce soir ? Jetez un œil !",
	"Nos lunettes cerclées d'or partent comme des petits pains.",
	"Ravi de vous revoir ! Que puis-je pour vous ?",
	"Une montre de luxe, peut-être ? Elle vous irait à ravir.",
}
local dernier = {}
local function brancher(hrp)
	local pnj = hrp.Parent
	local tete = pnj:FindFirstChild("Head") or hrp
	local att = Instance.new("Attachment"); att.Parent = tete
	local pp = Instance.new("ProximityPrompt"); pp.ActionText = "Parler"; pp.ObjectText = pnj.Name; pp.KeyboardKeyCode = Enum.KeyCode.E
	pp.MaxActivationDistance = 12; pp.HoldDuration = 0; pp.RequiresLineOfSight = false; pp.Parent = att
	pp.Triggered:Connect(function(player)
		if os.clock() - (dernier[player] or 0) < 1 then return end
		dernier[player] = os.clock()
		RE:FireClient(player, pnj, PHRASES[math.random(1, #PHRASES)])
	end)
	-- animation de repos
	local hum = pnj:FindFirstChildOfClass("Humanoid")
	local animator = hum and (hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum))
	if animator then
		local a = Instance.new("Animation"); a.AnimationId = "rbxassetid://507766388"
		local ok, piste = pcall(function() return animator:LoadAnimation(a) end)
		if ok and piste then piste.Looped = true; piste:Play() end
	end
end
for _, h in ipairs(CS:GetTagged("PNJBoutique")) do task.spawn(brancher, h) end
Players.PlayerRemoving:Connect(function(p) dernier[p] = nil end)
