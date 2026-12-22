-- AutoSapa UI Enhanced | versi langsung untuk executor (tanpa wrapper loadstring luar)
-- Auto Sapa v3: sapa pemain di radius (hadap target + chat + emote 5 detik)
-- UI besar dengan 2 tab. Emote marketplace ditampilkan sebagai kartu bergambar.
-- Emote dimainkan lewat Animator karakter sendiri, jadi terlihat oleh diri sendiri dan pemain lain.

-- Bersihkan instance lama jika script dieksekusi ulang
if getgenv and getgenv().AutoSapaCleanup then
	pcall(getgenv().AutoSapaCleanup)
end

-- Kompatibilitas executor: pakai cloneref jika tersedia
local function svc(nama)
	local s = game:GetService(nama)
	if cloneref then
		local ok, c = pcall(cloneref, s)
		if ok and c then return c end
	end
	return s
end

local Players = svc("Players")
local RunService = svc("RunService")
local TextChatService = svc("TextChatService")
local ReplicatedStorage = svc("ReplicatedStorage")
local UserInputService = svc("UserInputService")
local TweenService = svc("TweenService")
local HttpService = svc("HttpService")
local InsertService = svc("InsertService")
local MarketplaceService = svc("MarketplaceService")
local Lighting = svc("Lighting")

local player = Players.LocalPlayer

----------------------------------------------------------------
-- PENGATURAN
----------------------------------------------------------------
local RADIUS = 15
local COOLDOWN = 30
local DURASI_EMOTE = 5   -- detik emote dimainkan saat menyapa, lalu berhenti
local JEDA = 3           -- detik jeda setelah menyapa sebelum menyapa pemain berikutnya
local pesanKustom = ""   -- kosong = pilih acak dari PESAN
local PESAN = {
	"Halo, %s! 👋",
	"Hai %s, salam kenal!",
	"Hei %s, apa kabar?",
}

-- Emote bawaan Roblox (animasi R15)
local DAFTAR_EMOTE = {
	{nama = "wave",   chat = "wave",   animId = "rbxassetid://507770239"},
	{nama = "point",  chat = "point",  animId = "rbxassetid://507770453"},
	{nama = "cheer",  chat = "cheer",  animId = "rbxassetid://507770677"},
	{nama = "laugh",  chat = "laugh",  animId = "rbxassetid://507770818"},
	{nama = "dance",  chat = "dance",  animId = "rbxassetid://507771019", loop = true},
	{nama = "dance2", chat = "dance2", animId = "rbxassetid://507776043", loop = true},
	{nama = "dance3", chat = "dance3", animId = "rbxassetid://507777268", loop = true},
	{nama = "tanpa emote", kosong = true},
}
local indexEmote = 1
local emoteAktif = DAFTAR_EMOTE[indexEmote]

-- Pengaturan pencarian katalog
local HOSTS = {"https://catalog.roblox.com", "https://catalog.roproxy.com"}
-- Endpoint pencarian katalog. v2 memakai AssetTypeIds (61 = emote), v1 sebagai cadangan.
-- trust = true: semua hasil dianggap emote karena filter sudah menyaring.
local ENDPOINTS = {
	{path = "/v2/search/items/details", query = "AssetTypeIds=61&limit=30", trust = true},
	{path = "/v1/search/items/details", query = "Category=12&Subcategory=39&Limit=30", trust = true},
	{path = "/v1/search/items/details", query = "Category=12&Limit=30", trust = false},
}

local aktif = false
local koneksi = nil
local sudahDisapa = {}
local sedangDalamRadius = {}
local antrian = {}          -- pemain yang menunggu giliran disapa
local dalamAntrian = {}     -- penanda agar tidak masuk antrian dua kali
local sedangMenyapa = false

-- Waypoint
local waypointPos = nil      -- posisi yang diatur
local waypointLook = nil     -- arah hadap saat waypoint diatur
local waypointAktif = false
local konWaypoint = nil
local sedangSapa = false     -- true selama proses menyapa (waypoint dijeda)
local sedangKembali = false  -- true saat berjalan kembali ke waypoint
local lastCek, lastPosCek, lastPosWaktu = 0, nil, 0
local TOL_JAUH = 4           -- mulai berjalan kembali jika lebih jauh dari ini (studs)
local TOL_DEKAT = 2.5        -- dianggap sudah tiba jika lebih dekat dari ini (studs)

----------------------------------------------------------------
-- EMOTE
----------------------------------------------------------------
local trackAktif, konMove
local cacheAnim = {}

local function stopEmote()
	if konMove then
		konMove:Disconnect()
		konMove = nil
	end
	if trackAktif then
		pcall(function()
			trackAktif:Stop(0.2)
			trackAktif:Destroy()
		end)
		trackAktif = nil
	end
end

local function kirimChat(teks)
	if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
		local channels = TextChatService:FindFirstChild("TextChannels")
		local general = channels and channels:FindFirstChild("RBXGeneral")
		if general then
			pcall(function() general:SendAsync(teks) end)
			return
		end
	end

	local events = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
	local say = events and events:FindFirstChild("SayMessageRequest")
	if say then
		pcall(function() say:FireServer(teks, "All") end)
	end
end

-- Ambil AnimationId dari asset emote katalog
local function resolveAnimId(assetId)
	if cacheAnim[assetId] then return cacheAnim[assetId] end

	local idStr = string.format("%d", assetId)

	local function cari(objs)
		if type(objs) ~= "table" then return nil end
		for _, o in ipairs(objs) do
			if o:IsA("Animation") then return o.AnimationId end
			local d = o:FindFirstChildWhichIsA("Animation", true)
			if d then return d.AnimationId end
		end
	end

	local id
	local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. idStr) end)
	if ok then id = cari(objs) end

	if not id then
		local ok2, model = pcall(function() return InsertService:LoadAsset(assetId) end)
		if ok2 and model then id = cari({model}) end
	end

	if not id then
		id = "rbxassetid://" .. idStr -- upaya terakhir
	end

	cacheAnim[assetId] = id
	return id
end

-- Mainkan emote lewat Animator milik karakter sendiri (direplikasi ke semua pemain).
-- Mengembalikan true jika berhasil dimainkan.
local function mainkanEmote(e)
	if not e or e.kosong then return false end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end

	stopEmote()

	local animId = e.animId
	if not animId and e.assetId then
		animId = resolveAnimId(e.assetId)
	end

	-- Animasi bawaan di R6 tidak cocok, jadi pakai jalur PlayEmote/chat
	local pakaiAnimasi = animId and not (e.chat and hum.RigType ~= Enum.HumanoidRigType.R15)

	if pakaiAnimasi then
		local animator = hum:FindFirstChildOfClass("Animator")
		if not animator then
			animator = Instance.new("Animator")
			animator.Parent = hum
		end

		local anim = Instance.new("Animation")
		anim.AnimationId = animId

		local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
		if ok and track then
			track.Priority = Enum.AnimationPriority.Action4
			if e.loop ~= nil then track.Looped = e.loop end
			track:Play(0.2)
			trackAktif = track

			-- Berhenti otomatis saat karakter berjalan
			konMove = hum:GetPropertyChangedSignal("MoveDirection"):Connect(function()
				if hum.MoveDirection.Magnitude > 0 then
					stopEmote()
				end
			end)
			return true
		end
	end

	-- Cadangan untuk emote bawaan: PlayEmote, lalu perintah chat /e
	if e.chat then
		local ok, berhasil = pcall(function() return hum:PlayEmote(e.chat) end)
		if ok and berhasil then return true end
		kirimChat("/e " .. e.chat)
		return true
	end

	return false
end

----------------------------------------------------------------
-- PENCARIAN KATALOG
----------------------------------------------------------------
local lastError = ""
local daftarError = {}

local function catat(sumber, pesan)
	table.insert(daftarError, sumber .. ": " .. tostring(pesan))
end

-- Mengembalikan body, atau nil + pesan error
local function httpGet(url)
	local req = (syn and syn.request) or request or http_request or (http and http.request)
	local err = "executor tidak mendukung request()"

	if req then
		local ok, res = pcall(req, {
			Url = url,
			Method = "GET",
			-- Header browser agar tidak ditolak (HTTP 403)
			Headers = {
				["Accept"] = "application/json",
				["User-Agent"] = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36",
				["Referer"] = "https://www.roblox.com/",
				["Origin"] = "https://www.roblox.com",
			},
		})
		if ok and type(res) == "table" then
			local code = res.StatusCode
			if res.Body and res.Body ~= "" and (code == nil or code == 200) then
				return res.Body
			end
			err = "HTTP " .. tostring(code or res.StatusMessage or "?")
		else
			err = "request gagal: " .. tostring(res)
		end
	end

	lastError = err

	local ok, body = pcall(function() return game:HttpGet(url) end)
	if ok and body and body ~= "" then return body end
	return nil, err
end

-- Pencarian lewat AvatarEditorService (dari dalam game, tanpa HTTP).
-- Mengembalikan daftar hasil, atau nil + pesan error jika gagal.
local function cariViaGame(kata)
	local function adalahEmote(at, ketat)
		if at == nil then return not ketat end
		if typeof(at) == "EnumItem" then return at.Name == "EmoteAnimation" end
		return tonumber(at) == 61 or tostring(at) == "EmoteAnimation"
	end

	-- Varian 1: filter emote dari server. Varian 2: tanpa filter, disaring manual.
	local varian = {
		{ketat = false, filter = true},
		{ketat = true,  filter = false},
	}

	local errTerakhir = "tanpa respons"
	for _, v in ipairs(varian) do
		local ok, hasilMentah = pcall(function()
			local aes = svc("AvatarEditorService")
			local params = CatalogSearchParams.new()
			params.SearchKeyword = kata
			params.IncludeOffSale = true
			if v.filter then
				params.AssetTypes = {Enum.AvatarAssetType.EmoteAnimation}
			end

			-- Nama method yang benar adalah SearchCatalog; SearchCatalogAsync sebagai cadangan
			local halaman
			local okA, r = pcall(function() return aes:SearchCatalog(params) end)
			if okA and r then
				halaman = r
			else
				halaman = aes:SearchCatalogAsync(params)
			end
			return halaman:GetCurrentPage()
		end)

		if ok then
			local hasil = {}
			for _, it in ipairs(hasilMentah or {}) do
				local id = it.Id or it.id
				local itemType = it.ItemType or it.itemType
				local bukanBundle = itemType == nil or itemType == "Asset" or itemType == 1
				if id and bukanBundle and adalahEmote(it.AssetType or it.assetType, v.ketat) then
					table.insert(hasil, {id = id, nama = tostring(it.Name or it.name or id)})
				end
			end
			if #hasil > 0 then return hasil end
			errTerakhir = "hasil kosong"
		else
			errTerakhir = tostring(hasilMentah):sub(1, 70)
		end
	end
	return nil, errTerakhir
end

-- Mengembalikan: daftar hasil, apakah ada respons valid dari server
local function cariEmote(kata)
	local hasil, terlihat = {}, {}
	local keyword = (kata ~= "") and ("&Keyword=" .. HttpService:UrlEncode(kata)) or ""
	local adaRespons = false
	daftarError = {}
	lastError = ""

	-- Jalur utama: pencarian dari dalam game
	local hg, errGame = cariViaGame(kata)
	if hg then
		return hg, true
	end
	catat("game", errGame)

	for _, ep in ipairs(ENDPOINTS) do
		for _, host in ipairs(HOSTS) do
			local url = host .. ep.path .. "?" .. ep.query .. keyword
			local label = (host:match("//([^/]+)") or host) .. ep.path:sub(1, 3)

			local body, errHttp = httpGet(url)

			-- Kena batas permintaan (429): tunggu sebentar, coba sekali lagi
			if not body and errHttp and errHttp:find("429", 1, true) then
				task.wait(1.5)
				body, errHttp = httpGet(url)
			end

			if body then
				local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
				if ok and type(data) == "table" and type(data.data) == "table" then
					adaRespons = true
					for _, it in ipairs(data.data) do
						local adalahAsset = it.itemType == nil or it.itemType == "Asset" or it.itemType == 1
						local adalahEmote = it.assetType == 61 or (ep.trust and adalahAsset)
						if adalahEmote and it.id and not terlihat[it.id] then
							terlihat[it.id] = true
							table.insert(hasil, {id = it.id, nama = tostring(it.name or it.id)})
						end
					end
					if #hasil > 0 then return hasil, true end
					break -- host merespons, lanjut ke endpoint berikutnya
				else
					catat(label, "JSON tidak valid")
				end
			else
				catat(label, errHttp)
			end
		end
	end

	if not adaRespons then
		lastError = table.concat(daftarError, " | ")
		warn("[AutoSapa] Pencarian gagal: " .. lastError) -- detail lengkap di console
	end
	return hasil, adaRespons
end

----------------------------------------------------------------
-- FAVORIT (emote & animasi)
----------------------------------------------------------------
-- Disimpan ke file jika executor mendukung writefile/readfile; jika tidak, hanya selama sesi.
local Fav = {emote = {}, anim = {}}
do
	local NAMA_FILE = "DoyProject_favorit.json"
	local bisaFile = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
	Fav.file = bisaFile

	local function simpan()
		if not bisaFile then return end
		pcall(function()
			writefile(NAMA_FILE, HttpService:JSONEncode({emote = Fav.emote, anim = Fav.anim}))
		end)
	end

	local function muat()
		if not bisaFile then return end
		pcall(function()
			if not isfile(NAMA_FILE) then return end
			local data = HttpService:JSONDecode(readfile(NAMA_FILE))
			if type(data) ~= "table" then return end
			for _, k in ipairs({"emote", "anim"}) do
				if type(data[k]) == "table" then
					for _, it in ipairs(data[k]) do
						if type(it) == "table" and tonumber(it.id) then
							table.insert(Fav[k], {id = tonumber(it.id), nama = tostring(it.nama or it.id)})
						end
					end
				end
			end
		end)
	end

	function Fav.ada(jenis, id)
		for _, it in ipairs(Fav[jenis]) do
			if it.id == id then return true end
		end
		return false
	end

	-- Tambah/hapus favorit lalu perbarui ringkasan dashboard jika UI sudah dibuat.
	function Fav.toggle(jenis, item)
		local daftar = Fav[jenis]
		local ditambah = true
		for i, it in ipairs(daftar) do
			if it.id == item.id then
				table.remove(daftar, i)
				ditambah = false
				break
			end
		end
		if ditambah then
			 table.insert(daftar, {id = item.id, nama = item.nama})
		end
		simpan()
		if type(Fav.onChanged) == "function" then
			task.defer(function()
				pcall(Fav.onChanged)
			end)
		end
		return ditambah
	end

	-- Salinan daftar (aman dipakai untuk menampilkan kartu)
	function Fav.daftar(jenis)
		local salinan = {}
		for _, it in ipairs(Fav[jenis]) do
			table.insert(salinan, {id = it.id, nama = it.nama})
		end
		return salinan
	end

	function Fav.ket()
		return bisaFile and "" or " (hanya selama sesi, executor tidak mendukung simpan file)"
	end

	muat()
end

