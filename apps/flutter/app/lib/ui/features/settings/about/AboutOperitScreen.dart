// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:operit2/l10n/generated/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common/OperitLogoMark.dart';
import '../../../theme/OperitGlassSurface.dart';
import '../../../../core/application/OperitBuildIdentity.dart';
import '../../../../core/update/AppUpdateController.dart';
import '../../../../core/update/AppUpdateModels.dart';
import '../../update/AppUpdateBadge.dart';
import '../../update/AppUpdateDialog.dart';

final Uri _projectUri = Uri.parse('https://github.com/042xianqi/OP2-Upstream');
final Uri _documentationUri = Uri.parse(
  'https://github.com/042xianqi/OP2-Upstream#readme',
);
final Uri _contactUri = Uri.parse('mailto:aaswordsman@foxmail.com');

class AboutOperitScreen extends StatelessWidget {
  const AboutOperitScreen({super.key});

  /// Builds the Operit2 project information screen.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final updates = AppUpdateScope.maybeOf(context) ?? AppUpdateController.instance;
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 720,
                minHeight: constraints.maxHeight - 40,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _AboutHeader(),
                  SizedBox(height: 24),
                  if (updates.enabled) ...[
                    _AboutSection(title: l10n.aboutUpdateSection, child: _AboutUpdateAction()),
                    SizedBox(height: 12),
                  ],
                  const _AboutSection(
                    title: 'KAIYANG \u66f4\u65b0\u65e5\u5fd7',
                    child: _KaiyangChangelog(),
                  ),
                  const SizedBox(height: 12),
                  _AboutSection(
                    title: operitAppDisplayName,
                    child: Text(
                      l10n.aboutAppDescription,
                    ),
                  ),
                  SizedBox(height: 12),
                  _ProjectLinksSection(),
                  SizedBox(height: 12),
                  _SupportSection(),
                  SizedBox(height: 24),
                  _CopyrightNotice(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AboutHeader extends StatefulWidget {
  /// Creates the application identity header.
  const _AboutHeader();

  /// Creates the state that reads installed application metadata.
  @override
  State<_AboutHeader> createState() => _AboutHeaderState();
}

class _AboutHeaderState extends State<_AboutHeader> {
  late final Future<String> _appVersion;

  /// Starts one metadata read for this header instance.
  @override
  void initState() {
    super.initState();
    _appVersion = _readAppVersion();
  }

  /// Reads the version and build number from the installed application package.
  Future<String> _readAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (packageInfo.version.trim().isEmpty ||
        packageInfo.buildNumber.trim().isEmpty) {
      throw StateError('Application package version or build number is empty.');
    }
    return '${packageInfo.version}+${packageInfo.buildNumber}';
  }

  /// Builds the application identity header.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: OperitLogoMark(size: 76, color: colorScheme.primary),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          operitAppDisplayName,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        FutureBuilder<String>(
          future: _appVersion,
          builder: (context, snapshot) {
            final style = Theme.of(context).textTheme.bodyMedium;
            if (snapshot.hasError) {
              return Text(
                l10n.aboutReadVersionFailed(snapshot.error.toString()),
                style: style?.copyWith(color: colorScheme.error),
                textAlign: TextAlign.center,
              );
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return Text(
                l10n.aboutReadingVersion,
                style: style?.copyWith(color: colorScheme.onSurfaceVariant),
              );
            }
            return Column(
              children: <Widget>[
                Text(
                  l10n.aboutVersion(snapshot.requireData),
                  style: style?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
                const _KaiyangBadge(),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Renders the KAIYANG build signature beneath the version line.
class _KaiyangBadge extends StatefulWidget {
  /// Creates the fork attribution plate shown under the version line.
  const _KaiyangBadge();

  @override
  State<_KaiyangBadge> createState() => _KaiyangBadgeState();
}

class _KaiyangBadgeState extends State<_KaiyangBadge>
    with SingleTickerProviderStateMixin {
  /// Brand wordmark shown on the plate.
  static const String _brand = 'KAIYANG';
  /// Build flavour line under the wordmark.
  static const String _tagline = 'CUSTOM BUILD';

  /// Laps travelled by the border comet before the hue cycle repeats.
  static const int _lapsPerCycle = 12;
  /// One revolution takes 3.2s, so a full hue cycle lasts 38.4s.
  static const Duration _cyclePeriod = Duration(milliseconds: 38400);
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController.unbounded(vsync: this)
      ..repeat(
        min: 0.0,
        max: _lapsPerCycle.toDouble(),
        period: _cyclePeriod,
      );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final glow = colorScheme.primary.withValues(alpha: isDark ? 0.28 : 0.16);

    // IntrinsicWidth keeps the plate exactly as wide as its content. Without
    // it the Stack would take the full row width, which pushed the painted
    // border away from the visible card and made the badge look off centre.
    return Center(
      child: IntrinsicWidth(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: <BoxShadow>[
              BoxShadow(color: glow, blurRadius: 20, offset: const Offset(0, 6)),
            ],
          ),
          child: Stack(
            children: <Widget>[
              _buildPlate(context, colorScheme, isDark),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (BuildContext context, Widget? child) {
                      return CustomPaint(
                        painter: _KaiyangBorderGlowPainter(
                          laps: _controller.value,
                          lapCount: _lapsPerCycle,
                          isDark: isDark,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Visible card behind the glow; sizing comes from this child alone.
  Widget _buildPlate(BuildContext context, ColorScheme colorScheme, bool isDark) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color.alphaBlend(
              colorScheme.primary.withValues(alpha: isDark ? 0.22 : 0.10),
              colorScheme.surface,
            ),
            Color.alphaBlend(
              colorScheme.tertiary.withValues(alpha: isDark ? 0.22 : 0.10),
              colorScheme.surface,
            ),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(Icons.auto_awesome, size: 18, color: colorScheme.primary),
              const SizedBox(width: 10),
              Text(
                _brand,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 5.0,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _hairline(colorScheme, false),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  _tagline,
                  style: textTheme.labelSmall?.copyWith(
                    letterSpacing: 3.0,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              _hairline(colorScheme, true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _hairline(ColorScheme colorScheme, bool reversed) {
    final faded = colorScheme.primary.withValues(alpha: 0.0);
    final solid = colorScheme.primary.withValues(alpha: 0.55);
    return Container(
      width: 26,
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: reversed ? <Color>[solid, faded] : <Color>[faded, solid],
        ),
      ),
    );
  }
}

/// Paints a comet that laps the plate border.
///
/// Every revolution advances the base hue by 360/lapCount degrees, so it cycles
/// through the whole colour wheel; the tail also carries its own gradient, so
/// the colour keeps drifting part way round a single lap. Segments are wrapped
/// around the seam at the path origin instead of being clipped, which keeps the
/// comet intact while it crosses the starting point.
class _KaiyangBorderGlowPainter extends CustomPainter {
  const _KaiyangBorderGlowPainter({
    required this.laps,
    required this.lapCount,
    required this.isDark,
  });

  /// Continuous revolution counter; the fractional part is the lap position.
  final double laps;

  /// Revolutions needed to traverse the whole hue circle.
  final int lapCount;

  /// Whether the surrounding surface is dark, used for the guide ring tint.
  final bool isDark;

  /// Number of segments the comet tail is split into.
  static const int _tailSteps = 32;

  /// Hue travel across the tail, in degrees.
  static const double _tailHueSpread = 40.0;

  /// Share of the perimeter occupied by the comet tail.
  static const double _tailShare = 0.34;

  /// Corner radius, matched to the plate decoration.
  static const double _radius = 16.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) {
      return;
    }
    final rrect = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.75),
      const Radius.circular(_radius),
    );
    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics();
    if (metrics.isEmpty) {
      return;
    }
    final metric = metrics.first;
    final double total = metric.length;
    if (total <= 0) {
      return;
    }

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.05),
    );

    final double huePerLap = lapCount <= 0 ? 0.0 : 360.0 / lapCount;
    final double baseHue = (laps * huePerLap) % 360.0;
    final double head = (laps % 1.0) * total;
    final double tailLength = total * _tailShare;
    final double segLength = tailLength / _tailSteps;

    for (int i = 0; i < _tailSteps; i++) {
      final double t = i / (_tailSteps - 1);
      final double fade = t * t;
      final double hue = (baseHue + t * _tailHueSpread) % 360.0;
      final Color color = HSVColor.fromAHSV(1.0, hue, 0.82, 1.0).toColor();

      final Paint segPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.0 + 3.2 * fade
        ..color = color.withValues(alpha: 0.25 + 0.75 * fade);
      if (fade > 0.12) {
        segPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);
      }

      final double raw = head - tailLength + segLength * i;
      _drawWrapped(canvas, metric, total, raw, raw + segLength * 1.6, segPaint);
    }

    final tip = metric.getTangentForOffset(head.clamp(0.0, total));
    if (tip != null) {
      final Color headColor = HSVColor.fromAHSV(
        1.0,
        baseHue,
        0.50,
        1.0,
      ).toColor();
      canvas.drawCircle(
        tip.position,
        3.6,
        Paint()
          ..color = headColor.withValues(alpha: 0.70)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5),
      );
      canvas.drawCircle(
        tip.position,
        1.4,
        Paint()..color = Colors.white.withValues(alpha: 0.92),
      );
    }
  }

  /// Draws one comet segment, splitting it across the seam at the path origin
  /// so the tail never gets clipped while rounding the start corner.
  void _drawWrapped(
    Canvas canvas,
    ui.PathMetric metric,
    double total,
    double from,
    double to,
    Paint paint,
  ) {
    double a = from;
    double b = to;
    if (b - a >= total) {
      b = a + total;
    }
    if (a < 0) {
      _drawPiece(canvas, metric, b, a + total, paint);
      _drawPiece(canvas, metric, 0, total, paint, limitEnd: b);
      return;
    }
    if (b > total) {
      _drawPiece(canvas, metric, a, total, paint);
      _drawPiece(canvas, metric, 0, b - total, paint);
      return;
    }
    _drawPiece(canvas, metric, a, b, paint);
  }

  /// Strokes a straight approximation between two clamped arc offsets.
  void _drawPiece(
    Canvas canvas,
    ui.PathMetric metric,
    double from,
    double to,
    Paint paint, {
    double? limitEnd,
  }) {
    final double a = from.clamp(0.0, metric.length);
    final double bRaw = to.clamp(0.0, metric.length);
    final double b = limitEnd == null ? bRaw : bRaw.clamp(0.0, limitEnd);
    if (b - a <= 0.05) {
      return;
    }
    final start = metric.getTangentForOffset(a);
    final end = metric.getTangentForOffset(b);
    if (start == null || end == null) {
      return;
    }
    canvas.drawLine(start.position, end.position, paint);
  }

  @override
  bool shouldRepaint(_KaiyangBorderGlowPainter oldDelegate) {
    return oldDelegate.laps != laps ||
        oldDelegate.lapCount != lapCount ||
        oldDelegate.isDark != isDark;
  }
}

/// Presents update discovery and progress as an ordinary settings row.
class _AboutUpdateAction extends StatelessWidget {
  /// Creates the About-page update entry.
  const _AboutUpdateAction();

  /// Checks explicitly when needed and opens the shared update flow.
  Future<void> _openUpdates(
    BuildContext context,
    AppUpdateController controller,
  ) async {
    if (!controller.visible) await controller.check(force: true);
    if (!context.mounted) return;
  final l10n = AppLocalizations.of(context)!;
    if (controller.visible) {
      await showAppUpdateDialog(context, controller: controller);
    } else if (controller.error == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.aboutUpToDate)));
    }
  }

  /// Uses the same controller and dialog as the sidebar logo.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller =
        AppUpdateScope.maybeOf(context) ?? AppUpdateController.instance;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final colors = Theme.of(context).colorScheme;
        final checking = controller.phase == AppUpdatePhase.checking;
        final subtitle = checking
            ? l10n.aboutCheckingUpdates
            : controller.visible
            ? controller.busy
                  ? l10n.aboutUpdatingTo(controller.release!.version)
                  : l10n.appUpdateAvailableVersion(controller.release!.version)
            : controller.error != null
            ? l10n.aboutRetryCheck
            : l10n.aboutCheckHint;
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.system_update_alt, color: colors.primary),
          title: Text(l10n.extensionsCheckUpdates),
          subtitle: Text(subtitle),
          trailing: checking
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
          onTap: checking ? null : () => _openUpdates(context, controller),
        );
      },
    );
  }
}

