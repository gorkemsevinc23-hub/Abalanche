-- Die Verleihung von Guidance auf der Waage im Tempel des Urteils (nur im Client). Zeiten und Körper: LichtPosen (LVerleihung)
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local CollectionService = game:GetService("CollectionService")
local Buehne = require(RS:WaitForChild("Buehne"))
local Klang = require(RS:WaitForChild("Klang"))
local H = require(RS:WaitForChild("SzenenHelfer"))
local G = require(RS:WaitForChild("Greifer"))
local B = require(RS:WaitForChild("GuidanceBild"))
local E = require(RS:WaitForChild("TwistedGross"))
local D = require(RS:WaitForChild("LichtDaten"))
local Posen = require(RS:WaitForChild("LichtPosen"))
local Mal = require(RS:WaitForChild("HautMal"))
local Tasten = require(RS:WaitForChild("SzenenTasten"))
local V3, CF, ANG, RGB, rad, sin, cos, noise, clamp, exp = Vector3.new, CFrame.new, CFrame.Angles, Color3.fromRGB, math.rad, math.sin, math.cos, math.noise, math.clamp, math.exp
local neu, tween, teil, stoss, staub = H.neu, H.tween, H.teil, H.stoss, H.staub
local GOLD, HELL, BILD, sanft = B.GOLD, B.HELL, B.BILD, G.sanft
local T, Z = D.T, Posen.verleihung
local ich = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SCHWARZ = RGB(10, 5, 16)
local L = {}
local function x(t, a, b) return clamp((t - a) / (b - a), 0, 1) end

function L.klon(vorlage) -- eigene Figur, nur auf diesem Bildschirm
	local alt = vorlage.Archivable
	vorlage.Archivable = true
	local m = vorlage:Clone()
	vorlage.Archivable = alt
	for _, p in m:GetDescendants() do
		if p:IsA("LuaSourceContainer") or p:IsA("ProximityPrompt") or p:IsA("ForceField") then p:Destroy() elseif p:IsA("BasePart") then p.CanCollide, p.CanQuery, p.CanTouch, p.LocalTransparencyModifier = false, false, false, 0 end
	end
	for _, n in { "Aktion", "Gangart" } do m:SetAttribute(n, "") end
	m:SetAttribute("Statist", true)
	m:SetAttribute("Gehtempo", 0)
	m.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	m.HumanoidRootPart.Anchored = true
	m.Parent = workspace
	CollectionService:AddTag(m, "Kaempfer")
	return m
end
-- goldener Geist: da 0..1
function L.geist(m)
	local teile = {}
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 0.95 then
			local h = p.Color.R * 0.3 + p.Color.G * 0.6 + p.Color.B * 0.1
			p.Color, p.Material, p.CastShadow = RGB(140, 78, 12):Lerp(RGB(255, 206, 110), h), Enum.Material.SmoothPlastic, false
			table.insert(teile, p)
			if p:IsA("MeshPart") then p.TextureID = "" end
		elseif p:IsA("Shirt") or p:IsA("Pants") or p:IsA("SurfaceAppearance") then p:Destroy()
		elseif p:IsA("Decal") then p.Color3 = RGB(90, 46, 4) table.insert(teile, p) end
	end
	local licht = neu("PointLight", m.UpperTorso, { Color = RGB(255, 206, 120), Range = 14, Brightness = 0 })
	local rand = neu("Highlight", m, { FillColor = RGB(255, 190, 70), OutlineColor = RGB(255, 236, 180), FillTransparency = 1, OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.Occluded })
	local glanz, b = B.fleck(m.UpperTorso, BILD.schein, 9, GOLD, 0.8)
	b.ImageTransparency = 1
	local e = neu("ParticleEmitter", m.UpperTorso, { Texture = BILD.schein, Color = ColorSequence.new(HELL, GOLD), LightEmission = 1, LightInfluence = 0, Size = NumberSequence.new(0.22, 0), Lifetime = NumberRange.new(1, 2.4), Speed = NumberRange.new(0.6, 2.4), Acceleration = V3(0, 2, 0), SpreadAngle = Vector2.new(180, 180), Rate = 0 })
	return function(da)
		rand.FillTransparency, rand.OutlineTransparency = 1 - da * 0.12, 1 - da * 0.85
		local f = 0.26 + noise(os.clock() * 1.6, 3) * 0.12
		for _, p in teile do p.Transparency = 1 - da * (1 - f) end
		licht.Brightness, b.ImageTransparency, e.Rate = da * 0.7, 1 - da * 0.3, da * 40
	end
end
-- Schatten: da 0..1 dunkel, gold 0..1 verwandelt er sich in Licht
function L.schatten(m)
	local teile = {}
	for _, p in m:GetDescendants() do if p:IsA("BasePart") and p.Transparency < 0.95 then p.CastShadow = false table.insert(teile, { p = p, f = p.Color, t = p.Transparency }) end end
	local rauch = neu("ParticleEmitter", m.UpperTorso, { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(SCHWARZ), Size = NumberSequence.new(0.8, 2.4), Transparency = NumberSequence.new(0.6, 1), Lifetime = NumberRange.new(0.8, 1.6), Speed = NumberRange.new(0.5, 2), Acceleration = V3(0, 1.4, 0), SpreadAngle = Vector2.new(180, 180), Rate = 0 })
	return function(da, gold)
		for _, e in teile do
			e.p.Transparency = 1 - da
			e.p.Color = e.f:Lerp(RGB(255, 214, 130), gold)
			if gold > 0.5 and e.p.Material ~= Enum.Material.Neon then e.p.Material = Enum.Material.Neon end
		end
		rauch.Rate = da * (1 - gold) * 14
	end
end

-- Geflüster schwebt als blasse Schrift über der Figur
function L.fluestern(m, text, dauer, farbe)
	local K = m:FindFirstChild("Head")
	if not K then return end
	local g = neu("BillboardGui", ich.PlayerGui, { Adornee = K, Size = UDim2.fromOffset(360, 44), AlwaysOnTop = true, LightInfluence = 0, StudsOffsetWorldSpace = V3(0, 1.7, 0), ResetOnSpawn = false })
	local l = neu("TextLabel", g, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.Antique, TextSize = 27, Text = text, TextColor3 = farbe or RGB(226, 220, 236), TextTransparency = 1, TextStrokeColor3 = SCHWARZ, TextStrokeTransparency = 1 })
	tween(l, 0.35, { TextTransparency = 0.05, TextStrokeTransparency = 0.3 })
	tween(g, dauer + 0.8, { StudsOffsetWorldSpace = V3(0, 2.8, 0) }, Enum.EasingStyle.Linear)
	Klang.sprich(text, 0.62 + math.random() * 0.5, K, 0.9, 0.05)
	task.delay(dauer, tween, l, 0.7, { TextTransparency = 1, TextStrokeTransparency = 1 })
	Debris:AddItem(g, dauer + 0.8)
