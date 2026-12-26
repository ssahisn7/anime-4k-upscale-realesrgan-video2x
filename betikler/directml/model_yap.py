import sys, os, numpy as np, onnx
from onnx import helper as h, numpy_helper as nh, TensorProto as T
A = -0.75
def kubik(t):
    t = abs(t)
    if t <= 1: return ((A + 2) * t - (A + 3)) * t * t + 1
    if t < 2: return ((A * t - 5 * A) * t + 8 * A) * t - 4 * A
    return 0.0
def orneklem(s):
    P = np.zeros((s, 12))
    for o in range(s):
        if s == 4: P[o, 4 + o] = 1; continue
        x = (o + .5) * 4 / s - .5; f = int(np.floor(x))
        for i in range(f - 1, f + 3): P[o, 4 + i] += kubik(x - i)
    return P / P.sum(1, keepdims=True)
def yap(bin_yolu, cikti, s, Kr, Kb):
    b = open(bin_yolu, "rb").read(); o = 0; F = np.float16; N = []; I = []
    def al(n, t):
        nonlocal o
        v = n * np.dtype(t).itemsize; a = np.frombuffer(b, t, n, o).astype(F); o += (v + 3) // 4 * 4; return a
    c = lambda n, a: I.append(nh.from_array(np.asarray(a), n))
    d = lambda op, g, ck, **k: N.append(h.make_node(op, g, ck, **k))
    Kg = 1 - Kr - Kb; y, e = 1 / 219, 1 / 224
    M = np.array([[y, 0, 2 * (1 - Kr) * e], [y, -2 * Kb * (1 - Kb) / Kg * e, -2 * Kr * (1 - Kr) / Kg * e], [y, 2 * (1 - Kb) * e, 0]])
    c("M", M.reshape(3, 3, 1, 1).astype(F)); c("mb", (-(M @ np.array([16, 128, 128]))).astype(F)); c("s2", np.array([1, 1, 2, 2], np.float32)); c("sifir", np.array(0, F)); c("bir", np.array(1, F)); c("pd", np.array([0, 0, 1, 1, 0, 0, 1, 1], np.int64))
    d("Cast", ["Y"], ["yf"], to=T.FLOAT16); d("Cast", ["UV"], ["uf"], to=T.FLOAT16)
    d("Resize", ["uf", "", "s2"], ["uu"], mode="linear", coordinate_transformation_mode="half_pixel"); d("Concat", ["yf", "uu"], ["yuv"], axis=1)
    d("Conv", ["yuv", "M", "mb"], ["rr"], kernel_shape=[1, 1]); d("Clip", ["rr", "sifir", "bir"], ["in"]); x = "in"
    for i in range(18):
        ci = 3 if i == 0 else 64; co = 48 if i == 17 else 64
        assert int(np.frombuffer(b, np.uint32, 1, o)[0]) == 0x01306b47; o += 4
        c(f"w{i}", al(co * ci * 9, np.float16).reshape(co, ci, 3, 3)); c(f"b{i}", al(co, np.float32)); d("Conv", [x, f"w{i}", f"b{i}"], [f"c{i}"], kernel_shape=[3, 3], pads=[1] * 4); x = f"c{i}"
        if i < 17: c(f"p{i}", al(64, np.float32).reshape(64, 1, 1)); d("PRelu", [x, f"p{i}"], [f"r{i}"]); x = f"r{i}"
    assert o == len(b)
    P = orneklem(s); K1 = np.zeros((3 * s * s, 48, 3, 3)); K2 = np.zeros((3 * s * s, 3, 3, 3))
    for q in range(3):
        for oy in range(s):
            for ox in range(s):
                for i in range(12):
                    for j in range(12):
                        w = P[oy, i] * P[ox, j]; z = (q * s + oy) * s + ox
                        K1[z, q * 16 + i % 4 * 4 + j % 4, i // 4, j // 4] += w; K2[z, q, i // 4, j // 4] += w
    c("K1", K1.astype(F)); c("K2", K2.astype(F))
    d("Pad", [x, "pd"], ["pa"], mode="edge"); d("Conv", ["pa", "K1"], ["z1"], kernel_shape=[3, 3]); d("Pad", ["in", "pd"], ["pb"], mode="edge"); d("Conv", ["pb", "K2"], ["z2"], kernel_shape=[3, 3])
    d("Add", ["z1", "z2"], ["z"]); d("DepthToSpace", ["z"], ["rgb"], blocksize=s, mode="CRD"); d("Clip", ["rgb", "sifir", "bir"], ["rc"])
    Y = np.array([Kr, Kg, Kb]); U = (np.array([0, 0, 1]) - Y) / (2 * (1 - Kb)); V = (np.array([1, 0, 0]) - Y) / (2 * (1 - Kr))
    c("KY", (Y * 219).reshape(1, 3, 1, 1).astype(F)); c("bY", np.array([16.5], F)); c("KC", np.stack([U * 56, V * 56]).reshape(2, 3, 1, 1).repeat(2, 2).repeat(2, 3).astype(F)); c("bC", np.array(128.5, F))
    c("yv", np.array(0.5, F)); c("en", np.array(-8, F)); c("eb", np.array(8, F)); c("alt", np.array(16, F)); c("ustc", np.array(240.5, F)); c("usty", np.array(235.5, F)); c("ks", np.array([1, 1, s, s], np.float32))
    d("Conv", ["rc", "KY", "bY"], ["yo"], kernel_shape=[1, 1]); d("AveragePool", ["yo"], ["k0"], kernel_shape=[s, s], strides=[s, s]); d("Sub", ["k0", "yf"], ["k1"]); d("Sub", ["k1", "yv"], ["k2"]); d("Clip", ["k2", "en", "eb"], ["k3"])
    d("AveragePool", ["k3"], ["k4"], kernel_shape=[1, 17], pads=[0, 8, 0, 8]); d("AveragePool", ["k4"], ["k5"], kernel_shape=[17, 1], pads=[8, 0, 8, 0]); d("Resize", ["k5", "", "ks"], ["k6"], mode="linear", coordinate_transformation_mode="half_pixel"); d("Sub", ["yo", "k6"], ["yd"]); d("Clip", ["yd", "alt", "usty"], ["ye"])
    d("Conv", ["rc", "KC"], ["cs"], kernel_shape=[2, 2], strides=[2, 2]); d("Mul", ["cs", "doygunluk"], ["cm"]); d("Add", ["cm", "bC"], ["cb"]); d("Clip", ["cb", "alt", "ustc"], ["co"]); d("Transpose", ["co"], ["ct"], perm=[0, 2, 3, 1])
    d("Floor", ["ye"], ["yt"]); d("Floor", ["ct"], ["cu"]); d("Cast", ["yt"], ["Yc"], to=T.UINT8); d("Cast", ["cu"], ["UVc"], to=T.UINT8)
    v = h.make_tensor_value_info
    m = h.make_model(h.make_graph(N, "animevideov3", [v("Y", T.UINT8, [1, 1, "H", "W"]), v("UV", T.UINT8, [1, 2, "H2", "W2"]), v("doygunluk", T.FLOAT16, [1])], [v("Yc", T.UINT8, [1, 1, "YH", "YW"]), v("UVc", T.UINT8, [1, "CH", "CW", 2])], I), opset_imports=[h.make_opsetid("", 17)])
    m.ir_version = 9; onnx.checker.check_model(m); onnx.save(m, cikti)
if __name__ == "__main__":
    os.makedirs(sys.argv[2], exist_ok=True)
    for s in (2, 3, 4):
        for ad, Kr, Kb in (("bt709", .2126, .0722), ("bt601", .299, .114)): yap(sys.argv[1], f"{sys.argv[2]}/animevideov3-x{s}-{ad}.onnx", s, Kr, Kb)