class _ProjectLinksSection extends StatelessWidget {
  const _ProjectLinksSection();

  /// Builds the project and license actions.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _AboutSection(
      title: l10n.aboutProject,
      child: Column(
        children: <Widget>[
          _AboutActionRow(
            icon: Icons.code_outlined,
            title: l10n.aboutSource,
            subtitle: 'github.com/042xianqi/OP2-Upstream',
            onTap: () => _launchExternalUri(context, _projectUri),
          ),
          const Divider(height: 1),
          _AboutActionRow(
            icon: Icons.menu_book_outlined,
            title: l10n.aboutDocs,
            subtitle: l10n.aboutDocsSubtitle,
            onTap: () => _launchExternalUri(context, _documentationUri),
          ),
          const Divider(height: 1),
          _AboutActionRow(
            icon: Icons.description_outlined,
            title: l10n.aboutLicenses,
            subtitle: l10n.aboutLicenseSubtitle,
            onTap: () => _showOpenSourceLicenses(context),
          ),
        ],
      ),
    );
  }
}

class _SupportSection extends StatelessWidget {
  const _SupportSection();

  /// Builds the maintainer contact action.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _AboutSection(
      title: l10n.aboutContact,
      child: _AboutActionRow(
        icon: Icons.alternate_email_outlined,
        title: l10n.aboutDeveloper,
        subtitle: 'aaswordsman@foxmail.com',
        onTap: () => _launchExternalUri(context, _contactUri),
      ),
    );
  }
}

