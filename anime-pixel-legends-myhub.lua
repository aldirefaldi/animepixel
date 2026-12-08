-- Anime Pixel Legends - My Hub v0.34 NO KEY - DASHBOARD LANDSCAPE
-- Baru di v0.34 (keluhan user 9 Des 00:16: UI kepenuhan + bid sering
-- gagal "The top bid changed"): skala responsif mengikuti layar,
-- tombol minimize/close lebih besar, drag dari header/sidebar,
-- minimize tetap di posisi, tabel lelang lebih ringkas. Bid sekarang
-- "look" dulu buat cur segar lalu langsung bid, retry 3x kalau cur
-- berubah di tengah jalan.
-- Baru di v0.33 (aturan user 8 Des 23:53): auto bid global = semua
-- item page 1 Mythic ke atas (r>=5), cur di bawah Batas Harga, sisa
-- <= 1 menit; di-outbid bid lagi sampai Batas Harga. Tabel utama 7
-- baris + tabel SEDANG DI-BID (tertinggi/ke-outbid). Pacing bid 1,5
-- dtk + berhenti scan ini kalau server balas "Wait a moment".
-- Baru di v0.32 (screenshot DEBUG user 8 Des 22:49 membuka format asli
-- browse: {ok,total,now,list=[{id,cur,next,e,n,g={t,r,s}}]}): parser
-- persis format itu + tab LELANG jadi TABEL (nama item, harga
-- tertinggi, sisa waktu, tombol AUTO BID per item) yang refresh
-- sendiri selama tab dibuka. Kotak nama = pencarian server (q).
-- Baru di v0.31 (audit kode 8 Des 12:22 WIB, browse lelang masih gagal
-- di v0.30 tanpa screenshot DEBUG): parser browse diperkeras - return
-- bersarang / dict keyed by id / dua nilai return ikut dibaca, bid
-- tetap jalan walau field waktu tak dikenal, TEST BROWSE kini tampilkan
-- kunci top-level return server. v0.30: panel DEBUG BROWSE di tab Lelang.
-- Baru di v0.29 (pilihan user 8 Des 07:15): UI SIDEBAR TAB ala hub modern.
-- Frame 820 lebar: sidebar kiri (GACHA / FARM / CREST / LELANG) +
-- satu halaman konten tiap saat. Semua fitur lama tetap sama, cuma
-- dipindah ke halaman: Gacha = banner+roll+hasil, Farm = auto farm +
-- battle, Crest = lambang+bulk (pindah dari panel kanan), Lelang =
-- auto bid. Minimize tetap ke header bar saja.
-- Baru di v0.28 (permintaan user 8 Des 07:20): Auto Bid SEMUA page 1
-- yang harganya < 100k. Jendela snipe dihapus - begitu item muncul di
-- page 1 (sort end) dengan topBid < BidPriceCap (100.000), langsung
-- di-bid (bukan cuma 1 item per scan, bukan cuma yang mau habis).
-- Bid = floor(topBid x (1+raise)), tetap dibatasi Batas Harga.
-- Kalau ada yang nge-bid di atas kita, scan berikutnya bid lagi selama
-- masih di bawah batas. Kotak Snipe dihapus dari bar.
-- Baru di v0.27 (log spy user 8 Des 07:14): AUTO BID LELANG AKTIF.
-- Auction:InvokeServer("browse", {q="", sort="end", cat="gear",
-- page=1, buy=false}) buat scan gear yang mau habis, lalu
-- Auction:InvokeServer("bid", listingId, amount) dengan
-- amount = floor(topBid x (1+raise)). Terbukti dari log user: bid
-- 11244 dan 8649 ke listing yang sama (topBid x 1,1, dibulatkan ke bawah).
-- Parser browse defensif (bentuk return belum diketahui pasti): kalau
-- format tidak dikenal, scan berhenti + return lengkap di-print ke
-- Console biar bisa dikirim ke aku. Sidebar tab (pilihan user) nyusul
-- di v0.28 biar masing-masing bisa dites sendiri.
-- Baru di v0.26 (permintaan user 8 Des 06:57): AUTO BID LELANG (bar bawah).
-- Bid otomatis ke gear yang mau habis, dengan batas harga yang bisa
-- di-setting + pilih raise +10/+20/+30% + detik snipe + filter nama gear
-- (kosong = semua gear). MASIH SPY DULU: remote lelang belum ada log-nya,
-- jadi toggle menolak ON dulu. Yang dibutuhkan: log spy saat buka Rumah
-- Lelang, refresh/ending soon, klik satu gear, dan bid +10% - dari situ
-- baru ketahuan remote list lelang + remote bid-nya.
-- Baru di v0.25 (permintaan user 8 Des 06:48): BULK CREST x100/x500/x1000.
-- Tiruan gamepass 'Gulungan Lambang Instan': roll Crest berkali-kali
-- otomatis biar cepat dapat Mythic. BUKAN instan server - hub tetap
-- manggil Crest roll satu-satu, cuma cepat (0,5 dtk) + berhenti sendiri
-- kalau token habis / server menolak 3x berturut-turut. Tombol STOP buat
-- batalin. Deteksi 'Mythic?' masih tebakan dari teks return - kirim
-- Debug label hasil Crest roll biar deteksinya akurat + bisa auto-stop.
-- PERBAIKAN BUG v0.24: fullRes/respInfo dipindah ke sebelum Crest -
-- sebelumnya Crest Roll error diam-diam (fullRes global nil).
-- Baru di v0.24 (log spy user 7 Des 17:22): AUTO CONTINUE Boss Rush.
-- Rush:InvokeServer("continue") - tombol Lanjut setelah bos mati.
-- Siklus Boss Rush sekarang: start("bijuu") -> lawan -> bos mati ->
-- continue -> start("bijuu") lagi. Sama seperti Raid: tidak ada sinyal
-- selesai dari server, jadi hub menunggu minimal BossMinDuration (120
-- dtk) sebelum continue+start ulang. Kabarin durasi lawan bijuu asli
-- biar angka 120 ini pas.
-- Baru di v0.23 (log spy user 7 Des 17:19-17:20):
-- 1. BOSS RUSH AKTIF: Rush:InvokeServer("start", "bijuu") - Boss Biju.
--    Pill Boss Rush tidak lagi SPY DULU. Interval 120 dtk (tebakan).
-- 2. Raid 'leave': Raid:InvokeServer("leave") - keluar dari raid yang
--    sedang jalan. Toggle Raid OFF sekarang: leave + back (dulu cuma back).
--    Siklus auto-ulang tetap pakai 'back' (layar hasil -> Kembali).
-- 3. RAID AUTO (game asli): Setting:FireServer("raidAuto", true/false).
--    Game punya auto-raid bawaan - pill baru 'RAID AUTO' di baris BATTLE.
--    Ini terpisah dari pill Raid (siklus manual hub): coba satu-satu,
--    jangan dua-duanya sekaligus biar tidak dobel perintah.
-- Baru di v0.22 (info user 7 Des 17:18): siklus Raid dibenerin.
-- Setelah raid selesai muncul layar hasil - harus klik 'Kembali' (back)
-- dulu baru bisa buat raid baru (create+start). Sebelumnya hub manggil
-- create+start tiap 90 dtk tanpa back, jadi raid yang selesai nyangkut
-- di layar hasil (atau ke-reset kalau masih jalan). Sekarang Raid punya
-- state machine: create+start -> tunggu minimal RaidMinDuration (180
-- dtk) -> back -> create+start lagi. Kabarin durasi raid_gun asli biar
-- angka 180 ini pas (kependekan = raid kepotong, kepanjangan = nganggur).
-- Baru di v0.21 (log spy user 7 Des 17:15-17:16, gamepass):
-- 1. Baris BATTLE di navbar: AUTO (OTOMATIS) + Speed 1x/2x/3x + HOLD.
--    Setting:FireServer("auto", bool) / ("speed", 1/2) / ("hold", bool).
--    Speed 3x = gamepass 3X KECEPATAN - dicoba saja, server yang menentukan
--    apakah nempel atau balik ke 2x/1x. HOLD efeknya belum jelas.
-- 2. CREST (Lambang) di panel kanan: Crest:InvokeServer("roll", heroId).
--    Textbox hero (default antimagic) + tombol Roll + Auto Crest (2 dtk).
--    Hasil roll tampil di baris Debug + Console lengkap.
-- 3. Guild remote ketemu (Guild:InvokeServer("view")) - dicatat, belum
--    ada fitur guild yang diminta. VIP / 2X Tetesan / slot Tas+Pet tetap
--    tidak bisa diakalin (hak beli dicek server).
-- Baru di v0.20 (permintaan user 7 Des 17:09 - 'maunya bener bener bareng'):
-- User TOLAK mode gantian. Satu-satunya celah yang belum diuji: Raid
-- start -> Raid 'back' -> Story start. Kalau 'back' cuma menutup layar
-- raid (bukan meninggalkan raid), maka Story bisa start sementara raid
-- tetap jalan di server - itu baru BENERAN BARENG. Kalau 'back' itu
-- meninggalkan raid, Story akan OK tapi raid mati (cek reward Raid).
-- Tombol ungu 'TES BARENG (1x)' di navbar menjalankan urutan itu SEKALI
-- (matiin dulu toggle Story+Raid biar bersih), lalu menampilkan hasil
-- tiap langkah di baris status + jawaban lengkap di Console. Ini TES,
-- bukan mode auto - hasilnya menentukan apakah bareng itu mungkin.
-- Baru di v0.19 (tes user 7 Des 17:07 - AKALAN double farm):
-- BUKTI dari screenshot user: Raid sendirian OK {ok:true, party:{...},
-- Story sendirian OK {ok:true, stage:1}, tapi barengan salah satu PASTI
-- ditolak server (Raid start saat di Story: ok:false msg "O...";
-- Story start saat di Raid: ok:false msg "F..."). Server cuma izinin
-- 1 mode aktif per akun - double farm BENERAN barengan tidak bisa.
-- AKALAN: MODE GANTIAN OTOMATIS - kalau Story+Raid ON barengan, hub
-- menjalankan keduanya BERGANTIAN (Story 5 mnt, lalu Raid 5 mnt, dst),
-- masing-masing dengan leave/back yang bersih saat ganti giliran.
-- Bukan barengan, tapi dua-duanya ke-farm otomatis tanpa disentuh.
-- Durasi giliran: RotateDur di bawah (default 300 dtk per mode).
-- Baru di v0.18 (hasil tes user 7 Des 17:04): status farm sekarang baca
-- JAWABAN server (ok/msg), bukan cuma 'kepanggil atau tidak'. Screenshot
-- user: Story OK {ok:true, stage:1}, Raid start jawab {ok:false,
-- msg:"O..."} - DITOLAK server, pesannya kepotong. v0.18 menampilkan
-- pesan lengkapnya di baris status navbar (2 baris) + jawaban lengkap di
-- Console. Dugaan: Raid tidak bisa start selagi di Story - buktikan
-- dengan tes Raid sendirian (Story OFF).
-- Baru di v0.17 (permintaan user 7 Des 16:56):
-- 1. AUTO FARM pindah dari panel bawah ke NAVBAR di atas (pill toggle
--    horizontal Story/Raid/Boss/Dungeon). Frame kembali ramping 660x432.
-- 2. Tombol MINIMIZE (-) di header: menciutkan hub jadi bar atas saja,
--    tap (+) untuk mengembalikan. X tetap sembunyikan total (buka via HUB).
-- 3. UI bisa digeser dari bar atas DAN navbar; tombol HUB juga bisa digeser
--    (tap biasa tetap buka/tutup hub).
-- 4. Double farm: tiap panggilan Story/Raid sekarang menyimpan hasilnya
--    (OK/GAGAL + pesan) dan ditampilkan di baris status navbar - jadi
--    kelihatan apakah Raid benar-benar jalan di belakang Story atau
--    ditolak server. Apakah server mengizinkan dua mode barengan masih
--    harus dibuktikan dari status ini.
-- Baru di v0.16 (log spy user 7 Des 16:39): Auto Story + Auto Raid DIAKTIFKAN.
-- Story: Story:InvokeServer("start", 1, 1) lalu Speed:InvokeServer("wr",
-- "ch1_1"); mati: Story:InvokeServer("leave"). Raid: Raid:InvokeServer
-- ("create", 1, "raid_gun") lalu Raid:InvokeServer("start"); mati:
-- Raid:InvokeServer("back"). Toggle ON langsung jalan sekali, lalu
-- ulang tiap interval (Story 45 dtk, Raid 90 dtk - tebakan awal, sesuaikan
-- dari waktu clear stage asli). Toggle OFF keluar stage/raid dengan bersih.
-- Boss Rush + Dungeon MASIH SPY DULU (belum ada log). Setting:FireServer
-- ("hold", true) BELUM dipasang - belum jelas tombol/setting apa itu.
-- Baru di v0.15 (permintaan user 7 Des 16:24): panel AUTO FARM di bawah
-- dashboard - toggle Story, Raid, Boss Rush, Dungeon (bisa ON barengan,
-- jadi story jalan sambil raid + boss). Remote tiap mode BELUM ada:
-- toggle tidak mau nyala sebelum remote-nya diisi dari log SimpleSpy
-- user, supaya tidak menyesatkan. Kalau log sudah datang, tinggal isi
-- FarmRemotes + runFarmMode, UI dan loop-nya sudah siap.
-- Baru di v0.14 (laporan user 7 Des 14:39): jumlah kehitung BERLEBIHAN -
-- 5x roll x1 jadi Langka 145. Penyebab: (1) listener RemoteEvent ikut
-- menghitung hasil roll, padahal return InvokeServer SUDAH berisi semua
-- hasil (terbukti di Debug) -> satu hero kehitung 2x; (2) tiap execute
-- ulang, listener + loop Auto Roll LAMA tidak mati, jadi numpuk dan satu
-- roll kehitung berkali-kali. Perbaikan: listener DIHAPUS total, loop lama
-- dimatikan pakai session token, dan penyimpanan riwayat/counter pindah
-- ke key _G baru supaya hitungan lama yang ngaco tidak kebawa.
-- Baru di v0.13 (permintaan user 7 Des 14:33): input Catat Manual DIHAPUS -
-- deteksi otomatis sudah jalan (bukti: Langka 348, Epik 2, Legendaris 1
-- REDHAIR di screenshot), jadi input manual tidak diperlukan lagi.
-- Kotak Hasil Gacha diperbesar mengisi ruang bekas input manual.
-- Perbaiki juga badge versi: v0.12 kemarin salah tulis masih "v0.11".
-- Baru di v0.12 (laporan user 7 Des 12:47, dari Debug di screenshot):
-- Return Roll ternyata {ok=true, results={{stars=0, key="sand", evo=false,
-- refund=20, new=false}, ...}} - nama hero ada di field "key", BUKAN
-- "Name", dan "stars" di sini 0 untuk hero biasa. Parser v0.11 tidak
-- kenal field "key" dan tidak tahu rarity dari stars=0, jadi hasil roll
-- tidak masuk daftar sama sekali. v0.12: baca "key" sebagai nama hero,
-- petakan stars 0->Langka, 1->Epik, 2->Legendaris, 3->Mitos (asumsi
-- stars = tier 0-index; kalau pull Epik nanti stars-nya 1, asumsi benar.
-- Kalau Epik pun stars-nya 0, rarity harus dicari dari data hero game).
-- Nama key huruf kecil ditampilkan huruf besar (sand -> SAND).
-- Baru di v0.11 (laporan user 7 Des 12:31):
-- 1. UI dirombak jadi dashboard landscape 660x360 ala admin: header bar +
--    2 panel (kiri kontrol, kanan hasil), kartu statistik 4 rarity,
--    drag dari header bar atas, tombol HUB tetap ada.
-- 2. Parser diperbaiki: entri palsu "A new Mythic was just picked..."
--    masuk karena listener RemoteEvent mengira kalimat pengumuman itu
--    nama hero. Sekarang string kalimat panjang TIDAK dihitung sebagai
--    hero, dan nama hero kalimat juga ditolak di addHistory.
-- 3. Tombol "Hapus" buat bersihin riwayat + counter (hapus entri palsu).
-- 4. Auto Roll diperlambat ke 2 detik: Debug Roll #13 menunjukkan
--    server menolak "Summoning too..." (terlalu cepat) saat roll 1 detik.
-- Baru di v0.10 (permintaan user 7 Des 12:17): Mitos/Legendaris di-PIN di ATAS,
-- Epik/Langka di bawah garis pemisah, jadi Mitos tidak kegeser Langka.
-- Perbaikan dari v0.8 (permintaan user 7 Des 12:16): tampilkan SEMUA hasil
-- gacha, bukan cuma Mitos/Legendaris. Epik, Langka, dll sekarang masuk
-- daftar + counter. Juga perbaiki double-count di parser v0.8.
-- Perbaikan dari v0.7 (laporan user 7 Des 12:14):
-- User dapat Asta (ANTI-MAGIC SWORDSMAN, Mitos) di pity, tapi Hasil Gacha
-- tetap 0. Penyebab paling mungkin:
-- 1. Roll x10 mengembalikan 10 hero sekaligus. Parser v0.7 cuma cek hero
--    PERTAMA (res[1]). Kalau Mitos-nya di posisi ke-2..10, kelewat.
-- 2. Return InvokeServer mungkin bukan langsung hero, tapi hero dikirim
--    lewat RemoteEvent terpisah. v0.7 tidak mendengarkan event itu.
-- Perbaikan v0.8:
-- - Parser baru: scan SEMUA isi tabel hasil roll secara rekursif (semua
--   10 hero di x10), bukan cuma yang pertama. Setiap Mitos/Legendaris
--   yang ketemu masuk daftar.
-- - Listener RemoteEvent: hub juga dengarkan semua RemoteEvent di
--   ReplicatedStorage.Remotes, kalau ada event yang membawa hero Mitos /
--   Legendaris, langsung masuk daftar juga.
-- - Debug terlihat di hub: label "Debug terakhir" nunjukin raw return
--   roll terakhir (dipotong), jadi user bisa screenshot tanpa buka Console.
-- - Catat manual: kalau auto masih gagal, ketik nama hero di kotak manual
--   lalu tap "+ Mitos" / "+ Legendaris" - langsung masuk daftar, tanpa
--   execute ulang. Buat catat Asta yang tadi kelewat.
-- Tanpa loadstring luar. Copy semua file ini -> paste di Delta -> Execute.

print("[MyHub v0.34] Script mulai di-execute...")

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local RollRemote = nil
local remotesFolder = nil
local okFind, rf = pcall(function()
    return ReplicatedStorage:WaitForChild("Remotes", 5)
end)
if okFind then remotesFolder = rf end
if remotesFolder then RollRemote = remotesFolder:FindFirstChild("Roll") end
print("[MyHub v0.34] Roll remote ketemu:", RollRemote ~= nil)

local BannerMode = "limited"
local FeaturedId = "tempest"
local FeaturedAuto = false
local RollAmount = 1
local AutoRoll = false
local isRolling = false
local RollCount = _G.MyHubRollCountV14 or 0
-- Token sesi: tiap execute menaikkan ini, loop Auto Roll dari execute
-- lama akan berhenti sendiri begitu token berubah.
_G.MyHubSession = (_G.MyHubSession or 0) + 1
local MySession = _G.MyHubSession
local LastDebug = "Belum ada roll di sesi ini."

-- Key _G BARU (V14): listener lama dari v0.11-v0.13 masih menulis ke key
-- lama, jadi tidak bisa lagi mengotori hitungan v0.14. Hitungan mulai
-- dari 0 yang bersih (angka lama 145 itu hasil hitung ganda, dibuang).
local HistoryTop = {}
local HistoryRest = {}
_G.MyHubHistoryTopV14 = HistoryTop
_G.MyHubHistoryRestV14 = HistoryRest
local History = HistoryTop -- kompatibilitas: kode lama yang pakai History = daftar atas
local MythicCount = 0
local LegendaryCount = 0
local EpicCount = 0
local RareCount = 0

local function normRarity(raw)
    if raw == nil then return nil end
    local s = tostring(raw):lower()
    if s:find("mitos") or s:find("mythic") then return "Mitos" end
    if s:find("legend") then return "Legendaris" end
    if s:find("epik") or s:find("epic") then return "Epik" end
    if s:find("langka") or s:find("rare") then return "Langka" end
    return nil
end


local function isRarityWord(raw)
    if raw == nil then return nil end
    local s = tostring(raw):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if s == "mitos" or s == "mythic" then return "Mitos" end
    if s == "legendaris" or s == "legendary" then return "Legendaris" end
    if s == "epik" or s == "epic" then return "Epik" end
    if s == "langka" or s == "rare" then return "Langka" end
    return nil
end

local function getField(t, ...)
    if type(t) ~= "table" then return nil end
    for _, k in ipairs({...}) do
        if t[k] ~= nil then return t[k] end
    end
    return nil
end

local function addHistory(name, rarity)
    if rarity == nil then return false end
    -- Tolak nama kalimat pengumuman, misal "A new Mythic was just picked..."
    -- Key hero dari game huruf kecil ("sand") -> tampilkan huruf besar ("SAND")
    if type(name) == "string" and name ~= "" and name == string.lower(name) then
        name = string.upper(name)
    end
    local nm = tostring(name or "")
    local low = nm:lower()
    if #nm > 35 or low:find("just picked") or low:find("check it") or low:find("before you summon") or low:find("was just") or low:find("new mythic") then
        print("[MyHub v0.34] Nama ditolak (kalimat pengumuman, bukan hero):", nm)
        return false
    end
    if rarity == "Mitos" then MythicCount = MythicCount + 1
    elseif rarity == "Legendaris" then LegendaryCount = LegendaryCount + 1
    elseif rarity == "Epik" then EpicCount = EpicCount + 1
    elseif rarity == "Langka" then RareCount = RareCount + 1 end
    _G.MyHubMythicCountV14 = MythicCount
    _G.MyHubLegendCountV14 = LegendaryCount
    _G.MyHubEpicCountV14 = EpicCount
    _G.MyHubRareCountV14 = RareCount
    if rarity == "Mitos" or rarity == "Legendaris" then
        table.insert(HistoryTop, 1, rarity .. " - " .. tostring(name or "???"))
        if #HistoryTop > 6 then table.remove(HistoryTop) end
    else
        table.insert(HistoryRest, 1, rarity .. " - " .. tostring(name or "???"))
        if #HistoryRest > 6 then table.remove(HistoryRest) end
    end
    print("[MyHub v0.34] DAPAT " .. rarity .. ": " .. tostring(name))
    return true
end

-- Scan satu tabel hero, return name, rarity
local function parseSingle(t)
    if type(t) ~= "table" then return nil, nil end
    local name = getField(t, "Name", "name", "Character", "character", "Hero", "hero", "Key", "key", "Id", "id", "DisplayName")
    local stars = getField(t, "Stars", "stars", "Star", "star")
    if stars then
        local n = tonumber(stars)
        -- stars di return Roll: 0 = hero biasa. Dipetakan sebagai tier
        -- 0-index (0->Langka, 1->Epik, 2->Legendaris, 3->Mitos); kalau
        -- stars datang sebagai 4/5/6 literal, itu juga ditangani.
        if n == 0 then return name, "Langka" end
        if n == 1 or n == 4 then return name, "Epik" end
        if n == 2 or n == 5 then return name, "Legendaris" end
        if n == 3 or n == 6 then return name, "Mitos" end
    end
    local rar = getField(t, "Rarity", "rarity", "Tier", "tier")
    if rar then return name, normRarity(rar) end
    -- Hasil roll asli: punya "key" + "evo"/"refund"/"new", tapi tanpa
    -- stars/rarity yang kebaca -> tetap tampilkan sebagai Langka
    -- (mayoritas roll memang Langka, 79.98%), daripada hilang total.
    if name and (t.key ~= nil or t.Key ~= nil or t.evo ~= nil or t.refund ~= nil or t.new ~= nil) then
        return name, "Langka"
    end
    return name, nil
end

-- Scan rekursif SEMUA hero di hasil roll (penting buat x10)
local function scanForHeroes(t, depth, visited)
    if type(t) ~= "table" then return 0 end
    if depth > 3 then return 0 end
    if visited[t] then return 0 end
    visited[t] = true
    local name, rarity = parseSingle(t)
    if rarity then
        if addHistory(name, rarity) then return 1 end
        return 0
    end
    local added = 0
    for _, v in pairs(t) do
        if type(v) == "table" then
            added = added + scanForHeroes(v, depth + 1, visited)
        elseif type(v) == "string" then
            -- Hanya kata rarity persis ("Mythic", "Epic", ...). Kalimat
            -- pengumuman seperti "A new Mythic was just picked..." diabaikan.
            local r = isRarityWord(v)
            if r then
                local n = name or (type(t[1]) == "string" and isRarityWord(t[1]) == nil and t[1] or nil)
                if n and n ~= v then
                    if addHistory(n, r) then added = added + 1 end
                end
                break
            end
        end
    end
    return added
end

local function doRoll()
    if not RollRemote then return false end
    if isRolling then return false end
    isRolling = true
    local ok, res = pcall(function()
        if BannerMode == "limited" then
            return RollRemote:InvokeServer(RollAmount, "cloverrivals", nil, nil, "normal")
        elseif BannerMode == "standard" then
            if FeaturedAuto then
                return RollRemote:InvokeServer(RollAmount, nil, nil, nil, "normal")
            else
                return RollRemote:InvokeServer(RollAmount, nil, nil, FeaturedId, "normal")
            end
        else
            return RollRemote:InvokeServer(RollAmount, nil, nil, nil, "normal")
        end
    end)
    isRolling = false
    if ok then
        RollCount = RollCount + 1
        _G.MyHubRollCountV14 = RollCount
        local okJ, js = pcall(function() return HttpService:JSONEncode(res) end)
        local raw = okJ and js or tostring(res)
        LastDebug = "Roll #" .. tostring(RollCount) .. ": " .. string.sub(raw, 1, 120)
        print("[MyHub v0.34] Roll return raw:", raw)
        local visited = {}
        local added = 0
        if type(res) == "table" then
            added = scanForHeroes(res, 0, visited)
        elseif type(res) == "string" then
            local r = isRarityWord(res)
            if r then addHistory(res, r) added = 1 end
        end
        if added == 0 then
            print("[MyHub v0.34] Tidak ada hasil terbaca di return ini. Cek Debug di hub.")
        end
    else
        LastDebug = "Roll gagal: " .. tostring(res)
        print("[MyHub v0.34] Roll gagal:", tostring(res))
    end
    return ok
end

local function scanFeatured()
    print("[MyHub v0.34] Scan featured standar...")
    pcall(function()
        local found = 0
        for _, v in pairs(ReplicatedStorage:GetDescendants()) do
            if v:IsA("StringValue") then
                local val = tostring(v.Value or "")
                if val ~= "" and #val < 40 then
                    print("[Scan] StringValue:", v:GetFullName(), "=", val)
                    found = found + 1
                    if found > 30 then break end
                end
            end
        end
    end)
    print("[MyHub v0.34] Scan selesai.")
end

-- ===== UI NATIVE v0.11: DASHBOARD LANDSCAPE =====
-- Layout landscape 660x360, gaya dashboard admin: header bar + 2 panel.
-- Kiri: kontrol (banner, jumlah, auto roll). Kanan: hasil gacha + catat manual.
-- Drag dari header bar atas.
local function getGuiParent()
    local ok, hui = pcall(gethui)
    if ok and hui then return hui end
    local ok2, core = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and core then return core end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local parent = getGuiParent()
for _, n in ipairs({"MyHubV05", "MyHubV04", "MyHubV06", "MyHubV07", "MyHubV08", "MyHubV09", "MyHubV10", "MyHubV11", "MyHubV12", "MyHubV13", "MyHubV14", "MyHubV15", "MyHubV16", "MyHubV17", "MyHubV18", "MyHubV19", "MyHubV20", "MyHubV21", "MyHubV22", "MyHubV23", "MyHubV24", "MyHubV25", "MyHubV26", "MyHubV27", "MyHubV28", "MyHubV29", "MyHubV30", "MyHubV31", "MyHubV32", "MyHubV33"}) do
    local o = parent:FindFirstChild(n)
    if o then o:Destroy() end
end
local old = parent:FindFirstChild("MyHubV34")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "MyHubV34"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = parent

local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(0, 56, 0, 56)
floatBtn.Position = UDim2.new(1, -70, 0, 120)
floatBtn.BackgroundColor3 = Color3.fromRGB(230, 57, 70)
floatBtn.Text = "HUB"
floatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
floatBtn.TextSize = 16
floatBtn.Font = Enum.Font.GothamBold
floatBtn.Parent = gui
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(0, 28)

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 820, 0, 572)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.Position = UDim2.new(0.5, 0, 0.5, 0)
frame.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)

