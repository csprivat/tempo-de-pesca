"""Install local Git safeguards, retaining existing executable hooks (including LFS)."""
import os
from pathlib import Path
import shutil
import subprocess

source = Path(__file__).resolve().parent
custom = subprocess.run(["git", "config", "--get", "core.hooksPath"], capture_output=True)
if custom.returncode != 1:
    raise SystemExit("Confira o core.hooksPath personalizado antes de integrar estes hooks.")
hooks = Path(subprocess.check_output(
    ["git", "rev-parse", "--path-format=absolute", "--git-path", "hooks"], text=True
).strip())
hooks.mkdir(parents=True, exist_ok=True)
names = ("pre-commit", "pre-push")
marker = b"# Tempo de Pesca managed hook v1"
for name in names:
    current = hooks / name
    if current.is_symlink() or (hooks / (name + ".before-tdp")).is_symlink():
        raise SystemExit("Hook simbólico requer integração manual: " + name)
    if current.exists() and marker not in current.read_bytes().splitlines()[:2]:
        backup = hooks / (name + ".before-tdp")
        if backup.exists() and backup.read_bytes() != current.read_bytes():
            raise SystemExit("Hook anterior já arquivado com outro conteúdo: " + name)
        shutil.copy2(current, backup)

for src, dest in [("check_staged.py", "tdp_check_staged.py"), *zip(names, names)]:
    target = hooks / dest
    temporary = hooks / (dest + ".tdp-install")
    with temporary.open("xb") as stream:
        stream.write((source / src).read_bytes().replace(b"\r\n", b"\n"))
    temporary.chmod(0o755)
    os.replace(temporary, target)
print("Proteções locais instaladas.")