----------------------------------------------------------------
-- ANIMASI (paket animasi marketplace)
----------------------------------------------------------------
-- Dibungkus do...end agar jumlah variabel lokal script tetap aman.
-- Cara kerja: AnimationId di script "Animate" milik karakter diganti. Karena animasi
-- dimainkan oleh karakter milik sendiri, hasilnya terlihat oleh diri sendiri dan pemain lain.
local Anim = {}
do
	local cachePaket = {}
	local asli = {}          -- [objek Animation] = AnimationId asli
	local asliAnimate = nil
	local paketAktif = nil
	local konRespawn = nil

	local PETA = {
		{kunci = "idle",     folder = "idle",     anim = {"Animation1", "Animation2"}},
		{kunci = "walk",     folder = "walk",     anim = {"WalkAnim"}},
		{kunci = "run",      folder = "run",      anim = {"RunAnim"}},
		{kunci = "jump",     folder = "jump",     anim = {"JumpAnim"}},
		{kunci = "fall",     folder = "fall",     anim = {"FallAnim"}},
		{kunci = "climb",    folder = "climb",    anim = {"ClimbAnim"}},
		{kunci = "swim",     folder = "swim",     anim = {"Swim"}},
		{kunci = "swimidle", folder = "swimidle", anim = {"SwimIdle"}},
	}

	-- Endpoint HTTP cadangan untuk paket animasi (bundle)
	local ENDPOINT_ANIM = {
		{path = "/v1/search/items/details", query = "Category=12&Subcategory=38&Limit=30", trust = true},
		{path = "/v1/search/items/details", query = "Category=12&Limit=30", trust = false},
	}

	local function adalahBundleAnim(it, trust)
		local itemType = it.itemType
		if itemType ~= nil and itemType ~= "Bundle" and itemType ~= 2 then return false end
		if trust then return true end
		local bt = it.bundleType
		return bt == 2 or tostring(bt) == "Animations"
	end

	-- Pencarian paket animasi dari dalam game
	local function cariPaketViaGame(kata)
		local ok, hasilMentah = pcall(function()
			local aes = svc("AvatarEditorService")
			local params = CatalogSearchParams.new()
			params.SearchKeyword = kata
			params.IncludeOffSale = true
			params.BundleTypes = {Enum.BundleType.Animations}

			local halaman
			local okA, r = pcall(function() return aes:SearchCatalog(params) end)
			if okA and r then
				halaman = r
			else
				halaman = aes:SearchCatalogAsync(params)
			end
			return halaman:GetCurrentPage()
		end)
		if not ok then return nil, tostring(hasilMentah):sub(1, 70) end

		local hasil = {}
		for _, it in ipairs(hasilMentah or {}) do
			local id = it.Id or it.id
			if id then
				table.insert(hasil, {id = id, nama = tostring(it.Name or it.name or id)})
			end
		end
		if #hasil == 0 then return nil, "hasil kosong" end
		return hasil
	end

	-- Mengembalikan: daftar hasil, apakah ada respons valid dari server
	function Anim.cari(kata)
		local hasil, terlihat = {}, {}
		local keyword = (kata ~= "") and ("&Keyword=" .. HttpService:UrlEncode(kata)) or ""
		local adaRespons = false
		daftarError = {}
		lastError = ""

		local hg, errGame = cariPaketViaGame(kata)
		if hg then return hg, true end
		catat("game", errGame)

		for _, ep in ipairs(ENDPOINT_ANIM) do
			for _, host in ipairs(HOSTS) do
				local url = host .. ep.path .. "?" .. ep.query .. keyword
				local label = (host:match("//([^/]+)") or host) .. ep.path:sub(1, 3)

				local body, errHttp = httpGet(url)
				if not body and errHttp and errHttp:find("429", 1, true) then
					task.wait(1.5)
					body, errHttp = httpGet(url)
				end

				if body then
					local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
					if ok and type(data) == "table" and type(data.data) == "table" then
						adaRespons = true
						for _, it in ipairs(data.data) do
							if it.id and adalahBundleAnim(it, ep.trust) and not terlihat[it.id] then
								terlihat[it.id] = true
								table.insert(hasil, {id = it.id, nama = tostring(it.name or it.id)})
							end
						end
						if #hasil > 0 then return hasil, true end
						break
					else
						catat(label, "JSON tidak valid")
					end
				else
					catat(label, errHttp)
				end
			end
		end

		if not adaRespons then
			lastError = table.concat(daftarError, " | ")
			warn("[AutoSapa] Pencarian animasi gagal: " .. lastError)
		end
		return hasil, adaRespons
	end

	-- Daftar ID asset di dalam sebuah bundle
	local function daftarAsetBundle(bundleId)
		local ids = {}
		local idStr = string.format("%d", bundleId)

		local ok, det = pcall(function()
			return svc("AvatarEditorService"):GetItemDetails(bundleId, Enum.AvatarItemType.Bundle)
		end)
		if ok and type(det) == "table" then
			local list = det.BundledItems or det.bundledItems
			if type(list) == "table" then
				for _, it in ipairs(list) do
					local id = it.Id or it.id
					local tipe = it.Type or it.type
					if id and (tipe == nil or tipe == "Asset") then
						table.insert(ids, id)
					end
				end
			end
		end
		if #ids > 0 then return ids end

		for _, host in ipairs(HOSTS) do
			local body = httpGet(host .. "/v1/bundles/" .. idStr .. "/details")
			if body then
				local okJ, data = pcall(function() return HttpService:JSONDecode(body) end)
				if okJ and type(data) == "table" and type(data.items) == "table" then
					for _, it in ipairs(data.items) do
						if it.id and (it.type == nil or it.type == "Asset") then
							table.insert(ids, it.id)
						end
					end
					if #ids > 0 then return ids end
				end
			end
		end
		return nil, "isi bundle tidak bisa dibaca"
	end

	-- Muat satu asset animasi dan kumpulkan semua objek Animation di dalamnya
	local function muatAnimasiAsset(assetId)
		local idStr = string.format("%d", assetId)
		local objs
		local ok, r = pcall(function() return game:GetObjects("rbxassetid://" .. idStr) end)
		if ok and type(r) == "table" then objs = r end
		if not objs then
			local ok2, model = pcall(function() return InsertService:LoadAsset(assetId) end)
			if ok2 and model then objs = {model} end
		end

		local hasil = {}
		for _, o in ipairs(objs or {}) do
			local daftar = o:GetDescendants()
			table.insert(daftar, o)
			for _, d in ipairs(daftar) do
				if d:IsA("Animation") then
					table.insert(hasil, {
						nama = d.Name,
						id = d.AnimationId,
						induk = d.Parent and d.Parent.Name or "",
					})
				end
			end
		end
		return hasil
	end

	local function jenisAnimasi(nama, induk)
		local n, i = nama:lower(), induk:lower()
		if n:find("swimidle") or i:find("swimidle") then return "swimidle" end
		if n:find("swim") or i:find("swim") then return "swim" end
		if n:find("walk") or i:find("walk") then return "walk" end
		if n:find("run") or i:find("run") then return "run" end
		if n:find("jump") or i:find("jump") then return "jump" end
		if n:find("fall") or i:find("fall") then return "fall" end
		if n:find("climb") or i:find("climb") then return "climb" end
		if n:find("idle") or i:find("idle") or n:find("animation") then return "idle" end
		return nil
	end

	-- Muat paket: mengembalikan tabel {idle = {...}, walk = id, run = id, ...} atau nil + error
	function Anim.muat(bundleId, progres)
		if cachePaket[bundleId] then return cachePaket[bundleId] end

		local ids, err = daftarAsetBundle(bundleId)
		if not ids then return nil, err end

		local semua = {}
		for i, assetId in ipairs(ids) do
			if progres then progres(i, #ids) end
			for _, a in ipairs(muatAnimasiAsset(assetId)) do
				table.insert(semua, a)
			end
		end
		table.sort(semua, function(a, b) return a.nama < b.nama end)

		local paket = {idle = {}}
		for _, a in ipairs(semua) do
			local jenis = jenisAnimasi(a.nama, a.induk)
			if jenis == "idle" then
				if #paket.idle < 2 then table.insert(paket.idle, a.id) end
			elseif jenis and not paket[jenis] then
				paket[jenis] = a.id
			end
		end

		local ada = #paket.idle > 0
		for k in pairs(paket) do
			if k ~= "idle" then ada = true end
		end
		if not ada then return nil, "animasi di paket ini tidak bisa dibaca" end

		cachePaket[bundleId] = paket
		return paket
	end

	-- Ringkasan jenis animasi yang ada di paket
	function Anim.ringkas(paket)
		local daftar = {}
		for _, p in ipairs(PETA) do
			if p.kunci == "idle" then
				if #paket.idle > 0 then table.insert(daftar, "idle") end
			elseif paket[p.kunci] then
				table.insert(daftar, p.kunci)
			end
		end
		return table.concat(daftar, ", ")
	end

	-- Muat ulang Animate agar animasi baru langsung dipakai
	local function segarkan(animate, hum)
		stopEmote()
		animate.Disabled = true
		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then
			for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
				pcall(function() t:Stop(0) end)
			end
		end
		task.wait()
		animate.Disabled = false
	end

	local function setId(a, id)
		if not asli[a] then asli[a] = a.AnimationId end
		a.AnimationId = id
	end

	function Anim.terapkan(paket)
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local animate = char and char:FindFirstChild("Animate")
		if not hum or hum.Health <= 0 then return false, "karakter tidak ditemukan" end
		if hum.RigType ~= Enum.HumanoidRigType.R15 then return false, "hanya untuk karakter R15" end
		if not animate then return false, "script Animate tidak ada (game ini memakai animasi kustom)" end

		if asliAnimate ~= animate then
			asli = {}
			asliAnimate = animate
		end

		local diubah = 0
		for _, p in ipairs(PETA) do
			local folder = animate:FindFirstChild(p.folder)
			if folder then
				if p.kunci == "idle" then
					if #paket.idle > 0 then
						for i, nm in ipairs(p.anim) do
							local a = folder:FindFirstChild(nm)
							if a and a:IsA("Animation") then
								setId(a, paket.idle[i] or paket.idle[1])
								diubah = diubah + 1
							end
						end
					end
				elseif paket[p.kunci] then
					local a = folder:FindFirstChild(p.anim[1])
					if a and a:IsA("Animation") then
						setId(a, paket[p.kunci])
						diubah = diubah + 1
					end
				end
			end
		end

		if diubah == 0 then return false, "struktur Animate tidak cocok" end

		segarkan(animate, hum)
		paketAktif = paket
		return true
	end

	-- Kembalikan animasi bawaan
	function Anim.reset()
		paketAktif = nil
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local animate = char and char:FindFirstChild("Animate")

		local n = 0
		for a, id in pairs(asli) do
			if a.Parent then
				a.AnimationId = id
				n = n + 1
			end
		end
		asli = {}

		if n > 0 and hum and animate then segarkan(animate, hum) end
		return n > 0
	end

	-- Terapkan ulang paket aktif setelah karakter respawn
	konRespawn = player.CharacterAdded:Connect(function(char)
		if not paketAktif then return end
		local paket = paketAktif
		local animate = char:WaitForChild("Animate", 10)
		if not animate then return end
		task.wait(1)
		if paketAktif == paket then
			pcall(Anim.terapkan, paket)
		end
	end)

	function Anim.bersihkan()
		if konRespawn then
			konRespawn:Disconnect()
			konRespawn = nil
		end
	end
end

----------------------------------------------------------------
-- SYNC EMOTE
----------------------------------------------------------------
-- Meniru emote/animasi yang sedang dimainkan pemain lain. Animasi dimainkan lewat Animator
-- karakter sendiri, jadi terlihat oleh diri sendiri dan pemain lain. Animasi jalan/lari/diam
-- tidak ditiru, hanya emote dan animasi aksi.
local Sync = {}
do
	local target = nil        -- Player yang dipilih
	local otomatis = false    -- true = pilih pemain terdekat
	local sasaran = nil       -- pemain yang sedang ditiru
	local berjalan = false
	local konSync = nil
	local cermin = {}         -- [track target] = track milik sendiri
	local animatorTerakhir = nil
	local lastCek = 0

	local FOLDER_LOKOMOSI = {"idle", "walk", "run", "jump", "fall", "climb", "swim", "swimidle", "sit", "toolnone", "toolslash", "toollunge"}

	local function angkaId(id)
		return tostring(id):match("%d+")
	end

	-- Kumpulan ID animasi dasar (diam, jalan, lari, dst) milik karakter, agar tidak ikut ditiru
	local function idLokomosi(char)
		local set = {}
		local animate = char and char:FindFirstChild("Animate")
		if animate then
			for _, nama in ipairs(FOLDER_LOKOMOSI) do
				local f = animate:FindFirstChild(nama)
				if f then
					for _, a in ipairs(f:GetChildren()) do
						if a:IsA("Animation") then
							local n = angkaId(a.AnimationId)
							if n then set[n] = true end
						end
					end
				end
			end
		end
		return set
	end

	local function bersihkanCermin()
		for tt, saya in pairs(cermin) do
			pcall(function()
				saya:Stop(0.2)
				saya:Destroy()
			end)
			cermin[tt] = nil
		end
	end

	local function pilihTarget()
		if not otomatis then
			if target and target.Parent then return target end
			return nil
		end

		local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not myRoot then return nil end

		local terbaik, jarakTerbaik = nil, 100 -- maksimal 100 studs
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then
				local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if r then
					local j = (r.Position - myRoot.Position).Magnitude
					if j < jarakTerbaik then
						terbaik, jarakTerbaik = p, j
					end
				end
			end
		end
		return terbaik
	end

	local function muatCermin(myAnimator, tt, anim)
		local a = Instance.new("Animation")
		a.AnimationId = anim.AnimationId

		local ok, track = pcall(function() return myAnimator:LoadAnimation(a) end)
		if not ok or not track then return nil end

		local pr = tt.Priority
		if pr == Enum.AnimationPriority.Core
			or pr == Enum.AnimationPriority.Idle
			or pr == Enum.AnimationPriority.Movement then
			pr = Enum.AnimationPriority.Action
		end
		track.Priority = pr
		track.Looped = tt.Looped
		track:Play(0.1, 1, tt.Speed)
		pcall(function() track.TimePosition = tt.TimePosition end)
		return track
	end

	local function langkah()
		local sekarang = os.clock()
		if sekarang - lastCek < 0.15 then return end
		lastCek = sekarang

		local myChar = player.Character
		local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
		local myAnimator = myHum and myHum:FindFirstChildOfClass("Animator")
		if not myAnimator or myHum.Health <= 0 then
			cermin = {}
			animatorTerakhir = nil
			return
		end

		-- Karakter baru (respawn): track lama sudah tidak berlaku
		if animatorTerakhir ~= myAnimator then
			cermin = {}
			animatorTerakhir = myAnimator
		end

		-- Sedang berjalan: lepas tiruan sementara (seperti emote biasa)
		if myHum.MoveDirection.Magnitude > 0 then
			bersihkanCermin()
			return
		end

		local t = pilihTarget()
		if not t then
			bersihkanCermin()
			sasaran = nil
			return
		end
		if sasaran ~= t then
			bersihkanCermin()
			sasaran = t
		end

		local tChar = t.Character
		local tHum = tChar and tChar:FindFirstChildOfClass("Humanoid")
		local tAnimator = tHum and tHum:FindFirstChildOfClass("Animator")
		if not tAnimator then
			bersihkanCermin()
			return
		end

		local kecuali = idLokomosi(tChar)
		local sedangMain = {}

		for _, tt in ipairs(tAnimator:GetPlayingAnimationTracks()) do
			local anim = tt.Animation
			local id = anim and angkaId(anim.AnimationId)
			if id and not kecuali[id] and tt.IsPlaying then
				sedangMain[tt] = true
				local saya = cermin[tt]
				if not saya then
					saya = muatCermin(myAnimator, tt, anim)
					if saya then cermin[tt] = saya end
				else
					-- Koreksi jika waktu mulai bergeser jauh dari target
					if tt.Length > 0 and math.abs(saya.TimePosition - tt.TimePosition) > 0.35 then
						pcall(function() saya.TimePosition = tt.TimePosition end)
					end
					pcall(function() saya:AdjustSpeed(tt.Speed) end)
				end
			end
		end

		-- Hentikan tiruan yang sumbernya sudah berhenti
		for tt, saya in pairs(cermin) do
			if not sedangMain[tt] then
				pcall(function()
					saya:Stop(0.2)
					saya:Destroy()
				end)
				cermin[tt] = nil
			end
		end
	end

	function Sync.setTarget(p)
		target = p
		otomatis = false
	end

	function Sync.setOtomatis()
		otomatis = true
		target = nil
	end

	function Sync.adaPilihan()
		return otomatis or (target ~= nil and target.Parent ~= nil)
	end

	function Sync.mulai()
		if berjalan then return true end
		if not Sync.adaPilihan() then return false end
		berjalan = true
		lastCek = 0
		konSync = RunService.Heartbeat:Connect(function()
			pcall(langkah)
		end)
		return true
	end

	function Sync.berhenti()
		berjalan = false
		if konSync then
			konSync:Disconnect()
			konSync = nil
		end
		bersihkanCermin()
		sasaran = nil
	end

	function Sync.aktif()
		return berjalan
	end

	function Sync.bersihkan()
		Sync.berhenti()
		if Sync.konUI then
			for _, c in ipairs(Sync.konUI) do
				c:Disconnect()
			end
			Sync.konUI = nil
		end
	end
end

----------------------------------------------------------------
-- LOGIKA SAPAAN
----------------------------------------------------------------
local function getRoot(char)
	return char and char:FindFirstChild("HumanoidRootPart")
end

-- Putar karakter menghadap target (hanya sumbu horizontal)
local function hadapKe(target)
	local myRoot = getRoot(player.Character)
	local tRoot = getRoot(target.Character)
	if not (myRoot and tRoot) then return end

	local dari = myRoot.Position
	local ke = Vector3.new(tRoot.Position.X, dari.Y, tRoot.Position.Z)
	if (ke - dari).Magnitude < 0.1 then return end

	myRoot.CFrame = CFrame.lookAt(dari, ke)
end

-- Putar karakter ke arah horizontal tertentu (tanpa berpindah tempat)
local function putarKe(look)
	local root = getRoot(player.Character)
	if not root or not look then return end
	local d = Vector3.new(look.X, 0, look.Z)
	if d.Magnitude < 0.01 then return end
	root.CFrame = CFrame.lookAt(root.Position, root.Position + d)
end

-- Berhenti berjalan (membatalkan MoveTo)
local function berhentiJalan()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = getRoot(char)
	if hum and root then
		pcall(function() hum:MoveTo(root.Position) end)
	end
end

-- Dipanggil tiap frame saat waypoint aktif: jika bergeser dari posisi, jalan kembali
local function langkahWaypoint()
	if not waypointAktif or not waypointPos or sedangSapa then return end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = getRoot(char)
	if not hum or not root or hum.Health <= 0 then return end

	local sekarang = os.clock()
	if sekarang - lastCek < 0.3 then return end
	lastCek = sekarang

	local jarak = (waypointPos - root.Position).Magnitude

	if jarak > TOL_JAUH or (sedangKembali and jarak > TOL_DEKAT) then
		sedangKembali = true
		hum:MoveTo(waypointPos)

		-- Jika macet (hampir tidak bergerak selama 1 detik), coba lompat
		if sekarang - lastPosWaktu >= 1 then
			if lastPosCek and (root.Position - lastPosCek).Magnitude < 0.5 then
				hum.Jump = true
			end
			lastPosCek = root.Position
			lastPosWaktu = sekarang
		end
	elseif sedangKembali then
		-- Sudah tiba: berhenti dan hadap ke arah semula
		sedangKembali = false
		lastPosCek = nil
		berhentiJalan()
		putarKe(waypointLook)
	end
end

local function nyalakanWaypoint()
	if konWaypoint then return end
	waypointAktif = true
	sedangKembali = false
	lastPosCek = nil
	konWaypoint = RunService.Heartbeat:Connect(langkahWaypoint)
end

local function matikanWaypoint()
	waypointAktif = false
	sedangKembali = false
	if konWaypoint then
		konWaypoint:Disconnect()
		konWaypoint = nil
	end
	berhentiJalan()
end

-- Nama game yang sedang dimainkan (untuk kata kunci %map), diambil sekali lalu disimpan
local cacheNamaMap
local namaGameManual = ""  -- diisi dari UI; jika tidak kosong, dipakai persis seperti yang diketik
local function namaMap()
	if namaGameManual ~= "" then return namaGameManual end
	if cacheNamaMap then return cacheNamaMap end

	-- 1. Nama game (universe) dari API Roblox: ini judul yang tampil di halaman game
	local hosts = {"https://games.roblox.com", "https://games.roproxy.com"}
	for _, host in ipairs(hosts) do
		local body, errHttp = httpGet(host .. "/v1/games?universeIds=" .. string.format("%d", game.GameId))
		if not body then
			print("[AutoSapa] gagal ambil judul game dari " .. host .. ": " .. tostring(errHttp))
		else
			local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
			local g = ok and type(data) == "table" and type(data.data) == "table" and data.data[1]
			if g and g.name and g.name ~= "" then
				cacheNamaMap = g.name
				print("[AutoSapa] nama game (API universe): " .. cacheNamaMap)
				return cacheNamaMap
			end
		end
	end

	-- 2. Cadangan: nama place saat ini
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfo(game.PlaceId)
	end)
	if ok and type(info) == "table" and info.Name and info.Name ~= "" then
		cacheNamaMap = info.Name
		print("[AutoSapa] nama game (nama place): " .. cacheNamaMap)
	else
		cacheNamaMap = (game.Name ~= "" and game.Name ~= "Game") and game.Name or "map ini"
		print("[AutoSapa] nama game (cadangan): " .. cacheNamaMap)
	end
	return cacheNamaMap
