import sys,os; sys.path.insert(0,'/tmp/claude-0/media/film'); import kurgu
O=sys.argv[1]; ts=lambda x:"%02d:%02d:%02d,%03d"%(0,int(x)//60,int(x)%60,round(x%1*1000))
for s in('30','60'):
    for l in('en','tr'):
        p=kurgu.plan(s,l); c=[(b['t0'],b['t1'],' '.join(x[1] for x in b['satir'])) for b in p['yazi']]; c.append((p['bolum']['son']+.6,p['sure']-.3,kurgu.SON[l][0]+' · '+kurgu.SON[l][1]))
        open(f'{O}/phantrail_{l}_{s}s.srt','w').write('\n'.join(f'{i}\n{ts(a)} --> {ts(b)}\n{t}\n' for i,(a,b,t) in enumerate(c,1)))
