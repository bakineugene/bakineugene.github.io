"""Generate missing previews for Pandoc or explicitly refresh existing ones."""
import argparse
from io import BytesIO
import os
from pathlib import Path
import shutil
import subprocess
from urllib.parse import unquote

from PIL import Image, ImageOps

BLOG = Path("src/blog").resolve()


def video_frame(path):
    # Pick a representative frame even if the opening frame is black.
    ffmpeg = os.environ.get("FFMPEG") or shutil.which("ffmpeg") or ".tools/ffmpeg"
    if not shutil.which(ffmpeg):
        sys.exit("Install FFmpeg or set FFMPEG to its executable path.")
    frame = subprocess.check_output([
        ffmpeg, "-v", "error", "-nostdin",
        "-i", str(path), "-an", "-vf",
        # WebP uses square pixels. Fit the display aspect ratio, including MP4 SAR.
        "scale='round(min(768,720*dar))':'round(min(720,768/dar))',"
        "setsar=1,thumbnail=40",
        "-frames:v", "1", "-f", "image2pipe", "-vcodec", "png", "-"
    ])
    return Image.open(BytesIO(frame))


def generate(original, force=False):
    relative = original.relative_to(BLOG)
    video = original.suffix.lower() == ".mp4"
    suffix = ".poster.webp" if video else ".preview.webp"
    preview = Path("docs/blog") / relative.with_suffix(suffix)
    # Previews are committed. Checkout timestamps do not indicate changed media.
    if force or not preview.is_file():
        preview.parent.mkdir(parents=True, exist_ok=True)
        with video_frame(original) if video else Image.open(original) as image:
            thumb = ImageOps.exif_transpose(image)
            thumb.thumbnail((768, 900), Image.Resampling.LANCZOS)
            thumb.save(preview, quality=84)
    if not video and preview.stat().st_size >= original.stat().st_size:
        return original, original.suffix
    return preview, suffix


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--videos", action="store_true", help="scan src/blog for MP4s")
    mode.add_argument("--refresh", type=Path, help="regenerate one source JPEG or MP4")
    mode.add_argument("--page", nargs=2, metavar=("MARKDOWN", "URL"))
    parser.add_argument("--force", action="store_true", help="replace existing previews")
    args = parser.parse_args()
    if args.refresh:
        if args.refresh.suffix.lower() not in {".jpg", ".jpeg", ".mp4"}:
            parser.error("--refresh expects a JPEG or MP4 in src/blog")
        print(generate(args.refresh.resolve(), force=True)[0])
    elif args.videos:
        for path in sorted(BLOG.rglob("*")):
            if path.suffix.lower() == ".mp4" and path.is_file():
                print(generate(path, args.force)[0])
    else:
        page, url = args.page
        original = (Path(page).parent / unquote(url)).resolve()
        preview, suffix = generate(original, args.force)
        with Image.open(preview) as image:
            print(image.width, image.height, url.rsplit(".", 1)[0] + suffix)


if __name__ == "__main__":
    main()
