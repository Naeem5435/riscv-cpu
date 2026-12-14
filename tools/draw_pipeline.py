"""Draws the datapath of rtl/top_pipeline.sv as docs/pipeline.svg.

Every block, wire and signal name matches the RTL. Coordinates are set by
hand so the wires stay straight and readable.

Run: python tools/draw_pipeline.py
"""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W, H = 1800, 1150

NAVY, INK2, LINE = "#0F1B2A", "#4B5A6B", "#C9D2DB"
TEAL, AMBER = "#0A7488", "#A86A12"
REG_FILL, CTRL_FILL = "#E3E9EF", "#FBF1DC"

out = []


def add(s):
    out.append(s)


def text(x, y, s, size=12, cls="sig", anchor="start", weight=None, fill=None):
    extra = ""
    if weight:
        extra += f' font-weight="{weight}"'
    if fill:
        extra += f' fill="{fill}"'
    add(f'<text x="{x}" y="{y}" class="{cls}" font-size="{size}" text-anchor="{anchor}"{extra}>{s}</text>')


def wire(points, kind="data", arrow=True):
    pts = " ".join(f"{x},{y}" for x, y in points)
    marker = f' marker-end="url(#a-{kind})"' if arrow else ""
    add(f'<polyline points="{pts}" class="w-{kind}"{marker}/>')


def dot(x, y, kind="data"):
    color = {"data": NAVY, "fwd": TEAL, "ctrl": AMBER}[kind]
    add(f'<circle cx="{x}" cy="{y}" r="3.6" fill="{color}"/>')


def block(x, y, w, h, title, module=None, kind="block", title_dy=0):
    cls = "blk" if kind == "block" else "unit"
    add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="6" class="{cls}"/>')
    cy = y + h / 2 + title_dy
    if module:
        text(x + w / 2, cy - 2, title, 15, "lbl", "middle", 600)
        text(x + w / 2, cy + 15, module, 11, "mod", "middle")
    else:
        text(x + w / 2, cy + 5, title, 15, "lbl", "middle", 600)


def mux(x, y0, y1, ins, w=24):
    """ins: list of (y, label). The output is at the middle of the right edge."""
    add(f'<polygon points="{x},{y0} {x + w},{y0 + 12} {x + w},{y1 - 12} {x},{y1}" class="mux"/>')
    for y, lab in ins:
        text(x + 6, y + 4, lab, 10, "muxn")
    return (x + w, (y0 + y1) / 2)


def adder(x, y, label="+4"):
    add(f'<rect x="{x}" y="{y}" width="50" height="50" rx="25" class="blk"/>')
    text(x + 25, y + 30, label, 15, "lbl", "middle", 600)


def pipe_reg(x, name):
    add(f'<rect x="{x}" y="345" width="26" height="580" rx="4" class="preg"/>')
    text(x + 13, 950, name, 13, "lbl", "middle", 600)


def ctrl_box(x, rows):
    h = 27 * len(rows)
    add(f'<rect x="{x}" y="250" width="54" height="{h}" rx="4" class="cbox"/>')
    for i, r in enumerate(rows):
        if i:
            add(f'<line x1="{x}" y1="{250 + 27 * i}" x2="{x + 54}" y2="{250 + 27 * i}" class="cdiv"/>')
        text(x + 27, 250 + 27 * i + 18, r, 11, "ctl", "middle", 600)


# ---------------------------------------------------------------- frame
add(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" '
    f'font-family="IBM Plex Sans, Segoe UI, Arial, sans-serif">')
add("""<style>
@import url('https://fonts.googleapis.com/css2?family=Archivo:wght@700&amp;family=IBM+Plex+Mono:wght@400;500&amp;family=IBM+Plex+Sans:wght@400;600&amp;display=swap');
.lbl { fill: #0F1B2A; }
.mod, .sig, .muxn, .ctl, .lane { font-family: 'IBM Plex Mono', Consolas, monospace; }
.mod { fill: #4B5A6B; }
.sig { fill: #4B5A6B; }
.lane { fill: #0A7488; }
.ctl { fill: #A86A12; }
.muxn { fill: #4B5A6B; }
.ttl { font-family: Archivo, 'IBM Plex Sans', sans-serif; fill: #0F1B2A; }
.blk { fill: #FFFFFF; stroke: #0F1B2A; stroke-width: 1.6; }
.unit { fill: #FBF1DC; stroke: #A86A12; stroke-width: 1.6; }
.mux { fill: #FFFFFF; stroke: #0F1B2A; stroke-width: 1.6; }
.preg { fill: #E3E9EF; stroke: #0F1B2A; stroke-width: 1.6; }
.cbox { fill: #FBF1DC; stroke: #A86A12; stroke-width: 1.4; }
.cdiv { stroke: #A86A12; stroke-width: 1; }
.w-data { fill: none; stroke: #0F1B2A; stroke-width: 1.8; stroke-linejoin: round; }
.w-fwd { fill: none; stroke: #0A7488; stroke-width: 2.2; stroke-linejoin: round; }
.w-ctrl { fill: none; stroke: #A86A12; stroke-width: 1.5; stroke-dasharray: 6 4; stroke-linejoin: round; }
</style>""")
add("<defs>")
for kind, color in (("data", NAVY), ("fwd", TEAL), ("ctrl", AMBER)):
    add(f'<marker id="a-{kind}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" '
        f'orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" fill="{color}"/></marker>')
