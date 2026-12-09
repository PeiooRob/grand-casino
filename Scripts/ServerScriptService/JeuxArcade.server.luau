-- JeuxArcade : jeux d'adresse et de reflexion du niveau 1 (touche E), avec MODE DEFI.
-- AUCUN jeu de hasard avec mise : chaque jeu se gagne par l'habilete ou la reflexion.
-- Mode Defi : meme jeu en plus difficile. Objectif atteint => recompense normale x2 ;
-- objectif manque => recompense normale (le joueur ne perd JAMAIS rien). Tout est valide cote serveur.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Recompenses = require(script.Parent:WaitForChild("Recompenses"))
local CFG = require(RS:WaitForChild("CasinoConfig"))   -- recompenses et defis : voir CasinoConfig.ARCADE
local rnd = Random.new()
local DEFI = CFG.ARCADE.DEFI

local remotes = Instance.new("Folder"); remotes.Name = "ArcadeRemotes"; remotes.Parent = RS
local Update = Instance.new("RemoteEvent"); Update.Name = "ArcadeUpdate"; Update.Parent = remotes
local Action = Instance.new("RemoteEvent"); Action.Name = "ArcadeAction"; Action.Parent = remotes

local sessions, busy, lastPrompt, lastEnd, rate = {}, {}, {}, {}, {}
local GAMES = {}

-- ===== Outils de session =====
local function send(s, data)
	if sessions[s.player] == s and not s.over then Update:FireClient(s.player, data) end
end

local function setFrozen(player, frozen)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if frozen then
		if player:GetAttribute("ArcadeWS") == nil then
			player:SetAttribute("ArcadeWS", hum.WalkSpeed); player:SetAttribute("ArcadeJP", hum.JumpPower); player:SetAttribute("ArcadeJH", hum.JumpHeight)
		end
		hum.WalkSpeed = 0; hum.JumpPower = 0; hum.JumpHeight = 0
	else
		local ws = player:GetAttribute("ArcadeWS")
		if ws ~= nil then
			hum.WalkSpeed = ws; hum.JumpPower = player:GetAttribute("ArcadeJP") or 50; hum.JumpHeight = player:GetAttribute("ArcadeJH") or 7.2
			player:SetAttribute("ArcadeWS", nil); player:SetAttribute("ArcadeJP", nil); player:SetAttribute("ArcadeJH", nil)
		end
	end
end

local function closeSession(s)
	s.over = true
	if sessions[s.player] == s then sessions[s.player] = nil end
	if busy[s.prompt] == s.player then busy[s.prompt] = nil end
	lastEnd[s.player] = os.clock()
	setFrozen(s.player, false)
	task.delay(1.5, function()
		if s.prompt.Parent and not busy[s.prompt] then s.prompt.Enabled = true end
	end)
end

-- Fin de partie. r = { gagne, credits (recompense NORMALE), titre, detail, defiOk }
local function finish(s, r)
	if s.over then return end
	pcall(function() require(script.Parent:WaitForChild("Statistiques")).FinPartie(s.player, s.game, r.gagne == true, r.score or r.credits, s.defi and r.defiOk) end)
	local credits = r.credits or 0
	local detail = r.detail or ""
	local defiOk = false
	if s.defi then
		if r.defiOk and credits > 0 then
			credits = credits * DEFI.multiplicateur
			defiOk = true
			detail = detail .. "  Défi réussi : récompense doublée !"
		elseif r.defiOk then
			defiOk = true
		else
			detail = detail .. "  Défi non atteint : vous gardez la récompense normale."
		end
	end
	local donne, xp = 0, 0
	if credits > 0 then
		donne, xp = Recompenses.Donner(s.player, credits, r.xp or math.floor(credits * CFG.ARCADE.XP_PAR_CREDIT), "arcade:" .. s.game .. (s.defi and ":defi" or ""))
	end
	Update:FireClient(s.player, { t = "end", gagne = r.gagne, titre = r.titre, detail = detail, credits = donne, xp = xp, solde = Recompenses.Solde(s.player), defi = s.defi, defiOk = defiOk })
	closeSession(s)
end

local function quit(s, silent)
	if s.over then return end
	if silent or not s.pret then closeSession(s) return end
	local g = GAMES[s.game]
	local r = g.quit and g.quit(s) or { gagne = false, credits = 0, titre = "Partie interrompue", detail = "" }
	r.defiOk = false
	-- Economie V2 : une partie interrompue par le joueur ne rapporte aucun Credit (EconomieConfig.PARTIES.ABANDON_RECOMPENSE)
	if (r.credits or 0) > 0 then r.detail = (r.detail or "") .. "  Partie interrompue : aucune récompense." end
	r.credits = CFG.ECONOMIE.PARTIES.ABANDON_RECOMPENSE
	finish(s, r)
end

