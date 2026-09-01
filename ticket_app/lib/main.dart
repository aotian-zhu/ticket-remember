import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ticket_app/app/museum_shell.dart';
import 'package:ticket_app/app/museum_tab.dart';
import 'package:ticket_app/ticketing/recognition/local_ticket_recognizer.dart';
import 'package:ticket_app/ticketing/ticket_domain.dart';
import 'package:ticket_app/ticketing/widgets/electronic_ticket_card.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const YesterdayTicketApp());
}

class LocalUserProfile {
  const LocalUserProfile({
    required this.email,
    required this.nickname,
    required this.createdAt,
  });

  final String email;
  final String nickname;
  final String createdAt;

  String get displayName => nickname.trim().isEmpty ? email : nickname;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'email': email,
      'nickname': nickname,
      'createdAt': createdAt,
    };
  }

  factory LocalUserProfile.fromJson(Map<String, dynamic> json) {
    return LocalUserProfile(
      email: json['email'] as String? ?? '',
      nickname: json['nickname'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
    );
  }
}

class TicketAppLocalStore {
  static const String _languageKey = 'app_language';
  static const String _profileKey = 'local_user_profile';

  static Future<AppLanguage> loadLanguage() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? saved = prefs.getString(_languageKey);
    return saved == 'en' ? AppLanguage.en : AppLanguage.zh;
  }

  static Future<void> saveLanguage(AppLanguage language) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String raw = language == AppLanguage.en ? 'en' : 'zh';
    await prefs.setString(_languageKey, raw);
  }

  static Future<LocalUserProfile?> loadProfile() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_profileKey);
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }

    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return LocalUserProfile.fromJson(decoded);
      }
    } catch (_) {
      await prefs.remove(_profileKey);
    }
    return null;
  }

  static Future<void> saveProfile(LocalUserProfile profile) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  static Future<void> clearProfile() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);
  }
}

class AppText {
  static String appTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '昨日门票' : 'Yesterday Ticket';

  static String addTicket(AppLanguage language) =>
      language == AppLanguage.zh ? '归档票据' : 'Archive Ticket';

  static String headerBadge(AppLanguage language) =>
      language == AppLanguage.zh ? '私人票据博物馆' : 'PRIVATE TICKET MUSEUM';

  static String homeTitle(AppLanguage language) =>
      language == AppLanguage.zh
          ? '把每一张纸票\n变成可收藏的电子记忆'
          : 'Turn every paper ticket\ninto a digital collectible memory';

  static String homeSubtitle(AppLanguage language) =>
      language == AppLanguage.zh
          ? '每一张票据都会归入你的个人馆藏，在这里被好好收藏，也被随时回看。'
          : 'Every ticket belongs in your personal vault, where it can be kept beautifully and revisited anytime.';

  static String allFilter(AppLanguage language) =>
      language == AppLanguage.zh ? '全部' : 'All';

  static String vaultTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '今日回看' : 'Today\'s Recall';

  static String vaultSubtitle(AppLanguage language) =>
      language == AppLanguage.zh
          ? '让最近归档的一张票，先替你打开今天的馆藏。'
          : 'Let the most recently archived ticket open today\'s vault for you.';

  static String vaultSectionTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '馆藏漫游' : 'Vault Browse';

  static String vaultSectionSubtitle(AppLanguage language) =>
      language == AppLanguage.zh
          ? '从不同票种与不同瞬间之间，慢慢翻看你的收藏。'
          : 'Move slowly between ticket types and moments as you browse your collection.';

  static String totalTickets(AppLanguage language) =>
      language == AppLanguage.zh ? '馆藏数量' : 'In Vault';

  static String withValue(AppLanguage language) =>
      language == AppLanguage.zh ? '已记价值' : 'Valued';

  static String emptyTitle(AppLanguage language) =>
      language == AppLanguage.zh
          ? '你的馆藏还在等待第一张票'
          : 'Your vault is waiting for its first ticket';

  static String emptySubtitle(AppLanguage language) =>
      language == AppLanguage.zh
          ? '当一张票被归档，它就不再只是纸张，而会成为你馆藏里的第一件纪念物。'
          : 'Once a ticket is archived, it stops being just paper and becomes the first keepsake in your vault.';

  static String estimatedValue(AppLanguage language) =>
      language == AppLanguage.zh ? '票据价值' : 'Estimated value';

  static String detailTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '票据详情' : 'Ticket Detail';

  static String detailType(AppLanguage language) =>
      language == AppLanguage.zh ? '票据类型' : 'Ticket Type';

  static String detailDate(AppLanguage language) =>
      language == AppLanguage.zh ? '日期' : 'Date';

  static String detailDepartureTime(AppLanguage language) =>
      language == AppLanguage.zh ? '发车时间' : 'Departure Time';

  static String detailCoachNumber(AppLanguage language) =>
      language == AppLanguage.zh ? '车厢号' : 'Coach';

  static String detailSeatNumber(AppLanguage language) =>
      language == AppLanguage.zh ? '座位号' : 'Seat';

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

  static String sheetTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '归档一张新的票' : 'Archive a New Ticket';

  static String sheetSubtitle(AppLanguage language) =>
      language == AppLanguage.zh
          ? '选择票据类型，补全这一刻的地点、时间与细节，生成属于你的电子票卡。'
          : 'Choose the ticket type, fill in the moment, place, time and details, then create your own electronic ticket card.';

  static String materialTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '材质' : 'Material';

  static String materialSubtitle(AppLanguage language) =>
      language == AppLanguage.zh
          ? '保留原票样式，再为它覆上一层你喜欢的质感。'
          : 'Keep the original ticket look, then layer it with the finish you love.';

  static String originalTicketTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '原票图片（可选）' : 'Original Ticket (Optional)';

  static String trainTemplateTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '火车票模板' : 'Train Ticket Template';

  static String trainTemplateHint(AppLanguage language) =>
      language == AppLanguage.zh
          ? '中国火车票可以直接手动录入，无需上传原票图片。保存后会自动生成标准火车票样式。'
          : 'Chinese train tickets can be archived manually without uploading an original image. Saving will generate a standard train ticket template.';

  static String memoryFragmentTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '记忆碎片' : 'Memory Fragment';

  static String memoryFragmentHint(AppLanguage language) =>
      language == AppLanguage.zh
          ? '可选放入一张照片，详情页会像翻开一段回忆。'
          : 'Optionally add one photo so the detail page feels like opening a memory.';

  static String addMemoryFragment(AppLanguage language) =>
      language == AppLanguage.zh ? '加入记忆碎片' : 'Add Memory Fragment';

  static String replaceMemoryFragment(AppLanguage language) =>
      language == AppLanguage.zh ? '更换记忆碎片' : 'Replace Fragment';

  static String detailMaterial(AppLanguage language) =>
      language == AppLanguage.zh ? '票据材质' : 'Ticket Material';

  static String detailOriginalTicket(AppLanguage language) =>
      language == AppLanguage.zh ? '原票保真' : 'Original Ticket';

