String searchable(String value) => value
    .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .toLowerCase();

const catalogCategories = [
  'الكل',
  'شخصيات الأطفال',
  'الجواز المدرسي',
  'إطار رسمي',
];
