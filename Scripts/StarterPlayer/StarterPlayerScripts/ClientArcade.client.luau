-- ClientArcade : interface des jeux d'adresse et de reflexion (noir et or)
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local PPS = game:GetService("ProximityPromptService")

local player = Players.LocalPlayer
local remotes = RS:WaitForChild("ArcadeRemotes")
local Update = remotes:WaitForChild("ArcadeUpdate")
local Action = remotes:WaitForChild("ArcadeAction")

local GOLD = Color3.fromRGB(212, 175, 55)
local BLACK = Color3.fromRGB(14, 14, 18)
local DARK = Color3.fromRGB(30, 30, 38)
local WHITE = Color3.fromRGB(242, 238, 228)
local GRAY = Color3.fromRGB(170, 168, 160)
local GREEN = Color3.fromRGB(50, 170, 90)
local RED = Color3.fromRGB(190, 50, 60)

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function round(o, r)
	local old = o:FindFirstChildOfClass("UICorner")
	if old then old:Destroy() end
	make("UICorner", { CornerRadius = UDim.new(r or 0.12, 0) }, o)
end
local function stroke(o, color, th) make("UIStroke", { Color = color or GOLD, Thickness = th or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o) end
local function label(parent, text, props)
	local l = make("TextLabel", { Text = text, Font = Enum.Font.GothamBold, TextScaled = true, TextColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0 }, parent)
	for k, v in pairs(props or {}) do l[k] = v end
	return l
end
local function button(parent, text, props, cb)
	local b = make("TextButton", { Text = text, Font = Enum.Font.GothamBold, TextScaled = true, TextColor3 = BLACK, BackgroundColor3 = GOLD, AutoButtonColor = true, BorderSizePixel = 0 }, parent)
	for k, v in pairs(props or {}) do b[k] = v end
	round(b)
	if cb then b.Activated:Connect(cb) end
	return b
end

-- ===== Fenetre principale =====
local gui = make("ScreenGui", { Name = "ArcadeGui", ResetOnSpawn = false, IgnoreGuiInset = true, Enabled = false, DisplayOrder = 50 }, player:WaitForChild("PlayerGui"))
make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4, BorderSizePixel = 0, Active = true }, gui)
local win = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.78, 0.84), BackgroundColor3 = BLACK, BorderSizePixel = 0 }, gui)
make("UIAspectRatioConstraint", { AspectRatio = 1.55 }, win)
make("UISizeConstraint", { MaxSize = Vector2.new(1000, 650) }, win)
round(win, 0.03); stroke(win, GOLD, 3)
local titleL = label(win, "", { Size = UDim2.fromScale(0.78, 0.085), Position = UDim2.fromScale(0.11, 0.015), Font = Enum.Font.Fondamento, TextColor3 = GOLD })
local ruleL = label(win, "", { Size = UDim2.fromScale(0.92, 0.075), Position = UDim2.fromScale(0.04, 0.105), TextColor3 = GRAY, Font = Enum.Font.Gotham })
local active = false
local closeBtn = button(win, "X", { Size = UDim2.fromScale(0.07, 0.085), Position = UDim2.fromScale(0.915, 0.012), BackgroundColor3 = RED, TextColor3 = WHITE }, function()
	if active then Action:FireServer("quit") else gui.Enabled = false; PPS.Enabled = true end
end)
local content = make("Frame", { Size = UDim2.fromScale(0.94, 0.78), Position = UDim2.fromScale(0.03, 0.195), BackgroundTransparency = 1 }, win)

