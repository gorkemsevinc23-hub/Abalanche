-- Große Bilder für den Meilenstein Imperfection: Himmel, Musik, Armwald, Riesenhand, Steine, Bäume, Blitze, Explosion (nur im Client)
-- Ablauf und Kamera: TwistedClient. Die fertigen Arme liegen in ReplicatedStorage.TwistedArme
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Cfg = require(RS:WaitForChild("KampfConfig"))
local Klang = require(RS:WaitForChild("Klang"))
local H = require(RS:WaitForChild("SzenenHelfer"))
local G = require(RS:WaitForChild("Greifer"))
local W = require(RS:WaitForChild("TwistedBild"))
local Wetter = require(RS:WaitForChild("Wetter")).jetzt
local ARME = RS:WaitForChild("TwistedArme"):GetChildren()
local neu, tween, teil, staub = H.neu, H.tween, H.teil, H.staub
local V3, CF, ANG, rad, sin, cos, noise, clamp = Vector3.new, CFrame.new, CFrame.Angles, math.rad, math.sin, math.cos, math.noise, math.clamp
local RGB, WEISS, NEON = Color3.fromRGB, Color3.new(1, 1, 1), Enum.Material.Neon
local GLUT, FLACH, WEG, sanft = W.GLUT, V3(1, 0, 1), G.WEG, G.sanft
local cam = workspace.CurrentCamera
local B = {}
local function jetzt() return workspace:GetServerTimeNow() end
local function imWeg(p, abstand) return ((p - cam.CFrame.Position) * V3(1, 0.5, 1)).Magnitude < abstand end -- verdeckt sonst die Szene
B.imWeg = imWeg

local strahl = RaycastParams.new()
strahl.FilterType = Enum.RaycastFilterType.Exclude
function B.filter()
	local aus = CollectionService:GetTagged("Kaempfer")
	table.insert(aus, cam)
	strahl.FilterDescendantsInstances = aus
end
local function grund(p) return workspace:Raycast(p + V3(0, 9, 0), V3(0, -28, 0), strahl) end
local function bodenFarbe(hit) return hit.Instance == workspace.Terrain and workspace.Terrain:GetMaterialColor(hit.Material) or hit.Instance.Color end

---------------------------------------------------------------- Himmel: 0 = normal, 1 = dunkles Pink. WeltClient und WetterClient mischen den Wert ein
local wahn = {} -- [irgendein Schlüssel] = gewünschte Stärke
B.wahn = wahn
local ist, blitzHell = 0, 0
RunService.Heartbeat:Connect(function(dt)
	local soll = 0
	for _, v in wahn do soll = math.max(soll, v) end
	ist += (soll - ist) * (1 - math.exp(-dt * (soll > ist and 1.5 or 0.5)))
	if soll == 0 and ist < 0.004 then ist = 0 end
	blitzHell = math.max(0, blitzHell - dt * 3.4)
	Wetter.wahn, Wetter.wahnBlitz = ist, blitzHell
end)

---------------------------------------------------------------- Stille: Vögel, Wind und Regen verstummen
local gruppe
function B.stille(an, dauer)
	if not gruppe then gruppe = neu("SoundGroup", SoundService:FindFirstChild("LautstaerkeEffekte") or SoundService, { Name = "WeltKlang", Volume = 1 }) end
	for _, s in SoundService:GetChildren() do
		if s:IsA("Sound") and (s.Name:sub(1, 8) == "Umgebung" or s.Name:sub(1, 6) == "Wetter") then s.SoundGroup = gruppe end
	end
	tween(gruppe, dauer or 0.2, { Volume = an and 0 or 1 })
end