add("</defs>")
add(f'<rect width="{W}" height="{H}" fill="#FFFFFF"/>')

# stage columns
stages = [(20, 330, "IF", "Fetch"), (356, 702, "ID", "Decode"), (728, 1182, "EX", "Execute"),
          (1208, 1472, "MEM", "Memory"), (1498, 1780, "WB", "Write back")]
for i, (x0, x1, short, name) in enumerate(stages):
    fill = "#F3F6F9" if i % 2 == 0 else "#FAFBFC"
    add(f'<rect x="{x0}" y="88" width="{x1 - x0}" height="{H - 108}" fill="{fill}"/>')
    add(f'<text x="{x0 + 16}" y="122" class="ttl" font-size="20" font-weight="700">{short}'
        f'<tspan font-family="IBM Plex Sans, sans-serif" font-weight="400" fill="#4B5A6B" '
        f'font-size="15" dx="8">{name}</tspan></text>')

add('<text x="20" y="44" class="ttl" font-size="26" font-weight="700">RV32I five-stage pipeline</text>')
text(20, 70, "Datapath of top_pipeline.sv: forwarding into EX and MEM, a one-cycle load-use stall, "
     "and a two-instruction flush on taken branches and jumps", 15, "lbl", fill=INK2)

# ---------------------------------------------------------------- pipeline registers
for x, name in ((330, "IF/ID"), (702, "ID/EX"), (1182, "EX/MEM"), (1472, "MEM/WB")):
    pipe_reg(x, name)
ctrl_box(688, ["WB", "M", "EX"])
ctrl_box(1168, ["WB", "M"])
ctrl_box(1458, ["WB"])

# ---------------------------------------------------------------- IF
pc_mux_out = mux(62, 480, 570, [(500, "0"), (550, "1")])
add('<rect x="120" y="495" width="60" height="60" rx="6" class="blk"/>')
text(150, 530, "PC", 16, "lbl", "middle", 600)
text(150, 575, "program_counter", 10, "mod", "middle")
add('<rect x="220" y="470" width="90" height="150" rx="6" class="blk"/>')
text(265, 568, "Instruction", 14, "lbl", "middle", 600)
text(265, 586, "memory", 14, "lbl", "middle", 600)
text(265, 604, "inst_mem", 10, "mod", "middle")
adder(215, 340)

wire([pc_mux_out, (120, 525)])
wire([(180, 525), (220, 525)])
dot(200, 525)
wire([(200, 525), (200, 430), (330, 430)])
dot(200, 430)
wire([(200, 430), (200, 365), (215, 365)])
wire([(265, 365), (290, 365), (290, 315), (42, 315), (42, 500), (62, 500)])
text(48, 308, "pc + 4", 11, "sig")
wire([(310, 540), (330, 540)])
text(262, 424, "pc", 11, "sig")

# ---------------------------------------------------------------- ID
block(420, 150, 180, 60, "Hazard detection", "hazard_detection", "unit")
block(420, 252, 160, 66, "Control", "control_unit", "unit")
block(440, 470, 160, 220, "Register file", "reg_file", title_dy=-6)
block(470, 722, 110, 56, "Immediate", "imm_gen")

# instruction bus
wire([(356, 540), (440, 540)])
dot(385, 540)
wire([(385, 540), (385, 192), (420, 192)])
dot(385, 285)
wire([(385, 285), (420, 285)])
dot(385, 500)
wire([(385, 500), (440, 500)])
wire([(385, 540), (385, 900), (702, 900)], arrow=False)
dot(385, 750)
wire([(385, 750), (470, 750)])
text(392, 532, "inst", 11, "sig")
text(446, 504, "rs1", 10, "sig")
text(446, 544, "rs2", 10, "sig")
text(446, 619, "rd", 10, "sig")
text(446, 659, "data", 10, "sig")
text(594, 514, "data1", 10, "sig", "end")
text(594, 604, "data2", 10, "sig", "end")