-- Skala responsif (v0.34): hub mengecil mengikuti layar HP biar muat
-- semua dengan margin (tidak mepet tepi, gampang digeser/minimize/close).
local HubScale = 1
local frameScale = Instance.new("UIScale")
frameScale.Parent = frame
local function fitScale()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    HubScale = math.min(1, (vp.X - 24) / 820, (vp.Y - 24) / 572)
    if HubScale < 0.55 then HubScale = 0.55 end
    frameScale.Scale = HubScale
end
fitScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale)
end

-- Header bar
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 46)
header.Position = UDim2.new(0, 0, 0, 0)
header.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
header.BorderSizePixel = 0
header.Parent = frame
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)

local accent = Instance.new("Frame")
accent.Size = UDim2.new(0, 4, 0, 28)
accent.Position = UDim2.new(0, 12, 0, 9)
accent.BackgroundColor3 = Color3.fromRGB(245, 158, 11)
accent.BorderSizePixel = 0
accent.Parent = header
Instance.new("UICorner", accent).CornerRadius = UDim.new(0, 2)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 300, 0, 46)
title.Position = UDim2.new(0, 24, 0, 0)
title.BackgroundTransparency = 1
title.Text = "MY HUB  •  Anime Pixel Legends"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 16
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local verBadge = Instance.new("TextLabel")
verBadge.Size = UDim2.new(0, 92, 0, 22)
verBadge.Position = UDim2.new(0, 410, 0, 12)
verBadge.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
verBadge.Text = "v0.34 • NO KEY"
verBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
verBadge.TextSize = 11
verBadge.Font = Enum.Font.GothamBold
verBadge.Parent = header
Instance.new("UICorner", verBadge).CornerRadius = UDim.new(0, 11)

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0, 132, 0, 22)
statusLabel.Position = UDim2.new(0, 590, 0, 12)
statusLabel.BackgroundColor3 = Color3.fromRGB(20, 83, 45)
statusLabel.Text = "● Roll: ketemu"
statusLabel.TextColor3 = Color3.fromRGB(187, 247, 208)
statusLabel.TextSize = 11
statusLabel.Font = Enum.Font.GothamBold
statusLabel.Parent = header
Instance.new("UICorner", statusLabel).CornerRadius = UDim.new(0, 11)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 38, 0, 38)
closeBtn.Position = UDim2.new(0, 774, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(220, 38, 38)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 14
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 38, 0, 38)
minBtn.Position = UDim2.new(0, 730, 0, 4)
minBtn.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.TextSize = 16
minBtn.Font = Enum.Font.GothamBold
minBtn.Parent = header
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 8)