-- ecran de fin
local endF = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 0, Visible = false, ZIndex = 30, BorderSizePixel = 0 }, win)
round(endF, 0.03)
local endTitle = label(endF, "", { Size = UDim2.fromScale(0.9, 0.16), Position = UDim2.fromScale(0.05, 0.1), Font = Enum.Font.Fondamento, ZIndex = 31 })
local endDetail = label(endF, "", { Size = UDim2.fromScale(0.9, 0.12), Position = UDim2.fromScale(0.05, 0.28), TextColor3 = WHITE, Font = Enum.Font.Gotham, ZIndex = 31 })
local endReward = label(endF, "", { Size = UDim2.fromScale(0.9, 0.14), Position = UDim2.fromScale(0.05, 0.44), TextColor3 = GOLD, ZIndex = 31 })
local endSolde = label(endF, "", { Size = UDim2.fromScale(0.9, 0.08), Position = UDim2.fromScale(0.05, 0.6), TextColor3 = GRAY, Font = Enum.Font.Gotham, ZIndex = 31 })
button(endF, "Rejouer", { Size = UDim2.fromScale(0.3, 0.12), Position = UDim2.fromScale(0.18, 0.75), ZIndex = 31 }, function()
	endF.Visible = false; Action:FireServer("replay")
end)
button(endF, "Fermer", { Size = UDim2.fromScale(0.3, 0.12), Position = UDim2.fromScale(0.52, 0.75), BackgroundColor3 = DARK, TextColor3 = GOLD, ZIndex = 31 }, function()
	endF.Visible = false; gui.Enabled = false; PPS.Enabled = true
end)

local current = nil
local builders = {}

local function clearContent()
	if current and current.destroy then current.destroy() end
	current = nil
	for _, c in ipairs(content:GetChildren()) do c:Destroy() end
end

-- ===== 1. Memoire des fruits =====
builders.memoire = function(root, d)
	local alive, canInput = true, false
	local status = label(root, "Préparez-vous…", { Size = UDim2.fromScale(0.9, 0.12), Position = UDim2.fromScale(0.05, 0.02), TextColor3 = GOLD })
	local info = label(root, "", { Size = UDim2.fromScale(0.9, 0.08), Position = UDim2.fromScale(0.05, 0.9), TextColor3 = GRAY })
	local btns = {}
	local function flash(b, t)
		b.BackgroundColor3 = GOLD
		task.delay(t, function() if b.Parent then b.BackgroundColor3 = DARK end end)
	end
	for i = 1, 6 do
		local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
		local b = button(root, d.symboles[i], { Size = UDim2.fromScale(0.27, 0.34), Position = UDim2.fromScale(0.06 + col * 0.32, 0.17 + row * 0.38), BackgroundColor3 = DARK, TextColor3 = WHITE }, function()
			if not canInput then return end
			flash(btns[i], 0.18)
			Action:FireServer("press", i)
		end)
		stroke(b, GOLD, 2)
		btns[i] = b
	end
	return {
		handle = function(m)
			if m.t == "show" then
				canInput = false
				status.Text = "Regardez bien…"
				info.Text = ("Manche %d / %d"):format(m.manche, d.manches)
				task.spawn(function()
					task.wait(0.6)
					for _, idx in ipairs(m.seq) do
						if not alive then return end
						flash(btns[idx], (m.pas or 0.75) * 0.66)
						task.wait(m.pas or 0.75)
					end
					if alive then status.Text = "À vous !"; canInput = true end
				end)
			elseif m.t == "ok" then status.Text = ("Bien ! %d / %d"):format(m.pos, m.len)
			elseif m.t == "bad" then canInput = false; status.Text = "Raté…" end
		end,
		destroy = function() alive = false end,
	}
end

