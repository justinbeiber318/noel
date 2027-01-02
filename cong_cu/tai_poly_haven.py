"""Tải mô hình và texture CC0 từ Poly Haven, rồi sinh vật liệu Godot.

python cong_cu/tai_poly_haven.py            tải thứ còn thiếu trong bảng MO_HINH, TEXTURE
Lưới (đã bỏ tham chiếu ảnh) nằm ở blender/nguon/<tên>/, ảnh ở game/models/tai_ve/poly_haven/,
vật liệu ở game/vat_lieu/ph_<tên vật liệu>.tres, để khớp tên với GLB do Blender xuất.
"""
import concurrent.futures as cf
import json
import shutil
import urllib.request
from pathlib import Path

GOC = Path(__file__).resolve().parents[1]
NGUON, ANH, VL = GOC / "blender/nguon", GOC / "game/models/tai_ve/poly_haven", GOC / "game/vat_lieu"
MO_HINH = {k: "1k" for k in """desk_lamp_arm_01 alarm_clock_01 modified_thermos propane_tank pot_enamel_01 brass_pan_01 plastic_broom dustpan
plastic_crate_02 plastic_crate_03 plastic_container cardboard_box_01 binder_notebook stationery_supplies office_notepads
all_purpose_cleaner bleach_bottle wooden_cutting_board fish_knife wooden_spoon lemon yellow_onion rubber_boots vintage_electric_kettle
vintage_suitcase trashbag lightbulb_01 mounted_fluorescent_lights modular_electric_cables wall_clock painted_wooden_stool ceramic_vase_01
exterior_aircon_unit metal_trash_can rollershutter_door potted_plant_02 potted_plant_04 plastic_bottle_gallon power_box_01
digital_wrist_watch
WoodenChair_01 book_encyclopedia_set_01 vintage_oil_lamp vintage_radio_transceiver mantel_clock_01 standing_picture_frame_01 painted_wooden_nightstand
ornate_mirror_01 hanging_picture_frame_01 hanging_picture_frame_02 hanging_picture_frame_03 barrel_stove worn_metal_rack brass_pot_01 metal_jug
jug_01 wooden_bowl_01 small_wooden_table_01 wicker_basket_01 wooden_bucket_02 plunger wooden_crate_01 painted_wooden_shelves""".split()} | {k: "2k" for k in "metal_office_desk wooden_bookshelf_worn vintage_grandfather_clock_01 painted_wooden_cabinet street_rat Rockingchair_01 old_bed_frame plastic_monobloc_chair_01 wooden_table_02 drawer_cabinet Camera_01".split()}
TEXTURE = {k: "2k" for k in """painted_plaster_wall blue_plaster_weathered worn_corrugated_iron long_white_tiles concrete_floor_worn_001
worn_mossy_plasterwall peeling_painted_wall damaged_plaster rust_coarse_01 rusty_metal_04 wet_mossy_concrete_wall""".split()} | {k: "1k" for k in """green_metal_rust wood_table_worn lacquered_cherry_wood plywood cotton_jersey terry_cloth
denim_fabric rough_linen fabric_pattern_05 fabric_pattern_07 knitted_fleece""".split()}


def lay(url, dich=None):
    r = urllib.request.Request(url, headers={"User-Agent": "curl/8"})
    d = urllib.request.urlopen(r, timeout=90).read()
    if dich is None:
        return json.loads(d)
    dich.parent.mkdir(parents=True, exist_ok=True)
    dich.write_bytes(d)


def mau(ds, md):
    ds = (ds or md) + [1.0] * 4
    return "Color(%g, %g, %g, %g)" % tuple(ds[:4])


