import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme.dart';
import '../../core/i18n.dart';
import '../../data/services/heart_rate_service.dart';
import '../../data/services/stride_sensor_service.dart';
import '../../domain/heart_rate.dart';
import '../../shared/widgets.dart';
import '../activities/hrr_card.dart';
import '../../data/services/health_consent.dart';

void openHeartRateScreen(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const HeartRateScreen()));
}

/// Hartslagband koppelen, live testen en je maximale hartslag instellen.
class HeartRateScreen extends StatefulWidget {
  const HeartRateScreen({super.key});

  @override
  State<HeartRateScreen> createState() => _HeartRateScreenState();
}

class _HeartRateScreenState extends State<HeartRateScreen> {
  final _hr = HeartRateService.instance;
  final _found = <String, DiscoveredDevice>{};
  StreamSubscription<DiscoveredDevice>? _scan;
  Timer? _stop;
  String? _error;

  @override
  void dispose() {
    _stopScan();
    super.dispose();
  }

  Future<void> _startScan() async {
    setState(() {
      _error = null;
      _found.clear();
    });
    if (!await _hr.ensurePermissions()) {
      setState(() => _error = 'Kadans mag Bluetooth niet gebruiken. Zet "Apparaten in de buurt" aan bij de app-rechten.');
      return;
    }
    _scan = _hr.scan().listen((d) {
      if (mounted) setState(() => _found[d.id] = d);
    }, onError: (Object e) {
      if (mounted) setState(() => _error = 'Zoeken lukt niet. Staat Bluetooth aan?');
      _stopScan();
    });
    _stop = Timer(const Duration(seconds: 15), _stopScan);
    setState(() {});
  }

  void _stopScan() {
    _stop?.cancel();
    _scan?.cancel();
    _scan = null;
    _hr.stopScan();
    if (mounted) setState(() {});
  }

