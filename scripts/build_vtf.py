import json
import os
import struct

ROOT = r"C:\Users\chihaya\.gemini\antigravity\scratch\gm_miyazaki_way_home"
SPEC_PATH = os.path.join(ROOT, "textures_spec_v2.json")
MAT_OUT = os.path.join(ROOT, "build_out", "materials", "miyazaki_home")
THUMB_OUT = os.path.join(ROOT, "build_out", "maps", "thumb")

os.makedirs(MAT_OUT, exist_ok=True)
os.makedirs(THUMB_OUT, exist_ok=True)

TEXTUREFLAGS_TRILINEAR = 0x00000002
TEXTUREFLAGS_CLAMPS = 0x00000004
TEXTUREFLAGS_CLAMPT = 0x00000008
TEXTUREFLAGS_ANISOTROPIC = 0x00000010
TEXTUREFLAGS_EIGHTBITALPHA = 0x00002000
IMAGE_FORMAT_RGBA8888 = 0
IMAGE_FORMAT_NONE = -1

UNLIT_SIGNS = {"sign_miyazaki_home", "sign_blueprint_screen", "sign_foot_shrine", "sign_poison_quote"}
GLOW_MATS = {"tex_stained_glass"}
CLAMP_MATS = {
    "sign_miyazaki_home", "sign_cannot_open", "sign_poison_quote",
    "sign_corner_ambush", "sign_tree_sentinel", "sign_blueprint_screen",
    "sign_foot_shrine", "sign_toilet_meme", "art_cover_painting",
    "decal_soapstone",
}