-- Panel kiri: kontrol
-- SIDEBAR TAB (v0.29): gaya hub modern - sidebar kiri + halaman konten.
-- Tab: GACHA (banner+roll+hasil), FARM (auto farm+battle), CREST
-- (lambang+bulk), LELANG (auto bid). Satu halaman tampil tiap saat.
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 150, 0, 526)
sidebar.Position = UDim2.new(0, 0, 0, 46)
sidebar.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
sidebar.BorderSizePixel = 0
sidebar.Parent = frame
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 14)

local pages = {}
local function makePage(name)
    local pg = Instance.new("Frame")
    pg.Size = UDim2.new(0, 670, 0, 526)
    pg.Position = UDim2.new(0, 150, 0, 46)
    pg.BackgroundTransparency = 1
    pg.BorderSizePixel = 0
    pg.Visible = false
    pg.Parent = frame
    pages[name] = pg
    return pg
end
local gachaPage = makePage("gacha")
local farmPage = makePage("farm")
local crestPage = makePage("crest")
local lelangPage = makePage("lelang")

local tabBtns = {}
local currentTab = "gacha"
local function showPage(name)
    currentTab = name
    for n, pg in pairs(pages) do pg.Visible = (n == name) end
    for n, btn in pairs(tabBtns) do
        btn.BackgroundColor3 = (n == name) and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85)
    end
end
local function makeTabBtn(text, name, y)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 134, 0, 40)
    b.Position = UDim2.new(0, 8, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
    b.Text = text
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.Parent = sidebar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    b.Activated:Connect(function() showPage(name) end)
    tabBtns[name] = b
    return b
end
makeTabBtn("GACHA", "gacha", 12)
makeTabBtn("FARM", "farm", 60)
makeTabBtn("CREST", "crest", 108)
makeTabBtn("LELANG", "lelang", 156)
local sideVer = Instance.new("TextLabel")
sideVer.Size = UDim2.new(0, 134, 0, 14)
sideVer.Position = UDim2.new(0, 8, 0, 500)
sideVer.BackgroundTransparency = 1
sideVer.Text = "MY HUB v0.29"
sideVer.TextColor3 = Color3.fromRGB(148, 163, 184)
sideVer.TextSize = 10
sideVer.Font = Enum.Font.GothamBold
sideVer.TextXAlignment = Enum.TextXAlignment.Center
sideVer.Parent = sidebar
showPage("gacha")

local leftPanel = Instance.new("Frame")
leftPanel.Size = UDim2.new(0, 310, 0, 294)
leftPanel.Position = UDim2.new(0, 12, 0, 12)
leftPanel.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
leftPanel.BorderSizePixel = 0
leftPanel.Parent = gachaPage
Instance.new("UICorner", leftPanel).CornerRadius = UDim.new(0, 12)

local function sectionLabel(parentFrame, text, x, y)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0, 200, 0, 16)
    l.Position = UDim2.new(0, x, 0, y)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(148, 163, 184)
    l.TextSize = 11
    l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parentFrame
    return l
end

sectionLabel(leftPanel, "BANNER", 12, 10)

local bannerBtns = {}
for i, b in ipairs({{id="limited", text="LIMITED"}, {id="standard", text="STANDAR"}, {id="all", text="SEMUA"}}) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 90, 0, 36)
    btn.Position = UDim2.new(0, 12 + (i - 1) * 98, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
    btn.Text = b.text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamBold
    btn.Parent = leftPanel
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
    bannerBtns[b.id] = btn
end

local featLabel = Instance.new("TextLabel")
featLabel.Size = UDim2.new(0, 286, 0, 14)
featLabel.Position = UDim2.new(0, 12, 0, 74)
featLabel.BackgroundTransparency = 1
featLabel.Text = "Featured Standar (manual, kalau tidak AUTO):"
featLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
featLabel.TextSize = 11
featLabel.Font = Enum.Font.Gotham
featLabel.TextXAlignment = Enum.TextXAlignment.Left
featLabel.Parent = leftPanel

local featBox = Instance.new("TextBox")
featBox.Size = UDim2.new(0, 168, 0, 32)
featBox.Position = UDim2.new(0, 12, 0, 92)
featBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
featBox.Text = "tempest"
featBox.TextColor3 = Color3.fromRGB(0, 0, 0)
featBox.TextSize = 14
featBox.Font = Enum.Font.GothamBold
featBox.ClearTextOnFocus = false
featBox.Parent = leftPanel
Instance.new("UICorner", featBox).CornerRadius = UDim.new(0, 8)

local updateBtn = Instance.new("TextButton")
updateBtn.Size = UDim2.new(0, 110, 0, 32)
updateBtn.Position = UDim2.new(0, 188, 0, 92)
updateBtn.BackgroundColor3 = Color3.fromRGB(22, 163, 74)
updateBtn.Text = "Update Banner"
updateBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
updateBtn.TextSize = 12
updateBtn.Font = Enum.Font.GothamBold
updateBtn.Parent = leftPanel
Instance.new("UICorner", updateBtn).CornerRadius = UDim.new(0, 8)

sectionLabel(leftPanel, "JUMLAH ROLL", 12, 132)

local amountBtns = {}
for i, amt in ipairs({1, 10, 50}) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 90, 0, 36)
    b.Position = UDim2.new(0, 12 + (i - 1) * 98, 0, 150)
    b.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
    b.Text = "x" .. tostring(amt)
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 15
    b.Font = Enum.Font.GothamBold
    b.Parent = leftPanel
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 9)
    amountBtns[amt] = b
end

local autoLabel = Instance.new("TextLabel")
autoLabel.Size = UDim2.new(0, 120, 0, 30)
autoLabel.Position = UDim2.new(0, 12, 0, 196)
autoLabel.BackgroundTransparency = 1
autoLabel.Text = "Auto Roll"
autoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
autoLabel.TextSize = 15
autoLabel.Font = Enum.Font.GothamBold
autoLabel.TextXAlignment = Enum.TextXAlignment.Left
autoLabel.Parent = leftPanel

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 60, 0, 30)
toggleBtn.Position = UDim2.new(0, 238, 0, 196)
toggleBtn.BackgroundColor3 = Color3.fromRGB(71, 85, 105)
toggleBtn.Text = ""
toggleBtn.Parent = leftPanel
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 15)

local knob = Instance.new("Frame")
knob.Size = UDim2.new(0, 26, 0, 26)
knob.Position = UDim2.new(0, 2, 0, 2)
knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
knob.BorderSizePixel = 0
knob.Parent = toggleBtn
Instance.new("UICorner", knob).CornerRadius = UDim.new(0, 13)

local stateLabel = Instance.new("TextLabel")
stateLabel.Size = UDim2.new(0, 286, 0, 16)
stateLabel.Position = UDim2.new(0, 12, 0, 232)
stateLabel.BackgroundTransparency = 1
stateLabel.Text = "Status: OFF"
stateLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
stateLabel.TextSize = 12
stateLabel.Font = Enum.Font.Gotham
stateLabel.TextXAlignment = Enum.TextXAlignment.Left
stateLabel.Parent = leftPanel

local onceBtn = Instance.new("TextButton")
onceBtn.Size = UDim2.new(0, 286, 0, 32)
onceBtn.Position = UDim2.new(0, 12, 0, 254)
onceBtn.BackgroundColor3 = Color3.fromRGB(245, 158, 11)
onceBtn.Text = "Roll Sekali"
onceBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
onceBtn.TextSize = 14
onceBtn.Font = Enum.Font.GothamBold
onceBtn.Parent = leftPanel
Instance.new("UICorner", onceBtn).CornerRadius = UDim.new(0, 9)

-- Panel kanan: hasil gacha
local rightPanel = Instance.new("Frame")
rightPanel.Size = UDim2.new(0, 310, 0, 294)
rightPanel.Position = UDim2.new(0, 334, 0, 12)
rightPanel.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
rightPanel.BorderSizePixel = 0
rightPanel.Parent = gachaPage
Instance.new("UICorner", rightPanel).CornerRadius = UDim.new(0, 12)

sectionLabel(rightPanel, "HASIL GACHA", 12, 10)

local clearBtn = Instance.new("TextButton")
clearBtn.Size = UDim2.new(0, 60, 0, 20)
clearBtn.Position = UDim2.new(0, 238, 0, 8)
clearBtn.BackgroundColor3 = Color3.fromRGB(185, 28, 28)
clearBtn.Text = "Hapus"
clearBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
clearBtn.TextSize = 11
clearBtn.Font = Enum.Font.GothamBold
clearBtn.Parent = rightPanel
Instance.new("UICorner", clearBtn).CornerRadius = UDim.new(0, 10)

-- Kartu statistik 4 rarity
local statDefs = {
    {key="Mitos", name="MITOS", color=Color3.fromRGB(232, 121, 249)},
    {key="Legendaris", name="LEGENDARIS", color=Color3.fromRGB(251, 191, 36)},
    {key="Epik", name="EPIK", color=Color3.fromRGB(167, 139, 250)},
    {key="Langka", name="LANGKA", color=Color3.fromRGB(96, 165, 250)},
}
local statVals = {}
for i, def in ipairs(statDefs) do
    local card = Instance.new("Frame")
    card.Size = UDim2.new(0, 66, 0, 46)
    card.Position = UDim2.new(0, 12 + (i - 1) * 74, 0, 30)
    card.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
    card.BorderSizePixel = 0
    card.Parent = rightPanel
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    local val = Instance.new("TextLabel")
    val.Size = UDim2.new(1, 0, 0, 24)
    val.Position = UDim2.new(0, 0, 0, 3)
    val.BackgroundTransparency = 1
    val.Text = "0"
    val.TextColor3 = def.color
    val.TextSize = 17
    val.Font = Enum.Font.GothamBold
    val.Parent = card
    local nm = Instance.new("TextLabel")
    nm.Size = UDim2.new(1, 0, 0, 13)
    nm.Position = UDim2.new(0, 0, 0, 28)
    nm.BackgroundTransparency = 1
    nm.Text = def.name
    nm.TextColor3 = Color3.fromRGB(148, 163, 184)
    nm.TextSize = 9
    nm.Font = Enum.Font.GothamBold
    nm.Parent = card
    statVals[def.key] = val
end

local histTitle = Instance.new("TextLabel")
histTitle.Size = UDim2.new(0, 200, 0, 1)
histTitle.Position = UDim2.new(0, 12, 0, 78)
histTitle.BackgroundTransparency = 1
histTitle.Text = ""
histTitle.TextSize = 1
histTitle.Parent = rightPanel

local histBox = Instance.new("TextLabel")
histBox.Size = UDim2.new(0, 286, 0, 150)
histBox.Position = UDim2.new(0, 12, 0, 82)
histBox.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
histBox.Text = "Belum ada Mitos/Legendaris di sesi ini."
histBox.TextColor3 = Color3.fromRGB(255, 255, 255)
histBox.TextSize = 12
histBox.Font = Enum.Font.Gotham
histBox.TextXAlignment = Enum.TextXAlignment.Left
histBox.TextYAlignment = Enum.TextYAlignment.Top
histBox.TextWrapped = true
histBox.Parent = rightPanel
Instance.new("UICorner", histBox).CornerRadius = UDim.new(0, 8)

