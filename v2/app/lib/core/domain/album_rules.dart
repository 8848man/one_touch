import 'album.dart';

/// Pure album rules — see v2/sdd_v2/domain-rules.md and scope.md (O4, O7).

/// Album names are measured in "width units": Latin letters, digits and
/// symbols count 1, Korean and other wide characters (CJK, emoji…) count 2.
/// 12 units = 12 English letters or 6 Korean syllables.
const int kMaxAlbumNameUnits = 12;

/// Chips show the same width as the longest allowed name; longer names
/// (imported gallery folders) are cut with `..`.
const int kChipLabelUnits = kMaxAlbumNameUnits;
/// V13 — free users may keep this many albums active (visible) at once.
const int kFreeActiveAlbumLimit = 3;

/// Why an album name was rejected (V4). The UI turns it into a localized
/// message (lib/l10n, `albumNameErrorText`).
enum AlbumNameError { empty, tooLong, invalidChars, duplicate }

final _whitespace = RegExp(r'\s+');
final _forbiddenChars = RegExp(r'[\\/:*?"<>|]');

String normalizeAlbumName(String raw) => raw.trim().replaceAll(_whitespace, ' ');

String _compareKey(String name) => normalizeAlbumName(name).toLowerCase();

/// Returns why [raw] is not a valid name, or null when it is (V4).
AlbumNameError? validateAlbumName(String raw, Iterable<Album> existing, {String? exceptId}) {
  final name = normalizeAlbumName(raw);
  if (name.isEmpty) return AlbumNameError.empty;
  if (nameUnits(name) > kMaxAlbumNameUnits) return AlbumNameError.tooLong;
  if (_forbiddenChars.hasMatch(name)) return AlbumNameError.invalidChars;
  final key = _compareKey(name);
  final duplicate = existing.any((a) => a.id != exceptId && _compareKey(a.displayName) == key);
  return duplicate ? AlbumNameError.duplicate : null;
}

/// Device folder for a new album. Usually the name itself; a suffix is added
/// only when another app album already owns that folder (possible after a
/// rename, since renames keep the old folder — V7).
String uniqueFolderName(String name, Iterable<Album> existing) {
  final taken = existing.map((a) => a.folderName.toLowerCase()).toSet();
  if (!taken.contains(name.toLowerCase())) return name;
  var n = 2;
  while (taken.contains('$name ($n)'.toLowerCase())) {
    n++;
  }
  return '$name ($n)';
}

/// Width of one character in name units: 1 up to the end of the Latin /
/// Greek / Cyrillic blocks (U+04FF) and for half-width forms, 2 otherwise.
int charUnits(int rune) {
  if (rune <= 0x04FF) return 1;
  if (rune >= 0xFF61 && rune <= 0xFFDC) return 1; // half-width katakana / jamo
  return 2;
}

/// Total width of [text] in name units (한글 2, English 1).
int nameUnits(String text) {
  var total = 0;
  for (final r in text.runes) {
    total += charUnits(r);
  }
  return total;
}

/// Longest prefix of [text] that fits in [maxUnits].
String takeUnits(String text, int maxUnits) {
  final out = StringBuffer();
  var used = 0;
  for (final r in text.runes) {
    final w = charUnits(r);
    if (used + w > maxUnits) break;
    used += w;
    out.writeCharCode(r);
  }
  return out.toString();
}

/// Chip label, truncated with `..` (O7, e.g. `서울여행사진..`).
String chipLabel(String name) {
  if (nameUnits(name) <= kChipLabelUnits) return name;
  return '${takeUnits(name, kChipLabelUnits)}..';
}

/// 0 → hidden (null), 1–99 → number, 100+ → `100+`.
String? formatMediaCount(int count) {
  if (count <= 0) return null;
  return count >= 100 ? '100+' : '$count';
}

/// V13 — whether one more album may be switched on (or created visible).
bool canActivateAlbum({required int activeCount, required bool premium}) =>
    premium || activeCount < kFreeActiveAlbumLimit;

/// Picks the album to select (V9/V11): [preferredId] if still visible,
/// otherwise the most recently used visible album, otherwise the first in order.
String? resolveSelection(List<Album> albums, {String? preferredId}) {
  final visible = albums.where((a) => a.isVisible).toList();
  if (visible.isEmpty) return null;
  if (preferredId != null && visible.any((a) => a.id == preferredId)) return preferredId;
  final used = visible.where((a) => a.lastUsedAt != null).toList()
    ..sort((a, b) => b.lastUsedAt!.compareTo(a.lastUsedAt!));
  if (used.isNotEmpty) return used.first.id;
  visible.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  return visible.first.id;
}

