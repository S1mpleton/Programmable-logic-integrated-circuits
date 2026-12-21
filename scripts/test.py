"""Запуск всех тестов из корня проекта или из любой папки. Нужен Python 3.9+."""
import argparse
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "build" / "sim"
RTL = sorted(ROOT.glob("common/*.v")) + sorted(ROOT.glob("lab_*/src/*.v"))
parser = argparse.ArgumentParser()
parser.add_argument("--tool", choices=["iverilog", "verilator"], default="iverilog")
parser.add_argument("--lab", choices=list("2345"))
parser.add_argument("--jobs", default="3")
args = parser.parse_args()
tool = args.tool
if not shutil.which(tool):
    sys.exit(f"{tool} is missing from PATH")
tests = sorted(ROOT.glob(f"lab_{args.lab or '*'}/sim/tb_*.v"))
if not tests:
    sys.exit("No tests found")
OUT.mkdir(parents=True, exist_ok=True)
for path in tests:
    name = path.stem
    files = [str(x) for x in RTL + [path]]
    if tool == "iverilog":
        subprocess.run(["iverilog", "-g2005", "-Wall", "-DTRACE", "-s", name,
                        "-o", name + ".vvp", *files], cwd=OUT, check=True)
        run = ["vvp", name + ".vvp"]
    else:
        folder = OUT / name
        cmd = ["verilator", "--binary", "-j", args.jobs, "--timing", "--trace-vcd",
               "--language", "1364-2005", "-CFLAGS", "-std=c++20", "-DTRACE",
               "--top-module", name, "--Mdir", str(folder), *files]
        with (OUT / f"{name}.build.log").open("w") as stream:
            subprocess.run(cmd, cwd=OUT, stdout=stream, check=True)
        run = [str(folder / ("V" + name))]
    p = subprocess.run(run, cwd=OUT, capture_output=True, timeout=30, text=True)
    log = p.stdout + p.stderr
    (OUT / f"{name}.log").write_text(log, encoding="utf-8")
    print(log, end="", flush=True)
    if p.returncode or f"PASS {name}:" not in log or "FAIL" in log or "ERROR" in log:
        sys.exit(f"Failed: {name}")
print(f"Passed {len(tests)} testbenches.")
