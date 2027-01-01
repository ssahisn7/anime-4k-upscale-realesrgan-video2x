import sys, os, numpy as np, onnx
from onnx import helper as h, numpy_helper as nh, TensorProto as T
def yap(kaynak, cikti, Kr, Kb):
    a = onnx.load(kaynak); g = a.graph; F = np.float16; N = []; I = []
    c = lambda n, x: I.append(nh.from_array(np.asarray(x), n))
    d = lambda op, gir, ck, **k: N.append(h.make_node(op, gir, ck, **k))
    gi, go = g.input[0].name, g.output[0].name; ad = lambda n: "in" if n == gi else "rgb" if n == go else "a_" + n if n else n
    Kg = 1 - Kr - Kb; y, e = 1 / 219, 1 / 224
    M = np.array([[y, 0, 2 * (1 - Kr) * e], [y, -2 * Kb * (1 - Kb) / Kg * e, -2 * Kr * (1 - Kr) / Kg * e], [y, 2 * (1 - Kb) * e, 0]])
    c("M", M.reshape(3, 3, 1, 1).astype(F)); c("mb", (-(M @ np.array([16, 128, 128]))).astype(F)); c("s2", np.array([1, 1, 2, 2], np.float32)); c("sifir", np.array(0, F)); c("bir", np.array(1, F))
    d("Cast", ["Y"], ["yf"], to=T.FLOAT16); d("Cast", ["UV"], ["uf"], to=T.FLOAT16)
    d("Resize", ["uf", "", "s2"], ["uu"], mode="linear", coordinate_transformation_mode="half_pixel"); d("Concat", ["yf", "uu"], ["yuv"], axis=1)
    d("Conv", ["yuv", "M", "mb"], ["rr"], kernel_shape=[1, 1]); d("Clip", ["rr", "sifir", "bir"], ["in"])
    for n in g.node:
        q = onnx.NodeProto(); q.CopyFrom(n); q.name = "a_" + n.name
        del q.input[:], q.output[:]
        q.input.extend(map(ad, n.input)); q.output.extend(map(ad, n.output)); N.append(q)
    for t in g.initializer:
        q = onnx.TensorProto(); q.CopyFrom(t); q.name = ad(t.name); I.append(q)
    Y = np.array([Kr, Kg, Kb]); U = (np.array([0, 0, 1]) - Y) / (2 * (1 - Kb)); V = (np.array([1, 0, 0]) - Y) / (2 * (1 - Kr))
    c("KY", (Y * 219).reshape(1, 3, 1, 1).astype(F)); c("bY", np.array([16.5], F)); c("KC", np.stack([U * 56, V * 56]).reshape(2, 3, 1, 1).repeat(2, 2).repeat(2, 3).astype(F)); c("bC", np.array(128.5, F))
    c("alt", np.array(16, F)); c("ustc", np.array(240.5, F)); c("usty", np.array(235.5, F))
    d("Clip", ["rgb", "sifir", "bir"], ["rc"]); d("Conv", ["rc", "KY", "bY"], ["yo"], kernel_shape=[1, 1]); d("Clip", ["yo", "alt", "usty"], ["ye"])
    d("Conv", ["rc", "KC"], ["cs"], kernel_shape=[2, 2], strides=[2, 2]); d("Mul", ["cs", "doygunluk"], ["cm"]); d("Add", ["cm", "bC"], ["cb"]); d("Clip", ["cb", "alt", "ustc"], ["co"]); d("Transpose", ["co"], ["ct"], perm=[0, 2, 3, 1])
    d("Floor", ["ye"], ["yt"]); d("Floor", ["ct"], ["cu"]); d("Cast", ["yt"], ["Yc"], to=T.UINT8); d("Cast", ["cu"], ["UVc"], to=T.UINT8)
    v = h.make_tensor_value_info
    m = h.make_model(h.make_graph(N, "adore", [v("Y", T.UINT8, [1, 1, "H", "W"]), v("UV", T.UINT8, [1, 2, "H2", "W2"]), v("doygunluk", T.FLOAT16, [1])], [v("Yc", T.UINT8, [1, 1, "YH", "YW"]), v("UVc", T.UINT8, [1, "CH", "CW", 2])], I), opset_imports=a.opset_import)
    m.ir_version = 9; m.producer_name = a.producer_name; m.doc_string = "Adore (renarchi), CC BY-NC-SA 4.0, https://github.com/renarchi/Re-SISR - YUV giris/cikis eklendi"
    onnx.checker.check_model(m); onnx.save(m, cikti)
if __name__ == "__main__":
    os.makedirs(sys.argv[2], exist_ok=True)
    for ad, Kr, Kb in (("bt709", .2126, .0722), ("bt601", .299, .114)): yap(sys.argv[1], f"{sys.argv[2]}/adore-x2-{ad}.onnx", Kr, Kb)