  static String detailGeneratedTemplate(AppLanguage language) =>
      language == AppLanguage.zh ? '票根模板' : 'Ticket Template';

  static String detailMemoryFragment(AppLanguage language) =>
      language == AppLanguage.zh ? '记忆碎片' : 'Memory Fragment';

  static String pickImageTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '选择票据图片' : 'Pick ticket image';

  static String pickImageHint(AppLanguage language) =>
      language == AppLanguage.zh
          ? '可以上传原票图片；不上传也可以直接保存。'
          : 'You can upload an original ticket image, or save without one.';

  static String autoRecognitionTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '自动识别' : 'Auto Recognition';

  static String autoRecognitionHint(AppLanguage language) =>
      language == AppLanguage.zh
          ? '选图后会先在本地尝试识别票据文字，再用硬规则回填字段。'
          : 'After picking an image, the app first reads text on-device, then fills fields with hard-coded rules.';

  static String recognitionRunning(AppLanguage language) =>
      language == AppLanguage.zh
          ? '正在本地识别票据文字...'
          : 'Recognizing ticket text on-device...';

  static String recognitionReady(AppLanguage language) =>
      language == AppLanguage.zh
          ? '已自动回填可识别字段，你可以继续微调。'
          : 'Recognized fields have been filled for you. You can refine them.';

  static String recognitionWeakResult(AppLanguage language) =>
      language == AppLanguage.zh
          ? '识别到少量信息，剩下的内容可以继续手动补充。'
          : 'A small portion was recognized. You can finish the rest manually.';

  static String recognitionUnsupported(AppLanguage language) =>
      language == AppLanguage.zh
          ? '当前平台暂不支持这套本地 OCR，建议在 Android 或 iOS 调试。'
          : 'This local OCR flow is not supported on the current platform. Please test it on Android or iOS.';

  static String recognitionFailed(AppLanguage language) =>
      language == AppLanguage.zh
          ? '这张票暂时没能识别出足够信息，仍然可以手动补充。'
          : 'This ticket did not yield enough information yet. You can still fill it manually.';

  static String recognitionPreviewTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '识别文本片段' : 'Recognized Text';

  static String titleLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '标题' : 'Title';

  static String dateLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '日期' : 'Date';

  static String pickDate(AppLanguage language) =>
      language == AppLanguage.zh ? '选择日期' : 'Pick date';

  static String trainNumberLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '车次' : 'Train No.';

  static String trainNumberHint(AppLanguage language) =>
      language == AppLanguage.zh ? '例如：G1925' : 'Example: G1925';

  static String departureTimeLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '发车时间' : 'Departure Time';

  static String departureTimeHint(AppLanguage language) =>
      language == AppLanguage.zh ? '例如：16:46' : 'Example: 16:46';

  static String coachNumberLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '车厢号' : 'Coach';

  static String coachNumberHint(AppLanguage language) =>
      language == AppLanguage.zh ? '例如：03车' : 'Example: Coach 03';

  static String seatNumberLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '座位号' : 'Seat';

  static String seatNumberHint(AppLanguage language) =>
      language == AppLanguage.zh ? '例如：04F号' : 'Example: 04F';

  static String recordNumberLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '记录票号' : 'Record No.';

  static String trainRecordHint(AppLanguage language, String value) =>
      language == AppLanguage.zh
          ? '本张火车票会自动记录为 $value'
          : 'This train ticket will be recorded as $value automatically.';

  static String seatLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '座位 / 席位' : 'Seat / Position';

  static String seatHint(AppLanguage language) =>
      language == AppLanguage.zh ? '例如：A区12排08座' : 'Example: A12-08';

  static String serialLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '编号' : 'Serial Number';

  static String serialHint(AppLanguage language) =>
      language == AppLanguage.zh ? '例如：NO.123456' : 'Example: NO.123456';

  static String valueOptionalHint(AppLanguage language) =>
      language == AppLanguage.zh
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

  static String noteHint(AppLanguage language) =>
      language == AppLanguage.zh
          ? '写下当时的人、情绪、行程和故事'
          : 'Write the moment, person, trip or feeling here.';

  static String saving(AppLanguage language) =>
      language == AppLanguage.zh ? '保存中...' : 'Saving...';

  static String generateTicket(AppLanguage language) =>
      language == AppLanguage.zh ? '生成电子票' : 'Generate E-Ticket';

  static String pickImageError(AppLanguage language) =>
      language == AppLanguage.zh ? '图片现在是可选项。' : 'Image is optional now.';

  static String fillTitleError(AppLanguage language) =>
      language == AppLanguage.zh ? '请填写标题。' : 'Please fill the title.';

  static String fillFieldError(AppLanguage language, String label) =>
      language == AppLanguage.zh ? '请填写$label。' : 'Please fill $label.';

  static String pickDateError(AppLanguage language) =>
      language == AppLanguage.zh ? '请选择日期。' : 'Please pick one date.';

  static String authLoading(AppLanguage language) =>
      language == AppLanguage.zh ? '正在恢复你的馆藏...' : 'Restoring your vault...';

  static String authBadge(AppLanguage language) =>
      language == AppLanguage.zh ? '昨日门票' : 'YESTERDAY TICKET';

  static String authTitle(AppLanguage language) =>
      language == AppLanguage.zh
          ? '先登录，再进入你的票据馆'
          : 'Sign in first, then enter your ticket vault';

  static String authSubtitle(AppLanguage language) =>
      language == AppLanguage.zh
          ? '先留下你的名字与邮箱，再进入专属票据馆，开始整理那些值得留住的瞬间。'
          : 'Leave your name and email first, then enter your personal ticket vault and begin keeping the moments worth holding onto.';

  static String emailLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '邮箱' : 'Email';

  static String emailHint(AppLanguage language) =>
      language == AppLanguage.zh
          ? '例如：you@example.com'
          : 'Example: you@example.com';

  static String nicknameLabel(AppLanguage language) =>
      language == AppLanguage.zh ? '昵称' : 'Nickname';

  static String nicknameHint(AppLanguage language) =>
      language == AppLanguage.zh ? '例如：纸票收藏家' : 'Example: Ticket Collector';

  static String authSubmit(AppLanguage language) =>
      language == AppLanguage.zh ? '进入我的票据馆' : 'Enter My Vault';

  static String authEmailError(AppLanguage language) =>
      language == AppLanguage.zh ? '请输入有效邮箱。' : 'Please enter a valid email.';

  static String authNicknameError(AppLanguage language) =>
      language == AppLanguage.zh ? '请填写昵称。' : 'Please fill the nickname.';

  static String localAccountTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '当前账号' : 'Current Account';

  static String localAccountSubtitle(AppLanguage language) =>
      language == AppLanguage.zh
          ? '你的馆藏会一直为你保留，随时回来，都可以继续整理与回看。'
          : 'Your vault stays here for you, ready whenever you want to return, organize, and revisit.';

  static String signOut(AppLanguage language) =>
      language == AppLanguage.zh ? '退出登录' : 'Sign Out';

  static String localModeTag(AppLanguage language) =>
      language == AppLanguage.zh ? '已保存' : 'SAVED';

