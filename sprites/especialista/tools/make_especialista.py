# Gera o modelo 3D do especialista (GLB) com as animacoes Idle, Walk e Attack.
# Uso: python3 make_especialista.py caucasiana|negra saida.glb
import json, math, struct, sys

VERSOES = {
    "caucasiana": dict(pele="efb995", nariz="e0a27c", cabelo="a3521c", boca="a85a4a", tranca=False),
    "negra": dict(pele="8f5733", nariz="774527", cabelo="1c1512", boca="4d231c", tranca=True),
}
versao, saida = sys.argv[1], sys.argv[2]
V = VERSOES[versao]

# ------------------------------------------------------------------ glTF
bin_ = bytearray(); views = []; acc = []; mats = []; mi = {}; meshes = []; nodes = []; anims = []

def add(fmt, rows, typ, ct, mm=False):
    while len(bin_) % 4: bin_.append(0)
    o = len(bin_)
    for r in rows: bin_.extend(struct.pack("<" + fmt * len(r), *r))
    views.append(dict(buffer=0, byteOffset=o, byteLength=len(bin_) - o))
    a = dict(bufferView=len(views) - 1, componentType=ct, count=len(rows), type=typ)
    if mm: a["min"] = [min(c) for c in zip(*rows)]; a["max"] = [max(c) for c in zip(*rows)]
    acc.append(a)
    return len(acc) - 1

def mat(h):
    if h not in mi:
        c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
        lin = [x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4 for x in c]
        mi[h] = len(mats)
        mats.append(dict(name=h, pbrMetallicRoughness=dict(baseColorFactor=lin + [1])))
    return mi[h]

# ------------------------------------------------------------------ geometria
def spin(p, ax, deg):
    a = math.radians(deg); c, s = math.cos(a), math.sin(a); x, y, z = p
    if ax == "x": return (x, y * c - z * s, y * s + z * c)
    if ax == "y": return (x * c + z * s, y, z * c - x * s)
    return (x * c - y * s, x * s + y * c, z)

def prism(r1, r2, h, n, off, sx=1, sz=1, rot=0, turn=()):
    P = []; N = []; I = []
    def place(q):
        for ax, deg in turn: q = spin(q, ax, deg)
        return tuple(q[i] + off[i] for i in range(3))
    def face(pts):
        pts = [place(q) for q in pts]
        u = [pts[1][i] - pts[0][i] for i in range(3)]; w = [pts[-1][i] - pts[0][i] for i in range(3)]
        nn = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]]
        l = math.sqrt(sum(x * x for x in nn)) or 1
        b = len(P)
        for q in pts: P.append(q); N.append(tuple(x / l for x in nn))
        for k in range(1, len(pts) - 1): I.extend([b, b + k, b + k + 1])
    ring = lambda r, y: [(r * math.sin(rot + 2 * math.pi * k / n) * sx, y, r * math.cos(rot + 2 * math.pi * k / n) * sz) for k in range(n)]
    A = ring(r1, -h / 2); B = ring(r2, h / 2)
    for k in range(n):
        j = (k + 1) % n
        face([A[k], A[j], B[k]] if r2 < 1e-6 else [A[k], A[j], B[j], B[k]])
    face(A[::-1])
    if r2 > 1e-6: face(B)
    return P, N, I

def box(x, y, z, off, turn=()): return prism(math.sqrt(.5), math.sqrt(.5), y, 4, off, x, z, math.pi / 4, turn)
def taper(x1, x2, y, z1, off, turn=()):
    # caixa com base de largura x1 e topo de largura x2
    return prism(math.sqrt(.5) * x1, math.sqrt(.5) * x2, y, 4, off, 1, z1 / x1, math.pi / 4, turn)

F = 1.1   # escala geral, para a altura combinar com a do cavaleiro
def grow(parts, k): return [(([tuple(c * k for c in p) for p in P], N, I), color) for (P, N, I), color in parts]

def node(name, parts, t=(0, 0, 0), children=(), r=None):
    prims = []; t = [c * F for c in t]
    for (P, N, I), color in grow(parts, F):
        prims.append(dict(attributes=dict(POSITION=add("f", P, "VEC3", 5126, True), NORMAL=add("f", N, "VEC3", 5126)),
                          indices=add("H", [(i,) for i in I], "SCALAR", 5123), material=mat(color)))
    n = dict(name=name, translation=list(t))
    if r: n["rotation"] = r
    if prims: meshes.append(dict(name=name, primitives=prims)); n["mesh"] = len(meshes) - 1
    if children: n["children"] = list(children)
    nodes.append(n)
    return len(nodes) - 1

