"""Cria o manifesto canônico e assinatura separada do instalador pronto."""
import argparse
import hashlib
import json
import re
import subprocess
from pathlib import Path

p = argparse.ArgumentParser()
p.add_argument("versao")
p.add_argument("instalador", type=Path)
p.add_argument("chave_ed25519", type=Path)
a = p.parse_args()
if not re.fullmatch(r"(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)", a.versao):
    p.error("use uma versão estável N.N.N")
if a.instalador.name != "ZeusPhoto-Instalador-Windows-x64.exe":
    p.error("nome do instalador incorreto")
n = a.instalador.stat().st_size
if not 0 < n <= 512 * 1024 * 1024:
    p.error("tamanho do instalador fora do limite")
with a.instalador.open("rb") as f:
    digest = hashlib.file_digest(f, "sha256").hexdigest()
out = a.instalador.parent / "zeusphoto-update-v1.json"
data = dict(schema=1, product="ZeusPhoto", platform="windows-x64",
            version=a.versao, size=n, sha256=digest)
out.write_bytes((json.dumps(data, sort_keys=True, separators=(",", ":")) + "\n").encode("ascii"))
subprocess.run(["openssl", "pkeyutl", "-sign", "-rawin", "-inkey", str(a.chave_ed25519),
                "-in", str(out), "-out", str(out) + ".sig"], check=True)
