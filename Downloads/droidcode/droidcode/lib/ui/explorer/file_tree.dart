import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../../core/fs/file_system.dart';

// ─── Expanded state provider ───────────────────────────────────────
final _expandedProvider = StateProvider<Set<String>>((ref) => {});

class FileTree extends ConsumerWidget {
  final FileNode rootNode;
  final void Function(String path) onFileOpen;

  const FileTree({
    super.key,
    required this.rootNode,
    required this.onFileOpen,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expanded = ref.watch(_expandedProvider);

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Root folder label
        _FolderRow(
          node: rootNode,
          depth: 0,
          isExpanded: expanded.contains(rootNode.path),
          onToggle: () => _toggle(ref, rootNode.path),
          onFileOpen: onFileOpen,
        ),
        if (expanded.contains(rootNode.path))
          ..._buildChildren(rootNode.children, 1, ref, expanded),
      ],
    );
  }

  List<Widget> _buildChildren(
    List<FileNode> nodes,
    int depth,
    WidgetRef ref,
    Set<String> expanded,
  ) {
    final widgets = <Widget>[];

    for (final node in nodes) {
      if (node.isHidden) continue;

      if (node.isDirectory) {
        widgets.add(_FolderRow(
          node: node,
          depth: depth,
          isExpanded: expanded.contains(node.path),
          onToggle: () => _toggle(ref, node.path),
          onFileOpen: onFileOpen,
        ));
        if (expanded.contains(node.path)) {
          widgets.addAll(
            _buildChildren(node.children, depth + 1, ref, expanded),
          );
        }
      } else {
        widgets.add(_FileRow(
          node: node,
          depth: depth,
          onTap: () => onFileOpen(node.path),
        ));
      }
    }

    return widgets;
  }

  void _toggle(WidgetRef ref, String path) {
    ref.read(_expandedProvider.notifier).update((state) {
      final copy = Set<String>.from(state);
      if (copy.contains(path)) {
        copy.remove(path);
      } else {
        copy.add(path);
      }
      return copy;
    });
  }
}

// ─── Folder Row ───────────────────────────────────────────────────

class _FolderRow extends ConsumerWidget {
  final FileNode node;
  final int depth;
  final bool isExpanded;
  final VoidCallback onToggle;
  final void Function(String) onFileOpen;

