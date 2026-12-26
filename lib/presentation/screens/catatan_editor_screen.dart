import 'dart:async';
import 'dart:io' as io;

import 'package:flutter/foundation.dart';

import 'package:audioplayers/audioplayers.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';

import '../../data/models/catatan_model.dart';
import '../providers/catatan_provider.dart';
import '../providers/note_provider.dart';

class CatatanEditorScreen extends StatefulWidget {
  const CatatanEditorScreen({super.key});
  @override
  State<CatatanEditorScreen> createState() => _CatatanEditorScreenState();
}

enum _Mark { bold, italic, underline, strike }

class _S {
  final bool b;
  final bool i;
  final bool u;
  final bool s;
  const _S({this.b = false, this.i = false, this.u = false, this.s = false});

  _S toggle(_Mark m) => switch (m) {
        _Mark.bold => _S(b: !b, i: i, u: u, s: s),
        _Mark.italic => _S(b: b, i: !i, u: u, s: s),
        _Mark.underline => _S(b: b, i: i, u: !u, s: s),
        _Mark.strike => _S(b: b, i: i, u: u, s: !s),
      };

  bool has(_Mark m) => switch (m) {
        _Mark.bold => b,
        _Mark.italic => i,
        _Mark.underline => u,
        _Mark.strike => s,
      };

  bool get isPlain => !b && !i && !u && !s;

  @override
  bool operator ==(Object o) => o is _S && o.b == b && o.i == i && o.u == u && o.s == s;
  @override
  int get hashCode => Object.hash(b, i, u, s);
}

/// Word-like rich text controller (inline styles as attributes, not markers).
/// - Toggle a style -> typing applies it (combinable).
/// - Selection + toggle -> applies/removes on selection.
/// - Persists as markdown (Obsidian-friendly for ** * ~~ and - [ ] / - ).
///   Underline is serialized as <u>...</u> to avoid markdown ambiguity.
class _RichNoteController extends TextEditingController {
  _RichNoteController({String markdown = ''}) {
    loadMarkdown(markdown);
    addListener(_syncStyles);
  }

  List<_S> _styles = [];
  _S active = const _S();
  String _last = '';
  bool _syncing = false;
  int _explicitCaret = -1;
  bool _explicitActive = false;
  TextSelection _lastSel = const TextSelection.collapsed(offset: 0);

  static const _allowed = <_Mark>{_Mark.bold, _Mark.italic, _Mark.underline, _Mark.strike};

  void loadMarkdown(String markdown) {
    final parsed = _parseMarkdown(markdown);
    _syncing = true;
    value = TextEditingValue(text: parsed.$1, selection: TextSelection.collapsed(offset: parsed.$1.length));
    _styles = parsed.$2;
    _last = parsed.$1;
    _syncing = false;
  }

  void _syncStyles() {
    if (_syncing) return;
    final sel = selection;
    final newText = text;
    final oldText = _last;
    if (newText == oldText) {
      if (sel.isValid) _lastSel = sel;
      if (_explicitActive && sel.isValid && sel.baseOffset != _explicitCaret) {
        _explicitActive = false;
        active = styleAtCaret();
      }
      return;
    }
    if (_styles.length != oldText.length) {
      // resync defensively
      _styles = List<_S>.filled(oldText.length, const _S(), growable: true);
    }

    // common prefix/suffix diff handles insert, delete, and selection-replacement
    var prefix = 0;
    final maxPrefix = oldText.length < newText.length ? oldText.length : newText.length;
    while (prefix < maxPrefix && oldText.codeUnitAt(prefix) == newText.codeUnitAt(prefix)) {
      prefix++;
    }
    var suffix = 0;
    final maxSuffixOld = oldText.length - prefix;
    final maxSuffixNew = newText.length - prefix;
    final maxSuffix = maxSuffixOld < maxSuffixNew ? maxSuffixOld : maxSuffixNew;
    while (suffix < maxSuffix &&
        oldText.codeUnitAt(oldText.length - 1 - suffix) == newText.codeUnitAt(newText.length - 1 - suffix)) {
      suffix++;
    }
    final delStart = prefix;
    final delEnd = oldText.length - suffix;
    final insEnd = newText.length - suffix;
    final insertLen = insEnd - prefix;

    if (delEnd > delStart) {
      final s0 = delStart.clamp(0, _styles.length);
      final e0 = delEnd.clamp(s0, _styles.length);
      if (e0 > s0) _styles.removeRange(s0, e0);
    }
    if (insertLen > 0) {
      final useExplicit = _explicitActive && sel.isValid && prefix == _explicitCaret;
      final typingStyle = useExplicit ? active : const _S();
      _styles.insertAll(prefix.clamp(0, _styles.length), List<_S>.filled(insertLen, typingStyle, growable: true));
      // keep explicit style for continuous typing at the new caret
      if (useExplicit) {
        _explicitCaret = prefix + insertLen;
      } else {
        _explicitActive = false;
      }
    } else {
      // pure deletion/cursor move clears pending explicit style
      if (_explicitActive && sel.isValid && sel.baseOffset != _explicitCaret) {
        _explicitActive = false;
      }
    }

    // length safety
    if (_styles.length > newText.length) _styles = _styles.sublist(0, newText.length);
    while (_styles.length < newText.length) {
      _styles.add(const _S());
    }
    _last = newText;
    if (sel.isValid) _lastSel = sel;
  }

  static int _diffPos(String a, String b) {
    final n = a.length < b.length ? a.length : b.length;
    var i = 0;
    while (i < n && a.codeUnitAt(i) == b.codeUnitAt(i)) i++;
    return i;
  }

  _S styleAtCaret() {
    final sel = selection;
    if (!sel.isValid) return active;
    final start = sel.start < sel.end ? sel.start : sel.end;
    final end = sel.start < sel.end ? sel.end : sel.start;
    if (start != end) {
      if (_styles.isEmpty) return active;
      final s0 = start.clamp(0, _styles.length - 1);
      // common style across selection; markActive() enforces "all-on" for toolbar state.
      return _styles[s0];
    }
    // collapsed: prefer char before caret, else char at caret, else active typing mode
    final pos = start;
    if (pos > 0 && pos - 1 < _styles.length) return _styles[pos - 1];
    if (pos < _styles.length) return _styles[pos];
    return active;
  }

  bool _markRelevantAt(int i) {
    // Ignore newlines for selection-wide mark state; they carry no visible style.
    if (i < 0 || i >= text.length) return false;
    return text[i] != '\n';
  }

  bool markActive(_Mark m) {
    final sel = selection;
    if (!sel.isValid) return active.has(m);
    final start = sel.start < sel.end ? sel.start : sel.end;
    final end = sel.start < sel.end ? sel.end : sel.start;
    if (start != end) {
      final rangeEnd = end.clamp(0, _styles.length);
      var saw = false;
      for (var i = start; i < rangeEnd; i++) {
        if (!_markRelevantAt(i)) continue;
        saw = true;
        if (!_styles[i].has(m)) return false;
      }
      return saw ? true : active.has(m);
    }
    if (_explicitActive) return active.has(m);
    return styleAtCaret().has(m);
  }

  void toggleMark(_Mark m) {
    if (!_allowed.contains(m)) return; // allowlist
    final sel = selection.isValid ? selection : (_lastSel.isValid ? _lastSel : selection);
    if (!sel.isValid) return;
    final start = sel.start < sel.end ? sel.start : sel.end;
    final end = sel.start < sel.end ? sel.end : sel.start;
    if (start != end) {
      final rangeEnd = end.clamp(0, _styles.length);
      var allOn = true;
      var saw = false;
      for (var i = start; i < rangeEnd; i++) {
        if (!_markRelevantAt(i)) continue;
        saw = true;
        if (!_styles[i].has(m)) { allOn = false; break; }
      }
      final shouldOn = !(saw && allOn);
      for (var i = start; i < rangeEnd; i++) {
        if (!_markRelevantAt(i)) continue;
        _styles[i] = _withMark(_styles[i], m, shouldOn);
      }
      active = _withMark(active, m, shouldOn);
      _explicitActive = true;
      _explicitCaret = end;
      // repaint without changing text
      _syncing = true;
      final t = text;
      value = TextEditingValue(text: t, selection: TextSelection(baseOffset: start, extentOffset: end));
      _syncing = false;
      _last = t;
      notifyListeners();
    } else {
      final base = styleAtCaret();
      active = _withMark(base, m, !base.has(m));
      _explicitActive = true;
      _explicitCaret = start;
      notifyListeners();
    }
  }

  static _S _withMark(_S s, _Mark m, bool on) {
    final has = s.has(m);
    if (has == on) return s;
    return s.toggle(m);
  }

  void setActive(_Mark m, bool on) {
    active = _withMark(active, m, on);
    notifyListeners();
  }

