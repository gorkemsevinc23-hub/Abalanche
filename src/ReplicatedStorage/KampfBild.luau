-- Alles, was man im Nahkampf sieht und hoert: Klingenbahnen, Funken, Druckwellen, Blut, Bodenrisse, Kamerastoesse (nur im Client)
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local RS = script.Parent
local Cfg = require(RS:WaitForChild("KampfConfig"))
local KP = require(RS:WaitForChild("KampfPosen"))
local TEILE = RS:WaitForChild("KampfTeile")
local V3, CF, rad, sin, cos, clamp, min, max = Vector3.new, CFrame.new, math.rad, math.sin, math.cos, math.clamp, math.min, math.max
local ich = game:GetService("Players").LocalPlayer
local B = {}
local WEISS, STAHL, BLAU, ROT, GOLD = Color3.new(1, 1, 1), Color3.fromRGB(196, 208, 226), Color3.fromRGB(70, 170, 255), Color3.fromRGB(200, 14, 22), Color3.fromRGB(255, 196, 96)
local BLUT, BLUTHELL = Color3.fromRGB(88, 3, 1), Color3.fromRGB(150, 9, 6)
local function zufall(a, b) return a + math.random() * (b - a) end
local function kugel() local v = V3(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) return v.Magnitude > 0.01 and v.Unit or Vector3.yAxis end

local ordner
local function halter()
	if not ordner or not ordner.Parent then ordner = Instance.new("Folder") ordner.Name, ordner.Parent = "KampfBild", workspace.CurrentCamera end
	return ordner
end
local function weit(pos) return (workspace.CurrentCamera.CFrame.Position - pos).Magnitude end
local function teil(name, p)
	local t = name and TEILE[name]:Clone() or Instance.new("Part")
	t.Anchored, t.CanCollide, t.CanQuery, t.CanTouch, t.CastShadow = true, false, false, false, false
	for k, v in p do t[k] = v end
	t.Parent = halter()
	return t
end
B.teil = teil

---------------------------------------------------------------- Zeitleiste: alle Effekte in einer Schleife
local laufend = {}
local function lauf(dauer, f, ende) table.insert(laufend, { start = os.clock(), dauer = dauer, f = f, ende = ende }) end
B.lauf = lauf
local function auf(x) return 1 - (1 - x) ^ 3 end

---------------------------------------------------------------- Klang (Pro Sound Effects)
local KLANG = {
	Hieb = { 9120742716, 9120742729, 9120742710, 9120742903 }, HiebSchwer = { 9120728815, 9120728883, 9120729007 }, Sirren = { 9119076916, 9119076600, 9119076918 }, Zischen = { 9119749145 },
	Schnitt = { 9125619646, 9125619670, 9125619811 }, Fleisch = { 9116485156, 9116485130, 9116485127, 9114482141, 9114482566 }, Stich = { 9116197520, 9116197517, 9116486472, 9116486279 }, Spritz = { 9113464577, 9113464573 },
	Faust = { 9117969584, 9117969687, 9117969717, 9117969878, 9117969892, 9117969990 }, FaustSchwer = { 9118167124, 9117970227, 9117970193 },
	Block = { 9119747120, 9119747138, 9119747163, 9119746592 }, Parade = { 9119072660, 9119072674 }, Bruch = { 9116679195, 9119074309 }, Kratzen = { 9119748381, 9119748082 },
	Stoff = { 9113819689, 9113819190, 9113824230 }, Aufschlag = { 9113470178, 9125404320 },
}
function B.ton(name, pos, laut, tempo, lang)
	if weit(pos) > 130 then return end
	local a = Instance.new("Attachment")
	a.WorldPosition, a.Parent = pos, workspace.Terrain
	local s = Instance.new("Sound")
	local l = KLANG[name]
	s.SoundId, s.Volume, s.PlaybackSpeed = "rbxassetid://" .. l[math.random(#l)], laut or 0.7, (tempo or 1) * zufall(0.93, 1.07)
	s.RollOffMinDistance, s.RollOffMaxDistance, s.RollOffMode, s.Parent = 10, 140, Enum.RollOffMode.InverseTapered, a
	s:Play()
	Debris:AddItem(a, lang or 3)
	return s
end
task.spawn(function()
	local l = {}
	for _, t in KLANG do for _, id in t do local s = Instance.new("Sound") s.SoundId = "rbxassetid://" .. id table.insert(l, s) end end
	game:GetService("ContentProvider"):PreloadAsync(l)
end)

---------------------------------------------------------------- Strahlen auf Boden und Waende
local filter = RaycastParams.new()
filter.FilterType, filter.RespectCanCollide, filter.IgnoreWater = Enum.RaycastFilterType.Exclude, true, false
local filterAb = 0
local function strahl(von, weg)
	if os.clock() > filterAb then
		filterAb = os.clock() + 0.7
		local l = CollectionService:GetTagged("Kaempfer")
		table.insert(l, workspace.CurrentCamera)
		for _, n in { "Pferdekoerper", "Pferde", "Jagdtiere", "KampfBild" } do local f = workspace:FindFirstChild(n) if f then table.insert(l, f) end end
		filter.FilterDescendantsInstances = l
	end
	return workspace:Raycast(von, weg, filter)
end
B.strahl = strahl
local function bodenFarbe(hit)
	if hit.Instance == workspace.Terrain then local ok, f = pcall(function() return workspace.Terrain:GetMaterialColor(hit.Material) end) if ok then return f end return Color3.fromRGB(110, 96, 78) end
	return hit.Instance.Color
end

---------------------------------------------------------------- Teilchen
local HERZ, RAUCH = "rbxasset://textures/particles/sparkles_main.dds", "rbxasset://textures/particles/smoke_main.dds"
local function stoss(pos, richtung, p, anzahl)
	local a = Instance.new("Attachment")
	a.Parent = workspace.Terrain
	a.WorldCFrame = CFrame.lookAt(pos, pos + (richtung.Magnitude > 0.01 and richtung or Vector3.yAxis))
	local e = Instance.new("ParticleEmitter")
	e.Enabled, e.EmissionDirection = false, Enum.NormalId.Front
	for k, v in p do e[k] = v end
	e.Parent = a
	e:Emit(anzahl)
	Debris:AddItem(a, e.Lifetime.Max + 0.2)
end
B.stoss = stoss
-- lange, duenne Funken, die in Flugrichtung liegen
local function funken(pos, richtung, farbe, anzahl, tempo, streuung, gross)
	gross = gross or 1
	stoss(pos, richtung, { Texture = HERZ, Color = ColorSequence.new(WEISS, farbe), LightEmission = 1, LightInfluence = 0, Orientation = Enum.ParticleOrientation.VelocityParallel,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.34 * gross), NumberSequenceKeypoint.new(1, 0.06) }), Squash = NumberSequence.new(1.6, 2.4), Speed = NumberRange.new(tempo * 0.35, tempo), Lifetime = NumberRange.new(0.18, 0.55),
		SpreadAngle = Vector2.new(streuung or 35, streuung or 35), Acceleration = V3(0, -70, 0), Drag = 1.6, Brightness = 5 }, anzahl)