  const _FolderRow({
    required this.node,
    required this.depth,
    required this.isExpanded,
    required this.onToggle,
    required this.onFileOpen,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: onToggle,
      onLongPress: () => _showContextMenu(context, ref),
      child: Container(
        height: 22,
        padding: EdgeInsets.only(left: (depth * 16.0) + 4),
        child: Row(
          children: [
            Icon(
              isExpanded ? Icons.expand_more : Icons.chevron_right,
              size: 16,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Icon(
              isExpanded ? Icons.folder_open : Icons.folder,
              size: 15,
              color: AppColors.fileFolder,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                node.name,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showContextMenu(BuildContext context, WidgetRef ref) {
    _showMenu(context, [
      _ContextMenuItem('New File', Icons.note_add_outlined, () {}),
      _ContextMenuItem('New Folder', Icons.create_new_folder_outlined, () {}),
      _ContextMenuItem('Rename', Icons.edit_outlined, () {}),
      _ContextMenuItem('Delete', Icons.delete_outline, () {}, danger: true),
    ]);
  }
}

// ─── File Row ─────────────────────────────────────────────────────

class _FileRow extends ConsumerWidget {
  final FileNode node;
  final int depth;
  final VoidCallback onTap;

  const _FileRow({
    required this.node,
    required this.depth,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iconData = _getFileIcon(node.extension);

    return GestureDetector(
      onTap: onTap,
      onLongPress: () => _showContextMenu(context),
      child: Container(
        height: 22,
        padding: EdgeInsets.only(left: (depth * 16.0) + 24),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(right: 7),
              decoration: BoxDecoration(
                color: iconData.color,
                shape: BoxShape.circle,
              ),
            ),
            Expanded(
              child: Text(
                node.name,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showContextMenu(BuildContext context) {
    _showMenu(context, [
      _ContextMenuItem('Open to Side', Icons.vertical_split_outlined, () {}),
      _ContextMenuItem('Rename', Icons.edit_outlined, () {}),
      _ContextMenuItem('Copy Path', Icons.copy_outlined, () {}),
      _ContextMenuItem('Delete', Icons.delete_outline, () {}, danger: true),
    ]);
  }

  _FileIconInfo _getFileIcon(String ext) {
    const map = <String, _FileIconInfo>{
      '.dart':  _FileIconInfo(AppColors.fileDart),
      '.js':    _FileIconInfo(AppColors.fileJs),
      '.jsx':   _FileIconInfo(AppColors.fileJs),
      '.ts':    _FileIconInfo(AppColors.fileTs),
      '.tsx':   _FileIconInfo(AppColors.fileTs),
      '.py':    _FileIconInfo(AppColors.filePy),
      '.html':  _FileIconInfo(AppColors.fileHtml),
      '.css':   _FileIconInfo(AppColors.fileCss),
      '.scss':  _FileIconInfo(Color(0xFFBF4080)),
      '.json':  _FileIconInfo(Color(0xFFE5C07B)),
      '.yaml':  _FileIconInfo(Color(0xFFE06C75)),
      '.yml':   _FileIconInfo(Color(0xFFE06C75)),
      '.md':    _FileIconInfo(Color(0xFF98C379)),
      '.sh':    _FileIconInfo(Color(0xFF56B6C2)),
      '.go':    _FileIconInfo(Color(0xFF00ADD8)),
      '.rs':    _FileIconInfo(Color(0xFFDEA584)),
      '.kt':    _FileIconInfo(Color(0xFF7F52FF)),
      '.java':  _FileIconInfo(Color(0xFFB07219)),
      '.cpp':   _FileIconInfo(Color(0xFF004482)),
      '.c':     _FileIconInfo(Color(0xFF555555)),
      '.rb':    _FileIconInfo(Color(0xFF701516)),
      '.php':   _FileIconInfo(Color(0xFF4F5D95)),
      '.swift': _FileIconInfo(Color(0xFFFFAC45)),
      '.xml':   _FileIconInfo(Color(0xFFF6822D)),
      '.sql':   _FileIconInfo(Color(0xFFDAA520)),
      '.toml':  _FileIconInfo(Color(0xFF9C4121)),
      '.lock':  _FileIconInfo(AppColors.textMuted),
      '.gitignore': _FileIconInfo(AppColors.textMuted),
    };
    return map[ext] ?? const _FileIconInfo(AppColors.textSecondary);
  }
}

class _FileIconInfo {
  final Color color;
  const _FileIconInfo(this.color);
}

// ─── Context Menu Helper ──────────────────────────────────────────

class _ContextMenuItem {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool danger;
  const _ContextMenuItem(this.label, this.icon, this.onTap, {this.danger = false});
}

void _showMenu(BuildContext context, List<_ContextMenuItem> items) {
  final RenderBox overlay =
      Overlay.of(context).context.findRenderObject() as RenderBox;

  showMenu(
    context: context,
    position: RelativeRect.fromRect(
      Rect.fromLTWH(0, 0, 200, 200),
      Offset.zero & overlay.size,
    ),
    color: const Color(0xFF3C3C3C),
    elevation: 8,
    items: items
        .map(
          (item) => PopupMenuItem(
            onTap: item.onTap,
            height: 32,
            child: Row(
              children: [
                Icon(
                  item.icon,
                  size: 15,
                  color: item.danger ? AppColors.error : AppColors.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 13,
                    color: item.danger ? AppColors.error : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        )
        .toList(),
  );
}
