import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { zh, en }

extension AppLanguageX on AppLanguage {
  String get tag => this == AppLanguage.zh ? '中文' : 'EN';

  String get nextTag => this == AppLanguage.zh ? 'EN' : '中文';
}

enum TicketType { other, concert, train, flight, movie, scenic }

enum TicketMaterial { original, matte, holographic, prism }

extension TicketMaterialX on TicketMaterial {
  String get storageKey => name;

  String label(AppLanguage language) {
    switch (this) {
      case TicketMaterial.original:
        return language == AppLanguage.zh ? '原票' : 'Original';
      case TicketMaterial.matte:
        return language == AppLanguage.zh ? '雾膜' : 'Matte';
      case TicketMaterial.holographic:
        return language == AppLanguage.zh ? '镭射' : 'Holographic';
      case TicketMaterial.prism:
        return language == AppLanguage.zh ? '炫彩' : 'Prism';
    }
  }

  IconData get icon {
    switch (this) {
      case TicketMaterial.original:
        return Icons.auto_awesome_mosaic_outlined;
      case TicketMaterial.matte:
        return Icons.layers_outlined;
      case TicketMaterial.holographic:
        return Icons.blur_on_rounded;
      case TicketMaterial.prism:
        return Icons.auto_awesome_rounded;
    }
  }
}

extension TicketTypeX on TicketType {
  String get storageKey => name;

  String label(AppLanguage language) {
    switch (this) {
      case TicketType.other:
        return language == AppLanguage.zh ? '未分类' : 'Unsorted';
      case TicketType.concert:
        return language == AppLanguage.zh ? '演唱会票' : 'Concert';
      case TicketType.train:
        return language == AppLanguage.zh ? '火车票' : 'Train';
      case TicketType.flight:
        return language == AppLanguage.zh ? '飞机票' : 'Flight';
      case TicketType.movie:
        return language == AppLanguage.zh ? '电影票' : 'Movie';
      case TicketType.scenic:
        return language == AppLanguage.zh ? '景区票' : 'Scenic';
    }
  }

  String get shortLabel {
    switch (this) {
      case TicketType.other:
        return 'OPEN';
      case TicketType.concert:
        return 'LIVE';
      case TicketType.train:
        return 'TRAIN';
      case TicketType.flight:
        return 'FLIGHT';
      case TicketType.movie:
        return 'MOVIE';
      case TicketType.scenic:
        return 'SCENIC';
    }
  }

  IconData get icon {
    switch (this) {
      case TicketType.other:
        return Icons.confirmation_number_outlined;
      case TicketType.concert:
        return Icons.graphic_eq_rounded;
      case TicketType.train:
        return Icons.train_rounded;
      case TicketType.flight:
        return Icons.flight_takeoff_rounded;
      case TicketType.movie:
        return Icons.movie_creation_outlined;
      case TicketType.scenic:
        return Icons.landscape_outlined;
    }
  }

  List<Color> get colors {
    switch (this) {
      case TicketType.other:
        return const <Color>[
          Color(0xFF475569),
          Color(0xFF64748B),
          Color(0xFF94A3B8),
        ];
      case TicketType.concert:
        return const <Color>[
          Color(0xFF7C3AED),
          Color(0xFFEC4899),
          Color(0xFF22D3EE),
        ];
      case TicketType.train:
        return const <Color>[
          Color(0xFF0F766E),
          Color(0xFF22C55E),
          Color(0xFF38BDF8),
        ];
      case TicketType.flight:
        return const <Color>[
          Color(0xFF2563EB),
          Color(0xFF06B6D4),
          Color(0xFFC084FC),
        ];
      case TicketType.movie:
        return const <Color>[
          Color(0xFFB91C1C),
          Color(0xFFF59E0B),
          Color(0xFF111827),
        ];
      case TicketType.scenic:
        return const <Color>[
          Color(0xFF166534),
          Color(0xFF65A30D),
          Color(0xFFF59E0B),
        ];
    }
  }

  String titleHint(AppLanguage language) {
    switch (this) {
      case TicketType.other:
        return language == AppLanguage.zh
            ? '例如：阿那亚戏剧节'
            : 'Example: Theatre Festival';
      case TicketType.concert:
        return language == AppLanguage.zh
            ? '例如：陈楚生 荒芜之境巡演'
            : 'Example: Concert Night';
      case TicketType.train:
        return language == AppLanguage.zh
            ? '例如：北京南 -> 济南西'
            : 'Example: Beijing to Jinan';
      case TicketType.flight:
        return language == AppLanguage.zh
            ? '例如：上海 -> 成都航程'
            : 'Example: Shanghai to Chengdu';
      case TicketType.movie:
        return language == AppLanguage.zh
            ? '例如：首映之夜'
            : 'Example: Premiere Night';
      case TicketType.scenic:
        return language == AppLanguage.zh
            ? '例如：黄山日出票'
            : 'Example: Sunset Mountain Pass';
    }
  }