end
B.funken = funken
local function staub(pos, farbe, anzahl, tempo, gross, richtung, streuung)
	stoss(pos, richtung or Vector3.yAxis, { Texture = RAUCH, Color = ColorSequence.new(farbe:Lerp(WEISS, 0.28)), LightEmission = 0, LightInfluence = 1,
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5 * gross), NumberSequenceKeypoint.new(0.3, 1.5 * gross), NumberSequenceKeypoint.new(1, 2.6 * gross) }), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) }),
		Speed = NumberRange.new(tempo * 0.3, tempo), Lifetime = NumberRange.new(0.4, 0.95), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60), SpreadAngle = Vector2.new(streuung or 80, streuung or 80), Drag = 4, Acceleration = V3(0, 1.5, 0) }, anzahl)
end
B.staub = staub
local function licht(pos, farbe, weite, kraft, dauer)
	local a = Instance.new("Attachment")
	a.WorldPosition, a.Parent = pos, workspace.Terrain
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = farbe, weite, kraft, false, a
	TweenService:Create(l, TweenInfo.new(dauer, Enum.EasingStyle.Quad), { Brightness = 0 }):Play()
	Debris:AddItem(a, dauer + 0.05)
end
B.licht = licht
-- Strahl: schmaler Leuchtstreifen, der aufblitzt und verschwindet
local function strich(pos, richtung, laenge, dicke, farbe, dauer, wandert)
	local p = teil(nil, { Material = Enum.Material.Neon, Color = farbe, Size = V3(1, 1, 1), CFrame = CFrame.lookAt(pos, pos + richtung) })
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType, mesh.Scale, mesh.Parent = Enum.MeshType.Sphere, V3(dicke, dicke, laenge * 0.3), p
	local basis = p.CFrame
	lauf(dauer, function(x)
		local a = auf(x)
		mesh.Scale = V3(dicke * (1 - x), dicke * (1 - x), laenge * (0.3 + 0.7 * a))
		if wandert then p.CFrame = basis * CF(0, 0, -wandert * a) end
	end, function() p:Destroy() end)
	return p
end
B.strich = strich
-- Einschlagstern: Zacken in alle Richtungen quer zur Blickrichtung
local function stern(pos, farbe, gross, zacken)
	local cam = workspace.CurrentCamera.CFrame
	local r, o = cam.RightVector, cam.UpVector
	local w0 = math.random() * 3
	pos -= cam.LookVector * 0.6
	zacken = zacken or 7
	for i = 1, zacken do
		local w = w0 + i / zacken * math.pi * 2 + zufall(-0.2, 0.2)
		local d = r * cos(w) + o * sin(w)
		local l = gross * zufall(0.55, 1.25)
		strich(pos + d * l * 0.42, d, l, 0.13 * gross ^ 0.5, i % 2 == 0 and WEISS or farbe, zufall(0.13, 0.24), l * 0.35)
	end
end
B.stern = stern
-- flacher Ring (normale = wohin er zeigt)
local function ring(pos, normale, farbe, von, bis, dauer, name, durch)
	local x = normale.Unit
	local y = math.abs(x.Y) > 0.9 and Vector3.zAxis or Vector3.yAxis
	y = (y - x * y:Dot(x)).Unit
	local cf = CFrame.fromMatrix(pos, x, y)
	local p = teil(name or "Ring", { Color = farbe, CFrame = cf, Size = V3(0.06, von * 2, von * 2), Transparency = durch or 0.25 })
	lauf(dauer, function(t)
		local g = (von + (bis - von) * auf(t)) * 2
		p.Size = V3(0.06, g, g)
		p.Transparency = (durch or 0.25) + (1 - (durch or 0.25)) * t
	end, function() p:Destroy() end)
end
B.ring = ring

---------------------------------------------------------------- Blut: echte Tropfen, die fliegen, landen und Flecken machen
local tropfen, flecken, fleckNr = {}, {}, 0
local function fleck(pos, normale, gross, laeuft)
	fleckNr = fleckNr % 90 + 1
	if flecken[fleckNr] then flecken[fleckNr]:Destroy() end
	local x = normale
	local y = math.abs(x.Y) > 0.9 and Vector3.zAxis or Vector3.yAxis
	y = (y - x * y:Dot(x)).Unit
	local p = teil("Klecks" .. math.random(4), {})
	local mass = p.Size * V3(0, 1, 1) / 14 * gross
	local dreh = CFrame.Angles(laeuft and 0 or math.random() * 6.3, 0, 0)
	p.CFrame = CFrame.fromMatrix(pos + normale * (0.012 + fleckNr * 0.0005), x, y) * dreh
	p.Size = V3(0.02, mass.Y * 0.4, mass.Z * 0.4)
	p.Color = BLUT:Lerp(BLUTHELL, math.random() * 0.25)
	flecken[fleckNr] = p
	-- breitet sich aus; an der Wand laeuft es herunter
	TweenService:Create(p, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { Size = V3(0.02, mass.Y, mass.Z) }):Play()
	if laeuft and gross > 0.5 then
		local n = teil(nil, { Color = p.Color, Material = Enum.Material.Fabric, Size = V3(0.02, 0.1, 0.07), CFrame = CFrame.fromMatrix(pos + normale * 0.02, x, y) })
		local l = zufall(0.6, 1.8)
		TweenService:Create(n, TweenInfo.new(zufall(1.5, 3)), { Size = V3(0.02, l, 0.07), CFrame = n.CFrame * CF(0, -l / 2, 0) }):Play()
		task.delay(13, function() TweenService:Create(n, TweenInfo.new(2), { Transparency = 1 }):Play() end)
		Debris:AddItem(n, 15.2)
	end
	task.delay(16, function()
		if p.Parent then TweenService:Create(p, TweenInfo.new(3), { Transparency = 1, Color = Color3.fromRGB(50, 4, 6) }):Play() Debris:AddItem(p, 3.1) end
	end)
