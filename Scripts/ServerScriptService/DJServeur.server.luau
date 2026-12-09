-- DJServeur : lit la playlist du DJ du rez-de-chaussee en boucle (musique libre de droits du Creator Store)
-- et permet aux joueurs de passer au morceau suivant avec E (limite : un changement toutes les 12 secondes).
local dj = workspace:WaitForChild("GrandCasino"):WaitForChild("DJ")
local sound = dj:WaitForChild("SourceSonore"):WaitForChild("Musique")
local prompt = dj:WaitForChild("Console"):WaitForChild("Pupitre"):WaitForChild("PosteDJ"):WaitForChild("ProximityPrompt")

-- dur = duree de secours en secondes (utilisee si le serveur ne connait pas la duree du morceau)
local PISTES = {
	{ id = 125586394550795, titre = "Deep Hotel Lobby", dur = 134 },
	{ id = 121544626013482, titre = "Moonlight Desire (Deep House)", dur = 201 },
	{ id = 128840312200418, titre = "The Sound of Endless Summer (Deep House)", dur = 243 },
	{ id = 124978192509409, titre = "The Way You Move Tonight (Deep House)", dur = 171 },
	{ id = 78129550201780, titre = "Midnight Deep House Escape", dur = 169 },
	{ id = 99798490510892, titre = "Lost in Your Midnight Rhythm (Deep House)", dur = 208 },
	{ id = 105824179866430, titre = "Dance All Night (Xanadu Remix) - Disco Funk", dur = 258 },
}

local saut, dernierSaut = false, 0
local function suivant()
	if os.clock() - dernierSaut < 12 then return false end
	dernierSaut = os.clock()
	saut = true
	sound:Stop()
	return true
end
prompt.Triggered:Connect(function(player) suivant() end)

-- passerelle de TEST (Studio uniquement)
if game:GetService("RunService"):IsStudio() then
	local bf = Instance.new("BindableFunction")
	bf.Name = "TestDJ"
	bf.OnInvoke = function() return suivant() end
	bf.Parent = game.ServerStorage
end

local i = 0
while true do
	i = i % #PISTES + 1
	local p = PISTES[i]
	saut = false
	sound.SoundId = "rbxassetid://" .. p.id
	sound.TimePosition = 0
	dj:SetAttribute("Titre", p.titre)
	dj:SetAttribute("Piste", i)
	sound:Play()
	-- attente de la duree du morceau
	local t0 = os.clock()
	while sound.TimeLength == 0 and os.clock() - t0 < 12 do task.wait(0.25) end
	local duree = (sound.TimeLength > 0) and sound.TimeLength or p.dur
	if duree == 0 then
		warn("[DJ] morceau indisponible, on passe : " .. p.titre)
		sound:Stop()
		task.wait(1)
	else
		local fin = os.clock() + duree
		while os.clock() < fin and not saut and sound.IsPlaying do task.wait(0.25) end
		sound:Stop()
		task.wait(1.5)
	end
end
