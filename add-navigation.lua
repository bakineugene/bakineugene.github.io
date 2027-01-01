-- Shared navigation for all pages built with Pandoc.
function Pandoc(doc)
  local root = os.getenv("SITE_ROOT_URL") or "/"
  if doc.meta["site-root-url"] then
    root = pandoc.utils.stringify(doc.meta["site-root-url"])
  end
  if not root:match("/$") then root = root .. "/" end

  local links = pandoc.Inlines({})
  if PANDOC_STATE.input_files[1] ~= "src/index.md" then
    links:insert(pandoc.Link("Евгений Бакин", root, "", {class="site-name"}))
  end
  for _, item in ipairs({
    {"Блог", "#blog-posts"}, {"Рубрики", "topics/index.html"},
    {"Серии", "#series"}, {"Проекты", "#projects"}, {"Статьи", "#articles"},
    {"Резюме", "resume/index.html"}
  }) do
    links:insert(pandoc.Link(item[1], root .. item[2]))
  end
  local nav = pandoc.Blocks({
    pandoc.RawBlock("html", '<nav id="top" class="site-nav" aria-label="Основная навигация">'),
    pandoc.Plain(links),
    pandoc.RawBlock("html", '</nav>')
  })
  if doc.meta["include-before"] then nav:extend(doc.meta["include-before"]) end
  doc.meta["include-before"] = pandoc.MetaBlocks(nav)

  if doc.meta.title and (doc.meta.date or doc.meta.tags or doc.meta.summary) then
    local tags = pandoc.Inlines({})
    for _, tag in ipairs(doc.meta.tags or {}) do
      local name = pandoc.utils.stringify(tag)
      tags:insert(pandoc.Link(name, root .. "#tag/" .. name, "", {class="tag"}))
    end
    if #tags > 0 then
      doc.blocks:insert(pandoc.Div({pandoc.Plain(tags)}, {class="post-tags"}))
    end
    local home = pandoc.Para({pandoc.Link("На главную", root)})
    doc.blocks:insert(pandoc.Div({home}, {class="nav-home"}))
  end
  return doc
end
