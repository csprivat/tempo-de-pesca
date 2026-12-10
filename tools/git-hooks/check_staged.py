"""Check staged text without printing matched values or reading the working copy."""
import os
import re
import subprocess
import sys
from pathlib import PurePosixPath


def git(*args):
    return subprocess.check_output(["git", *args])


SPECIAL_FILES = {".npmrc", ".pypirc", ".netrc", "_netrc", "export_credentials.cfg",
                 "id_rsa", "id_dsa", "id_ed25519", "id_ecdsa"}
KEY_SUFFIXES = {".pem", ".key", ".p12", ".pfx", ".keystore"}
TOKEN = re.compile(
    rb"-----BEGIN (?:[A-Z0-9 ]+ )?PRIVATE KEY-----|"
    rb"github_pat_[A-Za-z0-9_]{40,}|gh[pousr]_[A-Za-z0-9]{30,}|"
    rb"sk-(?:proj-|svcacct-)?[A-Za-z0-9_-]{40,}|(?:AKIA|ASIA)[A-Z0-9]{16}|"
    rb"AIza[0-9A-Za-z_-]{35}|xox[baprs]-[0-9A-Za-z-]{20,}|"
    rb"https?://[^/\s:@]+:[^/\s@]+@"
)
ASSIGNMENT = re.compile(
    rb"""(?im)^\s*(?:export\s+)?["']?(?:api[_-]?key|access[_-]?token|client[_-]?secret|"""
    rb"""secret[_-]?key|password|passwd|senha)["']?\s*[:=]\s*["']?([a-zA-Z0-9_+/.=@!-]{8,})"""
)
PLACEHOLDERS = {b"placeholder", b"changeme", b"your_api_key"}


def sensitive_path(name):
    path = PurePosixPath(name.lower())
    return (any(part in {".aws", ".ssh"} for part in path.parts)
            or path.name in SPECIAL_FILES or path.suffix in KEY_SUFFIXES
            or (path.name.startswith(".env.") and path.name != ".env.example")
            or path.name == ".env"
            or (path.suffix in {".json", ".cfg", ".toml"}
                and any(word in path.name for word in ("credentials", "secrets"))))


def main():
    branch = subprocess.run(["git", "symbolic-ref", "--quiet", "--short", "HEAD"],
                            capture_output=True, check=False).stdout.strip()
    if branch == b"main":
        print("Crie uma branch para trabalhar e abra uma PR para main.", file=sys.stderr)
        return 1
    changes = git("diff", "--cached", "--name-only", "--no-renames", "--diff-filter=AMT", "-z")
    rejected = []
    for raw in changes.split(b"\0"):
        if not raw:
            continue
        name = os.fsdecode(raw)
        if sensitive_path(name):
            rejected.append((name, "nome de arquivo sensível"))
            continue
        data = git("show", ":" + name)
        if b"\0" in data[:8192]:
            continue
        if TOKEN.search(data) or any(m[1].lower() not in PLACEHOLDERS
                                     for m in ASSIGNMENT.finditer(data)):
            rejected.append((name, "possível credencial no conteúdo preparado"))
    for name, reason in rejected:
        print(f"Commit bloqueado: {name!r} ({reason}).", file=sys.stderr)
    return int(bool(rejected))


if __name__ == "__main__":
    sys.exit(main())