wire([(356, 430), (702, 430)], arrow=False)
wire([(600, 510), (702, 510)], arrow=False)
wire([(600, 600), (702, 600)], arrow=False)
wire([(580, 750), (702, 750)], arrow=False)
wire([(580, 285), (688, 285)], kind="ctrl")

# hazard unit outputs
wire([(420, 165), (150, 165), (150, 495)], kind="ctrl")
text(160, 158, "PCWrite", 11, "ctl")
wire([(420, 180), (343, 180), (343, 345)], kind="ctrl")
text(349, 212, "write,", 11, "ctl")
text(349, 226, "flush", 11, "ctl")
wire([(580, 210), (580, 232), (715, 232), (715, 250)], kind="ctrl")
text(612, 226, "flush (bubble)", 11, "ctl")
# hazard unit inputs from EX
wire([(640, 162), (600, 162)], kind="ctrl")
text(646, 166, "MemRead, rd from EX", 11, "ctl")
wire([(640, 196), (600, 196)], kind="ctrl")
text(646, 200, "redirect from EX", 11, "ctl")
# write enable into the register file
wire([(560, 440), (560, 470)], kind="ctrl")
text(566, 448, "RegWEn (WB)", 11, "ctl")

# ---------------------------------------------------------------- EX
fa_out = mux(800, 485, 575, [(510, "0"), (530, "1"), (550, "2")])
fb_out = mux(800, 580, 660, [(600, "0"), (620, "1"), (640, "2")])
text(812, 476, "fwd_a", 11, "ctl", "middle")
text(812, 677, "fwd_b", 11, "ctl", "middle")
asel_out = mux(940, 405, 555, [(430, "1"), (530, "0")])
bsel_out = mux(940, 600, 776, [(620, "0"), (750, "1")])
text(952, 398, "ASel", 11, "ctl", "middle")
text(952, 593, "BSel", 11, "ctl", "middle")

wire([(728, 510), (800, 510)])
wire([(728, 600), (800, 600)])
wire([(728, 430), (940, 430)])
wire([(728, 750), (940, 750)])
wire([(728, 900), (1182, 900)], arrow=False)
text(735, 892, "inst", 11, "sig")

wire([fa_out, (940, 530)])
wire([fb_out, (940, 620)])
text(832, 524, "rs1", 10, "sig")
text(832, 614, "rs2", 10, "sig")

# ALU
add('<polygon points="1010,440 1085,500 1085,640 1010,700 1010,590 1030,570 1010,550" class="blk"/>')
text(1056, 568, "ALU", 16, "lbl", "middle", 600)
text(1056, 586, "alu_logic", 10, "mod", "middle")
text(1050, 452, "ALUSel", 11, "ctl")
wire([asel_out, (1010, asel_out[1])])
wire([bsel_out, (1010, bsel_out[1])])
wire([(1085, 570), (1182, 570)], arrow=False)
dot(1120, 570)

# pc + 4 in EX (link value for jal and jalr)
dot(900, 430)
wire([(900, 430), (900, 360), (1000, 360)])
adder(1000, 335)
wire([(1050, 360), (1182, 360)], arrow=False)

# branch compare and decision
dot(850, 530)
wire([(850, 530), (850, 830), (880, 830)])
dot(865, 620)
wire([(865, 620), (865, 856), (880, 856)])
dot(865, 780)
wire([(865, 780), (1182, 780)], arrow=False)
text(990, 773, "store data", 11, "sig")
block(880, 815, 100, 56, "Compare", "branch_comp")
text(930, 808, "BrUn", 11, "ctl", "middle")
block(1000, 815, 100, 56, "Taken?", None)
text(1050, 862, "Branch, Jump", 9, "mod", "middle")
wire([(980, 843), (1000, 843)])
wire([(1080, 871), (1080, 1100), (74, 1100), (74, 562)], kind="ctrl")
text(1088, 890, "redirect", 11, "ctl")
text(120, 1094, "redirect: take the target, flush IF/ID and ID/EX", 11, "ctl")

# branch / jump target back to the PC
wire([(1120, 570), (1120, 1075), (30, 1075), (30, 550), (62, 550)])
text(1126, 610, "target", 11, "sig")
text(120, 1069, "branch / jump target (bit 0 cleared)", 11, "sig")

# control fields used in EX
wire([(742, 317), (790, 317)], kind="ctrl")
text(796, 321, "ASel, BSel, ALUSel, BrUn, Branch, Jump", 11, "ctl")
wire([(742, 263), (1168, 263)], kind="ctrl")
wire([(742, 290), (1168, 290)], kind="ctrl")

