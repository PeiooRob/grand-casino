-- ClientFeux : fait fonctionner les feux tricolores de la ville (cycle de 54 s, synchronise sur l'heure du serveur).
-- Rien n'est replique : chaque joueur calcule l'etat des feux qu'il voit.
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local PHASES = {
	{ 22, "Vert", "Rouge" }, { 3, "Jaune", "Rouge" }, { 2, "Rouge", "Rouge" },
	{ 22, "Rouge", "Vert" }, { 3, "Rouge", "Jaune" }, { 2, "Rouge", "Rouge" },
}
local TOTAL = 0
for _, p in ipairs(PHASES) do TOTAL += p[1] end
local BASE = { Rouge = Color3.fromRGB(230, 40, 40), Jaune = Color3.fromRGB(245, 190, 30), Vert = Color3.fromRGB(50, 220, 100) }
local etatNS, etatEW = "Vert", "Rouge"
local function appliquer(l)
	local couleur = l:GetAttribute("Couleur")
	local groupe = l:GetAttribute("Groupe")
	if not couleur or not BASE[couleur] then return end
	local allume = (couleur == ((groupe == "NS") and etatNS or etatEW))
	l.Material = allume and Enum.Material.Neon or Enum.Material.SmoothPlastic
	l.Color = allume and BASE[couleur] or BASE[couleur]:Lerp(Color3.new(0, 0, 0), 0.8)
end
CS:GetInstanceAddedSignal("LentilleFeu"):Connect(appliquer)
local indexAvant = -1
local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.25 then return end
	acc = 0
	local t = workspace:GetServerTimeNow() % TOTAL
	local idx = 1
	for i, p in ipairs(PHASES) do
		if t < p[1] then idx = i; break end
		t -= p[1]
	end
	if idx ~= indexAvant then
		indexAvant = idx
		etatNS, etatEW = PHASES[idx][2], PHASES[idx][3]
		for _, l in ipairs(CS:GetTagged("LentilleFeu")) do appliquer(l) end
	end
end)