class _CopyrightNotice extends StatelessWidget {
  const _CopyrightNotice();

  /// Builds the project copyright notice.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Text(
      l10n.aboutCopyright,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection({required this.title, required this.child});

  final String title;
  final Widget child;

  /// Builds one grouped area of the about screen.
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return OperitGlassSurface(
      color: colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(
        color: colorScheme.outlineVariant.withValues(alpha: 0.18),
      ),
      material: true,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class _AboutActionRow extends StatelessWidget {
  const _AboutActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Future<void> Function() onTap;

  /// Builds one external about-page action.
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.open_in_new_outlined, size: 20),
      onTap: onTap,
    );
  }
}

class _OpenSourceComponent {
  const _OpenSourceComponent({
    required this.name,
    required this.license,
    required this.description,
  });

  final String name;
  final String license;
  final String description;
}

const List<_OpenSourceComponent> _openSourceComponents = <_OpenSourceComponent>[
  _OpenSourceComponent(
    name: 'Operit2',
    license: 'AGPL-3.0',
    description: 'AI workspace application and runtime.',
  ),
  _OpenSourceComponent(
    name: 'Flutter',
    license: 'BSD-3-Clause',
    description: 'Cross-platform application framework.',
  ),
  _OpenSourceComponent(
    name: 'xterm',
    license: 'MIT',
    description: 'Embedded terminal widget.',
  ),
  _OpenSourceComponent(
    name: 'flutter_math_fork',
    license: 'Apache-2.0',
    description: 'LaTeX and mathematical expression rendering.',
  ),
  _OpenSourceComponent(
    name: 'liquid_glass_widgets',
    license: 'MIT',
    description: 'Glass surface widgets used by the app theme.',
  ),
  _OpenSourceComponent(
    name: 'webview_all',
    license: 'MIT',
    description: 'Cross-platform WebView integration.',
  ),
];

