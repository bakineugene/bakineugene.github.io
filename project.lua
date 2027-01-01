-- Read project content separately so its lists never become blog chapters.
function Pandoc(doc)
  if not doc.meta.repository then return end
  local id = assert(PANDOC_STATE.input_files[1]:match("projects/([%w_-]+)%.md$"))
  local root = "projects/" .. id .. "/"
  local github = "https://github.com/" .. pandoc.utils.stringify(doc.meta.repository)
  local file = assert(io.open(root .. "SITE.md"), "Missing " .. root ..
    "SITE.md. Run git submodule update --init " .. root)
  local source = pandoc.read(file:read("*a"), "gfm")
  file:close()

  local function resolve(path, kind)
    if path:match("^[%a][%w+.-]*:") or path:match("^[#/]") then return path end
    return github .. "/" .. kind .. "/main/" .. path
  end
  source = source:walk({
    Link = function(link) link.target = resolve(link.target, "blob"); return link end,
    Image = function(img)
      img.src = resolve(img.src, "raw")
      return img
    end
  })

  local intro, details = pandoc.Blocks{}, pandoc.Blocks{}
  local section = intro
  for _, block in ipairs(source.blocks) do
    if block.t == "Header" then section = details end
    section:insert(block)
  end
  return doc:walk({Div = function(div)
    if div.classes:includes("project-intro") then return intro end
    if div.classes:includes("project-details") then return details end
  end})
end
