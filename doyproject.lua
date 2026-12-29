----------------------------------------------------------------
-- DoyProject | Premium Toolkit
-- Fitur: Auto Sapa, Emote, Animasi, Grafik, Sync, Gerobak, Server
-- Jalankan langsung di executor. Aman dieksekusi ulang
-- (instance lama dibersihkan otomatis).
----------------------------------------------------------------

-- AUTO EXECUTE: tunggu map selesai dimuat sebelum script jalan
-- Isi PlaceId map kamu agar hanya jalan di map itu (0 = semua map)
local HANYA_MAP = 0

if not game:IsLoaded() then
	game.Loaded:Wait()
end
if HANYA_MAP ~= 0 and game.PlaceId ~= HANYA_MAP then
	return
end
do
	local P = game:GetService("Players")
	while not P.LocalPlayer do
		task.wait()
	end
	P.LocalPlayer:WaitForChild("PlayerGui")
end

-- Bersihkan instance lama jika script dieksekusi ulang
if getgenv and getgenv().AutoSapaCleanup then
	pcall(getgenv().AutoSapaCleanup)
end

-- Kompatibilitas executor: pakai cloneref jika tersedia
local function svc(nama)
	local s = game:GetService(nama)
	if cloneref then
		local ok, c = pcall(cloneref, s)
		if ok and c then
			return c
		end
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
-- LOADING SCREEN
----------------------------------------------------------------
do
	-- ISI LAGU DI SINI: angka ID audio Roblox (mis. "123456789") atau link .mp3
	local LAGU_LOADING = "9043887091"
	local LAMA_MINIMAL = 5 -- detik

	local TS = game:GetService("TweenService")
	local layar = Instance.new("ScreenGui")
	layar.Name = "DoyLoading"
	layar.ResetOnSpawn = false
	layar.IgnoreGuiInset = true
	layar.DisplayOrder = 1000
	if not pcall(function()
		layar.Parent = gethui and gethui() or game:GetService("CoreGui")
	end) then
		layar.Parent = player:WaitForChild("PlayerGui")
	end

	local latar = Instance.new("CanvasGroup")
	latar.AnchorPoint = Vector2.new(0.5, 0.5)
	latar.Position = UDim2.fromScale(0.5, 0.5)
	latar.Size = UDim2.fromOffset(280, 150)
	Instance.new("UICorner", latar).CornerRadius = UDim.new(0, 12)
	Instance.new("UIScale", latar).Scale = 0.85
	latar.BackgroundColor3 = Color3.fromRGB(12, 12, 15)
	latar.BorderSizePixel = 0
	latar.Parent = layar

	-- outline beranimasi: cahaya emas berputar
	local garis = Instance.new("UIStroke")
	garis.Thickness = 3
	garis.Color = Color3.new(1, 1, 1)
	garis.Parent = latar
	local gradasi = Instance.new("UIGradient")
	gradasi.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(60, 52, 40)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 232, 170)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 52, 40)),
	})
	gradasi.Parent = garis
	TS:Create(gradasi, TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 }):Play()

	local function teks(isi, ukuran, warna, font, y)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.AnchorPoint = Vector2.new(0.5, 0.5)
		t.Position = UDim2.new(0.5, 0, 0.5, y)
		t.Size = UDim2.new(1, -40, 0, ukuran + 10)
		t.Text = isi
		t.TextSize = ukuran
		t.TextColor3 = warna
		t.Font = font
		t.Parent = latar
		return t
	end
	teks("DoyProject", 38, Color3.fromRGB(218, 192, 142), Enum.Font.Merriweather, -40)
	teks("ROBLOX TOOLKIT", 12, Color3.fromRGB(172, 168, 160), Enum.Font.BuilderSansBold, -6)
	local info = teks("Memuat...", 14, Color3.fromRGB(244, 241, 234), Enum.Font.BuilderSans, 56)

	local rel = Instance.new("Frame")
	rel.AnchorPoint = Vector2.new(0.5, 0.5)
	rel.Position = UDim2.new(0.5, 0, 0.5, 30)
	rel.Size = UDim2.fromOffset(240, 8)
	rel.BackgroundColor3 = Color3.fromRGB(45, 45, 54)
	rel.BorderSizePixel = 0
	rel.Parent = latar
	Instance.new("UICorner", rel).CornerRadius = UDim.new(1, 0)
	local isiBar = Instance.new("Frame")
	isiBar.Size = UDim2.fromScale(0, 1)
	isiBar.BackgroundColor3 = Color3.fromRGB(218, 192, 142)
	isiBar.BorderSizePixel = 0
	isiBar.Parent = rel
	Instance.new("UICorner", isiBar).CornerRadius = UDim.new(1, 0)
	TS:Create(isiBar, TweenInfo.new(LAMA_MINIMAL, Enum.EasingStyle.Sine), { Size = UDim2.fromScale(0.9, 1) }):Play()

	local lagu = Instance.new("Sound")
	lagu.Name = "DoyLaguLoading"
	lagu.Volume = 0.5
	lagu.Looped = true
	lagu.Parent = game:GetService("SoundService")
	if LAGU_LOADING ~= "" then
		task.spawn(function()
			local ok, err = pcall(function()
				if LAGU_LOADING:match("^https?://") then
					writefile("DoyProject_loading.mp3", game:HttpGet(LAGU_LOADING))
					lagu.SoundId = getcustomasset("DoyProject_loading.mp3")
				else
					lagu.SoundId = "rbxassetid://" .. LAGU_LOADING
				end
				if lagu.Parent then
					lagu:Play()
				end
			end)
			if not ok then
				warn("[DoyProject] lagu loading gagal dimuat: " .. tostring(err))
			end
		end)
	end

	local mulai, ditutup = os.clock(), false
	local function tutup(sesudah)
		if ditutup then
			if sesudah then
				sesudah()
			end
			return
		end
		task.wait(math.max(0, LAMA_MINIMAL - (os.clock() - mulai)))
		ditutup = true
		info.Text = "Selesai!"
		TS:Create(isiBar, TweenInfo.new(0.3), { Size = UDim2.fromScale(1, 1) }):Play()
		TS:Create(lagu, TweenInfo.new(0.9), { Volume = 0 }):Play()
		task.wait(0.4)
		if sesudah then
			sesudah()
		end
		TS:Create(latar, TweenInfo.new(0.5), { GroupTransparency = 1 }):Play()
		TS:Create(garis, TweenInfo.new(0.5), { Transparency = 1 }):Play()
		task.wait(0.6)
		lagu:Destroy()
		layar:Destroy()
	end
	_G.DoyTutupLoading = tutup

	-- jaga-jaga: jika script berhenti di tengah jalan, layar tetap ditutup
	task.delay(25, tutup)
end

----------------------------------------------------------------
-- WHITELIST
----------------------------------------------------------------
local WL = {
	OWNER = "loyalsur6508",
	-- Username yang selalu diizinkan
	TETAP = {
		-- "contohuser",
	},
	-- Opsional: link "raw" berisi satu username per baris (mis. GitHub Gist)
	URL = "https://gist.githubusercontent.com/Peksuro/9148360bec325721372d2de247b9771b/raw/whitelist.txt",
	API = "https://api.github.com/gists/9148360bec325721372d2de247b9771b",
	NAMA_FILE = "whitelist.txt",
	FILE_TOKEN = "doyproject_token.txt", -- hanya ada di perangkat owner
	FILE = "doyproject_whitelist.txt",
	daftar = {},
}
do
	local function isi(teks)
		for nama in string.gmatch(teks, "[^\r\n]+") do
			nama = string.lower((string.gsub(nama, "%s", "")))
			if nama ~= "" then
				WL.daftar[nama] = true
			end
		end
	end

	WL.owner = string.lower(player.Name) == string.lower(WL.OWNER)

	isi(table.concat(WL.TETAP, "\n"))
	local ok, teks = pcall(function()
		return game:HttpGet(WL.URL .. "?t=" .. os.time())
	end)
	if ok then
		isi(teks)
	elseif WL.owner and readfile then
		local ada, lokal = pcall(readfile, WL.FILE)
		if ada then
			isi(lokal)
		end
	end

	if WL.owner and readfile then
		local ada, token = pcall(readfile, WL.FILE_TOKEN)
		if ada then
			WL.token = (string.gsub(token, "%s", ""))
		end
	end

	-- Ambil isi gist terbaru, terapkan satu perubahan, lalu simpan.
	-- nama = nil berarti hanya memuat daftar. Mengembalikan berhasil, pesan.
	function WL.sinkron(nama, tambah)
		local req = (syn and syn.request) or request or http_request or (http and http.request)
		if not req then
			return false, "executor tidak mendukung request()"
		end
		if not WL.token or WL.token == "" then
			return false, "token GitHub belum diisi"
		end

		local function kirim(metode, body)
			local ok, res = pcall(req, {
				Url = WL.API,
				Method = metode,
				Headers = {
					["Authorization"] = "Bearer " .. WL.token,
					["Accept"] = "application/vnd.github+json",
					["Content-Type"] = "application/json",
					["User-Agent"] = "DoyProject",
				},
				Body = body,
			})
			if not ok or type(res) ~= "table" then
				return nil, "koneksi gagal"
			end
			if res.StatusCode ~= 200 then
				return nil, "HTTP " .. tostring(res.StatusCode)
			end
			return res.Body
		end

		local body, err = kirim("GET")
		if not body then
			return false, err
		end
		local sah, data = pcall(function()
			return HttpService:JSONDecode(body)
		end)
		local file = sah and data.files and data.files[WL.NAMA_FILE]
		if not file or file.truncated then
			return false, "file " .. WL.NAMA_FILE .. " tidak terbaca"
		end

		local lama = WL.daftar
		WL.daftar = {}
		isi(file.content)
		if not nama then
			return true
		end
		WL.daftar[nama] = tambah or nil
		WL.daftar[string.lower(WL.OWNER)] = true

		local semua = {}
		for n in pairs(WL.daftar) do
			table.insert(semua, n)
		end
		table.sort(semua)
		local hasil, gagal = kirim("PATCH", HttpService:JSONEncode({
			files = { [WL.NAMA_FILE] = { content = table.concat(semua, "\n") } },
		}))
		if not hasil then
			WL.daftar = lama
			return false, gagal
		end
		return true
	end

	if not WL.owner and not WL.daftar[string.lower(player.Name)] then
		player:Kick("Username kamu tidak terdaftar di whitelist DoyProject.")
		return
	end
end

----------------------------------------------------------------
-- PENGATURAN
----------------------------------------------------------------
local RADIUS = 15
local COOLDOWN = 30
local DURASI_EMOTE = 5 -- detik emote dimainkan saat menyapa, lalu berhenti
local JEDA = 3 -- detik jeda setelah menyapa sebelum menyapa pemain berikutnya
local pesanKustom = "" -- kosong = pilih acak dari PESAN
local PESAN = {
	"Halo, %s! 👋",
	"Hai %s, salam kenal!",
	"Hei %s, apa kabar?",
}

-- Emote bawaan Roblox (animasi R15)
local DAFTAR_EMOTE = {
	{ nama = "wave", chat = "wave", animId = "rbxassetid://507770239" },
	{ nama = "point", chat = "point", animId = "rbxassetid://507770453" },
	{ nama = "cheer", chat = "cheer", animId = "rbxassetid://507770677" },
	{ nama = "laugh", chat = "laugh", animId = "rbxassetid://507770818" },
	{ nama = "dance", chat = "dance", animId = "rbxassetid://507771019", loop = true },
	{ nama = "dance2", chat = "dance2", animId = "rbxassetid://507776043", loop = true },
	{ nama = "dance3", chat = "dance3", animId = "rbxassetid://507777268", loop = true },
	{ nama = "tanpa emote", kosong = true },
}
local indexEmote = 1
local emoteAktif = DAFTAR_EMOTE[indexEmote]
local emoteSapa = DAFTAR_EMOTE[1] -- khusus Auto Sapa, terpisah dari halaman Emote

-- Pengaturan pencarian katalog
local HOSTS = { "https://catalog.roblox.com", "https://catalog.roproxy.com" }
-- Endpoint pencarian katalog. v2 memakai AssetTypeIds (61 = emote), v1 sebagai cadangan.
-- trust = true: semua hasil dianggap emote karena filter sudah menyaring.
local ENDPOINTS = {
	{ path = "/v2/search/items/details", query = "AssetTypeIds=61&limit=30", trust = true },
	{ path = "/v1/search/items/details", query = "Category=12&Subcategory=39&Limit=30", trust = true },
	{ path = "/v1/search/items/details", query = "Category=12&Limit=30", trust = false },
}

local aktif = false
local koneksi = nil
local sudahDisapa = {}
-- Mode "sapa sekali saja": daftar pernah tidak dihapus saat pemain keluar
local SEKALI = { aktif = false, pernah = {} }
local sedangDalamRadius = {}
local antrian = {} -- pemain yang menunggu giliran disapa
local dalamAntrian = {} -- penanda agar tidak masuk antrian dua kali
local sedangMenyapa = false

-- Waypoint
local waypointPos = nil -- posisi yang diatur
local waypointLook = nil -- arah hadap saat waypoint diatur
local waypointAktif = false
local konWaypoint = nil
local sedangSapa = false -- true selama proses menyapa (waypoint dijeda)
local sedangKembali = false -- true saat berjalan kembali ke waypoint
local lastCek, lastPosCek, lastPosWaktu = 0, nil, 0
local TOL_JAUH = 4 -- mulai berjalan kembali jika lebih jauh dari ini (studs)
local TOL_DEKAT = 2.5 -- dianggap sudah tiba jika lebih dekat dari ini (studs)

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
			pcall(function()
				general:SendAsync(teks)
			end)
			return
		end
	end

	local events = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
	local say = events and events:FindFirstChild("SayMessageRequest")
	if say then
		pcall(function()
			say:FireServer(teks, "All")
		end)
	end
end

-- Ambil AnimationId dari asset emote katalog
local function resolveAnimId(assetId)
	if cacheAnim[assetId] then
		return cacheAnim[assetId]
	end

	local idStr = string.format("%d", assetId)

	local function cari(objs)
		if type(objs) ~= "table" then
			return nil
		end
		for _, o in ipairs(objs) do
			if o:IsA("Animation") then
				return o.AnimationId
			end
			local d = o:FindFirstChildWhichIsA("Animation", true)
			if d then
				return d.AnimationId
			end
		end
	end

	local id
	local ok, objs = pcall(function()
		return game:GetObjects("rbxassetid://" .. idStr)
	end)
	if ok then
		id = cari(objs)
	end

	if not id then
		local ok2, model = pcall(function()
			return InsertService:LoadAsset(assetId)
		end)
		if ok2 and model then
			id = cari({ model })
		end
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
	if not e or e.kosong then
		return false
	end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then
		return false
	end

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

		local ok, track = pcall(function()
			return animator:LoadAnimation(anim)
		end)
		if ok and track then
			track.Priority = Enum.AnimationPriority.Action4
			if e.loop ~= nil then
				track.Looped = e.loop
			end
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
		local ok, berhasil = pcall(function()
			return hum:PlayEmote(e.chat)
		end)
		if ok and berhasil then
			return true
		end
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

	local ok, body = pcall(function()
		return game:HttpGet(url)
	end)
	if ok and body and body ~= "" then
		return body
	end
	return nil, err
end

-- Pencarian lewat AvatarEditorService (dari dalam game, tanpa HTTP).
-- Mengembalikan daftar hasil, atau nil + pesan error jika gagal.
local function cariViaGame(kata)
	local function adalahEmote(at, ketat)
		if at == nil then
			return not ketat
		end
		if typeof(at) == "EnumItem" then
			return at.Name == "EmoteAnimation"
		end
		return tonumber(at) == 61 or tostring(at) == "EmoteAnimation"
	end

	-- Varian 1: filter emote dari server. Varian 2: tanpa filter, disaring manual.
	local varian = {
		{ ketat = false, filter = true },
		{ ketat = true, filter = false },
	}

	local errTerakhir = "tanpa respons"
	for _, v in ipairs(varian) do
		local ok, hasilMentah = pcall(function()
			local aes = svc("AvatarEditorService")
			local params = CatalogSearchParams.new()
			params.SearchKeyword = kata
			params.IncludeOffSale = true
			if v.filter then
				params.AssetTypes = { Enum.AvatarAssetType.EmoteAnimation }
			end

			-- Nama method yang benar adalah SearchCatalog; SearchCatalogAsync sebagai cadangan
			local halaman
			local okA, r = pcall(function()
				return aes:SearchCatalog(params)
			end)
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
					table.insert(hasil, { id = id, nama = tostring(it.Name or it.name or id) })
				end
			end
			if #hasil > 0 then
				return hasil
			end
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
				local ok, data = pcall(function()
					return HttpService:JSONDecode(body)
				end)
				if ok and type(data) == "table" and type(data.data) == "table" then
					adaRespons = true
					for _, it in ipairs(data.data) do
						local adalahAsset = it.itemType == nil or it.itemType == "Asset" or it.itemType == 1
						local adalahEmote = it.assetType == 61 or (ep.trust and adalahAsset)
						if adalahEmote and it.id and not terlihat[it.id] then
							terlihat[it.id] = true
							table.insert(hasil, { id = it.id, nama = tostring(it.name or it.id) })
						end
					end
					if #hasil > 0 then
						return hasil, true
					end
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
local Fav = { emote = {}, anim = {} }
do
	local NAMA_FILE = "DoyProject_favorit.json"
	local bisaFile = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
	Fav.file = bisaFile

	local function simpan()
		if not bisaFile then
			return
		end
		pcall(function()
			writefile(NAMA_FILE, HttpService:JSONEncode({ emote = Fav.emote, anim = Fav.anim }))
		end)
	end

	local function muat()
		if not bisaFile then
			return
		end
		pcall(function()
			if not isfile(NAMA_FILE) then
				return
			end
			local data = HttpService:JSONDecode(readfile(NAMA_FILE))
			if type(data) ~= "table" then
				return
			end
			for _, k in ipairs({ "emote", "anim" }) do
				if type(data[k]) == "table" then
					for _, it in ipairs(data[k]) do
						if type(it) == "table" and tonumber(it.id) then
							table.insert(Fav[k], { id = tonumber(it.id), nama = tostring(it.nama or it.id) })
						end
					end
				end
			end
		end)
	end

	function Fav.ada(jenis, id)
		for _, it in ipairs(Fav[jenis]) do
			if it.id == id then
				return true
			end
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
			table.insert(daftar, { id = item.id, nama = item.nama })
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
			table.insert(salinan, { id = it.id, nama = it.nama })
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
	local asli = {} -- [objek Animation] = AnimationId asli
	local asliAnimate = nil
	local paketAktif = nil
	local konRespawn = nil

	local PETA = {
		{ kunci = "idle", folder = "idle", anim = { "Animation1", "Animation2" } },
		{ kunci = "walk", folder = "walk", anim = { "WalkAnim" } },
		{ kunci = "run", folder = "run", anim = { "RunAnim" } },
		{ kunci = "jump", folder = "jump", anim = { "JumpAnim" } },
		{ kunci = "fall", folder = "fall", anim = { "FallAnim" } },
		{ kunci = "climb", folder = "climb", anim = { "ClimbAnim" } },
		{ kunci = "swim", folder = "swim", anim = { "Swim" } },
		{ kunci = "swimidle", folder = "swimidle", anim = { "SwimIdle" } },
	}

	-- Endpoint HTTP cadangan untuk paket animasi (bundle)
	local ENDPOINT_ANIM = {
		{ path = "/v1/search/items/details", query = "Category=12&Subcategory=38&Limit=30", trust = true },
		{ path = "/v1/search/items/details", query = "Category=12&Limit=30", trust = false },
	}

	local function adalahBundleAnim(it, trust)
		local itemType = it.itemType
		if itemType ~= nil and itemType ~= "Bundle" and itemType ~= 2 then
			return false
		end
		if trust then
			return true
		end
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
			params.BundleTypes = { Enum.BundleType.Animations }

			local halaman
			local okA, r = pcall(function()
				return aes:SearchCatalog(params)
			end)
			if okA and r then
				halaman = r
			else
				halaman = aes:SearchCatalogAsync(params)
			end
			return halaman:GetCurrentPage()
		end)
		if not ok then
			return nil, tostring(hasilMentah):sub(1, 70)
		end

		local hasil = {}
		for _, it in ipairs(hasilMentah or {}) do
			local id = it.Id or it.id
			if id then
				table.insert(hasil, { id = id, nama = tostring(it.Name or it.name or id) })
			end
		end
		if #hasil == 0 then
			return nil, "hasil kosong"
		end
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
		if hg then
			return hg, true
		end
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
					local ok, data = pcall(function()
						return HttpService:JSONDecode(body)
					end)
					if ok and type(data) == "table" and type(data.data) == "table" then
						adaRespons = true
						for _, it in ipairs(data.data) do
							if it.id and adalahBundleAnim(it, ep.trust) and not terlihat[it.id] then
								terlihat[it.id] = true
								table.insert(hasil, { id = it.id, nama = tostring(it.name or it.id) })
							end
						end
						if #hasil > 0 then
							return hasil, true
						end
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
		if #ids > 0 then
			return ids
		end

		for _, host in ipairs(HOSTS) do
			local body = httpGet(host .. "/v1/bundles/" .. idStr .. "/details")
			if body then
				local okJ, data = pcall(function()
					return HttpService:JSONDecode(body)
				end)
				if okJ and type(data) == "table" and type(data.items) == "table" then
					for _, it in ipairs(data.items) do
						if it.id and (it.type == nil or it.type == "Asset") then
							table.insert(ids, it.id)
						end
					end
					if #ids > 0 then
						return ids
					end
				end
			end
		end
		return nil, "isi bundle tidak bisa dibaca"
	end

	-- Muat satu asset animasi dan kumpulkan semua objek Animation di dalamnya
	local function muatAnimasiAsset(assetId)
		local idStr = string.format("%d", assetId)
		local objs
		local ok, r = pcall(function()
			return game:GetObjects("rbxassetid://" .. idStr)
		end)
		if ok and type(r) == "table" then
			objs = r
		end
		if not objs then
			local ok2, model = pcall(function()
				return InsertService:LoadAsset(assetId)
			end)
			if ok2 and model then
				objs = { model }
			end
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
		if n:find("swimidle") or i:find("swimidle") then
			return "swimidle"
		end
		if n:find("swim") or i:find("swim") then
			return "swim"
		end
		if n:find("walk") or i:find("walk") then
			return "walk"
		end
		if n:find("run") or i:find("run") then
			return "run"
		end
		if n:find("jump") or i:find("jump") then
			return "jump"
		end
		if n:find("fall") or i:find("fall") then
			return "fall"
		end
		if n:find("climb") or i:find("climb") then
			return "climb"
		end
		if n:find("idle") or i:find("idle") or n:find("animation") then
			return "idle"
		end
		return nil
	end

	-- Muat paket: mengembalikan tabel {idle = {...}, walk = id, run = id, ...} atau nil + error
	function Anim.muat(bundleId, progres)
		if cachePaket[bundleId] then
			return cachePaket[bundleId]
		end

		local ids, err = daftarAsetBundle(bundleId)
		if not ids then
			return nil, err
		end

		local semua = {}
		for i, assetId in ipairs(ids) do
			if progres then
				progres(i, #ids)
			end
			for _, a in ipairs(muatAnimasiAsset(assetId)) do
				table.insert(semua, a)
			end
		end
		table.sort(semua, function(a, b)
			return a.nama < b.nama
		end)

		local paket = { idle = {} }
		for _, a in ipairs(semua) do
			local jenis = jenisAnimasi(a.nama, a.induk)
			if jenis == "idle" then
				if #paket.idle < 2 then
					table.insert(paket.idle, a.id)
				end
			elseif jenis and not paket[jenis] then
				paket[jenis] = a.id
			end
		end

		local ada = #paket.idle > 0
		for k in pairs(paket) do
			if k ~= "idle" then
				ada = true
			end
		end
		if not ada then
			return nil, "animasi di paket ini tidak bisa dibaca"
		end

		cachePaket[bundleId] = paket
		return paket
	end

	-- Ringkasan jenis animasi yang ada di paket
	function Anim.ringkas(paket)
		local daftar = {}
		for _, p in ipairs(PETA) do
			if p.kunci == "idle" then
				if #paket.idle > 0 then
					table.insert(daftar, "idle")
				end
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
				pcall(function()
					t:Stop(0)
				end)
			end
		end
		task.wait()
		animate.Disabled = false
	end

	local function setId(a, id)
		if not asli[a] then
			asli[a] = a.AnimationId
		end
		a.AnimationId = id
	end

	function Anim.terapkan(paket)
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local animate = char and char:FindFirstChild("Animate")
		if not hum or hum.Health <= 0 then
			return false, "karakter tidak ditemukan"
		end
		if hum.RigType ~= Enum.HumanoidRigType.R15 then
			return false, "hanya untuk karakter R15"
		end
		if not animate then
			return false, "script Animate tidak ada (game ini memakai animasi kustom)"
		end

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

		if diubah == 0 then
			return false, "struktur Animate tidak cocok"
		end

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

		if n > 0 and hum and animate then
			segarkan(animate, hum)
		end
		return n > 0
	end

	-- Terapkan ulang paket aktif setelah karakter respawn
	konRespawn = player.CharacterAdded:Connect(function(char)
		if not paketAktif then
			return
		end
		local paket = paketAktif
		local animate = char:WaitForChild("Animate", 10)
		if not animate then
			return
		end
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
	local target = nil -- Player yang dipilih
	local otomatis = false -- true = pilih pemain terdekat
	local sasaran = nil -- pemain yang sedang ditiru
	local berjalan = false
	local konSync = nil
	local cermin = {} -- [track target] = track milik sendiri
	local animatorTerakhir = nil
	local lastCek = 0

	local FOLDER_LOKOMOSI = {
		"idle",
		"walk",
		"run",
		"jump",
		"fall",
		"climb",
		"swim",
		"swimidle",
		"sit",
		"toolnone",
		"toolslash",
		"toollunge",
	}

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
							if n then
								set[n] = true
							end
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
			if target and target.Parent then
				return target
			end
			return nil
		end

		local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not myRoot then
			return nil
		end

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

		local ok, track = pcall(function()
			return myAnimator:LoadAnimation(a)
		end)
		if not ok or not track then
			return nil
		end

		local pr = tt.Priority
		if
			pr == Enum.AnimationPriority.Core
			or pr == Enum.AnimationPriority.Idle
			or pr == Enum.AnimationPriority.Movement
		then
			pr = Enum.AnimationPriority.Action
		end
		track.Priority = pr
		track.Looped = tt.Looped
		track:Play(0.1, 1, tt.Speed)
		pcall(function()
			track.TimePosition = tt.TimePosition
		end)
		return track
	end

	local function langkah()
		local sekarang = os.clock()
		if sekarang - lastCek < 0.15 then
			return
		end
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
			if id and not kecuali[id] and tt.IsPlaying and not (tt.Speed > 0.02 and tt.Speed < 0.06) and math.abs(tt.Speed - 0.0137) > 0.0005 and math.abs(tt.Speed - 0.0263) > 0.0005 and math.abs(tt.Speed - 0.0173) > 0.0005 and not (tt.Speed >= 4 and tt.Speed < 5) and not (tt.Speed >= 8 and tt.Speed < 9) and not (tt.Speed > 1.99 and (id == "507770453" or id == "128853357")) then
				sedangMain[tt] = true
				local saya = cermin[tt]
				if not saya then
					saya = muatCermin(myAnimator, tt, anim)
					if saya then
						cermin[tt] = saya
					end
				else
					-- Koreksi jika waktu mulai bergeser jauh dari target
					if tt.Length > 0 and math.abs(saya.TimePosition - tt.TimePosition) > 0.35 then
						pcall(function()
							saya.TimePosition = tt.TimePosition
						end)
					end
					pcall(function()
						saya:AdjustSpeed(tt.Speed)
					end)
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
		if berjalan then
			return true
		end
		if not Sync.adaPilihan() then
			return false
		end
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

-- Kecepatan putar badan (derajat per detik); makin kecil makin pelan
local KECEPATAN_PUTAR = 220

-- Putar sedikit ke arah horizontal tertentu. Mengembalikan true jika sudah menghadap.
local function putarSelangkah(look, dt)
	local root = getRoot(player.Character)
	if not root or not look or Vector3.new(look.X, 0, look.Z).Magnitude < 0.01 then
		return true
	end
	local kini = root.CFrame.LookVector
	local yaw = math.atan2(-kini.X, -kini.Z)
	local selisih = (math.atan2(-look.X, -look.Z) - yaw + math.pi) % (2 * math.pi) - math.pi
	local maks = math.rad(KECEPATAN_PUTAR) * dt
	root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, yaw + math.clamp(selisih, -maks, maks), 0)
	return math.abs(selisih) <= maks
end

-- Putar sedikit ke arah target
local function hadapKe(target, dt)
	local myRoot = getRoot(player.Character)
	local tRoot = getRoot(target.Character)
	if not (myRoot and tRoot) then
		return true
	end
	return putarSelangkah(tRoot.Position - myRoot.Position, dt)
end

-- Putar bertahap sampai menghadap arah tertentu; batal jika karakter mulai berjalan
local function putarKe(look)
	local batas = os.clock() + 1.5
	while os.clock() < batas do
		local dt = RunService.Heartbeat:Wait()
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if not hum or hum.MoveDirection.Magnitude > 0 or putarSelangkah(look, dt) then
			break
		end
	end
end

-- Berhenti berjalan (membatalkan MoveTo)
local function berhentiJalan()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = getRoot(char)
	if hum and root then
		pcall(function()
			hum:MoveTo(root.Position)
		end)
	end
end

-- Dipanggil tiap frame saat waypoint aktif: jika bergeser dari posisi, jalan kembali
local function langkahWaypoint()
	if not waypointAktif or not waypointPos or sedangSapa then
		return
	end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = getRoot(char)
	if not hum or not root or hum.Health <= 0 then
		return
	end

	local sekarang = os.clock()
	if sekarang - lastCek < 0.3 then
		return
	end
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
		task.spawn(putarKe, waypointLook)
	end
end

local function nyalakanWaypoint()
	if konWaypoint then
		return
	end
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
local namaGameManual = "" -- diisi dari UI; jika tidak kosong, dipakai persis seperti yang diketik
local function namaMap()
	if namaGameManual ~= "" then
		return namaGameManual
	end
	if cacheNamaMap then
		return cacheNamaMap
	end

	-- 1. Nama game (universe) dari API Roblox: ini judul yang tampil di halaman game
	local hosts = { "https://games.roblox.com", "https://games.roproxy.com" }
	for _, host in ipairs(hosts) do
		local body, errHttp = httpGet(host .. "/v1/games?universeIds=" .. string.format("%d", game.GameId))
		if not body then
			print("[AutoSapa] gagal ambil judul game dari " .. host .. ": " .. tostring(errHttp))
		else
			local ok, data = pcall(function()
				return HttpService:JSONDecode(body)
			end)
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
	if not humanoid then
		return
	end

	sedangSapa = true

	-- Simpan arah hadap semula, dan hentikan jalan kembali ke waypoint selama menyapa
	local rootAwal = getRoot(player.Character)
	local hadapAwal = (sedangKembali and waypointLook) or (rootAwal and rootAwal.CFrame.LookVector)
	if sedangKembali then
		berhentiJalan()
	end

	-- 1. Berputar pelan menghadap target
	local batasPutar = os.clock() + 1.5
	while aktif and target.Parent and os.clock() < batasPutar do
		if hadapKe(target, RunService.Heartbeat:Wait()) then
			break
		end
	end

	-- 2. Emote yang dipilih
	mainkanEmote(emoteSapa)
	local track = trackAktif

	-- 3. Chat sapaan
	local template = (pesanKustom ~= "" and pesanKustom) or PESAN[math.random(1, #PESAN)]
	-- Kata kunci: %map = nama game yang dimainkan, %s = nama pemain
	local teks = template:gsub("%%map", function()
		return namaMap()
	end)
	teks = teks:gsub("%%s", function()
		return target.DisplayName
	end)
	kirimChat(tostring(teks))

	-- 4. Tahan selama DURASI_EMOTE detik sambil terus menghadap target
	local selesai = os.clock() + DURASI_EMOTE
	while aktif and os.clock() < selesai do
		if not target.Parent then
			break
		end
		-- Emote dihentikan (misalnya karena kamu berjalan): akhiri sapaan
		if track and trackAktif ~= track then
			break
		end
		hadapKe(target, RunService.Heartbeat:Wait())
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
	if sedangMenyapa then
		return
	end
	sedangMenyapa = true

	task.spawn(function()
		while aktif and #antrian > 0 do
			local target = table.remove(antrian, 1)
			dalamAntrian[target.UserId] = nil

			-- Lewati jika pemain sudah pergi atau keluar dari radius
			local myRoot = getRoot(player.Character)
			local tRoot = target.Parent and getRoot(target.Character)
			if
				myRoot
				and tRoot
				and (myRoot.Position - tRoot.Position).Magnitude <= RADIUS
				and not (SEKALI.aktif and SEKALI.pernah[target.UserId])
			then
				sudahDisapa[target.UserId] = os.clock()
				SEKALI.pernah[target.UserId] = true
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
	if not myRoot then
		return
	end

	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player then
			local otherRoot = getRoot(other.Character)
			if otherRoot then
				local jarak = (myRoot.Position - otherRoot.Position).Magnitude
				local id = other.UserId

				if jarak <= RADIUS then
					if not sedangDalamRadius[id] then
						sedangDalamRadius[id] = true
						if
							not dalamAntrian[id]
							and not (SEKALI.aktif and SEKALI.pernah[id])
							and os.clock() - (sudahDisapa[id] or 0) >= COOLDOWN
						then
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
	if koneksi then
		return
	end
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
local SIDE_W = math.min(174, math.max(150, math.floor(W * 0.19)))
local HEAD_H = 60
local INNER_W = W - SIDE_W - 32

-- Tema: graphite dengan aksen champagne.
local C = {
	bg = Color3.fromRGB(17, 17, 21),
	side = Color3.fromRGB(12, 12, 15),
	kartu = Color3.fromRGB(26, 26, 32),
	kartuItem = Color3.fromRGB(37, 37, 45),
	input = Color3.fromRGB(45, 45, 54),
	garis = Color3.fromRGB(78, 74, 68),
	aksen = Color3.fromRGB(150, 122, 72),
	aksen2 = Color3.fromRGB(218, 192, 142),
	teks = Color3.fromRGB(244, 241, 234),
	redup = Color3.fromRGB(172, 168, 160),
	hijau = Color3.fromRGB(48, 122, 96),
	merah = Color3.fromRGB(162, 66, 76),
	emas = Color3.fromRGB(232, 190, 92),
	emasGelap = Color3.fromRGB(100, 78, 40),
}

----------------------------------------------------------------
-- EFEK & ANIMASI UI
----------------------------------------------------------------
local FX = {}
FX.CEPAT = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
FX.SEDANG = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
FX.BACK = TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

function FX.tween(obj, info, props)
	local t = TweenService:Create(obj, info, props)
	t:Play()
	return t
end

-- Pita cahaya miring yang menyapu sebuah lapisan berulang kali
function FX.kilap(lapisan, puncak, durasi, jeda)
	local g = Instance.new("UIGradient")
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.4, 1),
		NumberSequenceKeypoint.new(0.5, puncak),
		NumberSequenceKeypoint.new(0.6, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Rotation = 20
	g.Offset = Vector2.new(-1, 0)
	g.Parent = lapisan
	TweenService:Create(
		g,
		TweenInfo.new(durasi, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, jeda),
		{ Offset = Vector2.new(1, 0) }
	):Play()
end

-- Tombol elegan: warna pekat lembut, gradasi halus, dan garis tepi tipis
function FX.tombol(b)
	b.AutoButtonColor = false
	b.BorderSizePixel = 0
	if b.Font == Enum.Font.BuilderSansBold then
		b.Font = Enum.Font.BuilderSansMedium
	end

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(198, 202, 220))
	grad.Rotation = 90
	grad.Parent = b

	local skala = Instance.new("UIScale")
	skala.Parent = b

	local garis = Instance.new("UIStroke")
	garis.Thickness = 1
	garis.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	garis.Parent = b

	-- tepi atas lebih terang daripada bawah, seperti pantulan cahaya
	local gradGaris = Instance.new("UIGradient")
	gradGaris.Rotation = 90
	gradGaris.Transparency = NumberSequence.new(0, 0.55)
	gradGaris.Parent = garis

	-- lapisan cahaya lembut saat tombol disentuh atau ditekan
	local cahaya = Instance.new("Frame")
	cahaya.Name = "Cahaya"
	cahaya.Size = UDim2.fromScale(1, 1)
	cahaya.BackgroundColor3 = Color3.fromRGB(255, 240, 210)
	cahaya.BackgroundTransparency = 1
	cahaya.BorderSizePixel = 0
	cahaya.ZIndex = b.ZIndex
	cahaya.Parent = b
	Instance.new("UICorner", cahaya).CornerRadius = UDim.new(0, 10)

	local function terang(nilai)
		FX.tween(cahaya, FX.CEPAT, { BackgroundTransparency = nilai })
	end

	local disentuh = false

	-- tombol yang redup (tidak terpilih) mendapat garis tepi yang redup juga
	local function transparansiGaris()
		local t = b.BackgroundTransparency
		if t >= 0.99 then
			return 1
		end
		return (disentuh and 0.1 or 0.45) + t * 0.45
	end

	local function perbaruiGaris()
		FX.tween(garis, FX.CEPAT, { Transparency = transparansiGaris() })
	end

	-- warna bisa diganti kode lain kapan saja, jadi setiap perubahan diolah ulang
	local hasil
	local function warnai()
		local c = b.BackgroundColor3
		if hasil and math.abs(c.R - hasil.R) + math.abs(c.G - hasil.G) + math.abs(c.B - hasil.B) < 0.01 then
			return
		end
		hasil = c:Lerp(Color3.fromRGB(20, 20, 24), 0.42)
		garis.Color = c:Lerp(Color3.fromRGB(255, 238, 200), 0.35)
		b.BackgroundColor3 = hasil
	end
	b:GetPropertyChangedSignal("BackgroundColor3"):Connect(warnai)
	warnai()

	b:GetPropertyChangedSignal("BackgroundTransparency"):Connect(perbaruiGaris)
	garis.Transparency = transparansiGaris()

	b.MouseEnter:Connect(function()
		disentuh = true
		perbaruiGaris()
		terang(0.93)
		FX.tween(skala, FX.CEPAT, { Scale = 1.02 })
	end)
	b.MouseLeave:Connect(function()
		disentuh = false
		perbaruiGaris()
		terang(1)
		FX.tween(skala, FX.CEPAT, { Scale = 1 })
	end)
	b.MouseButton1Down:Connect(function()
		FX.tween(skala, TweenInfo.new(0.08), { Scale = 0.97 })
		terang(0.86)
	end)
	b.MouseButton1Up:Connect(function()
		FX.tween(skala, FX.CEPAT, { Scale = disentuh and 1.02 or 1 })
		terang(disentuh and 0.93 or 1)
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

	t.Focused:Connect(function()
		FX.tween(garis, FX.CEPAT, { Transparency = 0.08 })
	end)
	t.FocusLost:Connect(function()
		FX.tween(garis, FX.CEPAT, { Transparency = 0.72 })
	end)
end

-- Kartu hasil: muncul berurutan dengan efek memantul, membesar saat disentuh
function FX.kartu(k, i)
	local sk = Instance.new("UIScale")
	sk.Scale = 0.9
	sk.Parent = k

	task.delay(math.min(i, 12) * 0.035, function()
		if sk.Parent then
			FX.tween(sk, FX.BACK, { Scale = 1 })
		end
	end)
	k.MouseEnter:Connect(function()
		FX.tween(sk, FX.CEPAT, { Scale = 1.03 })
	end)
	k.MouseLeave:Connect(function()
		FX.tween(sk, FX.CEPAT, { Scale = 1 })
	end)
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
	l.Font = font or Enum.Font.BuilderSansMedium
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
	b.Font = Enum.Font.BuilderSansBold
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
	t.Font = Enum.Font.BuilderSansMedium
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
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 14)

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
	garis.Transparency = 0.55
	garis.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	garis.Parent = f

	local kilau = Instance.new("UIGradient")
	kilau.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C.aksen2),
		ColorSequenceKeypoint.new(0.45, C.garis),
		ColorSequenceKeypoint.new(1, C.aksen),
	})
	kilau.Rotation = 35
	kilau.Parent = garis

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

	local t = UI.label(f, string.upper(judul), 11, C.aksen2, Enum.Font.BuilderSansBold)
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

-- Slider geser (mouse / sentuh). onChange(nilai) dipanggil setiap nilai berubah.
function UI.barisGeser(induk, label, awal, minimum, maksimum, satuan, onChange)
	local baris = Instance.new("Frame")
	baris.Size = UDim2.new(1, 0, 0, 50)
	baris.BackgroundTransparency = 1

	local lbl = UI.label(baris, label, 13)
	lbl.Size = UDim2.new(1, -84, 0, 20)

	local angka = UI.label(baris, "", 13, C.aksen2, Enum.Font.BuilderSansBold)
	angka.Size = UDim2.new(0, 80, 0, 20)
	angka.Position = UDim2.new(1, -80, 0, 0)
	angka.TextXAlignment = Enum.TextXAlignment.Right

	-- area sentuh sengaja lebih tinggi dari garisnya supaya mudah digeser di HP
	local area = Instance.new("TextButton")
	area.Size = UDim2.new(1, -20, 0, 28)
	area.Position = UDim2.new(0, 10, 0, 22)
	area.BackgroundTransparency = 1
	area.Text = ""
	area.AutoButtonColor = false
	area.Parent = baris

	local garis = Instance.new("Frame")
	garis.Size = UDim2.new(1, 0, 0, 4)
	garis.Position = UDim2.new(0, 0, 0.5, -2)
	garis.BackgroundColor3 = Color3.fromRGB(52, 51, 58)
	garis.BorderSizePixel = 0
	garis.Parent = area
	Instance.new("UICorner", garis).CornerRadius = UDim.new(1, 0)

	local isi = Instance.new("Frame")
	isi.BackgroundColor3 = C.aksen
	isi.BorderSizePixel = 0
	isi.Parent = garis
	Instance.new("UICorner", isi).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.BorderSizePixel = 0
	knob.Parent = garis
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local nilai
	local function set(v)
		v = math.clamp(math.floor(v + 0.5), minimum, maksimum)
		if v == nilai then return end
		nilai = v
		local p = (v - minimum) / (maksimum - minimum)
		FX.tween(isi, TweenInfo.new(0.12, Enum.EasingStyle.Sine), { Size = UDim2.new(p, 0, 1, 0) })
		FX.tween(knob, TweenInfo.new(0.12, Enum.EasingStyle.Sine), { Position = UDim2.new(p, 0, 0.5, 0) })
		angka.Text = v .. (satuan and (" " .. satuan) or "")
		if onChange then onChange(v) end
	end
	set(awal)

	local function dariPosisi(x)
		if garis.AbsoluteSize.X <= 0 then return end
		local p = math.clamp((x - garis.AbsolutePosition.X) / garis.AbsoluteSize.X, 0, 1)
		set(minimum + p * (maksimum - minimum))
	end

	local sedangGeser = false
	area.InputBegan:Connect(function(input)
		local sentuh = input.UserInputType == Enum.UserInputType.Touch
		if sedangGeser or not (sentuh or input.UserInputType == Enum.UserInputType.MouseButton1) then
			return
		end
		sedangGeser = true

		-- halaman jangan ikut tergulir selama slider digeser
		local gulir = baris:FindFirstAncestorWhichIsA("ScrollingFrame")
		if gulir then gulir.ScrollingEnabled = false end
		dariPosisi(input.Position.X)

		local pindah, lepas
		pindah = UserInputService.InputChanged:Connect(function(i)
			if (sentuh and i == input) or (not sentuh and i.UserInputType == Enum.UserInputType.MouseMovement) then
				dariPosisi(i.Position.X)
			end
		end)
		lepas = UserInputService.InputEnded:Connect(function(i)
			if i == input or (not sentuh and i.UserInputType == Enum.UserInputType.MouseButton1) then
				sedangGeser = false
				if gulir then gulir.ScrollingEnabled = true end
				pindah:Disconnect()
				lepas:Disconnect()
			end
		end)
	end)

	UI.tambah(induk, baris)
	return { set = set, get = function() return nilai end }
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
	track.BackgroundColor3 = Color3.fromRGB(52, 51, 58)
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
		FX.tween(track, FX.CEPAT, { BackgroundColor3 = state and warnaNyala or Color3.fromRGB(52, 51, 58) })
		FX.tween(knob, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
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
		get = function()
			return state
		end,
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
	btnFav.Font = Enum.Font.BuilderSansBold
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
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 14)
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

	-- hanya bintang, tanpa kotak latar
	local bintang = Instance.new("TextButton")
	bintang.Name = "FavoriteStar"
	bintang.Size = UDim2.new(0, 30, 0, 30)
	bintang.Position = UDim2.new(0, 6, 0, 6)
	bintang.BackgroundTransparency = 1
	bintang.BorderSizePixel = 0
	bintang.AutoButtonColor = false
	bintang.Font = Enum.Font.BuilderSansBold
	bintang.TextSize = 25
	bintang.TextStrokeColor3 = Color3.new(0, 0, 0)
	bintang.TextStrokeTransparency = 0.4 -- agar tetap terlihat di gambar terang
	bintang.ZIndex = 5
	bintang.Parent = kartu

	-- kilau: garis putih yang menyapu bintang emas berulang kali
	local kilau = Instance.new("UIGradient")
	local emas = Color3.fromRGB(255, 185, 25)
	kilau.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, emas),
		ColorSequenceKeypoint.new(0.35, emas),
		ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(0.65, emas),
		ColorSequenceKeypoint.new(1, emas),
	})
	kilau.Rotation = 25
	kilau.Offset = Vector2.new(-1, 0)
	kilau.Parent = bintang
	TweenService:Create(
		kilau,
		TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 0.8),
		{ Offset = Vector2.new(1, 0) }
	):Play()

	local skala = Instance.new("UIScale")
	skala.Parent = bintang

	local sudahFavorit = jenisFav ~= nil and Fav.ada(jenisFav, item.id) or false
	local function gambarBintang()
		bintang.Text = sudahFavorit and "★" or "☆"
		bintang.TextColor3 = sudahFavorit and Color3.new(1, 1, 1) or C.teks
		kilau.Enabled = sudahFavorit
	end
	gambarBintang()

	bintang.MouseEnter:Connect(function()
		FX.tween(skala, FX.CEPAT, { Scale = 1.2 })
	end)
	bintang.MouseLeave:Connect(function()
		FX.tween(skala, FX.CEPAT, { Scale = 1 })
	end)
	bintang.MouseButton1Click:Connect(function()
		if not jenisFav then
			return
		end
		sudahFavorit = Fav.toggle(jenisFav, { id = item.id, nama = item.nama })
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
	local l = UI.label(induk, teks or "", 12, C.redup)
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
	terpasang = coba(function()
		gui.Parent = gethui()
	end)
end
if not terpasang then
	terpasang = coba(function()
		if syn and syn.protect_gui then
			pcall(syn.protect_gui, gui)
		end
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
main.BackgroundTransparency = 0.08 -- makin besar makin tembus pandang
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 18)

local gradMain = Instance.new("UIGradient")
gradMain.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(29, 28, 33)),
	ColorSequenceKeypoint.new(0.55, C.bg),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 20, 19)),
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
	ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 122, 72)),
})
gradGaris.Parent = garisMain

local skalaMain = Instance.new("UIScale")
skalaMain.Parent = main

-- Garis aksen bercahaya di bawah header
do
	local garisHeader = Instance.new("Frame")
	garisHeader.Size = UDim2.new(1, 0, 0, 1)
	garisHeader.Position = UDim2.new(0, 0, 0, HEAD_H - 1)
	garisHeader.BackgroundColor3 = Color3.new(1, 1, 1)
	garisHeader.BorderSizePixel = 0
	garisHeader.ZIndex = 5
	garisHeader.Parent = main

	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, C.aksen),
		ColorSequenceKeypoint.new(0.5, C.aksen2),
		ColorSequenceKeypoint.new(1, C.aksen),
	})
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Offset = Vector2.new(-0.5, 0)
	g.Parent = garisHeader

	TweenService:Create(
		g,
		TweenInfo.new(5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Offset = Vector2.new(0.5, 0) }
	):Play()
end

-- Skala jendela dari titik tengahnya (dipakai saat buka dan tutup)
function FX.animasiSkala(dari, ke, info, selesai)
	local pos = main.Position
	local w = main.Size.X.Offset
	local h = main.Size.Y.Offset

	local function atur(v)
		skalaMain.Scale = v
		main.Position =
			UDim2.new(pos.X.Scale, pos.X.Offset + w * (1 - v) / 2, pos.Y.Scale, pos.Y.Offset + h * (1 - v) / 2)
	end

	local nilai = Instance.new("NumberValue")
	nilai.Value = dari
	nilai.Changed:Connect(atur)
	atur(dari)

	local t = TweenService:Create(nilai, info, { Value = ke })
	t.Completed:Connect(function()
		nilai:Destroy()
		if selesai then
			selesai()
		end
	end)
	t:Play()
end

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, SIDE_W, 1, 0)
sidebar.BackgroundColor3 = C.side
sidebar.BackgroundTransparency = 0.25
sidebar.BorderSizePixel = 0
sidebar.Parent = main
-- radius sama dengan jendela supaya pojok kiri mengikuti lengkungannya
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 18)
local gradSidebar = Instance.new("UIGradient")
gradSidebar.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 19, 22)),
	ColorSequenceKeypoint.new(1, C.side),
})
gradSidebar.Rotation = 90
gradSidebar.Parent = sidebar

local pemisah = Instance.new("Frame")
pemisah.Size = UDim2.new(0, 1, 1, -56)
pemisah.Position = UDim2.new(1, -1, 0, 28)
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
judulLogo.Font = Enum.Font.Merriweather
judulLogo.TextSize = 19
judulLogo.TextXAlignment = Enum.TextXAlignment.Left
judulLogo.Parent = logo

do
	-- Teks judul berwarna gradasi yang bergerak pelan
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(196, 166, 110)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(246, 232, 200)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 122, 72)),
	})
	grad.Offset = Vector2.new(-0.3, 0)
	grad.Parent = judulLogo
	TweenService:Create(
		grad,
		TweenInfo.new(3.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Offset = Vector2.new(0.3, 0) }
	):Play()
end

local subLogo = UI.label(logo, "ROBLOX TOOLKIT", 10, C.redup, Enum.Font.BuilderSansBold)
subLogo.Size = UDim2.new(1, -16, 0, 14)
subLogo.Position = UDim2.new(0, 14, 0, 33)

-- Menu navigasi
local NAV = {
	{ key = "beranda", teks = "⌂   Beranda" },
	{ key = "skrip", teks = "⚡   Anti VCB" },
	{ key = "players", teks = "☻   Players" },
	{ key = "musik", teks = "♫   Musik" },
	{ key = "grafik", teks = "❄   Grafik" },
	{ key = "autosapa", teks = "👋  Auto Sapa" },
	{ key = "pengaturan", teks = "⚙   Pengaturan" },
	{ key = "movement", teks = "➤   Movement" },
	{ key = "gerobak", teks = "🛒  Gerobak" },
	{ key = "peta", teks = "⌖   Peta" },
	{ key = "pengguna", teks = "☺   Pengguna SC" },
	{ key = "larp", teks = "♦   Larping" },
	{ key = "alat", teks = "🌐   Server" },
}
table.insert(NAV, { key = "pedang", teks = "⚔   Pedang" })
if WL.owner then
	table.insert(NAV, { key = "owner", teks = "♛   Owner" })
	table.insert(NAV, { key = "whitelist", teks = "★   Whitelist" })
end
local NAVBTN = {}
local NAVY = {}

local daftarNav = Instance.new("ScrollingFrame")
daftarNav.Position = UDim2.new(0, 0, 0, HEAD_H + 8)
daftarNav.Size = UDim2.new(1, 0, 1, -(HEAD_H + 16))
daftarNav.BackgroundTransparency = 1
daftarNav.BorderSizePixel = 0
daftarNav.ScrollBarThickness = 4
daftarNav.Active = true
daftarNav.ScrollBarImageColor3 = C.aksen
daftarNav.ScrollingDirection = Enum.ScrollingDirection.Y
daftarNav.Parent = sidebar

local indikatorNav = Instance.new("Frame")
indikatorNav.BackgroundColor3 = C.aksen2
indikatorNav.BorderSizePixel = 0
indikatorNav.ZIndex = 3
indikatorNav.Parent = daftarNav
Instance.new("UICorner", indikatorNav).CornerRadius = UDim.new(1, 0)

local JARAK_NAV = 42 -- jarak tetap; menu yang tidak muat bisa digulir
indikatorNav.Size = UDim2.new(0, 3, 0, JARAK_NAV - 22)
indikatorNav.Position = UDim2.new(0, 0, 0, 9)
daftarNav.CanvasSize = UDim2.new(0, 0, 0, #NAV * JARAK_NAV)
for i, n in ipairs(NAV) do
	local y = (i - 1) * JARAK_NAV
	NAVY[n.key] = y

	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -18, 0, JARAK_NAV - 4)
	b.Position = UDim2.new(0, 9, 0, y)
	b.BackgroundColor3 = C.aksen
	b.BackgroundTransparency = 1
	b.Text = n.teks
	b.TextColor3 = C.redup
	b.Font = Enum.Font.BuilderSansMedium
	b.TextSize = 14
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.AutoButtonColor = false
	b.Parent = daftarNav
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

	b.MouseEnter:Connect(function()
		FX.tween(pad, FX.CEPAT, { PaddingLeft = UDim.new(0, 17) })
		FX.tween(navStroke, FX.CEPAT, { Transparency = 0.8 })
	end)
	b.MouseLeave:Connect(function()
		FX.tween(pad, FX.CEPAT, { PaddingLeft = UDim.new(0, 12) })
		FX.tween(navStroke, FX.CEPAT, { Transparency = 1 })
	end)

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
	pill.Visible = false -- penanda Auto Sapa di kiri bawah dihilangkan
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
		FX.tween(
			dot,
			FX.CEPAT,
			{ BackgroundColor3 = hidup and Color3.fromRGB(120, 255, 160) or Color3.fromRGB(110, 110, 135) }
		)
		lblPill.Text = hidup and "Auto Sapa aktif" or "Auto Sapa mati"
		FX.tween(lblPill, FX.CEPAT, { TextColor3 = hidup and C.teks or C.redup })
		if statusHeaderText then
			statusHeaderText.Text = hidup and "Status: Aktif" or "Status: Idle"
			FX.tween(statusHeaderText, FX.CEPAT, { TextColor3 = hidup and Color3.fromRGB(74, 222, 155) or C.redup })
		end
		if statusHeaderDot then
			FX.tween(statusHeaderDot, FX.CEPAT, { BackgroundColor3 = hidup and C.hijau or C.redup })
		end
		if hidup then
			dotGaris.Thickness = 1
			dotGaris.Transparency = 0.2
			pulsa = TweenService:Create(
				dotGaris,
				TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, -1, false),
				{ Thickness = 5, Transparency = 1 }
			)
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
header.BackgroundTransparency = 0.8
header.Parent = konten
local headerLine = Instance.new("Frame")
headerLine.Size = UDim2.new(1, -24, 0, 1)
headerLine.Position = UDim2.new(0, 12, 1, -1)
headerLine.BackgroundColor3 = C.garis
headerLine.BackgroundTransparency = 0.58
headerLine.BorderSizePixel = 0
headerLine.Parent = header

-- LOGO CHROME "D": 12 frame animasi dalam satu gambar (4 x 3, tiap frame 256 px).
-- Ditanam di script lalu dibuka lewat getcustomasset. Jika executor tidak
-- mendukung, logo huruf "D" lama tetap dipakai.
do
	local DATA = [[
iVBORw0KGgoAAAANSUhEUgAABAAAAAMACAMAAACNZOU/AAACQFBMVEURGCWbn6ianqknYmMYGiBunJ+tr9GYoKhTXGqYm6ZlaHBcYWpnbpLT1uS0utOzt8Z9gY09QUh9gY20uMUZGyDMz9vKzdg9QUc5PEMA//9/f//N0Nux1Nd8gYsBA1UZGyG9wc1///+9wc9la4L//wBsbBS+ws9fHmClpWj/AAB3DAwmXCZma4lsnmyWdJjLy6QoK0TVr9r//39pboCx57Hqu7s9QmJqqum0amr/f38/f78A/wB//39mzJn/AP8AAAD29/pFSVBlaXF1eYaFiZLn6O+lqLKUmahXWmTGyNG1ucdQU1twc3smKS/W2eUyNDrS1NqQk5s5PEOxs7tdYWt9gY1VVVWdoa5+fn49QUi9wc08PDz+/v7e4OqFi6alq8YUFRoaHCKpqapnZ2nGy+NFSE8eICZlbIUICQ6Wl5dRVFooKCpHR0pGSU+co8ZFSE9laHBWV3e6u7xGSU8yNTo6OnYxNDo5PEJ8g6VlaXBlaXEmKC5YW2NRVFp/f7FFSE9QVFkyNDplaHBGSU9RVFplaG90eYYAAP8pKVB4eow5PENVVapRVFmEiJEmKS9xdXoVGBgmKC9laHAnKS9XW2R1eYVwc3poaJaEiJJ0eYUmKS8xNTp1eYVHTGR2e4dYW2NVfX1wc3pRVFpYWmSGiZHKysyJio+Wl65XWmOFiZEyNDpwdHtXW2N2eoVwdHvU1dU5PEMAAH+FiJKUnMKlqLE+QUemqbJdYWmFiJKVmaUyNDo4O0I5Oky8w+SlqLE4O0Nw2fhjAAAAwHRSTlManl4JXA0SJBfRmGX+GudaYVehoqFdn6FyAQLODtEDzKACYHIBBM4IBQECByQGEgf/CQKcBQb/BAMCBAECBQEA/v3+/v7+/v7+/v79/v7+/f7+/f7+/gT+BP3+BQH+/v7+/gUI/tP+/v4J0woMrf5M0goIcdEES9H+rXFM064FjyuuLixxT3IBBxJLA02tri4OLJDQcq3TBtHRji1Q/i+vBqyPLy8JERBNTpBxj5FRB64Ccf4u0azSjS5wjhL/0itekN6WAAEAAElEQVR42uz9+5scxZUujDZScxM2e/AwA7P32Mx+9t7f7G/2c75z9jnfj+c8WREZGRmZEVmR16rKqm6pSk03rRtC1m2EkIUQYIFBIATYSDaYiz22YGxhm7EHsPnXzlqRmdXVrQvd1a0qMcplLCShbtUba613rRWXtWasWmqp5Y6VmXoJaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaaqmlJoBaQHr1EtT6rwmgllpqqQngzpPLV+o1uJPlqy/ucAI4aj2k72Qa+/LLw/GdjH/BurPxb99+OJ+5kwkALOAD8phlvX7n2sCdjX/B+uQO1/8n8uLsl3dwCfCp9bR87A6OAZ9aD4g7Gf926+k7Gn/H2kH1w//fmTuWAKyeJeVj5+9cC2ihBzx8J+P/WNzZ+t9BgzH1/x+CADq9k3kQPIJceGdKzzqsB+fvaPzB4Oqdi3+7dVoHD8/csQQAFHgyDvR7+zt3qgXssy4FwYFW707Ff876Igh2dO5k/cdaX4J/35kEYC1YB2WfnNh+pxoAxEAS6BP772T8oP//MXen4l+wNNFkZm7mDiUAyAH2kmX63ut3rAcgA8oddy7+zityWZyy7lz9P0RIfMD6pzuVAKzeWRpotmBNMQbsvkYm+tdLsqTus+5ckXFgt6wf3rH4CdVk4zuhW0sArVIOjRBxz/zOwq1fgL20r37y0mSdzprrVLLnesGnc+jnPz+EMtepludQ69ZEwN5ZFci3F3ZPwfQ6q+XnIIeGVtBrrZJb9hl6H9Il+s7k8e/+Qeda/KBxXIA5q7MK/DmQW7QEn/YuqBQZoHfLCaBE2encPRLr7rnnnr//+5Hou/vu3XcXK1N9lVmAfSjnjHGM/sctMcK77aWAf/fWJ4Gd3bvvBvgF7tGE457/BLLtPw1l239a9WU/r0iwtb116OcG/g/2bOHnmklJEL196/G3OoViC73/9re/vXHStftaFfdWggQuwJZ92k+tGaqD9gTwb8cPDh+/MP/f3pwdbhAmDxn0d4NsnQ/MSIgARy7su+UEcBM5fPjw8yhvHhypTZ8/jHLzrHkL3NI6K4N+9JdtncnGgBc/fvFF8/8XX2TuWvnXp4088MADM7+CPws/e/PNp5+7NQtgXSa6b08cf7EGHz+9IoAWYKIVXDa16eFVco0FzG1VrXQ51312/8TxP/e7Av0DDzz95psPFPjfNPiffwD+85sj2B96FOTw9jXf4D8bA9g8D5wlRMf0krX/FhPAwvvvf+fVV98/ceLVu+66699Aih//DX/lupERl8GvXn311bfeev99qiiF/5/YcerAI2fOnD9//syZqwdO7Tjx/vtvvfqd1T78XzeVE1zI837q3WV9/9Yq/Mv3AdtbJ94v0SeJ7/seyOOPd1HgV7tAnvw9+P9OwwI7GWPZOzasGKVCEkGuPnLgvRMn3n/rO99ZswBzm8Hf2v8FGZBbj793ChV74v1XEf9df/0Pf/u3/+ANBdAnHKXdBuQ/ARv4jrKVQhNAEYRcvQrwD5w6ZVbg1Vc/3jL81tmcDOQtxw+B5sSr33n/vR1vAX6wgX9IuoX+UVD/Cd+1C1cAVX//XT8B3du2XSyAJEYOoPmD/aMD3fXqW6vIYPwVaN13hcSBvffyf2/dUgLoLLwpBIBJU6pUxqI2T3wvbDqNUhynGYaecQS0AzcyK6BKocVKpEAJNmORe/9fQO7/yXfv/faeQ8VH2fPjcbcLLhCyRLp82609DO7sf17hZ7eVbQMA1+Wg/3B+iL9chflmswmUgKtgfMFlRtAY7GI57AwWIMIFuP/+n/xk7tu7XzLJ2y/27BlvAXrWSRnoxN82d0s9oLP9sBTUuDQsQ2T0bwxgxAKcJlJBYrwgKj0AESuKppOC0PLLufuX+wH//X+Y+8UvOxX+MR3gHw8Dfv9W69/q7T8tZcFnhQ27PBl1AMA/3zSa9wsegAUwHkCHYvAbC4hczu+/H03gT9/+5Us/L/6GPZ3x9D8ryYDaD1lHb20G0LIOEx3kxRqAQgtL5gUPNEH3Xb/Ue2ntpcnDD1mGToAZAmYKLngGLlGSJPgDj+6596MPL2AgGC8fAgLQAfe23eIqsGU9T/NcKgOLUqABCPS7MA14vDk/D36A+v/zg/6uJ58sEoCdO3EtsgI8JgXtMka2uVkAg9/8+G1YAOMEu1tjEkDAm9vm9txi/I+i/oWxZCEgDhgmLAPBfDME59/VNomPvUbKNUDarBaBA38mpQD+u59F/f/2+2M5wEE5Cf2DnM51nKJHA/7CAYAFEL8HtI8OsMvkfzsLtWer0Q/rw7YJkGAFHDnELMBd9/77a3iQ89vdY+mfkEFqi9c2tABj7AEsAAPEwZKOCVWMKeQydG9EB6Aw3q04f8ZGBNYJuBLSA3B2Ywe4aF1MHA0D4M+SaNsLr4xHggvWc6kO3OZd/3KLi8BD1ikFrpYTYYM2mZ2ZTP/JJ5/c5T/44J8fbz7+4IPg/pX/r5J21wOSaBrAaABoM7AguCIc44jX5X+z7admAcYwgGOpHjBnm3VrCQD1L8nSQBNJbZah/ofW7bpFumOsHxWejRiAsXlMDMyfMRZgWKM0AIPfB/y/RgrsjIH/FaEHbnjXL271JkDH2iGDfhCTVGEIoJWhG3JvFyuws5TiJ6zgfr4LswLkRvg6yAKQODnaPfwuRERYAVyKf9v2gmX9fWecAEAGgtF7bzUBYLKh4zhAITTikTK5UEXt
Zb6bDYNelfyyBB1cAU33l430+/2lAO2Icd9Dtyjcgd911wtFSbgxtew7RXUQOe17b3UK0Hn5USlyDRILm/um2nOf3AXaffDPKA+iIANU3lC4BAeMYeLaAthz0C9kCcxI0ijxIG8OvQSDKPzrrrueRfBzGyUAigRw17/c6ggIpnYakoBAo/5ZO4JqyKg6Mg6AUW2FA3auRDyDzcflAmMQwdLS0mAwQAOgtpuEzQK+BwXk3/71tnH0b71C9RILk3utW78AiH9g7J+5iH8Y2oHVIRSs4v6SCYD7ME/cBfjtJ9IYwBcmEGh0AMBdxEFwgWb3b9/d+AKA/gUJhEvf//ktPwXoWTOXNIk1WMAgkK7HmV3k9hXmiK0VcP/EJsEAfL8PWh9K6QqwkjyE4skrNlT8+9/eX56YbACKUHHAHP+eCVwGmo1z3HONIQ1SvNlto/8DAzz45wcrBsCtwCdHCaDb9DMwm6VR9OUCDJY0Ue0Qykdkwa7vNZP7OxvFf9Q6qHTAmt69txx/z7Iu6RgZEPRPQLNRkf8VAZBXUbDMejDJxY0Sx2k2Q0yRfb7TTkkeGwMKjAEEcRoVJFhsqd7/3YWN4p/r7QX8meN/+9brv2NdPh8Toz8tIt93K/eHII/M/+TvQcxitIsfIfY3m12/CyVS02/vfEIggRZSOYBCB3A8LIi6TviX7wwrrvWHZQoEwBX7/i0nAGMBAckDEwWW8ihMytJ+VIpav/iHhwkNDNLB0moHWHEDMCXPKZ0AkmJ3x8JMz2ScGyOA+b+59Q6wYL1+KZYk0EADOUl583Hc8ykSgMcL+fODfnkgAMIhwrki+Bqp8Id+N/ETVz0wM2NtoOfjjLS1BgLw9txy/ut1rNfPQx0YmBigVddrs2FdD1k+AjfgcQ2wtMM9MrM56Ed4EgLen2u92gAGQaySefhjSALgBdGOzuUN6f+CQAIEFzp068/+gJ7PaxIsmQUAvYXcJD8F4GukWywAYuMZFeJngmAGvQTeUIWDQX/FAXAXhUOZbP9m5ss5q7dOA+gdfVSRQCaM33PrCcAIcKAhQQgDMZ83pz9Jhbg6EUMBZ3aaatA3Oc/gWrsfDIZGgEtQbKRiGuAqOfvK+lfAoiqHEsDzJnMf/IMjBPSYEwEKfcJ3msbtcRNo3jGC5wDFb3rdZsMXgSmbsG4wodOsnK5+Wv2sxN9wzC56JmZfBvytdQKito7BAcJfTAS/df5IQQGYBmTN0Gi/WxyHhSGGehPvm7gzaiA1fReMH5w/j5EBVsCP0EBs+06hf+AAqJZObkz/QIBO15vERQAMzBfR/mOQQLP5ZunqxgTWilPg3/lECgsQm7NAKYAIdWDyv5EVkFFYGkCScNemBw7iY991yKfWV8KOtfRZ935r90QIwLpyUQrcCtA51F6NEPVeWf9Q5puOx51E94MAyx0dj+ob60hIBIe/RHvQKinJ0vMSbovzh9ebBl1RKQlcMJ17J+MA1iPH05QgAdBU7ITwNu+sOQzEoAd5r9do2nFM4v9XTEDpaDFXLl2q8BtriM1KaHANHVNe4gcX4Cw9//l688AvMprHSICTIYDvwYpLgYQWQy5IfAfVv0b7BRL8oentskVeYNX60iWzAKjvGBekJEEsCnRa4ceamNEz69V/5xElYh05iT+Zm0Atq3eJCFQa0JkWnmPOACrQpfKNCzgFoe+ESBEDAVx8+NKlK4+cPv3Jjjc+SQ0LGEsIjDPEAcm88us9ztuMXjm2XgdQmYbPEfkTIwCrNxtD2QGaAypUq5Q+4gI+dxiE9qCvAaueBTmJgj+ZhYJYYzVNRkwgiGlSfi1yAJNnDq7v08iIyCBpJMm3J2IAR2esc4upbU6CbPsJd76x1v0LaWL4/1n6szgXeBHm5OzJY8cwYcUVMEonsowG6EpgSxUFmCiQROL8qXfX9YGIS2TMIQJOBj/WJjOESvzQkAtJfo3uR6zA8ziFZAn+5LGTxw4ahRoLwCQavl7KIplAW4jjtN1sDDnATc88ZALc1+NnUJZz0P+EMiD0HgKkg/AFSX0TAa5dAacoaz3wfyj9Z48dHK1QXvjNT3+jMHBBZDS7yjkYALG98suAAngkzlyw1tHrpPdeRHNNQ9f/yaQIYB98uRbEEBch1LmuBzQ9Rw2KAwOSH7iw5jvMzJw3ByqQERETBDVGBFJmAbAKkExyeeTCfuvrrje0ejSKiQ4bnE/qQWDPuu+CYLZIn7Dtf9715xtYP1Dgt554QsTCTsmBC88WuPcVN7ZbX81cBcvHjFApqXUONQWkATnlTRM5kQLBdeK9C3Nfmwjuo5EWudfw+cQcYD8ygCgSWmrzxo2lyc0fo0/fV+EvFuDCzMzFYAB2LymEEk3yIj9Oy0QYrAfwFxfcv1b/ItJEew0eTQz/Oev1V2xlksDU3undkAAxD9z5rW9BpPi4RH+utfJE7qM//CmiEqNjnBtPAllFAa48gttaX0cB1I1lwOZd/23rRxPKAGAFLsdmNzzWREQ3gE8HeFgALL+3IKaZHsoMSK/4BLMXIQUiCg/XMT82G2vKq0wn8cK2OD6z5+uc8YiiUF45jSj79qQMAMLSV2lmP4EHwW7zhuHvSShmc5GKvcUn7Zmidntvplj8+6yXj+QyJ5QpWEncHisooPx2YdIFCiCnWrj1eBP8veNuKqUMGwn73xOLgEetrxYhe5EE/qfc7g3933EFBsn35wr4veITz8x8rzi+OnIRS5+MIv5S0gp/E+pqnh6feenmu6Gg/ww5xmlwNbnHAJCav4LXG5EBXP+GFtCAGPCtJ4R66wcIe9SRywdxc39/f2YDfIgAeV5sEWRhQQENj7cTRq6enbt5IXD0LFCoCNoO509ZrUkRAKz72TPotVDNabt73QXgca4H8Gf2vvV/3/hU7bzG01AbgwApV4BVQQC3xDMBhUDvxrg6rWfzCPCrRoOJ/+fEDMBasO77VnnR6/c3Un+z637rZ8D+P7lxZvLoVWmu1ag8QO83FGj7Vfqc+H6Unnn5pqVgx9rLc6VtcID0f1qTlIMEswBJIG1LbhQBOT4DsO+ybrihdelMTFKb0VhXDEDUCv6uz75e/zHTFPTvRGSS+H9sHQTVGgpwmzdigKbJAdldNzi/NIzw74kfIQUU4JFToyILNFmAm5IvfmMtzN2EivdmMY3jrsPdSRKA8V6I7uZI13XD64CHAAFljab/fuOPBdz++RmIISxiJMirFSiCoDk84m6k5JWbJqNnaETkANLQjNw7QQM4an2YmgzgCfvJ+eumgN7v3SfQPrZ9/4ZJHOA/fBVInzFGV4KgqPJgcAHeBhd4+sZZYK9z0oVQpGHJXDLRrjj7rWO5VPjMJU+Vun7422WnQrr/ZnXmbpS+WK1HwOVZFFGdV/iLEGAuB3CXfZ3+r9qQRg8AP9MTxX/UeggZgIif/WznLvf6GyD+zm+lJLoxfpC7rY/+povX5IK4MH9wgLRyAMdzI1uQwzf5FJ1XbFvQWIQOtydLAJ1z1jFJBe7oamqvxR46kRSQ3wbko5vVML191i8PGA/gzAQBwA/EUVRCxQqAb3z2/A2R7bcuMSZ1DBxM892TNYD7ntiZIQF8y/9z8xrlN5o7/9n+2c/yFFjp726M/5zVuXyEZJEduWQYBGS1G4pBIIIK4aEbruGCdcLNqJae01B6kgSI7PUQeH6Rt5Pk2n2gZhsqIEG++/e9m9j/fuuXXx0hdsTafIifFCHAnKR4bpbRxcPWoRt+iEdsWwYkdBwaTBb/UesBaisi5M+EbTevEwF3uTtTkbN/s/bcbHPqbsvaBsUOY0SXGQD8X5UO0HCSKFNk729u5AB7rBNYQ5DMcdyfvT3hDKC3hwiW4/k2EFCxdeFUfuv7wuxw64Wv2cQ5Z/32vkWiIsUSqomBDxSAFlCeLXRZxuSs1bpuJdibm5UJzQMbwkUc//1EDaBjvbvTz57AjcAn/7zW/x9v/v5bO7/1MyLuv7n6cXX2z2jhKttXJgiao4GVfRXHY3aG
+K/v/60H0ogFhEISIvNfTBQ/kM+vbUXRYSFrc8qD7/l5cyDcdCAltX8mc8h/v+5+0sKMlpFtezbqv3QCOxyGAKZs+fkN8G/vPK8ZC7QK58NYf3/i+Bmk6Kiw1F1DgE0H/P+fxc8Ivd/6/908M9n9C2v3tjBhPItzOYyBvNwJgDLKzig5dv0FWNj/JqVt+KK249jxSxs6yNiKnZBjikm82kly11m5/RCGQP4M06M82Du3DlL65XsxYVT6Lp6XI35YUeaVBtBwXKro59cvhO+zvkhcyEH8+QZfIv9iTZgBfupzinXAziebq8+AH/f9nf/8zxD/2Fzn65cRqqkcUl2fk9gwIBYOVSVsCmlFH7J+/r3rfGnrrGQJrL/rNDy9+NsJ428995NMYcDCY8hw2BsA9P+473htlxIhvt7/Af+zsYZY6ieIv0iDV0IA6D+l9PB1c6BW61miuNaah06ydHzCBICPgxIF3or26jnVPTD4Z77pP+67mABJfpf1tXEJIsQ2z6MRl3HZOQC+JdZBjiGBEEKgOHm9QNpqfSUIt4lIfccRZG7CBNBpnT1BlTC7d7QZ4jWwygpspoAAci3fXd+N1tektmngdmVeMYBYsYCGn0r1ycnrfKee9TDzch3A395QSx/8zwnr/+4/vNU2rx93un7xWSH+mYuA/q7f//M/2+Jn6V33rqdZZc+aDWw1iDwRi5IABXWHMcWjUj19/a87rUJIgKECcKJg34TtH0Lgm1wpzPREbHeru6Ae/NPmTZ+7aSqy9VzP7oH+Awr4Q1oxACxBZkIARtYu6P/j610N7llfCE8GWnh45tybNP7dnZ9+l8nUqKu96gag/6S/y3WpSNX6Hil3rBf/NpTUp8MyUMiUGwZomBDI7IPX+UZHrU/yiP8M2aLpE7pnwgQABdzTMoIkEDXWNW1RvOIiMKeMplRqfXrPurRyyPpIaEWXFViAYQBDAay0APiHEUVnr9P49bzwhAkATYcErfXdndzKneDfMd9mSAC/b86P6P/x3/9+57f++QlIAO7BGm89cjJQalk1VWwCCj63T81OSEEBjND3T0K5tFYOiJAFObHnm44Knpt4b+zOs++oyLyOJ2LVlXCX+9zHI8AXv7+ez3TUevdgINUydWxdVgFYBybDJBDw/+56X3iAdFUQx1HoOTL4cNL6xx2YiNrY50TgW4zyNYj3ePNJFx//Ymlg/WBd3wl89y6PxD4LhluhQrIiA8AQKBT71XW4dAdhHgZLP3SYtCddAljWvoUzEcvQXCX3hk8gksSlGVgwCcgL63zS0bM+opqqZdm0hwwAQTAprlhgEJCUnnzd+t7qL7pKfKbjQHlJGMbxh5N2gB/efc8fIdPLsp3uzvIqeGECD7rut+x//hYR37lnnU9azlkHNbWXpcNyIUoGoHgtqsTvS6HWXA2d61nv5W4CMQMKRq8p43cnTgD3WTtUxLDRkyS8Ej+B4I+9LsAw6L3r25fCc3Ut7WUyz5ABqhDgriSBUrxz8PXVHt6zTmnGg1inXuiHsZ48AVoLnaciZptWV55JgbrFexjTFs7+mbC37fnP6/tOe74PDCADHq3kAJA/hVUIbFKRvQBMOcIBc0et9yUNbaQZCICU2p2JE8B+6yqLINsHA2Ar/V04Z1AZ0DSOr+5eb1rWsn7xCnoAAQaoUgBwAV7eMoR/wRrHM1ZrZQX2zX0QczcGmoGUo6n0Z/dN3AD2WP8fN3F3IgHsKn0fM6Durp07oTAQJN227kZ1261XjtAM8Eek8H/TPmq4Fwr4JT04iv+H++Z2xAo3AKSCBJDpz62J58ALrR2KucYBiNsuHwBDHtAG62c7U5m+efc6CbC133rgCMmW85CVW8EmCYqaw81lRVV8YQR/a//cB5omeIXUdbjHgingB7MVeISLPYJWPQPEqJClRD2w/s80NwcMIAa8rSsCEJQWDGAoMCOKzIy0Cphb+B//KqXHgCdsL2wkInvuljcEuTZwdw4rHxYA/N32+YrA70ioAOLnN6STV85DDgAxoKqDsfmUO1/trTWYRAZY8X/rtOZJTLSOPO55mpy0Jl4Ew4q/7bkuAwJwmyPvIJ/caT9hP0Hk6Y3Z5KwN+JucFARgms+ZSyGGBRoR4F+5Ud25z/pEMw/PjlLuJAm5eNZqTcEB9kamORQlUXvYA4Bj5w9mwyd70drIE91ZyYABIAaWEQC+bXUrDDwgEjS+PBL+rQ8C5uFDCjsM3VBf/GoK+DvWDtuNcBso5aUD4IPoKgCojzf2me7y6IDzuNoGARPIqgNxKANzGh/eU6XUnR9b35HCYzJNbbyKCK7y7uQJAOA91YQUQCmhkhX/b+NLGagALm7I/uHTB3YKdaBhgCIDAA8Iq7118AB15I1fDFEeiN0uPiZK/cSF2vHq5ckHAKvVegZPPLAn1OND94cA8M9AACKXn3Q2MLHnhz0rYHKZhsAAadVAk7LhlYiGK+nxEfyQ/zoiIDHJHJ7w+NIU+A/wL4K3QwqgJGuvtLzD38qAAD77aANTS6GkmbXpsgAGKHfWUf/mmfQQ/5Ed/7uIgS3r6QMBa5KlWEvuRJ4bXJkGfhDbj7AHIuWjDoABwCZy8d2NTG2d+4F1VzcN2m5cJACixF+9tYtyKp767VD/b0nhuCRNn+BOs+HZ7ludH1mTJ4De3ia3M+yQNsTfNucfgubxxd6GfLLXml1ielmFUAcPDcBmXccJ8YhlvsEgC/rjXLkCVzT3sL1CHPnM93IyHQewnsGWEEAAO4d7ILt27XLtJ4AACHnD2tDIroXZgAUD6nGSjrTQTfBllDljjwiVTyH+3S3r473g/2kAFYDwPeaxI5fPWdPAv8h5BhHAXiEAYICI0dSmufxiYxkQMGCG+Flc6R/7jlYeMA8RQJCn8Fy5tc96Wga2Q4JYExX60bzUVzrTWADrdeVjCpDR9ggBuDufSG07F5c25mZz37f+jRPNWE7kcAEYHjAVR4yMUPLHVyFU/mfL2vYOEQ7HRHHnPCQAXdf9tfXzKRCAtZhwm2VZSQCFEUSGAGJ5ccNV2Syhy4HyFKmSYLCAyDMNJkwVQKTe+0trT8+6+4pmroAEUFMwN4fG5MqnR6dCAH7RD4l5Q//nuyAAUFvII52N4yfLOe26Mq1yAFgAH/CHeL0CGEDmz/wSt4w/JjpyaICtyVgYJZE4PpUACPqPXBtzYBGNdANjGRJALE91NjasYt+sjpfj1GOk4n/svOs5zbLDBCQV8VPWAkSAp8kS1D+g/lxwz4ak4fj2njUVoYxBwsOUO0oAjIonbCDADeLvWB9zW8aMkeE+MDJgmQI0m8AphL4K6t+zzY7pPIcc4Qnba+5qNP1/3rmtc/c0COAzl+NVdhsIYGgBTOGHj8lGCaBlfXiRBH1JPUpSUQZAO4vAAowJNBtRrPVT/wL2LzVLGFkKtGSu6iYBOTIlB3imnZk5IMycfxQt4Tl7AgjgZ/LIhvF/9ZgM+iL1INanVRN5sAC8W4WXLJoResC91r0fx3m7ycD/NSQASTsh5LTVmw4BqExFWcZoxEcIwIbKNI3Jmxv7UKj/HPQvIAKU+Q+23XRDp7pgpvJcf2VZ7z6NXWDpktaxtD2WhDp+xJoSAQiVAeFFtlsNRsF+gFkKBBCTAxv9UHus37WFiF1WRUDTer1kgKbnwfeM6au//jXEPtZIBDYm3uU8+XgDQs531nnguOUEEEVIAJlaIYCIKWkIINgo/v3W6Zhgo1DPFECm8Tg2Xw8rBnB4HsRP/W4HiV0vgT8Z4CXiyBE6fmgKW0CGAFwzH8DNqoEQaAQZEgARFzeO/wsi+1rIUMnhFAlkQHR/vGUVRlD1PLVNaZmEHNvo5IT5bgipwHSsHwiA2kgAkXJXCCDKFBCAiI+Mof+c9IHUwlTQCj1j7XC+wq/A5/dvA7yJw7CTBsEEsEEDbU1LJLWxNWg2QgBIgOIJpfNXNsxKu60I0tycKzlMAOGbe041dMWO8zh1XRLzhk/pt56w3aa/y/Hc
J7LvWD+eDgGwojOwSqqOsBFUgAUBHNvwpuq+545gEhizRA4JwEYLMB338LZhEvdzCmGvyeM+tmbNbNVsQyiclgM8E9mmMXzmrxyDuFAR0WwMAujse+0IIX1CaFdWWwCIn5sEAHtGekwvxVTbScJJ4QBJ5PFAH+tNCf9e0FEENmoPCSCKIpsKIAB9pLdR/K3XPgP8kN515Yj6AX9YXTOlQbAoAxo6memqJKACcRLQ/5Tiv/W6oAoJgBUE0C4JAAOYPjJGVtKB6C6JTMRQ/zh9xKsIwGcQAaggXiOhmP+7zcfbzcf97FvvbPQWyJYRQJbhnCRmJ+1K/VFWEEA8zvd7L8j1AAguEqOTRzi2ncMuMX6Y6GUdNYH/y/bsFO+A6AvTcoBnmEICaGcr/t82J+MZkRs3gEPWiVjqQOqoTejQAKIoQe4z0yM8NljOE+5z00oqFknE8SxsxpouAbQxBW6X+mcKL8HKMRygY53QiD/gkVQr6geM5Qw+YIBBXyYNR5lnqASYx2vCUlyeVgKwT0pDgMyt3B8rABsL2I0ToBHGCNWMSzpCADx0zOQlnyfYZNp2Gi7FjWa32dz1eNdvf+uJ7J1fWZ2pEEBRprl2wisCYEgAlOZ6jJuZvd0kIEEgSVLoXw09YL5pDCCBMthvhNS0GSbAEq4DK3KxNS0HeMam2WoCAAOwU2pnhIwRATr34BtqcAKuRLUFgGNk/LAYweklKqDdJGwHgWmjFnHWFINgdnr4UxMBOeNlDYgGQNMxCcDq7JZaYmsIv9R/QQBuYgZH4D8sT8NGk5pOekS5drshBnrWmjYBRKMEYJv6bawMoPWjdzklNOas2gTBQYLtpNksRrByVxDecNyqG5XfdHa5trC/+9IGb8Ft2SmAokgAbVbtAUR4CFwQwBg9+jrWGzqGFICkSWUAhQVg81XQP2RAzGkkmP4HZk5h1mDws2PW1BxAAQEA/bOqBDTHoKC5TMaPbvxqYsf6VyCAgEASSEcJgHshDg7xVUA4pEFqqegkaYP/M60f+2ryt2BL/H9MU3CAKEECqBhgMwRg7YAqFwIATVYRQNuMDAD9awj/DXwAhP6fQvkJ+gf8rc6ULGC/IIYAIywBCvd3IyQANWYJ0HntJwwfxSZ0SABmtBpkAF3fdymB8B/aZiyZ64D/N7pYb2QvWlMlgDZnPh/uAVQEMOauShAHQapZNDJ7EFzACbsel5omjXm21DdNyQmQJBSAJDjzXG9uagSQ4qw7n61kAMXNGCCA8b4nxV7RQjM3VWUNHCEDhLgBEMcR/CshA+P/JG0zrxuI4HPr3LQI8CkhgABc30386hg4whkYqT0WARj8kNKnuu3SEf5vcw/8P8L239hsDtMf8H+lqMMDoh+19ltTJgDXXATaPAFYu60XIxXTWLnDc1AzgrTrQASwcwH8Z96gZ4w7jbbfaNrpE8K2N/z3bB0BpLhLlUR+ORrdXckAxvmOnV8+DbXdIKa6nalq+iKOGvKcMIvTdugkpI8TFTSRIk3DUJP4sdenpf6KALjvriIAUwLE4+TlnXs/xhEKOdXcLg9BDP+1fccTMfO80LPLwQpERixpAv6Lh/b9cFr4/yhkQQDlJmjb6H98Auj88uMcW8WKOLGVPcwAeDvxuiKwQ8fxqOlBE+MmSer5QYz456ZGANIQQNIeEgDoH/dA7DEJYG7hl69Cnptq4NFqmry5Xtl0uMiB/8IstfH9me80sBWZa2d2mv30xz+cGgEIJKPE7RYb4G5pAJSOvTP/udbBkpKCq2rMMI4UTxJJeOjM24FJ/2PsSJ16IRjDY5bVmRoB7FX4HIR326MEoAwB5HPj4gd8lAhO7WEC1E66nFAcvAPhv5glQQhujhKdPza18Af4aUEAXru7mgCoTfTx8c7mP8dBMSpWo/hd3vVjgleC3NiMZszR/4XngSU8ts+anmAGEDHI/xK/2gHaHAFYC9a/shT0T/jwHNR1zQ6DsJsNhz/xBM6lbncbDd+db+yyXTu1f7rxqXhbRgA2EgCg96ozMGMAkAGNSQAd61dHtF4ijHBmzsCKFDiC8Af03yX9YpYKxn/qhfCTwT9ZU3SAvbbIcJc68VYIICsIgIxFAEd7B3HuHoEUgKmKAKHESgVvggPY1TQlQuwo8SBWBv9jevg71huGANoe9/wKfmQIADKgxXEc4GjrIOg/kCrmtqoMADIAO2c4LAKf/5s5GhS8zAf/149Z0xTIAKghgOoYeJgBpGMSACzqO5mOVRxFKwTQZkV/CM9+wmY7d7q7PPR/p+Fm4P9v/XSMCLiVBACWuEIAfIUA/m6s79mzzmCrYcgsuMoK/bejFAcxhiELBro0/zSlYTMA+7/UmSoBZBIIIMHKvLoLGmW2GJ8ATHugYBAIEwIL/3dtyIccz4PyJyjH6sWQeUL8G5DgSmeqHiArAujypCKAFLIzRsjhsTKzGeu80T8QHC0TgLarpAodxK9xhFKeEzwjwfivgwtThX+uJADf88rnQBUBiHzMDKgz9yKTgYAUsNwD2elmgvIQ+6zaNk4cd31IBXbtcho+/Kc0HeuDb2kGAA6QDB3A7AGk2ChozKhy9OzFOFgilPByC4gJcH/PDzlZKiZL4v5XquabepAHl6apfsDPpM0iHwjAT8oViEwGwIgcswQ4Zz0GNVBOSFLav02I64RJaO7BmTmKsAA0CrtBPw+uTNX+rX1CKChFvCT0ymYQ5R4QG1f/n/a2g/4HRJJ2uQMQUWwSCkucAWxiRmhISI/DEMPBpV5vmvhfF7IigBUHAAKgmSDHx76ebNNASyjxihTIFqI9D9WPZy6dP/nkk12n0dzlg//v2oX5f6czTQJgSAAQ/8LK/tuAX1J7bALAYS8x9hqPWaRA/7CSwP6JuQRWTNjFJ3CpckI9iIMzc/tuBwIIu6Hvl/1QIttOaTY+AfRmLmowbRIwF/Hj65Cmk/gOx/lhcTFdV4poPhn09ZTx42z2lOJehL+GABQQQGcT+l/SUmcMT5gYxS7ZIaSYUtpQFZiBROD/TuH/081/LAuqHSCArueFiV94QEEATMgj4xJAJ6PmKNTFLUCKo0IcL3R8cxz4uA/hv9H0PZy74I51ALDFBABawQhYOgASgL05AvhR51SQ42UgCRmPkrnynNCD8G82f3CEGI7mVo4X9OOAvGm1pk8ADMw/7Bbt0JIhAYxZAsA3PaDjQUC0MB2hczR/v+kpbBqe4/ywOBaCOW6/rwfkganix8mEwhBAFwigyIGM/RsCGBd/5wCeBJNYRspWgtAu1L6ex0RmrhkLAfllSsH/Qf+XrH+aMgFImbIMCCAMC/3jTfBNEsCc9Rwlg1hKbDdGCAvxOWTIcSMQYv+803A8zAH8Xb//lnjCfXe8OxBbVwIgAYD6m37JACUBKLKJBypQ2g9iEbs0RvN3oPyjw8E5pl+i7fD+kg7yB6yj1lQJYK9dEkCzfA9sCICCU4ztAAb/0hJ4Ok7WheQX8DcjiSPGS6HCDu3lfjA4/4A17QhYEkCBvwoAmyIAxJ+D/kkcgRGVMzISSiH+tbHZFKW2oA7kP3HwsDVteR30AgTglQSA+ndtRVMayU0QwH2KLEEEtFkO7m9aQiUudlwNiwZ5nskBfBf8f+c7rc7cVAlAEXyyjwZQhEBTAkAJpPLxCaADhW4/EPjYzzcPoSIzLKEanCOl66jlAPK/56ds/ysEEM4X+HG2/aYJoBPnWANoSP5Md/gGpzJNi26ppllUFMrlpWDpkjXl+N+xPgGyBwJoQpbWLRigDT4qhL0p/DnqH9udqaIzsgfFAN6Gwl5jtlKCNdky5P8PWzO3AQFIZjMvLO7qm8u6SAAKTPb4JjIAGQwIiYVpBoDu73Lf95xy7jz8e775+E6RQoXwwpgmsFUEsJcSfLGODuCZplhJGzWEI2/HJ4A5Geh+P9AKiHXeccy9eJw0VFi/pB7YP3DElWnbv7kHIEELQABOid83BKA2RQBzaaz7QZDjuqL523gpLBWVUM/TyzpY
umK9PnX8gpKKAJABkQAyigEg2gx+CvofaNC/04QFCF0F68lcbrrvYfcpjyD/A37rtiGA4q1KQQB4EzQafxNwzvrIhhR4KbYxsDacLro/FBnG/+dD0ybS8eyfPZFl2Vu//IE1fQKIPOMASIHJkADis2NvLFl2vLQc2JBPho7jMwqlIGZ+opiYwR0Xt7+CL+Z6U7b/NQRQGgBTQADRJgigZ71LoMDF5wVA+mGEF8JoSQGIP4wGaP+A35o6/mcgA8hKAjAMgBkA6j/aDH5GAKGNR6uhM5+Yw+DIbRv/Vylr8v5yEAQH5lrW7UAAIrOzbmgeq2IMSDADAAOQYxPAwrlfRKSv7cTjiYMjltoQ/UOM+7jIpkVscycmWVnm/s66DQhADQmgO5IBxPvH9v/npCZg/lHSMNNBM5P3GR+gaRQi/YODTGEQxg0IwDYEUExF6m6eAHrWc8eIiHgUJeD+HOBndsUBUP17PuAPBoPbA/8qAij0DwSQAgHIMfEvAP9RKSM/MZ0wfLe4CmGe2WNu1YXyb6CBIE5srOPirZEZyACAAPzivS6uQOKiqmzA/9l4BAC09oKSGefYCcfDvT8M/00zbpj7xv99nDuNj/D+ZO2xpk4AqiCACr8hAMXs8TKADsCf1cTmbsTR/M37cmw5ZNyAKj+0+30CAaK/dGB6T0BuTABeQQD2uATQac1hZ0SG98udRjNxDXwzgEzB96Vtn/Yh/cEC6ertgP8ZBQSQmUuKZQDk2WYIADntJJG2zzNsB+rxqtOwOV9UijuJhvSnv9wfnJ8+/oIAbCAAD1u3Gg9IoooAxrkJifb/yudCAdjIA/0DcrxjAOl/0+Pt9i7cE+ruTG07xmYofxo/BmwxATSbFX6/jWe1KhqHAAya188TBk7Eofjxzd3yqCSBDO++8rivpe73B4PBw9a+28EBiDIE0GgWC1BmAC7LN+4AJX7BINnFqUCeuVpdESCzU5ZEuq/1oD/AdkgHrd7tQIDUBgIIGwUDYgCgdkojl4yJ/9R5CfSnmN9ohMUb83LciJvZ8PdQoL5guQ8WEEwfP/YDKAggRAIIN0kABv/+RwiFTKegPzNszfOajqHCNuT/TbwVntp5TOJ1TF6eDAFQ07awnAxqCIDa7sYJACeA9z44TqI2s10wKK+4WFI8McX3EJAUUh0QTP/zeBAEs7eBA6wiAGMAPEP8bRZv1AFK/CmLiuhvtlTM3Vrgvwh8IvMTGgRED7BhwCDQV3607/YgAHuFALq+C+gpEsBGH0O1toMLfLJYur9TGYBx/8Tz3cwNmwz0r8H3CXaEuNTaN30CIESsEADug4CRAgNkQIB7N9gTFfDvfmMxpipD/E7YLUYtdoEAQu7udAv3p+JngpCUkJje29k9dQJ4piKAygGQADLAr3S80e9lnf2cEJP84sWHoqAobhfi9RqW4fwJdP0lHRMBEfDS/n23DQFAvlL0rUMCAF/lTG+MAA6ds6wPP4dwEkUclnM+DJt4spiYF5btdqQoT7JYk3gJQqAmFGfiHLwdTkHIkADCMgBQzIA2TAAA5bXD0rytw71fU1Mb/JAEe17CImyJGuQ50D/ehMb3EFPHb1nnSC7A4DFGNwsPKAiAbZQAMPf/CPBT0wEN4cM3Kwmg6bnM7ZoNITsl6P8igx/I07s7twEB5BUBFPghAihGWVuRfGM7X9Zzn5PU3CuHMqdZ9kHFSXt4t0YJvBVKSaAL/Usq4V9fTTsFMA6ABNAEAigad3aBACGC8WxDBLAb1P/cLBHwvTD3xybIDUOC5nJVmwnBuza2AQzweEwDfgH4L98GBGAXBFASoNE/EkDb3dhV6KPo/gCLZVUXbGMA5mTR97nNPC+SWsdBH5uBE6luC/wmA5CGABqlz3oQo21DAHIjBACefO/zgF/ZkT/EH3bLfSXXBacI25kt8Bo8+D9uApBY3Wv9cNoE8MdhBlAyoO+CEVPGldwIAXSsQ6eJyjLM/RvFTOBG6QEQ+xnmRIktYx0smZcweAEd/OBAq3MbEAAtCcAsABAAZgAssYnY0Ld644oG+stw66OciVzuK0NNSSlL3BRvx+DmH+KH39FBfPU22AQtCcCpCLAgAJu7hM5tRP/3fUDw+lg5Cq2cCBiaKsiFZfEiIUmM9AcuAH9Sgf7jq9unfg5iSVkQgFMxABKArVxO6B83Mq/8Tx/EEOQUZr/YAdep1I/nSn6IlwEYuH8A4PEppLJdCT9dGP9z3wICKLMW17aZioAA1lsCYO1jHViECA9VHpZSxX1HyIK73MVeAAmmgDbqf6nohCOwEyUNcv2ldVsQQGZKAGe+WWYAkR0BAch12j6GiR17CSSOzHR/Neo3F8sw/4+wI2bYlgRq334/KP1fqYguxfr4bUEAShUEYAgQAsDGCKAYn3RgEfv/MB/XsNR/GGIJCMoP8SawEATPPk34L/BDNTj9PYDVBNCsCMB2eZ6+tgH870lpeD4MAbNXJlOI3lwAcnyXM3B/nYP7EzMQxIUaM39k+gTwTAoEwMyHxLq1zACAAOl6CQDcf98XWPog+WH769Hst1gKHxZV6mBgOmEX/m9HHH5+sbf/diAAswlYEoBfEICv1kkAAP+lX8kYt5J52MQ75caMvPJxoWfegSgp4/7yYKloBSTMzLgIH8Of3z53WxDACgEiATCVJS5J1/XRIIb/8oGUYF+ltoe0N1/cdCnCX2img4euygRE/0r/ZmKca/S/ffoEAA5gDwnAlACZbbf5OjNALGK2nyYEvgif1GDn03IEQoHf3P3nbptB+YuvQRE+xXlBnGgS60/GPQrbsunAIgfi6pr7SZUB2JG9bgKAj3/hc5li7Ttvcp9GYzgQvEwDMQcWuPVvHsIW/q9Y5FHcED8/1efgSAA5BXP3wsJqTQakXNtdLwH0rHcPQhmpSvcvav9yFJxTal/BWg6WB0HZCszwX8YSqIL10sOvTxs/gY/DS/zNigDYegmgZ310UOJVAhuyn7CM/qsE74JRGSyb7Mfo3/AfS1D/wXT1jwRAkAC6YZkC4yYwoMk4XycBWv/+q1mJQwAiD7f9w2IGVqV9vPsL7p9JvRSYl7Bl+MuiKMkCQvrBB9b2qRLAH0VMU+Z7KxEgQgJor5MAeuD+WPu5UEV719V+EtkUHN10Aiv4vwyAPg9y0l8+3+pN1QFojhN8Pa8KW+AA2K0eCECsD/8iqJ9FpvH7tQvQxIAC5Gf6oOIClPwH+BNXB2Sw/PD/mjYBiIIAihSwIADIidZHAD3r8qIw+MPr4gf+byuJ934q+hvqH/BrMuhPVf9DAvBHCMBOcZRNez0lUM+aewD0nyrmepD7+0XxP7IK8yb7jQvu0yv+z1w38Uks9bI+vX+qrwH/KA0B+GGpf9yzyqKMJ0p8HQGYDZzzi/hyysOvbF6j/nkvwb2EQb9U/4r+s4gnngwIBIaL1rQJgK4QAORwLtRnGe9SKdaD/8wizpby5puej8nvGuP3Egbcj7mvgT9q/+3EE0Gsp4+/IACvUToABAAaZZEXEXFzw/zUKvVPIV8yg/+uNYBGyKkeLJfZz4r/K/AAo3+9PDhyO2QAvueUu7ZQAqbMEMC6MoAjEvmfY8Hr45O6FQLAXNDnEXj/wPRB1FX8NwWAy5NQxSReXtZT3gOQmqaZn3jFKUBBAC7jyddlAMjbvSuLkP3i5Dvz2MFZZQDzoc9dRcydr8L9NS5AOTUdCNCMx+0vB+en9yi0IgDud0FjBQFCBtBmQABfUwK0Fgx+QU3uW7z2cFY5Py4lMNygpP8Kf5EAA37HDXQeLOszM72p4of8lfsrBAAZADYJ/BoCMMPc911ZlIi/GXb9NQRg0uAkI0vLZfAf+n9JgDwB/UMKMFX8BQFgBDB39MMhAUTJ1xEAfObXHz1+HAoafEyf8ASP/JqV+2N3BVB/KvHSd1xK6f8mAeBg/0lOwD6CM1MnAGEn3DPHQMWpFWuzxKc3fQ68H0r/Cw9hZz/exJ0P7KgytH9zooxXarHyMU3wR/yf
VvrvOl1t+gbE09M+OICAGtgGdVQZYEEAydcQQOs+yzp72ATPeShz8KrLMANyQnP7BVJ/QLe0BPirRoiV+WMf4sRzQqIJNlCeHgMC/jSWKW0nSXVuiQQAAQAI4GYOAPq//DK6TpZA8oNH/d0VBsRsyPM4FL5m27NKf1YtAHjAvI89kfUA8E+RAYghAM6dIgDgTUgkgJuXQNsR/7EYlw5zf3PVbfjiD6o+AKgk0eZR+JIuGmFV/k/NsDCwmKYDNhaTPjm/b9+0CYDzbnkXHv2WcSQAeeOWYK2Wte9R3M1hSejhXc/itMOwX4jvX0xfmdTMv8DGv4UPDBeg0D98AeTAQT7Ij0wtBBgCwBye+2UCALwN5sASL70JAQB+6/LTIk0h+nmJUX/ih+XdD0ihFU5bpRSv/QVLg5IA4hK+qgzAadiQA8s4WJxmBiRi0COoo7q3gFfhkQDYTWrg1iFr30Ng/KD/JuJPyvMucADAn9ms6CyZSx1U5F/5fzokQFiwNDB94vZOsy0IEEAqwADMRQi8CYwEELk3IwA8+DP2n2LthM/euLn0j7v+CUux46GQBPueSUj/loKyEx4RQ/M3+g8b7VjEIg/I7BhHAVv2FoBowN9udwv1dwsCiHw/lTfrCfjIXiB/KOMSl0XmurdBH3oR/DaLIvb282++uENKQ/+ksIBR/4/axQLgFCkSiNnpjcbaK3PQI1TkjfmCAMEBDAGIm2YAp3dA7m/wY6ObdptjQz0kDwIloc3o4cNP/9Vdwlz7D6pGqCv+jzsAuO/sa0JiFYjjM1ObDbhXaPhciL8wAMSv2lGCBHAz/H8E72/jDX+c+oHPfQwHcFtKbIQK+v/4d3elQhcx4BoCLAIA6B+1H9DFmem9jCYkx76gbsl/6yEAgP/IXiltfN0S4VNnM1kUxZY6N2OB9z7/4l/9yQYCMDOQkQBI6f+V/tH+QyJR//LIGN68hQQgJHUjv7q8XxJAV1z/JqCJ1Vf2UpVx7J5nvN2M/gILQPPH1i87vnoW9flaSosW2PFI/C9mZZnLQVA6AzcGdEnunaIDSIL6j5LqKjxHAoh8T0h5Q/xfPGPwJ9Fw8pGxg0yi9tWJs5efLcxEmClAMUHrN5PQiv0vswVkrl5ILbWCEDQ7pTuxiN8QQMSLCtAEAMWjJMyuTwAG/+mnlMHvsnLwC+J320wQouC33rj8HD5yuZdSMwah2AHLh/5v9M+N/iH6BZAF09np3QkGCsZUNioSQNMPJAUsN9oDQfyHFyVkzW1sHodoTOdv+EkGfJfjnuDpyx/dg3/2DVUMQZcr+3+0mhYLRTPUCypPQf9ajIF/awkAHWClHwRLXA8IIL7en7dev0zw7lwbu8eaR+7Y6sK0P85jSd9WbxcvfBYW7ut8rkhx9Guuf5bnX4X9gwPgAtCADITWarY1PQcwpQzjTnVv0xCA5wkhr4v/y5mXCeT4gB8bRxnw2ECGMcBB9qYv/PLLAv7CgvWySQF1DGGBVOlvOS7a2H+jkUEFIGSgyJSuxLWsRSAAKSCNMwHAtESklLtJaF+PAFD/vVcEgHCxea7C23+m3RP8KLDZ+TP07l6p/85Lh5kc6n+4/2kXs0ITUzPiVYCYTA+/ZZ01BJDarHgKCgQQ2WlkCODatxALkKj2vsJNA4X9zSgtu7yg/m2CVL9Izha+DPh/bL0aGfxiGP+rSUHtkgCgBtCSLql8473RtpYAWJYUL3eSigC86xBA7+eW9fIiDs3Ax61Fky9sdYl+kAL7LR44XH5bHHXQsz6npQGs2gAt/L/YMYkgAhAZsGk6ACTtaVYSgGkKrOyk7V0vA+gdsr48uIh0gROUEQ/EdJyig93PAebiFyPwrQXreSrx7rOWZMT/iwIoKQiAxyRG/MKypkaAhgCY66x0BDMEcO1FqBaW/gf3pnjnDecnptjjDPQPfGCrNA8CcvXRkQVYsA4zauofWfC/GOY/Bj86gBvkGmoAe3r4odLFBVDYvq/oCIcEwHnIrimB8cp769giFDmAH6cnIXyK+LMMor+Oj1RDbgoDaFnfcdH8A0HyVf4fDfF7OZCDGkv/W9YVGPGnjHLzfN283AAC4CFkAGsOKBHUowcQA3B+Wvb4xBkvEAHAxckizrjpzA1z+aPWYYEEEGt8/1Cd/w/9H9uFNhKoAWNKmJguAQhbRSsOoPBQxBNr5yIg/sMHaIbtfajpboqCIzSUAPzx4S9Q86P+8txefPSMtz+r44+VBTABsOEDASB+9cj0CCBAArARv+kJ6iIBtP3wmq7QCO3RA9RMuwKzl5X+FT5xhRLv+JXTqP+VcGm9iQNykADIqviP9l8GAB/rQyqz6eH/o8TmxVC5+WVP3JIAmmxtCQz4n589Y3Roi7K7NS6DwQ8ID3+xABwxYgAL1r/y3BCALMPfcFYyL48MHFhBbQumvpgWAXSQAIhQst3slmMRgAB8IAC5igAMrkdP2AyTHgRUtfhXmcKXzeTwsQtWZ9WlrgXrASnL2y/XxP+iS0ojJBA4FPDP/5oiAaD+JZsf4kcCCD1JDq/904ffU/iwkcphe3MCuSMG//j0wctVgTyioisSpyBCjVvWf6sJsGnwx2gAGZkefkjBJJS9Ttm9AQkACDCkZK3+Dx44pbCrFy2VLwv92xJ1/OjLXwH+3qq98udOUTMKiojR/X8T/4f44zwwU1imhf8ZEhsCIEnxeoNDYS/cJGlmqzJgxP/KVQLWjtfa8+ECCNQ/5DfX0/+C9RZOw9EBfPdr9N8tzgwpgQJIsSyfFgFgBoBqJDws7N8QgJeEPhkhAAR2YfEZO1ICp1vk1YALMH+K/z5wFic8rt3J37dwxthGHKcr+z9D/y9OjQWsDwUCODstA/jMWHNK7OZwMBRVPhKA/MUK/pa1cHbvXjB/yPhX4GNHfSrz4OJZvM59bm0Wc651BSIjuDgQAL1G/0UEEBgBcQjBNAkACTBzukP9X0MAoP+Zy4vSZnY13aEQSH4h+Gl99Ss0/31H1+6XXaHmDBwJcHgBwuS/CD8s9E+WiJoi/r2GAIiIE284GU24ftK0V9t/68Jx+JzIfXlsRjzhP6mdQSqsySnc9N1+zUnW7pd+IpEACL63GB4AlAuAtwYbDQYFoMAGlFMigM6zpMiAkADK4bCGAJrJkABa+1vW6zOLlEUUMBfwS+1j7kOOf9YyfH/NPv4+iIAaVzfGWrnSfxX/CgLI4nigaaSm6AAGC7HDsn9ZhASQYAb0UKV+5L+9KYuUNKO9Kvw25n6SHLlccsRa2W89YgiA5HQ0/x86ABqAiuN+QCMmp4afIAGIIQGi/qmfYAlUOUBvv7Uf9Q9kn5vzrEr/tg3GT458Zpr7Xqv/7Z0rNDbmQqsM+Br92zHpB4pFUySAvCAAv1vht6Xb9efVkAB656x7Zz6TGaPVaDt0A2P/wF9k8ewN9A9pw9vY9kYTVQUAtioBggVoEzkI1Dj6n9ka/KdkjFvUInbDajg0EoC/QgBI67MH0P2r+wxF6s/wrhM5cPrlG373fdYlyIAgUY4FTUfwF21SzbXpRgQO0FfuNAnADKuNVVi0L8TOZUgAkAHFZSYL+D9/Cmf8BmYBVuEnXxy74Tffb53ODQHmdLX/lw5gIoDWgL8dpVMlAKAx1VzRP/X8EAggKPSP+K/i3YY4AO2X+see1gb/IzfW/znrShrnEPyJIcCRBHDIfw2Wk+V+FkVyegRgMgCpE7/CD/UwFKi0tP9/RPxnoNLHJm66dP+80r88ffAm4dX6owhiIAs1gr89QoBOIyGk37fdMfS/RQTwHtEBIJI68sr+neAALPSaXEqNzz3mrAe++EJhoRuA9kv1Ax0A+Wl56rC1pvBbQwC5jiH5y8WQ/0YTYFwAHutBP3PV1AzgOI7shTQICQCbl+IVvlUEAOq/QlmG3Rxic5+nxA/JjTz16GHrxtdYgQBwBwwIMB3N/4z+q6cTLNb9AeMRnVoJhG36MEkzBIgMCAQIAcATUpc7ep8DfntU/2D9lf6f
v4n+gQAEpMlIAKP2nwzxAwFEJF8O2DQJoOBoIICkwq8kNwQQlH8I8OMpT0H/hf7Nzk9Q4r/hd+/hFmsODKPodRNgWAFPAgGw9hj636oMgOBFjZIATPtecAAggHleZgAzizLijGCeUCS/uO2Jc8Ng3Z7dZy3s790kA7iiDQGAxQz9fyUAFgSQ60HAuD09Asg1crpWXtHAnGVAADgsHQgAoe3fu6hcBnkSNnOozB9rQcB/FpSwvXeTDOCU2QKXuVDX8l9JALleDqIpEsBxEiADauqZ7s1G/xTs3ys3gfftXWRtVuSJK/oH/GA0Z/fdFP926wrWySKVo/kvx4cjVQXQgO+8rCPuimnhX8xNBCRAAEX7aoYEEA4JYP/e4zTKpDb4K/1nFL4gl8/uh/9+k1vsvWKHJdfqOhtA8wUBpHkf9O9OkQCKR1o66rqVA6RAAA6HqDA3B6WfmzCZj2z7MMgRkQ8OL+y3bj7aFyJgEAABQKFsV/zXrrYAKwIguq8ZV2J6DmBuqQABuMX0AttOCwIgsTX35V7JOJNV4SslDs3Djc/8iHx2+02iX/HNd8Di4omJsOmK/4/yn5MRvUyiZLoEAPCAAMr5DZlKgQDmITTpP+x5IxWRH8ly30OaQ68ID8HIcfnhwtfgxxIoJlD9mYsiq/APCTADAhDgAFPcA9EBerZOeOkANu6Ih7gJ+p51aK+0eSTxGovBj4fexanfEYP/6E0doGd9hgQAxqVGbkCN6B8IgMbLuTt1AshJEPluMcTGViJrevMuJEZPfWG7PiN5NdMWtR/hKdDxR04XX27dnAA+AALACCCzkv9GHMBsAQABBMuSJekUSwCT1wMBVNNLFBCAH3LQ3MFHqHF/Ikr8kPpDhizl4plHhmejN9XRY4E2h8VsyH9JWQGXBGDLYJmyRE2VAPBBDvXLEU6gf5MBgN1C6Q76l1jGC7zInKrIjWwKgBZPrwP/l9Z7UF/jdTFIoYf5b+H/JX4gAL3MVEKnSgAmAiABmCWwqSEAQfTiaWon0Qr+Ff1fXQ9+IIDjxGyCq6w8AV2dAAL+ROnl1OVqepuABLc2kACSoQNIGzMArQPKuy6+lqXmEINmbhuinyCPftGy1nN3/0vrBCwuqF9INvR/PuoAjpPIoM8Yzz+YJgFgt2rlF/ZfOEAyn2i9RKPETbGDnznEoLbLAT+EgSuw+J+uo5FT74cXMQNCAqjyv+rR2AoBDPoRS+R0CQBfZCQlfNB/6nUdj+iBcJOoLODNbVfO0fwFufIBbvF/7Tc/ar0AFRAEP4othgr/L9S/gp/JYOBSn0yXAJABE15OsDIE0HSo7ueAGPulVAsQ4RtvwP/Fl6D/dThAzzoS4x5Qrlj1BKDaASo6hzQabSCAKErI1AjgQEUALKn8n0rVDD0apInXNuRtLv8pHPaJ5v/oLO7vrOf9bud7z100GUAqiycjQwcIhwbA6bKEZc3/5TYggNL/TQT0VEAiD+eaq+LGu82SBDeIyaMnsQvqut4vgwEgfmAAlg03gAv+Kw3AycQyafOIiOkTACunuIKJwwdUA8JR/+bip53ZWeR7Lka/R489a1nWOvFf1Fj9AQFko+of0T+TfWBHnk+VANAASgJADwACcDyuA+Zxu7J/Gx8/YW9D8jniP7de/eP7CEFw0szQALrDBBjwR2oQJDiGbYoEgC/1cswAWEkAhIVUy8ThiprHXijm4WMkjs/M4J3odbYx7FmPxTHF6/Ir/r9mARhFAhTy7LQdQCWsxI8EYOuYO0mGb3yyAn8XH77Szy7PWNa63y5jBMgNAUQr9U8ZAEsHUHKZuV0qydQJoJhijA97CG0yg9+8dcuM7rjntRmji18Z/Ot8udU7ejGXOGiORiv+X/Bf2TrTYWKZwV9NnpsyAeg4aa8QQAL5Lws9RsFv0XOxQ1CX40WIR2bM7uZ69X881rgJrqJiQPqaCqiwf8XbbNoEEBPciS52ABTe7ZPc6TK8toGPnbGxfTeyI1U0rlj/u71e5yKBEsA4wNAA/KH9N5xGSEngRq6Ur0/NAcxbZSAAvkIAgN9teiZtRb+NXD/0XJtli+auX2/dC4A1IDHvhdC2rg2ATqMp9IBHSS6mSQC6IgDzuBMIANJW1wkju3zqDfo3+O29G8Z/EcfuwLd0qwOA0v+HAcAmARd+KltTJwDuVjUwOIBkYegW0Q9Vh20/IAvaOP7PciQASaM1CUBY2r9DZZ+zhMrplQCy6NUNBFDYv00haHMcZhYVc53b3MPGzhF746T1dxv79mgAJgIS5lYBcJQAgQDyvnJ9NS37t1qtI0UGGNi8qIBtRWLhzoftAj96reeEHPDvOGnNbRT/IjEltIzckQRgaP94F76veMKInN4eiBwlAHzdnEPxEyJi/Mx4bwH1Dwa845j13zeuf0MAqWkStaL+Cr/j0CUcJkdkb4oEsFQQQFECskxqSIGbCYuKc1EX6A+SIVuNpX8gAHwzGBUtM1YSgFL/jghkEnE5hv5vDQHgq3baDfFSUDHVkydhA2KBssH9N9y5DWtAiIBpmjPulgXAKH6n4UEFxD0p9NReAx7HpjWGALKS/2jSxFuRo/iBGcbDv5gT3EIlgL89ugPYrIbHaagAPQi60yJA68iQAOzM+L/OudE/b4MgfsgFoBYE97/5oe/19R8bAhDV/u+aAgAJkFMcGrVvqgQQrBCAiuMobK7on/uOkzBKEf/2jes/jtH+hcmj2mt2wJAAAH+UZGKMLZCtJYC8JABKBL6K8suhlonfbIRQCdEDFyxrYcNpWrEJBjVAnPHRDYAKv9NIlpmfuJLo6aSAC9Zp07YOCcC1s4wpQtrY49QvB/tgt/SI2urUmPgX4zxFArgBfseDBMB0YD87dQJo2yb9gdo3xM/pJ9wMdmo0I0hhTm0fU/+GAJQsuuZVGyCjAYByBRVAvn36BFDEv1iB+5tZdsVgJ6fhQwlz6uyY+tca7B8CQNE2ja8xgIYTUJ91qSBnp0UAVwsCiAPm4vVW3Pk2E1487I/gNRtNRqhahNA3N0aSBjWwIYA0tpNRAxjaf0MFoZtQiDoLU9L/AVm2rcN9GsBvd32+Mtqp2XC4oPbeQ+Phh29fEEBu+/x6CUAjCxLmRVB17J+WAwxLgEjZGc1pgvjL5kg4LgjScyVPAf6j4+i/IgC2Wv9D/G4/sXmUknyKewBxMbANSiCIf5J7PCkNoIt9Wz0llDwwtv5LArD5iv+PZsB8ybMTHJu6f/oE0Ab4UI/yYrprSVARiekJfO02Vsu+nvWZRgKgWvnX2QFDAow8lwsRLE6PAGLTtDKgeP4r3MT1nWIB5vGxCk+JEgda1tgtC6EEQvzUG3GAFftvaqiNfZUGpDU9AtAGfwp1HiEufM6mmW6OM04bjUTEVB7YP7b+j8cSj1EJ80c3gFYCAKGuSmiqj0+RAEgxsqCNZ7xAVG7R3RlbBKL7E5oemBlf/yYA0lwl7fZKBbySAUNqYHtUxNMigHPWGVHMLAkiRgTOKxqdbMRlLujB8dFjCgQREEp85V03AFDSRPuPgxlr+5QIQBBTAwQqw4aWEQ9HRpskFCr4D85uomFpyxBAagigdIBRAqDUi0JbkOCR+6ZKAAESoAT+5zjHvowAjYafakk/OWt6IY1JAPgMhNI486+rfxYnKc+onJb+i+fgJgWMOdUictnQAbDDvdKE7rgwNn74/kFuMgB13QyowaRHPdC/vtr6P6dHAKZrdSA1xQ3/ok2DWQIfX/E9/7I1fnAeJYCkGB6xCr8beN2um8ogODlNAjDN66XGs7pkZbpJw0P3pw9Zm2pYiwQA+GmBfzUBNKI8jMI2kbmengMUBID4Cbg/b47ix3u8BzeBHzJAIoAA0jjz+Ir+hxWwHyQ0coWIg1nre1PC/1lBAEFOtM2Z6zWH893mmc5pukn9FyUwUd3rlMCNrvYgNZIQg8fQ/1YSAOAfLNmmIUhi5ts4qP5AUnnY2oT/GwIgowRQOEB1C8YPeBMvW4EGXp5OW2gk
gMIB+oFKEqzRqvmWjg3mnz561tpcv+IR/AC/O1oCNJLASzwfH4voY9PBv2CdJgb/Un+Q+j73V8Y7Ne0gEOnhrzaDH49BgQBSJIBrCbARBm03cwU2FDw5tbbox6UpAQYDwn03WZlv6rhxQOjhC5vUPxIAeHiZAa+qgRphDCbnS2HwT4cA9lln0jzXwaBP2r5rmhV5ZsRzaAP7iTOWNbcZ+LgLDkGkIoAyBBQW0HRCzRpNht3EA/LcdOYCAAGk2JQM8EfcHNUDATaxVVebaJouPm9t1jArAgiN+kf3gMD+ucdDbMaR6w+nhh8JYGkZXySaCU/YrHre4A+IWDy8OfyGAPAlBTpAMuIAxR4Y/K6KzDu7cSbjbBUBCEhAB8t475e1h92aofrDToaPblr/WAJIWZaAyeoISCD987BdhI7HKDO3iADOY1dCfJDr4sDe4qpes9GOY6riS5v99tcSwJABYAWI3XCYzeDvh4XePyX9H8CLb4iflRO7gJOdBhexsMmlLfgbRkoAfwjfvIV3YtbkTYH2L6c1GQkJAAhwWTPshVy0q8a9f59iJye9BfovmuHF5SbocBtwHihASKB/0zNVXJoeARwBAugvUc7Nax3kQDz5g7QUEtPnrbs3+xcEqH8ZpxUBjFTB0p7nISXYlfjzMfS/ZQQgggHlrhnYjOMqfK+B4xoEWV7e9MjG8iLMcBNwNAg6koL/K4YjFBc/PDqtwUAHUpYHikfYmdXc/eNho6nA/MWgP9PrbQ0BSJ1WBFiGAMi0CZ33HUWwyeqRs71Pp0YASuM1aDPRDac7JWGjEWGXLKCF3a2tIYA0T31enoNWB+ENSpzIBe8nWu69MK3ZkD3rCKV9Ce5Ps/K2NujflhTqguVgC+qSigC6fDUDzDuCOr7x/1wvbl/4dDoEsB8MIIh5YlO7mFfnA36uA6iLlvvx5c3/BWdNBiCLY8CiCiqCgCNEo8EoMG0eyPPTCgD7rR2ECN428yqM//uOExENVclyn2zF5ZySAGh3SICGApoOkfOeY5MUm0w8PD38p+KYAP3jqxcMf7yL7zPM0OblON+8e5UEQNLqXmWVAwD1ORFLY4ltB6amf5DFWDMPX33hXd12O3EaEZFy0Ie0eCvOZg0BEEITPmSA0v7ThtdVmP9pMhb+rekKPHcAg3PVrhE+ZTOkOKoHR9rJZ7fgLzAZgDlf5aNLME+N/zMFCZhcPLcwJfu/e+497ARC7dL9Obi/xD0BnOgrt4YAhCGAygCKrcAwlCT0HEYoNkxc3D616dhzj2AnkKJbBaa/4P7Af3qA+hfPbfTu+/UIgBoCoNhusr1SBjSVnLelwoFBWshpDYfe35l7D/gvoSb+of69hofjGpeXtO7LrXiiDASQgpMr3GAZWkA39ARtJEzhwARItl4fx/63gABmrIMPUx/ob9iu1rQppvHyAE9GtoIAWjkwIDAqa7vt9pADvBD9305xyEY+rV4YWAD9X+dF4jPFyvGmTWzSSvXyshlpKbaOAGK1QoAJ9twmshmGkGliejA1/D3rgfM0wfSv7FYD2S+jigT9vpln89JWEYAAAnDd8jasuQ5DxbyKaW5GC6krU5oMu8+aO08ij4nysb6bYJdmKfrLeDcs2CICEPi4NMOHRe2KBDyfqAYXSpopC/TSWPg3TwAt61IeNTk18HFgudPoQqxG/Gak85ZkAJBh4+vKKFpZAKgEof5xlIyYUmD/wf5pecCjZ/AebtmsBl/90EDYwXKh/1h+tQV/RYwEQPAqqFui59znOQ1NsxETHKf3EOoRwsKo7FbXxiugUSyZ7C8Pipshr21ZBiCV6bZR2kCSSDpPcwgM6ADTaggN8tDD1MPwX4wrAf73SKDk8nK/mGpPto4AWIXeZEEc/D+RZrweydWYe61bkAE8LCELreD7WPwFKYsr/FuTApuhE4QWDSfd8oFtqvASFL6+plL1Z+empP9L0veK8I/Hf2D+QaBof3lLCSAnIjUG4Bb6R/t34zR02kWbMamC2f97avi9ENK/ovzzgP5JILJ4ud83Ez0D+dxGn39fhwAkNpQTNBsxAN4mdiiKPhGCKD07rcngl+KoGQlaTmsNG47qw8cB/ffxdvTWEIDGXd6YRqP2H+U2VBp4P0JI8P/Z/zUNAuhZrxxRjm+XnUr8sNFwdUDVAPRfBAC9JQ5gWqnGql12VsBFYDSCv0wwsIlM2P3gvmncgutZrz+swsQuhtXjq495MSCKgPZR/1gCkMtbgz8leTpiADwjynE8lWKvaEIHwYfWp9PA/8Bx1UyUCf8uHn017EBTivrv69yM9NwSAjDzc7NS+eZRLIO0uxgWhL1ygmAqd0BmrP0Q/3D3z674P9F9CvzfNxWg3iICiMH+c02jqrUI4Fek3fAoNkpLBfi/vnc8/JsigNZ26xjhTdOoiEXm6NNLBwEly/3B0iAgsY63zgFw/qk77C0GIddrOIwoN2pH0h4M5PYpGEDLehnMsGjUBOwH5u8GfUIDNP/+luOP6VD/UURptxFGEiKAbUP9M5BnJ4+/9aX1ch6F+AAQfBMf/Tb8vK+H+sdhx0gAP9w0AQjsCk9K1Rv8inpeTFKCTZYJjfv0o6no/yBeTjL8B/Zvzj76mP73CwPYSgLAwSCs8DTsCyJoCPl/igRAtYr79ruTJwDIuWcFpH/F5leCr15Z0NdCg/4HkP5TPAjLyYUtCDSmn7xmUTEYGdxfRPjIgqRYdqD95+TZyRtAz5oliVcc/UHyC/RHlgdEDJYH4ACBTokmOt4K/Bb20ieVATCcL5Y5jYTmRKkogvy/T6ZAAKj/PPGUKX+4F843HHvQj2mlf4GDILS8b/PLvFeYOpdlWYmfUeYkYFs5TgsmlPSJ/do09H8sjkKm8GO5hv+iYFlTKH/AAIIgxzkoeusIIGCstH/QP8NxSCn2GrU1FcuEvTZxAliw/uoL2vRY0agO4x8n/X5MguUB6F/HucKziTzeipNG9P9c48BNw7ZUJo0GF0RgwyVJBwOhyX0TN4Cj1iwNk6xsd4evcvrLgST9En+MA5+BAbcGv8mAMlU0F6V5hG+sCSwAbwsF8T8WE0+BF6xfX8m9pLj7YPgvyYH/ZDDEX9xP2/Qm8HZrL6T5Ms4jUH1BAZQ3IjQuCP8qp3KJEPXuxPWP/M+9zOR/bfPoH0J/LIb4JcVhaSTfIgLQGsfNmckYlPBGEwo/yP5sFtO0D9nRR5MmgAXrXcIczopzGdC/x+L+INZo/zgliJCMxtI8Udt0onWgIoAUh6Ngv12wfylTm7UjqP8GQgaTJ4D91qw9z4ubH37YCL0M/J/oZYMfJ0DZNBeQBW8BAfSKEoDhURsYgAD9hzauid11Tf4vYjlpAliwPsqFx+2o4L8G6B9MnwD/QfqD+ImNFxTjzRPAUWsvttGPY+wphwuglOcoXGEhlR1TMYDFmXwGsA/8309sk5C3/WajySH0EzIA/Eb/RNg4LjeOt2QTGAnAVcVsQCG84pEp5H9uLCD+C5JNmgB61muENU2TRo6bfyGPZH8A4d/gNyk7U/mWEIBpiomTUYojL0psqLUY5H6KceA/fG4mg4k7wHZrFvAzcyLjA/u7YP8Bqr+/FOToryTDGxpblAGYo27XNuMFSBpijwGcLslt3P+Dpcgnjt96TVOPZcXFF8Sfgf9LbfRfjECzbYJVwNktIIC0IAAzG1FB+h/iXCEpBAP/l0uSSqImTQDg/xL4z8VJoLAA825GwP/x9KvQvyQpIyTN9RYQwH586xXnnJr52EThMxM8GLHbUSyg/qFCPN0a7xrcuNbZQf8PGTP3siH9xZ6ky4HA7a+g1D9hNpFiCwmAcCrxRqSLo5Dw9Iu5NE4HQSqoDOiEHaCH/g/4zY2MhsOjCAvxPvq/NifTEvFj4rpp/D+0ni0IILEhA5Km/MNRgQTSX0n7GvJgGk8Y/5zx/4wZ+m82nHYE/KdTo3+NnxYJMCNCxJsngF5BADo2EZBC+p8I3PsXOA9exch/UrxgTfoe
KPi/qzhOA/abjmdncnmA21/9QYFfEApJKiWbJwBj/zhGlac4HgTLP4bHItSOVCx1IHBq2m+siRLAj3q/ydH/2/j0udHwmJuQZYKnH31MfwoDYDZ83ngrCOAzM3teJpD158SH8G8GZTOcNzjAkSGKkBMLrQn7f+Yg/yVQ/DldKISCAZWQ/hv7N3O8CMsI3QoCOIpbIALw+9gVhiSQ/pspi0pqoH9TB6dywvj3WxdVaCP/495vkgH+ZUmXTPlDiiGQhDEJzLQVBLCIy6khAuKNh7DhAuQ0paB/obROU5wb+uJkCaCH/h8pF3s/QPoDP5PLWgWF/4tC/zQSkubxlhAAPvcF+xdCS6/hQyAED8gAvMRDV6qE+vWYTw5nxv1Ml9D/XY6dL8JIcV8vp6K/vIThXxYBEBwgpekW1MC9znFTAwscNSzCBiQCZsQahUojkFgV2URNNgJA/qea1dG/x5TbDjRe/gqCpUL/hgCYoGILCMBEAKB+0QUrEM2GCQQCWQ/LfzAFZY8fAcbGTw3/Y/aTMMXbfeA/c/kzJngzpyCAVNEt2APodRbxro8mCaS6GP4Edki1I6iC0wDvQUNalP3a+vGE6/+w8H+wf1fZnCxLvP2yFKzon7qpUFtFAFBMpQlOCHacyKT/ypaaxEExM12ybdaeCRIA8J9t/D8B+ndtu51oc/oJ6GMpVhyA2umWOMARiTcBKQ80wykwuBPAsPkcMfRnQ6jNnp+kAwB+CvV/cfGXKfR/giUgWH+pf8QfsdSGFHhmawxA5Klb4genV4zmYP6xUb8dCfXAhPELz9Q/YcPDeXe8HwD+Zbz7IUv4Rv+Z2goCKDKAgLQhCDY8is1BVBSlaZTGZtomBIDop5PFfzL32spcfHa4bWeQ/yqF299xvqJ/6kKWviUE8BnG1FiyQLdxChYsgMqQ/+M4LQyAuBMlAIx/obn43kT9gyVozYjxf1r6f+EAYKabd4BO67UjsAAppAAx6t/Qn8uEYjgvB49FeCbYwQkaQAvsP3RZG/GbN5BtLSJt8KdkFD/dCvwYARE/iWNpdn8FmD8T+NhcFrvCkSvtSeI/Z+pf3P/EdEwBEQbExds/QT7UP85xAv1vAQF0fvTcXoEd72JJYb2F2f3hEYaAAj+UwjJ5eoIZwKfWwdjnqnj2l6nM5mLJVWb7M03lKAEoO87jLdC/kikeA4D+ucTTf3P7PcVucwa/TZLfTZAAOtZJ0D+++3MaLt5FaJM4wsvfoCJGcYJJsQKGADZ/EahlnYACAIqJAaS/rjThn6Nv5SneCmAs8uF3Dk+uHVzHOkh80/kJp1KCAlxC23j7RecyG/p/SQA52ZoMiFIdMLz8IIWK8DiAFuEfj4UTRtjLk7sJ3bFezpOE4btHgx/4X0IKjFffQP9DApBbRACgf/AqyHclN+l/mtqRm9ksJeZWCODnKb3/vrnJ7YG0XtC8Cx/CDR30ceXSIFJm/4tktMqABPYqh9hMtiIDUKa3CMO7rxKKHxeyzir8gwNATXz/a3O7J0UAvc7hPOGMo/3DB6NpRnVE8PJTTihLKwIQFQFs1gHus97IU6LygDn49BVXnLHM3IIr+2950n7r2c6kNsF7nQdIlDDucgfSEUVplpIoDVD9iH+FANxIRVuAv2P9JheQWmD6wwT2nAD3t4kudj/wfZAnpH14YhlAr/NmzH3Wdvk84MezaEKiOOjjJUgxSgBRpJi9+YtAoH/c5RN22PDxHNjMXsPhU2biuOlAQ9g/WJObDN+yNPMAfxQ2ce47ZQryX8BvCFCJIQGoNtjn5glgu/UCge+qSeJwID3QOF4IRf2nRfrX9okaG/9Y1nne9dzS/nFkndIiGBgHkBDyaJkDSOluTQlwX+cNQnELqFkMGgfzzyiegVUvcL0kVh9MLgGYsc6wEPCDPjAxMSdTA6IhAYBfRulKCYAEAJXaZvEvzJ3IaRxQHC2LHafwMoDUhJYPcN124uX0VGuCJfD5qInP3gE/PtPNJFH9IAf7B+9cSwDZFhBA5xOqUsqaUHWhueO4aVtg5mWeILi8y2P2rxPjf2vf7ks0xJGfoVfuxsVM9yWef6Upsyv0hgAyRjZdAtz3dyck8EjW9DJY3yjK4AeB+jcegPsQXNt/Ghf/xq3z3KErdjNJwP/xVE4AMxM56Gts/4DZqXm4XXgAqmoLCOCQ9QYhge1B0sk51H7AuSSXtHJ/KMRZTE9PjABaC19Qx0u457Bc4nm0ojIYQAQY5ALxr84AVL4l+OM48pI2omXF9m+R+xWz4puuplcmhn/fwiXlcPR/bMULkFNN+30CJVAOqgf8wxpwiwjgkLVD0ZQ3E554nu9mzLXxDETZ5SOMJGRETS4BOmd9LsPEdaNmQsxTJJWrOMgJ2D9RNBohAJvjSfWmNwG/tN7AI3CPYzsgF/QPTpWX1V9kziGyWL057hbIhq2z1dkuPLB/0D/CT9EAgkAGS/1+bM5mTApg1oBH9hZEwM7ML04FhHuM4Xxphe4fY+JZub8fzos8fbMzoX5Qrc6zAj5I4jVVjNc9pFJBP5dAAEskxbPJdEgAPFKuvQX4f3sqkL7PmO8leBdO4pw0WtCfaUDtUE0PTKohcsu6nIYelB3zkN3jia/Ssk/ABpYDTMoikwAWEcBFAtj0HkCn94sTRIVhmzcdjzPWZhh3C/83j1C8ZiqfmdwWaG/fGT90o3bTxQv60rRqC56KCSRB0lZRJtLVBLDZDKDzT99/BHvB2RzHywPutHT/sv1WN2wS+f7Y+DdsnR3rAA89pJ3C/6mC9F+JAB0AM5QhAcitIYBO69ugf2C+rhO2FfaFiovwVzRfxe7TnianJmYAHesRt+F4YVPE5rqLsIM+OfFUDqsgqSHAdEgArr15Aui0fnEATClisOptm+L4Cyz+y0HxqH8nzHP5SmtSGcB9pyD356GjzH1vCdlYoF98JigIoAoA6ZYRQOdH95ygEZQ/nnF/iIAyrTY/0QH80PFi8scJ6n/GdbDtYWTuu2KtD/7//SMxXgBitstGCcDePAF0ds+cwaYX6P5A/1TGMeScpv1AZf/dIH17bmIEYB1gXthNGraJf0LapE+e+g4QACwAfqx0hQCSLSCAljW3KGzmeoDfBviQdaaF/xdz0nECURSQvb2JRYADzGmExv/N7SQ77se/eemDOAhwgCVzq/ynJIBs0/itIypiUQIVsELvj/Hoy3SfMF3RcP5EEpAD1oQSoLlOjze64P+0eO8hZT7Q71oHAqgCCbUzlw4ZQLZdCIibJADAvxgl7QT0n3A3YlQU7l+03zT8h/p/amIEsNv6CeZ/5jGiWQAS6Kc61nE9gAqYZS5e/iqPQbOtIADLOg6VDm82IQYIM/1gRf9JoX8WiPHbrm3UOltf0jAME4dpE/7g0/TJO3usAxqfP0MAWIkAQADuVpQARyS2mvDczFbockb/ZvgA4O96zUbDSQPy3qQMYPd+0cQEgKL/E9wEW9YfWtYp8EyCJ2LuSgAkvG232WbxzyxmUeSHHiwspJqkOPlmhfsDftC/owKy2No+Kfv/C8JvwN9Z+L/s69eszikzFg/00qa0pAAhORAA23QJsJdzhvSf+JAAmw44w91PHEDlOE3Q/wR3QN8286gq/yeAH/y/c0QHuRARZijVQThhCRLAZk4BtgMB7oW0J5xPmE3jofmb2tcMCQb9N6VON7OlvbECyLrqNh0/5BrrH9wCCvTbv7SsMzG+ALSzggBMGmwIwN0UAbTmrJnj1G272ApJBkvFnrsa8h8OoGo4SaAn1hDyS5MAeJ6q9K8GwbPWl50DOAND2HZURUA0AM43SQCt3QszixSHrWdQ+i8tmRvgK/BL/0/ygHwyoZdAHevb8w0nrOxfyjQA/29ZpwINv4PEvEIAOCgBMoBNNIVtze278BRndoJ7TpGI7UzZ5dmvSQCxMbgzz/VmHGCDCVDvNZz76yWl/nMZBE/9C0Sfi0DOIo1Ye+UYjDB/kwQApH6FQlkBwd+mUGOpaud/
OBoB9R8F+kRrQgTQsmaegprT93D/AyyepHnwnBkOSvAJIESmaCUAGAKwiRzbAVqIH78jmL3A9nr2sPVskf6aCaQhG4D9T2wH7I9eI0zcof51cNbqbbeuYucXkdnuCAHIZJMEUOLPKB4255BjVju/7RH+b3gMio9JFcC/uNeDlKvpx2X6S2LQ/9EWZIBIAGiaiqpqCThXLsvHJwDAf5qB/zOIK5D+Bjn4gW1XvfdN/QvR2Fd9+cakCKADBQD8lR72OkL953J5xy+t1veAAKACAALA4UilARQEIIkeH//npyNMeyDPJgGUGqqavJCYvvAF//t0SXx7QhlAq3UfSZxm4tFiAwSSHrD/liEAdAnIAFcIQIikvSkCAPwnmA1Ztq2IziUUnazoPFsOhjDqb3gJGcgJbYC1Wq/hbTSelOEfsv7gK8iKSvyCsXZ7mAEhAWR8EwQA+E9BRiGpbUPxl6ogZ/bQ+43+EX/opn3y/IR2AL5v3eVgBZCWD74JRf7Dji14URcDwGoCsIEAxLgE8Kn10FsRSyk2AMMgEEi36IhXNIZHAwhDx3fJQP12Yv7/CiQAfmgj/hzKexXMFKq6SLQwBJANHcAQQDQ+AfyT9bnCkTd47oVzcQYEe09X+veLEcSOF5GAfTR+39UNWWfPOkyhAPBcUwBD/GPBBdx92medwe5fEgKAO0IAPjjA2JtgP7Kswxne9kf3J5HL5EDxKvc1+U/oNJumD4cWEyqAj1rP42103y7sPyeRrvADQwN+xoc1sCEANj4BAKc9qlwlbKag2IoSLgC/O5yKVPh/E/Rvw189MyH7n/tpF1KucFgAs3gG8Z+zrpI4lxIqIK5oJcKUQGMSQGu3ZX0MBaXIWCaIAi6VgekK71ZjERIzG82PMoiMz07K/39Fw4YfeoX2iWY54J8zw0GBACQSgF05QEqi7vgEgPifz/C6oxLwrROuyJJyy9q/nAvkzM83vUgFZFtr/Jb4MxvC/5qMnISHogyAETH6xwiI3b9GCMAwgF9EwAvjrfWFjxklFPJfopdw6iwJ3GosnhmMFoagf4/Zoi8fmMwtGMAvooa3kgC4ctHgHxLgCgEAA0h/EwTQsb56PlMEKkBcAO4lDPB3h/B9MxsZVgAyriB/4dyE8D/HsPVXlQBrRof6x+MZIIA2xyq1JAA8u2bj7QEAnoNAfamNBZDUEY8gCWa8jH7G/7sexAAf1qdPf23tnggBLHSej6AAdGiBP1DiYvVxjwvMAFzWtiv9Uxl1IV8fbzoy4H9ZKAE5Jd1Lpcb7XyTgCR9xgKYD6k9gjfpqM/g3RgCvp2GTQdKBs2gl4t9jLA8cAAd3jRIAhkDPEIAchwAWrFeoIlLJAwfee5tqPP/Jc88zY7HLwbgeGEACCZce7P3Huc5kHGAfBIC2r4oECEqyI7u/98MKPzH4VwggRQJIoAYeE7/CK7awACe+q4ifuHZOvNDzRhbA6J+msk8OTooAWxx3QKMKv31xodK/wBfrGQQoJAA1SgDjZABAfw/YWPDQUyd23Etj12Up0WYgImY/xhHQFsD+Kek/9dqk9P8a5Y12mOQmAdCSPtar/HWR6hQJoMoAsHVJ5GXReARw1Lr8AuheqVPv3WfdS0niMoiwlfq73VL/XSw44uC7z23iHvSGwtPC6ajBuU/MLLI4R/ydIQHg8y83cWmVAw4J4PI4S/1rlsYHnj58EH7xkSQcAr2mDmBG4BD6ADwYQ1sB0Q7y5yd1C+7Hp1nDhwQA4cs8Vxf3j+AvCSAdZsCym+A7PXF5HP//DVOa0NNv3m2BAcBKujSmTjNcETQEsDZBdXDg8oT2QBZ2+BAAPWF2gGMSXbQK/JABpHgpEk8nlWlbaBbAT7KCAH64YfU/C7lTdNfvPn4BfnU33qjIIMI6Be8jB5if+S7iD+KnJ6R/DADNbmSGcRNs0//YSsAuCKAdjRKA67HIlVSP8Rd9qCIlT715GL/3R5L6EROaOavVj/dCBeCnL47ZDGjjBLBPeJAAMCQACSXZEP85QwBSRm7SXskAxyeAPdY2Ro68fMjsu7V+SiiHQljzhlMIBn8MA+bIVfblxN4B7BN+w/Vs06AP8F+0yr+4IgBskZquGAAEKH8sAvgB4JfxgVeQ/lo//7VQHo9E3C7xm9QfFyAyL88C8tCkXgL/j8xrcI+TFDNAbR+x5kbwIwFAiq4KwRwICSCKxYcb3aHa3XkuitRT21pG/z//vwiFBEgEboF/vokSeonZHxdiID6Z1Evg3XuZE/lJ0aAxEPkVayUDwCFlBQFUBFgRwIaPAXd3ns2YPPnKvyD8BWy+2XXBHrxK/0X4w7NhHJcSvP3cz7dPiAAsMc9dr7jnpmX8sPW6VRmAyJEA2gmnQ/1jz+ixCGD33G/+9aWZFsLHHeZnCeN4oSgswXvo/NxlZigSBsAvJ/YQkDY87hcXPbXMz4/gNyUQ7tGYmwoFA45NAL29KZnp/RZ+AvxnvSYZOLskUH4X+Av6i2xz5YwEj/Qm1glAOR4PlaCof0FG9Z8aAuBDAkDleGMSAKQa93b2gVI7h6DqsM7iVHgbHGAk/CVG/3jWHAen9k9K//uF7zEvwwxQ6jx/+KV9KxmAjNMRAkD8SADuOARgWYfuNZDwhWfLukyg+IeoM98sQ79Rv1u8u4QE6NSmEqANEcBXdsh8bjoeQMB7eCUy4iaQIQB/hQBoGib2mHsAreLMwaRD3z8swa4ooaFfbIDCr9woKzhGikH8xcRaYZxVzShxr8WPKXAOObDrJkUNrDZHAGVi0WsZ/M/LJIG0g0LO6/vFArRdZhdHjSLQVyeHP3PaiW8WHk8AR/GLGEtAsFS1wgCezwoCGG80WGeu0P9DkvuJIsAnxQ5YSf/Fhes00Kcn9xAoDbnbTU3HUy2CUX0dJzmUI9xdSwBtScecDNTrlfg/h1QqoXEWJpX9t/FiUHnheEA+6PzTZAigZeVtJEDz98bpCH4kAHwaFPGKAIwHjE8A1sjV5j2SAmo8VcXT37aL1wLt8pwBAsDSkUldg29ZOAXeL957xqP6x13wGAigXeEvMwCf+dFYBLAqHxK063sU8JvTr3Yb8avyqoGUg+Dz7f84IfwyggrQRXxpTuNHVum/JACcE7oFBDC3ov9/Ecr3krTCP8J+5sHF5PRvWa+ILiQ5puOpFhB4RpbmCIHCiPJ2ktGKAUU7HJsARvB3JAMCkHnbHH7ge4jMphX+VAdkc/g3RABHIPHsUnzuJGX+8P9aTQDwu9iboTKATRLASN6FbwFcKYH3IhwFntlqpOdAEOhJvYODPA/qzsRQL0SAh/ePEgBOqRF8FQGmhgBkuln8JOqGCaZXBX5mq+FdIyJ0EFgzk8MPAYDZYICw8g+vCgDEbAInPlfYp6dYAiQAdxM3AQv5UgL+KCVuewT+sO/SRPVP7K6dMGmIZ9XEr5IAVMLXEgAfOwMYCiaAEZHcNfgN9w9f3MtAH9wc/JmNGQBr8+KhAwkur2y9GQIApbQTDw2gYoDQBwKQmyUAK02SUEkBzAe+v3LGUDy51PrypPi/Ze31QaPCTKqNR/G3rKsyxwAA+EcJwIvAXDZLAJZIPIfhNcPMLC0qv3pxCGrQl3uTw++5rm98ECrbmc5aAhAR5OdmeJdtBvh4EC9dslkCAP17oQ3sgt/WHLCv9BySk9X/cQ4hTUm85kvi2ZdG/lOrIACfJ6zKgFS6RQSgugnOAYsq/EIMu05hp9RNfvcNEcAzieJRkQGT2VZvVQoMBJDykgDs4rMCAbQ3TQBHn2W+50tJ7eqG1UrTQQgA+og1OQN4KqGcof/LnMwemhnBf1WSIQEYAlwhALHJAH0288OmIKm98tC20j+RcTBJ/G+HNoQ4YCIlxOy5VfpH+5cR5Op2JUp53lYQwFnmh9gKepj3jri/1JPUf+94EmXcZMCQADw3cvZUZQA+99kwBUp5UQJsykU7vb1gVQnJwaHS1fiN/ecXehMkgLc5TXDaT0ryiy+P4DcOgATgAwFk
QwYIu9gfYXME0MEEwInw3a0Q1+g/DuILk3SANuW2GUgvLx5cjZ8QKmjieyspMNTA4ACAf1ME0OkI3m0k5Br85igKEoDJ4d9t/cSDJBc7kSm6OLsKP5RAQABuFwggM4IEEHo4u3VzBNDpYQLkinw1/mL0EOg/n5mg/hcTfO+N9k/I7Ejp3ek8GxNsW9pNDAEU9p/y5hYQgEW9xGE5UQVmKVcWAPlvcd/kMoAfWe8wxU3bY0IetvaNLs0jSACUdz1ul/qHFQi9DPvXbyZHa829AgmAo6QZOFDgl5X+8TLKmdYm7kFvTH5kvc0opyYDI+fB6kfxFwTQDcsSqMiAvAgThk0S4DtJ2MAhEKIYuFPZQXEdPT//emtyBHA/V0mEBEDpKv3/j4IAhOt5+ASeZcxYwJYQgPWOFzq2zKlcJeVlbHm+N7FekNbBlFPGTAAg5OmRs4f91nvEEICX4BZJYf42BQKINkkArc5BF/DTmKTXwocCiJ609k2MACAFVnZUjD3Ul/et+i8HUswAEmxca+a34yKoMGRRJja1C74f6u7ESRQh4rr61y9vdgE2lAEo5WIJJlVwdt+nq/ALJADfayZFBlRsgoURlED0qzGPwVB61gc8wWEwhK4Fbx4j6pOTww8ZQKQSKMXBxhdnetfoX4g2Xs4vJTME4G6yBOh1PoAEAF+filXQC9Hy/MTiP5jiKeoWXX/BA87s6c2N4D9VEoBfEEBWEMB8FLmbJADrGS9pJFJfg93gT8/0JpgBwIehGTMhSJ231hiAGRCQeCGWiEUMAAMAAoDf38xwyB+fuwsWwFVaEHKt/oW+1JmY/SMBUDsq+iCeuQ5+JAAHU+CqBPKaSADqWWv8HOUHvZ94XiNR8RrfL/UfP7x/cvh3W9/NbJ4hAbAj1+BHAuDhCgGAAYRh5EZEbIYAFqz3m16Dp/pa9Dnwf/zwJPn/FGXCDP4gKv7EOrQKP87rEpkHVV9WZUCUO5slgJb1eQT6j4DqyHX8n+7dPKyNEUBqRr6TtRubsDZrCAC3ipEAcILR2fEfKy9Yn3vd+bAt4+ssAKRFF60JiiEAhm1gmeys+S8HbJGmBQGwkgGgBnZcd3ME0OqcxuHDXMSi6L+xYv55rsnKZewJZQC2chFZRK+uun2N+KUhgGaXmbO6kgDYZgngxxf+SzgfcrJW/wA/j+P0MWuSWwCnqC1sIAAwAb0G/1W8lS9YWBCAyYAzIAA3iiT9w/j6X/jyAPh/yOJcroJuJJbZF5u/A7EhAvgjjqeHDEB9sRoTrA2O7KFIAKsjABLAJhygc+FVx3N8psm1+s9joT+3WhMmABsn07LT1+IXdIUAihywIACiPhwf/x5rWzNseJFe5fyF+etYBrOTxA8EoFSE2xuutK4lQJoK3pz3ovK2wpZkAD+23mhCBRDF15h/HOd6svj3Q5i3pcIpZUoeXtWCbbt1Fds2FQRQmX+muNPGCenjE0DPOslCnIekR7HHKKB/ueoqwoQIgCrcAaBrvuqQ9V6GDmAIIGJlEMg2TQAL1jHfCR0u9VryQwMgenaSARD3QMwgbqHsfdcEB0MAXSCAYQCADMhpR4zQTfTEu+er/8NxnETqtbEvxh6E8WTxIwHQCHc3IrJvLQGg/lPs3O9WDJCh/oEAN7EH8OnchfsbYZOLFf3Hpeh40vg7nYNU4WY8EMCarP6cdYaVBBBGwwioeIMjAfz72PbfsV6B/C+MsN3Uiu8D9lhrKIr1571JEwCEP+x3Lq8lAFZEwKbPoqgygeamMwDrKWx6w4LK9+Oh/oH/gqDVmzABAAGKVLK1R/tIAPgIyAudpNgBYQUB8IhJOf4eyPetX887kEgHqxKfCr8OXu9NlgC+i6O/FGX2mkmkwxJgHgjAdascAAgg2hQBfN/6TXM+9KIgzlfpX8fYgTAebJ+w/p+h5jSOUtK7lgAwM1xNAIkhAPnaJuz/Jw4sqQqGrL8iUsZbkv9ubA/AEIBUa5vcHGrtsLFjrx+uEEBUEQAdew9g7uhJtxE6PhCgyXn0KvxaH+u1pkEA4hr8JQEor+mMlkDNggC+GvcvnFu4HGEPhDgw+OPyB2MJiH92ovZvSiBDAJG45r8coLgJmDhDAogMAbibI4AFi0EC4JEgj1drH/xfxsGk8bf2QjjDCjhVc9a7oxcBgQAEXUsAduIYAtgz7inQ3I8hAYAEKED9r0IPFiFjcrk1aQJYFCk2fqAn1+w9LFgnaEEA8z52bEUbcFnUbCIBiK/G/3QybIbY9XaN9nVAKITD+6zOZB1gL2hZyvQa/K0WlgBAAJCur2yCsYIAyObwe03VX2v+kP9TEuuJ4/8jpdjzMlt8/cYE0HarHCAyBLCJDGjOetprhqG9dB39p4D/w8nrXyg8A5Pv/9Z68d2Vv71lPWIIACweCGBYAyWOGeZxePy/EnuAeKR/XfuXj25JH5SNPQYy909TMbvaAVr/86uncEQIBQfw3VJgEeZNBjD+RaC5wxySah7oa/DHFDLgy9akI+BnqSGAtfjxIoidKgo5v+MPN8EYm3cScIB83Me6nbnneeg1+XJwHf1LcvHCxPHvNS1/lTq2lgCBACAApH7D8cyDzYICCgIYmwA/tQ7jJZgkuBa/ngb+jrVXGgLAQ7DrlEA0daFgc4cJcOZjBiDGngzUmfs4TEInu47+Y2xKdHZLEuANEwBeyVnjANutLyhJiwhYvdkFE3CbmyOA/2y9w6NmSAYrwCuhQhb9aCfrADkoGe9BrcHf6xzEcW0qCxtOMox/UAI1kygj+bgOMGf9xGdeM+7rNS5Q8N8Z68tJ4ycK53TTazMg64DADLBrCIDzIgK4QADYF39cNR2y3m5zo3/AH6yyAGwUOnH81u694OWSQBr8kdUZbcPX+jskQEpdBwjAHaZAhgBkrsfeAfkLjxwv6AdrBfhPksvWp9akCeC46QV1jQPgwGQzrhwJYPho260IYMyrGvsPfcDtpMmuxR+AG4L/t6xJy1nTC0eQNQ7Qsj7AwcCKNRsNIMB2YQC4B5LgXIMxCXDh0A6wnyZbXqv9QEMhqo8s9CaO/0N8hplSuQb/gvUmvlWADLAkgFL/oecyW5DF8fbAtlufsChxWF9fT//64qEJ74D++k/WomTY+s3O7l1dfOBjOMyAORBAu10xAPObnGVjzwVYsHYkLHHoWv2bWbyS7Nsi+9/QRYoZQs19lDUp4D7rc2MANkRAnydDE4AIYAMBvDxmvDnIIp7412h/acmmZIJvQEYlp/I6+FvW87nEkU3zQACV9ZsSKMGm/hfGxR+5Ng9B32vwBxnaf2ca+HGrX6TXwz8kgGSofxxnjIMtxjut7nT2n3CTxF+61v7BqPTFuyeLfLe17f57zUBYIlj00WoC6C0cwQyY8kYjHNJfQQAQAIIx9f8B427I+2v139cQVcmW5b8bcyRzI1Hm1xDAowSyQySAxkrbLt4OzUBbScaJAB0gwDaPPLmWAPsBU0RPPP838npxIe/45e911jgAEUAAkdNodEvsaAIlAYxn/wvWCTCf5jX4B0FEZXxx31QIsHiRsJYAzlkPmZnFCocGVF3LQMKQ483ZeDz8rfeixA1J/xr9R4rEFyed/nV23/sXznAAHKEuW00ALWsHBkBFfSCAFf0jAdj2eHMBIP5/QDlLwmA5GCwtrfL/aCv9f0ME8ENrtjiOXmMAHetpIYEAMkiBvaJrW1IYABIAIeOlgAfaPAuj5WBpDf+5VObT8f+51qPmPvrs6EtAkJ9bT0tqK9t1Gk636FlnCmEggIyS+Op4+E9xlyL+4Fr85LHXt7emgP97h7EEkvlDq5f/H63D0hBApf+CA5KmBwQw9nDMA8yPQnYt/wP+eLY38QKwZX24jdlo/Xab/fsaAngeSmAFJbAhgKRMAiI/5DjRerwS4BPaZpEjlpcGKEuQ+Boe6Oeu2Er/3xABbLcuGAfQqwmgM3cZMj2lKMNRlV3Tt91wQOhxlcZxvHEHgOU9E3mq6/UHS6tSoH7Mgf+n
4/84rQg3QcmlT/et+f3fUXwECBmgU7StT0wQmPd8RnOdj4X/QJRQz1ubAPbzNtQ/j1nW96aC/yyeghD98toA8DvQPwQAHFWHUytKCygIQI+n/wOsywr9r45/nKL+p4Lees6WMRKA+4dVBNCxPlYEb0hCBhz6pfohAgABKMhWxyCAQ503pOtmDiv9f4DujzTQJ+D/Wxr/NraWFwhOhQqOrXkL9lAE+b+ikXEAzzQuRgMwBKDjfIy17pxRoQ0JUH9psDSSAfUJ6F9Pp/4v8GNGs+YJGu5WjBCAVw6v4bwkgI1nQB1rz4EstL0mBLzV/Ce5yOPHpoS+Y13Gp/D5GgJoWS9HarX+Cwpo4uSiWI+TAS48ojzGm6j/0Qy4nyc0Bv+fSgHU2WM9ReI8pm57NQHs2X4XTvFRGc6q7nYrCmh3vUThWN8N478PUkrG1Tw3/GdWYAk3f4b+v4UesLHBINYx7Ia2hgB2W89FZiIcOkA1vggXodlN7FTnYxTB3z8gPBY19fJSfzQA9AUXyP/TYgDEL0m+hgB2Wy8wio9/vMoBukUhAAQQAV/JjQ5u+9T67SnqscTRa/2fcoi/j52bFv+1rFeUuEb/P7JecU0ASFYIwFDAfBcIQI9BAAudA6nPmBNDAbxK/zKhU8v/gAH++2sYzwR9Z8/fza3erqUCn0g0gAC8YQLEwQts1P+G92v3/T8OqESF3gD0vyr/oZE5hN5KA9iYL/Uu7AULXFp9DDS37zsREmBqHCBcsQDH50zoWG70vLJ19wHp26wJ+u+PGsCS4lJOT/8FfnCAawjgDxESgN0ciYBoBI6XYMIiNrzVsOc9yZlr7H/VDghD/I/1ppL/F0XgV08BoGsCwB9cik1Aw1ECAOt3PB6lQAAbdYCedVBwpubJavx6SSXplta/GyWAVmdHHOdSHFx1DwhokcnUNgGwEa4kQJABJ5EggdywlVkHKKddyH9Xb4D1bZcIPbu1XVA3RgD7rS8E0YPZ1V82w5jEHnjoACuTyzwPDMAVsd7wAlivEwgdIVnF/xrsPyJSTy/+F/jTawhgbt87kAEohVsgzREH8JyQ+0gAH2x0x2ofcTPWXG3/OtBuJOmkHwCszU1PQ1EbrAkA1k9cYdvUNvhX6b/dTvXGHcCyFiFyhHQUP14CAv4T8TT137JekDom4pW51QS4DRQDDuA7xv6rAZ5+M+Q8BQJ4Y6P6PyBdykPdX339I4gi8P+tRr/B77d/36LUS6ueYf7QesmWKeDHEmjV+EpwgCTNA3JqI5zdggUF/Zf+P9S+Dgi34/GOVLaSAfbtlWsdwLpPGf1HTsNZNbzRcbgHNaDcu7FXi7+wjkeZCkcOAM3zD+mrmAbTxt97SuhgVQD4odWLFARAEYVOI1yt/zaU7ION6f9Ta/frn7lMeGo1fh3joFFtTS392WOdeG5u4T2iiVyzCbpP4R4gtf2wMT+ifrzG7hv9byxn2XNVRjQa8f/y+neitAysrd7/2CAB9KwrkgSrCGBuYZutcQ6CGzqj80tD+KULRhvkx3vrX4B91ktnpAvpZGX/5esXbSc0lxdnpuwAFf7eaAD8tY17wDQJnaa3Cn+j7TMwmI3Mrtl/rnOeRFSVFyBK9HGsbT+NZTDV/MfCudWnabyaAAB/lAN8kfjX6L+d2PFSvBH972/tuRozm3qqv6J+xE8TqkkwRfQdIADLeloAAawqgX5ofZvFkAGnbjtcRYBh2OAJIwFZ3Aj+cwvnCRPMM/4/fP0VB3YX/ualrce/8e8YYyOOVV/GhHEACHnzZnh3JU6DdyNYgA04QMt683zKU9WkfT1UfkxiwjmRJH55YmPwboJfriZAq2VTYhf4vSEBNEPEnySu1ES/0mmtm2B+9DCBgsqT/SH6An9CCFk6cqj1d9PGT9bqv8VsJADb4064Vv88kkF8cf3671m7zxObqqbqr8CPSa5ZInMyVf4zBNCxnpYkXUUAc63fsQAfSUWsnFzcLPPgZgOnOmuyuBH8rYelIuj/o/gh/TH6vwX4N/wNe7NaP/z6qMs+zQKsACIvaaD25+edSsABEhro+PP1rQDurH4QU5e2HTEon77neU5ITH0WQOQ9eN/0CaA3G8dr3kJAaooOkCRmgH2IS1CsAc4SxnZOB9ZrAXPW6YelTaJQDkr0RfdD6kUBifuf3zd1+jP4z6+GExn8LuOOZ/x+Rf+eG9nwwZ/vrB//eclk5NClvMRubp7JxNXkVsS/DRHA269ZAOQwkY+s/iBMYgZMBTP4ixnmKFAScm7nRB7eiP6FItzTS8b7y0XQIjH2fyveP46xprN6NBNbsH5CApyHxZVnwt6INELuMY1j5F5fxwIftazdX8Qqo1442gNLEhIlIiBaP2vdBvI9azYe7UV6yPoTNfghbcXSDwhgyIBgAH6byvhSZz34cbP8Sq6oTEJImyrzx7u3kUcDEgwuW7eFrNb/IetVxG8zRjzDfqP6dziLKI3Pr8twMUu6FNtRmjhiqH9z9TjzbC11cGGqsOesj+429v55PHoTqWV9YAfStpnQibcWfyMxLUHOrAe/IckrMaaSiQ7yeIQAI04CGQdnb0X+s/Fv2bMeDi7MrOwLf2L3CTiAayusgEf5H4R7vgr0+XXsXID67z2cE6aUl4xMAcAGLF0eAwueXLB6c9M3/1bvQrB0csQsWvdrgg8BlO34vjeyBIjf5z4PdH7s649u0f1nLskI8PO4eHNRzkFRPscZQLP3Wb0f3gb+37MuBTP7VvR/Ogo0tVlb2t0VB2gU+B0vYzwOHrb2fe1RcAdWaOZhkjEWeiQezkAA/DQBg5B6dv/twX/7rdlVVDTzNgTAjLkk9fzVDICngjxKpH7E+sd10R/o36asyXS8wn6SqIRpPP67NUPQxyCA1sml/sqerfUqQQJgHIeYrjF/XIAmD+L4yjrw/+E3hCg34iHDFuulpJJyT8WUnDlo3SbSs04OgoqJOguXv0MHqWIRpx4k/MgAzRX4EAK7HLz50jq+7z2/mSW2GyWeHZfjf3AGjUD8OSUPH7tt8LdODpZGfv2dFPRvu7bAu9+jDoDwm1xB9qZPf+13hdLu2Vmioog3o1wOR4AB/raX5Sk5fxvg71QGMBtUBLh94dn3VJAD/9tQpvvdFQ8oDSBxOdXki69t3gP2/wLit9shjYfBz9g/MMgttP+ZcTxgtv9wtQGy75QaaEltLl3OTQCcd1YtgBcqnetTuztfg/+1vURGbuKEOGFgRZjnEkm/mLVuH0H8KwXQr1gQg//7rB22OdhAyQAl/EbT5VFOvg5/y/r2vy4S2uZJwxM4ZrMYAWfwcynpldsN/2zhDXOt3gEVBKnNXAmxzhuNAGYJ5r0scnWgT/zi6/T/4RVNXQ76p8TMwMQpqNhmz3MloadvJ/xYBb0+5K1jChIALIAiF/jf9wr9NyoLmHejiMTxqa/pXvY967nFmGL/g0SWU8CKNYg8Fsv0Fup/vKriQvmBjlozVC5JgczFGTAAUuD8KAE0vCSJ40DfGL/ZIe8cuChtFoUNjs8qV9w/8SmhEgLovtbto/4Za6Zctt3W6++IQGVguRzbYbaHDNAY4ocQmOd64abwrblFIoBBAX9ajb8G7dPM94AP5cO3G/7ZwVD/qRwIxVzKoywpQmBzJAQ4jkfdNAjiPTePq72rR8D824jfpH9pavSvzGDs203/KxV9p/X6M1QLO4tSHByM6l8bAUJYGx3rEzfXf+fMRcrA/h03HZ2CyrxExim5lfqf2dwX7SO2lim17YQD1Y9EwHIFwsjjtgri4GLn+6PDlIYRtHcU6+irWjLGfCgZlV36v0L3T2woB67iZbvbKgCs4N8vlE6hAIxCjuMQDAN0RxkgSZLMjWN9ceH717sPtnAUf3ieBCTi3AP8iBuDH9hBCuafEZHqS1brdsXf05DgQgJMkzYF/ZcMMEIA3E9oRoLgBvgt1P991hkN9Bcl892sGgFvTADyqlzSM7ed/ocM0LOwT7htM+rzNGIuZsHg
ASME0PSTjMlYB63r4V8wbZ1a1nnQvxt1Hc8u9G/+EQqrXynPW71biH8z+4pzvefg82ErBNWNUnCAkgHKJCj0o1Qva88VAi8yvTVnrb4R12mZvu7bZ2aJAPdPHMet5mqi2O2EwTffe966XWVu4TV8HpyxyPY4tbOKAXwvdLD+Be6TS0vAYozEAXl/zvpyDX60iH85O5vnArMn8BYzUrASMH9CKLmd8T+H4zkU2D/nBBI4XpXB86h/wK/IIPCS1AYGiE9cq/99uDV64SSgBPPnTtPFsUPDBYiSSObp4u2LH/z/AihIKUYTH2nAMAB4QBEA0AFUvpR4NjDgAKrANfgPtRD+vWdntZZ25IL+23Y2xJ8CfpYTceT8pMh8HPyPxGUrlAg3wpmx/6ISBOMXMT5hXI49fMKoB2THA5Aztnq9Tzs9I/gtnv58lmCkh+Kv4UVmpmzJAKzNoBqmi5bVul3138Gp0LnKmAL9UwUMUKwAbgZ7bRtA4wuWgCeZknpJnnoI2K7Vq8Qq8C8KkWEBYQ7NEX9pASpiOBHv4qW529j+DwRaU5VB8Z6nsA5ulQOH5iUwCZYGQV97CYWfDuJTh9Hpe6sWYPvnuPPleYk/1D/ix3+iSMREXpze3d916P+gBvtXNuUeNoW0ixhoFsBLXAUGgB2MPQ8fBQ/y91bjx+/w6zdnjxBic+56UCxiH8lhCLBdO0f932r8M5vR/7EjQFHG/7UwC4D2z7EXCLYtyyHxCQbBcuD7+Io8oOrUqq3MZ09dOQM4PcdpQsRsJthGrRisab6TIpKShy6s5wrBdGTBemUxjqF0s3kCn7U0AIwB3EX8gDkGDhwMIi+iMo+ZfWC0PeLcidNnzgsVJWET8Yc+mAGOkzCTxWnG8M4pOfLV7Rv/jloHLwaxAPuPEg0OUAUAv+vzyBZmmIXp4QOFvCCQA6oTD41+/dkDl86fMvp35iFXTtoFARYLkEUU3D+eva31/0IMOgL8rkegVFN2wQBo/5FtDICYJUiaSso4kPTEwVX6P3AezIbh7QHsJJJwXjGgoorZ+OhAzz57q/GPTwAt69kYdAT+342WCM7LQA/AKACKVCk2DtCmh+dyvx1GuBwqsp9ZXNx78PDexcXjR45I5nK/WR0Yw6q5kZmqZ3JpBUUQOXjh9jV/4P/XwMZlxmyfg65wMEhm9gGAyDIbSjhihhmBByxTz7clETZTf1yEBYD/fwb4ce/c3B0x6TK2EHGrHAiSaljROL/csXq3K/6W9VwcxGj/7STQgN8QIIZAIDLALwvrB/x9N2T4S6LYO88sfob/O37k4hEJWZ4fOvMmXfZ8o39En6kCvyDHZm5j/besd0mACQDlCU5qggUoQwDgsCnFBtpmosdSnzVd0087VW8/g7oHOXLxosDD41L/odF/VDFApgjO/pqdgP1vYok/BP+HzD/zWF/nRBoXAJP2gcqZoqKkP0gD+8vS9yL4DalcpHkIc5AuJsWtcacolwsDMP+NMSVjSfd+MYNR5vZNgJ8jRMfwaT2+BJkgEqCyDX7uAgEIWRHAUn85iMIEooBQbVBzG2GCnXRNrVRUi14XvqxtuslnEEloHKfks4ML1tb0fr818hpO6FO2SvhSEBcMqLKII5Mzgz8uG/n3l4XvMfwdabuIH2gebH8E/3xYEkCZAlEdU3L8Zev2pT+DP4i1UCpJoL7J0QCAAyNuAJoAMDSA5TiBJJDipS5smt1mhigS82SwWegfmwi5xgEQPzCLXMTLI73O7UoAHch/CG4ARh7F0SV4bSlVDLTahQQoU6MGsDRYhiDoJEALkPF2UdcmU6w2y7EGML+JlmNnUDDpdO8X1u0uMZQ1kMID/wWYCkERZBur9hF/OkIAA6DAPHG8Nph31C67ZputgvkCP8Dvmj5ygF9h02vIKM6cvq3BF/qPgfK9qD/QOkf8Rv9e0o5GCNDEgOW+8kLOil0SxNkexd8o9d+GHBhnDxGD/8ptjz+ALF1kXXcA+GMkABtSGtBkO7JVkQBUC4BJYDOJTIJkUj1jAIX3D+FzrAGwsU4OidXipQkBGZcA9luQwkJWm/hkOQi08QBM6TxjANUCrAxzWR5QjoP+fLwrULyVGh6VOo7po9HlGQXilJhYHIYS69Pb2QB61iwVA5LxRCL/5RgBMxc3gAoCGOI3VdAS5MGywJ90veFr4Qq/+X0/cTMTJbCwOP7o7R39QP8Xqa2Fzbt0eYAGQAB/wX+JiYAF/qEF9APlh11u9gi86rXwUP+hZ0JghoOXZK4B/+e3Of5z1kU8AaURFyV+Wek/QRpfIcDCAfpLFHtkVnvEN9Q/9lwF+58c/PEIYPt2sP+I0LbHBkXfDggBFPK7Yv8TK4CKActhHsFgua8pMyu0+qYEGgAsQRfKftNzGP3/gmWdu635v2XNKtoX3Fd9fLevIQXE6zDgAAZ/Yf95CR97OmMpHKQMFsjrFtflRvE3sXsUznsp8Z+8zxyQ384yqyIN+o+A2vv9AcQsiH/gAGHo88oBSDwMgYEGFyCQIWDk63rX4g89Fwfvmp1TwL/f6t3O/v/pOWtWsxj4nwF+tP8YCnzWTsz5V2H/K/ovHvYvBRLMH3vFrcVvGCAxQ3SQ/QH/zE36fnTmpk8APdR/IjOfk+U+oCNFAowJAHI5Lwp93M8rtrSpOdjDbQG8NJh4q/0fr4vxDLkfn/7FsXhl4fY9+hvit1nAPFQ/1j/FFljURnb3fF5Ws7gAxZ6u2R7KwCooUsAa+Hhg3C53jSFsaIm1//bbG39rliaS+a7RP0R/swOMAbDI5cvNzPJEt9I/ztWMuL/W/LEE5hV+ifgPWda+213/MpGCA37Mf0v9u8UtGB/VX2Kv7jQovOFA0fp5N1x1V77Aj/ovHoDFRv/bb1J7TD8D6FlnZ5UH8V5CVDPmj/o35zmGzcoYYK4ziBRvdhvnLkUo1x+mf5j9c6ZE+Z/k4plbgnKr9X921u5CNIsL+iu8PylANb2kMACDfviqceVxG5JAtQCwYmESZVSap59SyOPHPyh2mG9v/M9q6gF+o3/j/sD+SbPEjx7AMmXKuUrIyPNuQ4LDJ9OA3y7wAz2IUv+3Nf65/Wj/oco47SP/l/TXNnENz3NMCUTp0OpHX3YXMZAPr0s6XsIQf17o/7NC/5/exP8/+qU1N10COGed1HboRrJvBhcX+1+KdYfhzJwCCTGq9tz09zC9vUyOgz6DlFlky3HxXd744LL1DRAof2IGiZ5cNl27zAa4yvAqh7n8jCWAOQYs6hmTBa/09qhY0NwbiiIkSkkKEk0/Of2NwN+zTsY24E8N/WsofjD9484IflsV8POqpUWOBmBa3JjfMKM0zaFZhpHf7KGkJ74h+resk4EKGbMD5P/yAMQe6t9UwAZ+Xm4CFI198ny0x0nhMxFuF0tT9YlUfHL6a4/9Oj/46NWPdremSwDWLOHNSELxr83uh1kAllQxvTKA1QxQUsCIkNRmpfpxDZ955XP41kd73wD9A/6QETT/oNj+EdSO/MoBigyw3AUpbJ+MdrcZxgNsJIpjNnQM1iAWj+EDq17vtl+AFuBPHE4D4/7a2O6K/TdMDVzuAZA1+tcmBsSkCHeIXxoXwTP/Vw5b3wj9t6znrurIcSkaAOo/N3QOCdAKAQy1P7T5ofdXP8EzM8iSzD4BpgZk8eX16B8SgI+2Nj+a2TD9W8cVj8hg2TQtL5wXs9qV1w8cDwGK9O+aDEAXhGGOTM15jy5C46/Ovm5ZC63Wbe/8gP8z7NDQ71e7O4YAGG8O+a9tCoC0JIA8z0dsoEz1UvPaScbl8YmQB1EP3wT8UJw9a3uJXDJDy1B9xpVZxX+Q0rerQ5CR7LeM//jHDWEYMack5ncI4p/rfCP0P0NUwmXQ75uW5WUAzHi5qe9ARVua/ygBFBZQBf9iU4RKbcIH5gob0f/W1scbzgBmJFN6pV074sfz/7CsaeeLAFBWv0P/H+Y9xTsvkx3kyH1k8fgj95puCQvfhOBvWV+mkR2A
8qvkzii02AAxJS0WwIUJlBlQHg97u5nLUiimOkDb3wty6qXCtL4J+LdbPcpd0q8WoPL/cgPEbOkUFeCaBKCEL2ha4JfFdj9ZPHL8EdMwbeHoN0L9aP8Q/gZLgS7tXxb6b1YlvVsSwEi+l5NV2qfD4w65d3Hxs6szG9F/50dT3QTcd3CvLYO4ymHN3c+IMbe42mL2f4vtv6Kpg6jIvtwRpKLcEsIfDqAcLjdWOt8M9d/3ylNRgR+vPbACfxS1E5wF0/W6ww1wVb1rxQUQI4uApRHBi5MG/4hnfRME8t+nIlp0rCpPPvDqq2mF4Sd4lG+ushUMX27/ySF+fOZc/p4UEtA/cqC67vV33wz1W0eP7WVUFw6d4jhAtsr+Eb95zVRuAKKl4y74iPqxz4/p9nEKFuDqbUBoG9L/vosx7tiU3C+K2++44WseQpiLnMIkvSbvLUl+WAUYOvzi0cMojz5aun5re8v6pgjgJwL5PCbHPz/8/NMf2/gGnBlDMJfAXcR/TeBLDRVWvHd4FH8L5RuD3+pdyiFxJ8VhtSxv/0PAV6X28TzHbHnkZCUBzjHU4S9M+XMa0T8P/y+X9JuEH/SfC6Ixebs4O/v5my+qAjQdLgCOQx/2si0L33xVEiSfR6nwT1//G8sAZk5emD12bPbYywdfATkI8tDLx0AO4q9/9cqvfvWrBw7ib5w8eXJ2VODXJ+GL4E/9amQ5UXrWN0kA/8mHDgKWg0WH4rO/giU4dhIQP3TQoP/VKwcL+EP8J2fhT4O8/HKB/8NV+K1vlly8eOzkwYdmwQZePvirX71i9I/6fhkRArhfvfIQmoNZgHIN8EdYMDQAXIdXVnKeb576rX0nLx87+RAo9FfPmV9/VVg7WsDLDx18qNCzWQH8V2kEJysxHjBsbQ0Vf+s2yPsm/t6qd844/vbtR61vtJzb3loYq25B9Oe+ofgvbN5he61Svtnqt/b19o2v/9sI/wYJYHtr3bJ9O/yz/Zov+GarfQijU+7IjCD70Y/u/tGPvn5d/oMswDpNYPjjfwz431uj/9bG5XZLaq1aaqnljpWaAGqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqppSaAWmqpCaBeglpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQmgllpqqQngTpWFOxt+Z6F3Z6t/oSaAWmqp5Y4mgNadqsCW9dXiV3ewAf/IeuWZz+5c+J9a+xf3nr2jCWDBOizP3sEesNA7TY7P3LmZ3ELrA0HO37n63//sB2JxZuHOJQBggA/o4uyXd24NbJ1OycN39E6AEA/P3sHV7AdUnu8dvXNLgI71SSYf/sc7ditou3WayoetOxb/96wvKA0evmPLwJZ12kb9t+5UAoAVeMOOH75zAyBYgCBn7lz8HesLKYNLd7L+KRnT/mf+g6zAIwTrwO13qAX0rC80OXDnMkDPupSL+PQdmwRtty4J8tjpG5WBnbt/3PmPTQDWPuuSJGdavc4dagGAX0v98L59dyj+/dYZIsknVqt1x+KncXD6JhFw939sAgDu00Sf2n8HnwYCAwQzd+pOWM96OheEnL5Tz4N7c2/mKgD8nesVSB9v+6sF656F1n9kArA+fUjq/D3rTk0BQLSU5+9Y/EetRcEIuXL4Di0Dt1uLqdLitHVdAmDu/Xfd+gygs3so9/zXKawBEUF66s5lgH3HhLxzz8N/uP1DwlQek6cx3Z274/D/3dEPYyBAcl3HtH6Vsfb9f3zoeunRVhDAng7IntWe1/nxz0EOgbRGZfu51i3aqOn0LquYqFOTPw+/+wed68jPDxn0q+HjCrRuWZ0qqCbnW1PZBliDvVB96zqyfd/2WwVfChaTQDzdec6yJswArR9cT/+rDKD82a0MgFRpcvXQtRnQ9s6X0qYZI49eZ5d0DALo/ABN/gdFqL/nt7/9bfn7f/+fhvI3377J158DG4D1MMv04y1cgBlKgujtdzu3WvktSHV+UOLffc/u347zLdAiEP8PfrB10eoyZZrkV255Doyfu9X6+dAC7vn7Da7BPjCAQyX8rcP/vymxSRxrqk78dPut3ArADw4f/+7SADYIv3Wu4IOfF/Dv3jL8cykSIDltfXm9HOBFV5JcH7Y+vRUZwIsvvvj00x8//Y670y3lyZ3/7b+9Wcrzzx9+/jDI8+bHhw6/suprq6JhCxTWO0X6KvmT9S8Tjn5/9buPP/746aH8NyMPPLCCf0UOm4V407reEmzSEOashQOUaHnx7DTOwl74q4/NInz8NK7EAwZ9Cdeo/nn49dNPvwm/8+jhtfe2t0j/u5WkIpABUb956637jk60FHz2r14E5B+/+PF/G8oDb66YAAqsydMPvPn0/32dD25k0593ThGVE3J8//XI7yXrfiZFQJ7vbJoAOtZzr9716ltvvXrXXf/2b/9211//9T/8g9/1ULr+UHaZH3bxtqEDxrIssxVNoUiN8/jMmasHTr2348T78E3+9VpyHdcRetZJGUj/L9vmdt9SZX/5HkB/tcSPC5B4Bn9o5PHhOgB8g5+h2LatigUAkQcO4AK8/9Z3Xn311btWlyxznf86Ny7+WSKDlJy0bmkRAPp/66333zt14jt3FRYA8td/mxgDKJEnnFfgI8CeGfDwf0oFwRh9HgzgvROg/1cR/32j3/0/gwGMaf9/93Eq00Bqnaod9tt7fnTL8D/7/qsn3nvvRKl/QP/Xf3u/V8lQ+bvaIIX6M1wBhJ8K8dlVEFR/Bf+u1XjHXwDLJkLEIn/mpU/nrpO1/DRSCuLDNUXAxjOAhYUdlCrUqM0AYJv7QABNp7FKHGe+2XwcVmPFBwpLsM3XFmLD791//1/+cv/9P/nJW7sXXn+9+At+3BmfALTvbbvF+4C9D09RClCyjEVtzrmf+OD888418JuPozlw7paOUJqCgV4sIDPf4X6zBn/Z9ovv33uv+Rt+8f3x8L8cy0AI8tytXYCFhU8oRXtOqSoQJF0vbDqrFwDxgz8YAyihG+x0KMqGBXR5wo0FvPrte3Z3Xqr2lMZyzJdoDjGOBMR+6hP7qVtWBCy0PjD4SwNmAMEvFsBZbf1o/v4uo/4V/RdsqEr14wKA/gH/X+6a2/3Lzs8LLtuz8RDW+fFLthA0oES8dn0KeY3aStM3rLu3oAQ4IIkE9aMaUwp63Om2gQUer4zAaf7Z3/Xkk78H4DsrwZ/C/2G9XPSaBKJEKQnGDPy1G7362rNffdga0wN61jGpAx7+zbd/cGsJwHpFkJxQtYKfIQ0i/kL7TvNxxF+WQztL+ivYEuOCQc1XFiDh7eqn2+79wx/QBHaP87kOarB+Sl+75SchpyHOSgAvpCQCPNnOIuMGQINOaf/G+hFSu4yEQ4kit81HxSg/MXLXH/79tefgL/jtGB5gvWvHROc0lulToJZDt3Aj8AvQf4rwIZ0TKfwMbMBFCyjCQGH/v6/0v3Nnpf5SSvjGEOAHwF38CMuw7Q/vfogLsNGCEDT+TiakClJK6HX135mRlIn0O9v3bJoAetab74tgoGERAHhWJAJuG9L+Bx/HuPf4g6D7J3//e3eNtAG5ZwKD
b9zd0J+PybPnoQlAIu3zKPruC2+ORQGGAJaiZvjtW7wH3LLepEIHmghl4BcUgAvw4OOPP/7nBwH+rrXwy90RgNt05sMuuHwEgl5jYkcz9Iy3YCYd/sPfbAMKuGcMYopJkCv1dOsWb4N2rB0y6C9p4/y0YICC2f1uE9HMN//8Z5MLVwQApu6aVCgBuEbdLsJ3eRE94TcSAz6EdUju+vULYACdDX+o1+xY6jgj4pkX3gZ2+vCWXQvtWG8A/iCHIIhpPWZCuALuLgwC4AB+Ff7W2r/LvXB+PvS6xv7NAqDV45IkJhRiEcHbf/oNcMCejezl/sg69FNlC2kHgpH0N9fbB+509j/DbGmvPQsccxPwExHrIAAnoIy3WYb7fruQAf4MHlDUQE9W9DdcAPD+MGE0DwaDPsjycn+53x8U3wMcA1ahawppL/mHbUUq9MMNEgCNl5jDX7rVEbBlHftAkjhYCiAOQvR37axkwOEeCFjAk9dYgB86zSSiJBgA+EIMfqGiJMS0GaposICmE/5tcYoyNze3UQKIIcF86VbvefUgBsZ60B8MtFRRBBSIySxGNt/YcLOwgioBcMskIAFLL/Eb9aMMgiCWivEQeAMCgNlKafr/8Fq5sWn9cCMEQISOo1TSHa2nUvWJdd+tw3+a5AF++DjNmE3LEGB8YJcRUH97rfq55zjoAAZ/qX6jf6lcvwn6B/bzi60k/qf9Jf6byQ+NIPYf3vcORCIhgABc+PGF652F77eet11Bn17jHWMRwMKPrbNXCdE6jnUsmO8b7IYAUB68HgW2/ZDTGLEvIXOUAj/F34JlkJlZIJMQNMP/8peXqgOzDdTAdg4E4P2XW34MAAT7RU5kjEBiYXOPo/8jATw43AO6xgS6TY9BilIY/YgsDcxv5dRFEsD46HmN+f/yt9Ue8QbwExnEzI5u/SF4x7pwRhMNmhwsacqTqMhw29yQYNfrPlgswrAGgBzAc7wIAqdx/FUrYPBraSfNBhoApA7evPdf7lqh23V+pI8g+w3iNviB+s0JCtXuz29hCLgSA9sOlgaDgGTczTJT4LWN2ktZSwCg/4wERv9L1+i/HxCVOIX+u8gC/8f9O8q/6nq7mXO7d989ahgvfTcDEiZIAP4TqQ0MYN39o7WW0zp0yrXpO1/NdbYgA4DvcYZAFhDnOZRBzGuajf8HMQN4/M8mCy6pcJchBr/rNF0ygnro/3rECgIZhQ6sQbGrztnH+/chk63zZk+n97wdB8wJnVt/7NPrdGbO5BIpEPFngN/Ig8iADz44zANKH4DI2GxyCqnPYLXzr7IDsCXmGSMADsSIGP7NvXt61t/vWfcpgAQCiGz+C2sCDGCdwQ0388kDCuSO+xu8JAAIAQ+OpEPcB/xOQoMy6C9dFz6wgoy8Ff37bfabmZndeO+is65P9O+pAALgDPJym6ZAALcwEez8v2fOB8CABkpsQiCw34q9j1qAMYLmPJeg4qUV8FX8K8y/sn+zhWB2TxM3+83rXwKZt3avOTUsN0l/cG+n01l46V1m487iE/SJ2KZB2s1wi/KnnfJM7dAoa31gM5q9vJpSZ8bmQOuR46kAHiRCEMGdZvfP4P3N5vw8bgAX8jgKVv1Og0N2aqqGANMGXfxQ/jgSDCCcNM02EgbCrqv2zv7Gsu5bnyYvpLYGAvCcbZO5CHbgiBS5zgF/+kTbaTRLsCPy+ONgymjNTsMXg6Hih/kPLgAuwQgxUh6WO4nOPK7CXb+2rHvWhb+15xIFAnAZv9/afcvBg/5nLsaYBBkFsnkHPR+xDtcAfxI2zdlYs5FIMPDAEOAQto7X6H8JOKDgQIyEUAtGVL35Edr6egjg74WimiTMtlNb3WICMPKYSYIARZBH6LJd7/HHVxsB/AIWBPH7ErJcPQJ/lf0vDY0jLfUP5QBQoE1PHYRy+Ofg87vhfz/4QbkQC9t+/dOfvmWvFhG7Ik49134Cf/XT3/x6bQLVsoRL6RYRAH67L78QtjD2/4RgjjHaVUdhhaD/OzZESgBLoHTWX1wqpMAeE4ihcbEEsCJaFzRYZsPcTr94YV1pIKTlytY6angOm4AD4GfafkUW+G3I8CB/nZ93Vq2BOQ2Cf7wG4Nc54oe6CVAW+IsokOPNAPjdgTGlHPCzsPzyENIAx1DAOq6JdKyzUpGA8Ii/MyH8910KhEQrxrO3pIH7fysL4AwlRPygaHQWrBt1fgXFOIAG/Rf4y6BoONCp9B96bSU/3/YLa2HNRfNr12Nu7l9llGriQzmSZvatJ4CW1XoY8QN8sGrRdeaHiEddYL6w/yCWkC/lUmLWfKUy/xj3kgmRMi/1jzaS+QX+sJv4PFLizXtH/tY9nW13bfur7xT3a3ZmI/6fpalLciQAWv7Gv774Vy8+MLIKHetNptJXtooArKPw1SKj4P/wl9lus3F9cbxm8wlgijyWQpw+OXuh+vpjs7OzqHBTRsDyLBX+EMcVBcCXel7C5IHniqTza+QU6F/zhte8fyIOgJQzI4B4qb3zSQh/j98Af9NveiJH5iOU5ID55EMl/pO4AIYVpEglkiH6EokhClYGhCeL4d/eu76snDKgD5/za87Ab5knzBwTqfnMkpCo4dwAf8OTAfo4EZJ8DpiPma99ucCPO8ngAQZ/FRNLCjDJcMgz+syr1/r7tb9j0wTWzo9cyHOBAHbcwj2AFfyS5kZ9gvo30P/8405T5KkgMaEC8Zf6f8gsQIGfCJoS4wqof6Iq/GEXigsmTvz/mfvz77iOI10UJUCRFClSlKWm3LakbrdvH9/b65xzz7v3vfvTW+tl5bAzcw+1541dVagBEwGCoiiSmiiZmifTMi1b1kRbgzVSsiZbli3Jdtv/2ovI3FUogACIqcAut9UiTQKIzIgvvoiM4c/j73/85dilS5duJeTb8epZseeVSy+N8NECswBzZTfHiGDBvEwI/vCyH1gI/dGOAQAmFn+pC7QAXpg85hoI4HT5+YU3aa712/i3fnK3+Ziv8PRv9uypQ/CbNnPgr8YHmlq5gQngE1HiH997bVI/kcuUpl7N817fHQBA+f+hebHA8aUDovy1xHdBcpCQMfrd6rgH8pOnf/nLB+tgHpQVLK3cIWZV4sHfRh360VjjP8i1+iZOJixNWZypC8uvGMz/3OJIMABk+HHOzE8M4C7Xkj8zPj7SfrOSf2JY/j2GBlLGtY2NgBI2aR8CamEcxyr3Xx1rk3/py7CfjI+Tcyvv+E5WggJoV2UcAIDtBgCADDf4DIPgnHHRWkP+0Dl/GAk6nNTvrfz/siT/E3tA/mnAACYCigBgGSGTnUp+N8vKgHHzaFiq5HWAgLeM4y+6YPhlDzMP9pU5L5nW3TlPaVtwZ2hAEDxMlp6FJ0WyowCAX+qjAmOOottbEwBqrupyPKMzcGeTk4M3ysnJyeoYb/hV1Gz6QeAbd2hNYIkFZF7G/UdvbK/7INCYPCkE/O2wJtXlldVOI6SBe+7FjBOcgJpz1pJfAPKnPtPH7YFXYsP/39Ovy/z1cUwlCpZaBPCH5K8ZShlmY4ScXdeKn8oF9aMi9NTJZVfcIH/bR0Y0KONfJslP8xw9OKXBmhyQ50h8fYrj+9sD+ScnKwWAn+zXD8EBcQ4sIK1cAA2yvgf1spZiPh/v14g+f+7DMXd8xftIg7weSE0pj0s3YPg09/Ds6PtC/wXLT5lvqoHEmhYAV4JPdHn+DvzwcOkr5J/5Bfn1/XCGPOE06iPAEgQ6nswgdOeJShKhruxbnElMcf35riq74Hgx14iPUIqXWmvlukp3u5gUNBDAAv7OIGJqkP1lfu9OAgAh3yc3LZisQ/f0WvK7pxUwspwfXMeL/+7n1GeBABWwFgAf1vcoTkvKJPcfJ2SdCpdJ8pDEY6vVkuRV8gLZrU+D/BjCG/gsrKn/kqOJMPbqeizm58c1E4nQmCYx4g9pgMmkeIc+Xo/LNybOAMOgqQzdZBkANCbf/7o4Nn43eWAk8s+Se31tECDl7uoQKFkO9k/p
mfXkfxIwj8P91/sKQIdyIV4mOaXPjFvm32jvO+i1jh5YhgCNmcucUb+p4izLA2QA/JHd6AyfJT+F8AURQKtwdfndsnsY7J+JsfXk9/2gEIlxARYCfO72AaQF8vsAECIZI+cI+aZblRX2vF7XIkDZ8xYgVsi1F4dd3S2VeRYwCMCKQ319aJADiu0wAMAX/U5uEODwH8NVo8CWQvzTF8bPra2/k+TcDfcDCwITAFdgDEDr6gQwjZQpwfWTL6/3LvdgICMdQSDKi8u7CADYglAhQDdcNQpwgf7hhY4fWVv+vQ+QX/wJa2oUyu9b+XXQGgCAyYe+NL42tZkkxwPmN6nbcdkyALiRvFRo0Xr98ZHJ/9PHtSEtKZerxcHgkH2I7OnrR9YuzZtsHLnvfppjaEsRAu0R5EupAKmSwPfHvjVH+BgZ97yOvGVmZtgQDQBSL3YLCkgCru+mXRkNgZXhTJuP+s/V7r91/vxhfChTY2TNRrfJ/95+5iEdYDVF5QIhpvLzsp9PjWWSBMAK5dg4GT8wXpqiAynLXhj2vM6c65321IK3wDQHHeS6q06XJg/ATPdF8XB18g3yYhH8bIcBADzLd7gySYc//ud/XhUA1cIu8v8mGyPrxfEQEZ3aE7FEiIxFILtGA/Bz5Vj9r8WZEJyeGSdn10rI/TxDB9CqOUzftWshgNWAB/MC7/9w93Tv6giwA96INqP0rfULuybJjXvSHGhexiGQrRBQJ06fAcRSSs6eXQtDFskjFBhQMwidLF0eAsyeeptRHorfj0x+8owwXY4pK8KrMwAFGCYQ+9fPXSMKmf1l5BeiyERa2T+cQuD2nxNcoL3gBL9C5r//sXFPxuE3ZHHIDT0HPj+lzI1jUDYEAPbR7syGmSQ3MWEAIFenr/aATvcwxxQQ2P/iuomsi78BBEwEyN/sZ1WMC3TM+5oLpgG/9ry/y4MeFpfYQgO344Sm98Tjqnd4QatO6GoAAOWVNhGQw/9xvqfSm5lTLz18dvmp7MA8gNfIG57KDQL0OivEnwtPH+4uvEn9gzPXyEOBHv3iBipEkCVoAeZA9UADgAcpXmj/o9W1aHLiBp4BddCdmkObM2RXP6fITzH/qvPDh7tzK0jQ3Jzk+ABSv+sa12+k+DEVssgy2qwQAIjjoCrAyRJV6AdXz2ztIx/7SQIHoBwnqV9YeUhaJG6RPvq30bwGnNr7j0LY5EWuhp7/8Nbc0GM8BwIQzFzjLQIilL0/bgZJkLV06g8gUNnnZfhnVghG9cEjZObKxYNYWjW2738NAcA7WtK0KeLYpZYBsJt2aTjUjeSjIqGWBK6kQGHHO3z+8JtvpvzP5Fxj/ViCTDwINJ9Jz09tFARfEeNAK3+nBKng165nuixMeUnYsd1XECT0eKu7sLDQcjq9NwGIAAEUN+VBLNC6eHXC1lQ3yCcrc6M7AACNiQN3QZwLAHBYec6yT+h5588XuV4//utnVAh5MGLCL12dWk4FEJDLQYGBywsOFrDKvIuJid9olzX9FCIAr+7v8jyof3vhrVcVg5/18MLhPzrh4DkYbic87WGNNk2D9jWND0dl/YyyLEhcHfkVBDKeLT2nQoTEHlxVqxtX3mUxpk5dJwwithwAJsnjjCWyGXw6ohbZU+Svyr4F6NwdLoTqAEFF+dPUH7vmy8wf4P5/lvolE6GoEKByghWaxCIQef76sUkyPuZ50nXHB1+zcfFQkCkgzzJ2ZKp3FwCAlX7qcdTVBd4Nl+v/zf/ZPX8eA4Dymm0NDcyo0zzRzEUShDQI+4wwGewYGtAquCpyZcYOxKHVs4GjOd9zCw5RaCfsvslPn+4pc/ILeA5MB/zCeyaD3Gg/99lO9AJcRQEeKRXD73ZeLauE63inFT/Pc83e39DOhgfIzyJfpAFogB58DAkwTCgEDQALeGAV9vBrWWLuIHbipM6O7C4AgJ69rAQEggxOYHkpoNcFHEbbuLSh8twHyBu+zpiOg3rFAIDBDZ4Dak4SJOKjVdnTi34mgDdwJ45p+smKO/4Dedz3pdafjaggYGLipguKavRZVIVVOZyph/MUMlGaUrFBNv052DCjsaQVAvhDJMCpSYhpafLncewsybx4AABnyfuMuz5tstit8VTjBBa9ewAw03jjdU8D24b79zrD+v+fvdPnMQKmfLzd2ND9/9VXNHIzimGgvX9MhlckKMmFAnyM+19/CQF63bA8z3mvZlIAWIIMFKDAwNyMXsjZy+SUYQCPjIABkMbZA5c9bvDmfCucC5dqIU//sQsAoPWhA40NasCzTSoi6pSptj4QgFX3TwA0AOKZn64SS/9TYI5M1dyY1fm+XQaAx9pjQZJzjIIOe1b6OVsEqrrdBZ43I/bVxpzvA+Tj3Jd+Gos69fsawFuDigCPFcnD/7j677V/LmQT/myr43oRXcVFv0sZp4dGNSTjFPluws2FUY7NPC38/CfIXyqQn6WR/vJcY2P3f4vfVKzuupRWCAAQAHHQgASwgIKvT5SXZfF+qwn4lR/VLQ4n5jlh7FMszIRje3nX5sPOknc8zhYwClaDEnjEwN5pdRgBwFcbfVYm/wwIMOUBmlUcGGL4pB8G1FzGykCYUSutlgcxQPXw0Doftrrdwyp0wnBhoVcN5eoWGAKgBjF25qlGg7TbH17+dGfagVcewCtSdQt8C+iFrVZf/rkWOsDzC1R/vtG7AF92AxVpBESuHwfmuU4GPgBOgN+7h8y2lwVPT2o3B4VhcSeLU/pxe5dHgz8/e+4CDvthnOfKXg5+4BaKLvymTumn5zbY3d0g3/6zn/l1IDI2EZLj6JysP2mk5giAmj0zy4qCFkn7ocAFmsmU48Ui0o1V6OUTx4X+66gAoDHxDpMYbGo/94Y+LSXAK+RRFBzY4LdukPfvo0LPZ2DH1XuoIYGDpELGAt9XKpFStsrXFmcWcXrO2Bk/k2AxwvEwAgD7L5j6bOK1XdOAiX2Xpa2/7c5Vt49m8J9//CNEADkSgAMbe5ianSDPaECALMYac9B9pABMxH0S7EhdBNzrT99ruXYWV8vtqO757n/WwlpLF1b3eq3TXaAACywHryn4e3ADDfLi5VPbHwiySg5qYoxLZbIOas5rDU7AOw8OoHiT/vXchqcbgJ78pSmiqJM1DQIgCrJchH0EcArN6N6hjPpZ0n7cdzmYSy6dMlb1/OKu7wZYJJ/liRALSILCIQPo8QKieBrRNzb8Ixkf4NG6q1Kq+wDAByUBtZrUXF9oLJXFAWbOPMRiAEBdxHEW0+aZxdWA9fGAjwwAyET7eJkUoGpaQ3S+dAACW9No3X9k5uzG5b/vIeFPJZgIon0XwN1BXjFmjDZx+oAqS9vu8tUYb0oP5A9iVzksZbJUoHaf7uKA+AnydWYn3vFhAPSUOnz4PNyi2L/h4tS95OULSXNKhjnN+wDAhA2D8RODS9flEsYCAjhl6Jzuqm7PcTo1pUtgIGCEQAGAf2EWIOeFEi/PNnCe48MrNXHPDh3AhZYFgO7ckPwQlsAPkOrHTQCy4a91Ay3raZg1aYUAFgP7GpDoPP3kXP+lb4Z8/Dh1TRIW/J8MafrRdVgR2SDHgZYaBXCH7x87BVhKf7eJY26D/NqN6q5s+rmZN4Wj92Q4qAzO/ID96eN2v0NuLxl/MndZU2sO7i8sI/3eamizl7wk3h0dAJCTQtqxl2bYWZYZ+cErAgA2o5Mfb7wy43vw39+DDxSxbvbfQgBFsgECOOBRm4WZQJCM40cGUeL6fh5IB74lpZgABzr27Au75wcmnj+TlWb06zIA6HUhLudvav4xWdzMl3tYpnUZMsr6ABAU2cAFOKBTWi0hQBgWqtPDcSRAkJ1wgc91OuGcC3Y417OdgTmDs+JGTT+6sHJMyg4BwMwFt1TYmCxWGAAwwFRvbjgLWABTJ/zYRgHWCQbCHSCAgt97vb23Yf/sl3mK9M/XIgT9V5F+ZPdXg5CJieNSGvlZy07CMR+Ffemgx483Tm1O/iKboq70fZbb8Zlc
qLhWPQnXMsq0vjTIgF3y/ThI4c+Wjuc6On179R1wk+Sz0fXHTRAtPGEyzoNph5nEdtZ8gaXN321KzSYniZ/UI97KKwSwYVDH6djJm6HO/SZHABDmG7F6AoQ5Z0kcenHQ1JkUQrBnd7MabIKckeBvC1AAuTQIA34HIeHNN9l4exMA8MADRJT1ZhIzv48AQWBIoGk4rNWWIYA7V5SOsX8cKuQo3e3gTIU5YKJz3unugnkL5AAAZsDI2ZtWOoEdYwBZCd+kKIrlAAAUBIKZlzZnk5OLkdBTAbDgfh4EnSAgQPXElmhNL7dtU+iXfupmWDQRuDXPg8jx0dnrMBcfPKCSCXglzpbsvywFgx8edPOezTAgM9ojCaaYlL6uHEBgEKDvBDOa+34yRvahPX9G85iD/4cAwJM1iIB/trqff2Hy81dGGBs9HWCpVhDo4XGnCIABS/3fT2xqWcnEnhsYm6JBltM+AwAPkHU6pj86dGKt/RQnUWKHTMkihc6SCc9xXambPOsKtcB2dUcgAICCGFgYABiI31MmKqCUj2+KAUzc/Z2E4WQEiwBW/wuJnfW2wRjExTlcdviSyMD+//jHP7ZM2R3XPccMlQnnvBCL8BdMHgp+NkYaqz1E7hQAMKDAqhB9AJB4Dr0ulmRrffzi5mxy8rffoWwqZa6wiRBrAUns2EfWMC60Ty+fA1AZT6gfe9iOFWQ1l8eqqQ+NbhTcugAoEoE9GnlmJmFKHAGpCgMATbrJB/jJxr00iCKeSL2EAIWKBwMWgPFAHIyl5eMi5U4B9s+45wYuAGD+xloDdC6OdFYgVnFi7dkwACQ8BwBo+t/dpPzkvciP6n7gsUEeBBQgi4EBdMIwdlwsOwSlxgY55ruhBvsvvFC5Mfdpogpgnm/t8o7QWQSkbiEsAFRj0LqGgVN9aN+m5H+APOWzKMqFa7IABgGABNoamw4OWcFzMQjgSnCMHtj/ac+pdWq107yws7k7TuiFcwAAoDhdM7OSv0PIW5cfmBkJADQgwuTCLEFwlxBQYk9GoenxTUblM+Tb45Se0MwNMBFSuUAzONKcgOvBPadi7Baw/xy1wdcQ/zkcXKafP9doXBcAAPaD8jMLALZTmxsASO/fpPwT5P0LqT/tQ+iv+0EgKEBZIUDouiUYQDMZ/3i8SFUNYRKC5E6hnIDqT6/PguxfaM4TiACXAYAIdM5Zutn7Bwh/l9LpyGeurnJAxgN45mkZh2Z6fpqmArtgNYsd3cwZ8OBMhElOddlVYuHM7PO7K38DSRpAj4DAZzAHvWtmczT1u5tjgCi/709TADW/jwCoAC2zbSHGYVn8Tf2mMhw7Rvs/3fNwJFWt1eWt2mA0uxOeRg5SKjOxUJwZ33+Gk9EAACHP8gABQInWkgKUphfpzeZDm1WAWfIJ9et1P3crF2iXaEjkAICAYGK4BS6RImXGG2hexjUFgEn9h8lr5HoAwBlQUaSkDEeeVxuREAAY8zcNACD/IT+l8wHQKkwEVRRAlG41YQcunjbTVGVBmqH95wxCRMUdqf380HXaj+yzAAGALwEAhEAB/GQs2rT8MxMfn4yaUz7lkup+EAzK5Vb272ZSR3UKSk11B+xf5wB+sYhlnqccQ1F+44iaH9e+MoaZNmEBoD8GXCAAQAj00iZZKcpP6RSjiaSDGAAQ0HWs+G6rBbyClq7gYc1Vf+x5YP8OcH/FVb8+EEfKdXqYhOhKgT+SYOrSmTNXZUZ2KgQI+gDgLQsBAQBoumkAaLQ/Y5F/gqaFpH0GbLaohDhz3kX74nRa87SoZcb/Q4DscYgYqL48c50AAFiagh8xyJYIgAgQADbPAEjj7ItnUlqPuC8DfwkAEAERAF0vAwRIwUNSF52+sf9MuyFjNLj1OgNAmVWjgMEACtybkm8eALCyBqeEsbpKfLakAYAAVv8hxgqi6bwABxCC0895GdaU19LMp4i7/JXZXWcAOkcAKIXM7O2bjVgYAi+k4JVu3Lz8FOWXhc8GAADyd4z8OH+Q6+abSjm1lgL33wL23/NqEPF7tUF1ICCBZ7IQSuGDpBkVdlWbyI4BwKsBGwBAWe09qQBg8wyALF58lVK44UgKzQZrtJTKwP5jTDcmSqRT4P4kxv84UNsF7g2gyC5eF+1HAMgDAwBL/h/vP2fBFgAAe1tYROvAf7NBEgQpZoalXphlkR4OWS5qmCmGM5aOq6UjmPYvX3yNXB8A0AgACVfZEgVGBrQlACCzF8/Uo3ozj7JAVwBg1pC5Zmo6rtUoi/o0TWom/18AAfSyEEwFOAMcO39u11Gw4ftCJaJUMluaB461YQVr/ml201HZa4ssbU5je3OONcYWAJWSdsiq2UAIHEDWwMTB/nEWjaccD8tQls2kdEtlFve4Lfxp8gV+coQAkCMAlEsAMGAAzT9tHgDIZ2gAzdz37C5BnG+W4Bq6OPTMtrXCr2ug/eD+GY6icbiKGfyCk+sEAK/mPgCAKrm0ywANRhkA8NNfbd4AGv/HO2mU1hkVSR8AcJNe6Zn9KcAAAABw/mGOe3mEVwuZcErNmuwQeey6nMAvfD9IBIcoOBsAYLJ1ACBkn1+P5hnVmbX/ygVIRACjAQmr6xAJINi/DGsx4B/25WNYXLwys+ss6KIFAKkgBJBqyQMAANCHtnD/5JLG+4+Y1FUMXJjdSxYBTI1FEdbCHvD/FtaItLrhHBaidpYP5jUUQHQNAEAMkIySAcABAElVraUUQJfnCAB08wBAZginzaiu/UBaAChsDCC9GEch4uQcgD+O9s9xfJooQpXSlH3Wvl4AoCkCgCyW9B9DAASA6FdbMYA2qzfrKaMy0IMQAOUPcVBkS7KUhbVS52D+pVuLOQs9zSgNyHX63G0m1mASLJN9BiCwDWyLAND4Xw/jiEAeJSoPBgwADiA29l8Kiq2fRQrfAKukQgUxUO6nRau8LgQAGAC1AJBZADA0qGBsAQDgT1uRn7yD8xEhCBJ6EAGY+ze15p7Czmv3tDrthR3sFD3shec51164fCyRp0RRdJXrGT4i+ehyAAMAcJf2HmIOCAHg+BYOYOJLjjPCwQCSgFsGgB5QZihLkEYAf1Jj9JdkWB/MQ0n91BcN8vx1AgBmAUBkfQYA6hCA8+ZbYgCksfgZBReABc6DHACukstwB4krUj+reUD/OS6cAiJAPRcHC7NHXrhuAEC5YYA2CVhaANw6AEyS91k9rfuMZgELlhgAIICnZKIjFtcyv5kHhcIEGHchAIAI0JMFF8V1SIP81qcF3HgmM6//CIjPwABPWwOAvvw6zfqrlI3+S88JPbfMmVebA/dfTRBv8bLTXeBmINAyAAhxNbfyDABwpfSrV83K2UEAgAOAANAdZIGBcxgA8I9vCQG/9AEBaO5Lu4p8AAChhNtv1UJM+Vn9d/ibXosynhZfzl43BmABIBNZPwWokqICgPu3Vpz8OI7I5qkQSyEA7pANHY/RxHES6jORuYD/LdbkLgRA9TzYc53sn+y1ACCT/t7n0gAAJgG3Jn/jw0PNelQPKJN5tYzeAECZOS7u/6g5ArezJlYBpIOdCBB/CS5ueb/xH7su/1kK8iMADBWCJQAAAQDA8S3Jv/gSrowJ6iYI6GfBAV7dWsjfhPvvdbt/nKuGjvLzodJ84fB/4piAZfOIekp0pWtDAMXoCBkA80EBlCcHAIAMCH50sTUAgL9yH+5JgChYmQHHFQDA+WoGuIc1IqwocRh5zHXZ0lr47BYyQ64vAHhqqQwg4QEm6OnWDGD2D58bCgAcaBADmu2bLYlbWFogf6DcGNuDcl9nIs1Tv3h24vvXCQBOVQCgMm9w/yYE2ioAwOcekL8ZpKBHAwYAHgCif8C/mqd9BkeCChBy5YCSgO1jEfDHq8VTjV0CAMzODAAAW6GYyLcGAItkHLMAfl6XnA2J72UZF/j4d/h8NYY37C0shD3NC+05K+wfkwBd3EroGpfE9NXZyB0FgASCjdgbAsBtAAD5F/Jks4mjcbIlBiBLjjU/NUch
uUxky/RI5xLsv/D1c9ehC2AFALiyqoMobQ4sxxDooS3J/xPyl6gJFIAWwrjAigEIytyak0DwIyTaPx6FlmWTaX0LuX6fCgAy2RoGgBwoet7cMADsayzjgI+AB6j7vlY2BrAuMKBo/h3cgSEM/wMFSBwJv+BIAC7dQh5rrHpDuwAAQuB25CUGjAxA6a0BAG6hx0VR2N2YV1lw9ABCB3HNKfl51bO2HsrDC3PeQoFdACvtH0fyC4nL+UAfy6LQZIQAgAegXAhRd4YBkMmJn4IBNHWaJIxXG+gDLdwY4I/nxiG6pkF8QbpcFzR/7vrUwFn5LyMAAABm/UrI0gJAAADwz1uLSSfJr3CdDvOTQR2ABCzwgPMHqP2eB/GeK3Ltl56f6+jl69AGeRUAZGAAWd8AsBVAaLoJBjDRGD7Uv5hVcVRYCoA3DgEldsVkgcbKO7OMxl3ABzBwb1we/Oa51UevvvfRqNMCN/qrAwBTeov6D97sIZrWqaYqsAwQSw01y0DkLlenwfmhtc+V2IIOePDmQqt19WBycP1uxwBAKRdEPjoAOBP0AWBQCmhegbYOAGgAZlOSLi0AJFxz14HvkOHlyxLXKDoyX5AxzwsK/n8fuX4AAAyIGQY0KIXuA4BPt/pVJ3+aQhgMyFJYDgiUChvj4xIiSyU9hD+Pg/0rIEB+XV+nCqBKj3wa4ExnMIAMP8YAMH0vtL9BBrRIvh1fnlcgURM3Z2lR1QIL3wd3VgtVEBQQ/Xt2UqR0PFECI1AHL+J+gNXySe8nb4z4ZfCsBYCWGy8DQGQAeov6TyZ/htVgfgphhH0G4Bj9dmJpFlHZGSGuQvs3TffYGrwaAGD1LACABzbEJkYIAOYdPHY7bnX/0hoAAMAWu3P2Tp6kOgUEACQF++cQ6TqxG8aqEJgLMEegFphscQi0qZhpNK4nAAQVAMRulQYrTQ4gED7demIiovU69Y0BcM78PMNtiQpMARSggzNXwcdqsH9K5+kbs9cTAGwdgMhcLFS2GqAKAwD5BgGgTV5MijN3LbNc2kxxb5jZc1UEwAXC2HXiBGtCgP6bdy7hhZkqUQFeP0suruoDGh981RojH45WAzTlIL/rxnFf/7EOCADA36oDhA9uVEybtLp/CgbgZl5PlT27QrvW8RQ/P9dbOKzTvOd5V0cAjlt6pn1EyYTy4qOrkyE7CQAJAEDsYJWCOQI0AFAAumUPSGaaDAGACYbSJyBIDadjm+dQFDUseSEzzoOUivGJ66j/EAIgAIjSbQ0MoEwCAwCUbvllYtKszQXVAg6oqQ8H4LqeeQ+2O7QhwMu19Cg4Cv3JdUuA9AEA+wE9MADPKIBhAHkeJPnGciBtcqdgTb3cWfwyNSszNceCymYAxu84XmI1wLS8SOWGEuw/pcVde9egQOcaN4ue+M4mG3I2qwF9BhDGWaX/fQCg92w1Nt3/NQIgTQP4QrrpKyfMcGn46f4eTtw51o3lYa1TBi4RRwSuQIAw9LA7CAAgAzUST5NRAwD8CEYBUAMEAgBPtmEAhOZN3JSU6KZOworR4FIEu4QqLsESJBd5SgPx4sTE9QSAVwPKTAhkNroaAzAAwLcDAO1HIQiMNGXCT/3EFHyUQP5ltYPL8eCMXWP/lL/fmLieAEAqAIhNpaKxAMUNAOiNAcAMwbkub08sq+N4wq5T94Vfj8x8cFAA+xpuRyXHHlaGlvgAcrCxVgh0jhxUmdAvkxEDQGAAwAn7+o8DoQ0AbP2rTlKIgZrgAWndVxD7xKHbO93r2z/6/zLsof3npcxaoZkVvnw1sdMyk3RantCaX569ejfRjgEAwxiwRABo2ZGFCAD59gCgjStVcES6VrEB/AxfQivzd1xZSsBDRVMIkZ66Xi+AQyFAYgHAVGp6GQIALo3dDgD+AgAAd9DDAYQm4WteQsOK3UGQqUKZGvt/8brKPwQA2K1sDQDlBwDwN1YI0yDjpSqeHeYxbfIVi9JpoABm8SBuSscDKLPMaIAT4n8gDKJAEZI31loa1Wg8K5TXpfq+USaJT9kcSAvkt+oP8psVvQAAW73/NjmQpxAD4LY0NADcD6VOV+pf67TKbuF1jP/XyhKAqygAsEQcp9lxJQMA+JyMMAfA/EAAAHTQAFoWANAAim0BAAfhaArg10H53bIcmD+ui1MyBgKQpnnAbryuGbAhAIhRfuMD0QCwEsxvblkBZl7UZne2n5kpL1jOVVbuH34hOJehwGIJzd+6vvIPAAAMoONWCJgwBADhb/gZ7P2v3j9L/n34WM89Awg4Pw/ePwZF7mQV/wvN3vgWHLYTKtAQxnny5Vo54FlySGWeaubHRwoA2u8DgNV/vP9tA8BXHPgPBAElzkJxzFue3UEMgTbO+XAdBT4SuCccCqYfhlcF9LOAockB4PI6vto7+Q4CABMmBAirdqVM4JRIsQ0AeIDcwvwInF+IV40Ov5/oBPILXNh1Wpz+v3TAQP8fINcZABitAMDK3zIACPIDe9+q/PvIOR5NTzPXceOa01ID+4cwC1PMwvVYswn6L94n11o7tUs5ALyoPgIaAAAApBucCHxulWMdZ9FUJFwXxHaA7OGoQVP8gKl2D1Rb5mnqY4ZQ3NJeowvqLPlUgjKmOviUnB0pAIiiAgCLAGq7APDa3UdUc3peyzjLOvb+7ctnpyWxtF+EYQEBsuZl5tltQXZm2PIsgJmhgwSAHWqsMphsRwGgGAAAdqyZ/UzbAIAJ8hYELgqiPFD6EGct4hBkY/5YZ+o5MYbGGuL/tzY3dHUUAHBmCQBiKz8AAGfBNgBggnz1HJaBxFkZA/s39u/Fhs+ZPrMsFHD79XqgriH/bvQHIgAI4wGdSv4KABK94Rj4hZllLnrvKTIOAZRoeYkMay42mIALiM2yaPMI4Hgcrh8OoBDJLWsOgpklb3tCitTPX37+gVEDAP54ff23DFBtQ//J51gJDdftVvdvCx9R/buc4QyIN5lOgyzDBQFAACwDWN4PGGKo1OIYARxazRPsOACAe7IasD0AwJTWTzVXON4YZcDEAph/p5JfZTgAFfRfp9M0ueV6B8AGAHKQ33hAK780O6rFVkMAcOmfYyuQVwoPPZ6qHj9CcP5g/oGKM536fj1NafJxe2bdr/T56CnA3RUAhM7S/TPDALfoAa0C+AIMScaG8sEHgv/QLQWOxgByC7SWNesRKIB6fW0InCHPBlryJv39KGkiAACrACC2CFABQLlFAGicIp//xWc4axagroXS9++/i9Ff4cYFRftPU9XCXRwWATorAcDs1MH59Jq9MTEzSgCgFQNw7NASFwygYEGi6KaXddoH/VP35ApXoIRmxmm1bM2xpuDhnjgN7Bfun0bB+H8xAOjLjwCQ0M0zACP/7KORj3M2JdIfM2ABS//Q+xfwm7EbNM0rcUoj/u168i+S8V2YkvCTYQAw8mf4eMvEViiwjWcefJKKRBRY7xXbOUteHHtlYs3fKXMK7n86omm9UO/PtNeJJI/rLEjpnyZGCAA3gvwFL4YAQFr5yy0zgF824UTNdtjYkxm2GblW/btg/lmMzbAge6pTZncEuQMGsCIRWHPLmPvs0KokaScBoOB9AIitAQAJVpsGABOoXHzpghZGZMtj+uZvxoGA+btc49b5KNUAAPRFMvFfAgCAsBgGVMkf8IAnmweAGfDXX+w5CV9PBUxi8ierFm2EmAeEY0X6Q6nGN+I8xaXYM6S99o/2z0n+5N7GbgAAeEDcVm/nViIABAEAQHML8n+w5+SfqFAFDnurmQPAPkAMfUtz/7VWgtMW4QCaEa3TZN1UUuNCIHVK3x5pLsQ3qYhsmAEydABbAADAqS9+cfJ4DuYfYLO7fViHr2nyIKpbdD3HDZD91tOcvqkpFqCC/burAgD8UoZuroNXZ0YNALgasbMCAGS5SQAAX3bgrWdyLcqe169sHCzcxjrbFnwH7JBtgvdLKadRmj6zr/FfAAA0AAAmqKrBjRYA1KZjQIjYv3oEvlqR4Bxco08tBHiv
FWP0I1QLc19NDH5Tqrmf0nqw3yzUWeUzeZY8whRt3jPqKomfGA8ovM5A/gzlD5JyswwArvLAyxDdCJmIzIy4NzOQbH8FEGHPPgcKRqMoojlLm81o3Tkok+SkgFugI+0Uf0ojAPAsrlUMyAAAAKDc5DduN35CiLl/EQicAhuHyCliTISHOGxEYHef0Mb84f6BBzWZ57buOHJH2A8BlgcBQADCQjOx+nLonQYA9AB9AwAAEFLSvL0p9D8yjoPEqnznsCAdfGFFh4j9b1gimjapDoJ6Ws8PkP8aAJAYADCTK60CcFX6ur059d//nPY1LwozAtS8/9i8ahzjM1hYCyUuHK/Pp7gPhfMUIqFbGmt+tZsCVqb0u6OtgzMDQXKkwB0ztrQCAIhVlPTZJuX/6hGf+oAcqtXfiuu4Xr++Fqd/dLIiQAUA6PfzwnDA8XVcAAJAQINPR3r/AbsKAAoEgERuzgGiGB/9xQe9DpIYdcmpGHBsxuFKJV2sfGhSUyONEzF8UAbpHiXk/7kjXI0DOKHseYx119jQvoPNQJoHFgDCvgfEDm1JN6UAZOwMvp3hG9/KsmaMAvD9eyH303l0/2D/LEh80IND/yUAoLAAUFkAAgAvytLPNyX/nd/4GnypuX6ngvTYmL9rEiKxAtCH2683KQ5E4kKD/GytBPh3DgV5UEbN4/eOmAIAAGg0gE7Nih+7XgL3X5TSD9qb0f9zh3xfo+K4jlNltMwgdIAAD18AAQxjpevzaP7UZ0EhQBHSV9d5B32AXFBgnf99xPfv54D3FQCYwYWFcQCb0X+sgjxy6NeUBZjkdUIz7qFS/Q56AYmVj1w3I7h/YD5w5EXJm282xW3ki5n2ncABbKS8DABaZavLIZyaGT0AgAGYsoOwAoCkENmGD6CB1SLfDMz/6kjG1MJIxSvwt/YfCIGO4L8MAHRq9gBQfuTEAIAbZQDGQl+5kIPdBInbMbzPLEIC9m8yvA7WAgrOMPVDcR0CM9tI4Cj8b1bZhNVYJD+DMFQLVW/6942YAvyiDwBOnwJmCb6LyWzDDGACFeCdk2bOYRaD/GjwSH9aGSa58DBqYebFrqDG/FNqJqJKoAApHV87DdQgdwnKXz7VGDEA6AoAwgEAFAEvsw0DgBHgneMMm6hxALhJ+hltsvhvSnqAV+UUzd/Ib9piURO8Y2Rmpj1jEWAFAPR60mwG2g0GYAHAsQBQBKpIvHKDIQCIv/gsZhITlYGj71zV2FSzyWBuzT8C+M8ZdglKHzjgpncvjAAA/D4DMD7QRQXYBADgs9fFTzUEEkmSwZ23LJ0zVQVxVeGJ8guN0GfN3/SIgwGkNP+sferqA33CdJEoVaf08b0jfgr0fR8MwMPNlEZ8DAEAyuVGDQDlb++5x5STubj9yXP7VUUD+cMMJ6I0wfxxYKaxf7h/FWGx7C1rIUCDvFTmNH96lIliAwAov4xrlf/zJM8NA94gA0T5P3wppyaV2rH3b1QJv1xV4OdkuBAjMuhn/B/2iGci9Sl7Z4ZMXiG3d8KrqoHCUmL7mCpGCwBfBxC3DQAAj6AscFC+pzbqAb/9CBOpQnjGhq62flP/Bt4/iqrrz5k9gATYcD1693qOw7AAgADo1KoYwC05w4T9BgEArv/F++AiC9z/AmofV0ewFNB1XGywtObvG/ZfIFdSnkqbfpq+RP62PJlEXhwvOC6XcxUGi/eO+KXE9ymEvFmIt1cxQORyIH+wQfmfevC7SOkVvvW3+gcwpAphlgiu69PT9Xpl/3j/ovTAA6QnopfXEPCxFy6BEb48UgaE968pEPdqdQsCQMm1BQC2Qfnfeob5AZI/RP24c1UyL87KROh63/z93OCfkrgbM51i42SxTW6P+/WAS7XApakgUZdGCwAXwAACNsQAWiW3Q/I2YgATz7dvOp7rwKS4w3A188f7z1HytG//eABmVDxSgKnocdK+ngAQUDAAFZsdzWZ4f1kAmCcbAwAIf/Y9AyKZGZdD5j8U/8ReCeF+PULv7+M0dGv+WBurgQ1N1R8ne4e+0Qszz6rQ9AsIN8G/8PSuAoDNgguRbAwA/jBJnrqP4kgB6eJfjle+ZGMplAh0hNZfRwCguDnZzklzBXqANRFgkYwpnr/3wMRI7//rVQEAQ+ANAQDI/4zPNMflT0b+qzJgeAB5Wp831o/5H1aJL2Oear8+nd9CGu29mAe0iaOlyeCgJD0pJlcfmL2TAMAMAFQeAA4gKEXZuiYA2NDsOPpzDP1trHs1+1eaQtSDK/EiTP9o3QfALEYFmJpqfvd6jgS7gEP5gQHEFQNAAEQ26107C2yi93sewuEZ0jUZ/3BFMReavwAvj6G/AQCchm9WJeGU0A6uUY9OpI8vO9UXnrrMWYFdYi1PgG2dHPHhWADw4v79VwDgXRsAjAJ890+5nxdZHOJz58qONuyCE4zWp9H1o/mn1v7NwkDluXAodVCAZ1Z76G+0P1ZKPDHaZim8f2DvAACuebnpAwDe/zUBAH+yf7/nOMuZyMD8vUHEM4x/seR+fb4O/s/Yv6+rdYG4KcFr+nD/TfYlIft/aCKmIQBwemUpe+AKLo4WAE5aAMBiBZsF8RQCgET3014f+8hPfvHdk0BppWmkiJ2r0T/GZaCRSXw1TfbDt/4fDqDErBD8TvNEPQVPcl0BwMhf6xsAMIAE+Om16iAmUGkfP46jUzLTTG9j/wHvsUV1vDk9PU8t9lf2n9jiYGxA9k1JPL3w3JV9Qy8AnzKG70SZ5HB8VI8YACAsAQ+IjbqWAXgGANQ1AQDl3/PX4zj3yMPUodH/YeJrKwo0WHi9H/5Z+zc5ENwW5QQpTQEd6H2rpEIXybinLozYN8D9ax/XWMIPY1PACAC5kV+za8p/977jOoebCgepj+HHb+P8AeHqTUP+jf3n1aBoo/8O1kSeqPv5+AeN/aYgcOghYE560ut5ojgwYgDQTT/PhcxqNgI0ACATBID1CiEgMHv6QWqw04wScYfhz0QDTthC598E00f310QTMNdv719iqphFZnDEz4e+8Gu7DgApSCGyDO/MeoAiSAAAr1EJCQew558xfSJw54tn2jriTn/gAc6+kElATeKz3qzSfyZVooz9Zxgs13BVbAqBENu3b/DW02i8wotcv6nLdDoNIEC5d8QAYG8RK9c6/Sy4BQB2Dfl/+R30aImLS3+xrS3uLEW9UiWC+c1m/cR8HQwg6se/2lhAYRig52TgAOYBAv1nrnL07TYZa10eNTeE+wcGBE6plFUGxM2AASZJCQCQX0v++wCefe6FsXnqHAAApkLw+cctaTo9NY9zAYz4tO//TQAA+l9LUnAAUZ1qjxxxvWUPAQ4QQIAAWQgLALMvjAwAUgQAOIBOVQpeAYBI1waAibvJ3/7iG+cXhi2c9YFjDWwlQ+hmWQtcolcqrjXaP1h503rAalvm4ABkndK6X6dPTiwlAl+4LgAgM1u6hgAgApWsDwATextkz33AnIKkFZqFCtYEXCz8E1oHSZlAHClyjZkfU/mE8JdX9o/dIUZbPFCgKNBUv7tkAA3yTYETA3kwD/AB8SXdDQAopWPlb3mYA0EDSNcGgInJ/0b+cR+F61SubfEz3f6ORb8EohycqsUEq09B7D8dpf30d95flZDgeYWOD/dP2bz2n5u5il+POa/f3e7/CN/bN0oA0EzJji0FboH+M1TPdV8BJhvkl8/gCnnhYpWPNO+dJgOC6A/ag4YkC9/mPiwANPv6b+fE45TsuKl1CiyP8h/eho+nhkNaGJ1zw54ne4qLKyNmANiZq4tEVe2wCAAc65YAANb5i38F7ovz7c14D1PpBUfQcrHjTWVuGLcyMIlEm9mgEbUZ8P6+YHwDK011SIfiKt2c+nsGTwGP7DYDAIzKMebuewAEABxZtn4ItOddu94rzpIkUSaoLxX+G2v6PLEtgBJ8Cdw8EMCmff+D0LeL2+eMuSBdcHKEyKLJ2GdLyW9ySWATqECXAQxKs9EeQRMBgCVlJX8rwxAI
CFqZrscATj1Oc64yL1OY0kxsTIO6w3SA5n/mvke+/HL8DBJgBID6wP5N/I+PoBm2iIvUT6Mi0v7VQr7Hj10cea8Y3D++zOCK8LBTNUNaAGiV64QAbfKLd7VJ/eBkK7NT18gDIS9uvcAvMzY+PlYG6VR9AACVAVSbkmzExIACUh6xVJoYArMAnX4NIWJxKbi6gutR9nz2xoowaWcBAILyqh28lSUIAJlbrA4Ak9b8cbW1a8A+Qb3HnbrgBQvzu647/u1X8BmXjEVN3BFh6I+fs/6uwERVHDiAw6nzyP/TZP9kxUu7+SiA8mNvMheqsn/EsAAAME5WHYranpw0of/XDNVfJoVJ6qPKc1EqoXHtV6JueeurAwe+PTAmOLJ/BMGq/Kdr/X+vXx+jQAEiQIFgafB7e+b9u8xihrrJGgBpHu0RpGZRu0hC4wFb3jUAYC/K/+7x43DTGY43EEOfwGZ4+aG979km35d8tIB5HJJtnr8r/QcFMIQpRAoEHgAgiH6zIgiYuSJ+NvitBnnq/z2SjqAJ8jXQUzjkQsT9cQgK5JfAAFdPApqyN/L7r7FbAJx8YvUfAQCQA51iJr2xbw98dQX+1FihzdsHxSQAtfjH+wTAAIAEChAFKeCAbQy0b4E2ijaLAXmhFrFj+kLx2YqCmR0DAIoAALDs9AcCJRAClJnLm81VXz1P/eKnEPqCoWeJuXUI6EAooBCFT5n0bvb+vNjH7fGEI/WrmwGBGDFY+xeVw4CYsaxjUyhl+W/6AMCSd09N7CYAUHyZYEUyaAdHAMAnitUAAH+ySZCf4TZtMz7fbMDEhwDcfByBmGcu3r04kF/AV2/CARv454YA2D1hVc6khZtx3+zqIr80szjQ9ss81wXiBmIGf2+0RxCZ10kwgI6dCWcMAD1gutor0N0g/4NNCooOuo+b3zhKr/EEOWhSTumZU3ebXObsvsbiO8xHFxhhyRPmmu2mQLsqzkIggxiIBmnhnzmwbD3kPiJeafx28IsJ/spIngOQAdCm7/sBDi+zU1FBfpzfmvirMMBZUIDJe03qR+LrvsF+83+cUZqLg9n4Bw07x3xxsTEuAjofQYzvR82lBIBJgBq+79RiQIWUMTiB0jQO2oLAanaYhwCrsFvi7AXGb1qRHts5AIhAfnDoTjUSDofCAn13A5pe5f0nyKmfHjf+Eo4pwKYxZtbIgVkHzcgP2DtvVF4M6xsnxrGpHg4ADUDny+y/Shq7mAYOGA/8PgCAKv50954FQf4mghPjwgSAOBrcAkAo/GgV+c/97MEmlj0oYbTefHCCaILzb+nvv1tl7CbgAL7fIIdw8B2AP2tW9X82AMhMiTACgMMAAFKPCX5mMPaq0QAAYLyeAsku+CujnpoIARr28BSumYkHrEYVuQWAq3JAkz9pkH/8OKLgIeGQDPAxoC/aFDcwgL/0SSv/hJkMMfv8J3k+jy6Q0b4CFNUraGYhsCYgSoxUs/DZ2PBqkAZ5/9LQL54K+GiiAdR/lJ+ywGq/mQmqgaDEydX3/wB4/3/82Ed3aYbnmwOAI8g1vtsEyev9QG7m33DMwQQ5xPV0VK83WZX/XEqAtaz4NaB6TZ1QkXLsmsJaigoAOi28CSHKA+TD8QuMXQWAOwUAxyFEx4cQPjQUFQDAi68GAPgJvnOPTWKY3UE5lqvhAG0wBjjFC+9++iU+3zaWvvhLCtQbt2SlVfxT8X9rAlh6gFkgdI2Vt/0eAWx9+9TErjKApo/ramO3GoqciAB3+YJFrxAfBHvmuznWyXLmI3GGT47aLwpG66l/z+/M8/WSu2h/pnIDALyy/27l//H+7T5YNIDUSxTn4y/M9I/5DM8LH+2fs49GfgSpH1kDMM27OBTYekB1FQCA/HtueAiiBbj+PLe2D+QBTyTI0zr9/e8eWSY/TvRgdUSAHGnm0v0vcaBapnWzLgOgPJ8NcfwG2af29ROADfLWZf5y+w+jun8fASBnbr9zUXCtMmCAKwEA7//Tv3wt7LIr1H4QHk+A4SrJQNz1zSkyMyz+bPsbCORwOiyj/fcPcwKW/xgASDSjzUwLIM84PCI2xSR2dUCvLLBeYGx8LGEjBgB8zWCxVy3GQAAAgA5otLLq4TuPMuP3Qf2BNfgovDF//OUzP0MWv2zG/WvtbxKNAJAG/fxPYe8/GyBg0KR1NKEBA+CC5f/YtVG5yACa5n0m6E/FRwPIPO9qACDkvt/jqLDAp82qrA9vHzef4WvnT++dJXv3LpOfXCoYAkCTVwXAxv5lfxAkvviUCAC9UvGFsf5wrL0AAJyn2FoG9j/yoWCRjwoABhC3BvLjAG+VNvetuP/7nkTzx/sG4Y0KwBnAiTAs9vjpvfBHfjKxPFd+kmH/27zWdLAq2+K/51YcGHzHfJEEjL4+XlGAdnv/Y/vULWf/zfzqeUK+fZ2x0d0/9iNAFJC3qvXYpQUAZIATy8UnzzzKAPzR8WNRtzkE7GvEADAZ//hFMrFvRSXDmNYIABHz/YEBmAxAX3wAQPAdKgA/gPuDzUPSnH1MwVc0S5YU4zgX8OxoAOBPBgCAA8T2+s1mLC9rxWwYAXEm04MnmSgCCNrMn/dRBRheHUh3z3tPm9KIxZUHUBgAiALDlpd2pVf2D5IqAACcoDRYf/qi0PS9XQSA49QcAGXuQH4LAIWuD/+5A0+ffChfsn5zBkAcwBv6wG8ff/ofNkAe/jy/b/FrLHVpUlAZa/+mAtCzYyCN/F6umyn8D5yN9WeA7t33Ndx4Ew7spqdWKZDZcQBo1nFCLfNiry9/DgbginTo/uHH2PPgcVyildOhDypAwppR5D+DFft3z65MGJ/E4T8QAzKbAFiyfzMJD2OgQtMoCgBDxDhZmg7x5a2VCpwld18RjH1+tjEyAID7Bx+gPXewGVDj/tZiSP9BrnM3fn2cIfcBA+hrAOBmgF5aJGPv90FiWR5jTPumAD5n/QfQQQKkAoAYeFTdx0WMZQUAdnxu2OrJAtd2lyXaP7t8dt+IngEfahr9b7J4aDViK3PdJQB44BRA8298DpqBFX196QH7E3DtjB5vmOzoVVfUIGM8x/6/CAhT9QBk+F8fANEAIASoM/AqA1UDeH16VwEgquOF5nG1GhDlB/HDIK/3PcDdIP9x8PXcb6ZLlw+/oQRQgPQho/eTk1eR1AfIySA16Iqp0qoDAJ1fv/kTFADpgy7KBTZ24LV2pTdfc4gZvv6UkF1IhvwCk1TNpg8GYA8AHICuAODp/ilNkFO/och1/AjfNJsDBYDgj0X3P4oPN6vIv5dc8FOzHyPQQ/hfOQCrABLsqa4TRvn4IjnQeOzAzJX9B8blcyaSXHyATJwRjI9sfzwCQDMyeVoI/nA3vEqKwJfw44GsVfq1cYp88fRJuKSE2ZJWcwJNVAABzv/g6/tNgNBY5cXsuMb0f6SDpQIIEwANAMDh2o/qPMmpMgFobAEgdDEXZ9gy7inSRU5GVQh0f2qeqfsAUJYQArMWKGmuoyXv/5eTmOaq6pkq7cfhTpT+9fH31nq3a+z9mOGOQBpBjBf0AwB8MFkCgNiMh4bvOfhLIO5vdhUAcIcTAAAyQIBblVgAiAEArB+fBCu84WQguHnMGsAfXE+hm/R3jz+9eqFGBQAY/OGgjMr+qymQg2VQoQEAUXLtjdsYYIa8CJCvD9mIaPQfnM+VggFkbjW9Czxg6WUuTyOzGKQNYd3sX8D7layq5zEfcP6Y+mimj6/9StEgZ5BfgcfkRv8H+F9NwkQIzMBJggdglJXVjuFxYL/lN+TKDC4M+OSMAt25cVTr0ywDaBoAyND6E7j+gBoAoM0LqIf47vfMPTlTimE/r1UBTOwC/HEM0cmaNwUA4KdNQDifL9m/Wg6AAjxgxIFYYfdHVgGAmaHHhdmmJjjXAXvpKpPYMQDANabAU/NY9g0gYDirUCMDMHLd97u3hZnkZsJlw3y4Ge1G83df7pcGrPbZS06yFGKFiIml+GeQBDfydyAEqvNyAACNxksBe3qX
AQAL9TSObTIqAPIjALC8flOV0Pz12wUE83aWReX7Egl4GPnvPrOe/JgEw/FfugKAcsj++53iEPGkrKsWcmkBoNEY52CCD19snN0F+RvkXZALPaCfudb+QX4fASCI6sfbdhzvX+8RCU7yrGwfJ9oE+O4VpfqmN8zjyDoAAF+aprgldUn9h7fheDgmiQvc0Dimxr4dHxs7CNHvwffNtpHnXsGUUHDjyAqCMAeEDMgCAJq/edBDAAhoesHe/zOPA9gFftXPa6o6tcBXECXHvsQdpmvfP6aYMWbmgwcAawB2FLhjKkFoPeUQRyW4m9RzQ7NAJmx5olDCEACB9PnqL76DAIBVClHu2g0GCeA6c1tuyzdJsDb5zckA69uitM988c0MggH4jSeeapPJdVL2k43jDB9ZcU3wIP4ZEADjAuGcAQDlAAAmyD+C4InrAwDWAeBqVPwBmY6+Nih2/EyS5Omw/EAGAx+Y48knJtaVHxRAGwDwRVHY6od+tUe/aTxUeTPlSi0sqL9/e67RgEjvS/A1C7fslvw+AkBaAYC9f6DAoIrg747jH3ni5AUhC4hlK+7TNC0NQFxQ/rcIWXdgz1PgXDQoQMGH7t9rDfTfqbXQsyQJ7miWCocHS7T/K4R8+M0bBzlXImc7kglpnGs80Jh84LH2yvtvGscG8ktj/rgWi2bw4yEAgPp/+Opxo/9mlJcl/z6iXwA+8Fu4rcXGevB6EvtfAQAG8g9HQOYdWNF0mgrQApHZgnoDAFiOVnaTsiy5KiB8enZ2ZNuB7zdlmggAWMoKZ4BV3MAAPJ9G75APL/hBJhneevUxeXDdbD7kPzVLrrG8ahINQPu4IngoA5R5fQKIg08DOk0LyZcA4N6A7zoAIAMakh8BABnQmS+eOqOZlKzy/Cg/kB8TC/r+Gcx57l3fv14w7z/AAGz5g1dlv5eaPkIFXxzs7jAH7UdH95UUQHrVN98euDKzK/KjASBPlx6GwIYC+7JlAWD/+3t8rbyEprRSALT+BOVPU904hy/+13hkxDpLv8nFQP+zPgjaI/DAA9BSBZrh4HCTJi3lwSv7LiksrywFY2dGODHGyo+z2ag0PQzwPS0AuABMFz74hvsB3n+U9lMffo6xb8BfT96fMInude//DGhODgggxNIL6IABofxxouvzTJS6KaoZ4hgBzHk9Zf1xoRQ20L5FdgEArP6bxYBYEQNw9+q7DMXvP3njmz8y5Dw//vvH+y+j1wAALLQGL5isZv8mBAzoCcYVWwKAvZzvcgiAbepp3qoYID504I8IDIgVKH9gKnKxkdl0+SjBwKnf887H187RNQieHTA43S9/85YSALbpy0UAKFWpeVlCEPDtUbx4OBAlewdJ44HdkB8NIKJUZn0GxAAAPAQAzN1BrGNqJU3NA+Y9VRLkPr3nvo0oAJmIUh+OjfLEBoBLBKDqfHXcoDnPpWI6KDEAVRAFYySKpVYcmCHEzjfugDI0Gu8dG7/p848+Gj9C/u0q+aMlACh4HwByP9I8D5bg3zz7FCopGL986bONiD9BXgL5GchfiH4FZNZ/ArE6ECpdrwucQd6tAMAsk8eFMmj/EATgufP3RwgAZkx/M9Jupf+4GxxDAAquWcgs8Kt6N2x9wwKwXNO/AiRvZGMFxkAVABTFAP+G7h8AgNMTEO3QJQB4T+wuAPgIAM0lAOAGAGJX51OUZ/Dz+abYDz8C3wiYZicff2SVV5/VAOCR1ACAD3xRKWv/y4e/xYqnC6DxmmMEPo7xr1jgXWSKf/9ql15BBgBQMSDMgnstbGTJk0z4dEkBFK7Ozf3HH38ZFOD5jXyDegTy5xTHzIoK/1tLq3BQ13kaZajmvLQ7xEIP7R88Deeegu/58OwOKMON5HHPg5+EZ2PkwNUAgDXcUpoAAK4/NyEAo9ORuX+LfhjIBYnJkAXfzG4A+/ryGwDgYpAAqxxgFQE5pT/tg6WnfoL1YTglwlQBY0UufLoeB/vPxb7RAgCoQKS9fggEHt51W0GzzjJP5DjoHEu4g0Li2kym/Qf/QchPNsTKAACQAYL7TMQA/4cJgFPzimga1G4AAPvIviTYZQCop5X8FQAy34tjGVHWcpOB/BCOmjYJ5t9772y/2PXaHzsBT3OT0Onr/tDYuLDkqVRe1wIA3jp+J1X2esAC37rpf4xc/pMIABECQBUDF8gAwAXRaYgKEuaz/gGIzG5N+8jUfGyQlkcR4icNlFiRAaw4kBPyOmsJpTUrsa/OC1slhCIY/CsXz+Kd/7YDCYCJ//bsyWYmQXv148tom30Gjqz8QwAQujKtB66baL/CvsC0P8AP9MktT23Y/MkEAADYEz6YimT4CbTPgB1Jp0QCPBgircyUiGIRIH6QDglPafiZi1svTo4uCWgQEAyg39sTAO8LZXM6cOPEtm9gt0OSgfknXD/+y70bf53eSy40m0BhDADY+x9KgBoNyIppmrQCv9/yNkMOJOyJXQYAK79aAgDX1VPaBeMMCkzf4UeC+Sci9+/Dg5/Y6LP0BNaKsEBzVdV/ucvtH5eFaE+4fKHoyR7SvgWNo6Blz22pgi/Mjh4AfOsBaVnalr4CAbBF634Wl/b+7RRDD8w/EZ+9/wTWBWxUA/49NQDgM7nsBTgejL9EAACxC2AAEvsk3LBXYhNsoVqh4uryi2d3QhcmyX1A6BmSmbeXVdQNA0DZBwBNW1mKy9378mO3j8oy9OLfIH9obPx5NsIOGQCAZCC/N7wMsNYpaV0mGbh5VW2Rq4U98y/KjI7ARiv2zmpnsGOFQFYB6lpWba2AdX7gi9jJ+KDXU7mu5CJ5daIqC9nwI9MFmlYA0Lf/4QAAATA4EZQeZf3OuxfIx+KmxuzsLgKAUQAEwKUkEPzHdTwEbfMBiMbex+TV4/cY57dxlXweCwYY/EcqW/7hLrf/Wiw1xL3eAi8q2gdYgQTADSWEo2cWdwMA7KxepQYK4GvKPMctgqKvAKb1WyavtDd1/4S0mwYANJOmDHpJ/ftJkI4bpK4oQc0THKNkAwCIAMqwA3/l4A7pwSS516c4lpirT9qzy+T/k5W/SctBCoDR3Nx/X/8TlD+DqOTv2OPb3lRNAgRXpmMosYPgspXLQOMkYqqFcaW0AOBY/4+rhCEAKBYw8XbT8yMEgD9VAOBL8HUFcn0dURE6rkpsYUSSyDjO4BjGfrbZwpQG+Zo2TfSULHsA6RMAAICEpsoV/mDsTYO89TnZvYWBFgBMtaqsdL3I05S5cDOJsp+kdOOWEknx6S83/w0MA0AAKAcEYNkqeFcd9nohThOAS++pEtO+aP9Oqwt3cXHURzGBtWqmXL2ZQJhuQh2GTyK1uBT2/uG/Ga5LktnYi/DjtJ/fzNdvUwSAIGdyUAG3zP5xZix3C6nhT2AIFJoMYFcYO5Bip2rCZ8kzQTofQTj3yHL6ahyg6dehEN6DBWAEnDbB/F3jszBvpVB+EahsHPV/kyZAUwsA1SA4r58A6HuBmKUidnNORc8AgOvMediTWnbhG7ckTobhn4x0N+DxPgCU3LZ3NyM0/2qjG+pt6Bjzf5Zsuh4TC0Ga2DNG+/Zf2cDSGrRgGrwrzgRa9kPt+2SXQMDIbzpW/T4DpnAjtTizY17wExtlEJ98Z52Sl3UAAPdMMe71GyBWbIByz6tO3FvocqwE7UkT+aH9u6rLc75vFwCAGQCoR8KaP/cjgD+zycOKX7acGLy/d+xjsvmfpu2nFgAyMzVsUAY1OIFY0Axk1iYH4rViDzMACsyg5yl+aHaHCgBnyRtsvsn4wyvs3zjAOk7tAgA0/p8HfhTAjYPil6XVAQQDCIGPfk62MJbsPhy6Dx/4cksEeGABTs3VNHMAdN9UlgGEztzcnNuDM+iVnseBALBg9WfQHQcABcIb8d1ONRkDPy3HyYIiuQShz+IWbuMp8KZM500hZV/+CgBqNgSk1JOJnzf10IsNOfvwi41dBABUgHmqDN/NKccJz/CjognAB5QBdyW+tJdsaYWRBYAAAGDw
BDBMAJywaIW9Li+4LQX3zCxoULmyKxgv3tpxAGivAgDzAwAAqKK+tENeq/Z413GSQro/+IqQK1uoTP5ZEwGA5ZkcLgFcegUJAxYWnmJ5YeckYTFCD8fheF1WvLFDLQAN8tRdtMn5O1dBmMkBmZUFaWLsP6cBnD7+qPb+wSWHggk59i3ZUjlig2ozNaEcDA4cIgBYB9UMaorxNzW+ESMBwBVB4AZ6oDAhlqQw/uzqh7DTAEBVwLlO/SzOvLDaFI9vEh7Tgr+Noc+WvkGEAMDSYpkCLBGAuC4xOQteZ+mvvPDA26/u1mjQAQBMU3ypDihrdcx0RhyOhm17tTjQRfDoKfAiWypHoWb3bMD6MwCu2v+kOp7J/NuJMK1er+eFtY53Wi3k4rnGTs9Ibs+2x2RCGleFAPgYjfhPE7BBxGi7KjeuOQpi1JvHCPlgSwrwNwsAOpOZ138AHyZBMZxM6RZMK4RI1P0SlA7+iFoQt+6UF2iQ9xgTl2cbK1tqTSGQmVhgAZBRlsUejusx07GwKscRlCevnFu/5G/tzxMGAHIfp8YuBQB9AuDUyjR2Ga4KlzYDUAMAAC+AvwqVHbvwWzJaANCpBQDsyYbrlyq2a61wsDkW6gXBobvJVj3RREQRAKLAG86AOtUSMacmaJxIxrDocMWV7RoA6HTeAICo1D+Lq+nG8IPi9fviwqGt/0S+AQDOWoMawOU7YF3POe11FzgH99eacy0LdCAUhrDh8o3/sdM1cC+Qb/TwbAkEwAEA8LzJMi8xB2C2eoS1mswD9+ZLZMt9SU+bRbAAAJkZGrviDMC/SKd0vQUIko3kYc/rmAUtiovPdkwLGuRFftel/776/ad1+8ESaCrczO63NfcPP4pqNsXlh7cu/xMmBNC0NI98rrssBYYDcUStKDhtGgBohbYRuIcLAUKIyVm+wN57fmK0AJDj1PZonpbA/qVMsmGCKpo+/+Zpsg0kxhyQZnXmGj7VWsEAQgpsK2G6PjR8aLbxs/d2LQuI8qfIAKao0hGTGUS8Q/YpcWnGp7NkyxV5bb9iADgp3l1lCbTbmfO8hYUFDmczh0OZXDR/zysWePES2fFHgMVLLL1nyLAQAKk1gESkaZAlRv8HPx2WBIyd3aL3MwZg68hMaVHFf5dCAKT6uE5Q5AtcuqD+Du5ngd9uCS74zvVCNsj7yVOrRvAgf2RzQPUkj3yhEjm83Dbz65ofOrUNJLIMQFOc+jsIAJYAoPAdyYVuptrAA45md21BkNMD+wduIMbJaNeDH2emEGA6or5SQsadwX4PR1Ea8Ge315RuACCPcNzG4AQGAODAuWQuMI86fXHI9V/4aDcZAKMGACKgPzgMeJn5p5o9+/S2DsDMAgUkd133KgZgbaDlqcOHD3dbrTCc80wlOOgAJuTOPLXjUzDajUfYS8PDJY38FgB8cP+JyIYOAOgfhG7vb4OPPU+e0DlSYJq5bnUESwDghCbgDRUuC/Li0K6Tgt/uFVwU/9tOCn/xKXJxjftvAgWYn8dqML4C/ry8njKcybqN+38CC8FyCwAtdwUA1LLIjYtyoambvKoCtvbvdhyv4AsLTBdjM4+1RwoAJwMzt7Oe8kyq1tB6R0kjzZ55mmyvFbsPALEJcVrucBlwLRdOFhfYaJoPUO7DM+zlid0qAxgAwPRUHYJR6Q4tOHR1RHP2M0LObsMT/bu2AKDdfhfwiiXwNbB6fnjhcG/OWIOBhLmeSci/MpItSQfaw54V5ffR/KenUulk2dABxEHqJ+rjU+SL7Xjip3FkFhiAF1cIEA4BAG6QcsNygS0sFOj+qp1qkheieGNZzf5O3PQa948Taeanp6aoDO16rwH7qdcpe3aCNP5/ZHsAgN1AWcWALAJW9h/CmeM06Td1U6B6YBsQTqaDf/G6JiXJxxb/oz3SHEDjAvdxaBcgkJIe7vSxCgri+0F+37Zn0tgQIA06XtXrMNQIwhmEmUJrSul37PdpP/Y+cL+fkcYuAwBef6u0w4rtE1XII8r8rz8n23uJaiMAYCWMVX7z6QwDAJBgxflCsfTbDpYAgglcHskpXJ0FRwAA/Ctc8H+ZGdYcxqZAgwoh3iDbbMV/muY8BwDI4gEFGLyEYLDjhnJBQwgknbC/U8/D2ss3dhb9vjex5v1TkH/qRCRa0k6rRwPF58lm5FP2+XYN4GnTDOSnMvSGcgDVI0AuakoIHJdHpZ2Ri1vmWqAHLdXlBWCAN7bm+e8YAxAaXL30FHbrlNJQNQj+02bA0ke2P4jBJAHzJk4c7FMAewRhTflO7CRo/z57w36nBrmsso/7w/F2BwACf34qEljmbRfWtTD1neCg5PS+7XPuvAIAz20NEGCYAjheT3HFpdPfqweAgNjfvbTJkpsN/0RXAYCuT9cZLqEb9GoAN2UpK3Tx8bZBaC+wqNxQ4GUA0Knsf841/n+Bd5YOBIen37JLOyIRAFgd6B8Ow+fm/vHppyZ15Osm+3jbM9n2gAEAAEQqHjhAq/8dp1YUNc8rTa8IQ9yFyw/nMBFYc0vVPY+tAGvb/84AQKPxiRY5FZ4slrq1nJqLwS+dqu/ASDoLAFTbJOASAsQQYUOkI304HJ89ujjZNvb/7EF3nJzbNfvHoU3Cn2Ky7C9sARYM/AvNvzk1TWbb2weABb5gAMCIPrciBnB6vdO86BVh/9cuziTkXI0tLjZ2Rf4/MTblK1ngrgP7UAPUtMAZNtPz27d/ZABBDiaQGQDsY2DHhDquF8YqzzmckNffJx6CI1LffLxbHBDunwZ1v8RHF8R/OAGQ38U9BnRqevs1qe17LACkiZst84BAtHEXT+zyHOAPwg8M/zrhnBkJHPZ6CisBwf7XtoWdAQByyddB5iZ80K0X49MX1XT6hJ/uQB2WAQBN86wCgP4RAMV0HUei/weq9Ygpsplpv1W6x3bT/uFzklLlCjuvDu8f5OdU62h+Ko22L38FALn2Wl7VCjAEAE7NU55aUJ7Xd/+tsgv2373r233k+1v+pvs2A1vH07TwUH4rPvJPyXw/j040ox0ww980TQig+xePxl8tv3NVGEozMH1B2m14odvD8uNbCdm3a/d/pk6TTJiBhWbJpdH/Jo2mT0Q7ID9WQuYGADwz9rt6C8VUSM5xF1uBdeI5t/Y/F4bVSoDueVwxdpRcISMFgMYH7bG8CN3EtL2g/bv49EH9plnnEu3At8DVuyA/M4VAFQbAGThF08VxWNr3o9S/Z8Zk/c6RcfcI2b97xv+9D2cu+b7riv60EgnwXwL8RfNRNL8T8rfzfMHskPAqwd1+HTyuBoVQz/vj+W6rjwc4C1Z2u+L1D7czDxS09sON/ck/NNoP4yCAILDxn8zCmpMVgZ/S+jzc//Zzse0gZQgAOc67M6WQVRcARP/KDXtqIddcAekEYwhxF54sX7lCGtu0/w3/3I32K5RmGTddT/b+HZlj31B9ekqnOyD/AABMYXWvTwNilwZOJ84w2oMIoOXYBIDtj5qbOw0+QXrh+HrVdzsAAI1zE+8UrtOybS9lKVtg/kyzqkF2ZwDAx70BaWALyy0PyNyY0bgWC41LBiLtf2mgtkEOAObN7J79zzbIM7l0MkN/zMYOcMmaYvCDGw2DnQAAhgAACGBzoIONQA7WmLne6d7prppbqgue88AG1AFCvr91+z9HXhx/Z0O+a+9s+/dUuIoFdmIpwr/koqDTZkia3gn5udlvAvLbTgA7CbbmtLxW2QpFKRfA/MHvObYAtizVK9v+nvs2SiF/Mtu+h4pYsf60oswB9hNA8Ddl2sPSHZDfb5qJSFTJQXMJhpleM4AQCB1PsaAgFrAvwv04yPM6Yea17hhvz4wSAEDHbsVOH2nbHkzwnzcLHk2Z6cdRvhMA0LQAYNphByfQ0j4GWvhA4EeM5v1uh5ldjf/BRh5/x42Talg5IG4tZnXGoxPzOCJlRxjQ9xjDeo6cewMEmEMS7M2FTuuP3T/C/4XOMAB0+diB7YAgCPVxIR7dYN/Cz1nmAQkV
xv7B/buMJXj/KcU5mTsBAIU28gee7OHEy7BjOa6UynU4L7vSDV1eAiB42A2sxCuk8fy2r/WRjXJ3lJ8H/fAXfJJfF7x+YqpuumN2Qn5NLQCUOO+0rPqLPJnyGlANpgRYv9K92vDDsNNqYXVIK7yNfEFGBwCNc+SbsbAW2rY/fP6qOUWdinzqxDSOiGlGO+EBCDV7EzHLrtQAAzUzS+GwRKwZ+PWPl65r9/x/4zFy6J3MNv2bWR1xrSbqdc5OwP3bGUmblH+1d+vnKwAQXs/rVWFAiNkviHdPn+92u4A6/ckYc3Ng/4XaTh00YPp7fw7ohfcmNvI1fvd7FcvBtipw/yJliT89Xa/j7N+dAQChsaAFAFBhq09Ybb2SquvWVGGG4PaYLs08UrT/W2de21beFWtWx8ee3dgY4d89mSD9qby/a+5faLh/BIB0hwDANwDgS7X0kQlNTB804C7nSi94tWH7nwOVwEfTm4/MNEYHAI8ROCJATAABAABJREFU8g183xjLDu3TV82jdR/c39T0dERxSt4OAkCamM7ySnzNscoO7V/4TE8tbeFu757/h6N9KXGcbMj83eYU5am5/60AQIM0Prz4xRerA4ACD4h9Pqbg3Ws5c3Ph6e7h80v0P/ROe14puurbmW0dwhkpUv31tWuX95Czv9Yttz+rEpN/MY04r5t13rj+bIcAIMdHjQUO8NeaM3VOIY49kGHN85xO6JZlgRMQTRe0Km79P1/bVt5tgpDPDxYbWSQ4Sc7+k595IrDLOtH8XTqVFub+p213zM4AAM7DoUwl/Y8qOZU1HDeCL28LYP8qHLZ/c0YGANZ3h3u2af/vjwEbi/tvsxCVClzhNz01PT89DxbbbDZ1fScAIMfNwamZtmPl50GGZSa4K0oxzabq/odk1z+Pkac+y5wQp1CV0rPyT88zNg/4NzVlADDalPzAW78ag1v+csWt4Uwp7AYFAJAGAMJOC6h2C+2/i8kvx75+9ZQ6jSTx221k/55vfPu6K6Yp09ccJ7yX/IwGcWaHfeEJgPzzUcGmp7AwvonrH3cIAJgqONj4XOvmOafKcyoIgGoQDXg92S3VgloQ6B9LcfniNnchNcie8TLIv57dAFJ8lDK3NDN/lPTcTs0JpqZ8Ng3m33cAdCf0PzcDsZqBqkYLCZUEQVzDcYcF7lQXC7p0hwOAWt/+3dvW94fbAoAZ8nGGacc4tE+S+PQN7o9OmdboCIJ2nIK8IwAAcT6cphD98WJMOLgNBLdFS0HB/iP/yq7bf4N8riDisxkJF1+lM3oC8A/Cn2mwAKpTXBi7Gfkb58ZK4DbBJ2R59yYWAud5LjHCxTA47IAdeN5cr3teYdsfVn+0Qkz9dbtiDOL/rff/TJDPWwDjKc0PXSOKaE+QB9MkVtb9S3z6Rvnx/ucxAUyZAYD6TgAAR8nO98I5k+c2Wc7QdUFoMPoulwoVRJSq7I5te/hBg/xDeDTls9f8QpPkXipalv6UGVY+yejEvPanTsyjCaQ+JkF3CgAYbkZKBtPVmMI6I9wXr7oLguelW1vV/r0hwV7b2ZFggLJferXaUk9izeH1ug6iKWP+TayCwf2/OwYA9VRwO12Uays+2H/hlmj/aeQv7rb9L5LnAP9MbVJmir8dPj1FA4rhD8if6gDl36QCCJpTKr9cXsbYQAAAJ4AcFwEAKyCdXumd7irT+w2eB6LjnrH/UpHteMB2Y/aewg3gp8+v/YdvaEpXWPeftcD9Byh/egLxH4O/gm5e/tU/XY7svhdaZut5sttzPK/mqfO8i0lAmuvUx+FjH5NtFv+1yf986aDrz+v8moPEJsg/U+lV0Y/JfrGpE3UN9z+P5h/5gdkDsBPyawsABW6HRQMImIfr4N7U+UK3y7vFQi9c7v9Nf4QBgHND7HJHGUCbfPX3rP/qYHoyXH+6znIb/qHqc/TQdCdiIAQAH8IpgYOVA87yzLTY+74WsaR6uu7TOjuyy/Z/gHzpYucpjnwwO+pd/8S0ZvUTxvxxmS9H+aP6ZpzPnzlYjvC+WVHHzAoEgAXDcaWHL73h6dM9JfHt37h/rAQuwfxVb/z9fVe2lf9/AnQtD6jOZ6/xB98/3syywtR+APtH9z8174P88+b+aVMLnevtG0C7TX6gOAQ+c6HNbkH033UdgD4cP1csFB5Pc0BNAIAv3yLbr3x81Y2DeRD/mkOl23+hmeQmJyVx/ELWhLBPR4h/Vn4DgOlOAQCwKVGAA0QDYEA8C1yywhUvFAf7X+n/LQFouUf7zmCRfHzXmX07BwDt2QNlC+G4P5fW9ehUFBj6H6W4BIdy7mtNmzsEADqta2E2a/gY/SC4+Fo61v5xYvDuAkDjQ/KGsf84tg0YUoL9Mz1lyZ+PI3HF5gEgwbXiSTbeXsZnFhEA8pwbAMAH75p7umfavWohToD2AAwOd3EC7N/Hth3W/CNndWxgzdfPgU8eoH5WCvMsA+bvuDyarmttHr9TBGeqFTNvN9v7gb74YvIHYanm+u+cczjwMI6FG+K8U76gPJ3CtwG2/fqXZAf6P/ZQXoDrvhYDeH7yq7yZycI+yMVOLEU0NUX9abT/Ju6AogCAm7z/NT8+AkCzqcx6YAh2gHhynTO0f+Vx7q60/34AcPTO/leYJTcVuCCFs+M7AwATRAD/7/S/s+tmzTrFNTCY/TWrbCkXAFE7wwCamrG0HghMhlJhykwR/zKst52O8LvxcreTgM96xv5tUYqblPpEnVHj/u0SGMoS+JdNeYA2eenSpbFbX1keAZzbd9DkABaKnvU1OAGoZTmfp1yzAQLXv51WY2Nku2OQGuRpRutpqhM+uX7+j2ovMYU/6P3dJI/qID+G/5HRf5/m2weA73+xn5Dbsbu9X+bY6pXg+1ulE9rpo1JqUwgGhGtN2Wcf28yZpNhWwvJrAMAE0eD/hRlR5joOHEU0NU3TEyeW7j83+r9zAJBSmZvNchLn4KMvhJCg53HpXGX+hgDE8dFBMNggHxc6KVihU7ojANAgH0nLPs3rU+Zm9Wlmw//U7LE0m8x0vjMAMIGFQGldcAiQU1mLhY/2zyS62PnUBEj5Z7Pt3TP+mcbHn0nD/435hzIB/0+ZoX+pb1dA0UDBSWyNAi4TZR8xALAAzq5nH8Hdlm17C3vAhV0cBN7tFurogS3PXBy+2IsspZqfuemTxrr5rxuYmxTKtr3EpQD/j/Ib/Dcj3AEAJPzYwIG3TDJNIePRH4Ru2I9wseuxDDH8d+30XckxOsTHYP+5xgtribQZ8b+Dnf24h2PdEOAB8mPfk6LEp18sxkuS+om6j6/fcP95XjkAlrOdCQFwN6Sf5hIpde6C8LhljsMBSMVXZv/69h/efnRQEN8gb0AMWYQqqqfP7AQANMjLS/bvtGSrnI44NkQC/IPV2wMQSb4DFNAyAAMACaKgV7l/JgSNGKC1KQWK/AO7uAeAXCGHIP7B4B+zUlkis+iExuInoH9m/6VhQAqrFzanAK899thjjcZjy99axst8AW/bm/NCs/QxNGMwHK8AZmzMv+A5G4c/ugOJ0Im3gU6xN9ZPANyN9q8Km/oPJRcqmmKsev3XfQOQYKF0awBQbc3Zf/ttc7brz9BaxzPDfpUXysLs38GdYxrHJYGerf3FHr/0yEYL+yeA2OB4f4jfXlxboeB/uEG7mVASzb+VcJVMnaC5Kf5ratO5jPIbBrQjIXDTAACX1E+DjoPAkmNlCJdCrer+sSvodkI+6P+8jeeEwKGxotmkkzsAAA1yC+b/rBtysxLsnybaPH3h9fcBwBzA9l8BGuQQrtZMI0HrLHQK3LOY8ySgzMRqOQQ2fhS8uHsA0Hjsw0QaHm52MAIn9erT3D8B+E/9Sv2RAZQ5274H2E/GPaV5F5PgIT6Ch3MdOHpseeW4akmC9+9y7edk/440v02Aa3n2RkJ++9p6/v/HfiwL3MEDbBT0SjanBTsxNV9vpqZzH4/ARwAo/C05gBlQ3jtvc3+EA84G3h+3zXd7tVCV
vW5R4P6RUooA7C0QQlN6ai1VlS2h37hqku9aAHCB1mkeBPyTxVVTqefamE/bf8a39t+BH0cUMpmaZvk02D+1wwvxAHymgh1ygLOg54FOhUxpWXMD/BZc8LzbU0v03xmYP9r/HV8cIf/2xVIC4DMVgCbOR4znE9sHgMbFN2Q//x+aQb11LX2zGCHA27cm4O8cAFxAAMCG37IWsyYwPoBcBgzL7MwNCiGZPvPU7gEA+GTXlD8a9qukdGmkKNp/xIM+AQIGgC0htLk9+dsfjEOEz0tMgtsOGJP474Te+fNS4uInMIXugta/mdkZ+b9/12fkGmsr95J7qZeJspQxsNGgKEpaL3Ow//m62YBcaUCAbhoMYPPt0OfI/mOtljvnzg3MH7tb4SC8mtOTZbeLy0cDs/Y7wBZciAlXv/9248A3QGj0oYnXNggAZ1IKzvWlNX8yjM/2c99tCYXbDnDVX6Kmo0Sb4u8gsFtA4QQsAPg7UQhFAFc4KFSuY+C/xvzBncue8gb2b9ojnMr8nSPL48jZ55/jzcjM7NPB2e0DwAQRYTWRG3efSC/yMx+in/nIT4JlABAEOwAAe8lJCPTyZhTE2GUMmoW58sRs3AYmJBIpKfsp2btb9v8YGW8B8YUAoFbLMA3eyq39T0W+MABgKSACQLDdZ7AZ0vK88vSQJThha27Ow2e/YgH1AABAwbf7x04C4PqdNBOfN8uWkEqG2PYGRFzXJfh/YIBUmOSUPYIAfGRytQdsXDNTDxY2Z16xh4X2VOn14lpYKnztgIBISQauGpdugjpQvToANP7w7eW0njJx08ZmMgMDaDL+zqG16dh+cm5c0MwF/x/X4sS0QNZTic0f81SLog8ATLOSAzfdPgA0yOcQ5woGGlULBaaDgM6D11NdL+y3/nXMQ3yn0wHX0AH7P9delkZ6jVzOIRiBC2L6b9sGAKDksfVEcYatl16eKhyJNx9pAL28bwB+ooIg8LcPAJPkuI8F/0nNSQzhS+DMhd/EDtEAazDdIGX3kcldsv9zZByZLxDSWsfsAZI8Unp6ChyAn1cAUDEAUM/tMYB2g9wGQON5g16/EMsOWmUhSpEv4NgPDgRAASreuFMA8NoL1zSSJvdUBvTTEWCBgdBRyerT4AGaOuF9B5hrjgDg++lNSz/ZhvK07XP77zD2v1TcApEAmD3Arln6p4B1Kwle35aFJUkpUv/p1T3AT8iDaZ3yVxqTz28QAJh4ZXb1lAH89Efd/YRc8pNY4ehnl6M5JjTKRB1r/3OWLAcADrHZ9gGgHWiwrBz4rwe2j90wAuhXV5riU1PzE8a4e8h84jA8ctU5NybeyHFwOxPv3Hf3dgGgMfOSax4AMfrFIghBk2buT9XrNAhUMGCAvlK4JGb7AIBT94s8kA6OHEoUNt6C+euAYQuaacEAhvQzskszgD9ojMvScdwMk7G2MjkVeeqD/TdBAZYBAC+4v9UcQPvcOYw3fxC6c044mPUFhhG7Eg5dMWwD4xgLC4Vpkbd2KwT6ycyvdaY8sP/YRqOsmegIGWAKaloBAEbBmKJSvt/82v5kEyaseI3c8npjfSD4ghzrmKEfg6xWB9g/V6GpbmthBABKp3FEgO1BBC4Q0d+QP6yqPI1ngCW+vWeDpzPzGi/emlg9YfB98tXNnrePjGsWm9HvmalLEywFKbEAhgZ9AAAVYH6AORC9/RxAg3wNrLfA7H/m4rgTlBjoly2LNPv3gBG1zCIunMV6ZNVueKyk4eKdX6z47c0DwI3k5RIgOcbqU9OXU2ruN/10uh7pgpe8kh8BoASE3j4FapNTx3HvMSg+yC9Fgebv29s38/dcGVH/kd0CgAfIWAKhr8TFz2bte0KZP00pNv+wZQBQYJfMFgHgnJ2ifeT2Tji0AMCJwxg1AKAVzb+wrWBK5k16w/d3iQGdIt/RZeKVnuOZ95eAUZ7WtT89j2ObKgAwGmAAQOv0a7D8hk0qHDhYMPHc+htiPiB3mqFfzpL9OwB5PaeF5XZm3JcSOc3x9Cv7V2mU/mN1ACD7Jr55/cON2v8s+ez1K2sRlXMHpOvJg+OcekB/XOzER/wrooDWNZ2aT/2AqQEA5AgAhdgJALhyAfiE6HRapuQbu45V6Vrzx+lQLa+gmlcjwu6448gg+b8M2d6D4Ew8PLlyQOfmAWCRvAMBMK77U7Y3j7M0ZRR3AkAEJAcUUPulDIpi2wDQPvX+65Tyllm2ZMYO6tQ3FcECo//Mazki8o8/25jYFf1vfDAmpOOVLUeaBBQ4AJrW8zSdmjYKMJQDKHBI0NYAABPQx374w2N2xL8xg7jVMjNA8PoZPoIKU4WPQzhLSps/3bUQiDwpykx6DsQduXny4vN1n0II2KQQmPM+AQAA8ESJAHDBDuf6Hzc9+41K4LffWveq9pP9y9i/YbZK4agfIJ2tUvUkmL9GBajsv/SCeuS/uIMrwNa4k7/HrVJK1UxaCfh/rPLAXnSqo+gCyp9qPgQAzOd4/2zbAPAhGeNUqzjLnFrHk7IEs/OqiQheq4UrwLWfqxhB8/bbDVNZ7XP2VfbOKj5yz+ZP52EIgGOwf8N+kyJhURRAGFQHB5gIueQBfCkhQve3ewCz5BNGhYeThmIJpNdHR4PTF834OTMewo/875JTu6L8bdIuk5o3wH/GRTON3j6Iu0GbPoZAuh8CwQ8NP6TeCgDsJ0dvv91ZmvEPni82NUcQdJX4LSz1N1NIwBeJJqWf71IStDF7T6CylucIU+8DgvJ69ParFOSnBgDy/kOALhAAfD9lbxDy5WcvcVUK3XyTv7+upf4HOTo3ZP8Q4M6FLrj/EMtdOzgPQWAPHGoA0h+0/0xSGt2z9tbpTa2kW7OSan9j3MWlozLXLto/lnkC2POcRtGrRx5KMQNS8OUAAD/ftgGgQfYfpNqLzbY3HPbOeGlqwFtYhKxUV6gS+8TcsHX0duycaK/xZc5+RL7X2D4AkIeltf/C6CBgXETF2JifAg1nKsmKHQaAWbLnZJKZBzcw/wBcTW7Mzg4fNptXvTr1P22c3SX/N5Y4tazl4CB24wB8uP9zY7gcl4ICYImmpQB5BQCbLwVtf0GO2rm/1fs3/AILTnDYdyIYDsA1HfhmNkoJoVFOKRvfpRH4f/hFDqjrWf03r/3T0asXDzSbWD1TVACQLwEAMADGX3mlEGUJjhuo6rq5inNk/+3e0ItHB0vae8rt2AIorHnOjfmbXanG/iUw4JSmPx41A/qC3NbB7Atvtjxl7d83VchRenmRHE/nI5oLLpeSgH5hAGCbhUAPkMW7GLj3VuiY4ceMJ6b4BEcfYvMnqIAHXIx5rWP78dF4s9RmswAw0whw7XLNNZMIiiII6vTV/TOX/DTVflAOAIAZAEAKvK0QAMK6u7XEgiuJlV8+vvwxfPk3swEzuwgNfgT90i6lwGYWeVZzpSPR9+HWZTafXr5CAAABhXIxYEAgPxVugQxgk/JjDdyxcMkJhiCk5yL5R+0DYKmor7V/mYUOOED69oHdiYBeIMdFHGehavarner1y3D0D1FsgBSFKvJBDCg8IRXEwDk+2UmhzX6zfesMqAHntb8yfxPhdnDlJ5B+1yRBcScGBD/G/G3639g/UGOepunL7dEyoPYRcnsHrE7QwpEtiH98/AD3jiK4/8ZxuH+My0xpgv2A/KCn+bYcIPCRvzGB2+bA/DHtKwHwOzYN1BX2ALIWA1xtjRNy5/rmv+oBbRIAGuRRJAC12HZiFEwA/sGN3goAkGsEgL4BsJ0AAFDqvcCq4QTKpMijZm5e/rhdPpNlLVOJ68HZ55/sTg5wkbzCnZp0Xav+4I3T+l1t0rgEPHA5ADDmAwAkyWaTQADjR47FQ8Xv4OFwEjZYv+DwHSvzr0YwQyjuoANs7lIOtEH2as+BuMv6/5wyWr/rCzLbeAh3YGghygoArAEgAEC4YswfPESQ3/X+2j/nfhB9v2ezHmHcsSl/cO/dOdyCh0MAxErrxxGcnnIZ0M8vR3sAgE23
O4YA6DD0YomNvj6FYITWLx+Bb328GfkaQ2DBgiH5hWI03c5xk18GsiwwAyIWhBk5DdYvgHtbAg7xj9eSqabqGNm/pV6YzQHAPvL0mRCLjhS2JQe4B2X+MyzCf8VvIgBItQQATMsMKPB2AABI7QWVsALXLTE6Xw8Cu3mhNFORcT48NsYIIF9nyK44wO/PHjgja63M4abcH0CO4f3jYpTIKMAQACIAgJKyTcjfbu//gOw/5jpLq0WVcnH6FcissO6RLXA+MH9j/zVPspQ+Se7eFf5D3vKFE2cxA+xD/q/z+l1HyAsTBAFAAwAABV7gCwvYupSLVleWXPU8oK5NsH/Nnl3v0ZOQK8fuMMt+5vBJy+y3bMlCgcabOahKp3lhHl5s7tOoAVBht0Wb9ZPvjzYJ/P2Z2zrIwYROcAIe9vkiAlBdf/UImZggf6IRvtWb5SDBEgOA+6fNLZ92g0w8dxC8aKulsNoF+Ic0G9/Q+E0WKCnRObBUs7GtzoDaFADsm/g2MATAxUJsEFRL+rQBqnd8mjIEAG8nAYA8fhAOFMueAXDBxGzUZ80/q1awZhmbiuizE7sSASySW4u4gwEA6n/OqIjOnIOLanycpqgASTIsvwWADQ0FXcrc3H6HM1gt78gkc80gWKk4aza5ffq01o8H0QL/nynwvSd3ZRPyTOOrQrth5irzzp9rytPLID+g75/8JkTE8IMWJjrHTy7cEriq1+PgKPWbeVGssaqzEv7o7XeYPSdz3pyZZtMyXc7w326vhdXQuqmx8EFUAGgb8TPphqreTD/d4ATzLed+F90Q+y64hvt3BXY7QgCQBtGFGQiLcDdgejUAtBAAfLrF7wifl153S1Fi1Sdoe6a6yhJvMxao2kHpuXj/Fw4s/t+7AAC/nflEAP13nARuAhgAlfw3ZKJtACA1AFCuAIAk2XIhEJzAO1mCpX488PEL1Wli907Zj7F/MJEkqqf+7uT/GmScJxAAhAEuKkP718cXMaadIPcbAFDLADCJN8YAjPeDf/77kTvuuGPp0T/ERcuyEBK0X3CWp6m5dPsxG5haYQw4mNfT6KldeP84h/Iz4XheXOW5aeF/fcXK/yeKXaAgvxgAAJdhr8SwPTe/FYiPV7P/fzuHr1btAzff7ELM7+BwAxz510Lzl92yhR1POOywyAEAlMl9VOzHfrw41PX0/qdOPX+t7Nd2GEK7fTPOIS1VjvJ7tt9Zp1wf/9DK3wcADwHAQoDGELAMthYCwBdtf3kXuBq8cOnG4P67g4O19o9zmLLSzfKI0ne2nALesyn9P8eF03Fr+L4JP4IvvFdN7rVBHvZpsw8AgwPIMoiB/a2NBZ/9kDwjRM6UTLDMQibYCZjJajGgZ1ewO4CPgtWj9OndyQDOznzJ3bg0e18YlnqJ++3kyImZh6wCqNZyAFBlcE0A+AL+e+TID8Oh12/s5/bKEgEfTKhcYPAveUpLs3gJBwOa5z8vxlWRRVqv3z962feTHx67Mi588DiOIQBg/7w4/oF5dQYD8FMI/svS6y5UWto1ZaJqQZvf6H5248VV8rT7MCN44MCfPQ/7muecjtdz5/pXjPMPRdcD888LTICkZjCgmcBs/ov/uxc7Morq3133DeAieUQFT2+sGWBVa9xPbgtx7EoptBvLuMAAEOyfFQ9ZoRAAmlj7iwDAKwPQiVsoiM+2AADtK+TceCIybLQE/MMgkHP2ZmErv+1YQAwAgXFn2OXTPLCxIXCL2wOA9swtzKu1nNC8/+FgstfvnkCq8lsAAJ9i7WMfAPAE8m0AAKD1TZz5RSLOPPzwqzRQCaeRMqthWy38P7N/Hu0f4CGiu1ME2CD7C+4kbsiNeNpX91d+xRgAAkDpGvkrAAg3AgBfkHPHjpmHvsG7H5Z2A8XnmgmVwH2nOBQ7jwLPOj1rBlgVCvyf6yiKyPdG7v+////c7i4qHcSqIgBM+8nxIfmxOqNEump9FJYpYcneQv4mE0X3M7JKfR1u3/rq6LhZdOL1eqHj4shzu/kEB3/hvLsSU15v4hOQborBYixsCDB0MA5lDgCwbm3xInmEq4Btp1LowM0IAD1AfggAWlWpO1X6lAUeK3/OSsOAAm5UQCtsGGLNzQMACHNAQYAfgIspM+x8wDc32kwM/Un62X+vTOD+WRpF92zoqy7OrFIrsqkQ4EgROK7nKKDlRQHR4N+rsokJbNj3meaybPUBIAAA8CBa8/P6VkztozHu+8Ghl29ZJO13KKgSa9K4Ew99ICgqBZxzFKWPfrg7DODIGMvixCkD4+apYDdUjgcVoJkvAQCKHwAAAE8PrgGAbXLsdmew7Lpq7XCR+TF8NUuw8DsVoAM6lfgQZjYwlRj8ZbKVFSz369HvJ0ctf7s9c3soxwSF+DdUttapKdh3qtQ7yK/xgVbKlmlPtIOCVU9i0orxrvpmtTIl+KHHxv7ewuIeWfbmnNCYv7V/2TWNjqD64EU5RQCgvlmMC/8ACEzsI0AYyoBG9V/vXVeZvlQFFsturWG83ZiBnxLdMOYhs1CGiZU/FeztD4wDXAEAOLYTNAAYAAKA3nQOYIacu60oksLXZuhJAVGFAuefauMA1CABksgMDMCPouaGxIB/fLLNHMAHTDnSdQMMQoROsnerE50gb1cAIJcAIMg9AwBbWAwyQz4Hj//dZ39mEg/jnILYLGX9CeQhWH8L1CAJkIdHqX/j7rwBkLYKnKwVW4AHfPr57GSfsEAMuBwAQH7LANbZjfh9LNu6vRMOlt3i0ze6fwGUF81fHRwfBxpMMRrw/dAxuOeZzagZ7obDZSHAgPaMvAqw3djfcaXHdQgBqVF/Rlnw3ZlqDBsCgGYM7t9VffvH6YXgxru4tm6MLD6/gkxi5DD+Z9zlhx8vxFU/yAMq9w+QZx48FBa7MWMJTY4Xbx5Fqjyo54Tg2SEEWi99v5+MS8EEhGh8C3pi1s16ruc6JifJOpnnLphiZ0rz31+p+g/6ACCXciAAAJYBsE0BgNnjeeTviieI/9hqXUpFuYRQNxKuwT4bBYFjwIWMgC/16J9vXB/Z7HilFy/9WX56FQZuCgA+ZBABhtK0wDAt72n8hCwDgAIUgDMzuRhtxGuJLSUB9914E/N/eTf8qLNnG7Nkn8+yLGHNxHhHYwKo/4nZl81ovZk/O2IA6JeHfhEIR4aZzfNS9q9LEcsDEAMiAID8Aa/kz5WTJJKvzYBM3Ab2P1z3ihqOjX7AIJIvP9z/ASHfghPxEAW4tf8W+n58CDE1JzmuS/jxLgDgHZ2WlIyHRUvaOj/K7797KWIDAFhgHHPS1SOdeaBC8wcqPNZYXEbRH8NY9Mq4VKaxpwvmX+t4JXY9V/YvWIGvCeKtA/sPXBlXlMEfY2kW4tXbOAgwQIbYGqL96Xp6aj0DHoc70AAAaR48sQUOcMvBv0OEEmIbtlcIR7k989KvU58Oqi8nPuwDQGspCZqXAADZZgCg8cEHJgHwesAKU/KBCWC4+ibAoQAG6GZSVilg7IJTJhedzqe/We/+24tw2jfOvoLltBCzTGwdAGbI6xx+hFCghXOasKGI/VEDAAK+RxFUAGgBQG3lFeCJd83/m5wwX/sJCj+70NRzTQYQfV+ZiMAOSIUIwH98d/oAZs4dZDKWTmKKUShLHx+cu8mCAwCUFQCYAwC6BNfEWX3N4H//kSO3OyvNH+s9OXv1oJ3vPds4IDUee0BVX35j/6boHA2xnv56tEUAiw3s0IcYOCu1dAtXGABIWfrSoGsW5Nc6YLyHAFCIrlnTxwssWONav05eGLL/xsxj4OO+et/YPpay4mJTDyt6PVz93bvN9Drxw7f2u/u+Ek04R6U1Ap/J/ZndWC7OIsSBO1MAgP+ydth2LCuCoJA0iiLGNpktbix+C1HKzTj6CauSPA4MJ1S4qZ01dfpS+2wfZS5pagAAbH6Qq2dgKsoDirZRfo0TPL868oOMmzdmtH4EHYBdv4SYm9Ksyv+aCnB8GGKYi4zqx6+1wuTFj0VSgsJI
FhyaOLt1AJi5XMSA06jd8M3F44NvOwAAOCmxZADwC6W2Ow9gguzx4SQCnbvG7SH4Q+RjCnExE1OPmj/9l5GWgbdnHhvHnb0z5CDDaRwmAQDf+p+W9KTxLI6l1oFcAgBQgNJRKluLAbTPkSPY6dt/9HdM2XsL073i0NiBKvIG4vxFQrELVWuzfhEjADiBglsejgzoodGWwcMlP/8BuRkL8ZV2veqdA8eyLvmdiZmHcJKoZQC4rbhbnO9y5fYBYGhYIY4DGh+/VFbm33Oxxa0EwgAhzdzNY7eNjX/M8kOfWfj7XhvI1xGmMyWTNJBG+0UBuiWwAlLgOHA6Vb//6bUMoNG+hePILtkKAyzb4WyTI4KJ+kZiihJHEcSux5DWcAQArAEc9B9jIRgCAN7/MADESeltNAeAxRAfHDvacgUqF09A5yHQdeMxKanGCsQ6N5s+DP0rkyIw9E9rOk3/mazHgNrjXwqEY6CVqh58s/K9cBMA8AJ5tXSAhhjz9gtNljMAjQ+frWEAgF+oxN/KSKxhhV68h8E3ZT7mwDH5U9gkuzX/PK1Hv1kH/3fmc+kSqPC5xrhgDvBUk+KnLFr6KW8kD1NQAM3h1pYDQAIAEK2e5913+x1D5L+DzwDY6//Ic+PjZHiUfbugYPhJk9v4H8gPHxq8yOrRz0dKABbJ+FeEHA0xBi5YWEqPYQysF+hzDwwpwBAAgF0bDODlnAGA/GAFAJjx+Hfy1ditXdUV3aIw3N+Yf69nalyxneXDcfLs+ODtHj7nxiiDqw9SsxTTRFcFsn9Uadqk9anohjUPYJa8Ss2eSupjqTbV4pNNzE0/R8bHhI1lsP8lDOWC2wMagAhIc/rIA0tWdgn34OTcy1wzowUr9ZABqKsA4HvtNc3/h7ffHIYluhYgGibai72jx/7XeJlyT2Y6kqG1/9I4QKsAvq7XH3pvnRxw+9TlrNUyBepa8Gl61+ffb2wJAGbI4vfHODDguMQB1eB6/jI5MQwAOLbUAAC+WBgEQABIhL/d1VCzvshilVO8fwD/wSu7KcagUfqrEQfA5xqX1GfPPzbTJn/m3Mni0kCvn9LGEMxWAAAUuFjyAGVNJnK1JCBe93LzNw7mziP7v/3W1hsMPeu2mXbjkKWJgT8esCXrx20R9fovfzJC6feRce/AnT/ywhAAgPNQeQqbEXX+JltS5dfINz4CQOF5cwYAzIdLAwA5O/j9K2bYudGjg0J1zbNWtdfM6ym0fzCyo9gLcKfhCGcbS5zh/0pSYJbKp+hbTR8gDobAccAU7L85Vf/Xv60DgO+ZSRX1aB7XNQMOvLjx3uDHZt5QWIJrOs4NACge9uakKXOmNG8PsRoAAB8BwIu7WKtoIcC7CgDMN9+/cuRa+06Q/NgdbqeDJYYcYNGmutwfYlDQFvUEGGCqTQAgrAboqhWL0unou+sZQGPiJu1zU0mqBavX2XMrakY3CAANdAVjIKCMBRq4z9heshIA8gR+aIOA1gAAAESitz0SDALPOPB9EQyMvzoBHwLA5v17RtsGCmKXnKsDZGZyjAkX5DeNTpT+tD0gHr9FAPBZXoCuFJgEMydQAQBbDgDtL764Eyf9OM7QIPeOe8cdx+wSh9deW1xervF+LrzQTX3LffvjlkwhPpxACgRghASo/eEt1dAFfAbPhSu88wsGAKg6MoQSYxi0YtvanCr6AFD05pQsIVaR1bqyK98eGOuaUnaOzt+afw/jevD+dxwFCtw2afDGMhX9gkMI6IlUG8235h8rXASAAADG/et1I6DZvAnRP43m61Hqs3s24S0uknGwfwXQhEsJ8XW2q0IANdRt/WZzSP7HZgwAsKIFNl/t7y0EAoBEAKgWPTceA/FufOsN8dZSQ2T7yBdf4Nf54BgGGYCwxvrxc/Mdt8H/8MFMux00ZcvlEZaE4CzkgfWD+jd9QLfZB9aNoJ9g6XSdcnw1ZPPwL08tP4KNAcBj5K19AN7cVV6M4AZo8s9DX2eC3IOrS5YAwBhA4IUJAkC0LRXce2/hhi4+OlnPly9NHQZOV09/OeLMX/vKzTiBdnx8/O9juJ4bnzlw2PnxfUvhJDKAJgCA8FxcllsYCChWA4A7zaSvo8eGzP+O2+Hz/9iItf39xlXIKwLXqyX1oOhbfz64fwr2H41S+ucbN5rdX57ZPyS16nU9s5BvQRdHltTYAIDmC10PdP58Zf/KAIAElZV/htMbv+WWLm74RvfRLZFUm5VmEF+77tzNt4+tPYqDFZnXYqnJvYOBdGphhhNyjf2nU1F9Xfuf+MlJH0c11Ou4W+PRTaQAFsmXOH4Ya07DPgD03N5c18qve1eGoOJWgGMAQBfk7+/vNgCA40OoSaS+hsmPN94Ay/jM/BD7v8D/mL9+4Nix0HgBXPuKj8LuD277AXqBtnkrzYV0XWy15kPO3zQjU2A36ePry9QgX/I0qk/XdRZDHAUUYPmb4YYA4Bz5WF355mBZxCAiF1xofubpBxrLASCvGMCAAeEBbBsAJojO3FqCdWZ66GOWL1Ka0id/MdIAoNH+l5txtKc6MD5220HmCdnCd34AnweH2k/PLgFAbOd04REE8ioA+Dd897v9drvltnbHMfz8n1WGda1BLmeS2HUwf9VPfPTvH00gin49ygRAg9yK5XZg1wgApcYV3aYLnL8phwGgPYbzP8A6WwYAbLvCea8CACV7yti+7WPrlmazEcYUYF3hbUePIvlZU/5bgPu6GaVmDIzEUZQ2+dcnAH9Ztwqw8e//7VGIE8FTUMYP/Udjwy2zbSwfwloDZD8dCwAKSxVQhIXum8obRCn7yYGDuKtiAUJgUPnuEADgsB56iw073rj1M4yI1Di50u6D3f+F6H97NfjYfOD7/MDkQOyah8b3isArQxnxiv4Nmz8FcvPra17hJ4KmzWY0rQFEBKN68yFAY+aAVK8rmSRx4UpkcHny7nD3FQAAWKgBgNhav2HBLZyarf3mNjRwkrwLX9QJMMc+BH2V/Klu/ni0T2DtG1/3sPtaHZw5CLGAyz1pS3394f29Z8khgKQAPEAcV7cPfwcAIAPaVVUCzpi4Hid9oe1j38sdX1QcFz7tte8vjzNHpkuX3/f+1ABgdPcaszB3zP5N4yUAQAsZwPmyrB653a+WAGCGjDHw/7ioKJSV+YPJ9+ZKWQLnx81lVX9AV1nnj9MsWy1vzvvhMXsG59aWX2DcGeG7GMYNLTD/yv4R/+rXci+nyH0+AEBE2atvnN04AZgB/l90sZyhZeeTgocGADjted3z3aJ7Pve8pfvfVyqdaxAP5MeoAdCuzwBU7vuXCfnm0itjGIjnTHk3m1jvttt/AKY/6P2yG306HffYUTiRO/d/MVjqeSGT0mG6qCJfXw/UHzci1+++Rg3YHxo3vp6nzRTin6mp+SZo76ObBoAPydFegS2pwH/dBACAJQfPTixz0/eAgwpy5Q48IB6A6ygcCEK3QwAaF0K32gU+/LHqz+g/TY7U/r9HnpLSNF6M//3PM2MSAMC0e4rinnNDBwAAAASFIQBg1NOXX9Y8LAWNZu1CKbK4P3YdW+sPFnXHDPkCQsAj6/qk2Ym3lZPVgpzpYe5XGUCq0xtO7RmZ9IuLELJjzXkL81Ou62mI67FAlyte3r7ksve3f+jlXW4BoKeWAMBFAAC7KM4XxfnzaPwehtN2zicO+zlyJ2Ds/pkv1rbL2dnjrnRj3eQ8kUCOk1z3pW/SZpNOP3gtBnjq1NvwRyPGH95MtvjDfWMYANgUYLV1J+z1Trc8+O1uD0QFQ57Zj599B5VXQmQGgaIbd8zfUiYHYhgAwxV5RRcf4vgCvhPJKvAx7n6p9dscS+eYqQRaGuyzOPEOj2Xo0qJSgGH9b0Y6uuHUtVH8s6AJupKn8yYdmvOLmwSABhnvYW0XdqeCAZhGz+XvqQAACWfA9RAABp/CdcpCgOVuJwB4XAEAZCytLr1/+Ub9/Ty6b9SDcLjZQVPKA39vkEsAALbfW7FlE4jOkrcDDgCQ
WABIkiUAKHNgAG3w9Qe+2u+aCd8dw/TcH13ZyJaMWfIoTgTNtb+M+VcBsE//aZTpz/Y4lvFaAMBCGI8V3Z46f/48Vwue+9W5mQEFPupxiQAwh5275QAAPFxchlsNjVX0XDvmsOPi0i/w/3fsJys32Fztv+8RbhbKNBfYEq/ypesH+4/86Rs2cITP+H6qLzc2Ef+/QJ4V4MqxoAlTgP21W16vN2emcXkcfnwMYXo9aYoeBwAQVtLjKwgCgMxNXh9nmb35Zm4nm2DaAxML4ZD1O7XwjjtwpO+59rn2Mvmz2KuJplmH7Q+rP8VVefWPrl0D0iB3wV/z9TxYP24HoyeHdffaANCeuMVMpJEuqEKR4SSQJHlkJQBgz8cQABg/CADAAQD0Np4AyTNxywnNAKaVHwjqor+MehLkjOnGKKUcu3mvBYAC36GVv6y3dII8yrkfIAA4if1UAJCU2k8/J2T8aBwaJwIg8KPbbrvt9q9IewP235j9zUHHraH82h+2fnR+lOrpB0dYAwXALzj6QAsAgADwK7OIvKsK1/0B+QIRoHHnnfsP3O4VsmIAXlmWlRH88bShyyWSgl6r6nfAZAIWuLnu0WsvCmo88N5xz4udoMlLLH32rejNygDyqP7e5DXd+iQ56dO7FjdTArSv/RS+AIquygwAVG1a8KPPead7p72eMuPKWp55xMTeBY6tCwgAckCADAAAhHq2uhOf970lABjMfO2PPj/SLxBZdv/vnQEDiK3v81cagJ7eSA1Yg+CTCU6tjdImjnK/b5gKXRsAZohA2lNmAACtRCIAqGClo/5uxQDiUCT9DwCABACgW2cAjfYv/w767+LIgyXNtx8QP6Wjr4EHAlCIzJOuRxAABAAAAGDw0cTzKwAg0EAMwLxVoioE6AMAPbP/dtcsbXZ+cFvnWPXc98HGAPBxN4ydPPX95RCI8jf9+g0jlLz9/J0HsR23Gr2MtEX0TqMxFyWwey/8weCP/igsuwoBAIgtGghAwGnj9dHxn+71PHcw59MusgH7v22cfHFNCDxF/ipc13GpFhA/D9+/dYD/+puN5JEmLgQXFsnMpqR/WFgAMHnK/njWMJybmwOjnzvtVTyuZ+qEEADUSgBQhUTO3ApDDx8OcnwkHTb/Jevv4KEcgEiqfbX83806bk2kK70fHEAz1fWHNvIE3CBvCHAgdTR/oCkv3bu5HMBjjc8klmpK1y2TlpKYz0nY5EoAwMldTMZxnOwkAEw8G8cdR0XpkPGn5hP5eRrdNGL/3yDfYGm7Mv3qhIwpV0ksRVN6JQDew/McACB2nH6zBoRAAABCAQNQxvHFR28+cu5OxPkv9n9xZEPq+MLMbxQAYBYtv3uLf8D/opESoInXcQGpGb6Ii4kxC15CFAxmDSYwB2TvjmPtLxrH7vjRHWgI6nz3sGrN4ct+z/6proJ/nh4yICD/xvvDf267cyMQ+AJ5T2fAqkTKWBX69/EfDIDq+j0ba4N878zEplzFRONMgOMMhKjqgPsAYNYU3NwKlQnmsIjJjGzFmS1AFM+XcbyUA+kKnGQGLAErA3jODf1vVex/aOuRyYaA/a+SBt1H3gtiFwhAusL7WQWo15+a/P9uSKBCM3wKYQF/+EayuTqABnkEOQ6OXnFlkUlgABABrFhEiQCQIwCEYTwYWQUA0EEAaG4dAGZJ4cSOp+sDt4embz4UNOI7oyYAizMHu7wrSmxC29/e/+ckywAAmFDs1FUA4DPOSwAAaWJgAwAZAkBO69Jx77hz34z1Qec+aG8CgB5BAqDrfdLbv3z4gP3PP71nlNKfBb3FqVPmJdzEwGj6p83TmEnjoe66c/BPMPvTp893uyUCAH7wD6Hte96Qqws9iWwZs2eAf/92bgO+e/afRex2YiA7A/kt/mNWy6/fv2/DCrAZTVkkl3DcLXIADPRbQ97aFm13TCYTogFVdS+2EABAfgMAVQQkzTh3nOGLfVsQSyyzfrvvzZj/j859cOTcqgTlgdn7MieuJcjdh5yf+dC8Xn9io8Lj/kLK2OUXwWzbD2yGAXxvdvYSRoHSC2NPcpmVAiOAFQ3oCAC4q0lijZYaQIAbyqDwU7+9RQ1sk/uyuOOKqN6XPOp/cP7ShadGPQl0kYzhI5bEJhyIWP8Mqo9V1Ql/uH01AAQ4BA8AoJrYoxLhOV6iWFoX7ldWnHa7vZmzaM/elziuk0xH6bIPHgAQq+aDI26CsABgfKABgJoEADCVu3O1QTbTfoAXd5UBAIyLT9upHnPDWS6c61fib9929OpYdy0A3KNb4AGDus0BGQMw1w/6T/2ovtFdMM+TzRz7C+Stg7j1V3SxAqe1AgCWwnaQE/DBhDQVAEiwbgAAgICeRY5wzjOTPBM5yPw5g3VnuMn7B7ff/kGF9asYH0TvcP+xH0Ur1D8FB+jXj3+4UVh7WGkdvHLTat/oGgCwl7ylkMrIltPyMq4ynAcu2NMrGcA9hV8BgBnYZi0gjiXnWweAP5D7CsAdidmLaEh6fPxlEHE/M+ou4H0z4wICO+WBIrve/qNjUnjYg10wsvzxHXMAFDhgBhxxaWgXAIDEufCROEqubO0nYOBS4vr00MVXH9/Pm08+Nfnvowx/PhFFYVOA/R1lc8pkvbxe2H+67lQo4JnseG8uxBDAAxxYnuOudfB/LrHmf5xsIhr/HWYAZD3t87/BQVA/9+v37BuFA5hoPPW6stsn8OGhZcS/yvxB7v8EOecwFoJPjwNVRPlbGC1bVjDXcYzUXVWZv037ObbvE3/9g/WxsE3edeOwJlZov3WALP39qQ3mNRukrfKHH1mdBq0PAM9/77XLJo2ZhWHmZUIAAOA0gBevAoCgDwBLM9sUZj9xld8WAeAsOaOSTuZPLZe9HtXrGgLuCy+OmgAcgKifF14JLiB2b96//zYAAImbSfTTKxkQAEBRiMypOZk9AARAr4MA4KdntjazvUE+BRrpsBP1Fbcf1X2fNaOXRwqALxAIgy0DWAriMRdyGlBgsK3c9DN38I2gZV1+iHrvrDAYBwf84TTTEux//0btf4J8ypLSjaN6mjYH5o9P2VGqwf6fHE0AOEGeVZjRqgDAvNcNinWG+jcwCRBa83fnegWWDZ42KZDqmb+DOw2xCFIrY/+W+XdC8wRq6MDti+TcOjVgID/gXy2L6kvAXze6UG9CTN/csANskLf4p4S8tup5XQMAGm8J3vVCzMRCMJjwLOEsKJ5pPLCSAjMKliFxgZ8cTK4EAAi4H10TAFZf6/g38m4hWpmYqtfrS/LjZx7x+eTIdwEuNsYBvRUuAu8A1buNjGVFJs3myxXT5SY+fJtRYQGgmtoHyg4A4BUCAeDc1Ug188G1FfGQkMLJppbEr+QHRgwE8J6LIyVALzRexRUcphFgAABhK3SxGm6lgTtVgUNnVbLs9UrZ65UYAYxvggudbVwIEi/m02k0oL/VAWiQn940EgBskPd5Ysb6GABoLXuw6yxJbDcX4rMA+PPQ62Ls37PLjMzf6Mx5Zn6RWtCYQ+nYCrC42neA+YCbz+5fNw/SuPFrIWstf4X213ENN/OjRzdx//9ydmKtvQnXSiMVwjYomcWM0iw/DfjKVdSzE8f1AACyrI8ACAABAMA1fQ15bN8qLwCzDwu3lNFUfcVnHjeDnyQjXwY4Q8YAxXqhIQAeUIAxryhLrPhjyxfcNshz2K1oljbbJJid3thyEABo+vXVP+oMuVYFU6Mx+Y4UWXi1/NO4Iah+z2iFb5BXTBxcLgOAGvp6YL2r2rmz2u/isJ9u2TOlAN6PNmP/vyWHcu56aj5aiX91xmg9fbc9MRrB3yqUGWohTCPA8ic7K9JcnwMZFoDW4SlPge8PgQ3N2RcCAAJMjeBkd69CC9cgwmCu/RjZvz4B/jRIHC/o4//Q/YMPinbq/vesr4S3gF8rMZVrKB7EAKYn5cHlADBBHvd9P2CBV6u5/YmVgAAVAKTrMoD2C+S5VbKZjdmZtwu3zIITK81/Gt8hLpC9Ix+E
O3Fr2ZWl14FbRdiOj45hqyMAQM4OLAeA9icIAIXw+h1udmyfCwBQAFe7GgAWyYHxa+jh7N53VCIwAFjxmfLhDupPkudHDgALpmvfG1rWXRvkrzf4gdj/PKZR0JneNrY5Jt44HriyFU1FKyxgPuC0/k/3jcgBNMipojS9C4VpBFhRsoMsCCBtJQdyvRZmAM3UShMSAXUAs8FsoK2BCOds75P9WPtf1y4m9k5c4KGXRNMo/zD++0XAok3e//NbA4AZ8noXjqFl1tObVQ1AjnKW/3glAPyFUQ0MwMWTMGPrDAbEbhkENLrWXPR3vIPffHb1bz9a4Aywlfo/XU8CJs+QmdGPwWxgBYD0nE7NDKMMAQAUeHTNdLAcAM6SlwNcDV0gAJj6MMsCIG4SRd6kF1a+Vu8n38buoWukph9OkiCWJ+ZXHkAugqA+8l2ADXIrD8z2KdmKw41b/LJg2XFLheMDkEYcPTZDzs2s/CbfW8f+LwRZ6bIT0coDYOBU/omMrARi8RIXtnnJNAJYAKgEwumFXutq+6/106TY0AORkPH2uOvBrDo0BUT4nDB381H7AfMfX9//T5CJkwFOglsp/zTgf/CrG9o7Je56APBa4xaFg5kxfWlQqyVxRRXTKwDgLHlGIQAEca0WD/Q/yxAAGL1Wx/o7WgjGVmoGeTQAMuHWp1baf5kwdWDPbswBP1AUqmXiXaxfu/mHt80ABVLMBwC489zMAAFwuB9KAAAAAGgr3ewhxAAA+ApycoWyttv7pSz0+i7sYZHxzJ1eGQDMswTuf8/IN6E8BgDACrOA0LuaBG/oA2p/GkeCcSyB3W9wb9nn3Lr6P3tSuIl7lQOo1znDFoi7R5YA+TDpj3Tq9qv2MLmBJg4uvtWb66mrQyBniB91nCoysGG/p0o7zdg7Oij/+gr+7UrjscfWkf9vx0UmPXGVA9SC+r/aQXHXBQByK+Y2pdtBE0AR/h5w7EpaAQCLN36WpNiuDRLHFclBE4hxFhkwgLWNtf3BvtuStF6n7634H849ynAAMV2h/1NRKZj6iuzOBwAAbs6U8QGju61NxnAzM801P7r0egP/76sfJiUOQxdxBQDVEcQdNwlo6h9fAQDfJ18prddLYs5eeUfESobRifr0cvvniUb+T3YDABZwLw+u33KHKtc2bv9muVexoDlrHT1A9l9dALXn/dffWp2cgv8/KeIkc6eWKwCwYRFQ/59Gmf9ZLPAJALOAqmWngZii3xCbmObCOa/3x3Ad4oNDnm1OtCp97OFssJtv3j8zcydi4Ln9d+4/N3N07Frxz+xxEZeZnJpeSX8S6t+/k/RnHQBoPNa4FbuAcHCrAQD3K/KsCLT2lwPABLlXcJzXIGoIAH0IgBioBeZK6+tUAjYmbhE5+Ej+1DAZfH72w7c1KI+jV+DfFFVBoA5sdRPy5lIAjXEAALhwx1h1y73jHDmAuzq11oE3fmzROLQPviCLxzxXSI31ER38o3FoBjqad18Xt0P7D61kAN8/UIqH9613/49g/BPSE/PT09P1oShAJDuL/+vlAHB0j8LnjGEE6GwQAcJWT2HqrwAGwG5eje/OHPuzKy+vutTyBXLxZAAAGNdX2j8tGR1pCyQwAM4WgOciAOC125Ids7kA8/y903/0qjNw1gh8bJbEgACWTSzw4rY+8+tjoPvnj9944+Px8Ytrxj/A/+Hsp6bmp+eX4b8y9r87DGCWPIftENX4JiS1X808dVeRU/rgSgBI8BUwVyD70OYut+MqBAD2zNqAPUl+GYBPf+Xs8J94gNyL20DjFQnAaFrjssR9pLE7FiC6vAxDzzH9+6AKN9+GKysET5vcM3hwJ17okRDORiicWJc4tsSrfwIdx8sYTfVKACAz5MARs1RzrfufPJMlwvFPzE8BACypQKRERP91V9YgzQIAMNzMk3nLEWBD0UBoNvuB9neRAfBVlte3STv0pLi82mPIBFm8oD2RxOmQApg0IJMa7X+kFdCEY1tLjr09LbhLpPKxB0Gwp3DY8eneaTd0r5UBMW+ic2GIEAhcYmzmynBmfXxMZmWZlYl6a9U8EMh/kmUiyaZPTE8NA0CkjP+f+JfdAoBnRdcwQBPKwOcAIS8VoNLLAWCG3FRqP2BaggHE4cAE3E6scLXvVRR4+HORHBSff/zfhg8C/vBJKZg7iH+qIrg6L/OAPbE79r+vPY7tPODEKwDAGe2YAOIFQBpmcW9GXL/99iPHfhSLRCAAyKrGs38CHSfzAhr5DzUmr1J/8tt1oGfyDMiPDwDTQ/YP7k8Gqf+vpL0r+Nd4y2yiTUwpUGsoCAg3YP62GNzzuhgCsHzssVX8/Cu483LfKtI0yMyFXEJARU8MyI99B+DSR/sf7RC0zzi2tQAIFOj6bNMP/tckBrEU8vSc51wLAMwioZaL8xD0wnIAfIxckjLGsab8kbMzq/4IMyeZDLhXH7Z/bOSXnOpf7fD971nnKBYFVz1ZerF9+gQGQC42znA/XZED+FshcGYny1q1pepwMADHAQDQ9eZDE+uELJMfXu0D7k9E3hJTw+bfjFIJ8Ef3bLKtc8sAQMa6qis7NqYLwyq5hyMRdV3bUg6gAceOkHFP5pLhUmg4KKe/vtB8aplX+BFg9lXyz8ys4/9/cSYJmMNPzA/xP+P+fLz/XfrMkMvmKcws7lvxEram3g+Zv5klCiEA5ow+u9rPt8lbcuzKKrHcv0+QA8e1ZEXoD+zfOoBmIqimPx/tCIgXSIAAwBeY2cxj8nhep+a5XfMy2OvN3fzHXq+zRgpw0N1vH/xd1e1ynbNLS5VgF/d9BdjGVfKmFp+R/2PV+//wOMuCwMUE0Pwy+pOP4P7XAYDGGzjm0ZMtMxPVa4VHyf4GeYnplQDwC5HTIMCZLbU4DAdJUPCA2DtYT391jTubmBl+DTr7y18FAfj/qfkh86cR84TP6PH2xG7p/5jqdXv9cK4TVvXbruK4phUjfGyHBU0ezwQrdcADkWUDALB/pebJREf0oacm/vdNuKC7zwim4+LEMPtNo1TgWJB/JbsGAI3XseobBwJIO8poI9zfGZg/lsS2FI6j1/7D+2fba6HdKr93v060QPsfMv9mBPEfzdOfj1jsF8gZs5V5YQGcnyU+LbeGghgCoE7X5rzTp511j2Cu/xBmAUBrdWyo9xn7S/SblKq/r5HLmvwV4J9A+58fmEAzpUL6/gjuf50Q4GIRcDsQwT6EAQDgy83jPv3r3xrDWP5ckua4DJfHnXDYAJxalgQFYNe9jXXM9vnhPPDkT2ae1CIIYuv/becX9n4mHmNB8/iBve3dAoA/l17pOf2MTseuagASILim2KR7+w/6SAGI7kMEoBJ3GADw77llyWhEH23fuGHmfeN9Z4BPOcGJer8ABns/I1+K1E//dXfiHyuXgHuo6mHcjab+en3ztwZQmiVaKV/j0bv9/NXw137kV5r70qFT0cD3RzQF/NNURz8fdQDUBwBD9zEDCIym5pRYFIU50cOuifJWT/7ZkSFVra9phzx9XiAA8KNtK39jZvwbpQTuteN8fJU56CD/M79iwlcuFkDVB/ef+sB/c/qrPY1dBAASMF7iMjwzxHnObd2GA9z27qEp/ceyPyeCyGzDDZz4KgNgAm7yyY3RNnO3P2cJS2piuq/82Arf9LMy1Xnz+MWJXSIA5Iv2bejD7NqeanADkABgOO4CpzIObycE53mea4+XOkmxGZozZ8WnFkolzPbOjaet7mGsKZxgqmr9tcNv0iBjkR/96tRuiY+X8bEwdd9YFNvFgd/XegBwWp46b5v+qi75lod79NJm/uXGRjeidr9Nc+a7Dq03B/CH0w+VgHOIvkt+MmKxJ4jG5axYCCzNE+Cch4PIFxggwHl1vrey5tlU/Tpmt5MbuubdwPzH1v15BTAAqtl45ewb5GDLM8tlefLq1WCOv/FdGgjmuhDxDylAM5C4jfT+2Z2//zU18/vkYdBp8xQa2jyY5+6HH7Fx9p+jaO+yH5pHFCJg
HiXgFzvLDSDjBatH/9T4xQZuH0Hi8YdEomWtqA/PfqOBF0Q+jZ5ukF0zgC/IbS1poN7p9Ec3mPAm7JSaMve2szjRFgBg5s9FwOp4pfRqAHRaSZlP1+mzG/Hcprbo0SBvSofVh0YA+dSXQP9p/f5ZsqufQnCcgW6m+Xexln+9iiCnpbqnMWfUW5p72XJVLnid6pcfm92I7SH++YIBkNKoP/7EHEEhc2ABv/rHzAhnoPc/7wUMollumvtB68tOTWFOcAGoUPePVYGj21/nbFaGeh1M+XUPe4Waaw2qQMy/qaILlkvVkQYmfWba4y1ZGH5RiIOLjZXkA/2fn3DhtKJ0eAKcnyQ42Pj4PrKLAIDZEFzE0sORkEhu4Dr3Wz2+IXpwicCTyTPNOkP/l7bQQQ6pP9ZIl0ECZOZn1/7JzxLy1i9/7QNBih2WDkZgwj9yiWsh0uNPkd0jwM/f+cEPwn7XqzMY4YI4ePMdvJl6f7ZtLYuNcalFRMFVBqnnxsP4ZzihVKpeb76774Frk3/4xyGcNxS7OO7OTIGED5yEaHGqaf2XM7tr/40zuAY66HMARICWne13dT7Amet1IUIuBp0uthS25XIlwQDYV40XrvXdQAFefJwymciaS+lgALJPm1oqYJ27hn+c5wIbGF2E+9KtSfiNnHEkN1VBcJeHVZ4LxTyNcwLV4cO8y63VzwEXiI38nieUoloXR4nZ9/zA/lsvH778+r7GgSsru6Lx/t/6a8SkkE4S0eEp+FziauPoN3deW/9nZncMAPaZLLDdjQSGgCFABQCT5IZ6/681Xnvx4aAeIVNMcS1IHA9VTptSqCKJTtR/twHqduBZcPVSZk7m+4MFKNrXIuOU+U/eu4vmbyZdd+Aml2d5sdHjDvD7R9+Z4uMNU8l6joyBzYKPY1wHwJFimwMdCgqV609H/lvXil1AtvFnXxIFzxxFl64fziDIpE9Z9PMnyC7bP3kKZx9YAACPZTjA3AqAqw7G7eHeH1monuzbP6oCFpCLlgBxnrvW5cHxvH8f9YVUsZPQpSUIGtxfFoA//Pkvyaruf8dR4dTDxQIT3lyIbX1er+Z2QRtxJ6HqzlX+oKe79p3HzAI5HXp/PL+wcFgBX+5P/aq2/MSxV3gLmtFy/Bo/KMDfgWcoTTIVx4wO1r9puPpSwTFET763AQ41UTmSnQCAmecvF9wyP2TCgxDAfG74xeD4f5bous94oBNPmnu3JjBAgExKHdUfXZ8CNMi5l45TH8dK14Q/2ADKUP0TX7PHbyC7x/4x/pk5cjvSu+WpHjiDYwfInQDdPLVZjQYZAwJQB8DOAxyf6/XlX/pLHmf1NPr9NX78GfLtN0yoRDphQHW1BcCs/5Ue/Ib/6xsI2XUAeKsAz2cCVowCzJqcSund4Sk5jh17y3EMqHn8Q/5v7N9x3FC23Fw3g/H1D2CCfPtSCuafuTWXIf7bFYigAEUG9FenaylAe+fFni3MKgjEulDB/3UZ/DTgCs97GA3iDCRHaq+PAF53rnd4Aewf94XYyKcCAJMJrymv1LrJ5LjtfWi88MIL+1aT/6tD1OeZizPgrQHgCYD8icR50+mPN5ZCGX95xxjADLmrMLAvDQB0EAD6HGRy6Q+detXUAHBdZoVZIWGd4JDdSE+k9fSdNS14r/n947i4TIU13L0ZLCGA9Bhl+a8J+clu2j+o1TFnxXgLc+F3mFM+1xh/75z9Y2Me4wziVa2zjEszQXu5/E4I3Cii0dtrf7N/A0T5n6+cwTmicS3DW68+YH6JC+6QUVD/u3cfAS5+VrA+AIAv6IIv6FWD/ZaeBRwsd184vIABgJmFidMv+/aPn0xxrdNijOxbO/NH/j9vP+QHQkBsjRNX7AJY850zCRyA3rBnDQrZIIcaOw0AT9mnj17LqUF43+0KuAkG5q2WilwA1q2Vx6E67S0Y+3fxfCwCxH37xzSYUoBnqZAf/9+rHoB9IGs/fNxnCT4jCb20A5tpLtG8/BueJqeu2f47QT56uxSXPt4cU14LABbJZ0WApaBl5lXbkV13/weNZX9rhlxhgkHYwnTiBtg66hkLGHaBsSsSDQjwcHs1BJidnMUFXE+mOgH/4sTYiRVUH8YSDweap78mZ3dZ/REAlie9bcj3oy++GILIRbB/oSE+B6YmXYZVc6aBNB4CANSVABCieandWK356/sf4AvxvstCQvAXugXCn+V/gAQFqj/TgH8PTBJyHTjAZ+AL+wiAzqBbzbfrDE4lBsM4zxcWclyB0bXTcK0bCM3zaQgkGB9O8Snwf66iZpjXntnzKER/SoiWY9YusL75B0B/Us3++ou1ul/a5Bu+d4elnm08h0V/gADA9TsuVwXYP2BbN3SGpqC2qjXerppTCwv8MMfVCEr2KvoTLvUHe6rk+s1UAQJe9e6/+BoGBgd+gfJLlcSO5IxX/g/jL4Vbcf30n8lG9v88BUxFBT67cVMIsBYA2FpwZVANc79mgLG38nt+xWmuk1L6Ig4C0zxufWDVLRFnRVrPXC5YNB09+j45u+wZozFhKgR/uecvAH5KZY4jzVbhvv0nwP5N6dfufwAAlhe924xP+KNztod1ZoI8Bv82BvQU/DUgdRLj7tolBOjLL1IGlxpQ4DFjL6wsYpy5cwbx5P1vxySYv4gdhYtXA8P+wA8Co2Cpn9//O3IdP69cthhgEwFdo+KDTGAct8wDOVi4UFWYgJsyWtYLhK5M8twNRQEIEAEC/Hb5/TfM/b94r8a9H4nIHBcXyhkDMPafgPsD/Qf8a69u5Yv/+2fiItlxCvAGUt+u8rD6rSfxDWABlyEsG4Pc/xhSBBFQiNszbQHEYIQA/H0w6BiXSQACiqOYM16u//DPI2896KeUJyoB/yd4YZcAY+4lSEogl376O7KR+LdBvhV5ABYj3t8RAJh5/hFuEh9Ahew7GFrAseGx1g1y4GATbkjIgsc8D6wBZF7/8nEcHlazZHEBQcx0nT1ipH7ggUn7wa/xzA1o/RJzf7W4NPdvAQDUX+mmr+//Xft6AMDMkTuWP3k5biuci+8gQwxgfCyTIL7mBQP804iAFQLEKH8mGI3q9ekAEUDrIBt7jpw7d26g/TPmXy8ePerFsSulW4txn1pRrYFmTChciXr819fT/DEiBgToBwICe0NwRnJoJ9u2WkVuMsULRWkzhaLapwn/W6YK4DIQHXmh4AwQwNz/5MTkZAM+D9j7H3/mBj8HRy+B/kGwADDQFz/nCpfK+E+ujX+T5An+1s7nhoD8ghw9D+JRD2gNXAgagurUHOcq+0e3/8ee4q7k1Vp00z2NtuLJLpZBvsncUCaGA31zFOXfC58HKvUf//K+48DxlCzh/p0swfs33Dew9w/Rz88f3+hNPaEplg6J/TsCAFgShSswzuNJ9AGg4w71NLbJzEFapz5ytxiYB0MKYFdJtrKygCsH4ovLCOulk+S6OV9nLx0aTmU/8ehff48Pjdg/CxTDlUpZAMAjFyWoP6M/fvr6KP4XmARYFgR0kAm5R4387cYimD/AFou0BhURMaNmkDTOz8hA/b0SoiKQHkfZTucdF+coJa63YgzY+J/HbrvDugoHX0xLZbaqGxMIRECb2r9/D5mcvJ4IcJac/fymakAG2rfsj7UylS6FxvfxLleSDQOAJ3EUHsM8Hr7mS6fEuMZn7z784tCX/vbWd5/UTGQx9pDWanEmSwuAFv+EH/k+/f1v18l+TLzz3giehr6/+D6OdwO3N1f2R4MAr6kNtXqZVhe0f5waUqrz1WYgQ4AwBDIHsGBjOapxQxYeRsAuHRhyMq88+nvfz7mMHSM/6j8ulLPRL8qf+v79Dx7YYPZnL9nLcgQA/eIOAUADAKDAGKDXCvssOL4D17mDH8OilSsSV/bkBU/cPAUijCkDtACJ0tsl7qaaqz7FnYzhqy4QmzNnLpw8efL48eMPHWe4edbQBWTLXiaN/CYJwEXgw9E9CD/dT64PALQxC7gsnR/iE0989AM7yqY91ipl
UPd1kAgVM5QfETABDoCKDFqMyp8a8anbKUEZeObecfDvM/sBQj6c+fLg6393+5XThmEY/Rc2BuJFALpB0z2nRtz6uqHUMnnqf/yP//HUW29dAvWG68Wpj8jZMs8krDhfKGVVPWsAQJUqMXGDBQCapkXo4VN6HggGN3/ywtdfXwAV8DFr5HaqAou4ZRSgwj+IGvFvPvSbxTWj3wZZvPXFkTwNt8lFUXRdYHGiQj6QO67VVjR7umGZc0x+dl2lq6fSrrIGgDul+2/ZNFUOyK+xX0yfvGA+x//00EMAfknWlx/1XybWAPDpNUCDae7Zu/HXrxdOvcyoZm8//bedeQXAomgTAwA7s2TYin7MzjWamTgo8zpt+kFQunQeyCoWA+EE0ZaXKQH675tdDhYBaBYrlkOsg5ky8HRgJ8aXxJX543OKBQDQAPhCeZNa8jv5h+uk9x+0b78jDIfCAJMDwX0v+8+RAwfGcU4GbqxhgssOFu7p3C6TwGHQMilwmZ0hQMCApqYD102YzhO3Uh3MFLt2OYw1/3ggvzAMiKbAnn/8C/Jf4NOYbQwCo/3j42N//zsOfoawLUtQZvBzpcI8uX0sNIsUS9FXf7PFNq3TBBfkwgcDZXPJIpEmVxY6Va4QTk0mVQ4AFAAUKnroH6+t82O1L946qtEQL5B9H2Os4/aZjzfnhUMAYK8wVDo3LQKuxNu3f9J0T1cESFcngI1McQZhIKaJrIlz6/z6hXND+o/Vl7jN16cP/ZhsZvTPA+SJvLj86GYj5msAAO5HA5ju7zOKMbtz89Hxo1/9dkzqCOyfcc+LpqKmr63645/B6E+bXU6ptYD69JSfuWUhTHu5ZY+Z9AbJQvg7gP84Sl9g9OdHET3562tVPIz+Ey4bCW3qws2wz/GDOPS8RPsH5M9cfx4r1vAAkiy26Q9uwl8jP04yOjHF3Bh+V2Ru2KkwwHMHPbYO/tJsU0HzD/w0gvt/8me7Wfm0PgbYzyB0wbuSmQJ/k+c5LwuKT/YGAFSGOKkwbZBb92dOoT5PZdhKjObLlotTY/EtMR6M0IEDyXCGiJk6/f9n77//5DqOPFEU3SAsjWhGXtrPzO7sfXv37b27n3c/n/vML1lpzsk8po4/depUV1dbdAMgPGgAiBYkSIKghQgSHIHei0YSRYmkRFH/2ovIPGW60Q20qQY1w8oZ0QGorsiM+MY3IiMjFE6+ps89Tcjqlb/NZuPS61u2QRDmjRc2XuEaVGtVd0JmDkqgH4YFBciHE8Fckbxm/hEZDapy0akCIIOAuAFearmxhogiNT2jAQAG9B/Pvyd/GVL66Lr7Hs2Rzy6RdZfLXRMAMp+bm5/+RLOq0tkes70ko8qXjsC+TQnWwsV2K0BhMHGqvIFpTmgD08oGI8fmMk4ULa0k0/gPu1JwhvWfSVjSnyCifbfrFzv/uRoLY/WGurhTSH5djNYKVgf5uWjZ4Qy+VwEAyKWLkkXoATUAVDmQ+gJCgO9Mgpj6ham1ovyubYgTyO/96aaT5B9xAQy0Z8k4KKuN9g92LwuM/5ABgLsoHF0cjwBg9B8DPz3YsT7j2RHQ/DTVVQJLwisEQPwVO/a79b/7brp26VezQV59eytrww6QMdvCaxkw2VzYA00Ru0MRgfaoW7DhKfA/BAD0lnYrQirTy4D0AAAgUKVVs2BzSzg5KD4SQDx/rf84x/f+mzbW96+9bki8BgC8jFdReUf2O0KZxw8tPffCo7Gn4lZK98/U66CyDCI6xDQraoEiZ57mfmF/mlO4UPd4rEPH1pKb8pplHACcvt4sfP+x7VqFL+CKbr55673jz8jOoLrRcczNF2Z2Cw0B4P9VkmPlqutj38pQAyD8G2Yzo1Si/Xs9+68vLCzUZ/ZPU4iWIs2irKXzZjUlsHOdJykB/kok/09NkH/QdYJ8LW1RgqtiwsUyfaqMAWhFAQLU4YuD/l/PcwvrCwnDHaqKZJbXWEQpqL8ZAQzyw0+5+9ryXz529ytbKOOO2THpTDqFzsrm9vyyB4Bg/4s51ge3JLrr115TmX43rfGvTwAq64ctSMKZBYoZb80fgqX6H6BW2Dwz5w/KtG+13O+1C30vbMAorlEJ+Co+geJisC2sQQBwV6mXOT5zXbYA7o961R0g3gBqBpD7bOkyeY0MWYJ5MbPEAMD6q8NH/6ee2X0tbMcUxO4b8i7kvVvv0lGA7u+CRCDQM39cjP9V4ghlu7yOjfu1+eNO4Q2Qjua6ySyNA9VKwAyoB0bgBMtK6Y31VxsQ0qfvvq76f8c84IDkoRDJYmEz7NZA0fxNAKxVWVbJM9/UNGh2gGlR/J1MSGf5YyLAzL4ChMl91zP/J2fPP6te2NrRKLM7chwMZutOYO7yqjDLlYGbSTCAECeXavM3hmKOv9tZ3JT0agPQeWGWx1cdP0ZAGv09insJ8n9zYOXc99wBQo6fH66c10gyH+Dm7nfKmXL74xE1gKWeH8nYEckMKL8H/M8HwVqRTug4qWZAJgnsVW86+m/7wAQqFDB8ysFxg8h6KL582Xf/2+RaoR8+UvrixI1T9buw/Ccyo1wMEujozVWh4whXhPtn0PljBgj4f1Dl8+y4KqBjlfADLzvhjLHwQbMAq5IfXJ9+9I/X/vf/mJAb++5hIxcDe/wktj1u89Kcmzb/yv9jgGQma/RLOquMgAkJAANTp9tZFzYACKOqnr2yB/b9dg3yv0K+enerhWyTO6U75ZhWgO7yHiDOlOXkrito0oU/bJ/dinQysyt/pQSVKZjibkyWxj3x0fZdqamP3hlv36P7Hl95z988jpvy4mf+lfbcDQKAV97ymQ+KPYXJr4Hib6vWUjFOwaVAfZH94lOYXLZ6k2D7dwD91fvn6o2/B6Ah4tj8Vhz3zHx28eHfXPf7fkC+EGdvVHYMXMw//8jYPxbAT02h+7cLW3qeE0hR34+Di9Fu8VS78jsYAbAe/evP9TbNTaqlrw25MPelica/zHv4rxPkH3/dS272qBBMSpUY/UetzvUEISyAkjoDoui1ljJVE+ArfVWF/WAnFx9ew6Vn84alRvHKAgdccw5AsCRnITtA9F3pJfQ1jP9NtwDbsTT+VTcAFe6XZdXTo3/2nk4Yg/yV/lcbkGV7V5a/2azmoJ/8PBcPkt3kxgBAk8wZCoBFWk5rIGxxcgf+p4DQJrpfHxJg6Vb14dGgAqDoRvKyu7oIgDoAUX9iEmiZ2nf0L3jrce2yl/YsuVV+cgMd5K1k548mMUUr7e7AL+D9ibDSDL1/1bAQ4990sgsAOgLKVJf8V9C31P67G4DYr3fQo4fv09c+//AQMEeeoQowTjA0/7JCAGyghawmctPeHYDX7Wmg+V+XBfbMAPsoenp7UAGyN57BtP8aHz00b0B96Cu5wNkA7inOC3cqwKFfOvyfdIUMHCxUpUrbv5bfRHZ4BSJ6NQDeVcCnGzxQAwcKj19vSYmY8ODR+/T5r6zc75y++OAbsVD0V3N/uEEAQJrnP8YqSBTNGuwC4QCBzcFrl7Ry6VgNZ3fr3/EOzO8DgOlqZBTFYJ9+54DMUFcuouywB0dfRNW6zu0emD/ZE39yQ2/HTpAPbr1Nx3X4zM1NMVmNbxTrM92GbeYCoOhSJKR02gC8pQCQdNvbVHuAu+BhuzttGR/+Bjegsf0P/+jmD3v/mMqln+FdpTlWDPNwjLDO7UYpBkA6+PEGehp1td8zEQMzkQGt9zTgsd+Q7su466zP95y/MZ3R3+Q5Mnts6yNd2eq9BLAh2HMFe00n+V6rXm3nUofAAV4BVQA4CHflEuTLtPx+RtF7aGA8d/ax1W63G+SZY8deBnPhgtbp0Ctjrz0XwDwFE3bLhLfG/h2HD0KbvgKWaXW5F6VxzgcdoNZ4vUf6ptg3qTHYO0QQTz1wcN9hU7p0XewH8//ig2fP32CNB1373a073zuxc/zbPRAApLaQth/W8ejKKqJRGY5QNwhpOcYAsiXBv9mBrHrkYSIkqiOfgyD/rJlzN/HvgP83
SGM3jznF0K/L5/QNgCxSDAEi4EpdB+h1T7/b2yTrvnJj5pJIR35q376HzYyEuTXIP/vB+LefNWdvDNQ9L3A8IhztPIZ/Qff531TLFDXp9Ro1BKCjLQBvs0wGLOsmPJZYQdbNCVQsAHyBh/LrK6/tK+f9G8/keK2suF+vs+eH3gDl2pOBsC7HNzNSrN7z/pSbF5sY+AmsfJRCu8dUu0dRaX9f9/WQBZy2LkS30Bv+MOjFg4cPPzzgWa6jeh+Q2R+Mb/VYwBUCzIH3T2N3ubEfC92wDoPWjMdCxEKPkjc1oHZsEqCq39Onekjja81nA73ODh/uy9/+x/f9xv4f8Tj3EuPVPQPrPl/UNcAFnH7Rq4EbcHjK675vM3lRZEf4Z3EHHnxkPZF9m3wxdsOQv7n7VcEXRadTOAABejpCYNmFM8VNtxIQguHrh1y3TxdYBq5fM1VF0F38x3/KzPNGX7/11mEA/kc0gEr+9qry30tUDKwiFt50wh7YPtG+cQDQbD6vX4L5elCqQYAUUY/ryfFCmPffWPfLqsZR+rJH9aM9r6oQwyGTwIy6T33fPnny5E9OHtUq1VhzVd/4XT/4LvPj7dkd5BOPch/5HAatgOeYx8FEjq+fMOGViVHwgey/5+kiYTx6DQBMPf7SmZdegh0g65T/H8D+Gy/eT1Wf1enzxfstTBbjS0hwBnzgDrwX+WWV3qNvYMfOvPT444+fPPn4I9WHri+km71xaHf8VVB1sPBczs9PYUdEl1Nh896dhi5+EHzJhXfWLQDC9JdJcZWlCfxplwjtBelB/sfWIH+D3AyK5lginKb+l98MX/+3XZMEzb1cAQDXJDfgCcs7JtuD5astXfcc62IJ3TtWP2bJu5cgerRUbEACgPHiMx9+eE6vnj411tbNATtKnhuTX5LzWxv8NclnH1+Li8yFYfbSr44evePc7R+Nf3T7lXNH74B/efro0Wee+VAjW/fyix87d/Mzzzxz9Cj+8n13wK/j0tJ/drZvTmuV/x9l3U1+Yvx+9tjTTz993+M+/JP/ydOwAccqALzzCsr44YcfPnMzyo7r6afvgH94+j5YT98B+/Vhf7B346l1w1/7wI0T9zj5RLdCEB3s9jflOiJJ2CIHVwZ8Ryt2xzxe08R2ycWfQYHs5NNHYZ9wB0D+p8267+mjPfm3X0/+OXJRJUwIf6bu8S8nbmRXYAM/h3o94fBFZIqpziUVrFUH5FarOwxBVznbZjZcUdiyGDtw4Pz5881m8/1BTwKq35hYu12S8+Oxv49sdQHABfLxJbLjmgeyagj2/vs7sF7+/Pkd58+/f+BamYrGXOPfn+33vvvxs+c+FdzMudj5wYFdOzUmzx4435zbfXxujR/SMOsfXdo3d+816g8cAG+Cbex6iBfCdmHcmqHA+hlv3nlirjnXNLo+B6s5d/78qkxqjfIfIhe9kBXZTAjU89g3W8F/t13H9PaaxA3X7xyx08PkkhImbJFoCpzdgWXr1pD2t3v2/LeV5F6nGE0yscv36Ytbf+CzZHzs+JvX5cG4LsxeuNAYXKuc8dWr+Y+r8HNrotdvvXr7pUsTx3siL5F+tnGhcZ3V/PeEeMazYxpsqgAX2Jt8hOXgUhOBWMjLq456XnkH1k5BzniJj+V2dSr4oS2Jf7ddz/hO400gIIDudOA6K82HMS8ao2p4lkYD59uxsfFuEu2n7Z8+ufGyTfCqvxT0r4/dgNu/WXKre44MocT8SfLvdF0PAYAjffrEpcsXzEXck31R/91KfJ31qZnjgXls0xIR/qJb/xRFIbtrfPbCVvzsHeSMon5Wr+NdYfzWN1vCmK4DAE82/49LJrzDWkfX6XU7ta5GAd01D+eHjI2Pj2Prk50HNh2wodHvfpU//vQNOe0L5CP70jcX2uR7ue4lF8eufx6fPfHE7dtI83uyJ03ylanrZzrxnetxyYAAwqBAtW7fkv2YJTcr7Aqjs8gPnGuS7d8BAOAssHfPmvlQeOmHsyGwkYWpipgM5qNqECg+EgTiP7bri107dSS4c3Yo6Zo/nL/08oN/h2joRgSMDfI0l+98b7R7eX6NPC+/IifIaA3syQWy61Lee9mDDcDzThcC8B4Mr4Gl/Ly5Y+g/eje5metHAurBdx55Z8vUf9v11YKQ9xtP/PLlV7lpeNZfweR8y73tttv23Hbbt9/eNnZ+V7NqeXbgxIF/GU5QuuPi5deb1dzAGxEET5yUcvv3VtvJCXsvuQ5uN1+B//tebUtz147zT/zy1Ver7iBmRgL6/z2wzp9/f1dzdtdWcI8zfnb//QefqZLlc09+RwDQr9G4cuelZ8dgTenpr635+R/9813/fNey3/yzZvNn7aEp5PFLV7qBwI1ZD5En0pgc+J4iwOw3l9O9pEFGa1kUqtdHz166dPrS2LOXTu/de/r06UufbulPndvL//RczwKbW5ZjWWPPyeZsf7rjuF4/+MEPiKH6sOAvO3+2NV9wxw22AfLED76vMQDI3RgXl0h7ZPXX0v++rsDasp+4Y+/JbWRi669K19F09sJDzYd27BiQ+dbf/eJ3723xxl+48UbwvY55yf+4fWTuq5jkQ1jo8dBDzTdhwT+9ueU/8UbMw9pA1+nZHbPa67/3H/OcD+z8Hiv5k7MjQ/8HWW82bsjzkG2jnR6tpWR3tAffpzUCgNEarREAjNZojdYIAEZrtEZrBACjNVqjNQKA0Rqt0RoBwGiN1miNAGC0Rmu0RgAwWqM1WiMAGK3RGq0RAIzWaI3WCABGa7RGawQAozVaozUCgNEardEaAcBojdZojQBgtEZrtEYAMFqjNVojABit0RqtEQCM1miN1ggARmu0RmsEAKM1WqM1AoDRGq3RGgHAaI3WaI0AYLRGa7RGADBaozVaIwAYrdEarREAjNZojdYIAEZrtEZrBACjNVqjNQKA0Rqt0RoBwGiN1miNAGC0Rmu0RgAwWqM1WiMAGK3RGq0RAIzWaI3WCABGa7RGawQAozVaozUCgNEarREAjLZgtEZrBACjNVqjNQKA0Rqt0RoBwGiN1miNAGC0Rmu0RgAwWqM1WiMAGK3RGq0RAIzWaI3WCABGa7RGawQAozVaozUCgNEardEaAcBojdZojQBgtEZrtEYAMFqjNVojABit0RqtEQCM1miN1ggARmu0RmsEAKM1WqM1AoDRGq3RGgHAaI3WaI0AYLRGa7RGADBa61nt5mgPRmsEAN9vEBhtwWh9LwCgMXvhwo5ZXBdmR54PVpM8vxfNvzHaiu/1+k/fAwB45c1Xlto8/PssIXPk8Qf+RHZ/jw77wEMPNZvNN9/EvzTbzfNPxF8f+v6qPpy/t52Qu7+/8p/0HvveMIDXr5y7cuX2Kx99BH/VaNBsHthNHsjoc+SV7439L+MAzean8S+Pbmt/fy3g7ez+77HzB/nZ/TdN/EcHgDZ54on/8kQuRc5zoderTzzxxOvaAs4wP3uO3Pv9OO8dZPzz8fNXnsD18RO3a7t/NRY/JnNPfm/DoJf4vpvu/d4iQJN8wuk/kYn/2ABAyBOdXOSiIyXvrjz3L935KfwSZ8p/9Ptx2g+Rz6empvbksqOBMD/9f126dIlzIQ5/f31gg+zlyT99r+X3ww3K/+8pBACDzzuiY7tS8IH16quvcu5Rfv9GQfDflf9/aFzKwrYLKXNAQOBD8FfchSx/8PtsAT8pv98I8Fst/x/+QwPA8cZ/AVWXhbRbrpRC6z4sBv/zF3np8fr3AAH+Gxmzwf5d17WBA6Dnz/mi3gYlyn/73t7qNsi/Ufrc98ABXEP+8J82cvr/njTmArkdXL+wi6LluLIjcqP7jDHOFjn1Wf23ZPt/8JM+f/ulXBauE7UAARACRMcAYc54nPz1e3sdiBZQPvr9vQtA+eu/3333f2gAIE1yRQie27ZsBU6hEQD9P1/UPpByChbwH3q1yS5bcCGlHQVOa6ooOnwxr+KhnMUs+fH1/vx/4JV49FHyPS4O8Wj44Prl//fFGQ+QzwSQ
f7flOpMRcGBwfou9XEDGWVJ+QuauiyL/jg1h9sC4FHnhFnZgBY5rFxIsX1bBUC5K+vB1zP8/rIE07z7q1cvnvrfm37z7GVb31p8JHxoAtJvL1pu4jh8//uYwPeCBDwRyXtcBBAjcArOBiyYNAP+Q+QmlH19Hx5vk2OmtgKaHmg8tWf2NGC4Hel3GwIFcFxEgahWIAKLiAIpTSj85sFoU8DMyN3v3lsUI/fPvy39j2eGET2fKVdJAzdktjY0uPNQX/GoFAJc09+bxLd6OP5BtjNbVo+vNg2wAAIx5w/9mq7Vz5y92/m51p/ov1T4cb8B66m5YTzUax+EDLmzAA85+LVHfp1pTbhC4EkkABADMxACK0uTH57e3r6knZwXfe35uExwApQdZms0dlfSwfneN399XhePHG9thA5566qntsAMbspAPyFfg8PMp8P6OpcMAeQrvQzElqpQqE/rZKjYOFnK5yB7bPAc4Xp3/jv7x/+IXK57/7EM7duzo2cKbeP536/UUaMAGN2C1tZ1s89k0/fW2lcJgrJCYHRrUzBqc60q/c/Z319UYE6c39PFX0h8fNiRsY/4MO/j3u7ccAFZZn3/8xOA6U62bz1zDnNuVDq3dHE+Qr21UdrAAN7BahUaAKgbwwABo+eG1nNxsc6eUNDtz3UBhveuJz80a//x2/Nvtt98Oe4D/+3zumni2XvlnHxq3OzlEQRAAOBaGARoBRAc2hSmWePU32ve2V1Tbd/e4Mjv2/L07tsYFPXGmUgAQ/Xb9DzevBdDNGso3OOzV6/SfyAsrcJ8D449vpfs9O95Ve3Pwg+vjjz8j5NzHZ55oDuP8r7EmQH4q/7rOqvh1AwC40Duffev06dNvPTs2NvZnXGN6uanrtlourClchZR4VydycenOOy9deuut03sffPDwjx99Dtajv3/wjdNv3fnZSjTy+gjwhcS81xTofmCB/ndOdREgU1mSJfvOXwMBDpAxiJSToxu/MGqSR7Qsb5y+U4utpb/rn1F4B1fLiH/kiKzW5WdBfL0Bp99447CR/9HfHz78xulLZ1ei0dczGfJFkYtOBwhQCxEgAgQAQOx0AAkVK71EXVqZom9//1nBZ+jezT6baOy99Oyl6vjHqtO/Cxaef7X0BgA7Gxt7FtadRn7Ys8OHf/zcc2YDQP69p996a/3nv7r+k/sSb8H79bardLrdnrsssreGFWrsAKkuvXXpWaP9KPw/70G9b7WM+ncNAJaxAX7pkg/q+SWq/6MoPBz/g2/s3fvWsvP/2c82wwkmyE00nJG//M2TjS0FADI39wljec593+e5iGVhp64TWJZV6y745yAI5uf1fuCtNZatyFhg1l4vHxeErpf37PkW1p4947fOnt9ubPK9AwdeuU4i8FvJO5y7keNGgABT+j4caDF6wBKiAH5+Kc1tDrq85u5XGfU/2wQDmGu8zZjvM7x9FF35HScKujtg4ZoM9HIcVAizA3EsquIF/YfNBlTyt2ff3/5CN5tw7e82BwjIpW238NNxp10b8wCy0+HKp1Ql/M4Vc30N8hOV1NkZsrmkTPPQ4yh57/jhm4D8UTC55PwntQLMowJMgfCFNoRcn78WXstvNGDPnsuXL3+983zjGyP+gR0bBwBV92j9kavugtt77DikQ/L2r5x/K/eNJhv1d119+rUB+Se19E7LHD5YAJ5+1wKM7oAKcX75shH/9vcONCdeMFmuV+Y2Kv+vKJ0W7ks/ndtaAID1sFdSrQQsU0qrstmHANQApQerPKLRD7TS1O13q3Z0/S6YDWyH1BVtsNLUTdMU9ineueusftf03i9mr0kbXZHDn3bm511nct6dwkQYOEDBFC8BA9jl5kDA9yZ5Qpw71OzDx1dAH85tLhL+LaU080F85XlKWzIqAuwAnDpC4eT8begFjlQ+QOoNyBGjsJgRf7dZWn50nLgDth3v2nX2nd+g/NdMWTX/5x4gAMA3AgtRJ8BkKGyAlDlmAXmZiTuPryBfkzwhqfpqdrOPphrkcUUTDw24AjKEH1SAFigA2oEV/A3EP/LHQQUwBmOsBn935RbswSWr82/vfGhDBvA0AABV9b9f/ZU9jy7Qg8MpEpkjzzCaUJQc1T9jKBIIAuqvQRD0X4tvOKCWPzerMgWBJ19ILX1R2QBKH//ii+cf0SCwoZfuBgCYK79el3JvBACa5FMW1sPSAxcYC+7ronStAsCDAPt65t9blcZ3hJxqRUEE0Jga3XfMQgRANxK59g/Gr5xDG2ifWDXf/MGfp4SYwh8VOPMBuJkpeUoCEVgEA1CCZvnl8+3Z/pcdl2rJl78sLi5/Ubde+S+y+ky9VD7YMqg2Apo256kpwADYADB/OP+pwu7SwGp1pK2ldDQnMK4TFwYOsBXBZOSk8fjHHyJQNa8VBLj6g0DfgHVYsOEQBeAbCZA/iT34WneukOXc3jgn+CdDsYAzDKLtpDp+dORGp1F8PJS/afH/OKgAYAYdwEH82k7kaF6UIvTDv+l/RXUAiZxUjn/0mT7+DRjA0USF1A9/chV6Nh6k9dI/M6QbkDnyOMvCekIVbABWouRGfjz8+Z74ffk7lQGAJhQuqD9orcZ7NAATNjopLtwKe3z8s3PXPv5rAIBHZzzX3rXlAEDuJZ9kYRKGoAVKAHbh6WoD6IVAywCgcnig4o4tfC+BP1lfgP+FIXBWJmRqzMLVRDpy7xp7vRu9tZdFc20CyPAFRP7SRWPTwQYiQGdqSnKW08wGTtK5vONfZ3su/weyPEn+e99+fHZ2bnP51wnytheW8P21/GkRCy2e2YC//Q23AOx/6ohtivbNEp00sizHzjNan56e3g//m16ohxTsKAb5IZoHDQBpJp107CvjCdrkyRVTp18AgKC/tQzhBASwcfuRASQyA58kXycnVgCO1z8mF4ZgARMQTKgSzj9MPB/cWCz60rvubUb8P/5x2enDiYHq24JVxz8zM7Ng5M/h/CctsP5Uw0NrbOx2I/5P1wkANAtpTumhqwC7yVU2vCxgg9wElCKpo/wstosB/APxb+smgXpesNMxf3cDPH8OgdjCzLReM1p+YQMsWAiEEZpB+uevnqm0fZ0AoAAAnBsBALAFDyd1ChsAR1n6acs2HhBVwAi/BACKSvzJVq51fwZtv7twL2bAnXA7wqR2C3fBqjk///lYT2/J8n/ahRUwU+5Uaz5A/ceQA8tjGRNUuQyAubNnB6lCyfbcB5ckIwOB5dl3Nn0V1iC/BexKUH7wOTY4LtQAQwG6SSBciPJdDuBaVuqX9cr0p0H/Z8wO4D/ApxQOOvTIpBPSy91ihQtXRUO/Q/ldTRmqkFPfBUy5XOVlUiA3FXveX+Haq0GGdPnRJC/+OElomID8iRc7rkQ6O9XH/yPLGYA+f0d49Znl549IsIDnn06CJOAbNSv8+Rfd79xYuwHc5wEAxB696o/MHj/DHh/ixc928uJvE0oTkD9MlMTdL4oj+sS7KVBtBEvoX+/89eEvLFQgqP+9XrLYBTjXx4+MYM8xI8Q6yhcAABidoY797YkbcA3YJHc/mlDw4uAG6iFzHc3h+tpvL1upYwUxHTz80KyuGqAVUO5qG2i5kdkM++smCPPB7M42ae6c/QX51/dmx/+8a+dt+EO0v5lHJ1glHaacjIvXlJMzAAC555WuzR8nnxR3LjWHzVPBZnPbcyE6AVSChKXwXYu+CQyuFL+qbTtWJMIZEH+muxYG9wE2AKyAgRHUsL4HHAF84ufNu5vgBBoP9a+J2uTELNmpPxgVpZt2BBJUTLVYxpMy5Zid6Vw+Tg7svOpbD6tpygQhfwXyBuoPKFinEjy7PSj7VH/ZRhecwFag/AsLM/WrFoq/gOefu5g/jdwUw4TW2M5HvgGjbazRcCeaP2Eq9OzMW+lXjw+1Agrz1c+VHspfJgABqIBT+v+XnL02BJ3uSPH8kwVt9wv1FRY6ARVHNa33Wn537MQj+HMazTUDoE/r1EmtW29UHcA9HsXTS8AOuBNU
4QyueWdwoVOvWaK+fxqEX+iZPrjPJOkhQIUFqAPdRDr8PWi1xrUv0Lo8PubaA5urMw6TxgVCDD1VKIiClWMuxeSe812jX06kGkOqvzj8aw9NoERXwBxwXm6r5egocHDpHQCiwuvT9XDp6Q9ioPmHhcRPLZ1GBjJoBanIT58b1/Lv6MX/d/1Qy6+3O+gjAOyHEiwpXeFnmGp79TxE0ifIFi20pkcpyA+OEMRXbg3PH3OgQXcH5nFpVWi5Qc1RoOFLjr8rfTgAAj35A50ascWxo1eAtjTX5JLOMj8LvZSxc2TLl5Yfzh94EFU0UakVuKCDt/3tb/ODGgDS67vBoBbxOm7AzDLkA6nDwf8CdEr7Pk0EIVx85pn2WhW2sW0vD+seAAC5MQDQIN/8G1XoBMEEQmobq71qTQKkR7U0ma5rvqzdRmIOXssP/wXCScMl0J2WzA7610mwF+74+H/+HZn9AZg/5s4MxpoL15YBAOAAeOHUydJFpVpYHnwKEODV8Ve6tt9ub4kOHP8tzShKT70kiUFrJ63B29AukAVwpildSMqkrr3mEuYDMaDZACM//N0TjvmjmBNwJWePj/9wonux19z5n+8KUKs0tPauHvEqYEoqqRLakjzjuRSdX46Pb3Hp/9v3ZKxEBABDEFYtWFkB4OvWrDxB8esl/E59zImxfaMRZTkAgqGn/WAN/1zkuLH/8Lk1UbbthDABDKDFOLshbyK3k233KEZLqmBRHmA2apkCmPtQp1Wz4qQOZKlOlZcMon5d6z/sQKjFTzSd1vqP0RCQvDR+8OSVNVLWbYyHoRfZzufreeuyuUrAbTTz0Al4ygMEWGVFrZrAg4ZAJ6P0Vzfd9Cu9boKFHhFMAHcQTSDR1kSZbfV20FjCnrFvwcL1K/hiqldxgQ7XXD9bwXxrXgpbZcrBW/FTp+QfO51n/9uW6v+9KD/LNACA/DxaavzdhfafJ+VrilIf9CW5CTfgJrO00FRlmfJKDYgh5taogQDNBiNHCj/+813jOjHcJjuB7OB1m84XBj0AwOzJIhegjm4RM66Tkrb95/HNXXdcb+2+z+OKevr8eLTK8QcOuP8E3GTiMfgrSH8fLrMFWn4NIV0IBPkrCNDiB5HN3ji7pqjsQSG8uop88fJQUp1rMJ3dP/FyhgAAB7jo6CuZq8QHcmYFKnlNqcTjPi1R6l91NaDrAjwPN6ByAQMQCBDgCu/B59eA5M0mEX4SMstu+espe962SRC8T2VlCQaQMbYKAlgO0N8EogXqq99vW/rzDv1m27ZfAy+iXuYzcJDamGD1IaBLA9D5291is5Z2gsg5gyoTjheCspBZthjYNs87pzpyKu8c2Hon8HTme9oHcNEJVpbfqonXssXsNWDo3skXH1kSmT724rb7w5k6mBCAgz7/pISo0huAAMexWSZScOcHTjTHbtPVJa0gMN5lsld8FLS4BCVjblownle3MsX4VnKABiIgZxTUPwPQCVY5f8tZvGURTJ8xdXjbskv6v7+47dcLM4gBGcqPYaEOKeRkT/7JKPWPHZq9fg6PSc+b8S0e3yAA0ObjCQg7M6UWuQxq1sryB7cokJ0CQfn9theX7uBvXvw9xRtV6jFG6/r8l0Fgy0kFPXiIXL929aBNvbqo2emx9TCgbZu0AEy9ogdUmZDRKgrg19GveWrfXh2qTFSrqtlskqfv/zW4PSZABUrPOBSlY8EuvQU3gilGk2Z0Al1y1F1dAJifly5nWSdw7UWIADryiOzs+foXW/vwFzb6vgcYVoMwLt1VLKDW6nT4IiDEA2/oHTcbsG1bJX/7BfKXe0DvWe6jCpSGBinR3U0AP6dQXjyOuZ2dO/83N0IEiLqEu9qkyUkI/j2ViJZjZ52O6EgIlqakHD+xhTvwhwbZftBnoN5M8WJ+NQroYomG4hnT1bj9899Wnf+vfg3hITUQWJaaBNKs6wKACjuRzU/fTeauDQGP5Ay8TGwJecMA4A9glM/kFQIcuc1aRf6pU7fwTOV83+kB+VH4baas4Ff3/BqEVj6ef9l1ATLoyp8CCzi4beJ6CPAI45TV7VoqsxsHAPj1nwb6QnELZLDyDkhMFScle+B3q3/Mbx+F3yCETxNPAwB8XO70IAQDKcnlQH416LrAXvVV0JLu4qIqAqfITiED/mPRkWPkxNarwU8UlkNy/rdVFGASAvlbFM+/vEYh2sOPgs5zkB9DRcODWE8FItdpCYCE8R8eIA+R8R/pFKCRvB8rTQL8KVrazqRU+upZJ0s6xa1b3fzgKFMZXwQO3FotBnAl2r8SY6tv4XPPYW2h8MuQdpfvdv98y4VYeO/Ra4bC9144JqgfhrYl7ZdvYF+kn5E7AP1QYW9xJ1eW39H4l/Mvr3EQv32upJmfAwtGBwAKUFKWds8WOJ/0f38fmbuGWBONfT71aQjxFvtkPbRv068BJ8jRvyICAMcTrrOS/BnzkNecObEqi5uYIB/85R7gALHkVBPqLGNZ3wKA39q2hCCjigEw/60zLuj5TPHppCWn7MXFRdcKctXBS+gj8H97viY7tloF7iU/0RWhi7fcFqykAkGH3/JaSdXLs8251TfxxB33IAIKnui0kEZBv6cCTpra3PPTPWPkVjLuuLpawgn6SQdrsiaZgL1rRbVcSVtWAFAABm4tAOwmT2sABB/ozlsryn8KHyrT+M+k2V71Vq39+4RiYSUzCADyez0SBAho23H+4EvXUOw5sifzs5A6URofu5GN0e4F+Rk6rNducYOVOOB855ZbXgN4/+Wt976yuv63f0wp1hSyekhLkxXx8qgL7i1bCvbbazviL33l15VVc5IbdAswcHo/8RV84TJZIQoIrJzr0r+/X/ND7ibk0LYELCC2WakBAFi18u1uJt0KbCx1Ff0LMMMBapUTDCyHz3cWb+HzVsCUBPI7hdUpcurrA1udCCCHyEnUcJbdcuRIcHUAJBdvUQDrx3ZeSy2fAkvaRxEBbD/sAoBS3VQAQIBdSN8Tzl2kvfOHGgBwEya7EDBpBSrGlwCRZRn5gS85Lv59q8WfAAvgWYZpEHlkhQhQnkIDSMSfyYFVoQg9wGP3lH4MLsArMQuE8ptUkEkCpXEssjtWRYAm+dhnIkwY4CK7oQCA8mMUAGtx6mr5rcnOLVy9Rstf3nqtwOQQ2fXOn0D/fSGpuRjAxHJWyW/VgjQW/OBPVpW/QU76LC9DUaul9btvLACQQxPvqFzfZlEua9aSmxCIyDlnZX1hH7lODw7Ake2UilikMQYUCAAAAQiClvlMtyMl47ZjSmAiDQC9J2iB1SkcvrjYCSxXqaLlHgEA0JmwN7e+/1eTfJpjKp/xzh+X3QIG81MQl5RJ/eCt1+FlDfLBI2DAgkkb4yBNg1g2kApBQEMS5Izf1a2vCCarHAgAAGe28iiQJsdbLPC2xHXm5x0AgLHZ2a0GwKMy11+Yn9Kp8CX4795yavG11xI+Rh66DjE9cDD0Yu6nHOiSkV9pEmBgPrKBHqyOANsfpC0gmjwKbHpjG6M+ee8HXPoaAW754/I8CJz/LacQ/47dCtHCdeTfntDcZ6mvr4YNBPKoQoBaIIVggAATq92BUNsLE/CYot64wQAALPBh7uOXpopX6TnjtQNLv1XP6nW6hqgEQuSnEyZZ4TDKIAIw/5/quxXtBopTssOkuQSfx7JpjAO6cVJnfgoAwAYqrDi+lZ/C9wIAAONfr5IGG55dzJFPYqbw63LuDpZATAZT7ikAgCSh169Ew57uT4cqVsz1E0MAEAR7yUCQP07jTDrdiiv98KabBS2UHYPOuFHNVjk6fxvzJIFbFOmWJ0Ia5KWC6e+7KEHoyd4GAP7/rXPqFuD/Kl5LQvV5Gvq5SlNzr2KcQFrhPyBgLsQZsuJDwebcJ2FsA3mOHSumJ24oAJB/aex+VWIUmC2eOmItLYeB6P3ULdlrpTpx3bgc9eNXdeZT2wZD8ioOiHdrln70VUt9zm9eORGy/fjbYRzXE8+xal599kYDwGzj
owcknDIigB04TnVHjWVwOY7xofXwwQ/WZknnEhpTFglEALOUCHpexcnzTpYb9Q8iTQMqDmBJN8Af1Zq0pDoVVC+EdAn2HrJzizVgtnHlmMBU+OLiolxSBvg3eYTzW2iSHP6guUb5k9gL09ggAAZCRgWqdHoeS5a7pgyopWOh6iLUVSLNFOVOVBOZxBShawDAtos9X8/+v7ZUfgBAKfXXXeT9MjiAv0l36sipU8CAy3y83VzD57yu6kDkBXiArIcAgIBdOBEsXrGyYYK87mUOuk3XsXx2640FAPIKuTmF888WFzkw0EmD/ZMo/7yc0hkQ2lnTd7qXPF33/LpwVKnMMiRII4BViyDK+eq+FZBkgjxCfScJQxFFUUjfu9EAACe3VwiwVfoaFY7brwkObC4XOQvr9LG1hWUT5ApEiyWNbFrZP9Bg7vYswNKtQJyo/xOqRBioO2z1qal5y+rcciQI5mHzp6q3mOPkp+0VaPuVPxPy02FZwGnBcTgBqMB8H/7mA/gKizwrE/qbtcr/GQ1zNWOn1JiAVoG4x6onY18KPwUSUPWecfUW1CxgPXgblQIFZxABoBlijhBbBcTy860tBwJa+u4DLiL2LYu3TAUD1dDzR450MAKg3toyEU3yOqt7cT2zxAACAAno3njaLMfK6P/H8vNsH/aiPIEIEgGA32gAaB7f9WrKTHN6d3KgEBjPHwGQsvH3mmuzxmdCyuss4LRCAAUeIO0iIDg33z+6Qkzb/j2bxPQhaENaVyduOACQueZBiM8x17vo9ivVW45Eu1D15C/NNbbgOkQ+8kJBkyjVN4saASDw78eVLoePdHs0eN5kAi3XcjDxPQkh8OKiY2FB+mSr6kkix89ffRdwntxZHPxmWJNk5g58WfAcW5MuuoPPIPQcQ4gA1OtrzEs1yY6fhBwQwOkjAMvQCXTvVPwiZmmrdx/a0s1oRObGsFHScYEL5FP6qTD8iUnHxj5Enw29A+KydZy8EeeMAwHI5Lyp0NLLlfIWfiqjCR8/cGFt4p8/F9K47llSn38VBsluVFGLOLv8GVlaGHeAnPiSOjZepbeklfrihrc+b5LTcWxaMxfmDUS1cHQL1grmO9d4G3WInAsTXlcQyHQ5AMhv92Iqhyn+ISH/aelPP7HPiyAASHiQWn74Ybt5wwGgQajgAuJAmqV2/8FOK5c+gwiA3rHmHnwN0v5LImjouEYDNADwYiCtiCZlow9sdRGgZjm1AFP+gL414AhAFvFJBuofMoBcyv+xnDc1yO3wMYeHNVG4QRhqAPiAzHYGyhUqAFA/ad+75k8iJ0PBpqWjKgTAHcidfslPnueZ3UcAfBQcK23/eWRDBIDPU13zUjhopQgAV7YaAMhce5/U3dmzvCrSxoXjm0D+10oqdq3RAED89k1eUadWMYAAWRx0nWANHA39+ywAeNf8m+TAsQQB06O2I4MsvnzjxwPNtR9Itay8Y97/VMXqHX3+ZfbEQ2t/h9m+KREgv93NgyACxL2yL0t4Pt1GJvos4E3y/sHQduth6GG3/LDcTW48ADTJ2yKGKAC+sXn+Wz2LBFBgfhKqJ8h6HqLelBS07rrmMiDTHehk/4bd4osaAYyOga+rOdKypPzjVFCDuLejI4Z5fJV1GzamLIqcy/z1pXcw7ebtQgm1b/e9w/EWzZ9e5LZAugMBuHkNq18sSgHfHRjgeprRNMgdNFXTsZMN0OC81YdAwXJW9O0/sqTnQgie8VYUW5FimAJt6XfSAADYreUKeWWLDaBB9tl6RMMiH4C/1lQH+7WWpbp9zUEIKvZNnj3ds4DBRID+X6qY92XXo2IXzfE3kjjywP65ZTu2535x46efNMixFBWN83y+NfAc+FQH5EcCtK6vdBO1F6iVelhfwHQQxOKoRwIkRQQYYF+73ghjBzt0iUhGPLxvfQ1vh9YWXKQi9rNM9XsAuK6dc+WzpNz37kRzPbt5U2YvlGlqQgBsusZz2b9hn+SLubKdqg1ry3Jyq1bII1iJa9WmOqfwdwZ/+9vf5qc6WBFnAycoxPiypH+eqcKje4c3TpK5cYwAINzeBkwV2gAoPfj8OuVnaViPHeZlVRDEfP1UvgoEwK1ksgcAYBGOrfPFVhDVpMfB+AM30BFACzunFFfIgRsAAGZquz/4Hl7mi7fwxbJk63yUdJMv97Og6HLADFucOLVuOtxVXB3sVRXePuYnsYVPklirlga+aL37nQAA7jS2/Ozb/5QrcVgLL9WXX0+s6yvdxOP9KjL6rxHAZ8LpIYBN/fvf/kVPyE8fTGyrBALAnLRwS3ryuwGAF/xCSJ4xVQx0ASkE1okndJ1Tayd2JTmbUUW1AxoAhAx6qcAg5x1VOOZRcODm4PmPHJkKTJbwFqmvjYEA/M3FXtkd0MzcLm5v/4+BtD15NubSBW5+dFgq8ALDicVAgxEACrMJ2K8Yvjz11is/WIA/Q+OWryoHgI1H3arAAv4qfa7iCgBqbua4mC4Rk1YAAZKSLew8he2FAoxGbDcYvwEAcFAWuucnWwIA2JwkK9UbH6xrEMtEsy68/X6roH0SzEWre8EGEnPPH9Mdoq7sEawuLYaVA7YVTaYqHXv/xo8/QwbgFkUHEGCwIwoYhOKLlD28Tj+zG5z8tJ929V+3EAYEqG7XAQEYPdjWCNAkdzKwfzoThjR24sgvDx9aX7w3LAC4W/lC5szPZDrQ5jVHAAjpX5vr6sc68ebjVNXrLAbF1t23EQA6Rfe1lWUFYGlY7WO8TGRNHZmqylBbnVta3ddBf4MQFBBAyvxUMSV3DFCAJtmD6UHQrjuGpgMsjgv4Wr5wTRtA3Q9U4Jcvvd82n1pXQNF4naqyngnHV6zXQjqu8gDg5wP4XC/WddFp7DstfI4EkU8EusEyF4ICfIOsGyXhFHH3RgDAA9gcFecTuV0G5E7ZXQB4mxxa1/k3flKq6cRPbU/1KJCRv+IAjJVs7D3yrhCC1m1L35qJKJqc9NkNkHYl+X1skI4zAFx3QP95lnFWqk9+tnt98p+ktB5y28XjN+IjAgRRjwN4yb4mxD+N2TuzMtX2n2QpcG7q/XV9ez00ADjkZUIKP2cVAGCHvCLmmQaAh9f3pWbJF8cSOk0B9ZWxf914tfc+LIBIf3FRIQsGt2NZRyr7B+U4ckoaooAI4BoEwKeBrrx9gBg2yWWcIJCU7LNhqcBTigk7Bg+gAcDcPwAg4Ncv4VDW15B6jlz0vIXQ547fdQDYg94xkmEBhMg0ArSkJywHS9F5YUWtmi0ygfd/wIB0Jw7svdsB0bc+B/CAz/w4X2oAWn6uEu90u7G+89+1j9L9ynelZ4JAPURAOtWFuGWlzEvY2EcAOEniWlg8nvmOm1q2J8e+A/sHhXqL5zEAgByQH2c3K5xY651e3/nPkndVSac9304VW+IBTI1BYNmUhvtQnz/1PKfmgf2HVKS25VN68r9OfCcAcJwqAAAufA0Auh0iju5E/Q3pg+ukQAfIGAuTaab0DvjdZvKmLNbM3MCyAzDrrFOzpv7oavsHvXd1BsCqhjO4fzsicWBOR8LvlJ83n+yfl5RU0Xrifzw0E1Aqt3HyBwJAtxmklp8n9MfrROXZC+MPgAbAR7q94+cCX1pYulsYIoBSVDrSi2sRxzyZjALbcjjP3AAcRQ1VxTFTOWTnyo0BAA76DwaQ9vRf5osaAOh6xzDMkb2eqs8w5Qiv8oCoAYVTZQIB2VgZMtjfUEU1X9t/6sgWMCb7OwEAWBCk2TIeAADQgnwRGQDKvz4HMEHO7qPJdObBAbO+B5CRFegnsJGVlkl4cNf4RY9ZNTVtWtPGQUrpn8hT5DsBgCb1hIx5nCMAdJuh5hxPL7z/kXW24Ws2371My3qdh26seA8AiqnKt+PK1WtKLspaxf+t2rxrgcefqvUDBXfe/SMiAAKAK0VfC9tkHJzT/0r46W/mhgYAHgfEk3Hs9hsB5xUArJMBoQVcomW4wOux7XWHbwAFKJADBtg62gmw+w/PbLR/
fDjpWNK18BouMACApbN4FYFDaT66AQDwpZ9pABBpjwEWEAFkAAD0nvWmWpvH3z1GvWmqlGOSIIYBxbbhwNhA3mUQI/IkrwXYkof5dlDYge3xPe/OficT0L9hvtAMIHV7BBgiYJbxLLl/3anmJjkNQUDdowMUEDyAHWnnBx4gspMwfIB5omapaewqBGjoWoqGRxt/+G4A4DyloP15LAAAuvYfc13Pn9yzgQ14loe0Tr3S8bshQAfCauwaPGlabc6L10qIe4OpP079DZMj8zKYP9U5NT/Yiiho/RER4BQAgCPlnYO+IZcsWXy1MbSE8ZsIANggP3b7rcC5DgES+vZ6AYAc2AEUaIayespVdf6VBUxWo0SCPFlQ+PobexEAO3alFS8uIgFwzKV5gNMZMBCVK0TFzeEDgAIAiG0AAEyBGhJUAcD9zfWf/52KAgVKcteIrxlALEH+YDJwWq3UTdnMTJbWXI/iPZFttWI34lRc2nKwWyUEZEyAAyi4XQGgbQAwAwb0p+3rvmuaO78vpAs0Ya4aAIDYDnS3VEQAmUzXWasW0WlsLMhiYVuiDMN1f/FhAcD7GgBEIaR2On0A8AEA1q0ApHkhVmG5kCW+y6p5Yh09e0hPAsFuq4G7aNdqzpEjejzI5PwpN+icukUOvpEPrHlsDIBzGdxAyl8+dKAbBDRnX5dZ9uoQDaGpqA8AAKfu9ocBcO28y3va65efXPLq4QyjNGWVBSAHBC9nVfbvCBrXaimYmM/toBZIywZjw6cI85MaABxMgQACyLH2Va9DHlpaSzY0AJB2bBiABoAYCeBGGAAe0FtJAj4+tEVmJknq6VMFIECkUxuuLUKm02FMl4o6wp60KeeN78T/E3JIKUR/O9cjn4qiy4AQAO7fyGXz7jJM6l4Yx4r1IVCmenyMrjLN6vj2N5wx43lEbNlg/y82visAmPWoAAOwY9vthQDChw3wN8IAwADGYuwiwhM7NrcAevwKkFo9eBF8Oxb8WO6RKWwLaoHz/2MgT8F/s4KBboLAD6YwDyilja9pPyUf9D7+dcH2DlMB3lelDwAI9uZUIaAsNABwAIANKACQQOwYKepcqgoA9ARC9PDYK9NWzKkF+ASJ5/hgTk46nCs1P1m9ENY9ko7IXGJLkOUAcC/5cPgMwOMQAqfS7QMAXguz3NsIAECYxuphnSogwV34MxMYg0ldailo5tSsmOoEYWq5PJ50KWUXCfmuAMDTACB6ARACgAbADQFAc/bBOiCgF6Z+NsiB3MCYPy9ZVLNy3Uw79HyRBw5N6vec/84YwK4KACQCgN0HAMZZuDEDGMtgB6hPbV6N1MS8ujvVsoDjBnJRBDVnamreZAXmT8lA3tK5RS4ZUlzTcbAGABlADPDLHT+70P30d+XpbXPNYQJAwjQAFM7gLeiGAWCC7FIz4Yznz9i8nwSQNkRBjhO1fC/GpzHKFAjUasIJFjl/DV/jGvvXXRJdHMdXjC1/DrmDfJT/eKhRwAAAtLo5AJ0DzZiAEGAj5//BXroQQhTMU9bNAiEAFKkV2Y6tSnB/rq/QOQjHsjMR4CPa7M3vCgAaystBYgMAlf1rAMg3BgAT5HmkgJTioAPm9wBAOnj+RZnA+be8Gd1J2IMdciyalM9tW/+pDg8ASg0Atu10MRAAINswAFxo7oqxfTqnvs1xvKoZPzjlTgHwtzh3apN2tw1n0Dp1KphaPHXqlqsas/5NXwXCn5wPjsjOE+R4L2fx7sRQTWAHAoBYEQA2RgGb71/EZvE8LO1eCIAesADJY4R/LBKA/yqxRA44ML5G5EG/WAhvQd0jHSGK5QxgjnwW82S46k++ZAgAhVs4ae8SAAHAF563b2P1lg/j3ABW2rHPuwAACCjdWpQnIH+Uqwz+c5xaVqz8yVZJmTpz4DuKAMghDwAgjlOZ9hAA5VcIAH/aiPwT5x8G8Rf8UMQ6COpBIDg+FvLJWuSbRvIJZX7mWl6dJifXnWsaYg7AMIC0CwDIgQEAFALAhgzgxPvjmgJw6saIANX8USx+KyD6R0rvWlXXoVv4vLvI4a9XNWZGKziFf9IJpiQXSyYnPzncECDUAJAOAEDMNwEAsB6thwvUnxaxuQdEAJA4UZbhFBahFPaQs7FljC8swXKJ5aLdRlQ4KwgHpwMFWNYS6F/IFSGy5I1GY5gA8ACjyABcuwcAyAAUAAClGwIA7I1QTxY85rndofIIABBgS4+mIH+mxx+A/BGEPm5EE6VuJv/1u2IAT3keJkHdIh0AQF9pBrBvo+cfAgVkoe33AAAR0I0TD0DfxhbSejAV85VtqRka/tvcBp5BDe0a0NNJQJxy3HOAFQBs0AD+n+RMWJYJU8LFAdQmCYj11Uxa2GlaVl1ogym+2AJOwG+Zuroxe+De5nYqAOjknYHBqReGav9khxeyGADAtfsAIDALnvONeQDss4OzMhiltrZ/PYW8sGVGc6tmK+B9eSxxkFSU+YHIeIzFwL1BIRAo4Xx63DZn6VOUuQ+xYjnJHt+Au7gmAPixgABggAHgLSgAwAYZwN3kJvRwXMWFn1cAgLUlDKOfVClNtltWLWVKyQgEUi9t+avHa9iRUr4E+e1WOuAAAQCEV+7b4PmfxAFCOfWlCYL0BtgAqLaFgyYTHE6alB5jaP/TNPynjX3xYcZAGgCi6iKkAoCcbdAA8IUJ9YDgZGlc5QCxuHIRzD/At//Vhd+8zXnLuYVz1QmCFQHgj/KIYQBSzm3ZO5EmhAAaANJlACA43aAHuJfcDxhPszCOqyA4LmIfO8Q4QnlZrN0fNgPiTqxA/swNBgFgfqpzSuSYN7nr/AAFaBPREoVY8N54pDFEADioAaBw3CUAoDYBAPCHfl2C/KDfvkkCYaEJE3ZQi4Ra7GAqMKpNSjAAMckTRdV3aP/kBcA6AABs4t8DgNwHliYU/dNG5b+nDOueT2U3CRJLOHg5ORm5rFTYhbdE/8/sGtuf1P+JfKcAcMgAgNtqRQACJhDSACDYRg2gfe85OFaKWM8NAZBcz18B9l+9/atZrSnOHecUPrua783JGQCA2/7m/tGdkrbuziKf3bIqsYaiGgBafQAoNgkAT058iCPIKWWyigBiP4ujWhDr8mgJWAsS2oq3hMJuLLbTR0BMArpggVJnDXb2ca9JPoXddEVCs2eG1zwXAMDHnsYAAJHbiwE4eEAuKDu4wbYLE/eFNAT5c+EbBgCm7gSOk/LFXLrz+ODJwfdnEAAlKknO3Uu+w4XVmAAArcip1N9G+REAvA0CAJk4Gpb1EDa26wCQ/eAtAIAett/AFijYMEnbf/3QxB++UwDIPLwGw/4UrptqDCh0EgS+9L4NP7r1PFV6itk6AyC0+dccHL7essw1n4v27/JbFhV356+2f+wMctsRcIZTaA/wGVvWMPbuzMvghNKWG/WiQA0A8YYBAFaCj0I8GueYA+bMyyPLcY052LrphyUhQhKvgRVkhduaH7gCnQx0+rMDQYN7eZAAPM8pxVGV2WPDBwDpOJHbxX98DMs2AwCEAADAN2UosciZ5+MMZmfq1KnOlHkY53L0/0GO01Q+XMLuTtxwAFAaAHCgabUDcZcB3L/h86cgv8c8oTMAPkTZUeBGTiym3NRNfXwCxlir5u+HUOEnjY39kKG9BmQKKCAAAHxFXLgFOcf/mG3cANrHqEqAAsgO73AzKMTSnz7ftf8jvNO1/8E5Gf3eAUEAAGC1XLQHIbeuW9QLEImKXKQ9ADQhAGhFvnH5Gy+W4AI9cAE8h+NnKc6JkrosvqVHkUaCiRan2Dq0wImBSzqSt2zkTHg3JXc3B1Kf2KKkXq+zc1sAANGAAWDbAgQAteG+7BP7cJgw9TADonBUjuUEkQ3hn2OKnUHDOIREfp0m9Gay9MXdja4IVggAMTar7eq/ZkA+AMBfN7rRDx0EqA5Z6efg7yn1IfgD9RJ2hEPnCx94sc8c8P9g/3/ZcPJiaAbAkAK7Efgo8043rQBAbcID3k0VLZXieOOtW4JY
znzLbQXd9D/od+Au9ux/hdmsltU6Mo8vqSeRAYitiwHRFRkAaLnGBAqQP/M3AwDkMXQB2OsKj9/Rg+Ox3LgwO2C5gkuHU/0Y0LbxRYRlDQKAjsOxPk8NfIP2pz6j9VI98Mjwqub6ABCZOh1EAF0JnceUbuKDkQGVFJuq4KQsC+dsyalud6QAtljJIEP7P7csATBObnBGoAKAyDIA4A4AwNGNaxW+iMloFsP5Y1Mk+PRYtPRzEIB32+Yssjzt/zesYkPrCJQZAABT0y2rYQeK3AcD2AQAtMkupKt6dG4R9IaAVuZvOVMdLq0pdcstYP+RmRS2wmSa+SPzpkW9zDvizq3KAlYAoAHQ6SoAAADfBAC0ydcsKRfKLPE8bmYEtWKwdNPwr+YAwtgRfw2ZINq/M2kNZEGwIzB2RsdXhJKdaQ7kAX2fJv6xv5OhJgF9zwCAZU4f5I8RAAQAwMYns/wdn8SU1POqASkBjogP+pNSOAA/BftXy94btok7dmXrJ8IsA4DYAAA2BdSNGLifZRz0/+QGla5NznpJfcbzwsw0B7cCic+e4JTxQVBq+7nlhPuBzd2x8bMcGgAwhjFwBQC4BanNfcb4ZkKAxq6XFKB7qaoKv2C+OwgDVKHoYBNm+X+DAeQtMyrQWhEAsFxQAwDG0WT2BgBABYAcNoAXm8gBNGZfKnFoesgjXeLs2LGdGgOwHAmRoQv+Hxgy+PjUjAkZ2IFJHC6PNoKv9PcO+MM5AICMfUOGmDPrAkAR9QwAASBnOOpqwwDQJq+rBNxbyBwtPpC4wq7cP7IfvPgpQrT/K8uEaZO8cF/ediMfBngKB9sZANAakGoGhABANiz/LhaGM/UwAf1Hgptig6kcDxv3V7DYiqf31xfCk5u40R0aACgAADQAfK1idkADgC83AwBknJd1KpwIw1scCz4fdMn/KX5LHswvUnwVXI0IWQUAbqsaZKItvLrlABBUGoAAiABg83IT8u/K6jM4dNXFjLeM8XWfi69BbAH0Ko5cpjwWF9LGYSFRNTC1CwBOEDiYieSCi9Nz/UdyDUzOzQ11fp4BgLwLACg+esAca3U2AQATtwqwf5Y6KQb9KZaX41WH5r98UTHXyepJQvlHV7vY3cxn992w5oAN8jI2ZRsAAKcCgBwAYMNXTxPk43J6mhZgTZEFkGfqQcxf4bPTyAP3P0PPbKaz5RABgKEBOJYVGQQwAMDlhkOA5hy5XUBggX3tdMJ/ytW9Li1sN32KczuwX1O8/F/cTAoMVgaA2vzfAvNeALtWvrpV04J7ADBZASDKD6eUbxwAmneT8YuKCjeNsd7NFnGMpXASIi2EFt+NYpzHp5id9ualBoNZADiKKSkWfQCA/AzplsnvILezN5rDnZ9pcgB5LqO+B9QMgMebAIBD5DOW+KkbYycUPetV6pbzthSYXhJOHIa0PpOv0HO3Qd6B3/EhuZEAgPoPABBUMyFSEwJJVW5Q/u2HyBU/zCSgXWoB48ux45rPsSwQx2byKA2naTJd37vOdiNbxwByNIA+ABQaAIoNMoBmQ4+el2DtdoABP3bZdCDAcAvZyfFG0OGlWkyS116zIzONbHJFAAg0a7Amtx4AwNemkaXjMyO/AYCNy3+H5+Wujb3AJvFdT7Vybf5pgCVwLPfCRFRTkvAF4JI9wDxAB4sGRH5z7xnEfyfvfDjcMuguAHANANVztRYAgNgEAKD8NyG4QVyJwY9psgYAkGLzXdhsx1V1SmcWZugTzasAoDlx9lWx92K7ecMAIBs2AID8v/K8uCWFbQH844AHgW2H8fCZB7TIn1moJ/un68/9QwDACwAAoGgIAKZpgYNNkX0wgA0wAHNsR99gscS7VTh/02oXiC7AP3j/vIgmC3B/Jdh/ppACRFUQsAIA6MyYNeme2koAOARk3ABALTAIaABApBsBAL0BTz9Hsc2icMD9FXHcNX+8Ec9TyxHYboYliVd6hgFoCrCkFgIAwNaNiTkAQGOpcm0RAARWNwS0Bc99LjcCAOb8f/Uoi4WPj52j1DwvLgrsA5CjXTmOoBTcP0bIJ1dog9Uk26/cuARAFwBiJ+g5wC4AeBsAQL0B9z3q4YFjM1z9xD7WOoAhQKbiyA7rtD49Pb1Qrx/9RwgBtmEuGgAg0B07NgUAsxAz3do49gCYP9aWIfs3D6ympqZ0haVIJ2sOVzh1t1SvqVuUrSEnCFZmAJoWAwBwDQBblAM4lHmeXwGAQQCUHwHAXzcAbN9O2ucfuD8RYEPg/QH+wf/1EEDg+3cnFvjUSCU4kznJ9YwEjQBLt8DCYJnhzJ4z/YeQpLmdbA0AcAkRUNcAbOwQiQDgrdMAZucI2Un27QPzZxx7HTjV4yKIAFIcNodjMkCtVLmwkNB6EtJ3VkA0+KHbl14EHpi9YQCAO2ADePkIAMl6AeDeBmk3yJ88LAEH9luLdF0FboDWAZYB/LGZ0Ksv1Eu6UA//rXH3dw8AwACUAYBaBQGYdOO+SNcLAHBMuz6HyFbg47JAd8F1TafFYsoF/o+PAB2RsYxijRBfVJladIJVAQC+jO4XHKBD3rokIDIA389t7Mc3AAAg/7pLoeE3P/82pT6wPrz8snRxrawcANBMO7CAFto5Y2D8+i/UNuMYr9qCydYUfgsgC4MAsBUG0AUAy6paFrU2CgDg/b4+k1GE/xhzfxFm1HVprUxd8Ko+/JAUBwHUMQGYlWFZnmyuQGmaN/AKAACAqUwDQK3LgAEAhO/H6waA5iFCHnmYegD/wpy/6e6MG1DYhWDCdUQYegk2A6AsqdfDpzdB6YZYB+Bx4GsaADQCAADk2CbfowfXYQBwar8Yx0YPcWw73WHrusG9O+VibZtjWa0cjL5M9NgILjP4F7sLACuUAum8IV6hIgBs2TUgYb6Hzbk0AGgESLGC24/ddQLAvYfIZyfB/ONYOlUqz8IrBe0AYFOw1rKVpthuCizfw9dmNOFpNSg46I7Q6wFAB5+RZVsPAJyC+DoEqBiQNgBeyHJdAADnv+tjhldq5qWz6QJqDCBNAVPSIABShdXMIUIf85My8dai/43xXc2fbSUAKOBr0aSuwu4BAJfFOkMgYC3nTnoZF/qpp6WngYD+69pKvPrD4AcruevYC7wEBwAw8OI/AgCAAfg9AMBMmCN9CNek62UPrCdL8d4YxrYY5ffmIRoOgIOAQCcs0AJFkfzj1Bj4fR2lswDdJPhVxcCT5n28IzGBsnXVIYz3AMBQABcAIPely9iaAcBMK3+aKnz66/QtOapcgIt1ZsB2nIJnytP2z2Mci0311XDvMrTfFsC1c2zVq9jNpHFDAMBaAgA8t2XC1rHl/52c+NRT2Akaj7qCs15xoZQtiAdyRtHtlRTfwvhCJbT8ZA3I8uafx7bshQACAPNyDQA107nbSVF+XtjrK4VukrNvU4ae06mZDehyYFCA2M9bjvCSpD4zXcdWILABOa2Hz21r/oMAAO8BwKQGAJEDAPhfru0+VmvonV/qJvDY/rUq7sePaukpmPjZdixylgD3U6+9hh0xpJzKlFq0HcdZOQiwqjjAhegRCMCWLQYcmFUAYAq1Yvh6fB0AoOWfO/gnCKV47ILQOOJHTwLRdUUtTC+4utZUMo+C/numJYgHFiA0SR6AgG6vBGzVjb35bgADyCoGUCEAAECMvfITv73WD4H11kFfV0/obLpRpgj9X+rqmecRhME+rcyfKn3BgQC4lk9/XXy4VbcCAAC+0gAQGNYSRBUAAgCsFQD1a55DB71c+EykevrDZNf8zfuyNAoKlgH5x07gYP8e9lvg8I//ADkACAEoHlzQ7UgFIYCPPM6lawMADOPOX2RYThK7k3D80cAgIHO7ZQWplLnS0IcN4Ba5bvnfeQ1vINwVQuAeAAQBXqNywee2FgD8QQAQCAC2y7K1vQaD37Pr7sP48sWX+klNpG81zLWSfvpjpaABAWgW+AC0/0z3ibMFcmGuFWQ5AgSmOSM41Ce2tChGA4BCANC8TbeuNwCQ
ynJtAIDn3/xEeag0LhpQVDU31SlF/FwwBTuWOZp/UpalVn9slg8UgB5u/uJ63K755p23bxUKNsgxwGRw21E3BDYAAPBs02zN8rcnHsR6Sq7P32yAyQAg+uH9GnymX05Pz9RxD6juFsttrx7++tDcPwIAVAagx9cMAABbIwN4/aQCFu3HupYouDqYdzAFTHXqp7J/jsMC3JZ6LVP/S7mrJAEMhjgdXRL75hYDQGEyDoMAoNYGABNk1xmFnBbYD2ye033a36PzgZM6mPwHzqvtX5lxORJ+QuKV9axAAHBNRUR3H5ypomqj8NWWvo3BJGAJXwgr4Wp9AJC5cCVdEwCA+j+vzx+cX+X8l8dyDvZYC2cWdCM8UP9Mb0BsxyEFRLx4vU1ukitXhjcMehUAcPoOoAcAao3ynz36MPZ4FikWk0a9c+8qAcBf7rNkej8OAujbv7Bj7J343DcT3zkAlAMAACrgrgcA5sjZxz2Ef9tBzL/ajwMPLsD5o/kn2AhF2z+2CSjsoFMC+syoqVUqgUwEkMNpiPz/3GoAiAYBIBfcTpVaAwDABj3jeZQJ2cKpJ1fpv6mvS33G8IV8knTtH5uEOXHpefX9NNYIYEqCKwRwnQJnVnKx5/XZ2a0GAA8BwFkCACJuybVQ4OYEnD/F84913+urFADkB/hXdd0Gt2v/SABiaTte4tH99bdXogA3rBAIAcD3Rcupzh9vQXQmc20AgPLjhAMhXUub/1Uq3JI5o/X9+xfq2v5LDwEQN6Bo0Tqd2f/cjokNCX5tAFhH+kIBAGRMupHJgmASDDcgBQC4ThJQ39ccOsgUhn6BRv+rzn/SKUD8GW3+6P+0/esIwJ5yHLXIsyRZtFexf4gAAsmxfFB8sIUAADDEilZUKUAPALzrAoCW//eIHxIzfJr8Lb3On5wMWkL5KkwA+s0G6NNH/U+dSCmVLCwkAiLl1CQCqvSJExR6Rmnx7NZOzGuQfQAAGaaoDf0zScBCSEdelwJrXT28D7tf28B9U/dq8w+cljTvggbtHzMAIH8UJwCA0+HD18tz7mhsMQCw3HWqJDAAQI6FAXZxXQBA+dsPHkT5CwfZT3SVHgduzFVYOf/K/jUByGEDIlGn5f79v94CBrAe/FTYlpHFtjOQBAMHdV0AaCA1PXAwY4qneHmI6fwl5axYXg5hL1h/2bd/PPxc2z+wXivPFpUqFY4KWQUA3DzHVzHjW3c5DPKDUoI/6satGgDy6wJA415Qy0P7dAYRzT91TfLH6rk+3EvpU2wSXk/K3gbgqBBt/44lPN3igyICACNwem8mLWtKTyizn73w0BYDAEvwPZzrWtUlSKtAAAB6ch0DwPPf9vBBPNE0gjAnbS2jP0aX4PynQ2yDG+pOuKo7MVSmruVQ6oVlWJ8gS5tizZJzNz91Q7oCIABgTUaeplaF/27B8XmgLdcg/zfNgxnQHxx71DLwbw3qP8Y+QPH2z9R79k9VFQDEAIAOLWl9emEJAvx5dggAsIO8s/a55h4YAFbvON1rsEEAWP3lKfyAv+/+BI4TMz+OLmdxuvWsVmR66wha1hdwAmqo6T+qf8//p9gZq6UWs9d4xvPJVSKAeZlrArBn63iwkR+f7VSvAQwFTAEArjUXAd9x/v3HJn2i28np67zq9TO29LBhA7hS+txDnf3C+B/jXzMpBPCiFnnMQ7+IE8Nt6Q5gqOUiAYjtZ8nWAwDFCem21a2DQgCIEQCuyQBA/hdPeh7AP3D/lpa/T4ADx7wrZsBvQgx9uvbvGf+P+o/nz0qP1rPw0WU9X5vkM/73icaNAYAMACDjdmEKwQwAxDgr7dqFUCD/309SDwdB63qPltMPgLT+28CkGJ2erof1nv3Tvv1LGzinn3jw3+qHD23vMXduXyRvbhIAIC4/fXbNT6q9rA8AOnFrAMBNMQewGgOYaJMXX2IQ2cYOSKsvs1u6sH/SilLTCVhwn6sMlb9Oe/bPeDUqCM8/qNUWF5laLHinGEyb9ZIo2CC3AwSAF7NbFxRqAMj68usYMIYQ6FoAMLGdPHLycabRH3A+tk0iT8f7AjuKYv0XVkSbEZBJWFbXX8b+hSxSfVkICEETRjNmY8XQAAJMTuGMYtve+hAgS0CNc2lX8NdyZe7bAACCZtcIfZto/thKwgmwnTDivfGAlt4PAPhUxn5YAvcJTfSTVP6/C4Agf83G3omUhQ8uncLZ/Nljl7+6IWkAAABFaZb5UnYfg2H/ehyVG1+rEOreJtn+ODa8Qf1PEew1AcSqtgh7YesBmzwrsSlAWPkA7JHmqYoAxRgB1tyElqFfZ493g6A2eXhsrDm7OQBok+al58mFNRuAZwCgVSGg9oCxRABYlQHAzryNeX8QoqUn2Wr9RwvA+w5McelhOKnPQg0A2BxEuz/dJN3Yv84YyGwxU1Nc5mYw7lIAsObdI9hRFJjwri1Thxe0/AYAjALYAv4NANDzVg0B2qTxNl5mgx/D446x0zdivmb8JdAJff0LLpBi3QfIr4vfuvaPfaJtw5hTL1OJD7Qg16NZkUQZHg0hgOB5Kseb7S0GAIUAwOPCSK/7Yfi2TB3hsVX/2L+SF97GwAGiFrBzWZiLDMxkYLcTgfbw7Mcffz7GPLz21vzP5D+N9mOfdATAmuWBaiyw0Nu9dKdfIWfEj29MCPAlfIVMIQAE1QYgAMQIAKuHAG1y6BMvA/2PQP/10JOu/LGP7RRB/986c/v4WxDgaQOoJgF5vQBIM8CoVlOlVwcadKwXtU+Qow+urfRr2+pf7tnLO9ZuLy9QiolJEbv4GMY8B8XHfK00WbErbFP/p8Mvcx9badto6fjaC9UgBfFhCS4+Pvvurl1f7BrjYA8JjopMjPpX9o+PQ42vc9TiLa/JDpfCWgYAGJK6U+4UlgHKsR1b5g62UWxeqLCAz4jvIgAWsetSbyUGYAYmH96HA2VwhISvW/3GEl/8YwNI7PMRx7e/+8UXX4ynIqMaALykKn/r9Ym3zXXxZAYAQGMqmC6ad/XbSC1+AYLH6WUyu8UGsA9IKACAiC0jPbYD0ACQU7VK3h/lP8bQ/NNYgOx69CHKH3P0ibY7tmvXuxjCf8QYun+IfDUDqvIf1ZwcfWMiEprUy4QeXPa1mg/7ivzhhgAAOCfMgcXdx+BYrC1BiFWaohr5HzyoGOwR4J1Gfz3JBXTAp4nKcz8/89i7ONbxHGNo+/WkbuIfMy/Y3AGnlfweMiB/X8/m5xoXr6zJelcBgLn3yFjx/tr9vzYADzUgtbr9QAAAisJZGQDgi2476mnnl8rcwLl+6S5QfOr73gNz297v/u6LIqsn+uWDlr5n/1r9dS/AxcVFKtysuKVlBcsAIHCBE+sJo2NbGAgPyl81BAIAsKWzMgDgQX3zV3AaXMYC3/Wz3ghgbf3eQfbsXKPagHGIpnQMnF1l/xUA1HKIAUKbgtNJcVuQQ5oKqA4SH3vP183ZGwEAvognjf/HjmAMACDi1FvhDzxFyPZvfoxNZGykCn6e81z3uhG573ngR9JvbzV1uwdemdtxmFN9/irs8p+8mhOWGgBowe7XqZ+wcslOHyef+P5hsv0GAMADwM6Ux0Te7YdVAQC+Wn5yxWv/xlGQBfQfkZLnWnpMbAjuAdRn/Nj7L+g+X3OvzDXf4IYBh6b+qz8suKjOv4Xdo0XIB7H2d2tzdttWS/+P/bx9PbexY+DXXyh1cSqOaq8okB1nIJ3jIgAsNYCJRpNse8ZjoC446okZ7dfSx0JhjHP4aLVPjdnZf2mSZ3OOCpD4yP+rQdna/lsVANQ62eL/vdjK5C1yaU8MMyDDddAOxHh76wLhF7B7qef5vq2b4lU921YBAHzv9/RNFK+9BQPYUMCdMk3rwPwB5Oij91XnsGO2vXN23JZY71nHMWHegP3HxgDw1sgGAKjbHH4ttQvXXKXoHCD+zlQW4+QGMAA8fhFU0iMApDYAgHdVne7EU03y2B0gPt6SVefPWKZFAyatfD5mvu/sz2bbmCd72NcA
kLCk7/8r+8eU0WTNYtg9VFK29GcBADB17Ddb3xqwQQ7i21Sg837UbQmJACARAK6aw4r6/wiYP8NnGpxhDgzlB9rDdZ0zpX39N/LzpF6FwCb/0bP/1AAAxEBlXVDsgjaUa8AmOXNJfrS+vFHpIT/P/EI3xWxpAAAPFbnl8lp4OI4XfvIlcH8R5+j8MnzVg/mDWPgqCb3DDz8Ov+nJgTqBcZbr7AcoCcb/Vf5Pd8Kqil6mFKOvORzsfN7kv3qNsZzALRzdC2BreTDwcwAAxmzTFjdNQbXj1F4JACbI+z+5HwPmnIG+e/p/HrpPX1FkeI/+BYRuDwzzGZM5cMB6mHmV/ps5cdJAIAKAwzK6IGyAUf1myKlqSQKpb8qKPeS/nK2eGm0tADBuMvd6LAxzUzfwlwMA3sQe+ss+luP7ZgN/Hu5Bxg354eKtm1H+3h/YTt7wPR3+su79R9f+Uy3/JHBgAIDp2Gfe0UF/3wAGQPlfhzgE8RoAACEg0tMK/rEpdAYq6vCrAADl/8lB7JeKo7OM/ivNHjnDMRCH/3pyifwT5LBvQkAFiqLtvzsoUMuPUO+XdAYJFB0KAPyMXIzZ4bPXvkGdJY2xwQLzJDP8LLa6baGFgnA+ShM1OBoJ/8DjPz6IEoD1g9he9/gh8sMnLt5RpEdL8hf3kn2+vgFi1UD4SvkHqt6Cxew1ik9fb2lpAOgX0AaTU1M4TIPnX29pIsxTeo5ZVliaAYMCiEy6AIB0yS2A3rDf3sP0oB+qc/q4Sjx+T6d3H3ymTQ79p4FPPtAeE3oUdN3LPH38edf+Tc4YXQBXdIGlPlcQR9v6GmFSXwICpy7sQpLTZ7byOWCD3K8BIMt883THzEVqpU7EvHJ5ZcnJR/ch9/EzhD6q/1cqocGA+flbt58gBwb7NjUbZw96yABCUJisGwAY+9fyAwDYlIbTLPfVvsFwExgAp/4D27aqAngQAGkJDgDgybzc0wxI2ZoBJcusnzz++31YJMt78ns6GNCPXOnRo4eW6X+z8dgDOguYsIr/dwcFV3cGoOxxQmeY8POhAEDzm70FSz4h16oBAHJwYE98/qG+SYWYoi89FleTgUADPLBRAICBLDj8/e779sFhA/ExonvmVasQvpckiXd0+/GqNmjJZclBhTUAocqzgTHZVQsM0/Cnc4sqMY4EABh8EAu/PF+4UxhjiS1VAR0C4P1sYVWPt6VQ0gEApOyeQfkb5C9/wl43FGc70lIv7OytObDydz//Hlmmr+0dBx5gpXYBTPXOX/YYsHYBQnl1Kjn38OawFRkA0JeA8B/kB5+J17eS/wAA0Hqpr6e7o8GQ3OKdNltqAL9754F7aI6unxrTR/SjKs8zDAB8/+yOsY/I+8sjpvsNA8gq+Y39m8JnAwAOGM9MwoU6vBwAEsZu2n4jAACnOMIJOtVswKICANDr7QOujEzcsc8TMc8yj/YXBAPCS8Ly4e1/R8pzVcT4p4oBeeoq+zdlo25JF8pMDAUAGs2jtkjUzc25a7n/nV+/Wuwl/V7T27BQByxYie5wUDAALEqzyy4Fbh5qkG+2URbHrCu4pr+ZL3JFVXLPYY2PK2TMyQMe3oAlnmAVABSGAHQBAFzAInjgRQkAsORBvGUFU7LoADIIOWwDaJ843sfI7XqMJQLApHm7WcQIAACAtPsYCFu9HHiRerkd44vGqqgPB7znAgPBB17eS95baQNQfuwBESZ+twBALLF/C2eEevV6JjgV+lmwg0X5tWDKtbkEMvKRyK9sVTdEYwD3UHyjCTGQKV7B4dgVAKik51jatz6yD8EeEx097oPw72P25NirnxLyuogvvnNgebXA/eYe0POz7vVX1wNU8ls+TRbqvoBwc/vSJGCS8XL7VucBEQD0+XtedzowDgeHrxgBq+9lPhuk8SK4SExzA/xTXdQB8vux8FT563u025+YWKFa4h5kAEkdnEQ/A2L4XyV/gBNEkph7QwCANhmzy2TftQKnA2T8WS6W1FggAJQGAKrhuCCVBoCEagDAe48DN/3Jj20Whn3sy3DAGcQB9OHHVv1xTQKIgQSbCl5lADQAOAPzAFpcla8BACw6SwBAt5PuIAGQY8M+9SUBxd1aAYAEyMDMxpaAanghb1PDgFD+9h2/9gSWtVY1LXir7fkQDQix99OzK3xqJf9P8QkQiB/6fQJQ9AIA/WrYYR6ECAAA+l1wBQDARqWuJZJ5/uHWhgD3mBQ1zaLUyB8DAEQaAMKe9yOHsdWPwoGf1Uqwi0ru+7G/9xEtPKiHL84v94D3KISXkPIeAehWTFX4VxMAAGEes32NJTmAhxnQRvr4f23fAACo64hOA0CB7ft8LzUAoMeWtu9tkLm/APe3IZzT4K/NXz//ZbT869OrfzrIT/ENbF0XQPh9++/iPwJgWJ8OJVebB4A2OY39Vu+7prqM2eDqlmjU3RUAUB5V0+HjHAEgKioAIOTMX38vbKES08wB6R9in6/ABVx86UNMjq4KAOdgx+D3lXhRmHczAG7P/vHha0e99hq3+WKr1gcA7KYlpW4FlBcPDbcZEHzY2CefNLsfejdeUwGq01i38EQF4J50WoEsu/J//PBzyo/1g+ZSHz+CPxy/L4qxz3V27MLq8uOMUAAAzvxeDqRSACMsUM0QGUDCC1sWrgYACwuqdG1gLE4fv5dsMQDgG53EczT6aQNAAHAUAIDZo5v/epiDUoD4vdwHhn6YDRt74kOUf7ZJYlfk4vjVIQAqTVLyXv1Lj/9X8ktazpQi9peEAAAAKvRy5RGy1QDwJwMAJXW63dsMADjAdrLKU/72MAevkGhDKfX5ZxAMqTL03r55Rdffk//XOsACBlTJX2VAuvJjDijE96DDAABCwB+/9M6q3hi+5tE9Epzx+PvtZQCQhBUAFJUBYMN+GZb4SuHAMQj9gPsmppsHBv8Zpj0z5akv37mbkEPXrNcA5YIQuQRnWbk/0yMh6rUCjyREER2XL7q6HYHVfUSIXcQxNxDHQ78L+nmNqWPdT31Kh0Dw/8Kpzj/3vQJOKEYAIGTXy/dTH0N/fMmtuZ+H4I/FP/Gerwl5c+6aiFsBADODosWAAlTzUCK8PvaFnwADwB4J+C41cNxY6nSkzB8nu7ccAELQbM908McGpggAkeNVDGD7vkxIQKmQds9fYccon8diFwYnc2Ynn1dZ9viye7sJ9K+aL+BUDC56FwB9AmDFXjjtxZJ5Hw80PmiQtynQIkW3ka1nAPU6hHMJ1fKj+Jwp/I6KJg+gu3js4MFccq/qZkN7mS8sXzrbvIb5GwBA+ZEB9RIA3fM3BNgSSX0/kzwbAgC8Lz55n6yWN4WT2ebZRVKqeNeSrNJTBgDgjCoDwNZN4AEjnN4y9hUvvTjFTjbUXHrh4HgJ0Kw8mmFsPHftNM1ciHVWinI5eAXgDLa+kKpcLFzO3QECMBlhAID2D3s/3GYwc+QtOGLOBuUvDQBUDXy5TwuQXwAtQvkB/iQrzel7SmENFITJcVHEs4fI9W5c5zS2gi+JKwJQGAJQ2T+yfXCtCVhY6QMDQHjE9rTwVfSUXib4S825LQYAnadOvBZKbwwAGYBLveTl9+aOeZmdcqppL8WrH6wZAmFAlXehtR/Y3tWv7Q+w55eVsN1LHsQCWA82l3fFHwgADABk4TSEl576dOAPHyd7PQAAqvZt8ZMgAIByoY4xHW3Z3Qb+BgA8BIAvQP7C6H+V+kIDMJnQR7A89ZqHAyEAZhhpQsVV9l+dvxWXM/vzgrNNA8Asye8kqz4EbpB3ns5sAT6MxUvfCRzqA4A2APSAAAC6g3HCPTD/2DN9fPHOn2PRJwQ0Dz74uPnY66wn4ZOZUh63+wSgagFWRfst+VopcBqX3QMAazLAMSIdtH6Zv9rc9DSc7QM36a+Qy9l0mJ9eCoAIAGgBogsAbpTDoQuP5qnMSm35upA7xwowOMY/I/dfQ3oOy+AwDyJNwfAyBcDWH8KrKwigKdMTVNzWJPbTl7a+j+LFpa0dlt0D
gNBzjfQCx0LhmyZUCV/5Bv30fTfWPAlMksb22LMfk6UNvFdRvHqJ90WlEMvsP6oYoCXYQl3EKfX29j/ip83GW16dFQAAZOsBQLfpQwAw+Jdzpge2gOM+dpExmQrDezyN/ljmDwp9+PBa9H+C/AmJE6AFfGpl/3Z1BVqdvyXL6Zm4EJtPArbJ+OolxI32oX0iZeiMmFjaZ3aAAci46wExCx6H9Wkq3ELpNxy67Cm3XTv2Wbb3bbKk4uEaATcgIAPk8G3RvwJY0gjckaUqXLnIi24AYAVBa0rbf4FVxs9vOhP8s6V50D2s5Jd6X3+bTlMjALhV/37OEAAm4yRcwPl+PpbJVBW/MRbK2Om3Y7evUX4NAGABXlFVgAxmAAwDAACAeB/iCtuYB3YQxdc1WI8g4s9mGzcEAOpeagaYcJyN7bSclNIZACXbNzVsuuST2/rxRzy2oqtZqWVDo44dMLwSxyIsvwHoAgBomR2H2cAc5O3kGe7VuQ3g8Uxzi+XHEAA1gDrFEgCI8HoSzR+dvin3ZOD+8I7Ae/thsqaeGxAC1UN9Ya7l79v/AAOwk/1U2n4yjBzAjtXFnDhYQFCDLJ5/OrckZYVJsAoAYlltAJXAAfl0KBzwTJmvCxjxaQrOucvZM2CQ2xtrO5c2DdF8EAAq+3cH+J++8M9BzVrw8VPg+E0H0cCZwgCgY+OPu/P8K5urhAM7/eSdfh5xjrzsi2ebPW19wTSr6AMAeEAc6+owlN8VuoGT2QDptjBPOj4Oss+uLTOBAIghkGf3HMAgA9QAQBPpgLPTpYBuS8+TKvRtDGjcOdImNwYAVBp35xfinbgj6iFLU+7R6v4CXFjqoPmLjx4BuR5a490sAADKLwb5r54H12V7IptmfovRfc/3EwgAAH4WxhKI1+GtrQYcBIBuBOADAAADCqep7Ujm6ePXj9xSfOvIvLXr/wQ5WA+xWhDlF/3j7+bANACE++PC9oZRB3BgdSkh/HeQiVOaiTMDRQC6ECbU7zVC7poNQACwI1avi8jFAr7cvPcp0Pxjsffsb5bX+13TADwNABm3uzcALWfpMECHK+7ai2LRtczzILB/HCPUKVqFkPmdm70DmCVX9nx8fFBd517/+oU+fr9AEy1/CbGOER8AII28ehhHOMaPmwtMIWTLAQHGbv2amCFoawVABADP0yOCZY8A9lIAAAChsm04HG7gEYIiZBl2gaPBzm31o3hdCVgBQG9+qaciSes+gECWsa74hYvv/OOvvn5kzeinGVDpMQ0A/RLgnvgGAOiML9xE/X6w6rJ5M9BQW1Ave5tsPQPQ1eo6B1I5AM9xvQUwAtvX5dtcy9+CGEH4b69P/xvwwQrl1/OhB65Aug4gsut1wHo6nFLg1XDobpW2uMDSZY8BAMwtBwAdBfC0S4F9sNlERJFgvkGuOLZbbiwK+RYaY2M9R/JiQpE8+mklvrMkA4gxMFcywvs+/M8BTuh0XGyJ6wZTAhgAaW/K/v9wgHxkiw+viiLaZFUAAKz3mEeLILB9ffQYGce2A+afjuGfm31o7frfPggAkGUKAUAOBAD9kehuPiOAZzIV2yYFGKWml7zg8syWN8XASkCt/3Vl6wGm+LRNUVb6Dojv55X8KL4UMr5Ty7+e88d2QyC+aZnQzwD05A/8OvWBBbGD/WRnk7zDcuY7HALWNxpzWw4AhgG4cfWwFQAg9zKc4tqXP9XyiwfXrf9hCAEw83BcniFAS+2/5hTTTLosC7cOABrtbcdcl9kCuZji4uZVAADDdK0D2MBfRIHN89i89pcofm7bY++Q5nr98fYER89x311eA9gFAJurIOX5ogTrh18wj1KldLAQiIuxTVPgK6nPPlpqSEswpWJAJQKAOX8fvLZtBSnWLcVmwQZA+PsjbEuyTkCaSEoAgMyzzTPIbgaovwO2V3fSQjHfFAhZFo5TLGw3FfLVxzbdDfN6VwjmGrDeAwA8Ki8peRS4XfHh/N3InP9j5L+uV/6k1CHgUviLgh4ARN4Msx1A3GNkAAAaPGdFhOkH/6Utnoy0LzE9O2gvB8JoCeYfFdrzmeOPnBjk//Q3hKxTH5thiPkDT8j+8XfPX0cAqb+A/eGz+pYBQIO88LKbMgk6xjCLuzIAwCYYAMiFD+FwELjY6EfPdbXdANAvtn9wZSPNmh+jFQDYVQKgOwev++jPVdzikmdTeo4IPsnFnz0P0Ag+8PbN2T+4kosFT8Rn1/jid6MHwKblcWosgGnzN0NNsTQmRv1PbfeH42QDE6oeS0o0AGrHRWH330H0N0BM55YUnvJ1DjDCF0m6IlB2xCdbWQQ8mAMYAAA4fiqjoGX3lxO00Af+8PaNnH+YKJ8xbJ5iDxKAPgCEMzKKs6x8eSAy/a+nfexTjIW3aqUR4sOU/0+J7thVp5X6cy/x3Siqppqi2To40V3E488Qsu6arDa+g8gYXiXbfQLQtX/YgWKB2SA/TbYKAID7HnNtJi2uXy/7VwEASUzPsjqTRn4qQAuxu5Fhoi3Lkjy2x94l5MC/ko0AAIZRDALbtEcAJgdDABXZecEX3SCYn4f4P5h0pooAq+EFF+9vqhNQkzzCJK+rawIAoeEMAkAY20h/QOligL9UP4vScx3h/PGro/lvAI0eKw0AmMZpS6+ANABmFJswKs/Xl4CTFlakpk5UxOLL549vkv4cIueOPXJNq9UAUO8CAEQAGRw/jvRsmQ5XGpIEj6U+/w18hVBXwXm+3dP/vgFoAJhhTgq7Xr7aB4DmNj2YJeWspOVfyN1bCwCladgJAIDzJ/A6Vs/0aZm+tmlkRfiQ5dN3yEYuZNv1UCEA8LS46gZA74Bft+2IZeVW5QAaZFvmSo7PmKrGPctzACTsAQAaKuV6upFeoANASQslimd3ErJzQ7b4CI7M4jxruWmPACzpnpwXVg62zp1g3kwJDdD+LezNmOfPbyYI3kGO+yJPQiWu1WPphbI+oxkQAgDPPIFNgZxufzw3AP23ndvGDpATGxpQ+XcIgYB5UbtqnLgsA1CLVOrEMlNUAwBGAHqUKA5E3HQ/0CZ5mrFfXZNCVwBQRwDgoP4eS7G/f7XgtGoB9+LiTvgm723oKMIEAYCydAkB6A9Bs2lkAwCU9NkevWqSyxCvQhiaYZeRO7b0PZDJAfQAwPe82EX8jUx7SNfBLCXnxy4C/G1E/i4AaAbcBcCgDwBWAtplM5Uc3BoAaJAXH7BF7FPTkg2LMfPlIUBoQoA6i7lPPfg6qWO+oO5NkSpPXn6LLLtMXzcAqC4ABMsIgCNqtj0ldA5QN8MJ3KlJ/CvAUefKZkbCNcnZQvoqSTxx+zUAYFuCncsNAPges1sI+n35Hc7s28bWHfv11m9wELTKaFERgF4EUO2AEBbEOsqjHAlAUMObBgAdsP9Lm+6JN/G0x+lj1wWAUAOAZ3Oj/nbUvaLXhWpUyV/i+f/Lxr5DqKtIvAydaTcD0E+B1SwFeyJzCLv65zb7rqsHqbB6ydQbN+AWANcCLfJclcBUpFMNag6iCJ8q0PzYg2TDo4pCAAAcveMOEoDJHgDYpVuAitHkhS0BgAZ5ap/I49g839VtP6R4aTkDSEIDAAVNGMjf6nbmwhwloyL+qrEJP/wIVRoAzJzEHgHoRwBBlDqF4J3K/i09oylyO5znr76+iXEgF5pnsbaRggsSd+6+BgNI6gYAhaSJByFf1HuQBN8j90Tr2282hv4GAJABgAYUune26w7eASP+qQhMHog3vgYGAhDZUy2rFknJ5a3tTQYAcyQERvv8NS1oO1arIwDMeLZKmJBxa/B0bLzB/mpuE+dvAICqtJoT3M8A6J8S53D8nHuh1/sRH5DLDi/LOj6U9/03tvQphOmHgPo/Q20VUi6F3atQgL+mXsjY24ewC/oGV71EBpAoV3cObw0SIMRXKpEAMBpObAUAtCca+7B+AYsRvWqxl3ff21xqADTRWaAS675iO+qff+SDSoyf3dSgti4AtBx853JVBsAKLDdogbXLAMcE
wL9P1ir/n7+6ezM/eDe5mQucvZLQXJy9xicloAELM8ABS2XbhTPw5SKBWzJ+iJzf+NfYBgCQKVVK1zazQ7rvwLoOMHBTfFhJpQkAXPA/jiy4HDuwySvAe8lfqOups9dhAL/2dBYMuxbEaZzqq9hqgfr7mz3/xACAp5vNLEkBmrfQURrg/IxQDTCAHfhmLfTKOkQP7zSbWwwASsfACyGtMzvW7r/HThl8gyu/IZshISEAgMoSrxqdsgQAajWfwX/zGXyFQ1sBAHPkReYLXQHoaQhQGTt2N1lWWp9k+h5guh5PunZ/OFUtECGc/2eEPLQZT/QYZRw5oGMSC8syAFaAA6TA2heltn/dEdCK0P45cOBNJMEbs7t9JiNwLdin/fXV30i8QVVYn5mZmcbCJ4z+evAnkpAXYvfmBlVu0wxAJbHTdYHOgAdkAqenYWdgBvY/CcwHQACCMB5vuhFyg3wY+o5iNx+/VjEtAICvOfDMjOcGrjMw385Rderzc2uteV4VADxMgVC3dTUA1CwGfM9mvpeEA49hHiLf2tijKQH2fHDL3wLcb2a3zUwn4IvdblNmlN+vJz47Sjb3DZABwfF7ThcABy8Bbeq4FlfKqyfHtwAAJsiLyvcjv1TVSwbF+LGr1PmdBB+6z9SZ09LN2qsMlWV7deW/fI4c2NwJbPc4x6ZZLZ1WjIJgcICghaPToxTv3tz+f2xp/5+L9uZuAF6KRYRNuROVia9XB4CMMsD//dMMPHFcNWvFUMQG9lfIK6CPm3JBPQCI3G4UhC7AvAUVDMyd58xTpXCB+k/iiE6n1YIvMt7cuTnVfur4w0ma+v61R/wCAAg4/oXpMHbsuNAXEOaVsg+E2H98nWU/V68yMQDgOIMAMFk5QODbLjjAMkz4AAA09xTgtBScnJrY+krIXMtf504qkaRHRkGDnCYZO/gMmduc/CH1lgFALwasOTSNLEEzj4a/Wj/MXBcA7iV/Z0I5MfY8xZd8GRfHPt25zBIaxE9iNj3t2Y4UOlFlXqQ7PAkz7yAhm32J93eFAMCU6/QzAL0bAEwyR27O88W89x8DY/+i2FwjoMbNWMdSvXQ9vWM1L4aDIXg4PU1tIOJxN08P8vuJlzP+Efn/bFL+bWAAqAGiDwDaB0wC45Fs0orwaTmEACk+AsA7EPj1WIyNkxOb+7kT5DHPiwqf848/f/car8Rmfx17wP78FOu+qlq9qDYpcMQDfXzTlYjtMkHV8/oAYBBARxoiRvzjCvm+GMTuPTKjygspe3DrewLeI7xwZoalaSyKbrMu7FIAx0b/svkfECYIAGUFAK3eBuAUDFVYlk2xo6533/ABADSA2ZlMS+P7sYnHx69f9WMa5OUkpqHdirkoqkx1hFcf9TCjM/dvEv4APh7TAJBlQAE1Axjs/R9FeN2Hnf+502sGru1fyGc32xCfFXGc6HeejN+86hVugxyjog7Rr8Bn/qZYLcDcd8KAGB1c25jGax5TqQGACiftqwBCQGRJFlmBENzLYspwOrt5CenY8iuy+Rrg3Q+yPJI594W8uPoN9gT5tfSmM9vO4fdV7XqtmusB+0721zfPv9s0wRjYo6mTDhiAvgnIBdg/y/3S8xJfDgLA5RhiIvyTh7b+LcQ9sQL358Z5XM03c3BgG/VZuD8k29tDAgDg+vr8W63e8VsQ/0EQgP7fO7x96EnA5txuZgvmGPfPWCz4WbL0GZBRgMveDHMk881bFWAAVq3FsI9tfdr702bbMj9JvlE6B8C6RQBLxiejvdvYLMiuEu8BDuYCV3T56/c3dQneJBe5FAr7PCj+8tnjP13dAF6liQ/yY7d7rFYrQP6UYRODep0dbG66Hdc2WgGAawYI9yDAEgqUQPpCUV+UcdRthho5f/6aPLT5QSjfMG5HMWAp8x4mq/ds+4p6iXAFMxPL4Svi1R+2MJnen9DNx98GAPA15FIAdIKI5Wj/QFJLL/Niu19j3CSvCuXBGfhvH9rqtxAT7X0etoLhOKzDxuKvCHPfHgun99e9Ifx0nQT0qKfLqnoQgBzA41gFoeMDdtMGqp2uxwA+yGJbuUIHABlYw83HyStXHeghMnss4Q5nVbsy23aw8gN7v9brobp/8wDwulrki2xx0RDAQftvRXqsuOzksmV1zd/FapzLX58nmyuCmdv9JZO+7nUpXr5GgvUQef9LOH/Uf92xVNqO5XJ8NY39H1ecjbjO9WIPAPQE3R4IWNwLQAH8GN9bK9a1f9iRsfZGay6WBIAHM9/VLb6purgaAPzhlfZlSlNs52nsH3mIvpWqL9TrPiXDAYAMAKAve5UHUb62f86BAGCjgdT5YftEBQAv58BZw8y/g9y7tfZ/nNxJk9QR3HQrTMH9WXFIVTJdD6eVIkMDAOUuOX2Q32Pa/mGzqfi37RuodlwCADuvoir3fuinTKRUMwBui5dWLmWZuF+1HN8X3XYdFp4/TnQMsZvnpgGAtKW+BeRcA0AwkP4DXYsK10kl+lz875MYJmEf3Cvw5362Ke61m3zCeGG6t728ehp3boK8sI+5aVd+fIIEYMj08xjsfDkEAPgN9XwEgDjtltZrPYi4gkjDZoLr8YJOtSmOa4+R4dBeRTOZ5TEvKTvXXLmY7qlX2oc94cSMV/YPX8MFMMCR5mEYDhMAVFoZQFpNkQb7h5/FeA4ABa7KdaMfkd91GcAxpnywi7e3tgZAt8+7Xzg2r1o12GmA7J950zjTeWFoAOB5VSVkbzktCvYfl9hmJOH7NsYtB4jcShqjpGCtTCcAhJ2/tIJWbW+Sn9wTRzYz82qKAuQHTI69mekQp14MBQAKluvevlPY62LQ/oNagI3vJHbAmTe+D18Bd8SVqwOV9QYAFx47pmKO45jEy9tWHTD3B0J+u8+OJBPmtXbhYvLDFwmePzbBGwYA/N0AgCftwdXyFYidez5nECL5bk03QsEi5LHN3bp2j5acVAn3qfIhAnhj9Z4az/mO4zMzrjRtRdilPxb1/eaF/HAAwPQDYEvEd1MvB/jDaZEcSLAAQGhZP+rmPbeTY4qJkB27o7Gld4Cg/3855mr3b3p1OLWI1ZVI9k/ryghvGD2J8RYAAMBfKr9NfWwHivNygSCGG8q1LGEAP9q51L83ycNcerZA+q9EwV9aOQ30HHMc4ZtuLVJHP3UWh9MzdT32YnAy0IaXzTudTp53WvPzk7Xu4C9w9qBsNnIO4JyOjQ+B0fxFR3ZuJ/+/zWd2bma+RPIjXv5mteYVzQly8fcicHK/26wCCzPrPpvePz2tp7kPJQR4TF8DeZ7uuF0tG1gW+j+aMT/z49yuUiJg/3++cGAYLYD0wBvsp8G4zN9YzY5+e9jGW3g9rdpG9l8ktGD79y+YcfbDAIAnPS1/ucQAUunFmGgF6BNgAzm+vJj8+RcnqpO6t/kl5X7CtrofICGH7SD1u/YP9CcO674/vX+/KQ0dCgAkcAiUlqIAB4ML/2YLCvJjpgHw2ffpZ5tiAM2H/k+xR15Vq/YAEDtbX//lkr20Qk39cfL2n2Ir9bvz2h04Ei0/wh+OvgLs3mwS8L1f/LOba52f6j+ABFVvYabdlVN44Qh/d+Zb2ASoI6RY72TTlTNbj2RKZji10Z9YTYlAsIe91LJ70yoAkVid5nQ/2P9MgvN/aDYEAHiE6qaoqhBxd0mZcT0QBBvN+bbQGVDdCMkeO3BgKPx/rnGQKo4AA9Hf6ZX2YIIc+jc/wIduuls/5r4jr57F5f7phZlQX58MAwAIFp96Xilk3INAW7C0VpMlztQF8/cda3LSck70XNgEecDLFaWHqq89Rz7+bOi3AXPgI485ltTqXxj5VT3haj8sPc9wOACArZQRAHRfBd1gQRbcs0HZQpwxDRRgOiObAwAyHnvZh0t+7c3GaREr6YOKKV7wi1fb/1yD/NZzLdmdVonBP10IdfgD6GdeDmwWAN4jdwUuYt8RV5f569mf+N4N681bU87kpK76C5wCc4HYM2EY91/wCU0g8lQp3z+9
2gVYkzz/b5kTCX3+mv3V7KSueLh/ega2wEvCIQHANgMArBDdFQtW1Gop0yOJuc1tvSlo/3tmyXBaADaab2eJz6h+/s1W+swGeYYC/JthtVj9A+6vXud8Zv9MfQHwH2NANjQAgHg+7gOgL/CiOSkz8H+ZMO3gg2/737Jxdp9i1Dt8nRh3c/ZPyI/zwDEHAtGPpd2fx0LE/+nEw4GWwwEAiEPBmcY6zIzN8fsQa2QhZYXtMz4zzU5sBgDaZDywaaaWnu6HeqgmJgB8yflHV20g/Pu/8cnI+KPCxldorD6TsDrQPyQA3AwA2hAA9H7Wif/viZ9Hbgei/3nLVPla1mQQTEkniPSVoBO5tgsBYAEsAdg/2v8w9L89e4cn9LT606vByQT5zONB2p3VjJU/rB4yf2H/wszMAgChBgBv04Uws+3bAQAwBix4FwB8OP9AYKN5T+WOAP4fODr8/3a2PaQOoIfI21mYK6QYXF1coZhrgtwH9Kdyf6mufKL7Q8HA/S8g/ns6BTJEAIj78OeD+3eyELY3B3zKW9orjPVvAQ+RB5E0HN7KEoAJ8szDhZVWrTox+kk9EFvNoPkvLHis1NPihgMAqkxobBorYsONTGKhQUgz24lZDFbnv7cZAJglvJCU84Eh8u1m4zTjOOAGIgAB9n8VBZwjTzwaA/cuZGX+tZjWZyib2Y+vYkA1haJYvbBv3QDQHvyH2Z+DpUtj/qbdP+i5dC3HRghwbZvLCLbf5ou6Y9Kz40Oag/tm6ecQYImLq+nQHDnjQfirc38S5deVT4zNTNdnMAFOuZ4APAwFkAYAeOFjszWcLR4D2WQ4LkMpHqUtbIsKJCi1v31/dkhTUBvNxx4A1o3DDIADrOj/b1JOEJs+pa4D8vP6NIY/aP8htjDBORgqGRIAwGfFVWtR4XOINSXOy/EY3k5h7bP18x++17P/RuPmffBL7DftrasCnCOPZ251/kWKaSge1hMF9HcGE2AhRE+o/kMDgNDDuTDYWJoz5uIwEDh/GaS+jZMj800xANPWVLElLvgdXwG5xRtA+JlfX0WDd5MnqF3DhjfYhALkbzEaLlBvev/MjBn/GDOVZcn6AQAN7v9q7mzPwnG27/p5BG7etaqnlTUcPy5lUEvlpNUqOlIwO4gLR+aMg/lf/nrXZt+/dFXoBRp7ZQax79zKHnU3OaNcq9BRGQb/tRSH/kL4M4PhDw5+zLGBMi032Ypilvzg57LUABBL3V6WM9/FH6cfZ4H9Y8MJ+Dfp2nLP+0MbA34vuQNvl3Gai++fef9qFGzfxCwH7z1N7X/NpdMzHq/j8es5Fr5f4jcMhwUApSd9lB/gTwD8cSzQUL4nWjGEXmns/Jm8NwBOJz2P+w9v37oM4CFykkWTJidhu5M1x2b1hTJLwP5hA0paMiTPdCjyYyq6DJWsmot7PqbacVySCCAUpnVQjs82FuH0AABfG6tvBq3wzc98LnwUgqP/f+Uq/b9CC8u2W/hCL8CeHIrW6wrwf2YBmRnqq6/QC6wTAE7Mkp13drgW59Z/But3gslea4GaM4V5vsAC0hsU2H46a7X81IEQheVFvOcA2Xz6rwuJjCde/hZp/nSV838mcybNvZwbWVaL43xInkwvIPtB8T0c/uIlySYZeXt257cCS0E9WhgNYFzXmZsRU3nkulZUMLynkV83h1H+071HO8qoyrHChvnvXsX/JnZ5bDKNseEZdvyywP1NzygG8I/wh/L7XKeuhsIAgIXQUNlmsgizsdJAz1nysRs87EbBbPn+iebA7czDNBPeFs5EPkSe9icjaRq+RbXAjv36jKfq+6e1/8Nb+1jpapBh3AJgDiBk0ozW8QD/HIXRJdh/2grrjHlqg22vtnV97kVevrHs5TxnkvtYYiLY5S+W48u95By1Lew/pQtzI+krOhMylB/Fx6eDVGL57noBAMxlXAqekx/+v3f+EIL8+SWFvzh5sCOtKG8B4nDGM+ZA/G9jG14V21+TYel/s7mbcq9k/urx31HmWFK/+wD4i2LmheD/wmmt/nhlRxUyIC9MhhCSMwQA6mHjb7B0iWxT/wzwiJHbgjAsB7OIx3aRIU4AmSM3A4fFGnu2QlPd/0Q8ZtmxaU6CzUdYOLOQKW3/pZHfRwoMDGgYAEA9n4bM9hR2BnT0Mxv9LlUxTD0ENlXF2ID2NhC8cnbH1k1EmyC/YlYUmxntluWKmE0vKIq3vzMa/wAAEK5p+OgQfho+By5DLrEc31Op7rECP0Rg83eMOhlluzYFALD8Z5b8wpPtjzkvFNgV2P+rXy8nlk3yoZfW8OIDvXNkC8GSaco0/zMjAGELgJb76wWAWTI+xhc5t+8K7nIDTPJN9p/44bhL2XFrTmFZheHCcWxjDTaWwhRfDI3+Ar95AwiAym9e5QFgEzQsAPu3dV2iY+fCm5lhfn0a3T8EPrgBCscfqmF4gDYEUgCwyvWBCasWhL+ZfpuV++D/sfVnnNOEjQ9XxefIOZ5k4Ggz/sDzyx/UTpCbfAh/cfgVwB+4P5FM1xnSv5nQjED0KM89lVH68BDkpwlw/VDgm1QK7q/la/P30f6RfMTYhHUpf3teAf5sqf172OfR1fI7Uthqf50lmP0zGwDch2HARpNhZCHDkgEAxLGXZZQB3TCDBoUrJJ9J8B6Y+l9vEgDmzi6tmNwBBEDkSrAMWMBVjSWb5Azav7Rb+tG7EAXwH+Uv7Mfp16oCACqxQGE9AIDGNu7mLOe2af0RDbh/vOpHAIhqqR24ubZ/JqSLE+VjlpSAgSfW/FOuHwEc5qzMn1hlVxvkcbR/I/9kkefS21/nDGt/Eg87+OMGZBLI+loB4JqDy9pKAwBzFZCSqOZq/c98CNAiHLYQo/zJA2Tz80+XAsBnfoIWzP2/L9+GuwnE/2D/boR1WTaPZbif+uV+zX/M+SvKBWwE9XZt+jE4adASACCJBUTWRc3CQXs4a40DBXaiyAb6k6h4SRHLiYNerI5uWQLwKXITjZxcYuNLkD+PbbqfshDkn14wmVkPG7T6AoD5kWGEABQAIMG+74mPz8zQ/LNYAseoezosomKzALBsIvgOiAng4zNMuWTig4eW49/tyq7Z+uK/5sRg/9j3h4P/C/X016wLAD4HAFhzJWCTPDW3B4uK0P6rzsdd67cCW3Yc2PPJWiptYXJhDCAB7R/4R0mzNe5Am0ys0pyreX4QAJD7vLNyH5wJ8hnwfxy8YeFg3lwUar8n6P6FOiBzlpkd8DIcisPWBgBNsv3WgX/bsRRwf+ohAJTMpYmo1WKFFCPzObPB/l19C6XC+mNDbv8/R674cJylEgeXVwGD/1fa/rHzYgpM0Q6nmQD6t0D1u3GtABQLdEBVz24eAAilGQCA5HWvpZOfmv4wZVvAECFO9bO6v2So7YVHlOD3beEV4NPUiUSBN7+o/9JOphmbAfsP9RzjCgBsLsBVvzOEo8C3YGVp+yUtTPjjKT8WPOUJw7ljgtF40yHAUk1vNt7yIeRgCAB8bBm1bh4YZ7LmavuPZC5yGYee7U9j8pOzjBkEUAYAQnrPigAwdxU9O9/e9kvbBsfGpXnqOOD9nWCq05GuKMDgCmz1rc1fz5rR90KZoqd/tqYdaDdPjH30LytDUr+hzFzjNPPiJ1bmkM3zH7G0Zh49R9gpXbJpH3wghL/4bN0AQKaYjc9o1wQAO8jcmL1kk2cHzXm3Kj2hSj+mds1hOJsFn0f7LSfF4AOrQ4aTbL4aAKhKWL5ctSD+8SI31o/+sQowtsMFKWbA/utMm78BwBwIICu958lPN/tVzuJcGI/6NLMsXmqKwfOMOYFjYbMCDjxriQdsE0+IrUsANI8/k6RBbOsZzKiANq3HPoT/C2G/bWYPADYdljbJMczDJDSmXlRzgP4xMBLhx6lXavMHAuj/cIPJ722rnv5FfGOWaQS4Wl1ZXmtp/uvivaSQCUvZtA7/Me6tEKALACswgObVHbIuzJIXxlxJM7D/avZ3P/cXTLUk73TytGal
0sxeYrELkZcwEzeBG9E1b+dd335zornSL1z5tI+GL4Hwlz9sTqwcALC45mr7xyq4PBYzua3TnyHoYqX/6wCA5gny+Z356e4AjyY5dOaJpZEKxP+xolS5gdBpcAbnLyHyTHVpSCxF6W2gJfSaAKDM2fJf+U/nqOsg+Qrw1SfnNp2xY/B/C/VS+BUA6kl+wwGAJvlSYU9IiPNrjsIpqdiWWslICic1hUHwSwMNG5uz53L/aGX/s8MHgAYJYwvzf8BGuZ/ntqpLtP+Z0OOsBwAlLzQAnNw8ABxUAAAUWKAVxPoegMdxbIsQizTx/G1P/pC8N0wAuLfx4TGMALJFnsvPl70saZJPmOVIHPdh66m3MYAdq88AAVQY9xoEyBAA4FevBgBTrfHpzQMVsua/fOtg3o0L14z+7Zm/hRX/nRw7/ji2lGjwMfg+P+vOHJY5pXRtHVHbZMzhK06KO0BefWUAAHyVv7UyqjbIj30Lh3xalsRSKcA/bkP8B+Gflw8AgJ+CdWbhda/BgCGPCfZgV4HbO8gxOxp7glzo7fcT+BCuDLnl+AJRlcep7aQov3mDYXPg6o0tAQCPijPLsiYNUoLxOa5rQTQO2hizBTuugwEA/sseAGQIANwv1bubvZmYIAeZh/fRLkS/AuMKnqax4/pMRz+4qC8HWjbPkVeB/99LyNZMRW+Qf2IW3v4GVozxd+yD/6/j/YcHe4HBr26fSbnNY0G9TVOzCbIv8/w8DCW4fx/HToo0cgqVZEy/wYhtSZ0fkP85TADYTc6A90ICIPInllnLK+QrIF8S+M+k1GOvheIi8+gMVhKB12PMQIDybODqoJpLkoBmSteVy8fU2f7NIqL0E3uclkoUvvnF1PKA+UMsUHC5mMnAcvRbfxnbkcMV69aFSpslIV1bCPQkEeKN46+sqPDHzg4AAGzu2RWvAI4D/kVRmoL9Cy2/zICbK7wA8DLB+yEAT3O8HBkEgOa926/iQoSM7/HV6WZ/O/a4wnZe7jHYZvPljIIHgIjXdjUBkpHV4hifdd9gqbA8OvSHLuQzjhe67O6lIcBTs/8mrNRxgH77OgOVJ3Ec0ulpCH/ZUgDw8S3xrk0DQHMfQ6YbWLbE7ud+bjtRypV5gIpVmCLxRf8efEfzDKNdnduxd9iZgAb5qxc5aWpHAb7ChVNIgOeh/AkDADBXIAABZT4sAGjej2+hlWOldgqRv7CDSakoYK95g1a4nDofDTcEeKV5EQTLkGry27Vm7vzdreYcPyBji7bl4vULIDzX/59BWOYtJAhJtpkeiGGqsvF+bhAAmqjuZMfXWGDc717S/oAc+EgWgY1tHxbzbmlBl/1jyb8EKHKClhNECAC24wjFeNf8pW3Tsu6ties1Zh9U+ccr6kSTnH6+nwLYm/mrvgE47FgtNw0skWFlWuzjhTcwoBAUQOQ9BuBxFwEgLPf1qA5+3uzgaGTslvjODwqlTrf79n8ePJonHugBwAFyDN/CRzhjKLCLWILpCW3+Jv6RdhGG9W1kSwAAMP03S4YLPYUXADjxrOZkWGwL3JwLCH33TyMjHQQAXbc4BAawm/wJtCm1HBywGIP+g/ljkwLzBBcb0PgJO9nru3bv9qPMO4Qq99Pjj+zNHiFPDntnfg/fwy2iiOFlhM8935spKV7/ARswAKDLYMSQAOAQuYd52BA6jawUuG8UFNr8TfSHT5Bp9qO535EhAkCD3AzHusgWOZjw+E5YvxsIoXNe012vtf/H8/cSCE+9OjbOBABY9P0KAFL403moKgBoHsDXhDd/9qwUi+qBuR6vAMXfhbXkosTLDl4safkTRGj/UUwLyxWuhb0uC7clvCzP86oDgbRbeZIkv1njZj7In7jupIAG+ZBlbGXFnXv/sKgBE5mMfOUDCOcAZiEgdB27f/UAAHvY5i0DAAcrAJybJWfPnbt4pm/q8N+3jdv4pHUQh17NkUV+0t2gJnn3GKUiwlYDOPMLx8z2zR8tAHvPh49tegbY1QCQIwA88E17aRD/qItdB2qph5PiQWSg4qAC+4EA+P4yAMg59TYLAE3yxT7Pb7km5azZL0P91/RXtyB3PMqe6eFlg9zJ9L3lAXIOfuew+wFMNB4talELOCjav8p45ofTEIECAfB4FwA8AwA4TmvTANAku/ZRZdug/hAKp1EE3h/Jv6Y/2IHVadXF2EZzHasCAADMIucdyadMfckPfvSjW3/WhrO8y86w8wbY/yIW4oD94yU1V+UC/o2lujzHAICLNwSJ2qcfZKDWv773duBrwGaO7egeS/sEOT8m3VaBzx0zn0ldV4xvu/Gverii46Rw7EC5wP71yHsPIqKe+YP9txQNk1Xn1w4OBmg2PvLfvkZzywH52d57V+x+Rh5jQaD5L3bhAh8nvERBCIQVQBAP54r1KLAzAADN5g6ybe8xxgZSH01y8eFXbVb3+MX+FX6TvCwYUMt+amLXZUpjcH/Y7hCcoIvej5vzR/oDBoAdsd8dNtXFQqASQo9nlnxws/FoXIssbf+YjYPwj4mxl2kdCAA4Zcn7SUCJg0Kp9/rmkoCg/8dAfIi4sRIErz0VtijR6S+j/1YaKv5xFwDa5Fn+GO54u/3+j1qC37zJfWk/uez8X2TYdyrASTkeVib69Zn7X0rKGQBACAeZ6pbBlAAAcvPXMxPk3YMJTn23rAgzP8LDDtE+Ml+pOxC3rLhu37lRKVcBgPZufdGeSyHtb/981113/TN45f9MsGOQy+3aJPwb2r9hACXlMqflDI7w9lP9Xw0CIAAIAADzobffufflwpWMloqblG0TX/uQZ/e4LYhiSppQjgnASR31T1r62Z9etg1AgLN+sQ0Sp5X+C9McwW45NsAs3b0Kr1/2r+/evobboQug+2zlD2zM7bNrUWRFDKe1AdTlrGTCZhQfwIAHyLMlABBDdHiwYXzzxcsy9+7ofir+7cEcwte68gf7bbbJ8/DR+WfmCRL85cDLSmDEXYuwHyKYP0XeERv007XYdp3Wf3xg2FUvWOyM12/PLBusy3DiaS3Vl3FZBpBnX27uTSAColnObd6V3wCAoPT5Tfq/48e4nZqeT7Y2f5XpKkDTgQWv4kQ923t+ogfXtz+mv3GTvC4VY5vbhKt9wAsHnSBtWcA6zJUf2P/BOXI/AADEbTkwoD4ApEMAgCbZvo8BzAVo/nbMqEa/PC6q9vvIxb2w2DtcACDG/oEAoIa1dEH+fMu5DXjG/5SgAK2ga/+wgOvImNOkrif4ugYA/AoApAAW+VV7145zvkhTG5OkQF/fxwz3Acxa7B5zgdtJBeZfwi9IFyxfT/jtGr/jwK9HrQifAYL5+ziaVOc+sAUBbAIwQggQaD1bZW7X9m0/LL5ZUsi6hp2aJR8JtiKlmCXHGCCRsf9Mv82gTI59kOH4UC/nUmTVJQirACChB8nc3DvsGBfSB6Zq6i0bEA6d9O2UYemAf3bHkh/VeOni+e53BfPnmHCqWZoKca0A3IAf6oALCsDDJLyDDBsA5shRrpYDQIP8ydV9x0y9b6bgi+yZI6cTPH4IBRAAWFUHIG3fAMCTm0EhQoE0QvQTga9P80yDDkMAlF37D1QIAdPuJQwWTx77KNHHNlMM0JgDerpkusqTE3+HACC1HGou/ClLZo69Txr3UIgAFFbEmiooEH8oAAB6QYHnaPOPkWtrziFkd048hstuXV1ubvQJ3CoA8Jl+d9yRpsc/vneZnAdT3El27mF2zXFqLuvav6JyjIwJWiZo2hUAaA4AACCkABY5dmcOoWJq5xi8qAcu45PVnRCzvLtr3Ma3vdhBu0yynImu/c+bETCtlouw72j2bxexroBhJvkjDQJGjhuxMqkfW4kCt3/6te0X2a8GwuM1PZqEryePPfK/V791sESPPE9TkD/gWI2Dti6YX3xFyAMJlsDmucyz6hLEAIBkSfnl86chXMXTO1nBTxO08jcvxU6c1OvU989s30GWq6/5fX/Y8WUWx5kAzu1G6P306/y8Lz7wpSCi
YUjPDL/sBSKUDL7dMwPXtU0kwJaVRpr/4kNR1758njRPUwMAub4EqgCg6DKAJzfxFR5RMWc2djpw0XtoyOW6+ayZvxRZNTuk3pnm3FVHfC/Nssc2EwDARx4V8un2jsEvBPJHUWQmZXo086a/vBV+4z0lyA8AYPtVIazu4a4BYHOvIf/OCsHSVloIVccfgdF/XPTsHwNlfybfcASwGgCg/YM7q+y/hfzbCoCpj+8RWW3SqU3yCgAER/sHACiXAQBW6rXsuIjLUgmIjdwC2Av6DHknXgbsJGR8XJpLPbCRJCkzybltplq1zAxIjQDSDtI0wnb4UiWeqCqfKv3HMYwQFQIBoEdX8oBz5JiNDXPX25OnOfGpONr9M78YAJRXdjG/FrRqtjFzxmIpxsZIs30wSUDdQAFy1l3KAEBIGVg/Dm8H+9cfiXPynn+cu6mqh2HJ+BmyfWXqOUdmj0FUncX6ya309DMLDP8q+TH+tSKIAMrw4OvNoT98bZC3Mw9Jy/Z+aPQOBQKQBoKaOZHMdfY0/7VJTtMyBDYci0EAsBEAvE0AALD6x8CnChuzXTFOmcRlUn96TLp+iOf4dfXgSvD3h4yd3Qws/oz85gzjJwd1p0mOQgDoWH7l/ylbOPgeaTTIr5M67Ecc2z7rFcIiAMjNMAA40c/3xPpRPsfpyx4Enb4vBuwfR+GmYSg2LuTKAPBTcP85uDNt/tr+a1YwjxaZenbNDWodZhAgBxnHyA5kAGje4AL6AMAXHVtIThWPMXQvE5005uM7HsK7wPE/Q2wB3r8QYBna/nMO6oxDPqrJD7rxsSxasgDzhw/wkgRTjn3vryMgiI7ykNa9Fat24by0j318vdvyjd87+J3kh7f2E3JfZW6tFUR+ZeQilWM7yI4G2Zfg+EoR24J1f03FTh7LDAMkXwFze1s/TteWfWkvS3FuItAGxj/rVfxctT49CAjCJOAK8D8wMfSAeTf4T/WIBIgBs7BMPtmC5vcN8gnTANBlABcaXzPfslwnhaPUIYAdfbu7PfumBgDl+TJOOeuWgno4njjeOADgn7r4rc14DoRfMIixqrqnbmt8MyPQKmiYPdBYydDPvLOJboxtsu3iZc7U4EAk0CcfVBRiTlPtV/rhvg/g1/8TAgA+/9QA0C2EjTcHAKgpl7Hfp4CAGrAmDH1z8V8M8n/swe2J5pABgIDL6nQ6tjtl7B+fvAWalAsGTKAfALTszl3kgxMAAAmlmYIQeAAAeCCBrhYuDu6CHQEfqXxxGT/+62/3YGrBlrbMsG8asATQcrzxR8M3xg+rwE5fonDwdwqmkhDL7vrmj/lvYAcpbE1y+INV+u7osGnd23Kcf9qY+98N///R5C963HLc963ItWJdjwtspLXn6/MAC43ZfSGOrhAyrUp1DQAAQyocF6+GMvaJRnRs2Pnpy37s2B4OTfH43tWcFBDZ09yWsKdFCkjKMzoD1miuvg3/dfQVqVXAB91z9tDQb7vhK+w+mPnswx4DmCOfMwiA0gA8kQ5z42hPE0Q6DgCQJMzjgwCQqQoANngLAPp/+nJLgFNBVGXMA0eHFx9m9F53OlgaRWIBHxyt6kM3vo45WH49cGnUJJ+pFPDPqap9E1/d08RfBgAIKwDoAyAAgJDFRgGggfLv4Z4vRJZ5me/TelJVvfXsH6diB7aa8cc3ftO6DRTt6l06jwAgO8YTm7KcSZy4lbq+BAJgcZMBXJxyOmPkg/asBgC8EoI/k/cBAAgAdvMqJAYEsJcZ3t19/fUufe0ftMDAOTVLAUu23cIwDm3/RaFb34sYYl+b+6D1fkiLrvFXAbBjQ3TAwMknZ1a525/Ad1S759aLkM28GoXZbt/68+BE9/xP2J5tpVbL55qMsvTnx7WmNsifcHZLFgMA6F8zANDiduTEGaatHphD+2k+RN69nfvSTVmZYNCUf7paUvIAIW8B9/XxXaQr8lz4dMYXuRk9asbvOhH2YrJVGIaHr0V1TzQ3TAH2DQJAk3ztQwScWhgAYaGDH92m525qAKAMGYDbKwTNVOqCwXobrAM4QR65U/jK17EfFSL36nD8hRm8q1cLVupGtlqgB1eJ4Tdl/78RAShtOcAA5pqPsyBKLWEIQMLie8xVUYPck4QVA8i6G0DjlijsDdYBwHG+85YH7DnnfkmVgFA79Oyu8+/bP6aF67K9GQBYSfdexahdymoEWTCpIwAHEYBFwVStqOxfBlyOt3eS2dk/i1IDQNFxRR8ApOu4EMIu4tM9LJnI9eQ8TF07gCeOyzGVou2fg1VgRVt1uWHbpvc7DqUVeNPuAxlgIWsh+esNRnFSW78ICOv136+C9U+SvYK9s/4E+flL1XX978gPa06VBm4fGM+Z5YACVEkOe/KAxp1mcxdFAMxgy+L+NaiAzZMMb8fZl72SJ8AyN/VLzXsyvpesPHEI/utnX2G76xTiX6GwHS5owID168lwDkAg0It6GF5LAS5sJgmgfHZzHwBOMFFL3UBLx1QW/fyArj9pkDdwBJoHhKULAKwLAJR9sQHtBPnPYP4AKER++ss6gwjIqzMIBfVEwOp2CFQBwIiHoZoYfs1/YyLBBkwJfXigYu1dJSy7SwAoTfeh89cbcD9NsAFEnPYBwJPOhgGgSZ7+WLDE89WDpz8+R8E44Pi5MzAWDKAfq2Rsrup0z4H2JgBgx6cPf7McAO7Med4FAEMAAGtaLdBnUbOdoLLvrNWR36IGYAgARHtxKQDkEqf0gPFjwZB+ViCqm+tgchJofcF03xhUHXzfILoTH9zU1uM9ZL7ogylxTBNwDBbCIsIEoVsZAfy2FMkhBQM41l7VA36+exOJYCAAP7KcH3QvglIlLRm53LAcEY0ZavEKGcM36gMAoGuhCtgLAHApfPE6QHq7SV6/k3FgUQmODCxpxtnqX+0Jodtdw8bwZ/FZVeyHXjUa1xyL00oB/sDeynr421U/pgk/dfzTjduBygeSgLd+ypxITBYmzeGlPz/QnjX6/yDFV3q5BoBeDsRtwSF6fOeG3NN47KNfOHbmY/JRyPCeOYyjaio4Wj8cP0SQOISxTt/YgvG/E+Seuh2H1BsEgEeUExUOp7rSL4xfJu1Glyp5pfJYLwRCBEAAsG2qNgAA95JncuGFfz35EhZRPE4h7mE0SfH6FQxAjwU024CN+KbFTrKZHMDrT5ycWA4Al3N+asouUNHmgyCoBs62Wg5PLWlVYX7GC+7uMaflcpqBPud2PwToSDkl7akp/SSQGfPXzEUX+iB0YUGH7mvJcfJEBQCFO7bHxjSXtqRjN380Pj6WUyHtmFIjdTdBgIlxVLakHiavr6pkExsbElLFRW0gAIETAAK0wc/fVXgQdQRo1vh/LfsjE3g8RJ71dH2GBoDuBjDp5rLgLM4v3X4ev8OTl16O7VRgM+uyxBo7dm7lhsNNcu5ZsH397uvO8Xc/wtevMasLrI2o7kfMjNgYHDEQgGtfNH3k8g2rx71HxbPbd3TTC7/z81psBzrG8cEZjlXAaACAGQDwqwgIAMDRALB+frqDnBsD95+xo1c+ADZ8JsxtbPqljT/Se4A+QsY2PkfxFrx3ht/6c4LckVAs0mRvDwDANvB/ts6AQgDg+f/WpZbYVBsBwB4AAObZGgDY+q8Bm81zgu+76aj+6EPNv3iAdZnnWRaWxkYgvqFAkSuY8sJkbHauvQkAWCkE2IMAMFWAyeOdPALAZODAv7s5RO6WNDquZA4ufmp81+y4LbnCmkABGiC65i877lQxVei7QiQUGN5jgR9OcJnimS4YwUdO+Ogoz01tP0LARzv2wG/GvMG5ufc1vHCK2bXEDzTxs80cAswPopqpelj/8hoSPrQJ5WiTnTh5BMjPF9isGAzOko7DBc5Lgejkq/cM73joQgUAReFisxI9yJRnhQO7gI1178RNbd6J7zgKhQ3TIfynYEMr3f/pa8Kb8xhQxveff38XJrNBfBlnoR1pz4dRkJ6QW3B927QQlqveAJx/S1y2fW/X
xreAD45Z8OxJFqVVlsO5bfZAV/8PQyyHAFA4uWlcbQAATt3zD66//Oao75f3zz2CD7ybh3b8hdqy8BMVGAKY2tr64zi1gIxk9frDu+8eOgF46tDvKQ3LkA5Wjs95EP61hNINrxL2T4fuJgMAkAEASNcfAIBIA8D6m6I2yMWPNbQ0YJHnKUvTWFFeC4Koqo3XgZDNMyDQ09n4ZubgbgNmOnE1AAgcxDvV0jU5OI4Tfjbe2UkRQATQOXUKAEJxAS5eFqYxOgDAIgDAlJwSxvw7nY6cL3TzrrwQmPVz5s0jHyvQ5WKYJwKelGELCZ+ZawVx+QAmys9w/uqrF40Lmj1wYFx54Dn9BMi3m3aHY+uh9fjggC7UvaENfVr2QW3yn3VlQqs1/gWZ3fVzYP2wA1zo2QwxG6+eYL5CnsUCVebbRct0KNK/wUYKDJEhf/brXeNxjFPMeRX1lFjRwl+/MLti3uIxrHP3f/lZ9+rJA7iTlEaV+adpq4V1YSi9p5J6ct/KHnAWoBPfzCfZiY3ux2zj82e7APAkOUtbRW7hI1/43Ni5iwwAAM4uA31HAOAVBiADiD1//aOxDh3ct88YAGaod3nMAQocikifvrZ9vA1wJiMJHnCh/Al5avg3oCc9Wq9TcPODT0dUlArHvPUMs3sGf/v9lCIAFC5fDgDZRguBtjXMR79DBXA9RdPJqk+eXi3glqhK5YJ/e3OODJUB7CR7wI+Bw8ZHP/PGbPUlgOQyKAL3VKeTn+KZyM1QIIkFg3kGALDYgbBMFxB2TmkAgF9Eb2hPubq4v2rsbUabaAbgMYHpAWbKCsQv55Cvty9+8qnBNLw/Ok6ulMCmbY86k1X8l2r11+4fX+GFb3xAtmj9wgksC0hXars/IGNOlrYkRgAQAGRCXK4M4F+aX+/BCmXGwQD6AMA1AGDpYvVmLRVYHmmyHlju//HKqfsnm43TYu+nr5ocRJN8cFjh7LPEhxCwcgFuAR+li208b6F+z8rvoNrkTghXvZgmbMMkqEmeP9f98AvE91xuR9zXtd6O26MGPQCA2FT4phS8BwDM26QpPk8FhH1ZaafG9vUjcBucEyZAAf/23bF9C2qgHsfccugpAIBep5kPWQDRuMJyVOoNTjzqAYDd6udAKgDY5GSkBnmM2hB7e17kmD45oJAtG9tgoy/x6vTZTU3CWBEAntwj81PSjUxVblCNnZ13p/jU/FRwpIPGvRhnU9r3wz8XEOpmeC2AAKDJfwf/WgHAIg+qed5YTSiBFubaerGkW3AskWG6rULObx/I181d6PrkL46FonDiRGn2AxFALKoP0OUWM3Xv+c1P36zU/eyZZbaEAICjyOzUHbvNZeCDHUPwmeQ/eMiEXrvI2FS5DAAwSugCAJfYPiONedf+FUIX8y+231zla3ww/tWBK4aNNMi45ztpykLb0nlf1y4Er95bAwCEM8lfyCoUeK9SohXXaXZ8OEbxgB+B3ZsER+yOn+j/yuESB9jHLQCAbim4z1oRAoDaAABsn7i3/9mPUNtxYqrS2ECrz8H8o8DBynJKZ8JHyXYyfAC4mVFAAM8/9kj3IUmDeMLirsBHIKpkycnlAKB84Gac9UIgG+HC2+Rz4AbZlqWOyygoAZbGY+5TmGtmrUsL7PZN8d+VGcAYmHDRsiaDSbD/SW28k4gA3P3b1Dx4/I481WF8qmf/PQCYMpxgamoKicG8Jgd20G3tMxm4HR3ds8rmWaaL2zMdAbCz3Xzdm8ebAy9zxxUF9sySvGUb4+81HEEGDDD98PtDooAXyMdvDXrlE+Sfo0CP3G7ZmBCRPCjcKQSAHCiLJA+1Z0/A2kXGi0Q/0e4BgO5aqJNgDNvXRE6qR3eYIvGMedg72T9D3lz1q7y7oyf/OzR2HEk9vADty59Vrdfr4a8PrWz/fyAEUw04n2sTHnLwJPaB+4+kMW/bH1TSw0npMSUdBIBuDoS5GgC8zTKAvyvAT55wTSbB/GO9obZgHk3KZCH8zVYM/5k7/gbYV5Lkp3szsbX8vusjAIDl3bTkS96j6+Dc1KniH4AAZVsIAGpzAEDePygcx8buAkCAQKv8vvpjeWDy8uYyoCtWAu7YY8tOy9Kv/k0OUFOAwOUQB/zNmD1XaOqdU6eMs+cM7/tEIVtYzDdlEgOB6wbdmX7WpDXpTNmObS4FwFp8VRUB4RMC/9Urc2RHcyUFeL3M7cimFOXvWX+megZAr9/gw6jy9VsmNC/f+eYAn3qvfRtegVTTSCEEEoHE5qSIdRDw9q+sgKDrOKaw9Qvo2DBVBIDCxYeNANp574v7ppGEf7q5qmN+8kDv7qLRPkpTJ+Khby87fkMAwvC3q/CfP+BruLAelj4bSr/QRnMfhMARcpucCfH0gcYgAGAZiHRAZN2oSXdtHgoAkEMUe4CoMhYYe4DzxwLIVGBhGQ3h+B/dqulfjYMHPU8cawwAQGrzVPd7Lj36m8ZS+XFKaQsBoAsBAADgDjcNAEQB4HFK+4ffVX/PK2ldHdhc19MVAGDX+Bj4b1RcF+m/ZfV6c7kdfA9w5MgRMG6VIwyc6gEAVvtg5U/QmpqygQHoQnVj/Zae5x0AeXWcAlVDl9EqYM201I9beX7pU7JKB8dm+yWggBan+KTI9/s9h7X5YxHMyTU8+Gg2sODmelRplrwbnxv4Xe+Rf8YiCEt/d9t1c+kWbudU5xTPF7N0atfsri9+MP6DH4yDfeMlyCKXAACdqpwBAcCNDHjAvyHJ0Q9FuG9IDz92re/d/xIHFAMDoCXeCvgDxm/aTtWT+qplThPkaYU8lvrDyJE2yWk1KWNHkxufH3x+sH/K700dFAJANcAaoBoBQGwaAMAA3EiGSmAlfKFvgivzp2UJ8E+2cD3zxht7e9sLAOAKYSN4g+Ldv2NQfh0CKQ7y534vBLJxcuymAeCoDxJnVPVLLLsKgASgPPZ/kOECAASgbtGRU+i9p/4WBLV+b+7J+al5d949MjX1R7ezaLJ/8o9HtLqf4kD89f2kfjzc7+mrbT+Yn2+58JktTeP0fNOEIv/H1h7+mY8/v0b35hOMSXx+yfyl8mMpFj5CDddQ56ePau91e+ZcIK+Lz/q/qd3+z0EUTer8ByDAlMuLI1MuZkByCXTPve3bP9t4MYVxD8sxiikGAMB2NXZA9AC/zPWgdRP34EtyvPg4116b6/Ls1JKh5/eJT09+Dxz8X8i/rgoARzOc1+o/PIxKOQSAQBTY6FTw2Ht6AL6eIr+nZeZnReRE3QDIAECMM6w291NPYg9Ahg9hfEymuGmRM1M/CgFAnf6WPLlV5r+sRh5DAGA++CIr8e7ZNkA8sA4CATB3Wk6/Er4LAMnm5PdkVCu8krGBk/fMX0savtFutofMAM6PSQhdHRec+JQ7P9CcH7jwPAQEEAVMTd3WkUf+eOQIOnr3jxI4wRF3fh57hgTo7wdBA+8PwYFCUOAGOMTGgCPer+AFGb9y7rPnUc5XrmUAds3GEbU90zct16jmgMm15z81mzqZ+Mgbb7wl2dHGxHUA4Jx4dXevrPIEEADHvIQMdAFOPgWBQOf/396XftdRXPvKsuQJYkwgCeRmuCtr3Xvf+/LWe/etN30qdXWdrp5Oz336DNI5Go5kS55kYxt5wgZbDIaAMUMMGEwYbEMY7QAOQ/Kvvb2r+oyaB0sk6Z0sMLYlnV1V+7fnvQXw6VqjJA87lkyO+l+N0QIAHuHPZadWDsOHVOUgMWJRKk5QS8MAp55a5gM4y8wwh2UGzdu3muwrrtu38Ncex5E+efrHz9YpQnpSN2LR4qv6zLo9ONkOABYCtIbDWVgap48BAPx1AADLDD1TlE3YTNO4SlPPEYup8ta5NVQ6L8MLKLR1GRbIlK/7uJQVtNHD7WoHAADr2fQY9F/cLD0CVy8AADZaSURBVASzw5zm+2sEgAKZ9rwB0JdUXn3z/sUT0OnsWh2geVyAhFWTmll2QGWbHat5pTkPYo7RyN2gAc0ySD12DJbBNQCtP9T+d1O3
wahhLKCGk3w14cTjRm8FB4PonxTfEYNv3n13Yc1crIzbhjGg6p0CkD4BMIH6FuNODB0iB67rEUgg028tFS+ePLKHtyYLfU4ecoy6BADshChXEQBQux+qqobZaFrGmAcXC1RwUeFMXBWtTkNC/Rsm45HKE00Gbm2sFEf5x4k/Y8sTAMUIHU2xFL395lP2S0pweRFM6z9wJYpObl0fJxkAgJo2GDMAAJq9a7Lt428lX0QSADzPTwMgcNNlh68ZAI5XdhpGzg/EsQF8NngXAOAq1ulihWwQFcg3TGfY2anY4/v3d/zJQfx0EZMAkJIa5kJshiqt6WeeC4cGQuY2r7/Fv+Lq9q7CWr27uQCwPanWkkNgvx7iNfQBuoVaTOx0mlSvi1Dh3L+XGzLAaTCroBgN8xD2BCeJXOkjwv50WlT6bH1+8UEWReKGBu6DUaI5BxBYkeIuKACFzz8HVb51x0tXbOGWcb10ascSxzVGnmZq4+8MfvirnzuNTgiMYdS5VhPlUNxUa+Vy2TBSFADzBowZHlcTrYaekJkmDx3D02L4I1HWqEr1T/Uz36DsPLM8qdz6N+qZA1QvdTOP8g8qoI/sX4ydXewkWadhoQgAGuWiCiKc6nqmB1UdAcDxnFaqPgWAVTRjt3NwEKdR0fT9C7UvCWdIKdG3W7eSjQOAadWKhQXHOgMvwD8AlAQAkQURiWCwAEK2NgD4r2Nbp8ELN+y8uPrOB+Aq9Cr5JVlnAJg8iuV91SQxDbDspQkwFwIGGoHBVoxwHt1fzhm1GprG2Lwmen0TLN/DsbH2N0L8l2wU/7JwSTe8ARBeS+9gv4RDBKNS0LOoeuvtRasRUweRzfIlen4JYegvfPaG2jAqt5EHcBOBzGMIyMNUIEh7UqvNYLSjXpcAUDuUsCiOwTOAU5PjE1D8vSHwALiwAFRRGmRHgHy7Tsk4/zJD4OQL08gZuhXoSqf0B0GgKDT/cqGwWFDzs13rlxgjJ1WfYomy6vtnnni3UwD8CAEAVANvmgCqkeMcAGANYzmLY29dBfuvLF5/g21JJfifOn2vMgALAICtqNgGrdJvOx4SAqDdAIC4GQQx1wwABfKdCQJWzisdlo8gF7zo22tffDbXAtgJWgwbeUwuXPz6fDZAu1Mw7286YrhHrlwDCyCuotxoaC3zWMSwKX36Bik8v6yPd0wzBoYYasCuEwiCqOT2LBQBHCWzP//516EZhgkTwUOmj5T0rWRJE+CKugfOHeMA2wYfQC2eFjCi8wOaXSQ567VaOrgU7AAJAHtR/GtlJ5e2TjpgADmOGfoMvANsbRKWD71+CrvKl307leKJqzljgEVBh/Aj84GrBMqxnmUo7hXSowtGU2Ypw0Uxqu3b0x05GxAAjsWcONENDSQJAbEAAMuig2sAnXMYhFHdJuy5SMA84p8bzxaKmwIAQfef/AIBgAIANIOgWAcCAAD8ryFPcZPchgeV091O8UcAdF3LYuvAVecLmiTXdoIaS6rVmUPg2AoEaJN/L7ew/OckpdKPiTMzGQJ9WMXcIPjPBs41VEUQn86+s8yHuZX0UcPLGXG+U/qFAohK1vlFlpu+irsERNRRuN++mw+sqaX2BxYLJ1V2W0QAjxLyO0csQGltKBTDkeFITDTxsTQKyKzVDpkJR7t/qGH8DOH8JA76X+MsUcEKQdZB/f/xJjmykrrtHYVznjPgqZbbhX04TAxswC/IEhn+0eJqHvpCv39GxQZl3AUXX73WpnwKxbOcSgsglzQQgDED/gMEIBpcvcj1+EPgAAZBynwgAQAxwLVcuufe7P5b8NNMAQCIEg6389ifJU/auCXC9zwJALJmUQKAsnoA6CdvhTiBPd/59gX+uXpg904OrjMAFMldDSPZM9X7q2atCghg7m5LBBhtScGB9LmnEl92cFdkLjfQFH/Q+DkDHAkOso+aMxFx8EifPrV92Vpwa+FjDVeQKq7SfAIpuXpJmVpMd9xnK7qsO8IKXGbnXXfpeNQk+akav7alt/8mQMDvjI6EJrBcR6Ev14fqzeKGuolBUKf+Q8cyQywbSFIA0HiClg9oyNdH/3NlJmtl9LSf83Kh7ZZamj+QUqCAWvjqXuy/Li6EzYXCFE4nwPYi3Mr4WcuEK5CzHF2AEM5EloAhBAAAYIGEsnoAKFYuGo6XU/MlEfEMWvLvgkxY6vcbqP8FAKgWAAB4AI+PzgEA7G5FAPBlGRjyX14rAByt7MHa/8htvf0m/9hGux5NkD2dVt6nnFVNE8S/OoMZbxEEGGqq+VwTAFC0U20vzWDu1MwBDAWKnLkcJWSi0Wx6jjHkmKJ5DxDA3rUCu7QCBkAZd3DkXaH0GwcA/8SoSLTIARSKt9RYCWhoaDHWzyRKHh6NdXipHzlK3mBxksQ7ex8wPZT/jhAI+gHOD6D7G1CHvJad9synyHvWxESzMgIAx8QgMs6ujq78yb0H9o/nK/k2yU81IAU4uHwvXjmdXeB6CmQcmzdo5NvY3mSOtuR0+zRLAcBJAYA3AcCyVg0AFcJyRs4E9ju0P77/gCrs1r1Y/b3Y0Yyruo0A0K1HEADEOIihnOf7bQCgMZzkvtofOFjs0cAA8IM5tw/yTy1/dj3477QAdsBbBdV///3VOxgEwPLX+jxmPxYFiuiXCBLU6ziapMxNp/xDXc4ONmU1UC4nEgSAFpi/Rfk/+bSYdrhsZXQQDQA/n0eZl/9vKIDIogcXGwQD3nyMc0QjtAIo53mUGl1ZQgWPPnoNlw5pLCkL9d9hADSyG6m8pwtMOkMkOVEwUBMzC3CmOTZKqsxWfdbbv/KI1cea5zlhlHc7bh8Js+FfjBXvhZpjt54vLCAAkQAAZtm+Zvz8J8Wm2bRFWMAUt1c1AAAgwBhKfAAAZbUAMEg+MTzDUSfcjuefB3JtXT2ztUI2FgBKop3DokpP9598YSvAPwf+eQcAsngtAEDuGuAAKaV81+XD8wc7bPrCevDfycpropyXq/fHHKX7EEryHB04NATGb7kmpvdg9Y/whHmtqpXRGEaVWJayk0sjA0L9o/0f/36UHFnJiV9WfWMgVCbmHEAAKvXgooYEePOYssFKuBAMEVuoTWupTZFjcAQ0jkPEPmy+dLoKm+ZAYVfmQ0xOkgiQ8DI2EGiaHYFT2PvBam6HGuBHqvm5D4DalvLiPVJzfN7+0iKczbiuojGj6jib+qmm/imSXhALWwKAmOcqUcBwwPjRVx0Fr5BzPvc8LZ9vQ7+8JJuqZy6TDfUAgE7QGMehR8pb3Yd2kCpoZiIAJC0AdAAArGC1hUBFsksDSMEn3ME//MNF+a+sC/8dAPCcGMFXq4qBfqj9zVq9SwcK9Q+GL3YByslEQv7rPK2JcxyvoRjTHKFjcl9WALLRGyuZXVIg+6fseMCgbQcgr3/CpZYdXSSLhfSOkF0Yd1dK8DWq44UKqlFlaonW8SJ5LaYq4xrDYh5Qv50AsGg+BJwhAQDlFAE4lgknsR7oSS9I1BMrVYRjO87GiaP5wUi+iyaoaimvkMo9AYAzzD/VVZj5KBGTmQbHFebbEQJAzPZMTrYO7XaktAFAOtKde2sDAFKZtjWjrAzPEf8JjDi+R74nG006i8D31pXznZuYC4VfWIL/gYEG/xIAQlzo4a46B/JGHA6o2M/Vdf2A/779HlmXJu82APiDGAYMADCDvfk8nQfYZeGCOw/eQY2rM7IUpm5gJZADAJDwOK4ZaWwM5EaGDnKiE46xN3698wNCVhK1LZLCOKWewZRhYfQ1rx/k3wa8fW/xUvox8iom3hUlcEcsS9E0PR8EJf0gWeKrXsMRRizkSc00UgNgMQBoa5UC1e8MyIWm0kFyjISxCFejrSYcf4R8ovqe5uvD3fKfB/kvHTt3j3LggzbtXrLSX7y7ZTt5n0wrlFEBAP5rbX+lSP4EYgECYLYBAJDnoA9srVID7jhykgL/9r7Oyxf8g/wfJJUNl//LCs5zsKy+rp99gPyihPyHCABhEwARAOxVA8DYkT/a
fIBbc/Afnr/K4+vrxH9Pe9LhNTnOa0aNZ3itXi8bQ52JfrRv71T5nTsyt4fyX8ap4c6QWSvjCFEnl8u1GQAYK+Sqaqk7t6zcACq8dCbSwzKj+7oOYMT1LX3XY0sZQEUyrYLBpuBct+HhEZ3RwC1ZBxcvPBwtPs2wlgsnlGuGk44wHFjSB5D1ATWMgRoNBMCyYeaDblR6V7G6sVA8Ms1A/6tz5H/Y5lbpxXv1yAeL1/WD3dVFo2QLv/v6s9OWGGVE9dfuXms7/gK5qOBmdwSAxuTqJgDQVVoABXKK2o7Gh+fiH7Pp9DmyCVT5QlajdAFA4Tc7vnIjHIE0gCtM08H1YAF6AAD6KgEA+LdZLrSDbv6HXUbZ65+sF0897Smw34txLrwaAwCUG7OA2hJ/5brJ+R1eBXgwsSHAKAMCCCUp6mXw9eOuulRxOuUhAzcC6sr0T8hk/+TKdOAOcjHSNZOxeeSf0l1LZxK2FiQAKIHtDucnhkFvKnnl7BJ6c5DsSRFAEx3R3W5+x3nUU+8oZwDeY4mgBAAxujiErzdAAKxAP7YKsC6Q4hnmhX4y0lAAExPpAwA+wP8/UFmYhTWmAd+z7+s+pSfIbY1ftSOwf7Er6791fcUpu4TNmgacRBg2hhaHDprA0eqCgAXy/TfMCA236/rBEvBta/oIGdt4+S+SA/MCwAHynu7iICBjAFe4mykEJAIAItddnfyPAf6bmt7ifwIpP5z3I+tMz7rx3w4Ag1eZ8P5xol9SxzW9Hd6/YZadMp+ZuV9VseIVk3/1dhchh31BqQWQw0JADath9LdxvdqKP+4YuYBr0Rkf7rKAJgI/stUHB5cq6SHHyTdibGIQSSN6YiSwqaIcXuKzFIkPRgvD9B3HGOeC+h/Ow2mYARgRxYanoUYZBMYBNDgBFisl/dgTlZXf/+SU6oS+idglPrwg+MWwDd/yxUU6AAprjA0dKX6UfDAnwbSdPM210FcAUiP6WLEj/4DogL1AtjeQ81qbC8whz2QqOGGDq3n/l6c0I/HUffmRTvl3E9WarpCtZDMA4C0dZwGVugAAXCCmYLuygwBQTvEPLCAcXGDl3cpq+D8w5Xuh2a7+8A2A/udUnyLr5/71tF3jp9VYuAAJx3kAuVy7/IuMNwg2ToSb0WtyOr3RKhEYAInHpHcqAWJ6uwaQoFE90s8VD6z4rN9XbJAfFIDOB6Bwy2bnKksfgAAADALY+YlG8MSy6YNLvZ0dDAFAM8GGS8oLF0Ln4IE3s4GJFic1UPnyv+TiClMrAwMqAsCKLYBnyHNTNuhPQwEBANwX0g//yo+MMB/1/4Iy/u7kwpU8y6Qn/nD3o7kZ5j+TsbsJ13Vq6fREJ0OTO7ZwEACqghHotRZ3mYAGPg5+GF3F+//+K83zjXDfMPDddv0jgQb6//iGx/8bT+oxih2YfZ2x8ydIL7OAf4bFsunqBoQAAADwAPPBauT/+3HucSNs2n958Qryw4om5H/9+O8AAOkBJKKy1en0/uui9b9m1qp71Vjn4tfS+s/hiy8bvtjmZaSNc+IdlAEAxCDs78iBlcr/Uwo1NBsFoFP+dU1X2XvLOYDj5IyNAGBbw26aRwBtQv+0yCA+efg49TtOsMdXAxabBY9doT/HbHUJGUmiJgAYngCAdHeFGaIFoFqKvuJ4ffHIO2eoF6oGGIAgAEL2hQcwkudMWSz/h4vH/Vv3QD5G/9pPyKdXVdGVfaJjCNnz5HCCAhD5qQA0KOeF3FZcfRXvvzDOPGYaI8OC+Zb8KyHV6X6ySVR45uUzehC4XRbA0e+32AgALf6Ffgw9L0yskqvPrtQrk/yroZHvMn+HLSn/60g9bUL3qRhlgPMtyrXy0JwG4Dra/dUZNVLfVmuaBohQblx1ommxhoMynIGm+AMNOZoAgDdXOLi9Ql5SdINTk3ZagG6ehhHb8uqyHngKAJRNiBqgtIdMv7gEGA1WrmDOktfKjiksgKF5Qv8/1IfksFRp72CZcwIGQ9o4nO6uMrH+iVoKXbEFUCDvCfij+1D3tzTgCOB/oDy82Jfuuss5nV2jh1ic26s4ulM4F6+JiXiv3fhysAMANFVXbcyCDTheY30PAoCWUMW1T60QkODnTNnlWPPA4QXu2+Sfhha1v+gpbBYC7ICLKbn50x0XCvz7FGOAWhsAlsvgITqapisujVbKf2XHuG2oidFl/uaHbc3CUpY2/uXM1uLWdQGAXXKnT82sw9vtngMi0ntGDcdhAgCgwcuTRsmvycJYAICWCoAnl3g5Oa7h3O83yYpA+3ilX1FMPzLt4ebtSw2uapR/vUwHSACAbvnKCIo/7uLBeSr3vbWEC1AkR2IAAB+be8zWOoNOOPxhd73uDLTmBCRVFcOAaWNEY3+VBwBg66VohRZAcT95+RuUf7tT/t0Jaloo/wcWDv+dTDi4nfG19bcB2Kek+IexAydxIpbf3/79R8lHIc54pcIDSvdWeBIANFvJ029W5rF/SW5M2aHte27r+iWpoUKnLz1LNo22ku+oks93ugCj5JqvI/8G8N+2ugccZC0EvLDOrHhq/QnblPx3pT80S/9qIXOisHYAuIIz19WqWc4ZhpPrkn9R457wGAAgfjuGX+Hgi5RCpuks9QAas0JwiYWTw6mQivVicf+KFADp00NGy3brAEQDQMnnVNtCji5PvQEAqJESq8PwpSUxfFTXby1dO1Ik78RgAjDw4A3HnG8cCthCh0xH7ktDu8goq4nKEl7FEeLoEjU22DkGCIAeWMdWNLUGROtl3fQpyv/ESBv+5VmoWCD/xxdJ4VGq+HE+4r2D61wmX3wd1y+OkVOYCHi1k6H9jFliVUjaCtaAgJzDcXm1NV5YmQV0A/Rf9/vH8jffL+GesTYBuHFkf3HHkcKBYqX/J7/ZCAQY2z+lu3MAoDfGEIhteANN/ENCAMBFsOMrUgC/IYUeGlJmzOFf89Ga7Hgqj8XToNpKv47OkVXWBXQDAFVjXODXFfwWnn5ZjAGtgrWnq2IQXpN831dE9aMo/8Fi4RQGclz1dZC++waXb5NWyI7TVkIjQ8h/s/kFfKnQt8Mty05zYRDQing+H+AiXlud/mRZOFkkf+EqixkH+XW8eZIADjhId+pyWDDWQJbrNbWqc87AIJJY2UAAxwMPiML9XCE7VsB+sUfRGNr/+VQBIvuKq2g8sBa1/8fIpyFTtNhVdNZ/bzplx8gui0YdPvAgOcot3O/OTHQAh5wmBuTAAGRKXlmRC/Q9OXCMhjYH+Xcb9x/g9VtgTajjHe/8sspxQB8SZy9vRGSwQr4Do74rCPgSUyyxK80YaJd/LzcQhn7JVY5VKiv5CZVXlCTym/LfmIBAyyqGkzqQlzxiqaXAtairfPcWuAZH1ggAjO0FAKjNLX6R/T9VsQlQ1aNI52Fq/AsCyzzCSaLM8XJtBGCgRT4NAuX08n2ACrlQUmjJ9uyRtAcKu59LQaCGKjO2LP9dowug+NYwTmxn7PXljsYZLG7fIgoBRFXT0Dzyf+eOWR8SwxGxDNIo16vVvZTz2FTLKd9DUgAc0ADMVoLSL4r/sWzz5/99/7hlW7Fnte4f2+Fd24hdy3148c9OXrfE15QOHrhnMnBOt99r78MdLNzWAhuH4Pqi+avZKQ0CoGm+nlfc2WJh+e/x8jHKotBzR9xG6AaHnwUxuNP2451C/qyuaXJQkE+VpzYoNfBdELx5uZ1/Mui76AGE3Mt5ThvlBsAE1N0VFW33kJ5XFNwqBvy38A+evx9GlvXbTmeqULjuBtQN7BIOTLi09iAgJsD2qtzpHvQjbxTngeNiL1zImZiAAOUtDwkI0FRNAbMZFKdnDLQjALyAiDEQ4KkPln87L7u6FWg5mu8Y/6UkGqXJaytogKyQb3RbHXEtm7PbsxUytkxHrJ98pFVVVq3JfucuBPjhTrWK+l+2RIhqaFPlbzM+w1mEdVCt9w9eAhwNi/LKm6RnmR/6GUIeBzOee8pIavkA+OEZ+KEOVsCTSwBp0RKz
Iqx4xz0rlK306DZ9uaMWHjAefMeYqQNOJ/4PlHmiuq51dpll+/hNf/E4YInnuXkx81ASeJEaK1nWsa7rPxBRcItLlsKYq+/YGACoXAZrvPM6t1AXp05yW8h/+/PPaVpcUtwHl3kbyMB3x6huGcB/kOIfjj8MrNBXrNJvLxc6feXDemnCogrNCx157uD1I2sAgCfIXcZFM0A5N18DMBa7c2wRALOrxAAAQnN3KP4VJ0zBESiRaeYGOmIHA4aKnfiB8v5oYVkyS4rjgUqpl9Pd9hGAJYpd9fYu8sTyL/nfyLjO8vlIZXtwAve7y8943diSsLiamM6c3F/OvANu0CFZ6Cj8f/D0cTUyLknRuWG0Xr9oonQ0NVaB/dnlPM5RRPeD48C+4ZXyYDiI0ZeCKM6FDdyzg0sZUjswTW2xXZV7VihXLDxi0UL7Uowrfl7HVi8Fh5d04j/4ALEdKG8WlzO5QLyQJym31VzZDdIpmGIStsJCWoqCY93cV6ieZyY2J+ZL+oUNsgAKffl854HYeUXFVQl+TgyQarE/MBAmPmjoF5cFAGK+youWGoEiycN1B6UmBsZlO7DcVwrd2YLzVpAfoWGMmyZVUMFPjw2uHgDI5BO/Biset4IuDABcFLlHQWSGoRjzV9PCRDUoeA5sb2xoc0JmWqThLJ5ocMnbwUVZoz2vUN/WsAe6OQUb7l/3y76WTFdWVubaM26D6Exf7wetvpLO+Q/JbdzrwzsjgAhtOTkT3MjJmWACAupGnOgqw3XJZpL2DrRegBEzDg7suRtLvgDM5wy+/CT1KcuFQdBEP1x/lJiRawXHlp6kADoBjKU3rtzbUVnfKocrLQtg/xtYB6uCr+MZXhf7AzgIwnVLLywj9gJ/46mPFTVkWo7lcQqwHAOP/fe4Y5e6PXPu8DwuPrJNTQvygf7+hlUH9eVPt/7jCPmpNYL90WoJk19tFoBwGH0O0P3wcoAVPv1L3wVw/36O59usHwvgX4N/5+fyX7QUrG0xQy3BEUx3V3PrPe3RzLssqeJse2cuAAylc75CVPm+HiRhs+nLBkfP3quCAHBvTr9cjvk8yJeC2eWYPw++CKauauT85hoMXMMU+WVTM/iFFSqq81OJ7trjje+9AjpK9ojZ3x1lzg7W/ohNSGbOqarlARnoNByMimAFtVrlptOBAPiFSWLqIM7vFApLqr/e2Y8tlcehx5TWCgCAv9j0A0V/5Yujy+C6cmEqOnnPA2F9TRVYHHvqOihA3Y59F0didilAsIENDVTZx0smAoH/Dx5RLK4lhhEFwLYU/ojqlIe2Qk9+cWHui7F0MRzDABN4w1wAFJm+4bYP8dLVvEtBXwSqUzbaECBVgH4IUvzxkgoAtN/2i4rFfGZ4NGi/fz3BJe+lF/8294sO4+7HPG7YQivxk1Vy05Hs5QmrloeG5rcAsLpNFP+ErBSZDflnMeCzHqmRxpPc3PkZBtPoSBDovUvt5uy98rBih4aWM8CpAfnH+aER/AK8Dc0zes+v7H4L5FueKNMXL69mc/jz5Hai8Vqr0SEnRgPVcOv5IbSPjBneaHs0Yo7LTdXYZNzx2hEgZd+AF+Au1YP0PPnzp5Zlc03LlXWltQAssmwzBHco6HtrmWy/c5sUn7/nOvDN9DYOkMN2ybV06lu6oYn377S//wEj9JJACZbiv0D+8olrMS00cprS4B/H7Om+AerAvjivytBxNyquZXXzrnV+A+uD+x5ufu63XlfAA2KaruAoHOwE65ABj4H6toLzSzgBwP8uBQctmQPwXOTyL4GCFsPNwNZ8C6C+JLgcIG/jLJJIp1dWNyCsHQCe+cNHfpJUa/N4APjaxdq/hx7o7X3grxrTmZbIyQdUiwRYM0M1vC720XIu+74yErhTZEdhEfj/yx8Bw5gPTnQCsC+FH3egg/nHNOdn21eoxouDPa9rFt2+ygueJLfBqqq3un3rP9Qd587MTPWQNI/qVTOteOBMGAB7a6ba2IrYoQIMLdHBn/vj4r7v4Mlxi/p+OAQ+k1z/KeGPaoaNOYA+svximns/KbdCTjeMxv1ToK903aaWoWkgAJ7XCQDAf852S6WTC2ZgRYZg28ljAH8crp/p6QY48QBiI7Qs9e4J8u6zX84DAAoOR4vykb7BAEBSeRysbD1D85atJrYCdniIL8DrrB0LmWcrwSv/ZUEEKKb3D8+fhbkBH3fHpEQjhH8lUvpenqeW9ksybpUmRHMGzpzccby4VgB4lGzzcaKRMQ8ADIkWF+MhgTLbdmq+CliBAKAyhqaabjuMSf4bty//6ZkaYzjU5JH5SxUKx0FFf78fxZ8lXs5gVOzQjeQuVD9ktmb8jpDPV1bo1F+ZTSL9xqqHpvST3lrSDGmKWR915879M3fMujyRuilcgCFTZZThYnRDxRkiYpFIOwDkPMOneimvvPY/KvNd0Bi2NR0gj1s2NtDnysyWO4TlAaD1X9KDvstk/3Llv7ihfTI3LFBAoH6o5Wl+igAdOiCX07gBclo6OTgfAjwzhoGdA9cVhWlcg79sw/UDAkj+bc2kbqS+N+8atTFyVlfyLoJAHkwB6/1N6BAqkBNUKamqr+omB/MZTsAwuopHEt+Az/hKZf5dcIL/wlkFnH+uObkQF2e2ADAx4kC3gm/n298xVjhoKXlFoAVooFOrHBDZ05UD38k4P1SfpwpAAMBuMrptdHQbKewMAShQ/v0oFls7I0+jXL6A1hSd3JDJgiDUbBbk88Ej75PuPQ6F/QLYeh4H9Qfqf8DDHVqNJeiUMs2nzPyXXvL5Sq2bMcJs5foansQ2sqU5EDVnOHAmP/xg3s/LRmvjubAARP+0ulc1RBtlrYP/HPhKlhIOxRIBQAI63ZHCESHVPd8qVqyFmjGAU2SZ4F+Iv8o5PGzllT7y46TBsQ+opSogqBFcvwrKQwvbVUDOC21XMXxfQ09910vd118o4O2/9Na3FtiTnHsDYq+W3eSfa/Dl0TiZ33goFM5GgZB/nJGsKOc3HgC2krfAvKeqb+umbzOGItGOAHAAaBn5GnzIV94/Sr6vzMf/y32lks184N/z1bjt+fshB72ovDn/ARTIQcsNpLWgap+SSbJ2ACA3Sa9W5bXOKGD62CUAHJXG19Etf5VRQJwPgbP3vFDHUXr4AqQEOJ6YhzcxMQEIQFUr7yr6YTACCpU2wsTVt33vge+j4fsXE7RteQI2LtVFE3jLKoxacOLt8afIGlanF3/ZiyPBpPznjGrth9odnADuNCwiOfjM13GAiqqWeaTGKQJIAMBWWLD9sYLTUXE4qXLyT4Qcb1TFFiviV4P39T2iq8B+aKC1zDEP2zgA349ceF8Pb7KUL7K4lZwslRScB049P1Ib9y8fgBcyquSHJ/YpBjCFCEAfE9cvv/R4k38lUgH9QoQ/3CbS4D+KNTVwLWvB1ucCuQ56U3FFoQT4IBc2HACK5AVwbiybgfwz5N8HBBAHgNMwjdC3LTc/7BomOMHA/1nJf0Fef8r/xb6SRRn3uXj+cADAvrx/NfH1APj/eCE37MIUDoeWizb9a6vdkdTTsv+B/nP0z3/VeCIr3TuTAJ7TAgAxI0pEAWkJM5DwAEIFU0GoA4QVWAYfgVoKDnPGHlYTQCIAX/FsVyjz3JMvKjbHoWI5nKakcT8WDwDPAKdJ2dqWPeTDFQc3xsifqHthbUMTtpHd6TQQ+GzmzKFD1Wq1PuS0xURB/kMd9XQ1Nri+V0wR0YQXZJRDrka4yRgRIM/RsdUDxT55q+NHzF7/+Ekahx5IiyfsBVyfjPwj+zGjQclSXjxBKoUfpwEwRj4bxwSASm0D7QAUAIkABjx+agVykt++fBjGtJR3qX3wcCf/Z998Eqw8HCOCgdWwuT1aXL+qgMo4dvrG4EI//QWQf5EsxqiJ+sfvN/qYKmQWS1zgaUemsINi1jCCsGIGFxnjEYxMhB6ORUD+H+z4BrfOvvmiZXMxRUs8/yQFQEQA5tNAsY71jc1f+1UA+YdviXTm1quz
q+8A7+mIRcG3ualpvNY1DEwAgLAABlMAOHpTAAANUAJonOMuXIOtpkYQvH+cH69LBHCxVgHwQCnBKY1/NT4+PjU1NT7++LHHxynGfZ3UXsYpWmJ6MJ6ADfqDsqt/2U+OrgKZ/0T/VlljLdy2o7vTnSgA57UZnJKEFUAd8m9iwGqmysva2xFV0QRAGwDHI6uq8OQs3GaXH1GHQoRqyuwzU2fxm18mj40D9zHTjIbDPCT498VIBttWY4oFcMd6bmyy/icf3V1gknORfGCBhWKrNjMiFxdmqdIIDkPchJTyjggw7BscVLVrxXR8/KBMYE19dexxS2WakfpLTsp+igCMAWAqpZ79C3vfL6DzjdbH9afef//9HWRD14QJI+Yda8IF+bdVg7oWKGLg3xd+sebH4vUrJYTA4WHmhGpkgamAz/+c5P/xY8fgNxr855r8y/ePZRWAHzhLZN4j+LJywSq5iBSzTxVWkenuAoAnSC8/LMNHk+RrLUlqRmcRTAMAjIc+/zwNk28Jhf7HCCRzWL6k6AIBfM1E/c9jOY1H7nMAIyA2OdWVUoRGrvTxwPANy6JlRPwE+PbyBFiMFoBtWfT1l/aTVbg2j44Vr99ah6FJ24xGU6QD6n8Gc4CdBoAp3K+ZqsmReVUgQA1rg3EdOBUGAO6zAjOwpHlJBBJNfYlx4qBEzkj4i2hi4ZdJCcD7B7QE8X9rP9mE2bdd7/y5hRTgdgsMYLB8NU8ZAd50UQ3GQ7xHP7YjtH4EAEwM77NCDx6LWwK95gsvDyTcDwX/HrZV4TJlHMEkdurBd2G2Ra2vTpAF2R8jt/RA3fnGruLYjt9szsFUBq2JfGDZtm9Q5F88f3z/IMliE6zcZYpt/PuU0DPxRatwxUxY+DbOnfcaO6bg9ZfF9cv7h9ejWFZw7K2xhfg/TrA95I2zY/jKx7auYUOMAICjgw8Y8X0SQweJwLCuYiD06UEevIfIT0Y/HP1w8ugNAABqUQUXInmY6JcvQJQRO+gA2OkRpBAwrISGptoRMh6KDGKINQVeM9HuyX16fiyyfwoYC7cWA7ZFSl3fJZ/cWo+ZaaMP4chj8eF4FUk0/A80l4XXwK5/e+8MN+NAASDcq4ry4RxOQmXSAFBSAMiPAPs4IxqcNbh2Q3hPwlkcaqwelr/JhQ9ILddVlCdPkx83gf6H98/KpjuMaxeFCtQ8sRgR7L0I5zGL9z8xMbJvmHq5kKGbjDaynBscCv7lWCVPKEAuLSBbV3R68M1Fbbz3bfb6yWbio1jc8ABghZzAbZPU1gxlxC2lAMBxEx7Yv0L7pfKfHxnZt88ycqaPXebNmclt0ULx+mU5n0BH8BfA+bu02A9/UFHOyP624jNr4kO6AEfJQyb9VNZS9cv8PkalOhL6YuL97n/dJr7gV1+HXNdjS1dZaIqRG3AEIP+igQYzf6otjSCllG42y49YvGyg7AsnCaF/qJUrQggsmyF6ThYqTp2+d2KVQjxIrr+wHjNTi2QUx6BiKrDOZ8AC4InTvg61tperb2Pon/73EkZisBIQO+IBALjQAHpzoTUOsxnRQ7hmuHyspPKk7m/BqydmiPkIEXBqIE5f9BFS+BFLf4X0KXZJVxPPHxnO4/JSvH7Tw7HIoQRA6QI3htnkbRCBxPd56/5bKyfx/QvPAfmHJ0Cn+hazfY6TW6p9+yUy2l/cRP5dCvLPzETgH+o/tOgxWB7yWGq/BvsTwP8IzkzGoeGmCJJ08J+TL0MTxgE6zgD/i91/hbxgUXp+Vbuf5weA4ugfMQEnu9YRAOA+MCzfzHnlGh/U2f3QQ19//fVf4dNSplgs9LiLUyvcQImkS4cAgC+ApvLfXOs2MRJQP0zHBXXvG4PvjWFzIf2WpR+8tMgDKIKl8slCHfaj5OStdZmZ/EvwAUx00c1cXToAbT0SOadWNVX9fn6oKloxFX2vmCI2kO5CkPIvN1o25nmNKLZW9nJtm9Tb7CsHo+a6dBss5XHQ/stqIn90tPDlZrz//SD/PvZolPV9wxMj+QAD8WDceWjNh2jm6jIG1hhomR/ZN2L52ESeWj4d6ybQFQh9OxJrNywdO1vHKouUOtyiT59fSX/XveDfjRW40JDi4gIX+adimxTwjwaQWEiR6n8xz3l434gC0oKyPmfflCiz08T9C6FRxk9Pkp6F339xllqz59dHQfSkVvMusbxzx3M3b+4U9glelVjtlfa2DQ01e/yxJrBsgrOngE7XrBHcuIP4ByawiGmIFxCnwcy2qi5KLYwDxtyYWzCcM7gt+18ssB2nvt9PFpqiU0TUn/zk1sJuz0urqf6dBwAe3SZWA9WrOAkRDQCj4wMbiZqYNTUovf126W0MBRyS9kIaAZEkW5pEqsYW/4GhD8PpnriA4JeaPjpY1i/3rMT3n9zwEfmATX16aNHQVPP7JsT7FwoQ3gR2jDQ8GSriII0TiMTtSyHpxj+RM7XE7WOo5C2yxBDJHc+lFXSbpv/JL7RI4WEs+Rfsq34SSgfPV9N3r6c9Xege23YE1w860purABzDp+L60fVXLvWMLXr/Y+TiJ1vXy0Dsaai7kzEigCoyGeig4p6fAcdpbvrBNKBjOP/+r7sf2m2aie4blGpcGUH/R0TAxMNO2Qlb4fyUouZhlBRd5aHppe4/Fgxgxjw9KOvs1GFCFuROiP35XnVRJ3+d7MJ+8rt/AbA2Z+6YM7Fa1ZI5FZKOWd27F8P2YCBg9UQu3Z6ECKCqeyXzUbOuuVneVG5pQEyYczUSXV8YUDnzi/EXyHIv95nBsademrWvbbAHjDPbbNNmBnP35d309TM5QWVARDPSdGaLZyEP+MQDtBQTw2vxbyD/svk3otNnxy+SwWWwv5niX+gB+8dkNPSDfcOIfkL7+aYsgEEFwFrlPJGoa9SbUIgdH+0hdpQWRlPlZ02Nf0fIsu6/sE533koDqlwgQBxjPQeG6LDsxZC7bhxnyPh5znnI/PfeXvLc16HtqiGNmTI84gr1j0F94f/L6l8tTQI253k0fiEHHIghFxg0iZn0euUfwzFOXzm32KULl+9UL2MvbNRimN31ujlTxW2JVbMNAIYaUFev3eF3cEYArxkNQDO0qtAADYbFRKPmIUh9KCPGHGPCTS0R2T9979yKPt0T5JThB1PvFwobq/4u9VGTcd8dHhHTyjATr/pms/ZZasA0AJTutm94gnI2s2KJjBE8tISlTi+4EPauT1YwOGUzqU83EuYr+8TQOhH/tOOwUTaqCZZk9Ke50Lcx3qUk5EHHyj9NhD0wXKSIGEpEd527vOGsNE/83Vt3cXoFJjNjXyBAiKVwhjD4H/jdz373f372sw+3TW7vPTr6UBz4nhqVQPsHrnB/wMLBgpZUOsqIgC2VL7WbRIBS+iCEPKBhBOJQEo+I0iuffXYBdPyiKY0rJ3cmsb9RZd9Hf/IA2EGH7ucAAKrRTIzkjHquGbg4dAgB4M6hxp/mnHLCRBmA4LrV2K1YzS7fJuBhsgyVIrJ/8jNU/YOV5ad0ioPbf+1b+akdGwoABdIXsCHNVobl0CI0/zG54zW3JGIWMM2CtlNJpESCdEK7CBqLYjEXY+g68I9pn7HjP+bQZxr+f9HOlWM93VoInGAyXEu1uhNiDlS+fanrUo5xeGdDG5aQfx3bPhD93BIqhbOzeP9bK5sFAI+SwhYtXQ3GfJkIaAz+393xJdvfwAkN+ZEJOa1PkRmg5vwMtGljjIJ03b8Uf6EKLeETAfuWqOQuoe3zwUviTS+s2StHpl9/XdV8V7+2gYuhTNDsMzO4MN2spxbAkJgGUv8BnKQf6vCvWu3QoUO1enNNaE2EANoAsA0EBArowiMEC1kR+ImzDyzBfnFlkozjP9x8cJAc2MjnT96iYZnmpfYT2R98/80IKQbBmTpH/hvGUFq5izERuP5Axg+Anjov+N/6I5d+snUHednSPBaM7JMTm4UCjKhvpBldg0v0kw8+kHHg1A5sDHkSJoNId6YWVJP/jWeoZXONjZKf
xvi5GE98P0kS9AI03AJomL/68MOjgx9+OHi0nxx9CtCe4sKafCP8I6t6GhEAz0zLALsBQHAuS5epMBExewISMT712A28+MFFlP8fyKdxjB6DPmLRysZFvfrNhOec6gz49IljNFak1s0ar2JgsIoDggSZog0YC/pEAKDh9LZsIKsZCrWbGVJhA+nj448I2B9bceyyZ5wGbrSrsJFRwIrOEmt4n1zZKOw/bEdlYcMAkklA2mb/db4A8BeiSJhBOOtX0cHtPSenxo8dJz96gg963tbs/L7Gysr0AFgos3rYAmE3wb+Jeg1VKd4BtnlH4gCE8rTg/QsxHNuUmq9Op+ukiskAxjg6qF9v+fprsAPKZvmh1qyB7TYF5ydQ0pAlDtwVlNZAaprfKgFoe/syFRDRxp+kIc+zZw8ebHTHLGb5jpErho/1kcGw/usL/3cDgfJrTa3l6rwaq1W5CwTHgM/g7FRZ+cdrSCauEEqnpoli3jQKLB1+y5KoZ8sq/8iS866s6Azwf/b7pdlf0AW4+Qa9vmsjm2AKh88wFawOqcisCPWFuHxTbsTD8J+oZei6/4hGjWhgIy0Ap3Dw4MGzF8iq+d8M+tusGpfyboM1XbjMKo6El6NyeEypPg/6SaYjcfviXeAbmMIDKGwu/z2d4fNTJ5kdUZwOHLNP4Xd6NexvSf94kAxe+UqJaMOcF5GrtHQf6xdBRbNYYFvTzy01mbcs8R/CAbBeffXVi4888thj8lEtKc9byS5dxVXb+RGLPbWBD36Q/C+tGvOakVRjZjr1XI7r1VhaMbZoXMZWIIEECRLnVXVvK+qtNKMdKd6nIcD3Xr342GOPPHjxwDL5X9gHOL8HsxUbRqMvKiJkK/SeRbGgF6v3YqECgDCo2wj4tyIg6OK1QsHg7V68iAdw8ULK/t+J7KNB+KZLdbjIwE0DNyqTtbuyDyoMNd9uZT0aOCB8Piud72jpZ07d9+pF4P+xi4X0ADbT8enpsrTH9qiMRhgNpOw1sp30cq49sC29osnxQCR98PXHaaLDlooNKe1jA03/wmFJl05cunTiBPzjEv779AlJl060kjnLe/27bMvyYrC4FPbORiq8QXJT42pVrZq8yjWs/v3fOha8c9yQoMF148uPxUrFLkJQlDkg/bETDx5+sMX+pUuHWxJcWFv8blDc2cYZwL91Pz586fDpvtNAwEnjlh88fGv22rU9e/Zc23Nt9gVB+PsPSobhr146cbr1Jbeapm7h2UKhQP5+6Nnf5j++cPrBE319yMsJ4Bv4hKct+P+oF+mjz2YF3XffLTiFSy22T6Tn9eDhtu6ewubz35V3OQJC+QETRUFUnb7xbwD6W3q33Ez/9AaVLU/gI2z58Kik0Zs3b07eeK44JujIWLEIv1xSdQE9++zW5TE/VryCuxd1lH9/dCMVHkjYaK/GAA5xYEViOFw163I4qtyKCO6RGYbbtsEZJWI1EhzN1Rs3+vtv9D8nqL9/vmYaZL+wdes6qL4Nthx7Kuvy8wpj4gT+nmQ/5X//erL/ozB9eua8eDT8//I/p6cpuHefvvNZ9y1t2fn7nR8sR8AXo5XZubNga9rBiGtRdnWjC+T7SW+CCKDimGDDKZs4CzyVf8Pc/dfdvcvgYC3s/9hogRvtH02psDSRf0D+G+yPPv93xv7ClRezu668jr2bd+/Ou2du8FFRjPHMvS7JKA6S68y3MOJs8fCpDR/7MgkIwFUwihgOCq/XDEeuf9c08+cPyL/yaOfxPEMyyujvxqiZN9aDdjw6BNfe4Oz27Q4jtjg5ObmRQli4fNaPA1cWil7bBPh8gvT28phhiRQgQJnj1nCw/TUTdP+HRz8czd5QRv9oACAl/V2Q8x0fTG7u5yuQMUZFrQSdfenIpnwEOIE//55hWFSNE7PGTXQBUP5/tS17Pxn9wwIAmvloBvxhM0MVg2SU6sHUmbPfC9+pf1M+xBO/JOTGG78WNRLVhM9oppZo5vbBTPln9I8NADgTdnAzP12h2K+ePHhf47Ns2ucQP/naT3H+Y8yrWC0d/vXPvyxmzyejf3AA2GQaJXtOERF53fSPgpvNnv40VveKtL+/c5T8Mns9GWUAcO8lr1D5cXyQwh/ACngtjjmOrbx6jWQeQEYZANxrev7dH9GHGRslR26+I5sfqv2Dz2fPJ6MMAP6pSGr9n169eu32nswHyCgDgH86ysp8MsoA4J+cipOThdEsB5BRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZZRRBgAZZfRPT/8ftOz7lTPnBLgAAAAASUVORK5CYII=
]]
	local function decode(teks)
		local peta = {}
		local huruf = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
		for i = 1, 64 do
			peta[string.byte(huruf, i)] = i - 1
		end
		local hasil, n, isi = {}, 0, 0
		for i = 1, #teks do
			local v = peta[string.byte(teks, i)]
			if v then
				n = n * 64 + v
				isi += 6
				if isi >= 8 then
					isi -= 8
					local pembagi = 2 ^ isi
					table.insert(hasil, string.char(math.floor(n / pembagi)))
					n = n % pembagi
				end
			end
		end
		return table.concat(hasil)
	end

	local aset = nil
	local buka = getcustomasset or getsynasset
	if buka and writefile then
		pcall(function()
			writefile("doyproject_logo_chrome.png", decode(DATA))
			aset = buka("doyproject_logo_chrome.png")
		end)
	end

	local semua = setmetatable({}, { __mode = "k" })
	-- gerak "bernapas" dan sedikit berayun, berulang terus
	function UI.hidupkanLogo(obj)
		local besar = Instance.new("UIScale")
		besar.Scale = 0.93
		besar.Parent = obj
		TweenService:Create(
			besar,
			TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Scale = 1.07 }
		):Play()
		obj.Rotation = -5
		TweenService:Create(
			obj,
			TweenInfo.new(1.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Rotation = 5 }
		):Play()
	end

	function UI.pasangLogo(induk, skala, lapis)
		if not aset then
			return false
		end
		local g = Instance.new("ImageLabel")
		g.Name = "LogoChrome"
		g.AnchorPoint = Vector2.new(0.5, 0.5)
		g.Position = UDim2.fromScale(0.5, 0.5)
		g.Size = UDim2.fromScale(skala, skala)
		g.BackgroundTransparency = 1
		g.Image = aset
		g.ImageRectSize = Vector2.new(256, 256)
		g.ZIndex = lapis or 2
		g.Parent = induk
		semua[g] = true
		UI.hidupkanLogo(g)
		return true
	end

	if aset then
		task.spawn(function()
			while gui.Parent do
				local frame = math.floor(os.clock() / 0.14) % 12
				local posisi = Vector2.new(frame % 4 * 256, frame // 4 * 256)
				for g in pairs(semua) do
					g.ImageRectOffset = posisi
				end
				task.wait(0.07)
			end
		end)
	end
end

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
local brandMarkText = UI.label(brandMark, "D", 23, C.teks, Enum.Font.BuilderSansExtraBold)
brandMarkText.Size = UDim2.new(1, 0, 1, 0)
brandMarkText.TextXAlignment = Enum.TextXAlignment.Center
local brandMarkGrad = Instance.new("UIGradient")
brandMarkGrad.Color = ColorSequence.new(C.teks, C.aksen2)
brandMarkGrad.Parent = brandMarkText
if UI.pasangLogo(brandMark, 1.25) then
	brandMark.BackgroundTransparency = 1
	brandMarkStroke.Enabled = false
	brandMarkText.Visible = false
end

local judulHalaman = UI.label(header, "DoyProject", 22, C.teks, Enum.Font.Merriweather)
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
statusHeaderDot.Visible = false
Instance.new("UICorner", statusHeaderDot).CornerRadius = UDim.new(1, 0)
statusHeaderText = UI.label(header, "Status: Idle", 13, C.redup, Enum.Font.BuilderSansMedium)
statusHeaderText.Size = UDim2.fromOffset(108, 24)
statusHeaderText.Visible = false
statusHeaderText.Position = UDim2.new(1, -199, 0.5, -12)

local btnMin = UI.tombol(header, "–", C.input, 32, 32)
btnMin.Position = UDim2.new(1, -80, 0.5, -16)
btnMin.TextSize = 18

-- Logo mini: satu-satunya elemen yang tetap terlihat saat jendela diminimalkan.
-- Logo dibuat dari UI primitives agar tidak membutuhkan asset ID eksternal.
local miniLogo = Instance.new("TextButton")
miniLogo.Name = "AutoSapaMiniLogo"
miniLogo.Size = UDim2.fromOffset(44, 44)
miniLogo.AnchorPoint = Vector2.new(0.5, 0.5)
miniLogo.Position = UDim2.new(0.5, 0, 0.5, 0)
miniLogo.BackgroundColor3 = C.side
miniLogo.Text = ""
miniLogo.AutoButtonColor = false
miniLogo.Visible = false
miniLogo.ZIndex = 50
miniLogo.Parent = gui
Instance.new("UICorner", miniLogo).CornerRadius = UDim.new(1, 0)

local miniGradient = Instance.new("UIGradient")
miniGradient.Color = ColorSequence.new(Color3.fromRGB(44, 32, 92), Color3.fromRGB(8, 12, 28))
miniGradient.Rotation = 90
miniGradient.Parent = miniLogo

-- Cincin neon: warna gradasi yang berputar
local miniStroke = Instance.new("UIStroke")
miniStroke.Color = Color3.new(1, 1, 1)
miniStroke.Thickness = 2
miniStroke.Transparency = 0.12
miniStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
miniStroke.Parent = miniLogo

do
	local cincin = Instance.new("UIGradient")
	cincin.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 122, 72)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(246, 232, 200)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(244, 114, 182)),
	})
	cincin.Parent = miniStroke
	TweenService:Create(
		cincin,
		TweenInfo.new(2.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
		{ Rotation = 360 }
	):Play()

	local huruf = Instance.new("TextLabel")
	huruf.BackgroundTransparency = 1
	huruf.Size = UDim2.new(1, 0, 1, 0)
	huruf.Text = "D"
	huruf.TextColor3 = Color3.new(1, 1, 1)
	huruf.Font = Enum.Font.BuilderSansExtraBold
	huruf.TextSize = 22
	huruf.ZIndex = 52
	huruf.Parent = miniLogo
	-- logo mini sedikit lebih besar, dengan latar bulat agak tembus pandang
	miniLogo.Size = UDim2.fromOffset(46, 46)
	miniLogo.BackgroundTransparency = 0.3
	miniStroke.Transparency = 0.35
	if UI.pasangLogo(miniLogo, 1.02, 53) then
		huruf.Visible = false
	else
		UI.hidupkanLogo(huruf)
	end
	local warnaHuruf = Instance.new("UIGradient")
	warnaHuruf.Color = ColorSequence.new(Color3.fromRGB(224, 242, 254), Color3.fromRGB(167, 139, 250))
	warnaHuruf.Rotation = 90
	warnaHuruf.Parent = huruf
end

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
		if not gui.IgnoreGuiInset then
			-- posisi GUI sudah dihitung dari bawah topbar, jangan dipotong dua kali
			left, top = 8, 8
			right -= insetTopLeft.X
			bottom -= insetTopLeft.Y
		end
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
		main.Position = UDim2.new(p.X.Scale, p.X.Offset + dx, p.Y.Scale, p.Y.Offset + dy)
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
		miniLogo.Position = UDim2.new(p.X.Scale, p.X.Offset + dx, p.Y.Scale, p.Y.Offset + dy)
	end
end
miniLogo.MouseEnter:Connect(function()
	FX.tween(miniScale, FX.CEPAT, { Scale = 1.07 })
	FX.tween(miniStroke, FX.CEPAT, { Transparency = 0 })
end)
miniLogo.MouseLeave:Connect(function()
	FX.tween(miniScale, FX.CEPAT, { Scale = 1 })
	FX.tween(miniStroke, FX.CEPAT, { Transparency = 0.35 })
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
local cleanupVisualEffects = function() end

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

HAL.beranda = halamanGulir()
HAL.grafik = halamanGulir()
HAL.utama = halamanGulir() -- halaman Auto Sapa
HAL.setelan = halamanGulir() -- halaman Pengaturan
HAL.pengguna = halamanGulir()
HAL.alat = halamanGulir()
HAL.emote = halamanBebas()
HAL.animasi = halamanBebas()
HAL.movement = halamanBebas()
HAL.gerobak = halamanGulir()
HAL.peta = halamanGulir()
HAL.hide = halamanBebas()
HAL.skrip = halamanGulir()
HAL.avatar = halamanGulir()
HAL.musik = halamanGulir()
HAL.pedang = halamanGulir()
if WL.owner then
	HAL.owner = halamanGulir()
	HAL.whitelist = halamanGulir()
end

----------------------------------------------------------------
-- HALAMAN: AUTO SAPA
----------------------------------------------------------------
do
	local hal = HAL.utama

	local sk = UI.seksi(hal, "Kontrol")
	UI.switch(sk, "Auto Sapa", false, function(nyala)
		aktif = nyala
		if aktif then
			nyalakan()
		else
			matikan()
		end
		FX.setAktif(aktif)
	end, C.hijau)
	UI.catatan(
		sk,
		"Saat pemain mendekat: karakter menghadap pemain, memainkan emote terpilih "
			.. DURASI_EMOTE
			.. " detik, mengirim sapaan, lalu kembali ke arah semula."
	)

	UI.switch(sk, "Sapa sekali saja", false, function(nyala)
		SEKALI.aktif = nyala
	end, C.hijau)
	UI.catatan(sk, "Jika aktif, tiap pemain hanya disapa 1 kali, walaupun keluar lalu masuk lagi ke server ini.")
	local btnReset = UI.tombol(sk, "Reset daftar sudah disapa", C.aksen, 0, 32)
	btnReset.Size = UDim2.new(1, 0, 0, 32)
	UI.tambah(sk, btnReset)
	btnReset.MouseButton1Click:Connect(function()
		table.clear(SEKALI.pernah)
		table.clear(sudahDisapa)
	end)

	-- Pilih emote sapaan langsung dari halaman ini
	do
		local se = UI.seksi(hal, "Emote sapaan")
		local lblDipakai = UI.label(se, "", 13, C.teks, Enum.Font.BuilderSansBold)
		lblDipakai.Size = UDim2.new(1, 0, 0, 18)
		UI.tambah(se, lblDipakai)

		local function buatKisi()
			local f = Instance.new("Frame")
			f.Size = UDim2.new(1, 0, 0, 0)
			f.AutomaticSize = Enum.AutomaticSize.Y
			f.BackgroundTransparency = 1
			local g = Instance.new("UIGridLayout")
			g.CellSize = UDim2.new(0.25, -5, 0, 30)
			g.CellPadding = UDim2.fromOffset(6, 6)
			g.SortOrder = Enum.SortOrder.LayoutOrder
			g.Parent = f
			UI.tambah(se, f)
			return f
		end

		local kisiBawaan = buatKisi()
		UI.catatan(se, "Favorit (tambahkan lewat halaman Emote dengan tombol +Fav):")
		local kisiFav = buatKisi()

		local tombol = {} -- { tombol, emote }

		local function sama(a, b)
			if a.assetId or b.assetId then
				return a.assetId == b.assetId
			end
			return a.nama == b.nama
		end

		local function tandai()
			lblDipakai.Text = "Dipakai: " .. emoteSapa.nama
			for _, t in ipairs(tombol) do
				t[1].BackgroundTransparency = sama(t[2], emoteSapa) and 0 or 0.65
			end
		end

		local function tambahTombol(kisi, e, urutan)
			local b = UI.tombol(kisi, e.nama, C.aksen, 0, 30)
			b.LayoutOrder = urutan
			b.TextSize = 12
			table.insert(tombol, { b, e })
			b.MouseButton1Click:Connect(function()
				emoteSapa = e
				tandai()
				if e.assetId then
					task.spawn(resolveAnimId, e.assetId) -- dimuat lebih awal
				end
			end)
		end

		local function bangun()
			for _, t in ipairs(tombol) do
				t[1]:Destroy()
			end
			table.clear(tombol)
			for i, e in ipairs(DAFTAR_EMOTE) do
				tambahTombol(kisiBawaan, e, i)
			end
			for i, item in ipairs(Fav.daftar("emote")) do
				tambahTombol(kisiFav, { nama = item.nama, assetId = item.id }, i)
			end
			tandai()
		end

		local btnCoba = UI.tombol(se, "Coba emote", C.hijau, 0, 32)
		btnCoba.Size = UDim2.new(1, 0, 0, 32)
		UI.tambah(se, btnCoba)
		btnCoba.MouseButton1Click:Connect(function()
			task.spawn(mainkanEmote, emoteSapa)
		end)

		-- Segarkan favorit dan pilihan setiap halaman dibuka
		hal:GetPropertyChangedSignal("Visible"):Connect(function()
			if hal.Visible then
				bangun()
			end
		end)
		bangun()
	end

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
		if #teks > 80 then
			teks = teks:sub(1, 80)
		end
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
	local lblWaypoint =
		UI.catatan(ws, "Belum diatur. Berdiri di posisi dan arah yang diinginkan, lalu tekan Set Posisi.")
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
	UI.catatan(
		ws,
		"Saat aktif, karakter tetap di posisi ini dan berjalan kembali kalau bergeser. Matikan untuk bergerak bebas."
	)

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
	local info = UI.info(hal, "Cari emote, lalu ketuk kartunya.")
	local aksi = UI.barisAksi(hal)

	local btnPrev = UI.tombol(aksi, "<", C.input, 32, 34)

	local lblEmote = Instance.new("TextLabel")
	lblEmote.Size = UDim2.new(1, -208, 1, 0)
	lblEmote.Position = UDim2.new(0, 38, 0, 0)
	lblEmote.BackgroundColor3 = C.input
	lblEmote.Text = emoteAktif.nama
	lblEmote.TextColor3 = C.teks
	lblEmote.Font = Enum.Font.BuilderSansMedium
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

	-- baris bawah hanya menampilkan Coba dan Stop
	btnPrev.Visible, lblEmote.Visible, btnNext.Visible = false, false, false
	btnCoba.Position = UDim2.new(0, 0, 0, 0)
	btnCoba.Size = UDim2.new(0.5, -3, 1, 0)
	btnStop.Position = UDim2.new(0.5, 3, 0, 0)
	btnStop.Size = UDim2.new(0.5, -3, 1, 0)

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
		if indexEmote > #DAFTAR_EMOTE then
			indexEmote = 1
		end
		if indexEmote < 1 then
			indexEmote = #DAFTAR_EMOTE
		end
		emoteAktif = DAFTAR_EMOTE[indexEmote]
		lblEmote.Text = emoteAktif.nama
		perbaruiFavEmote()
		hapusSorotan()
		setInfo("Emote dipilih: " .. emoteAktif.nama)
		if UI.previewEmote then
			UI.previewEmote(emoteAktif)
		end
	end

	btnPrev.MouseButton1Click:Connect(function()
		gantiEmote(-1)
	end)
	btnNext.MouseButton1Click:Connect(function()
		gantiEmote(1)
	end)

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

		emoteAktif = { nama = item.nama, assetId = item.id }
		if UI.previewEmote then
			UI.previewEmote(emoteAktif)
		end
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

	local modeAwal, nomor, gambarAwal = false, 0, nil

	local function tampilkanHasil(hasil, dariFavorit)
		for i, item in ipairs(hasil) do
			local kartu
			kartu = UI.kartuHasil(hasilFrame, i, item, "Asset", pilihEmoteKatalog, "emote", function(_, masihFavorit)
				if modeAwal then
					task.defer(gambarAwal) -- favorit naik ke paling atas
				elseif dariFavorit and not masihFavorit and kartu then
					kartu:Destroy()
					local masihAda = false
					for _, child in ipairs(hasilFrame:GetChildren()) do
						if child:IsA("TextButton") then
							masihAda = true
							break
						end
					end
					if not masihAda then
						setInfo("Belum ada emote favorit.")
					end
				end
			end)
		end
	end

	local sedangCari = false
	local rekomendasi, memuatRekom = nil, false

	-- Tampilan awal: favorit paling atas, lalu rekomendasi
	gambarAwal = function()
		if not modeAwal then return end
		kosongkanHasil()
		local daftar = Fav.daftar("emote")
		local jumlahFav, sudah = #daftar, {}
		for _, item in ipairs(daftar) do
			sudah[item.id] = true
		end
		for _, item in ipairs(rekomendasi or {}) do
			if not sudah[item.id] then
				table.insert(daftar, item)
			end
		end
		tampilkanHasil(daftar)
		local ket = rekomendasi and "rekomendasi di bawahnya"
			or (memuatRekom and "memuat rekomendasi..." or "rekomendasi gagal dimuat, tekan Cari untuk mencoba lagi")
		setInfo(jumlahFav .. " favorit, " .. ket .. ".")
	end

	local function tampilAwal()
		nomor += 1
		modeAwal = true
		local perluMuat = not rekomendasi and not memuatRekom
		if perluMuat then
			memuatRekom = true
		end
		gambarAwal()
		if perluMuat then
			task.spawn(function()
				local ok, hasil = pcall(cariEmote, "")
				memuatRekom = false
				if not gui.Parent then return end
				if ok and type(hasil) == "table" and #hasil > 0 then
					rekomendasi = hasil
				end
				gambarAwal()
			end)
		end
	end

	local function lakukanPencarian()
		if sedangCari then
			return
		end
		local kata = boxCari.Text:gsub("^%s+", "")
		kata = kata:gsub("%s+$", "")
		if #kata > 50 then
			kata = kata:sub(1, 50)
		end

		if kata == "" then
			tampilAwal()
			return
		end
		modeAwal = false
		nomor += 1
		local ini = nomor
		kosongkanHasil()

		-- Jika yang diketik hanya angka, anggap itu ID asset emote
		if kata:match("^%d+$") then
			tampilkanHasil({ { id = tonumber(kata), nama = "Emote ID " .. kata } })
			setInfo("Memakai ID " .. kata .. ". Ketuk kartu untuk memilih.")
			return
		end

		sedangCari = true
		btnCari.Text = "..."
		setInfo(kata == "" and "Memuat emote populer..." or ('Mencari "' .. kata .. '"...'))

		task.spawn(function()
			local ok, hasil, adaRespons = pcall(cariEmote, kata)
			sedangCari = false
			btnCari.Text = "Cari"

			if not gui.Parent or ini ~= nomor then
				return
			end

			if not ok then
				setInfo("Pencarian error: " .. tostring(hasil))
				return
			end
			if #hasil == 0 then
				if adaRespons then
					setInfo(
						'Tidak ada emote untuk "'
							.. kata
							.. '". Coba kata lain (bahasa Inggris biasanya lebih banyak hasil) atau ketik ID asset.'
					)
				else
					setInfo(
						"Gagal menghubungi katalog ("
							.. (lastError ~= "" and lastError or "tanpa respons"):sub(1, 90)
							.. "). Ketik ID asset emote sebagai alternatif."
					)
				end
				return
			end

			tampilkanHasil(hasil)
			setInfo(#hasil .. " emote ditemukan. Ketuk kartu untuk memilih, lalu Coba.")
		end)
	end

	boxCari:GetPropertyChangedSignal("Text"):Connect(function()
		if boxCari.Text == "" and not modeAwal then
			tampilAwal()
		end
	end)
	hal:GetPropertyChangedSignal("Visible"):Connect(function()
		if hal.Visible and (modeAwal or boxCari.Text == "") then
			tampilAwal()
		end
	end)

	btnFavList.MouseButton1Click:Connect(function()
		modeAwal = false
		nomor += 1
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
		local ditambah = Fav.toggle("emote", { id = emoteAktif.assetId, nama = emoteAktif.nama })
		perbaruiFavEmote()
		setInfo((ditambah and "Ditambahkan ke favorit: " or "Dihapus dari favorit: ") .. emoteAktif.nama .. Fav.ket())
	end)

	btnCari.MouseButton1Click:Connect(lakukanPencarian)
	boxCari.FocusLost:Connect(function(enter)
		if enter then
			lakukanPencarian()
		end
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
			if c:IsA("TextButton") then
				c:Destroy()
			end
		end
	end

	local function pilihPaket(item, stroke)
		hapusSorotanA()
		stroke.Enabled = true
		strokeA = stroke
		paketPilih = item
		perbaruiFavA()
		if UI.previewAnim then
			UI.previewAnim(item)
		end
		setInfoA("Dipilih: " .. item.nama .. ". Tekan Terapkan.")
	end

	local modeAwal, nomor, gambarAwal = false, 0, nil

	local function tampilkanHasilA(hasil, dariFavorit)
		for i, item in ipairs(hasil) do
			local kartu
			kartu = UI.kartuHasil(hasilAnim, i, item, "BundleThumbnail", pilihPaket, "anim", function(_, masihFavorit)
				if modeAwal then
					task.defer(gambarAwal) -- favorit naik ke paling atas
				elseif dariFavorit and not masihFavorit and kartu then
					kartu:Destroy()
					local masihAda = false
					for _, child in ipairs(hasilAnim:GetChildren()) do
						if child:IsA("TextButton") then
							masihAda = true
							break
						end
					end
					if not masihAda then
						setInfoA("Belum ada animasi favorit.")
					end
				end
			end)
		end
	end

	local rekomendasi, memuatRekom = nil, false

	-- Tampilan awal: favorit paling atas, lalu rekomendasi
	gambarAwal = function()
		if not modeAwal then return end
		kosongkanHasilA()
		local daftar = Fav.daftar("anim")
		local jumlahFav, sudah = #daftar, {}
		for _, item in ipairs(daftar) do
			sudah[item.id] = true
		end
		for _, item in ipairs(rekomendasi or {}) do
			if not sudah[item.id] then
				table.insert(daftar, item)
			end
		end
		tampilkanHasilA(daftar)
		local ket = rekomendasi and "rekomendasi di bawahnya"
			or (memuatRekom and "memuat rekomendasi..." or "rekomendasi gagal dimuat, tekan Cari untuk mencoba lagi")
		setInfoA(jumlahFav .. " favorit, " .. ket .. ".")
	end

	local function tampilAwal()
		nomor += 1
		modeAwal = true
		paketPilih = nil
		perbaruiFavA()
		local perluMuat = not rekomendasi and not memuatRekom
		if perluMuat then
			memuatRekom = true
		end
		gambarAwal()
		if perluMuat then
			task.spawn(function()
				local ok, hasil = pcall(Anim.cari, "")
				memuatRekom = false
				if not gui.Parent then return end
				if ok and type(hasil) == "table" and #hasil > 0 then
					rekomendasi = hasil
				end
				gambarAwal()
			end)
		end
	end

	local function lakukanPencarianA()
		if sedangCariA then
			return
		end
		local kata = boxCariAnim.Text:gsub("^%s+", "")
		kata = kata:gsub("%s+$", "")
		if #kata > 50 then
			kata = kata:sub(1, 50)
		end

		if kata == "" then
			tampilAwal()
			return
		end
		modeAwal = false
		nomor += 1
		local ini = nomor
		kosongkanHasilA()
		paketPilih = nil
		perbaruiFavA()

		-- Jika yang diketik hanya angka, anggap itu ID bundle animasi
		if kata:match("^%d+$") then
			tampilkanHasilA({ { id = tonumber(kata), nama = "Bundle ID " .. kata } })
			setInfoA("Memakai ID bundle " .. kata .. ". Ketuk kartu untuk memilih.")
			return
		end

		sedangCariA = true
		btnCariAnim.Text = "..."
		setInfoA(kata == "" and "Memuat paket animasi populer..." or ('Mencari "' .. kata .. '"...'))

		task.spawn(function()
			local ok, hasil, adaRespons = pcall(Anim.cari, kata)
			sedangCariA = false
			btnCariAnim.Text = "Cari"

			if not gui.Parent or ini ~= nomor then
				return
			end

			if not ok then
				setInfoA("Pencarian error: " .. tostring(hasil))
				return
			end
			if #hasil == 0 then
				if adaRespons then
					setInfoA(
						'Tidak ada paket untuk "' .. kata .. '". Coba kata lain (bahasa Inggris) atau ketik ID bundle.'
					)
				else
					setInfoA(
						"Gagal menghubungi katalog ("
							.. (lastError ~= "" and lastError or "tanpa respons"):sub(1, 90)
							.. "). Ketik ID bundle sebagai alternatif."
					)
				end
				return
			end

			tampilkanHasilA(hasil)
			setInfoA(#hasil .. " paket ditemukan. Ketuk kartu untuk memilih, lalu Terapkan.")
		end)
	end

	boxCariAnim:GetPropertyChangedSignal("Text"):Connect(function()
		if boxCariAnim.Text == "" and not modeAwal then
			tampilAwal()
		end
	end)
	hal:GetPropertyChangedSignal("Visible"):Connect(function()
		if hal.Visible and (modeAwal or boxCariAnim.Text == "") then
			tampilAwal()
		end
	end)

	btnFavListA.MouseButton1Click:Connect(function()
		modeAwal = false
		nomor += 1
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
		local ditambah = Fav.toggle("anim", { id = paketPilih.id, nama = paketPilih.nama })
		perbaruiFavA()
		setInfoA((ditambah and "Ditambahkan ke favorit: " or "Dihapus dari favorit: ") .. paketPilih.nama .. Fav.ket())
	end)

	btnCariAnim.MouseButton1Click:Connect(lakukanPencarianA)
	boxCariAnim.FocusLost:Connect(function(enter)
		if enter then
			lakukanPencarianA()
		end
	end)

	btnTerapkan.MouseButton1Click:Connect(function()
		if sedangMuatA then
			return
		end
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
-- HALAMAN: MOVEMENT (Teleport, Spectator, Sync Emote)
----------------------------------------------------------------
;(function()
	local hal = HAL.movement
	UI.koneksiPemain = {}

	-- Menu ke bawah: pilih fitur, lalu tampil halamannya
	local halaman = {}

	local menu = Instance.new("ScrollingFrame")
	menu.Size = UDim2.new(1, 0, 1, 0)
	menu.BackgroundTransparency = 1
	menu.BorderSizePixel = 0
	menu.ScrollBarThickness = 4
	menu.ScrollBarImageColor3 = C.aksen
	menu.CanvasSize = UDim2.new(0, 0, 0, 0)
	menu.AutomaticCanvasSize = Enum.AutomaticSize.Y
	menu.Parent = hal
	local susun = Instance.new("UIListLayout")
	susun.Padding = UDim.new(0, 8)
	susun.SortOrder = Enum.SortOrder.LayoutOrder
	susun.Parent = menu

	local judul = UI.label(hal, "", 14, C.teks, Enum.Font.BuilderSansBold)
	judul.Position = UDim2.new(0, 102, 0, 0)
	judul.Size = UDim2.new(1, -102, 0, 32)
	local kembali = UI.tombol(hal, "‹ Kembali", C.input, 92, 32)
	kembali.TextSize = 13

	-- kunci = nil berarti kembali ke daftar menu
	local namaMenu = {}
	local function bukaTab(kunci)
		for k, f in pairs(halaman) do
			f.Visible = k == kunci
		end
		menu.Visible = kunci == nil
		kembali.Visible = kunci ~= nil
		judul.Visible = kunci ~= nil
		judul.Text = namaMenu[kunci] or ""
	end
	kembali.MouseButton1Click:Connect(function()
		bukaTab(nil)
	end)

	for i, info in ipairs({
		{ "teleport", "Teleport", "Pindah ke posisi pemain" },
		{ "movement", "Kecepatan & Lompatan", "Atur kecepatan lari dan tinggi lompat" },
		{ "air", "Jalan di Air", "Berjalan di permukaan air" },
		{ "fly", "Fly & Noclip", "Terbang dan tembus tembok" },
		{ "spectator", "Spectator", "Lihat dari kamera pemain lain" },
		{ "sync", "Sync Emote", "Tiru emote pemain lain" },
		{ "tempel", "Tempel", "Piggyback, duduk di kepala, backpack, dll" },
		{ "kamera", "Kamera", "Sudut pandang, free cam, ikuti kepala" },
	}) do
		local kunci = info[1]
		namaMenu[kunci] = info[2]

		local b = UI.tombol(menu, "", C.kartuItem, 0, 54)
		b.Size = UDim2.new(1, -6, 0, 54)
		b.LayoutOrder = i

		local t = UI.label(b, info[2], 14, C.teks, Enum.Font.BuilderSansBold)
		t.Position = UDim2.new(0, 14, 0, 9)
		t.Size = UDim2.new(1, -46, 0, 18)
		local d = UI.label(b, info[3], 12, C.redup)
		d.Position = UDim2.new(0, 14, 0, 29)
		d.Size = UDim2.new(1, -46, 0, 16)
		d.TextTruncate = Enum.TextTruncate.AtEnd
		local panah = UI.label(b, "›", 22, C.teks, Enum.Font.BuilderSansBold)
		panah.Position = UDim2.new(1, -26, 0, 14)
		panah.Size = UDim2.new(0, 16, 0, 24)

		local f = Instance.new("Frame")
		f.Position = UDim2.new(0, 0, 0, 40)
		f.Size = UDim2.new(1, 0, 1, -40)
		f.BackgroundTransparency = 1
		f.Visible = false
		f.Parent = hal
		halaman[kunci] = f

		b.MouseButton1Click:Connect(function()
			bukaTab(kunci)
		end)
	end

	do
		local gulir = Instance.new("ScrollingFrame")
		gulir.Size = UDim2.new(1, 0, 1, 0)
		gulir.BackgroundTransparency = 1
		gulir.BorderSizePixel = 0
		gulir.ScrollBarThickness = 3
		gulir.CanvasSize = UDim2.new(0, 0, 0, 0)
		gulir.AutomaticCanvasSize = Enum.AutomaticSize.Y
		gulir.Parent = halaman.kamera
		local lay = Instance.new("UIListLayout")
		lay.Padding = UDim.new(0, 10)
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Parent = gulir
		UI.halKamera = gulir
	end

	-- Daftar pemain: foto avatar, display name, username, dan pencarian
	local function daftarPemain(induk, lebarKanan, onPilih, onKeluar)
		local cari = UI.input(induk, "", "Cari nama pemain")
		cari.Size = UDim2.new(1, -lebarKanan, 0, 32)

		local frame = Instance.new("ScrollingFrame")
		frame.Position = UDim2.new(0, 0, 0, 38)
		frame.Size = UDim2.new(1, 0, 1, -(38 + 74))
		frame.BackgroundColor3 = C.kartu
		frame.BorderSizePixel = 0
		frame.ScrollBarThickness = 4
		frame.ScrollBarImageColor3 = C.aksen
		frame.CanvasSize = UDim2.new(0, 0, 0, 0)
		frame.AutomaticCanvasSize = Enum.AutomaticSize.Y
		frame.Parent = induk
		Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 4)
		layout.SortOrder = Enum.SortOrder.Name
		layout.Parent = frame

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 6)
		pad.PaddingBottom = UDim.new(0, 6)
		pad.PaddingLeft = UDim.new(0, 6)
		pad.PaddingRight = UDim.new(0, 8)
		pad.Parent = frame

		local kosong = UI.label(induk, "Tidak ada pemain.", 13, C.redup)
		kosong.Position = UDim2.new(0, 12, 0, 46)
		kosong.Size = UDim2.new(1, -24, 0, 24)

		local api = { dipilih = nil }
		local baris = {}

		function api.tandai(p)
			api.dipilih = p
			for orang, b in pairs(baris) do
				b.BackgroundColor3 = orang == p and C.aksen or C.kartuItem
			end
		end

		local function bangun()
			for _, b in pairs(baris) do
				b:Destroy()
			end
			table.clear(baris)

			local kata = string.lower(cari.Text)
			local jumlah = 0
			for _, p in ipairs(Players:GetPlayers()) do
				local gabung = string.lower(p.DisplayName .. " " .. p.Name)
				if p ~= player and (kata == "" or string.find(gabung, kata, 1, true)) then
					jumlah += 1
					local b = Instance.new("TextButton")
					b.Name = gabung
					b.Size = UDim2.new(1, 0, 0, 50)
					b.BackgroundColor3 = p == api.dipilih and C.aksen or C.kartuItem
					b.BorderSizePixel = 0
					b.Text = ""
					b.AutoButtonColor = false
					b.Parent = frame
					Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)

					local foto = Instance.new("ImageLabel")
					foto.Size = UDim2.fromOffset(40, 40)
					foto.Position = UDim2.new(0, 6, 0.5, -20)
					foto.BackgroundColor3 = C.input
					foto.BorderSizePixel = 0
					foto.Image = "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=150&h=150"
					foto.Parent = b
					Instance.new("UICorner", foto).CornerRadius = UDim.new(1, 0)

					local nama = UI.label(b, p.DisplayName, 14, C.teks, Enum.Font.BuilderSansBold)
					nama.Position = UDim2.new(0, 56, 0, 7)
					nama.Size = UDim2.new(1, -62, 0, 18)
					nama.TextTruncate = Enum.TextTruncate.AtEnd

					local usn = UI.label(b, "@" .. p.Name, 12, C.redup)
					usn.Position = UDim2.new(0, 56, 0, 26)
					usn.Size = UDim2.new(1, -62, 0, 16)
					usn.TextTruncate = Enum.TextTruncate.AtEnd

					b.MouseButton1Click:Connect(function()
						api.tandai(p)
						onPilih(p)
					end)
					baris[p] = b
				end
			end
			kosong.Visible = jumlah == 0
		end

		cari:GetPropertyChangedSignal("Text"):Connect(bangun)
		table.insert(UI.koneksiPemain, Players.PlayerAdded:Connect(function()
			task.defer(bangun)
		end))
		table.insert(UI.koneksiPemain, Players.PlayerRemoving:Connect(function(p)
			if api.dipilih == p then
				api.dipilih = nil
				if onKeluar then
					onKeluar(p)
				end
			end
			task.defer(bangun)
		end))
		bangun()
		return api
	end

	----------------------------------------------------------------
	-- Teleport
	----------------------------------------------------------------
	do
		local f = halaman.teleport
		local info = UI.info(f, "Pilih pemain, lalu tekan Teleport.")
		local daftar = daftarPemain(f, 0, function(p)
			info.Text = "Dipilih: " .. p.DisplayName
		end, function()
			info.Text = "Pemain yang dipilih sudah keluar."
		end)

		local aksi = UI.barisAksi(f)
		local btn = UI.tombol(aksi, "Teleport", C.hijau, 0, 34)
		btn.Size = UDim2.new(1, 0, 1, 0)
		btn.MouseButton1Click:Connect(function()
			local p = daftar.dipilih
			if not p then
				info.Text = "Pilih pemain dulu."
				return
			end
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local target = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if not (char and hum and target) then
				info.Text = "Karakter belum termuat (terlalu jauh atau sedang respawn)."
				return
			end
			if UI.hentikanTempel then
				UI.hentikanTempel()
			end
			if hum.SeatPart then
				hum.Sit = false
				task.wait(0.1)
			end
			if target.Parent and char.Parent then
				char:PivotTo(target.CFrame * CFrame.new(0, 0, 4))
				info.Text = "Teleport ke " .. p.DisplayName
			end
		end)
	end

	----------------------------------------------------------------
	-- Kecepatan lari & tinggi lompatan
	-- Mengikuti pola slider pada tab Gerobak: perubahan langsung diterapkan.
	----------------------------------------------------------------
	do
		local f = UI.seksi(halaman.movement, "Kecepatan & Lompatan")

		-- Nilai bawaan game, dicatat per karakter SEBELUM diubah script
		local standar = setmetatable({}, { __mode = "k" })
		-- nil = belum diubah pengguna (ikuti bawaan game)
		local kecepatanLari, tinggiLompat = nil, nil
		local diam = true -- true = slider digeser oleh script, jangan diterapkan

		local function humanoid()
			local char = player.Character
			return char and char:FindFirstChildOfClass("Humanoid")
		end

		local function catat(hum)
			if not standar[hum] then
				standar[hum] = {
					jalan = hum.WalkSpeed,
					daya = hum.JumpPower,
					tinggi = hum.JumpHeight,
				}
			end
			return standar[hum]
		end

		local function terapkan(hum)
			if not hum then return end
			catat(hum)
			if kecepatanLari then
				hum.WalkSpeed = kecepatanLari
			end
			if tinggiLompat then
				if hum.UseJumpPower then
					hum.JumpPower = tinggiLompat
				else
					hum.JumpHeight = tinggiLompat
				end
			end
		end

		local hum = humanoid()
		local awal = hum and catat(hum)
		local awalJalan = awal and awal.jalan or 16
		local awalLompat = 50
		if hum then
			awalLompat = hum.UseJumpPower and awal.daya or awal.tinggi
		end

		local geserJalan = UI.barisGeser(f, "Kecepatan Lari", awalJalan, 0, 100, "stud", function(v)
			if diam then return end
			kecepatanLari = v
			terapkan(humanoid())
		end)

		local geserLompat = UI.barisGeser(f, "Tinggi Lompatan", awalLompat, 0, 100, "stud", function(v)
			if diam then return end
			tinggiLompat = v
			terapkan(humanoid())
		end)

		diam = false

		-- Kembalikan kecepatan dan lompatan ke nilai bawaan game
		function UI.resetGerak()
			kecepatanLari, tinggiLompat = nil, nil
			local h = humanoid()
			if not h then return end
			local s = catat(h)
			h.WalkSpeed = s.jalan
			if h.UseJumpPower then
				h.JumpPower = s.daya
			else
				h.JumpHeight = s.tinggi
			end
			diam = true
			geserJalan.set(s.jalan)
			geserLompat.set(h.UseJumpPower and s.daya or s.tinggi)
			diam = false
		end

		local tombolReset = UI.tombol(f, "Reset ke Standar", C.aksen)
		tombolReset.Size = UDim2.new(1, 0, 0, 32)
		UI.tambah(f, tombolReset)
		tombolReset.MouseButton1Click:Connect(UI.resetGerak)

		table.insert(UI.koneksiPemain, player.CharacterAdded:Connect(function(char)
			local h = char:WaitForChild("Humanoid", 10)
			if h then
				task.wait(0.5) -- beri waktu game mengatur nilai bawaannya
				terapkan(h)
			end
		end))
	end

	----------------------------------------------------------------
	-- Jalan di air: pijakan tak terlihat (lokal) di permukaan air terrain
	----------------------------------------------------------------
	do
		local f = UI.seksi(halaman.air, "Jalan di Air")
		local pijakan, konAir = nil, nil

		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { workspace.Terrain }
		params.IgnoreWater = false

		local function matikanAir()
			if konAir then
				konAir:Disconnect()
				konAir = nil
			end
			if pijakan then
				pijakan:Destroy()
				pijakan = nil
			end
		end

		local function langkahAir()
			local char = player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if not (pijakan and hum and root) or hum.Health <= 0 then
				return
			end
			local hasil = workspace:Raycast(root.Position + Vector3.new(0, 20, 0), Vector3.new(0, -80, 0), params)
			if not hasil or hasil.Material ~= Enum.Material.Water then
				pijakan.CanCollide = false
				return
			end
			local permukaan = hasil.Position.Y
			local tinggiKaki = root.Size.Y / 2 + (hum.RigType == Enum.HumanoidRigType.R15 and hum.HipHeight or 2)
			local kaki = root.Position.Y - tinggiKaki
			-- sedang berenang dekat permukaan: angkat ke atas air
			if hum:GetState() == Enum.HumanoidStateType.Swimming and kaki > permukaan - 6 then
				char:PivotTo(char:GetPivot() + Vector3.new(0, permukaan - kaki + 0.5, 0))
				hum:ChangeState(Enum.HumanoidStateType.Running)
				kaki = permukaan + 0.5
			end
			pijakan.CFrame = CFrame.new(root.Position.X, permukaan - 0.5, root.Position.Z)
			pijakan.CanCollide = kaki >= permukaan - 1
		end

		UI.switch(f, "Jalan di air", false, function(nyala)
			matikanAir()
			if nyala then
				pijakan = Instance.new("Part")
				pijakan.Name = "DoyPijakanAir"
				pijakan.Size = Vector3.new(14, 1, 14)
				pijakan.Anchored = true
				pijakan.CanCollide = false
				pijakan.CanTouch = false
				pijakan.Transparency = 1
				pijakan.Parent = workspace
				konAir = RunService.Stepped:Connect(langkahAir)
			end
		end, C.hijau)
		UI.catatan(f, "Berlaku untuk air terrain. Air buatan dari balok (part) tidak terdeteksi.")

		UI.matikanAir = matikanAir
	end

	----------------------------------------------------------------
	-- Fly
	----------------------------------------------------------------
	do
		-- halaman sendiri, bisa digulir jika jendelanya pendek
		local gulir = Instance.new("ScrollingFrame")
		gulir.Size = UDim2.new(1, 0, 1, 0)
		gulir.BackgroundTransparency = 1
		gulir.BorderSizePixel = 0
		gulir.ScrollBarThickness = 3
		gulir.CanvasSize = UDim2.new(0, 0, 0, 0)
		gulir.AutomaticCanvasSize = Enum.AutomaticSize.Y
		gulir.Parent = halaman.fly
		local f = UI.seksi(gulir, "Fly")
		local lajuTerbang = 50
		local naik, tombolNaik = 0, {}
		local root, hum, dorong, arah = nil, nil, nil, nil
		local konMati = nil
		local saklar

		-- Animasi terbang: paket Superhero buatan Roblox (R15).
		-- Diputar lewat Animator sendiri, jadi terlihat juga oleh pemain lain.
		local ID_DIAM, ID_MELUNCUR = "616111295", "616119360"
		local trackDiam, trackMeluncur = nil, nil
		local kemiringan = 80 -- derajat badan condong saat meluncur
		local statusAnim = nil

		local function lapor(teks)
			if statusAnim then statusAnim.Text = "Animasi: " .. teks end
		end

		local KODE_TERBANG = 0.0231 -- sinyal "sedang terbang" untuk pengguna script lain
		local sinyalTerbang = nil

		local function stopAnimTerbang()
			if sinyalTerbang then
				pcall(function()
					sinyalTerbang:Stop(0)
					sinyalTerbang:Destroy()
				end)
				sinyalTerbang = nil
			end
			for _, t in ipairs({ trackDiam, trackMeluncur }) do
				pcall(function()
					t:Stop(0.2)
					t:Destroy()
				end)
			end
			trackDiam, trackMeluncur = nil, nil
		end

		local function mainkanAnimTerbang(h)
			stopAnimTerbang()
			pcall(function()
				local anim = Instance.new("Animation")
				anim.AnimationId = "rbxassetid://"
					.. (h.RigType == Enum.HumanoidRigType.R15 and "507770677" or "129423030")
				sinyalTerbang = h:FindFirstChildOfClass("Animator"):LoadAnimation(anim)
				sinyalTerbang.Priority = Enum.AnimationPriority.Core
				sinyalTerbang.Looped = true
				sinyalTerbang:Play(0, 0.001, KODE_TERBANG)
			end)
			if h.RigType ~= Enum.HumanoidRigType.R15 then
				lapor("Superman (R6)")
				return
			end
			local ok, err = pcall(function()
				local animator = h:FindFirstChildOfClass("Animator")
				local function muat(id)
					local anim = Instance.new("Animation")
					anim.AnimationId = "rbxassetid://" .. id
					local t = animator:LoadAnimation(anim)
					t.Priority = Enum.AnimationPriority.Action4
					t.Looped = true
					return t
				end
				trackDiam = muat(ID_DIAM)
				trackMeluncur = muat(ID_MELUNCUR)
			end)
			lapor(ok and "Superman" or ("gagal dimuat: " .. tostring(err)))
		end

		-- Ganti pose sesuai keadaan: diam melayang atau meluncur
		local function aturAnimTerbang(bergerak)
			local pakai, lepas = trackDiam, trackMeluncur
			if bergerak then
				pakai, lepas = trackMeluncur, trackDiam
			end
			if lepas and lepas.IsPlaying then lepas:Stop(0.25) end
			if pakai and not pakai.IsPlaying then pakai:Play(0.25) end
		end

		-- POSE SUPERMAN: diterapkan di layar tiap pengguna script pada siapa pun yang terbang
		local terbang = {} -- [Player] = tingkat meluncur, 0 (melayang) sampai 1
		local cekBerikut = 0

		local function poseSuperman(p, t)
			local char = p.Character
			if not char then
				return
			end
			local function atur(bagian, sendi, x, z)
				local b = char:FindFirstChild(bagian)
				local j = b and b:FindFirstChild(sendi)
				if j then
					j.Transform = CFrame.Angles(math.rad(x), 0, math.rad(z or 0))
				end
			end
			local function campur(diam, meluncur)
				return diam + (meluncur - diam) * t
			end
			if char:FindFirstChild("RightUpperArm") then -- R15
				atur("LowerTorso", "Root", 0)
				atur("UpperTorso", "Waist", campur(0, 8))
				atur("Head", "Neck", campur(0, 55))
				atur("RightUpperArm", "RightShoulder", campur(0, 176), campur(14, 4))
				atur("LeftUpperArm", "LeftShoulder", campur(0, 176), campur(-14, -4))
				atur("RightLowerArm", "RightElbow", campur(12, 0))
				atur("LeftLowerArm", "LeftElbow", campur(12, 0))
				atur("RightHand", "RightWrist", 0)
				atur("LeftHand", "LeftWrist", 0)
				atur("RightUpperLeg", "RightHip", 0, 2)
				atur("LeftUpperLeg", "LeftHip", campur(14, 0), -2)
				atur("RightLowerLeg", "RightKnee", 0)
				atur("LeftLowerLeg", "LeftKnee", campur(-35, 0))
				atur("RightFoot", "RightAnkle", -30)
				atur("LeftFoot", "LeftAnkle", -30)
			else -- R6: sumbu sendinya berbeda
				local function r6(sendi, cf)
					local torso = char:FindFirstChild("Torso")
					local j = torso and torso:FindFirstChild(sendi)
					if j then
						j.Transform = cf
					end
				end
				r6("Neck", CFrame.Angles(math.rad(campur(0, -55)), 0, 0))
				r6("Right Shoulder", CFrame.Angles(0, 0, math.rad(campur(10, 175))))
				r6("Left Shoulder", CFrame.Angles(0, 0, math.rad(campur(-10, -175))))
				r6("Right Hip", CFrame.identity)
				r6("Left Hip", CFrame.identity)
			end
		end

		local function cariYangTerbang()
			local baru = {}
			for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
				local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
				local animator = h and h:FindFirstChildOfClass("Animator")
				if animator then
					for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
						if math.abs(tr.Speed - KODE_TERBANG) < 0.0001 then
							baru[p] = terbang[p] or 0
							break
						end
					end
				end
			end
			terbang = baru
		end

		table.insert(UI.koneksiPemain, RunService.Stepped:Connect(function(_, dt)
			if os.clock() >= cekBerikut then
				cekBerikut = os.clock() + 0.2
				pcall(cariYangTerbang)
			end
			for p, t in pairs(terbang) do
				local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if r then
					local v = r.AssemblyLinearVelocity
					local tujuan = Vector3.new(v.X, 0, v.Z).Magnitude > 3 and 1 or 0
					t += (tujuan - t) * math.min(dt * 7, 1)
					terbang[p] = t
					pcall(poseSuperman, p, t)
				end
			end
		end))

		local function matikanFly()
			stopAnimTerbang()
			RunService:UnbindFromRenderStep("DoyFly")
			if konMati then konMati:Disconnect() konMati = nil end
			if dorong then dorong:Destroy() dorong = nil end
			if arah then arah:Destroy() arah = nil end
			if hum then hum.PlatformStand = false end
			if root and root.Parent then root.AssemblyLinearVelocity = Vector3.zero end
			root, hum, naik = nil, nil, 0
			for _, b in ipairs(tombolNaik) do
				b:Destroy()
			end
			table.clear(tombolNaik)
			if saklar then saklar.set(false) end
		end

		local function nyalakanFly()
			local char = player.Character
			root = char and char:FindFirstChild("HumanoidRootPart")
			hum = char and char:FindFirstChildOfClass("Humanoid")
			if not root or not hum or hum.Health <= 0 then
				return false
			end

			dorong = Instance.new("BodyVelocity")
			dorong.MaxForce = Vector3.new(1, 1, 1) * 1e9
			dorong.Velocity = Vector3.zero
			dorong.Parent = root

			arah = Instance.new("BodyGyro")
			arah.MaxTorque = Vector3.new(1, 1, 1) * 1e9
			arah.P = 1e4
			arah.CFrame = root.CFrame
			arah.Parent = root

			for i, d in ipairs({ { "▲", 1 }, { "▼", -1 } }) do
				local b = UI.tombol(gui, d[1], C.input, 48, 48)
				b.Position = UDim2.new(1, -172, 0.5, 30 + (i - 1) * 54)
				b.ZIndex = 50
				b.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.Touch
						or input.UserInputType == Enum.UserInputType.MouseButton1 then
						naik = d[2]
					end
				end)
				b.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.Touch
						or input.UserInputType == Enum.UserInputType.MouseButton1 then
						naik = 0
					end
				end)
				table.insert(tombolNaik, b)
			end

			stopEmote() -- emote lain dihentikan agar tidak bertumpuk
			mainkanAnimTerbang(hum)

			konMati = hum.Died:Connect(matikanFly)

			RunService:BindToRenderStep("DoyFly", Enum.RenderPriority.Camera.Value + 1, function()
				if not root.Parent then
					matikanFly()
					return
				end
				local kamera = workspace.CurrentCamera
				hum.PlatformStand = true

				-- arah joystick / WASD diterjemahkan mengikuti arah kamera
				local lihat = kamera.CFrame.LookVector
				local kanan = kamera.CFrame.RightVector
				local datar = Vector3.new(lihat.X, 0, lihat.Z)
				datar = datar.Magnitude > 0.001 and datar.Unit or Vector3.zero
				local md = hum.MoveDirection
				local gerak = lihat * md:Dot(datar) + kanan * md:Dot(kanan)

				local vertikal = naik
				if not UserInputService:GetFocusedTextBox() then
					if UserInputService:IsKeyDown(Enum.KeyCode.E) then
						vertikal = 1
					elseif UserInputService:IsKeyDown(Enum.KeyCode.Q) then
						vertikal = -1
					end
				end

				dorong.Velocity = (gerak + Vector3.new(0, vertikal, 0)) * lajuTerbang
				local bergerak = gerak.Magnitude > 0.1
				aturAnimTerbang(bergerak)
				arah.CFrame = kamera.CFrame * CFrame.Angles(bergerak and -math.rad(kemiringan) or 0, 0, 0)
			end)
			return true
		end

		saklar = UI.switch(f, "Fly (terbang)", false, function(nyala)
			if nyala then
				return nyalakanFly()
			end
			matikanFly()
		end, C.hijau)

		UI.barisGeser(f, "Kecepatan Terbang", lajuTerbang, 10, 150, "stud", function(v)
			lajuTerbang = v
		end)

		UI.barisGeser(f, "Kemiringan Badan", kemiringan, 0, 90, "°", function(v)
			kemiringan = v
		end)

		UI.catatan(f, "WASD atau joystick untuk bergerak mengikuti arah kamera, E/Q atau tombol ▲▼ untuk naik turun.")

		-- Noclip: menembus tembok dan objek
		local konNoclip = nil
		local diubah = {} -- bagian tubuh yang tabrakannya dimatikan script

		local function noclip(nyala)
			if konNoclip then
				konNoclip:Disconnect()
				konNoclip = nil
			end
			if not nyala then
				for bagian in pairs(diubah) do
					if bagian.Parent then
						bagian.CanCollide = true
					end
				end
				table.clear(diubah)
				return
			end
			-- Stepped berjalan sebelum fisika, jadi harus diulang tiap frame
			konNoclip = RunService.Stepped:Connect(function()
				local char = player.Character
				if not char then return end
				for _, bagian in ipairs(char:GetDescendants()) do
					if bagian:IsA("BasePart") and bagian.CanCollide then
						diubah[bagian] = true
						bagian.CanCollide = false
					end
				end
			end)
		end

		UI.switch(f, "Noclip (tembus tembok)", false, noclip, C.hijau)
		UI.catatan(f, "Matikan Noclip di tempat terbuka. Di beberapa game, karakter bisa jatuh menembus lantai saat Noclip aktif.")

		function UI.matikanNoclip()
			noclip(false)
		end

		statusAnim = UI.catatan(f, "Animasi: nyalakan Fly untuk memuat.")

		UI.matikanFly = matikanFly
		table.insert(UI.koneksiPemain, player.CharacterRemoving:Connect(matikanFly))
	end

	----------------------------------------------------------------
	-- Spectator
	----------------------------------------------------------------
	do
		local f = halaman.spectator
		local info = UI.info(f, "Tekan pemain untuk menontonnya.")
		local ditonton, konRespawn = nil, nil

		local function arahkan(char)
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local camera = workspace.CurrentCamera
			if hum and camera then
				camera.CameraSubject = hum
				return true
			end
			return false
		end

		local function lepas()
			ditonton = nil
			if konRespawn then
				konRespawn:Disconnect()
				konRespawn = nil
			end
		end

		local function berhenti()
			if ditonton then
				lepas()
				arahkan(player.Character)
			end
			info.Text = "Tekan pemain untuk menontonnya."
		end

		local function tonton(p)
			lepas()
			ditonton = p
			konRespawn = p.CharacterAdded:Connect(function(char)
				char:WaitForChild("Humanoid", 10)
				if ditonton == p then
					arahkan(char)
				end
			end)
			if arahkan(p.Character) then
				info.Text = "Menonton " .. p.DisplayName
			else
				info.Text = "Karakter " .. p.DisplayName .. " belum termuat."
			end
		end

		local daftar
		daftar = daftarPemain(f, 0, tonton, function()
			berhenti()
			daftar.tandai(nil)
		end)

		local function geser(arah)
			local lain = {}
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player then
					table.insert(lain, p)
				end
			end
			if #lain == 0 then
				return
			end
			local i = table.find(lain, ditonton) or (arah > 0 and 0 or 1)
			local p = lain[(i - 1 + arah) % #lain + 1]
			daftar.tandai(p)
			tonton(p)
		end

		local aksi = UI.barisAksi(f)
		for i, data in ipairs({ { "Sebelumnya", C.aksen }, { "Berhenti", C.merah }, { "Berikutnya", C.aksen } }) do
			local b = UI.tombol(aksi, data[1], data[2], 0, 34)
			b.Size = UDim2.new(1 / 3, -4, 1, 0)
			b.Position = UDim2.new((i - 1) / 3, (i - 1) * 2, 0, 0)
			b.TextSize = 13
			b.MouseButton1Click:Connect(function()
				if i == 2 then
					berhenti()
					daftar.tandai(nil)
				else
					geser(i == 1 and -1 or 1)
				end
			end)
		end

		UI.hentikanSpectator = berhenti
	end

	----------------------------------------------------------------
	-- Sync Emote
	----------------------------------------------------------------
	do
		local f = halaman.sync
		local info = UI.info(f, "Pilih pemain, lalu tekan Mulai Sync.")
		local daftar = daftarPemain(f, 96, function(p)
			Sync.setTarget(p)
			info.Text = "Dipilih: " .. p.DisplayName .. ". Tekan Mulai Sync."
		end, function()
			info.Text = "Pemain yang dipilih sudah keluar."
		end)

		local btnAuto = UI.tombol(f, "Terdekat", C.aksen, 90, 32)
		btnAuto.Position = UDim2.new(1, -90, 0, 0)
		btnAuto.TextSize = 12
		btnAuto.MouseButton1Click:Connect(function()
			daftar.tandai(nil)
			Sync.setOtomatis()
			info.Text = "Dipilih: pemain terdekat (maks. 100 studs)."
		end)

		local aksi = UI.barisAksi(f)
		local mulai = UI.tombol(aksi, "Mulai Sync", C.hijau, 0, 34)
		mulai.Size = UDim2.new(0.5, -3, 1, 0)
		local stop = UI.tombol(aksi, "Berhenti", C.merah, 0, 34)
		stop.Size = UDim2.new(0.5, -3, 1, 0)
		stop.Position = UDim2.new(0.5, 3, 0, 0)

		mulai.MouseButton1Click:Connect(function()
			if not Sync.adaPilihan() then
				info.Text = "Pilih pemain dulu."
				return
			end
			Sync.mulai()
			info.Text = "Sync aktif: emote target ditiru."
		end)
		stop.MouseButton1Click:Connect(function()
			Sync.berhenti()
			info.Text = "Sync dihentikan."
		end)
	end

	----------------------------------------------------------------
	-- Tempel Pemain (piggyback, duduk di kepala, backpack, dll)
	----------------------------------------------------------------
	do
		local f = halaman.tempel
		local MODE = {
			-- offset relatif ke HumanoidRootPart target (Z positif = belakang)
			{ nama = "Piggyback", offset = CFrame.new(0, 0.9, 1.1), duduk = true },
			{ nama = "Di Kepala", offset = CFrame.new(0, 2.6, 0), duduk = true },
			{ nama = "Backpack", offset = CFrame.new(0, 0.3, 1.1) * CFrame.Angles(0, math.pi, 0) },
			{ nama = "Di Bahu", offset = CFrame.new(1.4, 2, 0), duduk = true },
			{ nama = "Gendong Depan", offset = CFrame.new(0, 0.4, -1.3) * CFrame.Angles(0, math.pi, 0) },
			{ nama = "Di Samping", offset = CFrame.new(2.2, 0, 0) },
		}
		local mode = MODE[1]
		local target = nil
		local naik, mundur = 0, 0
		-- tambahan waktu prediksi (detik) di luar ping; false = prediksi mati
		local TINGKAT = {
			{ nama = "OFF", tambah = false },
			{ nama = "Rendah", tambah = 0 },
			{ nama = "Sedang", tambah = 0.1 },
			{ nama = "Tinggi", tambah = 0.2 },
			{ nama = "Maks", tambah = 0.3 },
		}
		local tingkat = 3
		local kecepatan = Vector3.zero -- kecepatan target yang sudah dihaluskan
		local koneksi = {}
		local tabrakan = {} -- nilai CanCollide asli milik karakter sendiri

		local wadah = Instance.new("Frame")
		wadah.Size = UDim2.new(1, 0, 1, -104)
		wadah.BackgroundTransparency = 1
		wadah.Parent = f

		local info = UI.info(f, "Pilih pemain, pilih gaya, lalu tekan Tempel.")

		local function humSaya()
			return player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		end

		local function berhenti()
			if #koneksi == 0 then
				return
			end
			for _, c in ipairs(koneksi) do
				c:Disconnect()
			end
			table.clear(koneksi)
			for part, nilai in pairs(tabrakan) do
				if part.Parent then
					part.CanCollide = nilai
				end
			end
			table.clear(tabrakan)
			local hum = humSaya()
			if hum then
				hum.Sit = false
				hum.PlatformStand = false
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
			info.Text = "Tempelan dilepas."
		end

		-- Matikan tabrakan sendiri agar target tidak terdorong/terlempar
		local function tanpaTabrakan()
			local char = player.Character
			if not char then
				return
			end
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") and part.CanCollide then
					tabrakan[part] = true
					part.CanCollide = false
				end
			end
		end

		-- kirim = true: posisi yang dikirim ke server (dimajukan).
		-- kirim = false: posisi untuk layar sendiri (pas di target).
		local function ikuti(kirim, dt)
			local hum = humSaya()
			local root = getRoot(player.Character)
			local tRoot = target and getRoot(target.Character)
			if not (hum and root and tRoot) or hum.Health <= 0 then
				return
			end
			if hum.Sit ~= (mode.duduk == true) then
				hum.Sit = mode.duduk == true
			end
			hum.PlatformStand = not mode.duduk

			local dasar = tRoot.CFrame
			local tambah = TINGKAT[tingkat].tambah
			if kirim then
				local v = tRoot.AssemblyLinearVelocity
				kecepatan = kecepatan:Lerp(v, math.min(1, dt * 20))
				if v.Magnitude < 1 then
					kecepatan = Vector3.zero -- target berhenti: jangan kebablasan
				end
				if tambah then
					local detik = math.clamp(player:GetNetworkPing() * 2 + tambah, 0, 0.6)
					-- gerak vertikal (lompat) dikurangi supaya tidak melambung
					dasar += kecepatan * Vector3.new(1, 0.5, 1) * detik
				end
			end
			root.CFrame = dasar * CFrame.new(0, naik, mundur) * mode.offset
			root.AssemblyLinearVelocity = tRoot.AssemblyLinearVelocity
			root.AssemblyAngularVelocity = Vector3.zero
		end

		local function mulai()
			if not target then
				info.Text = "Pilih pemain dulu."
				return
			end
			if not getRoot(target.Character) then
				info.Text = "Karakter target belum termuat."
				return
			end
			if #koneksi == 0 then
				local hum = humSaya()
				if hum and hum.SeatPart then
					hum.Sit = false
					task.wait(0.1)
					if #koneksi > 0 then
						return
					end
				end
				kecepatan = Vector3.zero
				table.insert(koneksi, RunService.Stepped:Connect(tanpaTabrakan))
				table.insert(koneksi, RunService.Heartbeat:Connect(function(dt)
					ikuti(true, dt)
				end))
				table.insert(koneksi, RunService.RenderStepped:Connect(function(dt)
					ikuti(false, dt)
				end))
			end
			info.Text = mode.nama .. " ke " .. target.DisplayName
		end

		local daftar = daftarPemain(wadah, 0, function(p)
			target = p
			info.Text = "Dipilih: " .. p.DisplayName
		end, function()
			target = nil
			berhenti()
			info.Text = "Pemain yang dipilih sudah keluar."
		end)

		local function tombolKecil(teks, warna, kolom, jumlah, y)
			local b = UI.tombol(f, teks, warna, 0, 30)
			b.Size = UDim2.new(1 / jumlah, -4, 0, 30)
			b.Position = UDim2.new((kolom - 1) / jumlah, (kolom - 1) * 2, 1, y)
			b.TextSize = 12
			return b
		end

		local tombolMode = {}
		for i, m in ipairs(MODE) do
			local b = tombolKecil(m.nama, C.aksen, (i - 1) % 3 + 1, 3, i <= 3 and -172 or -138)
			b.BackgroundTransparency = m == mode and 0 or 0.65
			tombolMode[i] = b
			b.MouseButton1Click:Connect(function()
				mode = m
				naik, mundur = 0, 0
				for j, t in ipairs(tombolMode) do
					t.BackgroundTransparency = j == i and 0 or 0.65
				end
				info.Text = "Gaya: " .. m.nama
			end)
		end

		-- Penyesuaian posisi (ukuran avatar berbeda-beda)
		for i, d in ipairs({
			{ "Naik", 0.2, 0 },
			{ "Turun", -0.2, 0 },
			{ "Maju", 0, -0.2 },
			{ "Mundur", 0, 0.2 },
		}) do
			tombolKecil(d[1], C.input, i, 5, -104).MouseButton1Click:Connect(function()
				naik += d[2]
				mundur += d[3]
			end)
		end
		local btnPrediksi = tombolKecil("Pred: " .. TINGKAT[tingkat].nama, C.input, 5, 5, -104)
		btnPrediksi.MouseButton1Click:Connect(function()
			tingkat = tingkat % #TINGKAT + 1
			btnPrediksi.Text = "Pred: " .. TINGKAT[tingkat].nama
		end)

		local aksi = UI.barisAksi(f)
		local btnMulai = UI.tombol(aksi, "Tempel", C.hijau, 0, 34)
		btnMulai.Size = UDim2.new(0.5, -3, 1, 0)
		local btnLepas = UI.tombol(aksi, "Lepas", C.merah, 0, 34)
		btnLepas.Size = UDim2.new(0.5, -3, 1, 0)
		btnLepas.Position = UDim2.new(0.5, 3, 0, 0)
		btnMulai.MouseButton1Click:Connect(mulai)
		btnLepas.MouseButton1Click:Connect(berhenti)

		UI.hentikanTempel = berhenti
	end

	bukaTab(nil)
end)()

----------------------------------------------------------------
-- DASHBOARD DOYPROJECT, FAVORIT, DAN TENTANG
----------------------------------------------------------------
local pilihTab -- diisi pada bagian navigasi; callback halaman memakai referensi ini.

-- BERANDA: pencarian menu, game yang dimainkan, dan informasi server.
do
	local hal = HAL.beranda

	local function baris(induk, tinggi)
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, 0, 0, tinggi or 0)
		f.AutomaticSize = tinggi and Enum.AutomaticSize.None or Enum.AutomaticSize.Y
		f.BackgroundTransparency = 1
		UI.tambah(induk, f)
		return f
	end

	-- SELAMAT DATANG
	local hero = Instance.new("Frame")
	hero.Size = UDim2.new(1, 0, 0, 112)
	hero.BackgroundColor3 = Color3.new(1, 1, 1) -- warna diambil dari gradasi
	hero.BorderSizePixel = 0
	UI.tambah(hal, hero)
	Instance.new("UICorner", hero).CornerRadius = UDim.new(0, 14)
	local heroGrad = Instance.new("UIGradient")
	heroGrad.Color = ColorSequence.new(C.kartu:Lerp(C.aksen, 0.28), C.kartu)
	heroGrad.Rotation = 15
	heroGrad.Parent = hero
	local heroStroke = Instance.new("UIStroke")
	heroStroke.Color = C.aksen2
	heroStroke.Transparency = 0.7
	heroStroke.Thickness = 1
	heroStroke.Parent = hero

	local avatar = Instance.new("ImageLabel")
	avatar.Size = UDim2.fromOffset(78, 78)
	avatar.Position = UDim2.new(0, 16, 0.5, -39)
	avatar.BackgroundColor3 = C.input
	avatar.BorderSizePixel = 0
	avatar.ScaleType = Enum.ScaleType.Crop
	avatar.Parent = hero
	Instance.new("UICorner", avatar).CornerRadius = UDim.new(1, 0)
	local avatarStroke = Instance.new("UIStroke")
	avatarStroke.Color = C.aksen2
	avatarStroke.Transparency = 0.2
	avatarStroke.Thickness = 2
	avatarStroke.Parent = avatar
	task.spawn(function()
		local ok, imageUrl = pcall(function()
			return Players:GetUserThumbnailAsync(
				player.UserId,
				Enum.ThumbnailType.AvatarBust,
				Enum.ThumbnailSize.Size150x150
			)
		end)
		if ok and avatar.Parent then
			avatar.Image = imageUrl
		end
	end)

	local function teksHero(isi, ukuran, warna, font, y, tinggi)
		local t = UI.label(hero, isi, ukuran, warna, font)
		t.Position = UDim2.new(0, 110, 0, y)
		t.Size = UDim2.new(1, -124, 0, tinggi)
		t.TextTruncate = Enum.TextTruncate.AtEnd
		return t
	end
	teksHero("Selamat datang,", 12, C.aksen2, Enum.Font.BuilderSansMedium, 20, 18)
	teksHero(player.DisplayName, 22, C.teks, Enum.Font.BuilderSansBold, 40, 28)
	teksHero("@" .. player.Name .. "  •  Selamat bermain!", 12, C.redup, Enum.Font.BuilderSans, 72, 18)

	-- PENCARIAN MENU
	local sc = UI.seksi(hal, "Cari menu")
	local kotak = UI.input(sc, "", "Ketik nama fitur, mis. peta, fly, server")
	kotak.Size = UDim2.new(1, 0, 0, 34)
	UI.tambah(sc, kotak)
	local hasil = baris(sc)
	local kisi = Instance.new("UIGridLayout")
	kisi.CellSize = UDim2.new(1, 0, 0, 32)
	kisi.CellPadding = UDim2.fromOffset(6, 6)
	kisi.SortOrder = Enum.SortOrder.LayoutOrder
	kisi.Parent = hasil
	local kosong = UI.label(sc, "Menu tidak ditemukan.", 12, C.redup)
	kosong.Size = UDim2.new(1, 0, 0, 22)
	UI.tambah(sc, kosong)

	local KATA = {
		players = "copy avatar baju skin tiru emote joget dance animasi jalan lari hide sembunyikan check cek data",
		emote = "joget dance gerakan favorit",
		animasi = "paket jalan lari bundle favorit",
		grafik = "cuaca langit cahaya fps hd salju hujan awan ungu",
		autosapa = "sapa chat halo waypoint radius",
		pengaturan = "logo setting",
		movement = "teleport tp spectator sync fly terbang noclip kamera speed lompat jalan air",
		gerobak = "grobak duduk",
		peta = "map lokasi pegang",
		hide = "sembunyikan avatar pemain",
		pengguna = "user sc script",
		alat = "server sepi ramai acak rejoin masuk ulang",
		owner = "tarik senjata sniper scope",
		pedang = "sword tebas senjata",
		whitelist = "izin daftar",
		avatar = "copy avatar baju skin tiru",
		musik = "musik lagu spotify playlist",
		skrip = "anti vcb script execute",
	}
	local tombolMenu = {}
	local bagianGame = nil -- diisi setelah bagian game dibuat
	for i, n in ipairs(NAV) do
		if n.key ~= "beranda" then
			local b = UI.tombol(hasil, n.teks, C.input, 0, 32)
			b.LayoutOrder = i
			b.TextSize = 12
			b.TextTruncate = Enum.TextTruncate.AtEnd
			b.MouseButton1Click:Connect(function()
				kotak.Text = ""
				if pilihTab then
					pilihTab(n.key)
				end
			end)
			table.insert(tombolMenu, { b, string.lower(n.teks .. " " .. (KATA[n.key] or "")) })
		end
	end
	local function saring()
		local kata = string.lower(kotak.Text)
		local ada = false
		for _, t in ipairs(tombolMenu) do
			local cocok = string.find(t[2], kata, 1, true) ~= nil
			t[1].Visible = cocok
			ada = ada or cocok
		end
		kosong.Visible = kata ~= "" and not ada
		hasil.Visible = kata ~= "" and ada
		local mencari = kata ~= ""
		hero.Visible = not mencari
		if bagianGame then
			bagianGame.Visible = not mencari
		end
		hal.CanvasPosition = Vector2.zero
	end
	kotak:GetPropertyChangedSignal("Text"):Connect(saring)
	saring()

	-- GAME YANG DIMAINKAN
	local sg = UI.seksi(hal, "Game yang dimainkan")
	bagianGame = sg
	local kartu = baris(sg, 112)
	local gambar = Instance.new("ImageLabel")
	gambar.Size = UDim2.fromOffset(112, 112)
	gambar.BackgroundColor3 = C.input
	gambar.BorderSizePixel = 0
	gambar.Image = "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=150&h=150"
	gambar.Parent = kartu
	Instance.new("UICorner", gambar).CornerRadius = UDim.new(0, 12)

	local function info(y, teks, besar, warna, font)
		local l = UI.label(kartu, teks, besar, warna, font)
		l.Position = UDim2.new(0, 124, 0, y)
		l.Size = UDim2.new(1, -124, 0, 20)
		l.TextTruncate = Enum.TextTruncate.AtEnd
		return l
	end
	local namaGame = info(8, "Memuat...", 17, C.teks, Enum.Font.BuilderSansBold)
	local pembuat = info(36, "Pembuat: -", 12, C.redup)
	info(58, "Place ID: " .. game.PlaceId, 12, C.redup)
	info(80, "Universe ID: " .. game.GameId, 12, C.redup)
	task.spawn(function()
		local ok, data = pcall(function()
			return MarketplaceService:GetProductInfo(game.PlaceId)
		end)
		if not namaGame.Parent then return end
		namaGame.Text = ok and data.Name or game.Name
		if ok and data.Creator then
			pembuat.Text = "Pembuat: " .. tostring(data.Creator.Name)
		end
	end)

	-- INFORMASI SERVER
	local ss = UI.seksi(hal, "Informasi server")
	local function nilai(judul)
		local f = baris(ss, 20)
		local kiri = UI.label(f, judul, 12, C.redup)
		kiri.Size = UDim2.new(0.4, 0, 1, 0)
		local kanan = UI.label(f, "-", 12, C.teks, Enum.Font.BuilderSansMedium)
		kanan.Position = UDim2.new(0.4, 0, 0, 0)
		kanan.Size = UDim2.new(0.6, 0, 1, 0)
		kanan.TextTruncate = Enum.TextTruncate.AtEnd
		return kanan
	end
	local vPemain = nilai("Pemain")
	local vPing = nilai("Ping")
	local vFps = nilai("FPS")
	local vUmur = nilai("Umur server (perkiraan)")
	local vJob = nilai("Job ID")
	vJob.Text = game.JobId ~= "" and game.JobId or "-"

	local salin = UI.tombol(ss, "Salin Job ID", C.aksen, 0, 32)
	salin.Size = UDim2.new(1, 0, 0, 32)
	UI.tambah(ss, salin)
	salin.MouseButton1Click:Connect(function()
		local ok = setclipboard and pcall(setclipboard, game.JobId)
		salin.Text = ok and "Tersalin" or "Executor tidak mendukung salin"
		task.delay(1.5, function()
			if salin.Parent then salin.Text = "Salin Job ID" end
		end)
	end)

	task.spawn(function()
		while hal.Parent do
			if hal.Visible then
				pcall(function()
					vPemain.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers
					vPing.Text = math.floor(player:GetNetworkPing() * 2000 + 0.5) .. " ms"
					vFps.Text = tostring(math.floor(1 / RunService.RenderStepped:Wait() + 0.5))
					local t = math.floor(workspace.DistributedGameTime)
					vUmur.Text = string.format("%d jam %d menit %d detik", t // 3600, t % 3600 // 60, t % 60)
				end)
			end
			task.wait(1)
		end
	end)
end -- ============================================================================ -- GRAFIK HD + UPGRADE SELURUH MAP -- Semua efek hanya di sisi client dan dibersihkan otomatis saat DoyProject ditutup. -- Dibungkus fungsi agar tidak melewati batas 200 register lokal Luau. -- ============================================================================
(function()
	local hal = HAL.grafik
	local rgb = Color3.fromRGB
	local MAT = Enum.Material

	-- Tekstur partikel bawaan Roblox (tidak butuh asset eksternal). Ganti jika punya tekstur sendiri.
	local TEX_LEMBUT = "rbxasset://textures/particles/smoke_main.dds"

	----------------------------------------------------------------
	-- STATE
	----------------------------------------------------------------
	local folderDunia, folderCuaca = nil, nil
	local animList, animKon = {}, nil
	local anchor = nil -- titik pusat dunia (dipasang sekali, tidak ikut bergerak)
	local kualitas = 1 -- 0.5 ringan / 1 sedang / 1.6 tinggi
	local entityOn = true
	local ikutiAvatar = false
	local presetAktif = "normal"
	local kabutOn = false
	local cuacaMode = nil
	local weatherPart = nil
	local denyut = {} -- lampu yang berkedip (kristal, jamur, api unggun)
	local swSalju, swHujan, swKabut, swBloom, swRays, swDof, lblAktif

	local function rand(a, b)
		return a + (b - a) * math.random()
	end

	----------------------------------------------------------------
	-- ANIMASI (satu koneksi Heartbeat untuk semua efek)
	----------------------------------------------------------------
	local function tambahAnim(grup, fn)
		table.insert(animList, { grup = grup, fn = fn })
		if not animKon then
			animKon = RunService.Heartbeat:Connect(function(dt)
				local t = os.clock()
				for i = #animList, 1, -1 do
					local a = animList[i]
					local ok, hasil = pcall(a.fn, dt, t)
					if not ok or hasil == false then
						table.remove(animList, i)
					end
				end
				if #animList == 0 and animKon then
					animKon:Disconnect()
					animKon = nil
				end
			end)
		end
	end

	local function hapusAnim(grup)
		for i = #animList, 1, -1 do
			if animList[i].grup == grup then
				table.remove(animList, i)
			end
		end
	end

	----------------------------------------------------------------
	-- LIGHTING, EFEK LAYAR, ATMOSFER, SKY
	----------------------------------------------------------------
	local LIGHT_PROPS = {
		"ClockTime",
		"Brightness",
		"Ambient",
		"OutdoorAmbient",
		"ExposureCompensation",
		"ColorShift_Top",
		"ColorShift_Bottom",
		"EnvironmentDiffuseScale",
		"EnvironmentSpecularScale",
		"GlobalShadows",
		"ShadowSoftness",
		"FogColor",
		"FogStart",
		"FogEnd",
	}
	local lightingAsli = {}
	for _, p in ipairs(LIGHT_PROPS) do
		pcall(function()
			lightingAsli[p] = Lighting[p]
		end)
	end

	local function terapkanLighting(tabel)
		for k, v in pairs(tabel or {}) do
			pcall(function()
				Lighting[k] = v
			end)
		end
	end
	local function pulihLighting()
		terapkanLighting(lightingAsli)
	end

	local efek = {}
	local function setEfek(nama, kelas, props)
		if props == nil then
			if efek[nama] then
				pcall(function()
					efek[nama]:Destroy()
				end)
				efek[nama] = nil
			end
			return
		end
		local e = efek[nama]
		if not e or not e.Parent then
			e = Instance.new(kelas)
			e.Name = "DoyProject_" .. nama
			e.Parent = Lighting
			efek[nama] = e
		end
		for k, v in pairs(props) do
			pcall(function()
				e[k] = v
			end)
		end
	end

	local atm, atmBuat, atmAsli = nil, false, nil
	local function setAtmosphere(props)
		if not props then
			if atm and atm.Parent then
				if atmBuat then
					atm:Destroy()
				else
					for k, v in pairs(atmAsli or {}) do
						pcall(function()
							atm[k] = v
						end)
					end
				end
			end
			atm, atmAsli, atmBuat = nil, nil, false
			return
		end
		if not atm or not atm.Parent then
			atm = Lighting:FindFirstChildOfClass("Atmosphere")
			if atm then
				atmBuat = false
				atmAsli = {}
				for _, k in ipairs({ "Density", "Offset", "Color", "Decay", "Glare", "Haze" }) do
					atmAsli[k] = atm[k]
				end
			else
				atm = Instance.new("Atmosphere")
				atm.Name = "DoyProject_Atmosphere"
				atm.Parent = Lighting
				atmBuat = true
			end
		end
		for k, v in pairs(props) do
			pcall(function()
				atm[k] = v
			end)
		end
	end

	-- Sky bawaan game disimpan sementara, diganti Sky dengan bintang/bulan besar
	local skyAsli, skyBaru = {}, nil
	local function setSky(props)
		if not skyBaru then
			for _, c in ipairs(Lighting:GetChildren()) do
				if c:IsA("Sky") then
					table.insert(skyAsli, c)
				end
			end
			for _, s in ipairs(skyAsli) do
				s.Parent = nil
			end
			skyBaru = Instance.new("Sky")
			skyBaru.Name = "DoyProject_Sky"
			skyBaru.Parent = Lighting
		end
		for k, v in pairs(props) do
			pcall(function()
				skyBaru[k] = v
			end)
		end
	end
	local function pulihSky()
		if skyBaru then
			skyBaru:Destroy()
			skyBaru = nil
		end
		for _, s in ipairs(skyAsli) do
			pcall(function()
				s.Parent = Lighting
			end)
		end
		skyAsli = {}
	end

	----------------------------------------------------------------
	-- PRESET
	----------------------------------------------------------------
	local PRESET = {
		winter = {
			nama = "Winter HD",
			light = {
				ClockTime = 14.6,
				Brightness = 2.4,
				Ambient = rgb(140, 160, 190),
				OutdoorAmbient = rgb(160, 178, 205),
				ExposureCompensation = 0.15,
				ColorShift_Top = rgb(255, 240, 225),
				ColorShift_Bottom = rgb(150, 175, 220),
				EnvironmentDiffuseScale = 1,
				EnvironmentSpecularScale = 1,
				GlobalShadows = true,
				ShadowSoftness = 0.3,
				FogColor = rgb(205, 220, 240),
				FogStart = 80,
				FogEnd = 1100,
			},
			atmos = {
				Density = 0.36,
				Offset = 0.12,
				Color = rgb(205, 218, 238),
				Decay = rgb(140, 155, 185),
				Glare = 0.25,
				Haze = 2.2,
			},
			cc = { TintColor = rgb(218, 233, 255), Saturation = -0.14, Contrast = 0.16, Brightness = 0.02 },
			bloom = { Intensity = 0.45, Size = 30, Threshold = 1.1 },
			rays = { Intensity = 0.07, Spread = 0.7 },
			dof = { FarIntensity = 0.18, FocusDistance = 55, InFocusRadius = 70, NearIntensity = 0 },
			sky = { StarCount = 0, CelestialBodiesShown = true, SunAngularSize = 11 },
			cuaca = "salju",
			dunia = "winter",
		},
		aurora = {
			nama = "Aurora Utara",
			light = {
				ClockTime = 0.5,
				Brightness = 1.4,
				Ambient = rgb(45, 60, 95),
				OutdoorAmbient = rgb(40, 58, 100),
				ExposureCompensation = 0.05,
				ColorShift_Top = rgb(90, 140, 255),
				ColorShift_Bottom = rgb(40, 70, 140),
				EnvironmentDiffuseScale = 1,
				EnvironmentSpecularScale = 1,
				GlobalShadows = true,
				FogColor = rgb(20, 30, 60),
				FogStart = 60,
				FogEnd = 700,
			},
			atmos = {
				Density = 0.30,
				Offset = 0,
				Color = rgb(60, 85, 140),
				Decay = rgb(20, 30, 70),
				Glare = 0,
				Haze = 1.6,
			},
			cc = { TintColor = rgb(190, 215, 255), Saturation = 0.05, Contrast = 0.18, Brightness = 0 },
			bloom = { Intensity = 0.8, Size = 40, Threshold = 0.9 },
			dof = { FarIntensity = 0.12, FocusDistance = 60, InFocusRadius = 80, NearIntensity = 0 },
			sky = { StarCount = 5000, MoonAngularSize = 14, CelestialBodiesShown = true },
			cuaca = "salju",
			dunia = "aurora",
		},
		fantasi = {
			nama = "Dunia Fantasi",
			light = {
				ClockTime = 19.2,
				Brightness = 1.8,
				Ambient = rgb(90, 70, 140),
				OutdoorAmbient = rgb(110, 80, 170),
				ExposureCompensation = 0.1,
				ColorShift_Top = rgb(255, 160, 230),
				ColorShift_Bottom = rgb(90, 60, 180),
				EnvironmentDiffuseScale = 1,
				EnvironmentSpecularScale = 1,
				GlobalShadows = true,
				FogColor = rgb(120, 80, 190),
				FogStart = 40,
				FogEnd = 800,
			},
			atmos = {
				Density = 0.33,
				Offset = 0.25,
				Color = rgb(190, 140, 230),
				Decay = rgb(255, 120, 190),
				Glare = 0.6,
				Haze = 2.6,
			},
			cc = { TintColor = rgb(255, 225, 255), Saturation = 0.28, Contrast = 0.12, Brightness = 0 },
			bloom = { Intensity = 0.9, Size = 36, Threshold = 0.95 },
			rays = { Intensity = 0.12, Spread = 0.9 },
			dof = { FarIntensity = 0.14, FocusDistance = 60, InFocusRadius = 80, NearIntensity = 0 },
			sky = { StarCount = 4000, MoonAngularSize = 22, SunAngularSize = 16, CelestialBodiesShown = true },
			dunia = "fantasi",
		},
		senja = {
			nama = "Senja Emas",
			light = {
				ClockTime = 17.9,
				Brightness = 2,
				Ambient = rgb(125, 88, 85),
				OutdoorAmbient = rgb(160, 113, 95),
				ExposureCompensation = 0.05,
				ColorShift_Top = rgb(255, 170, 100),
				ColorShift_Bottom = rgb(120, 80, 130),
				EnvironmentDiffuseScale = 1,
				EnvironmentSpecularScale = 1,
				GlobalShadows = true,
			},
			atmos = {
				Density = 0.30,
				Offset = 0.3,
				Color = rgb(255, 190, 150),
				Decay = rgb(255, 110, 80),
				Glare = 0.8,
				Haze = 1.8,
			},
			cc = { TintColor = rgb(255, 214, 180), Saturation = 0.2, Contrast = 0.1, Brightness = 0 },
			bloom = { Intensity = 0.5, Size = 30, Threshold = 1.1 },
			rays = { Intensity = 0.18, Spread = 1 },
			dof = { FarIntensity = 0.1, FocusDistance = 60, InFocusRadius = 90, NearIntensity = 0 },
		},
		malam = {
			nama = "Malam Bulan",
			light = {
				ClockTime = 0.2,
				Brightness = 1.1,
				Ambient = rgb(50, 62, 105),
				OutdoorAmbient = rgb(35, 45, 85),
				ExposureCompensation = -0.1,
				ColorShift_Top = rgb(120, 150, 255),
				ColorShift_Bottom = rgb(40, 50, 100),
				EnvironmentDiffuseScale = 1,
				EnvironmentSpecularScale = 1,
				GlobalShadows = true,
			},
			atmos = {
				Density = 0.28,
				Offset = 0,
				Color = rgb(70, 90, 140),
				Decay = rgb(30, 40, 80),
				Glare = 0,
				Haze = 1.4,
			},
			cc = { TintColor = rgb(175, 195, 255), Saturation = -0.05, Contrast = 0.14, Brightness = 0 },
			bloom = { Intensity = 0.6, Size = 34, Threshold = 1 },
			sky = { StarCount = 4500, MoonAngularSize = 18, CelestialBodiesShown = true },
		},
		badai = {
			nama = "Badai Petir",
			light = {
				ClockTime = 15,
				Brightness = 1,
				Ambient = rgb(95, 105, 120),
				OutdoorAmbient = rgb(100, 112, 128),
				ExposureCompensation = -0.25,
				ColorShift_Top = rgb(120, 130, 145),
				ColorShift_Bottom = rgb(60, 68, 80),
				EnvironmentDiffuseScale = 1,
				EnvironmentSpecularScale = 1,
				GlobalShadows = true,
				FogColor = rgb(110, 120, 135),
				FogStart = 20,
				FogEnd = 500,
			},
			atmos = {
				Density = 0.45,
				Offset = 0,
				Color = rgb(130, 140, 155),
				Decay = rgb(80, 90, 105),
				Glare = 0,
				Haze = 3.2,
			},
			cc = { TintColor = rgb(190, 200, 215), Saturation = -0.25, Contrast = 0.2, Brightness = 0 },
			bloom = { Intensity = 0.2, Size = 24, Threshold = 1.2 },
			sky = { StarCount = 0, CelestialBodiesShown = false },
			cuaca = "hujan",
			petir = true,
		},
	}

	----------------------------------------------------------------
	-- UTILITAS DUNIA
	----------------------------------------------------------------
	local function buatFolder(nama)
		local f = Instance.new("Folder")
		f.Name = nama
		f.Parent = workspace
		return f
	end

	local function P(parent, ukuran, cf, warna, bahan, extra)
		local p = Instance.new("Part")
		p.Size = ukuran
		p.CFrame = cf
		p.Color = warna
		p.Material = bahan or MAT.SmoothPlastic
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if extra then
			for k, v in pairs(extra) do
				pcall(function()
					p[k] = v
				end)
			end
		end
		p.Parent = parent
		return p
	end

	local function ambilAnchor()
		if anchor then
			return anchor
		end
		local root = getRoot(player.Character)
		local cam = workspace.CurrentCamera
		anchor = (root and root.Position) or (cam and cam.CFrame.Position) or Vector3.new(0, 20, 0)
		return anchor
	end

	-- Raycast ke bawah untuk menemukan permukaan tanah. Mengembalikan posisi, normal.
	local function tanah(x, z)
		local a = ambilAnchor()
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ex = {}
		if folderDunia then
			table.insert(ex, folderDunia)
		end
		if folderCuaca then
			table.insert(ex, folderCuaca)
		end
		if player.Character then
			table.insert(ex, player.Character)
		end
		params.FilterDescendantsInstances = ex
		local r = workspace:Raycast(Vector3.new(x, a.Y + 40, z), Vector3.new(0, -140, 0), params)
		if not r or r.Material == MAT.Water then
			return nil
		end
		local model = r.Instance:FindFirstAncestorOfClass("Model")
		if model and model:FindFirstChildOfClass("Humanoid") then
			return nil
		end
		return r.Position, r.Normal
	end

	local function titikAcak(rMin, rMax)
		local a = ambilAnchor()
		for _ = 1, 6 do
			local ang, r = rand(0, math.pi * 2), rand(rMin, rMax)
			local pos, n = tanah(a.X + math.cos(ang) * r, a.Z + math.sin(ang) * r)
			if pos then
				return pos, n
			end
		end
		return nil
	end

	local function tambahLampuDenyut(light, base, hz, amp)
		table.insert(denyut, { l = light, base = base, hz = hz or 1.6, amp = amp or 0.25, ph = rand(0, 6.28) })
	end

	----------------------------------------------------------------
	-- ENTITY: DUNIA SALJU
	----------------------------------------------------------------
	local function pohon(pos, s)
		local m = Instance.new("Model")
		m.Name = "Pine"
		P(
			m,
			Vector3.new(1.1 * s, 5 * s, 1.1 * s),
			CFrame.new(pos + Vector3.new(0, 2.5 * s, 0)),
			rgb(82, 58, 40),
			MAT.Wood
		)
		for i = 1, 4 do
			local d = (10 - i * 2) * s
			local y = (3.2 + (i - 1) * 2.4) * s
			local h = 2.8 * s
			P(
				m,
				Vector3.new(h, d, d),
				CFrame.new(pos + Vector3.new(0, y, 0)) * CFrame.Angles(0, 0, math.pi / 2),
				rgb(26, 72, 50),
				MAT.LeafyGrass,
				{ Shape = Enum.PartType.Cylinder }
			)
			P(
				m,
				Vector3.new(0.45 * s, d * 0.92, d * 0.92),
				CFrame.new(pos + Vector3.new(0, y + h / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2),
				rgb(246, 249, 255),
				MAT.Snow,
				{ Shape = Enum.PartType.Cylinder }
			)
		end
		m.Parent = folderDunia
	end

	local function tambalSalju()
		local pos, n = titikAcak(6, 85)
		if not pos or n.Y < 0.75 then
			return
		end
		local d = rand(5, 14)
		local up = math.abs(n.Y) > 0.99 and Vector3.new(0, 0, 1) or Vector3.new(0, 1, 0)
		P(
			folderDunia,
			Vector3.new(0.18, d, d * rand(0.7, 1)),
			CFrame.lookAt(pos + n * 0.06, pos + n * 1.06, up)
				* CFrame.Angles(0, math.pi / 2, 0)
				* CFrame.Angles(rand(0, 6.28), 0, 0),
			rgb(246, 249, 255),
			MAT.Snow,
			{ Shape = Enum.PartType.Cylinder, CastShadow = false }
		)
	end

	local function gundukan()
		local pos = titikAcak(8, 80)
		if not pos then
			return
		end
		local w = rand(3, 8)
		local h = w * rand(0.35, 0.55)
		local p = P(
			folderDunia,
			Vector3.new(w, h, w * rand(0.8, 1.1)),
			CFrame.new(pos + Vector3.new(0, -h * 0.15, 0)) * CFrame.Angles(0, rand(0, 6.28), 0),
			rgb(244, 247, 255),
			MAT.Snow
		)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	end

	local function manusiaSalju(pos)
		local a = ambilAnchor()
		local base = CFrame.lookAt(pos, Vector3.new(a.X, pos.Y, a.Z))
		local m = Instance.new("Model")
		m.Name = "Snowman"
		local putih = rgb(247, 250, 255)
		local function bola(r, off, warna, bahan)
			return P(
				m,
				Vector3.new(r * 2, r * 2, r * 2),
				base * CFrame.new(off),
				warna or putih,
				bahan or MAT.Snow,
				{ Shape = Enum.PartType.Ball }
			)
		end
		bola(2.1, Vector3.new(0, 1.9, 0))
		bola(1.55, Vector3.new(0, 4.6, 0))
		bola(1.1, Vector3.new(0, 6.6, 0))
		local hitam = rgb(25, 25, 30)
		bola(0.12, Vector3.new(-0.38, 6.85, -1.02), hitam, MAT.SmoothPlastic)
		bola(0.12, Vector3.new(0.38, 6.85, -1.02), hitam, MAT.SmoothPlastic)
		for _, y in ipairs({ 5.0, 4.5, 4.0 }) do
			bola(0.14, Vector3.new(0, y, -1.5), hitam, MAT.SmoothPlastic)
		end
		P(
			m,
			Vector3.new(1.3, 0.28, 0.28),
			base * CFrame.new(0, 6.6, -1.6) * CFrame.Angles(0, math.pi / 2, 0),
			rgb(255, 130, 30),
			MAT.SmoothPlastic,
			{ Shape = Enum.PartType.Cylinder }
		)
		P(
			m,
			Vector3.new(0.5, 2.7, 2.7),
			base * CFrame.new(0, 5.75, 0) * CFrame.Angles(0, 0, math.pi / 2),
			rgb(200, 40, 50),
			MAT.Fabric,
			{ Shape = Enum.PartType.Cylinder }
		)
		P(
			m,
			Vector3.new(0.2, 2.5, 2.5),
			base * CFrame.new(0, 7.55, 0) * CFrame.Angles(0, 0, math.pi / 2),
			hitam,
			MAT.Fabric,
			{ Shape = Enum.PartType.Cylinder }
		)
		P(
			m,
			Vector3.new(1.4, 1.5, 1.5),
			base * CFrame.new(0, 8.2, 0) * CFrame.Angles(0, 0, math.pi / 2),
			hitam,
			MAT.Fabric,
			{ Shape = Enum.PartType.Cylinder }
		)
		for _, sisi in ipairs({ -1, 1 }) do
			P(
				m,
				Vector3.new(0.25, 0.25, 3.2),
				base
					* CFrame.new(sisi * 2.2, 5.4, 0)
					* CFrame.Angles(0, 0, sisi * 0.6)
					* CFrame.Angles(0, math.rad(90), 0),
				rgb(90, 62, 40),
				MAT.Wood
			)
		end
		m.Parent = folderDunia
	end

	local function apiUnggun(pos)
		local m = Instance.new("Model")
		m.Name = "Campfire"
		for i = 1, 4 do
			P(
				m,
				Vector3.new(3.4, 0.5, 0.5),
				CFrame.new(pos + Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, i * math.pi / 4, 0.28),
				rgb(70, 48, 32),
				MAT.Wood,
				{ Shape = Enum.PartType.Cylinder }
			)
		end
		for i = 1, 9 do
			local ang = i / 9 * math.pi * 2
			local r = rand(0.45, 0.7)
			P(
				m,
				Vector3.new(r * 2, r * 1.5, r * 2),
				CFrame.new(pos + Vector3.new(math.cos(ang) * 2.3, 0.3, math.sin(ang) * 2.3)),
				rgb(110, 112, 120),
				MAT.Slate,
				{ Shape = Enum.PartType.Ball }
			)
		end
		local inti = P(
			m,
			Vector3.new(1, 1, 1),
			CFrame.new(pos + Vector3.new(0, 0.9, 0)),
			rgb(255, 120, 30),
			MAT.SmoothPlastic,
			{ Transparency = 1, CastShadow = false }
		)
		local api = Instance.new("Fire")
		api.Size = 6
		api.Heat = 9
		api.Color = rgb(255, 150, 40)
		api.SecondaryColor = rgb(255, 60, 0)
		api.Parent = inti
		local asap = Instance.new("Smoke")
		asap.Size = 5
		asap.Opacity = 0.18
		asap.RiseVelocity = 4
		asap.Color = rgb(150, 150, 155)
		asap.Parent = inti
		local lampu = Instance.new("PointLight")
		lampu.Color = rgb(255, 150, 70)
		lampu.Range = 30
		lampu.Brightness = 2.6
		lampu.Parent = inti
		tambahLampuDenyut(lampu, 2.6, 9, 0.35)
		m.Parent = folderDunia
	end

	local function serigala(pusat, radius, kecepatan, arah)
		local m = Instance.new("Model")
		m.Name = "Wolf"
		local bulu, gelap = rgb(228, 232, 240), rgb(150, 158, 172)
		local bagian, kaki = {}, {}
		local function add(ukuran, off, warna)
			local p = P(m, ukuran, CFrame.new(), warna or bulu, MAT.Fabric)
			table.insert(bagian, { p = p, cf = CFrame.new(off) })
		end
		add(Vector3.new(1.7, 1.7, 4.2), Vector3.new(0, 2.5, 0))
		add(Vector3.new(1.3, 1.3, 1.5), Vector3.new(0, 3.0, -2.6))
		add(Vector3.new(0.7, 0.6, 1.1), Vector3.new(0, 2.8, -3.6), gelap)
		add(Vector3.new(0.35, 0.7, 0.3), Vector3.new(-0.45, 3.9, -2.4), gelap)
		add(Vector3.new(0.35, 0.7, 0.3), Vector3.new(0.45, 3.9, -2.4), gelap)
		add(Vector3.new(0.6, 0.6, 2.0), Vector3.new(0, 2.9, 3.0))
		for _, x in ipairs({ -0.55, 0.55 }) do
			for _, z in ipairs({ -1.5, 1.5 }) do
				local p = P(m, Vector3.new(0.5, 1.9, 0.5), CFrame.new(), gelap, MAT.Fabric)
				table.insert(
					kaki,
					{ p = p, hip = Vector3.new(x, 1.9, z), fase = ((x > 0) == (z > 0)) and 0 or math.pi }
				)
			end
		end
		m.Parent = folderDunia

		local sudut = rand(0, 6.28)
		local yAkhir = pusat.Y
		local terakhir = 0
		tambahAnim("dunia", function(dt, t)
			if not m.Parent then
				return false
			end
			sudut = sudut + arah * kecepatan / radius * dt
			local x, z = pusat.X + math.cos(sudut) * radius, pusat.Z + math.sin(sudut) * radius
			if t - terakhir > 0.25 then
				terakhir = t
				local g = tanah(x, z)
				if g then
					yAkhir = yAkhir + (g.Y - yAkhir) * 0.5
				end
			end
			local pos = Vector3.new(x, yAkhir, z)
			local tangen = Vector3.new(-math.sin(sudut) * arah, 0, math.cos(sudut) * arah)
			local base = CFrame.lookAt(pos, pos + tangen)
			for _, b in ipairs(bagian) do
				b.p.CFrame = base * b.cf
			end
			for _, k in ipairs(kaki) do
				local sw = math.sin(t * 6 + k.fase) * 0.5
				k.p.CFrame = base * CFrame.new(k.hip) * CFrame.Angles(sw, 0, 0) * CFrame.new(0, -0.95, 0)
			end
		end)
	end

	-- Kabut tipis di permukaan tanah
	local function kabutTanah(warna, rate)
		local a = ambilAnchor()
		local g = tanah(a.X, a.Z)
		local y = (g and g.Y or (a.Y - 3)) + 2
		local p = P(
			folderDunia,
			Vector3.new(170, 1, 170),
			CFrame.new(a.X, y, a.Z),
			warna,
			MAT.SmoothPlastic,
			{ Transparency = 1, CastShadow = false }
		)
		local e = Instance.new("ParticleEmitter")
		e.Texture = TEX_LEMBUT
		e.Color = ColorSequence.new(warna)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 16), NumberSequenceKeypoint.new(1, 26) })
		e.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.88),
			NumberSequenceKeypoint.new(0.7, 0.9),
			NumberSequenceKeypoint.new(1, 1),
		})
		e.Lifetime = NumberRange.new(9, 13)
		e.Speed = NumberRange.new(0.5, 1.5)
		e.Rate = rate
		e.Rotation = NumberRange.new(0, 360)
		e.RotSpeed = NumberRange.new(-5, 5)
		e.LightInfluence = 0.5
		e.EmissionDirection = Enum.NormalId.Top
		e.Parent = p
	end

	-- Aurora: pita cahaya bergelombang di langit
	local function aurora()
		local a = ambilAnchor()
		local hijau, teal, ungu = rgb(70, 255, 170), rgb(60, 230, 220), rgb(180, 110, 255)
		local pita = {}
		for r = 1, 2 do
			local arah = (r == 1) and 0.35 or -0.5
			for i = 1, 12 do
				local f = (i - 1) / 11
				local warna = (f < 0.5) and hijau:Lerp(teal, f * 2) or teal:Lerp(ungu, (f - 0.5) * 2)
				local p = P(
					folderDunia,
					Vector3.new(24, 46, 0.2),
					CFrame.new(a),
					rgb(255, 255, 255),
					MAT.SmoothPlastic,
					{ Transparency = 1, CastShadow = false }
				)
				for _, sisi in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
					local sg = Instance.new("SurfaceGui")
					sg.Face = sisi
					sg.LightInfluence = 0
					sg.AlwaysOnTop = false
					pcall(function()
						sg.Brightness = 2
					end)
					sg.Parent = p
					local fr = Instance.new("Frame")
					fr.Size = UDim2.fromScale(1, 1)
					fr.BorderSizePixel = 0
					fr.BackgroundColor3 = warna
					fr.Parent = sg
					local g = Instance.new("UIGradient")
					g.Rotation = 90
					g.Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.55, 0.78),
						NumberSequenceKeypoint.new(0.92, 0.3),
						NumberSequenceKeypoint.new(1, 0.5),
					})
					g.Parent = fr
				end
				table.insert(pita, { p = p, f = f, r = r, arah = arah })
			end
		end
		tambahAnim("dunia", function(dt, t)
			for _, s in ipairs(pita) do
				local sepanjang = Vector3.new(math.cos(s.arah), 0, math.sin(s.arah))
				local tegak = Vector3.new(-sepanjang.Z, 0, sepanjang.X)
				local gel = math.sin(t * 0.35 + s.f * 5 + s.r)
				local pos = a
					+ sepanjang * ((s.f - 0.5) * 260)
					+ tegak * (110 + s.r * 30 + gel * 14)
					+ Vector3.new(0, 85 + math.sin(t * 0.5 + s.f * 4) * 9, 0)
				s.p.CFrame = CFrame.lookAt(pos, pos + tegak)
			end
		end)
	end

	----------------------------------------------------------------
	-- ENTITY: DUNIA FANTASI
	----------------------------------------------------------------
	local function pulau(pos, s)
		local m = Instance.new("Model")
		m.Name = "FloatingIsland"
		local bagian = {}
		local function add(ukuran, cf, warna, bahan, extra)
			local p = P(m, ukuran, CFrame.new(), warna, bahan, extra)
			table.insert(bagian, { p = p, cf = cf })
		end
		local rotSilinder = CFrame.Angles(0, 0, math.pi / 2)
		local silinder = { Shape = Enum.PartType.Cylinder }
		add(
			Vector3.new(2 * s, 24 * s, 24 * s),
			CFrame.new(0, 0, 0) * rotSilinder,
			rgb(92, 170, 86),
			MAT.Grass,
			silinder
		)
		add(
			Vector3.new(1.5 * s, 23 * s, 23 * s),
			CFrame.new(0, -1.75 * s, 0) * rotSilinder,
			rgb(110, 80, 56),
			MAT.Ground,
			silinder
		)
		local batu = rgb(96, 98, 112)
		add(Vector3.new(4 * s, 18 * s, 18 * s), CFrame.new(0, -4.5 * s, 0) * rotSilinder, batu, MAT.Slate, silinder)
		add(Vector3.new(4 * s, 12 * s, 12 * s), CFrame.new(0, -8.5 * s, 0) * rotSilinder, batu, MAT.Slate, silinder)
		add(Vector3.new(4 * s, 7 * s, 7 * s), CFrame.new(0, -12.5 * s, 0) * rotSilinder, batu, MAT.Slate, silinder)
		add(Vector3.new(3 * s, 3 * s, 3 * s), CFrame.new(0, -15.5 * s, 0) * rotSilinder, batu, MAT.Slate, silinder)
		-- pohon sakura
		add(Vector3.new(0.9 * s, 5 * s, 0.9 * s), CFrame.new(-3 * s, 3.5 * s, -2 * s), rgb(90, 62, 44), MAT.Wood)
		add(
			Vector3.new(6.5 * s, 6.5 * s, 6.5 * s),
			CFrame.new(-3 * s, 7.5 * s, -2 * s),
			rgb(255, 150, 200),
			MAT.SmoothPlastic,
			{ Shape = Enum.PartType.Ball }
		)
		add(
			Vector3.new(4.5 * s, 4.5 * s, 4.5 * s),
			CFrame.new(-1 * s, 9 * s, -3 * s),
			rgb(255, 175, 215),
			MAT.SmoothPlastic,
			{ Shape = Enum.PartType.Ball }
		)
		-- kristal
		local kr = P(
			m,
			Vector3.new(1.6 * s, 5 * s, 1.6 * s),
			CFrame.new(),
			rgb(90, 220, 255),
			MAT.Neon,
			{ Transparency = 0.15, CastShadow = false }
		)
		table.insert(bagian, { p = kr, cf = CFrame.new(5 * s, 3.5 * s, 3 * s) * CFrame.Angles(0.2, 0.6, 0.15) })
		local lampu = Instance.new("PointLight")
		lampu.Color = rgb(90, 220, 255)
		lampu.Range = 22
		lampu.Brightness = 2
		lampu.Parent = kr
		tambahLampuDenyut(lampu, 2, 1.2, 0.3)
		m.Parent = folderDunia

		local fase = rand(0, 6.28)
		tambahAnim("dunia", function(dt, t)
			if not m.Parent then
				return false
			end
			local base = CFrame.new(pos.X, pos.Y + math.sin(t * 0.5 + fase) * 2, pos.Z)
				* CFrame.Angles(0, t * 0.03 + fase, 0)
			for _, b in ipairs(bagian) do
				b.p.CFrame = base * b.cf
			end
		end)
	end

	local function kristal()
		local pos = titikAcak(8, 80)
		if not pos then
			return
		end
		local palet = { rgb(90, 220, 255), rgb(200, 110, 255), rgb(255, 120, 200), rgb(120, 255, 190) }
		local warna = palet[math.random(1, #palet)]
		local m = Instance.new("Model")
		m.Name = "Crystal"
		for i = 1, math.random(3, 5) do
			local h = rand(2.5, 7)
			local p = P(
				m,
				Vector3.new(h * 0.28, h, h * 0.28),
				CFrame.new(pos + Vector3.new(rand(-1.5, 1.5), h * 0.45, rand(-1.5, 1.5)))
					* CFrame.Angles(rand(-0.35, 0.35), rand(0, 6.28), rand(-0.35, 0.35)),
				warna,
				MAT.Neon,
				{ Transparency = 0.18, CastShadow = false }
			)
			if i == 1 then
				local l = Instance.new("PointLight")
				l.Color = warna
				l.Range = 14
				l.Brightness = 1.6
				l.Parent = p
				tambahLampuDenyut(l, 1.6, 1.4, 0.3)
			end
		end
		m.Parent = folderDunia
	end

	local function jamur()
		local pos = titikAcak(6, 70)
		if not pos then
			return
		end
		local s = rand(0.8, 2.2)
		local warna = (math.random() < 0.5) and rgb(90, 230, 255) or rgb(220, 120, 255)
		local m = Instance.new("Model")
		m.Name = "Mushroom"
		P(
			m,
			Vector3.new(0.5 * s, 1.4 * s, 0.5 * s),
			CFrame.new(pos + Vector3.new(0, 0.7 * s, 0)),
			rgb(240, 232, 215),
			MAT.SmoothPlastic
		)
		local topi = P(
			m,
			Vector3.new(2.4 * s, 1.3 * s, 2.4 * s),
			CFrame.new(pos + Vector3.new(0, 1.5 * s, 0)),
			warna,
			MAT.Neon,
			{ Transparency = 0.1, CastShadow = false }
		)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = topi
		local l = Instance.new("PointLight")
		l.Color = warna
		l.Range = 10
		l.Brightness = 1.2
		l.Parent = topi
		tambahLampuDenyut(l, 1.2, 1.0, 0.25)
		m.Parent = folderDunia
	end

	local function pohonFantasi()
		local pos = titikAcak(12, 90)
		if not pos then
			return
		end
		local s = rand(0.9, 1.7)
		local m = Instance.new("Model")
		m.Name = "FantasyTree"
		P(
			m,
			Vector3.new(1.6 * s, 9 * s, 1.6 * s),
			CFrame.new(pos + Vector3.new(0, 4.5 * s, 0)),
			rgb(70, 50, 70),
			MAT.Wood
		)
		local daun = { rgb(255, 140, 210), rgb(200, 130, 255), rgb(255, 170, 230) }
		local offs =
			{ Vector3.new(0, 11, 0), Vector3.new(3.2, 9, 1), Vector3.new(-3, 9.4, -1.2), Vector3.new(0.5, 8.4, -3.2) }
		for i, o in ipairs(offs) do
			local d = ((i == 1) and 8 or 6) * s
			P(
				m,
				Vector3.new(d, d, d),
				CFrame.new(pos + o * s),
				daun[(i % 3) + 1],
				MAT.SmoothPlastic,
				{ Shape = Enum.PartType.Ball }
			)
		end
		m.Parent = folderDunia
	end

	local function kunangKunang(jumlah)
		local a = ambilAnchor()
		local daftar = {}
		for _ = 1, jumlah do
			local p = P(
				folderDunia,
				Vector3.new(0.4, 0.4, 0.4),
				CFrame.new(a),
				rgb(200, 255, 120),
				MAT.Neon,
				{ Shape = Enum.PartType.Ball, CastShadow = false }
			)
			local l = Instance.new("PointLight")
			l.Color = rgb(200, 255, 120)
			l.Range = 8
			l.Brightness = 1.2
			l.Parent = p
			local ang, r = rand(0, 6.28), rand(8, 65)
			table.insert(daftar, {
				p = p,
				l = l,
				cx = a.X + math.cos(ang) * r,
				cz = a.Z + math.sin(ang) * r,
				cy = a.Y + rand(1.5, 9),
				rx = rand(2, 6),
				ry = rand(0.8, 2.5),
				s1 = rand(0.2, 0.6),
				s2 = rand(0.3, 0.8),
				ph = rand(0, 6.28),
			})
		end
		tambahAnim("dunia", function(dt, t)
			for _, f in ipairs(daftar) do
				if not f.p.Parent then
					return false
				end
				f.p.CFrame = CFrame.new(
					f.cx + math.sin(t * f.s1 + f.ph) * f.rx,
					f.cy + math.sin(t * f.s2 + f.ph) * f.ry,
					f.cz + math.cos(t * f.s1 + f.ph) * f.rx
				)
				f.l.Brightness = 0.7 + 0.6 * (0.5 + 0.5 * math.sin(t * 3 + f.ph * 3))
			end
		end)
	end

	local function debuSihir()
		local a = ambilAnchor()
		local p = P(
			folderDunia,
			Vector3.new(150, 30, 150),
			CFrame.new(a + Vector3.new(0, 14, 0)),
			rgb(255, 255, 255),
			MAT.SmoothPlastic,
			{ Transparency = 1, CastShadow = false }
		)
		local e = Instance.new("ParticleEmitter")
		e.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(255, 150, 230)),
			ColorSequenceKeypoint.new(1, rgb(120, 230, 255)),
		})
		e.Size = NumberSequence.new(0.35)
		e.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.1),
			NumberSequenceKeypoint.new(0.8, 0.2),
			NumberSequenceKeypoint.new(1, 1),
		})
		e.LightEmission = 1
		e.Lifetime = NumberRange.new(6, 9)
		e.Speed = NumberRange.new(0.5, 2)
		e.Rate = 22 * kualitas
		e.Acceleration = Vector3.new(0, 0.4, 0)
		e.RotSpeed = NumberRange.new(-60, 60)
		e.Parent = p
	end

	local function naga(pusat)
		local m = Instance.new("Model")
		m.Name = "Dragon"
		local JUM = 11
		local seg = {}
		for i = 1, JUM do
			local r = (i == 1) and 2.2 or math.max(0.45, 2.0 - (i - 2) * 0.17)
			local p = P(
				m,
				Vector3.new(r * 2, r * 2, r * 2),
				CFrame.new(),
				(i == 1) and rgb(88, 40, 150) or rgb(62, 28, 112),
				MAT.SmoothPlastic,
				{ Shape = Enum.PartType.Ball }
			)
			table.insert(seg, p)
		end
		local mata = {}
		for _, sisi in ipairs({ -1, 1 }) do
			local e = P(
				m,
				Vector3.new(0.5, 0.5, 0.5),
				CFrame.new(),
				rgb(255, 80, 60),
				MAT.Neon,
				{ Shape = Enum.PartType.Ball, CastShadow = false }
			)
			table.insert(mata, { p = e, cf = CFrame.new(sisi * 0.9, 0.5, -1.7) })
			local tanduk = P(m, Vector3.new(0.35, 1.8, 0.35), CFrame.new(), rgb(230, 220, 200), MAT.SmoothPlastic)
			table.insert(
				mata,
				{ p = tanduk, cf = CFrame.new(sisi * 0.9, 1.9, 0.4) * CFrame.Angles(-0.5, 0, sisi * 0.25) }
			)
		end
		local lampu = Instance.new("PointLight")
		lampu.Color = rgb(255, 120, 90)
		lampu.Range = 20
		lampu.Brightness = 1.5
		lampu.Parent = seg[1]
		local sayap = {}
		for _, sisi in ipairs({ -1, 1 }) do
			local w = P(
				m,
				Vector3.new(14, 0.25, 7),
				CFrame.new(),
				rgb(120, 40, 140),
				MAT.SmoothPlastic,
				{ Transparency = 0.12 }
			)
			table.insert(sayap, { p = w, sisi = sisi })
		end
		m.Parent = folderDunia

		local R = 70
		local function jejak(tt)
			local ang = tt * 0.18
			return pusat + Vector3.new(math.cos(ang) * R, 55 + math.sin(tt * 0.7) * 6, math.sin(ang) * R)
		end
		tambahAnim("dunia", function(dt, t)
			if not m.Parent then
				return false
			end
			local posisi = {}
			for i = 1, JUM do
				posisi[i] = jejak(t - (i - 1) * 0.35)
			end
			local depan = jejak(t + 0.1)
			local cfs = {}
			for i = 1, JUM do
				local target = (i == 1) and depan or posisi[i - 1]
				cfs[i] = CFrame.lookAt(posisi[i], target)
				seg[i].CFrame = cfs[i]
			end
			for _, b in ipairs(mata) do
				b.p.CFrame = cfs[1] * b.cf
			end
			local flap = math.sin(t * 3) * 0.7 + 0.15
			for _, w in ipairs(sayap) do
				w.p.CFrame = cfs[3]
					* CFrame.new(w.sisi * 1.5, 1, 0)
					* CFrame.Angles(0, 0, w.sisi * flap)
					* CFrame.new(w.sisi * 7, 0, 0)
			end
		end)
	end

	local function portal()
		local pos = titikAcak(30, 60)
		if not pos then
			return
		end
		local a = ambilAnchor()
		local R = 8
		local pusat = pos + Vector3.new(0, R + 1.5, 0)
		local base = CFrame.lookAt(pusat, Vector3.new(a.X, pusat.Y, a.Z))
		local m = Instance.new("Model")
		m.Name = "Portal"
		local neon = {}
		for i = 1, 28 do
			local ang = i / 28 * math.pi * 2
			local rot = CFrame.Angles(0, 0, ang + math.pi / 2)
			P(
				m,
				Vector3.new(2.6, 1.5, 1.8),
				base * CFrame.new(math.cos(ang) * R, math.sin(ang) * R, 0) * rot,
				rgb(70, 70, 92),
				MAT.Slate
			)
			local n = P(
				m,
				Vector3.new(2.4, 0.4, 0.4),
				base * CFrame.new(math.cos(ang) * (R - 1), math.sin(ang) * (R - 1), 0) * rot,
				rgb(190, 110, 255),
				MAT.Neon,
				{ CastShadow = false }
			)
			table.insert(neon, n)
		end
		local disc = P(
			m,
			Vector3.new(0.3, (R - 1.4) * 2, (R - 1.4) * 2),
			base * CFrame.Angles(0, math.pi / 2, 0),
			rgb(150, 90, 255),
			MAT.Neon,
			{ Shape = Enum.PartType.Cylinder, Transparency = 0.55, CastShadow = false }
		)
		local l = Instance.new("PointLight")
		l.Color = rgb(170, 110, 255)
		l.Range = 28
		l.Brightness = 2.4
		l.Parent = disc
		local e = Instance.new("ParticleEmitter")
		e.Color = ColorSequence.new(rgb(190, 130, 255), rgb(120, 230, 255))
		e.Size = NumberSequence.new(0.5)
		e.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.1),
			NumberSequenceKeypoint.new(1, 1),
		})
		e.LightEmission = 1
		e.Lifetime = NumberRange.new(2, 3.5)
		e.Speed = NumberRange.new(1, 3)
		e.Rate = 30
		e.Parent = disc
		m.Parent = folderDunia
		tambahAnim("dunia", function(dt, t)
			if not m.Parent then
				return false
			end
			disc.Transparency = 0.5 + 0.1 * math.sin(t * 2)
			l.Brightness = 2.4 + 0.5 * math.sin(t * 2.4)
			for i, n in ipairs(neon) do
				n.Transparency = 0.1 + 0.3 * (0.5 + 0.5 * math.sin(t * 3 - i * 0.5))
			end
		end)
	end

	----------------------------------------------------------------
	-- BANGUN / HAPUS DUNIA
	----------------------------------------------------------------
	local function hapusDunia()
		hapusAnim("dunia")
		denyut = {}
		if folderDunia then
			pcall(function()
				folderDunia:Destroy()
			end)
			folderDunia = nil
		end
	end

	local function bangunDunia(kunci)
		hapusDunia()
		folderDunia = buatFolder("DoyProject_World")
		local a = ambilAnchor()
		local q = kualitas

		if kunci == "winter" or kunci == "aurora" then
			for _ = 1, math.floor(22 * q) do
				local pos = titikAcak(14, 95)
				if pos then
					pohon(pos, rand(0.8, 1.6))
				end
			end
			for _ = 1, math.floor(48 * q) do
				tambalSalju()
			end
			for _ = 1, math.floor(14 * q) do
				gundukan()
			end
			for _ = 1, 3 do
				local pos = titikAcak(12, 40)
				if pos then
					manusiaSalju(pos)
				end
			end
			local pu = titikAcak(10, 18)
			if pu then
				apiUnggun(pu)
			end
			serigala(a, 32, 6, 1)
			if q >= 1 then
				serigala(a, 52, 5, -1)
			end
			kabutTanah(rgb(225, 235, 250), 7 * q)
			if kunci == "aurora" then
				aurora()
			end
		elseif kunci == "fantasi" then
			local mulai = rand(0, 6.28)
			for i = 1, 3 do
				local ang = mulai + i * 2.1
				local r = rand(45, 85)
				pulau(a + Vector3.new(math.cos(ang) * r, rand(40, 85), math.sin(ang) * r), rand(0.8, 1.3))
			end
			for _ = 1, math.floor(12 * q) do
				kristal()
			end
			for _ = 1, math.floor(16 * q) do
				jamur()
			end
			for _ = 1, math.floor(10 * q) do
				pohonFantasi()
			end
			kunangKunang(math.floor(36 * q))
			debuSihir()
			naga(a)
			portal()
			kabutTanah(rgb(200, 170, 240), 8 * q)
		end

		if #denyut > 0 then
			tambahAnim("dunia", function(dt, t)
				for _, d in ipairs(denyut) do
					if d.l.Parent then
						d.l.Brightness = d.base
							* (1 - d.amp + d.amp * (0.5 + 0.5 * math.sin(t * d.hz + d.ph)) * 2 * 0.5 + d.amp * 0.5)
					end
				end
			end)
		end
	end

	----------------------------------------------------------------
	-- CUACA
	----------------------------------------------------------------
	local function hentikanCuaca()
		hapusAnim("cuaca")
		if folderCuaca then
			pcall(function()
				folderCuaca:Destroy()
			end)
			folderCuaca = nil
		end
		weatherPart = nil
		cuacaMode = nil
	end

	local function mulaiCuaca(mode)
		hentikanCuaca()
		local a = ambilAnchor()
		folderCuaca = buatFolder("DoyProject_Weather")
		cuacaMode = mode
		local q = kualitas

		local part = P(
			folderCuaca,
			Vector3.new(190, 1, 190),
			CFrame.new(a + Vector3.new(0, 55, 0)),
			rgb(255, 255, 255),
			MAT.SmoothPlastic,
			{ Transparency = 1, CastShadow = false }
		)
		part.Name = "Emitter"
		weatherPart = part

		local function emitter(props)
			local e = Instance.new("ParticleEmitter")
			e.Texture = TEX_LEMBUT
			e.EmissionDirection = Enum.NormalId.Bottom
			e.LockedToPart = false
			for k, v in pairs(props) do
				pcall(function()
					e[k] = v
				end)
			end
			e.Parent = part
			return e
		end

		if mode == "salju" then
			local pudar = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.08, 0.15),
				NumberSequenceKeypoint.new(0.9, 0.2),
				NumberSequenceKeypoint.new(1, 1),
			})
			emitter({
				Color = ColorSequence.new(rgb(255, 255, 255)),
				Size = NumberSequence.new(0.3),
				Transparency = pudar,
				Rate = 380 * q,
				Lifetime = NumberRange.new(7, 9),
				Speed = NumberRange.new(5, 8),
				Acceleration = Vector3.new(1.5, 0, 0.8),
				RotSpeed = NumberRange.new(-40, 40),
				Rotation = NumberRange.new(0, 360),
				SpreadAngle = Vector2.new(8, 8),
				LightInfluence = 0.7,
				LightEmission = 0.15,
			})
			emitter({
				Color = ColorSequence.new(rgb(240, 247, 255)),
				Size = NumberSequence.new(0.12),
				Transparency = pudar,
				Rate = 650 * q,
				Lifetime = NumberRange.new(10, 13),
				Speed = NumberRange.new(3, 5),
				Acceleration = Vector3.new(2, 0, 1),
				RotSpeed = NumberRange.new(-60, 60),
				Rotation = NumberRange.new(0, 360),
				SpreadAngle = Vector2.new(12, 12),
				LightInfluence = 0.7,
				LightEmission = 0.1,
			})
		else
			-- Hujan: partikel memanjang searah gerak. Jika tetes tampak gepeng/horizontal, ubah Squash menjadi negatif.
			emitter({
				Color = ColorSequence.new(rgb(170, 190, 215)),
				Size = NumberSequence.new(2.5),
				Squash = NumberSequence.new(0.9),
				Transparency = NumberSequence.new(0.55),
				Orientation = Enum.ParticleOrientation.VelocityParallel,
				Rate = 1400 * q,
				Lifetime = NumberRange.new(0.5, 0.6),
				Speed = NumberRange.new(110, 130),
				Acceleration = Vector3.new(6, -40, 3),
				SpreadAngle = Vector2.new(2, 2),
				LightInfluence = 0.5,
			})
		end

		-- Opsional: area cuaca mengikuti avatar
		tambahAnim("cuaca", function()
			if not part.Parent then
				return false
			end
			if ikutiAvatar then
				local root = getRoot(player.Character)
				if root then
					part.CFrame = CFrame.new(root.Position + Vector3.new(0, 55, 0))
				end
			end
		end)
	end

	local function petir(kunci, expAsli)
		local nanti = os.clock() + rand(4, 9)
		tambahAnim("cuaca", function(dt, t)
			if presetAktif ~= kunci then
				return false
			end
			if t >= nanti then
				nanti = t + rand(7, 16)
				task.spawn(function()
					for _, jeda in ipairs({ 0.05, 0.07, 0.05, 0.14 }) do
						if presetAktif ~= kunci then
							return
						end
						Lighting.ExposureCompensation = expAsli + 1.8
						task.wait(0.05)
						Lighting.ExposureCompensation = expAsli
						task.wait(jeda)
					end
				end)
			end
		end)
	end

	----------------------------------------------------------------
	-- TERAPKAN PRESET
	----------------------------------------------------------------
	local function terapkanAtmos()
		local p = PRESET[presetAktif]
		local dasar = p and p.atmos
		if kabutOn then
			local t = {}
			for k, v in
				pairs(dasar or { Color = rgb(205, 218, 238), Decay = rgb(95, 110, 145), Glare = 0.12, Offset = 0.05 })
			do
				t[k] = v
			end
			t.Density = math.max(t.Density or 0, 0.4)
			t.Haze = math.max(t.Haze or 0, 2.4)
			setAtmosphere(t)
		else
			setAtmosphere(dasar)
		end
	end

	local function sinkron()
		if swSalju then
			swSalju.set(cuacaMode == "salju")
		end
		if swHujan then
			swHujan.set(cuacaMode == "hujan")
		end
		if swKabut then
			swKabut.set(kabutOn)
		end
		if swBloom then
			swBloom.set(efek.Bloom ~= nil)
		end
		if swRays then
			swRays.set(efek.Rays ~= nil)
		end
		if swDof then
			swDof.set(efek.Dof ~= nil)
		end
		if lblAktif then
			local p = PRESET[presetAktif]
			lblAktif.Text = "Preset aktif: " .. (p and p.nama or "Normal")
		end
	end

	local function terapkanPreset(kunci)
		presetAktif = kunci
		hentikanCuaca()
		hapusDunia()
		pulihLighting()

		local p = PRESET[kunci]
		if not p then
			setEfek("Color", nil, nil)
			setEfek("Bloom", nil, nil)
			setEfek("Rays", nil, nil)
			setEfek("Dof", nil, nil)
			setAtmosphere(nil)
			kabutOn = false
			pulihSky()
			anchor = nil
			sinkron()
			return
		end

		terapkanLighting(p.light)
		setEfek("Color", "ColorCorrectionEffect", p.cc)
		setEfek("Bloom", "BloomEffect", p.bloom)
		setEfek("Rays", "SunRaysEffect", p.rays)
		setEfek("Dof", "DepthOfFieldEffect", p.dof)
		terapkanAtmos()
		if p.sky then
			setSky(p.sky)
		else
			pulihSky()
		end
		if p.cuaca then
			mulaiCuaca(p.cuaca)
		end
		if p.petir then
			petir(kunci, p.light.ExposureCompensation or 0)
		end
		if entityOn and p.dunia then
			bangunDunia(p.dunia)
		end
		sinkron()
	end

	----------------------------------------------------------------
	-- UI
	----------------------------------------------------------------
	local sPreset = UI.seksi(hal, "Dunia HD Realistis")
	UI.catatan(
		sPreset,
		"Pilih tema dunia. Pencahayaan, atmosfer, post-processing, langit, cuaca, dan entity dipasang sekaligus di sekitar posisimu saat ini."
	)
	lblAktif = UI.label(sPreset, "Preset aktif: Normal", 12, C.aksen2, Enum.Font.BuilderSansBold)
	lblAktif.Size = UDim2.new(1, 0, 0, 18)
	UI.tambah(sPreset, lblAktif)

	local barisPreset = Instance.new("Frame")
	barisPreset.Size = UDim2.new(1, 0, 0, 114)
	barisPreset.BackgroundTransparency = 1
	local gridPreset = Instance.new("UIGridLayout")
	gridPreset.CellSize = UDim2.new(1 / 3, -6, 0, 34)
	gridPreset.CellPadding = UDim2.new(0, 9, 0, 6)
	gridPreset.SortOrder = Enum.SortOrder.LayoutOrder
	gridPreset.Parent = barisPreset
	UI.tambah(sPreset, barisPreset)

	local TOMBOL_PRESET = {
		{ "normal", "Normal", C.input },
		{ "winter", "❄ Winter HD", Color3.fromRGB(75, 133, 190) },
		{ "aurora", "✦ Aurora", Color3.fromRGB(40, 150, 130) },
		{ "fantasi", "✧ Fantasi", Color3.fromRGB(140, 80, 200) },
		{ "senja", "Senja Emas", Color3.fromRGB(200, 120, 70) },
		{ "malam", "Malam Bulan", Color3.fromRGB(60, 80, 150) },
		{ "badai", "⚡ Badai", Color3.fromRGB(85, 95, 115) },
	}
	for i, d in ipairs(TOMBOL_PRESET) do
		local b = UI.tombol(barisPreset, d[2], d[3], 0, 34)
		b.LayoutOrder = i
		b.TextSize = 12
		b.MouseButton1Click:Connect(function()
			anchor = nil -- pusat dunia baru di posisi sekarang
			terapkanPreset(d[1])
		end)
	end

	local sCuaca = UI.seksi(hal, "Cuaca")
	swSalju = UI.switch(sCuaca, "Salju (partikel HD)", false, function(on)
		if on then
			if swHujan then
				swHujan.set(false)
			end
			mulaiCuaca("salju")
		elseif cuacaMode == "salju" then
			hentikanCuaca()
		end
	end, Color3.fromRGB(125, 190, 255))
	swHujan = UI.switch(sCuaca, "Hujan", false, function(on)
		if on then
			if swSalju then
				swSalju.set(false)
			end
			mulaiCuaca("hujan")
		elseif cuacaMode == "hujan" then
			hentikanCuaca()
		end
	end, Color3.fromRGB(95, 155, 235))
	swKabut = UI.switch(sCuaca, "Kabut atmosfer", false, function(on)
		kabutOn = on
		terapkanAtmos()
	end, Color3.fromRGB(160, 190, 220))
	UI.switch(sCuaca, "Cuaca mengikuti avatar", true, function(on)
		ikutiAvatar = on
	end, C.aksen2)
	UI.catatan(
		sCuaca,
		"Jika dimatikan, area cuaca tetap di lokasi saat diaktifkan. Pakai tombol Pusatkan Ulang bila kamu sudah berjalan jauh."
	)

	local sEntity = UI.seksi(hal, "Entity dan Dekorasi")
	UI.switch(sEntity, "Entity dunia (pohon, hewan, naga, dll)", true, function(on)
		entityOn = on
		local p = PRESET[presetAktif]
		if on and p and p.dunia then
			bangunDunia(p.dunia)
		else
			hapusDunia()
		end
	end, C.hijau)
	UI.catatan(
		sEntity,
		"Winter: hutan pinus bersalju, manusia salju, api unggun, serigala berjalan, kabut tanah. Aurora: ditambah pita cahaya di langit. Fantasi: pulau melayang, naga terbang, kristal dan jamur bercahaya, kunang-kunang, portal sihir. Entity disebar ke seluruh map dan terisi bertahap dari area terdekat."
	)

	local barisKualitas = Instance.new("Frame")
	barisKualitas.Size = UDim2.new(1, 0, 0, 34)
	barisKualitas.BackgroundTransparency = 1
	UI.tambah(sEntity, barisKualitas)
	local OPSI_KUALITAS = { { "Ringan", 0.5 }, { "Sedang", 1 }, { "Tinggi", 1.6 } }
	for i, o in ipairs(OPSI_KUALITAS) do
		local b = UI.tombol(barisKualitas, o[1], C.input, 0, 34)
		b.Size = UDim2.new(1 / 3, -5, 1, 0)
		b.Position = UDim2.new((i - 1) / 3, (i - 1) * 2, 0, 0)
		b.TextSize = 12
		b.MouseButton1Click:Connect(function()
			kualitas = o[2]
			if presetAktif ~= "normal" then
				terapkanPreset(presetAktif)
			end
		end)
	end

	local btnPusat = UI.tombol(sEntity, "Pusatkan Ulang di Posisiku", C.aksen, 0, 34)
	btnPusat.Size = UDim2.new(1, 0, 0, 34)
	UI.tambah(sEntity, btnPusat)
	btnPusat.MouseButton1Click:Connect(function()
		anchor = nil
		if presetAktif ~= "normal" then
			terapkanPreset(presetAktif)
		elseif cuacaMode then
			mulaiCuaca(cuacaMode)
		end
	end)

	local sLayar = UI.seksi(hal, "Efek Layar")
	swBloom = UI.switch(sLayar, "Bloom (cahaya lembut)", false, function(on)
		setEfek("Bloom", "BloomEffect", on and { Intensity = 0.5, Size = 30, Threshold = 1.1 } or nil)
	end, C.aksen2)
	swRays = UI.switch(sLayar, "Sun Rays (sinar matahari)", false, function(on)
		setEfek("Rays", "SunRaysEffect", on and { Intensity = 0.1, Spread = 0.8 } or nil)
	end, C.aksen2)
	swDof = UI.switch(sLayar, "Depth of Field (blur jarak jauh)", false, function(on)
		setEfek(
			"Dof",
			"DepthOfFieldEffect",
			on and { FarIntensity = 0.15, FocusDistance = 60, InFocusRadius = 80, NearIntensity = 0 } or nil
		)
	end, C.aksen2)

	local sInfo = UI.seksi(hal, "Informasi")
	UI.catatan(
		sInfo,
		"Semua objek dan perubahan pencahayaan hanya terlihat di client-mu dan dikembalikan ke semula saat memilih Normal atau menutup DoyProject. Beberapa game mengatur ulang Lighting secara berkala, sehingga preset bisa tertimpa; pilih ulang preset jika itu terjadi."
	)

	cleanupVisualEffects = function()
		hentikanCuaca()
		hapusDunia()
		hapusAnim("cuaca")
		setEfek("Color", nil, nil)
		setEfek("Bloom", nil, nil)
		setEfek("Rays", nil, nil)
		setEfek("Dof", nil, nil)
		setAtmosphere(nil)
		pulihSky()
		pulihLighting()
		if animKon then
			animKon:Disconnect()
			animKon = nil
		end
		animList = {}
	end

	-- ===== UPGRADE GRAFIK: tempel DI DALAM blok GRAFIK HD, setelah fungsi cleanupVisualEffects =====
	do
		local Terrain = workspace:FindFirstChildOfClass("Terrain")
		ikutiAvatar = true -- salju/hujan selalu ikut, jadi terasa di seluruh map

		-- Lebih jernih: tanpa blur jauh, kabut lebih tipis
		for _, p in pairs(PRESET) do
			p.dof = nil
			if p.atmos then
				p.atmos.Density = p.atmos.Density * 0.75
			end
		end

		-- Raycast yang mengabaikan part tembus/tanpa tabrakan
		tanah = function(x, z, dariY, panjang)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			local ex = {}
			for _, o in ipairs({ folderDunia or false, folderCuaca or false, player.Character or false }) do
				if o then
					table.insert(ex, o)
				end
			end
			params.FilterDescendantsInstances = ex
			pcall(function()
				params.RespectCanCollide = true
			end)
			local y = dariY or (ambilAnchor().Y + 60)
			local r = workspace:Raycast(Vector3.new(x, y, z), Vector3.new(0, -(panjang or 250), 0), params)
			if not r or r.Material == MAT.Water then
				return nil
			end
			local m = r.Instance:FindFirstAncestorOfClass("Model")
			if m and m:FindFirstChildOfClass("Humanoid") then
				return nil
			end
			return r.Position, r.Normal
		end

		-- Batas map dari part yang sudah dimuat (nilai ekstrem dibuang)
		local function batasMap()
			local xs, zs, atas = {}, {}, 50
			for _, o in ipairs(workspace:GetDescendants()) do
				if
					o:IsA("BasePart")
					and o ~= Terrain
					and o.Anchored
					and o.Transparency < 1
					and o.Size.Magnitude < 3000
				then
					table.insert(xs, o.Position.X)
					table.insert(zs, o.Position.Z)
					atas = math.max(atas, math.min(o.Position.Y + o.Size.Y / 2, 1500))
				end
			end
			local pusat = ambilAnchor()
			local function rentang(t, c)
				table.sort(t)
				local lo = t[math.max(1, math.floor(#t * 0.02))] or c
				local hi = t[math.max(1, math.floor(#t * 0.98))] or c
				-- minimal 1200 stud (untuk map terrain), maksimal 6000
				return math.max(math.min(lo, c - 600), c - 3000), math.min(math.max(hi, c + 600), c + 3000)
			end
			local x1, x2 = rentang(xs, pusat.X)
			local z1, z2 = rentang(zs, pusat.Z)
			return x1, x2, z1, z2, atas + 100
		end

		-- ===== ENTITY AWAN UNGU: roh awan dan kelinci ungu =====
		-- Bagian disusun relatif terhadap satu titik, lalu digerakkan bersama
		local function makhlukKecil(nama, daftar, gerak)
			local m = Instance.new("Model")
			m.Name = nama
			local bagian = {}
			for _, d in ipairs(daftar) do
				local p = P(m, d[1], CFrame.new(), d[3], d[4], { Shape = d[5] or Enum.PartType.Block, CastShadow = false })
				if d[6] then
					-- bentuk lonjong
					local mesh = Instance.new("SpecialMesh")
					mesh.MeshType = Enum.MeshType.Sphere
					mesh.Parent = p
				end
				table.insert(bagian, { p = p, cf = CFrame.new(d[2]) })
			end
			local function taruh(base)
				for _, b in ipairs(bagian) do
					b.p.CFrame = base * b.cf
				end
			end
			taruh(gerak(0))
			m.Parent = folderDunia
			tambahAnim("dunia", function(dt, t)
				if not m.Parent then
					return false
				end
				-- hanya bergerak jika dekat kamera agar tidak lag
				local base = gerak(t)
				if (base.Position - workspace.CurrentCamera.CFrame.Position).Magnitude < 220 then
					taruh(base)
				end
			end)
		end

		local function rohAwan(pos)
			local V = Vector3.new
			local awan, gelap = rgb(214, 190, 255), rgb(60, 35, 100)
			local bola = Enum.PartType.Ball
			local fase, tinggi = rand(0, 6.28), rand(3.5, 6)
			makhlukKecil("RohAwan", {
				{ V(2.6, 2.6, 2.6), V(0, 0, 0), awan, MAT.SmoothPlastic, bola },
				{ V(1.8, 1.8, 1.8), V(-1.3, -0.3, 0), awan, MAT.SmoothPlastic, bola },
				{ V(1.8, 1.8, 1.8), V(1.3, -0.3, 0), awan, MAT.SmoothPlastic, bola },
				{ V(0.3, 0.45, 0.2), V(-0.45, 0.15, -1.25), gelap, MAT.SmoothPlastic, nil, true },
				{ V(0.3, 0.45, 0.2), V(0.45, 0.15, -1.25), gelap, MAT.SmoothPlastic, nil, true },
				{ V(0.5, 0.5, 0.5), V(0, -2, 0), rgb(185, 120, 255), MAT.Neon, bola },
			}, function(t)
				local a = t * 0.35 + fase
				return CFrame.new(pos + V(math.cos(a) * 4, tinggi + math.sin(t * 1.6 + fase) * 0.6, math.sin(a) * 4))
					* CFrame.Angles(0, -a + math.pi, 0)
			end)
		end

		local function kelinciUngu(pos)
			local V = Vector3.new
			local bulu, muda, gelap = rgb(168, 130, 225), rgb(235, 220, 255), rgb(40, 20, 70)
			local bola = Enum.PartType.Ball
			local fase, radius = rand(0, 6.28), rand(2, 4)
			makhlukKecil("KelinciUngu", {
				{ V(1.4, 1.3, 1.9), V(0, 0.75, 0.2), bulu, MAT.SmoothPlastic, nil, true },
				{ V(1.1, 1.1, 1.1), V(0, 1.55, -0.75), bulu, MAT.SmoothPlastic, bola },
				{ V(0.28, 1.2, 0.2), V(-0.25, 2.6, -0.65), muda, MAT.SmoothPlastic, nil, true },
				{ V(0.28, 1.2, 0.2), V(0.25, 2.6, -0.65), muda, MAT.SmoothPlastic, nil, true },
				{ V(0.18, 0.18, 0.18), V(-0.25, 1.7, -1.27), gelap, MAT.SmoothPlastic, bola },
				{ V(0.18, 0.18, 0.18), V(0.25, 1.7, -1.27), gelap, MAT.SmoothPlastic, bola },
				{ V(0.6, 0.6, 0.6), V(0, 0.9, 1.25), muda, MAT.SmoothPlastic, bola },
			}, function(t)
				local a = t * 0.5 + fase
				local lompat = math.abs(math.sin(t * 4 + fase)) * 0.9
				return CFrame.new(pos + V(math.cos(a) * radius, lompat, math.sin(a) * radius))
					* CFrame.Angles(0, -a + math.pi, 0)
			end)
		end

		local function isiSel(kunci, q)
			if kunci == "awanungu" then
				local titikRoh = titikAcak(5, 60)
				if titikRoh then
					rohAwan(titikRoh)
				end
				for _ = 1, math.ceil(2 * q) do
					local titikKelinci = titikAcak(5, 60)
					if titikKelinci then
						kelinciUngu(titikKelinci)
					end
				end
				for _ = 1, math.ceil(2 * q) do
					pohonFantasi()
					kristal()
					jamur()
				end
				if math.random() < 0.25 * q then
					kunangKunang(6)
				end
				local p = titikAcak(8, 60)
				if p and math.random() < 0.12 then
					manusiaSalju(p)
				end
				if math.random() < 0.04 then
					portal()
				end
				if math.random() < 0.1 then
					pulau(anchor + Vector3.new(0, rand(70, 130), 0), rand(0.7, 1.3))
				end
			elseif kunci == "fantasi" then
				for _ = 1, 2 do
					kristal()
					jamur()
					pohonFantasi()
				end
				if math.random() < 0.15 * q then
					kunangKunang(6)
				end
				if math.random() < 0.05 then
					portal()
				end
				if math.random() < 0.08 then
					pulau(anchor + Vector3.new(0, rand(70, 130), 0), rand(0.8, 1.5))
				end
			else
				for _ = 1, math.ceil(5 * q) do
					local p = titikAcak(0, 90)
					if p then
						pohon(p, rand(0.8, 1.7))
					end
				end
				for _ = 1, math.ceil(4 * q) do
					tambalSalju()
				end
				gundukan()
				local p = titikAcak(5, 50)
				if p then
					local r = math.random()
					if r < 0.08 then
						manusiaSalju(p)
					elseif r < 0.11 then
						apiUnggun(p)
					elseif r < 0.16 then
						serigala(p, rand(12, 30), 5, 1)
					end
				end
			end
		end

		bangunDunia = function(kunci)
			hapusDunia()
			folderDunia = buatFolder("DoyProject_World")
			local q, asal = kualitas, ambilAnchor()
			local x1, x2, z1, z2, atas = batasMap()
			local tengah = Vector3.new((x1 + x2) / 2, asal.Y, (z1 + z2) / 2)
			local lebar = math.max(x2 - x1, z2 - z1)

			-- Efek berat hanya aktif di dekat kamera
			local jumlah, efekDekat = 0, {}
			folderDunia.DescendantAdded:Connect(function(o)
				if o:IsA("BasePart") then
					jumlah = jumlah + 1
				end
				if o:IsA("Light") or o:IsA("ParticleEmitter") or o:IsA("Fire") or o:IsA("Smoke") then
					table.insert(efekDekat, o)
				end
			end)

			anchor = tengah
			if kunci == "aurora" then
				aurora()
			end
			if kunci == "fantasi" or kunci == "awanungu" then
				for i = 1, 3 do
					naga(tengah + Vector3.new(math.cos(i * 2.1) * lebar / 4, i * 15, math.sin(i * 2.1) * lebar / 4))
				end
			end
			anchor = asal

			local sisi = math.max(150, math.sqrt((x2 - x1) * (z2 - z1) / (70 * q)))
			local antre = {}
			for x = x1 + sisi / 2, x2, sisi do
				for z = z1 + sisi / 2, z2, sisi do
					table.insert(antre, { x = x, z = z, coba = 0 })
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
						if p and p:IsA("BasePart") then
							e.Enabled = (p.Position - cam).Magnitude < 260
						end
					end
				end
				if t < jeda or #antre == 0 or jumlah > (kunci == "awanungu" and 9000 or 7000) * q then
					return
				end
				jeda = t + 0.1
				-- sel terdekat dulu; sel yang belum ter-stream dicoba lagi nanti
				local pilih, jarak = nil, math.huge
				for i, s in ipairs(antre) do
					local j = (s.x - cam.X) ^ 2 + (s.z - cam.Z) ^ 2
					if s.coba <= t and j < jarak then
						pilih, jarak = i, j
					end
				end
				if not pilih then
					return
				end
				local s = antre[pilih]
				local pos = tanah(s.x + rand(-30, 30), s.z + rand(-30, 30), atas, atas + 1000)
				if not pos then
					s.coba = t + 5
					return
				end
				table.remove(antre, pilih)
				local lama = anchor
				anchor = pos
				local ok, err = pcall(isiSel, kunci, q)
				anchor = lama
				if not ok then
					warn("[Grafik] " .. tostring(err))
				end
			end)
		end

		-- Salju di tanah seluruh map, awan, dan air
		local balik = {}
		local function pulihkan()
			for _, f in ipairs(balik) do
				pcall(f)
			end
			balik = {}
		end
		local function ubah(obj, prop, nilai)
			pcall(function()
				local lama = obj[prop]
				obj[prop] = nilai
				table.insert(balik, function()
					obj[prop] = lama
				end)
			end)
		end

		local function dekor(kunci)
			pulihkan()
			if not PRESET[kunci] or not Terrain then
				return
			end
			local awan = Terrain:FindFirstChildOfClass("Clouds")
			if not awan then
				awan = Instance.new("Clouds")
				awan.Parent = Terrain
				table.insert(balik, function()
					awan:Destroy()
				end)
			end
			ubah(awan, "Cover", kunci == "badai" and 0.85 or 0.55)
			ubah(awan, "Density", kunci == "badai" and 0.8 or 0.35)
			ubah(Terrain, "WaterReflectance", 1)
			ubah(Terrain, "WaterTransparency", 0.7)

			if kunci ~= "winter" and kunci ~= "aurora" and kunci ~= "awanungu" then
				return
			end
			local putih = Color3.fromRGB(235, 242, 252)
			for _, m in ipairs({ MAT.Grass, MAT.LeafyGrass, MAT.Ground, MAT.Mud, MAT.Sand }) do
				pcall(function()
					local lama = Terrain:GetMaterialColor(m)
					Terrain:SetMaterialColor(m, putih)
					table.insert(balik, function()
						Terrain:SetMaterialColor(m, lama)
					end)
				end)
			end
			for _, o in ipairs(workspace:GetDescendants()) do
				if
					o:IsA("BasePart")
					and o ~= Terrain
					and o.Material == MAT.Grass
					and not (folderDunia and o:IsDescendantOf(folderDunia))
				then
					ubah(o, "Material", MAT.Snow)
					ubah(o, "Color", putih)
				end
			end
		end

		local presetLama = terapkanPreset
		terapkanPreset = function(kunci)
			presetLama(kunci)
			dekor(kunci)
		end
		local bersihLama = cleanupVisualEffects
		cleanupVisualEffects = function()
			pulihkan()
			bersihLama()
		end
	end

	-- ===== PERBAIKAN GRAFIK: entity menapak tanah + tampilan lebih lembut =====
	do
		-- Cari permukaan tanah asli: lewati part tak terlihat, daun, karakter, dan atap
		tanah = function(x, z, dariY, panjang)
			local root = getRoot(player.Character)
			local acuan = root and (root.Position.Y - 3) or ambilAnchor().Y

			local function cari(cx, cz)
				local ex = {}
				if folderDunia then
					table.insert(ex, folderDunia)
				end
				if folderCuaca then
					table.insert(ex, folderCuaca)
				end
				if player.Character then
					table.insert(ex, player.Character)
				end
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude

				local mulai = dariY or (acuan + 60)
				local bawah = mulai - (panjang or 250)
				local pos, normal, selisih = nil, nil, math.huge
				for _ = 1, 10 do
					params.FilterDescendantsInstances = ex
					local r = workspace:Raycast(Vector3.new(cx, mulai, cz), Vector3.new(0, bawah - mulai, 0), params)
					if not r then
						break
					end
					local obj = r.Instance
					local medan = obj:IsA("Terrain")
					local model = obj:FindFirstAncestorOfClass("Model")
					local makhluk = model and model:FindFirstChildOfClass("Humanoid")
					local padat = medan
						or (obj.CanCollide and obj.Transparency < 0.5 and obj.Size.X >= 10 and obj.Size.Z >= 10)
					if padat and not makhluk and r.Material ~= MAT.Water and r.Normal.Y > 0.8 then
						local d = math.abs(r.Position.Y - acuan)
						if r.Position.Y <= acuan + 40 and d < selisih then
							pos, normal, selisih = r.Position, r.Normal, d
						end
					end
					if medan then
						break
					end
					table.insert(ex, makhluk and model or obj)
				end
				return pos, normal
			end

			local pos, normal = cari(x, z)
			if not pos then
				return nil
			end
			-- Tolak tepi jurang/tangga agar objek tidak menggantung sebelah
			for _, o in ipairs({ { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 } }) do
				local p = cari(x + o[1], z + o[2])
				if not p or math.abs(p.Y - pos.Y) > 1.8 then
					return nil
				end
			end
			return pos, normal
		end

		-- Hilangkan entity yang melayang tinggi
		pulau = function() end
		naga = function() end

		-- Kunang-kunang rendah, dekat tanah
		kunangKunang = function(jumlah)
			local a = ambilAnchor()
			local daftar = {}
			for _ = 1, jumlah do
				local p = P(
					folderDunia,
					Vector3.new(0.25, 0.25, 0.25),
					CFrame.new(a),
					rgb(215, 255, 140),
					MAT.Neon,
					{ Shape = Enum.PartType.Ball, CastShadow = false }
				)
				table.insert(
					daftar,
					{
						p = p,
						x = a.X + rand(-18, 18),
						z = a.Z + rand(-18, 18),
						y = a.Y + rand(1.2, 3.5),
						f = rand(0, 6.28),
					}
				)
			end
			tambahAnim("dunia", function(dt, t)
				for _, k in ipairs(daftar) do
					if not k.p.Parent then
						return false
					end
					k.p.CFrame = CFrame.new(
						k.x + math.sin(t * 0.4 + k.f) * 3,
						k.y + math.sin(t * 0.9 + k.f) * 0.6,
						k.z + math.cos(t * 0.4 + k.f) * 3
					)
				end
			end)
		end

		-- Pinus lebih rimbun dan bervariasi, batang sedikit tertanam
		pohon = function(pos, s)
			local m = Instance.new("Model")
			m.Name = "Pine"
			local tegak = CFrame.Angles(0, 0, math.pi / 2)
			local silinder = { Shape = Enum.PartType.Cylinder }
			local hijau = rgb(34, 82, 62):Lerp(rgb(52, 104, 72), math.random())
			P(
				m,
				Vector3.new(6 * s, 1.1 * s, 1.1 * s),
				CFrame.new(pos + Vector3.new(0, 2.6 * s, 0)) * tegak,
				rgb(92, 66, 48),
				MAT.Wood,
				silinder
			)
			for i = 1, 5 do
				local d = (9.5 - i * 1.55) * s
				local y = (2.8 + i * 1.6) * s
				P(
					m,
					Vector3.new(1.5 * s, d, d),
					CFrame.new(pos + Vector3.new(0, y, 0)) * tegak,
					hijau,
					MAT.Grass,
					silinder
				)
				P(
					m,
					Vector3.new(0.3 * s, d * 0.8, d * 0.8),
					CFrame.new(pos + Vector3.new(0, y + 0.85 * s, 0)) * tegak,
					rgb(238, 244, 252),
					MAT.Snow,
					silinder
				)
			end
			m.Parent = folderDunia
		end

		-- Warna lebih lembut: salju tidak silau, kabut tidak menutupi pandangan
		local w = PRESET.winter
		w.light.Brightness, w.light.ExposureCompensation = 2, -0.05
		w.light.ClockTime = 15.8
		w.cc = { TintColor = rgb(232, 240, 255), Saturation = -0.04, Contrast = 0.1, Brightness = 0 }
		w.bloom = { Intensity = 0.25, Size = 24, Threshold = 1.6 }
		w.atmos.Density, w.atmos.Haze = 0.24, 1.4

		local f = PRESET.fantasi
		f.cc = { TintColor = rgb(245, 232, 255), Saturation = 0.14, Contrast = 0.08, Brightness = 0 }
		f.bloom = { Intensity = 0.45, Size = 26, Threshold = 1.3 }
		f.atmos.Density, f.atmos.Haze = 0.22, 1.6

		PRESET.aurora.bloom = { Intensity = 0.55, Size = 30, Threshold = 1.1 }
	end

	-- ===== TEMA TROPIS SENJA (gaya GTA 6) UNTUK SELURUH MAP =====
	do
		PRESET.vice = {
			nama = "Tropis Neon (gaya GTA 6)",
			light = {
				ClockTime = 17.4,
				Brightness = 2.6,
				ExposureCompensation = 0,
				Ambient = rgb(95, 85, 120),
				OutdoorAmbient = rgb(150, 125, 140),
				ColorShift_Top = rgb(255, 190, 140),
				ColorShift_Bottom = rgb(110, 110, 190),
				EnvironmentDiffuseScale = 1,
				EnvironmentSpecularScale = 1,
				GlobalShadows = true,
				ShadowSoftness = 0.15,
				FogStart = 200,
				FogEnd = 3000,
			},
			atmos = {
				Density = 0.26,
				Offset = 0.25,
				Color = rgb(255, 196, 180),
				Decay = rgb(150, 105, 190),
				Glare = 0.45,
				Haze = 1.5,
			},
			cc = { TintColor = rgb(255, 236, 228), Saturation = 0.22, Contrast = 0.15, Brightness = 0 },
			bloom = { Intensity = 0.4, Size = 28, Threshold = 1.35 },
			rays = { Intensity = 0.09, Spread = 0.8 },
			sky = { SunAngularSize = 14, CelestialBodiesShown = true, StarCount = 500 },
			dunia = "vice",
		}

		local function palem(pos)
			local m = Instance.new("Model")
			m.Name = "Palm"
			local tinggi = rand(14, 22)
			local miring = CFrame.new(pos) * CFrame.Angles(0, rand(0, 6.28), 0)
			local titik = pos - Vector3.new(0, 0.5, 0)
			for i = 1, 5 do
				local berikut = (miring * CFrame.new((i / 5) ^ 2 * 3, tinggi * i / 5, 0)).Position
				local d = 1.5 - i * 0.12
				P(
					m,
					Vector3.new(d, d, (berikut - titik).Magnitude + 0.2),
					CFrame.lookAt((titik + berikut) / 2, berikut),
					rgb(125, 95, 68),
					MAT.Wood
				)
				titik = berikut
			end
			for i = 1, 8 do
				local arah = CFrame.new(titik) * CFrame.Angles(0, i * math.pi / 4, 0) * CFrame.Angles(0.15, 0, 0)
				local hijau = rgb(45, 125, 65):Lerp(rgb(85, 155, 70), math.random())
				P(m, Vector3.new(2.2, 0.15, 4.5), arah * CFrame.new(0, 0, -2.2), hijau, MAT.Grass)
				P(
					m,
					Vector3.new(1.4, 0.15, 4),
					arah * CFrame.new(0, 0, -4.4) * CFrame.Angles(-0.55, 0, 0) * CFrame.new(0, 0, -1.8),
					hijau,
					MAT.Grass
				)
			end
			-- sebagian palem diberi cincin neon
			if math.random() < 0.3 then
				local warna = math.random() < 0.5 and rgb(255, 70, 170) or rgb(60, 220, 255)
				P(
					m,
					Vector3.new(0.25, 2, 2),
					CFrame.new(pos + Vector3.new(0, 1.2, 0)) * CFrame.Angles(0, 0, math.pi / 2),
					warna,
					MAT.Neon,
					{ Shape = Enum.PartType.Cylinder, CastShadow = false }
				)
			end
			m.Parent = folderDunia
		end

		local bangunLama = bangunDunia
		bangunDunia = function(kunci)
			if kunci ~= "vice" then
				return bangunLama(kunci)
			end
			hapusDunia()
			folderDunia = buatFolder("DoyProject_World")
			local folder, asal = folderDunia, ambilAnchor()

			-- Batas map dari part yang sudah dimuat (maks. 3000 stud dari posisimu)
			local x1, x2, z1, z2, atas = -600, 600, -600, 600, 60
			for _, o in ipairs(workspace:GetDescendants()) do
				if o:IsA("BasePart") and not o:IsA("Terrain") and o.Anchored and o.Transparency < 1 then
					local d = o.Position - asal
					if math.abs(d.X) < 3000 and math.abs(d.Z) < 3000 and math.abs(d.Y) < 500 then
						x1, x2 = math.min(x1, d.X), math.max(x2, d.X)
						z1, z2 = math.min(z1, d.Z), math.max(z2, d.Z)
						atas = math.max(atas, d.Y + o.Size.Y / 2 + 20)
					end
				end
			end

			local jarak = math.max(45, math.sqrt((x2 - x1) * (z2 - z1) / (350 * kualitas)))
			local sel = {}
			for x = x1, x2, jarak do
				for z = z1, z2, jarak do
					table.insert(sel, { x = x, z = z })
				end
			end
			table.sort(sel, function(a, b)
				return a.x * a.x + a.z * a.z < b.x * b.x + b.z * b.z
			end)

			-- Ditanam bertahap dari yang terdekat agar tidak lag
			task.spawn(function()
				for i, s in ipairs(sel) do
					if folderDunia ~= folder then
						return
					end
					local pos =
						tanah(asal.X + s.x + rand(-12, 12), asal.Z + s.z + rand(-12, 12), asal.Y + atas, atas + 600)
					if pos then
						palem(pos)
					end
					if i % 8 == 0 then
						task.wait()
					end
				end
			end)
		end

		-- Kilap jalan dan kaca di seluruh map
		local KILAP = {
			[MAT.Asphalt] = 0.08,
			[MAT.Concrete] = 0.04,
			[MAT.Pavement] = 0.06,
			[MAT.Glass] = 0.25,
			[MAT.Metal] = 0.15,
			[MAT.Marble] = 0.12,
		}
		local asliKilap = {}
		local function pulihKilap()
			for o, nilai in pairs(asliKilap) do
				pcall(function()
					o.Reflectance = nilai
				end)
			end
			asliKilap = {}
		end

		local presetSebelum = terapkanPreset
		terapkanPreset = function(kunci)
			pulihKilap()
			presetSebelum(kunci)
			if kunci ~= "vice" and kunci ~= "ultra" and kunci ~= "cyber" then
				return
			end
			for _, o in ipairs(workspace:GetDescendants()) do
				if o:IsA("BasePart") and not o:IsA("Terrain") and KILAP[o.Material] then
					asliKilap[o] = o.Reflectance
					o.Reflectance = math.max(o.Reflectance, KILAP[o.Material])
				end
			end
		end

		local bersihSebelum = cleanupVisualEffects
		cleanupVisualEffects = function()
			pulihKilap()
			bersihSebelum()
		end

		local b = UI.tombol(barisPreset, "Vice Tropis", rgb(220, 70, 140), 0, 34)
		b.LayoutOrder = 8
		b.TextSize = 12
		b.MouseButton1Click:Connect(function()
			anchor = nil
			terapkanPreset("vice")
		end)
	end

	-- ===== 3 GRAFIK HD BARU: Cerah Ultra, Sakura Sore, Cyber Neon =====
	do
		local function tema(nama, t)
			-- t: jam, terang, exposure, ambient, outdoor, atas, bawah
			PRESET[nama] = {
				nama = t.nama,
				light = {
					ClockTime = t.jam,
					Brightness = t.terang,
					ExposureCompensation = t.exposure,
					Ambient = t.ambient,
					OutdoorAmbient = t.outdoor,
					ColorShift_Top = t.atas,
					ColorShift_Bottom = t.bawah,
					EnvironmentDiffuseScale = 1,
					EnvironmentSpecularScale = 1,
					GlobalShadows = true,
					ShadowSoftness = 0.15,
					FogStart = 500,
					FogEnd = 5000,
				},
				atmos = t.atmos,
				cc = t.cc,
				bloom = t.bloom,
				rays = t.rays,
				sky = t.sky,
			}
		end

		tema("ultra", {
			nama = "Cerah Ultra HD",
			jam = 14.2, terang = 2.8, exposure = 0,
			ambient = rgb(105, 110, 125), outdoor = rgb(140, 145, 160),
			atas = rgb(255, 244, 225), bawah = rgb(150, 175, 210),
			atmos = { Density = 0.2, Offset = 0.25, Color = rgb(199, 220, 255), Decay = rgb(106, 130, 170), Glare = 0.2, Haze = 0.8 },
			cc = { TintColor = rgb(255, 250, 244), Saturation = 0.18, Contrast = 0.14, Brightness = 0 },
			bloom = { Intensity = 0.25, Size = 22, Threshold = 1.7 },
			rays = { Intensity = 0.06, Spread = 0.6 },
			sky = { SunAngularSize = 11, CelestialBodiesShown = true, StarCount = 0 },
		})

		tema("sakura", {
			nama = "Sakura Sore",
			jam = 16.9, terang = 2.3, exposure = 0.05,
			ambient = rgb(130, 105, 135), outdoor = rgb(170, 135, 155),
			atas = rgb(255, 196, 200), bawah = rgb(165, 140, 210),
			atmos = { Density = 0.27, Offset = 0.25, Color = rgb(255, 205, 220), Decay = rgb(190, 130, 185), Glare = 0.4, Haze = 1.4 },
			cc = { TintColor = rgb(255, 232, 240), Saturation = 0.14, Contrast = 0.08, Brightness = 0.01 },
			bloom = { Intensity = 0.45, Size = 30, Threshold = 1.35 },
			rays = { Intensity = 0.11, Spread = 0.85 },
			sky = { SunAngularSize = 15, CelestialBodiesShown = true, StarCount = 0 },
		})

		tema("cyber", {
			nama = "Cyber Neon Malam",
			jam = 20.5, terang = 1.8, exposure = 0.15,
			ambient = rgb(75, 65, 120), outdoor = rgb(70, 75, 135),
			atas = rgb(255, 80, 200), bawah = rgb(40, 170, 255),
			atmos = { Density = 0.28, Offset = 0.1, Color = rgb(95, 75, 160), Decay = rgb(35, 25, 80), Glare = 0, Haze = 1.5 },
			cc = { TintColor = rgb(225, 215, 255), Saturation = 0.3, Contrast = 0.2, Brightness = 0.01 },
			bloom = { Intensity = 0.85, Size = 36, Threshold = 1 },
			sky = { MoonAngularSize = 16, CelestialBodiesShown = true, StarCount = 3500 },
		})

		barisPreset.Size = UDim2.new(1, 0, 0, 154) -- 4 baris tombol

		local daftar = {
			{ "ultra", "Cerah Ultra HD", rgb(45, 135, 220) },
			{ "sakura", "Sakura Sore", rgb(215, 105, 145) },
			{ "cyber", "Cyber Neon", rgb(105, 60, 200) },
		}
		for i, d in ipairs(daftar) do
			local b = UI.tombol(barisPreset, d[2], d[3], 0, 34)
			b.LayoutOrder = 8 + i
			b.TextSize = 12
			b.MouseButton1Click:Connect(function()
				anchor = nil
				terapkanPreset(d[1])
			end)
		end
	end
	-- ===== SAKURA: kelopak & daun sakura berguguran =====
	do
		local folderSakura = nil

		local function hentikanSakura()
			hapusAnim("sakura")
			if folderSakura then
				folderSakura:Destroy()
				folderSakura = nil
			end
		end

		local function mulaiSakura()
			hentikanSakura()
			local folder = buatFolder("DoyProject_Sakura")
			folderSakura = folder

			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude

			local warnaKelopak = { rgb(255, 183, 213), rgb(255, 205, 228), rgb(255, 150, 196), rgb(255, 228, 238) }
			local warnaDaun = { rgb(150, 190, 110), rgb(190, 140, 110) }
			local daftar, parts, cfs = {}, {}, {}

			local function pusat()
				local root = getRoot(player.Character)
				return root and root.Position or workspace.CurrentCamera.CFrame.Position
			end

			-- taruh ulang satu kelopak di sekitar pemain
			local function lahir(d, awal)
				local c = pusat()
				d.x = c.X + rand(-60, 60)
				d.z = c.Z + rand(-60, 60)
				d.y = c.Y + (awal and rand(0, 35) or rand(18, 35))

				local ex = { folder }
				if player.Character then
					table.insert(ex, player.Character)
				end
				params.FilterDescendantsInstances = ex
				local r = workspace:Raycast(Vector3.new(d.x, d.y, d.z), Vector3.new(0, -120, 0), params)
				d.lantai = r and (r.Position.Y + 0.06) or (c.Y - 12)
				d.diam = nil
				d.p.Transparency = d.trans
			end

			for i = 1, math.floor(170 * kualitas) do
				local daun = i % 9 == 0 -- sebagian kecil berupa daun
				local s = rand(0.8, 1.3)
				local warna = daun and warnaDaun[math.random(1, #warnaDaun)]
					or warnaKelopak[math.random(1, #warnaKelopak)]
				local p = P(
					folder,
					daun and Vector3.new(0.65 * s, 0.05, 0.32 * s) or Vector3.new(0.42 * s, 0.05, 0.32 * s),
					CFrame.new(),
					warna,
					MAT.SmoothPlastic,
					{ CastShadow = false }
				)
				local mesh = Instance.new("SpecialMesh")
				mesh.MeshType = Enum.MeshType.Sphere -- bentuk lonjong tipis
				mesh.Parent = p

				local d = {
					p = p,
					trans = daun and 0 or 0.08,
					jatuh = rand(1.6, 3.4),
					ayun = rand(0.8, 2.4),
					frek = rand(0.8, 2),
					fase = rand(0, 6.28),
					putar = rand(-2.5, 2.5),
				}
				lahir(d, true)
				daftar[i], parts[i], cfs[i] = d, p, CFrame.new(d.x, d.y, d.z)
			end

			tambahAnim("sakura", function(dt, t)
				if folder.Parent == nil then
					return false
				end
				local c = pusat()
				local angin = 1.2 + math.sin(t * 0.23) * 0.9
				for i, d in ipairs(daftar) do
					if d.diam then
						-- tergeletak di tanah lalu memudar
						local lama = t - d.diam
						if lama > 4 then
							lahir(d)
						elseif lama > 2.5 then
							d.p.Transparency = d.trans + (1 - d.trans) * (lama - 2.5) / 1.5
						end
					else
						d.y = d.y - d.jatuh * dt
						d.x = d.x + (angin + math.sin(t * d.frek + d.fase) * d.ayun) * dt
						d.z = d.z + math.cos(t * d.frek * 0.7 + d.fase) * d.ayun * dt
						local jauh = math.abs(d.x - c.X) > 75 or math.abs(d.z - c.Z) > 75
						if jauh then
							lahir(d, true)
						elseif d.y <= d.lantai then
							d.y = d.lantai
							d.diam = t
							cfs[i] = CFrame.new(d.x, d.y, d.z) * CFrame.Angles(0, d.fase, 0)
						end
					end
					if not d.diam then
						cfs[i] = CFrame.new(d.x, d.y, d.z)
							* CFrame.Angles(
								math.sin(t * d.frek * 1.7 + d.fase) * 1.1,
								t * d.putar + d.fase,
								math.cos(t * d.frek + d.fase) * 0.9
							)
					end
				end
				workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
			end)
		end

		local presetAsli = terapkanPreset
		terapkanPreset = function(kunci)
			hentikanSakura()
			presetAsli(kunci)
			if kunci == "sakura" then
				mulaiSakura()
			end
		end

		local bersihAsli = cleanupVisualEffects
		cleanupVisualEffects = function()
			hentikanSakura()
			bersihAsli()
		end
	end

	-- ===== HUJAN LEBIH NYATA + BADAI LEBIH TERANG + GENANGAN =====
	do
		-- Pencahayaan badai dibuat lebih terang, suasana tetap mendung
		local b = PRESET.badai
		b.light.Brightness, b.light.ExposureCompensation = 2, 0.15
		b.light.Ambient, b.light.OutdoorAmbient = rgb(135, 145, 162), rgb(155, 168, 186)
		b.light.FogEnd = 900
		b.atmos.Density, b.atmos.Haze = 0.26, 1.8
		b.atmos.Color, b.atmos.Decay = rgb(172, 184, 200), rgb(120, 132, 150)
		b.cc = { TintColor = rgb(218, 228, 242), Saturation = -0.12, Contrast = 0.1, Brightness = 0.03 }

		-- Percikan air di tanah sekitar pemain
		local function percikan()
			local daftar = {}
			for i = 1, math.floor(45 * kualitas) do
				local part = P(
					folderCuaca,
					Vector3.new(0.05, 0.2, 0.2),
					CFrame.new(),
					rgb(215, 230, 245),
					MAT.SmoothPlastic,
					{ Shape = Enum.PartType.Cylinder, CastShadow = false, Transparency = 1 }
				)
				daftar[i] = { p = part, umur = rand(0, 0.35) }
			end
			local folder = folderCuaca
			tambahAnim("cuaca", function(dt)
				if not folder.Parent then
					return false
				end
				local root = getRoot(player.Character)
				if not root then return end
				for _, d in ipairs(daftar) do
					d.umur += dt
					if d.umur >= 0.35 then
						d.umur = 0
						-- satu raycast saja agar ringan; CanQuery=false tidak ikut terkena
						local params = RaycastParams.new()
						params.FilterType = Enum.RaycastFilterType.Exclude
						params.FilterDescendantsInstances = { player.Character }
						local dari = root.Position + Vector3.new(rand(-35, 35), 50, rand(-35, 35))
						local hasil = workspace:Raycast(dari, Vector3.new(0, -150, 0), params)
						d.pos = hasil and hasil.Position
					end
					d.p.Transparency = 1
					if d.pos then
						local k = d.umur / 0.35
						local lebar = 0.2 + k * 1.3
						d.p.Size = Vector3.new(0.05, lebar, lebar)
						d.p.CFrame = CFrame.new(d.pos + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, 0, math.pi / 2)
						d.p.Transparency = 0.55 + k * 0.45
					end
				end
			end)
		end

		-- Tetesan berupa garis tipis (bukan tekstur partikel), jatuh pelan
		local function tetesan()
			local daftar, parts, posisi = {}, {}, {}
			local root = getRoot(player.Character)
			local pusat = root and root.Position or ambilAnchor()
			for i = 1, math.floor(320 * kualitas) do
				local panjang = rand(0.7, 1.3)
				local pos = pusat + Vector3.new(rand(-45, 45), rand(-8, 40), rand(-45, 45))
				parts[i] = P(
					folderCuaca,
					Vector3.new(0.05, panjang, 0.05),
					CFrame.new(pos),
					rgb(200, 218, 240),
					MAT.SmoothPlastic,
					{ CastShadow = false, Transparency = 0.45 }
				)
				daftar[i] = { pos = pos, laju = rand(28, 36) }
			end
			local folder = folderCuaca
			tambahAnim("cuaca", function(dt)
				if not folder.Parent then
					return false
				end
				local r = getRoot(player.Character)
				local c = r and r.Position or pusat
				for i, d in ipairs(daftar) do
					local x, y, z = d.pos.X, d.pos.Y - d.laju * dt, d.pos.Z
					-- sampai di bawah atau tertinggal jauh: jatuh lagi dari atas
					if y < c.Y - 8 or math.abs(x - c.X) > 50 or math.abs(z - c.Z) > 50 then
						x, y, z = c.X + rand(-45, 45), c.Y + rand(28, 40), c.Z + rand(-45, 45)
					end
					d.pos = Vector3.new(x, y, z)
					posisi[i] = CFrame.new(d.pos)
				end
				workspace:BulkMoveTo(parts, posisi, Enum.BulkMoveMode.FireCFrameChanged)
			end)
		end

		local cuacaSebelum = mulaiCuaca
		mulaiCuaca = function(mode)
			cuacaSebelum(mode)
			if mode ~= "hujan" or not weatherPart then
				return
			end
			for _, e in ipairs(weatherPart:GetChildren()) do
				if e:IsA("ParticleEmitter") then
					e:Destroy()
				end
			end
			tetesan()
			percikan()
		end

		local folderGenangan = nil
		local function hapusGenangan()
			if folderGenangan then
				folderGenangan:Destroy()
				folderGenangan = nil
			end
		end

		local function genangan(folder, pos)
			local lebar = rand(3, 9)
			for i = 1, 2 do
				local d = i == 1 and lebar or lebar * 0.65
				local geser = i == 1 and Vector3.zero or Vector3.new(rand(-2, 2), 0.01, rand(-2, 2))
				P(
					folder,
					Vector3.new(0.06, d, d * rand(0.6, 0.9)),
					CFrame.new(pos + geser + Vector3.new(0, 0.04, 0))
						* CFrame.Angles(0, rand(0, 6.28), 0)
						* CFrame.Angles(0, 0, math.pi / 2),
					rgb(95, 115, 138),
					MAT.SmoothPlastic,
					{ Shape = Enum.PartType.Cylinder, CastShadow = false, Transparency = 0.45, Reflectance = 0.35 }
				)
			end
		end

		-- Sebar genangan ke seluruh map, dari yang terdekat
		local function buatGenangan()
			folderGenangan = buatFolder("DoyProject_Puddle")
			local folder, asal = folderGenangan, ambilAnchor()

			local x1, x2, z1, z2, atas = -600, 600, -600, 600, 60
			for _, o in ipairs(workspace:GetDescendants()) do
				if o:IsA("BasePart") and not o:IsA("Terrain") and o.Anchored and o.Transparency < 1 then
					local d = o.Position - asal
					if math.abs(d.X) < 3000 and math.abs(d.Z) < 3000 and math.abs(d.Y) < 500 then
						x1, x2 = math.min(x1, d.X), math.max(x2, d.X)
						z1, z2 = math.min(z1, d.Z), math.max(z2, d.Z)
						atas = math.max(atas, d.Y + o.Size.Y / 2 + 20)
					end
				end
			end

			local jarak = math.max(20, math.sqrt((x2 - x1) * (z2 - z1) / (900 * kualitas)))
			local sel = {}
			for x = x1, x2, jarak do
				for z = z1, z2, jarak do
					table.insert(sel, { x = x, z = z })
				end
			end
			table.sort(sel, function(a, b)
				return a.x * a.x + a.z * a.z < b.x * b.x + b.z * b.z
			end)

			task.spawn(function()
				local acak = jarak * 0.4
				for i, sl in ipairs(sel) do
					if folderGenangan ~= folder then
						return
					end
					local pos, n = tanah(
						asal.X + sl.x + rand(-acak, acak),
						asal.Z + sl.z + rand(-acak, acak),
						asal.Y + atas,
						atas + 600
					)
					if pos and n.Y > 0.98 then
						genangan(folder, pos)
					end
					if i % 6 == 0 then
						task.wait()
					end
				end
			end)
		end

		local presetDulu = terapkanPreset
		terapkanPreset = function(kunci)
			hapusGenangan()
			presetDulu(kunci)
			if kunci == "badai" then
				buatGenangan()
			end
		end

		local bersihDulu = cleanupVisualEffects
		cleanupVisualEffects = function()
			hapusGenangan()
			bersihDulu()
		end
	end

	-- ===== WINTER: salju di platform + rusa dan beruang es =====
	do
		local folderPlatform = nil
		local balik = {} -- [part] = { bahan, warna } sebelum diubah
		local putih = rgb(236, 243, 252)

		local terrainAsli = {} -- potongan terrain sebelum rumputnya dihapus
		local tersembunyi = {} -- [part hiasan rumput] = transparansi asli
		local sesiSalju = 0

		-- Gundukan salju di permukaan yang tadinya berumput
		local function tumpukan(pos, lebar)
			local tinggi = lebar * rand(0.3, 0.5)
			local part = P(
				folderPlatform,
				Vector3.new(lebar, tinggi, lebar * rand(0.8, 1.1)),
				CFrame.new(pos) * CFrame.Angles(0, rand(0, 6.28), 0),
				putih,
				MAT.Snow,
				{ CastShadow = false }
			)
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = part
		end

		-- Ganti material Grass/LeafyGrass menjadi Snow, sehingga helai rumput hilang
		local function hapusRumputTerrain(asal, sesi)
			local terrain = workspace.Terrain
			local potongan = {}
			local ax, ay, az = math.floor(asal.X / 64) * 64, math.floor(asal.Y / 4) * 4, math.floor(asal.Z / 64) * 64
			for x = -512, 448, 64 do
				for z = -512, 448, 64 do
					table.insert(potongan, Vector3.new(ax + x, ay - 96, az + z))
				end
			end
			table.sort(potongan, function(a, b)
				return (a - asal).Magnitude < (b - asal).Magnitude
			end)

			local jumlah, batas = 0, math.floor(480 * kualitas)
			for _, sudut in ipairs(potongan) do
				if sesi ~= sesiSalju then return end
				local region = Region3.new(sudut, sudut + Vector3.new(64, 256, 64))
				local ok, bahan, isi = pcall(terrain.ReadVoxels, terrain, region, 4)
				if ok then
					local asli, permukaan, berubah = {}, {}, false
					for ix, bidang in ipairs(bahan) do
						asli[ix] = {}
						for iy, baris in ipairs(bidang) do
							asli[ix][iy] = table.clone(baris)
							for iz, m in ipairs(baris) do
								if m == MAT.Grass or m == MAT.LeafyGrass then
									baris[iz] = MAT.Snow
									berubah = true
									local atas = bidang[iy + 1]
									if atas and isi[ix][iy + 1][iz] == 0 and math.random() < 0.1 then
										table.insert(permukaan, sudut + Vector3.new(
											(ix - 0.5) * 4,
											(iy - 1) * 4 + isi[ix][iy][iz] * 4,
											(iz - 0.5) * 4
										))
									end
								end
							end
						end
					end
					if berubah then
						terrain:WriteVoxels(region, 4, bahan, isi)
						table.insert(terrainAsli, { region, asli, isi })
						for i, pos in ipairs(permukaan) do
							if i > 13 or jumlah >= batas then break end
							tumpukan(pos, rand(3, 7))
							jumlah += 1
						end
					end
				end
				task.wait()
			end
		end

		local function bersihkanPlatform()
			sesiSalju += 1
			for _, d in ipairs(terrainAsli) do
				pcall(function()
					workspace.Terrain:WriteVoxels(d[1], 4, d[2], d[3])
				end)
			end
			table.clear(terrainAsli)
			for o, t in pairs(tersembunyi) do
				pcall(function()
					o.Transparency = t
				end)
			end
			table.clear(tersembunyi)
			for o, d in pairs(balik) do
				pcall(function()
					o.Material, o.Color = d[1], d[2]
				end)
			end
			table.clear(balik)
			if folderPlatform then
				folderPlatform:Destroy()
				folderPlatform = nil
			end
		end

		local function saljuPlatform()
			folderPlatform = buatFolder("DoyProject_SnowPlatform")
			local asal = ambilAnchor()
			local datar, berumput = {}, {}
			for _, o in ipairs(workspace:GetDescendants()) do
				-- hiasan rumput (tanpa tabrakan) disembunyikan, diganti tumpukan salju
				if o:IsA("BasePart") and not o:IsA("Terrain") and not o.CanCollide and o.Transparency < 1
					and not (folderDunia and o:IsDescendantOf(folderDunia))
					and not o:IsDescendantOf(folderPlatform)
				then
					local nama = string.lower(o.Name .. " " .. (o.Parent and o.Parent.Name or ""))
					if nama:find("grass", 1, true) or nama:find("rumput", 1, true) then
						tersembunyi[o] = o.Transparency
						o.Transparency = 1
						if #berumput < 200 then
							table.insert(berumput, o.Position - Vector3.new(0, o.Size.Y / 2, 0))
						end
					end
				end
				if o:IsA("BasePart") and not o:IsA("Terrain") and o.Anchored and o.Transparency < 0.5
					and o.Size.X >= 8 and o.Size.Z >= 8 and o.CFrame.UpVector.Y > 0.95
					and not (folderDunia and o:IsDescendantOf(folderDunia))
					and not o:FindFirstAncestorWhichIsA("Tool")
				then
					local c = o.Color
					local hijau = c.G > c.R * 1.15 and c.G > c.B * 1.15
					if o.Material == MAT.LeafyGrass or o.Material == MAT.Grass or hijau then
						-- rumput (termasuk platform hijau) jadi salju
						balik[o] = { o.Material, o.Color }
						o.Material, o.Color = MAT.Snow, putih
					end
					table.insert(datar, o) -- diberi salju di atasnya
				end
			end

			for _, pos in ipairs(berumput) do
				tumpukan(pos, rand(2, 4))
			end
			task.spawn(hapusRumputTerrain, asal, sesiSalju)

			-- salju tipis-tipis di platform lain, dari yang terdekat
			table.sort(datar, function(a, b)
				return (a.Position - asal).Magnitude < (b.Position - asal).Magnitude
			end)
			local jumlah = 0
			for _, o in ipairs(datar) do
				if jumlah >= 320 then break end
				local kecil = math.min(o.Size.X, o.Size.Z)
				for _ = 1, math.clamp(math.floor(o.Size.X * o.Size.Z / 300), 1, 5) do
					local d = rand(2.5, math.clamp(kecil * 0.45, 3, 9))
					local x = rand(-(o.Size.X - d) / 2, (o.Size.X - d) / 2)
					local z = rand(-(o.Size.Z - d) / 2, (o.Size.Z - d) / 2)
					P(
						folderPlatform,
						Vector3.new(0.12, d, d * rand(0.6, 1)),
						o.CFrame * CFrame.new(x, o.Size.Y / 2 + 0.07, z) * CFrame.Angles(0, 0, math.pi / 2),
						putih,
						MAT.Snow,
						{ Shape = Enum.PartType.Cylinder, CastShadow = false }
					)
					jumlah += 1
				end
			end
		end

		-- Hewan berkaki empat yang berjalan melingkar mengikuti tanah
		local function hewan(nama, badan, kakiInfo, pusat, radius, laju, arah)
			local m = Instance.new("Model")
			m.Name = nama
			local bagian, kaki = {}, {}
			for _, b in ipairs(badan) do
				local part = P(m, b[1], CFrame.new(), b[3], MAT.Fabric)
				table.insert(bagian, { p = part, cf = CFrame.new(b[2]) * (b[4] or CFrame.new()) })
			end
			for _, x in ipairs({ -kakiInfo.x, kakiInfo.x }) do
				for _, z in ipairs({ -kakiInfo.z, kakiInfo.z }) do
					local part = P(m, kakiInfo.ukuran, CFrame.new(), kakiInfo.warna, MAT.Fabric)
					table.insert(kaki, {
						p = part,
						pinggul = Vector3.new(x, kakiInfo.ukuran.Y, z),
						fase = ((x > 0) == (z > 0)) and 0 or math.pi,
					})
				end
			end
			m.Parent = folderDunia

			local sudut, y, terakhir = rand(0, 6.28), pusat.Y, 0
			tambahAnim("dunia", function(dt, t)
				if not m.Parent then
					return false
				end
				sudut += arah * laju / radius * dt
				local x, z = pusat.X + math.cos(sudut) * radius, pusat.Z + math.sin(sudut) * radius
				if t - terakhir > 0.25 then
					terakhir = t
					local g = tanah(x, z)
					if g then
						y += (g.Y - y) * 0.5
					end
				end
				local pos = Vector3.new(x, y, z)
				local maju = Vector3.new(-math.sin(sudut) * arah, 0, math.cos(sudut) * arah)
				local dasar = CFrame.lookAt(pos, pos + maju)
				for _, b in ipairs(bagian) do
					b.p.CFrame = dasar * b.cf
				end
				for _, k in ipairs(kaki) do
					local ayun = math.sin(t * laju + k.fase) * 0.45
					k.p.CFrame = dasar * CFrame.new(k.pinggul) * CFrame.Angles(ayun, 0, 0)
						* CFrame.new(0, -kakiInfo.ukuran.Y / 2, 0)
				end
			end)
		end

		local V = Vector3.new
		local function rusa(pusat, radius, arah)
			local coklat, muda, tanduk = rgb(146, 100, 62), rgb(214, 188, 150), rgb(92, 68, 46)
			local badan = {
				{ V(1.4, 1.5, 3.4), V(0, 3.5, 0), coklat },
				{ V(0.7, 2, 0.8), V(0, 4.6, -1.7), coklat, CFrame.Angles(-0.45, 0, 0) },
				{ V(0.9, 0.9, 1.4), V(0, 5.6, -2.4), coklat },
				{ V(0.5, 0.45, 0.6), V(0, 5.4, -3.3), muda },
				{ V(0.5, 0.6, 0.3), V(0, 3.9, 1.8), muda },
			}
			for _, sisi in ipairs({ -1, 1 }) do
				table.insert(badan, { V(0.18, 1.8, 0.18), V(sisi * 0.55, 6.7, -2.2), tanduk, CFrame.Angles(0, 0, -sisi * 0.4) })
				table.insert(badan, { V(0.15, 0.9, 0.15), V(sisi * 0.95, 7.1, -2.4), tanduk, CFrame.Angles(0, 0, -sisi * 1.1) })
			end
			hewan("Rusa", badan, { x = 0.5, z = 1.3, ukuran = V(0.35, 2.8, 0.35), warna = tanduk }, pusat, radius, 6, arah)
		end

		local function beruangEs(pusat, radius, arah)
			local bulu, gelap = rgb(240, 240, 232), rgb(45, 45, 50)
			local badan = {
				{ V(2.8, 2.6, 4.6), V(0, 3.1, 0), bulu },
				{ V(2.5, 1, 1.8), V(0, 4.6, -0.9), bulu },
				{ V(1.8, 1.7, 1.8), V(0, 3.6, -3), bulu },
				{ V(0.9, 0.8, 1), V(0, 3.3, -4.3), bulu },
				{ V(0.4, 0.3, 0.2), V(0, 3.5, -4.9), gelap },
			}
			for _, sisi in ipairs({ -1, 1 }) do
				table.insert(badan, { V(0.5, 0.5, 0.3), V(sisi * 0.65, 4.6, -2.8), bulu })
				table.insert(badan, { V(0.2, 0.2, 0.1), V(sisi * 0.45, 3.9, -3.95), gelap })
			end
			hewan("BeruangEs", badan, { x = 0.9, z = 1.6, ukuran = V(1, 2, 1.1), warna = bulu }, pusat, radius, 3, arah)
		end

		-- Pohon natal: daun berbentuk bintang bertingkat, lampu, salju, dan bintang
		local folderPohon = nil
		local WARNA_LAMPU = { rgb(255, 60, 60), rgb(255, 205, 70), rgb(70, 160, 255), rgb(255, 110, 200) }

		local function hapusPohon()
			if folderPohon then
				folderPohon:Destroy()
				folderPohon = nil
			end
		end

		local function bola(m, cf, d, warna, bahan)
			P(m, Vector3.new(d, d, d), cf, warna, bahan, { Shape = Enum.PartType.Ball, CastShadow = false })
		end

		local function pohonNatal(induk, pos, s)
			local m = Instance.new("Model")
			m.Name = "PohonNatal"
			local dasar = CFrame.new(pos) * CFrame.Angles(0, rand(0, 6.28), 0)
			P(m, Vector3.new(3.2 * s, 1.2 * s, 1.2 * s),
				dasar * CFrame.new(0, 1.5 * s, 0) * CFrame.Angles(0, 0, math.pi / 2),
				rgb(92, 62, 40), MAT.Wood, { Shape = Enum.PartType.Cylinder })

			local puncak = 0
			for i = 1, 5 do
				local h = (5 - i * 0.8) * s -- setengah lebar tingkat
				local tinggi = (3.6 - i * 0.2) * s
				local y = 2.2 * s + (i - 1) * 1.75 * s
				local hijau = rgb(20, 82, 46):Lerp(rgb(38, 112, 62), (i - 1) / 4)
				-- dua limas diputar 45 derajat = dahan berbentuk bintang
				for k = 0, 7 do
					local w = Instance.new("CornerWedgePart")
					w.Size = Vector3.new(h, tinggi, h)
					w.CFrame = dasar * CFrame.new(0, y + tinggi / 2, 0)
						* CFrame.Angles(0, k * math.pi / 4, 0)
						* CFrame.new(-h / 2, 0, h / 2)
					w.Color, w.Material = hijau, MAT.Grass
					w.Anchored, w.CanCollide, w.CanTouch, w.CanQuery = true, false, false, false
					w.Parent = m
				end
				for k = 0, 3 do
					local putar = dasar * CFrame.Angles(0, k * math.pi / 2, 0)
					bola(m, putar * CFrame.new(h * 0.95, y + 0.25 * s, h * 0.95), 0.7 * s, rgb(244, 248, 255), MAT.Snow)
					local diagonal = putar * CFrame.Angles(0, math.pi / 4, 0)
					bola(m, diagonal * CFrame.new(h * 0.9, y + 0.1 * s, h * 0.9), 0.4 * s,
						WARNA_LAMPU[(i + k) % #WARNA_LAMPU + 1], MAT.Neon)
				end
				puncak = y + tinggi
			end

			for k = 0, 1 do
				P(m, Vector3.new(1.3 * s, 1.3 * s, 0.3 * s),
					dasar * CFrame.new(0, puncak + 0.5 * s, 0) * CFrame.Angles(0, 0, k * math.pi / 4),
					rgb(255, 214, 80), MAT.Neon, { CastShadow = false })
			end
			m.Parent = induk
		end

		pohon = function() end -- pohon lama diganti pohon natal

		-- Sebar pohon ke seluruh map, bertahap dari yang terdekat
		local function sebarPohon()
			folderPohon = buatFolder("DoyProject_Trees")
			local folder, dunia, asal = folderPohon, folderDunia, ambilAnchor()
			local x1, x2, z1, z2, atas = -600, 600, -600, 600, 60
			for _, o in ipairs(workspace:GetDescendants()) do
				if o:IsA("BasePart") and not o:IsA("Terrain") and o.Anchored and o.Transparency < 1 then
					local d = o.Position - asal
					if math.abs(d.X) < 3000 and math.abs(d.Z) < 3000 and math.abs(d.Y) < 500 then
						x1, x2 = math.min(x1, d.X), math.max(x2, d.X)
						z1, z2 = math.min(z1, d.Z), math.max(z2, d.Z)
						atas = math.max(atas, d.Y + o.Size.Y / 2 + 20)
					end
				end
			end

			local jarak = math.max(32, math.sqrt((x2 - x1) * (z2 - z1) / (180 * kualitas)))
			local sel = {}
			for x = x1, x2, jarak do
				for z = z1, z2, jarak do
					table.insert(sel, { x = x, z = z })
				end
			end
			table.sort(sel, function(a, b)
				return a.x * a.x + a.z * a.z < b.x * b.x + b.z * b.z
			end)

			task.spawn(function()
				for i, sl in ipairs(sel) do
					-- berhenti jika preset berganti atau entity dimatikan
					if folderPohon ~= folder or folderDunia ~= dunia then
						break
					end
					local x = asal.X + sl.x + rand(-jarak, jarak) * 0.35
					local z = asal.Z + sl.z + rand(-jarak, jarak) * 0.35
					-- jangan tumbuh tepat di posisi awal pemain
					if (Vector3.new(x, asal.Y, z) - asal).Magnitude > 14 then
						local pos = tanah(x, z, asal.Y + atas, atas + 600)
						if pos then
							pohonNatal(folder, pos, rand(0.8, 1.5))
						end
					end
					if i % 4 == 0 then
						task.wait()
					end
				end
			end)
		end

		local duniaLama = bangunDunia
		bangunDunia = function(kunci)
			hapusPohon()
			duniaLama(kunci)
			if (kunci ~= "winter" and kunci ~= "aurora") or not folderDunia then
				return
			end
			sebarPohon()
			local pohonIni = folderPohon -- hanya pohon milik dunia ini yang dihapus
			folderDunia.Destroying:Connect(function()
				pohonIni:Destroy()
			end)
			if kunci ~= "winter" then
				return
			end
			local a = ambilAnchor()
			for i = 1, math.ceil(4 * kualitas) do
				local pos = titikAcak(10, 70)
				if pos then
					rusa(pos, rand(10, 22), i % 2 == 0 and 1 or -1)
				end
			end
			for i = 1, math.ceil(2 * kualitas) do
				beruangEs(a, 24 + i * 14, i % 2 == 0 and 1 or -1)
			end
		end

		local presetSebelum = terapkanPreset
		terapkanPreset = function(kunci)
			bersihkanPlatform()
			presetSebelum(kunci)
			if kunci == "winter" or kunci == "awanungu" then
				saljuPlatform()
			end
		end

		local bersihSebelumnya = cleanupVisualEffects
		cleanupVisualEffects = function()
			bersihkanPlatform()
			bersihSebelumnya()
		end
	end

	-- ===== TEMA AWAN UNGU: langit awan ungu + pencahayaan lembut =====
	do
		PRESET.awanungu = {
			nama = "Awan Ungu",
			cuaca = "salju", -- salju turun otomatis
			dunia = "awanungu", -- entity tersebar di seluruh map
			light = {
				ClockTime = 14,
				Brightness = 2.1,
				ExposureCompensation = 0.05,
				Ambient = rgb(122, 108, 164),
				OutdoorAmbient = rgb(148, 132, 190),
				ColorShift_Top = rgb(200, 170, 240),
				ColorShift_Bottom = rgb(95, 75, 160),
				EnvironmentDiffuseScale = 0.7,
				EnvironmentSpecularScale = 0.7,
				GlobalShadows = true,
				ShadowSoftness = 0.25,
				FogColor = rgb(170, 145, 215),
				FogStart = 300,
				FogEnd = 3000,
			},
			-- Haze 0 supaya latar langit tidak tertutup kabut
			atmos = { Density = 0.2, Offset = 0, Color = rgb(195, 170, 238), Decay = rgb(135, 110, 195), Glare = 0, Haze = 0 },
			cc = { TintColor = rgb(244, 236, 255), Saturation = 0.12, Contrast = 0.06, Brightness = 0.04 },
			bloom = { Intensity = 0.2, Size = 20, Threshold = 2 },
		}

		-- Gambar 6 sisi langit, ditanam di script
		local GAMBAR = {
			bk = [[
/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYaHSUfGhsjHBYWICwgIyYnKSopGR8tMC0oMCUoKSj/2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgo
KCgoKCgoKCj/wAARCAMAAwADASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW
V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAEC
AxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq
8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDxXFIRTyKTFfUGw2kp2KKQDaKWkoASilooENopaKQDaKWigBtFLRQAlJS0UAJRS0lACUUtFACUlLRQAlFLRQAlFFFABRRRQAUUUUAFFFFABRRRQAUUUlAC0UUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUU
AFJS0UAFJS0UAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFLRQAUUUUAFFLRQAlLRS0AJS0UtACUUtLigBKKXFFABRS0UAFFFLTAKKKWgBKWilAoGJilxS4pcUwHYpCKdRQAzFJT8UmKAGUYp2KTFADaSnUYpANpKdRQA2ilooENopaKAEpKWikAlJTqSgBKSnUlACUU
tFADaKWigBKKWkoAKSlooASilpKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACikpaACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKWgBKWiigAoopaAEopaKACilooASlopaAEpaKWgBKWiigAopaKACilopgFFFLQMKMUuKMUAFG
KcBSgUwG4pcUuKXFACAUtKBRQAuKMU7FGKYDKDTjSUANxSYp2KKQDcUmKfigigCPFJinkUmKAGYop2KSkA2ilooAbRTqSgQ2inUlACUlOpKQCUUtFADaKXFFADaKXFFACUUtJQAlFLRQAlFLRQAlJS0UAJRS0UAJRS0UAJRS0lABRRRQAUUUUAFFFFABRRRQAUUUUAFF
FFABRRRQAUUUUAFFFLQAlFLRQAlFLRQAlLRRQAUUUtACUUtFABRRS0AJS0UUAFFLRQAUUtFACUtFLQAlLRS0wEopaKACilooGFGKXFLigBMUuKMUuKYCYpQKXFOAoAQCnYpwFIaAExRS0YpgJijFOxRigBaKdikxTAaaSnYpMUgEpKWigBKXFFOAoAbtpCtS44o20gIC
KaRU5WmEUAREUmKeRSYoAbikxTsUYoAbSU7FJikAmKSnUlAhKKWkoASilooAbRTqSkAlFLRQA2ilooAbRTqSgBKKXFFACUUtJQAlFLRQAlFLRigBKKWigBKKKKACiiigAooooAKKKKACiiigAooooAKKWigBKKWigBKKWigAoopaAEopaKAEpaKWgBKKWigAoopaAEpa
KKACilopgFFLRQAlLRiloASloxS4oGJS0uKMUwExSgUoFOAoAbilxTgKMUANApcUuKUCmAgFPUUKKkAoAbjikIp5ppoAbS4pQKdigBmKKdijFMBxFJin0YpjI8UEU8im0gGEUmKfijFAhuKcBRilAosAoFPA4pFU1IBikMiZajZanYUxhzQIrkU0ipmWmEUAR4pMU/FG
KQDMUmKfilxQBHikxUhWk20AR0U/FJikAyinEUmKAEpMU6koEJRS0UANopaKAEpKdSUgEopaKAEpKdRQA2ilooASilooAbRTqSgBKKWjFACUUtFACUUtGKAEopaMUAJRS0UAJRS0UAJiilpaAEopaKAEopaMUAJilpaKAEopaKAEpaKWgBKKWimAUUtFACUtFLQAlFLi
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
qQtUO6k3Uibkxak31CWpN1AEu+kL1FupC1AXJd1JuqLdSFqAJd1JuqLdRuoESbqQtUZak3UguS7qTdUW6k3UAS7qTdUW6jdQBJuoLVFmkzQBLupN1R5pM0ASbqTdTM0maBEm6k3UzNGaAH5pM0zNGaAH5pM02jNADs0ZptFAC5ozTaKAHZozTaKAFzRmkooAXNGaSigB
c0ZpKKAFzRSUUALRSUUALRSUUALSUUUALRSUUAFLSUUALRSUUALRSUUALmjNJRQAtGaSigBc0ZpKKAHZozTaKAHZozTaKAHZpc02igB2aXNMzRmgB+aXdUeaM0ASbqXdUeaM0ASbqXdUWaXNAyXdS7qhzS5oAl3Uu6oc0u6gCYNS7qg3Uu6gCfdS7qg3Uu6gCfdQGqHd
S7qYE26lDVDuo3UAT7qXfUG6l3UDJ99KHqDdS7qALAalDVX3Uu6gCxupQ1Vw1KGoHch3Um6o91JupEkm6jdUWaCaAJN1IWqPNJmgCTdSbqZmkzQA/dSbqbmkzQIfmkzTc0maAHZozTaKAFzRmkooAXNJmikoAXNGaSigBaKSigAooooAKKKKACiiigAooooAKKKKACii
igAooooAKKKKACiiigAoopaAEooooAKKKKACilpKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAClpKKAFopKKAFzRmkooAdmjNNooAdmjNJRQA7NGabRQA/NLmo80uaAH7qXdUeaXNAEm6l3VFmlzQMl3Uu6oc0uaAJd1LuqL
NG6gCbdS7qh3Uu6gCPNGabmkoEOzSZpKKAFzRmkpKAFzRSUUALmikooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAopaSgAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiig
AooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAopaSgAooooAWikooAXNFFJQA7NGabS0ALmlzTaKAHZpc0ylzQAlJRRQAUUUUAFFFFABRRRQAUUUUAFFFFAC0lFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFF
ABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRS0lABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUALSUUUAFFFFABRRRQAUUUUA
FFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFLSUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFLQAlFFFABRRRQAUUUUAFFFFABRRRQAU
tJRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUtJQAUUUUAFLSUUALSUUUAFFFFABRRRQAUUUUAFFFLQAlFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAtJRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRS0AJRRRQAUUUUAFFFFABRRRQ
AUtJRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFLQAlFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRS0lABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUALSUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQ
AUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFF
FFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUtJRQAUUUUAFFFFABRRRQAUtJRQAUtJRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUtJRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFF
FLQAlFFLQAlFFFABRRRQAUUUUAFFFFABRRRQAUUtJQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRR
RQAUUUUAFFFFAC0lFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUtJQAUUUUAFFFFABRS0lABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUU
UAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUtJRQAUUUtACUUUUAFFFFABRRRQAUUUUAFFFFABRRRQ
AUUUUAFFFFABRRRQAUtJRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABS0lFABRRRQAUUUUALSUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRS0lABRRRQAUUUUAFFFFABRRRQ
AUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFAC0lFFABRRRQAUUUUAFFFFAC0lFFABRRRQAUUUUAFFFLQAlFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAtJRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQ
AUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFLSUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABS0lFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFAB
RRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFLQAUlFFABRRRQAUUUUALSUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFF
FFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRS0AJRRRQAUtJRQAUUU
tACUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAtJRRQAUUUUAFFFFABRRRQAUUUUALSUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFF
ABRRRQAUUUUAFFFFABRRRQAUUtJQAUUUUAFLSUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUA
FFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRR
RQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRS0lABRRS0AJRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAf//Z]],
			rt = [[
/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYaHSUfGhsjHBYWICwgIyYnKSopGR8tMC0oMCUoKSj/2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgo
KCgoKCgoKCj/wAARCAMAAwADASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW
V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAEC
AxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq
8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDxXFJTyKSvqDYbSU7FFIBtJTsUlACUUtJQISilooAbRS0UgG0UtFACUlOpKAEopaSgBKKWigBKSlooASilooASiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACikpaACiiigAooooAKKKKACiiigAooooAKKKK
ACiikoAWiiigAooooAKKKKACiiigAooooAKKKKACiiigAopaKACiiigAopaKACiiloASloooAKWiigAopaKACilooAKKWimAUUUtACUtGKXFAxMUtLilxTAdikxTqMUAMxSEU8ikxQAyjFOxSYoAbSU7FGKQDaKWkoASilooENopaKAEpKWikAlJTqSgBKTFOpKAEopa
KAG0UtFACUUtJQAUlLRQAlFLRQAlFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFJQAtFJS0AFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRS0UAJS0UUAFFFLQAlLRRQAUUtFABRRS0AJS0UtACUtFFABRS4opgFFLRQAlLS0UDEpaWjFACUu
KcBS4pgNxS4pcUuKAExS4paKAFoxTsUlMBMUhp2KTFADcUhFOxRigBmKCKdijFIBmKTFPIpMUAMop2KTFIBuKKWigBtFLRQISkpaKAEpKdSUgExRS0UANopaKAEpKWigBKKWigBtFLRQAlFLSUAFJS0UAJRS0UAJRS0UAJRS0lABRRRQAUUUUAFFFFABRRRQAUUUUAFF
FFABRRRQAUUUUAFFFFABRS0UAJRS0UAJS0UUAFFFLQAlFLRQAUUtFACUtFFABRS4ooAKKWigBKXFFLQAlLRS0wEopaKACiloxQMKKWlxQAmKXFLijFMBMUoFLinAUAIBTsU4CkNACUUtGKYCYop2KMUALRTsUmKYDTSU4ikxSASkp2KSgBMUYpcUoFADSKQipccUm2kB
ERTSKlIppFAEeKSnkUmKAG4pKdiigBtJTsUlIBKSnUlAhKMUtFADaKWikAlJTqSgBKKWigBtFLRQA2ilooASilooASkp1JQAlGKWigBKKWigBKKWkoAKKKKACiiigAooooAKKKKACiiigAooooAKKWigBKKWigBKKWigAooooAKKWigBKWiloASilooASlpaKAEpaKKA
CilopgFFLRQAlLRS0AJS0YpaBiUuKMUuKYCYpcUuKUCgBMUuKXFLigBuKXFLilApgIBT1FCingUAJ2ppFSEU00ANxS4pQKcBQAzFFOxRimA4ikxT6AKYyMiginsMU2kAwikxT8UYosIaBTsUYp2M0AIBTgOKcqE07bikBAwqMirDiomFAERFJinkU0igBuKTFPxSYpAN
xSYp2KMUAMxRin4pMUAMop2KTFIBtFOxSYoASkp1JigQlFLRQA2ilooASkxTqSkAlFLRQAlGKWigBtFLRQAlFLRQAlJTqKAG0UtFACUUtFACUUtFACUUtFACUUtFACUUtFACUU6igBKKWigBMUUtFACUtLRQAmKKWigBKWlooASjFLRTASlpaKAEpaKKACilxS4oGJRi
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
KKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAClpKKAFopKKAFozSUUALmlzTaWgBc0uabRQA/NGaZmlzQAlJRRQA
UUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFLQAlFFFAC0lFFABRRRQAUUUUAFFFFABRRRQAUUtJQAUUUUAFFFFABRRS0AJRRRQA
UUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUtACUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABS0lFABRRRQAUUUUAFFFLQAlFLSUAFFFFABRRRQAUUUUAFFFFABRRRQA
UUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABS0lFABS0lFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRS0lABRRRQAUUUUAFFFFABRRRQAUUUUAF
FFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAtJRRQAUUUUAFFFFABRRRQAUUUUAFFF
FABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRS0AJRRRQAtJRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUU
AFFFFABRS0lABRRRQAUUUUAFFFFABRRRQAUUtJQAUUUUAFFFLQAlFFFABRRRQAUUUUAFFFFABRRS0AJRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUU
AFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUALSUtJQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRS0lA
BRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFLQAlFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFLSUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAF
FFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFLSUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFF
FABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFAC0lFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFLSUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUU
AFFFFABRRRQAUUtJQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAF
FFFABRS0lABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRS0AJRRRQAUUUUAFFLSUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUtJRQAUUUUAF
FFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFLSUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFLSUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUtABSUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFAC0
lFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAtJRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFLQAlFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFLSUUAFFFFABR
RRQAUUUUAFFFFABRRS0AJRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFLQAlFFFABRRRQAUUUUAFFFFABS0lFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUU
UUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFLQAlFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFLQAlFFFABRRRQAUUUUAFFFFABRRS
0AJRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABS0lFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFA
BRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUU
UUAFFFFAH//Z]],
			ft = [[
/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYaHSUfGhsjHBYWICwgIyYnKSopGR8tMC0oMCUoKSj/2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgo
KCgoKCgoKCj/wAARCAMAAwADASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW
V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAEC
AxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq
8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDxXFFOxSEV9QbDaSnYoxSAbSU6koASkxTqSgQlFLRQA2ilopANopaDQAlJTqSgBKKWkoASilooASkpaKAEopaKAEooooAKKKKACiiigAooooAKKKSgBaKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACi
iigAoopKACloooAKKKKACiiigAooooAKKKKACiiigAooooAKKWigAooooAKKWigAoopaAEpaKWgBKKWloASilooAKKWimAUUUtACUtFLQAlLS0YoGJS4pcUuKYDsUmKdiigBmKTFPxSUAMop2KTFADaSnYoxSAbSU6jFADaKWigQ2ilooASkpaKQCUlOpKAEpKdSUAJR
S0UANopaKAEopaSgApKWigBKKWigBKKKKACiiigAooooAKKKKACiiigAoopKAFooooAKKKKACiiigAooooAKSlooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACilooASloooAKKKWgBKWiigAopaKACiiloASlopaAEopaKACilopgFFLRigBKWilxQMSlpaMUA
GKKXFOApgNxS4pcUuKAExS0uKKYC0Yp2KMUANpMU7FJQA3FJin4pMUANxSEU/FJikAzFJinkUhFADKKdikxSAbRilooAbRS0UCEpKdSUAJSU6kpAJRS0UANopaKAG0UtFACUUtJQAlFLRQAlFLSUAFJS0UAJRS0UAJRS0UAJRRRQAUUUUAFFFFABRRRQAUUUUAFFFFAB
RRRQAUUUUAFFFFABRRRQAUUtFACUUtFACUtFFABRRS0AJRS0UAFFLRQAlFLiloASilooAKKWjFABRRS0AJRS0tMBKKWigAopaKBhRS4pcUwExQBS4pcUAJilApRTgKAEApcU4Cg0ANxS0UuKYCYoxTsUYoAWinYpMUwGmkp2KSkAlJTsUlACUuKKcBQAwikIqXHFG3ik
BARSEVKVphFADMUmKeRSYoAbikp2KTFADaKdikxSASkp1JQISkp1FADaKWigBKSnUlIBKSnUUANopcUUAJikp1JQAlFLRQAlJTqSgBKKWigBKKWigBKKWkoAKKKKACiiigAooooASloooAKKKKACiiigAopaKAEopaKAEopaKAEpaKWgBKKWigBKWiloASilooAKKKWg
BKWiigAopaKYCUtLRigBKWiloASlopcUDEpcUuKXFMBoFLinAUuKAG4pcU7FGKAG4pcUuKXFMBAKcBQop4FABimkU8immgBMUtKBTgKAGYopxFGKYDiKTFPoApjGYpCKewptIBhFJinmjFAhuKdRilFABinAcUqrTsYpAQsKjYVOwqNhzQBERSYp5FNIoAbikIp1GKQD
MUYp2KMUAMxRinYoxQAzFFOxSYpANop2KTFACUlOpMUCEopaKAG0UtFACUUtFIBtFLRQAlJTqKAG0UtGKAEopaMUAJSU6koASilooASilooASilooASilooASilooASilooAMUUtGKAEopaKAEopaKACilooASjFLRQAlLRS0AJRS0YpgFFLiigBKWiloASilxS4oGJR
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
l3Um6ot1JupAS7qTdUW6jdQBJuo3VFupM0AS7qTdUeaTNAEm6k3UzNJmgRJupN1MzRmgB26jNMzRmgB+aTNNooAdmkzSUUALmjNJSUAOzRmm0UALmjNJRQAtGaSigBc0ZpKWgAzRSUUALRSUUALRSUUAFLSUUALRSUUALRSUUALRSUUALRSUUALRmkooAXNFJRQAuaM0
lFADs0ZptFADs0ZptLQAuaXNNooAdmlzTM0ZoAfml3VHmjNAEm6l3VHmjNAEm6l3VFmlzQBLupd1Q5pc0DJd1LuqHNLmgCbdS7qh3UbqAJ91LuqDdS7qAJ91G6od1LupgTbqXdUO6jdQBPupd1QbqXdQMn30u+oN1LuoAsB6UNVfdShqALAal3VXDUoagLkO6k3VGWpN
1IRJupN1R7qM0ASbqTdUeaTNAEm6k3UzNJmgB+6kJpuaTNAh+aTNNzSZoAfmkzTc0ZoAdmkzSUlADs0maSigBc0GkooAWikooAWikooAKKKKACiiigAooooAKKKKACiiigAooooAKKWkoAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiig
AooooAKKKKACiiigAooooAKKKKACiiigApaSigBaKSigBaM0lFADs0ZptFADs0ZptLQA7NGabRmgB+aXNR5pc0AP3Uu6o80ZoAl3Uoaos0uaBku6l3VDmlzQBLupd1RZo3UATbqXdUO6l3UAR5pM0maTNAh2aTNJRQAuaKSkoAXNFJRQAtFJRQAUUUUAFFFFABRRRQAU
UUUAFFFFABRRRQAUUUUAFFLSUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRS0lABRRRQAUUUUAFLSUUAFLSUUALRSUUALRmkoo
AdmjNNpaAFzS5ptGaAHZpc0zNLmgBKSiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoopaAEpaSigAooooAKKKKACiiigAooooAKWkooAKKKKACiiigAooo
oAKKKKACiiloASiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKWkooAKKKKACiiig
AooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiloASiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAC
iiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooo
oAKKKKACiiigAooooAKKKKACiiigAooooAKKKWgBKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooA
KKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiloASiiigAooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAKKWkoAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAC
iiigAooooAKKKKACiiigAooooAKKKKACiiigAopaSgAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAFpKKKACiiigAopaSgAooFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUtACUUUUAFFFFABRRRQAUUUUAFFFFABRRRQA
UUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUtACUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUtJS0AJRRRQAUUUUAFLSUUAFFFFABRRRQA
UUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUtJRQAUUUUAFFFFABRRRQAUUUUAFFFFABRS0lABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFAC0lFFABRRRQAUUUUAFFFFABRRRQAUUUUAF
FFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUtJRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRS0lABRRRQAUUUUAFFFLQAlFFFAC0lFFABRRRQAUUUUAF
FFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUALSUUUAFFF
FABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUALSUUUAFFFFABRRRQAUUUUAFFFFABS0lFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFLSUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRR
QAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFLSUAFFFFABRRRQA
UUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFLSUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABS0lFABR
RRQAUUUUAFFFFABS0UlABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRS0
lABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUtACUUUUAFFFFABRRRQAUtJRQAUUUUAFFFFABRRRQAUUUUAFFFFABS0lFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAtJRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFF
FABRRRQAUUUUAFFFFAC0lFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFLQ
AlFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABR
RRQAUUUUAFLSUUAFFFFABRRRQAUUUUAFFFFABRRRQB//2Q==]],
			lf = [[
/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYaHSUfGhsjHBYWICwgIyYnKSopGR8tMC0oMCUoKSj/2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgo
KCgoKCgoKCj/wAARCAMAAwADASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW
V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAEC
AxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq
8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDxU0lPIpK+oNhuKSnYpKQCUlOpKAEopaKBDaKWigBtFLRSAbRS0UAJSUtFACUUtJQAlFLRQAlJS0UAJRS0UAJRRRQAUUUUAFFFFABRRRQAUUUUAFFJS0AFFFFABRRRQAUUUUAFFFFACUtFFABRRSUALRRRQAUUUUAFFFFABSUt
FABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFLRQAlLRRQAUUtFABRRS0AJS0UUAFFLRQAUUtFABRS0UAFFFLTASlopaAEpaMUuKBiUuKXFKBTAdikIp2KKAGYpMU/FJigBlGKdikxQA2ilxRikA2ilpKAEopaKBDaKWigBKSlopAJSU6koASkp1JQAlFL
RQA2ilooASilpKACkpaKAEopaKAEooooAKKKKACiiigAooooAKKKKACiiigAooooAKSlooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACilooASloooAKKKWgBKWiigAoopaAEpaKWgBKWiloASloooAKKWimAUUtFABRS0UDEpaXFGKADFG
KcBS4pgNxS4pcUuKAExS0tFAC4oxTsUlMBuKCKcRSUANpMU7FFADcUhFPxSEUgGYpMU8ikxQAzFFOIpMUgG0UtFAhtFLRQA2inUlACUlOpKQCUUtFADaKWigBtFLRQAlFLRQA2ilooASilpKACiiigBKKWigBKKWigBKKKKACiiigAooooAKKKKACiiigAooooAKKKKA
CiiigAooooAKKKKACilooASilooAKSlooAKKWigBKKWigAoopaAEopaKACilooAKKWjFACUtFLQAlFLS0wEopaKACilooGFFLilxQAlGKWlxTATFKBSgU4CgBAKXFPApDQAlGKWjFMBKKdijFAC0U7FJTAaaSnEUmKQCUlOpKAEpcUUoFACYppFS44o20gISKaRUxWmE
UAR4pMU8ikIoAbikp2KMUAMoxTsUlIBKSnUlAhKKWigBtFLRQAlJS0UgEpKdSUAJRS4ooASkp1JQAlFLRQAlFLSUAJRS0UAJRS0UAJRRRQAUUUUAFFFFABSUtFABRRRQAlLRRQAUUtJQAUUtFACUUtFACUUtFACUtFLQAlFLRQAlLRS0AJRS0UAFFLRQAlLRRQAUUtFM
AopaKAEpaMUtACUtFLQMTFLijFLimAmKXFLilxQAmKBTsUYoASlpaXFMBAKcooAp4FAB2ppFPxTTQAmKXFKBTsUAMxRTiKMUwHEUmKfRimMjxRinsKbSAYRSYp5FGKLCGgU7FGKcBQAgFPA4oVTTsUgImFRsKnYVGw5oAhIpMVIRTCKAG4pMU/FJikAzFFOxRigBmKMU
7FGKAGUU7FJikA2inYpKAEpKdikoEJRS0UANopaKAEpKdSYpAJiilooASkp1FADaKWjFACUUtFADcUU6igBtFLRQAmKKXFFACUUtFACUUtFACUUtFACUUtGKAEopaWgBKKWigBKKWigBKWiloASilooASlpaKAEopaMUwCilooASlopaAExRilxS4oGJRilxS4oATFGK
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
rfSb6q76PMoC5a8yk8yqvmUnmUXC5b8yk8yqnmUeZRcLlrzKPMqp5lJ5lFwuW/Mo8yqnmUnmUXFct+ZR5lU/Mo8ygLlvzKTzKqeZSeZSuFy55lJ5lVPMpPM96LhcueZ70eZ71T8yjzKAuW/M96PMqn5nvR5lFwuW/Mo8yqfmUeZRcLlzzPejzKp+ZSeZRcLlzzKPMqn5
lHmUXC5c8yjzKp+ZR5lFwuXPMo8yqfmUeZRcLlzzKPMqn5lHme9FwuXPMo82qfmUeZ70XC5c8yjzKp+ZR5nvRcLl3zKPM96p+ZR5lFwuXPM96PMqn5lHmUXC5d8z3o8z3qn5lHmUXC5d8z3o8yqXmUvmUXC5d8z3o8yqXmUvmUXC5d8yjzKpeZS+Z70XC5d8yjzKp+ZR
5lMLl3zKPMqn5lL5lAXLnmUeZVPzKXzKLjuXPMpfMqn5lHmUXC5c8yl8yqfmUvmUBct76XfVQSUeZQFy3vpd9VPMpfMoC5b30b6q76PMoC5b30b6q76XfQFy1vpd9VfMpd9Ayzvpd9Vd9LvpgWd9Lvqtvo30AWd9Lvqtvpd9AFjfSh6rb6XfRcCzvpd9Vt9LvouBW30m
+q++kL0ibljfSb6rl6TfSC5Z30m+qxek30Bcs76TfVbfSF6ALPmUm+q++k30AWPMo8yq2+k30AWfMpPMqt5lJ5lAizvpN9VvMpPMouFyzvo31V8yk8yi4FrfSb6qmT3pN/vSC5a30nmVV8yk8z3oC5b8yk8yqhko8ygLlrzKTzKq+ZSGSgVy15lHmVU8yk8ygLlsyUnm
VU8yjzKAuW/MpPM96qeZSeZQFy2ZPejzKp+ZR5lAXLfme9Hme9U99HmUXC5b8yjzPeqe+jzKBXLfme9HmVU8yk30guW/Mo8yqnmUb6AuW/MpPMqp5lHmUBct+ZR5lVPMo8ygLlvzKPMqp5lHmUBct+ZR5lVPMo8ygLlvzKPMqp5lHmUBct+ZS+ZVPzKPMoC5c8yjzKqe
ZR5lAXLnmUeZ71T30vmUBcueZ70eZVPfRvphcueZS+Z71T30vmUrhcueZR5lU99L5lMdy55lL5lUvMpfMoC5c8yl8yqfmUeZQFy75lHmVTElL5lAXLnmUvmVT8yl8ygLlzzKXzKp+ZR5lA7lwSUvmVT8yl8ygLlzfS76p+ZS+ZQFy5vo31UElKJKALe+l8z3qp5lL5lM
C3vpfMqp5lL5lAFvzKPMqrvpd9Ay0JKXzKq76XfQBaD0u+qm+l30AW99Lvqpvpd9AXLW+l31V30oegLlrfS76q76XfTC5W30m+q++k31IrlgvSF6rl6QvQFyxvpC9V99JvoFcsF6TfVcvSb6AuWN9JvqtvpC9AXLJek31W30m+lcLlkvSGSq2+k30CuWfMpDJVYvRvoC
5Y8ykL1W30m+gLlkvSF6reZSF6AuWd9JvqtvpN9AizvpN9Vt9JvoAs76C9Vt9JvoAs+ZSeZVbfSb6QFnzKTzKrb6TfQBa8ykMlVt9JvoAs+ZR5lVt9JvoAs76TfVbfRvoAs76TfVbfRvoFcs76TfVbfRvoC5Z30eZVbfSb6AuWt9Jvqtuo30Bcs76N9Vt9G6gLlnfRvq
tvo3UBcs+ZR5lVt9G+gLlnzPejfVbfRuoC5Z30eZVbdRvoC5a8yjfVXfS7qAuWt/vRvqrvo30Bctb6XfVXfRvoC5a30vmVV30b6BlvzKPMqrvo30AW/MpRJVTfS+ZQBa8yl8yqu+jfQBb8yl8yqm+lD0wLe+l31U30b6ALe+l31V30b/AHoAt76XfVQPS76ALe+l31UD
0oegdy3vpRJVTfS76AuW/MpfMqoHpd9AXLYkpRJVTfSh6AuWw9KHqpvpd9Mdy3vpQ9VA9LvoC5bD0u+qoelD0Bctb6XfVUPSh6AuWg9KHqrvpd9A7lrfS76q76XfQFytvpC9Q76QvSJuTb6TfUBekL0Bcn30m+oN9IXoETl6QvUBek30AT76TfUBek30ATl6TfVffSF6
QFjfSb6r76TfQBOXo31X3UhagVycvSb6gLUbqAuTb6TfUO6k3UATb6TfUO6jdQFyXfRvqHdSbqAuTb6TdUO6jdQK5Luo3VCWpN1ILk26k3VFupN1AE26k3VFupN1AE26k3VDuo3UATbqN1Q7qTNFwJt1JuqLNGaAJd1G6os0maAJt1JuqLNGaAJd1G6os0ZoES7qN1RZ
ozQBLuo3VFmjNAEu6jdUWaM0AS7qN1RZozQBLuo31FmjNAE26jdUOaM0DJt9G6oc0uaAJt1G6oc0bqAJt1LuqDdS7qAJt1LuqDdS7qAJt1LuqDdRuoAsbqN1QbqXdQBPuo3VBupd1AXJ91LvqANRuphcsb6N9QbqXdQO5OHpd9V91LuoC5Y30oeq+6l3UAWN9KHqvuo3
UBcsh6XfVbdS7qAuWd9OD1V30oegZa30oeqoel30AWg9LvqtvpQ9MCyHpQ9Vt9KGoAs76XfVYPS76ALO+l31WD0oegdyzvpQ9V99KHoC5X3UhaoS1JupE3Ji9JvqHdSbqAJS9JvqLdSbqAJS1JuqLdSFqAJd1JuqLdRuoESbqTdUe6k3UguS7qTdUW6k3UAS7qTdURaj
dQBJuo3VFmkzQBLupN1R5pM0ASbqQtTM0ZoAfupN1MzRmgQ/dSZpmaM0APzSZptFADs0maSigBc0ZpKSgB2aM02igBc0ZpKKAFzRSUUALRSUUALmikooAWikooAWikooAWikooAWikooAWikooAWikooAXNFJRQAuaM0lFAC0ZpKKAFzRmkooAdmjNNooAdmjNNpaAHZ
ozTM0tADs0uaZmigB+aXdUeaXNAD91LuqPNGaAJN1LuqLNLmgCXdS7qhzS5oGTBqA1Q5pc0ATbqXdUO6jdQBPupd1QbqXdQBNupd1QhqXdTAm3Uoaod1LuoAmDUu+oN1LuoGTh6XfUG6l3UAT76dvqvupd1AFgNShqrhqXdQBDupM1GWpC1IRLupN1RZozQBJupN1R5p
M0ASbqTdTM0maAH7qTNNzSZoEPzSZpuaTNADs0ZpuaKAHZpM0lJQA7NGabRQAuaM0lFAC0UlFAC0lFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFLSUAFFLSUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAF
FFFABRRRQAtJRRQAtFJRQAtFJRQA7NGabS0ALmjNJRQA7NGabmjNAD80uajzS5oAfml3VHmlzQBJupd1RZpc0DJd1LuqHNLmgCbdRuqLNG6gCbdShqh3Uu6gCPNJmkzSZoEOzRmm0UALmjNJRQAZopKKAFopKKAFpKKKACiiigAoopaAEooooAKKKKACiiigAooooAKK
KKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACilpKACiiigBaSiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigBaKSigBc0ZpKWgBc0ZptLQAuaUGm0UAOzS5p
lLmgBKSiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKWkoAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKWkoAKKKKAFpKKKACiiigAooooAKKKKAC
iiigAooooAKKKKACiiigAooooAKKKKACiiigApaSigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACii
igAooooAKKKKACiiigAooooAKKKKACiiigAopaSgAooooAKKKKACiiigAooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAClopKACiiigAooo
oAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAC
iiigAooooAKKKKAFpKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKK
KKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoopaAEooooAKKKKACiiloASiiigAooooAKKKKACiiigAopaSgAooooAKKKKACiiigBaSiigAooooAKKKKACiiigAooooAKKKWgBKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAo
oooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiloASiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACii
igAooooAKKKKAFpKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigApaSigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigApaSigAooooAKKKKACiiigAooo
oAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAFpKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooA
KKKKACiiigBaSiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAClpKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKWgBKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAopaSgAooooA
KKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACii
igAooooAKKKKACiiigAooooAKKKKACiiigAooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACilpKACiiigAooooAKKKWgBKKKKACiiigAooooAKKKKACilpKACiiigAooooAKKKKACiiigAooooAKKKKACii
igAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooA
KKKKACiiigAooooAWkoooAKKKKACiiigAooooAKKKKACilpKACiiigAooooAKKWkoAKKKKACiiigApaSigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooA
KKKKACiiigAooooAKKKWgBKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigApaSigAooooAKKKWgBKKKKAFpKKKACiiigAopaSgAooooAKKKKACiiigAooooAKKKKACiiig
AooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACilpKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKWkooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAC
iiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigBaSiigAooooAKKKKACiiigAooooAKKKKACiiigApaSigAooooAKKKKACiiigAoopaAEooooAKKKKACiiigAooooAKKKKACiiigBaSiigAooooAKKKKAC
iiigApaSigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKWkoAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAWkoooAKKKKACiiigAo
paSgAooooAKKKKACiiigD//Z]],
			up = [[
/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYaHSUfGhsjHBYWICwgIyYnKSopGR8tMC0oMCUoKSj/2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgo
KCgoKCgoKCj/wAARCAMAAwADASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW
V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAEC
AxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq
8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDwyiiivpjUKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigApKWigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiig
ApKWigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigBKWiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAC
iiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoopKAFooooAKKKKACikooAWiiigAooooAKK
KKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKWgBKKWigBKKWigBKKXFLigBKKXFGKAEopcUYoASilooASkp1JQAmKKWigBKKWkoAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKSlooAKKKKACiiigAooooAKKKKACiiigAooooAK
KKKACiiigAooooAKKKKACiiigApKWigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACilooAKKXFGKAEpcUuKMUAJijFOxRigBMUYp2KMUANxRinYpcUANxRinYoxQA3FGKdijFADcUmKfikxQA3FGKdikNACUlL
S4oAbSU6kxQAlFFFABRS0UANopaSgAooooAKKKKACiiigAooooAKKKKACiiigAopKWgAooooAKKKKACiiigAooooAKKKKACiiigApKWigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKSgApaKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKW
igAopaKAClopaAEpaKcKAExRinYoxQAmKKdiigYmKMUopQKAExRinYpcUAMxS4p2KMUANxSYp+KTFADMUlSYppFADKKU0lAgpKWkoAKTFLRQAmKKKWgBKSlooAQ02nGm0AFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFAB
SUtFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUlAC0UUUAFFFFABSUtFABRRRQAUUUtABRRS0AFGKUDilxQAmKMU7FLigBtLS4ooASlFFFADhS03NBNAxaSm7qM0CHinCowakWgY4UuKUCnYoAZijFPxRigBmKaakIqNqBBTTSE0CgYl
BFOxRQAzFIRUmKCKBEWKDT8U00ANpaKQ0AFLmm0UABpDTqDQAyilNJQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUlLQAUUUUAFFFFABRSUtABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFJQAUtFFABRRRQAUUUUAFFFFABRRS
0AJRS0uKAExS0UuKAAUoFApRQAYpaUClxQAmKXFFFAxppDSmmmgQZpc0gooACaSg0lACmkzSZooAcDU0ZzUAqeOgCcCloWnAUDExRSkUhNMBGFRMKkLVGxpARkUU40lABS0UUAFNalJppNADSaSg0maBAaSjNJQAUtJS0AFKaQ0maACkpaSgAooooAKKKKACiiigAooo
oAKKKKACiiigAopKWgApKWigAooooAKKKKACiiigAooooAKKKKACiiigApKWigAooooAKKKKACiiigAooooASloooAKKKKACiiigAooooAKKKKACiikoAWiiigBaKBS0AApaBSigAxS0uKMUAIaBS0oFADhRikpc0DENNpWNMJoEBpppSabmgBRTqZmlzQAtIaTNGaAE
ooooAetTIagSploAsrUgqGOpe1MYjGo2aiQ1HnmkAGmmnmmGgQZzRTelOBoGKBQaN1N3UABphpxNNagQwmkNBpKAFopKKAHUUlGaAA0lFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUlAC0UUUAFFFFABRRRQAU
UUUAFFJS0AFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRS0AApwpopwoAWlpKUUAKKUUAU6gYmKMUtFACgU1uKXPFMY0CGk0wmlNNoAM0UlFAC0UUUAFFFFABRRS0AKoqaMVGtSIcGgCwoxTqapzQTQMY9Mp7UwCgBetLtoApc0AROMUzdUkhzUDGgQpem7jSUU
AODUuc0ynDigAIpppxNNoAKKKSgBaKKKACiiigAooooAKKKKACiiigAooooAKKKKACkpaSgBaKKKACiiigAooooAKKKKACiiigAoopKAFooooAKKKKACiikoAWiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKWkpRQA4ClApQKdigBAK
XFKBTsUANAp4FKBT1WgZGVpNtT7aNtAFcimEYqyUqKRaAK7U2pSKay0CGUUUUAFFFFABRRRQAU4Gm0ooAXNPVqjpQaALAagtUO6jdQBPupN1QhqC1AExakzUIanbqAFc1EaVjTTQAUUUUAFLmkooACaKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigApKWigAo
oooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACkpaKACiiigAooooAKKKKACiiigAooooAKKKWgBKeBTRUi0APUU7FItPFAxAKcKMU4CgAAp4FIKcKAFAp2KVelLTAjIqFxVg1GVzSAr7aYy1ORionagCAjmkIp7Gm0C
ExSU402gAooxRQAUvainAUANxRjFSU0igBpooNKBxQACkPWnYpCKAEFPApgFOzigBHptB5NFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFACUtFFACUtFFABRRRQAUUUUAFFJS0AFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFF
FFABRRSUALRRRQAUUUUAFFFFABRRRQAUUUtACUUtFABRRS0AApwpBTgKAHrUi0wCngUDHilFNHWnCgB4pwFCrUgWmA2kp5XmjbQAzFLtqQCl20AVJRVVhzV6VKqsvNICuRzQBU2ygpQIhIpMVNt4ppWgBoAppHNPxilAzQA1FqUJQFxUgoAjZMVEwqw3NQtQBFTximmk
zQBN9KQimB6XdmgAb2plPaozQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABSUtFABRRRQAUUUUAFFFFABRRRQAlLRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRSUtABRRRQAUUUUAFFFJQAtFFFABRRRQAUUUUAFFFFABS0lFAC0UUUA
KKXFIBTgKAACnqKTFOWgB4FOWhRTwM0DACngUi9aeaAFU1KtQr1qdBTAeFzTglOQcU8CgZFsp22pMUoWgCs8eRVV4iD0rSIqN0oAzdlNZavNHULx5pCKZBpQualZMUqLzQBGIs1IIParUUeRVgJxinYCh5NBi4q8Y8UwpQBQaPHUVC6c1emFVn4pAVStMIqZzUTUCGUZ
o6UlAC5pKKKACiiigAooooAKKKKACiiigAooooAKSlooAKKKSgBaKKKACiiigAooooASloooAKKKKACiiigAopKWgAooooAKKKKACiiigAooooAKKKKACiiigAooooAKSlooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAopaKAClFJRQA4U4U0UZoAdmn
KajBpc0AWA1KGqDdxTS1AFxWp+6qavUivQMsA81PG1VVNTxmmBcQ8VIKrKasIc0DHgZqQLxSovFSBaYETLTGWrJWonFAFVhTNtWCuRUMnFICCZQelRxod1TrzT1WgQ+FRjmpsCoOlPVqYxxqF2p7vgVSllOaQBKw71UkNPZt1Qt1pCGGo2qR+KhY5NAhtFFFABSUtFAB
RRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFACUtFFABRRRQAUlLRQAUUUUAFFFFABSUtFABRRRQAUUUUAFJS0UAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAKKWkFLQAhooNJQAopabThQAUUUUAGaQ0uKTFAA
DT1amAU9FoAmVuKlV8VEq08LmgZbhcmrsIzVK3TFaFvxTQItIOKeBSKOKfimUJjNNKVIFp22gCnIuKhePNXZI81GwxQBRKbaeBxT5CM00L3oEIBSHg0pbFRsCaQCO2aqSr3qyVINRSDNAik2R0qJmxViQbetVZTSAYzk0yjvRQIMUUCgmgAooooAKKKKACiiigAooooA
KKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKSlooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKSlooAKKKKACiiigAooooAKKKKACiiigAooooAKUUlLQAtFApaACkpRQaAG0UtGKAEpyikxSigB2KTbTxTgtACIlShKRcCplIo
GMVamRKei5qdFpgIi4FWrcc80xVqeIYoGW06U8CoUaplNMY4CnYoFPFMBu3iq1wmM1cNV5qAM5l5prcCrDDJqGReKQipI+DQsgxTZlNVGYg0hF0yA1Cz81XEhFMaSkBJMc1SkPNTM3FVnOTQISiiigAopKWgAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAC
iiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAopKWgAooooAKSlooAKKKKACiiigAooooAKKKKACiikoAWiiigApRSUooAUUtIKWgBaQ0ZpDQAUUmKcBQAUqijFKooAkUcU8ChRTwKBgq1Iq0qVIOBQAqHFTK1QAjNTR0wJ0
NWI6rqKkVsGmMsD71ShsVAsgpxbPSgZbjbNSgVUibmraGmA7HFRTLkVPmmtyKAM9lxUMnSrsq1VZeaQFGRSe1V3t881psoAqF8dKQjKki21WcYrQuqzpG5pCGbuKiPWnOc02gQUUUUAFFFFABRRSUALRRRQAUUUUAFFFFABRRRQAUlLRQAUUUUAFFFFABRRRQAUUUUAF
JS0UAFFFFABRRSUALSUtFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUlLRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABQKKKAHClpBS9qAENAoNJQA6lFNzSg0APPSlUU0c1KooGSL0pwpqiplTPSgBYhzUrKMVHnbSiTNMAVfmqwgqJMZqwlAC
gnpSkkU7GaULQMapJqdM0iR1aiipgEI5q4gwKiWPBqdKYxpzSqDUoWlAoAqzA1WYVosmaheKgDMlqs/AzV+4i9Kz5/lFJiKF29Zznmrs/Jqo61JJFRQRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAU
UUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAopc02jNAC5pKKKAFFFFAoAeh5qZTUAqaOgCdBU6nAqFCKkJpjGyHNNQ4NB60jA9qQFiM1aQZqlEDWjbj1pgh6LVhYqWMCpwKZRGiYq1Eu
KYo5qdKYC7acq0op1AwpaKKYAajkOBTyeKrTtwaAKtzIADWNcy5JFXLtzk81kzk5JqGSyGV+agdqkJzUTUiSM0lB60UAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFJQAtFFFABRRRQAUUUUAFFGKXbQAlFKRRigBKKXFGK
AEooxS4oASilxRQAlFLSUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFACUtFFABRRRQAUUUUAFFFFABRRRQAUUUUAAqRRUdPQ0APxTl4ppNOU0DJFbmpFbNQginA4oAsomRT9oFRxNxU45pgSRoMZqePioo6sRrnpQMsw1aWoYlwBU9UMM81JGagJ5qaIUATrTqat
PpjCkJxS0EZoAhZqrT9KtMtU7jvSEZF42CazJ5MitG9HJrLlHPNSySHdSGnY5pStIRXPWilcc0lABRRRQAUUUUAFFFFABRRRQAUUUUAFJS0UAFFFFABRRRQAUUUUAFFFFABSUtFABRRRQAUUUuKAEpdtKBTgKAI+lFPYUygAoFFOUZoAVRUoXikRamC8UAQlKYVqwRUb
CgCILmlK08UGgCIClIp2KKAG0hpTTaAENFBooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKUCgBKUHFKRTaAHDk04UwdaeKAHLUgNRCpF96ALEZxVmNs1UHTip4FOaBluOrtuuKqwocitKBRVIaJU6U40EU05pjEI5qxEa
iA4p8ZoAsilFIvSlpjFpKWkPSgCKQ1SuTwaszZqlc52mkxGXcnOazphV24zzVFzUMkrng0pfikkqEmgQrHJpKKKACiiigAooooAKKKKACiiigAooooAKKSloAKKKKACiiigAooooAKKKKACiiigApyrmmirMYFAEflmneXVgCnFOKAKhWgHHFWGXioWWgY081EVqYClC
ZNAiAKTViNcCpFiFTJHQBEq0/bUwQCmuB2oGRFajK1YVSacU4oAqBKRlqztqJxQBFimstPNBxQBARSU96ZQIQ0lKaSgAooooAKKKKACiiigAooooAKKKKACiiigAooooASloooAKKKKACiiigBKWiigAooooABThTaeozQAhptSkUm2gBqrmpAlKi4qXFADQnFG3mplF
SxxbqBiQR5q9BHikgh6VejjxTQxYo6tJxTEXFSCmMkHIpMYoU0uM0wDtQg5pwHFKi80ATJ0p1IvSnUxhSHpS0UAQSrVOdMir0g4qlcEikIyLpduay5l5rXuuc1kz9TUsllVxUZFOkPNMpCCiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKSlooAKKKKACnKM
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
xgVeim4rLjGDzVuOmNGkr5FI7VDE3FKTTKGuahZ+ae5qBzQIeGzRuqNTQWpAONNNN3UE0ABprHigmo3NAiOQ1VkPNTyGqz9aQDDTDT80xqBDaKKKACiiigAoopKAFopKWgAooooAKKKKACkpaKACiiigApKKWgAooooAKKKKACiiigApaSigB1LTRS0ALS0lKKAHCnAU
0U9aBjqSl7UlACilpBThQAnWnqMUmOKVaAJohzVgDioI+tTg0wGsKgk4qdjTSuaAIoxmp1UYpoXaKehzQBGV+apoxTwgNLtxQA5UyKUoMU3OKdmgZGRg1KvSkozQAjDNQTcrUrHmo5ORQBlTrzUBWr8seTVdkpElfFGKm2UFRigCCilcc0lABRRRQAUUUUAFFFJQAtFF
FABRRSUALRRRQAUUUUAFFFFABSUtFACipFWox1qdCKAJo0BFTouKrCTBqeN/WgZZRAeamXiqwlAp/mjFMC6h4pGaoEk4pS2aBjmaoSeaUnimZ5oAcTimO3FKxFMY5FAhgfmnhqiNGaAJSajc0m6msaAGMagepWqJqQEZphp7Uw0CEooooASloooAKKKKACiiigAooooA
KKKKACiiigAooooAKKKKACiiigAooooAKKKKACikpaAFoFJS0AOpRTaUUAPFOFMFOBoAeKMUgNOFAxQKcBikFOoEFKBQKcKBj04qUNxUIpc0wJc804VEpqVKAHYzQqYp606gYq0ppBTloATbmnbaWnCmA3bTWXFT9qhkNAERGaYRTtwppNICFxUDpmrmM1GynNAinsxU
TVbkGBVOTrSAicUypgR3qNsZ4oENooooAKKKKACiiigAooooAKKSloASloooAKKKKACiiigAooooAUU8GoxTgaAJBUitioc0A0AWPMpVlqsWoDUAX1mxUgm4rODmnqxoGX/MzSg1UjbmrKkYpgKWzTSaRjTRQA4000ppCRQA2mk0MaYTSARjUbGnMaibrQIQ02nGkoAb
RS0lABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUlAC0UUUAFFFFABRRRQAUlLRQAUUUUAKKUUlLQA4UoNNpRQA8Gng1FmnA0ASA08GogacDQBKDTs1CGpwagZIDS5qPNKDQBIDzUqtUAp6mmBZVqeDVcNinB6ALANOBqAPS76BljdShqrh6cHoAnZqhkajcDU
choAiYnNKrZNMPWnDFAidOlIetIppHYAUDIpxkVny9atzSAiqUhBNIREabTmptAgooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoFFFADwKDSA0GgApKKWgABqRaip4NAE8ZqdWqqhqdTQMeTQDTCaUGgBxNMY041E1ACFqaTQxpmaBCmmmgmmk0ABp
DRRQAlFFFACUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFLSUUAOzS02igB4NLmmZpQaAJAaXNR5pQaAH5pwNRg07NAx9OFRg04GgCTNODVFmgtQBKWpVaoN1ODUAWQ9O3VVD08OKAJi9IZahZ6iZjQBcWbFKX3VRD1Is
lAFkmm7+ahaTio/M5oAvK/FRzScVAsgx1qN5OaAFY5qB6UtTWbNAhhooooAKKKKACiikoAWiiigAooooAKKKKACiiigAooooAKKKKACiiigAoopQKAFAoNKKQ0ANpaDSUALinAUimlzQA9OtTA8VCpp4NADjT1NR5pwPFAx5NRsaXNMJoAa1RmntTDQIM0lFFACUUUUA
FJS0lABRRRQAUUUUAJS0UUAFFFJQAtFFFABRRRQAUUUUAFFJS0AFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFLSUUALS0lFAC0uabS0ALmnA0ylFAEmaUGmA0uaBjyaYTQTTCaBDt1KHqLNGaAJd3NO31DmlzQBMGpCai3UbqAHFqTfTCaSgB5ekLU2igBdxo3GkooAM0
UUUAFFFFABRRRQAUUUUAFFFFABRRRQAUlLRQAUUUUAFFFFABRRRQAU5VzSKOanReKAIitJipmUYpmKAG0uKXFAoAaRTae1MNABSim0uaAH5pQaZSigCUGnA1GKXNAx+aYTRmkzQIWkNJmgmgBDTDTiaQ0AJRRSUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRR
RQAlLRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFAC0UlFAC0uabS0AOBpc0ylzQApNNNBNJQAUUUUAFGaKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooActToeKgWpFNAD2pnSg0maBik03NBpD
QIQmmmlNJQAUCilFACilpBS0AKDS5ppooAXNFJmigAoJpKKAA0lJRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFJQAtFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUlAC0UUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUA
FFFFABRSUtABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFGKKUUAOUVIBUYp26gBxph5oJzRQAuOKYafSEUAMopwFBFADKUUYpcUAFFFFACiikzSUALRmkpKAFopKKACiiigBKWiigAooooAKKKKAEpaKKACiiigAooooAKKKKACiiigAooooAKKKKACiii
gAooooAKKKKACiiigBKWiigAopKWgAooooAKKKSgBaKKKAEpaKKACiiigAooooAKKKKACkpaKACiiigAoopKAFooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKWigAApaSloAKCaKSgBRThTRS0AOFFNzSg0ALiijNNoAU02lNJQAUUGkoADS
UUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAJS0UUAFFFFABRRRQAUUUUAFFFFABRRRQAUlLRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUlLRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFF
FFABRRRQAUUlLQAtFJRQAopabRQAtJRRQAtLTaWgBaM02loAXNJmkooAXNFJRQAtJRRQAUUUUAFJS0UAFFFFABRRRQAUUUUAFFFJQAtFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUlLRQAU
UUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUlAC0UUUAFFFJQAtFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABSUtFABRRRQAUUlFAC0UUUAFFFFABRRRQAUUUUAFFFFABRRRQAU
UUUAJS0UUAFFFFACUtFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUlLRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUlAC0UUUAFFFFABRRRQAU
UUUAFFFFABRSUtABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFJQAtFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUlLRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAlLRRQAUUUUAFFFFABRRRQAUUUUAJS0UUAFFFFAB
RRRQAUUUUAFFFJQAtFFFABRRRQAUUUUAFFFJQAtFFFABRRRQAUUUUAFFFJQAtFFFABRRRQAUUUUAJS0UUAFJS0UAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRSUALRRRQ
AUUUUAFFFFABRRRQAUUUUAFJS0UAFFFFABRSUtABRRRQAUUUUAFFFFABRRRQAUUlLQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRSUALRRRQAUUUUAFFFFABRRRQAUUUUAFFFJQAtFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFJS0AFFFFABRRRQAlLR
RQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUlLRQAUUUUAFFFFABRSUtABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABSUtFABRRRQAUUUUAJS0UUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFJQAtF
FFABRRRQAUUUUAFFFFABRRRQAUUUlAC0UUUAFFFFAH//2Q==]],
			dn = [[
/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBQYFBAYGBQYHBwYIChAKCgkJChQODwwQFxQYGBcUFhYaHSUfGhsjHBYWICwgIyYnKSopGR8tMC0oMCUoKSj/2wBDAQcHBwoIChMKChMoGhYaKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgo
KCgoKCgoKCj/wAARCAMAAwADASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW
V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAEC
AxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq
8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDx6iiivdNQooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigBaSiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoooo
AKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKWkoAKKKKACiiigAooooAKKKKACiiigAooooAK
KKKACiiigAooooAKWkooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAFpKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoo
ooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoooo
AKKKKACiiloASiiigAooooAKKKKACiiigApaSigAooooAKKKKACiiigBaSiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKWkoAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoooo
AKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigBaSiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAW
koooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKWkooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoo
ooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAopaSgAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoooo
AKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigBaSiigAooooAKKKWgBKKKKACiiigAooooAKKKKACiiigA
ooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKWkoAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoo
ooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAClpKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoooo
AKWkooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAK
KKKACiiigAooooAKKKKACiiigAoopaAEooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAopaSgAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAClpKKACiiigAooooAWkoooAKKKKAClpKKACiiigA
ooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAClpKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigApaSigAooooAKKKKACiiigAooooAKKKKACi
iigAooooAKKKKACiiigAooooAKKKKAFpKKKACiiigAooooAKKKKACiiigAooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAFpKKKACiiigAooooAKKKKACiiigAoo
ooAKKWkoAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKWgBKKKKACiiigAooooAKKKKACiiigAooooAKKKKAClpKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKK
KACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKWkooAKKKKACiiigAoopaAEooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACilpKACiiigAooooAKKKKACiiigAooooAKKKKACiii
gAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKWgBKKKKACiiigAooooAKKKKACiiigAooooAKKWkoAKKKKACiiigAooooAKKKKAFpKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoopaAEooooAKKKKACiii
gApaSigBaSiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKWgBKKKKACiiigAooooAKKKWgBKKKKACiiigAooooAKKKKACiiigApaSigAooooAKKKKAClpKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoo
ooAKKKKAFpKKKACiiigAooooAKKKKACilpKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiii
gAooooAKKKKACiiigAooooAKKKKACiiigBaSiigAooooAKKKKACiiigApaSloASiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoooo
AKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAK
KKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKWkooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKK
KACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigApaSigAooooAKKKKACiiigAoopaAEooooAKKKKACiiigAooooAKKKKACiiloASiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiii
gAooooAKKKKACiiigAooooAKKKKACiiigApaSigAooooAKKKKACiiigApaSigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKWkooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoooo
AKKKKACiiigAooooAKKKKACiiigApaSigAooooAKKKKACiiigAooooAKKKKAFpKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigA
oopaAEooooAKKKKACiiloASiiigAooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAClpKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKWkooAKKKKACiiigAooooAKKKKA
CiiigAooooAKKKKACiiigAooooAKKKWgBKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKWgBKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAK
KKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAClpKKACiiigAooooAKKKKACiiigAooooAKKKKAClpKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoopaAEooooAKKKKACilpKACiiigAooooAKKKKACiiigAoopaAE
ooooAKKKKAFpKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKWkooAKKWkoAKKKWgBKKKKACilpKACiiigAooooAKKKKAClpKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoopaAEooooAKKKKACiiigAooooAKKKKAFpKW
koAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKA
ClpKKACiiigAooooAKWkooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAK
KKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiii
gAooooAKKKKACiiigApaSigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigA
ooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKWgBKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoo
ooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigApaSigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoooo
AKKKKACiiigAooooAKKKKACiiloASiiigAooooAKKKKACiiigAooooAKKKKACiiigApaSigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoopaAEooooAKKKKACiiigAooooAKKKKACiiigAooooAKWkoo
AKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiloASiiigApaSigAooooAKKKKACiiigAoopaAEooooAKKKKACiiigAooooAKKKKA
CiiigAooooAKKKWgBKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACilpKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoopaAEooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigA
ooooAKKKKACiiigBaSiigAooooAKWkooAKKWkoAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigA
ooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiloASiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKWkoAKKKKACi
iigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAClpKKACiiigAooooAKKKKACiiloASiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoo
ooAKKKKACiiigAopaSgAoopaAEooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAFpKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKWkooAKKKKACiiigBaSiigAooooAKKKKACiiigAooooAK
KKKACiiigAooooAKKKKACiiigAoopaAEooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAFpKKKACiiigAoopaAEooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKWkoAK
KKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAFpKKKACiiigAopaSgAooooAKKKKAClpKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAK
KKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAopaSgAooooAKKKKACiiigAooooAKKKKAClpKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoo
ooAKKKKACiiigAooooAKKKKACiiigAooooAKKKWgBKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoooo
AKKKKACiiigAooooAKKKKACiiigAooooAKKKKACilpKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKWkooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigA
ooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKWgBKKKKACiiigAooooAKKKKACiiigAoo
ooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAClpKKACiiigAooooAKKKKACilpKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAWkoooAKKK
KACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKWkooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigBaSiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAopaS
gAooooAKKKKACiiigApaSigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoopaAEooooAKKKKACiiigAooooAWkoooAKWkooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKWgBKKK
KACiiigAooooAKKKKAFpKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigBaSiigAooooAKKKKACiiigAooooAKKKKAFpKKKACiiigAooooAKKKKAClpKKACiiigAooooAKKK
KACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKA
CiiigBaSiigAooooAKKKKACiiigAooooAWkoooAKKKKAFpKKKACiiigApaSigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAopaSgAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoooo
AKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKWkoAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAK
KKKACiiigAooooAKKKKACiiloAKSiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKWkoAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoo
ooAKKKKACiiigAooooAKKKKACiiloASiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKWgBKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKWkoAKKKKACiiigAooooAKKK
KACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAWkoooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKA
CiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigApaSigAooooAKKKKACiiigAooooAKKKKACiiigAoopaAEooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAopaSgAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigA
ooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAopaSgAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACilpKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKAFp
KKKACiiigAooooAKKWkoAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKWkoAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAoo
ooAKKKKACiiigAooooAKKKKACiiigD//2Q==]],
		}

		local function decode(teks)
			local abjad = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
			local nilai = {}
			for i = 1, 64 do
				nilai[string.byte(abjad, i)] = i - 1
			end
			local hasil, n, bit = {}, 0, 0
			for i = 1, #teks do
				local v = nilai[string.byte(teks, i)]
				if v then
					n = n * 64 + v
					bit = bit + 6
					if bit >= 8 then
						bit = bit - 8
						local pembagi = 2 ^ bit
						table.insert(hasil, string.char(math.floor(n / pembagi)))
						n = n % pembagi
					end
				end
			end
			return table.concat(hasil)
		end

		local langit = nil
		local function siapkanLangit()
			if langit then
				return langit
			end
			local buka = getcustomasset or getsynasset
			if not (buka and writefile) then
				return nil
			end
			local ok, hasil = pcall(function()
				local t = { CelestialBodiesShown = false, StarCount = 0 }
				for sisi, data in pairs(GAMBAR) do
					local berkas = "doyproject_langit_ungu_" .. sisi .. ".jpg"
					writefile(berkas, decode(data))
					t["Skybox" .. string.upper(string.sub(sisi, 1, 1)) .. string.sub(sisi, 2)] = buka(berkas)
				end
				return t
			end)
			if ok then
				langit = hasil
			end
			return langit
		end

		-- Awan 3D bawaan disembunyikan agar latar terlihat.
		-- Jika executor tidak bisa memuat gambar, awan bawaan diwarnai ungu sebagai cadangan.
		local balikAwan = {}
		local function pulihAwan()
			for _, f in ipairs(balikAwan) do
				pcall(f)
			end
			balikAwan = {}
		end
		local function aturAwan(adaLangit)
			local Terrain = workspace:FindFirstChildOfClass("Terrain")
			local awan = Terrain and Terrain:FindFirstChildOfClass("Clouds")
			if not awan then
				return
			end
			local ubahan = adaLangit and { Enabled = false }
				or { Enabled = true, Cover = 0.75, Density = 0.4, Color = rgb(195, 160, 245) }
			for prop, nilai in pairs(ubahan) do
				pcall(function()
					local lama = awan[prop]
					awan[prop] = nilai
					table.insert(balikAwan, function()
						awan[prop] = lama
					end)
				end)
			end
		end

		local sebelumnya = nil
		local presetSebelumAwan = terapkanPreset
		terapkanPreset = function(kunci)
			pulihAwan()
			-- buang Sky ungu agar tidak terbawa ke preset lain
			if sebelumnya == "awanungu" then
				pulihSky()
			end
			sebelumnya = kunci
			if kunci == "awanungu" then
				PRESET.awanungu.sky = siapkanLangit()
			end
			presetSebelumAwan(kunci)
			if kunci == "awanungu" then
				aturAwan(PRESET.awanungu.sky ~= nil)
				if not PRESET.awanungu.sky and lblAktif then
					lblAktif.Text = "Awan Ungu: executor tidak bisa memuat gambar langit"
				end
			end
		end

		local bersihSebelumAwan = cleanupVisualEffects
		cleanupVisualEffects = function()
			pulihAwan()
			bersihSebelumAwan()
		end

		local b = UI.tombol(barisPreset, "☁ Awan Ungu", rgb(130, 85, 200), 0, 34)
		b.LayoutOrder = 12
		b.TextSize = 12
		b.MouseButton1Click:Connect(function()
			anchor = nil
			terapkanPreset("awanungu")
		end)
	end
end)()

----------------------------------------------------------------
-- HALAMAN: WHITELIST (hanya dibuat untuk owner)
----------------------------------------------------------------
if WL.owner then
	(function()
		local hal = HAL.whitelist
		local form = UI.seksi(hal, "Tambah pengguna")
		local box = UI.barisInput(form, "Username", "", "username")
		local status = UI.catatan(form, "Pemilik: " .. WL.OWNER)
		local kartu = UI.seksi(hal, "Daftar whitelist")
		local baris = {}

		local function urut()
			local t = {}
			for nama in pairs(WL.daftar) do
				table.insert(t, nama)
			end
			table.sort(t)
			return t
		end

		local function simpan()
			local ok = writefile and pcall(writefile, WL.FILE, table.concat(urut(), "\n"))
			if not ok then
				status.Text = "Executor tidak bisa menyimpan file. Gunakan Salin daftar."
			end
		end

		local sibuk = false
		local segarkan

		local function ubah(nama, tambah)
			if sibuk then
				status.Text = "Tunggu, masih menyimpan..."
				return
			end
			sibuk = true
			status.Text = "Menyimpan ke GitHub..."
			local ok, pesan = WL.sinkron(nama, tambah)
			sibuk = false
			local aksi = nama .. (tambah and " ditambahkan" or " dihapus")
			if ok then
				status.Text = aksi .. " dan tersimpan di GitHub."
			else
				-- tetap tampil di perangkat ini, tetapi belum berlaku bagi orang lain
				WL.daftar[nama] = tambah or nil
				status.Text = aksi .. " di perangkat ini saja. GitHub gagal: " .. tostring(pesan)
			end
			simpan()
			segarkan()
		end

		local function tombol(induk, teks, warna, onKlik)
			local b = UI.tombol(induk, teks, warna, 80, 34)
			b.Size = UDim2.new(1, 0, 0, 34)
			UI.tambah(induk, b)
			b.MouseButton1Click:Connect(onKlik)
			return b
		end

		local UserService = svc("UserService")
		local profil = {} -- cache: username -> { id, display }

		local function cariProfil(nama)
			if profil[nama] then
				return profil[nama]
			end
			local hasil = nil
			for _, p in ipairs(Players:GetPlayers()) do
				if string.lower(p.Name) == nama then
					hasil = { id = p.UserId, display = p.DisplayName }
				end
			end
			if not hasil then
				local ok, id = pcall(function()
					return Players:GetUserIdFromNameAsync(nama)
				end)
				if not ok then
					return nil
				end
				hasil = { id = id }
				local ada, info = pcall(function()
					return UserService:GetUserInfosByUserIdsAsync({ id })
				end)
				if ada and info and info[1] then
					hasil.display = info[1].DisplayName
				end
			end
			profil[nama] = hasil
			return hasil
		end

		local infoStatus = {} -- username -> { label, baris }
		local presensi = {} -- userId -> data dari Roblox
		local ringkasan = UI.label(kartu, "Memeriksa status...", 12, C.redup, Enum.Font.BuilderSansBold)
		ringkasan.Size = UDim2.new(1, 0, 0, 18)
		UI.tambah(kartu, ringkasan)
		ringkasan.LayoutOrder = 999

		-- Menampilkan status di tiap baris; yang online diurutkan di atas
		local function tampilStatus()
			local online, offline, belum = 0, 0, 0
			for i, nama in ipairs(urut()) do
				local e = infoStatus[nama]
				if e then
					local data = profil[nama]
					local diSini = nil
					for _, p in ipairs(Players:GetPlayers()) do
						if string.lower(p.Name) == nama then
							diSini = p
						end
					end
					local pr = data and presensi[data.id]
					local teks, warna, kelompok = "Status tidak diketahui", C.redup, 3000
					if diSini then
						teks, warna, kelompok = "Online • " .. namaMap() .. " (server ini)", Color3.fromRGB(74, 222, 155), 1000
						online += 1
					elseif pr and pr.userPresenceType == 0 then
						teks, kelompok = "Offline", 2000
						offline += 1
					elseif pr then
						local jenis = pr.userPresenceType
						if jenis == 2 then
							local game_ = pr.lastLocation
							if not game_ or game_ == "" then
								game_ = "nama game disembunyikan"
							end
							teks = "Online • " .. game_
						elseif jenis == 3 then
							teks = "Online • Roblox Studio"
						else
							teks = "Online • tidak sedang bermain"
						end
						warna, kelompok = Color3.fromRGB(74, 222, 155), 1000
						online += 1
					else
						belum += 1
					end
					e.label.Text = teks
					e.label.TextColor3 = warna
					e.baris.LayoutOrder = kelompok + i
				end
			end
			ringkasan.Text = "Online: " .. online .. "   •   Offline: " .. offline
				.. (belum > 0 and ("   •   Belum diketahui: " .. belum) or "")
		end

		local sedangCek = false
		local function cekPresensi()
			local req = (syn and syn.request) or request or http_request or (http and http.request)
			if sedangCek or not req then
				tampilStatus()
				return
			end
			sedangCek = true
			pcall(function()
				local ids = {}
				for _, nama in ipairs(urut()) do
					local data = cariProfil(nama)
					if data then
						table.insert(ids, data.id)
					end
				end
				if #ids == 0 then
					return
				end
				for _, host in ipairs({ "https://presence.roblox.com", "https://presence.roproxy.com" }) do
					local ok, res = pcall(req, {
						Url = host .. "/v1/presence/users",
						Method = "POST",
						Headers = { ["Content-Type"] = "application/json" },
						Body = HttpService:JSONEncode({ userIds = ids }),
					})
					if ok and type(res) == "table" and res.StatusCode == 200 then
						local sah, isiData = pcall(function()
							return HttpService:JSONDecode(res.Body)
						end)
						if sah and isiData.userPresences then
							for _, pr in ipairs(isiData.userPresences) do
								presensi[pr.userId] = pr
							end
							break
						end
					end
				end
			end)
			sedangCek = false
			tampilStatus()
		end

		local function buatBaris(nama)
			local b = Instance.new("Frame")
			b.Size = UDim2.new(1, 0, 0, 68)
			b.BackgroundColor3 = C.kartuItem
			b.BorderSizePixel = 0
			Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
			UI.tambah(kartu, b)

			local foto = Instance.new("ImageLabel")
			foto.Size = UDim2.fromOffset(40, 40)
			foto.Position = UDim2.new(0, 6, 0, 14)
			foto.BackgroundColor3 = C.input
			foto.BorderSizePixel = 0
			foto.Parent = b
			Instance.new("UICorner", foto).CornerRadius = UDim.new(1, 0)

			local display = UI.label(b, nama, 14, C.teks, Enum.Font.BuilderSansBold)
			display.Position = UDim2.new(0, 56, 0, 7)
			display.Size = UDim2.new(1, -140, 0, 18)
			display.TextTruncate = Enum.TextTruncate.AtEnd

			local usn = UI.label(b, "@" .. nama, 12, C.redup)
			usn.Position = UDim2.new(0, 56, 0, 26)
			usn.Size = UDim2.new(1, -140, 0, 16)
			usn.TextTruncate = Enum.TextTruncate.AtEnd

			local hapus = UI.tombol(b, "Hapus", C.merah, 72, 32)
			hapus.Position = UDim2.new(1, -78, 0, 18)
			hapus.MouseButton1Click:Connect(function()
				ubah(nama, false)
			end)

			local status_ = UI.label(b, "Memeriksa...", 11, C.redup)
			status_.Position = UDim2.new(0, 56, 0, 45)
			status_.Size = UDim2.new(1, -140, 0, 16)
			status_.TextTruncate = Enum.TextTruncate.AtEnd
			infoStatus[nama] = { label = status_, baris = b }

			-- Profil dimuat di belakang layar agar menu tidak macet
			task.spawn(function()
				local data = cariProfil(nama)
				if not b.Parent then
					return
				end
				if data then
					foto.Image = "rbxthumb://type=AvatarHeadShot&id=" .. data.id .. "&w=150&h=150"
					display.Text = data.display or nama
				else
					display.Text = nama .. " (profil tidak ditemukan)"
				end
			end)
			return b
		end

		function segarkan()
			for _, b in ipairs(baris) do
				b:Destroy()
			end
			table.clear(baris)
			table.clear(infoStatus)
			for _, nama in ipairs(urut()) do
				table.insert(baris, buatBaris(nama))
			end
			task.spawn(cekPresensi)
		end

		tombol(form, "Tambahkan", C.aksen, function()
			local nama = string.lower((string.gsub(box.Text, "[%s@]", "")))
			if #nama < 3 or #nama > 20 or not string.match(nama, "^[%w_]+$") then
				status.Text = "Username tidak valid."
				return
			end
			box.Text = ""
			ubah(nama, true)
		end)

		tombol(form, "Salin daftar", C.input, function()
			local salin = setclipboard or toclipboard
			if salin then
				salin(table.concat(urut(), "\n"))
				status.Text = "Daftar disalin. Tempel ke file whitelist online."
			else
				status.Text = "Executor tidak mendukung clipboard."
			end
		end)

		local boxToken = UI.barisInput(form, "Token GitHub", "", "tempel sekali")
		tombol(form, "Simpan token", C.input, function()
			local token = (string.gsub(boxToken.Text, "%s", ""))
			boxToken.Text = ""
			if token == "" then
				status.Text = "Token kosong."
				return
			end
			WL.token = token
			local ok, pesan = WL.sinkron()
			if not ok then
				status.Text = "Token gagal dipakai: " .. tostring(pesan)
				return
			end
			local tersimpan = writefile and pcall(writefile, WL.FILE_TOKEN, token)
			status.Text = tersimpan and "Token tersimpan. GitHub terhubung."
				or "GitHub terhubung, tetapi token tidak bisa disimpan."
			segarkan()
		end)

		-- Perbarui status tiap 30 detik selama halaman ini dibuka
		task.spawn(function()
			while hal.Parent do
				task.wait(30)
				if hal.Parent and hal.Visible then
					pcall(cekPresensi)
				end
			end
		end)
		hal:GetPropertyChangedSignal("Visible"):Connect(function()
			if hal.Visible then
				task.spawn(cekPresensi)
			end
		end)

		segarkan()
		if WL.token then
			task.spawn(function()
				if WL.sinkron() then
					segarkan()
				end
			end)
		end
	end)()
end

----------------------------------------------------------------
-- HALAMAN: CHECK DATA
----------------------------------------------------------------
HAL.cek = halamanGulir()
do
	local hal = HAL.cek
	local nomor = 0 -- hasil pencarian lama diabaikan

	local form = UI.seksi(hal, "Cari pemain")
	local box = UI.barisInput(form, "Username", "", "nama akun")
	box.Size = UDim2.new(0.5, 0, 0, 30)
	box.Position = UDim2.new(0.5, 0, 0.5, -15)
	local tbCek = UI.tombol(form, "Cek data", C.aksen, 120, 32)
	UI.tambah(form, tbCek)
	local pilih = UI.tombol(form, "Pilih pemain di server ▸", C.input, 200, 32)
	UI.tambah(form, pilih)
	local status = UI.catatan(form, "Ketik username, atau pilih pemain di server.")

	local data = UI.seksi(hal, "Data pemain")
	local foto = Instance.new("ImageLabel")
	foto.Size = UDim2.fromOffset(100, 100)
	foto.BackgroundColor3 = C.input
	foto.BorderSizePixel = 0
	Instance.new("UICorner", foto).CornerRadius = UDim.new(0, 10)
	UI.tambah(data, foto)
	local rincian = UI.catatan(data, "-")

	local simpan = UI.seksi(hal, "Avatar tersimpan")
	local ket = UI.catatan(simpan, "-")
	local kisi = Instance.new("Frame")
	kisi.Size = UDim2.new(1, 0, 0, 0)
	kisi.AutomaticSize = Enum.AutomaticSize.Y
	kisi.BackgroundTransparency = 1
	local tata = Instance.new("UIGridLayout")
	tata.CellSize = UDim2.fromOffset(90, 112)
	tata.CellPadding = UDim2.fromOffset(6, 6)
	tata.Parent = kisi
	UI.tambah(simpan, kisi)

	local function ambilJson(domain, path)
		for _, akhiran in ipairs({ ".roblox.com", ".roproxy.com" }) do
			local body = httpGet("https://" .. domain .. akhiran .. path)
			if body then
				local ok, hasil = pcall(function()
					return HttpService:JSONDecode(body)
				end)
				if ok and type(hasil) == "table" then
					return hasil
				end
			end
		end
		return nil
	end

	local function kosongkan()
		for _, c in ipairs(kisi:GetChildren()) do
			if c:IsA("Frame") then
				c:Destroy()
			end
		end
	end

	local function cek(nama)
		nomor += 1
		local ini = nomor
		kosongkan()
		foto.Image = ""
		rincian.Text = "-"
		ket.Text = "-"
		status.Text = "Memeriksa..."

		local ok, id = pcall(function()
			return Players:GetUserIdFromNameAsync(nama)
		end)
		if ini ~= nomor then
			return
		end
		if not ok then
			status.Text = "Username tidak ditemukan."
			return
		end

		foto.Image = "rbxthumb://type=Avatar&id=" .. id .. "&w=150&h=150"
		local profil = ambilJson("users", "/v1/users/" .. id) or {}
		if ini ~= nomor then
			return
		end

		local baris = {
			"Display: " .. tostring(profil.displayName or "-"),
			"Username: @" .. tostring(profil.name or nama),
			"User ID: " .. id,
			"Akun dibuat: " .. (profil.created and string.sub(profil.created, 1, 10) or "-"),
		}
		local p = Players:GetPlayerByUserId(id)
		if p then
			table.insert(baris, "Umur akun: " .. p.AccountAge .. " hari")
			table.insert(baris, "Premium: " .. (p.MembershipType == Enum.MembershipType.Premium and "Ya" or "Tidak"))
			table.insert(baris, "Tim: " .. (p.Team and p.Team.Name or "-"))
		else
			table.insert(baris, "Tidak ada di server ini")
		end
		rincian.Text = table.concat(baris, "\n")
		status.Text = "Selesai."

		ket.Text = "Memeriksa inventory..."
		local izin = ambilJson("inventory", "/v1/users/" .. id .. "/can-view-inventory")
		if ini ~= nomor then
			return
		end
		if not izin or izin.canView == nil then
			ket.Text = "Status inventory tidak bisa dipastikan, avatar tidak ditampilkan."
			return
		end
		if not izin.canView then
			ket.Text = "Inventory pemain ini disembunyikan."
			return
		end

		local hasil = ambilJson("avatar", "/v2/avatar/users/" .. id .. "/outfits?page=1&itemsPerPage=50&isEditable=true")
		if ini ~= nomor then
			return
		end
		if not hasil or not hasil.data then
			ket.Text = "Gagal memuat avatar tersimpan."
			return
		end
		ket.Text = #hasil.data == 0 and "Tidak ada avatar tersimpan."
			or ("Menampilkan " .. #hasil.data .. " avatar.")
		for _, o in ipairs(hasil.data) do
			local kartu = Instance.new("Frame")
			kartu.BackgroundColor3 = C.kartuItem
			kartu.BorderSizePixel = 0
			Instance.new("UICorner", kartu).CornerRadius = UDim.new(0, 10)
			local img = Instance.new("ImageLabel")
			img.Size = UDim2.new(1, -8, 0, 82)
			img.Position = UDim2.fromOffset(4, 4)
			img.BackgroundTransparency = 1
			img.Image = "rbxthumb://type=Outfit&id=" .. o.id .. "&w=150&h=150"
			img.Parent = kartu
			local lbl = UI.label(kartu, tostring(o.name), 11, C.teks)
			lbl.Position = UDim2.fromOffset(4, 90)
			lbl.Size = UDim2.new(1, -8, 0, 18)
			lbl.TextTruncate = Enum.TextTruncate.AtEnd
			kartu.Parent = kisi
		end
	end

	tbCek.MouseButton1Click:Connect(function()
		local nama = (string.gsub(box.Text, "[%s@]", ""))
		if nama == "" then
			status.Text = "Isi username dulu."
			return
		end
		task.spawn(cek, nama)
	end)

	-- tiap klik pindah ke pemain berikutnya di server
	local urutan = 0
	pilih.MouseButton1Click:Connect(function()
		local daftar = Players:GetPlayers()
		urutan = urutan % #daftar + 1
		box.Text = daftar[urutan].Name
		task.spawn(cek, box.Text)
	end)
end

----------------------------------------------------------------
-- NAVIGASI & JENDELA
----------------------------------------------------------------
-- TAB PLAYERS: menu ke bawah seperti Movement
HAL.players = halamanBebas()
do
	UI.sub, UI.subHal = nil, {} -- sub = nil berarti daftar menu
	local namaMenu = {}

	local menu = Instance.new("ScrollingFrame")
	menu.Size = UDim2.new(1, 0, 1, 0)
	menu.BackgroundTransparency = 1
	menu.BorderSizePixel = 0
	menu.ScrollBarThickness = 4
	menu.ScrollBarImageColor3 = C.aksen
	menu.CanvasSize = UDim2.new(0, 0, 0, 0)
	menu.AutomaticCanvasSize = Enum.AutomaticSize.Y
	menu.Parent = HAL.players
	local susun = Instance.new("UIListLayout")
	susun.Padding = UDim.new(0, 8)
	susun.SortOrder = Enum.SortOrder.LayoutOrder
	susun.Parent = menu

	local judul = UI.label(HAL.players, "", 14, C.teks, Enum.Font.BuilderSansBold)
	judul.Position = UDim2.new(0, 102, 0, 0)
	judul.Size = UDim2.new(1, -102, 0, 32)
	local kembali = UI.tombol(HAL.players, "‹ Kembali", C.input, 92, 32)
	kembali.TextSize = 13

	local isi = Instance.new("Frame")
	isi.Position = UDim2.fromOffset(0, 40)
	isi.Size = UDim2.new(1, 0, 1, -40)
	isi.BackgroundTransparency = 1
	isi.ClipsDescendants = true
	isi.Parent = HAL.players

	function UI.tampilSub(diPlayers)
		for k, h in pairs(UI.subHal) do
			h.Position = UDim2.new(0, 0, 0, 0)
			h.Visible = diPlayers and k == UI.sub
		end
		menu.Visible = UI.sub == nil
		isi.Visible = UI.sub ~= nil
		kembali.Visible = UI.sub ~= nil
		judul.Visible = UI.sub ~= nil
		judul.Text = namaMenu[UI.sub] or ""
	end
	kembali.MouseButton1Click:Connect(function()
		UI.sub = nil
		UI.tampilSub(true)
	end)

	for i, info in ipairs({
		{ "avatar", "Copy Avatar", "Tiru avatar pemain lain" },
		{ "emote", "Emote", "Cari dan coba emote" },
		{ "animasi", "Animasi", "Terapkan paket animasi karakter" },
		{ "hide", "Hide Avatar", "Sembunyikan avatar pemain lain" },
		{ "cek", "Check Data", "Data pemain dan avatar tersimpan" },
	}) do
		local kunci = info[1]
		namaMenu[kunci] = info[2]
		UI.subHal[kunci] = HAL[kunci]
		HAL[kunci].Parent = isi

		local b = UI.tombol(menu, "", C.kartuItem, 0, 54)
		b.Size = UDim2.new(1, -6, 0, 54)
		b.LayoutOrder = i

		local t = UI.label(b, info[2], 14, C.teks, Enum.Font.BuilderSansBold)
		t.Position = UDim2.new(0, 14, 0, 9)
		t.Size = UDim2.new(1, -46, 0, 18)
		local d = UI.label(b, info[3], 12, C.redup)
		d.Position = UDim2.new(0, 14, 0, 29)
		d.Size = UDim2.new(1, -46, 0, 16)
		d.TextTruncate = Enum.TextTruncate.AtEnd
		local panah = UI.label(b, "›", 22, C.teks, Enum.Font.BuilderSansBold)
		panah.Position = UDim2.new(1, -26, 0, 14)
		panah.Size = UDim2.new(0, 16, 0, 24)

		b.MouseButton1Click:Connect(function()
			pilihTab(kunci)
		end)
	end
end

local PAGE = {
	beranda = "beranda",
	grafik = "grafik",
	autosapa = "utama",
	pengaturan = "setelan",
	pengguna = "pengguna",
	alat = "alat",
	movement = "movement",
	emote = "emote",
	animasi = "animasi",
}
local JUDUL = {
	players = "Avatar, emote, animasi, hide, dan cek data",
	larp = "Kosmetik item limited",
	cek = "Cek data pemain dan avatar tersimpan",
	beranda = "Cari menu, info game, dan server",
	grafik = "Atur cuaca, suasana, pencahayaan, dan performa",
	autosapa = "Atur radius, cooldown, pesan, dan waypoint",
	pengaturan = "Atur tampilan logo DoyProject",
	pengguna = "Pengguna DoyProject di server ini",
	alat = "Server sepi, ramai, acak, atau masuk ulang",
	avatar = "Tiru avatar pemain lain",
	musik = "Putar lagu dan atur playlist",
	skrip = "Jalankan script Anti VCB dari luar",
	emote = "Cari dan coba emote dari katalog Roblox",
	animasi = "Cari dan terapkan paket animasi karakter",
	movement = "Teleport, spectator, sync emote, dan kamera",
	gerobak = "Cari, duduk, dan kendalikan grobak",
	peta = "Pegang peta dan lihat lokasimu",
	hide = "Sembunyikan avatar pemain lain",
	owner = "Tarik pemain dan senjata (khusus owner)",
	pedang = "Pedang untuk semua pengguna DoyProject",
	whitelist = "Kelola pengguna yang diizinkan (khusus owner)",
}
local tabAktif = nil

pilihTab = function(nama)
	if UI.subHal[nama] then
		UI.sub, nama = nama, "players"
	end
	local pageKey = PAGE[nama] or nama
	UI.tampilSub(pageKey == "players")
	if nama == tabAktif then
		return
	end
	local pertama = tabAktif == nil
	tabAktif = nama

	for k, h in pairs(HAL) do
		if UI.subHal[k] then
			continue
		end
		if k == pageKey then
			if not h.Visible then
				h.Position = UDim2.new(0, 0, 0, pertama and 0 or 18)
				h.Visible = true
				if not pertama then
					FX.tween(h, FX.SEDANG, { Position = UDim2.new(0, 0, 0, 0) })
				end
			end
		else
			h.Visible = false
		end
	end

	local selectedNav = nama
	for k, b in pairs(NAVBTN) do
		local dipilih = k == selectedNav
		FX.tween(b, FX.CEPAT, {
			BackgroundTransparency = dipilih and 0.78 or 1,
			TextColor3 = dipilih and C.teks or C.redup,
		})
	end
	local navY = NAVY[selectedNav]
	if navY then
		FX.tween(indikatorNav, FX.SEDANG, { Position = UDim2.new(0, 0, 0, navY + 9) })
		-- gulir sidebar jika tab yang dipilih berada di luar tampilan
		local atas, tinggi = daftarNav.CanvasPosition.Y, daftarNav.AbsoluteWindowSize.Y / math.max(0.1, uiFullScale)
		if tinggi > 0 and (navY < atas or navY + JARAK_NAV > atas + tinggi) then
			daftarNav.CanvasPosition = Vector2.new(0, math.max(0, navY + JARAK_NAV - tinggi))
		end
	end

	judulHalaman.Text = "DoyProject"
	subJudul.Text = JUDUL[nama] or "Roblox Toolkit"
	judulHalaman.TextTransparency = 0
end

for k, b in pairs(NAVBTN) do
	b.MouseButton1Click:Connect(function()
		pilihTab(k)
	end)
	b.MouseEnter:Connect(function()
		if b.BackgroundTransparency > 0.9 then
			FX.tween(b, FX.CEPAT, { BackgroundTransparency = 0.86 })
		end
	end)
	b.MouseLeave:Connect(function()
		if b.BackgroundTransparency > 0.85 then
			FX.tween(b, FX.CEPAT, { BackgroundTransparency = 1 })
		end
	end)
end
pilihTab("beranda")
FX.setAktif(aktif)

-- Minimize / restore: saat minimize, seluruh panel disembunyikan dan hanya logo mini tersisa.
local terlipat = false
local posisiJendela = main.Position
local MINI = {} -- satu tabel agar hemat jatah variabel lokal Luau

function MINI.skalaLogo(nilai, durasi, gaya, arah)
	TweenService:Create(miniScale, TweenInfo.new(durasi, gaya, arah), { Scale = nilai }):Play()
end

function MINI.hentikanIkut()
	if MINI.kon then
		MINI.kon:Disconnect()
		MINI.kon = nil
	end
	MINI.target = nil
end

local function minimizeWindow()
	if terlipat or MINI.sibuk then
		return
	end
	terlipat, MINI.sibuk = true, true
	if UI.bunyiJendela then
		UI.bunyiJendela(true)
	end
	posisiJendela = main.Position
	-- logo muncul di posisi terakhirnya; pertama kali di tengah jendela
	miniLogo.Position = MINI.posisiLogo or UDim2.new(
		posisiJendela.X.Scale,
		posisiJendela.X.Offset + W / 2,
		posisiJendela.Y.Scale,
		posisiJendela.Y.Offset + H / 2
	)
	btnMin.Text = "+"
	FX.animasiSkala(
		uiFullScale,
		uiFullScale * 0.06,
		TweenInfo.new(0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut),
		function()
			MINI.sibuk = false
			if not gui.Parent then
				return
			end
			main.Visible = false
			skalaMain.Scale = uiFullScale
		end
	)
	-- logo muncul selagi jendela masih mengecil agar peralihannya menyatu
	task.delay(0.22, function()
		if terlipat and gui.Parent then
			miniScale.Scale = 0.2
			miniLogo.Visible = true
			clampMiniLogoToScreen()
			MINI.skalaLogo(1, 0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		end
	end)
end

local function restoreWindow()
	if not terlipat or MINI.sibuk then
		return
	end
	terlipat, MINI.sibuk = false, true
	if UI.bunyiJendela then
		UI.bunyiJendela(false)
	end
	MINI.hentikanIkut()

	MINI.posisiLogo = miniLogo.Position

	-- Jendela dibuka lagi di posisi terakhirnya.
	MINI.skalaLogo(0.2, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(0.16, function()
		if not terlipat then
			miniLogo.Visible = false
			miniScale.Scale = 1
		end
	end)
	main.Position = posisiJendela
	main.Visible = true
	-- Hitung skala ukuran penuh dan batasi posisi sebelum animasi restore.
	clampMainToScreen()
	skalaMain.Scale = uiFullScale * 0.06
	btnMin.Text = "–"
	FX.animasiSkala(
		uiFullScale * 0.06,
		uiFullScale,
		TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		function()
			MINI.sibuk = false
			main.Position = posisiJendela -- cegah jendela bergeser tiap buka-tutup
			-- Koreksi sekali lagi setelah animasi agar ukuran akhir tetap di area layar.
			clampMainToScreen()
		end
	)
end

-- Tahan posisi tujuan logo di dalam area aman layar
function MINI.batasiTarget(t)
	local left, top, right, bottom = getSafeScreenBounds()
	local setengah = miniLogo.AbsoluteSize / 2
	local tengah = miniLogo.AbsolutePosition + setengah
	local x = tengah.X + t.X.Offset - miniLogo.Position.X.Offset
	local y = tengah.Y + t.Y.Offset - miniLogo.Position.Y.Offset
	local bx = math.clamp(x, left + setengah.X, math.max(left + setengah.X, right - setengah.X))
	local by = math.clamp(y, top + setengah.Y, math.max(top + setengah.Y, bottom - setengah.Y))
	return UDim2.new(t.X.Scale, t.X.Offset + bx - x, t.Y.Scale, t.Y.Offset + by - y)
end

-- Logo mengejar posisi jari/kursor dengan halus, lalu berhenti sendiri
function MINI.ikutiTarget()
	if MINI.kon then
		return
	end
	MINI.kon = RunService.RenderStepped:Connect(function(dt)
		if not (MINI.target and terlipat and gui.Parent) then
			MINI.hentikanIkut()
			return
		end
		miniLogo.Position = miniLogo.Position:Lerp(MINI.target, 1 - math.exp(-16 * dt))
		local sisaX = MINI.target.X.Offset - miniLogo.Position.X.Offset
		local sisaY = MINI.target.Y.Offset - miniLogo.Position.Y.Offset
		if math.abs(sisaX) <= 3 and math.abs(sisaY) <= 3 then
			miniLogo.Position = MINI.target
			MINI.kon:Disconnect()
			MINI.kon = nil
		end
	end)
end

btnMin.MouseButton1Click:Connect(minimizeWindow)

-- Pegangan di pojok kanan bawah: tarik untuk mengubah lebar dan tinggi jendela.
-- Teks dan tombol tetap sama besar, isinya yang merapat mengikuti ukuran jendela.
do
	local MIN_W, MIN_H = 460, 340
	local MAKS_W, MAKS_H = math.max(W, 1100), math.max(H, 760)

	local function susun()
		-- sidebar ikut merapat saat jendela menyempit
		local samping = math.clamp(math.floor(W * 0.25), 134, SIDE_W)
		main.Size = UDim2.fromOffset(W, H)
		sidebar.Size = UDim2.new(0, samping, 1, 0)
		konten.Size = UDim2.new(1, -samping, 1, 0)
		konten.Position = UDim2.new(0, samping, 0, 0)

		-- judul mengikuti sisa lebar header
		local sisa = 154
		judulHalaman.Size = UDim2.new(1, -sisa, 0, 27)
		subJudul.Size = UDim2.new(1, -sisa, 0, 16)
		judulHalaman.TextTruncate = Enum.TextTruncate.AtEnd
		subJudul.TextTruncate = Enum.TextTruncate.AtEnd
	end
	susun()

	local pegangan = UI.tombol(main, "", C.input, 30, 30)
	pegangan.Name = "PeganganUkuran"
	pegangan.Position = UDim2.new(1, -36, 1, -36)
	pegangan.ZIndex = 60
	pegangan:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)

	-- ikon panah dua arah diagonal: { x, y, lebar, tinggi, putaran }
	for _, g in ipairs({
		{ 15, 15, 16, 2, 45 },
		{ 12, 9, 8, 2, 0 }, { 9, 12, 2, 8, 0 },
		{ 18, 21, 8, 2, 0 }, { 21, 18, 2, 8, 0 },
	}) do
		local garis = Instance.new("Frame")
		garis.AnchorPoint = Vector2.new(0.5, 0.5)
		garis.Position = UDim2.fromOffset(g[1], g[2])
		garis.Size = UDim2.fromOffset(g[3], g[4])
		garis.Rotation = g[5]
		garis.BackgroundColor3 = C.teks
		garis.BorderSizePixel = 0
		garis.ZIndex = 61
		garis.Parent = pegangan
	end

	local tarik, awal, awalW, awalH, skalaAwal = nil, nil, nil, nil, nil

	pegangan.InputBegan:Connect(function(input)
		if terlipat or MINI.sibuk then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			tarik, awal = input, input.Position
			awalW, awalH, skalaAwal = W, H, math.max(0.1, uiFullScale)
		end
	end)

	-- koneksi diputus saat jendela ditutup agar tidak menumpuk
	local konUbah = UserInputService.InputChanged:Connect(function(input)
		if not tarik or terlipat or MINI.sibuk then
			return
		end
		local tikus = tarik.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement
		if not (tikus or input == tarik) then
			return
		end

		local d = input.Position - awal
		local left, top, right, bottom = getSafeScreenBounds()
		-- tidak melebihi layar, kecuali ukuran awalnya memang sudah lebih besar
		local batasW = math.clamp(right - left, awalW, MAKS_W)
		local batasH = math.clamp(bottom - top, awalH, MAKS_H)
		W = math.floor(math.clamp(awalW + d.X / skalaAwal, MIN_W, batasW))
		H = math.floor(math.clamp(awalH + d.Y / skalaAwal, MIN_H, batasH))

		susun()
		clampMainToScreen()
		posisiJendela = main.Position
	end)

	local konLepas = UserInputService.InputEnded:Connect(function(input)
		if tarik and (input == tarik or input.UserInputType == Enum.UserInputType.MouseButton1) then
			tarik = nil
		end
	end)

	gui.Destroying:Connect(function()
		konUbah:Disconnect()
		konLepas:Disconnect()
	end)
end

-- Drag logo mini saat jendela diminimalkan.
-- Gerakan kecil dianggap klik; gerakan lebih dari 6px dianggap drag.
miniLogo.Active = true
local miniDragging = false
local miniDragInput = nil
local miniDragStart = nil
local miniStartPos = nil
local miniMoved = false

miniLogo.InputBegan:Connect(function(input)
	if not terlipat then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		miniDragging = true
		miniDragInput = input
		miniDragStart = input.Position
		MINI.hentikanIkut()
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
				else
					MINI.skalaLogo(1, 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				end
			end
		end)
	end
end)

-- Drag lewat header atau logo (mouse & touch)
local dragging, dragStart, startPos
local function pasangDrag(frame)
	frame.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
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
	if
		dragging
		and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch)
	then
		local delta = input.Position - dragStart
		main.Position =
			UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		clampMainToScreen()
	end

	-- Pindahkan logo mini saat sedang minimize.
	if
		miniDragging
		and terlipat
		and miniDragStart
		and miniStartPos
		and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch)
	then
		local delta = input.Position - miniDragStart
		if not miniMoved and delta.Magnitude >= 6 then
			miniMoved = true
			MINI.skalaLogo(1.15, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		end

		if miniMoved then
			MINI.target = MINI.batasiTarget(UDim2.new(
				miniStartPos.X.Scale,
				miniStartPos.X.Offset + delta.X,
				miniStartPos.Y.Scale,
				miniStartPos.Y.Offset + delta.Y
			))
			MINI.ikutiTarget()
		end
	end
end)

----------------------------------------------------------------
-- HALAMAN: GEROBAK (Auto Hover Cart)
-- Dibungkus fungsi sendiri agar tidak menambah local di level utama.
----------------------------------------------------------------
;(function()
	local hal = HAL.gerobak

	local lblToast = UI.label(gui, "", 13, C.teks, Enum.Font.BuilderSansMedium)
	lblToast.AnchorPoint = Vector2.new(0.5, 0)
	lblToast.Position = UDim2.new(0.5, 0, 0, 60)
	lblToast.Size = UDim2.fromOffset(360, 44)
	lblToast.BackgroundColor3 = C.kartu
	lblToast.BackgroundTransparency = 0.05
	lblToast.TextXAlignment = Enum.TextXAlignment.Center
	lblToast.TextWrapped = true
	lblToast.ZIndex = 80
	lblToast.Visible = false
	Instance.new("UICorner", lblToast).CornerRadius = UDim.new(0, 10)

	local nomorToast = 0
	local function toast(teks)
		if not lblToast.Parent then
			return
		end
		nomorToast += 1
		local nomor = nomorToast
		lblToast.Text = teks
		lblToast.Visible = true
		task.delay(3, function()
			if nomor == nomorToast then
				lblToast.Visible = false
			end
		end)
	end

	local function myHumanoid()
		local c = player.Character
		return c and c:FindFirstChildOfClass("Humanoid")
	end

	local kontrolGerak
	pcall(function()
		local pm = player:FindFirstChild("PlayerScripts") and player.PlayerScripts:FindFirstChild("PlayerModule")
		if pm then
			kontrolGerak = require(pm):GetControls()
		end
	end)

	local function getMoveLocal()
		if kontrolGerak then
			local ok, v = pcall(function()
				return kontrolGerak:GetMoveVector()
			end)
			if ok and typeof(v) == "Vector3" then
				return v
			end
		end
		local hum, cam = myHumanoid(), workspace.CurrentCamera
		if hum and cam then
			local v = cam.CFrame:VectorToObjectSpace(hum.MoveDirection)
			local flat = Vector3.new(v.X, 0, v.Z)
			if flat.Magnitude > 0.01 then
				return flat.Unit * math.min(hum.MoveDirection.Magnitude, 1)
			end
		end
		return Vector3.zero
	end

	local Cart = {
		Auto = false, Hover = false, Face = false, Speed = 40, Height = 0, Ground = true,
		AutoRespawn = false, Keyword = shared.DoyCartKeyword or "", Target = nil,
		Vel = Vector3.zero, BaseY = nil, Alive = true, Busy = false,
	}
	local DEFAULT_WORDS = {
		"grobak", "gerobak", "cart", "wagon", "troli", "trolley", "pedati", "gledek",
		"dorong", "minecart", "mine cart", "handcart", "pushcart", "wheelbarrow", "barrow",
	}
	-- objek duduk yang BUKAN grobak (dibuang kecuali kamu isi kata kunci sendiri)
	local NEG_WORDS = {
		"ayunan", "swing", "bench", "bangku", "kursi", "chair", "sofa", "gantung", "cable",
		"gondola", "hammock", "hamok", "bianglala", "ferris", "perahu", "boat", "toilet",
	}

	-- INDEKS: daftar semua Seat/ProximityPrompt disimpan & diperbarui otomatis,
	-- jadi mencari grobak instan (tidak memindai seluruh map tiap kali).
	local Index = {}
	local Looks = setmetatable({}, {__mode = "k"})
	local function indexAdd(d)
		if d:IsA("ProximityPrompt") or d:IsA("Seat") or d:IsA("VehicleSeat") then Index[d] = true end
	end
	local idxAdd = workspace.DescendantAdded:Connect(indexAdd)
	local idxRem
	local remember
	local Seen = {} -- posisi terakhir grobak yang pernah ter-load (untuk dicari lagi dari jauh)
	task.spawn(function()
		local n = 0
		for _, d in ipairs(workspace:GetDescendants()) do
			indexAdd(d)
			n = n + 1
			if n % 4000 == 0 then task.wait() end
		end
	end)

	local function wordMatch(name)
		local n = string.lower(name)
		if Cart.Keyword ~= "" then
			return string.find(n, string.lower(Cart.Keyword), 1, true) ~= nil
		end
		for _, w in ipairs(DEFAULT_WORDS) do
			if string.find(n, w, 1, true) then return true end
		end
		return false
	end

	-- cocok kalau nama objek SENDIRI atau nama leluhurnya mengandung kata kunci
	local function matchOf(inst)
		if wordMatch(inst.Name) then return inst.Name end
		local cur = inst.Parent
		local depth = 0
		while cur and cur ~= workspace and depth < 6 do
			if wordMatch(cur.Name) then return cur.Name end
			cur = cur.Parent
			depth = depth + 1
		end
		return nil
	end

	local function chainText(inst, maxDepth)
		local t, cur, depth = {string.lower(inst.Name)}, inst.Parent, 0
		while cur and cur ~= workspace and depth < (maxDepth or 6) do
			t[#t + 1] = string.lower(cur.Name)
			cur = cur.Parent
			depth = depth + 1
		end
		return table.concat(t, " ")
	end

	local function negHit(txt)
		if Cart.Keyword ~= "" then return false end
		for _, w in ipairs(NEG_WORDS) do
			if string.find(txt, w, 1, true) then return true end
		end
		return false
	end

	-- deteksi lewat bentuk: model kecil (<=60 part) yang punya roda
	local function looksLikeCart(inst)
		local mdl = inst:FindFirstAncestorOfClass("Model")
		if not mdl then return false end
		if Looks[mdl] ~= nil then return Looks[mdl] end
		local parts, wheel = 0, false
		for _, d in ipairs(mdl:GetDescendants()) do
			if d:IsA("BasePart") then
				parts = parts + 1
				if parts > 60 then Looks[mdl] = false return false end
				local n = string.lower(d.Name)
				if string.find(n, "wheel", 1, true) or string.find(n, "roda", 1, true) then wheel = true end
			end
		end
		Looks[mdl] = wheel
		return wheel
	end

	local function isSitPrompt(p)
		local t = string.lower(tostring(p.ActionText) .. " " .. tostring(p.ObjectText))
		return string.find(t, "duduk", 1, true) ~= nil or string.find(t, "sit", 1, true) ~= nil
	end

	local function instPos(c)
		local i = c.inst
		if i:IsA("ProximityPrompt") then
			local p = i.Parent
			if p and p:IsA("BasePart") then return p.Position end
			if p and p:IsA("Attachment") then return p.WorldPosition end
			local m = i:FindFirstAncestorOfClass("Model")
			if m then return m:GetPivot().Position end
			return nil
		end
		return i.Position
	end

	local function distTo(c)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local p = instPos(c)
		if root and p then return (p - root.Position).Magnitude end
		return math.huge
	end

	local function sortList(list)
		table.sort(list, function(a, b)
			if a.cart ~= b.cart then return a.cart end -- yang pasti grobak di atas
			return distTo(a) < distTo(b)
		end)
		return list
	end

	-- all=false : hanya grobak (nama cocok / berbentuk grobak)
	-- all=true  : semua objek "Duduk" yang bukan ayunan/kursi (dipakai fallback terdekat & tombol Tandai)
	local function scan(all)
		local list = {}
		for d in pairs(Index) do
			if not d.Parent then
				Index[d] = nil
			else
				local isPrompt = d:IsA("ProximityPrompt")
				local m = matchOf(d)
				if m or not isPrompt or isSitPrompt(d) then
					if m or not negHit(chainText(d, 2)) then -- nama cocok grobak = jangan dibuang; filter cuma cek 2 tingkat
						local cartLike = (m ~= nil) or looksLikeCart(d)
						if cartLike or all then
							local ent = {kind = isPrompt and "prompt" or "seat", inst = d,
								cart = cartLike,
								name = m or (d.Parent and d.Parent.Name) or d.Name}
							list[#list + 1] = ent
							if cartLike and remember then pcall(remember, ent) end
						end
					end
				end
			end
		end
		return sortList(list)
	end

	-- INGAT posisi grobak (maks 20) supaya bisa dicari lagi walau sekarang jauh / belum ter-load
	remember = function(c)
		local pos = instPos(c)
		if not pos then return end
		for _, e in ipairs(Seen) do
			if (e.pos - pos).Magnitude < 6 then e.pos, e.t = pos, os.clock() return end
		end
		Seen[#Seen + 1] = {pos = pos, t = os.clock()}
		if #Seen > 20 then table.remove(Seen, 1) end
	end

	idxRem = workspace.DescendantRemoving:Connect(function(d)
		if Index[d] then
			Index[d] = nil
			pcall(function()
				if d:IsA("ProximityPrompt") and not isSitPrompt(d) and not matchOf(d) then return end
				if matchOf(d) or looksLikeCart(d) then
					remember({kind = d:IsA("ProximityPrompt") and "prompt" or "seat", inst = d})
				end
			end)
		end
	end)

	-- cari grobak yang jauh: minta Roblox memuat area tempat grobak terakhir terlihat
	-- + area pemain lain yang karakternya sedang ter-load, lalu cek lagi
	local function streamSearch()
		local spots = {}
		for i = #Seen, 1, -1 do spots[#spots + 1] = Seen[i].pos end
		for _, pl in ipairs(Players:GetPlayers()) do
			local r = pl ~= player and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
			if r then spots[#spots + 1] = r.Position end
		end
		for i, pos in ipairs(spots) do
			if i > 10 then break end
			pcall(function() player:RequestStreamAroundAsync(pos, 3) end)
			task.wait(0.1)
			local c = scan(false)[1]
			if c then return c end
		end
		return nil
	end

	local function seatedPart()
		local hum = myHumanoid()
		return hum and hum.SeatPart or nil
	end

	-- TP ke grobak lalu duduk (Seat:Sit atau tekan tombol "Duduk")
	local function goToCart(c)
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local pos = c and c.inst and c.inst.Parent and instPos(c)
		if not (pos and hum and root) then
			toast("Grobak / karakter tidak tersedia, coba pindai ulang")
			return false
		end
		if c.kind == "seat" then
			local occ = c.inst.Occupant
			if occ and occ ~= hum then toast("Grobak sedang dipakai pemain lain") return false end
		end

		Cart.Target = c
		local wasAnchored = root.Anchored
		root.Anchored = true
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		local dest = CFrame.new(pos + Vector3.new(0, 3, 0))
		if c.kind == "seat" then dest = c.inst.CFrame * CFrame.new(0, 3, 0) end
		local ok = pcall(function() char:PivotTo(dest) end)
		if not ok then root.CFrame = dest end
		RunService.Heartbeat:Wait()
		root.Anchored = wasAnchored

		local sat = false
		for _ = 1, 25 do
			if not (c.inst and c.inst.Parent) then break end
			if hum.SeatPart then sat = true break end
			if c.kind == "seat" then
				pcall(function() c.inst:Sit(hum) end)
			else
				pcall(function()
					c.inst.RequiresLineOfSight = false
					c.inst.HoldDuration = 0
				end)
				if type(fireproximityprompt) == "function" then
					pcall(fireproximityprompt, c.inst)
				else
					pcall(function() c.inst:InputHoldBegin() task.wait(0.05) c.inst:InputHoldEnd() end)
				end
			end
			task.wait(0.1)
		end
		if hum.SeatPart then sat = true end

		if sat then
			Cart.BaseY = nil -- ketinggian dasar di-set ulang saat mulai melayang
			toast("🛒 Duduk di " .. c.name .. (c.holder and (" (dipegang " .. c.holder.DisplayName .. ")") or "")
				.. (Cart.Hover and " • melayang aktif" or ""))
		else
			toast("🛒 TP dekat " .. c.name .. " — tekan tombol Duduk manual jika belum")
		end
		return sat
	end

	-- siapa yang sedang memegang grobak ini (grobak di karakternya / paling dekat dengannya)
	local function holderOf(c)
		local inst = c.inst
		for _, pl in ipairs(Players:GetPlayers()) do
			if pl ~= player and pl.Character and inst:IsDescendantOf(pl.Character) then return pl end
		end
		local p = instPos(c)
		if not p then return nil end
		local best, bd = nil, 12
		for _, pl in ipairs(Players:GetPlayers()) do
			local r = pl ~= player and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
			if r then
				local d = (r.Position - p).Magnitude
				if d < bd then best, bd = pl, d end
			end
		end
		return best
	end

	-- prioritas: grobak di tanganmu -> grobak dalam 8 stud darimu -> grobak yang dipegang orang
	-- (terdekat) -> grobak lain -> objek Duduk terdekat
	local function pickTarget()
		local list = scan(false)
		if #list == 0 then
			local far = streamSearch() -- grobak jauh: muat areanya dulu
			if far then list = scan(false) end
		end
		if #list == 0 then
			local near = scan(true)[1]
			if near and distTo(near) <= 30 then list = {near} end
		end
		local mine, close, held, hd = nil, nil, nil, nil
		for i, c in ipairs(list) do
			if i > 40 then break end
			if player.Character and c.inst:IsDescendantOf(player.Character) then
				mine = mine or c
			elseif distTo(c) <= 8 then
				close = close or c
			end
			c.holder = holderOf(c)
			if c.holder then
				local d = distTo(c)
				if not hd or d < hd then held, hd = c, d end
			end
		end
		return mine or close or held or list[1]
	end

	local function autoMount(quiet)
		if Cart.Busy then return false end
		Cart.Busy = true
		local c = pickTarget()
		local sat = false
		if c then
			if not quiet then toast("🛒 TP ke grobak" .. (c.holder and (" milik " .. c.holder.DisplayName) or "") .. "...") end
			local okg, res = pcall(goToCart, c)
			sat = okg and res or false
			if not okg then
				pcall(function() player.Character.HumanoidRootPart.Anchored = false end)
				toast("Gagal TP/duduk: " .. tostring(res))
			end
		elseif not quiet then
			toast("Belum ada grobak ter-load — terus mencoba otomatis...")
		end
		Cart.Busy = false
		return sat
	end

	-- Auto Hover Cart: begitu diaktifkan langsung TP + duduk; terus mencoba lagi kalau belum/lepas
	local function startAutoLoop()
		if Cart.Loop then return end
		Cart.Loop = true
		task.spawn(function()
			local first = true
			while Cart.Auto and Cart.Alive do
				if not seatedPart() then
					local okc, ok = pcall(autoMount, not first)
					if not okc then
						Cart.Busy = false
						if first then toast("Auto Hover Cart error: " .. tostring(ok)) end
						ok = false
					end
					first = false
					if not ok then task.wait(1.2) end
				end
				task.wait(0.6)
			end
			Cart.Loop = false
		end)
	end

	-- NEMPEL TANAH: raycast ke bawah, grobak ikut naik-turun permukaan (bukit, tangga, dll)
	local RP = RaycastParams.new()
	RP.FilterType = Enum.RaycastFilterType.Exclude
	local function refreshFilter(part)
		local f = {part}
		for _, pl in ipairs(Players:GetPlayers()) do
			if pl.Character then f[#f + 1] = pl.Character end
		end
		local minB = part.Position.Y - part.Size.Y / 2
		local ok, conn = pcall(function() return part:GetConnectedParts(true) end)
		if ok and conn then
			for _, bp in ipairs(conn) do
				f[#f + 1] = bp
				local b = bp.Position.Y - bp.Size.Y / 2
				if b < minB then minB = b end
			end
		end
		RP.FilterDescendantsInstances = f
		Cart.Off = math.max(part.Position.Y - minB, 0.5) -- jarak pusat grobak ke dasarnya
	end

	local function groundTarget(part)
		local now = os.clock()
		if Cart.FPart ~= part or now - (Cart.FT or 0) > 1 then
			Cart.FPart, Cart.FT = part, now
			refreshFilter(part)
		end
		local r = workspace:Raycast(part.Position + Vector3.new(0, 4, 0), Vector3.new(0, -1500, 0), RP)
		if r then return r.Position.Y + (Cart.Off or 2) end
		return nil
	end

	-- melayang + kendali: gerakkan assembly dari seat yang sedang kamu duduki
	local driveConn = RunService.Heartbeat:Connect(function(dt)
		if not Cart.Hover then
			Cart.Vel = Vector3.zero
			Cart.BaseY = nil
			return
		end
		local seat = seatedPart()
		local cam = workspace.CurrentCamera
		if not (seat and cam) then
			Cart.BaseY = nil
			return
		end
		local part = seat.AssemblyRootPart or seat
		if not Cart.BaseY then Cart.BaseY = part.Position.Y end

		local mv = getMoveLocal()
		local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
		local fwd = Vector3.new(look.X, 0, look.Z)
		local rgt = Vector3.new(right.X, 0, right.Z)
		fwd = fwd.Magnitude > 0.01 and fwd.Unit or Vector3.new(0, 0, -1)
		rgt = rgt.Magnitude > 0.01 and rgt.Unit or Vector3.new(1, 0, 0)

		local dir = rgt * mv.X + fwd * (-mv.Z)
		local target = Vector3.zero
		if dir.Magnitude > 0.05 then
			target = dir.Unit * Cart.Speed * math.min(dir.Magnitude, 1)
		end
		Cart.Vel = Cart.Vel:Lerp(target, math.clamp(dt * 6, 0, 1))

		-- ketinggian: nempel tanah (ikuti permukaan) atau melayang tetap di titik awal
		local vy
		local gy = Cart.Ground and groundTarget(part) or nil
		if gy then
			vy = math.clamp((gy + Cart.Height - part.Position.Y) * 6, -60, 60)
		else
			vy = math.clamp((Cart.BaseY + Cart.Height - part.Position.Y) * 4, -40, 40)
		end

		if part.Anchored then
			part.CFrame = part.CFrame + Vector3.new(Cart.Vel.X, vy, Cart.Vel.Z) * dt
		else
			part.AssemblyLinearVelocity = Vector3.new(Cart.Vel.X, vy, Cart.Vel.Z)
			part.AssemblyAngularVelocity = Vector3.zero -- jaga grobak tetap tegak
		end

		if Cart.Face and dir.Magnitude > 0.2 then
			local pos = part.Position
			local want = CFrame.lookAt(pos, pos + dir.Unit)
			part.CFrame = part.CFrame:Lerp(want, math.clamp(dt * 5, 0, 1))
		end
	end)

	-- Duduk lagi otomatis saat respawn (grobak terakhir, atau yang terdekat)
	local charConn = player.CharacterAdded:Connect(function()
		if not (Cart.AutoRespawn or Cart.Auto) then return end
		task.wait(1.2)
		if not Cart.Alive then return end
		local c = Cart.Target
		if not (c and c.inst and c.inst.Parent) then c = scan(false)[1] end
		if c and not Cart.Busy then
			Cart.Busy = true
			local okg, err = pcall(goToCart, c)
			Cart.Busy = false
			if not okg then pcall(toast, "Gagal duduk lagi: " .. tostring(err)) end
		end
	end)

	gui.Destroying:Connect(function()
		Cart.Alive = false
		Cart.Hover = false
		Cart.Auto = false
		driveConn:Disconnect()
		charConn:Disconnect()
		idxAdd:Disconnect()
		idxRem:Disconnect()
	end)

	-- Tampilan halaman
	local kontrol = UI.seksi(hal, "Gerobak")
	local swAuto, swHover
	swAuto = UI.switch(kontrol, "Auto Hover Cart", false, function(v)
		Cart.Auto = v
		Cart.Hover = v
		swHover.set(v)
		if v then
			startAutoLoop()
		end
	end, C.hijau)
	swHover = UI.switch(kontrol, "Hover Cart (WASD / joystick)", false, function(v)
		Cart.Hover = v
		if not v then
			Cart.Auto = false
			swAuto.set(false)
		end
	end, C.hijau)
	UI.switch(kontrol, "Duduk lagi saat respawn", false, function(v)
		Cart.AutoRespawn = v
	end)
	UI.switch(kontrol, "Menghadap arah gerak", false, function(v)
		Cart.Face = v
	end)
	UI.switch(kontrol, "Nempel tanah", true, function(v)
		Cart.Ground = v
		Cart.FPart = nil
	end)

	UI.barisGeser(kontrol, "Kecepatan", Cart.Speed, 10, 150, "stud", function(v)
		Cart.Speed = v
	end)
	UI.barisGeser(kontrol, "Tinggi", Cart.Height, 0, 80, "stud", function(v)
		Cart.Height = v
	end)

	local cari = UI.seksi(hal, "Grobak terdekat")
	local status = UI.catatan(cari, "Tekan Pindai untuk mencari grobak.")
	local boxKata = UI.barisInput(cari, "Kata kunci nama", Cart.Keyword, "otomatis")
	boxKata.FocusLost:Connect(function()
		Cart.Keyword = boxKata.Text
		shared.DoyCartKeyword = boxKata.Text ~= "" and boxKata.Text or nil
	end)

	local daftar = {}
	local nomorPindai = 0

	local function tombolBaris(teks, onKlik)
		local b = UI.tombol(cari, teks, C.input, 80, 34)
		b.Size = UDim2.new(1, 0, 0, 34)
		b.TextSize = 13
		UI.tambah(cari, b)
		b.MouseButton1Click:Connect(onKlik)
		return b
	end

	local function pindai()
		nomorPindai += 1
		local nomor = nomorPindai
		for _, b in ipairs(daftar) do
			b:Destroy()
		end
		table.clear(daftar)
		status.Text = "Memindai grobak..."

		task.spawn(function()
			local ok, err = pcall(function()
				local found = scan(false)
				if nomor ~= nomorPindai or not status.Parent then
					return
				end
				if #found == 0 then
					status.Text = "Grobak belum ditemukan. Dekati grobaknya, lalu tekan Tandai."
					return
				end
				status.Text = #found .. " grobak ditemukan. Tekan untuk TP dan duduk."
				for i, c in ipairs(found) do
					if i > 12 then
						break
					end
					local d = distTo(c)
					local jarak = d < math.huge and math.floor(d) or 0
					daftar[#daftar + 1] = tombolBaris(c.name .. "  •  " .. jarak .. " stud", function()
						if Cart.Busy then
							toast("Masih proses, tunggu sebentar...")
							return
						end
						Cart.Busy = true
						local berhasil, pesan = pcall(goToCart, c)
						Cart.Busy = false
						if not berhasil then
							toast("Gagal: " .. tostring(pesan))
						end
					end)
				end
			end)
			if not ok and status.Parent then
				status.Text = "Gagal memindai: " .. tostring(err)
			end
		end)
	end

	tombolBaris("Pindai grobak", pindai)
	tombolBaris("Tandai grobak terdekat", function()
		local near = scan(true)[1]
		if not near or distTo(near) > 30 then
			toast("Tidak ada objek Duduk dalam 30 stud")
			return
		end
		local mdl = near.inst:FindFirstAncestorOfClass("Model")
		Cart.Keyword = (mdl and mdl.Name) or near.name
		shared.DoyCartKeyword = Cart.Keyword
		boxKata.Text = Cart.Keyword
		toast("Grobak ditandai: " .. Cart.Keyword)
		pindai()
	end)
	tombolBaris("Hapus tanda", function()
		Cart.Keyword = ""
		shared.DoyCartKeyword = nil
		boxKata.Text = ""
		pindai()
	end)
	UI.catatan(cari, "Grobak yang dikunci server tidak bisa digerakkan.")
end)()

----------------------------------------------------------------
-- HALAMAN: SERVER (pindah server)
-- Dibungkus fungsi sendiri agar tidak menambah local di level utama.
----------------------------------------------------------------
;(function()
	local hal = HAL.alat
	local TeleportService = svc("TeleportService")

	local function tombol(induk, teks, warna)
		local b = UI.tombol(induk, teks, warna)
		b.Size = UDim2.new(1, 0, 0, 32)
		UI.tambah(induk, b)
		return b
	end

	-- Pindah server
	local skS = UI.seksi(hal, "Pindah server")
	local status = UI.catatan(skS, "Pilih tujuan server.")
	local sibuk = false
	local cadangan = {} -- server ramai berikutnya bila yang pertama keburu penuh

	local function masuk(id)
		local ok, err = pcall(function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId, id, player)
		end)
		status.Text = ok and "Memindahkan..." or ("Gagal pindah: " .. tostring(err))
	end

	local function pindah(mode)
		if sibuk then
			return
		end
		sibuk = true
		status.Text = "Mencari server..."
		local body, err = httpGet("https://games.roblox.com/v1/games/" .. string.format("%d", game.PlaceId)
			.. "/servers/Public?sortOrder=" .. (mode == "ramai" and "Desc" or "Asc") .. "&excludeFullGames=true&limit=100")
		local ok, data = pcall(function()
			return HttpService:JSONDecode(body)
		end)
		local daftar = {}
		if ok and type(data) == "table" and type(data.data) == "table" then
			for _, sv in ipairs(data.data) do
				if sv.id ~= game.JobId and sv.playing and sv.playing < sv.maxPlayers then
					table.insert(daftar, sv)
				end
			end
		end
		sibuk = false
		if #daftar == 0 then
			status.Text = "Server tidak ditemukan. " .. tostring(err or "Coba lagi nanti.")
			return
		end
		table.sort(daftar, function(a, b)
			if mode == "ramai" then
				return a.playing > b.playing
			end
			return a.playing < b.playing
		end)
		local pilihan = daftar[mode == "acak" and math.random(#daftar) or 1]
		cadangan = {}
		if mode == "ramai" then
			for i = 2, math.min(#daftar, 6) do
				table.insert(cadangan, daftar[i])
			end
		end
		masuk(pilihan.id)
	end

	table.insert(UI.koneksiPemain, TeleportService.TeleportInitFailed:Connect(function(p)
		if p ~= player or #cadangan == 0 then
			return
		end
		local berikut = table.remove(cadangan, 1)
		status.Text = "Server gagal dimasuki, mencoba berikutnya..."
		task.wait(2)
		masuk(berikut.id)
	end))

	tombol(skS, "Ke server paling sepi").MouseButton1Click:Connect(function()
		pindah("sepi")
	end)
	tombol(skS, "Ke server paling ramai").MouseButton1Click:Connect(function()
		pindah("ramai")
	end)
	tombol(skS, "Ke server acak").MouseButton1Click:Connect(function()
		pindah("acak")
	end)
	tombol(skS, "Masuk ulang server ini").MouseButton1Click:Connect(function()
		cadangan = {}
		masuk(game.JobId)
	end)
end)()

----------------------------------------------------------------
-- SENTUHAN PREMIUM (hanya tampilan, warna mengikuti tema)
----------------------------------------------------------------
do
	local function ulang(obj, durasi, props, bolakBalik)
		local info = TweenInfo.new(durasi, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, bolakBalik)
		TweenService:Create(obj, info, props):Play()
	end

	-- Teks yang masih memakai font bawaan ikut diseragamkan
	for _, obj in ipairs(gui:GetDescendants()) do
		if
			(obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox"))
			and (obj.Font == Enum.Font.SourceSans or obj.Font == Enum.Font.Legacy)
		then
			obj.Font = Enum.Font.BuilderSans
		end
	end

	-- Sudut lebih tumpul untuk semua elemen, termasuk yang dibuat belakangan
	local function tumpulkan(obj)
		if obj:IsA("UICorner") then
			local r = obj.CornerRadius
			if r.Scale == 0 and not obj:GetAttribute("tumpul") then
				obj:SetAttribute("tumpul", true)
				obj.CornerRadius = UDim.new(0, math.clamp(math.floor(r.Offset * 1.6), 12, 28))
			end
		elseif obj:IsA("GuiObject") and not obj:FindFirstChildOfClass("UICorner") then
			-- lapisan layar penuh tetap kotak agar tidak ada celah di pojok layar
			if obj.Parent == gui and obj.Size.X.Scale >= 1 and obj.Size.Y.Scale >= 1 then
				return
			end
			local sudut = Instance.new("UICorner")
			sudut:SetAttribute("tumpul", true)
			sudut.CornerRadius = UDim.new(0, 12)
			sudut.Parent = obj
		end
	end
	for _, obj in ipairs(gui:GetDescendants()) do
		tumpulkan(obj)
	end
	gui.DescendantAdded:Connect(function(obj)
		task.defer(tumpulkan, obj)
	end)

	-- Dua cahaya emas berlari mengelilingi tepi jendela
	local redupTepi = Color3.fromRGB(70, 58, 36)
	local terangTepi = Color3.fromRGB(255, 232, 170)
	garisMain.Color = Color3.new(1, 1, 1) -- warna diambil dari gradasi
	garisMain.Thickness = 2.5
	garisMain.Transparency = 0
	gradGaris.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, terangTepi),
		ColorSequenceKeypoint.new(0.18, redupTepi),
		ColorSequenceKeypoint.new(0.5, redupTepi),
		ColorSequenceKeypoint.new(0.82, redupTepi),
		ColorSequenceKeypoint.new(1, terangTepi),
	})
	gradGaris.Rotation = 0
	TweenService:Create(
		gradGaris,
		TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false),
		{ Rotation = 360 }
	):Play()

	-- Logo header dan logo mini berdenyut halus
	ulang(brandMarkStroke, 1.6, { Transparency = 0.7 }, true)

	-- Kartu diberi kilau dari atas dan garis tepi tipis
	local function hiasKartu(obj)
		if not obj:IsA("Frame") or obj.BackgroundColor3 ~= C.kartu then
			return
		end
		if not obj:FindFirstChildOfClass("UIGradient") then
			local grad = Instance.new("UIGradient")
			grad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(224, 221, 214))
			grad.Rotation = 90
			grad.Parent = obj
		end
		if not obj:FindFirstChildOfClass("UIStroke") then
			local garis = Instance.new("UIStroke")
			garis.Color = C.aksen2
			garis.Transparency = 0.82
			garis.Parent = obj
		end
	end

	for _, obj in ipairs(main:GetDescendants()) do
		hiasKartu(obj)
	end
end

----------------------------------------------------------------
-- LOGO SESAMA PENGGUNA SCRIPT
-- Penanda: animasi bawaan dengan bobot nyaris nol dan kecepatan khas,
-- ikut tereplikasi sehingga bisa dibaca oleh pengguna lain.
----------------------------------------------------------------
do
	local KODE = 0.0137
	local NAMA_GUI = "DoyProjectLogo"
	local logoDari = {} -- [Player] = BillboardGui
	-- BillboardGui hanya bisa dipencet jika berada di wadah GUI, bukan di karakter
	local wadah = gui.Parent
	if not wadah or wadah:IsA("LayerCollector") then
		wadah = player:WaitForChild("PlayerGui")
	end
	local jalan = true
	local sinyal, pemilikSinyal = nil, nil
	local sembunyi = false -- hanya tampilan di layar sendiri; penanda tetap dikirim

	local function animatorDari(p)
		local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		return hum and hum:FindFirstChildOfClass("Animator"), hum
	end

	local function kirimSinyal()
		local animator, hum = animatorDari(player)
		if not animator then
			return
		end
		if pemilikSinyal == animator and sinyal and sinyal.IsPlaying then
			return
		end
		local a = Instance.new("Animation")
		a.AnimationId = hum.RigType == Enum.HumanoidRigType.R15 and "rbxassetid://507770239"
			or "rbxassetid://128777973"
		sinyal = animator:LoadAnimation(a)
		sinyal.Priority = Enum.AnimationPriority.Core
		sinyal.Looped = true
		sinyal:Play(0, 0.001, KODE)
		pemilikSinyal = animator
	end

	local function pengguna(p)
		if p == player then
			return true
		end
		local animator = animatorDari(p)
		if not animator then
			return false
		end
		for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
			-- harus animasi penanda DoyProject DAN kecepatan khasnya, supaya
			-- animasi jalan/lari pemain biasa tidak salah terbaca
			local id = t.Animation and string.match(t.Animation.AnimationId, "%d+")
			if (id == "507770239" or id == "128777973") and math.abs(t.Speed - KODE) < 0.0001 then
				return true
			end
		end
		return false
	end

	local JARAK_DEKAT = 15 -- stud; ubah sesuai selera

	-- kartu nama yang tampil saat dilihat dari dekat
	local function buatKartu(bb, p, owner)
		local warna = owner and Color3.fromRGB(255, 205, 70) or Color3.fromRGB(70, 210, 255)
		local kartu = Instance.new("Frame")
		kartu.Name = "Kartu"
		kartu.AnchorPoint = Vector2.new(0.5, 0.5)
		kartu.Position = UDim2.fromScale(0.5, 0.5)
		kartu.Size = UDim2.fromOffset(168, 46)
		kartu.BackgroundColor3 = Color3.fromRGB(14, 14, 16)
		kartu.BackgroundTransparency = 0.45
		kartu.Visible = false
		kartu.Parent = bb
		Instance.new("UICorner", kartu).CornerRadius = UDim.new(1, 0)
		local tepi = Instance.new("UIStroke")
		tepi.Color = Color3.new(1, 1, 1)
		tepi.Thickness = 1.5
		tepi.Parent = kartu
		-- cahaya berputar di garis tepi
		local putar = Instance.new("UIGradient")
		putar.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, warna),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(40, 40, 55)),
			ColorSequenceKeypoint.new(1, warna),
		})
		putar.Parent = tepi
		TweenService:Create(putar, TweenInfo.new(2.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 }):Play()

		-- kilau yang menyapu kartu secara berkala
		local kilau = Instance.new("Frame")
		kilau.Size = UDim2.fromScale(1, 1)
		kilau.BackgroundColor3 = Color3.new(1, 1, 1)
		kilau.BorderSizePixel = 0
		kilau.Parent = kartu
		Instance.new("UICorner", kilau).CornerRadius = UDim.new(1, 0)
		local sapu = Instance.new("UIGradient")
		sapu.Rotation = 20
		sapu.Offset = Vector2.new(-1, 0)
		sapu.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.4, 1),
			NumberSequenceKeypoint.new(0.5, 0.75),
			NumberSequenceKeypoint.new(0.6, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		sapu.Parent = kilau
		TweenService:Create(sapu, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 1.5), { Offset = Vector2.new(1, 0) }):Play()

		local skala = Instance.new("UIScale")
		skala.Name = "Skala"
		skala.Parent = kartu

		local function teks(isi, x, y, w, h, ukuran, font, warnaTeks)
			local t = Instance.new("TextLabel")
			t.BackgroundTransparency = 1
			t.Position = UDim2.fromOffset(x, y)
			t.Size = UDim2.fromOffset(w, h)
			t.Text = isi
			t.TextSize = ukuran
			t.Font = font
			t.TextColor3 = warnaTeks
			t.TextXAlignment = Enum.TextXAlignment.Left
			t.TextTruncate = Enum.TextTruncate.AtEnd
			t.Parent = kartu
			return t
		end

		local ikon = Instance.new("Frame")
		ikon.BackgroundTransparency = 1
		ikon.Position = UDim2.fromOffset(6, 4)
		ikon.Size = UDim2.fromOffset(38, 38)
		ikon.Parent = kartu
		if UI.pasangLogo(ikon, 1) then
			if owner then
				ikon.LogoChrome.ImageColor3 = Color3.fromRGB(255, 210, 100)
			end
		else
			-- cadangan bila gambar logo tidak didukung
			local huruf = Instance.new("TextLabel")
			huruf.BackgroundTransparency = 1
			huruf.Size = UDim2.fromScale(1, 1)
			huruf.Text = "D"
			huruf.TextSize = 28
			huruf.Font = Enum.Font.BuilderSansExtraBold
			huruf.TextColor3 = warna
			huruf.Parent = ikon
		end
		teks("1\n0\n1\n0", 43, 4, 8, 38, 8, Enum.Font.Code, Color3.fromRGB(110, 110, 118))
		teks("DOYPROJECT", 57, 7, 100, 17, 14, Enum.Font.BuilderSansExtraBold, Color3.new(1, 1, 1))
		teks(p.DisplayName, 57, 24, 100, 15, 12, Enum.Font.BuilderSans, Color3.fromRGB(190, 190, 196))
	end

	local LAMA_MUNCUL = 0.9 -- detik
	local LAMA_HILANG = 0.6 -- detik

	-- tampak = true untuk muncul, false untuk menghilang
	local function animasiKartu(kartu, tampak)
		local lama = tampak and LAMA_MUNCUL or LAMA_HILANG
		local arah = tampak and Enum.EasingDirection.Out or Enum.EasingDirection.In
		local info = TweenInfo.new(lama, Enum.EasingStyle.Quad, arah)

		local skala = kartu:FindFirstChild("Skala")
		if skala then
			local gaya = TweenInfo.new(lama, Enum.EasingStyle.Back, arah)
			TweenService:Create(skala, gaya, { Scale = tampak and 1 or 0.3 }):Play()
		end
		TweenService:Create(kartu, info, { BackgroundTransparency = tampak and 0.45 or 1 }):Play()

		for _, o in ipairs(kartu:GetDescendants()) do
			if o:IsA("UIStroke") then
				TweenService:Create(o, info, { Transparency = tampak and 0 or 1 }):Play()
			elseif o:IsA("ImageLabel") then
				TweenService:Create(o, info, { ImageTransparency = tampak and 0 or 1 }):Play()
			elseif o:IsA("TextLabel") then
				local asli = o:GetAttribute("Asli")
				if not asli then
					asli = o.Position
					o:SetAttribute("Asli", asli)
				end
				local geser = asli + UDim2.fromOffset(14, 0)
				TweenService:Create(o, info, {
					Position = tampak and asli or geser,
					TextTransparency = tampak and 0 or 1,
				}):Play()
			end
		end
	end

	-- posisi awal sebelum animasi muncul pertama kali
	local function siapkanKartu(kartu)
		kartu.BackgroundTransparency = 1
		local skala = kartu:FindFirstChild("Skala")
		if skala then
			skala.Scale = 0.3
		end
		for _, o in ipairs(kartu:GetDescendants()) do
			if o:IsA("UIStroke") then
				o.Transparency = 1
			elseif o:IsA("ImageLabel") then
				o.ImageTransparency = 1
			elseif o:IsA("TextLabel") then
				o.TextTransparency = 1
			end
		end
	end

	-- ganti tampilan sesuai jarak kamera
	local function aturJarak(bb)
		local kamera = workspace.CurrentCamera
		local kartu = bb:FindFirstChild("Kartu")
		local bulat = bb:FindFirstChild("Bulat")
		if not (kamera and kartu and bulat and bb.Adornee) then
			return
		end
		local jarak = (kamera.CFrame.Position - bb.Adornee.Position).Magnitude
		-- jeda 4 stud agar tidak berkedip di batas jarak
		local sebelum = bb:GetAttribute("Dekat") == true
		local dekat = jarak < (sebelum and JARAK_DEKAT + 4 or JARAK_DEKAT)
		if dekat == sebelum then
			return
		end
		bb:SetAttribute("Dekat", dekat)
		local nomor = (bb:GetAttribute("Nomor") or 0) + 1
		bb:SetAttribute("Nomor", nomor)

		local tombol = bb:FindFirstChild("Tombol")
		if dekat then
			if not kartu.Visible then
				siapkanKartu(kartu)
			end
			bb.Size = UDim2.fromOffset(176, 80)
			bulat.Visible = false
			kartu.Visible = true
			if tombol then
				tombol.Size = kartu.Size
			end
			animasiKartu(kartu, true)
		else
			if tombol then
				tombol.Size = bulat.Size
			end
			animasiKartu(kartu, false)
			task.delay(LAMA_HILANG, function()
				-- batal bila sudah didekati lagi selagi animasi berjalan
				if bb.Parent and bb:GetAttribute("Nomor") == nomor then
					kartu.Visible = false
					bulat.Visible = true
					bb.Size = UDim2.fromOffset(80, 80)
				end
			end)
		end
	end

	local function buatLogo(p, head)
		local owner = string.lower(p.Name) == string.lower(WL.OWNER)
		-- Mirip logo minimize: pengguna bercincin biru, owner bercincin emas
		local ukuran = owner and 64 or 52

		local bb = Instance.new("BillboardGui")
		bb.Name = NAMA_GUI
		bb.Size = UDim2.fromOffset(80, 80) -- ada ruang untuk gerak logo
		bb.AlwaysOnTop = true
		bb.MaxDistance = math.huge -- terlihat dari jarak berapa pun
		bb.Active = true
		bb.ResetOnSpawn = false

		local bulat = Instance.new("Frame")
		bulat.Name = "Bulat"
		bulat.AnchorPoint = Vector2.new(0.5, 0.5)
		bulat.Position = UDim2.fromScale(0.5, 0.5)
		bulat.Size = UDim2.fromOffset(ukuran, ukuran)
		bulat.BackgroundColor3 = Color3.new(1, 1, 1)
		bulat.BackgroundTransparency = 0.3
		bulat.Parent = bb
		Instance.new("UICorner", bulat).CornerRadius = UDim.new(1, 0)

		local latar = Instance.new("UIGradient")
		latar.Color = owner
			and ColorSequence.new(Color3.fromRGB(110, 75, 10), Color3.fromRGB(30, 18, 0))
			or ColorSequence.new(Color3.fromRGB(20, 75, 100), Color3.fromRGB(6, 16, 32))
		latar.Rotation = 90
		latar.Parent = bulat

		local garis = Instance.new("UIStroke")
		garis.Color = Color3.new(1, 1, 1)
		garis.Thickness = owner and 3 or 2
		garis.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		garis.Parent = bulat

		local terang = owner and Color3.fromRGB(255, 205, 70) or Color3.fromRGB(70, 210, 255)
		local gelap = owner and Color3.fromRGB(150, 90, 0) or Color3.fromRGB(40, 80, 190)
		local cincin = Instance.new("UIGradient")
		cincin.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, terang),
			ColorSequenceKeypoint.new(0.5, gelap),
			ColorSequenceKeypoint.new(1, terang),
		})
		cincin.Parent = garis
		TweenService:Create(
			cincin,
			TweenInfo.new(owner and 2 or 3.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
			{ Rotation = 360 }
		):Play()

		if UI.pasangLogo(bulat, 1.02) then
			if owner then
				bulat.LogoChrome.ImageColor3 = Color3.fromRGB(255, 210, 100) -- chrome emas
			end
		else
			local huruf = Instance.new("TextLabel")
			huruf.Size = UDim2.fromScale(1, 1)
			huruf.BackgroundTransparency = 1
			huruf.Text = "D"
			huruf.TextColor3 = terang
			huruf.Font = Enum.Font.BuilderSansExtraBold
			huruf.TextSize = owner and 36 or 28
			huruf.Parent = bulat
		end

		-- Ditempel ke badan (bukan kepala) agar tidak ikut bergoyang saat animasi
		local root = head.Parent:FindFirstChild("HumanoidRootPart")
		if not root then
			bb:Destroy()
			return
		end
		bb.StudsOffsetWorldSpace = Vector3.new(0, 4.7 * math.max(1, root.Size.Y / 2), 0)
		bb.Adornee = root

		-- pencet logo pengguna lain untuk teleport ke dekatnya
		if p ~= player then
			local tombol = Instance.new("TextButton")
			tombol.Name = "Tombol"
			tombol.AnchorPoint = Vector2.new(0.5, 0.5)
			tombol.Position = UDim2.fromScale(0.5, 0.5)
			tombol.Size = bulat.Size
			tombol.BackgroundTransparency = 1
			tombol.Text = ""
			tombol.ZIndex = 100
			tombol.Parent = bb
			tombol.Activated:Connect(function()
				if UI.bunyi then
					UI.bunyi()
				end
				local tujuan = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				local char = player.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if tujuan and hum and hum.Health > 0 then
					hum.Sit = false
					char:PivotTo(tujuan.CFrame * CFrame.new(0, 0, 3)) -- di belakangnya
				end
			end)
		end

		buatKartu(bb, p, owner)
		bb.Parent = wadah
		aturJarak(bb)
		logoDari[p] = bb
	end

	local function perbarui(hapusSemua)
		-- buang logo pemain yang sudah keluar atau karakternya berganti
		for p, logo in pairs(logoDari) do
			local root = p.Parent and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if hapusSemua or sembunyi or not root or logo.Adornee ~= root or not pengguna(p) then
				logo:Destroy()
				logoDari[p] = nil
			end
		end
		if hapusSemua or sembunyi then
			-- buang juga logo sisa (misalnya dari eksekusi script sebelumnya)
			for _, o in ipairs(wadah:GetChildren()) do
				if o.Name == NAMA_GUI then
					o:Destroy()
				end
			end
			return
		end
		for _, p in ipairs(Players:GetPlayers()) do
			local head = p.Character and p.Character:FindFirstChild("Head")
			if head and not logoDari[p] and pengguna(p) then
				buatLogo(p, head)
			end
		end
	end

	task.spawn(function()
		while jalan do
			pcall(kirimSinyal)
			pcall(perbarui)
			task.wait(1)
		end
	end)

	task.spawn(function()
		while jalan do
			for _, bb in pairs(logoDari) do
				pcall(aturJarak, bb)
			end
			task.wait(0.15)
		end
	end)

	function UI.aturLogo(nyala)
		sembunyi = nyala
		pcall(perbarui)
	end

	function UI.bersihkanLogo()
		jalan = false
		if sinyal then
			pcall(function()
				sinyal:Stop(0)
			end)
		end
		pcall(perbarui, true)
	end
end

----------------------------------------------------------------
-- HALAMAN: PENGATURAN (sembunyikan logo DoyProject)
----------------------------------------------------------------
do
	local env = getgenv and getgenv() or _G
	local skTeman = UI.seksi(HAL.setelan, "Notifikasi teman")
	UI.switch(skTeman, "Kartu saat teman join", env.DoyNotifTeman ~= false, function(nyala)
		env.DoyNotifTeman = nyala
	end, C.hijau)
	UI.catatan(skTeman, "Tetap aktif saat UI DoyProject di-minimize.")

	local sk = UI.seksi(HAL.setelan, "Logo DoyProject")
	UI.switch(sk, "Sembunyikan semua logo", false, function(nyala)
		UI.aturLogo(nyala)
	end, C.hijau)
	UI.catatan(sk, "Hanya di layarmu. Pengguna lain tetap melihat semua logo, termasuk logomu.")
end

----------------------------------------------------------------
-- HALAMAN: SCRIPT TAMBAHAN (hanya jalan bila ditekan dua kali)
----------------------------------------------------------------
do
	local URL = "https://pastefy.app/qiJA1dKL/raw"
	local sk = UI.seksi(HAL.skrip, "Anti VCB")
	UI.catatan(sk, "Nyalakan mic terlebih dahulu sebelum mengaktifkan, lalu tunggu beberapa saat hingga mic muncul kembali.")
	local tombol = UI.tombol(sk, "Jalankan script", C.aksen, 200, 34)
	UI.tambah(sk, tombol)
	local yakin, sudah = false, false
	tombol.MouseButton1Click:Connect(function()
		if sudah then
			return
		end
		if not yakin then
			yakin = true
			tombol.Text = "Tekan lagi untuk yakin"
			task.delay(4, function()
				if yakin and not sudah then
					yakin = false
					tombol.Text = "Jalankan script"
				end
			end)
			return
		end
		sudah = true
		tombol.Text = "Menjalankan..."
		task.spawn(function()
			local ok, err = pcall(function()
				loadstring(game:HttpGet(URL))()
			end)
			if ok then
				tombol.Text = "Sudah dijalankan"
			else
				warn("[DoyProject] Script tambahan gagal: " .. tostring(err))
				tombol.Text = "Gagal, coba lagi"
				yakin, sudah = false, false
			end
		end)
	end)
end

----------------------------------------------------------------
-- COPY AVATAR (terlihat oleh sesama pengguna script)
-- UserId avatar dikirim lewat kecepatan 3 animasi berbobot nyaris nol:
-- bagian bawah (2..3), bagian atas (10..12), dan pengecek (6..7).
----------------------------------------------------------------
;(function()
	local myId = nil -- avatar yang sedang kutiru
	local jalan = true
	local sinyal, sinyalUntuk, sinyalId = {}, nil, nil
	local keadaan = {} -- [Player] = data avatar yang terpasang
	local cache = {} -- [UserId] = model avatar
	local status

	local function animatorDari(p)
		local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		return hum and hum:FindFirstChildOfClass("Animator"), hum
	end

	local function matikanSinyal()
		for _, t in ipairs(sinyal) do
			pcall(function()
				t:Stop(0)
			end)
		end
		table.clear(sinyal)
		sinyalUntuk, sinyalId = nil, nil
	end

	local function kirim()
		local animator, hum = animatorDari(player)
		if not myId or not animator then
			matikanSinyal()
			return
		end
		if sinyalUntuk == animator and sinyalId == myId and sinyal[1] and sinyal[1].IsPlaying then
			return
		end
		matikanSinyal()
		local r15 = hum.RigType == Enum.HumanoidRigType.R15
		local daftar = r15 and { "507771019", "507776043", "507777268" }
			or { "182435998", "182436842", "182436935" }
		local rendah, tinggi = myId % 100000, math.floor(myId / 100000)
		local laju = { 2 + rendah * 1e-5, 10 + tinggi * 1e-5, 6 + ((rendah + tinggi) % 1000) * 1e-3 }
		for i = 1, 3 do
			local a = Instance.new("Animation")
			a.AnimationId = "rbxassetid://" .. daftar[i]
			local t = animator:LoadAnimation(a)
			t.Priority = Enum.AnimationPriority.Core
			t.Looped = true
			t:Play(0, 0.001, laju[i])
			sinyal[i] = t
		end
		sinyalUntuk, sinyalId = animator, myId
	end

	local function baca(p)
		local animator = animatorDari(p)
		if not animator then
			return nil
		end
		local rendah, tinggi, cek
		for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
			local s = t.Speed
			local function cocok(dasar, langkah, maks)
				local n = math.floor((s - dasar) / langkah + 0.5)
				if n >= 0 and n <= maks and math.abs(s - (dasar + n * langkah)) < 3e-6 then
					return n
				end
			end
			rendah = cocok(2, 1e-5, 99999) or rendah
			tinggi = cocok(10, 1e-5, 200000) or tinggi
			cek = cocok(6, 1e-3, 999) or cek
		end
		if rendah and tinggi and cek == (rendah + tinggi) % 1000 then
			local id = tinggi * 100000 + rendah
			return id > 0 and id or nil
		end
	end

	local function ambilModel(id, rig)
		local kunci = id .. rig.Name
		if not cache[kunci] then
			local ok, model = pcall(function()
				local desc = Players:GetHumanoidDescriptionFromUserId(id)
				return Players:CreateHumanoidModelFromDescription(desc, rig)
			end)
			if not ok or not model then
				ok, model = pcall(function()
					return Players:CreateHumanoidModelFromUserId(id)
				end)
			end
			if not ok or not model then
				ok, model = pcall(function()
					return Players:GetCharacterAppearanceAsync(id)
				end)
			end
			cache[kunci] = ok and model or nil
		end
		return cache[kunci]
	end

	local KELAS = { "Accessory", "Shirt", "Pants", "ShirtGraphic", "BodyColors", "CharacterMesh" }
	local function bagianAvatar(o)
		return table.find(KELAS, o.ClassName) ~= nil and not o:GetAttribute("DoyLarp")
	end

	local BADAN = {
		"Head", "UpperTorso", "LowerTorso",
		"LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand",
		"LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot",
	}

	-- sendi mengikuti posisi attachment yang baru
	local function aturSendi(char)
		for _, m in ipairs(char:GetDescendants()) do
			if m:IsA("Motor6D") and m.Part0 and m.Part1 then
				local a0 = m.Part0:FindFirstChild(m.Name .. "RigAttachment")
				local a1 = m.Part1:FindFirstChild(m.Name .. "RigAttachment")
				if a0 and a1 then
					m.C0, m.C1 = a0.CFrame, a1.CFrame
				end
			end
		end
	end

	-- salin bentuk satu bagian badan tanpa mengganti part aslinya
	local function salinBentuk(tujuan, sumber)
		tujuan:ApplyMesh(sumber)
		tujuan.TextureID = sumber.TextureID
		tujuan.Size = sumber.Size
		tujuan.Color = sumber.Color
		for _, o in ipairs(tujuan:GetChildren()) do
			if o:IsA("SurfaceAppearance") then
				o:Destroy()
			end
		end
		for _, o in ipairs(sumber:GetChildren()) do
			if o:IsA("SurfaceAppearance") then
				o:Clone().Parent = tujuan
			elseif o:IsA("Attachment") then
				local milik = tujuan:FindFirstChild(o.Name)
				if milik then
					milik.CFrame = o.CFrame
				end
			end
		end
	end

	local function pasangBadan(char, model, d)
		for _, nama in ipairs(BADAN) do
			local tujuan, sumber = char:FindFirstChild(nama), model:FindFirstChild(nama)
			if tujuan and sumber and tujuan:IsA("MeshPart") and sumber:IsA("MeshPart") then
				local cadangan = tujuan:Clone()
				local ok, err = pcall(salinBentuk, tujuan, sumber)
				if cadangan then
					table.insert(d.badan, { part = tujuan, asli = cadangan })
				end
				if not ok then
					warn("[DoyProject] Bentuk " .. nama .. " gagal: " .. tostring(err))
				end
			end
		end
		aturSendi(char)
		local hum = char:FindFirstChildOfClass("Humanoid")
		local humBaru = model:FindFirstChildOfClass("Humanoid")
		if hum and humBaru and #d.badan > 0 then
			d.hum, d.tinggiLama = hum, hum.HipHeight
			hum.HipHeight = humBaru.HipHeight
		end
	end

	local function lepasBadan(d)
		for _, b in ipairs(d.badan) do
			pcall(salinBentuk, b.part, b.asli)
			b.asli:Destroy()
		end
		if d.char.Parent then
			aturSendi(d.char)
		end
		if d.hum and d.hum.Parent then
			d.hum.HipHeight = d.tinggiLama
		end
	end

	-- TAMPILAN R6: rig asli (R15) disembunyikan, boneka R6 mengikuti gerakannya
	local tipeAvatar = {}
	local function avatarR6(id)
		if tipeAvatar[id] == nil then
			local ok, info = pcall(function()
				return Players:GetCharacterAppearanceInfoAsync(id)
			end)
			if not ok then
				return false
			end
			tipeAvatar[id] = tostring(info.playerAvatarType):find("R6") ~= nil
		end
		return tipeAvatar[id]
	end

	local LIMB = { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }

	-- animasi bawaan R6 asli
	local ANIM_R6 = {
		diam = "180435571", jalan = "180426354", lompat = "125750702",
		jatuh = "180436148", panjat = "180436334", duduk = "178130996",
		alat = "182393478",
	}

	local function pasangR6(p, char, hum, id)
		local model = ambilModel(id, Enum.HumanoidRigType.R6)
		if not model or p.Character ~= char then
			return false
		end
		local boneka = model:Clone()
		local akarB = boneka and boneka:FindFirstChild("HumanoidRootPart")
		local humB = boneka and boneka:FindFirstChildOfClass("Humanoid")
		if not (akarB and humB and boneka:FindFirstChild("Torso") and boneka:FindFirstChild("Head")) then
			return false
		end

		-- aksesori dipasang ulang dengan weld ke bagian badannya
		for _, acc in ipairs(boneka:GetChildren()) do
			local handle = acc:IsA("Accessory") and acc:FindFirstChild("Handle")
			if handle then
				local a0 = handle:FindFirstChildOfClass("Attachment")
				local induk, offset = boneka.Head, CFrame.new(0, 0.5, 0) * acc.AttachmentPoint:Inverse()
				for _, nama in ipairs(LIMB) do
					local limb = boneka:FindFirstChild(nama)
					local a1 = a0 and limb and limb:FindFirstChild(a0.Name)
					if a1 then
						induk, offset = limb, a1.CFrame * a0.CFrame:Inverse()
						break
					end
				end
				for _, o in ipairs(handle:GetChildren()) do
					if o:IsA("JointInstance") or o:IsA("WeldConstraint") then
						o:Destroy()
					end
				end
				local w = Instance.new("Weld")
				w.Part0, w.Part1, w.C0 = induk, handle, offset
				w.Parent = handle
			end
		end

		humB.EvaluateStateMachine = false -- agar tabrakan tidak dinyalakan lagi
		humB.RequiresNeck = false
		humB.BreakJointsOnDeath = false
		humB.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humB.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		local animatorB = humB:FindFirstChildOfClass("Animator") or Instance.new("Animator", humB)

		local bagian = {}
		for _, o in ipairs(boneka:GetDescendants()) do
			if o:IsA("BaseScript") then
				o:Destroy()
			elseif o:IsA("BasePart") then
				-- hanya akar yang di-anchor; bagian lain mengikuti lewat sendi
				o.Anchored = o == akarB
				o.CanCollide, o.CanQuery, o.CanTouch, o.Massless = false, false, false, true
				table.insert(bagian, o)
			end
		end
		akarB.Transparency = 1
		boneka.Name = "DoyAvatarR6"

		local d = { char = char, id = id, boneka = boneka, sembunyi = {} }
		local trek, aktif, alat = {}, nil, nil

		local function mainkan(nama, laju)
			if aktif ~= nama then
				if aktif and trek[aktif] then
					trek[aktif]:Stop(0.1)
				end
				aktif = nama
				if trek[nama] then
					trek[nama]:Play(0.1)
				end
			end
			if trek[nama] then
				trek[nama]:AdjustSpeed(laju or 1)
			end
		end

		local function ikuti()
			local akar = char:FindFirstChild("HumanoidRootPart")
			local kepala = char:FindFirstChild("Head")
			if not (akar and kepala) then
				return
			end
			for _, o in ipairs(char:GetDescendants()) do
				if ((o:IsA("BasePart") and o ~= akar) or o:IsA("Decal")) and not o:FindFirstAncestorOfClass("Tool") then
					if d.sembunyi[o] == nil then
						d.sembunyi[o] = o.Transparency
					end
					o.Transparency = 1
				end
			end
			local naik = hum.HipHeight + akar.Size.Y / 2 - 3 -- kaki tetap di lantai
			akarB.CFrame = akar.CFrame * CFrame.new(0, naik, 0)

			local v = akar.AssemblyLinearVelocity
			local datar = Vector3.new(v.X, 0, v.Z).Magnitude
			if hum.Sit then
				mainkan("duduk")
			elseif hum:GetState() == Enum.HumanoidStateType.Climbing then
				mainkan("panjat", v.Y / 12)
			elseif v.Y > 8 then
				mainkan("lompat")
			elseif v.Y < -8 then
				mainkan("jatuh")
			elseif datar > 0.75 then
				mainkan("jalan", datar / 14.5)
			else
				mainkan("diam")
			end

			if trek.alat then
				local pegang = char:FindFirstChildOfClass("Tool") ~= nil
				if pegang ~= alat then
					alat = pegang
					if pegang then
						trek.alat:Play(0.1)
					else
						trek.alat:Stop(0.1)
					end
				end
			end

			-- orang pertama: boneka milik sendiri ikut tak terlihat
			if p == player then
				for _, o in ipairs(bagian) do
					o.LocalTransparencyModifier = kepala.LocalTransparencyModifier
				end
			end
		end

		local akar = char:FindFirstChild("HumanoidRootPart")
		if akar then
			akarB.CFrame = akar.CFrame
		end
		boneka.Parent = workspace
		for nama, aset in pairs(ANIM_R6) do
			local a = Instance.new("Animation")
			a.AnimationId = "rbxassetid://" .. aset
			local ok, t = pcall(function()
				return animatorB:LoadAnimation(a)
			end)
			if ok then
				t.Looped = nama ~= "lompat"
				t.Priority = nama == "alat" and Enum.AnimationPriority.Action or Enum.AnimationPriority.Core
				trek[nama] = t
			end
		end
		ikuti()
		d.kon = RunService.RenderStepped:Connect(ikuti)
		-- pengaman: tabrakan dimatikan lagi tepat sebelum fisika dihitung
		d.konFisika = RunService.Stepped:Connect(function()
			for _, o in ipairs(bagian) do
				o.CanCollide = false
			end
		end)
		keadaan[p] = d
		return true
	end

	local function lepas(p)
		local d = keadaan[p]
		keadaan[p] = nil
		if not d then
			return
		end
		if d.boneka then
			d.kon:Disconnect()
			d.konFisika:Disconnect()
			d.boneka:Destroy()
			for o, transparan in pairs(d.sembunyi) do
				if o.Parent then
					o.Transparency = transparan
				end
			end
			return
		end
		for _, o in ipairs(d.baru) do
			o:Destroy()
		end
		lepasBadan(d)
		if d.char.Parent then
			for _, o in ipairs(d.lama) do
				pcall(function()
					o.Parent = d.char
				end)
			end
			if d.wajah and d.wajah.Parent then
				d.wajah.Texture, d.wajah.Transparency = d.teksturLama, d.transparanLama
			end
		end
	end

	local function pasangAksesori(char, acc)
		local handle = acc:FindFirstChild("Handle")
		if not handle then
			return
		end
		for _, o in ipairs(handle:GetChildren()) do
			if o:IsA("Weld") then
				o:Destroy()
			end
		end
		local a0 = handle:FindFirstChildOfClass("Attachment")
		local a1
		for _, o in ipairs(char:GetDescendants()) do
			if a0 and o:IsA("Attachment") and o.Name == a0.Name and not o:FindFirstAncestorOfClass("Accessory") then
				a1 = o
				break
			end
		end
		local induk = a1 and a1.Parent or char:FindFirstChild("Head")
		if not induk then
			return
		end
		handle.Anchored, handle.CanCollide, handle.Massless = false, false, true
		acc.Parent = char
		local w = Instance.new("Weld")
		w.Part0, w.Part1 = induk, handle
		w.C0 = a1 and a1.CFrame or CFrame.new(0, 0.5, 0)
		w.C1 = a1 and a0.CFrame or acc.AttachmentPoint
		w.Parent = handle
	end

	local function pasang(p, char, id)
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum and hum.RigType == Enum.HumanoidRigType.R15 and avatarR6(id) then
			return pasangR6(p, char, hum, id)
		end
		local model = hum and ambilModel(id, hum.RigType)
		if not model or p.Character ~= char then
			return false
		end
		local d = { char = char, id = id, baru = {}, lama = {}, badan = {} }
		keadaan[p] = d
		for _, o in ipairs(char:GetChildren()) do
			if bagianAvatar(o) then
				table.insert(d.lama, o)
				o.Parent = nil
			end
		end
		-- badan dulu, agar aksesori menempel di posisi yang benar
		pasangBadan(char, model, d)
		for _, o in ipairs(model:GetChildren()) do
			if bagianAvatar(o) then
				local salinan = o:Clone()
				if salinan then
					table.insert(d.baru, salinan)
					if salinan:IsA("Accessory") then
						pasangAksesori(char, salinan)
					else
						salinan.Parent = char
					end
				end
			end
		end
		local head, headBaru = char:FindFirstChild("Head"), model:FindFirstChild("Head")
		local wajah = head and head:FindFirstChildOfClass("Decal")
		local wajahBaru = headBaru and headBaru:FindFirstChildOfClass("Decal")
		if wajah then
			d.wajah, d.teksturLama, d.transparanLama = wajah, wajah.Texture, wajah.Transparency
			if wajahBaru then
				wajah.Texture, wajah.Transparency = wajahBaru.Texture, wajahBaru.Transparency
			else
				wajah.Transparency = 1 -- wajah lama jangan menutupi kepala baru
			end
		end
		return true
	end

	local muncul = setmetatable({}, { __mode = "k" }) -- [char] = waktu pertama terlihat
	local gagal = setmetatable({}, { __mode = "k" }) -- [char] = { id, kali }

	-- tunggu avatar asli selesai dimuat agar tidak menumpuk dengan hasil copy
	local function siap(p, char)
		muncul[char] = muncul[char] or os.clock()
		local ok, sudah = pcall(function()
			return p:HasAppearanceLoaded()
		end)
		return (ok and sudah) or os.clock() - muncul[char] > 5
	end

	-- item asli yang datang terlambat ikut disimpan
	local function rapikan(d)
		if not d.baru then
			return
		end
		for _, o in ipairs(d.char:GetChildren()) do
			if bagianAvatar(o) and not table.find(d.baru, o) then
				table.insert(d.lama, o)
				o.Parent = nil
			end
		end
	end

	local function perbarui()
		for p in pairs(keadaan) do
			if not p.Parent then
				lepas(p)
			end
		end
		for _, p in ipairs(Players:GetPlayers()) do
			local char = p.Character
			local mau
			if p == player then
				mau = myId
			else
				mau = baca(p)
			end
			local d = keadaan[p]
			if d and (d.char ~= char or d.id ~= mau) then
				lepas(p)
				d = nil
			end
			if d then
				rapikan(d)
			end
			local g = char and gagal[char]
			local menyerah = g and g.id == mau and g.kali >= 3
			if mau and not d and not menyerah and char and char:FindFirstChild("Head") and siap(p, char) then
				local jalanOk, ok = pcall(pasang, p, char, mau)
				ok = jalanOk and ok
				if not ok then
					lepas(p) -- kembalikan yang sudah terlanjur diubah
					local kali = (g and g.id == mau) and g.kali + 1 or 1
					gagal[char] = { id = mau, kali = kali }
				end
				if p == player and status then
					status.Text = ok and "Avatar terpasang." or "Gagal memuat avatar."
				end
			end
		end
	end

	task.spawn(function()
		while jalan do
			pcall(kirim)
			pcall(perbarui)
			task.wait(1)
		end
	end)

	local sk = UI.seksi(HAL.avatar, "Copy Avatar")
	local kotak = UI.input(sk, "", "Username Roblox")
	kotak.Size = UDim2.new(1, 0, 0, 34)
	UI.tambah(sk, kotak)
	local tCopy = UI.tombol(sk, "Copy avatar", C.aksen, 200, 34)
	UI.tambah(sk, tCopy)
	local tReset = UI.tombol(sk, "Kembali ke avatar asli", C.input, 200, 34)
	UI.tambah(sk, tReset)
	status = UI.catatan(sk, "Terlihat olehmu dan sesama pengguna script.")

	local function tiru(id)
		myId = id
		table.clear(gagal)
		status.Text = id and "Memuat avatar..." or "Kembali ke avatar asli."
	end

	tCopy.MouseButton1Click:Connect(function()
		local nama = (string.gsub(kotak.Text, "[%s@]", ""))
		if nama == "" then
			status.Text = "Isi username dulu."
			return
		end
		status.Text = "Mencari..."
		task.spawn(function()
			local ok, id = pcall(function()
				return Players:GetUserIdFromNameAsync(nama)
			end)
			if ok then
				tiru(id)
			else
				status.Text = "Username tidak ditemukan."
			end
		end)
	end)
	tReset.MouseButton1Click:Connect(function()
		tiru(nil)
	end)

	local skP = UI.seksi(HAL.avatar, "Pemain di server ini")
	local tombolPemain = {}
	local function tambahPemain(p)
		if p == player or tombolPemain[p] then
			return
		end
		local b = UI.tombol(skP, p.DisplayName .. "  (@" .. p.Name .. ")", C.input, 0, 32)
		b.Size = UDim2.new(1, 0, 0, 32)
		UI.tambah(skP, b)
		tombolPemain[p] = b
		b.MouseButton1Click:Connect(function()
			tiru(p.UserId)
		end)
	end
	for _, p in ipairs(Players:GetPlayers()) do
		tambahPemain(p)
	end
	local masuk = Players.PlayerAdded:Connect(tambahPemain)
	local keluar = Players.PlayerRemoving:Connect(function(p)
		if tombolPemain[p] then
			tombolPemain[p]:Destroy()
			tombolPemain[p] = nil
		end
	end)

	function UI.bersihkanAvatar()
		jalan = false
		myId = nil
		masuk:Disconnect()
		keluar:Disconnect()
		matikanSinyal()
		for p in pairs(keadaan) do
			pcall(lepas, p)
		end
	end
end)()

----------------------------------------------------------------
-- LARPING: kosmetik item limited (hanya tampilan, bukan kepemilikan)
-- Pilihan dikirim ke sesama pengguna lewat kecepatan 2 animasi:
-- isi (4..5) dan pengecek (8..9).
----------------------------------------------------------------
HAL.larp = halamanGulir()
;(function()
	local ITEM = {
		{ nama = "Dominus Empyreus", id = 21070012 },
		{ nama = "Dominus Frigidus", id = 48545806 },
		{ nama = "Dominus Infernus", id = 31101391 },
		{ nama = "Valkyrie Helm", id = 1365767 },
		{ nama = "Sparkle Time Fedora", id = 1285307 },
		{ nama = "Clockwork's Shades", id = 11748356 },
		{ nama = "Domino Crown", id = 1031429 },
		{ nama = "Fiery Horns", id = 215718515 },
		{ nama = "Frozen Horns", id = 74891470 },
		{ nama = "Poisoned Horns", id = 1744060292 },
		{ nama = "8-Bit Royal Crown", id = 10159600649 },
		{ nama = "8-Bit HP Bar", id = 10159610478 },
		{ nama = "8-Bit Extra Life", id = 10159606132 },
		{ nama = "Fall Fairy", id = 128217885 },
		{ nama = "St Patrick's Day Fairy", id = 226189871 },
		{ nama = "Winter Fairy", id = 141742418 },
		{ nama = "8-Bit Tabby Cat", id = 10159617728 },
		{ nama = "Silver King of the Night", id = 439945661 },
		{ nama = "Gold King of the Night", id = 439945864 },
		{ nama = "Black Iron King of the Night", id = 439946249 },
		{ nama = "Green Queen of the Night", id = 553970961 },
		{ nama = "Blue Queen of the Night", id = 553970606 },
		{ nama = "Purple Queen of the Night", id = 553971858 },
		{ nama = "Pink Queen of the Night", id = 553971558 },
		{ nama = "Silver Emperor of the Night", id = 878899787 },
	}
	local MAKS = 10 -- batas item per pemain agar tidak lag
	local DASAR = { 4, 4.5, 8, 8.5 } -- kapasitas 48 item
	local atur = {} -- [nomor item] = posisi, rotasi, ukuran (hanya item sendiri)
	local asal = setmetatable({}, { __mode = "k" }) -- nilai asli tiap aksesori

	local function nilaiAtur(i)
		atur[i] = atur[i] or { x = 0, y = 0, z = 0, rx = 0, ry = 0, rz = 0, skala = 1 }
		return atur[i]
	end

	local function terapkan(i, acc)
		local handle = acc and acc:FindFirstChild("Handle")
		local w = handle and handle:FindFirstChildOfClass("Weld")
		if not w then
			return
		end
		local mesh = handle:FindFirstChildOfClass("SpecialMesh")
		local a = asal[acc]
		if not a then
			a = { C0 = w.C0, C1 = w.C1, ukuran = handle.Size, skala = mesh and mesh.Scale, geser = mesh and mesh.Offset }
			asal[acc] = a
		end
		local v = nilaiAtur(i)
		if mesh then
			mesh.Scale, mesh.Offset = a.skala * v.skala, a.geser * v.skala
		else
			handle.Size = a.ukuran * v.skala
		end
		w.C0 = a.C0
			* CFrame.new(v.x, v.y, v.z)
			* CFrame.Angles(math.rad(v.rx), math.rad(v.ry), math.rad(v.rz))
		w.C1 = (a.C1 - a.C1.Position) + a.C1.Position * v.skala
	end
	local pilihan, jalan = 0, true -- pilihan = bitmask item yang dipakai
	local sinyal, sinyalUntuk, sinyalIsi = {}, nil, nil
	local terpasang, cache, tombol = {}, {}, {}
	local status

	local function animatorDari(p)
		local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		return hum and hum:FindFirstChildOfClass("Animator"), hum
	end

	local function matikanSinyal()
		for _, t in ipairs(sinyal) do
			pcall(function()
				t:Stop(0)
			end)
		end
		table.clear(sinyal)
		sinyalUntuk, sinyalIsi = nil, nil
	end

	local function jumlah(mask)
		local n = 0
		while mask > 0 do
			n = n + mask % 2
			mask = math.floor(mask / 2)
		end
		return n
	end

	local function kirim()
		local animator, hum = animatorDari(player)
		if pilihan == 0 or not animator then
			matikanSinyal()
			return
		end
		if sinyalUntuk == animator and sinyalIsi == pilihan and sinyal[1] and sinyal[1].IsPlaying then
			return
		end
		matikanSinyal()
		local daftar = hum.RigType == Enum.HumanoidRigType.R15 and { "507765000", "507767968", "507765644", "507766666" }
			or { "125750702", "180436148", "180435792", "129967478" }
		-- pilihan dipecah 4 potongan @12 bit, tiap potongan punya rentang sendiri
		local sisa = pilihan
		for i, dasar in ipairs(DASAR) do
			local potong = sisa % 4096
			sisa = math.floor(sisa / 4096)
			if potong > 0 then
				local a = Instance.new("Animation")
				a.AnimationId = "rbxassetid://" .. daftar[i]
				local t = animator:LoadAnimation(a)
				t.Priority = Enum.AnimationPriority.Core
				t.Looped = true
				t:Play(0, 0.001, dasar + potong * 1e-4)
				table.insert(sinyal, t)
			end
		end
		sinyalUntuk, sinyalIsi = animator, pilihan
	end

	local function baca(p)
		local animator = animatorDari(p)
		if not animator then
			return 0
		end
		local potongan = {}
		for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
			for i, dasar in ipairs(DASAR) do
				local n = math.floor((t.Speed - dasar) * 10000 + 0.5)
				if n >= 1 and n <= 4095 and math.abs(t.Speed - (dasar + n * 1e-4)) < 3e-6 then
					potongan[i] = n
				end
			end
		end
		local mask = 0
		for i = 1, #DASAR do
			mask = mask + (potongan[i] or 0) * 4096 ^ (i - 1)
		end
		if mask < 2 ^ #ITEM and jumlah(mask) <= MAKS then
			return mask
		end
		return 0
	end

	local function ambil(id)
		if cache[id] == nil then
			local ok, hasil = pcall(function()
				return game:GetObjects("rbxassetid://" .. id)[1]
			end)
			if not ok or not hasil then
				ok, hasil = pcall(function()
					return InsertService:LoadLocalAsset("rbxassetid://" .. id)
				end)
			end
			local acc = ok and hasil
				and (hasil:IsA("Accessory") and hasil or hasil:FindFirstChildWhichIsA("Accessory", true))
			cache[id] = acc or false -- gagal tidak dicoba terus-menerus
		end
		return cache[id]
	end

	local function pasang(char, asli)
		local acc = asli:Clone()
		local handle = acc:FindFirstChild("Handle")
		local head = char:FindFirstChild("Head")
		if not (handle and head) then
			return nil
		end
		acc:SetAttribute("DoyLarp", true)
		for _, o in ipairs(acc:GetDescendants()) do
			if o:IsA("BaseScript") or o:IsA("Weld") then
				o:Destroy()
			end
		end
		local a0 = handle:FindFirstChildOfClass("Attachment")
		local induk, a1 = head, nil
		for _, bagian in ipairs(char:GetChildren()) do
			local a = a0 and bagian:IsA("BasePart") and bagian:FindFirstChild(a0.Name)
			if a then
				induk, a1 = bagian, a
				break
			end
		end
		handle.Anchored, handle.CanCollide, handle.CanTouch, handle.Massless = false, false, false, true
		handle.CFrame = induk.CFrame
		local w = Instance.new("Weld")
		w.Part0, w.Part1 = induk, handle
		w.C0 = a1 and a1.CFrame or CFrame.new(0, 0.5, 0)
		w.C1 = a1 and a0.CFrame or acc.AttachmentPoint
		w.Parent = handle
		acc.Parent = char
		return acc
	end

	local function lepas(p)
		local d = terpasang[p]
		terpasang[p] = nil
		if d then
			for _, acc in pairs(d.item) do
				acc:Destroy()
			end
		end
	end

	local function perbarui()
		for p in pairs(terpasang) do
			if not p.Parent then
				lepas(p)
			end
		end
		for _, p in ipairs(Players:GetPlayers()) do
			local char = p.Character
			local mau = p == player and pilihan or baca(p)
			local d = terpasang[p]
			if d and d.char ~= char then
				lepas(p)
				d = nil
			end
			if char and char:FindFirstChild("Head") and (d or mau > 0) then
				d = d or { char = char, item = {} }
				terpasang[p] = d
				for i, it in ipairs(ITEM) do
					local perlu = math.floor(mau / 2 ^ (i - 1)) % 2 == 1
					if perlu and (not d.item[i] or d.item[i].Parent ~= char) then
						local asli = ambil(it.id)
						d.item[i] = asli and jalan and pasang(char, asli) or nil
						if p == player and d.item[i] then
							terapkan(i, d.item[i])
						end
						if p == player and status then
							status.Text = d.item[i] and (it.nama .. " dipakai.") or (it.nama .. " gagal dimuat.")
						end
					elseif not perlu and d.item[i] then
						d.item[i]:Destroy()
						d.item[i] = nil
					end
				end
			end
		end
	end

	task.spawn(function()
		while jalan do
			pcall(kirim)
			pcall(perbarui)
			task.wait(1)
		end
	end)

	local sk = UI.seksi(HAL.larp, "Item Limited")
	status = UI.catatan(sk, "Hanya kosmetik, maksimal " .. MAKS .. " item. Terlihat oleh sesama pengguna script.")

	local function segarkanTombol()
		for i, b in ipairs(tombol) do
			local aktifItem = math.floor(pilihan / 2 ^ (i - 1)) % 2 == 1
			b.Text = (aktifItem and "✓  " or "") .. ITEM[i].nama
			b.BackgroundColor3 = aktifItem and C.aksen or C.input
		end
	end

	for i, it in ipairs(ITEM) do
		local b = UI.tombol(sk, it.nama, C.input, 0, 32)
		b.Size = UDim2.new(1, 0, 0, 32)
		UI.tambah(sk, b)
		tombol[i] = b
		b.MouseButton1Click:Connect(function()
			local nilai = 2 ^ (i - 1)
			local aktifItem = math.floor(pilihan / nilai) % 2 == 1
			if not aktifItem and jumlah(pilihan) >= MAKS then
				status.Text = "Maksimal " .. MAKS .. " item. Lepas salah satu dulu."
				return
			end
			pilihan = aktifItem and pilihan - nilai or pilihan + nilai
			cache[it.id] = cache[it.id] or nil -- coba muat ulang jika sebelumnya gagal
			segarkanTombol()
		end)
	end

	local tLepas = UI.tombol(sk, "Lepas semua", C.merah, 160, 32)
	UI.tambah(sk, tLepas)
	tLepas.MouseButton1Click:Connect(function()
		pilihan = 0
		segarkanTombol()
		status.Text = "Semua item dilepas."
	end)

	-- PANEL ATUR: geser, putar, perbesar (dibatasi agar tetap wajar)
	local panel = UI.seksi(HAL.larp, "Atur Item")
	local dipilih = nil
	local tPilih = UI.tombol(panel, "Pilih item yang dipakai ▸", C.input, 0, 32)
	tPilih.Size = UDim2.new(1, 0, 0, 32)
	UI.tambah(panel, tPilih)

	local BARIS = {
		{ k = "x", nama = "Geser kiri/kanan", langkah = 0.1, min = -2, max = 2 },
		{ k = "y", nama = "Geser atas/bawah", langkah = 0.1, min = -2, max = 2 },
		{ k = "z", nama = "Geser depan/belakang", langkah = 0.1, min = -2, max = 2 },
		{ k = "rx", nama = "Rotasi X", langkah = 15, min = -180, max = 180 },
		{ k = "ry", nama = "Rotasi Y", langkah = 15, min = -180, max = 180 },
		{ k = "rz", nama = "Rotasi Z", langkah = 15, min = -180, max = 180 },
		{ k = "skala", nama = "Ukuran", langkah = 0.1, min = 0.5, max = 2 },
	}
	local angka = {}

	local function segarkanPanel()
		tPilih.Text = dipilih and (ITEM[dipilih].nama .. " ▸") or "Pilih item yang dipakai ▸"
		for _, r in ipairs(BARIS) do
			local v = dipilih and nilaiAtur(dipilih)[r.k]
			angka[r.k].Text = r.nama .. ": " .. (v and string.format("%g", v) or "-")
		end
	end

	local function pakaiUlang()
		local d = terpasang[player]
		if dipilih and d and d.item[dipilih] then
			terapkan(dipilih, d.item[dipilih])
		end
		segarkanPanel()
	end

	for _, r in ipairs(BARIS) do
		local baris = Instance.new("Frame")
		baris.Size = UDim2.new(1, 0, 0, 30)
		baris.BackgroundTransparency = 1
		UI.tambah(panel, baris)
		local lbl = UI.label(baris, "", 12, C.teks)
		lbl.Size = UDim2.new(1, -92, 1, 0)
		angka[r.k] = lbl
		for n, arah in ipairs({ -1, 1 }) do
			local b = UI.tombol(baris, arah < 0 and "−" or "+", C.input, 40, 30)
			b.Position = UDim2.new(1, n == 1 and -86 or -42, 0, 0)
			b.MouseButton1Click:Connect(function()
				if not dipilih then
					status.Text = "Pilih item dulu di panel Atur Item."
					return
				end
				local v = nilaiAtur(dipilih)
				local baru = math.floor((v[r.k] + arah * r.langkah) * 100 + 0.5) / 100
				v[r.k] = math.clamp(baru, r.min, r.max)
				pakaiUlang()
			end)
		end
	end

	-- klik berulang untuk berpindah di antara item yang sedang dipakai
	tPilih.MouseButton1Click:Connect(function()
		for langkah = 1, #ITEM do
			local i = ((dipilih or 0) + langkah - 1) % #ITEM + 1
			if math.floor(pilihan / 2 ^ (i - 1)) % 2 == 1 then
				dipilih = i
				segarkanPanel()
				return
			end
		end
		dipilih = nil
		segarkanPanel()
		status.Text = "Pakai item dulu, baru bisa diatur."
	end)

	local tReset = UI.tombol(panel, "Reset item ini", C.merah, 160, 32)
	UI.tambah(panel, tReset)
	tReset.MouseButton1Click:Connect(function()
		if dipilih then
			atur[dipilih] = nil
			pakaiUlang()
		end
	end)
	UI.catatan(panel, "Pengaturan ini hanya terlihat di layarmu.")
	segarkanPanel()

	function UI.bersihkanLarp()
		jalan = false
		pilihan = 0
		matikanSinyal()
		for p in pairs(terpasang) do
			lepas(p)
		end
	end
end)()

----------------------------------------------------------------
-- MUSIK (hanya terdengar di perangkat sendiri)
----------------------------------------------------------------
;(function()
	local Http = game:GetService("HttpService")
	local BERKAS = "DoyProject_musik.json"
	local daftar = {} -- { judul, sumber }  sumber = ID audio Roblox atau link mp3
	pcall(function()
		if isfile and isfile(BERKAS) then
			daftar = Http:JSONDecode(readfile(BERKAS))
		end
	end)
	local function simpan()
		pcall(function()
			writefile(BERKAS, Http:JSONEncode(daftar))
		end)
	end

	local lagu = Instance.new("Sound")
	lagu.Name = "DoyMusik"
	lagu.Volume = 0.5
	lagu.Parent = game:GetService("SoundService")

	local kini, acak, ulang, jalan, nomor = 0, false, false, true, 0
	local judul, waktu, isiBar, tMain, gambarDaftar

	local function idAudio(sumber)
		if sumber:match("^https?://") then
			assert(getcustomasset and writefile, "executor ini tidak mendukung link mp3")
			local data = game:HttpGet(sumber)
			local nama = "DoyProject_lagu_" .. #data .. ".mp3"
			writefile(nama, data)
			return getcustomasset(nama)
		end
		return "rbxassetid://" .. sumber
	end

	local function putar(i)
		local l = daftar[i]
		if not l then
			return
		end
		kini = i
		nomor += 1
		local punyaku = nomor
		lagu:Stop()
		judul.Text = "Memuat: " .. l.judul
		gambarDaftar()
		task.spawn(function()
			local ok, aset = pcall(idAudio, l.sumber)
			if punyaku ~= nomor or not jalan then
				return
			end
			if not ok then
				judul.Text = "Gagal memuat: " .. l.judul
				return
			end
			lagu.SoundId = aset
			lagu.TimePosition = 0
			lagu:Play()
			judul.Text = l.judul
			tMain.Text = "Jeda"
		end)
	end

	local function geser(arah)
		if #daftar == 0 then
			return
		end
		if acak and #daftar > 1 then
			local i = math.random(#daftar - 1)
			putar(i >= kini and i + 1 or i)
		else
			putar((kini - 1 + arah) % #daftar + 1)
		end
	end

	local function tombol(induk, teks, warna)
		local b = UI.tombol(induk, teks, warna or C.input, 200, 32)
		b.Size = UDim2.new(1, 0, 0, 32)
		UI.tambah(induk, b)
		return b
	end

	-- sedang diputar
	local sk = UI.seksi(HAL.musik, "Sedang diputar")
	judul = UI.catatan(sk, "Belum ada lagu.")
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, 0, 0, 6)
	bar.BackgroundColor3 = C.input
	bar.BorderSizePixel = 0
	UI.tambah(sk, bar)
	isiBar = Instance.new("Frame")
	isiBar.Size = UDim2.new(0, 0, 1, 0)
	isiBar.BackgroundColor3 = C.hijau
	isiBar.BorderSizePixel = 0
	isiBar.Parent = bar
	waktu = UI.catatan(sk, "0:00 / 0:00")
	tMain = tombol(sk, "Putar", C.aksen)
	local tMundur = tombol(sk, "Sebelumnya")
	local tMaju = tombol(sk, "Berikutnya")
	UI.switch(sk, "Acak", false, function(v)
		acak = v
	end, C.hijau)
	UI.switch(sk, "Ulangi lagu", false, function(v)
		ulang = v
	end, C.hijau)
	UI.barisGeser(sk, "Volume", 50, 0, 100, "%", function(v)
		lagu.Volume = v / 100
	end)

	tMain.MouseButton1Click:Connect(function()
		if lagu.IsPlaying then
			lagu:Pause()
			tMain.Text = "Putar"
		elseif lagu.IsPaused then
			lagu:Resume()
			tMain.Text = "Jeda"
		else
			putar(math.max(kini, 1))
		end
	end)
	tMundur.MouseButton1Click:Connect(function()
		geser(-1)
	end)
	tMaju.MouseButton1Click:Connect(function()
		geser(1)
	end)
	lagu.Ended:Connect(function()
		if ulang then
			putar(kini)
		else
			geser(1)
		end
	end)

	local function tambahLagu(nama, sumber)
		table.insert(daftar, { judul = nama, sumber = sumber })
		simpan()
		gambarDaftar()
	end

	-- cari di katalog audio Roblox
	local skC = UI.seksi(HAL.musik, "Cari lagu")
	local kotakCari = UI.input(skC, "", "Judul atau artis")
	kotakCari.Size = UDim2.new(1, 0, 0, 34)
	UI.tambah(skC, kotakCari)
	local tCari = tombol(skC, "Cari", C.aksen)
	local infoCari = UI.catatan(skC, "Tekan hasil untuk menambahkan ke playlist.")
	local hasil = {}
	tCari.MouseButton1Click:Connect(function()
		infoCari.Text = "Mencari..."
		task.spawn(function()
			local ok, isi = pcall(function()
				local q = Instance.new("AudioSearchParams")
				q.SearchKeyword = kotakCari.Text
				return game:GetService("AssetService"):SearchAudio(q):GetCurrentPage()
			end)
			for _, b in ipairs(hasil) do
				b:Destroy()
			end
			table.clear(hasil)
			if not ok then
				infoCari.Text = "Pencarian tidak didukung di sini. Tambahkan lewat ID."
				return
			end
			infoCari.Text = #isi == 0 and "Tidak ada hasil." or "Tekan hasil untuk menambahkan ke playlist."
			for i = 1, math.min(#isi, 10) do
				local a = isi[i]
				local nama = tostring(a.Title) .. " - " .. tostring(a.Artist or "?")
				local b = tombol(skC, "+ " .. nama)
				b.TextTruncate = Enum.TextTruncate.AtEnd
				b.MouseButton1Click:Connect(function()
					tambahLagu(nama, tostring(a.Id))
					putar(#daftar)
				end)
				hasil[i] = b
			end
		end)
	end)

	-- tambah manual
	local skT = UI.seksi(HAL.musik, "Tambah lagu")
	local kotakNama = UI.input(skT, "", "Judul lagu")
	kotakNama.Size = UDim2.new(1, 0, 0, 34)
	UI.tambah(skT, kotakNama)
	local kotakSumber = UI.input(skT, "", "ID audio Roblox atau link .mp3")
	kotakSumber.Size = UDim2.new(1, 0, 0, 34)
	UI.tambah(skT, kotakSumber)
	local tTambah = tombol(skT, "Tambahkan", C.aksen)
	tTambah.MouseButton1Click:Connect(function()
		local sumber = kotakSumber.Text:match("^%s*(.-)%s*$")
		if not (sumber:match("^%d+$") or sumber:match("^https?://")) then
			kotakSumber.Text = ""
			return
		end
		tambahLagu(kotakNama.Text ~= "" and kotakNama.Text or sumber, sumber)
		kotakNama.Text, kotakSumber.Text = "", ""
	end)

	-- playlist
	local skP = UI.seksi(HAL.musik, "Playlist")
	local tHapus = tombol(skP, "Hapus lagu yang dipilih")
	local baris = {}
	function gambarDaftar()
		for _, b in ipairs(baris) do
			b:Destroy()
		end
		table.clear(baris)
		for i, l in ipairs(daftar) do
			local b = tombol(skP, l.judul, i == kini and C.hijau or C.input)
			b.TextTruncate = Enum.TextTruncate.AtEnd
			b.MouseButton1Click:Connect(function()
				putar(i)
			end)
			baris[i] = b
		end
	end
	tHapus.MouseButton1Click:Connect(function()
		if daftar[kini] then
			table.remove(daftar, kini)
			kini = 0
			nomor += 1
			lagu:Stop()
			judul.Text = "Belum ada lagu."
			tMain.Text = "Putar"
			simpan()
			gambarDaftar()
		end
	end)
	gambarDaftar()

	local function menit(t)
		return string.format("%d:%02d", math.floor(t / 60), math.floor(t % 60))
	end
	task.spawn(function()
		while jalan do
			local panjang = lagu.TimeLength
			isiBar.Size = UDim2.new(panjang > 0 and math.clamp(lagu.TimePosition / panjang, 0, 1) or 0, 0, 1, 0)
			waktu.Text = menit(lagu.TimePosition) .. " / " .. menit(panjang)
			task.wait(0.25)
		end
	end)

	function UI.bersihkanMusik()
		jalan = false
		lagu:Destroy()
	end
end)()

----------------------------------------------------------------
-- SPOTIFY REMOTE (mengendalikan aplikasi Spotify milik sendiri)
-- Token hanya disimpan di memori, tidak ditulis ke file.
----------------------------------------------------------------
;(function()
	local Http = game:GetService("HttpService")
	local minta = request or http_request or (syn and syn.request)
	local token, jalan, bermain = nil, true, false

	local sk = UI.seksi(HAL.musik, "Spotify Remote")
	local info = UI.catatan(sk, "Tempel access token Spotify (butuh Premium).")
	local kotak = UI.input(sk, "", "Access token")
	kotak.Size = UDim2.new(1, 0, 0, 34)
	UI.tambah(sk, kotak)

	local function tombol(teks, warna)
		local b = UI.tombol(sk, teks, warna or C.input, 200, 32)
		b.Size = UDim2.new(1, 0, 0, 32)
		UI.tambah(sk, b)
		return b
	end
	local tSambung = tombol("Sambungkan", C.hijau)
	local tMain = tombol("Putar / Jeda")
	local tMundur = tombol("Sebelumnya")
	local tMaju = tombol("Berikutnya")
	local tPutus = tombol("Putuskan")

	local function api(metode, jalur)
		if not token then
			info.Text = "Belum tersambung."
			return
		end
		if not minta then
			info.Text = "Executor ini tidak mendukung request()."
			return
		end
		local ok, res = pcall(minta, {
			Url = "https://api.spotify.com/v1/me/player" .. jalur,
			Method = metode,
			Headers = { Authorization = "Bearer " .. token },
			Body = metode ~= "GET" and "" or nil,
		})
		if not ok then
			info.Text = "Gagal menghubungi Spotify."
			return
		end
		local kode = res.StatusCode
		if kode == 401 then
			token = nil
			info.Text = "Token kedaluwarsa. Tempel token baru."
		elseif kode == 403 then
			info.Text = "Ditolak Spotify (cek Premium dan izin token)."
		elseif kode == 404 then
			info.Text = "Buka Spotify dan putar lagu dulu di HP/PC."
		elseif kode == 429 then
			info.Text = "Terlalu sering. Tunggu sebentar."
		elseif kode >= 400 then
			info.Text = "Error Spotify " .. kode
		else
			return res
		end
	end

	local function segarkan()
		local res = api("GET", "/currently-playing")
		if not res then
			return
		end
		if res.StatusCode == 204 or res.Body == "" then
			bermain = false
			info.Text = "Tidak ada lagu yang diputar."
			return
		end
		local ok, data = pcall(Http.JSONDecode, Http, res.Body)
		if ok and data.item then
			bermain = data.is_playing
			local artis = data.item.artists and data.item.artists[1]
			info.Text = (bermain and "▶ " or "⏸ ") .. data.item.name .. (artis and (" - " .. artis.name) or "")
		end
	end

	local function perintah(metode, jalur)
		task.spawn(function()
			if api(metode, jalur) then
				task.wait(0.6)
				segarkan()
			end
		end)
	end

	tSambung.MouseButton1Click:Connect(function()
		local isi = kotak.Text:gsub("%s", "")
		if isi ~= "" then
			token = isi
			kotak.Text = "" -- jangan tampilkan token di layar
			task.spawn(segarkan)
		end
	end)
	tMain.MouseButton1Click:Connect(function()
		perintah("PUT", bermain and "/pause" or "/play")
	end)
	tMundur.MouseButton1Click:Connect(function()
		perintah("POST", "/previous")
	end)
	tMaju.MouseButton1Click:Connect(function()
		perintah("POST", "/next")
	end)
	tPutus.MouseButton1Click:Connect(function()
		token = nil
		info.Text = "Sambungan diputus."
	end)

	task.spawn(function()
		while jalan do
			task.wait(5)
			if token and jalan then
				pcall(segarkan)
			end
		end
	end)

	function UI.bersihkanSpotify()
		jalan, token = false, nil
	end
end)()

----------------------------------------------------------------
-- PREVIEW EMOTE & ANIMASI (salinan avatar di samping jendela utama)
----------------------------------------------------------------
;(function()
	local CYAN = C.aksen2
	local LEBAR = 300
	local dipilih, boneka, nomor = nil, nil, 0 -- dipilih: "emote" atau "anim"

	local panel = Instance.new("Frame")
	panel.Name = "PreviewEmote"
	panel.Size = UDim2.fromOffset(LEBAR, main.AbsoluteSize.Y)
	panel.BackgroundColor3 = C.bg
	panel.BackgroundTransparency = 0.25
	panel.Visible = false
	panel.Active = true
	panel.ZIndex = 20
	panel.Parent = gui
	Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)
	local tepi = Instance.new("UIStroke")
	tepi.Color = CYAN
	tepi.Transparency = 0.3
	tepi.Parent = panel

	local function teks(isi, y, warna)
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Position = UDim2.new(0, 8, 0, y)
		t.Size = UDim2.new(1, -44, 0, 24)
		t.Text = isi
		t.TextSize = 12
		t.Font = Enum.Font.BuilderSansBold
		t.TextColor3 = warna
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextTruncate = Enum.TextTruncate.AtEnd
		t.ZIndex = 23
		t.Parent = panel
		return t
	end
	local judul = teks("", 8, C.teks)
	local status = teks("", 0, C.teks)
	status.Position = UDim2.new(0, 8, 1, -28)

	local tutup = Instance.new("TextButton")
	tutup.Size = UDim2.fromOffset(28, 28)
	tutup.Position = UDim2.new(1, -34, 0, 6)
	tutup.BackgroundColor3 = C.merah
	tutup.Text = "X"
	tutup.TextColor3 = Color3.new(1, 1, 1)
	tutup.TextSize = 15
	tutup.Font = Enum.Font.BuilderSansExtraBold
	Instance.new("UICorner", tutup).CornerRadius = UDim.new(1, 0)
	tutup.ZIndex = 23
	tutup.Parent = panel

	local layar = Instance.new("ViewportFrame")
	layar.Position = UDim2.fromOffset(6, 40)
	layar.Size = UDim2.new(1, -12, 1, -72)
	layar.BackgroundTransparency = 1
	layar.Ambient = Color3.fromRGB(170, 170, 170)
	layar.LightColor = Color3.new(1, 1, 1)
	layar.ZIndex = 21
	layar.Parent = panel
	local dunia = Instance.new("WorldModel")
	dunia.Parent = layar
	local kamera = Instance.new("Camera")
	kamera.FieldOfView = 40
	kamera.CFrame = CFrame.lookAt(Vector3.new(0, 1, 13), Vector3.new(0, 0, 0))
	kamera.Parent = layar
	layar.CurrentCamera = kamera

	local function hapus()
		if boneka then
			boneka:Destroy()
			boneka = nil
		end
	end

	local function buatBoneka()
		local char = player.Character
		if not char then
			return nil
		end
		local lama = char.Archivable
		char.Archivable = true
		local b = char:Clone()
		char.Archivable = lama
		if not b then
			return nil
		end
		for _, o in ipairs(b:GetDescendants()) do
			if o:IsA("BaseScript") or o:IsA("Sound") or o:IsA("Tool") or o:IsA("ForceField")
				or o:IsA("BillboardGui") then
				o:Destroy()
			elseif o:IsA("BasePart") then
				o.Anchored = o.Name == "HumanoidRootPart"
			end
		end
		local hum = b:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
		return b
	end

	-- pasang salinan avatar baru ke panel, kembalikan animator-nya
	local function siapkan()
		hapus()
		boneka = buatBoneka()
		local hum = boneka and boneka:FindFirstChildOfClass("Humanoid")
		if not hum then
			status.Text = "Preview tidak tersedia."
			return nil
		end
		boneka:PivotTo(CFrame.new())
		boneka.Parent = dunia
		return hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum), hum
	end

	local function muatTrek(animator, id)
		local ok, t = pcall(function()
			local a = Instance.new("Animation")
			a.AnimationId = id
			local trek = animator:LoadAnimation(a)
			trek.Looped = true
			trek:Play(0.2)
			return trek
		end)
		return ok and t or nil
	end

	local function mulai(jenis, nama)
		dipilih = jenis
		nomor += 1
		judul.Text = nama
		status.Text = "Memuat..."
		hapus()
		return nomor
	end

	function UI.previewEmote(e)
		if not e or e.kosong then
			return
		end
		local ini = mulai("emote", e.nama)
		task.spawn(function()
			local animId = e.animId or (e.assetId and resolveAnimId(e.assetId))
			if ini ~= nomor then
				return
			end
			local animator, hum = siapkan()
			if not animator then
				return
			end
			local ok = animId and muatTrek(animator, animId)
			if hum.RigType ~= Enum.HumanoidRigType.R15 then
				status.Text = "Preview butuh avatar R15."
			else
				status.Text = ok and "Preview emote" or "Animasi tidak bisa dimuat."
			end
		end)
	end

	local URUTAN = {
		{ "idle", "Diam" }, { "walk", "Jalan" }, { "run", "Lari" }, { "jump", "Lompat" },
		{ "fall", "Jatuh" }, { "climb", "Panjat" }, { "swim", "Renang" }, { "swimidle", "Mengapung" },
	}

	function UI.previewAnim(item)
		local ini = mulai("anim", item.nama)
		task.spawn(function()
			local paket = Anim.muat(item.id)
			if ini ~= nomor then
				return
			end
			if not paket then
				status.Text = "Paket tidak bisa dimuat."
				return
			end
			local animator, hum = siapkan()
			if not animator then
				return
			end
			if hum.RigType ~= Enum.HumanoidRigType.R15 then
				status.Text = "Preview butuh avatar R15."
				return
			end
			local daftar = {}
			for _, u in ipairs(URUTAN) do
				local id = paket[u[1]]
				if u[1] == "idle" then
					id = paket.idle[1]
				end
				if id then
					table.insert(daftar, { nama = u[2], id = id })
				end
			end
			-- putar bergantian selama paket ini masih dipilih
			local i, trek = 0, nil
			while ini == nomor and #daftar > 0 do
				i = i % #daftar + 1
				if trek then
					trek:Stop(0.2)
				end
				trek = muatTrek(animator, daftar[i].id)
				status.Text = daftar[i].nama .. "  (" .. i .. "/" .. #daftar .. ")"
				task.wait(3)
			end
		end)
	end

	tutup.MouseButton1Click:Connect(function()
		dipilih = nil
		nomor += 1
		hapus()
	end)

	-- ikuti posisi jendela utama
	local kon = RunService.RenderStepped:Connect(function()
		local tampak = main.Visible
			and ((dipilih == "emote" and HAL.emote.Visible) or (dipilih == "anim" and HAL.animasi.Visible))
		panel.Visible = tampak
		if not tampak then
			return
		end
		local pos = main.AbsolutePosition - gui.AbsolutePosition
		local layarW = gui.AbsoluteSize.X
		local x = pos.X + main.AbsoluteSize.X + 10
		if x + LEBAR > layarW then
			-- tidak muat di kanan: pindah ke kiri, atau menempel di tepi layar
			x = pos.X - LEBAR - 10
			if x < 0 then
				x = layarW - LEBAR - 4
			end
		end
		panel.Position = UDim2.fromOffset(x, pos.Y)
		panel.Size = UDim2.fromOffset(LEBAR, main.AbsoluteSize.Y) -- setinggi jendela utama
		if boneka and boneka.Parent then
			-- menghadap kamera sambil berayun pelan
			boneka:PivotTo(CFrame.Angles(0, math.pi + math.sin(os.clock() * 0.5) * 0.6, 0))
		end
	end)

	function UI.bersihkanPreview()
		kon:Disconnect()
		hapus()
		panel:Destroy()
	end
end)()

----------------------------------------------------------------
-- TARIK PENGGUNA (khusus owner)
-- Owner menyalakan penanda animasi; pengguna lain membacanya, lalu
-- langsung memindahkan karakternya sendiri ke posisi owner.
----------------------------------------------------------------
-- Sinyal hanya sah bila animasinya DAN kecepatannya cocok. Kecepatan saja
-- tidak cukup: animasi jalan/lari pemain biasa bisa melewati angka yang sama.
function UI.adaSinyal(animator, idR15, idR6, kode)
	for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
		local id = t.Animation and string.match(t.Animation.AnimationId, "%d+")
		if (id == idR15 or id == idR6) and math.abs(t.Speed - kode) < 0.0001 then
			return true
		end
	end
	return false
end

do
	local KODE_TARIK = 0.0173
	local jalan, tadiAktif = true, false
	local sinyal, kotak = nil, nil

	-- Kode kecepatan khusus untuk menarik satu pemain tertentu
	local function kodeUntuk(p)
		return 2 + (p.UserId % 997) * 0.001
	end

	local function tutupKotak()
		if kotak then
			kotak:Destroy()
			kotak = nil
		end
	end

	local function animatorDari(p)
		local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		return hum and hum:FindFirstChildOfClass("Animator"), hum
	end

	local function pindahKe(owner)
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local tujuan = owner.Character and owner.Character:FindFirstChild("HumanoidRootPart")
		if not (hum and tujuan) or hum.Health <= 0 then
			return
		end
		if UI.hentikanTempel then
			UI.hentikanTempel()
		end
		if hum.SeatPart then
			hum.Sit = false
			task.wait(0.1)
		end
		-- disebar melingkar agar tidak menumpuk
		local sudut = math.random() * math.pi * 2
		char:PivotTo(tujuan.CFrame * CFrame.new(math.cos(sudut) * 5, 0, math.sin(sudut) * 5))
	end

	-- Pemberitahuan singkat agar pengguna tahu kenapa karakternya berpindah
	local function beriTahu(owner)
		tutupKotak()
		local l = UI.label(gui, "Kamu ditarik oleh " .. owner.DisplayName .. " (owner)", 13, C.teks, Enum.Font.BuilderSansBold)
		l.Size = UDim2.fromOffset(260, 34)
		l.Position = UDim2.new(0.5, -130, 0, 70)
		l.BackgroundColor3 = C.side
		l.BackgroundTransparency = 0.1
		l.TextXAlignment = Enum.TextXAlignment.Center
		l.TextWrapped = true
		l.ZIndex = 60
		Instance.new("UICorner", l).CornerRadius = UDim.new(0, 10)
		kotak = l
		task.delay(4, function()
			if kotak == l then
				tutupKotak()
			end
		end)
	end

	-- Pengguna biasa: pantau panggilan dari akun owner saja
	if not WL.owner then
		task.spawn(function()
			while jalan do
				pcall(function()
					local owner, aktifTarik = nil, false
					for _, p in ipairs(Players:GetPlayers()) do
						if string.lower(p.Name) == string.lower(WL.OWNER) then
							owner = p
						end
					end
					local animator = owner and animatorDari(owner)
					if animator then
						aktifTarik = UI.adaSinyal(animator, "507770453", "128853357", KODE_TARIK)
							or UI.adaSinyal(animator, "507770453", "128853357", kodeUntuk(player))
					end
					if aktifTarik and not tadiAktif then
						beriTahu(owner)
						task.spawn(pindahKe, owner)
					end
					tadiAktif = aktifTarik
				end)
				task.wait(0.3)
			end
		end)

	else
		local sk = UI.seksi(HAL.owner, "Tarik pengguna")
		local btn = UI.tombol(sk, "Tarik semua pengguna ke sini", C.hijau, 0, 34)
		btn.Size = UDim2.new(1, 0, 0, 34)
		UI.tambah(sk, btn)
		UI.catatan(sk, "Pengguna script di server ini langsung ditarik ke posisimu.")
		local function panggil(kode, tombol, teksAsli)
			if sinyal then
				return -- panggilan sebelumnya masih berjalan
			end
			local animator, hum = animatorDari(player)
			if not animator then
				return
			end
			local a = Instance.new("Animation")
			a.AnimationId = hum.RigType == Enum.HumanoidRigType.R15 and "rbxassetid://507770453"
				or "rbxassetid://128853357"
			sinyal = animator:LoadAnimation(a)
			sinyal.Priority = Enum.AnimationPriority.Core
			sinyal.Looped = true
			sinyal:Play(0, 0.001, kode)
			tombol.Text = "Memanggil..."
			task.delay(3, function()
				if sinyal then
					sinyal:Stop(0)
					sinyal = nil
				end
				if tombol.Parent then
					tombol.Text = teksAsli
				end
			end)
		end

		btn.MouseButton1Click:Connect(function()
			panggil(KODE_TARIK, btn, "Tarik semua pengguna ke sini")
		end)

		-- Daftar pengguna script di server, masing-masing dengan tombol Tarik
		local daftar = Instance.new("Frame")
		daftar.Size = UDim2.new(1, 0, 0, 0)
		daftar.AutomaticSize = Enum.AutomaticSize.Y
		daftar.BackgroundTransparency = 1
		local susun = Instance.new("UIListLayout")
		susun.Padding = UDim.new(0, 6)
		susun.SortOrder = Enum.SortOrder.Name
		susun.Parent = daftar
		UI.tambah(sk, daftar)

		local function pakaiScript(p)
			local animator = animatorDari(p)
			if animator then
				for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
					if math.abs(t.Speed - 0.0137) < 0.0005 then
						return true
					end
				end
			end
			return false
		end

		local kunciLama = nil
		local function segarkan()
			local pengguna, kunci = {}, ""
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= player and pakaiScript(p) then
					table.insert(pengguna, p)
					kunci ..= p.UserId .. ","
				end
			end
			if kunci == kunciLama then
				return
			end
			kunciLama = kunci

			for _, c in ipairs(daftar:GetChildren()) do
				if c:IsA("GuiObject") then
					c:Destroy()
				end
			end

			if #pengguna == 0 then
				local kosong = UI.label(daftar, "Belum ada pengguna script terdeteksi.", 12, C.redup)
				kosong.Size = UDim2.new(1, 0, 0, 24)
				return
			end

			for _, p in ipairs(pengguna) do
				local baris = Instance.new("Frame")
				baris.Name = string.lower(p.DisplayName)
				baris.Size = UDim2.new(1, 0, 0, 48)
				baris.BackgroundColor3 = C.kartuItem
				baris.BorderSizePixel = 0
				baris.Parent = daftar
				Instance.new("UICorner", baris).CornerRadius = UDim.new(0, 10)

				local foto = Instance.new("ImageLabel")
				foto.Size = UDim2.fromOffset(38, 38)
				foto.Position = UDim2.new(0, 5, 0, 5)
				foto.BackgroundColor3 = C.input
				foto.Image = "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=150&h=150"
				foto.Parent = baris
				Instance.new("UICorner", foto).CornerRadius = UDim.new(1, 0)

				local nama = UI.label(baris, p.DisplayName, 13, C.teks, Enum.Font.BuilderSansBold)
				nama.Position = UDim2.new(0, 52, 0, 6)
				nama.Size = UDim2.new(1, -136, 0, 18)
				nama.TextTruncate = Enum.TextTruncate.AtEnd

				local usn = UI.label(baris, "@" .. p.Name, 11, C.redup)
				usn.Position = UDim2.new(0, 52, 0, 25)
				usn.Size = UDim2.new(1, -136, 0, 16)
				usn.TextTruncate = Enum.TextTruncate.AtEnd

				local tarik = UI.tombol(baris, "Tarik", C.hijau, 72, 32)
				tarik.Position = UDim2.new(1, -78, 0, 8)
				tarik.MouseButton1Click:Connect(function()
					panggil(kodeUntuk(p), tarik, "Tarik")
				end)
			end
		end

		task.spawn(function()
			while jalan do
				pcall(segarkan)
				task.wait(1.5)
			end
		end)
	end

	function UI.bersihkanTarik()
		jalan = false
		tutupKotak()
		if sinyal then
			sinyal:Stop(0)
			sinyal = nil
		end
	end
end

----------------------------------------------------------------
-- PEDANG (semua pengguna script)
-- Pedang dibuat lokal di tiap pengguna script, jadi pemain tanpa script tidak
-- melihatnya. Pengguna yang terkena tebasan mementalkan dirinya sendiri.
----------------------------------------------------------------
;(function()
	local KODE_PEGANG, KODE_TEBAS = 0.0211, 0.0239
	local JARAK = 11
	local jalan = true
	local milik = {} -- [Player] = { model, tangan, tadiTebas }

	local function humDari(p)
		return p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	end

	local function adaKode(p, kode)
		local hum = humDari(p)
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if animator then
			for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
				if math.abs(t.Speed - kode) < 0.0005 then
					return true
				end
			end
		end
		return false
	end

	local function hapusPedang(p)
		local d = milik[p]
		if d and d.model then
			d.model:Destroy()
			d.model, d.tangan = nil, nil
		end
	end

	local C0_DIAM = CFrame.new(0, -0.2, 0) * CFrame.Angles(math.rad(-90), 0, 0)

	local function buatPedang(tangan)
		local pedang = Instance.new("Model")
		pedang.Name = "DoyPedang"
		local function bagian(ukuran, warna, bahan)
			local b = Instance.new("Part")
			b.Size = ukuran
			b.Color = warna
			b.Material = bahan
			b.CanCollide = false
			b.CanTouch = false
			b.CanQuery = false
			b.Massless = true
			b.CFrame = tangan.CFrame
			b.Parent = pedang
			return b
		end
		-- Warna pedang: ubah ENERGI untuk ganti warna cahaya
		local ENERGI = Color3.fromRGB(0, 220, 255)
		local BAJA = Color3.fromRGB(28, 30, 42)
		local EMAS = Color3.fromRGB(255, 196, 70)
		local Logam, Neon = Enum.Material.Metal, Enum.Material.Neon

		local gagang = bagian(Vector3.new(0.26, 1.1, 0.26), Color3.fromRGB(20, 18, 24), Enum.Material.Fabric)
		-- tempel bagian ke gagang pada posisi tertentu
		local function tempel(b, cf)
			local w = Instance.new("Weld")
			w.Part0 = gagang
			w.Part1 = b
			w.C0 = cf
			w.Parent = gagang
			return b
		end
		local function balok(ukuran, warna, bahan, cf)
			return tempel(bagian(ukuran, warna, bahan), cf)
		end
		local function bola(diameter, warna, bahan, cf)
			local b = bagian(Vector3.new(diameter, diameter, diameter), warna, bahan)
			b.Shape = Enum.PartType.Ball
			return tempel(b, cf)
		end
		-- ujung lancip segitiga dari dua wedge
		local function lancip(lebar, tinggi, tebal, warna, bahan, y)
			for _, sisi in ipairs({ 1, -1 }) do
				local b = Instance.new("WedgePart")
				b.Size = Vector3.new(tebal, tinggi, lebar / 2)
				b.Color, b.Material = warna, bahan
				b.CanCollide, b.CanTouch, b.CanQuery, b.Massless = false, false, false, true
				b.CFrame = tangan.CFrame
				b.Parent = pedang
				tempel(b, CFrame.new(sisi * lebar / 4, y + tinggi / 2, 0) * CFrame.Angles(0, math.rad(-90 * sisi), 0))
			end
		end

		-- lilitan gagang dan pangkal berpermata
		for i = -2, 2 do
			balok(Vector3.new(0.3, 0.06, 0.3), EMAS, Logam, CFrame.new(0, i * 0.2, 0))
		end
		balok(Vector3.new(0.4, 0.18, 0.4), BAJA, Logam, CFrame.new(0, -0.62, 0))
		bola(0.34, ENERGI, Neon, CFrame.new(0, -0.86, 0))

		-- pelindung bersayap dengan inti bercahaya
		balok(Vector3.new(0.7, 0.3, 0.42), BAJA, Logam, CFrame.new(0, 0.66, 0))
		bola(0.3, ENERGI, Neon, CFrame.new(0, 0.66, -0.16))
		bola(0.3, ENERGI, Neon, CFrame.new(0, 0.66, 0.16))
		for _, sisi in ipairs({ 1, -1 }) do
			local miring = CFrame.Angles(0, 0, math.rad(28 * sisi))
			balok(Vector3.new(0.7, 0.16, 0.26), EMAS, Logam, CFrame.new(sisi * 0.6, 0.8, 0) * miring)
			balok(Vector3.new(0.14, 0.5, 0.18), EMAS, Logam, CFrame.new(sisi * 0.94, 1.14, 0) * CFrame.Angles(0, 0, math.rad(-12 * sisi)))
		end

		-- bilah: tepi energi, inti baja gelap, garis rune di tengah
		local bilah = balok(Vector3.new(0.56, 3.1, 0.08), ENERGI, Neon, CFrame.new(0, 2.35, 0))
		bilah.Transparency = 0.15
		balok(Vector3.new(0.36, 3.1, 0.14), BAJA, Logam, CFrame.new(0, 2.35, 0))
		balok(Vector3.new(0.07, 2.7, 0.17), ENERGI, Neon, CFrame.new(0, 2.25, 0))
		lancip(0.56, 0.8, 0.08, ENERGI, Neon, 3.9)
		lancip(0.3, 0.45, 0.14, BAJA, Logam, 3.9)

		-- cahaya dan percikan energi
		local lampu = Instance.new("PointLight")
		lampu.Color, lampu.Range, lampu.Brightness = ENERGI, 9, 1.5
		lampu.Parent = bilah
		local percik = Instance.new("ParticleEmitter")
		percik.Color = ColorSequence.new(Color3.new(1, 1, 1), ENERGI)
		percik.Size = NumberSequence.new(0.14, 0)
		percik.Transparency = NumberSequence.new(0.1, 1)
		percik.Lifetime = NumberRange.new(0.3, 0.7)
		percik.Speed = NumberRange.new(0.2, 0.8)
		percik.SpreadAngle = Vector2.new(180, 180)
		percik.Rate = 18
		percik.LightEmission = 1
		percik.Parent = bilah

		-- jejak tebasan
		local ujung, pangkal = Instance.new("Attachment"), Instance.new("Attachment")
		ujung.Position, pangkal.Position = Vector3.new(0, 2.3, 0), Vector3.new(0, -1.4, 0)
		ujung.Parent, pangkal.Parent = bilah, bilah
		local jejak = Instance.new("Trail")
		jejak.Name = "Jejak"
		jejak.Attachment0, jejak.Attachment1 = ujung, pangkal
		jejak.Color = ColorSequence.new(Color3.new(1, 1, 1), ENERGI)
		jejak.Transparency = NumberSequence.new(0.1, 1)
		jejak.Lifetime = 0.3
		jejak.LightEmission = 1
		jejak.Enabled = false
		jejak.Parent = bilah
		local las = Instance.new("Weld")
		las.Part0 = tangan
		las.Part1 = gagang
		las.C0 = C0_DIAM
		las.Parent = gagang
		pedang.Parent = workspace
		return pedang
	end

	local function ayun(pedang)
		local jejak = pedang and pedang:FindFirstChild("Jejak", true)
		if jejak then
			jejak.Enabled = true
			task.delay(1.5, function()
				if jejak.Parent then
					jejak.Enabled = false
				end
			end)
		end
	end

	local function terpental(penyerang)
		if UI.kebalPedang then
			return -- hanya menahan tebasan pedang, peluru tetap kena
		end
		local hum = humDari(player)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local asal = penyerang.Character and penyerang.Character:FindFirstChild("HumanoidRootPart")
		if not (hum and root and asal) or hum.Health <= 0 then
			return
		end
		local arah = root.Position - asal.Position
		if arah.Magnitude > JARAK or arah.Magnitude < 0.1 or asal.CFrame.LookVector:Dot(arah.Unit) < 0 then
			return
		end
		if UI.hentikanTempel then
			UI.hentikanTempel()
		end
		hum.Sit = false
		hum:ChangeState(Enum.HumanoidStateType.Physics)
		local datar = Vector3.new(arah.X, 0, arah.Z)
		datar = datar.Magnitude > 0.1 and datar.Unit or asal.CFrame.LookVector
		root.AssemblyLinearVelocity = datar * 90 + Vector3.new(0, 65, 0)
		task.delay(1.2, function()
			if hum.Parent then
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
		end)
	end

	local function pantau(p)
		local d = milik[p]
		if not d then
			d = {}
			milik[p] = d
		end
		local char = p.Character
		local tangan = char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
		local hum = humDari(p)
		if tangan and hum and hum.Health > 0 and adaKode(p, KODE_PEGANG) then
			if tangan ~= d.tangan or not d.model or not d.model.Parent then
				hapusPedang(p)
				d.model, d.tangan = buatPedang(tangan), tangan
			end
		else
			hapusPedang(p)
		end
		local tebas = d.model ~= nil and adaKode(p, KODE_TEBAS)
		if tebas and not d.tadiTebas then
			ayun(d.model)
			d.ayunSampai = os.clock() + 1.5 -- pose dijeda selama menebas
			if p ~= player then
				terpental(p)
			end
		end
		d.tadiTebas = tebas
	end

	task.spawn(function()
		while jalan do
			for _, p in ipairs(Players:GetPlayers()) do
				pcall(pantau, p)
			end
			-- bersihkan pedang pemain yang sudah keluar
			for p in pairs(milik) do
				if not p.Parent then
					hapusPedang(p)
					milik[p] = nil
				end
			end
			task.wait(0.1)
		end
	end)

	local sinyalPegang, sinyalTebas, tombolTebas, konTombol = nil, nil, nil, nil

	local function sinyal(idR15, idR6, kode)
		local hum = humDari(player)
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if not animator then
			return nil
		end
		local a = Instance.new("Animation")
		a.AnimationId = "rbxassetid://" .. (hum.RigType == Enum.HumanoidRigType.R15 and idR15 or idR6)
		local t = animator:LoadAnimation(a)
		t.Priority = Enum.AnimationPriority.Core
		t.Looped = true
		t:Play(0, 0.001, kode)
		return t
	end

	local function hentikan(t)
		if t then
			pcall(function()
				t:Stop(0)
			end)
		end
	end

	-- Animasi pada karakter sendiri direplikasi Roblox, jadi terlihat semua pemain
	local pose = nil

	local jalur, pemilikJalur = {}, nil -- track dipakai ulang agar tidak menumpuk

	local function muat(idR15, idR6, prioritas, ulang)
		local hum = humDari(player)
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if not animator then
			return nil
		end
		if animator ~= pemilikJalur then
			jalur, pemilikJalur = {}, animator
		end
		local id = hum.RigType == Enum.HumanoidRigType.R15 and idR15 or idR6
		if not jalur[id] then
			local ok, hasil = pcall(function()
				local a = Instance.new("Animation")
				a.AnimationId = "rbxassetid://" .. id
				return animator:LoadAnimation(a)
			end)
			if not ok then
				warn("[Pedang] animasi " .. id .. " gagal dimuat: " .. tostring(hasil))
				return nil
			end
			hasil.Priority = prioritas
			hasil.Looped = ulang
			jalur[id] = hasil
		end
		return jalur[id]
	end

	local function muatPose()
		return muat("507768375", "182393478", Enum.AnimationPriority.Action, true)
	end
	local function muatTebas()
		return muat("522635514", "129967390", Enum.AnimationPriority.Action2, false)
	end
	-- Emote tebasan dari katalog Roblox (khusus avatar R15)
	local emoteId, status, sedangMain, mencari = nil, nil, false, false

	local function lapor(teks)
		if status then
			status.Text = teks
		end
		warn("[Pedang] " .. teks)
	end

	local function cariBerserker()
		if emoteId or mencari then
			return
		end
		mencari = true
		lapor("Mencari emote Sword Aura Berserker Heavy...")
		for _, kata in ipairs({ "Sword Aura Berserker Heavy", "Sword Aura Berserker", "Berserker Heavy" }) do
			local ok, hasil = pcall(cariEmote, kata)
			for _, e in ipairs(ok and hasil or {}) do
				local nama = string.lower(e.nama)
				-- hanya terima nama yang cocok, jangan ambil emote sembarang
				if not emoteId and nama:find("berser", 1, true) and (nama:find("sword", 1, true) or nama:find("heavy", 1, true)) then
					emoteId = e.id
					lapor("Emote dipakai: " .. e.nama)
				end
			end
			if emoteId then
				break
			end
		end
		mencari = false
		if not emoteId then
			lapor("Emote tidak ditemukan. Isi ID emote secara manual.")
		end
	end

	local function mainkanTebasan()
		local hum = humDari(player)
		if not hum then
			return
		end
		local t = nil
		if emoteId and hum.RigType == Enum.HumanoidRigType.R15 then
			local ok, animId = pcall(resolveAnimId, emoteId)
			local nomor = ok and animId and string.match(animId, "%d+$")
			if nomor then
				t = muat(nomor, nomor, Enum.AnimationPriority.Action4, false)
			end
		end
		t = t or muatTebas() -- cadangan: tebasan bawaan Roblox
		if not t then
			return
		end
		stopEmote()
		sedangMain = true
		t.Looped = false
		t:Play(0.15)
		-- tunggu sampai selesai (maksimal 4 detik) agar gerakan tidak terpotong
		task.spawn(function()
			local mulai = os.clock()
			task.wait(0.3)
			while t.IsPlaying and os.clock() - mulai < 4 do
				task.wait(0.05)
			end
			t:Stop(0.2)
			sedangMain = false
		end)
	end

	local function tebas()
		if sinyalTebas or sedangMain or not sinyalPegang then
			return
		end
		sinyalTebas = sinyal("507770818", "129423131", KODE_TEBAS)
		task.spawn(mainkanTebasan)
		task.delay(0.6, function()
			hentikan(sinyalTebas)
			sinyalTebas = nil
		end)
	end

	local function simpan()
		hentikan(sinyalPegang)
		sinyalPegang = nil
		hentikan(pose)
		pose = nil
		if tombolTebas then
			tombolTebas:Destroy()
			tombolTebas = nil
		end
		if konTombol then
			konTombol:Disconnect()
			konTombol = nil
		end
	end

	-- ANIMASI PEGANG PEDANG: kuda-kuda saat diam, pedang diayun ke belakang saat lari.
	-- Diterapkan pada semua pemegang pedang, di layar tiap pengguna script.
	local function sudut(x, z)
		return CFrame.Angles(math.rad(x), 0, math.rad(z or 0))
	end

	local function atur(char, bagian, sendi, cf)
		local b = char:FindFirstChild(bagian)
		local j = b and b:FindFirstChild(sendi)
		if j then
			j.Transform = cf
		end
	end

	local function poseSatu(p, d, dt)
		local char, hum = p.Character, humDari(p)
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not (d.model and hum and root) or hum.Health <= 0 then
			return
		end
		local keadaan = hum:GetState()
		if
			os.clock() < (d.ayunSampai or 0)
			or (p == player and (sedangMain or trackAktif))
			or keadaan == Enum.HumanoidStateType.Seated
			or keadaan == Enum.HumanoidStateType.Swimming
			or keadaan == Enum.HumanoidStateType.Climbing
			or keadaan == Enum.HumanoidStateType.Physics
			or keadaan == Enum.HumanoidStateType.PlatformStanding
		then
			d.lari = 0
			return
		end
		-- 0 = diam, 1 = berlari; berpindah halus
		local v = root.AssemblyLinearVelocity
		local tujuan = Vector3.new(v.X, 0, v.Z).Magnitude > 2 and 1 or 0
		d.lari = (d.lari or 0) + (tujuan - (d.lari or 0)) * math.min(dt * 8, 1)
		local t = d.lari
		local napas = math.sin(os.clock() * 2.2) * (1 - t)

		if char:FindFirstChild("RightUpperArm") then -- R15
			local function campur(diam, lari)
				return diam:Lerp(lari, t)
			end
			atur(char, "UpperTorso", "Waist", campur(CFrame.Angles(0, math.rad(-12), 0), sudut(-14)))
			atur(char, "RightUpperArm", "RightShoulder", campur(sudut(32 + napas * 4, 10), sudut(-40, 14)))
			atur(char, "RightLowerArm", "RightElbow", campur(sudut(45 + napas * 3), sudut(10)))
			atur(char, "RightHand", "RightWrist", campur(sudut(0), sudut(-130)))
			atur(char, "LeftUpperArm", "LeftShoulder", campur(sudut(18 + napas * 3, -14), sudut(-35, -18)))
			atur(char, "LeftLowerArm", "LeftElbow", campur(sudut(35), sudut(15)))
		else -- R6
			atur(char, "Torso", "Right Shoulder", CFrame.Angles(0, 0, math.rad(65 + napas * 4 - t * 110)))
			atur(char, "Torso", "Left Shoulder", CFrame.Angles(0, 0, math.rad(-15 + t * 50)))
		end
	end

	local konPose = RunService.Stepped:Connect(function(_, dt)
		for p, d in pairs(milik) do
			pcall(poseSatu, p, d, dt)
		end
	end)

	do
		local sk = UI.seksi(HAL.pedang, "Pedang")
		UI.switch(sk, "Pegang pedang", false, function(v)
			simpan()
			if not v then
				return
			end
			sinyalPegang = sinyal("507770677", "129423030", KODE_PEGANG)
			if not sinyalPegang then
				return false
			end
			muatTebas() -- dimuat lebih awal agar tebasan pertama tidak telat
			task.spawn(cariBerserker)
			pose = muatPose()
			if pose then
				pose:Play(0.15)
			end
			tombolTebas = UI.tombol(gui, "⚔ Tebas", C.merah, 96, 44)
			tombolTebas.Position = UDim2.new(1, -116, 0.5, -22)
			tombolTebas.ZIndex = 50
			tombolTebas.MouseButton1Click:Connect(tebas)
			konTombol = UserInputService.InputBegan:Connect(function(input, diproses)
				if not diproses and input.KeyCode == Enum.KeyCode.F then
					tebas()
				end
			end)
		end, C.hijau)
		local kotakId = UI.input(sk, "", "ID emote tebasan (opsional)")
		kotakId.Size = UDim2.new(1, 0, 0, 32)
		UI.tambah(sk, kotakId)
		kotakId.FocusLost:Connect(function()
			local id = tonumber(string.match(kotakId.Text, "%d+"))
			if id then
				emoteId = id
				lapor("Memakai emote ID " .. kotakId.Text)
			end
		end)
		status = UI.catatan(sk, "Emote tebasan dicari saat pedang dipegang.")
		UI.catatan(sk, "Tekan F atau tombol Tebas. Pengguna script di depanmu akan terpental. Setelah respawn, matikan lalu nyalakan lagi.")
		UI.switch(sk, "Tidak terpental oleh pedang", false, function(v)
			UI.kebalPedang = v
		end, C.hijau)
		UI.catatan(sk, "Hanya menahan tebasan pedang. Peluru senjata tetap membuatmu terjatuh.")
	end

	function UI.bersihkanPedang()
		jalan = false
		konPose:Disconnect()
		simpan()
		hentikan(sinyalTebas)
		for p in pairs(milik) do
			hapusPedang(p)
		end
	end
end)()

----------------------------------------------------------------
-- SENJATA OWNER (sniper)
-- Hanya akun owner yang bisa memakai. Model, pose lengan, dan peluru dibuat
-- lokal di tiap pengguna script berdasarkan animasi penanda milik owner.
----------------------------------------------------------------
;(function()
	-- kode pegang = dasar + (sudut tembak + 80) * 0.0001, jadi 0.040 - 0.056
	local DASAR_PEGANG, KODE_TEMBAK, KODE_SCOPE = 0.040, 0.0339, 0.0361
	local JANGKAUAN, JEDA = 600, 0.9
	local jalan = true
	local model, tanganLama, tadiTembak = nil, nil, false
	local pemegang = nil -- { char, sudut, scope }
	local koneksi = {}

	local function humDari(p)
		return p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	end

	local function cariOwner()
		for _, p in ipairs(Players:GetPlayers()) do
			if string.lower(p.Name) == string.lower(WL.OWNER) then
				return p
			end
		end
	end

	-- kembalikan: sudut tembak (nil bila tidak memegang), menembak, scope
	local function baca(p)
		local hum = humDari(p)
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		local sudut, tembak, scope = nil, false, false
		if animator and hum.Health > 0 then
			for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
				local v = t.Speed
				if v > 0.03995 and v < 0.05605 then
					sudut = math.floor((v - DASAR_PEGANG) / 0.0001 + 0.5) - 80
				elseif math.abs(v - KODE_TEMBAK) < 0.0005 then
					tembak = true
				elseif math.abs(v - KODE_SCOPE) < 0.0005 then
					scope = true
				end
			end
		end
		return sudut, tembak, scope
	end

	local function arahDari(root, sudut)
		local depan = root.CFrame.LookVector
		depan = Vector3.new(depan.X, 0, depan.Z)
		if depan.Magnitude < 0.01 then
			depan = Vector3.new(0, 0, -1)
		end
		local r = math.rad(sudut)
		return depan.Unit * math.cos(r) + Vector3.new(0, math.sin(r), 0)
	end

	local function partBaru(induk, ukuran, warna, bahan)
		local b = Instance.new("Part")
		b.Size = ukuran
		b.Color = warna
		b.Material = bahan
		b.CanCollide = false
		b.CanTouch = false
		b.CanQuery = false
		b.Massless = true
		b.Parent = induk
		return b
	end

	local function hapusModel()
		if model then
			model:Destroy()
		end
		model, tanganLama = nil, nil
	end

	-- laras menghadap -Z pada ruang senjata
	local function buatSenjata(tangan)
		hapusModel()
		model = Instance.new("Model")
		model.Name = "DoySenjata"
		local hitam, abu = Color3.fromRGB(25, 25, 30), Color3.fromRGB(75, 80, 90)
		local badan = partBaru(model, Vector3.new(0.35, 0.5, 1.8), hitam, Enum.Material.Metal)
		badan.Name = "Badan"
		badan.CFrame = tangan.CFrame
		local function tempel(nama, ukuran, warna, bahan, cf)
			local b = partBaru(model, ukuran, warna, bahan)
			b.Name = nama
			b.CFrame = badan.CFrame * cf
			local w = Instance.new("Weld")
			w.Part0, w.Part1, w.C0 = badan, b, cf
			w.Parent = b
			return b
		end
		tempel("Laras", Vector3.new(0.18, 0.18, 2.2), abu, Enum.Material.Metal, CFrame.new(0, 0.08, -2))
		tempel("Popor", Vector3.new(0.3, 0.6, 1), hitam, Enum.Material.SmoothPlastic, CFrame.new(0, -0.1, 1.35))
		tempel("Gagang", Vector3.new(0.25, 0.7, 0.3), hitam, Enum.Material.SmoothPlastic, CFrame.new(0, -0.5, 0.45) * CFrame.Angles(math.rad(15), 0, 0))
		tempel("Magasin", Vector3.new(0.22, 0.65, 0.4), abu, Enum.Material.Metal, CFrame.new(0, -0.52, -0.25))
		tempel("Teropong", Vector3.new(0.32, 0.32, 1.1), hitam, Enum.Material.Metal, CFrame.new(0, 0.5, -0.1))
		tempel("Lensa", Vector3.new(0.26, 0.26, 0.05), C.aksen2, Enum.Material.Neon, CFrame.new(0, 0.5, -0.68))
		tempel("Moncong", Vector3.new(0.28, 0.28, 0.35), hitam, Enum.Material.Metal, CFrame.new(0, 0.08, -3.2))
		local las = Instance.new("Weld")
		las.Part0, las.Part1 = tangan, badan
		las.C0 = CFrame.new(0, -0.2, 0) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.new(0, 0.3, -0.4)
		las.Parent = badan
		model.Parent = workspace
		tanganLama = tangan
	end

	local LAMA_JATUH = 5 -- detik korban tergeletak setelah terkena peluru
	local jatuhSampai, sedangJatuh = 0, false

	local function jatuhkan(arah)
		local hum = humDari(player)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not (hum and root) then
			return
		end
		-- kena lagi saat masih tergeletak: hitungan 5 detik diulang
		jatuhSampai = os.clock() + LAMA_JATUH
		if UI.hentikanTempel then
			UI.hentikanTempel()
		end
		stopEmote()

		local datar = Vector3.new(arah.X, 0, arah.Z)
		datar = datar.Magnitude > 0.1 and datar.Unit or -root.CFrame.LookVector
		hum.Sit = false
		hum.PlatformStand = true
		hum:ChangeState(Enum.HumanoidStateType.Physics)
		root.AssemblyLinearVelocity = datar * 30 + Vector3.new(0, 15, 0)
		root.AssemblyAngularVelocity = Vector3.new(0, 1, 0):Cross(datar) * 7

		if sedangJatuh then
			return
		end
		sedangJatuh = true
		hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)
		task.spawn(function()
			-- tahan setiap frame agar lompat atau fitur lain tidak membangunkan
			while jalan and os.clock() < jatuhSampai and hum.Parent and hum.Health > 0 do
				hum.PlatformStand = true
				hum.Jump = false
				if hum:GetState() ~= Enum.HumanoidStateType.Physics then
					hum:ChangeState(Enum.HumanoidStateType.Physics)
				end
				RunService.Heartbeat:Wait()
			end
			sedangJatuh = false
			if hum.Parent then
				hum:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
				hum.PlatformStand = false
				if hum.Health > 0 then
					hum:ChangeState(Enum.HumanoidStateType.GettingUp)
				end
			end
		end)
	end

	local function efekTembak(p, sudut)
		local char = p.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local moncong = model and model:FindFirstChild("Moncong")
		if not (root and moncong) then
			return
		end
		local asal = root.Position + Vector3.new(0, 1.5, 0)
		local arah = arahDari(root, sudut)
		local param = RaycastParams.new()
		param.FilterType = Enum.RaycastFilterType.Exclude
		param.FilterDescendantsInstances = { char, model }
		param.IgnoreWater = true
		local kena = workspace:Raycast(asal, arah * JANGKAUAN, param)
		local ujung = kena and kena.Position or asal + arah * JANGKAUAN
		local mulut = moncong.Position

		local peluru = partBaru(nil, Vector3.new(0.12, 0.12, (ujung - mulut).Magnitude), Color3.fromRGB(255, 220, 120), Enum.Material.Neon)
		peluru.Anchored = true
		peluru.CFrame = CFrame.lookAt((mulut + ujung) / 2, ujung)
		peluru.Parent = workspace
		local kilat = partBaru(nil, Vector3.new(0.8, 0.8, 0.8), Color3.fromRGB(255, 180, 60), Enum.Material.Neon)
		kilat.Shape = Enum.PartType.Ball
		kilat.Anchored = true
		kilat.Position = mulut
		local cahaya = Instance.new("PointLight")
		cahaya.Color, cahaya.Range, cahaya.Brightness = kilat.Color, 14, 4
		cahaya.Parent = kilat
		kilat.Parent = workspace
		local suara = Instance.new("Sound")
		suara.SoundId = "rbxasset://sounds/collide.wav"
		suara.Volume, suara.PlaybackSpeed, suara.RollOffMaxDistance = 1, 0.7, 200
		suara.Parent = moncong
		suara:Play()
		task.delay(0.06, function()
			kilat:Destroy()
		end)
		task.delay(0.12, function()
			peluru:Destroy()
		end)
		task.delay(1, function()
			suara:Destroy()
		end)

		-- tiap pengguna memeriksa sendiri apakah dirinya terkena
		if p == player then
			return
		end
		local hum = humDari(player)
		local saya = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not (hum and saya) or hum.Health <= 0 then
			return
		end
		local jarak = (saya.Position - asal):Dot(arah)
		if jarak < 0 or jarak > JANGKAUAN then
			return
		end
		if (saya.Position - (asal + arah * jarak)).Magnitude > 3 then
			return
		end
		if kena and not kena.Instance:IsDescendantOf(player.Character) and (kena.Position - asal).Magnitude < jarak - 2 then
			return -- terhalang tembok
		end
		jatuhkan(arah)
	end

	local function sendi(char, nama)
		local j = char:FindFirstChild(nama, true)
		if j and (j:IsA("Motor6D") or j:IsA("AnimationConstraint")) then
			return j
		end
	end

	-- Pose lengan ditulis setelah Animator, setiap frame
	table.insert(koneksi, RunService.Stepped:Connect(function()
		local d = pemegang
		if not d or not d.char.Parent then
			return
		end
		local angkat = math.rad(90 + d.sudut)
		local ke = d.scope and 1 or 0 -- scope: senjata dirapatkan ke wajah
		if d.char:FindFirstChild("Torso") then
			local kanan, kiri = sendi(d.char, "Right Shoulder"), sendi(d.char, "Left Shoulder")
			if kanan then
				kanan.Transform = CFrame.Angles(0, math.rad(8 + ke * 12), 0) * CFrame.Angles(0, 0, angkat)
			end
			if kiri then
				kiri.Transform = CFrame.Angles(0, math.rad(-35 - ke * 8), 0) * CFrame.Angles(0, 0, -angkat)
			end
		else
			local kanan, kiri = sendi(d.char, "RightShoulder"), sendi(d.char, "LeftShoulder")
			local sikuKanan, sikuKiri = sendi(d.char, "RightElbow"), sendi(d.char, "LeftElbow")
			local pergelangan = sendi(d.char, "RightWrist")
			if kanan then
				kanan.Transform = CFrame.Angles(0, math.rad(8 + ke * 12), 0) * CFrame.Angles(angkat, 0, 0)
			end
			if kiri then
				kiri.Transform = CFrame.Angles(0, math.rad(-35 - ke * 8), 0) * CFrame.Angles(angkat, 0, 0)
			end
			for _, j in ipairs({ sikuKanan, sikuKiri, pergelangan }) do
				if j then
					j.Transform = CFrame.new()
				end
			end
		end
	end))

	task.spawn(function()
		while jalan do
			pcall(function()
				local owner = cariOwner()
				local char = owner and owner.Character
				local tangan = char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
				local sudut, tembak, scope = nil, false, false
				if tangan then
					sudut, tembak, scope = baca(owner)
				end
				if sudut then
					if tangan ~= tanganLama or not model or not model.Parent then
						buatSenjata(tangan)
					end
					pemegang = { char = char, sudut = sudut, scope = scope }
					if tembak and not tadiTembak then
						efekTembak(owner, sudut)
					end
				else
					pemegang = nil
					hapusModel()
				end
				tadiTembak = tembak
			end)
			task.wait(0.05)
		end
	end)

	function UI.bersihkanSenjata()
		jalan = false
		pemegang = nil
		for _, k in ipairs(koneksi) do
			k:Disconnect()
		end
		table.clear(koneksi)
		hapusModel()
		if UI.simpanSenjata then
			UI.simpanSenjata()
		end
	end

	if not WL.owner then
		return
	end

	-- ====== Kontrol owner ======
	local aktifSenjata, scope = false, false
	local trek = {} -- penanda: pegang, tembak, scope
	local tombol, overlay, input = {}, nil, {}
	local lamaKamera = nil
	local tembakTerakhir, sudutKirim = 0, nil

	local ID = {
		pegang = { "507771019", "182435998" },
		tembak = { "507776043", "182436842" },
		scope = { "507777268", "182436935" },
	}

	local function penanda(nama, kode)
		local hum = humDari(player)
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if not animator then
			return nil
		end
		local d = trek[nama]
		if not d or d.animator ~= animator then
			local a = Instance.new("Animation")
			a.AnimationId = "rbxassetid://" .. ID[nama][hum.RigType == Enum.HumanoidRigType.R15 and 1 or 2]
			local t = animator:LoadAnimation(a)
			t.Priority = Enum.AnimationPriority.Core
			t.Looped = true
			d = { t = t, animator = animator }
			trek[nama] = d
		end
		if not d.t.IsPlaying then
			d.t:Play(0, 0.001, kode)
		end
		return d.t
	end

	local function matikanPenanda(nama)
		if trek[nama] then
			pcall(function()
				trek[nama].t:Stop(0)
			end)
		end
	end

	local function sudutBidik(root)
		local kamera = workspace.CurrentCamera
		local v = kamera.ViewportSize
		local sinar = kamera:ViewportPointToRay(v.X / 2, v.Y / 2)
		local param = RaycastParams.new()
		param.FilterType = Enum.RaycastFilterType.Exclude
		param.FilterDescendantsInstances = { player.Character, model }
		local kena = workspace:Raycast(sinar.Origin, sinar.Direction * JANGKAUAN, param)
		local titik = kena and kena.Position or sinar.Origin + sinar.Direction * JANGKAUAN
		local arah = titik - (root.Position + Vector3.new(0, 1.5, 0))
		if arah.Magnitude < 4 then
			arah = sinar.Direction
		end
		arah = arah.Unit
		return math.clamp(math.floor(math.deg(math.asin(arah.Y)) + 0.5), -80, 80), arah
	end

	local function aturScope(v)
		if v == scope or (v and not aktifSenjata) then
			return
		end
		scope = v
		local kamera = workspace.CurrentCamera
		if v then
			lamaKamera = {
				fov = kamera.FieldOfView,
				mode = player.CameraMode,
				peka = UserInputService.MouseDeltaSensitivity,
			}
			player.CameraMode = Enum.CameraMode.LockFirstPerson
			UserInputService.MouseDeltaSensitivity = lamaKamera.peka * 0.35
			TweenService:Create(kamera, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { FieldOfView = 20 }):Play()

			overlay = Instance.new("ScreenGui")
			overlay.Name = "DoyScope"
			overlay.IgnoreGuiInset = true
			overlay.ResetOnSpawn = false
			overlay.DisplayOrder = gui.DisplayOrder - 1
			local function kotak(ukuran, posisi, warna, transparan)
				local f = Instance.new("Frame")
				f.AnchorPoint = Vector2.new(0.5, 0.5)
				f.Position = posisi or UDim2.fromScale(0.5, 0.5)
				f.Size = ukuran
				f.BackgroundColor3 = warna or Color3.new(0, 0, 0)
				f.BackgroundTransparency = transparan or 0
				f.BorderSizePixel = 0
				f.Parent = overlay
				return f
			end
			local lensa = kotak(UDim2.fromScale(0.85, 0.85), nil, nil, 1)
			lensa.SizeConstraint = Enum.SizeConstraint.RelativeYY
			Instance.new("UICorner", lensa).CornerRadius = UDim.new(1, 0)
			local tepi = Instance.new("UIStroke")
			tepi.Thickness = 3000 -- menghitamkan area di luar lensa
			tepi.Color = Color3.new(0, 0, 0)
			tepi.Parent = lensa
			kotak(UDim2.new(0.6, 0, 0, 1))
			kotak(UDim2.new(0, 1, 0.8, 0))
			kotak(UDim2.fromOffset(5, 5), nil, Color3.fromRGB(255, 40, 40))
			overlay.Parent = gui.Parent
			penanda("scope", KODE_SCOPE)
		else
			matikanPenanda("scope")
			if overlay then
				overlay:Destroy()
				overlay = nil
			end
			if lamaKamera then
				player.CameraMode = lamaKamera.mode
				UserInputService.MouseDeltaSensitivity = lamaKamera.peka
				TweenService:Create(kamera, TweenInfo.new(0.2), { FieldOfView = lamaKamera.fov }):Play()
				lamaKamera = nil
			end
		end
		if tombol.scope then
			tombol.scope.Text = v and "✕ Lepas" or "◎ Scope"
		end
	end

	local function tembak()
		if not aktifSenjata or os.clock() - tembakTerakhir < JEDA then
			return
		end
		tembakTerakhir = os.clock()
		task.spawn(function()
			task.wait(0.1) -- beri waktu arah badan terkirim lebih dulu
			if not aktifSenjata then
				return
			end
			penanda("tembak", KODE_TEMBAK)
			-- hentakan kamera
			local kamera = workspace.CurrentCamera
			kamera.CFrame = kamera.CFrame * CFrame.Angles(math.rad(scope and 0.6 or 1.5), 0, 0)
			task.wait(0.3)
			matikanPenanda("tembak")
		end)
	end

	function UI.simpanSenjata()
		aturScope(false)
		aktifSenjata = false
		pcall(function()
			RunService:UnbindFromRenderStep("DoySenjata")
		end)
		for nama in pairs(trek) do
			matikanPenanda(nama)
		end
		for _, k in ipairs(input) do
			k:Disconnect()
		end
		table.clear(input)
		for _, b in pairs(tombol) do
			b:Destroy()
		end
		table.clear(tombol)
		local hum = humDari(player)
		if hum then
			hum.AutoRotate = true
		end
	end

	local function nyalakan()
		aktifSenjata = true
		sudutKirim = nil
		RunService:BindToRenderStep("DoySenjata", Enum.RenderPriority.Camera.Value + 1, function()
			local hum = humDari(player)
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if not (hum and root) or hum.Health <= 0 then
				aturScope(false)
				return
			end
			local sudut, arah = sudutBidik(root)
			local t = penanda("pegang", DASAR_PEGANG + (sudut + 80) * 0.0001)
			if t and (not sudutKirim or math.abs(sudut - sudutKirim) >= 2) then
				sudutKirim = sudut
				t:AdjustSpeed(DASAR_PEGANG + (sudut + 80) * 0.0001)
			end
			if scope then
				penanda("scope", KODE_SCOPE)
			end
			-- saat scope, sembunyikan model senjata hanya di layar sendiri
			if model then
				for _, b in ipairs(model:GetDescendants()) do
					if b:IsA("BasePart") then
						b.LocalTransparencyModifier = scope and 1 or 0
					end
				end
			end
			if not hum.SeatPart then
				hum.AutoRotate = false
				local datar = Vector3.new(arah.X, 0, arah.Z)
				if datar.Magnitude > 0.05 then
					root.CFrame = CFrame.lookAt(root.Position, root.Position + datar)
				end
			end
		end)

		tombol.tembak = UI.tombol(gui, "● Tembak", C.merah, 96, 44)
		tombol.tembak.Position = UDim2.new(1, -116, 0.5, 30)
		tombol.scope = UI.tombol(gui, "◎ Scope", C.input, 96, 44)
		tombol.scope.Position = UDim2.new(1, -116, 0.5, 82)
		tombol.tembak.ZIndex, tombol.scope.ZIndex = 50, 50
		tombol.tembak.MouseButton1Click:Connect(tembak)
		tombol.scope.MouseButton1Click:Connect(function()
			aturScope(not scope)
		end)

		table.insert(input, UserInputService.InputBegan:Connect(function(i, diproses)
			if diproses then
				return
			end
			if i.UserInputType == Enum.UserInputType.MouseButton1 then
				tembak()
			elseif i.UserInputType == Enum.UserInputType.MouseButton2 or i.KeyCode == Enum.KeyCode.Q then
				aturScope(not scope)
			end
		end))
	end

	local sk = UI.seksi(HAL.owner, "Senjata (sniper)")
	UI.switch(sk, "Pegang senjata", false, function(v)
		UI.simpanSenjata()
		if v then
			nyalakan()
		end
	end, C.hijau)
	UI.catatan(sk, "Klik kiri / tombol Tembak untuk menembak. Klik kanan / Q / tombol Scope untuk membidik.")
	UI.catatan(sk, "Terlihat oleh sesama pengguna DoyProject. Pengguna yang terkena akan terpental.")
end)()

----------------------------------------------------------------
-- HALAMAN: PENGGUNA SCRIPT (terlihat oleh semua pengguna)
-- Menampilkan seluruh username whitelist, termasuk yang offline,
-- dengan status presensi Roblox seperti halaman Whitelist.
----------------------------------------------------------------
do
	local hal = HAL.pengguna
	local sk = UI.seksi(hal, "Pengguna DoyProject")
	local jumlah = UI.label(sk, "Memuat daftar pengguna...", 12, C.redup, Enum.Font.BuilderSansBold)
	jumlah.Size = UDim2.new(1, 0, 0, 18)
	UI.tambah(sk, jumlah)

	local daftarFrame = Instance.new("Frame")
	daftarFrame.Name = "DaftarPenggunaDoyProject"
	daftarFrame.Size = UDim2.new(1, 0, 0, 0)
	daftarFrame.AutomaticSize = Enum.AutomaticSize.Y
	daftarFrame.BackgroundTransparency = 1
	local susun = Instance.new("UIListLayout")
	susun.Padding = UDim.new(0, 6)
	susun.SortOrder = Enum.SortOrder.LayoutOrder
	susun.Parent = daftarFrame
	UI.tambah(sk, daftarFrame)

	local UserService = svc("UserService")
	local profil, presensi = {}, {}
	local sedangCek = false
	local urutanBaris = {}

	local function usernameUrut()
		local hasil, terlihat = {}, {}
		for nama in pairs(WL.daftar or {}) do
			nama = string.lower(tostring(nama))
			if nama ~= "" and not terlihat[nama] then
				terlihat[nama] = true
				table.insert(hasil, nama)
			end
		end
		local namaSendiri = string.lower(player.Name)
		if not terlihat[namaSendiri] then
			table.insert(hasil, namaSendiri)
		end
		table.sort(hasil)
		return hasil
	end

	local function cariProfil(nama)
		if profil[nama] then return profil[nama] end

		for _, p in ipairs(Players:GetPlayers()) do
			if string.lower(p.Name) == nama then
				profil[nama] = { id = p.UserId, display = p.DisplayName }
				return profil[nama]
			end
		end

		local ok, id = pcall(function()
			return Players:GetUserIdFromNameAsync(nama)
		end)
		if not ok or not id then return nil end

		local data = { id = id, display = nama }
		local okInfo, info = pcall(function()
			return UserService:GetUserInfosByUserIdsAsync({ id })
		end)
		if okInfo and info and info[1] then
			data.display = info[1].DisplayName or nama
		end
		profil[nama] = data
		return data
	end

	local function pemainDiServer(nama)
		for _, p in ipairs(Players:GetPlayers()) do
			if string.lower(p.Name) == nama then
				return p
			end
		end
		return nil
	end

	local function pakaiScript(p)
		if p == player then return true end
		local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if animator then
			for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
				if math.abs(track.Speed - 0.0137) < 0.0005 then
					return true
				end
			end
		end
		return false
	end

	local function statusPengguna(nama)
		local p = pemainDiServer(nama)
		if p then
			if p == player then
				return "Online • server ini (kamu)", Color3.fromRGB(74, 222, 155), 1
			end
			return "Online • server ini", Color3.fromRGB(74, 222, 155), 1
		end

		local data = profil[nama]
		local pr = data and presensi[data.id]
		if pr then
			if pr.userPresenceType == 0 then
				return "Offline", C.redup, 3
			elseif pr.userPresenceType == 2 then
				local gameName = pr.lastLocation
				if not gameName or gameName == "" then
					gameName = "sedang bermain"
				end
				return "Online • " .. gameName, Color3.fromRGB(74, 222, 155), 2
			elseif pr.userPresenceType == 3 then
				return "Online • Roblox Studio", Color3.fromRGB(74, 222, 155), 2
			else
				return "Online • Roblox", Color3.fromRGB(74, 222, 155), 2
			end
		end
		return "Status tidak diketahui", C.redup, 4
	end

	local function buatBaris(nama, urut)
		local b = Instance.new("Frame")
		b.Name = "User_" .. nama
		b.Size = UDim2.new(1, 0, 0, 66)
		b.BackgroundColor3 = C.kartuItem
		b.BorderSizePixel = 0
		b.LayoutOrder = urut
		b.Parent = daftarFrame
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)

		local foto = Instance.new("ImageLabel")
		foto.Size = UDim2.fromOffset(42, 42)
		foto.Position = UDim2.new(0, 7, 0, 12)
		foto.BackgroundColor3 = C.input
		foto.BorderSizePixel = 0
		foto.Image = ""
		foto.Parent = b
		Instance.new("UICorner", foto).CornerRadius = UDim.new(1, 0)

		local display = UI.label(b, nama, 13, C.teks, Enum.Font.BuilderSansBold)
		display.Position = UDim2.new(0, 58, 0, 8)
		display.Size = UDim2.new(1, -206, 0, 18)
		display.TextTruncate = Enum.TextTruncate.AtEnd

		local usn = UI.label(b, "@" .. nama, 11, C.redup)
		usn.Position = UDim2.new(0, 58, 0, 26)
		usn.Size = UDim2.new(1, -206, 0, 15)
		usn.TextTruncate = Enum.TextTruncate.AtEnd

		local status = UI.label(b, "Memeriksa status...", 11, C.redup)
		status.Position = UDim2.new(0, 58, 0, 44)
		status.Size = UDim2.new(1, -206, 0, 15)
		status.TextTruncate = Enum.TextTruncate.AtEnd

		local p = pemainDiServer(nama)
		if p and p ~= player and pakaiScript(p) then
			local minta = UI.tombol(b, "Tarik", C.hijau, 60, 32)
			minta.Position = UDim2.new(1, -144, 0, 17)
			minta.TextSize = 12
			minta.MouseButton1Click:Connect(function()
				if UI.mintaTarik then UI.mintaTarik(p, minta) end
			end)

			local tp = UI.tombol(b, "Teleport", C.aksen, 72, 32)
			tp.Position = UDim2.new(1, -78, 0, 17)
			tp.TextSize = 12
			tp.MouseButton1Click:Connect(function()
				local char = player.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local tujuan = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if not (hum and tujuan) then return end
				if UI.hentikanTempel then UI.hentikanTempel() end
				if hum.SeatPart then
					hum.Sit = false
					task.wait(0.1)
				end
				char:PivotTo(tujuan.CFrame * CFrame.new(0, 0, 4))
			end)
		end

		task.spawn(function()
			local data = cariProfil(nama)
			if not b.Parent then return end
			if data then
				display.Text = data.display or nama
				foto.Image = "rbxthumb://type=AvatarHeadShot&id=" .. data.id .. "&w=150&h=150"
			else
				display.Text = nama .. " (profil tidak ditemukan)"
			end

		end)

		return { frame = b, status = status, nama = nama }
	end

	local function perbaruiLabel()
		local online, offline, tidakDiketahui = 0, 0, 0
		for i, item in ipairs(urutanBaris) do
			local teks, warna, kelompok = statusPengguna(item.nama)
			item.status.Text = teks
			item.status.TextColor3 = warna
			item.frame.LayoutOrder = kelompok * 10000 + i
			if kelompok == 1 or kelompok == 2 then
				online += 1
			elseif kelompok == 3 then
				offline += 1
			else
				tidakDiketahui += 1
			end
		end
		jumlah.Text = "Total: " .. #urutanBaris .. "  •  Online: " .. online
			.. "  •  Offline: " .. offline
			.. (tidakDiketahui > 0 and ("  •  Belum diketahui: " .. tidakDiketahui) or "")
	end

	local function cekPresensi()
		local req = (syn and syn.request) or request or http_request or (http and http.request)
		if sedangCek then return end
		sedangCek = true

		task.spawn(function()
			local ids = {}
			for _, nama in ipairs(usernameUrut()) do
				local data = cariProfil(nama)
				if data and data.id then
					table.insert(ids, data.id)
				end
			end

			if req and #ids > 0 then
				-- Endpoint menerima daftar userId; pecah menjadi kelompok kecil.
				for awal = 1, #ids, 50 do
					local kelompok = {}
					for i = awal, math.min(awal + 49, #ids) do
						table.insert(kelompok, ids[i])
					end
					local berhasil = false
					for _, host in ipairs({ "https://presence.roblox.com", "https://presence.roproxy.com" }) do
						local ok, res = pcall(req, {
							Url = host .. "/v1/presence/users",
							Method = "POST",
							Headers = { ["Content-Type"] = "application/json" },
							Body = HttpService:JSONEncode({ userIds = kelompok }),
						})
						if ok and type(res) == "table" and res.StatusCode == 200 then
							local sah, isiData = pcall(function()
								return HttpService:JSONDecode(res.Body)
							end)
							if sah and isiData and isiData.userPresences then
								for _, pr in ipairs(isiData.userPresences) do
									presensi[pr.userId] = pr
								end
								berhasil = true
								break
							end
						end
					end
					if not berhasil then
						break
					end
				end
			end

			sedangCek = false
			perbaruiLabel()
		end)
	end

	local function bangunDaftar()
		for _, c in ipairs(daftarFrame:GetChildren()) do
			if c:IsA("GuiObject") then c:Destroy() end
		end
		table.clear(urutanBaris)

		local namaSemua = usernameUrut()
		for i, nama in ipairs(namaSemua) do
			table.insert(urutanBaris, buatBaris(nama, i))
		end
		perbaruiLabel()
		cekPresensi()
	end

	bangunDaftar()

	task.spawn(function()
		while hal.Parent do
			task.wait(30)
			if hal.Parent then
				cekPresensi()
				perbaruiLabel()
			end
		end
	end)

	hal:GetPropertyChangedSignal("Visible"):Connect(function()
		if hal.Visible then
			cekPresensi()
			perbaruiLabel()
		end
	end)
end

----------------------------------------------------------------
-- TARIK ANTAR PENGGUNA (harus disetujui penerima)
----------------------------------------------------------------
do
	local jalan, izinkan = true, true
	local sinyal, kotak = nil, nil
	local tadiAktif, jedaSampai = {}, {} -- per pengirim (UserId)

	local function kodeMinta(p)
		return 4 + (p.UserId % 997) * 0.001
	end

	local function humDari(p)
		return p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	end

	local function tutupKotak()
		if kotak then
			kotak:Destroy()
			kotak = nil
		end
	end

	function UI.mintaTarik(target, tombol)
		local hum = humDari(player)
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if sinyal or not animator then
			return
		end
		local a = Instance.new("Animation")
		a.AnimationId = hum.RigType == Enum.HumanoidRigType.R15 and "rbxassetid://507770453"
			or "rbxassetid://128853357"
		sinyal = animator:LoadAnimation(a)
		sinyal.Priority = Enum.AnimationPriority.Core
		sinyal.Looped = true
		sinyal:Play(0, 0.001, kodeMinta(target))
		tombol.Text = "Meminta"
		task.delay(3, function()
			if sinyal then
				sinyal:Stop(0)
				sinyal = nil
			end
			if tombol.Parent then
				tombol.Text = "Tarik"
			end
		end)
	end

	local function terima(pengirim)
		local char = player.Character
		local hum = humDari(player)
		local tujuan = pengirim.Character and pengirim.Character:FindFirstChild("HumanoidRootPart")
		if not (hum and tujuan) or hum.Health <= 0 then
			return
		end
		if UI.hentikanTempel then
			UI.hentikanTempel()
		end
		if hum.SeatPart then
			hum.Sit = false
			task.wait(0.1)
		end
		char:PivotTo(tujuan.CFrame * CFrame.new(0, 0, 4))
	end

	local function tanya(pengirim)
		local f = Instance.new("Frame")
		f.Size = UDim2.fromOffset(250, 92)
		f.Position = UDim2.new(0.5, -125, 0, 110)
		f.BackgroundColor3 = C.side
		f.ZIndex = 60
		f.Parent = gui
		Instance.new("UICorner", f).CornerRadius = UDim.new(0, 12)

		local l = UI.label(f, pengirim.DisplayName .. " (@" .. pengirim.Name .. ") ingin menarikmu", 13, C.teks, Enum.Font.BuilderSansBold)
		l.Size = UDim2.new(1, -16, 0, 40)
		l.Position = UDim2.new(0, 8, 0, 4)
		l.TextWrapped = true
		l.ZIndex = 61

		for i, d in ipairs({ { "Terima", C.hijau }, { "Tolak", C.merah } }) do
			local b = UI.tombol(f, d[1], d[2], 113, 34)
			b.Position = UDim2.new(0, i == 1 and 8 or 129, 0, 50)
			b.ZIndex = 61
			b.MouseButton1Click:Connect(function()
				tutupKotak()
				if i == 1 then
					task.spawn(terima, pengirim)
				else
					jedaSampai[pengirim.UserId] = os.clock() + 30
				end
			end)
		end

		kotak = f
		task.delay(15, function()
			if kotak == f then
				tutupKotak()
			end
		end)
	end

	task.spawn(function()
		while jalan do
			pcall(function()
				for _, p in ipairs(Players:GetPlayers()) do
					local hum = p ~= player and humDari(p)
					local animator = hum and hum:FindFirstChildOfClass("Animator")
					local aktifMinta = false
					if animator then
						-- pengirim juga harus membawa penanda pengguna script
						aktifMinta = UI.adaSinyal(animator, "507770453", "128853357", kodeMinta(player))
							and UI.adaSinyal(animator, "507770239", "128777973", 0.0137)
					end
					if
						aktifMinta
						and not tadiAktif[p.UserId]
						and izinkan
						and not kotak
						and os.clock() >= (jedaSampai[p.UserId] or 0)
					then
						tanya(p)
					end
					tadiAktif[p.UserId] = aktifMinta
				end
			end)
			task.wait(0.3)
		end
	end)

	local sk = UI.seksi(HAL.setelan, "Permintaan tarik")
	UI.switch(sk, "Izinkan permintaan tarik", true, function(nyala)
		izinkan = nyala
		if not nyala then
			tutupKotak()
		end
	end, C.hijau)
	UI.catatan(sk, "Kamu selalu ditanya dulu. Setelah ditolak, pengirim yang sama diabaikan 30 detik.")

	function UI.bersihkanMinta()
		jalan = false
		tutupKotak()
		if sinyal then
			sinyal:Stop(0)
			sinyal = nil
		end
	end
end

----------------------------------------------------------------
-- SUASANA, KAMERA, PERFORMA (semua hanya memengaruhi layar sendiri)
----------------------------------------------------------------
do
	local Lighting = svc("Lighting")
	local jamAsli, fovAsli, zoomAsli = nil, nil, nil
	local asli = {} -- objek -> { properti, nilai } untuk mode hemat
	local hud, koneksiHud, koneksiHemat = nil, nil, nil

	local function deret(sk, pilihan)
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, 0, 0, 32)
		f.BackgroundTransparency = 1
		UI.tambah(sk, f)
		local n = #pilihan
		for i, d in ipairs(pilihan) do
			local b = UI.tombol(f, d[1], C.input, 0, 32)
			b.Size = UDim2.new(1 / n, -4, 0, 32)
			b.Position = UDim2.new((i - 1) / n, (i - 1) * 2, 0, 0)
			b.TextSize = 12
			b.MouseButton1Click:Connect(d[2])
		end
	end

	-- Suasana (waktu)
	local skW = UI.seksi(HAL.grafik, "Suasana")
	local function aturJam(jam)
		return function()
			jamAsli = jamAsli or Lighting.ClockTime
			Lighting.ClockTime = jam
		end
	end
	local function jamNormal()
		if jamAsli then
			Lighting.ClockTime = jamAsli
			jamAsli = nil
		end
	end
	deret(skW, {
		{ "Pagi", aturJam(7) },
		{ "Siang", aturJam(13) },
		{ "Sore", aturJam(17.6) },
		{ "Malam", aturJam(0) },
		{ "Asli", jamNormal },
	})

	-- Kamera
	local skK = UI.seksi(UI.halKamera, "Kamera")
	local function aturFov(nilai)
		return function()
			local kamera = workspace.CurrentCamera
			fovAsli = fovAsli or kamera.FieldOfView
			kamera.FieldOfView = nilai
		end
	end
	local function fovNormal()
		if fovAsli then
			workspace.CurrentCamera.FieldOfView = fovAsli
			fovAsli = nil
		end
	end
	deret(skK, { { "Dekat", aturFov(45) }, { "Lebar", aturFov(90) }, { "Sangat lebar", aturFov(110) }, { "Asli", fovNormal } })
	local function zoomJauh(nyala)
		if nyala then
			zoomAsli = zoomAsli or player.CameraMaxZoomDistance
			player.CameraMaxZoomDistance = 500
		elseif zoomAsli then
			player.CameraMaxZoomDistance = zoomAsli
			zoomAsli = nil
		end
	end
	UI.switch(skK, "Zoom kamera jauh", false, zoomJauh, C.hijau)

	-- Free cam: karakter diam, kamera terbang sendiri
	local freeOn, headOn = false, false
	local orbitOn, lajuOrbit = false, 30 -- derajat per detik
	local freeKon, freePos, yaw, pitch = {}, nil, 0, 0
	local naik, tombolNaik = 0, {}
	local dianchor = nil
	local fovSebelum = nil

	local function freecam(nyala)
		if nyala == freeOn then
			return
		end
		if nyala and orbitOn then
			return false -- matikan orbit dulu
		end
		freeOn = nyala
		local kamera = workspace.CurrentCamera
		if not nyala then
			RunService:UnbindFromRenderStep("DoyFreecam")
			for _, k in ipairs(freeKon) do
				k:Disconnect()
			end
			table.clear(freeKon)
			for _, b in ipairs(tombolNaik) do
				b:Destroy()
			end
			table.clear(tombolNaik)
			if dianchor then
				dianchor.Anchored = false
				dianchor = nil
			end
			naik = 0
			if fovSebelum then
				kamera.FieldOfView = fovSebelum
				fovSebelum = nil
			end
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			kamera.CameraType = Enum.CameraType.Custom
			kamera.CameraSubject = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			return
		end

		freePos = kamera.CFrame.Position
		pitch, yaw = kamera.CFrame:ToOrientation()
		-- nilai halus mengejar nilai tujuan agar kamera tidak tersentak
		local yawHalus, pitchHalus = yaw, pitch
		local laju, lajuHalus = Vector3.zero, Vector3.zero
		fovSebelum = kamera.FieldOfView
		local fovTujuan, fovHalus = fovSebelum, fovSebelum
		local zoomTombol, fovCubit, mencubit = 0, fovSebelum, false
		local function aturZoom(nilai)
			fovTujuan = math.clamp(nilai, 10, 100)
		end

		-- Zoom: roda mouse, tombol + / −, Z / X, atau cubit layar
		for i, d in ipairs({ { "+", -1 }, { "−", 1 } }) do
			local b = UI.tombol(gui, d[1], C.input, 48, 48)
			b.Position = UDim2.new(1, -170, 0.5, 30 + (i - 1) * 54)
			b.ZIndex = 50
			b.MouseButton1Down:Connect(function()
				zoomTombol = d[2]
			end)
			b.MouseButton1Up:Connect(function()
				zoomTombol = 0
			end)
			b.MouseLeave:Connect(function()
				zoomTombol = 0
			end)
			table.insert(tombolNaik, b)
		end
		table.insert(freeKon, UserInputService.InputChanged:Connect(function(input, diproses)
			if input.UserInputType == Enum.UserInputType.MouseWheel and not diproses then
				aturZoom(fovTujuan * 0.88 ^ input.Position.Z)
			end
		end))
		table.insert(freeKon, UserInputService.TouchPinch:Connect(function(_, skala, _, keadaan, diproses)
			if keadaan == Enum.UserInputState.Begin then
				mencubit = not diproses
				fovCubit = fovTujuan
			elseif keadaan == Enum.UserInputState.Change and mencubit then
				aturZoom(fovCubit / math.max(skala, 0.05))
			else
				mencubit = false
			end
		end))

		for i, d in ipairs({ { "▲", 1 }, { "▼", -1 } }) do
			local b = UI.tombol(gui, d[1], C.input, 48, 48)
			b.Position = UDim2.new(1, -116, 0.5, 30 + (i - 1) * 54)
			b.ZIndex = 50
			b.MouseButton1Down:Connect(function()
				naik = d[2]
			end)
			b.MouseButton1Up:Connect(function()
				naik = 0
			end)
			b.MouseLeave:Connect(function()
				naik = 0
			end)
			table.insert(tombolNaik, b)
		end

		-- Putar pandangan: tahan klik kanan, atau geser layar di HP
		table.insert(freeKon, UserInputService.InputChanged:Connect(function(input, diproses)
			local mouse = input.UserInputType == Enum.UserInputType.MouseMovement
				and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
			local sentuh = input.UserInputType == Enum.UserInputType.Touch and not diproses and not mencubit
			if mouse or sentuh then
				-- makin dekat zoom, makin pelan putarannya
				local peka = 0.005 * math.clamp(fovHalus / 70, 0.2, 1)
				yaw -= input.Delta.X * peka
				pitch = math.clamp(pitch - input.Delta.Y * peka, -1.5, 1.5)
			end
		end))

		RunService:BindToRenderStep("DoyFreecam", Enum.RenderPriority.Camera.Value + 1, function(dt)
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if root and root ~= dianchor and not root.Anchored then
				root.Anchored = true
				dianchor = root
			end
			UserInputService.MouseBehavior = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
					and Enum.MouseBehavior.LockCurrentPosition
				or Enum.MouseBehavior.Default

			dt = math.min(dt, 1 / 20) -- hindari lompatan saat game patah-patah
			local alfaPutar = 1 - math.exp(-9 * dt)
			yawHalus += (yaw - yawHalus) * alfaPutar
			pitchHalus += (pitch - pitchHalus) * alfaPutar
			local putar = CFrame.fromOrientation(pitchHalus, yawHalus, 0)
			local gerak = Vector3.zero
			if hum and hum.MoveDirection.Magnitude > 0 then
				local datar = CFrame.fromOrientation(0, yawHalus, 0)
				local md = hum.MoveDirection
				gerak = putar.LookVector * md:Dot(datar.LookVector) + putar.RightVector * md:Dot(datar.RightVector)
			end
			local vertikal = naik
			if not UserInputService:GetFocusedTextBox() then
				if UserInputService:IsKeyDown(Enum.KeyCode.E) then
					vertikal = 1
				elseif UserInputService:IsKeyDown(Enum.KeyCode.Q) then
					vertikal = -1
				end
			end
			-- percepatan dan pengereman bertahap
			local tujuan = (gerak + Vector3.new(0, vertikal, 0)) * 40
			-- dihaluskan dua tahap agar awal dan akhir gerakan sama lembutnya
			local alfaGerak = 1 - math.exp(-6 * dt)
			laju = laju:Lerp(tujuan, alfaGerak)
			lajuHalus = lajuHalus:Lerp(laju, alfaGerak)
			freePos += lajuHalus * dt

			local zoom = zoomTombol
			if not UserInputService:GetFocusedTextBox() then
				if UserInputService:IsKeyDown(Enum.KeyCode.Z) then
					zoom = -1
				elseif UserInputService:IsKeyDown(Enum.KeyCode.X) then
					zoom = 1
				end
			end
			if zoom ~= 0 then
				aturZoom(fovTujuan * math.exp(zoom * 1.2 * dt))
			end
			fovHalus *= (fovTujuan / fovHalus) ^ (1 - math.exp(-7 * dt))
			kamera.FieldOfView = fovHalus
			kamera.CameraType = Enum.CameraType.Scriptable
			kamera.CFrame = CFrame.new(freePos) * putar
		end)
	end

	-- Kamera ikut bergerak mengikuti kepala (misalnya saat emote)
	local function ikutKepala(nyala)
		if nyala == headOn then
			return
		end
		headOn = nyala
		if not nyala then
			RunService:UnbindFromRenderStep("DoyHeadcam")
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.CameraOffset = Vector3.zero
			end
			return
		end
		RunService:BindToRenderStep("DoyHeadcam", Enum.RenderPriority.Camera.Value - 1, function()
			local char = player.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local head = char and char:FindFirstChild("Head")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if root and head and hum then
				hum.CameraOffset = root.CFrame:PointToObjectSpace(head.Position) - Vector3.new(0, 1.5, 0)
			end
		end)
	end

	-- Orbit: kamera berputar mengelilingi karakter
	local function orbit(nyala)
		if nyala == orbitOn then
			return
		end
		if nyala and freeOn then
			return false -- matikan free cam dulu
		end
		local kamera = workspace.CurrentCamera
		local function akar()
			local char = player.Character
			return char and char:FindFirstChild("HumanoidRootPart")
		end
		if not nyala then
			orbitOn = false
			RunService:UnbindFromRenderStep("DoyOrbit")
			kamera.CameraType = Enum.CameraType.Custom
			kamera.CameraSubject = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			return
		end
		local root = akar()
		if not root then
			return false
		end
		orbitOn = true
		-- mulai dari posisi kamera sekarang agar tidak meloncat
		local fokus = root.Position + Vector3.new(0, 1.5, 0)
		local beda = kamera.CFrame.Position - fokus
		local sudut = math.atan2(beda.X, beda.Z)
		-- mulai persis dari posisi kamera, lalu bergeser pelan ke jarak yang aman
		local radius = Vector3.new(beda.X, 0, beda.Z).Magnitude
		local tinggi = beda.Y
		local radiusTujuan = math.clamp(radius, 8, 60)
		local tinggiTujuan = math.clamp(tinggi, 1, 30)
		local laju = 0 -- mulai dari diam agar tidak tersentak
		local fokusAntara = fokus
		local arahAwal = kamera.CFrame.Rotation
		local campur = 0
		RunService:BindToRenderStep("DoyOrbit", Enum.RenderPriority.Camera.Value + 1, function(dt)
			local r = akar()
			if not r then
				return
			end
			dt = math.min(dt, 1 / 20) -- hindari lompatan saat game patah-patah
			-- percepatan dan perubahan kecepatan dibuat bertahap
			laju += (lajuOrbit - laju) * (1 - math.exp(-2.5 * dt))
			sudut = (sudut + math.rad(laju) * dt) % (math.pi * 2)

			local alfaJarak = 1 - math.exp(-2 * dt)
			radius += (radiusTujuan - radius) * alfaJarak
			tinggi += (tinggiTujuan - tinggi) * alfaJarak

			-- dihaluskan dua tahap supaya goyangan langkah dan lompatan tidak terasa
			local alfaFokus = 1 - math.exp(-8 * dt)
			fokusAntara = fokusAntara:Lerp(r.Position + Vector3.new(0, 1.5, 0), alfaFokus)
			fokus = fokus:Lerp(fokusAntara, alfaFokus)

			local posisi = fokus + Vector3.new(math.sin(sudut) * radius, tinggi, math.cos(sudut) * radius)
			local hasil = CFrame.lookAt(posisi, fokus)
			-- arah pandang berpindah halus dari arah kamera semula
			campur = math.min(campur + dt / 0.8, 1)
			local t = campur * campur * (3 - 2 * campur)
			kamera.CameraType = Enum.CameraType.Scriptable
			kamera.CFrame = CFrame.new(posisi) * arahAwal:Lerp(hasil.Rotation, t)
		end)
	end

	UI.switch(skK, "Orbit kamera", false, orbit, C.hijau)
	UI.barisGeser(skK, "Kecepatan orbit", lajuOrbit, 5, 180, "°/dtk", function(v)
		lajuOrbit = v
	end)

	UI.switch(skK, "Free cam", false, freecam, C.hijau)
	UI.switch(skK, "Kamera ikuti gerakan kepala", false, ikutKepala, C.hijau)
	UI.catatan(skK, "Free cam: WASD atau joystick untuk bergerak, E/Q atau tombol ▲▼ untuk naik turun, tahan klik kanan atau geser layar untuk melihat. Zoom: roda mouse, Z/X, tombol + −, atau cubit layar.")

	-- Performa
	local skP = UI.seksi(HAL.grafik, "Performa")
	local function hemat(obj)
		local properti = nil
		if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
			properti = "Enabled"
		elseif obj:IsA("PostEffect") then
			properti = "Enabled"
		elseif obj:IsA("BasePart") then
			properti = "CastShadow"
		end
		if properti and obj[properti] and not asli[obj] then
			asli[obj] = { properti, obj[properti] }
			obj[properti] = false
		end
	end
	local function modeHemat(nyala)
		if koneksiHemat then
			koneksiHemat:Disconnect()
			koneksiHemat = nil
		end
		if nyala then
			for _, induk in ipairs({ workspace, Lighting }) do
				for _, obj in ipairs(induk:GetDescendants()) do
					pcall(hemat, obj)
				end
			end
			koneksiHemat = workspace.DescendantAdded:Connect(function(obj)
				pcall(hemat, obj)
			end)
		else
			for obj, d in pairs(asli) do
				pcall(function()
					obj[d[1]] = d[2]
				end)
			end
			table.clear(asli)
		end
	end
	UI.switch(skP, "Mode hemat grafis (anti lag)", false, modeHemat, C.hijau)

	local function tampilHud(nyala)
		if koneksiHud then
			koneksiHud:Disconnect()
			koneksiHud = nil
		end
		if hud then
			hud:Destroy()
			hud = nil
		end
		if not nyala then
			return
		end
		hud = UI.label(gui, "", 13, C.teks, Enum.Font.BuilderSansBold)
		hud.Size = UDim2.fromOffset(230, 26)
		hud.Position = UDim2.new(0.5, -115, 0, 8)
		hud.BackgroundColor3 = C.side
		hud.BackgroundTransparency = 0.2
		hud.TextXAlignment = Enum.TextXAlignment.Center
		Instance.new("UICorner", hud).CornerRadius = UDim.new(0, 8)
		local frame, waktu = 0, 0
		koneksiHud = RunService.RenderStepped:Connect(function(dt)
			frame += 1
			waktu += dt
			if waktu >= 0.5 then
				hud.Text = string.format(
					"FPS %d  •  Ping %d ms  •  %s",
					math.floor(frame / waktu + 0.5),
					math.floor(player:GetNetworkPing() * 2000),
					os.date("%H:%M")
				)
				frame, waktu = 0, 0
			end
		end)
	end
	UI.switch(skP, "Tampilkan FPS, ping, dan jam", false, tampilHud, C.hijau)

	function UI.bersihkanEkstra()
		jamNormal()
		freecam(false)
		orbit(false)
		ikutKepala(false)
		fovNormal()
		zoomJauh(false)
		modeHemat(false)
		tampilHud(false)
	end
end

----------------------------------------------------------------
-- PETA: sudut pandang orang pertama sambil memegang peta
----------------------------------------------------------------
;(function()
	local LEBAR = 448 -- lebar gambar peta (piksel)
	local SEL, SEL_LAIN = 112, 48 -- titik per sisi: petamu / peta pemain lain
	local jangkauan = 600 -- lebar area peta (stud)
	local KODE_PETA = 0.0263 -- sinyal "sedang memegang peta"
	local KODE_SC = 0.0137 -- sinyal pengguna script (sama dengan logo)
	local aktifPeta, jalan = false, true
	local papanSaya, papan = nil, nil
	local daftarPapan = {} -- [Player] = papan peta di tangannya
	local pengguna, pegang = {}, {}
	local koneksiPeta = {}
	local sinyal, pemilikSinyal = nil, nil
	local pelepasKursor = nil
	local konKlik = {} -- koneksi klik/ketuk pada peta
	local pesan, pesanSampai = "", 0
	local pusat = nil
	local modeAsli, zoomAsli = nil, nil

	local function akar()
		local char = player.Character
		return char and char:FindFirstChild("HumanoidRootPart")
	end

	local function teks(induk, isi, pos, ukuran, besar, warna)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Text, l.Position, l.Size = isi, pos, ukuran
		l.TextColor3, l.TextSize, l.Font = warna or Color3.fromRGB(70, 45, 25), besar, Enum.Font.BuilderSansBold
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.Parent = induk
		return l
	end

	-- Warna permukaan tanah di satu titik, dibaca dari map yang sedang dimainkan
	local function warnaDi(x, z, atas, abaikan)
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local daftar = table.clone(abaikan)
		for _ = 1, 15 do
			params.FilterDescendantsInstances = daftar
			local r = workspace:Raycast(Vector3.new(x, atas, z), Vector3.new(0, -900, 0), params)
			if not r then break end
			local o = r.Instance
			local warna
			if o:IsA("Terrain") then
				if r.Material == Enum.Material.Water then
					warna = o.WaterColor
				else
					warna = o:GetMaterialColor(r.Material)
				end
			elseif o.Transparency < 0.6 then
				warna = o.Color
			end
			if warna then
				-- makin tinggi makin terang agar bangunan dan bukit terlihat
				local tinggi = math.clamp((r.Position.Y - (atas - 250)) / 120, -0.3, 0.3)
				return warna:Lerp(tinggi > 0 and Color3.new(1, 1, 1) or Color3.new(0, 0, 0), math.abs(tinggi))
			end
			table.insert(daftar, o)
		end
		return Color3.fromRGB(196, 176, 135) -- kosong: warna kertas
	end

	-- Gambar satu baris: titik bersebelahan yang warnanya sama digabung agar ringan
	local function gambarGaris(o, warna, b)
		for _, f in ipairs(o.garis[b] or {}) do
			f:Destroy()
		end
		o.garis[b] = {}
		local ukuran = LEBAR / o.sel
		local awal = 1
		for k = 2, o.sel + 1 do
			if k > o.sel or warna[k] ~= warna[awal] then
				local f = Instance.new("Frame")
				f.Position = UDim2.fromOffset((awal - 1) * ukuran, (b - 1) * ukuran)
				f.Size = UDim2.fromOffset(math.ceil((k - awal) * ukuran), math.ceil(ukuran))
				f.BorderSizePixel = 0
				f.BackgroundColor3 = warna[awal]
				f.Parent = o.kanvas
				table.insert(o.garis[b], f)
				awal = k
			end
		end
	end

	local function pindaiPapan(o, posisi, lebar)
		o.sesi += 1
		local ini = o.sesi
		o.pusat, o.lebar = posisi, lebar
		task.spawn(function()
			local abaikan = {}
			for _, pl in ipairs(Players:GetPlayers()) do
				if pl.Character then
					table.insert(abaikan, pl.Character)
				end
			end
			local mulai = os.clock()
			for b = 1, o.sel do
				local warna = {}
				for k = 1, o.sel do
					local x = posisi.X + ((k - 0.5) / o.sel - 0.5) * lebar
					local z = posisi.Z + ((b - 0.5) / o.sel - 0.5) * lebar
					local c = warnaDi(x, z, posisi.Y + 250, abaikan)
					-- bulatkan warna supaya titik yang mirip bisa digabung
					warna[k] = Color3.new(
						math.floor(c.R * 24 + 0.5) / 24,
						math.floor(c.G * 24 + 0.5) / 24,
						math.floor(c.B * 24 + 0.5) / 24
					)
					-- beri jeda agar game tidak patah-patah
					if os.clock() - mulai > 0.006 then
						task.wait()
						if ini ~= o.sesi then return end
						mulai = os.clock()
					end
				end
				if ini ~= o.sesi then return end
				gambarGaris(o, warna, b)
			end
		end)
	end

	local function pindai()
		local r = akar()
		if r and papanSaya then
			pusat = r.Position
			pindaiPapan(papanSaya, pusat, jangkauan)
		end
	end

	local function buatPapan(milikSaya)
		local folder = Instance.new("Folder")
		folder.Name = "DoyProject_Peta"
		folder.Parent = workspace

		local p = Instance.new("Part")
		p.Size = Vector3.new(2, 2 * 538 / 480, 0.04)
		p.Color = Color3.fromRGB(222, 202, 160)
		p.Material = Enum.Material.SmoothPlastic
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Parent = folder

		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Back -- menghadap ke pemegangnya
		sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		sg.CanvasSize = Vector2.new(480, 538)
		sg.AlwaysOnTop = milikSaya
		sg.LightInfluence = 0
		sg.Parent = p

		local kertas = Instance.new("Frame")
		kertas.Size = UDim2.fromScale(1, 1)
		kertas.BackgroundColor3 = p.Color
		kertas.BorderSizePixel = 0
		kertas.Parent = sg

		local judul = teks(kertas, "PETA", UDim2.fromOffset(16, 6), UDim2.fromOffset(448, 34), 24)
		task.spawn(function()
			local ok, info = pcall(function()
				return MarketplaceService:GetProductInfo(game.PlaceId)
			end)
			if ok and info and judul.Parent then
				judul.Text = info.Name
			end
		end)

		local gambar = Instance.new("Frame")
		gambar.Position = UDim2.fromOffset(16, 46)
		gambar.Size = UDim2.fromOffset(LEBAR, LEBAR)
		gambar.BackgroundColor3 = Color3.fromRGB(196, 176, 135)
		gambar.BorderSizePixel = 3
		gambar.BorderColor3 = Color3.fromRGB(100, 70, 40)
		gambar.ClipsDescendants = true
		gambar.Parent = kertas
		teks(gambar, "U", UDim2.new(0.5, -15, 0, 2), UDim2.fromOffset(30, 24), 22, Color3.new(1, 1, 1)).ZIndex = 3

		return {
			folder = folder, part = p, gui = sg, kanvas = gambar,
			koordinat = teks(kertas, "", UDim2.fromOffset(16, 500), UDim2.fromOffset(448, 30), 20),
			sel = milikSaya and SEL or SEL_LAIN,
			garis = {}, tanda = {}, sesi = 0, pusat = nil, lebar = jangkauan,
		}
	end

	local function hapusPapan(o)
		o.sesi += 1
		o.folder:Destroy()
	end

	-- Panah dan DisplayName setiap pengguna script, mengikuti gerak karakternya
	local function perbaruiTanda(o, pemegang)
		if not o.pusat then return end
		for p in pairs(pengguna) do
			local r = p.Parent and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			local t = o.tanda[p]
			if r then
				if not t then
					local warna = p == pemegang and Color3.fromRGB(235, 30, 30) or Color3.fromRGB(30, 110, 255)
					local panah = teks(o.kanvas, "▲", UDim2.fromOffset(0, 0), UDim2.fromOffset(30, 30), 28, warna)
					local nama = teks(o.kanvas, p.DisplayName, UDim2.fromOffset(0, 0), UDim2.fromOffset(150, 20), 17, Color3.new(1, 1, 1))
					for _, l in ipairs({ panah, nama }) do
						l.AnchorPoint = Vector2.new(0.5, 0.5)
						l.TextStrokeTransparency = 0
						l.TextStrokeColor3 = Color3.new(0, 0, 0)
						l.ZIndex = p == pemegang and 5 or 4
					end
					t = { panah = panah, nama = nama }
					o.tanda[p] = t
				end
				local d = r.Position - o.pusat
				-- di luar area peta: ditahan di tepi dan dibuat samar
				local fx, fz = 0.5 + d.X / o.lebar, 0.5 + d.Z / o.lebar
				local luar = fx < 0 or fx > 1 or fz < 0 or fz > 1
				fx, fz = math.clamp(fx, 0.04, 0.96), math.clamp(fz, 0.04, 0.96)
				t.panah.Position = UDim2.fromScale(fx, fz)
				t.nama.Position = UDim2.new(fx, 0, fz, fz > 0.9 and -22 or 22)
				local arah = r.CFrame.LookVector
				t.panah.Rotation = math.deg(math.atan2(arah.X, -arah.Z))
				t.panah.TextTransparency = luar and 0.45 or 0
				t.panah.Visible, t.nama.Visible = true, true
			elseif t then
				t.panah.Visible, t.nama.Visible = false, false
			end
		end
		for p, t in pairs(o.tanda) do
			if not pengguna[p] then
				t.panah:Destroy()
				t.nama:Destroy()
				o.tanda[p] = nil
			end
		end
	end

	-- Sendi lengan (Motor6D, atau AnimationConstraint pada avatar model baru)
	local function sendi(char, bagianNama, namaSendi)
		local b = char:FindFirstChild(bagianNama)
		local j = b and b:FindFirstChild(namaSendi)
		if j and (j:IsA("Motor6D") or j:IsA("AnimationConstraint")) then
			return j
		end
	end

	-- Kedua lengan avatar diangkat ke depan seperti memegang peta.
	-- lepas = true mengembalikan sendi ke posisi normal.
	local function poseLengan(p, lepas)
		local char = p.Character
		if not char then return end
		local function atur(j, cf)
			if j then
				j.Transform = lepas and CFrame.identity or cf
			end
		end
		if char:FindFirstChild("RightUpperArm") then -- R15
			-- badan atas ditenangkan agar tangan tidak terayun saat jalan/lari
			atur(sendi(char, "LowerTorso", "Root"), CFrame.identity)
			atur(sendi(char, "UpperTorso", "Waist"), CFrame.identity)
			for _, s in ipairs({ "Right", "Left" }) do
				local k = s == "Right" and -1 or 1
				atur(sendi(char, s .. "UpperArm", s .. "Shoulder"),
					CFrame.Angles(math.rad(60), 0, k * math.rad(4)))
				atur(sendi(char, s .. "LowerArm", s .. "Elbow"), CFrame.Angles(math.rad(40), 0, 0))
				atur(sendi(char, s .. "Hand", s .. "Wrist"), CFrame.identity)
			end
		else -- R6
			atur(sendi(char, "HumanoidRootPart", "RootJoint"), CFrame.identity)
			atur(sendi(char, "Torso", "Right Shoulder"), CFrame.Angles(0, 0, math.rad(80)))
			atur(sendi(char, "Torso", "Left Shoulder"), CFrame.Angles(0, 0, math.rad(-80)))
		end
	end

	-- Tempelkan peta di antara kedua tangan
	local function tempelPapan(o, p, lebarPeta)
		local char = p.Character
		local r = char and char:FindFirstChild("HumanoidRootPart")
		local kanan = char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
		local kiri = char and (char:FindFirstChild("LeftHand") or char:FindFirstChild("Left Arm"))
		local head = char and char:FindFirstChild("Head")
		if not (r and kanan and kiri) then
			o.gui.Enabled, o.part.Transparency = false, 1
			return
		end
		local function ujung(t)
			return t.Name:find("Arm") and (t.CFrame * CFrame.new(0, -t.Size.Y / 2, 0)).Position or t.Position
		end
		-- ikut tersembunyi jika avatarnya disembunyikan (Hide Avatar)
		local sembunyi = p ~= player and head ~= nil and head.Transparency >= 1
		o.gui.Enabled, o.part.Transparency = not sembunyi, sembunyi and 1 or 0
		local tinggi = lebarPeta * 538 / 480
		o.part.Size = Vector3.new(lebarPeta, tinggi, 0.04)
		local tengah = (ujung(kanan) + ujung(kiri)) / 2
		-- posisi peta disimpan relatif terhadap badan lalu dihaluskan,
		-- jadi getaran kecil dari animasi tidak ikut terbawa
		local sekarang = os.clock()
		local target = r.CFrame:PointToObjectSpace(tengah)
		if o.char ~= char or not o.rel then
			o.char, o.rel, o.waktu = char, target, sekarang
		else
			o.rel = o.rel:Lerp(target, 1 - math.exp(-4 * math.min(sekarang - o.waktu, 0.1)))
		end
		o.waktu = sekarang
		o.part.CFrame = CFrame.new(r.CFrame:PointToWorldSpace(o.rel)) * r.CFrame.Rotation
			* CFrame.Angles(math.rad(-15), 0, 0) * CFrame.new(0, tinggi * 0.38, 0)
	end

	-- Orang pertama mengunci kursor di tengah layar; lepaskan selama klik kanan tidak ditahan
	local function bebaskanKursor()
		local putar = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
		if pelepasKursor then
			pelepasKursor.Visible = not putar
		end
		UserInputService.MouseBehavior = putar and Enum.MouseBehavior.LockCurrentPosition
			or Enum.MouseBehavior.Default
		UserInputService.MouseIconEnabled = true
	end

	local function animatorDari(p)
		local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		return hum and hum:FindFirstChildOfClass("Animator"), hum
	end

	-- Penanda animasi yang ikut tereplikasi ke pengguna lain
	local function aturSinyal()
		local animator, hum = animatorDari(player)
		if aktifPeta and animator then
			if pemilikSinyal == animator and sinyal and sinyal.IsPlaying then return end
			local a = Instance.new("Animation")
			a.AnimationId = hum.RigType == Enum.HumanoidRigType.R15 and "rbxassetid://507770818"
				or "rbxassetid://129423131"
			sinyal = animator:LoadAnimation(a)
			sinyal.Priority = Enum.AnimationPriority.Core
			sinyal.Looped = true
			sinyal:Play(0, 0.001, KODE_PETA)
			pemilikSinyal = animator
		elseif sinyal then
			sinyal:Stop(0)
			sinyal, pemilikSinyal = nil, nil
		end
	end

	-- Cari siapa saja pengguna script dan siapa yang sedang memegang peta
	local function periksa()
		local baruPengguna, baruPegang = { [player] = true }, {}
		for _, p in ipairs(Players:GetPlayers()) do
			local animator = p ~= player and animatorDari(p)
			if animator then
				for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
					if math.abs(t.Speed - KODE_SC) < 0.0005 then
						baruPengguna[p] = true
					elseif math.abs(t.Speed - KODE_PETA) < 0.0005 then
						baruPengguna[p], baruPegang[p] = true, true
					end
				end
			end
		end
		for p in pairs(pegang) do
			if not baruPegang[p] then
				poseLengan(p, true)
			end
		end
		pengguna, pegang = baruPengguna, baruPegang

		-- peta pemain lain hanya dibuat jika jaraknya dekat
		local saya = akar()
		for p, o in pairs(daftarPapan) do
			local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if not (pegang[p] and r and saya and (r.Position - saya.Position).Magnitude < 80) then
				hapusPapan(o)
				daftarPapan[p] = nil
			end
		end
		for p in pairs(pegang) do
			local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if r and saya and (r.Position - saya.Position).Magnitude < 80 then
				local o = daftarPapan[p]
				if not o then
					o = buatPapan(false)
					daftarPapan[p] = o
				end
				local d = o.pusat and (r.Position - o.pusat)
				if not d or math.abs(d.X) > o.lebar * 0.4 or math.abs(d.Z) > o.lebar * 0.4 then
					pindaiPapan(o, r.Position, 600)
				end
			end
		end
	end

	-- pose diulang tiap frame setelah animasi agar tidak tertimpa
	table.insert(koneksiPeta, RunService.Stepped:Connect(function()
		for p in pairs(pegang) do
			pcall(poseLengan, p)
		end
		if aktifPeta then
			pcall(poseLengan, player)
		end
	end))

	table.insert(koneksiPeta, RunService.RenderStepped:Connect(function()
		for p, o in pairs(daftarPapan) do
			tempelPapan(o, p, 2)
			perbaruiTanda(o, p)
		end
	end))

	task.spawn(function()
		while jalan do
			pcall(aturSinyal)
			pcall(periksa)
			task.wait(0.4)
		end
	end)

	local function langkah()
		bebaskanKursor()
		local char = player.Character
		if not char or not papanSaya then return end
		-- orang pertama menyembunyikan badan sendiri: tampilkan lagi lengannya
		for _, b in ipairs(char:GetChildren()) do
			if b:IsA("BasePart") and (b.Name:find("Arm") or b.Name:find("Hand")) then
				b.LocalTransparencyModifier = 0
			end
		end
		-- peta diperkecil di layar sempit (HP posisi tegak)
		local layar = workspace.CurrentCamera.ViewportSize
		tempelPapan(papanSaya, player, layar.X < layar.Y and 1.3 or 2)

		local r = akar()
		if not r or not pusat then return end
		local d = r.Position - pusat
		-- mendekati tepi peta: gambar ulang di posisi baru
		if math.abs(d.X) > jangkauan * 0.4 or math.abs(d.Z) > jangkauan * 0.4 then
			pindai()
		end
		perbaruiTanda(papanSaya, player)
		papanSaya.koordinat.Text = os.clock() < pesanSampai and pesan
			or string.format("Posisimu:  X %d   Z %d", r.Position.X, r.Position.Z)
	end

	local function lapor(isi)
		pesan, pesanSampai = isi, os.clock() + 2.5
	end

	-- Ubah titik di layar menjadi posisi pada gambar peta (0 sampai 1)
	local function titikPeta(x, y)
		if not papan then return nil end
		-- abaikan klik pada jendela DoyProject
		if main.Visible then
			local p, u = main.AbsolutePosition, main.AbsoluteSize
			if x >= p.X and x <= p.X + u.X and y >= p.Y and y <= p.Y + u.Y then
				return nil
			end
		end
		local sinar = workspace.CurrentCamera:ScreenPointToRay(x, y)
		local asal = papan.CFrame:PointToObjectSpace(sinar.Origin)
		local arah = papan.CFrame:VectorToObjectSpace(sinar.Direction)
		if math.abs(arah.Z) < 1e-4 then return nil end
		local t = (papan.Size.Z / 2 - asal.Z) / arah.Z
		if t < 0 then return nil end
		local kena = asal + arah * t
		-- kanvas 480x538, gambar peta mulai di (16, 46)
		local fx = ((kena.X / papan.Size.X + 0.5) * 480 - 16) / LEBAR
		local fz = ((0.5 - kena.Y / papan.Size.Y) * 538 - 46) / LEBAR
		if fx < 0 or fx > 1 or fz < 0 or fz > 1 then return nil end
		return fx, fz
	end

	local function teleportKe(fx, fz)
		local char = player.Character
		local root = akar()
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (root and hum and pusat) or hum.Health <= 0 then return end
		local asal = pusat
		local x = asal.X + (fx - 0.5) * jangkauan
		local z = asal.Z + (fz - 0.5) * jangkauan
		lapor("Teleport...")
		pcall(function()
			player:RequestStreamAroundAsync(Vector3.new(x, asal.Y, z), 3)
		end)
		if not aktifPeta or not root.Parent then return end

		local abaikan = {}
		for _, pl in ipairs(Players:GetPlayers()) do
			if pl.Character then
				table.insert(abaikan, pl.Character)
			end
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local tanah = nil
		for _ = 1, 40 do
			params.FilterDescendantsInstances = abaikan
			local r = workspace:Raycast(Vector3.new(x, asal.Y + 250, z), Vector3.new(0, -900, 0), params)
			if not r then break end
			-- barrier tersembunyi (hampir tak terlihat) dilewati
			local o = r.Instance
			if o:IsA("Terrain") or (o.CanCollide and o.Transparency < 0.9) then
				tanah = r.Position
				break
			end
			table.insert(abaikan, r.Instance)
		end
		if not tanah then
			lapor("Tidak ada pijakan di titik itu")
			return
		end

		if UI.hentikanTempel then
			UI.hentikanTempel()
		end
		if hum.SeatPart then
			hum.Sit = false
			task.wait(0.1)
		end
		local naik = math.max(hum.HipHeight + root.Size.Y / 2, 3) + 0.5
		char:PivotTo(CFrame.new(tanah + Vector3.new(0, naik, 0)) * root.CFrame.Rotation)
		root.AssemblyLinearVelocity = Vector3.zero
		lapor(string.format("Teleport ke X %d   Z %d", x, z))
	end

	-- Klik kiri atau ketukan singkat (bukan geseran) pada peta = teleport
	local function pasangKlik()
		local tekan = {}
		local function sah(input)
			return input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
		end
		table.insert(konKlik, UserInputService.InputBegan:Connect(function(input, diproses)
			if not diproses and sah(input) then
				tekan[input] = Vector2.new(input.Position.X, input.Position.Y)
			end
		end))
		table.insert(konKlik, UserInputService.InputEnded:Connect(function(input)
			local awal = tekan[input]
			tekan[input] = nil
			if not awal then return end
			local akhir = Vector2.new(input.Position.X, input.Position.Y)
			if (akhir - awal).Magnitude > 12 then return end
			local fx, fz = titikPeta(akhir.X, akhir.Y)
			if fx then
				teleportKe(fx, fz)
			end
		end))
	end

	local function matikanPeta()
		if not aktifPeta then return end
		aktifPeta = false
		RunService:UnbindFromRenderStep("DoyPeta")
		for _, k in ipairs(konKlik) do
			k:Disconnect()
		end
		table.clear(konKlik)
		if pelepasKursor then
			pelepasKursor:Destroy()
			pelepasKursor = nil
		end
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		if papanSaya then
			hapusPapan(papanSaya)
			papanSaya, papan = nil, nil
		end
		pcall(poseLengan, player, true)
		pcall(aturSinyal)
		player.CameraMode = modeAsli
		-- dorong kamera keluar lagi ke orang ketiga
		player.CameraMinZoomDistance = math.min(12, player.CameraMaxZoomDistance)
		task.delay(0.2, function()
			player.CameraMinZoomDistance = zoomAsli
		end)
	end

	local function nyalakanPeta()
		if aktifPeta then return end
		if not akar() then return false end
		aktifPeta = true
		modeAsli, zoomAsli = player.CameraMode, player.CameraMinZoomDistance
		player.CameraMode = Enum.CameraMode.LockFirstPerson
		papanSaya = buatPapan(true)
		papan = papanSaya.part
		aturSinyal()
		-- tombol "Modal" tak terlihat: membuat Roblox melepas kunci kursor
		pelepasKursor = Instance.new("TextButton")
		pelepasKursor.Name = "PelepasKursor"
		pelepasKursor.Size = UDim2.fromOffset(0, 0)
		pelepasKursor.BackgroundTransparency = 1
		pelepasKursor.Text = ""
		pelepasKursor.Modal = true
		pelepasKursor.Parent = gui
		pindai()
		pasangKlik()
		RunService:BindToRenderStep("DoyPeta", Enum.RenderPriority.Camera.Value + 2, langkah)
		return true
	end

	local seksi = UI.seksi(HAL.peta, "Peta")
	UI.switch(seksi, "Pegang peta", false, function(nyala)
		if nyala then
			return nyalakanPeta()
		end
		matikanPeta()
	end, C.hijau)
	UI.barisGeser(seksi, "Luas Area Peta", jangkauan, 200, 1500, "stud", function(v)
		jangkauan = v
		if aktifPeta then pindai() end
	end)
	local segar = UI.tombol(seksi, "Gambar Ulang Peta", C.aksen)
	segar.Size = UDim2.new(1, 0, 0, 32)
	UI.tambah(seksi, segar)
	segar.MouseButton1Click:Connect(function()
		if aktifPeta then pindai() end
	end)
	UI.catatan(seksi, "Panah merah adalah kamu, panah biru pengguna script lain. Peta di tanganmu juga terlihat oleh sesama pengguna script. Bagian atas peta adalah utara. Di PC, kursor bebas digerakkan; tahan klik kanan untuk memutar pandangan. Klik atau ketuk peta untuk teleport ke titik itu.")

	UI.matikanPeta = matikanPeta

	function UI.bersihkanPeta()
		matikanPeta()
		jalan = false
		for _, k in ipairs(koneksiPeta) do
			k:Disconnect()
		end
		table.clear(koneksiPeta)
		for p in pairs(pegang) do
			pcall(poseLengan, p, true)
		end
		table.clear(pegang)
		for _, o in pairs(daftarPapan) do
			hapusPapan(o)
		end
		table.clear(daftarPapan)
	end
end)()

----------------------------------------------------------------
-- HIDE AVATAR: sembunyikan avatar pemain lain (hanya di layar sendiri)
----------------------------------------------------------------
;(function()
	local hal = HAL.hide
	local pilihan = {} -- [UserId] = true
	local semua = false -- true = termasuk pemain yang baru masuk
	local disimpan = {} -- [Player] = { [objek] = { properti, nilai asli } }
	local baris, koneksi = {}, {}

	local function disembunyikan(p)
		return semua or pilihan[p.UserId] == true
	end

	local function ubah(data, obj, properti, nilai)
		if obj[properti] ~= nilai then
			if not data[obj] then
				data[obj] = { properti, obj[properti] }
			end
			obj[properti] = nilai
		end
	end

	local function sembunyikan(p)
		local char = p.Character
		if not char then return end
		-- Jangan pakai tabel lemah: di Roblox entri berkunci Instance bisa hilang
		-- sendiri, sehingga nilai asli tidak bisa dikembalikan.
		local simpanan = disimpan[p]
		if not simpanan or simpanan.char ~= char then
			simpanan = { char = char, data = {} } -- karakter baru (respawn)
			disimpan[p] = simpanan
		end
		local data = simpanan.data
		for _, o in ipairs(char:GetDescendants()) do
			if o:IsA("BasePart") or o:IsA("Decal") then
				ubah(data, o, "Transparency", 1)
			elseif o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") or o:IsA("Fire")
				or o:IsA("Smoke") or o:IsA("Sparkles") or o:IsA("Highlight")
				or o:IsA("BillboardGui") or o:IsA("SurfaceGui") then
				ubah(data, o, "Enabled", false)
			elseif o:IsA("Humanoid") then
				-- nama dan bar darah di atas kepala
				ubah(data, o, "DisplayDistanceType", Enum.HumanoidDisplayDistanceType.None)
			end
		end
	end

	local function tampilkan(p)
		for obj, d in pairs(disimpan[p] and disimpan[p].data or {}) do
			pcall(function()
				obj[d[1]] = d[2]
			end)
		end
		disimpan[p] = nil
	end

	local function terapkan()
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then
				if disembunyikan(p) then
					pcall(sembunyikan, p)
				elseif disimpan[p] then
					tampilkan(p)
				end
			end
		end
	end

	-- Kotak centang "pilih semua"
	local btnSemua = UI.tombol(hal, "", C.kartuItem, 0, 36)
	btnSemua.Size = UDim2.new(1, 0, 0, 36)

	local cari = UI.input(hal, "", "Cari nama pemain")
	cari.Position = UDim2.new(0, 0, 0, 42)
	cari.Size = UDim2.new(1, 0, 0, 32)

	local daftar = Instance.new("ScrollingFrame")
	daftar.Position = UDim2.new(0, 0, 0, 80)
	daftar.Size = UDim2.new(1, 0, 1, -112)
	daftar.BackgroundColor3 = C.kartu
	daftar.BorderSizePixel = 0
	daftar.ScrollBarThickness = 4
	daftar.CanvasSize = UDim2.new(0, 0, 0, 0)
	daftar.AutomaticCanvasSize = Enum.AutomaticSize.Y
	daftar.Parent = hal
	Instance.new("UICorner", daftar).CornerRadius = UDim.new(0, 12)
	local susun = Instance.new("UIListLayout")
	susun.Padding = UDim.new(0, 4)
	susun.SortOrder = Enum.SortOrder.Name
	susun.Parent = daftar

	local info = UI.info(hal, "")

	local function segarTanda()
		local jumlah, total = 0, 0
		for p, b in pairs(baris) do
			local ya = disembunyikan(p)
			b.centang.Text = ya and "☑" or "☐"
			b.tombol.BackgroundColor3 = ya and C.aksen or C.kartuItem
		end
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then
				total += 1
				if disembunyikan(p) then
					jumlah += 1
				end
			end
		end
		btnSemua.Text = (semua and "☑" or "☐") .. "  Pilih semua"
		info.Text = jumlah .. " dari " .. total .. " pemain disembunyikan."
	end

	local function bangun()
		for _, b in pairs(baris) do
			b.tombol:Destroy()
		end
		table.clear(baris)
		local kata = string.lower(cari.Text)
		for _, p in ipairs(Players:GetPlayers()) do
			local gabung = string.lower(p.DisplayName .. " " .. p.Name)
			if p ~= player and string.find(gabung, kata, 1, true) then
				local t = Instance.new("TextButton")
				t.Name = gabung
				t.Size = UDim2.new(1, 0, 0, 40)
				t.BorderSizePixel = 0
				t.AutoButtonColor = false
				t.Text = ""
				t.Parent = daftar
				Instance.new("UICorner", t).CornerRadius = UDim.new(0, 8)
				local centang = UI.label(t, "☐", 20, C.teks)
				centang.Position = UDim2.new(0, 10, 0, 0)
				centang.Size = UDim2.new(0, 26, 1, 0)
				local nama = UI.label(t, p.DisplayName .. "  (@" .. p.Name .. ")", 13, C.teks)
				nama.Position = UDim2.new(0, 42, 0, 0)
				nama.Size = UDim2.new(1, -48, 1, 0)
				nama.TextTruncate = Enum.TextTruncate.AtEnd
				t.MouseButton1Click:Connect(function()
					if semua then
						-- lepas satu pemain: pilihan lainnya tetap tercentang
						semua = false
						for _, lain in ipairs(Players:GetPlayers()) do
							pilihan[lain.UserId] = true
						end
					end
					pilihan[p.UserId] = not pilihan[p.UserId] or nil
					terapkan()
					segarTanda()
				end)
				baris[p] = { tombol = t, centang = centang }
			end
		end
		segarTanda()
	end

	btnSemua.MouseButton1Click:Connect(function()
		semua = not semua
		table.clear(pilihan)
		terapkan()
		segarTanda()
	end)
	cari:GetPropertyChangedSignal("Text"):Connect(bangun)
	table.insert(koneksi, Players.PlayerAdded:Connect(function()
		task.defer(bangun)
	end))
	table.insert(koneksi, Players.PlayerRemoving:Connect(function(p)
		disimpan[p] = nil
		task.defer(bangun)
	end))

	-- diulang berkala agar respawn dan aksesori baru ikut tersembunyi
	local lewat = 0
	table.insert(koneksi, RunService.Heartbeat:Connect(function(dt)
		lewat += dt
		if lewat >= 0.25 then
			lewat = 0
			terapkan()
		end
	end))
	bangun()

	function UI.bersihkanHide()
		for _, k in ipairs(koneksi) do
			k:Disconnect()
		end
		table.clear(koneksi)
		semua = false
		table.clear(pilihan)
		terapkan()
	end
end)()

-- Perbesar semua tulisan di jendela, termasuk yang dibuat belakangan
do
	local sudah = setmetatable({}, { __mode = "k" })
	local function perbesar(o)
		if sudah[o] or not (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) then
			return
		end
		if o:IsDescendantOf(miniLogo) then
			return
		end
		sudah[o] = true
		o.TextSize += o.TextSize <= 14 and 2 or 1
	end
	for _, o in ipairs(gui:GetDescendants()) do
		perbesar(o)
	end
	gui.DescendantAdded:Connect(function(o)
		-- ditunda agar ukuran asli selesai diatur dulu
		task.defer(perbesar, o)
	end)
end

-- Kartu dibuat agak tembus pandang, termasuk yang dibuat belakangan
do
	local TEMBUS_KARTU = 0.25 -- 0 = solid, 1 = hilang
	local warnaKartu = { C.kartu, C.kartuItem, C.input, Color3.fromRGB(36, 27, 81) }
	local function tembus(o)
		if not o:IsA("GuiObject") or o:IsDescendantOf(miniLogo) or o.BackgroundTransparency >= TEMBUS_KARTU then
			return
		end
		if table.find(warnaKartu, o.BackgroundColor3) then
			o.BackgroundTransparency = TEMBUS_KARTU
		end
	end
	for _, o in ipairs(gui:GetDescendants()) do
		tembus(o)
	end
	gui.DescendantAdded:Connect(function(o)
		task.defer(tembus, o)
	end)
end

-- SUARA KLIK: bunyi "pop" pendek dibuat sendiri (WAV), hanya terdengar olehmu
do
	local nyala = true
	local buka = getcustomasset or getsynasset
	local function angka(n, byte)
		local t = {}
		for i = 1, byte do
			t[i] = string.char(n % 256)
			n = math.floor(n / 256)
		end
		return table.concat(t)
	end

	-- nada awal (Hz), perubahan nada, jumlah sampel, kecepatan redam
	local function buatSuara(nama, nada, geser, jumlah, redam, volume)
		local suara = Instance.new("Sound")
		suara.Name = "DoyProject_" .. nama
		suara.Volume = volume
		suara.SoundId = "rbxasset://sounds/clickfast.wav" -- cadangan
		suara.Parent = gui
		if buka and writefile then
			pcall(function()
				local RATE, data, fase = 22050, {}, 0
				for i = 0, jumlah - 1 do
					local t = i / RATE
					fase += 2 * math.pi * (nada + geser * t) / RATE
					local amp = math.min(1, i / 40) * math.exp(-t * redam)
					data[i + 1] = angka(math.floor(math.sin(fase) * amp * 26000) % 65536, 2)
				end
				local isi = table.concat(data)
				local berkas = "doyproject_" .. nama .. ".wav"
				writefile(berkas, "RIFF" .. angka(36 + #isi, 4) .. "WAVEfmt "
					.. angka(16, 4) .. angka(1, 2) .. angka(1, 2) .. angka(RATE, 4) .. angka(RATE * 2, 4)
					.. angka(2, 2) .. angka(16, 2) .. "data" .. angka(#isi, 4) .. isi)
				suara.SoundId = buka(berkas)
			end)
		end
		return suara
	end

	local suara = buatSuara("klik", 900, -5000, 1400, 75, 0.6) -- "pop" turun
	local lewat = buatSuara("lewat", 1500, 9000, 800, 110, 0.3) -- "tik" naik, lebih pelan
	-- tanpa suara buatan sendiri, cadangan dibedakan lewat tinggi nadanya
	if lewat.SoundId == suara.SoundId then
		lewat.PlaybackSpeed = 1.6
	end

	-- minimize: "wush" turun; maximize: "wush" naik
	local tutup = buatSuara("minimize", 950, -1900, 4800, 14, 0.55)
	local bukaLagi = buatSuara("maximize", 350, 2200, 4800, 14, 0.55)
	if tutup.SoundId == bukaLagi.SoundId then
		tutup.PlaybackSpeed, bukaLagi.PlaybackSpeed = 0.7, 1.3
	end
	-- suara pembuka: empat nada naik, sekali setiap script dijalankan
	do
		local nada = {}
		for i, hz in ipairs({ 523, 659, 784, 1047 }) do
			local terakhir = i == 4
			nada[i] = buatSuara("buka" .. i, hz, 0, terakhir and 15000 or 4000, terakhir and 6 or 14, 0.5)
		end
		task.spawn(function()
			task.wait(0.3) -- beri waktu suara dimuat
			for _, suara in ipairs(nada) do
				if not suara.Parent then
					return
				end
				suara:Play()
				task.wait(0.12)
			end
		end)
	end

	function UI.bunyiJendela(mengecil)
		if nyala then
			game:GetService("SoundService"):PlayLocalSound(mengecil and tutup or bukaLagi)
		end
	end

	UI.suaraKlik = suara

	function UI.bunyi()
		if nyala and suara.Parent then
			game:GetService("SoundService"):PlayLocalSound(suara)
		end
	end

	local function pasang(o)
		if o:IsA("GuiButton") and o ~= btnMin and o ~= miniLogo then
			o.Activated:Connect(UI.bunyi)
		end
	end
	for _, o in ipairs(gui:GetDescendants()) do
		pasang(o)
	end
	gui.DescendantAdded:Connect(pasang)

	-- bunyi berbeda saat kursor melewati tab menu di sidebar
	for _, o in ipairs(daftarNav:GetChildren()) do
		if o:IsA("GuiButton") then
			o.MouseEnter:Connect(function()
				if nyala and UserInputService.MouseEnabled then
					game:GetService("SoundService"):PlayLocalSound(lewat)
				end
			end)
		end
	end

	local sk = UI.seksi(HAL.setelan, "Suara")
	UI.switch(sk, "Bunyi tombol dan tab menu", true, function(v)
		nyala = v
	end, C.hijau)
end

-- GESER JENDELA: tahan bagian judul (header) lalu tarik
do
	header.Active = true
	local tarik, awal, posisiAwal = nil, nil, nil

	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			tarik, awal, posisiAwal = input, input.Position, main.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not tarik or terlipat or MINI.sibuk or not gui.Parent then
			return
		end
		local tikus = tarik.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement
		if tikus or input == tarik then
			local d = input.Position - awal
			main.Position = UDim2.new(
				posisiAwal.X.Scale, posisiAwal.X.Offset + d.X,
				posisiAwal.Y.Scale, posisiAwal.Y.Offset + d.Y
			)
			clampMainToScreen() -- tidak bisa keluar dari layar
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if tarik and (input == tarik or input.UserInputType == tarik.UserInputType) then
			tarik = nil
			posisiJendela = main.Position
		end
	end)
end

-- Cleanup total (tombol X atau eksekusi ulang)
local function cleanup()
	aktif = false
	Anim.bersihkan()
	Sync.bersihkan()
	UI.bersihkanLogo()
	if UI.matikanAir then UI.matikanAir() end
	pcall(UI.bersihkanAvatar)
	pcall(UI.bersihkanLarp)
	pcall(UI.bersihkanMusik)
	pcall(UI.bersihkanSpotify)
	pcall(UI.bersihkanPreview)
	UI.bersihkanTarik()
	UI.bersihkanPedang()
	pcall(UI.bersihkanSenjata)
	UI.bersihkanMinta()
	UI.bersihkanEkstra()
	pcall(UI.resetGerak)
	pcall(UI.bersihkanPeta)
	pcall(UI.bersihkanHide)
	pcall(UI.matikanFly)
	pcall(UI.matikanNoclip)
	matikanWaypoint()
	matikan()
	stopEmote()
	pcall(cleanupVisualEffects)
	pRemoving:Disconnect()
	pcall(function()
		UI.hentikanSpectator()
		UI.hentikanTempel()
		for _, koneksi in ipairs(UI.koneksiPemain) do
			koneksi:Disconnect()
		end
	end)
	pInput:Disconnect()
	if viewportConnection then
		viewportConnection:Disconnect()
		viewportConnection = nil
	end
	gui:Destroy()
	if getgenv then
		getgenv().AutoSapaCleanup = nil
	end
end

btnClose.MouseButton1Click:Connect(function()
	FX.animasiSkala(uiFullScale, 0, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.In), cleanup)
end)
if getgenv then
	getgenv().AutoSapaCleanup = cleanup
end
print("[DoyProject] dimuat")

----------------------------------------------------------------
-- NOTIFIKASI TEMAN JOIN (kartu sendiri, di atas tengah)
----------------------------------------------------------------
task.spawn(function()
	local LAMA = 5 -- lama kartu tampil (detik)

	local env = getgenv and getgenv() or _G
	if env.DoyTemanJoinCleanup then
		pcall(env.DoyTemanJoinCleanup) -- cegah kartu dobel
	end

	local layer = Instance.new("ScreenGui")
	layer.Name = "DoyTemanJoin"
	layer.ResetOnSpawn = false
	layer.DisplayOrder = 1001
	layer.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	layer.Parent = gui.Parent

	local antrean, sibuk = {}, false
	-- salinan suara klik sendiri, supaya tetap bunyi setelah UI ditutup
	local suara = UI.suaraKlik and UI.suaraKlik:Clone()
	if suara then
		suara.Parent = layer
	end

	local function tween(obj, waktu, props, gaya, arah)
		local t = TweenService:Create(
			obj,
			TweenInfo.new(waktu, gaya or Enum.EasingStyle.Quint, arah or Enum.EasingDirection.Out),
			props
		)
		t:Play()
		return t
	end

	local function teks(induk, isi, y, ukuran, warna, font)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Position = UDim2.fromOffset(72, y)
		l.Size = UDim2.new(1, -84, 0, ukuran + 4)
		l.Font = font
		l.Text = isi
		l.TextSize = ukuran
		l.TextColor3 = warna
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextTruncate = Enum.TextTruncate.AtEnd
		l.Parent = induk
		return l
	end

	local function tampilkan(p)
		local wadah = Instance.new("CanvasGroup")
		wadah.AnchorPoint = Vector2.new(0.5, 0)
		wadah.Position = UDim2.new(0.5, 0, 0, -110)
		wadah.Size = UDim2.fromOffset(304, 80)
		wadah.BackgroundTransparency = 1
		wadah.GroupTransparency = 1
		wadah.Parent = layer

		local kartu = Instance.new("TextButton") -- ketuk untuk menutup
		kartu.Position = UDim2.fromOffset(2, 2)
		kartu.Size = UDim2.new(1, -4, 1, -4)
		kartu.BackgroundColor3 = C.bg
		kartu.AutoButtonColor = false
		kartu.Text = ""
		kartu.ClipsDescendants = true
		kartu.Parent = wadah
		Instance.new("UICorner", kartu).CornerRadius = UDim.new(0, 16)

		local garis = Instance.new("UIStroke")
		garis.Color = C.aksen2
		garis.Transparency = 0.35
		garis.Thickness = 1.3
		garis.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		garis.Parent = kartu

		local foto = Instance.new("ImageLabel")
		foto.AnchorPoint = Vector2.new(0.5, 0.5)
		foto.Position = UDim2.fromOffset(38, 37)
		foto.Size = UDim2.fromOffset(50, 50)
		foto.BackgroundColor3 = C.input
		foto.Image = "rbxthumb://type=AvatarHeadShot&id=" .. p.UserId .. "&w=150&h=150"
		foto.Parent = kartu
		Instance.new("UICorner", foto).CornerRadius = UDim.new(1, 0)
		local cincin = Instance.new("UIStroke")
		cincin.Color = C.aksen2
		cincin.Thickness = 2
		cincin.Parent = foto
		local skala = Instance.new("UIScale")
		skala.Scale = 0
		skala.Parent = foto

		teks(kartu, p.DisplayName, 12, 16, C.teks, Enum.Font.BuilderSansBold)
		teks(kartu, "@" .. p.Name, 32, 12, C.redup, Enum.Font.BuilderSans)
		teks(kartu, "Temanmu bergabung", 49, 13, C.aksen2, Enum.Font.BuilderSansMedium)

		local bar = Instance.new("Frame") -- hitung mundur
		bar.AnchorPoint = Vector2.new(0.5, 1)
		bar.Position = UDim2.new(0.5, 0, 1, 0)
		bar.Size = UDim2.new(1, -32, 0, 2)
		bar.BackgroundColor3 = C.aksen2
		bar.BorderSizePixel = 0
		bar.Parent = kartu

		-- masuk: meluncur dari atas, lalu avatar "pop"
		tween(wadah, 0.55, { Position = UDim2.new(0.5, 0, 0, 8), GroupTransparency = 0 }, Enum.EasingStyle.Back)
		task.delay(0.2, function()
			tween(skala, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
		end)
		if suara then
			pcall(function()
				game:GetService("SoundService"):PlayLocalSound(suara)
			end)
		end

		local tutup = false
		kartu.Activated:Connect(function()
			tutup = true
		end)
		tween(bar, LAMA, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
		local mulai = os.clock()
		while not tutup and env.DoyNotifTeman ~= false and layer.Parent and os.clock() - mulai < LAMA do
			task.wait(0.05)
		end

		-- keluar: naik lagi sambil memudar
		if layer.Parent then
			tween(
				wadah,
				0.35,
				{ Position = UDim2.new(0.5, 0, 0, -110), GroupTransparency = 1 },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.In
			).Completed:Wait()
		end
		wadah:Destroy()
	end

	-- kalau beberapa teman join bersamaan, kartunya muncul bergantian
	local function antre(p)
		table.insert(antrean, p)
		if sibuk then
			return
		end
		sibuk = true
		while #antrean > 0 and layer.Parent do
			local p = table.remove(antrean, 1)
			local ok, err = true, nil
			if env.DoyNotifTeman ~= false then
				ok, err = pcall(tampilkan, p)
			end
			if not ok then
				warn("[DoyProject] notifikasi teman: " .. tostring(err))
			end
		end
		sibuk = false
	end

	local koneksi = Players.PlayerAdded:Connect(function(p)
		if env.DoyNotifTeman == false then
			return
		end
		local ok, teman = pcall(player.IsFriendsWith, player, p.UserId)
		if ok and teman and layer.Parent then
			antre(p)
		end
	end)

	-- tetap hidup saat UI di-minimize; dibersihkan saat UI ditutup atau script dijalankan ulang
	env.DoyTemanJoinCleanup = function()
		koneksi:Disconnect()
		layer:Destroy()
	end
	gui.Destroying:Connect(env.DoyTemanJoinCleanup)
end)

-- Animasi buka jendela, setelah loading screen selesai
main.Visible = false
_G.DoyTutupLoading(function()
	if not main.Parent then
		return
	end
	main.Visible = true
	clampMainToScreen()
	FX.animasiSkala(
		uiFullScale * 0.92,
		uiFullScale,
		TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		function()
			clampMainToScreen()
		end
	)
end)
