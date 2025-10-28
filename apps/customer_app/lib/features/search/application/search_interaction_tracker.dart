import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SearchInteractionType { mainCategory, subCategory }

class SearchInteractionEntry {
  const SearchInteractionEntry({
    required this.id,
    required this.label,
    required this.type,
    required this.timestamp,
    this.count = 1,
  });

  final String id;
  final String label;
  final SearchInteractionType type;
  final DateTime timestamp;
  final int count;

  SearchInteractionEntry copyWith({
    String? id,
    String? label,
    SearchInteractionType? type,
    DateTime? timestamp,
    int? count,
  }) {
    return SearchInteractionEntry(
      id: id ?? this.id,
      label: label ?? this.label,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      count: count ?? this.count,
    );
  }
}

class SearchInteractionState {
  const SearchInteractionState({
    this.recentEntries = const <SearchInteractionEntry>[],
    this.lastActivatedEntry,
    this.lastUpdated,
  });

  final List<SearchInteractionEntry> recentEntries;
  final SearchInteractionEntry? lastActivatedEntry;
  final DateTime? lastUpdated;

  SearchInteractionState copyWith({
    List<SearchInteractionEntry>? recentEntries,
    SearchInteractionEntry? lastActivatedEntry,
    DateTime? lastUpdated,
  }) {
    return SearchInteractionState(
      recentEntries: recentEntries ?? this.recentEntries,
      lastActivatedEntry: lastActivatedEntry ?? this.lastActivatedEntry,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class SearchInteractionTracker extends StateNotifier<SearchInteractionState> {
  SearchInteractionTracker() : super(const SearchInteractionState());

  static const int _maxEntries = 6;

  void recordMainCategoryTap({required String id, required String label}) {
    state = _record(
      id: id,
      label: label,
      type: SearchInteractionType.mainCategory,
      eventName: 'search_interaction.main_category_tap',
    );
  }

  void recordSubCategoryTap({required String id, required String label}) {
    state = _record(
      id: id,
      label: label,
      type: SearchInteractionType.subCategory,
      eventName: 'search_interaction.sub_category_tap',
    );
  }

  void recordRecentChipActivation(SearchInteractionEntry entry) {
    final updatedState = _record(
      id: entry.id,
      label: entry.label,
      type: entry.type,
      eventName: 'search_interaction.recent_chip_activation',
    );
    final updatedEntry = updatedState.recentEntries.firstWhere(
      (candidate) =>
          candidate.id == entry.id && candidate.type == entry.type,
      orElse: () => entry,
    );
    state = updatedState.copyWith(lastActivatedEntry: updatedEntry);
  }

  SearchInteractionState _record({
    required String id,
    required String label,
    required SearchInteractionType type,
    required String eventName,
  }) {
    if (id.isEmpty) return state;
    final now = DateTime.now();
    final entries = List<SearchInteractionEntry>.from(state.recentEntries);
    final existingIndex = entries.indexWhere(
      (entry) => entry.id == id && entry.type == type,
    );
    final baseLabel = label.isEmpty && existingIndex != -1
        ? entries[existingIndex].label
        : label;
    SearchInteractionEntry updatedEntry;

    if (existingIndex != -1) {
      final existing = entries.removeAt(existingIndex);
      updatedEntry = existing.copyWith(
        label: baseLabel,
        timestamp: now,
        count: existing.count + 1,
      );
    } else {
      updatedEntry = SearchInteractionEntry(
        id: id,
        label: baseLabel,
        type: type,
        timestamp: now,
      );
    }

    final next = <SearchInteractionEntry>[updatedEntry, ...entries];
    if (next.length > _maxEntries) {
      next.removeRange(_maxEntries, next.length);
    }
    developer.log('Recorded $baseLabel', name: eventName, error: id);
    return state.copyWith(
      recentEntries: next,
      lastUpdated: now,
    );
  }
}

final searchInteractionTrackerProvider =
    StateNotifierProvider<SearchInteractionTracker, SearchInteractionState>(
  (ref) => SearchInteractionTracker(),
);
