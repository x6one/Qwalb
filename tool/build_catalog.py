"""Build the approved character, school passport and official-frame catalog."""
import json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def layer(t,x,y,w,h,**kw):return dict(type=t,x=x,y=y,w=w,h=h,**kw)
def text(role,y,label='',size=18):return layer('text',20,y,170,14,role=role,text=label,size=size,font='Naskh',color='#29263F',maxLines=1)
def item(id,title,cat,layers,pages=None):
 return dict(id=id,title=title,category=cat,occasion='المدرسة',tags=[cat,title],license='original-generated',width=210,height=297,photo=True,duplex=pages is not None,lineArt=False,pages=pages or [dict(name='الأمام',layers=layers)])
paper=layer('rect',0,0,210,297,role='paper',fill='#FFFFFF')
index=json.loads((ROOT/'assets/characters/index.json').read_text());items=[]
themes={'qatari':'بالزي القطري','graduation':'يوم التخرج','eid':'فرحة العيد'}
hair={'braids':'جدائل','ponytail':'ذيل حصان','curly':'شعر مجعد','scarf':'حجاب ناعم'}
for c in index:
 theme,variant=c['id'].split('-');x,y,w,h=c['faceBoundsNormalized'];ox,oy,ow,oh=25,12,160,240
 layers=[paper,layer('face',ox+x*ow,oy+y*oh,w*ow,h*oh),
   layer('character',ox,oy,ow,oh,path=c['color'],ornament=c['line']),text('name',260),text('fixed',278,size=12)]
 items.append(item('character-'+c['id'],themes[theme]+' • '+hair[variant],'شخصيات الأطفال',layers))
cover=[layer('rect',0,0,210,297,role='paper',fill='#651D32'),layer('rect',12,12,186,273,stroke='#CFAC60',strokeWidth=1),
 layer('text',20,62,170,25,role='heading',text='جواز رحلتي المدرسية',font='Kufi',size=25,color='#CFAC60'),
 layer('ornament',80,114,50,45,ornament='book',fill='#CFAC60'),
 layer('text',20,208,170,18,role='name',size=22,color='#CFAC60'),
 layer('text',20,251,170,16,role='static',text='نشاط تعليمي',size=14,color='#CFAC60')]
inside=[paper,text('heading',22,'بيانات الطالب'),layer('photo',85,52,40,50),text('name',128),text('detail',154),text('fixed',180),
 text('handwritten',212,'الصف: ........................'),text('handwritten',237,'التاريخ: ........................')]
items.append(item('school-passport','جوازي المدرسي','الجواز المدرسي',[],[dict(name='الغلاف',layers=cover),dict(name='البيانات',layers=inside)]))
frame=[paper,layer('rect',12,12,186,273,stroke='#8B6E43',strokeWidth=.8),
 layer('ornament',87,20,36,25,ornament='star8',stroke='#8B6E43'),
 layer('photo',50,65,110,135),text('name',219),text('detail',244),text('fixed',270,size=13)]
items.append(item('official-frame','إطار الصورة الرسمي','إطار رسمي',frame))
(ROOT/'assets/templates/catalog.json').write_text(json.dumps(dict(schema=2,templates=items),ensure_ascii=False,indent=2))
manifest=dict(origin='Original AI-generated drawings for Qawalib; no copied third-party artwork.',
 sources=['assets/characters/source/line-sheet.png','assets/characters/source/color-sheet.png'],
 method='Color regions registered to the original line sheet; face flood-fill mask and bounds per asset.',
 assets=index,testFixtures=[dict(path='test/fixtures/generated-child.png',origin='Original AI-generated fictional testing portrait')])
(ROOT/'licenses/manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2))
print('Built',len(items),'templates')
if __name__=='__main__':pass