  static String featuredArchive(AppLanguage language) =>
      language == AppLanguage.zh ? '最近归档' : 'Recent Archive';

  static String welcomeToVault(AppLanguage language) =>
      language == AppLanguage.zh ? '欢迎入馆' : 'Welcome Inside';

  static String curatedMoment(AppLanguage language) =>
      language == AppLanguage.zh
          ? '这一刻值得被留住。'
          : 'This moment deserves to be kept.';

  static String recentUpdates(AppLanguage language) =>
      language == AppLanguage.zh ? '最近更新' : 'Recent Updates';

  static String recentUpdatesSubtitle(AppLanguage language) =>
      language == AppLanguage.zh
          ? '先从最近留下的几张票开始回看。'
          : 'Begin with the tickets you saved most recently.';

  static String vaultPageTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '馆藏翻看' : 'Vault Browse';

  static String vaultPageSubtitle(AppLanguage language) =>
      language == AppLanguage.zh
          ? '像翻一本属于你的票据簿一样，一页页往下看。'
          : 'Browse your collection as if turning through a book of tickets.';

  static String profileTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '我的票据馆' : 'My Vault';

  static String profileSubtitle(AppLanguage language) =>
      language == AppLanguage.zh
          ? '这里保留你的馆藏状态，也会成为之后偏好与同步的入口。'
          : 'This keeps your vault state today and will later become the entry for preferences and sync.';

  static String archivePageTitle(AppLanguage language) =>
      language == AppLanguage.zh ? '归档一张新的票' : 'Archive a New Ticket';

  static String archivePageSubtitle(AppLanguage language) =>
      language == AppLanguage.zh
          ? '先把一张真实票据放进来，后面我们再慢慢把它打磨成更完整的馆藏作品。'
          : 'Start by bringing in one real ticket, then we can gradually turn it into a more complete collectible piece.';

  static String startArchive(AppLanguage language) =>
      language == AppLanguage.zh ? '开始归档' : 'Start Archiving';
}

class YesterdayTicketApp extends StatefulWidget {
  const YesterdayTicketApp({super.key});

  @override
  State<YesterdayTicketApp> createState() => _YesterdayTicketAppState();
}

class _YesterdayTicketAppState extends State<YesterdayTicketApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  AppLanguage _language = AppLanguage.zh;
  LocalUserProfile? _profile;
  bool _isBootstrapping = true;
  List<TicketMemory> _memories = <TicketMemory>[];
  bool _isMemoriesLoading = true;
  String? _memoriesLoadError;
  MuseumTab _activeTab = MuseumTab.home;

  @override
  void initState() {
    super.initState();
    _restoreLocalState();
  }

  Future<void> _restoreLocalState() async {
    final AppLanguage language = await TicketAppLocalStore.loadLanguage();
    final LocalUserProfile? profile = await TicketAppLocalStore.loadProfile();
    List<TicketMemory> memories = <TicketMemory>[];
    String? loadError;

    if (profile != null) {
      try {
        memories = await TicketMemoryStore.load();
      } catch (_) {
        loadError =
            language == AppLanguage.zh
                ? '馆藏加载失败，已切换为空状态。'
                : 'Vault failed to load. Showing empty state.';
      }
    }

    if (!mounted) return;
    setState(() {
      _language = language;
      _profile = profile;
      _memories = memories;
      _isMemoriesLoading = false;
      _memoriesLoadError = loadError;
      _isBootstrapping = false;
    });
  }

  void _toggleLanguage() {
    setState(() {
      _language = _language == AppLanguage.en ? AppLanguage.zh : AppLanguage.en;
    });
    TicketAppLocalStore.saveLanguage(_language);
  }

  Future<void> _handleSignIn(LocalUserProfile profile) async {
    await TicketAppLocalStore.saveProfile(profile);
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _memories = <TicketMemory>[];
      _isMemoriesLoading = false;
      _memoriesLoadError = null;
      _activeTab = MuseumTab.home;
    });
  }

  Future<void> _handleSignOut() async {
    await TicketAppLocalStore.clearProfile();
    if (!mounted) return;
    setState(() {
      _profile = null;
      _memories = <TicketMemory>[];
      _isMemoriesLoading = false;
      _memoriesLoadError = null;
      _activeTab = MuseumTab.home;
    });
  }

  Future<void> _openCreateSheet() async {
    final BuildContext? modalContext = _navigatorKey.currentContext;
    if (modalContext == null) return;

    final TicketMemory? created = await showModalBottomSheet<TicketMemory>(
      context: modalContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (BuildContext context) => _CreateTicketSheet(
            language: _language,
            nextTrainRecordNumber: _nextTrainRecordNumber(_memories),
          ),
    );

    if (created == null) return;

    final List<TicketMemory> updated = <TicketMemory>[created, ..._memories];
    await TicketMemoryStore.save(updated);
    if (!mounted) return;
    setState(() {
      _memories = updated;
      _activeTab = MuseumTab.home;
    });
  }

  void _handleTabSelected(MuseumTab tab) {
    if (tab == MuseumTab.archive) {
      setState(() {
        _activeTab = MuseumTab.archive;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _profile == null) return;
        _openCreateSheet();
      });
      return;
    }

    setState(() {
      _activeTab = tab;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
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
      home:
          _isBootstrapping
              ? _AppLoadingPage(language: _language)
              : _profile == null
              ? LocalAuthPage(
                language: _language,
                onToggleLanguage: _toggleLanguage,
                onSignedIn: _handleSignIn,
              )
              : MuseumShell(
                activeTab: _activeTab,
                onTabSelected: _handleTabSelected,
                body: _buildSignedInBody(),
              ),
    );
  }

  Widget _buildSignedInBody() {
    switch (_activeTab) {
      case MuseumTab.home:
        return MuseumHomePage(
          language: _language,
          profile: _profile!,
          memories: _memories,
          isLoading: _isMemoriesLoading,
          loadError: _memoriesLoadError,
          onToggleLanguage: _toggleLanguage,
          onSignOut: _handleSignOut,
        );
      case MuseumTab.vault:
        return MuseumVaultPage(
          language: _language,
          memories: _memories,
          isLoading: _isMemoriesLoading,
          onArchive: _openCreateSheet,
        );
      case MuseumTab.archive:
        return MuseumArchivePage(
          language: _language,
          onArchive: _openCreateSheet,
        );
      case MuseumTab.profile:
        return MuseumProfilePage(
          language: _language,
          profile: _profile!,
          memories: _memories,
          onSignOut: _handleSignOut,
        );
    }
  }
}

class _AppLoadingPage extends StatelessWidget {
  const _AppLoadingPage({required this.language});

  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(AppText.authLoading(language)),
            ],
          ),
        ),
      ),
    );
  }
}

class LocalAuthPage extends StatefulWidget {
  const LocalAuthPage({
    super.key,
    required this.language,
    required this.onToggleLanguage,
    required this.onSignedIn,
  });

