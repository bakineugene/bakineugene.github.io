-- Each project or series has its own reading order, independent of post titles.
local function navigation(doc, key, folder, prefix, unit, index_label)
  local id = pandoc.utils.stringify(doc.meta[key])
  assert(id:match("^[%w_-]+$"), "Invalid navigation id")
  local file = assert(io.open("src/" .. folder .. "/" .. id .. ".md"))
  local series = pandoc.read(file:read("*a"), "markdown")
  file:close()

  local chapters, current = {}, nil
  local dir = pandoc.path.filename(pandoc.path.directory(PANDOC_STATE.input_files[1]))
  series:walk({OrderedList = function(list)
    for i, item in ipairs(list.content) do
      local link = item[1].content[1]
      assert(link.t == "Link" and link.target:match("^%.%./blog/"), "Expected chapter link")
      link.target = link.target:gsub("^%.%./blog/", "../")
      chapters[i] = link
      if link.target == "../" .. dir .. "/index.html" then current = i end
    end
  end})
  assert(current, "Missing chapter in " .. folder .. "/" .. id)
  local items = {}
  for i, link in ipairs(chapters) do
    local entry = i == current and pandoc.Strong(link.content) or link
    items[i] = {pandoc.Plain({entry})}
  end
  local title = pandoc.utils.stringify(series.meta.title)
  local label = string.format("%s%s · %s %d из %d", prefix, title, unit, current, #items)
  local toc = pandoc.Div({
    pandoc.RawBlock("html", "<details><summary>" .. label:gsub("&", "&amp;"):gsub("<", "&lt;") .. "</summary>"),
    pandoc.OrderedList(items),
    pandoc.RawBlock("html", "</details>")
  })

  local nav = pandoc.Inlines({})
  if doc.meta.series and doc.meta.project then
    nav:insert(pandoc.Strong(title))
    nav:insert(pandoc.LineBreak())
  end
  if current > 1 then
    nav:insert(pandoc.Str("← "))
    nav:insert(chapters[current - 1])
    nav:insert(pandoc.LineBreak())
  end
  nav:insert(pandoc.Link(index_label, "../../" .. folder .. "/" .. id .. ".html"))
  if current < #items then
    nav:insert(pandoc.LineBreak())
    nav:insert(chapters[current + 1])
    nav:insert(pandoc.Str(" →"))
  end
  local position = (key == "project" and doc.meta.series) and 2 or 1
  table.insert(doc.blocks, position, toc)
  table.insert(doc.blocks, pandoc.HorizontalRule())
  table.insert(doc.blocks, pandoc.Para(nav))
end

-- A post may be listed under several level-two headings on the topics page.
local function topic_links(doc)
  local dir = PANDOC_STATE.input_files[1]:match("blog/([^/]+)/index%.md$")
  if not dir then return end
  local file = assert(io.open("src/topics/index.md"))
  local topics = pandoc.read(file:read("*a"), "markdown")
  file:close()

  local heading
  local links = pandoc.Inlines({})
  topics:walk({
    traverse = "topdown",
    Header = function(h)
      if h.level == 2 then heading = h end
    end,
    Link = function(link)
      if heading and link.target == "../blog/" .. dir .. "/index.html" then
        if #links > 0 then links:extend(pandoc.Inlines(" · ")) end
        links:insert(pandoc.Link(heading.content, "../../topics/index.html#" .. heading.identifier))
        heading = nil
      end
    end
  })
  if #links > 0 then table.insert(doc.blocks, 1, pandoc.Para(links)) end
end

function Pandoc(doc)
  if doc.meta.series then
    navigation(doc, "series", "series", "", "Часть", "Оглавление серии")
  end
  if doc.meta.project then
    navigation(doc, "project", "projects", "Проект · ", "Запись", "Все записи проекта")
  end
  topic_links(doc)
  return doc
end
