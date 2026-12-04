#!/usr/bin/env python3
"""Author the starter catalog. Layouts are written out one by one.

Colors stay inside the brand palette. A recolor of the same frames is not a template.
"""

import json
from pathlib import Path

INK = "#29263F"
CORAL = "#FFAE95"
IVORY = "#FAF8F6"
LILAC = "#EBE8F3"
CLAY = "#9A472E"
WHITE = "#FFFFFF"
BLACK = "#1A1A1A"
ROOT = Path(__file__).resolve().parents[1]


def rect(x, y, w, h, fill=None, stroke=None, sw=0.4, radius=0, role=None):
    item = {"type": "rect", "x": x, "y": y, "w": w, "h": h, "strokeWidth": sw, "radius": radius}
    if fill:
        item["fill"] = fill
    if stroke:
        item["stroke"] = stroke
    if role:
        item["role"] = role
    return item


def ellipse(x, y, w, h, fill=None, stroke=None, sw=0.4):
    item = {"type": "ellipse", "x": x, "y": y, "w": w, "h": h, "strokeWidth": sw}
    if fill:
        item["fill"] = fill
    if stroke:
        item["stroke"] = stroke
    return item


def line(x1, y1, x2, y2, stroke=INK, sw=0.35):
    return {
        "type": "line",
        "x": x1,
        "y": y1,
        "x2": x2,
        "y2": y2,
        "stroke": stroke,
        "strokeWidth": sw,
    }


def orn(name, x, y, w, h, fill=None, stroke=None, sw=0.45):
    item = {"type": "ornament", "ornament": name, "x": x, "y": y, "w": w, "h": h, "strokeWidth": sw}
    if fill:
        item["fill"] = fill
    if stroke:
        item["stroke"] = stroke
    return item


def text(role, x, y, w, h, size, font="Naskh", align="center", color=INK, lines=2, sample=""):
    return {
        "type": "text",
        "role": role,
        "x": x,
        "y": y,
        "w": w,
        "h": h,
        "size": size,
        "font": font,
        "align": align,
        "color": color,
        "maxLines": lines,
        "text": sample,
    }


def photo(x, y, w, h):
    return {"type": "photo", "x": x, "y": y, "w": w, "h": h}


def paper(w, h, fill=WHITE):
    return rect(0, 0, w, h, fill=fill, role="paper")


def design(id_, title, category, w, h, pages, tags, occasion="عام", line_art=False, license_="CC0-1.0"):
    photo_flag = any(layer["type"] == "photo" for page in pages for layer in page["layers"])
    return {
        "id": id_,
        "title": title,
        "category": category,
        "occasion": occasion,
        "tags": tags,
        "license": license_,
        "width": w,
        "height": h,
        "photo": photo_flag,
        "duplex": len(pages) > 1,
        "lineArt": line_art,
        "pages": pages,
    }


def page(layers, name="الأمام"):
    return {"name": name, "layers": layers}


def T(id_, title, category, w, h, layers, tags, occasion="عام", back=None, line_art=False):
    pages = [page(layers)]
    if back is not None:
        pages.append(page(back, "الخلف"))
    return design(id_, title, category, w, h, pages, tags, occasion, line_art)


items = []

# --- بطاقات الأسماء ---
items.append(T(
    "name-desk", "بطاقة المكتب", "بطاقات الأسماء", 90, 55,
    [
        paper(90, 55, IVORY),
        rect(4, 4, 82, 47, stroke=INK, sw=0.5, radius=2),
        photo(8, 12, 22, 28),
        rect(8, 42, 22, 3, fill=CORAL),
        text("heading", 34, 10, 48, 8, 9, "Kufi", "right", sample="مكتب الاستقبال"),
        text("name", 34, 20, 48, 10, 13, "Naskh", "right"),
        text("detail", 34, 32, 48, 7, 8, "Sans", "right"),
        orn("dots", 72, 40, 10, 6, fill=CORAL),
    ],
    ["بطاقة", "مكتب", "اسم", "معلم"], "المدرسة",
))
items.append(T(
    "name-visitor", "بطاقة الزائر", "بطاقات الأسماء", 70, 110,
    [
        paper(70, 110),
        rect(0, 0, 70, 28, fill=INK),
        text("heading", 6, 8, 58, 12, 13, "Kufi", "center", WHITE, 1, "زائر"),
        ellipse(20, 34, 30, 30, fill=LILAC, stroke=INK, sw=0.45),
        photo(23, 37, 24, 24),
        text("name", 6, 70, 58, 12, 14, "Naskh", "center"),
        line(18, 84, 52, 84, CORAL, 0.8),
        text("detail", 6, 88, 58, 10, 9, "Sans", "center"),
    ],
    ["زائر", "تعريف", "بطاقة"], "عام",
))
items.append(T(
    "name-student", "بطاقة الطالبة", "بطاقات الأسماء", 95, 60,
    [
        paper(95, 60),
        rect(0, 0, 8, 60, fill=CLAY),
        orn("book", 14, 8, 16, 16, fill=LILAC, stroke=INK, sw=0.35),
        text("heading", 34, 8, 54, 8, 10, "Kufi", "right", sample="بطاقة طالبة"),
        text("name", 34, 20, 54, 12, 14, "Naskh", "right"),
        text("detail", 34, 34, 54, 8, 9, "Sans", "right", sample="الصف الرابع"),
        photo(14, 28, 16, 22),
        rect(0, 54, 95, 6, fill=CORAL),
    ],
    ["طالبة", "مدرسة", "بطاقة"], "المدرسة",
))
items.append(T(
    "name-team", "تعريف الفريق", "بطاقات الأسماء", 85, 54,
    [
        paper(85, 54, LILAC),
        orn("star8", 4, 4, 14, 14, fill=CORAL),
        orn("star4", 67, 36, 14, 14, fill=INK),
        text("name", 20, 14, 60, 14, 16, "Kufi", "right"),
        text("detail", 20, 30, 44, 8, 9, "Sans", "right"),
        line(20, 40, 58, 40, CLAY, 0.6),
    ],
    ["فريق", "تعريف", "اسم"], "المدرسة",
))
items.append(T(
    "name-exhibit", "بطاقة المعرض", "بطاقات الأسماء", 80, 120,
    [
        paper(80, 120),
        orn("arch", 10, 6, 60, 36, fill=LILAC, stroke=INK, sw=0.4),
        text("heading", 12, 14, 56, 10, 11, "Kufi", "center", sample="معرض الصف"),
        photo(22, 46, 36, 36),
        text("name", 8, 86, 64, 12, 13, "Naskh", "center"),
        text("fixed", 8, 100, 64, 8, 8, "Sans", "center"),
    ],
    ["معرض", "تعريف", "صورة"], "المدرسة",
))
items.append(T(
    "name-teacher", "بطاقة المعلمة", "بطاقات الأسماء", 100, 62,
    [
        paper(100, 62, IVORY),
        rect(5, 5, 90, 52, stroke=INK, sw=0.7, radius=1),
        rect(8, 8, 84, 46, stroke=CORAL, sw=0.45),
        orn("sprig", 10, 12, 14, 18, stroke=CLAY, sw=0.35),
        text("heading", 26, 12, 66, 8, 9, "Kufi", "center", CLAY, 1, "المعلمة"),
        text("name", 18, 24, 64, 12, 15, "Naskh", "center"),
        text("detail", 18, 40, 64, 8, 9, "Sans", "center"),
    ],
    ["معلمة", "مكتب", "اسم"], "المدرسة",
))

