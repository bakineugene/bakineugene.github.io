// The complete feed and plain tag labels remain readable without JavaScript.
const heading = document.getElementById('blog-posts');
const posts = [...heading.nextElementSibling.children];
const counts = new Map();
const tags = new Map();
for (const post of posts) {
  const names = new Set();
  for (const label of post.querySelectorAll('.tag')) {
    const name = label.textContent;
    names.add(name);
    const link = document.createElement('a');
    link.href = '#tag/' + encodeURIComponent(name);
    link.className = 'tag';
    link.textContent = name;
    label.replaceWith(link);
  }
  for (const name of names) counts.set(name, (counts.get(name) || 0) + 1);
  tags.set(post, names);
}

const select = document.createElement('select');
select.setAttribute('aria-label', 'Фильтр по тегу');
select.add(new Option('Все теги', ''));
for (const name of [...counts.keys()].sort((a, b) => a.localeCompare(b, 'ru'))) {
  select.add(new Option(name + ' (' + counts.get(name) + ')', name));
}
const reset = document.createElement('a');
reset.textContent = 'Сбросить';
reset.href = '#blog-posts';
const count = document.createElement('span');
count.setAttribute('aria-live', 'polite');
heading.append(count, select, reset);

// Keep links from the first preview usable after normalizing the post metadata.
const aliases = new Map([['attiny', 'attiny13a'], ['timer', 'timers'], ['interrupt', 'interrupts']]);

function filterFeed() {
  let name = '';
  if (location.hash.startsWith('#tag/')) {
    try { name = decodeURIComponent(location.hash.slice(5)).toLowerCase(); }
    catch { name = ''; }
  }
  name = aliases.get(name) || name;
  if (!counts.has(name)) name = '';
  select.value = name;
  reset.hidden = !name;
  count.textContent = name ? counts.get(name) + ' из ' + posts.length : posts.length;
  for (const [post, names] of tags) post.hidden = !!name && !names.has(name);
  if (name) heading.scrollIntoView();
}
select.addEventListener('change', () => {
  location.hash = select.value ? 'tag/' + encodeURIComponent(select.value) : 'blog-posts';
});
window.addEventListener('hashchange', filterFeed);
filterFeed();
