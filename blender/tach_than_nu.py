"""Cắt thân Hạ An (áo len, tay) từ bộ mẫu CC0: giữ phần từ hông tới cổ. Chỉ chạy lại khi cần mẫu mới.
blender -b --factory-startup -P blender/tach_than_nu.py -- <human_base_meshes_bundle.blend> <than_nu.blend>
"""
import bpy,sys,bmesh
from mathutils import Matrix
import numpy as np
P,RA=sys.argv[-2:]
bpy.ops.wm.read_factory_settings(use_empty=True)
with bpy.data.libraries.load(P) as (a,b): b.objects=["GEO-body_female_realistic"]
g=b.objects[0]; C=bpy.context; C.scene.collection.objects.link(g)
next(x for x in g.modifiers if x.type=="MULTIRES").levels=1
C.view_layer.update()
me=bpy.data.meshes.new_from_object(g.evaluated_get(C.evaluated_depsgraph_get()))
me.transform(Matrix.Translation((-g.location.x,0,0))@g.matrix_world)
bm=bmesh.new(); bm.from_mesh(me)
bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.z<.70 or v.co.z>1.46],context="VERTS")
bm.to_mesh(me); bm.free()
while me.color_attributes: me.color_attributes.remove(me.color_attributes[0])
me.materials.clear()
o=bpy.data.objects.new("than",me)
c=np.array([v.co for v in me.vertices]); print("X",len(c),c.min(0).round(3),c.max(0).round(3))
for z in np.arange(.72,1.45,.05):
    k=c[(abs(c[:,2]-z)<.012)&(c[:,0]<0)]; xs=np.sort(k[:,0]); gap=np.diff(xs); i=gap.argmax() if len(gap) else 0
    print("X z%.2f"%z,"x %.3f..%.3f khe %.3f tai %.3f"%(xs[0],xs[-1],gap[i],xs[i]),"y tay",k[k[:,0]<=xs[i]][:,1].min().round(3),k[k[:,0]<=xs[i]][:,1].max().round(3))
bpy.data.libraries.write(RA,{o},compress=True)
