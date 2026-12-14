"""Turns the simulator trace (docs/pipeline_trace.txt, printed by tb/trace_tb.sv)
into a pipeline chart: one row per instruction, one column per clock cycle.

The chart is rebuilt from the stall and flush signals, then checked against the
instruction words the simulator printed for every stage, so it shows what the
hardware did.

Run: python tools/plot_trace.py
"""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
from rvasm import assemble   # noqa: E402

HALT = 0x6F
STAGES = ["IF", "ID", "EX", "MEM", "WB"]


def sext(v, bits):
    return v - (1 << bits) if v >> (bits - 1) & 1 else v


def disasm(w):
    op, rd, f3 = w & 0x7F, (w >> 7) & 31, (w >> 12) & 7
    rs1, rs2, f7 = (w >> 15) & 31, (w >> 20) & 31, w >> 25
    if w == HALT:
        return "halt"
    if op == 0x13:
        name = {0: "addi", 2: "slti", 3: "sltiu", 4: "xori", 6: "ori", 7: "andi"}.get(f3, "op-imm")
        return f"{name} x{rd}, x{rs1}, {sext(w >> 20, 12)}"
    if op == 0x33:
        names = {(0, 0): "add", (0, 32): "sub", (1, 0): "sll", (2, 0): "slt", (3, 0): "sltu",
                 (4, 0): "xor", (5, 0): "srl", (5, 32): "sra", (6, 0): "or", (7, 0): "and"}
        return f"{names[(f3, f7)]} x{rd}, x{rs1}, x{rs2}"
    if op == 0x03:
        return f"{['lb', 'lh', 'lw', '?', 'lbu', 'lhu'][f3]} x{rd}, {sext(w >> 20, 12)}(x{rs1})"
    if op == 0x23:
        imm = sext(((w >> 25) << 5) | ((w >> 7) & 31), 12)
        return f"{['sb', 'sh', 'sw'][f3]} x{rs2}, {imm}(x{rs1})"
    if op == 0x63:
        return f"{['beq', 'bne', '', '', 'blt', 'bge', 'bltu', 'bgeu'][f3]} x{rs1}, x{rs2}, done"
    return f"{w:08x}"


def parse(path):
    rows = []
    for line in open(path):
        p = line.split()
        if p and p[0] == "T":
            c = int(p[1])
            pc, ifw, idw, exw, memw, wbw = (int(x, 16) for x in p[2:8])
            stall, fa, fb, fs, redir = (int(x) for x in p[8:13])
            rows.append(dict(c=c, pc=pc, w=[ifw, idw, exw, memw, wbw], stall=stall, fa=fa, fb=fb,
                             fs=fs, redir=redir))
    return rows


def track(trace):
    """Follow each fetched instruction through the stages using the hazard signals."""
    insts = []                  # dicts: pc, word, cells {cycle: stage}, notes
    occ = [None] * 5            # instance index in IF, ID, EX, MEM, WB
    prev = None
    for t in trace:
        if prev is None:
            occ = [None] * 5
        else:
            nxt = [None] * 5
            nxt[4], nxt[3] = occ[3], occ[2]
            nxt[2] = None if (prev["stall"] or prev["redir"]) else occ[1]
            nxt[1] = None if prev["redir"] else (occ[1] if prev["stall"] else occ[0])
            nxt[0] = occ[0] if (prev["stall"] and not prev["redir"]) else None
            occ = nxt
        if occ[0] is None:
            insts.append(dict(pc=t["pc"], word=t["w"][0], cells={}, flushed=False, notes=[]))
            occ[0] = len(insts) - 1
        for s, i in enumerate(occ):
            if i is not None:
                insts[i]["cells"].setdefault(t["c"], []).append(STAGES[s])
        # check against the words the simulator printed (a bubble prints as 0)
        for s in range(5):
            want = t["w"][s]
            got = insts[occ[s]]["word"] if occ[s] is not None else 0
            if s == 0:
                continue
            if got != want:
                raise SystemExit(f"cycle {t['c']} {STAGES[s]}: chart has {got:08x}, simulator {want:08x}")
        prev = t
        prev_occ = list(occ)
        # notes from this cycle's hazard signals
        if t["stall"] and occ[1] is not None:
            insts[occ[1]]["notes"].append("waits 1 cycle for the load")
            insts[occ[1]]["stall_cycle"] = t["c"] + 1
            if occ[0] is not None:
                insts[occ[0]]["stall_cycle"] = t["c"] + 1
        if occ[2] is not None:
            w = insts[occ[2]]["word"]
            src = {1: "EX/MEM", 2: "MEM/WB"}
            for sel, reg in ((t["fa"], (w >> 15) & 31), (t["fb"], (w >> 20) & 31)):
                if sel:
                    insts[occ[2]]["notes"].append(f"x{reg} forwarded from {src[sel]}")
        if t["redir"] and occ[2] is not None:
            if insts[occ[2]]["word"] != HALT:
                insts[occ[2]]["notes"].append("taken, so the next 2 are flushed")
            for s in (0, 1):
                if occ[s] is not None:
                    insts[occ[s]]["flushed"] = True
        del prev_occ
    return insts


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;")


