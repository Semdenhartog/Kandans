
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart';

import '../core/theme.dart';
import 'film.dart';
import 'rolling_text.dart';
import '../core/i18n.dart';
import 'package:runwise/core/motion.dart';

/// Blok op een scherm: kop, inhoud en een dunne lijn eronder. Geen kader en geen vlak: de ruimte houdt blokken uit elkaar.
/// Met [filled] een donker vlak, voor blokken die op een kaart of foto liggen of naast elkaar schuiven.
class RwCard extends StatelessWidget {
  const RwCard({super.key, this.title, required this.child, this.padding, this.onTap, this.trailing, this.filled = false});

  final String? title;

  /// Knopje rechts naast de titel (bijv. sluiten).
  final Widget? trailing;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final asked = (padding ?? const EdgeInsets.all(18)).resolve(Directionality.of(context));
    final inset = filled ? asked : EdgeInsets.only(top: asked.top, bottom: asked.bottom);
    final content = Padding(
      padding: inset,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(children: [
              Expanded(child: Text(calmCase(title!), style: RwText.overline)),
              ?trailing,
            ]),
            SizedBox(height: trailing == null ? 12 : 2),
          ],
          child,
        ],
      ),
    );
    return Material(
      color: filled ? RwColors.surface : Colors.transparent,
      shape: filled
          ? const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(RwRadius.s)))
          : Border(bottom: BorderSide(color: RwColors.border)),
      clipBehavior: filled ? Clip.antiAlias : Clip.none,
      child: ListTileTheme.merge(
        contentPadding: filled ? null : EdgeInsets.zero,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}

/// Groep rijen op een scherm: geen kader, de rijen lopen gelijk met de rest van de pagina.
class FlatCard extends StatelessWidget {
  const FlatCard({super.key, required this.child, this.margin, this.color, this.shape});
  final Widget child;
  final EdgeInsetsGeometry? margin;

  /// Alleen als een groep echt een vlak of rand nodig heeft (gekozen stand).
  final Color? color;
  final ShapeBorder? shape;

  @override
  Widget build(BuildContext context) => Padding(
        padding: margin ?? EdgeInsets.zero,
        child: Material(
          color: color ?? Colors.transparent,
          shape: shape ?? const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(RwRadius.s))),
          child: color == null && shape == null ? ListTileTheme.merge(contentPadding: EdgeInsets.zero, child: child) : child,
        ),
      );
}

/// Getal met eronder wat het is. Zonder kader.
class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Altijd op één regel: lange waarden worden iets kleiner in plaats van af te breken.
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: OdometerIn(value, style: RwText.big(26).copyWith(fontFeatures: rwTnum))),
          const SizedBox(height: 4),
          Text(label, style: RwText.label),
        ]),
      );
}

/// Leeg scherm: een foto, wat hier komt, en één knop om te beginnen.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.film = Film.goud,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Film film;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            EmptyArt(icon: icon, film: film),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(title, style: RwText.big(36)),
                const SizedBox(height: 10),
                Text(message, style: TextStyle(color: RwColors.muted, fontSize: 17, height: 1.45)),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: 22),
                  FilledButton(onPressed: onAction, child: Text(actionLabel!)),
                ],
              ]),
            ),
          ]),
        ),
      );
}

/// Beeld bij een leeg scherm: een foto die onderaan in het zwart verdwijnt.
class EmptyArt extends StatelessWidget {
  const EmptyArt({super.key, required this.icon, this.size = 240, this.film = Film.goud});
  final IconData icon;
  final double size;
  final Film film;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: SizedBox(
          height: size,
          width: double.infinity,
          child: Stack(fit: StackFit.expand, children: [FilmPhoto(film, focus: 0.45), const FilmScrim(from: 0.5)]),
        ),
      );
}

/// Foutmelding met "Opnieuw proberen".
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.cloud_off_outlined,
      film: Film.mist,
      title: tr('Dat lukte niet.'),
      message: message,
      actionLabel: tr('Opnieuw proberen'),
      onAction: onRetry,
    );
  }
}

