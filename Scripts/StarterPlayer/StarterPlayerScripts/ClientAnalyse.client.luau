-- ClientAnalyse : panneau d'analyse de l'economie (touche F6), visible seulement pour le proprietaire.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local rf = RS:WaitForChild("EconomieRemotes"):WaitForChild("Analyse", 30)
if not rf then return end

local gui = Instance.new("ScreenGui"); gui.Name = "AnalyseGui"; gui.ResetOnSpawn = false; gui.Enabled = false; gui.DisplayOrder = 60; gui.Parent = player:WaitForChild("PlayerGui")
local f = Instance.new("Frame"); f.AnchorPoint = Vector2.new(0.5, 0.5); f.Position = UDim2.fromScale(0.5, 0.5); f.Size = UDim2.fromScale(0.62, 0.72)
f.BackgroundColor3 = Color3.fromRGB(14, 13, 18); f.Parent = gui
Instance.new("UICorner", f).CornerRadius = UDim.new(0, 12)
local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(196, 168, 110); st.Thickness = 2; st.Parent = f
local titre = Instance.new("TextLabel"); titre.Size = UDim2.new(1, -20, 0, 36); titre.Position = UDim2.fromOffset(10, 6); titre.BackgroundTransparency = 1
titre.Font = Enum.Font.GothamBold; titre.TextScaled = true; titre.TextColor3 = Color3.fromRGB(226, 204, 150); titre.Text = "Analyse de l'économie  (F6 pour fermer)"; titre.Parent = f
local corps = Instance.new("ScrollingFrame"); corps.Position = UDim2.fromOffset(12, 48); corps.Size = UDim2.new(1, -24, 1, -60); corps.BackgroundTransparency = 1; corps.ScrollBarThickness = 6
corps.AutomaticCanvasSize = Enum.AutomaticSize.Y; corps.CanvasSize = UDim2.new(); corps.Parent = f
local txt = Instance.new("TextLabel"); txt.Size = UDim2.new(1, -10, 0, 0); txt.AutomaticSize = Enum.AutomaticSize.Y; txt.BackgroundTransparency = 1
txt.Font = Enum.Font.Code; txt.TextSize = 15; txt.TextColor3 = Color3.fromRGB(230, 230, 236); txt.TextXAlignment = Enum.TextXAlignment.Left; txt.TextYAlignment = Enum.TextYAlignment.Top; txt.TextWrapped = true; txt.RichText = false; txt.Parent = corps

local function fmt(n) n = math.floor(tonumber(n) or 0); local s = tostring(math.abs(n)):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", ""); return (n < 0 and "-" or "") .. s end
local function lignesSources(sources)
	local l = {}
	for src, e in pairs(sources or {}) do l[#l + 1] = { src, e } end
	table.sort(l, function(a, b) return (a[2].c - a[2].d) > (b[2].c - b[2].d) end)
	local t = {}
	for _, x in ipairs(l) do t[#t + 1] = string.format("  %-26s cree %10s   depense %10s   (%d op.)", x[1], fmt(x[2].c), fmt(x[2].d), x[2].n) end
	return #t > 0 and table.concat(t, "\n") or "  (rien pour l'instant)"
end
local function rafraichir()
	txt.Text = "Chargement..."
	local ok, r = pcall(function() return rf:InvokeServer() end)
	if not ok or not r then txt.Text = "Acces refuse ou erreur."; return end
	if r.erreur then txt.Text = r.erreur; return end
	local t = {}
	t[#t + 1] = string.format("SERVEUR (depuis %s)\n  Credits crees : %s   depenses : %s   solde net : %s", os.date("%H:%M", r.session.debut), fmt(r.session.cree), fmt(r.session.depense), fmt(r.session.cree - r.session.depense))
	t[#t + 1] = lignesSources(r.session.sources)
	t[#t + 1] = string.format("\nJOUEURS EN LIGNE : %d   Credits detenus : %s", #r.enLigne, fmt(r.totalDetenu))
	for i, j in ipairs(r.enLigne) do if i <= 10 then t[#t + 1] = string.format("  %-20s %10s   niv. %d", j.nom, fmt(j.credits), j.niveau) end end
	t[#t + 1] = "\n7 DERNIERS JOURS (tous serveurs)"
	for _, j in ipairs(r.jours) do
		local c, d = 0, 0
		for _, e in pairs(j.sources) do c += e.c; d += e.d end
		t[#t + 1] = string.format("  %s  %s", j.jour, j.ok and string.format("cree %10s   depense %10s", fmt(c), fmt(d)) or "(lecture impossible : acces aux donnees desactive dans Studio ?)")
	end
	txt.Text = table.concat(t, "\n")
end
UIS.InputBegan:Connect(function(io, gp)
	if gp or io.KeyCode ~= Enum.KeyCode.F6 then return end
	if not player:GetAttribute("CasinoAdmin") then return end
	gui.Enabled = not gui.Enabled
	if gui.Enabled then rafraichir() end
end)
