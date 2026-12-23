import sys,re
v=sys.argv[1]
for p in ('/home/claude/cubos/ROADMAP.md','/home/claude/hytale-survivor/ROADMAP.md'):
    s=open(p).read(); i=s.index('## Plan de las 15'); j=s.index('\n## ',i+5); b=s[i:j]
    b='\n'.join(l.replace('❌','✅') if f'| {v} |' in l else l for l in b.split('\n')); open(p,'w').write(s[:i]+b+s[j:])
