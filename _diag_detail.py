from pathlib import Path
import subprocess

out = []

def dump_lines(rel_path, start=1, end=9999):
    p = Path(rel_path)
    if not p.exists():
        out.append(f"=== {rel_path} (TIDAK ADA) ===")
        return
    lines = p.read_text(encoding="utf-8-sig", errors="replace").splitlines()
    out.append(f"=== {rel_path} (baris {start}-{min(end, len(lines))}) ===")
    for i in range(max(1, start), min(end, len(lines)) + 1):
        out.append(f"{i:4d}: {lines[i-1]}")

dump_lines("scripts/enemies/boss.gd", 1, 150)
dump_lines("enemies/7_th.tscn", 1, 140)
dump_lines("scripts/level/endless_mode.gd", 95, 210)
dump_lines("scripts/level/endless_mode.gd", 755, 875)
dump_lines("scenes/level/endless_mode.tscn", 1, 90)
dump_lines("scenes/endless_mode.tscn", 1, 90)

# Cek bagian unlock_core_module di game.gd
g_p = Path("scripts/globals/game.gd")
if g_p.exists():
    glines = g_p.read_text(encoding="utf-8-sig", errors="replace").splitlines()
    out.append("=== scripts/globals/game.gd (core_module) ===")
    for idx, l in enumerate(glines, 1):
        if "core_module" in l or "unlocked_core" in l:
            s = max(1, idx - 2)
            e = min(len(glines), idx + 12)
            for k in range(s, e + 1):
                out.append(f"{k:4d}: {glines[k-1]}")
            out.append("---")

res = "\n".join(out)
subprocess.run(["clip"], input=res, text=True, check=False)
print(f"Terkumpul {len(res)} karakter. [SUDAH TERSALIN KE CLIPBOARD! Tekan Ctrl+V di sini]")
