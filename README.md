# Anime Pixel Legends - My Hub (No Key)

Script Lua buat sendiri untuk Anime Pixel Legends (Roblox), no key, UI native tanpa Rayfield.

## Fitur v0.4
- Auto Roll - Banner Clover (`cloverrivals`, 1x, normal, 1 detik)
- UI native (tombol HUB merah, bisa di-drag)
- Tanpa `loadstring` ke server key / UI library luar

## Cara pakai di Delta
Copy-paste isi `anime-pixel-legends-myhub.lua` ke executor, Execute.

Atau pakai loader (ganti aldirefaldi/animepixel sesuai repo ini):
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/aldirefaldi/animepixel/main/anime-pixel-legends-myhub.lua"))()
```

## Catatan
- Test di akun alt dulu.
- Remote Roll dari hasil spy: `ReplicatedStorage.Remotes.Roll`, `InvokeServer(1, "cloverrivals", nil, nil, "normal")`
- Fitur lain (Story, Dungeon, Raid, Boss Rush, Claim Daily, Hatch) masih placeholder, diisi setelah spy.
