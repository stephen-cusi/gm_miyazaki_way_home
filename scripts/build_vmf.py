import math
import os

ROOT = r"C:\Users\chihaya\.gemini\antigravity\scratch\gm_miyazaki_way_home"
VMF_PATH = os.path.join(ROOT, "gm_miyazaki_way_home.vmf")

# Verified HL2/GMod + Custom Nano Banana materials
T_SKY = "TOOLS/TOOLSSKYBOX"
T_NODRAW = "TOOLS/TOOLSNODRAW"
T_TRIGGER = "TOOLS/TOOLSTRIGGER"
T_INVIS = "TOOLS/TOOLSINVISIBLE"
T_LADDER = "TOOLS/TOOLSINVISIBLELADDER"

# Custom real Source Engine reflective/refractive Water shader!
T_POISON_WATER = "MIYAZAKI_HOME/POISON_SWAMP_WATER"
# Custom Nano Banana photorealistic seamless masonry & stained glass!
T_GOTHIC = "MIYAZAKI_HOME/TEX_GOTHIC_STONE"
T_GLASS = "MIYAZAKI_HOME/TEX_STAINED_GLASS"

T_STONE_FL = "STONE/STONEFLOOR006A"
T_STONE_FL2 = "STONE/STONEFLOOR011A"
T_MARBLE = "STONE/MARBLEFLOOR001B"
T_STONE_WL = "STONE/STONEWALL006A"
T_STONE_WL2 = "STONE/STONEWALL016A"
T_STONE_ARCH = "MIYAZAKI_HOME/TEX_GOTHIC_STONE"
T_STONE_COL = "STONE/STONECOLUMN001A"
T_BRICK_WL = "BRICK/BRICKWALL031A"
T_BRICK_WL2 = "BRICK/BRICKWALL045A"
T_BRICK_FL = "BRICK/BRICKFLOOR001A"
T_WOOD_FL = "WOOD/WOODFLOOR001A"
T_WOOD_WL = "WOOD/WOODFLOOR005A"
T_WOOD_BEAM = "WOOD/WOODBEAM001A"
T_WOOD_BURNT = "WOOD/WOODFLOOR005A"
T_WOOD_DOOR = "WOOD/WOODDOOR002A"
T_METAL_WL = "METAL/CITADEL_METALWALL072A"
T_METAL_GRATE = "METAL/METALCOMBINEGRATE001A"
T_METAL_BAR = "METAL/METALBAR001A"
T_MUD = "NATURE/MUDFLOOR001A"
T_DIRT = "NATURE/DIRTFLOOR003A"
T_ROCK = "NATURE/ROCKFLOOR002A"
T_CLIFF = "NATURE/CLIFFFACE001A"
T_GRASS = "NATURE/GRASSFLOOR002A"


