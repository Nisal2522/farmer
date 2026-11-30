enum OspFormatType { tbl, txt, lbl, lst, unknown }

class OspSourceModel {
  final String reference;
  final String excerpt;

  const OspSourceModel({required this.reference, required this.excerpt});

  bool get hasContent => reference.isNotEmpty || excerpt.isNotEmpty;
}

class OspEntryModel {
  final Map<String, String> fields;
  final OspSourceModel source;

  const OspEntryModel({required this.fields, required this.source});
}

class OspFormatBlockModel {
  final OspFormatType type;
  final List<OspEntryModel> entries;

  const OspFormatBlockModel({required this.type, required this.entries});

  List<OspSourceModel> get sources {
    final seen = <String>{};
    final result = <OspSourceModel>[];

    for (final entry in entries) {
      if (!entry.source.hasContent) continue;
      final key = '${entry.source.reference}|${entry.source.excerpt}';
      if (seen.add(key)) {
        result.add(entry.source);
      }
    }

    return result;
  }
}

class OspCardModel {
  final String cardName;
  final String summary;
  final int index;
  final String status;
  final List<OspFormatBlockModel> formats;

  const OspCardModel({
    required this.cardName,
    this.summary = '',
    required this.index,
    required this.status,
    required this.formats,
  });

  factory OspCardModel.fromJson(Map<String, dynamic> json) {
    final rawFormats = json['FORMAT'] as List<dynamic>? ?? const [];

    return OspCardModel(
      cardName: (json['CARD_NAME'] ?? '').toString(),
      summary: (json['SUMMERY'] ?? json['SUMMARY'] ?? '').toString().trim(),
      index: (json['INDEX'] as num?)?.toInt() ?? 0,
      status: (json['STATUS'] ?? '').toString(),
      formats: rawFormats.whereType<Map<String, dynamic>>().map(_parseFormat).toList(),
    );
  }

  static OspFormatBlockModel _parseFormat(Map<String, dynamic> json) {
    final rawType = (json['TYPE'] ?? '').toString().toUpperCase();
    final rawData = json['DATA'] as List<dynamic>? ?? const [];

    final entries = rawData.whereType<Map<String, dynamic>>().map((item) {
      final fields = <String, String>{};
      for (final entry in item.entries) {
        if (entry.key == 'reference' || entry.key == 'excerpt') continue;
        fields[entry.key] = (entry.value ?? '').toString();
      }

      return OspEntryModel(
        fields: fields,
        source: OspSourceModel(
          reference: (item['reference'] ?? '').toString().trim(),
          excerpt: (item['excerpt'] ?? '').toString().trim(),
        ),
      );
    }).toList();

    return OspFormatBlockModel(type: _parseType(rawType), entries: entries);
  }

  static OspFormatType _parseType(String rawType) {
    switch (rawType) {
      case 'TBL':
        return OspFormatType.tbl;
      case 'TXT':
        return OspFormatType.txt;
      case 'LBL':
        return OspFormatType.lbl;
      case 'LST':
        return OspFormatType.lst;
      default:
        return OspFormatType.unknown;
    }
  }
}
