part of 'film_theme.dart';

/// Kalender, klok en dialoog in Filmrol: donker vlak, gekozen dag of tijd wit, vandaag geel.
DatePickerThemeData _datePicker(Color white, Color ink, ButtonStyle plain) => DatePickerThemeData(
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
);

TimePickerThemeData _timePicker(Color white, Color ink, ButtonStyle plain) => TimePickerThemeData(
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
);

DialogThemeData _dialog(Color white) => DialogThemeData(
  backgroundColor: RwColors.surface,
  surfaceTintColor: Colors.transparent,
  barrierColor: Colors.black.withValues(alpha: 0.72),
  elevation: 0,
  shape: _square,
  iconColor: white,
  titleTextStyle: RwText.title.copyWith(fontSize: 26, color: white),
  contentTextStyle: _t(17, FontWeight.w400, color: RwColors.muted, height: 1.45),
  actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
);
