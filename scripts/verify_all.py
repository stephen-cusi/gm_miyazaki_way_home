import os
import re
import struct
import wave

ROOT = r"C:\Users\chihaya\.gemini\antigravity\scratch\gm_miyazaki_way_home"
ADDON = r"D:\Program Files (x86)\Steam\steamapps\common\GarrysMod\garrysmod\addons\gm_miyazaki_way_home"
PACK_LIST = os.path.join(ROOT, "pack_list.txt")

LUA_MODULES = [
    "lua/autorun/gm_miyazaki_way_home.lua",
    "lua/miyazaki_home/sh_config.lua",
    "lua/miyazaki_home/sh_lyrics.lua",
    "lua/miyazaki_home/sv_player.lua",
    "lua/miyazaki_home/sv_traps.lua",
    "lua/miyazaki_home/cl_bgm.lua",
    "lua/miyazaki_home/cl_hud.lua",
    "lua/miyazaki_home/cl_worldfx.lua",
]

def write_pack_list(include_default_wav=True):
    entries = []
    for sub in ("materials/miyazaki_home", "sound/miyazaki_home"):
        folder = os.path.join(ADDON, sub.replace("/", os.sep))
        for fn in sorted(os.listdir(folder)):
            low = fn.lower()
            if low.startswith("custom_bgm."):
                continue
            if not include_default_wav and low == "bgm_miyazaki_365.wav":
                continue
            full = os.path.join(folder, fn)
            if os.path.isfile(full):
                entries.append(f"{sub}/{fn}")
                entries.append(full)
    with open(PACK_LIST, "w", encoding="ascii") as f:
        f.write("\n".join(entries) + "\n")
    print(f"Wrote pack_list.txt with {len(entries)//2} assets (include_default_wav={include_default_wav})")

def strip_lua(src):
    cleaned = []
    i, n = 0, len(src)
    while i < n:
        c = src[i]
        if c == '-' and i + 1 < n and src[i + 1] == '-':
            if src[i:i+4] == '--[[':
                j = src.find(']]', i + 4)
                i = n if j == -1 else j + 2
            else:
                j = src.find('\n', i + 2)
                i = n if j == -1 else j
            continue
        if c in ('"', "'"):
            q = c; i += 1
            while i < n:
                if src[i] == '\\': i += 2; continue
                if src[i] == q: i += 1; break
                i += 1
            cleaned.append('""')
            continue
        cleaned.append(c); i += 1
    return "".join(cleaned)

def check_lua_file(path):
    with open(path, "r", encoding="utf-8") as f:
        src = f.read()
    code = strip_lua(src)
    pairs = {')': '(', ']': '[', '}': '{'}
    stack = []
    for ch in code:
        if ch in '([{': stack.append(ch)
        elif ch in ')]}':
            assert stack and stack[-1] == pairs[ch], f"{os.path.basename(path)}: Unmatched {ch}"
            stack.pop()
    assert not stack, f"{os.path.basename(path)}: Unclosed delimiters: {stack}"
    tokens = re.findall(r'\b(?:function|if|elseif|else|for|while|repeat|until|end|then|do)\b', code)
    openers = sum(1 for t in tokens if t in ('function', 'if', 'for', 'while', 'repeat'))
    closers = sum(1 for t in tokens if t in ('end', 'until'))
    assert openers == closers, f"{os.path.basename(path)}: Lua block mismatch {openers} vs {closers}"
    print(f"  OK Lua: {os.path.basename(path)} (blocks={openers}/{closers}, lines={src.count(chr(10))+1})")
    return src

