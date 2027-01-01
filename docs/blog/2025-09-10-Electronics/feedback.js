(() => {
  const plot = document.querySelector('#feedback');
  const get = selector => plot.querySelector(selector);
  const reference = get('input');
  const button = get('button');
  const number = value => value.toFixed(2).replace('.', ',');
  let e = 2.56;
  let frame;

  function update() {
    const c = reference.valueAsNumber;
    const g = Math.sqrt(e);
    const target = Math.min(5, c * c);
    const x = 60 + 106 * e;
    const y = 300 - 100 * g;
    const end = 60 + 106 * target;
    get('.reference').setAttribute('transform', 'translate(0 ' + (300 - 100 * c) + ')');
    get('.current').setAttribute('transform', 'translate(' + x + ' ' + y + ')');
    get('.guides').setAttribute('d', 'M60 ' + y + 'H' + x + 'V300');
    get('.target').setAttribute('transform', 'translate(' + end + ' ' + (300 - 100 * c) + ')');
    get('.target').style.display = c * c > 5 ? 'none' : '';
    const arrow = get('.motion');
    arrow.setAttribute('d', 'M' + x + ' 322H' + end);
    arrow.style.display = Math.abs(end - x) < 12 ? 'none' : '';
    const stopped = Math.abs(e - target) < 0.00001;
    button.disabled = stopped;
    get('output').textContent = 'C = ' + number(c) + ' В';
    get('.values').textContent = 'E = ' + number(e) + ' В · G = ' + number(g) + ' В';
    get('.direction').textContent = stopped
      ? (c * c > 5 ? 'Достигнут предел 5 В. Ошибка осталась.' : 'Равновесие. C = G.')
      : (c > g ? 'C > G. Выход растёт.' : 'C < G. Выход уменьшается.');
  }

  reference.oninput = () => {
    cancelAnimationFrame(frame);
    update();
  };
  button.onclick = () => {
    cancelAnimationFrame(frame);
    const start = performance.now();
    const from = e;
    const to = Math.min(5, reference.valueAsNumber ** 2);
    function move(now) {
      const t = Math.min(1, Math.max(0, (now - start) / 850));
      e = from + (to - from) * (1 - (1 - t) ** 2);
      update();
      if (t < 1) frame = requestAnimationFrame(move);
    }
    move(matchMedia('(prefers-reduced-motion: reduce)').matches ? start + 850 : start);
  };
  update();
  get('fieldset').hidden = false;
})();
