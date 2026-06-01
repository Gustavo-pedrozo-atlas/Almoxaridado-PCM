import 'package:flutter/material.dart';
import '../screens/dashboard_screen.dart';
import '../screens/movements_screen.dart';
import '../screens/parts_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/users_screen.dart';
import '../utils/app_colors.dart';

class AppShell extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const AppShell({super.key, required this.themeMode, required this.onToggleTheme});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  bool _collapsed = false;

  static const List<_NavigationItem> _navigationItems = [
    _NavigationItem('Dashboard', Icons.dashboard_outlined),
    _NavigationItem('Peças', Icons.inventory_2_outlined),
    _NavigationItem('Movimentações', Icons.swap_horiz_outlined),
    _NavigationItem('Relatórios', Icons.assessment_outlined),
    _NavigationItem('Usuários', Icons.people_outlined),
  ];

  final List<Widget> _pages = const [
    DashboardHome(),
    PartsScreen(),
    MovementsScreen(),
    ReportsScreen(),
    UsersScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          _buildSidebar(context),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(context),
                Expanded(
                  child: Container(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: _pages[_selectedIndex],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      width: _collapsed ? 80 : 260,
      decoration: const BoxDecoration(
        color: AppColors.atlasBlueDark,
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 22, offset: Offset(2, 0)),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: _collapsed ? 18 : 24),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.atlasAccent,
                  child: Icon(Icons.settings_suggest, color: AppColors.textWhite),
                ),
                if (!_collapsed) ...[
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Atlas PCM',
                            style: TextStyle(
                              color: AppColors.textWhite,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            )),
                        SizedBox(height: 4),
                        Text('Enterprise',
                            style: TextStyle(
                              color: AppColors.atlasAccentSoft,
                              fontSize: 12,
                            )),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 6),
              itemCount: _navigationItems.length,
              itemBuilder: (context, index) {
                final item = _navigationItems[index];
                final bool active = index == _selectedIndex;
                return InkWell(
                  onTap: () => setState(() => _selectedIndex = index),
                  borderRadius: const BorderRadius.horizontal(right: Radius.circular(24)),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      color: active ? AppColors.atlasAccentSoft.withAlpha(46) : Colors.transparent,
                      borderRadius: const BorderRadius.horizontal(right: Radius.circular(24)),
                    ),
                    child: Row(
                      children: [
                        Icon(item.icon, size: 24, color: active ? AppColors.atlasAccent : AppColors.whiteIce),
                        if (!_collapsed) ...[
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              item.label,
                              style: TextStyle(
                                color: active ? AppColors.atlasAccent : AppColors.whiteIce.withAlpha(224),
                                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            child: Column(
              children: [
                Divider(color: AppColors.whiteIce.withAlpha(41), thickness: 1),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.atlasAccent,
                      child: Text('A', style: TextStyle(color: AppColors.textWhite)),
                    ),
                    if (!_collapsed) ...[
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('André',
                                style: TextStyle(
                                  color: AppColors.textWhite,
                                  fontWeight: FontWeight.w700,
                                )),
                            SizedBox(height: 2),
                            Text('Administrador',
                                style: TextStyle(
                                  color: AppColors.atlasAccentSoft,
                                  fontSize: 12,
                                )),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 18),
                Align(
                  alignment: _collapsed ? Alignment.center : Alignment.centerRight,
                  child: IconButton(
                    icon: Icon(
                      _collapsed ? Icons.arrow_forward_ios : Icons.arrow_back_ios_new,
                      color: AppColors.whiteIce.withAlpha(230),
                      size: 18,
                    ),
                    onPressed: () => setState(() => _collapsed = !_collapsed),
                  ),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 22, offset: Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.chevron_right, color: AppColors.atlasBlue),
                    const SizedBox(width: 6),
                    Text('Atlas PCM', style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(width: 8),
                    const Icon(Icons.chevron_right, size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text(_navigationItems[_selectedIndex].label,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  ],
                ),
                Chip(
                  backgroundColor: AppColors.atlasBlueSoft.withAlpha(41),
                  label: const Text('Status: Online', style: TextStyle(color: AppColors.atlasBlue)),
                  avatar: const Icon(Icons.check_circle, size: 18, color: AppColors.atlasBlue),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 44,
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Buscar em todo o sistema',
                  filled: true,
                  fillColor: theme.colorScheme.surface,
                  prefixIcon: const Icon(Icons.search, color: AppColors.textHint),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          IconButton(
            icon: const Icon(Icons.notifications_none, color: AppColors.graphite),
            onPressed: () {},
          ),
          IconButton(
            icon: Icon(widget.themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode, color: AppColors.graphite),
            onPressed: widget.onToggleTheme,
          ),
          const SizedBox(width: 14),
          const CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.atlasAccent,
            child: Text('A', style: TextStyle(color: AppColors.textWhite, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 12),
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('André Silva', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.graphite)),
              SizedBox(height: 2),
              Text('Administrador', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavigationItem {
  final String label;
  final IconData icon;

  const _NavigationItem(this.label, this.icon);
}