# --- الشهادات ---
items.append(T(
    "cert-thanks", "شهادة تقدير", "الشهادات", 297, 210,
    [
        paper(297, 210, IVORY),
        rect(8, 8, 281, 194, stroke=INK, sw=0.7),
        rect(12, 12, 273, 186, stroke=CORAL, sw=0.45),
        orn("corner", 14, 14, 22, 22, fill=CLAY),
        orn("corner", 261, 14, 22, 22, fill=CLAY),
        orn("corner", 14, 174, 22, 22, fill=CLAY),
        orn("corner", 261, 174, 22, 22, fill=CLAY),
        text("heading", 40, 28, 217, 18, 26, "Kufi", "center"),
        line(90, 52, 207, 52, CORAL, 0.6),
        text("message", 40, 60, 217, 16, 12, "Naskh", "center", lines=2),
        text("name", 40, 86, 217, 20, 22, "Naskh", "center"),
        line(110, 112, 187, 112, INK, 0.35),
        text("detail", 40, 120, 217, 12, 12, "Sans", "center"),
        orn("seal", 128, 140, 40, 40, fill=LILAC, stroke=INK, sw=0.35),
        text("fixed", 40, 184, 217, 10, 11, "Naskh", "center"),
    ],
    ["شهادة", "تقدير", "شكر"], "المدرسة",
))
items.append(T(
    "cert-excellence", "شهادة تفوّق", "الشهادات", 297, 210,
    [
        paper(297, 210),
        rect(0, 0, 70, 210, fill=INK),
        text("heading", 8, 24, 54, 70, 18, "Kufi", "center", WHITE, 3, "شهادة\nتفوّق"),
        orn("star8", 18, 120, 34, 34, fill=CORAL),
        text("name", 86, 40, 190, 22, 24, "Naskh", "right"),
        text("message", 86, 72, 190, 28, 13, "Naskh", "right", lines=3),
        line(86, 112, 250, 112, CLAY, 0.5),
        text("detail", 86, 122, 190, 14, 12, "Sans", "right"),
        text("fixed", 86, 160, 190, 12, 12, "Naskh", "right"),
    ],
    ["تفوق", "شهادة", "تميّز"], "المدرسة",
))
items.append(T(
    "cert-join", "شهادة مشاركة", "الشهادات", 297, 210,
    [
        paper(297, 210, IVORY),
        rect(0, 0, 297, 28, fill=CORAL),
        text("heading", 20, 6, 257, 16, 18, "Kufi", "center", INK),
        orn("ribbon", 70, 40, 157, 22, fill=LILAC, stroke=INK, sw=0.3),
        text("name", 80, 44, 137, 14, 16, "Naskh", "center"),
        text("message", 30, 78, 237, 24, 13, "Naskh", "center", lines=2),
        orn("flower", 24, 120, 36, 36, fill=CORAL, stroke=CLAY, sw=0.3),
        orn("flower", 237, 120, 36, 36, fill=CORAL, stroke=CLAY, sw=0.3),
        text("detail", 70, 130, 157, 14, 12, "Sans", "center"),
        text("fixed", 40, 170, 217, 12, 11, "Naskh", "center"),
    ],
    ["مشاركة", "شهادة", "نشاط"], "المدرسة",
))
items.append(T(
    "cert-course", "شهادة إتمام", "الشهادات", 297, 210,
    [
        paper(297, 210),
        orn("tile", 10, 10, 28, 28, fill=LILAC, stroke=INK, sw=0.35),
        orn("tile", 259, 10, 28, 28, fill=LILAC, stroke=INK, sw=0.35),
        orn("tile", 10, 172, 28, 28, fill=LILAC, stroke=INK, sw=0.35),
        orn("tile", 259, 172, 28, 28, fill=LILAC, stroke=INK, sw=0.35),
        text("heading", 50, 24, 197, 16, 22, "Kufi", "center", sample="شهادة إتمام"),
        text("message", 50, 48, 197, 14, 12, "Naskh", "center", sample="أتمّت الدورة بنجاح"),
        rect(70, 72, 157, 28, fill=IVORY, stroke=INK, sw=0.4),
        text("name", 76, 78, 145, 16, 18, "Naskh", "center"),
        text("detail", 50, 112, 197, 12, 12, "Sans", "center"),
        line(40, 140, 257, 140, CORAL, 1.2),
        text("fixed", 50, 156, 197, 12, 11, "Naskh", "center"),
    ],
    ["دورة", "إتمام", "شهادة"], "المدرسة",
))
items.append(T(
    "cert-sport", "شهادة رياضية", "الشهادات", 297, 210,
    [
        paper(297, 210),
        ellipse(118, 16, 60, 60, stroke=CLAY, sw=0.8),
        orn("star6", 132, 28, 32, 32, fill=CORAL),
        text("heading", 40, 82, 217, 14, 18, "Kufi", "center", sample="شهادة مشاركة رياضية"),
        text("name", 40, 104, 217, 18, 20, "Naskh", "center"),
        orn("sprig", 36, 130, 40, 48, stroke=CLAY, sw=0.4),
        orn("sprig", 220, 130, 40, 48, stroke=CLAY, sw=0.4),
        text("detail", 80, 140, 137, 12, 12, "Sans", "center"),
        text("fixed", 80, 160, 137, 12, 11, "Naskh", "center"),
    ],
    ["رياضة", "مشاركة", "شهادة"], "المدرسة",
))

