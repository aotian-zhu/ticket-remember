import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const YesterdayTicketApp());
}

enum AppLanguage { zh, en }

extension AppLanguageX on AppLanguage {
  String get tag => this == AppLanguage.zh ? '中文' : 'EN';

  String get nextTag => this == AppLanguage.zh ? 'EN' : '中文';
}

enum TicketType { concert, train, flight, movie, scenic }

extension TicketTypeX on TicketType {
  String get storageKey => name;

  String label(AppLanguage language) {
    switch (this) {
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
      case TicketType.concert:
        return language == AppLanguage.zh ? '例如：陈楚生 荒芜之境巡演' : 'Example: Concert Night';
      case TicketType.train:
        return language == AppLanguage.zh ? '例如：北京南 -> 济南西' : 'Example: Beijing to Jinan';
      case TicketType.flight:
        return language == AppLanguage.zh ? '例如：上海 -> 成都航程' : 'Example: Shanghai to Chengdu';
      case TicketType.movie:
        return language == AppLanguage.zh ? '例如：首映之夜' : 'Example: Premiere Night';
      case TicketType.scenic:
        return language == AppLanguage.zh ? '例如：黄山日出票' : 'Example: Sunset Mountain Pass';
    }
  }

  String venueLabel(AppLanguage language) {
    switch (this) {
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
      case TicketType.concert:
        return language == AppLanguage.zh ? '例如：济南奥体中心' : 'Example: Olympic Center';
      case TicketType.train:
        return language == AppLanguage.zh ? '例如：北京南站' : 'Example: Beijing South';
      case TicketType.flight:
        return language == AppLanguage.zh ? '例如：浦东国际机场' : 'Example: Pudong Airport';
      case TicketType.movie:
        return language == AppLanguage.zh ? '例如：万达影城 IMAX 厅' : 'Example: Wanda IMAX';
      case TicketType.scenic:
        return language == AppLanguage.zh ? '例如：黄山风景区' : 'Example: Yellow Mountain';
    }
  }

  String extraLabel(AppLanguage language) {
    switch (this) {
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
      case TicketType.concert:
        return language == AppLanguage.zh ? '例如：陈楚生 / 济南场' : 'Example: Artist / Jinan Night';
      case TicketType.train:
        return language == AppLanguage.zh ? '例如：G123' : 'Example: G123';
      case TicketType.flight:
        return language == AppLanguage.zh ? '例如：MU2457' : 'Example: MU2457';
      case TicketType.movie:
        return language == AppLanguage.zh ? '例如：沙丘2 / 7号厅' : 'Example: Dune 2 / Hall 7';
      case TicketType.scenic:
        return language == AppLanguage.zh ? '例如：成人票 / 索道联票' : 'Example: Adult / Ropeway Pass';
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

  bool get supportsRoute => this == TicketType.train || this == TicketType.flight;
}

TicketType ticketTypeFromKey(String? key) {
  return TicketType.values.firstWhere(
    (TicketType item) => item.storageKey == key,
    orElse: () => TicketType.concert,
  );
}

class TicketMemory {
  const TicketMemory({
    required this.id,
    required this.type,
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
    this.valueAmount = '',
    this.valueCurrency = 'CNY',
  });

  final String id;
  final TicketType type;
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
  final String valueAmount;
  final String valueCurrency;

  bool get hasValue => valueAmount.trim().isNotEmpty;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'type': type.storageKey,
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
      'valueAmount': valueAmount,
      'valueCurrency': valueCurrency,
    };
  }

  factory TicketMemory.fromJson(Map<String, dynamic> json) {
    return TicketMemory(
      id: json['id'] as String? ?? '',
      type: ticketTypeFromKey(json['type'] as String?),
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
      valueAmount: json['valueAmount'] as String? ?? '',
      valueCurrency: json['valueCurrency'] as String? ?? 'CNY',
    );
  }
}

class TicketMemoryStore {
  static const String _storageKey = 'ticket_memories';

