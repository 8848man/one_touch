import 'dart:math' as math;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/album.dart';
import '../../../core/domain/album_rules.dart';
import '../../../design_system/design_system.dart';
import '../../../l10n/l10n.dart';
import '../../settings/application/settings_providers.dart';
import '../application/albums_controller.dart';
import '../application/media_providers.dart';
import 'album_dialogs.dart';
import 'album_name_formatter.dart';

/// Height of one album row (row + its vertical padding).
const double _kRowExtent = AppSize.listRowHeight + 4;

/// Space under the last row so the floating "새로운 앨범 추가" button never
/// covers it.
const double _kFabClearance = 96;

/// Rows have a fixed height (drag & drop and the move animation compute
/// positions from it), so their text grows at most this much (screens.md §5).
const double _kMaxRowTextScale = 1.35;

/// Album list (screens.md §3, reference 05–12). Used as a pushed route on
/// phones and as the left pane of the foldable split view ([onClose] set).
class AlbumListScreen extends ConsumerStatefulWidget {
  const AlbumListScreen({super.key, required this.onOpenSettings, this.onClose});

  final VoidCallback onOpenSettings;
  final VoidCallback? onClose;

  @override
  ConsumerState<AlbumListScreen> createState() => _AlbumListScreenState();
}

class _AlbumListScreenState extends ConsumerState<AlbumListScreen> with SingleTickerProviderStateMixin {
  final _openRow = ValueNotifier<Object?>(null);
  final _editController = TextEditingController();
  /// One scroll view for both sections: the active albums flow straight
  /// into the inactive ones (no divider).
  final _scroll = ScrollController();
  String? _editingId;
  bool _renaming = false;

  /// Album being dragged; every other row is dimmed meanwhile.
  String? _draggingId;

  /// Section the dragged album came from (true = active).
  bool _dragFromVisible = false;

  /// While dragging over the *other* section: where the album would land.
  _DropTarget? _dropTarget;

  Offset _pointer = Offset.zero;
  Offset _dragStartPointer = Offset.zero;
  Rect? _dragStartRect;

  /// A context inside each section's list, to cancel its drop animation.
  final _listContexts = <bool, BuildContext>{};
  final _listKey = GlobalKey();

  /// Height of a section header at the current text size (set in build).
  double _headerHeight = 0;
  Map<String, int> _counts = const {};

  // Row travelling between sections after a toggle or a cross-section drop.
  // Created in initState: a lazy controller first touched in dispose() would
  // look up the (already deactivated) ticker mode.
  late final AnimationController _flight;

  OverlayEntry? _flightEntry;
  Rect? _flightFrom;
  Rect? _flightTo;

  /// Album whose real row is hidden while its copy is flying there.
  String? _ghostId;

  /// Incremented to replay the two-pulse highlight on that album's row.
  final _flashTokens = <String, int>{};


  @override
  void initState() {
    super.initState();
    _flight = AnimationController(vsync: this, duration: AppMotion.move);
    // V15 — pick up folders created outside the app since the last visit.
    Future.microtask(() async {
      await ref.read(albumsProvider.notifier).syncWithGallery();
      ref.invalidate(mediaCountsProvider);
    });
  }

  @override
  void dispose() {
    _openRow.dispose();
    _editController.dispose();
    _scroll.dispose();
    _removeFlight();
    _flight.dispose();
    super.dispose();
  }

  void _startEdit(Album album) {
    setState(() {
      _editingId = album.id;
      _editController.text = album.displayName;
      _editController.selection = TextSelection(baseOffset: 0, extentOffset: album.displayName.length);
    });
  }

  void _cancelEdit() {
    if (_editingId != null && !_renaming) setState(() => _editingId = null);
  }

  /// V7 — also renames the device folder (one system confirmation).
  Future<void> _commitEdit(Album album) async {
    if (_renaming) return;
    final notifier = ref.read(albumsProvider.notifier);
    final value = _editController.text;
    if (normalizeAlbumName(value) == album.displayName) {
      _cancelEdit();
      return;
    }
    final error = notifier.validateName(value, exceptId: album.id);
    if (error != null) {
      _snack(albumNameErrorText(context.l10n, error));
      return;
    }
    setState(() => _renaming = true);
    RenameResult result;
    try {
      result = await notifier.rename(album.id, value);
    } catch (_) {
      result = RenameResult.denied;
    }
    if (!mounted) return;
    setState(() {
      _renaming = false;
      if (result != RenameResult.denied) _editingId = null;
    });
    switch (result) {
      case RenameResult.renamed:
        break;
      case RenameResult.nameOnly:
        _snack(context.l10n.renameNameOnly);
      case RenameResult.denied:
        _snack(Platform.isIOS ? context.l10n.iosRenameDenied : context.l10n.renameDenied);
    }
  }

