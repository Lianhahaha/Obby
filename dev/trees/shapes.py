import json,os
from tree import *
ids=json.load(open('ids.json')); o=["--!strict","-- Made by dev/trees/shapes.py: where the wood (Wood1-8 in assets/Nature.rbxm) of every tree lies and where its plumes of leaves stand.","-- leaves = { x, y, z, width, height, storey, turn, lean, toward }","type Shape = { tall: number, wide: number, low: number, high: number, mid: { number }, size: { number }, leaves: { { number } } }","local Shapes: { Shape } = {"]
for i,k in enumerate(K):
    m,c=build(k); w=ids[f'Wood{i+1}']; tall=max(x[1]+half(x) for x in c)
    o.append(f"\t{{ -- {k['name']}\n\t\ttall = {tall:.1f}, wide = {k['trunk'][1][3]*2:.1f}, low = {k['heights'][0]}, high = {k['heights'][1]}, mid = {{ {', '.join(f'{v:.3f}' for v in w['mid'])} }}, size = {{ {', '.join(f'{v:.3f}' for v in w['size'])} }},\n\t\tleaves = {{")
    o+=["\t\t\t{ "+", ".join(f"{v:.2f}".rstrip('0').rstrip('.') for v in x)+" }," for x in c]; o.append("\t\t},\n\t},")
o+=["}","return Shapes",""]
open('../../src/server/Shapes.luau','w').write("\n".join(o))
