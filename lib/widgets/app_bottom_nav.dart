import 'package:flutter/material.dart';

import '../ajustes.dart';
import '../historial.dart';
import '../theme/app_theme.dart';

enum AppTab { inicio, historial, ajustes }

/// Navegación entre pestañas: el Dashboard es siempre la raíz y como máximo
/// hay una pestaña secundaria encima de él.
void navigateToTab(BuildContext context, {required AppTab from, required AppTab to}) {
  if (from == to) return;
  if (to == AppTab.inicio) {
    Navigator.popUntil(context, (route) => route.isFirst);
    return;
  }
  final route = MaterialPageRoute<void>(
    builder: (_) => to == AppTab.historial ? const HistorialScreen() : const AjustesScreen(),
  );
  if (from == AppTab.inicio) {
    Navigator.push(context, route);
  } else {
    Navigator.pushReplacement(context, route);
  }
}

class AppBottomNavBar extends StatelessWidget {
  final AppTab current;

  const AppBottomNavBar({super.key, required this.current});

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.card,
        border: Border(top: BorderSide(color: p.hairline, width: 1)),
      ),
      child: NavigationBar(
        selectedIndex: current.index,
        onDestinationSelected: (index) {
          navigateToTab(context, from: current, to: AppTab.values[index]);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: p.accent),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded, color: p.accent),
            label: 'Historial',
          ),
          NavigationDestination(
            icon: const Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune_rounded, color: p.accent),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}