end

-- Sapa satu pemain: hadap target, emote terpilih + chat, tetap menghadap selama DURASI_EMOTE
local function sapa(target)
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	sedangSapa = true

	-- Simpan arah hadap semula, dan hentikan jalan kembali ke waypoint selama menyapa
	local rootAwal = getRoot(player.Character)
	local hadapAwal = (sedangKembali and waypointLook) or (rootAwal and rootAwal.CFrame.LookVector)
	if sedangKembali then berhentiJalan() end

	-- 1. Hadap ke target
	hadapKe(target)

	-- 2. Emote yang dipilih
	mainkanEmote(emoteAktif)
	local track = trackAktif

	-- 3. Chat sapaan
	local template = (pesanKustom ~= "" and pesanKustom) or PESAN[math.random(1, #PESAN)]
	-- Kata kunci: %map = nama game yang dimainkan, %s = nama pemain
	local teks = template:gsub("%%map", function() return namaMap() end)
	teks = teks:gsub("%%s", function() return target.DisplayName end)
	kirimChat(tostring(teks))

	-- 4. Tahan selama DURASI_EMOTE detik sambil terus menghadap target
	local selesai = os.clock() + DURASI_EMOTE
	while aktif and os.clock() < selesai do
		if not target.Parent then break end
		-- Emote dihentikan (misalnya karena kamu berjalan): akhiri sapaan
		if track and trackAktif ~= track then break end
		hadapKe(target)
		task.wait(0.1)
	end

	-- 5. Berhenti hanya jika emote ini masih yang aktif
	if track and trackAktif == track then
		stopEmote()
	end

	-- 6. Kembali menghadap arah semula (jika tidak sedang berjalan)
	if hadapAwal and humanoid.MoveDirection.Magnitude == 0 then
		putarKe(hadapAwal)
	end

	-- 7. Lanjutkan waypoint jika posisi bergeser
	local rootAkhir = getRoot(player.Character)
	if waypointAktif and waypointPos and rootAkhir then
		sedangKembali = (waypointPos - rootAkhir.Position).Magnitude > TOL_DEKAT
	end
	sedangSapa = false
end

-- Proses antrian satu per satu, dengan jeda antar pemain
local function prosesAntrian()
	if sedangMenyapa then return end
	sedangMenyapa = true

	task.spawn(function()
		while aktif and #antrian > 0 do
			local target = table.remove(antrian, 1)
			dalamAntrian[target.UserId] = nil

			-- Lewati jika pemain sudah pergi atau keluar dari radius
			local myRoot = getRoot(player.Character)
			local tRoot = target.Parent and getRoot(target.Character)
			if myRoot and tRoot and (myRoot.Position - tRoot.Position).Magnitude <= RADIUS then
				sudahDisapa[target.UserId] = os.clock()
				pcall(sapa, target)
				sedangSapa = false

				-- Jeda sebelum menyapa pemain berikutnya
				local tunggu = os.clock() + JEDA
				while aktif and os.clock() < tunggu do
					task.wait(0.1)
				end
			end
		end
		sedangMenyapa = false
	end)
end

local function loopSapa()
	local myRoot = getRoot(player.Character)
	if not myRoot then return end

	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player then
			local otherRoot = getRoot(other.Character)
			if otherRoot then
				local jarak = (myRoot.Position - otherRoot.Position).Magnitude
				local id = other.UserId

				if jarak <= RADIUS then
					if not sedangDalamRadius[id] then
						sedangDalamRadius[id] = true
						if not dalamAntrian[id] and os.clock() - (sudahDisapa[id] or 0) >= COOLDOWN then
							dalamAntrian[id] = true
							table.insert(antrian, other)
							prosesAntrian()
						end
					end
				else
					sedangDalamRadius[id] = false
				end
			end
		end
	end
end

local function nyalakan()
	if koneksi then return end
	sedangDalamRadius = {}
	antrian = {}
	dalamAntrian = {}
	koneksi = RunService.Heartbeat:Connect(loopSapa)
end

local function matikan()
	if koneksi then
		koneksi:Disconnect()
		koneksi = nil
	end
	antrian = {}
	dalamAntrian = {}
end

local pRemoving = Players.PlayerRemoving:Connect(function(p)
	sudahDisapa[p.UserId] = nil
	sedangDalamRadius[p.UserId] = nil
	dalamAntrian[p.UserId] = nil
end)

----------------------------------------------------------------
-- UI
----------------------------------------------------------------
local kamera = workspace.CurrentCamera
local vp = (kamera and kamera.ViewportSize) or Vector2.new(1280, 720)
-- Ukuran dashboard dibuat lebih lega seperti referensi, lalu fungsi safe-area
-- di bawah akan mengecilkan dan menggeser jendela bila layar tidak cukup luas.
-- Ukuran dashboard diperkecil agar tidak memenuhi layar, tetapi tetap responsif.
-- Safe-area clamp di bawah tetap menjadi pengaman untuk viewport yang lebih kecil.
local W = math.max(520, math.min(900, math.floor(vp.X - 48)))
local H = math.max(420, math.min(620, math.floor(vp.Y - 64)))
local SIDE_W = math.min(152, math.max(128, math.floor(W * 0.16)))
local HEAD_H = 60
local INNER_W = W - SIDE_W - 32

-- Tema baru: midnight navy dengan aksen indigo, violet, dan mint.
local C = {
	bg = Color3.fromRGB(13, 17, 29),
	side = Color3.fromRGB(10, 14, 25),
	kartu = Color3.fromRGB(21, 28, 46),
	kartuItem = Color3.fromRGB(28, 37, 60),
	input = Color3.fromRGB(24, 33, 53),
	garis = Color3.fromRGB(67, 82, 119),
	aksen = Color3.fromRGB(99, 102, 241),
	aksen2 = Color3.fromRGB(167, 139, 250),
	teks = Color3.fromRGB(248, 249, 255),
	redup = Color3.fromRGB(179, 190, 213),
	hijau = Color3.fromRGB(45, 190, 130),
	merah = Color3.fromRGB(237, 91, 112),
	emas = Color3.fromRGB(234, 179, 8),
	emasGelap = Color3.fromRGB(125, 87, 22),
}

----------------------------------------------------------------
-- EFEK & ANIMASI UI
----------------------------------------------------------------
local FX = {}
FX.CEPAT = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
FX.SEDANG = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
FX.BACK = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

function FX.tween(obj, info, props)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

-- Tombol: membesar sedikit saat disentuh, mengecil saat ditekan, garis tepi menyala
function FX.tombol(b)
	b.AutoButtonColor = false
	b.BorderSizePixel = 0

	-- Gradasi halus mengikuti warna masing-masing tombol.
	local dasar = b.BackgroundColor3
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, dasar:Lerp(Color3.new(1, 1, 1), 0.10)),
		ColorSequenceKeypoint.new(1, dasar:Lerp(Color3.new(0, 0, 0), 0.12)),
	})
	grad.Rotation = 90
	grad.Parent = b

	local skala = Instance.new("UIScale")
	skala.Parent = b

	local garis = Instance.new("UIStroke")
	garis.Color = dasar:Lerp(Color3.new(1, 1, 1), 0.34)
	garis.Thickness = 1
	garis.Transparency = 0.78
	garis.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	garis.Parent = b

	b.MouseEnter:Connect(function()
		FX.tween(skala, FX.CEPAT, {Scale = 1.025})
		FX.tween(garis, FX.CEPAT, {Transparency = 0.28})
	end)
	b.MouseLeave:Connect(function()
		FX.tween(skala, FX.CEPAT, {Scale = 1})
		FX.tween(garis, FX.CEPAT, {Transparency = 0.78})
	end)
	b.MouseButton1Down:Connect(function()
		FX.tween(skala, TweenInfo.new(0.08), {Scale = 0.96})
	end)
	b.MouseButton1Up:Connect(function()
		FX.tween(skala, FX.CEPAT, {Scale = 1.025})
	end)
end

-- Kotak input: garis tepi menyala saat diketik
function FX.input(t)
	local garis = Instance.new("UIStroke")
	garis.Color = C.aksen2
	garis.Thickness = 1.25
	garis.Transparency = 0.72
	garis.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	garis.Parent = t

	t.Focused:Connect(function() FX.tween(garis, FX.CEPAT, {Transparency = 0.08}) end)
	t.FocusLost:Connect(function() FX.tween(garis, FX.CEPAT, {Transparency = 0.72}) end)
end

-- Kartu hasil: muncul berurutan dengan efek memantul, membesar saat disentuh
function FX.kartu(k, i)
	local sk = Instance.new("UIScale")
	sk.Scale = 0
	sk.Parent = k

	task.delay(math.min(i, 12) * 0.035, function()
		if sk.Parent then FX.tween(sk, FX.BACK, {Scale = 1}) end
	end)
	k.MouseEnter:Connect(function() FX.tween(sk, FX.CEPAT, {Scale = 1.05}) end)
	k.MouseLeave:Connect(function() FX.tween(sk, FX.CEPAT, {Scale = 1}) end)
end

----------------------------------------------------------------
-- KOMPONEN UI
----------------------------------------------------------------
local UI = {}

-- Ukuran kartu hasil menyesuaikan lebar jendela
UI.KOLOM = math.max(2, math.floor((INNER_W - 6) / 98))
UI.CELL_W = math.floor((INNER_W - 12 - 6 - (UI.KOLOM - 1) * 6) / UI.KOLOM)

-- Menaruh elemen ke daftar vertikal dengan urutan sesuai pemanggilan
function UI.tambah(induk, obj)
	local n = (induk:GetAttribute("n") or 0) + 1
	induk:SetAttribute("n", n)
	obj.LayoutOrder = n
	obj.Parent = induk
	return obj
end

function UI.label(induk, teks, ukuran, warna, font)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Text = teks
	l.TextColor3 = warna or C.teks
	l.Font = font or Enum.Font.GothamMedium
	l.TextSize = ukuran or 13
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextYAlignment = Enum.TextYAlignment.Center
	l.Parent = induk
	return l
end

-- Teks keterangan yang tingginya mengikuti isi
function UI.catatan(induk, teks)
	local l = UI.label(induk, teks, 13, C.redup)
	l.Size = UDim2.new(1, 0, 0, 0)
	l.AutomaticSize = Enum.AutomaticSize.Y
	l.TextWrapped = true
	l.TextYAlignment = Enum.TextYAlignment.Top
	UI.tambah(induk, l)
	return l
end

function UI.tombol(induk, teks, warna, w, h)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0, w or 80, 0, h or 32)
	b.BackgroundColor3 = warna or C.aksen
	b.BorderSizePixel = 0
	b.Text = teks
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.TextTruncate = Enum.TextTruncate.AtEnd
	b.Parent = induk
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
	FX.tombol(b)
	return b
end

function UI.input(induk, teks, placeholder)
	local t = Instance.new("TextBox")
	t.BackgroundColor3 = C.input
	t.BorderSizePixel = 0
	t.Text = teks or ""
	t.PlaceholderText = placeholder or ""
	t.PlaceholderColor3 = C.redup
	t.TextColor3 = C.teks
	t.Font = Enum.Font.GothamMedium
	t.TextSize = 14
	t.ClearTextOnFocus = false
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.Parent = induk
	Instance.new("UICorner", t).CornerRadius = UDim.new(0, 10)

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 11)
	pad.PaddingRight = UDim.new(0, 11)
	pad.Parent = t

	FX.input(t)
	return t
