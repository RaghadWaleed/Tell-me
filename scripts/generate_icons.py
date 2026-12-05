import os
from PIL import Image

def generate_icons():
    logo_path = os.path.join('assets', 'images', 'logo.png')
    if not os.path.exists(logo_path):
        print(f"File not found: {logo_path}")
        return

    img = Image.open(logo_path).convert("RGBA")

    # Android mipmap icons
    android_res = os.path.join('android', 'app', 'src', 'main', 'res')
    android_sizes = {
        'mipmap-mdpi': 48,
        'mipmap-hdpi': 72,
        'mipmap-xhdpi': 96,
        'mipmap-xxhdpi': 144,
        'mipmap-xxxhdpi': 192,
    }

    for folder, size in android_sizes.items():
        folder_path = os.path.join(android_res, folder)
        os.makedirs(folder_path, exist_ok=True)
        out_path = os.path.join(folder_path, 'ic_launcher.png')
        resized = img.resize((size, size), Image.Resampling.LANCZOS)
        resized.save(out_path, format="PNG")
        print(f"Generated Android icon: {out_path} ({size}x{size})")

    # Web icons
    web_dir = 'web'
    web_icons_dir = os.path.join(web_dir, 'icons')
    os.makedirs(web_icons_dir, exist_ok=True)

    web_sizes = {
        os.path.join(web_dir, 'favicon.png'): 64,
        os.path.join(web_icons_dir, 'Icon-192.png'): 192,
        os.path.join(web_icons_dir, 'Icon-512.png'): 512,
        os.path.join(web_icons_dir, 'Icon-maskable-192.png'): 192,
        os.path.join(web_icons_dir, 'Icon-maskable-512.png'): 512,
    }

    for path, size in web_sizes.items():
        resized = img.resize((size, size), Image.Resampling.LANCZOS)
        resized.save(path, format="PNG")
        print(f"Generated Web icon: {path} ({size}x{size})")

    print("All icons successfully generated!")

if __name__ == '__main__':
    generate_icons()
