"""
生成 Godot 资源文件 (.import / .tres)
让 PNG 导入后自动配置好 SpriteFrames
"""

import os

BASE = "D:/Game01"

def write_file(path, content):
    full = os.path.join(BASE, path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    with open(full, "w", encoding="utf-8") as f:
        f.write(content)
    print(f"  Created: {path}")


def make_import_texture(path, filter_flag=True, repeat=False):
    """生成 PNG 的 .import 文件"""
    name = os.path.splitext(os.path.basename(path))[0]
    uid_map = {
        "hero_001_sheet": "uid://c2x3y4a5b6c7d",
        "tileset_forest": "uid://d3e4f5a6b7c8d",
        "enemies_sheet":  "uid://e4f5a6b7c8d9e",
        "card_templates": "uid://f5a6b7c8d9e0f",
        "ui_elements":    "uid://a6b7c8d9e0f1a",
        "fx_sheet":       "uid://b7c8d9e0f1a2b",
        "icon":           "uid://c8d9e0f1a2b3c",
    }
    uid = uid_map.get(name, f"uid://{name[:8]}")
    content = f"""[remap]
importer="texture"
type="CompressedTexture2D"
uid="{uid}"
path="res://.godot/imported/{name}.ctex"

[params]
compress/mode=0
compress/high_quality=false
compress/lossy_quality=0.7
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate={str(filter_flag).lower()}
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
svg/scale=1.0
"""
    return content


# ============================
# 角色动画 SpriteFrames
# ============================
def make_player_frames_tres():
    """从 hero_001_sheet.png 定义动画帧"""
    uid = "uid://c2x3y4a5b6c7d"
    content = f"""[gd_resource type="SpriteFrames" load_steps=19 format=3 uid="uid://player_anim"]

[ext_resource type="CompressedTexture2D" uid="{uid}" path="res://assets/sprites/characters/hero_001_sheet.png" id="1_tx"]

[sub_resource type="AtlasTexture" id="AtlasTexture_p0"]
atlas = ExtResource("1_tx")
region = Rect2(0, 0, 16, 24)

[sub_resource type="AtlasTexture" id="AtlasTexture_p1"]
atlas = ExtResource("1_tx")
region = Rect2(16, 0, 16, 24)

[sub_resource type="AtlasTexture" id="AtlasTexture_p2"]
atlas = ExtResource("1_tx")
region = Rect2(32, 0, 16, 24)

[sub_resource type="AtlasTexture" id="AtlasTexture_p3"]
atlas = ExtResource("1_tx")
region = Rect2(48, 0, 16, 24)

[sub_resource type="AtlasTexture" id="AtlasTexture_p4"]
atlas = ExtResource("1_tx")
region = Rect2(64, 0, 16, 24)

[sub_resource type="AtlasTexture" id="AtlasTexture_p5"]
atlas = ExtResource("1_tx")
region = Rect2(80, 0, 16, 24)

[sub_resource type="AtlasTexture" id="AtlasTexture_p6"]
atlas = ExtResource("1_tx")
region = Rect2(96, 0, 16, 24)

[sub_resource type="AtlasTexture" id="AtlasTexture_p7"]
atlas = ExtResource("1_tx")
region = Rect2(112, 0, 16, 24)

[sub_resource type="AtlasTexture" id="AtlasTexture_p8"]
atlas = ExtResource("1_tx")
region = Rect2(128, 0, 16, 24)

[sub_resource type="AtlasTexture" id="AtlasTexture_p9"]
atlas = ExtResource("1_tx")
region = Rect2(144, 0, 16, 24)

[sub_resource type="AtlasTexture" id="AtlasTexture_p10"]
atlas = ExtResource("1_tx")
region = Rect2(160, 0, 16, 24)

[sub_resource type="AtlasTexture" id="AtlasTexture_p11"]
atlas = ExtResource("1_tx")
region = Rect2(176, 0, 16, 24)

[sub_resource type="AtlasTexture" id="AtlasTexture_p12"]
atlas = ExtResource("1_tx")
region = Rect2(192, 0, 16, 24)

[sub_resource type="AtlasTexture" id="AtlasTexture_p13"]
atlas = ExtResource("1_tx")
region = Rect2(208, 0, 16, 24)

[sub_resource type="AtlasTexture" id="AtlasTexture_p14"]
atlas = ExtResource("1_tx")
region = Rect2(224, 0, 16, 24)

[sub_resource type="AtlasTexture" id="AtlasTexture_p15"]
atlas = ExtResource("1_tx")
region = Rect2(240, 0, 16, 24)

[resource]
animations = [{{
"frames": [SubResource("AtlasTexture_p0"), SubResource("AtlasTexture_p1"), SubResource("AtlasTexture_p2"), SubResource("AtlasTexture_p3")],
"loop": true,
"name": "idle",
"speed": 8.0
}}, {{
"frames": [SubResource("AtlasTexture_p4"), SubResource("AtlasTexture_p5"), SubResource("AtlasTexture_p6"), SubResource("AtlasTexture_p7"), SubResource("AtlasTexture_p8"), SubResource("AtlasTexture_p9")],
"loop": true,
"name": "walk",
"speed": 12.0
}}, {{
"frames": [SubResource("AtlasTexture_p10"), SubResource("AtlasTexture_p11")],
"loop": true,
"name": "jump",
"speed": 8.0
}}, {{
"frames": [SubResource("AtlasTexture_p12"), SubResource("AtlasTexture_p13"), SubResource("AtlasTexture_p14"), SubResource("AtlasTexture_p15")],
"loop": false,
"name": "attack",
"speed": 14.0
}}]
"""
    return content


# ============================
# 敌人动画 SpriteFrames .tres
# ============================
def make_enemy_frames_tres():
    uid = "uid://e4f5a6b7c8d9e"

    def _enemy_anim(name, ox, count, w, h, speed):
        lines = []
        for fi in range(count):
            rx = ox + fi * w
            lines.append(f'[sub_resource type="AtlasTexture" id="AtlasTexture_{name}_{fi}"]')
            lines.append(f'atlas = ExtResource("1_tx")')
            lines.append(f'region = Rect2({rx}, 0, {w}, {h})')
        frames = ", ".join([f'SubResource("AtlasTexture_{name}_{fi}")' for fi in range(count)])
        return {
            "name": name,
            "frames": frames,
            "speed": speed,
            "loop": "true",
            "count": count,
            "sublines": lines,
        }

    enemies = [
        _enemy_anim("slime", 0, 4, 16, 16, 6),
        _enemy_anim("bat", 64, 4, 16, 16, 8),
        _enemy_anim("mushroom", 128, 4, 16, 24, 6),
    ]

    all_subs = []
    anim_entries = []
    for e in enemies:
        all_subs.extend(e["sublines"])
        anim_entries.append(f'{{"frames": [{e["frames"]}], "loop": {e["loop"]}, "name": "{e["name"]}", "speed": {e["speed"]}}}')

    content = f"""[gd_resource type="SpriteFrames" load_steps={1 + len(all_subs) + 1} format=3 uid="uid://enemy_anim"]

[ext_resource type="CompressedTexture2D" uid="{uid}" path="res://assets/sprites/enemies/enemies_sheet.png" id="1_tx"]

{chr(10).join(all_subs)}

[resource]
animations = [{','.join(anim_entries)}]
"""
    return content


# ============================
# .import 文件 (PNG)
# ============================
def generate_all():
    print("=== Godot 资源文件生成 ===")
    print()

    pngs = [
        "assets/sprites/characters/hero_001_sheet.png",
        "assets/sprites/tilesets/tileset_forest.png",
        "assets/sprites/enemies/enemies_sheet.png",
        "assets/sprites/cards/card_templates.png",
        "assets/sprites/ui/ui_elements.png",
        "assets/sprites/fx/fx_sheet.png",
        "assets/sprites/ui/icon.png",
    ]
    for p in pngs:
        imp = make_import_texture(p)
        imp_path = p + ".import"
        write_file(imp_path, imp)

    print("[2/3] 角色动画 SpriteFrames (Tres)...")
    write_file("assets/sprites/characters/player_frames.tres", make_player_frames_tres())

    print("[3/3] 敌人动画 SpriteFrames (Tres)...")
    write_file("assets/sprites/enemies/enemy_frames.tres", make_enemy_frames_tres())

    print()
    print("=== 生成完毕! ===")
    print("打开 Godot 编辑器后资源将自动就位.")


if __name__ == "__main__":
    generate_all()
