-- Reuse the project page metadata inside each chapter's table of contents.
local function repository_links(repo, project)
  local slug = pandoc.utils.stringify(repo)
  assert(slug:match("^[%w_.-]+/[%w_.-]+$"), "Expected GitHub owner/repository")
  local url = "https://github.com/" .. slug
  local links = pandoc.Inlines({
    pandoc.Link("Код на GitHub", url), pandoc.Space(),
    pandoc.Link("README", url .. "#readme")
  })
  if project then
    links:insert(1, pandoc.Space())
    links:insert(1, project)
  end
  return pandoc.Div({pandoc.Plain(links)}, {class="repository-links"})
end

-- Each project or series has its own reading order, independent of post titles.
local function read_chapters(folder, id)
  assert(id:match("^[%w_-]+$"), "Invalid navigation id")
  local file = assert(io.open("src/" .. folder .. "/" .. id .. ".md"))
  local series = pandoc.read(file:read("*a"), "markdown")
  file:close()

  local chapters = {}
  series:walk({OrderedList = function(list)
    for i, item in ipairs(list.content) do
      local link = item[1].content[1]
      assert(link.t == "Link" and link.target:match("^%.%./blog/"), "Expected chapter link")
      chapters[i] = link
    end
  end})
  return pandoc.utils.stringify(series.meta.title), chapters, series.meta.repository
end

-- Use the same reading order for the chronological feed and the post menus.
local function annotate_feed(doc)
  local labels = {}
  doc:walk({Link = function(link)
    local folder, id = link.target:match("^(%a+)/([%w_-]+)%.html$")
    if folder ~= "series" and folder ~= "projects" then return end
    local title, chapters = read_chapters(folder, id)
    local unit = folder == "series" and "часть" or "запись"
    for i, chapter in ipairs(chapters) do
      local target = chapter.target:sub(4)
      local label = string.format("%s · %s %d из %d", title, unit, i, #chapters)
      if folder == "projects" and #chapters == 1 then label = "Проект · " .. title end
      labels[target] = labels[target] or pandoc.Inlines({})
      labels[target]:insert(pandoc.LineBreak())
      labels[target]:insert(pandoc.Link(label, link.target))
    end
  end})
  return doc:walk({Plain = function(item)
    for _, inline in ipairs(item.content) do
      if inline.t == "Link" and labels[inline.target] then
        item.content:extend(labels[inline.target])
        return item
      end
    end
  end})
end

local function navigation(doc, key, folder, prefix, unit, index_label)
  local id = pandoc.utils.stringify(doc.meta[key])
  local title, chapters, repo = read_chapters(folder, id)
  local dir = pandoc.path.filename(pandoc.path.directory(PANDOC_STATE.input_files[1]))
  local current
  for i, link in ipairs(chapters) do
    link.target = link.target:gsub("^%.%./blog/", "../")
    if link.target == "../" .. dir .. "/index.html" then current = i end
  end
  assert(current, "Missing chapter in " .. folder .. "/" .. id)
  if key == "project" and #chapters == 1 then
    local project = pandoc.Link(prefix .. title, "../../projects/" .. id .. ".html")
    table.insert(doc.blocks, 1, repository_links(repo, project))
    return
  end
  local items = {}
  for i, link in ipairs(chapters) do
    local entry = i == current and pandoc.Strong(link.content) or link
    items[i] = {pandoc.Plain({entry})}
  end
  local label = string.format("%s%s · %s %d из %d", prefix, title, unit, current, #items)
  local toc = pandoc.Div({
    pandoc.RawBlock("html", "<details><summary>" .. label:gsub("&", "&amp;"):gsub("<", "&lt;") .. "</summary>"),
    pandoc.OrderedList(items),
    pandoc.RawBlock("html", "</details>")
  })

  if repo then toc.content:insert(3, repository_links(repo)) end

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
  if PANDOC_STATE.input_files[1] == "src/index.md" then return annotate_feed(doc) end
  if doc.meta.repository then
    doc.blocks:insert(1, repository_links(doc.meta.repository))
  end
  if doc.meta.series then
    navigation(doc, "series", "series", "", "Часть", "Оглавление серии")
  end
  if doc.meta.project then
    navigation(doc, "project", "projects", "Проект · ", "Запись", "Все записи проекта")
  end
  topic_links(doc)
  return doc
end