# forwarding unit
block(880, 916, 190, 54, "Forwarding unit", "fwd_logic", "unit")
dot(975, 900)
wire([(975, 900), (975, 916)])

# ---------------------------------------------------------------- MEM
block(1290, 520, 120, 270, "Data memory", "data_mem", title_dy=40)
text(1296, 574, "addr", 10, "sig")
text(1296, 759, "data", 10, "sig")
text(1404, 644, "read", 10, "sig", "end")
st_out = mux(1240, 705, 805, [(730, "1"), (780, "0")], w=22)
text(1268, 818, "fwd_store", 11, "ctl")

wire([(1208, 360), (1472, 360)], arrow=False)
text(1216, 352, "pc + 4", 11, "sig")
wire([(1208, 570), (1290, 570)])
dot(1265, 570)
wire([(1265, 570), (1265, 490), (1472, 490)], arrow=False)
text(1216, 562, "alu", 11, "sig")
wire([(1208, 780), (1240, 780)])
wire([st_out, (1290, st_out[1])])
wire([(1410, 640), (1472, 640)], arrow=False)
wire([(1208, 900), (1472, 900)], arrow=False)
wire([(1222, 290), (1350, 290), (1350, 520)], kind="ctrl")
text(1356, 512, "MemRW", 11, "ctl")
wire([(1222, 263), (1458, 263)], kind="ctrl")

# ---------------------------------------------------------------- WB
wb_out = mux(1600, 420, 640, [(450, "2"), (530, "1"), (610, "0")], w=26)
wire([(1498, 360), (1560, 360), (1560, 450), (1600, 450)])
wire([(1498, 490), (1578, 490), (1578, 530), (1600, 530)])
wire([(1498, 640), (1588, 640), (1588, 610), (1600, 610)])
text(1506, 352, "pc + 4", 11, "sig")
text(1506, 482, "alu", 11, "sig")
text(1506, 632, "mem", 11, "sig")
wire([(1512, 263), (1613, 263), (1613, 424)], kind="ctrl")
text(1620, 300, "WBSel", 11, "ctl")
text(1520, 244, "RegWEn goes back to the register file", 10, "ctl")
wire([wb_out, (1700, 530), (1700, 1025)], kind="fwd", arrow=False)
text(1646, 522, "wb_data", 11, "lane")

# ---------------------------------------------------------------- feedback lanes
# EX/MEM result forwarded into EX
dot(1222, 570)
wire([(1222, 570), (1222, 1000), (765, 1000), (765, 530), (800, 530)], kind="fwd")
dot(765, 620, "fwd")
wire([(765, 620), (800, 620)], kind="fwd")
text(1066, 994, "EX/MEM result forwarded to EX", 11, "lane", "end")
# write-back data: register file, EX forwarding, store data in MEM
wire([(1700, 1025), (425, 1025), (425, 655), (440, 655)], kind="fwd")
dot(780, 1025, "fwd")
wire([(780, 1025), (780, 550), (800, 550)], kind="fwd")
dot(780, 640, "fwd")
wire([(780, 640), (800, 640)], kind="fwd")
dot(1232, 1025, "fwd")
wire([(1232, 1025), (1232, 730), (1240, 730)], kind="fwd")
text(1690, 1019, "write-back data", 11, "lane", "end")
# destination register from WB
wire([(1498, 900), (1530, 900), (1530, 1050), (410, 1050), (410, 615), (440, 615)], kind="fwd")
text(1520, 1044, "rd of the instruction in WB", 11, "lane", "end")
text(1506, 892, "inst", 11, "sig")

# ---------------------------------------------------------------- legend
lx, ly = 1530, 720
add(f'<rect x="{lx - 14}" y="{ly - 30}" width="252" height="126" rx="8" fill="#FFFFFF" stroke="{LINE}"/>')
for i, (kind, label) in enumerate((("data", "datapath"), ("fwd", "forwarding and write-back"),
                                   ("ctrl", "control"))):
    y = ly + i * 30
    wire([(lx, y), (lx + 44, y)], kind=kind)
    text(lx + 56, y + 4, label, 13, "lbl")
add(f'<rect x="{lx + 2}" y="{ly + 78}" width="26" height="14" rx="3" class="preg"/>')
text(lx + 56, ly + 90, "pipeline register", 13, "lbl")

add("</svg>")

os.makedirs(os.path.join(ROOT, "docs"), exist_ok=True)
path = os.path.join(ROOT, "docs", "pipeline.svg")
with open(path, "w", encoding="utf-8", newline="\n") as f:
    f.write("\n".join(out) + "\n")
print("wrote", os.path.relpath(path, ROOT))
