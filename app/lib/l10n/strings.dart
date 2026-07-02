import 'package:flutter/widgets.dart';

/// Supported UI languages.
enum AppLang {
  /// English.
  en,

  /// Japanese.
  ja,

  /// Simplified Chinese.
  zh,

  /// Korean.
  ko,
}

/// The locales offered by the app, in display order.
const List<Locale> kSupportedLocales = [
  Locale('en'),
  Locale('ja'),
  Locale('zh'),
  Locale('ko'),
];

/// Localized UI strings for English / Japanese / Chinese / Korean. Selected by
/// the active locale; ARB-based gen_l10n can replace this later.
@immutable
class AppStrings {
  /// Creates strings for [lang].
  const AppStrings(this.lang);

  /// Resolves strings for the current [BuildContext]'s locale.
  factory AppStrings.of(BuildContext context) =>
      AppStrings(langForLocale(Localizations.localeOf(context)));

  /// The active language.
  final AppLang lang;

  /// Maps a [Locale] to an [AppLang] (defaulting to English).
  static AppLang langForLocale(Locale locale) => switch (locale.languageCode) {
    'ja' => AppLang.ja,
    'zh' => AppLang.zh,
    'ko' => AppLang.ko,
    _ => AppLang.en,
  };

  /// The human-readable name of a language (in that language).
  static String nameOf(AppLang lang) => switch (lang) {
    AppLang.en => 'English',
    AppLang.ja => '日本語',
    AppLang.zh => '中文',
    AppLang.ko => '한국어',
  };

  String _t(String en, String ja, String zh, String ko) => switch (lang) {
    AppLang.en => en,
    AppLang.ja => ja,
    AppLang.zh => zh,
    AppLang.ko => ko,
  };

  /// App title / wordmark.
  String get appTitle => 'Chromadice';

  /// Start action (main menu).
  String get start => _t('Start', 'スタート', '开始', '시작');

  /// "Language" label.
  String get language => _t('Language', '言語', '语言', '언어');

  /// "Score" label.
  String get score => _t('SCORE', 'スコア', '分数', '점수');

  /// "Best" label.
  String get best => _t('BEST', 'ベスト', '最高', '최고');

  /// New-game action.
  String get newGame => _t('New game', '新しいゲーム', '新游戏', '새 게임');

  /// How-to-play action / title.
  String get howToPlay => _t('How to play', '遊び方', '玩法', '게임 방법');

  /// Game-over heading.
  String get gameOver => _t('Game over', 'ゲームオーバー', '游戏结束', '게임 오버');

  /// New-best celebration label.
  String get newBest => _t('New best!', '自己ベスト更新！', '最高分！', '최고 기록!');

  /// Close action.
  String get close => _t('Close', '閉じる', '关闭', '닫기');

  /// Paused heading.
  String get paused => _t('Paused', '一時停止', '暂停', '일시정지');

  /// Resume action.
  String get resume => _t('Resume', '再開', '继续', '계속');

  /// Quit-confirmation title.
  String get quitTitle => _t('Quit game?', 'ゲームをやめる？', '退出游戏？', '게임을 종료할까요?');

  /// Quit-confirmation body.
  String get quitBody => _t(
    "Your current game won't be saved.",
    '今のゲームは保存されません。',
    '当前游戏不会被保存。',
    '현재 게임은 저장되지 않습니다.',
  );

  /// Cancel action.
  String get cancel => _t('Cancel', 'キャンセル', '取消', '취소');

  /// Quit action.
  String get quit => _t('Quit', 'やめる', '退出', '종료');

  /// Chain / combo label.
  String get chain => _t('CHAIN', 'チェイン', '连击', '체인');

  /// Lock action.
  String get lock => _t('LOCK', 'ロック', '锁定', '잠금');

  /// Hint shown under the tray.
  String get pickHint => _t(
    'Place dice, then LOCK to score',
    'ダイスを置いて、LOCKで確定＆スコア',
    '放置骰子，按 LOCK 得分',
    '주사위를 놓고 LOCK으로 득점',
  );

  /// Help intro line.
  String get helpIntro => _t(
    'Place dice on the board and press LOCK. Lined-up groups clear and score.',
    'ダイスを置いて LOCK すると、揃ったダイスが消えてスコアに。',
    '把骰子放到棋盘上并按 LOCK。成形的组合会消除并得分。',
    '주사위를 보드에 놓고 LOCK을 누르면 맞춰진 조합이 사라지며 득점합니다.',
  );

  /// "Combos that clear" section title.
  String get helpClearsTitle =>
      _t('Combos that clear', '消える組み合わせ', '可消除的组合', '사라지는 조합');

  /// "Near miss (small points)" section title.
  String get helpNearMissTitle => _t(
    'Near miss — small points',
    '惜しい形（少し加点）',
    '差一点（少量得分）',
    '아쉬운 형태(약간 득점)',
  );

  /// "Doesn't clear" section title.
  String get helpNoClearTitle => _t('No score', '加点なし', '不得分', '득점 없음');

  /// "Lines that count" section title.
  String get helpGroupsTitle =>
      _t('Lines that count', '揃う場所', '计入的连线', '인정되는 줄');

  /// Where-lines-count body text.
  String get helpGroupsBody => _t(
    'Rows, columns, diagonals, any 2x2 square (incl. the centre) and the four '
        'corners. Clear several at once for a combo bonus!',
    '横・縦・斜め・2×2の四角（真ん中も）・四隅、どこでもOK。複数同時でコンボ！',
    '行、列、对角线、任意 2×2 方块（含中心）和四角。一次消除多个可获连击奖励！',
    '가로·세로·대각선·2×2 사각형(중앙 포함)·네 모서리. 한 번에 여러 개를 지우면 콤보 보너스!',
  );

  /// Combo label: same colour and number.
  String get comboSameColorNumber =>
      _t('Same colour + number', '同色・同数字', '同色同数字', '같은 색+숫자');

  /// Combo label: same-colour run.
  String get comboSameColorRun =>
      _t('Same-colour run', '同色・連番', '同色顺子', '같은 색 연속');

  /// Combo label: rainbow of one number.
  String get comboRainbow =>
      _t('Rainbow (one number)', '全色・同数字', '全色同数字', '무지개(같은 숫자)');

  /// Combo label: full set.
  String get comboFullSet => _t('Full set', 'フルセット', '全套', '풀세트');

  /// Combo label: a non-matching mix.
  String get comboMix => _t('Just a mix', 'バラバラ', '杂乱', '뒤죽박죽');

  /// Combo label: same colour but numbers are not a run.
  String get comboSameColorMixed => _t(
    'Same colour, not a run',
    '同じ色・連番じゃない',
    '同色但非顺子',
    '같은 색이지만 연속 아님',
  );

  /// Combo label: same number but a colour is repeated.
  String get comboSameNumberDiff => _t(
    'Same number, repeated colour',
    '同じ数字でも色がかぶる',
    '同数字但颜色重复',
    '같은 숫자지만 색 중복',
  );
}