end
B.fleck = fleck
local function blutTropfen(pos, v, gross)
	if #tropfen > 170 then return end
	local p = teil(nil, { Color = BLUT:Lerp(BLUTHELL, math.random()), Material = Enum.Material.Fabric, Reflectance = 0.08, Size = V3(1, 1, 1) })
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType, mesh.Scale, mesh.Parent = Enum.MeshType.Sphere, V3(gross, gross, gross), p
	p.CFrame = CF(pos)
	table.insert(tropfen, { p = p, mesh = mesh, ort = pos, v = v, g = gross, alt = 0 })
end
-- richtung = Hauptrichtung, faecher = zweite Achse, entlang der es auffaechert (die Schnittlinie)
function B.blut(pos, richtung, menge, tempo, faecher)
	if not Cfg.Blut then funken(pos, richtung, GOLD, menge, tempo, 40) return end
	if weit(pos) > 110 then return end
	richtung = richtung.Magnitude > 0.01 and richtung.Unit or Vector3.yAxis
	for _ = 1, menge do
		local f = faecher and faecher * zufall(-0.75, 0.75) or Vector3.zero
		local v = (richtung + f + kugel() * 0.42).Unit * tempo * zufall(0.3, 1.1) + V3(0, zufall(1, 7), 0)
		blutTropfen(pos + (faecher and faecher * zufall(-0.6, 0.6) or kugel() * 0.25), v, zufall(0.07, 0.2) * (math.random() < 0.12 and 1.9 or 1))
	end
	-- feiner Nebel dazu
	stoss(pos, richtung, { Texture = RAUCH, Color = ColorSequence.new(BLUTHELL, BLUT), LightEmission = 0, LightInfluence = 0.7, Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1.9) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) }), Speed = NumberRange.new(tempo * 0.2, tempo * 0.6), Lifetime = NumberRange.new(0.2, 0.42), SpreadAngle = Vector2.new(28, 28), Rotation = NumberRange.new(0, 360), Drag = 5, Acceleration = V3(0, -12, 0) }, math.ceil(menge * 0.4))
end
function B.lache(pos, gross) local h = strahl(pos + V3(0, 1, 0), V3(0, -8, 0)) if h and Cfg.Blut then fleck(h.Position, h.Normal, gross, false) end end

---------------------------------------------------------------- Boden: Risse, Brocken, Staub
function B.boden(pos, kraft, farbe, richtung)
	local h = strahl(pos + V3(0, 2.5, 0), V3(0, -8, 0))
	if not h then return end
	local o, n, bf = h.Position, h.Normal, bodenFarbe(h)
	if weit(o) > 140 then return end
	ring(o + n * 0.12, n, farbe or bf:Lerp(WEISS, 0.55), 0.6, 5.5 * kraft, 0.34, "Ring", 0.35)
	staub(o, bf, math.floor(14 * kraft), 20 * kraft, 1.1 * kraft, n, 86)
	local vor = richtung and (richtung - n * richtung:Dot(n)) or Vector3.zero
	local w0 = math.random() * 6
	local x = (math.abs(n.Y) > 0.9 and Vector3.xAxis or Vector3.yAxis):Cross(n).Unit
	local z = n:Cross(x)
	local dunkel = bf:Lerp(Color3.new(), 0.72)
	for i = 1, math.floor(5 + 3 * kraft) do
		local w = w0 + i / math.floor(5 + 3 * kraft) * 6.283 + zufall(-0.3, 0.3)
		local d = (x * cos(w) + z * sin(w) + vor * 0.7).Unit
		local ort, l = o, zufall(1, 1.9) * kraft
		for k = 1, 3 do -- gezackter Riss aus drei Stuecken
			local ziel = ort + d * l
			local c = teil(nil, { Color = dunkel, Material = Enum.Material.Slate, Size = V3(0.26 / k * kraft, 0.03, 0.1), CFrame = CFrame.lookAt((ort + ziel) / 2 + n * 0.015, ziel + n * 0.015, n) })
			TweenService:Create(c, TweenInfo.new(0.05 * k), { Size = V3(0.26 / k * kraft, 0.03, l * 1.05) }):Play()
			task.delay(6 + k * 0.4, function() TweenService:Create(c, TweenInfo.new(1.4), { Transparency = 1 }):Play() end)
			Debris:AddItem(c, 9)
			ort = ziel
			d = (d + (x * zufall(-1, 1) + z * zufall(-1, 1)) * 0.55).Unit
			l *= 0.72
		end
	end
	for _ = 1, math.floor(9 * kraft) do
		local g = zufall(0.14, 0.5) * kraft ^ 0.5
		local st = teil(nil, { Color = bf:Lerp(Color3.new(), zufall(0.05, 0.4)), Material = Enum.Material.Slate, Size = V3(g, g * zufall(0.6, 1), g * zufall(0.7, 1.2)) })
		local v = (kugel() * V3(1, 0, 1) * zufall(4, 13) + vor * 7) * kraft ^ 0.5 + n * zufall(12, 26) * kraft ^ 0.5
		local dr, rot, start = kugel() * zufall(4, 14), CFrame.Angles(math.random() * 6, math.random() * 6, 0), o + n * 0.2
		lauf(zufall(0.7, 1.1), function(t, dt, alt)
			local p = start + v * alt - V3(0, 45, 0) * alt * alt
			if p.Y < o.Y - 0.1 and alt > 0.15 then p = V3(p.X, o.Y - 0.1, p.Z) end
			st.CFrame = CF(p) * CFrame.fromEulerAnglesXYZ(dr.X * alt, dr.Y * alt, dr.Z * alt) * rot
			st.Transparency = t > 0.75 and (t - 0.75) * 4 or 0
		end, function() st:Destroy() end)
	end
	local cam = weit(o)
	if cam < 60 then B.kamera(0, 0.9 * kraft * (1 - cam / 60), 0, 0.5 * kraft * (1 - cam / 60)) end