---------------------------------------------------------------- Musik: Evil Overlord (A). Bei EINSATZ bricht das ganze Orchester los, bei FINALE kommt der letzte große Schlag
local EINSATZ, FINALE = 89.8, 160.22
local LAUT = 0.95 * Cfg.MusikLautstaerke
function B.musik(ort, schlag)
	local p = teil({ Name = "ImperfectionMusik", Transparency = 1, CFrame = CF(ort + V3(0, 4, 0)) })
	local o = { teil = p }
	local function ton(ab) -- ab() = Stelle im Stück
		local s = neu("Sound", p, { Name = "Musik", SoundId = "rbxassetid://" .. Klang.Musik.Imperfection, Volume = 0, Looped = true, RollOffMode = Enum.RollOffMode.Linear, RollOffMinDistance = 80, RollOffMaxDistance = 240 })
		neu("EqualizerSoundEffect", s, { LowGain = 2.5, MidGain = 0, HighGain = -0.5 })
		local z = neu("DistortionSoundEffect", s, { Name = "Zerrung", Level = 0.5 })
		local h = neu("PitchShiftSoundEffect", s, { Name = "Tief", Octave = 0.8 }) -- vor dem Schlag tief und verzerrt
		s:Play()
		s.TimePosition = ab()
		task.spawn(function()
			if not s.IsLoaded then s.Loaded:Wait() end
			if s.Parent then s.TimePosition = ab() end
		end)
		return { s = s, klar = function() z.Enabled, h.Enabled = false, false end }
	end
	local function stelle() return EINSATZ + jetzt() - schlag end
	local haupt = ton(stelle)
	tween(haupt.s, 0.8, { Volume = LAUT * 0.75 })
	function o.still() tween(haupt.s, 0.18, { Volume = 0 }) end
	function o.los()
		haupt.klar()
		if math.abs(haupt.s.TimePosition - stelle()) > 0.04 then haupt.s.TimePosition = stelle() end
		haupt.s.Volume = LAUT
	end
	function o.zeitlupe() -- wie ein Tonband, das jemand festhält
		tween(haupt.s, 0.35, { PlaybackSpeed = 0.5 })
		task.delay(1.25, function() if haupt.s.Parent then tween(haupt.s, 0.4, { PlaybackSpeed = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In) end end)
	end
	function o.finale(bis) -- Abbruch, dann der letzte Schlag genau zur Explosion
		if o.fertig then return end
		o.fertig = true
		local e = ton(function() return FINALE + jetzt() - bis end)
		haupt.s.Name = "MusikAlt"
		tween(haupt.s, 0.9, { Volume = 0 })
		tween(e.s, 0.7, { Volume = LAUT * 0.8 })
		task.delay(math.max(0, bis - jetzt() - 0.02), function()
			if not p.Parent then return end
			e.klar()
			e.s.Volume = LAUT * 1.1
			task.delay(4.6, function() o.aus(4.5) end)
		end)
	end
	function o.aus(dauer)
		if o.weg then return end
		o.weg = true
		for _, s in p:GetChildren() do if s:IsA("Sound") then tween(s, dauer or 2.5, { Volume = 0 }) end end
		Debris:AddItem(p, (dauer or 2.5) + 0.2)
	end
	return o
end

---------------------------------------------------------------- Armwald: viele fertige Arme, die in Ringen aus dem Boden brechen
function B.wald(halter, ort, weite, samen, anzahl, tempo)
	local w = { liste = {} }
	local r = Random.new(samen)
	local liste = w.liste
	task.spawn(function()
		B.filter()
		for i = 1, anzahl do
			if i % 12 == 0 then task.wait() end
			if not halter.Parent then return end
			local a = i * 2.39996 + r:NextNumber(-0.2, 0.2)
			local weit = 5.5 + math.sqrt(i / anzahl) * (weite - 5) + r:NextNumber(-1.2, 1.2)
			local hit = grund(ort + V3(cos(a) * weit, 0, sin(a) * weit))
			local vor = ARME[r:NextInteger(1, #ARME)]
			local gr = r:NextNumber(0.45, 0.85) * (0.8 + weit / weite * 0.9) * (r:NextNumber() < 0.09 and 1.7 or 1)
			local drehung = r:NextNumber(0, 6.28)
			if not hit then continue end
			local p = vor:Clone()
			p.Size = vor.Size * gr
			if r:NextNumber() < 0.35 then p.UsePartColor, p.Color = true, RGB(84, 26, 44) end -- dunkle dazwischen geben Tiefe
			p.CFrame = WEG
			p.Parent = halter
			table.insert(liste, { p = p, b = hit.Position, weit = weit, gr = gr, rueck = CF(-vor:GetAttribute("Fuss") * gr) , dreh = ANG(0, drehung, 0), ab = weit / tempo + r:NextNumber(0, 0.22), ph = r:NextNumber(0, 6.28), w = a, aus = V3(cos(a), 0, sin(a)), sog = r:NextNumber(0, 1.3), schnell = r:NextNumber(0.8, 1.3) })
		end
	end)
	-- t = Sekunden seit dem Schlag, zu = 0..1 zurück in die Erde, wut = 0..1 wildes Schlagen, ziel und u = Sekunden seit Beginn des Sogs
	function w.schritt(t, zu, wut, teile, lagen, ziel, u)
		local uhr = os.clock()
		for i, e in liste do
			table.insert(teile, e.p)
			local da = t > e.ab and G.federnd((t - e.ab) / 0.42) * (1 - zu) or 0
			if da <= 0.01 or imWeg(e.b, 5 + e.gr * 6) then table.insert(lagen, WEG) continue end
			local welle = sin(uhr * 2.1 - e.weit * 0.2 + e.ph * 0.25)
			local s = 0.2 + 0.34 * wut
			local neigung = ANG(welle * s + noise(uhr * (1.4 + wut * 3), e.ph) * (0.35 + wut * 0.6), 0, cos(uhr * 1.6 * e.schnell + e.ph) * s)
			local lage = CF(e.b - V3(0, (1 - da) * 9.5 * e.gr, 0)) * neigung * e.dreh
			if ziel then -- losgerissen: in einer Spirale zur Mitte
				local x = clamp((u - 0.5 - e.sog) / 1.15, 0, 1)
				if x >= 1 then table.insert(lagen, WEG) continue end
				if x > 0 then
					local v = (e.b - ziel) * FLACH
					local ww, rr = math.atan2(v.Z, v.X) + x * x * 4.4, v.Magnitude * (1 - x) ^ 1.25
					lage = CF(ziel.X + cos(ww) * rr, e.b.Y + (ziel.Y - e.b.Y) * sanft(x) + sin(x * math.pi) * 9, ziel.Z + sin(ww) * rr) * ANG(x * 8 + e.ph, x * 5, x * 7) * e.dreh
				end
			end
			table.insert(lagen, lage * e.rueck)
		end
	end
	return w
end

---------------------------------------------------------------- Die riesige Hand hinter dem Anwender
function B.riesenhand(halter, ort, blick)
	local a = G.arm(halter, 8.6, { dunkel = RGB(46, 14, 28), hell = RGB(150, 84, 88), glut = GLUT, stoff = Enum.Material.SmoothPlastic }, 1, 11)
	for _, p in halter:GetChildren() do if p:IsA("BasePart") and p.Size.Magnitude > 12 then p.CastShadow = true end end
	local hit = grund(ort - blick * 30)
	local fuss = hit and hit.Position or ort - blick * 30
	local h = {}
	-- faust = 0..1, griff = 0..1 greift nach der Mitte des Klumpens
	function h.schritt(t, zu, faust, teile, lagen, mitte, griff)
		local uhr = os.clock()
		local da = t > 0.2 and G.federnd((t - 0.2) / 1.05) * (1 - zu) or 0
		local o = fuss + blick * (8 + sin(uhr * 0.7) * 1.5) + V3(0, 24 + sin(uhr * 1.1) * 1.4, 0)
		local lage = CFrame.lookAt(o, o + blick - V3(0, 0.45 + faust * 0.25, 0)) * ANG(0, 0, sin(uhr * 0.8) * 0.08)
		if mitte and griff > 0 then
			local oo = mitte + V3(0, 10, 0) - blick * 5
			local von = CFrame.lookAt(oo, mitte + blick * 1.5, (blick + V3(0, 0.6, 0)).Unit)
			lage = lage:Lerp(von, griff) + V3(0, sin(griff * math.pi) * 12, 0)
		end
		a.schritt(fuss, lage, da, 0.1 + faust * 0.9, teile, lagen, 1.4, 1)
	end
	return h
end

---------------------------------------------------------------- Aufgeworfene Erde und schwebende Steine
function B.schollen(halter, ort, r, ringe, tempo)
	local l = {}
	B.filter()
	for nr, ring in ringe do -- { Umkreis, Anzahl, Größe }
		for i = 1, ring[2] do
			local w = i / ring[2] * math.pi * 2 + nr * 0.4 + r:NextNumber(-0.1, 0.1)
			local q = ort + V3(cos(w), 0, sin(w)) * (ring[1] + r:NextNumber(-1, 1))
			local hit = grund(q)
			if not hit or hit.Material == Enum.Material.Water or hit.Material == NEON or hit.Instance ~= workspace.Terrain and math.max(hit.Instance.Size.X, hit.Instance.Size.Z) < 9 then continue end
			local g = ring[3] * r:NextNumber(0.7, 1.35)
			local p = teil({ Material = hit.Material == Enum.Material.Plastic and Enum.Material.Slate or hit.Material, Color = bodenFarbe(hit):Lerp(RGB(52, 34, 30), 0.35), Size = V3(g * 1.3, g * 0.5, g * 1.5), CFrame = WEG, CastShadow = true })
			p.Parent = halter
			table.insert(l, { p = p, ab = ring[1] / tempo, c = CFrame.lookAt(hit.Position, hit.Position + V3(cos(w), 0, sin(w))) * ANG(rad(r:NextNumber(28, 62)), r:NextNumber(-0.3, 0.3), r:NextNumber(-0.25, 0.25)), g = g })
		end
	end
	return { schritt = function(t, zu, teile, lagen)
		for _, e in l do
			table.insert(teile, e.p)
			local da = t > e.ab and G.federnd((t - e.ab) / 0.3) * (1 - zu) or 0
			table.insert(lagen, da > 0.01 and not imWeg(e.c.Position, 7) and e.c - V3(0, (1 - da) * e.g * 1.6, 0) or WEG)
		end
	end }
end
-- Steine lösen sich vor dem Schlag vom Boden, stehen in der Stille und fliegen dann davon
function B.steine(halter, ort, r, anzahl, vorlauf)
	local l = {}
	B.filter()
	for i = 1, anzahl do
		local w, d = r:NextNumber(0, 6.28), r:NextNumber(2.5, 27)
		local hit = grund(ort + V3(cos(w) * d, 0, sin(w) * d))
		if not hit then continue end
		local g = r:NextNumber(0.25, 1) * (i % 6 == 0 and 2 or 1)
		local p = teil({ Material = Enum.Material.Slate, Color = bodenFarbe(hit):Lerp(RGB(60, 48, 44), 0.6), Size = V3(g, g * 0.75, g * 0.9), CFrame = WEG })
		p.Parent = halter
		table.insert(l, { p = p, b = hit.Position, h = r:NextNumber(1, 9), ab = r:NextNumber(0.3, 1.8), ph = r:NextNumber(0, 9), v = V3(cos(w) * r:NextNumber(14, 46), r:NextNumber(22, 66), sin(w) * r:NextNumber(14, 46)), dr = r:NextNumber(3, 11) })
	end
	return { schritt = function(t, teile, lagen)
		local t0 = t + vorlauf
		for _, e in l do
			table.insert(teile, e.p)
			local u = math.min(t0, vorlauf - 1.1) -- in der Stille bewegt sich nichts
			local da = sanft((u - e.ab) / 1.3)
			if da <= 0 then table.insert(lagen, WEG) continue end
			local o = e.b + V3(noise(u * 2, e.ph) * 0.5, e.h * da + noise(u * 5, e.ph, 2) * 0.35, noise(u * 2, e.ph, 5) * 0.5)
			local dreh = u * 0.8
			if t > 0 then
				o += e.v * t - V3(0, 52 * t * t, 0)
				dreh += t * e.dr
				if o.Y < e.b.Y - 3 then table.insert(lagen, WEG) continue end
			end
			table.insert(lagen, imWeg(o, 13) and WEG or CF(o) * ANG(dreh + e.ph, dreh * 0.7, e.ph))
		end
	end }
end

---------------------------------------------------------------- Bäume knicken nach außen um. Nur im Bild: die echten bleiben stehen und kommen später zurück
local gefaellt = {} -- [Part] = true
function B.baeume(ort, weite, tempo, hoechstens)
	local halter = neu("Folder", cam, { Name = "Baeume" })
	local l = {}
	local o = OverlapParams.new()
	o.FilterType, o.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { cam }
	local staemme, kronen, zellen = {}, {}, {}
	for _, p in workspace:GetPartBoundsInRadius(ort, weite + 14, o) do
		if p.Name ~= "Stamm" or gefaellt[p] or p.LocalTransparencyModifier > 0.5 then continue end
		table.insert(staemme, p)
		zellen[p.Parent] = true -- Kronen sind für Abfragen unsichtbar, darum über die Waldstücke suchen
	end
	for zelle in zellen do
		for _, p in zelle:GetChildren() do
			if p.Name == "Krone" and p:IsA("BasePart") and not gefaellt[p] and ((p.Position - ort) * FLACH).Magnitude < weite + 14 then table.insert(kronen, p) end
		end
	end
	table.sort(staemme, function(a, b) return ((a.Position - ort) * FLACH).Magnitude < ((b.Position - ort) * FLACH).Magnitude end)
	local function kopie(p)
		local k = p:Clone()
		k:ClearAllChildren()
		k.Anchored, k.CanCollide, k.CanQuery, k.CanTouch = true, false, false, false
		k.LocalTransparencyModifier = 0
		k.CastShadow = false
		k.Parent = halter
		gefaellt[p] = true
		p.LocalTransparencyModifier = 1
		return k
	end
	local benutzt = {}
	for _, s in staemme do
		if #l >= hoechstens or not halter.Parent then break end
		local achse = s.CFrame.RightVector
		if math.abs(achse.Y) < 0.75 or s.Size.X < 6 then continue end
		if achse.Y < 0 then achse = -achse end
		local fuss, spitze = s.Position - achse * s.Size.X / 2, s.Position + achse * s.Size.X / 2
		local d = (fuss - ort) * FLACH
		if d.Magnitude > weite or d.Magnitude < 3 then continue end
		if #l % 4 == 3 then task.wait() end
		local e = { fuss = fuss + V3(0, 1.4, 0), ab = d.Magnitude / tempo + 0.1, achse = V3(0, 1, 0):Cross(d.Unit), teile = {}, orig = { s }, oben = spitze, breit = 1.5, sicht = 0 }
		local st = kopie(s)
		table.insert(e.teile, { st, st.CFrame })
		for _, k in kronen do
			if not benutzt[k] and ((k.Position - spitze) * FLACH).Magnitude < 7 and math.abs(k.Position.Y - spitze.Y) < k.Size.Y * 0.8 then
				benutzt[k] = true
				local kk = kopie(k)
				table.insert(e.teile, { kk, kk.CFrame })
				table.insert(e.orig, k)
				e.oben = V3(k.Position.X, math.max(e.oben.Y, k.Position.Y + k.Size.Y * 0.3), k.Position.Z)
				e.breit = math.max(e.breit, math.min(k.Size.X, k.Size.Z) * 0.35)
			end
		end
		local dick = s.Size.Y -- ein Stumpf bleibt stehen
		local stumpf = teil({ Shape = Enum.PartType.Cylinder, Material = s.Material, Color = s.Color, Size = V3(2.6, dick * 1.04, dick * 1.04), CFrame = CF(fuss + V3(0, 0.4, 0)) * ANG(0, 0, rad(90)), CastShadow = true })
		stumpf.Parent = halter
		table.insert(l, e)
	end
	local b = {}
	-- fokus: worauf die Kamera schaut. Was davor steht, wird ausgeblendet
	function b.sicht(fokus, dt)
		local c = cam.CFrame.Position
		local s = fokus and fokus - c or V3(0, 1, 0)
		local ll = s:Dot(s)
		for _, e in l do
			local zu = false
			if fokus then
				for i = 1, 5 do
					local p = e.lage and e.lage * e.fuss:Lerp(e.oben, i / 5) or e.fuss:Lerp(e.oben, i / 5)
					local x = clamp((p - c):Dot(s) / ll, 0, 0.86)
					if (p - (c + s * x)).Magnitude < (i > 2 and e.breit or 1.5) + 2.4 + (1 - x) * 3 then zu = true break end
				end
			end
			local v = clamp(e.sicht + (zu and dt or -dt) * 9, 0, 1)
			if v ~= e.sicht then
				e.sicht = v
				for _, p in e.teile do p[1].LocalTransparencyModifier = v end
			end
		end
	end
	function b.schritt(t, teile, lagen)
		for _, e in l do
			local u = t - e.ab
			if u < 0 or e.liegt then continue end
			local x = clamp(u / 1.35, 0, 1)
			local w = 84 * x * x * x + (x >= 1 and math.abs(sin((u - 1.35) * 9)) * -5 * math.exp(-(u - 1.35) * 4) or 0)
			if x >= 1 and not e.knall then
				e.knall = true
				b.laut = (b.laut or 0) + 1
				if b.laut % 3 == 1 then
					staub(e.fuss + (e.achse:Cross(V3(0, 1, 0))) * 8, 8, 6, 20)
					Klang.ton("FallHolz", 1.2, 0.7, e.fuss, 2)
				end
			elseif not e.bruch then
				e.bruch = true
				b.knack = (b.knack or 0) + 1
				if b.knack % 3 == 1 then Klang.ton("Holz", 1.3, 0.6 + math.random() * 0.2, e.fuss, 1.6) end
			end
			if u > 3 then e.liegt = true end
			local dreh = CF(e.fuss) * CFrame.fromAxisAngle(e.achse, rad(w)) * CF(-e.fuss)
			e.lage = dreh
			for _, p in e.teile do table.insert(teile, p[1]) table.insert(lagen, dreh * p[2]) end
		end
	end
	function b.zurueck()
		if b.weg then return end
		b.weg = true
		for _, p in halter:GetChildren() do if p:IsA("BasePart") then tween(p, 1.4, { Transparency = 1 }) end end
		for _, e in l do
			for _, p in e.orig do
				task.delay(1.2, function()
					local ab = os.clock()
					while p.Parent and os.clock() - ab < 1.4 do p.LocalTransparencyModifier = 1 - (os.clock() - ab) / 1.4 task.wait() end
					p.LocalTransparencyModifier = 0
					gefaellt[p] = nil
				end)
			end
		end
		Debris:AddItem(halter, 1.6)
	end
	b.zahl = #l
	return b
end

---------------------------------------------------------------- Blitze, Glut, Ringe, Standbild
function B.blitz(ort, dick, leise)
	dick = dick or 1
	local von = ort + V3(math.random(-34, 34), 130, math.random(-34, 34))
	local alt, n = von, 9
	for i = 1, n do
		local q = i == n and ort or von:Lerp(ort, i / n) + V3(math.random() * 16 - 8, math.random() * 6 - 3, math.random() * 16 - 8) * (1 - i / n * 0.5)
		local l = (q - alt).Magnitude
		for k = 1, 2 do
			local d = (k == 1 and 0.45 or 1.3) * dick
			local p = teil({ Material = NEON, Color = k == 1 and WEISS or GLUT, Transparency = k == 1 and 0 or 0.55, Size = V3(d, d, l * 1.02), CFrame = CFrame.lookAt((alt + q) / 2, q) })
			task.delay(0.07, tween, p, 0.28, { Transparency = 1, Size = V3(0.05, 0.05, l) })
			Debris:AddItem(p, 0.4)
		end
		if i > 2 and i < n and math.random() < 0.5 then
			local z = q + V3(math.random() * 26 - 13, -math.random() * 14, math.random() * 26 - 13)
			local p = teil({ Material = NEON, Color = GLUT, Transparency = 0.2, Size = V3(0.3 * dick, 0.3 * dick, (z - q).Magnitude), CFrame = CFrame.lookAt((q + z) / 2, z) })
			tween(p, 0.24, { Transparency = 1 })
			Debris:AddItem(p, 0.25)
		end
		alt = q
	end
	local p = teil({ Transparency = 1, CFrame = CF(ort + V3(0, 4, 0)) })
	tween(neu("PointLight", p, { Color = RGB(255, 130, 180), Range = 50, Brightness = 3 }), 0.35, { Brightness = 0 })
	Debris:AddItem(p, 0.4)
	H.stoss(ort + V3(0, 0.5, 0), V3(0, 1, 0), GLUT, 26, 40, 40, 0.5, 70, 1)
	blitzHell = math.max(blitzHell, 0.55 * dick)
	if not leise then Klang.ton("Einschlag", 0.9 * dick, 0.8 + math.random() * 0.3, ort, 1.4) Klang.ton("Grollen", 0.8, 0.8 + math.random() * 0.3, ort, 3) end
end
function B.glut(halter, ort, weite)
	local p = teil({ Transparency = 1, Size = V3(weite * 1.7, 1, weite * 1.7), CFrame = CF(ort + V3(0, 0.8, 0)) })
	p.Parent = halter
	local function e(werte) werte.Shape, werte.ShapeStyle, werte.EmissionDirection = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume, Enum.NormalId.Top return neu("ParticleEmitter", p, werte) end
	local funken = e({ Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(RGB(255, 150, 200), GLUT), LightEmission = 1, Size = NumberSequence.new(0.55, 0.1), Rate = 0, Lifetime = NumberRange.new(1.4, 3), Speed = NumberRange.new(5, 18), SpreadAngle = Vector2.new(20, 20), Acceleration = V3(0, 5, 0), Drag = 0.6 })
	local nebel = e({ Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(RGB(120, 20, 66), RGB(44, 8, 30)), LightEmission = 0.15, LightInfluence = 0.3, Size = NumberSequence.new(6, 13), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.8), NumberSequenceKeypoint.new(1, 1) }), Rate = 0, Lifetime = NumberRange.new(2.4, 4), Speed = NumberRange.new(0.5, 2.5), SpreadAngle = Vector2.new(80, 80), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-20, 20) })
	return function(x) funken.Rate, nebel.Rate = 130 * x, 34 * x end
