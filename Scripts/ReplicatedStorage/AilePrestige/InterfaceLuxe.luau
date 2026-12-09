-- InterfaceLuxe : petite boite a outils d'interface de l'Aile Prestige (rubis, noir, dorures).
-- Partagee par les ecrans des mini-jeux (menus, resultats, tutoriels). Client uniquement.
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local K = {}

K.C = {
	rubis = Color3.fromRGB(196, 18, 54), rubisClair = Color3.fromRGB(255, 84, 122), rubisSombre = Color3.fromRGB(62, 4, 18),
	noir = Color3.fromRGB(10, 3, 7), noirRubis = Color3.fromRGB(26, 5, 13), panneau = Color3.fromRGB(34, 7, 17),
	or_ = Color3.fromRGB(230, 186, 104), orClair = Color3.fromRGB(255, 230, 170), orSombre = Color3.fromRGB(140, 100, 46),
	blanc = Color3.fromRGB(255, 242, 236), gris = Color3.fromRGB(150, 128, 136), rose = Color3.fromRGB(255, 160, 185),
	orange = Color3.fromRGB(255, 170, 80), rouge = Color3.fromRGB(255, 50, 80),
}
K.POLICE = Font.new("rbxasset://fonts/families/JosefinSans.json", Enum.FontWeight.Bold)
K.POLICE_FINE = Font.new("rbxasset://fonts/families/JosefinSans.json", Enum.FontWeight.SemiBold)
K.POLICE_CHIFFRES = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)

function K.new(classe, props, parent)
	local o = Instance.new(classe)
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

function K.coins(o, r) return K.new("UICorner", { CornerRadius = (typeof(r) == "UDim") and r or UDim.new(0, r or 8) }, o) end

function K.trait(o, couleur, epaisseur, transparence)
	return K.new("UIStroke", { Color = couleur or K.C.or_, Thickness = epaisseur or 2, Transparency = transparence or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end

function K.degrade(o, c1, c2, rotation, t1, t2)
	local g = K.new("UIGradient", { Color = ColorSequence.new(c1, c2 or c1), Rotation = rotation or 90 }, o)
	if t1 or t2 then g.Transparency = NumberSequence.new(t1 or 0, t2 or 0) end
	return g
end

-- degrade dore "metal" (pour textes et cadres)
function K.or_(o, rotation)
	return K.new("UIGradient", { Rotation = rotation or 90, Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 190)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(236, 190, 100)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(200, 146, 64)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 220, 150)) }) }, o)
end

function K.cadre(parent, props)
	local f = K.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = K.C.panneau }, parent)
	for k, v in pairs(props or {}) do f[k] = v end
	return f
end

function K.texte(parent, txt, taille, props)
	local t = K.new("TextLabel", { BackgroundTransparency = 1, Text = txt or "", TextSize = taille or 24, FontFace = K.POLICE, TextColor3 = K.C.blanc,
		RichText = true, TextWrapped = false, Size = UDim2.fromOffset(400, (taille or 24) + 8) }, parent)
	for k, v in pairs(props or {}) do t[k] = v end
	return t
end

function K.contour(t, couleur, epaisseur, transparence)
	return K.new("UIStroke", { Color = couleur or Color3.fromRGB(40, 4, 14), Thickness = epaisseur or 1.5, Transparency = transparence or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual }, t)
end