  String toMarkdown() {
    final t = text;
    if (t.isEmpty) return '';
    final buf = StringBuffer();
    var i = 0;
    while (i < t.length) {
      // keep line prefixes (checkbox/bullet) as plain text, normalize boxes to markdown
      final lineStart = i == 0 || t[i - 1] == '\n';
      if (lineStart) {
        final prefix = _linePrefixAt(t, i);
        if (prefix != null) {
          if (prefix == _cbUnchecked) {
            buf.write('- [ ] ');
          } else if (prefix == _cbChecked) {
            buf.write('- [x] ');
          } else {
            buf.write(prefix);
          }
          i += prefix.length;
          continue;
        }
      }
      final style = _styles.length > i ? _styles[i] : const _S();
      var j = i + 1;
      while (j < t.length && (_styles.length > j ? _styles[j] : const _S()) == style && t[j] != '\n') {
        j++;
      }
      // don't wrap pure whitespace-only runs
      final chunk = t.substring(i, j);
      if (style.isPlain || chunk.trim().isEmpty) {
        buf.write(chunk);
      } else {
        buf.write(_wrapMarkdown(chunk, style));
      }
      i = j;
      if (i < t.length && t[i] == '\n') { buf.write('\n'); i++; }
    }
    return buf.toString();
  }

  static String? _linePrefixAt(String t, int i) {
    const prefixes = ['- [x] ', '- [ ] ', '[x] ', '[ ] ', '☑ ', '☐ ', '- '];
    for (final p in prefixes) {
      if (t.startsWith(p, i)) return p;
    }
    // numbered list: "1. ", "12. " etc
    final m = RegExp(r'^(\d+)\. ').matchAsPrefix(t, i);
    if (m != null) return m.group(0);
    return null;
  }

  static String _wrapMarkdown(String text, _S s) {
    var out = text;
    // stable order: bold outside, then underline, then strike, then italic inside
    if (s.i) out = '*$out*';
    if (s.s) out = '~~$out~~';
    if (s.u) out = '<u>$out</u>';
    if (s.b) out = '**$out**';
    return out;
  }

  static const _cbUnchecked = '☐ ';
  static const _cbChecked = '☑ ';

  static (String, List<_S>) _parseMarkdown(String input) {
    if (input.isEmpty) return ('', <_S>[]);
    // normalize markdown checkboxes to visual boxes for editing
    final normalized = input
        .replaceAllMapped(RegExp(r'^(\s*)- \[ \] ', multiLine: true), (m) => '${m.group(1)}$_cbUnchecked')
        .replaceAllMapped(RegExp(r'^(\s*)- \[x\] ', multiLine: true), (m) => '${m.group(1)}$_cbChecked')
        .replaceAllMapped(RegExp(r'^(\s*)- \[X\] ', multiLine: true), (m) => '${m.group(1)}$_cbChecked')
        .replaceAllMapped(RegExp(r'^(\s*)\[ \] ', multiLine: true), (m) => '${m.group(1)}$_cbUnchecked')
        .replaceAllMapped(RegExp(r'^(\s*)\[x\] ', multiLine: true), (m) => '${m.group(1)}$_cbChecked')
        .replaceAllMapped(RegExp(r'^(\s*)\[X\] ', multiLine: true), (m) => '${m.group(1)}$_cbChecked');
    final out = StringBuffer();
    final styles = <_S>[];
    final lines = normalized.split('\n');
    for (var li = 0; li < lines.length; li++) {
      var line = lines[li];
      // preserve checkbox/bullet prefix as plain chars
      final prefix = _linePrefixAt(line, 0);
      if (prefix != null) {
        out.write(prefix);
        styles.addAll(List<_S>.filled(prefix.length, const _S()));
        line = line.substring(prefix.length);
      }
      _parseInline(line, out, styles);
      if (li < lines.length - 1) {
        out.write('\n');
        styles.add(const _S());
      }
    }
    return (out.toString(), styles);
  }

  static void _parseInline(String line, StringBuffer out, List<_S> styles) {
    var i = 0;
    var cur = const _S();
    while (i < line.length) {
      // <u>...</u>
      if (line.startsWith('<u>', i)) {
        final end = line.indexOf('</u>', i + 3);
        if (end != -1) {
          final inner = line.substring(i + 3, end);
          _emitStyled(inner, cur.toggle(_Mark.underline), out, styles);
          i = end + 4;
          continue;
        }
      }
      // bold **
      if (line.startsWith('**', i)) {
        final end = line.indexOf('**', i + 2);
        if (end != -1) {
          final inner = line.substring(i + 2, end);
          _emitStyled(inner, cur.toggle(_Mark.bold), out, styles);
          i = end + 2;
          continue;
        }
      }
      // strike ~~
      if (line.startsWith('~~', i)) {
        final end = line.indexOf('~~', i + 2);
        if (end != -1) {
          final inner = line.substring(i + 2, end);
          _emitStyled(inner, cur.toggle(_Mark.strike), out, styles);
          i = end + 2;
          continue;
        }
      }
      // underline __ (legacy)
      if (line.startsWith('__', i)) {
        final end = line.indexOf('__', i + 2);
        if (end != -1) {
          final inner = line.substring(i + 2, end);
          _emitStyled(inner, cur.toggle(_Mark.underline), out, styles);
          i = end + 2;
          continue;
        }
      }
      // italic * (single, not **)
      if (line.startsWith('*', i) && !line.startsWith('**', i)) {
        final end = _findSingleStar(line, i + 1);
        if (end != -1) {
          final inner = line.substring(i + 1, end);
          _emitStyled(inner, cur.toggle(_Mark.italic), out, styles);
          i = end + 1;
          continue;
        }
      }
      out.write(line[i]);
      styles.add(cur);
      i++;
    }
  }

  static int _findSingleStar(String s, int from) {
    for (var i = from; i < s.length; i++) {
      if (s[i] == '*') {
        final prevStar = i > 0 && s[i - 1] == '*';
        final nextStar = i + 1 < s.length && s[i + 1] == '*';
        if (!prevStar && !nextStar) return i;
      }
    }
    return -1;
  }

  static void _emitStyled(String inner, _S style, StringBuffer out, List<_S> styles) {
    if (inner.isEmpty) return;
    // recursively parse nested markers inside
    final parsed = _parseInlineTo(inner, style);
    out.write(parsed.$1);
    styles.addAll(parsed.$2);
  }

  static (String, List<_S>) _parseInlineTo(String input, _S base) {
    final out = StringBuffer();
    final styles = <_S>[];
    var i = 0;
    while (i < input.length) {
      if (input.startsWith('<u>', i)) {
        final end = input.indexOf('</u>', i + 3);
        if (end != -1) { _emitStyled2(input.substring(i + 3, end), base.toggle(_Mark.underline), out, styles); i = end + 4; continue; }
      }
      if (input.startsWith('**', i)) {
        final end = input.indexOf('**', i + 2);
        if (end != -1) { _emitStyled2(input.substring(i + 2, end), base.toggle(_Mark.bold), out, styles); i = end + 2; continue; }
      }
      if (input.startsWith('~~', i)) {
        final end = input.indexOf('~~', i + 2);
        if (end != -1) { _emitStyled2(input.substring(i + 2, end), base.toggle(_Mark.strike), out, styles); i = end + 2; continue; }
      }
      if (input.startsWith('__', i)) {
        final end = input.indexOf('__', i + 2);
        if (end != -1) { _emitStyled2(input.substring(i + 2, end), base.toggle(_Mark.underline), out, styles); i = end + 2; continue; }
      }
      if (input.startsWith('*', i) && !input.startsWith('**', i)) {
        final end = _findSingleStar(input, i + 1);
        if (end != -1) { _emitStyled2(input.substring(i + 1, end), base.toggle(_Mark.italic), out, styles); i = end + 1; continue; }
      }
      out.write(input[i]);
      styles.add(base);
      i++;
    }
    return (out.toString(), styles);
  }

  static void _emitStyled2(String inner, _S style, StringBuffer out, List<_S> styles) {
    if (inner.isEmpty) return;
    final p = _parseInlineTo(inner, style);
    out.write(p.$1);
    styles.addAll(p.$2);
  }

  void insertPlainAt(int pos, String insert, {int? caret}) {
    final t = text;
    final p = pos.clamp(0, t.length);
    final newText = t.replaceRange(p, p, insert);
    _syncing = true;
    _styles.insertAll(p, List<_S>.filled(insert.length, const _S()));
    value = TextEditingValue(text: newText, selection: TextSelection.collapsed(offset: caret ?? (p + insert.length)));
    _last = newText;
    _syncing = false;
    notifyListeners();
  }

