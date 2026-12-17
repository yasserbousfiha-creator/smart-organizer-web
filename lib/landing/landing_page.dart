import 'dart:convert';
// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../portal/supabase_config.dart';
import '../prayers/hidden_moon_icon.dart';
import '../theme/app_colors.dart';
import '../theme/site_colors.dart';
import '../widgets/app_download_section.dart';
import '../widgets/demo_task_section.dart';
import '../widgets/lamp_pull_button.dart';
import '../widgets/quran_radio_button.dart';
import '../widgets/visitor_counter_badge.dart';
import '../widgets/waitlist_section.dart';
import 'landing_fx.dart';

const double kMobileBreakpoint = 700;

class _PrivateApp {
  final String name;
  final String initial;
  final Color color;
  final String platform;
  final String descAr;
  final String descEn;
  final String url;
  final String code;
  final String? verifyUrl;
  const _PrivateApp({
    required this.name,
    required this.initial,
    required this.color,
    required this.platform,
    required this.descAr,
    required this.descEn,
    this.url = '',
    this.code = '',
    this.verifyUrl,
  });
}

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _scroll = ScrollController();
  final _featuresKey = GlobalKey();
  final _downloadKey = GlobalKey();
  final _devKey = GlobalKey();
  final _supportKey = GlobalKey();
  bool _showScrollTop = false;
  bool _isEnglish = false;

  static const String _hrDownloadFunctionUrl =
      '${PortalConfig.url}/functions/v1/installer-download';

  static const _privateApps = [
    _PrivateApp(
      name: 'My School',
      initial: 'M',
      color: SiteColors.blobTeal,
      platform: 'Android',
      descAr: 'تطبيق مدرسي لمتابعة الدراسة والتواصل',
      descEn: 'A school app for studies and communication',
      url: 'https://smartorganizer.shop/apk/my-school.apk',
      code: 'bennani',
    ),
    _PrivateApp(
      name: 'Tactico',
      initial: 'T',
      color: SiteColors.blobViolet,
      platform: 'Android',
      descAr: 'تحليل وتخطيط تكتيكي لكرة القدم',
      descEn: 'Football tactics analysis and planning',
      url: 'https://smartorganizer.shop/apk/tactico.apk',
      code: 'yasser',
    ),
    _PrivateApp(
      name: 'ProCraft',
      initial: 'P',
      color: Color(0xFFFFB49E),
      platform: 'Android',
      descAr: 'إدارة أعمال الحرف والخدمات',
      descEn: 'Run craft and service businesses',
      url: 'https://smartorganizer.shop/apk/procraft.apk',
      code: 'yasserbousfiha',
    ),
    _PrivateApp(
      name: 'HR System',
      initial: 'H',
      color: SiteColors.mint,
      platform: 'Windows',
      descAr: 'نظام الموارد البشرية للشركات',
      descEn: 'Human resources system for companies',
      verifyUrl: _hrDownloadFunctionUrl,
    ),
  ];

  String t(String ar, String en) => _isEnglish ? en : ar;

  @override
  void initState() {
    super.initState();
    try {
      _isEnglish = html.window.localStorage['site_lang'] == 'en';
    } catch (_) {}
    _scroll.addListener(() {
      final show = _scroll.offset > 500;
      if (show != _showScrollTop) setState(() => _showScrollTop = show);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toggleLanguage() {
    setState(() => _isEnglish = !_isEnglish);
    try {
      html.window.localStorage['site_lang'] = _isEnglish ? 'en' : 'ar';
    } catch (_) {}
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 700), curve: Curves.easeInOutCubic);
    }
  }

  void _openPortal() {
    // The employee portal is a separate build served under /portal/.
    html.window.location.assign('/portal/');
  }

  Future<void> _launch(String url) async {
    await launchUrl(Uri.parse(url));
  }

  // ════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _isEnglish ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        backgroundColor: SiteColors.bg,
        floatingActionButton: _showScrollTop
            ? FloatingActionButton(
                heroTag: 'landingScrollTop',
                mini: true,
                onPressed: () => _scroll.animateTo(0,
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic),
                backgroundColor: SiteColors.ink,
                foregroundColor: Colors.white,
                child: const Icon(Icons.arrow_upward_rounded),
              )
            : null,
        body: DefaultTextStyle.merge(
          style: const TextStyle(color: SiteColors.ink, fontFamily: 'Tajawal'),
          child: SingleChildScrollView(
            controller: _scroll,
            child: Stack(
              children: [
                const Positioned.fill(child: DriftingBackground()),
                Column(
                  children: [
                    _buildNavBar(context),
                    _buildHero(context),
                    _buildMarquee(),
                    KeyedSubtree(
                      key: _featuresKey,
                      child: RevealOnScroll(child: _buildFeatures(context)),
                    ),
                    KeyedSubtree(
                      key: _downloadKey,
                      child: RevealOnScroll(
                          child: AppDownloadSection(isEnglish: _isEnglish)),
                    ),
                    RevealOnScroll(child: _buildScreenshots(context)),
                    RevealOnScroll(
                      child: _darkPanel(
                          context, DemoTaskSection(isEnglish: _isEnglish)),
                    ),
                    KeyedSubtree(
                      key: _devKey,
                      child: _buildDeveloper(context),
                    ),
                    KeyedSubtree(
                      key: _supportKey,
                      child: RevealOnScroll(child: _buildSupport(context)),
                    ),
                    RevealOnScroll(
                      child: _darkPanel(
                          context, WaitlistSection(isEnglish: _isEnglish)),
                    ),
                    _buildFooter(context),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Nav ─────────────────────────────────────────────────────
  Widget _buildNavBar(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < kMobileBreakpoint;
    final isTablet = MediaQuery.of(context).size.width < 1100;
    return Padding(
      padding: EdgeInsets.fromLTRB(isMobile ? 12 : 24, 18, isMobile ? 12 : 24, 0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Container(
            padding: EdgeInsetsDirectional.fromSTEB(isMobile ? 14 : 22, 10, isMobile ? 8 : 12, 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: SiteColors.ink.withValues(alpha: 0.08)),
              boxShadow: SiteColors.cardShadow(0.08),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset('assets/logo.jpg',
                      width: isMobile ? 34 : 40, height: isMobile ? 34 : 40, fit: BoxFit.cover),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    t('منظمك الذكي', 'Smart Organizer'),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: isMobile ? 17 : 20,
                        color: SiteColors.ink),
                  ),
                ),
                const Spacer(),
                if (isTablet) ...[
                  QuranRadioButton(compact: true, isEnglish: _isEnglish, onLight: true),
                  LampPullButton(
                    onPulled: _openPortal,
                    isEnglish: _isEnglish,
                    cordColor: SiteColors.ink.withValues(alpha: 0.35),
                  ),
                  IconButton(
                    tooltip: t('القائمة', 'Menu'),
                    onPressed: () => _showMobileMenu(context),
                    icon: const Icon(Icons.menu_rounded, color: SiteColors.ink),
                  ),
                ] else ...[
                  _navLink(t('المميزات', 'Features'), () => _scrollTo(_featuresKey)),
                  _navLink(t('التحميل', 'Download'), () => _scrollTo(_downloadKey)),
                  _navLink(t('المطوّر', 'Developer'), () => _scrollTo(_devKey)),
                  _navLink(t('الدعم', 'Support'), () => _scrollTo(_supportKey)),
                  const SizedBox(width: 8),
                  _langButton(),
                  const SizedBox(width: 8),
                  QuranRadioButton(compact: true, isEnglish: _isEnglish, onLight: true),
                  LampPullButton(
                    onPulled: _openPortal,
                    isEnglish: _isEnglish,
                    cordColor: SiteColors.ink.withValues(alpha: 0.35),
                  ),
                  const SizedBox(width: 6),
                  FilledButton(
                    onPressed: () => _scrollTo(_downloadKey),
                    style: FilledButton.styleFrom(
                      backgroundColor: SiteColors.ink,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(t('حمّل التطبيق', 'Get the app'),
                        style: const TextStyle(fontWeight: FontWeight.w800, fontFamily: 'Tajawal')),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navLink(String label, VoidCallback onTap) => TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: SiteColors.navText,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
        child: Text(label,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, fontFamily: 'Tajawal')),
      );

  Widget _langButton() => OutlinedButton(
        onPressed: _toggleLanguage,
        style: OutlinedButton.styleFrom(
          foregroundColor: SiteColors.tealDeep,
          backgroundColor: SiteColors.soft,
          side: const BorderSide(color: Color(0xFFCDEBF3)),
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(_isEnglish ? 'AR' : 'EN',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
      );

  void _showMobileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheet) {
        Widget item(IconData icon, String label, VoidCallback onTap, {Color? color}) => ListTile(
              leading: Icon(icon, color: color ?? SiteColors.muted),
              title: Text(label,
                  style: const TextStyle(
                      color: SiteColors.ink, fontWeight: FontWeight.w700, fontFamily: 'Tajawal')),
              onTap: () {
                Navigator.pop(sheet);
                onTap();
              },
            );
        return Directionality(
          textDirection: _isEnglish ? TextDirection.ltr : TextDirection.rtl,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                        color: SiteColors.ink.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4)),
                  ),
                  item(Icons.download_rounded, t('حمّل التطبيق', 'Get the app'),
                      () => _scrollTo(_downloadKey), color: SiteColors.teal),
                  item(Icons.auto_awesome_rounded, t('المميزات', 'Features'),
                      () => _scrollTo(_featuresKey)),
                  item(Icons.code_rounded, t('المطوّر', 'Developer'), () => _scrollTo(_devKey)),
                  item(Icons.support_agent_rounded, t('الدعم', 'Support'),
                      () => _scrollTo(_supportKey)),
                  item(Icons.language_rounded, _isEnglish ? 'العربية' : 'English',
                      _toggleLanguage, color: SiteColors.tealDeep),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ── Hero ────────────────────────────────────────────────────
  Widget _buildHero(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < kMobileBreakpoint;
    final stacked = w < 1000;
    final h1 = isMobile ? 40.0 : 64.0;
    final h1Style = TextStyle(
      fontSize: h1,
      fontWeight: FontWeight.w900,
      height: 1.3,
      color: SiteColors.ink,
      fontFamily: 'Tajawal',
    );
    final cross = stacked ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final align = stacked ? TextAlign.center : TextAlign.start;

    final text = Column(
      crossAxisAlignment: cross,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFFD7EEF4)),
                boxShadow: SiteColors.cardShadow(0.06),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PulseDot(),
                  const SizedBox(width: 10),
                  Text(t('متوفر الآن على App Store و Google Play',
                          'Now on the App Store and Google Play'),
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                ],
              ),
            ),
            VisitorCounterBadge(isEnglish: _isEnglish, onLight: true),
          ],
        ),
        const SizedBox(height: 26),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          alignment: stacked ? WrapAlignment.center : WrapAlignment.start,
          children: [
            Text(t('نظّم ', 'Organize '), style: h1Style),
            SizedBox(
              height: h1 * 1.3,
              child: RotatingWords(
                words: _isEnglish
                    ? const ['your tasks', 'your prayers', 'your adhkar', 'your spending']
                    : const ['مهامك', 'صلاتك', 'أذكارك', 'مصاريفك'],
                colors: const [
                  SiteColors.teal,
                  SiteColors.violet,
                  SiteColors.coral,
                  SiteColors.green,
                ],
                style: h1Style,
              ),
            ),
          ],
        ),
        Text(t('في تطبيق واحد ذكي', 'in one smart app'), textAlign: align, style: h1Style),
        const SizedBox(height: 20),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Text(
            t('مهامك، صلاتك، أذكارك ومصاريفك — كلها في مكان واحد، بتصميم عربي أنيق وسريع. صُمّم وطُوّر بالكامل على يد مطوّر مستقل برؤية واضحة.',
                'Your tasks, prayers, adhkar and spending, all in one place, fast and beautifully designed. Designed and built end to end by an independent developer.'),
            textAlign: align,
            style: const TextStyle(fontSize: 19, height: 1.85, color: SiteColors.muted),
          ),
        ),
        const SizedBox(height: 34),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          alignment: stacked ? WrapAlignment.center : WrapAlignment.start,
          children: [
            StoreButton(apple: true, isEnglish: _isEnglish),
            StoreButton(apple: false, isEnglish: _isEnglish),
            OutlinedButton.icon(
              onPressed: () => _scrollTo(_downloadKey),
              icon: const Icon(Icons.qr_code_2_rounded, size: 22),
              label: Text(t('امسح QR', 'Scan QR'),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, fontFamily: 'Tajawal')),
              style: OutlinedButton.styleFrom(
                foregroundColor: SiteColors.ink,
                side: const BorderSide(color: Color(0xFF9CCFDD), width: 1.5),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        const TypingTerminal(command: 'flutter build --release ios android'),
      ],
    );

    final visual = SizedBox(
      width: math.min(440, w - 40),
      child: const FittedBox(child: _HeroPhone()),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(isMobile ? 20 : 40, isMobile ? 48 : 80, isMobile ? 20 : 40, 60),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: stacked
              ? Column(children: [text, const SizedBox(height: 50), visual])
              : Row(
                  children: [
                    Expanded(child: text),
                    const SizedBox(width: 48),
                    visual,
                  ],
                ),
        ),
      ),
    );
  }

  // ── Marquee strip ───────────────────────────────────────────
  Widget _buildMarquee() {
    const stars = [SiteColors.blobTeal, Color(0xFFFFB49E), SiteColors.blobViolet];
    final items = [
      t('منظمك الذكي', 'Smart Organizer'),
      'My School',
      'Tactico',
      'ProCraft',
      'HR System',
      'Flutter · Supabase · iOS · Android · Web · Windows',
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Transform.rotate(
        angle: -1.2 * math.pi / 180,
        child: Container(
          height: 58,
          color: SiteColors.ink,
          alignment: Alignment.center,
          child: Marquee(
            gap: 28,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                Text(items[i],
                    style: const TextStyle(
                        color: Color(0xFFE6F7FB), fontWeight: FontWeight.w800, fontSize: 18)),
                Text('✦', style: TextStyle(color: stars[i % 3], fontSize: 16)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ── Features ────────────────────────────────────────────────
  Widget _buildFeatures(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < kMobileBreakpoint;
    final features = [
      (Icons.checklist_rounded, SiteColors.teal, const Color(0xFFE3F6FB),
          t('المهام والمواعيد', 'Tasks & appointments'),
          t('مهام والتزامات متكررة مع تذكيرات، ومواعيد بالتاريخ الهجري والميلادي.',
              'Tasks and recurring commitments with reminders, and appointments in Hijri and Gregorian dates.')),
      (Icons.mosque_rounded, SiteColors.violet, const Color(0xFFEEECFF),
          t('الصلاة والقبلة', 'Prayer & Qibla'),
          t('مواقيت الصلاة وبوصلة القبلة، ومنبّه للفجر مرتبط بوقت الصلاة.',
              'Prayer times, a Qibla compass, and a Fajr alarm tied to the prayer time.')),
      (Icons.auto_stories_rounded, SiteColors.coral, const Color(0xFFFFEDE7),
          t('الأذكار والمصحف', 'Adhkar & Quran'),
          t('أذكار الصباح والمساء والنوم مع المسبحة، والمصحف كاملاً مع خطة ختمة.',
              'Morning, evening and sleep adhkar with a tasbih, and the full Quran with a khatma plan.')),
      (Icons.account_balance_wallet_rounded, SiteColors.green, const Color(0xFFE2F7EF),
          t('المصاريف والملاحظات', 'Spending & notes'),
          t('سجّل مصاريفك وديونك، واحفظ ملاحظاتك مشفّرة ومقفلة بـ Face ID.',
              'Track spending and debts, and keep notes encrypted and locked with Face ID.')),
    ];
    final extras = [
      t('عربي · English · Français', 'Arabic · English · French'),
      t('الإدخال بالصوت', 'Voice input'),
      t('الوضع الداكن', 'Dark mode'),
      t('بياناتك تبقى على جهازك', 'Your data stays on your device'),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(isMobile ? 20 : 40, isMobile ? 60 : 90, isMobile ? 20 : 40, 70),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              _eyebrow(t('المميزات', 'Features')),
              const SizedBox(height: 10),
              _title(t('يومك كامل، في تطبيق واحد', 'Your whole day, in one app'), isMobile),
              const SizedBox(height: 12),
              _subtitle(t('أدوات تحتاجها كل يوم، بتجربة واحدة متناسقة',
                  'The tools you need every day, in one consistent experience')),
              const SizedBox(height: 52),
              LayoutBuilder(builder: (context, c) {
                final cols = c.maxWidth > 1000 ? 4 : (c.maxWidth > 560 ? 2 : 1);
                final cardW = (c.maxWidth - (cols - 1) * 20) / cols;
                return Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  children: [
                    for (final f in features)
                      SizedBox(
                        width: cardW,
                        child: HoverLift(
                          builder: (hover) => AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.all(28),
                            // Equal heights only when cards sit side by side.
                            constraints: BoxConstraints(minHeight: cols > 1 ? 250 : 0),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(
                                  color: hover ? f.$2.withValues(alpha: 0.4) : SiteColors.lineSoft),
                              boxShadow: SiteColors.cardShadow(hover ? 0.14 : 0.07),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                      color: f.$3, borderRadius: BorderRadius.circular(18)),
                                  child: Icon(f.$1, color: f.$2, size: 28),
                                ),
                                const SizedBox(height: 20),
                                Text(f.$4,
                                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                                const SizedBox(height: 8),
                                Text(f.$5,
                                    style: const TextStyle(
                                        fontSize: 15.5, height: 1.75, color: SiteColors.muted)),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }),
              const SizedBox(height: 28),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  for (final e in extras)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: SiteColors.lineSoft),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_rounded, size: 16, color: SiteColors.green),
                          const SizedBox(width: 8),
                          Text(e, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Screenshots ─────────────────────────────────────────────
  Widget _buildScreenshots(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < kMobileBreakpoint;
    final shots = [
      ('assets/store/tasks.jpg', t('المهام', 'Tasks'), SiteColors.teal, 200.0, 0.0),
      ('assets/store/notes.jpg', t('الملاحظات', 'Notes'), SiteColors.coral, 215.0, 0.35),
      ('assets/store/home.jpg', t('الرئيسية', 'Home'), SiteColors.violet, 250.0, 0.7),
      ('assets/store/adhkar.jpg', t('الأذكار', 'Adhkar'), SiteColors.green, 215.0, 0.2),
      ('assets/store/mushaf.jpg', t('المصحف والختمة', 'Quran & khatma'), SiteColors.gold, 200.0, 0.55),
    ];
    final phones = [
      for (final s in shots)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13),
          child: Floating(
            amplitude: 12,
            period: Duration(milliseconds: 6000 + (s.$5 * 1500).round()),
            phase: s.$5,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PhoneFrame(asset: s.$1, width: s.$4),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: SiteColors.lineSoft),
                    boxShadow: SiteColors.cardShadow(0.06),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: s.$3)),
                      const SizedBox(width: 8),
                      Text(s.$2, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    ];

    return Padding(
      padding: EdgeInsets.only(top: 30, bottom: isMobile ? 60 : 90),
      child: Column(
        children: [
          _eyebrow(t('من داخل التطبيق', 'Inside the app')),
          const SizedBox(height: 10),
          _title(t('واجهات التطبيق', 'App screens'), isMobile),
          const SizedBox(height: 12),
          _subtitle(t('نفس الشاشات التي تراها في App Store و Google Play',
              'The same screens you see on the App Store and Google Play')),
          const SizedBox(height: 50),
          if (w >= 1260)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: phones,
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: phones),
            ),
        ],
      ),
    );
  }

  // ── Dark rounded panel for the demo + waitlist widgets ─────
  Widget _darkPanel(BuildContext context, Widget child) {
    final isMobile = MediaQuery.of(context).size.width < kMobileBreakpoint;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 40, vertical: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.bgDark,
              borderRadius: BorderRadius.circular(isMobile ? 28 : 40),
              boxShadow: SiteColors.cardShadow(0.18),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  // ── Developer vision + private apps ─────────────────────────
  Widget _buildDeveloper(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < kMobileBreakpoint;
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t('رؤية المطوّر', "The developer's vision"),
            style: const TextStyle(
                color: SiteColors.blobTeal, fontWeight: FontWeight.w800, letterSpacing: 1)),
        const SizedBox(height: 12),
        Text.rich(
          TextSpan(children: [
            TextSpan(text: t('من الفكرة إلى المتجر،\n', 'From idea to store,\n')),
            TextSpan(
                text: t('بيد واحدة.', 'by one hand.'),
                style: const TextStyle(color: Color(0xFFFFB49E))),
          ]),
          style: TextStyle(
              fontSize: isMobile ? 34 : 46,
              fontWeight: FontWeight.w900,
              height: 1.25,
              color: Colors.white),
        ),
      ],
    );
    final blurb = Text(
      t('أصمّم وأبرمج وأنشر تطبيقات كاملة لأندرويد والآيفون والويب و Windows. منظمك الذكي هو أحدها — وهذه بعض المشاريع الأخرى.',
          'I design, build and ship complete apps for Android, iPhone, the web and Windows. Smart Organizer is one of them; here are some others.'),
      style: const TextStyle(fontSize: 18, height: 1.9, color: SiteColors.onDarkMuted),
    );

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 70),
      color: SiteColors.ink,
      padding: EdgeInsets.fromLTRB(isMobile ? 20 : 40, isMobile ? 70 : 100, isMobile ? 20 : 40, 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RevealOnScroll(
                child: w < 900
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [heading, const SizedBox(height: 20), blurb])
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(child: heading),
                          const SizedBox(width: 48),
                          Expanded(child: blurb),
                        ],
                      ),
              ),
              const SizedBox(height: 52),
              LayoutBuilder(builder: (context, c) {
                final cols = c.maxWidth > 1000 ? 4 : (c.maxWidth > 560 ? 2 : 1);
                final cardW = (c.maxWidth - (cols - 1) * 18) / cols;
                return Wrap(
                  spacing: 18,
                  runSpacing: 18,
                  children: [
                    for (var i = 0; i < _privateApps.length; i++)
                      SizedBox(
                        width: cardW,
                        child: RevealOnScroll(
                          delay: Duration(milliseconds: 90 * i),
                          child: _privateAppCard(context, _privateApps[i]),
                        ),
                      ),
                  ],
                );
              }),
              const SizedBox(height: 40),
              const Center(child: HiddenMoonIcon()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _privateAppCard(BuildContext context, _PrivateApp a) {
    void open() => a.verifyUrl != null
        ? _showServerCodeDialog(context, a.verifyUrl!)
        : _showPasscodeDialog(context, a.url, a.code);
    return HoverLift(
      onTap: open,
      builder: (hover) => AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 250,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: hover ? 0.1 : 0.06),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
              color: hover ? a.color.withValues(alpha: 0.6) : Colors.white.withValues(alpha: 0.12)),
        ),
        // The button is pinned to the bottom (Spacer), so all four cards'
        // buttons line up whatever the description's length.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration:
                      BoxDecoration(color: a.color, borderRadius: BorderRadius.circular(14)),
                  child: Text(a.initial,
                      style: const TextStyle(
                          color: SiteColors.ink, fontWeight: FontWeight.w900, fontSize: 20)),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: Text(a.platform,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w800, color: SiteColors.onDarkMuted)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(a.name,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                    fontSize: 21, fontWeight: FontWeight.w900, color: Colors.white)),
            const SizedBox(height: 6),
            Text(t(a.descAr, a.descEn),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: SiteColors.onDarkMuted, fontSize: 15, height: 1.6)),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: open,
                icon: const Icon(Icons.lock_outline_rounded, size: 16),
                label: Text(t('وصول خاص — أدخل الرمز', 'Private — enter code'),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontFamily: 'Tajawal')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Support ─────────────────────────────────────────────────
  Widget _buildSupport(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < kMobileBreakpoint;
    Widget card(IconData icon, String title, String sub, Color color, String url) => HoverLift(
          onTap: () => _launch(url),
          builder: (hover) => AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 280,
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: hover ? color.withValues(alpha: 0.4) : SiteColors.lineSoft),
              boxShadow: SiteColors.cardShadow(hover ? 0.14 : 0.07),
            ),
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(18)),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(height: 16),
                Text(title, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: color)),
                const SizedBox(height: 6),
                Text(sub,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(color: SiteColors.muted, fontSize: 15)),
              ],
            ),
          ),
        );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: isMobile ? 60 : 90),
      child: Column(
        children: [
          _title(t('نحن هنا لمساعدتك', "We're here to help"), isMobile),
          const SizedBox(height: 12),
          _subtitle(t('فريقنا جاهز للرد على استفساراتك في أي وقت',
              'Our team is ready to answer your questions anytime')),
          const SizedBox(height: 40),
          Wrap(
            spacing: 18,
            runSpacing: 18,
            alignment: WrapAlignment.center,
            children: [
              card(Icons.chat_rounded, t('واتساب', 'WhatsApp'), '+966 50 015 0309',
                  SiteColors.greenDeep, 'https://wa.me/966500150309'),
              card(Icons.email_rounded, t('البريد الإلكتروني', 'Email'), 'yasserbousfiha@gmail.com',
                  SiteColors.tealDeep, 'mailto:yasserbousfiha@gmail.com'),
            ],
          ),
        ],
      ),
    );
  }

  // ── Footer ──────────────────────────────────────────────────
  Widget _buildFooter(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < kMobileBreakpoint;
    final links = Wrap(
      spacing: 4,
      alignment: WrapAlignment.center,
      children: [
        _navLink(t('المميزات', 'Features'), () => _scrollTo(_featuresKey)),
        _navLink(t('التحميل', 'Download'), () => _scrollTo(_downloadKey)),
        _navLink(t('المطوّر', 'Developer'), () => _scrollTo(_devKey)),
        _navLink(t('الدعم', 'Support'), () => _scrollTo(_supportKey)),
      ],
    );
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: Image.asset('assets/logo.jpg', width: 32, height: 32, fit: BoxFit.cover),
        ),
        const SizedBox(width: 10),
        Text(t('منظمك الذكي', 'Smart Organizer'),
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
      ],
    );
    final copy = Text(
      t('جميع الحقوق محفوظة By YASSER BOUSFIHA © 2026',
          'All rights reserved By YASSER BOUSFIHA © 2026'),
      textAlign: TextAlign.center,
      style: const TextStyle(color: SiteColors.muted, fontSize: 14),
    );
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 40),
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 48, vertical: 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: SiteColors.line)),
      ),
      child: isMobile
          ? Column(children: [brand, const SizedBox(height: 12), links, const SizedBox(height: 12), copy])
          : Row(children: [brand, Expanded(child: links), copy]),
    );
  }

  // ── Section text helpers ────────────────────────────────────
  Widget _eyebrow(String s) => Text(s,
      textAlign: TextAlign.center,
      style: const TextStyle(
          color: SiteColors.tealDeep, fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 1));

  Widget _title(String s, bool isMobile) => Text(s,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: isMobile ? 32 : 44, fontWeight: FontWeight.w900, height: 1.3));

  Widget _subtitle(String s) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(s,
            textAlign: TextAlign.center,
            style: const TextStyle(color: SiteColors.muted, fontSize: 18, height: 1.6)),
      );

  // ── Access-code dialogs (private apps) ──────────────────────
  Widget _codeField(TextEditingController c, {VoidCallback? onSubmit, bool autofocus = false}) =>
      TextField(
        controller: c,
        obscureText: true,
        autofocus: autofocus,
        onSubmitted: onSubmit == null ? null : (_) => onSubmit(),
        style: const TextStyle(color: SiteColors.ink),
        cursorColor: SiteColors.teal,
        decoration: InputDecoration(
          labelText: t('رمز الدخول', 'Access code'),
          labelStyle: const TextStyle(color: SiteColors.muted),
          hintText: t('أدخل الرمز هنا', 'Enter code here'),
          hintStyle: TextStyle(color: SiteColors.ink.withValues(alpha: 0.35)),
          filled: true,
          fillColor: SiteColors.soft,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: SiteColors.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: SiteColors.teal, width: 1.5),
          ),
        ),
      );

  Widget _codeDialog({
    required BuildContext ctx,
    required TextEditingController controller,
    required VoidCallback? onSubmit,
    required bool busy,
    String? error,
  }) {
    return Directionality(
      textDirection: _isEnglish ? TextDirection.ltr : TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(t('وصول مقيّد', 'Restricted access'),
            style: const TextStyle(
                fontFamily: 'Tajawal', fontWeight: FontWeight.w900, fontSize: 21, color: SiteColors.ink)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t('الرجاء إدخال رمز الدخول الخاص بك للمتابعة وفتح الرابط.',
                    'Please enter your access code to continue and open the link.'),
                style: const TextStyle(color: SiteColors.muted, fontSize: 14.5, fontFamily: 'Tajawal')),
            const SizedBox(height: 18),
            _codeField(controller, onSubmit: onSubmit, autofocus: true),
            if (error != null) ...[
              const SizedBox(height: 10),
              Text(error, style: TextStyle(color: Colors.red.shade700, fontSize: 13.5)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t('إلغاء', 'Cancel'), style: const TextStyle(color: SiteColors.muted)),
          ),
          FilledButton(
            onPressed: busy ? null : onSubmit,
            style: FilledButton.styleFrom(
              backgroundColor: SiteColors.ink,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(busy ? t('جارٍ التحقق...', 'Verifying...') : t('تحقق وافتح', 'Verify & open')),
          ),
        ],
      ),
    );
  }

  Future<void> _showPasscodeDialog(BuildContext context, String url, String correctCode) {
    final c = TextEditingController();
    String? error;
    return showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) {
          void submit() {
            if (c.text == correctCode) {
              Navigator.pop(ctx);
              _launch(url);
            } else {
              setSt(() => error = t('رمز الدخول غير صحيح!', 'Incorrect access code!'));
            }
          }

          return _codeDialog(ctx: ctx, controller: c, onSubmit: submit, busy: false, error: error);
        },
      ),
    );
  }

  // The code is checked by the `installer-download` function, which only
  // then returns a 2-minute signed link to the private installer.
  Future<void> _showServerCodeDialog(BuildContext context, String verifyUrl) {
    final c = TextEditingController();
    String? error;
    bool busy = false;
    return showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) {
          Future<void> submit() async {
            if (busy || c.text.isEmpty) return;
            setSt(() {
              busy = true;
              error = null;
            });
            try {
              final resp = await http.post(
                Uri.parse(verifyUrl),
                headers: {
                  'Content-Type': 'application/json',
                  'apikey': PortalConfig.anonKey,
                  'Authorization': 'Bearer ${PortalConfig.anonKey}',
                },
                body: jsonEncode({'password': c.text}),
              );
              final body = jsonDecode(resp.body) as Map<String, dynamic>;
              if (resp.statusCode == 200 && body['url'] is String) {
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(t('بدأ التحميل', 'Download started')),
                    behavior: SnackBarBehavior.floating,
                  ));
                }
                // Same-tab navigation to an attachment link downloads the file.
                html.window.location.href = body['url'] as String;
                return;
              }
              setSt(() {
                busy = false;
                error = resp.statusCode == 401
                    ? t('رمز الدخول غير صحيح!', 'Incorrect access code!')
                    : (body['error'] as String? ??
                        t('تعذّر الاتصال، حاول مجددًا', 'Connection failed, try again'));
              });
            } catch (_) {
              setSt(() {
                busy = false;
                error = t('تعذّر الاتصال، حاول مجددًا', 'Connection failed, try again');
              });
            }
          }

          return _codeDialog(ctx: ctx, controller: c, onSubmit: submit, busy: busy, error: error);
        },
      ),
    );
  }
}

