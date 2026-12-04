String searchable(String value) => value
    .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .toLowerCase();

const catalogCategories = [
  'الكل',
  'الشهادات',
  'بطاقات الأسماء',
  'الدعوات',
  'توزيعات',
  'جوازات الأنشطة',
  'تلوين',
  'مناسبات ثقافية',
];
