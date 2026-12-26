import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../shared/glass_page.dart';
import 'theme.dart';

const _corner = BorderRadius.all(Radius.circular(RwRadius.s));
const _square = RoundedRectangleBorder(borderRadius: _corner);

TextStyle _t(double size, FontWeight w, {Color? color, double? height, double spacing = 0}) =>
    TextStyle(fontFamily: RwFonts.body, fontSize: size, fontWeight: w, color: color, height: height, letterSpacing: spacing);

WidgetStateProperty<Color?> _pick(Color selected, Color other) =>
    WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? selected : other);

Color _pickColor(Color selected, Color other) =>
    WidgetStateColor.resolveWith((s) => s.contains(WidgetState.selected) ? selected : other);

/// Alle standaardonderdelen van Flutter in Filmrol, zodat ook een vergeten knop, menu of kalender dezelfde stijl heeft.
ThemeData buildTheme() {
  final ink = RwColors.accentDark, white = RwColors.text;
  final scheme = ColorScheme(
    brightness: RwColors.palette.brightness,
    primary: white,
    onPrimary: ink,
    primaryContainer: RwColors.surfaceHigh,
    onPrimaryContainer: white,
    secondary: white,
    onSecondary: ink,
    secondaryContainer: RwColors.surfaceHigh,
    onSecondaryContainer: white,
    tertiary: RwColors.spark,
    onTertiary: ink,
    tertiaryContainer: RwColors.surfaceHigh,
    onTertiaryContainer: white,
    error: RwColors.danger,
    onError: ink,
    errorContainer: RwColors.surfaceHigh,
    onErrorContainer: RwColors.danger,
    surface: RwColors.background,
    onSurface: white,
    onSurfaceVariant: RwColors.muted,
    surfaceDim: RwColors.background,
    surfaceBright: RwColors.surfaceHigh,
    surfaceContainerLowest: RwColors.background,
    surfaceContainerLow: RwColors.surface,
    surfaceContainer: RwColors.surface,
    surfaceContainerHigh: RwColors.surface,
    surfaceContainerHighest: RwColors.surfaceHigh,
    surfaceTint: Colors.transparent,
    outline: RwColors.bar,
    outlineVariant: RwColors.border,
    inverseSurface: white,
    onInverseSurface: ink,
    inversePrimary: ink,
    shadow: Colors.transparent,
    scrim: Colors.black,
  );

  final base = ThemeData(useMaterial3: true, colorScheme: scheme, scaffoldBackgroundColor: Colors.transparent, fontFamily: RwFonts.body);
  TextStyle? big(TextStyle? s) => s?.copyWith(fontWeight: FontWeight.w500, letterSpacing: -(s.fontSize ?? 24) * 0.04, height: 1.08);

  final filled = FilledButton.styleFrom(
    backgroundColor: white,
    foregroundColor: ink,
    disabledBackgroundColor: RwColors.surface,
    disabledForegroundColor: RwColors.subtle,
    minimumSize: const Size.fromHeight(56),
    shape: _square,
    elevation: 0,
    textStyle: _t(17, FontWeight.w700),
  );
  // Tweede knop: donker vlak, geen rand.
  final second = OutlinedButton.styleFrom(
    backgroundColor: RwColors.surfaceHigh,
    foregroundColor: white,
    disabledForegroundColor: RwColors.subtle,
    minimumSize: const Size.fromHeight(56),
    shape: _square,
    side: BorderSide.none,
    textStyle: _t(17, FontWeight.w700),
  );
  final plain = TextButton.styleFrom(
    foregroundColor: white,
    minimumSize: const Size(48, 48),
    shape: _square,
    textStyle: _t(16, FontWeight.w600),
  );

  InputBorder field([Color? line]) =>
      OutlineInputBorder(borderRadius: _corner, borderSide: line == null ? BorderSide.none : BorderSide(color: line, width: 1.5));
  final input = InputDecorationTheme(
    filled: true,
    fillColor: RwColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 17),
    labelStyle: _t(16, FontWeight.w400, color: RwColors.subtle),
    floatingLabelStyle: _t(15, FontWeight.w500, color: RwColors.muted),
    helperStyle: _t(14, FontWeight.w400, color: RwColors.subtle, height: 1.35),
    errorStyle: _t(14, FontWeight.w500, color: RwColors.danger, height: 1.35),
    errorMaxLines: 3,
    helperMaxLines: 3,
    hintStyle: _t(17, FontWeight.w400, color: RwColors.subtle),
    prefixIconColor: RwColors.subtle,
    suffixIconColor: RwColors.muted,
    border: field(),
    enabledBorder: field(),
    disabledBorder: field(),
    focusedBorder: field(white),
    errorBorder: field(RwColors.danger),
    focusedErrorBorder: field(RwColors.danger),
  );
  final menu = MenuStyle(
    backgroundColor: WidgetStatePropertyAll(RwColors.surfaceHigh),
    surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
    elevation: const WidgetStatePropertyAll(0),
    shape: const WidgetStatePropertyAll(_square),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 6)),
  );

  return base.copyWith(
    splashFactory: InkSparkle.splashFactory,
    splashColor: white.withValues(alpha: 0.08),
    highlightColor: white.withValues(alpha: 0.05),
    disabledColor: RwColors.subtle,
    iconTheme: IconThemeData(color: white, size: 24),
    primaryIconTheme: IconThemeData(color: white),
    textTheme: base.textTheme
        .copyWith(
          displayLarge: big(base.textTheme.displayLarge),
          displayMedium: big(base.textTheme.displayMedium),
          displaySmall: big(base.textTheme.displaySmall),
          headlineLarge: big(base.textTheme.headlineLarge),
          headlineMedium: big(base.textTheme.headlineMedium),
          headlineSmall: big(base.textTheme.headlineSmall),
          bodyLarge: _t(17, FontWeight.w400, height: 1.45),
          bodyMedium: _t(16, FontWeight.w400, height: 1.42),
          bodySmall: _t(15, FontWeight.w400, height: 1.38),
        )
        .apply(bodyColor: white, displayColor: white),
    appBarTheme: AppBarTheme(
      systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: RwColors.background),
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 16,
      iconTheme: IconThemeData(color: white, size: 24),
      actionsIconTheme: IconThemeData(color: white, size: 24),
      titleTextStyle: _t(18, FontWeight.w600, color: white),
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      horizontalTitleGap: 14,
      minVerticalPadding: 10,
      iconColor: white,
      textColor: white,
      selectedColor: white,
      titleTextStyle: _t(17, FontWeight.w600, color: white, height: 1.3),
      subtitleTextStyle: _t(15, FontWeight.w400, color: RwColors.subtle, height: 1.35),
      leadingAndTrailingTextStyle: _t(17, FontWeight.w500, color: white),
    ),
    expansionTileTheme: ExpansionTileThemeData(
      iconColor: white,
      collapsedIconColor: RwColors.subtle,
      textColor: white,
      collapsedTextColor: white,
      shape: const Border(),
      collapsedShape: const Border(),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: RwColors.surface,
      selectedColor: white,
      disabledColor: RwColors.surface,
      deleteIconColor: RwColors.muted,
      side: BorderSide.none,
      shape: _square,
      showCheckmark: false,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      labelStyle: _t(15, FontWeight.w600).copyWith(color: WidgetStateColor.resolveWith((s) => s.contains(WidgetState.selected) ? ink : white)),
      secondaryLabelStyle: _t(15, FontWeight.w600, color: ink),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(_t(15, FontWeight.w600)),
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        backgroundColor: _pick(white, RwColors.surface),
        foregroundColor: _pick(ink, white),
        iconColor: _pick(ink, white),
        side: const WidgetStatePropertyAll(BorderSide.none),
        shape: const WidgetStatePropertyAll(_square),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(style: filled),
    elevatedButtonTheme: ElevatedButtonThemeData(style: filled),
    outlinedButtonTheme: OutlinedButtonThemeData(style: second),
    textButtonTheme: TextButtonThemeData(style: plain),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: white, minimumSize: const Size(48, 48), shape: _square)),
    menuButtonTheme: MenuButtonThemeData(style: plain),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: white,
      foregroundColor: ink,
      elevation: 0,
      highlightElevation: 0,
      shape: _square,
      extendedTextStyle: _t(17, FontWeight.w700),
    ),
    cardTheme: const CardThemeData(color: Colors.transparent, surfaceTintColor: Colors.transparent, elevation: 0, margin: EdgeInsets.zero, shape: _square),
    inputDecorationTheme: input,
    dropdownMenuTheme: DropdownMenuThemeData(inputDecorationTheme: input, menuStyle: menu, textStyle: _t(17, FontWeight.w400, color: white)),
    menuTheme: MenuThemeData(style: menu),
    popupMenuTheme: PopupMenuThemeData(
      color: RwColors.surfaceHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: _square,
      iconColor: white,
      textStyle: _t(17, FontWeight.w500, color: white),
      labelTextStyle: WidgetStatePropertyAll(_t(17, FontWeight.w500, color: white)),
    ),
    textSelectionTheme:
        TextSelectionThemeData(cursorColor: RwColors.spark, selectionColor: white.withValues(alpha: 0.25), selectionHandleColor: RwColors.spark),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: white,
      elevation: 0,
      shape: _square,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      contentTextStyle: _t(16, FontWeight.w600, color: ink, height: 1.35),
      actionTextColor: ink,
      closeIconColor: ink,
    ),
    // Uit: grijs. Aan: wit met een donkere knop.
    switchTheme: SwitchThemeData(
      thumbColor: _pick(ink, RwColors.muted),
      trackColor: _pick(white, RwColors.bar),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      thumbIcon: const WidgetStatePropertyAll(Icon(Icons.circle, color: Colors.transparent)), // even groot, aan én uit
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: _pick(white, Colors.transparent),
      checkColor: WidgetStatePropertyAll(ink),
      side: BorderSide(color: RwColors.subtle, width: 1.5),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(3))),
    ),
    radioTheme: RadioThemeData(fillColor: _pick(white, RwColors.subtle)),
    sliderTheme: SliderThemeData(
      trackHeight: 3,
      activeTrackColor: white,
      inactiveTrackColor: RwColors.bar,
      thumbColor: white,
      overlayColor: white.withValues(alpha: 0.12),
      activeTickMarkColor: Colors.transparent,
      inactiveTickMarkColor: Colors.transparent,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 13, elevation: 0, pressedElevation: 0),
      trackShape: const RectangularSliderTrackShape(),
      valueIndicatorColor: white,
      valueIndicatorTextStyle: _t(15, FontWeight.w700, color: ink),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: white, linearTrackColor: RwColors.bar, linearMinHeight: 3, refreshBackgroundColor: RwColors.surfaceHigh),
    tabBarTheme: TabBarThemeData(
      labelColor: white,
      unselectedLabelColor: RwColors.subtle,
      labelStyle: _t(16, FontWeight.w600),
      unselectedLabelStyle: _t(16, FontWeight.w500),
      indicator: UnderlineTabIndicator(borderSide: BorderSide(color: RwColors.spark, width: 2)),
      dividerColor: RwColors.border,
    ),
    navigationBarTheme: NavigationBarThemeData(backgroundColor: RwColors.background, indicatorColor: Colors.transparent, surfaceTintColor: Colors.transparent, elevation: 0),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: RwColors.surface,
      surfaceTintColor: Colors.transparent,
      modalBarrierColor: Colors.black.withValues(alpha: 0.72),
      elevation: 0,
      showDragHandle: true,
      dragHandleColor: RwColors.bar,
      dragHandleSize: const Size(40, 4),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(RwRadius.s))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: RwColors.surface,
      surfaceTintColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      elevation: 0,
      shape: _square,
      iconColor: white,
      titleTextStyle: RwText.title.copyWith(fontSize: 26, color: white),
      contentTextStyle: _t(17, FontWeight.w400, color: RwColors.muted, height: 1.45),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: RwColors.surface,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: RwColors.surface,
      headerForegroundColor: white,
      dividerColor: RwColors.border,
      shape: _square,
      elevation: 0,
      dayShape: const WidgetStatePropertyAll(_square),
      dayForegroundColor:
          WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? ink : (s.contains(WidgetState.disabled) ? RwColors.bar : white)),
      dayBackgroundColor: _pick(white, Colors.transparent),
      todayForegroundColor: _pick(ink, RwColors.spark),
      todayBackgroundColor: _pick(white, Colors.transparent),
      todayBorder: BorderSide(color: RwColors.spark),
      yearForegroundColor: _pick(ink, white),
      yearBackgroundColor: _pick(white, Colors.transparent),
      weekdayStyle: _t(14, FontWeight.w500, color: RwColors.subtle),
      rangeSelectionBackgroundColor: RwColors.surfaceHigh,
      cancelButtonStyle: plain,
      confirmButtonStyle: plain,
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: RwColors.surface,
      elevation: 0,
      shape: _square,
      hourMinuteShape: _square,
      hourMinuteColor: _pickColor(white, RwColors.surfaceHigh),
      hourMinuteTextColor: _pickColor(ink, white),
      dialBackgroundColor: RwColors.surfaceHigh,
      dialHandColor: white,
      dialTextColor: _pickColor(ink, white),
      dayPeriodShape: _square,
      dayPeriodColor: _pickColor(white, RwColors.surfaceHigh),
      dayPeriodTextColor: _pickColor(ink, white),
      entryModeIconColor: RwColors.muted,
      helpTextStyle: _t(15, FontWeight.w500, color: RwColors.subtle),
      cancelButtonStyle: plain,
      confirmButtonStyle: plain,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: white, borderRadius: _corner),
      textStyle: _t(14, FontWeight.w600, color: ink),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    ),
    badgeTheme: BadgeThemeData(backgroundColor: RwColors.spark, textColor: ink),
    dividerTheme: DividerThemeData(color: RwColors.border, thickness: 1, space: 1),
    scrollbarTheme: ScrollbarThemeData(thumbColor: WidgetStatePropertyAll(RwColors.bar), radius: const Radius.circular(RwRadius.s)),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {TargetPlatform.android: GlassPageTransitions()}),
  );
}
