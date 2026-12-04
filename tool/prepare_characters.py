"""Rebuild registered overlays and face masks from the original generated sheets.
Requires Pillow, NumPy, SciPy. Every output shares the line drawing geometry.
"""
import json,hashlib
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
ROOT=Path(__file__).resolve().parents[1]
base=ROOT/'assets/characters'
line=Image.open(base/'source/line-sheet.png').convert('RGB')
color=Image.open(base/'source/color-sheet.png').convert('RGB').resize(line.size)
out=[]
for row,theme in enumerate(['qatari','graduation','eid']):
 for col,hair in enumerate(['braids','ponytail','curly','scarf']):
  key=f'{theme}-{hair}';w,h=line.size;rect=(col*w//4,row*h//3,(col+1)*w//4,(row+1)*h//3)
  a=np.array(line.crop(rect));b=np.array(color.crop(rect));gray=a.min(axis=2)
  labels,count=ndi.label(gray>210)
  candidates=[]
  for label in range(1,count+1):
   yy,xx=np.where(labels==label)
   if len(xx)<200:continue
   if min(xx)==0 or max(xx)==a.shape[1]-1 or min(yy)==0 or max(yy)==a.shape[0]-1:continue
   if labels[int(a.shape[0]*.29),int(a.shape[1]*.5)]==label and yy.mean()<a.shape[0]*.4 and .2*a.shape[1]<xx.mean()<.8*a.shape[1] and np.ptp(xx)>a.shape[1]*.22:
    candidates.append((len(xx),label))
  if not candidates:raise ValueError(f'No enclosed face: {key}')
  face=labels==max(candidates)[1]; yy,xx=np.where(face)
  rgba=np.dstack([a,np.full(gray.shape,255,dtype=np.uint8)])
  exterior=np.isin(labels,np.unique(np.r_[labels[0],labels[-1],labels[:,0],labels[:,-1]]))
  exterior&=gray>210
  hole=ndi.binary_dilation(face,iterations=2)&(gray>140)
  rgba[:,:,3][exterior|hole]=0
  colored=rgba.copy()
  # Color each original closed region with its median generated reference color.
  # Reuse the source line alpha exactly, so the two modes cannot drift.
  palette=np.full((count+1,3),255,dtype=np.float64)
  for label in range(1,count+1):
   mask=labels==label
   if label==max(candidates)[1] or np.any(mask&exterior) or mask.sum()<8:continue
   sample=ndi.binary_erosion(mask,iterations=2)
   if sample.sum()<3:sample=mask
   fill=np.median(b[sample],axis=0).astype(np.uint8)
   palette[label]=fill
  _,indices=ndi.distance_transform_edt(labels==0,return_indices=True)
  nearest=labels[tuple(indices)]
  colored[:,:,:3]=(palette[nearest]*(gray[:,:,None]/255.0)).astype(np.uint8)
  dest=base/key;dest.mkdir(parents=True,exist_ok=True)
  Image.fromarray(rgba).save(dest/'line.png')
  Image.fromarray(colored).save(dest/'color.png')
  Image.fromarray((hole*255).astype(np.uint8)).save(dest/'mask.png')
  box=[int(xx.min()),int(yy.min()),int(xx.max()+1),int(yy.max()+1)]
  info=dict(id=key,pixelWidth=a.shape[1],pixelHeight=a.shape[0],faceBounds=box,
    faceBoundsNormalized=[box[0]/a.shape[1],box[1]/a.shape[0],(box[2]-box[0])/a.shape[1],(box[3]-box[1])/a.shape[0]],
    line=f'assets/characters/{key}/line.png',color=f'assets/characters/{key}/color.png',mask=f'assets/characters/{key}/mask.png')
  (dest/'face.json').write_text(json.dumps(info,indent=2));out.append(info)
(base/'index.json').write_text(json.dumps(out,indent=2))
print('Prepared',len(out),'registered color/line pairs')