end

---------------------------------------------------------------- Kamera: gerichtete Stoesse mit Feder statt Rauschen
local feder = { x = V3(), v = V3() } -- Nicken, Gieren, Rollen in Grad
local beben = 0
function B.kamera(gier, nick, roll, zittern)
	feder.v += V3(nick, gier, roll) * 34
	beben = min(1.6, beben + (zittern or 0))
end
RunService:BindToRenderStep("KampfKamera", Enum.RenderPriority.Camera.Value + 2, function(dt)
	dt = min(dt, 0.05)
	local r = math.ceil(dt * 120)
	for _ = 1, r do
		feder.v += (-feder.x * 420 - feder.v * 24) * dt / r
		feder.x += feder.v * dt / r
	end
	if feder.x.Magnitude < 0.004 and beben < 0.01 then return end
	beben = max(0, beben - dt * 3.4)
	local t, k = os.clock() * 34, beben * beben
	local cam = workspace.CurrentCamera
	if Cfg.Wackeln == 0 then return end
	cam.CFrame *= CFrame.Angles(rad(feder.x.X + math.noise(t, 1) * 1.9 * k), rad(feder.x.Y + math.noise(t, 7) * 1.9 * k), rad(feder.x.Z + math.noise(t, 13) * 3 * k))
end)

---------------------------------------------------------------- Farben der Waffe
local function farben(m)
	if (tonumber(m:GetAttribute("BlutWaffe")) or 0) > workspace:GetServerTimeNow() or m:GetAttribute("BlutWaffe") == true then return Color3.fromRGB(255, 40, 46), Color3.fromRGB(150, 0, 8) end
	if m:GetAttribute("Geladen") then return Color3.fromRGB(190, 232, 255), BLAU end
	return WEISS, STAHL
end
local function waffe(m) return m:FindFirstChild("Speer") or m:FindFirstChild("Fluchkatana") or m:FindFirstChild("Fluchklinge") or m:FindFirstChild("Jagdmesser") or m:FindFirstChild("Katana") end

---------------------------------------------------------------- Schwung
-- Bahn der Schneide als Sichel in der Ebene des Schnitts, dazu Spur an der Klinge
local function klingenspur(m)
	local w = waffe(m)
	local k = w and w:FindFirstChild("Klinge")
	if not k then return nil end
	local e = k:FindFirstChild("KampfSpurA")
	if e then return e, k:FindFirstChild("KampfSpurB") end
	local alt = k:FindFirstChild("Schnitt") if alt then alt.Enabled = false end
	local l = k.Size.Z / 2
	local function at(z) local a = Instance.new("Attachment") a.Position, a.Parent = V3(0, 0, z), k return a end
	local function spur(name, a, b, leben, durch, breit)
		local t = Instance.new("Trail")
		t.Name, t.Attachment0, t.Attachment1, t.Lifetime, t.LightEmission, t.LightInfluence, t.FaceCamera, t.MinLength, t.Enabled = name, a, b, leben, 1, 0, false, 0.02, false
		t.Transparency, t.WidthScale, t.Parent = NumberSequence.new({ NumberSequenceKeypoint.new(0, durch), NumberSequenceKeypoint.new(0.5, durch + (1 - durch) * 0.45), NumberSequenceKeypoint.new(1, 1) }), NumberSequence.new(1, breit), k
		return t
	end
	return spur("KampfSpurA", at(l), at(-l - 0.55), 0.17, 0.35, 0.35), spur("KampfSpurB", at(-l - 0.2), at(-l - 0.6), 0.26, 0, 0.1)
end
local HELL = { KL1 = 1.4, KL2 = 1.4, KL4 = 1.8, ML1 = 1, ML2 = 1, ML3 = 1.15, ML4 = 1.2, MSchwer = 1.45, SL2 = 1.75, SL3 = 1.85, SL4 = 1.8 }
local SPEEREBENE = { SL2 = { { -120, 6 }, { 0, -4 } }, SL3 = { { -120, 4 }, { 0, -4 } }, SL4 = { { 0, 130 }, { 0, -10 } } }
local function sichel(m, a, clip, root)
	local gross = HELL[a]
	local paar = clip.schnitt or SPEEREBENE[a]
	if not gross or not paar then return end
	local von, zu = KP.richt(paar[1][1], paar[1][2]), KP.richt(paar[2][1], paar[2][2])
	local n = von:Cross(zu)
	if n.Magnitude < 0.05 then return end
	n = n.Unit
	local hell, satt = farben(m)
	local r = 4.3 * gross
	local ort = V3(0.15, a:sub(2) == "L4" and -0.6 or 0.1, a == "ML4" and -1.9 or a == "SL4" and -1.4 or -0.8)
	for i = 1, 2 do
		local p = teil(i == 1 and "Sichel" or "SichelSchmal", { Color = i == 1 and satt or hell, Transparency = 1, Material = Enum.Material.Neon })
		local mitte, mass = p:GetAttribute("Mitte"), p:GetAttribute("Mass")
		local basis = CFrame.fromMatrix(Vector3.zero, n, (-zu):Cross(n).Unit, -zu)
		if (basis.LookVector - zu).Magnitude > 0.2 then basis = CFrame.fromMatrix(Vector3.zero, n, zu:Cross(n).Unit, -zu) end
		local fein = a:sub(1, 2) == "KL"
		local dauer = fein and (i == 1 and 0.29 or 0.25) or i == 1 and 0.24 or 0.2
		lauf(dauer, function(x)
			if not root.Parent then return end
			local s = r / 10 * (0.82 + 0.3 * auf(x)) * (i == 1 and 1 or 1.03)
			local w = CFrame.fromAxisAngle(n, -0.95 + 1.55 * auf(min(1, x * 1.5)))
			local d = i == 1 and 1 - x or (1 - x) ^ 0.6
			p.Size = V3(i == 1 and 0.05 or fein and 0.05 or 0.09, mass.Y * s, mass.Z * s * d)
			p.CFrame = root.CFrame * CF(ort) * w * basis * CF(0, 0, mitte.Z * s - mass.Z * s * (1 - d) / 2)
			p.Transparency = i == 1 and (fein and 0.68 + 0.32 * x or 0.45 + 0.55 * x) or clamp((x - 0.35) / 0.65, 0, 1)
		end, function() p:Destroy() end)
	end
