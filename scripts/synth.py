"""Оценка ресурсов в Yosys для xc7. Результаты не заменяют трассировку Vivado."""
import csv
import json
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
OUT = Path("build/yosys")
FILES = sorted(ROOT.glob("common/*.v")) + sorted(ROOT.glob("lab_*/src/*.v"))
SOURCES = " ".join(path.relative_to(ROOT).as_posix() for path in FILES)
UNITS = ("border_det direction_reg shift_reg tick_gen result_cnt top_lab2 "
         "speed_reg result_reg speed_rom top_lab3 game_fsm game_motion "
         "top_lab4 running_light basys3_io top_lab5").split()


def measure(exe, name, width=None):
    target = name if width is None else f"{name}_{width}"
    prefix = OUT / target
    commands = [f"read_verilog {SOURCES}"]
    if width is not None:
        commands.append(f"chparam -set WIDTH {width} {name}")
    commands += [
        f"hierarchy -check -top {name}", "proc", "opt", "check -assert",
        "select -assert-none t:$dlatch t:$adlatch",
        f"show -format dot -prefix {prefix.as_posix()} {name}",
        f"synth_xilinx -family xc7 -flatten -top {name}", "check -assert",
        f"tee -o {prefix.as_posix()}.json stat -json",
    ]
    log = ROOT / prefix.with_suffix(".log")
    stat = ROOT / prefix.with_suffix(".json")
    stat.unlink(missing_ok=True)
    subprocess.run([exe, "-q", "-l", str(log.relative_to(ROOT)), "-p", "; ".join(commands)],
                   cwd=ROOT, check=True)
    counts = json.loads(stat.read_text())["modules"]["\\" + name]["num_cells_by_type"]
    def number(types):
        return sum(counts.get(c, 0) for c in types)
    row = [target, number([f"LUT{i}" for i in range(1, 7)]),
           number(["FDRE", "FDSE", "FDCE", "FDPE"]), counts.get("CARRY4", 0),
           number(["RAMB18E1", "RAMB36E1"]), number(["IBUF", "OBUF", "IOBUF"])]
    print(*row, flush=True)
    return row


if __name__ == "__main__":
    yosys = shutil.which("yosys") or shutil.which("yowasp-yosys")
    if not yosys:
        sys.exit("Install Yosys or yowasp-yosys first.")
    (ROOT / OUT).mkdir(parents=True, exist_ok=True)
    with (ROOT / OUT / "resources.csv").open("w", newline="") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        header = "Module LUT FF CARRY4 BRAM IO".split()
        print(*header)
        writer.writerow(header)
        for unit in UNITS:
            writer.writerow(measure(yosys, unit))
        for unit in ("shift_reg", "result_reg"):
            for bits in (4, 8, 16):
                writer.writerow(measure(yosys, unit, bits))
