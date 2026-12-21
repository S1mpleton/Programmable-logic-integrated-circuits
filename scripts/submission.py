"""Архивы для загрузки в электронный курс. В каждом есть зависимости стенда."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "build" / "submission"
OUT.mkdir(exist_ok=True, parents=True)
for lab in range(2, 6):
    files = list(ROOT.glob("common/*.v"))
    files.extend([ROOT / "constraints" / f"{xdc}.xdc" for xdc in ("basys3", "clock")])
    if lab >= 4:
        files.append(ROOT / "constraints/finish.xdc")
    for n in range(2, lab+1):
        for v in ROOT.glob(f"lab_{n}/src/*.v"):
            if n == lab or not v.name.startswith("top_lab"):
                files.append(v)
    files.extend(ROOT.glob(f"lab_{lab}/sim/*.v"))
    files.extend([ROOT / "scripts/vivado.tcl", ROOT / "scripts/test.py"])
    how = (f"Basys3, lab {lab}. Run from this directory in Vivado Tcl Shell (Windows) "
           f"or a shell with Vivado on PATH.\n"
           f"vivado -mode batch -source scripts/vivado.tcl -tclargs {lab} rtl create\n"
           f"Open build/lab_{lab}_rtl/lab_{lab}_rtl.xpr. Select a simulation top, then Run All.\n"
           f"All tests with Icarus Verilog: python scripts/test.py --lab {lab}\n")
    if lab == 5:
        files.append(ROOT / "scripts/block_design.tcl")
        how += ("IP and Block Design build with Clocking Wizard:\n"
                "vivado -mode batch -source scripts/vivado.tcl -tclargs 5 bd build\n")
    archive = OUT / f"Lab_{lab}_sources.zip"
    with ZipFile(archive, "w", ZIP_DEFLATED) as z:
        z.writestr("README.txt", how)
        for f in sorted(files):
            z.write(f, f.relative_to(ROOT).as_posix())
    print(archive)
