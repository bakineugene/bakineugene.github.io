# bakineugene.github.io

Personal homepage and weblog for Eugene Bakin.

## Overview

This is a static site generated from Markdown using Pandoc, with a custom blog system and resume submodule.

## Features

- **Static Site Generation**: Convert Markdown to HTML using Pandoc with custom Lua filters
- **Blog System**: Automated blog post management with YAML frontmatter and automatic index generation
- **Responsive Design**: Custom CSS with CSS variables for theming
- **Resume**: Separate resume submodule with JSON-based data and templating
- **GitHub Pages**: Deployed automatically from the `docs/` directory

## Project Structure

```
bakineugene.github.io/
├── AGENT.md                    # Guide for agents (comprehensive documentation)
├── README.md                   # This file
├── Makefile                    # Build automation
├── style.css                   # Main stylesheet
├── md-to-html-links.lua        # Pandoc Lua filter for link conversion
├── docs/                       # Generated HTML output (GitHub Pages root)
├── scripts/                    # Build automation scripts
├── src/                        # Source Markdown files
└── resume/                     # Resume submodule
```

## Quick Start

### Building the Site

```bash
# Install dependencies (Ubuntu/Debian)
sudo apt-get install pandoc make rsync python3-pil ffmpeg

# Clone repository with submodules
git clone https://github.com/bakineugene/bakineugene.github.io
cd bakineugene.github.io
git submodule update --init resume projects/garland projects/tetris-avr projects/yogapp

# Build the site
make

# The generated site will be in docs/
```

### Adding Content

#### Regular Articles
Create Markdown files in `src/` directory. Use relative `.md` links – they will be automatically converted to `.html` links.

#### Blog Posts
1. Create a directory in `src/blog/` with naming convention `YYYY-MM-DD-Post_Title`
2. Add an `index.md` file with YAML frontmatter:
   ```yaml
   ---
   title: "Post Title"
   date: YYYY-MM-DD
   author: Your Name
   tags: [tag1, tag2]
   summary: "Brief description"
   ---
   ```
3. Run `make` to generate the updated index and HTML files

### Updating Resume
```bash
git submodule update --init resume
make resume-site
```

The submodule tracks its generated HTML. The default `make` target publishes
that HTML and the styles under `docs/resume/`. A checkout without the submodule
uses the committed copy until the next clean build. Initialize the submodule
before running `make clean`.

To change the resume content, edit `resume/data.json` in the submodule and
run `(cd resume && npm ci && node generator.js)` before `make resume-site`.
Commit the generated HTML with the data in the resume repository, then update
the submodule pointer and `docs/resume/` here. The resume template lives in
`resume/index.markup`, and the screen and print styles live in `resume/css/`.
The site copies these generated HTML and CSS files unchanged.

## Blog System

The blog system automatically:
- Scans `src/blog/` directories for posts
- Generates a listing with metadata (title, date, author, tags, summary)
- Inserts the listing into the main index page between `<!-- BLOG_POSTS_START -->` and `<!-- BLOG_POSTS_END -->` markers
- Sorts posts in reverse chronological order (newest first)

### Blog photos and videos

Use normal Markdown images with descriptive alt text. During `make`,
`blog-media.lua` links local JPEGs to the originals and uses Pillow to
generate WebP previews up to 768 × 900 pixels in `docs/blog/`. Commit
these alongside the HTML. Set `MEDIA_PYTHON` to a Python interpreter
with Pillow and WebP support if needed. The first preview loads immediately,
and subsequent photos use native lazy loading. The viewer in `src/photos.js`
supports arrow keys and Escape. Without JavaScript each link opens the JPEG.

To add a video, put the MP4 in the post's `videos/` folder and add a local
Markdown link such as `[Видео · Работа таймера](videos/timer.mp4)`.
Run `make` and commit the original and the generated files. FFmpeg selects
a representative frame from the first 40 frames. The poster lives beside
the published MP4 as `timer.poster.webp`. CSS draws the play button.
The browser requests the video only when the reader follows the link.

A normal `make` reuses existing previews regardless of checkout timestamps.
It creates a preview the first time a post references a new JPEG or MP4.
A clean build regenerates missing previews. If you replace a file under
the same name, refresh its preview explicitly and rebuild the HTML to
update the dimensions.

```sh
/usr/bin/python3 scripts/blog-preview.py --refresh src/blog/2025-07-19-Tetris_C/videos/tetris_hard_19072025.mp4
make -B
```

Run `make video-previews` to regenerate every poster, or
`/usr/bin/python3 scripts/blog-preview.py --videos` for missing posters only.
If FFmpeg is not on PATH, set `FFMPEG` to its executable path or place it in
`.tools/ffmpeg` (ignored by Git).

### Project repositories

Set `repository: owner/repo` in the front matter of `src/projects/<id>.md`.
Pandoc adds GitHub and README links to the project page and to the project
menu of each post marked `project: <id>`. Keep the ordered list for posts
and use ordinary links or bullet lists for other resources.

Add the project as a submodule at `projects/<id>`. Initialize only the
top-level submodules. Nested firmware dependencies may require SSH and
are unnecessary for the site.

Write `SITE.md` in the project repository using GitHub Markdown without a
page title. The site inserts the introduction before the post list and
everything from the first heading into the `project-details` block.
Only `SITE.md` is read from each project. Relative file links (including
schematics and PDFs) open on GitHub on the project's `main` branch.
No project assets are copied into the site.

Publish the project commit first, then commit the updated submodule pointer
and rebuilt `docs/projects/` in this repository.

## Deployment

The site is deployed via GitHub Pages from the `docs/` directory. After building with `make`, commit and push changes to deploy.

## Documentation

For detailed documentation, see [AGENT.md](AGENT.md) which includes:
- Complete project structure
- Build system details
- Blog system implementation
- Common tasks for agents
- File descriptions
- Environment setup

## License

Personal project – not licensed for redistribution.
