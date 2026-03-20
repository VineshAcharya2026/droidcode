import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'app_shell.dart';

class ActivityBar extends StatelessWidget {
  final SidebarView currentView;
  final void Function(SidebarView) onViewChanged;

  const ActivityBar({
    super.key,
    required this.currentView,
    required this.onViewChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      color: AppColors.activityBar,
      child: Column(
        children: [
          const SizedBox(height: 4),

          // ── Top Icons ────────────────────────────────────────
          _ActivityItem(
            icon: Icons.folder_copy_outlined,
            activeIcon: Icons.folder_copy,
            label: 'Explorer',
            view: SidebarView.explorer,
            currentView: currentView,
            onTap: () => onViewChanged(SidebarView.explorer),
          ),
          _ActivityItem(
            icon: Icons.search_outlined,
            activeIcon: Icons.search,
            label: 'Search',
            view: SidebarView.search,
            currentView: currentView,
            onTap: () => onViewChanged(SidebarView.search),
          ),
          _ActivityItem(
            icon: Icons.call_split_outlined,
            activeIcon: Icons.call_split,
            label: 'Source Control',
            view: SidebarView.git,
            currentView: currentView,
            onTap: () => onViewChanged(SidebarView.git),
          ),
          _ActivityItem(
            icon: Icons.extension_outlined,
            activeIcon: Icons.extension,
            label: 'Extensions',
            view: SidebarView.extensions,
            currentView: currentView,
            onTap: () => onViewChanged(SidebarView.extensions),
          ),

          const Spacer(),

          // ── Bottom Icons ─────────────────────────────────────
          _BottomActivityItem(
            icon: Icons.person_outline,
            label: 'Accounts',
            onTap: () {},
          ),
          _BottomActivityItem(
            icon: Icons.settings_outlined,
            label: 'Settings',
            onTap: () => _showSettings(context),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  void _showSettings(BuildContext context) {
    // TODO: Navigate to settings page
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings coming soon'),
        duration: Duration(seconds: 1),
        backgroundColor: Color(0xFF3A3D41),
      ),
    );
  }
}

// ─── Activity Item ────────────────────────────────────────────────

class _ActivityItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final SidebarView view;
  final SidebarView currentView;
  final VoidCallback onTap;

  const _ActivityItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.view,
    required this.currentView,
    required this.onTap,
  });

  bool get isActive => view == currentView;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      preferBelow: false,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: isActive ? AppColors.accent : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Icon(
            isActive ? activeIcon : icon,
            size: 24,
            color: isActive
                ? AppColors.activityBarActive
                : AppColors.activityBarInactive,
          ),
        ),
      ),
    );
  }
}

class _BottomActivityItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _BottomActivityItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            icon,
            size: 22,
            color: AppColors.activityBarInactive,
          ),
        ),
      ),
    );
  }
}