# --- الملصقات ---
items.append(T(
    "sticker-notebook", "ملصق الدفتر", "الملصقات", 70, 32,
    [
        paper(70, 32),
        rect(1, 1, 68, 30, stroke=INK, sw=0.4, radius=4),
        orn("pencil", 4, 6, 12, 18, stroke=CLAY, sw=0.35),
        text("name", 18, 6, 48, 12, 11, "Kufi", "right"),
        text("detail", 18, 18, 48, 8, 8, "Sans", "right"),
    ],
    ["دفتر", "ملصق", "اسم"], "المدرسة",
))
items.append(T(
    "sticker-jar", "ملصق العلبة", "الملصقات", 60, 60,
    [
        paper(60, 60),
        ellipse(2, 2, 56, 56, fill=IVORY, stroke=INK, sw=0.6),
        ellipse(8, 8, 44, 44, stroke=CORAL, sw=0.4),
        text("heading", 12, 16, 36, 10, 8, "Kufi", "center", sample="علبة"),
        text("name", 12, 28, 36, 12, 9, "Naskh", "center"),
    ],
    ["علبة", "دائري", "ملصق"], "البيت",
))
items.append(T(
    "sticker-tools", "تصنيف الأدوات", "الملصقات", 55, 55,
    [
        paper(55, 55, LILAC),
        orn("diamond", 6, 6, 43, 43, fill=WHITE, stroke=INK, sw=0.45),
        text("name", 12, 22, 31, 12, 9, "Kufi", "center"),
    ],
    ["أدوات", "تصنيف", "ملصق"], "المدرسة",
))
items.append(T(
    "sticker-spine", "كعب المكتبة", "الملصقات", 28, 90,
    [
        paper(28, 90),
        rect(0, 0, 28, 90, fill=INK),
        rect(3, 3, 22, 84, stroke=CORAL, sw=0.4),
        text("name", 4, 10, 20, 50, 11, "Kufi", "center", WHITE, 4),
        text("detail", 4, 66, 20, 16, 8, "Sans", "center", CORAL, 2),
    ],
    ["مكتبة", "كعب", "تصنيف"], "المدرسة",
))
items.append(T(
    "sticker-gift", "ملصق الهدية", "الملصقات", 50, 70,
    [
        paper(50, 70),
        orn("gift", 10, 6, 30, 28, fill=CORAL, stroke=INK, sw=0.35),
        text("name", 4, 38, 42, 12, 10, "Naskh", "center"),
        text("message", 4, 52, 42, 12, 8, "Sans", "center", lines=2, sample="مع المحبة"),
    ],
    ["هدية", "ملصق", "اسم"], "عام",
))