end
local function lanze(m, root, stark) -- Stoss: Luftkegel und Strahl nach vorn
	local hell, satt = farben(m)
	local vor = root.CFrame.LookVector
	local ab = root.Position + V3(0, -0.1, 0) + vor * 5
	strich(ab, vor, stark and 15 or 9, stark and 0.34 or 0.2, hell, 0.2, stark and 7 or 4)
	for i = 1, stark and 4 or 2 do
		task.delay((i - 1) * 0.025, function() ring(ab + vor * (i * 2.3 - 1), vor, i % 2 == 1 and hell or satt, 0.35, (stark and 2.9 or 1.7) - i * 0.25, 0.24, "RingDuenn", 0.2) end)
	end
end
local function faustspur(m, name)
	local p = m:FindFirstChild(name)
	if not p then return end
	local t = p:FindFirstChild("FaustSpur")
	if not t then
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position, a.Parent, b.Parent = V3(0, 0.34, 0), V3(0, -0.34, 0), p, p
		t = Instance.new("Trail")
		t.Name, t.Attachment0, t.Attachment1, t.Lifetime, t.LightEmission, t.FaceCamera, t.Enabled = "FaustSpur", a, b, 0.16, 0.9, true, false
		t.Transparency, t.WidthScale, t.Color, t.Parent = NumberSequence.new(0.35, 1), NumberSequence.new(1, 0.15), ColorSequence.new(Color3.fromRGB(236, 240, 250), Color3.fromRGB(150, 170, 200)), p
	end
	return t
end
local FAEUSTE = { L1 = "LeftHand", L2 = "RightHand", L3 = "LeftHand", L4 = "RightFoot", Schwer = "RightHand", LB1 = "RightHand", LB2 = "RightFoot" }
function B.schwung(m)
	local a = m:GetAttribute("Aktion") or ""
	local daten, clip = Cfg.Angriffe[a], KP.clips[a]
	local root = m:FindFirstChild("HumanoidRootPart")
	if not daten or not clip or not root or weit(root.Position) > 130 then return end
	local tempo = m:GetAttribute("SchlagTempo") or 1
	local start = m:GetAttribute("AktionStart")
	local schon = workspace:GetServerTimeNow() - (start or 0)
	local function bei(t, f) task.delay(max(0, t * tempo - schon), function() if m.Parent and m:GetAttribute("Aktion") == a and m:GetAttribute("AktionStart") == start then f() end end) end
	local hit = daten.treffer
	local eigen = m == ich.Character
	local schwer = daten.wucht
	local hell, satt = farben(m)
	if clip.speer or clip.basis or clip.start == KP.klinge then
		local s1, s2 = klingenspur(m)
		if s1 then
			s1.Color, s2.Color = ColorSequence.new(hell, satt), ColorSequence.new(hell)
			-- bei Hieben zeichnet die Sichel den Bogen, die Spur ist nur ein Hauch dahinter
			local bogen = HELL[a] ~= nil
			s1.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, bogen and 0.7 or 0.3), NumberSequenceKeypoint.new(1, 1) })
			bei(hit - (clip.fluss and 0.085 or 0.075), function() s1.Enabled, s2.Enabled = true, not bogen end)
			task.delay(max(0, (hit + (clip.fluss and 0.15 or 0.13)) * tempo - schon), function() s1.Enabled, s2.Enabled = false, false end)
		end
		bei(hit - 0.05, function()
			if a == "SL1" or a == "SSchwer" or a == "KL3" then lanze(m, root, a == "SSchwer") else sichel(m, a, clip, root) end
			B.ton(schwer and "HiebSchwer" or "Hieb", root.Position, schwer and 1 or 0.7, clip.speer and 0.85 or schwer and 0.8 or 1.1)
			if schwer or a == "ML3" then B.ton("Zischen", root.Position, 0.55, schwer and 0.8 or 1) end
			if eigen then -- die Kamera geht mit dem Hieb mit
				local z = clip.schnitt and KP.richt(clip.schnitt[2][1], clip.schnitt[2][2]) - KP.richt(clip.schnitt[1][1], clip.schnitt[1][2]) or V3(0, 0, -1)
				B.kamera(-z.X * (schwer and 0.9 or 0.5), z.Y * (schwer and 0.8 or 0.4), -z.X * (schwer and 1.6 or 0.8), 0)
			end
			-- Schneide am Boden: Funken und Kratzer
			local w = waffe(m)
			local k = w and w:FindFirstChild("Klinge")
			if k then
				local zuletzt = 0
				lauf(0.16 * tempo, function()
					if os.clock() - zuletzt < 0.02 or not k.Parent then return end
					zuletzt = os.clock()
					local oben, spitze = k.CFrame * V3(0, 0, k.Size.Z / 2), k.CFrame * V3(0, 0, -k.Size.Z / 2 - 0.5)
					local h = strahl(oben, (spitze - oben) * 1.12)
					if h then funken(h.Position, h.Normal + root.CFrame.LookVector, GOLD, 5, 26, 40, 0.8) if math.random() < 0.3 then B.ton("Kratzen", h.Position, 0.25, 1.5, 0.35) end end
				end)
			end
		end)
	else
		local t = faustspur(m, FAEUSTE[a])
		if t then
			bei(hit - 0.09, function() t.Enabled = true end)
			task.delay(max(0, (hit + 0.09) * tempo - schon), function() t.Enabled = false end)
		end
		bei(hit - 0.05, function()
			B.ton("HiebSchwer", root.Position, schwer and 0.95 or 0.5, schwer and 0.85 or 1.25)
			local vor = root.CFrame.LookVector
			if schwer then for i = 1, 3 do ring(root.Position + V3(0, a == "L4" and -0.8 or 0.1, 0) + vor * (2 + i * 0.9), vor, WEISS, 0.4, 2.4 - i * 0.35, 0.22, "RingDuenn", 0.35) end end
			if eigen then B.kamera(a == "L2" and 0.5 or a == "L3" and -0.7 or 0, schwer and -0.7 or -0.25, a == "L3" and 1 or a == "L2" and -0.8 or 0, 0) end
		end)
	end
	-- der Fuss tritt auf
	bei(hit - 0.02, function()
		local v = KP.zahlen(clip, hit, "FR")
		local l = KP.zahlen(clip, hit, "FL")
		if not v or not l then return end
		if l[2] < v[2] then v = l end
		local h = strahl(root.CFrame * V3(v[1], -1, v[2]), V3(0, -5, 0))
		if h then staub(h.Position, bodenFarbe(h), schwer and 10 or 4, schwer and 14 or 8, schwer and 0.9 or 0.55, -root.CFrame.LookVector + V3(0, 0.5, 0), 60) end
	end)
	-- schwere Schlaege: Aufladen, Glanz auf der Schneide, dann der Einschlag im Boden
	if a == "MSchwer" or a == "SSchwer" or a == "Schwer" then
		local h = strahl(root.Position, V3(0, -6, 0))
		if h then
			for i = 1, 3 do bei(0.1 + i * 0.09, function() if weit(h.Position) < 70 then ring(h.Position + V3(0, 0.1, 0), Vector3.yAxis, hell, 4.4 - i * 0.5, 0.5, 0.26, "RingDuenn", 0.7) end end) end
			bei(hit - 0.03, function() staub(h.Position, bodenFarbe(h), 14, 24, 1, -root.CFrame.LookVector + V3(0, 0.35, 0), 34) end)
		end
		bei(hit - 0.17, function()
			local w = waffe(m)
			local k = w and w:FindFirstChild("Klinge") or m:FindFirstChild("RightHand")
			if not k then return end
			local p = k.CFrame * V3(0, 0, -k.Size.Z / 2)
			stern(p, satt, 1.9, 6)
			licht(p, satt, 9, 3, 0.2)
			if w then B.ton("Sirren", p, 0.5, 1.3) end
		end)
	elseif a == "ML4" or a == "SL4" then
		bei(hit, function() B.boden(root.Position + root.CFrame.LookVector * (a == "SL4" and 7.5 or 5.4), a == "SL4" and 1.35 or 1, m:GetAttribute("Geladen") and BLAU or nil, root.CFrame.LookVector) B.ton("Aufschlag", root.Position, 0.9, 1.1) end)
	end