def verify_installed():
    bsp = os.path.join(ADDON, "maps", "gm_miyazaki_way_home.bsp")
    assert os.path.exists(bsp), "Missing installed BSP!"
    sz = os.path.getsize(bsp)
    with open(bsp, "rb") as f:
        magic = f.read(4)
        ver = struct.unpack("<I", f.read(4))[0]
    assert magic == b"VBSP" and sz > 500_000, f"Invalid BSP: {magic}, {sz}"
    print(f"BSP OK: {bsp} ({sz:,} bytes, magic=VBSP, version={ver})")

    default_wav = os.path.join(ADDON, "sound", "miyazaki_home", "bgm_miyazaki_365.wav")
    assert os.path.exists(default_wav) and os.path.getsize(default_wav) > 10_000_000, "Missing or tiny default WAV!"
    with wave.open(default_wav, "rb") as wf:
        ch, sw, sr, nf = wf.getnchannels(), wf.getsampwidth(), wf.getframerate(), wf.getnframes()
        assert ch == 2 and sw == 2 and sr == 44100, f"Unexpected WAV format: {ch}ch {sw*8}bit {sr}Hz"
        print(f"Default BGM WAV OK: bgm_miyazaki_365.wav ({nf/sr:.2f}s, {sr}Hz, {ch}ch, {os.path.getsize(default_wav):,} bytes)")

    required = [
        "addon.json", "README.txt",
        "maps/thumb/gm_miyazaki_way_home.png",
        "materials/miyazaki_home/poison_swamp_water.vmt",
        "materials/miyazaki_home/poison_swamp_water_beneath.vmt",
        "materials/miyazaki_home/tex_gothic_stone.vtf",
        "materials/miyazaki_home/tex_stained_glass.vtf",
        "materials/miyazaki_home/art_cover_painting.vtf",
        "materials/miyazaki_home/sign_miyazaki_home.vtf",
        "materials/miyazaki_home/sign_cannot_open.vtf",
        "materials/miyazaki_home/sign_poison_quote.vtf",
        "materials/miyazaki_home/sign_corner_ambush.vtf",
        "materials/miyazaki_home/sign_tree_sentinel.vtf",
        "materials/miyazaki_home/sign_blueprint_screen.vtf",
        "materials/miyazaki_home/sign_foot_shrine.vtf",
        "materials/miyazaki_home/sign_toilet_meme.vtf",
        "materials/miyazaki_home/decal_soapstone.vtf",
        "materials/miyazaki_home/fog_gate.vtf",
        "sound/miyazaki_home/bgm_miyazaki_365.wav",
        "sound/miyazaki_home/bgm_365_journey.wav",
        "sound/miyazaki_home/bgm_souls_piano.wav",
        "sound/miyazaki_home/bgm_boss_epic.wav",
        "sound/miyazaki_home/sfx_you_died.wav",
        "sound/miyazaki_home/sfx_bonfire_lit.wav",
        "sound/miyazaki_home/sfx_area_enter.wav",
        "sound/miyazaki_home/sfx_victory.wav",
        "sound/miyazaki_home/sfx_mimic_laugh.wav",
        "sound/miyazaki_home/sfx_locked_door.wav",
        "sound/miyazaki_home/sfx_arrow_whoosh.wav",
    ] + LUA_MODULES

    for r in required:
        p = os.path.join(ADDON, r.replace("/", os.sep))
        assert os.path.exists(p) and os.path.getsize(p) > 0, f"Missing or empty: {p}"
    print(f"All {len(required)} required addon files verified!")

    print("Checking modular Lua files:")
    added, used = set(), set()
    for rel in LUA_MODULES:
        src = check_lua_file(os.path.join(ADDON, rel.replace("/", os.sep)))
        added.update(re.findall(r'util\.AddNetworkString\("([^"]+)"\)', src))
        used.update(re.findall(r'net\.(?:Start|Receive)\("([^"]+)"', src))
    assert not (used - added), f"Unregistered net strings across modules: {used - added}"
    print(f"Cross-module net messages OK: {sorted(added)}")

if __name__ == "__main__":
    import sys
    if len(sys.argv) > 1 and sys.argv[1] == "packlist":
        inc = not (len(sys.argv) > 2 and sys.argv[2] == "no_default_wav")
        write_pack_list(inc)
    else:
        verify_installed()
