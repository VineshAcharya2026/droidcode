import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../../core/editor/monaco_bridge.dart';
import '../../core/editor/tab_manager.dart';
import '../../core/fs/file_system.dart';

class StatusBar extends ConsumerWidget {
  const StatusBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editorState = ref.watch(monacoBridgeProvider).state;
    final tabState = ref.watch(tabManagerProvider);
    final fsState = ref.watch(fileSystemProvider);
    final activeTab = tabState.activeTab;

    return Container(
      height: 22,
      color: AppColors.statusBar,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          // ── Left: Git branch ────────────────────────────────────
          _StatusItem(
            icon: Icons.call_split,
            label: 'main',
            onTap: () {},
          ),
          const _StatusDivider(),

          // ── Project name ─────────────────────────────────────────
          if (fsState.hasProject) ...[
            _StatusItem(
              icon: Icons.folder_outlined,
              label: fsState.projectName ?? '',
              onTap: () {},
            ),
            const _StatusDivider(),
          ],

          const Spacer(),

          // ── Right: Cursor position ───────────────────────────────
          if (activeTab != null) ...[
            _StatusText(
              'Ln ${editorState.cursor.line}, '
              'Col ${editorState.cursor.column}',
            ),
            const _StatusDivider(),

            // Language
            _StatusItem(
              label: activeTab.language.isEmpty ? 'Plain Text' : _languageLabel(activeTab.language),
              onTap: () {},
            ),
            const _StatusDivider(),

            // Encoding
            const _StatusText('UTF-8'),
            const _StatusDivider(),

            // Line endings
            const _StatusText('LF'),
          ] else ...[
            const _StatusText('DroidCode'),
          ],

          const SizedBox(width: 4),

          // ── Errors/Warnings indicator ────────────────────────────
          _StatusItem(
            icon: Icons.error_outline,
            label: '0',
            onTap: () {},
          ),
          _StatusItem(
            icon: Icons.warning_amber_outlined,
            label: '0',
            onTap: () {},
          ),
        ],
      ),
    );
  }

  String _languageLabel(String lang) {
    const labels = {
      'javascript': 'JavaScript',
      'typescript': 'TypeScript',
      'dart': 'Dart',
      'python': 'Python',
      'java': 'Java',
      'kotlin': 'Kotlin',
      'cpp': 'C++',
      'c': 'C',
      'csharp': 'C#',
      'go': 'Go',
      'rust': 'Rust',
      'html': 'HTML',
      'css': 'CSS',
      'json': 'JSON',
      'markdown': 'Markdown',
      'yaml': 'YAML',
      'shell': 'Shell Script',
      'plaintext': 'Plain Text',
    };
    return labels[lang] ?? lang;
  }
}

// ─── Status Bar Widgets ───────────────────────────────────────────

class _StatusItem extends StatelessWidget {
  final IconData? icon;
  final String label;
  final VoidCallback onTap;

  const _StatusItem({
    this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: AppColors.statusBarText),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.statusBarText,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusText extends StatelessWidget {
  final String text;
  const _StatusText(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          color: AppColors.statusBarText,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}

class _StatusDivider extends StatelessWidget {
  const _StatusDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 12,
      color: Colors.white24,
    );
  }
}