class VMFBuilder:
    def __init__(self):
        self.next_id = 2
        self.world_solids = []
        self.entities = []

    def alloc(self):
        i = self.next_id
        self.next_id += 1
        return i

    def _side_str(self, pts, mat, uaxis, vaxis, lightmap=16):
        sid = self.alloc()
        p_str = " ".join(f"({p[0]:.2f} {p[1]:.2f} {p[2]:.2f})" for p in pts)
        return (
            f'\t\tside\n'
            f'\t\t{{\n'
            f'\t\t\t"id" "{sid}"\n'
            f'\t\t\t"plane" "{p_str}"\n'
            f'\t\t\t"material" "{mat}"\n'
            f'\t\t\t"uaxis" "{uaxis}"\n'
            f'\t\t\t"vaxis" "{vaxis}"\n'
            f'\t\t\t"rotation" "0"\n'
            f'\t\t\t"lightmapscale" "{lightmap}"\n'
            f'\t\t\t"smoothing_groups" "0"\n'
            f'\t\t}}'
        )

    def box_solid(self, x0, y0, z0, x1, y1, z1, tex=T_GOTHIC, faces=None, scale=0.25, lightmap=16):
        if x1 <= x0 or y1 <= y0 or z1 <= z0:
            raise ValueError(f"Invalid box dims: {(x0,y0,z0)} -> {(x1,y1,z1)}")
        faces = faces or {}
        bid = self.alloc()

        def fcfg(name, du, dv):
            spec = faces.get(name)
            if spec is None:
                return tex, du, dv
            if isinstance(spec, str):
                return spec, du, dv
            return spec

        s_top = fcfg("top", f"[1 0 0 0] {scale}", f"[0 -1 0 0] {scale}")
        s_bot = fcfg("bot", f"[1 0 0 0] {scale}", f"[0 -1 0 0] {scale}")
        s_west = fcfg("west", f"[0 1 0 0] {scale}", f"[0 0 -1 0] {scale}")
        s_east = fcfg("east", f"[0 1 0 0] {scale}", f"[0 0 -1 0] {scale}")
        s_north = fcfg("north", f"[1 0 0 0] {scale}", f"[0 0 -1 0] {scale}")
        s_south = fcfg("south", f"[1 0 0 0] {scale}", f"[0 0 -1 0] {scale}")

        sides = [
            self._side_str([(x0, y1, z1), (x1, y1, z1), (x1, y0, z1)], *s_top, lightmap),
            self._side_str([(x0, y0, z0), (x1, y0, z0), (x1, y1, z0)], *s_bot, lightmap),
            self._side_str([(x0, y1, z1), (x0, y0, z1), (x0, y0, z0)], *s_west, lightmap),
            self._side_str([(x1, y1, z0), (x1, y0, z0), (x1, y0, z1)], *s_east, lightmap),
            self._side_str([(x1, y1, z1), (x0, y1, z1), (x0, y1, z0)], *s_north, lightmap),
            self._side_str([(x1, y0, z0), (x0, y0, z0), (x0, y0, z1)], *s_south, lightmap),
        ]
        return f'\tsolid\n\t{{\n\t\t"id" "{bid}"\n' + "\n".join(sides) + '\n\t}'

    def add_box(self, x0, y0, z0, x1, y1, z1, tex=T_GOTHIC, detail=False, faces=None, scale=0.25, lightmap=16):
        s = self.box_solid(x0, y0, z0, x1, y1, z1, tex=tex, faces=faces, scale=scale, lightmap=lightmap)
        if detail:
            self.add_brush_entity("func_detail", [s], {})
        else:
            self.world_solids.append(s)

    def add_sign(self, x0, y0, z0, x1, y1, z1, face_dir, mat_name, tex_w, tex_h, back_tex=T_WOOD_BURNT):
        mat = f"MIYAZAKI_HOME/{mat_name.upper()}"
        if face_dir == "south":
            su, sv = (x1 - x0) / tex_w, (z1 - z0) / tex_h
            u, v = f"[1 0 0 {-x0 / su:.3f}] {su:.5f}", f"[0 0 -1 {z1 / sv:.3f}] {sv:.5f}"
            faces = {"south": (mat, u, v)}
        elif face_dir == "north":
            su, sv = (x1 - x0) / tex_w, (z1 - z0) / tex_h
            u, v = f"[-1 0 0 {x1 / su:.3f}] {su:.5f}", f"[0 0 -1 {z1 / sv:.3f}] {sv:.5f}"
            faces = {"north": (mat, u, v)}
        elif face_dir == "east":
            su, sv = (y1 - y0) / tex_w, (z1 - z0) / tex_h
            u, v = f"[0 1 0 {-y0 / su:.3f}] {su:.5f}", f"[0 0 -1 {z1 / sv:.3f}] {sv:.5f}"
            faces = {"east": (mat, u, v)}
        elif face_dir == "west":
            su, sv = (y1 - y0) / tex_w, (z1 - z0) / tex_h
            u, v = f"[0 -1 0 {y1 / su:.3f}] {su:.5f}", f"[0 0 -1 {z1 / sv:.3f}] {sv:.5f}"
            faces = {"west": (mat, u, v)}
        else:
            raise ValueError(face_dir)
        self.add_box(x0, y0, z0, x1, y1, z1, tex=back_tex, detail=True, faces=faces, lightmap=32)

    def add_prism(self, vertices, face_indices, tex=T_GOTHIC, detail=True, scale=0.25):
        cx = sum(v[0] for v in vertices) / len(vertices)
        cy = sum(v[1] for v in vertices) / len(vertices)
        cz = sum(v[2] for v in vertices) / len(vertices)
        sides = []
        for idxs in face_indices:
            p0, p1, p2 = vertices[idxs[0]], vertices[idxs[1]], vertices[idxs[2]]
            e1 = (p1[0] - p0[0], p1[1] - p0[1], p1[2] - p0[2])
            e2 = (p2[0] - p0[0], p2[1] - p0[1], p2[2] - p0[2])
            nx = e1[1] * e2[2] - e1[2] * e2[1]
            ny = e1[2] * e2[0] - e1[0] * e2[2]
            nz = e1[0] * e2[1] - e1[1] * e2[0]
            to_c = (cx - p0[0], cy - p0[1], cz - p0[2])
            if nx * to_c[0] + ny * to_c[1] + nz * to_c[2] < 0:
                p0, p1, p2 = p0, p2, p1
                nx, ny, nz = -nx, -ny, -nz
            ax, ay, az = abs(nx), abs(ny), abs(nz)
            if az >= ax and az >= ay:
                u, v = f"[1 0 0 0] {scale}", f"[0 -1 0 0] {scale}"
            elif ax >= ay:
                u, v = f"[0 1 0 0] {scale}", f"[0 0 -1 0] {scale}"
            else:
                u, v = f"[1 0 0 0] {scale}", f"[0 0 -1 0] {scale}"
            sides.append(self._side_str([p0, p1, p2], tex, u, v))
        bid = self.alloc()
        s = f'\tsolid\n\t{{\n\t\t"id" "{bid}"\n' + "\n".join(sides) + '\n\t}'
        if detail:
            self.add_brush_entity("func_detail", [s], {})
        else:
            self.world_solids.append(s)

    def add_ramp_y(self, x0, x1, y0, y1, z_base, z0, z1, tex=T_STONE_FL, detail=True):
        verts = [
            (x0, y0, z_base), (x1, y0, z_base), (x1, y1, z_base), (x0, y1, z_base),
            (x0, y0, z0),     (x1, y0, z0),     (x1, y1, z1),     (x0, y1, z1),
        ]
        faces = [(0,1,2,3), (4,5,6,7), (0,3,7,4), (1,2,6,5), (0,1,5,4), (2,3,7,6)]
        self.add_prism(verts, faces, tex=tex, detail=detail)

    def add_ramp_x(self, x0, x1, y0, y1, z_base, z0, z1, tex=T_STONE_FL, detail=True):
        verts = [
            (x0, y0, z_base), (x1, y0, z_base), (x1, y1, z_base), (x0, y1, z_base),
            (x0, y0, z0),     (x1, y0, z1),     (x1, y1, z1),     (x0, y1, z0),
        ]
        faces = [(0,1,2,3), (4,5,6,7), (0,3,7,4), (1,2,6,5), (0,1,5,4), (2,3,7,6)]
        self.add_prism(verts, faces, tex=tex, detail=detail)

    def add_stairs(self, x0, x1, y0, y1, z0, z1, axis="y", tex=T_STONE_FL2, step_rise=16):
        dz = z1 - z0
        n = max(1, int(round(abs(dz) / step_rise)))
        low_z = min(z0, z1) - 16
        for i in range(n):
            t0, t1 = i / n, (i + 1) / n
            step_top = z0 + (dz * (i + 1) / n) if dz > 0 else z0 + (dz * i / n)
            if axis == "y":
                self.add_box(x0, y0 + (y1 - y0) * t0, low_z, x1, y0 + (y1 - y0) * t1, step_top, tex=tex, detail=True)
            else:
                self.add_box(x0 + (x1 - x0) * t0, y0, low_z, x0 + (x1 - x0) * t1, y1, step_top, tex=tex, detail=True)

    def add_point_entity(self, classname, origin, props=None):
        eid = self.alloc()
        p = dict(props or {})
        p["origin"] = f"{origin[0]:.1f} {origin[1]:.1f} {origin[2]:.1f}"
        lines = [f'\tentity\n\t{{\n\t\t"id" "{eid}"\n\t\t"classname" "{classname}"']
        for k, v in p.items():
            lines.append(f'\t\t"{k}" "{v}"')
        lines.append('\t}')
        self.entities.append("\n".join(lines))

    def add_brush_entity(self, classname, solids, props=None):
        eid = self.alloc()
        p = dict(props or {})
        lines = [f'\tentity\n\t{{\n\t\t"id" "{eid}"\n\t\t"classname" "{classname}"']
        for k, v in p.items():
            lines.append(f'\t\t"{k}" "{v}"')
        for s in solids:
            lines.append(s)
        lines.append('\t}')
        self.entities.append("\n".join(lines))

    def add_prop(self, model, origin, angles=(0, 0, 0), solid=6, scale=None):
        p = {"model": model, "angles": f"{angles[0]} {angles[1]} {angles[2]}", "solid": str(solid), "disableshadows": "0"}
        if scale is not None:
            p["modelscale"] = str(scale)
        self.add_point_entity("prop_dynamic_override", origin, p)

    def add_static_furniture(self, model, origin, angles=(0, 0, 0)):
        self.add_point_entity("prop_physics_override", origin, {
            "model": model,
            "angles": f"{angles[0]} {angles[1]} {angles[2]}",
            "spawnflags": "8",  # motion disabled
            "disableshadows": "0",
        })

    def add_sprite(self, origin, rgb=(255, 198, 110), scale=0.6, alpha=160, mat="sprites/lamphalo1.vmt"):
        self.add_point_entity("env_sprite", origin, {
            "model": mat,
            "rendercolor": f"{rgb[0]} {rgb[1]} {rgb[2]}",
            "renderamt": str(alpha),
            "rendermode": "9",  # World Space Glow
            "scale": str(scale),
            "spawnflags": "1",
        })

    def add_light(self, origin, rgb, intensity=250, style=0, dist50=None, dist0=None):
        p = {"_light": f"{rgb[0]} {rgb[1]} {rgb[2]} {intensity}", "style": str(style)}
        if dist50 is not None: p["_fifty_percent_distance"] = str(dist50)
        if dist0 is not None: p["_zero_percent_distance"] = str(dist0)
        self.add_point_entity("light", origin, p)

    def add_bonfire(self, x, y, z, name):
        for k in range(8):
            ang = k * (math.pi / 4.0)
            px, py = x + math.cos(ang) * 28, y + math.sin(ang) * 28
            self.add_box(px - 8, py - 8, z, px + 8, py + 8, z + 10, tex=T_ROCK, detail=True)
        self.add_box(x - 18, y - 18, z, x + 18, y + 18, z + 6, tex=T_WOOD_BURNT, detail=True)
        self.add_box(x - 3, y - 3, z + 6, x + 3, y + 3, z + 64, tex=T_METAL_WL, detail=True)
        self.add_box(x - 14, y - 2, z + 44, x + 14, y + 2, z + 49, tex=T_METAL_WL, detail=True)
        self.add_point_entity("env_fire", (x, y, z + 10), {
            "targetname": f"fire_{name}", "firesize": "48", "fireattack": "1",
            "firetype": "0", "ignitionpoint": "32", "damagescale": "0", "spawnflags": "133",
        })
        self.add_light((x, y, z + 48), (255, 162, 68), intensity=360, style=1, dist50=210, dist0=600)
        self.add_sprite((x, y, z + 38), (255, 178, 72), scale=0.95, alpha=175)
        self.add_point_entity("ambient_generic", (x, y, z + 24), {
            "message": "ambient/fire/fire_small_loop1.wav", "health": "5", "radius": "480", "spawnflags": "0",
        })

    def add_ladder(self, x0, y0, z0, x1, y1, z1, prop_origin, yaw):
        self.add_brush_entity("func_ladder", [
            self.box_solid(x0, y0, z0, x1, y1, z1, tex=T_LADDER)
        ], {})
        self.add_prop("models/props_c17/metalladder001.mdl", prop_origin, angles=(0, yaw, 0), solid=0)

    def write(self, path):
        parts = [
            'versioninfo\n{\n\t"editorversion" "400"\n\t"editorbuild" "8873"\n\t"mapversion" "2"\n\t"formatversion" "100"\n\t"prefab" "0"\n}',
            'visgroups\n{\n}',
            'viewsettings\n{\n\t"bSnapToGrid" "1"\n\t"bShowGrid" "1"\n\t"nGridSpacing" "16"\n}',
            'world\n{\n\t"id" "1"\n\t"mapversion" "2"\n\t"classname" "worldspawn"\n\t"skyname" "sky_day02_09"\n\t"maxpropscreenwidth" "-1"\n\t"detailvbsp" "detail.vbsp"\n\t"detailmaterial" "detail/detailsprites"',
        ]
        parts.extend(self.world_solids)
        parts.append('}')
        parts.extend(self.entities)
        parts.append('cameras\n{\n\t"activecamera" "-1"\n}')
        parts.append('cordon\n{\n\t"mins" "(-1024 -1024 -1024)"\n\t"maxs" "(1024 1024 1024)"\n\t"active" "0"\n}')
        with open(path, "w", encoding="ascii") as f:
            f.write("\n".join(parts) + "\n")