local debugLabel = Instance.new("TextLabel")
debugLabel.Size = UDim2.new(0, 286, 0, 20)
debugLabel.Position = UDim2.new(0, 12, 0, 236)
debugLabel.BackgroundTransparency = 1
debugLabel.Text = "Debug terakhir: belum ada roll."
debugLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
debugLabel.TextSize = 10
debugLabel.Font = Enum.Font.Gotham
debugLabel.TextXAlignment = Enum.TextXAlignment.Left
debugLabel.TextYAlignment = Enum.TextYAlignment.Top
debugLabel.TextWrapped = true
debugLabel.Parent = rightPanel

-- Jawaban lengkap server (tanpa potong) untuk Console, supaya pesan
-- (Dipindah ke sini di v0.25: di v0.24 blok ini ada SETELAH Crest,
-- sehingga doCrestRoll manggil fullRes global yang nil -> error.)
-- penolakan seperti {"ok":false,"msg":"..."} kelihatan utuh.
local function fullRes(res)
    if type(res) == "table" then
        local okJ, js = pcall(function() return HttpService:JSONEncode(res) end)
        return okJ and js or "{...}"
    end
    return tostring(res)
end

-- Baca jawaban server: ok==false = ditolak server (bukan error Lua).
-- Balikin (berhasil?, pesan).
local function respInfo(res)
    if type(res) == "table" then
        if res.ok == false then
            return false, (type(res.msg) == "string" and res.msg or "")
        end
        return true, ""
    end
    if res == false then return false, "" end
    return true, ""
end

local crestPanel = Instance.new("Frame")
crestPanel.Size = UDim2.new(0, 310, 0, 294)
crestPanel.Position = UDim2.new(0, 12, 0, 12)
crestPanel.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
crestPanel.BorderSizePixel = 0
crestPanel.Parent = crestPage
Instance.new("UICorner", crestPanel).CornerRadius = UDim.new(0, 12)

-- CREST (Lambang) - dari log spy user: Crest:InvokeServer("roll", heroId)
local crestRemote = remotesFolder and remotesFolder:FindFirstChild("Crest") or nil
local CrestAuto = false
-- State Bulk Crest (v0.25) - dideklarasi di sini supaya handler Auto di
-- bawah bisa melihatnya (local harus dideklarasi SEBELUM closure).
local CrestBulkRunning = false
local CrestBulkTotal = 0
local CrestBulkDone = 0
local CrestBulkMythic = 0
local CrestBulkToken = 0
print("[MyHub v0.34] Crest remote ketemu:", crestRemote ~= nil)

local crestLabel = Instance.new("TextLabel")
crestLabel.Size = UDim2.new(0, 286, 0, 14)
crestLabel.Position = UDim2.new(0, 12, 0, 12)
crestLabel.BackgroundTransparency = 1
crestLabel.Text = "CREST (Lambang)  •  hero:"
crestLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
crestLabel.TextSize = 10
crestLabel.Font = Enum.Font.GothamBold
crestLabel.TextXAlignment = Enum.TextXAlignment.Left
crestLabel.Parent = crestPanel

local crestBox = Instance.new("TextBox")
crestBox.Size = UDim2.new(0, 110, 0, 28)
crestBox.Position = UDim2.new(0, 12, 0, 28)
crestBox.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
crestBox.Text = "antimagic"
crestBox.PlaceholderText = "hero id"
crestBox.TextColor3 = Color3.fromRGB(255, 255, 255)
crestBox.TextSize = 12
crestBox.Font = Enum.Font.Gotham
crestBox.ClearTextOnFocus = false
crestBox.Parent = crestPanel
Instance.new("UICorner", crestBox).CornerRadius = UDim.new(0, 8)

local crestRollBtn = Instance.new("TextButton")
crestRollBtn.Size = UDim2.new(0, 80, 0, 28)
crestRollBtn.Position = UDim2.new(0, 130, 0, 28)
crestRollBtn.BackgroundColor3 = Color3.fromRGB(245, 158, 11)
crestRollBtn.Text = "Roll"
crestRollBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
crestRollBtn.TextSize = 12
crestRollBtn.Font = Enum.Font.GothamBold
crestRollBtn.Parent = crestPanel
Instance.new("UICorner", crestRollBtn).CornerRadius = UDim.new(0, 8)

local crestAutoBtn = Instance.new("TextButton")
crestAutoBtn.Size = UDim2.new(0, 76, 0, 28)
crestAutoBtn.Position = UDim2.new(0, 218, 0, 28)
crestAutoBtn.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
crestAutoBtn.Text = "Auto: OFF"
crestAutoBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
crestAutoBtn.TextSize = 11
crestAutoBtn.Font = Enum.Font.GothamBold
crestAutoBtn.Parent = crestPanel
Instance.new("UICorner", crestAutoBtn).CornerRadius = UDim.new(0, 8)

local crestStatusLabel = Instance.new("TextLabel")
crestStatusLabel.Size = UDim2.new(0, 286, 0, 40)
crestStatusLabel.Position = UDim2.new(0, 12, 0, 96)
crestStatusLabel.BackgroundTransparency = 1
crestStatusLabel.Text = "Crest: belum ada roll."
crestStatusLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
crestStatusLabel.TextSize = 10
crestStatusLabel.Font = Enum.Font.Gotham
crestStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
crestStatusLabel.TextYAlignment = Enum.TextYAlignment.Top
crestStatusLabel.TextWrapped = true
crestStatusLabel.Parent = crestPanel

local crestHint = Instance.new("TextLabel")
crestHint.Size = UDim2.new(0, 286, 0, 28)
crestHint.Position = UDim2.new(0, 12, 0, 140)
crestHint.BackgroundTransparency = 1
crestHint.Text = "Tips: kirim Debug label 1x roll Crest biar deteksi Mythic akurat + bisa auto-stop."
crestHint.TextColor3 = Color3.fromRGB(148, 163, 184)
crestHint.TextSize = 10
crestHint.Font = Enum.Font.Gotham
crestHint.TextXAlignment = Enum.TextXAlignment.Left
crestHint.TextYAlignment = Enum.TextYAlignment.Top
crestHint.TextWrapped = true
crestHint.Parent = crestPanel

local function doCrestRoll()
    if not crestRemote then
        print("[MyHub v0.34] Crest remote tidak ketemu.")
        return
    end
    local hero = crestBox.Text ~= "" and string.lower(crestBox.Text) or "antimagic"
    local ok, res = pcall(function() return crestRemote:InvokeServer("roll", hero) end)
    print("[MyHub v0.34] Crest roll (" .. hero .. ") ->", fullRes(res))
    crestStatusLabel.Text = "Crest (" .. hero .. "): " .. string.sub(fullRes(res), 1, 120)
end
crestRollBtn.Activated:Connect(function() doCrestRoll() end)
crestAutoBtn.Activated:Connect(function()
    CrestAuto = not CrestAuto
    if CrestAuto and CrestBulkRunning then
        CrestBulkRunning = false
        CrestBulkToken = CrestBulkToken + 1
        print("[MyHub v0.34] Bulk Crest dihentikan (Auto Crest dinyalakan).")
    end
    crestAutoBtn.Text = CrestAuto and "Auto: ON" or "Auto: OFF"
    crestAutoBtn.BackgroundColor3 = CrestAuto and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85)
    print("[MyHub v0.34] Auto Crest:", CrestAuto)
end)

-- BULK CREST (v0.25): tiruan gamepass 'Gulungan Lambang Instan'.
local function makeBulkBtn(text, x, w, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, w, 0, 28)
    b.Position = UDim2.new(0, x, 0, 62)
    b.BackgroundColor3 = color
    b.Text = text
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 11
    b.Font = Enum.Font.GothamBold
    b.Parent = crestPanel
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    return b
end
local bulkBtns = {}
bulkBtns.b100 = makeBulkBtn("x100", 12, 62, Color3.fromRGB(124, 58, 237))
bulkBtns.b500 = makeBulkBtn("x500", 80, 62, Color3.fromRGB(124, 58, 237))
bulkBtns.b1000 = makeBulkBtn("x1000", 148, 70, Color3.fromRGB(124, 58, 237))
bulkBtns.stop = makeBulkBtn("STOP", 224, 70, Color3.fromRGB(51, 65, 85))

local function refreshCrestBulkUI()
    bulkBtns.stop.BackgroundColor3 = CrestBulkRunning and Color3.fromRGB(220, 38, 38) or Color3.fromRGB(51, 65, 85)
end

local function stopCrestBulk(reason)
    if not CrestBulkRunning then return end
    CrestBulkRunning = false
    CrestBulkToken = CrestBulkToken + 1
    refreshCrestBulkUI()
    print("[MyHub v0.34] Bulk Crest berhenti (" .. (reason or "manual") .. "): " .. CrestBulkDone .. "/" .. CrestBulkTotal)
end

local function startCrestBulk(n)
    if CrestBulkRunning then
        print("[MyHub v0.34] Bulk Crest sudah jalan, STOP dulu.")
        return
    end
    if not crestRemote then
        print("[MyHub v0.34] Crest remote tidak ketemu.")
        return
    end
    if CrestAuto then
        CrestAuto = false
        crestAutoBtn.Text = "Auto: OFF"
        crestAutoBtn.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
    end
    CrestBulkRunning = true
    CrestBulkTotal = n
    CrestBulkDone = 0
    CrestBulkMythic = 0
    CrestBulkToken = CrestBulkToken + 1
    local myToken = CrestBulkToken
    refreshCrestBulkUI()
    print("[MyHub v0.34] Bulk Crest mulai: " .. n .. "x")
    task.spawn(function()
        local fails = 0
        local hero = crestBox.Text ~= "" and string.lower(crestBox.Text) or "antimagic"
        while CrestBulkRunning and myToken == CrestBulkToken and CrestBulkDone < CrestBulkTotal do
            local ok, res = pcall(function() return crestRemote:InvokeServer("roll", hero) end)
            if ok then
                local sOk, _m = respInfo(res)
                if sOk then
                    fails = 0
                    CrestBulkDone = CrestBulkDone + 1
                    local low = string.lower(fullRes(res))
                    if string.find(low, "mythic", 1, true) then
                        CrestBulkMythic = CrestBulkMythic + 1
                        print("[MyHub v0.34] Crest bulk: ada 'mythic' di roll ke-" .. CrestBulkDone .. ": " .. fullRes(res))
                    end
                    crestStatusLabel.Text = "Bulk Crest: " .. CrestBulkDone .. "/" .. CrestBulkTotal .. " - Mythic? " .. CrestBulkMythic
                    task.wait(0.5)
                else
                    fails = fails + 1
                    print("[MyHub v0.34] Crest bulk ditolak server (" .. fails .. "x): " .. fullRes(res))
                    if fails >= 3 then
                        crestStatusLabel.Text = "Bulk Crest STOP: server menolak 3x (" .. CrestBulkDone .. "/" .. CrestBulkTotal .. ")."
                        break
                    end
                    task.wait(2)
                end
            else
                fails = fails + 1
                print("[MyHub v0.34] Crest bulk gagal panggil (" .. fails .. "x): " .. tostring(res))
                if fails >= 3 then
                    crestStatusLabel.Text = "Bulk Crest STOP: gagal 3x (" .. CrestBulkDone .. "/" .. CrestBulkTotal .. ")."
                    break
                end
                task.wait(2)
            end
        end
        CrestBulkRunning = false
        refreshCrestBulkUI()
        if CrestBulkDone >= CrestBulkTotal then
            crestStatusLabel.Text = "Bulk Crest selesai: " .. CrestBulkDone .. "/" .. CrestBulkTotal .. " - Mythic? " .. CrestBulkMythic
        end
        print("[MyHub v0.34] Bulk Crest selesai: " .. CrestBulkDone .. "/" .. CrestBulkTotal .. " - Mythic? " .. CrestBulkMythic)
    end)
end

bulkBtns.b100.Activated:Connect(function() startCrestBulk(100) end)
bulkBtns.b500.Activated:Connect(function() startCrestBulk(500) end)
bulkBtns.b1000.Activated:Connect(function() startCrestBulk(1000) end)
bulkBtns.stop.Activated:Connect(function() stopCrestBulk("manual") end)

-- AUTO BID LELANG: toggle = bid SEMUA item page 1 yang rarity-nya
-- Mythic ke atas (r >= BidMinRarity), harga tertinggi (cur) di bawah
-- Batas Harga, dan sisa waktu <= 1 menit. Tombol AUTO BID di tabel =
-- auto bid item itu saja (rarity bebas). Bid +10% pakai angka "next"
-- dari server, +20%/+30% = ceil(cur x (1+raise)); kalau hasil raise
-- lewat Batas Harga tapi "next" masih masuk, bid pakai "next".
-- Di-outbid -> bid lagi, berhenti kalau lewat Batas Harga.
-- Kotak nama gear = pencarian server (parameter q browse).
local BidAuto = false
local BidMaxPrice = 300000
local BidMinRarity = 5 -- rarity minimum auto bid global (Mythic ke atas)
local BidRaise = 0.10
local AuctionRemote = remotesFolder and remotesFolder:FindFirstChild("Auction") or nil
local BidRemote = AuctionRemote
print("[MyHub v0.34] Auction remote ketemu:", BidRemote ~= nil)

local bidBar = Instance.new("Frame")
bidBar.Size = UDim2.new(0, 636, 0, 72)
bidBar.Position = UDim2.new(0, 12, 0, 12)
bidBar.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
bidBar.BorderSizePixel = 0
bidBar.Parent = lelangPage
Instance.new("UICorner", bidBar).CornerRadius = UDim.new(0, 12)

local bidTitle = Instance.new("TextLabel")
bidTitle.Size = UDim2.new(0, 110, 0, 14)
bidTitle.Position = UDim2.new(0, 12, 0, 6)
bidTitle.BackgroundTransparency = 1
bidTitle.Text = "AUTO BID LELANG"
bidTitle.TextColor3 = Color3.fromRGB(148, 163, 184)
bidTitle.TextSize = 10
bidTitle.Font = Enum.Font.GothamBold
bidTitle.TextXAlignment = Enum.TextXAlignment.Left
bidTitle.Parent = bidBar

