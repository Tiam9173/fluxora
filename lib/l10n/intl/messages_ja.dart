// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ja locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'ja';

  static String m0(role) => "${role}候補を追加";

  static String m1(role) => "${role}予備候補を追加";

  static String m2(added, removed) => "グループ +${added} / -${removed}";

  static String m3(count) => "グループの変更: ${count}";

  static String m4(added, removed) => "ノード +${added} / -${removed}";

  static String m5(count) => "ノード設定の変更: ${count}";

  static String m6(nodes, groups, members, rules) =>
      "順序の変更: ノード ${nodes}、グループ ${groups}、メンバー ${members}、ルール ${rules}";

  static String m7(added, removed) => "ルール +${added} / -${removed}";

  static String m8(count) => "${count} 件のグループ参照を破棄";

  static String m9(count) => "${count} 件のルールを破棄";

  static String m10(from, to) => "${from} → ${to}";

  static String m11(date) => "${date} に更新";

  static String m12(alias) => "${alias} 自動選択";

  static String m13(alias) => "${alias} ノード";

  static String m14(count) => "上書きスクリプトは ${count} 個のノードを認識します";

  static String m15(count) => "${count} 件のルールプロバイダーをスキップ";

  static String m16(names) =>
      "削除する前に、次の集約からこのサブスクリプションを外すか、基本サブスクリプションを変更してください：${names}";

  static String m17(nodes, groups, rules) =>
      "${nodes} ノード · ${groups} グループ · ${rules} ルール";

  static String m18(completed, total) => "チェック中 (${completed}/${total})...";

  static String m19(count) => "${count} 個のノードをインポートしました";

  static String m20(hop) => "🔗 ダイヤラー: ${hop}";

  static String m21(name) => "ダイヤラー: ${name}";

  static String m22(index) => "中継ノード ${index}";

  static String m23(server, port) => "住宅 IP ${server}:${port}";

  static String m24(count) =>
      "検索と絞り込みは保存された ${count} 件の詳細のみが対象です。集計にはこの一覧に含まれない変更も含みます。";

  static String m25(name) => "以前の名前：${name}";

  static String m26(count) => "同期完了：${count} 件のサブスクリプションに変更";

  static String m27(before, after) => "比較対象のノード：${before} → ${after}";

  static String m28(count) => "詳細は最大 ${count} 件です。集計には比較したすべてのノードを含みます。";

  static String m29(count) => "${count} 個の無効ノードを削除しました";

  static String m30(name) => "ノード「${name}」を削除してもよろしいですか？";

  static String m31(error) => "グループの作成に失敗しました: ${error}";

  static String m32(name) => "空白グループ「${name}」を作成しました。ノードを追加してください";

  static String m33(count) => "${Intl.plural(count, other: '日')}";

  static String m34(label) => "選択した ${label} を削除しますか？";

  static String m35(label) => "選択した ${label} を削除しますか？";

  static String m36(field) =>
      "DNS 設定の ${field} が無効です。YAML の構造、フィールド名、値の型を確認してください。";

  static String m37(feature) =>
      "${feature} の設定を完全に復元できませんでした。サービスを停止して再試行してください。";

  static String m38(feature) => "${feature} の設定を適用できませんでした。以前の設定に戻しました。";

  static String m39(feature) => "${feature} の設定を保存できませんでした。変更は適用されていません。";

  static String m40(details) => "接続に失敗しました：${details}";

  static String m41(node) => "ノード ${node} の最近のイベントでは失敗率が 60% を超えています。";

  static String m42(result) =>
      "${result} 直接接続の検査では前段チェーンを確認できません。サービス起動後に選択したノードを検査できます。";

  static String m43(node) => "入口ノード ${node} は利用できません。選び直してください。";

  static String m44(hop) => "先にホップ ${hop} の接続を復旧してください。";

  static String m45(details) => "Google の接続検査に失敗しました：${details}";

  static String m46(name) =>
      "ポリシーグループ ${name} には静的除外フィルターがあります。入口グループとして使用してください。";

  static String m47(details, hop) =>
      "ホップ ${hop} が失敗しました（${details}）。後続のチェーンを接続できません。";

  static String m48(role) => "${role}のノードを選択してください。";

  static String m49(hop, node) =>
      "ホップ ${hop} にシステム予約名またはチェーングループ名は使用できません：${node}";

  static String m50(hop, node) => "ホップ ${hop} のノード ${node} は利用可能なプロキシ一覧にありません。";

  static String m51(first, node, second) =>
      "ホップ ${first} と ${second} で同じノードは使用できません：${node}";

  static String m52(node, role) => "障害は${role}と強く相関しています：${node}";

  static String m53(details) =>
      "チェーンの転送は正常ですが、公開 IP サービスがタイムアウトしたか利用できません：${details}";

  static String m54(entry, exit) => "出口ノード ${exit} の入口ノード ${entry} がありません。";

  static String m55(name) => "生成された名前が既存の設定と競合しています：${name}";

  static String m56(node) => "ノード ${node} に接続または認証できませんでした。";

  static String m57(node) => "ノード ${node} への接続またはハンドシェイクに失敗しました。";

  static String m58(name) => "プロキシノードが見つかりません：${name}";

  static String m59(node) => "ノード ${node} への接続がタイムアウトしました。";

  static String m60(details) => "検査に失敗しました：${details}";

  static String m61(details) => "チェーンのトポロジーが無効です：${details}";

  static String m62(node, role) =>
      "${role}ノード ${node} はこのプロファイルにありません。選び直してください。";

  static String m63(name) => "プロキシプロバイダーが見つかりません：${name}";

  static String m64(details) => "プロキシチェーンに循環依存があります：${details}";

  static String m65(attempt, total) => "検査中（${attempt}/${total}）…";

  static String m66(attempts) => "${attempts} 回試行しましたが検査に失敗しました。";

  static String m67(attempt, seconds, total) =>
      "ネットワークが不安定です。${seconds} 秒後に再試行します（${attempt}/${total}）…";

  static String m68(targets) =>
      "一部のサービスに制限があります（${targets}）。基本接続は正常です。利用可能なサービスを選んでください。";

  static String m69(hop) => "前段のホップ ${hop} が失敗したため、このホップを接続できません。";

  static String m70(details) => "WARP の検査に失敗しました：${details}";

  static String m71(node) => "WARP 入口ノード ${node} がないか、循環を形成しています。";

  static String m72(status) => "Cloudflare の登録に失敗しました（HTTP ${status}）。";

  static String m73(label) => "${label} は必須項目です";

  static String m74(label) => "${label} はすでに存在します";

  static String m75(reason) => "フェイルオーバーに失敗しました：${reason}";

  static String m76(node) => "フェイルオーバーに成功し、[${node}] へスムーズに切り替えました";

  static String m77(count) => "${Intl.plural(count, other: '時間')}";

  static String m78(count) => "${count} 個のランディングプロキシノードをインポートしました";

  static String m79(helperServiceName) =>
      "旧バージョンの Fluxora ヘルパーサービスが、ユーザーの書き込み可能なフォルダーに登録されています。この構成は安全でないため、上書きしません。\n\n変更は行われていません。修復するには、管理者権限のコマンドプロンプトで以下を実行し、再インストールしてください：\n\n    sc stop ${helperServiceName}\n    sc delete ${helperServiceName}\n\n既存のサービス実行ファイル：";

  static String m80(displayName) => "実行中の ${displayName} を終了しています…";

  static String m81(count) => "${count}";

  static String m82(count) => "${count} 件の設定";

  static String m83(count) => "${Intl.plural(count, other: '分')}";

  static String m84(count) => "${Intl.plural(count, other: 'ヶ月')}";

  static String m85(name) => "ノードを追加しました: ${name}";

  static String m86(count) => "前回テストに失敗した ${count} 個のノードを削除します";

  static String m87(name) => "ノードを削除しました: ${name}";

  static String m88(count) => "${count} 個のノードを削除しました";

  static String m89(name) => "${name} を編集";

  static String m90(count) => "重複ノードを ${count} 個削除";

  static String m91(count) => "${count} 組の重複を検出";

  static String m92(name) => "ノード管理 · ${name}";

  static String m93(proto) => "例: 香港 01 - ${proto}";

  static String m94(done, total) => "テスト中 ${done}/${total}";

  static String m95(label) => "${label} はありません";

  static String m96(label) => "${label} は数値である必要があります";

  static String m97(from, to) => "ポート ${from} は使用中のため、今回は ${to} を使用します";

  static String m98(label) => "${label} は1024〜49151の範囲で指定してください（0で無効）";

  static String m99(name) => "プリプロキシとランディングプロキシ · ${name}";

  static String m100(statusCode) =>
      "プロファイルのインポートに失敗しました。通信状態を確認するかURLをリセットしてください ( HTTPエラーコード: ${statusCode} )";

  static String m101(count) => "${Intl.plural(count, other: '${count}日前')}";

  static String m102(count) => "${Intl.plural(count, other: '${count}時間前')}";

  static String m103(count) => "${Intl.plural(count, other: '${count}分前')}";

  static String m104(count) => "${Intl.plural(count, other: '${count}か月前')}";

  static String m105(count) => "${Intl.plural(count, other: '${count}年前')}";

  static String m106(count) => "${count} 件選択中";

  static String m107(error) => "チェック失敗：${error}";

  static String m108(name) => "使用中: ${name}";

  static String m109(count) => "${count} 件のサブスクリプションを更新しました";

  static String m110(index) => "サブスクリプション ${index}";

  static String m111(completed, total) => "完了 ${completed} / ${total}";

  static String m112(total, success, failed, skipped) =>
      "要求 ${total} · 更新 ${success} · 失敗 ${failed} · スキップ ${skipped}";

  static String m113(value0) => "回答 ${value0} 件";

  static String m114(value0) =>
      "${value0}\nアプリのクエリはこのプロバイダーを使用し、代替 DNS には切り替わりません。プロバイダーのアドレスの解決にのみネットワークの DNS を使います。プロファイル、スクリプト、WARP の他の DNS 設定は一時停止され、設定内容は保持されます。LAN 内の名前を解決できない場合があります。システムの DoT 検証の成功を示すものではありません。";

  static String m115(number) => "アプリ ${number}";

  static String m116(value0) => "キャッシュ ${value0}";

  static String m117(name, source) => "${name}（取得元：${source}）";

  static String m118(average, best) => "応答遅延：最短 ${best} ms · 平均 ${average} ms";

  static String m119(count, names) => "検出したノード：${count} · ${names}";

  static String m120(name, role) =>
      "${role}（${name}）のチェックに失敗しました。この区間は使用できません。";

  static String m121(action) => "下の「${action}」を押してヘルスチェックを開始します。";

  static String m122(value0) => "変更 ${value0} 件";

  static String m123(path) => "このノード名またはグループ名は ${path} ですでに定義されています。";

  static String m124(column, line) => "${line} 行、${column} 列";

  static String m125(count, outcome) => "${outcome} · 検出件数：${count}";

  static String m126(value0) => "表示件数を制限しています。変更は合計 ${value0} 件です。";

  static String m127(feature) => "${feature} の識別子が無効または重複しています。";

  static String m128(item, limit) => "${item} が ${limit} の上限を超えています。";

  static String m129(limit) => "バックアップが ${limit} の上限を超えています。";

  static String m130(feature) => "${feature} のメタデータが無効です。";

  static String m131(milliseconds) => "コアは ${milliseconds} ミリ秒以内に準備完了しませんでした。";

  static String m132(details, operation) =>
      "WebDAV の${operation}に失敗しました：${details}";

  static String m133(attempts) =>
      "${attempts} 回試行しましたが、サーバーに新しいバックアップを確認できませんでした。";

  static String m134(coreName, appName) =>
      "${coreName}を承認できませんでした。macOSがアプリをブロックしている場合は、次を実行してください: xattr -dr com.apple.quarantine /Applications/${appName}.app";

  static String m135(resources, settings) =>
      "MRS ルールがキャッシュされていません。インターネットに接続して「${settings} > ${resources}」から MRS をダウンロードし、再試行してください。";

  static String m136(value0) => "ノードの除外でグループ ${value0} が空になります。条件を絞ってください。";

  static String m137(value0) =>
      "このデバイスの Fluxora プロキシ通信量が、通知用に設定した容量の ${value0}% に達しました。";

  static String m138(value0) =>
      "アイコンセットを読み取れませんでした。保存済みデータは変更されていません：${value0}";

  static String m139(value) => "${value} ms";

  static String m140(value0) => "その他の差分（${value0}）";

  static String m141(value0) => "ほかに ${value0} 件の問題があります。";

  static String m142(value0) => "その他のプロファイル（${value0}）";

  static String m143(value0) => "ネットワークの修復に失敗しました：${value0}";

  static String m144(value0) => "ノード · 0${value0}";

  static String m145(value0) => "観測された終端：${value0}";

  static String m146(value0) => "パディング ${value0} バイト";

  static String m147(value0) => "事前チェックの指摘 ${value0} 件";

  static String m148(value0) => "プロセスの優先度を変更できません：${value0}";

  static String m149(value0, value1) =>
      "プロファイル ${value0} 件 · スクリプト ${value1} 件";

  static String m150(value0) =>
      "複数のプロバイダーに [${value0}] があります。専用グループまたはノードの接頭辞を使用してください。";

  static String m151(value0) => "選択したノードに循環依存があります：${value0}";

  static String m152(value0) => "ノード [${value0}] はサブスクリプションにありません。選択し直してください。";

  static String m153(reason) => "起動できませんでした：${reason}";

  static String m154(value0) => "レコードが ${value0} 件見つかりました";

  static String m155(name) => "スクリプト「${name}」の内容が保存されていません。";

  static String m156(value0) => "スクリプトの冒頭：${value0}";

  static String m157(value0) => "さらに表示（${value0}）";

  static String m158(value0) => "グループ ${value0} を使用";

  static String m159(id) => "デバイスの準備完了（ID：${id}）。押すと再生成します。";

  static String m160(endpoint, mtu, reserved) =>
      "エンドポイント：${endpoint} · MTU：${mtu} · Reserved：${reserved}";

  static String m161(license) => "👑 WARP+（有効）：${license}";

  static String m162(rule) => "1 行に 1 つの完全な Clash ルールを入力してください。例：\n${rule}";

  static String m163(count) => "設定済みのルール：${count}";

  static String m164(count) => "カスタムルールを保存しました：${count}";

  static String m165(done, total) => "Cloudflare エンドポイントを確認中… ${done}/${total}";

  static String m166(node) => "✈️ 選択した入口ノード：${node}";

  static String m167(label) => "${label} は有効なURLである必要があります";

  static String m168(label) => "${label} をコピーしました";

  static String m169(colo, ip) => "🎉 診断成功！WARP は有効です (拠点: ${colo}, 出口: ${ip})";

  static String m170(name) => "ダイヤラーを ${name} に設定しました";

  static String m171(code) => "エッジ拠点 ${code}";

  static String m172(ip) => "最速ノード ${ip} を使用します";

  static String m173(ip) => "${ip} を使用します";

  static String m174(ip) =>
      "注意：出口 ${ip} に接続しましたが WARP 署名がありません。ダイヤラー設定を確認してください";

  static String m175(loc) => "地域: ${loc}";

  static String m176(label) => "${label} に切り替えました";

  static String m177(count) => "${Intl.plural(count, other: '年')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("アプリについて"),
    "accessControl": MessageLookupByLibrary.simpleMessage("アクセス制御"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "選択したアプリのみVPN経由で通信",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage(
      "アプリのブラック/ホワイトリストを設定",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "選択したアプリをVPN対象外に設定",
    ),
    "account": MessageLookupByLibrary.simpleMessage("アカウント"),
    "action": MessageLookupByLibrary.simpleMessage("操作"),
    "action_mode": MessageLookupByLibrary.simpleMessage("モード切替"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("システムプロキシ"),
    "action_start": MessageLookupByLibrary.simpleMessage("開始 / 停止"),
    "action_tun": MessageLookupByLibrary.simpleMessage("仮想NIC (TUN)"),
    "action_view": MessageLookupByLibrary.simpleMessage("表示 / 非表示"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("Goroutines"),
    "add": MessageLookupByLibrary.simpleMessage("追加"),
    "addLandingProxy": MessageLookupByLibrary.simpleMessage("ランディングプロキシを追加"),
    "addProfile": MessageLookupByLibrary.simpleMessage("プロファイル追加"),
    "addRoleCandidate": m0,
    "addRoleFallbackCandidate": m1,
    "addRule": MessageLookupByLibrary.simpleMessage("ルール追加"),
    "addTunnel": MessageLookupByLibrary.simpleMessage("転送追加"),
    "addUser": MessageLookupByLibrary.simpleMessage("ユーザーを追加"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage("元のルールに追加"),
    "address": MessageLookupByLibrary.simpleMessage("アドレス"),
    "addressHelp": MessageLookupByLibrary.simpleMessage("WebDAVサーバーアドレス"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "有効なWebDAVアドレスを入力してください",
    ),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage("管理者権限で自動起動"),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "管理者モードでOS起動時に自動開始",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage("高度な設定"),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage("Age Key 生成"),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "X25519鍵ペアを生成しました。大切に保管してください",
    ),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage("Age 秘密鍵"),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "正しいAge秘密鍵を先に入力してください",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Age 公開鍵"),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "有効な Age 秘密鍵を入力してください (AGE-SECRET-KEY- で始まる必要があります)",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage("Age 秘密鍵（任意）"),
    "aggregateAddDescription": MessageLookupByLibrary.simpleMessage(
      "基本プロファイルに他のサブスクリプションのノードを追加します",
    ),
    "aggregateApplyNodeOverrides": MessageLookupByLibrary.simpleMessage(
      "メンバーのノード編集を適用",
    ),
    "aggregateBaseProfile": MessageLookupByLibrary.simpleMessage(
      "ベースのサブスクリプション",
    ),
    "aggregateCollapseSources": MessageLookupByLibrary.simpleMessage(
      "元のサブスクリプションを折りたたむ",
    ),
    "aggregateConflicts": MessageLookupByLibrary.simpleMessage("統合の競合"),
    "aggregateCurrent": MessageLookupByLibrary.simpleMessage("現在"),
    "aggregateCustom": MessageLookupByLibrary.simpleMessage("カスタム統合"),
    "aggregateCustomDesc": MessageLookupByLibrary.simpleMessage(
      "ノードは常に統合し、グループ、ルール、ルールプロバイダーを個別に選択できます",
    ),
    "aggregateDefault": MessageLookupByLibrary.simpleMessage("新規集約の既定設定"),
    "aggregateDelete": MessageLookupByLibrary.simpleMessage("集約を削除"),
    "aggregateDesc": MessageLookupByLibrary.simpleMessage(
      "複数のサブスクリプションのノードを 1 つの集約グループにまとめます",
    ),
    "aggregateDiff": MessageLookupByLibrary.simpleMessage("前回適用からの変更"),
    "aggregateDiffGroups": m2,
    "aggregateDiffGroupsChanged": m3,
    "aggregateDiffNodes": m4,
    "aggregateDiffNodesChanged": m5,
    "aggregateDiffOrderChanged": m6,
    "aggregateDiffRules": m7,
    "aggregateDroppedProxies": m8,
    "aggregateDroppedRules": m9,
    "aggregateExpandSources": MessageLookupByLibrary.simpleMessage(
      "元のサブスクリプションを展開",
    ),
    "aggregateFixAliases": MessageLookupByLibrary.simpleMessage("重複エイリアスを修正"),
    "aggregateFixAliasesDone": MessageLookupByLibrary.simpleMessage(
      "エイリアスを更新しました",
    ),
    "aggregateFollowGlobalScript": MessageLookupByLibrary.simpleMessage(
      "グローバルスクリプトに従う",
    ),
    "aggregateFullMerge": MessageLookupByLibrary.simpleMessage("完全統合"),
    "aggregateFullMergeDesc": MessageLookupByLibrary.simpleMessage(
      "ノード、グループ、ルール、スクリプトを統合し、競合にはメンバーのプレフィックスを付けます",
    ),
    "aggregateGroupAuto": MessageLookupByLibrary.simpleMessage("集約自動選択"),
    "aggregateGroupNodes": MessageLookupByLibrary.simpleMessage("集約ノード"),
    "aggregateGroupRenamed": m10,
    "aggregateHideSources": MessageLookupByLibrary.simpleMessage(
      "一覧で元のサブスクリプションをまとめる",
    ),
    "aggregateHideSourcesDesc": MessageLookupByLibrary.simpleMessage(
      "元のサブスクリプションは保持され、集約カードから展開して管理できます。",
    ),
    "aggregateJoin": MessageLookupByLibrary.simpleMessage("集約グループに参加"),
    "aggregateJoinDesc": MessageLookupByLibrary.simpleMessage(
      "この購読のノードを集約グループに統合します",
    ),
    "aggregateLastUpdated": m11,
    "aggregateManage": MessageLookupByLibrary.simpleMessage("集約を管理"),
    "aggregateMemberAuto": m12,
    "aggregateMemberGroup": m13,
    "aggregateMemberScript": MessageLookupByLibrary.simpleMessage("メンバーのスクリプト"),
    "aggregateMemberScriptNote": MessageLookupByLibrary.simpleMessage(
      "メンバーのスクリプトは、そのサブスクリプションでスクリプト上書きが有効な場合のみ実行されます。ノードプールモードではメンバーのルールとグループは統合されません。",
    ),
    "aggregateMembers": MessageLookupByLibrary.simpleMessage("メンバー"),
    "aggregateMergeGroups": MessageLookupByLibrary.simpleMessage(
      "メンバーのグループを統合",
    ),
    "aggregateMergeMemberScripts": MessageLookupByLibrary.simpleMessage(
      "メンバーのスクリプトを適用",
    ),
    "aggregateMergeNodes": MessageLookupByLibrary.simpleMessage(
      "単一の集約グループ（現在の購読を含む）",
    ),
    "aggregateMergeRuleProviders": MessageLookupByLibrary.simpleMessage(
      "メンバーのルールプロバイダーを統合",
    ),
    "aggregateMergeRules": MessageLookupByLibrary.simpleMessage("メンバーのルールを統合"),
    "aggregateMode": MessageLookupByLibrary.simpleMessage("統合モード"),
    "aggregateName": MessageLookupByLibrary.simpleMessage("集約名"),
    "aggregateNew": MessageLookupByLibrary.simpleMessage("新しい集約"),
    "aggregateNoConflicts": MessageLookupByLibrary.simpleMessage("競合はありません"),
    "aggregateNoDiff": MessageLookupByLibrary.simpleMessage("変更なし"),
    "aggregateNoMembers": MessageLookupByLibrary.simpleMessage(
      "集約に参加しているサブスクリプションはありません",
    ),
    "aggregateNodePool": MessageLookupByLibrary.simpleMessage("ノードプール"),
    "aggregateNodePoolDesc": MessageLookupByLibrary.simpleMessage(
      "メンバーのノードを基礎サブスクリプションのグループに追加し、そのルールを維持します",
    ),
    "aggregateNodesOffHint": MessageLookupByLibrary.simpleMessage(
      "オフにするとノード選択と自動選択のグループを別々に表示します",
    ),
    "aggregateNotCurrent": MessageLookupByLibrary.simpleMessage("メンバー"),
    "aggregateOverride": MessageLookupByLibrary.simpleMessage("集約上書き"),
    "aggregateOverrideHint": MessageLookupByLibrary.simpleMessage(
      "統合とスクリプトの後に適用されます",
    ),
    "aggregatePrefix": MessageLookupByLibrary.simpleMessage(
      "集約プレフィックス（空欄なら購読名）",
    ),
    "aggregatePreviewFailed": MessageLookupByLibrary.simpleMessage(
      "有効設定を生成できません",
    ),
    "aggregatePreviewGroups": MessageLookupByLibrary.simpleMessage("グループ"),
    "aggregatePreviewHint": MessageLookupByLibrary.simpleMessage(
      "これはカーネルに渡される最終設定です",
    ),
    "aggregatePreviewLimited": MessageLookupByLibrary.simpleMessage(
      "一部のプロバイダー内容をローカルキャッシュから取得できないため、このプレビューは不完全です。",
    ),
    "aggregatePreviewNodes": MessageLookupByLibrary.simpleMessage("ノード"),
    "aggregatePreviewNote": MessageLookupByLibrary.simpleMessage(
      "ポート、TUN、DNS は常に現在のアプリ設定を使用します。",
    ),
    "aggregatePreviewOverview": MessageLookupByLibrary.simpleMessage("概要"),
    "aggregatePreviewRules": MessageLookupByLibrary.simpleMessage("ルール"),
    "aggregatePreviewSensitive": MessageLookupByLibrary.simpleMessage(
      "この YAML にはパスワードとキーが含まれます。コピーや共有に注意してください。",
    ),
    "aggregatePreviewSourceYaml": MessageLookupByLibrary.simpleMessage(
      "元の YAML",
    ),
    "aggregatePreviewTitle": MessageLookupByLibrary.simpleMessage("有効設定のプレビュー"),
    "aggregatePreviewYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "aggregateProfiles": MessageLookupByLibrary.simpleMessage("集約一覧"),
    "aggregateRename": MessageLookupByLibrary.simpleMessage("集約名を変更"),
    "aggregateScriptAfter": MessageLookupByLibrary.simpleMessage("統合後（推奨）"),
    "aggregateScriptAfterDesc": MessageLookupByLibrary.simpleMessage(
      "すべてのノードを統合してから、統合後の設定に上書きスクリプトを一度実行します",
    ),
    "aggregateScriptBefore": MessageLookupByLibrary.simpleMessage("統合前"),
    "aggregateScriptOff": MessageLookupByLibrary.simpleMessage(
      "上書きスクリプトは有効になっていません",
    ),
    "aggregateScriptSees": m14,
    "aggregateScriptTiming": MessageLookupByLibrary.simpleMessage(
      "スクリプト実行タイミング",
    ),
    "aggregateSharedSettings": MessageLookupByLibrary.simpleMessage(
      "現在、複数の集約は同じ統合設定を共有しています",
    ),
    "aggregateSkippedProviders": m15,
    "aggregateSourceInUse": m16,
    "aggregateSourceMissing": MessageLookupByLibrary.simpleMessage(
      "元のサブスクリプションがありません",
    ),
    "aggregateStats": m17,
    "aggregateStatsFailed": MessageLookupByLibrary.simpleMessage(
      "このサブスクリプションを読み込めません",
    ),
    "aggregateTitle": MessageLookupByLibrary.simpleMessage("集約サブスクリプション"),
    "ago": MessageLookupByLibrary.simpleMessage("前"),
    "agree": MessageLookupByLibrary.simpleMessage("同意する"),
    "allApps": MessageLookupByLibrary.simpleMessage("すべてのアプリ"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("割当済"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("VPN迂回を許可"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage("特定アプリのVPN迂回接続を許可"),
    "allowLan": MessageLookupByLibrary.simpleMessage("LAN共有"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage("LAN経由でのプロキシ接続を許可"),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage(
      "すでに最適化除外リストに登録されています",
    ),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage("タイトルボタン"),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "右上タイトルバーのボタンを常に表示",
    ),
    "amneziaObfsParams": MessageLookupByLibrary.simpleMessage(
      "AmneziaWG 2/3 難読化パラメータ (Jc / Jmin / Jmax / S1 / S2 / H1-H4)",
    ),
    "app": MessageLookupByLibrary.simpleMessage("アプリ"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage("アプリのアクセス制御"),
    "appDesc": MessageLookupByLibrary.simpleMessage("アプリ設定を管理"),
    "application": MessageLookupByLibrary.simpleMessage("アプリケーション"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage("アプリ設定の変更"),
    "ascending": MessageLookupByLibrary.simpleMessage("昇順"),
    "authorized": MessageLookupByLibrary.simpleMessage("認証済み"),
    "auto": MessageLookupByLibrary.simpleMessage("自動"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("自動更新確認"),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "起動時にアップデートを自動確認",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage("接続の自動切断"),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "ノード切り替え時に既存接続を自動切断",
    ),
    "autoDelayTest": MessageLookupByLibrary.simpleMessage("起動後に自動で遅延測定"),
    "autoDelayTestDesc": MessageLookupByLibrary.simpleMessage(
      "サービス起動後、現在のノードまたはチェーンの遅延を一度測定します",
    ),
    "autoInjectGroups": MessageLookupByLibrary.simpleMessage("ポリシーグループに追加"),
    "autoInjectGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "有効な出口プロキシをポリシーグループに追加します",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("自動起動"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage("OS起動時にアプリを自動開始"),
    "autoRun": MessageLookupByLibrary.simpleMessage("自動接続"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage("アプリ起動時に自動でプロキシに接続"),
    "autoScroll": MessageLookupByLibrary.simpleMessage("自動スクロール"),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage("システムDNSを自動設定"),
    "autoSetSystemDnsUnsupported": MessageLookupByLibrary.simpleMessage(
      "DNS の自動設定には systemd-resolved（resolvectl）が必要ですが、このシステムにはありません。",
    ),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("自動更新"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage("自動更新間隔（分）"),
    "back": MessageLookupByLibrary.simpleMessage("戻る"),
    "backup": MessageLookupByLibrary.simpleMessage("バックアップ"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage("バックアップと復元"),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAVまたはローカルでデータを同期",
    ),
    "backupCheckDetails": MessageLookupByLibrary.simpleMessage("チェックの詳細"),
    "backupDeviceAccess": MessageLookupByLibrary.simpleMessage(
      "端末の鍵は移行されません。新端末で Mesh と保護された WebDAV を再認証してください。",
    ),
    "backupManualConflict": MessageLookupByLibrary.simpleMessage(
      "ローカルのソースが競合しています。結合はできません。置換すると上書きされます。",
    ),
    "backupManualRestorable": MessageLookupByLibrary.simpleMessage(
      "復元できる手動ノードのソース",
    ),
    "backupManualSkipped": MessageLookupByLibrary.simpleMessage(
      "移行不可 · ノードを特定できません",
    ),
    "backupPartialHint": MessageLookupByLibrary.simpleMessage(
      "チェックに合格したプロファイルのみを統合します。破損または欠落したプロファイル、集約、スクリプト、その他の設定はスキップします。",
    ),
    "backupPassword": MessageLookupByLibrary.simpleMessage("バックアップパスワード"),
    "backupPreviewValidProfiles": MessageLookupByLibrary.simpleMessage(
      "復元できるプロファイルを確認",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("バックアップ成功"),
    "basicConfig": MessageLookupByLibrary.simpleMessage("カーネル設定"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage("カーネル設定をグローバル変更"),
    "batchCheckingProgress": m18,
    "batchImportLinks": MessageLookupByLibrary.simpleMessage("リンクを一括インポート"),
    "batchImportParseFailed": MessageLookupByLibrary.simpleMessage(
      "有効なノードリンクを解析できませんでした。形式を確認してください。",
    ),
    "batchImportPasteHint": MessageLookupByLibrary.simpleMessage(
      "ここにノードの共有リンクまたはノード構成 (YAML/JSON) を貼り付け...",
    ),
    "batchImportShareLinks": MessageLookupByLibrary.simpleMessage(
      "共有リンクを一括インポート",
    ),
    "batchImportSuccess": m19,
    "batchImportSupportHint": MessageLookupByLibrary.simpleMessage(
      "単一/複数行のリンクまたは YAML/JSON ノード断片に対応：",
    ),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage("バッテリー最適化"),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "バッテリー最適化の除外権限をリクエスト",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("連携"),
    "blacklist": MessageLookupByLibrary.simpleMessage("ブラックリスト"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("ブラックリストモード"),
    "blockComment": MessageLookupByLibrary.simpleMessage("コメント"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("バイパスドメイン"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage("システムプロキシ有効時のみ適用"),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "プライベートネットワークをバイパス",
    ),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "ローカルIP（プライベートIP）を自動バイパス",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("キャッシュアルゴリズム"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "キャッシュが破損しています。クリアしますか？",
    ),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "カメラ権限が拒否されました",
    ),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "QRスキャンにはカメラ権限が必要です。設定から許可してください。",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("キャンセル"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage(
      "システムアプリ除外を解除",
    ),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("全選択解除"),
    "cardFollowMain": MessageLookupByLibrary.simpleMessage("メイン選択に追従"),
    "cardHopValue": m20,
    "cardNodeSelect": MessageLookupByLibrary.simpleMessage("ノード選択"),
    "cardSelect": MessageLookupByLibrary.simpleMessage("選択"),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("すべて"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("中国直通"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("暗号資産"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage("開発者"),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("ゲームセンター"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("コミュニティ"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("動画配信"),
    "chainAddRelay": MessageLookupByLibrary.simpleMessage("中継サーバーを追加"),
    "chainAddRelayDesc": MessageLookupByLibrary.simpleMessage(
      "既存チェーンの末端、着地出口の手前に中継を挿入します",
    ),
    "chainAvgLatency": MessageLookupByLibrary.simpleMessage("平均遅延"),
    "chainCreateSupportPackage": MessageLookupByLibrary.simpleMessage(
      "サポートパッケージを作成",
    ),
    "chainCreatingPackage": MessageLookupByLibrary.simpleMessage("作成中…"),
    "chainDecisionSupport": MessageLookupByLibrary.simpleMessage("意思決定サポート"),
    "chainDelete": MessageLookupByLibrary.simpleMessage("削除"),
    "chainDeleteHop": MessageLookupByLibrary.simpleMessage("このホップを削除"),
    "chainDeviceSide": MessageLookupByLibrary.simpleMessage("端末側"),
    "chainDiagnosticPackage": MessageLookupByLibrary.simpleMessage("診断パッケージ"),
    "chainDiagnosticTitle": MessageLookupByLibrary.simpleMessage("チェーン診断"),
    "chainDiagnostics": MessageLookupByLibrary.simpleMessage("診断情報"),
    "chainDiagnosticsFailed": MessageLookupByLibrary.simpleMessage(
      "前回の検出は失敗しました。実際に何を測ったかを確認できます。",
    ),
    "chainDiagnosticsOk": MessageLookupByLibrary.simpleMessage(
      "検出済み。使用したトポロジを確認できます。",
    ),
    "chainDialerValue": m21,
    "chainDisabled": MessageLookupByLibrary.simpleMessage("無効"),
    "chainEdit": MessageLookupByLibrary.simpleMessage("編集"),
    "chainEditLanding": MessageLookupByLibrary.simpleMessage("着地プロキシを編集"),
    "chainEnabled": MessageLookupByLibrary.simpleMessage("チェーンプロキシを有効にしました"),
    "chainEnterServer": MessageLookupByLibrary.simpleMessage(
      "先にサーバーアドレスを入力してください",
    ),
    "chainEnterServerHint": MessageLookupByLibrary.simpleMessage("サーバーアドレスを入力"),
    "chainEventsLabel": MessageLookupByLibrary.simpleMessage("イベント"),
    "chainExportReport": MessageLookupByLibrary.simpleMessage("レポートを書き出す"),
    "chainExporting": MessageLookupByLibrary.simpleMessage("書き出し中…"),
    "chainFailed": MessageLookupByLibrary.simpleMessage("失敗"),
    "chainFailuresLabel": MessageLookupByLibrary.simpleMessage("失敗"),
    "chainFollowMain": MessageLookupByLibrary.simpleMessage("メイン選択に追従"),
    "chainGeneratedOn": MessageLookupByLibrary.simpleMessage("生成日時"),
    "chainHealthLabel": MessageLookupByLibrary.simpleMessage("状態"),
    "chainHealthScore": MessageLookupByLibrary.simpleMessage("ヘルススコア"),
    "chainHelpHop": MessageLookupByLibrary.simpleMessage(
      "• ダイヤラー（Hop）：端末が最初に接続する中継ノードで、経路の第一区間を担います。",
    ),
    "chainHelpMultiHop": MessageLookupByLibrary.simpleMessage(
      "• マルチホップ：ダイヤラーと着地ノードで段階的に経路を分け、トポロジーを分離します。",
    ),
    "chainHelpTitle": MessageLookupByLibrary.simpleMessage("ダイヤラーと着地ノードとは？"),
    "chainHopExitNode": MessageLookupByLibrary.simpleMessage("第3ホップ（出口ノード）"),
    "chainHopIncomplete": MessageLookupByLibrary.simpleMessage(
      "スリーホップチェーンが不完全です：中継ノードと出口ノードを選択してください",
    ),
    "chainHopMode": MessageLookupByLibrary.simpleMessage("チェーンホップ数"),
    "chainHopModeDesc": MessageLookupByLibrary.simpleMessage(
      "2 ホップは入口ノードから出口ノードへ接続します。3 ホップでは途中に中継ノードを追加します。",
    ),
    "chainHopNotSelected": MessageLookupByLibrary.simpleMessage("未選択"),
    "chainHopRelayNode": MessageLookupByLibrary.simpleMessage("第2ホップ（中継ノード）"),
    "chainHopUnavailable": MessageLookupByLibrary.simpleMessage(
      "利用可能なノード一覧を読み取れなかったため、ノードの可用性を検証できませんでした",
    ),
    "chainInheritDefault": MessageLookupByLibrary.simpleMessage(
      "空欄なら全体の既定ダイヤラーを継承",
    ),
    "chainIntelAnalytics": MessageLookupByLibrary.simpleMessage("インテリジェンス分析"),
    "chainIpOrDomain": MessageLookupByLibrary.simpleMessage("IP またはドメイン"),
    "chainLandingProxyNone": MessageLookupByLibrary.simpleMessage("デフォルト (なし)"),
    "chainMainTargets": MessageLookupByLibrary.simpleMessage("主要サービスの接続性"),
    "chainNeedLanding": MessageLookupByLibrary.simpleMessage(
      "先に着地プロキシを1つ以上追加して有効にしてください",
    ),
    "chainNoMatch": MessageLookupByLibrary.simpleMessage("条件に合うノードがありません"),
    "chainNoResidential": MessageLookupByLibrary.simpleMessage("着地住宅ノードが未設定"),
    "chainNodeDeviceApp": MessageLookupByLibrary.simpleMessage("デバイスアプリ"),
    "chainNodeGroupNodes": MessageLookupByLibrary.simpleMessage("グループ内ノード"),
    "chainNodeLocal": MessageLookupByLibrary.simpleMessage("ローカル"),
    "chainNodePreProxy": MessageLookupByLibrary.simpleMessage("プリプロキシ"),
    "chainNodeReliability": MessageLookupByLibrary.simpleMessage("ノード信頼性"),
    "chainNodeSubscription": MessageLookupByLibrary.simpleMessage("購読ノード"),
    "chainNoneDirect": MessageLookupByLibrary.simpleMessage("なし（購読ノードに直接接続）"),
    "chainNotProbed": MessageLookupByLibrary.simpleMessage(
      "未確認：色は設定を表すだけで、健全性ではありません",
    ),
    "chainOpenFolder": MessageLookupByLibrary.simpleMessage("フォルダーを開く"),
    "chainOptional": MessageLookupByLibrary.simpleMessage("任意"),
    "chainPackageReady": MessageLookupByLibrary.simpleMessage("パッケージ準備完了"),
    "chainPartialProbe": MessageLookupByLibrary.simpleMessage(
      "一部のホップに結果がありません。未確認のノードは中立色のままです",
    ),
    "chainPreProxyNone": MessageLookupByLibrary.simpleMessage("直接 (なし)"),
    "chainProbeNow": MessageLookupByLibrary.simpleMessage("チェーンを検査"),
    "chainProbePassed": MessageLookupByLibrary.simpleMessage(
      "各ホップの確認は通過。実際の到達性は実アクセスでご確認ください",
    ),
    "chainProbeResult": MessageLookupByLibrary.simpleMessage("測定結果"),
    "chainProbing": MessageLookupByLibrary.simpleMessage("チェーンを確認中…"),
    "chainProtocolWarning": MessageLookupByLibrary.simpleMessage(
      "プロトコル制限：reality / shadowtls / hy2 / tuic は中継で通らないことがあり、遅延も測れません。中継出口には ss / vmess / socks5 を推奨します。",
    ),
    "chainProxy": MessageLookupByLibrary.simpleMessage("チェーンプロキシ"),
    "chainProxyDesc": MessageLookupByLibrary.simpleMessage(
      "入口ノードと固定の住宅 IP を持つ出口プロキシを設定します",
    ),
    "chainReady": MessageLookupByLibrary.simpleMessage("準備完了"),
    "chainRelayIndex": m22,
    "chainResetFilter": MessageLookupByLibrary.simpleMessage("フィルタをリセット"),
    "chainResidentialExample": MessageLookupByLibrary.simpleMessage(
      "例：米国住宅 IP 01",
    ),
    "chainResidentialIp": m23,
    "chainSearchNode": MessageLookupByLibrary.simpleMessage("ノードを検索"),
    "chainShareLabel": MessageLookupByLibrary.simpleMessage("共有"),
    "chainSpeedTest": MessageLookupByLibrary.simpleMessage("速度テスト"),
    "chainSupportTitle": MessageLookupByLibrary.simpleMessage("チェーンサポート"),
    "chainTargetNet": MessageLookupByLibrary.simpleMessage("対象ネットワーク"),
    "chainTimeout": MessageLookupByLibrary.simpleMessage("タイムアウト"),
    "chainTopFailureReason": MessageLookupByLibrary.simpleMessage("主な失敗原因"),
    "chainTopology": MessageLookupByLibrary.simpleMessage("動的トポロジー"),
    "chainTopologyPreview": MessageLookupByLibrary.simpleMessage(
      "チェーンルーティングトポロジのプレビュー",
    ),
    "changesAdded": MessageLookupByLibrary.simpleMessage("追加"),
    "changesAfterCount": MessageLookupByLibrary.simpleMessage("更新後の比較対象ノード"),
    "changesBeforeCount": MessageLookupByLibrary.simpleMessage("更新前の比較対象ノード"),
    "changesCategoryAlpn": MessageLookupByLibrary.simpleMessage(
      "ALPN 設定が変更されました",
    ),
    "changesCategoryAuthentication": MessageLookupByLibrary.simpleMessage(
      "認証設定が変更されました",
    ),
    "changesCategoryDialer": MessageLookupByLibrary.simpleMessage(
      "ダイヤラーまたはプロキシ参照が変更されました",
    ),
    "changesCategoryGrpc": MessageLookupByLibrary.simpleMessage(
      "gRPC 設定が変更されました",
    ),
    "changesCategoryOther": MessageLookupByLibrary.simpleMessage(
      "ノードの設定が変更されました",
    ),
    "changesCategoryPort": MessageLookupByLibrary.simpleMessage("ポートが変更されました"),
    "changesCategoryProtocol": MessageLookupByLibrary.simpleMessage(
      "プロトコルが変更されました",
    ),
    "changesCategoryReality": MessageLookupByLibrary.simpleMessage(
      "Reality 設定が変更されました",
    ),
    "changesCategoryServer": MessageLookupByLibrary.simpleMessage(
      "サーバーアドレスが変更されました",
    ),
    "changesCategorySni": MessageLookupByLibrary.simpleMessage(
      "SNI 設定が変更されました",
    ),
    "changesCategoryTls": MessageLookupByLibrary.simpleMessage(
      "TLS 設定が変更されました",
    ),
    "changesCategoryTransport": MessageLookupByLibrary.simpleMessage(
      "トランスポート設定が変更されました",
    ),
    "changesCategoryUdp": MessageLookupByLibrary.simpleMessage(
      "UDP 設定が変更されました",
    ),
    "changesCategoryWebSocket": MessageLookupByLibrary.simpleMessage(
      "WebSocket 設定が変更されました",
    ),
    "changesEncrypted": MessageLookupByLibrary.simpleMessage(
      "暗号化された設定：比較できません",
    ),
    "changesFilterScope": m24,
    "changesFirstImport": MessageLookupByLibrary.simpleMessage(
      "初回更新：以前の比較基準がありません",
    ),
    "changesFound": MessageLookupByLibrary.simpleMessage("ノードに変更があります"),
    "changesGroupOrder": MessageLookupByLibrary.simpleMessage(
      "ポリシーグループの順序が変更されました",
    ),
    "changesGroups": MessageLookupByLibrary.simpleMessage("ポリシーグループの変更"),
    "changesImpact": MessageLookupByLibrary.simpleMessage("考えられる影響"),
    "changesImpactScope": MessageLookupByLibrary.simpleMessage(
      "静的な情報によるヒントです。保存した選択は稼働ノードや障害を示しません。選択やルールは変更していません。",
    ),
    "changesInvalidBaseline": MessageLookupByLibrary.simpleMessage(
      "以前の設定を正確に比較できません",
    ),
    "changesManualKept": MessageLookupByLibrary.simpleMessage("手動ノードを保持"),
    "changesManualMatchUnknown": MessageLookupByLibrary.simpleMessage(
      "保存された手動ノードと一致するノードがあるため、ノード数と変更を確認できません。",
    ),
    "changesMissingBaseline": MessageLookupByLibrary.simpleMessage(
      "以前の設定がないため変更は不明です",
    ),
    "changesModified": MessageLookupByLibrary.simpleMessage("設定変更"),
    "changesNoMatches": MessageLookupByLibrary.simpleMessage("一致する変更の詳細はありません"),
    "changesNoRetainedMatches": MessageLookupByLibrary.simpleMessage(
      "保存された詳細に一致する項目がありません。上限を超えた変更は一覧に含まれない場合があります。",
    ),
    "changesNone": MessageLookupByLibrary.simpleMessage("ノードの変更はありません"),
    "changesOrderOnly": MessageLookupByLibrary.simpleMessage(
      "ノードまたはポリシーグループの順序のみ変更",
    ),
    "changesPartial": MessageLookupByLibrary.simpleMessage(
      "部分比較：確実に比較できる内容のみ対象です",
    ),
    "changesPreviousName": m25,
    "changesPrivateNode": MessageLookupByLibrary.simpleMessage("非公開ノード"),
    "changesProviderDefinitions": MessageLookupByLibrary.simpleMessage(
      "Provider の定義が変わりました。内部ノードの追加取得や比較は行っていません。",
    ),
    "changesReferences": MessageLookupByLibrary.simpleMessage("静的な参照の確認を推奨します"),
    "changesRemoved": MessageLookupByLibrary.simpleMessage("削除"),
    "changesRenamed": MessageLookupByLibrary.simpleMessage("名前変更"),
    "changesResourceLimit": MessageLookupByLibrary.simpleMessage(
      "比較の上限に達したため変更は不明です",
    ),
    "changesSavedModified": MessageLookupByLibrary.simpleMessage(
      "保存した選択が変更ノードを参照しています",
    ),
    "changesSavedRemoved": MessageLookupByLibrary.simpleMessage(
      "保存した選択が削除ノードを参照する可能性",
    ),
    "changesScope": MessageLookupByLibrary.simpleMessage(
      "サブスクリプション内の識別可能な直接定義ノードのみ比較します。Provider 内部、スクリプト、上書き、実行中の設定は対象外です。",
    ),
    "changesSelectionImpactUnknown": MessageLookupByLibrary.simpleMessage(
      "保存済みの選択への影響を確認できません。",
    ),
    "changesSourceChanged": MessageLookupByLibrary.simpleMessage(
      "取得元が変更され、この比較は最新ではありません",
    ),
    "changesSyncFound": m26,
    "changesSyncNone": MessageLookupByLibrary.simpleMessage(
      "同期完了：ノードの変更はありません",
    ),
    "changesTitle": MessageLookupByLibrary.simpleMessage("サブスクリプションの変更"),
    "changesTotals": m27,
    "changesTruncated": m28,
    "changesUnavailable": MessageLookupByLibrary.simpleMessage(
      "更新は完了しましたが、変更を比較できません",
    ),
    "changesView": MessageLookupByLibrary.simpleMessage("変更を確認"),
    "checkError": MessageLookupByLibrary.simpleMessage("確認失敗"),
    "checkFailed": MessageLookupByLibrary.simpleMessage("タイムアウト"),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage(
      "最初にプロファイルを追加してください",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("更新の確認"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage("最新バージョンを使用中です"),
    "checkUpdatePrerelease": MessageLookupByLibrary.simpleMessage("プレビュー版"),
    "checkUpdateStable": MessageLookupByLibrary.simpleMessage("安定版"),
    "checking": MessageLookupByLibrary.simpleMessage("確認中..."),
    "cipher": MessageLookupByLibrary.simpleMessage("暗号化方式"),
    "cipherLabel": MessageLookupByLibrary.simpleMessage("暗号方式"),
    "circle": MessageLookupByLibrary.simpleMessage("サークル"),
    "clear": MessageLookupByLibrary.simpleMessage("消去"),
    "clearCacheDesc": MessageLookupByLibrary.simpleMessage(
      "FakeIPとDNSキャッシュをクリアしますか？",
    ),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("キャッシュ削除"),
    "clearData": MessageLookupByLibrary.simpleMessage("データ消去"),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "アプリのすべての設定がリセットされます。バックアップを確認してください。続行しますか？",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage("危険な操作"),
    "clearInvalidProxies": MessageLookupByLibrary.simpleMessage("利用不可ノードをクリア"),
    "clearedInvalidCount": m29,
    "clipboard": MessageLookupByLibrary.simpleMessage("クリップボード"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage("クリップボードからURLを自動取得"),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("クリップボードへ書き出し"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("クリップボードから取り込み"),
    "close": MessageLookupByLibrary.simpleMessage("閉じる"),
    "closeAll": MessageLookupByLibrary.simpleMessage("すべて閉じる"),
    "color": MessageLookupByLibrary.simpleMessage("カラー"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("カラーパレット"),
    "colorSourceSystemUnavailable": MessageLookupByLibrary.simpleMessage(
      "モネの配色には Android 12 以降が必要です。この端末ではシステムのアクセントカラーを使います",
    ),
    "columns": MessageLookupByLibrary.simpleMessage("列数"),
    "compatible": MessageLookupByLibrary.simpleMessage("互換モード"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "一部の独自機能を無効化しClash完全互換で動作",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage("並行テスト制限"),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage(
      "レイテンシテストの最大並行数",
    ),
    "configAggregateStage": MessageLookupByLibrary.simpleMessage("統合"),
    "configAppliedAt": MessageLookupByLibrary.simpleMessage("コアの最終受理"),
    "configCandidate": MessageLookupByLibrary.simpleMessage("適用前のプレビュー"),
    "configConstraints": MessageLookupByLibrary.simpleMessage("クライアント制約"),
    "configHistoryChooseSection": MessageLookupByLibrary.simpleMessage(
      "変更されたセクションを 1 つ以上選択してください。",
    ),
    "configHistoryClear": MessageLookupByLibrary.simpleMessage("履歴を消去"),
    "configHistoryClearConfirm": MessageLookupByLibrary.simpleMessage(
      "このサブスクリプションのすべての復元ポイントを削除しますか？",
    ),
    "configHistoryCompareVersions": MessageLookupByLibrary.simpleMessage(
      "バージョンを比較",
    ),
    "configHistoryConflictWarning": MessageLookupByLibrary.simpleMessage(
      "先行ルールや存在しないポリシーグループが動作に影響する場合があります。複雑なルール照合はシミュレートしません。",
    ),
    "configHistoryCreate": MessageLookupByLibrary.simpleMessage("復元ポイントを作成"),
    "configHistoryCreated": MessageLookupByLibrary.simpleMessage(
      "復元ポイントを作成しました。",
    ),
    "configHistoryCurrentVersion": MessageLookupByLibrary.simpleMessage(
      "現在のバージョン",
    ),
    "configHistoryDelete": MessageLookupByLibrary.simpleMessage("復元ポイントを削除"),
    "configHistoryDeleteConfirm": MessageLookupByLibrary.simpleMessage(
      "この復元ポイントを削除しますか？",
    ),
    "configHistoryDescription": MessageLookupByLibrary.simpleMessage(
      "履歴はこのサブスクリプションごとに分離され、ローカルルールと DNS の上書きだけを保存します。サブスクリプション内容、Provider、スクリプトは保存しません。",
    ),
    "configHistoryDnsRequiresActive": MessageLookupByLibrary.simpleMessage(
      "DNS はこのサブスクリプションが有効な場合のみ復元できます。",
    ),
    "configHistoryEmpty": MessageLookupByLibrary.simpleMessage("復元ポイントはありません"),
    "configHistoryIdentityChanged": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションが変更されました。履歴を再読み込みしてから復元してください。",
    ),
    "configHistoryLoadFailed": MessageLookupByLibrary.simpleMessage(
      "設定履歴を読み込めませんでした。",
    ),
    "configHistoryNoDifference": MessageLookupByLibrary.simpleMessage(
      "このセクションに変更はありません。",
    ),
    "configHistoryOperationBeforeChange": MessageLookupByLibrary.simpleMessage(
      "設定変更前",
    ),
    "configHistoryOperationManual": MessageLookupByLibrary.simpleMessage(
      "手動の復元ポイント",
    ),
    "configHistoryOperationRestore": MessageLookupByLibrary.simpleMessage(
      "復元後",
    ),
    "configHistoryPreviewImpact": MessageLookupByLibrary.simpleMessage(
      "選択したユーザー管理セクションのみ変更します。サブスクリプション、Provider、スクリプト、Core の実行状態は置き換えません。",
    ),
    "configHistoryPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "復元内容を確認",
    ),
    "configHistoryRestoreSelected": MessageLookupByLibrary.simpleMessage(
      "選択したセクションを復元",
    ),
    "configHistoryRestoreSuccess": MessageLookupByLibrary.simpleMessage(
      "選択したセクションを復元しました。",
    ),
    "configHistorySavedVersion": MessageLookupByLibrary.simpleMessage(
      "保存済みバージョン",
    ),
    "configHistoryScriptRulesBlocked": MessageLookupByLibrary.simpleMessage(
      "現在の上書きスクリプトがルールを管理しています。ローカル履歴から置き換えられません。",
    ),
    "configHistorySectionDns": MessageLookupByLibrary.simpleMessage(
      "ローカル DNS 上書き",
    ),
    "configHistorySectionRules": MessageLookupByLibrary.simpleMessage(
      "ローカルルール",
    ),
    "configHistorySelectTwoVersions": MessageLookupByLibrary.simpleMessage(
      "比較する2つのバージョンを選択してください。",
    ),
    "configHistorySource": MessageLookupByLibrary.simpleMessage("ソース"),
    "configHistorySourceAutomatic": MessageLookupByLibrary.simpleMessage(
      "変更前に自動保存",
    ),
    "configHistorySourceManual": MessageLookupByLibrary.simpleMessage(
      "ユーザーが作成",
    ),
    "configHistorySourceRestore": MessageLookupByLibrary.simpleMessage("設定の復元"),
    "configHistoryTitle": MessageLookupByLibrary.simpleMessage("設定履歴"),
    "configPrivateDns": MessageLookupByLibrary.simpleMessage("プライベート DNS 保護"),
    "configTrail": MessageLookupByLibrary.simpleMessage("構成の出所"),
    "configTrailHint": MessageLookupByLibrary.simpleMessage(
      "後の変更が優先。プレビューではプロバイダー展開やスクリプト実行を行いません。",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("確定"),
    "confirmClearInvalid": MessageLookupByLibrary.simpleMessage(
      "チェックで利用不可と判定された住宅IPをすべてクリアしますか？",
    ),
    "confirmDelete": MessageLookupByLibrary.simpleMessage("削除の確認"),
    "confirmDeleteNodeMsg": m30,
    "confirmImport": MessageLookupByLibrary.simpleMessage("インポートを確認"),
    "confirmPassword": MessageLookupByLibrary.simpleMessage("パスワードの確認"),
    "connection": MessageLookupByLibrary.simpleMessage("アクティブ接続"),
    "connectionAdvanced": MessageLookupByLibrary.simpleMessage("接続の詳細情報"),
    "connectionAwaitingCheck": MessageLookupByLibrary.simpleMessage(
      "ネットワークは未確認です",
    ),
    "connectionBrowser": MessageLookupByLibrary.simpleMessage("ブラウザー環境"),
    "connectionBrowserRequired": MessageLookupByLibrary.simpleMessage(
      "ブラウザーが必要・未検査",
    ),
    "connectionCheckScope": MessageLookupByLibrary.simpleMessage(
      "遅延とネットワーク検査は検査した経路のみを示します。IP の結果はノード変更前のものの場合があります。",
    ),
    "connectionConnected": MessageLookupByLibrary.simpleMessage("接続済み"),
    "connectionCurrentNode": MessageLookupByLibrary.simpleMessage("現在のノード"),
    "connectionDetails": MessageLookupByLibrary.simpleMessage("接続の詳細"),
    "connectionDetectedAt": MessageLookupByLibrary.simpleMessage("検査日時"),
    "connectionDeviceZone": MessageLookupByLibrary.simpleMessage("端末のタイムゾーン"),
    "connectionDirectScope": MessageLookupByLibrary.simpleMessage(
      "この検査は端末のネットワークに直接接続しました。プロキシの出口ではありません。",
    ),
    "connectionDisabled": MessageLookupByLibrary.simpleMessage("無効"),
    "connectionDisconnected": MessageLookupByLibrary.simpleMessage("未接続"),
    "connectionDns": MessageLookupByLibrary.simpleMessage("DNS 名前解決"),
    "connectionDnsConfig": MessageLookupByLibrary.simpleMessage("DNS 上書きの概要"),
    "connectionDnsLookup": MessageLookupByLibrary.simpleMessage("DNS を照会"),
    "connectionDnsScope": MessageLookupByLibrary.simpleMessage(
      "このドメイン、レコード種別、リゾルバーのみを検査しました。DNS 漏えい検査ではありません。",
    ),
    "connectionDomesticScope": MessageLookupByLibrary.simpleMessage(
      "現在のネットワークルールを使用した国内向け検査結果です。",
    ),
    "connectionDownload": MessageLookupByLibrary.simpleMessage("ダウンロード速度"),
    "connectionDuration": MessageLookupByLibrary.simpleMessage("接続時間"),
    "connectionEnabled": MessageLookupByLibrary.simpleMessage("有効"),
    "connectionEnvironment": MessageLookupByLibrary.simpleMessage("ネットワーク環境"),
    "connectionExit": MessageLookupByLibrary.simpleMessage("ネットワーク出口"),
    "connectionExitScope": MessageLookupByLibrary.simpleMessage(
      "この IP は検査リクエストの出口です。ルールモードでは他の通信が別の経路を使う場合があります。",
    ),
    "connectionExitZone": MessageLookupByLibrary.simpleMessage("出口の推定タイムゾーン"),
    "connectionHealth": MessageLookupByLibrary.simpleMessage("接続の健全性"),
    "connectionKnownTopology": MessageLookupByLibrary.simpleMessage(
      "設定済みの構成・経路の検証ではありません",
    ),
    "connectionLastIp": MessageLookupByLibrary.simpleMessage("前回のネットワーク検査 IP"),
    "connectionLimited": MessageLookupByLibrary.simpleMessage("接続が制限されています"),
    "connectionNoSelection": MessageLookupByLibrary.simpleMessage("ノードが未選択です"),
    "connectionNoSnapshot": MessageLookupByLibrary.simpleMessage(
      "実行状態の情報がありません",
    ),
    "connectionObserved": MessageLookupByLibrary.simpleMessage("検査結果"),
    "connectionOffsetEstimate": MessageLookupByLibrary.simpleMessage(
      "検査時の時差から推定",
    ),
    "connectionOpenDetails": MessageLookupByLibrary.simpleMessage("詳細でエラーを確認"),
    "connectionOperationFailed": MessageLookupByLibrary.simpleMessage(
      "操作に失敗しました",
    ),
    "connectionPathVerified": MessageLookupByLibrary.simpleMessage(
      "検査した経路に接続できます",
    ),
    "connectionProfileDns": MessageLookupByLibrary.simpleMessage(
      "プロファイルとスクリプトに従います。実行中の DNS は未確認です。",
    ),
    "connectionProxyPath": MessageLookupByLibrary.simpleMessage("プロキシ経路"),
    "connectionRefresh": MessageLookupByLibrary.simpleMessage("再検査"),
    "connectionRegion": MessageLookupByLibrary.simpleMessage("出口の所在地"),
    "connectionResolvedNode": MessageLookupByLibrary.simpleMessage("解決されたノード"),
    "connectionSameZone": MessageLookupByLibrary.simpleMessage("現在の時差は同じです"),
    "connectionSource": MessageLookupByLibrary.simpleMessage("情報源"),
    "connectionStale": MessageLookupByLibrary.simpleMessage("前回の検査・期限切れ"),
    "connectionStatus": MessageLookupByLibrary.simpleMessage("接続状態"),
    "connectionTakeover": MessageLookupByLibrary.simpleMessage("システム通信の取り込み"),
    "connectionUntested": MessageLookupByLibrary.simpleMessage("未検査"),
    "connectionUpload": MessageLookupByLibrary.simpleMessage("アップロード速度"),
    "connectionZoneDifference": MessageLookupByLibrary.simpleMessage("時差"),
    "connectionZoneNote": MessageLookupByLibrary.simpleMessage(
      "IP の位置情報による推定です。時差があっても情報漏えいを意味しません。",
    ),
    "connectionZoneUnknown": MessageLookupByLibrary.simpleMessage("判定できません"),
    "connections": MessageLookupByLibrary.simpleMessage("接続"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage("現在の通信接続データを表示"),
    "connectionsSort": MessageLookupByLibrary.simpleMessage("接続並び替え"),
    "connectivity": MessageLookupByLibrary.simpleMessage("接続性："),
    "contactMe": MessageLookupByLibrary.simpleMessage("お問い合わせ"),
    "content": MessageLookupByLibrary.simpleMessage("内容"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("コンテンツテーマ"),
    "continent": MessageLookupByLibrary.simpleMessage("大陸"),
    "controlNextStart": MessageLookupByLibrary.simpleMessage(
      "サービス停止中 · 次回の起動時に適用",
    ),
    "controlSecret": MessageLookupByLibrary.simpleMessage("制御パスワード"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "RESTful APIアクセスパスワード",
    ),
    "controllerPortFallback": MessageLookupByLibrary.simpleMessage(
      "コントローラポートのフォールバック",
    ),
    "controllerPortFallbackDesc": MessageLookupByLibrary.simpleMessage(
      "起動時に 9090 が使用中の場合は空いているポートを使用します。そうしないと通知カードがコアに接続できません。",
    ),
    "copiedPackageName": MessageLookupByLibrary.simpleMessage("パッケージ名をコピーしました"),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage(
      "クリップボードにコピーしました",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("コピー"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("環境変数をコピー"),
    "copyLink": MessageLookupByLibrary.simpleMessage("リンクをコピー"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("コピー成功"),
    "core": MessageLookupByLibrary.simpleMessage("カーネル"),
    "coreAutoRestart": MessageLookupByLibrary.simpleMessage(
      "コアが予期せず終了しました。自動で再起動します",
    ),
    "coreAutoRestartFailed": MessageLookupByLibrary.simpleMessage(
      "コアが繰り返し終了するため、自動再起動を停止しました",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("接続済み"),
    "coreInfo": MessageLookupByLibrary.simpleMessage("カーネル情報"),
    "coreStatus": MessageLookupByLibrary.simpleMessage("コア負荷詳細"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("一時停止中"),
    "country": MessageLookupByLibrary.simpleMessage("地域"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("国 / 地域"),
    "crashTest": MessageLookupByLibrary.simpleMessage("クラッシュテスト"),
    "create": MessageLookupByLibrary.simpleMessage("作成"),
    "createEmptyGroup": MessageLookupByLibrary.simpleMessage("空のグループを作成"),
    "createEmptyGroupDesc": MessageLookupByLibrary.simpleMessage(
      "新しい空白構成を作成し、全プロトコルの自前ノードの手動入力と管理に対応します",
    ),
    "createEmptyGroupHint": MessageLookupByLibrary.simpleMessage(
      "空白グループを作成した後、各プロトコルのノードを手動で追加するか、共有リンクをワンクリックで一括インポートできます。",
    ),
    "createGroupFailed": m31,
    "createGroupSuccess": m32,
    "creationTime": MessageLookupByLibrary.simpleMessage("作成日時"),
    "custom": MessageLookupByLibrary.simpleMessage("カスタム"),
    "customConfigHintText": MessageLookupByLibrary.simpleMessage(
      "ここに完全なノード YAML または JSON 構成断片を入力または貼り付け：",
    ),
    "customConfigLabel": MessageLookupByLibrary.simpleMessage(
      "カスタム構成 (YAML / JSON)",
    ),
    "customConfigNode": MessageLookupByLibrary.simpleMessage("カスタム構成ノード"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage("カスタムタイトル"),
    "customLandingProxyName": MessageLookupByLibrary.simpleMessage(
      "カスタムランディングノード名",
    ),
    "customNodesDefaultName": MessageLookupByLibrary.simpleMessage("自前ノード"),
    "customPreProxyName": MessageLookupByLibrary.simpleMessage(
      "カスタムプリプロキシノード名",
    ),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage("カスタムルール"),
    "customUrl": MessageLookupByLibrary.simpleMessage("カスタムURL"),
    "cut": MessageLookupByLibrary.simpleMessage("切り取り"),
    "dark": MessageLookupByLibrary.simpleMessage("ダーク"),
    "darkIcon": MessageLookupByLibrary.simpleMessage("ダークアイコン"),
    "darkIconDesc": MessageLookupByLibrary.simpleMessage("アプリアイコンをダーク系に切り替え"),
    "dashboard": MessageLookupByLibrary.simpleMessage("ホーム"),
    "davOldKeyNotRemoved": MessageLookupByLibrary.simpleMessage(
      "設定を保存しましたが、以前の WebDAV パスワードをキーチェーンから削除できませんでした。",
    ),
    "davProtectPassword": MessageLookupByLibrary.simpleMessage(
      "この端末のキーチェーンにパスワードを保存",
    ),
    "davVaultAddress": MessageLookupByLibrary.simpleMessage(
      "認証情報、クエリ、フラグメントを含まないアドレスを使用してください。",
    ),
    "davVaultUnavailable": MessageLookupByLibrary.simpleMessage(
      "キーチェーンを確認できません。ロック解除後に再試行してください。",
    ),
    "days": m33,
    "dedicatedGroup": MessageLookupByLibrary.simpleMessage("専用チェーンプロキシグループを作成"),
    "dedicatedGroupDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシページに「🔗 チェーンプロキシ」の独立したポリシーグループカードを生成します",
    ),
    "defaultDialerProxy": MessageLookupByLibrary.simpleMessage("既定の入口ノード"),
    "defaultDialerProxyDesc": MessageLookupByLibrary.simpleMessage(
      "出口プロキシが既定で使用する入口ノードまたはポリシーグループです。ノード選択グループを推奨します。",
    ),
    "defaultGateway": MessageLookupByLibrary.simpleMessage("デフォルトゲートウェイ"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("デフォルトDNSサーバー"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "DNSサーバー自体の解決に使用",
    ),
    "defaultSort": MessageLookupByLibrary.simpleMessage("デフォルト順"),
    "defaultText": MessageLookupByLibrary.simpleMessage("デフォルト"),
    "delay": MessageLookupByLibrary.simpleMessage("レイテンシ"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("テストアニメーション"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "テスト中の表示アニメーションを変更",
    ),
    "delaySort": MessageLookupByLibrary.simpleMessage("レイテンシ順"),
    "delete": MessageLookupByLibrary.simpleMessage("削除"),
    "deleteMultipTip": m34,
    "deleteNode": MessageLookupByLibrary.simpleMessage("ノードを削除"),
    "deleteTip": m35,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage("転送削除"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Fluxoraは柔軟で強力なMihomo(Clash.Meta)カーネルを搭載した、快適性を追求したプロキシクライアントです。私たちのビジョン：Clear routes, calm control",
    ),
    "descending": MessageLookupByLibrary.simpleMessage("降順"),
    "destination": MessageLookupByLibrary.simpleMessage("宛先アドレス"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage("宛先GeoIP"),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("宛先IP ASN"),
    "details": MessageLookupByLibrary.simpleMessage("詳細"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "サードパーティAPIを使用しているため、参考値です",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("開発者モード"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "開発者モードが有効になりました。",
    ),
    "diagnosticAdvice": MessageLookupByLibrary.simpleMessage("スマート診断の提案"),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage("IP4P変換有効化"),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "ダイヤラーのIP4Pアドレス変換を有効化",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("ダイレクト"),
    "directConnection": MessageLookupByLibrary.simpleMessage(
      "DIRECT（入口ノードを経由しない）",
    ),
    "directNameserver": MessageLookupByLibrary.simpleMessage("直連用DNS"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "ダイレクト接続のドメイン解決に使用",
    ),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "直連DNSもポリシーに従う",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("QUIC無効化"),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "特定の通信問題を解決するためQUICを無効化",
    ),
    "disclaimer": MessageLookupByLibrary.simpleMessage("免責事項"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "本アプリはオープンソースの無料ソフトウェアであり、個人的な学習・研究目的でのみ提供されています。プロキシ事業者の行為は本アプリと一切関係ありません。",
    ),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "新しいバージョンが見つかりました",
    ),
    "discovery": MessageLookupByLibrary.simpleMessage("新バージョン検出"),
    "dnsConfigApplied": MessageLookupByLibrary.simpleMessage(
      "DNS 設定を保存して適用しました",
    ),
    "dnsConfigChanged": MessageLookupByLibrary.simpleMessage(
      "編集中に DNS 設定が変更されました。エディターを開き直してから保存してください。",
    ),
    "dnsConfigDiscard": MessageLookupByLibrary.simpleMessage(
      "未保存の DNS 変更を破棄しますか？",
    ),
    "dnsConfigEditor": MessageLookupByLibrary.simpleMessage("DNS 設定"),
    "dnsConfigInvalidField": m36,
    "dnsConfigRollbackFailed": MessageLookupByLibrary.simpleMessage(
      "以前の DNS 設定を復元できませんでした。設定を確認してから再接続してください。",
    ),
    "dnsConfigSaved": MessageLookupByLibrary.simpleMessage(
      "DNS 設定を保存しました。DNS 上書きとサービスを有効にすると適用されます。",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("DNS関連の設定を更新"),
    "dnsHijack": MessageLookupByLibrary.simpleMessage("DNSハイジャック"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "DNSクエリを内部DNSモジュールに引き込み",
    ),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNSモード"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("許可しますか："),
    "domain": MessageLookupByLibrary.simpleMessage("組織 / ドメイン"),
    "domainCancelled": MessageLookupByLibrary.simpleMessage("キャンセル済み"),
    "domainChainHealthy": MessageLookupByLibrary.simpleMessage(
      "チェーン全体が正常に利用可能です。",
    ),
    "domainChainInterrupted": MessageLookupByLibrary.simpleMessage(
      "全ホップが接続する前にチェーンが中断しました。",
    ),
    "domainChainNodeMissing": MessageLookupByLibrary.simpleMessage(
      "チェーンの中継ノードまたは出口ノードがありません。",
    ),
    "domainChainNotSelected": MessageLookupByLibrary.simpleMessage(
      "チェーンプロキシが選択されていません。以前の設定に戻しました。",
    ),
    "domainCheckEntry": MessageLookupByLibrary.simpleMessage("入口ノードの接続を検査中…"),
    "domainCheckExit": MessageLookupByLibrary.simpleMessage("出口ノードの接続を検査中…"),
    "domainCheckFailedHopsHint": MessageLookupByLibrary.simpleMessage(
      "各ホップの障害のヒントに従って、該当ノードの設定を確認してください。",
    ),
    "domainCheckRelay": MessageLookupByLibrary.simpleMessage("中継ノードの接続を検査中…"),
    "domainChooseRelay": MessageLookupByLibrary.simpleMessage(
      "中継ノードを選択してください。",
    ),
    "domainColoAms": MessageLookupByLibrary.simpleMessage("アムステルダム、オランダ"),
    "domainColoBkk": MessageLookupByLibrary.simpleMessage("バンコク、タイ"),
    "domainColoCdg": MessageLookupByLibrary.simpleMessage("パリ、フランス"),
    "domainColoDfw": MessageLookupByLibrary.simpleMessage("ダラス、米国"),
    "domainColoFra": MessageLookupByLibrary.simpleMessage("フランクフルト、ドイツ"),
    "domainColoHkg": MessageLookupByLibrary.simpleMessage("香港"),
    "domainColoHnd": MessageLookupByLibrary.simpleMessage("東京・羽田、日本"),
    "domainColoIad": MessageLookupByLibrary.simpleMessage("ワシントン、米国"),
    "domainColoIcn": MessageLookupByLibrary.simpleMessage("ソウル・仁川、韓国"),
    "domainColoJfk": MessageLookupByLibrary.simpleMessage("ニューヨーク、米国"),
    "domainColoKix": MessageLookupByLibrary.simpleMessage("大阪、日本"),
    "domainColoKul": MessageLookupByLibrary.simpleMessage("クアラルンプール、マレーシア"),
    "domainColoLax": MessageLookupByLibrary.simpleMessage("ロサンゼルス、米国"),
    "domainColoLhr": MessageLookupByLibrary.simpleMessage("ロンドン、英国"),
    "domainColoMel": MessageLookupByLibrary.simpleMessage("メルボルン、オーストラリア"),
    "domainColoNrt": MessageLookupByLibrary.simpleMessage("東京・成田、日本"),
    "domainColoOrd": MessageLookupByLibrary.simpleMessage("シカゴ、米国"),
    "domainColoSea": MessageLookupByLibrary.simpleMessage("シアトル、米国"),
    "domainColoSfo": MessageLookupByLibrary.simpleMessage("サンフランシスコ、米国"),
    "domainColoSin": MessageLookupByLibrary.simpleMessage("シンガポール"),
    "domainColoSjc": MessageLookupByLibrary.simpleMessage("サンノゼ、米国"),
    "domainColoSyd": MessageLookupByLibrary.simpleMessage("シドニー、オーストラリア"),
    "domainColoTpe": MessageLookupByLibrary.simpleMessage("台北、台湾"),
    "domainConfigRestoreIncomplete": m37,
    "domainConfigRestored": m38,
    "domainConfigSaveFailed": m39,
    "domainConnectionFailed": m40,
    "domainDecisionMonitor": MessageLookupByLibrary.simpleMessage("注意して監視"),
    "domainDecisionMonitorHint": MessageLookupByLibrary.simpleMessage(
      "チェーンで遅延の急増や散発的な障害が発生しています。原因のノードは特定できていません。",
    ),
    "domainDecisionNodeHint": m41,
    "domainDecisionOptimal": MessageLookupByLibrary.simpleMessage("正常に動作中"),
    "domainDecisionOptimalHint": MessageLookupByLibrary.simpleMessage(
      "チェーンプロキシは正常に動作しています。",
    ),
    "domainDecisionPause": MessageLookupByLibrary.simpleMessage(
      "チェーンプロキシを一時停止",
    ),
    "domainDecisionPauseHint": MessageLookupByLibrary.simpleMessage(
      "チェーンが非常に不安定です。基本接続を復旧するため一時停止を検討してください。",
    ),
    "domainDecisionReplaceEntry": MessageLookupByLibrary.simpleMessage(
      "入口ノードを変更",
    ),
    "domainDecisionReplaceExit": MessageLookupByLibrary.simpleMessage(
      "出口ノードを変更",
    ),
    "domainDecisionReplaceRelay": MessageLookupByLibrary.simpleMessage(
      "中継ノードを変更",
    ),
    "domainDirectProbeCaveat": m42,
    "domainDuplicateNode": MessageLookupByLibrary.simpleMessage(
      "同じチェーンで同一ノードを複数回使用することはできません。",
    ),
    "domainDynamicExitUnsupported": MessageLookupByLibrary.simpleMessage(
      "動的プロバイダーノードを一括で出口にすることはできません。具体的なノードを選択してください。",
    ),
    "domainEntryCheckHint": MessageLookupByLibrary.simpleMessage(
      "入口サーバーとローカルネットワークの接続を確認してください。",
    ),
    "domainEntryGroupCoversAll": MessageLookupByLibrary.simpleMessage(
      "入口グループがすべてのノードを含んでいます。独立した入口グループかチェーンプロキシの入口を選択してください。",
    ),
    "domainEntryHealthy": MessageLookupByLibrary.simpleMessage("入口への接続は正常です。"),
    "domainEntryIpHidden": MessageLookupByLibrary.simpleMessage(
      "入口は後続の通信を暗号化トンネルで転送します。ここでは出口の通信を復号・観測していません。",
    ),
    "domainEntryRole": MessageLookupByLibrary.simpleMessage("入口ノード"),
    "domainEntryUnavailable": m43,
    "domainExitCheckHint": MessageLookupByLibrary.simpleMessage(
      "出口ノードと認証情報を確認するか、別の出口を選択してください。",
    ),
    "domainExitFailed": MessageLookupByLibrary.simpleMessage(
      "出口ノードに障害があり、チェーンからインターネットに接続できません。",
    ),
    "domainExitGroupOverlaps": MessageLookupByLibrary.simpleMessage(
      "出口グループが入口ノードと重複しています。独立した出口グループか単一ノードを選択してください。",
    ),
    "domainExitHealthy": MessageLookupByLibrary.simpleMessage("出口への接続は正常です。"),
    "domainExitIpSeeFinal": MessageLookupByLibrary.simpleMessage(
      "ここが最終ホップです。公開 IP は下のチェーン全体の出口観測結果を確認してください。",
    ),
    "domainExitRole": MessageLookupByLibrary.simpleMessage("出口ノード"),
    "domainExplicitHops": MessageLookupByLibrary.simpleMessage(
      "マルチホップチェーンの各ホップに具体的なノードを選択してください。",
    ),
    "domainFinalExit": MessageLookupByLibrary.simpleMessage("チェーン全体の最終出口"),
    "domainFixUpstream": m44,
    "domainGoogleCheckFailed": m45,
    "domainGoogleConnected": MessageLookupByLibrary.simpleMessage(
      "Google に接続できます。",
    ),
    "domainGoogleRedirect": MessageLookupByLibrary.simpleMessage(
      "Google がリダイレクトを返しました。",
    ),
    "domainGoogleRegionalRedirect": MessageLookupByLibrary.simpleMessage(
      "Google が地域リダイレクトを返しました。",
    ),
    "domainGroupStaticFilter": m46,
    "domainHealthChecking": MessageLookupByLibrary.simpleMessage(
      "対象サービスへの接続を検査しています。",
    ),
    "domainHealthHealthy": MessageLookupByLibrary.simpleMessage(
      "すべての検査対象サービスに接続できます。",
    ),
    "domainHealthLimited": MessageLookupByLibrary.simpleMessage(
      "基本接続は利用できますが、一部の検査先がタイムアウトしました。",
    ),
    "domainHealthUnavailable": MessageLookupByLibrary.simpleMessage(
      "接続または認証に失敗しました。",
    ),
    "domainHealthUntested": MessageLookupByLibrary.simpleMessage(
      "利用可否はまだ検査されていません。",
    ),
    "domainHop1Entry": MessageLookupByLibrary.simpleMessage("ホップ 1（入口／中継）"),
    "domainHop2Exit": MessageLookupByLibrary.simpleMessage("ホップ 2（出口）"),
    "domainHop2Relay": MessageLookupByLibrary.simpleMessage("ホップ 2（中継）"),
    "domainHop3Exit": MessageLookupByLibrary.simpleMessage("ホップ 3（出口）"),
    "domainHopBlockedChain": m47,
    "domainHopRequired": m48,
    "domainHopReserved": m49,
    "domainHopUnavailable": m50,
    "domainHopsDuplicate": m51,
    "domainIndependentProbeRequired": MessageLookupByLibrary.simpleMessage(
      "個別取得は未対応です（独立したループバックプローブが必要）",
    ),
    "domainInsightBoth": MessageLookupByLibrary.simpleMessage(
      "重大な遅延の急増と障害の集中を検出しました。",
    ),
    "domainInsightFailures": MessageLookupByLibrary.simpleMessage(
      "障害の急増を検出しました。",
    ),
    "domainInsightInsufficient": MessageLookupByLibrary.simpleMessage(
      "相関分析に必要なデータが不足しています",
    ),
    "domainInsightLatency": MessageLookupByLibrary.simpleMessage(
      "遅延の急激な悪化を検出しました。",
    ),
    "domainInsightNoCorrelation": MessageLookupByLibrary.simpleMessage(
      "障害との強い相関は見つかりませんでした。",
    ),
    "domainInsightNodeCorrelation": m52,
    "domainInternalTunnel": MessageLookupByLibrary.simpleMessage(
      "直接観測できません（トンネル内部の転送）",
    ),
    "domainIpBlockedByChain": MessageLookupByLibrary.simpleMessage(
      "チェーンが中断しているため出口 IP を検査できません。",
    ),
    "domainIpNoData": MessageLookupByLibrary.simpleMessage(
      "公開 IP サービスから有効なデータが返されませんでした。",
    ),
    "domainIpNotProbed": MessageLookupByLibrary.simpleMessage(
      "公開 IP は検査していません。",
    ),
    "domainIpObserved": MessageLookupByLibrary.simpleMessage(
      "チェーン全体のトンネルを通して公開出口 IP を観測しました。",
    ),
    "domainIpUnavailableReason": MessageLookupByLibrary.simpleMessage(
      "チェーンの転送は正常ですが、公開 IP の取得先から有効なデータがありません。",
    ),
    "domainIpUnavailableTransportOk": m53,
    "domainLandingEntryMissing": m54,
    "domainLegacyChainIncomplete": MessageLookupByLibrary.simpleMessage(
      "旧形式の 3 ホップ設定が不完全です。元の設定は保持されています。入口・中継・出口を確認してください。",
    ),
    "domainLegacyChainMigrationFailed": MessageLookupByLibrary.simpleMessage(
      "旧形式のチェーンを変換できませんでした。元の設定は保持されています。",
    ),
    "domainName": MessageLookupByLibrary.simpleMessage("ドメイン"),
    "domainNameCollision": m55,
    "domainNoEntryDirectFallback": MessageLookupByLibrary.simpleMessage(
      "入口ノード一覧が空です。直接接続への自動切り替えは許可されていません。",
    ),
    "domainNoExit": MessageLookupByLibrary.simpleMessage("出口ノードが未設定です。"),
    "domainNoExitRelayWorks": MessageLookupByLibrary.simpleMessage(
      "出口ノードが未設定です。中継までのチェーンは接続できます。",
    ),
    "domainNodeAuthFailed": m56,
    "domainNodeHandshakeFailed": m57,
    "domainNodeMissing": m58,
    "domainNodeTimeout": m59,
    "domainNotTested": MessageLookupByLibrary.simpleMessage("未検査"),
    "domainObserved": MessageLookupByLibrary.simpleMessage("観測済み"),
    "domainProbeCancelled": MessageLookupByLibrary.simpleMessage(
      "検査をキャンセルしました。",
    ),
    "domainProbeCompleted": MessageLookupByLibrary.simpleMessage("検査完了"),
    "domainProbeException": m60,
    "domainProbeTopologyInvalid": m61,
    "domainProfileNoNodes": MessageLookupByLibrary.simpleMessage(
      "プロファイルに利用可能なノードがないため、チェーン設定を適用できません。",
    ),
    "domainProfileNodeMissing": m62,
    "domainProviderMissing": m63,
    "domainProxyCycle": m64,
    "domainRelayCheckHint": MessageLookupByLibrary.simpleMessage(
      "中継ノードと設定を確認するか、別の中継を選択してください。",
    ),
    "domainRelayHealthy": MessageLookupByLibrary.simpleMessage("中継への接続は正常です。"),
    "domainRelayIpHidden": MessageLookupByLibrary.simpleMessage(
      "中継の通信はトンネル内部にあるため、その出口 IP を個別に観測できません。",
    ),
    "domainRelayRole": MessageLookupByLibrary.simpleMessage("中継ノード"),
    "domainRequestNoResponse": MessageLookupByLibrary.simpleMessage(
      "リクエストがタイムアウトしたか、応答がありません。",
    ),
    "domainResidentialAuthFailed": MessageLookupByLibrary.simpleMessage(
      "プロキシが認証を拒否しました。認証情報とプロバイダーのアクセス権を確認してください。",
    ),
    "domainResidentialCertificateError": MessageLookupByLibrary.simpleMessage(
      "TLS ハンドシェイクまたは証明書の検証に失敗しました。",
    ),
    "domainResidentialHosted": MessageLookupByLibrary.simpleMessage(
      "プロキシは利用可能です。IP 情報では出口がデータセンターまたはプロキシと分類されています。",
    ),
    "domainResidentialInvalidInput": MessageLookupByLibrary.simpleMessage(
      "アドレス、ポート、認証情報が無効です。SOCKS5 のユーザー名とパスワードはそれぞれ UTF-8 で 1～255 バイトが必要です。",
    ),
    "domainResidentialInvalidResponse": MessageLookupByLibrary.simpleMessage(
      "出口 IP サービスの応答が無効です。後で再試行してください。",
    ),
    "domainResidentialMismatch": MessageLookupByLibrary.simpleMessage(
      "プロキシは利用可能ですが、出口 IP が期待値と異なります。",
    ),
    "domainResidentialProtocolError": MessageLookupByLibrary.simpleMessage(
      "プロキシのプロトコル応答が無効です。プロトコルとポートを確認してください。",
    ),
    "domainResidentialTargetFailed": MessageLookupByLibrary.simpleMessage(
      "プロキシから検査先に接続できませんでした。",
    ),
    "domainResidentialTimeout": MessageLookupByLibrary.simpleMessage(
      "検査がタイムアウトしました。ネットワークを確認するか、後で再試行してください。",
    ),
    "domainResidentialUnreachable": MessageLookupByLibrary.simpleMessage(
      "接続に失敗したか相手側で切断されたため、検査を完了できませんでした。",
    ),
    "domainResidentialUnsupported": MessageLookupByLibrary.simpleMessage(
      "この検査は SOCKS5 と HTTP Basic に対応しています。他のプロトコルにはコアのノード検査を使用してください。",
    ),
    "domainResidentialUsable": MessageLookupByLibrary.simpleMessage(
      "プロキシは利用可能です。HTTPS で出口 IP を取得しました。",
    ),
    "domainRetryAttempt": m65,
    "domainRetryFailed": m66,
    "domainRetryWait": m67,
    "domainTargetAmazon": MessageLookupByLibrary.simpleMessage("海外ショッピングと決済"),
    "domainTargetCloudflare": MessageLookupByLibrary.simpleMessage(
      "基本ネットワークと CDN の接続",
    ),
    "domainTargetGoogle": MessageLookupByLibrary.simpleMessage(
      "Google 検索と基本サービス",
    ),
    "domainTargetOpenai": MessageLookupByLibrary.simpleMessage(
      "ChatGPT と言語モデルサービス",
    ),
    "domainTargetTiktok": MessageLookupByLibrary.simpleMessage(
      "ショート動画とソーシャルメディア",
    ),
    "domainTargetYoutube": MessageLookupByLibrary.simpleMessage(
      "4K ストリーミングと音声・映像転送",
    ),
    "domainTargetsLimited": m68,
    "domainTargetsReachable": MessageLookupByLibrary.simpleMessage(
      "検査先には接続できます。サービスのアカウントと住宅 IP 属性は別途確認が必要です。",
    ),
    "domainTargetsUnreachable": MessageLookupByLibrary.simpleMessage(
      "すべての検査先に接続できません。入口・出口プロキシを確認し、編集画面でアカウントと出口を検査してください。",
    ),
    "domainThreeHop": MessageLookupByLibrary.simpleMessage("3 ホップモード"),
    "domainTooManyChains": MessageLookupByLibrary.simpleMessage(
      "出口グループから生成されるチェーンが多すぎます。小さなグループか単一ノードを選択してください。",
    ),
    "domainTopologyValid": MessageLookupByLibrary.simpleMessage(
      "チェーンのトポロジーは有効です。",
    ),
    "domainTransportOkHint": MessageLookupByLibrary.simpleMessage(
      "プロキシの転送は正常です。公開 IP を表示するには、IP 取得サービスへの接続を確認してください。",
    ),
    "domainTwoHop": MessageLookupByLibrary.simpleMessage("2 ホップモード"),
    "domainUnavailable": MessageLookupByLibrary.simpleMessage("利用不可"),
    "domainUnconfigured": MessageLookupByLibrary.simpleMessage("未設定"),
    "domainUpstreamFailed": MessageLookupByLibrary.simpleMessage(
      "前段ホップの障害により、エンドツーエンド接続を確立できません。",
    ),
    "domainUpstreamInterrupted": m69,
    "domainWaitUpstream": MessageLookupByLibrary.simpleMessage("前段ホップの検査を待機中…"),
    "domainWarning": MessageLookupByLibrary.simpleMessage("警告"),
    "domainWarpApplyFailed": MessageLookupByLibrary.simpleMessage(
      "WARP の設定を適用できませんでした。再試行してください。",
    ),
    "domainWarpCheckFailed": m70,
    "domainWarpDirectHint": MessageLookupByLibrary.simpleMessage(
      "現在のネットワークから入口プロキシを使わず WARP に直接接続します。",
    ),
    "domainWarpEntryEmpty": MessageLookupByLibrary.simpleMessage(
      "WARP の入口ノード一覧が空です。",
    ),
    "domainWarpEntryInvalid": m71,
    "domainWarpNameConflict": MessageLookupByLibrary.simpleMessage(
      "生成された WARP 名が既存の設定と競合しています。",
    ),
    "domainWarpNeedConfig": MessageLookupByLibrary.simpleMessage(
      "先に WARP 設定を生成してください。",
    ),
    "domainWarpRegistrationHttp": m72,
    "domainWarpRegistrationInvalid": MessageLookupByLibrary.simpleMessage(
      "WARP の登録応答が不完全です。元の設定は保持されています。",
    ),
    "domainWarpRegistrationTimeout": MessageLookupByLibrary.simpleMessage(
      "WARP の登録がタイムアウトしました。ネットワークを確認して再試行してください。",
    ),
    "domainWarpServiceRequired": MessageLookupByLibrary.simpleMessage(
      "WARP を検査する前にサービスを起動してください。",
    ),
    "domainWarpStartFirst": MessageLookupByLibrary.simpleMessage(
      "先にサービスを起動して WARP を有効にしてください。",
    ),
    "domainWarpTunnelFailed": MessageLookupByLibrary.simpleMessage(
      "WARP トンネルに接続できませんでした。",
    ),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("ダブルバウンス"),
    "downLabel": MessageLookupByLibrary.simpleMessage("下り"),
    "download": MessageLookupByLibrary.simpleMessage("受信"),
    "downloadAndInstall": MessageLookupByLibrary.simpleMessage(
      "ダウンロードしてインストール",
    ),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("スリープ連携"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "OSのDozeスリープモードに同期",
    ),
    "duplicateNodeSkipped": MessageLookupByLibrary.simpleMessage(
      "重複するノード名をスキップしました（名前は一意である必要があります）",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("編集"),
    "editTunnel": MessageLookupByLibrary.simpleMessage("転送編集"),
    "emptyLandingTip": MessageLookupByLibrary.simpleMessage(
      "ランディング住宅ノードがありません。主要な住宅IPプロバイダ（IPRoyal、LunaProxy、Oxylabs など）の一般的な形式をワンクリックで貼り付けてインポートできます。",
    ),
    "emptyTip": m73,
    "enableChainProxy": MessageLookupByLibrary.simpleMessage("チェーンプロキシを有効化"),
    "enableChainProxyDesc": MessageLookupByLibrary.simpleMessage(
      "入口ノードを経由して出口プロキシに接続し、ネットワーク制限を回避しながら住宅 IP の出口を維持します",
    ),
    "enableCrashReport": MessageLookupByLibrary.simpleMessage("クラッシュ分析"),
    "enableCrashReportDesc": MessageLookupByLibrary.simpleMessage(
      "必要に応じてクラッシュログを送信",
    ),
    "enableOverride": MessageLookupByLibrary.simpleMessage("オーバーライド有効化"),
    "enableProfileChain": MessageLookupByLibrary.simpleMessage(
      "この購読グループのチェーンプロキシを有効にする",
    ),
    "enableProfileChainDesc": MessageLookupByLibrary.simpleMessage(
      "プリプロキシの踏み台リレーと最終ランディング出口の構成に対応します",
    ),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("速度表示"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "メニューバーにアップロード/ダウンロード速度を表示",
    ),
    "enableUdpForwarding": MessageLookupByLibrary.simpleMessage("UDP 転送を有効にする"),
    "enableUdpOverTcp": MessageLookupByLibrary.simpleMessage(
      "UDP over TCP（UoT）",
    ),
    "encryptBackup": MessageLookupByLibrary.simpleMessage("バックアップを暗号化"),
    "encryptBackupDesc": MessageLookupByLibrary.simpleMessage(
      "AES-256-GCMでバックアップ内容を暗号化します。パスワードは保存されないため、紛失すると復元できません",
    ),
    "endpointIndependentNat": MessageLookupByLibrary.simpleMessage("NAT強化"),
    "endpointIndependentNatConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "Endpoint-Independent NATを有効にするとパフォーマンスがわずかに低下する場合があります。必要な場合のみ設定してください",
    ),
    "endpointIndependentNatDesc": MessageLookupByLibrary.simpleMessage(
      "UDP / P2Pアプリの通信体験を最適化",
    ),
    "entries": MessageLookupByLibrary.simpleMessage("件"),
    "exclude": MessageLookupByLibrary.simpleMessage("タスク一覧で非表示"),
    "excludeChina": MessageLookupByLibrary.simpleMessage("中国通信を除外"),
    "excludeChinaDesc": MessageLookupByLibrary.simpleMessage(
      "全無効化せずに中国のQUIC通信を許可",
    ),
    "excludeDesc": MessageLookupByLibrary.simpleMessage("最近のタスク履歴からアプリを隠す"),
    "existsTip": m74,
    "exit": MessageLookupByLibrary.simpleMessage("終了"),
    "expand": MessageLookupByLibrary.simpleMessage("標準"),
    "experimental": MessageLookupByLibrary.simpleMessage("実験的機能"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage(
      "実験的設定（注意してご使用ください）",
    ),
    "expirationTime": MessageLookupByLibrary.simpleMessage("有効期限"),
    "expired": MessageLookupByLibrary.simpleMessage("期限切れ"),
    "export": MessageLookupByLibrary.simpleMessage("エクスポート"),
    "exportFile": MessageLookupByLibrary.simpleMessage("ファイルをエクスポート"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("ログをエクスポート"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("エクスポート成功"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("エクスプレッシブ"),
    "externalController": MessageLookupByLibrary.simpleMessage("外部制御"),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "オンラインポート経由でカーネルを制御",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部リンク"),
    "externalResources": MessageLookupByLibrary.simpleMessage("外部リソース"),
    "extraBackupInvalidProfile": MessageLookupByLibrary.simpleMessage(
      "プロファイルが設定の事前チェックに失敗しました。",
    ),
    "extraBackupInvalidSettingsSchema": MessageLookupByLibrary.simpleMessage(
      "保存された設定が対応する形式と一致しません。",
    ),
    "extraBackupMissingAggregateSource": MessageLookupByLibrary.simpleMessage(
      "集約元のプロファイルがありません。",
    ),
    "extraBackupMissingBackground": MessageLookupByLibrary.simpleMessage(
      "カスタム背景画像がありません。",
    ),
    "extraBackupMissingChainProfile": MessageLookupByLibrary.simpleMessage(
      "チェーンが参照するプロファイルがありません。",
    ),
    "extraBackupMissingCurrentAggregate": MessageLookupByLibrary.simpleMessage(
      "選択した集約設定がありません。",
    ),
    "extraBackupMissingCurrentProfile": MessageLookupByLibrary.simpleMessage(
      "選択したプロファイルがこのバックアップにありません。",
    ),
    "extraBackupMissingCurrentScript": MessageLookupByLibrary.simpleMessage(
      "選択したスクリプトがありません。",
    ),
    "extraBackupMissingDecryptionKey": MessageLookupByLibrary.simpleMessage(
      "暗号化されたプロファイルの復号キーが保存されていません。",
    ),
    "extraBackupMissingLocalProvider": MessageLookupByLibrary.simpleMessage(
      "ローカルファイルのプロバイダーが必要なパスに含まれていません。",
    ),
    "extraBackupMissingOverrideProfile": MessageLookupByLibrary.simpleMessage(
      "ローカルノードの上書き設定が参照するプロファイルがありません。",
    ),
    "extraBackupMissingProfile": MessageLookupByLibrary.simpleMessage(
      "プロファイルの内容がありません。",
    ),
    "extraBackupMissingScript": MessageLookupByLibrary.simpleMessage(
      "スクリプトの内容がないため、完全に復元できません。",
    ),
    "extraBrandAqua": MessageLookupByLibrary.simpleMessage("アクア"),
    "extraBrandBlueNight": MessageLookupByLibrary.simpleMessage("青い夜"),
    "extraBrandClassic": MessageLookupByLibrary.simpleMessage("クラシック"),
    "extraBrandMinimalF": MessageLookupByLibrary.simpleMessage("ミニマル F"),
    "extraBrandOfficial": MessageLookupByLibrary.simpleMessage("公式"),
    "extraBrandOrbitF": MessageLookupByLibrary.simpleMessage("オービット F"),
    "extraBrandOutlineF": MessageLookupByLibrary.simpleMessage("アウトライン F"),
    "extraBrandPremium": MessageLookupByLibrary.simpleMessage("プレミアム"),
    "extraBrandSky": MessageLookupByLibrary.simpleMessage("空"),
    "extraBrandSpeed": MessageLookupByLibrary.simpleMessage("スピード"),
    "extraBrandSunset": MessageLookupByLibrary.simpleMessage("夕日"),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("フェードサークル"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("フェードフォースクエア"),
    "failover": MessageLookupByLibrary.simpleMessage("フェイルオーバー"),
    "failoverEnableFirst": MessageLookupByLibrary.simpleMessage(
      "先にチェーンプロキシを有効にしてください",
    ),
    "failoverFailed": m75,
    "failoverInProgress": MessageLookupByLibrary.simpleMessage(
      "フェイルオーバー実行中...",
    ),
    "failoverManualHint": MessageLookupByLibrary.simpleMessage(
      "チェーン異常を検出したとき、手動で予備候補ノードへ切り替えられます",
    ),
    "failoverNoCandidates": MessageLookupByLibrary.simpleMessage(
      "利用可能な予備候補ノードがまだ設定されていません",
    ),
    "failoverNoCandidatesAdvice": MessageLookupByLibrary.simpleMessage(
      "上の少なくとも1つのロールに予備候補ノードを追加してから再試行してください",
    ),
    "failoverSuccess": m76,
    "failoverTrigger": MessageLookupByLibrary.simpleMessage("今すぐフェイルオーバー"),
    "failoverTriggerReason": MessageLookupByLibrary.simpleMessage(
      "ユーザーが手動でフェイルオーバーを実行",
    ),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage("FakeIPフィルターモード"),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "FakeIPフィルターの動作モードを指定",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("FakeIPフィルターリスト"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("FakeIP範囲"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("FakeIPv6範囲"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("FakeIP TTL"),
    "fallback": MessageLookupByLibrary.simpleMessage("フォールバックDNS"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage("フォールバック並行検索"),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "デフォルトDNSとフォールバックDNSを同時に照会",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage("主に海外ドメインの解決に使用"),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("フォールバックフィルター"),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("FCM最適化"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "FCM直連時の通信安定性を向上",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "FCMの接続は端末環境に依存します。表示結果は参考値です。より正確なテストのため「VPNの迂回を許可」をオフにしてください",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("フィデリティ"),
    "fieldAbuse": MessageLookupByLibrary.simpleMessage("悪用報告"),
    "fieldAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "fieldBlocklists": MessageLookupByLibrary.simpleMessage("ブラックリスト"),
    "fieldMarkers": MessageLookupByLibrary.simpleMessage("リスクマーカー"),
    "fieldNativeType": MessageLookupByLibrary.simpleMessage("ネイティブ IP"),
    "fieldScenarios": MessageLookupByLibrary.simpleMessage("シナリオ別スコア"),
    "fieldScore": MessageLookupByLibrary.simpleMessage("純度スコア"),
    "fieldUnknownNotes": MessageLookupByLibrary.simpleMessage("不明項目"),
    "fieldUsageType": MessageLookupByLibrary.simpleMessage("用途タイプ"),
    "file": MessageLookupByLibrary.simpleMessage("ファイル"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("ローカル設定ファイルをアップロード"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "ファイルが変更されました。保存しますか？",
    ),
    "filterAll": MessageLookupByLibrary.simpleMessage("すべて"),
    "filterError": MessageLookupByLibrary.simpleMessage("異常/未測定"),
    "filterHealthy": MessageLookupByLibrary.simpleMessage("利用可能のみ"),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage("システムアプリを除外"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("プロセス検索"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "プロセス名をマッチングして検索",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("フラグ付き"),
    "followMainSelector": MessageLookupByLibrary.simpleMessage(
      "現在のノード選択グループに追従（推奨）",
    ),
    "fontFamily": MessageLookupByLibrary.simpleMessage("フォント"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("強制DNSマッピング"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "DNSクエリ結果を接続に強制マッピング",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("対象ドメイン"),
    "forceGCDesc": MessageLookupByLibrary.simpleMessage(
      "カーネルのメモリGCを強制実行しますか？（実験的機能）",
    ),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage("強制ガベージコレクション"),
    "formatError": MessageLookupByLibrary.simpleMessage("フォーマットが正しいか確認してください"),
    "fourColumns": MessageLookupByLibrary.simpleMessage("4列"),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("フルーツサラダ"),
    "general": MessageLookupByLibrary.simpleMessage("一般"),
    "generalCardCoreDesc": MessageLookupByLibrary.simpleMessage(
      "外部コントローラーをオフにしても、コアはループバックアドレスで待ち受けます。",
    ),
    "generalCardCoreTitle": MessageLookupByLibrary.simpleMessage(
      "ローカルコントローラーを常に有効にする",
    ),
    "generalDesc": MessageLookupByLibrary.simpleMessage("全般設定を変更"),
    "generalKeepService": MessageLookupByLibrary.simpleMessage(
      "コア再起動中もサービスを維持",
    ),
    "generalKeepServiceDesc": MessageLookupByLibrary.simpleMessage(
      "オフ：サービスはコアに追従し、通知は一時的に切断と表示されます",
    ),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage("秘密鍵から生成"),
    "generateSecret": MessageLookupByLibrary.simpleMessage("生成"),
    "geoData": MessageLookupByLibrary.simpleMessage("Geoデータ"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("GEO省メモリ"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "メモリ消費を抑えたGEOローダーを使用",
    ),
    "geodataUse": MessageLookupByLibrary.simpleMessage("GEO読込"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("GeoIPコード"),
    "getOriginRules": MessageLookupByLibrary.simpleMessage("元のルールを取得"),
    "global": MessageLookupByLibrary.simpleMessage("グローバル"),
    "go": MessageLookupByLibrary.simpleMessage("移動"),
    "goDownload": MessageLookupByLibrary.simpleMessage("ダウンロードへ"),
    "groupName": MessageLookupByLibrary.simpleMessage("グループ名"),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("フォント修復"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage(
      "表示異常を改善するため内蔵フォントを使用",
    ),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("変更をキャッシュしますか？"),
    "healthCheck": MessageLookupByLibrary.simpleMessage("可用性チェック"),
    "healthCheckAll": MessageLookupByLibrary.simpleMessage("全項目チェック"),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage("タイムアウト時間"),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "ヘルスチェックのタイムアウト時間",
    ),
    "healthError": MessageLookupByLibrary.simpleMessage("異常・利用不可"),
    "healthHealthy": MessageLookupByLibrary.simpleMessage("正常・利用可能"),
    "healthReport": MessageLookupByLibrary.simpleMessage("住宅IP接続性レポート"),
    "healthUntested": MessageLookupByLibrary.simpleMessage("未チェック"),
    "healthWarning": MessageLookupByLibrary.simpleMessage("一部制限あり"),
    "heapObjects": MessageLookupByLibrary.simpleMessage("ヒープオブジェクト"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage("タイムアウトノードを非表示"),
    "hideTimeoutProxiesDesc": MessageLookupByLibrary.simpleMessage(
      "前回の遅延テストがタイムアウトしたノードを表示しません",
    ),
    "highPriority": MessageLookupByLibrary.simpleMessage("高優先度"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "メインプロセスとカーネルプロセスの優先度を付与",
    ),
    "highRefreshRate": MessageLookupByLibrary.simpleMessage("高リフレッシュレート"),
    "highRefreshRateDesc": MessageLookupByLibrary.simpleMessage(
      "ディスプレイの最高リフレッシュレートを有効化",
    ),
    "hop": MessageLookupByLibrary.simpleMessage("入口ノード"),
    "host": MessageLookupByLibrary.simpleMessage("ホスト"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("プロファイルのHostsを追記"),
    "hotkeyBindingFailed": MessageLookupByLibrary.simpleMessage(
      "ショートカットを登録できません。キーの競合やデスクトップ環境の制限を確認してください。",
    ),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("ショートカットキーの競合"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage("ショートカットキー管理"),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage(
      "キーボードでアプリを操作",
    ),
    "hours": m77,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage("HTTPポート解析"),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("ICMP転送"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "有効化するとICMP Pingをサポート",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("画像"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage("画像設定"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("アイコンスタイル"),
    "import": MessageLookupByLibrary.simpleMessage("インポート"),
    "importFailed": MessageLookupByLibrary.simpleMessage("インポート失敗"),
    "importFile": MessageLookupByLibrary.simpleMessage("ファイルからインポート"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("コードからインポート"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("URLからインポート"),
    "importShareLinks": MessageLookupByLibrary.simpleMessage("共有リンクをインポート"),
    "importSuccessCount": m78,
    "importUrl": MessageLookupByLibrary.simpleMessage("URLからインポート"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("無期限"),
    "inheritDefaultDialer": MessageLookupByLibrary.simpleMessage(
      "全体設定の既定の入口ノードを使用",
    ),
    "init": MessageLookupByLibrary.simpleMessage("初期化"),
    "injectionAuto": MessageLookupByLibrary.simpleMessage("自動選択"),
    "injectionCustom": MessageLookupByLibrary.simpleMessage("カスタム"),
    "injectionGroups": MessageLookupByLibrary.simpleMessage("対象グループ"),
    "injectionGroupsHint": MessageLookupByLibrary.simpleMessage(
      "このプロファイルにのみ適用されます。選択をすべて解除して確定すると、グループに追加されません。",
    ),
    "injectionNone": MessageLookupByLibrary.simpleMessage("追加しない"),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage(
      "正しいショートカットキーを入力してください",
    ),
    "inputProxyTextHint": MessageLookupByLibrary.simpleMessage(
      "住宅IP情報を貼り付けてください。例：\n198.51.100.1:8000:username:password\nまたは socks5://user:pass@198.51.100.1:8000\n複数行の一括貼り付けに対応",
    ),
    "installPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "システム設定で Fluxora のアプリインストールを許可してから、もう一度お試しください",
    ),
    "installTime": MessageLookupByLibrary.simpleMessage("インストール日時"),
    "installerHelperStateUnknown": MessageLookupByLibrary.simpleMessage(
      "既存の Fluxora ヘルパーサービスの設定を読み取れないため、インストールを停止しました。ファイルはコピーされていません。",
    ),
    "installerLegacyHelperDetected": m79,
    "installerManagedHelperDetected": MessageLookupByLibrary.simpleMessage(
      "このインストーラーでは、既存の保護された Fluxora ヘルパーサービスを更新できません。ファイルをコピーする前にインストールを停止しました。\n\n既存のサービス実行ファイル：",
    ),
    "installerRemoveUserDataPrompt": MessageLookupByLibrary.simpleMessage(
      "すべてのユーザーデータを削除しますか？\n\n以下が削除されます：\n• 設定ファイル\n• プロファイルとサブスクリプション\n• 設定と環境設定\n• レジストリの項目\n\nこの操作は取り消せません。",
    ),
    "installerShuttingDownRunningApp": m80,
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("スマート選択"),
    "internet": MessageLookupByLibrary.simpleMessage("インターネット"),
    "interval": MessageLookupByLibrary.simpleMessage("間隔"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage(
      "イントラネットとゲートウェイ",
    ),
    "intranetIP": MessageLookupByLibrary.simpleMessage("ローカル IP"),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage("無効なIPまたはCIDR形式"),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP アドレス"),
    "ipCheckCoreNotReady": MessageLookupByLibrary.simpleMessage(
      "コアの準備ができていません",
    ),
    "ipCheckTimeout": MessageLookupByLibrary.simpleMessage("ノードが応答しません"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage("表示切替"),
    "ipInfoFieldsTitle": MessageLookupByLibrary.simpleMessage("表示する項目"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage("IP表示を隠す"),
    "ipRiskAbuse": MessageLookupByLibrary.simpleMessage("不正利用報告"),
    "ipRiskBlocklists": MessageLookupByLibrary.simpleMessage("ブロックリスト"),
    "ipRiskBogon": MessageLookupByLibrary.simpleMessage("予約アドレス"),
    "ipRiskEnable": MessageLookupByLibrary.simpleMessage("照会を有効化"),
    "ipRiskFactors": MessageLookupByLibrary.simpleMessage("スコア要因"),
    "ipRiskFailed": MessageLookupByLibrary.simpleMessage("照会に失敗しました"),
    "ipRiskFieldsTitle": MessageLookupByLibrary.simpleMessage("表示項目のカスタマイズ"),
    "ipRiskHosting": MessageLookupByLibrary.simpleMessage("データセンター"),
    "ipRiskIntel": MessageLookupByLibrary.simpleMessage("IPリスク情報"),
    "ipRiskLimits": MessageLookupByLibrary.simpleMessage("このデータでは分からないこと"),
    "ipRiskMobile": MessageLookupByLibrary.simpleMessage("モバイル回線"),
    "ipRiskNativeType": MessageLookupByLibrary.simpleMessage("ネイティブ IP"),
    "ipRiskNoPublicReport": MessageLookupByLibrary.simpleMessage(
      "このアドレスの匿名で閲覧できるレポートはありません。",
    ),
    "ipRiskNotFlagged": MessageLookupByLibrary.simpleMessage("検出なし"),
    "ipRiskOpenReport": MessageLookupByLibrary.simpleMessage("完全なレポートを開く"),
    "ipRiskPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "照会時に IP アドレスを IPure／IPQuery に送信します。",
    ),
    "ipRiskProxy": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "ipRiskPublicReportNote": MessageLookupByLibrary.simpleMessage(
      "公開のリスク指標を取得しました。純度と用途別スコアは提供されていません。",
    ),
    "ipRiskRateLimited": MessageLookupByLibrary.simpleMessage(
      "照会上限に達しました。後でもう一度お試しください。",
    ),
    "ipRiskRelay": MessageLookupByLibrary.simpleMessage("リレー"),
    "ipRiskScenarios": MessageLookupByLibrary.simpleMessage("シナリオ別スコア"),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("提供元の純度スコア"),
    "ipRiskSearchEngineBot": MessageLookupByLibrary.simpleMessage("検索エンジンボット"),
    "ipRiskStale": MessageLookupByLibrary.simpleMessage("古いデータ（リアルタイムではない）"),
    "ipRiskTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipRiskUnknownNotes": MessageLookupByLibrary.simpleMessage("検出できない項目"),
    "ipRiskVerdict": MessageLookupByLibrary.simpleMessage("提供元の評価"),
    "ipRiskVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP / サブネットマスク"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("IPv6トラフィックの受信を有効化"),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage("IPv6インバウンド通信を許可"),
    "isp": MessageLookupByLibrary.simpleMessage("プロバイダ"),
    "itemsCount": m81,
    "jcLabel": MessageLookupByLibrary.simpleMessage("Jc (ジャンクパケット数)"),
    "juicityPassword": MessageLookupByLibrary.simpleMessage(
      "Juicity パスワード (上に UUID を入力)",
    ),
    "just": MessageLookupByLibrary.simpleMessage("たった今"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "TCP Keep-Alive間隔",
    ),
    "key": MessageLookupByLibrary.simpleMessage("キー"),
    "lanShareAddress": MessageLookupByLibrary.simpleMessage("LAN 共有アドレス"),
    "landingProxies": MessageLookupByLibrary.simpleMessage("ランディング住宅ノード"),
    "landingProxyOptionCustom": MessageLookupByLibrary.simpleMessage(
      "✏️ ランディングノード名を手動入力...",
    ),
    "landingProxyOptionNone": MessageLookupByLibrary.simpleMessage(
      "なし (購読ノードを最終出口とする)",
    ),
    "landingProxySectionDesc": MessageLookupByLibrary.simpleMessage(
      "購読ノードをプリプロキシの踏み台とし、最終的にこのノードを出口とします。空港 IP の隠蔽、WARP の重ね掛けによるブロック回避、AI とストリーミングの解除に利用できます。",
    ),
    "landingProxySectionTitle": MessageLookupByLibrary.simpleMessage(
      "2. ランディングプロキシ",
    ),
    "language": MessageLookupByLibrary.simpleMessage("言語"),
    "lastEdit": MessageLookupByLibrary.simpleMessage("前回の編集"),
    "layout": MessageLookupByLibrary.simpleMessage("レイアウト"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("左クリック"),
    "legacyBackup": MessageLookupByLibrary.simpleMessage("旧形式のバックアップ"),
    "light": MessageLookupByLibrary.simpleMessage("ライト"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("自作のみ"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("折り返し"),
    "list": MessageLookupByLibrary.simpleMessage("リスト"),
    "listen": MessageLookupByLibrary.simpleMessage("リスニング"),
    "local": MessageLookupByLibrary.simpleMessage("ローカル"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage("ローカルにデータをバックアップ"),
    "localFile": MessageLookupByLibrary.simpleMessage("ローカルファイル"),
    "localIpLabel": MessageLookupByLibrary.simpleMessage("ローカル IP"),
    "localProxyOnly": MessageLookupByLibrary.simpleMessage("ローカルプロキシのみ"),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage("ファイルからデータを復元"),
    "locate": MessageLookupByLibrary.simpleMessage("位置"),
    "log": MessageLookupByLibrary.simpleMessage("ログ"),
    "logLevel": MessageLookupByLibrary.simpleMessage("ログレベル"),
    "logcat": MessageLookupByLibrary.simpleMessage("ログキャプチャ"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("有効にするとログエントリを表示"),
    "logs": MessageLookupByLibrary.simpleMessage("ログ"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("キャプチャログの確認"),
    "logsTest": MessageLookupByLibrary.simpleMessage("ログテスト"),
    "loopback": MessageLookupByLibrary.simpleMessage("ループバック解除ツール"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage("UWPアプリのループバック制限を解除"),
    "loopbackProtection": MessageLookupByLibrary.simpleMessage("ループバック保護"),
    "loopbackProtectionDesc": MessageLookupByLibrary.simpleMessage(
      "ネットワークエラーによるループバックを遮断",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("ルーズ"),
    "manualAddNode": MessageLookupByLibrary.simpleMessage("ノードを手動で追加"),
    "manualEntry": MessageLookupByLibrary.simpleMessage("手動入力"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("IPを再取得"),
    "maximize": MessageLookupByLibrary.simpleMessage("最大化"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("接続性テスト"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "既定でカラーアイコンを表示",
    ),
    "mediaUnlockDetails": MessageLookupByLibrary.simpleMessage("接続性テスト詳細"),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage("表示設定"),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "IP の詳細情報を表示",
    ),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage("その他の設定"),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "ウィジェットに常駐表示する最大4項目を選択できます",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "ノード変更時に自動更新",
    ),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "最大4項目まで選択できます",
    ),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("ロック解除済み"),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage("メモリとランタイム"),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("メモリ情報"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "表示されているメモリ値はカーネル動的ヒープの占有量であり、アプリ全体のメモリ統計ではありません（参考値）。",
    ),
    "meshAddress": MessageLookupByLibrary.simpleMessage("ローカル IPv4/CIDR（任意）"),
    "meshAdvertiseTags": MessageLookupByLibrary.simpleMessage("通知するタグ（任意）"),
    "meshAdvertiseTagsHint": MessageLookupByLibrary.simpleMessage(
      "tag:名前 を使い、1行に1つまたはカンマで区切ります。",
    ),
    "meshApproval": MessageLookupByLibrary.simpleMessage("管理者の承認待ち"),
    "meshAuthKey": MessageLookupByLibrary.simpleMessage("Auth Key（任意）"),
    "meshBackupBlocked": MessageLookupByLibrary.simpleMessage(
      "設定やサブスクリプションに鍵が含まれる可能性があります。バックアップの暗号化を有効にしてからエクスポートしてください。",
    ),
    "meshBindingInvalid": MessageLookupByLibrary.simpleMessage(
      "現在の設定では割り当てが無効です。サブスクリプションまたはグループを選び直してください。",
    ),
    "meshCleanupPending": MessageLookupByLibrary.simpleMessage(
      "ID の削除を保留しています。Core が次の設定を適用すると再開します。",
    ),
    "meshClearKey": MessageLookupByLibrary.simpleMessage("保存済みの鍵を削除"),
    "meshConfirmDelete": MessageLookupByLibrary.simpleMessage(
      "このローカルノードと割り当てを削除しますか？",
    ),
    "meshConfirmReset": MessageLookupByLibrary.simpleMessage(
      "デバイスの識別情報を更新し、認証情報を削除しますか？再承認が必要になる場合があります。",
    ),
    "meshConnected": MessageLookupByLibrary.simpleMessage("Tailnet に参加済み"),
    "meshConnecting": MessageLookupByLibrary.simpleMessage("接続中"),
    "meshControlUrl": MessageLookupByLibrary.simpleMessage("制御サーバー（HTTPS）"),
    "meshCreate": MessageLookupByLibrary.simpleMessage("メッシュノードを追加"),
    "meshCredentialError": MessageLookupByLibrary.simpleMessage(
      "鍵を確認して安全なストレージのロックを解除し、再試行してください。",
    ),
    "meshDenied": MessageLookupByLibrary.simpleMessage("コントローラーに拒否されました"),
    "meshDevices": MessageLookupByLibrary.simpleMessage("デバイス"),
    "meshDisconnected": MessageLookupByLibrary.simpleMessage("未接続"),
    "meshDnsNote": MessageLookupByLibrary.simpleMessage(
      "Tailnet IP を使用してください。システムのプライベート DNS を保持し、MagicDNS は変更しません。",
    ),
    "meshDuplicate": MessageLookupByLibrary.simpleMessage("ノードを複製"),
    "meshEasyInvalid": MessageLookupByLibrary.simpleMessage(
      "ネットワーク名、鍵、IPv4、固定 TCP ピアを確認してください。",
    ),
    "meshEasyNote": MessageLookupByLibrary.simpleMessage(
      "固定 IPv4 の暗号化 TCP ピアを 1 つ指定します。待ち受けと UDP ピアは利用できません。",
    ),
    "meshEmpty": MessageLookupByLibrary.simpleMessage(
      "最初のローカルノードのネットワークを選びます。",
    ),
    "meshEnabled": MessageLookupByLibrary.simpleMessage("このノードを有効化"),
    "meshExit": MessageLookupByLibrary.simpleMessage("固定の出口ノード"),
    "meshExitUnavailable": MessageLookupByLibrary.simpleMessage(
      "固定の出口ノードを使用できません。別の出口を手動で選ぶか、Tailnet のみを使用してください。",
    ),
    "meshFailed": MessageLookupByLibrary.simpleMessage("接続に失敗"),
    "meshFront": MessageLookupByLibrary.simpleMessage("上流プロキシ"),
    "meshGroups": MessageLookupByLibrary.simpleMessage("割り当てるポリシーグループ"),
    "meshHostname": MessageLookupByLibrary.simpleMessage("デバイス名"),
    "meshInvalid": MessageLookupByLibrary.simpleMessage(
      "名前、HTTPS サーバー、サブネット範囲、割り当てを確認してください。",
    ),
    "meshJoin": MessageLookupByLibrary.simpleMessage("ネットワークに参加"),
    "meshJoined": MessageLookupByLibrary.simpleMessage("ネットワークに参加済み"),
    "meshKeepKey": MessageLookupByLibrary.simpleMessage("空欄にすると保存済みの鍵を保持します。"),
    "meshLeave": MessageLookupByLibrary.simpleMessage("ネットワークから退出"),
    "meshLogin": MessageLookupByLibrary.simpleMessage("ログイン"),
    "meshLogout": MessageLookupByLibrary.simpleMessage("ログアウト"),
    "meshNeedsLogin": MessageLookupByLibrary.simpleMessage("ログインが必要"),
    "meshNetworkId": MessageLookupByLibrary.simpleMessage(
      "ネットワーク ID（16 桁の 16 進数）",
    ),
    "meshNetworkName": MessageLookupByLibrary.simpleMessage("ネットワーク名"),
    "meshNetworkRoutes": MessageLookupByLibrary.simpleMessage("ネットワーク経路"),
    "meshNetworkSecret": MessageLookupByLibrary.simpleMessage("ネットワーク鍵"),
    "meshNoCore": MessageLookupByLibrary.simpleMessage(
      "サービスを開始すると対応状況を確認できます。",
    ),
    "meshNoDevices": MessageLookupByLibrary.simpleMessage("デバイスがありません"),
    "meshNoExit": MessageLookupByLibrary.simpleMessage("Tailnet のみ"),
    "meshNoFront": MessageLookupByLibrary.simpleMessage("上流プロキシなし"),
    "meshNodeId": MessageLookupByLibrary.simpleMessage("ノード ID"),
    "meshOffline": MessageLookupByLibrary.simpleMessage("オフライン"),
    "meshOnline": MessageLookupByLibrary.simpleMessage("オンライン"),
    "meshOpenLogin": MessageLookupByLibrary.simpleMessage("ログインページを開く"),
    "meshOperationFailed": MessageLookupByLibrary.simpleMessage(
      "操作に失敗しました。割り当て、上流プロキシ、認証情報を確認して再試行してください。",
    ),
    "meshPeer": MessageLookupByLibrary.simpleMessage("固定 TCP ピア"),
    "meshPeers": MessageLookupByLibrary.simpleMessage("ピア"),
    "meshProfileCount": m82,
    "meshReset": MessageLookupByLibrary.simpleMessage("ID をリセット"),
    "meshRoutes": MessageLookupByLibrary.simpleMessage(
      "許可するサブネット CIDR（1 行に 1 つ）",
    ),
    "meshRoutesNote": MessageLookupByLibrary.simpleMessage(
      "任意です。システムルートは追加しません。指定したサブネット宛先のみ、このノードを使用できます。",
    ),
    "meshScope": MessageLookupByLibrary.simpleMessage(
      "参加済みでも全デバイスへの到達を保証しません。現在のプロキシモードとルールが適用されます。",
    ),
    "meshSingleActive": MessageLookupByLibrary.simpleMessage(
      "このノードを有効にすると、現在のノードが無効になります。続けますか？",
    ),
    "meshStartService": MessageLookupByLibrary.simpleMessage(
      "接続するには Fluxora サービスを起動してください。",
    ),
    "meshTailnetNote": MessageLookupByLibrary.simpleMessage(
      "ログインまたは認証キーを使用します。出口ノードを固定できます。",
    ),
    "meshTimeout": MessageLookupByLibrary.simpleMessage(
      "操作がタイムアウトしました。手動で再試行できます。",
    ),
    "meshTitle": MessageLookupByLibrary.simpleMessage("メッシュネットワーク"),
    "meshUnsupported": MessageLookupByLibrary.simpleMessage(
      "現在のコアはこのプロトコルに対応していません。",
    ),
    "meshWaitingPeer": MessageLookupByLibrary.simpleMessage("ピアの接続待ち"),
    "meshZeroInvalid": MessageLookupByLibrary.simpleMessage(
      "有効な 16 桁の 16 進ネットワーク ID を入力してください。",
    ),
    "meshZeroNote": MessageLookupByLibrary.simpleMessage(
      "ネットワーク ID で参加します。管理者の承認が必要な場合があります。システムにアダプターは作成されません。",
    ),
    "messageTest": MessageLookupByLibrary.simpleMessage("メッセージテスト"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("テストメッセージです。"),
    "min": MessageLookupByLibrary.simpleMessage("最小"),
    "minimize": MessageLookupByLibrary.simpleMessage("最小化"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("終了時に最小化"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "デフォルトのウィンドウ閉じる動作を変更",
    ),
    "minutes": m83,
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合ポート (Mixed)"),
    "mode": MessageLookupByLibrary.simpleMessage("モード"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("モノクローム"),
    "months": m84,
    "more": MessageLookupByLibrary.simpleMessage("詳細"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage("詳細 IP 情報"),
    "name": MessageLookupByLibrary.simpleMessage("名前"),
    "nameSort": MessageLookupByLibrary.simpleMessage("名前順"),
    "nameserver": MessageLookupByLibrary.simpleMessage("ネームサーバー"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage("ドメイン名の解決に使用"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("ネームサーバーポリシー"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "特定ドメイン用のDNSポリシーを指定",
    ),
    "nativeAbout": MessageLookupByLibrary.simpleMessage("Fluxora について"),
    "nativeBringAllFront": MessageLookupByLibrary.simpleMessage("すべてを手前に移動"),
    "nativeCapitalize": MessageLookupByLibrary.simpleMessage("語頭を大文字にする"),
    "nativeCheckDocument": MessageLookupByLibrary.simpleMessage("書類を今すぐチェック"),
    "nativeCheckGrammar": MessageLookupByLibrary.simpleMessage(
      "スペルと一緒に文法をチェック",
    ),
    "nativeCheckTyping": MessageLookupByLibrary.simpleMessage("入力中にスペルチェック"),
    "nativeCloseWindow": MessageLookupByLibrary.simpleMessage("ウインドウを閉じる"),
    "nativeCorrectSpelling": MessageLookupByLibrary.simpleMessage("スペルを自動修正"),
    "nativeDataDetectors": MessageLookupByLibrary.simpleMessage("データ検出"),
    "nativeFind": MessageLookupByLibrary.simpleMessage("検索"),
    "nativeFindNext": MessageLookupByLibrary.simpleMessage("次を検索"),
    "nativeFindPrevious": MessageLookupByLibrary.simpleMessage("前を検索"),
    "nativeFindReplace": MessageLookupByLibrary.simpleMessage("検索と置換…"),
    "nativeFindSelection": MessageLookupByLibrary.simpleMessage("選択部分を検索に使用"),
    "nativeFullScreen": MessageLookupByLibrary.simpleMessage("フルスクリーンにする"),
    "nativeHelp": MessageLookupByLibrary.simpleMessage("ヘルプ"),
    "nativeHide": MessageLookupByLibrary.simpleMessage("Fluxora を隠す"),
    "nativeHideOthers": MessageLookupByLibrary.simpleMessage("ほかを隠す"),
    "nativeJumpSelection": MessageLookupByLibrary.simpleMessage("選択部分に移動"),
    "nativeLowerCase": MessageLookupByLibrary.simpleMessage("小文字にする"),
    "nativePasteMatch": MessageLookupByLibrary.simpleMessage("ペーストしてスタイルを合わせる"),
    "nativeQuit": MessageLookupByLibrary.simpleMessage("Fluxora を終了"),
    "nativeServices": MessageLookupByLibrary.simpleMessage("サービス"),
    "nativeShowAll": MessageLookupByLibrary.simpleMessage("すべてを表示"),
    "nativeShowSpelling": MessageLookupByLibrary.simpleMessage("スペルと文法を表示"),
    "nativeShowSubstitutions": MessageLookupByLibrary.simpleMessage("自動置換を表示"),
    "nativeSmartCopy": MessageLookupByLibrary.simpleMessage("スマートコピー／ペースト"),
    "nativeSmartDashes": MessageLookupByLibrary.simpleMessage("スマートダッシュ"),
    "nativeSmartLinks": MessageLookupByLibrary.simpleMessage("スマートリンク"),
    "nativeSmartQuotes": MessageLookupByLibrary.simpleMessage("スマート引用符"),
    "nativeSpeech": MessageLookupByLibrary.simpleMessage("スピーチ"),
    "nativeSpelling": MessageLookupByLibrary.simpleMessage("スペル"),
    "nativeSpellingGrammar": MessageLookupByLibrary.simpleMessage("スペルと文法"),
    "nativeStartSpeaking": MessageLookupByLibrary.simpleMessage("読み上げを開始"),
    "nativeStopSpeaking": MessageLookupByLibrary.simpleMessage("読み上げを停止"),
    "nativeSubstitutions": MessageLookupByLibrary.simpleMessage("自動置換"),
    "nativeTextReplacement": MessageLookupByLibrary.simpleMessage("テキスト置換"),
    "nativeTransformations": MessageLookupByLibrary.simpleMessage("変換"),
    "nativeUpperCase": MessageLookupByLibrary.simpleMessage("大文字にする"),
    "nativeView": MessageLookupByLibrary.simpleMessage("表示"),
    "nativeWindow": MessageLookupByLibrary.simpleMessage("ウインドウ"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage("触覚フィードバック"),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "ボトムナビゲーション切り替え時の振動フィードバック",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("接続"),
    "navTools": MessageLookupByLibrary.simpleMessage("ツール"),
    "network": MessageLookupByLibrary.simpleMessage("ネットワーク"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("ネットワーク関連設定を変更"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("ネットワーク検出"),
    "networkDetectionUrl": MessageLookupByLibrary.simpleMessage("ネットワーク検出URL"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "ネットワークエラーが発生しました。後でもう一度お試しください",
    ),
    "networkEvidenceCaptureNewRequest": MessageLookupByLibrary.simpleMessage(
      "アプリで新しいリクエストを開始し、新しい接続を確認してください。",
    ),
    "networkEvidenceChainFailed": MessageLookupByLibrary.simpleMessage(
      "チェーンプローブで失敗が報告されました。",
    ),
    "networkEvidenceCode": MessageLookupByLibrary.simpleMessage("証拠コード"),
    "networkEvidenceDirect": MessageLookupByLibrary.simpleMessage(
      "観測された経路は DIRECT を使用しています。",
    ),
    "networkEvidenceInsufficient": MessageLookupByLibrary.simpleMessage(
      "この接続の経路を確認するには証拠が不足しています。",
    ),
    "networkEvidenceNoSnapshot": MessageLookupByLibrary.simpleMessage(
      "接続スナップショットを取得できませんでした。",
    ),
    "networkEvidenceObserved": MessageLookupByLibrary.simpleMessage(
      "接続経路を観測しました。エンドツーエンドの到達性は未確認です。",
    ),
    "networkEvidenceRejected": MessageLookupByLibrary.simpleMessage(
      "観測されたポリシーにより、この接続は拒否されました。",
    ),
    "networkEvidenceReviewRule": MessageLookupByLibrary.simpleMessage(
      "想定と異なる場合は、一致したルールを確認してください。",
    ),
    "networkEvidenceSummary": MessageLookupByLibrary.simpleMessage("ネットワークの証拠"),
    "networkEvidenceTags": MessageLookupByLibrary.simpleMessage("証拠タグ"),
    "networkEvidenceTimeout": MessageLookupByLibrary.simpleMessage(
      "チェーンプローブがタイムアウトしました。",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("ネットワーク修復"),
    "networkFixClearFlag": MessageLookupByLibrary.simpleMessage("ローカル記録を解除"),
    "networkFixConfirm": MessageLookupByLibrary.simpleMessage(
      "すべてのユーザーの Windows 接続確認を変更しますか？ DNS と Web の確認、タイマー、ポーリングの設定は終了後も残ります。オフにすると Fluxora が管理中の値のみを復元します。",
    ),
    "networkFixDenied": MessageLookupByLibrary.simpleMessage(
      "管理者権限が拒否またはキャンセルされました。",
    ),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage(
      "システムネットワーク検出アイコンの問題を修復",
    ),
    "networkFixExternal": MessageLookupByLibrary.simpleMessage(
      "他のアプリによる変更は保持されました。",
    ),
    "networkFixNoSnapshot": MessageLookupByLibrary.simpleMessage(
      "元の値の記録がないため、Windows の設定は変更していません。",
    ),
    "networkFixRecovery": MessageLookupByLibrary.simpleMessage(
      "設定が変更されたか、一部のみ適用されました。残りを復元してから再試行してください。",
    ),
    "networkFixUnverified": MessageLookupByLibrary.simpleMessage(
      "Windows の接続確認設定を検証できませんでした。",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage("インターフェース"),
    "networkLabel": MessageLookupByLibrary.simpleMessage("トランスポート"),
    "networkMatch": MessageLookupByLibrary.simpleMessage("ネットワークマッチ"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "IP、CIDR または Gateway:IP/CIDR",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("通信速度"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage("速度通知"),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "通知バーに通信速度とサブスク情報を表示",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("ネットワーク種別"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("ニュートラル"),
    "noAnimation": MessageLookupByLibrary.simpleMessage("デフォルト"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage(
      "バックアップファイルが見つかりません",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("データがありません"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("ショートカットキーなし"),
    "noIcon": MessageLookupByLibrary.simpleMessage("アイコンなし"),
    "noInfo": MessageLookupByLibrary.simpleMessage("情報なし"),
    "noInvalidProxies": MessageLookupByLibrary.simpleMessage(
      "現在、利用不可の無効ノードはありません",
    ),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage("これ以上の情報はありません"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("ネットワークなし"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("非通信アプリ"),
    "noNodesInGroup": MessageLookupByLibrary.simpleMessage(
      "このグループにはまだノードがありません",
    ),
    "noNodesInGroupHint": MessageLookupByLibrary.simpleMessage(
      "右下の「ノードを手動で追加」または右上の「リンクを一括インポート」をタップ",
    ),
    "noProfileInEffect": MessageLookupByLibrary.simpleMessage("有効な設定はありません"),
    "noProxy": MessageLookupByLibrary.simpleMessage("プロキシなし"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage("プロファイルを作成または追加してください"),
    "noResolve": MessageLookupByLibrary.simpleMessage("IP解決を行わない"),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage(
      "ステータスを取得できませんでした",
    ),
    "noUsageData": MessageLookupByLibrary.simpleMessage("使用量統計なし"),
    "nodeAdded": m85,
    "nodeAllProtocols": MessageLookupByLibrary.simpleMessage("すべてのプロトコル"),
    "nodeCleanUnavailable": MessageLookupByLibrary.simpleMessage("利用不可の設定を整理"),
    "nodeCleanUnavailableConfirm": m86,
    "nodeCleanUnavailableNone": MessageLookupByLibrary.simpleMessage(
      "整理できる失敗ノードはありません",
    ),
    "nodeCleanupDifferent": MessageLookupByLibrary.simpleMessage(
      "同一の接続先で設定が異なるため保持",
    ),
    "nodeCleanupFailures": MessageLookupByLibrary.simpleMessage(
      "連続して 2 回失敗した場合のみ対象",
    ),
    "nodeCleanupIdentical": MessageLookupByLibrary.simpleMessage("名前以外の設定が同じ"),
    "nodeCleanupKeep": MessageLookupByLibrary.simpleMessage("残す"),
    "nodeCleanupProtected": MessageLookupByLibrary.simpleMessage(
      "参照中または同名のノードを保護しました",
    ),
    "nodeCleanupRenewal": MessageLookupByLibrary.simpleMessage(
      "この端末の設定のみ変更します。購読元のノードは次の更新で再び表示されることがあります。",
    ),
    "nodeClearResults": MessageLookupByLibrary.simpleMessage("テスト結果を消去"),
    "nodeDelayAmbiguous": MessageLookupByLibrary.simpleMessage("ソース不明のため記録なし"),
    "nodeDelayEmpty": MessageLookupByLibrary.simpleMessage("この対象の測定履歴はありません"),
    "nodeDelayHistory": MessageLookupByLibrary.simpleMessage("測定履歴 · 過去30分"),
    "nodeDelayInconclusive": MessageLookupByLibrary.simpleMessage("結果未確認"),
    "nodeDelayMedian": MessageLookupByLibrary.simpleMessage("中央値"),
    "nodeDelaySamples": MessageLookupByLibrary.simpleMessage("サンプル数"),
    "nodeDeleteDuplicates": MessageLookupByLibrary.simpleMessage("重複サーバーを削除"),
    "nodeDeleteNoChange": MessageLookupByLibrary.simpleMessage(
      "ノードは削除されませんでした（プロファイルは変更されていません）",
    ),
    "nodeDeleted": m87,
    "nodeDeletedCount": m88,
    "nodeDetailCancel": MessageLookupByLibrary.simpleMessage("キャンセル"),
    "nodeDetailClose": MessageLookupByLibrary.simpleMessage("閉じる"),
    "nodeDetailCopied": MessageLookupByLibrary.simpleMessage("クリップボードにコピーしました"),
    "nodeDetailCopyConfig": MessageLookupByLibrary.simpleMessage("設定をコピー"),
    "nodeDetailEdit": MessageLookupByLibrary.simpleMessage("編集"),
    "nodeDetailEditTitle": m89,
    "nodeDetailMissing": MessageLookupByLibrary.simpleMessage(
      "このノードの元設定が見つかりません（グループ由来か、購読更新で置き換えられた可能性）",
    ),
    "nodeDetailModified": MessageLookupByLibrary.simpleMessage("変更済み"),
    "nodeDetailRestore": MessageLookupByLibrary.simpleMessage("元の設定に戻す"),
    "nodeDetailRestored": MessageLookupByLibrary.simpleMessage(
      "元の設定に戻しました。コア再起動で反映されます",
    ),
    "nodeDetailSave": MessageLookupByLibrary.simpleMessage("保存"),
    "nodeDetailSaved": MessageLookupByLibrary.simpleMessage(
      "保存しました。コア再起動で反映されます",
    ),
    "nodeDuplicatesDelete": m90,
    "nodeDuplicatesFound": m91,
    "nodeDuplicatesNone": MessageLookupByLibrary.simpleMessage("重複サーバーはありません"),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("ノード除外"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage(
      "指定キーワードに一致するノードを除外",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|香港|🇭🇰",
    ),
    "nodeExport": MessageLookupByLibrary.simpleMessage("ノードを書き出す"),
    "nodeExportDone": MessageLookupByLibrary.simpleMessage("クリップボードにコピーしました"),
    "nodeExportEmpty": MessageLookupByLibrary.simpleMessage("選択されていません"),
    "nodeExportTitle": MessageLookupByLibrary.simpleMessage("書き出したリンク"),
    "nodeManagement": m92,
    "nodeName": MessageLookupByLibrary.simpleMessage("ノード名"),
    "nodeNameHint": m93,
    "nodeNameLabel": MessageLookupByLibrary.simpleMessage("ノード名"),
    "nodeNoMatches": MessageLookupByLibrary.simpleMessage("一致するノードがありません"),
    "nodeOnlyFailed": MessageLookupByLibrary.simpleMessage("失敗のみ"),
    "nodeProtocol": MessageLookupByLibrary.simpleMessage("ノードプロトコル"),
    "nodeProviderReadOnly": MessageLookupByLibrary.simpleMessage(
      "サブスクリプション元が管理するノードです。ここでは表示とエクスポートができます。編集や削除は配信元で行ってください。",
    ),
    "nodeQualityHistory": MessageLookupByLibrary.simpleMessage("ノード品質 · 7日間"),
    "nodeSearchHint": MessageLookupByLibrary.simpleMessage("名前またはサーバーを検索"),
    "nodeSelectAll": MessageLookupByLibrary.simpleMessage("すべて選択"),
    "nodeSortDefault": MessageLookupByLibrary.simpleMessage("既定の順序"),
    "nodeSortDelay": MessageLookupByLibrary.simpleMessage("遅延順"),
    "nodeSortName": MessageLookupByLibrary.simpleMessage("名前順"),
    "nodeSortProtocol": MessageLookupByLibrary.simpleMessage("プロトコル順"),
    "nodeStandaloneUnsupported": MessageLookupByLibrary.simpleMessage(
      "Core X は単独の ShadowTLS と Juicity に対応していません。ShadowTLS は対応ノード内で使用してください。インポートは行われませんでした。",
    ),
    "nodeTestAll": MessageLookupByLibrary.simpleMessage("すべてテスト"),
    "nodeTestCancel": MessageLookupByLibrary.simpleMessage("テストをキャンセル"),
    "nodeTestUnavailable": MessageLookupByLibrary.simpleMessage(
      "URL テストの前にこの購読を適用してください",
    ),
    "nodeTestingProgress": m94,
    "nodeUnsupportedLegacy": MessageLookupByLibrary.simpleMessage(
      "単独では非対応です。設定を修正するか、このノードを削除してください。",
    ),
    "nodeUpdateSubscription": MessageLookupByLibrary.simpleMessage("現在の購読を更新"),
    "none": MessageLookupByLibrary.simpleMessage("なし"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("非推奨"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage("選択できないプロキシグループです"),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("未解除"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage("高優先度"),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "現在の通知バーをフォアグラウンド高優先度に調整",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "高優先度の通知は、一部のカスタムOSでバックグラウンド維持の問題を緩和できます。現在VPNが正常に動作している場合は無効のままにすることをお勧めします。有効にしますか？",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("NTP時刻同期"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage("NTP時刻同期サービスを使用"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("更新間隔"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("ポート"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("サーバー"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("ステータス"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage("NTP時刻同期サービスを有効化"),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイルがありません。追加してください",
    ),
    "nullTip": m95,
    "numberTip": m96,
    "obfsModeLabel": MessageLookupByLibrary.simpleMessage("難読化モード"),
    "obfsNoneOff": MessageLookupByLibrary.simpleMessage("なし (オフ)"),
    "officialCommunity": MessageLookupByLibrary.simpleMessage("公式コミュニティ"),
    "oneColumn": MessageLookupByLibrary.simpleMessage("1列"),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("オンラインパネル"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("アイコンのみ"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage("サードパーティアプリのみ"),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage("プロキシ通信のみ統計"),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシ経由の通信量のみカウント",
    ),
    "open": MessageLookupByLibrary.simpleMessage("開く"),
    "openDashboard": MessageLookupByLibrary.simpleMessage("Zashboardを開く"),
    "openGateway": MessageLookupByLibrary.simpleMessage("ゲートウェイを開く"),
    "openSettings": MessageLookupByLibrary.simpleMessage("設定を開く"),
    "openSubscriptionWebsite": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションサイトを開く",
    ),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("組織 / ASN"),
    "optionalDashboardDescription": MessageLookupByLibrary.simpleMessage(
      "Webパネルを初めて開くときにダウンロードします。保存後はオフラインで利用できます。",
    ),
    "optionalMrsDescription": MessageLookupByLibrary.simpleMessage(
      "任意のオフラインルール。事前にダウンロードすると、接続なしでバンドル内のルールを使用できます。",
    ),
    "optionalResourceFailed": MessageLookupByLibrary.simpleMessage(
      "ダウンロードに失敗しました。接続を確認して再試行してください。",
    ),
    "optionalResourceReady": MessageLookupByLibrary.simpleMessage(
      "ダウンロード済み · オフライン利用可能",
    ),
    "options": MessageLookupByLibrary.simpleMessage("オプション"),
    "other": MessageLookupByLibrary.simpleMessage("その他"),
    "otherContributors": MessageLookupByLibrary.simpleMessage("その他の貢献者（ランダム順）"),
    "otherSettings": MessageLookupByLibrary.simpleMessage("拡張ツール"),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage("拡張ツールの設定を変更"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("アウトバウンドモード"),
    "override": MessageLookupByLibrary.simpleMessage("オーバーライド"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage("プロキシ関連設定のオーバーライド"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage("宛先アドレス上書き"),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "スニッフィング結果で宛先アドレスを置換",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("DNSオーバーライド"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル内のDNS設定を上書き",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "実験的機能オーバーライド",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル内の実験的設定を上書き",
    ),
    "overrideInvalidTip": MessageLookupByLibrary.simpleMessage(
      "スクリプトモードでは無効です",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("NTPオーバーライド"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル内のNTP設定を上書き",
    ),
    "overrideOriginRules": MessageLookupByLibrary.simpleMessage("元のルールを上書き"),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage("スニッファーオーバーライド"),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル内のスニッファー設定を上書き",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage("テストURL上書き"),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage("トンネルオーバーライド"),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイル内のトンネル設定を上書き",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "権限が拒否されました。アプリ一覧を取得できません。",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "インストール済みアプリ一覧を取得する権限が必要です。許可しますか？",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("パレット"),
    "parseNoValidNode": MessageLookupByLibrary.simpleMessage(
      "有効なプロキシ情報を認識できませんでした。形式を確認してください",
    ),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("IP直接接続の解析"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage("IP直接接続を解析"),
    "password": MessageLookupByLibrary.simpleMessage("パスワード"),
    "passwordAuth": MessageLookupByLibrary.simpleMessage("パスワード"),
    "passwordMismatch": MessageLookupByLibrary.simpleMessage("パスワードが一致しません"),
    "paste": MessageLookupByLibrary.simpleMessage("貼り付け"),
    "pasteFromClipboard": MessageLookupByLibrary.simpleMessage("クリップボードから貼り付け"),
    "peerPublicKey": MessageLookupByLibrary.simpleMessage("ピア公開鍵"),
    "pickerLatency": MessageLookupByLibrary.simpleMessage("遅延"),
    "pickerName": MessageLookupByLibrary.simpleMessage("名前"),
    "pickerNoDelay": MessageLookupByLibrary.simpleMessage(
      "遅延データなし。計測までは名前順で表示します",
    ),
    "pickerProbing": MessageLookupByLibrary.simpleMessage("遅延を計測中…"),
    "pickerSmart": MessageLookupByLibrary.simpleMessage("スマート"),
    "pin": MessageLookupByLibrary.simpleMessage("固定"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("WebDAVを連携してください"),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "最初にシステムプロキシをオフにしてください",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage(
      "最初にTUNモードをオフにしてください",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "スクリプト名を入力してください",
    ),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "管理者パスワードを入力してください",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage(
      "ファイルをアップロードしてください",
    ),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "有効なQRコード画像をアップロードしてください",
    ),
    "port": MessageLookupByLibrary.simpleMessage("ポート"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "重複しないポート番号を入力してください",
    ),
    "portFallback": MessageLookupByLibrary.simpleMessage("ポートの自動回避"),
    "portFallbackDesc": MessageLookupByLibrary.simpleMessage(
      "設定したポートが使用中のとき、別のポートを一時的に使用します",
    ),
    "portFallbackNotice": m97,
    "portFallbackNoticeSwitch": MessageLookupByLibrary.simpleMessage(
      "ポート回避時に通知",
    ),
    "portFallbackNoticeSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "ポートが使用中のため別のポートに切り替えたときに通知します",
    ),
    "portLabel": MessageLookupByLibrary.simpleMessage("ポート"),
    "portTip": m98,
    "powerSwitch": MessageLookupByLibrary.simpleMessage("電源スイッチ"),
    "preProxyOptionCustom": MessageLookupByLibrary.simpleMessage(
      "✏️ プリプロキシノード名を手動入力...",
    ),
    "preProxyOptionNone": MessageLookupByLibrary.simpleMessage(
      "なし (購読ノードに直接接続)",
    ),
    "preProxySectionDesc": MessageLookupByLibrary.simpleMessage(
      "トラフィックが購読ノードに入る前に、まずプリプロキシノードを経由して中継を貫通します。ブロックされたノードの救済に利用できます。",
    ),
    "preProxySectionTitle": MessageLookupByLibrary.simpleMessage("1. プリプロキシ"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage("DoHでHTTP/3を優先使用"),
    "preparingInstall": MessageLookupByLibrary.simpleMessage("インストーラーを準備中"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("キーを入力してください"),
    "preventDnsLeak": MessageLookupByLibrary.simpleMessage("DNS リークを防ぐ"),
    "preventDnsLeakDesc": MessageLookupByLibrary.simpleMessage(
      "DNS をトンネル内で解決し、ルーターや ISP のリゾルバを公開 DoH に置き換えます。",
    ),
    "preventWebRtcLeak": MessageLookupByLibrary.simpleMessage(
      "WebRTC 実IP漏洩を防止",
    ),
    "preventWebRtcLeakDesc": MessageLookupByLibrary.simpleMessage(
      "STUN/TURN プローブを遮断し、実際の公開IPの露出を完全に防ぎ、海外アカウント運用と越境ECの安全を守ります",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("プレビュー"),
    "privateIp": MessageLookupByLibrary.simpleMessage("プライベート / LAN IP アドレス"),
    "privateKey": MessageLookupByLibrary.simpleMessage("秘密鍵"),
    "processNamesHint": MessageLookupByLibrary.simpleMessage(
      "パッケージ名またはプロセス名を1行に1つ入力",
    ),
    "processNamesInvalid": MessageLookupByLibrary.simpleMessage(
      "カンマや制御文字を含めず、パッケージ名またはプロセス名を1行に1つ入力してください。",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("プロファイル"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage("プロファイルとルール"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("有効な時間を指定してください"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("更新間隔を入力してください"),
    "profileChainChoose": MessageLookupByLibrary.simpleMessage("ノードを選択"),
    "profileChainDeferredNode": MessageLookupByLibrary.simpleMessage(
      "動的構成：適用時に検証",
    ),
    "profileChainDialogTitle": m99,
    "profileChainDisabledHint": MessageLookupByLibrary.simpleMessage(
      "選択は保持されます。チェーンは有効になりません",
    ),
    "profileChainDraftPreview": MessageLookupByLibrary.simpleMessage("経路の下書き"),
    "profileChainEditorTitle": MessageLookupByLibrary.simpleMessage(
      "プロキシチェーン設定",
    ),
    "profileChainEmpty": MessageLookupByLibrary.simpleMessage(
      "このプロファイルにノードがありません。設定を確認してください。",
    ),
    "profileChainEnableHint": MessageLookupByLibrary.simpleMessage(
      "選択した入口と出口を使用",
    ),
    "profileChainEnableTitle": MessageLookupByLibrary.simpleMessage(
      "このプロファイルのチェーンを有効にする",
    ),
    "profileChainGlobalOverride": MessageLookupByLibrary.simpleMessage(
      "全体のチェーンが有効です。このプロファイルの設定は保持されます",
    ),
    "profileChainInactive": MessageLookupByLibrary.simpleMessage("オフ"),
    "profileChainInvalidPath": MessageLookupByLibrary.simpleMessage(
      "経路の参照が競合しています。選択したノードを確認してください。",
    ),
    "profileChainLandingRole": MessageLookupByLibrary.simpleMessage("出口プロキシ"),
    "profileChainLoading": MessageLookupByLibrary.simpleMessage(
      "プロファイルのノードを読み込み中…",
    ),
    "profileChainMissingNode": MessageLookupByLibrary.simpleMessage(
      "このノードはプロファイルに存在しません。選び直してください。",
    ),
    "profileChainPolicy": MessageLookupByLibrary.simpleMessage("ポリシーグループ"),
    "profileChainPreRole": MessageLookupByLibrary.simpleMessage("入口プロキシ"),
    "profileChainProxies": MessageLookupByLibrary.simpleMessage("前置と着地プロキシ"),
    "profileChainSaved": MessageLookupByLibrary.simpleMessage(
      "プリプロキシとランディングプロキシの設定を保存しました",
    ),
    "profileChainSaving": MessageLookupByLibrary.simpleMessage("保存して適用中…"),
    "profileChainUnsaved": MessageLookupByLibrary.simpleMessage("未保存"),
    "profileChainWarpEntry": MessageLookupByLibrary.simpleMessage("WARP 入口"),
    "profileChainWarpExit": MessageLookupByLibrary.simpleMessage("WARP 出口"),
    "profileChainWarpMissing": MessageLookupByLibrary.simpleMessage(
      "先に WARP キーを設定してください",
    ),
    "profileDragSort": MessageLookupByLibrary.simpleMessage("カードをドラッグして並べ替え"),
    "profileDragSortHint": MessageLookupByLibrary.simpleMessage(
      "カードを長押しして移動します。変更は自動保存されます。",
    ),
    "profileFallbackFailed": MessageLookupByLibrary.simpleMessage(
      "以前の設定も復元できませんでした",
    ),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "プロファイルが変更されました。自動更新をオフにしますか？",
    ),
    "profileImportFailed": m100,
    "profileManageNodes": MessageLookupByLibrary.simpleMessage("ノード管理 / ノード追加"),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "設定名を入力してください",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "プロファイルの解析エラー",
    ),
    "profileSkipCertVerifyHint": MessageLookupByLibrary.simpleMessage(
      "このサブスクリプションのダウンロードにのみ適用します。接続の安全性が低下します。",
    ),
    "profileSortDone": MessageLookupByLibrary.simpleMessage("完了"),
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "有効なURLを入力してください",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "設定URLを入力してください",
    ),
    "profileUserAgent": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションの User-Agent",
    ),
    "profileUserAgentHint": MessageLookupByLibrary.simpleMessage("既定（Fluxora）"),
    "profileUserAgentInvalid": MessageLookupByLibrary.simpleMessage(
      "印字可能な ASCII 文字を1行で入力してください。",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("プロファイル"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("プロファイル並び替え"),
    "progress": MessageLookupByLibrary.simpleMessage("プロセス"),
    "project": MessageLookupByLibrary.simpleMessage("プロジェクト"),
    "protocol": MessageLookupByLibrary.simpleMessage("プロキシプロトコル"),
    "providerImportInterrupted": MessageLookupByLibrary.simpleMessage(
      "読み込みが中断されました。元のファイルはアプリのデータフォルダーの .provider-recovery にあります。プロファイルを再読み込みし、プロバイダーを確認してください。",
    ),
    "providerImportUnsupported": MessageLookupByLibrary.simpleMessage(
      "検証できるテキスト形式のプロバイダーのみ読み込めます。元のファイルは変更していません。",
    ),
    "providerImportUnverified": MessageLookupByLibrary.simpleMessage(
      "更新を確認できません。プロファイルを再読み込みしてプロバイダーを確認してください。",
    ),
    "providers": MessageLookupByLibrary.simpleMessage("プロバイダー"),
    "provinceAndCity": MessageLookupByLibrary.simpleMessage("都道府県 / 都市"),
    "proxies": MessageLookupByLibrary.simpleMessage("プロキシ"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("プロキシノード"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("プロキシ設定"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("プロキシチェーン"),
    "proxyCheckAuthNotRequired": MessageLookupByLibrary.simpleMessage(
      "認証：不要。パスワードは未検証です",
    ),
    "proxyCheckAuthRejected": MessageLookupByLibrary.simpleMessage(
      "認証：拒否されました",
    ),
    "proxyCheckAuthUnknown": MessageLookupByLibrary.simpleMessage("認証：未検証"),
    "proxyCheckAuthVerified": MessageLookupByLibrary.simpleMessage(
      "認証：認証情報が受理されました",
    ),
    "proxyCheckCurrentRoute": MessageLookupByLibrary.simpleMessage("現在の接続"),
    "proxyCheckCurrentRouteHint": MessageLookupByLibrary.simpleMessage(
      "実行中のルールでこのプロキシに接続し、認証情報と HTTPS 出口を検証します。設定した全ホップの検査ではありません。",
    ),
    "proxyCheckDirect": MessageLookupByLibrary.simpleMessage("直接接続"),
    "proxyCheckDirectHint": MessageLookupByLibrary.simpleMessage(
      "入口ノードを使わず、認証情報と HTTPS 出口を直接検証します。",
    ),
    "proxyCheckExit": MessageLookupByLibrary.simpleMessage("出口 IP"),
    "proxyCheckInvalidAddress": MessageLookupByLibrary.simpleMessage(
      "有効なサーバーとポート（1～65535）を入力してください。",
    ),
    "proxyCheckResidentialUnknown": MessageLookupByLibrary.simpleMessage(
      "住宅回線の判定：IP 情報源では未確認",
    ),
    "proxyCheckStartService": MessageLookupByLibrary.simpleMessage(
      "現在の接続で検査する前にサービスを開始してください。",
    ),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("プロキシグループ"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("プロキシグループ"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("プロキシ用DNS"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシノードのドメイン解決に使用",
    ),
    "proxyPort": MessageLookupByLibrary.simpleMessage("プロキシポート"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage("Clashのリスニングポート設定"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("プロキシプロバイダー"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage("プロキシセット"),
    "pskKey": MessageLookupByLibrary.simpleMessage("PSK 事前共有鍵"),
    "pulse": MessageLookupByLibrary.simpleMessage("パルス"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("ピュアブラックモード"),
    "qrcode": MessageLookupByLibrary.simpleMessage("QRコード"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage("QRコードをスキャンして設定を取得"),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage("QUIC ECN無効化"),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "QUICのECN（Explicit Congestion Notification）を無効化",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage("QUIC GSO無効化"),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "QUICのGSO（Generic Segmentation Offload）を無効化",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage("QUICポート解析"),
    "quickControlApplication": MessageLookupByLibrary.simpleMessage(
      "Fluxora を開く",
    ),
    "quickControlCancelStart": MessageLookupByLibrary.simpleMessage("接続をキャンセル"),
    "quickControlConfirmStop": MessageLookupByLibrary.simpleMessage("停止前に確認"),
    "quickControlDiagnostics": MessageLookupByLibrary.simpleMessage("接続診断"),
    "quickControlInApp": MessageLookupByLibrary.simpleMessage(
      "このプラットフォームでは Fluxora 内で開きます。",
    ),
    "quickControlLegacyClick": MessageLookupByLibrary.simpleMessage("現在の動作を維持"),
    "quickControlLinuxMenu": MessageLookupByLibrary.simpleMessage(
      "トレイのクリック動作はデスクトップ環境が管理します。メニューまたはこのページからクイック操作を開いてください。",
    ),
    "quickControlMenu": MessageLookupByLibrary.simpleMessage("システムメニュー"),
    "quickControlMoreNodes": MessageLookupByLibrary.simpleMessage("他のノード…"),
    "quickControlProxyUnavailable": MessageLookupByLibrary.simpleMessage(
      "このプラットフォームではシステムプロキシを切り替えられません。",
    ),
    "quickControlRestore": MessageLookupByLibrary.simpleMessage(
      "クイック操作の設定をリセット",
    ),
    "quickControlSettings": MessageLookupByLibrary.simpleMessage("クイック操作の設定"),
    "quickControlShowDiagnostics": MessageLookupByLibrary.simpleMessage(
      "接続診断を表示",
    ),
    "quickControlShowMode": MessageLookupByLibrary.simpleMessage("プロキシモードを表示"),
    "quickControlShowNode": MessageLookupByLibrary.simpleMessage("ノード切り替えを表示"),
    "quickControlShowProxy": MessageLookupByLibrary.simpleMessage(
      "システムプロキシを表示",
    ),
    "quickControlShowSpeed": MessageLookupByLibrary.simpleMessage(
      "リアルタイム通信量を表示",
    ),
    "quickControlShowTun": MessageLookupByLibrary.simpleMessage("TUN スイッチを表示"),
    "quickControlStopQuestion": MessageLookupByLibrary.simpleMessage(
      "現在の接続を停止しますか？",
    ),
    "quickControlTileLongPress": MessageLookupByLibrary.simpleMessage(
      "タイルの長押しでクイック操作を開く",
    ),
    "quickControlTileLongPressDescription":
        MessageLookupByLibrary.simpleMessage("オフの場合は Fluxora を開きます。"),
    "quickControlTitle": MessageLookupByLibrary.simpleMessage("クイック操作"),
    "quickControlUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "システムが変更を確認していません。接続の詳細を確認してください。",
    ),
    "quickControlUnknown": MessageLookupByLibrary.simpleMessage("未確認"),
    "quickImport": MessageLookupByLibrary.simpleMessage("スマート一括インポート"),
    "quickImportDesc": MessageLookupByLibrary.simpleMessage(
      "IP:ポート:ユーザー名:パスワード、リンクなどの形式をワンクリックでインポート",
    ),
    "quickResponse": MessageLookupByLibrary.simpleMessage("高速レスポンス"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "ネットワーク変更時に接続を自動切断",
    ),
    "quickSwitch": MessageLookupByLibrary.simpleMessage("クイック切替"),
    "r28AccessType": MessageLookupByLibrary.simpleMessage("報告されたネットワーク種別"),
    "r28After": MessageLookupByLibrary.simpleMessage("変更後"),
    "r28Background": MessageLookupByLibrary.simpleMessage("バックグラウンド"),
    "r28Before": MessageLookupByLibrary.simpleMessage("変更前"),
    "r28Bluetooth": MessageLookupByLibrary.simpleMessage("Bluetooth"),
    "r28Caution": MessageLookupByLibrary.simpleMessage(
      "ネットワーク種別だけでは、インターネット接続やVPN経由の通信を確認できません。",
    ),
    "r28Checks": MessageLookupByLibrary.simpleMessage("確認できる既存の項目"),
    "r28ClearConfirm": MessageLookupByLibrary.simpleMessage(
      "このアプリセッションのネットワークイベント履歴を消去しますか？",
    ),
    "r28Concurrent": MessageLookupByLibrary.simpleMessage("同じ時間帯の変化"),
    "r28ConfigChange": MessageLookupByLibrary.simpleMessage("設定世代が変化"),
    "r28ConnectionChange": MessageLookupByLibrary.simpleMessage("接続チェックが変化"),
    "r28Correlation": MessageLookupByLibrary.simpleMessage("証拠の関連"),
    "r28Detached": MessageLookupByLibrary.simpleMessage("切り離し"),
    "r28DirectlyObserved": MessageLookupByLibrary.simpleMessage("直接観測"),
    "r28DnsChange": MessageLookupByLibrary.simpleMessage("DNSの状態が変化"),
    "r28DnsFailure": MessageLookupByLibrary.simpleMessage("プライベートDNSの更新に失敗"),
    "r28Empty": MessageLookupByLibrary.simpleMessage("このセッションで記録された変化はありません。"),
    "r28Ethernet": MessageLookupByLibrary.simpleMessage("イーサネット"),
    "r28EvidenceLevel": MessageLookupByLibrary.simpleMessage("証拠レベル"),
    "r28EvidenceSource": MessageLookupByLibrary.simpleMessage("証拠の取得元"),
    "r28Facts": MessageLookupByLibrary.simpleMessage("確認できた事実"),
    "r28FilterAll": MessageLookupByLibrary.simpleMessage("すべて"),
    "r28FilterDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "r28FilterFailures": MessageLookupByLibrary.simpleMessage("失敗"),
    "r28FilterNetwork": MessageLookupByLibrary.simpleMessage("ネットワーク"),
    "r28FilterRecovery": MessageLookupByLibrary.simpleMessage("復旧"),
    "r28FilterTunnel": MessageLookupByLibrary.simpleMessage("VPN / トンネル"),
    "r28Foreground": MessageLookupByLibrary.simpleMessage("フォアグラウンド"),
    "r28Hidden": MessageLookupByLibrary.simpleMessage("非表示"),
    "r28HistoryLimit": MessageLookupByLibrary.simpleMessage(
      "セッション内のみ · 最大200件",
    ),
    "r28Inactive": MessageLookupByLibrary.simpleMessage("非アクティブ"),
    "r28Inconclusive": MessageLookupByLibrary.simpleMessage("判定不能"),
    "r28Initial": MessageLookupByLibrary.simpleMessage("初回の観測"),
    "r28LifecycleChange": MessageLookupByLibrary.simpleMessage("アプリの状態が変化"),
    "r28Missing": MessageLookupByLibrary.simpleMessage("不足している証拠"),
    "r28Mobile": MessageLookupByLibrary.simpleMessage("モバイルネットワーク"),
    "r28NetworkChange": MessageLookupByLibrary.simpleMessage("ネットワーク接続が変化"),
    "r28NetworkTypes": MessageLookupByLibrary.simpleMessage("ネットワーク種別"),
    "r28NoCause": MessageLookupByLibrary.simpleMessage("時間的な一致だけでは原因を証明できません。"),
    "r28NoNetwork": MessageLookupByLibrary.simpleMessage("ネットワークなし"),
    "r28NoProbe": MessageLookupByLibrary.simpleMessage("追加のネットワークチェックは開始しません。"),
    "r28NodeTest": MessageLookupByLibrary.simpleMessage("ノードチェックを記録"),
    "r28NotComparable": MessageLookupByLibrary.simpleMessage(
      "比較できません。証拠がない、古い、または別のネットワーク世代のデータです。",
    ),
    "r28NotMeasured": MessageLookupByLibrary.simpleMessage("未観測"),
    "r28OtherNetwork": MessageLookupByLibrary.simpleMessage("その他のネットワーク"),
    "r28Overview": MessageLookupByLibrary.simpleMessage("現在の環境"),
    "r28Possible": MessageLookupByLibrary.simpleMessage("関連の可能性"),
    "r28Record": MessageLookupByLibrary.simpleMessage("セッションイベントを記録"),
    "r28RecordOff": MessageLookupByLibrary.simpleMessage("イベント記録はオフです。"),
    "r28SafeReport": MessageLookupByLibrary.simpleMessage(
      "レポートにはイベント種別と安全な状態コードのみが含まれます。ネットワーク識別子、アドレス、ホスト名、元のエラーは含まれません。",
    ),
    "r28ServiceChange": MessageLookupByLibrary.simpleMessage("サービスの状態が変化"),
    "r28SessionChange": MessageLookupByLibrary.simpleMessage("実行セッションが変更されました"),
    "r28SourceAndroid": MessageLookupByLibrary.simpleMessage(
      "Android VPN コールバック",
    ),
    "r28SourceClient": MessageLookupByLibrary.simpleMessage("Fluxora クライアント"),
    "r28SourceConnectivity": MessageLookupByLibrary.simpleMessage("システム接続状態"),
    "r28SourceCore": MessageLookupByLibrary.simpleMessage("Core の状態"),
    "r28SourceDetection": MessageLookupByLibrary.simpleMessage("既存のネットワーク検査"),
    "r28SystemReported": MessageLookupByLibrary.simpleMessage("システムから報告"),
    "r28TimedOut": MessageLookupByLibrary.simpleMessage("タイムアウト"),
    "r28Timeline": MessageLookupByLibrary.simpleMessage("最近の変化"),
    "r28Title": MessageLookupByLibrary.simpleMessage("ネットワーク環境"),
    "r28TunnelChange": MessageLookupByLibrary.simpleMessage("VPNまたはトンネルの状態が変化"),
    "r28Uncertain": MessageLookupByLibrary.simpleMessage("不確か"),
    "r28Unknown": MessageLookupByLibrary.simpleMessage("不明"),
    "r28UnknownNetwork": MessageLookupByLibrary.simpleMessage("不明なネットワーク"),
    "r28Vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "r28Wifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("レインボー"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("リアルタイム速度"),
    "realityPublicKey": MessageLookupByLibrary.simpleMessage("REALITY 公開鍵"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("回収可能"),
    "recovery": MessageLookupByLibrary.simpleMessage("復元"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("すべてのデータを復元"),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage("プロファイルのみ復元"),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage("復元戦略"),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage("互換"),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage("上書き"),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage("復元成功"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redirポート"),
    "redo": MessageLookupByLibrary.simpleMessage("やり直し"),
    "refresh": MessageLookupByLibrary.simpleMessage("更新"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage("アプリ一覧を更新"),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "アプリ一覧を更新しますか？",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("正規表現"),
    "relativeDaysAgo": m101,
    "relativeHoursAgo": m102,
    "relativeMinutesAgo": m103,
    "relativeMonthsAgo": m104,
    "relativeYearsAgo": m105,
    "remote": MessageLookupByLibrary.simpleMessage("リモート"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAVへデータをバックアップ",
    ),
    "remoteDestination": MessageLookupByLibrary.simpleMessage("リモート宛先"),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAVからデータを復元",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("削除"),
    "rename": MessageLookupByLibrary.simpleMessage("名前変更"),
    "replace": MessageLookupByLibrary.simpleMessage("置換"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("すべて置換"),
    "request": MessageLookupByLibrary.simpleMessage("リクエスト"),
    "requests": MessageLookupByLibrary.simpleMessage("リクエスト"),
    "requestsDesc": MessageLookupByLibrary.simpleMessage("最近の通信リクエスト履歴を表示"),
    "reset": MessageLookupByLibrary.simpleMessage("リセット"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage("アイコンキャッシュをリセット"),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "ローカルのアイコンキャッシュをリセットしますか？アプリがリモートリンクから自動的に再取得するため、この操作は安全です。",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("本当にリセットしますか？"),
    "resources": MessageLookupByLibrary.simpleMessage("リソース"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage("外部リソース情報"),
    "respectRules": MessageLookupByLibrary.simpleMessage("ルールに従う"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS接続でRules設定を適用",
    ),
    "restart": MessageLookupByLibrary.simpleMessage("再起動"),
    "restartApp": MessageLookupByLibrary.simpleMessage("アプリ再起動"),
    "restartCore": MessageLookupByLibrary.simpleMessage("コアを再起動"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage("カーネルを手動で再起動しますか？"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "コアを再起動しますか？使用中の接続は一時的に切断されます。",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("カーネル再起動"),
    "restartTip": MessageLookupByLibrary.simpleMessage("TUNの再起動後に有効化されます"),
    "restore": MessageLookupByLibrary.simpleMessage("元に戻す"),
    "retest": MessageLookupByLibrary.simpleMessage("再チェック"),
    "retry": MessageLookupByLibrary.simpleMessage("再試行"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("右クリック"),
    "roleEntry": MessageLookupByLibrary.simpleMessage("入口ノード"),
    "roleExit": MessageLookupByLibrary.simpleMessage("出口ノード"),
    "roleRelay": MessageLookupByLibrary.simpleMessage("中継ノード"),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("ローテーション"),
    "rule": MessageLookupByLibrary.simpleMessage("ルール"),
    "ruleConflict": MessageLookupByLibrary.simpleMessage("重複、無効、または先行ルールに一致"),
    "ruleContextChanged": MessageLookupByLibrary.simpleMessage(
      "有効な設定を確認できません。接続を開き直すか上書きを確認してください。",
    ),
    "ruleExactHint": MessageLookupByLibrary.simpleMessage(
      "この対象のみ。先行ルールが優先される場合があります。適用後は新規接続で確認してください。",
    ),
    "ruleFirst": MessageLookupByLibrary.simpleMessage("ローカルルールの先頭"),
    "ruleFromConnection": MessageLookupByLibrary.simpleMessage("完全一致ルールを作成"),
    "ruleHitsUnavailable": MessageLookupByLibrary.simpleMessage(
      "ルールを特定できないか集計なし",
    ),
    "ruleLast": MessageLookupByLibrary.simpleMessage("ローカルルールの末尾"),
    "ruleName": MessageLookupByLibrary.simpleMessage("ルール名"),
    "ruleNoReceipt": MessageLookupByLibrary.simpleMessage(
      "適用構成は未確認です。現在のプロファイルのみ確認できます。",
    ),
    "ruleObservedExact": MessageLookupByLibrary.simpleMessage(
      "新しい接続のルールとグループが一致",
    ),
    "ruleProviderWarningsTitle": MessageLookupByLibrary.simpleMessage(
      "一部のルールセットが読み込まれませんでした",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("ルールプロバイダー"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage("ルールセット"),
    "ruleScriptOwner": MessageLookupByLibrary.simpleMessage(
      "スクリプトまたは統合の上書きを先に確認してください。",
    ),
    "ruleStatsRead": MessageLookupByLibrary.simpleMessage("現在の構成のヒット数を取得"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("ルールターゲット"),
    "rulesCount": MessageLookupByLibrary.simpleMessage("ルーティング規則"),
    "runTime": MessageLookupByLibrary.simpleMessage("稼働時間"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("ランタイム設定"),
    "runtimeHopDelay": MessageLookupByLibrary.simpleMessage("ノード測定"),
    "runtimeIpDelay": MessageLookupByLibrary.simpleMessage("IP 照会時間"),
    "runtimeRoutePending": MessageLookupByLibrary.simpleMessage("経路は未確認です"),
    "safeReport": MessageLookupByLibrary.simpleMessage("診断の概要"),
    "save": MessageLookupByLibrary.simpleMessage("保存"),
    "saveAndApply": MessageLookupByLibrary.simpleMessage("保存して適用"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("変更を保存しますか？"),
    "saveNode": MessageLookupByLibrary.simpleMessage("ノードを保存"),
    "saveTip": MessageLookupByLibrary.simpleMessage("保存してもよろしいですか？"),
    "scenarioAi": MessageLookupByLibrary.simpleMessage("AI サービス"),
    "scenarioEcommerce": MessageLookupByLibrary.simpleMessage("越境 EC"),
    "scenarioEmail": MessageLookupByLibrary.simpleMessage("メール送信"),
    "scenarioGaming": MessageLookupByLibrary.simpleMessage("ゲーム"),
    "scenarioSocial": MessageLookupByLibrary.simpleMessage("SNS 登録"),
    "scenarioStreaming": MessageLookupByLibrary.simpleMessage("動画配信"),
    "script": MessageLookupByLibrary.simpleMessage("スクリプト"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage("グローバルオーバーライドスクリプト設定"),
    "scriptSyncRejected": MessageLookupByLibrary.simpleMessage(
      "有効なスクリプトを受信できず、元のスクリプトを保持しました。",
    ),
    "scriptUrlNotAScript": MessageLookupByLibrary.simpleMessage(
      "このリンクはスクリプトファイルではなく Web ページを返しました。GitHub では Raw リンクを使用してください。",
    ),
    "search": MessageLookupByLibrary.simpleMessage("検索"),
    "seconds": MessageLookupByLibrary.simpleMessage("秒"),
    "secretCopied": MessageLookupByLibrary.simpleMessage(
      "パスワードをクリップボードにコピーしました",
    ),
    "securityLabel": MessageLookupByLibrary.simpleMessage("セキュリティ/TLS"),
    "securityNonePlain": MessageLookupByLibrary.simpleMessage("なし (平文)"),
    "selectAll": MessageLookupByLibrary.simpleMessage("すべて選択"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage(
      "バックアップバージョンの選択",
    ),
    "selected": MessageLookupByLibrary.simpleMessage("選択済み"),
    "selectedCountTitle": m106,
    "serverAddress": MessageLookupByLibrary.simpleMessage("サーバーアドレス"),
    "serverAddressHint": MessageLookupByLibrary.simpleMessage("IP またはドメイン"),
    "serverAddressLabel": MessageLookupByLibrary.simpleMessage("サーバーアドレス"),
    "serverAddressRequired": MessageLookupByLibrary.simpleMessage(
      "サーバーアドレスを入力してください",
    ),
    "serviceReady": MessageLookupByLibrary.simpleMessage("サービス準備完了"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("サービス稼働中"),
    "setSubscriptionWebsite": MessageLookupByLibrary.simpleMessage(
      "クイックリンクを設定",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("設定"),
    "show": MessageLookupByLibrary.simpleMessage("表示"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage("非表示項目を表示"),
    "showMenu": MessageLookupByLibrary.simpleMessage("メニューを開く"),
    "showPanel": MessageLookupByLibrary.simpleMessage("ウィンドウを表示"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage("単独スイッチ表示"),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "ホーム画面に独立したON/OFFボタンを表示",
    ),
    "shrink": MessageLookupByLibrary.simpleMessage("コンパクト"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("サイレント起動"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "画面を表示せずバックグラウンドで起動",
    ),
    "size": MessageLookupByLibrary.simpleMessage("サイズ"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage("証明書の検証をスキップ"),
    "skipCertVerifyDesc": MessageLookupByLibrary.simpleMessage(
      "自己署名証明書や TLS ハンドシェイクのエラーを解決します",
    ),
    "skipDomain": MessageLookupByLibrary.simpleMessage("除外ドメイン"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage("除外宛先IP"),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage("ローカル認証をスキップ"),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage(
      "ローカル端末からの認証なしアクセスを許可",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("除外送信元IP"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("スマート自動停止"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage(
      "指定ネットワーク接続時にプロキシを停止",
    ),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "スマート自動停止サービス稼働中",
    ),
    "smartCheckFailed": m107,
    "smartCheckNow": MessageLookupByLibrary.simpleMessage("今すぐチェック"),
    "smartChecking": MessageLookupByLibrary.simpleMessage("チェック中…"),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("遅延起動"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "ネットワーク接続完了後に起動",
    ),
    "smartNeedCurrent": MessageLookupByLibrary.simpleMessage(
      "このノードを現在の経路に設定してからチェックしてください",
    ),
    "smartNoData": MessageLookupByLibrary.simpleMessage("データなし"),
    "smartNoScore": MessageLookupByLibrary.simpleMessage("スコアなし"),
    "smartRecheck": MessageLookupByLibrary.simpleMessage("再チェック"),
    "smartSetAsCurrent": MessageLookupByLibrary.simpleMessage(
      "現在の経路に設定してからチェック",
    ),
    "smartSuspect": MessageLookupByLibrary.simpleMessage("利用不可の疑い"),
    "snellVersion": MessageLookupByLibrary.simpleMessage("Snell バージョン"),
    "sniHint": MessageLookupByLibrary.simpleMessage("空欄の場合はサーバーアドレスと同じになります"),
    "sniLabel": MessageLookupByLibrary.simpleMessage(
      "SNI (ServerName / 偽装ドメイン)",
    ),
    "sniffer": MessageLookupByLibrary.simpleMessage("スニッファー"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage("1行に1アドレス"),
    "snifferDesc": MessageLookupByLibrary.simpleMessage("ドメインスニッフィングの設定変更"),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage("1行に1ドメイン"),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("ポート"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "例: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("ステータス"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage(
      "スニッフィングサービスを有効化",
    ),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socksポート"),
    "sort": MessageLookupByLibrary.simpleMessage("並び替え"),
    "source": MessageLookupByLibrary.simpleMessage("送信元"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("送信元IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("特殊プロキシ"),
    "specialRules": MessageLookupByLibrary.simpleMessage("特殊ルール"),
    "specificDialerProxy": MessageLookupByLibrary.simpleMessage("専用の入口ノードを指定"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("スピンライン"),
    "stCopied": MessageLookupByLibrary.simpleMessage("コピーしました"),
    "stCopy": MessageLookupByLibrary.simpleMessage("コピー"),
    "stJitter": MessageLookupByLibrary.simpleMessage("ジッター"),
    "stLatency": MessageLookupByLibrary.simpleMessage("遅延"),
    "stPhaseDone": MessageLookupByLibrary.simpleMessage("測定完了"),
    "stPhaseDownload": MessageLookupByLibrary.simpleMessage("下りを測定中..."),
    "stPhaseFailed": MessageLookupByLibrary.simpleMessage("測定失敗"),
    "stPhaseLatency": MessageLookupByLibrary.simpleMessage("遅延を測定中..."),
    "stPhaseUpload": MessageLookupByLibrary.simpleMessage("上りを測定中..."),
    "stackMode": MessageLookupByLibrary.simpleMessage("スタックモード"),
    "standard": MessageLookupByLibrary.simpleMessage("標準"),
    "start": MessageLookupByLibrary.simpleMessage("開始"),
    "startTest": MessageLookupByLibrary.simpleMessage("レイテンシテスト"),
    "startVpn": MessageLookupByLibrary.simpleMessage("起動中..."),
    "status": MessageLookupByLibrary.simpleMessage("ステータス"),
    "statusDesc": MessageLookupByLibrary.simpleMessage("オフにするとシステムDNSを使用します"),
    "stillUsingProfile": m108,
    "stop": MessageLookupByLibrary.simpleMessage("停止"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("停止中..."),
    "storeFix": MessageLookupByLibrary.simpleMessage("ストア修復"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "Google Playストアのダウンロード問題を修復",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage("厳格ルーティング"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "TUNの厳格ルーティングモードを使用",
    ),
    "style": MessageLookupByLibrary.simpleMessage("スタイル"),
    "subRule": MessageLookupByLibrary.simpleMessage("サブルーール"),
    "submit": MessageLookupByLibrary.simpleMessage("送信"),
    "subscriptionWebsite": MessageLookupByLibrary.simpleMessage("サブスクリプションサイト"),
    "subscriptionWebsiteFromSubscription": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションから",
    ),
    "subscriptionWebsiteHelp": MessageLookupByLibrary.simpleMessage(
      "システムのブラウザで開きます。Fluxora はページの内容を読み取りません。",
    ),
    "subscriptionWebsiteInvalid": MessageLookupByLibrary.simpleMessage(
      "有効な http/https URL を入力してください",
    ),
    "subscriptionWebsiteLabel": MessageLookupByLibrary.simpleMessage("表示名（任意）"),
    "subscriptionWebsiteLabelHint": MessageLookupByLibrary.simpleMessage(
      "公式サイト / 更新",
    ),
    "subscriptionWebsiteManual": MessageLookupByLibrary.simpleMessage("手動設定"),
    "subscriptionWebsiteOpenFailed": MessageLookupByLibrary.simpleMessage(
      "ブラウザを開けませんでした",
    ),
    "subscriptionWebsiteSuggested": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションのドメインを使用",
    ),
    "subscriptionWebsiteTrustDesc": MessageLookupByLibrary.simpleMessage(
      "このリンクはサブスクリプションから提供されています。ドメインを確認してから開いてください。",
    ),
    "subscriptionWebsiteTrustRemember": MessageLookupByLibrary.simpleMessage(
      "このサイトでは今後確認しない",
    ),
    "subscriptionWebsiteTrustTitle": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションサイトを開きますか？",
    ),
    "subscriptionWebsiteUrl": MessageLookupByLibrary.simpleMessage("クイックリンク"),
    "success": MessageLookupByLibrary.simpleMessage("成功"),
    "switchCard": MessageLookupByLibrary.simpleMessage("切り替えパネル"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("スイッチ"),
    "switchProfileFailed": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションの切り替えに失敗",
    ),
    "switchProxy": MessageLookupByLibrary.simpleMessage("切り替え"),
    "switchToDomesticIp": MessageLookupByLibrary.simpleMessage("国内IPを取得"),
    "sync": MessageLookupByLibrary.simpleMessage("同期"),
    "syncAll": MessageLookupByLibrary.simpleMessage("すべて同期"),
    "syncAllSucceeded": m109,
    "syncCompletedWithSkips": MessageLookupByLibrary.simpleMessage(
      "一部のサブスクリプションをスキップして同期が完了しました",
    ),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage(
      "アニメーションを他のページに同期",
    ),
    "syncFailed": MessageLookupByLibrary.simpleMessage("同期失敗"),
    "syncIssueAuth": MessageLookupByLibrary.simpleMessage(
      "サーバーが認証またはアクセス権を拒否しました",
    ),
    "syncIssueFormat": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションの応答または設定が無効です",
    ),
    "syncIssueIo": MessageLookupByLibrary.simpleMessage("ファイルを読み書きできません"),
    "syncIssueNetwork": MessageLookupByLibrary.simpleMessage("接続に失敗しました"),
    "syncIssueRateLimited": MessageLookupByLibrary.simpleMessage(
      "サーバーのリクエスト上限に達しました",
    ),
    "syncIssueServer": MessageLookupByLibrary.simpleMessage("サーバーエラー"),
    "syncIssueTimeout": MessageLookupByLibrary.simpleMessage(
      "リクエストがタイムアウトしました",
    ),
    "syncIssueTls": MessageLookupByLibrary.simpleMessage("TLS または証明書のエラー"),
    "syncIssueUnknown": MessageLookupByLibrary.simpleMessage(
      "このサブスクリプションを同期できませんでした",
    ),
    "syncItemLabel": m110,
    "syncNotApplied": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションファイルを更新しても、実行中の設定に適用されたとは限りません。",
    ),
    "syncNothingToUpdate": MessageLookupByLibrary.simpleMessage(
      "更新が必要なサブスクリプションはありません",
    ),
    "syncProgress": m111,
    "syncProgressTitle": MessageLookupByLibrary.simpleMessage("サブスクリプションを同期中"),
    "syncResultTitle": MessageLookupByLibrary.simpleMessage("サブスクリプションの同期"),
    "syncRetryFailed": MessageLookupByLibrary.simpleMessage("失敗した項目のみ再試行"),
    "syncSensitiveLabel": MessageLookupByLibrary.simpleMessage("非公開のサブスクリプション"),
    "syncShared": MessageLookupByLibrary.simpleMessage("既存の同期タスクを共有"),
    "syncSkippedBusy": MessageLookupByLibrary.simpleMessage(
      "別の更新が進行中のため、結果を取得できません",
    ),
    "syncSkippedLocal": MessageLookupByLibrary.simpleMessage(
      "ローカル設定のためリモート更新は不要です",
    ),
    "syncSourceChanged": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションの取得元が変更されました。同期をやり直してください",
    ),
    "syncSourceRemoved": MessageLookupByLibrary.simpleMessage(
      "サブスクリプションは削除されました",
    ),
    "syncSummary": m112,
    "syncUpdated": MessageLookupByLibrary.simpleMessage("サブスクリプションファイルを更新しました"),
    "system": MessageLookupByLibrary.simpleMessage("システム"),
    "systemApp": MessageLookupByLibrary.simpleMessage("システムアプリ"),
    "systemDns": MessageLookupByLibrary.simpleMessage("システム DNS"),
    "systemFont": MessageLookupByLibrary.simpleMessage("システムフォント"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("システムプロキシ"),
    "systemProxyActualOff": MessageLookupByLibrary.simpleMessage(
      "システムの実際のプロキシはオフです",
    ),
    "systemProxyActualOn": MessageLookupByLibrary.simpleMessage(
      "システムの実際のプロキシはオンです",
    ),
    "systemProxyActualStatus": MessageLookupByLibrary.simpleMessage(
      "システムの実際の状態",
    ),
    "systemProxyChecking": MessageLookupByLibrary.simpleMessage(
      "システムの実際の状態を検出中…",
    ),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage("システムプロキシの設定"),
    "systemProxyMismatchOff": MessageLookupByLibrary.simpleMessage(
      "システムプロキシはまだオンのままです",
    ),
    "systemProxyMismatchOn": MessageLookupByLibrary.simpleMessage(
      "設定はオンを要求していますが、システムプロキシは実際にはオンになっていません",
    ),
    "systemProxyUnknown": MessageLookupByLibrary.simpleMessage(
      "システムプロキシの状態を確認できません",
    ),
    "systemProxyUnsupported": MessageLookupByLibrary.simpleMessage(
      "このプラットフォームはシステムプロキシ状態の検出に対応していません",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("タブ"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP並列接続"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage("TCPの同時並列接続を許可"),
    "telegramChannel": MessageLookupByLibrary.simpleMessage("Telegram チャンネル"),
    "telegramGroup": MessageLookupByLibrary.simpleMessage("Telegram グループ"),
    "testAll": MessageLookupByLibrary.simpleMessage("一括測定"),
    "testCurrentProxy": MessageLookupByLibrary.simpleMessage("可用性をテスト"),
    "testUrl": MessageLookupByLibrary.simpleMessage("テストURL"),
    "testing": MessageLookupByLibrary.simpleMessage("検出中"),
    "testingHealth": MessageLookupByLibrary.simpleMessage("検出中..."),
    "textScale": MessageLookupByLibrary.simpleMessage("テキスト倍率"),
    "theme": MessageLookupByLibrary.simpleMessage("テーマ"),
    "themeColor": MessageLookupByLibrary.simpleMessage("テーマカラー"),
    "themeDesc": MessageLookupByLibrary.simpleMessage("テーマカラーとアイコンの設定"),
    "themeMode": MessageLookupByLibrary.simpleMessage("テーマモード"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("トリプルバウンス"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("3列"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("トリプルインアウト"),
    "tight": MessageLookupByLibrary.simpleMessage("タイト"),
    "time": MessageLookupByLibrary.simpleMessage("時間"),
    "timeoutLabel": MessageLookupByLibrary.simpleMessage("タイムアウト"),
    "tip": MessageLookupByLibrary.simpleMessage("ヒント"),
    "titleColor": MessageLookupByLibrary.simpleMessage("タイトルの色"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage("長すぎます（最大20文字）"),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage("TLSポート解析"),
    "toggle": MessageLookupByLibrary.simpleMessage("切替"),
    "tolerateRuleProviderErrors": MessageLookupByLibrary.simpleMessage(
      "ルールセットの読み込み失敗を無視",
    ),
    "tolerateRuleProviderErrorsDesc": MessageLookupByLibrary.simpleMessage(
      "一部のルールセットのダウンロードが失敗しても設定を適用します。オフにすると、ルールセットの失敗で設定全体が拒否されます",
    ),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("トーナルスポット"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("ルールは最大5つまでです"),
    "tools": MessageLookupByLibrary.simpleMessage("ツール"),
    "topologyClient": MessageLookupByLibrary.simpleMessage("ローカルクライアント"),
    "topologyHop": MessageLookupByLibrary.simpleMessage("入口ノード"),
    "topologyLanding": MessageLookupByLibrary.simpleMessage("住宅ランディング"),
    "topologyRelay": MessageLookupByLibrary.simpleMessage("中継ノード"),
    "topologyTarget": MessageLookupByLibrary.simpleMessage("対象サービス"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("総通信量"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxyポート"),
    "trafficIdentityHint": MessageLookupByLibrary.simpleMessage(
      "記録したアプリ通信のみ。プロセス情報のない履歴は再分類できません。設定は新規接続に適用されます。",
    ),
    "trafficKnownBytes": MessageLookupByLibrary.simpleMessage("識別済み"),
    "trafficScopeLedger": MessageLookupByLibrary.simpleMessage(
      "記録されたアプリ接続には直接通信も含みます。プロキシ限定の集計は別です。",
    ),
    "trafficSinceStart": MessageLookupByLibrary.simpleMessage("今回の起動からの累計"),
    "trafficUnknownBytes": MessageLookupByLibrary.simpleMessage("未識別"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("通信量統計"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage("トレイクリック動作"),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("トレイ拡張"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "システムトレイメニューでプロキシグループを操作",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage("トレイアイコン反転"),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "現在のトレイアイコンの色を反転設定",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage(
      "手動で再読み込みをお試しください",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("仮想NIC (TUN)"),
    "tunActualOff": MessageLookupByLibrary.simpleMessage("システムの実際の TUN は無効です"),
    "tunActualOn": MessageLookupByLibrary.simpleMessage("システムの実際の TUN は有効です"),
    "tunActualStatus": MessageLookupByLibrary.simpleMessage("TUN の実際の状態"),
    "tunChecking": MessageLookupByLibrary.simpleMessage("TUN の実際の状態を検出中…"),
    "tunDesc": MessageLookupByLibrary.simpleMessage("TUNモードでデバイスの全通信を管理"),
    "tunDnsMode": MessageLookupByLibrary.simpleMessage("システム DNS モード"),
    "tunDnsModeDefault": MessageLookupByLibrary.simpleMessage("コアの既定"),
    "tunDnsModeDesc": MessageLookupByLibrary.simpleMessage(
      "TUN 使用時にコアがシステム DNS をどう設定するか。",
    ),
    "tunDnsModeDisabled": MessageLookupByLibrary.simpleMessage(
      "システム DNS を変更しない",
    ),
    "tunDnsModeHijack": MessageLookupByLibrary.simpleMessage(
      "他のインターフェース宛の DNS も傍受する",
    ),
    "tunDnsModeNative": MessageLookupByLibrary.simpleMessage(
      "TUN アドレスをシステム DNS にする",
    ),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "TUN仮想NIC機能の有効化には管理者（ROOT）権限が必要です",
    ),
    "tunMismatchOff": MessageLookupByLibrary.simpleMessage("TUN はまだ有効なままです"),
    "tunMismatchOn": MessageLookupByLibrary.simpleMessage(
      "設定はオンを要求していますが、システムの TUN は実際には有効になっていません",
    ),
    "tunUnknown": MessageLookupByLibrary.simpleMessage("TUN の実際の状態を確認できません"),
    "tunUnsupported": MessageLookupByLibrary.simpleMessage(
      "このプラットフォームは TUN の実際の状態を提供していません",
    ),
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage(
      "TUN 仮想ネットワークアダプター",
    ),
    "tunnel": MessageLookupByLibrary.simpleMessage("トンネル"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage("バインドアドレス"),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "例: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage("ポートフォワーディングを使用"),
    "tunnelList": MessageLookupByLibrary.simpleMessage("転送リスト"),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("プロトコル"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage("例: tcp, udp"),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("プロキシ名"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage("例: proxy（任意）"),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("転送先アドレス"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "例: 114.114.114.114:53",
    ),
    "tvConfigName": MessageLookupByLibrary.simpleMessage("設定名（任意）"),
    "tvInvalidRequest": MessageLookupByLibrary.simpleMessage(
      "リクエストを処理できませんでした。",
    ),
    "tvLocalFile": MessageLookupByLibrary.simpleMessage("ローカル設定ファイル"),
    "tvNameHint": MessageLookupByLibrary.simpleMessage("空欄なら自動で判定します"),
    "tvNeedUrl": MessageLookupByLibrary.simpleMessage("先に購読リンクを入力してください"),
    "tvPairConfirm": MessageLookupByLibrary.simpleMessage(
      "ご自身のスマートフォンから送信した場合のみインポートしてください。",
    ),
    "tvPairInstructions": MessageLookupByLibrary.simpleMessage(
      "スマートフォンで Fluxora → プロファイル追加 → スキャンを開きます。このコードは 2 分間に 1 回だけ使えます。",
    ),
    "tvPairLimits": MessageLookupByLibrary.simpleMessage(
      "HTTPS リンクまたは 1 MiB 以下の YAML を送信できます。ご自身のテレビのコードのみスキャンしてください。",
    ),
    "tvPairNotConfirmed": MessageLookupByLibrary.simpleMessage(
      "テレビでのインポートを確認できませんでした。テレビを確認してから再試行してください。",
    ),
    "tvPairSending": MessageLookupByLibrary.simpleMessage(
      "テレビでインポートを確認してください。",
    ),
    "tvPickFile": MessageLookupByLibrary.simpleMessage(".yaml / .yml 設定を選択"),
    "tvPushConfig": MessageLookupByLibrary.simpleMessage("🚀 設定ファイルを送信"),
    "tvPushConnectFailed": MessageLookupByLibrary.simpleMessage(
      "❌ 送信失敗：テレビに接続できません：",
    ),
    "tvPushDoneAuto": MessageLookupByLibrary.simpleMessage(
      "✅ テレビへ送信しました。設定を自動で取り込んでいます…",
    ),
    "tvPushDoneFile": MessageLookupByLibrary.simpleMessage(
      "✅ 設定ファイルをテレビへ送信しました",
    ),
    "tvPushFailed": MessageLookupByLibrary.simpleMessage("❌ 送信失敗："),
    "tvPushSubtitle": MessageLookupByLibrary.simpleMessage("Android TV に設定を送信"),
    "tvPushTitle": MessageLookupByLibrary.simpleMessage("Fluxora 設定プッシュ"),
    "tvPushToTv": MessageLookupByLibrary.simpleMessage("🚀 テレビへ送信"),
    "tvPushing": MessageLookupByLibrary.simpleMessage("送信中…"),
    "tvReadFailed": MessageLookupByLibrary.simpleMessage("❌ ファイルを読み込めません"),
    "tvReadingPushing": MessageLookupByLibrary.simpleMessage("読み込みと送信中…"),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage(
      "スマホのブラウザに直接入力も可能：",
    ),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "利用可能なLANが見つかりません。Wi-Fiを確認してください",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "スマホとTVが同じWi-Fiネットワークにあることを確認",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage(
      "対応するカメラまたはブラウザでQRコードをスキャン",
    ),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage(
      "Webページで購読URLを貼り付けまたは設定をアップロードしてプッシュ",
    ),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage(
      "設定がプッシュされました。インポート中...",
    ),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage("スマホからのプッシュを待機中..."),
    "tvSubscriptionUrl": MessageLookupByLibrary.simpleMessage("購読リンク"),
    "tvSubscriptionUrlLabel": MessageLookupByLibrary.simpleMessage(
      "購読リンク (URL)",
    ),
    "tvUrlHint": MessageLookupByLibrary.simpleMessage(
      "Clash Meta の購読リンクを貼り付け (https://…)",
    ),
    "twoColumns": MessageLookupByLibrary.simpleMessage("2列"),
    "udpForwarding": MessageLookupByLibrary.simpleMessage("UDP 転送"),
    "udpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "住宅IPがUDPに対応しておらず異常が発生する場合は、この項目をオフにできます",
    ),
    "uiAConfigCouldNotBeParsedAReliable": MessageLookupByLibrary.simpleMessage(
      "設定を解析できないため、信頼できる差分を表示できません。",
    ),
    "uiAISearch": MessageLookupByLibrary.simpleMessage("AI 検索"),
    "uiASetWithThisNameAlreadyExists": MessageLookupByLibrary.simpleMessage(
      "同じ名前のセットが既に存在します。先に既存のセットを削除してください",
    ),
    "uiAddHomeScreenShortcut": MessageLookupByLibrary.simpleMessage(
      "ホーム画面にショートカットを追加",
    ),
    "uiAdvancedCapabilities": MessageLookupByLibrary.simpleMessage("高度な機能"),
    "uiAggregateSourceUnreadable": MessageLookupByLibrary.simpleMessage(
      "ソースのサブスクリプションを読み取れません",
    ),
    "uiAliasTarget": MessageLookupByLibrary.simpleMessage("エイリアスのターゲット"),
    "uiAllSources": MessageLookupByLibrary.simpleMessage("すべての送信元"),
    "uiAllTypes": MessageLookupByLibrary.simpleMessage("すべての種類"),
    "uiAndroidPrivateDNS": MessageLookupByLibrary.simpleMessage(
      "Android のプライベート DNS",
    ),
    "uiAndroidServiceInitFailed": MessageLookupByLibrary.simpleMessage(
      "Android VPN サービスの初期化が完了しませんでした。",
    ),
    "uiAndroidServiceUnavailable": MessageLookupByLibrary.simpleMessage(
      "Android VPN サービスを利用できません。再接続して、もう一度お試しください。",
    ),
    "uiAndroidVpnScopeUnknown": MessageLookupByLibrary.simpleMessage(
      "このトラフィック記録には Android のパッケージ ID がないため、VPN の対象か確認できません。",
    ),
    "uiAnswers": m113,
    "uiAnyProtocol": MessageLookupByLibrary.simpleMessage("すべてのプロトコル"),
    "uiAppAttributionThisPeriod": MessageLookupByLibrary.simpleMessage(
      "この期間のアプリ識別率",
    ),
    "uiAppIcons": MessageLookupByLibrary.simpleMessage("アプリアイコン"),
    "uiAppIdentitySuppliedByCoreCurrentInstallationIs":
        MessageLookupByLibrary.simpleMessage(
          "アプリの識別情報は Core が提供しています。現在のインストール状況は未確認です。",
        ),
    "uiAppInformation": MessageLookupByLibrary.simpleMessage("アプリ情報"),
    "uiAppQueriesUseThisProviderWithoutFallbackOnly": m114,
    "uiAppRanking": MessageLookupByLibrary.simpleMessage("アプリ通信量ランキング"),
    "uiAppUsage": MessageLookupByLibrary.simpleMessage("アプリの通信量"),
    "uiAppearanceControls": MessageLookupByLibrary.simpleMessage("外観と操作"),
    "uiAppearancePreview": MessageLookupByLibrary.simpleMessage("外観のプレビュー"),
    "uiApplicationData": MessageLookupByLibrary.simpleMessage("アプリとデータ"),
    "uiApplicationIdentityUnavailable": MessageLookupByLibrary.simpleMessage(
      "アプリの識別情報を利用できません",
    ),
    "uiApplicationNetworkActivity": MessageLookupByLibrary.simpleMessage(
      "アプリのネットワーク活動",
    ),
    "uiApplicationNumber": m115,
    "uiApplicationSource": MessageLookupByLibrary.simpleMessage("アプリ / 送信元"),
    "uiApplyChangesTheLauncherIconYourLauncherMay":
        MessageLookupByLibrary.simpleMessage(
          "適用するとランチャーのアイコンが変わります。反映に時間がかかる場合があります。",
        ),
    "uiApplyIcon": MessageLookupByLibrary.simpleMessage("アイコンを適用"),
    "uiApplyingConfiguration": MessageLookupByLibrary.simpleMessage("設定を適用中"),
    "uiAutoHideNavigationBar": MessageLookupByLibrary.simpleMessage(
      "ナビゲーションバーを自動で隠す",
    ),
    "uiAutomaticLockCurrentNode": MessageLookupByLibrary.simpleMessage(
      "自動選択 · 現在のノードを固定",
    ),
    "uiAutomaticallySelected": MessageLookupByLibrary.simpleMessage("自動選択済み"),
    "uiAvailable": MessageLookupByLibrary.simpleMessage("利用可能"),
    "uiAvailableRecords": MessageLookupByLibrary.simpleMessage("利用可能な記録"),
    "uiBackToRanking": MessageLookupByLibrary.simpleMessage("ランキングに戻る"),
    "uiBackgroundBlur": MessageLookupByLibrary.simpleMessage("背景のぼかし"),
    "uiBackgroundLensingAndEdgeDepth": MessageLookupByLibrary.simpleMessage(
      "背景の屈折と縁の奥行きを調整",
    ),
    "uiBackgroundShade": MessageLookupByLibrary.simpleMessage("背景の暗さ"),
    "uiBackupContents": MessageLookupByLibrary.simpleMessage("バックアップの内容"),
    "uiBackupsContainSubscriptionCredentialsPasswordsAndScriptsKeep":
        MessageLookupByLibrary.simpleMessage(
          "バックアップには購読の認証情報、パスワード、スクリプトが含まれます。他人に開示しないでください。紛失したパスワードは復元できません。",
        ),
    "uiBlurTintAndHighlights": MessageLookupByLibrary.simpleMessage(
      "ぼかし、色合い、ハイライトを調整",
    ),
    "uiBrandIdentity": MessageLookupByLibrary.simpleMessage("ブランドの識別要素"),
    "uiBudgetMayNotReachThisCycle": MessageLookupByLibrary.simpleMessage(
      "現在のペースでは、この期間中に予算に達しない可能性があります。",
    ),
    "uiBudgetRemaining": MessageLookupByLibrary.simpleMessage("予算の残り"),
    "uiBuiltInIconSets": MessageLookupByLibrary.simpleMessage("内蔵アイコンセット"),
    "uiBuiltInServices": MessageLookupByLibrary.simpleMessage("組み込みサービス"),
    "uiCache": MessageLookupByLibrary.simpleMessage("キャッシュ"),
    "uiCache2": m116,
    "uiCacheLifetimeUnavailable": MessageLookupByLibrary.simpleMessage(
      "キャッシュの有効期間は不明です",
    ),
    "uiCached": MessageLookupByLibrary.simpleMessage("キャッシュ済み"),
    "uiCameraError": MessageLookupByLibrary.simpleMessage("カメラエラー"),
    "uiCameraUnavailable": MessageLookupByLibrary.simpleMessage(
      "カメラを初期化できませんでした。",
    ),
    "uiCancelled": MessageLookupByLibrary.simpleMessage("キャンセル済み"),
    "uiCandidate": MessageLookupByLibrary.simpleMessage("候補"),
    "uiCannotReadSavedConfiguration": MessageLookupByLibrary.simpleMessage(
      "保存済みの設定を読み取れません",
    ),
    "uiCardOpacity": MessageLookupByLibrary.simpleMessage("カードの不透明度"),
    "uiCardPreview": MessageLookupByLibrary.simpleMessage("カードのプレビュー"),
    "uiCategory": MessageLookupByLibrary.simpleMessage("分類"),
    "uiChainDefault204": MessageLookupByLibrary.simpleMessage(
      "既定の 204 エンドポイント",
    ),
    "uiChainExitSource": m117,
    "uiChainFailedHop": MessageLookupByLibrary.simpleMessage("失敗したホップ"),
    "uiChainIpUnavailable": MessageLookupByLibrary.simpleMessage("未取得"),
    "uiChainLandingHelp": MessageLookupByLibrary.simpleMessage(
      "• 出口ノード：中継ホップを経た後に接続を開始するノードです。接続先にはこの出口ノードのネットワーク特性が見えます。",
    ),
    "uiChainLandingList": MessageLookupByLibrary.simpleMessage("出口ノード一覧"),
    "uiChainLatencySummary": m118,
    "uiChainParsedNodes": m119,
    "uiChainProbeTarget": MessageLookupByLibrary.simpleMessage("チェック先"),
    "uiChainSegmentFailed": m120,
    "uiChainStartHealthCheck": m121,
    "uiChainThreeHopMode": MessageLookupByLibrary.simpleMessage("3 ホップモード"),
    "uiChainTwoHopMode": MessageLookupByLibrary.simpleMessage("2 ホップモード"),
    "uiChangeGroupIcon": MessageLookupByLibrary.simpleMessage("グループアイコンを変更"),
    "uiChangeImage": MessageLookupByLibrary.simpleMessage("画像を変更"),
    "uiChanges": m122,
    "uiChanges2": MessageLookupByLibrary.simpleMessage("差分"),
    "uiCheckThatTheFileExistsIsReadableAnd":
        MessageLookupByLibrary.simpleMessage(
          "ファイルが存在し、読み取り可能で、16 MiB 以下であることを確認してください。",
        ),
    "uiCheckedWhenThisTrafficPageRefreshesInThe":
        MessageLookupByLibrary.simpleMessage(
          "通信量ページが前面で更新される際に確認し、アプリ内に通知を表示します。バックグラウンド、画面オフ、またはシステム通知が利用できない場合の即時通知は保証されません。記録が不完全な場合、容量の警告は行いません。",
        ),
    "uiCheckingConnection": MessageLookupByLibrary.simpleMessage("接続を確認中…"),
    "uiChooseImage": MessageLookupByLibrary.simpleMessage("画像を選択"),
    "uiClarity": MessageLookupByLibrary.simpleMessage("透明感"),
    "uiClassic": MessageLookupByLibrary.simpleMessage("クラシック"),
    "uiClearAppRecords": MessageLookupByLibrary.simpleMessage("アプリの記録を消去"),
    "uiClearCustomIcons": MessageLookupByLibrary.simpleMessage("カスタムアイコンをクリア"),
    "uiClearSearch": MessageLookupByLibrary.simpleMessage("検索をクリア"),
    "uiClearThisApp": MessageLookupByLibrary.simpleMessage("このアプリの記録を消去"),
    "uiClearTrafficHistory": MessageLookupByLibrary.simpleMessage("通信量の履歴を消去"),
    "uiClearsDayWeekMonthAndAllTimeHistory":
        MessageLookupByLibrary.simpleMessage(
          "日、週、月、累計の履歴を消去します。今回のカウント、アプリの記録、接続は変更されません。",
        ),
    "uiClearsReminderSettingsAndDeliveryMarkersAndTurns":
        MessageLookupByLibrary.simpleMessage(
          "通知設定と送信済みの記録を消去し、通知をオフにします。通信量の履歴は保持されます。",
        ),
    "uiCloseConnection": MessageLookupByLibrary.simpleMessage("接続を閉じる"),
    "uiCloseTestContinues": MessageLookupByLibrary.simpleMessage("閉じる（テストは継続）"),
    "uiClosed": MessageLookupByLibrary.simpleMessage("終了"),
    "uiCollapseNavigation": MessageLookupByLibrary.simpleMessage(
      "ナビゲーションを折りたたむ",
    ),
    "uiColourStudio": MessageLookupByLibrary.simpleMessage("カラー設定"),
    "uiComparisonUnavailable": MessageLookupByLibrary.simpleMessage("比較できません"),
    "uiCompatibleLensOnThisDevice": MessageLookupByLibrary.simpleMessage(
      "このデバイスでは互換レンズ効果を使用",
    ),
    "uiCompleteRecordsObservedTrafficOnly":
        MessageLookupByLibrary.simpleMessage("完全な記録：観測された通信量のみ"),
    "uiCompleteWithinTheIncludedScope": MessageLookupByLibrary.simpleMessage(
      "含まれる範囲では完全に復元可能",
    ),
    "uiConfigBuiltinNameAdvice": MessageLookupByLibrary.simpleMessage(
      "参照が曖昧にならないよう、別の名前を使用してください。",
    ),
    "uiConfigBuiltinNameMessage": MessageLookupByLibrary.simpleMessage(
      "この名前は組み込みポリシーと重複しています。",
    ),
    "uiConfigDnsEnableTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "引用符なしの true または false を使用してください。",
    ),
    "uiConfigDnsEnableTypeMessage": MessageLookupByLibrary.simpleMessage(
      "DNS の有効化フィールドは真偽値である必要があります。",
    ),
    "uiConfigDnsListEntryAdvice": MessageLookupByLibrary.simpleMessage(
      "各リゾルバーのアドレスまたはフィルター項目を確認してください。",
    ),
    "uiConfigDnsListEntryMessage": MessageLookupByLibrary.simpleMessage(
      "DNS リストの各項目は空でないテキストである必要があります。",
    ),
    "uiConfigDnsNameserverEmptyAdvice": MessageLookupByLibrary.simpleMessage(
      "適用前に DNS の上書きと Core の既定動作を確認してください。",
    ),
    "uiConfigDnsNameserverEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "DNS が有効ですが、ネームサーバーが明示されていません。",
    ),
    "uiConfigDuplicateNameAdvice": MessageLookupByLibrary.simpleMessage(
      "各ノードとグループに一意の名前を付け、参照も更新してください。",
    ),
    "uiConfigDuplicateNameAt": m123,
    "uiConfigDuplicateNameMessage": MessageLookupByLibrary.simpleMessage(
      "このノード名またはグループ名はすでに定義されています。",
    ),
    "uiConfigDynamicMembersAdvice": MessageLookupByLibrary.simpleMessage(
      "設定を適用してから、実際のメンバーを確認してください。",
    ),
    "uiConfigDynamicMembersMessage": MessageLookupByLibrary.simpleMessage(
      "最終的なメンバーは実行時の展開とフィルターによって決まります。",
    ),
    "uiConfigEffectiveConfigPartialAdvice":
        MessageLookupByLibrary.simpleMessage(
          "それらの設定を別途確認してください。これは Core の最終設定ではありません。",
        ),
    "uiConfigEffectiveConfigPartialMessage":
        MessageLookupByLibrary.simpleMessage(
          "この候補には実行時、集約、プラットフォームの変更が含まれていません。",
        ),
    "uiConfigEmptyConfigAdvice": MessageLookupByLibrary.simpleMessage(
      "意図した状態であることを確認してから適用してください。",
    ),
    "uiConfigEmptyConfigMessage": MessageLookupByLibrary.simpleMessage(
      "設定が空です。",
    ),
    "uiConfigEmptyGroupAdvice": MessageLookupByLibrary.simpleMessage(
      "ノード、グループ、プロバイダーを追加してください。",
    ),
    "uiConfigEmptyGroupMessage": MessageLookupByLibrary.simpleMessage(
      "プロキシグループにメンバーの取得元がありません。",
    ),
    "uiConfigEncryptedInputAdvice": MessageLookupByLibrary.simpleMessage(
      "復号キーをバックアップとともに保管してください。構造のチェックには復号済みの候補が必要です。",
    ),
    "uiConfigEncryptedInputMessage": MessageLookupByLibrary.simpleMessage(
      "保存されたプロファイルは暗号化されており、今回は復号していません。",
    ),
    "uiConfigEntryMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "名前、種類、対応する設定を指定してください。",
    ),
    "uiConfigEntryMappingMessage": MessageLookupByLibrary.simpleMessage(
      "項目はマッピングである必要があります。",
    ),
    "uiConfigGroupTypeUnknownAdvice": MessageLookupByLibrary.simpleMessage(
      "使用中の Core がこの種類に対応しているか確認してください。",
    ),
    "uiConfigGroupTypeUnknownMessage": MessageLookupByLibrary.simpleMessage(
      "このプロキシグループの種類はローカルチェックの対象外です。",
    ),
    "uiConfigInputLimitAdvice": MessageLookupByLibrary.simpleMessage(
      "設定を分割するか、サイズを小さくしてから確認してください。",
    ),
    "uiConfigInputLimitMessage": MessageLookupByLibrary.simpleMessage(
      "設定がチェックの上限である 16 MiB を超えています。",
    ),
    "uiConfigIssuePosition": m124,
    "uiConfigLanWithoutAuthAdvice": MessageLookupByLibrary.simpleMessage(
      "待受アドレスと認証設定を確認してください。",
    ),
    "uiConfigLanWithoutAuthMessage": MessageLookupByLibrary.simpleMessage(
      "LAN アクセスが有効ですが、プロキシ認証が設定されていません。",
    ),
    "uiConfigListTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "YAML リストに置き換えるか、任意のフィールドを削除してください。",
    ),
    "uiConfigListTypeMessage": MessageLookupByLibrary.simpleMessage(
      "このフィールドはリストである必要があります。",
    ),
    "uiConfigMappingTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "名前と設定を持つ項目を使用してください。",
    ),
    "uiConfigMappingTypeMessage": MessageLookupByLibrary.simpleMessage(
      "このフィールドはマッピングである必要があります。",
    ),
    "uiConfigMissingProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "プロバイダーの定義を追加するか、この参照を削除してください。",
    ),
    "uiConfigMissingProviderMessage": MessageLookupByLibrary.simpleMessage(
      "参照先のプロキシプロバイダーが定義されていません。",
    ),
    "uiConfigMissingReferenceAdvice": MessageLookupByLibrary.simpleMessage(
      "名前の綴りを確認するか、参照先を追加してください。",
    ),
    "uiConfigMissingReferenceMessage": MessageLookupByLibrary.simpleMessage(
      "参照先のノードまたはグループが定義されていません。",
    ),
    "uiConfigMissingRuleProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "定義を追加するか、参照を修正してください。",
    ),
    "uiConfigMissingRuleProviderMessage": MessageLookupByLibrary.simpleMessage(
      "参照先のルールプロバイダーが定義されていません。",
    ),
    "uiConfigMissingSubRuleAdvice": MessageLookupByLibrary.simpleMessage(
      "サブルールの定義を追加するか、参照を修正してください。",
    ),
    "uiConfigMissingSubRuleMessage": MessageLookupByLibrary.simpleMessage(
      "参照先のサブルールが定義されていません。",
    ),
    "uiConfigPortRangeAdvice": MessageLookupByLibrary.simpleMessage(
      "有効なポート番号を指定してください。",
    ),
    "uiConfigPortRangeMessage": MessageLookupByLibrary.simpleMessage(
      "ポートは 1 から 65535 の整数である必要があります。",
    ),
    "uiConfigProviderMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "種類と取得元を指定してください。",
    ),
    "uiConfigProviderMappingMessage": MessageLookupByLibrary.simpleMessage(
      "プロバイダーはマッピングである必要があります。",
    ),
    "uiConfigProviderReferenceUnknownAdvice":
        MessageLookupByLibrary.simpleMessage(
          "名前とプロバイダーの内容を確認してください。現時点では無効と判断できません。",
        ),
    "uiConfigProviderReferenceUnknownMessage":
        MessageLookupByLibrary.simpleMessage(
          "参照先はローカルになく、プロバイダーから取得される可能性があります。",
        ),
    "uiConfigProviderUnloadedAdvice": MessageLookupByLibrary.simpleMessage(
      "プロバイダーの内容は別途確認してください。このチェックではダウンロードしません。",
    ),
    "uiConfigProviderUnloadedMessage": MessageLookupByLibrary.simpleMessage(
      "プロバイダーの内容と実行時のノード展開は読み込まれていません。",
    ),
    "uiConfigReferenceCycleAdvice": MessageLookupByLibrary.simpleMessage(
      "いずれかの参照を削除して循環を解消してください。",
    ),
    "uiConfigReferenceCycleMessage": MessageLookupByLibrary.simpleMessage(
      "ノード、グループ、サブルールの参照が循環しています。",
    ),
    "uiConfigReferenceTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "既存のノード、グループ、組み込みポリシーを選択してください。",
    ),
    "uiConfigReferenceTypeMessage": MessageLookupByLibrary.simpleMessage(
      "ポリシーの参照は空でないテキストである必要があります。",
    ),
    "uiConfigRelayProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "使用前に実際のチェーンを確認してください。",
    ),
    "uiConfigRelayProviderMessage": MessageLookupByLibrary.simpleMessage(
      "プロバイダーの更新で中継ホップの数や順序が変わる可能性があります。",
    ),
    "uiConfigRemovedProxyTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "このノードを削除するか、対応プロトコルに置き換えてください。通常の WireGuard は引き続き利用できます。",
    ),
    "uiConfigRemovedProxyTypeMessage": MessageLookupByLibrary.simpleMessage(
      "Fluxora ではこのプロキシタイプを削除しました。",
    ),
    "uiConfigRequiredTextAdvice": MessageLookupByLibrary.simpleMessage(
      "空でないテキストを指定してください。",
    ),
    "uiConfigRequiredTextMessage": MessageLookupByLibrary.simpleMessage(
      "必須のテキストフィールドがないか、空です。",
    ),
    "uiConfigReview": MessageLookupByLibrary.simpleMessage("設定の確認と差分"),
    "uiConfigReviewSummary": m125,
    "uiConfigRootMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "文書のルートに YAML マッピングまたは JSON オブジェクトを使用してください。",
    ),
    "uiConfigRootMappingMessage": MessageLookupByLibrary.simpleMessage(
      "設定のルートは文字列キーを持つマッピングである必要があります。",
    ),
    "uiConfigRuleActionUnknownAdvice": MessageLookupByLibrary.simpleMessage(
      "Core の対応を確認してください。このルールの参照先は推定していません。",
    ),
    "uiConfigRuleActionUnknownMessage": MessageLookupByLibrary.simpleMessage(
      "ローカルパーサーはこのルールアクションを認識できません。",
    ),
    "uiConfigRuleAliasConflictAdvice": MessageLookupByLibrary.simpleMessage(
      "ルールの取得元が曖昧にならないよう、rules フィールドを 1 つにしてください。",
    ),
    "uiConfigRuleAliasConflictMessage": MessageLookupByLibrary.simpleMessage(
      "旧形式と現行形式のルールフィールドが両方存在します。",
    ),
    "uiConfigRuleProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "ルールプロバイダーの種類、動作、取得元を指定してください。",
    ),
    "uiConfigRuleTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "対応するアクション、照合する値、参照先を指定してください。",
    ),
    "uiConfigRuleTypeMessage": MessageLookupByLibrary.simpleMessage(
      "ルールは空でないテキストである必要があります。",
    ),
    "uiConfigRuleValueAdvice": MessageLookupByLibrary.simpleMessage(
      "このルールに必要なドメイン、ネットワーク、条件、プロバイダーを指定してください。",
    ),
    "uiConfigRuleValueMessage": MessageLookupByLibrary.simpleMessage(
      "ルールに照合する値がありません。",
    ),
    "uiConfigRuntimeNotVerifiedAdvice": MessageLookupByLibrary.simpleMessage(
      "明示的に設定を適用してから、Core とプロバイダーの実際の動作を確認してください。",
    ),
    "uiConfigRuntimeNotVerifiedMessage": MessageLookupByLibrary.simpleMessage(
      "読み取り専用の事前チェックでは実行時の成功は保証できません。",
    ),
    "uiConfigScriptNotExecutedAdvice": MessageLookupByLibrary.simpleMessage(
      "候補は不完全です。スクリプトの最終出力は未検証です。",
    ),
    "uiConfigScriptNotExecutedMessage": MessageLookupByLibrary.simpleMessage(
      "有効なスクリプトをこのチェックでは実行していません。",
    ),
    "uiConfigScriptReferenceUnknownAdvice":
        MessageLookupByLibrary.simpleMessage("スクリプトの出力を確認してから参照の有効性を判断してください。"),
    "uiConfigScriptReferenceUnknownMessage":
        MessageLookupByLibrary.simpleMessage(
          "参照先は有効なスクリプトで生成される可能性がありますが、今回は実行していません。",
        ),
    "uiConfigSelfReferenceAdvice": MessageLookupByLibrary.simpleMessage(
      "自己参照を削除してください。",
    ),
    "uiConfigSelfReferenceMessage": MessageLookupByLibrary.simpleMessage(
      "このポリシーは自身を参照しています。",
    ),
    "uiConfigSubRuleListAdvice": MessageLookupByLibrary.simpleMessage(
      "この値をルールのリストに置き換えてください。",
    ),
    "uiConfigSubRuleListMessage": MessageLookupByLibrary.simpleMessage(
      "サブルールにはルールのリストが必要です。",
    ),
    "uiConfigSyntaxAdvice": MessageLookupByLibrary.simpleMessage(
      "インデント、引用符、括弧、キーの重複を確認してください。",
    ),
    "uiConfigSyntaxMessage": MessageLookupByLibrary.simpleMessage(
      "YAML または JSON 文書を解析できません。",
    ),
    "uiConfigTlsVerificationDisabledAdvice":
        MessageLookupByLibrary.simpleMessage("サーバーが対応している場合は証明書の検証を有効にしてください。"),
    "uiConfigTlsVerificationDisabledMessage":
        MessageLookupByLibrary.simpleMessage("TLS 証明書の検証が無効です。"),
    "uiConfigUnsupportedDocumentAdvice": MessageLookupByLibrary.simpleMessage(
      "通常のマッピング、リスト、スカラーを使い、循環するエイリアスを削除してください。",
    ),
    "uiConfigUnsupportedDocumentMessage": MessageLookupByLibrary.simpleMessage(
      "文書に未対応の値または循環参照が含まれています。",
    ),
    "uiConfigurationQueued": MessageLookupByLibrary.simpleMessage("設定の適用待ち"),
    "uiConfirmRestore": MessageLookupByLibrary.simpleMessage("復元を確認"),
    "uiConfirmingWritesLocalConfiguration":
        MessageLookupByLibrary.simpleMessage("確認するとローカル設定に書き込みます。"),
    "uiConnectOverThisNetworkWithoutAProxyHop":
        MessageLookupByLibrary.simpleMessage("プロキシを経由せず、現在のネットワークで接続します"),
    "uiConnectionActiveStatus": MessageLookupByLibrary.simpleMessage("接続中"),
    "uiConnectionBasics": MessageLookupByLibrary.simpleMessage("接続の基本設定"),
    "uiConnectionClosed": MessageLookupByLibrary.simpleMessage("接続を閉じました"),
    "uiConnectionPath": MessageLookupByLibrary.simpleMessage("接続経路"),
    "uiConnectionRouting": MessageLookupByLibrary.simpleMessage("接続とルーティング"),
    "uiConnectionsUnavailable": MessageLookupByLibrary.simpleMessage(
      "接続情報を取得できません",
    ),
    "uiControllerAccessWasDenied": MessageLookupByLibrary.simpleMessage(
      "コントローラーへのアクセスが拒否されました（403）。",
    ),
    "uiControllerAuthenticationFailedCheckTheActiveControllerSecret":
        MessageLookupByLibrary.simpleMessage(
          "コントローラーの認証に失敗しました（401）。現在有効なコントローラーの認証キーを確認してください。",
        ),
    "uiControllerAuthenticationFailedReconnectTheServiceAndRetry":
        MessageLookupByLibrary.simpleMessage(
          "コントローラーの認証に失敗しました。サービスに再接続して再試行してください。",
        ),
    "uiCopyAllResults": MessageLookupByLibrary.simpleMessage("すべての結果をコピー"),
    "uiCoreDirectoryUnavailable": MessageLookupByLibrary.simpleMessage(
      "コアの設定ディレクトリを準備できません。",
    ),
    "uiCoreRouting": MessageLookupByLibrary.simpleMessage("コアのルーティング"),
    "uiCouldNotCopyTryAgain": MessageLookupByLibrary.simpleMessage(
      "コピーできませんでした。もう一度お試しください。",
    ),
    "uiCouldNotImportTheIcon": MessageLookupByLibrary.simpleMessage(
      "アイコンをインポートできませんでした",
    ),
    "uiCouldNotLoadQureIconSet": MessageLookupByLibrary.simpleMessage(
      "Qure アイコンセットを読み込めませんでした",
    ),
    "uiCouldNotLoadRulesRetry": MessageLookupByLibrary.simpleMessage(
      "ルールを読み込めませんでした · 再試行",
    ),
    "uiCouldNotReachTheControllerCheckThatThe":
        MessageLookupByLibrary.simpleMessage(
          "コントローラーに接続できませんでした。コアがまだ実行中か確認してください。",
        ),
    "uiCouldNotReadCoreHistoryCheckTheService":
        MessageLookupByLibrary.simpleMessage(
          "コアの履歴を読み取れませんでした。サービスを確認して再試行してください。",
        ),
    "uiCouldNotRemoveSet": MessageLookupByLibrary.simpleMessage(
      "セットを削除できませんでした",
    ),
    "uiCouldNotSavePleaseRetry": MessageLookupByLibrary.simpleMessage(
      "保存できませんでした。もう一度お試しください。",
    ),
    "uiCouldNotUseTheImageOrSaveSettings": MessageLookupByLibrary.simpleMessage(
      "画像の使用または設定の保存ができませんでした。20 MB 未満の画像を選び、ストレージの空き容量を確認してください。",
    ),
    "uiCountsTrafficThroughFluxoraIncludingDirectConnectionsThis":
        MessageLookupByLibrary.simpleMessage(
          "直接接続を含め、Fluxora を経由する通信量のみを集計します。デバイス全体の使用量、通信事業者の請求額、サブスクリプションの残量を示すものではありません。\n\nアプリごとの割合は、観測されたアプリ通信量を基準に計算します。識別できない通信量は「不明」のままとし、共有の識別情報はまとめて記録します。記録の一時停止、予期しない終了、日付の変更により、記録が一部欠ける場合があります。\n\n記録はローカルにのみ保存され、接続先は含まず、設定のバックアップ対象にもなりません。現地の日付で集計し、日別の記録は 13 か月、時間別の記録は 45 日間保持します。累計値は引き続き保持されます。",
        ),
    "uiCoverageAccuracy": MessageLookupByLibrary.simpleMessage("集計範囲と精度"),
    "uiCreateApplicationRule": MessageLookupByLibrary.simpleMessage(
      "このアプリのルールを作成",
    ),
    "uiCropIcon": MessageLookupByLibrary.simpleMessage("アイコンを切り抜く"),
    "uiCsv": MessageLookupByLibrary.simpleMessage("CSV"),
    "uiCurrentNodeNotInFilter": MessageLookupByLibrary.simpleMessage(
      "現在のノードは絞り込み結果にありません。",
    ),
    "uiCurrentNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "現在のノードは利用できません。別のノードを選択してください。",
    ),
    "uiCurrentPeriod": MessageLookupByLibrary.simpleMessage("現在の期間"),
    "uiCurrentProfile": MessageLookupByLibrary.simpleMessage("現在のプロファイル"),
    "uiCustomIcon": MessageLookupByLibrary.simpleMessage("カスタムアイコン"),
    "uiDNSIsDisabledInTheCurrentCoreConfiguration":
        MessageLookupByLibrary.simpleMessage("現在のコア設定では DNS が無効です。"),
    "uiDNSLookup": MessageLookupByLibrary.simpleMessage("DNS ルックアップ"),
    "uiDNSOverride": MessageLookupByLibrary.simpleMessage("DNS の上書き"),
    "uiDNSQuery": MessageLookupByLibrary.simpleMessage("DNS クエリ"),
    "uiDNSRespondedWithNoRecordsOfThisType":
        MessageLookupByLibrary.simpleMessage(
          "DNS から応答がありましたが、この種類のレコードはありません。IPv4、IPv6、または別のレコード種別を試してください。",
        ),
    "uiDNSResponseError": MessageLookupByLibrary.simpleMessage("DNS 応答エラー"),
    "uiDNSServer": MessageLookupByLibrary.simpleMessage("DNS サーバー"),
    "uiDailyUsage": MessageLookupByLibrary.simpleMessage("日別の通信量"),
    "uiDay": MessageLookupByLibrary.simpleMessage("日"),
    "uiDaysThisMonth": MessageLookupByLibrary.simpleMessage("今月の日別推移"),
    "uiDedicatedMonochromeFControlledByTraySettings":
        MessageLookupByLibrary.simpleMessage("トレイ専用の単色 F。外観はトレイ設定で調整します。"),
    "uiDefaultProfile": MessageLookupByLibrary.simpleMessage("既定のプロファイル"),
    "uiDefaultSize": MessageLookupByLibrary.simpleMessage("標準サイズ"),
    "uiDepth": MessageLookupByLibrary.simpleMessage("奥行き"),
    "uiDevelopmentPreview": MessageLookupByLibrary.simpleMessage("開発プレビュー版"),
    "uiDirectWARP": MessageLookupByLibrary.simpleMessage("WARP に直接接続"),
    "uiDisplayFilters": MessageLookupByLibrary.simpleMessage("表示とフィルター"),
    "uiDisplayIsLimitedTotalChanges": m126,
    "uiDisplayMaterial": MessageLookupByLibrary.simpleMessage("表示と質感"),
    "uiDownloadShare": MessageLookupByLibrary.simpleMessage("ダウンロードの割合"),
    "uiDragToPreview": MessageLookupByLibrary.simpleMessage("ドラッグしてプレビュー"),
    "uiDuration": MessageLookupByLibrary.simpleMessage("所要時間"),
    "uiEDNSOptions": MessageLookupByLibrary.simpleMessage("EDNS オプション"),
    "uiEditorDraft": MessageLookupByLibrary.simpleMessage("エディターの下書き"),
    "uiEnableAppRecording": MessageLookupByLibrary.simpleMessage(
      "アプリ別の記録を有効にする",
    ),
    "uiEnableReminder": MessageLookupByLibrary.simpleMessage("通知を有効にする"),
    "uiEnableToSeeUsageByApp": MessageLookupByLibrary.simpleMessage(
      "有効にするとアプリ別の通信量を確認できます",
    ),
    "uiEnableTrafficStatistics": MessageLookupByLibrary.simpleMessage(
      "通信量の統計を有効にする",
    ),
    "uiEnterAPositiveQuotaAStartDayFrom": MessageLookupByLibrary.simpleMessage(
      "正の容量、1～31 の開始日、少なくとも 1 つの通知しきい値を指定してください。",
    ),
    "uiEnterAUDPTCPDoHDoTOrDoQ": MessageLookupByLibrary.simpleMessage(
      "認証情報、クエリパラメーター、設定の断片を含めず、UDP、TCP、DoH、DoT、DoQ のいずれかのリゾルバーを入力してください。",
    ),
    "uiEnterAValidDomainNameIncludingIDNOr":
        MessageLookupByLibrary.simpleMessage(
          "IDN や Punycode を含む有効なドメイン名を入力してください。",
        ),
    "uiEnterAValidHTTPSURL": MessageLookupByLibrary.simpleMessage(
      "有効な HTTP(S) URL を入力してください",
    ),
    "uiEnterAValidPortOrPortRange": MessageLookupByLibrary.simpleMessage(
      "有効なポートまたはポート範囲を入力してください",
    ),
    "uiError": MessageLookupByLibrary.simpleMessage("エラー"),
    "uiErrorAgeKeyGeneration": MessageLookupByLibrary.simpleMessage(
      "AGE キーペアを生成できませんでした。",
    ),
    "uiErrorAndroidStopUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Android が VPN サービスの停止を確認しませんでした。",
    ),
    "uiErrorBackupAmbiguousEntry": MessageLookupByLibrary.simpleMessage(
      "バックアップに曖昧または未対応の ZIP エントリが含まれています。",
    ),
    "uiErrorBackupChecksum": MessageLookupByLibrary.simpleMessage(
      "バックアップファイルのチェックサム検証に失敗しました。",
    ),
    "uiErrorBackupContentsLimit": MessageLookupByLibrary.simpleMessage(
      "バックアップ内容が対応するサイズ制限を超えています。",
    ),
    "uiErrorBackupDamaged": MessageLookupByLibrary.simpleMessage(
      "バックアップが破損しているか、構造が無効です。",
    ),
    "uiErrorBackupEmptyOrTooLarge": MessageLookupByLibrary.simpleMessage(
      "バックアップが空、または 128 MiB を超えています。",
    ),
    "uiErrorBackupEntryCount": MessageLookupByLibrary.simpleMessage(
      "バックアップのエントリ数が正しくありません。",
    ),
    "uiErrorBackupEntrySize": MessageLookupByLibrary.simpleMessage(
      "バックアップのエントリが宣言されたサイズを超えています。",
    ),
    "uiErrorBackupExpandedLimit": MessageLookupByLibrary.simpleMessage(
      "展開後のバックアップが対応するサイズ制限を超えています。",
    ),
    "uiErrorBackupIdentity": m127,
    "uiErrorBackupIncomplete": MessageLookupByLibrary.simpleMessage(
      "バックアップが不完全か、無効な参照を含んでいます。何も復元されませんでした。",
    ),
    "uiErrorBackupIntegrity": MessageLookupByLibrary.simpleMessage(
      "バックアップの整合性検証に失敗しました。",
    ),
    "uiErrorBackupInvalidScriptList": MessageLookupByLibrary.simpleMessage(
      "バックアップのスクリプト一覧が無効です。",
    ),
    "uiErrorBackupInvalidZipEntry": MessageLookupByLibrary.simpleMessage(
      "バックアップに無効な ZIP エントリが含まれています。",
    ),
    "uiErrorBackupItemLimit": m128,
    "uiErrorBackupLimit": m129,
    "uiErrorBackupManifest": MessageLookupByLibrary.simpleMessage(
      "バックアップマニフェストがファイルと一致しません。",
    ),
    "uiErrorBackupMetadata": m130,
    "uiErrorBackupMissingConfig": MessageLookupByLibrary.simpleMessage(
      "バックアップに config.json がありません。",
    ),
    "uiErrorBackupMultipleProfiles": MessageLookupByLibrary.simpleMessage(
      "1つのプロファイルに複数の本文があります。",
    ),
    "uiErrorBackupRequiredScript": MessageLookupByLibrary.simpleMessage(
      "必要なスクリプト本文がありません。",
    ),
    "uiErrorBackupSettingsObject": MessageLookupByLibrary.simpleMessage(
      "バックアップ設定は JSON オブジェクトである必要があります。",
    ),
    "uiErrorBackupUnsafePath": MessageLookupByLibrary.simpleMessage(
      "このバックアップには安全でないパスが含まれています。",
    ),
    "uiErrorBackupUnsupportedFormat": MessageLookupByLibrary.simpleMessage(
      "このバックアップ形式またはスキーマバージョンには対応していません。",
    ),
    "uiErrorChangeLauncherIcon": MessageLookupByLibrary.simpleMessage(
      "ランチャーアイコンを変更できませんでした。",
    ),
    "uiErrorCompressedResponse": MessageLookupByLibrary.simpleMessage(
      "圧縮された応答が無効または不完全です。",
    ),
    "uiErrorControllerEndpoint": MessageLookupByLibrary.simpleMessage(
      "ローカルコントローラーのアドレスが無効です。コントローラーの設定を確認してください。",
    ),
    "uiErrorCoreConfigNotApplied": MessageLookupByLibrary.simpleMessage(
      "コア設定が適用されませんでした。",
    ),
    "uiErrorCoreConfigSetup": MessageLookupByLibrary.simpleMessage(
      "コアが設定のセットアップを確認しませんでした。",
    ),
    "uiErrorCoreConfigUpdate": MessageLookupByLibrary.simpleMessage(
      "コアが設定更新を確認しませんでした。",
    ),
    "uiErrorCoreDestroyed": MessageLookupByLibrary.simpleMessage(
      "コアサービスはすでに破棄されています。",
    ),
    "uiErrorCoreGroupsUnavailable": MessageLookupByLibrary.simpleMessage(
      "コアのプロキシグループを利用できません。",
    ),
    "uiErrorCoreInitUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "コアが初期化を確認しませんでした。",
    ),
    "uiErrorCoreListenerStop": MessageLookupByLibrary.simpleMessage(
      "コアがリスナーの終了を確認しませんでした。",
    ),
    "uiErrorCoreNodeSelection": MessageLookupByLibrary.simpleMessage(
      "コアがノード選択を確認しませんでした。",
    ),
    "uiErrorCoreReadyTimeout": m131,
    "uiErrorCoreStopUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "コアが終了を確認しませんでした。",
    ),
    "uiErrorCoreSubscriptionRead": MessageLookupByLibrary.simpleMessage(
      "コアがサブスクリプション設定を返しませんでした。",
    ),
    "uiErrorCoreSyncUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "コアが状態同期を確認しませんでした。",
    ),
    "uiErrorCoreTransportDisconnected": MessageLookupByLibrary.simpleMessage(
      "コア通信が切断されています。",
    ),
    "uiErrorCoreTransportStopping": MessageLookupByLibrary.simpleMessage(
      "コア通信が終了処理中です。",
    ),
    "uiErrorDavAuthentication": MessageLookupByLibrary.simpleMessage(
      "認証に失敗しました。ユーザー名とパスワードを確認してください。",
    ),
    "uiErrorDavMissingBackup": MessageLookupByLibrary.simpleMessage(
      "サーバーにバックアップファイルが見つかりません。",
    ),
    "uiErrorDavNetwork": MessageLookupByLibrary.simpleMessage(
      "ネットワーク接続に失敗しました。インターネット接続と WebDAV サーバーのアドレスを確認してください。",
    ),
    "uiErrorDavOperation": m132,
    "uiErrorDavPermission": MessageLookupByLibrary.simpleMessage(
      "アクセスが拒否されました。アカウントの権限を確認してください。",
    ),
    "uiErrorDavStorage": MessageLookupByLibrary.simpleMessage(
      "サーバーのストレージがいっぱいです。WebDAV サーバーの空き容量を増やしてください。",
    ),
    "uiErrorDavStoreUnconfirmed": m133,
    "uiErrorDavTimeout": MessageLookupByLibrary.simpleMessage(
      "操作がタイムアウトしました。ネットワーク接続を確認するか、後でもう一度お試しください。",
    ),
    "uiErrorDelayEmpty": MessageLookupByLibrary.simpleMessage(
      "コアが空の遅延応答を返しました。",
    ),
    "uiErrorIconCollectionCount": MessageLookupByLibrary.simpleMessage(
      "インポートできるアイコンセットは最大 8 個です。",
    ),
    "uiErrorIconCollectionFormat": MessageLookupByLibrary.simpleMessage(
      "アイコンセットには名前と、name および url フィールドを持つ icons リストが必要です。",
    ),
    "uiErrorIconCollectionStorage": MessageLookupByLibrary.simpleMessage(
      "別のアイコンセットを読み込む前に、保存済みセットのエラーを解決してください。",
    ),
    "uiErrorIconCollectionTooLarge": MessageLookupByLibrary.simpleMessage(
      "アイコンセットは 2 MiB 以下にしてください。",
    ),
    "uiErrorIconCollectionTotal": MessageLookupByLibrary.simpleMessage(
      "インポートするアイコンセットの合計サイズは 8 MiB 以下にしてください。",
    ),
    "uiErrorIconCount": MessageLookupByLibrary.simpleMessage(
      "アイコンセットには 1～10,000 個のアイコンが必要です。",
    ),
    "uiErrorIconEntry": MessageLookupByLibrary.simpleMessage(
      "各アイコンには有効な名前と HTTP(S) URL が必要です。",
    ),
    "uiErrorIconUrl": MessageLookupByLibrary.simpleMessage(
      "認証情報を含まない HTTP または HTTPS URL を入力してください。",
    ),
    "uiErrorLauncherIconResponse": MessageLookupByLibrary.simpleMessage(
      "システムから無効なランチャーアイコン情報が返されました。",
    ),
    "uiErrorLegacyBackupMetadata": MessageLookupByLibrary.simpleMessage(
      "従来のバックアップデータベースのメタデータを読み取れませんでした。",
    ),
    "uiErrorLegacyBackupMissingProfile": MessageLookupByLibrary.simpleMessage(
      "従来のバックアップに必要なプロファイルがありません。",
    ),
    "uiErrorMacCoreAuthorization": m134,
    "uiErrorMrsNotCached": m135,
    "uiErrorNodeOverrides": MessageLookupByLibrary.simpleMessage(
      "ローカルのノード上書き設定が無効です。",
    ),
    "uiErrorPreviousCoreRunning": MessageLookupByLibrary.simpleMessage(
      "以前のコアインスタンスの停止を確認できていません。新しいインスタンスは起動しませんでした。",
    ),
    "uiErrorPrivateDnsHostnameInvalid": MessageLookupByLibrary.simpleMessage(
      "Android のプライベート DNS で無効なホスト名が指定されています。設定を確認して再試行してください。",
    ),
    "uiErrorPrivateDnsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Android のプライベート DNS を利用できません。プライベート DNS を有効にしたままネットワークに再接続して再試行してください。",
    ),
    "uiErrorProfileYaml": MessageLookupByLibrary.simpleMessage(
      "既存のプロファイルは有効な YAML 設定ではありません。ノードは保存されませんでした。",
    ),
    "uiErrorProviderReadTimeout": MessageLookupByLibrary.simpleMessage(
      "プロバイダーノードの読み取りがタイムアウトしました。",
    ),
    "uiErrorResponseEmpty": MessageLookupByLibrary.simpleMessage(
      "サーバーから空の応答が返されました。",
    ),
    "uiErrorResponseTooLarge": MessageLookupByLibrary.simpleMessage(
      "応答がサイズ上限の 64 MiB を超えています。",
    ),
    "uiErrorRestoreFailed": MessageLookupByLibrary.simpleMessage(
      "バックアップの復元に失敗しました。未検証の技術詳細は表示していません。",
    ),
    "uiErrorRestoreIconSettings": MessageLookupByLibrary.simpleMessage(
      "以前のアイコン設定を復元できませんでした。",
    ),
    "uiErrorRestoreNotDirectory": MessageLookupByLibrary.simpleMessage(
      "復元先がディレクトリではありません。",
    ),
    "uiErrorRestoreOutsideRoot": MessageLookupByLibrary.simpleMessage(
      "復元先のパスがデータディレクトリの外にあります。",
    ),
    "uiErrorRestorePreviewFailed": MessageLookupByLibrary.simpleMessage(
      "信頼できる復元プレビューを準備できませんでした。バックアップ形式とローカルストレージを確認してください。",
    ),
    "uiErrorRestorePreviewStale": MessageLookupByLibrary.simpleMessage(
      "プレビューを開いている間に設定が変更されました。バックアップをもう一度プレビューしてください。",
    ),
    "uiErrorRestoreRedirectedPath": MessageLookupByLibrary.simpleMessage(
      "復元先にリダイレクトされたパスが含まれています。",
    ),
    "uiErrorRestoreRollbackIncomplete": MessageLookupByLibrary.simpleMessage(
      "復元に失敗し、ロールバックを完了できませんでした。データディレクトリに復旧スナップショットを保持しています。",
    ),
    "uiErrorRestoreRolledBack": MessageLookupByLibrary.simpleMessage(
      "復元に失敗しました。以前のファイルと設定を復元しました。",
    ),
    "uiErrorRestoreSaveFailed": MessageLookupByLibrary.simpleMessage(
      "復元した設定を保存できませんでした。",
    ),
    "uiErrorRestoreSnapshotLimit": MessageLookupByLibrary.simpleMessage(
      "ローカル復元スナップショットが 256 MiB を超えています。",
    ),
    "uiErrorRestoreSymbolicLink": MessageLookupByLibrary.simpleMessage(
      "復元先にシンボリックリンクが含まれています。",
    ),
    "uiErrorRollbackSaveFailed": MessageLookupByLibrary.simpleMessage(
      "ロールバック状態を保存できませんでした。",
    ),
    "uiErrorSaveIconSettings": MessageLookupByLibrary.simpleMessage(
      "アイコン設定を保存できませんでした。",
    ),
    "uiErrorSaveNodeOverrides": MessageLookupByLibrary.simpleMessage(
      "ローカルのノード上書き設定を保存できませんでした。再試行してください。",
    ),
    "uiErrorSpeedTestStartService": MessageLookupByLibrary.simpleMessage(
      "速度テストを実行する前にサービスを起動してください。",
    ),
    "uiErrorSpeedTestUnavailable": MessageLookupByLibrary.simpleMessage(
      "速度テストを利用できません。",
    ),
    "uiErrorUpdateNotificationIcon": MessageLookupByLibrary.simpleMessage(
      "通知アイコンを更新できませんでした。",
    ),
    "uiErrorWarpProbeTimeout": MessageLookupByLibrary.simpleMessage(
      "WARP プローブがタイムアウトしました。",
    ),
    "uiErrorWarpProbeUnavailable": MessageLookupByLibrary.simpleMessage(
      "WARP プローブを利用できません。",
    ),
    "uiErrorsFound": MessageLookupByLibrary.simpleMessage("エラーが見つかりました"),
    "uiEstimatedBudgetReached": MessageLookupByLibrary.simpleMessage(
      "予算到達の予測日",
    ),
    "uiEstimatedDailyAverage": MessageLookupByLibrary.simpleMessage(
      "1 日あたりの推定平均",
    ),
    "uiEveryday": MessageLookupByLibrary.simpleMessage("日常のネットワーク"),
    "uiExactByteDetails": MessageLookupByLibrary.simpleMessage("正確なバイト数の詳細"),
    "uiExcludesWARPAccountsHelperCredentialsRuntimeHistoryShared":
        MessageLookupByLibrary.simpleMessage(
          "WARP アカウント、ヘルパーの認証情報、実行履歴、共有ルールのキャッシュ、地理データ、システムのネットワーク状態は含まれません。外部プロバイダーには引き続きネットワーク接続が必要な場合があります。",
        ),
    "uiExclusionEmptyGroup": m136,
    "uiExpandNavigation": MessageLookupByLibrary.simpleMessage("ナビゲーションを展開"),
    "uiExportBackup": MessageLookupByLibrary.simpleMessage("バックアップをエクスポート"),
    "uiExportIncompleteBackup": MessageLookupByLibrary.simpleMessage(
      "不完全なバックアップをエクスポート",
    ),
    "uiFallbackGroup": MessageLookupByLibrary.simpleMessage("フォールバックグループ"),
    "uiFileIntegrityVerified": MessageLookupByLibrary.simpleMessage(
      "ファイルの整合性を確認済み",
    ),
    "uiFilterDomains": MessageLookupByLibrary.simpleMessage("ドメインを絞り込む"),
    "uiFluid": MessageLookupByLibrary.simpleMessage("滑らか"),
    "uiFluxoraProxyUsageOnThisDeviceReachedOf": m137,
    "uiFontSize": MessageLookupByLibrary.simpleMessage("文字サイズ"),
    "uiFormattingOnly": MessageLookupByLibrary.simpleMessage("書式のみの変更"),
    "uiFreezeView": MessageLookupByLibrary.simpleMessage("表示を固定"),
    "uiFrostStrength": MessageLookupByLibrary.simpleMessage("すりガラス効果の強さ"),
    "uiFrostedGlass": MessageLookupByLibrary.simpleMessage("すりガラス"),
    "uiGroupsMatchingCurrentDefinitions": MessageLookupByLibrary.simpleMessage(
      "現在の定義に一致するグループ",
    ),
    "uiH": MessageLookupByLibrary.simpleMessage("時間"),
    "uiHTTPSService": MessageLookupByLibrary.simpleMessage("HTTPS サービス"),
    "uiHaveFun": MessageLookupByLibrary.simpleMessage("Fluxora をお楽しみください"),
    "uiHighLatency": MessageLookupByLibrary.simpleMessage("遅延が大きい"),
    "uiHistory": MessageLookupByLibrary.simpleMessage("クエリ履歴"),
    "uiHistoryIsReadOnlyOfflineConnectTheService":
        MessageLookupByLibrary.simpleMessage(
          "オフラインでは履歴の閲覧のみ可能です。設定を変更するにはサービスに接続してください。",
        ),
    "uiHit": MessageLookupByLibrary.simpleMessage("ヒット"),
    "uiHorizontalPosition": MessageLookupByLibrary.simpleMessage("水平方向の位置"),
    "uiHourlyUsage": MessageLookupByLibrary.simpleMessage("時間帯別の通信量"),
    "uiIConfirmExportingSecretsInPlaintext":
        MessageLookupByLibrary.simpleMessage(
          "暗号化しないバックアップでは、認証情報やパスワードが漏れる可能性があることを理解しました。",
        ),
    "uiIPInformation": MessageLookupByLibrary.simpleMessage("IP 情報"),
    "uiIPv4Address": MessageLookupByLibrary.simpleMessage("IPv4 アドレス"),
    "uiIPv4IPv6UseSystemResolutionWithoutStartingThe":
        MessageLookupByLibrary.simpleMessage(
          "IPv4 / IPv6 はサービスを起動せずにシステムで解決します。その他の種類にはコアが必要です。結果はシステム DNS、hosts、VPN の影響を受ける場合があります。",
        ),
    "uiIPv6Address": MessageLookupByLibrary.simpleMessage("IPv6 アドレス"),
    "uiIconImageInvalid": MessageLookupByLibrary.simpleMessage(
      "読み取れる 2 MB 未満の画像を選択してください",
    ),
    "uiIconLibrary": MessageLookupByLibrary.simpleMessage("アイコンライブラリ"),
    "uiIconSetURL": MessageLookupByLibrary.simpleMessage("アイコンセットの URL"),
    "uiIconSetsCouldNotBeRead": MessageLookupByLibrary.simpleMessage(
      "アイコンセットを読み取れませんでした",
    ),
    "uiIconSetsCouldNotBeReadSavedData": m138,
    "uiIconSettingFailed": MessageLookupByLibrary.simpleMessage(
      "アイコンの設定に失敗しました",
    ),
    "uiIdentifiedOnly": MessageLookupByLibrary.simpleMessage("識別済みのみ"),
    "uiImportFile": MessageLookupByLibrary.simpleMessage("ファイルをインポート"),
    "uiImportIconSetFromURL": MessageLookupByLibrary.simpleMessage(
      "URL からアイコンセットをインポート",
    ),
    "uiImportImage": MessageLookupByLibrary.simpleMessage("画像をインポート"),
    "uiImportURL": MessageLookupByLibrary.simpleMessage("URL からインポート"),
    "uiIncludedAndExcludedData": MessageLookupByLibrary.simpleMessage(
      "含まれるデータと除外されるデータ",
    ),
    "uiIncludesSettingsProfileBodiesDownloadedProxyProviderCaches":
        MessageLookupByLibrary.simpleMessage(
          "設定、プロファイル本体、ダウンロード済みのプロキシプロバイダーのキャッシュ、スクリプト、チェーン設定、ノードの上書き設定、アイコン集が含まれます。",
        ),
    "uiIncompleteBackupOrInvalidConfiguration":
        MessageLookupByLibrary.simpleMessage("バックアップが不完全、または設定が無効です"),
    "uiIncompleteRecordsQuotaAlertsAreSuppressed":
        MessageLookupByLibrary.simpleMessage("記録が不完全なため、容量の警告を停止しています。"),
    "uiInitiatorNotProvided": MessageLookupByLibrary.simpleMessage("開始元：情報なし"),
    "uiInterfaceMaterial": MessageLookupByLibrary.simpleMessage("インターフェースの質感"),
    "uiInvalidRegularExpression": MessageLookupByLibrary.simpleMessage(
      "無効な正規表現",
    ),
    "uiIpSourcesUnavailable": MessageLookupByLibrary.simpleMessage(
      "どの公開 IP サービスからも有効なデータが返されませんでした。",
    ),
    "uiItems": MessageLookupByLibrary.simpleMessage("件"),
    "uiKeepsGlobalHistory": MessageLookupByLibrary.simpleMessage("全体の履歴を保持"),
    "uiKeepsSessionCountersAndAppRecords": MessageLookupByLibrary.simpleMessage(
      "今回のカウントとアプリの記録を保持",
    ),
    "uiLastObservation": MessageLookupByLibrary.simpleMessage("最終観測"),
    "uiLastSaved": MessageLookupByLibrary.simpleMessage("最終保存"),
    "uiLatencyNotTested": MessageLookupByLibrary.simpleMessage("遅延は未テスト"),
    "uiLatencyTestFailed": MessageLookupByLibrary.simpleMessage("遅延テストに失敗しました"),
    "uiLaunchAnimation": MessageLookupByLibrary.simpleMessage("起動時のアニメーション"),
    "uiLegacyBackupsFromOtherClientsImportProfilesOnly":
        MessageLookupByLibrary.simpleMessage(
          "他のクライアントの旧形式バックアップからは、プロファイルのみをインポートします。",
        ),
    "uiLegacyFormatNoIntegrityManifest": MessageLookupByLibrary.simpleMessage(
      "旧形式：整合性検証用のマニフェストなし",
    ),
    "uiLensStrength": MessageLookupByLibrary.simpleMessage("レンズ効果の強さ"),
    "uiLifetimeTraffic": MessageLookupByLibrary.simpleMessage("累計通信量"),
    "uiLightIcon": MessageLookupByLibrary.simpleMessage("ライトアイコン"),
    "uiLine": MessageLookupByLibrary.simpleMessage("行"),
    "uiLiquidGlass": MessageLookupByLibrary.simpleMessage("リキッドガラス"),
    "uiLive": MessageLookupByLibrary.simpleMessage("リアルタイム"),
    "uiLiveSpeed": MessageLookupByLibrary.simpleMessage("リアルタイム速度"),
    "uiLoadingConfigurationOptions": MessageLookupByLibrary.simpleMessage(
      "設定オプションを読み込み中",
    ),
    "uiLoadingConnections": MessageLookupByLibrary.simpleMessage("接続を読み込み中…"),
    "uiLocateCurrentNode": MessageLookupByLibrary.simpleMessage("現在のノードへ移動"),
    "uiLockedResumeAutomaticSelection": MessageLookupByLibrary.simpleMessage(
      "固定中 · 自動選択に戻す",
    ),
    "uiLockedTapAgainToResumeAutomaticSelection":
        MessageLookupByLibrary.simpleMessage("固定中 · もう一度タップすると自動選択に戻ります"),
    "uiLookingUp": MessageLookupByLibrary.simpleMessage("検索中…"),
    "uiLookup": MessageLookupByLibrary.simpleMessage("手動照会"),
    "uiLookupCancelled": MessageLookupByLibrary.simpleMessage("検索をキャンセルしました。"),
    "uiLookupComplete": MessageLookupByLibrary.simpleMessage("検索完了"),
    "uiMailServer": MessageLookupByLibrary.simpleMessage("メールサーバー"),
    "uiManualLockResumeAutomatic": MessageLookupByLibrary.simpleMessage(
      "手動で固定中 · 自動選択に戻す",
    ),
    "uiMatchIconByName": MessageLookupByLibrary.simpleMessage("名前でアイコンを照合"),
    "uiMatchedRule": MessageLookupByLibrary.simpleMessage("一致したルール"),
    "uiMilliseconds": m139,
    "uiMiss": MessageLookupByLibrary.simpleMessage("ミス"),
    "uiMissingOrInvalidContentsBlockRestore":
        MessageLookupByLibrary.simpleMessage("内容が不足しているか無効なため、復元できません。"),
    "uiMonochromeFTintedByTheSystem": MessageLookupByLibrary.simpleMessage(
      "単色の F。色はシステムが設定します。",
    ),
    "uiMonth": MessageLookupByLibrary.simpleMessage("月"),
    "uiMonthlyHistory": MessageLookupByLibrary.simpleMessage("月別の履歴"),
    "uiMonthlyStartDay": MessageLookupByLibrary.simpleMessage("毎月の開始日（1～31）"),
    "uiMoreDifferences": m140,
    "uiMoreIssues": m141,
    "uiMoreProfiles": m142,
    "uiMotion": MessageLookupByLibrary.simpleMessage("アニメーション"),
    "uiMotionIntensity": MessageLookupByLibrary.simpleMessage("アニメーションの強さ"),
    "uiMtuRange": MessageLookupByLibrary.simpleMessage(
      "MTU は 1280～65535 の範囲で入力してください",
    ),
    "uiNTPOverride": MessageLookupByLibrary.simpleMessage("NTP の上書き"),
    "uiNXDOMAINTheDomainDoesNotExist": MessageLookupByLibrary.simpleMessage(
      "NXDOMAIN · ドメインが存在しません。",
    ),
    "uiNameNotFound": MessageLookupByLibrary.simpleMessage("ドメインが存在しません"),
    "uiNetworkCellular": MessageLookupByLibrary.simpleMessage("モバイルネットワーク"),
    "uiNetworkEthernet": MessageLookupByLibrary.simpleMessage("有線ネットワーク"),
    "uiNetworkFixFailed": m143,
    "uiNextPage": MessageLookupByLibrary.simpleMessage("次のページ"),
    "uiNextPeriod": MessageLookupByLibrary.simpleMessage("次の期間"),
    "uiNoAppRecords": MessageLookupByLibrary.simpleMessage("アプリの記録はありません"),
    "uiNoConfirmedErrors": MessageLookupByLibrary.simpleMessage(
      "確定したエラーはありません",
    ),
    "uiNoDestinationsSavedHistoryIsKeptWhenOff":
        MessageLookupByLibrary.simpleMessage("接続先は保存しません。オフにしても履歴は保持されます。"),
    "uiNoIconsFound": MessageLookupByLibrary.simpleMessage("アイコンが見つかりません"),
    "uiNoLiveTraffic": MessageLookupByLibrary.simpleMessage("現在の通信はありません"),
    "uiNoMatchingObservedConnections": MessageLookupByLibrary.simpleMessage(
      "該当する接続は観測されていません",
    ),
    "uiNoMatchingRecords": MessageLookupByLibrary.simpleMessage(
      "一致する記録はありません。",
    ),
    "uiNoNamedProviderUsesProfileDNSAndroidManages":
        MessageLookupByLibrary.simpleMessage(
          "プロバイダーが指定されていません。プロファイルの DNS を使用します。自動モードは Android が管理します。",
        ),
    "uiNoRecords": MessageLookupByLibrary.simpleMessage("記録なし"),
    "uiNoRecordsOfThisType": MessageLookupByLibrary.simpleMessage(
      "この種類のレコードはありません",
    ),
    "uiNoRecordsYet": MessageLookupByLibrary.simpleMessage("まだ記録がありません"),
    "uiNoRecordsYetStartRecordingThenBrowseNormally":
        MessageLookupByLibrary.simpleMessage(
          "まだ記録がありません。記録を開始してから通常どおり閲覧してください。",
        ),
    "uiNoSettings": MessageLookupByLibrary.simpleMessage("設定項目はありません"),
    "uiNoTrendRecorded": MessageLookupByLibrary.simpleMessage("推移の記録はありません"),
    "uiNode": m144,
    "uiNodePath": MessageLookupByLibrary.simpleMessage("パス"),
    "uiNodesAndProviders": MessageLookupByLibrary.simpleMessage("ノードとプロバイダー"),
    "uiNotAvailableFromOS": MessageLookupByLibrary.simpleMessage(
      "OS から提供されていません",
    ),
    "uiNotCached": MessageLookupByLibrary.simpleMessage("キャッシュしません"),
    "uiNotProvided": MessageLookupByLibrary.simpleMessage("情報なし"),
    "uiNotRecorded": MessageLookupByLibrary.simpleMessage("未記録"),
    "uiNotificationSmallIcon": MessageLookupByLibrary.simpleMessage(
      "通知用の小さいアイコン",
    ),
    "uiNotifiedThisCycle": MessageLookupByLibrary.simpleMessage("今期は通知済み"),
    "uiNow": MessageLookupByLibrary.simpleMessage("現在"),
    "uiObservedPath": MessageLookupByLibrary.simpleMessage("観測された経路"),
    "uiObservedTerminal": m145,
    "uiOffLiveSpeedIsUnaffected": MessageLookupByLibrary.simpleMessage(
      "オフ · リアルタイム速度には影響しません",
    ),
    "uiOffThisDeviceOnly": MessageLookupByLibrary.simpleMessage(
      "オフ · このデバイスのみ",
    ),
    "uiOfflineHistory": MessageLookupByLibrary.simpleMessage("オフラインの履歴"),
    "uiOmitSecretsAndSubscriptionURLs": MessageLookupByLibrary.simpleMessage(
      "秘密情報と購読 URL は含めないでください",
    ),
    "uiOnlyAppAttributionIsClearedGlobalHistoryIs":
        MessageLookupByLibrary.simpleMessage(
          "ローカルのアプリ別の内訳のみを消去します。全体の履歴は保持されます。",
        ),
    "uiOnlyFluxoraProxyTrafficOnThisDeviceNot":
        MessageLookupByLibrary.simpleMessage(
          "このデバイスの Fluxora プロキシ通信量のみが対象です。通信事業者のプランやサブスクリプションの残量ではありません。",
        ),
    "uiOnlyFormattingCommentsOrMappingKeyOrderChanged":
        MessageLookupByLibrary.simpleMessage(
          "書式、コメント、またはマッピングキーの順序のみが変更されています。解析後の内容は同一です。",
        ),
    "uiOnlyThisAppSHistoryAndSessionCounters":
        MessageLookupByLibrary.simpleMessage(
          "このアプリの履歴と今回のカウントのみを消去します。全体の履歴は保持されます。",
        ),
    "uiOrderMayAffectBehavior": MessageLookupByLibrary.simpleMessage(
      " · 順序が動作に影響する場合があります",
    ),
    "uiOtherRules": MessageLookupByLibrary.simpleMessage("その他のルール"),
    "uiOtherSettings": MessageLookupByLibrary.simpleMessage("その他の設定"),
    "uiOverrideCandidatePartial": MessageLookupByLibrary.simpleMessage(
      "上書き候補（一部）",
    ),
    "uiPREPreview": MessageLookupByLibrary.simpleMessage("PRE · プレビュー"),
    "uiPaddingBytes": m146,
    "uiPageBackground": MessageLookupByLibrary.simpleMessage("ページの背景"),
    "uiPagePreview": MessageLookupByLibrary.simpleMessage("ページのプレビュー"),
    "uiPartial": MessageLookupByLibrary.simpleMessage(" · 一部の記録のみ"),
    "uiPartialRecordsObservedTrafficOnly": MessageLookupByLibrary.simpleMessage(
      "一部の記録のみ：観測済みの通信量が対象です",
    ),
    "uiPathUnavailable": MessageLookupByLibrary.simpleMessage("経路情報なし"),
    "uiPause": MessageLookupByLibrary.simpleMessage("記録を一時停止"),
    "uiPeakDay": MessageLookupByLibrary.simpleMessage("最大通信量の日"),
    "uiPeakHour": MessageLookupByLibrary.simpleMessage("ピーク時間帯"),
    "uiPeakMonth": MessageLookupByLibrary.simpleMessage("最大通信量の月"),
    "uiPerRecordedDay": MessageLookupByLibrary.simpleMessage("記録済み日の平均"),
    "uiPerRecordedHour": MessageLookupByLibrary.simpleMessage("記録済み時間帯の平均"),
    "uiPerRecordedMonth": MessageLookupByLibrary.simpleMessage("記録済み月の平均"),
    "uiPerSecond": MessageLookupByLibrary.simpleMessage("毎秒"),
    "uiPeriodChange": MessageLookupByLibrary.simpleMessage("期間の変化"),
    "uiPreflightFindings": m147,
    "uiPreviewLaunch": MessageLookupByLibrary.simpleMessage("起動画面をプレビュー"),
    "uiPreviewOnlyNotApplied": MessageLookupByLibrary.simpleMessage(
      "プレビューのみ · 未適用",
    ),
    "uiPreviewOnlyNothingApplied": MessageLookupByLibrary.simpleMessage(
      "プレビューのみ — まだ適用されていません",
    ),
    "uiPreviewRestore": MessageLookupByLibrary.simpleMessage("復元内容をプレビュー"),
    "uiPreviewShortenedCopyTheFullResultsToInspect":
        MessageLookupByLibrary.simpleMessage(
          "プレビューを短縮しました。確認するには完全な結果をコピーしてください。",
        ),
    "uiPreviousPage": MessageLookupByLibrary.simpleMessage("前のページ"),
    "uiPreviousPeriod": MessageLookupByLibrary.simpleMessage("前の期間"),
    "uiPriorityFailed": m148,
    "uiPrivateDnsRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "プライベート DNS を更新できませんでした。有効にしたまま再接続して、もう一度お試しください。",
    ),
    "uiPrivateNetwork": MessageLookupByLibrary.simpleMessage(
      "LAN／プライベートネットワーク",
    ),
    "uiProbeResponded": MessageLookupByLibrary.simpleMessage("遅延テストの応答あり"),
    "uiProcessPath": MessageLookupByLibrary.simpleMessage("プロセスのパス"),
    "uiProcessRuleScope": MessageLookupByLibrary.simpleMessage(
      "Core は大文字小文字や UID を区別せずこのパスに一致します。他の一致するプロセスにも影響する場合があります。",
    ),
    "uiProcessingBackupOperation": MessageLookupByLibrary.simpleMessage(
      "バックアップ操作を処理中",
    ),
    "uiProfilesScripts": m149,
    "uiProtocolDetails": MessageLookupByLibrary.simpleMessage("プロトコルの詳細"),
    "uiProviderInvalid": MessageLookupByLibrary.simpleMessage(
      "プロキシプロバイダーの設定が無効です",
    ),
    "uiProviderNodeAmbiguous": m150,
    "uiProviderNodeCycle": m151,
    "uiProviderNodeMissing": m152,
    "uiProxyService": MessageLookupByLibrary.simpleMessage("プロキシサービス"),
    "uiProxyUsageReminder": MessageLookupByLibrary.simpleMessage("プロキシ通信量の通知"),
    "uiQuery": MessageLookupByLibrary.simpleMessage("クエリ"),
    "uiQueryDetails": MessageLookupByLibrary.simpleMessage("クエリの詳細"),
    "uiQuerySentToGoogle": MessageLookupByLibrary.simpleMessage(
      "Google に送信するクエリ",
    ),
    "uiQueryThisDomain": MessageLookupByLibrary.simpleMessage(
      "このドメインの DNS を照会",
    ),
    "uiQuickSettings": MessageLookupByLibrary.simpleMessage("クイック設定"),
    "uiQuickStartFailed": m153,
    "uiREFUSEDTheDNSServerRefusedTheQuery":
        MessageLookupByLibrary.simpleMessage("REFUSED · DNS サーバーがクエリを拒否しました。"),
    "uiReading": MessageLookupByLibrary.simpleMessage("読みやすさ"),
    "uiReadingSystemSettings": MessageLookupByLibrary.simpleMessage(
      "システム設定を読み込み中…",
    ),
    "uiRecordAppTraffic": MessageLookupByLibrary.simpleMessage("アプリの通信量を記録"),
    "uiRecordType": MessageLookupByLibrary.simpleMessage("レコード種別"),
    "uiRecorded": MessageLookupByLibrary.simpleMessage("記録済み"),
    "uiRecordedByCoreForThisConnectionNotA":
        MessageLookupByLibrary.simpleMessage(
          "この接続についてコアが記録した情報です。完全な物理経路やパブリックネットワークへの出口を示すものではありません。",
        ),
    "uiRecording": MessageLookupByLibrary.simpleMessage("記録中"),
    "uiRecordingPaused": MessageLookupByLibrary.simpleMessage("記録を一時停止中"),
    "uiRecordingSince": MessageLookupByLibrary.simpleMessage("記録開始"),
    "uiRecordsFound": m154,
    "uiRecordsUntilPausedOrTheCoreStopsKeeps":
        MessageLookupByLibrary.simpleMessage(
          "一時停止するかコアが停止するまで記録します。コアへの DNS リクエストは最大 300 件、直近 10 分間をメモリに保持します。手動照会とアプリ独自の暗号化 DNS は対象外です。",
        ),
    "uiReducedEffects": MessageLookupByLibrary.simpleMessage("効果を抑制 · ぼかしなし"),
    "uiRefreshFailedShowingTheLastSnapshot":
        MessageLookupByLibrary.simpleMessage("更新に失敗しました。前回の状態を表示しています。"),
    "uiRefused": MessageLookupByLibrary.simpleMessage("クエリ拒否"),
    "uiRegularExpression": MessageLookupByLibrary.simpleMessage("正規表現"),
    "uiRejectTarget": MessageLookupByLibrary.simpleMessage("拒否"),
    "uiReminderQuotaGiB": MessageLookupByLibrary.simpleMessage("通知用の容量（GiB）"),
    "uiReminderSettingsCouldNotBeReadOrSaved":
        MessageLookupByLibrary.simpleMessage(
          "通知設定を読み取りまたは保存できませんでした。もう一度お試しください。",
        ),
    "uiRemoveCurrentSet": MessageLookupByLibrary.simpleMessage("現在のセットを削除"),
    "uiRemoveIconFailed": MessageLookupByLibrary.simpleMessage(
      "アイコンを削除できませんでした",
    ),
    "uiReordered": MessageLookupByLibrary.simpleMessage("順序の変更"),
    "uiReplaceImage": MessageLookupByLibrary.simpleMessage("画像を置き換える"),
    "uiRequestCancelled": MessageLookupByLibrary.simpleMessage(
      "リクエストをキャンセルしました",
    ),
    "uiRequired": MessageLookupByLibrary.simpleMessage("必須"),
    "uiResetBackground": MessageLookupByLibrary.simpleMessage("背景をリセット"),
    "uiResetLocalReminder": MessageLookupByLibrary.simpleMessage(
      "ローカルの通知設定をリセット",
    ),
    "uiResetSession": MessageLookupByLibrary.simpleMessage("今回のカウントをリセット"),
    "uiResolutionFailed": MessageLookupByLibrary.simpleMessage("名前解決に失敗しました"),
    "uiResolutionInspection": MessageLookupByLibrary.simpleMessage("名前解決と識別"),
    "uiResolutionTimedOut": MessageLookupByLibrary.simpleMessage(
      "名前解決がタイムアウトしました",
    ),
    "uiResolved": MessageLookupByLibrary.simpleMessage("名前解決済み"),
    "uiResolvedRecords": MessageLookupByLibrary.simpleMessage("取得したレコード"),
    "uiResolver": MessageLookupByLibrary.simpleMessage("リゾルバー"),
    "uiResponseCodeAuthorityAndEDNSOptions":
        MessageLookupByLibrary.simpleMessage("応答コード、権威レコード、EDNS オプション"),
    "uiRestorePreview": MessageLookupByLibrary.simpleMessage("復元のプレビュー"),
    "uiResult": MessageLookupByLibrary.simpleMessage("結果"),
    "uiResumeUpdates": MessageLookupByLibrary.simpleMessage("更新を再開"),
    "uiRetryReadingSystemIcon": MessageLookupByLibrary.simpleMessage(
      "システムアイコンの読み取りを再試行",
    ),
    "uiReuseConnections": MessageLookupByLibrary.simpleMessage("接続を再利用"),
    "uiReviewingConfiguration": MessageLookupByLibrary.simpleMessage("設定を確認中"),
    "uiRoutingModeChanged": MessageLookupByLibrary.simpleMessage(
      "ルーティングモードが変更されました。切り替えカードを開き直してください。",
    ),
    "uiRoutingTools": MessageLookupByLibrary.simpleMessage("ルーティングツール"),
    "uiRuleUnavailable": MessageLookupByLibrary.simpleMessage("ルール情報なし"),
    "uiRulesAndProviders": MessageLookupByLibrary.simpleMessage("ルールとプロバイダー"),
    "uiSAgo": MessageLookupByLibrary.simpleMessage("60 秒前"),
    "uiSaveInAppIcon": MessageLookupByLibrary.simpleMessage("アプリ内アイコンを保存"),
    "uiSavedColours": MessageLookupByLibrary.simpleMessage("保存済みの配色"),
    "uiSavedLocallyHistoryIsKeptWhenOff": MessageLookupByLibrary.simpleMessage(
      "ローカルに保存します。オフにしても履歴は保持されます。",
    ),
    "uiSavedRaw": MessageLookupByLibrary.simpleMessage("保存済みの元の設定"),
    "uiSavedRawConfigurationEditorDraftOverridesAndRuntime":
        MessageLookupByLibrary.simpleMessage(
          "保存済みの元の設定 → エディターの下書き。上書き処理と実行時検証は未実行です。",
        ),
    "uiSavedRawConfigurationLocalOverrideCandidateIncludesNode":
        MessageLookupByLibrary.simpleMessage(
          "保存済みの元の設定 → ローカルの上書き候補。ノード、ルール、有効な DNS の上書きを含みます。スクリプト、集約、プラットフォーム別の修正は未実行です。",
        ),
    "uiSavesTheInAppIconDynamicInstalledApp":
        MessageLookupByLibrary.simpleMessage(
          "アプリ内のアイコンを保存します。このプラットフォームでは、インストール済みアプリのアイコンを動的に変更できません。",
        ),
    "uiScanForUpToSecondsCancelAnytimeOnly":
        MessageLookupByLibrary.simpleMessage(
          "スキャンは最大 90 秒で、いつでもキャンセルできます。現在のネットワークで検証済みの WARP 出口のみを表示します。",
        ),
    "uiScanUnsupported": MessageLookupByLibrary.simpleMessage(
      "このデバイスはスキャンに対応していません。",
    ),
    "uiSchema": MessageLookupByLibrary.simpleMessage("形式バージョン"),
    "uiScriptContentMissing": m155,
    "uiScriptExcerpt": m156,
    "uiSearchAppNameOrID": MessageLookupByLibrary.simpleMessage(
      "アプリ名または ID を検索",
    ),
    "uiSearchIcons": MessageLookupByLibrary.simpleMessage("アイコンを検索"),
    "uiSecretChangedHidden": MessageLookupByLibrary.simpleMessage(
      " · 機密情報が変更されました（非表示）",
    ),
    "uiSecretChangedValuesAreHidden": MessageLookupByLibrary.simpleMessage(
      "機密情報が変更されています。値は非表示です。",
    ),
    "uiSelectThisProfileToTestLatency": MessageLookupByLibrary.simpleMessage(
      "このプロファイルを選択すると遅延をテストできます",
    ),
    "uiSelectedConfirmedByCore": MessageLookupByLibrary.simpleMessage(
      "選択済み · Core が確認済み",
    ),
    "uiSelectedNotConfirmedByARunningCore":
        MessageLookupByLibrary.simpleMessage("選択済み · 実行中の Core による確認は未完了"),
    "uiService": MessageLookupByLibrary.simpleMessage("サービス"),
    "uiServiceIcons": MessageLookupByLibrary.simpleMessage("サービスアイコン"),
    "uiServiceLocation": MessageLookupByLibrary.simpleMessage("サービスの場所"),
    "uiSession": MessageLookupByLibrary.simpleMessage("今回"),
    "uiSessionAppUsage": MessageLookupByLibrary.simpleMessage("今回のアプリ通信量"),
    "uiSessionTotal": MessageLookupByLibrary.simpleMessage("今回 · 総通信量"),
    "uiSessionTotal2": MessageLookupByLibrary.simpleMessage("今回の合計"),
    "uiSettingsAndReferences": MessageLookupByLibrary.simpleMessage("設定と参照"),
    "uiSettingsCouldNotBeSavedPleaseRetry":
        MessageLookupByLibrary.simpleMessage("設定を保存できませんでした。もう一度お試しください。"),
    "uiShareOfObservedAppTraffic": MessageLookupByLibrary.simpleMessage(
      "観測済みアプリ通信量に占める割合",
    ),
    "uiShared": MessageLookupByLibrary.simpleMessage("共有"),
    "uiSharedAcrossHomeProxiesProfilesAndSettings":
        MessageLookupByLibrary.simpleMessage("ホーム、プロキシ、プロファイル、設定で共通の背景を使用"),
    "uiSharedUIDRecordedAsAGroupIndividualApps":
        MessageLookupByLibrary.simpleMessage(
          "共有 UID はまとめて記録されるため、個々のアプリに分けられません。現在のインストール状況は未確認です。",
        ),
    "uiShowMore": MessageLookupByLibrary.simpleMessage("さらに表示"),
    "uiShowMore2": m157,
    "uiShowSelectedNodeInNotification": MessageLookupByLibrary.simpleMessage(
      "通知に選択したノードを表示",
    ),
    "uiShowSubscriptionInNotification": MessageLookupByLibrary.simpleMessage(
      "通知に購読を表示",
    ),
    "uiShowingTheFirstFindings": MessageLookupByLibrary.simpleMessage(
      "最初の 20 件の指摘を表示しています。",
    ),
    "uiShownInAboutThemePreviewsAndTheDesktop":
        MessageLookupByLibrary.simpleMessage(
          "アプリ情報、テーマのプレビュー、デスクトップ版のサイドバーに表示されます。",
        ),
    "uiShownInTheAppAndAvailableAsA": MessageLookupByLibrary.simpleMessage(
      "アプリ内に表示され、ホーム画面のショートカットにも使えます。",
    ),
    "uiSince": MessageLookupByLibrary.simpleMessage("開始"),
    "uiSnellV6Mode": MessageLookupByLibrary.simpleMessage("Snell v6 モード"),
    "uiSnellV6PSKMustBeBytes": MessageLookupByLibrary.simpleMessage(
      "Snell v6 の PSK は 12～255 バイトで指定してください",
    ),
    "uiSomeSubscriptionSourcesHaveNoNodesYet":
        MessageLookupByLibrary.simpleMessage("一部のサブスクリプションソースにはまだノードがありません"),
    "uiSourceAndLicense": MessageLookupByLibrary.simpleMessage("出典とライセンス"),
    "uiSources": MessageLookupByLibrary.simpleMessage("3 件の購読"),
    "uiSpeedTest": MessageLookupByLibrary.simpleMessage("速度テスト"),
    "uiSpeedTestUnanswered": MessageLookupByLibrary.simpleMessage(
      "コアが速度テストに応答しませんでした。",
    ),
    "uiSpeedTrend": MessageLookupByLibrary.simpleMessage("速度の推移"),
    "uiStartRecording": MessageLookupByLibrary.simpleMessage("記録を開始"),
    "uiStartTheServiceBeforeRecording": MessageLookupByLibrary.simpleMessage(
      "記録を始める前にサービスを起動してください。",
    ),
    "uiStartsANewSessionDisplayBaselineHistoryAnd":
        MessageLookupByLibrary.simpleMessage(
          "現在の時点を基準に今回の表示カウントを再開します。履歴と接続は保持されます。",
        ),
    "uiStatisticsAreUnavailableOrOnlyPartlyRecoveredPlease":
        MessageLookupByLibrary.simpleMessage(
          "統計が利用できないか、一部のみ復元されています。もう一度お試しください。",
        ),
    "uiStatisticsOptions": MessageLookupByLibrary.simpleMessage("統計オプション"),
    "uiStatisticsUnavailableShowingSavedRecords":
        MessageLookupByLibrary.simpleMessage("統計を利用できません。保存済みの記録を表示しています。"),
    "uiStatusUnknown": MessageLookupByLibrary.simpleMessage("状態不明"),
    "uiSuccessful": MessageLookupByLibrary.simpleMessage("成功"),
    "uiSupportAbout": MessageLookupByLibrary.simpleMessage("サポートとアプリ情報"),
    "uiSwipeUpToHideDownToShow": MessageLookupByLibrary.simpleMessage(
      "上にスワイプして隠し、下にスワイプして表示",
    ),
    "uiTerminalNodeUnknown": MessageLookupByLibrary.simpleMessage("終端ノード不明"),
    "uiTestingLatency": MessageLookupByLibrary.simpleMessage("遅延をテスト中"),
    "uiTextRecord": MessageLookupByLibrary.simpleMessage("テキストレコード"),
    "uiTheControllerReturnedAnInvalidDNSResponse":
        MessageLookupByLibrary.simpleMessage("コントローラーから無効な DNS 応答が返されました。"),
    "uiTheCoreCouldNotCompleteTheLookupCheck":
        MessageLookupByLibrary.simpleMessage(
          "コアで検索を完了できませんでした。DNS 設定を確認して再試行してください。",
        ),
    "uiTheCoreIsUnavailableLookUpIPv4IPv6": MessageLookupByLibrary.simpleMessage(
      "コアを利用できません。システムのリゾルバーで IPv4 / IPv6 アドレスを検索するか、サービスを起動してコアの結果を取得してください。",
    ),
    "uiTheDNSServerFailedToResolveTheName":
        MessageLookupByLibrary.simpleMessage(
          "DNS サーバーが名前を解決できませんでした（SERVFAIL）。別のリゾルバーと比較してください。",
        ),
    "uiTheDisplayLimitWasReachedChecksStillCovered":
        MessageLookupByLibrary.simpleMessage("表示上限に達しましたが、設定全体の検証は行われています。"),
    "uiTheLauncherDeclinedTheShortcutRequest":
        MessageLookupByLibrary.simpleMessage("ランチャーがショートカットの作成要求を拒否しました"),
    "uiTheLocalControllerIsUnavailableOrItsActive":
        MessageLookupByLibrary.simpleMessage(
          "ローカルコントローラーを利用できないか、有効なエンドポイントと認証情報が準備されていません。",
        ),
    "uiTheLookupTimedOutRetryOrCheckThe": MessageLookupByLibrary.simpleMessage(
      "検索がタイムアウトしました。再試行するか、現在の DNS 設定を確認してください。",
    ),
    "uiTheOperationDidNotFinishCheckTheFile":
        MessageLookupByLibrary.simpleMessage(
          "操作が完了しませんでした。ファイルとストレージの権限を確認して、再試行してください。",
        ),
    "uiTheRequestTimedOutRecordingStatusIsUnavailable":
        MessageLookupByLibrary.simpleMessage(
          "リクエストがタイムアウトしました。記録状態を取得できません。再試行してください。",
        ),
    "uiTheResponseHasTheTCFlagAnswersMay": MessageLookupByLibrary.simpleMessage(
      "応答に TC フラグがあります。回答が不完全な場合があります。",
    ),
    "uiTheSourceIsTheAggregateBaseSubscriptionThe":
        MessageLookupByLibrary.simpleMessage(
          "元の設定は集約のベースとなるサブスクリプションです。完全な集約結果は不明です。",
        ),
    "uiTheSystemCouldNotResolveThisAddressCheck":
        MessageLookupByLibrary.simpleMessage(
          "システムでこのアドレスを解決できませんでした。ネットワークを確認するか、別のアドレス種別を試すか、サービスを起動して DNS リゾルバーを比較してください。",
        ),
    "uiThisCoreDoesNotProvideTheDNSQuery": MessageLookupByLibrary.simpleMessage(
      "このコアは DNS クエリ API を提供していません。",
    ),
    "uiThisCoreDoesNotSupportThisRecordType":
        MessageLookupByLibrary.simpleMessage("このコアはこのレコード種別に対応していません。"),
    "uiTimeNewestFirst": MessageLookupByLibrary.simpleMessage("時刻：新しい順"),
    "uiTimeOldestFirst": MessageLookupByLibrary.simpleMessage("時刻：古い順"),
    "uiToolsResources": MessageLookupByLibrary.simpleMessage("ツールとリソース"),
    "uiTotal": MessageLookupByLibrary.simpleMessage("合計"),
    "uiTraffic": MessageLookupByLibrary.simpleMessage("通信量"),
    "uiTrafficSettings": MessageLookupByLibrary.simpleMessage("通信量の設定"),
    "uiTrafficTrend": MessageLookupByLibrary.simpleMessage("通信量の推移"),
    "uiTrafficTrendUseLeftAndRightArrowsTo":
        MessageLookupByLibrary.simpleMessage("通信量の推移。左右の矢印キーで選択できます。"),
    "uiTrayIcon": MessageLookupByLibrary.simpleMessage("トレイアイコン"),
    "uiType": MessageLookupByLibrary.simpleMessage("種類"),
    "uiUnableToLoadOptions": MessageLookupByLibrary.simpleMessage(
      "オプションを読み込めません",
    ),
    "uiUnableToStartTheProbeCheckThatThe": MessageLookupByLibrary.simpleMessage(
      "検査を開始できません。サービスが起動しており、ネットワークが利用可能か確認してください。",
    ),
    "uiUnassignedDateAllTime": MessageLookupByLibrary.simpleMessage(
      "日付未割り当て（累計）",
    ),
    "uiUnavailableCheckTheNetworkAndTapToRetry":
        MessageLookupByLibrary.simpleMessage(
          "読み取れません。ネットワークを確認し、タップして再試行してください。",
        ),
    "uiUnidentifiedTrafficIsNotAssignedToOtherApps":
        MessageLookupByLibrary.simpleMessage("識別できない通信量は、他のアプリに割り当てません。"),
    "uiUnknownHelperError": MessageLookupByLibrary.simpleMessage(
      "補助サービスで不明なエラーが発生しました",
    ),
    "uiUnknownSource": MessageLookupByLibrary.simpleMessage("不明な送信元"),
    "uiUnlimitedTraffic": MessageLookupByLibrary.simpleMessage("通信量無制限"),
    "uiUnofficialQureStyleSVGSetByAaANDkkReference":
        MessageLookupByLibrary.simpleMessage(
          "aaANDkk による非公式の Qure Style SVG セットです。参考・描き直しアイコンは学習用であり、商用利用はできません。第三者の素材にはそれぞれのライセンスが適用されます。",
        ),
    "uiUnshaped": MessageLookupByLibrary.simpleMessage("整形なし"),
    "uiUpdateTheCoreToAVersionThatSupports":
        MessageLookupByLibrary.simpleMessage("DNS 履歴に対応したバージョンにコアを更新してください。"),
    "uiUpdating": MessageLookupByLibrary.simpleMessage("更新中"),
    "uiUpstreamDNSNotProvided": MessageLookupByLibrary.simpleMessage(
      "上流 DNS：情報なし",
    ),
    "uiUrlTestGroup": MessageLookupByLibrary.simpleMessage("遅延による自動選択"),
    "uiUsageAnalysis": MessageLookupByLibrary.simpleMessage("使用状況の分析"),
    "uiUseAutomaticMatch": MessageLookupByLibrary.simpleMessage("自動照合に戻す"),
    "uiUseGroup": m158,
    "uiUsePreset": MessageLookupByLibrary.simpleMessage("プリセットを使う"),
    "uiUseSystemAddressLookup": MessageLookupByLibrary.simpleMessage(
      "システムでアドレスを検索",
    ),
    "uiUsesTheCoreDNSCacheAndPoliciesSee": MessageLookupByLibrary.simpleMessage(
      "コアの DNS キャッシュとポリシーを使用します。Fake-IP の応答は履歴で確認してください。",
    ),
    "uiUsesTheLastDayOfShorterMonthsCalendar":
        MessageLookupByLibrary.simpleMessage(
          "その日付がない月は月末日を使用します。暦月の統計は変更されません。",
        ),
    "uiUsesThisResolverForOneLookupWithoutChanging":
        MessageLookupByLibrary.simpleMessage(
          "プロファイルを変更せず、このリゾルバーを 1 回の検索に使用します。コアサービスが必要です。",
        ),
    "uiValidationDoesNotGuaranteeRuntimeSuccessScriptsWere":
        MessageLookupByLibrary.simpleMessage(
          "検証に通っても正常に動作するとは限りません。スクリプトは実行していません。信頼できるバックアップのみを復元してください。",
        ),
    "uiVerticalPosition": MessageLookupByLibrary.simpleMessage("垂直方向の位置"),
    "uiViewBackup": MessageLookupByLibrary.simpleMessage("バックアップを表示"),
    "uiViewBackups": MessageLookupByLibrary.simpleMessage("バックアップを表示"),
    "uiWaitingForDNSRequests": MessageLookupByLibrary.simpleMessage(
      "DNS リクエストを待機中…",
    ),
    "uiWaitingForSamples": MessageLookupByLibrary.simpleMessage("サンプルを待機中"),
    "uiWakeLock": MessageLookupByLibrary.simpleMessage("スリープを防止"),
    "uiWarning": MessageLookupByLibrary.simpleMessage("警告"),
    "uiWarpActive": MessageLookupByLibrary.simpleMessage("WARP が有効です（warp=on）"),
    "uiWarpAnycastNode": MessageLookupByLibrary.simpleMessage("Anycast ノード"),
    "uiWarpDeviceReady": m159,
    "uiWarpEndpointDetails": m160,
    "uiWarpGuideCheck": MessageLookupByLibrary.simpleMessage(
      "• 接続チェック：現在の WARP アウトバウンドから Cloudflare Trace と Google のテスト先にアクセスし、WARP の状態、出口 IP、アクセス結果を表示します。すべてのアプリが WARP を使っていることを示すものではありません。",
    ),
    "uiWarpGuideDirect": MessageLookupByLibrary.simpleMessage(
      "• WARP に直接接続：現在のネットワークから接続します。WireGuard UDP エンドポイントへのアクセスが必要です。",
    ),
    "uiWarpGuideEndpoints": MessageLookupByLibrary.simpleMessage(
      "• 優先エンドポイント：利用可能な WireGuard エンドポイントを選び、接続を確認します。遅延が短くても、WARP のハンドシェイクやサイトへのアクセスが成功するとは限りません。",
    ),
    "uiWarpGuideOverProxy": MessageLookupByLibrary.simpleMessage(
      "• プロキシ経由の WARP：選択したプロキシから WARP に接続します。入口プロキシには UDP 転送が必要です。出口は WARP ですが、サイトの認証や地域制限は接続先が決めます。",
    ),
    "uiWarpGuideProxyOver": MessageLookupByLibrary.simpleMessage(
      "• WARP 経由のプロキシ：WARP からプロキシに接続し、最終出口はプロキシのままです。入口プロキシが未設定の通常ノードに適用し、既存のチェーンは維持します。接続の可否はネットワークとノードによります。",
    ),
    "uiWarpHandshakeCompatibility": MessageLookupByLibrary.simpleMessage(
      "ハンドシェイク互換性",
    ),
    "uiWarpHandshakeCompatibilityHint": MessageLookupByLibrary.simpleMessage(
      "一部のネットワークでハンドシェイクのタイムアウトを改善する場合があります。",
    ),
    "uiWarpLicensePrompt": MessageLookupByLibrary.simpleMessage(
      "WARP+ のライセンスキーを入力してください。",
    ),
    "uiWarpPlusActive": m161,
    "uiWarpRuleExample": m162,
    "uiWarpRulesConfigured": m163,
    "uiWarpRulesSaved": m164,
    "uiWarpScanningEndpoints": m165,
    "uiWarpSelectedEntry": m166,
    "uiWeek": MessageLookupByLibrary.simpleMessage("週"),
    "uiWidenTheWindowToExpandNavigation": MessageLookupByLibrary.simpleMessage(
      "ウィンドウの幅を広げるとナビゲーションを展開できます",
    ),
    "uiWidgetSize": MessageLookupByLibrary.simpleMessage("ウィジェットのサイズ"),
    "uiZoneInformation": MessageLookupByLibrary.simpleMessage("ゾーン情報"),
    "uiZoom": MessageLookupByLibrary.simpleMessage("ズーム"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "現在のプロファイルを更新できません",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("未認証"),
    "undo": MessageLookupByLibrary.simpleMessage("元に戻す"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("レイテンシの統一"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "ハンドシェイク等の追加レイテンシを除外",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("不明"),
    "unlocked": MessageLookupByLibrary.simpleMessage("完了"),
    "unnamed": MessageLookupByLibrary.simpleMessage("無題"),
    "unnamedNode": MessageLookupByLibrary.simpleMessage("名前のないノード"),
    "unpin": MessageLookupByLibrary.simpleMessage("固定解除"),
    "upLabel": MessageLookupByLibrary.simpleMessage("上り"),
    "update": MessageLookupByLibrary.simpleMessage("更新"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "更新のダウンロードに失敗しました",
    ),
    "updateTime": MessageLookupByLibrary.simpleMessage("更新日時"),
    "upload": MessageLookupByLibrary.simpleMessage("送信"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("URLから設定を取得"),
    "urlTip": m167,
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage(
      "グローバルスクリプトオーバーライドを使用",
    ),
    "useHosts": MessageLookupByLibrary.simpleMessage("Hostsを使用"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("システムHostsを使用"),
    "userAuth": MessageLookupByLibrary.simpleMessage("ユーザー認証"),
    "username": MessageLookupByLibrary.simpleMessage("ユーザー名"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "ユーザー名にコロン（:）を含めることはできません",
    ),
    "usernameOptional": MessageLookupByLibrary.simpleMessage("ユーザー名 (任意)"),
    "value": MessageLookupByLibrary.simpleMessage("値"),
    "viaDirect": MessageLookupByLibrary.simpleMessage("直接接続"),
    "viaProxy": MessageLookupByLibrary.simpleMessage("プロキシ経由"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("バイブラント"),
    "view": MessageLookupByLibrary.simpleMessage("表示"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage("詳細なIPデータを見る"),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("VPN関連の設定を変更"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "VpnServiceでシステム通信をルーティング",
    ),
    "vpnSystemProxyConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "モバイル端末ではHTTPプロキシ併用は非推奨です。必要な場合のみ設定してください",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "VpnServiceにHTTPプロキシを添付",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage("VPN再起動後に有効化されます"),
    "wakelock": MessageLookupByLibrary.simpleMessage("画面常時点灯"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "画面の自動消灯を防ぐ画面ウェイクロックを有効にします（CPUウェイクは使用しません）。バックグラウンド処理を維持したい場合に便利です。",
    ),
    "warpCopied": m168,
    "warpDedicatedGroup": MessageLookupByLibrary.simpleMessage(
      "WARP 専用グループを作成",
    ),
    "warpDedicatedGroupHint": MessageLookupByLibrary.simpleMessage(
      "オフにすると、このグループを指定した WARP ルールは WARP ノードを使用します。",
    ),
    "warpDiagOk": m169,
    "warpDialerSet": m170,
    "warpEdgeNode": m171,
    "warpFastestChosen": m172,
    "warpIpChosen": m173,
    "warpModeAll": MessageLookupByLibrary.simpleMessage("全トラフィックを WARP 経由"),
    "warpModeAllDesc": MessageLookupByLibrary.simpleMessage(
      "すべてのプロキシ通信を WARP で再カプセル化し、プロバイダの実出口 IP を隠します",
    ),
    "warpModeCustom": MessageLookupByLibrary.simpleMessage("カスタムルール分流"),
    "warpModeCustomDesc": MessageLookupByLibrary.simpleMessage(
      "指定したドメインまたは IP のルールで WARP 経由かどうかを決めます",
    ),
    "warpModeSmart": MessageLookupByLibrary.simpleMessage("スマート: AI 解除 (推奨)"),
    "warpModeSmartDesc": MessageLookupByLibrary.simpleMessage(
      "Google・OpenAI・Claude・Gemini などを WARP 経由にし、それ以外はプロバイダ本来の速度を維持します",
    ),
    "warpModeTitle": MessageLookupByLibrary.simpleMessage(
      "分流モード (Routing Mode)",
    ),
    "warpNoSignature": m174,
    "warpRegion": m175,
    "warpRouteProxyOverWarp": MessageLookupByLibrary.simpleMessage(
      "WARP 経由でプロキシ",
    ),
    "warpRouteProxyOverWarpDesc": MessageLookupByLibrary.simpleMessage(
      "WARP 経由でプロキシ（WARP をダイヤラーとして遮断されたノードに接続）",
    ),
    "warpRouteWarpOverProxy": MessageLookupByLibrary.simpleMessage(
      "プロキシ経由で WARP",
    ),
    "warpRouteWarpOverProxyDesc": MessageLookupByLibrary.simpleMessage(
      "プロキシ経由で WARP（推奨：プロバイダ＋WARP 出口で地域露見を防ぎ、配信と AI を解除）",
    ),
    "warpStr0": MessageLookupByLibrary.simpleMessage("0（既定 2408）"),
    "warpStr1": MessageLookupByLibrary.simpleMessage("1280（推奨・UDP 最適）"),
    "warpStr10": MessageLookupByLibrary.simpleMessage("MTU を 1420 に設定（標準）"),
    "warpStr100": MessageLookupByLibrary.simpleMessage("WARP 経由でプロキシに接続"),
    "warpStr101": MessageLookupByLibrary.simpleMessage("プロキシ経由で WARP に接続"),
    "warpStr102": MessageLookupByLibrary.simpleMessage("鍵を再生成"),
    "warpStr103": MessageLookupByLibrary.simpleMessage("リセット"),
    "warpStr104": MessageLookupByLibrary.simpleMessage("既定設定に戻す"),
    "warpStr105": MessageLookupByLibrary.simpleMessage(
      "🎉 WARP+ ライセンスを有効化しました",
    ),
    "warpStr106": MessageLookupByLibrary.simpleMessage("🎉 公式デバイスと鍵を生成しました"),
    "warpStr107": MessageLookupByLibrary.simpleMessage("👑 WARP+ デバイス"),
    "warpStr108": MessageLookupByLibrary.simpleMessage("💡 各モードの使い分け"),
    "warpStr109": MessageLookupByLibrary.simpleMessage("🛡️ ネイティブ検索（最良）"),
    "warpStr11": MessageLookupByLibrary.simpleMessage("WARP 認証情報と詳細"),
    "warpStr110": MessageLookupByLibrary.simpleMessage("🟢 公式の無料デバイス"),
    "warpStr111": MessageLookupByLibrary.simpleMessage("🟢 制限なし"),
    "warpStr12": MessageLookupByLibrary.simpleMessage("WARP を初期設定に戻しました"),
    "warpStr13": MessageLookupByLibrary.simpleMessage("WARP ルーティングモード"),
    "warpStr14": MessageLookupByLibrary.simpleMessage(
      "WARP+ 高速化の有効化 (warp=plus)",
    ),
    "warpStr15": MessageLookupByLibrary.simpleMessage("WireGuard 鍵情報"),
    "warpStr16": MessageLookupByLibrary.simpleMessage("auto（既定）"),
    "warpStr17": MessageLookupByLibrary.simpleMessage(
      "auto、または例: 162.159.193.1",
    ),
    "warpStr18": MessageLookupByLibrary.simpleMessage("⚠️ 地域が露見する可能性"),
    "warpStr19": MessageLookupByLibrary.simpleMessage("WARP の実際の状態を確認"),
    "warpStr2": MessageLookupByLibrary.simpleMessage("1360（バランス）"),
    "warpStr20": MessageLookupByLibrary.simpleMessage("⚡ メイン選択に追従（推奨）"),
    "warpStr21": MessageLookupByLibrary.simpleMessage(
      "⚡ メイン選択に追従（現在のプロバイダノードを使用）",
    ),
    "warpStr22": MessageLookupByLibrary.simpleMessage("⚪ ローカル鍵ペア"),
    "warpStr23": MessageLookupByLibrary.simpleMessage("✈️ WARP ダイヤラー"),
    "warpStr24": MessageLookupByLibrary.simpleMessage("最適化"),
    "warpStr25": MessageLookupByLibrary.simpleMessage(
      "X25519 鍵ペアを生成し Cloudflare に登録",
    ),
    "warpStr26": MessageLookupByLibrary.simpleMessage("診断を実行"),
    "warpStr27": MessageLookupByLibrary.simpleMessage(
      "切り替えカードと同じ画面・遅延をリアルタイム表示",
    ),
    "warpStr28": MessageLookupByLibrary.simpleMessage("ノード一覧から選択…"),
    "warpStr29": MessageLookupByLibrary.simpleMessage("優先 IP"),
    "warpStr3": MessageLookupByLibrary.simpleMessage("1420（標準）"),
    "warpStr30": MessageLookupByLibrary.simpleMessage("優先 IP / ホスト名"),
    "warpStr31": MessageLookupByLibrary.simpleMessage("優先 IP を保存しました"),
    "warpStr32": MessageLookupByLibrary.simpleMessage("優先 IP を auto に戻しました"),
    "warpStr33": MessageLookupByLibrary.simpleMessage("優先 IP スキャン"),
    "warpStr34": MessageLookupByLibrary.simpleMessage(
      "優先 IP は入口アドレスで、速度と安定性に影響します。",
    ),
    "warpStr35": MessageLookupByLibrary.simpleMessage("仕組みと使い方"),
    "warpStr36": MessageLookupByLibrary.simpleMessage("最速を使う"),
    "warpStr37": MessageLookupByLibrary.simpleMessage("保存"),
    "warpStr38": MessageLookupByLibrary.simpleMessage("閉じる"),
    "warpStr39": MessageLookupByLibrary.simpleMessage(
      "出口 IP は Cloudflare の最寄りルーティングで決まり、変わりません。",
    ),
    "warpStr4": MessageLookupByLibrary.simpleMessage("AI とストリーミングの解除"),
    "warpStr40": MessageLookupByLibrary.simpleMessage("実際の出口 IP"),
    "warpStr41": MessageLookupByLibrary.simpleMessage("ダイヤラープロキシ"),
    "warpStr42": MessageLookupByLibrary.simpleMessage("キャンセル"),
    "warpStr43": MessageLookupByLibrary.simpleMessage("WARP を有効化"),
    "warpStr44": MessageLookupByLibrary.simpleMessage("クライアント公開鍵"),
    "warpStr45": MessageLookupByLibrary.simpleMessage("クライアント秘密鍵"),
    "warpStr46": MessageLookupByLibrary.simpleMessage("クライアント予約バイト"),
    "warpStr47": MessageLookupByLibrary.simpleMessage(
      "ルール未追加 — このモードではルールが空だと振り分けされません",
    ),
    "warpStr48": MessageLookupByLibrary.simpleMessage("未検証"),
    "warpStr49": MessageLookupByLibrary.simpleMessage(
      "鍵を保存しました。次回のハンドシェイクまたは登録時に反映されます",
    ),
    "warpStr5": MessageLookupByLibrary.simpleMessage("Cloudflare ピア公開鍵"),
    "warpStr50": MessageLookupByLibrary.simpleMessage("WARP を無効にしました"),
    "warpStr51": MessageLookupByLibrary.simpleMessage(
      "Cloudflare WARP を有効にしました",
    ),
    "warpStr52": MessageLookupByLibrary.simpleMessage("WARP を有効にしました"),
    "warpStr53": MessageLookupByLibrary.simpleMessage("ライセンスキーを消去しました"),
    "warpStr54": MessageLookupByLibrary.simpleMessage("メイン選択に追従に設定しました"),
    "warpStr55": MessageLookupByLibrary.simpleMessage("Curve25519 鍵ペアを再生成しました"),
    "warpStr56": MessageLookupByLibrary.simpleMessage(
      "既定の「プロキシ経由で WARP」に戻しました",
    ),
    "warpStr57": MessageLookupByLibrary.simpleMessage(
      "「WARP 経由でプロキシ」モード：すべてのプロバイダーノードを WARP トンネル経由で接続し、GFW に遮断されたノードへの接続を可能にします。入口ノードの選択は不要です。",
    ),
    "warpStr58": MessageLookupByLibrary.simpleMessage("未確認"),
    "warpStr59": MessageLookupByLibrary.simpleMessage(
      "最も正確な値が必要なら、スキャン前にプロキシを切ってください。",
    ),
    "warpStr6": MessageLookupByLibrary.simpleMessage(
      "DIRECT（Cloudflare へ直接接続）",
    ),
    "warpStr60": MessageLookupByLibrary.simpleMessage(
      "注意：プロキシ有効時の遅延にはトンネルのオーバーヘッドが含まれます。",
    ),
    "warpStr61": MessageLookupByLibrary.simpleMessage("未有効"),
    "warpStr62": MessageLookupByLibrary.simpleMessage("未設定"),
    "warpStr63": MessageLookupByLibrary.simpleMessage("プロバイダノード"),
    "warpStr64": MessageLookupByLibrary.simpleMessage("WireGuard 鍵をすべて表示"),
    "warpStr65": MessageLookupByLibrary.simpleMessage("確認中…"),
    "warpStr66": MessageLookupByLibrary.simpleMessage(
      "Cloudflare にデバイスを登録し鍵を生成しています…",
    ),
    "warpStr67": MessageLookupByLibrary.simpleMessage("詳細診断を実行中…"),
    "warpStr68": MessageLookupByLibrary.simpleMessage(
      "X25519 鍵を生成しデバイスを登録しています…",
    ),
    "warpStr69": MessageLookupByLibrary.simpleMessage("公式 API で鍵を紐付けています…"),
    "warpStr7": MessageLookupByLibrary.simpleMessage("Google 地域リーク判定"),
    "warpStr70": MessageLookupByLibrary.simpleMessage(
      "利用可能なノードが見つかりません。ネットワークを確認するか、プロキシを切って再試行してください。",
    ),
    "warpStr71": MessageLookupByLibrary.simpleMessage(
      "WARP 経由でプロキシに接続します。最終出口はプロキシのままです",
    ),
    "warpStr72": MessageLookupByLibrary.simpleMessage(
      "UDP 転送に対応するプロキシ経由で WARP に接続します",
    ),
    "warpStr73": MessageLookupByLibrary.simpleMessage("有効化して紐付け"),
    "warpStr74": MessageLookupByLibrary.simpleMessage("タップして WARP を有効化"),
    "warpStr75": MessageLookupByLibrary.simpleMessage("WARP 設定を生成"),
    "warpStr76": MessageLookupByLibrary.simpleMessage(
      "生成完了（内蔵の有効な鍵ペアを読み込みました）",
    ),
    "warpStr77": MessageLookupByLibrary.simpleMessage("直接または通常プロキシ (warp=off)"),
    "warpStr78": MessageLookupByLibrary.simpleMessage("OK"),
    "warpStr79": MessageLookupByLibrary.simpleMessage("ポート"),
    "warpStr8": MessageLookupByLibrary.simpleMessage("MTU を 1280 に設定（推奨）"),
    "warpStr80": MessageLookupByLibrary.simpleMessage("ポート"),
    "warpStr81": MessageLookupByLibrary.simpleMessage("ポート番号"),
    "warpStr82": MessageLookupByLibrary.simpleMessage("ポートを更新しました"),
    "warpStr83": MessageLookupByLibrary.simpleMessage("ポートを 0 に戻しました（既定 2408）"),
    "warpStr84": MessageLookupByLibrary.simpleMessage("ポリシーグループ"),
    "warpStr85": MessageLookupByLibrary.simpleMessage("WARP+ ライセンスキーを紐付け"),
    "warpStr86": MessageLookupByLibrary.simpleMessage("パネルで選択中のプロバイダノードを使用します"),
    "warpStr87": MessageLookupByLibrary.simpleMessage("カスタムルール"),
    "warpStr88": MessageLookupByLibrary.simpleMessage("仮想 IPv4"),
    "warpStr89": MessageLookupByLibrary.simpleMessage("仮想 IPv6"),
    "warpStr9": MessageLookupByLibrary.simpleMessage("MTU を 1360 に設定"),
    "warpStr90": MessageLookupByLibrary.simpleMessage("CAPTCHA と地域ロックを回避"),
    "warpStr91": MessageLookupByLibrary.simpleMessage("紐付け解除"),
    "warpStr92": MessageLookupByLibrary.simpleMessage("ライセンスキー"),
    "warpStr93": MessageLookupByLibrary.simpleMessage(
      "WireGuard ポートを設定（0 は既定の 2408）：",
    ),
    "warpStr94": MessageLookupByLibrary.simpleMessage(
      "Cloudflare WARP 接続用の優先 IP を設定。auto で公式の最適 IP を使用：",
    ),
    "warpStr95": MessageLookupByLibrary.simpleMessage("ダイヤラーに追従"),
    "warpStr96": MessageLookupByLibrary.simpleMessage("エッジ拠点 (Colo)"),
    "warpStr97": MessageLookupByLibrary.simpleMessage("接続未完了または確認がタイムアウト"),
    "warpStr98": MessageLookupByLibrary.simpleMessage("WARP ダイヤラーを選択"),
    "warpStr99": MessageLookupByLibrary.simpleMessage("WireGuard MTU を選択"),
    "warpSwitchedTo": m176,
    "warpUnknownColo": MessageLookupByLibrary.simpleMessage("不明なエッジ拠点"),
    "wave": MessageLookupByLibrary.simpleMessage("ウェーブ"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage("WebDAV設定"),
    "whitelist": MessageLookupByLibrary.simpleMessage("ホワイトリスト"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("ホワイトリストモード"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("システムへ適用"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage("管理者権限が必要です"),
    "wrongBackupPassword": MessageLookupByLibrary.simpleMessage(
      "パスワードが違うか、バックアップが改ざんされています",
    ),
    "years": m177,
  };
}
