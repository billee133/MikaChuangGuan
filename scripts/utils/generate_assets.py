"""
秘卡闯关 - MVP 像素资源自动生成
生成所有需要的占位像素美术资源
"""

from PIL import Image
import os

# 16色调色板 (基于 PICO-8)
PALETTE = {
    "black":    (0,   0,   0),
    "dark_blue":(29,  43,  83),
    "dark_purple":(126, 37, 83),
    "dark_green":(0,   135, 81),
    "brown":    (171, 82,  54),
    "dark_gray":(95,  87,  79),
    "light_gray":(194, 195, 199),
    "white":    (255, 255, 255),
    "red":      (255, 0,   77),
    "orange":   (255, 163, 0),
    "yellow":   (255, 236, 39),
    "green":    (0,   228, 54),
    "blue":     (41,  173, 255),
    "indigo":   (131, 118, 156),
    "pink":     (255, 119, 168),
    "peach":    (255, 204, 170),
}

C = PALETTE

ASSETS_DIR = "D:/Game01/assets"


def save_png(image, path):
    full_path = os.path.join(ASSETS_DIR, path)
    os.makedirs(os.path.dirname(full_path), exist_ok=True)
    image.save(full_path)
    print(f"  Created: {path}")


# ============================
# 1. 角色 - hero_001 (侠盗·零)
# ============================
def make_character_sheet():
    """16x24 角色 Sprite Sheet, 每行一个动作"""
    frames = {
        "idle": 4,
        "walk": 6,
        "jump": 2,
        "attack": 4,
    }
    total_w = sum(frames.values()) * 16
    total_h = len(frames) * 24
    sheet = Image.new("RGBA", (total_w, total_h), (0,0,0,0))
    pixels = sheet.load()

    def set_px(x, y, color, sheet_w=0):
        if 0 <= x < sheet.width and 0 <= y < sheet.height:
            pixels[x, y] = color

    # 画一个站立帧 (偏移到各帧位置)
    def draw_hero_frame(base_x, base_y, frame_type, frame_idx):
        """画一个 16x24 的角色帧"""
        # 身体 (连帽斗篷)
        body_color = C["dark_blue"]
        skin_color = C["peach"]
        boot_color = C["brown"]
        cape_color = C["red"]

        # 头 (兜帽)
        for py in range(0, 10):
            for px in range(3, 13):
                if py < 4:  # 兜帽顶部
                    if 4 < px < 11:
                        set_px(base_x + px, base_y + py, cape_color)
                elif py < 8:  # 脸部
                    if 4 < px < 12:
                        set_px(base_x + px, base_y + py, skin_color)
                else:  # 脖子
                    if 5 < px < 11:
                        set_px(base_x + px, base_y + py, body_color)

        # 眼睛 (白色小点)
        set_px(base_x + 6, base_y + 5, C["white"])
        set_px(base_x + 10, base_y + 5, C["white"])
        set_px(base_x + 6, base_y + 5, C["black"])
        set_px(base_x + 10, base_y + 5, C["black"])
        set_px(base_x + 7, base_y + 5, C["white"])
        set_px(base_x + 11, base_y + 5, C["white"])

        # 身体 (上衣)
        for py in range(10, 18):
            for px in range(4, 12):
                set_px(base_x + px, base_y + py, body_color)

        # 披风 (在身体后方飘动)
        if frame_type == "walk" and frame_idx % 2 == 0:
            offset = 1
        elif frame_type == "walk":
            offset = -1
        else:
            offset = 0

        for py in range(8, 18):
            for px in range(1, 5):
                set_px(base_x + px + offset, base_y + py, cape_color)

        # 腿
        leg_offset = 0
        if frame_type == "walk":
            leg_offset = [-1, 1][frame_idx % 2]

        for py in range(18, 24):
            set_px(base_x + 5 + leg_offset, base_y + py, boot_color)
            set_px(base_x + 10 - leg_offset, base_y + py, boot_color)

        # 手臂 (攻击时前伸)
        if frame_type == "attack":
            # 攻击手臂前伸
            for px in range(12, 16):
                set_px(base_x + px, base_y + 12, skin_color)
            # 匕首
            if frame_idx > 1:
                for px in range(16, 18):
                    for py in range(11, 14):
                        set_px(base_x + px, base_y + py, C["light_gray"])
        else:
            # 正常手臂
            for py in range(12, 16):
                set_px(base_x + 3, base_y + py, skin_color)
                set_px(base_x + 12, base_y + py, skin_color)

        # 跳跃帧 - 腿收起
        if frame_type == "jump":
            for py in range(18, 22):
                for px in range(4, 12):
                    set_px(base_x + px, base_y + py, boot_color)

    # 绘制每一帧
    x_offset = 0
    for action, count in frames.items():
        for i in range(count):
            draw_hero_frame(x_offset + i * 16, 0 if action == "idle" else
                            (24 * list(frames.keys()).index(action)), action, i)
        x_offset += count * 16

    return sheet


