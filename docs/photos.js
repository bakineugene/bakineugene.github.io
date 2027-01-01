(() => {
  const photos = Array.from(document.querySelectorAll("a.photo"));
  const dialog = document.createElement("dialog");
  if (!photos.length || !dialog.showModal) return;

  dialog.className = "viewer";
  dialog.setAttribute("aria-label", "Просмотр изображений");
  dialog.innerHTML = `
    <div class="viewer-tools">
      <button type="button" aria-label="Предыдущее изображение">←</button>
      <span aria-live="polite"></span>
      <button type="button" aria-label="Следующее изображение">→</button>
      <a target="_blank" rel="noopener">Оригинал ↗</a>
      <button type="button" autofocus aria-label="Закрыть">×</button>
    </div>
    <img alt="">
    <div class="viewer-caption"></div>`;
  document.body.append(dialog);

  const [prev, next, close] = dialog.querySelectorAll("button");
  const image = dialog.querySelector("img");
  const count = dialog.querySelector("span");
  if (photos.length === 1) prev.hidden = next.hidden = count.hidden = true;
  let current = 0;

  function show(index) {
    current = (index + photos.length) % photos.length;
    const link = photos[current];
    image.alt = link.querySelector("img").alt;
    image.src = link.href;
    dialog.querySelector("a").href = link.href;
    dialog.querySelector(".viewer-caption").textContent = image.alt;
    count.textContent = `${current + 1} / ${photos.length}`;
  }

  photos.forEach((link, index) => {
    link.setAttribute("aria-haspopup", "dialog");
    link.addEventListener("click", event => {
      if (event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
      event.preventDefault();
      show(index);
      dialog.showModal();
    });
  });
  prev.onclick = () => show(current - 1);
  next.onclick = () => show(current + 1);
  close.onclick = () => dialog.close();
  dialog.onclick = event => {
    if (event.target === dialog || event.target === image) dialog.close();
  };
  dialog.onkeydown = event => {
    if (event.key === "ArrowLeft") show(current - 1);
    if (event.key === "ArrowRight") show(current + 1);
  };
})();