def downsample_2x(data: bytes, w: int, h: int):
    nw = max(1, w // 2)
    nh = max(1, h // 2)
    out = bytearray(nw * nh * 4)
    sx_step = 2 if w > 1 else 1
    sy_step = 2 if h > 1 else 1
    samples = sx_step * sy_step
    for y in range(nh):
        y0 = y * sy_step
        row0 = y0 * w * 4
        row1 = (y0 + (1 if sy_step == 2 else 0)) * w * 4
        dst_row = y * nw * 4
        for x in range(nw):
            x0 = x * sx_step * 4
            x1 = x0 + (4 if sx_step == 2 else 0)
            di = dst_row + x * 4
            if samples == 4:
                out[di]     = (data[row0 + x0]     + data[row0 + x1]     + data[row1 + x0]     + data[row1 + x1])     >> 2
                out[di + 1] = (data[row0 + x0 + 1] + data[row0 + x1 + 1] + data[row1 + x0 + 1] + data[row1 + x1 + 1]) >> 2
                out[di + 2] = (data[row0 + x0 + 2] + data[row0 + x1 + 2] + data[row1 + x0 + 2] + data[row1 + x1 + 2]) >> 2
                out[di + 3] = (data[row0 + x0 + 3] + data[row0 + x1 + 3] + data[row1 + x0 + 3] + data[row1 + x1 + 3]) >> 2
            else:
                out[di]     = (data[row0 + x0]     + data[row1 + x1])     >> 1
                out[di + 1] = (data[row0 + x0 + 1] + data[row1 + x1 + 1]) >> 1
                out[di + 2] = (data[row0 + x0 + 2] + data[row1 + x1 + 2]) >> 1
                out[di + 3] = (data[row0 + x0 + 3] + data[row1 + x1 + 3]) >> 1
    return bytes(out), nw, nh

def build_mipmap_chain(rgba: bytes, width: int, height: int):
    # Returns list ordered LARGEST -> SMALLEST; VTF stores SMALLEST -> LARGEST
    chain = [(rgba, width, height)]
    cur, cw, ch = rgba, width, height
    while cw > 1 or ch > 1:
        cur, cw, ch = downsample_2x(cur, cw, ch)
        chain.append((cur, cw, ch))
    return chain

def write_vtf_v72_mipmapped(rgba_bytes: bytes, width: int, height: int, has_alpha: bool, clamp: bool, out_path: str):
    expected = width * height * 4
    if len(rgba_bytes) != expected:
        raise ValueError(f"{out_path}: expected {expected} bytes, got {len(rgba_bytes)}")
    assert (width & (width - 1)) == 0 and (height & (height - 1)) == 0, f"Non-POT dims {width}x{height}"

    chain = build_mipmap_chain(rgba_bytes, width, height)
    mip_count = len(chain)
    # Compute reflectivity from largest mip
    step = max(4, (len(rgba_bytes) // 4 // 4096) * 4)
    r_sum = g_sum = b_sum = cnt = 0
    for i in range(0, len(rgba_bytes), step):
        r_sum += rgba_bytes[i]
        g_sum += rgba_bytes[i + 1]
        b_sum += rgba_bytes[i + 2]
        cnt += 1
    ref_r = (r_sum / (cnt * 255.0)) if cnt else 0.5
    ref_g = (g_sum / (cnt * 255.0)) if cnt else 0.5
    ref_b = (b_sum / (cnt * 255.0)) if cnt else 0.5

    flags = TEXTUREFLAGS_TRILINEAR | TEXTUREFLAGS_ANISOTROPIC
    if has_alpha:
        flags |= TEXTUREFLAGS_EIGHTBITALPHA
    if clamp:
        flags |= TEXTUREFLAGS_CLAMPS | TEXTUREFLAGS_CLAMPT

    header_size = 80
    header = struct.pack(
        "<4sIIIHHIHH4s3f4sfiBiBBH",
        b"VTF\x00",
        7, 2,
        header_size,
        width, height,
        flags,
        1, 0,
        b"\x00\x00\x00\x00",
        ref_r, ref_g, ref_b,
        b"\x00\x00\x00\x00",
        1.0,
        IMAGE_FORMAT_RGBA8888,
        mip_count,
        IMAGE_FORMAT_NONE,
        0, 0,
        1,
    )
    header += b"\x00" * (header_size - len(header))

    with open(out_path, "wb") as f:
        f.write(header)
        for data, _, _ in reversed(chain):  # smallest -> largest
            f.write(data)
    return mip_count

def write_vmt(name: str, out_path: str):
    if name == "decal_soapstone":
        content = '''"UnlitGeneric"
{
\t"$basetexture" "miyazaki_home/decal_soapstone"
\t"$translucent" "1"
\t"$additive" "1"
\t"$vertexcolor" "1"
\t"$vertexalpha" "1"
\t"$nocull" "1"
}
'''
    elif name == "fog_gate":
        content = '''"UnlitGeneric"
{
\t"$basetexture" "miyazaki_home/fog_gate"
\t"$translucent" "1"
\t"$nocull" "1"
\t"$color2" "[0.92 0.96 1.0]"
\t"$alpha" "0.78"
\t"Proxies"
\t{
\t\t"TextureScroll"
\t\t{
\t\t\t"texturescrollvar" "$basetexturetransform"
\t\t\t"texturescrollrate" "0.08"
\t\t\t"texturescrollangle" "82"
\t\t}
\t}
}
'''
    elif name in GLOW_MATS:
        content = f'''"UnlitGeneric"
{{
\t"$basetexture" "miyazaki_home/{name}"
\t"$surfaceprop" "glass"
\t"$nolod" "1"
}}
'''
    elif name in UNLIT_SIGNS:
        content = f'''"UnlitGeneric"
{{
\t"$basetexture" "miyazaki_home/{name}"
\t"$surfaceprop" "wood"
\t"$nolod" "1"
}}
'''
    elif name == "tex_gothic_stone":
        content = f'''"LightmappedGeneric"
{{
\t"$basetexture" "miyazaki_home/{name}"
\t"$surfaceprop" "concrete"
}}
'''
    else:
        content = f'''"LightmappedGeneric"
{{
\t"$basetexture" "miyazaki_home/{name}"
\t"$surfaceprop" "wood"
\t"$nolod" "1"
}}
'''
    with open(out_path, "w", encoding="ascii") as f:
        f.write(content)

def main():
    with open(SPEC_PATH, "r", encoding="utf-8") as f:
        spec = json.load(f)

    raw_dir = spec["output_dir"]
    png_dir = spec["png_dir"]
    for tex in spec["textures"]:
        name = tex["name"]
        if name == "thumb_map":
            src = os.path.join(png_dir, "thumb_map.png")
            dst = os.path.join(THUMB_OUT, "gm_miyazaki_way_home.png")
            with open(src, "rb") as sf, open(dst, "wb") as df:
                df.write(sf.read())
            print(f"OK thumb -> {dst}")
            continue

        raw_path = os.path.join(raw_dir, f"{name}.rgba")
        with open(raw_path, "rb") as f:
            rgba = f.read()
        vtf_path = os.path.join(MAT_OUT, f"{name}.vtf")
        vmt_path = os.path.join(MAT_OUT, f"{name}.vmt")
        mips = write_vtf_v72_mipmapped(
            rgba, int(tex["width"]), int(tex["height"]),
            bool(tex.get("alpha", False)),
            name in CLAMP_MATS,
            vtf_path,
        )
        write_vmt(name, vmt_path)
        print(f"OK VTF v7.2 mipmapped -> {name} ({tex['width']}x{tex['height']}, {mips} mips, {os.path.getsize(vtf_path):,} bytes)")

if __name__ == "__main__":
    main()