# ============================
# 2. 图块集 (Tileset) 16x16
# ============================
def make_tileset():
    """8x8 网格 = 128x128, 每个图块 16x16"""
    tileset = Image.new("RGBA", (128, 128), (0,0,0,0))
    pixels = tileset.load()

    # 地面_土 (0,0)
    for y in range(16):
        for x in range(16):
            if y < 3:
                pixels[x, y] = C["green"] if x % 4 < 2 else C["dark_green"]
            elif y == 3:
                pixels[x, y] = C["brown"]
            else:
                pixels[x, y] = C["brown"] if (x + y) % 4 else C["dark_gray"]

    # 地面_草 (0,1) 偏移 16x
    for y in range(16):
        for x in range(16):
            if y < 4:
                pixels[x + 16, y] = C["green"] if x % 3 else C["yellow"]
            elif y < 6:
                pixels[x + 16, y] = C["dark_green"]
            else:
                pixels[x + 16, y] = C["brown"] if (x + y) % 4 else C["dark_gray"]

    # 地面_石 (0,2) 偏移 32x
    for y in range(16):
        for x in range(16):
            pixels[x + 32, y] = C["dark_gray"] if (x + y) % 3 else C["light_gray"]

    # 墙壁 (1,0) 偏移 0y+16
    for y in range(16):
        for x in range(16):
            pixels[x, y + 16] = C["dark_gray"] if x % 4 < 2 else C["light_gray"] if x % 4 == 2 else C["dark_blue"]

    # 平台_木 (1,1)
    for y in range(16):
        for x in range(16):
            if y < 2 or y >= 14:
                pixels[x + 16, y + 16] = C["brown"]
            elif y < 4 or y >= 12:
                pixels[x + 16, y + 16] = C["brown"] if x % 4 else C["dark_gray"]
            else:
                pixels[x + 16, y + 16] = C["brown"] if (x + y) % 4 else C["brown"]

    # 平台_铁 (1,2)
    for y in range(16):
        for x in range(16):
            if y < 2 or y >= 14:
                pixels[x + 32, y + 16] = C["light_gray"]
            else:
                pixels[x + 32, y + 16] = C["dark_gray"] if (x + y) % 4 else C["light_gray"]

    # 尖刺 (2,0)
    for y in range(16):
        for x in range(16):
            if y > 12:
                pixels[x, y + 32] = C["dark_gray"]
            elif y > 8:
                spike = (x % 4) < 2
                if spike:
                    pixels[x, y + 32] = C["red"] if y > 10 else C["orange"]
                else:
                    pixels[x, y + 32] = (0,0,0,0)
            else:
                pixels[x, y + 32] = (0,0,0,0)

    # 旗帜 (2,1)
    for y in range(16):
        for x in range(16):
            if x < 2:
                pixels[x + 16, y + 32] = C["brown"]  # 旗杆
            elif x < 12 and y < 10:
                pixels[x + 16, y + 32] = C["red"] if (x + y) % 2 else C["orange"]
            else:
                pixels[x + 16, y + 32] = (0,0,0,0)

    # 宝箱 (2,2)
    for y in range(16):
        for x in range(16):
            if y < 3 or y >= 13:
                pixels[x + 32, y + 32] = C["brown"]  # 边框
            elif y < 6:
                pixels[x + 32, y + 32] = C["yellow"] if (x + y) % 2 else C["orange"]  # 金子
            elif y < 12:
                if x < 2 or x >= 14:
                    pixels[x + 32, y + 32] = C["brown"]
                else:
                    pixels[x + 32, y + 32] = C["brown"] if (x + y) % 4 else C["dark_gray"]
            else:
                if x < 2 or x >= 14:
                    pixels[x + 32, y + 32] = C["brown"]

    return tileset