-- Ouverture : le joueur choisit d'abord le mode (normal ou defi), le jeu demarre ensuite
local function startGame(player, prompt, gameId)
	if sessions[player] then return end
	local g = GAMES[gameId]
	if not g or busy[prompt] then return end
	local ch = player.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	if not hum or hum.Health <= 0 or not hrp then return end
	if (hrp.Position - prompt.Parent.WorldPosition).Magnitude > 16 then return end
	if lastEnd[player] and os.clock() - lastEnd[player] < 1.5 then return end
	local s = { player = player, game = gameId, prompt = prompt, t0 = os.clock(), st = {}, over = false, defi = false, pret = false }
	sessions[player] = s; busy[prompt] = player; lastPrompt[player] = prompt
	prompt.Enabled = false
	setFrozen(player, true)
	local d = DEFI.jeux[gameId]
	Update:FireClient(player, {
		t = "open", game = gameId, titre = g.titre, regle = g.regle,
		defi = { titre = d.titre, description = d.description, objectif = d.objectif, multiplicateur = DEFI.multiplicateur, regle = DEFI.regle },
	})
end

-- ===== 1. FRUITS : memoire d'une suite =====
local FRUITS = { "🍒", "🍋", "🍊", "🍇", "🔔", "⭐" }
GAMES.memoire = {
	titre = "Mémoire des fruits",
	regle = "Mémorisez la suite de fruits, puis reproduisez-la. Chaque manche ajoute un fruit. 10 manches.",
	regleDefi = "Défi : les fruits défilent très vite. Atteignez la manche 8 pour doubler la récompense.",
	start = function(s)
		local st = s.st
		st.seq, st.round, st.pos, st.inputAt = {}, 1, 0, math.huge
		st.pas = s.defi and 0.45 or 0.75
		for i = 1, 12 do st.seq[i] = rnd:NextInteger(1, 6) end
		return { symboles = FRUITS, manches = 10 }
	end,
	show = function(s)
		local st = s.st
		local len = st.round + 2
		local seq = {}
		for i = 1, len do seq[i] = st.seq[i] end
		st.pos, st.len = 0, len
		st.inputAt = os.clock() + 0.8 + len * st.pas - 0.3
		send(s, { t = "show", seq = seq, manche = st.round, pas = st.pas })
	end,
	begin = function(s) GAMES.memoire.show(s) end,
	action = function(s, a, p)
		local st = s.st
		if a ~= "press" or type(p) ~= "number" then return end
		p = math.floor(p)
		if p < 1 or p > 6 or os.clock() < st.inputAt then return end
		if p == st.seq[st.pos + 1] then
			st.pos += 1
			send(s, { t = "ok", pos = st.pos, len = st.len })
			if st.pos == st.len then
				if st.round >= 10 then
					finish(s, { gagne = true, credits = CFG.RecompenseArcade("memoire", 1), titre = "Mémoire parfaite !", detail = "Les 10 manches sont réussies.", defiOk = true })
					return
				end
				st.round += 1; st.inputAt = math.huge
				task.delay(1.0, function() if not s.over then GAMES.memoire.show(s) end end)
			end
		else
			st.inputAt = math.huge
			send(s, { t = "bad" })
			local done = st.round - 1
			task.delay(1.2, function()
				finish(s, { gagne = done >= 5, credits = CFG.RecompenseArcade("memoire", done / 10), titre = "Raté !", detail = ("Vous avez réussi %d manche(s)."):format(done), defiOk = done >= 8 })
			end)
		end
	end,
	quit = function(s)
		local done = s.st.round - 1
		return { gagne = false, credits = CFG.RecompenseArcade("memoire", done / 10), titre = "Partie arrêtée", detail = ("%d manche(s) réussie(s)."):format(done) }
	end,
}

-- ===== 2. DIAMANTS : Mastermind =====
local GEMS = { "🔴", "🔵", "🟢", "🟡", "🟣", "🟠" }
GAMES.mastermind = {
	titre = "Mastermind des diamants",
	regle = "Devinez le code de 4 gemmes (6 couleurs, répétitions possibles) en 8 essais maximum.",
	regleDefi = "Défi : devinez le code de 4 gemmes (6 couleurs) en 6 essais seulement. Brisez-le pour doubler la récompense.",
	start = function(s)
		local st = s.st
		st.secret, st.essais, st.max = {}, 0, (s.defi and 6 or 8)
		for i = 1, 4 do st.secret[i] = rnd:NextInteger(1, 6) end
		return { couleurs = 6, longueur = 4, essaisMax = st.max }
	end,
	action = function(s, a, p)
		if a ~= "guess" or type(p) ~= "table" then return end
		local st = s.st
		if st.essais >= st.max or st.locked then return end
		local g = {}
		for i = 1, 4 do
			local v = p[i]
			if type(v) ~= "number" then return end
			v = math.floor(v)
			if v < 1 or v > 6 then return end
			g[i] = v
		end
		st.essais += 1
		local exact, partial = 0, 0
		local sc, gc = { 0, 0, 0, 0, 0, 0 }, { 0, 0, 0, 0, 0, 0 }
		for i = 1, 4 do
			if g[i] == st.secret[i] then exact += 1 else sc[st.secret[i]] += 1; gc[g[i]] += 1 end
		end
		for c = 1, 6 do partial += math.min(sc[c], gc[c]) end
		send(s, { t = "guess", n = st.essais, guess = g, exact = exact, partial = partial })
		if exact == 4 then
			st.locked = true
			task.delay(0.8, function() finish(s, { gagne = true, credits = CFG.RecompenseArcade("mastermind", (9 - st.essais) / 8), titre = "Code brisé !", detail = ("Trouvé en %d essai(s)."):format(st.essais), defiOk = true }) end)
		elseif st.essais >= st.max then
			st.locked = true
			local code = ""
			for i = 1, 4 do code ..= GEMS[st.secret[i]] end
			task.delay(0.8, function() finish(s, { gagne = false, credits = 0, titre = "Coffre verrouillé", detail = "Le code était : " .. code, defiOk = false }) end)
		end
	end,
}