  final AppLanguage language;
  final VoidCallback onToggleLanguage;
  final Future<void> Function(LocalUserProfile profile) onSignedIn;

  @override
  State<LocalAuthPage> createState() => _LocalAuthPageState();
}

class _LocalAuthPageState extends State<LocalAuthPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nicknameController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final bool isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    setState(() {
      _isSubmitting = true;
    });

    final LocalUserProfile profile = LocalUserProfile(
      email: _emailController.text.trim(),
      nickname: _nicknameController.text.trim(),
      createdAt: DateTime.now().toIso8601String(),
    );

    await widget.onSignedIn(profile);
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
    });
  }

  bool _isValidEmail(String value) {
    final RegExp regex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    return regex.hasMatch(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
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
                            AppText.authBadge(widget.language),
                            style: const TextStyle(
                              fontSize: 11,
                              letterSpacing: 1.6,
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
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.04,
                            ),
                          ),
                          icon: const Icon(Icons.language, size: 18),
                          label: Text(widget.language.nextTag),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Text(
                      AppText.authTitle(widget.language),
                      style: const TextStyle(
                        fontSize: 30,
                        height: 1.12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppText.authSubtitle(widget.language),
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.7,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        gradient: const LinearGradient(
                          colors: <Color>[
                            Color(0xFF1C2541),
                            Color(0xFF28143A),
                            Color(0xFF10223F),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _LabeledField(
                              label: AppText.emailLabel(widget.language),
                              child: TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: _inputDecoration(
                                  AppText.emailHint(widget.language),
                                ),
                                validator: (String? value) {
                                  final String text = value?.trim() ?? '';
                                  if (!_isValidEmail(text)) {
                                    return AppText.authEmailError(
                                      widget.language,
                                    );
                                  }
                                  return null;
                                },
                              ),
                            ),
                            _LabeledField(
                              label: AppText.nicknameLabel(widget.language),
                              child: TextFormField(
                                controller: _nicknameController,
                                decoration: _inputDecoration(
                                  AppText.nicknameHint(widget.language),
                                ),
                                validator: (String? value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return AppText.authNicknameError(
                                      widget.language,
                                    );
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: _isSubmitting ? null : _submit,
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFE879F9),
                                  foregroundColor: const Color(0xFF0B1020),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                child: Text(
                                  _isSubmitting
                                      ? AppText.saving(widget.language)
                                      : AppText.authSubmit(widget.language),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MuseumHomePage extends StatelessWidget {
  const MuseumHomePage({
    super.key,
    required this.language,
    required this.profile,
    required this.memories,
    required this.isLoading,
    required this.loadError,
    required this.onToggleLanguage,
    required this.onSignOut,
  });

  final AppLanguage language;
  final LocalUserProfile profile;
  final List<TicketMemory> memories;
  final bool isLoading;
  final String? loadError;
  final VoidCallback onToggleLanguage;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    final TicketMemory? featuredMemory =
        memories.isEmpty ? null : memories.first;
    final int valuableCount =
        memories.where((TicketMemory item) => item.hasValue).length;
    final List<TicketMemory> recentMemories = memories
        .take(3)
        .toList(growable: false);

    return DecoratedBox(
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
        child:
            isLoading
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
                                      color: Colors.white.withValues(
                                        alpha: 0.08,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    AppText.headerBadge(language),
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
                                  onPressed: onToggleLanguage,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: BorderSide(
                                      color: Colors.white.withValues(
                                        alpha: 0.16,
                                      ),
                                    ),
                                    backgroundColor: Colors.white.withValues(
                                      alpha: 0.04,
                                    ),
                                  ),
                                  icon: const Icon(Icons.language, size: 18),
                                  label: Text(language.nextTag),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              AppText.homeTitle(language),
                              style: const TextStyle(
                                fontSize: 29,
                                height: 1.14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              AppText.homeSubtitle(language),
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.8,
                                color: Colors.white.withValues(alpha: 0.72),
                              ),
                            ),
                            const SizedBox(height: 24),
                            _HeroSummaryCard(
                              language: language,
                              profile: profile,
                              featuredMemory: featuredMemory,
                              totalCount: memories.length,
                              valuableCount: valuableCount,
                              onSignOut: onSignOut,
                            ),
                            if (loadError != null) ...<Widget>[
                              const SizedBox(height: 14),
                              _LoadWarning(message: loadError!),
                            ],
                            const SizedBox(height: 28),
                            Text(
                              AppText.recentUpdates(language),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              AppText.recentUpdatesSubtitle(language),
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.6,
                                color: Colors.white.withValues(alpha: 0.68),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (recentMemories.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _EmptyState(language: language),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                        sliver: SliverList.separated(
                          itemBuilder: (BuildContext context, int index) {
                            final TicketMemory memory = recentMemories[index];
                            return _TicketMemoryCard(
                              language: language,
                              memory: memory,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder:
                                        (BuildContext context) =>
                                            TicketMemoryDetailPage(
                                              memory: memory,
                                              language: language,
                                            ),
                                  ),
                                );
                              },
                            );
                          },
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 16),
                          itemCount: recentMemories.length,
                        ),
                      ),
                  ],
                ),
      ),
    );
  }
}

class MuseumVaultPage extends StatefulWidget {
  const MuseumVaultPage({
    super.key,
    required this.language,
    required this.memories,
    required this.isLoading,
    required this.onArchive,
  });

  final AppLanguage language;
  final List<TicketMemory> memories;
  final bool isLoading;
  final Future<void> Function() onArchive;

  @override
  State<MuseumVaultPage> createState() => _MuseumVaultPageState();
}

class _MuseumVaultPageState extends State<MuseumVaultPage> {
  TicketType? _activeFilter;

