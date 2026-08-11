/// The state behind edit mode: a list of blocks, and every way to change it.
///
/// Deliberately free of widgets and of Riverpod's `ref` in its logic, so the
/// rules an administrator will feel — what a drop does, what a resize snaps to,
/// what undo restores — are testable without pumping a canvas.
///
/// Nothing here talks to the server except [save] and [publish]. Every other
/// method mutates an in-memory list, which is why undo is instant and free:
/// blocks are immutable, so a past state is just a past list. See decision 36.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/admin_repository.dart';
import '../domain/homepage_layout_models.dart';

/// How many past states the editor keeps.
///
/// Bounded because a long session with a thumb on the resize control can
/// otherwise accumulate thousands of lists. Fifty is far past the point where
/// anyone undoes step by step rather than reloading.
const _undoDepth = 50;

/// Edit mode's whole state.
@immutable
class HomepageEditorState {
  /// Creates a state.
  const HomepageEditorState({
    this.blocks = const <HomepageDraftBlock>[],
    this.past = const <List<HomepageDraftBlock>>[],
    this.future = const <List<HomepageDraftBlock>>[],
    this.savedBlocks = const <HomepageDraftBlock>[],
    this.isLoading = false,
    this.isBusy = false,
    this.selectedId,
    this.failure,
  });

  /// The canvas as it stands.
  final List<HomepageDraftBlock> blocks;

  /// States that can be undone to, oldest first.
  final List<List<HomepageDraftBlock>> past;

  /// States that can be redone to, nearest first.
  final List<List<HomepageDraftBlock>> future;

  /// The canvas as the server last confirmed it.
  final List<HomepageDraftBlock> savedBlocks;

  /// Whether the draft is still being read.
  final bool isLoading;

  /// Whether a save or publish is in flight.
  final bool isBusy;

  /// Block whose properties sheet is open, if any.
  final String? selectedId;

  /// Last failure, for the bar to report.
  final String? failure;

  /// Whether anything has changed since the last save.
  ///
  /// Compared by content rather than by a flag, so an edit and its undo leave
  /// the editor genuinely clean instead of merely claiming to be dirty.
  bool get isDirty => !_sameBlocks(blocks, savedBlocks);

  /// Whether there is a previous state to return to.
  bool get canUndo => past.isNotEmpty;

  /// Whether an undone state can be reapplied.
  bool get canRedo => future.isNotEmpty;

  /// Blocks that name nothing, and so would compose nothing.
  List<HomepageDraftBlock> get incompleteBlocks =>
      blocks.where((block) => !block.isComplete).toList(growable: false);

  /// Whether publishing is allowed right now.
  ///
  /// An incomplete block blocks publishing but never saving: a half-built
  /// block should survive closing the editor, and only reaching a shopper is
  /// worth refusing.
  bool get canPublish => !isBusy && incompleteBlocks.isEmpty;

  /// The selected block, if it is still on the canvas.
  HomepageDraftBlock? get selected {
    if (selectedId == null) return null;
    for (final block in blocks) {
      if (block.id == selectedId) return block;
    }
    return null;
  }

  /// Copies the state, changing only what is named.
  HomepageEditorState copyWith({
    List<HomepageDraftBlock>? blocks,
    List<List<HomepageDraftBlock>>? past,
    List<List<HomepageDraftBlock>>? future,
    List<HomepageDraftBlock>? savedBlocks,
    bool? isLoading,
    bool? isBusy,
    Object? selectedId = _keep,
    Object? failure = _keep,
  }) {
    return HomepageEditorState(
      blocks: blocks ?? this.blocks,
      past: past ?? this.past,
      future: future ?? this.future,
      savedBlocks: savedBlocks ?? this.savedBlocks,
      isLoading: isLoading ?? this.isLoading,
      isBusy: isBusy ?? this.isBusy,
      selectedId: selectedId == _keep ? this.selectedId : selectedId as String?,
      failure: failure == _keep ? this.failure : failure as String?,
    );
  }
}

const _keep = Object();

/// Whether two canvases hold the same blocks in the same order.
bool _sameBlocks(List<HomepageDraftBlock> a, List<HomepageDraftBlock> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (!_sameBlock(a[i], b[i])) return false;
  }
  return true;
}