  void replacePlainRange(int start, int end, String replacement, {int? caret}) {
    final t = text;
    final s0 = start.clamp(0, t.length);
    final e0 = end.clamp(s0, t.length);
    final newText = t.replaceRange(s0, e0, replacement);
    _syncing = true;
    if (e0 > s0) _styles.removeRange(s0, e0);
    _styles.insertAll(s0, List<_S>.filled(replacement.length, const _S()));
    value = TextEditingValue(text: newText, selection: TextSelection.collapsed(offset: caret ?? (s0 + replacement.length)));
    _last = newText;
    _syncing = false;
    notifyListeners();
  }

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    final base = style ?? const TextStyle();
    final t = text;
    if (t.isEmpty) return TextSpan(style: base, text: '');
    final children = <InlineSpan>[];
    var i = 0;
    while (i < t.length) {
      // visual checkbox prefix as a tappable-looking box glyph (rendered inline)
      if (t.startsWith(_cbUnchecked, i)) {
        children.add(WidgetSpan(alignment: PlaceholderAlignment.middle, child: Padding(padding: const EdgeInsets.only(right: 6), child: Icon(Icons.check_box_outline_blank, size: 18, color: (base.color ?? Colors.black).withAlpha(160)))));
        // consume the box char + space (2 chars in string: '☐',' ')
        i += _cbUnchecked.length;
        continue;
      }
      if (t.startsWith(_cbChecked, i)) {
        children.add(WidgetSpan(alignment: PlaceholderAlignment.middle, child: Padding(padding: const EdgeInsets.only(right: 6), child: Icon(Icons.check_box, size: 18, color: Color(0xFF0F766E)))));
        i += _cbChecked.length;
        continue;
      }

      final s = _styles.length > i ? _styles[i] : const _S();
      var j = i + 1;
      while (j < t.length && !t.startsWith(_cbUnchecked, j) && !t.startsWith(_cbChecked, j) && (_styles.length > j ? _styles[j] : const _S()) == s) {
        j++;
      }
      final chunk = t.substring(i, j);
      children.add(TextSpan(text: chunk, style: _styleFor(base, s)));
      i = j;
    }
    return TextSpan(style: base, children: children);
  }

  static TextStyle _styleFor(TextStyle base, _S s) {
    var st = base;
    if (s.b) st = st.copyWith(fontWeight: FontWeight.w800);
    if (s.i) st = st.copyWith(fontStyle: FontStyle.italic);
    if (s.u || s.s) {
      final decos = <TextDecoration>[];
      if (s.u) decos.add(TextDecoration.underline);
      if (s.s) decos.add(TextDecoration.lineThrough);
      st = st.copyWith(decoration: TextDecoration.combine(decos), color: s.s ? (base.color ?? Colors.black).withAlpha(170) : base.color);
    }
    return st;
  }
}

enum _BlockKind { text, image, audio }

class _NoteBlock {
  _BlockKind kind;
  String text;
  String path;
  _RichNoteController? ctrl;
  FocusNode? focus;
  _NoteBlock.text(this.text) : kind = _BlockKind.text, path = '';
  _NoteBlock.image(this.path) : kind = _BlockKind.image, text = '';
  _NoteBlock.audio(this.path) : kind = _BlockKind.audio, text = '';
}

class _CatatanEditorScreenState extends State<CatatanEditorScreen> {
  final _titleCtrl = TextEditingController();
  final _titleFocus = FocusNode();
  final _recorder = AudioRecorder();
  final _player = AudioPlayer();

  String? _id;
  CatatanModel? _note;
  Timer? _debounce;
  bool _recording = false;
  double _amp = -60; // dB
  StreamSubscription<Amplitude>? _ampSub;
  String? _playingPath;
  Duration _playPos = Duration.zero;
  Duration _playDur = Duration.zero;
  StreamSubscription? _posSub;
  StreamSubscription? _durSub;
  StreamSubscription? _stateSub;

  final List<_NoteBlock> _blocks = [];
  int _activeBlock = 0;


  @override
  void initState() {
    super.initState();
    _titleCtrl.addListener(_onChanged);
    _posSub = _player.onPositionChanged.listen((p) { if (mounted) setState(() => _playPos = p); });
    _durSub = _player.onDurationChanged.listen((d) { if (mounted) setState(() => _playDur = d); });
    _stateSub = _player.onPlayerComplete.listen((_) { if (mounted) setState(() { _playingPath = null; _playPos = Duration.zero; }); });
  }

  // ---------- block editor ----------
  _S _lastActive = const _S();
  bool _lastBullet = false;
  bool _lastNumbered = false;
  bool _lastCheckbox = false;
  bool _lastChecked = false;

  _RichNoteController get _activeCtrl {
    _ensureActiveTextBlock();
    final b = _blocks[_activeBlock];
    return b.ctrl!;
  }
  // compat for old refs during refactor
  _RichNoteController get _contentCtrl => _activeCtrl;
  FocusNode get _contentFocus { _ensureActiveTextBlock(); return _blocks[_activeBlock].focus!; }

  void _ensureActiveTextBlock() {
    if (_blocks.isEmpty) {
      _blocks.add(_makeTextBlock(''));
      _activeBlock = 0;
      return;
    }
    if (_blocks[_activeBlock].kind != _BlockKind.text) {
      // find nearest text block; else insert one after
      for (var i = _activeBlock + 1; i < _blocks.length; i++) { if (_blocks[i].kind == _BlockKind.text) { _activeBlock = i; return; } }
      for (var i = _activeBlock - 1; i >= 0; i--) { if (_blocks[i].kind == _BlockKind.text) { _activeBlock = i; return; } }
      _blocks.insert(_activeBlock + 1, _makeTextBlock(''));
      _activeBlock = _activeBlock + 1;
    }
  }

  _NoteBlock _makeTextBlock(String text) {
    final b = _NoteBlock.text(text);
    final c = _RichNoteController();
    c.loadMarkdown(text);
    final f = FocusNode();
    b.ctrl = c;
    b.focus = f;
    c.addListener(_onChanged);
    c.addListener(_syncToolbarState);
    f.addListener(_syncToolbarState);
    return b;
  }

  void _disposeBlock(_NoteBlock b) {
    if (b.ctrl != null) {
      b.ctrl!.removeListener(_onChanged);
      b.ctrl!.removeListener(_syncToolbarState);
      b.ctrl!.dispose();
    }
    if (b.focus != null) {
      b.focus!.removeListener(_syncToolbarState);
      b.focus!.dispose();
    }
  }

  List<_NoteBlock> _parseBlocks(String raw) {
    if (raw.isEmpty) return [_makeTextBlock('')];
    final lines = raw.split('\n');
    final out = <_NoteBlock>[];
    final buf = <String>[];
    void flushText() {
      if (buf.isEmpty) return;
      out.add(_makeTextBlock(buf.join('\n')));
      buf.clear();
    }
    final imgRe = RegExp(r'^\[\[img:(.+)\]\]$');
    final audRe = RegExp(r'^\[\[audio:(.+)\]\]$');
    for (final line in lines) {
      final im = imgRe.firstMatch(line.trim());
      final am = audRe.firstMatch(line.trim());
      if (im != null) { flushText(); out.add(_NoteBlock.image(im.group(1)!.trim())); continue; }
      if (am != null) { flushText(); out.add(_NoteBlock.audio(am.group(1)!.trim())); continue; }
      buf.add(line);
    }
    flushText();
    if (out.isEmpty) out.add(_makeTextBlock(''));
    // ensure there's a text block at start/end for easy typing
    if (out.first.kind != _BlockKind.text) out.insert(0, _makeTextBlock(''));
    if (out.last.kind != _BlockKind.text) out.add(_makeTextBlock(''));
    return out;
  }

  String _serializeBlocks() {
    final parts = <String>[];
    for (var i = 0; i < _blocks.length; i++) {
      final b = _blocks[i];
      if (b.kind == _BlockKind.image) { parts.add(_imgMarker(b.path)); }
      else if (b.kind == _BlockKind.audio) { parts.add(_audioMarker(b.path)); }
      else { parts.add((b.ctrl?.toMarkdown() ?? b.text)); }
    }
    // join with single newline; avoid runaway blank lines
    var out = parts.join('\n');
    out = out.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    return out.trim();
  }

  void _syncToolbarState() {
    if (!mounted || _blocks.isEmpty) return;
    final b = _blocks[_activeBlock.clamp(0, _blocks.length - 1)];
    if (b.kind != _BlockKind.text || b.ctrl == null) return;
    final ctrl = b.ctrl!;
    final a = ctrl.styleAtCaret();
    final sel = ctrl.selection;
    // keep active in sync for toolbar when not in explicit pending-style mode
    if (!ctrl._explicitActive && sel.isValid && sel.start == sel.end) {
      ctrl.active = a;
    }
    final ls = _lineStateFor(ctrl);
    if (a == _lastActive && ls.bullet == _lastBullet && ls.numbered == _lastNumbered && ls.checkbox == _lastCheckbox && ls.checked == _lastChecked) return;
    _lastActive = a;
    _lastBullet = ls.bullet;
    _lastNumbered = ls.numbered;
    _lastCheckbox = ls.checkbox;
    _lastChecked = ls.checked;
    setState(() {});
  }

  ({bool bullet, bool numbered, bool checkbox, bool checked}) _lineStateFor(_RichNoteController ctrl) {
    final t = ctrl.text;
    final sel = ctrl.selection;
    final start = sel.isValid ? (sel.start < sel.end ? sel.start : sel.end).clamp(0, t.length) : t.length;
    final end = sel.isValid ? (sel.start < sel.end ? sel.end : sel.start).clamp(0, t.length) : start;
    final startLine = _lineRangeAt(t, start).start;
    final endLine = _lineRangeAt(t, end).end;
    final block = t.substring(startLine, endLine);
    final lines = block.isEmpty ? <String>[''] : block.split('\n');
    final bullet = lines.every((l) => l.startsWith('- '));
    final numbered = lines.every((l) => RegExp(r'^\d+\.\s').hasMatch(l));
    final checkbox = lines.every((l) => l.startsWith(_RichNoteController._cbUnchecked) || l.startsWith(_RichNoteController._cbChecked));
    final checked = lines.isNotEmpty && lines.every((l) => l.startsWith(_RichNoteController._cbChecked));
    return (bullet: bullet, numbered: numbered, checkbox: checkbox, checked: checked);
  }

  ({bool bullet, bool numbered, bool checkbox, bool checked}) _lineState() {
    if (_blocks.isEmpty) return (bullet: false, numbered: false, checkbox: false, checked: false);
    final b = _blocks[_activeBlock.clamp(0, _blocks.length - 1)];
    if (b.kind != _BlockKind.text || b.ctrl == null) return (bullet: false, numbered: false, checkbox: false, checked: false);
    return _lineStateFor(b.ctrl!);
  }