  List<TicketMemory> get _filteredMemories {
    if (_activeFilter == null) return widget.memories;
    return widget.memories
        .where((TicketMemory item) => item.type == _activeFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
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
        child:
            widget.isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            AppText.vaultPageTitle(widget.language),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppText.vaultPageSubtitle(widget.language),
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.7,
                              color: Colors.white.withValues(alpha: 0.70),
                            ),
                          ),
                          const SizedBox(height: 16),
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
                    if (_filteredMemories.isEmpty)
                      Expanded(child: _EmptyState(language: widget.language))
                    else
                      Expanded(
                        child: PageView.builder(
                          controller: PageController(viewportFraction: 0.88),
                          itemCount: _filteredMemories.length,
                          itemBuilder: (BuildContext context, int index) {
                            final TicketMemory memory =
                                _filteredMemories[index];
                            return Padding(
                              padding: EdgeInsets.fromLTRB(
                                index == 0 ? 20 : 8,
                                8,
                                index == _filteredMemories.length - 1 ? 20 : 8,
                                110,
                              ),
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder:
                                          (BuildContext context) =>
                                              TicketMemoryDetailPage(
                                                memory: memory,
                                                language: widget.language,
                                              ),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(32),
                                    color: const Color(0xFF101827),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.08,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Expanded(
                                        child: ElectronicTicketCard(
                                          memory: memory,
                                          language: widget.language,
                                          height: double.infinity,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        memory.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        _featuredMemoryCaption(memory),
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.white.withValues(
                                            alpha: 0.68,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
      ),
    );
  }
}

class MuseumArchivePage extends StatelessWidget {
  const MuseumArchivePage({
    super.key,
    required this.language,
    required this.onArchive,
  });

  final AppLanguage language;
  final Future<void> Function() onArchive;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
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
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: const LinearGradient(
                    colors: <Color>[
                      Color(0xFF181E34),
                      Color(0xFF24152F),
                      Color(0xFF0E2037),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      AppText.archivePageTitle(language),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppText.archivePageSubtitle(language),
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.7,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: onArchive,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFE879F9),
                          foregroundColor: const Color(0xFF0B1020),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Text(AppText.startArchive(language)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MuseumProfilePage extends StatelessWidget {
  const MuseumProfilePage({
    super.key,
    required this.language,
    required this.profile,
    required this.memories,
    required this.onSignOut,
  });

  final AppLanguage language;
  final LocalUserProfile profile;
  final List<TicketMemory> memories;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    final int valuableCount =
        memories.where((TicketMemory item) => item.hasValue).length;

    return DecoratedBox(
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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
          children: <Widget>[
            Text(
              AppText.profileTitle(language),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              AppText.profileSubtitle(language),
              style: TextStyle(
                fontSize: 14,
                height: 1.7,
                color: Colors.white.withValues(alpha: 0.70),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: const LinearGradient(
                  colors: <Color>[
                    Color(0xFF181E34),
                    Color(0xFF24152F),
                    Color(0xFF0E2037),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _LocalAccountBanner(
                    language: language,
                    profile: profile,
                    onSignOut: onSignOut,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _SummaryMetric(
                          label: AppText.totalTickets(language),
                          value: '${memories.length}',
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
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadWarning extends StatelessWidget {
  const _LoadWarning({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.24),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.warning_amber_rounded, color: Color(0xFFF59E0B)),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: const TextStyle(height: 1.5))),
        ],
      ),
    );
  }
}

class TicketMemoryHomePage extends StatefulWidget {
  const TicketMemoryHomePage({
    super.key,
    required this.language,
    required this.onToggleLanguage,
    required this.profile,
    required this.onSignOut,
  });

  final AppLanguage language;
  final VoidCallback onToggleLanguage;
  final LocalUserProfile profile;
  final Future<void> Function() onSignOut;

  @override
  State<TicketMemoryHomePage> createState() => _TicketMemoryHomePageState();
}

class _TicketMemoryHomePageState extends State<TicketMemoryHomePage> {
  List<TicketMemory> _memories = <TicketMemory>[];
  bool _isLoading = true;
  TicketType? _activeFilter;
  String? _loadError;

  TicketMemory? get _featuredMemory =>
      _memories.isEmpty ? null : _memories.first;

  int get _valuableCount =>
      _memories.where((TicketMemory item) => item.hasValue).length;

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
        _loadError =
            widget.language == AppLanguage.zh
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
      builder:
          (BuildContext context) => _CreateTicketSheet(
            language: widget.language,
            nextTrainRecordNumber: _nextTrainRecordNumber(_memories),
          ),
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
          child:
              _isLoading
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
                                      color: Colors.white.withValues(
                                        alpha: 0.08,
                                      ),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: Colors.white.withValues(
                                          alpha: 0.08,
                                        ),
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
                                        color: Colors.white.withValues(
                                          alpha: 0.16,
                                        ),
                                      ),
                                      backgroundColor: Colors.white.withValues(
                                        alpha: 0.04,
                                      ),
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
                                  height: 1.8,
                                  color: Colors.white.withValues(alpha: 0.72),
                                ),
                              ),
                              const SizedBox(height: 24),
                              _HeroSummaryCard(
                                language: widget.language,
                                profile: widget.profile,
                                featuredMemory: _featuredMemory,
                                totalCount: _memories.length,
                                valuableCount: _valuableCount,
                                onSignOut: widget.onSignOut,
                              ),
                              if (_loadError != null) ...<Widget>[
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFFF59E0B,
                                    ).withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: const Color(
                                        0xFFF59E0B,
                                      ).withValues(alpha: 0.24),
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                              const SizedBox(height: 28),
                              _CollectionSectionHeader(
                                language: widget.language,
                              ),
                              const SizedBox(height: 16),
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
                                    for (final TicketType type
                                        in TicketType.values)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 10,
                                        ),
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
                              final TicketMemory memory =
                                  _filteredMemories[index];
                              return _TicketMemoryCard(
                                language: widget.language,
                                memory: memory,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder:
                                          (BuildContext context) =>
                                              TicketMemoryDetailPage(
                                                memory: memory,
                                                language: widget.language,
                                              ),
                                    ),
                                  );
                                },
                              );
                            },
                            separatorBuilder:
                                (_, __) => const SizedBox(height: 16),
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

class _LocalAccountBanner extends StatelessWidget {
  const _LocalAccountBanner({
    required this.language,
    required this.profile,
    required this.onSignOut,
  });

  final AppLanguage language;
  final LocalUserProfile profile;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: <Color>[Color(0xFF67E8F9), Color(0xFFF0ABFC)],
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            profile.displayName.characters.first.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFF0B1020),
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      profile.displayName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                    child: Text(
                      AppText.localModeTag(language),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        color: Colors.white.withValues(alpha: 0.78),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                AppText.localAccountSubtitle(language),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.66),
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        TextButton(
          onPressed: onSignOut,
          style: TextButton.styleFrom(
            foregroundColor: Colors.white.withValues(alpha: 0.82),
          ),
          child: Text(AppText.signOut(language)),
        ),
      ],
    );
  }
}

class _HeroSummaryCard extends StatelessWidget {
  const _HeroSummaryCard({
    required this.language,
    required this.profile,
    required this.featuredMemory,
    required this.totalCount,
    required this.valuableCount,
    required this.onSignOut,
  });

  final AppLanguage language;
  final LocalUserProfile profile;
  final TicketMemory? featuredMemory;
  final int totalCount;
  final int valuableCount;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: <Color>[
            Color(0xFF181E34),
            Color(0xFF24152F),
            Color(0xFF0E2037),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 32,
            offset: Offset(0, 20),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -30,
            top: -20,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            left: -36,
            bottom: -58,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF67E8F9).withValues(alpha: 0.06),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _LocalAccountBanner(
                language: language,
                profile: profile,
                onSignOut: onSignOut,
              ),
              const SizedBox(height: 22),
              Text(
                featuredMemory == null
                    ? AppText.welcomeToVault(language)
                    : AppText.featuredArchive(language),
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFD8B4FE),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                featuredMemory?.title ?? AppText.vaultTitle(language),
                style: const TextStyle(
                  fontSize: 28,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                featuredMemory == null
                    ? AppText.curatedMoment(language)
                    : _featuredMemoryCaption(featuredMemory!),
                style: TextStyle(
                  fontSize: 14,
                  height: 1.7,
                  color: Colors.white.withValues(alpha: 0.74),
                ),
              ),
              const SizedBox(height: 20),
              if (featuredMemory != null)
                ElectronicTicketCard(
                  memory: featuredMemory!,
                  language: language,
                  height: 236,
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 28,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    color: Colors.white.withValues(alpha: 0.05),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: const Color(
                            0xFF67E8F9,
                          ).withValues(alpha: 0.14),
                        ),
                        child: const Icon(
                          Icons.airplane_ticket_rounded,
                          color: Color(0xFF67E8F9),
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        AppText.emptyTitle(language),
                        style: const TextStyle(
                          fontSize: 22,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        AppText.emptySubtitle(language),
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.7,
                          color: Colors.white.withValues(alpha: 0.70),
                        ),
                      ),
                    ],
                  ),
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
        ],
      ),
    );
  }
}

