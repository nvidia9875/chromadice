# Chromadice — パズル・ダイスゲーム（Lock 'n' Roll 系リメイク）開発プラン（Flutter / iOS + Android）

> **アプリ名: Chromadice**（原作 Lock 'n' Roll Pro の名称は商標回避のため不使用）。bundle id = `com.<studio>.chromadice`（studio名のみ未定）。

> 本ドキュメントは「漏れのない・しっかりした開発手法」を満たすための包括プラン。4本の技術リサーチ（アーキ / 描画ジュース / テスト公開 / ゲームフィール科学）と2本のレッドチーム・レビュー（プロダクト/法務/UX、エンジニアリング/運用）を統合済み。実装はまだ行わない。

## Context（なぜ・何を・狙い）

かつて iOS にあった名作パズル・ダイスゲーム **Lock 'n' Roll Pro**（Canned Bananas LLC）を、現代の iOS/Android 両対応でゼロから復刻する。デザインは `binaryshrey/Dice` のようなミニマル路線。最重要の体験価値は「**揃って消える瞬間の気持ちよさ（game feel / juice）**」で、スコアが上にポップして爽快感を演出する。最終ゴールは **App Store / Google Play への公開**。

**確定方針:** v1=**ローカル完結**（オフライン・端末内ハイスコア）、収益=**プレミアム/広告なし**（原作「Pro=広告なし」思想に合致、IAP/オンライン順位は将来拡張の余地だけ用意）、描画=**Flutter-firstハイブリッド**（Widget+CustomPainterジュース層、Flame不採用）。環境=Flutter 3.44.4 導入済（Web/macOS ✓、Xcode/Android SDK は公開フェーズで導入）。

> ⚠️ **ゲームのルール/メカニクスは著作権保護対象外なので再実装は安全**だが、原作の**名称・アイコン・ダイスアート・音・テキストは保護対象**。すべて自前で新規制作し、**名称は改名**する（§0参照）。

---

## 0. 🚨 着手前の必須ゲート（Phase 0 ブロッカー）

| # | ゲート | 内容 | 理由 |
|---|---|---|---|
| **G1** | **改名（商標）→ 確定: `Chromadice`** | 出願前に **JPO(J-PlatPat)/USPTO の class 9・41 クリアランス**、App Store Connect/Play Console の名称空き、`.app`/`.com`・SNSハンドルを同日に確保。bundle id=`com.<studio>.chromadice`。 | 原作は**今もAmazon Appstoreで現役販売**。同名は商標複合・公開後テイクダウンの危険。bundle idは永続で再利用不可。 |
| **G2** | **法務ドキュメント** | (1) プライバシーポリシーURL（JA+EN・安定ホスティング、**v1=「データ収集なし」**の簡潔版）、(2) 利用規約/EULA、(3) サポート連絡先（メール/URL=ストア必須）。 | **両ストアはデータ無しでもプライバシーポリシー必須**。**v1はSentry不採用＝データ収集なし**なので同意ゲート不要。 |
| **G3** | **リポジトリ初期化** | `git init`、Flutter/Dart `.gitignore`、ブランチ戦略（trunk/GitHub-flow）、Conventional Commits + commitlint、PRテンプレ/CODEOWNERS、ブランチ保護（CI緑+1レビュー必須）、`gitleaks` 秘密スキャン。 | プロジェクトは未git化。"solid methodology" の土台。 |
| **G4** | **ブランド最小実装** | アプリ名・スタジオ名・bundle id/package・最小ビジュアルアイデンティティ（パレット/タイポ/アイコン方向）を確定。 | ストア予約・全体設計に波及し永続。 |

---

## 1. プロダクト・スコープ / モード

| 区分 | v1 | 将来フェーズ |
|---|---|---|
| プレイ | エンドレス（スコアアタック） | — |
| **デイリーチャレンジ** | **seed=日付で全員同一盤面・結果シェア**（シードRNG資産を活用、ローカル完結で実現可） | サーバ集計順位 |
| 記録 | 端末内ハイスコア + **スコア履歴/統計UI** | グローバル順位（Firebase/Supabase + 不正対策） |
| 実績/共有 | （任意・余力で） | アチーブメント、SNSシェア画像 |
| 収益 | プレミアム/広告なし | IAP（`in_app_purchase`/RevenueCat）— repository裏に隠して後付け |