def q(ax, deg):
    v = [0, 0, 0, math.cos(math.radians(deg) / 2)]
    v["xyz".index(ax)] = math.sin(math.radians(deg) / 2)
    return v
def mul(a, b):
    x, y, z, w = a; X, Y, Z, W = b
    return [w * X + x * W + y * Z - z * Y, w * Y - x * Z + y * W + z * X, w * Z + x * Y - y * X + z * W, w * W - x * X - y * Y - z * Z]
def eul(x=0, y=0, z=0): return mul(q("y", y), mul(q("x", x), q("z", z)))

# ------------------------------------------------------------------ cores
CAPUZ, CAPUZ2, TUNICA, CALCA = "2f7a6b", "1f574e", "3d4663", "2b3044"
COURO, COURO2, LENCO, ACO, OURO = "5d5866", "463a45", "c4482f", "eef3f8", "e0b040"
PELE, NARIZ, CABELO, BOCA = V["pele"], V["nariz"], V["cabelo"], V["boca"]

# ------------------------------------------------------------------ corpo
def dagger(name, r):
    return node(name, [
        (taper(.085, .06, .34, .03, (0, .27, 0)), ACO), (prism(.043, 0, .13, 4, (0, .505, 0), 1, .5, math.pi / 4), ACO),
        (box(.2, .05, .07, (0, .085, 0)), OURO), (box(.05, .16, .05, (0, 0, 0)), COURO2), (box(.075, .05, .075, (0, -.1, 0)), OURO)],
        (0, -.31, .02), r=r)
dagR = dagger("DagaR", q("x", 105))   # lamina para a frente
dagL = dagger("DagaL", q("x", -100))  # empunhadura invertida

def arm(s, x, dag):
    fore = node("Forearm" + s, [(box(.105, .12, .115, (0, -.04, 0)), PELE), (taper(.125, .145, .17, .14, (0, -.165, 0)), COURO),
                                (box(.115, .11, .125, (0, -.3, .01)), PELE)], (0, -.29, 0), [dag])
    return node("Arm" + s, [(prism(.13, .09, .15, 6, (0, .01, 0)), COURO), (box(.12, .28, .13, (0, -.16, 0)), TUNICA)], (x, .47, 0), [fore])
armR, armL = arm("R", -.27, dagR), arm("L", .27, dagL)

face = [(box(.3, .33, .27, (0, .17, 0)), PELE), (box(.055, .09, .05, (0, .135, .15)), NARIZ), (box(.11, .025, .02, (0, .05, .135)), BOCA)]
for sx in (-1, 1):
    face += [(box(.095, .07, .02, (.075 * sx, .195, .135)), "f7f3ec"), (box(.045, .07, .02, (.062 * sx, .195, .142)), "17181f"),
             (box(.1, .025, .025, (.077 * sx, .252, .138), [("z", 10 * sx)]), CABELO)]
if V["tranca"]:   # dreads curtos caindo sobre a testa e as temporas
    for x, h in ((-.12, .08), (-.06, .05), (0, .065), (.06, .05), (.12, .08)): face.append((box(.045, h, .04, (x, .352 - h / 2, .14)), CABELO))
    for sx in (-1, 1): face.append((box(.03, .12, .06, (.147 * sx, .27, .1)), CABELO))
else:             # franja lisa de lado
    face += [(box(.2, .07, .05, (-.04, .325, .14), [("z", 10)]), CABELO), (box(.12, .06, .05, (.09, .325, .14), [("z", -14)]), CABELO)]
    for sx in (-1, 1): face.append((box(.03, .13, .06, (.147 * sx, .265, .1)), CABELO))
hood = [(box(.055, .42, .25, (-.18, .18, -.075)), CAPUZ), (box(.055, .42, .25, (.18, .18, -.075)), CAPUZ), (box(.4, .42, .08, (0, .18, -.17)), CAPUZ),
        (taper(.415, .26, .13, .39, (0, .42, -.01)), CAPUZ), (box(.41, .04, .03, (0, .372, .165)), CAPUZ2),
        (prism(.17, 0, .3, 4, (0, .43, -.24), 1, .8, math.pi / 4, [("x", -118)]), CAPUZ)]
head = node("Head", grow(face + hood, 1.27), (0, .57, 0))

cape = node("Cape", [(taper(.2, .3, .62, .035, (-.085, -.31, 0), [("z", -5)]), CAPUZ), (taper(.2, .3, .54, .035, (.085, -.27, -.012), [("z", 5)]), CAPUZ2)], (0, .5, -.17))
torso = node("Torso", [
    (taper(.32, .42, .46, .24, (0, .27, 0)), TUNICA), (box(.075, .54, .03, (0, .28, .145), [("z", 38)]), COURO),
    (box(.09, .07, .04, (.045, .33, .155), [("z", 38)]), OURO), (box(.075, .54, .03, (0, .28, -.145), [("z", -38)]), COURO),
    (prism(.23, .16, .1, 8, (0, .5, 0), 1.1, .95), LENCO), (box(.09, .24, .04, (.1, .42, .165), [("z", 8)]), LENCO)],
    (0, .1, 0), [head, armR, armL, cape])