class _CollectionSectionHeader extends StatelessWidget {
  const _CollectionSectionHeader({required this.language});

  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          AppText.vaultSectionTitle(language),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          AppText.vaultSectionSubtitle(language),
          style: TextStyle(
            fontSize: 13,
            height: 1.6,
            color: Colors.white.withValues(alpha: 0.68),
          ),
        ),
      ],
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});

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
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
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
          color:
              isActive
                  ? const Color(0xFFE879F9).withValues(alpha: 0.18)
                  : Colors.white.withValues(alpha: 0.05),
          border: Border.all(
            color:
                isActive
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
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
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
                          color: memory.type.colors.first.withValues(
                            alpha: 0.16,
                          ),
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

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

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
    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.detailTitle(language)),
        backgroundColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: <Widget>[
          ElectronicTicketCard(memory: memory, language: language, height: 250),
          const SizedBox(height: 20),
          _DetailArtworkCard(
            title:
                memory.type == TicketType.train
                    ? AppText.detailGeneratedTemplate(language)
                    : AppText.detailOriginalTicket(language),
            child: SizedBox(
              height: 260,
              child: OriginalTicketArtwork(
                memory: memory,
                language: language,
                showDetails: false,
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
            title: AppText.detailMaterial(language),
            content: memory.material.label(language),
          ),
          _DetailBlock(
            title: memory.type.venueLabel(language),
            content: memory.venue,
          ),
          _DetailBlock(
            title: AppText.detailDate(language),
            content: memory.date,
          ),
          if (memory.type == TicketType.train &&
              memory.departureTime.isNotEmpty)
            _DetailBlock(
              title: AppText.detailDepartureTime(language),
              content: memory.departureTime,
            ),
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
          if (memory.type == TicketType.train && memory.coachNumber.isNotEmpty)
            _DetailBlock(
              title: AppText.detailCoachNumber(language),
              content: memory.coachNumber,
            ),
          if (memory.type == TicketType.train && memory.seatNumber.isNotEmpty)
            _DetailBlock(
              title: AppText.detailSeatNumber(language),
              content: memory.seatNumber,
            ),
          if (memory.type != TicketType.train && memory.seatInfo.isNotEmpty)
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
            content:
                memory.note.isEmpty
                    ? AppText.detailNoNote(language)
                    : memory.note,
          ),
          if (memory.hasMemoryFragment)
            _DetailArtworkCard(
              title: AppText.detailMemoryFragment(language),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Image.memory(
                    base64Decode(memory.memoryFragmentBase64),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          if (memory.hasMemoryFragment) const SizedBox(height: 16),
          _DetailBlock(
            title: AppText.detailArchivedAt(language),
            content: _formatDateTime(memory.createdAt),
          ),
        ],
      ),
    );
  }
}

class _DetailArtworkCard extends StatelessWidget {
  const _DetailArtworkCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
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
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _DetailBlock extends StatelessWidget {
  const _DetailBlock({required this.title, required this.content});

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
            Text(content, style: const TextStyle(fontSize: 15, height: 1.6)),
          ],
        ),
      ),
    );
  }
}

class _CreateTicketSheet extends StatefulWidget {
  const _CreateTicketSheet({
    required this.language,
    required this.nextTrainRecordNumber,
  });

  final AppLanguage language;
  final int nextTrainRecordNumber;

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
  final TextEditingController _departureTimeController =
      TextEditingController();
  final TextEditingController _coachNumberController = TextEditingController();
  final TextEditingController _seatNumberController = TextEditingController();
  final TextEditingController _seatController = TextEditingController();
  final TextEditingController _serialController = TextEditingController();
  final TextEditingController _valueAmountController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final LocalTicketRecognizer _recognizer = const LocalTicketRecognizer();

  TicketType _selectedType = TicketType.other;
  TicketMaterial _selectedMaterial = TicketMaterial.original;
  String _valueCurrency = 'CNY';
  String? _imageBase64;
  String? _memoryFragmentBase64;
  bool _isSaving = false;
  bool _isRecognizing = false;
  String? _recognitionMessage;
  String? _recognitionPreview;

  bool get _usesGeneratedTrainTemplate => _selectedType == TicketType.train;
  String get _nextTrainRecordLabel =>
      _formatTrainRecordNumber(widget.nextTrainRecordNumber);

  @override
  void dispose() {
    _titleController.dispose();
    _venueController.dispose();
    _dateController.dispose();
    _noteController.dispose();
    _extraController.dispose();
    _routeFromController.dispose();
    _routeToController.dispose();
    _departureTimeController.dispose();
    _coachNumberController.dispose();
    _seatNumberController.dispose();
    _seatController.dispose();
    _serialController.dispose();
    _valueAmountController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    await _pickImageTo(
      onPicked: (String encoded, Uint8List bytes, String? imagePath) async {
        _imageBase64 = encoded;
        await _runAutoRecognition(bytes: bytes, imagePath: imagePath);
      },
    );
  }

  Future<void> _pickMemoryFragment() async {
    await _pickImageTo(
      onPicked: (String encoded, Uint8List bytes, String? imagePath) async {
        _memoryFragmentBase64 = encoded;
      },
    );
  }