end
function B.ring(cf, farbe, groesse, dauer, dick)
	local p = teil({ Shape = Enum.PartType.Cylinder, Material = Enum.Material.ForceField, Color = farbe, Transparency = 0, Size = V3(dick or 0.4, 2, 2), CFrame = cf })
	tween(p, dauer, { Size = V3(0.05, groesse, groesse), Transparency = 1 }, Enum.EasingStyle.Quint)
	Debris:AddItem(p, dauer)
end
-- zwei gezeichnete Standbilder wie im Anime, danach nur noch Farbe
function B.standbild()
	local f = neu("ColorCorrectionEffect", cam, { Saturation = -1, Contrast = 3, Brightness = 0.15 })
	task.delay(0.075, function() f.Saturation, f.Contrast, f.Brightness, f.TintColor = -0.45, 1.3, -0.1, RGB(255, 130, 180) end)
	task.delay(0.15, tween, f, 0.3, { Saturation = 0, Contrast = 0, Brightness = 0, TintColor = WEISS })
	Debris:AddItem(f, 0.5)
end
function B.druck(ort, gross) -- Druckwelle beim Zerreißen
	for i = 0, 2 do B.ring(CF(ort) * ANG(math.random() * 0.7 - 0.35, 0, rad(90) + math.random() * 0.7 - 0.35), i == 1 and WEISS or GLUT, gross - i * gross * 0.2, 0.55 + i * 0.12) end
	local k = teil({ Shape = Enum.PartType.Ball, Material = Enum.Material.ForceField, Color = GLUT, Transparency = 0, Size = V3(2, 2, 2), CFrame = CF(ort) })
	tween(k, 0.5, { Size = V3(1, 1, 1) * gross * 0.7, Transparency = 1 }, Enum.EasingStyle.Quint)
	Debris:AddItem(k, 0.5)
