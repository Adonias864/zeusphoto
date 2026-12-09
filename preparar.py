"""Reproduz o fork da revisão de origem; recebe pastas limpas e o ZIP da marca."""
from pathlib import Path
import subprocess, sys, zipfile

source, i18n, art = (Path(s).resolve() for s in sys.argv[1:4])
for root in [source/'apps/photocraft', *(source/'crates').iterdir()]:
    for p in root.rglob('*.rs'):
        text=p.read_text()
        if 'PhotoCraft' in text:
            p.write_text(text.replace('PhotoCraft','ZeusPhoto'))
for p in (i18n/'locales').rglob('*.tsv'):
    if p.name in ('common.tsv','photocraft.tsv'):
        text=p.read_text()
        if 'PhotoCraft' in text:
            p.write_text(text.replace('PhotoCraft','ZeusPhoto'))
patch=Path(__file__).resolve().with_name('zeusphoto.patch')
subprocess.run(['git','apply','--whitespace=nowarn',str(patch)],cwd=source,check=True)
with zipfile.ZipFile(art) as assets:
    for name in (
        'photocraft-1024.png','photocraft-nightly-1024.png','photocraft-nightly.png',
        'photocraft.ico','photocraft-nightly.ico',
        'hicolor/128x128/apps/ai.storyteller.photocraft.png',
        'hicolor/256x256/apps/ai.storyteller.photocraft.png',
    ):
        (source/'assets/app-icon'/name).write_bytes(assets.read(name))