def ghi_vl(ten, anh, so):
    """anh: {d, n, arm} -> đường dẫn res://"""
    o = ['[gd_resource type="StandardMaterial3D" format=3]', ""]
    o += [f'[ext_resource type="Texture2D" path="{p}" id="{k}"]' for k, p in anh.items()]
    o += ["", "[resource]"] + [f"{k} = {v}" for k, v in so.items()]
    if "d" in anh:
        o.append('albedo_texture = ExtResource("d")')
    if "n" in anh:
        o += ["normal_enabled = true", 'normal_texture = ExtResource("n")']
    if "arm" in anh:
        o += ['roughness_texture = ExtResource("arm")', "roughness_texture_channel = 1"]
        if "_arm_" in anh["arm"]:
            o += ["ao_enabled = true", 'ao_texture = ExtResource("arm")', "ao_texture_channel = 0"]
        if so.get("metallic", 0):
            o += ['metallic_texture = ExtResource("arm")', "metallic_texture_channel = 2"]
    (VL / f"ph_{ten}.tres").write_text("\n".join(o) + "\n", encoding="utf-8", newline="\n")


def mo_hinh(ten, co):
    d = NGUON / ten
    if (d / f"{ten}.gltf").exists():
        return
    t = lay(f"https://api.polyhaven.com/files/{ten}")["gltf"][co]["gltf"]
    g = lay(t["url"])
    for p, x in t["include"].items():
        lay(x["url"], (d if p.endswith(".bin") else ANH / ten) / Path(p).name)
    res = lambda i: f"res://models/tai_ve/poly_haven/{ten}/" + Path(g["images"][g["textures"][i]["source"]]["uri"]).name  # noqa: E731
    for m in g.get("materials", []):
        b, anh, so = m.get("pbrMetallicRoughness", {}), {}, {}
        if "baseColorTexture" in b:
            anh["d"] = res(b["baseColorTexture"]["index"])
        if "normalTexture" in m:
            anh["n"] = res(m["normalTexture"]["index"])
        if "metallicRoughnessTexture" in b:
            anh["arm"] = res(b["metallicRoughnessTexture"]["index"])
        so["albedo_color"] = mau(b.get("baseColorFactor"), [1, 1, 1, 1])
        so["roughness"] = b.get("roughnessFactor", 1.0)
        so["metallic"] = b.get("metallicFactor", 1.0)
        co_alpha = anh.get("d", "").endswith(".png")  # ảnh jpg không có độ trong
        if co_alpha and m.get("alphaMode") in ("MASK", "BLEND"):
            so.update(transparency=2, alpha_scissor_threshold=.4)
        elif "KHR_materials_transmission" in m.get("extensions", {}):
            so.update(transparency=1, albedo_color="Color(1, 1, 1, 0.18)", roughness=.05, metallic=0.0)
            anh.pop("arm", None)
        if m.get("doubleSided"):
            so["cull_mode"] = 2
        ghi_vl(m["name"], anh, so)
        m["name"] = "ph_" + m["name"]
        for k in ("normalTexture", "occlusionTexture", "emissiveTexture", "extensions"):
            m.pop(k, None)
        for k in ("baseColorTexture", "metallicRoughnessTexture"):
            b.pop(k, None)
    for k in ("images", "textures", "samplers"):
        g.pop(k, None)
    for x in g["buffers"]:
        x["uri"] = Path(x["uri"]).name
    (d / f"{ten}.gltf").write_text(json.dumps(g), encoding="utf-8")


def texture(ten, co):
    d = ANH / "textures" / ten
    if d.exists():
        return
    f = lay(f"https://api.polyhaven.com/files/{ten}")
    tam = d.with_name(ten + ".dang_tai")
    for khoa, duoi in (("Diffuse", "diff"), ("nor_gl", "nor_gl"), ("arm", "arm")):
        k = khoa if khoa in f else next(x for x in f if x.lower() == khoa.lower() or (khoa == "Diffuse" and x.lower().startswith(("diff", "col"))))
        lay(f[k][co]["jpg"]["url"], tam / f"{ten}_{duoi}_{co}.jpg")
    shutil.move(tam, d)


if __name__ == "__main__":
    with cf.ThreadPoolExecutor(10) as x:
        viec = {x.submit(mo_hinh, a, c): a for a, c in MO_HINH.items()} | {x.submit(texture, a, c): a for a, c in TEXTURE.items()}
        for v in cf.as_completed(viec):
            if v.exception():
                print("HONG", viec[v], repr(v.exception()))
    print(len(list(NGUON.glob("*/*.gltf"))), "mô hình")
