"""Peces de Veloren (GPL 3.0) para la pesca del Refugio. Uso: peces.py VELOREN -> modelos/x_p_*"""
import sys; sys.argv=sys.argv[:2]
import criaturas as C, numpy as np
C.EB['fish_medium']={'chest_front':(0,'chest_front',0,'-'),'head':('chest_front','head',0,'-'),'jaw':('head','jaw',0,'-'),'chest_back':('chest_front','chest_back',0,'-'),'tail':('chest_back','tail',0,'-'),'fin_l':('chest_front','fin',-1,'-'),'fin_r':('chest_front','fin',1,'-')}
C.EB['fish_small']={'chest':(0,'chest',0,'-'),'tail':('chest','tail',0,'-'),'fin_l':('chest','fin',-1,'-'),'fin_r':('chest','fin',1,'-')}
C.indice=lambda t,b:0
_t=C.tabla
def tabla(t,c,e):
    try: return _t(t,c,e)
    except Exception: return {}
C.tabla=tabla
for n,t,e,a in (('marlin','fish_medium','Marlin',.55),('lucio','fish_medium','Icepike',.45),('payaso','fish_small','Clownfish',.4),('pirana','fish_small','Piranha',.4)): print(n,C.criatura('x_p_'+n,t,e,a))
