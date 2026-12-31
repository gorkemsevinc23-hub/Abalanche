-- Wie bewaffnete NPCs kaempfen: umkreisen, Kombos, Parieren, Blocken, Ausweichen, Gegenschlag, Fehler bestrafen
local Cfg = require(game:GetService("ReplicatedStorage").KampfConfig)
local zufall = Random.new()
local FLACH = Vector3.new(1, 0, 1)
local KI = {}
local function dreher(m, root)
	local a = root:FindFirstChild("KampfBlick")
	if not a then
		a = Instance.new("AlignOrientation")
		local at = Instance.new("Attachment")
		a.Name, a.Mode, a.Attachment0, a.Responsiveness, a.MaxTorque, a.Enabled = "KampfBlick", Enum.OrientationAlignmentMode.OneAttachment, at, 26, 1e6, false
		at.Name, at.Parent, a.Parent = "KampfBlickPunkt", root, root
	end
	return a
end
function KI.los(m) -- Blick wieder freigeben
	local root, hum = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChildOfClass("Humanoid")
	local a = root and root:FindFirstChild("KampfBlick")
	if a and a.Enabled then a.Enabled = false if hum then hum.AutoRotate = true end end
end
---------------------------------------------------------------- Regie: gegen einen Spieler wirkt die ganze Gruppe gefährlich, heimlich trifft aber immer nur einer
-- runden[Figur] = { mit = { [NPC] = Eintrag }, naechster = wer als Nächster angreift, bis = frühester nächster Treffer }
local Players = game:GetService("Players")
local runden = setmetatable({}, { __mode = "k" })
KI.runden = runden
local RUFE = { "Haaa!", "Jetzt!", "Stirb!", "Hinter dir!", "Uoooh!" }
local DROHT = { "Na komm schon!", "Umzingelt ihn!", "Er gehört mir!", "Lasst ihn nicht durch!", "Drauf!" }
local function rufe(API, m, liste, o)
	if (o.geschick or 1) < 0.5 or not API.stadt or not API.stadt.sage then return end -- Tote und einfache Bürger rufen nicht
	task.spawn(API.stadt.sage, m, liste[zufall:NextInteger(1, #liste)], 1.1)
end
local function schritte(root) -- hastige Schritte, die man hinter sich hört
	local s = Instance.new("Sound")
	s.Name, s.SoundId, s.Volume, s.PlaybackSpeed, s.RollOffMinDistance, s.RollOffMaxDistance = "Anlauf", "rbxasset://sounds/action_footsteps_plastic.mp3", 1.4, 1.7, 8, 60
	s.Parent = root
	s:Play()
	game:GetService("Debris"):AddItem(s, 0.9)
end
local function regie(c, zr, m, s, z, root, dist, t, o)
	local r = runden[c]
	if not r then r = { mit = {}, bis = 0, wahlAb = 0, takt = 0, serie = 0, serieT = 0, folge = 0, ort = zr.Position, steht = t, finteAb = t + 1 } runden[c] = r end
	local e = r.mit[m]
	if not e then e = { zuletzt = t - zufall:NextNumber(0, 3) } r.mit[m] = e end
	e.t, e.s, e.root, e.dist, e.o = t, s, root, dist, o
	if t - r.takt < 0.08 then return r, e end
	r.takt = t
	local n = 0
	for w, a in r.mit do if t - a.t > 0.5 or not w.Parent or a.s.ko then r.mit[w] = nil elseif a.dist < 20 then n += 1 end end
	r.n = math.max(1, n)
	local hum = c:FindFirstChildOfClass("Humanoid")
	local leben = hum and hum.Health or 0
	r.anteil = hum and leben / math.max(1, hum.MaxHealth) or 1
	if leben < (r.leben or leben) - 2.5 then
		r.serie, r.serieT = t - r.serieT < 1.7 and r.serie + 1 or 1, t
		if r.serie >= 3 and r.n > 1 then r.serie, r.stopp, r.bis, r.wahlAb = 0, t, math.max(r.bis, t + 1.6), t + 0.9 end -- genug eingesteckt: alle lassen kurz Luft
	end
	r.leben = leben
	if (zr.Position - r.ort).Magnitude > 7 then r.ort, r.steht = zr.Position, t end
	if r.naechster and (not r.mit[r.naechster] or t > r.wahlBis) then
		if r.mit[r.naechster] then r.mit[r.naechster].zuletzt = t end
		r.naechster = nil
	end
	if not r.naechster and t >= r.wahlAb then
		local bester, wert, hinten = nil, -99, false
		local blick = zr.CFrame.LookVector * FLACH
		for w, a in r.mit do
			if a.dist > 22 or r.dran == w and r.n > 1 and t < r.bis then continue end
			local d = (a.root.Position - zr.Position) * FLACH
			local h = r.n > 1 and d.Magnitude > 0.1 and blick.Magnitude > 0.1 and blick.Unit:Dot(d.Unit) < -0.25
			local x = math.min(6, t - a.zuletzt) - a.dist * 0.15 + zufall:NextNumber(0, 2) + (not h and 3 or t - r.steht > 3.5 and 3 or -2) -- in den Rücken vor allem dem, der stehen bleibt
			if x > wert then bester, wert, hinten = w, x, h end
		end
		if bester then
			local a = r.mit[bester]
			r.naechster, r.wahlBis, r.frueh = bester, t + 2.8, 0
			if hinten then
				r.frueh = t + 0.6 -- erst hören, dann kommt der Schlag
				rufe(o.API, bester, RUFE, a.o)
				schritte(a.root)
			end
		end
	end
	return r, e
end
-- eine Kombo anmelden: danach ist eine kleine Lücke, ab und zu eine große
local function buche(r, m, hiebe, finale, tempo, t)
	local letzter = t + (0.28 + (hiebe - 1) * 0.55 + (finale and 0.4 or 0)) * tempo
	r.folge += 1
	local luecke = zufall:NextNumber(0.55, 0.95)
	if r.folge >= 3 then r.folge, luecke = 0, zufall:NextNumber(1.4, 2) end
	luecke *= r.anteil < 0.35 and 1.5 or r.anteil > 0.75 and 0.8 or 1
	r.dran, r.naechster, r.start = m, nil, t
	r.bis = letzter + (r.n > 1 and luecke or 0)
	r.wahlAb = r.anteil < 0.35 and letzter + 0.2 or letzter - 0.5 -- der Nächste stürmt schon los, während der Erste noch schlägt
	if r.mit[m] then r.mit[m].zuletzt = letzter end
end
local function abstand(r, m, root) -- weg von Kameraden, damit niemand ineinander steht
	local weg = Vector3.zero
	for w, a in r.mit do
		if w == m then continue end
		local d = (root.Position - a.root.Position) * FLACH
		if d.Magnitude < 0.3 then d = Vector3.new(zufall:NextNumber(-1, 1), 0, zufall:NextNumber(-1, 1)) end
		if d.Magnitude < 5.5 then weg += d.Unit * (5.5 - math.min(5.5, d.Magnitude)) end
	end
	return weg.Magnitude > 7 and weg.Unit * 7 or weg
end
-- o: API, tempo(zahl), gehe(ort), darf() (darf jetzt zuschlagen), pause {von, bis}, geschick, schwer, plaetze (wie viele zugleich angreifen)
local function ab(s) return s.kette and s.kettenFrei == s.frei and s.kette or s.frei end
function KI.schritt(m, s, z, root, zr, dist, rang, t, o)
	local API, c = o.API, zr.Parent
	local flach = Vector3.new(zr.Position.X, root.Position.Y, zr.Position.Z)
	local a = m:GetAttribute("Aktion") or ""
	local tempo = m:GetAttribute("SchlagTempo") or 1
	z.naechster, z.rest = z.naechster or t + 0.7, z.rest or 0
	-- zum Gegner schauen; kurz vor dem Treffer ist die Richtung entschieden, dann kann man vorbei
	local eigen = Cfg.Angriffe[a]
	local fest = eigen and t - (m:GetAttribute("AktionStart") or 0) > (eigen.treffer - 0.13) * tempo or a:sub(1, 8) == "Ausweich"
	local r, e = regie(c, zr, m, s, z, root, dist, t, o)
	local echt = Players:GetPlayerFromCharacter(c) ~= nil -- gegen Wolf und andere NPCs gilt weiter die einfache Reihenfolge
	local weg = abstand(r, m, root)
	local her = (root.Position - flach) * FLACH
	her = her.Magnitude > 0.1 and her.Unit or Vector3.xAxis
	local ran = flach + her * 4 + weg * 0.7 -- Platz direkt am Gegner, auf der eigenen Seite
	if z.schief and t >= s.frei then z.schief = nil end
	if dist < 15 then
		local d = dreher(m, root)
		s.hum.AutoRotate, d.Enabled = false, true
		if not fest and (flach - root.Position).Magnitude > 0.5 then d.CFrame = CFrame.lookAt(root.Position, flach).Rotation * CFrame.Angles(0, z.schief or 0, 0) end
	else
		KI.los(m)
		z.rest = 0
		o.tempo(20)
		o.gehe(dist < 32 and zr.Position + weg or zr.Position)
		return
	end
	-- auf Angriffe des Gegners reagieren
	local angriff, seit = Cfg.Angriffe[c:GetAttribute("Aktion") or ""], c:GetAttribute("AktionStart")
	if angriff and seit ~= z.reagiert and dist < 11 then
		z.reagiert = seit
		local frei = t >= ab(s) - 0.05
		local w = zufall:NextNumber() / (o.geschick or 1)
		if frei and w < 0.13 then -- Parade im letzten Moment, danach sofort zurueck
			z.rest = 0
			task.delay(math.max(0, angriff.treffer - 0.13), function()
				if s.ko or not m.Parent then return end
				s.blockEnde = -9
				API.handle(m, "BlockStart")
				task.delay(0.32, API.handle, m, "BlockEnde")
			end)
			z.naechster = t + angriff.treffer + 0.35
		elseif frei and w < 0.42 then
			z.rest = 0
			API.handle(m, "BlockStart")
			z.haelt = (z.haelt or 0) + 1
			local nr = z.haelt
			task.delay(angriff.dauer + zufall:NextNumber(0, 0.25), function() if z.haelt == nr then API.handle(m, "BlockEnde") end end)
			z.naechster = t + angriff.dauer + zufall:NextNumber(0.1, 0.8)
		elseif frei and w < 0.6 then
			z.rest = 0
			local wo = ({ "L", "R", "B", "B" })[zufall:NextInteger(1, 4)]
			task.delay(math.max(0, angriff.treffer - 0.2), API.handle, m, "Ausweichen", wo)
			z.naechster = t + angriff.treffer + zufall:NextNumber(0.25, 0.6)
			z.sprungAb = 0
		end
	end
	local wehrlos = c:GetAttribute("Aktion") == "Pariert" or c:GetAttribute("Aktion") == "Stun"
	if wehrlos and z.rest == 0 and (echt and r.naechster == m or not echt and rang <= 2) then z.naechster = math.min(z.naechster, t) end
	-- laufende Kombo
	if z.rest > 0 then
		if echt and r.stopp and r.dran == m and r.stopp > r.start then z.rest = 0 z.naechster = t + 0.8 -- der Spieler hat genug abbekommen
		elseif dist > 9 then z.rest = 0 z.naechster = t + zufall:NextNumber(0.4, 0.9)
		elseif t >= ab(s) - 0.03 and t >= s.stunBis then
			z.rest -= 1
			API.handle(m, z.rest == 0 and z.finale and "Schwer" or "Leicht")
			if z.rest == 0 then z.naechster = t + (z.finale and 1.2 or 0.8) + zufall:NextNumber(o.pause[1], o.pause[2]) z.seite = nil end
		end
		s.hum:MoveTo(dist > 4.6 and ran or root.Position)
		return
	end
	if t < s.frei then return end
	local gewaehlt, darf = rang <= (o.plaetze or 2), o.darf
	if echt then
		gewaehlt = r.naechster == m
		if gewaehlt and r.n > 1 then z.naechster = math.min(z.naechster, t + 0.25) end
		darf = function() return t + 0.28 * tempo >= r.bis and t >= (r.frueh or 0) end
	end
	if gewaehlt and t >= z.naechster and not s.blockt then
		-- Sprung in den Kampf aus der Entfernung
		if dist > 7 and dist < 9.6 and t > (z.sprungAb or 0) and darf() then
			z.sprungAb = t + zufall:NextNumber(3, 6)
			z.naechster = t + 1.4 + zufall:NextNumber(o.pause[1], o.pause[2])
			if o.belege then o.belege(t + 1.2 * tempo) end
			if echt then buche(r, m, 1, true, tempo, t) end
			API.handle(m, "Schwer")
			return
		elseif dist < 6.3 and darf() then
			if wehrlos then z.rest, z.finale = zufall:NextInteger(1, 2), true
			else z.rest, z.finale = (o.kombos or { 1, 2, 2, 3, 3, 4 })[zufall:NextInteger(1, 6)], zufall:NextNumber() < (o.schwer or 0.22) end
			if echt and r.n > 1 then z.rest = math.min(z.rest, r.anteil < 0.35 and 2 or 3) end
			if echt then buche(r, m, z.rest, z.finale, tempo, t) end
			if o.belege then o.belege(t + (z.rest * 0.6 + (z.finale and 0.8 or 0.3)) * tempo) end -- so lange greift kein zweiter an
			z.rest -= 1
			API.handle(m, z.rest == 0 and z.finale and "Schwer" or "Leicht")
			if z.rest == 0 then z.naechster = t + 1 + zufall:NextNumber(o.pause[1], o.pause[2]) z.seite = nil end
			return
		end
		o.tempo(dist > 9 and 17 or 13)
		s.hum:MoveTo(echt and dist < 5.2 and root.Position + weg * 0.4 or ran)
		return
	end
	-- Täuschungen: vorzucken, knapp vorbeischlagen, brüllen. Sieht nach Angriff aus, macht keinen Schaden
	if echt and r.n > 1 and not gewaehlt and not s.blockt and t >= r.finteAb and dist > 7 and dist < 13 then
		r.finteAb = t + zufall:NextNumber(0.45, 1.1) * (r.n > 2 and 1 or 1.8)
		local w = zufall:NextNumber()
		if w < 0.45 and dist > 9.2 then
			z.schief = (zufall:NextNumber() < 0.5 and 1 or -1) * zufall:NextNumber(0.35, 0.55)
			local vorher = s.token
			API.handle(m, "Leicht")
			if s.token ~= vorher then s.finte = s.token return end -- KampfServer.einschlag lässt diesen Hieb ins Leere gehen
			z.schief = nil
		elseif w < 0.85 then z.vor = t + zufall:NextNumber(0.3, 0.5)
		else rufe(API, m, DROHT, o) end
	end
	if z.vor then
		if t < z.vor and dist > 6.4 then
			o.tempo(18)
			s.hum:MoveTo(flach + her * 6 + weg * 0.5)
			return
		end
		z.vor = nil
	end
	-- lauern: seitlich umkreisen, Abstand halten, ab und zu die Richtung wechseln
	if not z.seite or t > (z.seiteBis or 0) then z.seite, z.seiteBis = zufall:NextNumber() < 0.5 and 1 or -1, t + zufall:NextNumber(0.9, 2.2) end
	local radius = rang > (o.plaetze or 2) and 10.5 or 7.6
	if echt and r.n > 1 then
		if gewaehlt then radius = 7 else
			if not z.weite or t > (z.weiteBis or 0) then z.weite, z.weiteBis = zufall:NextNumber(9.3, 11.8), t + zufall:NextNumber(0.8, 1.8) end
			radius = z.weite
		end
	end
	-- wer zu dicht neben einem Kameraden steht, geht zur freien Seite: so bildet sich ein Kreis
	local eng, seite = math.min(1.2, math.pi * 2 / math.max(1, r.n) * 0.8), z.seite
	for w, a in r.mit do
		if w == m or a.dist > 16 then continue end
		local d = (a.root.Position - flach) * FLACH
		if d.Magnitude < 0.3 then continue end
		local winkel = math.atan2(her:Cross(d.Unit).Y, her:Dot(d.Unit))
		if math.abs(winkel) < eng then eng, seite = math.abs(winkel), winkel > 0 and -1 or 1 end
	end
	if seite ~= z.seite then z.seite, z.seiteBis = seite, t + 0.6 end
	o.tempo(math.abs(dist - radius) > 3 and 13 or 7.5 + (echt and r.n > 1 and 2 or 0))
	s.hum:MoveTo(flach + CFrame.Angles(0, 0.55 * z.seite, 0):VectorToWorldSpace(her) * radius + weg)
end
return KI
