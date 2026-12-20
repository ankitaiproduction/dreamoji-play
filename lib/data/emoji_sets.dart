/// The emoji "stages" of Dreamoji Play.
///
/// The emoji are written as unicode escapes (\u{1F389} is the party popper)
/// so this file stays plain ASCII and can never break on an odd keyboard.
class EmojiSet {
  const EmojiSet(this.name, this.glyphs);

  final String name;
  final List<String> glyphs;
}

const List<EmojiSet> kEmojiSets = [
  EmojiSet('Party', [
    '\u{1F389}', '\u{1F38A}', '\u{1F3B6}', '\u{2728}', '\u{1F57A}',
  ]),
  EmojiSet('Love', [
    '\u{2764}\u{FE0F}', '\u{1F495}', '\u{1F60D}', '\u{1F339}', '\u{1F48B}',
  ]),
  EmojiSet('Chill', [
    '\u{1F60C}', '\u{1F343}', '\u{1F319}', '\u{2615}', '\u{1F4AB}',
  ]),
  EmojiSet('Sad', [
    '\u{1F622}', '\u{1F494}', '\u{1F327}\u{FE0F}', '\u{1F342}', '\u{1F5A4}',
  ]),
  EmojiSet('Hype', [
    '\u{1F525}', '\u{26A1}', '\u{1F680}', '\u{1F3B8}', '\u{1F4A5}',
  ]),
  EmojiSet('Desi', [
    '\u{1F483}', '\u{1F941}', '\u{1F3B5}', '\u{1F4FA}', '\u{1F386}',
  ]),
];

/// Chooses a stage from the song text, so every song feels different.
/// The last resort is a stable hash, so the same song always gets the
/// same emoji set.
EmojiSet emojiSetForSong(String title, String artist) {
  final key = '$title $artist'.toLowerCase();
  if (key.contains('love') || key.contains('pyar') || key.contains('ishq')) {
    return kEmojiSets[1];
  }
  if (key.contains('sad') || key.contains('breakup') || key.contains('alone')) {
    return kEmojiSets[3];
  }
  if (key.contains('lofi') || key.contains('chill') || key.contains('sleep')) {
    return kEmojiSets[2];
  }
  if (key.contains('rap') || key.contains('hip') || key.contains('beat')) {
    return kEmojiSets[4];
  }
  if (key.contains('dance') || key.contains('party') || key.contains('dj')) {
    return kEmojiSets[0];
  }
  if (key.contains('naach') || key.contains('dhol') || key.contains('bhangra')) {
    return kEmojiSets[5];
  }
  final hash = key.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0x7fffffff);
  return kEmojiSets[hash % kEmojiSets.length];
}
