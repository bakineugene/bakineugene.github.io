# Include the generated homepage even before src/index.md exists on a clean build.
SRC_MD := src/index.md $(shell find src -type f -name "*.md" ! -name "*.template.md" ! -path src/index.md)

# Map to docs
OUT_HTML = $(patsubst src/%.md,docs/%.html,$(SRC_MD))

CSS_SRC := style.css
CSS_DST := docs/style.css

SYNTAX_CSS := docs/syntax.css
# Keep Pandoc's highlighted spans, but omit its inline token styles.
PANDOC_CSS := -V highlighting-css= --css=/syntax.css --css=/style.css

# Site root URL for absolute navigation links
# Can be overridden via environment variable: SITE_ROOT_URL=https://bakineugene.github.io/
# Default is empty, which will use the default in add-navigation.lua
SITE_ROOT_URL ?=

# Build Pandoc variable argument if SITE_ROOT_URL is set
ifneq ($(SITE_ROOT_URL),)
  PANDOC_SITE_ROOT_VAR = --variable site-root-url=$(SITE_ROOT_URL)
else
  PANDOC_SITE_ROOT_VAR =
endif

# Blog-related variables
BLOG_DIR := src/blog
BLOG_INDEX_TEMPLATE := src/index.template.md
BLOG_INDEX_OUTPUT := src/index.md
GENERATOR_SCRIPT := scripts/generate-blog-index.py

# Default target
all: $(CSS_DST) $(BLOG_INDEX_OUTPUT) $(OUT_HTML) media-copy resume-site

# Generate blog index before building
INSERT_SCRIPT := scripts/insert_blog_listing.py
$(BLOG_INDEX_OUTPUT): $(BLOG_INDEX_TEMPLATE) $(GENERATOR_SCRIPT) $(INSERT_SCRIPT) $(wildcard src/blog/*/index.md)
	@echo "Generating blog index..."
	@mkdir -p scripts
	@mkdir -p $(BLOG_DIR)
	python3 $(GENERATOR_SCRIPT) > $(BLOG_INDEX_OUTPUT).tmp
	python3 $(INSERT_SCRIPT) $(BLOG_INDEX_TEMPLATE) $(BLOG_INDEX_OUTPUT).tmp $(BLOG_INDEX_OUTPUT)
	@rm -f $(BLOG_INDEX_OUTPUT).tmp
	@touch $(BLOG_INDEX_OUTPUT)  # Ensure timestamp is updated

# Copy CSS once
$(CSS_DST): $(CSS_SRC)
	@mkdir -p docs
	cp $(CSS_SRC) $(CSS_DST)

# A fenced block makes Pandoc populate the highlighting-css template variable.
$(SYNTAX_CSS): scripts/highlighting.html Makefile
	@mkdir -p docs
	@printf '%s\n' '~~~c' 'int x;' '~~~' | pandoc -f markdown -t html5 -M title=syntax --template=$< -o $@.tmp
	@test -s $@.tmp && mv $@.tmp $@

# Re-read the checked-out project descriptions and assets even after a revision change.
PROJECT_PAGES := $(patsubst src/%.md,docs/%.html,$(wildcard src/projects/*.md))
.PHONY: force-projects
$(PROJECT_PAGES): force-projects
$(PROJECT_PAGES): PROJECT_FILTER = --lua-filter=project.lua

# The system Python on Debian includes python3-pil even inside a virtualenv.
export MEDIA_PYTHON ?= $(if $(wildcard /usr/bin/python3),/usr/bin/python3,python3)
docs/blog/%/index.html: MEDIA_FILTER = --lua-filter=blog-media.lua
BLOG_MEDIA := $(shell find src/blog -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.mp4' \) | sed 's/ /\\ /g')
$(filter docs/blog/%,$(OUT_HTML)): blog-media.lua scripts/blog-preview.py $(BLOG_MEDIA)

.PHONY: video-previews
video-previews:
	$(MEDIA_PYTHON) scripts/blog-preview.py --videos --force

# Convert markdown to HTML (including the generated homepage).
docs/%.html: src/%.md Makefile md-to-html-links.lua add-navigation.lua series.lua src/topics/index.md $(wildcard src/series/*.md src/projects/*.md) | $(CSS_DST) $(SYNTAX_CSS)
	@mkdir -p $(dir $@)
	pandoc $< -o $@ -s $(PANDOC_CSS) --lua-filter=md-to-html-links.lua $(PROJECT_FILTER) $(MEDIA_FILTER) --lua-filter=series.lua --lua-filter=add-navigation.lua $(PANDOC_SITE_ROOT_VAR)

# The submodule already tracks the generated resume. Keep ordinary builds offline.
resume-site:
	@if test -f resume/index.html; then \
		mkdir -p docs/resume/css && \
		cp resume/index.html docs/resume/ && \
		cp resume/css/main.css resume/css/site.css docs/resume/css/; \
	elif test -f docs/resume/index.html && test -f docs/resume/css/main.css && test -f docs/resume/css/site.css; then \
		echo "Using committed resume. To refresh, run git submodule update --init resume"; \
	else \
		echo "Missing resume. Run git submodule update --init resume" >&2; exit 1; \
	fi

# Copy media files (images, videos, audio, etc.) preserving directory structure
media-copy:
	rsync -av --exclude='*.md' --exclude='*.md.tmp' src/ docs/

# Clean
clean:
	rm -rf docs
	rm -f $(BLOG_INDEX_OUTPUT)

.PHONY: all clean media-copy resume-site
