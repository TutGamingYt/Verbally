import ast, sys

src = open('tool/generate_seeds.py', encoding='utf-8').read()
tree = ast.parse(src)
# Find LEVELS dict
data = None
for node in ast.walk(tree):
    if isinstance(node, ast.Assign):
        for t in node.targets:
            if isinstance(t, ast.Name) and t.id == 'LEVELS':
                data = ast.literal_eval(node.value)

if data is None:
    print("LEVELS no encontrado")
    sys.exit(1)

total = 0
bases = {}
fake = []
for lvl in sorted(data.keys()):
    for v in data[lvl]:
        base, past, pp, es, pron, tip, ex = v[0], v[1], v[2], v[3], v[4], v[5], v[6]
        total += 1
        if base in bases:
            bases[base].append(lvl)
        else:
            bases[base] = [lvl]
        # placeholder si pron=='-' o tip=='-'
        if pron == '-' or tip == '-':
            fake.append((lvl, base))

print("total:", total)
print("fakes/placeholders:", fake)