-- ===== 2. Mastermind des diamants =====
builders.mastermind = function(root, d)
	local COLORS = { Color3.fromRGB(220, 50, 60), Color3.fromRGB(60, 120, 240), Color3.fromRGB(50, 190, 100), Color3.fromRGB(245, 205, 50), Color3.fromRGB(170, 80, 230), Color3.fromRGB(245, 140, 40) }
	local hist = make("ScrollingFrame", { Size = UDim2.fromScale(0.5, 0.96), Position = UDim2.fromScale(0.01, 0.02), BackgroundColor3 = DARK, BorderSizePixel = 0, ScrollBarThickness = 6, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }, root)
	round(hist, 0.03)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, hist)
	make("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 8) }, hist)
	local right = make("Frame", { Size = UDim2.fromScale(0.45, 0.96), Position = UDim2.fromScale(0.54, 0.02), BackgroundTransparency = 1 }, root)
	local attempts = label(right, ("Essais restants : %d"):format(d.essaisMax), { Size = UDim2.fromScale(0.96, 0.1), Position = UDim2.fromScale(0.02, 0), TextColor3 = GOLD })
	local cur = { 0, 0, 0, 0 }
	local slots, locked = {}, false
	local function refresh()
		for i = 1, 4 do slots[i].BackgroundColor3 = cur[i] > 0 and COLORS[cur[i]] or DARK end
	end
	for i = 1, 4 do
		local b = button(right, "", { Size = UDim2.fromScale(0.2, 0.2), Position = UDim2.fromScale(0.04 + (i - 1) * 0.235, 0.12), BackgroundColor3 = DARK }, function() cur[i] = 0; refresh() end)
		make("UIAspectRatioConstraint", { AspectRatio = 1 }, b); round(b, 1); stroke(b, GOLD, 2)
		slots[i] = b
	end
	for c = 1, 6 do
		local col, row = (c - 1) % 3, math.floor((c - 1) / 3)
		local b = button(right, "", { Size = UDim2.fromScale(0.24, 0.17), Position = UDim2.fromScale(0.06 + col * 0.31, 0.38 + row * 0.2), BackgroundColor3 = COLORS[c] }, function()
			for i = 1, 4 do if cur[i] == 0 then cur[i] = c; break end end
			refresh()
		end)
		make("UIAspectRatioConstraint", { AspectRatio = 1 }, b); round(b, 1)
	end
	local msg = label(right, "Touchez les couleurs pour remplir les 4 emplacements", { Size = UDim2.fromScale(0.96, 0.09), Position = UDim2.fromScale(0.02, 0.78), TextColor3 = GRAY, Font = Enum.Font.Gotham })
	button(right, "Valider", { Size = UDim2.fromScale(0.9, 0.12), Position = UDim2.fromScale(0.05, 0.87) }, function()
		if locked then return end
		for i = 1, 4 do if cur[i] == 0 then msg.Text = "Complétez les 4 emplacements !"; return end end
		locked = true
		Action:FireServer("guess", { cur[1], cur[2], cur[3], cur[4] })
	end)
	return {
		handle = function(m)
			if m.t ~= "guess" then return end
			local row = make("Frame", { Size = UDim2.new(1, -16, 0, 44), BackgroundTransparency = 1, LayoutOrder = m.n }, hist)
			for i = 1, 4 do
				local c = make("Frame", { Size = UDim2.fromOffset(34, 34), Position = UDim2.fromOffset((i - 1) * 40, 5), BackgroundColor3 = COLORS[m.guess[i]], BorderSizePixel = 0 }, row)
				round(c, 1)
			end
			label(row, ("Bien : %d  |  Mal : %d"):format(m.exact, m.partial), { Size = UDim2.new(1, -170, 1, 0), Position = UDim2.fromOffset(165, 0), TextColor3 = m.exact == 4 and GREEN or WHITE, TextXAlignment = Enum.TextXAlignment.Left })
			attempts.Text = ("Essais restants : %d"):format(d.essaisMax - m.n)
			msg.Text = "Bien = bonne couleur au bon endroit  /  Mal = bonne couleur, mauvais endroit"
			cur = { 0, 0, 0, 0 }; refresh(); locked = false
			hist.CanvasPosition = Vector2.new(0, 99999)
		end,
	}
end

-- ===== 3. Lanternes du Dragon =====
builders.reflexes = function(root, d)
	local field = make("Frame", { Size = UDim2.fromScale(1, 0.88), Position = UDim2.fromScale(0, 0.12), BackgroundColor3 = Color3.fromRGB(38, 8, 10), BorderSizePixel = 0, ClipsDescendants = true }, root)
	round(field, 0.02); stroke(field, GOLD, 2)
	local scoreL = label(root, "Score : 0", { Size = UDim2.fromScale(0.4, 0.1), Position = UDim2.fromScale(0.01, 0), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = GOLD })
	local timeL = label(root, "30 s", { Size = UDim2.fromScale(0.3, 0.1), Position = UDim2.fromScale(0.69, 0), TextXAlignment = Enum.TextXAlignment.Right })
	local t0 = os.clock()
	local conn = RunService.Heartbeat:Connect(function()
		timeL.Text = ("%d s"):format(math.max(0, math.ceil(d.duree + 1.2 - (os.clock() - t0))))
	end)
	local pos = {}
	return {
		handle = function(m)
			if m.t == "spawn" then
				local b = make("TextButton", { Text = "🏮", TextScaled = true, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(m.x, m.y), Size = UDim2.fromScale(0.13, 0.19), AutoButtonColor = false }, field)
				make("UIAspectRatioConstraint", { AspectRatio = 1 }, b)
				pos[m.id] = { m.x, m.y }
				local hit = false
				b.Activated:Connect(function()
					if hit then return end
					hit = true
					Action:FireServer("hit", m.id)
					b:Destroy()
				end)
				TweenService:Create(b, TweenInfo.new(m.life, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0.06, 0.09), TextTransparency = 0.7 }):Play()
				task.delay(m.life + 0.1, function() if b.Parent then b:Destroy() end end)
			elseif m.t == "hit" then
				scoreL.Text = "Score : " .. m.score
				local p = pos[m.id] or { 0.5, 0.5 }
				local pop = label(field, "+" .. m.pts, { Size = UDim2.fromScale(0.1, 0.08), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(p[1], p[2]), TextColor3 = GOLD })
				TweenService:Create(pop, TweenInfo.new(0.6), { Position = UDim2.fromScale(p[1], p[2] - 0.1), TextTransparency = 1 }):Play()
				task.delay(0.7, function() pop:Destroy() end)
			end
		end,
		destroy = function() conn:Disconnect() end,
	}
