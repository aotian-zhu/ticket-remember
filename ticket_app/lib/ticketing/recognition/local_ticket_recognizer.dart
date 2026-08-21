import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:ticket_app/ticketing/ticket_domain.dart';

enum TicketRecognitionStatus { recognized, unsupported, failed, empty }

class RecognizedTicketDraft {
  const RecognizedTicketDraft({
    required this.status,
    required this.type,
    this.title = '',
    this.venue = '',
    this.date = '',
    this.extraInfo = '',
    this.routeFrom = '',
    this.routeTo = '',
    this.seatInfo = '',
    this.serialNumber = '',
    this.rawText = '',
    this.message = '',
  });

  final TicketRecognitionStatus status;
  final TicketType type;
  final String title;
  final String venue;
  final String date;
  final String extraInfo;
  final String routeFrom;
  final String routeTo;
  final String seatInfo;
  final String serialNumber;
  final String rawText;
  final String message;

  bool get hasUsefulData =>
      title.isNotEmpty ||
      venue.isNotEmpty ||
      date.isNotEmpty ||
      extraInfo.isNotEmpty ||
      routeFrom.isNotEmpty ||
      routeTo.isNotEmpty ||
      seatInfo.isNotEmpty ||
      serialNumber.isNotEmpty;
}

class LocalTicketRecognizer {
  const LocalTicketRecognizer();

  Future<RecognizedTicketDraft> recognizeFromImage({
    required Uint8List bytes,
    required String? imagePath,
  }) async {
    if (kIsWeb) {
      return const RecognizedTicketDraft(
        status: TicketRecognitionStatus.unsupported,
        type: TicketType.other,
        message: 'web_unsupported',
      );
    }

    if (imagePath == null || imagePath.trim().isEmpty) {
      return const RecognizedTicketDraft(
        status: TicketRecognitionStatus.failed,
        type: TicketType.other,
        message: 'missing_image_path',
      );
    }

    final TextRecognizer recognizer = TextRecognizer(
      script: TextRecognitionScript.chinese,
    );

    try {
      final RecognizedText text = await recognizer.processImage(
        InputImage.fromFilePath(imagePath),
      );

      final String rawText = _normalizeRawText(text.text);
      if (rawText.trim().isEmpty) {
        return const RecognizedTicketDraft(
          status: TicketRecognitionStatus.empty,
          type: TicketType.other,
          message: 'empty_text',
        );
      }

      final _TicketRuleParser parser = _TicketRuleParser(rawText);
      return parser.parse();
    } catch (_) {
      return const RecognizedTicketDraft(
        status: TicketRecognitionStatus.failed,
        type: TicketType.other,
        message: 'recognition_failed',
      );
    } finally {
      await recognizer.close();
    }
  }
}

class _TicketRuleParser {
  _TicketRuleParser(this.rawText)
      : lines = rawText
            .split('\n')
            .map((String line) => line.trim())
            .where((String line) => line.isNotEmpty)
            .toList();

  final String rawText;
  final List<String> lines;

  RecognizedTicketDraft parse() {
    final TicketType type = _guessType();
    final ({String from, String to}) route = _extractRoute();
    final String date = _extractDate();
    final String serialNumber = _extractSerialNumber();
    final String seatInfo = _extractSeatInfo(type);
    final String extraInfo = _extractExtraInfo(type);
    final String venue = _extractVenue(type);
    final String title = _extractTitle(
      type: type,
      venue: venue,
      from: route.from,
      to: route.to,
      extraInfo: extraInfo,
    );

    return RecognizedTicketDraft(
      status: TicketRecognitionStatus.recognized,
      type: type,
      title: title,
      venue: venue,
      date: date,
      extraInfo: extraInfo,
      routeFrom: route.from,
      routeTo: route.to,
      seatInfo: seatInfo,
      serialNumber: serialNumber,
      rawText: rawText,
      message: 'recognized',
    );
  }

  TicketType _guessType() {
    final String lower = rawText.toLowerCase();
    if (RegExp(r'(车次|检票口|二等座|一等座|\b[gdczk]\d{1,4}\b)').hasMatch(lower)) {
      return TicketType.train;
    }
    if (RegExp(r'(boarding pass|flight|gate|登机|航班|舱位|值机)').hasMatch(lower)) {
      return TicketType.flight;
    }
    if (RegExp(r'(电影|影院|影城|cinema|screen|movie|场次)').hasMatch(lower)) {
      return TicketType.movie;
    }
    if (RegExp(r'(演唱会|concert|live|tour|巡演|内场|看台)').hasMatch(lower)) {
      return TicketType.concert;
    }
    if (RegExp(r'(景区|admission|attraction|入园|博物馆|乐园|门票)').hasMatch(lower)) {
      return TicketType.scenic;
    }
    return TicketType.other;
  }

  ({String from, String to}) _extractRoute() {
    final RegExp labeledRoutePattern = RegExp(
      r'([A-Za-z\u4e00-\u9fa5]{2,20})\s*(?:->|→|到|至|-)\s*([A-Za-z\u4e00-\u9fa5]{2,20})',
    );
    final Match? labeledMatch = labeledRoutePattern.firstMatch(rawText);
    if (labeledMatch != null) {
      return (
        from: labeledMatch.group(1)?.trim() ?? '',
        to: labeledMatch.group(2)?.trim() ?? '',
      );
    }

    final String from = _extractAfterLabel(
      <String>['出发地', '出发站', 'from', 'origin'],
    );
    final String to = _extractAfterLabel(
      <String>['目的地', '到达站', 'to', 'destination'],
    );
    return (from: from, to: to);
  }

