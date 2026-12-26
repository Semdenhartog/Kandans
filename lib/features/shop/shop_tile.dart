import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../shared/film.dart';

/// Gouden tegel naar de shop (in Ik). Altijd donker-goud, zoals Premium en Luxe.
class ShopTile extends StatelessWidget {
  const ShopTile({super.key});

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFFFFFFF), goldLight = Color(0xFFFFFFFF), goldDeep = Color(0xFFFFFFFF);
    return FilmRow(
      leading: const Icon(Icons.shopping_bag_outlined),
      title: 'Shop',
      sub: tr('Je route als poster, en nieuwe schoenen'),
      onTap: () {
        HapticFeedback.selectionClick();
        markShopSeen();
        context.push('/shop');
      },
    );
  }
}

const _seenKey = 'shop_seen';

/// Shop geopend: het "nieuw"-stipje verdwijnt.
void markShopSeen() {
  SharedPreferences.getInstance().then((p) => p.setBool(_seenKey, true)).catchError((Object _) => false);
  shopSeen.value = true;
}

/// Of de shop al eens geopend is (voor het stipje op het tasje).
final shopSeen = ValueNotifier<bool>(true);

/// Eén keer inlezen bij het opstarten van een tasje.
bool _seenLoaded = false;
void _loadSeen() {
  if (_seenLoaded) return;
  _seenLoaded = true;
  SharedPreferences.getInstance().then((p) => shopSeen.value = p.getBool(_seenKey) ?? false).catchError((Object _) => true);
}

/// Klein tasje voor in een kopbalk, met een stipje zolang je de shop nog niet bekeek.
class ShopIconButton extends StatelessWidget {
  const ShopIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    _loadSeen();
    return ValueListenableBuilder<bool>(
      valueListenable: shopSeen,
      builder: (context, seen, _) => IconButton(
        tooltip: seen ? 'Shop' : 'Shop (nieuw)',
        icon: Badge(
          isLabelVisible: !seen,
          smallSize: 8,
          backgroundColor: RwColors.spark,
          child: Icon(Icons.shopping_bag_outlined, color: RwColors.accent),
        ),
        onPressed: () {
          markShopSeen();
          context.push('/shop');
        },
      ),
    );
  }
}