  Future<void> _pickImageTo({
    required Future<void> Function(
      String encoded,
      Uint8List bytes,
      String? imagePath,
    )
    onPicked,
  }) async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
      maxWidth: 1800,
    );

    if (file == null) return;

    final Uint8List bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _recognitionMessage = null;
      _recognitionPreview = null;
    });
    await onPicked(base64Encode(bytes), bytes, file.path);
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _runAutoRecognition({
    required Uint8List bytes,
    required String? imagePath,
  }) async {
    setState(() {
      _isRecognizing = true;
      _recognitionMessage = AppText.recognitionRunning(widget.language);
    });

    final RecognizedTicketDraft draft = await _recognizer.recognizeFromImage(
      bytes: bytes,
      imagePath: imagePath,
    );

    if (!mounted) return;

    setState(() {
      _isRecognizing = false;
      _recognitionPreview =
          draft.rawText.isEmpty
              ? null
              : draft.rawText.split('\n').take(3).join(' / ');
      switch (draft.status) {
        case TicketRecognitionStatus.recognized:
          _applyRecognizedDraft(draft);
          _recognitionMessage =
              draft.hasUsefulData
                  ? AppText.recognitionReady(widget.language)
                  : AppText.recognitionWeakResult(widget.language);
          break;
        case TicketRecognitionStatus.unsupported:
          _recognitionMessage = AppText.recognitionUnsupported(widget.language);
          break;
        case TicketRecognitionStatus.failed:
        case TicketRecognitionStatus.empty:
          _recognitionMessage = AppText.recognitionFailed(widget.language);
          break;
      }
    });
  }

  void _applyRecognizedDraft(RecognizedTicketDraft draft) {
    _selectedType = draft.type;
    if (draft.title.isNotEmpty) {
      _titleController.text = draft.title;
    }
    if (draft.venue.isNotEmpty) {
      _venueController.text = draft.venue;
    }
    if (draft.date.isNotEmpty) {
      _dateController.text = draft.date;
    }
    if (draft.extraInfo.isNotEmpty) {
      _extraController.text = draft.extraInfo;
      final RegExpMatch? timeMatch = RegExp(
        r'(\d{1,2}:\d{2})',
      ).firstMatch(draft.extraInfo);
      if (timeMatch != null) {
        _departureTimeController.text = timeMatch.group(1)!;
      }
    }
    if (draft.routeFrom.isNotEmpty) {
      _routeFromController.text = draft.routeFrom;
    }
    if (draft.routeTo.isNotEmpty) {
      _routeToController.text = draft.routeTo;
    }
    if (draft.seatInfo.isNotEmpty) {
      _seatController.text = draft.seatInfo;
      final RegExpMatch? coachMatch = RegExp(
        r'(\d{1,2})\s*(?:车|车厢)',
      ).firstMatch(draft.seatInfo);
      if (coachMatch != null) {
        _coachNumberController.text = coachMatch.group(1)!;
      }
      final RegExpMatch? seatMatch = RegExp(
        r'(?:\d{1,2}\s*(?:车|车厢)\s*)?([A-Za-z]?\d+[A-Za-z]?号?|[A-Za-z]?\d+[A-Za-z]?)',
      ).firstMatch(draft.seatInfo);
      if (seatMatch != null) {
        _seatNumberController.text = seatMatch.group(1)!;
      }
    }
    if (draft.serialNumber.isNotEmpty) {
      _serialController.text = draft.serialNumber;
    }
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
    if (!valid) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final String trainRecordNumber = _nextTrainRecordLabel;
    final String combinedSeatInfo =
        _usesGeneratedTrainTemplate
            ? _composeTrainSeatInfo(
              coachNumber: _coachNumberController.text.trim(),
              seatNumber: _seatNumberController.text.trim(),
            )
            : _seatController.text.trim();
    final String generatedTrainTitle =
        _routeFromController.text.trim().isNotEmpty &&
                _routeToController.text.trim().isNotEmpty
            ? '${_routeFromController.text.trim()} - ${_routeToController.text.trim()}'
            : _titleController.text.trim();

    final TicketMemory created = TicketMemory(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: _selectedType,
      material:
          _usesGeneratedTrainTemplate
              ? TicketMaterial.original
              : _selectedMaterial,
      title:
          _usesGeneratedTrainTemplate
              ? generatedTrainTitle
              : _titleController.text.trim(),
      venue:
          _usesGeneratedTrainTemplate
              ? _routeFromController.text.trim()
              : _venueController.text.trim(),
      date: _dateController.text.trim(),
      note: _noteController.text.trim(),
      imageBase64: _imageBase64 ?? '',
      createdAt: DateTime.now().toIso8601String(),
      extraInfo: _extraController.text.trim(),
      routeFrom: _routeFromController.text.trim(),
      routeTo: _routeToController.text.trim(),
      seatInfo: combinedSeatInfo,
      serialNumber:
          _usesGeneratedTrainTemplate
              ? trainRecordNumber
              : _serialController.text.trim(),
      departureTime: _departureTimeController.text.trim(),
      coachNumber: _coachNumberController.text.trim(),
      seatNumber: _seatNumberController.text.trim(),
      valueAmount: _valueAmountController.text.trim(),
      valueCurrency: _valueCurrency,
      memoryFragmentBase64: _memoryFragmentBase64 ?? '',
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
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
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
                    children:
                        TicketType.values.map((TicketType type) {
                          final bool isActive = _selectedType == type;
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedType = type;
                                if (type == TicketType.train) {
                                  _selectedMaterial = TicketMaterial.original;
                                }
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
                                color:
                                    isActive
                                        ? type.colors.first.withValues(
                                          alpha: 0.24,
                                        )
                                        : Colors.white.withValues(alpha: 0.04),
                                border: Border.all(
                                  color:
                                      isActive
                                          ? type.colors.last
                                          : Colors.white.withValues(
                                            alpha: 0.08,
                                          ),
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
                  if (!_usesGeneratedTrainTemplate) ...<Widget>[
                    const SizedBox(height: 22),
                    Text(
                      AppText.materialTitle(widget.language),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFD8B4FE),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppText.materialSubtitle(widget.language),
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        color: Colors.white.withValues(alpha: 0.66),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children:
                          TicketMaterial.values.map((TicketMaterial material) {
                            final bool isActive = _selectedMaterial == material;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedMaterial = material;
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
                                  color:
                                      isActive
                                          ? const Color(
                                            0xFF67E8F9,
                                          ).withValues(alpha: 0.18)
                                          : Colors.white.withValues(
                                            alpha: 0.04,
                                          ),
                                  border: Border.all(
                                    color:
                                        isActive
                                            ? const Color(0xFF67E8F9)
                                            : Colors.white.withValues(
                                              alpha: 0.08,
                                            ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Icon(material.icon, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      material.label(widget.language),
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
                  ],
                  const SizedBox(height: 22),
                  if (_usesGeneratedTrainTemplate)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        color: const Color(0xFF0E1A2A),
                        border: Border.all(
                          color: const Color(
                            0xFF7DD3FC,
                          ).withValues(alpha: 0.30),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            AppText.trainTemplateTitle(widget.language),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFBAE6FD),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppText.trainTemplateHint(widget.language),
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.65,
                              color: Colors.white.withValues(alpha: 0.72),
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...<Widget>[
                    Text(
                      AppText.originalTicketTitle(widget.language),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFD8B4FE),
                      ),
                    ),
                    const SizedBox(height: 8),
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
                        child:
                            _imageBase64 == null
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
                                        color: Colors.white.withValues(
                                          alpha: 0.60,
                                        ),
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
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        color: Colors.white.withValues(alpha: 0.04),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            AppText.autoRecognitionTitle(widget.language),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFD8B4FE),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppText.autoRecognitionHint(widget.language),
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.6,
                              color: Colors.white.withValues(alpha: 0.66),
                            ),
                          ),
                          if (_recognitionMessage != null) ...<Widget>[
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                if (_isRecognizing)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 2),
                                    child: SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  )
                                else
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 16,
                                    color: const Color(
                                      0xFF67E8F9,
                                    ).withValues(alpha: 0.90),
                                  ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _recognitionMessage!,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (_recognitionPreview != null) ...<Widget>[
                            const SizedBox(height: 12),
                            Text(
                              AppText.recognitionPreviewTitle(widget.language),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withValues(alpha: 0.56),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _recognitionPreview!,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.6,
                                color: Colors.white.withValues(alpha: 0.78),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Text(
                    AppText.memoryFragmentTitle(widget.language),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFD8B4FE),
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickMemoryFragment,
                    child: Container(
                      height: 176,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                        color: Colors.white.withValues(alpha: 0.04),
                      ),
                      child:
                          _memoryFragmentBase64 == null
                              ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Icon(
                                    Icons.photo_camera_back_outlined,
                                    size: 32,
                                    color: Colors.white.withValues(alpha: 0.70),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    AppText.addMemoryFragment(widget.language),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    AppText.memoryFragmentHint(widget.language),
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.white.withValues(
                                        alpha: 0.60,
                                      ),
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              )
                              : Stack(
                                fit: StackFit.expand,
                                children: <Widget>[
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(24),
                                    child: Image.memory(
                                      base64Decode(_memoryFragmentBase64!),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    right: 12,
                                    bottom: 12,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.40,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        AppText.replaceMemoryFragment(
                                          widget.language,
                                        ),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (!_usesGeneratedTrainTemplate)
                    _LabeledField(
                      label: AppText.titleLabel(widget.language),
                      child: TextFormField(
                        controller: _titleController,
                        decoration: _inputDecoration(
                          _selectedType.titleHint(widget.language),
                        ),
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return AppText.fillTitleError(widget.language);
                          }
                          return null;
                        },
                      ),
                    ),
                  if (!_usesGeneratedTrainTemplate)
                    _LabeledField(
                      label: _selectedType.venueLabel(widget.language),
                      child: TextFormField(
                        controller: _venueController,
                        decoration: _inputDecoration(
                          _selectedType.venueHint(widget.language),
                        ),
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
                  if (_usesGeneratedTrainTemplate)
                    _LabeledField(
                      label: AppText.recordNumberLabel(widget.language),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: const Color(
                            0xFFF8FAFC,
                          ).withValues(alpha: 0.06),
                          border: Border.all(
                            color: const Color(
                              0xFFFCA5A5,
                            ).withValues(alpha: 0.32),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              _nextTrainRecordLabel,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFEF4444),
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              AppText.trainRecordHint(
                                widget.language,
                                _nextTrainRecordLabel,
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.64),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  _LabeledField(
                    label: AppText.dateLabel(widget.language),
                    child: TextFormField(
                      controller: _dateController,
                      readOnly: true,
                      onTap: _pickDate,
                      decoration: _inputDecoration(
                        AppText.pickDate(widget.language),
                      ).copyWith(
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
                  if (_usesGeneratedTrainTemplate)
                    _LabeledField(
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
                  if (_usesGeneratedTrainTemplate)
                    _LabeledField(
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
                  if (_usesGeneratedTrainTemplate)
                    _LabeledField(
                      label: AppText.trainNumberLabel(widget.language),
                      child: TextFormField(
                        controller: _extraController,
                        decoration: _inputDecoration(
                          AppText.trainNumberHint(widget.language),
                        ),
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return AppText.fillFieldError(
                              widget.language,
                              AppText.trainNumberLabel(widget.language),
                            );
                          }
                          return null;
                        },
                      ),
                    ),
                  if (_usesGeneratedTrainTemplate)
                    _LabeledField(
                      label: AppText.departureTimeLabel(widget.language),
                      child: TextFormField(
                        controller: _departureTimeController,
                        decoration: _inputDecoration(
                          AppText.departureTimeHint(widget.language),
                        ),
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return AppText.fillFieldError(
                              widget.language,
                              AppText.departureTimeLabel(widget.language),
                            );
                          }
                          return null;
                        },
                      ),
                    ),
                  if (!_usesGeneratedTrainTemplate &&
                      _selectedType.supportsRoute)
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _LabeledField(
                            label: _selectedType.routeFromLabel(
                              widget.language,
                            ),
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
                                    _selectedType.routeFromLabel(
                                      widget.language,
                                    ),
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
                  if (!_usesGeneratedTrainTemplate)
                    _LabeledField(
                      label: _selectedType.extraLabel(widget.language),
                      child: TextFormField(
                        controller: _extraController,
                        decoration: _inputDecoration(
                          _selectedType.extraHint(widget.language),
                        ),
                      ),
                    ),
                  if (_usesGeneratedTrainTemplate)
                    _LabeledField(
                      label: AppText.coachNumberLabel(widget.language),
                      child: TextFormField(
                        controller: _coachNumberController,
                        decoration: _inputDecoration(
                          AppText.coachNumberHint(widget.language),
                        ),
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return AppText.fillFieldError(
                              widget.language,
                              AppText.coachNumberLabel(widget.language),
                            );
                          }
                          return null;
                        },
                      ),
                    ),
                  if (_usesGeneratedTrainTemplate)
                    _LabeledField(
                      label: AppText.seatNumberLabel(widget.language),
                      child: TextFormField(
                        controller: _seatNumberController,
                        decoration: _inputDecoration(
                          AppText.seatNumberHint(widget.language),
                        ),
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return AppText.fillFieldError(
                              widget.language,
                              AppText.seatNumberLabel(widget.language),
                            );
                          }
                          return null;
                        },
                      ),
                    ),
                  if (!_usesGeneratedTrainTemplate)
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
                            decoration: _inputDecoration(
                              AppText.valueHint(widget.language),
                            ),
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
                      decoration: _inputDecoration(
                        AppText.noteHint(widget.language),
                      ),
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
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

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

String _featuredMemoryCaption(TicketMemory memory) {
  if (memory.type.supportsRoute &&
      memory.routeFrom.isNotEmpty &&
      memory.routeTo.isNotEmpty) {
    return '${memory.date}  ·  ${memory.routeFrom} -> ${memory.routeTo}';
  }

  if (memory.venue.isNotEmpty) {
    return '${memory.date}  ·  ${memory.venue}';
  }

  return memory.date;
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

int _nextTrainRecordNumber(List<TicketMemory> memories) {
  int maxNumber = 0;
  for (final TicketMemory memory in memories) {
    if (memory.type != TicketType.train) continue;
    final String digits = memory.serialNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final int? parsed = int.tryParse(digits);
    if (parsed != null && parsed > maxNumber) {
      maxNumber = parsed;
    }
  }
  return maxNumber + 1;
}

String _formatTrainRecordNumber(int number) {
  return number.toString().padLeft(6, '0');
}

String _composeTrainSeatInfo({
  required String coachNumber,
  required String seatNumber,
}) {
  final String coach = coachNumber.trim();
  final String seat = seatNumber.trim();
  if (coach.isEmpty && seat.isEmpty) {
    return '';
  }

  final String normalizedCoach = coach.endsWith('车') ? coach : '$coach车';
  return seat.isEmpty ? normalizedCoach : '$normalizedCoach $seat';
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