# --- التوزيعات ---
items.append(T(
    "favor-eid", "توزيعة العيد", "بطاقات التوزيعات", 70, 100,
    [
        paper(70, 100, IVORY),
        orn("crescent", 12, 8, 46, 40, fill=CORAL),
        orn("star4", 48, 10, 12, 12, fill=CLAY),
        text("heading", 8, 52, 54, 12, 12, "Kufi", "center", sample="عيدكم مبارك"),
        text("name", 8, 68, 54, 12, 11, "Naskh", "center"),
        text("fixed", 8, 82, 54, 10, 8, "Sans", "center"),
    ],
    ["عيد", "توزيعة", "حلويات"], "العيد",
))
items.append(T(
    "favor-grad", "فاصل التخرّج", "بطاقات التوزيعات", 45, 140,
    [
        paper(45, 140),
        rect(0, 0, 45, 18, fill=INK),
        text("heading", 3, 3, 39, 12, 8, "Kufi", "center", WHITE, 1, "تخرّج"),
        orn("ribbon", 4, 28, 37, 12, fill=CORAL),
        text("name", 4, 48, 37, 28, 11, "Naskh", "center", lines=3),
        line(10, 84, 35, 84, CLAY, 0.5),
        orn("star8", 12, 96, 21, 21, fill=LILAC, stroke=INK, sw=0.3),
        text("fixed", 4, 120, 37, 12, 8, "Sans", "center"),
    ],
    ["تخرج", "فاصل", "توزيعة"], "التخرج",
))
items.append(T(
    "favor-baby", "توزيعة المولود", "بطاقات التوزيعات", 80, 80,
    [
        paper(80, 80, LILAC),
        ellipse(8, 8, 64, 64, fill=WHITE),
        orn("cloud", 20, 16, 40, 24, fill=IVORY, stroke=INK, sw=0.3),
        text("heading", 14, 40, 52, 10, 10, "Kufi", "center", sample="مولود جديد"),
        text("name", 14, 52, 52, 12, 12, "Naskh", "center"),
    ],
    ["مولود", "توزيعة", "مواليد"], "المولود",
))
items.append(T(
    "favor-guest", "شكر الضيف", "بطاقات التوزيعات", 75, 75,
    [
        paper(75, 75),
        orn("seal", 10, 8, 55, 55, fill=IVORY, stroke=CLAY, sw=0.45),
        text("heading", 20, 24, 35, 10, 8, "Kufi", "center", CLAY, 1, "شكرًا"),
        text("name", 18, 36, 39, 12, 9, "Naskh", "center"),
    ],
    ["ضيف", "شكر", "توزيعة"], "عام",
))
items.append(T(
    "favor-ramadan", "توزيعة رمضان", "بطاقات التوزيعات", 68, 120,
    [
        paper(68, 120, INK),
        orn("lantern", 16, 10, 36, 48, fill=CORAL, stroke=IVORY, sw=0.35),
        text("heading", 6, 64, 56, 14, 13, "Kufi", "center", IVORY, 1, "رمضان كريم"),
        text("name", 6, 82, 56, 12, 11, "Naskh", "center", CORAL),
        text("message", 6, 98, 56, 12, 8, "Sans", "center", WHITE, 2),
    ],
    ["رمضان", "فانوس", "توزيعة"], "رمضان",
))

# --- الدعوات ---
items.append(T(
    "invite-party", "دعوة حفل الصف", "الدعوات", 105, 148,
    [
        paper(105, 148, IVORY),
        orn("balloon", 10, 8, 22, 30, fill=CORAL, stroke=INK, sw=0.3),
        orn("balloon", 73, 12, 20, 28, fill=LILAC, stroke=INK, sw=0.3),
        orn("bunting", 8, 40, 89, 16, stroke=CLAY, sw=0.4),
        text("heading", 12, 60, 81, 14, 14, "Kufi", "center", sample="دعوة حفل"),
        text("message", 12, 78, 81, 18, 11, "Naskh", "center", lines=2, sample="يسعدنا حضوركم"),
        text("name", 12, 100, 81, 12, 12, "Naskh", "center"),
        text("detail", 12, 116, 81, 16, 10, "Sans", "center", lines=2),
    ],
    ["حفلة", "صف", "دعوة"], "المدرسة",
))
items.append(T(
    "invite-exhibit", "دعوة المعرض", "الدعوات", 148, 105,
    [
        paper(148, 105),
        rect(0, 0, 148, 22, fill=INK),
        text("heading", 10, 4, 128, 14, 14, "Kufi", "center", WHITE, 1, "دعوة لحضور المعرض"),
        orn("arch", 8, 30, 40, 48, fill=LILAC, stroke=INK, sw=0.35),
        text("message", 54, 32, 84, 24, 12, "Naskh", "right", lines=3),
        text("detail", 54, 62, 84, 16, 11, "Sans", "right", lines=2),
        text("fixed", 10, 86, 128, 10, 10, "Naskh", "center"),
    ],
    ["معرض", "دعوة"], "المدرسة",
))
items.append(T(
    "invite-opening", "دعوة افتتاح", "الدعوات", 105, 148,
    [
        paper(105, 148),
        rect(8, 8, 89, 132, stroke=INK, sw=0.8),
        rect(12, 12, 81, 124, stroke=CORAL, sw=0.4),
        orn("diamond", 42, 20, 21, 21, fill=CLAY),
        text("heading", 16, 46, 73, 16, 14, "Kufi", "center", sample="دعوة افتتاح"),
        line(30, 66, 75, 66, INK, 0.3),
        text("message", 16, 72, 73, 24, 11, "Naskh", "center", lines=3),
        text("detail", 16, 104, 73, 16, 10, "Sans", "center", lines=2),
    ],
    ["افتتاح", "دعوة"], "عام",
))
items.append(T(
    "invite-grad", "دعوة التخرّج", "الدعوات", 120, 170,
    [
        paper(120, 170, IVORY),
        orn("ribbon", 15, 16, 90, 18, fill=INK),
        text("heading", 25, 18, 70, 12, 12, "Kufi", "center", WHITE, 1, "حفل التخرّج"),
        text("name", 16, 48, 88, 16, 16, "Naskh", "center"),
        text("message", 16, 72, 88, 28, 12, "Naskh", "center", lines=3, sample="يدعوكم لحضور حفل التخرّج"),
        orn("star8", 46, 108, 28, 28, fill=CORAL),
        text("detail", 16, 142, 88, 16, 11, "Sans", "center", lines=2),
    ],
    ["تخرج", "دعوة", "حفل"], "التخرج",
))
items.append(T(
    "invite-meeting", "دعوة اللقاء", "الدعوات", 105, 148,
    [
        paper(105, 148),
        rect(0, 0, 105, 36, fill=LILAC),
        text("heading", 10, 8, 85, 18, 16, "Kufi", "right", sample="دعوة لقاء"),
        rect(12, 48, 36, 28, fill=IVORY, stroke=INK, sw=0.4, radius=2),
        text("static", 14, 52, 32, 8, 8, "Sans", "center", CLAY, 1, "اليوم"),
        text("detail", 14, 60, 32, 12, 9, "Kufi", "center"),
        text("message", 54, 48, 42, 36, 11, "Naskh", "right", lines=3),
        text("name", 12, 96, 81, 12, 13, "Naskh", "right"),
        text("fixed", 12, 116, 81, 12, 10, "Sans", "right"),
        line(12, 134, 93, 134, CORAL, 1),
    ],
    ["لقاء", "اجتماع", "دعوة"], "المدرسة",
))

