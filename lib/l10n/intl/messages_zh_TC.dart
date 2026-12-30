// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a zh_TC locale. All the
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
  String get localeName => 'zh_TC';

  static String m0(role) => "新增 ${role} 候選";

  static String m1(role) => "新增 ${role} 備用候選";

  static String m2(added, removed) => "策略組 +${added} / -${removed}";

  static String m3(count) => "策略組變化：${count}";

  static String m4(added, removed) => "節點 +${added} / -${removed}";

  static String m5(count) => "節點設定變化：${count}";

  static String m6(nodes, groups, members, rules) =>
      "順序變化：節點 ${nodes}、策略組 ${groups}、成員 ${members}、規則 ${rules}";

  static String m7(added, removed) => "規則 +${added} / -${removed}";

  static String m8(count) => "丟棄組參照：${count} 條";

  static String m9(count) => "丟棄規則：${count} 條";

  static String m10(from, to) => "${from} → ${to}";

  static String m11(date) => "更新於 ${date}";

  static String m12(alias) => "${alias} 自動選擇";

  static String m13(alias) => "${alias} 節點";

  static String m14(count) => "覆寫腳本將看到 ${count} 個節點";

  static String m15(count) => "略過規則集：${count} 個";

  static String m16(names) => "請先從以下聚合中移除此訂閱或更換基礎訂閱，再刪除：${names}";

  static String m17(nodes, groups, rules) =>
      "${nodes} 節點 · ${groups} 策略組 · ${rules} 規則";

  static String m18(completed, total) => "正在檢測 (${completed}/${total})...";

  static String m19(count) => "成功匯入 ${count} 個節點";

  static String m20(hop) => "🔗 跳板: ${hop}";

  static String m21(name) => "跳板: ${name}";

  static String m22(index) => "中轉節點 ${index}";

  static String m23(server, port) => "住宅IP-${server}:${port}";

  static String m24(count) => "搜尋與篩選僅涵蓋已保留的 ${count} 項詳細資料；彙總也包含此清單之外的變化。";

  static String m25(name) => "原名稱：${name}";

  static String m26(count) => "同步完成，${count} 個訂閱有變化";

  static String m27(before, after) => "比較範圍內節點：${before} → ${after}";

  static String m28(count) => "最多保留 ${count} 項詳細資料；彙總包含全部已比較節點。";

  static String m29(count) => "已清理 ${count} 個失效節點";

  static String m30(name) => "確定要刪除節點 \"${name}\" 嗎？";

  static String m31(error) => "建立分組失敗: ${error}";

  static String m32(name) => "空白分組 \"${name}\" 建立成功，請新增節點";

  static String m33(count) => "${Intl.plural(count, other: '天')}";

  static String m34(label) => "確定刪除選取的 ${label} 嗎？";

  static String m35(label) => "確定刪除目前的 ${label} 嗎？";

  static String m36(field) => "DNS 設定中的 ${field} 無效，請檢查 YAML 結構、欄位名稱和數值類型。";

  static String m37(feature) => "${feature}設定尚未完整還原，請停止服務後重試。";

  static String m38(feature) => "無法套用${feature}設定，已還原先前設定。";

  static String m39(feature) => "無法儲存${feature}設定，變更未生效。";

  static String m40(details) => "連線失敗：${details}";

  static String m41(node) => "節點 ${node} 的近期事件中，失敗比例超過 60%。";

  static String m42(result) => "${result} 直連檢測不代表前置鏈路可用，啟動服務後可測試指定節點。";

  static String m43(node) => "前置節點無法使用：${node}，請重新選擇。";

  static String m44(hop) => "請先修復第 ${hop} 跳的網路連線。";

  static String m45(details) => "Google 連線檢測失敗：${details}";

  static String m46(name) => "策略組 ${name} 含有靜態節點排除運算式，請將它用作入口群組。";

  static String m47(details, hop) => "第 ${hop} 跳失敗（${details}），導致後續鏈路無法建立。";

  static String m48(role) => "${role}節點不能為空。";

  static String m49(hop, node) => "第 ${hop} 跳不能使用系統保留群組名稱或鏈式群組名稱：${node}";

  static String m50(hop, node) => "第 ${hop} 跳節點 ${node} 不在目前可用代理清單中。";

  static String m51(first, node, second) =>
      "第 ${first} 跳與第 ${second} 跳不能使用同一個節點：${node}";

  static String m52(node, role) => "故障與${role}高度相關：${node}";

  static String m53(details) => "鏈路傳輸正常，但公用 IP 查詢服務逾時或無法使用：${details}";

  static String m54(entry, exit) => "落地節點 ${exit} 的前置節點 ${entry} 不存在。";

  static String m55(name) => "產生的名稱與現有設定衝突：${name}";

  static String m56(node) => "節點 ${node} 無法建立連線或驗證失敗。";

  static String m57(node) => "節點 ${node} 無法連線或交握失敗。";

  static String m58(name) => "找不到代理節點：${name}";

  static String m59(node) => "節點 ${node} 連線逾時。";

  static String m60(details) => "檢測執行異常：${details}";

  static String m61(details) => "鏈路拓撲無效：${details}";

  static String m62(node, role) => "${role}節點已不在目前訂閱中：${node}，請重新選擇。";

  static String m63(name) => "找不到代理集合：${name}";

  static String m64(details) => "代理鏈存在循環相依：${details}";

  static String m65(attempt, total) => "正在檢測（${attempt}/${total}）…";

  static String m66(attempts) => "檢測失敗，已嘗試 ${attempts} 次。";

  static String m67(attempt, seconds, total) =>
      "網路不穩定，等待 ${seconds} 秒後重試（${attempt}/${total}）…";

  static String m68(targets) => "部分目標平台存取受限（${targets}），基本連線正常，請依需要選擇可用服務。";

  static String m69(hop) => "上游第 ${hop} 跳中斷，導致此跳無法連線。";

  static String m70(details) => "WARP 檢測失敗：${details}";

  static String m71(node) => "WARP 前置節點 ${node} 不存在或形成循環。";

  static String m72(status) => "Cloudflare 註冊失敗（HTTP ${status}）。";

  static String m73(label) => "${label}不能為空";

  static String m74(label) => "${label}目前已存在";

  static String m75(reason) => "故障轉移失敗：${reason}";

  static String m76(node) => "故障轉移成功，已平滑切換至 [${node}]";

  static String m77(count) => "${Intl.plural(count, other: '小時')}";

  static String m78(count) => "成功匯入 ${count} 個落地代理節點";

  static String m79(helperServiceName) =>
      "偵測到舊版 Fluxora 輔助服務，其程式位於使用者可寫入的目錄。此配置不安全，安裝程式不會覆寫它。\n\n尚未進行任何變更。若要修復，請以系統管理員身分執行以下命令，再重新安裝：\n\n    sc stop ${helperServiceName}\n    sc delete ${helperServiceName}\n\n現有服務程式路徑：";

  static String m80(displayName) => "正在關閉執行中的 ${displayName}…";

  static String m81(count) => "${count}";

  static String m82(count) => "${count} 個設定";

  static String m83(count) => "${Intl.plural(count, other: '分鐘')}";

  static String m84(count) => "${Intl.plural(count, other: '月')}";

  static String m85(name) => "已新增節點: ${name}";

  static String m86(count) => "將刪除 ${count} 個上次測速失敗的節點";

  static String m87(name) => "已刪除節點: ${name}";

  static String m88(count) => "已刪除 ${count} 個節點";

  static String m89(name) => "編輯 ${name}";

  static String m90(count) => "刪除 ${count} 個重複節點";

  static String m91(count) => "發現 ${count} 組重複";

  static String m92(name) => "節點管理 · ${name}";

  static String m93(proto) => "如: 香港 01 - ${proto}";

  static String m94(done, total) => "測速中 ${done}/${total}";

  static String m95(label) => "暫無 ${label}";

  static String m96(label) => "${label}必須為數字";

  static String m97(from, to) => "連接埠 ${from} 已被佔用，本次工作階段改用 ${to}";

  static String m98(label) => "${label} 必須在 1024 到 49151 之間，0 為關閉";

  static String m99(name) => "前置與落地代理 · ${name}";

  static String m100(statusCode) =>
      "配置導入失敗，請檢查網路狀況或嘗試重置訂閱連結( HTTP錯誤代碼: ${statusCode} )";

  static String m101(count) => "${Intl.plural(count, other: '${count} 天前')}";

  static String m102(count) => "${Intl.plural(count, other: '${count} 小時前')}";

  static String m103(count) => "${Intl.plural(count, other: '${count} 分鐘前')}";

  static String m104(count) => "${Intl.plural(count, other: '${count} 個月前')}";

  static String m105(count) => "${Intl.plural(count, other: '${count} 年前')}";

  static String m106(count) => "已選擇 ${count} 項";

  static String m107(error) => "體檢失敗：${error}";

  static String m108(name) => "當前仍在使用：${name}";

  static String m109(count) => "已更新 ${count} 個訂閱";

  static String m110(index) => "訂閱 ${index}";

  static String m111(completed, total) => "已完成 ${completed} / ${total}";

  static String m112(total, success, failed, skipped) =>
      "請求 ${total} · 已更新 ${success} · 失敗 ${failed} · 略過 ${skipped}";

  static String m113(value0) => "${value0} 個答案";

  static String m114(value0) =>
      "${value0}\n應用程式的查詢使用此供應商，不使用備用 DNS。只有供應商位址透過目前網路的 DNS 解析。其他訂閱、指令碼與 WARP 的 DNS 設定暫停生效，原設定會保留。區域網路名稱可能無法解析。此處不代表系統 DoT 已通過驗證。";

  static String m115(number) => "應用程式 ${number}";

  static String m116(value0) => "快取 ${value0}";

  static String m117(name, source) => "${name}（來源：${source}）";

  static String m118(average, best) => "回應延遲：最佳 ${best} ms · 平均 ${average} ms";

  static String m119(count, names) => "已識別 ${count} 個節點：${names}";

  static String m120(name, role) => "${role}（${name}）探測失敗，此段鏈路無法使用。";

  static String m121(action) => "點選下方「${action}」開始健檢。";

  static String m122(value0) => "${value0} 項變更";

  static String m123(path) => "節點或群組的名稱已在 ${path} 定義。";

  static String m124(column, line) => "第 ${line} 行，第 ${column} 欄";

  static String m125(count, outcome) => "${outcome} · 共 ${count} 項";

  static String m126(value0) => "僅顯示部分內容，共 ${value0} 項變更。";

  static String m127(feature) => "${feature}識別無效或重複。";

  static String m128(item, limit) => "${item}超過 ${limit} 限制。";

  static String m129(limit) => "備份超過 ${limit} 限制。";

  static String m130(feature) => "${feature}中繼資料無效。";

  static String m131(milliseconds) => "核心未能在 ${milliseconds} 毫秒內就緒。";

  static String m132(details, operation) => "WebDAV ${operation}失敗：${details}";

  static String m133(attempts) => "嘗試 ${attempts} 次後，仍無法確認伺服器上已儲存新的備份。";

  static String m134(coreName, appName) =>
      "無法授權 ${coreName}。如果 macOS 阻止了應用程式，請執行：xattr -dr com.apple.quarantine /Applications/${appName}.app";

  static String m135(resources, settings) =>
      "MRS 規則尚未快取。請連線網際網路，在${settings} > ${resources}中下載 MRS，然後重試。";

  static String m136(value0) => "節點排除會清空策略群組 ${value0}，請縮小比對範圍";

  static String m137(value0) => "本裝置的 Fluxora 代理用量已達提醒額度的 ${value0}%。";

  static String m138(value0) => "無法讀取圖示集，已儲存的資料未變更：${value0}";

  static String m139(value) => "${value} ms";

  static String m140(value0) => "顯示更多差異（${value0}）";

  static String m141(value0) => "另有 ${value0} 項問題。";

  static String m142(value0) => "顯示更多訂閱（${value0}）";

  static String m143(value0) => "網路修復失敗：${value0}";

  static String m144(value0) => "節點名稱 · 0${value0}";

  static String m145(value0) => "已觀測末端：${value0}";

  static String m146(value0) => "填充 ${value0} 位元組";

  static String m147(value0) => "${value0} 項預檢提示";

  static String m148(value0) => "無法變更處理程序優先順序：${value0}";

  static String m149(value0, value1) => "${value0} 個訂閱 · ${value1} 個指令碼";

  static String m150(value0) => "多個訂閱提供者含有同名節點 [${value0}]，請使用獨立策略群組或加入節點前綴";

  static String m151(value0) => "所選節點存在循環相依：${value0}";

  static String m152(value0) => "所選節點 [${value0}] 已不在訂閱中，請重新選擇";

  static String m153(reason) => "啟動失敗：${reason}";

  static String m154(value0) => "找到 ${value0} 筆記錄";

  static String m155(name) => "指令碼「${name}」尚未儲存內容。";

  static String m156(value0) => "指令碼開頭：${value0}";

  static String m157(value0) => "顯示更多（${value0}）";

  static String m158(value0) => "使用策略群組 ${value0}";

  static String m159(id) => "裝置已就緒（ID：${id}），點選可重新產生。";

  static String m160(endpoint, mtu, reserved) =>
      "端點：${endpoint} · MTU：${mtu} · Reserved：${reserved}";

  static String m161(license) => "👑 WARP+（已啟用）：${license}";

  static String m162(rule) => "每行輸入一條完整的 Clash 規則，例如：\n${rule}";

  static String m163(count) => "已設定 ${count} 條規則";

  static String m164(count) => "已儲存 ${count} 條自訂規則";

  static String m165(done, total) => "正在探測 Cloudflare 節點… ${done}/${total}";

  static String m166(node) => "✈️ 指定前置節點：${node}";

  static String m167(label) => "${label}必須為 URL";

  static String m168(label) => "已複製 ${label}";

  static String m169(colo, ip) => "🎉 診斷成功！WARP 已生效 (機房: ${colo}, 出口: ${ip})";

  static String m170(name) => "已指定前置跳板為 ${name}";

  static String m171(code) => "邊緣節點 ${code}";

  static String m172(ip) => "已選用最快節點 ${ip}";

  static String m173(ip) => "已選用 ${ip}";

  static String m174(ip) => "提示：已連線出口 ${ip}，但未偵測到 WARP 簽名，請確認跳板設定";

  static String m175(loc) => "歸屬地: ${loc}";

  static String m176(label) => "已切換為 ${label}";

  static String m177(count) => "${Intl.plural(count, other: '年')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("關於"),
    "accessControl": MessageLookupByLibrary.simpleMessage("存取控制"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "只允許選取的應用進入 VPN",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage("設定應用存取黑白名單"),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "選取的應用將被排除在 VPN 之外",
    ),
    "account": MessageLookupByLibrary.simpleMessage("帳號"),
    "action": MessageLookupByLibrary.simpleMessage("操作"),
    "action_mode": MessageLookupByLibrary.simpleMessage("切換模式"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("系統代理"),
    "action_start": MessageLookupByLibrary.simpleMessage("啟動 / 停止"),
    "action_tun": MessageLookupByLibrary.simpleMessage("虛擬網卡"),
    "action_view": MessageLookupByLibrary.simpleMessage("顯示 / 隱藏"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("Goroutines"),
    "add": MessageLookupByLibrary.simpleMessage("新增"),
    "addLandingProxy": MessageLookupByLibrary.simpleMessage("新增落地代理"),
    "addProfile": MessageLookupByLibrary.simpleMessage("新增配置"),
    "addRoleCandidate": m0,
    "addRoleFallbackCandidate": m1,
    "addRule": MessageLookupByLibrary.simpleMessage("新增規則"),
    "addTunnel": MessageLookupByLibrary.simpleMessage("新增轉發"),
    "addUser": MessageLookupByLibrary.simpleMessage("新增用戶"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage("附加到原始規則"),
    "address": MessageLookupByLibrary.simpleMessage("地址"),
    "addressHelp": MessageLookupByLibrary.simpleMessage("WebDAV 伺服器位址"),
    "addressTip": MessageLookupByLibrary.simpleMessage("請輸入有效的 WebDAV 位址"),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage("管理員自啟動"),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "使用管理員模式開機自動啟動",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage("進階設定"),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage("Age Key 生成"),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "已生成 X25519 金鑰對，請妥善保存",
    ),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage("Age 私鑰"),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "請先輸入正確的 Age 私鑰",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Age 公鑰"),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "請輸入有效的 Age 私鑰（必須以 AGE-SECRET-KEY- 開頭）",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage("Age 私鑰（可選）"),
    "aggregateAddDescription": MessageLookupByLibrary.simpleMessage(
      "將其他訂閱的節點加入基礎設定",
    ),
    "aggregateApplyNodeOverrides": MessageLookupByLibrary.simpleMessage(
      "套用成員本機節點編輯",
    ),
    "aggregateBaseProfile": MessageLookupByLibrary.simpleMessage("基礎訂閱"),
    "aggregateCollapseSources": MessageLookupByLibrary.simpleMessage("收起來源訂閱"),
    "aggregateConflicts": MessageLookupByLibrary.simpleMessage("合併衝突"),
    "aggregateCurrent": MessageLookupByLibrary.simpleMessage("目前"),
    "aggregateCustom": MessageLookupByLibrary.simpleMessage("自訂合併"),
    "aggregateCustomDesc": MessageLookupByLibrary.simpleMessage(
      "始終合併節點，可單獨選擇是否合併策略組、規則和規則集",
    ),
    "aggregateDefault": MessageLookupByLibrary.simpleMessage("新聚合的預設設定"),
    "aggregateDelete": MessageLookupByLibrary.simpleMessage("刪除聚合"),
    "aggregateDesc": MessageLookupByLibrary.simpleMessage("將多個訂閱的節點合併為一個聚合組"),
    "aggregateDiff": MessageLookupByLibrary.simpleMessage("與上次生效對比"),
    "aggregateDiffGroups": m2,
    "aggregateDiffGroupsChanged": m3,
    "aggregateDiffNodes": m4,
    "aggregateDiffNodesChanged": m5,
    "aggregateDiffOrderChanged": m6,
    "aggregateDiffRules": m7,
    "aggregateDroppedProxies": m8,
    "aggregateDroppedRules": m9,
    "aggregateExpandSources": MessageLookupByLibrary.simpleMessage("展開來源訂閱"),
    "aggregateFixAliases": MessageLookupByLibrary.simpleMessage("修復重複別名"),
    "aggregateFixAliasesDone": MessageLookupByLibrary.simpleMessage("別名已更新"),
    "aggregateFollowGlobalScript": MessageLookupByLibrary.simpleMessage(
      "跟隨全域腳本",
    ),
    "aggregateFullMerge": MessageLookupByLibrary.simpleMessage("完整合併"),
    "aggregateFullMergeDesc": MessageLookupByLibrary.simpleMessage(
      "合併節點、策略組、規則和腳本；衝突自動加成員前綴",
    ),
    "aggregateGroupAuto": MessageLookupByLibrary.simpleMessage("聚合自動選擇"),
    "aggregateGroupNodes": MessageLookupByLibrary.simpleMessage("聚合節點"),
    "aggregateGroupRenamed": m10,
    "aggregateHideSources": MessageLookupByLibrary.simpleMessage("在訂閱列表中收起來源"),
    "aggregateHideSourcesDesc": MessageLookupByLibrary.simpleMessage(
      "來源訂閱仍保留，可在聚合卡片下展開管理。",
    ),
    "aggregateJoin": MessageLookupByLibrary.simpleMessage("參與多訂閱聚合"),
    "aggregateJoinDesc": MessageLookupByLibrary.simpleMessage(
      "把本訂閱的節點合併進「聚合節點」組",
    ),
    "aggregateLastUpdated": m11,
    "aggregateManage": MessageLookupByLibrary.simpleMessage("管理聚合"),
    "aggregateMemberAuto": m12,
    "aggregateMemberGroup": m13,
    "aggregateMemberScript": MessageLookupByLibrary.simpleMessage("成員腳本"),
    "aggregateMemberScriptNote": MessageLookupByLibrary.simpleMessage(
      "僅當該訂閱啟用腳本覆寫時執行成員腳本；節點池模式不合併成員規則和策略組。",
    ),
    "aggregateMembers": MessageLookupByLibrary.simpleMessage("成員"),
    "aggregateMergeGroups": MessageLookupByLibrary.simpleMessage("合併成員策略組"),
    "aggregateMergeMemberScripts": MessageLookupByLibrary.simpleMessage(
      "套用成員腳本",
    ),
    "aggregateMergeNodes": MessageLookupByLibrary.simpleMessage("單一聚合組（含目前訂閱）"),
    "aggregateMergeRuleProviders": MessageLookupByLibrary.simpleMessage(
      "合併成員規則集",
    ),
    "aggregateMergeRules": MessageLookupByLibrary.simpleMessage("合併成員規則"),
    "aggregateMode": MessageLookupByLibrary.simpleMessage("合併模式"),
    "aggregateName": MessageLookupByLibrary.simpleMessage("聚合名稱"),
    "aggregateNew": MessageLookupByLibrary.simpleMessage("新增聚合"),
    "aggregateNoConflicts": MessageLookupByLibrary.simpleMessage("沒有衝突"),
    "aggregateNoDiff": MessageLookupByLibrary.simpleMessage("沒有變化"),
    "aggregateNoMembers": MessageLookupByLibrary.simpleMessage("還沒有訂閱參與聚合"),
    "aggregateNodePool": MessageLookupByLibrary.simpleMessage("節點池"),
    "aggregateNodePoolDesc": MessageLookupByLibrary.simpleMessage(
      "將成員節點加入基礎訂閱的策略組，沿用基礎規則",
    ),
    "aggregateNodesOffHint": MessageLookupByLibrary.simpleMessage(
      "關閉後分別顯示節點選擇組和自動選擇組",
    ),
    "aggregateNotCurrent": MessageLookupByLibrary.simpleMessage("成員"),
    "aggregateOverride": MessageLookupByLibrary.simpleMessage("聚合覆寫"),
    "aggregateOverrideHint": MessageLookupByLibrary.simpleMessage("在合併和腳本之後套用"),
    "aggregatePrefix": MessageLookupByLibrary.simpleMessage("聚合前綴 (留空用訂閱名)"),
    "aggregatePreviewFailed": MessageLookupByLibrary.simpleMessage("無法產生生效設定"),
    "aggregatePreviewGroups": MessageLookupByLibrary.simpleMessage("策略組"),
    "aggregatePreviewHint": MessageLookupByLibrary.simpleMessage("這是最終交給核心的設定"),
    "aggregatePreviewLimited": MessageLookupByLibrary.simpleMessage(
      "部分 Provider 內容無法從本機快取取得，此預覽不完整。",
    ),
    "aggregatePreviewNodes": MessageLookupByLibrary.simpleMessage("節點"),
    "aggregatePreviewNote": MessageLookupByLibrary.simpleMessage(
      "連接埠、TUN、DNS 始終使用目前 App 設定。",
    ),
    "aggregatePreviewOverview": MessageLookupByLibrary.simpleMessage("概覽"),
    "aggregatePreviewRules": MessageLookupByLibrary.simpleMessage("規則"),
    "aggregatePreviewSensitive": MessageLookupByLibrary.simpleMessage(
      "此 YAML 包含密碼和金鑰，複製或分享時請注意。",
    ),
    "aggregatePreviewSourceYaml": MessageLookupByLibrary.simpleMessage(
      "來源 YAML",
    ),
    "aggregatePreviewTitle": MessageLookupByLibrary.simpleMessage("生效預覽"),
    "aggregatePreviewYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "aggregateProfiles": MessageLookupByLibrary.simpleMessage("聚合列表"),
    "aggregateRename": MessageLookupByLibrary.simpleMessage("重新命名聚合"),
    "aggregateScriptAfter": MessageLookupByLibrary.simpleMessage("合併後（推薦）"),
    "aggregateScriptAfterDesc": MessageLookupByLibrary.simpleMessage(
      "先合併全部節點，再對合併後的設定統一執行一次覆寫腳本",
    ),
    "aggregateScriptBefore": MessageLookupByLibrary.simpleMessage("合併前"),
    "aggregateScriptOff": MessageLookupByLibrary.simpleMessage("目前未啟用覆寫腳本"),
    "aggregateScriptSees": m14,
    "aggregateScriptTiming": MessageLookupByLibrary.simpleMessage("腳本執行時機"),
    "aggregateSharedSettings": MessageLookupByLibrary.simpleMessage(
      "多個聚合目前共用同一套合併設定",
    ),
    "aggregateSkippedProviders": m15,
    "aggregateSourceInUse": m16,
    "aggregateSourceMissing": MessageLookupByLibrary.simpleMessage("來源訂閱已遺失"),
    "aggregateStats": m17,
    "aggregateStatsFailed": MessageLookupByLibrary.simpleMessage("無法讀取該訂閱"),
    "aggregateTitle": MessageLookupByLibrary.simpleMessage("聚合訂閱"),
    "ago": MessageLookupByLibrary.simpleMessage("前"),
    "agree": MessageLookupByLibrary.simpleMessage("同意"),
    "allApps": MessageLookupByLibrary.simpleMessage("所有應用程式"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("已分配"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("允許繞過 VPN"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage("開啟後部分應用可繞過 VPN"),
    "allowLan": MessageLookupByLibrary.simpleMessage("區域網路代理"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage("允許透過區域網路存取代理"),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage("目前應用程式已在白名單內"),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage("標題按鈕"),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "始終顯示右上角的標題欄按鈕",
    ),
    "amneziaObfsParams": MessageLookupByLibrary.simpleMessage(
      "AmneziaWG 2/3 混淆參數 (Jc / Jmin / Jmax / S1 / S2 / H1-H4)",
    ),
    "app": MessageLookupByLibrary.simpleMessage("應用"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage("應用存取控制"),
    "appDesc": MessageLookupByLibrary.simpleMessage("處理應用相關設定"),
    "application": MessageLookupByLibrary.simpleMessage("應用程式"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage("修改應用程式設定"),
    "ascending": MessageLookupByLibrary.simpleMessage("升冪"),
    "authorized": MessageLookupByLibrary.simpleMessage("已授權"),
    "auto": MessageLookupByLibrary.simpleMessage("自動"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("自動檢查更新"),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage("應用啟動時自動檢查更新"),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage("自動關閉連線"),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "切換節點後自動關閉連線",
    ),
    "autoDelayTest": MessageLookupByLibrary.simpleMessage("啟動後自動延遲測速"),
    "autoDelayTestDesc": MessageLookupByLibrary.simpleMessage(
      "服務啟動成功後，自動對當前節點或鏈路做一次延遲測試",
    ),
    "autoInjectGroups": MessageLookupByLibrary.simpleMessage("注入策略群組"),
    "autoInjectGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "將已啟用的落地代理加入策略群組",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("開機啟動"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage("跟隨系統自動啟動"),
    "autoRun": MessageLookupByLibrary.simpleMessage("自動連線"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage("應用打開後自動連線"),
    "autoScroll": MessageLookupByLibrary.simpleMessage("自動滾動"),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage("自動設定系統 DNS"),
    "autoSetSystemDnsUnsupported": MessageLookupByLibrary.simpleMessage(
      "自動設定 DNS 需要 systemd-resolved（resolvectl），目前系統沒有。",
    ),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("自動更新"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage("自動更新間隔（分鐘）"),
    "back": MessageLookupByLibrary.simpleMessage("返回"),
    "backup": MessageLookupByLibrary.simpleMessage("備份"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage("備份與還原"),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "透過 WebDAV 或本地同步資料",
    ),
    "backupCheckDetails": MessageLookupByLibrary.simpleMessage("檢查詳細資料"),
    "backupDeviceAccess": MessageLookupByLibrary.simpleMessage(
      "裝置金鑰僅限本機。換機後須重新授權組網和受保護的 WebDAV 帳號。",
    ),
    "backupManualConflict": MessageLookupByLibrary.simpleMessage(
      "本機來源衝突，無法合併。取代會覆寫這些來源。",
    ),
    "backupManualRestorable": MessageLookupByLibrary.simpleMessage(
      "可復原的手動節點來源",
    ),
    "backupManualSkipped": MessageLookupByLibrary.simpleMessage(
      "無法移轉 · 找不到唯一相符的節點",
    ),
    "backupPartialHint": MessageLookupByLibrary.simpleMessage(
      "僅合併通過檢查的訂閱。略過異常訂閱、彙總、指令碼和其他設定。",
    ),
    "backupPassword": MessageLookupByLibrary.simpleMessage("備份密碼"),
    "backupPreviewValidProfiles": MessageLookupByLibrary.simpleMessage(
      "預覽可用訂閱",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("備份成功"),
    "basicConfig": MessageLookupByLibrary.simpleMessage("內核配置"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage("全域修改內核配置"),
    "batchCheckingProgress": m18,
    "batchImportLinks": MessageLookupByLibrary.simpleMessage("批次匯入連結"),
    "batchImportParseFailed": MessageLookupByLibrary.simpleMessage(
      "未能解析到有效節點連結，請核對格式",
    ),
    "batchImportPasteHint": MessageLookupByLibrary.simpleMessage(
      "在此貼上節點分享連結或節點設定 (YAML/JSON)...",
    ),
    "batchImportShareLinks": MessageLookupByLibrary.simpleMessage("批次匯入分享連結"),
    "batchImportSuccess": m19,
    "batchImportSupportHint": MessageLookupByLibrary.simpleMessage(
      "支援單條/多行連結或 YAML/JSON 節點片段：",
    ),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage("電池優化"),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "請求 Android 電池最佳化白名單權限",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("綁定"),
    "blacklist": MessageLookupByLibrary.simpleMessage("黑名單"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("黑名單模式"),
    "blockComment": MessageLookupByLibrary.simpleMessage("註解"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("排除網域"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage("僅在系統代理啟用時生效"),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage("繞過私有網路"),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "自動繞過私有網路 IP 位址",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("快取演算法"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage("快取已損壞，是否清空？"),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage("相機權限被拒絕"),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "掃描二維碼需要相機權限，請在設定中授予相機權限。",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("取消"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage("取消過濾系統應用程式"),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("取消全選"),
    "cardFollowMain": MessageLookupByLibrary.simpleMessage("跟隨主選擇"),
    "cardHopValue": m20,
    "cardNodeSelect": MessageLookupByLibrary.simpleMessage("節點選擇"),
    "cardSelect": MessageLookupByLibrary.simpleMessage("選擇"),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("全部"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("國內直連"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("加密貨幣"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage("開發者"),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("遊戲中心"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("社群平台"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("串流媒體"),
    "chainAddRelay": MessageLookupByLibrary.simpleMessage("新增中轉伺服器"),
    "chainAddRelayDesc": MessageLookupByLibrary.simpleMessage(
      "在現有鏈路末端、落地出口之前插入一級中轉",
    ),
    "chainAvgLatency": MessageLookupByLibrary.simpleMessage("平均延遲"),
    "chainCreateSupportPackage": MessageLookupByLibrary.simpleMessage("建立支援套件"),
    "chainCreatingPackage": MessageLookupByLibrary.simpleMessage("建立中…"),
    "chainDecisionSupport": MessageLookupByLibrary.simpleMessage("決策支援"),
    "chainDelete": MessageLookupByLibrary.simpleMessage("刪除"),
    "chainDeleteHop": MessageLookupByLibrary.simpleMessage("刪除這一跳"),
    "chainDeviceSide": MessageLookupByLibrary.simpleMessage("裝置端"),
    "chainDiagnosticPackage": MessageLookupByLibrary.simpleMessage("診斷套件"),
    "chainDiagnosticTitle": MessageLookupByLibrary.simpleMessage("鏈式診斷"),
    "chainDiagnostics": MessageLookupByLibrary.simpleMessage("診斷資訊"),
    "chainDiagnosticsFailed": MessageLookupByLibrary.simpleMessage(
      "上次探測失敗，展開可看它到底測了什麼。",
    ),
    "chainDiagnosticsOk": MessageLookupByLibrary.simpleMessage(
      "已探測過，展開可看它用的拓撲。",
    ),
    "chainDialerValue": m21,
    "chainDisabled": MessageLookupByLibrary.simpleMessage("未啟用"),
    "chainEdit": MessageLookupByLibrary.simpleMessage("編輯"),
    "chainEditLanding": MessageLookupByLibrary.simpleMessage("編輯落地代理"),
    "chainEnabled": MessageLookupByLibrary.simpleMessage("已成功啟用鏈式代理模式"),
    "chainEnterServer": MessageLookupByLibrary.simpleMessage("請先輸入伺服器位址"),
    "chainEnterServerHint": MessageLookupByLibrary.simpleMessage("請輸入伺服器位址"),
    "chainEventsLabel": MessageLookupByLibrary.simpleMessage("事件"),
    "chainExportReport": MessageLookupByLibrary.simpleMessage("匯出報告"),
    "chainExporting": MessageLookupByLibrary.simpleMessage("匯出中…"),
    "chainFailed": MessageLookupByLibrary.simpleMessage("失敗"),
    "chainFailuresLabel": MessageLookupByLibrary.simpleMessage("失敗"),
    "chainFollowMain": MessageLookupByLibrary.simpleMessage("跟隨主選擇"),
    "chainGeneratedOn": MessageLookupByLibrary.simpleMessage("產生於"),
    "chainHealthLabel": MessageLookupByLibrary.simpleMessage("健康"),
    "chainHealthScore": MessageLookupByLibrary.simpleMessage("健康評分"),
    "chainHelpHop": MessageLookupByLibrary.simpleMessage(
      "• 前置跳板 (Hop)：由本機連接的首級中繼節點，負責第一級網路中轉。",
    ),
    "chainHelpMultiHop": MessageLookupByLibrary.simpleMessage(
      "• 多跳鏈路傳輸：透過前置跳板與落地節點分級路由，實現流量分層轉發與網路拓撲解耦。",
    ),
    "chainHelpTitle": MessageLookupByLibrary.simpleMessage("什麼是前置跳板與落地節點？"),
    "chainHopExitNode": MessageLookupByLibrary.simpleMessage("第三跳（出口節點）"),
    "chainHopIncomplete": MessageLookupByLibrary.simpleMessage(
      "三跳鏈路未完整：請選擇中轉節點與出口節點",
    ),
    "chainHopMode": MessageLookupByLibrary.simpleMessage("鏈路跳數"),
    "chainHopModeDesc": MessageLookupByLibrary.simpleMessage(
      "二跳為「前置跳板 → 落地出口」；三跳額外插入一個中轉節點",
    ),
    "chainHopNotSelected": MessageLookupByLibrary.simpleMessage("未選擇"),
    "chainHopRelayNode": MessageLookupByLibrary.simpleMessage("第二跳（中轉節點）"),
    "chainHopUnavailable": MessageLookupByLibrary.simpleMessage(
      "無法讀取目前可用節點清單，未能完成節點可用性校驗",
    ),
    "chainInheritDefault": MessageLookupByLibrary.simpleMessage("留空則繼承全域預設跳板"),
    "chainIntelAnalytics": MessageLookupByLibrary.simpleMessage("智能分析"),
    "chainIpOrDomain": MessageLookupByLibrary.simpleMessage("IP 或域名"),
    "chainLandingProxyNone": MessageLookupByLibrary.simpleMessage("預設 (無)"),
    "chainMainTargets": MessageLookupByLibrary.simpleMessage("主流目標服務連通性"),
    "chainNeedLanding": MessageLookupByLibrary.simpleMessage(
      "請先新增並啟用至少一個落地代理節點",
    ),
    "chainNoMatch": MessageLookupByLibrary.simpleMessage("目前篩選條件下沒有節點"),
    "chainNoResidential": MessageLookupByLibrary.simpleMessage("尚未設定落地住宅節點"),
    "chainNodeDeviceApp": MessageLookupByLibrary.simpleMessage("裝置應用"),
    "chainNodeGroupNodes": MessageLookupByLibrary.simpleMessage("本組節點"),
    "chainNodeLocal": MessageLookupByLibrary.simpleMessage("本機"),
    "chainNodePreProxy": MessageLookupByLibrary.simpleMessage("前置代理"),
    "chainNodeReliability": MessageLookupByLibrary.simpleMessage("節點可靠性"),
    "chainNodeSubscription": MessageLookupByLibrary.simpleMessage("訂閱節點"),
    "chainNoneDirect": MessageLookupByLibrary.simpleMessage("無（直連訂閱節點）"),
    "chainNotProbed": MessageLookupByLibrary.simpleMessage(
      "尚未探測：顏色僅表示設定，不代表鏈路健康",
    ),
    "chainOpenFolder": MessageLookupByLibrary.simpleMessage("開啟資料夾"),
    "chainOptional": MessageLookupByLibrary.simpleMessage("選填"),
    "chainPackageReady": MessageLookupByLibrary.simpleMessage("套件已就緒"),
    "chainPartialProbe": MessageLookupByLibrary.simpleMessage(
      "部分鏈路缺少探測結果：未探測的節點保持中性色",
    ),
    "chainPreProxyNone": MessageLookupByLibrary.simpleMessage("直連 (無)"),
    "chainProbeNow": MessageLookupByLibrary.simpleMessage("探測鏈路"),
    "chainProbePassed": MessageLookupByLibrary.simpleMessage(
      "逐跳探測通過；端到端出口可用性請以實際存取為準",
    ),
    "chainProbeResult": MessageLookupByLibrary.simpleMessage("探測結果"),
    "chainProbing": MessageLookupByLibrary.simpleMessage("鏈路探測中…"),
    "chainProtocolWarning": MessageLookupByLibrary.simpleMessage(
      "協議限制：reality / shadowtls / hy2 / tuic 這類協議經中轉時可能連不通，也測不出延遲；中轉出口建議用 ss / vmess / socks5。",
    ),
    "chainProxy": MessageLookupByLibrary.simpleMessage("鏈式代理"),
    "chainProxyDesc": MessageLookupByLibrary.simpleMessage(
      "設定前置跳板與落地靜態住宅 IP 代理",
    ),
    "chainReady": MessageLookupByLibrary.simpleMessage("已就緒"),
    "chainRelayIndex": m22,
    "chainResetFilter": MessageLookupByLibrary.simpleMessage("重設篩選"),
    "chainResidentialExample": MessageLookupByLibrary.simpleMessage(
      "例：美國家庭住宅IP 01",
    ),
    "chainResidentialIp": m23,
    "chainSearchNode": MessageLookupByLibrary.simpleMessage("搜尋節點"),
    "chainShareLabel": MessageLookupByLibrary.simpleMessage("分享"),
    "chainSpeedTest": MessageLookupByLibrary.simpleMessage("測速"),
    "chainSupportTitle": MessageLookupByLibrary.simpleMessage("鏈式支援"),
    "chainTargetNet": MessageLookupByLibrary.simpleMessage("目標網路"),
    "chainTimeout": MessageLookupByLibrary.simpleMessage("逾時"),
    "chainTopFailureReason": MessageLookupByLibrary.simpleMessage("主要失敗原因"),
    "chainTopology": MessageLookupByLibrary.simpleMessage("動態鏈路拓撲"),
    "chainTopologyPreview": MessageLookupByLibrary.simpleMessage("鏈式路由拓撲預覽"),
    "changesAdded": MessageLookupByLibrary.simpleMessage("新增"),
    "changesAfterCount": MessageLookupByLibrary.simpleMessage("更新後節點（比較範圍）"),
    "changesBeforeCount": MessageLookupByLibrary.simpleMessage("更新前節點（比較範圍）"),
    "changesCategoryAlpn": MessageLookupByLibrary.simpleMessage("ALPN 設定發生變化"),
    "changesCategoryAuthentication": MessageLookupByLibrary.simpleMessage(
      "驗證設定發生變化",
    ),
    "changesCategoryDialer": MessageLookupByLibrary.simpleMessage(
      "撥號或前置設定參照發生變化",
    ),
    "changesCategoryGrpc": MessageLookupByLibrary.simpleMessage("gRPC 設定發生變化"),
    "changesCategoryOther": MessageLookupByLibrary.simpleMessage("節點設定已變化"),
    "changesCategoryPort": MessageLookupByLibrary.simpleMessage("連接埠發生變化"),
    "changesCategoryProtocol": MessageLookupByLibrary.simpleMessage(
      "通訊協定類型發生變化",
    ),
    "changesCategoryReality": MessageLookupByLibrary.simpleMessage(
      "Reality 設定發生變化",
    ),
    "changesCategoryServer": MessageLookupByLibrary.simpleMessage("伺服器位址發生變化"),
    "changesCategorySni": MessageLookupByLibrary.simpleMessage("SNI 設定發生變化"),
    "changesCategoryTls": MessageLookupByLibrary.simpleMessage("TLS 設定發生變化"),
    "changesCategoryTransport": MessageLookupByLibrary.simpleMessage(
      "傳輸協定設定發生變化",
    ),
    "changesCategoryUdp": MessageLookupByLibrary.simpleMessage("UDP 設定發生變化"),
    "changesCategoryWebSocket": MessageLookupByLibrary.simpleMessage(
      "WebSocket 設定發生變化",
    ),
    "changesEncrypted": MessageLookupByLibrary.simpleMessage("加密設定：無法安全比較"),
    "changesFilterScope": m24,
    "changesFirstImport": MessageLookupByLibrary.simpleMessage("首次更新：沒有舊版本基準"),
    "changesFound": MessageLookupByLibrary.simpleMessage("訂閱節點有變化"),
    "changesGroupOrder": MessageLookupByLibrary.simpleMessage("策略群組順序已變更"),
    "changesGroups": MessageLookupByLibrary.simpleMessage("策略群組有變化"),
    "changesImpact": MessageLookupByLibrary.simpleMessage("可能的使用影響"),
    "changesImpactScope": MessageLookupByLibrary.simpleMessage(
      "以上僅為靜態提示。儲存的選擇不代表實際執行節點或執行故障；未修改任何選擇或規則。",
    ),
    "changesInvalidBaseline": MessageLookupByLibrary.simpleMessage("舊設定無法可靠比較"),
    "changesManualKept": MessageLookupByLibrary.simpleMessage("手動節點已保留"),
    "changesManualMatchUnknown": MessageLookupByLibrary.simpleMessage(
      "部分節點與已儲存的手動節點相同，因此無法確認節點總數及變化。",
    ),
    "changesMissingBaseline": MessageLookupByLibrary.simpleMessage(
      "舊設定不存在，變化情況未知",
    ),
    "changesModified": MessageLookupByLibrary.simpleMessage("設定變化"),
    "changesNoMatches": MessageLookupByLibrary.simpleMessage("沒有符合的變化詳細資料"),
    "changesNoRetainedMatches": MessageLookupByLibrary.simpleMessage(
      "已保留的詳細資料中沒有符合項目；其他變化可能超出詳細資料保留上限。",
    ),
    "changesNone": MessageLookupByLibrary.simpleMessage("節點無變化"),
    "changesOrderOnly": MessageLookupByLibrary.simpleMessage("僅節點或策略群組順序變化"),
    "changesPartial": MessageLookupByLibrary.simpleMessage("部分比較：僅包含能夠可靠比較的內容"),
    "changesPreviousName": m25,
    "changesPrivateNode": MessageLookupByLibrary.simpleMessage("已隱藏節點名稱"),
    "changesProviderDefinitions": MessageLookupByLibrary.simpleMessage(
      "Provider 定義有變化；未額外取得或比較其內部節點。",
    ),
    "changesReferences": MessageLookupByLibrary.simpleMessage("靜態參照可能需要檢查"),
    "changesRemoved": MessageLookupByLibrary.simpleMessage("移除"),
    "changesRenamed": MessageLookupByLibrary.simpleMessage("名稱變化"),
    "changesResourceLimit": MessageLookupByLibrary.simpleMessage(
      "達到比較資源上限，變化情況未知",
    ),
    "changesSavedModified": MessageLookupByLibrary.simpleMessage(
      "儲存的選擇參照了設定變化節點",
    ),
    "changesSavedRemoved": MessageLookupByLibrary.simpleMessage(
      "儲存的選擇可能參照已移除節點",
    ),
    "changesScope": MessageLookupByLibrary.simpleMessage(
      "僅比較訂閱檔案中可可靠識別的內嵌節點；不包含 Provider 內部節點、指令碼、覆寫及實際執行設定。",
    ),
    "changesSelectionImpactUnknown": MessageLookupByLibrary.simpleMessage(
      "無法確認對已儲存選擇的影響。",
    ),
    "changesSourceChanged": MessageLookupByLibrary.simpleMessage(
      "來源已變更，此比較不再代表目前來源",
    ),
    "changesSyncFound": m26,
    "changesSyncNone": MessageLookupByLibrary.simpleMessage("訂閱同步完成，節點無變化"),
    "changesTitle": MessageLookupByLibrary.simpleMessage("訂閱變化"),
    "changesTotals": m27,
    "changesTruncated": m28,
    "changesUnavailable": MessageLookupByLibrary.simpleMessage("更新完成，變化比較無法使用"),
    "changesView": MessageLookupByLibrary.simpleMessage("檢視變化"),
    "checkError": MessageLookupByLibrary.simpleMessage("檢測失敗"),
    "checkFailed": MessageLookupByLibrary.simpleMessage("逾時"),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage("請先新增配置"),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("檢查更新"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage("目前的應用程式已經是最新版了"),
    "checkUpdatePrerelease": MessageLookupByLibrary.simpleMessage("預覽版"),
    "checkUpdateStable": MessageLookupByLibrary.simpleMessage("正式版"),
    "checking": MessageLookupByLibrary.simpleMessage("檢測中..."),
    "cipher": MessageLookupByLibrary.simpleMessage("加密方式"),
    "cipherLabel": MessageLookupByLibrary.simpleMessage("加密方式"),
    "circle": MessageLookupByLibrary.simpleMessage("圓環流轉"),
    "clear": MessageLookupByLibrary.simpleMessage("清空"),
    "clearCacheDesc": MessageLookupByLibrary.simpleMessage(
      "是否需要清理 FakeIP & DNS 快取？",
    ),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("清理快取"),
    "clearData": MessageLookupByLibrary.simpleMessage("清除資料"),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "此操作將會重置應用程式, 請注意備份, 確定要繼續嗎？",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage("危險操作"),
    "clearInvalidProxies": MessageLookupByLibrary.simpleMessage("清理不可用節點"),
    "clearedInvalidCount": m29,
    "clipboard": MessageLookupByLibrary.simpleMessage("剪貼簿"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage("自動獲取剪貼簿訂閱連結"),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("匯出剪貼簿"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("剪貼簿匯入"),
    "close": MessageLookupByLibrary.simpleMessage("關閉"),
    "closeAll": MessageLookupByLibrary.simpleMessage("關閉全部"),
    "color": MessageLookupByLibrary.simpleMessage("顏色"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("配色方案"),
    "colorSourceSystemUnavailable": MessageLookupByLibrary.simpleMessage(
      "莫奈取色需要 Android 12 及以上，目前裝置會回退到系統強調色",
    ),
    "columns": MessageLookupByLibrary.simpleMessage("列數"),
    "compatible": MessageLookupByLibrary.simpleMessage("相容模式"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "開啟將失去部分應用能力，獲得全量的 Clash 支援",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage("並發限制"),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage(
      "每批同時測速的節點數量，最多 50 個。低效能裝置建議 8–16。",
    ),
    "configAggregateStage": MessageLookupByLibrary.simpleMessage("聚合產生"),
    "configAppliedAt": MessageLookupByLibrary.simpleMessage("Core 上次接受"),
    "configCandidate": MessageLookupByLibrary.simpleMessage("待套用預覽"),
    "configConstraints": MessageLookupByLibrary.simpleMessage("用戶端限制"),
    "configHistoryChooseSection": MessageLookupByLibrary.simpleMessage(
      "請至少選取一個有變更的區段。",
    ),
    "configHistoryClear": MessageLookupByLibrary.simpleMessage("清除歷程"),
    "configHistoryClearConfirm": MessageLookupByLibrary.simpleMessage(
      "刪除此訂閱的所有還原點？",
    ),
    "configHistoryCompareVersions": MessageLookupByLibrary.simpleMessage(
      "比較版本",
    ),
    "configHistoryConflictWarning": MessageLookupByLibrary.simpleMessage(
      "前置規則或不存在的策略組可能影響行為；此處不會模擬複雜規則比對。",
    ),
    "configHistoryCreate": MessageLookupByLibrary.simpleMessage("建立還原點"),
    "configHistoryCreated": MessageLookupByLibrary.simpleMessage("已建立還原點。"),
    "configHistoryCurrentVersion": MessageLookupByLibrary.simpleMessage("目前版本"),
    "configHistoryDelete": MessageLookupByLibrary.simpleMessage("刪除還原點"),
    "configHistoryDeleteConfirm": MessageLookupByLibrary.simpleMessage(
      "刪除此還原點？",
    ),
    "configHistoryDescription": MessageLookupByLibrary.simpleMessage(
      "歷程依此訂閱隔離，只保存本機規則與 DNS 覆寫，不保存訂閱內容、Provider 或指令碼。",
    ),
    "configHistoryDnsRequiresActive": MessageLookupByLibrary.simpleMessage(
      "只有目前啟用的訂閱可以還原 DNS。",
    ),
    "configHistoryEmpty": MessageLookupByLibrary.simpleMessage("尚無還原點"),
    "configHistoryIdentityChanged": MessageLookupByLibrary.simpleMessage(
      "訂閱已變更，請重新載入歷程後再還原。",
    ),
    "configHistoryLoadFailed": MessageLookupByLibrary.simpleMessage(
      "無法載入設定歷程。",
    ),
    "configHistoryNoDifference": MessageLookupByLibrary.simpleMessage(
      "此設定區段沒有變更。",
    ),
    "configHistoryOperationBeforeChange": MessageLookupByLibrary.simpleMessage(
      "設定變更前",
    ),
    "configHistoryOperationManual": MessageLookupByLibrary.simpleMessage(
      "手動還原點",
    ),
    "configHistoryOperationRestore": MessageLookupByLibrary.simpleMessage(
      "還原後",
    ),
    "configHistoryPreviewImpact": MessageLookupByLibrary.simpleMessage(
      "只會變更所選的使用者管理區段，不會取代訂閱、Provider、指令碼或 Core 執行狀態。",
    ),
    "configHistoryPreviewTitle": MessageLookupByLibrary.simpleMessage("確認還原內容"),
    "configHistoryRestoreSelected": MessageLookupByLibrary.simpleMessage(
      "還原所選區段",
    ),
    "configHistoryRestoreSuccess": MessageLookupByLibrary.simpleMessage(
      "已還原所選區段。",
    ),
    "configHistorySavedVersion": MessageLookupByLibrary.simpleMessage("歷史版本"),
    "configHistoryScriptRulesBlocked": MessageLookupByLibrary.simpleMessage(
      "目前的覆寫指令碼正在管理這些規則，無法用本機歷程取代。",
    ),
    "configHistorySectionDns": MessageLookupByLibrary.simpleMessage(
      "本機 DNS 覆寫",
    ),
    "configHistorySectionRules": MessageLookupByLibrary.simpleMessage("本機規則"),
    "configHistorySelectTwoVersions": MessageLookupByLibrary.simpleMessage(
      "選擇兩個版本進行比較。",
    ),
    "configHistorySource": MessageLookupByLibrary.simpleMessage("來源"),
    "configHistorySourceAutomatic": MessageLookupByLibrary.simpleMessage(
      "變更前自動儲存",
    ),
    "configHistorySourceManual": MessageLookupByLibrary.simpleMessage("由你建立"),
    "configHistorySourceRestore": MessageLookupByLibrary.simpleMessage("設定還原"),
    "configHistoryTitle": MessageLookupByLibrary.simpleMessage("設定歷程"),
    "configPrivateDns": MessageLookupByLibrary.simpleMessage("私人 DNS 保護"),
    "configTrail": MessageLookupByLibrary.simpleMessage("設定來源"),
    "configTrailHint": MessageLookupByLibrary.simpleMessage(
      "後續修改優先。預覽不展開 Provider，也不執行指令碼。",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("確定"),
    "confirmClearInvalid": MessageLookupByLibrary.simpleMessage(
      "確定清理所有檢測為不可用的住宅 IP 嗎？",
    ),
    "confirmDelete": MessageLookupByLibrary.simpleMessage("確認刪除"),
    "confirmDeleteNodeMsg": m30,
    "confirmImport": MessageLookupByLibrary.simpleMessage("確認匯入"),
    "confirmPassword": MessageLookupByLibrary.simpleMessage("確認密碼"),
    "connection": MessageLookupByLibrary.simpleMessage("活躍連線"),
    "connectionAdvanced": MessageLookupByLibrary.simpleMessage("進階連線資訊"),
    "connectionAwaitingCheck": MessageLookupByLibrary.simpleMessage("網路尚待驗證"),
    "connectionBrowser": MessageLookupByLibrary.simpleMessage("瀏覽器環境"),
    "connectionBrowserRequired": MessageLookupByLibrary.simpleMessage(
      "需要瀏覽器配合 · 未偵測",
    ),
    "connectionCheckScope": MessageLookupByLibrary.simpleMessage(
      "延遲與網路檢測僅代表所測路徑；最近 IP 結果可能早於節點切換。",
    ),
    "connectionConnected": MessageLookupByLibrary.simpleMessage("已連線"),
    "connectionCurrentNode": MessageLookupByLibrary.simpleMessage("目前節點"),
    "connectionDetails": MessageLookupByLibrary.simpleMessage("連線詳情"),
    "connectionDetectedAt": MessageLookupByLibrary.simpleMessage("偵測時間"),
    "connectionDeviceZone": MessageLookupByLibrary.simpleMessage("裝置時區"),
    "connectionDirectScope": MessageLookupByLibrary.simpleMessage(
      "本次偵測使用裝置網路直連，不代表代理出口。",
    ),
    "connectionDisabled": MessageLookupByLibrary.simpleMessage("已關閉"),
    "connectionDisconnected": MessageLookupByLibrary.simpleMessage("未連線"),
    "connectionDns": MessageLookupByLibrary.simpleMessage("DNS 解析"),
    "connectionDnsConfig": MessageLookupByLibrary.simpleMessage("DNS 覆寫摘要"),
    "connectionDnsLookup": MessageLookupByLibrary.simpleMessage("查詢 DNS"),
    "connectionDnsScope": MessageLookupByLibrary.simpleMessage(
      "只驗證本次網域、記錄類型和所選解析來源，不代表 DNS 洩漏偵測。",
    ),
    "connectionDomesticScope": MessageLookupByLibrary.simpleMessage(
      "國內介面偵測結果，使用目前網路規則。",
    ),
    "connectionDownload": MessageLookupByLibrary.simpleMessage("下載速度"),
    "connectionDuration": MessageLookupByLibrary.simpleMessage("連線時間"),
    "connectionEnabled": MessageLookupByLibrary.simpleMessage("已開啟"),
    "connectionEnvironment": MessageLookupByLibrary.simpleMessage("網路環境一致性"),
    "connectionExit": MessageLookupByLibrary.simpleMessage("網路出口"),
    "connectionExitScope": MessageLookupByLibrary.simpleMessage(
      "僅代表偵測請求的出口；規則模式下其他流量可能使用不同路徑。",
    ),
    "connectionExitZone": MessageLookupByLibrary.simpleMessage("出口推定時區"),
    "connectionHealth": MessageLookupByLibrary.simpleMessage("連線健康"),
    "connectionKnownTopology": MessageLookupByLibrary.simpleMessage(
      "已設定拓撲 · 不代表鏈路已驗證",
    ),
    "connectionLastIp": MessageLookupByLibrary.simpleMessage("最近網路檢測 IP"),
    "connectionLimited": MessageLookupByLibrary.simpleMessage("連線受限"),
    "connectionNoSelection": MessageLookupByLibrary.simpleMessage("尚未選擇節點"),
    "connectionNoSnapshot": MessageLookupByLibrary.simpleMessage("尚無執行快照"),
    "connectionObserved": MessageLookupByLibrary.simpleMessage("偵測結果"),
    "connectionOffsetEstimate": MessageLookupByLibrary.simpleMessage(
      "按偵測時的偏移估算",
    ),
    "connectionOpenDetails": MessageLookupByLibrary.simpleMessage("查看詳情瞭解錯誤"),
    "connectionOperationFailed": MessageLookupByLibrary.simpleMessage("操作失敗"),
    "connectionPathVerified": MessageLookupByLibrary.simpleMessage("已驗證檢測路徑可用"),
    "connectionProfileDns": MessageLookupByLibrary.simpleMessage(
      "遵循設定與腳本；未讀取執行中 DNS",
    ),
    "connectionProxyPath": MessageLookupByLibrary.simpleMessage("代理鏈路"),
    "connectionRefresh": MessageLookupByLibrary.simpleMessage("重新偵測"),
    "connectionRegion": MessageLookupByLibrary.simpleMessage("出口地區"),
    "connectionResolvedNode": MessageLookupByLibrary.simpleMessage("目前解析節點"),
    "connectionSameZone": MessageLookupByLibrary.simpleMessage("目前偏移相同"),
    "connectionSource": MessageLookupByLibrary.simpleMessage("資料來源"),
    "connectionStale": MessageLookupByLibrary.simpleMessage("上次偵測 · 已過期"),
    "connectionStatus": MessageLookupByLibrary.simpleMessage("連線狀態"),
    "connectionTakeover": MessageLookupByLibrary.simpleMessage("系統網路接管"),
    "connectionUntested": MessageLookupByLibrary.simpleMessage("未偵測"),
    "connectionUpload": MessageLookupByLibrary.simpleMessage("上傳速度"),
    "connectionZoneDifference": MessageLookupByLibrary.simpleMessage("時區偏差"),
    "connectionZoneNote": MessageLookupByLibrary.simpleMessage(
      "根據出口定位推定，時區不同不代表洩漏。",
    ),
    "connectionZoneUnknown": MessageLookupByLibrary.simpleMessage("無法確定"),
    "connections": MessageLookupByLibrary.simpleMessage("連線"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage("查看目前連線資料"),
    "connectionsSort": MessageLookupByLibrary.simpleMessage("連接排序"),
    "connectivity": MessageLookupByLibrary.simpleMessage("連通性："),
    "contactMe": MessageLookupByLibrary.simpleMessage("聯絡我"),
    "content": MessageLookupByLibrary.simpleMessage("內容"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("內容主題"),
    "continent": MessageLookupByLibrary.simpleMessage("大洲"),
    "controlNextStart": MessageLookupByLibrary.simpleMessage("服務未啟動 · 下次啟動時生效"),
    "controlSecret": MessageLookupByLibrary.simpleMessage("控制密碼"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "RESTful API 的存取密碼",
    ),
    "controllerPortFallback": MessageLookupByLibrary.simpleMessage("控制器連接埠避讓"),
    "controllerPortFallbackDesc": MessageLookupByLibrary.simpleMessage(
      "啟動時 9090 被佔用就換一個空閒連接埠，否則通知列卡片會連不上內核。",
    ),
    "copiedPackageName": MessageLookupByLibrary.simpleMessage("已複製包名"),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage("已複製到剪貼簿"),
    "copy": MessageLookupByLibrary.simpleMessage("複製"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("複製環境變數"),
    "copyLink": MessageLookupByLibrary.simpleMessage("複製連結"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("複製成功"),
    "core": MessageLookupByLibrary.simpleMessage("內核"),
    "coreAutoRestart": MessageLookupByLibrary.simpleMessage("內核意外退出，正在自動重啟"),
    "coreAutoRestartFailed": MessageLookupByLibrary.simpleMessage(
      "內核反覆退出，已停止自動重啟",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("已連線"),
    "coreInfo": MessageLookupByLibrary.simpleMessage("內核資訊"),
    "coreStatus": MessageLookupByLibrary.simpleMessage("核心負載詳情"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("已掛起"),
    "country": MessageLookupByLibrary.simpleMessage("區域"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("國家 / 地區"),
    "crashTest": MessageLookupByLibrary.simpleMessage("崩潰測試"),
    "create": MessageLookupByLibrary.simpleMessage("建立"),
    "createEmptyGroup": MessageLookupByLibrary.simpleMessage("新增空白分組"),
    "createEmptyGroupDesc": MessageLookupByLibrary.simpleMessage(
      "建立一個新的空白配置，支援手動錄入與管理全協定自建節點",
    ),
    "createEmptyGroupHint": MessageLookupByLibrary.simpleMessage(
      "建立空白分組後，您可以手動錄入各協定節點或一鍵批次匯入分享連結。",
    ),
    "createGroupFailed": m31,
    "createGroupSuccess": m32,
    "creationTime": MessageLookupByLibrary.simpleMessage("建立時間"),
    "custom": MessageLookupByLibrary.simpleMessage("自訂"),
    "customConfigHintText": MessageLookupByLibrary.simpleMessage(
      "在此輸入或貼上完整的節點 YAML 或 JSON 設定片段：",
    ),
    "customConfigLabel": MessageLookupByLibrary.simpleMessage(
      "自訂設定 (YAML / JSON)",
    ),
    "customConfigNode": MessageLookupByLibrary.simpleMessage("自訂設定節點"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage("個人化標題"),
    "customLandingProxyName": MessageLookupByLibrary.simpleMessage("自訂落地節點名稱"),
    "customNodesDefaultName": MessageLookupByLibrary.simpleMessage("自建節點"),
    "customPreProxyName": MessageLookupByLibrary.simpleMessage("自訂前置節點名稱"),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage("自訂規則開關"),
    "customUrl": MessageLookupByLibrary.simpleMessage("自訂 URL"),
    "cut": MessageLookupByLibrary.simpleMessage("剪下"),
    "dark": MessageLookupByLibrary.simpleMessage("深色"),
    "darkIcon": MessageLookupByLibrary.simpleMessage("深色圖示"),
    "darkIconDesc": MessageLookupByLibrary.simpleMessage("手動切換深色系桌面應用程式圖示"),
    "dashboard": MessageLookupByLibrary.simpleMessage("首頁"),
    "davOldKeyNotRemoved": MessageLookupByLibrary.simpleMessage(
      "設定已儲存，但未能從鑰匙圈移除舊的 WebDAV 密碼。",
    ),
    "davProtectPassword": MessageLookupByLibrary.simpleMessage("將密碼存入本機鑰匙圈"),
    "davVaultAddress": MessageLookupByLibrary.simpleMessage(
      "請使用不含帳號密碼、查詢參數或片段的位址。",
    ),
    "davVaultUnavailable": MessageLookupByLibrary.simpleMessage(
      "無法驗證鑰匙圈存取權限。請解鎖後重試。",
    ),
    "days": m33,
    "dedicatedGroup": MessageLookupByLibrary.simpleMessage("建立專屬鏈式代理組"),
    "dedicatedGroupDesc": MessageLookupByLibrary.simpleMessage(
      "在代理頁面生成「🔗 鏈式代理」獨立策略組卡片",
    ),
    "defaultDialerProxy": MessageLookupByLibrary.simpleMessage("預設前置跳板"),
    "defaultDialerProxyDesc": MessageLookupByLibrary.simpleMessage(
      "落地代理預設使用的前置節點或策略組（建議設定為節點選擇組）",
    ),
    "defaultGateway": MessageLookupByLibrary.simpleMessage("預設閘道"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("預設網域名稱伺服器"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "用於解析 DNS 伺服器",
    ),
    "defaultSort": MessageLookupByLibrary.simpleMessage("按預設排序"),
    "defaultText": MessageLookupByLibrary.simpleMessage("預設"),
    "delay": MessageLookupByLibrary.simpleMessage("延遲"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("延遲動畫"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage("自訂測試過程中的動畫顯示"),
    "delaySort": MessageLookupByLibrary.simpleMessage("按延遲排序"),
    "delete": MessageLookupByLibrary.simpleMessage("刪除"),
    "deleteMultipTip": m34,
    "deleteNode": MessageLookupByLibrary.simpleMessage("刪除節點"),
    "deleteTip": m35,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage("刪除轉發"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Fluxora 基於強大靈活的 Mihomo (Clash.Meta) 代理核心，致力於更好的體驗，我們的願景: 清晰的路由，平静的掌控",
    ),
    "descending": MessageLookupByLibrary.simpleMessage("降冪"),
    "destination": MessageLookupByLibrary.simpleMessage("目標地址"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage("目標地理定位"),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("目標 IP ASN"),
    "details": MessageLookupByLibrary.simpleMessage("詳情"),
    "detectionTip": MessageLookupByLibrary.simpleMessage("依賴第三方 API，僅供參考"),
    "developerMode": MessageLookupByLibrary.simpleMessage("開發者模式"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage("開發者模式已啟用。"),
    "diagnosticAdvice": MessageLookupByLibrary.simpleMessage("智慧排障建議"),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage("啟用撥號 IP4P 位址轉換"),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "啟用撥號器的 IP4P 地址轉換功能",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("直連"),
    "directConnection": MessageLookupByLibrary.simpleMessage("DIRECT (直連不走跳板)"),
    "directNameserver": MessageLookupByLibrary.simpleMessage("直連網域名稱伺服器"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage("用於解析直連出口的網域"),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "直連 DNS 遵循規則",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("禁用QUIC"),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "停用 QUIC 以解決特定網路問題",
    ),
    "disclaimer": MessageLookupByLibrary.simpleMessage("免責聲明"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "本軟體為開源免費軟體，僅供學習交流等非商業性質的個人測試使用，代理服務商的行為均與本軟體無關，同意聲明代表您已完全知曉並確認了這一點，如不同意，請選擇退出！",
    ),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage("發現新版本"),
    "discovery": MessageLookupByLibrary.simpleMessage("發現新版本"),
    "dnsConfigApplied": MessageLookupByLibrary.simpleMessage("DNS 設定已儲存並生效"),
    "dnsConfigChanged": MessageLookupByLibrary.simpleMessage(
      "編輯期間 DNS 設定已變更，請重新開啟編輯器後儲存。",
    ),
    "dnsConfigDiscard": MessageLookupByLibrary.simpleMessage("放棄尚未儲存的 DNS 修改？"),
    "dnsConfigEditor": MessageLookupByLibrary.simpleMessage("DNS 設定"),
    "dnsConfigInvalidField": m36,
    "dnsConfigRollbackFailed": MessageLookupByLibrary.simpleMessage(
      "無法還原原本的 DNS 設定，請檢查設定後重新連線。",
    ),
    "dnsConfigSaved": MessageLookupByLibrary.simpleMessage(
      "DNS 設定已儲存，啟用 DNS 覆寫並啟動服務後生效。",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("更新 DNS 相關設定"),
    "dnsHijack": MessageLookupByLibrary.simpleMessage("DNS 劫持"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage("將解析導入內部 DNS 模組"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS 模式"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("是否要通過"),
    "domain": MessageLookupByLibrary.simpleMessage("組織 / 域名"),
    "domainCancelled": MessageLookupByLibrary.simpleMessage("已取消"),
    "domainChainHealthy": MessageLookupByLibrary.simpleMessage("完整鏈路正常就緒。"),
    "domainChainInterrupted": MessageLookupByLibrary.simpleMessage(
      "鏈路中斷，未能完成所有跳的連線。",
    ),
    "domainChainNodeMissing": MessageLookupByLibrary.simpleMessage(
      "鏈式中繼或出口節點不存在。",
    ),
    "domainChainNotSelected": MessageLookupByLibrary.simpleMessage(
      "未選取鏈式代理，已還原先前設定。",
    ),
    "domainCheckEntry": MessageLookupByLibrary.simpleMessage("正在檢測入口節點連線…"),
    "domainCheckExit": MessageLookupByLibrary.simpleMessage("正在檢測落地出口連線…"),
    "domainCheckFailedHopsHint": MessageLookupByLibrary.simpleMessage(
      "請依各跳故障提示檢查相關節點設定。",
    ),
    "domainCheckRelay": MessageLookupByLibrary.simpleMessage("正在檢測中繼節點連線…"),
    "domainChooseRelay": MessageLookupByLibrary.simpleMessage("請選擇中繼節點。"),
    "domainColoAms": MessageLookupByLibrary.simpleMessage("荷蘭阿姆斯特丹"),
    "domainColoBkk": MessageLookupByLibrary.simpleMessage("泰國曼谷"),
    "domainColoCdg": MessageLookupByLibrary.simpleMessage("法國巴黎"),
    "domainColoDfw": MessageLookupByLibrary.simpleMessage("美國達拉斯"),
    "domainColoFra": MessageLookupByLibrary.simpleMessage("德國法蘭克福"),
    "domainColoHkg": MessageLookupByLibrary.simpleMessage("中國香港"),
    "domainColoHnd": MessageLookupByLibrary.simpleMessage("日本東京羽田"),
    "domainColoIad": MessageLookupByLibrary.simpleMessage("美國華盛頓"),
    "domainColoIcn": MessageLookupByLibrary.simpleMessage("韓國首爾仁川"),
    "domainColoJfk": MessageLookupByLibrary.simpleMessage("美國紐約"),
    "domainColoKix": MessageLookupByLibrary.simpleMessage("日本大阪"),
    "domainColoKul": MessageLookupByLibrary.simpleMessage("馬來西亞吉隆坡"),
    "domainColoLax": MessageLookupByLibrary.simpleMessage("美國洛杉磯"),
    "domainColoLhr": MessageLookupByLibrary.simpleMessage("英國倫敦"),
    "domainColoMel": MessageLookupByLibrary.simpleMessage("澳洲墨爾本"),
    "domainColoNrt": MessageLookupByLibrary.simpleMessage("日本東京成田"),
    "domainColoOrd": MessageLookupByLibrary.simpleMessage("美國芝加哥"),
    "domainColoSea": MessageLookupByLibrary.simpleMessage("美國西雅圖"),
    "domainColoSfo": MessageLookupByLibrary.simpleMessage("美國舊金山"),
    "domainColoSin": MessageLookupByLibrary.simpleMessage("新加坡"),
    "domainColoSjc": MessageLookupByLibrary.simpleMessage("美國聖荷西"),
    "domainColoSyd": MessageLookupByLibrary.simpleMessage("澳洲雪梨"),
    "domainColoTpe": MessageLookupByLibrary.simpleMessage("中國臺灣（臺北）"),
    "domainConfigRestoreIncomplete": m37,
    "domainConfigRestored": m38,
    "domainConfigSaveFailed": m39,
    "domainConnectionFailed": m40,
    "domainDecisionMonitor": MessageLookupByLibrary.simpleMessage("密切觀察"),
    "domainDecisionMonitorHint": MessageLookupByLibrary.simpleMessage(
      "鏈路出現延遲突增或零星故障，尚未定位到特定節點。",
    ),
    "domainDecisionNodeHint": m41,
    "domainDecisionOptimal": MessageLookupByLibrary.simpleMessage("運作正常"),
    "domainDecisionOptimalHint": MessageLookupByLibrary.simpleMessage(
      "鏈式代理運作正常。",
    ),
    "domainDecisionPause": MessageLookupByLibrary.simpleMessage("暫停鏈式代理"),
    "domainDecisionPauseHint": MessageLookupByLibrary.simpleMessage(
      "鏈路嚴重不穩定，可考慮暫停以恢復基本連線。",
    ),
    "domainDecisionReplaceEntry": MessageLookupByLibrary.simpleMessage(
      "更換入口節點",
    ),
    "domainDecisionReplaceExit": MessageLookupByLibrary.simpleMessage("更換落地節點"),
    "domainDecisionReplaceRelay": MessageLookupByLibrary.simpleMessage(
      "更換中繼節點",
    ),
    "domainDirectProbeCaveat": m42,
    "domainDuplicateNode": MessageLookupByLibrary.simpleMessage(
      "同一條鏈路不能重複使用同一個節點。",
    ),
    "domainDynamicExitUnsupported": MessageLookupByLibrary.simpleMessage(
      "動態節點集合暫時無法批次作為後置，請選擇具體節點。",
    ),
    "domainEntryCheckHint": MessageLookupByLibrary.simpleMessage(
      "請檢查第一跳節點伺服器狀態或本機網路連線。",
    ),
    "domainEntryGroupCoversAll": MessageLookupByLibrary.simpleMessage(
      "前置策略組涵蓋所有節點，請選擇獨立入口群組或使用鏈式代理入口。",
    ),
    "domainEntryHealthy": MessageLookupByLibrary.simpleMessage("入口連線順暢。"),
    "domainEntryIpHidden": MessageLookupByLibrary.simpleMessage(
      "第一跳作為前置代理，後續流量經由加密通道傳至中繼或落地節點，出口流量未在此處解密觀測。",
    ),
    "domainEntryRole": MessageLookupByLibrary.simpleMessage("入口節點"),
    "domainEntryUnavailable": m43,
    "domainExitCheckHint": MessageLookupByLibrary.simpleMessage(
      "請核實落地節點與帳號憑證，或選擇其他落地節點。",
    ),
    "domainExitFailed": MessageLookupByLibrary.simpleMessage(
      "出口節點連線異常，鏈路無法存取外網。",
    ),
    "domainExitGroupOverlaps": MessageLookupByLibrary.simpleMessage(
      "後置策略組與入口節點重疊，請選擇獨立後置群組或單一節點。",
    ),
    "domainExitHealthy": MessageLookupByLibrary.simpleMessage("落地出口連線順暢。"),
    "domainExitIpSeeFinal": MessageLookupByLibrary.simpleMessage(
      "最後一跳作為最終出口，請參考下方完整鏈路出口觀測結果。",
    ),
    "domainExitRole": MessageLookupByLibrary.simpleMessage("落地出口"),
    "domainExplicitHops": MessageLookupByLibrary.simpleMessage(
      "多跳鏈路需要為每一跳選擇明確的節點。",
    ),
    "domainFinalExit": MessageLookupByLibrary.simpleMessage("最終完整鏈路出口"),
    "domainFixUpstream": m44,
    "domainGoogleCheckFailed": m45,
    "domainGoogleConnected": MessageLookupByLibrary.simpleMessage(
      "Google 連線正常。",
    ),
    "domainGoogleRedirect": MessageLookupByLibrary.simpleMessage(
      "Google 傳回重新導向。",
    ),
    "domainGoogleRegionalRedirect": MessageLookupByLibrary.simpleMessage(
      "Google 傳回地區重新導向。",
    ),
    "domainGroupStaticFilter": m46,
    "domainHealthChecking": MessageLookupByLibrary.simpleMessage("正在測試各項服務連線。"),
    "domainHealthHealthy": MessageLookupByLibrary.simpleMessage("所有測試服務連線順暢。"),
    "domainHealthLimited": MessageLookupByLibrary.simpleMessage(
      "基本連線可用，部分目標服務逾時。",
    ),
    "domainHealthUnavailable": MessageLookupByLibrary.simpleMessage(
      "無法連線或身分驗證失敗。",
    ),
    "domainHealthUntested": MessageLookupByLibrary.simpleMessage("尚未進行可用性檢測。"),
    "domainHop1Entry": MessageLookupByLibrary.simpleMessage("第一跳（入口／中繼）"),
    "domainHop2Exit": MessageLookupByLibrary.simpleMessage("第二跳（出口／落地）"),
    "domainHop2Relay": MessageLookupByLibrary.simpleMessage("第二跳（中繼）"),
    "domainHop3Exit": MessageLookupByLibrary.simpleMessage("第三跳（出口／落地）"),
    "domainHopBlockedChain": m47,
    "domainHopRequired": m48,
    "domainHopReserved": m49,
    "domainHopUnavailable": m50,
    "domainHopsDuplicate": m51,
    "domainIndependentProbeRequired": MessageLookupByLibrary.simpleMessage(
      "暫不支援獨立擷取（需要獨立回送探針）",
    ),
    "domainInsightBoth": MessageLookupByLibrary.simpleMessage(
      "偵測到嚴重延遲突增與集中故障。",
    ),
    "domainInsightFailures": MessageLookupByLibrary.simpleMessage("偵測到集中故障。"),
    "domainInsightInsufficient": MessageLookupByLibrary.simpleMessage(
      "資料不足，無法分析相關性",
    ),
    "domainInsightLatency": MessageLookupByLibrary.simpleMessage("偵測到延遲突然惡化。"),
    "domainInsightNoCorrelation": MessageLookupByLibrary.simpleMessage(
      "未發現明顯的故障相關性。",
    ),
    "domainInsightNodeCorrelation": m52,
    "domainInternalTunnel": MessageLookupByLibrary.simpleMessage(
      "無法直接觀測（內部通道傳輸）",
    ),
    "domainIpBlockedByChain": MessageLookupByLibrary.simpleMessage(
      "鏈路中斷，無法檢測出口 IP。",
    ),
    "domainIpNoData": MessageLookupByLibrary.simpleMessage(
      "公用 IP 查詢服務未傳回有效資料。",
    ),
    "domainIpNotProbed": MessageLookupByLibrary.simpleMessage("未執行公用 IP 檢測。"),
    "domainIpObserved": MessageLookupByLibrary.simpleMessage(
      "已透過完整鏈式通道觀測到公用出口 IP。",
    ),
    "domainIpUnavailableReason": MessageLookupByLibrary.simpleMessage(
      "鏈路傳輸層暢通，但公用 IP 查詢來源未能回應有效資料。",
    ),
    "domainIpUnavailableTransportOk": m53,
    "domainLandingEntryMissing": m54,
    "domainLegacyChainIncomplete": MessageLookupByLibrary.simpleMessage(
      "舊版三跳設定不完整，已保留原設定，請檢查入口、中繼與出口。",
    ),
    "domainLegacyChainMigrationFailed": MessageLookupByLibrary.simpleMessage(
      "舊版鏈路轉換失敗，已保留原設定。",
    ),
    "domainName": MessageLookupByLibrary.simpleMessage("網域"),
    "domainNameCollision": m55,
    "domainNoEntryDirectFallback": MessageLookupByLibrary.simpleMessage(
      "入口節點清單為空，不能自動退回直連。",
    ),
    "domainNoExit": MessageLookupByLibrary.simpleMessage("未設定落地出口節點。"),
    "domainNoExitRelayWorks": MessageLookupByLibrary.simpleMessage(
      "未設定落地出口節點，鏈路至中繼為止可連線。",
    ),
    "domainNodeAuthFailed": m56,
    "domainNodeHandshakeFailed": m57,
    "domainNodeMissing": m58,
    "domainNodeTimeout": m59,
    "domainNotTested": MessageLookupByLibrary.simpleMessage("未測試"),
    "domainObserved": MessageLookupByLibrary.simpleMessage("已觀測"),
    "domainProbeCancelled": MessageLookupByLibrary.simpleMessage("檢測已取消。"),
    "domainProbeCompleted": MessageLookupByLibrary.simpleMessage("檢測完成"),
    "domainProbeException": m60,
    "domainProbeTopologyInvalid": m61,
    "domainProfileNoNodes": MessageLookupByLibrary.simpleMessage(
      "訂閱沒有可用節點，無法套用鏈路設定。",
    ),
    "domainProfileNodeMissing": m62,
    "domainProviderMissing": m63,
    "domainProxyCycle": m64,
    "domainRelayCheckHint": MessageLookupByLibrary.simpleMessage(
      "請檢查中繼節點及其設定，或選擇其他中繼節點。",
    ),
    "domainRelayHealthy": MessageLookupByLibrary.simpleMessage("中繼連線順暢。"),
    "domainRelayIpHidden": MessageLookupByLibrary.simpleMessage(
      "中繼跳的流量全程位於通道內，無法單獨觀測其出口 IP。",
    ),
    "domainRelayRole": MessageLookupByLibrary.simpleMessage("中繼節點"),
    "domainRequestNoResponse": MessageLookupByLibrary.simpleMessage(
      "請求逾時或沒有回應。",
    ),
    "domainResidentialAuthFailed": MessageLookupByLibrary.simpleMessage(
      "代理拒絕驗證，請核對帳號密碼及供應商存取權限。",
    ),
    "domainResidentialCertificateError": MessageLookupByLibrary.simpleMessage(
      "TLS 交握或憑證驗證失敗。",
    ),
    "domainResidentialHosted": MessageLookupByLibrary.simpleMessage(
      "代理可用，IP 資料來源將出口標記為機房或代理。",
    ),
    "domainResidentialInvalidInput": MessageLookupByLibrary.simpleMessage(
      "位址、連接埠或驗證格式無效；SOCKS5 帳號與密碼須各為 1–255 個 UTF-8 位元組。",
    ),
    "domainResidentialInvalidResponse": MessageLookupByLibrary.simpleMessage(
      "出口查詢服務傳回無效回應，請稍後重試。",
    ),
    "domainResidentialMismatch": MessageLookupByLibrary.simpleMessage(
      "代理可用，出口 IP 與預期不符。",
    ),
    "domainResidentialProtocolError": MessageLookupByLibrary.simpleMessage(
      "代理協定回應無效，請核對協定與連接埠。",
    ),
    "domainResidentialTargetFailed": MessageLookupByLibrary.simpleMessage(
      "代理無法連線至檢測目標。",
    ),
    "domainResidentialTimeout": MessageLookupByLibrary.simpleMessage(
      "檢測逾時，請檢查網路或稍後重試。",
    ),
    "domainResidentialUnreachable": MessageLookupByLibrary.simpleMessage(
      "連線失敗或被對端關閉，無法完成檢測。",
    ),
    "domainResidentialUnsupported": MessageLookupByLibrary.simpleMessage(
      "此檢測支援 SOCKS5 與 HTTP Basic；其他協定請使用核心節點測試。",
    ),
    "domainResidentialUsable": MessageLookupByLibrary.simpleMessage(
      "代理可用，已透過 HTTPS 取得出口 IP。",
    ),
    "domainRetryAttempt": m65,
    "domainRetryFailed": m66,
    "domainRetryWait": m67,
    "domainTargetAmazon": MessageLookupByLibrary.simpleMessage("跨境購物與付款"),
    "domainTargetCloudflare": MessageLookupByLibrary.simpleMessage(
      "基本網路與 CDN 連線",
    ),
    "domainTargetGoogle": MessageLookupByLibrary.simpleMessage(
      "Google 搜尋與基本服務",
    ),
    "domainTargetOpenai": MessageLookupByLibrary.simpleMessage(
      "ChatGPT 與大型語言模型服務",
    ),
    "domainTargetTiktok": MessageLookupByLibrary.simpleMessage("短影音與社群媒體"),
    "domainTargetYoutube": MessageLookupByLibrary.simpleMessage("4K 串流與影音傳輸"),
    "domainTargetsLimited": m68,
    "domainTargetsReachable": MessageLookupByLibrary.simpleMessage(
      "檢測目標可連線；服務帳號可用性與住宅屬性仍需分別確認。",
    ),
    "domainTargetsUnreachable": MessageLookupByLibrary.simpleMessage(
      "所有目標服務均無法連線。請檢查所選前置節點及落地代理；可在編輯視窗測試帳號與出口。",
    ),
    "domainThreeHop": MessageLookupByLibrary.simpleMessage("三跳模式"),
    "domainTooManyChains": MessageLookupByLibrary.simpleMessage(
      "後置策略組會產生過多鏈路，請縮小群組或選擇單一節點。",
    ),
    "domainTopologyValid": MessageLookupByLibrary.simpleMessage("鏈路拓撲有效。"),
    "domainTransportOkHint": MessageLookupByLibrary.simpleMessage(
      "代理傳輸暢通，外網流量可正常代理；若要查看公用 IP，請檢查查詢來源連線。",
    ),
    "domainTwoHop": MessageLookupByLibrary.simpleMessage("兩跳模式"),
    "domainUnavailable": MessageLookupByLibrary.simpleMessage("無法使用"),
    "domainUnconfigured": MessageLookupByLibrary.simpleMessage("未設定"),
    "domainUpstreamFailed": MessageLookupByLibrary.simpleMessage(
      "上游跳故障，無法建立端對端連線。",
    ),
    "domainUpstreamInterrupted": m69,
    "domainWaitUpstream": MessageLookupByLibrary.simpleMessage("等待前置跳檢測完成…"),
    "domainWarning": MessageLookupByLibrary.simpleMessage("警告"),
    "domainWarpApplyFailed": MessageLookupByLibrary.simpleMessage(
      "無法套用 WARP 設定，請重試。",
    ),
    "domainWarpCheckFailed": m70,
    "domainWarpDirectHint": MessageLookupByLibrary.simpleMessage(
      "目前網路直接連線至 WARP，無需前置代理。",
    ),
    "domainWarpEntryEmpty": MessageLookupByLibrary.simpleMessage(
      "WARP 前置節點清單為空。",
    ),
    "domainWarpEntryInvalid": m71,
    "domainWarpNameConflict": MessageLookupByLibrary.simpleMessage(
      "WARP 產生的名稱與現有設定衝突。",
    ),
    "domainWarpNeedConfig": MessageLookupByLibrary.simpleMessage(
      "請先產生 WARP 設定。",
    ),
    "domainWarpRegistrationHttp": m72,
    "domainWarpRegistrationInvalid": MessageLookupByLibrary.simpleMessage(
      "WARP 註冊回應不完整，已保留原設定。",
    ),
    "domainWarpRegistrationTimeout": MessageLookupByLibrary.simpleMessage(
      "WARP 註冊逾時，請檢查目前網路後重試。",
    ),
    "domainWarpServiceRequired": MessageLookupByLibrary.simpleMessage(
      "請先啟動服務再檢測 WARP。",
    ),
    "domainWarpStartFirst": MessageLookupByLibrary.simpleMessage(
      "請先啟動服務並啟用 WARP。",
    ),
    "domainWarpTunnelFailed": MessageLookupByLibrary.simpleMessage(
      "WARP 通道無法連線。",
    ),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("雙重彈奏"),
    "downLabel": MessageLookupByLibrary.simpleMessage("下行"),
    "download": MessageLookupByLibrary.simpleMessage("下載"),
    "downloadAndInstall": MessageLookupByLibrary.simpleMessage("下載並安裝"),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("休眠支援"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後同步系統 Doze 休眠模式",
    ),
    "duplicateNodeSkipped": MessageLookupByLibrary.simpleMessage(
      "已略過同名節點（落地代理名稱必須唯一）",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("編輯"),
    "editTunnel": MessageLookupByLibrary.simpleMessage("編輯轉發"),
    "emptyLandingTip": MessageLookupByLibrary.simpleMessage(
      "暫無落地住宅節點。支援主流住宅 IP 供應商（如 IPRoyal、LunaProxy、Oxylabs 等）常見格式一鍵貼上匯入。",
    ),
    "emptyTip": m73,
    "enableChainProxy": MessageLookupByLibrary.simpleMessage("啟用鏈式代理"),
    "enableChainProxyDesc": MessageLookupByLibrary.simpleMessage(
      "透過前置節點中轉連接落地代理，繞過網路限制並保持真實住宅出口",
    ),
    "enableCrashReport": MessageLookupByLibrary.simpleMessage("應用崩潰分析"),
    "enableCrashReportDesc": MessageLookupByLibrary.simpleMessage(
      "必要時上傳應用崩潰日誌",
    ),
    "enableOverride": MessageLookupByLibrary.simpleMessage("啟用覆寫"),
    "enableProfileChain": MessageLookupByLibrary.simpleMessage("啟用此訂閱的分組鏈式代理"),
    "enableProfileChainDesc": MessageLookupByLibrary.simpleMessage(
      "支援前置跳板中繼與最終落地出口設定",
    ),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("網速顯示"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "在選單欄顯示上傳和下載速率",
    ),
    "enableUdpForwarding": MessageLookupByLibrary.simpleMessage("啟用 UDP 轉發"),
    "enableUdpOverTcp": MessageLookupByLibrary.simpleMessage(
      "UDP over TCP（UoT）",
    ),
    "encryptBackup": MessageLookupByLibrary.simpleMessage("加密備份"),
    "encryptBackupDesc": MessageLookupByLibrary.simpleMessage(
      "使用 AES-256-GCM 加密備份內容。密碼不會保存，遺失後備份將無法還原",
    ),
    "endpointIndependentNat": MessageLookupByLibrary.simpleMessage("NAT 增強"),
    "endpointIndependentNatConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "啟用 Endpoint-Independent NAT 功能，性能可能會略有下降，此功能僅建議您在必要且熟悉的情況下開啟",
    ),
    "endpointIndependentNatDesc": MessageLookupByLibrary.simpleMessage(
      "優化 UDP/P2P 應用體驗",
    ),
    "entries": MessageLookupByLibrary.simpleMessage("個項目"),
    "exclude": MessageLookupByLibrary.simpleMessage("隱藏最近任務卡片"),
    "excludeChina": MessageLookupByLibrary.simpleMessage("排除國內"),
    "excludeChinaDesc": MessageLookupByLibrary.simpleMessage(
      "放行中國 QUIC 流量而非全部停用",
    ),
    "excludeDesc": MessageLookupByLibrary.simpleMessage(
      "僅隱藏最近任務卡片，不會停止 VPN 或隱藏服務通知。可從應用程式圖示重新開啟。",
    ),
    "existsTip": m74,
    "exit": MessageLookupByLibrary.simpleMessage("退出"),
    "expand": MessageLookupByLibrary.simpleMessage("標準"),
    "experimental": MessageLookupByLibrary.simpleMessage("實驗性功能"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage("實驗性配置請謹慎使用"),
    "expirationTime": MessageLookupByLibrary.simpleMessage("到期時間"),
    "expired": MessageLookupByLibrary.simpleMessage("已過期"),
    "export": MessageLookupByLibrary.simpleMessage("匯出"),
    "exportFile": MessageLookupByLibrary.simpleMessage("匯出檔案"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("匯出日誌"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("匯出成功"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("表現力"),
    "externalController": MessageLookupByLibrary.simpleMessage("外部控制"),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "透過線上連接埠控制內核",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部連結"),
    "externalResources": MessageLookupByLibrary.simpleMessage("外部資源"),
    "extraBackupInvalidProfile": MessageLookupByLibrary.simpleMessage(
      "訂閱設定未通過預檢。",
    ),
    "extraBackupInvalidSettingsSchema": MessageLookupByLibrary.simpleMessage(
      "已儲存的設定與支援的格式不符。",
    ),
    "extraBackupMissingAggregateSource": MessageLookupByLibrary.simpleMessage(
      "彙整設定引用的訂閱遺失。",
    ),
    "extraBackupMissingBackground": MessageLookupByLibrary.simpleMessage(
      "缺少自訂頁面背景圖片。",
    ),
    "extraBackupMissingChainProfile": MessageLookupByLibrary.simpleMessage(
      "鏈路設定引用的訂閱遺失。",
    ),
    "extraBackupMissingCurrentAggregate": MessageLookupByLibrary.simpleMessage(
      "選取的彙整設定不存在。",
    ),
    "extraBackupMissingCurrentProfile": MessageLookupByLibrary.simpleMessage(
      "此備份中沒有選取的訂閱。",
    ),
    "extraBackupMissingCurrentScript": MessageLookupByLibrary.simpleMessage(
      "選取的指令碼不存在。",
    ),
    "extraBackupMissingDecryptionKey": MessageLookupByLibrary.simpleMessage(
      "加密訂閱缺少已儲存的解密金鑰。",
    ),
    "extraBackupMissingLocalProvider": MessageLookupByLibrary.simpleMessage(
      "本機檔案 Provider 未包含在備份所需路徑中。",
    ),
    "extraBackupMissingOverrideProfile": MessageLookupByLibrary.simpleMessage(
      "本機節點覆寫引用的訂閱遺失。",
    ),
    "extraBackupMissingProfile": MessageLookupByLibrary.simpleMessage(
      "缺少訂閱內容。",
    ),
    "extraBackupMissingScript": MessageLookupByLibrary.simpleMessage(
      "缺少指令碼內容，無法完整還原。",
    ),
    "extraBrandAqua": MessageLookupByLibrary.simpleMessage("水色"),
    "extraBrandBlueNight": MessageLookupByLibrary.simpleMessage("藍夜"),
    "extraBrandClassic": MessageLookupByLibrary.simpleMessage("經典"),
    "extraBrandMinimalF": MessageLookupByLibrary.simpleMessage("極簡 F"),
    "extraBrandOfficial": MessageLookupByLibrary.simpleMessage("官方預設"),
    "extraBrandOrbitF": MessageLookupByLibrary.simpleMessage("軌道 F"),
    "extraBrandOutlineF": MessageLookupByLibrary.simpleMessage("線框 F"),
    "extraBrandPremium": MessageLookupByLibrary.simpleMessage("進階版"),
    "extraBrandSky": MessageLookupByLibrary.simpleMessage("天空"),
    "extraBrandSpeed": MessageLookupByLibrary.simpleMessage("極速"),
    "extraBrandSunset": MessageLookupByLibrary.simpleMessage("日落"),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("環影隱漸"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("四方爍動"),
    "failover": MessageLookupByLibrary.simpleMessage("故障轉移"),
    "failoverEnableFirst": MessageLookupByLibrary.simpleMessage("請先啟用鏈式代理"),
    "failoverFailed": m75,
    "failoverInProgress": MessageLookupByLibrary.simpleMessage("故障轉移執行中..."),
    "failoverManualHint": MessageLookupByLibrary.simpleMessage(
      "偵測到鏈路異常時可手動切換至備用候選節點",
    ),
    "failoverNoCandidates": MessageLookupByLibrary.simpleMessage(
      "尚未設定可用的備用候選節點",
    ),
    "failoverNoCandidatesAdvice": MessageLookupByLibrary.simpleMessage(
      "請在上方為至少一個角色新增備用候選節點，然後重試",
    ),
    "failoverSuccess": m76,
    "failoverTrigger": MessageLookupByLibrary.simpleMessage("立即故障轉移"),
    "failoverTriggerReason": MessageLookupByLibrary.simpleMessage(
      "使用者手動觸發故障轉移",
    ),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage("FakeIP 過濾模式"),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "指定 FakeIP 過濾模式",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("FakeIP 過濾列表"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("FakeIP 範圍"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("FakeIPv6 範圍"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("FakeIP 有效時間"),
    "fallback": MessageLookupByLibrary.simpleMessage("Fallback"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage("Fallback併發"),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "使用預設 DNS 和 Fallback 同步查詢",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage("一般情況下使用境外 DNS"),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("Fallback 過濾"),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("FCM 優化"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "增強 FCM 直連時的網路穩定性",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "FCM連接和支援取決於裝置本身，顯示結果僅供參考。因系統權限原因，您需要關閉網路中的“允許繞過 VPN”選項，以獲得更加準確的結果",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("高保真"),
    "fieldAbuse": MessageLookupByLibrary.simpleMessage("濫用記錄"),
    "fieldAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "fieldBlocklists": MessageLookupByLibrary.simpleMessage("黑名單"),
    "fieldMarkers": MessageLookupByLibrary.simpleMessage("風險標記"),
    "fieldNativeType": MessageLookupByLibrary.simpleMessage("原生 IP"),
    "fieldScenarios": MessageLookupByLibrary.simpleMessage("分場景評分"),
    "fieldScore": MessageLookupByLibrary.simpleMessage("純淨度評分"),
    "fieldUnknownNotes": MessageLookupByLibrary.simpleMessage("無法檢測的項"),
    "fieldUsageType": MessageLookupByLibrary.simpleMessage("用途類型"),
    "file": MessageLookupByLibrary.simpleMessage("檔案"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("直接上傳設定檔"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage("檔案有修改，是否儲存修改"),
    "filterAll": MessageLookupByLibrary.simpleMessage("全部"),
    "filterError": MessageLookupByLibrary.simpleMessage("異常/未測"),
    "filterHealthy": MessageLookupByLibrary.simpleMessage("僅看可用"),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage("過濾系統應用程式"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("尋找處理程序"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後可以匹配尋找處理程序",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("已標記"),
    "followMainSelector": MessageLookupByLibrary.simpleMessage(
      "跟隨目前節點選擇組 (推薦)",
    ),
    "fontFamily": MessageLookupByLibrary.simpleMessage("字體"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("強制 DNS 映射"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "強制將 DNS 查詢結果映射到連線",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("強制嗅探網域"),
    "forceGCDesc": MessageLookupByLibrary.simpleMessage(
      "是否進行強制內核垃圾回收？實驗性功能，請謹慎使用",
    ),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage("強制垃圾回收"),
    "formatError": MessageLookupByLibrary.simpleMessage("請檢查格式是否正確"),
    "fourColumns": MessageLookupByLibrary.simpleMessage("四列"),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("果繽紛"),
    "general": MessageLookupByLibrary.simpleMessage("一般"),
    "generalCardCoreDesc": MessageLookupByLibrary.simpleMessage(
      "即使關閉外部控制器，核心也會繼續在本機回環位址提供介面。",
    ),
    "generalCardCoreTitle": MessageLookupByLibrary.simpleMessage("一律開啟本機控制器"),
    "generalDesc": MessageLookupByLibrary.simpleMessage("修改全域一般設定"),
    "generalKeepService": MessageLookupByLibrary.simpleMessage("重啟核心時保持服務在線"),
    "generalKeepServiceDesc": MessageLookupByLibrary.simpleMessage(
      "關閉時服務狀態跟隨核心（通知列會短暫顯示中斷）",
    ),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage(
      "從 Age 私鑰生成",
    ),
    "generateSecret": MessageLookupByLibrary.simpleMessage("產生"),
    "geoData": MessageLookupByLibrary.simpleMessage("地理資料"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("GEO 節能"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage("使用 GEO 低記憶體載入器"),
    "geodataUse": MessageLookupByLibrary.simpleMessage("GEO載入"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("GeoIP 代碼"),
    "getOriginRules": MessageLookupByLibrary.simpleMessage("獲取原始規則"),
    "global": MessageLookupByLibrary.simpleMessage("全域"),
    "go": MessageLookupByLibrary.simpleMessage("前往"),
    "goDownload": MessageLookupByLibrary.simpleMessage("前往下載"),
    "groupName": MessageLookupByLibrary.simpleMessage("分組名稱"),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("字體修復"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage("使用內建字體解決顯示異常問題"),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("是否快取修改"),
    "healthCheck": MessageLookupByLibrary.simpleMessage("可用性檢測"),
    "healthCheckAll": MessageLookupByLibrary.simpleMessage("全項檢測"),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage("超時時間"),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "節點健康檢查超時時間",
    ),
    "healthError": MessageLookupByLibrary.simpleMessage("異常不可用"),
    "healthHealthy": MessageLookupByLibrary.simpleMessage("正常可用"),
    "healthReport": MessageLookupByLibrary.simpleMessage("住宅 IP 連通性報告"),
    "healthUntested": MessageLookupByLibrary.simpleMessage("未檢測"),
    "healthWarning": MessageLookupByLibrary.simpleMessage("部分受限"),
    "heapObjects": MessageLookupByLibrary.simpleMessage("堆積物件"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage("隱藏逾時節點"),
    "hideTimeoutProxiesDesc": MessageLookupByLibrary.simpleMessage(
      "不顯示上次延遲測試逾時的節點",
    ),
    "highPriority": MessageLookupByLibrary.simpleMessage("高優先級"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "提升主程式和核心處理程序的優先級",
    ),
    "highRefreshRate": MessageLookupByLibrary.simpleMessage("高重新整理率"),
    "highRefreshRateDesc": MessageLookupByLibrary.simpleMessage(
      "啟用裝置最高重新整理率支援",
    ),
    "hop": MessageLookupByLibrary.simpleMessage("跳板"),
    "host": MessageLookupByLibrary.simpleMessage("主機"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("追加目前設定 Hosts"),
    "hotkeyBindingFailed": MessageLookupByLibrary.simpleMessage(
      "快捷鍵註冊失敗，請檢查按鍵衝突或桌面環境限制。",
    ),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("快捷鍵衝突"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage("快捷鍵管理"),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage("使用鍵盤控制應用程式"),
    "hours": m77,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage("HTTP 連接埠嗅探"),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("ICMP 轉發"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將支援 ICMP Ping",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("圖片"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage("圖片設定"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("圖示樣式"),
    "import": MessageLookupByLibrary.simpleMessage("匯入"),
    "importFailed": MessageLookupByLibrary.simpleMessage("匯入失敗"),
    "importFile": MessageLookupByLibrary.simpleMessage("透過檔案匯入"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("透過程式碼匯入"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("從 URL 匯入"),
    "importShareLinks": MessageLookupByLibrary.simpleMessage("匯入分享連結"),
    "importSuccessCount": m78,
    "importUrl": MessageLookupByLibrary.simpleMessage("透過 URL 匯入"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("長期有效"),
    "inheritDefaultDialer": MessageLookupByLibrary.simpleMessage("繼承全域預設跳板"),
    "init": MessageLookupByLibrary.simpleMessage("初始化"),
    "injectionAuto": MessageLookupByLibrary.simpleMessage("自動選擇"),
    "injectionCustom": MessageLookupByLibrary.simpleMessage("自訂"),
    "injectionGroups": MessageLookupByLibrary.simpleMessage("目標策略群組"),
    "injectionGroupsHint": MessageLookupByLibrary.simpleMessage(
      "僅對目前設定生效。清空選擇並確認，即可停止向策略群組注入。",
    ),
    "injectionNone": MessageLookupByLibrary.simpleMessage("不注入"),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage("請輸入正確的快捷鍵"),
    "inputProxyTextHint": MessageLookupByLibrary.simpleMessage(
      "貼上住宅 IP 資訊，例如：\n198.51.100.1:8000:username:password\n或 socks5://user:pass@198.51.100.1:8000\n支援多行批次貼上",
    ),
    "installPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "請在系統設定中允許 Fluxora 安裝應用程式，然後重試",
    ),
    "installTime": MessageLookupByLibrary.simpleMessage("安裝時間"),
    "installerHelperStateUnknown": MessageLookupByLibrary.simpleMessage(
      "安裝程式無法讀取現有 Fluxora 輔助服務的設定，已停止安裝。尚未複製檔案。",
    ),
    "installerLegacyHelperDetected": m79,
    "installerManagedHelperDetected": MessageLookupByLibrary.simpleMessage(
      "此安裝程式無法升級現有的受保護 Fluxora 輔助服務。安裝已停止，尚未複製檔案。\n\n現有服務程式路徑：",
    ),
    "installerRemoveUserDataPrompt": MessageLookupByLibrary.simpleMessage(
      "是否要刪除所有使用者資料？\n\n這將刪除：\n• 設定檔\n• 代理設定與訂閱\n• 設定與偏好\n• 登錄項目\n\n此操作無法復原。",
    ),
    "installerShuttingDownRunningApp": m80,
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("智慧選擇"),
    "internet": MessageLookupByLibrary.simpleMessage("網際網路"),
    "interval": MessageLookupByLibrary.simpleMessage("間隔"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage("內網與閘道"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("內網 IP"),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage("無效的 IP 或 CIDR 格式"),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP 位址"),
    "ipCheckCoreNotReady": MessageLookupByLibrary.simpleMessage(
      "無法連線至 IP 檢測介面",
    ),
    "ipCheckTimeout": MessageLookupByLibrary.simpleMessage("IP 檢測逾時，請重試"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage("顯示切換"),
    "ipInfoFieldsTitle": MessageLookupByLibrary.simpleMessage("顯示欄位"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage("隱藏 IP 顯示"),
    "ipRiskAbuse": MessageLookupByLibrary.simpleMessage("濫用記錄"),
    "ipRiskBlocklists": MessageLookupByLibrary.simpleMessage("黑名單"),
    "ipRiskBogon": MessageLookupByLibrary.simpleMessage("保留位址"),
    "ipRiskEnable": MessageLookupByLibrary.simpleMessage("啟用查詢"),
    "ipRiskFactors": MessageLookupByLibrary.simpleMessage("扣分依據"),
    "ipRiskFailed": MessageLookupByLibrary.simpleMessage("查詢失敗"),
    "ipRiskFieldsTitle": MessageLookupByLibrary.simpleMessage("自訂顯示欄位"),
    "ipRiskHosting": MessageLookupByLibrary.simpleMessage("機房"),
    "ipRiskIntel": MessageLookupByLibrary.simpleMessage("IP 風險情報"),
    "ipRiskLimits": MessageLookupByLibrary.simpleMessage("本資料無法判斷"),
    "ipRiskMobile": MessageLookupByLibrary.simpleMessage("行動網路"),
    "ipRiskNativeType": MessageLookupByLibrary.simpleMessage("原生 IP"),
    "ipRiskNoPublicReport": MessageLookupByLibrary.simpleMessage(
      "IPure 暫未提供此位址的匿名報告。",
    ),
    "ipRiskNotFlagged": MessageLookupByLibrary.simpleMessage("未發現"),
    "ipRiskOpenReport": MessageLookupByLibrary.simpleMessage("檢視完整報告"),
    "ipRiskPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "查詢時會將 IP 位址傳送給 IPure／IPQuery。",
    ),
    "ipRiskProxy": MessageLookupByLibrary.simpleMessage("代理"),
    "ipRiskPublicReportNote": MessageLookupByLibrary.simpleMessage(
      "已取得公開風險標記，暫未提供純淨度和情境評分。",
    ),
    "ipRiskRateLimited": MessageLookupByLibrary.simpleMessage("查詢次數受限，請稍後重試。"),
    "ipRiskRelay": MessageLookupByLibrary.simpleMessage("中繼"),
    "ipRiskScenarios": MessageLookupByLibrary.simpleMessage("分場景評分"),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("源方純淨度"),
    "ipRiskSearchEngineBot": MessageLookupByLibrary.simpleMessage("搜尋引擎爬蟲"),
    "ipRiskStale": MessageLookupByLibrary.simpleMessage("資料已過期，非即時"),
    "ipRiskTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipRiskUnknownNotes": MessageLookupByLibrary.simpleMessage("無法檢測的項"),
    "ipRiskVerdict": MessageLookupByLibrary.simpleMessage("源方評估"),
    "ipRiskVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP / 遮罩"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("開啟後將可以接收 IPv6 流量"),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage("允許 IPv6 入站"),
    "isp": MessageLookupByLibrary.simpleMessage("電信業者"),
    "itemsCount": m81,
    "jcLabel": MessageLookupByLibrary.simpleMessage("Jc (垃圾封包數)"),
    "juicityPassword": MessageLookupByLibrary.simpleMessage(
      "Juicity 密碼 (上方填寫 UUID)",
    ),
    "just": MessageLookupByLibrary.simpleMessage("剛剛"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage("TCP 保持活動間隔"),
    "key": MessageLookupByLibrary.simpleMessage("鍵"),
    "lanShareAddress": MessageLookupByLibrary.simpleMessage("區域網路共享位址"),
    "landingProxies": MessageLookupByLibrary.simpleMessage("落地住宅節點"),
    "landingProxyOptionCustom": MessageLookupByLibrary.simpleMessage(
      "✏️ 手動輸入落地節點名稱...",
    ),
    "landingProxyOptionNone": MessageLookupByLibrary.simpleMessage(
      "無 (以訂閱節點為最終出口)",
    ),
    "landingProxySectionDesc": MessageLookupByLibrary.simpleMessage(
      "訂閱節點作為前置跳板，最終以此節點為出口。可用於隱藏機場 IP、套 WARP 防送中、解鎖 AI 與串流媒體。",
    ),
    "landingProxySectionTitle": MessageLookupByLibrary.simpleMessage("2. 落地代理"),
    "language": MessageLookupByLibrary.simpleMessage("語言"),
    "lastEdit": MessageLookupByLibrary.simpleMessage("上次編輯"),
    "layout": MessageLookupByLibrary.simpleMessage("版面配置"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("左鍵點擊"),
    "legacyBackup": MessageLookupByLibrary.simpleMessage("舊版備份"),
    "light": MessageLookupByLibrary.simpleMessage("淺色"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("僅自製"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("自動換行"),
    "list": MessageLookupByLibrary.simpleMessage("清單"),
    "listen": MessageLookupByLibrary.simpleMessage("監聽"),
    "local": MessageLookupByLibrary.simpleMessage("本機"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage("備份資料到本機"),
    "localFile": MessageLookupByLibrary.simpleMessage("本地檔案"),
    "localIpLabel": MessageLookupByLibrary.simpleMessage("本地位址 IP"),
    "localProxyOnly": MessageLookupByLibrary.simpleMessage("僅本機代理"),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage("透過檔案還原資料"),
    "locate": MessageLookupByLibrary.simpleMessage("定位"),
    "log": MessageLookupByLibrary.simpleMessage("日誌"),
    "logLevel": MessageLookupByLibrary.simpleMessage("日誌等級"),
    "logcat": MessageLookupByLibrary.simpleMessage("日誌捕獲"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("開啟後將會顯示日誌入口"),
    "logs": MessageLookupByLibrary.simpleMessage("日誌"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("查看日誌擷取記錄"),
    "logsTest": MessageLookupByLibrary.simpleMessage("日誌測試"),
    "loopback": MessageLookupByLibrary.simpleMessage("迴環解鎖工具"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage("用於 UWP 迴環解鎖"),
    "loopbackProtection": MessageLookupByLibrary.simpleMessage("迴環保護"),
    "loopbackProtectionDesc": MessageLookupByLibrary.simpleMessage(
      "阻斷網路錯誤引起的迴環流量",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("寬鬆"),
    "manualAddNode": MessageLookupByLibrary.simpleMessage("手動新增節點"),
    "manualEntry": MessageLookupByLibrary.simpleMessage("手動錄入"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("重新取得 IP"),
    "maximize": MessageLookupByLibrary.simpleMessage("最大化"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("連通性測試"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "預設顯示彩色 ICON 圖示",
    ),
    "mediaUnlockDetails": MessageLookupByLibrary.simpleMessage("連通性測試詳情"),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage("顯示設定"),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "返回更多 IP 詳細資訊",
    ),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage("雜項設定"),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "可選 4 個在小組件常駐展示的項目",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "節點變化時自動重新整理檢測",
    ),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "最多只能選擇 4 個項目",
    ),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("已解鎖"),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage("記憶體與執行時"),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("記憶體資訊"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "目前記憶體資訊數值顯示為核心運作時的動態堆疊記憶體佔用，非完整 App 記憶體統計，僅供參考。",
    ),
    "meshAddress": MessageLookupByLibrary.simpleMessage("本機 IPv4/CIDR（選填）"),
    "meshAdvertiseTags": MessageLookupByLibrary.simpleMessage("公告標籤（選填）"),
    "meshAdvertiseTagsHint": MessageLookupByLibrary.simpleMessage(
      "使用 tag:名稱；每行一個或以逗號分隔。",
    ),
    "meshApproval": MessageLookupByLibrary.simpleMessage("等待管理員核准"),
    "meshAuthKey": MessageLookupByLibrary.simpleMessage("Auth Key（選填）"),
    "meshBackupBlocked": MessageLookupByLibrary.simpleMessage(
      "設定或訂閱可能包含金鑰。請先啟用備份加密再匯出。",
    ),
    "meshBindingInvalid": MessageLookupByLibrary.simpleMessage(
      "目前設定中的綁定無法使用，請編輯訂閱或策略群組選擇。",
    ),
    "meshCleanupPending": MessageLookupByLibrary.simpleMessage(
      "身分清理待完成，將於核心下次成功套用設定後繼續。",
    ),
    "meshClearKey": MessageLookupByLibrary.simpleMessage("移除已儲存的金鑰"),
    "meshConfirmDelete": MessageLookupByLibrary.simpleMessage("刪除此本機節點及其綁定？"),
    "meshConfirmReset": MessageLookupByLibrary.simpleMessage(
      "更換裝置身分並清除其憑證？之後可能需要重新授權。",
    ),
    "meshConnected": MessageLookupByLibrary.simpleMessage("已加入 Tailnet"),
    "meshConnecting": MessageLookupByLibrary.simpleMessage("連線中"),
    "meshControlUrl": MessageLookupByLibrary.simpleMessage("控制伺服器（HTTPS）"),
    "meshCreate": MessageLookupByLibrary.simpleMessage("新增組網節點"),
    "meshCredentialError": MessageLookupByLibrary.simpleMessage(
      "請檢查金鑰並解鎖系統安全儲存空間後重試。",
    ),
    "meshDenied": MessageLookupByLibrary.simpleMessage("控制器已拒絕授權"),
    "meshDevices": MessageLookupByLibrary.simpleMessage("裝置"),
    "meshDisconnected": MessageLookupByLibrary.simpleMessage("未連線"),
    "meshDnsNote": MessageLookupByLibrary.simpleMessage(
      "使用 Tailnet IP 存取。保留系統私人 DNS，不接管 MagicDNS。",
    ),
    "meshDuplicate": MessageLookupByLibrary.simpleMessage("複製節點"),
    "meshEasyInvalid": MessageLookupByLibrary.simpleMessage(
      "請檢查網路名稱、金鑰、IPv4 和固定 TCP 對端。",
    ),
    "meshEasyNote": MessageLookupByLibrary.simpleMessage(
      "僅支援一個固定 IPv4 的加密 TCP 對端，不開放監聽或 UDP 對端。",
    ),
    "meshEmpty": MessageLookupByLibrary.simpleMessage("為本機節點選擇組網協定。"),
    "meshEnabled": MessageLookupByLibrary.simpleMessage("啟用此節點"),
    "meshExit": MessageLookupByLibrary.simpleMessage("固定出口節點"),
    "meshExitUnavailable": MessageLookupByLibrary.simpleMessage(
      "固定出口節點無法使用，請手動選擇可用出口或僅存取 Tailnet。",
    ),
    "meshFailed": MessageLookupByLibrary.simpleMessage("連線失敗"),
    "meshFront": MessageLookupByLibrary.simpleMessage("前置代理"),
    "meshGroups": MessageLookupByLibrary.simpleMessage("綁定策略群組"),
    "meshHostname": MessageLookupByLibrary.simpleMessage("裝置名稱"),
    "meshInvalid": MessageLookupByLibrary.simpleMessage(
      "請檢查名稱、HTTPS 伺服器、子網範圍及綁定。",
    ),
    "meshJoin": MessageLookupByLibrary.simpleMessage("加入網路"),
    "meshJoined": MessageLookupByLibrary.simpleMessage("已加入網路"),
    "meshKeepKey": MessageLookupByLibrary.simpleMessage("留空以保留已儲存的金鑰。"),
    "meshLeave": MessageLookupByLibrary.simpleMessage("退出網路"),
    "meshLogin": MessageLookupByLibrary.simpleMessage("登入"),
    "meshLogout": MessageLookupByLibrary.simpleMessage("登出"),
    "meshNeedsLogin": MessageLookupByLibrary.simpleMessage("需要登入"),
    "meshNetworkId": MessageLookupByLibrary.simpleMessage("網路 ID（16 位十六進位）"),
    "meshNetworkName": MessageLookupByLibrary.simpleMessage("網路名稱"),
    "meshNetworkRoutes": MessageLookupByLibrary.simpleMessage("網路路由"),
    "meshNetworkSecret": MessageLookupByLibrary.simpleMessage("網路金鑰"),
    "meshNoCore": MessageLookupByLibrary.simpleMessage("啟動服務後可檢查協定支援情況。"),
    "meshNoDevices": MessageLookupByLibrary.simpleMessage("暫無裝置"),
    "meshNoExit": MessageLookupByLibrary.simpleMessage("僅存取 Tailnet"),
    "meshNoFront": MessageLookupByLibrary.simpleMessage("不使用前置代理"),
    "meshNodeId": MessageLookupByLibrary.simpleMessage("節點 ID"),
    "meshOffline": MessageLookupByLibrary.simpleMessage("離線"),
    "meshOnline": MessageLookupByLibrary.simpleMessage("上線"),
    "meshOpenLogin": MessageLookupByLibrary.simpleMessage("開啟登入頁面"),
    "meshOperationFailed": MessageLookupByLibrary.simpleMessage(
      "操作失敗，請檢查綁定、前置代理與驗證資訊後重試。",
    ),
    "meshPeer": MessageLookupByLibrary.simpleMessage("固定 TCP 對端"),
    "meshPeers": MessageLookupByLibrary.simpleMessage("對端"),
    "meshProfileCount": m82,
    "meshReset": MessageLookupByLibrary.simpleMessage("重設身分"),
    "meshRoutes": MessageLookupByLibrary.simpleMessage("允許的子網 CIDR（每行一個）"),
    "meshRoutesNote": MessageLookupByLibrary.simpleMessage(
      "選填。不新增系統路由，僅允許列出的子網目的地使用此節點。",
    ),
    "meshScope": MessageLookupByLibrary.simpleMessage(
      "加入組網不代表所有裝置均可存取，連線仍遵循目前代理模式與規則。",
    ),
    "meshSingleActive": MessageLookupByLibrary.simpleMessage(
      "啟用此節點會停用目前的組網節點，是否繼續？",
    ),
    "meshStartService": MessageLookupByLibrary.simpleMessage(
      "啟動 Fluxora 服務後即可連線。",
    ),
    "meshTailnetNote": MessageLookupByLibrary.simpleMessage(
      "登入或使用 Auth Key，可指定固定出口。",
    ),
    "meshTimeout": MessageLookupByLibrary.simpleMessage("操作逾時，可以手動重試。"),
    "meshTitle": MessageLookupByLibrary.simpleMessage("組網"),
    "meshUnsupported": MessageLookupByLibrary.simpleMessage("目前的核心不支援此協定。"),
    "meshWaitingPeer": MessageLookupByLibrary.simpleMessage("等待對端連線"),
    "meshZeroInvalid": MessageLookupByLibrary.simpleMessage(
      "請輸入有效的 16 位十六進位網路 ID。",
    ),
    "meshZeroNote": MessageLookupByLibrary.simpleMessage(
      "透過網路 ID 加入，可能需要控制器核准。不會建立系統網卡。",
    ),
    "messageTest": MessageLookupByLibrary.simpleMessage("訊息測試"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("這是一條訊息。"),
    "min": MessageLookupByLibrary.simpleMessage("最小"),
    "minimize": MessageLookupByLibrary.simpleMessage("最小化"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("退出最小化"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage("修改系統預設退出事件"),
    "minutes": m83,
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合連接埠"),
    "mode": MessageLookupByLibrary.simpleMessage("模式"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("單色"),
    "months": m84,
    "more": MessageLookupByLibrary.simpleMessage("查看"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage("更多 IP 資訊"),
    "name": MessageLookupByLibrary.simpleMessage("名稱"),
    "nameSort": MessageLookupByLibrary.simpleMessage("按名稱排序"),
    "nameserver": MessageLookupByLibrary.simpleMessage("網域名稱伺服器"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage("用於解析網域"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("網域名稱伺服器策略"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "指定對應網域名稱伺服器策略",
    ),
    "nativeAbout": MessageLookupByLibrary.simpleMessage("關於 Fluxora"),
    "nativeBringAllFront": MessageLookupByLibrary.simpleMessage("將所有視窗移至最前面"),
    "nativeCapitalize": MessageLookupByLibrary.simpleMessage("字首大寫"),
    "nativeCheckDocument": MessageLookupByLibrary.simpleMessage("立即檢查文件"),
    "nativeCheckGrammar": MessageLookupByLibrary.simpleMessage("檢查拼字時檢查文法"),
    "nativeCheckTyping": MessageLookupByLibrary.simpleMessage("輸入時檢查拼字"),
    "nativeCloseWindow": MessageLookupByLibrary.simpleMessage("關閉視窗"),
    "nativeCorrectSpelling": MessageLookupByLibrary.simpleMessage("自動修正拼字"),
    "nativeDataDetectors": MessageLookupByLibrary.simpleMessage("資料偵測器"),
    "nativeFind": MessageLookupByLibrary.simpleMessage("尋找"),
    "nativeFindNext": MessageLookupByLibrary.simpleMessage("尋找下一個"),
    "nativeFindPrevious": MessageLookupByLibrary.simpleMessage("尋找上一個"),
    "nativeFindReplace": MessageLookupByLibrary.simpleMessage("尋找與取代…"),
    "nativeFindSelection": MessageLookupByLibrary.simpleMessage("使用所選範圍尋找"),
    "nativeFullScreen": MessageLookupByLibrary.simpleMessage("進入全螢幕"),
    "nativeHelp": MessageLookupByLibrary.simpleMessage("輔助說明"),
    "nativeHide": MessageLookupByLibrary.simpleMessage("隱藏 Fluxora"),
    "nativeHideOthers": MessageLookupByLibrary.simpleMessage("隱藏其他"),
    "nativeJumpSelection": MessageLookupByLibrary.simpleMessage("跳至所選範圍"),
    "nativeLowerCase": MessageLookupByLibrary.simpleMessage("轉換為小寫"),
    "nativePasteMatch": MessageLookupByLibrary.simpleMessage("貼上並符合樣式"),
    "nativeQuit": MessageLookupByLibrary.simpleMessage("結束 Fluxora"),
    "nativeServices": MessageLookupByLibrary.simpleMessage("服務"),
    "nativeShowAll": MessageLookupByLibrary.simpleMessage("全部顯示"),
    "nativeShowSpelling": MessageLookupByLibrary.simpleMessage("顯示拼字與文法"),
    "nativeShowSubstitutions": MessageLookupByLibrary.simpleMessage("顯示替代"),
    "nativeSmartCopy": MessageLookupByLibrary.simpleMessage("智慧型拷貝／貼上"),
    "nativeSmartDashes": MessageLookupByLibrary.simpleMessage("智慧型破折號"),
    "nativeSmartLinks": MessageLookupByLibrary.simpleMessage("智慧型連結"),
    "nativeSmartQuotes": MessageLookupByLibrary.simpleMessage("智慧型引號"),
    "nativeSpeech": MessageLookupByLibrary.simpleMessage("語音"),
    "nativeSpelling": MessageLookupByLibrary.simpleMessage("拼字"),
    "nativeSpellingGrammar": MessageLookupByLibrary.simpleMessage("拼字與文法"),
    "nativeStartSpeaking": MessageLookupByLibrary.simpleMessage("開始朗讀"),
    "nativeStopSpeaking": MessageLookupByLibrary.simpleMessage("停止朗讀"),
    "nativeSubstitutions": MessageLookupByLibrary.simpleMessage("替代"),
    "nativeTextReplacement": MessageLookupByLibrary.simpleMessage("文字替代"),
    "nativeTransformations": MessageLookupByLibrary.simpleMessage("轉換"),
    "nativeUpperCase": MessageLookupByLibrary.simpleMessage("轉換為大寫"),
    "nativeView": MessageLookupByLibrary.simpleMessage("顯示方式"),
    "nativeWindow": MessageLookupByLibrary.simpleMessage("視窗"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage("觸覺回饋"),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "底部導覽列切換震動回饋",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("連線"),
    "navTools": MessageLookupByLibrary.simpleMessage("更多"),
    "network": MessageLookupByLibrary.simpleMessage("網路"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("修改網路相關設定"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("網路檢測"),
    "networkDetectionUrl": MessageLookupByLibrary.simpleMessage("網路檢測連結"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "網路異常，請稍後再試",
    ),
    "networkEvidenceCaptureNewRequest": MessageLookupByLibrary.simpleMessage(
      "可在應用程式中重新發起請求，再查看新連線。",
    ),
    "networkEvidenceChainFailed": MessageLookupByLibrary.simpleMessage(
      "鏈路探測回報失敗。",
    ),
    "networkEvidenceCode": MessageLookupByLibrary.simpleMessage("證據代碼"),
    "networkEvidenceDirect": MessageLookupByLibrary.simpleMessage(
      "觀測到的路徑使用 DIRECT。",
    ),
    "networkEvidenceInsufficient": MessageLookupByLibrary.simpleMessage(
      "證據不足，無法確認此連線路徑。",
    ),
    "networkEvidenceNoSnapshot": MessageLookupByLibrary.simpleMessage(
      "未擷取到連線快照。",
    ),
    "networkEvidenceObserved": MessageLookupByLibrary.simpleMessage(
      "已觀測到連線路徑；端對端可達性尚未驗證。",
    ),
    "networkEvidenceRejected": MessageLookupByLibrary.simpleMessage(
      "觀測到的政策拒絕此連線。",
    ),
    "networkEvidenceReviewRule": MessageLookupByLibrary.simpleMessage(
      "如果與預期不符，請檢查命中的規則。",
    ),
    "networkEvidenceSummary": MessageLookupByLibrary.simpleMessage("網路證據"),
    "networkEvidenceTags": MessageLookupByLibrary.simpleMessage("證據標籤"),
    "networkEvidenceTimeout": MessageLookupByLibrary.simpleMessage("鏈路探測逾時。"),
    "networkFix": MessageLookupByLibrary.simpleMessage("網路修復"),
    "networkFixClearFlag": MessageLookupByLibrary.simpleMessage("清除本機標記"),
    "networkFixConfirm": MessageLookupByLibrary.simpleMessage(
      "將修改所有使用者的 Windows 連線偵測，包括 DNS、網頁探測、計時與輪詢。結束後仍生效，關閉此項僅還原仍由 Fluxora 管理的值。",
    ),
    "networkFixDenied": MessageLookupByLibrary.simpleMessage(
      "未取得系統管理員權限或已取消授權。",
    ),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage("修復系統網路檢測地球圖示問題"),
    "networkFixExternal": MessageLookupByLibrary.simpleMessage("已保留其他程式所做的變更。"),
    "networkFixNoSnapshot": MessageLookupByLibrary.simpleMessage(
      "找不到原值記錄，已保留 Windows 目前設定。",
    ),
    "networkFixRecovery": MessageLookupByLibrary.simpleMessage(
      "設定已變更或僅部分生效，請先還原剩餘修改再重試。",
    ),
    "networkFixUnverified": MessageLookupByLibrary.simpleMessage(
      "無法核實 Windows 連線偵測設定。",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage("網路介面"),
    "networkLabel": MessageLookupByLibrary.simpleMessage("傳輸層"),
    "networkMatch": MessageLookupByLibrary.simpleMessage("網路匹配"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "輸入 IP、CIDR 或 Gateway:IP/CIDR",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("網路速度"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage("網速通知"),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "在通知欄顯示網速和訂閱資訊",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("網路類型"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("中性"),
    "noAnimation": MessageLookupByLibrary.simpleMessage("預設"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage("未找到備份檔案"),
    "noData": MessageLookupByLibrary.simpleMessage("暫無資料"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("暫無快捷鍵"),
    "noIcon": MessageLookupByLibrary.simpleMessage("無圖示"),
    "noInfo": MessageLookupByLibrary.simpleMessage("暫無資訊"),
    "noInvalidProxies": MessageLookupByLibrary.simpleMessage("目前沒有不可用的失效節點"),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage("暫無更多資訊"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("無網路"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("無網路應用程式"),
    "noNodesInGroup": MessageLookupByLibrary.simpleMessage("目前分組內暫無節點"),
    "noNodesInGroupHint": MessageLookupByLibrary.simpleMessage(
      "點擊右下方「手動新增節點」或右上角「批次匯入連結」",
    ),
    "noProfileInEffect": MessageLookupByLibrary.simpleMessage("當前沒有生效的配置"),
    "noProxy": MessageLookupByLibrary.simpleMessage("暫無代理"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage("請建立配置或新增有效的設定檔"),
    "noResolve": MessageLookupByLibrary.simpleMessage("不解析 IP"),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage("未獲取到狀態"),
    "noUsageData": MessageLookupByLibrary.simpleMessage("無用量統計"),
    "nodeAdded": m85,
    "nodeAllProtocols": MessageLookupByLibrary.simpleMessage("全部協定"),
    "nodeCleanUnavailable": MessageLookupByLibrary.simpleMessage("清理不可用設定"),
    "nodeCleanUnavailableConfirm": m86,
    "nodeCleanUnavailableNone": MessageLookupByLibrary.simpleMessage(
      "沒有可清理的失敗節點",
    ),
    "nodeCleanupDifferent": MessageLookupByLibrary.simpleMessage(
      "同一端點，設定不同，已保留",
    ),
    "nodeCleanupFailures": MessageLookupByLibrary.simpleMessage("需連續兩次測速失敗"),
    "nodeCleanupIdentical": MessageLookupByLibrary.simpleMessage("除名稱外設定相同"),
    "nodeCleanupKeep": MessageLookupByLibrary.simpleMessage("保留"),
    "nodeCleanupProtected": MessageLookupByLibrary.simpleMessage(
      "已保留有參照或名稱衝突的節點",
    ),
    "nodeCleanupRenewal": MessageLookupByLibrary.simpleMessage(
      "僅修改本機設定，來自訂閱的節點下次更新時可能再次出現。",
    ),
    "nodeClearResults": MessageLookupByLibrary.simpleMessage("清理測速結果"),
    "nodeDelayAmbiguous": MessageLookupByLibrary.simpleMessage("來源不明確，未記錄"),
    "nodeDelayEmpty": MessageLookupByLibrary.simpleMessage("此目標暫無測速記錄"),
    "nodeDelayHistory": MessageLookupByLibrary.simpleMessage("測速記錄 · 最近 30 分鐘"),
    "nodeDelayInconclusive": MessageLookupByLibrary.simpleMessage("結果未確認"),
    "nodeDelayMedian": MessageLookupByLibrary.simpleMessage("中位數"),
    "nodeDelaySamples": MessageLookupByLibrary.simpleMessage("有效樣本"),
    "nodeDeleteDuplicates": MessageLookupByLibrary.simpleMessage("刪除重複伺服器"),
    "nodeDeleteNoChange": MessageLookupByLibrary.simpleMessage(
      "沒有節點被刪除（設定檔未變更）",
    ),
    "nodeDeleted": m87,
    "nodeDeletedCount": m88,
    "nodeDetailCancel": MessageLookupByLibrary.simpleMessage("取消"),
    "nodeDetailClose": MessageLookupByLibrary.simpleMessage("關閉"),
    "nodeDetailCopied": MessageLookupByLibrary.simpleMessage("已複製到剪貼簿"),
    "nodeDetailCopyConfig": MessageLookupByLibrary.simpleMessage("複製設定"),
    "nodeDetailEdit": MessageLookupByLibrary.simpleMessage("編輯"),
    "nodeDetailEditTitle": m89,
    "nodeDetailMissing": MessageLookupByLibrary.simpleMessage(
      "找不到這個節點的原始設定（可能來自策略組或已被訂閱更新替換）",
    ),
    "nodeDetailModified": MessageLookupByLibrary.simpleMessage("已修改"),
    "nodeDetailRestore": MessageLookupByLibrary.simpleMessage("還原原始設定"),
    "nodeDetailRestored": MessageLookupByLibrary.simpleMessage(
      "已還原訂閱原始設定，重啟核心後生效",
    ),
    "nodeDetailSave": MessageLookupByLibrary.simpleMessage("儲存"),
    "nodeDetailSaved": MessageLookupByLibrary.simpleMessage("已儲存本機修改，重啟核心後生效"),
    "nodeDuplicatesDelete": m90,
    "nodeDuplicatesFound": m91,
    "nodeDuplicatesNone": MessageLookupByLibrary.simpleMessage("沒有重複伺服器"),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("節點排除"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage(
      "按節點名稱匹配，如 HK|香港。加 (?i) 可忽略大小寫，留空恢復全部節點；不刪除訂閱內容。",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|香港|🇭🇰",
    ),
    "nodeExport": MessageLookupByLibrary.simpleMessage("匯出節點"),
    "nodeExportDone": MessageLookupByLibrary.simpleMessage("已複製到剪貼簿"),
    "nodeExportEmpty": MessageLookupByLibrary.simpleMessage("未選擇節點"),
    "nodeExportTitle": MessageLookupByLibrary.simpleMessage("匯出的連結"),
    "nodeManagement": m92,
    "nodeName": MessageLookupByLibrary.simpleMessage("節點名稱"),
    "nodeNameHint": m93,
    "nodeNameLabel": MessageLookupByLibrary.simpleMessage("節點名稱"),
    "nodeNoMatches": MessageLookupByLibrary.simpleMessage("沒有符合的節點"),
    "nodeOnlyFailed": MessageLookupByLibrary.simpleMessage("只看失敗"),
    "nodeProtocol": MessageLookupByLibrary.simpleMessage("節點協定"),
    "nodeProviderReadOnly": MessageLookupByLibrary.simpleMessage(
      "由訂閱來源管理，可檢視及匯出；編輯或刪除請在訂閱來源中操作。",
    ),
    "nodeQualityHistory": MessageLookupByLibrary.simpleMessage("節點品質 · 近 7 天"),
    "nodeSearchHint": MessageLookupByLibrary.simpleMessage("搜尋節點名稱或伺服器"),
    "nodeSelectAll": MessageLookupByLibrary.simpleMessage("全選"),
    "nodeSortDefault": MessageLookupByLibrary.simpleMessage("預設順序"),
    "nodeSortDelay": MessageLookupByLibrary.simpleMessage("依延遲"),
    "nodeSortName": MessageLookupByLibrary.simpleMessage("依名稱"),
    "nodeSortProtocol": MessageLookupByLibrary.simpleMessage("依協定"),
    "nodeStandaloneUnsupported": MessageLookupByLibrary.simpleMessage(
      "Core X 不支援獨立 ShadowTLS 或 Juicity。請在相容節點中巢狀使用 ShadowTLS。本次未匯入任何節點。",
    ),
    "nodeTestAll": MessageLookupByLibrary.simpleMessage("全部測速"),
    "nodeTestCancel": MessageLookupByLibrary.simpleMessage("取消測速"),
    "nodeTestUnavailable": MessageLookupByLibrary.simpleMessage(
      "請先套用該訂閱再進行 URL 測速",
    ),
    "nodeTestingProgress": m94,
    "nodeUnsupportedLegacy": MessageLookupByLibrary.simpleMessage(
      "不支援獨立協定。請編輯設定修正或刪除此節點。",
    ),
    "nodeUpdateSubscription": MessageLookupByLibrary.simpleMessage("更新目前組訂閱"),
    "none": MessageLookupByLibrary.simpleMessage("無"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("不推薦"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage("目前的代理群組無法選取"),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("未解鎖"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage("高優先級"),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "調整目前通知欄為前台高優先級",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "高優先級通知在有些自訂系統上可以緩解後台核心保活的問題，如果你的 VPN 服務目前運行正常，這個選項建議繼續保持關閉，確定要開啟嗎",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("NTP"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage("使用 NTP 時間服務"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("更新時間"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("連接埠"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("伺服器"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("狀態"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage("開啟 NTP 時間服務"),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage("沒有設定檔，請先新增設定檔"),
    "nullTip": m95,
    "numberTip": m96,
    "obfsModeLabel": MessageLookupByLibrary.simpleMessage("混淆模式"),
    "obfsNoneOff": MessageLookupByLibrary.simpleMessage("無 (關閉)"),
    "officialCommunity": MessageLookupByLibrary.simpleMessage("官方社群"),
    "oneColumn": MessageLookupByLibrary.simpleMessage("一列"),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("線上面板"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("僅圖示"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage("僅第三方應用程式"),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage("代理流量統計"),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將只統計代理流量",
    ),
    "open": MessageLookupByLibrary.simpleMessage("開啟"),
    "openDashboard": MessageLookupByLibrary.simpleMessage("打開 Zashboard"),
    "openGateway": MessageLookupByLibrary.simpleMessage("開啟閘道"),
    "openSettings": MessageLookupByLibrary.simpleMessage("打開設定"),
    "openSubscriptionWebsite": MessageLookupByLibrary.simpleMessage("開啟訂閱網站"),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("歸屬 / ASN"),
    "optionalDashboardDescription": MessageLookupByLibrary.simpleMessage(
      "首次開啟網頁面板時下載，下載後可離線使用。",
    ),
    "optionalMrsDescription": MessageLookupByLibrary.simpleMessage(
      "可選離線規則套件。預先下載後，使用套件內規則無需再次連線。",
    ),
    "optionalResourceFailed": MessageLookupByLibrary.simpleMessage(
      "下載失敗，請檢查網路後重試。",
    ),
    "optionalResourceReady": MessageLookupByLibrary.simpleMessage(
      "已下載 · 可離線使用",
    ),
    "options": MessageLookupByLibrary.simpleMessage("選項"),
    "other": MessageLookupByLibrary.simpleMessage("其他"),
    "otherContributors": MessageLookupByLibrary.simpleMessage("其他貢獻者(隨機排序)"),
    "otherSettings": MessageLookupByLibrary.simpleMessage("增強工具"),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage("修改增強工具設定"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("出站模式"),
    "override": MessageLookupByLibrary.simpleMessage("覆寫"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage("覆寫代理相關配置"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage("覆蓋目標地址"),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "使用嗅探結果覆蓋連線目標地址",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("覆寫 DNS"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將覆蓋設定中的 DNS 選項",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "覆寫 Experimental",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將覆蓋配置中的實驗性配置",
    ),
    "overrideInvalidTip": MessageLookupByLibrary.simpleMessage("在腳本模式下不生效"),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("覆寫 NTP"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將覆蓋設定中的 NTP 選項",
    ),
    "overrideOriginRules": MessageLookupByLibrary.simpleMessage("覆蓋原始規則"),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage("覆寫 Sniffer"),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將覆蓋設定中的 Sniffer 選項",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage("覆蓋配置"),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage("覆寫 Tunnel"),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "開啟後將覆蓋設定中的 Tunnel 選項",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "權限被拒絕。沒有權限無法存取應用程式清單。",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "此功能需要存取已安裝應用程式清單的權限。是否授予此權限？",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("調色盤"),
    "parseNoValidNode": MessageLookupByLibrary.simpleMessage(
      "未能識別到有效代理資訊，請檢查格式",
    ),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("解析純 IP 連線"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage("解析純 IP 連線"),
    "password": MessageLookupByLibrary.simpleMessage("密碼"),
    "passwordAuth": MessageLookupByLibrary.simpleMessage("密碼"),
    "passwordMismatch": MessageLookupByLibrary.simpleMessage("兩次輸入的密碼不一致"),
    "paste": MessageLookupByLibrary.simpleMessage("貼上"),
    "pasteFromClipboard": MessageLookupByLibrary.simpleMessage("從剪貼簿貼上"),
    "peerPublicKey": MessageLookupByLibrary.simpleMessage("對端公鑰"),
    "pickerLatency": MessageLookupByLibrary.simpleMessage("延遲"),
    "pickerName": MessageLookupByLibrary.simpleMessage("名稱"),
    "pickerNoDelay": MessageLookupByLibrary.simpleMessage(
      "暫無延遲資料：尚未測得任何節點延遲，目前按名稱排序",
    ),
    "pickerProbing": MessageLookupByLibrary.simpleMessage("正在探測節點延遲…"),
    "pickerSmart": MessageLookupByLibrary.simpleMessage("智慧"),
    "pin": MessageLookupByLibrary.simpleMessage("置頂"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("請綁定 WebDAV"),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "請先關閉系統代理",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage("請先關閉虛擬網卡"),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage("請輸入腳本名稱"),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "請輸入管理員密碼",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage("請上傳檔案"),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "請上傳有效的二維碼",
    ),
    "port": MessageLookupByLibrary.simpleMessage("連接埠"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage("請輸入不同的連接埠"),
    "portFallback": MessageLookupByLibrary.simpleMessage("連接埠自動避讓"),
    "portFallbackDesc": MessageLookupByLibrary.simpleMessage(
      "設定的連接埠被佔用時，暫時使用其他連接埠",
    ),
    "portFallbackNotice": m97,
    "portFallbackNoticeSwitch": MessageLookupByLibrary.simpleMessage(
      "連接埠迴避時通知",
    ),
    "portFallbackNoticeSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "連接埠被占用、本次工作階段改用其他連接埠時彈出提示",
    ),
    "portLabel": MessageLookupByLibrary.simpleMessage("連接埠"),
    "portTip": m98,
    "powerSwitch": MessageLookupByLibrary.simpleMessage("啟動開關"),
    "preProxyOptionCustom": MessageLookupByLibrary.simpleMessage(
      "✏️ 手動輸入前置節點名稱...",
    ),
    "preProxyOptionNone": MessageLookupByLibrary.simpleMessage("無 (直連訂閱節點)"),
    "preProxySectionDesc": MessageLookupByLibrary.simpleMessage(
      "流量進入訂閱節點前，先經由前置節點穿透中繼。可用於拯救被封鎖的節點。",
    ),
    "preProxySectionTitle": MessageLookupByLibrary.simpleMessage("1. 前置代理"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage("優先使用 DoH 的 HTTP/3"),
    "preparingInstall": MessageLookupByLibrary.simpleMessage("正在準備安裝套件"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("請按下按鍵"),
    "preventDnsLeak": MessageLookupByLibrary.simpleMessage("防止 DNS 洩漏"),
    "preventDnsLeakDesc": MessageLookupByLibrary.simpleMessage(
      "讓 DNS 全程在隧道內解析，並把路由器/電信業者解析器替換為公共 DoH，避免解析請求被本地網路看到。",
    ),
    "preventWebRtcLeak": MessageLookupByLibrary.simpleMessage(
      "防 WebRTC 真實 IP 洩漏",
    ),
    "preventWebRtcLeakDesc": MessageLookupByLibrary.simpleMessage(
      "攔截 STUN/TURN 探測，徹底杜絕真實公網 IP 暴露，保障海外養號與跨境電商安全",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("預覽"),
    "privateIp": MessageLookupByLibrary.simpleMessage("私有 / 區域網路 IP 位址"),
    "privateKey": MessageLookupByLibrary.simpleMessage("私鑰"),
    "processNamesHint": MessageLookupByLibrary.simpleMessage(
      "每行一個應用程式套件名稱或處理程序名稱",
    ),
    "processNamesInvalid": MessageLookupByLibrary.simpleMessage(
      "請輸入套件名稱或處理程序名稱，每行一個，不含逗號或控制字元。",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("配置"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage("設定檔規則"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("請輸入有效間隔時間格式"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("請輸入自動更新間隔時間"),
    "profileChainChoose": MessageLookupByLibrary.simpleMessage("選擇節點"),
    "profileChainDeferredNode": MessageLookupByLibrary.simpleMessage(
      "動態設定，套用時驗證",
    ),
    "profileChainDialogTitle": m99,
    "profileChainDisabledHint": MessageLookupByLibrary.simpleMessage(
      "保留所選節點，不啟用代理鏈",
    ),
    "profileChainDraftPreview": MessageLookupByLibrary.simpleMessage("路徑草稿"),
    "profileChainEditorTitle": MessageLookupByLibrary.simpleMessage("代理鏈設定"),
    "profileChainEmpty": MessageLookupByLibrary.simpleMessage(
      "此設定沒有節點，請先檢查內容。",
    ),
    "profileChainEnableHint": MessageLookupByLibrary.simpleMessage(
      "使用所選的前置與落地代理",
    ),
    "profileChainEnableTitle": MessageLookupByLibrary.simpleMessage(
      "啟用此設定的代理鏈",
    ),
    "profileChainGlobalOverride": MessageLookupByLibrary.simpleMessage(
      "全域代理鏈已啟用，將保留此設定",
    ),
    "profileChainInactive": MessageLookupByLibrary.simpleMessage("已關閉"),
    "profileChainInvalidPath": MessageLookupByLibrary.simpleMessage(
      "路徑參照衝突，請檢查所選節點。",
    ),
    "profileChainLandingRole": MessageLookupByLibrary.simpleMessage("落地代理"),
    "profileChainLoading": MessageLookupByLibrary.simpleMessage("正在讀取設定節點…"),
    "profileChainMissingNode": MessageLookupByLibrary.simpleMessage(
      "此節點已不在設定中，請重新選擇。",
    ),
    "profileChainPolicy": MessageLookupByLibrary.simpleMessage("策略群組"),
    "profileChainPreRole": MessageLookupByLibrary.simpleMessage("前置代理"),
    "profileChainProxies": MessageLookupByLibrary.simpleMessage("前置與落地代理"),
    "profileChainSaved": MessageLookupByLibrary.simpleMessage("已儲存前置與落地代理設定"),
    "profileChainSaving": MessageLookupByLibrary.simpleMessage("正在儲存並套用…"),
    "profileChainUnsaved": MessageLookupByLibrary.simpleMessage("尚未儲存"),
    "profileChainWarpEntry": MessageLookupByLibrary.simpleMessage("WARP 前置"),
    "profileChainWarpExit": MessageLookupByLibrary.simpleMessage("WARP 落地"),
    "profileChainWarpMissing": MessageLookupByLibrary.simpleMessage(
      "請先設定 WARP 金鑰",
    ),
    "profileDragSort": MessageLookupByLibrary.simpleMessage("拖曳卡片排序"),
    "profileDragSortHint": MessageLookupByLibrary.simpleMessage(
      "長按並拖曳卡片，變更會自動儲存。",
    ),
    "profileFallbackFailed": MessageLookupByLibrary.simpleMessage("舊配置也無法恢復"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "設定檔已經修改，是否關閉自動更新？",
    ),
    "profileImportFailed": m100,
    "profileManageNodes": MessageLookupByLibrary.simpleMessage("節點管理 / 新增節點"),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "請輸入配置名稱",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage("設定檔解析錯誤"),
    "profileSkipCertVerifyHint": MessageLookupByLibrary.simpleMessage(
      "僅適用於下載此訂閱，連線可能不安全。",
    ),
    "profileSortDone": MessageLookupByLibrary.simpleMessage("完成"),
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "請輸入有效設定 URL",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "請輸入設定 URL",
    ),
    "profileUserAgent": MessageLookupByLibrary.simpleMessage("訂閱 User-Agent"),
    "profileUserAgentHint": MessageLookupByLibrary.simpleMessage("預設（Fluxora）"),
    "profileUserAgentInvalid": MessageLookupByLibrary.simpleMessage(
      "請輸入單行可列印的 ASCII 字元。",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("配置"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("配置排序"),
    "progress": MessageLookupByLibrary.simpleMessage("處理程序"),
    "project": MessageLookupByLibrary.simpleMessage("專案"),
    "protocol": MessageLookupByLibrary.simpleMessage("代理協定"),
    "providerImportInterrupted": MessageLookupByLibrary.simpleMessage(
      "上次匯入未完成，原始檔案保存在應用程式資料目錄的 .provider-recovery 中。請重新載入設定並檢查來源。",
    ),
    "providerImportUnsupported": MessageLookupByLibrary.simpleMessage(
      "僅支援可驗證的文字來源，未替換原檔案。",
    ),
    "providerImportUnverified": MessageLookupByLibrary.simpleMessage(
      "無法確認更新結果，請重新載入設定並檢查來源。",
    ),
    "providers": MessageLookupByLibrary.simpleMessage("提供者"),
    "provinceAndCity": MessageLookupByLibrary.simpleMessage("省份 / 城市"),
    "proxies": MessageLookupByLibrary.simpleMessage("代理"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("代理節點"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("代理設定"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("代理鏈"),
    "proxyCheckAuthNotRequired": MessageLookupByLibrary.simpleMessage(
      "驗證：伺服器免密放行，密碼尚未驗證",
    ),
    "proxyCheckAuthRejected": MessageLookupByLibrary.simpleMessage("驗證：被伺服器拒絕"),
    "proxyCheckAuthUnknown": MessageLookupByLibrary.simpleMessage("驗證：尚未驗證"),
    "proxyCheckAuthVerified": MessageLookupByLibrary.simpleMessage(
      "驗證：帳號密碼已被伺服器接受",
    ),
    "proxyCheckCurrentRoute": MessageLookupByLibrary.simpleMessage("透過目前連線"),
    "proxyCheckCurrentRouteHint": MessageLookupByLibrary.simpleMessage(
      "透過目前執行規則連接此代理，再驗證帳號密碼及 HTTPS 出口；不代表已驗證設定中的每個前置跳板。",
    ),
    "proxyCheckDirect": MessageLookupByLibrary.simpleMessage("直接連線"),
    "proxyCheckDirectHint": MessageLookupByLibrary.simpleMessage(
      "直接驗證目前填寫的帳號密碼和 HTTPS 出口，不經過前置跳板。",
    ),
    "proxyCheckExit": MessageLookupByLibrary.simpleMessage("出口 IP"),
    "proxyCheckInvalidAddress": MessageLookupByLibrary.simpleMessage(
      "請輸入有效的伺服器位址與連接埠（1–65535）。",
    ),
    "proxyCheckResidentialUnknown": MessageLookupByLibrary.simpleMessage(
      "住宅屬性：IP 資料來源未提供可靠判定",
    ),
    "proxyCheckStartService": MessageLookupByLibrary.simpleMessage(
      "請先啟動服務，再透過目前連線測試。",
    ),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("代理群組"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("代理組"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("代理網域名稱伺服器"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage("用於解析代理節點的網域"),
    "proxyPort": MessageLookupByLibrary.simpleMessage("代理連接埠"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage("設定 Clash 監聽埠"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("代理提供者"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage("代理集"),
    "pskKey": MessageLookupByLibrary.simpleMessage("PSK 預共享金鑰"),
    "pulse": MessageLookupByLibrary.simpleMessage("脈衝律動"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("純黑模式"),
    "qrcode": MessageLookupByLibrary.simpleMessage("二維碼"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage("掃描二維碼獲取設定檔"),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage("停用 QUIC 顯式壅塞通知"),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "停用 QUIC 的顯式擁塞通知功能",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage("停用 QUIC 通用分段卸載"),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "停用 QUIC 的通用分段卸載功能",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage("QUIC 連接埠嗅探"),
    "quickControlApplication": MessageLookupByLibrary.simpleMessage(
      "開啟 Fluxora",
    ),
    "quickControlCancelStart": MessageLookupByLibrary.simpleMessage("取消連線"),
    "quickControlConfirmStop": MessageLookupByLibrary.simpleMessage("停止服務前確認"),
    "quickControlDiagnostics": MessageLookupByLibrary.simpleMessage("連線診斷"),
    "quickControlInApp": MessageLookupByLibrary.simpleMessage(
      "此平台會在 Fluxora 內開啟快捷面板。",
    ),
    "quickControlLegacyClick": MessageLookupByLibrary.simpleMessage("保留原有行為"),
    "quickControlLinuxMenu": MessageLookupByLibrary.simpleMessage(
      "系統匣點擊由桌面環境管理，可透過選單或此頁開啟快捷控制。",
    ),
    "quickControlMenu": MessageLookupByLibrary.simpleMessage("系統選單"),
    "quickControlMoreNodes": MessageLookupByLibrary.simpleMessage("更多節點…"),
    "quickControlProxyUnavailable": MessageLookupByLibrary.simpleMessage(
      "目前平台後端未提供系統代理切換。",
    ),
    "quickControlRestore": MessageLookupByLibrary.simpleMessage("還原快捷控制預設設定"),
    "quickControlSettings": MessageLookupByLibrary.simpleMessage("快捷控制設定"),
    "quickControlShowDiagnostics": MessageLookupByLibrary.simpleMessage(
      "顯示連線診斷",
    ),
    "quickControlShowMode": MessageLookupByLibrary.simpleMessage("顯示代理模式"),
    "quickControlShowNode": MessageLookupByLibrary.simpleMessage("顯示節點切換"),
    "quickControlShowProxy": MessageLookupByLibrary.simpleMessage("顯示系統代理"),
    "quickControlShowSpeed": MessageLookupByLibrary.simpleMessage("顯示即時流量"),
    "quickControlShowTun": MessageLookupByLibrary.simpleMessage("顯示 TUN 開關"),
    "quickControlStopQuestion": MessageLookupByLibrary.simpleMessage("停止目前連線？"),
    "quickControlTileLongPress": MessageLookupByLibrary.simpleMessage(
      "長按磁貼開啟快捷控制",
    ),
    "quickControlTileLongPressDescription":
        MessageLookupByLibrary.simpleMessage("關閉時改為開啟 Fluxora 主畫面。"),
    "quickControlTitle": MessageLookupByLibrary.simpleMessage("快捷控制"),
    "quickControlUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "系統尚未確認此變更，請查看連線詳情。",
    ),
    "quickControlUnknown": MessageLookupByLibrary.simpleMessage("待確認"),
    "quickImport": MessageLookupByLibrary.simpleMessage("快速智慧匯入"),
    "quickImportDesc": MessageLookupByLibrary.simpleMessage(
      "支援 IP:連接埠:使用者名稱:密碼、連結等格式一鍵匯入",
    ),
    "quickResponse": MessageLookupByLibrary.simpleMessage("快速響應"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage("網路發生變化時主動斷開連接"),
    "quickSwitch": MessageLookupByLibrary.simpleMessage("快速切換"),
    "r28AccessType": MessageLookupByLibrary.simpleMessage("系統回報的網路類型"),
    "r28After": MessageLookupByLibrary.simpleMessage("變化後"),
    "r28Background": MessageLookupByLibrary.simpleMessage("背景"),
    "r28Before": MessageLookupByLibrary.simpleMessage("變化前"),
    "r28Bluetooth": MessageLookupByLibrary.simpleMessage("藍牙網路"),
    "r28Caution": MessageLookupByLibrary.simpleMessage(
      "網路類型不能證明網際網路可用，也不能證明流量已由 VPN 接管。",
    ),
    "r28Checks": MessageLookupByLibrary.simpleMessage("可檢查的現有項目"),
    "r28ClearConfirm": MessageLookupByLibrary.simpleMessage(
      "清除此應用程式工作階段的網路事件記錄？",
    ),
    "r28Concurrent": MessageLookupByLibrary.simpleMessage("同一時間範圍的變化"),
    "r28ConfigChange": MessageLookupByLibrary.simpleMessage("設定代次發生變化"),
    "r28ConnectionChange": MessageLookupByLibrary.simpleMessage("連線檢查結果發生變化"),
    "r28Correlation": MessageLookupByLibrary.simpleMessage("證據關聯"),
    "r28Detached": MessageLookupByLibrary.simpleMessage("已分離"),
    "r28DirectlyObserved": MessageLookupByLibrary.simpleMessage("直接觀測"),
    "r28DnsChange": MessageLookupByLibrary.simpleMessage("DNS 狀態發生變化"),
    "r28DnsFailure": MessageLookupByLibrary.simpleMessage("私人 DNS 更新失敗"),
    "r28Empty": MessageLookupByLibrary.simpleMessage("此應用程式工作階段尚無網路變化記錄。"),
    "r28Ethernet": MessageLookupByLibrary.simpleMessage("乙太網路"),
    "r28EvidenceLevel": MessageLookupByLibrary.simpleMessage("證據可信程度"),
    "r28EvidenceSource": MessageLookupByLibrary.simpleMessage("證據來源"),
    "r28Facts": MessageLookupByLibrary.simpleMessage("已觀測事實"),
    "r28FilterAll": MessageLookupByLibrary.simpleMessage("全部"),
    "r28FilterDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "r28FilterFailures": MessageLookupByLibrary.simpleMessage("失敗"),
    "r28FilterNetwork": MessageLookupByLibrary.simpleMessage("網路"),
    "r28FilterRecovery": MessageLookupByLibrary.simpleMessage("復原"),
    "r28FilterTunnel": MessageLookupByLibrary.simpleMessage("VPN / 通道"),
    "r28Foreground": MessageLookupByLibrary.simpleMessage("前景"),
    "r28Hidden": MessageLookupByLibrary.simpleMessage("隱藏"),
    "r28HistoryLimit": MessageLookupByLibrary.simpleMessage(
      "僅保留在目前工作階段 · 最多 200 筆",
    ),
    "r28Inactive": MessageLookupByLibrary.simpleMessage("非作用中"),
    "r28Inconclusive": MessageLookupByLibrary.simpleMessage("無法判定"),
    "r28Initial": MessageLookupByLibrary.simpleMessage("初始觀測"),
    "r28LifecycleChange": MessageLookupByLibrary.simpleMessage("應用程式生命週期發生變化"),
    "r28Missing": MessageLookupByLibrary.simpleMessage("缺少的證據"),
    "r28Mobile": MessageLookupByLibrary.simpleMessage("行動網路"),
    "r28NetworkChange": MessageLookupByLibrary.simpleMessage("網路接入發生變化"),
    "r28NetworkTypes": MessageLookupByLibrary.simpleMessage("網路類型"),
    "r28NoCause": MessageLookupByLibrary.simpleMessage("時間接近不能證明因果關係。"),
    "r28NoNetwork": MessageLookupByLibrary.simpleMessage("無網路"),
    "r28NoProbe": MessageLookupByLibrary.simpleMessage("不會啟動額外網路檢查。"),
    "r28NodeTest": MessageLookupByLibrary.simpleMessage("已記錄節點檢查"),
    "r28NotComparable": MessageLookupByLibrary.simpleMessage(
      "無法比較：證據缺失、已過期或屬於其他網路代次。",
    ),
    "r28NotMeasured": MessageLookupByLibrary.simpleMessage("尚無觀測"),
    "r28OtherNetwork": MessageLookupByLibrary.simpleMessage("其他網路"),
    "r28Overview": MessageLookupByLibrary.simpleMessage("目前環境"),
    "r28Possible": MessageLookupByLibrary.simpleMessage("可能相關"),
    "r28Record": MessageLookupByLibrary.simpleMessage("記錄此工作階段事件"),
    "r28RecordOff": MessageLookupByLibrary.simpleMessage("事件記錄已關閉。"),
    "r28SafeReport": MessageLookupByLibrary.simpleMessage(
      "報告僅包含事件類別和安全狀態碼，不包含網路識別碼、位址、主機名稱或原始錯誤。",
    ),
    "r28ServiceChange": MessageLookupByLibrary.simpleMessage("服務狀態發生變化"),
    "r28SessionChange": MessageLookupByLibrary.simpleMessage("執行工作階段已變更"),
    "r28SourceAndroid": MessageLookupByLibrary.simpleMessage("Android VPN 回呼"),
    "r28SourceClient": MessageLookupByLibrary.simpleMessage("Fluxora 用戶端"),
    "r28SourceConnectivity": MessageLookupByLibrary.simpleMessage("系統網路狀態"),
    "r28SourceCore": MessageLookupByLibrary.simpleMessage("Core 狀態"),
    "r28SourceDetection": MessageLookupByLibrary.simpleMessage("現有網路檢測"),
    "r28SystemReported": MessageLookupByLibrary.simpleMessage("系統回報"),
    "r28TimedOut": MessageLookupByLibrary.simpleMessage("逾時"),
    "r28Timeline": MessageLookupByLibrary.simpleMessage("最近變化"),
    "r28Title": MessageLookupByLibrary.simpleMessage("網路環境"),
    "r28TunnelChange": MessageLookupByLibrary.simpleMessage("VPN 或通道狀態發生變化"),
    "r28Uncertain": MessageLookupByLibrary.simpleMessage("不確定"),
    "r28Unknown": MessageLookupByLibrary.simpleMessage("未知"),
    "r28UnknownNetwork": MessageLookupByLibrary.simpleMessage("未知網路"),
    "r28Vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "r28Wifi": MessageLookupByLibrary.simpleMessage("Wi‑Fi"),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("彩虹"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("實時速度"),
    "realityPublicKey": MessageLookupByLibrary.simpleMessage("REALITY 公鑰"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("可回收"),
    "recovery": MessageLookupByLibrary.simpleMessage("還原"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("還原所有資料"),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage("僅還原設定檔"),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage("還原策略"),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage("相容"),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage("覆蓋"),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage("還原成功"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir 連接埠"),
    "redo": MessageLookupByLibrary.simpleMessage("重做"),
    "refresh": MessageLookupByLibrary.simpleMessage("重新整理"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage("重新整理應用程式清單"),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "是否重新整理應用程式清單？",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("正規表示式"),
    "relativeDaysAgo": m101,
    "relativeHoursAgo": m102,
    "relativeMinutesAgo": m103,
    "relativeMonthsAgo": m104,
    "relativeYearsAgo": m105,
    "remote": MessageLookupByLibrary.simpleMessage("遠端"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage("備份資料到 WebDAV"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage("遠端目標"),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "透過 WebDAV 恢復資料",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("移除"),
    "rename": MessageLookupByLibrary.simpleMessage("重新命名"),
    "replace": MessageLookupByLibrary.simpleMessage("替換"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("全部替換"),
    "request": MessageLookupByLibrary.simpleMessage("請求"),
    "requests": MessageLookupByLibrary.simpleMessage("請求"),
    "requestsDesc": MessageLookupByLibrary.simpleMessage("查看最近請求記錄"),
    "reset": MessageLookupByLibrary.simpleMessage("重設"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage("重置圖示快取"),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "是否重置本機圖示快取？這個操作是安全的，因為應用會再次從遠端連結自動取得。",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("確定要重設嗎？"),
    "resources": MessageLookupByLibrary.simpleMessage("資源"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage("外部資源相關資訊"),
    "respectRules": MessageLookupByLibrary.simpleMessage("遵守規則"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage("DNS 連線跟隨 Rules"),
    "restart": MessageLookupByLibrary.simpleMessage("重啟"),
    "restartApp": MessageLookupByLibrary.simpleMessage("重啟軟件"),
    "restartCore": MessageLookupByLibrary.simpleMessage("重啟核心"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage("是否手動重啟內核？"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "確定要重啟核心嗎？正在使用的連線會短暫中斷。",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("重啟內核"),
    "restartTip": MessageLookupByLibrary.simpleMessage("重啟 TUN 後生效"),
    "restore": MessageLookupByLibrary.simpleMessage("還原"),
    "retest": MessageLookupByLibrary.simpleMessage("重新檢測"),
    "retry": MessageLookupByLibrary.simpleMessage("重試"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("右鍵點擊"),
    "roleEntry": MessageLookupByLibrary.simpleMessage("入口節點"),
    "roleExit": MessageLookupByLibrary.simpleMessage("落地出口"),
    "roleRelay": MessageLookupByLibrary.simpleMessage("中轉節點"),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("單圓自轉"),
    "rule": MessageLookupByLibrary.simpleMessage("規則"),
    "ruleConflict": MessageLookupByLibrary.simpleMessage("規則重複、無效或已被前置規則覆蓋"),
    "ruleContextChanged": MessageLookupByLibrary.simpleMessage(
      "無法確認目前生效設定，請重新開啟連線或檢查覆寫。",
    ),
    "ruleExactHint": MessageLookupByLibrary.simpleMessage(
      "僅比對此目標。前置規則可能優先，請套用後用新連線核驗。",
    ),
    "ruleFirst": MessageLookupByLibrary.simpleMessage("本機規則首位"),
    "ruleFromConnection": MessageLookupByLibrary.simpleMessage("建立精確規則"),
    "ruleHitsUnavailable": MessageLookupByLibrary.simpleMessage("規則不唯一或計數不可用"),
    "ruleLast": MessageLookupByLibrary.simpleMessage("本機規則末尾"),
    "ruleName": MessageLookupByLibrary.simpleMessage("規則名稱"),
    "ruleNoReceipt": MessageLookupByLibrary.simpleMessage("尚未確認生效設定，僅可檢查目前訂閱。"),
    "ruleObservedExact": MessageLookupByLibrary.simpleMessage(
      "新連線的規則與策略群組符合已儲存項目",
    ),
    "ruleProviderWarningsTitle": MessageLookupByLibrary.simpleMessage(
      "部分規則集未載入",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("規則提供者"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage("規則集"),
    "ruleScriptOwner": MessageLookupByLibrary.simpleMessage(
      "指令碼或聚合接管規則，請先檢查對應覆寫。",
    ),
    "ruleStatsRead": MessageLookupByLibrary.simpleMessage("讀取本次設定的規則命中數"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("規則目標"),
    "rulesCount": MessageLookupByLibrary.simpleMessage("路由規則"),
    "runTime": MessageLookupByLibrary.simpleMessage("啟動時間"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("執行時配置"),
    "runtimeHopDelay": MessageLookupByLibrary.simpleMessage("節點探測"),
    "runtimeIpDelay": MessageLookupByLibrary.simpleMessage("IP 查詢耗時"),
    "runtimeRoutePending": MessageLookupByLibrary.simpleMessage("尚未觀測到路徑"),
    "safeReport": MessageLookupByLibrary.simpleMessage("去識別診斷摘要"),
    "save": MessageLookupByLibrary.simpleMessage("儲存"),
    "saveAndApply": MessageLookupByLibrary.simpleMessage("儲存並套用"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("是否儲存更改？"),
    "saveNode": MessageLookupByLibrary.simpleMessage("儲存節點"),
    "saveTip": MessageLookupByLibrary.simpleMessage("確定要儲存嗎？"),
    "scenarioAi": MessageLookupByLibrary.simpleMessage("AI 服務"),
    "scenarioEcommerce": MessageLookupByLibrary.simpleMessage("跨境電商"),
    "scenarioEmail": MessageLookupByLibrary.simpleMessage("郵件發送"),
    "scenarioGaming": MessageLookupByLibrary.simpleMessage("遊戲平台"),
    "scenarioSocial": MessageLookupByLibrary.simpleMessage("社交平台註冊"),
    "scenarioStreaming": MessageLookupByLibrary.simpleMessage("流媒體 / 短視頻"),
    "script": MessageLookupByLibrary.simpleMessage("腳本"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage("配置全局覆寫腳本"),
    "scriptSyncRejected": MessageLookupByLibrary.simpleMessage(
      "未收到有效指令碼，已保留原指令碼。",
    ),
    "scriptUrlNotAScript": MessageLookupByLibrary.simpleMessage(
      "該連結回傳的是網頁，不是腳本檔案。GitHub 請使用 Raw 連結。",
    ),
    "search": MessageLookupByLibrary.simpleMessage("搜尋"),
    "seconds": MessageLookupByLibrary.simpleMessage("秒"),
    "secretCopied": MessageLookupByLibrary.simpleMessage("密碼已複製到剪貼簿"),
    "securityLabel": MessageLookupByLibrary.simpleMessage("安全/TLS"),
    "securityNonePlain": MessageLookupByLibrary.simpleMessage("無 (明文)"),
    "selectAll": MessageLookupByLibrary.simpleMessage("全選"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage("選擇備份版本"),
    "selected": MessageLookupByLibrary.simpleMessage("已選擇"),
    "selectedCountTitle": m106,
    "serverAddress": MessageLookupByLibrary.simpleMessage("伺服器位址"),
    "serverAddressHint": MessageLookupByLibrary.simpleMessage("IP 或網域"),
    "serverAddressLabel": MessageLookupByLibrary.simpleMessage("伺服器位址"),
    "serverAddressRequired": MessageLookupByLibrary.simpleMessage("請填寫伺服器位址"),
    "serviceReady": MessageLookupByLibrary.simpleMessage("服務已就緒"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("服務正在執行中"),
    "setSubscriptionWebsite": MessageLookupByLibrary.simpleMessage("設定快捷連結"),
    "settings": MessageLookupByLibrary.simpleMessage("設定"),
    "show": MessageLookupByLibrary.simpleMessage("顯示"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage("顯示隱藏項"),
    "showMenu": MessageLookupByLibrary.simpleMessage("打開選單"),
    "showPanel": MessageLookupByLibrary.simpleMessage("顯示視窗"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage("連動開關"),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage("首頁顯示獨立的開關按鈕"),
    "shrink": MessageLookupByLibrary.simpleMessage("緊湊"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("靜默啟動"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage("不打開軟體直接在背景啟動"),
    "size": MessageLookupByLibrary.simpleMessage("尺寸"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage("跳過憑證校驗"),
    "skipCertVerifyDesc": MessageLookupByLibrary.simpleMessage(
      "解決自簽憑證或 TLS 握手報錯",
    ),
    "skipDomain": MessageLookupByLibrary.simpleMessage("跳過網域"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage("跳過目標 IP"),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage("跳過本機驗證"),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage("允許本機免密存取代理"),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("跳過來源 IP"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("智慧啟停"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage("連線指定網路後停止代理服務"),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "智慧啟停服務執行中",
    ),
    "smartCheckFailed": m107,
    "smartCheckNow": MessageLookupByLibrary.simpleMessage("立即體檢"),
    "smartChecking": MessageLookupByLibrary.simpleMessage("體檢中…"),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("智慧延遲"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "仅在網路成功連線以後啟動",
    ),
    "smartNeedCurrent": MessageLookupByLibrary.simpleMessage(
      "請先將該節點設為當前鏈路節點後再體檢",
    ),
    "smartNoData": MessageLookupByLibrary.simpleMessage("暫無資料"),
    "smartNoScore": MessageLookupByLibrary.simpleMessage("暫無評分"),
    "smartRecheck": MessageLookupByLibrary.simpleMessage("重新體檢"),
    "smartSetAsCurrent": MessageLookupByLibrary.simpleMessage("設為當前鏈路後體檢"),
    "smartSuspect": MessageLookupByLibrary.simpleMessage("疑似不可用"),
    "snellVersion": MessageLookupByLibrary.simpleMessage("Snell 版本"),
    "sniHint": MessageLookupByLibrary.simpleMessage("留空預設與伺服器位址一致"),
    "sniLabel": MessageLookupByLibrary.simpleMessage("SNI (ServerName / 偽裝網域)"),
    "sniffer": MessageLookupByLibrary.simpleMessage("流量嗅探"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage("每行一個地址"),
    "snifferDesc": MessageLookupByLibrary.simpleMessage("修改網域嗅探配置"),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage("每行一個網域"),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("連接埠"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "例如: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("狀態"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage("開啟嗅探服務設定"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks 連接埠"),
    "sort": MessageLookupByLibrary.simpleMessage("排序"),
    "source": MessageLookupByLibrary.simpleMessage("來源"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("來源 IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("特殊代理"),
    "specialRules": MessageLookupByLibrary.simpleMessage("特殊規則"),
    "specificDialerProxy": MessageLookupByLibrary.simpleMessage("獨立指定跳板"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("流光旋繞"),
    "stCopied": MessageLookupByLibrary.simpleMessage("已複製"),
    "stCopy": MessageLookupByLibrary.simpleMessage("複製結果"),
    "stJitter": MessageLookupByLibrary.simpleMessage("抖動"),
    "stLatency": MessageLookupByLibrary.simpleMessage("延遲"),
    "stPhaseDone": MessageLookupByLibrary.simpleMessage("測試完成"),
    "stPhaseDownload": MessageLookupByLibrary.simpleMessage("測試下行..."),
    "stPhaseFailed": MessageLookupByLibrary.simpleMessage("測試失敗"),
    "stPhaseLatency": MessageLookupByLibrary.simpleMessage("測量延遲..."),
    "stPhaseUpload": MessageLookupByLibrary.simpleMessage("測試上行..."),
    "stackMode": MessageLookupByLibrary.simpleMessage("堆疊模式"),
    "standard": MessageLookupByLibrary.simpleMessage("標準"),
    "start": MessageLookupByLibrary.simpleMessage("啟動"),
    "startTest": MessageLookupByLibrary.simpleMessage("延遲測試"),
    "startVpn": MessageLookupByLibrary.simpleMessage("正在啟動"),
    "status": MessageLookupByLibrary.simpleMessage("狀態"),
    "statusDesc": MessageLookupByLibrary.simpleMessage("關閉後將使用系統 DNS"),
    "stillUsingProfile": m108,
    "stop": MessageLookupByLibrary.simpleMessage("停止"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("正在停止"),
    "storeFix": MessageLookupByLibrary.simpleMessage("商店修復"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "修復 Google Play 商店下載異常",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage("嚴格路由"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage("使用 TUN 嚴格路由模式"),
    "style": MessageLookupByLibrary.simpleMessage("風格"),
    "subRule": MessageLookupByLibrary.simpleMessage("子規則"),
    "submit": MessageLookupByLibrary.simpleMessage("提交"),
    "subscriptionWebsite": MessageLookupByLibrary.simpleMessage("訂閱網站"),
    "subscriptionWebsiteFromSubscription": MessageLookupByLibrary.simpleMessage(
      "來自訂閱",
    ),
    "subscriptionWebsiteHelp": MessageLookupByLibrary.simpleMessage(
      "將在系統瀏覽器開啟，Fluxora 不會讀取網頁內容。",
    ),
    "subscriptionWebsiteInvalid": MessageLookupByLibrary.simpleMessage(
      "請輸入有效的 http/https 連結",
    ),
    "subscriptionWebsiteLabel": MessageLookupByLibrary.simpleMessage(
      "顯示名稱（選填）",
    ),
    "subscriptionWebsiteLabelHint": MessageLookupByLibrary.simpleMessage(
      "官網 / 續費",
    ),
    "subscriptionWebsiteManual": MessageLookupByLibrary.simpleMessage("手動設定"),
    "subscriptionWebsiteOpenFailed": MessageLookupByLibrary.simpleMessage(
      "無法開啟瀏覽器",
    ),
    "subscriptionWebsiteSuggested": MessageLookupByLibrary.simpleMessage(
      "使用訂閱網域",
    ),
    "subscriptionWebsiteTrustDesc": MessageLookupByLibrary.simpleMessage(
      "此連結由訂閱提供，請確認網域後再開啟。",
    ),
    "subscriptionWebsiteTrustRemember": MessageLookupByLibrary.simpleMessage(
      "不再詢問此網站",
    ),
    "subscriptionWebsiteTrustTitle": MessageLookupByLibrary.simpleMessage(
      "開啟訂閱網站？",
    ),
    "subscriptionWebsiteUrl": MessageLookupByLibrary.simpleMessage("快捷連結"),
    "success": MessageLookupByLibrary.simpleMessage("成功"),
    "switchCard": MessageLookupByLibrary.simpleMessage("切換卡片"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("開關"),
    "switchProfileFailed": MessageLookupByLibrary.simpleMessage("切換訂閱失敗"),
    "switchProxy": MessageLookupByLibrary.simpleMessage("切換"),
    "switchToDomesticIp": MessageLookupByLibrary.simpleMessage("獲取國內 IP"),
    "sync": MessageLookupByLibrary.simpleMessage("同步"),
    "syncAll": MessageLookupByLibrary.simpleMessage("全部同步"),
    "syncAllSucceeded": m109,
    "syncCompletedWithSkips": MessageLookupByLibrary.simpleMessage(
      "同步已完成，部分訂閱已略過",
    ),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage("同步動畫到其他頁面"),
    "syncFailed": MessageLookupByLibrary.simpleMessage("同步失敗"),
    "syncIssueAuth": MessageLookupByLibrary.simpleMessage("伺服器拒絕驗證或權限不足"),
    "syncIssueFormat": MessageLookupByLibrary.simpleMessage("訂閱回應或設定無效"),
    "syncIssueIo": MessageLookupByLibrary.simpleMessage("無法讀取或寫入檔案"),
    "syncIssueNetwork": MessageLookupByLibrary.simpleMessage("連線失敗"),
    "syncIssueRateLimited": MessageLookupByLibrary.simpleMessage("已達伺服器請求頻率限制"),
    "syncIssueServer": MessageLookupByLibrary.simpleMessage("伺服器錯誤"),
    "syncIssueTimeout": MessageLookupByLibrary.simpleMessage("請求逾時"),
    "syncIssueTls": MessageLookupByLibrary.simpleMessage("TLS 或憑證錯誤"),
    "syncIssueUnknown": MessageLookupByLibrary.simpleMessage("無法同步此訂閱"),
    "syncItemLabel": m110,
    "syncNotApplied": MessageLookupByLibrary.simpleMessage(
      "更新訂閱檔案不代表目前執行中的設定已生效。",
    ),
    "syncNothingToUpdate": MessageLookupByLibrary.simpleMessage("沒有需要更新的訂閱"),
    "syncProgress": m111,
    "syncProgressTitle": MessageLookupByLibrary.simpleMessage("正在同步訂閱"),
    "syncResultTitle": MessageLookupByLibrary.simpleMessage("訂閱同步"),
    "syncRetryFailed": MessageLookupByLibrary.simpleMessage("僅重試失敗項目"),
    "syncSensitiveLabel": MessageLookupByLibrary.simpleMessage("私密訂閱"),
    "syncShared": MessageLookupByLibrary.simpleMessage("共用同步工作"),
    "syncSkippedBusy": MessageLookupByLibrary.simpleMessage("其他更新正在進行，暫無可用結果"),
    "syncSkippedLocal": MessageLookupByLibrary.simpleMessage("本機設定，無需遠端更新"),
    "syncSourceChanged": MessageLookupByLibrary.simpleMessage(
      "訂閱來源已變更，請重新發起同步",
    ),
    "syncSourceRemoved": MessageLookupByLibrary.simpleMessage("訂閱已刪除"),
    "syncSummary": m112,
    "syncUpdated": MessageLookupByLibrary.simpleMessage("訂閱檔案已更新"),
    "system": MessageLookupByLibrary.simpleMessage("系統"),
    "systemApp": MessageLookupByLibrary.simpleMessage("系統應用程式"),
    "systemDns": MessageLookupByLibrary.simpleMessage("系統 DNS"),
    "systemFont": MessageLookupByLibrary.simpleMessage("系統字體"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("系統代理"),
    "systemProxyActualOff": MessageLookupByLibrary.simpleMessage("系統實際代理已關閉"),
    "systemProxyActualOn": MessageLookupByLibrary.simpleMessage("系統實際代理已開啟"),
    "systemProxyActualStatus": MessageLookupByLibrary.simpleMessage("系統實際狀態"),
    "systemProxyChecking": MessageLookupByLibrary.simpleMessage("正在偵測系統實際狀態…"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage("設定系統代理"),
    "systemProxyMismatchOff": MessageLookupByLibrary.simpleMessage(
      "系統代理仍處於開啟狀態",
    ),
    "systemProxyMismatchOn": MessageLookupByLibrary.simpleMessage(
      "設定已請求開啟，但系統實際代理未開啟",
    ),
    "systemProxyUnknown": MessageLookupByLibrary.simpleMessage("無法確認系統代理狀態"),
    "systemProxyUnsupported": MessageLookupByLibrary.simpleMessage(
      "目前平台不支援系統代理狀態偵測",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("分頁"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP 並發"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage("開啟後允許 TCP 併發連接"),
    "telegramChannel": MessageLookupByLibrary.simpleMessage("Telegram 頻道"),
    "telegramGroup": MessageLookupByLibrary.simpleMessage("Telegram 群組"),
    "testAll": MessageLookupByLibrary.simpleMessage("全部測速"),
    "testCurrentProxy": MessageLookupByLibrary.simpleMessage("測試可用性"),
    "testUrl": MessageLookupByLibrary.simpleMessage("測試連結"),
    "testing": MessageLookupByLibrary.simpleMessage("檢測中"),
    "testingHealth": MessageLookupByLibrary.simpleMessage("正在檢測..."),
    "textScale": MessageLookupByLibrary.simpleMessage("文字縮放"),
    "theme": MessageLookupByLibrary.simpleMessage("主題"),
    "themeColor": MessageLookupByLibrary.simpleMessage("主題色彩"),
    "themeDesc": MessageLookupByLibrary.simpleMessage("設定主題色彩及圖示"),
    "themeMode": MessageLookupByLibrary.simpleMessage("主題模式"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("靈珠躍動"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("三列"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("三星舒合"),
    "tight": MessageLookupByLibrary.simpleMessage("緊湊"),
    "time": MessageLookupByLibrary.simpleMessage("時間"),
    "timeoutLabel": MessageLookupByLibrary.simpleMessage("逾時"),
    "tip": MessageLookupByLibrary.simpleMessage("提示"),
    "titleColor": MessageLookupByLibrary.simpleMessage("標題顏色"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage("太長了，最多支援 20 個字元"),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage("TLS 連接埠嗅探"),
    "toggle": MessageLookupByLibrary.simpleMessage("切換"),
    "tolerateRuleProviderErrors": MessageLookupByLibrary.simpleMessage(
      "忽略規則集載入失敗",
    ),
    "tolerateRuleProviderErrorsDesc": MessageLookupByLibrary.simpleMessage(
      "部分規則集下載失敗時仍套用設定。關閉後，任何規則集失敗都會導致整份設定被拒絕",
    ),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("調性點綴"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("最多允許 5 個規則"),
    "tools": MessageLookupByLibrary.simpleMessage("更多"),
    "topologyClient": MessageLookupByLibrary.simpleMessage("本機用戶端"),
    "topologyHop": MessageLookupByLibrary.simpleMessage("前置跳板"),
    "topologyLanding": MessageLookupByLibrary.simpleMessage("住宅落地"),
    "topologyRelay": MessageLookupByLibrary.simpleMessage("中轉節點"),
    "topologyTarget": MessageLookupByLibrary.simpleMessage("目標服務"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("傳輸總量"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy 連接埠"),
    "trafficIdentityHint": MessageLookupByLibrary.simpleMessage(
      "僅統計已記錄的應用流量。缺少程序資訊的歷史流量無法補歸屬。設定影響新連線。",
    ),
    "trafficKnownBytes": MessageLookupByLibrary.simpleMessage("已識別"),
    "trafficScopeLedger": MessageLookupByLibrary.simpleMessage(
      "範圍為已記錄的應用連線，含直連。「僅統計代理」使用另一組計數。",
    ),
    "trafficSinceStart": MessageLookupByLibrary.simpleMessage("本次執行累計"),
    "trafficUnknownBytes": MessageLookupByLibrary.simpleMessage("未識別"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("流量統計"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage("托盤點擊行為"),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("托盤增強"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "在系統托盤區菜單中控制代理組",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage("托盤反轉"),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "針對目前托盤圖示顏色取反設定",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage("請嘗試手動重新整理"),
    "tun": MessageLookupByLibrary.simpleMessage("虛擬網卡"),
    "tunActualOff": MessageLookupByLibrary.simpleMessage("系統實際 TUN 未啟用"),
    "tunActualOn": MessageLookupByLibrary.simpleMessage("系統實際 TUN 已啟用"),
    "tunActualStatus": MessageLookupByLibrary.simpleMessage("TUN 實際狀態"),
    "tunChecking": MessageLookupByLibrary.simpleMessage("正在偵測 TUN 實際狀態…"),
    "tunDesc": MessageLookupByLibrary.simpleMessage("使用 TUN 接管設備流量"),
    "tunDnsMode": MessageLookupByLibrary.simpleMessage("系統 DNS 模式"),
    "tunDnsModeDefault": MessageLookupByLibrary.simpleMessage("跟隨內核預設"),
    "tunDnsModeDesc": MessageLookupByLibrary.simpleMessage(
      "TUN 模式下內核如何設定系統 DNS。",
    ),
    "tunDnsModeDisabled": MessageLookupByLibrary.simpleMessage("不修改系統 DNS"),
    "tunDnsModeHijack": MessageLookupByLibrary.simpleMessage("額外攔截送往其他網卡的 DNS"),
    "tunDnsModeNative": MessageLookupByLibrary.simpleMessage(
      "將 TUN 位址設為系統 DNS",
    ),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "啟用 TUN 虛擬網卡功能需要管理員或 Root 權限",
    ),
    "tunMismatchOff": MessageLookupByLibrary.simpleMessage("TUN 仍處於啟用狀態"),
    "tunMismatchOn": MessageLookupByLibrary.simpleMessage(
      "設定已請求開啟，但系統實際 TUN 未啟用",
    ),
    "tunUnknown": MessageLookupByLibrary.simpleMessage("無法確認 TUN 實際狀態"),
    "tunUnsupported": MessageLookupByLibrary.simpleMessage(
      "目前平台不提供 TUN 實際狀態偵測",
    ),
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage("TUN 虛擬網卡位址"),
    "tunnel": MessageLookupByLibrary.simpleMessage("通道"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage("監聽地址"),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "例如: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage("使用流量轉發隧道"),
    "tunnelList": MessageLookupByLibrary.simpleMessage("轉發清單"),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("網路協定"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage("例如: tcp, udp"),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("代理名稱"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage("例如: proxy (可選)"),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("目標地址"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "例如: 114.114.114.114:53",
    ),
    "tvConfigName": MessageLookupByLibrary.simpleMessage("設定名稱（選填）"),
    "tvInvalidRequest": MessageLookupByLibrary.simpleMessage("無法處理此要求。"),
    "tvLocalFile": MessageLookupByLibrary.simpleMessage("本機設定檔"),
    "tvNameHint": MessageLookupByLibrary.simpleMessage("未填寫則自動辨識"),
    "tvNeedUrl": MessageLookupByLibrary.simpleMessage("請先輸入訂閱連結"),
    "tvPairConfirm": MessageLookupByLibrary.simpleMessage(
      "僅在確認由自己的手機傳送後匯入此設定檔。",
    ),
    "tvPairInstructions": MessageLookupByLibrary.simpleMessage(
      "用手機開啟 Fluxora → 新增設定檔 → 掃描。QR 碼僅可使用一次，2 分鐘內有效。",
    ),
    "tvPairLimits": MessageLookupByLibrary.simpleMessage(
      "可傳送 HTTPS 連結或不超過 1 MiB 的 YAML 設定檔。請只掃描自己電視上的 QR 碼。",
    ),
    "tvPairNotConfirmed": MessageLookupByLibrary.simpleMessage(
      "未收到電視匯入確認，請先檢查電視再重試。",
    ),
    "tvPairSending": MessageLookupByLibrary.simpleMessage("請在電視上確認匯入。"),
    "tvPickFile": MessageLookupByLibrary.simpleMessage("點擊選擇 .yaml / .yml 設定檔"),
    "tvPushConfig": MessageLookupByLibrary.simpleMessage("🚀 推送設定檔"),
    "tvPushConnectFailed": MessageLookupByLibrary.simpleMessage(
      "❌ 推送失敗，無法連線到電視：",
    ),
    "tvPushDoneAuto": MessageLookupByLibrary.simpleMessage(
      "✅ 已成功推送至電視！電視端正在自動匯入設定...",
    ),
    "tvPushDoneFile": MessageLookupByLibrary.simpleMessage("✅ 設定檔已成功推送至電視！"),
    "tvPushFailed": MessageLookupByLibrary.simpleMessage("❌ 推送失敗："),
    "tvPushSubtitle": MessageLookupByLibrary.simpleMessage("傳送設定至 Android TV"),
    "tvPushTitle": MessageLookupByLibrary.simpleMessage("Fluxora 設定推送"),
    "tvPushToTv": MessageLookupByLibrary.simpleMessage("🚀 推送至電視"),
    "tvPushing": MessageLookupByLibrary.simpleMessage("正在推送..."),
    "tvReadFailed": MessageLookupByLibrary.simpleMessage("❌ 讀取檔案失敗"),
    "tvReadingPushing": MessageLookupByLibrary.simpleMessage("正在讀取與推送..."),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage("也可在手機瀏覽器中直接輸入："),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "未檢測到可用的局域網，請檢查 Wi-Fi",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "確保手機與 TV 連接在同一 Wi-Fi 局域網",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage("使用支援的相機或瀏覽器以掃描二維碼"),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage("在網頁中粘貼訂閱連結或上傳設定檔並推送"),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage("設定檔推送成功，正在導入..."),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage("等待手機推送設定檔中..."),
    "tvSubscriptionUrl": MessageLookupByLibrary.simpleMessage("訂閱連結"),
    "tvSubscriptionUrlLabel": MessageLookupByLibrary.simpleMessage(
      "訂閱連結 (URL)",
    ),
    "tvUrlHint": MessageLookupByLibrary.simpleMessage(
      "在此貼上 Clash Meta 訂閱連結 (https://...)",
    ),
    "twoColumns": MessageLookupByLibrary.simpleMessage("兩列"),
    "udpForwarding": MessageLookupByLibrary.simpleMessage("UDP 轉發"),
    "udpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "若住宅 IP 不支援 UDP 導致異常，可關閉此項",
    ),
    "uiAConfigCouldNotBeParsedAReliable": MessageLookupByLibrary.simpleMessage(
      "設定無法解析，無法計算可靠的差異。",
    ),
    "uiAISearch": MessageLookupByLibrary.simpleMessage("AI 搜尋"),
    "uiASetWithThisNameAlreadyExists": MessageLookupByLibrary.simpleMessage(
      "已有同名圖示集，請先移除舊圖示集",
    ),
    "uiAddHomeScreenShortcut": MessageLookupByLibrary.simpleMessage("新增主畫面捷徑"),
    "uiAdvancedCapabilities": MessageLookupByLibrary.simpleMessage("進階功能"),
    "uiAggregateSourceUnreadable": MessageLookupByLibrary.simpleMessage(
      "無法讀取此來源訂閱",
    ),
    "uiAliasTarget": MessageLookupByLibrary.simpleMessage("別名目標"),
    "uiAllSources": MessageLookupByLibrary.simpleMessage("所有來源"),
    "uiAllTypes": MessageLookupByLibrary.simpleMessage("所有類型"),
    "uiAndroidPrivateDNS": MessageLookupByLibrary.simpleMessage(
      "Android 私人 DNS",
    ),
    "uiAndroidServiceInitFailed": MessageLookupByLibrary.simpleMessage(
      "Android VPN 服務未能完成初始化。",
    ),
    "uiAndroidServiceUnavailable": MessageLookupByLibrary.simpleMessage(
      "Android VPN 服務無法使用。請重新連線後再試。",
    ),
    "uiAndroidVpnScopeUnknown": MessageLookupByLibrary.simpleMessage(
      "此流量記錄未提供 Android 套件身分，因此無法確認該應用程式是否納入 VPN 接管範圍。",
    ),
    "uiAnswers": m113,
    "uiAnyProtocol": MessageLookupByLibrary.simpleMessage("不限通訊協定"),
    "uiAppAttributionThisPeriod": MessageLookupByLibrary.simpleMessage(
      "本期應用程式識別率",
    ),
    "uiAppIcons": MessageLookupByLibrary.simpleMessage("應用程式圖示"),
    "uiAppIdentitySuppliedByCoreCurrentInstallationIs":
        MessageLookupByLibrary.simpleMessage("應用程式身分由 Core 提供；目前安裝狀態未經核實。"),
    "uiAppInformation": MessageLookupByLibrary.simpleMessage("應用程式資訊"),
    "uiAppQueriesUseThisProviderWithoutFallbackOnly": m114,
    "uiAppRanking": MessageLookupByLibrary.simpleMessage("應用程式流量排行"),
    "uiAppUsage": MessageLookupByLibrary.simpleMessage("應用程式流量"),
    "uiAppearanceControls": MessageLookupByLibrary.simpleMessage("外觀與操作"),
    "uiAppearancePreview": MessageLookupByLibrary.simpleMessage("外觀預覽"),
    "uiApplicationData": MessageLookupByLibrary.simpleMessage("應用程式與資料"),
    "uiApplicationIdentityUnavailable": MessageLookupByLibrary.simpleMessage(
      "無法確認應用程式身分",
    ),
    "uiApplicationNetworkActivity": MessageLookupByLibrary.simpleMessage(
      "應用程式網路活動",
    ),
    "uiApplicationNumber": m115,
    "uiApplicationSource": MessageLookupByLibrary.simpleMessage("應用程式 / 來源"),
    "uiApplyChangesTheLauncherIconYourLauncherMay":
        MessageLookupByLibrary.simpleMessage("套用後會更換桌面圖示，啟動器可能稍後才會更新。"),
    "uiApplyIcon": MessageLookupByLibrary.simpleMessage("套用圖示"),
    "uiApplyingConfiguration": MessageLookupByLibrary.simpleMessage("正在套用設定"),
    "uiAutoHideNavigationBar": MessageLookupByLibrary.simpleMessage("自動隱藏導覽列"),
    "uiAutomaticLockCurrentNode": MessageLookupByLibrary.simpleMessage(
      "自動選擇 · 鎖定目前節點",
    ),
    "uiAutomaticallySelected": MessageLookupByLibrary.simpleMessage("自動選中"),
    "uiAvailable": MessageLookupByLibrary.simpleMessage("可用"),
    "uiAvailableRecords": MessageLookupByLibrary.simpleMessage("可用記錄"),
    "uiBackToRanking": MessageLookupByLibrary.simpleMessage("返回排行榜"),
    "uiBackgroundBlur": MessageLookupByLibrary.simpleMessage("背景模糊"),
    "uiBackgroundLensingAndEdgeDepth": MessageLookupByLibrary.simpleMessage(
      "調整背景折射與邊緣深度",
    ),
    "uiBackgroundShade": MessageLookupByLibrary.simpleMessage("背景遮罩"),
    "uiBackupContents": MessageLookupByLibrary.simpleMessage("備份內容"),
    "uiBackupsContainSubscriptionCredentialsPasswordsAndScriptsKeep":
        MessageLookupByLibrary.simpleMessage(
          "備份包含訂閱憑證、密碼和指令碼。請妥善保密；密碼遺失後無法復原。",
        ),
    "uiBlurTintAndHighlights": MessageLookupByLibrary.simpleMessage(
      "調整模糊、色調與高光",
    ),
    "uiBrandIdentity": MessageLookupByLibrary.simpleMessage("品牌識別"),
    "uiBudgetMayNotReachThisCycle": MessageLookupByLibrary.simpleMessage(
      "按目前速度估算，本週期可能不會達到預算。",
    ),
    "uiBudgetRemaining": MessageLookupByLibrary.simpleMessage("預算剩餘"),
    "uiBuiltInIconSets": MessageLookupByLibrary.simpleMessage("內建圖示集"),
    "uiBuiltInServices": MessageLookupByLibrary.simpleMessage("內建服務"),
    "uiCache": MessageLookupByLibrary.simpleMessage("快取"),
    "uiCache2": m116,
    "uiCacheLifetimeUnavailable": MessageLookupByLibrary.simpleMessage(
      "快取期限未提供",
    ),
    "uiCached": MessageLookupByLibrary.simpleMessage("已快取"),
    "uiCameraError": MessageLookupByLibrary.simpleMessage("相機錯誤"),
    "uiCameraUnavailable": MessageLookupByLibrary.simpleMessage("無法初始化相機。"),
    "uiCancelled": MessageLookupByLibrary.simpleMessage("已取消"),
    "uiCandidate": MessageLookupByLibrary.simpleMessage("候選"),
    "uiCannotReadSavedConfiguration": MessageLookupByLibrary.simpleMessage(
      "無法讀取已儲存的設定",
    ),
    "uiCardOpacity": MessageLookupByLibrary.simpleMessage("卡片不透明度"),
    "uiCardPreview": MessageLookupByLibrary.simpleMessage("卡片預覽"),
    "uiCategory": MessageLookupByLibrary.simpleMessage("分類"),
    "uiChainDefault204": MessageLookupByLibrary.simpleMessage("預設 204 位址"),
    "uiChainExitSource": m117,
    "uiChainFailedHop": MessageLookupByLibrary.simpleMessage("失敗的節點"),
    "uiChainIpUnavailable": MessageLookupByLibrary.simpleMessage("未取得"),
    "uiChainLandingHelp": MessageLookupByLibrary.simpleMessage(
      "• 落地節點：經由跳板中繼後發起網路連線的出口節點，向目標端呈現此出口節點的網路特徵。",
    ),
    "uiChainLandingList": MessageLookupByLibrary.simpleMessage("落地節點清單"),
    "uiChainLatencySummary": m118,
    "uiChainParsedNodes": m119,
    "uiChainProbeTarget": MessageLookupByLibrary.simpleMessage("檢測目標"),
    "uiChainSegmentFailed": m120,
    "uiChainStartHealthCheck": m121,
    "uiChainThreeHopMode": MessageLookupByLibrary.simpleMessage("三跳模式"),
    "uiChainTwoHopMode": MessageLookupByLibrary.simpleMessage("兩跳模式"),
    "uiChangeGroupIcon": MessageLookupByLibrary.simpleMessage("變更群組圖示"),
    "uiChangeImage": MessageLookupByLibrary.simpleMessage("更換圖片"),
    "uiChanges": m122,
    "uiChanges2": MessageLookupByLibrary.simpleMessage("差異"),
    "uiCheckThatTheFileExistsIsReadableAnd":
        MessageLookupByLibrary.simpleMessage("請確認檔案存在、可讀取且大小不超過 16 MiB。"),
    "uiCheckedWhenThisTrafficPageRefreshesInThe":
        MessageLookupByLibrary.simpleMessage(
          "在流量頁面於前景重新整理時檢查，提醒會顯示在應用程式內。在背景、螢幕關閉或系統通知無法使用時，不保證及時提醒。記錄不完整時不會發送額度警告。",
        ),
    "uiCheckingConnection": MessageLookupByLibrary.simpleMessage("正在檢查連線…"),
    "uiChooseImage": MessageLookupByLibrary.simpleMessage("選擇圖片"),
    "uiClarity": MessageLookupByLibrary.simpleMessage("通透度"),
    "uiClassic": MessageLookupByLibrary.simpleMessage("經典"),
    "uiClearAppRecords": MessageLookupByLibrary.simpleMessage("清除應用程式記錄"),
    "uiClearCustomIcons": MessageLookupByLibrary.simpleMessage("清空自訂圖示"),
    "uiClearSearch": MessageLookupByLibrary.simpleMessage("清除搜尋"),
    "uiClearThisApp": MessageLookupByLibrary.simpleMessage("清除此應用程式的記錄"),
    "uiClearTrafficHistory": MessageLookupByLibrary.simpleMessage("清空流量歷史記錄"),
    "uiClearsDayWeekMonthAndAllTimeHistory":
        MessageLookupByLibrary.simpleMessage(
          "清空日、週、月及累計歷史記錄。本次計數、應用程式記錄與連線保持不變。",
        ),
    "uiClearsReminderSettingsAndDeliveryMarkersAndTurns":
        MessageLookupByLibrary.simpleMessage("清除提醒設定與傳送記錄，並關閉提醒。流量歷史記錄將保留。"),
    "uiCloseConnection": MessageLookupByLibrary.simpleMessage("關閉此連線"),
    "uiCloseTestContinues": MessageLookupByLibrary.simpleMessage("關閉面板，測速繼續"),
    "uiClosed": MessageLookupByLibrary.simpleMessage("已結束"),
    "uiCollapseNavigation": MessageLookupByLibrary.simpleMessage("收合導覽"),
    "uiColourStudio": MessageLookupByLibrary.simpleMessage("配色工作台"),
    "uiComparisonUnavailable": MessageLookupByLibrary.simpleMessage("暫時無法比較"),
    "uiCompatibleLensOnThisDevice": MessageLookupByLibrary.simpleMessage(
      "此裝置使用相容透鏡效果",
    ),
    "uiCompleteRecordsObservedTrafficOnly":
        MessageLookupByLibrary.simpleMessage("完整記錄：僅包含已觀察到的流量"),
    "uiCompleteWithinTheIncludedScope": MessageLookupByLibrary.simpleMessage(
      "所含範圍內可完整還原",
    ),
    "uiConfigBuiltinNameAdvice": MessageLookupByLibrary.simpleMessage(
      "使用不同名稱，避免引用產生歧義。",
    ),
    "uiConfigBuiltinNameMessage": MessageLookupByLibrary.simpleMessage(
      "名稱與內建策略重疊。",
    ),
    "uiConfigDnsEnableTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "使用不帶引號的 true 或 false。",
    ),
    "uiConfigDnsEnableTypeMessage": MessageLookupByLibrary.simpleMessage(
      "DNS 開關必須是布林值。",
    ),
    "uiConfigDnsListEntryAdvice": MessageLookupByLibrary.simpleMessage(
      "檢查每個解析器位址或篩選項目。",
    ),
    "uiConfigDnsListEntryMessage": MessageLookupByLibrary.simpleMessage(
      "DNS 清單成員必須是非空文字。",
    ),
    "uiConfigDnsNameserverEmptyAdvice": MessageLookupByLibrary.simpleMessage(
      "套用前檢查 DNS 覆寫與 Core 預設行為。",
    ),
    "uiConfigDnsNameserverEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "DNS 已啟用，但未明確指定解析器。",
    ),
    "uiConfigDuplicateNameAdvice": MessageLookupByLibrary.simpleMessage(
      "使用唯一名稱，並同步更新引用。",
    ),
    "uiConfigDuplicateNameAt": m123,
    "uiConfigDuplicateNameMessage": MessageLookupByLibrary.simpleMessage(
      "節點或群組的名稱重複。",
    ),
    "uiConfigDynamicMembersAdvice": MessageLookupByLibrary.simpleMessage(
      "明確套用設定後，檢查實際成員。",
    ),
    "uiConfigDynamicMembersMessage": MessageLookupByLibrary.simpleMessage(
      "最終成員取決於執行時展開與篩選。",
    ),
    "uiConfigEffectiveConfigPartialAdvice":
        MessageLookupByLibrary.simpleMessage("另外確認這些設定；這不是最終 Core 設定。"),
    "uiConfigEffectiveConfigPartialMessage":
        MessageLookupByLibrary.simpleMessage("候選不包含執行時、彙總或平台修補。"),
    "uiConfigEmptyConfigAdvice": MessageLookupByLibrary.simpleMessage(
      "套用前確認這是預期狀態。",
    ),
    "uiConfigEmptyConfigMessage": MessageLookupByLibrary.simpleMessage(
      "設定內容為空。",
    ),
    "uiConfigEmptyGroupAdvice": MessageLookupByLibrary.simpleMessage(
      "加入節點、群組或 Provider。",
    ),
    "uiConfigEmptyGroupMessage": MessageLookupByLibrary.simpleMessage(
      "代理群組沒有成員來源。",
    ),
    "uiConfigEncryptedInputAdvice": MessageLookupByLibrary.simpleMessage(
      "備份時保留解密金鑰；結構檢查需要解密後的候選設定。",
    ),
    "uiConfigEncryptedInputMessage": MessageLookupByLibrary.simpleMessage(
      "設定已加密，本次未解密檢查。",
    ),
    "uiConfigEntryMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "填寫名稱、類型及對應設定。",
    ),
    "uiConfigEntryMappingMessage": MessageLookupByLibrary.simpleMessage(
      "項目必須是對應表。",
    ),
    "uiConfigGroupTypeUnknownAdvice": MessageLookupByLibrary.simpleMessage(
      "確認目前的 Core 支援此類型。",
    ),
    "uiConfigGroupTypeUnknownMessage": MessageLookupByLibrary.simpleMessage(
      "本機檢查尚不支援此代理群組類型。",
    ),
    "uiConfigInputLimitAdvice": MessageLookupByLibrary.simpleMessage(
      "分割或縮小設定後再檢查。",
    ),
    "uiConfigInputLimitMessage": MessageLookupByLibrary.simpleMessage(
      "設定超過 16 MiB 檢查上限。",
    ),
    "uiConfigIssuePosition": m124,
    "uiConfigLanWithoutAuthAdvice": MessageLookupByLibrary.simpleMessage(
      "檢查監聽位址及驗證設定。",
    ),
    "uiConfigLanWithoutAuthMessage": MessageLookupByLibrary.simpleMessage(
      "允許區域網路連線，但未設定代理驗證。",
    ),
    "uiConfigListTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "改為 YAML 清單，或移除選填欄位。",
    ),
    "uiConfigListTypeMessage": MessageLookupByLibrary.simpleMessage(
      "此欄位必須是清單。",
    ),
    "uiConfigMappingTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "使用具備名稱及設定的項目。",
    ),
    "uiConfigMappingTypeMessage": MessageLookupByLibrary.simpleMessage(
      "此欄位必須是對應表。",
    ),
    "uiConfigMissingProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "補上 Provider 定義或移除此引用。",
    ),
    "uiConfigMissingProviderMessage": MessageLookupByLibrary.simpleMessage(
      "引用的代理 Provider 未定義。",
    ),
    "uiConfigMissingReferenceAdvice": MessageLookupByLibrary.simpleMessage(
      "檢查名稱拼字或補上目標。",
    ),
    "uiConfigMissingReferenceMessage": MessageLookupByLibrary.simpleMessage(
      "找不到引用的節點或群組。",
    ),
    "uiConfigMissingRuleProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "補上 Provider 定義或修正引用。",
    ),
    "uiConfigMissingRuleProviderMessage": MessageLookupByLibrary.simpleMessage(
      "引用的規則 Provider 未定義。",
    ),
    "uiConfigMissingSubRuleAdvice": MessageLookupByLibrary.simpleMessage(
      "補上子規則或修正引用。",
    ),
    "uiConfigMissingSubRuleMessage": MessageLookupByLibrary.simpleMessage(
      "引用的子規則未定義。",
    ),
    "uiConfigPortRangeAdvice": MessageLookupByLibrary.simpleMessage("填寫有效連接埠。"),
    "uiConfigPortRangeMessage": MessageLookupByLibrary.simpleMessage(
      "連接埠必須是 1 到 65535 的整數。",
    ),
    "uiConfigProviderMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "填寫類型及來源。",
    ),
    "uiConfigProviderMappingMessage": MessageLookupByLibrary.simpleMessage(
      "Provider 必須是對應表。",
    ),
    "uiConfigProviderReferenceUnknownAdvice":
        MessageLookupByLibrary.simpleMessage("檢查名稱與 Provider 內容，目前無法判定失效。"),
    "uiConfigProviderReferenceUnknownMessage":
        MessageLookupByLibrary.simpleMessage("本機沒有此目標，它可能來自 Provider。"),
    "uiConfigProviderUnloadedAdvice": MessageLookupByLibrary.simpleMessage(
      "另外檢查 Provider 內容；本次檢查不會下載它。",
    ),
    "uiConfigProviderUnloadedMessage": MessageLookupByLibrary.simpleMessage(
      "未載入 Provider 內容，執行時的節點未知。",
    ),
    "uiConfigReferenceCycleAdvice": MessageLookupByLibrary.simpleMessage(
      "移除一條引用以中斷循環。",
    ),
    "uiConfigReferenceCycleMessage": MessageLookupByLibrary.simpleMessage(
      "節點、群組或子規則的引用形成循環。",
    ),
    "uiConfigReferenceTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "選擇現有節點、群組或內建策略。",
    ),
    "uiConfigReferenceTypeMessage": MessageLookupByLibrary.simpleMessage(
      "策略引用必須是非空文字。",
    ),
    "uiConfigRelayProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "使用前確認實際鏈路。",
    ),
    "uiConfigRelayProviderMessage": MessageLookupByLibrary.simpleMessage(
      "Provider 更新可能改變鏈式群組的跳數與順序。",
    ),
    "uiConfigRemovedProxyTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "請刪除此節點，或替換為支援的協定；一般 WireGuard 節點仍可使用。",
    ),
    "uiConfigRemovedProxyTypeMessage": MessageLookupByLibrary.simpleMessage(
      "Fluxora 已移除此代理類型。",
    ),
    "uiConfigRequiredTextAdvice": MessageLookupByLibrary.simpleMessage(
      "填寫非空文字。",
    ),
    "uiConfigRequiredTextMessage": MessageLookupByLibrary.simpleMessage(
      "缺少必填文字欄位或內容為空。",
    ),
    "uiConfigReview": MessageLookupByLibrary.simpleMessage("設定檢查與差異"),
    "uiConfigReviewSummary": m125,
    "uiConfigRootMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "在文件根節點使用 YAML 對應表或 JSON 物件。",
    ),
    "uiConfigRootMappingMessage": MessageLookupByLibrary.simpleMessage(
      "設定根節點必須是文字鍵的對應表。",
    ),
    "uiConfigRuleActionUnknownAdvice": MessageLookupByLibrary.simpleMessage(
      "確認 Core 支援；本次未推測其目標。",
    ),
    "uiConfigRuleActionUnknownMessage": MessageLookupByLibrary.simpleMessage(
      "本機解析器無法識別此規則動作。",
    ),
    "uiConfigRuleAliasConflictAdvice": MessageLookupByLibrary.simpleMessage(
      "保留一個 rules 欄位，明確規則來源。",
    ),
    "uiConfigRuleAliasConflictMessage": MessageLookupByLibrary.simpleMessage(
      "新舊規則欄位同時存在。",
    ),
    "uiConfigRuleProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "填寫規則 Provider 的類型、行為及來源。",
    ),
    "uiConfigRuleTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "填寫支援的規則動作、比對內容及目標。",
    ),
    "uiConfigRuleTypeMessage": MessageLookupByLibrary.simpleMessage(
      "規則必須是非空文字。",
    ),
    "uiConfigRuleValueAdvice": MessageLookupByLibrary.simpleMessage(
      "填寫此規則所需的網域、網段、條件或 Provider。",
    ),
    "uiConfigRuleValueMessage": MessageLookupByLibrary.simpleMessage(
      "規則缺少比對內容。",
    ),
    "uiConfigRuntimeNotVerifiedAdvice": MessageLookupByLibrary.simpleMessage(
      "由你明確套用後，再驗證實際 Core 與 Provider 行為。",
    ),
    "uiConfigRuntimeNotVerifiedMessage": MessageLookupByLibrary.simpleMessage(
      "唯讀預檢無法證明執行時成功。",
    ),
    "uiConfigScriptNotExecutedAdvice": MessageLookupByLibrary.simpleMessage(
      "目前候選不完整，指令碼的最終輸出尚未驗證。",
    ),
    "uiConfigScriptNotExecutedMessage": MessageLookupByLibrary.simpleMessage(
      "存在已啟用的指令碼，本次未執行。",
    ),
    "uiConfigScriptReferenceUnknownAdvice":
        MessageLookupByLibrary.simpleMessage("檢查指令碼輸出後再確認引用是否有效。"),
    "uiConfigScriptReferenceUnknownMessage":
        MessageLookupByLibrary.simpleMessage("目標可能由已啟用的指令碼產生，本次未執行指令碼。"),
    "uiConfigSelfReferenceAdvice": MessageLookupByLibrary.simpleMessage(
      "移除自我引用。",
    ),
    "uiConfigSelfReferenceMessage": MessageLookupByLibrary.simpleMessage(
      "策略引用了自身。",
    ),
    "uiConfigSubRuleListAdvice": MessageLookupByLibrary.simpleMessage(
      "將此值改為規則清單。",
    ),
    "uiConfigSubRuleListMessage": MessageLookupByLibrary.simpleMessage(
      "子規則必須包含規則清單。",
    ),
    "uiConfigSyntaxAdvice": MessageLookupByLibrary.simpleMessage(
      "檢查縮排、引號、括號及重複欄位。",
    ),
    "uiConfigSyntaxMessage": MessageLookupByLibrary.simpleMessage(
      "無法解析 YAML 或 JSON 語法。",
    ),
    "uiConfigTlsVerificationDisabledAdvice":
        MessageLookupByLibrary.simpleMessage("伺服器支援時啟用憑證驗證。"),
    "uiConfigTlsVerificationDisabledMessage":
        MessageLookupByLibrary.simpleMessage("TLS 憑證驗證已關閉。"),
    "uiConfigUnsupportedDocumentAdvice": MessageLookupByLibrary.simpleMessage(
      "使用一般對應表、清單及純量，移除循環別名。",
    ),
    "uiConfigUnsupportedDocumentMessage": MessageLookupByLibrary.simpleMessage(
      "設定包含不支援或循環引用的資料。",
    ),
    "uiConfigurationQueued": MessageLookupByLibrary.simpleMessage("等待套用設定"),
    "uiConfirmRestore": MessageLookupByLibrary.simpleMessage("確認還原"),
    "uiConfirmingWritesLocalConfiguration":
        MessageLookupByLibrary.simpleMessage("確認後將寫入本機設定。"),
    "uiConnectOverThisNetworkWithoutAProxyHop":
        MessageLookupByLibrary.simpleMessage("透過目前網路連線，無須經過代理跳板"),
    "uiConnectionActiveStatus": MessageLookupByLibrary.simpleMessage("作用中"),
    "uiConnectionBasics": MessageLookupByLibrary.simpleMessage("基本連線設定"),
    "uiConnectionClosed": MessageLookupByLibrary.simpleMessage("連線已關閉"),
    "uiConnectionPath": MessageLookupByLibrary.simpleMessage("連線路徑"),
    "uiConnectionRouting": MessageLookupByLibrary.simpleMessage("連線與路由"),
    "uiConnectionsUnavailable": MessageLookupByLibrary.simpleMessage(
      "暫時無法讀取連線",
    ),
    "uiControllerAccessWasDenied": MessageLookupByLibrary.simpleMessage(
      "控制器拒絕存取（403）。",
    ),
    "uiControllerAuthenticationFailedCheckTheActiveControllerSecret":
        MessageLookupByLibrary.simpleMessage("控制器驗證失敗（401）。請檢查目前控制器密鑰。"),
    "uiControllerAuthenticationFailedReconnectTheServiceAndRetry":
        MessageLookupByLibrary.simpleMessage("本機控制器驗證失敗，請重新連線服務後重試。"),
    "uiCopyAllResults": MessageLookupByLibrary.simpleMessage("複製所有結果"),
    "uiCoreDirectoryUnavailable": MessageLookupByLibrary.simpleMessage(
      "無法準備核心設定目錄。",
    ),
    "uiCoreRouting": MessageLookupByLibrary.simpleMessage("核心路由"),
    "uiCouldNotCopyTryAgain": MessageLookupByLibrary.simpleMessage("無法複製，請重試。"),
    "uiCouldNotImportTheIcon": MessageLookupByLibrary.simpleMessage("無法匯入圖示"),
    "uiCouldNotLoadQureIconSet": MessageLookupByLibrary.simpleMessage(
      "無法載入 Qure 圖示集",
    ),
    "uiCouldNotLoadRulesRetry": MessageLookupByLibrary.simpleMessage(
      "無法載入規則 · 重試",
    ),
    "uiCouldNotReachTheControllerCheckThatThe":
        MessageLookupByLibrary.simpleMessage("無法連線至控制器。請確認核心仍在執行。"),
    "uiCouldNotReadCoreHistoryCheckTheService":
        MessageLookupByLibrary.simpleMessage("無法讀取核心記錄。請檢查服務後重試。"),
    "uiCouldNotRemoveSet": MessageLookupByLibrary.simpleMessage("無法移除圖示集"),
    "uiCouldNotSavePleaseRetry": MessageLookupByLibrary.simpleMessage(
      "無法儲存，請重試。",
    ),
    "uiCouldNotUseTheImageOrSaveSettings": MessageLookupByLibrary.simpleMessage(
      "無法使用這張圖片或儲存設定。請選擇小於 20 MB 的圖片，並檢查可用儲存空間。",
    ),
    "uiCountsTrafficThroughFluxoraIncludingDirectConnectionsThis":
        MessageLookupByLibrary.simpleMessage(
          "僅統計經過 Fluxora 的流量（含直連），不代表裝置總用量、電信業者帳單或訂閱餘額。\n\n應用程式占比以已觀察到的應用程式流量為基準。無法識別的流量歸入「未知來源」，共用身分合併記錄。記錄暫停、意外結束或日期變更可能造成缺漏，顯示為部分記錄。\n\n記錄僅儲存在本機，不儲存存取位址，也不包含在設定備份中。依當地日期歸檔，每日記錄保留 13 個月，每小時記錄保留 45 天；累計總量持續保留。",
        ),
    "uiCoverageAccuracy": MessageLookupByLibrary.simpleMessage("統計範圍與準確性"),
    "uiCreateApplicationRule": MessageLookupByLibrary.simpleMessage(
      "為此應用程式建立規則",
    ),
    "uiCropIcon": MessageLookupByLibrary.simpleMessage("裁切圖示"),
    "uiCsv": MessageLookupByLibrary.simpleMessage("CSV 檔案"),
    "uiCurrentNodeNotInFilter": MessageLookupByLibrary.simpleMessage(
      "目前節點不在篩選結果中。",
    ),
    "uiCurrentNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "目前節點已不存在，請重新選擇。",
    ),
    "uiCurrentPeriod": MessageLookupByLibrary.simpleMessage("目前週期"),
    "uiCurrentProfile": MessageLookupByLibrary.simpleMessage("目前設定檔"),
    "uiCustomIcon": MessageLookupByLibrary.simpleMessage("自訂圖示"),
    "uiDNSIsDisabledInTheCurrentCoreConfiguration":
        MessageLookupByLibrary.simpleMessage("目前的核心設定已停用 DNS。"),
    "uiDNSLookup": MessageLookupByLibrary.simpleMessage("DNS 查詢"),
    "uiDNSOverride": MessageLookupByLibrary.simpleMessage("DNS 覆寫"),
    "uiDNSQuery": MessageLookupByLibrary.simpleMessage("DNS 查詢"),
    "uiDNSRespondedWithNoRecordsOfThisType":
        MessageLookupByLibrary.simpleMessage(
          "DNS 已回應，但沒有此類型的記錄。請嘗試 IPv4、IPv6 或其他記錄類型。",
        ),
    "uiDNSResponseError": MessageLookupByLibrary.simpleMessage("DNS 回應錯誤"),
    "uiDNSServer": MessageLookupByLibrary.simpleMessage("DNS 伺服器"),
    "uiDailyUsage": MessageLookupByLibrary.simpleMessage("每日用量"),
    "uiDay": MessageLookupByLibrary.simpleMessage("日"),
    "uiDaysThisMonth": MessageLookupByLibrary.simpleMessage("本月每日趨勢"),
    "uiDedicatedMonochromeFControlledByTraySettings":
        MessageLookupByLibrary.simpleMessage("專用單色 F，外觀由系統匣設定控制。"),
    "uiDefaultProfile": MessageLookupByLibrary.simpleMessage("預設設定檔"),
    "uiDefaultSize": MessageLookupByLibrary.simpleMessage("預設尺寸"),
    "uiDepth": MessageLookupByLibrary.simpleMessage("景深"),
    "uiDevelopmentPreview": MessageLookupByLibrary.simpleMessage("開發預覽版"),
    "uiDirectWARP": MessageLookupByLibrary.simpleMessage("直連 WARP"),
    "uiDisplayFilters": MessageLookupByLibrary.simpleMessage("顯示與篩選"),
    "uiDisplayIsLimitedTotalChanges": m126,
    "uiDisplayMaterial": MessageLookupByLibrary.simpleMessage("顯示與材質"),
    "uiDownloadShare": MessageLookupByLibrary.simpleMessage("下載占比"),
    "uiDragToPreview": MessageLookupByLibrary.simpleMessage("拖曳以預覽"),
    "uiDuration": MessageLookupByLibrary.simpleMessage("耗時"),
    "uiEDNSOptions": MessageLookupByLibrary.simpleMessage("EDNS 選項"),
    "uiEditorDraft": MessageLookupByLibrary.simpleMessage("編輯器草稿"),
    "uiEnableAppRecording": MessageLookupByLibrary.simpleMessage("啟用應用程式用量記錄"),
    "uiEnableReminder": MessageLookupByLibrary.simpleMessage("啟用提醒"),
    "uiEnableToSeeUsageByApp": MessageLookupByLibrary.simpleMessage(
      "啟用後可查看各應用程式的用量",
    ),
    "uiEnableTrafficStatistics": MessageLookupByLibrary.simpleMessage("啟用流量統計"),
    "uiEnterAPositiveQuotaAStartDayFrom": MessageLookupByLibrary.simpleMessage(
      "請輸入正數額度、1–31 的起算日，並至少選擇一個提醒門檻。",
    ),
    "uiEnterAUDPTCPDoHDoTOrDoQ": MessageLookupByLibrary.simpleMessage(
      "輸入 UDP、TCP、DoH、DoT 或 DoQ 解析器，不得包含憑證、查詢參數或設定片段。",
    ),
    "uiEnterAValidDomainNameIncludingIDNOr":
        MessageLookupByLibrary.simpleMessage("請輸入有效的網域名稱，可包含 IDN 或 Punycode。"),
    "uiEnterAValidHTTPSURL": MessageLookupByLibrary.simpleMessage(
      "請輸入有效的 HTTP(S) 網址",
    ),
    "uiEnterAValidPortOrPortRange": MessageLookupByLibrary.simpleMessage(
      "請輸入有效的連接埠或連接埠範圍",
    ),
    "uiError": MessageLookupByLibrary.simpleMessage("錯誤"),
    "uiErrorAgeKeyGeneration": MessageLookupByLibrary.simpleMessage(
      "無法產生 AGE 金鑰組。",
    ),
    "uiErrorAndroidStopUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Android 未確認 VPN 服務已停止。",
    ),
    "uiErrorBackupAmbiguousEntry": MessageLookupByLibrary.simpleMessage(
      "備份包含含義不明或不受支援的 ZIP 項目。",
    ),
    "uiErrorBackupChecksum": MessageLookupByLibrary.simpleMessage(
      "備份檔案的校驗和檢查失敗。",
    ),
    "uiErrorBackupContentsLimit": MessageLookupByLibrary.simpleMessage(
      "備份內容超過支援的大小限制。",
    ),
    "uiErrorBackupDamaged": MessageLookupByLibrary.simpleMessage("備份已損壞或結構無效。"),
    "uiErrorBackupEmptyOrTooLarge": MessageLookupByLibrary.simpleMessage(
      "備份為空或超過 128 MiB。",
    ),
    "uiErrorBackupEntryCount": MessageLookupByLibrary.simpleMessage(
      "備份包含無效數量的項目。",
    ),
    "uiErrorBackupEntrySize": MessageLookupByLibrary.simpleMessage(
      "備份項目超過宣告的大小。",
    ),
    "uiErrorBackupExpandedLimit": MessageLookupByLibrary.simpleMessage(
      "展開後的備份超過支援的大小限制。",
    ),
    "uiErrorBackupIdentity": m127,
    "uiErrorBackupIncomplete": MessageLookupByLibrary.simpleMessage(
      "備份不完整或包含無效參照。未還原任何內容。",
    ),
    "uiErrorBackupIntegrity": MessageLookupByLibrary.simpleMessage(
      "備份完整性驗證失敗。",
    ),
    "uiErrorBackupInvalidScriptList": MessageLookupByLibrary.simpleMessage(
      "備份中的指令碼清單無效。",
    ),
    "uiErrorBackupInvalidZipEntry": MessageLookupByLibrary.simpleMessage(
      "備份包含無效的 ZIP 項目。",
    ),
    "uiErrorBackupItemLimit": m128,
    "uiErrorBackupLimit": m129,
    "uiErrorBackupManifest": MessageLookupByLibrary.simpleMessage(
      "備份清單與檔案不相符。",
    ),
    "uiErrorBackupMetadata": m130,
    "uiErrorBackupMissingConfig": MessageLookupByLibrary.simpleMessage(
      "備份缺少 config.json。",
    ),
    "uiErrorBackupMultipleProfiles": MessageLookupByLibrary.simpleMessage(
      "某個設定檔有多個內容。",
    ),
    "uiErrorBackupRequiredScript": MessageLookupByLibrary.simpleMessage(
      "缺少必要的指令碼內容。",
    ),
    "uiErrorBackupSettingsObject": MessageLookupByLibrary.simpleMessage(
      "備份設定必須是 JSON 物件。",
    ),
    "uiErrorBackupUnsafePath": MessageLookupByLibrary.simpleMessage(
      "此備份包含不安全的路徑。",
    ),
    "uiErrorBackupUnsupportedFormat": MessageLookupByLibrary.simpleMessage(
      "不支援此備份格式或結構版本。",
    ),
    "uiErrorChangeLauncherIcon": MessageLookupByLibrary.simpleMessage(
      "無法更換啟動器圖示。",
    ),
    "uiErrorCompressedResponse": MessageLookupByLibrary.simpleMessage(
      "壓縮回應無效或不完整。",
    ),
    "uiErrorControllerEndpoint": MessageLookupByLibrary.simpleMessage(
      "本機控制器位址無效，請檢查控制器設定。",
    ),
    "uiErrorCoreConfigNotApplied": MessageLookupByLibrary.simpleMessage(
      "核心設定未套用。",
    ),
    "uiErrorCoreConfigSetup": MessageLookupByLibrary.simpleMessage(
      "核心未確認設定配置。",
    ),
    "uiErrorCoreConfigUpdate": MessageLookupByLibrary.simpleMessage(
      "核心未確認設定更新。",
    ),
    "uiErrorCoreDestroyed": MessageLookupByLibrary.simpleMessage("核心服務已銷毀。"),
    "uiErrorCoreGroupsUnavailable": MessageLookupByLibrary.simpleMessage(
      "核心代理群組無法使用。",
    ),
    "uiErrorCoreInitUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "核心未確認初始化。",
    ),
    "uiErrorCoreListenerStop": MessageLookupByLibrary.simpleMessage(
      "核心未確認接聽器已關閉。",
    ),
    "uiErrorCoreNodeSelection": MessageLookupByLibrary.simpleMessage(
      "核心未確認節點選取。",
    ),
    "uiErrorCoreReadyTimeout": m131,
    "uiErrorCoreStopUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "核心未確認關閉。",
    ),
    "uiErrorCoreSubscriptionRead": MessageLookupByLibrary.simpleMessage(
      "核心未傳回訂閱設定。",
    ),
    "uiErrorCoreSyncUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "核心未確認狀態同步。",
    ),
    "uiErrorCoreTransportDisconnected": MessageLookupByLibrary.simpleMessage(
      "核心傳輸已中斷。",
    ),
    "uiErrorCoreTransportStopping": MessageLookupByLibrary.simpleMessage(
      "核心傳輸正在關閉。",
    ),
    "uiErrorDavAuthentication": MessageLookupByLibrary.simpleMessage(
      "身分驗證失敗。請檢查使用者名稱與密碼。",
    ),
    "uiErrorDavMissingBackup": MessageLookupByLibrary.simpleMessage(
      "伺服器上找不到備份檔案。",
    ),
    "uiErrorDavNetwork": MessageLookupByLibrary.simpleMessage(
      "網路連線失敗。請檢查網際網路連線與 WebDAV 伺服器位址。",
    ),
    "uiErrorDavOperation": m132,
    "uiErrorDavPermission": MessageLookupByLibrary.simpleMessage(
      "存取遭拒。請檢查帳號權限。",
    ),
    "uiErrorDavStorage": MessageLookupByLibrary.simpleMessage(
      "伺服器儲存空間已滿。請釋放 WebDAV 伺服器上的空間。",
    ),
    "uiErrorDavStoreUnconfirmed": m133,
    "uiErrorDavTimeout": MessageLookupByLibrary.simpleMessage(
      "操作逾時。請檢查網路連線，或稍後再試。",
    ),
    "uiErrorDelayEmpty": MessageLookupByLibrary.simpleMessage("核心傳回空白延遲回應。"),
    "uiErrorIconCollectionCount": MessageLookupByLibrary.simpleMessage(
      "最多可匯入 8 個圖示集合。",
    ),
    "uiErrorIconCollectionFormat": MessageLookupByLibrary.simpleMessage(
      "圖示集合需要名稱，以及包含 name 和 url 欄位的 icons 清單。",
    ),
    "uiErrorIconCollectionStorage": MessageLookupByLibrary.simpleMessage(
      "請先解決已儲存的圖示集合錯誤，再匯入其他集合。",
    ),
    "uiErrorIconCollectionTooLarge": MessageLookupByLibrary.simpleMessage(
      "圖示集合不得超過 2 MiB。",
    ),
    "uiErrorIconCollectionTotal": MessageLookupByLibrary.simpleMessage(
      "匯入的圖示集合總大小不能超過 8 MiB。",
    ),
    "uiErrorIconCount": MessageLookupByLibrary.simpleMessage(
      "每個圖示集合必須包含 1 至 10,000 個圖示。",
    ),
    "uiErrorIconEntry": MessageLookupByLibrary.simpleMessage(
      "每個圖示都需要有效名稱和 HTTP(S) 網址。",
    ),
    "uiErrorIconUrl": MessageLookupByLibrary.simpleMessage(
      "請輸入不含內嵌帳號密碼的 HTTP 或 HTTPS 網址。",
    ),
    "uiErrorLauncherIconResponse": MessageLookupByLibrary.simpleMessage(
      "系統傳回的啟動器圖示資訊無效。",
    ),
    "uiErrorLegacyBackupMetadata": MessageLookupByLibrary.simpleMessage(
      "無法讀取舊版備份資料庫中繼資料。",
    ),
    "uiErrorLegacyBackupMissingProfile": MessageLookupByLibrary.simpleMessage(
      "舊版備份缺少必要的設定檔。",
    ),
    "uiErrorMacCoreAuthorization": m134,
    "uiErrorMrsNotCached": m135,
    "uiErrorNodeOverrides": MessageLookupByLibrary.simpleMessage("本機節點覆寫資料無效。"),
    "uiErrorPreviousCoreRunning": MessageLookupByLibrary.simpleMessage(
      "尚未確認上一個核心執行個體已停止。未啟動新的執行個體。",
    ),
    "uiErrorPrivateDnsHostnameInvalid": MessageLookupByLibrary.simpleMessage(
      "Android 私人 DNS 提供的主機名稱無效，請檢查私人 DNS 設定後重試。",
    ),
    "uiErrorPrivateDnsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Android 私人 DNS 無法使用。請重新連線網路並重試，同時保持私人 DNS 開啟。",
    ),
    "uiErrorProfileYaml": MessageLookupByLibrary.simpleMessage(
      "現有設定不是有效的 YAML 設定，未儲存任何節點。",
    ),
    "uiErrorProviderReadTimeout": MessageLookupByLibrary.simpleMessage(
      "讀取提供者節點逾時。",
    ),
    "uiErrorResponseEmpty": MessageLookupByLibrary.simpleMessage("伺服器傳回了空白回應。"),
    "uiErrorResponseTooLarge": MessageLookupByLibrary.simpleMessage(
      "回應內容超過 64 MiB 大小限制。",
    ),
    "uiErrorRestoreFailed": MessageLookupByLibrary.simpleMessage(
      "備份還原失敗。未驗證的技術細節已隱藏。",
    ),
    "uiErrorRestoreIconSettings": MessageLookupByLibrary.simpleMessage(
      "無法還原之前的圖示設定。",
    ),
    "uiErrorRestoreNotDirectory": MessageLookupByLibrary.simpleMessage(
      "還原目的地不是目錄。",
    ),
    "uiErrorRestoreOutsideRoot": MessageLookupByLibrary.simpleMessage(
      "還原路徑超出資料目錄。",
    ),
    "uiErrorRestorePreviewFailed": MessageLookupByLibrary.simpleMessage(
      "無法準備可靠的還原預覽。請檢查備份格式與本機儲存空間。",
    ),
    "uiErrorRestorePreviewStale": MessageLookupByLibrary.simpleMessage(
      "預覽開啟期間設定已變更。請重新預覽備份。",
    ),
    "uiErrorRestoreRedirectedPath": MessageLookupByLibrary.simpleMessage(
      "還原目的地包含重新導向的路徑。",
    ),
    "uiErrorRestoreRollbackIncomplete": MessageLookupByLibrary.simpleMessage(
      "還原失敗且無法完成復原。資料目錄中已保留還原快照。",
    ),
    "uiErrorRestoreRolledBack": MessageLookupByLibrary.simpleMessage(
      "還原失敗，已還原先前的檔案與設定。",
    ),
    "uiErrorRestoreSaveFailed": MessageLookupByLibrary.simpleMessage(
      "無法儲存還原的設定。",
    ),
    "uiErrorRestoreSnapshotLimit": MessageLookupByLibrary.simpleMessage(
      "本機還原快照超過 256 MiB。",
    ),
    "uiErrorRestoreSymbolicLink": MessageLookupByLibrary.simpleMessage(
      "還原目的地包含符號連結。",
    ),
    "uiErrorRollbackSaveFailed": MessageLookupByLibrary.simpleMessage(
      "無法儲存復原狀態。",
    ),
    "uiErrorSaveIconSettings": MessageLookupByLibrary.simpleMessage(
      "無法儲存圖示設定。",
    ),
    "uiErrorSaveNodeOverrides": MessageLookupByLibrary.simpleMessage(
      "無法儲存本機節點覆寫，請重試。",
    ),
    "uiErrorSpeedTestStartService": MessageLookupByLibrary.simpleMessage(
      "請先啟動服務，再執行測速。",
    ),
    "uiErrorSpeedTestUnavailable": MessageLookupByLibrary.simpleMessage(
      "測速無法使用。",
    ),
    "uiErrorUpdateNotificationIcon": MessageLookupByLibrary.simpleMessage(
      "無法更新通知圖示。",
    ),
    "uiErrorWarpProbeTimeout": MessageLookupByLibrary.simpleMessage(
      "WARP 探測逾時。",
    ),
    "uiErrorWarpProbeUnavailable": MessageLookupByLibrary.simpleMessage(
      "WARP 探測無法使用。",
    ),
    "uiErrorsFound": MessageLookupByLibrary.simpleMessage("發現錯誤"),
    "uiEstimatedBudgetReached": MessageLookupByLibrary.simpleMessage(
      "預計達到預算的時間",
    ),
    "uiEstimatedDailyAverage": MessageLookupByLibrary.simpleMessage("預計每日平均用量"),
    "uiEveryday": MessageLookupByLibrary.simpleMessage("日常網路"),
    "uiExactByteDetails": MessageLookupByLibrary.simpleMessage("精確位元組明細"),
    "uiExcludesWARPAccountsHelperCredentialsRuntimeHistoryShared":
        MessageLookupByLibrary.simpleMessage(
          "不含 WARP 帳號、Helper 憑證、執行記錄、共用規則快取、地理資料及系統網路狀態。外部供應來源仍可能需要連網。",
        ),
    "uiExclusionEmptyGroup": m136,
    "uiExpandNavigation": MessageLookupByLibrary.simpleMessage("展開導覽"),
    "uiExportBackup": MessageLookupByLibrary.simpleMessage("匯出備份"),
    "uiExportIncompleteBackup": MessageLookupByLibrary.simpleMessage(
      "匯出不完整的備份",
    ),
    "uiFallbackGroup": MessageLookupByLibrary.simpleMessage("容錯群組"),
    "uiFileIntegrityVerified": MessageLookupByLibrary.simpleMessage(
      "檔案完整性驗證通過",
    ),
    "uiFilterDomains": MessageLookupByLibrary.simpleMessage("篩選網域"),
    "uiFluid": MessageLookupByLibrary.simpleMessage("流暢"),
    "uiFluxoraProxyUsageOnThisDeviceReachedOf": m137,
    "uiFontSize": MessageLookupByLibrary.simpleMessage("字型大小"),
    "uiFormattingOnly": MessageLookupByLibrary.simpleMessage("僅格式變更"),
    "uiFreezeView": MessageLookupByLibrary.simpleMessage("暫停重新整理"),
    "uiFrostStrength": MessageLookupByLibrary.simpleMessage("磨砂強度"),
    "uiFrostedGlass": MessageLookupByLibrary.simpleMessage("磨砂玻璃"),
    "uiGroupsMatchingCurrentDefinitions": MessageLookupByLibrary.simpleMessage(
      "策略群組（符合目前定義）",
    ),
    "uiH": MessageLookupByLibrary.simpleMessage("小時"),
    "uiHTTPSService": MessageLookupByLibrary.simpleMessage("HTTPS 服務"),
    "uiHaveFun": MessageLookupByLibrary.simpleMessage("暢享 Fluxora"),
    "uiHighLatency": MessageLookupByLibrary.simpleMessage("延遲偏高"),
    "uiHistory": MessageLookupByLibrary.simpleMessage("查詢記錄"),
    "uiHistoryIsReadOnlyOfflineConnectTheService":
        MessageLookupByLibrary.simpleMessage("離線時僅能查看歷史記錄。連接服務後即可變更設定。"),
    "uiHit": MessageLookupByLibrary.simpleMessage("命中"),
    "uiHorizontalPosition": MessageLookupByLibrary.simpleMessage("水平位置"),
    "uiHourlyUsage": MessageLookupByLibrary.simpleMessage("每小時用量"),
    "uiIConfirmExportingSecretsInPlaintext":
        MessageLookupByLibrary.simpleMessage("我了解未加密備份可能會暴露訂閱憑證與密碼。"),
    "uiIPInformation": MessageLookupByLibrary.simpleMessage("IP 資訊"),
    "uiIPv4Address": MessageLookupByLibrary.simpleMessage("IPv4 位址"),
    "uiIPv4IPv6UseSystemResolutionWithoutStartingThe":
        MessageLookupByLibrary.simpleMessage(
          "IPv4 / IPv6 使用系統解析，不必啟動服務。其他類型需要核心。結果可能受系統 DNS、hosts 或 VPN 影響。",
        ),
    "uiIPv6Address": MessageLookupByLibrary.simpleMessage("IPv6 位址"),
    "uiIconImageInvalid": MessageLookupByLibrary.simpleMessage(
      "無法匯入圖示，請選擇 2 MB 以內的圖片",
    ),
    "uiIconLibrary": MessageLookupByLibrary.simpleMessage("圖示庫"),
    "uiIconSetURL": MessageLookupByLibrary.simpleMessage("圖示集網址"),
    "uiIconSetsCouldNotBeRead": MessageLookupByLibrary.simpleMessage("無法讀取圖示集"),
    "uiIconSetsCouldNotBeReadSavedData": m138,
    "uiIconSettingFailed": MessageLookupByLibrary.simpleMessage("圖示設定失敗"),
    "uiIdentifiedOnly": MessageLookupByLibrary.simpleMessage("僅顯示可識別的應用程式"),
    "uiImportFile": MessageLookupByLibrary.simpleMessage("匯入檔案"),
    "uiImportIconSetFromURL": MessageLookupByLibrary.simpleMessage("從網址匯入圖示集"),
    "uiImportImage": MessageLookupByLibrary.simpleMessage("匯入圖片"),
    "uiImportURL": MessageLookupByLibrary.simpleMessage("匯入網址"),
    "uiIncludedAndExcludedData": MessageLookupByLibrary.simpleMessage(
      "包含與排除的資料",
    ),
    "uiIncludesSettingsProfileBodiesDownloadedProxyProviderCaches":
        MessageLookupByLibrary.simpleMessage(
          "包含設定、訂閱內容、已下載的代理供應來源快取、指令碼、鏈路設定、節點覆寫和圖示集。",
        ),
    "uiIncompleteBackupOrInvalidConfiguration":
        MessageLookupByLibrary.simpleMessage("備份不完整或含無效設定"),
    "uiIncompleteRecordsQuotaAlertsAreSuppressed":
        MessageLookupByLibrary.simpleMessage("記錄不完整，已暫停額度警告。"),
    "uiInitiatorNotProvided": MessageLookupByLibrary.simpleMessage("發起來源：未提供"),
    "uiInterfaceMaterial": MessageLookupByLibrary.simpleMessage("介面材質"),
    "uiInvalidRegularExpression": MessageLookupByLibrary.simpleMessage(
      "正規表示式無效",
    ),
    "uiIpSourcesUnavailable": MessageLookupByLibrary.simpleMessage(
      "所有公網 IP 查詢來源均未回傳有效資料",
    ),
    "uiItems": MessageLookupByLibrary.simpleMessage("項"),
    "uiKeepsGlobalHistory": MessageLookupByLibrary.simpleMessage("保留總量歷史記錄"),
    "uiKeepsSessionCountersAndAppRecords": MessageLookupByLibrary.simpleMessage(
      "保留本次計數與應用程式記錄",
    ),
    "uiLastObservation": MessageLookupByLibrary.simpleMessage("最後觀察時間"),
    "uiLastSaved": MessageLookupByLibrary.simpleMessage("上次儲存"),
    "uiLatencyNotTested": MessageLookupByLibrary.simpleMessage("尚未測試延遲"),
    "uiLatencyTestFailed": MessageLookupByLibrary.simpleMessage("延遲測試失敗"),
    "uiLaunchAnimation": MessageLookupByLibrary.simpleMessage("啟動畫面動畫"),
    "uiLegacyBackupsFromOtherClientsImportProfilesOnly":
        MessageLookupByLibrary.simpleMessage("其他用戶端的舊版備份僅會匯入訂閱。"),
    "uiLegacyFormatNoIntegrityManifest": MessageLookupByLibrary.simpleMessage(
      "舊格式：沒有完整性清單",
    ),
    "uiLensStrength": MessageLookupByLibrary.simpleMessage("透鏡強度"),
    "uiLifetimeTraffic": MessageLookupByLibrary.simpleMessage("累計總流量"),
    "uiLightIcon": MessageLookupByLibrary.simpleMessage("淺色圖示"),
    "uiLine": MessageLookupByLibrary.simpleMessage("行"),
    "uiLiquidGlass": MessageLookupByLibrary.simpleMessage("液態玻璃"),
    "uiLive": MessageLookupByLibrary.simpleMessage("即時"),
    "uiLiveSpeed": MessageLookupByLibrary.simpleMessage("即時速率"),
    "uiLoadingConfigurationOptions": MessageLookupByLibrary.simpleMessage(
      "正在載入設定選項",
    ),
    "uiLoadingConnections": MessageLookupByLibrary.simpleMessage("正在載入連線…"),
    "uiLocateCurrentNode": MessageLookupByLibrary.simpleMessage("定位目前節點"),
    "uiLockedResumeAutomaticSelection": MessageLookupByLibrary.simpleMessage(
      "已鎖定 · 恢復自動選擇",
    ),
    "uiLockedTapAgainToResumeAutomaticSelection":
        MessageLookupByLibrary.simpleMessage("已鎖定 · 再次點選以恢復自動選擇"),
    "uiLookingUp": MessageLookupByLibrary.simpleMessage("正在查詢…"),
    "uiLookup": MessageLookupByLibrary.simpleMessage("主動查詢"),
    "uiLookupCancelled": MessageLookupByLibrary.simpleMessage("查詢已取消。"),
    "uiLookupComplete": MessageLookupByLibrary.simpleMessage("查詢完成"),
    "uiMailServer": MessageLookupByLibrary.simpleMessage("郵件伺服器"),
    "uiManualLockResumeAutomatic": MessageLookupByLibrary.simpleMessage(
      "手動鎖定 · 恢復自動選擇",
    ),
    "uiMatchIconByName": MessageLookupByLibrary.simpleMessage("依名稱比對圖示"),
    "uiMatchedRule": MessageLookupByLibrary.simpleMessage("符合的規則"),
    "uiMilliseconds": m139,
    "uiMiss": MessageLookupByLibrary.simpleMessage("未命中"),
    "uiMissingOrInvalidContentsBlockRestore":
        MessageLookupByLibrary.simpleMessage("內容缺失或無效，無法還原。"),
    "uiMonochromeFTintedByTheSystem": MessageLookupByLibrary.simpleMessage(
      "單色 F，由系統著色。",
    ),
    "uiMonth": MessageLookupByLibrary.simpleMessage("月"),
    "uiMonthlyHistory": MessageLookupByLibrary.simpleMessage("每月歷史記錄"),
    "uiMonthlyStartDay": MessageLookupByLibrary.simpleMessage("每月起算日（1–31）"),
    "uiMoreDifferences": m140,
    "uiMoreIssues": m141,
    "uiMoreProfiles": m142,
    "uiMotion": MessageLookupByLibrary.simpleMessage("介面動效"),
    "uiMotionIntensity": MessageLookupByLibrary.simpleMessage("動效強度"),
    "uiMtuRange": MessageLookupByLibrary.simpleMessage(
      "MTU 必須介於 1280 與 65535 之間",
    ),
    "uiNTPOverride": MessageLookupByLibrary.simpleMessage("NTP 覆寫"),
    "uiNXDOMAINTheDomainDoesNotExist": MessageLookupByLibrary.simpleMessage(
      "NXDOMAIN · 網域不存在。",
    ),
    "uiNameNotFound": MessageLookupByLibrary.simpleMessage("網域不存在"),
    "uiNetworkCellular": MessageLookupByLibrary.simpleMessage("行動網路"),
    "uiNetworkEthernet": MessageLookupByLibrary.simpleMessage("有線網路"),
    "uiNetworkFixFailed": m143,
    "uiNextPage": MessageLookupByLibrary.simpleMessage("下一頁"),
    "uiNextPeriod": MessageLookupByLibrary.simpleMessage("下一期"),
    "uiNoAppRecords": MessageLookupByLibrary.simpleMessage("暫無應用程式記錄"),
    "uiNoConfirmedErrors": MessageLookupByLibrary.simpleMessage("未發現確定的錯誤"),
    "uiNoDestinationsSavedHistoryIsKeptWhenOff":
        MessageLookupByLibrary.simpleMessage("不儲存存取位址，關閉後仍保留歷史記錄。"),
    "uiNoIconsFound": MessageLookupByLibrary.simpleMessage("找不到圖示"),
    "uiNoLiveTraffic": MessageLookupByLibrary.simpleMessage("暫無即時流量"),
    "uiNoMatchingObservedConnections": MessageLookupByLibrary.simpleMessage(
      "未觀察到符合條件的連線",
    ),
    "uiNoMatchingRecords": MessageLookupByLibrary.simpleMessage("沒有符合條件的記錄。"),
    "uiNoNamedProviderUsesProfileDNSAndroidManages":
        MessageLookupByLibrary.simpleMessage(
          "未指定供應商，使用設定檔的 DNS；自動模式由 Android 管理。",
        ),
    "uiNoRecords": MessageLookupByLibrary.simpleMessage("無記錄"),
    "uiNoRecordsOfThisType": MessageLookupByLibrary.simpleMessage("沒有此類型的記錄"),
    "uiNoRecordsYet": MessageLookupByLibrary.simpleMessage("尚無記錄"),
    "uiNoRecordsYetStartRecordingThenBrowseNormally":
        MessageLookupByLibrary.simpleMessage("目前沒有記錄。開始記錄後，正常瀏覽即可。"),
    "uiNoSettings": MessageLookupByLibrary.simpleMessage("暫無可用設定"),
    "uiNoTrendRecorded": MessageLookupByLibrary.simpleMessage("暫無趨勢記錄"),
    "uiNode": m144,
    "uiNodePath": MessageLookupByLibrary.simpleMessage("路徑"),
    "uiNodesAndProviders": MessageLookupByLibrary.simpleMessage("節點與提供者"),
    "uiNotAvailableFromOS": MessageLookupByLibrary.simpleMessage("作業系統未提供"),
    "uiNotCached": MessageLookupByLibrary.simpleMessage("不快取"),
    "uiNotProvided": MessageLookupByLibrary.simpleMessage("未提供"),
    "uiNotRecorded": MessageLookupByLibrary.simpleMessage("尚未記錄"),
    "uiNotificationSmallIcon": MessageLookupByLibrary.simpleMessage("通知小圖示"),
    "uiNotifiedThisCycle": MessageLookupByLibrary.simpleMessage("本週期已提醒"),
    "uiNow": MessageLookupByLibrary.simpleMessage("現在"),
    "uiObservedPath": MessageLookupByLibrary.simpleMessage("已觀測鏈路"),
    "uiObservedTerminal": m145,
    "uiOffLiveSpeedIsUnaffected": MessageLookupByLibrary.simpleMessage(
      "已關閉 · 即時網速不受影響",
    ),
    "uiOffThisDeviceOnly": MessageLookupByLibrary.simpleMessage("已關閉 · 僅限本裝置"),
    "uiOfflineHistory": MessageLookupByLibrary.simpleMessage("離線歷史記錄"),
    "uiOmitSecretsAndSubscriptionURLs": MessageLookupByLibrary.simpleMessage(
      "請勿包含秘密資料與訂閱網址",
    ),
    "uiOnlyAppAttributionIsClearedGlobalHistoryIs":
        MessageLookupByLibrary.simpleMessage("僅清除本機的應用程式歸屬記錄，總量歷史記錄將保留。"),
    "uiOnlyFluxoraProxyTrafficOnThisDeviceNot":
        MessageLookupByLibrary.simpleMessage(
          "僅統計本裝置的 Fluxora 代理流量，不代表電信方案或訂閱餘額。",
        ),
    "uiOnlyFormattingCommentsOrMappingKeyOrderChanged":
        MessageLookupByLibrary.simpleMessage("僅格式、註解或對應鍵的順序變更；解析後的內容相同。"),
    "uiOnlyThisAppSHistoryAndSessionCounters":
        MessageLookupByLibrary.simpleMessage("僅清除此應用程式的歷史與本次計數。總量歷史記錄將保留。"),
    "uiOrderMayAffectBehavior": MessageLookupByLibrary.simpleMessage(
      " · 順序可能影響行為",
    ),
    "uiOtherRules": MessageLookupByLibrary.simpleMessage("其他規則"),
    "uiOtherSettings": MessageLookupByLibrary.simpleMessage("其他設定"),
    "uiOverrideCandidatePartial": MessageLookupByLibrary.simpleMessage(
      "覆寫候選（部分）",
    ),
    "uiPREPreview": MessageLookupByLibrary.simpleMessage("PRE · 預覽"),
    "uiPaddingBytes": m146,
    "uiPageBackground": MessageLookupByLibrary.simpleMessage("頁面背景"),
    "uiPagePreview": MessageLookupByLibrary.simpleMessage("頁面預覽"),
    "uiPartial": MessageLookupByLibrary.simpleMessage(" · 部分記錄"),
    "uiPartialRecordsObservedTrafficOnly": MessageLookupByLibrary.simpleMessage(
      "部分記錄：僅統計已觀察到的流量",
    ),
    "uiPathUnavailable": MessageLookupByLibrary.simpleMessage("未提供鏈路"),
    "uiPause": MessageLookupByLibrary.simpleMessage("暫停記錄"),
    "uiPeakDay": MessageLookupByLibrary.simpleMessage("用量最高日"),
    "uiPeakHour": MessageLookupByLibrary.simpleMessage("尖峰時段"),
    "uiPeakMonth": MessageLookupByLibrary.simpleMessage("用量最高月份"),
    "uiPerRecordedDay": MessageLookupByLibrary.simpleMessage("已記錄日期平均用量"),
    "uiPerRecordedHour": MessageLookupByLibrary.simpleMessage("已記錄時段平均用量"),
    "uiPerRecordedMonth": MessageLookupByLibrary.simpleMessage("已記錄月份平均用量"),
    "uiPerSecond": MessageLookupByLibrary.simpleMessage("每秒"),
    "uiPeriodChange": MessageLookupByLibrary.simpleMessage("週期變化"),
    "uiPreflightFindings": m147,
    "uiPreviewLaunch": MessageLookupByLibrary.simpleMessage("預覽啟動畫面"),
    "uiPreviewOnlyNotApplied": MessageLookupByLibrary.simpleMessage(
      "僅供預覽 · 尚未套用",
    ),
    "uiPreviewOnlyNothingApplied": MessageLookupByLibrary.simpleMessage(
      "僅供預覽，尚未套用",
    ),
    "uiPreviewRestore": MessageLookupByLibrary.simpleMessage("預覽還原"),
    "uiPreviewShortenedCopyTheFullResultsToInspect":
        MessageLookupByLibrary.simpleMessage("預覽內容已縮短，請複製完整結果以檢查。"),
    "uiPreviousPage": MessageLookupByLibrary.simpleMessage("上一頁"),
    "uiPreviousPeriod": MessageLookupByLibrary.simpleMessage("上一期"),
    "uiPriorityFailed": m148,
    "uiPrivateDnsRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "無法更新私人 DNS。請重新連線後再試，並保持私人 DNS 開啟。",
    ),
    "uiPrivateNetwork": MessageLookupByLibrary.simpleMessage("區域網路／私人網路"),
    "uiProbeResponded": MessageLookupByLibrary.simpleMessage("延遲測試已收到回應"),
    "uiProcessPath": MessageLookupByLibrary.simpleMessage("處理程序路徑"),
    "uiProcessRuleScope": MessageLookupByLibrary.simpleMessage(
      "Core 比對此路徑時不區分大小寫或 UID；其他符合條件的處理程序也可能受影響。",
    ),
    "uiProcessingBackupOperation": MessageLookupByLibrary.simpleMessage(
      "正在處理備份操作",
    ),
    "uiProfilesScripts": m149,
    "uiProtocolDetails": MessageLookupByLibrary.simpleMessage("通訊協定詳細資料"),
    "uiProviderInvalid": MessageLookupByLibrary.simpleMessage("代理提供者設定無效"),
    "uiProviderNodeAmbiguous": m150,
    "uiProviderNodeCycle": m151,
    "uiProviderNodeMissing": m152,
    "uiProxyService": MessageLookupByLibrary.simpleMessage("代理服務"),
    "uiProxyUsageReminder": MessageLookupByLibrary.simpleMessage("代理用量提醒"),
    "uiQuery": MessageLookupByLibrary.simpleMessage("查詢"),
    "uiQueryDetails": MessageLookupByLibrary.simpleMessage("查詢詳細資料"),
    "uiQuerySentToGoogle": MessageLookupByLibrary.simpleMessage(
      "將傳送給 Google 的問題",
    ),
    "uiQueryThisDomain": MessageLookupByLibrary.simpleMessage("查詢此網域的 DNS"),
    "uiQuickSettings": MessageLookupByLibrary.simpleMessage("快速設定"),
    "uiQuickStartFailed": m153,
    "uiREFUSEDTheDNSServerRefusedTheQuery":
        MessageLookupByLibrary.simpleMessage("REFUSED · DNS 伺服器拒絕查詢。"),
    "uiReading": MessageLookupByLibrary.simpleMessage("閱讀體驗"),
    "uiReadingSystemSettings": MessageLookupByLibrary.simpleMessage(
      "正在讀取系統設定…",
    ),
    "uiRecordAppTraffic": MessageLookupByLibrary.simpleMessage("記錄各應用程式的流量"),
    "uiRecordType": MessageLookupByLibrary.simpleMessage("記錄類型"),
    "uiRecorded": MessageLookupByLibrary.simpleMessage("已記錄"),
    "uiRecordedByCoreForThisConnectionNotA":
        MessageLookupByLibrary.simpleMessage("來自核心對此連線的記錄，不代表完整的實體路徑或公網出口。"),
    "uiRecording": MessageLookupByLibrary.simpleMessage("正在記錄"),
    "uiRecordingPaused": MessageLookupByLibrary.simpleMessage("已暫停記錄"),
    "uiRecordingSince": MessageLookupByLibrary.simpleMessage("開始記錄於"),
    "uiRecordsFound": m154,
    "uiRecordsUntilPausedOrTheCoreStopsKeeps":
        MessageLookupByLibrary.simpleMessage(
          "持續記錄直到暫停或核心停止。記憶體中保留最近 10 分鐘、最多 300 個核心 DNS 要求。主動查詢和應用程式自有的加密 DNS 不包含在內。",
        ),
    "uiReducedEffects": MessageLookupByLibrary.simpleMessage("輕量效果 · 無模糊"),
    "uiRefreshFailedShowingTheLastSnapshot":
        MessageLookupByLibrary.simpleMessage("重新整理失敗，顯示上次的記錄。"),
    "uiRefused": MessageLookupByLibrary.simpleMessage("查詢遭拒"),
    "uiRegularExpression": MessageLookupByLibrary.simpleMessage("正規表示式"),
    "uiRejectTarget": MessageLookupByLibrary.simpleMessage("拒絕連線"),
    "uiReminderQuotaGiB": MessageLookupByLibrary.simpleMessage("提醒額度（GiB）"),
    "uiReminderSettingsCouldNotBeReadOrSaved":
        MessageLookupByLibrary.simpleMessage("無法讀取或儲存提醒設定。請重試。"),
    "uiRemoveCurrentSet": MessageLookupByLibrary.simpleMessage("移除目前圖示集"),
    "uiRemoveIconFailed": MessageLookupByLibrary.simpleMessage("無法移除圖示"),
    "uiReordered": MessageLookupByLibrary.simpleMessage("順序變更"),
    "uiReplaceImage": MessageLookupByLibrary.simpleMessage("更換圖片"),
    "uiRequestCancelled": MessageLookupByLibrary.simpleMessage("要求已取消"),
    "uiRequired": MessageLookupByLibrary.simpleMessage("必填"),
    "uiResetBackground": MessageLookupByLibrary.simpleMessage("重設背景"),
    "uiResetLocalReminder": MessageLookupByLibrary.simpleMessage("重設本機提醒"),
    "uiResetSession": MessageLookupByLibrary.simpleMessage("重設本次計數"),
    "uiResolutionFailed": MessageLookupByLibrary.simpleMessage("解析失敗"),
    "uiResolutionInspection": MessageLookupByLibrary.simpleMessage("解析與識別"),
    "uiResolutionTimedOut": MessageLookupByLibrary.simpleMessage("解析逾時"),
    "uiResolved": MessageLookupByLibrary.simpleMessage("已解析"),
    "uiResolvedRecords": MessageLookupByLibrary.simpleMessage("解析結果"),
    "uiResolver": MessageLookupByLibrary.simpleMessage("解析器"),
    "uiResponseCodeAuthorityAndEDNSOptions":
        MessageLookupByLibrary.simpleMessage("回應碼、權威記錄與 EDNS 選項"),
    "uiRestorePreview": MessageLookupByLibrary.simpleMessage("還原預覽"),
    "uiResult": MessageLookupByLibrary.simpleMessage("結果"),
    "uiResumeUpdates": MessageLookupByLibrary.simpleMessage("恢復更新"),
    "uiRetryReadingSystemIcon": MessageLookupByLibrary.simpleMessage(
      "重新讀取系統圖示",
    ),
    "uiReuseConnections": MessageLookupByLibrary.simpleMessage("重複使用連線"),
    "uiReviewingConfiguration": MessageLookupByLibrary.simpleMessage("正在檢查設定"),
    "uiRoutingModeChanged": MessageLookupByLibrary.simpleMessage(
      "路由模式已變更，請重新開啟切換卡片。",
    ),
    "uiRoutingTools": MessageLookupByLibrary.simpleMessage("路由工具"),
    "uiRuleUnavailable": MessageLookupByLibrary.simpleMessage("未提供規則"),
    "uiRulesAndProviders": MessageLookupByLibrary.simpleMessage("規則與提供者"),
    "uiSAgo": MessageLookupByLibrary.simpleMessage("60 秒前"),
    "uiSaveInAppIcon": MessageLookupByLibrary.simpleMessage("儲存應用程式內的圖示"),
    "uiSavedColours": MessageLookupByLibrary.simpleMessage("已儲存的配色"),
    "uiSavedLocallyHistoryIsKeptWhenOff": MessageLookupByLibrary.simpleMessage(
      "僅儲存在本機，關閉後仍保留歷史記錄。",
    ),
    "uiSavedRaw": MessageLookupByLibrary.simpleMessage("已儲存的原始設定"),
    "uiSavedRawConfigurationEditorDraftOverridesAndRuntime":
        MessageLookupByLibrary.simpleMessage("已儲存的原始設定 → 編輯器草稿。尚未執行覆寫與執行階段驗證。"),
    "uiSavedRawConfigurationLocalOverrideCandidateIncludesNode":
        MessageLookupByLibrary.simpleMessage(
          "已儲存的原始設定 → 本機覆寫候選。包含節點、規則及已啟用的 DNS 等覆寫；尚未執行指令碼、彙整及平台修補。",
        ),
    "uiSavesTheInAppIconDynamicInstalledApp":
        MessageLookupByLibrary.simpleMessage(
          "可儲存應用程式內的圖示；此平台不支援動態更換已安裝應用程式的系統圖示。",
        ),
    "uiScanForUpToSecondsCancelAnytimeOnly":
        MessageLookupByLibrary.simpleMessage(
          "偵測最多 90 秒，可隨時取消。僅顯示目前網路下已驗證的 WARP 出口。",
        ),
    "uiScanUnsupported": MessageLookupByLibrary.simpleMessage("此裝置不支援掃碼。"),
    "uiSchema": MessageLookupByLibrary.simpleMessage("格式版本"),
    "uiScriptContentMissing": m155,
    "uiScriptExcerpt": m156,
    "uiSearchAppNameOrID": MessageLookupByLibrary.simpleMessage("搜尋應用程式名稱或 ID"),
    "uiSearchIcons": MessageLookupByLibrary.simpleMessage("搜尋圖示"),
    "uiSecretChangedHidden": MessageLookupByLibrary.simpleMessage(
      " · 敏感欄位已變更（已隱藏）",
    ),
    "uiSecretChangedValuesAreHidden": MessageLookupByLibrary.simpleMessage(
      "機密內容已變更，值已隱藏。",
    ),
    "uiSelectThisProfileToTestLatency": MessageLookupByLibrary.simpleMessage(
      "選取此設定檔以測試延遲",
    ),
    "uiSelectedConfirmedByCore": MessageLookupByLibrary.simpleMessage(
      "已選擇 · Core 已確認",
    ),
    "uiSelectedNotConfirmedByARunningCore":
        MessageLookupByLibrary.simpleMessage("已選擇 · 尚未由執行中的 Core 確認"),
    "uiService": MessageLookupByLibrary.simpleMessage("服務"),
    "uiServiceIcons": MessageLookupByLibrary.simpleMessage("服務圖示"),
    "uiServiceLocation": MessageLookupByLibrary.simpleMessage("服務位置"),
    "uiSession": MessageLookupByLibrary.simpleMessage("本次"),
    "uiSessionAppUsage": MessageLookupByLibrary.simpleMessage("本次應用程式用量"),
    "uiSessionTotal": MessageLookupByLibrary.simpleMessage("本次 · 總流量"),
    "uiSessionTotal2": MessageLookupByLibrary.simpleMessage("本次累計"),
    "uiSettingsAndReferences": MessageLookupByLibrary.simpleMessage("設定與參照"),
    "uiSettingsCouldNotBeSavedPleaseRetry":
        MessageLookupByLibrary.simpleMessage("無法儲存設定，請重試。"),
    "uiShareOfObservedAppTraffic": MessageLookupByLibrary.simpleMessage(
      "占已觀察到的應用程式流量比例",
    ),
    "uiShared": MessageLookupByLibrary.simpleMessage("共用"),
    "uiSharedAcrossHomeProxiesProfilesAndSettings":
        MessageLookupByLibrary.simpleMessage("首頁、代理、設定檔與設定共用背景"),
    "uiSharedUIDRecordedAsAGroupIndividualApps":
        MessageLookupByLibrary.simpleMessage(
          "共用 UID 會合併記錄，無法區分個別應用程式；目前安裝狀態未經核實。",
        ),
    "uiShowMore": MessageLookupByLibrary.simpleMessage("顯示更多"),
    "uiShowMore2": m157,
    "uiShowSelectedNodeInNotification": MessageLookupByLibrary.simpleMessage(
      "通知列顯示目前節點",
    ),
    "uiShowSubscriptionInNotification": MessageLookupByLibrary.simpleMessage(
      "通知列顯示訂閱",
    ),
    "uiShowingTheFirstFindings": MessageLookupByLibrary.simpleMessage(
      "顯示前 20 項提示。",
    ),
    "uiShownInAboutThemePreviewsAndTheDesktop":
        MessageLookupByLibrary.simpleMessage("用於關於、佈景主題預覽及桌面版側邊欄。"),
    "uiShownInTheAppAndAvailableAsA": MessageLookupByLibrary.simpleMessage(
      "顯示於應用程式內，也可新增為主畫面捷徑。",
    ),
    "uiSince": MessageLookupByLibrary.simpleMessage("開始於"),
    "uiSnellV6Mode": MessageLookupByLibrary.simpleMessage("Snell v6 模式"),
    "uiSnellV6PSKMustBeBytes": MessageLookupByLibrary.simpleMessage(
      "Snell v6 的 PSK 必須為 12–255 位元組",
    ),
    "uiSomeSubscriptionSourcesHaveNoNodesYet":
        MessageLookupByLibrary.simpleMessage("部分訂閱來源尚無節點"),
    "uiSourceAndLicense": MessageLookupByLibrary.simpleMessage("來源與授權條款"),
    "uiSources": MessageLookupByLibrary.simpleMessage("3 個訂閱"),
    "uiSpeedTest": MessageLookupByLibrary.simpleMessage("網路測速"),
    "uiSpeedTestUnanswered": MessageLookupByLibrary.simpleMessage("核心未回應測速要求"),
    "uiSpeedTrend": MessageLookupByLibrary.simpleMessage("速率趨勢"),
    "uiStartRecording": MessageLookupByLibrary.simpleMessage("開始記錄"),
    "uiStartTheServiceBeforeRecording": MessageLookupByLibrary.simpleMessage(
      "請先啟動服務，再開始記錄。",
    ),
    "uiStartsANewSessionDisplayBaselineHistoryAnd":
        MessageLookupByLibrary.simpleMessage("以目前時間重新計算本次顯示用量。歷史記錄與連線將保留。"),
    "uiStatisticsAreUnavailableOrOnlyPartlyRecoveredPlease":
        MessageLookupByLibrary.simpleMessage("統計暫時無法使用，或僅恢復了部分記錄。請重試。"),
    "uiStatisticsOptions": MessageLookupByLibrary.simpleMessage("統計選項"),
    "uiStatisticsUnavailableShowingSavedRecords":
        MessageLookupByLibrary.simpleMessage("統計暫時無法使用，顯示已儲存的記錄。"),
    "uiStatusUnknown": MessageLookupByLibrary.simpleMessage("狀態未知"),
    "uiSuccessful": MessageLookupByLibrary.simpleMessage("成功"),
    "uiSupportAbout": MessageLookupByLibrary.simpleMessage("支援與關於"),
    "uiSwipeUpToHideDownToShow": MessageLookupByLibrary.simpleMessage(
      "向上滑動隱藏，向下滑動顯示",
    ),
    "uiTerminalNodeUnknown": MessageLookupByLibrary.simpleMessage("末端節點未知"),
    "uiTestingLatency": MessageLookupByLibrary.simpleMessage("正在測試延遲"),
    "uiTextRecord": MessageLookupByLibrary.simpleMessage("文字記錄"),
    "uiTheControllerReturnedAnInvalidDNSResponse":
        MessageLookupByLibrary.simpleMessage("控制器傳回無效的 DNS 回應。"),
    "uiTheCoreCouldNotCompleteTheLookupCheck":
        MessageLookupByLibrary.simpleMessage("核心無法完成查詢。請檢查 DNS 設定後重試。"),
    "uiTheCoreIsUnavailableLookUpIPv4IPv6":
        MessageLookupByLibrary.simpleMessage(
          "核心目前無法使用。可使用系統解析器查詢 IPv4 / IPv6 位址，或啟動服務以取得核心結果。",
        ),
    "uiTheDNSServerFailedToResolveTheName":
        MessageLookupByLibrary.simpleMessage(
          "DNS 伺服器無法解析名稱（SERVFAIL）。請與其他解析器比較。",
        ),
    "uiTheDisplayLimitWasReachedChecksStillCovered":
        MessageLookupByLibrary.simpleMessage("已達顯示上限；檢查仍涵蓋整份設定。"),
    "uiTheLauncherDeclinedTheShortcutRequest":
        MessageLookupByLibrary.simpleMessage("桌面啟動器未接受建立捷徑的請求"),
    "uiTheLocalControllerIsUnavailableOrItsActive":
        MessageLookupByLibrary.simpleMessage("本機控制器無法使用，或尚未準備好目前啟用的端點與憑證。"),
    "uiTheLookupTimedOutRetryOrCheckThe": MessageLookupByLibrary.simpleMessage(
      "查詢逾時。請重試或檢查目前的 DNS 設定。",
    ),
    "uiTheOperationDidNotFinishCheckTheFile":
        MessageLookupByLibrary.simpleMessage("操作未完成。請檢查檔案與儲存空間權限後重試。"),
    "uiTheRequestTimedOutRecordingStatusIsUnavailable":
        MessageLookupByLibrary.simpleMessage("要求逾時，記錄狀態暫時無法使用；請重試。"),
    "uiTheResponseHasTheTCFlagAnswersMay": MessageLookupByLibrary.simpleMessage(
      "回應含有 TC 旗標，答案可能不完整。",
    ),
    "uiTheSourceIsTheAggregateBaseSubscriptionThe":
        MessageLookupByLibrary.simpleMessage("來源為彙整的基礎訂閱；完整彙整結果尚未確定。"),
    "uiTheSystemCouldNotResolveThisAddressCheck":
        MessageLookupByLibrary.simpleMessage(
          "系統無法解析此位址。請檢查網路、嘗試其他位址類型，或啟動服務以比較 DNS 解析器。",
        ),
    "uiThisCoreDoesNotProvideTheDNSQuery": MessageLookupByLibrary.simpleMessage(
      "此核心未提供 DNS 查詢 API。",
    ),
    "uiThisCoreDoesNotSupportThisRecordType":
        MessageLookupByLibrary.simpleMessage("此核心不支援這種記錄類型。"),
    "uiTimeNewestFirst": MessageLookupByLibrary.simpleMessage("時間：最新優先"),
    "uiTimeOldestFirst": MessageLookupByLibrary.simpleMessage("時間：最舊優先"),
    "uiToolsResources": MessageLookupByLibrary.simpleMessage("工具與資源"),
    "uiTotal": MessageLookupByLibrary.simpleMessage("總量"),
    "uiTraffic": MessageLookupByLibrary.simpleMessage("流量"),
    "uiTrafficSettings": MessageLookupByLibrary.simpleMessage("流量設定"),
    "uiTrafficTrend": MessageLookupByLibrary.simpleMessage("流量趨勢"),
    "uiTrafficTrendUseLeftAndRightArrowsTo":
        MessageLookupByLibrary.simpleMessage("流量趨勢。可使用左右方向鍵選取。"),
    "uiTrayIcon": MessageLookupByLibrary.simpleMessage("系統匣圖示"),
    "uiType": MessageLookupByLibrary.simpleMessage("類型"),
    "uiUnableToLoadOptions": MessageLookupByLibrary.simpleMessage("無法載入選項"),
    "uiUnableToStartTheProbeCheckThatThe": MessageLookupByLibrary.simpleMessage(
      "無法開始偵測。請確認服務已啟動且網路可用。",
    ),
    "uiUnassignedDateAllTime": MessageLookupByLibrary.simpleMessage(
      "未歸屬日期（累計）",
    ),
    "uiUnavailableCheckTheNetworkAndTapToRetry":
        MessageLookupByLibrary.simpleMessage("暫時無法讀取。請檢查網路後點選重試。"),
    "uiUnidentifiedTrafficIsNotAssignedToOtherApps":
        MessageLookupByLibrary.simpleMessage("無法識別的流量不會分攤給其他應用程式。"),
    "uiUnknownHelperError": MessageLookupByLibrary.simpleMessage("輔助服務發生未知錯誤"),
    "uiUnknownSource": MessageLookupByLibrary.simpleMessage("未知來源"),
    "uiUnlimitedTraffic": MessageLookupByLibrary.simpleMessage("不限流量"),
    "uiUnofficialQureStyleSVGSetByAaANDkkReference":
        MessageLookupByLibrary.simpleMessage(
          "由 aaANDkk 整理的非官方 Qure Style SVG 圖示集。參考及重繪圖示僅供學習交流，不得用於商業用途；第三方素材仍遵循各自的授權條款。",
        ),
    "uiUnshaped": MessageLookupByLibrary.simpleMessage("不整形"),
    "uiUpdateTheCoreToAVersionThatSupports":
        MessageLookupByLibrary.simpleMessage("請將核心更新至支援 DNS 查詢記錄的版本。"),
    "uiUpdating": MessageLookupByLibrary.simpleMessage("正在更新"),
    "uiUpstreamDNSNotProvided": MessageLookupByLibrary.simpleMessage(
      "上游 DNS：未提供",
    ),
    "uiUrlTestGroup": MessageLookupByLibrary.simpleMessage("自動延遲選擇"),
    "uiUsageAnalysis": MessageLookupByLibrary.simpleMessage("流量用量分析"),
    "uiUseAutomaticMatch": MessageLookupByLibrary.simpleMessage("恢復自動比對"),
    "uiUseGroup": m158,
    "uiUsePreset": MessageLookupByLibrary.simpleMessage("使用預設"),
    "uiUseSystemAddressLookup": MessageLookupByLibrary.simpleMessage(
      "使用系統位址查詢",
    ),
    "uiUsesTheCoreDNSCacheAndPoliciesSee": MessageLookupByLibrary.simpleMessage(
      "使用核心 DNS 快取與原則。Fake-IP 回應請查看記錄。",
    ),
    "uiUsesTheLastDayOfShorterMonthsCalendar":
        MessageLookupByLibrary.simpleMessage("若當月沒有該日期，則使用當月最後一天。曆月統計保持不變。"),
    "uiUsesThisResolverForOneLookupWithoutChanging":
        MessageLookupByLibrary.simpleMessage("僅本次查詢使用此解析器，不會變更設定檔。需要核心服務。"),
    "uiValidationDoesNotGuaranteeRuntimeSuccessScriptsWere":
        MessageLookupByLibrary.simpleMessage(
          "驗證通過不保證執行成功。指令碼尚未執行；請只還原可信來源的備份。",
        ),
    "uiVerticalPosition": MessageLookupByLibrary.simpleMessage("垂直位置"),
    "uiViewBackup": MessageLookupByLibrary.simpleMessage("檢視備份"),
    "uiViewBackups": MessageLookupByLibrary.simpleMessage("檢視備份"),
    "uiWaitingForDNSRequests": MessageLookupByLibrary.simpleMessage(
      "正在等待 DNS 要求…",
    ),
    "uiWaitingForSamples": MessageLookupByLibrary.simpleMessage("等待取樣"),
    "uiWakeLock": MessageLookupByLibrary.simpleMessage("保持喚醒"),
    "uiWarning": MessageLookupByLibrary.simpleMessage("警告"),
    "uiWarpActive": MessageLookupByLibrary.simpleMessage("WARP 已啟用（warp=on）"),
    "uiWarpAnycastNode": MessageLookupByLibrary.simpleMessage("Anycast 節點"),
    "uiWarpDeviceReady": m159,
    "uiWarpEndpointDetails": m160,
    "uiWarpGuideCheck": MessageLookupByLibrary.simpleMessage(
      "• 連線檢測：透過目前的 WARP 出站請求 Cloudflare Trace 及 Google 測試位址，顯示本次檢測的 WARP 狀態、出口 IP 及存取結果；不代表所有應用程式都已透過 WARP 連網。",
    ),
    "uiWarpGuideDirect": MessageLookupByLibrary.simpleMessage(
      "• 直連 WARP：目前網路直接連線至 WARP，需要能夠存取其 WireGuard UDP 端點。",
    ),
    "uiWarpGuideEndpoints": MessageLookupByLibrary.simpleMessage(
      "• 優選端點：選擇可用的 WireGuard 端點並檢測連線；低延遲不代表 WARP 交握或目標網站存取成功。",
    ),
    "uiWarpGuideOverProxy": MessageLookupByLibrary.simpleMessage(
      "• 透過代理路由 WARP：先連線至選取的代理，再連線至 WARP；前置代理須支援 UDP 轉送。此路徑使用 WARP 出口，網站驗證及地區限制仍由目標網站決定。",
    ),
    "uiWarpGuideProxyOver": MessageLookupByLibrary.simpleMessage(
      "• 透過 WARP 路由代理：先連線至 WARP，再連線至代理節點；最終出口仍是代理節點。此模式適用於未設定前置代理的一般節點，保留既有鏈路；能否連線取決於目前網路及節點。",
    ),
    "uiWarpHandshakeCompatibility": MessageLookupByLibrary.simpleMessage(
      "交握相容性",
    ),
    "uiWarpHandshakeCompatibilityHint": MessageLookupByLibrary.simpleMessage(
      "可能改善部分網路的交握逾時。",
    ),
    "uiWarpLicensePrompt": MessageLookupByLibrary.simpleMessage(
      "輸入您的 WARP+ 授權金鑰。",
    ),
    "uiWarpPlusActive": m161,
    "uiWarpRuleExample": m162,
    "uiWarpRulesConfigured": m163,
    "uiWarpRulesSaved": m164,
    "uiWarpScanningEndpoints": m165,
    "uiWarpSelectedEntry": m166,
    "uiWeek": MessageLookupByLibrary.simpleMessage("週"),
    "uiWidenTheWindowToExpandNavigation": MessageLookupByLibrary.simpleMessage(
      "加寬視窗即可展開導覽",
    ),
    "uiWidgetSize": MessageLookupByLibrary.simpleMessage("小工具尺寸"),
    "uiZoneInformation": MessageLookupByLibrary.simpleMessage("區域資訊"),
    "uiZoom": MessageLookupByLibrary.simpleMessage("縮放"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "無法更新目前的設定檔",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("未授權"),
    "undo": MessageLookupByLibrary.simpleMessage("復原"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("統一延遲"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage("去除交握解析等額外延遲"),
    "unknown": MessageLookupByLibrary.simpleMessage("未知"),
    "unlocked": MessageLookupByLibrary.simpleMessage("已完成"),
    "unnamed": MessageLookupByLibrary.simpleMessage("未命名"),
    "unnamedNode": MessageLookupByLibrary.simpleMessage("未命名節點"),
    "unpin": MessageLookupByLibrary.simpleMessage("取消置頂"),
    "upLabel": MessageLookupByLibrary.simpleMessage("上行"),
    "update": MessageLookupByLibrary.simpleMessage("更新"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage("更新套件下載失敗"),
    "updateTime": MessageLookupByLibrary.simpleMessage("更新時間"),
    "upload": MessageLookupByLibrary.simpleMessage("上傳"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("透過 URL 獲取設定檔"),
    "urlTip": m167,
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage("使用全域腳本覆寫"),
    "useHosts": MessageLookupByLibrary.simpleMessage("使用 Hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("使用系統 Hosts"),
    "userAuth": MessageLookupByLibrary.simpleMessage("用戶驗證"),
    "username": MessageLookupByLibrary.simpleMessage("使用者名稱"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "使用者名稱不能包含冒號",
    ),
    "usernameOptional": MessageLookupByLibrary.simpleMessage("使用者名稱 (可選)"),
    "value": MessageLookupByLibrary.simpleMessage("值"),
    "viaDirect": MessageLookupByLibrary.simpleMessage("直連"),
    "viaProxy": MessageLookupByLibrary.simpleMessage("經代理"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("活力"),
    "view": MessageLookupByLibrary.simpleMessage("查看"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage("檢視詳細 IP 資料"),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("修改VPN相關設定"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "透過 VpnService 自動路由系統流量",
    ),
    "vpnSystemProxyConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "非桌面端通常不建議使用 HTTP 代理，此功能僅建議您在必要且知悉的情況下開啟",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "為 VpnService 附加 HTTP 代理",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage("重啟 VPN 後生效"),
    "wakelock": MessageLookupByLibrary.simpleMessage("亮螢幕鎖"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "本功能不需要任何特殊權限，因為它僅啟用螢幕喚醒鎖，而不是任何 CPU 喚醒鎖，應用會在後台保持必要的活躍，且螢幕不會自動熄滅，這在一些場景下會很有用",
    ),
    "warpCopied": m168,
    "warpDedicatedGroup": MessageLookupByLibrary.simpleMessage("建立專屬 WARP 群組"),
    "warpDedicatedGroupHint": MessageLookupByLibrary.simpleMessage(
      "關閉後，指向此群組的 WARP 分流規則會使用 WARP 節點。",
    ),
    "warpDiagOk": m169,
    "warpDialerSet": m170,
    "warpEdgeNode": m171,
    "warpFastestChosen": m172,
    "warpIpChosen": m173,
    "warpModeAll": MessageLookupByLibrary.simpleMessage("全域接管模式"),
    "warpModeAllDesc": MessageLookupByLibrary.simpleMessage(
      "所有代理出站流量全部經過 WARP 進行二次封裝，隱藏真實機場落地 IP",
    ),
    "warpModeCustom": MessageLookupByLibrary.simpleMessage("自訂規則分流"),
    "warpModeCustomDesc": MessageLookupByLibrary.simpleMessage(
      "根據指定網域或 IP 規則決定是否通過 WARP 出口",
    ),
    "warpModeSmart": MessageLookupByLibrary.simpleMessage("智慧防送中與 AI 解鎖 (推薦)"),
    "warpModeSmartDesc": MessageLookupByLibrary.simpleMessage(
      "針對 Google、OpenAI、Claude、Gemini 等平台套 WARP 出口，其餘保持機場原生高速",
    ),
    "warpModeTitle": MessageLookupByLibrary.simpleMessage(
      "分流工作模式 (Routing Mode)",
    ),
    "warpNoSignature": m174,
    "warpRegion": m175,
    "warpRouteProxyOverWarp": MessageLookupByLibrary.simpleMessage(
      "透過 WARP 路由代理",
    ),
    "warpRouteProxyOverWarpDesc": MessageLookupByLibrary.simpleMessage(
      "透過 WARP 路由代理 (WARP 作為前置跳板連通被封鎖的節點)",
    ),
    "warpRouteWarpOverProxy": MessageLookupByLibrary.simpleMessage(
      "透過代理路由 WARP",
    ),
    "warpRouteWarpOverProxyDesc": MessageLookupByLibrary.simpleMessage(
      "透過代理路由 WARP (推薦: 機場套 WARP 出口，防送中、解鎖串流與 AI)",
    ),
    "warpStr0": MessageLookupByLibrary.simpleMessage("0 (默認 2408)"),
    "warpStr1": MessageLookupByLibrary.simpleMessage("1280（推薦，最適合 UDP 代理）"),
    "warpStr10": MessageLookupByLibrary.simpleMessage("MTU 已設為 1420（標準）"),
    "warpStr100": MessageLookupByLibrary.simpleMessage("通過 WARP 路由代理"),
    "warpStr101": MessageLookupByLibrary.simpleMessage("通過代理路由 WARP"),
    "warpStr102": MessageLookupByLibrary.simpleMessage("重新生成密鑰"),
    "warpStr103": MessageLookupByLibrary.simpleMessage("重置"),
    "warpStr104": MessageLookupByLibrary.simpleMessage("重置為默認配置"),
    "warpStr105": MessageLookupByLibrary.simpleMessage("🎉 WARP+ 授權已啟用"),
    "warpStr106": MessageLookupByLibrary.simpleMessage("🎉 官方設備與密鑰生成成功！"),
    "warpStr107": MessageLookupByLibrary.simpleMessage("👑 WARP+ 極速會員設備"),
    "warpStr108": MessageLookupByLibrary.simpleMessage("💡 使用場景與路由模式原理"),
    "warpStr109": MessageLookupByLibrary.simpleMessage("🛡️ 原生搜索 (極佳)"),
    "warpStr11": MessageLookupByLibrary.simpleMessage("WARP 憑據與高級詳情"),
    "warpStr110": MessageLookupByLibrary.simpleMessage("🟢 官方免費設備"),
    "warpStr111": MessageLookupByLibrary.simpleMessage("🟢 暢通無阻"),
    "warpStr12": MessageLookupByLibrary.simpleMessage("WARP 已重置為初始默認配置"),
    "warpStr13": MessageLookupByLibrary.simpleMessage("WARP 路由模式"),
    "warpStr14": MessageLookupByLibrary.simpleMessage(
      "WARP+ 極速加速激活 (warp=plus)",
    ),
    "warpStr15": MessageLookupByLibrary.simpleMessage("WireGuard 密鑰信息"),
    "warpStr16": MessageLookupByLibrary.simpleMessage("auto (默認)"),
    "warpStr17": MessageLookupByLibrary.simpleMessage("auto 或例如 162.159.193.1"),
    "warpStr18": MessageLookupByLibrary.simpleMessage("⚠️ 地區可能外洩"),
    "warpStr19": MessageLookupByLibrary.simpleMessage("一鍵檢測 WARP 真實狀態"),
    "warpStr2": MessageLookupByLibrary.simpleMessage("1360 (适中)"),
    "warpStr20": MessageLookupByLibrary.simpleMessage("⚡ 跟隨主選擇（推薦）"),
    "warpStr21": MessageLookupByLibrary.simpleMessage("⚡ 跟隨後台主選擇 (自動匹配當前機場節點)"),
    "warpStr22": MessageLookupByLibrary.simpleMessage("⚪ 本機金鑰組"),
    "warpStr23": MessageLookupByLibrary.simpleMessage("✈️ WARP跳板"),
    "warpStr24": MessageLookupByLibrary.simpleMessage("一鍵優選"),
    "warpStr25": MessageLookupByLibrary.simpleMessage(
      "產生 X25519 金鑰組並向 Cloudflare 註冊裝置",
    ),
    "warpStr26": MessageLookupByLibrary.simpleMessage("執行診斷"),
    "warpStr27": MessageLookupByLibrary.simpleMessage("與切換卡片相同的介面，可查看即時延遲"),
    "warpStr28": MessageLookupByLibrary.simpleMessage("從節點清單選擇…"),
    "warpStr29": MessageLookupByLibrary.simpleMessage("優選 IP"),
    "warpStr3": MessageLookupByLibrary.simpleMessage("1420（標準）"),
    "warpStr30": MessageLookupByLibrary.simpleMessage("優選 IP / 域名"),
    "warpStr31": MessageLookupByLibrary.simpleMessage("優選 IP 已保存"),
    "warpStr32": MessageLookupByLibrary.simpleMessage("優選 IP 已重置為 auto"),
    "warpStr33": MessageLookupByLibrary.simpleMessage("優選 IP 掃描"),
    "warpStr34": MessageLookupByLibrary.simpleMessage(
      "優選 IP 變更的是入口位址，會影響速度與穩定性。",
    ),
    "warpStr35": MessageLookupByLibrary.simpleMessage("使用指南與原理解释"),
    "warpStr36": MessageLookupByLibrary.simpleMessage("使用最快"),
    "warpStr37": MessageLookupByLibrary.simpleMessage("保存"),
    "warpStr38": MessageLookupByLibrary.simpleMessage("關閉"),
    "warpStr39": MessageLookupByLibrary.simpleMessage(
      "出口 IP 由 Cloudflare 就近路由決定，不會因優選 IP 而改變。",
    ),
    "warpStr4": MessageLookupByLibrary.simpleMessage("AI 與串流服務解鎖"),
    "warpStr40": MessageLookupByLibrary.simpleMessage("出口真實 IP"),
    "warpStr41": MessageLookupByLibrary.simpleMessage("前置跳板代理 (Dialer-Proxy)"),
    "warpStr42": MessageLookupByLibrary.simpleMessage("取消"),
    "warpStr43": MessageLookupByLibrary.simpleMessage("啟用 WARP"),
    "warpStr44": MessageLookupByLibrary.simpleMessage("客戶端公鑰 (PublicKey)"),
    "warpStr45": MessageLookupByLibrary.simpleMessage("客戶端私鑰 (PrivateKey)"),
    "warpStr46": MessageLookupByLibrary.simpleMessage("客戶端預留字段 (Reserved)"),
    "warpStr47": MessageLookupByLibrary.simpleMessage("尚未添加規則 —— 此模式下規則為空則不分流"),
    "warpStr48": MessageLookupByLibrary.simpleMessage("尚未進行真實有效性檢測"),
    "warpStr49": MessageLookupByLibrary.simpleMessage("已保存密鑰，將在下次握手或註冊時生效"),
    "warpStr5": MessageLookupByLibrary.simpleMessage("Cloudflare 對端公鑰"),
    "warpStr50": MessageLookupByLibrary.simpleMessage("已關閉 WARP"),
    "warpStr51": MessageLookupByLibrary.simpleMessage("已啟用 Cloudflare WARP"),
    "warpStr52": MessageLookupByLibrary.simpleMessage("已開啟 WARP"),
    "warpStr53": MessageLookupByLibrary.simpleMessage("已清除授權金鑰"),
    "warpStr54": MessageLookupByLibrary.simpleMessage("已設為跟隨後台主選擇"),
    "warpStr55": MessageLookupByLibrary.simpleMessage("已重新產生 Curve25519 金鑰組"),
    "warpStr56": MessageLookupByLibrary.simpleMessage("已重置為默認「通過代理路由 WARP」"),
    "warpStr57": MessageLookupByLibrary.simpleMessage(
      "目前為「透過 WARP 路由代理」模式：所有供應商的代理節點都會經由 WARP 通道連線，以連通被 GFW 封鎖的節點，無需另外選擇前置節點。",
    ),
    "warpStr58": MessageLookupByLibrary.simpleMessage("待檢測"),
    "warpStr59": MessageLookupByLibrary.simpleMessage(
      "若要取得不含代理影響的數值，可先關閉代理再掃描。",
    ),
    "warpStr6": MessageLookupByLibrary.simpleMessage("DIRECT (直連 Cloudflare)"),
    "warpStr60": MessageLookupByLibrary.simpleMessage("提示：開啟代理時測得的延遲包含隧道開銷。"),
    "warpStr61": MessageLookupByLibrary.simpleMessage("未啟用"),
    "warpStr62": MessageLookupByLibrary.simpleMessage("未設置"),
    "warpStr63": MessageLookupByLibrary.simpleMessage("機場代理節點"),
    "warpStr64": MessageLookupByLibrary.simpleMessage("查看完整 WireGuard 密鑰"),
    "warpStr65": MessageLookupByLibrary.simpleMessage("檢測中..."),
    "warpStr66": MessageLookupByLibrary.simpleMessage(
      "正在向 Cloudflare 官方註冊設備並生成密鑰...",
    ),
    "warpStr67": MessageLookupByLibrary.simpleMessage("正在執行診斷…"),
    "warpStr68": MessageLookupByLibrary.simpleMessage(
      "正在生成 X25519 密鑰並向 Cloudflare 註冊設備...",
    ),
    "warpStr69": MessageLookupByLibrary.simpleMessage("正在通過官方接口綁定密鑰..."),
    "warpStr7": MessageLookupByLibrary.simpleMessage("Google 地區外洩檢查"),
    "warpStr70": MessageLookupByLibrary.simpleMessage(
      "沒有探測到可用節點。請檢查網路，或關閉代理後重試。",
    ),
    "warpStr71": MessageLookupByLibrary.simpleMessage(
      "先經 WARP 連接代理，最終出口仍是代理節點",
    ),
    "warpStr72": MessageLookupByLibrary.simpleMessage(
      "先經支援 UDP 轉發的代理，再透過 WARP 存取目標",
    ),
    "warpStr73": MessageLookupByLibrary.simpleMessage("激活綁定"),
    "warpStr74": MessageLookupByLibrary.simpleMessage("點擊開啟 WARP 功能"),
    "warpStr75": MessageLookupByLibrary.simpleMessage("生成 WARP 配置"),
    "warpStr76": MessageLookupByLibrary.simpleMessage("產生完成（已載入內建的有效金鑰組）"),
    "warpStr77": MessageLookupByLibrary.simpleMessage("直連或普通代理 (warp=off)"),
    "warpStr78": MessageLookupByLibrary.simpleMessage("確定"),
    "warpStr79": MessageLookupByLibrary.simpleMessage("端口"),
    "warpStr8": MessageLookupByLibrary.simpleMessage("MTU 已設為 1280（推薦）"),
    "warpStr80": MessageLookupByLibrary.simpleMessage("端口 (Port)"),
    "warpStr81": MessageLookupByLibrary.simpleMessage("端口號"),
    "warpStr82": MessageLookupByLibrary.simpleMessage("端口已更新"),
    "warpStr83": MessageLookupByLibrary.simpleMessage("端口已重置為 0 (默認 2408)"),
    "warpStr84": MessageLookupByLibrary.simpleMessage("策略組"),
    "warpStr85": MessageLookupByLibrary.simpleMessage("綁定 WARP+ 授權金鑰"),
    "warpStr86": MessageLookupByLibrary.simpleMessage("自動匹配您在控製面板中選中的當前機場節點"),
    "warpStr87": MessageLookupByLibrary.simpleMessage("自定義規則"),
    "warpStr88": MessageLookupByLibrary.simpleMessage("虛擬 IPv4"),
    "warpStr89": MessageLookupByLibrary.simpleMessage("虛擬 IPv6"),
    "warpStr9": MessageLookupByLibrary.simpleMessage("MTU 已設為 1360"),
    "warpStr90": MessageLookupByLibrary.simpleMessage("規避驗證碼/區域鎖定"),
    "warpStr91": MessageLookupByLibrary.simpleMessage("解綁"),
    "warpStr92": MessageLookupByLibrary.simpleMessage("授權金鑰"),
    "warpStr93": MessageLookupByLibrary.simpleMessage(
      "設置 WireGuard 端口（0 為默認 2408 端口）：",
    ),
    "warpStr94": MessageLookupByLibrary.simpleMessage(
      "設置連接 Cloudflare WARP 的優選 IP，輸入 auto 則自動使用官方最優 IP：",
    ),
    "warpStr95": MessageLookupByLibrary.simpleMessage("跟隨跳板"),
    "warpStr96": MessageLookupByLibrary.simpleMessage("邊緣機房 (Colo)"),
    "warpStr97": MessageLookupByLibrary.simpleMessage("連接未完成或檢測超時"),
    "warpStr98": MessageLookupByLibrary.simpleMessage("選擇 WARP 前置跳板"),
    "warpStr99": MessageLookupByLibrary.simpleMessage("選擇 WireGuard MTU"),
    "warpSwitchedTo": m176,
    "warpUnknownColo": MessageLookupByLibrary.simpleMessage("未知邊緣節點"),
    "wave": MessageLookupByLibrary.simpleMessage("波浪起伏"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage("WebDAV 設定"),
    "whitelist": MessageLookupByLibrary.simpleMessage("白名單"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("白名單模式"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("寫入系統"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage("需要管理員權限"),
    "wrongBackupPassword": MessageLookupByLibrary.simpleMessage("密碼錯誤或備份已被竄改"),
    "years": m177,
  };
}