end

-- Kotak seksi: kartu dengan judul kecil, tingginya mengikuti isi
function UI.seksi(induk, judul)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 0)
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.BackgroundColor3 = C.kartu
	f.BorderSizePixel = 0
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 13)

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C.kartu:Lerp(C.aksen, 0.075)),
		ColorSequenceKeypoint.new(1, C.kartu),
	})
	grad.Rotation = 25
	grad.Parent = f

	local garis = Instance.new("UIStroke")
	garis.Color = C.garis
	garis.Thickness = 1
	garis.Transparency = 0.48
	garis.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	garis.Parent = f

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 12)
	pad.PaddingBottom = UDim.new(0, 12)
	pad.PaddingLeft = UDim.new(0, 13)
	pad.PaddingRight = UDim.new(0, 13)
	pad.Parent = f

	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 8)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.Parent = f

	local t = UI.label(f, string.upper(judul), 11, C.aksen2, Enum.Font.GothamBold)
	t.Size = UDim2.new(1, 0, 0, 16)
	t.LayoutOrder = 0
	local titlePad = Instance.new("UIPadding")
	titlePad.PaddingLeft = UDim.new(0, 9)
	titlePad.Parent = t
	local mark = Instance.new("Frame")
	mark.Size = UDim2.new(0, 3, 0, 12)
	mark.Position = UDim2.new(0, 0, 0.5, -6)
	mark.BackgroundColor3 = C.aksen2
	mark.BorderSizePixel = 0
	mark.Parent = t
	Instance.new("UICorner", mark).CornerRadius = UDim.new(1, 0)

	UI.tambah(induk, f)
	return f
end

-- Baris "label ..... [kotak] satuan"
function UI.barisInput(induk, label, nilai, placeholder, satuan)
	local baris = Instance.new("Frame")
	baris.Size = UDim2.new(1, 0, 0, 32)
	baris.BackgroundTransparency = 1

	local lbl = UI.label(baris, label, 13)
	lbl.Size = UDim2.new(0.5, -6, 1, 0)

	local box = UI.input(baris, tostring(nilai), placeholder)
	box.Size = UDim2.new(0, 90, 0, 30)
	box.Position = UDim2.new(1, satuan and -140 or -90, 0.5, -15)

	if satuan then
		local s = UI.label(baris, satuan, 12, C.redup)
		s.Size = UDim2.new(0, 46, 1, 0)
		s.Position = UDim2.new(1, -46, 0, 0)
	end

	UI.tambah(induk, baris)
	return box
end

-- Saklar geser. onChange(state) boleh mengembalikan false untuk membatalkan perubahan.
function UI.switch(induk, teks, awal, onChange, warnaOn)
	local baris = Instance.new("Frame")
	baris.Size = UDim2.new(1, 0, 0, 32)
	baris.BackgroundTransparency = 1

	local lbl = UI.label(baris, teks, 14)
	lbl.Size = UDim2.new(1, -56, 1, 0)

	local track = Instance.new("TextButton")
	track.Size = UDim2.new(0, 44, 0, 24)
	track.Position = UDim2.new(1, -44, 0.5, -12)
	track.Text = ""
	track.AutoButtonColor = false
	track.BorderSizePixel = 0
	track.BackgroundColor3 = Color3.fromRGB(48, 59, 82)
	track.Parent = baris
	Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
	local trackStroke = Instance.new("UIStroke")
	trackStroke.Color = C.garis
	trackStroke.Thickness = 1
	trackStroke.Transparency = 0.45
	trackStroke.Parent = track

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = UDim2.new(0, 3, 0.5, -9)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	knob.Parent = track
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local state = awal and true or false
	local warnaNyala = warnaOn or C.aksen

	local function tampil()
		FX.tween(track, FX.CEPAT, {BackgroundColor3 = state and warnaNyala or Color3.fromRGB(52, 52, 76)})
		FX.tween(knob, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
		})
	end
	tampil()

	track.MouseButton1Click:Connect(function()
		state = not state
		tampil()
		if onChange then
			local hasil = onChange(state)
			if hasil == false then
				state = not state
				tampil()
			end
		end
	end)

	UI.tambah(induk, baris)
	return {
		set = function(v)
			state = v and true or false
			tampil()
		end,
		get = function() return state end,
	}
end

-- Baris pencarian: kotak + Cari + tombol bintang untuk membuka daftar favorit.
-- Tombol favorit per-item berada pada kartu gambar, bukan lagi di baris pencarian.
function UI.barisCari(induk, placeholder)
	local baris = Instance.new("Frame")
	baris.Size = UDim2.new(1, 0, 0, 36)
	baris.BackgroundTransparency = 1
	baris.Parent = induk

	local box = UI.input(baris, "", placeholder)
	box.Size = UDim2.new(1, -102, 1, 0)

	local btnCari = UI.tombol(baris, "Cari", C.aksen, 56, 36)
	btnCari.Position = UDim2.new(1, -96, 0, 0)

	local btnFav = UI.tombol(baris, "★", C.emasGelap, 36, 36)
	btnFav.Position = UDim2.new(1, -36, 0, 0)
	btnFav.Font = Enum.Font.GothamBold
	btnFav.TextSize = 21
	btnFav.TextColor3 = C.emas
	btnFav.BackgroundTransparency = 0.08
	btnFav.Name = "FavoriteListButton"

	-- Tombol lama dipertahankan tersembunyi agar susunan callback halaman tetap kompatibel.
	local btnTambah = Instance.new("TextButton")
	btnTambah.Name = "LegacyFavoriteButton"
	btnTambah.Size = UDim2.new(0, 0, 0, 0)
	btnTambah.Visible = false
	btnTambah.Text = ""
	btnTambah.Parent = baris

	return box, btnCari, btnFav, btnTambah
end

-- Kisi hasil berkartu yang bisa digulir
function UI.grid(induk, posY, sisaBawah)
	local f = Instance.new("ScrollingFrame")
	f.Position = UDim2.new(0, 0, 0, posY)
	f.Size = UDim2.new(1, 0, 1, -(posY + sisaBawah))
	f.BackgroundColor3 = C.kartu
	f.BorderSizePixel = 0
	f.ScrollBarThickness = 3
	f.ScrollBarImageColor3 = C.aksen2
	f.CanvasSize = UDim2.new(0, 0, 0, 0)
	f.AutomaticCanvasSize = Enum.AutomaticSize.Y
	f.Parent = induk
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 13)
	local gridStroke = Instance.new("UIStroke")
	gridStroke.Color = C.garis
	gridStroke.Thickness = 1
	gridStroke.Transparency = 0.6
	gridStroke.Parent = f

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0, UI.CELL_W, 0, UI.CELL_W + 32)
	grid.CellPadding = UDim2.new(0, 6, 0, 6)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = f

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 6)
	pad.Parent = f

	return f
end

-- Kartu hasil pencarian dengan tombol bintang pada kiri-atas gambar.
-- Bintang terisi berarti favorit; bintang outline berarti belum favorit.
function UI.kartuHasil(frame, i, item, jenisThumb, onKlik, jenisFav, onFavChanged)
	local kartu = Instance.new("TextButton")
	kartu.LayoutOrder = i
	kartu.BackgroundColor3 = C.kartuItem
	kartu.BorderSizePixel = 0
	kartu.Text = ""
	kartu.AutoButtonColor = false
	kartu.Parent = frame
	Instance.new("UICorner", kartu).CornerRadius = UDim.new(0, 12)
	FX.kartu(kartu, i)

	local stroke = Instance.new("UIStroke")
	stroke.Color = C.aksen2
	stroke.Thickness = 1.5
	stroke.Transparency = 0
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Enabled = false
	stroke.Parent = kartu

	local gambar = Instance.new("ImageLabel")
	gambar.Size = UDim2.new(1, -8, 0, UI.CELL_W - 8)
	gambar.Position = UDim2.new(0, 4, 0, 4)
	gambar.BackgroundColor3 = C.input
	gambar.BorderSizePixel = 0
	gambar.ScaleType = Enum.ScaleType.Fit
	gambar.Image = "rbxthumb://type=" .. jenisThumb .. "&id=" .. string.format("%d", item.id) .. "&w=150&h=150"
	gambar.ZIndex = 2
	gambar.Parent = kartu
	Instance.new("UICorner", gambar).CornerRadius = UDim.new(0, 8)

	local bintang = Instance.new("TextButton")
	bintang.Name = "FavoriteStar"
	bintang.Size = UDim2.new(0, 27, 0, 27)
	bintang.Position = UDim2.new(0, 8, 0, 8)
	bintang.BackgroundColor3 = C.side
	bintang.BackgroundTransparency = 0.08
	bintang.BorderSizePixel = 0
	bintang.AutoButtonColor = false
	bintang.Font = Enum.Font.GothamBold
	bintang.TextSize = 21
	bintang.ZIndex = 5
	bintang.Parent = kartu
	Instance.new("UICorner", bintang).CornerRadius = UDim.new(0, 8)
	local garisBintang = Instance.new("UIStroke")
	garisBintang.Thickness = 1
	garisBintang.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	garisBintang.Parent = bintang

	local sudahFavorit = jenisFav ~= nil and Fav.ada(jenisFav, item.id) or false
	local function gambarBintang()
		bintang.Text = sudahFavorit and "★" or "☆"
		bintang.TextColor3 = sudahFavorit and C.emas or C.redup
		garisBintang.Color = sudahFavorit and C.emas or C.garis
		garisBintang.Transparency = sudahFavorit and 0.12 or 0.45
	end
	gambarBintang()

	bintang.MouseEnter:Connect(function()
		FX.tween(bintang, FX.CEPAT, {BackgroundColor3 = C.kartu})
	end)
	bintang.MouseLeave:Connect(function()
		FX.tween(bintang, FX.CEPAT, {BackgroundColor3 = C.side})
	end)
	bintang.MouseButton1Click:Connect(function()
		if not jenisFav then return end
		sudahFavorit = Fav.toggle(jenisFav, {id = item.id, nama = item.nama})
		gambarBintang()
		if onFavChanged then
			onFavChanged(item, sudahFavorit, kartu)
		end
	end)

	local nama = UI.label(kartu, item.nama, 11, C.teks)
	nama.Size = UDim2.new(1, -8, 0, 28)
	nama.Position = UDim2.new(0, 4, 0, UI.CELL_W - 2)
	nama.TextWrapped = true
	nama.TextTruncate = Enum.TextTruncate.AtEnd
	nama.TextXAlignment = Enum.TextXAlignment.Center
	nama.TextYAlignment = Enum.TextYAlignment.Top
	nama.ZIndex = 3

	kartu.MouseButton1Click:Connect(function()
		onKlik(item, stroke)
	end)
	return kartu, stroke
end

-- Teks info di dasar halaman
function UI.info(induk, teks)
	local l = UI.label(induk, teks or "", 11, C.redup)
	l.Size = UDim2.new(1, 0, 0, 28)
	l.Position = UDim2.new(0, 0, 1, -28)
	l.BackgroundColor3 = C.kartu
	l.BackgroundTransparency = 0.12
	l.TextWrapped = true
	l.TextYAlignment = Enum.TextYAlignment.Top
	Instance.new("UICorner", l).CornerRadius = UDim.new(0, 8)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 9)
	pad.PaddingRight = UDim.new(0, 7)
	pad.PaddingTop = UDim.new(0, 4)
	pad.Parent = l
	return l
end

-- Baris tombol aksi di atas teks info
function UI.barisAksi(induk)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 34)
	f.Position = UDim2.new(0, 0, 1, -68)
	f.BackgroundTransparency = 1
	f.Parent = induk
	return f
end

----------------------------------------------------------------
-- JENDELA
----------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "AutoSapaUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Coba beberapa tempat sampai ada yang berhasil
local function coba(fn)
	local ok = pcall(fn)
	return ok and gui.Parent ~= nil
end

local terpasang = false
if gethui then
	terpasang = coba(function() gui.Parent = gethui() end)
end
if not terpasang then
	terpasang = coba(function()
		if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end
		gui.Parent = svc("CoreGui")
	end)
end
if not terpasang then
	gui.Parent = player:WaitForChild("PlayerGui")
end
print("[DoyProject] UI dipasang di: " .. tostring(gui.Parent and gui.Parent:GetFullName()))

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, W, 0, H)
main.Position = UDim2.new(0.5, -W / 2, 0.5, -H / 2)
main.BackgroundColor3 = C.bg
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 16)

local gradMain = Instance.new("UIGradient")
gradMain.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 26, 45)),
	ColorSequenceKeypoint.new(0.55, C.bg),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(17, 18, 38)),
})
gradMain.Rotation = 28
gradMain.Parent = main

local garisMain = Instance.new("UIStroke")
garisMain.Color = C.aksen2
garisMain.Thickness = 1.35
garisMain.Transparency = 0.34
garisMain.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
garisMain.Parent = main
local gradGaris = Instance.new("UIGradient")
gradGaris.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C.aksen),
	ColorSequenceKeypoint.new(0.5, C.aksen2),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(56, 189, 248)),
})
gradGaris.Parent = garisMain

local skalaMain = Instance.new("UIScale")
skalaMain.Parent = main

-- Skala jendela dari titik tengahnya (dipakai saat buka dan tutup)
function FX.animasiSkala(dari, ke, info, selesai)
	local pos = main.Position
	local w = main.Size.X.Offset
	local h = main.Size.Y.Offset

	local function atur(v)
		skalaMain.Scale = v
		main.Position = UDim2.new(pos.X.Scale, pos.X.Offset + w * (1 - v) / 2, pos.Y.Scale, pos.Y.Offset + h * (1 - v) / 2)
	end

	local nilai = Instance.new("NumberValue")
	nilai.Value = dari
	nilai.Changed:Connect(atur)
	atur(dari)

	local t = TweenService:Create(nilai, info, {Value = ke})
	t.Completed:Connect(function()
		nilai:Destroy()
		if selesai then selesai() end
	end)
	t:Play()
end

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, SIDE_W, 1, 0)
sidebar.BackgroundColor3 = C.side
sidebar.BorderSizePixel = 0
sidebar.Parent = main
local gradSidebar = Instance.new("UIGradient")
gradSidebar.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(13, 18, 34)),
	ColorSequenceKeypoint.new(1, C.side),
})
gradSidebar.Rotation = 90
gradSidebar.Parent = sidebar

local pemisah = Instance.new("Frame")
pemisah.Size = UDim2.new(0, 1, 1, 0)
pemisah.Position = UDim2.new(1, -1, 0, 0)
pemisah.BackgroundColor3 = C.aksen2
pemisah.BackgroundTransparency = 0.68
pemisah.BorderSizePixel = 0
pemisah.Parent = sidebar

local logo = Instance.new("Frame")
logo.Size = UDim2.new(1, 0, 0, HEAD_H)
logo.BackgroundTransparency = 1
logo.Parent = sidebar

local judulLogo = Instance.new("TextLabel")
judulLogo.Size = UDim2.new(1, -16, 0, 24)
judulLogo.Position = UDim2.new(0, 14, 0, 9)
judulLogo.BackgroundTransparency = 1
judulLogo.Text = "DoyProject"
judulLogo.TextColor3 = C.teks
judulLogo.Font = Enum.Font.GothamBold
judulLogo.TextSize = 19
judulLogo.TextXAlignment = Enum.TextXAlignment.Left
judulLogo.Parent = logo

do
	-- Teks judul berwarna gradasi yang bergerak pelan
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(129, 140, 248)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(192, 132, 252)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(56, 189, 248)),
	})
	grad.Offset = Vector2.new(-0.3, 0)
	grad.Parent = judulLogo
	TweenService:Create(grad, TweenInfo.new(3.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Offset = Vector2.new(0.3, 0)}):Play()
end