# ============================
# 3. 敌人
# ============================
def make_enemies():
    """敌人 Sprite Sheet"""
    enemies = {
        "slime": (16, 16, 4),
        "bat": (16, 16, 4),
        "mushroom": (16, 24, 4),
    }

    total_w = sum(h * frames for _, h, frames in enemies.values())
    max_h = max(h for _, h, _ in enemies.values())
    sheet = Image.new("RGBA", (total_w, max_h), (0,0,0,0))
    pixels = sheet.load()

    def set_px(x, y, color):
        if 0 <= x < sheet.width and 0 <= y < sheet.height:
            pixels[x, y] = color

    # 史莱姆
    ox = 0
    for frame in range(4):
        bounce = 0 if frame % 2 == 0 else -1
        for y in range(16):
            for x in range(16):
                dx, dy = x - 8, y - 8 + bounce
                if dx*dx + dy*dy < 40 and dy > -6:
                    if dy > 2:
                        set_px(ox + x, y, C["green"])
                    else:
                        set_px(ox + x, y, C["dark_green"] if (x+y)%2 else C["green"])
        # 眼睛
        set_px(ox + 5, 6 + bounce, C["white"])
        set_px(ox + 10, 6 + bounce, C["white"])
        set_px(ox + 6, 6 + bounce, C["black"])
        set_px(ox + 11, 6 + bounce, C["black"])
        ox += 16

    # 蝙蝠
    for frame in range(4):
        wing_up = frame % 2 == 0
        for y in range(16):
            for x in range(16):
                if y < 6:
                    set_px(ox + x, y, (0,0,0,0))
                elif y < 10:
                    if 4 < x < 12:
                        set_px(ox + x, y, C["dark_purple"])
                else:
                    if wing_up:
                        if abs(x - 4) < 3 or abs(x - 12) < 3:
                            set_px(ox + x, y, C["dark_purple"])
                    else:
                        if abs(x - 8) > 3:
                            set_px(ox + x, y, C["dark_purple"])
        # 眼睛
        set_px(ox + 6, 7, C["red"])
        set_px(ox + 10, 7, C["red"])
        ox += 16

    # 蘑菇人
    for frame in range(4):
        for y in range(24):
            for x in range(16):
                if y < 10:  # 蘑菇帽子
                    dx = abs(x - 8)
                    if dx < 7 and y < 8 - dx:
                        if y < 3:
                            set_px(ox + x, y, C["red"])
                        else:
                            set_px(ox + x, y, C["red"] if (x+y)%2 else C["pink"])
                elif y < 14:  # 脸
                    if 4 < x < 12:
                        set_px(ox + x, y, C["peach"])
                elif y < 18:  # 身体
                    if 4 < x < 12:
                        set_px(ox + x, y, C["peach"])
                else:  # 腿
                    if x == 5 or x == 10:
                        set_px(ox + x, y, C["brown"])
        # 眼睛
        set_px(ox + 5, 12, C["black"])
        set_px(ox + 11, 12, C["black"])
        # 嘴巴
        set_px(ox + 8, 13, C["black"])
        ox += 16

    return sheet


