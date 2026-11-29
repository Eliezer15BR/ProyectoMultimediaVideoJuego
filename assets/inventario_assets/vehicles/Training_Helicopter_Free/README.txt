Two-Seat Training Helicopter (free single model from Ready Made Models: the full 8-helicopter pack is Civil Helicopters, https://readymademodels.itch.io/civil-helicopters)

Helicopters Pack 1: 8 Helicopters (static props, PBR, 2 LODs)
=============================================================

STATIC PROPS. Every helicopter is ONE mesh: the rotor blades are part of the body and do not spin. They are made
for helipads, rooftops, airfields and background scenes, not for flight physics. There are no rigs, bones,
animations or separate rotor objects on any helicopter.

WHAT'S IN IT

  heli_trainer         Two-seat training helicopter                7.11 x  3.07 x   8.8 m  LOD0 28,000 tris  LOD1 2,873 tris  collider: box
  heli_tv_news         Four-seat news helicopter with nose camera   3.0 x  3.62 x  11.7 m  LOD0 28,000 tris  LOD1 2,875 tris  collider: box
  heli_police_twin     Twin-engine police helicopter               8.31 x  4.62 x  12.2 m  LOD0 28,000 tris  LOD1 2,890 tris  collider: box
  heli_air_ambulance   Air ambulance helicopter                    8.87 x  5.56 x  13.0 m  LOD0 28,000 tris  LOD1 2,908 tris  collider: box
  heli_firefighter     Firefighting helicopter with belly tank    12.12 x  6.57 x  17.1 m  LOD0 28,000 tris  LOD1 2,807 tris  collider: box
  heli_executive       Executive twin-engine helicopter            9.63 x  5.53 x  16.0 m  LOD0 28,000 tris  LOD1 2,885 tris  collider: box
  heli_search_rescue   Search and rescue helicopter with hoist    17.93 x  7.22 x  20.9 m  LOD0 28,000 tris  LOD1 2,886 tris  collider: box
  heli_cargo_heavy     Heavy-lift cargo helicopter                16.24 x  7.78 x  23.3 m  LOD0 28,000 tris  LOD1 2,898 tris  collider: box

Sizes are width (X) x height (Y) x length (Z), in metres.

FOLDERS (per helicopter, <id>/)

  glb/<id>_lod0.glb, <id>_lod1.glb   textures embedded; the format to use in Godot, three.js, Blender, Unity (glTFast / UnityGLTF)
  glb/<id>_collision.glb             the collider on its own (mesh '<id>_collision'), same space as the helicopter
  fbx/<id>_lod0.fbx, <id>_lod1.fbx   Unity / Unreal / Godot; each holds the helicopter + its collider 'UCX_<id>_<lod>_00';
                                     texture paths inside are relative (../textures)
  obj/<id>_lod0.obj (+ .mtl), <id>_lod1.obj, <id>_collision.obj
  textures/<id>_<lod>_basecolor.png             base colour (sRGB)
  textures/<id>_<lod>_normal.png                tangent-space normal map, OpenGL / Y+ convention (glTF, Unity, Godot, Blender)
  textures/<id>_<lod>_metallic.png, _roughness.png   linear greyscale (wired into the FBX and OBJ materials)
  textures/<id>_<lod>_orm.png                   packed R occlusion (white) / G roughness / B metallic: Unreal and Godot ORM slot
  textures/<id>_<lod>_unity_metallicsmoothness.png  RGB metallic, A smoothness: Unity Standard / URP Lit 'Metallic' slot
  <id>_sheet.png                     four-view picture of the helicopter

FORMATS AND IMPORT

  GLB: glTF 2.0 binary, metallic-roughness PBR, textures inside. Drop it in.
  FBX: binary FBX 7.4, Y up, front facing +Z. Vertices are stored in metres with the file's UnitScaleFactor set to 100
       (FBX counts in centimetres, so 1 unit = 100 cm = 1 m); no extra scale or rotation on any node. Imports at true size
       in Unity, Unreal and Godot with default settings (Unity: leave Convert Units on). Base colour, normal, metallic and
       roughness maps are linked from ../textures by relative path. Unity's built-in FBX importer only picks up base
       colour + normal: set the Metallic slot to <id>_<lod>_unity_metallicsmoothness.png (Source: Metallic Alpha).
       Unreal: use the _orm map in an ORM material,
       and tick 'Flip Green Channel' on the normal map (Unreal expects DirectX / Y-).
  OBJ: Y up, front +Z, metres. The .mtl lists map_Kd (base colour), norm / map_Bump (normal), map_Pm (metallic), map_Pr (roughness).

SCALE, FRONT AND PIVOTS

  1 unit = 1 metre. Every helicopter's pivot (origin) is at the centre of its base: the lowest point is at Y = 0 and
  the footprint is centred on X and Z; the transform is identity (no hidden scale or offset). The nose of every
  helicopter faces +Z; its length runs along Z.

LEVELS OF DETAIL

  LOD0: about 28,000 triangles, 1024 px textures. LOD1: about 2,800-2,900 triangles, 512 px.
  Both LODs share the same pivot, so they swap in place (Unity LOD Group, Unreal LOD import, Godot visibility ranges).

COLLISION

  One simple collider per model: an axis-aligned box that wraps the whole model (no vertex of either LOD outside it).
  The same collider serves both LODs.
  Unreal: the FBX's UCX_<id>_<lod>_00 is picked up automatically as the static mesh's collision.
  Unity: the UCX_ object imports as a child mesh: delete its renderer and add a BoxCollider (or a MeshCollider, Convex on).
  Godot: import glb/<id>_collision.glb, or rename the node to end in '-colonly' (Godot's import hint) to get a StaticBody.
  Blender / others: obj/<id>_collision.obj.

  (A helicopter's box includes its rotor blades; trim it in your engine if you want the body only.)

AI DISCLOSURE

  Made with AI assistance: base models were generated with Meshy (paid plan with commercial rights) from a written description, by way of an AI-generated reference picture (image to 3D), then cleaned, scaled, reduced to LODs and checked by us; every model was reviewed by hand before it went in.

  No real logos, brand marks or readable text.

LICENCE

  Use in unlimited personal and commercial projects (games, films, renders). No resale or redistribution of the files themselves, alone or in an asset pack. Credit appreciated, not required.
  Full text: LICENCE.txt