-- ===== 3. DRAGON : reflexes =====
local function recReflexes(sc) return (sc >= 100) and CFG.RecompenseArcade("reflexes", sc / 700) or 0 end
GAMES.reflexes = {
	titre = "Lanternes du Dragon",
	regle = "Touchez chaque lanterne avant qu'elle ne s'éteigne. Plus vite vous touchez, plus vous marquez. 30 secondes.",
	regleDefi = "Défi : les lanternes s'éteignent très vite. Marquez 700 points pour doubler la récompense. 30 secondes.",
	start = function(s)
		local st = s.st
		st.score, st.targets, st.nextId, st.hits, st.misses = 0, {}, 0, 0, 0
		return { duree = 30 }
	end,
	begin = function(s)
		task.spawn(function()
			local st = s.st
			local f = s.defi and 0.8 or 1
			local t0 = os.clock()
			task.wait(1.2)
			while not s.over do
				local el = os.clock() - t0
				if el >= 30 then break end
				local prog = el / 30
				st.nextId += 1
				local id = st.nextId
				local life = (1.5 - prog * 0.7) * f
				st.targets[id] = { t = os.clock(), life = life, alive = true }
				send(s, { t = "spawn", id = id, x = rnd:NextNumber(0.1, 0.9), y = rnd:NextNumber(0.14, 0.86), life = life })
				task.delay(life + 0.4, function()
					local tg = st.targets[id]
					if tg and tg.alive then tg.alive = false; st.misses += 1; send(s, { t = "miss", id = id }) end
				end)
				task.wait((0.85 - prog * 0.35) * f)
			end
			task.wait(1.6)
			if s.over then return end
			local sc = st.score
			finish(s, { gagne = sc >= 200, credits = recReflexes(sc), titre = "Temps écoulé !", detail = ("Score : %d  |  Lanternes touchées : %d  |  Manquées : %d"):format(sc, st.hits, st.misses), defiOk = sc >= 700 })
		end)
	end,
	action = function(s, a, p)
		if a ~= "hit" or type(p) ~= "number" then return end
		local st = s.st
		local tg = st.targets[math.floor(p)]
		if not tg or not tg.alive then return end
		local el = os.clock() - tg.t
		if el < 0.1 or el > tg.life + 0.3 then return end
		tg.alive = false
		st.hits += 1
		local pts = 10 + math.floor(math.clamp(1 - el / tg.life, 0, 1) * 10)
		st.score += pts
		send(s, { t = "hit", id = math.floor(p), score = st.score, pts = pts })
	end,
	quit = function(s)
		return { gagne = false, credits = recReflexes(s.st.score), titre = "Partie arrêtée", detail = "Score : " .. s.st.score }
	end,
}

-- ===== 4. PHARAON : Nim (strategie contre le Pharaon) =====
local function nimSum(p) return bit32.bxor(p[1], p[2], p[3]) end
GAMES.nim = {
	titre = "Défi du Pharaon",
	regle = "Retirez des pierres d'une seule rangée. Celui qui prend la DERNIÈRE pierre gagne. Réfléchissez : le Pharaon joue très bien !",
	regleDefi = "Défi : des rangées de 6 à 10 pierres. Prenez la dernière pierre pour doubler la récompense. Le Pharaon joue très bien !",
	start = function(s)
		local st = s.st
		local lo, hi = (s.defi and 6 or 3), (s.defi and 10 or 7)
		repeat
			st.piles = { rnd:NextInteger(lo, hi), rnd:NextInteger(lo, hi), rnd:NextInteger(lo, hi) }
		until nimSum(st.piles) ~= 0   -- le joueur qui commence peut toujours gagner s'il joue parfaitement
		st.busy = false
		return { piles = { st.piles[1], st.piles[2], st.piles[3] } }
	end,
	action = function(s, a, p)
		if a ~= "take" or type(p) ~= "table" then return end
		local st = s.st
		if st.busy then return end
		local i, c = tonumber(p[1]), tonumber(p[2])
		if not i or not c then return end
		i, c = math.floor(i), math.floor(c)
		if i < 1 or i > 3 or c < 1 or c > st.piles[i] then return end
		st.piles[i] -= c
		send(s, { t = "state", piles = { st.piles[1], st.piles[2], st.piles[3] }, who = "joueur", move = { i, c } })
		if st.piles[1] + st.piles[2] + st.piles[3] == 0 then
			st.busy = true
			task.delay(0.8, function() finish(s, { gagne = true, credits = CFG.RecompenseArcade("nim", 0.6), titre = "Le Pharaon s'incline !", detail = "Vous avez pris la dernière pierre.", defiOk = true }) end)
			return
		end
		st.busy = true
		task.delay(1.1, function()
			if s.over then return end
			local x = nimSum(st.piles)
			local pidx, pc
			if x ~= 0 then
				for k = 1, 3 do
					local target = bit32.bxor(st.piles[k], x)
					if target < st.piles[k] then pidx = k; pc = st.piles[k] - target; break end
				end
			end
			if not pidx then
				local best = 1
				for k = 2, 3 do if st.piles[k] > st.piles[best] then best = k end end
				pidx, pc = best, 1
			end
			st.piles[pidx] -= pc
			send(s, { t = "state", piles = { st.piles[1], st.piles[2], st.piles[3] }, who = "pharaon", move = { pidx, pc } })
			if st.piles[1] + st.piles[2] + st.piles[3] == 0 then
				task.delay(0.8, function() finish(s, { gagne = false, credits = 0, titre = "Le Pharaon triomphe", detail = "Il a pris la dernière pierre. Réessayez !", defiOk = false }) end)
			else
				st.busy = false
			end
		end)
	end,
}