---

## 2. ゲーム設計仕様（復元 + 具体化、`ScoreConfig`で一元管理しプレイテスト調整）

- **盤面:** 4×4（16マス）。各セル=空 or ダイス1個。**重力なし**（配置パズル。消去はマスを空きに戻すだけ、match-3落下ではない）。
- **ダイス:** `number∈{1..4}`、`color∈{c0..c3}`。色は**カラーブラインド安全パレット + 色ごとに固有のシンボル/ピップ形状**で冗長符号化（§4）。
- **RNG:** エンジン内に**プラットフォーム安定な自前PRNG（xorshift128+/PCG）**を実装（`dart:math Random`はDartバージョン/web=JS53bitで再現性が崩れる）。シード注入式、ゴールデン列テストで固定。**move-log/replay形式（seed+順序付き手）をv1から定義**（再現・クラッシュ再現・将来の不正対策）。
- **ターン進行:** 4個ロール→空きマスに全配置→ロック→20グループ評価→プライムコンボ消去+加点→繰り返し。
- **得点グループ（20）:** 行4・列4・対角2・重なり2×2が9・四隅1。1ダイスは最大7グループに同時所属。
- **プライムコンボ（成立で当該4ダイス消滅+加点）** 希少度順・暫定base（調整可）:
  | 種別 | 条件 | base |
  |---|---|---|
  | P1 | 同色 ＆ 同数字 | 100 |
  | P2 | 同色 ＆ 数字全違い | 50 |
  | P3 | 色全違い ＆ 同数字 | 50 |
  | P4 | 色全違い ＆ 数字全違い | 25 |
- **コンボ倍率:** 1配置で複数グループ同時成立 → 倍率（escalation駆動源）。
- **エッジケース（Phase 1で仕様テスト化）:** ①空き<4の部分配置/終了トリガー正確化、②**ソフトロック/合法手なし検出**、③ハイスコア同点の tie-break、④ジョーカー（フェーズ2）の20グループ相互作用と「1枚-25%」の累積、⑤「有効な配置」の定義。
- **終了 → 最終スコア → ハイスコア保存。**

---

## 3. UX / インタラクション（コア体験の確定が必要）

- **配置モデル（最重要・Phase 3前に確定）:** トレイ→セルの**ドラッグ&ドロップ**を主、**タップ選択→タップ配置**を代替。ロック前は**並べ替え可**。発火したグループを視覚ハイライト。
- **コア・セッションUX:** Undo（ロック前）、リスタート/新規、ポーズ、中断確認、**再起動時レジューム**、ライフサイクル自動保存。
- **オンボーディング:** 初回ガイド付き1ターン体験 + 常時アクセス可能な **How to Play / ルール画面**（原作が消えていて参照先がないため必須）+ 初回エンプティステート。
- **空/エラー/初回状態**を明示設計。

---

## 4. ビジュアル & アクセシビリティ設計システム

- **デザイン方向:** ミニマルだが「テンプレ然」を避け、意図的なパレット + タイポ・ペアリング + light/dark方針を**早期に確定**（自分のdesign-qualityルール準拠。dark自動採用しない）。デザイントークンを `shared/`。
- **🎨 カラーブラインド対応（コア機構ゆえ必須・WCAG 1.4.1）:** 色で同/異を判定するゲームのため色のみ依存は不可（赤緑＝deuteran/protanで~8%の男性が混同）。**色ごとに固有シンボル/ピップ形状**、**CVD安全パレット（Okabe-Ito等）**、グレースケールでも識別可能、設定にカラーブラインドトグル。Phase 3で設計（後付け禁止）。
- **スクリーンリーダー:** 各セルの数字+色、スコアイベントを VoiceOver/TalkBack に `Semantics` で読み上げ。
- **Dynamic Type / text-scaler** 対応（HUD/ルールがクリップしない）、**タッチターゲット44×44pt**監査（iPhone SEで4×4+トレイは窮屈）、**WCATコントラスト**チェック。
- **レスポンシブ/向き:** 縦/横方針、**iPad/タブレット**レイアウト（Apple別審査）、小型端末、**セーフエリア/ノッチ/Dynamic Island**。ブレークポイントを golden/visual テストに。