local bidToggle = Instance.new("TextButton")
bidToggle.Size = UDim2.new(0, 64, 0, 28)
bidToggle.Position = UDim2.new(0, 12, 0, 24)
bidToggle.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
bidToggle.Text = BidRemote and "OFF" or "OFF - SPY"
bidToggle.TextColor3 = BidRemote and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(251, 191, 36)
bidToggle.TextSize = 11
bidToggle.Font = Enum.Font.GothamBold
bidToggle.Parent = bidBar
Instance.new("UICorner", bidToggle).CornerRadius = UDim.new(0, 8)

local bidMaxLabel = Instance.new("TextLabel")
bidMaxLabel.Size = UDim2.new(0, 78, 0, 28)
bidMaxLabel.Position = UDim2.new(0, 80, 0, 24)
bidMaxLabel.BackgroundTransparency = 1
bidMaxLabel.Text = "Batas Harga:"
bidMaxLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
bidMaxLabel.TextSize = 11
bidMaxLabel.Font = Enum.Font.Gotham
bidMaxLabel.TextXAlignment = Enum.TextXAlignment.Right
bidMaxLabel.Parent = bidBar

local bidMaxBox = Instance.new("TextBox")
bidMaxBox.Size = UDim2.new(0, 92, 0, 28)
bidMaxBox.Position = UDim2.new(0, 162, 0, 24)
bidMaxBox.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
bidMaxBox.Text = "300000"
bidMaxBox.PlaceholderText = "max gems"
bidMaxBox.TextColor3 = Color3.fromRGB(255, 255, 255)
bidMaxBox.TextSize = 12
bidMaxBox.Font = Enum.Font.Gotham
bidMaxBox.ClearTextOnFocus = false
bidMaxBox.Parent = bidBar
Instance.new("UICorner", bidMaxBox).CornerRadius = UDim.new(0, 8)

local bidRaiseBtns = {}
local function makeRaiseBtn(text, pct, x)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 52, 0, 28)
    b.Position = UDim2.new(0, x, 0, 24)
    b.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
    b.Text = text
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 11
    b.Font = Enum.Font.GothamBold
    b.Parent = bidBar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.Activated:Connect(function()
        BidRaise = pct
        for p2, btn in pairs(bidRaiseBtns) do
            btn.BackgroundColor3 = (p2 == pct) and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85)
        end
        print("[MyHub v0.34] Bid raise:", pct)
    end)
    bidRaiseBtns[pct] = b
    return b
end
makeRaiseBtn("+10%", 0.10, 262)
makeRaiseBtn("+20%", 0.20, 320)
makeRaiseBtn("+30%", 0.30, 378)
bidRaiseBtns[0.10].BackgroundColor3 = Color3.fromRGB(22, 163, 74)

local bidNameBox = Instance.new("TextBox")
bidNameBox.Size = UDim2.new(0, 186, 0, 28)
bidNameBox.Position = UDim2.new(0, 438, 0, 24)
bidNameBox.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
bidNameBox.Text = ""
bidNameBox.PlaceholderText = "nama gear"
bidNameBox.TextColor3 = Color3.fromRGB(255, 255, 255)
bidNameBox.TextSize = 11
bidNameBox.Font = Enum.Font.Gotham
bidNameBox.ClearTextOnFocus = false
bidNameBox.Parent = bidBar
Instance.new("UICorner", bidNameBox).CornerRadius = UDim.new(0, 8)

local bidStatusLabel = Instance.new("TextLabel")
bidStatusLabel.Size = UDim2.new(0, 612, 0, 14)
bidStatusLabel.Position = UDim2.new(0, 12, 0, 56)
bidStatusLabel.BackgroundTransparency = 1
bidStatusLabel.Text = BidRemote and "Auto Bid siap - ON untuk mulai scan." or "SPY DULU: kirim log lelang (buka Rumah Lelang > refresh > bid +10%)."
bidStatusLabel.TextColor3 = Color3.fromRGB(251, 191, 36)
bidStatusLabel.TextSize = 10
bidStatusLabel.Font = Enum.Font.Gotham
bidStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
bidStatusLabel.Parent = bidBar

-- Tabel lelang (v0.32): format browse ASLI ketahuan dari screenshot
-- user 8 Des 22:49: {ok=true, total=683, now=<epoch>, list={
-- {id="1998986608-cde...", cur=2065, next=2272, e=<epoch akhir>,
--  n="Jojo", sp=1, nb=34, g={t="eq_gl_katana", r=0, s={...}}}}}
-- cur = harga tertinggi sekarang, next = bid berikutnya dari server,
-- e = waktu berakhir (epoch detik), n = nama penawar tertinggi,
-- g.t = id gear, g.r = rarity. Tabel: nama item, harga tertinggi,
-- sisa waktu, tombol AUTO BID per item (target). Toggle AUTO BID
-- LELANG di bar atas tetap = bid SEMUA item < 100k di page 1.
local BidToken = 0
local BidLastById = {} -- [listingId] = jumlah bid terakhir kita
local BidTargets = {} -- [listingId] = true (auto bid per item dari tabel)
local BidTargetMiss = {} -- [listingId] = berapa scan tidak kelihatan
local BidScanRunning = false
local BidMine = {} -- [listingId] = {name, amount, topBid, endsIn, state, gone} buat tabel SEDANG DI-BID
local BidLastBidClock = 0 -- pacing bid (server balas "Wait a moment" kalau terlalu cepat)
local ensureBidScan -- forward declaration (dipakai tombol baris tabel)

local function fmtNum(n)
    local str = tostring(math.floor(n))
    local out = ""
    while #str > 3 do
        out = "." .. string.sub(str, -3) .. out
        str = string.sub(str, 1, -4)
    end
    return str .. out
end

local function gearName(it)
    local t = string.gsub(it.gearId or "?", "^eq_", "")
    t = string.gsub(t, "_", " ")
    local name = string.upper(t)
    if it.rarity and it.rarity > 0 then
        name = name .. " " .. string.rep("★", math.min(it.rarity, 6))
    end
    return name
end

local function parseAuctionList(res)
    if type(res) ~= "table" or type(res.list) ~= "table" then return nil end
    local now = tonumber(res.now) or os.time()
    local out = {}
    for _, e in ipairs(res.list) do
        if type(e) == "table" and e.id ~= nil then
            local g = type(e.g) == "table" and e.g or {}
            table.insert(out, {
                id = tostring(e.id),
                gearId = type(g.t) == "string" and g.t or "?",
                rarity = tonumber(g.r) or 0,
                topBid = tonumber(e.cur) or 0,
                nextBid = tonumber(e.next),
                endsIn = tonumber(e.e) and (tonumber(e.e) - now) or nil,
                topBidder = type(e.n) == "string" and e.n or nil,
            })
        end
    end
    return out
end

local function amountFrom(cur, nextBid)
    local amount
    if BidRaise <= 0.10 and nextBid then
        amount = nextBid
    else
        amount = math.ceil(cur * (1 + BidRaise))
    end
    if amount > BidMaxPrice and nextBid and nextBid <= BidMaxPrice then
        amount = nextBid
    end
    if amount <= cur then
        amount = nextBid or (cur + 1)
    end
    return amount
end

-- Return "look" belum diketahui bentuknya: cari cur/next di level atas
-- atau satu level di dalam (item/listing/data/auction).
local function parseLook(res)
    if type(res) ~= "table" then return nil end
    local function grab(t)
        if type(t) == "table" and (t.cur ~= nil or t.next ~= nil) then
            return {
                topBid = tonumber(t.cur),
                nextBid = tonumber(t.next),
                topBidder = type(t.n) == "string" and t.n or nil,
            }
        end
        return nil
    end
    local r = grab(res)
    if r then return r end
    for _, k in ipairs({"item", "listing", "data", "auction"}) do
        r = grab(res[k])
        if r then return r end
    end
    if type(res.list) == "table" then return grab(res.list[1]) end
    return nil
end

-- Bid satu item: tunggu cooldown, "look" buat cur segar, langsung bid.
-- Server menolak kalau cur berubah ("The top bid changed") -> look lagi
-- dan coba lagi, maks 3x. Return: "ok"/"wait"/"fail"/"mine"/"cap", amount.
local function tryBid(it)
    for attempt = 1, 3 do
        local gap = 1.2 - (os.clock() - BidLastBidClock)
        if gap > 0 then task.wait(gap) end
        local cur, nextBid, topBidder = it.topBid, it.nextBid, it.topBidder
        local okL, resL = pcall(function()
            return BidRemote:InvokeServer("look", it.id)
        end)
        if okL then
            local fresh = parseLook(resL)
            if fresh then
                if fresh.topBid then cur = fresh.topBid end
                if fresh.nextBid then nextBid = fresh.nextBid end
                if fresh.topBidder then topBidder = fresh.topBidder end
            else
                print("[MyHub v0.34] Look return belum dikenal:", fullRes(resL))
            end
        end
        if topBidder == LocalPlayer.Name then return "mine" end
        if cur >= BidMaxPrice then return "cap" end
        local amount = amountFrom(cur, nextBid)
        if amount > BidMaxPrice or amount <= cur then return "cap" end
        local okB, resB = pcall(function()
            return BidRemote:InvokeServer("bid", it.id, amount)
        end)
        BidLastBidClock = os.clock()
        print("[MyHub v0.34] Bid", amount, "ke", gearName(it), "(cur", cur, ") ->", fullRes(resB))
        local bOk, bMsg = true, ""
        if okB then bOk, bMsg = respInfo(resB) else bOk, bMsg = false, tostring(resB) end
        if bOk then
            BidLastById[it.id] = amount
            BidMine[it.id] = {name = gearName(it), amount = amount, topBid = amount, endsIn = it.endsIn, state = "TERTINGGI", gone = 0}
            return "ok", amount
        end
        local low = string.lower(bMsg)
        if string.find(low, "wait", 1, true) then
            bidStatusLabel.Text = "Bid GAGAL (" .. gearName(it) .. "): " .. bMsg
            return "wait"
        elseif string.find(low, "changed", 1, true) and attempt < 3 then
            -- cur berubah di tengah jalan: look lagi, coba lagi
        else
            bidStatusLabel.Text = "Bid GAGAL (" .. gearName(it) .. "): " .. bMsg
            return "fail"
        end
    end
    return "fail"
end

local function browseOnce()
    local q = bidNameBox.Text or ""
    return pcall(function()
        return BidRemote:InvokeServer("browse", {q = q, sort = "end", cat = "gear", page = 1, buy = false})
    end)
end

-- Panel tabel lelang
local bidTablePanel = Instance.new("Frame")
bidTablePanel.Size = UDim2.new(0, 636, 0, 268)
bidTablePanel.Position = UDim2.new(0, 12, 0, 96)
bidTablePanel.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
bidTablePanel.BorderSizePixel = 0
bidTablePanel.Parent = lelangPage
Instance.new("UICorner", bidTablePanel).CornerRadius = UDim.new(0, 12)

local bidTableTitle = Instance.new("TextLabel")
bidTableTitle.Size = UDim2.new(0, 400, 0, 16)
bidTableTitle.Position = UDim2.new(0, 12, 0, 10)
bidTableTitle.BackgroundTransparency = 1
bidTableTitle.Text = "LELANG PAGE 1 - berakhir paling cepat"
bidTableTitle.TextColor3 = Color3.fromRGB(148, 163, 184)
bidTableTitle.TextSize = 11
bidTableTitle.Font = Enum.Font.GothamBold
bidTableTitle.TextXAlignment = Enum.TextXAlignment.Left
bidTableTitle.Parent = bidTablePanel

local bidRefreshBtn = Instance.new("TextButton")
bidRefreshBtn.Size = UDim2.new(0, 148, 0, 28)
bidRefreshBtn.Position = UDim2.new(0, 476, 0, 6)
bidRefreshBtn.BackgroundColor3 = Color3.fromRGB(22, 163, 74)
bidRefreshBtn.Text = "REFRESH"
bidRefreshBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
bidRefreshBtn.TextSize = 12
bidRefreshBtn.Font = Enum.Font.GothamBold
bidRefreshBtn.Parent = bidTablePanel
Instance.new("UICorner", bidRefreshBtn).CornerRadius = UDim.new(0, 8)

local function makeColHeader(text, x, w, align)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0, w, 0, 16)
    l.Position = UDim2.new(0, x, 0, 42)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(148, 163, 184)
    l.TextSize = 10
    l.Font = Enum.Font.GothamBold
    l.TextXAlignment = align
    l.Parent = bidTablePanel
    return l
end
makeColHeader("Nama Item", 20, 242, Enum.TextXAlignment.Left)
makeColHeader("Harga Tertinggi", 270, 120, Enum.TextXAlignment.Right)
makeColHeader("Sisa", 398, 70, Enum.TextXAlignment.Center)
makeColHeader("Auto Bid", 476, 148, Enum.TextXAlignment.Center)

local bidRows = {}
for i = 1, 7 do
    local idx = i
    local rowFrame = Instance.new("Frame")
    rowFrame.Size = UDim2.new(0, 612, 0, 24)
    rowFrame.Position = UDim2.new(0, 12, 0, 62 + (idx - 1) * 26)
    rowFrame.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
    rowFrame.BorderSizePixel = 0
    rowFrame.Visible = false
    rowFrame.Parent = bidTablePanel
    Instance.new("UICorner", rowFrame).CornerRadius = UDim.new(0, 6)

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(0, 242, 0, 24)
    nameLabel.Position = UDim2.new(0, 8, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = "-"
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextSize = 12
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.Parent = rowFrame

    local priceLabel = Instance.new("TextLabel")
    priceLabel.Size = UDim2.new(0, 120, 0, 24)
    priceLabel.Position = UDim2.new(0, 258, 0, 0)
    priceLabel.BackgroundTransparency = 1
    priceLabel.Text = "-"
    priceLabel.TextColor3 = Color3.fromRGB(251, 191, 36)
    priceLabel.TextSize = 12
    priceLabel.Font = Enum.Font.GothamBold
    priceLabel.TextXAlignment = Enum.TextXAlignment.Right
    priceLabel.Parent = rowFrame

    local sisaLabel = Instance.new("TextLabel")
    sisaLabel.Size = UDim2.new(0, 70, 0, 24)
    sisaLabel.Position = UDim2.new(0, 386, 0, 0)
    sisaLabel.BackgroundTransparency = 1
    sisaLabel.Text = "-"
    sisaLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
    sisaLabel.TextSize = 11
    sisaLabel.Font = Enum.Font.Gotham
    sisaLabel.TextXAlignment = Enum.TextXAlignment.Center
    sisaLabel.Parent = rowFrame

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 140, 0, 21)
    btn.Position = UDim2.new(0, 464, 0, 2)
    btn.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
    btn.Text = "AUTO BID"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 11
    btn.Font = Enum.Font.GothamBold
    btn.Parent = rowFrame
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local row = {frame = rowFrame, name = nameLabel, price = priceLabel, sisa = sisaLabel, btn = btn, itemId = nil}
    bidRows[idx] = row
    btn.Activated:Connect(function()
        if not row.itemId then return end
        if BidTargets[row.itemId] then
            BidTargets[row.itemId] = nil
            BidTargetMiss[row.itemId] = nil
        else
            BidTargets[row.itemId] = true
            BidTargetMiss[row.itemId] = 0
            ensureBidScan()
        end
        local on = BidTargets[row.itemId] == true
        row.btn.Text = on and "AUTO: ON" or "AUTO BID"
        row.btn.BackgroundColor3 = on and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85)
        print("[MyHub v0.34] Target auto bid:", row.itemId, on)
    end)