end

---------------------------------------------------------------- Der Fluch wird instabil und zerreißt
function B.warnung(m, bis)
	local root = m and m:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local kern = teil({ Shape = Enum.PartType.Ball, Material = NEON, Color = GLUT, Size = V3(1, 1, 1), Transparency = 0.2 })
	local licht = neu("PointLight", kern, { Color = RGB(255, 120, 170), Range = 40, Brightness = 0 })
	wahn[kern] = 1
	local blitzAb = 0
	local c c = RunService.RenderStepped:Connect(function(dt)
		local rest = bis - jetzt()
		if not m.Parent or not root.Parent or rest < -0.25 then c:Disconnect() wahn[kern] = nil kern:Destroy() return end
		local x = clamp(1 - rest / 4, 0, 1)
		local mitte = root.Position + V3(0, 2, 0)
		local letzte = clamp((0.45 - rest) / 0.45, 0, 1) -- zuletzt zieht sich alles zusammen
		local g = (2 + x * x * 9 + sin(os.clock() * (12 + x * 40)) * (0.4 + x)) * (1 - letzte) + 0.3
		kern.Size, kern.CFrame = V3(g, g, g), CF(mitte)
		kern.Color = letzte > 0 and RGB(20, 0, 10) or GLUT:Lerp(WEISS, 0.5 + 0.5 * sin(os.clock() * (10 + x * 30)))
		licht.Brightness = 0.6 + x * 2
		if math.random() < dt * (30 + x * 90) then -- Energie strömt hinein
			local d = V3(math.random() - 0.5, math.random() * 0.7 - 0.1, math.random() - 0.5).Unit
			local von = mitte + d * (18 + math.random() * 16)
			local p = teil({ Material = NEON, Color = math.random() < 0.3 and WEISS or GLUT, Transparency = 0.15, Size = V3(0.2, 0.2, 4), CFrame = CFrame.lookAt(von, mitte) })
			tween(p, 0.32, { CFrame = CFrame.lookAt(mitte + d, mitte), Size = V3(0.05, 0.05, 0.6) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			Debris:AddItem(p, 0.33)
		end
		if os.clock() > blitzAb and letzte == 0 then
			blitzAb = os.clock() + 0.9 - x * 0.45
			local w = math.random() * 6.28
			local hit = grund(mitte + V3(cos(w), 0, sin(w)) * (12 + math.random() * 18))
			if hit then B.blitz(hit.Position, 0.7) end
			B.ring(CF(mitte) * ANG(math.random() * 6, math.random() * 6, 0), GLUT, 24 + x * 20, 0.5)
		end
	end)
end
-- Die Explosion selbst. fuss = Boden darunter
function B.explosion(ort, weite)
	B.filter()
	local hit = grund(ort)
	local fuss = hit and hit.Position or ort - V3(0, 5, 0)
	local r = Random.new()
	local halter = neu("Folder", cam, { Name = "Explosion" })
	blitzHell = 0.9
	wahn[halter] = 1
	-- Lichtkugeln: weiß, dann pink, dann dunkel
	for i, f in { WEISS, GLUT, RGB(120, 10, 60) } do
		local k = teil({ Shape = Enum.PartType.Ball, Material = i == 3 and Enum.Material.ForceField or NEON, Color = f, Transparency = i == 1 and 0 or 0.25, Size = V3(2, 2, 2), CFrame = CF(ort) })
		task.delay((i - 1) * 0.05, tween, k, 0.45 + i * 0.22, { Size = V3(1, 1, 1) * weite * ({ 1.1, 1.9, 2.8 })[i], Transparency = 1 }, Enum.EasingStyle.Quint)
		Debris:AddItem(k, 1.4)
	end
	-- Lichtsäule in den Himmel
	for i = 1, 3 do
		local d = ({ 7, 13, 22 })[i]
		local s = teil({ Shape = Enum.PartType.Cylinder, Material = i == 3 and Enum.Material.ForceField or NEON, Color = i == 1 and WEISS or GLUT, Transparency = i == 1 and 0 or 0.45, Size = V3(20, d, d), CFrame = CF(fuss + V3(0, 10, 0)) * ANG(0, 0, rad(90)) })
		tween(s, 0.22, { Size = V3(260, d, d), CFrame = CF(fuss + V3(0, 130, 0)) * ANG(0, 0, rad(90)) }, Enum.EasingStyle.Quint)
		task.delay(0.45, tween, s, 0.7, { Size = V3(280, 0.1, 0.1), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		Debris:AddItem(s, 1.2)
	end
	for i = 0, 5 do task.delay(i * 0.07, B.ring, CF(fuss + V3(0, 0.5 + i * 2.4, 0)) * ANG(0, 0, rad(90)), i % 2 == 0 and WEISS or GLUT, weite * 4.4 - i * weite * 0.5, 1.1, 1) end
	for i = 0, 2 do task.delay(0.05 + i * 0.09, B.ring, CF(ort) * ANG(r:NextNumber(0, 6), r:NextNumber(0, 6), 0), GLUT, weite * 2.6, 0.8) end
	-- Staubwand
	for i = 1, 18 do
		local w = i / 18 * math.pi * 2
		task.delay(0.06, staub, fuss + V3(cos(w), 0.1, sin(w)) * 9, 9, 13, 74)
	end
	-- Rauchpilz
	local pilz = teil({ Transparency = 1, Size = V3(8, 1, 8), CFrame = CF(fuss + V3(0, 3, 0)) })
	pilz.Parent = halter
	neu("PointLight", pilz, { Color = GLUT, Range = 60, Brightness = 5, Name = "Licht" })
	tween(pilz.Licht, 2.6, { Brightness = 0 })
	local rauch = neu("ParticleEmitter", pilz, { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, RGB(255, 120, 180)), ColorSequenceKeypoint.new(0.25, RGB(120, 24, 66)), ColorSequenceKeypoint.new(1, RGB(26, 12, 22)) }), LightEmission = 0.3, LightInfluence = 0.2, Size = NumberSequence.new(8, 24), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.6, 0.55), NumberSequenceKeypoint.new(1, 1) }), Rate = 0, Lifetime = NumberRange.new(2, 4.4), Speed = NumberRange.new(14, 44), Drag = 1.3, SpreadAngle = Vector2.new(26, 26), EmissionDirection = Enum.NormalId.Top, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-40, 40) })
	rauch:Emit(46)
	local glut = B.glut(halter, fuss, weite)
	glut(2)
	-- Erde bricht ringförmig auf, letzte Arme schlagen heraus, Brocken fliegen
	local schollen = B.schollen(halter, fuss, r, { { 8, 12, 4.2 }, { 15, 18, 3.6 }, { 24, 22, 2.6 } }, 90)
	local arme = B.wald(halter, fuss, weite * 0.8, r:NextInteger(1, 1e6), 44, 120)
	local steine = B.steine(halter, fuss, r, 70, 4)
	local brand = teil({ Shape = Enum.PartType.Cylinder, Material = Enum.Material.SmoothPlastic, Color = RGB(20, 8, 14), Transparency = 0.2, Size = V3(0.06, 4, 4), CFrame = CF(fuss + V3(0, 0.05, 0)) * ANG(0, 0, rad(90)) })
	brand.Parent = halter
	tween(brand, 0.3, { Size = V3(0.06, weite * 1.1, weite * 1.1) })
	local baeume = B.baeume(fuss, weite * 1.7, 110, 10)
	local ab = jetzt()
	local c c = RunService.RenderStepped:Connect(function()
		local t = jetzt() - ab
		local teile, lagen = {}, {}
		local zu = sanft((t - 6) / 1.6)
		schollen.schritt(t, zu, teile, lagen)
		arme.schritt(t - 0.1, sanft((t - 1.7) / 0.9), 1, teile, lagen)
		steine.schritt(t, teile, lagen)
		baeume.schritt(t, teile, lagen)
		G.bewege(teile, lagen)
		if t > 7.8 then c:Disconnect() halter:Destroy() end
	end)
	task.delay(0.5, B.blitz, fuss + V3(18, 0, 9), 1.2) task.delay(0.8, B.blitz, fuss + V3(-14, 0, 20), 1)
	task.delay(1.6, function() wahn[halter] = nil glut(0.5) end)
	task.delay(4, function() glut(0) tween(brand, 3, { Transparency = 1 }) baeume.zurueck() end)
end

-- Musik und Arme vorab laden, damit der Einsatz sitzt
task.spawn(function() game:GetService("ContentProvider"):PreloadAsync({ neu("Sound", nil, { SoundId = "rbxassetid://" .. Klang.Musik.Imperfection }), table.unpack(ARME) }) end)
return B
