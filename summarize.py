"""Summarize measurement files, never substitute missing backends."""
import sys, pathlib,statistics
root=pathlib.Path(__file__).resolve().parent/'Reports'
for mode in ('ollama',):
 f=root/(mode+'-all.tsv')
 if not f.exists():print(mode,'NOT TESTED');continue
 print(mode)
 lines=f.read_text().splitlines()
 for name in ('asr','vision','action'):
  rows=[s.split('\t') for s in lines if s.startswith(name+'\t')]
  if not rows:continue
  warm=[int(row[2]) for row in rows if row[1]!='0']
  print(name, 'first_ms',rows[0][2], 'warm_median_ms',statistics.median(warm) if warm else None,'warm_n',len(warm),'correct',sum(r[3]=='true' for r in rows),'/',len(rows))
 rss=[list(map(int,line.split())) for line in f.with_suffix('.rss').read_text().splitlines()]
 if rss:
  print('FollowMe peak sampled RSS MiB',round(max(i for i,j in rss)/1024,1))
  if mode=='ollama':print('FollowMe + Ollama peak sampled RSS MiB',round(max(i+j for i,j in rss)/1024,1))
 print(*[x for x in lines if x.startswith(('errors=','MLX peak','ERROR'))],sep='\n')
