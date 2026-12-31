-- Posen und Zeiten der Fluchtechnik Guidance. Bild und Kamera: GuidanceClient, Regeln: GuidanceServer
local rad, sin, noise, clamp = math.rad, math.sin, math.noise, math.clamp
local P = {}
local C = {}
P.clips = C

-- riss = Himmel spaltet sich, saeule = Licht trifft ihn, bindet = Ketten schlagen um ihn, zug = er wird auseinandergezogen, bruch = Ketten brechen (Einsatz der Band)
-- wink = die kleine Geste, bei der alle auf die Knie fallen
local Z = {
	Meile = { riss = 1.1, saeule = 2.6, knie = 2.85, ketten = 6.85, bindet = 7.35, zug = { 8.2, 9.4, 10.6, 11.7 }, stille = 12.4, griffR = 13.5, griffL = 14.05, satz = 15.3, chor = 16.9, bruch = 19.1, steigt = 19.9, zenit = 23.37, wink = 24.43, sturz = 27.1, landung = 27.64, ende = 30.2 },
	Schuldig = { faust = 0.95, ende = 2.1 }, -- der Richter schließt die Hand
	Unschuldig = { gibt = 0.8, ende = 1.9 },
	Verdammt = { ketten = 0.95, sinkt = 2.0, zu = 3.5, ende = 4.2 }, -- der Verurteilte
	Gesegnet = { ende = 2.0 },
	-- losgerissen: das Licht schleudert ihn hinaus (los = Abflug, auf = Aufschlag, roll = Rolle zu Ende, steht = ausgerutscht)
	Befreit = { los = 0.55, auf = 1.7, roll = 2.25, steht = 3.15, ende = 4.7, hoch = 13, dreh = 450 },
	Prall = { los = 0.16, auf = 0.95, roll = 1.42, steht = 2.05, ende = 3, hoch = 5.5, dreh = 90 }, -- er drückt gegen die Kraft, und sie wirft ihn zurück
}
Z.Kniet = { knieR = 0.78, knieL = 1.18, haende = 1.5, nochmal = 2.66 } -- wann der Boden getroffen wird
P.zeiten = Z
local M = Z.Meile
P.HOCH = 58 -- so weit steigt er

-- Höhe über dem Boden zum Zeitpunkt t der Szene (auch Kamera und Effekte rechnen damit)
function P.hoehe(t)
	if t < M.bruch + 0.25 or t >= M.landung then return 0 end
	if t < M.steigt then local x = (t - M.bruch - 0.25) / (M.steigt - M.bruch - 0.25) return 1.6 * x * x * (3 - 2 * x) end
	if t < M.zenit then
		local x = (t - M.steigt) / (M.zenit - M.steigt)
		local e = 1 - (1 - x) ^ 2.6 -- schießt los und wird oben langsam
		local an = clamp(x * 5, 0, 1)
		return 1.6 + (P.HOCH - 1.6) * e * an
	end
	if t < M.sturz then return P.HOCH + sin((t - M.zenit) * 1.7) * 0.5 end
	local x = (t - M.sturz) / (M.landung - M.sturz)
	return P.HOCH * (1 - x * x)
end
-- eine langsame Drehung im Aufstieg
function P.drehung(t)
	if t < M.steigt or t >= M.sturz then return 0 end
	local x = clamp((t - M.steigt) / (M.zenit - M.steigt), 0, 1)
	return rad(360) * (1 - (1 - x) ^ 2.2)
end

-- Flug eines Verstoßenen: Anteil der Strecke, Höhe, Überschlag nach hinten in Grad
function P.wurf(z, t)
	if t <= z.los then return 0, 0, 0 end
	if t < z.auf then local x = (t - z.los) / (z.auf - z.los) return 0.64 * x, z.hoch * 4 * x * (1 - x) - 2.2 * x * x, z.dreh * x end
	if t < z.roll then local x = (t - z.auf) / (z.roll - z.auf) return 0.64 + 0.22 * x, -2.2 * (1 - x) ^ 2 + 4.4 * x * (1 - x), z.dreh + 270 * x * x * (3 - 2 * x) end
	local x = clamp((t - z.roll) / (z.steht - z.roll), 0, 1)
	return 0.86 + 0.14 * (1 - (1 - x) ^ 2), 0, 0
end

local function p(t, werte, hart) return { t, werte, hart } end
-- Beine: kniend (beide Knie), v = Neigung der Hüfte
local function knie(v, rest) rest.RH, rest.RK, rest.RA, rest.LH, rest.LK, rest.LA = { v, 0, 11 }, { -98 }, { 42 }, { v - 3, 0, -13 }, { -98 }, { 42 } return rest end
local function haengt(h, k, breit, rest) rest.RH, rest.RK, rest.RA, rest.LH, rest.LK, rest.LA = { h, 0, breit }, { -k }, { -26 }, { h - 6, 0, -breit * 0.8 }, { -k * 1.5 }, { -30 } return rest end