local subLogo = UI.label(logo, "ROBLOX TOOLKIT", 10, C.redup, Enum.Font.GothamBold)
subLogo.Size = UDim2.new(1, -16, 0, 14)
subLogo.Position = UDim2.new(0, 14, 0, 33)

-- Menu navigasi
local NAV = {
	{key = "beranda", teks = "⌂   Beranda"},
	{key = "pengaturan", teks = "⚙   Pengaturan"},
	{key = "sync", teks = "⟳   Sync"},
	{key = "vcb", teks = "⬡   Anti VCB"},
	{key = "tentang", teks = "◈   Tentang"},
}
local NAVBTN = {}
local NAVY = {}

local indikatorNav = Instance.new("Frame")
indikatorNav.Size = UDim2.new(0, 4, 0, 24)
indikatorNav.Position = UDim2.new(0, 0, 0, HEAD_H + 16 + 9)
indikatorNav.BackgroundColor3 = C.aksen2
indikatorNav.BorderSizePixel = 0
indikatorNav.ZIndex = 3
indikatorNav.Parent = sidebar
Instance.new("UICorner", indikatorNav).CornerRadius = UDim.new(1, 0)

for i, n in ipairs(NAV) do
	local y = HEAD_H + 16 + (i - 1) * 48
	NAVY[n.key] = y

	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -18, 0, 42)
	b.Position = UDim2.new(0, 9, 0, y)
	b.BackgroundColor3 = C.aksen
	b.BackgroundTransparency = 1
	b.Text = n.teks
	b.TextColor3 = C.redup
	b.Font = Enum.Font.GothamSemibold
	b.TextSize = 14
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.AutoButtonColor = false
	b.Parent = sidebar
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 12)
	pad.PaddingRight = UDim.new(0, 6)
	pad.Parent = b
	local navStroke = Instance.new("UIStroke")
	navStroke.Color = C.aksen2
	navStroke.Thickness = 1
	navStroke.Transparency = 1
	navStroke.Parent = b

	NAVBTN[n.key] = b
end

-- Referensi status pada header.
local statusHeaderText, statusHeaderDot

-- Penanda status Auto Sapa di dasar sidebar
do
	local pill = Instance.new("Frame")
	pill.Size = UDim2.new(1, -20, 0, 34)
	pill.Position = UDim2.new(0, 10, 1, -44)
	pill.BackgroundColor3 = C.kartu
	pill.BorderSizePixel = 0
	pill.Parent = sidebar
	Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 10)
	local pillStroke = Instance.new("UIStroke")
	pillStroke.Color = C.garis
	pillStroke.Thickness = 1
	pillStroke.Transparency = 0.58
	pillStroke.Parent = pill

	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 8, 0, 8)
	dot.Position = UDim2.new(0, 12, 0.5, -4)
	dot.BackgroundColor3 = Color3.fromRGB(110, 110, 135)
	dot.BorderSizePixel = 0
	dot.Parent = pill
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local dotGaris = Instance.new("UIStroke")
	dotGaris.Color = Color3.fromRGB(120, 255, 160)
	dotGaris.Thickness = 1
	dotGaris.Transparency = 1
	dotGaris.Parent = dot

	local lblPill = UI.label(pill, "Auto Sapa mati", 12, C.redup)
	lblPill.Size = UDim2.new(1, -30, 1, 0)
	lblPill.Position = UDim2.new(0, 28, 0, 0)

	local pulsa = nil
	function FX.setAktif(hidup)
		if pulsa then
			pulsa:Cancel()
			pulsa = nil
		end
		FX.tween(dot, FX.CEPAT, {BackgroundColor3 = hidup and Color3.fromRGB(120, 255, 160) or Color3.fromRGB(110, 110, 135)})
		lblPill.Text = hidup and "Auto Sapa aktif" or "Auto Sapa mati"
		FX.tween(lblPill, FX.CEPAT, {TextColor3 = hidup and C.teks or C.redup})
		if statusHeaderText then
			statusHeaderText.Text = hidup and "Status: Aktif" or "Status: Idle"
			FX.tween(statusHeaderText, FX.CEPAT, {TextColor3 = hidup and C.hijau or C.redup})
		end
		if statusHeaderDot then
			FX.tween(statusHeaderDot, FX.CEPAT, {BackgroundColor3 = hidup and C.hijau or C.redup})
		end
		if hidup then
			dotGaris.Thickness = 1
			dotGaris.Transparency = 0.2
			pulsa = TweenService:Create(dotGaris, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, -1, false), {Thickness = 5, Transparency = 1})
			pulsa:Play()
		else
			dotGaris.Transparency = 1
		end
	end
end

-- Area konten
local konten = Instance.new("Frame")
konten.Name = "Konten"
konten.Size = UDim2.new(1, -SIDE_W, 1, 0)
konten.Position = UDim2.new(0, SIDE_W, 0, 0)
konten.BackgroundTransparency = 1
konten.Parent = main

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, HEAD_H)
header.BackgroundColor3 = C.bg
header.BackgroundTransparency = 0.16
header.Parent = konten
local headerLine = Instance.new("Frame")
headerLine.Size = UDim2.new(1, -24, 0, 1)
headerLine.Position = UDim2.new(0, 12, 1, -1)
headerLine.BackgroundColor3 = C.garis
headerLine.BackgroundTransparency = 0.58
headerLine.BorderSizePixel = 0
headerLine.Parent = header

-- Brand mark kecil di header.
local brandMark = Instance.new("Frame")
brandMark.Size = UDim2.fromOffset(38, 38)
brandMark.Position = UDim2.new(0, 14, 0.5, -19)
brandMark.BackgroundColor3 = C.kartu
brandMark.BorderSizePixel = 0
brandMark.Parent = header
Instance.new("UICorner", brandMark).CornerRadius = UDim.new(0, 12)
local brandMarkStroke = Instance.new("UIStroke")
brandMarkStroke.Color = C.aksen2
brandMarkStroke.Transparency = 0.18
brandMarkStroke.Thickness = 1.5
brandMarkStroke.Parent = brandMark
local brandMarkText = UI.label(brandMark, "D", 23, C.teks, Enum.Font.GothamBlack)
brandMarkText.Size = UDim2.new(1, 0, 1, 0)
brandMarkText.TextXAlignment = Enum.TextXAlignment.Center
local brandMarkGrad = Instance.new("UIGradient")
brandMarkGrad.Color = ColorSequence.new(C.teks, C.aksen2)
brandMarkGrad.Parent = brandMarkText

local judulHalaman = UI.label(header, "DoyProject", 22, C.teks, Enum.Font.GothamBold)
judulHalaman.Size = UDim2.new(0, 250, 0, 27)
judulHalaman.Position = UDim2.new(0, 62, 0, 10)

local subJudul = UI.label(header, "Sapa  •  Emote  •  Animasi  •  Sync", 12, C.redup)
subJudul.Size = UDim2.new(0, 330, 0, 16)
subJudul.Position = UDim2.new(0, 63, 0, 39)

statusHeaderDot = Instance.new("Frame")
statusHeaderDot.Size = UDim2.fromOffset(9, 9)
statusHeaderDot.Position = UDim2.new(1, -214, 0.5, -4)
statusHeaderDot.BackgroundColor3 = C.redup
statusHeaderDot.BorderSizePixel = 0
statusHeaderDot.Parent = header
Instance.new("UICorner", statusHeaderDot).CornerRadius = UDim.new(1, 0)
statusHeaderText = UI.label(header, "Status: Idle", 13, C.redup, Enum.Font.GothamSemibold)
statusHeaderText.Size = UDim2.fromOffset(92, 24)
statusHeaderText.Position = UDim2.new(1, -199, 0.5, -12)

local btnMin = UI.tombol(header, "–", C.input, 32, 32)
btnMin.Position = UDim2.new(1, -80, 0.5, -16)
btnMin.TextSize = 18

-- Logo mini: satu-satunya elemen yang tetap terlihat saat jendela diminimalkan.
-- Logo dibuat dari UI primitives agar tidak membutuhkan asset ID eksternal.
local miniLogo = Instance.new("TextButton")
miniLogo.Name = "AutoSapaMiniLogo"
miniLogo.Size = UDim2.fromOffset(68, 68)
miniLogo.AnchorPoint = Vector2.new(0.5, 0.5)
miniLogo.Position = UDim2.new(0.5, 0, 0.5, 0)
miniLogo.BackgroundColor3 = C.side
miniLogo.Text = ""
miniLogo.AutoButtonColor = false
miniLogo.Visible = false
miniLogo.ZIndex = 50
miniLogo.Parent = gui
Instance.new("UICorner", miniLogo).CornerRadius = UDim.new(0, 19)

local miniGradient = Instance.new("UIGradient")
miniGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(37, 28, 78)),
    ColorSequenceKeypoint.new(0.55, Color3.fromRGB(20, 22, 48)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 17, 35)),
})
miniGradient.Rotation = 35
miniGradient.Parent = miniLogo

local miniStroke = Instance.new("UIStroke")
miniStroke.Color = C.aksen2
miniStroke.Thickness = 2
miniStroke.Transparency = 0.12
miniStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
miniStroke.Parent = miniLogo

local miniOrbit = Instance.new("Frame")
miniOrbit.Name = "Orbit"
miniOrbit.Size = UDim2.new(0, 45, 0, 25)
miniOrbit.Position = UDim2.new(0.5, -22, 0.5, -12)
miniOrbit.BackgroundTransparency = 1
miniOrbit.Rotation = -28
miniOrbit.ZIndex = 51
miniOrbit.Parent = miniLogo
local miniOrbitStroke = Instance.new("UIStroke")
miniOrbitStroke.Color = Color3.fromRGB(168, 85, 247)
miniOrbitStroke.Thickness = 2.2
miniOrbitStroke.Transparency = 0.12
miniOrbitStroke.Parent = miniOrbit
Instance.new("UICorner", miniOrbit).CornerRadius = UDim.new(1, 0)

local miniBubble = Instance.new("Frame")
miniBubble.Name = "SpeechBubble"
miniBubble.Size = UDim2.fromOffset(39, 34)
miniBubble.Position = UDim2.new(0.5, -19, 0.5, -17)
miniBubble.BackgroundColor3 = Color3.fromRGB(232, 230, 255)
miniBubble.BorderSizePixel = 0
miniBubble.ZIndex = 52
miniBubble.Parent = miniLogo
Instance.new("UICorner", miniBubble).CornerRadius = UDim.new(0, 11)
local miniTail = Instance.new("Frame")
miniTail.Size = UDim2.fromOffset(10, 10)
miniTail.Position = UDim2.new(0, 5, 1, -5)
miniTail.Rotation = 35
miniTail.BackgroundColor3 = Color3.fromRGB(232, 230, 255)
miniTail.BorderSizePixel = 0
miniTail.ZIndex = 51
miniTail.Parent = miniBubble
local miniHi = Instance.new("TextLabel")
miniHi.BackgroundTransparency = 1
miniHi.Size = UDim2.new(1, 0, 1, 0)
miniHi.Text = "D"
miniHi.TextColor3 = Color3.fromRGB(54, 39, 112)
miniHi.Font = Enum.Font.GothamBlack
miniHi.TextSize = 17
miniHi.ZIndex = 53
miniHi.Parent = miniBubble

local miniStar = Instance.new("TextLabel")
miniStar.BackgroundTransparency = 1
miniStar.Size = UDim2.fromOffset(22, 22)
miniStar.Position = UDim2.new(0, 2, 0, 1)
miniStar.Text = "★"
miniStar.TextColor3 = Color3.fromRGB(255, 205, 75)
miniStar.Font = Enum.Font.GothamBold
miniStar.TextSize = 18
miniStar.ZIndex = 55
miniStar.Parent = miniLogo

local miniSpark = Instance.new("TextLabel")
miniSpark.BackgroundTransparency = 1
miniSpark.Size = UDim2.fromOffset(14, 14)
miniSpark.Position = UDim2.new(1, -17, 1, -18)
miniSpark.Text = "✦"
miniSpark.TextColor3 = Color3.fromRGB(129, 140, 248)
miniSpark.Font = Enum.Font.GothamBold
miniSpark.TextSize = 13
miniSpark.ZIndex = 55
miniSpark.Parent = miniLogo

local miniScale = Instance.new("UIScale")
miniScale.Parent = miniLogo

-- Batas aman layar (memperhitungkan topbar / GUI inset Roblox).
local uiFullScale = 1
local function getSafeScreenBounds()
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
    local left, top, right, bottom = 8, 8, viewport.X - 8, viewport.Y - 8

    local ok, insetTopLeft, insetBottomRight = pcall(function()
        return svc("GuiService"):GetGuiInset()
    end)
    if ok and insetTopLeft and insetBottomRight then
        left = insetTopLeft.X + 8
        top = insetTopLeft.Y + 8
        right = viewport.X - insetBottomRight.X - 8
        bottom = viewport.Y - insetBottomRight.Y - 8
    end

    return left, top, right, bottom
end

-- Skala panel penuh agar selalu muat di area aman, lalu koreksi posisinya.
local function clampMainToScreen()
    local left, top, right, bottom = getSafeScreenBounds()
    local safeW = math.max(1, right - left)
    local safeH = math.max(1, bottom - top)
    uiFullScale = math.min(1, safeW / math.max(1, W), safeH / math.max(1, H))
    skalaMain.Scale = uiFullScale

    local absPos = main.AbsolutePosition
    local absSize = main.AbsoluteSize
    local maxX = math.max(left, right - absSize.X)
    local maxY = math.max(top, bottom - absSize.Y)
    local targetX = math.clamp(absPos.X, left, maxX)
    local targetY = math.clamp(absPos.Y, top, maxY)
    local dx, dy = targetX - absPos.X, targetY - absPos.Y

    if math.abs(dx) > 0.5 or math.abs(dy) > 0.5 then
        local p = main.Position
        main.Position = UDim2.new(
            p.X.Scale, p.X.Offset + dx,
            p.Y.Scale, p.Y.Offset + dy
        )
    end
end

-- Logo minimize juga dijaga di dalam area aman layar.
local function clampMiniLogoToScreen()
    local left, top, right, bottom = getSafeScreenBounds()
    local absPos = miniLogo.AbsolutePosition
    local absSize = miniLogo.AbsoluteSize
    local maxX = math.max(left, right - absSize.X)
    local maxY = math.max(top, bottom - absSize.Y)
    local targetX = math.clamp(absPos.X, left, maxX)
    local targetY = math.clamp(absPos.Y, top, maxY)
    local dx, dy = targetX - absPos.X, targetY - absPos.Y

    if math.abs(dx) > 0.5 or math.abs(dy) > 0.5 then
        local p = miniLogo.Position
        miniLogo.Position = UDim2.new(
            p.X.Scale, p.X.Offset + dx,
            p.Y.Scale, p.Y.Offset + dy
        )
    end
end
miniLogo.MouseEnter:Connect(function()
    FX.tween(miniScale, FX.CEPAT, {Scale = 1.07})
    FX.tween(miniStroke, FX.CEPAT, {Transparency = 0})
end)
miniLogo.MouseLeave:Connect(function()
    FX.tween(miniScale, FX.CEPAT, {Scale = 1})
    FX.tween(miniStroke, FX.CEPAT, {Transparency = 0.12})
end)

local btnClose = UI.tombol(header, "×", Color3.fromRGB(220, 53, 69), 32, 32)
btnClose.TextSize = 19
btnClose.Position = UDim2.new(1, -40, 0.5, -16)
btnClose.BackgroundColor3 = Color3.fromRGB(220, 53, 69)
local closeStroke = btnClose:FindFirstChildOfClass("UIStroke")
if closeStroke then
	closeStroke.Color = Color3.fromRGB(255, 170, 178)
	closeStroke.Transparency = 0.82
end

local isiHal = Instance.new("Frame")
isiHal.Name = "Halaman"
isiHal.Position = UDim2.new(0, 12, 0, HEAD_H)
isiHal.Size = UDim2.new(1, -24, 1, -(HEAD_H + 12))
isiHal.BackgroundTransparency = 1
isiHal.ClipsDescendants = true
isiHal.Parent = konten

-- Halaman
local HAL = {}