T, SH, ANK = .40, .36, .085   # coxa, canela, altura do tornozelo
def leg(s, x):
    foot = node("Foot" + s, [(box(.135, .09, .27, (0, -.04, .055)), COURO2)], (0, -SH, 0))
    shin = node("Shin" + s, [(taper(.12, .15, .34, .15, (0, -.17, 0)), COURO2), (box(.165, .06, .17, (0, -.03, 0)), COURO)], (0, -T, 0), [foot])
    return node("Leg" + s, [(taper(.14, .175, .42, .19, (0, -.19, 0)), CALCA)] + ([(box(.05, .12, .15, (-.09, -.2, 0)), COURO)] if s == "R" else []), (x, 0, 0), [shin]), shin, foot
(lr, sr, fr), (ll, sl, fl) = leg("R", -.1), leg("L", .1)
hips = node("Hips", [(box(.34, .17, .25, (0, .03, 0)), CALCA), (box(.375, .075, .285, (0, .11, 0)), COURO), (box(.09, .085, .03, (0, .11, .15)), OURO),
                     (box(.09, .12, .1, (.2, .06, .05)), COURO2), (taper(.13, .16, .26, .03, (0, -.05, .145)), CAPUZ)], (0, .84, 0), [torso, lr, ll])
root = node("Especialista_" + versao.capitalize(), [], (0, 0, 0), [hips])

# ------------------------------------------------------------------ animacao
S = lambda t: math.sin(2 * math.pi * t)
C = lambda t: math.cos(2 * math.pi * t)

def ik(hy, hz, z, y):
    """Angulos de coxa e joelho para o tornozelo chegar em (z, y), com o quadril em (hz, hy)."""
    dy, dz = hy - y, z - hz
    d = min(T + SH - .002, math.hypot(dy, dz))
    a = math.acos((T * T + d * d - SH * SH) / (2 * T * d)); k = math.pi - math.acos((T * T + SH * SH - d * d) / (2 * T * SH))
    return -math.degrees(math.atan2(dz, dy) + a), math.degrees(k)

def key(t, ks):
    for (a, x), (b, y) in zip(ks, ks[1:]):
        if t <= b:
            u = (t - a) / (b - a); u = u * u * (3 - 2 * u)
            return tuple(p + (r - p) * u for p, r in zip(x, y))
    return ks[-1][1]

NAMES = dict(torso=torso, head=head, cape=cape, armR=armR, armL=armL, foreR=armR, foreL=armL)
fore = {s: next(i for i, n in enumerate(nodes) if n["name"] == "Forearm" + s) for s in "RL"}

def clip(name, dur, steps, pose):
    ts = add("f", [(dur * i / steps,) for i in range(steps + 1)], "SCALAR", 5126, True)
    rot = {}; pos = []
    for i in range(steps + 1):
        p = pose((i % steps) / steps)
        hx, hy, hz = p["hips"]; pos.append((hx * F, hy * F, hz * F))
        r = {torso: eul(*p["torso"]), head: eul(*p["head"]), cape: eul(*p["cape"]), armR: eul(*p["armR"]), armL: eul(*p["armL"]),
             fore["R"]: q("x", p["foreR"]), fore["L"]: q("x", p["foreL"])}
        for (l, s, f), (z, lift, toe, side) in zip(((lr, sr, fr), (ll, sl, fl)), (p["footR"], p["footL"])):
            a, k = ik(hy, hz, z, ANK + lift)
            r[l] = mul(q("z", side), q("x", a)); r[s] = q("x", k); r[f] = q("x", toe - a - k)
        for n, v in r.items():
            tr = rot.setdefault(n, [])
            if tr and sum(a * b for a, b in zip(tr[-1], v)) < 0: v = [-x for x in v]
            tr.append(v)
    s = [dict(input=ts, output=add("f", pos, "VEC3", 5126), interpolation="LINEAR")]
    c = [dict(sampler=0, target=dict(node=hips, path="translation"))]
    for n, v in rot.items():
        s.append(dict(input=ts, output=add("f", v, "VEC4", 5126), interpolation="LINEAR"))
        c.append(dict(sampler=len(s) - 1, target=dict(node=n, path="rotation")))
    anims.append(dict(name=name, samplers=s, channels=c))

