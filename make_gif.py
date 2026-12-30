"""撮った画面を GIF か WebP にする (1 枚なら静止画)。 使い方: python -I make_gif.py <画面のフォルダ> <出力> <幅> <1 枚の ms>"""
import glob, os, sys
from PIL import Image


def main():
    folder, out, width, delay = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
    files = sorted(glob.glob(os.path.join(folder, "f*.png")))
    if not files:
        raise SystemExit("画面がありません。")
    frames = []
    for f in files:
        image = Image.open(f).convert("RGB")
        frames.append(image.resize((width, round(image.height * width / image.width)), Image.LANCZOS))
    os.makedirs(os.path.dirname(out) or ".", exist_ok=True)
    if len(frames) == 1:
        frames[0].save(out)
    elif out.lower().endswith(".webp"):
        frames[0].save(out, save_all=True, append_images=frames[1:], duration=delay, loop=0, quality=75, method=4)
    else:
        # 色は全体の見本から 1 組にそろえる (枚ごとに変えると、床がちらつく)。
        sample = frames[:: max(1, len(frames) // 8)]
        sheet = Image.new("RGB", (width, sample[0].height * len(sample)))
        for i, frame in enumerate(sample):
            sheet.paste(frame, (0, i * sample[0].height))
        palette = sheet.quantize(colors=255)
        frames = [f.quantize(palette=palette, dither=Image.Dither.NONE) for f in frames]
        frames[0].save(out, save_all=True, append_images=frames[1:], duration=delay, loop=0, optimize=True)
    print("%d 枚、%.1f MB: %s" % (len(files), os.path.getsize(out) / 1e6, out))


main()
