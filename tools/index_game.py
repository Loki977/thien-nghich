"""Local Godot source adapter for Graphify. Run from the project root."""
import hashlib, json, re, sys
from collections import Counter
from pathlib import Path
from graphify.build import build_from_json
from graphify.cluster import cluster, score_all
from graphify.analyze import god_nodes, surprising_connections, suggest_questions
from graphify.report import generate
from graphify.export import to_json
from graphify.exporters.html import to_html

out = Path("graphify-out")
out.mkdir(exist_ok=True)
(out / ".gdignore").touch()
suffixes = ".gd .gdshader .gdshaderinc .godot .tscn .tres .gdextension .cfg .json .cmd .cjs .js .cs .ts .mjs .sql".split()
files = {}

def sources(root):
    if root.is_file():
        yield root
        return
    for folder, dirs, names in root.walk():
        dirs[:] = [d for d in dirs if d != "node_modules"]
        for name in names:
            if name != "package-lock.json":
                yield folder / name

for root in sorted(Path(".").iterdir()):
    if root.name.startswith(".") or root.name in ("tools", "saves", "graphify-out", "graphify.cmd", "Sprite Sheet Creator.cmd"):
        continue
    for p in sorted(sources(root)):
        if p.suffix.lower() in suffixes and p.is_file():
            files[p.as_posix()] = p.read_text(encoding="utf-8-sig")
hashes = {f: hashlib.sha256(s.encode()).hexdigest() for f,s in files.items()}
manifest = out / "sources.json"
if "--check" in sys.argv:
    old = json.loads(manifest.read_text("utf8")) if manifest.exists() else {}
    changed = [f for f in sorted(old.keys() | hashes.keys()) if old.get(f) != hashes.get(f)]
    changed.extend(name for name in ("graph.json", "graph.html", "GRAPH_REPORT.md") if not (out/name).is_file())
    print("Changed:", changed)
    sys.exit(bool(changed))

nodes, edges, symbols, aliases = {}, {}, {}, {}
def node(key, label, f, line, kind):
    nodes[key] = dict(id=key, label=label, source_file=f, source_location=f"L{line}", file_type="code", kind=kind)
def link(a,b,rel,f,line,inferred=False):
    if a == b or b not in nodes:
        return
    edges.setdefault((a,b,rel), dict(source=a,target=b,relation=rel,source_file=f,
        source_location=f"L{line}",confidence="INFERRED" if inferred else "EXTRACTED",
        confidence_score=0.8 if inferred else 1.0,weight=1))

gd = re.compile(r"^(?:static\s+)?func\s+(\w+)\s*\(")
other = re.compile(r"^\s*(?:export\s+)?(?:async\s+)?(?:function|void|float|int|bool|vec[234]|mat[234])\s+(\w+)\s*\(")
binding = re.compile(r'^(?:var|const)\s+(\w+)\s*:?=\s*(?:(?:preload|load)\("res://([^"]+)"\)|(\w+)\.new\()')
for f,s in files.items():
    node(f,f,f,1,"file")
    aliases[f], symbols[f] = {}, {}
    for i,line in enumerate(s.splitlines(),1):
        if m := binding.match(line):
            aliases[f][m[1]] = m[2] or aliases[f].get(m[3])
        if f.endswith((".gd",".gdshader",".gdshaderinc",".cjs",".js",".ts",".mjs")) and (m := (gd if f.endswith(".gd") else other).match(line)):
            key = f+"::"+m[1]
            symbols[f][m[1]] = key
            node(key, key, f, i, "function")
            link(f,key,"contains",f,i)

refs = re.compile(r"""res://([^"'\s)]+)""")
calls = re.compile(r"(?<![\w.])(?:(\w+)\.)?(\w+)\s*\(")
for f,s in files.items():
    scope = f
    for i,line in enumerate(s.splitlines(),1):
        if f.endswith(".gd"):
            line = line.split("#",1)[0]
        if line and not line[0].isspace():
            scope = f
        if f.endswith((".gd",".gdshader",".gdshaderinc",".cjs",".js",".ts",".mjs")) and (m := (gd if f.endswith(".gd") else other).match(line)):
            scope = symbols[f][m[1]]
            line = line[m.end():]
        for path in refs.findall(line):
            if path in files:
                link(f,path,"references",f,i)
                if scope != f:
                    link(scope,path,"loads",f,i)
        if f.endswith((".gd",".gdshader",".cjs",".js",".ts",".mjs")):
            for obj,name in calls.findall(re.sub(r"""("[^"]*"|'[^']*')""","",line)):
                target = f if obj in ("","self") else aliases[f].get(obj)
                if name in symbols.get(target,{}):
                    link(scope,symbols[target][name],"calls",f,i,target!=f)

G = build_from_json(dict(nodes=list(nodes.values()),edges=list(edges.values())),root=str(Path.cwd()),directed=True)
assert set(files) <= set(G) and len(G)==len(nodes)
groups = cluster(G)
labels = {k:" / ".join(f for f,_ in Counter(G.nodes[n]["source_file"] for n in members).most_common(2)) + f" [{k}]" for k,members in groups.items()}
report = generate(G,groups,score_all(G,groups),labels,god_nodes(G),surprising_connections(G,groups),
    dict(total_files=len(files),total_words=sum(len(s.split()) for s in files.values())),
    dict(input=0,output=0),".",suggested_questions=suggest_questions(G,groups,labels))
if not to_json(G,groups,str(out/"graph.json"),force="--force" in sys.argv,community_labels=labels):
    sys.exit("Graph shrank. Review source changes before using --force.")
to_html(G,groups,str(out/"graph.html"),community_labels=labels)
(out/"GRAPH_REPORT.md").write_text(report, encoding="utf8")
manifest.write_text(json.dumps(hashes,ensure_ascii=False,indent=2),encoding="utf8")
print(len(files), len(G), G.number_of_edges(), len(groups), Counter(e["relation"] for e in edges.values()))
print(Counter(e["target"] for e in edges.values() if e["relation"]=="references").most_common(10))