end

-- ===== 4. Defi du Pharaon (Nim) =====
builders.nim = function(root, d)
	local status = label(root, "À vous de jouer !", { Size = UDim2.fromScale(0.9, 0.1), Position = UDim2.fromScale(0.05, 0.01), TextColor3 = GOLD })
	local msg = label(root, "Touchez une pierre : elle et toutes celles à sa droite seront retirées.", { Size = UDim2.fromScale(0.9, 0.08), Position = UDim2.fromScale(0.05, 0.9), TextColor3 = GRAY, Font = Enum.Font.Gotham })
	local rows, myTurn = {}, true
	for i = 1, 3 do
		local row = make("Frame", { Size = UDim2.fromScale(0.9, 0.2), Position = UDim2.fromScale(0.05, 0.14 + (i - 1) * 0.25), BackgroundColor3 = DARK, BorderSizePixel = 0 }, root)
		round(row, 0.1)
		make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, row)
		make("UIPadding", { PaddingLeft = UDim.new(0, 14) }, row)
		rows[i] = row
	end
	local function render(piles)
		for i = 1, 3 do
			for _, c in ipairs(rows[i]:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
			local n, stones = piles[i], {}
			for j = 1, n do
				local st = button(rows[i], "", { Size = UDim2.fromScale(0.07, 0.72), BackgroundColor3 = Color3.fromRGB(205, 165, 90), LayoutOrder = j, AutoButtonColor = false }, function()
					if not myTurn then return end
					Action:FireServer("take", { i, n - j + 1 })
				end)
				stroke(st, Color3.fromRGB(120, 90, 40), 2)
				stones[j] = st
				st.MouseEnter:Connect(function()
					if not myTurn then return end
					for k = j, n do if stones[k] then stones[k].BackgroundColor3 = Color3.fromRGB(230, 90, 70) end end
				end)
				st.MouseLeave:Connect(function()
					for k = 1, n do if stones[k] then stones[k].BackgroundColor3 = Color3.fromRGB(205, 165, 90) end end
				end)
			end
		end
	end
	render(d.piles)
	return {
		handle = function(m)
			if m.t ~= "state" then return end
			render(m.piles)
			if m.who == "joueur" then
				myTurn = false; status.Text = "Le Pharaon réfléchit…"
			else
				myTurn = true; status.Text = "À vous de jouer !"
				msg.Text = ("Le Pharaon retire %d pierre(s) de la rangée %d."):format(m.move[2], m.move[1])
			end
		end,
	}
end

-- ===== 5. Navigation galactique (calcul) =====
builders.calcul = function(root, d)
	local prog = label(root, "Préparation…", { Size = UDim2.fromScale(0.5, 0.08), Position = UDim2.fromScale(0.02, 0.02), TextColor3 = GRAY, TextXAlignment = Enum.TextXAlignment.Left })
	local qL = label(root, "", { Size = UDim2.fromScale(0.52, 0.26), Position = UDim2.fromScale(0.01, 0.13), TextColor3 = WHITE })
	local barBg = make("Frame", { Size = UDim2.fromScale(0.5, 0.04), Position = UDim2.fromScale(0.02, 0.42), BackgroundColor3 = DARK, BorderSizePixel = 0 }, root)
	round(barBg, 0.5)
	local bar = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = GOLD, BorderSizePixel = 0 }, barBg)
	round(bar, 0.5)
	local ans = label(root, "", { Size = UDim2.fromScale(0.5, 0.2), Position = UDim2.fromScale(0.02, 0.52), BackgroundTransparency = 0, BackgroundColor3 = DARK, TextColor3 = GOLD })
	round(ans, 0.1)
	local buffer, locked = "", true
	local keys = { "7", "8", "9", "4", "5", "6", "1", "2", "3", "C", "0", "OK" }
	for k, key in ipairs(keys) do
		local col, row = (k - 1) % 3, math.floor((k - 1) / 3)
		local isOk = key == "OK"
		button(root, key, { Size = UDim2.fromScale(0.135, 0.2), Position = UDim2.fromScale(0.56 + col * 0.145, 0.03 + row * 0.235), BackgroundColor3 = isOk and GREEN or DARK, TextColor3 = isOk and WHITE or GOLD }, function()
			if locked then return end
			if key == "C" then buffer = buffer:sub(1, -2)
			elseif isOk then
				if buffer ~= "" then locked = true; Action:FireServer("answer", tonumber(buffer)) end
				return
			elseif #buffer < 5 then buffer ..= key end
			ans.Text = buffer
		end)
	end
	return {
		handle = function(m)
			if m.t == "q" then
				locked = false; buffer = ""
				prog.Text = ("Question %d / %d"):format(m.i, m.n)
				qL.Text = m.text; ans.Text = ""; ans.BackgroundColor3 = DARK; ans.TextColor3 = GOLD
				bar.Size = UDim2.fromScale(1, 1)
				TweenService:Create(bar, TweenInfo.new(m.tempsMax, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) }):Play()
			elseif m.t == "res" then
				locked = true
				ans.BackgroundColor3 = m.ok and GREEN or RED
				ans.TextColor3 = WHITE
				ans.Text = m.ok and ("Bravo ! " .. buffer) or ("Réponse : " .. m.bonne)
			end
		end,
	}
