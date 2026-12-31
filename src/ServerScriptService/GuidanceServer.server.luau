-- Fluchtechnik Guidance: der Meilenstein (J) mit Gericht. Regeln auf dem Server
-- Posen und Zeiten: GuidancePosen. Bild, Ton, Waage und Befreiungskampf: GuidanceClient. Werte: KampfConfig.Guidance
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Cfg = require(RS:WaitForChild("KampfConfig"))
local Posen = require(RS:WaitForChild("GuidancePosen"))
local API = require(game:GetService("ServerStorage"):WaitForChild("KampfAPI"))
while not (API.kaempfer and API.handle and API.stadt and API.mission) do task.wait() end
local Z, I = Posen.zeiten, Cfg.Guidance
local M = Z.Meile
local kaempfer, jetzt, setze, tempo, FX = API.kaempfer, API.jetzt, API.setze, API.tempo, API.FX
local V3, FLACH = Vector3.new, Vector3.new(1, 0, 1)
local zufall = Random.new()
local felder = {} -- [Model des Richters] = laufendes Gericht
local kniet = {} -- [Model] = { m, s, feld, token, ... }
local last = {} -- [Model] = Gewicht des Lichts, 0..1
local function hoch(m, s) return s.hum.HipHeight + m.HumanoidRootPart.Size.Y / 2 end
local function flach(v) v *= FLACH return v.Magnitude > 0.05 and v.Unit or Vector3.zAxis end
local function geschuetzt(m)
	return m:GetAttribute("Szene") or m:GetAttribute("Intro") or m:GetAttribute("ClashRolle") or m:GetAttribute("Statist") or m:FindFirstChildOfClass("ForceField") or m:GetAttribute("Aktion") == "Aufwachen"
end