def build_map():
    m = VMFBuilder()

    # ============================================================
    # 0. SEALED MAIN SKYBOX HULL & GLOBAL ATMOSPHERE
    # ============================================================
    XMIN, XMAX = -1408, 3584
    YMIN, YMAX = -1984, 2368
    ZMIN, ZMAX = -640, 1792
    T = 64
    m.add_box(XMIN - T, YMIN - T, ZMIN - T, XMAX + T, YMAX + T, ZMIN, tex=T_ROCK)
    m.add_box(XMIN - T, YMIN - T, ZMAX, XMAX + T, YMAX + T, ZMAX + T, tex=T_SKY)
    m.add_box(XMIN - T, YMIN - T, ZMIN, XMIN, YMAX + T, ZMAX, tex=T_SKY)
    m.add_box(XMAX, YMIN - T, ZMIN, XMAX + T, YMAX + T, ZMAX, tex=T_SKY)
    m.add_box(XMIN, YMIN - T, ZMIN, XMAX, YMIN, ZMAX, tex=T_SKY)
    m.add_box(XMIN, YMAX, ZMIN, XMAX, YMAX + T, ZMAX, tex=T_SKY)

    # Abyss kill trigger
    m.add_brush_entity("trigger_hurt", [
        m.box_solid(XMIN + 32, YMIN + 32, -576, XMAX - 32, YMAX - 32, -496, tex=T_TRIGGER)
    ], {"targetname": "trig_abyss", "damage": "9999", "damagetype": "32", "spawnflags": "1"})

    # Dramatic Souls twilight lighting + fog
    m.add_point_entity("light_environment", (0, 0, 1400), {
        "_light": "255 198 140 310",
        "_ambient": "82 96 142 145",
        "_lightscaleHDR": "1.0",
        "pitch": "-30",
        "angles": "0 220 0",
    })
    m.add_point_entity("env_fog_controller", (0, 0, 1300), {
        "targetname": "fog_main",
        "fogenable": "1",
        "fogcolor": "38 34 52",
        "fogcolor2": "52 44 64",
        "fogdir": "1 0 0",
        "fogstart": "1200",
        "fogend": "5400",
        "fogmaxdensity": "0.64",
    })
    m.add_point_entity("shadow_control", (0, 0, 1350), {
        "angles": "30 220 0", "color": "56 56 76", "distance": "120",
    })

    # ============================================================
    # 0B. FULL 3D SKYBOX (Scale 16: Distant Gothic Mountains & Cathedrals!)
    # Isolated sealed chamber at Z -1664..-1024 (zero overlap with main hull)
    # ============================================================
    SX0, SX1, SY0, SY1, SZ0, SZ1 = -512, 512, -512, 512, -1664, -1088
    ST = 32
    m.add_box(SX0 - ST, SY0 - ST, SZ0 - ST, SX1 + ST, SY1 + ST, SZ0, tex=T_ROCK)
    m.add_box(SX0 - ST, SY0 - ST, SZ1, SX1 + ST, SY1 + ST, SZ1 + ST, tex=T_SKY)
    m.add_box(SX0 - ST, SY0 - ST, SZ0, SX0, SY1 + ST, SZ1, tex=T_SKY)
    m.add_box(SX1, SY0 - ST, SZ0, SX1 + ST, SY1 + ST, SZ1, tex=T_SKY)
    m.add_box(SX0, SY0 - ST, SZ0, SX1, SY0, SZ1, tex=T_SKY)
    m.add_box(SX0, SY1, SZ0, SX1, SY1 + ST, SZ1, tex=T_SKY)

    # Dark misty sea floor inside 3D skybox (eliminates empty blue horizon!)
    m.add_box(SX0 + 8, SY0 + 8, SZ0, SX1 - 8, SY1 - 8, SZ0 + 48, tex=T_CLIFF)

    # 360° Broad Jagged Dark Gothic Mountain Ranges (natural silhouette, zero sharp cones!)
    num_peaks = 24
    for i in range(num_peaks):
        a0 = ((i - 0.85) / num_peaks) * math.tau
        a1 = (i / num_peaks) * math.tau
        a2 = ((i + 0.85) / num_peaks) * math.tau
        r_in = 275 + (i % 3) * 32
        r_out = 465
        pk_h = SZ0 + 185 + ((i * 59) % 105)
        p_a = (math.cos(a0) * r_in, math.sin(a0) * r_in, SZ0 + 48)
        p_b = (math.cos(a2) * r_in, math.sin(a2) * r_in, SZ0 + 48)
        p_c = (math.cos(a2) * r_out, math.sin(a2) * r_out, SZ0 + 48)
        p_d = (math.cos(a0) * r_out, math.sin(a0) * r_out, SZ0 + 48)
        p_top = (math.cos(a1) * (r_in + 90), math.sin(a1) * (r_in + 90), pk_h)
        m.add_prism(
            [p_a, p_b, p_c, p_d, p_top],
            [(0,1,2,3), (0,1,4), (1,2,4), (2,3,4), (3,0,4)],
            tex=T_CLIFF, detail=True,
        )

    # Distant Silhouetted Gothic Cathedrals in the 3D skybox mist
    for (cx, cy, yaw) in [(320, 220, 215), (-340, 260, -45), (340, -240, 130), (-300, -300, 45)]:
        m.add_prop("models/props_buildings/row_church_fullscale.mdl", (cx, cy, SZ0 + 60), angles=(0, yaw, 0), solid=0, scale=0.28)
    m.add_point_entity("sky_camera", (0, 0, -1408), {
        "scale": "16",
        "fogenable": "1",
        "fogcolor": "38 34 52",
        "fogcolor2": "52 44 64",
        "fogdir": "1 0 0",
        "fogstart": "1200",
        "fogend": "5400",
        "fogmaxdensity": "0.74",
    })

    # ============================================================
    # 1. ZONE 1: SPAWN COURTYARD (X -640..256, Y -384..384, Z 0)
    # ============================================================
    m.add_box(-640, -384, -384, 256, 384, 0, tex=T_CLIFF, faces={"top": T_STONE_FL})
    m.add_box(-352, -96, -2, -160, 96, 1.5, tex=T_MARBLE, detail=True)

    # Gothic courtyard perimeter walls
    m.add_box(-672, -416, 0, -640, 416, 192, tex=T_GOTHIC)
    m.add_box(-640, -416, 0, 112, -384, 176, tex=T_GOTHIC)
    m.add_box(240, -384, 0, 256, 384, 36, tex=T_GOTHIC, detail=True)
    # Gothic archway into Zone 2 (X 112..256, Y -384)
    m.add_box(96, -400, 0, 116, -372, 224, tex=T_STONE_COL, detail=True)
    m.add_box(240, -400, 0, 260, -372, 224, tex=T_STONE_COL, detail=True)
    m.add_box(96, -400, 184, 260, -372, 224, tex=T_STONE_ARCH, detail=True)
    m.add_sprite((178, -366, 168), (255, 200, 108), scale=0.85, alpha=165)

    # Gothic stone battlements / merlons along East overlook parapet (zero clipping!)
    for my in range(-352, 360, 64):
        m.add_box(240, my, 36, 256, my + 32, 58, tex=T_GOTHIC, detail=True)

    # North wall with Shortcut Iron Gate opening (X -128..0, Z 0..144)
    m.add_box(-640, 368, 0, -128, 384, 192, tex=T_GOTHIC)
    m.add_box(0, 368, 0, 256, 384, 192, tex=T_GOTHIC)
    m.add_box(-128, 368, 144, 0, 384, 192, tex=T_STONE_ARCH)
    m.add_box(-144, 356, 0, -124, 396, 216, tex=T_STONE_COL, detail=True)
    m.add_box(-4, 356, 0, 16, 396, 216, tex=T_STONE_COL, detail=True)

    m.add_brush_entity("func_door", [
        m.box_solid(-124, 372, 0, -4, 380, 144, tex=T_METAL_BAR)
    ], {
        "targetname": "door_shortcut_gate", "movedir": "-90 0 0", "speed": "90", "wait": "-1",
        "spawnflags": "2048", "noise1": "doors/door_metal_large_open1.wav", "noise2": "doors/door_metal_large_close2.wav",
    })
    m.add_sign(-284, 362, 56, -156, 368, 120, "south", "sign_cannot_open", 512, 256)
    m.add_box(-152, 412, 0, -132, 432, 52, tex=T_METAL_WL, detail=True)
    m.add_light((-64, 312, 128), (255, 190, 110), 240, dist50=130, dist0=360)

    for (sx, sy) in [(-480, 0), (-480, 64), (-480, -64), (-544, 32), (-544, -32), (-544, 96)]:
        m.add_point_entity("info_player_start", (sx, sy, 16), {"angles": "0 0 0"})

    m.add_bonfire(-256, 0, 0, "spawn")
    m.add_box(-336, -156, 0, -304, -124, 36, tex=T_STONE_COL, detail=True)
    m.add_prop("models/props_lab/citizenradio.mdl", (-320, -140, 37), angles=(0, 60, 0))

    # Tree Sentinel statue (raised marble plinth + plaques strictly below hooves/tail!)
    m.add_box(-16, -240, 0, 112, -144, 56, tex=T_MARBLE, detail=True)
    m.add_prop("models/props_c17/statue_horse.mdl", (48, -192, 56), angles=(0, 180, 0))
    m.add_sign(4, -244, 6, 92, -240, 50, "south", "sign_tree_sentinel", 512, 256)
    m.add_sign(4, -144, 6, 92, -140, 50, "north", "sign_tree_sentinel", 512, 256)

    for (lx, ly, yaw) in [(184, 312, 225), (-560, 296, 315)]:
        m.add_prop("models/props_c17/lamppost03a_on.mdl", (lx, ly, 0), angles=(0, yaw, 0))
        m.add_light((lx - 12, ly - 12, 172), (255, 200, 128), 260, dist50=150, dist0=420)
        m.add_sprite((lx - 10, ly - 10, 176), (255, 204, 124), scale=0.75, alpha=160)
    m.add_prop("models/props_c17/gravestone001a.mdl", (-520, -220, 0), angles=(0, 10, 0))
    m.add_prop("models/props_c17/gravestone003a.mdl", (-450, -290, 0), angles=(0, -14, 0))
    m.add_prop("models/props_c17/gravestone_cross001a.mdl", (-560, 190, 0), angles=(0, 25, 0))
    m.add_prop("models/props_foliage/tree_cliff_01a.mdl", (-576, -320, 0), angles=(0, 40, 0))
    m.add_prop("models/props_c17/gravestone_statue001a.mdl", (-352, 296, 0), angles=(0, 270, 0))
    m.add_prop("models/props_c17/fountain_01.mdl", (88, 208, 0), angles=(0, 0, 0))
    m.add_light((192, -320, 148), (255, 174, 86), 280, dist50=160, dist0=420)
    m.add_point_entity("env_cubemap", (-128, 0, 88))

    # ============================================================
    # 2. ZONE 2: BLIND-CORNER ALLEY & SECRET MUSEUM SHRINE (Wider 160u!)
    # ============================================================
    m.add_box(112, -1168, -32, 272, -384, 0, tex=T_BRICK_FL)
    m.add_box(96, -1184, 0, 112, -384, 208, tex=T_GOTHIC)
    m.add_box(272, -1008, 0, 288, -384, 208, tex=T_GOTHIC)
    m.add_box(272, -1168, -32, 1168, -1008, 0, tex=T_BRICK_FL)
    m.add_box(96, -1184, 0, 1184, -1168, 208, tex=T_GOTHIC)
    m.add_box(272, -1008, 0, 720, -992, 208, tex=T_GOTHIC)
    m.add_box(848, -1008, 0, 1024, -992, 208, tex=T_GOTHIC)
    m.add_box(720, -1008, 128, 848, -992, 208, tex=T_GOTHIC)
    m.add_box(1168, -1184, -240, 1184, -576, 208, tex=T_GOTHIC)
    m.add_box(1008, -992, -240, 1024, -576, 208, tex=T_GOTHIC)

    # Vaulted gothic overhead arches & stained glass glow window!
    for yy in (-512, -768, -960):
        m.add_box(112, yy - 12, 184, 272, yy + 12, 212, tex=T_STONE_ARCH, detail=True)
    for xx in (400, 640, 928):
        m.add_box(xx - 12, -1168, 184, xx + 12, -1008, 212, tex=T_STONE_ARCH, detail=True)
    m.add_sign(108, -768, 64, 116, -640, 176, "east", "tex_stained_glass", 512, 512)
    m.add_sign(128, -1168, 48, 256, -1162, 112, "north", "sign_corner_ambush", 512, 256)
    m.add_light((192, -1088, 148), (255, 118, 76), 280, style=1, dist50=150, dist0=400)
    m.add_light((600, -1088, 148), (255, 184, 106), 240, dist50=140, dist0=380)

    # Fake Illusory Wall
    m.add_box(456, -1168, 0, 472, -1158, 132, tex=T_STONE_ARCH, detail=True)
    m.add_box(584, -1168, 0, 600, -1158, 132, tex=T_STONE_ARCH, detail=True)
    m.add_box(456, -1168, 128, 600, -1158, 144, tex=T_STONE_ARCH, detail=True)
    m.add_box(472, -1166, 0, 584, -1162, 128, tex=T_BRICK_WL2, detail=True)

    # Real Illusory Wall
    m.add_brush_entity("func_door", [
        m.box_solid(720, -1008, 0, 848, -992, 128, tex=T_BRICK_WL2)
    ], {"targetname": "wall_illusory_real", "movedir": "-90 0 0", "speed": "140", "wait": "-1", "spawnflags": "2048"})

    # Secret Foot-Shrine Museum Gallery Room
    m.add_box(688, -992, -32, 896, -736, 0, tex=T_MARBLE)
    m.add_box(672, -992, 0, 688, -736, 192, tex=T_GOTHIC)
    m.add_box(896, -992, 0, 912, -736, 192, tex=T_GOTHIC)
    m.add_box(672, -736, 0, 912, -720, 192, tex=T_GOTHIC)
    m.add_box(672, -1008, 192, 912, -720, 208, tex=T_GOTHIC)
    # Nano Banana Fire Keeper Masterpiece Painting + museum placard!
    m.add_sign(720, -744, 24, 864, -736, 168, "south", "sign_foot_shrine", 512, 512)
    m.add_light((792, -856, 152), (255, 212, 164), 300, dist50=150, dist0=360)
    m.add_prop("models/props_c17/gravestone_statue001a.mdl", (728, -792, 0), angles=(0, 270, 0))
    m.add_prop("models/props_c17/gravestone_statue001a.mdl", (856, -792, 0), angles=(0, 270, 0))
    m.add_point_entity("item_healthkit", (792, -848, 8))
    m.add_point_entity("item_battery", (792, -904, 8))

    m.add_prop("models/props_junk/wood_crate001a.mdl", (152, -700, 0), angles=(0, 20, 0))
    m.add_prop("models/props_junk/wood_crate001a.mdl", (232, -860, 0), angles=(0, -35, 0))

    # Descending gothic stairs to Poison Swamp (X 1024..1168, Y -1008..-576, Z 0 -> -208)
    m.add_stairs(1024, 1168, -1008, -576, 0, -208, axis="y", tex=T_STONE_FL2, step_rise=16)
    m.add_light((1096, -720, -16), (138, 255, 118), 240, dist50=160, dist0=400)
    m.add_point_entity("env_cubemap", (640, -1088, 72))

    # ============================================================
    # 3. ZONE 3: THE GREAT POISON SWAMP (REAL WATER + ZERO SOFT-LOCKS!)
    # ============================================================
    # Shallow basin floor at Z = -320 (32-unit knee-deep water — NEVER drowning!)
    m.add_box(512, -576, -384, 2304, 896, -320, tex=T_MUD)

    # Organic stepped cliff perimeter terraces
    m.add_box(448, -640, -384, 512, 960, -88, tex=T_CLIFF)
    m.add_box(512, -640, -384, 1024, -576, -88, tex=T_CLIFF)
    m.add_box(1168, -640, -384, 2368, -576, -88, tex=T_CLIFF)
    m.add_box(512, 896, -384, 2368, 960, -88, tex=T_CLIFF)
    m.add_box(2304, -640, -384, 2368, 64, -88, tex=T_CLIFF)
    m.add_box(2304, 192, -384, 2368, 960, -88, tex=T_CLIFF)
    # Lower stepped cliff ledges softening the square wall look
    m.add_box(512, -576, -320, 624, 896, -248, tex=T_CLIFF, detail=True)
    m.add_box(512, 768, -320, 2304, 896, -240, tex=T_CLIFF, detail=True)
    m.add_box(1264, -576, -320, 2304, -448, -252, tex=T_CLIFF, detail=True)

    # REAL SOURCE ENGINE REFLECTIVE/REFRACTIVE WATER (world solid! top = poison_swamp_water)
    m.add_box(512, -576, -320, 2304, 896, -288, tex=T_NODRAW, faces={"top": T_POISON_WATER})

    # Entry pier landing (bottom of Zone 2 stairs) + RECOVERY RAMP + LADDER!
    m.add_box(1008, -576, -320, 1184, -448, -208, tex=T_GOTHIC, faces={"top": T_STONE_FL})
    # Recovery ramp East side of entry pier
    m.add_ramp_x(1184, 1344, -544, -464, -320, -208, -318, tex=T_WOOD_FL, detail=True)
    # Climbable metal ladder West side of entry pier
    m.add_ladder(996, -528, -318, 1010, -488, -196, (1002, -508, -318), 180)

    # Boardwalk West -> Central Island (gentle gaps + 1 collapsing trap plank beside safe exit!)
    m.add_box(1040, -448, -224, 1152, -304, -208, tex=T_WOOD_FL, detail=True)
    m.add_brush_entity("func_brush", [
        m.box_solid(1040, -288, -224, 1152, -160, -208, tex=T_WOOD_BURNT)
    ], {"targetname": "plank_trap_swamp", "Solidity": "0"})
    m.add_box(1112, -160, -236, 1280, -32, -220, tex=T_WOOD_FL, detail=True)
    for sx, sy in [(1048, -440), (1144, -440), (1120, -152), (1264, -152), (1560, 88), (1820, 88), (2060, 88)]:
        m.add_box(sx - 8, sy - 8, -320, sx + 8, sy + 8, -224, tex=T_WOOD_BEAM, detail=True)

    # Central Safe Island (X 1184..1504, Y -32..288, Z -240) + 4-SIDED RECOVERY RAMPS!
    m.add_box(1184, -32, -320, 1504, 288, -240, tex=T_ROCK, faces={"top": T_DIRT})
    m.add_box(1264, 48, -240, 1424, 208, -236, tex=T_STONE_FL, detail=True)
    m.add_ramp_x(1072, 1184, 64, 192, -320, -318, -240, tex=T_WOOD_FL, detail=True) # West recovery ramp
    m.add_ramp_x(1504, 1616, -24, 72, -320, -240, -318, tex=T_WOOD_FL, detail=True) # East-south ramp
    m.add_ramp_y(1296, 1392, 288, 400, -320, -240, -318, tex=T_WOOD_FL, detail=True) # North ramp
    m.add_ramp_y(1296, 1392, -144, -32, -320, -318, -240, tex=T_WOOD_FL, detail=True)# South ramp

    m.add_bonfire(1344, 128, -236, "swamp")
    # Sculpted Tiered Gothic Stele Monument mounting Nano Banana slate relief!
    m.add_box(1416, 56, -236, 1456, 200, -220, tex=T_GOTHIC, detail=True)
    m.add_box(1422, 62, -220, 1450, 194, -96, tex=T_GOTHIC, detail=True)
    m.add_box(1414, 54, -96, 1458, 202, -82, tex=T_STONE_ARCH, detail=True)
    m.add_sign(1418, 64, -220, 1424, 192, -96, "west", "sign_poison_quote", 512, 512)
    m.add_sign(1448, 64, -220, 1454, 192, -96, "east", "sign_poison_quote", 512, 512)

    # Boardwalk East -> East Grand Stairs (ends cleanly at X=2048, zero wall overlap!)
    m.add_box(1504, 80, -252, 1664, 176, -238, tex=T_WOOD_FL, detail=True)
    m.add_box(1696, 80, -252, 1856, 176, -238, tex=T_WOOD_FL, detail=True)
    m.add_box(1888, 80, -252, 2048, 176, -238, tex=T_WOOD_FL, detail=True)
    # East shore recovery ramps so players who fall near stairs climb RIGHT back up!
    m.add_ramp_y(1920, 2048, -48, 80, -320, -318, -238, tex=T_WOOD_FL, detail=True)
    m.add_ramp_y(1920, 2048, 176, 304, -320, -238, -318, tex=T_WOOD_FL, detail=True)

    # Swamp storytelling props: sunken boats, broken piers, cattails, dead trees, green glow wisps
    m.add_prop("models/props_canal/boat001a.mdl", (860, 128, -288), angles=(6, 32, -8))
    m.add_prop("models/props_canal/boat002b.mdl", (1760, -196, -286), angles=(-5, 145, 7))
    m.add_prop("models/props_docks/dock_broken01a.mdl", (1600, 480, -286), angles=(0, 90, 0))
    m.add_prop("models/props_docks/dock01_polecluster01a.mdl", (1232, 420, -320), angles=(0, 0, 0))
    m.add_prop("models/props_docks/dock01_polecluster01a.mdl", (1680, 320, -320), angles=(0, 45, 0))
    m.add_light((1096, -400, -136), (255, 198, 118), 220, dist50=180, dist0=480)
    m.add_light((1180, 260, -136), (255, 198, 118), 200, dist50=160, dist0=440)
    for (ix, iy, rad) in [(800, 256, 96), (1760, 560, 112), (1920, -288, 96)]:
        m.add_box(ix - rad, iy - rad, -320, ix + rad, iy + rad, -264, tex=T_ROCK, faces={"top": T_MUD})
        m.add_prop("models/props_foliage/tree_cliff_01a.mdl", (ix, iy, -264), angles=(0, ix % 360, 0))
    for (cx, cy) in [(900, -100), (1200, 480), (1560, 360), (1860, -80), (1680, -260), (720, 0), (1440, 660)]:
        m.add_prop("models/props_foliage/cattails.mdl", (cx, cy, -290), angles=(0, cx % 360, 0), solid=0)
    for (px, py) in [(960, 384), (1664, -320), (1984, 512), (720, 480)]:
        m.add_prop("models/props_c17/column02a.mdl", (px, py, -310), angles=(0, 0, 0))
    for (lx, ly) in [(832, -160), (1344, 512), (1856, 256), (1856, -224), (2080, 128)]:
        m.add_light((lx, ly, -196), (110, 255, 96), 220, dist50=220, dist0=620)
        m.add_sprite((lx, ly, -264), (96, 255, 84), scale=0.85, alpha=110, mat="sprites/greenglow1.vmt")

    m.add_point_entity("ambient_generic", (1344, 128, -220), {
        "message": "ambient/levels/canals/toxic_slime_loop1.wav", "health": "4", "radius": "1100", "spawnflags": "0",
    })
    m.add_point_entity("env_cubemap", (1344, 128, -150))
    m.add_point_entity("env_cubemap", (1856, 128, -160))

    # East stone grand staircase up to Anor Londo Buttress (ends strictly at X=2464, flush with landing!)
    m.add_stairs(2048, 2464, 64, 192, -238, 64, axis="x", tex=T_STONE_FL2, step_rise=14)
    m.add_box(2464, 64, -320, 2656, 256, 64, tex=T_GOTHIC, faces={"top": T_STONE_FL})
    m.add_light((2560, 160, 168), (255, 200, 128), 280, dist50=160, dist0=440)
    m.add_sprite((2560, 160, 180), (255, 204, 120), scale=0.8, alpha=155)

    # ============================================================
    # 4. ZONE 4: ANOR LONDO BUTTRESS (112u Wide, Zero Dead-Ends!)
    # ============================================================
    # Entry arch at bottom of buttress
    m.add_box(2480, 240, 64, 2504, 264, 240, tex=T_STONE_COL, detail=True)
    m.add_box(2616, 240, 64, 2640, 264, 240, tex=T_STONE_COL, detail=True)
    m.add_box(2480, 240, 212, 2640, 264, 244, tex=T_STONE_ARCH, detail=True)

    # Flying buttress ramp (112 wide! X 2504..2616, Y 256..1216, Z 64 -> 192)
    m.add_ramp_y(2504, 2616, 256, 1216, 40, 64, 192, tex=T_STONE_FL, detail=False)
    for yy in (448, 704, 960):
        zz = 64 + (192 - 64) * ((yy - 256) / 960.0)
        m.add_box(2524, yy - 16, -320, 2596, yy + 16, zz - 16, tex=T_GOTHIC)
    # 2 Sculpted cover buttresses
    m.add_box(2464, 544, 64, 2504, 592, 224, tex=T_GOTHIC)
    m.add_box(2616, 864, 112, 2656, 912, 272, tex=T_GOTHIC)

    # Upright gothic lampposts cleanly placed on flat landings (zero sloped railing clip!)
    m.add_prop("models/props_c17/lamppost03a_on.mdl", (2484, 212, 64), angles=(0, 0, 0))
    m.add_prop("models/props_c17/lamppost03a_on.mdl", (2640, 1260, 192), angles=(0, 180, 0))

    # Flanking Silver Knight Archer Towers with gothic spires & crimson beacons!
    for (tx, ty) in [(2112, 768), (2944, 960)]:
        m.add_box(tx - 64, ty - 64, -320, tx + 64, ty + 64, 256, tex=T_GOTHIC)
        m.add_box(tx - 72, ty - 72, 256, tx + 72, ty + 72, 272, tex=T_STONE_ARCH, detail=True)
        # Gothic pyramidal spire roof
        m.add_prism(
            [(tx - 60, ty - 60, 272), (tx + 60, ty - 60, 272), (tx + 60, ty + 60, 272), (tx - 60, ty + 60, 272), (tx, ty, 448)],
            [(0,1,2,3), (0,1,4), (1,2,4), (2,3,4), (3,0,4)],
            tex=T_WOOD_BURNT, detail=True,
        )
        m.add_light((tx, ty, 336), (255, 72, 52), 360, style=6, dist50=280, dist0=740)
        m.add_sprite((tx, ty, 448), (255, 68, 48), scale=1.1, alpha=190)

    m.add_point_entity("env_cubemap", (2560, 720, 220))

    # ============================================================
    # 5. ZONE 5: SEN'S FORTRESS VAULTED GALLERY
    # ============================================================
    m.add_box(2432, 1216, -320, 2688, 1472, 192, tex=T_GOTHIC, faces={"top": T_STONE_FL})
    m.add_prop("models/props_c17/lamppost03a_on.mdl", (2640, 1424, 192), angles=(0, 225, 0))
    m.add_light((2560, 1344, 308), (255, 194, 112), 290, dist50=190, dist0=500)
    m.add_sprite((2626, 1410, 368), (255, 200, 120), scale=0.75, alpha=160)

    # Pendulum Bridge (X 1920..2432, Y 1264..1424, Z 192)
    m.add_box(1920, 1264, 168, 2432, 1424, 192, tex=T_STONE_FL2)
    for ax in (2320, 2176, 2032):
        m.add_box(ax - 18, 1236, 192, ax + 18, 1264, 416, tex=T_GOTHIC)
        m.add_box(ax - 18, 1424, 192, ax + 18, 1452, 416, tex=T_GOTHIC)
        m.add_box(ax - 22, 1232, 392, ax + 22, 1456, 424, tex=T_STONE_ARCH, detail=True)
        m.add_prop("models/props_c17/pulleyhook01.mdl", (ax, 1344, 390), angles=(0, 90, 0), solid=0)
        m.add_light((ax, 1344, 344), (255, 148, 62), 240, style=1, dist50=160, dist0=420)
        m.add_sprite((ax, 1268, 308), (255, 152, 58), scale=0.55, alpha=145)

    # Rolling Boulder Grand Stairwell (X 1152..1920, Y 1248..1440, Z 192 -> 448)
    m.add_ramp_x(1152, 1920, 1248, 1440, 160, 448, 192, tex=T_STONE_FL2, detail=False)
    m.add_box(1152, 1248, -320, 1920, 1440, 160, tex=T_GOTHIC)
    m.add_box(1856, 1440, 160, 1920, 1464, 496, tex=T_GOTHIC)
    m.add_box(1376, 1440, 160, 1728, 1464, 512, tex=T_GOTHIC)
    m.add_box(1152, 1440, 160, 1248, 1464, 544, tex=T_GOTHIC)
    m.add_box(1600, 1224, 160, 1920, 1248, 496, tex=T_GOTHIC)
    m.add_box(1152, 1224, 160, 1472, 1248, 544, tex=T_GOTHIC)

    # 3 Recessed Blue-Lit Safe Alcoves
    for (ax0, ax1, ay0, ay1, az, wy) in [
        (1728, 1856, 1440, 1552, 236, 1552),
        (1472, 1600, 1136, 1248, 322, 1120),
        (1248, 1376, 1440, 1552, 396, 1552),
    ]:
        m.add_box(ax0, ay0, 160, ax1, ay1, az, tex=T_STONE_FL)
        m.add_box(ax0 - 16, wy, 160, ax1 + 16, wy + 16, az + 200, tex=T_GOTHIC)
        m.add_box(ax0 - 16, ay0, 160, ax0, ay1, az + 200, tex=T_GOTHIC)
        m.add_box(ax1, ay0, 160, ax1 + 16, ay1, az + 200, tex=T_GOTHIC)
        m.add_light(((ax0 + ax1) * 0.5, (ay0 + ay1) * 0.5, az + 84), (120, 218, 255), 210, dist50=110, dist0=260)

    # Top boulder arch + catch-pit frame at X 1920
    m.add_box(1136, 1224, 544, 1168, 1464, 592, tex=T_STONE_ARCH, detail=True)
    m.add_light((1480, 1344, 500), (255, 168, 76), 270, dist50=220, dist0=560)
    m.add_point_entity("env_cubemap", (1664, 1344, 340))

    # ============================================================
    # 6. ZONE 6: AUTOMATIC DUAL ELEVATORS, MIMIC VAULT & COLONNADE
    # ============================================================
    m.add_box(1088, 1216, -320, 1152, 1472, 448, tex=T_GOTHIC, faces={"top": T_STONE_FL})
    m.add_box(832, 1216, -320, 960, 1472, 448, tex=T_GOTHIC, faces={"top": T_STONE_FL})
    m.add_box(640, 1216, -320, 704, 1472, 448, tex=T_GOTHIC, faces={"top": T_STONE_FL})
    m.add_box(704, 1216, -320, 832, 1280, 448, tex=T_GOTHIC, faces={"top": T_STONE_FL})
    m.add_box(704, 1408, -320, 832, 1472, 448, tex=T_GOTHIC, faces={"top": T_STONE_FL})
    m.add_box(960, 1216, -320, 1088, 1280, 448, tex=T_GOTHIC, faces={"top": T_STONE_FL})
    m.add_box(960, 1408, -320, 1088, 1472, 448, tex=T_GOTHIC, faces={"top": T_STONE_FL})
    m.add_light((896, 1344, 560), (255, 204, 128), 300, dist50=190, dist0=500)

    m.add_brush_entity("func_movelinear", [
        m.box_solid(960, 1280, 432, 1088, 1408, 448, tex=T_METAL_WL, faces={"top": T_METAL_GRATE})
    ], {
        "targetname": "elev_main", "movedir": "-90 0 0", "movedistance": "320", "speed": "110",
        "startsound": "plats/elevbell1.wav", "stopsound": "plats/elevator_stop2.wav",
    })
    for (px, py) in [(948, 1268), (1088, 1268), (948, 1408), (1088, 1408)]:
        m.add_box(px, py, 448, px + 12, py + 12, 896, tex=T_METAL_BAR, detail=True)
    m.add_prop("models/props_c17/pulleywheels_large01.mdl", (1024, 1344, 888), angles=(0, 90, 0))

    # Secret Mid-Shaft Mimic Chamber (with stained glass window!)
    m.add_box(896, 896, 584, 1152, 1264, 608, tex=T_STONE_FL)
    m.add_box(880, 880, 608, 896, 1264, 784, tex=T_GOTHIC)
    m.add_box(1152, 880, 608, 1168, 1264, 784, tex=T_GOTHIC)
    m.add_box(880, 880, 608, 1168, 896, 784, tex=T_GOTHIC)
    m.add_box(880, 880, 784, 1168, 1264, 800, tex=T_GOTHIC)
    m.add_sign(960, 896, 640, 1088, 904, 768, "north", "tex_stained_glass", 512, 512)
    m.add_box(992, 992, 608, 1056, 1056, 624, tex=T_MARBLE, detail=True)
    m.add_box(998, 1004, 624, 1050, 1044, 654, tex=T_WOOD_DOOR, detail=True)
    m.add_box(998, 1004, 654, 1050, 1044, 666, tex=T_WOOD_BURNT, detail=True)
    m.add_light((1024, 1056, 728), (255, 200, 72), 290, style=1, dist50=150, dist0=360)

    # Shortcut Elevator
    m.add_brush_entity("func_movelinear", [
        m.box_solid(704, 1280, 432, 832, 1408, 448, tex=T_METAL_WL, faces={"top": T_METAL_GRATE})
    ], {
        "targetname": "elev_shortcut", "movedir": "90 0 0", "movedistance": "448", "speed": "140",
        "startsound": "plats/elevbell1.wav", "stopsound": "plats/elevator_stop2.wav",
    })
    for (px, py) in [(692, 1268), (832, 1268), (692, 1408), (832, 1408)]:
        m.add_box(px, py, 0, px + 12, py + 12, 520, tex=T_METAL_BAR, detail=True)

    # Shortcut Colonnade back to Spawn Gate North Lever
    m.add_box(704, 416, -24, 832, 1280, 0, tex=T_STONE_FL)
    m.add_box(-128, 384, -24, 704, 544, 0, tex=T_STONE_FL)
    for cy in (512, 800, 1088):
        m.add_box(744, cy - 20, -320, 792, cy + 20, -24, tex=T_GOTHIC)
    for cx in (128, 448):
        m.add_box(cx - 20, 444, -320, cx + 20, 492, -24, tex=T_GOTHIC)
    for ry in (620, 880, 1140):
        m.add_prop("models/props_canal/canal_bridge_railing01.mdl", (694, ry, 0), angles=(0, 90, 0), solid=0)
        m.add_prop("models/props_canal/canal_bridge_railing01.mdl", (842, ry, 0), angles=(0, 270, 0), solid=0)
    m.add_box(-128, 544, 0, 704, 560, 36, tex=T_GOTHIC, detail=True)
    m.add_box(0, 368, 0, 704, 384, 36, tex=T_GOTHIC, detail=True)
    m.add_light((768, 864, 128), (255, 196, 124), 250, dist50=180, dist0=460)
    m.add_light((288, 464, 128), (255, 196, 124), 250, dist50=180, dist0=460)
    m.add_point_entity("env_cubemap", (768, 864, 80))

    # ============================================================
    # 7. ZONE 7: CRYSTAL INVISIBLE BRIDGE & COFFIN PATH (Z = 768)
    # ============================================================
    m.add_box(1088, 1216, 744, 1248, 1472, 768, tex=T_STONE_FL)
    m.add_box(896, 1216, 744, 960, 1472, 768, tex=T_STONE_FL)
    m.add_box(960, 1216, 744, 1088, 1280, 768, tex=T_STONE_FL)
    m.add_box(960, 1408, 744, 1088, 1472, 768, tex=T_STONE_FL)
    m.add_box(1232, 1216, 768, 1248, 1472, 816, tex=T_GOTHIC, detail=True)
    m.add_box(896, 1216, 768, 1248, 1232, 816, tex=T_GOTHIC, detail=True)
    m.add_bonfire(1168, 1344, 768, "crystal")

    m.add_box(400, 1288, 752, 896, 1400, 768, tex=T_INVIS)
    m.add_box(400, 1120, 752, 512, 1288, 768, tex=T_INVIS)
    m.add_box(128, 1120, 752, 400, 1232, 768, tex=T_INVIS)
    for (cx, cy) in [(768, 1344), (456, 1344), (456, 1180), (240, 1176)]:
        m.add_light((cx, cy, 808), (110, 220, 255), 240, dist50=150, dist0=400)
        m.add_sprite((cx, cy, 780), (115, 224, 255), scale=0.45, alpha=120)

    m.add_box(896, 1472, 744, 960, 1552, 768, tex=T_STONE_FL2, detail=True)
    for sx in (800, 672, 544, 416, 288, 160):
        m.add_box(sx - 36, 1480, 744, sx + 36, 1560, 768, tex=T_STONE_FL2, detail=True)
        m.add_prop("models/props_c17/gravestone001a.mdl", (sx, 1554, 768), angles=(0, 90, 0), solid=0)
    m.add_point_entity("env_cubemap", (512, 1344, 840))

    # ============================================================
    # 8. ZONE 8: MIYAZAKI'S HOUSE — GRAND MANOR (Z = 768)
    # ============================================================
    # Monumental flush stepped cliff peak supporting Miyazaki's House (zero floating overhang!)
    m.add_box(-640, 768, 704, 128, 1568, 768, tex=T_CLIFF, faces={"top": T_GRASS})
    m.add_box(-640, 768, 448, 128, 1568, 704, tex=T_CLIFF)
    m.add_box(-672, 740, 128, 160, 1596, 448, tex=T_CLIFF)
    m.add_box(-704, 712, -576, 192, 1624, 128, tex=T_CLIFF)
    m.add_box(-64, 1104, 766, 128, 1264, 769, tex=T_STONE_FL, detail=True)
    m.add_box(-64, 1472, 766, 128, 1568, 769, tex=T_STONE_FL, detail=True)
    m.add_box(-640, 768, 768, 128, 784, 808, tex=T_GOTHIC, detail=True)
    m.add_box(-640, 1552, 768, 128, 1568, 808, tex=T_GOTHIC, detail=True)
    m.add_box(-640, 768, 768, -624, 1568, 808, tex=T_GOTHIC, detail=True)

    m.add_prop("models/props_foliage/oak_tree01.mdl", (-580, 1536, 768), angles=(0, 30, 0))
    m.add_prop("models/props_foliage/oak_tree01.mdl", (64, 816, 768), angles=(0, 145, 0))
    for ly in (1080, 1288):
        m.add_prop("models/props_c17/lamppost03a_on.mdl", (64, ly, 768), angles=(0, 180, 0))
        m.add_light((44, ly, 940), (255, 212, 132), 290, dist50=190, dist0=500)
        m.add_sprite((50, ly, 946), (255, 216, 138), scale=0.8, alpha=165)

    # Manor structure
    m.add_box(-576, 896, 768, -64, 1408, 774, tex=T_WOOD_FL, faces={"bot": T_NODRAW})
    m.add_box(-576, 896, 768, -560, 1408, 1056, tex=T_GOTHIC, faces={"east": T_WOOD_WL})
    m.add_box(-560, 896, 768, -64, 912, 1056, tex=T_GOTHIC, faces={"north": T_WOOD_WL})
    m.add_box(-560, 1392, 768, -64, 1408, 1056, tex=T_GOTHIC, faces={"south": T_WOOD_WL})
    m.add_box(-80, 912, 768, -64, 1120, 1056, tex=T_GOTHIC, faces={"west": T_WOOD_WL})
    m.add_box(-80, 1248, 768, -64, 1392, 1056, tex=T_GOTHIC, faces={"west": T_WOOD_WL})
    m.add_box(-80, 1120, 912, -64, 1248, 1056, tex=T_GOTHIC, faces={"west": T_WOOD_WL})
    m.add_box(-576, 896, 1048, -64, 1408, 1064, tex=T_WOOD_BEAM)

    # Pitched gable roof + chimney
    m.add_prism(
        [(-596, 876, 1056), (-44, 876, 1056), (-44, 1152, 1056), (-596, 1152, 1056), (-596, 1152, 1224), (-44, 1152, 1224)],
        [(0,1,2,3), (0,1,5,4), (2,3,4,5), (0,3,4), (1,2,5)], tex=T_WOOD_BURNT, detail=True,
    )
    m.add_prism(
        [(-596, 1152, 1056), (-44, 1152, 1056), (-44, 1428, 1056), (-596, 1428, 1056), (-596, 1152, 1224), (-44, 1152, 1224)],
        [(0,1,2,3), (0,1,5,4), (2,3,4,5), (0,3,4), (1,2,5)], tex=T_WOOD_BURNT, detail=True,
    )
    m.add_box(-576, 1088, 1056, -512, 1152, 1312, tex=T_BRICK_WL, detail=True)

    # Glowing Nano Banana stained-glass cathedral windows flanking the front door & inside!
    m.add_sign(-66, 944, 804, -58, 1072, 932, "east", "tex_stained_glass", 512, 512)
    m.add_sign(-66, 1296, 804, -58, 1384, 932, "east", "tex_stained_glass", 512, 512)
    m.add_sign(-384, 1386, 828, -256, 1394, 956, "south", "tex_stained_glass", 512, 512)

    # Ornate mahogany Nano Banana plaque above porch & facing Spawn!
    m.add_sign(-56, 1024, 944, -48, 1344, 1024, "east", "sign_miyazaki_home", 1024, 256)
    m.add_sign(-512, 888, 920, -128, 896, 1016, "south", "sign_miyazaki_home", 1024, 256)
    m.add_light((-320, 820, 960), (255, 212, 130), 330, dist50=260, dist0=720)
    m.add_light((-16, 1184, 940), (255, 214, 136), 310, dist50=220, dist0=600)

    # Porch overhang & columns
    m.add_box(-64, 1088, 928, 24, 1280, 944, tex=T_WOOD_BEAM, detail=True)
    m.add_box(8, 1096, 768, 24, 1112, 928, tex=T_STONE_COL, detail=True)
    m.add_box(8, 1256, 768, 24, 1272, 928, tex=T_STONE_COL, detail=True)

    # Swirling Boss Fog Gate + Front Door
    fog_u = f"[0 1 0 {-1120 / (128 / 512):.2f}] {128 / 512:.5f}"
    fog_v = f"[0 0 -1 {912 / (144 / 512):.2f}] {144 / 512:.5f}"
    m.add_brush_entity("func_brush", [
        m.box_solid(-42, 1120, 768, -36, 1248, 912, tex=T_NODRAW, faces={
            "east": ("MIYAZAKI_HOME/FOG_GATE", fog_u, fog_v),
            "west": ("MIYAZAKI_HOME/FOG_GATE", fog_u, fog_v),
            "top": T_NODRAW, "bot": T_NODRAW, "north": T_NODRAW, "south": T_NODRAW,
        }, lightmap=32)
    ], {"targetname": "brush_fog_gate", "Solidity": "1"})

    m.add_brush_entity("func_door", [
        m.box_solid(-76, 1120, 774, -66, 1248, 912, tex=T_WOOD_DOOR)
    ], {"targetname": "door_miyazaki_front", "movedir": "-90 0 0", "speed": "110", "wait": "-1", "spawnflags": "2048", "noise1": "doors/door_metal_large_open1.wav"})

    # Cozy interior + Nano Banana framed cover painting above fireplace!
    m.add_light((-256, 1152, 984), (255, 206, 128), 320, dist50=260, dist0=640)
    m.add_light((-460, 1024, 940), (255, 210, 158), 160, dist50=140, dist0=340)
    m.add_static_furniture("models/props_c17/furniturefireplace001a.mdl", (-540, 1140, 774), angles=(0, 0, 0))
    m.add_point_entity("env_fire", (-534, 1140, 790), {"firesize": "34", "fireattack": "1", "firetype": "0", "damagescale": "0", "spawnflags": "133"})
    m.add_light((-504, 1140, 824), (255, 148, 54), 260, style=1, dist50=160, dist0=400)
    m.add_sign(-560, 1084, 868, -552, 1196, 980, "east", "art_cover_painting", 512, 512)

    m.add_static_furniture("models/props_c17/furniturecouch001a.mdl", (-352, 1280, 774), angles=(0, 270, 0))
    m.add_static_furniture("models/props_c17/furniturecouch002a.mdl", (-216, 1320, 774), angles=(0, 225, 0))
    m.add_static_furniture("models/props_c17/clock01.mdl", (-112, 1368, 774), angles=(0, 180, 0))
    m.add_static_furniture("models/props_c17/furniturefridge001a.mdl", (-112, 960, 774), angles=(0, 90, 0))
    m.add_static_furniture("models/props_c17/tv_monitor01.mdl", (-352, 1104, 804), angles=(0, 90, 0))
    m.add_box(-384, 1088, 774, -320, 1120, 804, tex=T_WOOD_BURNT, detail=True)

    # 3-button Interactive Control Pedestal inside Study
    for (px, col) in [(-220, T_MUD), (-268, T_STONE_ARCH), (-316, T_BRICK_WL)]:
        m.add_box(px - 14, 1006, 774, px + 14, 1034, 814, tex=T_MARBLE, detail=True)
        m.add_box(px - 8, 1012, 814, px + 8, 1028, 822, tex=col, detail=True)

    # Bathroom stall
    m.add_box(-416, 1232, 774, -404, 1392, 912, tex=T_WOOD_WL, detail=True)
    m.add_static_furniture("models/props_c17/furnituretoilet001a.mdl", (-496, 1344, 774), angles=(0, 270, 0))
    m.add_sign(-544, 1386, 844, -448, 1392, 892, "south", "sign_toilet_meme", 512, 256)

    # Study Desk & Nano Banana Blueprint Screen
    m.add_box(-528, 928, 774, -384, 984, 808, tex=T_WOOD_BURNT, detail=True)
    m.add_prop("models/props_c17/computer01_keyboard.mdl", (-456, 956, 810), angles=(0, 90, 0))
    m.add_prop("models/props_c17/chair_office01a.mdl", (-456, 1016, 774), angles=(0, 270, 0))
    m.add_sign(-520, 912, 816, -392, 918, 944, "north", "sign_blueprint_screen", 512, 512)

    m.add_point_entity("env_cubemap", (-288, 1152, 860))

    m.write(VMF_PATH)
    print(f"OK V2 VMF written -> {VMF_PATH} ({os.path.getsize(VMF_PATH):,} bytes, {len(m.world_solids)} world brushes, {len(m.entities)} entities)")


if __name__ == "__main__":
    build_map()
