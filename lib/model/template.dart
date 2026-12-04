class TemplateLayer {
  final String type;
  final double x;
  final double y;
  final double w;
  final double h;
  final double x2;
  final double y2;
  final double radius;
  final String? fill;
  final String? stroke;
  final double strokeWidth;
  final String? ornament;
  final String? path;
  final String? role;
  final String text;
  final String font;
  final double size;
  final String align;
  final String color;
  final int maxLines;

  const TemplateLayer({
    required this.type,
    this.x = 0,
    this.y = 0,
    this.w = 0,
    this.h = 0,
    this.x2 = 0,
    this.y2 = 0,
    this.radius = 0,
    this.fill,
    this.stroke,
    this.strokeWidth = 0.4,
    this.ornament,
    this.path,
    this.role,
    this.text = '',
    this.font = 'Naskh',
    this.size = 12,
    this.align = 'center',
    this.color = '#29263F',
    this.maxLines = 2,
  });

  factory TemplateLayer.fromJson(Map<String, dynamic> json) => TemplateLayer(
    type: json['type'] as String,
    x: (json['x'] as num?)?.toDouble() ?? 0,
    y: (json['y'] as num?)?.toDouble() ?? 0,
    w: (json['w'] as num?)?.toDouble() ?? 0,
    h: (json['h'] as num?)?.toDouble() ?? 0,
    x2: (json['x2'] as num?)?.toDouble() ?? 0,
    y2: (json['y2'] as num?)?.toDouble() ?? 0,
    radius: (json['radius'] as num?)?.toDouble() ?? 0,
    fill: json['fill'] as String?,
    stroke: json['stroke'] as String?,
    strokeWidth: (json['strokeWidth'] as num?)?.toDouble() ?? 0.4,
    ornament: json['ornament'] as String?,
    path: json['path'] as String?,
    role: json['role'] as String?,
    text: json['text'] as String? ?? '',
    font: json['font'] as String? ?? 'Naskh',
    size: (json['size'] as num?)?.toDouble() ?? 12,
    align: json['align'] as String? ?? 'center',
    color: json['color'] as String? ?? '#29263F',
    maxLines: json['maxLines'] as int? ?? 2,
  );

  Map<String, dynamic> toJson() => {
    'type': type,
    'x': x,
    'y': y,
    'w': w,
    'h': h,
    'x2': x2,
    'y2': y2,
    'radius': radius,
    'fill': fill,
    'stroke': stroke,
    'strokeWidth': strokeWidth,
    'ornament': ornament,
    'path': path,
    'role': role,
    'text': text,
    'font': font,
    'size': size,
    'align': align,
    'color': color,
    'maxLines': maxLines,
  };
}

class TemplatePage {
  final String name;
  final List<TemplateLayer> layers;
  const TemplatePage({required this.name, required this.layers});

  factory TemplatePage.fromJson(Map<String, dynamic> json) => TemplatePage(
    name: json['name'] as String? ?? 'الأمام',
    layers: (json['layers'] as List)
        .map((e) => TemplateLayer.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'layers': layers.map((e) => e.toJson()).toList(),
  };
}

class Template {
  final String id;
  final String title;
  final String category;
  final String occasion;
  final List<String> tags;
  final String license;
  final double width;
  final double height;
  final bool photo;
  final bool duplex;
  final bool lineArt;
  final List<TemplatePage> pages;

  const Template({
    required this.id,
    required this.title,
    required this.category,
    required this.occasion,
    required this.tags,
    required this.license,
    required this.width,
    required this.height,
    required this.photo,
    required this.duplex,
    required this.lineArt,
    required this.pages,
  });

  factory Template.fromJson(Map<String, dynamic> json) => Template(
    id: json['id'] as String,
    title: json['title'] as String,
    category: json['category'] as String,
    occasion: json['occasion'] as String? ?? 'عام',
    tags:
        (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? const [],
    license: json['license'] as String? ?? 'CC0-1.0',
    width: (json['width'] as num).toDouble(),
    height: (json['height'] as num).toDouble(),
    photo: json['photo'] as bool? ?? false,
    duplex: json['duplex'] as bool? ?? false,
    lineArt: json['lineArt'] as bool? ?? false,
    pages: (json['pages'] as List)
        .map((e) => TemplatePage.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'occasion': occasion,
    'tags': tags,
    'license': license,
    'width': width,
    'height': height,
    'photo': photo,
    'duplex': duplex,
    'lineArt': lineArt,
    'pages': pages.map((e) => e.toJson()).toList(),
  };

  String get sizeLabel {
    String n(double value) =>
        value.toStringAsFixed(value == value.roundToDouble() ? 0 : 1);
    // Keep the millimetre pair left-to-right so Arabic layout does not swap it.
    return '\u200E${n(width)} × ${n(height)} مم';
  }

  /// Geometry signature ignores colors so a recolor cannot pose as a new template.
  String get structureSignature {
    final buffer = StringBuffer('$width×$height|');
    for (final page in pages) {
      buffer.write('#${page.name}');
      for (final layer in page.layers) {
        buffer.write(
          '[${layer.type}:${layer.ornament ?? layer.role ?? ''}'
          '@${layer.x.round()},${layer.y.round()},${layer.w.round()},${layer.h.round()}]',
        );
      }
    }
    return buffer.toString();
  }

  static Template blank() => Template(
    id: 'custom',
    title: 'تصميمي',
    category: 'خاص',
    occasion: 'عام',
    tags: const ['فارغ'],
    license: 'CC0-1.0',
    width: 148,
    height: 105,
    photo: true,
    duplex: false,
    lineArt: false,
    pages: [
      TemplatePage(
        name: 'الأمام',
        layers: const [
          TemplateLayer(
            type: 'rect',
            x: 0,
            y: 0,
            w: 148,
            h: 105,
            fill: '#FFFFFF',
            role: 'paper',
          ),
          TemplateLayer(
            type: 'rect',
            x: 6,
            y: 6,
            w: 136,
            h: 93,
            stroke: '#29263F',
            strokeWidth: 0.5,
            radius: 2,
          ),
          TemplateLayer(type: 'photo', x: 12, y: 16, w: 36, h: 44),
          TemplateLayer(
            type: 'text',
            role: 'heading',
            x: 54,
            y: 18,
            w: 80,
            h: 14,
            size: 16,
            font: 'Kufi',
            align: 'right',
            text: 'تصميمي',
          ),
          TemplateLayer(
            type: 'text',
            role: 'name',
            x: 54,
            y: 38,
            w: 80,
            h: 12,
            size: 14,
            align: 'right',
          ),
          TemplateLayer(
            type: 'text',
            role: 'detail',
            x: 54,
            y: 54,
            w: 80,
            h: 10,
            size: 11,
            align: 'right',
          ),
          TemplateLayer(
            type: 'text',
            role: 'message',
            x: 12,
            y: 72,
            w: 124,
            h: 14,
            size: 11,
            align: 'center',
            maxLines: 2,
          ),
        ],
      ),
    ],
  );
}