# ============================
# 4. 卡牌模板
# ============================
def make_card_templates():
    """48x72 卡牌模板, 每行一个稀有度"""
    rarities = ["N", "R", "SR", "SSR", "UR"]
    colors = [
        C["light_gray"],
        C["blue"],
        C["indigo"],
        C["orange"],
        C["pink"],
    ]
    card_w, card_h = 48, 72
    sheet = Image.new("RGBA", (card_w * len(rarities), card_h), (0,0,0,0))
    pixels = sheet.load()

    def set_px(x, y, color):
        if 0 <= x < sheet.width and 0 <= y < sheet.height:
            pixels[x, y] = color

    for ri, rarity in enumerate(rarities):
        ox = ri * card_w
        border_color = colors[ri]

        # 背景
        for y in range(card_h):
            for x in range(card_w):
                set_px(ox + x, y, C["dark_gray"])

        # 边框 (2px)
        for y in range(card_h):
            for x in range(card_w):
                if x < 3 or x >= card_w - 3 or y < 3 or y >= card_h - 3:
                    set_px(ox + x, y, border_color)

        # 稀有度标记
        for y in range(8, 12):
            for x in range(18, 30):
                set_px(ox + x, y, border_color)

        # 卡面中间区域 (浅色)
        for y in range(16, 52):
            for x in range(6, 42):
                shade = 255 - (y - 16) * 2
                shade = max(100, min(200, shade))
                set_px(ox + x, y, (shade, shade, shade, 255))

        # 底部文字条
        for y in range(56, 68):
            for x in range(6, 42):
                set_px(ox + x, y, C["dark_blue"])

    return sheet


# ============================
# 5. UI 元素
# ============================
def make_ui_elements():
    """UI Sprite Sheet: 按钮, 图标, 边框"""
    items = {
        "button_primary": (96, 32),
        "button_secondary": (96, 32),
        "icon_coin": (16, 16),
        "icon_diamond": (16, 16),
        "icon_score": (16, 16),
        "icon_star": (16, 16),
        "icon_hp": (16, 16),
        "frame": (960, 540),
    }
    total_h = sum(h for _, h in items.values())
    sheet = Image.new("RGBA", (960, total_h), (0,0,0,0))
    pixels = sheet.load()

    def set_px(x, y, color):
        if 0 <= x < sheet.width and 0 <= y < sheet.height:
            pixels[x, y] = color

    yoff = 0
    # 主按钮
    for y in range(32):
        for x in range(96):
            if x < 3 or x >= 93 or y < 3 or y >= 29:
                set_px(x, yoff + y, C["dark_blue"])
            else:
                shade = C["blue"]
                set_px(x, yoff + y, shade if y < 16 else C["dark_blue"])
    yoff += 32

    # 次按钮
    for y in range(32):
        for x in range(96):
            if x < 3 or x >= 93 or y < 3 or y >= 29:
                set_px(x, yoff + y, C["dark_gray"])
            else:
                set_px(x, yoff + y, C["light_gray"] if y < 16 else C["dark_gray"])
    yoff += 32

    # 金币图标
    for y in range(16):
        for x in range(16):
            dx, dy = x - 8, y - 8
            if dx*dx + dy*dy < 36:
                set_px(x, yoff + y, C["yellow"] if dy > -2 else C["orange"])
    yoff += 16

    # 钻石图标
    for y in range(16):
        for x in range(16):
            dx, dy = abs(x - 8), abs(y - 8)
            if dy < 8 - dx and dy < 8:
                set_px(x, yoff + y, C["blue"] if dy < 4 else C["indigo"])
    yoff += 16

    # 积分图标
    for y in range(16):
        for x in range(16):
            dx, dy = x - 8, y - 8
            r = dx*dx + dy*dy
            if r < 36 and r > 9:
                set_px(x, yoff + y, C["orange"])
    yoff += 16

    # 星星图标
    for y in range(16):
        for x in range(16):
            dx, dy = x - 8, y - 8
            if abs(dy) < 2 and abs(dx) < 7:
                set_px(x, yoff + y, C["yellow"])
            elif y < 6 and abs(dx) < 2:
                set_px(x, yoff + y, C["yellow"])
    yoff += 16

    # HP 图标
    for y in range(16):
        for x in range(16):
            dx, dy = x - 8, y - 7
            if dy < 0:
                r = 6 - abs(dx) * 0.5
                if dy > -r:
                    set_px(x, yoff + y, C["red"])
            elif dx*dx + dy*dy / 2 < 16:
                set_px(x, yoff + y, C["red"])
    yoff += 16

    return sheet