/// Gallery folders that are imported but never auto-activated (V16).
/// Same names the MVP denylist used (sdd DR-2).
const Set<String> kSystemFolderNames = {
  'Screenshots',
  'Screen recordings',
  'Download',
  'Downloads',
  'WhatsApp Images',
  'WhatsApp Video',
  'KakaoTalk',
  'Messenger',
};

/// Folders other apps (camera, screenshots, messengers) keep writing to.
/// Deleting their photos asks for a second confirmation (V20).
bool isSystemAlbum(Album album) {
  final path = (album.relativePath ?? '').toLowerCase();
  if (path.startsWith('dcim/camera') || path.startsWith('dcim/screenshots')) return true;
  return album.isImported && (album.folderName == 'Camera' || kSystemFolderNames.contains(album.folderName));
}

/// V21 — imported albums whose device folder no longer has any photo or
/// video (deleted, emptied or renamed by another app). Albums created in the
/// app are kept: their folder only appears with the first capture.
Set<String> vanishedImportedAlbumIds(Iterable<Album> albums, Iterable<GalleryFolder> folders) {
  final present = {for (final f in folders) if (f.count > 0) f.mediaKey.toLowerCase()};
  return {
    for (final a in albums)
      if (a.isImported && !present.contains(a.mediaKey.toLowerCase())) a.id,
  };
}

/// One folder (MediaStore bucket) found in the device gallery.
class GalleryFolder {
  const GalleryFolder({
    required this.name,
    required this.count,
    this.relativePath,
    this.galleryId,
    this.latestAt,
  });

  final String name;
  final int count;

  /// e.g. `DCIM/Camera/`; null when unknown.
  final String? relativePath;
  final String? galleryId;

  String get mediaKey => galleryId ?? name;

  /// Creation time of the newest item, used to pick "recent" albums (V16).
  final DateTime? latestAt;
}

/// V15/V16/V18 — returns [existing] plus one hidden, imported album for every
/// gallery folder the app does not know yet. Folders match albums by
/// [Album.folderName] (case-insensitive). When [activateRecent] > 0 the newest
/// non-system imported folders are switched on (first run only).
List<Album> mergeGalleryFolders(
  List<Album> existing,
  List<GalleryFolder> folders, {
  required DateTime now,
  Set<String> dismissed = const {},
  int activateRecent = 0,
}) {
  final known = {for (final a in existing) a.mediaKey.toLowerCase()};
  final skip = {for (final d in dismissed) d.toLowerCase()};
  final fresh = [
    for (final f in folders)
      if (f.count > 0 && !known.contains(f.mediaKey.toLowerCase()) && !skip.contains(f.mediaKey.toLowerCase())) f,
  ]..sort((a, b) {
      final at = a.latestAt, bt = b.latestAt;
      if (at == null && bt == null) return a.name.compareTo(b.name);
      if (at == null) return 1;
      if (bt == null) return -1;
      return bt.compareTo(at);
    });
  if (fresh.isEmpty) return existing;

  final usedNames = {for (final a in existing) a.displayName.toLowerCase()};
  var order = existing.isEmpty ? 0 : existing.map((a) => a.sortOrder).reduce((x, y) => x > y ? x : y) + 1;
  var toActivate = activateRecent;
  final added = <Album>[];
  for (var i = 0; i < fresh.length; i++) {
    final f = fresh[i];
    var display = f.name;
    // Keep display names unique (V4), e.g. two "Camera" buckets elsewhere.
    var n = 2;
    while (usedNames.contains(display.toLowerCase())) {
      display = '${f.name} ($n)';
      n++;
    }
    usedNames.add(display.toLowerCase());
    final activate = toActivate > 0 && !kSystemFolderNames.contains(f.name);
    if (activate) toActivate--;
    added.add(Album(
      id: 'g${now.microsecondsSinceEpoch}_$i',
      folderName: f.name,
      displayName: display,
      isVisible: activate,
      sortOrder: order++,
      createdAt: now,
      relativePath: f.relativePath,
      galleryId: f.galleryId,
      isImported: true,
    ));
  }
  return [...existing, ...added];
}