local function halamanGulir()
	local f = Instance.new("ScrollingFrame")
	f.Size = UDim2.new(1, 0, 1, 0)
	f.BackgroundTransparency = 1
	f.BorderSizePixel = 0
	f.ScrollBarThickness = 3
	f.ScrollBarImageColor3 = C.aksen
	f.CanvasSize = UDim2.new(0, 0, 0, 0)
	f.AutomaticCanvasSize = Enum.AutomaticSize.Y
	f.Visible = false
	f.Parent = isiHal

	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 10)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.Parent = f

	local pad = Instance.new("UIPadding")
	pad.PaddingRight = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.Parent = f
	return f
end

local function halamanBebas()
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 1, 0)
	f.BackgroundTransparency = 1
	f.Visible = false
	f.Parent = isiHal
	return f
end

HAL.beranda = halamanBebas()
HAL.utama = halamanGulir() -- halaman pengaturan Auto Sapa
HAL.emote = halamanBebas()
HAL.animasi = halamanBebas()
HAL.sync = halamanBebas()
HAL.vcb = halamanGulir()
HAL.tentang = halamanGulir()

----------------------------------------------------------------
-- HALAMAN: PENGATURAN AUTO SAPA
----------------------------------------------------------------
do
	local hal = HAL.utama

	local sk = UI.seksi(hal, "Kontrol")
	UI.switch(sk, "Auto Sapa", false, function(nyala)
		aktif = nyala
		if aktif then nyalakan() else matikan() end
		FX.setAktif(aktif)
	end, C.hijau)
	UI.catatan(sk, "Saat pemain mendekat: karakter menghadap pemain, memainkan emote terpilih " .. DURASI_EMOTE .. " detik, mengirim sapaan, lalu kembali ke arah semula.")

	local sp = UI.seksi(hal, "Pengaturan")
	local boxRadius = UI.barisInput(sp, "Radius", RADIUS, "15", "studs")
	local boxCooldown = UI.barisInput(sp, "Cooldown", COOLDOWN, "30", "detik")
	local boxJeda = UI.barisInput(sp, "Jeda antar pemain", JEDA, "3", "detik")

	boxRadius.FocusLost:Connect(function()
		local angka = tonumber(boxRadius.Text)
		if angka and angka >= 1 and angka <= 100 then
			RADIUS = angka
		else
			boxRadius.Text = tostring(RADIUS)
		end
	end)

	boxCooldown.FocusLost:Connect(function()
		local angka = tonumber(boxCooldown.Text)
		if angka and angka >= 5 and angka <= 600 then
			COOLDOWN = angka
		else
			boxCooldown.Text = tostring(COOLDOWN)
		end
	end)

	boxJeda.FocusLost:Connect(function()
		local angka = tonumber(boxJeda.Text)
		if angka and angka >= 0 and angka <= 60 then
			JEDA = angka
		else
			boxJeda.Text = tostring(JEDA)
		end
	end)

	local ps = UI.seksi(hal, "Pesan sapaan")
	UI.catatan(ps, "Kata kunci: %s = nama pemain, %map = nama game. Kosongkan untuk pesan acak.")
	local boxPesan = UI.input(ps, "", "Kosong = pesan acak")
	boxPesan.Size = UDim2.new(1, 0, 0, 34)
	UI.tambah(ps, boxPesan)
	local boxNamaGame = UI.input(ps, "", "Nama game (kosong = otomatis)")
	boxNamaGame.Size = UDim2.new(1, 0, 0, 34)
	UI.tambah(ps, boxNamaGame)

	boxPesan.FocusLost:Connect(function()
		local teks = boxPesan.Text:gsub("^%s+", "")
		teks = teks:gsub("%s+$", "")
		if #teks > 100 then
			teks = teks:sub(1, 100)
		end
		pesanKustom = teks
		boxPesan.Text = teks
	end)

	boxNamaGame.FocusLost:Connect(function()
		local teks = boxNamaGame.Text:gsub("^%s+", "")
		teks = teks:gsub("%s+$", "")
		if #teks > 80 then teks = teks:sub(1, 80) end
		namaGameManual = teks
		boxNamaGame.Text = teks
	end)

	-- Tampilkan nama game yang terdeteksi sebagai petunjuk di kolom
	task.spawn(function()
		local nama = namaMap()
		if gui.Parent and namaGameManual == "" then
			boxNamaGame.PlaceholderText = "Otomatis: " .. nama
		end
	end)

	local ws = UI.seksi(hal, "Waypoint")
	local lblWaypoint = UI.catatan(ws, "Belum diatur. Berdiri di posisi dan arah yang diinginkan, lalu tekan Set Posisi.")
	local btnSet = UI.tombol(ws, "Set Posisi", C.aksen, 0, 34)
	btnSet.Size = UDim2.new(1, 0, 0, 34)
	UI.tambah(ws, btnSet)
	UI.switch(ws, "Waypoint aktif", false, function(nyala)
		if nyala then
			if not waypointPos then
				lblWaypoint.Text = "Atur posisi dulu dengan tombol Set Posisi."
				return false
			end
			nyalakanWaypoint()
		else
			matikanWaypoint()
		end
	end, C.hijau)
	UI.catatan(ws, "Saat aktif, karakter tetap di posisi ini dan berjalan kembali kalau bergeser. Matikan untuk bergerak bebas.")

	btnSet.MouseButton1Click:Connect(function()
		local root = getRoot(player.Character)
		if not root then
			lblWaypoint.Text = "Karakter tidak ditemukan."
			return
		end
		local p = root.Position
		waypointPos = p
		waypointLook = root.CFrame.LookVector
		sedangKembali = false
		lblWaypoint.Text = string.format("Tersimpan: %.0f, %.0f, %.0f", p.X, p.Y, p.Z)
	end)
end