end

---------------------------------------------------------------- Treffer
local function tangente(taeter) -- wohin die Schneide im Moment des Treffers laeuft, in der Welt
	local a = taeter:GetAttribute("Aktion") or ""
	local clip = KP.clips[a]
	local paar = clip and (clip.schnitt or SPEEREBENE[a])
	local root = taeter:FindFirstChild("HumanoidRootPart")
	if not paar or not root then return nil end
	local zu = KP.richt(paar[2][1], paar[2][2])
	local n = KP.richt(paar[1][1], paar[1][2]):Cross(zu)
	if n.Magnitude < 0.05 then return nil end
	return root.CFrame:VectorToWorldSpace(n.Unit:Cross(zu)).Unit
end
B.tangente = tangente
-- Kamera in Richtung des Schlags stossen
local function kameraStoss(richtung, kraft, zittern)
	local l = workspace.CurrentCamera.CFrame:VectorToObjectSpace(richtung)
	B.kamera(-l.X * kraft, l.Y * kraft, -l.X * kraft * 1.4, zittern)
end
function B.treffer(pos, richtung, m, taeter, wucht, schaden)
	if weit(pos) > 130 then return end
	local klinge = taeter and taeter:GetAttribute("Messer")
	local ichBin = m == ich.Character or taeter == ich.Character
	local hell, satt = WEISS, GOLD
	if taeter then hell, satt = farben(taeter) end
	local a = taeter and taeter:GetAttribute("Aktion") or ""
	local brust = pos - V3(0, 0.6, 0)
	if klinge then
		local tan = tangente(taeter)
		if tan then -- Schnitt: Lichtlinie durch den Koerper, Blut in Schnittrichtung
			local l = wucht and 11 or 7.5
			strich(brust, tan, l, 0.3, satt == STAHL and ROT or satt, 0.2)
			strich(brust, tan, l * 1.15, 0.13, WEISS, 0.14)
			B.blut(brust, tan * 1.1 + richtung * 0.75 + V3(0, 0.15, 0), wucht and 34 or 18, wucht and 32 or 25, tan * 0.5)
			B.blut(brust, richtung + V3(0, 0.3, 0), wucht and 14 or 7, 15, tan)
			B.ton("Schnitt", pos, wucht and 1 or 0.8, wucht and 0.85 or 1.05)
			if ichBin then kameraStoss(tan, wucht and 2.6 or 1.5, wucht and 0.75 or 0.4) end
		else -- Stich: es kommt vorn und hinten heraus
			strich(brust + richtung * 1.2, richtung, wucht and 10 or 6.5, 0.2, WEISS, 0.15, 2)
			B.blut(brust + richtung * 0.6, richtung + V3(0, 0.1, 0), wucht and 30 or 16, wucht and 38 or 30)
			B.blut(brust, -richtung + V3(0, 0.35, 0), wucht and 14 or 7, 13)
			ring(brust + richtung * 0.8, richtung, ROT, 0.3, wucht and 3.4 or 2, 0.24, "RingDuenn", 0.2)
			B.ton("Stich", pos, 1, 0.95)
			if ichBin then kameraStoss(richtung, 0.6, wucht and 0.8 or 0.45) B.kamera(0, wucht and 1.6 or 0.9, 0, 0) end
		end
		B.ton("Fleisch", pos, 0.8, wucht and 0.85 or 1.05)
		if wucht then B.ton("Spritz", pos, 0.6, 1.2, 1.4) end
		funken(brust, richtung, satt == STAHL and GOLD or satt, wucht and 14 or 7, 30, 50, 0.8)
		if wucht then task.delay(0.35, B.lache, brust + richtung * zufall(0.5, 2), zufall(1.4, 2.4)) end
	else
		stern(brust, GOLD, wucht and 4.6 or 2.7, wucht and 12 or 8)
		ring(brust + richtung * 0.2, richtung, WEISS, 0.4, wucht and 4.4 or 2.3, wucht and 0.3 or 0.2, "Ring", 0.3)
		if wucht then task.delay(0.05, ring, brust + richtung * 1.4, richtung, GOLD, 0.4, 3.2, 0.3, "RingDuenn", 0.3) end
		funken(brust, richtung + V3(0, 0.3, 0), Color3.fromRGB(255, 226, 180), wucht and 22 or 10, wucht and 38 or 26, 60, 0.7)
		B.blut(pos, richtung + V3(0, 0.45, 0) + workspace.CurrentCamera.CFrame.RightVector * (a == "L3" and 0.7 or a == "L2" and -0.6 or 0), wucht and 12 or 5, 19)
		B.ton(wucht and "FaustSchwer" or "Faust", pos, 1, wucht and 0.85 or 1)
		if wucht then B.ton("Faust", pos, 1, 0.75) end
		if ichBin then kameraStoss(richtung, 0.5, wucht and 0.9 or 0.42) B.kamera(a == "L3" and -1.4 or a == "L2" and 1.2 or 0, wucht and 2 or 0.8, a == "L3" and 1.6 or a == "L2" and -1.4 or 0, 0) end
	end
	licht(brust, klinge and (satt == STAHL and Color3.fromRGB(255, 120, 100) or satt) or GOLD, wucht and 16 or 10, wucht and 5 or 3, 0.14)
	if wucht then -- der Getroffene wirbelt Staub auf
		local r = m:FindFirstChild("HumanoidRootPart")
		local h = r and strahl(r.Position, V3(0, -6, 0))
		if h then staub(h.Position, bodenFarbe(h), 12, 18, 0.9, richtung + V3(0, 0.3, 0), 45) end
	end
