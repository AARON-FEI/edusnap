import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:itchi_flutter_duo_layout/itchi_flutter_duo_layout.dart';

class DuoLayout extends InheritedWidget {
  const DuoLayout({
    super.key,
    required this.railBackVisible,
    required this.fullyOpen,
    required super.child,
  });

  final bool railBackVisible;
  final bool fullyOpen;

  static DuoLayout of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DuoLayout>()!;

  @override
  bool updateShouldNotify(DuoLayout oldWidget) =>
      oldWidget.railBackVisible != railBackVisible ||
      oldWidget.fullyOpen != fullyOpen;
}

class DuoLayoutController extends NavigatorObserver with ChangeNotifier {
  DuoLayoutController() {
    if (!_supportsDuo) return;
    _fold = ItchiDuoFold.snapshots.listen((snapshot) {
      if (fullyOpen != snapshot.wantsTwoPanes) {
        fullyOpen = snapshot.wantsTwoPanes;
        notifyListeners();
      }
      _refreshRail();
    });
    _taps = ItchiDuoRail.onItemTap.listen((id) {
      if (id == ItchiRailItem.backId && railBackVisible) navigator?.maybePop();
    });
  }

  bool get _supportsDuo =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  StreamSubscription<DuoFoldSnapshot>? _fold;
  StreamSubscription<String>? _taps;
  Route<dynamic>? _top;
  int _railRequest = 0;
  bool _disposed = false;
  String _backLabel = 'Back';

  bool railBackVisible = false;
  bool fullyOpen = false;

  void updateBackLabel(String label) {
    if (_backLabel == label) return;
    _backLabel = label;
    _refreshRail();
  }

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    _top = topRoute;
    _refreshRail();
  }

  void _refreshRail() {
    if (!_supportsDuo || _disposed) return;
    final request = ++_railRequest;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_disposed || request != _railRequest) return;
      final show = _top is PageRoute && _top?.isFirst == false;
      final status = await ItchiDuoRail.setItems([
        if (show)
          ItchiRailItem(
            id: ItchiRailItem.backId,
            systemImage: 'chevron.left',
            placement: ItchiRailPlacement.trailing,
            priority: ItchiRailPriority.high,
            accessibilityLabel: _backLabel,
          ),
      ]);
      if (_disposed || request != _railRequest) return;
      final visible = show && status == ItchiRailStatus.available;
      if (visible != railBackVisible) {
        railBackVisible = visible;
        notifyListeners();
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    _disposed = true;
    if (_supportsDuo) {
      unawaited(_fold?.cancel());
      unawaited(_taps?.cancel());
      unawaited(ItchiDuoRail.setItems(const []));
    }
    super.dispose();
  }
}