  Future<void> _deleteFromEdit(Album album) async {
    await confirmDeleteAlbum(context, ref, album);
    if (mounted && !ref.read(albumsProvider).albums.any((a) => a.id == album.id)) {
      setState(() => _editingId = null);
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(albumsProvider);
    final counts = ref.watch(mediaCountsProvider).valueOrNull ?? const <String, int>{};
    final premium = ref.watch(premiumProvider);
    _counts = counts;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: context.l10n.back,
          onPressed: widget.onClose ??
              () {
                Navigator.maybePop(context);
              },
        ),
        actions: [
          IconButton(icon: const Icon(Icons.settings_outlined), tooltip: context.l10n.settings, onPressed: widget.onOpenSettings),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: PillButton(
        icon: Icons.add,
        label: context.l10n.newAlbumTitle,
        onPressed: () => showCreateAlbumFlow(context, ref),
      ),
      body: Listener(
        // Tracks the finger during a reorder drag to detect a drop on the
        // other section (drag & drop between "켜 둔" and "꺼 둔").
        onPointerDown: (e) => _pointer = e.position,
        onPointerMove: _onPointerMove,
        onPointerUp: (e) => _pointer = e.position,
        child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          _openRow.value = null;
          _cancelEdit();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.xl, AppSpace.l, AppSpace.m),
              child: Text(context.l10n.albumListTitle, style: AppText.title),
            ),
            if (state.albums.isEmpty)
              Expanded(
                child: Center(
                  child: Text(context.l10n.noAlbums, style: const TextStyle(color: AppColors.onSurfaceMuted)),
                ),
              )
            else
              Expanded(child: _sections(context, state, counts, premium: premium)),
          ],
        ),
      ),
      ),
    );
  }

  /// "켜 둔 앨범" header, its rows, "꺼 둔 앨범" header, its rows — all in one
  /// scroll view. Rows have a fixed height, so every position below is
  /// computed from [_headerHeight] and [_kRowExtent].
  Widget _sections(BuildContext context, AlbumsState state, Map<String, int> counts, {required bool premium}) {
    _headerHeight = _sectionHeaderHeight(context);
    final target = _dropTarget;
    return Stack(
      children: [
        Scrollbar(
          controller: _scroll,
          child: CustomScrollView(
            key: _listKey,
            controller: _scroll,
            slivers: [
              SliverToBoxAdapter(
                child: _SectionHeader(
                  height: _headerHeight,
                  title: context.l10n.activeAlbums,
                  count: premium
                      ? '${state.visible.length}'
                      : '${state.visible.length}/$kFreeActiveAlbumLimit',
                  highlighted: target?.visible == true,
                ),
              ),
              if (state.visible.isEmpty)
                SliverToBoxAdapter(child: _EmptySection(message: context.l10n.activeEmpty))
              else
                _section(albums: state.visible, visible: true, counts: counts),
              SliverToBoxAdapter(
                child: _SectionHeader(
                  height: _headerHeight,
                  title: context.l10n.inactiveAlbums,
                  count: '${state.hidden.length}',
                  highlighted: target?.visible == false,
                ),
              ),
              if (state.hidden.isEmpty)
                SliverToBoxAdapter(child: _EmptySection(message: context.l10n.inactiveEmpty))
              else
                _section(albums: state.hidden, visible: false, counts: counts),
              const SliverToBoxAdapter(child: SizedBox(height: _kFabClearance)),
            ],
          ),
        ),
        // Where a row dragged from the other section will land.
        if (target != null)
          AnimatedBuilder(
            animation: _scroll,
            builder: (context, _) {
              final offset = _scroll.hasClients ? _scroll.offset : 0.0;
              return Positioned(
                left: AppSpace.l,
                right: AppSpace.l,
                top: math.max(0, _rowTop(target.visible, target.index) - offset - 1.5),
                child: IgnorePointer(
                  child: Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  /// Height of the active rows (one empty-state row when there are none).
  double _activeBodyHeight(AlbumsState state) =>
      state.visible.isEmpty ? _kRowExtent : state.visible.length * _kRowExtent;

  /// Top of the "꺼 둔 앨범" header, in scroll-content coordinates.
  double _inactiveHeaderTop(AlbumsState state) => _headerHeight + _activeBodyHeight(state);

  /// Top of row [index] of a section, in scroll-content coordinates.
  double _rowTop(bool visible, int index) {
    final state = ref.read(albumsProvider);
    final first = visible ? _headerHeight : _inactiveHeaderTop(state) + _headerHeight;
    return first + index * _kRowExtent;
  }

  /// Height of a [_SectionHeader] at the current text size.
  double _sectionHeaderHeight(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(text: 'Ag', style: AppText.label.copyWith(fontWeight: FontWeight.w600)),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final height = painter.height + AppSpace.l + AppSpace.xs;
    painter.dispose();
    return height;
  }

  // ── Drag & drop between sections ─────────────────────────────────────────

  Rect? _globalRect(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  /// Where an album's row is on screen, computed from its section, index and
  /// the scroll offset (no keys). Null when the row is scrolled out of view.
  Rect? _rectOf(String id) {
    final state = ref.read(albumsProvider);
    final album = state.albums.where((a) => a.id == id).firstOrNull;
    final list = _globalRect(_listKey);
    if (album == null || list == null) return null;
    final visible = album.isVisible;
    final index = (visible ? state.visible : state.hidden).indexWhere((a) => a.id == id);
    final offset = _scroll.hasClients ? _scroll.offset : 0.0;
    final rect = Rect.fromLTWH(list.left, list.top + _rowTop(visible, index) - offset, list.width, _kRowExtent);
    return rect.overlaps(list) ? rect : null;
  }

  void _onPointerMove(PointerMoveEvent e) {
    _pointer = e.position;
    if (_draggingId == null) return;
    final list = _globalRect(_listKey);
    _DropTarget? next;
    if (list != null && list.contains(e.position)) {
      final state = ref.read(albumsProvider);
      final offset = _scroll.hasClients ? _scroll.offset : 0.0;
      final y = e.position.dy - list.top + offset;
      // The "꺼 둔 앨범" header is the boundary; only the section the album
      // did NOT come from is a drop target.
      final overInactive = y >= _inactiveHeaderTop(state);
      if (_dragFromVisible && overInactive) {
        final first = _rowTop(false, 0);
        next = _DropTarget(visible: false, index: ((y - first) / _kRowExtent).round().clamp(0, state.hidden.length));
      } else if (!_dragFromVisible && !overInactive) {
        final first = _rowTop(true, 0);
        next = _DropTarget(visible: true, index: ((y - first) / _kRowExtent).round().clamp(0, state.visible.length));
      }
    }
    if (next != _dropTarget) setState(() => _dropTarget = next);
  }

  void _onReorderStart(List<Album> albums, bool visible, int index) {
    HapticFeedback.mediumImpact();
    _openRow.value = null;
    final id = albums[index].id;
    _dragStartPointer = _pointer;
    _dragStartRect = _rectOf(id);
    setState(() {
      _draggingId = id;
      _dragFromVisible = visible;
      _dropTarget = null;
    });
  }

  /// Finger lifted. A drop on the other section cancels the list's own drop
  /// animation and flies the row into its new slot instead.
  void _onReorderEnd() {
    final id = _draggingId;
    final target = _dropTarget;
    final startRect = _dragStartRect;
    setState(() {
      _draggingId = null;
      _dropTarget = null;
    });
    if (id == null || target == null) return;
    final notifier = ref.read(albumsProvider.notifier);
    if (target.visible && !notifier.canActivateMore) {
      // Let the row fall back into place, then explain the limit (V13).
      Future<void>.delayed(AppMotion.snap, () {
        if (mounted) showFreeLimitDialog(context);
      });
      return;
    }
    final listContext = _listContexts[_dragFromVisible];
    if (listContext != null && listContext.mounted) SliverReorderableList.maybeOf(listContext)?.cancelReorder();
    final album = ref.read(albumsProvider).albums.firstWhere((a) => a.id == id);
    // Where the dragged copy was when the finger lifted.
    final from = startRect?.shift(Offset(0, _pointer.dy - _dragStartPointer.dy));
    _moveWithFlight(album, visible: target.visible, index: target.index, from: from);
  }

  // ── Toggle / drop → flight → highlight ───────────────────────────────────

  Future<void> _toggle(Album album, bool visible) async {
    final notifier = ref.read(albumsProvider.notifier);
    if (visible && !notifier.canActivateMore) {
      await showFreeLimitDialog(context);
      return;
    }
    final index = visible ? ref.read(albumsProvider).visible.length : 0;
    await _moveWithFlight(album, visible: visible, index: index, from: _rectOf(album.id));
  }

  /// Moves [album] to the other section, shows a copy of the row travelling
  /// from [from] to its new slot (0.5 s, accelerating, lifted look), then
  /// pulses the row twice so the change is easy to spot (screens.md §3).
  Future<void> _moveWithFlight(Album album, {required bool visible, required int index, Rect? from}) async {
    _finishFlight();
    final moved = album.copyWith(isVisible: visible);
    if (from != null) _showFlight(moved, from);
    setState(() => _ghostId = album.id);

    final ok = await ref.read(albumsProvider.notifier).moveToSection(album.id, visible: visible, index: index);
    if (!mounted) return;
    if (!ok) {
      _finishFlight();
      await showFreeLimitDialog(context);
      return;
    }

    // Let the lists rebuild, bring the new slot into view, then measure it.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    _reveal(visible: visible, index: index.clamp(0, (visible ? ref.read(albumsProvider).visible : ref.read(albumsProvider).hidden).length - 1));
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;

    final to = _rectOf(album.id);
    if (from != null && to != null && _flightEntry != null) {
      _flightTo = to;
      await _flight.forward(from: 0).orCancel.catchError((_) {});
    }
    if (!mounted) return;
    _finishFlight();
    setState(() => _flashTokens[album.id] = (_flashTokens[album.id] ?? 0) + 1);
  }

  /// Scrolls the list so row [index] of a section is fully visible.
  void _reveal({required bool visible, required int index}) {
    if (!_scroll.hasClients || index < 0) return;
    final position = _scroll.position;
    final top = _rowTop(visible, index);
    final bottom = top + _kRowExtent;
    double? target;
    if (top < position.pixels) {
      target = top;
    } else if (bottom > position.pixels + position.viewportDimension) {
      target = bottom - position.viewportDimension;
    }
    if (target != null) _scroll.jumpTo(target.clamp(position.minScrollExtent, position.maxScrollExtent));
  }

  void _showFlight(Album album, Rect from) {
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    _flightFrom = from;
    _flightTo = from;
    _flight.value = 0;
    final copy = _AlbumRow(
      index: 0,
      album: album,
      countLabel: formatMediaCount(_counts[album.folderName] ?? 0),
      openRow: _openRow,
      editing: false,
      editController: _editController,
      busy: false,
      lifted: true,
      onToggle: (_) {},
      onEdit: () {},
      onCommitEdit: () {},
      onDelete: () {},
      onDeleteFromEdit: () {},
    );
    _flightEntry = OverlayEntry(
      builder: (context) {
        final overlayBox = overlay.context.findRenderObject() as RenderBox?;
        return AnimatedBuilder(
          animation: _flight,
          builder: (context, child) {
            final t = AppMotion.moveCurve.transform(_flight.value);
            final rect = Rect.lerp(_flightFrom, _flightTo, t)!;
            final origin = overlayBox == null ? Offset.zero : overlayBox.globalToLocal(Offset.zero);
            return Positioned.fromRect(rect: rect.shift(origin), child: child!);
          },
          child: IgnorePointer(child: _liftedRow(copy, const AlwaysStoppedAnimation<double>(1))),
        );
      },
    );
    overlay.insert(_flightEntry!);
  }

  void _removeFlight() {
    _flightEntry?.remove();
    _flightEntry?.dispose();
    _flightEntry = null;
  }

  void _finishFlight() {
    if (_flight.isAnimating) _flight.stop();
    _removeFlight();
    if (_ghostId != null && mounted) setState(() => _ghostId = null);
  }

  /// One reorderable section (a sliver of the shared scroll view). Dragging
  /// starts with a long press on the handle; the lifted row is highlighted,
  /// the others are dimmed and the phone gives a short vibration
  /// (screens.md §3). Dropping on the other section moves the album there.
  Widget _section({
    required List<Album> albums,
    required bool visible,
    required Map<String, int> counts,
  }) {
    final notifier = ref.read(albumsProvider.notifier);
    Widget row(int index, {bool lifted = false}) => _buildRow(albums, counts, index, lifted: lifted);
    return SliverReorderableList(
      itemCount: albums.length,
      // Rebuild the lifted row with a tinted background instead of reusing
      // [child], whose background is the plain surface color.
      proxyDecorator: (child, index, animation) => _liftedRow(row(index, lifted: true), animation),
      onReorderStart: (index) => _onReorderStart(albums, visible, index),
      onReorderEnd: (_) => _onReorderEnd(),
      onReorder: (oldIndex, newIndex) =>
          notifier.reorderSection(visible: visible, oldIndex: oldIndex, newIndex: newIndex),
      itemBuilder: (context, index) {
        // A context inside this list, to cancel its drop animation.
        _listContexts[visible] = context;
        return row(index);
      },
    );
  }

  Widget _buildRow(List<Album> albums, Map<String, int> counts, int index, {bool lifted = false}) {
    final album = albums[index];
    return _AlbumRow(
      key: lifted ? null : ValueKey(album.id),
      lifted: lifted,
      ghost: !lifted && album.id == _ghostId,
      flashToken: _flashTokens[album.id] ?? 0,
      index: index,
      album: album,
      countLabel: formatMediaCount(counts[album.folderName] ?? 0),
      openRow: _openRow,
      editing: album.id == _editingId,
      editController: _editController,
      busy: _renaming,
      dimmed: _draggingId != null && _draggingId != album.id,
      onToggle: (v) => _toggle(album, v),
      onEdit: () => _startEdit(album),
      onCommitEdit: () => _commitEdit(album),
      onDelete: () => confirmDeleteAlbum(context, ref, album),
      onDeleteFromEdit: () => _deleteFromEdit(album),
    );
  }

  /// The row being dragged: slightly larger, lifted, tinted with an accent
  /// outline.
  Widget _liftedRow(Widget child, Animation<double> animation) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(animation.value);
        return Transform.scale(
          scale: 1 + 0.03 * t,
          child: Material(
            elevation: 10 * t,
            shadowColor: AppColors.primary.withValues(alpha: 0.45),
            color: Color.lerp(AppColors.surface, AppColors.primaryTint, t),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.m),
              side: BorderSide(color: AppColors.primary.withValues(alpha: t), width: 1.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count, required this.height, this.highlighted = false});

  final String title;
  final String count;

  /// Fixed so row positions can be computed (see `_sectionHeaderHeight`).
  final double height;

  /// A row dragged from the other section is over this one.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppMotion.fast,
      height: height,
      color: highlighted ? AppColors.primaryTint : Colors.transparent,
      padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.l, AppSpace.l, AppSpace.xs),
      alignment: Alignment.bottomLeft,
      child: Row(
        children: [
          Text(
            title,
            style: AppText.label.copyWith(
              color: highlighted ? AppColors.primary : AppColors.onSurfaceMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: AppSpace.s),
          Text(count, style: AppText.label.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _kRowExtent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.l),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.label.copyWith(color: AppColors.onSurfaceMuted),
          ),
        ),
      ),
    );
  }
}

class _AlbumRow extends StatelessWidget {
  const _AlbumRow({
    super.key,
    required this.index,
    required this.album,
    required this.countLabel,
    required this.openRow,
    required this.editing,
    required this.editController,
    required this.onToggle,
    required this.onEdit,
    required this.onCommitEdit,
    required this.onDelete,
    required this.onDeleteFromEdit,
    required this.busy,
    this.dimmed = false,
    this.lifted = false,
    this.ghost = false,
    this.flashToken = 0,
  });

  final int index;
  final Album album;
  final String? countLabel;
  final ValueNotifier<Object?> openRow;
  final bool editing;
  final TextEditingController editController;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onCommitEdit;
  final VoidCallback onDelete;
  final VoidCallback onDeleteFromEdit;
  final bool busy;

  /// Another row is being dragged.
  final bool dimmed;

  /// This is the copy that follows the finger while dragging.
  final bool lifted;

  /// Hidden while its flying copy is on the way here.
  final bool ghost;

  /// Each increment plays the two-pulse highlight once.
  final int flashToken;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _kMaxRowTextScale,
      child: Opacity(
      opacity: ghost ? 0 : 1,
      child: AnimatedOpacity(
      opacity: dimmed ? 0.3 : 1,
      duration: AppMotion.fast,
      child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs, vertical: 2),
      child: _Flash(
      token: flashToken,
      child: SwipeActionRow(
        id: album.id,
        openId: openRow,
        enabled: !editing,
        highlighted: lifted,
        actions: [
          SwipeAction(
            icon: Icons.edit_outlined,
            label: context.l10n.editName,
            color: AppColors.primarySoft,
            onPressed: onEdit,
          ),
          SwipeAction(
            icon: Icons.delete_outline,
            label: context.l10n.delete,
            color: AppColors.primary,
            iconColor: Colors.white,
            onPressed: onDelete,
          ),
        ],
        child: SizedBox(
          height: AppSize.listRowHeight,
          child: Padding(
            padding: const EdgeInsets.only(left: AppSpace.m),
            child: Row(
              children: [
                Switch(value: album.isVisible, onChanged: onToggle),
                const SizedBox(width: AppSpace.m),
                Expanded(
                  child: editing
                      ? TextField(
                          controller: editController,
                          autofocus: true,
                          inputFormatters: const [AlbumNameFormatter()],
                          textInputAction: TextInputAction.done,
                          enabled: !busy,
                          onSubmitted: (_) => onCommitEdit(),
                          style: AppText.body,
                          decoration: const InputDecoration(
                            isDense: true,
                            filled: true,
                            fillColor: AppColors.inputFill,
                            counterText: '',
                            contentPadding: EdgeInsets.symmetric(horizontal: AppSpace.s, vertical: AppSpace.s),
                          ),
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Tapping exactly on the name starts editing (screens.md §3).
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: onEdit,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Text(
                                  album.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.body,
                                ),
                              ),
                            ),
                            // Imported albums show where they live on the device (R2).
                            if (album.isImported && album.relativePath != null)
                              Text(
                                _trimSlash(album.relativePath!),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.caption,
                              ),
                          ],
                        ),
                ),
                if (editing) ...[
                  const SizedBox(width: AppSpace.s),
                  busy
                      ? const SizedBox(
                          width: 40,
                          height: 40,
                          child: Padding(
                            padding: EdgeInsets.all(10),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton.filled(
                          tooltip: context.l10n.save,
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.m)),
                          ),
                          icon: const Icon(Icons.check),
                          onPressed: onCommitEdit,
                        ),
                  Padding(
                    padding: const EdgeInsets.only(left: AppSpace.xs, right: AppSpace.s),
                    child: IconButton(
                      tooltip: context.l10n.deleteAlbumTitle,
                      icon: const Icon(Icons.delete_outline, color: AppColors.primary),
                      onPressed: busy ? null : onDeleteFromEdit,
                    ),
                  ),
                ] else ...[
                  if (countLabel != null) Text(countLabel!, style: AppText.caption),
                  // Long press on the handle starts dragging (with vibration).
                  AppDelayedDragStartListener(
                    index: index,
                    child: const Padding(
                      padding: EdgeInsets.all(AppSpace.m),
                      child: Icon(Icons.drag_handle, color: AppColors.onSurface),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      ),
      ),
      ),
      ),
    );
  }
}

/// Where a dragged album would land in the other section.
@immutable
class _DropTarget {
  const _DropTarget({required this.visible, required this.index});

  final bool visible;
  final int index;

  @override
  bool operator ==(Object other) => other is _DropTarget && other.visible == visible && other.index == index;

  @override
  int get hashCode => Object.hash(visible, index);
}

/// Two highlight pulses (fade in, fade out, twice) over a row that just
/// moved, so the change is easy to notice.
class _Flash extends StatefulWidget {
  const _Flash({required this.token, required this.child});

  final int token;
  final Widget child;

  @override
  State<_Flash> createState() => _FlashState();
}

class _FlashState extends State<_Flash> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: AppMotion.flash);

  @override
  void didUpdateWidget(_Flash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.token != oldWidget.token && widget.token > 0) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value;
        // Two half-sine pulses: 0 → 1 → 0, twice.
        final phase = (t * 2) % 1.0;
        final intensity = _controller.isAnimating ? math.sin(math.pi * phase) : 0.0;
        return DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.28 * intensity),
            borderRadius: BorderRadius.circular(AppRadius.m),
          ),
          child: child,
        );
      },
    );
  }
}

String _trimSlash(String path) => path.endsWith('/') ? path.substring(0, path.length - 1) : path;