end

local bidTableStatus = Instance.new("TextLabel")
bidTableStatus.Size = UDim2.new(0, 612, 0, 16)
bidTableStatus.Position = UDim2.new(0, 12, 0, 246)
bidTableStatus.BackgroundTransparency = 1
bidTableStatus.Text = "Memuat lelang page 1..."
bidTableStatus.TextColor3 = Color3.fromRGB(148, 163, 184)
bidTableStatus.TextSize = 10
bidTableStatus.Font = Enum.Font.Gotham
bidTableStatus.TextXAlignment = Enum.TextXAlignment.Left
bidTableStatus.Parent = bidTablePanel

-- Panel SEDANG DI-BID: item yang lagi kita bid (tertinggi / ke-outbid)
local bidMinePanel = Instance.new("Frame")
bidMinePanel.Size = UDim2.new(0, 636, 0, 110)
bidMinePanel.Position = UDim2.new(0, 12, 0, 372)
bidMinePanel.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
bidMinePanel.BorderSizePixel = 0
bidMinePanel.Parent = lelangPage
Instance.new("UICorner", bidMinePanel).CornerRadius = UDim.new(0, 12)

local bidMineTitle = Instance.new("TextLabel")
bidMineTitle.Size = UDim2.new(0, 400, 0, 16)
bidMineTitle.Position = UDim2.new(0, 12, 0, 8)
bidMineTitle.BackgroundTransparency = 1
bidMineTitle.Text = "SEDANG DI-BID"
bidMineTitle.TextColor3 = Color3.fromRGB(148, 163, 184)
bidMineTitle.TextSize = 11
bidMineTitle.Font = Enum.Font.GothamBold
bidMineTitle.TextXAlignment = Enum.TextXAlignment.Left
bidMineTitle.Parent = bidMinePanel

local bidMineRows = {}
for i = 1, 4 do
    local rowFrame = Instance.new("Frame")
    rowFrame.Size = UDim2.new(0, 612, 0, 19)
    rowFrame.Position = UDim2.new(0, 12, 0, 26 + (i - 1) * 21)
    rowFrame.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
    rowFrame.BorderSizePixel = 0
    rowFrame.Visible = false
    rowFrame.Parent = bidMinePanel
    Instance.new("UICorner", rowFrame).CornerRadius = UDim.new(0, 6)

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(0, 280, 0, 19)
    nameLabel.Position = UDim2.new(0, 8, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = "-"
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextSize = 11
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.Parent = rowFrame

    local priceLabel = Instance.new("TextLabel")
    priceLabel.Size = UDim2.new(0, 110, 0, 19)
    priceLabel.Position = UDim2.new(0, 296, 0, 0)
    priceLabel.BackgroundTransparency = 1
    priceLabel.Text = "-"
    priceLabel.TextColor3 = Color3.fromRGB(251, 191, 36)
    priceLabel.TextSize = 11
    priceLabel.Font = Enum.Font.GothamBold
    priceLabel.TextXAlignment = Enum.TextXAlignment.Right
    priceLabel.Parent = rowFrame

    local stateLabel = Instance.new("TextLabel")
    stateLabel.Size = UDim2.new(0, 120, 0, 19)
    stateLabel.Position = UDim2.new(0, 414, 0, 0)
    stateLabel.BackgroundTransparency = 1
    stateLabel.Text = "-"
    stateLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
    stateLabel.TextSize = 11
    stateLabel.Font = Enum.Font.GothamBold
    stateLabel.TextXAlignment = Enum.TextXAlignment.Center
    stateLabel.Parent = rowFrame

    local sisaLabel = Instance.new("TextLabel")
    sisaLabel.Size = UDim2.new(0, 68, 0, 19)
    sisaLabel.Position = UDim2.new(0, 536, 0, 0)
    sisaLabel.BackgroundTransparency = 1
    sisaLabel.Text = "-"
    sisaLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
    sisaLabel.TextSize = 11
    sisaLabel.Font = Enum.Font.Gotham
    sisaLabel.TextXAlignment = Enum.TextXAlignment.Center
    sisaLabel.Parent = rowFrame

    bidMineRows[i] = {frame = rowFrame, name = nameLabel, price = priceLabel, state = stateLabel, sisa = sisaLabel}
end

local function renderMine()
    local arr = {}
    for _, m in pairs(BidMine) do table.insert(arr, m) end
    table.sort(arr, function(a, b) return (a.endsIn or 9999) < (b.endsIn or 9999) end)
    bidMineTitle.Text = "SEDANG DI-BID" .. (#arr > 0 and (" (" .. #arr .. ")") or "")
    for i = 1, 4 do
        local row = bidMineRows[i]
        local m = arr[i]
        if m then
            row.frame.Visible = true
            row.name.Text = m.name
            row.price.Text = fmtNum(m.topBid or m.amount or 0)
            row.state.Text = m.state or "-"
            row.state.TextColor3 = (m.state == "TERTINGGI") and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)
            if m.endsIn then
                if m.endsIn <= 0 then
                    row.sisa.Text = "habis"
                elseif m.endsIn < 60 then
                    row.sisa.Text = math.floor(m.endsIn) .. " dtk"
                else
                    row.sisa.Text = math.floor(m.endsIn / 60) .. " mnt"
                end
            else
                row.sisa.Text = "-"
            end
        else
            row.frame.Visible = false
        end
    end
end


local function refreshTable(list, total)
    for i = 1, 7 do
        local row = bidRows[i]
        local it = list[i]
        if it then
            row.itemId = it.id
            row.frame.Visible = true
            row.name.Text = gearName(it)
            row.price.Text = fmtNum(it.topBid)
            if it.endsIn then
                if it.endsIn <= 0 then
                    row.sisa.Text = "habis"
                elseif it.endsIn < 60 then
                    row.sisa.Text = math.floor(it.endsIn) .. " dtk"
                else
                    row.sisa.Text = math.floor(it.endsIn / 60) .. " mnt"
                end
            else
                row.sisa.Text = "-"
            end
            local on = BidTargets[it.id] == true
            row.btn.Text = on and "AUTO: ON" or "AUTO BID"
            row.btn.BackgroundColor3 = on and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85)
        else
            row.itemId = nil
            row.frame.Visible = false
        end
    end
    if total then
        bidTableStatus.Text = "Total " .. fmtNum(total) .. " lelang - page 1: " .. #list .. " item."
    end
end

local function refreshBidToggleUI()
    bidToggle.Text = BidAuto and "ON" or (BidRemote and "OFF" or "OFF - SPY")
    bidToggle.BackgroundColor3 = BidAuto and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85)
    bidToggle.TextColor3 = BidAuto and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(251, 191, 36)
end

local function bidScanLoop(myToken)
    while myToken == BidToken and (BidAuto or next(BidTargets) ~= nil or lelangPage.Visible) do
        if not BidRemote then break end
        local ok, res = browseOnce()
        if not ok then
            print("[MyHub v0.34] Browse lelang gagal:", tostring(res))
            bidStatusLabel.Text = "Browse gagal: " .. string.sub(tostring(res), 1, 60)
            bidTableStatus.Text = "Browse ERROR: " .. tostring(res)
            task.wait(5)
        else
            local sOk, sMsg = respInfo(res)
            if not sOk then
                print("[MyHub v0.34] Browse ditolak server:", sMsg)
                bidStatusLabel.Text = "Browse ditolak: " .. sMsg
                bidTableStatus.Text = "Browse DITOLAK server: " .. sMsg
                task.wait(5)
            else
                local list = parseAuctionList(res)
                if list == nil then
                    print("[MyHub v0.34] Format browse berubah:", fullRes(res))
                    bidStatusLabel.Text = "Format browse berubah - lihat status tabel."
                    bidTableStatus.Text = "Format belum dikenal: " .. string.sub(fullRes(res), 1, 300)
                    task.wait(5)
                else
                    refreshTable(list, tonumber(res.total))
                    local seen = {}
                    for _, it in ipairs(list) do seen[it.id] = true end
                    for id in pairs(BidTargets) do
                        if seen[id] then
                            BidTargetMiss[id] = 0
                        else
                            BidTargetMiss[id] = (BidTargetMiss[id] or 0) + 1
                            if BidTargetMiss[id] >= 3 then
                                BidTargets[id] = nil
                                BidTargetMiss[id] = nil
                            end
                        end
                    end
                    local candidates = {}
                    for _, it in ipairs(list) do
                        local isTarget = BidTargets[it.id] == true
                        local globalOk = BidAuto and it.rarity >= BidMinRarity and it.topBid < BidMaxPrice
                        local timeOk = it.endsIn ~= nil and it.endsIn > 0 and it.endsIn <= 60
                        if (isTarget or globalOk) and timeOk and it.topBidder ~= LocalPlayer.Name then
                            if BidLastById[it.id] ~= it.topBid then
                                table.insert(candidates, it)
                            end
                        end
                    end
                    table.sort(candidates, function(a, b)
                        local aSoon = (a.endsIn or 99) < 2
                        local bSoon = (b.endsIn or 99) < 2
                        if aSoon ~= bSoon then return bSoon end
                        return (a.endsIn or 99) < (b.endsIn or 99)
                    end)
                    local bidCount = 0
                    local lastBidText = ""
                    local bidWaitStop = false
                    local attempts = 0
                    for _, it in ipairs(candidates) do
                        if attempts >= 4 then break end
                        attempts = attempts + 1
                        local result, amount = tryBid(it)
                        if result == "ok" then
                            bidCount = bidCount + 1
                            lastBidText = gearName(it) .. " " .. fmtNum(amount)
                        elseif result == "wait" then
                            bidWaitStop = true
                            break
                        end
                    end
                    for id, m in pairs(BidMine) do
                        local found = nil
                        for _, it in ipairs(list) do
                            if it.id == id then found = it break end
                        end
                        if found then
                            m.topBid = found.topBid
                            m.endsIn = found.endsIn
                            m.state = (found.topBidder == LocalPlayer.Name) and "TERTINGGI" or "KE-OUTBID"
                            m.gone = 0
                        else
                            m.gone = (m.gone or 0) + 1
                            if m.gone >= 3 then BidMine[id] = nil end
                        end
                    end
                    renderMine()
                    if bidCount > 0 then
                        bidStatusLabel.Text = "Bid " .. bidCount .. " item - terakhir: " .. lastBidText
                    elseif bidWaitStop then
                        -- status GAGAL "Wait a moment" dibiarkan tampil
                    elseif BidAuto then
                        bidStatusLabel.Text = "Scan: " .. #list .. " lelang - tidak ada Mythic+ di bawah batas & sisa <= 1 mnt."
                    elseif next(BidTargets) ~= nil then
                        bidStatusLabel.Text = "Auto bid target jalan (" .. #list .. " lelang di page 1)."
                    end
                    task.wait(2)
                end
            end
        end
    end
    BidScanRunning = false
    print("[MyHub v0.34] Auto Bid scan berhenti.")
end

ensureBidScan = function()
    if BidScanRunning or not BidRemote then return end
    BidScanRunning = true
    BidToken = BidToken + 1
    local myToken = BidToken
    print("[MyHub v0.34] Auto Bid scan mulai.")
    task.spawn(function() bidScanLoop(myToken) end)
end

bidRefreshBtn.Activated:Connect(function()
    if not BidRemote then
        bidTableStatus.Text = "Remote Auction tidak ketemu."
        return
    end
    ensureBidScan()
    bidTableStatus.Text = "Browse..."
    task.spawn(function()
        local ok, res = browseOnce()
        if not ok then
            bidTableStatus.Text = "Browse ERROR: " .. tostring(res)
            return
        end
        local sOk, sMsg = respInfo(res)
        if not sOk then
            bidTableStatus.Text = "Browse DITOLAK server: " .. sMsg
            return
        end
        local list = parseAuctionList(res)
        if list then
            refreshTable(list, tonumber(res.total))
        else
            bidTableStatus.Text = "Format belum dikenal: " .. string.sub(fullRes(res), 1, 300)
        end
    end)
end)

lelangPage:GetPropertyChangedSignal("Visible"):Connect(function()
    if lelangPage.Visible then ensureBidScan() end
end)

bidMaxBox.FocusLost:Connect(function()
    local n = tonumber(bidMaxBox.Text)
    if n and n > 0 then BidMaxPrice = math.floor(n) end
    bidMaxBox.Text = tostring(BidMaxPrice)
    print("[MyHub v0.34] Batas Harga bid:", BidMaxPrice)
end)

bidToggle.Activated:Connect(function()
    if not BidRemote then
        bidStatusLabel.Text = "Remote Auction tidak ketemu."
        print("[MyHub v0.34] Auto Bid belum bisa ON: remote Auction tidak ketemu.")
        return
    end
    BidAuto = not BidAuto
    refreshBidToggleUI()
    if BidAuto then
        ensureBidScan()
    else
        bidStatusLabel.Text = "Auto Bid OFF."
    end
    print("[MyHub v0.34] Auto Bid:", BidAuto)
end)

