import 'dart:convert';
import 'dart:typed_data';

import 'template.dart';

int _entrySequence = 0;
String _newEntryId() =>
    '${DateTime.now().microsecondsSinceEpoch}-${_entrySequence++}';

class Entry {
  final String id;
  String name;
  String detail;
  String? photoPath;
  String? thumbPath;
  String? sourcePath;
  Uint8List? sourceBytes;
  bool sourceDirty;
  String? fitWarning;
  bool automaticFaceFit;
  Uint8List? photoBytes;
  bool photoDirty;
  bool faceOutline;
  double zoom;
  double dx;
  double dy;

  Entry({
    String? id,
    this.name = '',
    this.detail = '',
    this.photoPath,
    this.thumbPath,
    this.sourcePath,
    this.sourceBytes,
    this.sourceDirty = false,
    this.fitWarning,
    this.automaticFaceFit = false,
    this.photoBytes,
    this.photoDirty = false,
    this.faceOutline = false,
    this.zoom = 1,
    this.dx = 0,
    this.dy = 0,
  }) : id = id ?? _newEntryId();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'detail': detail,
    'photo': photoPath,
    'faceOutline': faceOutline,
    'thumb': thumbPath,
    'source': sourcePath,
    'fitWarning': fitWarning,
    'automaticFaceFit': automaticFaceFit,
    'zoom': zoom,
    'dx': dx,
    'dy': dy,
  };

  factory Entry.fromJson(Map<String, dynamic> json) => Entry(
    id: json['id'] as String? ?? _newEntryId(),
    name: json['name'] as String? ?? '',
    detail: json['detail'] as String? ?? '',
    photoPath: json['photo'] as String?,
    faceOutline: json['faceOutline'] as bool? ?? false,
    thumbPath: json['thumb'] as String?,
    sourcePath: json['source'] as String?,
    fitWarning: json['fitWarning'] as String?,
    automaticFaceFit: json['automaticFaceFit'] as bool? ?? false,
    zoom: (json['zoom'] as num?)?.toDouble() ?? 1,
    dx: (json['dx'] as num?)?.toDouble() ?? 0,
    dy: (json['dy'] as num?)?.toDouble() ?? 0,
  );
}

class Project {
  final String id;
  final Template template;
  String heading;
  String fixedText;
  String message;
  bool outline;
  bool blankNames;
  bool cropMarks;
  int copies;
  double nameScale;
  List<Entry> entries;
  String? backgroundPath;
  Uint8List? backgroundBytes;
  bool backgroundDirty;

  Project({
    required this.id,
    required this.template,
    required this.heading,
    this.fixedText = '',
    this.message = '',
    this.outline = false,
    this.blankNames = false,
    this.cropMarks = true,
    this.copies = 1,
    this.nameScale = 1,
    List<Entry>? entries,
    this.backgroundPath,
    this.backgroundBytes,
    this.backgroundDirty = false,
  }) : entries = entries ?? [Entry()];

  factory Project.create(Template template) => Project(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    template: template,
    heading: template.title,
    message: template.category == 'الشهادات'
        ? 'تقديرًا للجهود المميزة والعطاء المستمر'
        : '',
    outline: template.lineArt,
  );

  bool get printsOutline => outline || template.lineArt;

  Map<String, dynamic> toJson() => {
    'schema': 2,
    'id': id,
    'template': template.toJson(),
    'heading': heading,
    'fixedText': fixedText,
    'message': message,
    'outline': outline,
    'blankNames': blankNames,
    'cropMarks': cropMarks,
    'copies': copies,
    'nameScale': nameScale,
    'entries': entries.map((e) => e.toJson()).toList(),
    'background': backgroundPath,
  };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
    id: json['id'] as String,
    template: Template.fromJson(json['template'] as Map<String, dynamic>),
    heading: json['heading'] as String? ?? '',
    fixedText: json['fixedText'] as String? ?? '',
    message: json['message'] as String? ?? '',
    outline: json['outline'] as bool? ?? false,
    blankNames: json['blankNames'] as bool? ?? false,
    cropMarks: json['cropMarks'] as bool? ?? true,
    copies: json['copies'] as int? ?? 1,
    nameScale: (json['nameScale'] as num?)?.toDouble() ?? 1,
    entries: (json['entries'] as List)
        .map((e) => Entry.fromJson(e as Map<String, dynamic>))
        .toList(),
    backgroundPath: json['background'] as String?,
  );

  Project clone() {
    final copy = Project.fromJson(
      jsonDecode(jsonEncode(toJson())) as Map<String, dynamic>,
    );
    for (var i = 0; i < entries.length && i < copy.entries.length; i++) {
      copy.entries[i].photoBytes = entries[i].photoBytes;
      copy.entries[i].photoDirty = entries[i].photoDirty;
      copy.entries[i].sourceBytes = entries[i].sourceBytes;
      copy.entries[i].sourceDirty = entries[i].sourceDirty;
    }
    copy.backgroundBytes = backgroundBytes;
    copy.backgroundDirty = backgroundDirty;
    return copy;
  }
}