/// Opens an external URI using the platform handler.
///
/// When no activity can handle the URI (for example no browser or mail app),
/// copies the address to the clipboard and notifies the user instead of
/// surfacing an unhandled platform exception.
Future<void> _launchExternalUri(BuildContext context, Uri uri) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) {
      throw StateError('Unable to open $uri');
    }
  } catch (_) {
    await Clipboard.setData(ClipboardData(text: uri.toString()));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.aboutLinkCopied(uri.toString()))),
      );
    }
  }
}

/// Opens the bundled component license list.
Future<void> _showOpenSourceLicenses(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(l10n.aboutLicenses),
        content: SizedBox(
          width: 520,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: _openSourceComponents.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final component = _openSourceComponents[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(component.name),
                subtitle: Text(component.description),
                trailing: Text(
                  component.license,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            },
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
        ],
      );
    },
  );
}

/// Version history owned by this fork; never mirrors upstream release notes.
class _KaiyangChangelog extends StatelessWidget {
  const _KaiyangChangelog();

  /// Newest first. Keep one entry per shipped KAIYANG build.
  static const List<({String version, String date, List<String> items})> _entries =
      <({String version, String date, List<String> items})>[
    (
      version: '2.0.0-yang0.0.1',
      date: '2026-11-30',
      items: <String>[
        '\u5408\u5165\u4e0a\u6e38 26 \u6761\u63d0\u4ea4\uff08\u5de5\u4f5c\u533a\u8bbe\u5907\u754c\u9762 + \u6301\u7eed\u89c6\u9891\u6d41\uff09',
        '\u65b0\u589e KAIYANG \u54c1\u724c\u6807\u8bc6\u4e0e\u5173\u4e8e\u9875\u91cd\u65b0\u8bbe\u8ba1',
        'OTA \u66f4\u65b0\u6307\u5411\u81ea\u5df1\u7684\u4ed3\u5e93\uff0c\u4e0d\u518d\u63a5\u6536\u5b98\u65b9\u66f4\u65b0',
        '\u4fee\u590d\u5de5\u5177\u53c2\u6570\u9762\u677f\u663e\u793a HTML \u5b9e\u4f53\uff08quot / apos\uff09\u7684\u95ee\u9898',
        '\u7248\u672c\u540e\u7f00\u6539\u4e3a yang0.0.x\uff0c\u4e0e\u5b98\u65b9\u7248\u672c\u533a\u5206',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final entry in _entries) ...<Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  entry.version,
                  style: textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                entry.date,
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in entry.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.7),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(item, style: textTheme.bodySmall),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
