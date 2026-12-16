-- Gestion des lumieres (v2) : le moteur ignore toutes les lumieres quand trop sont actives (limite ~64).
-- On n'allume donc que les MAX_LIGHTS plus proches de la camera.
--  * lumieres du casino (etiquette LumiereCasino) : toujours candidates ;
--  * lumieres de la ville (etiquette LumiereNuit) : candidates seulement la nuit, eteintes le jour.
-- Les etiquettes remplacent l'ancien inventaire de tout l'espace de travail (trop lent avec la ville) et
-- fonctionnent avec le chargement progressif (les lumieres apparaissent / disparaissent avec les zones).
-- J3 ascenseurs (K-54) : une lumiere marquee localement Prioritaire (attribut pose par le client) passe en tete.
local CS = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local MAX_LIGHTS = 36
local REFRESH = 0.35

local casino, nuit = {}, {}
local function suivre(etiquette, ensemble)
	for _, l in ipairs(CS:GetTagged(etiquette)) do if l:IsA("PointLight") or l:IsA("SpotLight") then ensemble[l] = true end end
	CS:GetInstanceAddedSignal(etiquette):Connect(function(l) if l:IsA("PointLight") or l:IsA("SpotLight") then ensemble[l] = true end end)
	CS:GetInstanceRemovedSignal(etiquette):Connect(function(l) ensemble[l] = nil end)
end
suivre("LumiereCasino", casino)
suivre("LumiereNuit", nuit)

while true do
	local cam = workspace.CurrentCamera
	if cam then
		local pos = cam.CFrame.Position
		local estNuit = Lighting:GetAttribute("Nuit") == true
		local arr = {}
		for l in pairs(casino) do
			local p = l.Parent
			if p and p:IsA("BasePart") then
				if l:GetAttribute("Desactivee") == true then if l.Enabled then l.Enabled = false end
				else arr[#arr + 1] = { l, l:GetAttribute("Prioritaire") and -1 or (p.Position - pos).Magnitude } end
			end
		end
		for l in pairs(nuit) do
			local p = l.Parent
			if p and p:IsA("BasePart") then
				if estNuit then arr[#arr + 1] = { l, (p.Position - pos).Magnitude }
				elseif l.Enabled then l.Enabled = false end
			end
		end
		table.sort(arr, function(a, b) return a[2] < b[2] end)
		for i, e in ipairs(arr) do
			local want = i <= MAX_LIGHTS
			if e[1].Enabled ~= want then e[1].Enabled = want end
		end
	end
	task.wait(REFRESH)
end
