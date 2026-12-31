-- Alle Balancing-Werte an einem Ort
return {
	-- Flüche im Kuromori (zweite Mission): Grad 4 feige, greifen einzeln aus den Büschen an; Grad 3 stark
	WaldFluch = {
		Vier = { leben = 70, tempo = 15, flucht = 18, biss = 9, kratzer = 7, xp = 35 },
		Drei = { leben = 240, tempo = 12.5, kralle = 14, doppel = 19, sprung = 18, schrei = 22, schreiPause = 14, xp = 100 },
		Irrlicht = { leben = 260, tempo = 10.5, schwung = 15, schlag = 21, hinterhalt = 18, licht = 11, lichtRadius = 4.8, erlischtPause = 9, lichtPause = 11, xp = 110 },
		fressen = 4.5, exorzXP = 50,
	},
	Mission2 = { szene = 23.4, fluecheAb = 16.6, gold = 45, xp = 200 },
	MusikZweifel = "rbxassetid://9046506025", -- Imminent Closure (APM)
	MusikAufstehen = "rbxassetid://9044559513", -- In Commemoration of a Fallen Lover, nur Streicher (APM)
	MusikLautstaerke = 0.7,
	GehTempo = 12, -- normales Gehen der Spieler
	KampfTempo = 16, -- Grundwert für Bewegung beim Blocken (45 %) und Zuschlagen (60 %)
	SprintTempo = 27,
	SprintVerbrauch = 15, -- Ausdauer pro Sekunde
	Regeneration = 24,
	Kosten = { Leicht = 6, Schwer = 18, Ausweichen = 16 },
	-- Offizielle Roblox-Läufe: 913376220 = Mocap, 656118852 = Ninja, 657564596 = Ritter
	SprintAnimation = "rbxassetid://913376220",
	SprintAbspieltempo = 1.35,
	SprintVorlage = 11, -- zusätzliche Neigung nach vorn (Grad)
	ExekutionsSchwelle = 0.1, -- Anteil des Maximallebens
	MesserReichweite = 7.5,
	MusikClash = "rbxassetid://9039722792", -- Plausible Deniability (APM)
	FluchAbfluss = 7, -- Cursed Energy pro Sekunde, solange aufgeladen
	FluchProTreffer = 6,
	FluchRegeneration = 6,
	FluchSchadensFaktor = 1.6,
	ClashDauer = 6,
	ClashProDruck = 3.6,
	Enthauptung = true, -- false = nur Kehlschnitt ohne abgetrennten Kopf
	SkillHintergrund = "rbxassetid://137892104901715",
	BlutungProSekunde = 1.5, -- nach Messertreffern, 3 Sekunden lang (0 = aus)
	SoundStich = "rbxassetid://9119229297", -- Pro Sound Effects
	SoundReissen = "rbxassetid://9113834018", -- Bild-ID für den Skilltree
	Blut = true, -- false = Funken statt Blut (jeder Spieler stellt das für sich in den Einstellungen um)
	BlutTechnik = true, -- Blood Manipulation bleibt auch dann sichtbar, wenn ein Spieler das Blut ausschaltet; false = lila statt rot
	Wackeln = 1, -- Kamerawackeln im Kampf, 0 = aus (Einstellungen)
	-- Fluchkatana: Preis beim Fluchschmied; Blitzschnitt (R): Ausdauer, eigener Lebensanteil, Pause in Sekunden, Reichweite in Studs, Schaden an Spielern (Anteil)
	Katana = { preis = 350, ausdauer = 70, leben = 0.1, pause = 25, weite = 42, spieler = 0.3, fluch = 0.45, rangZwei = 0.12, stun = 1.6, neben = 10, breite = 6 },
	Angriffe = {
		KL1 = { dauer = 0.82, treffer = 0.231, kette = 0.39, schaden = 13, haltung = 16, reichweite = 8.6 },
		KL2 = { dauer = 0.78, treffer = 0.218, kette = 0.38, schaden = 13, haltung = 16, reichweite = 8.6 },
		KL3 = { dauer = 0.88, treffer = 0.286, kette = 0.47, schaden = 15, haltung = 20, reichweite = 9.6 },
		KL4 = { dauer = 1.22, treffer = 0.435, kette = 0.7, schaden = 22, haltung = 32, wucht = true, reichweite = 9.4 },
		-- treffer = Zeitpunkt des Einschlags, kette = ab hier geht der nächste Schlag oder das Ausweichen, dauer = gesamte Aktion (Sekunden); passend zu KampfPosen
		ML1 = { dauer = 0.74, treffer = 0.25, kette = 0.42, schaden = 10, haltung = 14 },
		ML2 = { dauer = 0.72, treffer = 0.22, kette = 0.4, schaden = 10, haltung = 14 },
		ML3 = { dauer = 0.9, treffer = 0.36, kette = 0.56, schaden = 12, haltung = 18 },
		ML4 = { dauer = 1.15, treffer = 0.46, kette = 0.85, schaden = 16, haltung = 28, wucht = true },
		MSchwer = { dauer = 1.3, treffer = 0.6, kette = 0.98, schaden = 26, haltung = 65, wucht = true },
		SL1 = { dauer = 0.78, treffer = 0.28, kette = 0.46, schaden = 14, haltung = 15, reichweite = 9.5 },
		SL2 = { dauer = 0.82, treffer = 0.3, kette = 0.5, schaden = 14, haltung = 16, reichweite = 9.5 },
		SL3 = { dauer = 1.0, treffer = 0.42, kette = 0.64, schaden = 17, haltung = 20, reichweite = 9.5 },
		SL4 = { dauer = 1.3, treffer = 0.54, kette = 0.96, schaden = 23, haltung = 30, wucht = true, reichweite = 10 },
		SSchwer = { dauer = 1.25, treffer = 0.6, kette = 1.05, schaden = 36, haltung = 65, wucht = true, reichweite = 9.5 },
		L1 = { dauer = 0.58, treffer = 0.19, kette = 0.32, schaden = 7, haltung = 14 },
		L2 = { dauer = 0.62, treffer = 0.22, kette = 0.36, schaden = 9, haltung = 17 },
		L3 = { dauer = 0.72, treffer = 0.28, kette = 0.44, schaden = 11, haltung = 22 },
		L4 = { dauer = 1.0, treffer = 0.42, kette = 0.74, schaden = 15, haltung = 30, wucht = true },
		LB1 = { dauer = 0.85, treffer = 0.3, kette = 0.52, schaden = 10, haltung = 16 }, -- LB = Schläge auf einen Liegenden
		LB2 = { dauer = 0.85, treffer = 0.32, kette = 0.54, schaden = 10, haltung = 16 },
		Schwer = { dauer = 1.25, treffer = 0.68, kette = 1.0, schaden = 24, haltung = 65, wucht = true },
	},
	Reichweite = 6.5,
	-- Wer am Boden liegt, stirbt nach so vielen Schlägen (nur von Spielern, nie an Spielern); schutz = Sekunden nach dem Fall, in denen kein Schlag zählt
	AmBoden = { schlaege = 3, schutz = 0.7 },
	-- Spezialangriff des Speers (R): überladen, der nächste Treffer schleudert den Gegner weg
	Ueberladung = { kosten = 30, laden = 0.95, dauer = 8, weite = 40, weiteGeladen = 52 }, -- Cursed Energy, Sekunden, Flugweite in Studs (3,6 Studs = 1 m)
	Zerstueckeln = true, -- false = beim Aufprall an der Wand bleibt der Körper ganz
	-- Was an der Wand zerspringt: Gewicht = wie oft, tod = Anteil der Fälle, die daran sterben (zusammen etwa 80 %), der Rest geht K.O.
	Wandaufprall = { { teil = "Kopf", gewicht = 25, tod = 1 }, { teil = "Rumpf", gewicht = 20, tod = 1 }, { teil = "Bein", gewicht = 30, tod = 0.7 }, { teil = "Arm", gewicht = 25, tod = 0.56 } },
	WandSchadenFluch = 60, -- der lila Fluch verliert stattdessen so viel Leben
	-- Fluchtechniken (Taste B)
	Schuppen = { leben = 0.09, abfluss = 9, schutz = 0.6, schaden = 1.2 }, -- Red Dragon Scale: Anteil Leben beim Einsetzen, Cursed Energy pro Sekunde, erlittener Schaden, eigener Schaden
	Schatten = { abfluss = 4, proTreffer = 5, verzug = 0.42 }, -- Damage Duplication: Cursed Energy pro Sekunde und pro Schattentreffer
	-- Blood Manipulation im Skilltree: Knoten 2, 3 und der Meilenstein 5
	BlutPreis = { [2] = 5, [3] = 2, [4] = 4, [5] = 10 }, -- Skillpunkte für Blutabsorption, Blutassoziation, Blutkrallen und Blutmeer
	Absorption = { heilung = 0.6, weite = 8 }, -- Anteil des Maximallebens, Abstand zum Gegner
	Assoziation = { leben = 0.1, dauer = 30, schaden = 1.35 }, -- eigenes Leben als Preis, Sekunden bis das Blut trocknet, Schaden der Waffe
	-- Blutkrallen (Taste L): Hände aus Blut halten den Gegner fest
	Blutkrallen = { kosten = 30, pause = 14, reichweite = 42, dauer = 4, saugt = 20 }, -- Cursed Energy, Sekunden, Studs, Sekunden festgehalten, so viel Leben wandert vom Gegner zum Anwender
	-- Cloning Technique im Skilltree: Knoten 2, 3 und der Meilenstein 5
	KlonPreis = { [2] = 5, [3] = 6, [5] = 10 }, -- Skillpunkte für Illusion, Dunkelheit und Verzweiflung
	Dunkelheit = { -- Taste N: Gegner verzweifeln, NPCs werden von ihrem eigenen Schatten getötet
		kosten = 50, pause = 60, -- Cursed Energy, Sekunden bis zum nächsten Mal
		weite = 36, hoehe = 14, -- Umkreis in Studs (10 Meter), so weit darf jemand höher oder tiefer stehen
		welle = 45, -- so schnell breitet sich die Dunkelheit aus (Studs pro Sekunde)
		dauer = 10, -- so viele Sekunden lang sind Spieler verunsichert
		zucken = { 1.6, 2.8 }, ruck = 0.35, -- alle paar Sekunden verliert der Spieler so lange die Kontrolle
		opfer = 8, -- so viele NPCs trifft es höchstens auf einmal, die nächsten zuerst
	},
	Illusion = { kosten = 35, pause = 25, dauer = 6, klone = 5, radius = 5.6 }, -- Taste X
	Verzweiflung = { -- Meilenstein, Taste J
		kosten = 60, pause = 90, -- Cursed Energy, Sekunden bis zum nächsten Mal
		dauer = 30, leben = 50, schaden = 1.1, -- so lange lebt der Schatten, zusätzliches Leben, Schaden
		erschoepft = 20, rest = 0.1, -- danach so viele Sekunden lang höchstens dieser Anteil Leben
		weite = 40, wurf = 24, -- Umkreis der Verwüstung und der Druckwelle in Studs
	},
	-- Twisted im Skilltree: Knoten 2 und der Meilenstein 5
	TwistedPreis = { [2] = 5, [5] = 10 }, -- Skillpunkte für Insight und Imperfection
	Design = { kosten = 25, pause = 6, reichweite = 45, npc = 0.25, spieler = 0.1, stun = 1.5, wartet = 0.55 }, -- Taste B: Cursed Energy, Sekunden, Studs, Anteil des Maximallebens (NPCs und Flüche, Spieler), Sekunden benommen, Sekunden bis zur Explosion
	Insight = { kosten = 15, abfluss = 4, mensch = 2, fluch = 3, pause = 4 }, -- Taste X: Cursed Energy beim Einsetzen und pro Sekunde, Schaden der Fäuste gegen Menschen und Flüche
	Imperfection = { -- Meilenstein, Taste J
		kosten = 60, pause = 90, -- Cursed Energy, Sekunden bis zum nächsten Mal
		weite = 54, hoehe = 14, -- Umkreis in Studs, das sind 15 Meter; so weit darf jemand höher oder tiefer stehen
		welle = 50, -- so schnell breitet sich das Beben aus (Studs pro Sekunde)
		zeit = 9, griffe = 5, fehler = 0.7, -- Befreiungskampf: Sekunden, so viele Hände muss man abschütteln, ein Fehlgriff kostet so viele Sekunden
	},
	RangZwei = { dauer = 40, leben = 420, tempo = 17, schaden = 16, schwer = 26, weite = 30, explosion = 38, warnung = 4 }, -- Fluch aus den Resten: Sekunden, Leben, Tempo, Schaden, Umkreis und Schaden der Explosion, so viele Sekunden vorher wird er instabil
	GuidancePreis = { [5] = 10 }, -- Skillpunkte für den Meilenstein
	Guidance = { -- Meilenstein, Taste J
		kosten = 60, pause = 120, -- Cursed Energy, Sekunden bis zum nächsten Mal
		weite = 54, hinaus = 54, hoehe = 16, aussen = 135, -- Umkreis des Gerichts in Studs (15 Meter), so weit fliegt über den Rand hinaus, wer sich losreißt (15 Meter), Höhenunterschied, ab hier hängen Gewichte an jedem, der näher kommt
		welle = 90, wurf = 18, beugt = 2.4, -- Tempo der Welle, Umkreis des Stoßes, so viele Sekunden hält man im Umkreis stand
		boss = 0.35, -- Bosse werden nicht zu Staub, sie verlieren diesen Anteil Leben
		gericht = 75, nah = 10, -- Sekunden zum Richten, so nah muss man stehen
		lohn = 30, heilung = 0.03, schaden = 1.15, -- je Urteil: Sekunden, Anteil Leben pro Sekunde, Schaden
		segen = 60, segenLeben = 1.5, segenEnergie = 1.1, -- unschuldig: Sekunden, Leben, Wiederherstellung der Cursed Energy
		zeit = 9, ketten = 5, fehler = 0.7, restLeben = 0.2, ohneEnergie = 30, -- schuldig gesprochene Spieler: Minigame, danach Anteil Leben und Sekunden ohne Cursed Energy
	},
	-- Finstere Hütte und dunkler Tempel
	Tempel = { preis = 1000, vialPreis = 300, ritual = 46 }, -- Gold für die Flucheinladung, Gold für ein weiteres Cursed Vial, Länge der Ritualszene in Sekunden
	WeltMusik = 0.2, -- Lautstärke der Hintergrundmusik (0 = aus)
	-- Blutmeer (Meilenstein, Taste J)
	Blutmeer = {
		weite = 54, -- Umkreis in Studs, das sind 15 Meter
		hoehe = 14, -- so weit darf jemand höher oder tiefer stehen
		kosten = 60, pause = 60, -- Cursed Energy, Sekunden bis zum nächsten Mal
		welle = 60, -- so schnell breitet sich das Blut aus (Studs pro Sekunde)
		faengt = 2.5, -- so lange nach dem Schlag wird auch erfasst, wer erst hineinläuft
		luft = 10, -- Sekunden, bis ein Gefangener ertrinkt
		fesseln = 4, tasten = 4, -- so viele Fesseln, so viele Tasten je Fessel
		fehler = 0.6, -- ein falscher Druck kostet so viele Sekunden Luft
		zug = 0.07, zugMax = 2.5, -- der Anwender zieht mit der Leertaste: Luft je Druck, höchstens insgesamt
		ertrinktUnter = 0.4, -- wer weniger Leben hat (Anteil), ertrinkt; sonst K.O.
		schwach = { faktor = 0.9, dauer = 30 }, -- wer sich befreit, macht 10 % weniger Schaden
		langsam = { minus = 1, dauer = 20 }, -- und ist um 1 langsamer
		-- Chance, dass sich NPCs selbst befreien (bei vollem Leben)
		chance = { Buerger = 0.12, Wache = 0.4, Fluch = 0.35, sonst = 0.3 },
	},
	-- Erste Mission
	MissionGold = 40,
	MissionXP = 150, -- am Ende der Mission, egal welcher Weg
	MissionRuf = 30, -- Ruf in Kurohana für den Verrat an Genzo
	SichtWeite = 30, -- so weit sehen Kurodas Wachen, geduckt nur etwa halb so weit
	-- Parkour: einmalige Kosten und Verbrauch pro Sekunde
	Parkour = { Slide = 12, Vault = 8, Klettern = 14, Hochklettern = 22, Wandhoch = 14, Wandsprung = 10, WandlaufL = 6, WandlaufR = 6, Messerrutschen = 8, Ducken = 0, Landung = 0 },
	ParkourAbfluss = { WandlaufL = 14, WandlaufR = 14, Messerrutschen = 9, Ducken = 3 },
	DuckTempo = 8,
	SoundKratzen = "rbxassetid://9116817495", -- Pro Sound Effects
	SoundKlinge = "rbxassetid://9116653976",
	ParadeFenster = 0.25,
	ParadeSperre = 0.45, -- gegen Block-Spam
	ParadeStun = 1.3,
	AusweichDauer = 0.4,
	AusweichSchutz = 0.3,
	AusweichCooldown = 0.6,
	GuardBreakStun = 1.8,
	-- Städte und Ruf (Ruf geht von -100 bis 100, 0 ist neutral)
	Staedte = { { id = "Kurohana", name = "Kurohana", text = "Handelsstadt der schwarzen Blüte" },
	{ id = "Tenkyo", name = "Tenkyō", text = "Hauptstadt mit dem Königspalast" },
	{ id = "Shiomi", name = "Shiomi", text = "Hafenstadt am Ostmeer" },
	{ id = "Takigawa", name = "Takigawa", text = "Stadt am großen Wasserfall" },
	{ id = "Yukimine", name = "Yukimine", text = "Schneedorf mit heißen Quellen" },
	{ id = "Momijidani", name = "Momijidani", text = "Tempelstadt im Tal der roten Ahorne" } },
	WachenTempo = 1.25, -- Schläge der Wachen dauern so viel länger als die der Spieler (1 = gleich schnell)
	WachenPause = { 0.7, 1.7 }, -- Sekunden, die eine Wache nach einer Kombo lauert
	WachenAbstand = 0.6, -- so lange wartet eine Wache, nachdem eine andere dasselbe Ziel angegriffen hat
	RufSchlecht = -50, -- ab hier lassen dich die Wachen nicht mehr in die Stadt
	RufTreffer = { Buerger = -3, Wache = -6 },
	RufTod = { Buerger = -25, Wache = -35 },
	XPTod = { Buerger = 15, Wache = 35 },
	Galgen = true, -- false = statt der Hinrichtung wirst du nur aus der Stadt geworfen
	MaxLevel = 50,
	XPFuer = function(level) return 100 + (level - 1) * 50 end,
	FluchXP = 100,
	FluchLeben = 220,
	FluchatemTempo = 1.3, -- Laufgeschwindigkeit im Fluchatem
	FluchatemPlus = 3, -- kommt im Fluchatem noch oben drauf (Studs pro Sekunde)
	FluchatemFaktor = 0.5, -- Anteil der Ausdauerkosten, der als Cursed Energy abgezogen wird
	FluchatemAbfluss = 3, -- Grundverbrauch pro Sekunde
	FluchAmBoden = 12, -- Sekunden für den Finisher
	ExorzXP = 50, -- Bonus für Exorzismus
	XPBild = "rbxthumb://type=Asset&id=129059309960099&w=150&h=150",
}