end
function B.niederschlag(pos, richtung, m, taeter)
	B.treffer(pos, richtung, m, taeter, true)
	stern(pos, ROT, 6, 12)
	ring(pos, richtung, ROT, 0.5, 5, 0.3, "RingDuenn", 0.1)
	B.ton("Aufschlag", pos, 1, 0.9)
	task.delay(0.55, function()
		local t = m.Parent and m:FindFirstChild("LowerTorso")
		if not t then return end
		B.boden(t.Position, 0.75)
		B.ton("Aufschlag", t.Position, 0.8, 1.15)
		for i = 1, 4 do task.delay(i * 0.5, B.lache, t.Position + V3(zufall(-0.6, 0.6), 0, zufall(-0.6, 0.6)), 1 + i * 0.55) end
	end)
end

---------------------------------------------------------------- Abwehr
function B.block(pos, richtung, m, taeter)
	if weit(pos) > 130 then return end
	local klinge = taeter and taeter:GetAttribute("Messer")
	local ort = pos - richtung * 0.9 - V3(0, 0.3, 0)
	if klinge then
		local tan = tangente(taeter) or richtung
		funken(ort, tan + V3(0, 0.3, 0), GOLD, 34, 44, 26, 1.8)
		funken(ort, -richtung, Color3.fromRGB(255, 150, 60), 18, 26, 65, 1.4)
		stern(ort, GOLD, 2.7, 7)
		strich(ort, tan, 5, 0.12, WEISS, 0.12)
		licht(ort, Color3.fromRGB(255, 190, 110), 15, 5, 0.18)
		B.ton("Block", pos, 0.9, 1)
	else
		ring(ort, richtung, WEISS, 0.3, 2.2, 0.2, "RingDuenn", 0.3)
		stern(ort, WEISS, 1.7, 6)
		B.ton("Faust", pos, 0.7, 0.75)
	end
	local r = m:FindFirstChild("HumanoidRootPart")
	local h = r and strahl(r.Position, V3(0, -6, 0))
	if h then staub(h.Position, bodenFarbe(h), 5, 12, 0.6, richtung + V3(0, 0.2, 0), 30) end
	if m == ich.Character or taeter == ich.Character then kameraStoss(richtung, 0.3, 0.45) B.kamera(0, 0.9, zufall(-1, 1), 0) end
end
function B.parade(pos, richtung, m, taeter)
	if weit(pos) > 130 then return end
	local ort = pos - richtung * 1.1 - V3(0, 0.2, 0)
	local CYAN = Color3.fromRGB(120, 215, 255)
	stern(ort, CYAN, 7.5, 14)
	stern(ort, GOLD, 4, 9)
	ring(ort, richtung, WEISS, 0.4, 4.2, 0.26, "Ring", 0.1)
	ring(ort, richtung, CYAN, 0.4, 6.5, 0.38, "RingDuenn", 0.15)
	funken(ort, -richtung + V3(0, 0.5, 0), GOLD, 60, 62, 50, 1.3)
	funken(ort, Vector3.yAxis, CYAN, 26, 40, 70, 1)
	licht(ort, CYAN, 26, 9, 0.35)
	B.ton("Parade", pos, 1, 1.05)
	B.ton("Sirren", pos, 0.9, 1.1)
	B.ton("Block", pos, 0.9, 0.8)
	local h = strahl(m:GetPivot().Position, V3(0, -6, 0))
	if h then ring(h.Position + V3(0, 0.12, 0), Vector3.yAxis, CYAN, 0.8, 9, 0.45, "Ring", 0.45) staub(h.Position, bodenFarbe(h), 16, 24, 1, Vector3.yAxis, 88) end
	if m == ich.Character or taeter == ich.Character then
		B.kamera(zufall(-1, 1), 2.6, zufall(-2, 2), 0.8)
		local f = Instance.new("ColorCorrectionEffect") -- ein Wimpernschlag Stille
		f.Saturation, f.Contrast, f.Brightness, f.TintColor, f.Parent = -0.75, 0.55, 0.12, Color3.fromRGB(206, 232, 255), workspace.CurrentCamera
		TweenService:Create(f, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Saturation = 0, Contrast = 0, Brightness = 0, TintColor = WEISS }):Play()
		Debris:AddItem(f, 0.45)
	end