  void _handleEditorTap([_NoteBlock? block]) {
    final b = block ?? (_blocks.isNotEmpty ? _blocks[_activeBlock.clamp(0, _blocks.length - 1)] : null);
    if (b == null || b.kind != _BlockKind.text || b.ctrl == null) return;
    final ctrl = b.ctrl!;
    final sel = ctrl.selection;
    if (!sel.isValid || sel.start != sel.end) return;
    final t = ctrl.text;
    final pos = sel.start.clamp(0, t.length);
    final before = pos <= 0 ? -1 : t.lastIndexOf('\n', pos - 1);
    final lineStart = before == -1 ? 0 : before + 1;
    if (t.startsWith(_RichNoteController._cbUnchecked, lineStart) && pos >= lineStart && pos <= lineStart + _RichNoteController._cbUnchecked.length) {
      ctrl.replacePlainRange(lineStart, lineStart + _RichNoteController._cbUnchecked.length, _RichNoteController._cbChecked, caret: lineStart + _RichNoteController._cbChecked.length);
      return;
    }
    if (t.startsWith(_RichNoteController._cbChecked, lineStart) && pos >= lineStart && pos <= lineStart + _RichNoteController._cbChecked.length) {
      ctrl.replacePlainRange(lineStart, lineStart + _RichNoteController._cbChecked.length, _RichNoteController._cbUnchecked, caret: lineStart + _RichNoteController._cbUnchecked.length);
      return;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_id != null) return;
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String) {
      _id = arg;
      final n = context.read<CatatanProvider>().getById(arg);
      if (n != null) {
        _note = n;
        _titleCtrl.text = n.title;
        _loadBlocksFromNote(n);
      }
    }
  }

  void _loadBlocksFromNote(CatatanModel n) {
    for (final b in _blocks) { _disposeBlock(b); }
    _blocks.clear();
    _blocks.addAll(_parseBlocks(n.content));
    _activeBlock = _blocks.indexWhere((b) => b.kind == _BlockKind.text);
    if (_activeBlock < 0) _activeBlock = 0;

  }

  void _rebuildBlocksFromSerialized() {
    final raw = _serializeBlocks();
    // try to keep focus near end block
    for (final b in _blocks) { _disposeBlock(b); }
    _blocks.clear();
    _blocks.addAll(_parseBlocks(raw));
    _activeBlock = _blocks.lastIndexWhere((b) => b.kind == _BlockKind.text);
    if (_activeBlock < 0) _activeBlock = 0;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ampSub?.cancel();
    _posSub?.cancel();
    _durSub?.cancel();
    _stateSub?.cancel();
    _titleCtrl.removeListener(_onChanged);
    for (final b in _blocks) { _disposeBlock(b); }
    _blocks.clear();
    _recorder.dispose();
    _player.dispose();
    _titleCtrl.dispose();
    _titleFocus.dispose();
    // Drop decoded image cache pressure from heavy note media after editor closes.
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    super.dispose();
  }

  final Map<_RichNoteController, String> _lastTextByCtrl = {};
  void _onChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), _save);
    _maybeAutoContinueList();
    _syncToolbarState();
  }

  void _maybeAutoContinueList() {
    final b = (_activeBlock >= 0 && _activeBlock < _blocks.length) ? _blocks[_activeBlock] : null;
    if (b == null || b.kind != _BlockKind.text || b.ctrl == null) return;
    final ctrl = b.ctrl!;
    final t = ctrl.text;
    final prev = _lastTextByCtrl[ctrl] ?? t;
    _lastTextByCtrl[ctrl] = t;
    final sel = ctrl.selection;
    if (!sel.isValid || sel.start != sel.end) return;
    final pos = sel.start;
    if (pos < 0 || pos > t.length) return;
    final composing = ctrl.value.composing;
    if (!composing.isCollapsed && composing != TextRange.empty) return;

    // 1) Enter pressed: continue or exit list/checkbox
    if (t.length == prev.length + 1 && pos > 0 && t[pos - 1] == '\n') {
      _handleSubmittedLine(ctrl);
      return;
    }

    // 2) Space typed after "1." / "-" at line start -> normalize into list marker
    if (t.length == prev.length + 1 && pos > 0 && t[pos - 1] == ' ') {
      final beforeNl = (pos - 2) < 0 ? -1 : t.lastIndexOf('\n', pos - 2);
      final lineStart = beforeNl == -1 ? 0 : beforeNl + 1;
      final beforeText = t.substring(lineStart, pos);
      final num = RegExp(r'^(\d+)\.\s$').firstMatch(beforeText);
      if (num != null) return; // already a numbered marker
      return;
    }

    // 3) Backspace: if user deleted into an empty marker, remove the marker.
    if (t.length == prev.length - 1) {
      final before = pos <= 0 ? -1 : t.lastIndexOf('\n', pos - 1);
      final lineStart = before == -1 ? 0 : before + 1;
      final lineEnd = t.indexOf('\n', pos);
      final end = lineEnd == -1 ? t.length : lineEnd;
      final line = t.substring(lineStart, end);
      final orphanNum = RegExp(r'^\d+\.$').firstMatch(line);
      if (orphanNum != null || line == '-') {
        ctrl.replacePlainRange(lineStart, end, '', caret: lineStart);
        return;
      }
      if (line == _RichNoteController._cbUnchecked.trim() || line == _RichNoteController._cbChecked.trim()) {
        ctrl.replacePlainRange(lineStart, end, '', caret: lineStart);
        return;
      }
    }
  }

  Future<void> _save({bool silent = true}) async {
    if (_id == null) return;
    final provider = context.read<CatatanProvider>();
    final current = provider.getById(_id!);
    if (current == null) return;
    final updated = current.copyWith(
      title: _titleCtrl.text.trim(),
      content: _serializeBlocks(),
      updatedAt: DateTime.now(),
    );
    _note = updated;
    await provider.saveCatatan(updated);
    if (mounted && !silent) setState(() {});
  }

  Future<void> _flush() async {
    _debounce?.cancel();
    await _save();
  }

  CatatanModel? _current() {
    if (_id == null) return null;
    return context.read<CatatanProvider>().getById(_id!) ?? _note;
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ---------- formatting (Word-like toggles; no marker text inserted) ----------
  void _toggleMark(_Mark m) {
    _ensureActiveTextBlock();
    final b = _blocks[_activeBlock];
    b.focus!.requestFocus();
    b.ctrl!.toggleMark(m);
    setState(() {}); // refresh toolbar active state
  }

  ({int start, int end}) _lineRangeAt(String text, int pos) {
    final p = pos.clamp(0, text.length);
    final before = p <= 0 ? -1 : text.lastIndexOf('\n', p - 1);
    final lineStart = before == -1 ? 0 : before + 1;
    final nextNl = text.indexOf('\n', p);
    final lineEnd = nextNl == -1 ? text.length : nextNl;
    return (start: lineStart, end: lineEnd);
  }

  static final _numPrefixRe = RegExp(r'^(\d+)\.\s');

  static ({String kind, int prefixLen, String rest}) _parsePrefix(String line) {
    if (line.startsWith(_RichNoteController._cbChecked)) {
      return (kind: 'checkbox', prefixLen: _RichNoteController._cbChecked.length, rest: line.substring(_RichNoteController._cbChecked.length));
    }
    if (line.startsWith(_RichNoteController._cbUnchecked)) {
      return (kind: 'checkbox', prefixLen: _RichNoteController._cbUnchecked.length, rest: line.substring(_RichNoteController._cbUnchecked.length));
    }
    if (line.startsWith('- ')) {
      return (kind: 'bullet', prefixLen: 2, rest: line.substring(2));
    }
    final m = _numPrefixRe.firstMatch(line);
    if (m != null) {
      final p = m.group(0)!;
      return (kind: 'numbered', prefixLen: p.length, rest: line.substring(p.length));
    }
    return (kind: 'plain', prefixLen: 0, rest: line);
  }

  void _toggleListKind(String kind) {
    _ensureActiveTextBlock();
    final b = _blocks[_activeBlock];
    final ctrl = b.ctrl!;
    final text = ctrl.text;
    final sel = ctrl.selection;
    final a = sel.isValid ? (sel.start < sel.end ? sel.start : sel.end).clamp(0, text.length) : text.length;
    final bv = sel.isValid ? (sel.start < sel.end ? sel.end : sel.start).clamp(0, text.length) : a;
    final startLine = _lineRangeAt(text, a).start;
    final endLine = _lineRangeAt(text, bv).end;
    final block = text.substring(startLine, endLine);
    final lines = block.split('\n');
    final allSame = lines.isNotEmpty && lines.every((l) => _parsePrefix(l).kind == kind);
    final newLines = <String>[];
    var n = 1;
    for (final l in lines) {
      final p = _parsePrefix(l);
      final rest = p.rest;
      if (allSame) {
        newLines.add(rest);
      } else {
        switch (kind) {
          case 'bullet': newLines.add('- $rest'); break;
          case 'numbered': newLines.add('$n. $rest'); n++; break;
          case 'checkbox': newLines.add(p.kind == 'checkbox' ? l : '${_RichNoteController._cbUnchecked}$rest'); break;
          default: newLines.add(rest);
        }
      }
    }
    final newBlock = newLines.join('\n');
    final newPos = (bv + (newBlock.length - block.length)).clamp(startLine, startLine + newBlock.length);
    ctrl.replacePlainRange(startLine, endLine, newBlock, caret: newPos);
    b.focus?.requestFocus();
  }

  void _toggleCheckbox() => _toggleListKind('checkbox');

  void _handleSubmittedLine(_RichNoteController ctrl) {
    final sel = ctrl.selection;
    final t = ctrl.text;
    final pos = sel.start;
    if (pos <= 0) return;
    final prevLineEnd = pos - 1;
    if (prevLineEnd < 0 || prevLineEnd >= t.length || t[prevLineEnd] != '\n') return;
    final beforePrev = (prevLineEnd - 1) < 0 ? -1 : t.lastIndexOf('\n', prevLineEnd - 1);
    final prevLineStart = beforePrev == -1 ? 0 : beforePrev + 1;
    final prevLine = t.substring(prevLineStart, prevLineEnd);

    final numMatch = RegExp(r'^(\s*)(\d+)\.\s(.*)$').firstMatch(prevLine);
    if (numMatch != null) {
      final indent = numMatch.group(1)!;
      final n = int.parse(numMatch.group(2)!);
      final rest = numMatch.group(3)!;
      if (rest.trim().isEmpty) { ctrl.replacePlainRange(prevLineStart, pos, '', caret: prevLineStart); return; }
      final next = '$indent${n + 1}. ';
      ctrl.insertPlainAt(pos, next, caret: pos + next.length);
      return;
    }

    if (prevLine.startsWith(_RichNoteController._cbUnchecked) || prevLine.startsWith(_RichNoteController._cbChecked)) {
      final prefix = _RichNoteController._cbUnchecked;
      final content = prevLine.startsWith(_RichNoteController._cbUnchecked)
          ? prevLine.substring(_RichNoteController._cbUnchecked.length)
          : prevLine.substring(_RichNoteController._cbChecked.length);
      if (content.trim().isEmpty) { ctrl.replacePlainRange(prevLineStart, pos, '', caret: prevLineStart); return; }
      ctrl.insertPlainAt(pos, prefix, caret: pos + prefix.length);
      return;
    }

    if (prevLine.startsWith('- ')) {
      final content = prevLine.substring(2);
      if (content.trim().isEmpty) { ctrl.replacePlainRange(prevLineStart, pos, '', caret: prevLineStart); return; }
      ctrl.insertPlainAt(pos, '- ', caret: pos + 2);
      return;
    }
  }

  // ---------- media ----------
  void _openImageViewer(List<String> paths, int initialIndex) {
    final valid = paths.where((p) => !kIsWeb && io.File(p).existsSync()).toList();
    if (valid.isEmpty) { _snack('File gambar tidak ditemukan.'); return; }
    final idx = initialIndex.clamp(0, valid.length - 1);
    Navigator.of(context).push(MaterialPageRoute(builder: (ctx) {
      return _ImageViewerPage(paths: valid, initialIndex: idx);
    }));
  }

  void _openMediaGallery() {
    final note = _current();
    if (note == null) return;
    final images = note.imagePaths.where((p) => !kIsWeb && io.File(p).existsSync()).toList();
    final audios = note.audioPaths.where((p) => !kIsWeb && io.File(p).existsSync()).toList();
    showModalBottomSheet(context: context, isScrollControlled: true, showDragHandle: true,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return DraggableScrollableSheet(expand: false, initialChildSize: 0.6, minChildSize: 0.35, maxChildSize: 0.9,
          builder: (ctx, scroll) => ListView(controller: scroll, padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
            Text('Media catatan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: cs.onSurface)),
            const SizedBox(height: 4),
            Text('${images.length} gambar • ${audios.length} audio', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            const SizedBox(height: 16),
            if (images.isEmpty && audios.isEmpty)
              Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Center(child: Text('Belum ada media.', style: TextStyle(color: cs.onSurfaceVariant)))),
            if (images.isNotEmpty) ...[
              Text('Gambar', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8),
                itemCount: images.length,
                itemBuilder: (ctx, i) {
                  final p = images[i];
                  return GestureDetector(
                    onTap: () { Navigator.pop(ctx); _openImageViewer(images, i); },
                    child: ClipRRect(borderRadius: BorderRadius.circular(10),
                      child: Image.file(io.File(p), fit: BoxFit.cover, cacheWidth: 240,
                        errorBuilder: (_, __, ___) => Container(color: cs.surfaceContainerHigh, child: Icon(Icons.broken_image_outlined, color: cs.onSurfaceVariant)))),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
            if (audios.isNotEmpty) ...[
              Text('Audio', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
              const SizedBox(height: 8),
              ...audios.map((p) => _audioTile(p, cs)),
            ],
          ]));
      });
  }

  static String _imgMarker(String path) => '[[img:$path]]';
  static String _audioMarker(String path) => '[[audio:$path]]';

  void _insertAtCursor(String text) {
    _ensureActiveTextBlock();
    final ctrl = _activeCtrl;
    final t = ctrl.text;
    final sel = ctrl.selection;
    final pos = sel.isValid ? sel.start.clamp(0, t.length) : t.length;
    final before = pos > 0 && t[pos - 1] != '\n' ? '\n' : '';
    final after = (pos < t.length && t[pos] != '\n') ? '\n' : '';
    final insert = '$before$text$after';
    ctrl.insertPlainAt(pos, insert, caret: pos + insert.length);
    _lastTextByCtrl[ctrl] = ctrl.text;
    _blocks[_activeBlock].focus?.requestFocus();
  }

  static const _allowedImageExts = {'.jpg', '.jpeg', '.png', '.webp', '.gif', '.heic', '.heif', '.bmp'};
  static const _allowedAudioExts = {'.m4a', '.aac', '.mp3', '.wav', '.ogg', '.flac', '.opus'};
  static const _maxMediaBytes = 25 * 1024 * 1024; // 25MB

  static String _extOf(String path) {
    final i = path.lastIndexOf('.');
    if (i < 0) return '';
    return path.substring(i).toLowerCase();
  }

  static bool _looksLikeImage(List<int> b, String ext) {
    if (b.length < 4) return false;
    // JPEG
    if (b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) return {'.jpg', '.jpeg'}.contains(ext) || ext.isEmpty;
    // PNG
    if (b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47) return ext == '.png' || ext.isEmpty;
    // GIF
    if (b[0] == 0x47 && b[1] == 0x49 && b[2] == 0x46) return ext == '.gif' || ext.isEmpty;
    // BMP
    if (b[0] == 0x42 && b[1] == 0x4D) return ext == '.bmp' || ext.isEmpty;
    // WEBP RIFF....WEBP
    if (b.length >= 12 && b[0] == 0x52 && b[1] == 0x49 && b[2] == 0x46 && b[3] == 0x46 && b[8] == 0x57 && b[9] == 0x45 && b[10] == 0x42 && b[11] == 0x50) return ext == '.webp' || ext.isEmpty;
    // HEIC/HEIF: ....ftypheic/heif/mif1/msf1
    if (b.length >= 12 && b[4] == 0x66 && b[5] == 0x74 && b[6] == 0x79 && b[7] == 0x70) {
      final brand = String.fromCharCodes(b.sublist(8, 12)).toLowerCase();
      if (['heic', 'heix', 'hevc', 'hevx', 'heif', 'mif1', 'msf1'].contains(brand)) return {'.heic', '.heif'}.contains(ext) || ext.isEmpty;
    }
    // Unknown signature: allow only if extension is explicitly allowed (best-effort)
    return _allowedImageExts.contains(ext);
  }

  static bool _looksLikeAudio(List<int> b, String ext) {
    if (b.length < 4) return false;
    // MP3 frame sync or ID3
    if (b[0] == 0x49 && b[1] == 0x44 && b[2] == 0x33) return ext == '.mp3' || ext.isEmpty;
    if (b[0] == 0xFF && (b[1] & 0xE0) == 0xE0) return ext == '.mp3' || ext.isEmpty;
    // WAV RIFF....WAVE
    if (b.length >= 12 && b[0] == 0x52 && b[1] == 0x49 && b[2] == 0x46 && b[3] == 0x46 && b[8] == 0x57 && b[9] == 0x41 && b[10] == 0x56 && b[11] == 0x45) return ext == '.wav' || ext.isEmpty;
    // OGG
    if (b[0] == 0x4F && b[1] == 0x67 && b[2] == 0x67 && b[3] == 0x53) return {'.ogg', '.opus'}.contains(ext) || ext.isEmpty;
    // FLAC
    if (b[0] == 0x66 && b[1] == 0x4C && b[2] == 0x61 && b[3] == 0x43) return ext == '.flac' || ext.isEmpty;
    // M4A/AAC in MP4 container: ....ftyp
    if (b.length >= 12 && b[4] == 0x66 && b[5] == 0x74 && b[6] == 0x79 && b[7] == 0x70) {
      final brand = String.fromCharCodes(b.sublist(8, 12)).toLowerCase();
      if (['m4a ', 'm4b ', 'mp42', 'isom', 'iso2'].contains(brand) || brand.startsWith('m4')) return {'.m4a', '.aac'}.contains(ext) || ext.isEmpty;
    }
    // AAC ADTS
    if (b[0] == 0xFF && (b[1] & 0xF6) == 0xF0) return {'.aac', '.m4a'}.contains(ext) || ext.isEmpty;
    return _allowedAudioExts.contains(ext);
  }

  Future<io.File?> _safeCopyMedia(String srcPath, io.Directory noteDir, {required Set<String> allowedExts, required String prefix, required String fallbackExt, required bool isImage}) async {
    final src = io.File(srcPath);
    if (!await src.exists()) { _snack('File tidak ditemukan: ${srcPath.split('/').last}'); return null; }
    final len = await src.length();
    if (len <= 0) { _snack('File kosong: ${srcPath.split('/').last}'); return null; }
    if (len > _maxMediaBytes) { _snack('File terlalu besar (maks 25MB): ${srcPath.split('/').last}'); return null; }
    var ext = _extOf(srcPath);
    if (!allowedExts.contains(ext)) ext = fallbackExt;
    if (!allowedExts.contains(ext)) { _snack('Format file tidak didukung: ${srcPath.split('/').last}'); return null; }

    final raf = await src.open();
    final header = await raf.read(16);
    await raf.close();
    final okSig = isImage ? _looksLikeImage(header, ext) : _looksLikeAudio(header, ext);
    if (!okSig) { _snack('Format/isi file tidak valid (ditolak demi keamanan): ${srcPath.split('/').last}'); return null; }

    final safeName = '${prefix}_${DateTime.now().microsecondsSinceEpoch}$ext';
    final dest = io.File('${noteDir.path}/$safeName');
    await src.copy(dest.path);
    return dest;
  }

  // ---------- images ----------
  Future<void> _addImages() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp', 'gif', 'heic', 'heif', 'bmp'],
        allowMultiple: true,
      );
      if (result == null || result.files.isEmpty) return;
      final dir = await getApplicationDocumentsDirectory();
      final noteDir = io.Directory('${dir.path}/catatan_media');
      if (!await noteDir.exists()) await noteDir.create(recursive: true);
      final current = _current();
      if (current == null) return;
      final paths = List<String>.from(current.imagePaths);
      final added = <String>[];
      for (final f in result.files) {
        final p = f.path;
        if (p == null) continue;
        final copied = await _safeCopyMedia(p, noteDir, allowedExts: _allowedImageExts, prefix: 'img', fallbackExt: '.jpg', isImage: true);
        if (copied == null) continue;
        paths.add(copied.path);
        added.add(copied.path);
      }
      if (added.isEmpty) return;
      await context.read<CatatanProvider>().saveCatatan(current.copyWith(imagePaths: paths, updatedAt: DateTime.now()));
      // Insert image markers at cursor so image appears inline among text.
      final markers = added.map(_imgMarker).join('\n');
      _insertAtCursor(markers);
      await _flush();
      _rebuildBlocksFromSerialized();
      if (mounted) setState(() { _note = _current(); });
    } catch (e) { _snack('Gagal menambah gambar: $e'); }
  }

  Future<void> _removeImage(String path) async {
    final current = _current(); if (current == null) return;
    final paths = List<String>.from(current.imagePaths)..remove(path);
    _blocks.removeWhere((b) => b.kind == _BlockKind.image && b.path == path);
    if (_blocks.isEmpty) _blocks.add(_makeTextBlock(''));
    if (!_blocks.any((b) => b.kind == _BlockKind.text)) _blocks.add(_makeTextBlock(''));
    _activeBlock = _blocks.lastIndexWhere((b) => b.kind == _BlockKind.text);
    if (_activeBlock < 0) _activeBlock = 0;
    final content = _serializeBlocks();
    await context.read<CatatanProvider>().saveCatatan(current.copyWith(imagePaths: paths, content: content, updatedAt: DateTime.now()));
    try { final f = io.File(path); if (await f.exists()) await f.delete(); } catch (_) {}
    if (mounted) setState(() { _note = _current(); });
  }

  // ---------- audio ----------
  Future<void> _toggleRecord() async {
    if (_recording) {
      final path = await _recorder.stop();
      await _ampSub?.cancel();
      _ampSub = null;
      setState(() { _recording = false; _amp = -60; });
      if (path != null) {
        final current = _current();
        if (current != null) {
          final f = io.File(path);
          final ok = await f.exists() && await f.length() > 0 && await f.length() <= _maxMediaBytes && _allowedAudioExts.contains(_extOf(path));
          if (!ok) {
            try { if (await f.exists()) await f.delete(); } catch (_) {}
            _snack('Audio tidak valid/terlalu besar/format tidak didukung.');
            return;
          }
          final list = List<String>.from(current.audioPaths)..add(path);
          await context.read<CatatanProvider>().saveCatatan(current.copyWith(audioPaths: list, updatedAt: DateTime.now()));
          _insertAtCursor(_audioMarker(path));
          await _flush();
          _rebuildBlocksFromSerialized();
          if (mounted) setState(() { _note = _current(); });
        }
      }
      return;
    }
    try {
      final has = await _recorder.hasPermission();
      if (!has) { _snack('Izin mikrofon ditolak.'); return; }
      final dir = await getApplicationDocumentsDirectory();
      final noteDir = io.Directory('${dir.path}/catatan_media');
      if (!await noteDir.exists()) await noteDir.create(recursive: true);
      final path = '${noteDir.path}/aud_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000, sampleRate: 44100), path: path);
      _ampSub = _recorder.onAmplitudeChanged(const Duration(milliseconds: 120)).listen((a) {
        if (mounted) setState(() => _amp = a.current);
      });
      setState(() { _recording = true; });
    } catch (e) { _snack('Gagal mulai rekam: $e'); }
  }

  Future<void> _togglePlay(String path) async {
    try {
      if (_playingPath == path) {
        await _player.pause();
        setState(() => _playingPath = null);
        return;
      }
      await _player.stop();
      await _player.play(DeviceFileSource(path));
      setState(() { _playingPath = path; _playPos = Duration.zero; });
    } catch (e) { _snack('Gagal memutar audio: $e'); }
  }

  Future<void> _removeAudio(String path) async {
    final current = _current(); if (current == null) return;
    if (_playingPath == path) { await _player.stop(); _playingPath = null; }
    final list = List<String>.from(current.audioPaths)..remove(path);
    _blocks.removeWhere((b) => b.kind == _BlockKind.audio && b.path == path);
    if (_blocks.isEmpty) _blocks.add(_makeTextBlock(''));
    if (!_blocks.any((b) => b.kind == _BlockKind.text)) _blocks.add(_makeTextBlock(''));
    _activeBlock = _blocks.lastIndexWhere((b) => b.kind == _BlockKind.text);
    if (_activeBlock < 0) _activeBlock = 0;
    final content = _serializeBlocks();
    await context.read<CatatanProvider>().saveCatatan(current.copyWith(audioPaths: list, content: content, updatedAt: DateTime.now()));
    try { final f = io.File(path); if (await f.exists()) await f.delete(); } catch (_) {}
    if (mounted) setState(() { _note = _current(); });
  }

  // ---------- tags / link / reminder ----------
  Future<void> _editTags() async {
    final current = _current(); if (current == null) return;
    final ctrl = TextEditingController();
    final tags = List<String>.from(current.tags);
    await showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) {
        final cs = Theme.of(ctx).colorScheme;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Label', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface)),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              ...tags.map((t) => InputChip(label: Text(t), onDeleted: () { setS(() => tags.remove(t)); })),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'Label baru (mis. Penting)'), onSubmitted: (v) { final t=v.trim(); if(t.isEmpty) return; setS((){ if(!tags.contains(t)) tags.add(t); }); ctrl.clear(); })),
              IconButton(icon: Icon(Icons.add_circle, color: cs.primary), onPressed: () { final t=ctrl.text.trim(); if(t.isEmpty) return; setS((){ if(!tags.contains(t)) tags.add(t); }); ctrl.clear(); })
            ]),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () async { await context.read<CatatanProvider>().saveCatatan(current.copyWith(tags: tags, updatedAt: DateTime.now())); if (mounted) setState(()=>_note=_current()); if (ctx.mounted) Navigator.pop(ctx); }, child: const Text('Simpan label')))
          ]),
        );
      }));
  }

  Future<void> _linkEvent() async {
    final current = _current(); if (current == null) return;
    final events = context.read<NoteProvider>().allNotes;
    final picked = await showModalBottomSheet<String?>(context: context, backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return SafeArea(child: ListView(shrinkWrap: true, children: [
          const SizedBox(height: 12),
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: cs.outlineVariant, borderRadius: BorderRadius.circular(2)))),
          ListTile(leading: const Icon(Icons.link_off), title: const Text('Tanpa tautan event'), onTap: () => Navigator.pop(ctx, '')),
          ...events.map((e) => ListTile(leading: Icon(Icons.event, color: cs.primary), title: Text(e.title), subtitle: Text(DateFormat('dd MMM yyyy').format(e.eventDate)), onTap: () => Navigator.pop(ctx, e.id))),
          const SizedBox(height: 8),
        ]));
      });
    if (picked == null) return;
    await context.read<CatatanProvider>().saveCatatan(current.copyWith(linkedNoteId: picked.isEmpty ? null : picked, clearLinkedNoteId: picked.isEmpty, noteId: picked, updatedAt: DateTime.now()));
    if (mounted) setState(()=>_note=_current());
  }

  Future<void> _setReminder() async {
    final current = _current(); if (current == null) return;
    final cs = Theme.of(context).colorScheme;
    DateTime date = current.reminderAt ?? DateTime.now().add(const Duration(hours: 1));
    TimeOfDay time = TimeOfDay.fromDateTime(date);
    String repeat = current.reminderRepeat;
    int interval = current.reminderIntervalDays;
    await showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: cs.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) {
        final cs = Theme.of(ctx).colorScheme;
        final label = DateFormat('dd MMM yyyy').format(date) + ' ${time.hour.toString().padLeft(2,'0')}:${time.minute.toString().padLeft(2,'0')}';
        return Padding(padding: EdgeInsets.fromLTRB(20,20,20,MediaQuery.of(ctx).viewInsets.bottom+20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Pengingat catatan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: cs.onSurface)),
          const SizedBox(height: 12),
          ListTile(contentPadding: EdgeInsets.zero, leading: Icon(Icons.calendar_today, color: cs.primary), title: Text(label), subtitle: const Text('Tanggal & jam'), onTap: () async {
            final d = await showDatePicker(context: ctx, initialDate: date, firstDate: DateTime(2020), lastDate: DateTime(2100));
            if (d == null) return;
            final t = await showTimePicker(context: ctx, initialTime: time);
            if (t == null) return;
            setS(() { date = DateTime(d.year,d.month,d.day,t.hour,t.minute); time = t; });
          }),
          const SizedBox(height: 8),
          Text('Ulangi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final e in {'none':'Sekali','daily':'Harian','weekly':'Mingguan','custom':'Custom'}.entries)
              ChoiceChip(label: Text(e.value), selected: repeat == e.key, onSelected: (_) => setS(()=>repeat = e.key), selectedColor: cs.primary.withAlpha(30)),
          ]),
          if (repeat == 'custom') ...[
            const SizedBox(height: 12),
            Row(children: [const Text('Setiap '), SizedBox(width: 70, child: TextFormField(initialValue: '$interval', keyboardType: TextInputType.number, onChanged: (v){ final n=int.tryParse(v); if(n!=null && n>0) interval=n; })), const Text(' hari')]),
          ],
          const SizedBox(height: 16),
          Row(children: [
            if (current.reminderAt != null) TextButton(onPressed: () async { await context.read<CatatanProvider>().setReminder(current.id, null); if (mounted) setState(()=>_note=_current()); if (ctx.mounted) Navigator.pop(ctx); }, child: const Text('Hapus pengingat')),
            const Spacer(),
            ElevatedButton(onPressed: () async { await context.read<CatatanProvider>().setReminder(current.id, DateTime(date.year,date.month,date.day,time.hour,time.minute), repeat: repeat, intervalDays: interval); if (mounted) setState(()=>_note=_current()); if (ctx.mounted) Navigator.pop(ctx); }, child: const Text('Simpan')),
          ])
        ]));
      }));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final provider = context.watch<CatatanProvider>();
    final note = _id == null ? null : (provider.getById(_id!) ?? _note);
    if (note == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Catatan tidak ditemukan')));
    }
    _note = note;
    final fmt = DateFormat('dd MMM yyyy, HH:mm', 'id');
    final linked = note.linkedNoteId != null ? context.watch<NoteProvider>().getNoteById(note.linkedNoteId!) : null;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) async { if (didPop) await _flush(); },
      child: Scaffold(
        backgroundColor: cs.surface,
        appBar: AppBar(
          backgroundColor: cs.surfaceContainerLowest,
          leading: IconButton(icon: Icon(Icons.arrow_back, color: cs.onSurface), onPressed: () async { await _flush(); if (mounted) Navigator.pop(context); }),
          title: Text(note.isArchived ? 'Arsip' : 'Catatan', style: TextStyle(fontWeight: FontWeight.w700, color: cs.onSurface, fontSize: 18)),
          actions: [
            IconButton(icon: Icon(note.isPinned ? Icons.push_pin : Icons.push_pin_outlined, color: note.isPinned ? cs.primary : cs.onSurface), tooltip: 'Pin', onPressed: () async { await _flush(); await context.read<CatatanProvider>().togglePin(note.id); }),
            PopupMenuButton<String>(
              onSelected: (v) async {
                await _flush();
                if (!mounted) return;
                switch (v) {
                  case 'archive': await context.read<CatatanProvider>().toggleArchive(note.id); if (mounted) Navigator.pop(context); break;
                  case 'delete':
                    final ok = await showDialog<bool>(context: context, builder: (d) => AlertDialog(title: const Text('Hapus catatan?'), content: const Text('Catatan akan dihapus permanen.'), actions: [TextButton(onPressed: ()=>Navigator.pop(d,false), child: const Text('Batal')), TextButton(onPressed: ()=>Navigator.pop(d,true), child: const Text('Hapus'))]));
                    if (ok == true && mounted) { await context.read<CatatanProvider>().deleteCatatan(note.id); if (mounted) Navigator.pop(context); }
                    break;
                  case 'link': await _linkEvent(); break;
                  case 'reminder': await _setReminder(); break;
                  case 'labels': await _editTags(); break;
                  case 'images': await _addImages(); break;
                  case 'audio': await _toggleRecord(); break;
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'labels', child: _menuRow(Icons.label_outline, 'Label')),
                PopupMenuItem(value: 'reminder', child: _menuRow(Icons.alarm, note.reminderAt == null ? 'Tambah pengingat' : 'Ubah pengingat')),
                PopupMenuItem(value: 'link', child: _menuRow(Icons.link, 'Tautkan ke event')),
                PopupMenuItem(value: 'images', child: _menuRow(Icons.image_outlined, 'Tambah gambar')),
                PopupMenuItem(value: 'audio', child: _menuRow(_recording ? Icons.stop_circle : Icons.mic_none, _recording ? 'Stop rekam' : 'Rekam audio')),
                const PopupMenuDivider(),
                PopupMenuItem(value: 'archive', child: _menuRow(Icons.archive_outlined, note.isArchived ? 'Pulihkan dari arsip' : 'Arsipkan')),
                PopupMenuItem(value: 'delete', child: _menuRow(Icons.delete_outline, 'Hapus', color: Colors.red)),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                // Header (title/meta/tags/reminder) + content blocks + bottom spacer.
                itemCount: 1 + _blocks.length + 1,
                itemBuilder: (ctx, i) {
                  if (i == 0) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _titleCtrl,
                          focusNode: _titleFocus,
                          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: cs.onSurface, height: 1.2),
                          decoration: InputDecoration(
                            hintText: 'Judul',
                            hintStyle: TextStyle(color: cs.onSurfaceVariant.withAlpha(120)),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            fillColor: Colors.transparent,
                            contentPadding: EdgeInsets.zero,
                          ),
                          maxLines: null,
                          textCapitalization: TextCapitalization.sentences,
                        ),
                        Row(children: [
                          Text('Diedit ${fmt.format(note.updatedAt)}', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                          if (linked != null) ...[
                            const SizedBox(width: 8),
                            InkWell(onTap: _linkEvent, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: cs.tertiary.withAlpha(20), borderRadius: BorderRadius.circular(999)), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.link, size: 12, color: cs.tertiary), const SizedBox(width: 4), Text(linked.title, style: TextStyle(fontSize: 11, color: cs.tertiary, fontWeight: FontWeight.w600))]))),
                          ],
                        ]),
                        const SizedBox(height: 8),
                        Divider(color: cs.outlineVariant.withAlpha(120)),
                        const SizedBox(height: 8),
                        if (note.tags.isNotEmpty) ...[
                          Wrap(spacing: 8, runSpacing: 8, children: note.tags.map((t) => Chip(label: Text(t), onDeleted: () async { final tags = List<String>.from(note.tags)..remove(t); await context.read<CatatanProvider>().saveCatatan(note.copyWith(tags: tags, updatedAt: DateTime.now())); })).toList()),
                          const SizedBox(height: 8),
                        ],
                        if (note.reminderAt != null) ...[
                          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), decoration: BoxDecoration(color: cs.primary.withAlpha(14), borderRadius: BorderRadius.circular(10)),
                            child: Row(children: [Icon(Icons.alarm, size: 16, color: cs.primary), const SizedBox(width: 8), Expanded(child: Text('Pengingat: ${DateFormat('dd MMM yyyy, HH:mm').format(note.reminderAt!)}${note.reminderRepeat != 'none' ? ' • ${_repeatLabel(note.reminderRepeat, note.reminderIntervalDays)}' : ''}', style: TextStyle(fontSize: 12, color: cs.onSurface))), IconButton(icon: const Icon(Icons.close, size: 16), onPressed: () => context.read<CatatanProvider>().setReminder(note.id, null))])),
                          const SizedBox(height: 8),
                        ],
                      ],
                    );
                  }
                  final blockIndex = i - 1;
                  if (blockIndex >= _blocks.length) return const SizedBox(height: 40);
                  final b = _blocks[blockIndex];
                  if (b.kind == _BlockKind.text) return _textBlockField(cs, b, blockIndex);
                  if (b.kind == _BlockKind.image) return _imageBlock(cs, b, blockIndex, note);
                  return _audioBlock(cs, b, blockIndex);
                },
              ),
            ),
            _formatBar(cs),
          ],
        ),
      ),
    );
  }

  String _repeatLabel(String r, int days) {
    switch (r) { case 'daily': return 'harian'; case 'weekly': return 'mingguan'; case 'custom': return 'setiap $days hari'; default: return 'sekali'; }
  }

  Widget _menuRow(IconData icon, String label, {Color? color}) => Row(children: [Icon(icon, size: 20, color: color), const SizedBox(width: 10), Text(label, style: TextStyle(color: color))]);

  Widget _textBlockField(ColorScheme cs, _NoteBlock b, int index) {
    final isFirst = index == _blocks.indexWhere((x) => x.kind == _BlockKind.text);
    return TextField(
      controller: b.ctrl,
      focusNode: b.focus,
      onTap: () {
        _activeBlock = index;
        _handleEditorTap(b);
        _syncToolbarState();
      },
      onChanged: (_) { _activeBlock = index; },
      style: TextStyle(fontSize: 16, color: cs.onSurface, height: 1.6),
      decoration: InputDecoration(
        hintText: isFirst ? 'Tulis catatan...' : '',
        hintStyle: TextStyle(color: cs.onSurfaceVariant.withAlpha(120)),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        fillColor: Colors.transparent,
        contentPadding: EdgeInsets.zero,
        isCollapsed: true,
      ),
      maxLines: null,
      minLines: isFirst && _blocks.where((x) => x.kind != _BlockKind.text).isEmpty ? 8 : 1,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
    );
  }

  Widget _imageBlock(ColorScheme cs, _NoteBlock b, int index, CatatanModel note) {
    final exists = !kIsWeb && io.File(b.path).existsSync();
    final images = _blocks.where((x) => x.kind == _BlockKind.image && (!kIsWeb && io.File(x.path).existsSync())).map((x) => x.path).toList();
    final imgIndex = images.indexOf(b.path);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Stack(children: [
        GestureDetector(
          onTap: exists ? () => _openImageViewer(images.isEmpty ? [b.path] : images, imgIndex < 0 ? 0 : imgIndex) : null,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: exists
                ? Image.file(
                    io.File(b.path),
                    width: double.infinity,
                    fit: BoxFit.fitWidth,
                    cacheWidth: 900,
                    gaplessPlayback: true,
                    errorBuilder: (_, __, ___) => _brokenMedia(cs, 'Gambar tidak bisa dibuka'),
                  )
                : _brokenMedia(cs, 'Gambar tidak ditemukan'),
          ),
        ),
        Positioned(top: 8, right: 8, child: Row(children: [
          _mediaActionBtn(Icons.open_in_full, () {
            final imgs = images.isEmpty ? [b.path] : images;
            _openImageViewer(imgs, imgIndex < 0 ? 0 : imgIndex);
          }),
          const SizedBox(width: 6),
          _mediaActionBtn(Icons.close, () => _removeImage(b.path)),
        ])),
      ]),
    );
  }

  Widget _audioBlock(ColorScheme cs, _NoteBlock b, int index) {
    final exists = !kIsWeb && io.File(b.path).existsSync();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: exists ? _audioTile(b.path, cs) : _brokenMedia(cs, 'Audio tidak ditemukan'),
    );
  }

  Widget _brokenMedia(ColorScheme cs, String msg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cs.surfaceContainerHigh, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [Icon(Icons.broken_image_outlined, color: cs.onSurfaceVariant), const SizedBox(width: 8), Expanded(child: Text(msg, style: TextStyle(color: cs.onSurfaceVariant)))]),
    );
  }

  Widget _mediaActionBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }

  Widget _formatBar(ColorScheme cs) {
    final ls = _lineState();
    Widget sep() => Container(width: 1, height: 22, margin: const EdgeInsets.symmetric(horizontal: 4), color: cs.outlineVariant.withAlpha(90));
    return Container(
      decoration: BoxDecoration(color: cs.surfaceContainerLowest, border: Border(top: BorderSide(color: cs.outlineVariant.withAlpha(60)))),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: SafeArea(top: false, child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          _fmtBtn(cs, Icons.format_bold, 'Bold', () => _toggleMark(_Mark.bold), active: _activeCtrl.markActive(_Mark.bold)),
          _fmtBtn(cs, Icons.format_italic, 'Italic', () => _toggleMark(_Mark.italic), active: _activeCtrl.markActive(_Mark.italic)),
          _fmtBtn(cs, Icons.format_underlined, 'Underline', () => _toggleMark(_Mark.underline), active: _activeCtrl.markActive(_Mark.underline)),
          _fmtBtn(cs, Icons.format_strikethrough, 'Coret', () => _toggleMark(_Mark.strike), active: _activeCtrl.markActive(_Mark.strike)),
          sep(),
          _fmtBtn(cs, ls.checked ? Icons.check_box : Icons.check_box_outlined, 'Checklist', _toggleCheckbox, active: ls.checkbox),
          _fmtBtn(cs, Icons.format_list_bulleted, 'List titik', () => _toggleListKind('bullet'), active: ls.bullet),
          _fmtBtn(cs, Icons.format_list_numbered, 'List nomor', () => _toggleListKind('numbered'), active: ls.numbered),
          sep(),
          _fmtBtn(cs, Icons.image_outlined, 'Gambar', _addImages),
          _recordButton(cs),
          _fmtBtn(cs, Icons.perm_media_outlined, 'Media', _openMediaGallery),
        ]),
      )),
    );
  }

  Widget _fmtBtn(ColorScheme cs, IconData icon, String tip, VoidCallback onTap, {bool active = false}) {
    return Tooltip(
      message: tip,
      child: InkWell(
        onTap: onTap,
        canRequestFocus: false,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: active ? cs.primary.withAlpha(24) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: active ? cs.primary : cs.onSurfaceVariant),
        ),
      ),
    );
  }

  Widget _recordButton(ColorScheme cs) {
    if (!_recording) {
      return IconButton(icon: Icon(Icons.mic_none, color: cs.onSurfaceVariant), tooltip: 'Rekam audio', onPressed: _toggleRecord);
    }
    // recording indicator with amplitude visualization
    final level = ((_amp + 60) / 60).clamp(0.0, 1.0); // 0..1
    final bars = 5;
    return InkWell(
      onTap: _toggleRecord,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: Colors.red.withAlpha(20), borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.stop_circle, color: Colors.red, size: 20),
          const SizedBox(width: 8),
          ...List.generate(bars, (i) {
            final threshold = i / bars;
            final active = level > threshold;
            final h = 4.0 + (i * 3.0);
            // small level -> dots, higher -> taller bars
            return Container(
              width: 4,
              height: active ? h : 4,
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              decoration: BoxDecoration(
                color: active ? (level > 0.7 ? Colors.red : cs.primary) : cs.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
          const SizedBox(width: 6),
          Text('REC', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.red)),
        ]),
      ),
    );
  }

  Widget _audioTile(String path, ColorScheme cs) {
    final name = path.split('/').last;
    final playing = _playingPath == path;
    final pos = playing ? _playPos : Duration.zero;
    final dur = playing && _playDur.inMilliseconds > 0 ? _playDur : const Duration(seconds: 1);
    final progress = (pos.inMilliseconds / dur.inMilliseconds).clamp(0.0, 1.0);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: cs.surfaceContainerLow, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        IconButton(icon: Icon(playing ? Icons.pause_circle_filled : Icons.play_circle_fill, color: cs.primary), onPressed: () => _togglePlay(path)),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: cs.onSurface)),
          const SizedBox(height: 4),
          ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: progress, minHeight: 4, backgroundColor: cs.outlineVariant.withAlpha(60), color: cs.primary)),
        ])),
        IconButton(icon: Icon(Icons.delete_outline, color: cs.error, size: 20), onPressed: () => _removeAudio(path)),
      ]),
    );
  }
}