----------------------------------------------------------------
-- HALAMAN: EMOTE
----------------------------------------------------------------
do
	local hal = HAL.emote

	local boxCari, btnCari, btnFavList, btnFavTambah = UI.barisCari(hal, "Cari emote / ID asset")
	local hasilFrame = UI.grid(hal, 42, 74)
	local info = UI.info(hal, "Cari emote atau pilih bawaan dengan < >.")
	local aksi = UI.barisAksi(hal)

	local btnPrev = UI.tombol(aksi, "<", C.input, 32, 34)

	local lblEmote = Instance.new("TextLabel")
	lblEmote.Size = UDim2.new(1, -208, 1, 0)
	lblEmote.Position = UDim2.new(0, 38, 0, 0)
	lblEmote.BackgroundColor3 = C.input
	lblEmote.Text = emoteAktif.nama
	lblEmote.TextColor3 = C.teks
	lblEmote.Font = Enum.Font.GothamMedium
	lblEmote.TextSize = 13
	lblEmote.TextTruncate = Enum.TextTruncate.AtEnd
	lblEmote.Parent = aksi
	Instance.new("UICorner", lblEmote).CornerRadius = UDim.new(0, 8)

	local btnNext = UI.tombol(aksi, ">", C.input, 32, 34)
	btnNext.Position = UDim2.new(1, -164, 0, 0)
	local btnCoba = UI.tombol(aksi, "Coba", C.hijau, 60, 34)
	btnCoba.Position = UDim2.new(1, -126, 0, 0)
	local btnStop = UI.tombol(aksi, "Stop", C.merah, 60, 34)
	btnStop.Position = UDim2.new(1, -60, 0, 0)

	local function setInfo(teks)
		info.Text = teks
	end

	-- Teks tombol favorit: "+Fav" untuk menambah, "-Fav" jika emote terpilih sudah favorit
	local function perbaruiFavEmote()
		local sudah = emoteAktif and emoteAktif.assetId and Fav.ada("emote", emoteAktif.assetId)
		btnFavTambah.Text = sudah and "-Fav" or "+Fav"
	end

	-- Kartu terpilih (untuk sorotan)
	local strokeTerpilih = nil
	local function hapusSorotan()
		if strokeTerpilih then
			strokeTerpilih.Enabled = false
			strokeTerpilih = nil
		end
	end

	-- Emote bawaan
	local function gantiEmote(arah)
		indexEmote = indexEmote + arah
		if indexEmote > #DAFTAR_EMOTE then indexEmote = 1 end
		if indexEmote < 1 then indexEmote = #DAFTAR_EMOTE end
		emoteAktif = DAFTAR_EMOTE[indexEmote]
		lblEmote.Text = emoteAktif.nama
		perbaruiFavEmote()
		hapusSorotan()
		setInfo("Emote dipilih: " .. emoteAktif.nama)
	end

	btnPrev.MouseButton1Click:Connect(function() gantiEmote(-1) end)
	btnNext.MouseButton1Click:Connect(function() gantiEmote(1) end)

	local function kosongkanHasil()
		hapusSorotan()
		for _, c in ipairs(hasilFrame:GetChildren()) do
			if c:IsA("TextButton") then
				c:Destroy()
			end
		end
	end

	local function pilihEmoteKatalog(item, stroke)
		hapusSorotan()
		if stroke then
			stroke.Enabled = true
			strokeTerpilih = stroke
		end

		emoteAktif = {nama = item.nama, assetId = item.id}
		lblEmote.Text = item.nama
		perbaruiFavEmote()
		setInfo("Memuat emote: " .. item.nama .. "...")
		task.spawn(function()
			resolveAnimId(item.id)
			if emoteAktif.assetId == item.id then
				setInfo("Dipilih: " .. item.nama .. ". Tekan Coba untuk melihat.")
			end
		end)
	end

	local function tampilkanHasil(hasil, dariFavorit)
		for i, item in ipairs(hasil) do
			local kartu
			kartu = UI.kartuHasil(hasilFrame, i, item, "Asset", pilihEmoteKatalog, "emote", function(_, masihFavorit)
				if dariFavorit and not masihFavorit and kartu then
					kartu:Destroy()
					local masihAda = false
					for _, child in ipairs(hasilFrame:GetChildren()) do
						if child:IsA("TextButton") then masihAda = true break end
					end
					if not masihAda then setInfo("Belum ada emote favorit.") end
				end
			end)
		end
	end

	local sedangCari = false
	local function lakukanPencarian()
		if sedangCari then return end
		local kata = boxCari.Text:gsub("^%s+", "")
		kata = kata:gsub("%s+$", "")
		if #kata > 50 then kata = kata:sub(1, 50) end

		kosongkanHasil()

		-- Jika yang diketik hanya angka, anggap itu ID asset emote
		if kata:match("^%d+$") then
			tampilkanHasil({{id = tonumber(kata), nama = "Emote ID " .. kata}})
			setInfo("Memakai ID " .. kata .. ". Ketuk kartu untuk memilih.")
			return
		end

		sedangCari = true
		btnCari.Text = "..."
		setInfo(kata == "" and "Memuat emote populer..." or ("Mencari \"" .. kata .. "\"..."))

		task.spawn(function()
			local ok, hasil, adaRespons = pcall(cariEmote, kata)
			sedangCari = false
			btnCari.Text = "Cari"

			if not gui.Parent then return end

			if not ok then
				setInfo("Pencarian error: " .. tostring(hasil))
				return
			end
			if #hasil == 0 then
				if adaRespons then
					setInfo("Tidak ada emote untuk \"" .. kata .. "\". Coba kata lain (bahasa Inggris biasanya lebih banyak hasil) atau ketik ID asset.")
				else
					setInfo("Gagal menghubungi katalog (" .. (lastError ~= "" and lastError or "tanpa respons"):sub(1, 90) .. "). Ketik ID asset emote sebagai alternatif.")
				end
				return
			end

			tampilkanHasil(hasil)
			setInfo(#hasil .. " emote ditemukan. Ketuk kartu untuk memilih, lalu Coba.")
		end)
	end

	btnFavList.MouseButton1Click:Connect(function()
		kosongkanHasil()
		local daftar = Fav.daftar("emote")
		if #daftar == 0 then
			setInfo("Belum ada emote favorit. Tekan bintang pada kartu emote untuk menambahkannya.")
			return
		end
		tampilkanHasil(daftar, true)
		setInfo(#daftar .. " emote favorit. Ketuk bintang untuk menghapus dari favorit.")
	end)

	btnFavTambah.MouseButton1Click:Connect(function()
		if not (emoteAktif and emoteAktif.assetId) then
			setInfo("Pilih emote dari hasil pencarian dulu (emote bawaan tidak bisa difavoritkan).")
			return
		end
		local ditambah = Fav.toggle("emote", {id = emoteAktif.assetId, nama = emoteAktif.nama})
		perbaruiFavEmote()
		setInfo((ditambah and "Ditambahkan ke favorit: " or "Dihapus dari favorit: ") .. emoteAktif.nama .. Fav.ket())
	end)

	btnCari.MouseButton1Click:Connect(lakukanPencarian)
	boxCari.FocusLost:Connect(function(enter)
		if enter then lakukanPencarian() end
	end)

	btnCoba.MouseButton1Click:Connect(function()
		task.spawn(function()
			local ok = mainkanEmote(emoteAktif)
			if not ok and emoteAktif and not emoteAktif.kosong then
				setInfo("Emote gagal dimainkan. Coba emote lain.")
			end
		end)
	end)

	btnStop.MouseButton1Click:Connect(stopEmote)
end

----------------------------------------------------------------
-- HALAMAN: ANIMASI
----------------------------------------------------------------
do
	local hal = HAL.animasi

	local boxCariAnim, btnCariAnim, btnFavListA, btnFavTambahA = UI.barisCari(hal, "Cari paket / ID bundle")
	local hasilAnim = UI.grid(hal, 42, 74)
	local infoAnim = UI.info(hal, "Cari paket animasi (mis. ninja, zombie, robot), pilih kartu, lalu tekan Terapkan.")
	local aksi = UI.barisAksi(hal)

	local btnTerapkan = UI.tombol(aksi, "Terapkan", C.hijau, 0, 34)
	btnTerapkan.Size = UDim2.new(0.5, -3, 1, 0)
	local btnResetAnim = UI.tombol(aksi, "Reset ke bawaan", C.merah, 0, 34)
	btnResetAnim.Size = UDim2.new(0.5, -3, 1, 0)
	btnResetAnim.Position = UDim2.new(0.5, 3, 0, 0)

	local paketPilih = nil
	local strokeA = nil
	local sedangCariA = false
	local sedangMuatA = false

	local function setInfoA(teks)
		infoAnim.Text = teks
	end

	local function perbaruiFavA()
		local sudah = paketPilih and Fav.ada("anim", paketPilih.id)
		btnFavTambahA.Text = sudah and "-Fav" or "+Fav"
	end

	local function hapusSorotanA()
		if strokeA then
			strokeA.Enabled = false
			strokeA = nil
		end
	end

	local function kosongkanHasilA()
		hapusSorotanA()
		for _, c in ipairs(hasilAnim:GetChildren()) do
			if c:IsA("TextButton") then c:Destroy() end
		end
	end

	local function pilihPaket(item, stroke)
		hapusSorotanA()
		stroke.Enabled = true
		strokeA = stroke
		paketPilih = item
		perbaruiFavA()
		setInfoA("Dipilih: " .. item.nama .. ". Tekan Terapkan.")
	end

	local function tampilkanHasilA(hasil, dariFavorit)
		for i, item in ipairs(hasil) do
			local kartu
			kartu = UI.kartuHasil(hasilAnim, i, item, "BundleThumbnail", pilihPaket, "anim", function(_, masihFavorit)
				if dariFavorit and not masihFavorit and kartu then
					kartu:Destroy()
					local masihAda = false
					for _, child in ipairs(hasilAnim:GetChildren()) do
						if child:IsA("TextButton") then masihAda = true break end
					end
					if not masihAda then setInfoA("Belum ada animasi favorit.") end
				end
			end)
		end
	end

	local function lakukanPencarianA()
		if sedangCariA then return end
		local kata = boxCariAnim.Text:gsub("^%s+", "")
		kata = kata:gsub("%s+$", "")
		if #kata > 50 then kata = kata:sub(1, 50) end

		kosongkanHasilA()
		paketPilih = nil
		perbaruiFavA()

		-- Jika yang diketik hanya angka, anggap itu ID bundle animasi
		if kata:match("^%d+$") then
			tampilkanHasilA({{id = tonumber(kata), nama = "Bundle ID " .. kata}})
			setInfoA("Memakai ID bundle " .. kata .. ". Ketuk kartu untuk memilih.")
			return
		end

		sedangCariA = true
		btnCariAnim.Text = "..."
		setInfoA(kata == "" and "Memuat paket animasi populer..." or ("Mencari \"" .. kata .. "\"..."))

		task.spawn(function()
			local ok, hasil, adaRespons = pcall(Anim.cari, kata)
			sedangCariA = false
			btnCariAnim.Text = "Cari"

			if not gui.Parent then return end

			if not ok then
				setInfoA("Pencarian error: " .. tostring(hasil))
				return
			end
			if #hasil == 0 then
				if adaRespons then
					setInfoA("Tidak ada paket untuk \"" .. kata .. "\". Coba kata lain (bahasa Inggris) atau ketik ID bundle.")
				else
					setInfoA("Gagal menghubungi katalog (" .. (lastError ~= "" and lastError or "tanpa respons"):sub(1, 90) .. "). Ketik ID bundle sebagai alternatif.")
				end
				return
			end

			tampilkanHasilA(hasil)
			setInfoA(#hasil .. " paket ditemukan. Ketuk kartu untuk memilih, lalu Terapkan.")
		end)
	end

	btnFavListA.MouseButton1Click:Connect(function()
		kosongkanHasilA()
		paketPilih = nil
		perbaruiFavA()
		local daftar = Fav.daftar("anim")
		if #daftar == 0 then
			setInfoA("Belum ada animasi favorit. Tekan bintang pada kartu animasi untuk menambahkannya.")
			return
		end
		tampilkanHasilA(daftar, true)
		setInfoA(#daftar .. " paket favorit. Ketuk bintang untuk menghapus dari favorit.")
	end)

	btnFavTambahA.MouseButton1Click:Connect(function()
		if not paketPilih then
			setInfoA("Pilih paket animasi dulu.")
			return
		end
		local ditambah = Fav.toggle("anim", {id = paketPilih.id, nama = paketPilih.nama})
		perbaruiFavA()
		setInfoA((ditambah and "Ditambahkan ke favorit: " or "Dihapus dari favorit: ") .. paketPilih.nama .. Fav.ket())
	end)

	btnCariAnim.MouseButton1Click:Connect(lakukanPencarianA)
	boxCariAnim.FocusLost:Connect(function(enter)
		if enter then lakukanPencarianA() end
	end)

	btnTerapkan.MouseButton1Click:Connect(function()
		if sedangMuatA then return end
		if not paketPilih then
			setInfoA("Pilih paket animasi dulu.")
			return
		end

		local item = paketPilih
		sedangMuatA = true
		setInfoA("Memuat paket: " .. item.nama .. "...")

		task.spawn(function()
			local paket, err = Anim.muat(item.id, function(i, n)
				setInfoA("Memuat animasi " .. i .. "/" .. n .. "...")
			end)

			if not paket then
				sedangMuatA = false
				setInfoA("Gagal memuat paket: " .. tostring(err))
				return
			end

			local ok, err2 = Anim.terapkan(paket)
			sedangMuatA = false
			if ok then
				setInfoA("Diterapkan: " .. item.nama .. " (" .. Anim.ringkas(paket) .. ")")
			else
				setInfoA("Gagal menerapkan: " .. tostring(err2))
			end
		end)
	end)

	btnResetAnim.MouseButton1Click:Connect(function()
		task.spawn(function()
			local ok = Anim.reset()
			setInfoA(ok and "Animasi dikembalikan ke bawaan." or "Belum ada animasi yang diubah.")
		end)
	end)
end

----------------------------------------------------------------
-- HALAMAN: SYNC EMOTE
----------------------------------------------------------------
do
	local hal = HAL.sync

	local barisAtas = Instance.new("Frame")
	barisAtas.Size = UDim2.new(1, 0, 0, 30)
	barisAtas.BackgroundTransparency = 1
	barisAtas.Parent = hal

	local lblPilih = UI.label(barisAtas, "Pilih pemain yang ditiru", 13)
	lblPilih.Size = UDim2.new(1, -100, 1, 0)

	local btnSegarkan = UI.tombol(barisAtas, "Segarkan", C.aksen, 90, 30)
	btnSegarkan.Position = UDim2.new(1, -90, 0, 0)
	btnSegarkan.TextSize = 12

	local daftarFrame = Instance.new("ScrollingFrame")
	daftarFrame.Position = UDim2.new(0, 0, 0, 36)
	daftarFrame.Size = UDim2.new(1, 0, 1, -(36 + 74))
	daftarFrame.BackgroundColor3 = C.kartu
	daftarFrame.BorderSizePixel = 0
	daftarFrame.ScrollBarThickness = 4
	daftarFrame.ScrollBarImageColor3 = C.aksen
	daftarFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	daftarFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	daftarFrame.Parent = hal
	Instance.new("UICorner", daftarFrame).CornerRadius = UDim.new(0, 12)

	local layoutS = Instance.new("UIListLayout")
	layoutS.Padding = UDim.new(0, 4)
	layoutS.SortOrder = Enum.SortOrder.LayoutOrder
	layoutS.Parent = daftarFrame

	local padS = Instance.new("UIPadding")
	padS.PaddingTop = UDim.new(0, 6)
	padS.PaddingLeft = UDim.new(0, 6)
	padS.PaddingRight = UDim.new(0, 6)
	padS.PaddingBottom = UDim.new(0, 6)
	padS.Parent = daftarFrame

	local infoSync = UI.info(hal, "Pilih pemain, lalu tekan Mulai Sync. Emote yang dimainkan pemain itu akan ditiru.")
	local aksi = UI.barisAksi(hal)

	local btnMulaiSync = UI.tombol(aksi, "Mulai Sync", C.hijau, 0, 34)
	btnMulaiSync.Size = UDim2.new(0.5, -3, 1, 0)
	local btnStopSync = UI.tombol(aksi, "Berhenti", C.merah, 0, 34)
	btnStopSync.Size = UDim2.new(0.5, -3, 1, 0)
	btnStopSync.Position = UDim2.new(0.5, 3, 0, 0)

	local pilihanKey = nil
	local barisTerpilih = nil

	local function setInfoS(teks)
		infoSync.Text = teks
	end

	local function buatBaris(teks, urutan, key, onPilih)
		local b = Instance.new("TextButton")
		b.LayoutOrder = urutan
		b.Size = UDim2.new(1, 0, 0, 34)
		b.BackgroundColor3 = C.kartuItem
		b.Text = teks
		b.TextColor3 = C.teks
		b.Font = Enum.Font.GothamMedium
		b.TextSize = 13
		b.TextXAlignment = Enum.TextXAlignment.Left
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.AutoButtonColor = false
		b.Parent = daftarFrame
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)

		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 12)
		pad.PaddingRight = UDim.new(0, 12)
		pad.Parent = b

		if pilihanKey == key then
			b.BackgroundColor3 = C.aksen
			barisTerpilih = b
		end

		b.MouseEnter:Connect(function()
			if barisTerpilih ~= b then
				FX.tween(b, FX.CEPAT, {BackgroundColor3 = Color3.fromRGB(48, 48, 74)})
			end
		end)
		b.MouseLeave:Connect(function()
			if barisTerpilih ~= b then
				FX.tween(b, FX.CEPAT, {BackgroundColor3 = C.kartuItem})
			end
		end)
		b.MouseButton1Click:Connect(function()
			if barisTerpilih then
				FX.tween(barisTerpilih, FX.CEPAT, {BackgroundColor3 = C.kartuItem})
			end
			barisTerpilih = b
			FX.tween(b, FX.CEPAT, {BackgroundColor3 = C.aksen})
			pilihanKey = key
			onPilih()
		end)
	end

	local function bangunDaftar()
		for _, c in ipairs(daftarFrame:GetChildren()) do
			if c:IsA("TextButton") then c:Destroy() end
		end
		barisTerpilih = nil

		buatBaris("Terdekat (otomatis)", 0, "auto", function()
			Sync.setOtomatis()
			setInfoS("Dipilih: pemain terdekat (maks. 100 studs).")
		end)

		local urutan = 1
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then
				local nama = p.DisplayName
				if p.Name ~= p.DisplayName then nama = nama .. " (@" .. p.Name .. ")" end
				buatBaris(nama, urutan, p.UserId, function()
					Sync.setTarget(p)
					setInfoS("Dipilih: " .. p.DisplayName .. ". Tekan Mulai Sync.")
				end)
				urutan = urutan + 1
			end
		end

		-- Pemain yang dipilih sudah keluar
		if pilihanKey ~= nil and not barisTerpilih then
			pilihanKey = nil
		end
	end

	btnSegarkan.MouseButton1Click:Connect(bangunDaftar)

	btnMulaiSync.MouseButton1Click:Connect(function()
		if not Sync.adaPilihan() then
			setInfoS("Pilih pemain dulu.")
			return
		end
		Sync.mulai()
		setInfoS("Sync aktif: emote target ditiru. Berjalan menghentikan tiruan sementara.")
	end)

	btnStopSync.MouseButton1Click:Connect(function()
		Sync.berhenti()
		setInfoS("Sync dihentikan.")
	end)

	-- Perbarui daftar otomatis saat pemain masuk atau keluar
	Sync.konUI = {
		Players.PlayerAdded:Connect(function() task.defer(bangunDaftar) end),
		Players.PlayerRemoving:Connect(function() task.defer(bangunDaftar) end),
	}

	bangunDaftar()
end

----------------------------------------------------------------
-- HALAMAN: ANTI VCB
----------------------------------------------------------------
do
	local hal = HAL.vcb
	local URL_ANTI_VCB = "https://pastefy.app/qiJA1dKL/raw"
	local sudahDijalankan = false
	local sedangJalan = false
	local swVCB = nil

	local sk = UI.seksi(hal, "Anti VCB")
	local infoVCB = nil

	swVCB = UI.switch(sk, "Aktifkan Anti VCB", false, function(nyala)
		if sedangJalan then return false end
		if not nyala then
			infoVCB.Text = "Dinonaktifkan. Script yang sudah berjalan tetap aktif sampai kamu rejoin."
			return
		end
		if sudahDijalankan then
			infoVCB.Text = "Script sudah berjalan sebelumnya, tidak dijalankan ulang."
			return
		end

		sedangJalan = true
		infoVCB.Text = "Mengunduh dan menjalankan script..."
		task.spawn(function()
			local okGet, isi = pcall(function() return game:HttpGet(URL_ANTI_VCB) end)
			if not okGet or type(isi) ~= "string" or isi == "" then
				sedangJalan = false
				swVCB.set(false)
				infoVCB.Text = "Gagal mengunduh script: " .. tostring(isi):sub(1, 80)
				return
			end

			local fn, errLoad = loadstring(isi)
			if not fn then
				sedangJalan = false
				swVCB.set(false)
				infoVCB.Text = "Script tidak bisa dimuat: " .. tostring(errLoad):sub(1, 80)
				return
			end

			local okRun, errRun = pcall(fn)
			sedangJalan = false
			if okRun then
				sudahDijalankan = true
				infoVCB.Text = "Script sudah dijalankan. Jika tidak terlihat efeknya, script bisa saja berhenti sendiri tanpa pesan."
			else
				swVCB.set(false)
				infoVCB.Text = "Error saat menjalankan: " .. tostring(errRun):sub(1, 80)
			end
		end)
	end, C.hijau)

	infoVCB = UI.catatan(sk, "Siap dijalankan.")
	infoVCB.TextColor3 = C.teks

	local sc = UI.seksi(hal, "Catatan")
	UI.catatan(sc, "Saat ON, script Anti VCB dijalankan sekali. Script yang sudah berjalan tidak bisa dihentikan dari sini; rejoin game untuk menghentikannya.")
	UI.catatan(sc, "Isi script terenkripsi dan tidak bisa diperiksa. Jalankan hanya jika kamu percaya pada pembuatnya.")
end

----------------------------------------------------------------
-- DASHBOARD DOYPROJECT, FAVORIT, DAN TENTANG
----------------------------------------------------------------
local pilihTab -- diisi pada bagian navigasi; callback halaman memakai referensi ini.

-- Membuat panel dashboard dengan gaya gelap dan garis violet.
local function panelDashboard(parent, titleText, actionText, actionCallback)
	local panel = Instance.new("Frame")
	panel.BackgroundColor3 = C.kartu
	panel.BorderSizePixel = 0
	panel.Parent = parent
	Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)
	local stroke = Instance.new("UIStroke")
	stroke.Color = C.garis
	stroke.Transparency = 0.35
	stroke.Thickness = 1
	stroke.Parent = panel
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C.kartu:Lerp(C.aksen, 0.10)),
		ColorSequenceKeypoint.new(1, C.kartu),
	})
	gradient.Rotation = 25
	gradient.Parent = panel

	local title = UI.label(panel, titleText, 15, C.teks, Enum.Font.GothamBold)
	title.Position = UDim2.new(0, 14, 0, 10)
	title.Size = UDim2.new(1, -130, 0, 25)
	if actionText then
		local action = UI.tombol(panel, actionText, C.input, 104, 27)
		action.Position = UDim2.new(1, -116, 0, 9)
		action.TextSize = 11
		if actionCallback then action.MouseButton1Click:Connect(actionCallback) end
	end
	return panel
end

