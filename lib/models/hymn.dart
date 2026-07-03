import 'dart:convert';

class HymnSection {
  final String type;
  final int? number;
  final List<String> lines;

  HymnSection({required this.type, this.number, required this.lines});

  factory HymnSection.fromMap(Map<String, dynamic> map) {
    return HymnSection(
      type: map['type'] as String,
      number: map['number'] as int?,
      lines: List<String>.from(map['lines'] ?? []),
    );
  }

  Map<String, dynamic> toMap() => {
    'type': type,
    'number': number,
    'lines': lines,
  };
}

class Hymn {
  final int number;
  final String title;
  final String? midiFile;
  final List<HymnSection> sections;
  final bool favorite;

  Hymn({
    required this.number,
    required this.title,
    required this.midiFile,
    required this.sections,
    this.favorite = false,
  });

  factory Hymn.fromJson(Map<String, dynamic> map, [int hymnNumber = 0]) {
    return Hymn(
      number: hymnNumber,
      title: map['title'] as String,
      midiFile: map['midi_file'] as String?,
      sections: (map['sections'] as List<dynamic>)
          .map(
            (section) => HymnSection.fromMap(section as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  factory Hymn.fromMap(Map<String, dynamic> map) {
    return Hymn(
      number: map['number'] as int,
      title: map['title'] as String,
      midiFile: map['midi_file'] as String?,
      sections: (jsonDecode(map['sections'] as String) as List<dynamic>)
          .map((item) => HymnSection.fromMap(item as Map<String, dynamic>))
          .toList(),
      favorite: (map['favorite'] as int) == 1,
    );
  }

  Map<String, dynamic> toMap() => {
    'number': number,
    'title': title,
    'midi_file': midiFile,
    'sections': jsonEncode(sections.map((s) => s.toMap()).toList()),
    'favorite': favorite ? 1 : 0,
  };
}