def draw(insts, ncycles, path):
    # keep instructions up to and including the first halt
    end = next(i for i, x in enumerate(insts) if x["word"] == HALT)
    rows = insts[:end + 1]
    lab_w, cell, ch, gap = 200, 48, 30, 8
    x0, y0 = 30 + lab_w, 120
    note_x = x0 + ncycles * cell + 24
    W = note_x + 470
    H = y0 + len(rows) * (ch + gap) + 70
    fills = {"IF": "#E3E9EF", "ID": "#D3DEE8", "EX": "#0F1B2A", "MEM": "#2E4A6B", "WB": "#0A7488"}
    inks = {"IF": "#0F1B2A", "ID": "#0F1B2A", "EX": "#FFFFFF", "MEM": "#FFFFFF", "WB": "#FFFFFF"}
    o = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" '
         f'font-family="IBM Plex Sans, Segoe UI, Arial, sans-serif">',
         "<style>@import url('https://fonts.googleapis.com/css2?family=Archivo:wght@700&amp;"
         "family=IBM+Plex+Mono:wght@400;500&amp;family=IBM+Plex+Sans:wght@400;600&amp;display=swap');"
         ".m{font-family:'IBM Plex Mono',Consolas,monospace}"
         ".t{font-family:Archivo,'IBM Plex Sans',sans-serif}</style>",
         f'<rect width="{W}" height="{H}" fill="#FFFFFF"/>',
         '<text x="30" y="44" class="t" font-size="24" font-weight="700" fill="#0F1B2A">'
         'Pipeline chart from simulation</text>',
         '<text x="30" y="70" font-size="15" fill="#4B5A6B">programs/12_pipeline_demo.s on '
         'top_pipeline, traced cycle by cycle in Icarus Verilog (tb/trace_tb.sv)</text>']
    for c in range(1, ncycles + 1):
        o.append(f'<text x="{x0 + (c - 1) * cell + cell / 2}" y="{y0 - 14}" font-size="12" '
                 f'text-anchor="middle" fill="#4B5A6B" class="m">{c}</text>')
    o.append(f'<text x="{x0 - 12}" y="{y0 - 14}" font-size="12" text-anchor="end" fill="#4B5A6B">cycle</text>')
    for r, ins in enumerate(rows):
        y = y0 + r * (ch + gap)
        dim = ins["flushed"]
        col = "#8A97A6" if dim else "#0F1B2A"
        o.append(f'<text x="30" y="{y + 20}" font-size="14" class="m" fill="{col}">{esc(disasm(ins["word"]))}</text>')
        for c, stages in ins["cells"].items():
            if c > ncycles:
                continue
            st = stages[0]
            x = x0 + (c - 1) * cell
            stalled = ins.get("stall_cycle") == c
            if dim:
                fill, ink, stroke = "#FFFFFF", "#8A97A6", ' stroke="#B7C2CD" stroke-dasharray="4 3"'
            elif stalled:
                fill, ink, stroke = "#FBF1DC", "#A86A12", ' stroke="#A86A12"'
            else:
                fill, ink, stroke = fills[st], inks[st], ""
            o.append(f'<rect x="{x + 2}" y="{y}" width="{cell - 4}" height="{ch}" rx="5" fill="{fill}"{stroke}/>')
            o.append(f'<text x="{x + cell / 2}" y="{y + 20}" font-size="12" font-weight="600" '
                     f'text-anchor="middle" fill="{ink}">{st}</text>')
        note = "flushed, never reaches EX" if dim else "; ".join(dict.fromkeys(ins["notes"]))
        if ins["word"] == HALT:
            note = "end of program (a jump to itself)"
        o.append(f'<text x="{note_x}" y="{y + 20}" font-size="13" fill="{"#8A97A6" if dim else "#4B5A6B"}">'
                 f'{esc(note)}</text>')
    ly = H - 30
    items = [("#FBF1DC", "#A86A12", "stall: held for a cycle"), ("#FFFFFF", "#8A97A6", "flushed")]
    lx = 30
    for fill, stroke, label in items:
        dash = ' stroke-dasharray="4 3"' if label == "flushed" else ""
        o.append(f'<rect x="{lx}" y="{ly - 14}" width="28" height="18" rx="4" fill="{fill}" stroke="{stroke}"{dash}/>')
        o.append(f'<text x="{lx + 38}" y="{ly}" font-size="13" fill="#4B5A6B">{label}</text>')
        lx += 240
    o.append(f'<text x="{lx}" y="{ly}" font-size="13" fill="#4B5A6B">{ncycles} cycles for '
             f'{sum(1 for x in rows if not x["flushed"])} instructions</text>')
    o.append("</svg>")
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(o) + "\n")


def main():
    trace = parse(os.path.join(ROOT, "docs", "pipeline_trace.txt"))
    words = assemble(open(os.path.join(ROOT, "programs", "12_pipeline_demo.s")).read())
    insts = track(trace)
    for ins in insts:                         # IF words must match the program at that pc
        idx = ins["pc"] // 4
        want = words[idx] if idx < len(words) else 0x13
        assert ins["word"] == want, (hex(ins["pc"]), hex(ins["word"]), hex(want))
    draw(insts, len(trace), os.path.join(ROOT, "docs", "pipeline_trace.svg"))
    print(f"chart matches the simulator on all {len(trace)} cycles; wrote docs/pipeline_trace.svg")


if __name__ == "__main__":
    main()