/// Laden: grijze, zacht pulserende kaarten in de vorm van wat er komt (zoals Strava en Garmin),
/// of een draaiend rondje met [spinner].
class LoadingView extends StatefulWidget {
  const LoadingView({super.key, this.spinner = false, this.cards = 3});
  final bool spinner;
  final int cards;

  @override
  State<LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<LoadingView> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: Duration(milliseconds: 1500))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Grijze balk met een glanzende streep die eroverheen schuift.
  Widget _bar(double w, double h, {double radius = RwRadius.s}) => AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          final t = _c.value * 3 - 1; // -1..2
          return Container(
            width: w,
            height: h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment(-1 + t * 2 - 1, 0),
                end: Alignment(1 + t * 2 - 1, 0),
                colors: [RwColors.surfaceHigh, RwColors.border, RwColors.surfaceHigh],
                stops: [0.25, 0.5, 0.75],
              ),
            ),
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    if (widget.spinner) return Center(child: CircularProgressIndicator());
    return Semantics(
      label: tr('Laden'),
      child: KeyedSubtree(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < widget.cards; i++)
                Container(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: RwColors.border))),
                  child: Row(
                    children: [
                      _bar(56, 56),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _bar(140, 14),
                            const SizedBox(height: 10),
                            _bar(double.infinity, 10),
                            const SizedBox(height: 8),
                            _bar(90, 10),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Melding onderin: wit vlak, zwarte tekst, met een tikje. Een fout heeft een ander icoon.
void showMessage(BuildContext context, String message, {bool error = false}) {
  error ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact();
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(children: [
        Icon(error ? Icons.error_outline : Icons.check, color: RwColors.accentDark, size: 22),
        const SizedBox(width: 10),
        Expanded(child: Text(message)),
      ]),
    ));
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Verwijderen',
  bool destructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('Annuleren'))),
        destructive
            ? TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(confirmLabel, style: TextStyle(color: RwColors.danger)),
              )
            : FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(confirmLabel)),
      ],
    ),
  );
  return result ?? false;
}

/// Laat lijstonderdelen bij openen één voor één invliegen (schuiven + vagen).
/// [since] is het moment dat de lijst verscheen: daarna (bij terugscrollen) geen animatie meer.
class StaggerIn extends StatefulWidget {
  const StaggerIn({super.key, required this.index, required this.child, this.since});
  final int index;
  final DateTime? since;
  final Widget child;

  @override
  State<StaggerIn> createState() => _StaggerInState();
}

class _StaggerInState extends State<StaggerIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Duration(milliseconds: 460));

  @override
  void initState() {
    super.initState();
    final late = widget.since != null && DateTime.now().difference(widget.since!) > Duration(milliseconds: 1400);
    final still = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    if (late || still || widget.index > 9) {
      _c.value = 1;
    } else {
      Future<void>.delayed(Duration(milliseconds: 55 * widget.index), () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: a,
      child: SlideTransition(position: Tween(begin: Offset(0, 0.12), end: Offset.zero).animate(a), child: widget.child),
    );
  }
}

/// Vlak met een lichtglans die eroverheen trekt: tijdelijke plek voor iets dat nog laadt.
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({super.key, this.radius = RwRadius.s, this.width, this.height});
  final double radius;
  final double? width, height;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: Duration(milliseconds: 1500));

  @override
  void initState() {
    super.initState();
    if (!WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, _) {
          final x = -1.5 + 3 * _c.value;
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.radius),
              gradient: LinearGradient(
                begin: Alignment(x - 1, -0.3),
                end: Alignment(x + 1, 0.3),
                colors: [RwColors.surfaceHigh, RwColors.border, RwColors.surfaceHigh],
              ),
            ),
          );
        },
      );
}


/// Getal dat bij verschijnen als een kilometerteller vanaf nul naar zijn waarde rolt.
/// Daarna rolt het gewoon mee bij elke verandering.
class OdometerIn extends StatefulWidget {
  const OdometerIn(this.text, {super.key, required this.style});
  final String text;
  final TextStyle style;