-- BERANDA: hero dan kartu favorit yang dikelompokkan berdasarkan kategori.
local refreshDashboardFavorites
 do
	local hal = HAL.beranda

	local hero = Instance.new("Frame")
	hero.Size = UDim2.new(1, 0, 0, 132)
	hero.Position = UDim2.new(0, 0, 0, 0)
	hero.BackgroundColor3 = Color3.fromRGB(36, 27, 81)
	hero.BorderSizePixel = 0
	hero.Parent = hal
	Instance.new("UICorner", hero).CornerRadius = UDim.new(0, 16)
	local heroGrad = Instance.new("UIGradient")
	heroGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(66, 42, 142)),
		ColorSequenceKeypoint.new(0.52, Color3.fromRGB(35, 28, 79)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 25, 49)),
	})
	heroGrad.Rotation = 8
	heroGrad.Parent = hero
	local heroStroke = Instance.new("UIStroke")
	heroStroke.Color = C.aksen2
	heroStroke.Transparency = 0.48
	heroStroke.Thickness = 1
	heroStroke.Parent = hero

	local avatar = Instance.new("ImageLabel")
	avatar.Size = UDim2.fromOffset(108, 108)
	avatar.Position = UDim2.new(0, 12, 0.5, -54)
	avatar.BackgroundColor3 = Color3.fromRGB(28, 24, 60)
	avatar.BorderSizePixel = 0
	avatar.ScaleType = Enum.ScaleType.Crop
	avatar.Parent = hero
	Instance.new("UICorner", avatar).CornerRadius = UDim.new(0, 13)
	local avatarStroke = Instance.new("UIStroke")
	avatarStroke.Color = Color3.fromRGB(176, 135, 255)
	avatarStroke.Transparency = 0.18
	avatarStroke.Thickness = 1.3
	avatarStroke.Parent = avatar
	task.spawn(function()
		local ok, imageUrl = pcall(function()
			return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize.Size150x150)
		end)
		if ok and avatar.Parent then avatar.Image = imageUrl end
	end)

	local welcome = UI.label(hero, "Halo, Selamat Datang!  👋", 21, C.teks, Enum.Font.GothamBold)
	welcome.Position = UDim2.new(0, 136, 0, 25)
	welcome.Size = UDim2.new(1, -154, 0, 31)
	local welcomeDesc = UI.label(hero, "Simpan emote dan paket animasi favoritmu agar mudah ditemukan kembali.", 12, Color3.fromRGB(224, 220, 255))
	welcomeDesc.Position = UDim2.new(0, 138, 0, 62)
	welcomeDesc.Size = UDim2.new(1, -160, 0, 34)
	welcomeDesc.TextWrapped = true
	welcomeDesc.TextYAlignment = Enum.TextYAlignment.Top
	local welcomeTag = UI.label(hero, "DOYPROJECT  /  FAVORITES COLLECTION", 9, Color3.fromRGB(203, 181, 255), Enum.Font.GothamBold)
	welcomeTag.Position = UDim2.new(0, 138, 1, -19)
	welcomeTag.Size = UDim2.new(1, -160, 0, 13)

	local panels = Instance.new("Frame")
	panels.Name = "FavoriteDashboardPanels"
	panels.BackgroundTransparency = 1
	panels.Position = UDim2.new(0, 0, 0, 144)
	-- Panel kategori menggunakan seluruh area konten yang tersedia.
	panels.Size = UDim2.new(1, 0, 1, -154)
	panels.Parent = hal

	local panelWidth = math.max(140, math.floor((W - SIDE_W - 72) / 2))
	local columns = panelWidth >= 360 and 4 or 2
	local gap = 7
	local cellW = math.max(58, math.floor((panelWidth - 28 - (columns - 1) * gap) / columns))
	local cellH = math.clamp(cellW + 30, 92, 126)

	local emotePanel = panelDashboard(panels, "★  Emote Favorit", "Lihat Katalog  →", function()
		if pilihTab then pilihTab("emote") end
	end)
	emotePanel.Position = UDim2.new(0, 0, 0, 0)
	emotePanel.Size = UDim2.new(0.5, -6, 1, 0)

	local animPanel = panelDashboard(panels, "★  Animasi Favorit", "Lihat Katalog  →", function()
		if pilihTab then pilihTab("animasi") end
	end)
	animPanel.Position = UDim2.new(0.5, 6, 0, 0)
	animPanel.Size = UDim2.new(0.5, -6, 1, 0)

	local function buatGrid(parent, nama)
		local scroll = Instance.new("ScrollingFrame")
		scroll.Name = nama
		scroll.Position = UDim2.new(0, 10, 0, 44)
		scroll.Size = UDim2.new(1, -20, 1, -54)
		scroll.BackgroundTransparency = 1
		scroll.BorderSizePixel = 0
		scroll.ScrollBarThickness = 3
		scroll.ScrollBarImageColor3 = C.aksen2
		scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scroll.Parent = parent

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 2)
		pad.PaddingLeft = UDim.new(0, 2)
		pad.PaddingRight = UDim.new(0, 5)
		pad.PaddingBottom = UDim.new(0, 5)
		pad.Parent = scroll

		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.fromOffset(cellW, cellH)
		grid.CellPadding = UDim2.fromOffset(gap, gap)
		grid.SortOrder = Enum.SortOrder.LayoutOrder
		grid.Parent = scroll
		return scroll
	end

	local emoteGrid = buatGrid(emotePanel, "FavoriteEmoteGrid")
	local animGrid = buatGrid(animPanel, "FavoriteAnimationGrid")

	local emoteEmpty = UI.label(emotePanel, "Belum ada emote favorit.\nTekan ☆ pada kartu di menu Emote untuk menyimpan.", 12, C.redup)
	emoteEmpty.Position = UDim2.new(0, 18, 0, 55)
	emoteEmpty.Size = UDim2.new(1, -36, 0, 60)
	emoteEmpty.TextWrapped = true
	emoteEmpty.TextXAlignment = Enum.TextXAlignment.Center
	emoteEmpty.TextYAlignment = Enum.TextYAlignment.Center

	local animEmpty = UI.label(animPanel, "Belum ada paket animasi favorit.\nTekan ☆ pada kartu di menu Animasi untuk menyimpan.", 12, C.redup)
	animEmpty.Position = UDim2.new(0, 18, 0, 55)
	animEmpty.Size = UDim2.new(1, -36, 0, 60)
	animEmpty.TextWrapped = true
	animEmpty.TextXAlignment = Enum.TextXAlignment.Center
	animEmpty.TextYAlignment = Enum.TextYAlignment.Center

	local function bersihkanGrid(grid)
		for _, child in ipairs(grid:GetChildren()) do
			if child:IsA("GuiObject") and not child:IsA("UIGridLayout") and not child:IsA("UIPadding") then
				child:Destroy()
			end
		end
	end

	local function buatKartuFavorit(grid, item, urutan, jenis, thumbType, targetTab)
		local tile = Instance.new("TextButton")
		tile.Name = "FavoriteItem_" .. tostring(item.id)
		tile.LayoutOrder = urutan
		tile.BackgroundColor3 = C.kartuItem
		tile.BorderSizePixel = 0
		tile.AutoButtonColor = false
		tile.Text = ""
		tile.Parent = grid
		Instance.new("UICorner", tile).CornerRadius = UDim.new(0, 10)
		local outline = Instance.new("UIStroke")
		outline.Color = C.garis
		outline.Transparency = 0.34
		outline.Thickness = 1
		outline.Parent = tile

		local image = Instance.new("ImageLabel")
		image.Name = "Thumbnail"
		image.Size = UDim2.new(1, -10, 1, -31)
		image.Position = UDim2.new(0, 5, 0, 5)
		image.BackgroundColor3 = C.input
		image.BorderSizePixel = 0
		image.ScaleType = Enum.ScaleType.Fit
		image.Image = "rbxthumb://type=" .. thumbType .. "&id=" .. tostring(item.id) .. "&w=150&h=150"
		image.ZIndex = 2
		image.Parent = tile
		Instance.new("UICorner", image).CornerRadius = UDim.new(0, 7)

		local name = UI.label(tile, tostring(item.nama), 10, C.teks, Enum.Font.GothamSemibold)
		name.Size = UDim2.new(1, -8, 0, 21)
		name.Position = UDim2.new(0, 4, 1, -23)
		name.TextXAlignment = Enum.TextXAlignment.Center
		name.TextTruncate = Enum.TextTruncate.AtEnd
		name.ZIndex = 3

		local star = Instance.new("TextButton")
		star.Name = "FavoriteStar"
		star.Size = UDim2.fromOffset(24, 24)
		star.Position = UDim2.new(0, 7, 0, 7)
		star.BackgroundColor3 = C.side
		star.BackgroundTransparency = 0.06
		star.BorderSizePixel = 0
		star.AutoButtonColor = false
		star.Font = Enum.Font.GothamBold
		star.Text = "★"
		star.TextSize = 18
		star.TextColor3 = C.emas
		star.ZIndex = 6
		star.Parent = tile
		Instance.new("UICorner", star).CornerRadius = UDim.new(0, 7)
		star.MouseButton1Click:Connect(function()
			Fav.toggle(jenis, {id = item.id, nama = item.nama})
		end)

		tile.MouseEnter:Connect(function()
			FX.tween(outline, FX.CEPAT, {Color = C.aksen2, Transparency = 0.05})
		end)
		tile.MouseLeave:Connect(function()
			FX.tween(outline, FX.CEPAT, {Color = C.garis, Transparency = 0.34})
		end)
		tile.MouseButton1Click:Connect(function()
			if pilihTab then pilihTab(targetTab) end
		end)
	end

	local function isiKategori(grid, items, jenis, thumbType, targetTab, emptyLabel)
		bersihkanGrid(grid)
		emptyLabel.Visible = #items == 0
		grid.Visible = #items > 0
		for i, item in ipairs(items) do
			buatKartuFavorit(grid, item, i, jenis, thumbType, targetTab)
		end
	end

	refreshDashboardFavorites = function()
		isiKategori(emoteGrid, Fav.daftar("emote"), "emote", "Asset", "emote", emoteEmpty)
		isiKategori(animGrid, Fav.daftar("anim"), "anim", "BundleThumbnail", "animasi", animEmpty)
	end

	refreshDashboardFavorites()
	Fav.onChanged = function()
		if refreshDashboardFavorites then refreshDashboardFavorites() end
	end
end

-- TENTANG: identitas script dan ringkasan modul.
do
	local about = UI.seksi(HAL.tentang, "DoyProject")
	UI.catatan(about, "DoyProject adalah toolkit Roblox dengan antarmuka dark-violet untuk mengelola sapaan otomatis, emote, paket animasi, dan sinkronisasi emote.")
	local modules = UI.seksi(HAL.tentang, "Modul")
	UI.catatan(modules, "Beranda — koleksi emote dan paket animasi favorit.\nPengaturan — radius, cooldown, pesan, serta waypoint Auto Sapa.\nSync — meniru emote pemain yang dipilih.\nAnti VCB — kontrol modul tambahan yang tersedia di script.")
	local build = UI.seksi(HAL.tentang, "Informasi")
	UI.catatan(build, "Nama aplikasi: DoyProject\nAntarmuka: Midnight Violet")
end

----------------------------------------------------------------
-- NAVIGASI & JENDELA
----------------------------------------------------------------
local PAGE = {
	beranda = "beranda",
	pengaturan = "utama",
	sync = "sync",
	vcb = "vcb",
	tentang = "tentang",
	emote = "emote",
	animasi = "animasi",
}
local JUDUL = {
	beranda = "Koleksi emote dan animasi favoritmu",
	pengaturan = "Atur radius, cooldown, pesan, dan waypoint",
	emote = "Cari dan coba emote dari katalog Roblox",
	animasi = "Cari dan terapkan paket animasi karakter",
	sync = "Tiru emote yang dimainkan pemain lain",
	vcb = "Kelola modul Anti VCB",
	tentang = "Informasi tentang DoyProject",
}
local tabAktif = nil

pilihTab = function(nama)
	local pageKey = PAGE[nama] or nama
	if nama == tabAktif then
		
		return
	end
	local pertama = tabAktif == nil
	tabAktif = nama

	for k, h in pairs(HAL) do
		if k == pageKey then
			if not h.Visible then
				h.Position = UDim2.new(0, pertama and 0 or 22, 0, 0)
				h.Visible = true
				if not pertama then
					FX.tween(h, FX.SEDANG, {Position = UDim2.new(0, 0, 0, 0)})
				end
			end
		else
			h.Visible = false
		end
	end

	local selectedNav = (nama == "emote" or nama == "animasi") and "beranda" or nama
	for k, b in pairs(NAVBTN) do
		local dipilih = k == selectedNav
		FX.tween(b, FX.CEPAT, {
			BackgroundTransparency = dipilih and 0.72 or 1,
			TextColor3 = dipilih and C.teks or C.redup,
		})
	end
	local navY = NAVY[selectedNav]
	if navY then
		FX.tween(indikatorNav, FX.SEDANG, {Position = UDim2.new(0, 0, 0, navY + 9)})
	end

	judulHalaman.Text = "DoyProject"
	subJudul.Text = JUDUL[nama] or "Roblox Toolkit"
		judulHalaman.TextTransparency = 0
end

for k, b in pairs(NAVBTN) do
	b.MouseButton1Click:Connect(function() pilihTab(k) end)
	b.MouseEnter:Connect(function()
		if b.BackgroundTransparency > 0.9 then
			FX.tween(b, FX.CEPAT, {BackgroundTransparency = 0.86})
		end
	end)
	b.MouseLeave:Connect(function()
		if b.BackgroundTransparency > 0.85 then
			FX.tween(b, FX.CEPAT, {BackgroundTransparency = 1})
		end
	end)
end
pilihTab("beranda")
FX.setAktif(aktif)

-- Minimize / restore: saat minimize, seluruh panel disembunyikan dan hanya logo mini tersisa.
local terlipat = false
local posisiJendela = main.Position
local function minimizeWindow()
    if terlipat then return end
    terlipat = true
    posisiJendela = main.Position
    miniLogo.Position = UDim2.new(
        posisiJendela.X.Scale, posisiJendela.X.Offset + W / 2,
        posisiJendela.Y.Scale, posisiJendela.Y.Offset + H / 2
    )
    btnMin.Text = "+"
    FX.animasiSkala(uiFullScale, uiFullScale * 0.08, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.In), function()
        if not gui.Parent then return end
        main.Visible = false
        skalaMain.Scale = uiFullScale
        miniLogo.Visible = true
        clampMiniLogoToScreen()
    end)
end

local function restoreWindow()
    if not terlipat then return end
    terlipat = false

    -- Kembalikan jendela dengan titik tengah mengikuti posisi logo mini terakhir.
    local p = miniLogo.Position
    posisiJendela = UDim2.new(
        p.X.Scale, p.X.Offset - W / 2,
        p.Y.Scale, p.Y.Offset - H / 2
    )

    miniLogo.Visible = false
    main.Position = posisiJendela
    main.Visible = true
    -- Hitung skala ukuran penuh dan batasi posisi sebelum animasi restore.
    clampMainToScreen()
    skalaMain.Scale = uiFullScale * 0.08
    btnMin.Text = "–"
    FX.animasiSkala(uiFullScale * 0.08, uiFullScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), function()
        -- Koreksi sekali lagi setelah animasi agar ukuran akhir tetap di area layar.
        clampMainToScreen()
    end)
end

btnMin.MouseButton1Click:Connect(minimizeWindow)

-- Drag logo mini saat jendela diminimalkan.
-- Gerakan kecil dianggap klik; gerakan lebih dari 6px dianggap drag.
miniLogo.Active = true
local miniDragging = false
local miniDragInput = nil
local miniDragStart = nil
local miniStartPos = nil
local miniMoved = false

miniLogo.InputBegan:Connect(function(input)
    if not terlipat then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        miniDragging = true
        miniDragInput = input
        miniDragStart = input.Position
        miniStartPos = miniLogo.Position
        miniMoved = false

        input.Changed:Connect(function()
            local selesai = input.UserInputState == Enum.UserInputState.End
                or input.UserInputState == Enum.UserInputState.Cancel
            if selesai and miniDragInput == input then
                local harusBuka = not miniMoved and input.UserInputState == Enum.UserInputState.End
                miniDragging = false
                miniDragInput = nil
                miniDragStart = nil
                miniStartPos = nil
                if harusBuka then
                    restoreWindow()
                end
            end
        end)
    end
end)

-- Drag lewat header atau logo (mouse & touch)
local dragging, dragStart, startPos
local function pasangDrag(frame)
	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
end
pasangDrag(header)
pasangDrag(logo)

local viewportConnection = nil
local function bindViewportSize()
    if viewportConnection then
        viewportConnection:Disconnect()
        viewportConnection = nil
    end
    local camera = workspace.CurrentCamera
    if camera then
        viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            if terlipat then
                clampMiniLogoToScreen()
            else
                clampMainToScreen()
            end
        end)
    end
end
bindViewportSize()

local pInput = UserInputService.InputChanged:Connect(function(input)
    -- Pindahkan jendela utama saat sedang dibuka.
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
        clampMainToScreen()
    end

    -- Pindahkan logo mini saat sedang minimize.
    if miniDragging and terlipat and miniDragStart and miniStartPos
        and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - miniDragStart
        if not miniMoved and delta.Magnitude >= 6 then
            miniMoved = true
        end

        if miniMoved then
            miniLogo.Position = UDim2.new(
                miniStartPos.X.Scale, miniStartPos.X.Offset + delta.X,
                miniStartPos.Y.Scale, miniStartPos.Y.Offset + delta.Y
            )

            -- Jaga agar logo tidak terseret keluar dari area aman layar.
            clampMiniLogoToScreen()
        end
    end
end)

-- Cleanup total (tombol X atau eksekusi ulang)
local function cleanup()
	aktif = false
	Anim.bersihkan()
	Sync.bersihkan()
	matikanWaypoint()
	matikan()
	stopEmote()
	pRemoving:Disconnect()
	pInput:Disconnect()
	if viewportConnection then
		viewportConnection:Disconnect()
		viewportConnection = nil
	end
	gui:Destroy()
	if getgenv then getgenv().AutoSapaCleanup = nil end
end

btnClose.MouseButton1Click:Connect(function()
	FX.animasiSkala(uiFullScale, 0, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), cleanup)
end)
if getgenv then getgenv().AutoSapaCleanup = cleanup end
print("[DoyProject] dimuat")

-- Animasi buka jendela
clampMainToScreen()
FX.animasiSkala(uiFullScale * 0.5, uiFullScale, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), function()
    clampMainToScreen()
end)
