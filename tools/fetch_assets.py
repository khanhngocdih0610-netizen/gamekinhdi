# Tai model/texture quet that (CC0) tu Poly Haven luc build. Loi thi dung model du phong.
import json, os, subprocess
API="https://api.polyhaven.com"; UA="Dem11-hobby-game/1.0"
def curl(url,out=None):
    c=["curl","-fsSL","--retry","2","--max-time","120","-A",UA,url]+(["-o",out] if out else [])
    return subprocess.run(c,check=True,capture_output=True).stdout
def save(url,path):
    os.makedirs(os.path.dirname(path),exist_ok=True); curl(url,path)
SLOTS={"bed":["bed"],"table":["table"],"wardrobe":["cabinet","cupboard","wardrobe"],"sofa":["sofa"],
"chair":["chair"],"shelf":["shelves","shelf","bookshelf"],"crate":["crate","box"],"barrel":["barrel"],
"tv":["television","tv"],"plant":["plant"]}
try:
    lib=json.loads(curl(API+"/assets?type=models"))
    for slot,keys in SLOTS.items():
        try:
            hit=next((i for k in keys for i in sorted(lib,key=lambda a:-lib[a].get("download_count",0))
                      if k in i.lower().split("_") and lib[i].get("polycount",10**9)<60000),None)
            if not hit: continue
            g=json.loads(curl(f"{API}/files/{hit}"))["gltf"]["1k"]["gltf"]
            for rel,f in g["include"].items(): save(f["url"],f"assets/real/{slot}/{rel}")
            save(g["url"],f"assets/real/{slot}/m.gltf"); print("model",slot,hit)
        except Exception as e: print("bo qua",slot,e)
    tex=json.loads(curl(API+"/assets?type=textures"))
    for slot,keys in {"plaster":["plaster"],"brick":["brick"],"tile":["tiles"],"road":["asphalt"],"wood":["wood"]}.items():
        try:
            hit=max((i for i in tex if any(k in i.split("_") for k in keys)),key=lambda a:tex[a].get("download_count",0))
            f=json.loads(curl(f"{API}/files/{hit}"))
            save(f["Diffuse"]["1k"]["jpg"]["url"],f"assets/textures/real_{slot}.jpg")
            save(f["nor_gl"]["1k"]["jpg"]["url"],f"assets/textures/real_{slot}_n.jpg"); print("texture",slot,hit)
        except Exception as e: print("bo qua",slot,e)
except Exception as e: print("Khong tai duoc Poly Haven:",e)