-- ===== 5. GALAXIE : calcul mental chronometre =====
local function genQ(i)
	if i <= 3 then
		local a, b = rnd:NextInteger(10, 60), rnd:NextInteger(10, 60)
		return a .. " + " .. b, a + b
	elseif i <= 6 then
		if rnd:NextInteger(1, 2) == 1 then
			local a, b = rnd:NextInteger(40, 99), rnd:NextInteger(10, 39)
			return a .. " - " .. b, a - b
		else
			local a, b = rnd:NextInteger(3, 12), rnd:NextInteger(3, 12)
			return a .. " × " .. b, a * b
		end
	else
		if rnd:NextInteger(1, 2) == 1 then
			local a, b = rnd:NextInteger(11, 19), rnd:NextInteger(3, 9)
			return a .. " × " .. b, a * b
		else
			local a, b, c = rnd:NextInteger(2, 9), rnd:NextInteger(2, 9), rnd:NextInteger(5, 30)
			return "(" .. a .. " × " .. b .. ") + " .. c, a * b + c
		end
	end
end
GAMES.calcul = {
	titre = "Navigation galactique",
	regle = "10 calculs de plus en plus difficiles, 12 secondes chacun. Utilisez le pavé numérique.",
	regleDefi = "Défi : 10 calculs, 8 secondes chacun. Au moins 9 bonnes réponses pour doubler la récompense.",
	start = function(s)
		local st = s.st
		st.i, st.correct, st.token, st.temps = 0, 0, 0, (s.defi and 8 or 12)
		return { n = 10 }
	end,
	nextQ = function(s)
		local st = s.st
		st.i += 1
		if st.i > 10 then
			local c = st.correct
			finish(s, { gagne = c >= 7, credits = CFG.RecompenseArcade("calcul", c / 10), titre = c == 10 and "Navigateur parfait !" or "Fin du voyage", detail = ("%d bonne(s) réponse(s) sur 10."):format(c), defiOk = c >= 9 })
			return
		end
		local text, ans = genQ(st.i)
		st.ans, st.deadline = ans, os.clock() + st.temps
		st.token += 1
		local my = st.token
		send(s, { t = "q", i = st.i, n = 10, text = text, tempsMax = st.temps })
		task.delay(st.temps + 0.4, function()
			if s.over or st.token ~= my then return end
			st.token += 1
			send(s, { t = "res", ok = false, bonne = st.ans })
			task.delay(1.1, function() if not s.over then GAMES.calcul.nextQ(s) end end)
		end)
	end,
	begin = function(s) task.wait(0.4); GAMES.calcul.nextQ(s) end,
	action = function(s, a, p)
		if a ~= "answer" or type(p) ~= "number" then return end
		local st = s.st
		if os.clock() > st.deadline + 0.4 then return end
		st.token += 1   -- invalide la minuterie de cette question
		local ok = (math.floor(p) == st.ans)
		if ok then st.correct += 1 end
		send(s, { t = "res", ok = ok, bonne = st.ans })
		st.deadline = -1
		task.delay(1.1, function() if not s.over then GAMES.calcul.nextQ(s) end end)
	end,
	quit = function(s)
		local c = s.st.correct
		return { gagne = false, credits = CFG.RecompenseArcade("calcul", c / 10), titre = "Partie arrêtée", detail = c .. " bonne(s) réponse(s)." }
	end,
}

-- ===== 6. TRESOR : Puissance 4 contre le Capitaine =====
local COLS, ROWS = 7, 6
local ORDER = { 4, 3, 5, 2, 6, 1, 7 }
local DIRS = { { 1, 0 }, { 0, 1 }, { 1, 1 }, { 1, -1 } }
local function newBoard() local b = {} for c = 1, COLS do b[c] = {} end return b end
local function winFrom(b, c, r, who)
	for _, d in ipairs(DIRS) do
		local n = 1
		for sgn = -1, 1, 2 do
			local k = 1
			while true do
				local cc, rr = c + d[1] * k * sgn, r + d[2] * k * sgn
				if cc < 1 or cc > COLS or rr < 1 or rr > ROWS or b[cc][rr] ~= who then break end
				n += 1; k += 1
			end
		end
		if n >= 4 then return true end
	end
	return false
end
local function boardFull(b)
	for c = 1, COLS do if #b[c] < ROWS then return false end end
	return true
