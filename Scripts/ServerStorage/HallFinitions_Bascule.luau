-- HallFinitions_Bascule (D-77, 15/12/2026) : statues definitives du hall (2 Gardiens face a l'entree,
-- 2 Strateges face a la scene, marbre attenue) et panneaux d'orientation en option B.
-- Retour en arriere : retirer() remet les statues d'origine et les panneaux en (±17 ; -36) ; appliquer() refait l'inverse.
-- Ordre des bascules : AscenseursCabines -> HallFinitions -> HallMobilier -> HallS03bis -> HallS03 -> HallEssai_S01.
local M = {}
local SS = game:GetService("ServerStorage")

local function gc() return workspace:FindFirstChild("GrandCasino") end
local function stock()
	local s = SS:FindFirstChild("HallFinitions_Stock") or Instance.new("Folder")
	s.Name = "HallFinitions_Stock"; s.Parent = SS
	return s
end

function M.etat()
	local g = gc()
	if g and g:FindFirstChild("HallStatues") then return "finitions" end
	if g and g:FindFirstChild("Statues") then return "origine" end
	return "inconnu"
end

local function panneaux(attribut, memoire)
	local sig = gc().HallS03.Signaletique
	for _, n in ipairs({ "Orientation", "TablesOuvertes" }) do
		local m = sig:FindFirstChild(n)
		local cible = m and m:GetAttribute(attribut)
		if cible then m:SetAttribute(memoire, m:GetPivot()); m:PivotTo(cible) end
	end
end

function M.retirer()
	if M.etat() ~= "finitions" then return M.etat() end
	local g = gc()
	g.HallStatues.Parent = stock()
	local o = SS:FindFirstChild("HallStatues_Originales")
	if o and o:FindFirstChild("Statues") then o.Statues.Parent = g end
	panneaux("D77_PivotAvant", "D77_PivotApres")
	return M.etat()
end

function M.appliquer()
	if M.etat() ~= "origine" then return M.etat() end
	local g = gc()
	local s = SS:FindFirstChild("HallFinitions_Stock")
	local st = s and s:FindFirstChild("HallStatues")
	if not st then return "stock absent" end
	g.Statues.Parent = SS.HallStatues_Originales
	st.Parent = g
	panneaux("D77_PivotApres", "D77_PivotAvant")
	return M.etat()
end

return M