end
local STIMMEN = { { "Warum ich?", "Du hast nicht einmal gezögert.", "Ich hatte Angst.", "Weißt du noch, wie ich hieß?", "Mörder.", "Ich wollte nur nach Hause." }, { "Jeder fällt irgendwann.", "Wie viele werden es sein?", "Wir warten auf dich.", "Auch du wirst töten.", "Deine Hände bleiben nicht sauber.", "Wer richtet dich?" } }

function L.spiele(c, start)
	local root = c:WaitForChild("HumanoidRootPart")
	local kopfT, brust = c:WaitForChild("Head"), c:WaitForChild("UpperTorso")
	local tempel = workspace.Welt:WaitForChild("Lichttempel")
	local balken, panL, panR = tempel:WaitForChild("Balken"), tempel:WaitForChild("SchaleL"), tempel:WaitForChild("SchaleR")
	local b0, l0, r0 = T * CF(0, 27.7, 50), T * CF(-D.schale, 27.7, 50), T * CF(D.schale, 27.7, 50)
	local blick, quer, HOCH = T.LookVector, T.RightVector, Vector3.yAxis
	local r = Random.new(11)
	local figuren = RS:WaitForChild("LichtFiguren")
	local halter = neu("Folder", cam, { Name = "Verleihung" })
	B.filter()
	local landung = T * V3(0, D.boden, 6)
	local pfanne = T * V3(-D.schale, 7.75, 50)
	local kraft, gestemmt = 0, 0

	---------------------------------------------------------------- Waage: Winkel in Grad, positiv sinkt die dunkle Schale
	local function winkel(t)
		if t < Z.still then return -3.2 * G.federnd(x(t, 0, 1.4)) end
		if t < Z.los then return -3.2 + 1.2 * x(t, Z.reisst, Z.los) + sin(t * 9) * 0.35 * x(t, Z.reisst, Z.los) end
		local fall = x(t, Z.kippt - 0.5, Z.kippt + 0.9)
		local w = -2 + 16 * fall * fall
		if t > Z.kippt + 0.9 then w += sin((t - Z.kippt - 0.9) * 13) * 1.6 * exp(-(t - Z.kippt - 0.9) * 2.4) + 1.2 * x(t, 11, Z.tief) end
		if t > Z.hand then w = w * (1 - sanft(x(t, Z.hand, Z.gleich))) + sin((t - Z.hand) * 5) * 2 * exp(-(t - Z.hand) * 1.4) end
		if t > Z.bruch then w = -9 * (1 - exp(-(t - Z.bruch) * 9)) * exp(-(t - Z.bruch) * 0.35) + sin((t - Z.bruch) * 11) * 2 * exp(-(t - Z.bruch) * 1.5) end
		return w
	end
	local function hub(t) return D.schale * sin(rad(winkel(t))) end -- die Schale des Spielers steigt, wenn die andere sinkt
	local function stand(t) -- wo seine Füße sind
		local s = sanft(x(t, Z.annehmen + 0.5, Z.frei + 1.4))
		return (pfanne + V3(0, hub(t), 0)):Lerp(landung, s) + V3(0, Posen.hoehe(t), 0)
	end
	local function kugelOrt(t) return T * V3(D.schale, 10.4 - hub(t), 50) end

	---------------------------------------------------------------- Figuren
	local seigen = L.klon(figuren:WaitForChild("Seigen"))
	seigen.Name = "GeistSeigen"
	seigen:SetAttribute("Stimme", 0.72)
	local geist = L.geist(seigen)
	geist(0)
	local schatten = {}
	local plan = { { -21, 38 }, { -15, 33 }, { -8, 30 }, { -1, 29 }, { 6, 31 }, { 12, 34 }, { 20, 40 }, { -25, 47 }, { -4, 36 }, { -12, 39.5 } }
	for i, e in plan do
		local m = L.klon(figuren:WaitForChild("Schatten" .. (i - 1) % 5 + 1))
		m.Name = "Schatten"
		local ort = B.boden(T * V3(e[1], 8, e[2]))
		local s = { m = m, setze = L.schatten(m), ort = ort, blick = ((pfanne - ort) * V3(1, 0, 1)).Unit, ab = 10.6 + i * 0.28, ph = i * 1.7 }
		s.setze(0, 0)
		task.delay(i * 0.13, function() if m.Parent then m:SetAttribute("AktionStart", workspace:GetServerTimeNow()) m:SetAttribute("Aktion", "LKlage") end end)
		schatten[i] = s
	end
	-- die dunkle Kugel und der Rauch, der aus der Brust gerissen wird
	local kugel = teil({ Shape = Enum.PartType.Ball, Material = Enum.Material.SmoothPlastic, Color = SCHWARZ, Size = V3(0.1, 0.1, 0.1) })
	local huelle = teil({ Shape = Enum.PartType.Ball, Material = Enum.Material.ForceField, Color = RGB(120, 40, 190), Size = V3(0.1, 0.1, 0.1) })
	kugel.Parent, huelle.Parent = halter, halter
	local dunst = neu("ParticleEmitter", kugel, { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(SCHWARZ, RGB(60, 20, 90)), Size = NumberSequence.new(1.6, 4), Transparency = NumberSequence.new(0.35, 1), Lifetime = NumberRange.new(0.7, 1.5), Speed = NumberRange.new(1, 4), SpreadAngle = Vector2.new(180, 180), Rate = 0, RotSpeed = NumberRange.new(-60, 60) })
	local dunkelLicht = neu("PointLight", kugel, { Color = RGB(130, 50, 220), Range = 18, Brightness = 0 })
	local fetzen = {}
	for i = 1, 16 do
		local p = teil({ Shape = Enum.PartType.Ball, Material = Enum.Material.SmoothPlastic, Color = SCHWARZ, Size = V3(0.16, 0.16, 0.16), Transparency = 1 })
		p.Parent = halter
		local a, b = neu("Attachment", p, { Position = V3(0, 0.3, 0) }), neu("Attachment", p, { Position = V3(0, -0.3, 0) })
		local s = neu("Trail", p, { Attachment0 = a, Attachment1 = b, FaceCamera = true, Lifetime = 0.55, Color = ColorSequence.new(SCHWARZ, i % 4 == 0 and RGB(110, 30, 170) or SCHWARZ), Transparency = NumberSequence.new(0.1, 1), WidthScale = NumberSequence.new(1, 0.1), LightInfluence = 0, Enabled = false })
		local e = neu("ParticleEmitter", p, { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(SCHWARZ), Size = NumberSequence.new(0.7, 1.9), Transparency = NumberSequence.new(0.45, 1), Lifetime = NumberRange.new(0.3, 0.7), Speed = NumberRange.new(0, 1), Rate = 0 })
		fetzen[i] = { p = p, s = s, e = e, ph = i / 16, v = V3(r:NextNumber(-5, 5), r:NextNumber(1, 9), r:NextNumber(-7, 5)), t = 0.7 + r:NextNumber() * 0.5 }
	end
	-- goldene Ketten vom Himmel, nach ihnen greift er
	local ketten = {}
	for i = 1, 6 do
		local w = i / 6 * 6.283
		ketten[i] = { g = B.glieder(halter, 52, 0.56), w = w, ab = Z.frei + 0.5 + i * 0.1 }
	end
	local spalt, saeule, saeule2 = B.spalt(halter, T * V3(0, D.boden, 20), blick, r), B.saeule(halter, pfanne, blick), B.saeule(halter, landung, blick)
	local siegel, schein, augen, leib = B.himmelsiegel(halter, landung), B.schein(halter), B.augen(c), B.leib(c)
	local risse = B.risse(halter, landung, r)
	local schollen = E.schollen(halter, landung, r, { { 6, 9, 1.9 }, { 12, 13, 1.7 }, { 21, 18, 1.5 } }, 36)
	local truemmer = E.schollen(halter, T * V3(D.schale, 4.75, 50), r, { { 5.6, 11, 1.6 } }, 14)
	local farbe = neu("ColorCorrectionEffect", cam, {})
	local bluete = neu("BloomEffect", cam, { Intensity = 0.15, Size = 26, Threshold = 2.4 })
	local tiefe = neu("DepthOfFieldEffect", cam, { FarIntensity = 0, NearIntensity = 0, FocusDistance = 6, InFocusRadius = 10 })
	local vorn = teil({ Transparency = 1 })
	vorn.Parent = halter
	local licht = neu("PointLight", vorn, { Color = RGB(255, 224, 176), Range = 26, Brightness = 0 })
	local box = teil({ Transparency = 1, CFrame = CF(pfanne + V3(0, 3, 0)) })
	box.Parent = halter
	local song = neu("Sound", halter, { Name = "Song", SoundId = "rbxassetid://" .. Klang.Musik.Guidance, Volume = 0 })
	local bass = neu("EqualizerSoundEffect", song, { LowGain = 2, MidGain = 0, HighGain = 0 })
	local function lied() local s = workspace:GetServerTimeNow() - start - (Z.bruch - 14.5) if s >= 0 and math.abs(song.TimePosition - s) > 0.05 then song.TimePosition = s end end
	song.Loaded:Connect(function() if song.IsPlaying then lied() end end)

	---------------------------------------------------------------- Bildschirm
	local schirm = neu("ScreenGui", ich.PlayerGui, { Name = "VerleihungSchirm", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 896 })
	local weiss = neu("Frame", schirm, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(255, 246, 224), BackgroundTransparency = 1, BorderSizePixel = 0 })
	local function blende(klar, dauer) weiss.BackgroundTransparency = klar tween(weiss, dauer, { BackgroundTransparency = 1 }) end
	local mass = math.min(1.25, cam.ViewportSize.Y / 720)
	local zeile = neu("TextLabel", schirm, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.82), Size = UDim2.fromScale(0.9, 0.12), BackgroundTransparency = 1, Font = Enum.Font.Antique, TextColor3 = HELL, TextTransparency = 1, TextStrokeColor3 = RGB(50, 26, 0), TextStrokeTransparency = 1, ZIndex = 3 })
	local nrZ = 0
	local function sagt(wer, text, dauer, hoehe, gross, laut)
		nrZ += 1
		local n = nrZ
		zeile.Text, zeile.TextSize = text, (gross and 52 or 34) * mass
		zeile.TextTransparency, zeile.TextStrokeTransparency = 1, 1
		tween(zeile, 0.4, { TextTransparency = 0, TextStrokeTransparency = 0.35 })
		task.delay(dauer, function() if n == nrZ and zeile.Parent then tween(zeile, 0.5, { TextTransparency = 1, TextStrokeTransparency = 1 }) end end)
		if wer then Klang.sprich(text, hoehe, wer, laut or 1, 0.07) end
	end
	local zeichen = neu("TextLabel", schirm, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, Text = "裁", TextSize = 100, TextColor3 = GOLD, TextTransparency = 1, ZIndex = 1 })
	local zeichenG = neu("UIScale", zeichen, { Scale = 7 })
	local titel = neu("TextLabel", schirm, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.68), Size = UDim2.fromScale(1, 0.3), BackgroundTransparency = 1, Font = Enum.Font.Bangers, Text = "GUIDANCE", TextSize = 100, TextColor3 = Color3.new(1, 1, 1), TextTransparency = 1, TextStrokeColor3 = RGB(190, 116, 10), TextStrokeTransparency = 1, ZIndex = 4 })
	local titelG = neu("UIScale", titel, { Scale = 1 })
	local unter = neu("TextLabel", schirm, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.79), Size = UDim2.fromScale(1, 0.06), BackgroundTransparency = 1, Font = Enum.Font.Antique, Text = "Du trägst das Urteil.", TextSize = 30 * mass, TextColor3 = HELL, TextTransparency = 1, TextStrokeColor3 = RGB(50, 26, 0), TextStrokeTransparency = 1, ZIndex = 4 })
	local stimmen = STIMMEN[(ich:GetAttribute("Getoetet") or 0) > 0 and 1 or 2]
	local function ton(...) Klang.ton(...) end
	local function wackeln(k) Buehne.beben(k) end
	local function ruf(i) return function() local s = schatten[({ 9, 3, 10, 5, 2, 4 })[i]] L.fluestern(s.m, stimmen[i], 1.7) end end
	local function saeulenAuf(hoch) for i = 0, 9 do local w = (i + 0.5) / 10 * 6.283 task.delay(i * 0.05, B.saeulenstoss, T * V3(cos(w) * 34, D.boden, sin(w) * 34), hoch, 5) end end
	local griff = false

	local function schluss()
		B.gnade[halter] = nil
		E.stille(false, 1)
		balken:PivotTo(b0) panL:PivotTo(l0) panR:PivotTo(r0)
		seigen:Destroy()
		for _, s in schatten do s.m:Destroy() end
		augen.weg() leib.weg()
		Tasten.weg()
		tween(song, 5, { Volume = 0 })
		song.Parent = game:GetService("SoundService")
		Debris:AddItem(song, 5.2)
		halter:Destroy() farbe:Destroy() bluete:Destroy() tiefe:Destroy()
		tween(titel, 0.5, { TextTransparency = 1, TextStrokeTransparency = 1 })
		Debris:AddItem(schirm, 0.6)
		c:SetAttribute("MalSzene", nil)
	end

	---------------------------------------------------------------- Kamera
	local function kopf() return kopfT.Position end
	local function p(a, b, d) return T * V3(a, b, d) end
	local kamera = {
		{ 0, function(t) local s = sanft(x(t, 0, Z.still)) return p(3 - s * 2, 7 + s * 2, 8 + s * 8), p(-2, 14, 50), 62 end },
		{ Z.still, function(t) local s = sanft(x(t, Z.still, Z.reisst)) return kopf() + blick * (7 - s * 2) + quer * (3 - s), kopf() - V3(0, 0.6, 0), 50 end },
		{ Z.reisst, function(t) local s = x(t, Z.reisst, 6) return kopf() + blick * (5.6 - s) - quer * 1.8 - V3(0, 2.2, 0), brust.Position + V3(0, 0.6, 0), 58 - s * 4 end },
		{ 6, function(t) local s = x(t, 6, 7.4) return p(18 - s * 2, 13.4, 56 - s), p(-6 + s * 2, 10.4, 50), 58 end },
		{ 7.4, function(t) local s = x(t, 7.4, Z.los + 0.5) return kopf() + blick * (9 + s * 2) + quer * 3 - V3(0, 2, 0), kopf(), 66 end },
		{ Z.los + 0.5, function(t) local s = x(t, Z.los + 0.5, Z.kippt + 0.1) return p(9 + s, 9.4, 41), kugelOrt(t), 50 - s * 6 end },
		{ Z.kippt + 0.1, function(t) local s = x(t, Z.kippt + 0.1, 11.3) return p(1.5 - s, 5.4, 27.5 - s), p(0.5, 14, 50), 84 end },
		{ 11.3, function(t) local s = sanft(x(t, 11.3, 13.6)) return kopf() - blick * (5.4 - s) + quer * (2.4 + s) + V3(0, 1.9, 0), p(-6, 5, 33), 64 end },
		{ 13.6, function(t) local s = x(t, 13.6, 15.4) local w = rad(-50 + s * 70) return kopf() + (blick * cos(w) + quer * sin(w)) * (5.4 - s * 1.2) + V3(0, 0.3, 0), kopf() - V3(0, 0.4, 0), 52 - s * 8 end },
		{ 15.4, function(t) local s = x(t, 15.4, Z.seigen) return p(-9.5, 5.6, 37 + s * 1.5), kopf() + V3(0, 0.5, 0), 56 end },
		{ Z.seigen, function(t) local s = sanft(x(t, Z.seigen, Z.hand)) return p(-2.4 - s * 1.2, 12.6 + hub(t), 45.4 + s * 0.8), p(-13, 11.9 + hub(t), 48), 60 - s * 5 end },
		{ Z.hand, function(t) local s = sanft(x(t, Z.hand, Z.gleich)) return brust.Position + quer * (3.6 - s * 0.4) + blick * (2.2 + s * 0.6) + V3(0, 0.9, 0), brust.Position + blick * 0.9 + V3(0, 0.5, 0), 52 end },
		{ Z.gleich, function(t) local s = sanft(x(t, Z.gleich, Z.stille)) return kopf() - blick * 2.4 - quer * (1.9 - s * 0.3) + V3(0, 0.9, 0), seigen.Head.Position, 46 - s * 5 end },
		{ Z.stille, function(t) local s = sanft(x(t, Z.stille, Z.bruch)) return kopf() + blick * (4.6 - s * 1.7) + quer * 0.4 - V3(0, 0.3, 0), kopf(), 42 - s * 6 end },
		{ Z.bruch - 0.06, function(t) local s = x(t, Z.bruch, 27.2) return p(5 - s, 3.2, 14 + s * 3), p(-8, 23 - s * 7, 50), 88 - s * 12 end },
		{ 27.2, function(t) local s = x(t, 27.2, 28.5) return kopf() + blick * (4.6 - s * 0.6) + quer * 1.4 - V3(0, 0.35, 0), kopf() - V3(0, 0.2, 0), 56 end },
		{ 28.5, function(t) local s = x(t, 28.5, Z.annehmen + 0.3) return kopf() + quer * (6 - s) + blick * 2 + V3(0, 0.2, 0), kopf() - V3(0, 0.6, 0), 56 - s * 6 end },
		{ Z.annehmen + 0.3, function(t) local s = sanft(x(t, Z.annehmen, Z.brennt)) return kopf() + V3(0, 9 - s * 2, 0) + blick * 4.5, kopf() - V3(0, 1, 0), 56 end },
		{ Z.brennt, function(t) local s = sanft(x(t, Z.brennt, Z.blick - 0.1)) return kopf() - quer * (2.7 - s * 0.4) + blick * (2.3 - s * 0.5) + V3(0, 1.5, 0), kopf() - quer * 0.35 - V3(0, 0.3, 0), 40 - s * 8 end },
		{ Z.blick - 0.1, function(t) local s = sanft(x(t, Z.blick - 0.1, Z.frei)) return kopf() + blick * (3 - s * 0.7) + quer * 0.25, kopf() + V3(0, 0.05, 0), 42 - s * 6 end },
		{ Z.frei, function(t) local s = x(t, Z.frei, Z.ketten) return p(8, 4, 8 - s * 3), stand(t) + V3(0, 2 - s, 0), 72 end },
		{ Z.ketten, function(t) local s = x(t, Z.ketten, 37.4) local w = rad(-70 + s * 95) return stand(t) + (blick * cos(w) + quer * sin(w)) * (13 - s * 3) + V3(0, 1 + s, 0), stand(t) + V3(0, 4, 0), 66 end },
		{ 37.4, function(t) local s = x(t, 37.4, 38.6) return stand(t) + blick * (6.5 - s) - quer * 1.5 + V3(0, 1.2, 0), stand(t) + V3(0, 5.6 + s, 0), 60 end },
		{ 38.6, function(t) local s = x(t, 38.6, Z.sturz) return p(6, 2.6, -14), stand(t) + V3(0, 3, 0), 70 - s * 8 end },
		{ Z.sturz, function(t) return p(6, 2.6, -14 + x(t, Z.sturz, 41.2) * 2), stand(t) + V3(0, 2.4, 0), 76 end },
		{ Z.name - 0.1, function(t) local s = sanft(x(t, Z.name - 0.1, Z.ende)) local w = rad(24 - s * 40) return landung + (blick * cos(w) + quer * sin(w)) * (8 + s * 3.4) + V3(0, 1.5 + s * 1.2, 0), landung + V3(0, 3.6 + s * 1, 0), 58 end },
	}
	---------------------------------------------------------------- Ablauf
	c:SetAttribute("MalSzene", true)
	local schlaege = {}
	for i = 0, 7 do table.insert(schlaege, { Z.bruch + 0.66 * (i + 1), function() bluete.Intensity = 1 tween(bluete, 0.5, { Intensity = 0.4 }) end }) end
	local ablauf = {
		{ 0, function() Klang.musikAus(1) E.stille(true, 1.2) B.gnade[halter] = 0.2 ton("KetteRasseln", 0.7, 0.7, box, 1.6) tween(farbe, 1.5, { Brightness = -0.07, Saturation = -0.25, Contrast = 0.12, TintColor = RGB(236, 230, 226) }) end },
		{ 0.5, function() ton("MetallSpannt", 1.1, 0.6, box, 2) end },
		{ 2.4, function() ton("Herz", 1.3, 0.8, kopfT, 1) end }, { 3.5, function() ton("Herz", 1.5, 0.85, kopfT, 1) end },
		{ Z.reisst, function() E.stille(false, 1.5) Klang.musik("Flueche", 0.5, 2) ton("Haeuten2", 1.4, 0.5, brust, 2.4) ton("Sog", 1.4, 0.6, box, 4) ton("Keuchen", 1.4, 0.8, kopfT, 1.4) wackeln(0.5) for _, f in fetzen do f.s.Enabled, f.e.Rate = true, 26 end tween(farbe, 0.6, { Brightness = -0.17, Saturation = -0.6, Contrast = 0.3, TintColor = RGB(188, 170, 222) }) B.gnade[halter] = nil end },
		{ 5.6, function() ton("Haeuten", 1.2, 0.6, brust, 2) wackeln(0.35) end },
		{ 6.3, function() Klang.sprich("Aaaah!", 0.85, kopfT, 1.2, 0.12) ton("Knurren", 1.3, 0.5, box, 2.5) wackeln(0.6) end },
		{ Z.los, function() ton("Stoffriss", 1.6, 0.6, brust, 1.2) ton("Wucht", 2, 0.5, box, 3) ton("Bruellen", 1.4, 0.5, kugel, 3) Klang.sprich("AAAAAAH!", 0.8, kopfT, 1.5, 0.13) stoss(brust.Position, blick, SCHWARZ, 60, 34, 6, 1.6, 60) wackeln(1) for _, f in fetzen do f.s.Enabled, f.e.Rate = false, 0 end end },
		{ Z.kippt - 0.4, function() ton("MetallSpannt", 1.8, 0.5, kugel, 2) ton("KetteZug", 1.6, 0.6, kugel, 1.6) end },
		{ Z.kippt + 0.9, function() -- die Schale schlägt durch den Stein
			ton("Wucht", 2.4, 0.4, kugel, 4) ton("FelsRiss", 1.8, 0.6, kugel, 3) ton("KetteSchlag", 1.8, 0.6, kugel, 2) ton("Truemmer", 1.3, 0.8, kugel, 4)
			wackeln(1.3)
			for i = 1, 12 do local w = i / 12 * 6.28 staub(T * V3(D.schale + cos(w) * 5, 5, 50 + sin(w) * 5), 5, 6, 26) end
		end },
		{ 11, function() song:Play() lied() tween(song, 5, { Volume = 0.34 }) Klang.musikAus(5) end },
		{ 11.4, ruf(1) }, { 12.4, ruf(2) }, { 13.3, ruf(3) }, { 14.1, ruf(4) }, { 14.8, ruf(5) }, { 15.5, ruf(6) },
		{ 12, function() ton("Gemurmel", 1.3, 0.55, box, 6) end },
		{ 15, function() ton("MetallSpannt", 1.6, 0.45, kugel, 2.4) wackeln(0.4) end },
		{ Z.tief, function() ton("Herz", 1.8, 0.7, kopfT, 1) end },
		{ Z.seigen, function() -- Licht zwischen den Schatten
			ton("Klingeln", 1.2, 0.7, box, 4) ton("Schimmer", 1.4, 0.8, box, 4) ton("Chor", 0.5, 1, box, 7)
			B.aufblitzen(T * V3(-13, 11, 46.6), BILD.stern, 14, 0.9, HELL, 5)
			B.ring(CF(T * V3(-13, 10.6, 46.6)) * T.Rotation, 16, 1)
			tween(farbe, 1.6, { Brightness = -0.15, Saturation = -0.25, Contrast = 0.24, TintColor = RGB(240, 214, 176) })
			B.gnade[halter] = 0.35
			local u = workspace:GetServerTimeNow()
			seigen:SetAttribute("AktionStart", u) seigen:SetAttribute("Aktion", "LGeist")
		end },
		{ Z.hand + 0.02, function() ton("Tiefschlag", 1.2, 0.7, box, 2) ton("Klingeln", 1.2, 0.55, box, 4) B.aufblitzen(brust.Position + blick * 0.8, BILD.stern, 9, 0.7, HELL, 6) B.ring(CF(brust.Position + blick * 0.7) * T.Rotation, 12, 0.7) stoss(brust.Position + blick, blick, GOLD, 40, 16, 4, 0.35, 90, 1) wackeln(0.4) end },
		{ Z.hand + 0.5, function() sagt(seigen.Head, "Dann trage du das Urteil.", 2.6, 0.7, true, 1.4) end },
		{ Z.gleich, function() ton("MetallSpannt", 1, 0.8, box, 1.6) ton("KetteRasseln", 0.9, 0.9, box, 1.4) end },
		{ Z.stille - 0.5, function() for i = 1, 40 do local q = seigen.UpperTorso.Position + V3(r:NextNumber(-1.4, 1.4), r:NextNumber(-3, 2.4), r:NextNumber(-0.8, 0.8)) stoss(q, V3(0, 1, 0), i % 2 == 0 and GOLD or HELL, 2, 7, -9, 0.3, 40, 1) end ton("Schimmer", 1, 1.2, box, 3) end },
		{ Z.stille, function() tween(song, 0.3, { Volume = 0 }) E.stille(true, 0.2) B.gnade[halter] = 0.1 tween(farbe, 0.5, { Brightness = -0.12, Saturation = -0.7, Contrast = 0.2, TintColor = RGB(226, 226, 234) }) tween(tiefe, 0.8, { FarIntensity = 0.6 }) end },
		{ Z.stille + 0.7, function() ton("Herz", 1.6, 0.8, kopfT, 1) end }, { Z.stille + 1.7, function() ton("Herz", 1.8, 0.75, kopfT, 1) end },
		{ Z.bruch - 0.5, function() ton("Sog", 1.6, 1.7, box, 1) end },
		{ Z.bruch, function() -- der Himmel bricht auf und das Licht schlägt ihn nieder
			E.stille(false, 0.05)
			tiefe.FarIntensity = 0
			lied() song.Volume = 1 bass.LowGain = 5
			B.gnade[halter] = 1
			B.blitz(1.6) blende(0, 0.9) bluete.Intensity = 3 tween(bluete, 1.6, { Intensity = 0.4 })
			B.standbild()
			ton("Schlag", 1.8, 0.7, box, 5) ton("FelsRiss", 2.2, 0.38, box, 5) ton("Wucht", 2.8, 0.36, box, 5) ton("Einschlag", 2, 0.45, box, 5) ton("Beben", 2, 0.8, box, 8) ton("Grollen", 2, 0.5, box, 6)
			wackeln(2.4)
			B.kuppel(pfanne + V3(0, 2, 0), 170, 1.1)
			for i = 0, 3 do task.delay(i * 0.09, B.bodenring, pfanne + V3(0, 0.4 + i, 0), 110 - i * 18, 1) end
			saeulenAuf(46)
			tween(farbe, 0.6, { Brightness = 0, Saturation = 0, Contrast = 0.18, TintColor = RGB(255, 238, 206) })
		end },
		{ Z.bruch + 0.5, function() Klang.sprich("Nngh!", 0.85, kopfT, 1.5, 0.1) Tasten.stemmen("leer", "Stemm dich gegen das Licht!", Z.annehmen - Z.bruch - 0.6, function(k) kraft = k end) end },
		{ 27.2, function() ton("Beben", 1.4, 1.1, box, 3) ton("Keuchen", 1.5, 0.75, kopfT, 1.5) end },
		{ 27.9, function() ton("Wucht", 1.8, 0.55, box, 2) wackeln(1.4) B.bodenring(pfanne + V3(0, 0.4, 0), 60, 0.7) blende(0.6, 0.4) end }, -- es drückt ihn wieder runter
		{ 28.6, function() Klang.sprich("Hrrraaah!", 0.8, kopfT, 1.6, 0.1) ton("MetallSpannt", 1.4, 0.7, box, 1.6) end },
		{ Z.annehmen - 0.05, function() kraft = 0 Tasten.weg() tween(song, 0.4, { Volume = 0.45 }) end },
		{ Z.annehmen + 0.3, function() sagt(kopfT, "... Ich nehme es an.", 1.4, 0.8, false, 1.2) ton("Schimmer", 1.4, 0.7, box, 4) ton("Chor", 0.7, 1.05, box, 12) end },
		{ Z.brennt + 0.2, function() -- es brennt sich in seinen Hals
			ton("Brutzeln", 1.8, 0.8, kopfT, 2.2) ton("Feuer", 1.2, 1.2, kopfT, 1.6) ton("Klingeln", 1, 1.3, kopfT, 2)
			Klang.sprich("Aaah...!", 0.86, kopfT, 1.2, 0.14)
			wackeln(0.5)
			B.aufblitzen(kopfT.Position - quer * 0.7 - V3(0, 0.3, 0), BILD.stern, 5, 0.6, HELL, 5)
			local f = neu("ParticleEmitter", kopfT, { Texture = BILD.schein, Color = ColorSequence.new(RGB(255, 246, 210), RGB(255, 140, 30)), LightEmission = 1, LightInfluence = 0, Size = NumberSequence.new(0.09, 0), Lifetime = NumberRange.new(0.3, 0.9), Speed = NumberRange.new(2, 6), SpreadAngle = Vector2.new(70, 70), EmissionDirection = Enum.NormalId.Left, Acceleration = V3(0, 4, 0), Rate = 90, Shape = Enum.ParticleEmitterShape.Box })
			local q = neu("ParticleEmitter", kopfT, { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(RGB(255, 226, 170)), LightEmission = 0.5, Size = NumberSequence.new(0.2, 0.9), Transparency = NumberSequence.new(0.7, 1), Lifetime = NumberRange.new(0.6, 1.2), Speed = NumberRange.new(0.6, 1.6), Acceleration = V3(0, 2, 0), EmissionDirection = Enum.NormalId.Left, Rate = 14 })
			task.delay(Z.blick - Z.brennt - 0.5, function() f.Enabled, q.Enabled = false, false end)
			Debris:AddItem(f, 4) Debris:AddItem(q, 4)
		end },
		{ Z.blick, function() ton("Klingeln", 1.4, 1.1, kopfT, 3) ton("Schlag", 0.9, 1.1, box, 3) for _, s in { -1, 1 } do B.aufblitzen((kopfT.CFrame * CF(s * 0.22, 0.08, -0.7)).Position, BILD.stern, 3.4, 0.7, HELL, 6) end tween(song, 1, { Volume = 0.8 }) end },
		{ Z.frei, function() -- die Schatten werden zu Licht
			ton("Schimmer", 1.4, 1, box, 4) ton("Klingeln", 1, 0.8, box, 4)
			for i, s in schatten do task.delay(i * 0.06, function() if not s.m.Parent then return end s.frei = os.clock() s.m:SetAttribute("AktionStart", workspace:GetServerTimeNow()) s.m:SetAttribute("Aktion", "LFrei") B.saeulenstoss(s.ort, 26, 3) end) end
		end },
		{ Z.frei + 0.5, function() L.fluestern(schatten[4].m, "Danke.", 1.8, GOLD) ton("KetteRasseln", 1.4, 0.8, box, 2) ton("KetteZug", 1.4, 0.7, box, 2) end },
		{ Z.ketten, function() griff = true ton("KetteSchlag", 2, 0.7, box, 2) ton("Wucht", 1.6, 0.6, box, 2) B.aufblitzen(c.RightHand.Position, BILD.stern, 12, 0.6, HELL, 5) wackeln(0.8) B.blitz(0.5) end },
		{ 37.4, function() B.blitz(0.7) saeulenAuf(30) ton("Grollen", 1.6, 0.5, box, 3) ton("MetallSpannt", 1.4, 0.8, box, 2) end },
		{ 38.4, function() B.blitz(1) ton("Einschlag", 1.6, 0.6, box, 3) ton("Klingeln", 1.2, 0.7, box, 3) B.ring(CF(stand(38.4) + V3(0, 7, 0)) * ANG(rad(90), 0, 0), 60, 0.8) wackeln(0.9) end },
		{ Z.sturz, function() ton("Sausen", 2, 0.6, root, 1) ton("Sog", 1.4, 2, box, 0.7) end },
		{ Z.landung, function()
			lied() song.Volume = 1.05
			B.blitz(1.6) blende(0.05, 0.7) bluete.Intensity = 3 tween(bluete, 1.5, { Intensity = 0.4 })
			B.standbild()
			ton("Schlag", 1.8, 0.75, box, 5) ton("Wucht", 2.8, 0.4, box, 5) ton("Einschlag", 2.2, 0.42, box, 5) ton("Beben", 2, 0.9, box, 6) ton("FelsRiss", 1.8, 0.5, box, 4)
			wackeln(2.8)
			B.kuppel(landung + V3(0, 2, 0), 220, 1.2)
			B.saeulenring(landung, 30, 5)
			task.delay(0.35, saeulenAuf, 80)
			B.aufblitzen(landung + V3(0, 2, 0), BILD.stern, 70, 0.7, HELL, 6)
			for i = 0, 4 do task.delay(i * 0.08, B.bodenring, landung + V3(0, 0.4 + i, 0), 140 - i * 20, 1.1) end
			for i = 1, 18 do local w = i / 18 * 6.283 staub(landung + V3(cos(w) * 5, 0.6, sin(w) * 5), 6, 9, 54) end
			for i = 1, 6 do task.delay(0.3 + i * 0.14, function() local w = i * 1.05 B.goldblitz(landung + V3(cos(w), 0, sin(w)) * (24 + i * 2), 1.1) end) end
		end },
		{ Z.name, function()
			ton("Schlag", 1.4, 0.9, box, 4) wackeln(0.7)
			titelG.Scale = 4 * mass
			tween(titelG, 0.28, { Scale = 1.9 * mass }, Enum.EasingStyle.Back)
			tween(titel, 0.2, { TextTransparency = 0, TextStrokeTransparency = 0 })
			zeichenG.Scale, zeichen.TextTransparency = 6.4 * mass, 0.5
			tween(zeichenG, 5, { Scale = 5 * mass }, Enum.EasingStyle.Quint)
			tween(zeichen, 5, { TextTransparency = 0.84 }, Enum.EasingStyle.Quint)
			task.delay(0.8, function() if unter.Parent then tween(unter, 0.8, { TextTransparency = 0, TextStrokeTransparency = 0.4 }) end end)
		end },
		{ Z.ende - 0.7, function() for _, l in { titel, unter, zeichen } do tween(l, 0.6, { TextTransparency = 1, TextStrokeTransparency = 1 }) end end },
	}
	for _, e in schlaege do table.insert(ablauf, e) end

	Buehne.spiele(start, c, {
		dauer = Z.ende, blenden = { { 0, 0.5, 1, 0 }, { Z.ende - 0.45, Z.ende - 0.05, 0, 1 } }, plan = ablauf, kamera = kamera, ende = schluss,
		bild = function(t)
			local uhr = os.clock()
			local w = rad(winkel(t))
			balken:PivotTo(b0 * ANG(0, 0, -w))
			panL:PivotTo(l0 + V3(0, D.schale * sin(w), 0)) panR:PivotTo(r0 - V3(0, D.schale * sin(w), 0))
			local fuss = stand(t)
			if t > Z.bruch and t < Z.annehmen then fuss += V3(0, noise(uhr * 24, 1) * 0.05 * (1 + kraft), 0) end
			Buehne.stelle(c, fuss, blick)
			local teile, lagen = {}, {}
			-- Seigen
			local da = sanft(x(t, Z.seigen, Z.seigen + 1.4)) * (1 - sanft(x(t, Z.stille - 0.6, Z.stille + 0.5)))
			Buehne.stelle(seigen, T * V3(-13, 7.95 + hub(t) + sin(uhr * 1.5) * 0.1 + 2.6 * sanft(x(t, Z.stille - 0.5, Z.bruch)), 46.75), -blick)
			geist(da)
			-- Schatten
			for i, s in schatten do
				local an = sanft(x(t, s.ab, s.ab + 1.2))
				local nah = 2.6 * x(t, s.ab, Z.tief)
				local zurueck = sanft(x(t, Z.seigen, Z.seigen + 1.6)) * 2.2
				local gold = s.frei and sanft((uhr - s.frei) / 0.8) or 0
				local hoch = s.frei and (uhr - s.frei) ^ 1.6 * 2.4 or 0
				local weg = s.frei and 1 - sanft((uhr - s.frei - 2.2) / 1.6) or 1
				Buehne.stelle(s.m, s.ort + s.blick * (nah - zurueck) + V3(sin(uhr * 0.8 + s.ph) * 0.12, hoch, 0), s.blick)
				s.setze(an * weg * (gold > 0 and 0.75 or 0.94), gold)
			end
			-- Kugel und Fetzen
			local ball = kugelOrt(t)
			local gross = t < Z.reisst + 0.4 and 0 or 3.9 * (0.75 * x(t, Z.reisst + 0.4, Z.los) + 0.25 * G.federnd(x(t, Z.los, Z.los + 0.7))) * (1 - 0.35 * sanft(x(t, Z.hand, Z.gleich))) * (t < Z.bruch and 1 or math.max(0, 1 - (t - Z.bruch) * 3))
			local g = math.max(0.05, gross * (1 + noise(uhr * 3, 5) * 0.12))
			kugel.Size, huelle.Size = V3(g, g, g), V3(g, g, g) * 1.2
			kugel.CFrame, huelle.CFrame = CF(ball), CF(ball) * ANG(uhr, uhr * 0.7, 0)
			kugel.Transparency, huelle.Transparency = gross > 0.05 and 0 or 1, gross > 0.05 and 0.1 or 1
			dunst.Rate, dunkelLicht.Brightness = gross > 0.3 and 26 or 0, gross * 0.7
			if t > Z.reisst and t < Z.los + 0.6 then
				local b = brust.Position + blick * 0.6
				for _, f in fetzen do
					local u = ((t - Z.reisst) * f.t + f.ph) % 1
					local kurve = G.bezier(b, b + blick * 4 + f.v * 0.7, ball + f.v, ball)
					f.p.CFrame = CFrame.lookAt(kurve(u), kurve(math.min(1, u + 0.02)) + V3(0, 0.001, 0))
					f.s.Enabled = u > 0.04 and t < Z.los
					f.p.Transparency = 1
				end
			end
			-- Himmel und Licht
			local offen = t < Z.bruch and 0 or 0.4 * G.federnd(x(t, Z.bruch, Z.bruch + 0.35)) + 0.6 * sanft(x(t, Z.bruch, Z.bruch + 2))
			spalt.schritt(t, offen, t < Z.bruch and 0 or 1)
			local druck = t < Z.bruch and 0 or t < Z.annehmen and 0.75 + 0.8 * exp(-(t - Z.bruch) * 2) + kraft * 0.35 + 0.35 * exp(-math.max(0, t - 27.9) * 4) * (t > 27.9 and 1 or 0) or 0.75 * (1 - sanft(x(t, Z.annehmen, Z.frei)))
			saeule.schritt(druck, druck)
			local d2 = t < Z.frei and 0 or t < Z.landung and 0.35 * sanft(x(t, Z.frei, Z.ketten)) + 0.4 * x(t, Z.ketten, 38.6) or 1.5 * exp(-(t - Z.landung) * 1.2)
			saeule2.schritt(d2, d2)
			local puls = t > Z.bruch and exp(-((t - Z.bruch) % 0.66) * 4) or 0
			siegel.schritt(t < Z.frei and 0 or sanft(x(t, Z.frei, Z.ketten + 1)), puls, teile, lagen)
			risse.schritt(t < Z.landung and 0 or 24 * sanft(x(t, Z.landung, Z.landung + 0.5)), 0.85 + 0.15 * sin(t * 4), 0)
			if t > Z.landung then schollen.schritt(t - Z.landung, x(t, Z.ende - 0.4, Z.ende), teile, lagen) end
			if t > Z.kippt + 0.85 then truemmer.schritt(t - Z.kippt - 0.85, 0, teile, lagen) end
			-- Ketten: fallen vom Himmel, wickeln sich um seine Faust, zerspringen bei der Landung
			local hand = c:FindFirstChild("RightHand")
			for i, k in ketten do
				local u = x(t, k.ab, k.ab + 1.1)
				if u <= 0 or t > Z.landung or not hand then if not k.weg then for _, gl in k.g do table.insert(teile, gl) table.insert(lagen, CF(0, -900, 0)) end k.weg = t > Z.landung or nil end continue end
				local oben = fuss + V3(cos(k.w) * 26, 46, sin(k.w) * 26)
				local unten = griff and hand.Position or fuss + V3(cos(k.w + t) * 5, 4 + sin(t * 2 + i) * 2, sin(k.w + t) * 5)
				k.unten = k.unten and k.unten:Lerp(unten, 0.16) or unten
				local lose = griff and 1 - sanft(x(t, Z.ketten, Z.ketten + 0.8)) or 1
				B.lege(k.g, G.bezier(oben, oben - V3(0, 14, 0), k.unten + V3(cos(k.w) * 7 * lose, 9, sin(k.w) * 7 * lose), k.unten), u, teile, lagen)
			end
			-- Tätowierung und Augen
			local brand = x(t, Z.brennt + 0.1, Z.brennt + 1.5)
			Mal.hals(c, brand, t < Z.blick and 1 or 0.45 + 0.35 * puls)
			augen.schritt(t < Z.blick and 0 or t < Z.landung and sanft(x(t, Z.blick, Z.blick + 0.25)) or 0.8)
			leib.setze(t < Z.annehmen and 0 or t < Z.landung and 0.16 * sin(x(t, Z.annehmen, Z.landung) * math.pi) + 0.5 * exp(-math.abs(t - Z.brennt - 0.3) * 3) or 0.6 * exp(-(t - Z.landung) * 1.8), t < Z.annehmen and 0 or 0.6)
			local rumpf = brust.Position
			schein.schritt(CFrame.lookAt(rumpf - blick * 2.4 + V3(0, 1, 0), rumpf + V3(0, 1, 0)), sanft(x(t, Z.frei, Z.frei + 1)) * (t < Z.sturz and 1 or t < Z.name and 0 or sanft(x(t, Z.name, Z.name + 0.6))), 10 + puls, teile, lagen)
			vorn.CFrame = CF(kopfT.Position + blick * 6 + V3(0, 2, 0))
			licht.Brightness = t < Z.seigen and 0.12 or t < Z.bruch and 0.2 or 1.1
			box.CFrame = CF(rumpf)
			G.bewege(teile, lagen)
		end,
	})
end
return L