end
function B.bruch(pos, richtung, m)
	local ort = pos - V3(0, 0.4, 0)
	local O = Color3.fromRGB(255, 150, 40)
	stern(ort, O, 6, 12)
	ring(ort, richtung, O, 0.5, 5, 0.34, "Ring", 0.15)
	funken(ort, richtung + V3(0, 0.4, 0), O, 50, 50, 60, 1.2)
	for i = 1, 12 do -- die Deckung zerspringt wie Glas
		local s = teil(nil, { Color = O:Lerp(WEISS, math.random()), Material = Enum.Material.Neon, Size = V3(0.05, zufall(0.2, 0.7), zufall(0.15, 0.5)) })
		local v, d = (richtung * 0.6 + kugel()).Unit * zufall(9, 24) + V3(0, 8, 0), kugel() * 14
		lauf(zufall(0.45, 0.8), function(x, _, alt) s.CFrame = CF(ort + v * alt - V3(0, 28, 0) * alt * alt) * CFrame.fromEulerAnglesXYZ(d.X * alt, d.Y * alt + i, d.Z * alt) s.Transparency = x * x end, function() s:Destroy() end)
	end
	licht(ort, O, 22, 7, 0.3)
	B.ton("Bruch", pos, 1, 0.8)
	B.ton("Parade", pos, 0.8, 0.7)
	B.boden(m:GetPivot().Position, 0.8, O)
	if weit(pos) < 25 then B.kamera(0, 2.4, zufall(-2, 2), 0.9) end
end

---------------------------------------------------------------- Ausweichen
local function geist(m, farbe, dauer, durch)
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and p.Transparency < 0.9 then
			local g = teil(nil, { Material = Enum.Material.Neon, Color = farbe, Size = p.Name == "Head" and p.Size * 0.8 or p.Size * V3(0.62, 0.95, 0.8), CFrame = p.CFrame, Transparency = durch })
			TweenService:Create(g, TweenInfo.new(dauer), { Transparency = 1 }):Play()
			Debris:AddItem(g, dauer + 0.05)
		end
	end
end
B.geist = geist
function B.ausweichen(m)
	local root = m:FindFirstChild("HumanoidRootPart")
	if not root or weit(root.Position) > 90 then return end
	local a = m:GetAttribute("Aktion") or ""
	local h = strahl(root.Position, V3(0, -6, 0))
	local w = root.CFrame
	local d = a == "AusweichL" and -w.RightVector or a == "AusweichR" and w.RightVector or a == "AusweichV" and w.LookVector or -w.LookVector
	if h then staub(h.Position, bodenFarbe(h), 9, 16, 0.8, -d + V3(0, 0.35, 0), 35) end
	B.ton("Stoff", root.Position, 0.8, 1.2)
	B.ton("Hieb", root.Position, 0.35, 0.8)
	for i = 0, 2 do task.delay(0.03 + i * 0.055, function() if m.Parent and weit(root.Position) < 60 then geist(m, Color3.fromRGB(176, 200, 235), 0.26, 0.66 + i * 0.08) end end) end
	if m == ich.Character then B.kamera(0, a == "AusweichV" and -0.9 or a == "AusweichB" and 0.8 or 0, a == "AusweichL" and 1.8 or a == "AusweichR" and -1.8 or 0, 0) end
end
-- im letzten Moment ausgewichen: die Welt haelt kurz den Atem an
function B.verfehlt(m)
	local root = m:FindFirstChild("HumanoidRootPart")
	if not root then return end
	geist(m, Color3.fromRGB(150, 255, 214), 0.5, 0.5)
	ring(root.Position, Vector3.yAxis, Color3.fromRGB(150, 255, 214), 0.6, 6, 0.35, "RingDuenn", 0.25)
	B.ton("Sirren", root.Position, 0.45, 1.5)
	if m == ich.Character then
		local f = Instance.new("ColorCorrectionEffect")
		f.Saturation, f.TintColor, f.Contrast, f.Parent = -0.5, Color3.fromRGB(210, 255, 240), 0.25, workspace.CurrentCamera
		TweenService:Create(f, TweenInfo.new(0.45), { Saturation = 0, TintColor = WEISS, Contrast = 0 }):Play()
		Debris:AddItem(f, 0.5)
		local cam = workspace.CurrentCamera
		cam.FieldOfView = 62
		TweenService:Create(cam, TweenInfo.new(0.4, Enum.EasingStyle.Quad), { FieldOfView = 70 }):Play()
	end
end

---------------------------------------------------------------- Schleife
RunService.RenderStepped:Connect(function(dt)
	local t = os.clock()
	for i = #laufend, 1, -1 do
		local e = laufend[i]
		local alt = t - e.start
		if alt >= e.dauer then
			table.remove(laufend, i)
			if e.ende then e.ende() end
		else e.f(alt / e.dauer, dt, alt) end
	end
	if #tropfen == 0 then return end
	dt = min(dt, 0.05)
	for i = #tropfen, 1, -1 do
		local d = tropfen[i]
		d.alt += dt
		d.v += V3(0, -62 * dt, 0)
		local weg = d.v * dt
		local h = strahl(d.ort, weg * 1.05)
		if h then
			fleck(h.Position, h.Normal, clamp(d.g * zufall(3.4, 6.5), 0.25, 1.9), math.abs(h.Normal.Y) < 0.5)
			d.p:Destroy() table.remove(tropfen, i)
		elseif d.alt > 2.2 then d.p:Destroy() table.remove(tropfen, i)
		else
			d.ort += weg
			local v = d.v.Magnitude
			d.p.CFrame = CFrame.lookAt(d.ort, d.ort + d.v)
			d.mesh.Scale = V3(d.g * 0.75, d.g * 0.75, d.g * (1 + min(3, v * 0.07)))
		end
	end
end)
return B
