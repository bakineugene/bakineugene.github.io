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
sudo apt-get install pandoc make rsync

# Clone repository with submodules
git clone --recursive https://github.com/bakineugene/bakineugene.github.io
cd bakineugene.github.io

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

### Project repositories

Set `repository: owner/repo` in the front matter of `src/projects/<id>.md`.
Pandoc adds GitHub and README links to the project page and to the project
menu of each post marked `project: <id>`. Keep the ordered list for posts
and use ordinary links or bullet lists for other resources.

The garland diagrams and PDF are local copies from the revision linked under
the gallery. To refresh them from a reviewed checkout, run the following
from the site root, then update the revision link in `src/projects/garland.md`
and run `make`.

```bash
repo=../attiny13a_new_years_lights
git -C "$repo" rev-parse HEAD
git -C "$repo" archive HEAD docs/schematic.svg docs/breadboard.svg docs/layout.svg docs/layout.pdf |
  tar -x --strip-components=1 -C src/projects/garland
```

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
