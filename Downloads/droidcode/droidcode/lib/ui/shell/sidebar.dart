import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import 'app_shell.dart';
import '../explorer/file_tree.dart';
import '../../core/fs/file_system.dart';

class SidebarPanel extends ConsumerWidget {
  final double width;
  final SidebarView view;
  final void Function(String path) onFileOpen;

  const SidebarPanel({
    super.key,
    required this.width,
    required this.view,
    required this.onFileOpen,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: width,
      color: AppColors.bg1,
      child: switch (view) {
        SidebarView.explorer => _ExplorerView(onFileOpen: onFileOpen),
        SidebarView.search   => const _SearchView(),
        SidebarView.git      => const _GitView(),
        SidebarView.extensions => const _ExtensionsView(),
      },
    );
  }
}

// ─── Explorer View ────────────────────────────────────────────────

class _ExplorerView extends ConsumerWidget {
  final void Function(String path) onFileOpen;
  const _ExplorerView({required this.onFileOpen});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fs = ref.watch(fileSystemProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        _SidebarHeader(
          title: 'EXPLORER',
          actions: [
            _HeaderAction(
              icon: Icons.create_new_folder_outlined,
              tooltip: 'New Folder',
              onTap: () {},
            ),
            _HeaderAction(
              icon: Icons.note_add_outlined,
              tooltip: 'New File',
              onTap: () {},
            ),
            _HeaderAction(
              icon: Icons.refresh,
              tooltip: 'Refresh',
              onTap: () => ref.read(fileSystemProvider.notifier).refreshProject(),
            ),
            _HeaderAction(
              icon: Icons.folder_open_outlined,
              tooltip: 'Open Folder',
              onTap: () => ref.read(fileSystemProvider.notifier).openFolder(),
            ),
          ],
        ),

        // Content
        Expanded(
          child: fs.isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.accent,
                    strokeWidth: 2,
                  ),
                )
              : fs.hasProject
                  ? FileTree(
                      rootNode: fs.rootNode!,
                      onFileOpen: onFileOpen,
                    )
                  : _EmptyExplorer(
                      onOpenFolder: () =>
                          ref.read(fileSystemProvider.notifier).openFolder(),
                    ),
        ),
      ],
    );
  }
}

class _EmptyExplorer extends StatelessWidget {
  final VoidCallback onOpenFolder;
  const _EmptyExplorer({required this.onOpenFolder});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'No folder opened',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: onOpenFolder,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'Open Folder',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Search View ──────────────────────────────────────────────────

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SidebarHeader(title: 'SEARCH'),
        Padding(
          padding: const EdgeInsets.all(8),
          child: _SearchField(
            controller: _controller,
            hint: 'Search',
            onSubmitted: (query) {
              // TODO: implement find in files
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: _SearchField(
            controller: TextEditingController(),
            hint: 'Replace',
            onSubmitted: (_) {},
          ),
        ),
        const Expanded(
          child: Center(
            child: Text(
              'Type to search in files',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final void Function(String) onSubmitted;

  const _SearchField({
    required this.controller,
    required this.hint,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.bg0,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        controller: controller,
        onSubmitted: onSubmitted,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13,
          fontFamily: 'monospace',
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 13,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          isDense: true,
        ),
      ),
    );
  }
}

// ─── Git View ─────────────────────────────────────────────────────

class _GitView extends StatelessWidget {
  const _GitView();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SidebarHeader(
          title: 'SOURCE CONTROL',
          actions: [
            _HeaderAction(
              icon: Icons.refresh,
              tooltip: 'Refresh',
              onTap: () {},
            ),
            _HeaderAction(
              icon: Icons.check,
              tooltip: 'Commit',
              onTap: () {},
            ),
          ],
        ),
        const Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.call_split, color: AppColors.textMuted, size: 32),
                SizedBox(height: 8),
                Text(
                  'Git integration',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                SizedBox(height: 4),
                Text(
                  'Coming in Phase 3',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Extensions View ──────────────────────────────────────────────

class _ExtensionsView extends StatelessWidget {
  const _ExtensionsView();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SidebarHeader(title: 'EXTENSIONS'),
        const Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.extension, color: AppColors.textMuted, size: 32),
                SizedBox(height: 8),
                Text(
                  'Extension marketplace',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                SizedBox(height: 4),
                Text(
                  'Coming in Phase 6',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Shared Sidebar Widgets ───────────────────────────────────────

class _SidebarHeader extends StatelessWidget {
  final String title;
  final List<_HeaderAction> actions;

  const _SidebarHeader({
    required this.title,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 35,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                letterSpacing: 0.5,
              ),
            ),
          ),
          ...actions.map((a) => Padding(
                padding: const EdgeInsets.only(left: 4),
                child: InkWell(
                  onTap: a.onTap,
                  borderRadius: BorderRadius.circular(4),
                  child: Tooltip(
                    message: a.tooltip,
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: Icon(a.icon, size: 16, color: AppColors.textSecondary),
                    ),
                  ),
                ),
              )),
        ],
      ),
    );
  }
}

class _HeaderAction {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _HeaderAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });
}
