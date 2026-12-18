import json,struct,io,sys
from pathlib import Path
from PIL import Image
import numpy as np
p,out=map(Path,sys.argv[1:3]); size=int(sys.argv[3])
with p.open('rb') as f:
 f.read(12);n,t=struct.unpack('<II',f.read(8)); d=json.loads(f.read(n));n,t=struct.unpack('<II',f.read(8));b=f.read(n)
blobs={}
for im in d['images']:
 i=im['bufferView'];v=d['bufferViews'][i];raw=b[v.get('byteOffset',0):v.get('byteOffset',0)+v['byteLength']];pic=Image.open(io.BytesIO(raw)).convert('RGB')
 pic=pic.resize((size,size),Image.Resampling.LANCZOS)
 if 'normal' in im.get('name','').lower():
  arr=np.asarray(pic).astype(np.float32)/127.5-1.;arr/=np.maximum(np.linalg.norm(arr,axis=2,keepdims=True),1e-5);pic=Image.fromarray(np.clip((arr+1)*127.5,0,255).astype('uint8'));fmt='PNG';im['mimeType']='image/png';opts={'optimize':True}
 else:fmt='JPEG';im['mimeType']='image/jpeg';opts={'quality':92,'subsampling':0,'optimize':True}
 mem=io.BytesIO();pic.save(mem,format=fmt,**opts);blobs[i]=mem.getvalue()
buf=bytearray()
for i,v in enumerate(d['bufferViews']):
 original=b[v.get('byteOffset',0):v.get('byteOffset',0)+v['byteLength']]
 piece=blobs.get(i,original);buf.extend(b'\0'*((-len(buf))%4));v['byteOffset']=len(buf);v['byteLength']=len(piece);buf.extend(piece)
d['buffers'][0]['byteLength']=len(buf)
buf.extend(b'\0'*((-len(buf))%4))
j=json.dumps(d,separators=(',',':')).encode();j+=b' '*((-len(j))%4)
out.write_bytes(struct.pack('<III',0x46546c67,2,12+8+len(j)+8+len(buf))+struct.pack('<II',len(j),0x4e4f534a)+j+struct.pack('<II',len(buf),0x004e4942)+buf)
print(p.stat().st_size,'->',out.stat().st_size)