end
local function evaluate(b)
	local score = 0
	for r = 1, ROWS do
		if b[4][r] == 2 then score += 3 elseif b[4][r] == 1 then score -= 3 end
	end
	for _, d in ipairs(DIRS) do
		for c = 1, COLS do
			for r = 1, ROWS do
				local ec, er = c + d[1] * 3, r + d[2] * 3
				if ec >= 1 and ec <= COLS and er >= 1 and er <= ROWS then
					local a, h = 0, 0
					for k = 0, 3 do
						local v = b[c + d[1] * k][r + d[2] * k]
						if v == 2 then a += 1 elseif v == 1 then h += 1 end
					end
					if a > 0 and h == 0 then
						if a == 3 then score += 5 elseif a == 2 then score += 2 end
					elseif h > 0 and a == 0 then
						if h == 3 then score -= 6 elseif h == 2 then score -= 2 end
					end
				end
			end
		end
	end
	return score
end
local function minimax(b, depth, alpha, beta, maxi, lc, lr, lw)
	if lw and winFrom(b, lc, lr, lw) then return (lw == 2 and 1 or -1) * (100000 + depth) end
	if boardFull(b) then return 0 end
	if depth == 0 then return evaluate(b) end
	if maxi then
		local best = -math.huge
		for _, c in ipairs(ORDER) do
			if #b[c] < ROWS then
				local r = #b[c] + 1
				b[c][r] = 2
				local v = minimax(b, depth - 1, alpha, beta, false, c, r, 2)
				b[c][r] = nil
				if v > best then best = v end
				if best > alpha then alpha = best end
				if alpha >= beta then break end
			end
		end
		return best
	else
		local best = math.huge
		for _, c in ipairs(ORDER) do
			if #b[c] < ROWS then
				local r = #b[c] + 1
				b[c][r] = 1
				local v = minimax(b, depth - 1, alpha, beta, true, c, r, 1)
				b[c][r] = nil
				if v < best then best = v end
				if best < beta then beta = best end
				if alpha >= beta then break end
			end
		end
		return best
	end
end
local function aiMove(b, prof)
	local bestC, bestV = nil, -math.huge
	for _, c in ipairs(ORDER) do
		if #b[c] < ROWS then
			local r = #b[c] + 1
			b[c][r] = 2
			local v = minimax(b, prof, -math.huge, math.huge, false, c, r, 2)
			b[c][r] = nil
			if v > bestV then bestV, bestC = v, c end
		end
	end
	return bestC
end
local function copyBoard(b)
	local out = {}
	for c = 1, COLS do out[c] = {} for r = 1, #b[c] do out[c][r] = b[c][r] end end
	return out
end
GAMES.puissance4 = {
	titre = "Puissance 4 du Capitaine",
	regle = "Alignez 4 jetons (horizontal, vertical ou diagonal) avant le Capitaine. Vous jouez en premier (jetons dorés).",
	regleDefi = "Défi : le Capitaine réfléchit deux coups plus loin. Alignez 4 jetons avant lui pour doubler la récompense.",
	start = function(s) s.st.board = newBoard(); s.st.busy = false; s.st.prof = s.defi and 6 or 4; return { cols = COLS, rows = ROWS } end,
	action = function(s, a, p)
		if a ~= "drop" or type(p) ~= "number" then return end
		local st = s.st
		if st.busy then return end
		local c = math.floor(p)
		if c < 1 or c > COLS or #st.board[c] >= ROWS then return end
		local r = #st.board[c] + 1
		st.board[c][r] = 1
		send(s, { t = "state", board = copyBoard(st.board), last = { c = c, r = r, who = 1 } })
		if winFrom(st.board, c, r, 1) then
			st.busy = true
			task.delay(1.0, function() finish(s, { gagne = true, credits = CFG.RecompenseArcade("puissance4", 0.8), titre = "Le Capitaine est battu !", detail = "Vous avez aligné 4 jetons.", defiOk = true }) end)
			return
		end
		if boardFull(st.board) then
			st.busy = true
			task.delay(1.0, function() finish(s, { gagne = false, credits = CFG.RecompenseArcade("puissance4", 0.3), titre = "Match nul", detail = "La grille est pleine.", defiOk = false }) end)
			return
		end
		st.busy = true
		task.delay(0.7, function()
			if s.over then return end
			local ac = aiMove(st.board, st.prof)
			local ar = #st.board[ac] + 1
			st.board[ac][ar] = 2
			send(s, { t = "state", board = copyBoard(st.board), last = { c = ac, r = ar, who = 2 } })
			if winFrom(st.board, ac, ar, 2) then
				task.delay(1.0, function() finish(s, { gagne = false, credits = 0, titre = "Le Capitaine gagne", detail = "Il a aligné 4 jetons. Revanche ?", defiOk = false }) end)
			elseif boardFull(st.board) then
				task.delay(1.0, function() finish(s, { gagne = false, credits = CFG.RecompenseArcade("puissance4", 0.3), titre = "Match nul", detail = "La grille est pleine.", defiOk = false }) end)
			else
				st.busy = false
			end
		end)
	end,
}

