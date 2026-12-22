----------------------------------------------------------------
-- DoyProject | Premium Toolkit
-- Fitur: Auto Sapa, Emote, Animasi, Grafik, Sync, Gerobak, Server
-- Jalankan langsung di executor. Aman dieksekusi ulang
-- (instance lama dibersihkan otomatis).
----------------------------------------------------------------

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
			if id and not kecuali[id] and tt.IsPlaying and math.abs(tt.Speed - 0.0137) > 0.0005 and math.abs(tt.Speed - 0.0263) > 0.0005 and math.abs(tt.Speed - 0.0173) > 0.0005 and not (tt.Speed > 1.99 and (id == "507770453" or id == "128853357")) then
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

-- Putar karakter menghadap target (hanya sumbu horizontal)
local function hadapKe(target)
	local myRoot = getRoot(player.Character)
	local tRoot = getRoot(target.Character)
	if not (myRoot and tRoot) then
		return
	end

	local dari = myRoot.Position
	local ke = Vector3.new(tRoot.Position.X, dari.Y, tRoot.Position.Z)
	if (ke - dari).Magnitude < 0.1 then
		return
	end

	myRoot.CFrame = CFrame.lookAt(dari, ke)
end

-- Putar karakter ke arah horizontal tertentu (tanpa berpindah tempat)
local function putarKe(look)
	local root = getRoot(player.Character)
	if not root or not look then
		return
	end
	local d = Vector3.new(look.X, 0, look.Z)
	if d.Magnitude < 0.01 then
		return
	end
	root.CFrame = CFrame.lookAt(root.Position, root.Position + d)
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
		putarKe(waypointLook)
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

	-- 1. Hadap ke target
	hadapKe(target)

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
local SIDE_W = math.min(152, math.max(128, math.floor(W * 0.16)))
local HEAD_H = 60
local INNER_W = W - SIDE_W - 32

