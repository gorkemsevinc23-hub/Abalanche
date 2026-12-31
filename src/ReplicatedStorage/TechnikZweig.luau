-- Skilltree-Zweig der erlernten Fluchtechnik; erscheint erst, wenn Genzo sie dem Spieler beigebracht hat
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ich = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local Cfg = require(RS:WaitForChild("KampfConfig"))
-- kaufbare Knoten je Fluchtechnik
local KAUF = { Blut = {
	[2] = { zeichen = "吸", info = `Blutabsorption [X]: Sauge einem Gegner am Boden das Blut aus und heile dich um {Cfg.Absorption.heilung * 100} %` },
	[3] = { zeichen = "刃", info = `Blutassoziation [N]: Eigenes Blut auf der Waffe, {Cfg.Assoziation.dauer} Sekunden lang {math.floor(Cfg.Assoziation.schaden * 100 - 99.5)} % mehr Schaden. Kostet {Cfg.Assoziation.leben * 100} % Leben` },
	[4] = { zeichen = "爪", info = `Blutkrallen [L]: Bluthände halten einen Gegner {Cfg.Blutkrallen.dauer} Sekunden fest und saugen ihm {Cfg.Blutkrallen.saugt} Leben aus. Dieses Leben bekommst du` },
	[5] = { zeichen = "海", info = `Blutmeer [J]: Blut bricht {math.floor(Cfg.Blutmeer.weite / 3.6 + 0.5)} Meter weit aus dem Boden und zieht alle hinab` },
}, Klon = {
	[2] = { zeichen = "幻", info = `Illusion [X]: {Cfg.Illusion.klone} Ebenbilder tun {Cfg.Illusion.dauer} Sekunden lang genau das, was du tust. Sie machen keinen Schaden und verpuffen beim ersten Treffer` },
	[3] = { zeichen = "闇", info = `Dunkelheit [N]: {math.floor(Cfg.Dunkelheit.weite / 3.6 + 0.5)} Meter um dich herum verlieren alle den Mut. Spieler sehen {Cfg.Dunkelheit.dauer} Sekunden lang kaum noch etwas, andere Menschen tötet ihr eigener Schatten. Flüche spüren nichts` },
	[5] = { zeichen = "絶", info = `Verzweiflung [J]: Dein Schatten bricht aus dir heraus und kämpft {Cfg.Verzweiflung.dauer} Sekunden mit drei Tentakeln, {Cfg.Verzweiflung.leben} mehr Leben und {math.floor(Cfg.Verzweiflung.schaden * 100 - 99.5)} % mehr Schaden. Danach bist du {Cfg.Verzweiflung.erschoepft} Sekunden erschöpft` },
}, Twisted = {
	[2] = { zeichen = "悟", info = `Insight [X]: Du erkennst deinen Makel und formst einen neuen Arm aus Cursed Energy. Keine Waffen, dafür {Cfg.Insight.mensch}-facher Schaden an Menschen und {Cfg.Insight.fluch}-facher an Flüchen. Nochmal X beendet es` },
	[5] = { zeichen = "欠", info = `Imperfection [J]: Verformte Glieder brechen {math.floor(Cfg.Imperfection.weite / 3.6 + 0.5)} Meter weit aus dem Boden und zerreißen alle. Aus den Resten entsteht für {Cfg.RangZwei.dauer} Sekunden ein Rang-2-Fluch, der für dich kämpft` },
}, Guidance = {
	[5] = { zeichen = "裁", info = `Guidance [J]: Der Himmel spaltet sich. {math.floor(Cfg.Guidance.weite / 3.6 + 0.5)} Meter um dich fallen alle auf die Knie, Flüche werden zu Staub. Richte jeden mit E: Schuldige verschlingt der Abgrund, Unschuldige bekommen Kraft. Jedes Urteil heilt dich {Cfg.Guidance.lohn} Sekunden` },
} }
local VORHER = { Blut = { [2] = 1, [3] = 2, [4] = 3, [5] = 3 }, Klon = { [2] = 1, [3] = 2, [5] = 2 }, Twisted = { [2] = 1, [5] = 2 }, Guidance = { [5] = 1 } } -- was man vorher braucht
local TITEL = { Blut = { [2] = "BLUTABSORPTION", [3] = "BLUTASSOZIATION", [4] = "BLUTKRALLEN", [5] = "BLUTMEER" }, Klon = { [2] = "ILLUSION", [3] = "DUNKELHEIT", [5] = "VERZWEIFLUNG" }, Twisted = { [2] = "INSIGHT", [5] = "IMPERFECTION" }, Guidance = { [5] = "GUIDANCE" } }
local ZWEIG = {
	Blut = { name = "BLOOD MANIPULATION", farbe = Color3.fromRGB(220, 24, 40), zeichen = "血", info = "Red Dragon Scale [B]: Blut verhärtet sich zu Schuppen. Kostet 9 % Leben und laufend Cursed Energy" },
	Twisted = { name = "TWISTED", farbe = Color3.fromRGB(226, 70, 130), zeichen = "歪", info = `Design [B]: Ein zufälliges Glied des Gegners vor dir zerspringt. Es tötet nicht, kostet ihn aber {Cfg.Design.npc * 100} % Leben, Spieler {Cfg.Design.spieler * 100} %` },
	Guidance = { name = "GUIDANCE", farbe = Color3.fromRGB(255, 204, 92), zeichen = "裁", info = "Das Licht des Tempels lebt in dir. Es antwortet nur auf ein Urteil" },
	Klon = { name = "CLONING TECHNIQUE", farbe = Color3.fromRGB(150, 92, 255), zeichen = "影", info = "Damage Duplication [B]: Waffentreffer schlagen als Schattenhand noch einmal zu" },
}
return function(b)
	local gebaut
	local verbunden, knotenVon, vorhanden = {}, {}, {}
	local function baue()
		local art = ich:GetAttribute("FluchTechnik") or ""
		local z = ZWEIG[art]
		if gebaut == z then return end
		if gebaut then -- Technik gewechselt oder gelöscht: alten Zweig abbauen
			for _, v in verbunden do v:Disconnect() end
			for _, o in b.welt:GetChildren() do if not vorhanden[o] then o:Destroy() end end
			for i = #b.knoten, 1, -1 do if knotenVon[b.knoten[i]] then table.remove(b.knoten, i) end end
		end
		verbunden, knotenVon, vorhanden, gebaut = {}, {}, {}, z
		if not z then return end
		for _, o in b.welt:GetChildren() do vorhanden[o] = true end
		local VORHER, TITEL, PREIS = VORHER[art], TITEL[art], Cfg[art .. "Preis"]
		local vor = Vector2.new(math.cos(math.rad(-45)), math.sin(math.rad(-45)))
		local quer = Vector2.new(-vor.Y, vor.X)
		local punkte = { vor * 250, vor * 365 - quer * 34, vor * 455 + quer * 34, vor * 550 - quer * 30, vor * 670 }
		b.linie(vor * 85, punkte[1], z.farbe)
		for i = 1, 4 do b.linie(punkte[i], punkte[i + 1], z.farbe) end
		for i, p in punkte do
			local kauf = KAUF[art][i]
			local gross = i == 1 and 96 or i == 5 and 84 or kauf and 76 or 56
			local f, rand = b.kreis(b.welt, p, gross, z.farbe, i == 1 and 6 or 3, 0)
			local s = b.neu("UIScale", f, {})
			if i == 1 then
				f.BackgroundColor3 = z.farbe:Lerp(Color3.new(), 0.45)
				rand.Color = Color3.new(1, 1, 1)
			end
			local k = b.neu("TextButton", f, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = i == 1 and z.zeichen or i == 5 and "★" or "?", Font = Enum.Font.GothamBlack, TextSize = gross * 0.5, TextColor3 = i == 1 and Color3.new(1, 1, 1) or z.farbe:Lerp(Color3.new(1, 1, 1), 0.4) })
			local function besitzt(n) return n == 1 or ich:GetAttribute(art .. n) == true end
			local function info()
				if kauf then
					local preis = PREIS[i]
					local habe = ich:GetAttribute("SkillPunkte") or 0
					b.detail.Text = kauf.info .. "  •  " .. (besitzt(i) and "FREIGESCHALTET" or not besitzt(VORHER[i]) and `{preis} Skillpunkte, erst {TITEL[VORHER[i]] or "die vorige Fähigkeit"}` or habe < preis and `{preis} Skillpunkte nötig, du hast {habe}` or `Klicken: für {preis} Skillpunkte freischalten`)
					return
				end
				b.detail.Text = i == 1 and z.info or z.name .. (i == 5 and "  •  Ultimative Fähigkeit" or "  •  Fähigkeit " .. i) .. "  •  noch versiegelt"
			end
			k.MouseEnter:Connect(function() info() TweenService:Create(s, TweenInfo.new(0.18, Enum.EasingStyle.Back), { Scale = 1.25 }):Play() end)
			k.MouseLeave:Connect(function() TweenService:Create(s, TweenInfo.new(0.18), { Scale = 1 }):Play() end)
			k.Activated:Connect(function()
				info()
				if kauf and not besitzt(i) then RS:WaitForChild("SkillKauf"):FireServer(i, art) end
				local welle, wr = b.kreis(b.welt, p, gross, z.farbe, 4)
				TweenService:Create(welle, TweenInfo.new(0.5), { Size = UDim2.fromOffset(gross * 2.6, gross * 2.6) }):Play()
				TweenService:Create(wr, TweenInfo.new(0.5), { Transparency = 1 }):Play()
				Debris:AddItem(welle, 0.6)
				b.ton(workspace.CurrentCamera.CFrame.Position, "electronicpingshort.wav", i == 1 and 1.3 or 0.7)
			end)
			if kauf then
				-- Beschriftung neben dem Knoten: der zweite links, die anderen rechts
				local links = i == 2 or i == 4
				local seite = links and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
				local anker, platz = Vector2.new(links and 1 or 0, 0.5), function(y) return UDim2.new(links and 0 or 1, links and -12 or 12, 0.5, y) end
				b.neu("TextLabel", f, { AnchorPoint = anker, Position = platz(-9), TextXAlignment = seite, Size = UDim2.fromOffset(190, 20), BackgroundTransparency = 1, Text = TITEL[i], Font = Enum.Font.GothamBlack, TextSize = i == 5 and 20 or 16, TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0.2 })
				local preis = b.neu("TextLabel", f, { AnchorPoint = anker, Position = platz(10), TextXAlignment = seite, Size = UDim2.fromOffset(190, 18), BackgroundTransparency = 1, Text = "", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = z.farbe:Lerp(Color3.new(1, 1, 1), 0.5), TextStrokeTransparency = 0.3 })
				local function male()
					local an = besitzt(i)
					f.BackgroundColor3 = an and z.farbe:Lerp(Color3.new(), 0.45) or Color3.fromRGB(16, 12, 36)
					rand.Color = an and Color3.new(1, 1, 1) or z.farbe
					k.Text = kauf.zeichen
					k.TextColor3 = an and Color3.new(1, 1, 1) or besitzt(VORHER[i]) and z.farbe:Lerp(Color3.new(1, 1, 1), 0.4) or Color3.fromRGB(110, 90, 100)
					preis.Text = an and "FREIGESCHALTET" or `{PREIS[i]} Skillpunkte`
				end
				for n = 2, i do
					verbunden[#verbunden + 1] = ich:GetAttributeChangedSignal(art .. n):Connect(function()
						male()
						if n ~= i or not besitzt(i) then return end
						info()
						local welle, wr = b.kreis(b.welt, p, gross, z.farbe, 7)
						TweenService:Create(welle, TweenInfo.new(0.8), { Size = UDim2.fromOffset(gross * 4, gross * 4) }):Play()
						TweenService:Create(wr, TweenInfo.new(0.8), { Transparency = 1 }):Play()
						Debris:AddItem(welle, 0.9)
						b.ton(workspace.CurrentCamera.CFrame.Position, "electronicpingshort.wav", 1.3)
					end)
				end
				male()
			end
			if i > 1 then local e = { rand, i, z.farbe } knotenVon[e] = true table.insert(b.knoten, e) end
		end
		b.neu("TextLabel", b.welt, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(vor.X * 670 + 20, vor.Y * 670 - 74), Size = UDim2.fromOffset(420, 40), BackgroundTransparency = 1, Text = z.name, Font = Enum.Font.Bangers, TextSize = 40, TextColor3 = z.farbe, TextStrokeTransparency = 0.2 })
	end
	ich:GetAttributeChangedSignal("FluchTechnik"):Connect(baue)
	baue()
end