-- ===== 7. ROYAL : quiz de culture generale =====
local BANK = {
	{ "Quelle est la capitale de l'Australie ?", { "Sydney", "Melbourne", "Canberra", "Perth" }, 3 },
	{ "Quelle planète est la plus proche du Soleil ?", { "Vénus", "Mercure", "Mars", "Terre" }, 2 },
	{ "Combien de côtés possède un hexagone ?", { "5", "6", "7", "8" }, 2 },
	{ "Qui a peint la Joconde ?", { "Michel-Ange", "Raphaël", "Léonard de Vinci", "Botticelli" }, 3 },
	{ "Quel est le plus grand océan du monde ?", { "Atlantique", "Indien", "Pacifique", "Arctique" }, 3 },
	{ "Quel est le symbole chimique de l'or ?", { "Ag", "Au", "Or", "Fe" }, 2 },
	{ "En quelle année l'homme a-t-il marché sur la Lune pour la première fois ?", { "1959", "1965", "1969", "1975" }, 3 },
	{ "Quel fleuve traverse Paris ?", { "La Loire", "La Seine", "Le Rhône", "La Garonne" }, 2 },
	{ "Combien de joueurs une équipe de football aligne-t-elle sur le terrain ?", { "9", "10", "11", "12" }, 3 },
	{ "Quel est le plus grand mammifère terrestre ?", { "La girafe", "Le rhinocéros", "L'éléphant d'Afrique", "L'hippopotame" }, 3 },
	{ "Quel gaz les plantes absorbent-elles pour la photosynthèse ?", { "L'oxygène", "L'azote", "Le dioxyde de carbone", "L'hélium" }, 3 },
	{ "Combien de continents compte-t-on selon la convention la plus courante ?", { "5", "6", "7", "8" }, 3 },
	{ "Qui a écrit « Les Misérables » ?", { "Émile Zola", "Victor Hugo", "Balzac", "Flaubert" }, 2 },
	{ "Quelle est la racine carrée de 144 ?", { "11", "12", "13", "14" }, 2 },
	{ "Quel instrument possède 88 touches ?", { "L'orgue", "L'accordéon", "Le piano", "La harpe" }, 3 },
	{ "Quel est le plus petit nombre premier ?", { "0", "1", "2", "3" }, 3 },
	{ "Qui a écrit « Roméo et Juliette » ?", { "Molière", "Shakespeare", "Dante", "Goethe" }, 2 },
	{ "Quelle est la capitale du Japon ?", { "Kyoto", "Osaka", "Tokyo", "Nagoya" }, 3 },
	{ "Quel est le symbole chimique de l'oxygène ?", { "Or", "Os", "O", "Ox" }, 3 },
	{ "En quelle année a eu lieu la Révolution française ?", { "1689", "1789", "1815", "1848" }, 2 },
	{ "Quel est l'animal terrestre le plus rapide ?", { "Le lion", "Le guépard", "L'antilope", "Le cheval" }, 2 },
	{ "Combien de cordes possède une guitare classique ?", { "4", "5", "6", "7" }, 3 },
	{ "Quelle est la plus haute montagne du monde ?", { "Le K2", "L'Everest", "Le Mont Blanc", "Le Kilimandjaro" }, 2 },
	{ "Quelle est la monnaie du Japon ?", { "Le won", "Le yuan", "Le yen", "Le ringgit" }, 3 },
	{ "Combien font 7 × 8 ?", { "54", "56", "58", "64" }, 2 },
	{ "Quel peintre a réalisé « La Nuit étoilée » ?", { "Monet", "Van Gogh", "Picasso", "Dalí" }, 2 },
	{ "Quel est le plus grand désert chaud du monde ?", { "Le Gobi", "Le Kalahari", "Le Sahara", "L'Atacama" }, 3 },
	{ "Combien de minutes y a-t-il dans une heure et demie ?", { "60", "80", "90", "100" }, 3 },
	{ "Quelle planète est surnommée la planète rouge ?", { "Vénus", "Mars", "Jupiter", "Saturne" }, 2 },
	{ "Quelle est la capitale de l'Espagne ?", { "Lisbonne", "Rome", "Madrid", "Mexico" }, 3 },
	{ "Quel est l'état de l'eau à 120 °C, à la pression normale ?", { "Solide", "Liquide", "Gazeux", "Plasma" }, 3 },
	{ "Quel est le plus long fleuve d'Europe ?", { "Le Danube", "La Volga", "Le Rhin", "La Loire" }, 2 },
}
local function shuffled(list)
	local t = table.clone(list)
	for i = #t, 2, -1 do local j = rnd:NextInteger(1, i); t[i], t[j] = t[j], t[i] end
	return t