-- Tema baru: midnight navy dengan aksen indigo, violet, dan mint.
local C = {
	bg = Color3.fromRGB(13, 17, 29),
	side = Color3.fromRGB(10, 14, 25),
	kartu = Color3.fromRGB(21, 28, 46),
	kartuItem = Color3.fromRGB(33, 44, 72),
	input = Color3.fromRGB(42, 55, 86),
	garis = Color3.fromRGB(67, 82, 119),
	aksen = Color3.fromRGB(99, 102, 241),
	aksen2 = Color3.fromRGB(167, 139, 250),
	teks = Color3.fromRGB(248, 249, 255),
	redup = Color3.fromRGB(196, 206, 228),
	hijau = Color3.fromRGB(22, 150, 102),
	merah = Color3.fromRGB(214, 62, 88),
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
		ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(218, 218, 228)),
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
		FX.tween(skala, FX.CEPAT, { Scale = 1.025 })
		FX.tween(garis, FX.CEPAT, { Transparency = 0.28 })
	end)
	b.MouseLeave:Connect(function()
		FX.tween(skala, FX.CEPAT, { Scale = 1 })
		FX.tween(garis, FX.CEPAT, { Transparency = 0.78 })
	end)
	b.MouseButton1Down:Connect(function()
		FX.tween(skala, TweenInfo.new(0.08), { Scale = 0.96 })
	end)
	b.MouseButton1Up:Connect(function()
		FX.tween(skala, FX.CEPAT, { Scale = 1.025 })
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
	sk.Scale = 0
	sk.Parent = k

	task.delay(math.min(i, 12) * 0.035, function()
		if sk.Parent then
			FX.tween(sk, FX.BACK, { Scale = 1 })
		end
	end)
	k.MouseEnter:Connect(function()
		FX.tween(sk, FX.CEPAT, { Scale = 1.05 })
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
	garis.Transparency = 0.3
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

-- Slider geser (mouse / sentuh). onChange(nilai) dipanggil setiap nilai berubah.
function UI.barisGeser(induk, label, awal, minimum, maksimum, satuan, onChange)
	local baris = Instance.new("Frame")
	baris.Size = UDim2.new(1, 0, 0, 50)
	baris.BackgroundTransparency = 1

	local lbl = UI.label(baris, label, 13)
	lbl.Size = UDim2.new(1, -84, 0, 20)

	local angka = UI.label(baris, "", 13, C.aksen2, Enum.Font.GothamBold)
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
	garis.Size = UDim2.new(1, 0, 0, 6)
	garis.Position = UDim2.new(0, 0, 0.5, -3)
	garis.BackgroundColor3 = Color3.fromRGB(52, 52, 76)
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
		isi.Size = UDim2.new(p, 0, 1, 0)
		knob.Position = UDim2.new(p, 0, 0.5, 0)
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
		FX.tween(track, FX.CEPAT, { BackgroundColor3 = state and warnaNyala or Color3.fromRGB(52, 52, 76) })
		FX.tween(knob, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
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
		FX.tween(bintang, FX.CEPAT, { BackgroundColor3 = C.kartu })
	end)
	bintang.MouseLeave:Connect(function()
		FX.tween(bintang, FX.CEPAT, { BackgroundColor3 = C.side })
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

-- Garis aksen bercahaya di bawah header
do
	local garisHeader = Instance.new("Frame")
	garisHeader.Size = UDim2.new(1, 0, 0, 2)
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
		TweenInfo.new(2.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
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
	TweenService:Create(
		grad,
		TweenInfo.new(3.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Offset = Vector2.new(0.3, 0) }
	):Play()
end

local subLogo = UI.label(logo, "ROBLOX TOOLKIT", 10, C.redup, Enum.Font.GothamBold)
subLogo.Size = UDim2.new(1, -16, 0, 14)
subLogo.Position = UDim2.new(0, 14, 0, 33)

-- Menu navigasi
local NAV = {
	{ key = "beranda", teks = "⌂   Beranda" },
	{ key = "grafik", teks = "❄   Grafik" },
	{ key = "autosapa", teks = "👋  Auto Sapa" },
	{ key = "pengaturan", teks = "⚙   Pengaturan" },
	{ key = "movement", teks = "➤   Movement" },
	{ key = "gerobak", teks = "🛒  Gerobak" },
	{ key = "peta", teks = "⌖   Peta" },
	{ key = "hide", teks = "◌   Hide Avatar" },
	{ key = "pengguna", teks = "☺   Pengguna SC" },
	{ key = "alat", teks = "🌐   Server" },
}
if WL.owner then
	table.insert(NAV, { key = "owner", teks = "♛   Owner" })
	table.insert(NAV, { key = "whitelist", teks = "★   Whitelist" })
end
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

local JARAK_NAV = math.min(48, math.floor((H - HEAD_H - 76) / #NAV))
indikatorNav.Size = UDim2.new(0, 4, 0, math.max(8, JARAK_NAV - 22))
for i, n in ipairs(NAV) do
	local y = HEAD_H + 16 + (i - 1) * JARAK_NAV
	NAVY[n.key] = y

	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -18, 0, JARAK_NAV - 4)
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

	b.MouseEnter:Connect(function()
		FX.tween(pad, FX.CEPAT, { PaddingLeft = UDim.new(0, 17) })
		FX.tween(navStroke, FX.CEPAT, { Transparency = 0.55 })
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
		ColorSequenceKeypoint.new(0, Color3.fromRGB(56, 189, 248)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(192, 132, 252)),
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
	huruf.Font = Enum.Font.GothamBlack
	huruf.TextSize = 22
	huruf.ZIndex = 52
	huruf.Parent = miniLogo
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
	FX.tween(miniStroke, FX.CEPAT, { Transparency = 0.12 })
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

HAL.beranda = halamanBebas()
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

	-- Pilih emote sapaan langsung dari halaman ini
	do
		local se = UI.seksi(hal, "Emote sapaan")
		local lblDipakai = UI.label(se, "", 13, C.teks, Enum.Font.GothamBold)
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
	local function lakukanPencarian()
		if sedangCari then
			return
		end
		local kata = boxCari.Text:gsub("^%s+", "")
		kata = kata:gsub("%s+$", "")
		if #kata > 50 then
			kata = kata:sub(1, 50)
		end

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

			if not gui.Parent then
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

	local function lakukanPencarianA()
		if sedangCariA then
			return
		end
		local kata = boxCariAnim.Text:gsub("^%s+", "")
		kata = kata:gsub("%s+$", "")
		if #kata > 50 then
			kata = kata:sub(1, 50)
		end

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

			if not gui.Parent then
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

	local judul = UI.label(hal, "", 14, C.teks, Enum.Font.GothamBold)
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

		local t = UI.label(b, info[2], 14, C.teks, Enum.Font.GothamBold)
		t.Position = UDim2.new(0, 14, 0, 9)
		t.Size = UDim2.new(1, -46, 0, 18)
		local d = UI.label(b, info[3], 12, C.redup)
		d.Position = UDim2.new(0, 14, 0, 29)
		d.Size = UDim2.new(1, -46, 0, 16)
		d.TextTruncate = Enum.TextTruncate.AtEnd
		local panah = UI.label(b, "›", 22, C.teks, Enum.Font.GothamBold)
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

					local nama = UI.label(b, p.DisplayName, 14, C.teks, Enum.Font.GothamBold)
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

		local function stopAnimTerbang()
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
			if h.RigType ~= Enum.HumanoidRigType.R15 then
				lapor("avatar R6 tidak didukung, gunakan R15")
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
		if actionCallback then
			action.MouseButton1Click:Connect(actionCallback)
		end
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

	local welcome = UI.label(hero, "Halo, Selamat Datang!  👋", 21, C.teks, Enum.Font.GothamBold)
	welcome.Position = UDim2.new(0, 136, 0, 25)
	welcome.Size = UDim2.new(1, -154, 0, 31)
	local welcomeDesc = UI.label(
		hero,
		"Simpan emote dan paket animasi favoritmu agar mudah ditemukan kembali.",
		12,
		Color3.fromRGB(224, 220, 255)
	)
	welcomeDesc.Position = UDim2.new(0, 138, 0, 62)
	welcomeDesc.Size = UDim2.new(1, -160, 0, 34)
	welcomeDesc.TextWrapped = true
	welcomeDesc.TextYAlignment = Enum.TextYAlignment.Top
	local welcomeTag =
		UI.label(hero, "DOYPROJECT  /  FAVORITES COLLECTION", 9, Color3.fromRGB(203, 181, 255), Enum.Font.GothamBold)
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
		if pilihTab then
			pilihTab("emote")
		end
	end)
	emotePanel.Position = UDim2.new(0, 0, 0, 0)
	emotePanel.Size = UDim2.new(0.5, -6, 1, 0)

	local animPanel = panelDashboard(panels, "★  Animasi Favorit", "Lihat Katalog  →", function()
		if pilihTab then
			pilihTab("animasi")
		end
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

	local emoteEmpty = UI.label(
		emotePanel,
		"Belum ada emote favorit.\nTekan ☆ pada kartu di menu Emote untuk menyimpan.",
		12,
		C.redup
	)
	emoteEmpty.Position = UDim2.new(0, 18, 0, 55)
	emoteEmpty.Size = UDim2.new(1, -36, 0, 60)
	emoteEmpty.TextWrapped = true
	emoteEmpty.TextXAlignment = Enum.TextXAlignment.Center
	emoteEmpty.TextYAlignment = Enum.TextYAlignment.Center

	local animEmpty = UI.label(
		animPanel,
		"Belum ada paket animasi favorit.\nTekan ☆ pada kartu di menu Animasi untuk menyimpan.",
		12,
		C.redup
	)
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
			Fav.toggle(jenis, { id = item.id, nama = item.nama })
		end)

		tile.MouseEnter:Connect(function()
			FX.tween(outline, FX.CEPAT, { Color = C.aksen2, Transparency = 0.05 })
		end)
		tile.MouseLeave:Connect(function()
			FX.tween(outline, FX.CEPAT, { Color = C.garis, Transparency = 0.34 })
		end)
		tile.MouseButton1Click:Connect(function()
			-- Kartu animasi tetap membuka katalog
			if jenis ~= "emote" then
				if pilihTab then
					pilihTab(targetTab)
				end
				return
			end
			task.spawn(function()
				-- Ketuk kartu yang sama sekali lagi untuk berhenti
				if trackAktif and Fav.sedangMain == item.id then
					stopEmote()
					Fav.sedangMain = nil
					return
				end
				name.Text = "Memuat..."
				local ok = mainkanEmote({ nama = item.nama, assetId = item.id })
				Fav.sedangMain = ok and item.id or nil
				if not name.Parent then
					return
				end
				name.Text = ok and "▶ Dimainkan" or "Gagal dimainkan"
				task.wait(1.5)
				if name.Parent then
					name.Text = tostring(item.nama)
				end
			end)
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
		if refreshDashboardFavorites then
			refreshDashboardFavorites()
		end
	end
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
	lblAktif = UI.label(sPreset, "Preset aktif: Normal", 12, C.aksen2, Enum.Font.GothamBold)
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

		local function isiSel(kunci, q)
			if kunci == "fantasi" then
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
			if kunci == "fantasi" then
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
				if t < jeda or #antre == 0 or jumlah > 7000 * q then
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

			if kunci ~= "winter" and kunci ~= "aurora" then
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
			if kunci == "winter" then
				saljuPlatform()
			end
		end

		local bersihSebelumnya = cleanupVisualEffects
		cleanupVisualEffects = function()
			bersihkanPlatform()
			bersihSebelumnya()
		end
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
		local ringkasan = UI.label(kartu, "Memeriksa status...", 12, C.redup, Enum.Font.GothamBold)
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

			local display = UI.label(b, nama, 14, C.teks, Enum.Font.GothamBold)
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
-- NAVIGASI & JENDELA
----------------------------------------------------------------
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
	beranda = "Koleksi emote dan animasi favoritmu",
	grafik = "Atur cuaca, suasana, pencahayaan, dan performa",
	autosapa = "Atur radius, cooldown, pesan, dan waypoint",
	pengaturan = "Atur tampilan logo DoyProject",
	pengguna = "Pengguna DoyProject di server ini",
	alat = "Server sepi, ramai, acak, atau masuk ulang",
	emote = "Cari dan coba emote dari katalog Roblox",
	animasi = "Cari dan terapkan paket animasi karakter",
	movement = "Teleport, spectator, sync emote, dan kamera",
	gerobak = "Cari, duduk, dan kendalikan grobak",
	peta = "Pegang peta dan lihat lokasimu",
	hide = "Sembunyikan avatar pemain lain",
	owner = "Tarik pemain dan pedang (khusus owner)",
	whitelist = "Kelola pengguna yang diizinkan (khusus owner)",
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
					FX.tween(h, FX.SEDANG, { Position = UDim2.new(0, 0, 0, 0) })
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
		FX.tween(indikatorNav, FX.SEDANG, { Position = UDim2.new(0, 0, 0, navY + 9) })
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
local function minimizeWindow()
	if terlipat then
		return
	end
	terlipat = true
	posisiJendela = main.Position
	miniLogo.Position = UDim2.new(
		posisiJendela.X.Scale,
		posisiJendela.X.Offset + W / 2,
		posisiJendela.Y.Scale,
		posisiJendela.Y.Offset + H / 2
	)
	btnMin.Text = "+"
	FX.animasiSkala(
		uiFullScale,
		uiFullScale * 0.08,
		TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.In),
		function()
			if not gui.Parent then
				return
			end
			main.Visible = false
			skalaMain.Scale = uiFullScale
			miniLogo.Visible = true
			clampMiniLogoToScreen()
		end
	)
end

local function restoreWindow()
	if not terlipat then
		return
	end
	terlipat = false

	-- Kembalikan jendela dengan titik tengah mengikuti posisi logo mini terakhir.
	local p = miniLogo.Position
	posisiJendela = UDim2.new(p.X.Scale, p.X.Offset - W / 2, p.Y.Scale, p.Y.Offset - H / 2)

	miniLogo.Visible = false
	main.Position = posisiJendela
	main.Visible = true
	-- Hitung skala ukuran penuh dan batasi posisi sebelum animasi restore.
	clampMainToScreen()
	skalaMain.Scale = uiFullScale * 0.08
	btnMin.Text = "–"
	FX.animasiSkala(
		uiFullScale * 0.08,
		uiFullScale,
		TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		function()
			-- Koreksi sekali lagi setelah animasi agar ukuran akhir tetap di area layar.
			clampMainToScreen()
		end
	)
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
	if not terlipat then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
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
		end

		if miniMoved then
			miniLogo.Position = UDim2.new(
				miniStartPos.X.Scale,
				miniStartPos.X.Offset + delta.X,
				miniStartPos.Y.Scale,
				miniStartPos.Y.Offset + delta.Y
			)

			-- Jaga agar logo tidak terseret keluar dari area aman layar.
			clampMiniLogoToScreen()
		end
	end
end)

----------------------------------------------------------------
-- HALAMAN: GEROBAK (Auto Hover Cart)
-- Dibungkus fungsi sendiri agar tidak menambah local di level utama.
----------------------------------------------------------------
;(function()
	local hal = HAL.gerobak

	local lblToast = UI.label(gui, "", 13, C.teks, Enum.Font.GothamSemibold)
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

	-- Garis tepi jendela berputar pelan
	garisMain.Thickness = 1.8
	garisMain.Transparency = 0.12
	gradGaris.Rotation = 0
	TweenService:Create(
		gradGaris,
		TweenInfo.new(6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false),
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
			grad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(212, 216, 236))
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
			if math.abs(t.Speed - KODE) < 0.0005 then
				return true
			end
		end
		return false
	end

	local function buatLogo(p, head)
		local owner = string.lower(p.Name) == string.lower(WL.OWNER)
		local warna = owner and Color3.fromRGB(255, 190, 40) or C.aksen

		local bb = Instance.new("BillboardGui")
		bb.Name = NAMA_GUI
		bb.Size = UDim2.fromOffset(90, 56)
		bb.AlwaysOnTop = true
		bb.MaxDistance = 120

		local bulat = Instance.new("TextLabel")
		bulat.Size = UDim2.fromOffset(36, 36)
		bulat.Position = UDim2.new(0.5, -18, 0, 0)
		bulat.BackgroundColor3 = warna
		bulat.Text = "D"
		bulat.TextColor3 = Color3.new(1, 1, 1)
		bulat.Font = Enum.Font.GothamBlack
		bulat.TextSize = 22
		bulat.Parent = bb
		Instance.new("UICorner", bulat).CornerRadius = UDim.new(1, 0)
		local garis = Instance.new("UIStroke")
		garis.Color = Color3.new(1, 1, 1)
		garis.Thickness = 2
		garis.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		garis.Parent = bulat

		local nama = Instance.new("TextLabel")
		nama.Size = UDim2.new(1, 0, 0, 16)
		nama.Position = UDim2.new(0, 0, 0, 39)
		nama.BackgroundTransparency = 1
		nama.Text = owner and "OWNER" or "DoyProject"
		nama.TextColor3 = warna
		nama.TextStrokeTransparency = 0.2
		nama.Font = Enum.Font.GothamBold
		nama.TextSize = 12
		nama.Parent = bb

		-- Ditempel ke badan (bukan kepala) agar tidak ikut bergoyang saat animasi
		local root = head.Parent:FindFirstChild("HumanoidRootPart")
		if not root then
			bb:Destroy()
			return
		end
		bb.StudsOffsetWorldSpace = Vector3.new(0, 4.3 * math.max(1, root.Size.Y / 2), 0)
		bb.Adornee = root
		bb.Parent = head
	end

	local function perbarui(hapusSemua)
		for _, p in ipairs(Players:GetPlayers()) do
			local head = p.Character and p.Character:FindFirstChild("Head")
			if head then
				local logo = head:FindFirstChild(NAMA_GUI)
				local tampil = not hapusSemua and not sembunyi and pengguna(p)
				if tampil and not logo then
					buatLogo(p, head)
				elseif not tampil and logo then
					logo:Destroy()
				end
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
	local sk = UI.seksi(HAL.setelan, "Logo DoyProject")
	UI.switch(sk, "Sembunyikan semua logo", false, function(nyala)
		UI.aturLogo(nyala)
	end, C.hijau)
	UI.catatan(sk, "Hanya di layarmu. Pengguna lain tetap melihat semua logo, termasuk logomu.")
end

----------------------------------------------------------------
-- TARIK PENGGUNA (khusus owner)
-- Owner menyalakan penanda animasi; pengguna lain membacanya, lalu
-- langsung memindahkan karakternya sendiri ke posisi owner.
----------------------------------------------------------------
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
		local l = UI.label(gui, "Kamu ditarik oleh " .. owner.DisplayName .. " (owner)", 13, C.teks, Enum.Font.GothamBold)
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
						for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
							if
								math.abs(t.Speed - KODE_TARIK) < 0.0005
								or math.abs(t.Speed - kodeUntuk(player)) < 0.0004
							then
								aktifTarik = true
							end
						end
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

				local nama = UI.label(baris, p.DisplayName, 13, C.teks, Enum.Font.GothamBold)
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
-- PEDANG OWNER
-- Pedang dibuat lokal di tiap pengguna script, jadi pemain lain tidak
-- melihatnya. Pengguna yang terkena tebasan mementalkan dirinya sendiri.
----------------------------------------------------------------
;(function()
	local KODE_PEGANG, KODE_TEBAS = 0.0211, 0.0239
	local JARAK = 11
	local jalan = true
	local pedang, las, tanganLama = nil, nil, nil
	local tadiTebas = false

	local function cariOwner()
		for _, p in ipairs(Players:GetPlayers()) do
			if string.lower(p.Name) == string.lower(WL.OWNER) then
				return p
			end
		end
	end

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

	local function hapusPedang()
		if pedang then
			pedang:Destroy()
		end
		pedang, las, tanganLama = nil, nil, nil
	end

	local C0_DIAM = CFrame.new(0, -0.2, 0) * CFrame.Angles(math.rad(-90), 0, 0)

	local function buatPedang(tangan)
		hapusPedang()
		pedang = Instance.new("Model")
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
		local gagang = bagian(Vector3.new(0.3, 1, 0.3), Color3.fromRGB(60, 40, 30), Enum.Material.Wood)
		local pelindung = bagian(Vector3.new(1.3, 0.2, 0.4), Color3.fromRGB(255, 190, 40), Enum.Material.Metal)
		local bilah = bagian(Vector3.new(0.35, 3.6, 0.12), C.aksen2, Enum.Material.Neon)
		for _, pasang in ipairs({ { pelindung, 0.6 }, { bilah, 2.5 } }) do
			local w = Instance.new("Weld")
			w.Part0 = gagang
			w.Part1 = pasang[1]
			w.C0 = CFrame.new(0, pasang[2], 0)
			w.Parent = gagang
		end
		local ujung, pangkal = Instance.new("Attachment"), Instance.new("Attachment")
		ujung.Position, pangkal.Position = Vector3.new(0, 1.8, 0), Vector3.new(0, -1.8, 0)
		ujung.Parent, pangkal.Parent = bilah, bilah
		local jejak = Instance.new("Trail")
		jejak.Name = "Jejak"
		jejak.Attachment0, jejak.Attachment1 = ujung, pangkal
		jejak.Color = ColorSequence.new(Color3.new(1, 1, 1), C.aksen2)
		jejak.Transparency = NumberSequence.new(0.15, 1)
		jejak.Lifetime = 0.22
		jejak.LightEmission = 1
		jejak.Enabled = false
		jejak.Parent = bilah
		las = Instance.new("Weld")
		las.Part0 = tangan
		las.Part1 = gagang
		las.C0 = C0_DIAM
		las.Parent = gagang
		pedang.Parent = workspace
		tanganLama = tangan
	end

	local function ayun()
		if not las then
			return
		end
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

	local function terpental(owner)
		local hum = humDari(player)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local asal = owner.Character and owner.Character:FindFirstChild("HumanoidRootPart")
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

	task.spawn(function()
		while jalan do
			pcall(function()
				local owner = cariOwner()
				local char = owner and owner.Character
				local tangan = char and (char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm"))
				if tangan and adaKode(owner, KODE_PEGANG) then
					if tangan ~= tanganLama or not pedang or not pedang.Parent then
						buatPedang(tangan)
					end
				else
					hapusPedang()
				end
				local tebas = owner ~= nil and adaKode(owner, KODE_TEBAS)
				if tebas and not tadiTebas then
					ayun()
					if owner ~= player then
						terpental(owner)
					end
				end
				tadiTebas = tebas
			end)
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

	if WL.owner then
		local sk = UI.seksi(HAL.owner, "Pedang")
		local nyala = false
		UI.switch(sk, "Pegang pedang", false, function(v)
			nyala = v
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
	end

	function UI.bersihkanPedang()
		jalan = false
		simpan()
		hentikan(sinyalTebas)
		hapusPedang()
	end
end)()

----------------------------------------------------------------
-- HALAMAN: PENGGUNA SCRIPT (terlihat oleh semua pengguna)
-- Menampilkan seluruh username whitelist, termasuk yang offline,
-- dengan status presensi Roblox seperti halaman Whitelist.
----------------------------------------------------------------
do
	local hal = HAL.pengguna
	local sk = UI.seksi(hal, "Pengguna DoyProject")
	local jumlah = UI.label(sk, "Memuat daftar pengguna...", 12, C.redup, Enum.Font.GothamBold)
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

		local display = UI.label(b, nama, 13, C.teks, Enum.Font.GothamBold)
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

		local l = UI.label(f, pengirim.DisplayName .. " (@" .. pengirim.Name .. ") ingin menarikmu", 13, C.teks, Enum.Font.GothamBold)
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
						for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
							if math.abs(t.Speed - kodeMinta(player)) < 0.0004 then
								aktifMinta = true
							end
						end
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
	local freeKon, freePos, yaw, pitch = {}, nil, 0, 0
	local naik, tombolNaik = 0, {}
	local dianchor = nil

	local function freecam(nyala)
		if nyala == freeOn then
			return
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
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			kamera.CameraType = Enum.CameraType.Custom
			kamera.CameraSubject = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			return
		end

		freePos = kamera.CFrame.Position
		pitch, yaw = kamera.CFrame:ToOrientation()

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
			local sentuh = input.UserInputType == Enum.UserInputType.Touch and not diproses
			if mouse or sentuh then
				yaw -= input.Delta.X * 0.005
				pitch = math.clamp(pitch - input.Delta.Y * 0.005, -1.5, 1.5)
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

			local putar = CFrame.fromOrientation(pitch, yaw, 0)
			local gerak = Vector3.zero
			if hum and hum.MoveDirection.Magnitude > 0 then
				local datar = CFrame.fromOrientation(0, yaw, 0)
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
			freePos += (gerak + Vector3.new(0, vertikal, 0)) * 40 * dt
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

	UI.switch(skK, "Free cam", false, freecam, C.hijau)
	UI.switch(skK, "Kamera ikuti gerakan kepala", false, ikutKepala, C.hijau)
	UI.catatan(skK, "Free cam: WASD atau joystick untuk bergerak, E/Q atau tombol ▲▼ untuk naik turun, tahan klik kanan atau geser layar untuk melihat.")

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
		hud = UI.label(gui, "", 13, C.teks, Enum.Font.GothamBold)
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
		l.TextColor3, l.TextSize, l.Font = warna or Color3.fromRGB(70, 45, 25), besar, Enum.Font.GothamBold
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
			for _, s in ipairs({ "Right", "Left" }) do
				local k = s == "Right" and -1 or 1
				atur(sendi(char, s .. "UpperArm", s .. "Shoulder"),
					CFrame.Angles(math.rad(60), 0, k * math.rad(4)))
				atur(sendi(char, s .. "LowerArm", s .. "Elbow"), CFrame.Angles(math.rad(40), 0, 0))
				atur(sendi(char, s .. "Hand", s .. "Wrist"), CFrame.identity)
			end
		else -- R6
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
		o.part.CFrame = CFrame.new(tengah) * r.CFrame.Rotation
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
		local data = disimpan[p]
		if not data then
			data = setmetatable({}, { __mode = "k" })
			disimpan[p] = data
		end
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
		for obj, d in pairs(disimpan[p] or {}) do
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

-- Cleanup total (tombol X atau eksekusi ulang)
local function cleanup()
	aktif = false
	Anim.bersihkan()
	Sync.bersihkan()
	UI.bersihkanLogo()
	UI.bersihkanTarik()
	UI.bersihkanPedang()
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
	FX.animasiSkala(uiFullScale, 0, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.In), cleanup)
end)
if getgenv then
	getgenv().AutoSapaCleanup = cleanup
end
print("[DoyProject] dimuat")

-- Animasi buka jendela
clampMainToScreen()
FX.animasiSkala(
	uiFullScale * 0.5,
	uiFullScale,
	TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	function()
		clampMainToScreen()
	end
)