-- Navbar AUTO FARM di ATAS (dulu panel bawah): pill toggle horizontal.
-- Bisa ON barengan (double farm: Story jalan sambil Raid jalan).
local farmNav = Instance.new("Frame")
farmNav.Size = UDim2.new(0, 636, 0, 120)
farmNav.Position = UDim2.new(0, 12, 0, 12)
farmNav.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
farmNav.BorderSizePixel = 0
farmNav.Parent = farmPage
Instance.new("UICorner", farmNav).CornerRadius = UDim.new(0, 12)

local farmTitle = Instance.new("TextLabel")
farmTitle.Size = UDim2.new(0, 300, 0, 14)
farmTitle.Position = UDim2.new(0, 12, 0, 5)
farmTitle.BackgroundTransparency = 1
farmTitle.Text = "AUTO FARM  •  INSTANT FARMING"
farmTitle.TextColor3 = Color3.fromRGB(148, 163, 184)
farmTitle.TextSize = 10
farmTitle.Font = Enum.Font.GothamBold
farmTitle.TextXAlignment = Enum.TextXAlignment.Left
farmTitle.Parent = farmNav

-- Tombol TES BARENG: uji celah 'Raid start -> back -> Story start' sekali.
local testBtn = Instance.new("TextButton")
testBtn.Size = UDim2.new(0, 184, 0, 16)
testBtn.Position = UDim2.new(0, 440, 0, 3)
testBtn.BackgroundColor3 = Color3.fromRGB(124, 58, 237)
testBtn.Text = "TES BARENG (1x)"
testBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
testBtn.TextSize = 10
testBtn.Font = Enum.Font.GothamBold
testBtn.Parent = farmNav
Instance.new("UICorner", testBtn).CornerRadius = UDim.new(0, 8)

local FarmRemotes = {
    story = remotesFolder and remotesFolder:FindFirstChild("Story") or nil,
    raid = remotesFolder and remotesFolder:FindFirstChild("Raid") or nil,
    boss = remotesFolder and remotesFolder:FindFirstChild("Rush") or nil,
    dungeon = nil,
}
local speedRemote = remotesFolder and remotesFolder:FindFirstChild("Speed") or nil
-- Jeda ulang tiap mode (detik). Story 1-1 ~45 dtk; Raid dicek tiap 30 dtk
-- tapi siklusnya diatur state machine di bawah (minimal 180 dtk/raid).
local FarmInterval = { story = 45, raid = 30, boss = 120, dungeon = 60 }
local FarmLastRun = { story = 0, raid = 0, boss = 0, dungeon = 0 }
-- GANTIAN OTOMATIS (v0.19): durasi tiap giliran (detik). Ubah di sini
-- kalau mau misal Story 3 mnt (180) dan Raid 10 mnt (600).
local RotateDur = { story = 300, raid = 300 }
local rotateCurrent = nil
local rotateUntil = 0

-- Siklus Raid (v0.22): create -> start -> raid jalan -> selesai (layar
-- hasil) -> back -> create -> start lagi. Tidak ada sinyal selesai dari
-- server, jadi hub menunggu minimal RaidMinDuration detik sejak start
-- sebelum back+ulang. Kabarin durasi raid_gun asli biar angka ini pas.
local RaidMinDuration = 180
local RaidState = "idle" -- "idle" | "running"
local RaidStartedAt = 0

-- Siklus Boss Rush (v0.24): start -> lawan -> bos mati -> continue ->
-- start lagi. Tidak ada sinyal selesai dari server, jadi hub menunggu
-- minimal BossMinDuration detik sejak start sebelum continue+ulang.
local BossMinDuration = 120
local BossState = "idle" -- "idle" | "fighting"
local BossStartedAt = 0
local FarmOn = { story = false, raid = false, boss = false, dungeon = false }
local FarmNames = { story = "Story", raid = "Raid", boss = "Boss Rush", dungeon = "Dungeon" }
-- Hasil panggilan terakhir tiap mode (OK / GAGAL + pesan singkat).
-- Ditampilkan di baris status navbar, supaya kelihatan apakah Raid
-- benar-benar jalan di belakang Story atau ditolak server.
local FarmStatus = { story = "belum jalan", raid = "belum jalan", boss = "belum jalan", dungeon = "belum jalan" }
local FarmTestResult = ""
print("[MyHub v0.34] Farm remote ketemu - Story:", FarmRemotes.story ~= nil, "Raid:", FarmRemotes.raid ~= nil, "Boss Rush:", FarmRemotes.boss ~= nil, "Speed:", speedRemote ~= nil)

local farmPills = {}
for i, mode in ipairs({"story", "raid", "boss", "dungeon"}) do
    local pill = Instance.new("TextButton")
    pill.Size = UDim2.new(0, 148, 0, 28)
    pill.Position = UDim2.new(0, 12 + (i - 1) * 156, 0, 21)
    pill.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
    pill.Text = FarmNames[mode]
    pill.TextColor3 = Color3.fromRGB(255, 255, 255)
    pill.TextSize = 11
    pill.Font = Enum.Font.GothamBold
    pill.Parent = farmNav
    Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 14)
    farmPills[mode] = pill
end

local farmStatusLabel = Instance.new("TextLabel")
farmStatusLabel.Size = UDim2.new(0, 612, 0, 36)
farmStatusLabel.Position = UDim2.new(0, 12, 0, 81)
farmStatusLabel.TextWrapped = true
farmStatusLabel.BackgroundTransparency = 1
farmStatusLabel.Text = ""
farmStatusLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
farmStatusLabel.TextSize = 10
farmStatusLabel.Font = Enum.Font.Gotham
farmStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
farmStatusLabel.Parent = farmNav


local function refreshFarmUI()
    for mode, pill in pairs(farmPills) do
        if FarmOn[mode] then
            pill.BackgroundColor3 = Color3.fromRGB(22, 163, 74)
            pill.TextColor3 = Color3.fromRGB(255, 255, 255)
            pill.Text = "● " .. FarmNames[mode]
        elseif not FarmRemotes[mode] then
            pill.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
            pill.TextColor3 = Color3.fromRGB(251, 191, 36)
            pill.Text = FarmNames[mode] .. " • SPY"
        else
            pill.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
            pill.TextColor3 = Color3.fromRGB(255, 255, 255)
            pill.Text = "○ " .. FarmNames[mode]
        end
    end
    local parts = {}
    for _, mode in ipairs({"story", "raid", "boss", "dungeon"}) do
        local st = FarmRemotes[mode] and FarmStatus[mode] or "SPY DULU"
        table.insert(parts, FarmNames[mode] .. ": " .. string.sub(tostring(st), 1, 60))
    end
    farmStatusLabel.Text = table.concat(parts, "   •   ")
    if FarmOn.story and FarmOn.raid and rotateCurrent then
        farmStatusLabel.Text = farmStatusLabel.Text .. "\nGANTIAN: " .. FarmNames[rotateCurrent] .. " • sisa " .. math.max(0, math.floor(rotateUntil - os.clock())) .. " dtk"
    end
    if FarmTestResult ~= "" then
        farmStatusLabel.Text = farmStatusLabel.Text .. "\n" .. FarmTestResult
    end
end

-- Urutan panggilan dari log spy user (7 Des 16:39):
-- Story: Story:InvokeServer("start", 1, 1) lalu Speed:InvokeServer("wr", "ch1_1")
-- Raid: Raid:InvokeServer("create", 1, "raid_gun") lalu Raid:InvokeServer("start")
local function runFarmMode(mode)
    if mode == "story" then
        local r = FarmRemotes.story
        if r then
            local ok1, res1 = pcall(function() return r:InvokeServer("start", 1, 1) end)
            print("[MyHub v0.34] Story start ->", fullRes(res1))
            local sOk, sMsg = true, ""
            if ok1 then sOk, sMsg = respInfo(res1) else sOk, sMsg = false, tostring(res1) end
            FarmStatus.story = sOk and "OK" or ("GAGAL: " .. sMsg)
            if speedRemote then pcall(function() speedRemote:InvokeServer("wr", "ch1_1") end) end
        end
        print("[MyHub v0.34] Auto Story:", FarmStatus.story)
    elseif mode == "raid" then
        local r = FarmRemotes.raid
        if r then
            local now = os.clock()
            if RaidState == "running" and (now - RaidStartedAt) < RaidMinDuration then
                -- Raid masih jalan: jangan diapa-apain (back di sini bisa
                -- memotong raid yang belum selesai).
                FarmStatus.raid = "jalan " .. math.floor(now - RaidStartedAt) .. " dtk"
                print("[MyHub v0.34] Raid masih jalan (" .. math.floor(now - RaidStartedAt) .. " dtk), tunggu.")
            else
                if RaidState == "running" then
                    -- Raid diduga selesai (layar hasil): kembali dulu.
                    pcall(function() r:InvokeServer("back") end)
                    print("[MyHub v0.34] Raid selesai, back dulu.")
                    task.wait(1)
                end
                local ok1, res1 = pcall(function() return r:InvokeServer("create", 1, "raid_gun") end)
                print("[MyHub v0.34] Raid create ->", fullRes(res1))
                task.wait(1)
                local ok2, res2 = pcall(function() return r:InvokeServer("start") end)
                print("[MyHub v0.34] Raid start ->", fullRes(res2))
                local cOk, cMsg = true, ""
                if ok1 then cOk, cMsg = respInfo(res1) else cOk, cMsg = false, tostring(res1) end
                local sOk, sMsg = true, ""
                if ok2 then sOk, sMsg = respInfo(res2) else sOk, sMsg = false, tostring(res2) end
                if not cOk then
                    FarmStatus.raid = "GAGAL buat: " .. cMsg
                    RaidState = "idle"
                elseif not sOk then
                    FarmStatus.raid = "GAGAL mulai: " .. sMsg
                    RaidState = "idle"
                else
                    FarmStatus.raid = "OK"
                    RaidState = "running"
                    RaidStartedAt = os.clock()
                end
            end
        end
        print("[MyHub v0.34] Auto Raid:", FarmStatus.raid)
    elseif mode == "boss" then
        local r = FarmRemotes.boss
        if r then
            local now = os.clock()
            if BossState == "fighting" and (now - BossStartedAt) < BossMinDuration then
                -- Bos masih dilawan: jangan diapa-apain (continue di sini
                -- bisa melewatkan bos yang belum mati).
                FarmStatus.boss = "lawan bijuu " .. math.floor(now - BossStartedAt) .. " dtk"
                print("[MyHub v0.34] Boss Rush masih jalan (" .. math.floor(now - BossStartedAt) .. " dtk), tunggu.")
            else
                if BossState == "fighting" then
                    -- Bos diduga mati (layar menang): lanjut ke bos berikut.
                    local okC, resC = pcall(function() return r:InvokeServer("continue") end)
                    print("[MyHub v0.34] Boss Rush continue ->", fullRes(resC))
                    task.wait(1)
                end
                local ok1, res1 = pcall(function() return r:InvokeServer("start", "bijuu") end)
                print("[MyHub v0.34] Boss Rush start (bijuu) ->", fullRes(res1))
                local sOk, sMsg = true, ""
                if ok1 then sOk, sMsg = respInfo(res1) else sOk, sMsg = false, tostring(res1) end
                if sOk then
                    FarmStatus.boss = "OK"
                    BossState = "fighting"
                    BossStartedAt = os.clock()
                else
                    FarmStatus.boss = "GAGAL: " .. sMsg
                    BossState = "idle"
                end
            end
        end
        print("[MyHub v0.34] Auto Boss Rush:", FarmStatus.boss)
    end
    refreshFarmUI()
end

-- Dipanggil saat toggle dimatikan: keluar dari stage/raid dengan bersih.
local function stopFarmMode(mode)
    if mode == "story" and FarmRemotes.story then
        pcall(function() FarmRemotes.story:InvokeServer("leave") end)
        print("[MyHub v0.34] Auto Story: leave.")
    elseif mode == "raid" and FarmRemotes.raid then
        pcall(function() FarmRemotes.raid:InvokeServer("leave") end)
        pcall(function() FarmRemotes.raid:InvokeServer("back") end)
        RaidState = "idle"
        print("[MyHub v0.34] Auto Raid: leave + back.")
    elseif mode == "boss" then
        BossState = "idle"
        print("[MyHub v0.34] Auto Boss Rush: dimatikan (tidak ada aksi keluar Rush yang di-spy).")
    end
end

local function setFarm(mode, v)
    if v and not FarmRemotes[mode] then
        print("[MyHub v0.34] Auto " .. FarmNames[mode] .. ": remote belum di-spy. Kirim log SimpleSpy dulu, nanti aku aktifin.")
        refreshFarmUI()
        return
    end
    local wasOn = FarmOn[mode]
    FarmOn[mode] = v
    print("[MyHub v0.34] Auto " .. FarmNames[mode] .. ":", v)
    if mode == "raid" then RaidState = "idle" end
    if mode == "boss" then BossState = "idle" end
    if v then
        if FarmOn.story and FarmOn.raid then
            rotateCurrent = nil -- rotasi dimulai ulang dari Story oleh loop
        else
            FarmLastRun[mode] = os.clock()
            task.spawn(runFarmMode, mode)
        end
    elseif wasOn then
        rotateCurrent = nil
        task.spawn(stopFarmMode, mode)
    end
    refreshFarmUI()
end

for mode, pill in pairs(farmPills) do
    pill.Activated:Connect(function() setFarm(mode, not FarmOn[mode]) end)
end

