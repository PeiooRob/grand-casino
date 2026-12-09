-- Au demarrage, le serveur eteint toutes les lumieres du casino : le moteur ignore les lumieres
-- quand trop sont actives (limite ~64). Le script client GestionLumieres rallume les plus proches.
local casino = workspace:WaitForChild("GrandCasino")
local n = 0
for _, d in ipairs(casino:GetDescendants()) do
	if (d:IsA("PointLight") or d:IsA("SpotLight")) then
		d.Enabled = false
		n += 1
	end
end
print("[Casino] lumieres eteintes au demarrage (rallumees par proximite cote client): " .. n)