end
GAMES.quiz = {
	titre = "Quiz royal",
	regle = "8 questions de culture générale, 15 secondes chacune. Une seule bonne réponse.",
	regleDefi = "Défi : 8 questions, 8 secondes chacune. Au moins 7 bonnes réponses pour doubler la récompense.",
	start = function(s)
		local st = s.st
		st.qs = {}
		local pool = shuffled(BANK)
		for i = 1, 8 do
			local q = pool[i]
			local order = shuffled({ 1, 2, 3, 4 })
			local choix, bonne = {}, 1
			for k, idx in ipairs(order) do choix[k] = q[2][idx]; if idx == q[3] then bonne = k end end
			st.qs[i] = { q = q[1], choix = choix, bonne = bonne }
		end
		st.i, st.correct, st.token, st.temps = 0, 0, 0, (s.defi and 8 or 15)
		return { n = 8 }
	end,
	nextQ = function(s)
		local st = s.st
		st.i += 1
		if st.i > 8 then
			local c = st.correct
			finish(s, { gagne = c >= 5, credits = CFG.RecompenseArcade("quiz", c / 8), titre = c == 8 and "Sans faute !" or "Fin du quiz", detail = ("%d bonne(s) réponse(s) sur 8."):format(c), defiOk = c >= 7 })
			return
		end
		local q = st.qs[st.i]
		st.deadline = os.clock() + st.temps
		st.token += 1
		local my = st.token
		send(s, { t = "q", i = st.i, n = 8, question = q.q, choix = q.choix, tempsMax = st.temps })
		task.delay(st.temps + 0.4, function()
			if s.over or st.token ~= my then return end
			st.token += 1
			send(s, { t = "res", choix = 0, bonne = q.bonne })
			task.delay(1.5, function() if not s.over then GAMES.quiz.nextQ(s) end end)
		end)
	end,
	begin = function(s) task.wait(0.4); GAMES.quiz.nextQ(s) end,
	action = function(s, a, p)
		if a ~= "answer" or type(p) ~= "number" then return end
		local st = s.st
		p = math.floor(p)
		if p < 1 or p > 4 or os.clock() > st.deadline + 0.4 then return end
		st.token += 1
		st.deadline = -1
		local q = st.qs[st.i]
		if p == q.bonne then st.correct += 1 end
		send(s, { t = "res", choix = p, bonne = q.bonne })
		task.delay(1.5, function() if not s.over then GAMES.quiz.nextQ(s) end end)
	end,
	quit = function(s)
		local c = s.st.correct
		return { gagne = false, credits = CFG.RecompenseArcade("quiz", c / 8), titre = "Partie arrêtée", detail = c .. " bonne(s) réponse(s)." }
	end,
}

-- ===== 8. RETRO 88 : Tour de Hanoi =====
local function hanoiPegs(n)
	local p = { {}, {}, {} }
	for k = n, 1, -1 do table.insert(p[1], k) end
	return p