  String venueLabel(AppLanguage language) {
    switch (this) {
      case TicketType.other:
        return language == AppLanguage.zh ? '地点 / 场馆' : 'Place / Venue';
      case TicketType.concert:
        return language == AppLanguage.zh ? '场馆' : 'Venue';
      case TicketType.train:
        return language == AppLanguage.zh ? '车站' : 'Station';
      case TicketType.flight:
        return language == AppLanguage.zh ? '机场' : 'Airport';
      case TicketType.movie:
        return language == AppLanguage.zh ? '影院' : 'Cinema';
      case TicketType.scenic:
        return language == AppLanguage.zh ? '景区' : 'Spot';
    }
  }

  String venueHint(AppLanguage language) {
    switch (this) {
      case TicketType.other:
        return language == AppLanguage.zh
            ? '例如：上海大剧院'
            : 'Example: Grand Theatre';
      case TicketType.concert:
        return language == AppLanguage.zh
            ? '例如：济南奥体中心'
            : 'Example: Olympic Center';
      case TicketType.train:
        return language == AppLanguage.zh
            ? '例如：北京南站'
            : 'Example: Beijing South';
      case TicketType.flight:
        return language == AppLanguage.zh
            ? '例如：浦东国际机场'
            : 'Example: Pudong Airport';
      case TicketType.movie:
        return language == AppLanguage.zh
            ? '例如：万达影城 IMAX 厅'
            : 'Example: Wanda IMAX';
      case TicketType.scenic:
        return language == AppLanguage.zh
            ? '例如：黄山风景区'
            : 'Example: Yellow Mountain';
    }
  }

  String extraLabel(AppLanguage language) {
    switch (this) {
      case TicketType.other:
        return language == AppLanguage.zh ? '备注信息' : 'Extra Info';
      case TicketType.concert:
        return language == AppLanguage.zh ? '艺人 / 场次' : 'Artist / Session';
      case TicketType.train:
        return language == AppLanguage.zh ? '车次' : 'Train No.';
      case TicketType.flight:
        return language == AppLanguage.zh ? '航班号' : 'Flight No.';
      case TicketType.movie:
        return language == AppLanguage.zh ? '影片 / 影厅' : 'Film / Hall';
      case TicketType.scenic:
        return language == AppLanguage.zh ? '票种 / 分区' : 'Pass Type';
    }
  }

  String extraHint(AppLanguage language) {
    switch (this) {
      case TicketType.other:
        return language == AppLanguage.zh
            ? '例如：RPG 游戏 / 夜场'
            : 'Example: RPG Session / Night';
      case TicketType.concert:
        return language == AppLanguage.zh
            ? '例如：陈楚生 / 济南场'
            : 'Example: Artist / Jinan Night';
      case TicketType.train:
        return language == AppLanguage.zh ? '例如：G123' : 'Example: G123';
      case TicketType.flight:
        return language == AppLanguage.zh ? '例如：MU2457' : 'Example: MU2457';
      case TicketType.movie:
        return language == AppLanguage.zh
            ? '例如：沙丘2 / 7号厅'
            : 'Example: Dune 2 / Hall 7';
      case TicketType.scenic:
        return language == AppLanguage.zh
            ? '例如：成人票 / 索道联票'
            : 'Example: Adult / Ropeway Pass';
    }
  }

  String routeFromLabel(AppLanguage language) {
    if (this == TicketType.train) {
      return language == AppLanguage.zh ? '出发站' : 'From Station';
    }
    return language == AppLanguage.zh ? '出发地' : 'From';
  }

  String routeToLabel(AppLanguage language) {
    if (this == TicketType.train) {
      return language == AppLanguage.zh ? '到达站' : 'To Station';
    }
    return language == AppLanguage.zh ? '目的地' : 'To';
  }

  bool get supportsRoute =>
      this == TicketType.train || this == TicketType.flight;
}

TicketType ticketTypeFromKey(String? key) {
  return TicketType.values.firstWhere(
    (TicketType item) => item.storageKey == key,
    orElse: () => TicketType.other,
  );
}

TicketMaterial ticketMaterialFromKey(String? key) {
  return TicketMaterial.values.firstWhere(
    (TicketMaterial item) => item.storageKey == key,
    orElse: () => TicketMaterial.original,
  );
}

class TicketMemory {
  const TicketMemory({
    required this.id,
    required this.type,
    required this.material,
    required this.title,
    required this.venue,
    required this.date,
    required this.note,
    required this.imageBase64,
    required this.createdAt,
    this.extraInfo = '',
    this.routeFrom = '',
    this.routeTo = '',
    this.seatInfo = '',
    this.serialNumber = '',
    this.departureTime = '',
    this.coachNumber = '',
    this.seatNumber = '',
    this.valueAmount = '',
    this.valueCurrency = 'CNY',
    this.memoryFragmentBase64 = '',
  });