/// Whether two blocks would save identically.
///
/// Compared through `toJson` because that is exactly what the server is sent:
/// two blocks that serialize the same *are* the same edit, whatever else
/// differs about the objects.
///
/// Encoded rather than compared with `mapEquals`, which is shallow. The
/// payload nests — `style` and `translations` are both objects — so a shallow
/// compare found two equal-but-distinct nested maps unequal, and every block
/// therefore differed from itself. That made the editor claim unsaved work
/// permanently and grew the undo stack on edits that changed nothing.
bool _sameBlock(HomepageDraftBlock a, HomepageDraftBlock b) =>
    a.id == b.id && jsonEncode(a.toJson()) == jsonEncode(b.toJson());

/// Drives edit mode.
class HomepageEditorController extends ValueNotifier<HomepageEditorState> {
  /// Creates a controller reading and writing through [repository].
  HomepageEditorController({
    required AdminRepository? repository,
    String? countryCode,
    String Function()? newId,
    // Assigned here rather than as initializing formals: a named parameter
    // cannot be private, and both fields are.
    // ignore: prefer_initializing_formals
  }) : _repository = repository,
       // ignore: prefer_initializing_formals
       _countryCode = countryCode,
       _newId = newId ?? _defaultNewId,
       super(const HomepageEditorState());

  final AdminRepository? _repository;

  /// Market being composed. Null is the default layout every market falls
  /// back to, and is what the editor opens on.
  String? _countryCode;
  final String Function() _newId;

  /// Market currently being edited.
  String? get countryCode => _countryCode;

  static var _localCounter = 0;

  /// Identifier for a block that has never been saved.
  ///
  /// Local and obviously so. The server discards every identifier on save and
  /// rewrites the draft, so this only has to be unique on this canvas for the
  /// duration of this session.
  static String _defaultNewId() => 'new-${_localCounter++}';

  /// Loads the draft for this market.
  Future<void> load() async {
    final repository = _repository;
    if (repository == null) {
      value = value.copyWith(isLoading: false);
      return;
    }
    value = value.copyWith(isLoading: true, failure: null);
    try {
      final blocks = await repository.fetchHomepageDraft(
        countryCode: _countryCode,
      );
      value = HomepageEditorState(blocks: blocks, savedBlocks: blocks);
    } on Object catch (error) {
      value = value.copyWith(isLoading: false, failure: '$error');
    }
  }

  /// Applies [next] as a new state, remembering the one it replaces.
  ///
  /// Every editing method funnels through here, which is why undo covers all
  /// of them and cannot be forgotten for a new one. Redo is discarded on a
  /// fresh edit, because a branch nobody can navigate to is not a feature.
  void _apply(List<HomepageDraftBlock> next) {
    final past = [...value.past, value.blocks];
    value = value.copyWith(
      blocks: List.unmodifiable(next),
      past: past.length > _undoDepth
          ? past.sublist(past.length - _undoDepth)
          : past,
      future: const <List<HomepageDraftBlock>>[],
      failure: null,
    );
  }

  /// Moves the block at [from] so it sits at [to].
  void reorder(int from, int to) {
    final next = reorderedBlocks(value.blocks, from, to);
    if (identical(next, value.blocks)) return;
    _apply(next);
  }

  /// Adds a block at the end, or at [index] when one is given.
  HomepageDraftBlock insert({
    required BlockSource source,
    required BlockLook look,
    int? index,
  }) {
    final block = HomepageDraftBlock(
      id: _newId(),
      source: source,
      look: look,
      // A new block starts full width. Anything narrower is a decision the
      // administrator has not made yet, and a half-width block dropped into a
      // row it does not fill reads as a mistake rather than as a start.
      columnSpan: 12,
      rowSpan: look == BlockLook.banner ? 3 : 2,
    );
    final next = [...value.blocks];
    next.insert((index ?? next.length).clamp(0, next.length), block);
    _apply(next);
    return block;
  }

  /// Removes the block with [id].
  void remove(String id) {
    final next = value.blocks.where((block) => block.id != id).toList();
    if (next.length == value.blocks.length) return;
    _apply(next);
    if (value.selectedId == id) select(null);
  }

  /// Replaces the block with [id] using [change].
  void update(
    String id,
    HomepageDraftBlock Function(HomepageDraftBlock) change,
  ) {
    var touched = false;
    final next = [
      for (final block in value.blocks)
        if (block.id == id)
          () {
            final updated = change(block);
            touched = !_sameBlock(block, updated);
            return updated;
          }()
        else
          block,
    ];
    if (!touched) return;
    _apply(next);
  }

  /// Sets a block's authored width, snapped to an offered fraction.
  void resizeWidth(String id, int columnSpan) => update(
    id,
    (block) =>
        block.copyWith(columnSpan: nearestWidth(columnSpan.clamp(1, 12))),
  );