// ── Phone frame around a store screenshot ─────────────────────
class _PhoneFrame extends StatelessWidget {
  final String asset;
  final double width;
  final double border;
  const _PhoneFrame({required this.asset, required this.width, this.border = 8});

  @override
  Widget build(BuildContext context) {
    final radius = width * 0.16;
    return Container(
      width: width,
      height: width * 1398 / 645,
      padding: EdgeInsets.all(border),
      decoration: BoxDecoration(
        color: SiteColors.appStoreBlack,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: SiteColors.ink.withValues(alpha: 0.24),
            blurRadius: 50,
            offset: const Offset(0, 26),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - border),
        child: Image.asset(asset, fit: BoxFit.cover, alignment: Alignment.topCenter),
      ),
    );
  }
}

// ── Hero visual: phone + spinning ring + floating tech chips ──
class _HeroPhone extends StatelessWidget {
  const _HeroPhone();

  Widget _chip(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: SiteColors.cardShadow(0.14),
        ),
        child: Text(label,
            textDirection: TextDirection.ltr,
            style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 14)),
      );

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return SizedBox(
      width: 440,
      height: 640,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          const Spinning(
            period: Duration(seconds: 40),
            child: SizedBox(
              width: 410,
              height: 410,
              child: CustomPaint(painter: DashedRingPainter(Color(0xFFBFE4EE))),
            ),
          ),
          const Floating(
            amplitude: 14,
            child: _PhoneFrame(asset: 'assets/store/home.jpg', width: 260, border: 10),
          ),
          Positioned(
            top: 70,
            right: 0,
            child: Floating(
              period: const Duration(seconds: 5),
              child: _chip('Flutter', SiteColors.teal),
            ),
          ),
          Positioned(
            top: 250,
            left: 0,
            child: Floating(
              period: const Duration(milliseconds: 6500),
              phase: 0.3,
              child: _chip('Supabase', SiteColors.green),
            ),
          ),
          Positioned(
            bottom: 120,
            right: 0,
            child: Floating(
              period: const Duration(milliseconds: 5500),
              phase: 0.6,
              child: _chip('iOS + Android', SiteColors.violet),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            child: Floating(
              period: const Duration(seconds: 7),
              phase: 0.15,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: SiteColors.cardShadow(0.2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SmartOrganizerQr(size: 92),
                    const SizedBox(height: 6),
                    Text(rtl ? 'امسح للتحميل' : 'Scan to download',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w800, color: SiteColors.ink)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
