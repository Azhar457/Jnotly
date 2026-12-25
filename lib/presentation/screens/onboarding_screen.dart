import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

/// Onboarding screen with 3 swipeable pages — theme aware.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageCtrl = PageController();
  int _currentPage = 0;

  final _pages = const [
    _OnboardingPage(icon: Icons.calendar_month, title: 'Kelola Acara\ndengan Mudah', subtitle: 'Catat semua tugas persiapan acara Anda dalam satu aplikasi yang terorganisir dan intuitif.'),
    _OnboardingPage(icon: Icons.auto_awesome, title: 'Status Otomatis\nBerbasis Waktu', subtitle: 'Status tugas berubah otomatis berdasarkan hitungan mundur menuju hari-H. Tidak perlu update manual.'),
    _OnboardingPage(icon: Icons.notifications_active, title: 'Pengingat\nCerdas', subtitle: 'Dapatkan notifikasi tepat waktu agar tidak ada satu pun tugas yang terlewat menjelang acara.'),
  ];

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageCtrl.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      _complete();
    }
  }

  void _complete() {
    context.read<SettingsProvider>().setOnboardingComplete(true);
    Navigator.of(context).pushReplacementNamed('/home');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: TextButton(onPressed: _complete, child: Text('Lewati', style: TextStyle(color: cs.onSurfaceVariant, fontWeight: FontWeight.w600))),
            ),
            // Pages
            Expanded(
              child: PageView.builder(
                controller: _pageCtrl,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (_, i) => _pages[i],
              ),
            ),
            // Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pages.length, (i) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == i ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == i ? cs.primary : cs.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            const SizedBox(height: 32),
            // CTA button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity, height: 56,
                child: ElevatedButton(
                  onPressed: _nextPage,
                  child: Text(_currentPage == _pages.length - 1 ? 'Mulai' : 'Lanjut', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _OnboardingPage({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120, height: 120,
            decoration: BoxDecoration(color: cs.primary.withAlpha(20), borderRadius: BorderRadius.circular(32)),
            child: Icon(icon, size: 56, color: cs.primary),
          ),
          const SizedBox(height: 48),
          Text(title, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: cs.onSurface, height: 1.2), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(subtitle, style: TextStyle(fontSize: 15, color: cs.onSurfaceVariant, height: 1.5), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
