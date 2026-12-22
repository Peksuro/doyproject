-- ===== PENGATURAN ENTITY (boleh diubah) =====
	local TINGGI_MAKS = 20      -- tanah lebih tinggi dari ini (dibanding pijakanmu) dianggap atap/bukit: dilewati
	local RENDAH_MAKS = 60      -- batas ke bawah
	local JARAK_OBJEK = 8       -- jarak minimal antar objek agar tidak menumpuk
	local PULAU_MELAYANG = true -- false = tanpa pulau melayang (preset Fantasi)
	local NAGA_TERBANG = true   -- false = tanpa naga

	local lantai = nil          -- ketinggian tanah acuan
	local terpakai = {}         -- kisi posisi yang sudah ditempati

	-- Raycast ke bawah, menembus dinding tak terlihat dan karakter pemain
	local function tembak(x, z, dariY, panjang)
		local ex = {}
		if folderDunia then table.insert(ex, folderDunia) end
		if folderCuaca then table.insert(ex, folderCuaca) end
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Character then table.insert(ex, p.Character) end
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = ex
		pcall(function() params.RespectCanCollide = true end)

		for _ = 1, 8 do
			local r = workspace:Raycast(Vector3.new(x, dariY, z), Vector3.new(0, -panjang, 0), params)
			if not r then return nil end
			if r.Instance == Terrain or r.Instance.Transparency < 0.9 then return r end
			table.insert(ex, r.Instance)
			params.FilterDescendantsInstances = ex
		end
		return nil
	end

	-- Hanya menerima tanah datar yang ketinggiannya wajar
	tanah = function(x, z)
		local acuan = lantai or ambilAnchor().Y
		-- Ditembak dari tinggi: kalau yang kena atap, titik ditolak (tidak masuk ke dalam rumah)
		local r = tembak(x, z, acuan + 400, 400 + RENDAH_MAKS + 10)
		if not r or r.Material == MAT.Water or r.Normal.Y < 0.85 then return nil end
		local y = r.Position.Y
		if y > acuan + TINGGI_MAKS or y < acuan - RENDAH_MAKS then return nil end
		local part = r.Instance
		if part ~= Terrain and math.min(part.Size.X, part.Size.Z) < 4 then return nil end
		local m = part:FindFirstAncestorOfClass("Model")
		if m and m:FindFirstChildOfClass("Humanoid") then return nil end
		return r.Position, r.Normal
	end

	-- Cek sekeliling titik agar objek tidak menggantung di tepi
	local function rata(pos)
		for _, o in ipairs({{3, 0}, {-3, 0}, {0, 3}, {0, -3}}) do
			local p = tanah(pos.X + o[1], pos.Z + o[2])
			if not p or math.abs(p.Y - pos.Y) > 1.5 then return false end
		end
		return true
	end

	local function kosong(pos)
		local cx, cz = math.floor(pos.X / JARAK_OBJEK), math.floor(pos.Z / JARAK_OBJEK)
		for dx = -1, 1 do
			for dz = -1, 1 do
				local q = terpakai[(cx + dx) .. ":" .. (cz + dz)]
				if q and (Vector3.new(q.X, pos.Y, q.Z) - pos).Magnitude < JARAK_OBJEK then
					return false
				end
			end
		end
		return true
	end

	titikAcak = function(rMin, rMax)
		local a = ambilAnchor()
		for _ = 1, 6 do
			local ang, r = rand(0, math.pi * 2), rand(rMin, rMax)
			local pos, n = tanah(a.X + math.cos(ang) * r, a.Z + math.sin(ang) * r)
			if pos and kosong(pos) and rata(pos) then
				terpakai[math.floor(pos.X / JARAK_OBJEK) .. ":" .. math.floor(pos.Z / JARAK_OBJEK)] = pos
				return pos, n
			end
		end
		return nil
	end

	-- Batas map dari part yang sudah dimuat (nilai ekstrem dibuang)
	local function batasMap()
		local xs, zs = {}, {}
		for _, o in ipairs(workspace:GetDescendants()) do
			if o:IsA("BasePart") and o ~= Terrain and o.Anchored and o.Transparency < 1 and o.Size.Magnitude < 3000 then
				table.insert(xs, o.Position.X)
				table.insert(zs, o.Position.Z)
			end
		end
		local pusat = ambilAnchor()
		local function rentang(t, c)
			table.sort(t)
			local lo = t[math.max(1, math.floor(#t * 0.02))] or c
			local hi = t[math.max(1, math.floor(#t * 0.98))] or c
			return math.max(math.min(lo, c - 500), c - 2000), math.min(math.max(hi, c + 500), c + 2000)
		end
		local x1, x2 = rentang(xs, pusat.X)
		local z1, z2 = rentang(zs, pusat.Z)
		return x1, x2, z1, z2
	end

	local function isiSel(kunci, q)
		if kunci == "fantasi" then
			for _ = 1, math.ceil(2 * q) do
				kristal()
				jamur()
			end
			pohonFantasi()
			if math.random() < 0.15 * q then kunangKunang(6) end
			if math.random() < 0.04 then portal() end
			if PULAU_MELAYANG and math.random() < 0.05 then
				pulau(anchor + Vector3.new(0, rand(90, 140), 0), rand(0.8, 1.2))
			end
		else
			for _ = 1, math.ceil(3 * q) do
				local p = titikAcak(0, 90)
				if p then pohon(p - Vector3.new(0, 0.3, 0), rand(0.8, 1.4)) end
			end
			for _ = 1, math.ceil(3 * q) do tambalSalju() end
			gundukan()
			local p = titikAcak(5, 50)
			if p then
				local r = math.random()
				if r < 0.08 then manusiaSalju(p)
				elseif r < 0.11 then apiUnggun(p)
				elseif r < 0.15 then serigala(p, rand(10, 18), 5, 1) end
			end
		end
	end

	bangunDunia = function(kunci)
		hapusDunia()
		terpakai = {}
		folderDunia = buatFolder("DoyProject_World")
		local q = kualitas

		-- Acuan = tanah tempat kamu berdiri sekarang
		local root = getRoot(player.Character)
		local asal = (root and root.Position) or ambilAnchor()
		local pijakan = tembak(asal.X, asal.Z, asal.Y, 300)
		lantai = pijakan and pijakan.Position.Y or (asal.Y - 3)
		asal = Vector3.new(asal.X, lantai + 3, asal.Z)
		anchor = asal

		local x1, x2, z1, z2 = batasMap()
		local tengah = Vector3.new((x1 + x2) / 2, asal.Y, (z1 + z2) / 2)
		local lebar = math.max(x2 - x1, z2 - z1)

		-- Efek berat hanya aktif di dekat kamera
		local jumlah, efekDekat = 0, {}
		folderDunia.DescendantAdded:Connect(function(o)
			if o:IsA("BasePart") then jumlah = jumlah + 1 end
			if o:IsA("Light") or o:IsA("ParticleEmitter") or o:IsA("Fire") or o:IsA("Smoke") then
				table.insert(efekDekat, o)
			end
		end)

		if kunci == "winter" or kunci == "aurora" then
			kabutTanah(Color3.fromRGB(225, 235, 250), 5 * q)
		else
			kabutTanah(Color3.fromRGB(200, 170, 240), 5 * q)
		end
		anchor = tengah
		if kunci == "aurora" then aurora() end
		if kunci == "fantasi" and NAGA_TERBANG then
			naga(tengah + Vector3.new(lebar / 6, 20, 0))
		end
		anchor = asal

		local sisi = math.max(150, math.sqrt((x2 - x1) * (z2 - z1) / (70 * q)))
		local antre = {}
		for x = x1 + sisi / 2, x2, sisi do
			for z = z1 + sisi / 2, z2, sisi do
				table.insert(antre, {x = x, z = z, coba = 0, gagal = 0})
			end
		end

		local jeda, cek = 0, 0
		tambahAnim("dunia", function(dt, t)
			local cam = workspace.CurrentCamera.CFrame.Position
			for _, d in ipairs(denyut) do
				d.l.Brightness = d.base * (1 + d.amp * math.sin(t * d.hz + d.ph))
			end
			if t > cek then
				cek = t + 0.5
				for _, e in ipairs(efekDekat) do
					local p = e.Parent
					if p and p:IsA("BasePart") then e.Enabled = (p.Position - cam).Magnitude < 260 end
				end
			end
			if t < jeda or #antre == 0 or jumlah > 5000 * q then return end
			jeda = t + 0.15

			local pilih, jarak = nil, math.huge
			for i, s in ipairs(antre) do
				local j = (s.x - cam.X) ^ 2 + (s.z - cam.Z) ^ 2
				if s.coba <= t and j < jarak then pilih, jarak = i, j end
			end
			if not pilih then return end

			local s = antre[pilih]
			local pos = tanah(s.x + rand(-30, 30), s.z + rand(-30, 30))
			if not pos then
				s.coba = t + 5
				s.gagal = s.gagal + 1
				if s.gagal >= 8 then table.remove(antre, pilih) end
				return
			end
			table.remove(antre, pilih)
			local lama = anchor
			anchor = pos
			local ok, err = pcall(isiSel, kunci, q)
			anchor = lama
			if not ok then warn("[Grafik] " .. tostring(err)) end
		end)
	end
