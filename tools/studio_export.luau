-- Schritt 1 des Exports, in Studio auf der Bearbeitungsversion ausführen (ändert nichts am Spiel).
-- Legt alle Skripte gepackt in _G.__export ab. Danach Teil i = 1, 2, ... einzeln holen:
--   return string.format("C%02d:", i) .. #_G.__export .. ":" .. string.sub(_G.__export, (i-1)*90000+1, i*90000) .. ":E"
-- Studio schneidet Ausgaben bei 100.000 Zeichen ab, daher die Teile. Zum Schluss _G.__export = nil setzen.
-- Die gespeicherten Teile packt tools/studio_auspacken.py nach src/ aus.
local ES, H = game:GetService("EncodingService"), game:GetService("HttpService")
local t = {}
for _, s in { "ReplicatedStorage", "ServerScriptService", "ServerStorage", "StarterPlayer" } do
	for _, d in game:GetService(s):GetDescendants() do
		if d:IsA("LuaSourceContainer") then
			local p, q = {}, d
			while q ~= game do table.insert(p, 1, q.Name) q = q.Parent end
			local rc = d:IsA("Script") and d.RunContext.Name or nil
			table.insert(t, { p = p, c = d.ClassName, r = rc, s = d.Source, k = #d:GetChildren() })
		end
	end
end
task.wait()
local z = ES:CompressBuffer(buffer.fromstring(H:JSONEncode(t)), Enum.CompressionAlgorithm.Zstd, 9)
_G.__export = buffer.tostring(ES:Base64Encode(z))
return #t .. " Skripte, " .. #_G.__export .. " Zeichen"