# ============================
# 6. 特效 (FX)
# ============================
def make_fx():
    """特效 Sprite Sheet: 火花, 命中, 金币拾取"""
    fx = {
        "sparkle": (16, 16, 6),
        "hit": (24, 24, 4),
        "coin_get": (16, 16, 4),
    }
    total_w = sum(w * f for w, _, f in fx.values())
    max_h = max(h for _, h, _ in fx.values())
    sheet = Image.new("RGBA", (total_w, max_h), (0,0,0,0))
    pixels = sheet.load()

    def set_px(x, y, color):
        if 0 <= x < sheet.width and 0 <= y < sheet.height:
            pixels[x, y] = color

    ox = 0
    # 火花
    for frame in range(6):
        cx, cy = ox + 8, 8
        for y in range(16):
            for x in range(16):
                dx, dy = x - 8, y - 8
                dist = (dx*dx + dy*dy) ** 0.5
                if abs(dist - frame) < 1.5 or abs(dist - frame + 3) < 1.5:
                    set_px(ox + x, y, C["yellow"] if frame % 2 else C["white"])
        ox += 16

    # 命中特效
    for frame in range(4):
        size = 6 + frame * 3
        for y in range(24):
            for x in range(24):
                dx, dy = x - 12, y - 12
                dist = (dx*dx + dy*dy) ** 0.5
                if abs(dist - size) < 1.5:
                    set_px(ox + x, y, C["red"] if frame < 2 else C["orange"])
        ox += 24

    # 金币拾取
    for frame in range(4):
        for y in range(16):
            for x in range(16):
                dx, dy = x - 8, y - 8 + frame * 2
                if dx*dx + dy*dy < 25:
                    set_px(ox + x, y, C["yellow"])
        ox += 16

    return sheet


# ============================
# 7. Logo/Icon
# ============================
def make_icon():
    """游戏图标 64x64"""
    icon = Image.new("RGBA", (64, 64), (0,0,0,0))
    pixels = icon.load()
    for y in range(64):
        for x in range(64):
            dx, dy = x - 32, y - 32
            dist = (dx*dx + dy*dy) ** 0.5
            if dist < 30:
                if dist < 28:
                    if (x + y) % 8 < 4:
                        pixels[x, y] = C["dark_blue"]
                    else:
                        pixels[x, y] = C["blue"]
                if dist < 18:
                    if (x + y) % 6 < 3:
                        pixels[x, y] = C["yellow"]
                    else:
                        pixels[x, y] = C["yellow"]
                if dist < 8:
                    pixels[x, y] = C["white"]
            # 边框
            if 28 < dist < 31:
                pixels[x, y] = C["light_gray"]
    return icon


# ============================
# 主生成逻辑
# ============================
def main():
    print("=== 秘卡闯关 - 像素资源生成 ===")
    print()

    print("[1/7] 角色 Sprite Sheet...")
    sheet = make_character_sheet()
    save_png(sheet, "sprites/characters/hero_001_sheet.png")

    print("[2/7] 图块集...")
    tileset = make_tileset()
    save_png(tileset, "sprites/tilesets/tileset_forest.png")

    print("[3/7] 敌人...")
    enemies = make_enemies()
    save_png(enemies, "sprites/enemies/enemies_sheet.png")

    print("[4/7] 卡牌模板...")
    cards = make_card_templates()
    save_png(cards, "sprites/cards/card_templates.png")

    print("[5/7] UI 元素...")
    ui = make_ui_elements()
    save_png(ui, "sprites/ui/ui_elements.png")

    print("[6/7] 特效...")
    fx = make_fx()
    save_png(fx, "sprites/fx/fx_sheet.png")

    print("[7/7] 游戏图标...")
    icon = make_icon()
    save_png(icon, "sprites/ui/icon.png")

    print()
    print("=== 全部生成完毕! ===")
    print(f"输出目录: {ASSETS_DIR}/sprites/")


if __name__ == "__main__":
    main()