  Future<void> _connect(DiscoveredDevice d) async {
    _stopScan();
    if (!await HealthConsent.ensure(context)) return;
    await _hr.connect(d.id, d.name);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scanning = _scan != null;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Hartslagband en loopsensor'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          RwCard(
            child: ValueListenableBuilder<HrStatus>(
              valueListenable: _hr.status,
              builder: (context, st, _) => ValueListenableBuilder<int?>(
                valueListenable: _hr.bpm,
                builder: (context, bpm, _) {
                  final zone = bpm == null ? 0 : heartRateZone(bpm, _hr.maxHr.value);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.favorite, color: bpm == null ? RwColors.subtle : RwColors.danger, size: 36),
                          const SizedBox(width: 12),
                          Text(bpm == null ? '–' : '$bpm',
                              style: const TextStyle(fontFamily: RwFonts.display, fontFeatures: rwTnum, fontSize: 48, fontWeight: FontWeight.w500, letterSpacing: -1.9)),
                          const SizedBox(width: 6),
                          Text('bpm', style: TextStyle(color: RwColors.muted)),
                          const Spacer(),
                          if (zone > 0)
                            Chip(label: Text('Zone $zone · ${heartRateZoneNames[zone]}')),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        switch (st) {
                          HrStatus.connected => 'Verbonden met ${_hr.deviceName ?? 'je band'}',
                          HrStatus.connecting => 'Verbinden met ${_hr.deviceName ?? 'je band'}…',
                          HrStatus.lost => 'Verbinding kwijt, we proberen het opnieuw…',
                          HrStatus.scanning => 'Zoeken naar banden…',
                          HrStatus.off => _hr.hasSavedDevice
                              ? '${_hr.deviceName} is onthouden. Hij verbindt vanzelf als je een run start.'
                              : 'Nog geen band gekoppeld.',
                        },
                        style: TextStyle(color: RwColors.muted),
                      ),
                      if (_hr.hasSavedDevice) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: [
                            if (st != HrStatus.connected && st != HrStatus.connecting)
                              OutlinedButton(onPressed: () => _hr.autoConnect().then((_) => setState(() {})), child: const Text('Nu verbinden')),
                            if (st == HrStatus.connected)
                              OutlinedButton(onPressed: () => _hr.disconnect().then((_) => setState(() {})), child: const Text('Verbreken')),
                            TextButton(
                              onPressed: () => _hr.forget().then((_) => setState(() {})),
                              child: Text('Vergeten', style: TextStyle(color: RwColors.danger)),
                            ),
                          ],
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: scanning ? _stopScan : _startScan,
            icon: Icon(scanning ? Icons.stop : Icons.bluetooth_searching),
            label: Text(scanning ? 'Stoppen met zoeken' : 'Zoek een hartslagband'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: TextStyle(color: RwColors.danger)),
          ],
          if (scanning || _found.isNotEmpty) ...[
            const SizedBox(height: 12),
            if (_found.isEmpty)
              Padding(
                padding: EdgeInsets.all(12),
                child: Text('Doe je band om (vaak gaat hij pas aan als hij huid voelt) en houd hem dichtbij.',
                    style: TextStyle(color: RwColors.muted)),
              ),
            for (final d in _found.values)
              Card(
                child: ListTile(
                  leading: TileIcon(Icons.monitor_heart_outlined, color: RwColors.accent),
                  title: Text(d.name.isEmpty ? 'Onbekende band' : d.name),
                  subtitle: Text('Signaal ${d.rssi} dBm'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _connect(d),
                ),
              ),
          ],
          const SizedBox(height: 16),
          RwCard(
            title: 'MAXIMALE HARTSLAG',
            child: ValueListenableBuilder<int>(
              valueListenable: _hr.maxHr,
              builder: (context, max, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                          tooltip: 'Lager', onPressed: () => _hr.setMaxHr(max - 1), icon: const Icon(Icons.remove_circle_outline)),
                      Text('$max bpm', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                      IconButton(
                          tooltip: 'Hoger', onPressed: () => _hr.setMaxHr(max + 1), icon: const Icon(Icons.add_circle_outline)),
                    ],
                  ),
                  Text(
                    'Hiermee rekent Kadans je hartslagzones uit. Zone 2 (rustig) is ${(max * 0.6).round()}–${(max * 0.7).round()} bpm. '
                    'Weet je het niet precies? Een vuistregel is 220 min je leeftijd.',
                    style: TextStyle(color: RwColors.muted, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const _HrAlarmCard(),
          const HrrCard(),
          const SizedBox(height: 16),
          const _StrideSensorCard(),
          const SizedBox(height: 12),
          Text(
            'Werkt met banden die standaard Bluetooth-hartslag uitzenden, zoals Polar H9/H10, Garmin HRM-Dual, Wahoo TICKR en Coros. '
            'Een horloge kan dit soms ook (zet "hartslag uitzenden" aan op je horloge).',
            style: TextStyle(color: RwColors.subtle, fontSize: 13, height: 1.4),
          ),
        ],
      ),
    );
  }
}

/// Loopsensor (voetsensor) koppelen: cadans en, op de loopband, je snelheid.
class _StrideSensorCard extends StatefulWidget {
  const _StrideSensorCard();

  @override
  State<_StrideSensorCard> createState() => _StrideSensorCardState();
}

class _StrideSensorCardState extends State<_StrideSensorCard> {
  final _s = StrideSensorService.instance;
  final _found = <String, DiscoveredDevice>{};
  StreamSubscription<DiscoveredDevice>? _scan;
  Timer? _stop;
  String? _error;

  @override
  void dispose() {
    _stopScan();
    super.dispose();
  }

  Future<void> _startScan() async {
    setState(() {
      _error = null;
      _found.clear();
    });
    if (!await HeartRateService.instance.ensurePermissions()) {
      setState(() => _error = tr('Kadans mag Bluetooth niet gebruiken. Zet "Apparaten in de buurt" aan bij de app-rechten.'));
      return;
    }
    _scan = _s.scan().listen((d) {
      if (mounted) setState(() => _found[d.id] = d);
    }, onError: (Object e) {
      if (mounted) setState(() => _error = tr('Zoeken lukt niet. Staat Bluetooth aan?'));
      _stopScan();
    });
    _stop = Timer(const Duration(seconds: 15), _stopScan);
    setState(() {});
  }

  void _stopScan() {
    _stop?.cancel();
    _scan?.cancel();
    _scan = null;
    _s.stopScan();
    if (mounted) setState(() {});
  }