---

## 5. 技術アーキテクチャ

**核心: ルールエンジンを「純粋Dart・Flutter非依存・ゼロ依存」パッケージに物理分離。** 決定論的・100%単体テスト可能になる。

| 観点 | 採用 | 補足 |
|---|---|---|
| 状態管理/DI | **Riverpod 3.x**（state+DI兼用、get_it不採用） | RNG/clockもprovider注入。**自動リトライ（3.0既定10回）はゲーム/エンジンprov'derで明示OFF**（footgun）。 |
| ドメインモデル | エンジン=**plain `sealed`+final+pattern matching**（ゼロ依存・網羅switch）。アプリDTO=**freezed 3.x**+`json_serializable` | Save/Score/Settingsに `schemaVersion` を初日から。 |
| 永続化 | **Drift**（ハイスコア/履歴/オートセーブsnapshot）+ **shared_preferences**（設定） | **Web対応の決着が必要（§下）。** トランザクション+デバウンス保存。`MigrationStrategy`をv1から。 |
| **Web永続化の決着（C3）** | **Web=開発/プレビュー専用**とし、**In-memory DB + ハプティクス無効のグレースフルデグレード**。実永続化/ハプティクスは macOS/実機で検証。（代替: Drift WASM `sqlite3.wasm`+`drift_worker.js` を入れる） | dev loopがWebなので `sqlite3_flutter_libs`（ネイティブ専用）では**Webで黙って動かない**。ADR化。 |
| エラー処理 | 境界ごとに **sealed `Result`**、エンジンはドメイン違反でthrowしない | 不正手は値（`MoveResult.Illegal`）。Drift/IO例外はrepositoryで`Failure`にマップ。**読込時にスキーマ検証し破損セーブは破棄**（クラッシュ回避）。 |
| ライフサイクル/保存 | `AppLifecycleListener` で `paused/inactive/detached` 保存。**原子的（temp/トランザクション swap）**+デバウンス。 | 途中killでセーブ破損を防ぐ。 |
| オーディオセッション | SoLoud をバックグラウンドで suspend/resume、iOS audio category、Android audio focus、**iOSサイレントスイッチ尊重**。 | 電池/音切れ対策。 |

**設定スキーマ:** prefsにmigration概念が無いので設定スキーマ進化も versioning。タイムスタンプは**UTC保存・ローカル表示**。

---

## 6. フォルダ構成（melos + Dart pub workspace モノレポ）

```
chromadice/                       # workspace root（pubspec: resolution: workspace）
├─ melos.yaml                     # bootstrap順: engine→persistence→app, run test/analyze/gen
├─ docs/
│  ├─ adr/                        # MADR形式の意思決定記録（§9）
│  └─ PLAN.md                     # 本プランのプロジェクト内コピー
├─ packages/
│  ├─ chromadice_engine/                 # 純粋Dart。flutter/永続化を一切importしない（custom_lintで強制）
│  │  ├─ lib/ models/ rules/(20グループ,combo_detector) engine/(prng,replay) config/(score_config)
│  │  └─ test/                    # dart test。例示TDD + プロパティテスト。目標95-100%
│  └─ chromadice_persistence/            # Drift + repository実装（差し替え可能な詳細）
└─ app/                           # Flutter（feature-first）
   └─ lib/ features/(game,scores,settings,onboarding) feel/(EffectsDirector,FeelConfig,particles,shake,popups)
      shared/(tokens,widgets) l10n/(arb) di/ main.dart  + flavors(dev/prod)
```

---

## 7. 気持ちよさ（最重要）— ゲームフィール設計

科学的根拠: Swink *Game Feel* / Jonasson-Purho "Juice it or lose it" / Vlambeer "Art of Screenshake" / Disney 12原則 / 報酬予測誤差=Schultz1997 / クロスモーダル統合 / ピーク・エンドの法則 / Hicks2019・Kao CHI2024（juiciness実証: **比例・成功依存が動機を上げ、単なる増幅はagencyを損ね逆効果。中庸が最良**）。

