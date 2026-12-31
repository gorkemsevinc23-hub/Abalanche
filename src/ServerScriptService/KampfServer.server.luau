local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RS = game:GetService("ReplicatedStorage")
local Cfg = require(RS:WaitForChild("KampfConfig"))

local function remote(name)
	local r = Instance.new("RemoteEvent")
	r.Name = name
	r.Parent = RS
	return r
end
local Eingabe, FX = remote("KampfEingabe"), remote("KampfFX")

local kaempfer = {} -- [Model] = Zustand

local function jetzt() return workspace:GetServerTimeNow() end

local function setze(m, aktion)
	m:SetAttribute("AktionStart", jetzt())
	m:SetAttribute("Aktion", aktion)
end

SpeerSzenen = require(RS:WaitForChild("SpeerFinisher"))
Spezial = require(RS:WaitForChild("SpeerSpezial"))
SpeerFX = remote("SpeerFX")
local GRIFF = CFrame.new(0, -0.15, -0.1)

local function griffC1(hand, umgedreht)
	local att = hand:FindFirstChild("RightGripAttachment")
	local c0 = att and att.CFrame or CFrame.new(0, -0.15, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
	local ziel = umgedreht and GRIFF * CFrame.Angles(math.pi, 0, 0) or GRIFF
	return ziel:Inverse() * c0
end

local function baueMesser(char)
	local hand = char:WaitForChild("RightHand", 5)
	local tool = Instance.new("Tool")
	tool.Name, tool.ToolTip, tool.CanBeDropped = "Fluchklinge", "Verfluchtes Werkzeug (T: aufladen)", false
	tool.Grip = griffC1(hand, false)
	local griff = Instance.new("Part")
	local function teil(p, name, groesse, versatz, farbe, material)
		p.Name, p.Size, p.Color, p.Material = name, groesse, farbe, material
		p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, true
		p.CFrame = versatz
		p.Parent = tool
		if p ~= griff then
			local w = Instance.new("Weld")
			w.Part0, w.Part1, w.C0 = griff, p, versatz
			w.Parent = p
		end
		return p
	end
	-- Klinge zeigt entlang -Z; dunkles Eisen, Knochen und ein Auge
	teil(griff, "Handle", Vector3.new(0.22, 0.26, 0.75), CFrame.identity, Color3.fromRGB(45, 15, 20), Enum.Material.Fabric)
	teil(Instance.new("Part"), "Parierstange", Vector3.new(0.2, 0.75, 0.16), CFrame.new(0, 0, -0.43), Color3.fromRGB(35, 30, 40), Enum.Material.Metal)
	for _, y in { -0.42, 0.42 } do
		teil(Instance.new("WedgePart"), "Zahn", Vector3.new(0.12, 0.18, 0.42), CFrame.new(0, y, -0.55) * CFrame.Angles(0, 0, y > 0 and 0 or math.pi), Color3.fromRGB(215, 205, 180), Enum.Material.SmoothPlastic)
	end
	local auge = teil(Instance.new("Part"), "Auge", Vector3.new(0.26, 0.2, 0.2), CFrame.new(0, 0, -0.43), Color3.fromRGB(120, 10, 20), Enum.Material.Neon)
	auge.Shape = Enum.PartType.Ball
	auge.Size = Vector3.new(0.26, 0.26, 0.26)
	teil(Instance.new("Part"), "Knauf", Vector3.new(0.3, 0.34, 0.18), CFrame.new(0, 0, 0.45), Color3.fromRGB(215, 205, 180), Enum.Material.SmoothPlastic)
	local klinge = teil(Instance.new("Part"), "Klinge", Vector3.new(0.09, 0.42, 1.5), CFrame.new(0, 0, -1.25), Color3.fromRGB(80, 82, 95), Enum.Material.Metal)
	teil(Instance.new("WedgePart"), "Spitze", Vector3.new(0.09, 0.42, 0.55), CFrame.new(0, 0, -2.27), Color3.fromRGB(80, 82, 95), Enum.Material.Metal)
	for i = 0, 3 do
		teil(Instance.new("WedgePart"), "Saege", Vector3.new(0.09, 0.14, 0.24), CFrame.new(0, 0.27, -0.8 - i * 0.3), Color3.fromRGB(150, 150, 165), Enum.Material.Metal)
	end
	teil(Instance.new("Part"), "Ader", Vector3.new(0.11, 0.07, 1.45), CFrame.new(0, -0.04, -1.25), Color3.fromRGB(70, 75, 90), Enum.Material.SmoothPlastic)
	local huelle = teil(Instance.new("Part"), "Energie", Vector3.new(0.32, 0.75, 2.35), CFrame.new(0, 0, -1.45), Color3.fromRGB(40, 150, 255), Enum.Material.ForceField)
	huelle.Transparency = 1
	local function flamme(name, farbe1, farbe2, groesse, rate)
		local e = Instance.new("ParticleEmitter")
		e.Name, e.Enabled, e.Rate = name, false, rate
		e.Texture = "rbxasset://textures/particles/fire_main.dds"
		e.Color = ColorSequence.new(farbe1, farbe2)
		e.LightEmission = 1
		e.Size, e.Transparency = NumberSequence.new(groesse, 0), NumberSequence.new(0.3, 1)
		e.Speed, e.Lifetime = NumberRange.new(0.3, 1.5), NumberRange.new(0.2, 0.55)
		e.Acceleration = Vector3.new(0, 5, 0)
		e.Parent = huelle
	end
	flamme("Flamme", Color3.fromRGB(190, 240, 255), Color3.fromRGB(20, 90, 255), 0.65, 60)
	flamme("Kern", Color3.fromRGB(40, 20, 90), Color3.fromRGB(0, 0, 25), 0.35, 25)
	local licht = Instance.new("PointLight")
	licht.Color, licht.Range, licht.Brightness, licht.Enabled, licht.Parent = Color3.fromRGB(60, 160, 255), 11, 3, false, klinge
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position = Vector3.new(0, 0, 0.75), Vector3.new(0, 0, -1.35)
	a.Parent, b.Parent = klinge, klinge
	local spur = Instance.new("Trail")
	spur.Name, spur.Attachment0, spur.Attachment1 = "Schnitt", a, b
	spur.Lifetime, spur.LightEmission, spur.Enabled = 0.16, 0.6, false
	spur.Color = ColorSequence.new(Color3.fromRGB(200, 205, 215))
	spur.Transparency = NumberSequence.new(0.35, 1)
	spur.Parent = klinge
	return tool
end

local function umdrehen(m, umgedreht)
	local hand = m:FindFirstChild("RightHand")
	local weld = hand and hand:FindFirstChild("RightGrip")
	if weld then weld.C1 = (umgedreht and m:FindFirstChild("Speer") and CFrame.new(0, 0, -2) or CFrame.identity) * griffC1(hand, umgedreht) end -- den Speer dabei weiter vorn fassen
end

function waffeVon(m) return m:FindFirstChild("Speer") or m:FindFirstChild("Fluchkatana") or m:FindFirstChild("Fluchklinge") or m:FindFirstChild("Jagdmesser") end
function zeigeLadung(tool, an)
	local blau = Color3.fromRGB(90, 200, 255)
	tool.Energie.Transparency = an and 0 or 1
	for _, e in tool.Energie:GetChildren() do
		if e:IsA("ParticleEmitter") then e.Enabled = an end
	end
	tool.Klinge.PointLight.Enabled = an
	tool.Ader.Color = an and blau or Color3.fromRGB(70, 75, 90)
	tool.Ader.Material = an and Enum.Material.Neon or Enum.Material.SmoothPlastic
	local spur = tool.Klinge.Schnitt
	spur.Color = ColorSequence.new(an and Color3.fromRGB(200, 245, 255) or Color3.fromRGB(200, 205, 215), an and Color3.fromRGB(20, 90, 255) or Color3.fromRGB(150, 150, 160))
	spur.Lifetime, spur.LightEmission = an and 0.26 or 0.16, an and 1 or 0.6
end
local function setzeLadung(m, s, an)
	s.geladen = an
	m:SetAttribute("Geladen", an)
	local tool = waffeVon(m)
	if tool then zeigeLadung(tool, an) end
	if an then return end
	local p = Players:GetPlayerFromCharacter(m) -- auch weggesteckte Waffen erlöschen
	for _, name in { "Fluchklinge", "Speer", "Fluchkatana" } do
		local t = p and p:FindFirstChild("Backpack") and p.Backpack:FindFirstChild(name)
		if t then zeigeLadung(t, false) end
	end
end
-- Speer der Wachen: gleicher Aufbau wie die Fluchklinge, damit Aufladen und Klingenspur genauso funktionieren
function baueSpeer(char)
	local tool = baueMesser(char)
	tool.Name, tool.ToolTip = "Speer", "Speer der Wachen (T: aufladen, R: überladen)"
	local stahl, lack, gold = Color3.fromRGB(206, 212, 222), Color3.fromRGB(104, 24, 26), Color3.fromRGB(206, 170, 86)
	local function form(name, groesse, z, farbe, y)
		local p = tool:FindFirstChild(name)
		p.Size, p.Color = groesse, farbe or p.Color
		if p:FindFirstChild("Weld") then p.Weld.C0 = CFrame.new(0, y or 0, z) end
		return p
	end
	for _, p in tool:GetChildren() do
		if p.Name == "Saege" or p.Name == "Zahn" or p.Name == "Auge" then p:Destroy() end
	end
	form("Handle", Vector3.new(0.21, 0.21, 0.9), 0, Color3.fromRGB(30, 24, 28))
	form("Parierstange", Vector3.new(0.2, 0.62, 0.14), -3.85, gold)
	form("Knauf", Vector3.new(0.26, 0.26, 0.3), 2.5, stahl).Material = Enum.Material.Metal
	form("Klinge", Vector3.new(0.09, 0.4, 1.3), -4.6, stahl)
	form("Spitze", Vector3.new(0.09, 0.4, 0.6), -5.55, stahl)
	form("Ader", Vector3.new(0.11, 0.06, 1.3), -4.6, Color3.fromRGB(150, 156, 168))
	form("Energie", Vector3.new(0.34, 0.75, 2.3), -4.9)
	local function dazu(name, groesse, cf, farbe, mat)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color, p.Material = name, groesse, farbe, mat
		p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, true
		p.CFrame = cf
		local w = Instance.new("Weld")
		w.Part0, w.Part1, w.C0 = tool.Handle, p, cf
		w.Parent, p.Parent = p, tool
	end
	dazu("Schaft", Vector3.new(0.16, 0.16, 6.3), CFrame.new(0, 0, -0.75), lack, Enum.Material.Wood)
	for _, z in { -3.6, -2.9, 1.4, 2.2 } do dazu("Ring", Vector3.new(0.2, 0.2, 0.1), CFrame.new(0, 0, z), gold, Enum.Material.Metal) end
	for i = 0, 3 do dazu("Quaste", Vector3.new(0.07, 0.62, 0.07), CFrame.new(0, 0, -3.72) * CFrame.Angles(0, 0, i * math.pi / 2) * CFrame.new(0, -0.24, 0.12) * CFrame.Angles(0.5, 0, 0), Color3.fromRGB(190, 34, 32), Enum.Material.Fabric) end
	return tool
end

local function registriere(m)
	local hum = m:WaitForChild("Humanoid")
	hum.UseJumpPower = true
	hum.BreakJointsOnDeath = false
	local istSpieler = Players:GetPlayerFromCharacter(m) ~= nil
	if istSpieler then hum.WalkSpeed = Cfg.GehTempo end
	kaempfer[m] = { hum = hum, tempo = hum.WalkSpeed, kampf = istSpieler and Cfg.KampfTempo or nil, sprung = hum.JumpPower, haltung = 0, token = 0, frei = 0, stunBis = 0,
		combo = 0, letzter = 0, blockt = false, blockSeit = -9, blockEnde = -9, iframesBis = 0, ausweichAb = 0, letzterTreffer = 0, ko = false, koAnzahl = 0, willeAb = 0, max = 100, regen = 1, ausdauer = 100, verbrauchtAb = 0, willSprint = false, sprintet = false, fluch = 100, geladen = false, messer = false }
	m:SetAttribute("Haltung", 0)
	m:SetAttribute("Ausdauer", 100)
	setze(m, "")
	CollectionService:AddTag(m, "Kaempfer")
	m:SetAttribute("Messer", false)
	m:SetAttribute("Waffe", "")
	m:SetAttribute("Technik", "")
	m:SetAttribute("Geladen", false)
	m:SetAttribute("Fluch", 100)
	local spieler_ = Players:GetPlayerFromCharacter(m)
	if spieler_ then task.spawn(function() baueMesser(m).Parent = spieler_:WaitForChild("Backpack") end) end
	local ks = kaempfer[m]
	m:GetAttributeChangedSignal("KO"):Connect(function() ks.koSeit, ks.bodenTreffer = jetzt(), 0 end)
	m.AncestryChanged:Connect(function()
		if not m:IsDescendantOf(workspace) then kaempfer[m] = nil end
	end)
end

local function tempo(m, s)
	local t = jetzt()
	if s.reitet then -- im Sattel: der Client lenkt, hier steht nur das Höchsttempo
		local a = require(RS.PferdDaten).Arten[s.reitet]
		s.hum.WalkSpeed, s.hum.JumpPower = a.renn * (s.reitet == "Kuroba" and t < (m:GetAttribute("KraftBis") or 0) and 1.4 or 1) + 6, a.sprung
	elseif t < s.stunBis then
		s.hum.WalkSpeed, s.hum.JumpPower = 0, 0
	else
		s.hum.WalkSpeed = s.parkour == "Ducken" and Cfg.DuckTempo or s.blockt and (s.kampf or s.tempo) * 0.45 or (t < s.frei and (s.kampf or s.tempo) * 0.6 or (s.sprintet and Cfg.SprintTempo or s.tempo))
		if m:GetAttribute("Verstaerkt") then s.hum.WalkSpeed = s.hum.WalkSpeed * Cfg.FluchatemTempo + (not s.blockt and t >= s.frei and Cfg.FluchatemPlus or 0) end
		s.hum.WalkSpeed *= (s.wundTempo or 1) * (s.jagdTempo or 1) * (s.zugTempo or 1) * (s.lichtTempo or 1) -- Wunden, getragenes Tier, gespannter Bogen
		if t < (m:GetAttribute("LangsamBis") or 0) then s.hum.WalkSpeed = math.max(2, s.hum.WalkSpeed - Cfg.Blutmeer.langsam.minus) end -- aus dem Blutmeer befreit
		s.hum.JumpPower = s.sprung
	end
end

local function stun(m, s, dauer, aktion)
	if s.fest and not s.ko and aktion ~= "Pariert" and aktion ~= "Stun" then return end
	if s.reitet and require(game.ServerStorage.KampfAPI).reitTreffer(m, s, dauer, aktion) then return end -- der Rang-2-Fluch lässt sich nicht unterbrechen, nur parieren
	s.token += 1
	s.blockt = false
	s.stunBis = math.max(jetzt() + dauer, s.haltBis or 0) -- haltBis: die Blutkrallen halten ihn noch fest
	s.frei = s.stunBis
	setze(m, aktion)
	tempo(m, s)
	local token = s.token
	task.delay(dauer, function()
		if s.token == token then setze(m, jetzt() < (s.haltBis or 0) and "KrallenOpfer" or "") tempo(m, s) if s.halten and not s.ko then require(game.ServerStorage.KampfAPI).handle(m, "BlockStart") end end
	end)
end

local function blickt(von, zu, grenze)
	local d = (zu.Position - von.Position) * Vector3.new(1, 0, 1)
	return d.Magnitude < 0.1 or von.CFrame.LookVector:Dot(d.Unit) > grenze
end

local function neueZone(m, s)
	local breite = math.max(0.1, 0.26 - 0.05 * (s.koAnzahl - 1))
	m:SetAttribute("WBreite", breite)
	m:SetAttribute("WZiel", breite / 2 + math.random() * (1 - breite))
	m:SetAttribute("WTempo", 0.8 + 0.12 * s.koAnzahl)
	m:SetAttribute("WStart", jetzt())
end

local function aufstehen(m, s)
	s.ko = false
	m:SetAttribute("KO", false)
	m:SetAttribute("Ab", nil)
	s.hum.Health = 35
	s.blutetBis = nil
	s.ausdauer = s.max
	m:SetAttribute("Ausdauer", s.max)
	s.haltung = 0
	m:SetAttribute("Haltung", 0)
	s.iframesBis = jetzt() + 12
	stun(m, s, 11, "Aufstehen")
	FX:FireAllClients("Aufstehen", m.HumanoidRootPart.Position + Vector3.new(0, 2, 0), Vector3.yAxis, m)
end

local function sterben(m, s, taeter)
	if s.tot or (s.stattKO and s.stattKO(m, s)) then return end -- der Schatten der Verzweiflung stirbt nicht, er zerfällt
	s.tot, s.finisht = true, true
	if s.beiTod then task.spawn(s.beiTod, taeter) end -- Stadtbewohner: XP und Ruf
	local wer = taeter and Players:GetPlayerFromCharacter(taeter)
	if wer and not m:GetAttribute("Biest") then wer:SetAttribute("Getoetet", (wer:GetAttribute("Getoetet") or 0) + 1) end -- liegt bei Guidance auf der Waage
	m:SetAttribute("Tot", true)
	m:SetAttribute("Verstaerkt", false)
	m:SetAttribute("KO", false)
	task.delay(2.5, function()
		if not m.Parent then return end
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") or p:IsA("Decal") then
				game:GetService("TweenService"):Create(p, TweenInfo.new(1), { Transparency = 1 }):Play()
			end
		end
		task.wait(1.1)
		s.hum.Health = 0
	end)
end

local function knockout(m, s)
	if s.stattKO and s.stattKO(m, s) then return end
	s.ko, s.blockt, s.halten = true, false, false
	s.koAnzahl += 1
	s.token += 1
	s.stunBis = math.huge
	s.hum.Health = 1
	m:SetAttribute("KO", true)
	m:SetAttribute("WFort", 0)
	m:SetAttribute("KOStufe", s.koAnzahl)
	if s.koAnzahl > 1 then s.willeAb = jetzt() + 1.3 end -- wer im Fallen noch springt, versucht nicht gleich aufzustehen
	neueZone(m, s)
	setze(m, "KO")
	tempo(m, s)
	if m:GetAttribute("NPC") then
		local token = s.token
		task.delay(9, function()
			if s.ko and s.token == token and not s.finisht and m.Parent then m:SetAttribute("Ab", nil); (s.beimAufstehen or aufstehen)(m, s) end
		end)
	end
end

local clashes = {} -- [Model] = Clash

local function clashDruck(m)
	local c = clashes[m]
	if not c or not c.laeuft then return end
	local t = jetzt()
	if t - (c.letzter[m] or 0) < 0.07 then return end
	c.letzter[m] = t
	c.wert = math.clamp(c.wert + (m == c.opfer and 1 or -1) * Cfg.ClashProDruck, 0, 100)
	c.taeter:SetAttribute("ClashWert", c.wert)
	c.opfer:SetAttribute("ClashWert", c.wert)
end

local function exekution(m, s, z, zs)
	local root, zr = m:FindFirstChild("HumanoidRootPart"), z:FindFirstChild("HumanoidRootPart")
	if not root or not zr or zs.finisht or clashes[m] or clashes[z] then return end
	s.token += 1
	zs.token += 1
	local token = s.token
	s.blockt, zs.blockt, zs.halten, zs.willSprint, s.willSprint = false, false, false, false, false
	zs.ko, zs.finisht, zs.stunBis = true, true, math.huge
	z:SetAttribute("KO", false)
	s.frei, s.stunBis, s.iframesBis = jetzt() + 30, jetzt() + 30, jetzt() + 30
	local d = (zr.Position - root.Position) * Vector3.new(1, 0, 1)
	d = d.Magnitude > 0.1 and d.Unit or root.CFrame.LookVector
	root.Anchored, zr.Anchored = true, true
	local speer = m:GetAttribute("Waffe") == "Speer"
	local katana = m:GetAttribute("Waffe") == "Fluchkatana"
	local weite = speer and SpeerSzenen.abstand or katana and 3.9 or 2.4
	local ort = Vector3.new(root.Position.X, zr.Position.Y, root.Position.Z)
	if speer or katana then -- langer Schaft: das Opfer bleibt, der Täter geht auf Abstand; steht hinter ihm etwas, rückt alles nach vorn
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.FilterDescendantsInstances = CollectionService:GetTagged("Kaempfer")
		local wand = workspace:Raycast(zr.Position, -d * (weite + 1.2), rp)
		ort = zr.Position - d * (wand and math.max(0, wand.Distance - 1.2) or weite)
	end
	z:SetAttribute("GegenSpeer", speer or nil)
	root.CFrame = CFrame.lookAt(ort, ort + d)
	zr.CFrame = CFrame.lookAt(ort + d * weite, ort)
	tempo(m, s)
	tempo(z, zs)
	umdrehen(m, not speer and not katana)
	setze(m, "Ausholen")
	setze(z, "Exekuiert")
	local kopf = speer and ort + d * (weite - 1.5) - Vector3.new(0, 0.8, 0) or ort + d * (weite - 0.6 * (katana and 1 or 0)) + Vector3.new(0, 0.7, 0)
	FX:FireAllClients("ExekutionStart", kopf, d, z, nil, m)

	local c = { taeter = m, opfer = z, wert = 50, letzter = {}, laeuft = false }
	clashes[m], clashes[z] = c, c

	local function lebt()
		return m.Parent and z.Parent and s.hum.Health > 0 and zs.hum.Health > 0 and s.token == token
	end
	local function ende()
		clashes[m], clashes[z] = nil, nil
		for _, f in { m, z } do
			f:SetAttribute("ClashRolle", nil)
			f:SetAttribute("ClashWert", nil)
		end
	end
	local function freigeben(f, fs)
		if not f.Parent or fs.hum.Health <= 0 then return end
		local r = f:FindFirstChild("HumanoidRootPart")
		if r then r.Anchored = false end
		fs.stunBis, fs.frei, fs.finisht, fs.ko = 0, 0, false, false
		fs.iframesBis = jetzt() + 1.5
		f:SetAttribute("GegenSpeer", nil)
		setze(f, "")
		tempo(f, fs)
	end

	task.spawn(function()
		task.wait(1)
		if lebt() then
			c.laeuft = true
			m:SetAttribute("ClashRolle", "A")
			z:SetAttribute("ClashRolle", "V")
			m:SetAttribute("ClashWert", 50)
			z:SetAttribute("ClashWert", 50)
			setze(m, "ClashA")
			setze(z, "ClashV")
			FX:FireAllClients("ClashStart", kopf, d, z, nil, m)
			local schluss = jetzt() + Cfg.ClashDauer
			local npcZeit = {}
			while lebt() and jetzt() < schluss and c.wert > 0 and c.wert < 100 do
				task.wait(0.05)
				for _, f in { m, z } do
					if f:GetAttribute("NPC") and jetzt() >= (npcZeit[f] or (schluss - Cfg.ClashDauer + 0.6)) then
						npcZeit[f] = jetzt() + math.random(17, 25) / 100
						clashDruck(f)
					end
				end
			end
			c.laeuft = false
		end
		if not lebt() then -- jemand ist weg: beide freigeben
			ende()
			freigeben(m, s)
			freigeben(z, zs)
			return
		end

		if c.wert > 50 then
			-- Opfer gewinnt und dreht den Spieß um
			setze(z, "Konter")
			setze(m, "Gekontert")
			umdrehen(m, false)
			task.wait(0.45)
			FX:FireAllClients("Konter", (root.Position + zr.Position) / 2 + Vector3.new(0, 0.8, 0), -d, z, nil, m)
			game:GetService("TweenService"):Create(root, TweenInfo.new(0.45, Enum.EasingStyle.Quart), { CFrame = root.CFrame - d * 7 }):Play()
			s.hum.Health = math.max(1, s.hum.Health - 25)
			setzeLadung(m, s, false)
			s.fluch = math.max(0, s.fluch - 30)
			task.wait(1.3)
			ende()
			zs.hum.Health = math.max(zs.hum.Health, 30)
			freigeben(z, zs)
			if m.Parent and s.hum.Health > 0 then
				root.Anchored = false
				s.iframesBis, s.finisht = 0, false
				stun(m, s, 2, "Stun")
			end
		elseif speer then
			-- zu Boden werfen, dann von oben ins Herz
			ende()
			clashes[m] = c -- solange die Szene läuft, erlischt die Ladung nicht
			local zeiten = SpeerSzenen.zeiten.SpeerHerz
			setze(m, "SpeerHerz")
			setze(z, "SpeerHerzOpfer")
			local mitte = Vector3.new(zr.Position.X, bodenY(zr.Position), zr.Position.Z)
			FX:FireAllClients("SpeerSzene", mitte, d, z, "SpeerHerz", m)
			task.wait(zeiten.griff)
			if m.Parent then umdrehen(m, true) end
			task.wait(zeiten.stich - zeiten.griff)
			sterben(z, zs, m)
			task.wait(zeiten.ende - zeiten.stich)
			clashes[m] = nil
			if m.Parent and s.hum.Health > 0 then
				umdrehen(m, false)
				local e = zr.Parent and Vector3.new(zr.Position.X, root.Position.Y, zr.Position.Z) + d * SpeerSzenen.wege.SpeerHerz(zeiten.ende) or root.Position
				root.CFrame = CFrame.lookAt(e, e + d)
				freigeben(m, s)
			end
		elseif katana then -- ein Schnitt schräg durch den Körper
			ende()
			clashes[m] = c
			require(game.ServerStorage.KampfAPI).katSzene("KatSchraeg", m, s, z, zs, d, function() clashes[m] = nil end)
		else
			ende()
			setze(m, "Exekution")
			m:SetAttribute("AktionStart", jetzt() - 0.95)
			task.wait(0.2)
			FX:FireAllClients("Kopfstich", kopf, d, z, nil, m)
			task.wait(0.5)
			FX:FireAllClients("Drehen", kopf, d, z, nil, m)
			task.wait(0.6)
			FX:FireAllClients("Herausziehen", kopf, d, z, nil, m)
			sterben(z, zs, m)
			task.wait(0.75)
			if m.Parent and s.hum.Health > 0 then
				umdrehen(m, false)
				freigeben(m, s)
			end
		end
	end)
end

local function enthauptung(m, s, z, zs)
	local root, zr = m:FindFirstChild("HumanoidRootPart"), z:FindFirstChild("HumanoidRootPart")
	if not root or not zr or zs.finisht then return end
	s.token += 1
	local token = s.token
	zs.finisht, zs.stunBis = true, math.huge
	s.blockt, s.willSprint = false, false
	s.frei, s.stunBis, s.iframesBis = jetzt() + 8.4, jetzt() + 8.4, jetzt() + 8.4
	local blick = zr.CFrame.LookVector * Vector3.new(1, 0, 1)
	-- beide auf Bodenhöhe stellen (Liegende oder Gestapelte schweben sonst)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = game:GetService("CollectionService"):GetTagged("Kaempfer")
	local boden = workspace:Raycast(zr.Position + Vector3.new(0, 3, 0), Vector3.new(0, -30, 0), rp)
	local function hoehe(st, r) return boden and boden.Position.Y + st.hum.HipHeight + r.Size.Y / 2 or zr.Position.Y end
	local zPos = Vector3.new(zr.Position.X, hoehe(zs, zr), zr.Position.Z)
	local ort = Vector3.new(zPos.X, hoehe(s, root), zPos.Z) + blick.Unit * 3.2
	root.Anchored, zr.Anchored = true, true
	zr.CFrame = CFrame.lookAt(zPos, zPos + blick.Unit)
	root.CFrame = CFrame.lookAt(ort, Vector3.new(zPos.X, ort.Y, zPos.Z))
	tempo(m, s)
	setze(m, "Enthaupten")
	setze(z, "Gehoben")
	FX:FireAllClients("HebenStart", zr.Position, -blick.Unit, z, nil, m)
	task.spawn(function()
		task.wait(6)
		local gilt = s.token == token and s.hum.Health > 0 and m.Parent and z.Parent
		if gilt then
			FX:FireAllClients("Enthaupten", zr.Position + Vector3.new(0, 1.3, 0), -blick.Unit, z, nil, m)
			task.wait(0.5)
			sterben(z, zs, m)
			task.wait(1.9)
		end
		if root.Parent then root.Anchored = false end
		if m.Parent and s.hum.Health > 0 then
			setze(m, "")
			tempo(m, s)
		end
		if not zs.tot and z.Parent and zs.hum.Health > 0 then -- abgebrochen
			zs.finisht = false
			zr.Anchored = false
			setze(z, "KO")
		end
	end)
end

-- Finisher mit dem Speer: das Opfer kriecht weg, Speer ins Bein, Dolch in den Rücken (Bild und Ton: SpeerSzeneClient)
function kriechRichtung(pos, d, eigene) -- freie Richtung zum Wegkriechen suchen
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = CollectionService:GetTagged("Kaempfer")
	local boden = bodenY(pos)
	for _, w in { 0, 40, -40, 80, -80, 130, -130, 180 } do
		local r = CFrame.Angles(0, math.rad(w), 0):VectorToWorldSpace(d)
		local frei = true
		for _, h in { 0.8, 2.6 } do
			local von = Vector3.new(pos.X, boden + h, pos.Z)
			if workspace:Raycast(von, r * SpeerSzenen.strecke, rp) or workspace:Raycast(von, r * -4.4, rp) then frei = false end
		end
		for _, l in { -3.4, 3, 6 } do if math.abs(bodenY(pos + r * l) - boden) > 0.6 then frei = false end end
		if frei then return r end
	end
	return d
end
function dolchVorlage(m) -- der Dolch, den die Clients in den Szenen in die Hand legen
	if RS:FindFirstChild("DolchVorlage") then return end
	local tool, v = baueMesser(m), Instance.new("Model")
	v.Name = "DolchVorlage"
	for _, p in tool:GetChildren() do p.Parent = v end
	v.Parent = RS
	tool:Destroy()
end
function speerFinisher(m, s, z, zs)
	local root, zr = m.HumanoidRootPart, z.HumanoidRootPart
	local name, zeiten, wege = "SpeerKriech", SpeerSzenen.zeiten.SpeerKriech, SpeerSzenen.wege
	zs.finisht = true
	s.token += 1
	local token = s.token
	s.blockt, s.willSprint = false, false
	local bis = jetzt() + zeiten.ende
	s.frei, s.stunBis, s.iframesBis = bis, bis, bis
	local blick = zr.CFrame.LookVector * Vector3.new(1, 0, 1)
	local d = kriechRichtung(zr.Position, blick.Magnitude > 0.1 and -blick.Unit or -Vector3.zAxis) -- der Kopf liegt entgegen der Blickrichtung
	local boden = bodenY(zr.Position)
	local mitte = Vector3.new(zr.Position.X, boden, zr.Position.Z)
	local function ort(clip, t, st, r) return mitte + d * wege[clip](t) + Vector3.new(0, st.hum.HipHeight + r.Size.Y / 2, 0) end
	root.Anchored, zr.Anchored = true, true
	local a, b = ort(name, 0, s, root), ort(name .. "Opfer", 0, zs, zr)
	root.CFrame, zr.CFrame = CFrame.lookAt(a, a + d), CFrame.lookAt(b, b - d)
	tempo(m, s)
	umdrehen(m, true)
	dolchVorlage(m)
	setze(m, name)
	setze(z, name .. "Opfer")
	FX:FireAllClients("SpeerSzene", mitte, d, z, name, m)
	task.delay(zeiten.stich, function()
		if s.token == token and s.hum.Health > 0 and m.Parent and z.Parent then sterben(z, zs, m) end
	end)
	task.delay(zeiten.ende, function()
		local gilt = m.Parent and s.token == token
		if gilt and root.Parent then
			local e = ort(name, zeiten.ende, s, root)
			root.CFrame = CFrame.lookAt(e, e + d)
		end
		if root.Parent then root.Anchored = false end
		if m.Parent then umdrehen(m, false) end
		if z.Parent and zr.Parent then
			local e = ort(name .. "Opfer", zeiten.ende, zs, zr)
			zr.CFrame = CFrame.lookAt(e, e - d)
			if not zs.tot and zs.hum.Health > 0 then -- abgebrochen
				zs.finisht = false
				zr.Anchored = false
				setze(z, "KO")
			end
		end
		if gilt and s.hum.Health > 0 then s.frei, s.stunBis = 0, 0 setze(m, "") tempo(m, s) end
	end)
end

local function finisher(m, s)
	local root = m:FindFirstChild("HumanoidRootPart")
	if not root or s.ko or jetzt() < s.frei or jetzt() < s.stunBis then return end
	if m:GetAttribute("GuAura") and require(game.ServerStorage.KampfAPI).guNahe(m) then return end -- Guidance: hier wird gerichtet, nicht hingerichtet
	for z, zs in kaempfer do
		local zr = z:FindFirstChild("HumanoidRootPart")
		if z == m or not zs.ko or zs.finisht or not zr or (zr.Position - root.Position).Magnitude > 8 then continue end
		if z:GetAttribute("Biest") then fluchFinisher(m, s, z, zs) return end
		if m:GetAttribute("Schattenform") then require(game.ServerStorage.KampfAPI).zerreisse(m, s, z, zs) return end -- Verzweiflung: die Tentakel erledigen es, egal mit welcher Waffe
		if s.messer and m:GetAttribute("Waffe") == "Fluchkatana" then require(game.ServerStorage.KampfAPI).katSzene(s.geladen and "KatEhre" or "KatArme", m, s, z, zs) return end
		if s.messer and not s.geladen and m:GetAttribute("Waffe") == "Speer" then speerFinisher(m, s, z, zs) return end
		if s.messer and s.geladen then exekution(m, s, z, zs) return end
		if s.messer then enthauptung(m, s, z, zs) return end
		zs.finisht = true
		s.token += 1
		local token = s.token
		s.blockt = false
		s.frei, s.iframesBis, s.stunBis = jetzt() + 3.2, jetzt() + 3.2, jetzt() + 3.2
		-- Liegender Körper erstreckt sich hinter seiner Blickrichtung
		local brust = zr.Position - zr.CFrame.LookVector * 1.4
		local pos = brust + zr.CFrame.RightVector * 2.1
		pos = Vector3.new(pos.X, zr.Position.Y, pos.Z)
		zr.Anchored = true
		root.Anchored = true
		root.CFrame = CFrame.lookAt(pos, Vector3.new(brust.X, pos.Y, brust.Z))
		tempo(m, s)
		setze(m, "Finisher")
		setze(z, "Opfer")
		FX:FireAllClients("FinisherStart", brust, root.CFrame.LookVector, z, nil, m)
		for i, zeit in { 0.55, 0.95, 1.35, 2.35 } do
			task.delay(zeit, function()
				if s.token ~= token or s.hum.Health <= 0 or not z.Parent then return end
				FX:FireAllClients(i == 4 and "Todesstoss" or "Finish", brust - Vector3.new(0, 1.8, 0), root.CFrame.LookVector, z, nil, m)
				if i == 4 then sterben(z, zs, m) end
			end)
		end
		task.delay(3.2, function()
			if root.Parent then root.Anchored = false end
			if not zs.tot and zs.hum.Health > 0 then -- abgebrochen
				zs.finisht = false
				if zr.Parent then zr.Anchored = false end
				setze(z, "KO")
			end
			if s.hum.Health > 0 then setze(m, "") tempo(m, s) end
		end)
		return
	end
end

-- Aufstehen geht nur einmal pro Leben. Beim zweiten Versuch gibt der Körper auf, danach ist es vorbei.
local function zusammenbruch(m, s)
	s.willeAb = jetzt() + 12
	s.token += 1
	local token = s.token
	setze(m, "Zusammenbruch")
	FX:FireAllClients("Zusammenbruch", m.HumanoidRootPart.Position, Vector3.yAxis, m)
	task.delay(9, function() if s.token == token and s.ko and not s.finisht and m.Parent and s.hum.Health > 0 then sterben(m, s) end end)
end

local function wille(m, s, zeitpunkt)
	local t = jetzt()
	if s.finisht or t < s.willeAb or type(zeitpunkt) ~= "number" or math.abs(t - zeitpunkt) > 0.6 then return end
	if s.koAnzahl > 1 then zusammenbruch(m, s) return end
	s.willeAb = t + 0.25
	local x = ((zeitpunkt - m:GetAttribute("WStart")) * m:GetAttribute("WTempo")) % 2
	local marke = 1 - math.abs(x - 1)
	local fort = m:GetAttribute("WFort")
	if math.abs(marke - m:GetAttribute("WZiel")) <= m:GetAttribute("WBreite") / 2 + 0.025 then
		fort += 1
	else
		fort = math.max(0, fort - 1)
	end
	m:SetAttribute("WFort", fort)
	if fort >= 3 then aufstehen(m, s) else neueZone(m, s) end
end

---------------------------------------------------------------- Lila Fluch: Niedergang und Finisher
local FinFX = RS:FindFirstChild("FinisherFX") or game.ReplicatedStorage.FinisherFX
local Tween = game:GetService("TweenService")
function bodenY(pos)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = game:GetService("CollectionService"):GetTagged("Kaempfer")
	local hit = workspace:Raycast(pos + Vector3.new(0, 3, 0), Vector3.new(0, -40, 0), rp)
	return hit and hit.Position.Y or 0
end
function gleite(teil, ziel, zeit, stil, richtung)
	Tween:Create(teil, TweenInfo.new(zeit, stil or Enum.EasingStyle.Sine, richtung or Enum.EasingDirection.InOut), { CFrame = ziel }):Play()
end

function fluchNieder(m, s)
	if s.niederlage then s.niederlage(m, s) return end -- Bosse haben ihr eigenes Ende
	local root = m.HumanoidRootPart
	s.ko, s.blockt = true, false
	s.token += 1
	local token = s.token
	s.stunBis, s.frei = math.huge, math.huge
	s.hum.Health = 1
	local blick = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	blick = blick.Magnitude > 0.1 and blick.Unit or Vector3.zAxis
	local boden = bodenY(root.Position)
	local pos = Vector3.new(root.Position.X, boden + (s.flach or 1.05), root.Position.Z)
	root.Anchored = true
	gleite(root, CFrame.lookAt(pos, pos + blick) * CFrame.Angles(math.pi / 2, 0, 0), 0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	m:SetAttribute("Liegt", true)
	m:SetAttribute("KO", true)
	setze(m, "KO")
	task.delay(Cfg.FluchAmBoden, function()
		if not m.Parent or s.token ~= token or s.finisht or s.hum.Health <= 0 then return end
		local oben = Vector3.new(pos.X, boden + (s.hoch or 3.8), pos.Z)
		gleite(root, CFrame.lookAt(oben, oben + blick), 0.6)
		m:SetAttribute("Liegt", false)
		m:SetAttribute("KO", false)
		setze(m, "")
		task.wait(0.65)
		if not m.Parent or s.hum.Health <= 0 then return end
		root.Anchored = false
		root:SetNetworkOwner(nil)
		s.hum.Health = s.hum.MaxHealth * 0.3
		s.ko, s.stunBis, s.frei = false, 0, 0
	end)
end

local FIN = { Hand = { 6.5, 4.8 }, Messer = { 4.0, 3.3 }, Exorz = { 7.0, 6.2 } }
function fluchFinisher(m, s, z, zs)
	if zs.eigenFinisher then zs.eigenFinisher(m, s, z, zs) return end -- Flüche aus dem Kuromori: WaldFluchServer
	if s.messer and m:GetAttribute("Waffe") == "Speer" then fluchSpeer(m, s, z, zs) return end
	local root, zr = m.HumanoidRootPart, z.HumanoidRootPart
	local art = s.messer and (s.geladen and "Exorz" or "Messer") or "Hand"
	local dauer, tod = FIN[art][1], FIN[art][2]
	zs.finisht = true
	s.token += 1
	local token = s.token
	local t = jetzt()
	s.blockt, s.willSprint = false, false
	s.frei, s.stunBis, s.iframesBis = t + dauer, t + dauer, t + dauer
	m:SetAttribute("Verstaerkt", false)
	local kopfwaerts = (zr.CFrame.UpVector * Vector3.new(1, 0, 1)).Unit
	local boden = bodenY(zr.Position)
	local brust = zr.CFrame:PointToWorldSpace(Vector3.new(0, 1.4, 0))
	local sitz = Vector3.new(brust.X, boden + 3.45, brust.Z) + kopfwaerts * 0.3
	local ziel = CFrame.lookAt(sitz, sitz + kopfwaerts)
	local start = root.Position
	root.Anchored = true
	root.CFrame = CFrame.lookAt(start, Vector3.new(brust.X, start.Y, brust.Z))
	tempo(m, s)
	if art ~= "Hand" then umdrehen(m, true) end
	setze(m, "FFin" .. art)
	setze(z, "FOpfer")
	z:SetAttribute("KO", false)
	FinFX:FireAllClients(art, m, z)
	gleite(root, CFrame.lookAt((start + sitz) / 2 + Vector3.new(0, 3.5, 0), (start + sitz) / 2 + Vector3.new(0, 3.5, 0) + kopfwaerts), 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	task.delay(0.36, function() if s.token == token then gleite(root, ziel, 0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.In) end end)
	task.spawn(function()
		local function gilt() return m.Parent and z.Parent and s.token == token and s.hum.Health > 0 end
		task.wait(tod)
		local fertig = gilt()
		if fertig then
			local p = Players:GetPlayerFromCharacter(m)
			if p then
				zs.beitrag = zs.beitrag or {}
				zs.beitrag[p] = true
				if art == "Exorz" then zs.exorzist = p end
			end
			zs.hum.Health = 0
			task.wait(dauer - tod)
		end
		if root.Parent then
			root.Anchored = false
			if m.Parent and s.hum.Health > 0 then
				local ab = Vector3.new(sitz.X, boden + 3.1, sitz.Z) + ziel.RightVector * 3.2
				root.CFrame = CFrame.lookAt(ab, ab + kopfwaerts)
				umdrehen(m, false)
				if art == "Exorz" then setzeLadung(m, s, false) end
				s.frei, s.stunBis = 0, 0
				setze(m, "")
				tempo(m, s)
			end
		end
		if not fertig and z.Parent and zs.hum.Health > 0 then -- abgebrochen
			zs.finisht = false
			setze(z, "KO")
			z:SetAttribute("KO", true)
		end
	end)
end

-- Finisher am lila Fluch mit dem Speer (Bild und Ton: SpeerSpezialClient)
function freieBahn(pos, d, zurueck, vor) -- d so drehen, dass vor und hinter dem Fluch Platz ist
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = CollectionService:GetTagged("Kaempfer")
	local boden = bodenY(pos)
	for _, w in { 0, 25, -25, 50, -50, 80, -80, 115, -115, 150, -150, 180 } do
		local r = CFrame.Angles(0, math.rad(w), 0):VectorToWorldSpace(d)
		local von, frei = Vector3.new(pos.X, boden + 2, pos.Z), true
		for _, seite in { 0, 2.4 } do
			local a = von + r:Cross(Vector3.yAxis) * seite
			if workspace:Raycast(a, r * vor, rp) or workspace:Raycast(a, r * -zurueck, rp) then frei = false end
		end
		for _, l in { -zurueck, -6, 5, vor } do if math.abs(bodenY(pos + r * l) - boden) > 0.8 then frei = false end end
		if frei then return r end
	end
	return d
end
function fluchSpeer(m, s, z, zs)
	local root, zr = m.HumanoidRootPart, z.HumanoidRootPart
	local art = (s.geladen or m:GetAttribute("Ueberladen")) and "FSpeerExorz" or "FSpeer"
	local exorz, zt = art == "FSpeerExorz", Spezial.zeiten[art]
	zs.finisht = true
	s.token += 1
	local token = s.token
	local bis = jetzt() + zt.ende
	s.blockt, s.willSprint = false, false
	s.frei, s.stunBis, s.iframesBis = bis, bis, bis
	entladen(m, s)
	m:SetAttribute("Verstaerkt", false)
	local d = (zr.CFrame.UpVector * Vector3.new(1, 0, 1)).Unit -- dahin zeigt der Kopf
	local boden = bodenY(zr.Position)
	local mitte = Vector3.new(zr.Position.X, boden, zr.Position.Z)
	if not exorz then d = freieBahn(zr.Position, d, 13, 11) end
	local hoch = Vector3.new(0, s.hum.HipHeight + root.Size.Y / 2, 0)
	root.Anchored = true
	tempo(m, s)
	umdrehen(m, exorz)
	dolchVorlage(m)
	setze(m, art)
	setze(z, exorz and "FMatt" or "FSpeerOpfer")
	z:SetAttribute("KO", false)
	if not exorz then
		z:SetAttribute("Liegt", false)
		task.delay(zt.ziehen, function() if s.token == token and m.Parent then umdrehen(m, true) end end)
	end
	SpeerFX:FireAllClients("FluchSzene", m, z, art, { mitte = mitte, d = d, hoch = boden + hoch.Y, von = root.CFrame, vonFluch = zr.CFrame })
	if exorz then FinFX:FireAllClients("SpeerExorz", m, z) end
	task.spawn(function()
		local function gilt() return m.Parent and z.Parent and s.token == token and s.hum.Health > 0 end
		task.wait(zt.tod)
		local fertig = gilt()
		if fertig then
			local p = Players:GetPlayerFromCharacter(m)
			if p then
				zs.beitrag = zs.beitrag or {}
				zs.beitrag[p] = true
				if exorz then zs.exorzist = p end
			end
			if not exorz then
				local l, h, kipp = Spezial.fluchKoerper(zt.ende)
				local o = mitte + d * l + Vector3.new(0, h, 0)
				zr.CFrame = CFrame.lookAt(o, o - d) * CFrame.Angles(math.rad(kipp), 0, 0)
				z:SetAttribute("Liegt", true)
			end
			zs.hum.Health = 0
			task.wait(zt.ende - zt.tod)
		end
		if root.Parent then
			if m.Parent and s.token == token and s.hum.Health > 0 then
				local o = mitte + d * (exorz and Spezial.standExorz or Spezial.wege.FSpeer(zt.ende)) + hoch
				if fertig then root.CFrame = CFrame.lookAt(o, o - d) end
				umdrehen(m, false)
				if exorz then setzeLadung(m, s, false) end
				s.frei, s.stunBis = 0, 0
				setze(m, "")
				tempo(m, s)
			end
			root.Anchored = false
		end
		if not fertig and z.Parent and zs.hum.Health > 0 then -- abgebrochen
			zs.finisht = false
			fluchNieder(z, zs)
		end
	end)
end

---------------------------------------------------------------- Spezialangriff des Speers: überladen und wegschleudern
function entladen(m, s)
	s.ueberladen = nil
	m:SetAttribute("Ueberladen", nil)
end
function ueberladen(m, s, t, danach)
	local U = Cfg.Ueberladung
	if s.fluch < U.kosten then FX:FireAllClients("TechnikLeer", m.HumanoidRootPart.Position, Vector3.yAxis, m, "Zu wenig Cursed Energy") return end
	s.token += 1
	local token = s.token
	s.frei = t + U.laden
	setze(m, "Ueberladen")
	tempo(m, s)
	SpeerFX:FireAllClients("Laden", m)
	task.delay(U.laden * 0.84, function()
		if s.token ~= token or s.ko or s.hum.Health <= 0 or m:GetAttribute("Waffe") ~= "Speer" then return end
		s.fluch = math.max(0, s.fluch - U.kosten)
		s.ueberladen = jetzt() + U.dauer
		m:SetAttribute("Ueberladen", true)
	end)
	task.delay(U.laden, function()
		if s.token ~= token then return end
		setze(m, "")
		tempo(m, s)
		danach()
	end)
end
-- Flugbahn berechnen: wo ist eine Wand, wo der Boden
function flugbahn(pos, d, hoch, weite)
	local rp = RaycastParams.new()
	rp.FilterType, rp.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
	rp.FilterDescendantsInstances = CollectionService:GetTagged("Kaempfer")
	local p = { start = pos, d = d, D = weite, T = weite / 62, H = 3.4, yEnd = pos.Y, warte = 0.12, frac = 1 }
	local unten = workspace:Raycast(pos + d * weite + Vector3.new(0, 4, 0), Vector3.new(0, -60, 0), rp)
	if unten then p.yEnd = unten.Position.Y + hoch end
	local vor, n = pos, 24
	for i = 1, n do
		local q = Spezial.bahn(p, i / n)
		local weg = q - vor
		local hit = workspace:Spherecast(vor, 1.1, weg, rp) or workspace:Raycast(vor, weg + d * 1.1, rp)
		if hit and math.abs(hit.Normal.Y) < 0.6 then
			p.frac = (i - 1 + math.clamp((hit.Position - vor):Dot(d) - 1.1, 0, weg.Magnitude) / weg.Magnitude) / n
			return p, hit
		elseif hit and hit.Normal.Y >= 0.6 and i > 4 then -- Dach oder Stufe
			p.frac, p.landY = i / n, hit.Position.Y + hoch
			return p
		end
		vor = q
	end
	return p
end
function wandFolge() -- welches Körperteil zerspringt, und überlebt er das
	local summe = 0
	for _, w in Cfg.Wandaufprall do summe += w.gewicht end
	local x = math.random() * summe
	for _, w in Cfg.Wandaufprall do
		x -= w.gewicht
		if x <= 0 then
			local teil = (w.teil == "Bein" or w.teil == "Arm") and w.teil .. (math.random() < 0.5 and "R" or "L") or w.teil
			return Cfg.Zerstueckeln and teil or nil, math.random() < w.tod
		end
	end
	return nil, true
end
function schleudere(angreifer, a, m, s, richtung, schaden)
	local root = m.HumanoidRootPart
	local d = richtung * Vector3.new(1, 0, 1)
	d = d.Magnitude > 0.1 and d.Unit or Vector3.zAxis
	s.token += 1
	local token = s.token
	s.blockt, s.halten, s.willSprint, s.sprintet = false, false, false, false
	s.finisht, s.parkour = true, nil -- niemand sonst greift in den Flug ein
	m:SetAttribute("Parkour", "")
	m:SetAttribute("Sprint", false)
	s.stunBis, s.frei, s.iframesBis = math.huge, math.huge, jetzt() + 8
	local toedlich = s.hum.Health - schaden <= 0
	s.hum.Health = math.max(1, s.hum.Health - schaden)
	root.Anchored = true
	tempo(m, s)
	local hoch = s.biest and (s.hoch or 3.8) or s.hum.HipHeight + root.Size.Y / 2
	local p, wand = flugbahn(root.Position, d, hoch, (a.geladen and Cfg.Ueberladung.weiteGeladen or Cfg.Ueberladung.weite) * (s.biest and 0.75 or 1))
	setze(m, s.biest and "FFlug" or "Geschleudert")
	SpeerFX:FireAllClients("Schleuder", m, p, angreifer, jetzt())
	local function frei()
		root.Anchored = false
		s.finisht, s.iframesBis = false, 0
		if m:GetAttribute("NPC") then root:SetNetworkOwner(nil) end
	end
	local function lebt() return m.Parent and root.Parent and s.token == token and s.hum.Health > 0 end
	task.delay(Spezial.dauer(p), function()
		if not lebt() then return end
		local o = Spezial.bahn(p, p.frac)
		if not wand then
			o = Vector3.new(o.X, p.landY or p.yEnd, o.Z)
			root.CFrame = CFrame.lookAt(o, o - d)
			SpeerFX:FireAllClients("Boden", m, o - Vector3.new(0, hoch, 0), angreifer)
			frei()
			if toedlich then
				if s.biest then s.finisht = false fluchNieder(m, s) else knockout(m, s) FX:FireAllClients("KO", o, d, m, schaden, angreifer) end
			else stun(m, s, s.biest and 0.9 or 1.6, s.biest and "Zucken" or "Gelandet") end
			return
		end
		local n = wand.Normal * Vector3.new(1, 0, 1)
		n = n.Magnitude > 0.1 and n.Unit or -d
		local info = { von = o, n = n, punkt = wand.Position, farbe = wand.Instance:IsA("BasePart") and wand.Instance.Color or nil }
		local teil, tot
		if not s.biest then teil, tot = wandFolge() end
		local ziel = o + n * (s.biest and 2.6 or tot and 0.5 or 2.6)
		ziel = Vector3.new(ziel.X, bodenY(Vector3.new(ziel.X, o.Y, ziel.Z)) + hoch, ziel.Z)
		info.bis, info.teil, info.tot = ziel, teil, tot
		root.CFrame = CFrame.lookAt(ziel, ziel + n)
		if not s.biest then setze(m, tot and "WandTot" or "WandKO") end
		m:SetAttribute("Ab", teil)
		SpeerFX:FireAllClients("Wand", m, info, angreifer)
		if tot then
			s.hum.Health = 1
			sterben(m, s, angreifer)
			return
		end
		if s.biest then
			local rest = s.hum.Health - Cfg.WandSchadenFluch
			s.hum.Health = math.max(1, rest)
			task.wait(0.35)
			if not lebt() then return end
			frei()
			if toedlich or rest <= 0 then fluchNieder(m, s) else stun(m, s, 1.4, "Pariert") end
			return
		end
		task.wait(1.1)
		if not lebt() then return end
		frei()
		knockout(m, s)
		FX:FireAllClients("KO", ziel, n, m, schaden, angreifer)
	end)
end

-- Der Fluch hebt sein Opfer am Kopf hoch und zerreißt es
function fluchReiss(m, s, z, zs)
	local root, zr = m.HumanoidRootPart, z.HumanoidRootPart
	zs.finisht = true
	s.token += 1
	local token = s.token
	s.blockt = false
	s.frei = jetzt() + 6.2
	local d = (zr.Position - root.Position) * Vector3.new(1, 0, 1)
	d = d.Magnitude > 0.5 and d.Unit or root.CFrame.LookVector
	local boden = bodenY(zr.Position)
	local stand = Vector3.new(zr.Position.X, boden + 3.8, zr.Position.Z) - d * 3.9
	root.Anchored, zr.Anchored = true, true
	root.CFrame = CFrame.lookAt(stand, stand + d)
	local rechts = root.CFrame.RightVector
	z:SetAttribute("Gepackt", true)
	z:SetAttribute("KO", false)
	setze(m, "FReiss")
	setze(z, "FGepackt")
	FinFX:FireAllClients("Reiss", m, z)
	task.spawn(function()
		local function gilt() return m.Parent and z.Parent and s.token == token and not s.ko and s.hum.Health > 0 and zs.hum.Health > 0 end
		local function abbruch()
			if z.Parent and not zs.tot and zs.hum.Health > 0 then
				zs.finisht = false
				zr.Anchored = false
				z:SetAttribute("Gepackt", false)
				z:SetAttribute("KO", true)
				setze(z, "KO")
			end
			if root.Parent and not s.ko and s.hum.Health > 0 then root.Anchored = false end
		end
		task.wait(0.8)
		if not gilt() then abbruch() return end
		local haengt = stand + d * 3.9 + rechts * 1.9
		haengt = Vector3.new(haengt.X, boden + 4.6, haengt.Z)
		gleite(zr, CFrame.lookAt(haengt, haengt - d), 0.7)
		task.wait(1.6)
		if not gilt() then abbruch() return end
		local quer = Vector3.new(stand.X, boden + 5.3, stand.Z) + d * 3.9 + rechts * 0.5
		gleite(zr, CFrame.fromMatrix(quer, rechts:Cross(d), rechts, d), 0.6)
		task.wait(2.9)
		if not gilt() then abbruch() return end
		sterben(z, zs, m) -- erst jetzt, als die Leiche aufschlägt
		task.wait(0.5)
		if root.Parent and not s.ko and s.hum.Health > 0 then root.Anchored = false root:SetNetworkOwner(nil) end
	end)
end

-- Damage Duplication: hinter dem Getroffenen schlägt eine Schattenhand mit derselben Waffe und demselben Schaden zu
function schattenschlag(angreifer, a, m, s, schaden)
	if angreifer:GetAttribute("Technik") ~= "Schatten" or not a.messer or a.fluch < Cfg.Schatten.proTreffer then return end
	local root = angreifer:FindFirstChild("HumanoidRootPart")
	if not root then return end
	a.fluch -= Cfg.Schatten.proTreffer
	local richtung = root.CFrame.LookVector
	FX:FireAllClients("Schattenhand", m.HumanoidRootPart.Position, richtung, m, schaden, angreifer)
	task.delay(Cfg.Schatten.verzug, function()
		local ziel = m:FindFirstChild("HumanoidRootPart")
		if not m.Parent or not ziel or s.ko or s.tot or s.finisht or s.hum.Health <= 0 then return end
		local punkt = ziel.Position + richtung * 0.5 + Vector3.new(0, 1.2, 0)
		s.letzterTreffer = jetzt()
		if s.hum.Health - schaden <= 0 then
			if s.biest then fluchNieder(m, s) return end
			knockout(m, s)
			FX:FireAllClients("KO", punkt, -richtung, m, schaden)
		else
			s.hum:TakeDamage(schaden)
			FX:FireAllClients("Treffer", punkt, -richtung, m, schaden)
		end
	end)
end
-- Red Dragon Scale: verhärtetes Blut schützt und macht Schläge schwerer
function technikSchaden(angreifer, m, schaden)
	if angreifer:GetAttribute("Technik") == "Blut" then schaden *= Cfg.Schuppen.schaden end
	if m:GetAttribute("Technik") == "Blut" then schaden *= Cfg.Schuppen.schutz end
	if angreifer:GetAttribute("Schattenform") then schaden *= Cfg.Verzweiflung.schaden end
	if angreifer:GetAttribute("Insight") and (angreifer:GetAttribute("Waffe") or "") == "" then schaden *= (m:GetAttribute("Biest") or m:GetAttribute("RangZwei")) and Cfg.Insight.fluch or Cfg.Insight.mensch end
	if jetzt() < (angreifer:GetAttribute("GerichtBis") or 0) then schaden *= Cfg.Guidance.schaden end
	if angreifer:GetAttribute("MalNacht") then schaden *= 1.12 end -- Mal des Königs
	schaden *= blutBonus(angreifer)
	return math.floor(schaden + 0.5)
end
function technikAus(m)
	if (m:GetAttribute("Technik") or "") ~= "" then m:SetAttribute("Technik", "") end
end
function technik(m, s, t)
	local p = Players:GetPlayerFromCharacter(m)
	local art = p and p:GetAttribute("FluchTechnik") or ""
	if (m:GetAttribute("Technik") or "") ~= "" then technikAus(m) return end
	if art == "Twisted" then require(game.ServerStorage.KampfAPI).design(m, s, t) return end
	if art == "Guidance" then blutMeldung(m, "Das Licht antwortet nur im Meilenstein [J]") return end
	if art ~= "" and art ~= "Blut" and art ~= "Klon" then blutMeldung(m, "Diese Technik schläft noch") return end
	if art == "" or t < s.stunBis or t < s.frei or t < (s.technikAb or 0) or s.parkour or s.blockt then return end
	if s.fluch < 12 then FX:FireAllClients("TechnikLeer", m.HumanoidRootPart.Position, Vector3.yAxis, m, "Zu wenig Cursed Energy") return end
	local opfer = s.hum.MaxHealth * Cfg.Schuppen.leben
	if art == "Blut" and s.hum.Health <= opfer + 1 then FX:FireAllClients("TechnikLeer", m.HumanoidRootPart.Position, Vector3.yAxis, m, "Zu wenig Leben") return end
	s.token += 1
	local token = s.token
	s.technikAb, s.frei = t + 1.6, t + 0.95
	setze(m, art == "Blut" and "TechBlut" or "TechSchatten")
	tempo(m, s)
	task.delay(0.5, function()
		if s.token ~= token or s.ko or s.hum.Health <= 0 or not m.Parent then return end
		if art == "Blut" then s.hum.Health = math.max(1, s.hum.Health - opfer) end
		m:SetAttribute("Technik", art == "Blut" and "Blut" or "Schatten")
	end)
	task.delay(0.95, function() if s.token == token then setze(m, "") tempo(m, s) end end)
end

---------------------------------------------------------------- Blood Manipulation aus dem Skilltree (Posen und Zeiten: BlutPosen, Bild und Ton: BlutClient)
BlutPosen = require(RS:WaitForChild("BlutPosen"))
-- Blutassoziation: nur die Waffe, die mit dem eigenen Blut überzogen wurde, trifft härter
function blutBonus(m)
	local w = m:GetAttribute("BlutWaffe") or ""
	local schwach = jetzt() < (m:GetAttribute("SchwachBis") or 0) and Cfg.Blutmeer.schwach.faktor or 1 -- wer sich aus dem Blutmeer befreit hat
	return schwach * (w ~= "" and w == m:GetAttribute("Waffe") and jetzt() < (m:GetAttribute("BlutBis") or 0) and Cfg.Assoziation.schaden or 1)
end
function blutKann(m, s, t, knoten, zweig) -- zweig: "Blut" oder "Klon"
	zweig = zweig or "Blut"
	local p = Players:GetPlayerFromCharacter(m)
	if not p or p:GetAttribute("FluchTechnik") ~= zweig or (knoten ~= 1 and not p:GetAttribute(zweig .. knoten)) then return false end
	return not (s.ko or s.blockt or s.finisht or clashes[m] or t < s.stunBis or t < s.frei or m:GetAttribute("Traegt") or (s.parkour and s.parkour ~= "Ducken"))
end
function blutMeldung(m, text) FX:FireAllClients("TechnikLeer", m.HumanoidRootPart.Position, Vector3.yAxis, m, text) end

-- Blutabsorption: statt eines Finishers wird der Gegner am Boden ausgesaugt
function blutSaugen(m, s, t)
	local root = m:FindFirstChild("HumanoidRootPart")
	if not root or not blutKann(m, s, t, 2) then return end
	local z, zs, weite = nil, nil, Cfg.Absorption.weite
	for k, ks in kaempfer do
		local r = k:FindFirstChild("HumanoidRootPart")
		if k == m or not r or not ks.ko or ks.finisht or ks.tot then continue end
		local w = (r.Position - root.Position).Magnitude
		if w <= weite then z, zs, weite = k, ks, w end
	end
	if not z then blutMeldung(m, "Kein Gegner am Boden") return end
	if z:GetAttribute("Biest") then blutMeldung(m, "Flüche haben kein Blut") return end
	local zr, zeiten = z.HumanoidRootPart, BlutPosen.zeiten.BlutSaugen
	zs.finisht, zs.stunBis = true, math.huge
	s.token += 1
	local token = s.token
	s.blockt, s.halten, s.willSprint, s.blutetBis = false, false, false, nil
	local bis = jetzt() + zeiten.ende
	s.frei, s.stunBis, s.iframesBis = bis, bis, bis
	if s.geladen then setzeLadung(m, s, false) end
	local blick = zr.CFrame.LookVector * Vector3.new(1, 0, 1)
	local d = freieBahn(zr.Position, blick.Magnitude > 0.1 and -blick.Unit or Vector3.zAxis, BlutPosen.weite + 1, 5)
	local boden = bodenY(zr.Position)
	local function hoch(st, r) return Vector3.new(0, st.hum.HipHeight + r.Size.Y / 2, 0) end
	local liegt = Vector3.new(zr.Position.X, boden, zr.Position.Z)
	local mitte = liegt - d * BlutPosen.weite -- hier steht der Blutmagier
	root.Anchored, zr.Anchored = true, true
	root.CFrame = CFrame.lookAt(mitte + hoch(s, root), mitte + hoch(s, root) + d)
	zr.CFrame = CFrame.lookAt(liegt + hoch(zs, zr), liegt + hoch(zs, zr) - d)
	tempo(m, s)
	setze(m, "BlutSaugen")
	setze(z, "BlutSaugenOpfer")
	FX:FireAllClients("BlutSaugen", mitte, d, z, nil, m)
	task.spawn(function()
		local function gilt() return m.Parent and z.Parent and root.Parent and zr.Parent and s.token == token and s.hum.Health > 0 end
		task.wait(zeiten.strom)
		local dauer, menge = zeiten.leer - zeiten.strom, s.hum.MaxHealth * Cfg.Absorption.heilung
		local ab, geheilt = jetzt(), 0
		while gilt() and geheilt < menge do -- die Heilung fließt mit dem Blut
			local soll = menge * math.min(1, (jetzt() - ab) / dauer)
			s.hum.Health = math.min(s.hum.MaxHealth, s.hum.Health + soll - geheilt)
			geheilt = soll
			task.wait(0.1)
		end
		if gilt() then
			task.wait(zeiten.raus - zeiten.leer)
			if gilt() then sterben(z, zs, m) end
			local e = mitte + d * BlutPosen.abstand(zeiten.ende) + hoch(zs, zr)
			if zr.Parent then zr.CFrame = CFrame.lookAt(e, e - d) end
			task.wait(zeiten.ende - zeiten.raus)
		end
		if root.Parent then root.Anchored = false end
		if m.Parent and s.token == token and s.hum.Health > 0 then s.frei, s.stunBis = 0, 0 setze(m, "") tempo(m, s) end
		if z.Parent and zr.Parent and not zs.tot and zs.hum.Health > 0 then -- abgebrochen
			zs.finisht = false
			zr.Anchored = false
			setze(z, "KO")
			if z:GetAttribute("NPC") then
				local zt = zs.token
				task.delay(6, function() if zs.ko and zs.token == zt and not zs.finisht and z.Parent then z:SetAttribute("Ab", nil); (zs.beimAufstehen or aufstehen)(z, zs) end end)
			end
		end
	end)
end

-- Blutassoziation: Stich in den eigenen Bauch, das Blut legt sich um die Waffe in der Hand
function blutWaffe(m, s, t)
	if not blutKann(m, s, t, 3) then return end
	local name, tool = m:GetAttribute("Waffe") or "", waffeVon(m)
	if not tool or name ~= tool.Name then blutMeldung(m, "Dafür brauchst du eine Klinge in der Hand") return end
	if blutBonus(m) > 1 then blutMeldung(m, "Das Blut ist noch frisch") return end
	local opfer = s.hum.MaxHealth * Cfg.Assoziation.leben
	if s.hum.Health <= opfer + 1 then blutMeldung(m, "Zu wenig Leben") return end
	local hand = m:FindFirstChild("RightHand")
	local weld = hand and hand:FindFirstChild("RightGrip")
	if not weld then return end
	local zeiten, speer = BlutPosen.zeiten.BlutStich, name == "Speer"
	s.token += 1
	local token, start = s.token, jetzt()
	s.halten, s.willSprint = false, false
	s.frei, s.stunBis = t + zeiten.ende, t + zeiten.ende
	setze(m, "BlutStich")
	tempo(m, s)
	FX:FireAllClients("BlutStich", m.HumanoidRootPart.Position, m.HumanoidRootPart.CFrame.LookVector, m)
	local function warte(bis) -- false, sobald ein Treffer oder Waffenwechsel dazwischenkommt
		while true do
			if not m.Parent or s.token ~= token or s.ko or s.hum.Health <= 0 or not weld.Parent or tool.Parent ~= m then return false end
			if jetzt() - start >= bis then return true end
			task.wait()
		end
	end
	local function griff(umgedreht, versatz) weld.C1 = CFrame.new(0, 0, speer and versatz or 0) * griffC1(hand, umgedreht) end -- den langen Speer kurz vor der Klinge fassen
	task.spawn(function()
		local fertig = false
		if warte(zeiten.drehen) then
			griff(true, -3.3)
			if warte(zeiten.stich) then
				s.hum.Health = math.max(1, s.hum.Health - opfer)
				if warte(zeiten.zurueck) then
					griff(false, -2.5)
					if warte(zeiten.glut) then
						m:SetAttribute("BlutBis", jetzt() + Cfg.Assoziation.dauer)
						m:SetAttribute("BlutWaffe", name)
						griff(false, 0)
						fertig = warte(zeiten.ende)
					end
				end
			end
		end
		if weld.Parent then umdrehen(m, false) end
		if s.token == token and m.Parent and s.hum.Health > 0 and not s.ko then
			s.frei, s.stunBis = 0, 0
			setze(m, "")
			tempo(m, s)
		end
	end)
end

function richtungVon(root) return root.CFrame.LookVector end
function getroffen(angreifer, a, m, s) local f = require(game.ServerStorage.KampfAPI).getroffen if f then task.spawn(f, angreifer, a, m, s) end end -- Klingengift und der Wolf der Toten (WolfServer)
-- Schläge auf Liegende: wer keine Lust auf einen Finisher hat, schlägt dreimal zu
function liegtFuer(angreifer, m, s) -- darf dieser Liegende so getötet werden?
	return s.ko and not s.finisht and not s.tot and not s.klon and not s.niederlage and s.hum.Health > 0 and not clashes[m] and s.meister ~= angreifer
		and Players:GetPlayerFromCharacter(angreifer) and not Players:GetPlayerFromCharacter(m) and jetzt() - (s.koSeit or 0) > Cfg.AmBoden.schutz
end
function bodenOrt(root, m, ziel, weite) -- Mitte des Körpers, wenn er nah genug liegt
	local mitte = m:GetAttribute("Biest") and ziel.Position or ziel.Position - ziel.CFrame.LookVector * 1.4 - Vector3.new(0, 1.8, 0)
	local d = (mitte - root.Position) * Vector3.new(1, 0, 1)
	local e = (ziel.Position - root.Position) * Vector3.new(1, 0, 1)
	if math.min(d.Magnitude, e.Magnitude) > weite or math.abs(mitte.Y - root.Position.Y) > 6 then return nil end
	local blick = root.CFrame.LookVector
	if d.Magnitude < 2.6 or blick:Dot(d.Unit) > 0.35 or e.Magnitude > 0.1 and blick:Dot(e.Unit) > 0.35 then return mitte end
	return nil
end
function schlagAufBoden(angreifer, a, m, s, ort)
	s.bodenTreffer = (s.bodenTreffer or 0) + 1
	s.letzterAngreifer = angreifer
	local richtung = (angreifer.HumanoidRootPart.CFrame.LookVector * 0.6 - Vector3.yAxis * 0.8).Unit
	local ende = s.bodenTreffer >= Cfg.AmBoden.schlaege
	FX:FireAllClients(ende and "Wucht" or "Treffer", ort + Vector3.new(0, 0.6, 0), richtung, m, nil, angreifer)
	if not ende then return end
	FX:FireAllClients("Finish", ort, richtung, m, nil, angreifer)
	s.finisht = true -- zählt wie ein Finisher, auch Namenlose stehen danach nicht mehr auf
	if m:GetAttribute("Biest") then
		local p = Players:GetPlayerFromCharacter(angreifer)
		if p then s.beitrag = s.beitrag or {} s.beitrag[p] = true end
		m:SetAttribute("KO", false)
		s.hum.Health = 0
	else sterben(m, s, angreifer) end
end
function bodenSchlag(m, s) -- liegt einer vor den Füßen und steht kein Gegner davor? Dann nach unten schlagen
	local root, da = m:FindFirstChild("HumanoidRootPart"), false
	if not root or not Players:GetPlayerFromCharacter(m) then return nil end
	for z, zs in kaempfer do
		local zr = z ~= m and z:FindFirstChild("HumanoidRootPart")
		if not zr or zs.hum.Health <= 0 then continue end
		if zs.ko then da = da or (liegtFuer(m, z, zs) and bodenOrt(root, z, zr, s.messer and Cfg.MesserReichweite or Cfg.Reichweite) ~= nil)
		elseif not zs.tot and not zs.klon and zs.meister ~= m and (zr.Position - root.Position).Magnitude < 8 and blickt(root, zr, 0.5) then return nil end
	end
	if not da then return nil end
	if s.messer then return "L4" end -- der Hieb von oben
	s.bodenArt = s.bodenArt == "LB1" and "LB2" or "LB1"
	return s.bodenArt
end
local function einschlag(angreifer, a, daten, name)
	local root = angreifer:FindFirstChild("HumanoidRootPart")
	if not root then return end
	if a.finte and a.finte == a.token then return end -- Täuschung aus der Gruppe (KampfKI): geht immer ins Leere
	local wumms, traf = a.ueberladen ~= nil, false -- überladener Speer
	local jagdHieb = require(game.ServerStorage.KampfAPI).jagdHieb
	if jagdHieb then task.spawn(jagdHieb, angreifer, a, daten, name) end
	for m, s in kaempfer do
		local ziel = m:FindFirstChild("HumanoidRootPart")
		if s.ko and ziel and m ~= angreifer and liegtFuer(angreifer, m, s) then
			local ort = bodenOrt(root, m, ziel, daten.reichweite or a.messer and Cfg.MesserReichweite or Cfg.Reichweite)
			if daten.trifft and not daten.trifft(ziel.Position, m) then ort = nil elseif daten.trifft then ort = ort or ziel.Position end
			if ort then schlagAufBoden(angreifer, a, m, s, ort) end
			continue
		end
		if m == angreifer or not ziel or s.hum.Health <= 0 or s.ko or (wumms and (s.finisht or clashes[m])) then continue end
		local zp = ziel.Position
		if s.riese then -- Mitte und Rumpf eines Riesen liegen weit über den Köpfen: gemessen wird bis zu seinem Bauch
			local f = (zp - root.Position) * Vector3.new(1, 0, 1)
			local h = zp.Y - root.Position.Y
			zp = root.Position + (f.Magnitude > 0.1 and f.Unit * math.max(0.2, f.Magnitude - 3) or Vector3.zero) + Vector3.new(0, h - math.clamp(h, -9, 9), 0)
		end
		if daten.trifft then if not daten.trifft(zp, m) then continue end
		elseif (zp - root.Position).Magnitude > (daten.reichweite or (a.messer and Cfg.MesserReichweite or Cfg.Reichweite) + (s.biest and 1.8 or 0)) or not blickt(root, ziel, 0.35) then continue end
		if m:FindFirstChildOfClass("ForceField") then continue end
		if s.klon then if s.klonVon ~= angreifer and not a.klon then s.klon(richtungVon(root), angreifer) end continue end -- nur eine Illusion: sie verpufft
		local t = jetzt()
		local punkt = zp:Lerp(root.Position, 0.2) + Vector3.new(0, 1.4, 0)
		local richtung = root.CFrame.LookVector
		if angreifer:GetAttribute("Biest") and m:GetAttribute("Biest") then continue end
		if a.meister == m or s.meister == angreifer then continue end -- beschworener Fluch und sein Meister
		if angreifer:GetAttribute("Trupp") and angreifer:GetAttribute("Trupp") == m:GetAttribute("Trupp") then continue end -- Kameraden treffen sich nicht
		if a.stadtvolk and s.stadtvolk then continue end -- Wachen treffen keine Bürger
		if m:GetAttribute("Biest") then -- der Fluch: kein KO, er stirbt
			s.letzterTreffer = t
			if s.blockt and not wumms and blickt(ziel, root, 0.2) then
				FX:FireAllClients("Block", punkt, richtung, m, nil, angreifer)
				continue
			end
			local schaden = daten.schaden
			if a.messer and a.geladen then
				schaden = math.floor(schaden * Cfg.FluchSchadensFaktor)
				a.fluch = math.max(0, a.fluch - Cfg.FluchProTreffer)
			end
			schaden = technikSchaden(angreifer, m, schaden)
			getroffen(angreifer, a, m, s)
			local p = Players:GetPlayerFromCharacter(angreifer)
			if p then s.beitrag = s.beitrag or {} s.beitrag[p] = true end
			FX:FireAllClients(daten.wucht and "Wucht" or "Treffer", punkt, richtung, m, schaden, angreifer)
			if wumms then traf = true if not s.riese then schleudere(angreifer, a, m, s, richtung, schaden) continue end end
			if s.hum.Health - schaden <= 0 then fluchNieder(m, s) continue end
			s.hum:TakeDamage(schaden)
			schattenschlag(angreifer, a, m, s, schaden)
			if daten.wucht and not s.riese and s.hum.Health > 0 and m:GetAttribute("Aktion") ~= "FSpezial" then stun(m, s, 0.6, "Zucken") end
			continue
		end
		if a.messer and s.blockt and not s.messer and t >= s.iframesBis then
			s.blockt, s.halten = false, false
			FX:FireAllClients("KeineAbwehr", punkt, richtung, m)
		end
		if wumms and s.blockt and t >= s.iframesBis and blickt(ziel, root, 0.2) and t - s.blockSeit > Cfg.ParadeFenster then -- nur eine Parade hält ihn auf
			s.blockt, s.halten = false, false
			FX:FireAllClients("Bruch", punkt, richtung, m)
		end
		if t < s.iframesBis then
			FX:FireAllClients("Verfehlt", punkt, richtung, m)
		elseif s.blockt and blickt(ziel, root, 0.2) then
			if t - s.blockSeit <= Cfg.ParadeFenster then
				FX:FireAllClients("Parade", punkt, richtung, m, nil, angreifer)
				s.frei = t
				setze(m, "Parade")
				task.delay(0.3, function() if m:GetAttribute("Aktion") == "Parade" then setze(m, s.blockt and "Block" or "") end end)
				stun(angreifer, a, Cfg.ParadeStun, "Pariert")
				if wumms then entladen(angreifer, a) end
				return
			end
			s.haltung += daten.haltung
			s.letzterTreffer = t
			if s.haltung >= 100 then
				s.haltung = 0
				stun(m, s, Cfg.GuardBreakStun, "Stun")
				FX:FireAllClients("Bruch", punkt, richtung, m)
			else
				FX:FireAllClients("Block", punkt, richtung, m, nil, angreifer)
			end
			m:SetAttribute("Haltung", s.haltung)
		else
			s.letzterTreffer = t
			s.letzterAngreifer = angreifer
			if s.beiTreffer then task.spawn(s.beiTreffer, a.meister or angreifer) end
			local schaden = daten.schaden
			if angreifer:GetAttribute("Waffe") == "Jagdmesser" then schaden = math.ceil(schaden * require(RS.JagdDaten).MesserSchaden) end
			local schwach = not daten.trifft and a.messer and not s.fest and s.hum.Health <= s.hum.MaxHealth * Cfg.ExekutionsSchwelle
			if a.messer and a.geladen then
				schaden = math.floor(schaden * Cfg.FluchSchadensFaktor)
				a.fluch = math.max(0, a.fluch - Cfg.FluchProTreffer)
				if schwach and not angreifer:GetAttribute("Schattenform") then
					if wumms then entladen(angreifer, a) end
					exekution(angreifer, a, m, s)
					return
				end
				FX:FireAllClients("FluchTreffer", punkt, richtung, m, nil, angreifer)
			end
			schaden = technikSchaden(angreifer, m, schaden)
			getroffen(angreifer, a, m, s)
			if wumms then
				traf = true
				s.blutetBis = t + 3
				FX:FireAllClients("Wucht", punkt, richtung, m, schaden, angreifer)
				schleudere(angreifer, a, m, s, richtung, schaden)
				continue
			end
			if schwach then schaden = s.hum.Health end
			local reaktion = ({ KL1 = "MT1", KL2 = "MT2", KL3 = "MT3", KL4 = "MT5", ML1 = "MT1", ML2 = "MT2", ML3 = "MT3", ML4 = "MT5", MSchwer = "TrefferSchwer", SL1 = "MT2", SL2 = "MT1", SL3 = "MT3", SL4 = "MT5", SSchwer = "MT5", L1 = "TrefferGerade", L2 = "TrefferR", L3 = "TrefferL", L4 = "TrefferKnie", LB1 = "TrefferKnie", LB2 = "TrefferKnie", Schwer = "TrefferSchwer" })[name]
			if s.hum.Health - schaden <= 0 then
				knockout(m, s)
				FX:FireAllClients("KO", punkt, richtung, m, schaden, angreifer)
			else
				s.hum:TakeDamage(schaden)
				local dauer = ({ MT1 = 0.6, MT2 = 0.65, MT3 = 0.85, MT4 = 1, MT5 = 1 })[reaktion] or (daten.wucht and 0.75 or 0.45)
				if angreifer:GetAttribute("NPC") then dauer *= 0.72 end -- zwischen den Schlägen eines NPC kommt man noch zum Blocken
				if a.messer then s.blutetBis = t + 3 end
				stun(m, s, dauer, reaktion)
				if angreifer:GetAttribute("NPC") and m:GetAttribute("NPC") == nil then s.serie, s.serieT = t - (s.serieT or 0) < 1.7 and (s.serie or 0) + 1 or 1, t end
				schattenschlag(angreifer, a, m, s, schaden)
				FX:FireAllClients(daten.wucht and "Wucht" or "Treffer", punkt, richtung, m, schaden, angreifer)
			end
			ziel:ApplyImpulse((richtung * (a.messer and 4 or (daten.wucht and 30 or 10))) * ziel.AssemblyMass)
		end
	end
	if traf then entladen(angreifer, a) end
end

local function verbrauche(m, s, menge)
	if m:GetAttribute("Verstaerkt") then -- Fluchatem: Cursed Energy statt Ausdauer
		local kosten = menge * Cfg.FluchatemFaktor
		if s.fluch < kosten then return false end
		s.fluch -= kosten
		m:SetAttribute("Fluch", s.fluch)
		return true
	end
	if s.ausdauer < menge then return false end
	s.ausdauer -= menge
	s.verbrauchtAb = jetzt()
	m:SetAttribute("Ausdauer", s.ausdauer)
	return true
end

-- Werte aus dem Skilltree; Meilenstein: Cursed Energy wird zu Ausdauer
function skillWerte(m, s, dt)
	local p = Players:GetPlayerFromCharacter(m)
	if not p then return end
	s.max = 100 * (1 + (p:GetAttribute("Ausdauer1") and 0.015 or 0) + (p:GetAttribute("Ausdauer3") and 0.025 or 0))
	s.regen = p:GetAttribute("Ausdauer2") and 1.015 or 1
	m:SetAttribute("AusdauerMax", s.max)
	if m:GetAttribute("Verstaerkt") then
		s.fluch = math.max(0, s.fluch - Cfg.FluchatemAbfluss * dt)
		s.erschoepft = false
		if s.fluch <= 0.5 or s.ko then m:SetAttribute("Verstaerkt", false) tempo(m, s) end
	end
end

local function handle(m, befehl, extra)
	local s = kaempfer[m]
	if not s or s.hum.Health <= 0 then return end
	local t = jetzt()
	if m:GetAttribute("Aktion") == "Aufwachen" then return end
	if befehl == "Clash" then clashDruck(m) return end
	if befehl == "GriffTaste" then require(game.ServerStorage.KampfAPI).griffTaste(m, s, extra) return end
	if befehl == "GuTaste" then require(game.ServerStorage.KampfAPI).guTaste(m, s, extra) return end
	if befehl == "MeerTaste" then require(game.ServerStorage.KampfAPI).meerTaste(m, s, extra) return end
	if s.ko then
		if befehl == "Wille" then wille(m, s, extra)
		elseif befehl == "Aufgeben" and not s.finisht then sterben(m, s) end
		return
	end
	if befehl == "Wille" or befehl == "Aufgeben" then return end
	if s.reitet then
		if befehl ~= "Laden" then require(game.ServerStorage.KampfAPI).reitBefehl(m, s, t, befehl, extra) return end
	end
	if befehl == "Parkour" then
		local art = type(extra) == "string" and extra or ""
		if art ~= "" then
			local kosten = Cfg.Parkour[art]
			if not kosten or t < s.stunBis or s.blockt or not verbrauche(m, s, kosten) then return end
		end
		s.parkour = art ~= "" and art or nil
		m:SetAttribute("ParkourStart", t)
		m:SetAttribute("Parkour", art)
		tempo(m, s)
		return
	end
	if s.parkour and s.parkour ~= "Ducken" and (befehl == "Leicht" or befehl == "Schwer" or befehl == "BlockStart" or befehl == "Ausweichen" or befehl == "Finisher") then return end
	if befehl == "Finisher" then finisher(m, s) return end
	if befehl == "Technik" then technik(m, s, t) return end
	if befehl == "Insight" then require(game.ServerStorage.KampfAPI).insight(m, s, t) return end
	if befehl == "Imperfection" then require(game.ServerStorage.KampfAPI).imperfection(m, s, t) return end
	if befehl == "Guidance" then require(game.ServerStorage.KampfAPI).guidance(m, s, t) return end
	if befehl == "GuUrteil" then require(game.ServerStorage.KampfAPI).guUrteil(m, s, t, extra) return end
	if befehl == "BlutSaugen" then blutSaugen(m, s, t) return end
	if befehl == "BlutWaffe" then blutWaffe(m, s, t) return end
	if befehl == "BlutMeer" then require(game.ServerStorage.KampfAPI).blutMeer(m, s, t) return end
	if befehl == "BlutKrallen" then require(game.ServerStorage.KampfAPI).blutKrallen(m, s, t) return end
	if befehl == "Illusion" then require(game.ServerStorage.KampfAPI).illusion(m, s, t) return end
	if befehl == "Dunkelheit" then require(game.ServerStorage.KampfAPI).dunkelheit(m, s, t) return end
	if befehl == "Verzweiflung" then require(game.ServerStorage.KampfAPI).verzweiflung(m, s, t) return end
	if befehl == "Verstaerken" then
		local p = Players:GetPlayerFromCharacter(m)
		if m:GetAttribute("Verstaerkt") then m:SetAttribute("Verstaerkt", false)
		elseif p and p:GetAttribute("Ausdauer4") and s.fluch >= 10 and t >= s.stunBis then m:SetAttribute("Verstaerkt", true) end
		tempo(m, s)
		return
	end
	if (befehl == "Leicht" or befehl == "Schwer") and m:FindFirstChild("Glocke der Toten") then return end -- die Glocke wird geläutet, nicht geschlagen
	if not s.messer and (befehl == "Leicht" or befehl == "Schwer") and m:FindFirstChild("Fluchkatana") then return end -- Klinge steckt noch in der Scheide
	if m:GetAttribute("Waffe") == "Bogen" and (befehl == "Leicht" or befehl == "Schwer" or befehl == "BlockStart") then return end
	if m:GetAttribute("Traegt") and (befehl == "Leicht" or befehl == "Schwer" or befehl == "BlockStart" or befehl == "Finisher" or befehl == "Ausweichen") then return end
	if befehl == "Laden" then
		if m:GetAttribute("Waffe") == "Jagdmesser" then return end
		if s.messer and t >= s.stunBis then
			local an = not s.geladen and s.fluch >= 10
			setzeLadung(m, s, an)
			if an then FX:FireAllClients("Laden", m.HumanoidRootPart.Position, Vector3.yAxis, m) end
		end
		return
	end
	if befehl == "SprintStart" or befehl == "SprintEnde" then s.willSprint = befehl == "SprintStart" return end
	if befehl == "BlockEnde" then
		s.halten = false
		if s.blockt then
			s.blockt, s.blockEnde = false, t
			setze(m, "")
			tempo(m, s)
		end
		return
	end
	if befehl == "BlockStart" then s.halten = true end
	local ab = s.kette and s.kettenFrei == s.frei and s.kette or s.frei -- nach dem Treffer darf man schon weiterschlagen, blocken oder ausweichen
	if befehl == "Ausweichen" and t < s.stunBis and (s.serie or 0) >= 3 and t - s.serieT < 1.5 and not s.finisht and not s.reitet and (s.haltBis or 0) < t and s.stunBis - t < 1.5
		and ((m:GetAttribute("Aktion") or ""):find("^MT%d") or (m:GetAttribute("Aktion") or ""):find("^Treffer")) then -- nach drei Treffern in Folge kommt man immer frei
		s.serie, s.stunBis, s.frei, s.ausweichAb, ab = 0, 0, 0, 0, 0
		if not m:GetAttribute("Verstaerkt") then s.ausdauer = math.max(s.ausdauer, Cfg.Kosten.Ausweichen) end
		s.befreit = t
	end
	if t < s.stunBis or t < ab - 0.2 then return end
	if t < ab then -- kurzer Eingabepuffer
		task.delay(ab - t + 0.01, handle, m, befehl, extra)
		return
	end
	if befehl == "BlockStart" then
		if s.blockt then return end
		s.blockt = true
		s.blockSeit = (t - s.blockEnde >= Cfg.ParadeSperre) and t or -9
		setze(m, "Block")
	elseif s.blockt then
		if befehl ~= "Ausweichen" then return end
		s.blockt, s.blockEnde = false, t
	end
	if befehl == "Ausweichen" then
		if t < s.ausweichAb or not verbrauche(m, s, Cfg.Kosten.Ausweichen) then return end
		s.ausweichAb = t + Cfg.AusweichCooldown
		s.iframesBis = t + Cfg.AusweichSchutz + (s.befreit == t and 0.4 or 0)
		s.frei = t + Cfg.AusweichDauer
		s.token += 1
		local art = "Ausweich" .. (({ L = "L", R = "R", V = "V" })[extra] or "B")
		setze(m, art)
		if m:GetAttribute("NPC") then require(RS.Schub).ausweichen(m, art) end
		local token = s.token
		task.delay(Cfg.AusweichDauer, function() if s.token == token then setze(m, "") tempo(m, s) end end)
	elseif befehl == "Schwer" and m:GetAttribute("Waffe") == "Fluchkatana" then
		require(game.ServerStorage.KampfAPI).blitzschnitt(m, s, t)
		return
	elseif befehl == "Schwer" and s.messer and not s.ueberladen and m:GetAttribute("Waffe") == "Speer" and not m:GetAttribute("NPC") then
		ueberladen(m, s, t, function() if s.halten then handle(m, "BlockStart") end end)
		return
	elseif befehl == "Leicht" or befehl == "Schwer" then
		if not verbrauche(m, s, Cfg.Kosten[befehl]) then return end
		local name = "Schwer"
		if befehl == "Leicht" then
			s.combo = (t - s.letzter < 0.9) and (s.combo % 4) + 1 or 1
			name = "L" .. s.combo
			local unten = bodenSchlag(m, s)
			if unten then name, s.combo = unten, 0 end
		end
		if s.messer then name = (({ Speer = "S", Fluchkatana = "K" })[m:GetAttribute("Waffe")] or "M") .. name end
		local daten = Cfg.Angriffe[name]
		s.token += 1
		local token = s.token
		local lang = m:GetAttribute("SchlagTempo") or 1 -- Wachen holen etwas länger aus, damit man sie parieren kann
		s.frei = t + daten.dauer * lang
		s.kette, s.kettenFrei = t + (daten.kette or daten.dauer) * lang, s.frei
		s.letzter = s.frei
		setze(m, name)
		if m:GetAttribute("NPC") then require(RS.Schub).satz(m, name, lang) end
		FX:FireAllClients("Schwung", nil, nil, m)
		for k in s.klone or {} do FX:FireAllClients("Schwung", nil, nil, k) end -- die Illusionen schlagen genauso
		task.delay(daten.treffer * lang, function()
			if s.token == token and s.hum.Health > 0 then einschlag(m, s, daten, name) end
		end)
		task.delay(daten.dauer * lang, function()
			if s.token == token then
				setze(m, "")
				tempo(m, s)
				if s.halten then handle(m, "BlockStart") end
			end
		end)
	end
	tempo(m, s)
end

local erlaubt = { Leicht = true, Schwer = true, BlockStart = true, BlockEnde = true, Ausweichen = true, Wille = true, Aufgeben = true, Finisher = true, SprintStart = true, SprintEnde = true, Laden = true, Clash = true, Parkour = true, Verstaerken = true, Technik = true, BlutSaugen = true, BlutWaffe = true, BlutMeer = true, MeerTaste = true, BlutKrallen = true, Illusion = true, Dunkelheit = true, Verzweiflung = true, Insight = true, Imperfection = true, GriffTaste = true, Guidance = true, GuUrteil = true, GuTaste = true }
Eingabe.OnServerEvent:Connect(function(p, befehl, extra)
	if type(befehl) == "string" and erlaubt[befehl] and p.Character and not p.Character:GetAttribute("Intro") and not p.Character:GetAttribute("Szene") then handle(p.Character, befehl, extra) end
end)

local function spieler(p)
	p.CharacterAdded:Connect(registriere)
	if p.Character then task.spawn(registriere, p.Character) end
end
Players.PlayerAdded:Connect(spieler)
for _, p in Players:GetPlayers() do spieler(p) end

-- Trainingsdummy: gleicher R15-Aufbau wie ein Spieler
local MODI = { "Passiv", "Blockt", "Angriff", "Sparring" }
local modus = 1
local HEIM = CFrame.lookAt(Vector3.new(30, 4, -6), Vector3.new(0, 4, -6))

-- NPCs lassen sich von Illusionen täuschen: jeder hält eine der Figuren für die echte
function koeder(c, root)
	local s = c and kaempfer[c]
	return s and s.koeder and s.koeder(root) or c
end
function gegenwehr(...) local f = require(game.ServerStorage.KampfAPI).gegenwehr if f then return f(...) end return nil end -- gegen den Wolf der Toten (WolfServer)
local function dummy()
	local desc = Instance.new("HumanoidDescription")
	local haut, hemd, hose = Color3.fromRGB(234, 184, 146), Color3.fromRGB(60, 110, 170), Color3.fromRGB(50, 60, 50)
	desc.HeadColor, desc.LeftArmColor, desc.RightArmColor, desc.TorsoColor = haut, haut, haut, hemd
	desc.LeftLegColor, desc.RightLegColor = hose, hose
	local m = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	m.Name = "Trainingsdummy"
	local anim = m:FindFirstChild("Animate")
	if anim then anim:Destroy() end
	m:SetAttribute("NPC", true)
	m:PivotTo(HEIM)
	m.Parent = workspace
	m.HumanoidRootPart:SetNetworkOwner(nil)
	registriere(m)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText = "Modus wechseln", "Modus: " .. MODI[modus]
	prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 8, false
	prompt.Parent = m.HumanoidRootPart
	m:GetAttributeChangedSignal("KO"):Connect(function() prompt.Enabled = not m:GetAttribute("KO") end)
	prompt.Triggered:Connect(function()
		modus = modus % #MODI + 1
		prompt.ObjectText = "Modus: " .. MODI[modus]
		handle(m, "BlockEnde")
	end)
	m.Humanoid.DisplayName = "Trainingsdummy"
	m.Humanoid.Died:Connect(function()
		kaempfer[m] = nil
		task.wait(3)
		m:Destroy()
		dummy()
	end)
	task.spawn(function()
		local naechster = 0
		while m.Parent and m.Humanoid.Health > 0 do
			task.wait(0.1)
			local s, root = kaempfer[m], m:FindFirstChild("HumanoidRootPart")
			if not s or not root or s.ko or jetzt() < s.stunBis then continue end
			local ziel, dist = nil, 25
			for _, p in Players:GetPlayers() do
				local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if r and p.Character.Humanoid.Health > 0 and not p.Character:GetAttribute("KO") and (r.Position - root.Position).Magnitude < dist then
					ziel, dist = r, (r.Position - root.Position).Magnitude
				end
			end
			ziel = ziel and koeder(ziel.Parent, root).HumanoidRootPart
			local _, wd, _, wr = gegenwehr(s, root, ziel, 25)
			if wr then ziel, dist = wr, wd end
			local art = MODI[modus]
			if not ziel then handle(m, "BlockEnde") continue end
			if dist < 12 and jetzt() >= s.frei - 0.05 then
				root.CFrame = CFrame.lookAt(root.Position, Vector3.new(ziel.Position.X, root.Position.Y, ziel.Position.Z))
			end
			if art == "Sparring" and dist > 4.5 and not s.blockt then s.hum:MoveTo(ziel.Position) end
			if art == "Blockt" then
				if not s.blockt then handle(m, "BlockStart") end
			elseif art == "Passiv" then
				handle(m, "BlockEnde")
			elseif dist < 6 and jetzt() >= naechster then
				handle(m, "BlockEnde")
				local wurf = math.random()
				if art == "Sparring" and wurf < 0.25 then
					handle(m, "BlockStart")
					naechster = jetzt() + 0.8
				elseif art == "Sparring" and wurf < 0.35 then
					handle(m, "Ausweichen")
					naechster = jetzt() + 0.6
				else
					handle(m, wurf > 0.82 and "Schwer" or "Leicht")
					naechster = jetzt() + (art == "Angriff" and 1.6 or math.random(5, 11) / 10)
				end
			end
		end
	end)
end
dummy()

local function clashDummy()
	local desc = Instance.new("HumanoidDescription")
	local haut, hemd, hose = Color3.fromRGB(200, 190, 190), Color3.fromRGB(120, 25, 30), Color3.fromRGB(25, 25, 30)
	desc.HeadColor, desc.LeftArmColor, desc.RightArmColor, desc.TorsoColor = haut, haut, haut, hemd
	desc.LeftLegColor, desc.RightLegColor = hose, hose
	local m = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	m.Name = "ClashDummy"
	local anim = m:FindFirstChild("Animate")
	if anim then anim:Destroy() end
	m:SetAttribute("NPC", true)
	m:PivotTo(CFrame.lookAt(Vector3.new(30, 4, 5), Vector3.new(0, 4, 5)))
	m.Parent = workspace
	m.HumanoidRootPart:SetNetworkOwner(nil)
	m.Humanoid.DisplayName = "Clash-Dummy"
	registriere(m)
	local messer = baueMesser(m)
	messer.Parent = m
	kaempfer[m].messer = true
	setzeLadung(m, kaempfer[m], true)
	local function prompt(text, taste, versatz, start)
		local p = Instance.new("ProximityPrompt")
		p.ObjectText, p.ActionText, p.KeyboardKeyCode = "Clash-Test", text, taste
		p.MaxActivationDistance, p.RequiresLineOfSight, p.UIOffset = 9, false, Vector2.new(0, versatz)
		p.Exclusivity = Enum.ProximityPromptExclusivity.AlwaysShow
		p.Parent = m.HumanoidRootPart
		p.Triggered:Connect(function(spieler_)
			local char = spieler_.Character
			local s, zs = char and kaempfer[char], kaempfer[m]
			if not s or not zs or s.ko or zs.ko or clashes[char] or clashes[m] then return end
			start(char, s, spieler_, zs)
		end)
	end
	prompt("Ich richte hin", Enum.KeyCode.Z, -40, function(char, s, spieler_, zs)
		local tool = spieler_.Backpack:FindFirstChild("Fluchklinge")
		if tool then char.Humanoid:EquipTool(tool) end
		s.messer = true
		char:SetAttribute("Messer", true)
		s.fluch = 100
		setzeLadung(char, s, true)
		exekution(char, s, m, zs)
	end)
	prompt("Dummy richtet mich hin", Enum.KeyCode.X, 40, function(char, s, _, zs)
		kaempfer[m].messer = true
		setzeLadung(m, zs, true)
		exekution(m, zs, char, s)
	end)
	m.Humanoid.Died:Connect(function()
		kaempfer[m] = nil
		task.wait(3)
		m:Destroy()
		clashDummy()
	end)
end
task.spawn(clashDummy)

-- Testdummys für die Messerabwehr
local function testDummy(name, hemdFarbe, ort, mitMesser, ki)
	local desc = Instance.new("HumanoidDescription")
	local haut, hose = Color3.fromRGB(215, 170, 135), Color3.fromRGB(35, 35, 45)
	desc.HeadColor, desc.LeftArmColor, desc.RightArmColor, desc.TorsoColor = haut, haut, haut, hemdFarbe
	desc.LeftLegColor, desc.RightLegColor = hose, hose
	local m = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	m.Name = name
	local anim = m:FindFirstChild("Animate")
	if anim then anim:Destroy() end
	m:SetAttribute("NPC", true)
	local heim = CFrame.lookAt(ort, ort - Vector3.xAxis)
	m:PivotTo(heim)
	m.Parent = workspace
	m.HumanoidRootPart:SetNetworkOwner(nil)
	m.Humanoid.DisplayName = name
	registriere(m)
	if mitMesser then
		baueMesser(m).Parent = m
		kaempfer[m].messer = true
		m:SetAttribute("Messer", true)
	end
	m.Humanoid.Died:Connect(function()
		kaempfer[m] = nil
		task.wait(3)
		m:Destroy()
		testDummy(name, hemdFarbe, ort, mitMesser, ki)
	end)
	task.spawn(ki, m, heim)
end

local function naechsterSpieler(root, weite)
	local ziel, dist = nil, weite
	for _, p in Players:GetPlayers() do
		local c = p.Character
		local r = c and c:FindFirstChild("HumanoidRootPart")
		if r and c.Humanoid.Health > 0 and not c:GetAttribute("KO") and (r.Position - root.Position).Magnitude < dist then
			ziel, dist = c, (r.Position - root.Position).Magnitude
		end
	end
	local s = kaempfer[root.Parent]
	if s then
		local w, wd = gegenwehr(s, root, ziel, weite)
		if w then return w, wd end
	end
	return koeder(ziel, root), dist
end

-- reagiert, sobald ein Spieler in der Nähe einen Angriff beginnt
local function dummyKI(reaktion, angreift)
	return function(m, heim)
		local zuletzt, naechster = 0, 0
		while m.Parent and m.Humanoid.Health > 0 do
			task.wait(0.03)
			local s, root = kaempfer[m], m:FindFirstChild("HumanoidRootPart")
			if not s or not root or s.ko or root.Anchored then continue end
			local c, dist = naechsterSpieler(root, 14)
			if not c then
				handle(m, "BlockEnde")
				if (root.Position - heim.Position).Magnitude > 6 then m:PivotTo(heim) end
				continue
			end
			local zr = c.HumanoidRootPart
			if jetzt() >= s.stunBis and jetzt() >= s.frei - 0.05 then
				root.CFrame = CFrame.lookAt(root.Position, Vector3.new(zr.Position.X, root.Position.Y, zr.Position.Z))
			end
			local daten = Cfg.Angriffe[c:GetAttribute("Aktion") or ""]
			local start = c:GetAttribute("AktionStart")
			if daten and start ~= zuletzt and dist < 10 then
				zuletzt = start
				reaktion(m, s, daten, c)
			elseif angreift and angreift(m) and dist < 6.5 and jetzt() >= naechster then
				handle(m, "BlockEnde")
				handle(m, math.random() > 0.8 and "Schwer" or "Leicht")
				for _ = 1, math.random(0, 3) do -- ganze Kombos statt einzelner Schläge
					task.wait(math.max(0.05, (s.kette or 0) - jetzt()))
					if s.ko or jetzt() < s.stunBis then break end
					handle(m, "Leicht")
				end
				naechster = jetzt() + math.random(12, 20) / 10
			end
		end
	end
end

task.spawn(testDummy, "Ausweich-Dummy (ohne Messer)", Color3.fromRGB(60, 140, 80), Vector3.new(30, 4, -17), false, dummyKI(function(m, s, daten, c)
	if c:GetAttribute("Messer") then -- Messer kann er nicht blocken, nur ausweichen
		if math.random() < 0.85 then
			task.delay(math.max(0, daten.treffer - 0.12), function()
				s.ausdauer = 100
				handle(m, "Ausweichen", ({ "L", "R", "B" })[math.random(3)])
			end)
		end
	else
		handle(m, "BlockStart")
		task.delay(daten.dauer, handle, m, "BlockEnde")
	end
end))

local messerModi = { "Verteidigt", "Greift an" }
local messerModus = 1
task.spawn(testDummy, "Messer-Dummy", Color3.fromRGB(90, 60, 130), Vector3.new(30, 4, 17), true, function(m, heim)
	local p = Instance.new("ProximityPrompt")
	p.ActionText, p.ObjectText = "Modus wechseln", "Modus: " .. messerModi[messerModus]
	p.MaxActivationDistance, p.RequiresLineOfSight, p.Parent = 8, false, m.HumanoidRootPart
	p.Triggered:Connect(function()
		messerModus = messerModus % #messerModi + 1
		p.ObjectText = "Modus: " .. messerModi[messerModus]
	end)
	dummyKI(function(dm, s, daten)
		local wurf = math.random()
		if wurf < 0.25 then -- Parade: genau vor dem Treffer hochreißen
			task.delay(math.max(0, daten.treffer - 0.1), function()
				s.blockEnde = -9
				handle(dm, "BlockStart")
				task.delay(0.35, handle, dm, "BlockEnde")
			end)
		elseif wurf < 0.65 then
			handle(dm, "BlockStart")
			task.delay(daten.dauer, handle, dm, "BlockEnde")
		end
	end, function() return messerModus == 2 end)(m, heim)
end)

-- Sprint und Ausdauer
task.spawn(function()
	while true do
		local dt = task.wait(0.1)
		local t = jetzt()
		for m, s in kaempfer do
			local root = m:FindFirstChild("HumanoidRootPart")
			if not root or s.klon then continue end
			local waffe = waffeVon(m)
			local inHand = waffe ~= nil
			local waffenName = waffe and waffe.Name or m:FindFirstChild("Bogen") and "Bogen" or ""
			if waffenName ~= m:GetAttribute("Waffe") then
				m:SetAttribute("Waffe", waffenName)
				if s.geladen and s.messer then setzeLadung(m, s, false) end
			end
			if s.ueberladen and (t > s.ueberladen or s.ko or s.tot or m:GetAttribute("Waffe") ~= "Speer") then entladen(m, s) end
			if inHand ~= s.messer then
				s.messer = inHand
				m:SetAttribute("Messer", inHand)
				if not inHand and s.geladen then setzeLadung(m, s, false) end
			end
			if s.geladen and not clashes[m] and not m:GetAttribute("NPC") then
				s.fluch = math.max(0, s.fluch - Cfg.FluchAbfluss * dt)
				if s.fluch <= 0 then setzeLadung(m, s, false) end
			elseif not s.geladen and not m:GetAttribute("Verstaerkt") and not m:GetAttribute("Insight") and (m:GetAttribute("Technik") or "") == "" then
				if t >= (m:GetAttribute("KeineEnergieBis") or 0) then s.fluch = math.min(100, s.fluch + Cfg.FluchRegeneration * (m:GetAttribute("SegenBis") and Cfg.Guidance.segenEnergie or 1) * dt) end
			end
			local tech = m:GetAttribute("Technik") or ""
			if tech ~= "" then
				s.fluch = math.max(0, s.fluch - (tech == "Blut" and Cfg.Schuppen.abfluss or Cfg.Schatten.abfluss) * dt)
				if s.fluch <= 0 or s.ko or s.tot or s.hum.Health <= 0 or m:GetAttribute("Szene") then technikAus(m) end
			end
			m:SetAttribute("Fluch", s.fluch)
			if s.blutetBis and t < s.blutetBis and not s.ko and s.hum.Health > 1 then
				s.hum.Health = math.max(1, s.hum.Health - Cfg.BlutungProSekunde * dt)
			end
			if s.ausdauer <= 1 then s.erschoepft = true elseif s.ausdauer >= 30 then s.erschoepft = false end
			skillWerte(m, s, dt)
			local schnell = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > 4
			if s.parkour then
				local ab = Cfg.ParkourAbfluss[s.parkour]
				if ab then
					if m:GetAttribute("Verstaerkt") then s.fluch = math.max(0, s.fluch - ab * Cfg.FluchatemFaktor * dt)
					else s.ausdauer = math.max(0, s.ausdauer - ab * dt) end
				end
				s.verbrauchtAb = t
				if s.ko or t < s.stunBis or (ab and s.ausdauer <= 0 and not m:GetAttribute("Verstaerkt")) then
					s.parkour = nil
					m:SetAttribute("Parkour", "")
					tempo(m, s)
				end
			end
			local an = not s.parkour and s.willSprint and schnell and (not s.erschoepft or m:GetAttribute("Verstaerkt")) and not s.blockt and not s.ko and t >= s.frei and t >= s.stunBis
			if an then
				if m:GetAttribute("Verstaerkt") then s.fluch = math.max(0, s.fluch - Cfg.SprintVerbrauch * Cfg.FluchatemFaktor * dt)
				else s.ausdauer = math.max(0, s.ausdauer - Cfg.SprintVerbrauch * dt) end
				s.verbrauchtAb = t
			elseif t - s.verbrauchtAb > 0.8 then
				s.ausdauer = math.min(s.max, s.ausdauer + Cfg.Regeneration * s.regen * dt)
			end
			m:SetAttribute("Ausdauer", s.ausdauer)
			if an ~= s.sprintet then
				s.sprintet = an
				m:SetAttribute("Sprint", an)
				tempo(m, s)
			end
		end
	end
end)

---------------------------------------------------------------- Fluch (Gegner)
do
	local HEIM_F = Vector3.new(0, 3.8, 230) -- weit genug vom Stadttor weg
	local HAUT, DUNKEL = Color3.fromRGB(118, 52, 140), Color3.fromRGB(52, 26, 66)

	local function teil(m, name, groesse, farbe, material)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Color, p.Material = name, groesse, farbe, material or Enum.Material.SmoothPlastic
		p.CanCollide, p.Massless = false, true
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = m
		return p
	end
	local function gelenk(name, a, b, c0, c1)
		local j = Instance.new("Motor6D")
		j.Name, j.Part0, j.Part1, j.C0, j.C1 = name, a, b, c0, c1
		j.Parent = a
	end
	local function fest(a, p, versatz)
		p.CFrame = a.CFrame * versatz
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = a, p, p
	end

	local function baue()
		local m = Instance.new("Model")
		m.Name = "Fluch"
		local root = teil(m, "HumanoidRootPart", Vector3.new(2, 2, 1.6), DUNKEL)
		root.Transparency, root.CanCollide, root.Massless = 1, true, false
		root.CFrame = CFrame.new(HEIM_F) * CFrame.Angles(0, math.pi, 0)
		local rumpf = teil(m, "UpperTorso", Vector3.new(3.1, 2.7, 1.9), HAUT)
		rumpf.CFrame = root.CFrame * CFrame.new(0, 1.4, 0)
		gelenk("F_Taille", root, rumpf, CFrame.new(0, 0.3, 0), CFrame.new(0, -1.1, 0))
		for i = 0, 3 do -- Stacheln am Rücken
			local s = teil(m, "Stachel", Vector3.new(0.35, 0.9, 0.9), DUNKEL)
			s.Shape = Enum.PartType.Wedge
			fest(rumpf, s, CFrame.new(0, 1.1 - i * 0.65, 1.25))
		end
		for _, v in { Vector3.new(-0.8, 0.4, -0.98), Vector3.new(0.5, -0.3, -0.98), Vector3.new(0.95, 0.7, -0.98) } do
			local auge = teil(m, "Auge", Vector3.one * 0.38, Color3.fromRGB(255, 220, 90), Enum.Material.Neon)
			auge.Shape = Enum.PartType.Ball
			fest(rumpf, auge, CFrame.new(v))
		end
		local kopf = teil(m, "Head", Vector3.new(2, 2, 2), HAUT)
		kopf.Transparency = 1
		kopf.CFrame = rumpf.CFrame * CFrame.new(0, 2.2, -0.6)
		gelenk("F_Hals", rumpf, kopf, CFrame.new(0, 1.35, -0.5), CFrame.new(0, -0.95, 0.1))
		local vorlage = game.ServerStorage:FindFirstChild("FluchKopf")
		if vorlage then
			local mesh = vorlage:FindFirstChildWhichIsA("BasePart", true):Clone()
			mesh.Anchored, mesh.CanCollide, mesh.Massless = false, false, true
			local dreh = mesh.CFrame.Rotation
			mesh.Size *= 1.15
			mesh.CFrame = kopf.CFrame * dreh
			mesh.Parent = m
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1, w.Parent = kopf, mesh, mesh
		else
			kopf.Transparency = 0
		end
		for _, seite in { { "R", 1, 1.25 }, { "L", -1, 0.9 } } do
			local n, x, dick = seite[1], seite[2], seite[3] -- rechter Arm ist missgebildet groß
			local ober = teil(m, n == "R" and "RightUpperArm" or "LeftUpperArm", Vector3.new(0.85 * dick, 2.2, 0.85 * dick), HAUT)
			ober.CFrame = rumpf.CFrame * CFrame.new(x * 2, 0, 0)
			gelenk("F_Schulter" .. n, rumpf, ober, CFrame.new(x * 1.95, 0.85, 0), CFrame.new(0, 0.9, 0))
			local unter = teil(m, n == "R" and "RightLowerArm" or "LeftLowerArm", Vector3.new(1 * dick, 2.4, 1 * dick), DUNKEL)
			unter.CFrame = ober.CFrame * CFrame.new(0, -2.1, 0)
			gelenk("F_Ellbogen" .. n, ober, unter, CFrame.new(0, -1, 0), CFrame.new(0, 1.1, 0))
			for k = -1, 1 do
				local kralle = teil(m, "Kralle", Vector3.new(0.18 * dick, 1.1 * dick, 0.4 * dick), Color3.fromRGB(230, 220, 200))
				kralle.Shape = Enum.PartType.Wedge
				fest(unter, kralle, CFrame.new(k * 0.34 * dick, -1.2 - 0.5 * dick, -0.25) * CFrame.Angles(math.rad(165), math.rad(180), 0))
			end
			local schenkel = teil(m, n == "R" and "RightUpperLeg" or "LeftUpperLeg", Vector3.new(1.05, 1.7, 1.05), DUNKEL)
			schenkel.CFrame = root.CFrame * CFrame.new(x * 0.8, -1.35, 0)
			gelenk("F_Huefte" .. n, root, schenkel, CFrame.new(x * 0.85, -0.6, 0), CFrame.new(0, 0.75, 0))
			local bein = teil(m, n == "R" and "RightFoot" or "LeftFoot", Vector3.new(0.85, 1.85, 1), HAUT)
			bein.CFrame = schenkel.CFrame * CFrame.new(0, -1.55, 0)
			gelenk("F_Knie" .. n, schenkel, bein, CFrame.new(0, -0.75, 0), CFrame.new(0, 0.85, 0))
		end
		local rauch = Instance.new("ParticleEmitter")
		rauch.Texture = "rbxasset://textures/particles/smoke_main.dds"
		rauch.Color = ColorSequence.new(Color3.fromRGB(70, 30, 140), Color3.fromRGB(20, 10, 40))
		rauch.Size, rauch.Transparency = NumberSequence.new(1.6, 0.2), NumberSequence.new(0.6, 1)
		rauch.Rate, rauch.Lifetime, rauch.Speed = 14, NumberRange.new(0.8, 1.5), NumberRange.new(1, 2)
		rauch.Acceleration = Vector3.new(0, 4, 0)
		rauch.Parent = rumpf
		local hum = Instance.new("Humanoid")
		hum.RigType, hum.RequiresNeck, hum.HipHeight = Enum.HumanoidRigType.R15, false, 2.8
		hum.MaxHealth, hum.Health, hum.WalkSpeed = Cfg.FluchLeben, Cfg.FluchLeben, 12
		hum.DisplayName = "Fluch  [Grad 3]"
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOn
		hum.Parent = m
		m.PrimaryPart = root
		m:SetAttribute("NPC", true)
		m:SetAttribute("Biest", true)
		m.Parent = workspace
		root:SetNetworkOwner(nil)
		registriere(m)
		kaempfer[m].biest = true
		CollectionService:AddTag(m, "Fluchwesen")
		return m
	end

	local KRALLE = { schaden = 14, haltung = 25, reichweite = 8.5 }
	local PRANKE = { schaden = 20, haltung = 45, reichweite = 9, wucht = true }

	local function starte(m, s, name, dauer, schlaege)
		s.token += 1
		local token = s.token
		s.blockt = false
		s.frei = jetzt() + dauer
		setze(m, name)
		for _, sch in schlaege or {} do
			task.delay(sch[1], function()
				if s.token ~= token or s.hum.Health <= 0 or jetzt() < s.stunBis then return end
				sch[2](token)
			end)
		end
		task.delay(dauer, function()
			if s.token == token and m:GetAttribute("Aktion") == name then s.blockt = false setze(m, "") end
		end)
	end

	local function schlag(m, s, daten, stoss)
		return function()
			local root = m.HumanoidRootPart
			root:ApplyImpulse(root.CFrame.LookVector * stoss * root.AssemblyMass)
			einschlag(m, s, daten, m:GetAttribute("Aktion"))
		end
	end

	local function spezial(m, s)
		return function()
			local root = m.HumanoidRootPart
			FX:FireAllClients("Bruch", root.Position, Vector3.yAxis, m)
			for z, zs in kaempfer do
				local p = Players:GetPlayerFromCharacter(z)
				local r = z:FindFirstChild("HumanoidRootPart")
				if zs.klon and r and (r.Position - root.Position).Magnitude < 17 then zs.klon() continue end
				if not (p or z:GetAttribute("TotenWolf")) or not r or zs.ko or z:GetAttribute("Szene") or zs.hum.Health <= 0 or jetzt() < zs.iframesBis then continue end
				local d = r.Position - root.Position
				if d.Magnitude > 17 or r.Position.Y > root.Position.Y + 5 then continue end -- hoch genug springen rettet
				zs.blockt, zs.halten = false, false
				local richtung = (d * Vector3.new(1, 0, 1)).Unit
				zs.letzterAngreifer = m
				local schaden = technikSchaden(m, z, 30)
				if zs.hum.Health <= schaden then
					knockout(z, zs)
					FX:FireAllClients("KO", r.Position, richtung, z, 30, m)
				else
					zs.hum:TakeDamage(schaden)
					stun(z, zs, 1, "TrefferSchwer")
					FX:FireAllClients("Wucht", r.Position, richtung, z, 30, m)
				end
				r:ApplyImpulse((richtung * 45 + Vector3.new(0, 35, 0)) * r.AssemblyMass)
			end
		end
	end

	local function denke(m)
		local s, root, hum = kaempfer[m], m.HumanoidRootPart, m.Humanoid
		local naechster, spezialAb, koSeit = 0, jetzt() + 8, {}
		while m.Parent and hum.Health > 0 do
			task.wait(0.08)
			local t = jetzt()
			if t < s.stunBis or t < s.frei then continue end
			local ziel, dist, opfer = nil, 45, nil
			for _, p in Players:GetPlayers() do
				local c = p.Character
				local r = c and c:FindFirstChild("HumanoidRootPart")
				local zs = c and kaempfer[c]
				if not r or not zs or zs.hum.Health <= 0 or zs.tot or c:GetAttribute("Szene") then continue end
				local d = (r.Position - root.Position).Magnitude
				if d > 45 or (r.Position - HEIM_F).Magnitude > 40 then continue end -- Jagdrevier
				if zs.ko then
					koSeit[c] = koSeit[c] or t
					if t - koSeit[c] > 4.5 and not zs.finisht then opfer = c end
				else
					koSeit[c] = nil
					if d < dist then ziel, dist = c, d end
				end
			end
			ziel = koeder(ziel, root)
			local w, wd = gegenwehr(s, root, ziel, 45)
			if w then ziel, dist = w, wd end
			if not ziel and opfer then -- liegende Beute wird verschlungen
				local r, zs = opfer.HumanoidRootPart, kaempfer[opfer]
				if (r.Position - root.Position).Magnitude > 6 then hum:MoveTo(r.Position) continue end
				hum:MoveTo(root.Position)
				fluchReiss(m, s, opfer, zs)
				koSeit[opfer] = nil
				continue
			end
			if not ziel then
				if (root.Position - HEIM_F).Magnitude > 8 then hum:MoveTo(HEIM_F) end
				if t - (s.letzterTreffer or 0) > 8 then hum.Health = math.min(hum.MaxHealth, hum.Health + 1) end
				continue
			end
			local zr = ziel.HumanoidRootPart
			local flach = Vector3.new(zr.Position.X, root.Position.Y, zr.Position.Z)
			local angriff = Cfg.Angriffe[ziel:GetAttribute("Aktion") or ""]
			if angriff and dist < 9 and math.random() < 0.09 then -- Block mit den Unterarmen
				root.CFrame = CFrame.lookAt(root.Position, flach)
				hum:MoveTo(root.Position)
				starte(m, s, "FBlock", 0.9)
				s.blockt = true
				s.blockSeit = -9
			elseif t > spezialAb and dist < 15 then
				spezialAb = t + 14
				hum:MoveTo(root.Position)
				starte(m, s, "FSpezial", 2.5, { { 1.5, spezial(m, s) } })
			elseif dist < 7 and t >= naechster then
				root.CFrame = CFrame.lookAt(root.Position, flach)
				hum:MoveTo(root.Position)
				if math.random() < 0.35 then
					starte(m, s, "FDoppel", 1.5, { { 0.5, schlag(m, s, KRALLE, 14) }, { 1.0, schlag(m, s, PRANKE, 18) } })
				else
					starte(m, s, "FKralle", 1.05, { { 0.55, schlag(m, s, KRALLE, 18) } })
				end
				naechster = t + math.random(16, 24) / 10
			elseif dist > 5 then
				hum:MoveTo(zr.Position)
			else
				root.CFrame = CFrame.lookAt(root.Position, flach)
			end
		end
	end

	local function erschaffe()
		local m = baue()
		m.Humanoid.Died:Connect(function()
			local s = kaempfer[m]
			setze(m, "FTod")
			m.HumanoidRootPart.Anchored = true
			if s and s.beitrag then
				for p in s.beitrag do game.ServerStorage.XPGeben:Fire(p, Cfg.FluchXP) end
			end
			if s and s.exorzist and s.exorzist.Parent then
				game.ServerStorage.XPGeben:Fire(s.exorzist, Cfg.ExorzXP)
				s.exorzist:SetAttribute("Exorziert", (s.exorzist:GetAttribute("Exorziert") or 0) + 1)
			end
			kaempfer[m] = nil
			CollectionService:RemoveTag(m, "Kaempfer")
			task.delay(2.2, function() m:Destroy() end)
			task.delay(12, erschaffe)
		end)
		task.spawn(denke, m)
	end
	task.defer(erschaffe)
end

-- Schnittstelle für den StadtServer
do
	local api = require(game.ServerStorage:WaitForChild("KampfAPI"))
	api.kaempfer, api.registriere, api.setze, api.tempo, api.stun = kaempfer, registriere, setze, tempo, stun
	api.baueSpeer, api.blutBonus, api.blutKann, api.blutMeldung = baueSpeer, blutBonus, blutKann, blutMeldung
	api.einschlag, api.knockout, api.fluchNieder, api.FX = einschlag, knockout, fluchNieder, FX
	api.koeder, api.richtungVon = koeder, richtungVon
	api.sterben, api.jetzt, api.baueMesser, api.bodenY, api.handle = sterben, jetzt, baueMesser, bodenY, handle
	api.verbrauche, api.kriechRichtung, api.waffeVon = verbrauche, kriechRichtung, waffeVon
	api.umdrehen, api.setzeLadung, api.entladen, api.technikSchaden, api.freieBahn = umdrehen, setzeLadung, entladen, technikSchaden, freieBahn
end

-- Haltung regeneriert
while true do
	task.wait(0.2)
	for m, s in kaempfer do
		if s.haltung > 0 and jetzt() - s.letzterTreffer > 2 then
			s.haltung = math.max(0, s.haltung - 4)
			m:SetAttribute("Haltung", s.haltung)
		end
	end
end
