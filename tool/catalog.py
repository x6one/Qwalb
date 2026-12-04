import json
from pathlib import Path
groups=[
('بطاقات الأسماء',85,55,['بطاقة مكتب','بطاقة زائر','بطاقة طالبة','تعريف فريق','بطاقة معرض']),
('الشهادات',297,210,['شهادة تقدير','شهادة تفوّق','شهادة مشاركة','شهادة إتمام','شكر وتقدير']),
('الملصقات',60,40,['ملصق دفتر','ملصق أدوات','ملصق علبة','تصنيف مكتبة','ملصق هدية']),
('التوزيعات',70,100,['توزيعة العيد','توزيعة تخرّج','توزيعة مولود','شكر ضيف','توزيعة رمضان']),
('الدعوات',105,148,['دعوة حفل','دعوة معرض','دعوة افتتاح','دعوة تخرّج','دعوة لقاء']),
('جوازات الأنشطة',297,210,['جواز القراءة','جواز الرحلة','جواز المحطات','جواز الإنجاز','جواز المعرفة']),
('أوراق الأنشطة',210,297,['بطاقات الكلمات','لوحة الإنجاز','مطابقة الصور','خطوات النشاط','بطاقة التعلّم']),
('بطاقات المناسبات',105,148,['مبارك التخرّج','عيدكم مبارك','أهلًا بكم','شكرًا لك','مبروك المولود'])]
colors=[0xff8c6448,0xff49685c,0xff8b5f71,0xff535b8c,0xff9b4b40]
items=[]
# Forty authored layouts, category-specific sizes and content; alternate colors stay in the editor.
for cat,w,h,titles in groups:
 for style,title in enumerate(titles):
  items.append(dict(id=f'{len(items)+1:04}',title=title,category=cat,occasion=('العيد' if 'العيد' in title else 'المدرسة' if cat in ['الشهادات','جوازات الأنشطة','أوراق الأنشطة'] else 'عام'),
   width=w,height=h,style=style,color=colors[style],photo=cat in ['بطاقات الأسماء','جوازات الأنشطة','أوراق الأنشطة'],duplex=cat=='جوازات الأنشطة'))
Path('assets/templates/catalog.json').write_text(json.dumps(items,ensure_ascii=False,indent=2))