**原則:** ①視覚+音+触覚を~30–50ms以内に**同期発火**、②**比例・成功依存**（やり過ぎ厳禁）、③**ANTICIPATION→IMPACT(ピーク)→REWARD→SETTLE(エンド)**、④コンボ/連鎖で escalation（ピッチ+1半音/段、shake/particle/slow-mo単調増だが**上限クランプ**）。

**EffectsDirectorアーキ:** 純粋ロジックは意味イベント（`onCombo/onCascade/onGameOver`）だけ発火。Directorが1つの同期バーストに翻訳。マスタTickerで Particle（プール式・`drawRawAtlas`バッチ・`RepaintBoundary`）/ ShakeController（trauma model `shake=trauma²`,Perlin,decay）/ timeScale / hit-stop を駆動。AudioBus（`flutter_soloud`プリロード、`comboPitch(n)=2^(n/12)`）。HapticBus（`HapticFeedback`→`advanced_haptics`、**HapticBus抽象の裏に隔離しリリースをゲートしない**）。

**消滅コレオグラフィ（実装サマリ。全表はFeelConfig化）:** anticipation 1.0→1.08(90ms,easeOutCubic) → t90で **白フラッシュα0→0.6→0(単発・非ストロボ)＋scale→1.15(easeOutBack)＋hit-stop60–130ms＋trauma+=0.25–0.7(≤0.9)＋clear SFX(+1半音/段)＋haptic＋particle8–40(cool→white-hot,加算glow)** → dice dissolve(scale→0+fade) → **score popup上昇48–60px** → HUD count-up(`TweenAnimationBuilder<int>`) → settle。combo≥5でslow-mo(timeScale1→0.3→1,120–180ms)。

**フローティング・スコア（ダイス消滅→上にポップ）:** 消去群の重心の少し上に発生、同時消去は**1数字に集約**、連鎖は段ごと約14px高く+半音上げスタガー。上昇48–60px(easeOutQuart)、±8–14px揺らぎ、寿命~800ms。スケール0→1.2(120ms,easeOutBack)→1.0（数字は安定、パンチは背後glow）。値は即時表示（カウントアップはHUD合計）。色階層 T1オフホワイト→T2ゴールド→T3オレンジ/赤glow→T4白熱+大。プール式・最大同時5・recycle。

**パフォーマンス/デバイス階層:** 端末クラスで particle/shake/audio voices をキャップ。Impellerシェーダ**ウォームアップ**で初回jank回避。**iOS Info.plist `CADisableMinimumFrameDurationOnPhone=YES`（ProMotion 120fpsに必須）**。プール/atlasのメモリ上限。

**アクセシビリティ/倫理:** reduce-motion（`MediaQuery.disableAnimations`自動+手動）でshake/slow-mo/particle停止→opacity cross-fade、スコアはfade維持。**WCAG 2.3.1/2.3.2: フラッシュ毎秒3回未満・単発ソフトbloom・飽和赤回避**。個別トグル（shake/haptics/sound/particle強度+マスタ軽減）。juiceは「やったことの比例反映」に留め、作為的near-miss/射幸ループ/FOMOは入れない。

---

## 8. 国際化（i18n/l10n）

`flutter_localizations` + `intl` + ARB を **Phase 3から**。全文字列を外部化、**JA+EN**（UI・ストア掲載・プライバシーポリシー）。**スコア整形 `+1,200` は `NumberFormat` 経由**（ロケール対応、ハードコード禁止）。

---

## 9. 開発手法（TDD + テスト + ADR + 品質ゲート）

