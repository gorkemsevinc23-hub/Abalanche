-- Bilder für Guidance: gespaltener Himmel, Lichtsäule, Risse, goldene Ketten, Heiligenschein, Waage, Abgrund (nur im Client)
-- Ablauf und Kamera: GuidanceClient. Eigene Texturen des Spiels, IDs unten; das Kettenglied liegt in ReplicatedStorage.GuidanceTeile
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Cfg = require(RS:WaitForChild("KampfConfig"))
local Klang = require(RS:WaitForChild("Klang"))
local H = require(RS:WaitForChild("SzenenHelfer"))
local G = require(RS:WaitForChild("Greifer"))
local Posen = require(RS:WaitForChild("GuidancePosen"))
local Wetter = require(RS:WaitForChild("Wetter")).jetzt
local GLIED = RS:WaitForChild("GuidanceTeile"):WaitForChild("Glied")
local neu, tween, teil = H.neu, H.tween, H.teil
local V3, CF, ANG, rad, sin, cos, noise, clamp = Vector3.new, CFrame.new, CFrame.Angles, math.rad, math.sin, math.cos, math.noise, math.clamp
local RGB, WEISS, NEON = Color3.fromRGB, Color3.new(1, 1, 1), Enum.Material.Neon
local WEG, sanft, FLACH = G.WEG, G.sanft, V3(1, 0, 1)
local cam = workspace.CurrentCamera
local Z = Posen.zeiten.Meile
local B = {}
B.GOLD, B.HELL, B.TIEF = RGB(255, 196, 84), RGB(255, 236, 188), RGB(196, 120, 24)
local GOLD, HELL, TIEF = B.GOLD, B.HELL, B.TIEF
B.BILD = { schein = 124845285273567, band = 134221763782185, ring = 93697594944162, faecher = 113639352662736, stern = 140232202176541, risse = 94271327451257, siegel = 140720377631015 }
for k, v in B.BILD do B.BILD[k] = "rbxassetid://" .. v end
local BILD = B.BILD
local function jetzt() return workspace:GetServerTimeNow() end
local function zahl(...) -- Folge aus { Zeit, Wert }
	local l = {}
	for _, e in { ... } do table.insert(l, NumberSequenceKeypoint.new(e[1], e[2])) end
	return NumberSequence.new(l)
end
local strahl = RaycastParams.new()
strahl.FilterType = Enum.RaycastFilterType.Exclude
function B.filter() local aus = CollectionService:GetTagged("Kaempfer") table.insert(aus, cam) strahl.FilterDescendantsInstances = aus end
local function boden(p) local hit = workspace:Raycast(p + V3(0, 9, 0), V3(0, -30, 0), strahl) return hit and hit.Position or p end
B.boden = boden

---------------------------------------------------------------- Himmel: 0 = normal, 1 = dunkel mit goldenem Licht. WeltClient und WetterClient mischen den Wert ein
local gnade = {}
B.gnade = gnade
local ist, blitz = 0, 0
function B.blitz(x) blitz = math.max(blitz, x) end
RunService.Heartbeat:Connect(function(dt)
	local soll = 0
	for _, v in gnade do soll = math.max(soll, v) end
	ist += (soll - ist) * (1 - math.exp(-dt * (soll > ist and 2 or 0.7)))
	if soll == 0 and ist < 0.004 then ist = 0 end
	blitz = math.max(0, blitz - dt * 2.6)
	Wetter.gnade, Wetter.gnadeBlitz = ist, blitz
end)

---------------------------------------------------------------- Bausteine
-- leuchtende Tafel in der Welt, das Licht der Umgebung ändert sie nicht
function B.tafel(eltern, groesse, cf, bild, farbe, hell)
	local p = teil({ Transparency = 1, Size = V3(groesse, groesse, 0.05), CFrame = cf })
	p.Parent = eltern
	local t = { p = p, bilder = {} }
	for _, seite in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local g = neu("SurfaceGui", p, { Face = seite, LightInfluence = 0, Brightness = hell or 2, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(512, 512), MaxDistance = 1200 })
		table.insert(t.bilder, neu("ImageLabel", g, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = bild, ImageColor3 = farbe or GOLD }))
	end
	function t.klar(x) for _, b in t.bilder do b.ImageTransparency = x end end
	function t.dreh(w) t.bilder[1].Rotation, t.bilder[2].Rotation = w, -w end
	return t
end
-- Lichtfleck, der immer zur Kamera schaut
function B.fleck(eltern, bild, groesse, farbe, hell, oben)
	local g = neu("BillboardGui", eltern, { Size = UDim2.fromScale(groesse, groesse), LightInfluence = 0, Brightness = hell or 2, AlwaysOnTop = oben or false, MaxDistance = 1500, ResetOnSpawn = false })
	local b = neu("ImageLabel", g, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = bild, ImageColor3 = farbe or HELL })
	return g, b