C.GuMeile = {
	p(0.5, { Root = { 2, 0, 0, 0, -0.05 }, W = { 6 }, N = { 22 }, RS = { 4, 0, 14 }, RE = { 16 }, HG = { 0 }, LS = { 4, 0, -14 }, LE = { 16 }, RH = { 2, 0, 7 }, RK = { -8 }, RA = { 6 }, LH = { 6, 0, -7 }, LK = { -10 }, LA = { 6 } }),
	p(1.5, { Root = { 5, 4, 0, 0, -0.1, 0.1 }, W = { 12, 4 }, N = { 34, 4 }, RS = { 62, 10, 34 }, RE = { 88 }, HG = { 0 }, LS = { -8, 0, -24 }, LE = { 28 }, RH = { -2, 0, 8 }, RK = { -14 }, RA = { 12 }, LH = { 14, 0, -9 }, LK = { -20 }, LA = { 8 } }), -- die Hand vor dem Licht
	p(2.5, { Root = { 7, 0, 0, 0, -0.12, 0.15 }, W = { 15 }, N = { 40 }, RS = { 96, 18, 30 }, RE = { 96 }, HG = { 0 }, LS = { -12, 0, -30 }, LE = { 30 }, RH = { -6, 0, 9 }, RK = { -16 }, RA = { 16 }, LH = { 16, 0, -10 }, LK = { -26 }, LA = { 12 } }),
	p(2.68, { Root = { -20, 0, 3, 0, -0.42, -0.1 }, W = { -34 }, N = { -34 }, RS = { -26, 0, 48 }, RE = { 30 }, HG = { 0 }, LS = { -30, 0, -44 }, LE = { 26 }, RH = { 34, 0, 12 }, RK = { -62 }, RA = { 26 }, LH = { 30, 0, -12 }, LK = { -58 }, LA = { 26 } }, true),
	p(2.88, knie(26, { Root = { -26, 0, 0, 0, -0.9, -0.1 }, W = { -42 }, N = { -40 }, RS = { 66, 12, 10 }, RE = { 12 }, HG = { 0 }, LS = { 58, -14, -12 }, LE = { 18 } }), true),
	p(3.5, knie(44, { Root = { -44, 0, 2, 0, -0.88, -0.1 }, W = { -28 }, N = { -12 }, RS = { 56, 16, 6 }, RE = { 26 }, HG = { 0 }, LS = { 60, -20, -4 }, LE = { 20 } })),
	p(4.6, knie(38, { Root = { -38, 3, -2, 0, -0.88, -0.1 }, W = { -30, 4 }, N = { -26, -6, 5 }, RS = { 50, 16, 6 }, RE = { 40 }, HG = { 0 }, LS = { 58, -18, -6 }, LE = { 30 } })),
	p(5.6, knie(14, { Root = { -14, 0, 2, 0, -0.85 }, W = { -20 }, N = { -8, 0, -4 }, RS = { 24, 10, 6 }, RE = { 46 }, HG = { 0 }, LS = { 70, -36, 10 }, LE = { 112 } })), -- die Hand am Herz
	p(6.6, knie(-2, { Root = { 2, 0, 0, 0, -0.83 }, W = { 4 }, N = { 30 }, RS = { 12, 0, 26 }, RE = { 34 }, HG = { 0 }, LS = { 30, -14, -16 }, LE = { 70 } })), -- der Blick ins Licht
	p(7.2, knie(-2, { Root = { 2, 0, 0, 0, -0.83 }, W = { 6 }, N = { 34 }, RS = { 14, 0, 30 }, RE = { 30 }, HG = { 0 }, LS = { 16, 0, -28 }, LE = { 36 } })),
	p(7.38, knie(-10, { Root = { 12, 0, 5, 0, -0.7, 0.1 }, W = { 24 }, N = { 44, 0, 8 }, RS = { -6, 0, 82 }, RE = { 0 }, HG = { 0 }, LS = { -2, 0, -78 }, LE = { 4 } }), true),
	p(7.95, knie(12, { Root = { -10, 0, -3, 0, -0.72 }, W = { -26 }, N = { -34, 0, -6 }, RS = { 10, 0, 66 }, RE = { 10 }, HG = { 0 }, LS = { 12, 0, -70 }, LE = { 8 } })),
	p(8.2, haengt(0, 60, 12, { Root = { 8, 0, 7, 0.1, -0.2 }, W = { 20, 6 }, N = { 40, 12 }, RS = { -4, 0, 96 }, RE = { 0 }, HG = { 0 }, LS = { 2, 0, -86 }, LE = { 0 } }), true),
	p(9.1, haengt(14, 54, 10, { Root = { -8, 0, -3, 0, -0.05 }, W = { -18 }, N = { -30, -8 }, RS = { 6, 0, 86 }, RE = { 6 }, HG = { 0 }, LS = { 8, 0, -88 }, LE = { 6 } })),
	p(9.4, haengt(-4, 34, 16, { Root = { 10, 0, -8, -0.1, 0.45 }, W = { 24, -8 }, N = { 46, -14 }, RS = { -6, 0, 94 }, RE = { 0 }, HG = { 0 }, LS = { -6, 0, -104 }, LE = { 0 } }), true),
	p(10.3, haengt(8, 30, 14, { Root = { -4, 0, 2, 0, 0.55 }, W = { -14 }, N = { -34, 10 }, RS = { 6, 0, 96 }, RE = { 4 }, HG = { 0 }, LS = { 6, 0, -96 }, LE = { 4 } })),
	p(10.6, haengt(-8, 16, 24, { Root = { 13, 0, 5, 0, 1.0 }, W = { 28, 4 }, N = { 50, 6 }, RS = { -10, 0, 108 }, RE = { 0 }, HG = { 0 }, LS = { -8, 0, -106 }, LE = { 0 } }), true),
	p(11.4, haengt(2, 14, 24, { Root = { 2, 0, -2, 0, 1.1 }, W = { -4 }, N = { 6, -16 }, RS = { 2, 0, 104 }, RE = { 2 }, HG = { 0 }, LS = { 2, 0, -104 }, LE = { 2 } })),
	p(11.7, haengt(-12, 4, 34, { Root = { 17, 0, 0, 0, 1.5 }, W = { 34 }, N = { 56 }, RS = { -14, 0, 118 }, RE = { 0 }, HG = { 0 }, LS = { -14, 0, -118 }, LE = { 0 } }), true),
	p(12.38, haengt(-12, 4, 35, { Root = { 18, 0, 2, 0, 1.55 }, W = { 36 }, N = { 58, 4 }, RS = { -15, 0, 119 }, RE = { 0 }, HG = { 0 }, LS = { -15, 0, -119 }, LE = { 0 } })),
	-- Stille: der Kopf sinkt, nichts tut mehr weh
	p(12.95, haengt(0, 14, 20, { Root = { 2, 0, 0, 0, 1.4 }, W = { 2 }, N = { -30 }, RS = { 0, 0, 104 }, RE = { 4 }, HG = { 0 }, LS = { 0, 0, -104 }, LE = { 4 } })),
	p(13.5, haengt(3, 14, 14, { Root = { 0, 0, 0, 0, 0.95 }, W = { -2 }, N = { -34 }, RS = { 10, 0, 96 }, RE = { 26 }, HG = { -24 }, LS = { 2, 0, -100 }, LE = { 6 } })), -- die rechte Hand schließt sich
	p(14.05, haengt(6, 14, 11, { Root = { -1, 0, 0, 0, 0.45 }, W = { -4 }, N = { -34 }, RS = { 18, 0, 84 }, RE = { 44 }, HG = { -30 }, LS = { 12, 0, -92 }, LE = { 30 } })),
	p(14.75, { Root = { -2, 0, 0, 0, -0.14 }, W = { -6 }, N = { -30 }, RS = { 32, 0, 66 }, RE = { 72 }, HG = { -30 }, LS = { 32, 0, -66 }, LE = { 72 }, RH = { 2, 0, 14 }, RK = { -14 }, RA = { 10 }, LH = { 12, 0, -14 }, LK = { -20 }, LA = { 6 } }), -- die Füße finden den Boden
	p(15.4, { Root = { -2, 0, 0, 0, -0.12 }, W = { -5 }, N = { -24, 5 }, RS = { 36, 0, 58 }, RE = { 84 }, HG = { -30 }, LS = { 36, 0, -58 }, LE = { 84 }, RH = { 2, 0, 14 }, RK = { -13 }, RA = { 10 }, LH = { 12, 0, -14 }, LK = { -19 }, LA = { 6 } }),
	p(16.9, { Root = { -1, 0, 0, 0, -0.12 }, W = { -3 }, N = { -20, 3 }, RS = { 36, 0, 57 }, RE = { 86 }, HG = { -30 }, LS = { 36, 0, -57 }, LE = { 86 }, RH = { 2, 0, 14 }, RK = { -13 }, RA = { 10 }, LH = { 12, 0, -14 }, LK = { -19 }, LA = { 6 } }),
	p(18.2, { Root = { -6, 0, 0, 0, -0.26 }, W = { -12 }, N = { -14 }, RS = { 46, 0, 46 }, RE = { 100 }, HG = { -34 }, LS = { 46, 0, -46 }, LE = { 100 }, RH = { 12, 0, 15 }, RK = { -34 }, RA = { 20 }, LH = { 22, 0, -15 }, LK = { -40 }, LA = { 16 } }),
	p(19.0, { Root = { -12, 0, 0, 0, -0.44 }, W = { -24 }, N = { -24 }, RS = { 60, 0, 30 }, RE = { 118 }, HG = { -36 }, LS = { 60, 0, -30 }, LE = { 118 }, RH = { 26, 0, 16 }, RK = { -56 }, RA = { 28 }, LH = { 34, 0, -16 }, LK = { -60 }, LA = { 24 } }),
	p(19.16, { Root = { 10, 0, 0, 0, 0.05 }, W = { 24 }, N = { 34 }, RS = { -22, 0, 84 }, RE = { 6 }, HG = { 0 }, LS = { -22, 0, -84 }, LE = { 6 }, RH = { -6, 0, 13 }, RK = { -8 }, RA = { 6 }, LH = { 4, 0, -13 }, LK = { -10 }, LA = { 6 } }, true),
	p(19.7, { Root = { 6, 0, 0, 0, 0.1 }, W = { 16 }, N = { 26 }, RS = { -20, 0, 62 }, RE = { 14 }, HG = { 0 }, LS = { -20, 0, -62 }, LE = { 14 }, RH = { -8, 0, 7 }, RK = { -14 }, RA = { -24 }, LH = { 8, 0, -7 }, LK = { -24 }, LA = { -28 } }),
	p(20.3, { Root = { 4, 0, 0, 0, 0.1 }, W = { 10 }, N = { 32 }, RS = { -26, 0, 22 }, RE = { 8 }, HG = { 0 }, LS = { -26, 0, -22 }, LE = { 8 }, RH = { -6, 0, 4 }, RK = { -10 }, RA = { -36 }, LH = { 14, 0, -4 }, LK = { -34 }, LA = { -36 } }, true),
	p(22, { Root = { 3, 0, 0, 0, 0.1 }, W = { 8 }, N = { 20 }, RS = { -22, 0, 26 }, RE = { 12 }, HG = { 0 }, LS = { -22, 0, -26 }, LE = { 12 }, RH = { -4, 0, 4 }, RK = { -8 }, RA = { -36 }, LH = { 16, 0, -4 }, LK = { -38 }, LA = { -36 } }),
	p(23.4, { Root = { 0, 0, 0, 0, 0.1 }, W = { 2 }, N = { -16 }, RS = { -8, 0, 20 }, RE = { 14 }, HG = { 0 }, LS = { -8, 0, -20 }, LE = { 14 }, RH = { -2, 0, 4 }, RK = { -6 }, RA = { -34 }, LH = { 12, 0, -4 }, LK = { -28 }, LA = { -34 } }),
	p(24.15, { Root = { 0, -6, 0, 0, 0.1 }, W = { 0, -6 }, N = { -20, 6 }, RS = { 48, 0, 16 }, RE = { 34 }, HG = { 28 }, LS = { -8, 0, -18 }, LE = { 16 }, RH = { -2, 0, 4 }, RK = { -6 }, RA = { -34 }, LH = { 12, 0, -4 }, LK = { -28 }, LA = { -34 } }), -- er hebt nur die Hand
	p(24.45, { Root = { 0, -4, 0, 0, 0.1 }, W = { 0, -4 }, N = { -24, 4 }, RS = { 40, 0, 16 }, RE = { 26 }, HG = { -46 }, LS = { -8, 0, -18 }, LE = { 16 }, RH = { -2, 0, 4 }, RK = { -6 }, RA = { -34 }, LH = { 12, 0, -4 }, LK = { -28 }, LA = { -34 } }, true),
	p(26.4, { Root = { 0, -3, 0, 0, 0.1 }, W = { 0, -3 }, N = { -24, 3 }, RS = { 36, 0, 16 }, RE = { 24 }, HG = { -40 }, LS = { -8, 0, -18 }, LE = { 16 }, RH = { -2, 0, 4 }, RK = { -6 }, RA = { -34 }, LH = { 12, 0, -4 }, LK = { -28 }, LA = { -34 } }),
	p(27.1, { Root = { -14, 0, 0, 0, 0.1 }, W = { -14 }, N = { -26 }, RS = { -34, 0, 24 }, RE = { 26 }, HG = { 0 }, LS = { -34, 0, -24 }, LE = { 26 }, RH = { 52, 0, 8 }, RK = { -84 }, RA = { -20 }, LH = { 18, 0, -6 }, LK = { -70 }, LA = { -30 } }),
	p(27.56, { Root = { -10, 0, 0, 0, 0 }, W = { -6 }, N = { -10 }, RS = { -10, 0, 74 }, RE = { 14 }, HG = { 0 }, LS = { -10, 0, -74 }, LE = { 14 }, RH = { 36, 0, 10 }, RK = { -40 }, RA = { 6 }, LH = { 4, 0, -8 }, LK = { -30 }, LA = { -20 } }),
	p(27.71, { Root = { -30, 0, 0, 0, -1.02, -0.2 }, W = { -30 }, N = { -26 }, RS = { 58, 26, 0 }, RE = { 10 }, HG = { 0 }, LS = { -44, 0, -40 }, LE = { 22 }, RH = { 36, 0, 16 }, RK = { -116 }, RA = { 40 }, LH = { 104, 0, -14 }, LK = { -100 }, LA = { 24 } }, true),
	p(28.54, { Root = { -26, 0, 0, 0, -0.98, -0.2 }, W = { -26 }, N = { -30 }, RS = { 56, 26, 0 }, RE = { 14 }, HG = { 0 }, LS = { -36, 0, -34 }, LE = { 24 }, RH = { 32, 0, 16 }, RK = { -112 }, RA = { 40 }, LH = { 100, 0, -14 }, LK = { -98 }, LA = { 24 } }),
	p(29.24, { Root = { -14, 0, 0, 0, -0.42, -0.1 }, W = { -14 }, N = { 6 }, RS = { 14, 0, 18 }, RE = { 24 }, HG = { 0 }, LS = { -14, 0, -22 }, LE = { 22 }, RH = { 10, 0, 12 }, RK = { -60 }, RA = { 34 }, LH = { 50, 0, -10 }, LK = { -62 }, LA = { 14 } }),
	p(30.05, { Root = { 0, 0, 0, 0, -0.04 }, W = { 2 }, N = { 4 }, RS = { 2, 0, 12 }, RE = { 14 }, HG = { 0 }, LS = { 2, 0, -12 }, LE = { 14 }, RH = { 0, 0, 7 }, RK = { -6 }, RA = { 4 }, LH = { 5, 0, -7 }, LK = { -9 }, LA = { 4 } }),
}