local testRunning = false
testBtn.Activated:Connect(function()
    if testRunning then return end
    testRunning = true
    -- Matiin dulu toggle farm biar loop gantian tidak mengganggu tes.
    if FarmOn.story then setFarm("story", false) end
    if FarmOn.raid then setFarm("raid", false) end
    task.wait(1)
    task.spawn(function()
        local raidTxt, storyTxt = "?", "?"
        if FarmRemotes.raid then
            local ok1, res1 = pcall(function() return FarmRemotes.raid:InvokeServer("create", 1, "raid_gun") end)
            print("[MyHub v0.34] TES Raid buat ->", fullRes(res1))
            task.wait(1)
            local ok2, res2 = pcall(function() return FarmRemotes.raid:InvokeServer("start") end)
            print("[MyHub v0.34] TES Raid mulai ->", fullRes(res2))
            local sOk, sMsg = true, ""
            if ok2 then sOk, sMsg = respInfo(res2) else sOk, sMsg = false, tostring(res2) end
            raidTxt = sOk and "OK" or ("GAGAL: " .. sMsg)
            task.wait(3)
            local ok3, res3 = pcall(function() return FarmRemotes.raid:InvokeServer("back") end)
            print("[MyHub v0.34] TES Raid back ->", fullRes(res3))
            task.wait(1)
        end
        if FarmRemotes.story then
            local ok4, res4 = pcall(function() return FarmRemotes.story:InvokeServer("start", 1, 1) end)
            print("[MyHub v0.34] TES Story mulai ->", fullRes(res4))
            local sOk, sMsg = true, ""
            if ok4 then sOk, sMsg = respInfo(res4) else sOk, sMsg = false, tostring(res4) end
            storyTxt = sOk and "OK" or ("GAGAL: " .. sMsg)
            if speedRemote then pcall(function() speedRemote:InvokeServer("wr", "ch1_1") end) end
        end
        FarmTestResult = "TES BARENG: Story " .. storyTxt .. " • Raid " .. raidTxt
        refreshFarmUI()
        print("[MyHub v0.34] TES BARENG:", FarmTestResult)
        testRunning = false
    end)
end)

-- Baris BATTLE di navbar: Auto (OTOMATIS) + Speed 1x/2x/3x + Hold.
-- Dari log spy user (7 Des 17:15): Setting:FireServer("auto", bool),
-- Setting:FireServer("speed", 1/2), Setting:FireServer("hold", true).
-- Speed 3x = gamepass 3X KECEPATAN - dicoba saja, server yang menentukan.
local settingRemote = remotesFolder and remotesFolder:FindFirstChild("Setting") or nil
local BattleAuto = false
local BattleSpeed = 1
local BattleHold = false
local BattleRaidAuto = false
print("[MyHub v0.34] Setting remote ketemu:", settingRemote ~= nil)

local battlePills = {}
for i, id in ipairs({"auto", "s1", "s2", "s3", "hold", "raidauto"}) do
    local label = ({ auto = "AUTO", s1 = "1x", s2 = "2x", s3 = "3x", hold = "HOLD", raidauto = "RAID AUTO" })[id]
    local pill = Instance.new("TextButton")
    pill.Size = UDim2.new(0, 100, 0, 24)
    pill.Position = UDim2.new(0, 12 + (i - 1) * 105, 0, 53)
    pill.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
    pill.Text = label
    pill.TextColor3 = Color3.fromRGB(255, 255, 255)
    pill.TextSize = 11
    pill.Font = Enum.Font.GothamBold
    pill.Parent = farmNav
    Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 12)
    battlePills[id] = pill
end

local function refreshBattleUI()
    battlePills.auto.BackgroundColor3 = BattleAuto and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85)
    battlePills.auto.Text = BattleAuto and "● AUTO" or "○ AUTO"
    battlePills.hold.BackgroundColor3 = BattleHold and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85)
    battlePills.hold.Text = BattleHold and "● HOLD" or "○ HOLD"
    battlePills.raidauto.BackgroundColor3 = BattleRaidAuto and Color3.fromRGB(22, 163, 74) or Color3.fromRGB(51, 65, 85)
    battlePills.raidauto.Text = BattleRaidAuto and "● RAID AUTO" or "○ RAID AUTO"
    for n = 1, 3 do
        local pill = battlePills["s" .. n]
        if BattleSpeed == n then
            pill.BackgroundColor3 = Color3.fromRGB(245, 158, 11)
            pill.TextColor3 = Color3.fromRGB(0, 0, 0)
        else
            pill.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
            pill.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
end

local function setBattleAuto(v)
    BattleAuto = v
    if settingRemote then pcall(function() settingRemote:FireServer("auto", v) end) end
    print("[MyHub v0.34] Auto Battle:", v)
    refreshBattleUI()
end
local function setBattleSpeed(n)
    BattleSpeed = n
    if settingRemote then pcall(function() settingRemote:FireServer("speed", n) end) end
    print("[MyHub v0.34] Speed:", n .. "x")
    refreshBattleUI()
end
local function setBattleHold(v)
    BattleHold = v
    if settingRemote then pcall(function() settingRemote:FireServer("hold", v) end) end
    print("[MyHub v0.34] Hold:", v)
    refreshBattleUI()
end
local function setBattleRaidAuto(v)
    BattleRaidAuto = v
    if settingRemote then pcall(function() settingRemote:FireServer("raidAuto", v) end) end
    print("[MyHub v0.34] Raid Auto (game):", v)
    refreshBattleUI()
end

battlePills.auto.Activated:Connect(function() setBattleAuto(not BattleAuto) end)
battlePills.s1.Activated:Connect(function() setBattleSpeed(1) end)
battlePills.s2.Activated:Connect(function() setBattleSpeed(2) end)
battlePills.s3.Activated:Connect(function() setBattleSpeed(3) end)
battlePills.hold.Activated:Connect(function() setBattleHold(not BattleHold) end)
battlePills.raidauto.Activated:Connect(function() setBattleRaidAuto(not BattleRaidAuto) end)

local function bannerName()
    if BannerMode == "limited" then return "LIMITED (Clover)"
    elseif BannerMode == "standard" then
        if FeaturedAuto then return "STANDAR (AUTO)" else return "STANDAR (" .. FeaturedId .. ")" end
    else return "SEMUA" end
end

local function refreshHistory()
    statVals["Mitos"].Text = tostring(MythicCount)
    statVals["Legendaris"].Text = tostring(LegendaryCount)
    statVals["Epik"].Text = tostring(EpicCount)
    statVals["Langka"].Text = tostring(RareCount)
    local lines = {}
    if #HistoryTop == 0 then
        table.insert(lines, "Belum ada Mitos/Legendaris.")
    else
        for _, v in ipairs(HistoryTop) do table.insert(lines, v) end
    end
    table.insert(lines, "--- Epik / Langka ---")
    if #HistoryRest == 0 then
        table.insert(lines, "(belum ada)")
    else
        for _, v in ipairs(HistoryRest) do table.insert(lines, v) end
    end
    histBox.Text = table.concat(lines, "\n")
    debugLabel.Text = "Debug terakhir: " .. LastDebug
end

local function refreshUI()
    for id, b in pairs(bannerBtns) do
        if id == BannerMode then
            b.BackgroundColor3 = Color3.fromRGB(245, 158, 11)
            b.TextColor3 = Color3.fromRGB(0, 0, 0)
        else
            b.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
            b.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
    for amt, b in pairs(amountBtns) do
        if amt == RollAmount then
            b.BackgroundColor3 = Color3.fromRGB(245, 158, 11)
            b.TextColor3 = Color3.fromRGB(0, 0, 0)
        else
            b.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
            b.TextColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
    if AutoRoll then
        toggleBtn.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
        knob.Position = UDim2.new(0, 32, 0, 2)
        stateLabel.Text = "Status: ON  •  " .. bannerName() .. "  •  x" .. tostring(RollAmount)
    else
        toggleBtn.BackgroundColor3 = Color3.fromRGB(71, 85, 105)
        knob.Position = UDim2.new(0, 2, 0, 2)
        stateLabel.Text = "Status: OFF  •  " .. bannerName() .. "  •  x" .. tostring(RollAmount)
    end
    if RollRemote then
        statusLabel.Text = "● Roll: ketemu • " .. tostring(RollCount) .. "x"
        statusLabel.BackgroundColor3 = Color3.fromRGB(20, 83, 45)
    else
        statusLabel.Text = "● Roll: TIDAK KETEMU"
        statusLabel.BackgroundColor3 = Color3.fromRGB(127, 29, 29)
    end
    onceBtn.Text = "Roll Sekali (" .. bannerName() .. " x" .. tostring(RollAmount) .. ")"
    refreshHistory()
end

local toggleLock = false
local function setAuto(v)
    if toggleLock then return end
    toggleLock = true
    AutoRoll = v
    print("[MyHub v0.34] Auto Roll:", AutoRoll, bannerName(), "x" .. tostring(RollAmount))
    refreshUI()
    task.delay(0.3, function() toggleLock = false end)
end

toggleBtn.Activated:Connect(function() setAuto(not AutoRoll) end)

for id, b in pairs(bannerBtns) do
    b.Activated:Connect(function()
        BannerMode = id
        if id == "standard" then FeaturedAuto = false end
        refreshUI()
    end)
end

for amt, b in pairs(amountBtns) do
    b.Activated:Connect(function()
        RollAmount = amt
        refreshUI()
    end)
end

featBox.FocusLost:Connect(function()
    local t = tostring(featBox.Text or ""):lower():gsub("%s+", "")
    if t ~= "" and t ~= "auto" then
        FeaturedId = t
        FeaturedAuto = false
        featBox.Text = t
        refreshUI()
    end
end)

updateBtn.Activated:Connect(function()
    BannerMode = "standard"
    FeaturedAuto = true
    FeaturedId = ""
    featBox.Text = "AUTO"
    scanFeatured()
    print("[MyHub v0.34] Update Banner: STANDAR AUTO.")
    refreshUI()
end)

onceBtn.Activated:Connect(function()
    task.spawn(function()
        local ok = doRoll()
        print("[MyHub v0.34] Roll sekali", bannerName(), "x" .. tostring(RollAmount), "ok:", ok)
        refreshUI()
    end)
end)

clearBtn.Activated:Connect(function()
    table.clear(HistoryTop)
    table.clear(HistoryRest)
    MythicCount = 0
    LegendaryCount = 0
    EpicCount = 0
    RareCount = 0
    _G.MyHubMythicCountV14 = 0
    _G.MyHubLegendCountV14 = 0
    _G.MyHubEpicCountV14 = 0
    _G.MyHubRareCountV14 = 0
    print("[MyHub v0.34] Riwayat gacha dihapus.")
    refreshUI()
end)

local floatMoved = false
local bodyMinimized = false
local savedFramePos = nil
local function setMinimized(v)
    bodyMinimized = v
    sidebar.Visible = not v
    if v then
        for _, pg in pairs(pages) do pg.Visible = false end
        frame.Size = UDim2.new(0, 820, 0, 46)
        frame.Position = UDim2.new(frame.Position.X.Scale, frame.Position.X.Offset, frame.Position.Y.Scale, frame.Position.Y.Offset - 263)
        minBtn.Text = "+"
    else
        frame.Size = UDim2.new(0, 820, 0, 572)
        frame.Position = UDim2.new(frame.Position.X.Scale, frame.Position.X.Offset, frame.Position.Y.Scale, frame.Position.Y.Offset + 263)
        showPage(currentTab)
        minBtn.Text = "-"
    end
end

closeBtn.Activated:Connect(function() frame.Visible = false end)
minBtn.Activated:Connect(function() setMinimized(not bodyMinimized) end)
floatBtn.Activated:Connect(function()
    if floatMoved then floatMoved = false return end
    frame.Visible = not frame.Visible
end)

-- Drag dari header bar (dan navbar farm). Tombol HUB juga bisa digeser.
local dragging = false
local dragStart, startPos
local floatDragging = false
local floatDragStart, floatStartPos
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)
header.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
sidebar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)
sidebar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X / HubScale, startPos.Y.Scale, startPos.Y.Offset + delta.Y / HubScale)
    end
    if floatDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - floatDragStart
        if math.abs(delta.X) + math.abs(delta.Y) > 8 then floatMoved = true end
        floatBtn.Position = UDim2.new(floatStartPos.X.Scale, floatStartPos.X.Offset + delta.X, floatStartPos.Y.Scale, floatStartPos.Y.Offset + delta.Y)
    end
end)

-- Geser dari navbar farm juga (selain bar atas)
farmNav.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)
farmNav.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- Tombol HUB bisa digeser (tap biasa = buka/tutup hub)
floatBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        floatDragging = true
        floatDragStart = input.Position
        floatStartPos = floatBtn.Position
    end
end)
floatBtn.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        floatDragging = false
    end
end)

task.spawn(function()
    while task.wait(2) do
        if MySession ~= _G.MyHubSession then break end
        if AutoRoll and not isRolling then
            task.spawn(function()
                doRoll()
                refreshUI()
            end)
        end
    end
end)

task.spawn(function()
    while task.wait(2) do
        if MySession ~= _G.MyHubSession then break end
        if CrestAuto then doCrestRoll() end
    end
end)

task.spawn(function()
    while task.wait(3) do
        if MySession ~= _G.MyHubSession then break end
        local now = os.clock()
        local bothOn = FarmOn.story and FarmOn.raid and FarmRemotes.story and FarmRemotes.raid
        if bothOn then
            -- GANTIAN: server cuma izinin 1 mode aktif, jadi Story dan Raid
            -- jalan bergantian (masing-masing RotateDur detik).
            if rotateCurrent == nil or now >= rotateUntil then
                local prev = rotateCurrent
                rotateCurrent = (prev == "story") and "raid" or "story"
                if prev then task.spawn(stopFarmMode, prev) end
                rotateUntil = now + RotateDur[rotateCurrent]
                -- mulai giliran baru ~5 dtk lagi (kasih waktu leave/back sampai)
                FarmLastRun[rotateCurrent] = now - FarmInterval[rotateCurrent] + 5
                print("[MyHub v0.34] Gantian: sekarang " .. FarmNames[rotateCurrent] .. " selama " .. RotateDur[rotateCurrent] .. " dtk.")
            end
            local m = rotateCurrent
            if FarmRemotes[m] and (now - (FarmLastRun[m] or 0) >= FarmInterval[m]) then
                FarmLastRun[m] = now
                task.spawn(runFarmMode, m)
            end
        else
            rotateCurrent = nil
            for mode, on in pairs(FarmOn) do
                if on and FarmRemotes[mode] and (now - (FarmLastRun[mode] or 0) >= FarmInterval[mode]) then
                    FarmLastRun[mode] = now
                    task.spawn(runFarmMode, mode)
                end
            end
        end
        refreshFarmUI()
    end
end)

print("[MyHub v0.34] UI muncul. Dashboard landscape, Mitos/Legendaris di-pin di atas.")
refreshUI()
refreshFarmUI()
refreshBattleUI()
