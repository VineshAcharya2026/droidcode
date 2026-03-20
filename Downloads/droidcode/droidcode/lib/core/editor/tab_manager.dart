import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'monaco_bridge.dart';

// ─── Tab Manager State ────────────────────────────────────────────

class TabManagerState {
  final List<EditorFile> tabs;
  final int activeIndex;

  const TabManagerState({
    this.tabs = const [],
    this.activeIndex = -1,
  });

  EditorFile? get activeTab =>
      activeIndex >= 0 && activeIndex < tabs.length
          ? tabs[activeIndex]
          : null;

  bool get hasTabs => tabs.isNotEmpty;

  TabManagerState copyWith({
    List<EditorFile>? tabs,
    int? activeIndex,
  }) {
    return TabManagerState(
      tabs: tabs ?? this.tabs,
      activeIndex: activeIndex ?? this.activeIndex,
    );
  }
}

// ─── Tab Manager Notifier ─────────────────────────────────────────

class TabManagerNotifier extends StateNotifier<TabManagerState> {
  TabManagerNotifier() : super(const TabManagerState());

  // Open a file — if already open, switch to it
  void openFile(EditorFile file) {
    final existingIndex = state.tabs.indexWhere((t) => t.path == file.path);

    if (existingIndex >= 0) {
      state = state.copyWith(activeIndex: existingIndex);
      return;
    }

    final newTabs = [...state.tabs, file];
    state = state.copyWith(
      tabs: newTabs,
      activeIndex: newTabs.length - 1,
    );
  }

  // Switch to a tab by index
  void setActiveTab(int index) {
    if (index >= 0 && index < state.tabs.length) {
      state = state.copyWith(activeIndex: index);
    }
  }

  // Close a tab
  void closeTab(int index) {
    if (index < 0 || index >= state.tabs.length) return;

    final newTabs = List<EditorFile>.from(state.tabs)..removeAt(index);
    int newIndex = state.activeIndex;

    if (newTabs.isEmpty) {
      newIndex = -1;
    } else if (index <= state.activeIndex) {
      newIndex = (state.activeIndex - 1).clamp(0, newTabs.length - 1);
    } else {
      newIndex = newIndex.clamp(0, newTabs.length - 1);
    }

    state = state.copyWith(tabs: newTabs, activeIndex: newIndex);
  }

  // Close all tabs
  void closeAll() {
    state = const TabManagerState();
  }

  // Close other tabs
  void closeOthers(int keepIndex) {
    final kept = state.tabs[keepIndex];
    state = TabManagerState(tabs: [kept], activeIndex: 0);
  }

  // Mark active tab as dirty
  void markDirty(String path) {
    final index = state.tabs.indexWhere((t) => t.path == path);
    if (index < 0) return;

    final updatedTabs = List<EditorFile>.from(state.tabs);
    updatedTabs[index] = updatedTabs[index].copyWith(isDirty: true);
    state = state.copyWith(tabs: updatedTabs);
  }

  // Mark active tab as saved
  void markSaved(String path) {
    final index = state.tabs.indexWhere((t) => t.path == path);
    if (index < 0) return;

    final updatedTabs = List<EditorFile>.from(state.tabs);
    updatedTabs[index] = updatedTabs[index].copyWith(isDirty: false);
    state = state.copyWith(tabs: updatedTabs);
  }

  // Update file content in tab state
  void updateContent(String path, String content) {
    final index = state.tabs.indexWhere((t) => t.path == path);
    if (index < 0) return;

    final updatedTabs = List<EditorFile>.from(state.tabs);
    updatedTabs[index] = updatedTabs[index].copyWith(content: content, isDirty: true);
    state = state.copyWith(tabs: updatedTabs);
  }

  // Navigate to next/prev tab
  void nextTab() {
    if (state.tabs.isEmpty) return;
    final next = (state.activeIndex + 1) % state.tabs.length;
    state = state.copyWith(activeIndex: next);
  }

  void prevTab() {
    if (state.tabs.isEmpty) return;
    final prev = (state.activeIndex - 1 + state.tabs.length) % state.tabs.length;
    state = state.copyWith(activeIndex: prev);
  }
}

// ─── Provider ─────────────────────────────────────────────────────

final tabManagerProvider =
    StateNotifierProvider<TabManagerNotifier, TabManagerState>((ref) {
  return TabManagerNotifier();
});