---------------------------------------------------------------- Alle anderen
-- etwas drückt sie auf die Knie; der Kopf bleibt unten
C.GuKniet = {
	-- das Gewicht trifft den Nacken
	p(0.1, { Root = { -10, 0, 5, 0, -0.3 }, W = { -34 }, N = { -44 }, RS = { -20, 0, 52 }, RE = { 20 }, HG = { 0 }, LS = { -26, 0, -48 }, LE = { 24 }, RH = { 26, 0, 14 }, RK = { -50 }, RA = { 24 }, LH = { 22, 0, -14 }, LK = { -46 }, LA = { 24 } }, true),
	-- er stemmt sich dagegen, die Arme halten den Himmel, die Beine zittern
	p(0.42, { Root = { 6, 0, -3, 0, -0.32 }, W = { 8, 5 }, N = { 26 }, RS = { 150, 0, 34 }, RE = { 62 }, HG = { 40 }, LS = { 146, 0, -36 }, LE = { 66 }, RH = { 24, 0, 20 }, RK = { -56 }, RA = { 30 }, LH = { 30, 0, -20 }, LK = { -60 }, LA = { 28 } }),
	p(0.66, { Root = { -4, 6, 6, 0, -0.52 }, W = { -14, 8 }, N = { -10, 0, 8 }, RS = { 128, 0, 40 }, RE = { 92 }, HG = { 40 }, LS = { 120, 0, -44 }, LE = { 98 }, RH = { 34, 0, 18 }, RK = { -84 }, RA = { 36 }, LH = { 50, 0, -18 }, LK = { -78 }, LA = { 26 } }),
	-- das rechte Knie schlägt auf
	p(0.78, { Root = { -16, 8, 9, 0.1, -1.0 }, W = { -26, 6 }, N = { -30, 0, 6 }, RS = { 20, 0, 40 }, RE = { 30 }, HG = { 0 }, LS = { 66, -8, -10 }, LE = { 42 }, RH = { 12, 0, 12 }, RK = { -104 }, RA = { 40 }, LH = { 88, 0, -14 }, LK = { -88 }, LA = { 12 } }, true),
	p(1.06, { Root = { -8, 6, 5, 0, -0.94 }, W = { -14, 6 }, N = { 4, 0, 5 }, RS = { 26, 0, 26 }, RE = { 44 }, HG = { 0 }, LS = { 62, -8, -10 }, LE = { 48 }, RH = { 8, 0, 12 }, RK = { -100 }, RA = { 40 }, LH = { 84, 0, -14 }, LK = { -86 }, LA = { 12 } }),
	-- das linke auch
	p(1.18, knie(8, { Root = { -8, 0, -6, 0, -0.96 }, W = { -34 }, N = { -44 }, RS = { -14, 0, 46 }, RE = { 14 }, HG = { 0 }, LS = { -18, 0, -50 }, LE = { 12 } }), true),
	-- die Hände schlagen auf den Boden
	p(1.5, knie(46, { Root = { -48, 0, 0, 0, -0.92, -0.1 }, W = { -30 }, N = { -20 }, RS = { 74, 10, 14 }, RE = { 6 }, HG = { 0 }, LS = { 74, -10, -14 }, LE = { 6 } }), true),
	p(1.75, knie(48, { Root = { -50, 0, 2, 0, -0.9, -0.1 }, W = { -34 }, N = { -40 }, RS = { 78, 10, 20 }, RE = { 40 }, HG = { 0 }, LS = { 76, -10, -20 }, LE = { 44 } })),
	-- noch einmal will er hoch, der Kopf wird wieder hinuntergedrückt
	p(2.5, knie(30, { Root = { -32, 0, 3, 0, -0.87 }, W = { -16 }, N = { 34, 0, 4 }, RS = { 58, 10, 10 }, RE = { 10 }, HG = { 0 }, LS = { 60, -10, -10 }, LE = { 14 } })),
	p(2.66, knie(38, { Root = { -40, 0, -2, 0, -0.9 }, W = { -34 }, N = { -46 }, RS = { 66, 10, 14 }, RE = { 26 }, HG = { 0 }, LS = { 66, -10, -14 }, LE = { 28 } }), true),
	-- dann kniet er aufrecht, die Arme hängen, der Kopf ist gesenkt
	p(3.9, knie(2, { Root = { -3, 0, 0, 0, -0.86 }, W = { -10 }, N = { -34 }, RS = { -6, 0, 12 }, RE = { 10 }, HG = { 0 }, LS = { -6, 0, -12 }, LE = { 12 } })),
}
-- der Verurteilte: Ketten reißen ihm die Arme weg, der Boden öffnet sich, er versinkt
C.GuVerdammt = {
	p(0.5, knie(4, { Root = { -4, 0, 0, 0, -0.85 }, W = { -8 }, N = { 16 }, RS = { 40, 0, 20 }, RE = { 70 }, HG = { 0 }, LS = { 38, 0, -20 }, LE = { 74 } })),
	p(0.95, knie(0, { Root = { 0, 0, 0, 0, -0.84 }, W = { 4 }, N = { -30, 20 }, RS = { 66, 0, 30 }, RE = { 84 }, HG = { 0 }, LS = { 60, 0, -30 }, LE = { 88 } })),
	p(1.1, knie(-10, { Root = { 12, 0, 4, 0, -0.8 }, W = { 26 }, N = { 42 }, RS = { -30, 0, 60 }, RE = { 0 }, HG = { 0 }, LS = { -30, 0, -60 }, LE = { 0 } }), true),
	p(1.6, knie(6, { Root = { -6, 0, -5, 0, -0.9 }, W = { -22, 12 }, N = { -44, 10 }, RS = { -20, 0, 44 }, RE = { 20 }, HG = { 0 }, LS = { -24, 0, -48 }, LE = { 16 } })),
	p(2.05, { Root = { 6, 0, 3, 0, -1.2 }, W = { 14 }, N = { 34 }, RS = { 60, 0, 40 }, RE = { 24 }, HG = { 0 }, LS = { 20, 0, -50 }, LE = { 10 }, RH = { 0, 0, 8 }, RK = { -60 }, RA = { 0 }, LH = { -6, 0, -8 }, LK = { -70 }, LA = { 0 } }, true),
	p(2.6, { Root = { 0, 14, -4, 0, -1.2 }, W = { 6, 14 }, N = { 40, -10 }, RS = { 158, 0, 22 }, RE = { 18 }, HG = { 0 }, LS = { 128, 0, -34 }, LE = { 30 }, RH = { 6, 0, 8 }, RK = { -30 }, RA = { -20 }, LH = { -4, 0, -8 }, LK = { -44 }, LA = { -20 } }),
	p(3.5, { Root = { 6, 24, 0, 0, -1.2 }, W = { 12, 6 }, N = { 48 }, RS = { 176, 0, 8 }, RE = { 0 }, HG = { 0 }, LS = { 164, 0, -14 }, LE = { 14 }, RH = { 2, 0, 5 }, RK = { -16 }, RA = { -24 }, LH = { -2, 0, -5 }, LK = { -26 }, LA = { -24 } }),
}
C.GuGesegnet = {
	p(0.7, knie(4, { Root = { -4, 0, 0, 0, -0.84 }, W = { -10 }, N = { -6 }, RS = { 46, 0, 12 }, RE = { 62 }, HG = { 0 }, LS = { 46, 0, -12 }, LE = { 62 } })), -- er sieht auf seine Hände
	p(1.3, { Root = { -10, 0, 0, 0, -0.5 }, W = { -12 }, N = { 10 }, RS = { 30, 0, 14 }, RE = { 50 }, HG = { 0 }, LS = { 30, 0, -14 }, LE = { 50 }, RH = { 10, 0, 10 }, RK = { -70 }, RA = { 34 }, LH = { 56, 0, -10 }, LK = { -72 }, LA = { 16 } }),
	p(1.95, { Root = { 0, 0, 0, 0, -0.05 }, W = { 4 }, N = { 12 }, RS = { 6, 0, 12 }, RE = { 18 }, HG = { 0 }, LS = { 6, 0, -12 }, LE = { 18 }, RH = { 0, 0, 6 }, RK = { -6 }, RA = { 4 }, LH = { 4, 0, -6 }, LK = { -8 }, LA = { 4 } }),
}
local function geworfen(z)
	return
		p(z.los + 0.1, { Root = { -8 }, W = { -34 }, N = { -26 }, RS = { 84, 0, 16 }, RE = { 14 }, HG = { 0 }, LS = { 76, 0, -20 }, LE = { 18 }, RH = { 62, 0, 10 }, RK = { -26 }, RA = { -20 }, LH = { 44, 0, -12 }, LK = { -34 }, LA = { -24 } }, true), -- der Stoß faltet ihn zusammen
		p(z.los + (z.auf - z.los) * 0.55, { Root = { 6, 12, 8 }, W = { 18, -10 }, N = { 26, 14 }, RS = { 128, 0, 52 }, RE = { 36 }, HG = { 0 }, LS = { 58, 0, -76 }, LE = { 22 }, RH = { 18, 0, 14 }, RK = { -58 }, RA = { -28 }, LH = { -18, 0, -14 }, LK = { -24 }, LA = { -30 } }), -- die Glieder schlackern
		p(z.auf, { Root = { 0, -6, 4 }, W = { 14 }, N = { -38 }, RS = { 48, 0, 74 }, RE = { 22 }, HG = { 0 }, LS = { 56, 0, -70 }, LE = { 34 }, RH = { 46, 0, 12 }, RK = { -46 }, RA = { -10 }, LH = { 64, 0, -14 }, LK = { -70 }, LA = { -10 } }, true), -- Aufschlag auf dem Rücken
		p(z.auf + (z.roll - z.auf) * 0.5, { Root = { 0 }, W = { -40 }, N = { -40 }, RS = { 70, 0, 20 }, RE = { 90 }, HG = { 0 }, LS = { 66, 0, -24 }, LE = { 84 }, RH = { 104, 0, 10 }, RK = { -112 }, RA = { 0 }, LH = { 98, 0, -12 }, LK = { -104 }, LA = { 0 } }), -- er zieht sich in die Rolle
		p(z.roll, { Root = { -40, 12, 0, 0, -0.98, -0.1 }, W = { -20, 10 }, N = { 40, -16 }, RS = { 76, 0, 22 }, RE = { 8 }, HG = { 0 }, LS = { -46, 0, -44 }, LE = { 26 }, RH = { 46, 0, 14 }, RK = { -100 }, RA = { 40 }, LH = { 122, 0, -18 }, LK = { -90 }, LA = { 10 } }, true), -- Knie und Hand fangen ihn, er rutscht
		p(z.steht, { Root = { -34, 8, 3, 0, -0.94, -0.1 }, W = { -26, 6 }, N = { 20, -8 }, RS = { 70, 0, 16 }, RE = { 14 }, HG = { 0 }, LS = { -20, 0, -30 }, LE = { 40 }, RH = { 42, 0, 12 }, RK = { -100 }, RA = { 40 }, LH = { 116, 0, -16 }, LK = { -90 }, LA = { 12 } }),
		p(z.steht + (z.ende - z.steht) * 0.4, { Root = { -36, 0, 0, 0, -0.95, -0.1 }, W = { -34 }, N = { -40 }, RS = { 74, 0, 12 }, RE = { 26 }, HG = { 0 }, LS = { 50, -20, 0 }, LE = { 84 }, RH = { 42, 0, 12 }, RK = { -100 }, RA = { 40 }, LH = { 118, 0, -16 }, LK = { -92 }, LA = { 12 } }), -- der Kopf sinkt, er ringt nach Luft
		p(z.ende - 0.1, { Root = { -14, 0, 3, 0, -0.3 }, W = { -24 }, N = { 8 }, RS = { 14, 0, 10 }, RE = { 26 }, HG = { 0 }, LS = { 46, -30, 6 }, LE = { 90 }, RH = { 18, 0, 10 }, RK = { -40 }, LH = { 32, 0, -10 }, LK = { -42 } })
