(() => {
  const panel = document.getElementById('crh');
  const get = selector => panel.querySelector(selector);
  const mode = get('#mode13');
  const cnf = get('#cnf13');
  const clear = get('.clear');
  const apply = get('.apply');
  const inputs = ['Аналоговый', 'Без подтяжки', 'С подтяжкой', 'Зарезервировано'];
  const outputs = ['GPIO · push-pull', 'GPIO · open-drain', 'Альт. · push-pull', 'Альт. · open-drain'];
  const reset = 0x44444444;
  const mask = 0xFF0FFFFF;
  const bits = 0x00200000;
  let value = reset;

  for (let pin = 15; pin >= 8; pin--) {
    const low = (pin - 8) * 4;
    const cell = document.createElement('div');
    cell.className = pin === 13 ? 'pin active' : 'pin';
    cell.innerHTML = 'PC' + pin + '<b></b>' + (low + 3) + '–' + low;
    get('.pins').append(cell);
  }

  function render(note) {
    const config = (value >>> 22) & 3;
    const speed = (value >>> 20) & 3;
    mode.value = speed;
    cnf.replaceChildren(...(speed ? outputs : inputs).map((text, i) =>
      new Option(i.toString(2).padStart(2, '0') + ' · ' + text, i)));
    cnf.value = config;
    get('output').textContent = '0x' + value.toString(16).toUpperCase().padStart(8, '0');
    panel.querySelectorAll('.pin b').forEach((group, i) => {
      group.textContent = ((value >>> (28 - i * 4)) & 15).toString(2).padStart(4, '0');
    });
    let warning = '';
    if (speed === 1 || speed === 3) warning = 'Для PC13 допустимо не более 2 МГц.';
    if (!speed && config === 3) warning = 'Эта комбинация зарезервирована.';
    get('.warning').textContent = warning;
    get('.state').textContent = note;
    apply.disabled = (value & ~mask) !== 0;
  }

  function configure() {
    value = (value & mask) | (Number(cnf.value) << 22) | (Number(mode.value) << 20);
    render('Изменены только биты 23–20.');
  }

  mode.onchange = cnf.onchange = configure;
  get('.reset').onclick = () => {
    value = reset;
    render('После сброса PC13 настроен как вход без подтяжки.');
  };
  clear.onclick = () => {
    value &= mask;
    render('Шаг 1. Четыре бита обнулены. Пока это аналоговый вход.');
  };
  apply.onclick = () => {
    value |= bits;
    render('Шаг 2. Установлен бит 21. PC13 — выход push-pull, 2 МГц.');
  };
  get('.reset').click();
  panel.hidden = false;
})();