function K.tween(o, duree, props, style, sens)
	local tw = TweenService:Create(o, TweenInfo.new(duree, style or Enum.EasingStyle.Quad, sens or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

-- panneau luxueux : fond rubis profond, double filet dore, coins coupes suggeres
function K.panneau(parent, pos, taille, props)
	local f = K.cadre(parent, { Position = pos, Size = taille, BackgroundColor3 = K.C.panneau, BackgroundTransparency = 0.08 })
	K.coins(f, 14)
	K.degrade(f, Color3.fromRGB(58, 9, 26), Color3.fromRGB(18, 3, 9), 90)
	local s = K.trait(f, K.C.or_, 2, 0.05)
	K.or_(s, 45)
	local inner = K.cadre(f, { BackgroundTransparency = 1, Position = UDim2.fromOffset(7, 7), Size = UDim2.new(1, -14, 1, -14) })
	K.coins(inner, 10)
	K.trait(inner, K.C.or_, 1, 0.55)
	for k, v in pairs(props or {}) do f[k] = v end
	return f
end

-- bouton : survol, appui, selection manette
function K.bouton(parent, texte, pos, taille, style)
	style = style or "or"
	local b = K.new("TextButton", { Position = pos, Size = taille, AutoButtonColor = false, Text = "", BorderSizePixel = 0,
		BackgroundColor3 = (style == "or") and Color3.fromRGB(232, 186, 100) or Color3.fromRGB(60, 10, 26), Selectable = true }, parent)
	K.coins(b, 12)
	if style == "or" then K.or_(b, 90) else K.degrade(b, Color3.fromRGB(80, 12, 34), Color3.fromRGB(34, 5, 15), 90) end
	local tr = K.trait(b, (style == "or") and Color3.fromRGB(255, 240, 200) or K.C.or_, 2, (style == "or") and 0.2 or 0.15)
	local t = K.texte(b, texte, math.floor(taille.Y.Offset * 0.42), { Size = UDim2.fromScale(1, 1), TextColor3 = (style == "or") and Color3.fromRGB(50, 8, 20) or K.C.orClair, Name = "Libelle" })
	if style ~= "or" then K.contour(t) end
	local sc = K.new("UIScale", { Scale = 1 }, b)
	local sel = K.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 10, 1, 10), Position = UDim2.fromOffset(-5, -5) })
	K.coins(sel, 16); K.trait(sel, Color3.fromRGB(255, 255, 255), 3, 0)
	b.SelectionImageObject = sel
	b.MouseEnter:Connect(function() K.tween(sc, 0.12, { Scale = 1.04 }) end)
	b.MouseLeave:Connect(function() K.tween(sc, 0.12, { Scale = 1 }) end)
	b.MouseButton1Down:Connect(function() K.tween(sc, 0.06, { Scale = 0.96 }) end)
	b.MouseButton1Up:Connect(function() K.tween(sc, 0.1, { Scale = 1.04 }) end)
	b.SelectionGained:Connect(function() K.tween(sc, 0.12, { Scale = 1.05 }) end)
	b.SelectionLost:Connect(function() K.tween(sc, 0.12, { Scale = 1 }) end)
	return b, t
end

-- losange (carre tourne) : gemmes, eclats, decor
function K.losange(parent, taille, pos, couleur, props)
	local f = K.cadre(parent, { Size = UDim2.fromOffset(taille, taille), Position = pos, AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45, BackgroundColor3 = couleur or K.C.rubis })
	for k, v in pairs(props or {}) do f[k] = v end
	return f
end

function K.cercle(parent, taille, pos, couleur, props)
	local f = K.cadre(parent, { Size = UDim2.fromOffset(taille, taille), Position = pos, AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = couleur or K.C.rubis })
	K.coins(f, UDim.new(1, 0))
	for k, v in pairs(props or {}) do f[k] = v end
	return f
end

-- sons (avec repli sur un son interne si l'asset ne charge pas)
local cache = {}
local REPLI = "rbxasset://sounds/electronicpingshort.wav"
function K.son(id, volume, vitesse)
	id = id or REPLI
	local s = Instance.new("Sound")
	s.SoundId = id or REPLI
	s.Volume = volume or 0.5
	s.PlaybackSpeed = vitesse or 1
	s.Parent = SoundService
	if not cache[id] and id ~= REPLI then
		task.delay(1.5, function() if s.Parent and not s.IsLoaded then cache[id] = "echec" end end)
	end
	if cache[id] == "echec" then s.SoundId = REPLI end
	s:Play()
	s.Ended:Connect(function() s:Destroy() end)
	game:GetService("Debris"):AddItem(s, 8)
	return s
end

function K.milliers(n)
	local s = tostring(math.floor(n))
	local r = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (r:gsub("^ ", ""))
end

function K.pourcent(p) return (string.format("%.2f", p):gsub("%.", ",")) .. " %" end

return K