end
C.GuBefreit = { -- er sprengt die letzten Ketten, dann erfasst ihn das Licht
	p(0.12, knie(-6, { Root = { -20, 0, 0, 0, -0.9 }, W = { -34 }, N = { -30 }, RS = { 50, 0, 10 }, RE = { 100 }, HG = { 0 }, LS = { 50, 0, -10 }, LE = { 100 } })),
	p(0.32, { Root = { 12, 0, 0, 0, -0.1 }, W = { 26 }, N = { 34 }, RS = { 70, 0, 86 }, RE = { 10 }, HG = { 0 }, LS = { 70, 0, -86 }, LE = { 10 }, RH = { 8, 0, 14 }, RK = { -22 }, LH = { 12, 0, -14 }, LK = { -26 } }, true),
	geworfen(Z.Befreit),
}
C.GuPrall = {
	p(0.08, { Root = { -30, 0, 0, 0, -0.3 }, W = { -10 }, N = { 20 }, RS = { 104, 20, 10 }, RE = { 60 }, HG = { 0 }, LS = { 96, -20, -10 }, LE = { 60 }, RH = { 60, 0, 6 }, RK = { -50 }, LH = { -6, 0, -8 }, LK = { -10 } }, true), -- einen Augenblick lang hält er dagegen
	geworfen(Z.Prall),
}
-- der Richter: Hand über dem Verurteilten, dann schließt sie sich, er dreht den Blick weg
C.GuSchuldig = {
	p(0.45, { Root = { 0, 10, 0, 0, -0.05 }, W = { 0, 10 }, N = { -14, -10 }, RS = { 94, 0, 6 }, RE = { 14 }, HG = { 40 }, LS = { -6, 0, -12 }, LE = { 18 }, RH = { -6, 0, 8 }, RK = { -8 }, LH = { 10, 0, -8 }, LK = { -12 } }),
	p(0.88, { Root = { 0, 12, 0, 0, -0.05 }, W = { 0, 12 }, N = { -16, -12 }, RS = { 98, 0, 6 }, RE = { 10 }, HG = { 44 }, LS = { -6, 0, -12 }, LE = { 18 }, RH = { -6, 0, 8 }, RK = { -8 }, LH = { 10, 0, -8 }, LK = { -12 } }),
	p(0.98, { Root = { -3, -6, 0, 0, -0.1 }, W = { -6, -10 }, N = { -14, 10 }, RS = { 58, 0, 10 }, RE = { 44 }, HG = { -30 }, LS = { -8, 0, -14 }, LE = { 20 }, RH = { -4, 0, 8 }, RK = { -14 }, LH = { 14, 0, -8 }, LK = { -18 } }, true),
	p(1.7, { Root = { 0, -4, 0, 0, -0.05 }, W = { 0, -8 }, N = { 4, 34 }, RS = { 40, 0, 10 }, RE = { 36 }, HG = { -20 }, LS = { -4, 0, -12 }, LE = { 16 }, RH = { -2, 0, 7 }, RK = { -8 }, LH = { 8, 0, -7 }, LK = { -10 } }),
	p(2.1, { Root = { 0, 0, 0, 0, -0.04 }, W = { 0 }, N = { 0, 10 }, RS = { 6, 0, 10 }, RE = { 16 }, HG = { 0 }, LS = { 0, 0, -10 }, LE = { 14 }, RH = { 0, 0, 6 }, RK = { -6 }, LH = { 4, 0, -6 }, LK = { -8 } }),
}
C.GuUnschuldig = {
	p(0.45, { Root = { -4, 6, 0, 0, -0.08 }, W = { -8, 6 }, N = { -18, -4 }, RS = { 62, 0, 6 }, RE = { 20 }, HG = { 20 }, LS = { -4, 0, -12 }, LE = { 18 }, RH = { -4, 0, 8 }, RK = { -12 }, LH = { 12, 0, -8 }, LK = { -16 } }),
	p(0.8, { Root = { -5, 8, 0, 0, -0.1 }, W = { -10, 8 }, N = { -20, -4 }, RS = { 58, 0, 4 }, RE = { 10 }, HG = { 30 }, LS = { -4, 0, -12 }, LE = { 18 }, RH = { -4, 0, 8 }, RK = { -14 }, LH = { 14, 0, -8 }, LK = { -20 } }),
	p(1.4, { Root = { 2, 0, 0, 0, -0.05 }, W = { 4 }, N = { 2 }, RS = { 96, 0, 14 }, RE = { 40 }, HG = { 40 }, LS = { 0, 0, -12 }, LE = { 16 }, RH = { 0, 0, 7 }, RK = { -6 }, LH = { 4, 0, -7 }, LK = { -8 } }),
	p(1.9, { Root = { 0, 0, 0, 0, -0.04 }, W = { 0 }, N = { 0 }, RS = { 6, 0, 10 }, RE = { 16 }, HG = { 0 }, LS = { 0, 0, -10 }, LE = { 14 }, RH = { 0, 0, 6 }, RK = { -6 }, LH = { 4, 0, -6 }, LK = { -8 } }),
}
for _, c in C do c.weich = true end
C.GuVerdammt.start, C.GuGesegnet.start = C.GuKniet[#C.GuKniet][2], C.GuKniet[#C.GuKniet][2]
C.GuBefreit.start = C.GuVerdammt[4][2]

local OBEN = { W = true, N = true, RS = true, LS = true, RE = true, LE = true, HG = true }
local function zittern(k, u, kraft)
	if k == "Root" then kraft *= 0.3 elseif not OBEN[k] then kraft *= 0.4 end
	return CFrame.Angles(noise(u * 24, #k * 1.7, k:byte(1)) * kraft, noise(u * 21, #k, 5) * kraft, noise(u * 23, 9, k:byte(1)) * kraft)
end
function C.GuMeile.nach(k, t, ziel)
	local u = os.clock()
	local kraft = t < 2.6 and 0.015 or t < 3.4 and 0.12 or t < 6.8 and 0.06 or t < 7.3 and 0.02 or t < M.stille and 0.07 + clamp((t - 7.4) / 5, 0, 1) * 0.12 or t < 16.9 and 0 or t < M.bruch and 0.02 + (t - 16.9) * 0.045 or t < M.bruch + 0.4 and 0.1 or 0
	if kraft > 0 then ziel *= zittern(k, u, kraft) end
	if k == "W" and (t > 12.6 and t < 17 or t > 28.5) then ziel *= CFrame.Angles(sin(u * 2.1) * 0.02, 0, 0) end
	if k == "Root" then
		local h = P.hoehe(t)
		if h ~= 0 then return CFrame.new(0, h, 0) * CFrame.Angles(0, P.drehung(t), 0) * ziel end
	elseif t > M.steigt and t < M.sturz and (k == "RS" or k == "LS" or k == "RK" or k == "LK") then
		ziel *= CFrame.Angles(sin(u * 1.6 + k:byte(1)) * 0.04, 0, 0)
	end
	return ziel
end
function C.GuKniet.nach(k, t, ziel)
	local u = os.clock()
	if k == "W" then ziel *= CFrame.Angles(sin(u * 2.6) * 0.035, 0, 0) end
	return ziel * zittern(k, u, t < 1.1 and 0.12 or t < 2.9 and 0.07 or 0.022)
end
function C.GuVerdammt.nach(k, t, ziel)
	local u = os.clock()
	if k == "Root" and t > Z.Verdammt.sinkt then
		local x = clamp((t - Z.Verdammt.sinkt) / (Z.Verdammt.zu - Z.Verdammt.sinkt), 0, 1.3)
		ziel = CFrame.new(0, -9 * x ^ 1.7 - 0.5 * math.max(0, sin(t * 9)) * x, 0) * ziel
	end
	return ziel * zittern(k, u, 0.14)
end
for name, z in { GuBefreit = Z.Befreit, GuPrall = Z.Prall } do
	C[name].nach = function(k, t, ziel)
		ziel *= zittern(k, os.clock(), t > z.steht and 0.05 or 0.025)
		if k ~= "Root" then return ziel end
		local _, h, w = P.wurf(z, t)
		if h == 0 and w == 0 then return ziel end
		return CFrame.new(0, h, 0) * CFrame.Angles(rad(w), 0, 0) * ziel
	end
end
return P
