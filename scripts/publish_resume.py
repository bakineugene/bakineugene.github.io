"""Publish the resume submodule's static output without exposing its sources."""

from pathlib import Path
import re
import shutil

source = Path("resume")
output = Path("docs/resume")
page = (source / "index.html").read_text(encoding="utf-8")

# Adapt the standalone template for GitHub Pages. The submodule has no print.css.
page = page.replace('<html lang="en">', '<html lang="ru">')
page = page.replace('<meta charset="utf-8">', '''<meta charset="utf-8">
		<meta name="viewport" content="width=device-width, initial-scale=1">''')
page = page.replace(' : Basic HTML resume</title>', ' — резюме</title>')
page = page.replace('./css/print.css', './css/site.css')
page = page.replace('<header>', '<nav><a href="../index.html">← На главную</a></nav>\n\t\t<header>', 1)

# Preserve company and project names when their historical sites are unavailable.
page = re.sub(r'<a href="http://(?:app\.penny-this\.com|rugion\.ru)">([^<]+)</a>', r'\1', page)
page = page.replace('href="http://susu.ac.ru"', 'href="https://www.susu.ru/"')
page = page.replace('href="http://inventix.ru"', 'href="https://inventix.ru/"')

(output / "css").mkdir(parents=True, exist_ok=True)
shutil.copyfile(source / "css/main.css", output / "css/main.css")
shutil.copyfile("resume-site.css", output / "css/site.css")
(output / "index.html").write_text(
    "\n".join(line.rstrip() for line in page.strip().splitlines()) + "\n", encoding="utf-8"
)
