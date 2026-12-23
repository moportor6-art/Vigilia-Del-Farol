"""Autor y licencia de cada sonido de Veloren (assets/credits.ron). Uso: licencias.py CARPETA_assets -> {fichero: (autores, licencia)}"""
import re,sys
def lee(a):
    s=re.sub(r'//[^\n"]*\n','\n',open(a+'/credits.ron').read()); o={}
    for m in re.finditer(r'authors:\s*\[(.*?)\],\s*files:\s*\[(.*?)\],(.*?)(?=\n\s*\),)',s,re.S):
        l=re.search(r'license:\s*"([^"]*)"',m[3]); 
        for f in re.findall(r'"([^"]+)"',m[2]): o[f]=(', '.join(re.findall(r'"([^"]+)"',m[1])),l[1] if l else 'GPL 3.0 (la del juego)')
    return o
if __name__=='__main__':
    o=lee(sys.argv[1]); g={}
    for f,q in o.items(): g.setdefault(q,[]).append(f)
    for q,l in g.items(): print(q,len(l),' '.join(l)[:900])