  String _extractDate() {
    final List<RegExp> patterns = <RegExp>[
      RegExp(r'20\d{2}[-/.年]\d{1,2}[-/.月]\d{1,2}日?'),
      RegExp(r'\d{1,2}[-/.月]\d{1,2}(?:日)?\s+\d{1,2}:\d{2}'),
      RegExp(r'20\d{2}/\d{1,2}/\d{1,2}'),
      RegExp(r'20\d{2}-\d{1,2}-\d{1,2}'),
    ];

    for (final RegExp pattern in patterns) {
      final Match? match = pattern.firstMatch(rawText);
      if (match != null) {
        return _normalizeDate(match.group(0) ?? '');
      }
    }
    return '';
  }

  String _extractSerialNumber() {
    final String labeled = _extractAfterLabel(
      <String>['票号', '票据号', '订单号', 'no', 'serial', '编号'],
    );
    if (labeled.isNotEmpty) return labeled;

    final Match? match = RegExp(r'\b[A-Z0-9]{6,18}\b').firstMatch(rawText);
    return match?.group(0) ?? '';
  }

  String _extractSeatInfo(TicketType type) {
    final String labeled = _extractAfterLabel(
      <String>['座位', '席位', 'seat', '车厢', 'gate', '检票口'],
    );
    if (labeled.isNotEmpty) return labeled;

    if (type == TicketType.train) {
      final Match? match =
          RegExp(r'\d+车\s*\d+[A-F]?\s*号?').firstMatch(rawText);
      return match?.group(0) ?? '';
    }

    if (type == TicketType.flight) {
      final Match? match = RegExp(r'\b\d{1,2}[A-F]\b').firstMatch(rawText);
      return match?.group(0) ?? '';
    }

    return '';
  }

  String _extractExtraInfo(TicketType type) {
    switch (type) {
      case TicketType.train:
        return _extractAfterLabel(<String>['车次', 'train']);
      case TicketType.flight:
        return _extractAfterLabel(<String>['航班', 'flight']);
      case TicketType.movie:
        return _extractAfterLabel(<String>['影片', 'hall', '影厅', '场次']);
      case TicketType.concert:
        return _extractAfterLabel(<String>['艺人', 'artist', '场次', 'tour']);
      case TicketType.scenic:
        return _extractAfterLabel(<String>['票种', 'pass', '分区']);
      case TicketType.other:
        return _extractAfterLabel(<String>['备注', '主题', '项目']);
    }
  }

  String _extractVenue(TicketType type) {
    final List<String> labels = switch (type) {
      TicketType.train => <String>['车站', 'station'],
      TicketType.flight => <String>['机场', 'terminal', 'airport'],
      TicketType.movie => <String>['影院', '影城', 'cinema'],
      TicketType.concert => <String>['场馆', 'venue', 'stadium'],
      TicketType.scenic => <String>['景区', '园区', 'museum', 'park'],
      TicketType.other => <String>['地点', '场馆', 'venue', 'place'],
    };

    final String labeled = _extractAfterLabel(labels);
    if (labeled.isNotEmpty) return labeled;

    final Iterable<String> candidates = lines.where(
      (String line) => line.length >= 4 && !_looksLikePureCode(line),
    );

    for (final String line in candidates) {
      if (_looksLikeTitle(line)) continue;
      if (_looksLikeDateLine(line)) continue;
      return line;
    }
    return '';
  }

  String _extractTitle({
    required TicketType type,
    required String venue,
    required String from,
    required String to,
    required String extraInfo,
  }) {
    for (final String line in lines) {
      if (line.length < 3 || _looksLikePureCode(line) || _looksLikeDateLine(line)) {
        continue;
      }
      if (_looksLikeLabeledField(line)) continue;
      if (line == venue || line == extraInfo) continue;
      return line;
    }

    if (type.supportsRoute && from.isNotEmpty && to.isNotEmpty) {
      return '$from -> $to';
    }

    if (venue.isNotEmpty) return venue;
    return type.label(AppLanguage.zh);
  }

  String _extractAfterLabel(List<String> labels) {
    for (final String label in labels) {
      final RegExp pattern = RegExp(
        '(?:^|\\n)\\s*$label\\s*[:：]?\\s*([^\\n]+)',
        caseSensitive: false,
      );
      final Match? match = pattern.firstMatch(rawText);
      final String value = match?.group(1)?.trim() ?? '';
      if (value.isNotEmpty) return value;
    }
    return '';
  }

  bool _looksLikePureCode(String line) {
    return RegExp(r'^[A-Z0-9\\-_/ ]+$').hasMatch(line) && line.length <= 20;
  }

  bool _looksLikeDateLine(String line) {
    return RegExp(r'(20\d{2}[-/.年]|\d{1,2}:\d{2})').hasMatch(line);
  }

  bool _looksLikeTitle(String line) {
    return RegExp(r'(演唱会|concert|live|tour|电影|movie|景区|museum)').hasMatch(
      line.toLowerCase(),
    );
  }

  bool _looksLikeLabeledField(String line) {
    return RegExp(r'[:：]').hasMatch(line);
  }
}

String _normalizeRawText(String value) {
  return value
      .replaceAll('：', ':')
      .replaceAll('（', '(')
      .replaceAll('）', ')')
      .replaceAll(RegExp(r'[ \t]+'), ' ')
      .trim();
}

String _normalizeDate(String raw) {
  return raw
      .replaceAll('年', '-')
      .replaceAll('月', '-')
      .replaceAll('日', '')
      .replaceAll('/', '-')
      .replaceAll('.', '-');
}
