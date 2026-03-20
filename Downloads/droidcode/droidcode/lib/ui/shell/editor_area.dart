import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../theme/app_theme.dart';
import '../../core/editor/monaco_bridge.dart';
import '../../core/editor/tab_manager.dart';
import '../../core/fs/file_system.dart';

class EditorArea extends ConsumerStatefulWidget {
  const EditorArea({super.key});

  @override
  ConsumerState<EditorArea> createState() => _EditorAreaState();
}

class _EditorAreaState extends ConsumerState<EditorArea> {
  late final WebViewController _webViewController;

  @override
  void initState() {
    super.initState();
    _webViewController = ref.read(monacoBridgeProvider).buildController();
  }

  @override
  Widget build(BuildContext context) {
    final tabState = ref.watch(tabManagerProvider);
    final hasFiles  = tabState.hasTabs;

    return Column(
      children: [
        // ── Tab Bar ─────────────────────────────────────────────
        if (hasFiles) _TabBar(tabState: tabState),

        // ── Editor ──────────────────────────────────────────────
        Expanded(
          child: hasFiles
              ? WebViewWidget(controller: _webViewController)
              : _WelcomeScreen(),
        ),
      ],
    );
  }
}

// ─── Tab Bar ──────────────────────────────────────────────────────

class _TabBar extends ConsumerWidget {
  final TabManagerState tabState;
  const _TabBar({required this.tabState});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: 35,
      color: AppColors.tabBorder,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: tabState.tabs.length,
        itemBuilder: (context, index) {
          final tab = tabState.tabs[index];
          final isActive = index == tabState.activeIndex;

          return _Tab(
            file: tab,
            isActive: isActive,
            onTap: () {
              ref.read(tabManagerProvider.notifier).setActiveTab(index);
              ref.read(monacoBridgeProvider).openFile(tab);
            },
            onClose: () {
              ref.read(tabManagerProvider.notifier).closeTab(index);
            },
          );
        },
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final EditorFile file;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onClose;

  const _Tab({
    required this.file,
    required this.isActive,
    required this.onTap,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final icon = _fileIcon(file.name);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 80, maxWidth: 200),
        decoration: BoxDecoration(
          color: isActive ? AppColors.tabActive : AppColors.tabInactive,
          border: Border(
            top: BorderSide(
              color: isActive ? AppColors.accent : Colors.transparent,
              width: 1,
            ),
            right: const BorderSide(color: AppColors.tabBorder, width: 1),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Language icon dot
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(right: 6),
              decoration: BoxDecoration(
                color: icon.color,
                shape: BoxShape.circle,
              ),
            ),

            // Filename
            Flexible(
              child: Text(
                file.name,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: isActive
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontStyle: file.isDirty ? FontStyle.italic : FontStyle.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),

            const SizedBox(width: 6),

            // Dirty indicator / close button
            SizedBox(
              width: 16,
              height: 16,
              child: file.isDirty
                  ? Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.textSecondary,
                        shape: BoxShape.circle,
                      ),
                    )
                  : InkWell(
                      onTap: onClose,
                      borderRadius: BorderRadius.circular(3),
                      child: const Icon(
                        Icons.close,
                        size: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  _FileIconData _fileIcon(String filename) {
    final ext = filename.split('.').last.toLowerCase();
    const map = <String, _FileIconData>{
      'dart':  _FileIconData(AppColors.fileDart),
      'js':    _FileIconData(AppColors.fileJs),
      'jsx':   _FileIconData(AppColors.fileJs),
      'ts':    _FileIconData(AppColors.fileTs),
      'tsx':   _FileIconData(AppColors.fileTs),
      'py':    _FileIconData(AppColors.filePy),
      'html':  _FileIconData(AppColors.fileHtml),
      'css':   _FileIconData(AppColors.fileCss),
      'json':  _FileIconData(Color(0xFFE5C07B)),
      'md':    _FileIconData(Color(0xFF98C379)),
      'yaml':  _FileIconData(Color(0xFFE06C75)),
      'sh':    _FileIconData(Color(0xFF56B6C2)),
    };
    return map[ext] ?? const _FileIconData(AppColors.textMuted);
  }
}

class _FileIconData {
  final Color color;
  const _FileIconData(this.color);
}

// ─── Welcome Screen ───────────────────────────────────────────────

class _WelcomeScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      color: AppColors.bg0,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Logo
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.accent.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.code,
                color: AppColors.accent,
                size: 36,
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'DroidCode',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Code editor for Android',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 40),

            // Quick actions
            _WelcomeAction(
              icon: Icons.folder_open_outlined,
              label: 'Open Folder',
              shortcut: 'Ctrl+K Ctrl+O',
              onTap: () async {
                await ref.read(fileSystemProvider.notifier).openFolder();
              },
            ),
            _WelcomeAction(
              icon: Icons.insert_drive_file_outlined,
              label: 'New File',
              shortcut: 'Ctrl+N',
              onTap: () {},
            ),
            _WelcomeAction(
              icon: Icons.terminal,
              label: 'Open Terminal',
              shortcut: 'Ctrl+`',
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final String shortcut;
  final VoidCallback onTap;

  const _WelcomeAction({
    required this.icon,
    required this.label,
    required this.shortcut,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 280,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              shortcut,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
