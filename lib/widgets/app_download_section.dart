import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../landing/landing_fx.dart';
import '../theme/site_colors.dart';

/// One link for both stores: smartorganizer.shop/get sends an iPhone to the
/// App Store and an Android phone to Google Play.
const String kSmartOrganizerGetUrl = 'https://smartorganizer.shop/get';
const String kAppStoreUrl = 'https://apps.apple.com/app/id6843654904';
const String kGooglePlayUrl =
    'https://play.google.com/store/apps/details?id=shop.smartorganizer.app';

Future<void> openLink(String url) => launchUrl(Uri.parse(url));

/// QR code that encodes [kSmartOrganizerGetUrl].
class SmartOrganizerQr extends StatelessWidget {
  final double size;
  const SmartOrganizerQr({super.key, this.size = 220});

  @override
  Widget build(BuildContext context) {
    return QrImageView(
      data: kSmartOrganizerGetUrl,
      version: QrVersions.auto,
      size: size,
      padding: EdgeInsets.zero,
      backgroundColor: Colors.white,
      errorCorrectionLevel: QrErrorCorrectLevel.H,
      eyeStyle: const QrEyeStyle(
        eyeShape: QrEyeShape.square,
        color: SiteColors.ink,
      ),
      dataModuleStyle: const QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: SiteColors.ink,
      ),
      embeddedImage: const AssetImage('assets/logo.jpg'),
      embeddedImageStyle: QrEmbeddedImageStyle(size: Size(size * 0.2, size * 0.2)),
      semanticsLabel: 'QR: $kSmartOrganizerGetUrl',
    );
  }
}

/// App Store / Google Play button.
class StoreButton extends StatelessWidget {
  final bool apple;
  final bool isEnglish;
  const StoreButton({super.key, required this.apple, this.isEnglish = false});

  @override
  Widget build(BuildContext context) {
    final bg = apple ? SiteColors.appStoreBlack : SiteColors.tealDeep;
    final caption = apple
        ? (isEnglish ? 'Download on the' : 'حمّله من')
        : (isEnglish ? 'Get it on' : 'احصل عليه من');
    final name = apple ? 'App Store' : 'Google Play';
    return HoverLift(
      onTap: () => openLink(apple ? kAppStoreUrl : kGooglePlayUrl),
      builder: (hover) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: bg.withValues(alpha: hover ? 0.4 : 0.25),
              blurRadius: hover ? 34 : 26,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(apple ? Icons.apple : Icons.shop_rounded,
                size: 28, color: Colors.white),
            const SizedBox(width: 12),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(caption,
                    style: const TextStyle(fontSize: 11, color: Colors.white70)),
                Text(
                  name,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    fontSize: 19,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AppDownloadSection extends StatelessWidget {
  final bool isEnglish;
  const AppDownloadSection({super.key, this.isEnglish = false});

  String _t(String ar, String en) => isEnglish ? en : ar;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 700;
    final isNarrow = width < 960;

    final info = _buildInfo(isMobile);
    final qr = _buildQr(isMobile);

    return Padding(
      padding: EdgeInsets.fromLTRB(
          isMobile ? 16 : 40, 30, isMobile ? 16 : 40, isMobile ? 70 : 100),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Container(
            padding: EdgeInsets.all(isMobile ? 26 : 56),
            decoration: BoxDecoration(
              color: SiteColors.surface,
              borderRadius: BorderRadius.circular(isMobile ? 30 : 40),
              border: Border.all(color: SiteColors.line),
              boxShadow: SiteColors.cardShadow(0.12),
            ),
            child: isNarrow
                ? Column(children: [qr, const SizedBox(height: 36), info])
                : Row(
                    children: [
                      Expanded(child: info),
                      const SizedBox(width: 60),
                      qr,
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfo(bool isMobile) {
    final align = isMobile ? TextAlign.center : TextAlign.start;
    final steps = [
      (SiteColors.teal, _t('افتح الكاميرا ووجّهها نحو الرمز', 'Open your camera and point it at the code')),
      (SiteColors.violet, _t('يفتح متجر هاتفك تلقائياً', 'Your phone opens its own store')),
      (SiteColors.coral, _t('اضغط «تثبيت» وابدأ', 'Tap "Install" and start')),
    ];
    return Column(
      crossAxisAlignment:
          isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(children: [
            TextSpan(text: _t('امسح الرمز…\n', 'Scan the code…\n')),
            TextSpan(
              text: _t('والهاتف يعرف طريقه', 'your phone knows the way'),
              style: const TextStyle(color: SiteColors.teal),
            ),
          ]),
          textAlign: align,
          style: TextStyle(
            fontSize: isMobile ? 32 : 44,
            fontWeight: FontWeight.w900,
            color: SiteColors.ink,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          _t('رابط واحد لكل الأجهزة: الآيفون يفتح App Store، والأندرويد يفتح Google Play تلقائياً.',
              'One link for every phone: an iPhone opens the App Store, an Android phone opens Google Play.'),
          textAlign: align,
          style: const TextStyle(fontSize: 17.5, color: SiteColors.muted, height: 1.85),
        ),
        const SizedBox(height: 28),
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0) const SizedBox(height: 14),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: steps[i].$1,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('${i + 1}',
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
              ),
              const SizedBox(width: 14),
              Flexible(
                child: Text(steps[i].$2,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700, color: SiteColors.ink)),
              ),
            ],
          ),
        ],
        const SizedBox(height: 32),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: isMobile ? WrapAlignment.center : WrapAlignment.start,
          children: [
            StoreButton(apple: true, isEnglish: isEnglish),
            StoreButton(apple: false, isEnglish: isEnglish),
            _CopyLinkButton(isEnglish: isEnglish),
          ],
        ),
      ],
    );
  }

  Widget _buildQr(bool isMobile) {
    final frame = isMobile ? 250.0 : 300.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SpinningGradientFrame(
          size: frame,
          child: SmartOrganizerQr(size: frame - 56),
        ),
        const SizedBox(height: 14),
        const Text(
          'smartorganizer.shop/get',
          textDirection: TextDirection.ltr,
          style: TextStyle(
            color: SiteColors.tealDeep,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}

class _CopyLinkButton extends StatefulWidget {
  final bool isEnglish;
  const _CopyLinkButton({required this.isEnglish});

  @override
  State<_CopyLinkButton> createState() => _CopyLinkButtonState();
}

class _CopyLinkButtonState extends State<_CopyLinkButton> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(const ClipboardData(text: kSmartOrganizerGetUrl));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    final color = _copied ? SiteColors.greenDeep : SiteColors.ink;
    return OutlinedButton.icon(
      onPressed: _copy,
      icon: Icon(_copied ? Icons.check_rounded : Icons.link_rounded, size: 20),
      label: Text(
        _copied
            ? (widget.isEnglish ? 'Link copied' : 'تم نسخ الرابط')
            : (widget.isEnglish ? 'Copy link' : 'نسخ الرابط'),
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, fontFamily: 'Tajawal'),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        backgroundColor: const Color(0xFFF1FAFC),
        side: const BorderSide(color: Color(0xFFCDEBF3)),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