  final String id;
  final TicketType type;
  final TicketMaterial material;
  final String title;
  final String venue;
  final String date;
  final String note;
  final String imageBase64;
  final String createdAt;
  final String extraInfo;
  final String routeFrom;
  final String routeTo;
  final String seatInfo;
  final String serialNumber;
  final String departureTime;
  final String coachNumber;
  final String seatNumber;
  final String valueAmount;
  final String valueCurrency;
  final String memoryFragmentBase64;

  bool get hasValue => valueAmount.trim().isNotEmpty;
  bool get hasMemoryFragment => memoryFragmentBase64.trim().isNotEmpty;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type.storageKey,
      'material': material.storageKey,
      'title': title,
      'venue': venue,
      'date': date,
      'note': note,
      'imageBase64': imageBase64,
      'createdAt': createdAt,
      'extraInfo': extraInfo,
      'routeFrom': routeFrom,
      'routeTo': routeTo,
      'seatInfo': seatInfo,
      'serialNumber': serialNumber,
      'departureTime': departureTime,
      'coachNumber': coachNumber,
      'seatNumber': seatNumber,
      'valueAmount': valueAmount,
      'valueCurrency': valueCurrency,
      'memoryFragmentBase64': memoryFragmentBase64,
    };
  }

  factory TicketMemory.fromJson(Map<String, dynamic> json) {
    return TicketMemory(
      id: json['id'] as String? ?? '',
      type: ticketTypeFromKey(json['type'] as String?),
      material: ticketMaterialFromKey(json['material'] as String?),
      title: json['title'] as String? ?? '',
      venue: json['venue'] as String? ?? '',
      date: json['date'] as String? ?? '',
      note: json['note'] as String? ?? '',
      imageBase64: json['imageBase64'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
      extraInfo: json['extraInfo'] as String? ?? '',
      routeFrom: json['routeFrom'] as String? ?? '',
      routeTo: json['routeTo'] as String? ?? '',
      seatInfo: json['seatInfo'] as String? ?? '',
      serialNumber: json['serialNumber'] as String? ?? '',
      departureTime:
          json['departureTime'] as String? ??
          _extractDepartureTime(json['extraInfo'] as String? ?? ''),
      coachNumber:
          json['coachNumber'] as String? ??
          _extractCoachNumber(json['seatInfo'] as String? ?? ''),
      seatNumber:
          json['seatNumber'] as String? ??
          _extractSeatNumber(json['seatInfo'] as String? ?? ''),
      valueAmount: json['valueAmount'] as String? ?? '',
      valueCurrency: json['valueCurrency'] as String? ?? 'CNY',
      memoryFragmentBase64: json['memoryFragmentBase64'] as String? ?? '',
    );
  }
}

String _extractDepartureTime(String extraInfo) {
  final RegExpMatch? match = RegExp(r'(\d{1,2}:\d{2})').firstMatch(extraInfo);
  return match?.group(1) ?? '';
}

String _extractCoachNumber(String seatInfo) {
  final RegExpMatch? match = RegExp(
    r'(\d{1,2})\s*(?:车|车厢)',
  ).firstMatch(seatInfo);
  return match?.group(1) ?? '';
}

String _extractSeatNumber(String seatInfo) {
  final RegExpMatch? match = RegExp(
    r'(?:\d{1,2}\s*(?:车|车厢)\s*)?([A-Za-z]?\d+[A-Za-z]?号?|[A-Za-z]?\d+[A-Za-z]?)',
  ).firstMatch(seatInfo);
  return match?.group(1) ?? '';
}

class TicketMemoryStore {
  static const String storageKey = 'ticket_memories';

  static Future<List<TicketMemory>> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> rawItems = prefs.getStringList(storageKey) ?? <String>[];
    final List<TicketMemory> memories = <TicketMemory>[];
    bool hasInvalidItems = false;

    for (final String item in rawItems) {
      try {
        final Object? decoded = jsonDecode(item);
        if (decoded is Map<String, dynamic>) {
          memories.add(TicketMemory.fromJson(decoded));
        } else {
          hasInvalidItems = true;
        }
      } catch (_) {
        hasInvalidItems = true;
      }
    }

    memories.sort(
      (TicketMemory a, TicketMemory b) => b.createdAt.compareTo(a.createdAt),
    );

    if (hasInvalidItems) {
      await save(memories);
    }

    return memories;
  }

  static Future<void> save(List<TicketMemory> memories) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> rawItems =
        memories.map((TicketMemory item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList(storageKey, rawItems);
  }
}