**テストピラミッド:**
| 層 | ツール | 対象 | 目標 |
|---|---|---|---|
| 単体 | `package:test`+`fake_async` | エンジン全般（シードPRNG） | **95–100%** |
| **プロパティ** | `glados`/`propcheck` | 不変条件: シード再現決定性、score≥0、消去セル保存則 vs グループ重なり、所属≤7、`resolveClears`停止、倍率単調、必ず終局到達 | エンジンの要 |
| Widget | `flutter_test`+**mocktail** | メニュー/HUD/ダイアログ（挙動） | 主要 |
| Golden | **alchemist**（golden_toolkit廃止） | 盤面/ダイス/テーマ/ブレークポイント。**`loadAppFonts`+DPR固定+単一CI OS** | 主要状態 |
| 結合/E2E | `integration_test`(+`patrol`) | フルプレイ通し | クリティカルパス |
| **移行** | Drift schema snapshot+`MigrationTester`、save/load往復、**破損データ fixture**、**ダウングレード（未来schema）** | 永続化の堅牢性 | 必須 |
| **パフォ** | `integration_test`+`reportTimelineData`、フレーム予算をゲート | バースト中jank無し | 予算順守 |
| **a11y** | semantics自動チェック、CVD識別、コントラスト、`textScaleFactor`オーバーフロー | 包摂性 | 必須 |
| **EffectsDirector契約** | 記録用フェイクDirectorで発火イベント列を期待タイムラインと突合 | ジュースの「テスト可能」主張の実体 | 必須 |

- **カバレッジ:** `very_good test --coverage --min-coverage 80 --exclude-coverage "*.g.dart"`。全体80%/エンジン95%+。CIでゲート。
- **ADR:** `docs/adr/`（MADR）で主要決定（Riverpod-as-DI、Flame不採用、Drift採用、モノレポ、sealed×freezed、自前PRNG、Web=dev専用）を記録。
- **静的解析:** `very_good_analysis` + `custom_lint`/`riverpod_lint`。
- **Phase別 Definition of Done** を各フェーズに明記（例: Phase1=エンジン≥95%・プロパティ緑・解析0警告・ADR記載）。

---

## 10. ツーリング & 構成管理

- **コードジェネレーション方針:** `*.g.dart`/`*.freezed.dart` の commit-vs-regenerate を明示決定。**CIに stale 検出**: `build_runner build --delete-conflicting-outputs` → `git diff --exit-code`。生成順 engine→persistence→app。
- **依存governance:** SDK制約ピン、`pubspec.lock`方針（appはcommit/packagesは非）、**Dependabot/Renovate**（pub対応）、`pub outdated`/ライセンス監査。リスク注記: **`advanced_haptics ^0.0.6`=0.0.x単独保守・iOS/Androidのみ**→HapticBus裏に隔離しリリースをゲートしない。
- **ビルドフレーバー:** dev/prod + `--dart-define-from-file`（Sentry DSN・環境名・**機能フラグ=joker-enabled等**）。QA/テストビルドがSentryを汚さない。
- **シークレット:** keystore/`.p8`/match passphrase/DSN を**リポジトリに置かない**。gitleaks/trufflehog をCI。将来トークンは `flutter_secure_storage`。

---

## 11. CI/CD

- **GitHub Actions（PR検証）:** analyze（very_good_analysis）→ test+coverageゲート(≥80) → codegen-stale検出 → Android(AAB)ビルド。Linux無料枠中心、**必須ステータスチェックでマージ保護**、pub/Gradle/CocoaPods/build_runnerキャッシュ、並行キャンセル。
- **Codemagic（リリース）:** Flutter-native署名・**TestFlight + Play internal/closed 配信**。
- **PRパイプライン と tag/releaseパイプラインを分離。** シークレットマトリクス（各シークレットの保管場所/権限/ローテ）を文書化。
- **バージョン自動化:** tag から `version+build` 導出、CHANGELOG/リリースノート生成。**ロールバック**: Play段階ロールアウト停止 + Sentryクラッシュ率閾値で配信停止。

---

## 12. 可観測性（**v1=不採用** / post-v1）

**確定: v1はSentry不採用＝「データ収集なし」ラベル**（最短公開・法務最小）。post-v1で採用する場合のみ: **Dart難読化 `--obfuscate --split-debug-info` + シンボルアップロード**（dSYM/ProGuard mapping/Dartシンボル）、release+dist を `version+build` にタグ、ANR捕捉、**PIIスクラブ**、サンプリング、環境別DSNゲート、**crashコンテキストに seed+move-log 添付**（一発再現）。

---

## 13. 公開 & ストア（2026要件）