end

-- ===== 6. Puissance 4 du Capitaine =====
builders.puissance4 = function(root, d)
	local COLS, ROWS = d.cols, d.rows
	local status = label(root, "À vous (jetons dorés) — touchez une colonne", { Size = UDim2.fromScale(0.9, 0.09), Position = UDim2.fromScale(0.05, 0.0), TextColor3 = GOLD })
	local boardF = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.11), Size = UDim2.fromScale(0.8, 0.88), BackgroundColor3 = Color3.fromRGB(20, 50, 120), BorderSizePixel = 0 }, root)
	make("UIAspectRatioConstraint", { AspectRatio = COLS / ROWS }, boardF)
	round(boardF, 0.03)
	local cells, myTurn = {}, true
	for c = 1, COLS do
		cells[c] = {}
		for r = 1, ROWS do
			local f = make("Frame", { Position = UDim2.fromScale((c - 1) / COLS + 0.008, (ROWS - r) / ROWS + 0.01), Size = UDim2.fromScale(1 / COLS - 0.016, 1 / ROWS - 0.02), BackgroundColor3 = Color3.fromRGB(8, 12, 30), BorderSizePixel = 0 }, boardF)
			round(f, 1); cells[c][r] = f
		end
		local hit = make("TextButton", { Text = "", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, Position = UDim2.fromScale((c - 1) / COLS, 0), Size = UDim2.fromScale(1 / COLS, 1), ZIndex = 5, AutoButtonColor = false }, boardF)
		hit.MouseEnter:Connect(function() hit.BackgroundTransparency = 0.9 end)
		hit.MouseLeave:Connect(function() hit.BackgroundTransparency = 1 end)
		hit.Activated:Connect(function() if myTurn then Action:FireServer("drop", c) end end)
	end
	return {
		handle = function(m)
			if m.t ~= "state" then return end
			for c = 1, COLS do
				for r = 1, ROWS do
					local v = m.board[c][r]
					cells[c][r].BackgroundColor3 = (v == 1 and GOLD) or (v == 2 and Color3.fromRGB(200, 40, 50)) or Color3.fromRGB(8, 12, 30)
				end
			end
			if m.last.who == 1 then myTurn = false; status.Text = "Le Capitaine réfléchit…"
			else myTurn = true; status.Text = "À vous (jetons dorés) — touchez une colonne" end
		end,
	}
