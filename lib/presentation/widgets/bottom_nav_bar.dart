import 'package:flutter/material.dart';

/// Bottom navigation bar widget — 4 tabs.
/// Home → Catatan → Calendar → Settings
class BottomNavBarWidget extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBarWidget({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(color: cs.onSurface.withAlpha(12), blurRadius: 20, offset: const Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(icon: Icons.home_rounded, label: 'Home', isActive: currentIndex == 0, onTap: () => onTap(0), cs: cs),
              _NavItem(icon: Icons.note_alt_outlined, label: 'Catatan', isActive: currentIndex == 1, onTap: () => onTap(1), cs: cs),
              _NavItem(icon: Icons.calendar_month_rounded, label: 'Kalender', isActive: currentIndex == 2, onTap: () => onTap(2), cs: cs),
              _NavItem(icon: Icons.settings_rounded, label: 'Pengaturan', isActive: currentIndex == 3, onTap: () => onTap(3), cs: cs),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final ColorScheme cs;

  const _NavItem({required this.icon, required this.label, required this.isActive, required this.onTap, required this.cs});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? cs.primary.withAlpha(25) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isActive ? cs.primary : cs.onSurfaceVariant.withAlpha(130), size: 24),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? cs.primary : cs.onSurfaceVariant.withAlpha(130),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