- **アカウント/コスト:** Apple **$99/年**、Google Play **$25(一回)**。bundle id/package名は**両ストア永続**→早期予約（係争マーク非含有）。
- **Apple:** 署名（Fastlane `match`）、App Store Connect、TestFlight、**Privacy Manifest `PrivacyInfo.xcprivacy`**、栄養ラベル、**新年齢レーティング質問票（必須化済）**。審査24–48h（新規3–7日）。**dSYMアップロード**、bitcode廃止。
- **Google Play:** Play App Signing、**Data safetyフォーム**、**target API 36 を初日から**（2026/8/31以降 新規必須・残り約2ヶ月）、**AAB必須**、**R8/ProGuard keep-rules**（drift/sqlite3/soloud/Sentryネイティブ）、`minify/shrinkResources`、ABI別`.so`のサイズ留意。**クローズドテスト関門: 新規個人アカウント=12テスター×14日連続 → 公開の最長クリティカルパス**。初回審査7–14日。
- **年齢レーティング/賭博ニュアンス:** IARC + Apple質問票を事前ドラフト。実マネー賭博でないため**gambling非該当**だがcasino表現・射幸ガチャ確率は避け低レーティング維持。**子供向けに設定しない**（COPPA/Families回避、Sentry絡みでも重要）。
- **ストア掲載/ASO:** タイトル/サブタイトル/キーワード、説明(JA+EN)、プロモ文、What's new、**サポートURL/メール(必須)**、カテゴリ、スクショ、**Play 1024×500 フィーチャーグラフィック**。
- **最小OS/対応端末マトリクス:** soloud iOS13+/Android21+、advanced_haptics Core Haptics=iPhone8+（iPad不可）、web ブラウザ下限。

---

## 14. アセット & ライセンス・パイプライン

アプリアイコン・ダイスアート・スプラッシュ・**SFX（ジュースの核。`flutter_soloud`ピッチラダー用のクリーンな単発SFX）**・任意BGM・ローカライズ済スクショ・**フォント（埋め込みライセンス確認）** をどこから得るか定義。**原作アセットは流用禁止・全て新規**。ロイヤリティフリー/CC素材は出典記録、`LICENSES.md` 整備。Web安全フォーマット（Safari ogg/mp3留意）。アプリ内 `showLicensePage`（OSSライセンス）。

---

## 15. フェーズ別ロードマップ（各DoD付き）

- **Phase 0 — 基盤/ゲート:** G1改名 / G2法務 / G3 git / G4ブランド。モノレポscaffold（melos+workspace、`app`/`chromadice_engine`/`chromadice_persistence`）、very_good_analysis、CI骨組み、フレーバー、ADR雛形、Web/macOS起動確認。**DoD: 名称確定・git保護・CI緑・空アプリ起動。**
- **Phase 1 — エンジン(TDD):** 自前PRNG+replay → models(sealed) → 20グループ → combo検出(P1–P4)+倍率 → engine(roll/applyMove/resolveClears/終了/エッジケース) → ScoreConfig。例示+**プロパティテスト**。**DoD: ≥95%・プロパティ緑・Flutter非依存・ADR。**
- **Phase 2 — 永続化:** Drift(HighScore/SaveGame, schemaVersion, MigrationStrategy v1) + prefs設定。repository interface + Failure。原子的オートセーブ。**移行/破損/ダウングレード テスト。DoD: 往復・破損・移行テスト緑。**
- **Phase 3 — 基本UI(遊べる):** Riverpod配線、盤面/ダイス描画(CustomPainter+**CVD冗長符号化**)、**配置UX確定**、ターン進行、HUD、ゲームオーバー、Undo/リスタート/ポーズ/レジューム、**オンボーディング/How to Play**、i18n(JA+EN)、Semantics。alchemist golden + widgetテスト。**DoD: 一通り遊べる・a11y基本・golden。**
- **Phase 4 — 🎇 ジュース:** 独立「ジュース実験場」画面で消滅演出をホットリロード調整 → EffectsDirector + particles + trauma shake + hit-stop + soloudピッチラダー + フローティングスコア + 触覚 + slow-mo。reduce-motion/トグル/WCAG/デバイス階層/120fps Info.plist。**DoD: 実機で気持ちよさ確認・契約テスト・perf予算順守。**
- **Phase 5 — 周辺/公開準備:** 設定、デイリーチャレンジ、スコア履歴/統計、アイコン/スプラッシュ、（post-v1）Sentry、年齢レーティング/Privacy Manifest/Data safety、ストアメタデータ/スクショ、Xcode/Android SDK導入、Codemagic配信。**DoD: 提出物一式・難読化+シンボル・ストア審査要件充足。**
- **Phase 6 — ベータ→公開（最長ポール）:** TestFlight内部 **＋ Play クローズドテスト（12人×14日）を即開始**。段階rollout、クラッシュ監視、レビュー対応runbook。**DoD: 両ストア審査通過・段階公開・監視稼働。**