class _ImageViewerPage extends StatefulWidget {
  final List<String> paths;
  final int initialIndex;
  const _ImageViewerPage({required this.paths, required this.initialIndex});
  @override
  State<_ImageViewerPage> createState() => _ImageViewerPageState();
}

class _ImageViewerPageState extends State<_ImageViewerPage> {
  late final PageController _page;
  late int _index;
  final TransformationController _transform = TransformationController();

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _page = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _page.dispose();
    _transform.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _transform.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_index + 1} / ${widget.paths.length}', style: const TextStyle(color: Colors.white)),
        actions: [
          IconButton(icon: const Icon(Icons.zoom_out_map), tooltip: 'Reset zoom', onPressed: _resetZoom),
        ],
      ),
      body: PageView.builder(
        controller: _page,
        itemCount: widget.paths.length,
        onPageChanged: (i) { setState(() => _index = i); _resetZoom(); },
        itemBuilder: (ctx, i) {
          final p = widget.paths[i];
          return Center(
            child: InteractiveViewer(
              transformationController: _transform,
              minScale: 1.0,
              maxScale: 5.0,
              child: kIsWeb
                  ? Image.network(p, fit: BoxFit.contain)
                  : Image.file(
                      io.File(p),
                      fit: BoxFit.contain,
                      // Cap decode size to avoid OOM on very large photos while keeping zoom usable.
                      cacheWidth: 2048,
                      filterQuality: FilterQuality.medium,
                      errorBuilder: (_, __, ___) => Center(child: Icon(Icons.broken_image_outlined, color: Colors.white70, size: 48)),
                    ),
            ),
          );
        },
      ),
      bottomNavigationBar: widget.paths.length <= 1 ? null : Container(
        color: Colors.black,
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.paths.length, (i) => Container(
            width: 8, height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(shape: BoxShape.circle, color: i == _index ? Colors.white : Colors.white38),
          )),
        ),
      ),
    );
  }
}