  static Future<List<TicketMemory>> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> rawItems = prefs.getStringList(_storageKey) ?? <String>[];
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
    final List<String> rawItems = memories
        .map((TicketMemory item) => jsonEncode(item.toJson()))
        .toList();
    await prefs.setStringList(_storageKey, rawItems);
  }
}

class AppText {
  static String appTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '昨日门票' : 'Yesterday Ticket';

  static String addTicket(AppLanguage language) =>
      language == AppLanguage.zh ? '录入票据' : 'Add Ticket';

  static String headerBadge(AppLanguage language) =>
      language == AppLanguage.zh ? '多票种电子票系统' : 'MULTI TICKET MEMORY SYSTEM';

  static String homeTitle(AppLanguage language) => language == AppLanguage.zh
      ? '把每一张纸票\n变成可收藏的电子记忆'
      : 'Turn every paper ticket\ninto a digital collectible memory';

  static String homeSubtitle(AppLanguage language) => language == AppLanguage.zh
      ? '这一版开始摆脱普通存图工具。不同票据会生成不同风格的电子票卡，并支持可选价值记录，为后续登录、同步与 OCR 做准备。'
      : 'This build starts moving away from plain storage. Each ticket now gets a type-based electronic card, plus optional value tracking for future sync and OCR.';

  static String allFilter(AppLanguage language) =>
      language == AppLanguage.zh ? '全部' : 'All';

  static String vaultTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '电子票据藏馆' : 'Electronic Ticket Vault';

  static String vaultSubtitle(AppLanguage language) => language == AppLanguage.zh
      ? '多票种皮肤与可选价值记录已经接入。'
      : 'Type-based skins and optional value recording are ready.';

  static String totalTickets(AppLanguage language) =>
      language == AppLanguage.zh ? '总票据数' : 'Total tickets';

  static String withValue(AppLanguage language) =>
      language == AppLanguage.zh ? '含估值票据' : 'With value';

  static String emptyTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '还没有第一张电子票藏品' : 'No collectible ticket yet';

  static String emptySubtitle(AppLanguage language) => language == AppLanguage.zh
      ? '点击右下角“录入票据”，把纸票转成按类型展示的数字票卡。'
      : 'Tap Add Ticket and turn a paper ticket into a type-based digital memory card.';

  static String estimatedValue(AppLanguage language) =>
      language == AppLanguage.zh ? '票据价值' : 'Estimated value';

  static String detailTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '票据详情' : 'Ticket Detail';

  static String detailType(AppLanguage language) =>
      language == AppLanguage.zh ? '票据类型' : 'Ticket Type';

  static String detailDate(AppLanguage language) =>
      language == AppLanguage.zh ? '日期' : 'Date';

  static String detailRoute(AppLanguage language) =>
      language == AppLanguage.zh ? '行程信息' : 'Route';

  static String detailSeat(AppLanguage language) =>
      language == AppLanguage.zh ? '座位 / 席位' : 'Seat / Position';

  static String detailSerial(AppLanguage language) =>
      language == AppLanguage.zh ? '票据编号' : 'Serial Number';

  static String detailNote(AppLanguage language) =>
      language == AppLanguage.zh ? '记忆备注' : 'Memory Note';

  static String detailNoNote(AppLanguage language) =>
      language == AppLanguage.zh ? '还没有写下备注。' : 'No note yet.';

  static String detailArchivedAt(AppLanguage language) =>
      language == AppLanguage.zh ? '归档时间' : 'Archived At';

  static String sheetTitle(AppLanguage language) => language == AppLanguage.zh
      ? '创建多票种电子票'
      : 'Create Multi-Ticket Electronic Card';

  static String sheetSubtitle(AppLanguage language) => language == AppLanguage.zh
      ? '这一版重点支持多票种录入和可选价值记录。登录、同步和 OCR 会在下一阶段接入。'
      : 'This build focuses on multiple ticket types and optional value tracking. Auth, sync and OCR will connect in the next stage.';

  static String pickImageTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '选择票据图片' : 'Pick ticket image';