  Future<void> _connect(DiscoveredDevice d) async {
    _stopScan();
    await _s.connect(d.id, d.name);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scanning = _scan != null;
    return RwCard(
      title: tr('LOOPSENSOR'),
      child: ValueListenableBuilder<HrStatus>(
        valueListenable: _s.status,
        builder: (context, st, _) => ValueListenableBuilder<int?>(
          valueListenable: _s.cadence,
          builder: (context, cad, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Icon(Icons.directions_run, color: cad == null ? RwColors.subtle : RwColors.accent, size: 32),
                const SizedBox(width: 12),
                Text(cad == null ? '–' : '$cad',
                    style: const TextStyle(fontFamily: RwFonts.display, fontFeatures: rwTnum, fontSize: 40, fontWeight: FontWeight.w500, letterSpacing: -1.6)),
                const SizedBox(width: 6),
                Text(tr('stappen/min'), style: TextStyle(color: RwColors.muted)),
              ]),
              const SizedBox(height: 6),
              Text(
                switch (st) {
                  HrStatus.connected => trf('Verbonden met {naam}', {'naam': _s.deviceName ?? tr('je sensor')}),
                  HrStatus.connecting => trf('Verbinden met {naam}…', {'naam': _s.deviceName ?? tr('je sensor')}),
                  HrStatus.lost => tr('Verbinding kwijt, we proberen het opnieuw…'),
                  HrStatus.scanning => tr('Zoeken naar loopsensoren…'),
                  HrStatus.off => _s.hasSavedDevice
                      ? trf('{naam} is onthouden. Hij verbindt vanzelf als je een run start.', {'naam': _s.deviceName ?? ''})
                      : tr('Optioneel. Met een voetsensor zie je je echte cadans, en op de loopband je tempo zonder GPS.'),
                },
                style: TextStyle(color: RwColors.muted, height: 1.4),
              ),
              const SizedBox(height: 10),
              Wrap(spacing: 8, children: [
                OutlinedButton.icon(
                  onPressed: scanning ? _stopScan : _startScan,
                  icon: Icon(scanning ? Icons.stop : Icons.bluetooth_searching),
                  label: Text(scanning ? tr('Stoppen met zoeken') : tr('Zoek een loopsensor')),
                ),
                if (_s.hasSavedDevice)
                  TextButton(
                    onPressed: () => _s.forget().then((_) => setState(() {})),
                    child: Text(tr('Vergeten'), style: TextStyle(color: RwColors.danger)),
                  ),
              ]),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: TextStyle(color: RwColors.danger)),
              ],
              for (final d in _found.values)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: TileIcon(Icons.directions_run, color: RwColors.accent),
                  title: Text(d.name.isEmpty ? tr('Onbekende sensor') : d.name),
                  subtitle: Text(trf('Signaal {n} dBm', {'n': d.rssi})),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _connect(d),
                ),
              const SizedBox(height: 6),
              Text(
                tr('Werkt met Stryd, Polar Stride, Garmin- en Wahoo-voetsensoren. Een Wahoo TICKR X of Garmin HRM-Pro als hartslagband geeft de cadans vaak al vanzelf door.'),
                style: TextStyle(color: RwColors.subtle, fontSize: 13, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


/// Alarm tijdens een run als je hartslag te lang te hoog zit (bewaard als `hr_alarm_zone`, 0 = uit).
class _HrAlarmCard extends StatefulWidget {
  const _HrAlarmCard();

  @override
  State<_HrAlarmCard> createState() => _HrAlarmCardState();
}

class _HrAlarmCardState extends State<_HrAlarmCard> {
  int _zone = 0;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _zone = p.getInt('hr_alarm_zone') ?? 0);
    }).ignore();
  }

  Future<void> _set(int z) async {
    setState(() => _zone = z);
    await (await SharedPreferences.getInstance()).setInt('hr_alarm_zone', z);
  }

  @override
  Widget build(BuildContext context) {
    final max = HeartRateService.instance.maxHr.value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: RwCard(
        title: tr('HARTSLAGALARM'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(spacing: 8, children: [
              for (final z in const [0, 2, 3, 4])
                ChoiceChip(
                  label: Text(z == 0 ? tr('Uit') : trf('Boven zone {z}', {'z': '$z'})),
                  selected: _zone == z,
                  onSelected: (_) => _set(z),
                ),
            ]),
            const SizedBox(height: 8),
            Text(
              _zone == 0
                  ? tr('Kadans zegt iets als je hartslag te lang te hoog zit. Werkt met een hartslagband.')
                  : trf('Alarm bij meer dan {bpm} bpm, als dat 15 seconden duurt. Daarna hooguit elke 90 seconden.',
                      {'bpm': '${(max * (0.5 + 0.1 * _zone)).round()}'}),
              style: TextStyle(color: RwColors.muted, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