end

-- ===== 7. Quiz royal =====
builders.quiz = function(root, d)
	local prog = label(root, "Préparation…", { Size = UDim2.fromScale(0.5, 0.07), Position = UDim2.fromScale(0.02, 0.0), TextColor3 = GRAY, TextXAlignment = Enum.TextXAlignment.Left })
	local barBg = make("Frame", { Size = UDim2.fromScale(0.96, 0.03), Position = UDim2.fromScale(0.02, 0.08), BackgroundColor3 = DARK, BorderSizePixel = 0 }, root)
	round(barBg, 0.5)
	local bar = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = GOLD, BorderSizePixel = 0 }, barBg)
	round(bar, 0.5)
	local qL = label(root, "", { Size = UDim2.fromScale(0.96, 0.2), Position = UDim2.fromScale(0.02, 0.13), TextColor3 = WHITE })
	local btns, locked = {}, true
	for i = 1, 4 do
		btns[i] = button(root, "", { Size = UDim2.fromScale(0.96, 0.14), Position = UDim2.fromScale(0.02, 0.36 + (i - 1) * 0.16), BackgroundColor3 = DARK, TextColor3 = WHITE }, function()
			if locked then return end
			locked = true
			Action:FireServer("answer", i)
		end)
		stroke(btns[i], GOLD, 2)
	end
	return {
		handle = function(m)
			if m.t == "q" then
				locked = false
				prog.Text = ("Question %d / %d"):format(m.i, m.n)
				qL.Text = m.question
				for i = 1, 4 do btns[i].Text = ("%s  —  %s"):format(({ "A", "B", "C", "D" })[i], m.choix[i]); btns[i].BackgroundColor3 = DARK; btns[i].TextColor3 = WHITE end
				bar.Size = UDim2.fromScale(1, 1)
				TweenService:Create(bar, TweenInfo.new(m.tempsMax, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) }):Play()
			elseif m.t == "res" then
				locked = true
				btns[m.bonne].BackgroundColor3 = GREEN
				if m.choix ~= 0 and m.choix ~= m.bonne then btns[m.choix].BackgroundColor3 = RED end
			end
		end,
	}
end

