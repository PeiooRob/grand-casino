-- ClientNeons : les enseignes, lampadaires, decors lumineux et dorures de facade ne brillent que la nuit.
-- Le jour : materiau d'origine (attribut MatJour, par exemple Metal) ou plastique lisse.
local CS = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local function matJour(p)
	local nom = p:GetAttribute("MatJour")
	return (nom and Enum.Material[nom]) or Enum.Material.SmoothPlastic
end
local function appliquer(p)
	if not p:IsA("BasePart") then return end
	local mat = (Lighting:GetAttribute("Nuit") == true) and Enum.Material.Neon or matJour(p)
	if p.Material ~= mat then p.Material = mat end
end
CS:GetInstanceAddedSignal("NeonNuit"):Connect(appliquer)   -- zones chargees plus tard (streaming)
local function toutes() for _, p in ipairs(CS:GetTagged("NeonNuit")) do appliquer(p) end end
Lighting:GetAttributeChangedSignal("Nuit"):Connect(toutes)
toutes()