  @override
  State<OdometerIn> createState() => _OdometerInState();
}

class _OdometerInState extends State<OdometerIn> {
  late String _shown = widget.text.replaceAll(RegExp(r'[0-9]'), '0');

  @override
  void initState() {
    super.initState();
    if (_shown == widget.text) return;
    Future<void>.delayed(RwMotion.fast, () {
      if (mounted) setState(() => _shown = widget.text);
    });
  }

  @override
  void didUpdateWidget(covariant OdometerIn old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _shown = widget.text;
  }

  @override
  Widget build(BuildContext context) => RollingText(_shown, style: widget.style, duration: Duration(milliseconds: 650));
}

/// Zwevende hoofdknop. Klapt in tot alleen het icoon
/// zodra je naar beneden scrolt, zodat hij geen inhoud bedekt; komt terug bij omhoog scrollen.
class RwFab extends StatelessWidget {
  const RwFab({super.key, required this.label, required this.icon, required this.onPressed, required this.extended, this.heroTag, this.onLongPress});
  final VoidCallback? onLongPress;
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final ValueListenable<bool> extended;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: extended,
        builder: (context, ext, _) => DecoratedBox(
          decoration: BoxDecoration(color: RwColors.button, borderRadius: BorderRadius.circular(RwRadius.s)),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(RwRadius.m),
              onTap: () {
                HapticFeedback.mediumImpact();
                onPressed();
              },
              onLongPress: onLongPress,
              child: Semantics(
                button: true,
                label: label,
                excludeSemantics: true,
                child: AnimatedSize(
                  duration: Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  child: SizedBox(
                    height: 56,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: ext ? 20 : 16),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(icon, color: RwColors.accentDark),
                        if (ext) ...[
                          const SizedBox(width: 8),
                          Text(label,
                              style: TextStyle(color: RwColors.accentDark, fontWeight: FontWeight.w700, fontSize: 16)),
                        ],
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// Zet [extended] op false bij naar beneden scrollen en weer op true bij omhoog scrollen.
class FabScrollWatcher extends StatelessWidget {
  const FabScrollWatcher({super.key, required this.extended, required this.child});
  final ValueNotifier<bool> extended;
  final Widget child;

  @override
  Widget build(BuildContext context) => NotificationListener<UserScrollNotification>(
        onNotification: (n) {
          if (n.depth != 0) return false;
          if (n.direction == ScrollDirection.reverse) extended.value = false;
          if (n.direction == ScrollDirection.forward) extended.value = true;
          return false;
        },
        child: child,
      );
}

/// Icoon vooraan in een rij: wit, zonder vlakje erachter.
class TileIcon extends StatelessWidget {
  const TileIcon(this.icon, {super.key, this.color});
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox(width: 28, height: 36, child: Center(child: Icon(icon, size: 24, color: color ?? RwColors.text)));
}

/// Zwevend pilletje "Naar boven" bovenin lange lijsten, zodra je ver naar beneden bent.
class BackToTop extends StatefulWidget {
  const BackToTop({super.key, required this.controller, required this.child, this.threshold = 1400});
  final ScrollController controller;
  final Widget child;
  final double threshold;

  @override
  State<BackToTop> createState() => _BackToTopState();
}

class _BackToTopState extends State<BackToTop> {
  bool _show = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final c = widget.controller;
    if (!c.hasClients) return;
    final pos = c.position;
    // Alleen tonen als je naar boven scrolt (dan wil je waarschijnlijk terug) en ver genoeg bent.
    final show = pos.pixels > widget.threshold && pos.userScrollDirection == ScrollDirection.forward;
    final hide = pos.pixels < widget.threshold || pos.userScrollDirection == ScrollDirection.reverse;
    if (show && !_show) setState(() => _show = true);
    if (hide && _show) setState(() => _show = false);
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
        widget.child,
        Positioned(
          top: 8,
          left: 0,
          right: 0,
          child: Center(
            child: AnimatedSlide(
              offset: _show ? Offset.zero : Offset(0, -1.6),
              duration: Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              child: AnimatedOpacity(
                opacity: _show ? 1 : 0,
                duration: Duration(milliseconds: 200),
                child: Material(
                  color: RwColors.surfaceHigh,
                  shape: RoundedRectangleBorder(borderRadius: const BorderRadius.all(Radius.circular(RwRadius.s)), side: BorderSide.none),
                  child: InkWell(
                    customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(RwRadius.s))),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      widget.controller.animateTo(0, duration: Duration(milliseconds: 600), curve: Curves.easeOutCubic);
                      setState(() => _show = false);
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.arrow_upward, size: 16, color: RwColors.accentLight),
                const SizedBox(width: 6),
                        Text(tr('Naar boven'), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]);
}

/// "JIJ VANDAAG" → "Jij vandaag": geen schreeuwende hoofdletters. Afkortingen blijven staan.
String calmCase(String s) {
  if (s != s.toUpperCase() || s == s.toLowerCase()) return s;
  const keep = {'GPS', 'HRV', 'PR', 'UV', 'AI', 'GPX', 'CSV', 'SOS'};
  const names = {'STRAVA', 'GARMIN', 'KADANS', 'CLOUDY', 'INSTAGRAM'};
  final words = [for (final w in s.split(' ')) keep.contains(w) ? w : names.contains(w) ? w[0] + w.substring(1).toLowerCase() : w.toLowerCase()];
  final out = words.join(' ');
  return out[0].toUpperCase() + out.substring(1);
}

/// Kop boven een blok: gewone letters, geen nummers. [number] blijft bestaan voor de volgorde in de code, maar is niet te zien.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.number, this.color});
  final String text;
  final int? number;
  final Color? color;

  /// Klein bijschrift (datum, bron, plaats).
  static TextStyle style({Color? color}) =>
      TextStyle(fontFamily: RwFonts.body, fontSize: 13, letterSpacing: 0, fontWeight: FontWeight.w600, color: color ?? RwColors.muted);

  @override
  Widget build(BuildContext context) => Text(
        calmCase(text),
        style: number == null ? style(color: color ?? RwColors.text).copyWith(fontSize: 17, fontWeight: FontWeight.w700) : RwText.overline.copyWith(color: color),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
}

/// Hoofdknop: wit vlak, zwarte tekst.
class KadansButton extends StatefulWidget {
  const KadansButton({super.key, required this.label, required this.onPressed, this.icon = Icons.arrow_forward});
  final String label;
  final VoidCallback? onPressed;
  final IconData icon;

  @override
  State<KadansButton> createState() => _KadansButtonState();
}

class _KadansButtonState extends State<KadansButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final block = RwColors.button, onBlock = RwColors.accentDark;
    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: enabled
            ? () {
                HapticFeedback.lightImpact();
                widget.onPressed!();
              }
            : null,
        child: AnimatedScale(
          scale: _down ? 0.97 : 1,
          duration: Duration(milliseconds: 120),
          child: Opacity(
            opacity: enabled ? 1 : 0.5,
            child: ExcludeSemantics(
              child: Container(
                constraints: BoxConstraints(minHeight: 56),
                padding: EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                decoration: BoxDecoration(color: block, borderRadius: BorderRadius.circular(RwRadius.s)),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Flexible(
                    child: Text(widget.label,
                        textAlign: TextAlign.center, style: TextStyle(fontFamily: RwFonts.body, fontSize: 17, fontWeight: FontWeight.w700, color: onBlock)),
                  ),
                  SizedBox(width: 10),
                  Icon(widget.icon, color: onBlock, size: 20),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Een getal dat bij verschijnen optelt (zoals de cijfers op kadans.fit). Bij "minder beweging" meteen goed.
class CountUpText extends StatelessWidget {
  const CountUpText({super.key, required this.value, required this.format, this.style, this.from});
  final double value;
  final double? from;
  final String Function(double) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) return Text(format(value), style: style);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: from ?? 0, end: value),
      duration: Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (_, v, _) => Text(format(v), style: style),
    );
  }
}