---

## 16. 検証（どう確認するか）

- **エンジン:** `melos run test` / `dart test`。既知盤面でP1–P4・倍率・終了・シード再現を assert（AAA）+ プロパティ不変条件。`very_good test --coverage --min-coverage 80`。
- **UI:** `flutter test`（widget+alchemist golden）。`flutter run -d chrome`/macOS でホットリロード手動QA。
- **ジュース:** 実験場画面で FeelConfig を変えつつ**実機目視**（iPhone/Android）、reduce-motion ON/OFF・各トグル・WCAGフラッシュ閾値。
- **永続化:** 移行/破損/ダウングレード/ライフサイクル保存テスト。
- **パフォ:** profile/releaseで `reportTimelineData` フレーム予算ゲート、120fps確認、バーストjank無し。
- **公開前:** `flutter analyze` クリーン、CI緑、難読化+シンボル、a11y/CVD/コントラスト/Dynamic Type。

---

## 17. 主要依存（pubspec 概要）

- **chromadice_engine:** 実行時依存なし / dev: `test`, `glados`(プロパティ)
- **chromadice_persistence:** `drift`,`drift_flutter`,`sqlite3_flutter_libs`(+web時 `sqlite3.wasm`/`drift_worker.js`),`path_provider` / dev: `drift_dev`,`build_runner`
- **app(実行時):** `flutter_riverpod`^3.3,`riverpod_annotation`,`freezed_annotation`,`json_annotation`,`shared_preferences`,`flutter_localizations`,`intl`,`flutter_soloud`,`flutter_animate`,`advanced_haptics`(任意`flutter_shaders`/`confetti`),`package_info_plus`,`chromadice_engine`/`chromadice_persistence`(path)（`sentry_flutter`はpost-v1）
- **app(dev):** `build_runner`,`riverpod_generator`,`freezed`,`json_serializable`,`custom_lint`,`riverpod_lint`,`very_good_analysis`,`mocktail`,`alchemist`,`fake_async`,`glados`,`flutter_launcher_icons`,`flutter_native_splash`(任意`patrol`)
- **root(dev):** `melos`

---

## 18. 未決定 / リスク（要ユーザー判断）

| # | 項目 | 推奨 | 影響 |
|---|---|---|---|
| D1 | ~~アプリ名/ブランド~~ | **確定: `Chromadice`**（出願前にJPO/USPTO class9・41確認推奨） | 解決済 |
| D2 | ~~v1でSentry採用~~ | **確定: 不採用＝データ収集なし** | 解決済 |
| D3 | ~~Webの役割~~ | **確定: dev/プレビュー専用**（永続=in-memory, haptics無効） | 解決済 |
| D4 | 配点/評価タイミング（配置毎 vs ロック後） | ロック後・プレイテスト調整（ScoreConfig吸収） | 体験 |
| D5 | ジョーカー | フェーズ2（v1は機能フラグで無効可） | スコープ |
| D6 | モノレポ採用 | 採用（solid路線）。軽量化なら単一pkg+lint境界 | 構成の重さ |

> **最長クリティカルパス: Play 12テスター×14日（target API36と合わせ公開窓が約2ヶ月でタイト）。studio名/bundle id・商標クリアランスも早期に確定。**

---

**次アクション（承認後）:** Phase 0 を実行 — 改名確定 → git init/.gitignore/保護 → モノレポscaffold → very_good_analysis解析クリーン → Web/macOS空アプリ起動。続けて Phase 1 エンジンTDD（自前PRNG→models→20グループ→combo→終了、プロパティテスト）。