end
function B.aufblitzen(ort, bild, groesse, dauer, farbe, hell)
	local p = teil({ Transparency = 1, CFrame = CF(ort) })
	local g, b = B.fleck(p, bild, groesse * 0.35, farbe, hell or 4)
	tween(g, dauer, { Size = UDim2.fromScale(groesse, groesse) }, Enum.EasingStyle.Quint)
	tween(b, dauer, { ImageTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	Debris:AddItem(p, dauer + 0.05)
end
-- Strahl zwischen zwei Punkten mit weichen Rändern
function B.strahl(eltern, a, b, w0, w1, farbe, klar, hell)
	local p = teil({ Transparency = 1, CFrame = CF(a) })
	p.Parent = eltern
	local s = { p = p, a = neu("Attachment", p, {}), b = neu("Attachment", p, {}) }
	s.beam = neu("Beam", p, { Attachment0 = s.a, Attachment1 = s.b, Width0 = w0, Width1 = w1, FaceCamera = true, LightEmission = 1, LightInfluence = 0, Brightness = hell or 1.5, Texture = BILD.band, TextureMode = Enum.TextureMode.Stretch, TextureSpeed = 0, Segments = 1, Color = ColorSequence.new(farbe or GOLD), Transparency = type(klar) == "number" and NumberSequence.new(klar) or klar or NumberSequence.new(0) })
	function s.setze(x, y) s.a.WorldPosition, s.b.WorldPosition = x, y end
	function s.breit(x, y) s.beam.Width0, s.beam.Width1 = x, y end
	s.setze(a, b)
	return s
end
function B.ring(cf, groesse, dauer, farbe, hell) -- weiche Druckwelle
	local t = B.tafel(cam, groesse * 0.12, cf, BILD.ring, farbe or HELL, hell or 3)
	tween(t.p, dauer, { Size = V3(groesse, groesse, 0.05) }, Enum.EasingStyle.Quint)
	for _, b in t.bilder do tween(b, dauer, { ImageTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In) end
	Debris:AddItem(t.p, dauer)
end
local FLACHCF = ANG(rad(90), 0, 0)
function B.bodenring(ort, groesse, dauer, farbe, hell) B.ring(CF(ort) * FLACHCF, groesse, dauer, farbe, hell) end
-- harte Standbilder: erst Schattenriss vor Weiß, dann Gold
function B.standbild(kurz)
	local f = neu("ColorCorrectionEffect", cam, { Saturation = -1, Contrast = 4, Brightness = 0.35 })
	local n = kurz and 0.05 or 0.085
	task.delay(n, function() f.Saturation, f.Contrast, f.Brightness = -1, 3, -0.35 end)
	task.delay(n * 2, function() f.Saturation, f.Contrast, f.Brightness, f.TintColor = 0, 0.9, 0.1, RGB(255, 214, 140) end)
	task.delay(n * 3, tween, f, 0.4, { Saturation = 0, Contrast = 0, Brightness = 0, TintColor = WEISS })
	Debris:AddItem(f, 0.75)
end
function B.funken(eltern, groesse, bild, werte)
	local p = teil({ Transparency = 1, Size = groesse })
	p.Parent = eltern
	local e = { Texture = bild or BILD.schein, Color = ColorSequence.new(HELL, GOLD), LightEmission = 1, LightInfluence = 0, Rate = 0, Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, EmissionDirection = Enum.NormalId.Top }
	for k, v in werte do e[k] = v end
	return p, neu("ParticleEmitter", p, e)
end

---------------------------------------------------------------- Musik: der ruhige Anfang trägt die Ketten, der erste Drop kommt genau mit dem Bruch, der zweite mit der Landung
-- Stellen im Song in Sekunden, gemessen; ein Schlag dauert 0,66 s
local DROP, DROP2, SCHLUSS = 14.5, 28.9, 116
local LAUT = Cfg.MusikLautstaerke
function B.musik(ort, start)
	local p = teil({ Name = "GuidanceMusik", Transparency = 1, CFrame = CF(ort + V3(0, 5, 0)) })
	local s = neu("Sound", p, { Name = "Song", SoundId = "rbxassetid://" .. Klang.Musik.Guidance, Volume = 0, RollOffMode = Enum.RollOffMode.Linear, RollOffMinDistance = 90, RollOffMaxDistance = 280 })
	local eq = neu("EqualizerSoundEffect", s, { LowGain = 2, MidGain = 0, HighGain = 0, Priority = 1 })
	local o = { teil = p, s = s }
	local function ab() -- wo der Song gerade sein muss
		local t = jetzt() - start
		if t >= Z.landung then return DROP2 + (t - Z.landung) % (SCHLUSS - DROP2) end
		if t >= Z.chor - 0.1 then return DROP + t - Z.bruch end
		return math.max(0, t - Z.riss)
	end
	local function spiele()
		if not s.IsPlaying then s:Play() end
		if math.abs(s.TimePosition - ab()) > 0.04 then s.TimePosition = ab() end
		if not s.IsLoaded then task.spawn(function() s.Loaded:Wait() if s.Parent and s.IsPlaying then s.TimePosition = ab() end end) end
	end
	function o.anfang() spiele() tween(s, 0.8, { Volume = LAUT * 1.9 }) end
	function o.still() tween(s, 0.12, { Volume = 0 }) task.delay(0.2, function() if jetzt() - start < Z.chor - 0.2 then s:Pause() end end) end
	function o.auftakt() spiele() tween(s, 0.5, { Volume = LAUT * 1.8 }) end
	function o.los() spiele() s.Volume = LAUT * 1.5 eq.LowGain = 5 end
	function o.landung() spiele() s.Volume = LAUT * 1.5 end
	function o.leiser() tween(s, 2.5, { Volume = LAUT }) tween(eq, 2.5, { LowGain = 3 }) end
	local c c = RunService.Heartbeat:Connect(function()
		if not p.Parent then c:Disconnect() return end
		if s.TimePosition > SCHLUSS then s.TimePosition = DROP2 end
	end)
	function o.aus(dauer)
		if o.weg then return end
		o.weg = true
		tween(s, dauer or 3, { Volume = 0 })
		Debris:AddItem(p, (dauer or 3) + 0.2)
	end
	return o
end

---------------------------------------------------------------- Der Himmel spaltet sich
function B.spalt(halter, ort, blick, r)
	local quer = blick:Cross(Vector3.yAxis)
	local mitte = ort + V3(0, 235, 0) - blick * 95
	local n, punkte = 14, {}
	for i = 0, n do
		local x = i / n * 2 - 1
		punkte[i] = mitte + quer * x * 300 + V3(0, r:NextNumber(-13, 13) + (i % 2 == 0 and 8 or -8), r:NextNumber(-10, 10)) - blick * math.abs(x) * 40
	end
	local lagen, rays = {}, {}
	for i = 1, n do
		for k, e in { { TIEF, 5, 0.62, 1 }, { GOLD, 2.4, 0.25, 2 }, { WEISS, 0.9, 0, 4 } } do
			local s = B.strahl(halter, punkte[i - 1], punkte[i], 0, 0, e[1], e[3], e[4])
			s.beam.ZOffset = k
			table.insert(lagen, { s = s, dick = e[2], a = (i - 1) / n * 2 - 1, b = i / n * 2 - 1 })
		end
	end
	for i = 1, 11 do
		local x = (i - 6) / 5
		local von = punkte[math.floor((x + 1) / 2 * n * 0.76 + n * 0.12 + 0.5)]
		local w = i / 11 * 6.28 + r:NextNumber(-0.3, 0.3)
		local zu = ort + V3(cos(w), 0, sin(w)) * r:NextNumber(24, 74) - V3(0, 4, 0)
		local s = B.strahl(halter, von, zu, 5, r:NextNumber(16, 30), HELL, zahl({ 0, 0.72 }, { 0.5, 0.86 }, { 1, 1 }), 1.4)
		table.insert(rays, { s = s, von = von, zu = zu, ph = r:NextNumber(0, 9), breit = s.beam.Width1 })
		s.beam.Enabled = false
	end
	local kern = teil({ Transparency = 1, CFrame = CF(mitte) })
	kern.Parent = halter
	local g1, b1 = B.fleck(kern, BILD.faecher, 10, HELL, 3)
	local g2, b2 = B.fleck(kern, BILD.schein, 10, GOLD, 2)
	local o = {}
	-- offen = 0..1, licht = Stärke der Strahlen
	function o.schritt(t, offen, licht)
		local uhr = os.clock()
		for _, e in lagen do
			local function w(x) local da = clamp((offen * 1.25 - math.abs(x)) * 4, 0, 1) return da * (1 - math.abs(x) ^ 2.4) * e.dick * (4.2 * offen + 0.8) * (1 + noise(uhr * 3, x * 4) * 0.14) end
			e.s.breit(w(e.a), w(e.b))
		end
		for _, e in rays do
			local an = licht > 0.02
			if e.s.beam.Enabled ~= an then e.s.beam.Enabled = an end
			if an then
				e.s.beam.Brightness = 1.3 * licht * (0.75 + 0.35 * sin(uhr * 0.9 + e.ph))
				e.s.setze(e.von, e.zu + V3(sin(uhr * 0.35 + e.ph) * 9, 0, cos(uhr * 0.3 + e.ph) * 9))
			end
		end
		local gr = offen * 260
		g1.Size, g2.Size = UDim2.fromScale(gr * 1.7, gr * 1.7), UDim2.fromScale(gr * 1.3, gr)
		b1.Rotation = uhr * 3
		b1.ImageTransparency, b2.ImageTransparency = 1 - 0.75 * offen, 1 - 0.7 * offen
	end
	o.mitte = mitte
	return o
end

---------------------------------------------------------------- Lichtsäule
function B.saeule(halter, ort, blick)
	local oben = ort + V3(0, 235, 0) - blick * 60
	local b = {}
	for i, e in { { TIEF, 40, 0.78, 1 }, { GOLD, 22, 0.5, 2 }, { HELL, 10, 0.2, 3 }, { WEISS, 4, 0, 5 } } do
		local s = B.strahl(halter, oben, ort - V3(0, 2, 0), 0, 0, e[1], zahl({ 0, e[3] }, { 0.8, e[3] }, { 1, math.min(1, e[3] + 0.3) }), e[4])
		s.beam.ZOffset = -i
		b[i] = { s = s, dick = e[2] }
	end
	local fuss = B.tafel(halter, 1, CF(ort + V3(0, 0.25, 0)) * FLACHCF, BILD.schein, GOLD, 3)
	local faecher = B.tafel(halter, 1, CF(ort + V3(0, 0.3, 0)) * FLACHCF, BILD.faecher, HELL, 3)
	local p, staub = B.funken(halter, V3(15, 1, 15), nil, { Size = zahl({ 0, 0 }, { 0.2, 0.42 }, { 1, 0 }), Lifetime = NumberRange.new(1.6, 3.4), Speed = NumberRange.new(4, 16), Acceleration = V3(0, 5, 0), Drag = 0.4, SpreadAngle = Vector2.new(8, 8) })
	p.CFrame = CF(ort)
	local lp = teil({ Transparency = 1, CFrame = CF(ort + V3(0, 9, 0)) })
	lp.Parent = halter
	local licht = neu("PointLight", lp, { Color = RGB(255, 214, 140), Range = 60, Brightness = 0, Shadows = true })
	local o = { ort = lp }
	function o.schritt(kraft, hell)
		local uhr = os.clock()
		for i, e in b do
			local w = e.dick * kraft * (1 + noise(uhr * 7, i) * 0.16)
			e.s.breit(w * 0.7, w)
		end
		fuss.p.Size, faecher.p.Size = V3(46 * kraft + 0.1, 46 * kraft + 0.1, 0.05), V3(40 * kraft + 0.1, 40 * kraft + 0.1, 0.05)
		faecher.dreh(uhr * 6)
		staub.Rate = 110 * kraft
		licht.Brightness = (hell or kraft) * (3 + noise(uhr * 9, 2))
	end
	return o
end

---------------------------------------------------------------- Risse im Boden, darin goldenes Licht
function B.risse(halter, ort, r)
	local liste = {}
	local netz = B.tafel(halter, 1, CF(ort + V3(0, 0.16, 0)) * FLACHCF, BILD.risse, WEISS, 2.4)
	local licht = {}
	task.spawn(function()
		for i = 1, 15 do
			task.wait()
			if not halter.Parent then return end
			local w = i / 15 * 6.283 + r:NextNumber(-0.14, 0.14)
			local vor = boden(ort + V3(cos(w), 0, sin(w)) * 4)
			for j = 1, 7 do
				w += r:NextNumber(-0.42, 0.42)
				local q = boden(vor + V3(cos(w), 0, sin(w)) * r:NextNumber(4, 8.5))
				local l = (q - vor).Magnitude
				if l > 13 then break end
				local breit = 1.7 * (1 - j / 8.5)
				local cf = CFrame.lookAt((vor + q) / 2 + V3(0, 0.03, 0), q + V3(0, 0.031, 0))
				for k = 1, 3 do
					local g = V3(breit * ({ 1.25, 0.62, 0.22 })[k], 0.06 + k * 0.03, l * 1.05)
					local p = teil({ Material = k == 1 and Enum.Material.SmoothPlastic or NEON, Color = k == 1 and RGB(26, 16, 8) or k == 2 and RGB(236, 146, 26) or HELL, Transparency = 1, Size = V3(0.05, g.Y, g.Z), CFrame = cf })
					p.Parent = halter
					table.insert(liste, { p = p, g = g, weit = ((vor - ort) * FLACH).Magnitude, k = k })
				end
				if j % 2 == 1 then -- Licht steigt aus dem Riss
					local s = B.strahl(halter, cf.Position - V3(0, 0.4, 0), cf.Position + V3(0, r:NextNumber(3, 8), 0), l * 0.9, l * 1.5, GOLD, zahl({ 0, 0.45 }, { 1, 1 }), 1.6)
					s.beam.Enabled = false
					table.insert(licht, { s = s, weit = ((vor - ort) * FLACH).Magnitude, ph = r:NextNumber(0, 9), fuss = cf.Position, h = r:NextNumber(3, 8) })
				end
				if r:NextNumber() < 0.3 then w += r:NextNumber(0.4, 0.8) * (r:NextNumber() < 0.5 and -1 or 1) end
				vor = q
			end
		end
	end)
	local o = {}
	-- weit = so weit reichen die Risse, hell = Glut 0..1, zu = 0..1 schließen sich
	function o.schritt(weit, hell, zu)
		local uhr = os.clock()
		for _, e in liste do
			local da = clamp((weit - e.weit) / 5, 0, 1) * (1 - zu)
			if e.k > 1 then da *= 0.35 + 0.65 * hell end
			if da ~= e.da then
				e.da = da
				e.p.Transparency = da > 0.02 and 0 or 1
				e.p.Size = V3(math.max(0.05, e.g.X * da), e.g.Y, e.g.Z)
			end
		end
		for _, e in licht do
			local da = clamp((weit - e.weit) / 5, 0, 1) * (1 - zu) * hell
			local an = da > 0.03
			if e.s.beam.Enabled ~= an then e.s.beam.Enabled = an end
			if an then e.s.beam.Brightness = 2 * da * (0.7 + 0.4 * sin(uhr * 3 + e.ph)) e.s.setze(e.fuss - V3(0, 0.4, 0), e.fuss + V3(0, e.h * (0.6 + da), 0)) end
		end
		local g = math.min(weit * 1.1, 26)
		netz.p.Size = V3(g + 0.1, g + 0.1, 0.05)
		netz.klar(1 - (0.4 + 0.6 * hell) * (1 - zu) * (weit > 0.2 and 1 or 0))
	end
	return o
end

---------------------------------------------------------------- Goldene Ketten
local function glieder(halter, n, mass, stoff)
	local l = {}
	for i = 1, n do
		local g = GLIED:Clone()
		g.Size = GLIED.Size * mass
		g.CFrame = WEG
		if stoff then g.Material = stoff end
		g.Parent = halter
		l[i] = g
	end
	return l
end
B.glieder = glieder
local PITCH = 1.86
local function lege(k, kurve, bis, teile, lagen, merke) -- Glieder entlang einer Kurve, abwechselnd gedreht
	local n = #k
	local alt = kurve(0)
	for j, g in k do
		table.insert(teile, g)
		local u = j / n
		if u > bis + 0.001 then table.insert(lagen, WEG) if merke then merke[j] = nil end continue end
		local p = kurve(u)
		local cf = (p - alt).Magnitude > 0.001 and CFrame.lookAt((alt + p) / 2, p + V3(0.0001, 0, 0)) * ANG(0, 0, j % 2 * math.pi / 2 + 0.4) or CF(p)
		table.insert(lagen, cf)
		if merke then merke[j] = cf end
		alt = p
	end
end
B.lege = lege
-- acht Ketten aus den Rissen an Arme, Rumpf und Beine
function B.ketten(halter, ort, blick, m, r)
	local quer = blick:Cross(Vector3.yAxis)
	local plan = {
		{ "RightLowerArm", quer * 15 + blick * 2.5, 0 }, { "LeftLowerArm", -quer * 15 + blick * 2.5, 0 }, { "RightLowerArm", quer * 13 - blick * 6, 0.05 }, { "LeftLowerArm", -quer * 13 - blick * 6, 0.05 },
		{ "UpperTorso", -blick * 13 + quer * 5, 0.12 }, { "UpperTorso", -blick * 13 - quer * 5, 0.16 }, { "RightLowerLeg", quer * 9 + blick * 9, 0.1 }, { "LeftLowerLeg", -quer * 9 + blick * 9, 0.14 },
	}
	local l = {}
	for i, e in plan do
		local fuss = boden(ort + e[2])
		local arm = i <= 4
		local mass = arm and 0.72 or 0.6
		local n = math.ceil(e[2].Magnitude / (PITCH * mass)) + 1
		l[i] = { an = e[1], fuss = fuss, ab = e[3], arm = arm, g = glieder(halter, n, mass), um = glieder(halter, 4, mass * 0.62), lagen = {}, bogen = V3(r:NextNumber(-3, 3), r:NextNumber(9, 14), r:NextNumber(-3, 3)), glanz = B.strahl(halter, fuss, fuss, 0, 0, GOLD, 0.35, 1.6), ph = r:NextNumber(0, 9), loch = B.tafel(halter, 0.1, CF(fuss + V3(0, 0.2, 0)) * FLACHCF, BILD.schein, GOLD, 3) }
	end
	local o = { liste = l }
	-- spannung 0..1, glut 0..1 (glühen weiß auf), los = Sekunden seit dem Bruch
	function o.schritt(t, spannung, glut, los, teile, lagen)
		local uhr = os.clock()
		for i, k in l do
			local p = m:FindFirstChild(k.an)
			if not p then continue end
			if los then -- gesprengt: jedes Glied fliegt für sich
				if not k.flug then
					k.flug = {}
					k.glanz.beam.Enabled = false
					k.loch.klar(1)
					local alle = table.clone(k.g)
					for j, g in k.um do table.insert(alle, g) k.lagen[#k.g + j] = k.lagen["u" .. j] end
					for j, g in alle do
						local cf = k.lagen[j]
						if not cf then continue end
						local weg = (cf.Position - ort) * FLACH
						weg = weg.Magnitude > 0.1 and weg.Unit or blick
						table.insert(k.flug, { g = g, cf = cf, v = weg * r:NextNumber(10, 46) + V3(r:NextNumber(-8, 8), r:NextNumber(12, 44), r:NextNumber(-8, 8)), d = V3(r:NextNumber(-14, 14), r:NextNumber(-14, 14), r:NextNumber(-9, 9)) })
						g.Material = NEON
					end
				end
				local u = los < 0.5 and los * 0.45 or 0.225 + (los - 0.5) -- der erste Augenblick in Zeitlupe
				for _, f in k.flug do
					local q = f.cf.Position + f.v * u - V3(0, 34 * u * u, 0)
					table.insert(teile, f.g)
					if q.Y < ort.Y - 1.5 or u > 2.4 then table.insert(lagen, WEG) else table.insert(lagen, CF(q) * f.cf.Rotation * ANG(f.d.X * u, f.d.Y * u, f.d.Z * u)) end
				end
				continue
			end
			local x = clamp((t - Z.ketten - k.ab) / (Z.bindet - Z.ketten - k.ab), 0, 1)
			if x <= 0 then
				for _, g in k.g do table.insert(teile, g) table.insert(lagen, WEG) end
				continue
			end
			local ziel = (p.CFrame * CF(0, k.arm and -p.Size.Y * 0.3 or 0, 0)).Position
			local fest = sanft((t - Z.bindet) / 0.35) -- vom hohen Bogen zur gespannten Linie
			local a = k.fuss - V3(0, 0.8, 0)
			local durch = (1 - spannung) * 1.7
			local c1 = (a + k.bogen):Lerp(a:Lerp(ziel, 0.33) - V3(0, durch, 0), fest)
			local c2 = (ziel + V3(0, 7, 0) + k.bogen * 0.4):Lerp(a:Lerp(ziel, 0.66) - V3(0, durch, 0), fest)
			local bz = G.bezier(a, c1, c2, ziel)
			local zit = 0.05 + spannung * 0.16 + glut * 0.22
			if t > Z.stille and t < Z.chor then zit = 0 end
			local function kurve(u) local s = 4 * u * (1 - u) return bz(u) + V3(noise(uhr * 13, u * 5, k.ph), noise(uhr * 14, k.ph, u * 5), noise(uhr * 12, u * 5, k.ph + 5)) * zit * s end
			lege(k.g, kurve, x, teile, lagen, k.lagen)
			-- vier Glieder liegen um das Glied
			for j, g in k.um do
				table.insert(teile, g)
				if t < Z.bindet then table.insert(lagen, WEG) k.lagen["u" .. j] = nil continue end
				local w = j / 4 * 6.283 + (i > 2 and 0.6 or 0)
				local ra = math.max(p.Size.X, p.Size.Z) * (k.arm and 0.62 or i <= 6 and 0.56 or 0.6)
				local cf = p.CFrame * CF(0, (k.arm and -p.Size.Y * 0.3 or 0) + (i > 2 and i <= 4 and 0.32 or 0), 0) * ANG(0, w, 0) * CF(0, 0, ra) * ANG(0, rad(90), 0) * ANG(0, 0, j % 2 * 1.2)
				table.insert(lagen, cf)
				k.lagen["u" .. j] = cf
			end
			local farbe = GOLD:Lerp(WEISS, glut * 0.7)
			if math.abs((k.glut or 0) - glut) > 0.04 then
				k.glut = glut
				for j, g in k.g do g.Color = farbe if glut > 0.45 then g.Material = NEON end end
			end
			k.glanz.setze(k.fuss, x < 1 and kurve(x) or ziel)
			local b = (0.7 + spannung * 1.5 + glut * 3) * x * (1 + noise(uhr * 9, k.ph) * 0.3)
			k.glanz.breit(b, b * 0.8)
			local lo = 5 * x + spannung * 2
			k.loch.p.Size = V3(lo, lo, 0.05)
		end
	end
	return o
end

---------------------------------------------------------------- Siegel am Himmel: drei gegenläufige Kreise über dem Gericht
function B.himmelsiegel(halter, ort)
	local mitte = ort + V3(0, 128, 0)
	local l = { { B.tafel(halter, 1, WEG, BILD.siegel, GOLD, 3), 190, 0, 5 }, { B.tafel(halter, 1, WEG, BILD.ring, HELL, 3), 236, 7, -3 }, { B.tafel(halter, 1, WEG, BILD.siegel, TIEF, 2.4), 92, -16, -11 }, { B.tafel(halter, 1, WEG, BILD.faecher, GOLD, 1.6), 380, 9, 2 } }
	local o = {}
	function o.schritt(da, puls, teile, lagen)
		local uhr = os.clock()
		for i, e in l do
			local t = e[1]
			table.insert(teile, t.p)
			local x = clamp(da * 1.45 - (i - 1) * 0.15, 0, 1)
			if x <= 0.01 then table.insert(lagen, WEG) continue end
			local g = e[2] * (0.35 + 0.65 * G.federnd(x)) * (1 + puls * 0.05)
			if math.abs(t.p.Size.X - g) > 0.4 then t.p.Size = V3(g, g, 0.05) end
			table.insert(lagen, CF(mitte + V3(0, e[3], 0)) * FLACHCF)
			t.dreh(uhr * e[4] + (1 - x) * 120)
			t.klar(1 - x * ({ 0.95, 0.8, 0.9, 0.35 })[i] * (0.75 + 0.25 * puls))
		end
	end
	return o
end
---------------------------------------------------------------- Riesige Ketten vom Himmel: sie schlagen rund um das Gericht in den Boden und spannen den Kreis
function B.riesenketten(halter, ort, r, weite)
	local l = {}
	task.spawn(function()
		for i = 1, 8 do
			task.wait()
			if not halter.Parent then return end
			local w = i / 8 * 6.283 + 0.39 + r:NextNumber(-0.12, 0.12)
			local fuss = boden(ort + V3(cos(w), 0, sin(w)) * (weite + 3))
			local von = ort + V3(cos(w) * 30, 215, sin(w) * 30)
			local mass = 5.2
			l[i] = { fuss = fuss, von = von, ab = (i % 4) * 0.055, g = glieder(halter, 24, mass, Enum.Material.Metal), ph = r:NextNumber(0, 9), aus = V3(cos(w), 0, sin(w)), glanz = B.strahl(halter, von, fuss, 0, 0, GOLD, 0.55, 1.4), loch = B.tafel(halter, 0.1, CF(fuss + V3(0, 0.3, 0)) * FLACHCF, BILD.risse, WEISS, 2.4) }
		end
	end)
	local o = {}
	-- t = Sekunden seit dem Wink, zu = 0..1 verschwinden
	function o.schritt(t, zu, teile, lagen)
		local uhr = os.clock()
		for _, k in l do
			local x = clamp((t - k.ab) / 0.36, 0, 1)
			if x <= 0 or zu >= 1 then
				for _, g in k.g do table.insert(teile, g) table.insert(lagen, WEG) end
				k.glanz.beam.Enabled = false
				continue
			end
			k.glanz.beam.Enabled = true
			if x >= 1 and not k.knall then
				k.knall = true
				B.saeulenstoss(k.fuss, 40, 9)
				B.bodenring(k.fuss + V3(0, 0.5, 0), 34, 0.8)
				H.staub(k.fuss, 16, 9, 40)
				H.stoss(k.fuss, V3(0, 1, 0), GOLD, 40, 60, 60, 0.7, 50, 1)
				Klang.ton("KetteSchlag", 2, 0.45, k.fuss, 3) Klang.ton("Einschlag", 1.4, 0.6, k.fuss, 3)
			end
			local spitze = k.von:Lerp(k.fuss - V3(0, 2, 0), x * x)
			local weg = zu * 200 -- am Ende zieht der Himmel sie wieder hoch
			local schwing = (x >= 1 and math.exp(-(t - k.ab - 0.36) * 1.4) * 7 or 2) + 0.8
			local function kurve(u)
				local s = 4 * u * (1 - u)
				return k.von:Lerp(spitze, u) + k.aus * s * 9 + V3(sin(uhr * 5 + u * 9 + k.ph), 0, cos(uhr * 4.4 + u * 8 + k.ph)) * s * schwing * 0.5 + V3(0, weg, 0)
			end
			lege(k.g, kurve, 1, teile, lagen)
			k.glanz.setze(k.von + V3(0, weg, 0), spitze + V3(0, weg, 0))
			local b = (9 + sin(uhr * 2 + k.ph) * 2) * (1 - zu)
			k.glanz.breit(b, b)
			local n = x >= 1 and 24 * (1 - zu) or 0.1
			if math.abs(k.loch.p.Size.X - n) > 0.2 then k.loch.p.Size = V3(math.max(0.1, n), math.max(0.1, n), 0.05) end
		end
	end
	return o
end
---------------------------------------------------------------- Rad aus Lichtklingen hinter ihm
function B.klingen(halter)
	local l = {}
	for i = 1, 18 do
		local s = B.strahl(halter, V3(), V3(), 0, 0, i % 3 == 0 and WEISS or i % 3 == 1 and GOLD or HELL, zahl({ 0, 1 }, { 0.16, 0.2 }, { 0.6, 0.3 }, { 1, 1 }), 3)
		s.beam.Enabled = false
		l[i] = s
	end
	return { schritt = function(cf, da, lang)
		local uhr = os.clock()
		for i, s in l do
			local an = da > 0.02
			if s.beam.Enabled ~= an then s.beam.Enabled = an end
			if not an then continue end
			local w = i / #l * 6.283 + uhr * 0.22
			local x = G.federnd(clamp(da * 1.5 - i % 6 * 0.09, 0, 1))
			local ll = lang * (i % 3 == 0 and 1.35 or i % 3 == 1 and 1 or 0.7) * (1 + noise(uhr * 1.5, i) * 0.12) * x
			local d = V3(cos(w), sin(w), 0)
			s.setze(cf * (d * lang * 0.2), cf * (d * (lang * 0.2 + ll)))
			s.breit((i % 3 == 0 and 2.2 or 1.4) * da, 0.05)
		end
	end }
end
---------------------------------------------------------------- Einzelne Schläge
function B.saeulenstoss(ort, hoch, dick) -- Licht schießt aus dem Boden
	local s = B.strahl(cam, ort - V3(0, 2, 0), ort + V3(0, 1, 0), dick, dick * 0.6, HELL, zahl({ 0, 0 }, { 0.6, 0.35 }, { 1, 1 }), 4)
	local ab = os.clock()
	local c c = RunService.RenderStepped:Connect(function()
		local x = (os.clock() - ab) / 0.75
		if x >= 1 then c:Disconnect() s.p:Destroy() return end
		s.setze(ort - V3(0, 2, 0), ort + V3(0, hoch * (1 - (1 - x) ^ 4), 0))
		s.breit(dick * (1 - x), dick * 0.6 * (1 - x) ^ 2)
	end)
end
function B.saeulenring(ort, weite, wellen) -- Ringe aus Licht laufen nach außen
	for i = 1, wellen do
		task.delay((i - 1) * 0.11, function()
			local r, n = 7 + (weite - 7) * i / wellen, 7 + i * 3
			for j = 1, n do
				local w = j / n * 6.283 + i * 0.4
				B.saeulenstoss(boden(ort + V3(cos(w), 0, sin(w)) * r), 12 + math.random() * 18 + i * 3, 2.2 + math.random() * 2)
			end
		end)
	end
end
function B.goldblitz(ziel, dick)
	dick = dick or 1
	local von = ziel + V3(math.random(-40, 40), 170, math.random(-40, 40))
	local alt = von
	for i = 1, 9 do
		local q = i == 9 and ziel or von:Lerp(ziel, i / 9) + V3(math.random() * 22 - 11, math.random() * 8 - 4, math.random() * 22 - 11)
		for k, e in { { GOLD, 6, 0.5 }, { WEISS, 1.5, 0 } } do
			local s = B.strahl(cam, alt, q, e[2] * dick, e[2] * dick, e[1], e[3], 5)
			tween(s.beam, 0.34, { Width0 = 0, Width1 = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			Debris:AddItem(s.p, 0.36)
		end
		alt = q
	end
	B.aufblitzen(ziel + V3(0, 1, 0), BILD.stern, 26 * dick, 0.4, HELL, 5)
	H.stoss(ziel, V3(0, 1, 0), GOLD, 22, 44, 50, 0.5, 70, 1)
	B.blitz(0.35 * dick)
	Klang.ton("Einschlag", 1.1 * dick, 0.9 + math.random() * 0.3, ziel, 1.6)
end
function B.kuppel(ort, gross, dauer) -- Druckwelle als Kugel
	for i, f in { HELL, GOLD } do
		local k = teil({ Shape = Enum.PartType.Ball, Material = Enum.Material.ForceField, Color = f, Transparency = -0.6, Size = V3(4, 4, 4), CFrame = CF(ort) })
		tween(k, dauer * (0.8 + i * 0.2), { Size = V3(1, 1, 1) * gross * (0.8 + i * 0.2), Transparency = 1 }, Enum.EasingStyle.Quint)
		Debris:AddItem(k, dauer * 1.25)
	end
end
-- der ganze Körper füllt sich mit Licht
function B.leib(m)
	local h = neu("Highlight", cam, { Adornee = m, FillColor = HELL, OutlineColor = GOLD, FillTransparency = 1, OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.Occluded })
	return { setze = function(voll, rand) h.Enabled = voll > 0.01 or rand > 0.01 h.FillTransparency, h.OutlineTransparency = 1 - voll, 1 - rand end, weg = function() h:Destroy() end }
end
---------------------------------------------------------------- Der Kniefall: das Gewicht kommt von oben, jedes Knie bricht den Boden
function B.kniefall(m, ab)
	local r = m:FindFirstChild("HumanoidRootPart")
	if not r then return end
	local K = Posen.zeiten.Kniet
	local v = r.CFrame.LookVector
	local q = v:Cross(Vector3.yAxis)
	local fuss = boden(r.Position)
	local halter = neu("Folder", cam, { Name = "Kniefall" })
	-- die Last: ein Lichtstrahl und Ringe, die auf ihn herunterfahren
	local s = B.strahl(halter, fuss + V3(0, 120, 0), fuss, 0, 0, HELL, zahl({ 0, 1 }, { 0.5, 0.45 }, { 1, 0.2 }), 2.4)
	local ringe = {}
	for i = 1, 3 do ringe[i] = B.tafel(halter, 7, WEG, BILD.ring, i == 2 and HELL or GOLD, 3) end
	local risse = B.tafel(halter, 0.1, CF(fuss + V3(0, 0.2, 0)) * ANG(0, math.random() * 6, 0) * FLACHCF, BILD.risse, WEISS, 2.4)
	local gross = 0.1
	local function schlag(wann, ort, stark)
		task.delay(math.max(0, ab + wann - jetzt()), function()
			if not m.Parent or not m:GetAttribute("GuKniet") then return end
			gross = 6 + stark * 7
			tween(risse.p, 0.16, { Size = V3(gross, gross, 0.05) }, Enum.EasingStyle.Quint)
			H.staub(ort, math.floor(5 + stark * 6), 3.5 + stark * 2, 18 + stark * 10)
			H.stoss(ort + V3(0, 0.2, 0), V3(0, 1, 0), GOLD, math.floor(12 + stark * 14), 26, 60, 0.35, 70, 1)
			for i = 1, math.floor(3 + stark * 3) do -- Brocken springen hoch
				local w = math.random() * 6.28
				local p = teil({ Material = Enum.Material.Slate, Color = RGB(92, 80, 66), Size = V3(1, 0.7, 0.9) * (0.35 + math.random() * 0.6), CFrame = CF(ort) })
				local von, v0, dreh, t0 = ort, V3(cos(w) * 9, 13 + math.random() * 12, sin(w) * 9), math.random() * 10, os.clock()
				local c c = RunService.RenderStepped:Connect(function()
					local t = os.clock() - t0
					if t > 0.9 or not p.Parent then c:Disconnect() p:Destroy() return end
					p.CFrame = CF(von + v0 * t - V3(0, 24 * t * t, 0)) * ANG(dreh * t, dreh * t * 0.7, 0)
				end)
			end
			B.bodenring(ort + V3(0, 0.3, 0), 12 + stark * 12, 0.5)
			Klang.ton("Landung", 1.5 + stark * 0.4, 0.55, ort, 1) Klang.ton("FelsRiss", 0.7 + stark * 0.4, 1 + math.random() * 0.2, ort, 1.4)
			if stark >= 1 then Klang.ton("Wucht", 1.1, 0.8, ort, 1.4) end
			if B.beiSchlag then B.beiSchlag(stark, ort) end
		end)
	end
	schlag(K.knieR, fuss + q * 0.5, 0.7) schlag(K.knieL, fuss - q * 0.5, 1) schlag(K.haende, fuss + v * 1.7, 1.2) schlag(K.nochmal, fuss + v * 1.2, 0.5)
	task.delay(0.12, function() if m:FindFirstChild("Head") and not m:GetAttribute("Biest") then Klang.sprich(({ "Ngh!", "Was... ist das?!", "Meine Beine!", "Aah!" })[math.random(4)], 0.9 + math.random() * 0.35, m.Head, 0.9, 0.05) end end)
	local c c = RunService.RenderStepped:Connect(function()
		local t = jetzt() - ab
		if t > 4.2 or not m.Parent or not m:GetAttribute("GuKniet") then
			c:Disconnect()
			for _, b in risse.bilder do tween(b, 1.5, { ImageTransparency = 1 }) end
			s.p:Destroy()
			for _, e in ringe do e.p:Destroy() end
			Debris:AddItem(halter, 1.6)
			return
		end
		local x = sanft(t / 0.12) * (1 - sanft((t - 2.9) / 1.2))
		s.breit(5 * x, 7 * x)
		for i, e in ringe do
			local u = (t * 1.5 + i / 3) % 1
			e.p.CFrame = CF(fuss + V3(0, 9 * (1 - u * u) + 0.5, 0)) * FLACHCF
			e.klar(1 - x * sin(u * math.pi))
		end
	end)
end

---------------------------------------------------------------- Heiligenschein, Augen, Aura
-- das Siegel mit der Waage steht hinter ihm in der Luft
function B.schein(halter)
	local gross, klein, faecher = B.tafel(halter, 1, WEG, BILD.siegel, GOLD, 3.4), B.tafel(halter, 1, WEG, BILD.ring, HELL, 3.4), B.tafel(halter, 1, WEG, BILD.faecher, HELL, 2.6)
	local glut = B.tafel(halter, 1, WEG, BILD.schein, TIEF, 2)
	local o = {}
	function o.schritt(cf, da, groesse, teile, lagen)
		local uhr = os.clock()
		for i, e in { gross, klein, faecher, glut } do
			table.insert(teile, e.p)
			if da <= 0.01 then table.insert(lagen, WEG) continue end
			local g = groesse * ({ 1, 1.12, 2.5, 1.9 })[i] * G.federnd(da)
			e.p.Size = V3(math.max(0.1, g), math.max(0.1, g), 0.05)
			table.insert(lagen, cf * CF(0, 0, i * 0.12))
			e.klar(1 - da * ({ 1, 0.9, 0.55, 0.5 })[i])
		end
		klein.dreh(uhr * 9) faecher.dreh(-uhr * 5)
	end
	return o
end
function B.augen(m)
	local kopf = m:FindFirstChild("Head")
	if not kopf then return { schritt = function() end, weg = function() end } end
	local l = {}
	for _, s in { -1, 1 } do
		local p = teil({ Material = NEON, Color = RGB(255, 226, 140), Size = V3(0.2, 0.09, 0.07), Anchored = false, Massless = true, Transparency = 1 })
		neu("Weld", p, { Part0 = kopf, Part1 = p, C0 = CF(s * kopf.Size.X * 0.19, kopf.Size.Y * 0.07, -kopf.Size.Z * 0.5) * ANG(0, 0, s * -0.12) })
		p.Parent = kopf
		local a = neu("Attachment", p, { Position = V3(0, 0, -0.06) })
		local g, b = B.fleck(a, BILD.stern, 1, RGB(255, 214, 120), 5)
		local g2, b2 = B.fleck(a, BILD.schein, 1, GOLD, 3)
		table.insert(l, { p = p, g = g, b = b, g2 = g2, b2 = b2 })
	end
	local o = {}
	function o.schritt(da)
		local f = 1 + noise(os.clock() * 8, 3) * 0.2
		for _, e in l do
			e.p.Transparency = da > 0.05 and 0 or 1
			e.g.Size, e.g2.Size = UDim2.fromScale(2.3 * da * f, 1.5 * da * f), UDim2.fromScale(0.9 * da, 0.9 * da)
			e.b.ImageTransparency, e.b2.ImageTransparency = 1 - math.min(1, da), 1 - math.min(1, da) * 0.8
		end
	end
	function o.weg() for _, e in l do e.p:Destroy() end end
	return o
end
function B.aura(m, farbe, stark)
	local liste = {}
	stark = stark or 1
	for _, n in { "UpperTorso", "LowerTorso", "RightLowerArm", "LeftLowerArm", "RightLowerLeg", "LeftLowerLeg" } do
		local p = m:FindFirstChild(n)
		if not p then continue end
		local e = neu("ParticleEmitter", p, { Texture = BILD.schein, Color = ColorSequence.new(HELL, farbe or GOLD), LightEmission = 1, LightInfluence = 0, Size = zahl({ 0, 0.5 }, { 0.3, 1.5 }, { 1, 0 }), Transparency = zahl({ 0, 1 }, { 0.25, 0.72 }, { 1, 1 }), Rate = 11 * stark, Lifetime = NumberRange.new(0.5, 1), Speed = NumberRange.new(1, 3), Acceleration = V3(0, 6, 0), SpreadAngle = Vector2.new(30, 30), LockedToPart = false, ZOffset = -0.6 })
		local f = neu("ParticleEmitter", p, { Texture = BILD.stern, Color = ColorSequence.new(HELL, farbe or GOLD), LightEmission = 1, LightInfluence = 0, Size = zahl({ 0, 0 }, { 0.3, 0.45 }, { 1, 0 }), Rate = 4 * stark, Lifetime = NumberRange.new(0.6, 1.5), Speed = NumberRange.new(1, 5), Acceleration = V3(0, 4, 0), SpreadAngle = Vector2.new(180, 180) })
		table.insert(liste, e) table.insert(liste, f)
	end
	local root = m:FindFirstChild("HumanoidRootPart")
	local licht = root and neu("PointLight", root, { Color = farbe or GOLD, Range = 16, Brightness = 0 })
	if licht then tween(licht, 0.8, { Brightness = 1.6 * stark }) table.insert(liste, licht) end
	return function()
		for _, e in liste do if e:IsA("ParticleEmitter") then e.Enabled = false elseif e:IsA("Light") then tween(e, 0.8, { Brightness = 0 }) end Debris:AddItem(e, 1.6) end
	end
end

---------------------------------------------------------------- Seine Haltung: zerbrochene Kettenglieder kreisen um ihn, jeder Schritt lässt den Boden golden reißen, beim Gleiten zieht er Licht
function B.hoheit(m)
	local Gang = require(RS:WaitForChild("GuidanceGang"))
	B.filter()
	local halter = neu("Folder", cam, { Name = "Hoheit" })
	local r = Random.new()
	local g = glieder(halter, 16, 0.34, Enum.Material.Metal)
	local bahn = {}
	for i = 1, #g do bahn[i] = { w = i / #g * 6.283 + r:NextNumber(-0.15, 0.15), weit = r:NextNumber(3, 4.3), hoch = r:NextNumber(-0.7, 0.9), dreh = ANG(r:NextNumber(0, 6), r:NextNumber(0, 6), 0), v = r:NextNumber(0.5, 1.6) } end
	local fleck = B.tafel(halter, 9, WEG, BILD.schein, GOLD, 1.4)
	local spuren, anker = {}, {}
	for _, e in { { "RightHand", 0.4 }, { "LeftHand", 0.4 }, { "RightFoot", 0.35 }, { "LeftFoot", 0.35 }, { "UpperTorso", 0.9 } } do
		local p = m:FindFirstChild(e[1])
		if not p then continue end
		local a, b = neu("Attachment", p, { Position = V3(-e[2], 0, 0) }), neu("Attachment", p, { Position = V3(e[2], 0, 0) })
		local s = neu("Trail", p, { Attachment0 = a, Attachment1 = b, Enabled = false, Lifetime = 0.55, LightEmission = 1, LightInfluence = 0, Brightness = 2, FaceCamera = true, Texture = BILD.band, TextureMode = Enum.TextureMode.Stretch, Color = ColorSequence.new(HELL, GOLD), Transparency = zahl({ 0, 0.3 }, { 1, 1 }), WidthScale = zahl({ 0, 1 }, { 1, 0.1 }) })
		table.insert(spuren, s) table.insert(anker, a) table.insert(anker, b)
	end
	local ab, gleitOrt, gleit0 = os.clock(), nil, 0
	local fuesse = { { "RightFoot" }, { "LeftFoot" } }
	local function tritt(ort, gross, laut)
		local t = B.tafel(cam, gross * 0.4, CF(ort + V3(0, 0.12, 0)) * ANG(0, r:NextNumber(0, 6), 0) * FLACHCF, BILD.risse, WEISS, 2.2)
		tween(t.p, 0.14, { Size = V3(gross, gross, 0.05) }, Enum.EasingStyle.Quint)
		for _, b in t.bilder do tween(b, 1.5, { ImageTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In) end
		Debris:AddItem(t.p, 1.55)
		H.stoss(ort + V3(0, 0.1, 0), V3(0, 1, 0), GOLD, 5, 9, 20, 0.22, 60, 1)
		if laut > 0 then Klang.ton("Landung", 0.35 * laut, 0.7, ort, 0.8) Klang.ton("Klingeln", 0.12 * laut, 1.5 + r:NextNumber() * 0.4, ort, 0.8) end
	end
	local o = {}
	function o.schritt(teile, lagen, dt)
		local root, rumpf = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChild("LowerTorso")
		if not root or not rumpf then return end
		local uhr = os.clock()
		local geh, gleit = Gang.stand(m)
		local frei = (m:GetAttribute("Aktion") or "") == ""
		if not frei then geh, gleit = 0, 0 end
		local da = sanft((uhr - ab) / 1.2)
		-- Glieder: ruhiger Kreis im Stand, beim Gleiten ein Schweif
		local mitte = CF(rumpf.Position + V3(0, 0.4, 0)) * root.CFrame.Rotation * ANG(rad(9 - 50 * gleit), 0, rad(6 * sin(uhr * 0.4)))
		for i, b in bahn do
			local w = b.w + uhr * (0.38 + gleit * 1.5)
			local weit = (b.weit - gleit * 1.3) * da
			table.insert(teile, g[i])
			table.insert(lagen, mitte * CF(cos(w) * weit, b.hoch + sin(uhr * b.v + i) * 0.25, sin(w) * weit + gleit * (1 + i % 5) * 0.7) * b.dreh * ANG(uhr * b.v * 0.6, uhr * b.v * 0.4, 0))
		end
		local treffer = workspace:Raycast(root.Position, V3(0, -14, 0), strahl)
		local grund = treffer and treffer.Position or root.Position - V3(0, 14, 0)
		local hoch = root.Position.Y - grund.Y
		table.insert(teile, fleck.p) table.insert(lagen, hoch < 9 and CF(grund + V3(0, 0.15, 0)) * FLACHCF or WEG)
		fleck.klar(1 - 0.5 * da * (1 - geh * 0.7) * (0.85 + 0.15 * sin(uhr * 1.25)))
		-- Schritte
		if geh > 0.6 and hoch < 5 then
			for _, f in fuesse do
				local p = m:FindFirstChild(f[1])
				if not p then continue end
				local y = p.Position.Y - p.Size.Y / 2 - grund.Y
				if y > 0.28 then f.oben = true elseif y < 0.16 and f.oben then f.oben = false tritt(V3(p.Position.X, grund.Y, p.Position.Z), 5.2, 1) end
			end
		end
		-- Gleiten
		local an = gleit > 0.4
		for _, s in spuren do if s.Enabled ~= an then s.Enabled = an end end
		if an and gleit0 <= 0.4 then B.bodenring(grund + V3(0, 0.3, 0), 20, 0.5) Klang.ton("Sausen", 0.9, 0.8, root, 0.8) Klang.ton("Schimmer", 0.4, 1.2, root, 1.5) end
		if an and hoch < 7 and (not gleitOrt or (grund - gleitOrt).Magnitude > 5) then gleitOrt = grund tritt(grund, 4, 0) end
		gleit0 = gleit
	end
	function o.weg()
		halter:Destroy()
		for _, s in spuren do s.Enabled = false Debris:AddItem(s, 0.8) end
		for _, a in anker do Debris:AddItem(a, 0.8) end
	end
	return o
end

---------------------------------------------------------------- Waage über den Knienden
function B.waage(m)
	local halter = neu("Folder", cam, { Name = "Waage" })
	local function st(g, farbe, stoff, form) local p = teil({ Size = g, Color = farbe or GOLD, Material = stoff or Enum.Material.Metal, CFrame = WEG }) if form then p.Shape = form end p.Parent = halter return p end
	local balken, saeule, spitze = st(V3(3, 0.13, 0.16)), st(V3(0.14, 1.5, 0.14)), st(V3(0.34, 0.34, 0.34), HELL, NEON, Enum.PartType.Ball)
	local schalen = {}
	for i = 1, 2 do schalen[i] = { st(V3(0.1, 1.15, 1.15), nil, nil, Enum.PartType.Cylinder), st(V3(0.05, 1, 0.05)), st(V3(0.05, 1, 0.05)), st(V3(0.52, 0.52, 0.52), i == 1 and RGB(14, 8, 12) or WEISS, i == 1 and Enum.Material.SmoothPlastic or NEON, Enum.PartType.Ball) } end
	local kern = teil({ Transparency = 1, CFrame = WEG })
	kern.Parent = halter
	B.fleck(kern, BILD.schein, 4.4, GOLD, 1.2)
	local schrift = neu("BillboardGui", kern, { Name = "Taten", Size = UDim2.fromOffset(330, 92), StudsOffsetWorldSpace = V3(0, 2.3, 0), AlwaysOnTop = true, MaxDistance = 34, ResetOnSpawn = false, LightInfluence = 0 })
	local text = neu("TextLabel", schrift, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.Antique, TextSize = 19, TextColor3 = HELL, TextStrokeColor3 = RGB(40, 20, 0), TextStrokeTransparency = 0.2, TextTransparency = 1, TextYAlignment = Enum.TextYAlignment.Bottom, TextWrapped = true, Text = m:GetAttribute("GuTaten") or "" })
	local ab = os.clock()
	tween(text, 1.4, { TextTransparency = 0 })
	local neigung = 0
	local o = {}
	function o.schritt(teile, lagen, dt, betont)
		local kopf = m:FindFirstChild("Head")
		if not kopf then return end
		local t = os.clock() - ab
		local da = G.federnd(clamp(t / 0.7, 0, 1))
		local soll = ((m:GetAttribute("GuSchuld") or 0.5) - 0.5) * 2 * 0.42 * sanft((t - 0.8) / 1.6)
		neigung += (soll + sin(t * 1.7) * 0.05 * math.exp(-t * 0.1) - neigung) * math.min(1, dt * 3)
		local o1 = kopf.Position + V3(0, 3.6 + sin(t * 1.3) * 0.12 + (1 - da) * 5, 0)
		local zu = (cam.CFrame.Position - o1) * FLACH
		local cf = zu.Magnitude > 0.1 and CFrame.lookAt(o1, o1 + zu) or CF(o1)
		local function rein(p, c) table.insert(teile, p) table.insert(lagen, c) end
		rein(kern, cf) rein(saeule, cf * CF(0, -0.72, 0)) rein(spitze, cf * CF(0, 0.12, 0))
		rein(balken, cf * ANG(0, 0, neigung))
		for i, s in schalen do
			local seite = i == 1 and 1 or -1 -- links dunkel (Schuld), rechts hell; die schwere Seite sinkt
			local ende = cf * ANG(0, 0, neigung) * CF(-seite * 1.45, 0, 0)
			local u = CF(ende.Position) * cf.Rotation * ANG(0, 0, sin(t * 2 + i) * 0.04)
			rein(s[1], u * CF(0, -1.1, 0) * ANG(0, 0, rad(90)))
			rein(s[2], u * CF(-0.22, -0.52, 0) * ANG(0, 0, -0.43)) rein(s[3], u * CF(0.22, -0.52, 0) * ANG(0, 0, 0.43))
			rein(s[4], u * CF(0, -0.78, 0))
		end
		text.TextSize = betont and 22 or 18
	end
	function o.weg()
		for _, p in halter:GetDescendants() do if p:IsA("BasePart") then tween(p, 0.4, { Transparency = 1 }) elseif p:IsA("ImageLabel") then tween(p, 0.4, { ImageTransparency = 1 }) elseif p:IsA("TextLabel") then tween(p, 0.4, { TextTransparency = 1, TextStrokeTransparency = 1 }) end end
		Debris:AddItem(halter, 0.45)
	end
	return o
end

---------------------------------------------------------------- Eiserne Gewichte an den Beinen
function B.gewichte(m)
	local halter = neu("Folder", cam, { Name = "Gewichte" })
	local l = {}
	for i, n in { "RightFoot", "LeftFoot" } do
		l[i] = { an = n, g = glieder(halter, 5, 0.42), k = teil({ Shape = Enum.PartType.Ball, Size = V3(1.7, 1.7, 1.7), Color = RGB(84, 62, 30), Material = Enum.Material.Metal, CFrame = WEG, CastShadow = true }) }
		l[i].k.Parent = halter
	end
	local o = {}
	function o.schritt(kraft, teile, lagen, dt)
		for i, e in l do
			local f = m:FindFirstChild(e.an)
			if not f then continue end
			local r = m.HumanoidRootPart
			e.ort = e.ort or r.Position - r.CFrame.LookVector * 3
			local v = (f.Position - e.ort) * FLACH
			if v.Magnitude > 2.8 then e.ort += v.Unit * (v.Magnitude - 2.8) end
			if not e.boden or (e.ort - e.boden).Magnitude > 0.7 then e.boden = boden(e.ort) end
			local gr = 0.8 + kraft * 1.1
			if math.abs(e.k.Size.X - gr) > 0.08 then e.k.Size = V3(gr, gr, gr) end
			local o1 = V3(e.ort.X, e.boden.Y + gr * 0.45, e.ort.Z)
			e.ort = V3(o1.X, r.Position.Y, o1.Z)
			table.insert(teile, e.k) table.insert(lagen, CF(o1))
			local a, b = o1 + V3(0, gr * 0.4, 0), f.Position
			lege(e.g, function(u) return a:Lerp(b, u) - V3(0, 4 * u * (1 - u) * 0.3, 0) end, 1, teile, lagen)
		end
	end
	function o.weg() halter:Destroy() end
	return o
end

---------------------------------------------------------------- Der Abgrund
-- Fahrtwind des Lichts an einem, der dagegen anläuft: Fetzen reißen von ihm ab, goldener Staub strömt vorbei, die Füße ziehen Furchen
function B.gegenwind(m)
	local halter = neu("Folder", cam, { Name = "Gegenwind" })
	local function quelle(groesse) local p = teil({ Transparency = 1, Size = groesse, CFrame = WEG }) p.Parent = halter return p end
	local vorn = quelle(V3(16, 9, 1))
	local dunst = neu("ParticleEmitter", vorn, { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(RGB(214, 170, 104), RGB(150, 112, 62)), LightEmission = 0.25, LightInfluence = 0.4, Transparency = zahl({ 0, 1 }, { 0.25, 0.8 }, { 0.7, 0.86 }, { 1, 1 }), Size = zahl({ 0, 3 }, { 1, 9 }), Lifetime = NumberRange.new(0.8, 1.3), Speed = NumberRange.new(20, 32), SpreadAngle = Vector2.new(6, 6), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40), EmissionDirection = Enum.NormalId.Front, Rate = 0 })
	local striche = neu("ParticleEmitter", vorn, { Texture = BILD.schein, Color = ColorSequence.new(HELL, GOLD), LightEmission = 1, LightInfluence = 0, Brightness = 3, Transparency = zahl({ 0, 1 }, { 0.2, 0.25 }, { 1, 1 }), Size = NumberSequence.new(0.16), Squash = NumberSequence.new(3), Orientation = Enum.ParticleOrientation.VelocityParallel, Lifetime = NumberRange.new(0.35, 0.6), Speed = NumberRange.new(46, 80), SpreadAngle = Vector2.new(3, 3), EmissionDirection = Enum.NormalId.Front, Rate = 0 })
	local fetzen = {}
	for _, n in { "UpperTorso", "Head", "LeftLowerArm", "RightLowerArm", "LeftUpperLeg", "RightUpperLeg" } do
		local p = m:FindFirstChild(n)
		if p then table.insert(fetzen, neu("ParticleEmitter", p, { Name = "Lichtfetzen", Texture = BILD.schein, Color = ColorSequence.new(HELL, TIEF), LightEmission = 1, LightInfluence = 0, Brightness = 4, Transparency = zahl({ 0, 0.1 }, { 0.6, 0.4 }, { 1, 1 }), Size = zahl({ 0, 0.3 }, { 1, 0 }), Lifetime = NumberRange.new(0.4, 1), Speed = NumberRange.new(1, 4), SpreadAngle = Vector2.new(180, 180), Drag = 1.5, Rate = 0 })) end
	end
	local o = { schlag = -1, fuss = {} }
	function o.schritt(kraft, boe, ort)
		local r = m:FindFirstChild("HumanoidRootPart")
		if not r then return end
		local hin = ort and (ort - r.Position) * FLACH or r.CFrame.LookVector
		hin = hin.Magnitude > 0.1 and hin.Unit or r.CFrame.LookVector
		vorn.CFrame = CFrame.lookAt(r.Position + hin * 13 + V3(0, 1.5, 0), r.Position + V3(0, 1.5, 0))
		dunst.Rate, striche.Rate = 6 + 16 * kraft + 14 * boe, 14 * kraft + 70 * boe
		for _, f in fetzen do f.Rate = 3 + 22 * kraft * kraft + 50 * boe f.Acceleration = -hin * (24 + 50 * kraft + 70 * boe) + V3(0, 5, 0) end
		if boe > 0.75 and os.clock() - o.schlag > 1 then -- die Böe trifft ihn
			o.schlag = os.clock()
			B.ring(CFrame.lookAt(r.Position + hin * 2.4 + V3(0, 0.6, 0), r.Position + V3(0, 0.6, 0)), 9 + 7 * kraft, 0.4, HELL, 0.7 + kraft)
			Klang.ton("Sausen", 0.7 + kraft * 0.8, 0.42 + kraft * 0.1, r, 1.4)
			if kraft > 0.5 then Klang.ton("Keuchen", 0.7, 0.85, r, 0.9) end
			for _, n in { "LeftFoot", "RightFoot" } do -- die Füße rutschen zurück
				local f = m:FindFirstChild(n)
				if f then
					local b = boden(f.Position)
					if (b - f.Position).Magnitude < 2.5 then
						H.staub(b, 3, 3, 12)
						local s = teil({ Size = V3(0.34, 0.05, 1.5 + 2 * kraft), Color = GOLD, Material = Enum.Material.Neon, Transparency = 0.25, CFrame = CFrame.lookAt(b - hin * (0.7 + kraft) + V3(0, 0.03, 0), b + V3(0, 0.03, 0)) })
						tween(s, 1.8, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
						Debris:AddItem(s, 1.85)
					end
				end
			end
		end
	end
	function o.weg()
		dunst.Rate, striche.Rate = 0, 0
		for _, f in fetzen do f.Rate = 0 Debris:AddItem(f, 1.2) end
		Debris:AddItem(halter, 1.5)
	end
	return o
end

---------------------------------------------------------------- Vom Licht verstoßen: der Flug aus dem Kreis
-- d = { art, start, lang, boden, h, mitte }; setzt die verankerte Wurzel jedes Bild neu, der Server übernimmt am Ende
function B.wurf(ab, weg, m, d, wackeln)
	local z = Posen.zeiten[d.art]
	local root = m:FindFirstChild("HumanoidRootPart")
	if not root then return end
	B.filter()
	local gross = d.art == "Befreit"
	local halter = neu("Folder", cam, { Name = "Wurf" })
	local spuren = {}
	for _, e in { { "UpperTorso", 1.1 }, { "RightHand", 0.35 }, { "LeftHand", 0.35 }, { "RightFoot", 0.35 }, { "LeftFoot", 0.35 } } do
		local p = m:FindFirstChild(e[1])
		if p then
			local a, b = neu("Attachment", p, { Position = V3(-e[2], 0, 0) }), neu("Attachment", p, { Position = V3(e[2], 0, 0) })
			local t = neu("Trail", p, { Attachment0 = a, Attachment1 = b, Enabled = false, Lifetime = 0.45, LightEmission = 1, LightInfluence = 0, Brightness = gross and 3 or 2, FaceCamera = true, Texture = BILD.band, TextureMode = Enum.TextureMode.Stretch, Color = ColorSequence.new(HELL, GOLD), Transparency = NumberSequence.new(0.2, 1), WidthScale = NumberSequence.new(1, 0.1) })
			for _, x in { a, b, t } do table.insert(spuren, x) end
		end
	end
	local function ort(t)
		local s = Posen.wurf(z, t)
		local n = #d.boden - 1
		local i = math.clamp(s * n, 0, n - 0.001)
		local g = math.floor(i)
		local y = d.boden[g + 1] + (d.boden[g + 2] - d.boden[g + 1]) * (i - g)
		return V3(ab.X, y, ab.Z) + weg * d.lang * s
	end
	local function riss(p, gr)
		local t = B.tafel(halter, gr, CF(p + V3(0, 0.12, 0)) * FLACHCF * ANG(0, 0, math.random() * 6), BILD.risse, GOLD, 2.4)
		for _, b in t.bilder do tween(b, 3.2, { ImageTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In) end
	end
	local plan = {
		{ z.los, function()
			for _, x in spuren do if x:IsA("Trail") then x.Enabled = true end end
			local p = root.Position
			B.ring(CFrame.lookAt(p - weg * 2, p), gross and 46 or 24, 0.55, HELL, 4)
			B.aufblitzen(p - weg * 2, BILD.stern, gross and 30 or 14, 0.45, HELL, 5)
			H.stoss(p, weg, GOLD, gross and 50 or 24, 50, 40, 0.5, 60, 1)
			Klang.ton("Wucht", gross and 2.4 or 1.6, 0.5, p, 3) Klang.ton("Sausen", 1.8, 0.7, root, 1.2) Klang.ton("Schlag", gross and 1.2 or 0.7, 0.9, p, 3)
			if gross then
				B.kuppel(p - weg * 6, 70, 0.7)
				B.bodenring(d.mitte + V3(0, 0.5, 0), 150, 0.8)
				for i = 1, 5 do task.delay(i * 0.06, B.saeulenstoss, boden(ab + weg * (i * 5)), 16 + i * 3, 2.6) end
			end
			wackeln(gross and 2 or 1.1, p)
		end },
		{ z.auf, function() -- Aufschlag
			local b = ort(z.auf)
			riss(b, gross and 22 or 12)
			B.bodenring(b + V3(0, 0.4, 0), gross and 42 or 22, 0.6)
			for i = 1, gross and 8 or 4 do local w = i * 0.8 H.staub(b + V3(math.cos(w), 0.2, math.sin(w)) * 2, 5, 7, 30) end
			H.stoss(b, (V3(0, 1, 0) + weg * 0.6).Unit, RGB(120, 100, 76), 26, 34, 50, 0.6, 60, 0)
			Klang.ton("Einschlag", gross and 2 or 1.2, 0.7, b, 3) Klang.ton("FelsRiss", 1.2, 0.9, b, 2) Klang.ton("Keuchen", 1.2, 0.8, root, 1)
			wackeln(gross and 1.9 or 1, b)
		end },
		{ z.roll, function() Klang.ton("Landung", 1.5, 0.8, root, 1) Klang.ton("Truemmer", 0.8, 1.2, root, 1.4) wackeln(0.7, root.Position) end },
		{ z.steht + 0.5, function() Klang.ton("Keuchen", 1.1, 0.75, root, 1.2) end },
	}
	local nr, furche = 1, 0
	local schluessel = "Wurf" .. m.Name .. d.start
	RunService:BindToRenderStep(schluessel, Enum.RenderPriority.Camera.Value - 2, function()
		local t = jetzt() - d.start
		while plan[nr] and t >= plan[nr][1] do nr += 1 if t - plan[nr - 1][1] < 0.6 then task.spawn(plan[nr - 1][2]) end end
		if t < z.steht + 0.1 and root.Parent and root.Anchored then
			local p = ort(t) + V3(0, d.h, 0)
			root.CFrame = CFrame.lookAt(p, p - weg)
		end
		if t > z.roll and t < z.steht and os.clock() > furche then -- Hand und Knie ziehen glühende Furchen
			furche = os.clock() + 0.04
			for _, n in { "RightHand", "RightLowerLeg", "LeftFoot" } do
				local g = m:FindFirstChild(n)
				if g then
					local b = boden(g.Position)
					local f = teil({ Size = V3(0.4, 0.06, 1.5), Color = GOLD, Material = Enum.Material.Neon, Transparency = 0.1, CFrame = CFrame.lookAt(b + V3(0, 0.03, 0), b + weg + V3(0, 0.03, 0)) })
					tween(f, 1.8, { Transparency = 1, Color = TIEF }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
					Debris:AddItem(f, 1.85)
				end
			end
			H.staub(boden(root.Position) - weg, 3, 5, 16)
		end
		if t > z.roll then for _, x in spuren do if x:IsA("Trail") then x.Enabled = false end end end
		if t > z.ende or not root.Parent then
			RunService:UnbindFromRenderStep(schluessel)
			for _, x in spuren do x:Destroy() end
			Debris:AddItem(halter, 1.5)
		end
	end)
end

function B.abgrund(ort, blick, m)
	B.filter()
	local V = Posen.zeiten.Verdammt
	local quer = blick:Cross(Vector3.yAxis)
	local b = boden(ort)
	local halter = neu("Folder", cam, { Name = "Abgrund" })
	local loch = teil({ Shape = Enum.PartType.Cylinder, Material = Enum.Material.SmoothPlastic, Color = Color3.new(), Size = V3(0.08, 0.1, 0.1), CFrame = CF(b + V3(0, 0.05, 0)) * ANG(0, 0, rad(90)) })
	loch.Parent = halter
	local rand = B.tafel(halter, 0.1, CF(b + V3(0, 0.2, 0)) * FLACHCF, BILD.ring, GOLD, 3.5)
	local netz = B.tafel(halter, 0.1, CF(b + V3(0, 0.14, 0)) * FLACHCF, BILD.risse, WEISS, 2.4)
	local siegel = B.tafel(halter, 0.1, CF(b + V3(0, 0.24, 0)) * FLACHCF, BILD.siegel, TIEF, 2.5)
	local rauchTeil, rauch = B.funken(halter, V3(5, 0.5, 5), "rbxasset://textures/particles/smoke_main.dds", { Color = ColorSequence.new(RGB(16, 8, 14)), LightEmission = 0, LightInfluence = 0, Size = NumberSequence.new(1.6, 4), Transparency = zahl({ 0, 1 }, { 0.2, 0.35 }, { 1, 1 }), Lifetime = NumberRange.new(0.8, 1.7), Speed = NumberRange.new(2, 6), SpreadAngle = Vector2.new(25, 25), Rotation = NumberRange.new(0, 360) })
	rauchTeil.CFrame = CF(b)
	local ketten = {}
	for i, e in { { "RightLowerArm", quer * 4.4 + blick }, { "LeftLowerArm", -quer * 4.4 + blick }, { "UpperTorso", -blick * 4.6 }, { "RightLowerLeg", blick * 4.2 + quer * 2 }, { "LeftLowerLeg", blick * 4.2 - quer * 2 } } do
		ketten[i] = { an = e[1], fuss = b + e[2] * 0.92, tief = b + e[2] * 0.4 - V3(0, 5, 0), g = glieder(halter, 9, 0.5), hoch = V3(0, 6 + i % 3 * 2, 0), glanz = B.strahl(halter, b, b, 0, 0, GOLD, 0.3, 2) }
	end
	local licht = neu("PointLight", loch, { Color = GOLD, Range = 22, Brightness = 0 })
	Klang.ton("KetteZug", 1.6, 0.8, b, 3) Klang.ton("FelsRiss", 1.6, 0.7, b, 3)
	task.delay(V.ketten, function() Klang.ton("KetteSchlag", 1.8, 0.8, b, 3) Klang.ton("Wucht", 1.4, 0.6, b, 2) end)
	task.delay(V.sinkt, function() Klang.ton("Grollen", 1.8, 0.45, b, 4) Klang.ton("KetteRasseln", 1.2, 0.8, b, 2) end)
	task.delay(V.zu, function() Klang.ton("Einschlag", 1.6, 0.6, b, 3) Klang.ton("Wucht", 1.8, 0.4, b, 3) B.bodenring(b + V3(0, 0.3, 0), 34, 0.7) H.staub(b, 22, 4, 22) end)
	local ab = os.clock()
	local key = "Abgrund" .. ab
	RunService:BindToRenderStep(key, Enum.RenderPriority.Last.Value + 1, function()
		local t = os.clock() - ab
		local auf = sanft((t - 0.5) / 0.7) * (1 - sanft((t - V.zu + 0.25) / 0.25))
		local g = math.max(0.1, 8.2 * auf)
		loch.Size = V3(0.08, g, g)
		rand.p.Size = V3(g * 1.2, g * 1.2, 0.05)
		local n = 13 * sanft(t / 0.8)
		netz.p.Size = V3(n + 0.1, n + 0.1, 0.05)
		netz.klar(sanft((t - V.zu) / 0.7))
		siegel.p.Size = V3(g * 1.5, g * 1.5, 0.05)
		siegel.dreh(t * 40)
		siegel.klar(1 - auf * 0.8)
		rauch.Rate = auf > 0.4 and 26 or 0
		licht.Brightness = auf * 2.4
		local teile, lagen = {}, {}
		for i, k in ketten do
			local p = m.Parent and m:FindFirstChild(k.an)
			local x = clamp((t - 0.42 - i * 0.03) / (V.ketten - 0.45), 0, 1)
			if not p or x <= 0 or t > V.zu then for _, gl in k.g do table.insert(teile, gl) table.insert(lagen, WEG) end k.glanz.breit(0, 0) continue end
			local ziel = p.Position
			local fest = sanft((t - V.ketten) / 0.2)
			local a = k.fuss:Lerp(k.tief, sanft((t - V.sinkt) / 0.8))
			local bz = G.bezier(a, (a + k.hoch):Lerp(a:Lerp(ziel, 0.33), fest), (ziel + V3(0, 5, 0)):Lerp(a:Lerp(ziel, 0.66), fest), ziel)
			lege(k.g, bz, x, teile, lagen)
			k.glanz.setze(a, bz(x)) k.glanz.breit(1.1, 0.8)
		end
		G.bewege(teile, lagen)
		if t > V.zu + 1.4 then RunService:UnbindFromRenderStep(key) halter:Destroy() end
	end)
end

---------------------------------------------------------------- Flüche zerfallen zu goldenem Staub
function B.staub(m, boss)
	local root = m:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local ort = root.Position
	B.aufblitzen(ort, BILD.stern, 16, 0.6)
	B.aufblitzen(ort, BILD.schein, 13, 0.5, GOLD)
	Klang.ton("Schimmer", 1.3, 0.8, ort, 3) Klang.ton("SchuppenBruch", 1.3, 0.6, ort, 2)
	local s = B.strahl(cam, ort + V3(0, 90, 0), ort - V3(0, 4, 0), 7, 9, HELL, zahl({ 0, 1 }, { 0.6, 0.35 }, { 1, 0.6 }), 3)
	local ab = os.clock()
	local c c = RunService.RenderStepped:Connect(function() local x = (os.clock() - ab) / 1 if x >= 1 then c:Disconnect() s.p:Destroy() return end s.breit(7 * (1 - x), 9 * (1 - x)) end)
	if boss then return end
	local teile = {}
	for _, p in m:GetDescendants() do if p:IsA("BasePart") and p.Transparency < 0.9 and p.Name ~= "HumanoidRootPart" then table.insert(teile, p) end end
	table.sort(teile, function(a, b) return a.Position.Y > b.Position.Y end) -- von oben nach unten
	for i, p in teile do
		local wann = i / #teile * 0.85
		if i % math.max(1, math.floor(#teile / 26)) == 0 then
			task.delay(wann, function()
				if not p.Parent then return end
				local t, e = B.funken(cam, p.Size, nil, { Color = ColorSequence.new(HELL, RGB(120, 90, 50)), Size = zahl({ 0, 0.5 }, { 1, 0 }), Lifetime = NumberRange.new(0.7, 1.8), Speed = NumberRange.new(1, 5), Acceleration = V3(math.random() * 6 - 3, 7, math.random() * 6 - 3), SpreadAngle = Vector2.new(180, 180) })
				t.CFrame = p.CFrame
				e:Emit(16)
				Debris:AddItem(t, 2)
			end)
		end
		task.delay(wann, function() if p.Parent then p.Material, p.Color = NEON, GOLD tween(p, 0.22, { LocalTransparencyModifier = 1 }) end end)
	end
end

task.spawn(function()
	local l = {}
	for _, v in BILD do table.insert(l, neu("ImageLabel", nil, { Image = v })) end
	for _, id in { Klang.Musik.Guidance, Klang.Ton.Chor, Klang.Ton.Schlag } do table.insert(l, neu("Sound", nil, { SoundId = "rbxassetid://" .. id })) end
	table.insert(l, GLIED)
	game:GetService("ContentProvider"):PreloadAsync(l)
end)
return B