  static String pickImageHint(AppLanguage language) => language == AppLanguage.zh
      ? '上传一张原始票据照片，系统会生成对应的电子票卡。'
      : 'Upload one raw ticket photo to generate a digital card.';

  static String titleLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '标题' : 'Title';

  static String dateLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '日期' : 'Date';

  static String pickDate(AppLanguage language) =>
      language == AppLanguage.zh ? '选择日期' : 'Pick date';

  static String seatLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '座位 / 席位' : 'Seat / Position';

  static String seatHint(AppLanguage language) =>
      language == AppLanguage.zh ? '例如：A区12排08座' : 'Example: A12-08';

  static String serialLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '编号' : 'Serial Number';

  static String serialHint(AppLanguage language) =>
      language == AppLanguage.zh ? '例如：NO.123456' : 'Example: NO.123456';

  static String valueOptionalHint(AppLanguage language) => language == AppLanguage.zh
      ? '票据价值是可选项，后续可以再补。'
      : 'Value is optional. You can add it later.';

  static String valueLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '票据价值' : 'Estimated Value';

  static String valueHint(AppLanguage language) =>
      language == AppLanguage.zh ? '例如：1380' : 'Example: 1380';

  static String currencyLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '币种' : 'Currency';

  static String noteLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '记忆备注' : 'Memory Note';

  static String noteHint(AppLanguage language) => language == AppLanguage.zh
      ? '写下当时的人、情绪、行程和故事'
      : 'Write the moment, person, trip or feeling here.';

  static String saving(AppLanguage language) =>
      language == AppLanguage.zh ? '保存中...' : 'Saving...';

  static String generateTicket(AppLanguage language) =>
      language == AppLanguage.zh ? '生成电子票' : 'Generate E-Ticket';

  static String pickImageError(AppLanguage language) => language == AppLanguage.zh
      ? '请先选择一张票据图片。'
      : 'Please pick one ticket image first.';

  static String fillTitleError(AppLanguage language) =>
      language == AppLanguage.zh ? '请填写标题。' : 'Please fill the title.';

  static String fillFieldError(AppLanguage language, String label) =>
      language == AppLanguage.zh ? '请填写$label。' : 'Please fill $label.';

  static String pickDateError(AppLanguage language) =>
      language == AppLanguage.zh ? '请选择日期。' : 'Please pick one date.';
}

class YesterdayTicketApp extends StatefulWidget {
  const YesterdayTicketApp({super.key});

  @override
  State<YesterdayTicketApp> createState() => _YesterdayTicketAppState();
}

class _YesterdayTicketAppState extends State<YesterdayTicketApp> {
  AppLanguage _language = AppLanguage.en;

  void _toggleLanguage() {
    setState(() {
      _language = _language == AppLanguage.en ? AppLanguage.zh : AppLanguage.en;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppText.appTitle(_language),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF09111F),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B5CF6),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: TicketMemoryHomePage(
        language: _language,
        onToggleLanguage: _toggleLanguage,
      ),
    );
  }
}

class TicketMemoryHomePage extends StatefulWidget {
  const TicketMemoryHomePage({
    super.key,
    required this.language,
    required this.onToggleLanguage,
  });

  final AppLanguage language;
  final VoidCallback onToggleLanguage;

  @override
  State<TicketMemoryHomePage> createState() => _TicketMemoryHomePageState();
}

class _TicketMemoryHomePageState extends State<TicketMemoryHomePage> {
  List<TicketMemory> _memories = <TicketMemory>[];
  bool _isLoading = true;
  TicketType? _activeFilter;
  String? _loadError;

  List<TicketMemory> get _filteredMemories {
    if (_activeFilter == null) return _memories;
    return _memories
        .where((TicketMemory item) => item.type == _activeFilter)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    try {
      final List<TicketMemory> memories = await TicketMemoryStore.load();
      if (!mounted) return;
      setState(() {
        _memories = memories;
        _isLoading = false;
        _loadError = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _memories = <TicketMemory>[];
        _isLoading = false;
        _loadError = widget.language == AppLanguage.zh
            ? '本地票据缓存加载失败，已切换为空状态。'
            : 'Local ticket cache failed to load. Showing empty state instead.';
      });
    }
  }