-- ===== 8. Tour de Hanoi =====
builders.hanoi = function(root, d)
	local N = d.n
	local pegs, sel = d.pegs, nil
	local moves = label(root, "Coups : 0", { Size = UDim2.fromScale(0.3, 0.09), Position = UDim2.fromScale(0.02, 0.0), TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left })
	local msg = label(root, "Touchez une tour, puis la tour de destination.", { Size = UDim2.fromScale(0.62, 0.08), Position = UDim2.fromScale(0.33, 0.005), TextColor3 = GRAY, Font = Enum.Font.Gotham })
	local areas, strokes = {}, {}
	local discColors = { Color3.fromRGB(230, 90, 90), Color3.fromRGB(240, 170, 60), Color3.fromRGB(90, 190, 120), Color3.fromRGB(90, 150, 240), Color3.fromRGB(170, 120, 230) }
	local function render()
		for p = 1, 3 do
			for _, c in ipairs(areas[p]:GetChildren()) do if c.Name == "Disque" then c:Destroy() end end
			for k, size in ipairs(pegs[p]) do
				local disc = make("Frame", { Name = "Disque", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.94 - (k - 1) * 0.125), Size = UDim2.fromScale(0.16 + size * (0.7 / N), 0.11), BackgroundColor3 = discColors[size], BorderSizePixel = 0, ZIndex = 3 }, areas[p])
				round(disc, 0.3)
			end
			strokes[p].Color = (sel == p) and Color3.fromRGB(255, 255, 255) or GOLD
			strokes[p].Thickness = (sel == p) and 4 or 2
		end
	end
	for p = 1, 3 do
		local a = make("TextButton", { Text = "", Size = UDim2.fromScale(0.31, 0.8), Position = UDim2.fromScale(0.02 + (p - 1) * 0.325, 0.12), BackgroundColor3 = DARK, BorderSizePixel = 0, AutoButtonColor = false }, root)
		round(a, 0.04); strokes[p] = make("UIStroke", { Color = GOLD, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, a)
		make("Frame", { Size = UDim2.fromScale(0.04, 0.78), Position = UDim2.fromScale(0.48, 0.14), BackgroundColor3 = Color3.fromRGB(110, 90, 50), BorderSizePixel = 0, ZIndex = 1 }, a)
		make("Frame", { Size = UDim2.fromScale(0.92, 0.03), Position = UDim2.fromScale(0.04, 0.94), BackgroundColor3 = GOLD, BorderSizePixel = 0, ZIndex = 2 }, a)
		areas[p] = a
		a.Activated:Connect(function()
			if sel == nil then
				if #pegs[p] > 0 then sel = p end
			elseif sel == p then sel = nil
			else
				Action:FireServer("move", { sel, p }); sel = nil
			end
			render()
		end)
	end
	button(root, "Recommencer", { Size = UDim2.fromScale(0.25, 0.07), Position = UDim2.fromScale(0.73, 0.935), BackgroundColor3 = DARK, TextColor3 = GOLD }, function() Action:FireServer("reset") end)
	render()
	return {
		handle = function(m)
			if m.t == "state" then
				pegs = m.pegs; moves.Text = "Coups : " .. m.moves; msg.Text = "Touchez une tour, puis la tour de destination."; render()
			elseif m.t == "bad" then msg.Text = m.msg end
		end,
	}
end

-- ===== Choix du mode (normal ou defi), puis demarrage =====
local baseTitre = ""
local function choisir(mode)
	for _, c in ipairs(content:GetChildren()) do c:Destroy() end
	label(content, "Chargement\u{2026}", { Size = UDim2.fromScale(0.6, 0.12), Position = UDim2.fromScale(0.2, 0.4), TextColor3 = GRAY })
	Action:FireServer("mode", mode)
end
local function ecranMode(d)
	clearContent()
	label(content, "Choisissez votre mode", { Size = UDim2.fromScale(0.9, 0.12), Position = UDim2.fromScale(0.05, 0.01), TextColor3 = GOLD })
	local function carteMode(x, couleurFond, couleurTrait)
		local f = make("Frame", { Size = UDim2.fromScale(0.45, 0.66), Position = UDim2.fromScale(x, 0.16), BackgroundColor3 = couleurFond, BorderSizePixel = 0 }, content)
		round(f, 0.05); stroke(f, couleurTrait, 3)
		return f
	end
	local n = carteMode(0.03, DARK, GOLD)
	label(n, "Partie normale", { Size = UDim2.fromScale(0.9, 0.16), Position = UDim2.fromScale(0.05, 0.05), TextColor3 = GOLD })
	label(n, "Jouez \u{e0} votre rythme. La r\u{e9}compense d\u{e9}pend de votre performance.", { Size = UDim2.fromScale(0.9, 0.36), Position = UDim2.fromScale(0.05, 0.24), Font = Enum.Font.Gotham, TextColor3 = WHITE, TextYAlignment = Enum.TextYAlignment.Top })
	button(n, "Jouer", { Size = UDim2.fromScale(0.8, 0.18), Position = UDim2.fromScale(0.1, 0.76) }, function() choisir("normal") end)
	local f = carteMode(0.52, Color3.fromRGB(52, 38, 10), Color3.fromRGB(255, 220, 120))
	label(f, ("%s  \u{d7}%d"):format(d.defi.titre, d.defi.multiplicateur), { Size = UDim2.fromScale(0.9, 0.16), Position = UDim2.fromScale(0.05, 0.05), TextColor3 = Color3.fromRGB(255, 220, 120) })
	label(f, d.defi.description .. "\nObjectif : " .. d.defi.objectif .. ".\nObjectif atteint : r\u{e9}compense doubl\u{e9}e.", { Size = UDim2.fromScale(0.9, 0.4), Position = UDim2.fromScale(0.05, 0.22), Font = Enum.Font.Gotham, TextColor3 = WHITE, TextYAlignment = Enum.TextYAlignment.Top })
	button(f, "Relever le d\u{e9}fi", { Size = UDim2.fromScale(0.8, 0.18), Position = UDim2.fromScale(0.1, 0.76), BackgroundColor3 = Color3.fromRGB(255, 220, 120) }, function() choisir("defi") end)
	label(content, d.defi.regle, { Size = UDim2.fromScale(0.94, 0.1), Position = UDim2.fromScale(0.03, 0.87), Font = Enum.Font.Gotham, TextColor3 = GRAY })
end

-- ===== Messages du serveur =====
Update.OnClientEvent:Connect(function(d)
	if type(d) ~= "table" then return end
	if d.t == "open" then
		endF.Visible = false
		baseTitre = d.titre
		titleL.Text = d.titre; ruleL.Text = d.regle
		active = true; gui.Enabled = true; PPS.Enabled = false
		ecranMode(d)
	elseif d.t == "go" then
		clearContent()
		if d.regle then ruleL.Text = d.regle end
		titleL.Text = baseTitre .. (d.defi and "  \u{b7}  D\u{c9}FI \u{d7}2" or "")
		local b = builders[d.game]
		if b then current = b(content, d) end
	elseif d.t == "end" then
		active = false
		if current and current.destroy then current.destroy() end
		endTitle.Text = d.titre
		endTitle.TextColor3 = d.gagne and GOLD or WHITE
		endDetail.Text = d.detail
		local suffixe = (d.defi and d.defiOk) and "   \u{b7} D\u{c9}FI \u{d7}2 R\u{c9}USSI" or ""
		endReward.Text = d.credits > 0 and (("+%d Crédits   (+%d XP)"):format(d.credits, d.xp) .. suffixe) or "Pas de r\u{e9}compense cette fois"
		endSolde.Text = ("Solde : %s Crédits"):format(tostring(d.solde))
		endF.Visible = true
	elseif d.t == "force_close" then
		active = false; gui.Enabled = false; PPS.Enabled = true; clearContent()
	elseif current and current.handle then
		current.handle(d)
	end
end)