def idle(t):   # guarda baixa, peso trocando de perna, olhar vigiando os lados
    return dict(hips=(.025 * S(t), .72 + .015 * C(2 * t), 0), torso=(17 + 1.5 * C(2 * t), -10 + 3 * S(t), 0), head=(-23, 10 + 16 * S(t), 0),
                cape=(6 + 3 * S(t + .25), 0, 2 * S(t)), armR=(-22 + 4 * S(t), 0, -20), foreR=-62 + 5 * C(t), armL=(-30 - 4 * S(t), 0, 20), foreL=-70 + 5 * S(t),
                footR=(-.17, 0, 0, -5), footL=(.15, 0, 0, 6))

def walk(t):   # passo de gato: tronco baixo, pes quase em linha, passada longa
    def foot(u):
        u %= 1
        if u < .55: return (.32 - .64 * u / .55, 0, 0)
        v = (u - .55) / .45; e = v * v * (3 - 2 * v)
        return (-.32 + .64 * e, .17 * math.sin(math.pi * v), 38 * math.sin(math.pi * v) * (1 - v) * 1.5 - 14 * v * math.sin(math.pi * v))
    return dict(hips=(.03 * S(t - .02), .69 + .025 * C(2 * t + .5), 0), torso=(28 + 2 * C(2 * t), 11 * C(t), -3 * S(t)), head=(-35 - 2 * C(2 * t), -9 * C(t), 0),
                cape=(24 + 7 * S(2 * t), 0, 4 * S(t)), armR=(12 + 24 * C(t), 0, -17), foreR=-52 - 10 * C(t), armL=(12 - 24 * C(t), 0, 17), foreL=-52 + 10 * C(t),
                footR=(*foot(t), 5), footL=(*foot(t + .5), -5))

def attack(t):   # recolhe, avanca com estocada da direita, cruza o corte da esquerda e recua
    k = lambda *ks: key(t, ks)
    hips = k((0, (0, .72, 0)), (.25, (0, .60, -.12)), (.42, (0, .60, .20)), (.65, (0, .61, .22)), (1, (0, .72, 0)))
    tor = k((0, (17, -10, 0)), (.25, (32, -42, 0)), (.42, (30, 38, 0)), (.65, (26, -40, 0)), (1, (17, -10, 0)))
    ar = k((0, (-22, 0, -20)), (.25, (42, 0, -22)), (.42, (-112, 0, 0)), (.65, (-10, 0, -38)), (1, (-22, 0, -20)))
    er = k((0, (-57,)), (.25, (-105,)), (.42, (-8,)), (.65, (-60,)), (1, (-57,)))[0]
    al = k((0, (-30, 0, 20)), (.25, (-62, 0, 12)), (.42, (-20, 0, 72)), (.52, (-85, 0, 50)), (.65, (-88, 0, -28)), (1, (-30, 0, 20)))
    el = k((0, (-70,)), (.25, (-85,)), (.42, (-45,)), (.65, (-25,)), (1, (-70,)))[0]
    fl_ = k((0, (.15, 0, 0)), (.25, (.13, .03, 0)), (.33, (.32, .10, -12)), (.42, (.46, 0, 0)), (.7, (.46, 0, 0)), (.85, (.30, .07, 0)), (1, (.15, 0, 0)))
    fr_ = k((0, (-.17, 0, 0)), (.25, (-.22, 0, 0)), (.42, (-.30, .05, 32)), (.7, (-.30, .05, 32)), (1, (-.17, 0, 0)))
    return dict(hips=hips, torso=tor, head=(-tor[0] - 6, -tor[1] * .8, 0), cape=k((0, (6, 0, 0)), (.25, (4, 0, 0)), (.45, (44, 0, 0)), (.7, (30, 0, 0)), (1, (6, 0, 0))),
                armR=ar, foreR=er, armL=al, foreL=el, footR=(*fr_, -5), footL=(*fl_, 6))

clip("Idle", 1.6, 48, idle)
clip("Walk", .9, 36, walk)
clip("Attack", .8, 48, attack)

while len(bin_) % 4: bin_.append(0)
g = dict(asset=dict(version="2.0", generator="make_especialista.py"), scene=0, scenes=[dict(nodes=[root])], nodes=nodes, meshes=meshes,
         materials=mats, animations=anims, accessors=acc, bufferViews=views, buffers=[dict(byteLength=len(bin_))])
j = json.dumps(g, separators=(",", ":")).encode(); j += b" " * (-len(j) % 4)
with open(saida, "wb") as f:
    f.write(struct.pack("<III", 0x46546C67, 2, 28 + len(j) + len(bin_)) + struct.pack("<II", len(j), 0x4E4F534A) + j
            + struct.pack("<II", len(bin_), 0x4E4942) + bin_)