  Future<void> _openCreateSheet() async {
    final TicketMemory? created = await showModalBottomSheet<TicketMemory>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) =>
          _CreateTicketSheet(language: widget.language),
    );

    if (created == null) return;

    final List<TicketMemory> updated = <TicketMemory>[created, ..._memories];
    await TicketMemoryStore.save(updated);
    if (!mounted) return;
    setState(() {
      _memories = updated;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateSheet,
        backgroundColor: const Color(0xFFE879F9),
        foregroundColor: const Color(0xFF0B1020),
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: Text(AppText.addTicket(widget.language)),
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              Color(0xFF09111F),
              Color(0xFF121A2D),
              Color(0xFF0D1526),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : CustomScrollView(
                  slivers: <Widget>[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.08),
                                    ),
                                  ),
                                  child: Text(
                                    AppText.headerBadge(widget.language),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      letterSpacing: 1.8,
                                      color: Color(0xFFD8B4FE),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                OutlinedButton.icon(
                                  onPressed: widget.onToggleLanguage,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: BorderSide(
                                      color: Colors.white.withValues(alpha: 0.16),
                                    ),
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.04),
                                  ),
                                  icon: const Icon(Icons.language, size: 18),
                                  label: Text(widget.language.nextTag),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              AppText.homeTitle(widget.language),
                              style: TextStyle(
                                fontSize: 29,
                                height: 1.14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              AppText.homeSubtitle(widget.language),
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.6,
                                color: Colors.white.withValues(alpha: 0.72),
                              ),
                            ),
                            const SizedBox(height: 20),
                            _HeroSummaryCard(
                              language: widget.language,
                              totalCount: _memories.length,
                              valuableCount: _memories
                                  .where((TicketMemory item) => item.hasValue)
                                  .length,
                            ),
                            if (_loadError != null) ...<Widget>[
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: const Color(0xFFF59E0B)
                                        .withValues(alpha: 0.24),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    const Icon(
                                      Icons.warning_amber_rounded,
                                      color: Color(0xFFF59E0B),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _loadError!,
                                        style: const TextStyle(height: 1.5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 18),
                            SizedBox(
                              height: 42,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: <Widget>[
                                  _FilterChipButton(
                                    label: AppText.allFilter(widget.language),
                                    isActive: _activeFilter == null,
                                    onTap: () {
                                      setState(() {
                                        _activeFilter = null;
                                      });
                                    },
                                  ),
                                  for (final TicketType type in TicketType.values)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 10),
                                      child: _FilterChipButton(
                                        label: type.label(widget.language),
                                        isActive: _activeFilter == type,
                                        onTap: () {
                                          setState(() {
                                            _activeFilter = type;
                                          });
                                        },
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_filteredMemories.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _EmptyState(language: widget.language),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                        sliver: SliverList.separated(
                          itemBuilder: (BuildContext context, int index) {
                            final TicketMemory memory = _filteredMemories[index];
                            return _TicketMemoryCard(
                              language: widget.language,
                              memory: memory,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (BuildContext context) =>
                                        TicketMemoryDetailPage(
                                      memory: memory,
                                      language: widget.language,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          separatorBuilder: (_, __) => const SizedBox(height: 16),
                          itemCount: _filteredMemories.length,
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _HeroSummaryCard extends StatelessWidget {
  const _HeroSummaryCard({
    required this.language,
    required this.totalCount,
    required this.valuableCount,
  });

  final AppLanguage language;
  final int totalCount;
  final int valuableCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: <Color>[
            Color(0xFF1C2541),
            Color(0xFF28143A),
            Color(0xFF10223F),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 24,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      AppText.vaultTitle(language),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppText.vaultSubtitle(language),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    colors: <Color>[
                      Color(0xFF67E8F9),
                      Color(0xFFF0ABFC),
                    ],
                  ),
                ),
                child: const Icon(
                  Icons.airplane_ticket_rounded,
                  size: 32,
                  color: Color(0xFF0B1020),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Expanded(
                child: _SummaryMetric(
                  label: AppText.totalTickets(language),
                  value: '$totalCount',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryMetric(
                  label: AppText.withValue(language),
                  value: '$valuableCount',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withValues(alpha: 0.05),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.72),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: isActive
              ? const Color(0xFFE879F9).withValues(alpha: 0.18)
              : Colors.white.withValues(alpha: 0.05),
          border: Border.all(
            color: isActive
                ? const Color(0xFFF0ABFC)
                : Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isActive ? const Color(0xFFF5D0FE) : Colors.white70,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.language});

  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF67E8F9).withValues(alpha: 0.14),
                ),
                child: const Icon(
                  Icons.collections_bookmark_outlined,
                  size: 36,
                  color: Color(0xFF67E8F9),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                AppText.emptyTitle(language),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                AppText.emptySubtitle(language),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.7,
                  color: Colors.white.withValues(alpha: 0.70),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketMemoryCard extends StatelessWidget {
  const _TicketMemoryCard({
    required this.language,
    required this.memory,
    required this.onTap,
  });

  final AppLanguage language;
  final TicketMemory memory;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: const Color(0xFF101827),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ElectronicTicketCard(
                memory: memory,
                language: language,
                height: 196,
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          memory.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _InfoLine(
                          icon: Icons.location_on_outlined,
                          text: memory.venue,
                        ),
                        const SizedBox(height: 8),
                        _InfoLine(
                          icon: Icons.calendar_today_outlined,
                          text: memory.date,
                        ),
                        if (memory.type.supportsRoute &&
                            memory.routeFrom.isNotEmpty &&
                            memory.routeTo.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 8),
                          _InfoLine(
                            icon: Icons.alt_route_rounded,
                            text: '${memory.routeFrom} -> ${memory.routeTo}',
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: memory.type.colors.first.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          memory.type.label(language),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: memory.type.colors.last,
                          ),
                        ),
                      ),
                      if (memory.hasValue) ...<Widget>[
                        const SizedBox(height: 10),
                        Text(
                          '${memory.valueCurrency} ${memory.valueAmount}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          AppText.estimatedValue(language),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.60),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ElectronicTicketCard extends StatelessWidget {
  const ElectronicTicketCard({
    super.key,
    required this.memory,
    required this.language,
    this.height = 220,
  });

  final TicketMemory memory;
  final AppLanguage language;
  final double height;

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = memory.type.colors;

    return SizedBox(
      height: height,
      child: Stack(
        children: <Widget>[
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: colors.first.withValues(alpha: 0.30),
                  blurRadius: 28,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
          ),
          Positioned(
            right: -22,
            top: -24,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            left: -26,
            bottom: -34,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: <Widget>[
                  Expanded(
                    flex: 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Icon(
                              memory.type.icon,
                              size: 20,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              memory.type.shortLabel,
                              style: const TextStyle(
                                fontSize: 12,
                                letterSpacing: 2,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          memory.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 24,
                            height: 1.08,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          memory.extraInfo.isEmpty
                              ? memory.venue
                              : '${memory.extraInfo} · ${memory.venue}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.86),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _ElectronicTicketMetaRow(memory: memory),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 92,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            memory.type.label(language),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (memory.seatInfo.isNotEmpty)
                          Text(
                            memory.seatInfo,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        if (memory.hasValue) ...<Widget>[
                          const SizedBox(height: 8),
                          Text(
                            '${memory.valueCurrency} ${memory.valueAmount}',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Text(
                          memory.serialNumber.isEmpty
                              ? _miniSerial(memory.id)
                              : memory.serialNumber,
                          textAlign: TextAlign.right,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withValues(alpha: 0.88),
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ElectronicTicketMetaRow extends StatelessWidget {
  const _ElectronicTicketMetaRow({required this.memory});

  final TicketMemory memory;

  @override
  Widget build(BuildContext context) {
    if (memory.type.supportsRoute &&
        memory.routeFrom.isNotEmpty &&
        memory.routeTo.isNotEmpty) {
      return Row(
        children: <Widget>[
          Expanded(child: _MetaPill(label: 'FROM', value: memory.routeFrom)),
          const SizedBox(width: 8),
          Expanded(child: _MetaPill(label: 'TO', value: memory.routeTo)),
          const SizedBox(width: 8),
          Expanded(child: _MetaPill(label: 'DATE', value: memory.date)),
        ],
      );
    }

    return Row(
      children: <Widget>[
        Expanded(child: _MetaPill(label: 'PLACE', value: memory.venue)),
        const SizedBox(width: 8),
        Expanded(child: _MetaPill(label: 'DATE', value: memory.date)),
      ],
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.2,
              color: Colors.white.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: Colors.white54),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.76),
            ),
          ),
        ),
      ],
    );
  }
}

class TicketMemoryDetailPage extends StatelessWidget {
  const TicketMemoryDetailPage({
    super.key,
    required this.memory,
    required this.language,
  });

  final TicketMemory memory;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final Uint8List imageBytes = base64Decode(memory.imageBase64);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.detailTitle(language)),
        backgroundColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: <Widget>[
          ElectronicTicketCard(
            memory: memory,
            language: language,
            height: 250,
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: Image.memory(
                imageBytes,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            memory.title,
            style: const TextStyle(
              fontSize: 28,
              height: 1.15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          _DetailBlock(
            title: AppText.detailType(language),
            content: memory.type.label(language),
          ),
          _DetailBlock(
            title: memory.type.venueLabel(language),
            content: memory.venue,
          ),
          _DetailBlock(title: AppText.detailDate(language), content: memory.date),
          if (memory.extraInfo.isNotEmpty)
            _DetailBlock(
              title: memory.type.extraLabel(language),
              content: memory.extraInfo,
            ),
          if (memory.type.supportsRoute &&
              memory.routeFrom.isNotEmpty &&
              memory.routeTo.isNotEmpty)
            _DetailBlock(
              title: AppText.detailRoute(language),
              content: '${memory.routeFrom} -> ${memory.routeTo}',
            ),
          if (memory.seatInfo.isNotEmpty)
            _DetailBlock(
              title: AppText.detailSeat(language),
              content: memory.seatInfo,
            ),
          if (memory.serialNumber.isNotEmpty)
            _DetailBlock(
              title: AppText.detailSerial(language),
              content: memory.serialNumber,
            ),
          if (memory.hasValue)
            _DetailBlock(
              title: AppText.estimatedValue(language),
              content: '${memory.valueCurrency} ${memory.valueAmount}',
            ),
          _DetailBlock(
            title: AppText.detailNote(language),
            content: memory.note.isEmpty
                ? AppText.detailNoNote(language)
                : memory.note,
          ),
          _DetailBlock(
            title: AppText.detailArchivedAt(language),
            content: _formatDateTime(memory.createdAt),
          ),
        ],
      ),
    );
  }
}

class _DetailBlock extends StatelessWidget {
  const _DetailBlock({
    required this.title,
    required this.content,
  });

  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: Colors.white.withValues(alpha: 0.04),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFD8B4FE),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              content,
              style: const TextStyle(fontSize: 15, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateTicketSheet extends StatefulWidget {
  const _CreateTicketSheet({required this.language});

  final AppLanguage language;

  @override
  State<_CreateTicketSheet> createState() => _CreateTicketSheetState();
}

class _CreateTicketSheetState extends State<_CreateTicketSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _venueController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _extraController = TextEditingController();
  final TextEditingController _routeFromController = TextEditingController();
  final TextEditingController _routeToController = TextEditingController();
  final TextEditingController _seatController = TextEditingController();
  final TextEditingController _serialController = TextEditingController();
  final TextEditingController _valueAmountController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  TicketType _selectedType = TicketType.concert;
  String _valueCurrency = 'CNY';
  String? _imageBase64;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _venueController.dispose();
    _dateController.dispose();
    _noteController.dispose();
    _extraController.dispose();
    _routeFromController.dispose();
    _routeToController.dispose();
    _seatController.dispose();
    _serialController.dispose();
    _valueAmountController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
      maxWidth: 1800,
    );

    if (file == null) return;

    final Uint8List bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _imageBase64 = base64Encode(bytes);
    });
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? selected = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 3),
      initialDate: now,
    );

    if (selected == null) return;
    _dateController.text =
        '${selected.year.toString().padLeft(4, '0')}-${selected.month.toString().padLeft(2, '0')}-${selected.day.toString().padLeft(2, '0')}';
  }

  Future<void> _submit() async {
    final bool valid = _formKey.currentState?.validate() ?? false;
    if (!valid || _imageBase64 == null) {
      if (_imageBase64 == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppText.pickImageError(widget.language))),
        );
      }
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final TicketMemory created = TicketMemory(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: _selectedType,
      title: _titleController.text.trim(),
      venue: _venueController.text.trim(),
      date: _dateController.text.trim(),
      note: _noteController.text.trim(),
      imageBase64: _imageBase64!,
      createdAt: DateTime.now().toIso8601String(),
      extraInfo: _extraController.text.trim(),
      routeFrom: _routeFromController.text.trim(),
      routeTo: _routeToController.text.trim(),
      seatInfo: _seatController.text.trim(),
      serialNumber: _serialController.text.trim(),
      valueAmount: _valueAmountController.text.trim(),
      valueCurrency: _valueCurrency,
    );

    if (!mounted) return;
    Navigator.of(context).pop(created);
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(top: 48, bottom: bottomInset),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0D1526),
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    AppText.sheetTitle(widget.language),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppText.sheetSubtitle(widget.language),
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: Colors.white.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: TicketType.values.map((TicketType type) {
                      final bool isActive = _selectedType == type;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedType = type;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            color: isActive
                                ? type.colors.first.withValues(alpha: 0.24)
                                : Colors.white.withValues(alpha: 0.04),
                            border: Border.all(
                              color: isActive
                                  ? type.colors.last
                                  : Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(type.icon, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                type.label(widget.language),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 210,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                        color: Colors.white.withValues(alpha: 0.04),
                      ),
                      child: _imageBase64 == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Icon(
                                  _selectedType.icon,
                                  size: 38,
                                  color: _selectedType.colors.last,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  AppText.pickImageTitle(widget.language),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  AppText.pickImageHint(widget.language),
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.white.withValues(alpha: 0.60),
                                  ),
                                ),
                              ],
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: Image.memory(
                                base64Decode(_imageBase64!),
                                fit: BoxFit.cover,
                                width: double.infinity,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _LabeledField(
                    label: AppText.titleLabel(widget.language),
                    child: TextFormField(
                      controller: _titleController,
                      decoration:
                          _inputDecoration(_selectedType.titleHint(widget.language)),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return AppText.fillTitleError(widget.language);
                        }
                        return null;
                      },
                    ),
                  ),
                  _LabeledField(
                    label: _selectedType.venueLabel(widget.language),
                    child: TextFormField(
                      controller: _venueController,
                      decoration:
                          _inputDecoration(_selectedType.venueHint(widget.language)),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return AppText.fillFieldError(
                            widget.language,
                            _selectedType.venueLabel(widget.language),
                          );
                        }
                        return null;
                      },
                    ),
                  ),
                  _LabeledField(
                    label: AppText.dateLabel(widget.language),
                    child: TextFormField(
                      controller: _dateController,
                      readOnly: true,
                      onTap: _pickDate,
                      decoration:
                          _inputDecoration(AppText.pickDate(widget.language)).copyWith(
                        suffixIcon: const Icon(Icons.calendar_month_outlined),
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return AppText.pickDateError(widget.language);
                        }
                        return null;
                      },
                    ),
                  ),
                  if (_selectedType.supportsRoute)
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _LabeledField(
                            label: _selectedType.routeFromLabel(widget.language),
                            child: TextFormField(
                              controller: _routeFromController,
                              decoration: _inputDecoration(
                                widget.language == AppLanguage.zh
                                    ? '例如：上海虹桥'
                                    : 'Example: Shanghai',
                              ),
                              validator: (String? value) {
                                if (value == null || value.trim().isEmpty) {
                                  return AppText.fillFieldError(
                                    widget.language,
                                    _selectedType.routeFromLabel(widget.language),
                                  );
                                }
                                return null;
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _LabeledField(
                            label: _selectedType.routeToLabel(widget.language),
                            child: TextFormField(
                              controller: _routeToController,
                              decoration: _inputDecoration(
                                widget.language == AppLanguage.zh
                                    ? '例如：济南西'
                                    : 'Example: Jinan',
                              ),
                              validator: (String? value) {
                                if (value == null || value.trim().isEmpty) {
                                  return AppText.fillFieldError(
                                    widget.language,
                                    _selectedType.routeToLabel(widget.language),
                                  );
                                }
                                return null;
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  _LabeledField(
                    label: _selectedType.extraLabel(widget.language),
                    child: TextFormField(
                      controller: _extraController,
                      decoration:
                          _inputDecoration(_selectedType.extraHint(widget.language)),
                    ),
                  ),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _LabeledField(
                          label: AppText.seatLabel(widget.language),
                          child: TextFormField(
                            controller: _seatController,
                            decoration: _inputDecoration(
                              AppText.seatHint(widget.language),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _LabeledField(
                          label: AppText.serialLabel(widget.language),
                          child: TextFormField(
                            controller: _serialController,
                            decoration: _inputDecoration(
                              AppText.serialHint(widget.language),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppText.valueOptionalHint(widget.language),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.60),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        flex: 2,
                        child: _LabeledField(
                          label: AppText.valueLabel(widget.language),
                          child: TextFormField(
                            controller: _valueAmountController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration:
                                _inputDecoration(AppText.valueHint(widget.language)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _LabeledField(
                          label: AppText.currencyLabel(widget.language),
                          child: DropdownButtonFormField<String>(
                            value: _valueCurrency,
                            decoration: _inputDecoration(
                              AppText.currencyLabel(widget.language),
                            ),
                            items: const <DropdownMenuItem<String>>[
                              DropdownMenuItem<String>(
                                value: 'CNY',
                                child: Text('CNY'),
                              ),
                              DropdownMenuItem<String>(
                                value: 'USD',
                                child: Text('USD'),
                              ),
                              DropdownMenuItem<String>(
                                value: 'JPY',
                                child: Text('JPY'),
                              ),
                            ],
                            onChanged: (String? value) {
                              if (value == null) return;
                              setState(() {
                                _valueCurrency = value;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  _LabeledField(
                    label: AppText.noteLabel(widget.language),
                    child: TextFormField(
                      controller: _noteController,
                      minLines: 4,
                      maxLines: 6,
                      decoration: _inputDecoration(AppText.noteHint(widget.language)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isSaving ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFE879F9),
                        foregroundColor: const Color(0xFF0B1020),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Text(
                        _isSaving
                            ? AppText.saving(widget.language)
                            : AppText.generateTicket(widget.language),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.04),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
        borderSide: BorderSide(color: Color(0xFFE879F9)),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFFD8B4FE),
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

String _miniSerial(String id) {
  final String source = id.length > 8 ? id.substring(id.length - 8) : id;
  return 'NO.$source';
}

String _formatDateTime(String raw) {
  try {
    final DateTime dateTime = DateTime.parse(raw).toLocal();
    final String year = dateTime.year.toString().padLeft(4, '0');
    final String month = dateTime.month.toString().padLeft(2, '0');
    final String day = dateTime.day.toString().padLeft(2, '0');
    final String hour = dateTime.hour.toString().padLeft(2, '0');
    final String minute = dateTime.minute.toString().padLeft(2, '0');
    return '$year-$month-$day $hour:$minute';
  } catch (_) {
    return raw;
  }
}