end
local function copyPegs(p) return { table.clone(p[1]), table.clone(p[2]), table.clone(p[3]) } end
GAMES.hanoi = {
	titre = "Tour de Hanoï",
	regle = "Déplacez les 4 disques sur la tour de droite, un seul à la fois, sans jamais poser un grand disque sur un plus petit. Minimum : 15 coups.",
	regleDefi = "Défi : 5 disques (minimum 31 coups). Terminez en 40 coups ou moins pour doubler la récompense.",
	start = function(s)
		local st = s.st
		st.n = s.defi and 5 or 4
		st.opt = 2 ^ st.n - 1
		st.pegs, st.moves = hanoiPegs(st.n), 0
		return { pegs = copyPegs(st.pegs), n = st.n }
	end,
	action = function(s, a, p)
		local st = s.st
		if st.done then return end
		if a == "reset" then
			st.pegs, st.moves = hanoiPegs(st.n), 0
			send(s, { t = "state", pegs = copyPegs(st.pegs), moves = 0 })
			return
		end
		if a ~= "move" or type(p) ~= "table" then return end
		local from, to = tonumber(p[1]), tonumber(p[2])
		if not from or not to then return end
		from, to = math.floor(from), math.floor(to)
		if from < 1 or from > 3 or to < 1 or to > 3 or from == to then return end
		local src, dst = st.pegs[from], st.pegs[to]
		if #src == 0 then send(s, { t = "bad", msg = "Cette tour est vide." }) return end
		local disc = src[#src]
		if #dst > 0 and dst[#dst] < disc then send(s, { t = "bad", msg = "Impossible : on ne pose pas un grand disque sur un petit." }) return end
		table.remove(src); table.insert(dst, disc)
		st.moves += 1
		send(s, { t = "state", pegs = copyPegs(st.pegs), moves = st.moves })
		if #st.pegs[3] == st.n then
			st.done = true
			local m, opt = st.moves, st.opt
			local ratio = (m <= opt and 1) or (m <= opt + 3 and 0.75) or (m <= opt + 10 and 0.5) or 0.25
			task.delay(1.0, function() finish(s, { gagne = true, credits = CFG.RecompenseArcade("hanoi", ratio), titre = m == opt and "Parfait !" or "Tour reconstruite !", detail = ("Réussi en %d coups (minimum : %d)."):format(m, opt), defiOk = m <= opt + 9 }) end)
		end
	end,
}

-- ===== Postes de jeu : une touche E par machine =====
local THEME_TO_GAME = { FRUITS = "memoire", DIAMANTS = "mastermind", DRAGON = "reflexes", PHARAON = "nim", ESPACE = "calcul", PIRATE = "puissance4", ROYAL = "quiz", RETRO = "hanoi" }
local function setupMachines()
	local root = workspace:WaitForChild("GrandCasino"):WaitForChild("Niveau1_Machines")
	local n = 0
	for _, island in ipairs(root:GetChildren()) do
		local theme = island.Name:gsub("^Ilot_", "")
		local gid = THEME_TO_GAME[theme]
		if gid then
			for _, body in ipairs(island:GetChildren()) do
				if body.Name == "BanqueCorps" and body:IsA("BasePart") then
					for i = 0, 7 do
						local att = Instance.new("Attachment")
						att.Name = "PosteDeJeu"
						att.CFrame = CFrame.new((i - 3.5) * 3.4, 3.3 - body.Size.Y / 2, -1.5)
						att.Parent = body
						local pp = Instance.new("ProximityPrompt")
						pp.ActionText = "Jouer"
						pp.ObjectText = GAMES[gid].titre
						pp.KeyboardKeyCode = Enum.KeyCode.E
						pp.HoldDuration = 0
						pp.MaxActivationDistance = 8
						pp.RequiresLineOfSight = false
						pp:SetAttribute("Jeu", gid)
						pp.Parent = att
						pp.Triggered:Connect(function(player) startGame(player, pp, gid) end)
						n += 1
					end
				end
			end
		end
	end
		-- bornes fines du rez-de-chaussee (style neon) : un poste par borne
	for _, body in ipairs(game:GetService("CollectionService"):GetTagged("BorneNeon")) do
		local gid = body:GetAttribute("Jeu")
		if gid and GAMES[gid] and not body:FindFirstChild("PosteDeJeu") then
			local att = Instance.new("Attachment")
			att.Name = "PosteDeJeu"
			att.CFrame = CFrame.new(0, 2.9, -1.5)
			att.Parent = body
			local pp = Instance.new("ProximityPrompt")
			pp.ActionText = "Jouer"
			pp.ObjectText = GAMES[gid].titre
			pp.KeyboardKeyCode = Enum.KeyCode.E
			pp.HoldDuration = 0
			pp.MaxActivationDistance = 7
			pp.RequiresLineOfSight = false
			pp:SetAttribute("Jeu", gid)
			pp.Parent = att
			pp.Triggered:Connect(function(player) startGame(player, pp, gid) end)
			n += 1
		end
	end
	print(("[Arcade] %d postes de jeu actifs"):format(n))
end

-- ===== Messages du client (valides, limites) =====
Action.OnServerEvent:Connect(function(player, action, payload)
	if type(action) ~= "string" then return end
	local now = os.clock()
	local r = rate[player]
	if not r or now - r.t > 1 then r = { t = now, n = 0 }; rate[player] = r end
	r.n += 1
	if r.n > 30 then return end
	if action == "replay" then
		local p = lastPrompt[player]
		local gid = p and p:GetAttribute("Jeu")
		if p and gid then startGame(player, p, gid) end
		return
	end
	local s = sessions[player]
	if not s or s.over then return end
	if action == "quit" then
		if not s.pret then
			quit(s, true)
			Update:FireClient(player, { t = "force_close" })
		else
			quit(s, false)
		end
		return
	end
	if action == "mode" then
		if s.pret then return end
		s.defi = (payload == "defi")
		s.pret = true
		local g = GAMES[s.game]
		local data = g.start(s)
		data.t = "go"; data.game = s.game; data.defi = s.defi
		if s.defi and g.regleDefi then data.regle = g.regleDefi end
		Update:FireClient(player, data)
		if g.begin then task.defer(g.begin, s) end
		return
	end
	if not s.pret then return end
	GAMES[s.game].action(s, action, payload)
end)

-- Surveillance : joueur parti, mort ou trop loin => la partie s'arrete sans recompense
task.spawn(function()
	while true do
		task.wait(0.5)
		for player, s in pairs(sessions) do
			local ch = player.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			local attente = (not s.pret) and (os.clock() - s.t0 > 90)
			if not player.Parent or not hum or hum.Health <= 0 or not hrp or (hrp.Position - s.prompt.Parent.WorldPosition).Magnitude > 24 or os.clock() - s.t0 > 480 or attente then
				quit(s, true)
				if player.Parent then Update:FireClient(player, { t = "force_close" }) end
			end
		end
	end
end)
Players.PlayerRemoving:Connect(function(player)
	local s = sessions[player]
	if s then quit(s, true) end
	rate[player], lastPrompt[player], lastEnd[player] = nil, nil, nil
end)

setupMachines()

-- Passerelle de TEST, creee uniquement dans Studio (jamais en ligne) : ouvre une partie au poste le plus
-- proche du joueur, sans passer par la touche E (utile pour tester quand la fenetre n'est pas au premier plan).
if game:GetService("RunService"):IsStudio() then
	local bf = Instance.new("BindableFunction")
	bf.Name = "TestArcade"
	bf.OnInvoke = function(player, gid)
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not hrp then return false end
		local best, bd
		for _, d in ipairs(workspace.GrandCasino.Niveau1_Machines:GetDescendants()) do
			if d:IsA("ProximityPrompt") and d:GetAttribute("Jeu") == gid and d.Enabled then
				local dist = (d.Parent.WorldPosition - hrp.Position).Magnitude
				if not bd or dist < bd then best, bd = d, dist end
			end
		end
		if not best then return false end
		startGame(player, best, gid)
		return true
	end
	bf.Parent = game.ServerStorage
end