---------------------------------------------------------------- Taten: was auf der Waage liegt
local ZEUG = {
	Wache = { { "Hat für Gold weggesehen", 0.7 }, { "Schlug einen Hungernden", 0.75 }, { "Hält nachts allein Wache", 0.25 }, { "Hat ein Kind aus dem Fluss gezogen", 0.1 }, { "Führte einen falschen Befehl aus", 0.6 } },
	Buerger = { { "Teilt das letzte Brot", 0.1 }, { "Hat nie jemanden verletzt", 0.1 }, { "Log vor dem Richter", 0.6 }, { "Pflegt die kranke Mutter", 0.05 }, { "Stahl vom Nachbarn", 0.65 } },
	Finster = { { "Dient den Flüchen", 0.95 }, { "Hat im Dunklen Tempel geopfert", 1 }, { "Tötete für Gold", 0.9 }, { "Träumt noch von zu Hause", 0.45 } },
	Fremd = { { "Zog zuerst die Klinge", 0.7 }, { "Ließ einen Freund zurück", 0.65 }, { "Hielt ein Versprechen", 0.2 }, { "Verschonte einen Feind", 0.15 }, { "Tötete im Zorn", 0.85 } },
}
local function taten(m)
	local p = Players:GetPlayerFromCharacter(m)
	local liste, schuld = {}, 0
	if p then
		local tote = p:GetAttribute("Getoetet") or 0
		table.insert(liste, tote == 0 and "Hat niemanden getötet" or tote == 1 and "Hat 1 Menschen getötet" or `Hat {tote} Menschen getötet`)
		schuld = math.clamp(tote / 12, 0, 0.6)
		local ruf = 0
		for n, w in p:GetAttributes() do if n:sub(1, 4) == "Ruf_" and type(w) == "number" and w < ruf then ruf = w end end
		if ruf <= -30 then table.insert(liste, "In einer Stadt gefürchtet") schuld += 0.2 end
		if p:GetAttribute("Seite") == "Koenig" then table.insert(liste, "Kniet vor dem Fluchkönig") schuld += 0.35 elseif p:GetAttribute("Seite") == "Akademie" then table.insert(liste, "Widerstand dem Fluchkönig") schuld -= 0.15 end
		return math.clamp(schuld + 0.1, 0.05, 1), table.concat(liste, "\n")
	end
	local art = m:GetAttribute("Wache") and "Wache" or (m.Name:find("Curse") or m.Name:find("Tempel") or m.Name:find("Priester")) and "Finster" or m.Name == "Buerger" and "Buerger" or m:GetAttribute("Buerger") and "Buerger" or "Fremd"
	local vor = table.clone(ZEUG[art])
	for _ = 1, 2 do
		local e = table.remove(vor, zufall:NextInteger(1, #vor))
		table.insert(liste, e[1])
		schuld += e[2] / 2
	end
	return schuld, table.concat(liste, "\n")
end
API.guTaten = taten

---------------------------------------------------------------- Auf die Knie, zu Staub, wieder frei
local EIGEN = { "GuKniet", "GuVon", "GuSchuld", "GuTaten", "GuZone", "GuBreite", "GuTempo", "GuStart", "GuNr", "GuBis", "GuKampf" }
local reisstLos
local function raeume(m)
	kniet[m] = nil
	for _, a in EIGEN do m:SetAttribute(a, nil) end
end
local function leicht(m, s) -- das Gewicht fällt ab
	if last[m] or m:GetAttribute("LichtLast") then
		last[m] = nil
		m:SetAttribute("LichtLast", nil)
		m:SetAttribute("LichtVon", nil)
		m:SetAttribute("LichtOrt", nil)
	end
	if s and s.lichtTempo then s.lichtTempo = nil tempo(m, s) end
end
local function loslassen(m, s)
	local root = m:FindFirstChild("HumanoidRootPart")
	if not root then return end
	root.Anchored = false
	if m:GetAttribute("NPC") then pcall(root.SetNetworkOwner, root, nil) end
	s.finisht, s.stunBis, s.frei, s.iframesBis = false, 0, 0, jetzt() + 1
	setze(m, "")
	tempo(m, s)
end
local function beuge(feld, m, s)
	local root = m.HumanoidRootPart
	s.token += 1
	s.blockt, s.halten, s.willSprint, s.parkour, s.blutetBis = false, false, false, nil, nil
	if s.ko then s.ko = false m:SetAttribute("KO", false) end
	s.stunBis, s.frei, s.iframesBis, s.finisht = math.huge, math.huge, math.huge, true
	m:SetAttribute("Parkour", "")
	m:SetAttribute("Verstaerkt", false)
	m:SetAttribute("Technik", "")
	m:SetAttribute("Sprint", false)
	leicht(m, s)
	s.hum:MoveTo(root.Position)
	root.Anchored = true
	-- er kniet zum Richter hin
	local fr = feld.m:FindFirstChild("HumanoidRootPart")
	local hin = flach((fr and fr.Position or feld.ort) - root.Position)
	local ort = V3(root.Position.X, API.bodenY(root.Position) + hoch(m, s), root.Position.Z)
	root.CFrame = CFrame.lookAt(ort, ort + hin)
	local schuld, text = taten(m)
	m:SetAttribute("GuSchuld", schuld)
	m:SetAttribute("GuTaten", text)
	m:SetAttribute("GuVon", feld.m.Name)
	m:SetAttribute("GuKniet", jetzt())
	kniet[m] = { m = m, s = s, feld = feld, token = s.token, spieler = Players:GetPlayerFromCharacter(m) }
	setze(m, "GuKniet")
	tempo(m, s)
	s.letzterTreffer, s.letzterAngreifer = jetzt(), feld.m
	if s.beiTreffer then task.spawn(s.beiTreffer, feld.m) end
end
local function zuStaub(feld, m, s) -- Flüche werden exorziert; Bosse überstehen es, verlieren aber viel Leben
	local root = m.HumanoidRootPart
	if feld.verbrannt[m] then return end
	feld.verbrannt[m] = true
	if feld.spieler then s.beitrag = s.beitrag or {} s.beitrag[feld.spieler] = true end
	s.letzterTreffer, s.letzterAngreifer = jetzt(), feld.m
	local boss = s.niederlage ~= nil
	FX:FireAllClients("GuStaub", root.Position, Vector3.yAxis, m, boss)
	if boss then
		local rest = s.hum.Health - s.hum.MaxHealth * I.boss
		if rest <= 1 then API.fluchNieder(m, s) else s.hum.Health = rest end
		return
	end
	s.token += 1
	s.stunBis, s.frei, s.finisht = math.huge, math.huge, true
	root.Anchored = true
	task.delay(1.1, function() if m.Parent then s.hum.Health = 0 end end)
end
local function erfassbar(feld, m, s, verstossen)
	local r = m:FindFirstChild("HumanoidRootPart")
	if m == feld.m or not r or kniet[m] or s.tot or s.finisht or s.hum.Health <= 0 or felder[m] or s.meister == feld.m or geschuetzt(m) or m:GetAttribute("GuBefreit") and not verstossen then return false end
	if m:GetAttribute("Ertrinkt") or m:GetAttribute("Gepackt") then return false end
	local d = r.Position - feld.ort
	return math.abs(d.Y - 3) <= I.hoehe, (d * FLACH).Magnitude, r
end

---------------------------------------------------------------- Das Urteil
local function belohne(feld)
	local m = feld.m
	local t = jetzt()
	m:SetAttribute("GerichtBis", math.max(t, m:GetAttribute("GerichtBis") or 0) + I.lohn)
	m:SetAttribute("Gerichtet", (m:GetAttribute("Gerichtet") or 0) + 1)
end
local function richte(feld, geste, dauer, zu)
	local m, s = feld.m, feld.s
	local root = m.HumanoidRootPart
	s.token += 1
	feld.token = s.token
	local token = s.token
	local t = jetzt()
	s.blockt, s.halten = false, false
	s.frei, s.stunBis, s.iframesBis = t + dauer, t + dauer, t + dauer + 0.3
	root.CFrame = CFrame.lookAt(root.Position, root.Position + flach(zu - root.Position))
	setze(m, geste)
	tempo(m, s)
	task.delay(dauer, function() if m.Parent and s.token == token then s.frei, s.stunBis = 0, 0 setze(m, "") tempo(m, s) end end)
end
local function neueZone(k)
	local m = k.m
	k.breite = 0.25 - k.nr * 0.02
	k.zone = zufall:NextNumber(k.breite / 2 + 0.04, 0.96 - k.breite / 2)
	k.tempo = 0.6 + k.nr * 0.1
	k.start = jetzt()
	m:SetAttribute("GuZone", k.zone)
	m:SetAttribute("GuBreite", k.breite)
	m:SetAttribute("GuTempo", k.tempo)
	m:SetAttribute("GuStart", k.start)
	m:SetAttribute("GuNr", k.nr)
end
local function zeiger(k, t) local x = (t - k.start) * k.tempo * 2 % 2 return x > 1 and 2 - x or x end -- genauso im GuidanceClient
function API.guTaste(m, _, wann)
	local k = kniet[m]
	local t = jetzt()
	if not k or not k.kampf or k.ausgang or t < k.start + 0.12 or t - (k.zuletzt or 0) < 0.12 then return end
	k.zuletzt = t
	if type(wann) == "number" and wann == wann then t = math.clamp(wann, t - 0.35, t) end
	if math.abs(zeiger(k, t) - k.zone) <= k.breite / 2 + 0.03 then
		k.nr += 1
		if k.nr >= I.ketten then m:SetAttribute("GuNr", k.nr) k.ausgang = "frei" else neueZone(k) end
	else
		k.bis -= I.fehler
		m:SetAttribute("GuBis", k.bis)
	end
end
local function verdamme(k)
	local m, s, feld = k.m, k.s, k.feld
	local token = s.token
	local root = m.HumanoidRootPart
	raeume(m)
	setze(m, "GuVerdammt")
	FX:FireAllClients("GuAbgrund", root.Position - V3(0, hoch(m, s), 0), root.CFrame.LookVector, m)
	task.delay(Z.Verdammt.zu, function()
		if not m.Parent or s.token ~= token or s.hum.Health <= 0 then return end
		if m:GetAttribute("NPC") then for _, p in m:GetDescendants() do if p:IsA("BasePart") then p.Transparency = 1 elseif p:IsA("Decal") then p.Transparency = 1 end end end
		API.sterben(m, s, feld.m)
		if not s.tot and m.Parent then loslassen(m, s) end -- wer nicht sterben kann, kommt frei
	end)
end
-- Das Licht wirft jemanden aus dem Kreis: die Clients zeichnen den Flug (GuWurf), der Server setzt ihn am Ende ab
local function schleudere(feld, m, s, aktion, z, bis)
	local root = m.HumanoidRootPart
	local token = s.token
	local h = hoch(m, s)
	local weg = (root.Position - feld.ort) * FLACH
	local weit = weg.Magnitude
	weg = weit > 1 and weg.Unit or -flach(root.CFrame.LookVector)
	local lang = math.max(20, bis - weit)
	local ab = V3(root.Position.X, API.bodenY(root.Position), root.Position.Z)
	local strahl = RaycastParams.new()
	strahl.FilterType, strahl.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, game:GetService("CollectionService"):GetTagged("Kaempfer")
	for _, hh in { 2.5, 6 } do -- Mauern halten ihn auf
		local hit = workspace:Raycast(ab + V3(0, hh, 0), weg * (lang + 3), strahl)
		if hit and hit.Normal.Y < 0.6 then lang = math.min(lang, math.max(3, hit.Distance - 3)) end
	end
	local boden, y, n = { ab.Y }, ab.Y, 12
	for i = 1, n do -- Boden unter der Bahn
		local o = ab + weg * lang * i / n
		local neu = API.bodenY(V3(o.X, y + 7, o.Z))
		if neu - y > 7 or y - neu > 14 then lang *= (i - 1) / n boden = { ab.Y, ab.Y } for j = 1, n do boden[j + 1] = API.bodenY(ab + weg * lang * j / n + V3(0, 7, 0)) end break end
		y = neu
		boden[i + 1] = neu
	end
	local ziel = V3(ab.X, boden[#boden], ab.Z) + weg * lang
	root.Anchored = true
	root.CFrame = CFrame.lookAt(ab + V3(0, h, 0), ab + V3(0, h, 0) - weg)
	setze(m, aktion)
	FX:FireAllClients("GuWurf", ab, weg, m, { art = aktion == "GuPrall" and "Prall" or "Befreit", start = jetzt(), lang = lang, boden = boden, h = h, mitte = feld.ort })
	local function gilt() return m.Parent and root.Parent and s.token == token and s.hum.Health > 0 end
	task.delay(z.roll, function() if gilt() then root.CFrame = CFrame.lookAt(ziel + V3(0, h, 0), ziel + V3(0, h, 0) - weg) end end)
	task.delay(z.ende, function() if gilt() then loslassen(m, s) end end)
end
function reisstLos(k)
	local m, s = k.m, k.s
	raeume(m)
	s.hum.Health = math.max(1, s.hum.MaxHealth * I.restLeben)
	s.fluch = 0
	m:SetAttribute("Fluch", 0)
	m:SetAttribute("KeineEnergieBis", jetzt() + I.ohneEnergie)
	m:SetAttribute("GuBefreit", true) -- dieses Gericht holt ihn nicht noch einmal
	k.feld.verstossen[m] = true
	schleudere(k.feld, m, s, "GuBefreit", Z.Befreit, I.weite + I.hinaus)
	FX:FireAllClients("GuFrei", m.HumanoidRootPart.Position, m.HumanoidRootPart.CFrame.LookVector, m)
end
-- wer schon verstoßen wurde, kommt nicht mehr herein: am Rand wirft ihn die Kraft zurück
local function pralle(feld, m, s)
	s.token += 1
	s.blockt, s.halten, s.willSprint, s.parkour = false, false, false, nil
	s.stunBis, s.frei, s.iframesBis, s.finisht = math.huge, math.huge, math.huge, true
	m:SetAttribute("Parkour", "")
	m:SetAttribute("Sprint", false)
	leicht(m, s)
	feld.beschwert[m] = nil
	schleudere(feld, m, s, "GuPrall", Z.Prall, I.weite + 32)
end
local function segne(k)
	local m, s = k.m, k.s
	local token = s.token
	raeume(m)
	setze(m, "GuGesegnet")
	local bis = jetzt() + I.segen
	if not s.segenPlus then
		s.segenPlus = s.hum.MaxHealth * (I.segenLeben - 1)
		s.hum.MaxHealth += s.segenPlus
	end
	s.hum.Health = math.min(s.hum.MaxHealth, s.hum.Health + s.segenPlus)
	m:SetAttribute("SegenBis", bis)
	FX:FireAllClients("GuSegen", m.HumanoidRootPart.Position, m.HumanoidRootPart.CFrame.LookVector, m)
	task.delay(Z.Gesegnet.ende, function() if m.Parent and s.token == token and s.hum.Health > 0 then loslassen(m, s) end end)
	task.delay(I.segen + 0.05, function()
		if not m.Parent or not s.segenPlus or jetzt() < (m:GetAttribute("SegenBis") or 0) then return end
		s.hum.MaxHealth -= s.segenPlus
		s.hum.Health = math.min(s.hum.Health, s.hum.MaxHealth)
		s.segenPlus = nil
		m:SetAttribute("SegenBis", nil)
	end)
end
-- wahl = { Model, "schuldig" | "unschuldig" }
function API.guUrteil(m, s, t, wahl)
	local feld = felder[m]
	if not feld or not feld.gericht or type(wahl) ~= "table" or typeof(wahl[1]) ~= "Instance" or t < s.frei or t < s.stunBis then return end
	local k = kniet[wahl[1]]
	if not k or k.feld ~= feld or k.kampf or k.fertig then return end
	local root, r = m:FindFirstChild("HumanoidRootPart"), k.m:FindFirstChild("HumanoidRootPart")
	if not root or not r or (r.Position - root.Position).Magnitude > I.nah + 3 then return end
	if wahl[2] == "schuldig" then
		richte(feld, "GuSchuldig", Z.Schuldig.ende, r.Position)
		belohne(feld)
		if k.spieler then
			k.kampf, k.nr, k.bis = true, 0, t + I.zeit
			k.m:SetAttribute("GuBis", k.bis)
			neueZone(k)
			k.m:SetAttribute("GuKampf", true)
		else
			k.fertig = true
			verdamme(k)
		end
	elseif wahl[2] == "unschuldig" then
		k.fertig = true
		richte(feld, "GuUnschuldig", Z.Unschuldig.ende, r.Position)
		belohne(feld)
		task.delay(Z.Unschuldig.gibt, function() if k.m.Parent and k.s.token == k.token and k.s.hum.Health > 0 then segne(k) end end)
	end
end
-- die Finisher-Taste gehört beim Gericht den Knienden
function API.guNahe(m)
	if not felder[m] then return false end
	local root = m:FindFirstChild("HumanoidRootPart")
	for z, k in kniet do
		local r = z:FindFirstChild("HumanoidRootPart")
		if k.feld.m == m and r and root and (r.Position - root.Position).Magnitude < I.nah + 3 then return true end
	end
	return false
end

---------------------------------------------------------------- Ablauf
local function gewichte(feld, t, dt)
	local fr = feld.m:FindFirstChild("HumanoidRootPart")
	for m, s in kaempfer do
		local raus = feld.verstossen[m]
		local geht, d, r = erfassbar(feld, m, s, raus)
		if geht and raus and not s.ko and d < I.weite + 1 then pralle(feld, m, s) continue end
		if not geht or s.klon or s.ko or d > I.aussen then if last[m] and feld.beschwert[m] then feld.beschwert[m] = nil leicht(m, s) end continue end
		local kraft = math.clamp(1 - (d - I.weite * 0.6) / (I.aussen - I.weite * 0.6), 0.1, 1) -- je näher, desto schwerer
		if feld.gericht and d < I.weite then
			if s.hum.Health > 0 and m:GetAttribute("Biest") then zuStaub(feld, m, s) continue end
			feld.dauer[m] = (feld.dauer[m] or 0) + dt * (d < I.weite * 0.6 and 3 or 1)
			if feld.dauer[m] > I.beugt then beuge(feld, m, s) continue end
		end
		feld.beschwert[m], last[m] = true, kraft
		m:SetAttribute("LichtVon", feld.m.Name)
		m:SetAttribute("LichtOrt", feld.ort)
		if math.abs((m:GetAttribute("LichtLast") or 0) - kraft) > 0.03 then m:SetAttribute("LichtLast", kraft) end
		s.lichtTempo = 1 - 0.8 * kraft
		tempo(m, s)
		if m:GetAttribute("NPC") and not r.Anchored and fr then -- Spieler zieht der eigene Client zurück
			local weg = flach(r.Position - fr.Position)
			if r.AssemblyLinearVelocity:Dot(-weg) > 0.5 then r:ApplyImpulse(weg * r.AssemblyMass * kraft * 5) end
		end
	end
end
local function ablauf(feld)
	local m, s = feld.m, feld.s
	local root = m.HumanoidRootPart
	local function gilt() return m.Parent and root.Parent and s.token == feld.token and s.hum.Health > 0 and not s.ko end
	local alt = jetzt()
	local stoss, wink, unten = false, false, false
	local ruhe
	while m.Parent and root.Parent and s.hum.Health > 0 and not s.ko do
		local t = jetzt() - feld.start
		if t < M.ende and not gilt() then break end
		local dt = math.min(0.3, jetzt() - alt)
		alt = jetzt()
		if t >= M.saeule and not stoss then -- die Lichtsäule wirft alles zurück, was zu nah steht
			stoss = true
			for z, zs in kaempfer do
				local geht, d, r = erfassbar(feld, z, zs)
				if not geht or d > I.wurf or zs.ko or jetzt() < zs.iframesBis then continue end
				if zs.klon then task.defer(zs.klon) continue end
				if not zs.fest then API.stun(z, zs, 1.4, z:GetAttribute("Biest") and "Zucken" or "TrefferSchwer") end
				if not r.Anchored then r:ApplyImpulse((flach(r.Position - feld.ort) * 58 + V3(0, 26, 0)) * r.AssemblyMass) end
			end
		end
		if t >= M.wink then
			feld.gericht = true
			if t < M.wink + 1.6 then -- eine kleine Geste, und alle fallen auf die Knie
				for z, zs in kaempfer do
					local geht, d = erfassbar(feld, z, zs)
					if not geht or d > math.min(I.weite, (t - M.wink) * I.welle) then continue end
					if zs.klon then zs.klon() elseif z:GetAttribute("Biest") or z:GetAttribute("RangZwei") then zuStaub(feld, z, zs) else beuge(feld, z, zs) end
				end
			end
		end
		if t >= M.saeule then gewichte(feld, t, dt) end
		if t >= M.ende and not unten then -- er steht wieder, das Gericht beginnt
			unten = true
			root.Anchored = false
			local p = Players:GetPlayerFromCharacter(m)
			if p then pcall(root.SetNetworkOwner, root, p) end
			s.frei, s.stunBis, s.iframesBis = 0, 0, jetzt() + 1
			setze(m, "")
			tempo(m, s)
			m:SetAttribute("GuAura", true)
		end
		local offen = 0
		for z, k in kniet do
			if k.feld ~= feld then continue end
			if not z.Parent then kniet[z] = nil continue end
			if k.s.token ~= k.token or k.s.hum.Health <= 0 then raeume(z) continue end
			if k.kampf then
				if k.ausgang == "frei" then reisstLos(k) elseif jetzt() >= k.bis then k.fertig = true k.kampf = false verdamme(k) end
			end
			offen += 1
		end
		if offen > 0 then ruhe = nil elseif unten then ruhe = ruhe or t if t - ruhe > 5 then break end end
		if t > M.ende + I.gericht and unten then
			local kampf = false
			for _, k in kniet do if k.feld == feld and k.kampf then kampf = true end end
			if not kampf then break end
		end
		task.wait(0.08)
	end
	-- Ende: wer noch kniet, kommt unverurteilt frei
	felder[m] = nil
	for z in feld.verstossen do z:SetAttribute("GuBefreit", nil) end
	for z in feld.beschwert do if z.Parent and kaempfer[z] then leicht(z, kaempfer[z]) end end
	for z, k in kniet do
		if k.feld == feld then
			raeume(z)
			if z.Parent and k.s.token == k.token and k.s.hum.Health > 0 then loslassen(z, k.s) end
		end
	end
	if not m.Parent then return end
	m:SetAttribute("GuAura", nil)
	m:SetAttribute("GuidanceBis", nil)
	FX:FireAllClients("GuEnde", feld.ort, feld.blick, m)
	if root.Parent and not unten and not s.finisht then root.Anchored = false end
	if not unten and gilt() then s.frei, s.stunBis = 0, 0 setze(m, "") tempo(m, s) end
end
function API.guidance(m, s, t, frei) -- frei = ohne Prüfung (Tests)
	local root = m:FindFirstChild("HumanoidRootPart")
	if not root or felder[m] or kniet[m] then return end
	if not frei then
		if not API.blutKann(m, s, t, 5, "Guidance") then return end
		local bereit = m:GetAttribute("GuidanceBereit") or 0
		if t < bereit then API.blutMeldung(m, `Guidance in {math.ceil(bereit - t)} s wieder bereit`) return end
		if s.fluch < I.kosten then API.blutMeldung(m, "Zu wenig Cursed Energy") return end
	end
	local boden = API.bodenY(root.Position)
	if root.Position.Y - boden > hoch(m, s) + 2.5 then API.blutMeldung(m, "Dafür brauchst du festen Boden") return end
	local strahl = RaycastParams.new()
	strahl.FilterType, strahl.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, game:GetService("CollectionService"):GetTagged("Kaempfer")
	if workspace:Raycast(root.Position, V3(0, Posen.HOCH + 8, 0), strahl) then API.blutMeldung(m, "Dafür brauchst du freien Himmel") return end
	s.fluch = math.max(0, s.fluch - I.kosten)
	m:SetAttribute("Fluch", s.fluch)
	m:SetAttribute("GuidanceBereit", t + I.pause)
	m:SetAttribute("Verstaerkt", false)
	s.token += 1
	s.blockt, s.halten, s.willSprint, s.blutetBis = false, false, false, nil
	if s.parkour then s.parkour = nil m:SetAttribute("Parkour", "") end
	s.frei, s.stunBis, s.iframesBis = math.huge, math.huge, math.huge
	root.Anchored = true
	s.hum:UnequipTools()
	local blick = flach(root.CFrame.LookVector)
	local ort = V3(root.Position.X, boden, root.Position.Z)
	root.CFrame = CFrame.lookAt(ort + V3(0, hoch(m, s), 0), ort + V3(0, hoch(m, s), 0) + blick)
	setze(m, "GuMeile")
	tempo(m, s)
	local feld = { m = m, s = s, token = s.token, ort = ort, blick = blick, start = jetzt(), spieler = Players:GetPlayerFromCharacter(m), beschwert = {}, dauer = {}, verbrannt = {}, verstossen = {} }
	felder[m] = feld
	FX:FireAllClients("GuMeile", ort, blick, m, zufall:NextInteger(1, 1e6))
	task.spawn(ablauf, feld)
end

-- Lohn der Urteile: das Leben kehrt zurück
task.spawn(function()
	while true do
		local dt = task.wait(0.25)
		local t = jetzt()
		for m, s in kaempfer do
			local bis = m:GetAttribute("GerichtBis")
			if not bis then continue end
			if t >= bis or s.tot or s.hum.Health <= 0 then m:SetAttribute("GerichtBis", nil) m:SetAttribute("Gerichtet", nil) continue end
			if not s.ko then s.hum.Health = math.min(s.hum.MaxHealth, s.hum.Health + s.hum.MaxHealth * I.heilung * dt) end
		end
	end
end)
-- Pfeile und Speere verlieren im Licht ihre Kraft: gibt die Bremse an diesem Ort zurück (0..1) und wem sie dient
function API.guBremse(ort, werfer)
	for m, feld in felder do
		if m == werfer or jetzt() - feld.start < M.saeule then continue end
		local d = ((ort - feld.ort) * FLACH).Magnitude
		if d < I.weite then return math.clamp(1.2 - d / I.weite, 0.2, 1), m end
	end
	return 0
end
