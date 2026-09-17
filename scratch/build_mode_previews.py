import os
import random
from PIL import Image, ImageDraw, ImageFilter

W, H = 320, 180
os.makedirs("Graphics/UI", exist_ok=True)

def create_stars(draw, count=40):
    random.seed(42)
    for _ in range(count):
        x = random.randint(4, W - 5)
        y = random.randint(4, H - 5)
        r = random.choice([1, 1, 2])
        brightness = random.randint(140, 255)
        draw.ellipse([x, y, x + r, y + r], fill=(brightness, brightness, 255, 230))

# 1. ENDLESS MODE (Matching Image 3 Drawing!)
def build_endless():
    im = Image.new("RGBA", (W, H), (38, 26, 58, 255))
    draw = ImageDraw.Draw(im)
    create_stars(draw, 45)
    
    # Meteors
    meteor_path = "Graphics/PNG/Meteors/meteorBrown_med1.png"
    if os.path.exists(meteor_path):
        m = Image.open(meteor_path).convert("RGBA")
        m1 = m.resize((int(m.width * 0.7), int(m.height * 0.7))).rotate(25, expand=True)
        m2 = m.resize((int(m.width * 0.55), int(m.height * 0.55))).rotate(110, expand=True)
        m3 = m.resize((int(m.width * 0.65), int(m.height * 0.65))).rotate(-45, expand=True)
        im.paste(m1, (50, 40), m1)
        im.paste(m2, (75, 110), m2)
        im.paste(m3, (215, 65), m3)
        
    # Lasers
    laser_path = "Graphics/PNG/Lasers/laserRed01.png"
    if os.path.exists(laser_path):
        l = Image.open(laser_path).convert("RGBA")
        l_scaled = l.resize((int(l.width * 0.65), int(l.height * 0.65)))
        im.paste(l_scaled, (148, 55), l_scaled)
        im.paste(l_scaled, (164, 55), l_scaled)
        
    # Orange ship in center
    ship_path = "Graphics/PNG/playerShip1_orange.png"
    if os.path.exists(ship_path):
        s = Image.open(ship_path).convert("RGBA")
        s_scaled = s.resize((int(s.width * 0.55), int(s.height * 0.55)))
        im.paste(s_scaled, (160 - s_scaled.width // 2, 105), s_scaled)
        
    im.save("Graphics/UI/preview_endless_mode.png")
    print("Saved Graphics/UI/preview_endless_mode.png")

# 2. STORY MODE
def build_story():
    im = Image.new("RGBA", (W, H), (14, 18, 36, 255))
    draw = ImageDraw.Draw(im)
    
    # Nebula glow
    nebula = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    n_draw = ImageDraw.Draw(nebula)
    n_draw.ellipse([60, 20, 260, 160], fill=(55, 35, 110, 120))
    n_draw.ellipse([100, 30, 220, 130], fill=(25, 75, 140, 100))
    nebula = nebula.filter(ImageFilter.GaussianBlur(15))
    im = Image.alpha_composite(im, nebula)
    draw = ImageDraw.Draw(im)
    create_stars(draw, 50)
    
    # Warp Beacon Ring
    draw.ellipse([130, 25, 190, 85], outline=(80, 210, 255, 180), width=2)
    draw.ellipse([140, 35, 180, 75], outline=(150, 100, 255, 140), width=1)
    
    # Enemy scout in distance
    enemy_path = "Graphics/PNG/Enemies/enemyBlack1.png"
    if os.path.exists(enemy_path):
        e = Image.open(enemy_path).convert("RGBA").rotate(180)
        e_scaled = e.resize((int(e.width * 0.4), int(e.height * 0.4)))
        im.paste(e_scaled, (160 - e_scaled.width // 2, 45), e_scaled)
        
    # Blue story ship
    ship_path = "Graphics/PNG/playerShip1_blue.png"
    if os.path.exists(ship_path):
        s = Image.open(ship_path).convert("RGBA")
        s_scaled = s.resize((int(s.width * 0.55), int(s.height * 0.55)))
        im.paste(s_scaled, (160 - s_scaled.width // 2, 105), s_scaled)
        
    im.save("Graphics/UI/preview_story_mode.png")
    print("Saved Graphics/UI/preview_story_mode.png")

# 3. MULTIPLAYER MODE
def build_multiplayer():
    im = Image.new("RGBA", (W, H), (10, 16, 32, 255))
    draw = ImageDraw.Draw(im)
    
    # Subtle tactical grid
    for x in range(32, W, 32):
        draw.line([(x, 0), (x, H)], fill=(30, 48, 80, 70), width=1)
    for y in range(30, H, 30):
        draw.line([(0, y), (W, y)], fill=(30, 48, 80, 70), width=1)
        
    create_stars(draw, 25)
    
    # Central Quantum Flag Zone
    draw.ellipse([120, 50, 200, 130], outline=(60, 180, 255, 160), width=2)
    draw.ellipse([135, 65, 185, 115], fill=(20, 80, 140, 60))
    
    # Central Flag Icon
    flag_glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    fg_draw = ImageDraw.Draw(flag_glow)
    fg_draw.ellipse([148, 78, 172, 102], fill=(255, 215, 60, 200))
    flag_glow = flag_glow.filter(ImageFilter.GaussianBlur(6))
    im = Image.alpha_composite(im, flag_glow)
    draw = ImageDraw.Draw(im)
    draw.ellipse([152, 82, 168, 98], fill=(255, 235, 120, 255), outline=(255, 255, 255, 255), width=2)
    
    # Red Wing Fighter (Top Left)
    red_path = "Graphics/PNG/playerShip1_red.png"
    if os.path.exists(red_path):
        r = Image.open(red_path).convert("RGBA").rotate(-25, expand=True)
        r_scaled = r.resize((int(r.width * 0.48), int(r.height * 0.48)))
        im.paste(r_scaled, (55, 45), r_scaled)
        
    # Blue Wing Fighter (Bottom Right)
    blue_path = "Graphics/PNG/playerShip1_blue.png"
    if os.path.exists(blue_path):
        b = Image.open(blue_path).convert("RGBA").rotate(155, expand=True)
        b_scaled = b.resize((int(b.width * 0.48), int(b.height * 0.48)))
        im.paste(b_scaled, (215, 85), b_scaled)
        
    im.save("Graphics/UI/preview_multiplayer_mode.png")
    print("Saved Graphics/UI/preview_multiplayer_mode.png")

# 4. PRACTICE MODE (Flight Academy & Target Simulation)
def build_practice():
    im = Image.new("RGBA", (W, H), (12, 22, 34, 255))
    draw = ImageDraw.Draw(im)
    
    # Tactical Flight Grid
    for x in range(32, W, 32):
        draw.line([(x, 0), (x, H)], fill=(24, 52, 76, 60), width=1)
    for y in range(30, H, 30):
        draw.line([(0, y), (W, y)], fill=(24, 52, 76, 60), width=1)
        
    create_stars(draw, 30)
    
    # Target Range Reticle & Calibration Rings (Top Center)
    reticle_center = (160, 52)
    draw.ellipse([reticle_center[0] - 32, reticle_center[1] - 32, reticle_center[0] + 32, reticle_center[1] + 32], outline=(255, 180, 40, 140), width=1)
    draw.ellipse([reticle_center[0] - 20, reticle_center[1] - 20, reticle_center[0] + 20, reticle_center[1] + 20], outline=(255, 210, 60, 200), width=2)
    draw.ellipse([reticle_center[0] - 8, reticle_center[1] - 8, reticle_center[0] + 8, reticle_center[1] + 8], fill=(255, 230, 80, 180))
    # Crosshairs
    draw.line([(reticle_center[0] - 40, reticle_center[1]), (reticle_center[0] - 12, reticle_center[1])], fill=(255, 200, 50, 180), width=2)
    draw.line([(reticle_center[0] + 12, reticle_center[1]), (reticle_center[0] + 40, reticle_center[1])], fill=(255, 200, 50, 180), width=2)
    draw.line([(reticle_center[0], reticle_center[1] - 40), (reticle_center[0], reticle_center[1] - 12)], fill=(255, 200, 50, 180), width=2)
    draw.line([(reticle_center[0], reticle_center[1] + 12), (reticle_center[0], reticle_center[1] + 40)], fill=(255, 200, 50, 180), width=2)
    
    # Training Target / Drone
    drone_path = "Graphics/PNG/ufoBlue.png"
    if os.path.exists(drone_path):
        d = Image.open(drone_path).convert("RGBA")
        d_scaled = d.resize((int(d.width * 0.45), int(d.height * 0.45)))
        im.paste(d_scaled, (reticle_center[0] - d_scaled.width // 2, reticle_center[1] - d_scaled.height // 2), d_scaled)
        
    # Green Cadet Starfighter (Bottom Center)
    green_path = "Graphics/PNG/playerShip1_green.png"
    if os.path.exists(green_path):
        g = Image.open(green_path).convert("RGBA")
        g_scaled = g.resize((int(g.width * 0.52), int(g.height * 0.52)))
        im.paste(g_scaled, (160 - g_scaled.width // 2, 110), g_scaled)
        
    # Laser bolts firing upward towards target
    laser_path = "Graphics/PNG/Lasers/laserGreen01.png"
    if os.path.exists(laser_path):
        l = Image.open(laser_path).convert("RGBA")
        l_scaled = l.resize((int(l.width * 0.55), int(l.height * 0.55)))
        im.paste(l_scaled, (150, 78), l_scaled)
        im.paste(l_scaled, (164, 78), l_scaled)
        
    im.save("Graphics/UI/preview_practice_mode.png")
    print("Saved Graphics/UI/preview_practice_mode.png")

if __name__ == "__main__":
    build_endless()
    build_story()
    build_multiplayer()
    build_practice()