  /// Sets a block's authored height.
  void resizeHeight(String id, int rowSpan) =>
      update(id, (block) => block.copyWith(rowSpan: rowSpan.clamp(1, 6)));

  /// Widens or narrows a block by one offered step.
  ///
  /// The keyboard path, and the reason the grip snaps to the same set: a
  /// layout arrived at with arrow keys and one arrived at by dragging should
  /// be reachable from each other.
  void stepWidth(String id, {required bool wider}) => update(
    id,
    (block) => block.copyWith(
      columnSpan: adjacentWidth(block.columnSpan, wider: wider),
    ),
  );

  /// Opens or closes a block's properties.
  void select(String? id) => value = value.copyWith(selectedId: id);

  /// Returns to the previous state.
  void undo() {
    if (!value.canUndo) return;
    final past = [...value.past];
    final previous = past.removeLast();
    value = value.copyWith(
      blocks: previous,
      past: past,
      future: [value.blocks, ...value.future],
      failure: null,
    );
  }

  /// Reapplies an undone state.
  void redo() {
    if (!value.canRedo) return;
    final future = [...value.future];
    final next = future.removeAt(0);
    value = value.copyWith(
      blocks: next,
      past: [...value.past, value.blocks],
      future: future,
      failure: null,
    );
  }

  /// Writes the canvas to the draft.
  Future<bool> save() async {
    final repository = _repository;
    if (repository == null) return false;
    value = value.copyWith(isBusy: true, failure: null);
    try {
      await repository.saveHomepageDraft(
        value.blocks,
        countryCode: _countryCode,
      );
      value = value.copyWith(isBusy: false, savedBlocks: value.blocks);
      return true;
    } on Object catch (error) {
      value = value.copyWith(isBusy: false, failure: '$error');
      return false;
    }
  }

  /// Saves, then publishes, and reports what changed.
  ///
  /// Saving first is not an optimisation: publishing promotes whatever the
  /// *draft row* holds, so publishing without saving would push the last saved
  /// layout and leave the administrator looking at edits that silently did not
  /// ship.
  Future<LayoutChangeSummary?> publish({String? label}) async {
    final repository = _repository;
    if (repository == null) return null;
    if (!await save()) return null;
    value = value.copyWith(isBusy: true, failure: null);
    try {
      final summary = await repository.publishHomepageLayout(
        countryCode: _countryCode,
        label: label,
      );
      value = value.copyWith(isBusy: false);
      return summary;
    } on Object catch (error) {
      value = value.copyWith(isBusy: false, failure: '$error');
      return null;
    }
  }

  /// Switches to another market's draft, discarding unsaved work.
  ///
  /// Discarding is the honest behaviour and the caller confirms it first: a
  /// draft belongs to one market, so carrying edits across would silently
  /// author the Gulf Home from something composed for the default.
  Future<void> switchMarket(String? countryCode) async {
    if (countryCode == _countryCode) return;
    _countryCode = countryCode;
    value = const HomepageEditorState();
    await load();
  }

  /// Copies an archived revision over the draft. Never publishes.
  Future<bool> restore(String layoutId) async {
    final repository = _repository;
    if (repository == null) return false;
    value = value.copyWith(isBusy: true, failure: null);
    try {
      await repository.restoreHomepageLayout(layoutId);
      final blocks = await repository.fetchHomepageDraft(
        countryCode: _countryCode,
      );
      // The restored canvas is undoable back to what was on screen, so a
      // restore opened by mistake costs one tap rather than an afternoon.
      value = value.copyWith(
        blocks: blocks,
        past: [...value.past, value.blocks],
        future: const <List<HomepageDraftBlock>>[],
        savedBlocks: blocks,
        isBusy: false,
      );
      return true;
    } on Object catch (error) {
      value = value.copyWith(isBusy: false, failure: '$error');
      return false;
    }
  }

  /// Throws away every unsaved change.
  void discard() {
    value = HomepageEditorState(
      blocks: value.savedBlocks,
      savedBlocks: value.savedBlocks,
    );
  }
}

/// Where a dragged block would land if dropped at [index].
///
/// Dropping a block onto a position *after* its own shifts everything between
/// them back by one, so the index the drop reports is not the index the block
/// ends at. Computing it here keeps that arithmetic out of the canvas, which
/// is where it would otherwise be rediscovered for each of pointer and touch.
int dropIndexFor({required int dragged, required int target}) =>
    math.max(0, dragged < target ? target - 1 : target);
