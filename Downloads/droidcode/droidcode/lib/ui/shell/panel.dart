import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';

enum PanelTab { terminal, output, problems }

final _panelTabProvider = StateProvider<PanelTab>((ref) => PanelTab.terminal);

class PanelArea extends ConsumerWidget {
  const PanelArea({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(_panelTabProvider);

    return Container(
      color: AppColors.bg2,
      child: Column(
        children: [
          // ── Panel Tab Bar ──────────────────────────────────────
          Container(
            height: 35,
            decoration: const BoxDecoration(
              color: AppColors.bg2,
              border: Border(
                top: BorderSide(color: AppColors.border),
              ),
            ),
            child: Row(
              children: [
                _PanelTab(
                  label: 'TERMINAL',
                  isActive: currentTab == PanelTab.terminal,
                  onTap: () => ref
                      .read(_panelTabProvider.notifier)
                      .state = PanelTab.terminal,
                ),
                _PanelTab(
                  label: 'OUTPUT',
                  isActive: currentTab == PanelTab.output,
                  onTap: () => ref
                      .read(_panelTabProvider.notifier)
                      .state = PanelTab.output,
                ),
                _PanelTab(
                  label: 'PROBLEMS',
                  isActive: currentTab == PanelTab.problems,
                  onTap: () => ref
                      .read(_panelTabProvider.notifier)
                      .state = PanelTab.problems,
                ),
                const Spacer(),

                // Kill terminal button
                InkWell(
                  onTap: () {},
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(
                      Icons.add,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {},
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(
                      Icons.delete_outline,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Panel Content ──────────────────────────────────────
          Expanded(
            child: switch (currentTab) {
              PanelTab.terminal => const _TerminalView(),
              PanelTab.output   => const _OutputView(),
              PanelTab.problems => const _ProblemsView(),
            },
          ),
        ],
      ),
    );
  }
}

// ─── Terminal View ────────────────────────────────────────────────
// TODO Phase 3: Replace with xterm.js WebView + flutter_pty PTY

class _TerminalView extends StatefulWidget {
  const _TerminalView();

  @override
  State<_TerminalView> createState() => _TerminalViewState();
}

class _TerminalViewState extends State<_TerminalView> {
  final _outputLines = <String>[
    'DroidCode Terminal v1.0.0',
    'Terminal integration coming in Phase 3.',
    'Will use flutter_pty + xterm.js for a full PTY experience.',
    '',
    r'$ _',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1A1A1A),
      padding: const EdgeInsets.all(12),
      child: ListView.builder(
        itemCount: _outputLines.length,
        itemBuilder: (_, i) => Text(
          _outputLines[i],
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 13,
            color: Color(0xFFCCCCCC),
            height: 1.5,
          ),
        ),
      ),
    );
  }
}

// ─── Output View ──────────────────────────────────────────────────

class _OutputView extends StatelessWidget {
  const _OutputView();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1A1A1A),
      padding: const EdgeInsets.all(12),
      child: const Text(
        'No output yet.',
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 13,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}

// ─── Problems View ────────────────────────────────────────────────

class _ProblemsView extends StatelessWidget {
  const _ProblemsView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No problems detected.',
        style: TextStyle(
          fontSize: 12,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}

// ─── Panel Tab Button ─────────────────────────────────────────────

class _PanelTab extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _PanelTab({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        height: 35,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? AppColors.accent : Colors.transparent,
              width: 1,
            ),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isActive ? AppColors.textPrimary : AppColors.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
