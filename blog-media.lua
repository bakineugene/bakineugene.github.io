local function local_file(url, pattern)
  return not url:match("^[/#]") and not url:match("^%a+:") and url:lower():match(pattern)
end

function Pandoc(doc)
  local page = PANDOC_STATE.input_files[1]
  if not page:match("^src/blog/") then return end
  local photos, previews = 0, 0
  local function preview(img, original)
    local result = pandoc.pipe(os.getenv("MEDIA_PYTHON"), {
      "scripts/blog-preview.py", "--page", page, original
    }, "")
    local width, height, src = result:match("^(%d+) (%d+) (.-)\n$")
    img.src = assert(src, result)
    img.attributes.width = width
    img.attributes.height = height
    img.attributes.decoding = "async"
    previews = previews + 1
    if previews > 1 then img.attributes.loading = "lazy" end
    return img
  end

  doc = doc:walk({
    traverse = "topdown",
    Link = function(link)
      if local_file(link.target, "%.mp4$") then
        local poster = preview(pandoc.Image({}, ""), link.target)
        poster.attributes.alt = ""
        link.classes:insert("video-link")
        link.content:insert(1, pandoc.Span({poster}, {class="video-poster"}))
      end
      return link, false -- never wrap an image that's already a link
    end,
    Image = function(img)
      local original = img.src
      if not local_file(original, "%.jpe?g$") then return end
      photos = photos + 1
      return pandoc.Link({preview(img, original)}, original, "Увеличить", {class="photo"})
    end
  })
  if photos > 0 then
    doc.blocks:insert(pandoc.RawBlock("html", '<script src="/photos.js" defer></script>'))
  end
  return doc
end