# --- جوازات ---
def passport(id_, title, tags, cover, inside):
    return T(id_, title, "جوازات الأنشطة", 297, 210, cover, tags, "المدرسة", inside)

items.append(passport(
    "pass-reading", "جواز القراءة", ["قراءة", "جواز", "كتاب"],
    [
        paper(297, 210, INK),
        orn("book", 30, 40, 70, 70, fill=CORAL, stroke=IVORY, sw=0.4),
        text("heading", 120, 50, 150, 24, 26, "Kufi", "right", IVORY, 2, "جواز القراءة"),
        text("name", 120, 86, 150, 18, 18, "Naskh", "right", WHITE),
        text("fixed", 120, 120, 150, 14, 12, "Sans", "right", CORAL),
        rect(0, 186, 297, 24, fill=CORAL),
        text("detail", 20, 190, 257, 14, 12, "Kufi", "center", INK),
    ],
    [
        paper(297, 210, IVORY),
        text("heading", 16, 12, 265, 14, 16, "Kufi", "right", sample="سجل القراءة"),
        rect(16, 36, 265, 22, stroke=INK, sw=0.35),
        rect(16, 62, 265, 22, stroke=INK, sw=0.35),
        rect(16, 88, 265, 22, stroke=INK, sw=0.35),
        rect(16, 114, 265, 22, stroke=INK, sw=0.35),
        rect(16, 140, 265, 22, stroke=INK, sw=0.35),
        text("handwritten", 24, 40, 80, 12, 11, "Naskh", "right", sample="اسم الكتاب"),
        text("handwritten", 24, 66, 80, 12, 11, "Naskh", "right", sample="اسم الكتاب"),
        text("handwritten", 24, 92, 80, 12, 11, "Naskh", "right", sample="اسم الكتاب"),
        text("name", 180, 176, 100, 14, 12, "Naskh", "left"),
    ],
))
items.append(passport(
    "pass-trip", "جواز الرحلة", ["رحلة", "جواز", "صف"],
    [
        paper(297, 210, IVORY),
        orn("sun", 18, 16, 48, 48, fill=CORAL, stroke=CLAY, sw=0.35),
        orn("palm", 210, 24, 64, 80, fill=LILAC, stroke=INK, sw=0.35),
        text("heading", 70, 36, 140, 20, 22, "Kufi", "center", sample="جواز الرحلة"),
        text("name", 70, 70, 140, 16, 16, "Naskh", "center"),
        rect(0, 150, 297, 60, fill=INK),
        text("detail", 20, 168, 257, 16, 14, "Sans", "center", WHITE),
    ],
    [
        paper(297, 210),
        text("heading", 16, 12, 200, 14, 14, "Kufi", "right", sample="محطات الرحلة"),
        ellipse(24, 40, 28, 28, stroke=CLAY, sw=0.6),
        ellipse(24, 80, 28, 28, stroke=CLAY, sw=0.6),
        ellipse(24, 120, 28, 28, stroke=CLAY, sw=0.6),
        ellipse(24, 160, 28, 28, stroke=CLAY, sw=0.6),
        text("static", 30, 48, 16, 12, 12, "Kufi", "center", sample="١"),
        text("static", 30, 88, 16, 12, 12, "Kufi", "center", sample="٢"),
        text("static", 30, 128, 16, 12, 12, "Kufi", "center", sample="٣"),
        text("static", 30, 168, 16, 12, 12, "Kufi", "center", sample="٤"),
        line(60, 54, 260, 54, INK, 0.3),
        line(60, 94, 260, 94, INK, 0.3),
        line(60, 134, 260, 134, INK, 0.3),
        line(60, 174, 260, 174, INK, 0.3),
    ],
))
items.append(passport(
    "pass-stations", "جواز المحطات", ["محطات", "تعلم", "جواز"],
    [
        paper(297, 210),
        rect(12, 12, 273, 186, stroke=INK, sw=1),
        text("heading", 30, 28, 237, 20, 24, "Kufi", "center", sample="جواز المحطات"),
        orn("diamond", 30, 70, 28, 28, fill=CORAL),
        orn("diamond", 134, 70, 28, 28, fill=LILAC, stroke=INK, sw=0.4),
        orn("diamond", 238, 70, 28, 28, fill=CLAY),
        text("name", 40, 120, 217, 18, 18, "Naskh", "center"),
        text("fixed", 40, 150, 217, 14, 12, "Sans", "center"),
    ],
    [
        paper(297, 210, LILAC),
        text("heading", 16, 12, 265, 14, 14, "Kufi", "right", sample="أنجزتُ"),
        rect(16, 36, 80, 70, fill=WHITE, radius=4),
        rect(108, 36, 80, 70, fill=WHITE, radius=4),
        rect(200, 36, 80, 70, fill=WHITE, radius=4),
        rect(16, 116, 80, 70, fill=WHITE, radius=4),
        rect(108, 116, 80, 70, fill=WHITE, radius=4),
        rect(200, 116, 80, 70, fill=WHITE, radius=4),
        text("handwritten", 20, 90, 72, 10, 9, "Sans", "center", sample="المحطة"),
    ],
))
items.append(passport(
    "pass-achieve", "جواز الإنجاز", ["إنجاز", "نجوم", "جواز"],
    [
        paper(297, 210, IVORY),
        orn("star8", 20, 20, 36, 36, fill=CORAL),
        orn("star8", 241, 20, 36, 36, fill=CORAL),
        orn("star6", 20, 150, 30, 30, fill=CLAY),
        orn("star6", 247, 150, 30, 30, fill=CLAY),
        text("heading", 60, 40, 177, 22, 24, "Kufi", "center", sample="جواز الإنجاز"),
        text("name", 60, 78, 177, 18, 18, "Naskh", "center"),
        rect(80, 112, 137, 36, stroke=INK, sw=0.5, radius=2),
        text("detail", 86, 120, 125, 18, 12, "Sans", "center", lines=2),
    ],
    [
        paper(297, 210),
        text("heading", 16, 12, 200, 12, 14, "Kufi", "right", sample="نجوم الأسبوع"),
        *[orn("star4", 20 + (i % 8) * 34, 36 + (i // 8) * 40, 22, 22, stroke=INK, sw=0.45) for i in range(16)],
    ],
))
items.append(passport(
    "pass-knowledge", "جواز المعرفة", ["معرفة", "جواز", "قوس"],
    [
        paper(297, 210),
        orn("arch", 90, 16, 117, 90, fill=LILAC, stroke=INK, sw=0.45),
        text("heading", 110, 48, 77, 16, 14, "Kufi", "center", sample="المعرفة"),
        text("name", 40, 120, 217, 18, 18, "Naskh", "center"),
        text("fixed", 40, 150, 217, 14, 12, "Sans", "center"),
        line(40, 176, 257, 176, CORAL, 1.4),
    ],
    [
        paper(297, 210, IVORY),
        text("heading", 16, 14, 180, 12, 14, "Kufi", "right", sample="ماذا تعلمت؟"),
        line(16, 40, 270, 40, INK, 0.3),
        line(16, 58, 270, 58, INK, 0.3),
        line(16, 76, 270, 76, INK, 0.3),
        line(16, 94, 270, 94, INK, 0.3),
        line(16, 112, 270, 112, INK, 0.3),
        line(16, 130, 270, 130, INK, 0.3),
        photo(220, 146, 50, 48),
        text("name", 16, 170, 180, 14, 12, "Naskh", "right"),
    ],
))

# --- أوراق الأنشطة ---
items.append(T(
    "act-words", "بطاقات الكلمات", "أوراق الأنشطة", 210, 297,
    [
        paper(210, 297),
        text("heading", 12, 10, 186, 14, 16, "Kufi", "right", sample="بطاقات الكلمات"),
        *[rect(12 + (i % 2) * 96, 32 + (i // 2) * 48, 90, 42, stroke=INK, sw=0.4, radius=2) for i in range(10)],
        text("handwritten", 18, 46, 76, 12, 11, "Naskh", "center", sample="الكلمة"),
        text("name", 12, 274, 186, 12, 11, "Sans", "right"),
    ],
    ["كلمات", "بطاقات", "نشاط"], "المدرسة",
))
items.append(T(
    "act-board", "لوحة الإنجاز", "أوراق الأنشطة", 210, 297,
    [
        paper(210, 297, IVORY),
        rect(0, 0, 210, 36, fill=INK),
        text("heading", 12, 8, 186, 18, 16, "Kufi", "center", WHITE, 1, "لوحة الإنجاز"),
        text("name", 12, 44, 186, 12, 13, "Naskh", "right"),
        *[orn("star8", 18 + (i % 4) * 48, 70 + (i // 4) * 48, 32, 32, stroke=CLAY, sw=0.45) for i in range(12)],
        text("fixed", 12, 270, 186, 12, 11, "Sans", "center"),
    ],
    ["إنجاز", "نجوم", "لوحة"], "المدرسة",
))
items.append(T(
    "act-match", "مطابقة الصور", "أوراق الأنشطة", 210, 297,
    [
        paper(210, 297),
        text("heading", 12, 10, 186, 14, 16, "Kufi", "right", sample="طابق الصورة"),
        photo(16, 36, 50, 60),
        photo(80, 36, 50, 60),
        photo(144, 36, 50, 60),
        line(16, 110, 66, 110, INK, 0.35),
        line(80, 110, 130, 110, INK, 0.35),
        line(144, 110, 194, 110, INK, 0.35),
        photo(16, 130, 50, 60),
        photo(80, 130, 50, 60),
        photo(144, 130, 50, 60),
        line(16, 204, 66, 204, INK, 0.35),
        line(80, 204, 130, 204, INK, 0.35),
        line(144, 204, 194, 204, INK, 0.35),
        text("name", 12, 250, 186, 14, 12, "Naskh", "right"),
        text("detail", 12, 268, 186, 12, 11, "Sans", "right"),
    ],
    ["مطابقة", "صور", "نشاط"], "المدرسة",
))
items.append(T(
    "act-steps", "خطوات النشاط", "أوراق الأنشطة", 210, 297,
    [
        paper(210, 297),
        text("heading", 12, 12, 186, 16, 16, "Kufi", "right", sample="خطوات النشاط"),
        *[ellipse(16, 40 + i * 46, 22, 22, fill=CORAL if i % 2 == 0 else LILAC, stroke=INK, sw=0.4) for i in range(5)],
        *[text("static", 18, 44 + i * 46, 18, 14, 12, "Kufi", "center", sample=str(i + 1)) for i in range(5)],
        *[line(46, 50 + i * 46, 186, 50 + i * 46, INK, 0.35) for i in range(5)],
        *[line(46, 62 + i * 46, 160, 62 + i * 46, CLAY, 0.25) for i in range(5)],
    ],
    ["خطوات", "نشاط", "ترتيب"], "المدرسة",
))
items.append(T(
    "act-learn", "بطاقة التعلّم", "أوراق الأنشطة", 210, 297,
    [
        paper(210, 297, IVORY),
        rect(12, 12, 186, 273, stroke=INK, sw=0.6, radius=4),
        photo(28, 28, 154, 90),
        text("heading", 24, 128, 162, 16, 16, "Kufi", "center"),
        line(40, 150, 170, 150, CORAL, 0.8),
        text("name", 24, 158, 162, 14, 14, "Naskh", "center"),
        line(28, 186, 182, 186, INK, 0.3),
        line(28, 202, 182, 202, INK, 0.3),
        line(28, 218, 182, 218, INK, 0.3),
        line(28, 234, 182, 234, INK, 0.3),
        text("handwritten", 28, 248, 80, 10, 10, "Sans", "right", sample="ملاحظتي"),
        text("fixed", 24, 264, 162, 12, 10, "Sans", "center"),
    ],
    ["تعلم", "ملاحظة", "صورة"], "المدرسة",
))

# --- بطاقات المناسبات ---
items.append(T(
    "occ-grad", "مبارك التخرّج", "بطاقات المناسبات", 105, 148,
    [
        paper(105, 148),
        rect(0, 0, 105, 42, fill=INK),
        orn("ribbon", 12, 28, 81, 16, fill=CORAL),
        text("heading", 12, 8, 81, 16, 13, "Kufi", "center", WHITE, 1, "مبارك التخرّج"),
        text("name", 12, 58, 81, 16, 16, "Naskh", "center"),
        text("message", 12, 82, 81, 28, 12, "Naskh", "center", lines=3, sample="إلى قمة جديدة"),
        orn("star8", 38, 116, 28, 22, fill=LILAC, stroke=INK, sw=0.3),
    ],
    ["تخرج", "تهنئة", "مبارك"], "التخرج",
))
items.append(T(
    "occ-eid", "عيدكم مبارك", "بطاقات المناسبات", 148, 105,
    [
        paper(148, 105, IVORY),
        orn("crescent", 8, 18, 48, 48, fill=INK),
        orn("star4", 44, 14, 14, 14, fill=CORAL),
        orn("star4", 18, 8, 10, 10, fill=CLAY),
        text("heading", 62, 22, 76, 22, 18, "Kufi", "right", lines=2, sample="عيدكم مبارك"),
        text("name", 62, 52, 76, 14, 13, "Naskh", "right"),
        text("message", 62, 70, 76, 18, 10, "Sans", "right", lines=2),
    ],
    ["عيد", "تهنئة", "هلال"], "العيد",
))
items.append(T(
    "occ-welcome", "أهلًا بكم", "بطاقات المناسبات", 148, 105,
    [
        paper(148, 105, LILAC),
        text("heading", 12, 18, 124, 28, 28, "Kufi", "center", sample="أهلًا بكم"),
        line(40, 52, 108, 52, CLAY, 0.8),
        text("message", 16, 60, 116, 16, 12, "Naskh", "center"),
        text("fixed", 16, 80, 116, 12, 11, "Sans", "center"),
    ],
    ["ترحيب", "اهلا", "بطاقة"], "عام",
))
items.append(T(
    "occ-thanks", "شكرًا لك", "بطاقات المناسبات", 105, 148,
    [
        paper(105, 148),
        orn("flower", 28, 16, 48, 48, fill=CORAL, stroke=CLAY, sw=0.35),
        text("heading", 12, 70, 81, 18, 18, "Kufi", "center", CLAY, 1, "شكرًا لك"),
        text("name", 12, 94, 81, 14, 13, "Naskh", "center"),
        text("message", 14, 114, 77, 18, 11, "Sans", "center", lines=2),
    ],
    ["شكر", "امتنان", "بطاقة"], "عام",
))
items.append(T(
    "occ-newborn", "مبروك المولود", "بطاقات المناسبات", 148, 100,
    [
        paper(148, 100),
        rect(0, 70, 148, 30, fill=LILAC),
        orn("cloud", 16, 12, 46, 28, fill=IVORY, stroke=INK, sw=0.3),
        text("heading", 70, 16, 68, 20, 14, "Kufi", "right", lines=2, sample="مبروك المولود"),
        text("name", 70, 42, 68, 14, 13, "Naskh", "right"),
        text("message", 12, 78, 124, 14, 11, "Sans", "center"),
    ],
    ["مولود", "تهنئة", "مبروك"], "المولود",
))

# --- أوراق التلوين: outlines only ---
def coloring(id_, title, tags, layers, occasion="عام"):
    return T(id_, title, "أوراق التلوين", 210, 297, layers, tags, occasion, line_art=True)

def color_page(title, motif, mx, my, mw, mh):
    return [
        paper(210, 297),
        rect(8, 8, 194, 281, stroke=BLACK, sw=0.6, radius=2),
        text("heading", 16, 16, 178, 16, 16, "Kufi", "center", BLACK, 1, title),
        orn(motif, mx, my, mw, mh, stroke=BLACK, sw=1.05),
        text("handwritten", 24, 262, 162, 12, 11, "Naskh", "center", BLACK, 1, "اسمي: ............"),
    ]

items.append(coloring("color-cat", "لوّن القطة", ["تلوين", "قطة", "حيوان"], color_page("القطة", "cat", 30, 48, 150, 190)))
items.append(coloring("color-bird", "لوّن العصفور", ["تلوين", "عصفور", "حيوان"], color_page("العصفور", "bird", 24, 70, 162, 140)))
items.append(coloring("color-fish", "لوّن السمكة", ["تلوين", "سمكة", "حيوان"], color_page("السمكة", "fish", 16, 80, 178, 120)))
items.append(coloring("color-butterfly", "لوّن الفراشة", ["تلوين", "فراشة"], color_page("الفراشة", "butterfly", 28, 50, 154, 180)))
items.append(coloring(
    "color-mosque", "لوّن المسجد", ["تلوين", "مسجد", "عيد"],
    color_page("المسجد", "mosque", 30, 60, 150, 170),
    "العيد",
))
items.append(coloring(
    "color-lantern", "فانوس رمضان", ["تلوين", "فانوس", "رمضان", "هلال"],
    [
        paper(210, 297),
        rect(8, 8, 194, 281, stroke=BLACK, sw=0.6),
        text("heading", 16, 16, 178, 16, 16, "Kufi", "center", BLACK, 1, "رمضان"),
        orn("lantern", 55, 48, 100, 150, stroke=BLACK, sw=1.1),
        orn("crescent", 16, 70, 36, 36, stroke=BLACK, sw=0.9),
        orn("star8", 156, 64, 32, 32, stroke=BLACK, sw=0.8),
        text("handwritten", 24, 262, 162, 12, 11, "Naskh", "center", BLACK, 1, "اسمي: ............"),
    ],
    "رمضان",
))
items.append(coloring(
    "color-alef", "حرف الألف", ["تلوين", "حرف", "ألف", "مدرسة"],
    [
        paper(210, 297),
        rect(8, 8, 194, 281, stroke=BLACK, sw=0.6),
        text("heading", 16, 16, 178, 14, 14, "Kufi", "center", BLACK, 1, "حرف الألف"),
        rect(96, 48, 18, 150, stroke=BLACK, sw=1.3, radius=4),
        orn("diamond", 90, 36, 30, 22, stroke=BLACK, sw=0.9),
        orn("apple", 28, 150, 52, 60, stroke=BLACK, sw=0.9),
        text("static", 140, 100, 40, 40, 36, "Kufi", "center", BLACK, 1, "أ"),
        text("handwritten", 24, 250, 162, 12, 11, "Naskh", "center", BLACK, 1, "أكتب الحرف"),
    ],
    "المدرسة",
))
items.append(coloring(
    "color-school", "مدرستي", ["تلوين", "مدرسة", "بيت"],
    [
        paper(210, 297),
        rect(8, 8, 194, 281, stroke=BLACK, sw=0.6),
        text("heading", 16, 16, 178, 14, 14, "Kufi", "center", BLACK, 1, "مدرستي"),
        orn("school", 30, 48, 150, 120, stroke=BLACK, sw=1.0),
        orn("sun", 150, 40, 40, 40, stroke=BLACK, sw=0.8),
        orn("apple", 36, 180, 40, 46, stroke=BLACK, sw=0.85),
        orn("book", 130, 186, 46, 40, stroke=BLACK, sw=0.85),
        text("handwritten", 24, 250, 162, 12, 11, "Naskh", "center", BLACK, 1, "اسمي: ............"),
    ],
    "المدرسة",
))


def signature(item):
    parts = [f"{item['width']}x{item['height']}"]
    for pg in item["pages"]:
        parts.append(pg["name"])
        for layer in pg["layers"]:
            parts.append(
                "{type}:{orn}:{role}@{x},{y},{w},{h}".format(
                    type=layer["type"],
                    orn=layer.get("ornament") or "",
                    role=layer.get("role") or "",
                    x=round(layer.get("x", 0)),
                    y=round(layer.get("y", 0)),
                    w=round(layer.get("w", 0)),
                    h=round(layer.get("h", 0)),
                )
            )
    return "|".join(parts)


def main():
    sigs = [signature(item) for item in items]
    duplicates = {sig for sig in sigs if sigs.count(sig) > 1}
    if duplicates:
        raise SystemExit(f"duplicate layouts: {len(duplicates)}")
    if len(items) < 40:
        raise SystemExit("need at least 40 templates")
    payload = {"schema": 2, "templates": items}
    target = ROOT / "assets" / "templates" / "catalog.json"
    target.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"wrote {len(items)} templates to {target}")


if __name__ == "__main__":
    main()
