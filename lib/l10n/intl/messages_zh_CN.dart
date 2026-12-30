// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a zh_CN locale. All the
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
  String get localeName => 'zh_CN';

  static String m0(role) => "添加 ${role} 候选";

  static String m1(role) => "添加 ${role} 备用候选";

  static String m2(added, removed) => "策略组 +${added} / -${removed}";

  static String m3(count) => "策略组变化：${count}";

  static String m4(added, removed) => "节点 +${added} / -${removed}";

  static String m5(count) => "节点配置变化：${count}";

  static String m6(nodes, groups, members, rules) =>
      "顺序变化：节点 ${nodes}、策略组 ${groups}、成员 ${members}、规则 ${rules}";

  static String m7(added, removed) => "规则 +${added} / -${removed}";

  static String m8(count) => "丢弃组引用：${count} 条";

  static String m9(count) => "丢弃规则：${count} 条";

  static String m10(from, to) => "${from} → ${to}";

  static String m11(date) => "更新于 ${date}";

  static String m12(alias) => "${alias} 自动选择";

  static String m13(alias) => "${alias} 节点";

  static String m14(count) => "覆写脚本将看到 ${count} 个节点";

  static String m15(count) => "跳过规则集：${count} 个";

  static String m16(names) => "请先从以下聚合中移除此订阅或更换基础订阅，再删除：${names}";

  static String m17(nodes, groups, rules) =>
      "${nodes} 节点 · ${groups} 策略组 · ${rules} 规则";

  static String m18(completed, total) => "正在体检 (${completed}/${total})...";

  static String m19(count) => "成功导入 ${count} 个节点";

  static String m20(hop) => "🔗 跳板: ${hop}";

  static String m21(name) => "跳板: ${name}";

  static String m22(index) => "中转节点 ${index}";

  static String m23(server, port) => "住宅IP-${server}:${port}";

  static String m24(count) => "搜索与筛选仅覆盖已保留的 ${count} 项详情；汇总还包含此列表之外的变化。";

  static String m25(name) => "原名称：${name}";

  static String m26(count) => "同步完成，${count} 个订阅有变化";

  static String m27(before, after) => "比较范围内节点：${before} → ${after}";

  static String m28(count) => "最多保留 ${count} 项详情；汇总包含全部已比较节点。";

  static String m29(count) => "已清理 ${count} 个失效节点";

  static String m30(name) => "确定要删除节点 \"${name}\" 吗？";

  static String m31(error) => "创建分组失败: ${error}";

  static String m32(name) => "空白分组 \"${name}\" 创建成功，请添加节点";

  static String m33(count) => "${Intl.plural(count, other: '天')}";

  static String m34(label) => "确定删除选中的${label}吗？";

  static String m35(label) => "确定删除当前${label}吗？";

  static String m36(field) => "DNS 配置中的 ${field} 无效，请检查 YAML 结构、字段名和数值类型。";

  static String m37(feature) => "${feature}配置恢复未完成，请停止服务后重试。";

  static String m38(feature) => "${feature}配置应用失败，已恢复之前的配置。";

  static String m39(feature) => "${feature}配置保存失败，更改未生效。";

  static String m40(details) => "连接失败：${details}";

  static String m41(node) => "节点 ${node} 的近期事件中，失败比例超过 60%。";

  static String m42(result) => "${result} 直连检测不代表前置链路可用，启动服务后可测试指定节点。";

  static String m43(node) => "前置节点不可用：${node}，请重新选择。";

  static String m44(hop) => "请先修复第 ${hop} 跳的网络连通性。";

  static String m45(details) => "Google 连通性检测失败：${details}";

  static String m46(name) => "策略组 ${name} 包含静态节点排除表达式，请将它用作入口策略组。";

  static String m47(details, hop) => "第 ${hop} 跳失败（${details}），导致后续链路无法建立。";

  static String m48(role) => "${role}节点不能为空。";

  static String m49(hop, node) => "第 ${hop} 跳不能使用系统保留组名或链式组名：${node}";

  static String m50(hop, node) => "第 ${hop} 跳节点 ${node} 不存在于当前可用代理列表中。";

  static String m51(first, node, second) =>
      "第 ${first} 跳与第 ${second} 跳不能使用同一个节点：${node}";

  static String m52(node, role) => "故障与${role}高度相关：${node}";

  static String m53(details) => "链路传输正常，但公网 IP 查询服务超时或不可用：${details}";

  static String m54(entry, exit) => "落地节点 ${exit} 的前置节点 ${entry} 不存在。";

  static String m55(name) => "生成名称与现有配置冲突：${name}";

  static String m56(node) => "节点 ${node} 无法建立连接或认证失败。";

  static String m57(node) => "节点 ${node} 无法连接或握手失败。";

  static String m58(name) => "找不到代理节点：${name}";

  static String m59(node) => "节点 ${node} 连接超时。";

  static String m60(details) => "检测执行异常：${details}";

  static String m61(details) => "链路拓扑无效：${details}";

  static String m62(node, role) => "${role}节点已不在当前订阅中：${node}，请重新选择。";

  static String m63(name) => "找不到代理集合：${name}";

  static String m64(details) => "代理链存在循环依赖：${details}";

  static String m65(attempt, total) => "正在检测（${attempt}/${total}）…";

  static String m66(attempts) => "检测失败，已尝试 ${attempts} 次。";

  static String m67(attempt, seconds, total) =>
      "网络波动，等待 ${seconds} 秒后重试（${attempt}/${total}）…";

  static String m68(targets) => "部分目标平台访问受限（${targets}），基础连通正常，请根据需要选择性使用。";

  static String m69(hop) => "上游第 ${hop} 跳中断，导致此跳无法连接。";

  static String m70(details) => "WARP 检测失败：${details}";

  static String m71(node) => "WARP 前置节点 ${node} 不存在或形成循环。";

  static String m72(status) => "Cloudflare 注册失败（HTTP ${status}）。";

  static String m73(label) => "${label}不能为空";

  static String m74(label) => "${label}当前已存在";

  static String m75(reason) => "故障转移失败：${reason}";

  static String m76(node) => "故障转移成功，已平滑切换至 [${node}]";

  static String m77(count) => "${Intl.plural(count, other: '小时')}";

  static String m78(count) => "成功导入 ${count} 个落地代理节点";

  static String m79(helperServiceName) =>
      "检测到旧版 Fluxora 助手服务，其程序位于用户可写目录。该布局不安全，本安装包不会覆盖它。\n\n未做任何更改。如需修复，请以管理员身份运行以下命令后重新安装：\n\n    sc stop ${helperServiceName}\n    sc delete ${helperServiceName}\n\n现有服务程序路径：";

  static String m80(displayName) => "正在关闭运行中的 ${displayName}…";

  static String m81(count) => "${count}";

  static String m82(count) => "${count} 个配置";

  static String m83(count) => "${Intl.plural(count, other: '分钟')}";

  static String m84(count) => "${Intl.plural(count, other: '月')}";

  static String m85(name) => "已添加节点: ${name}";

  static String m86(count) => "将删除 ${count} 个上次测速失败的节点";

  static String m87(name) => "已删除节点: ${name}";

  static String m88(count) => "已删除 ${count} 个节点";

  static String m89(name) => "编辑 ${name}";

  static String m90(count) => "删除 ${count} 个重复节点";

  static String m91(count) => "发现 ${count} 组重复";

  static String m92(name) => "节点管理 · ${name}";

  static String m93(proto) => "如: 香港 01 - ${proto}";

  static String m94(done, total) => "测速中 ${done}/${total}";

  static String m95(label) => "暂无${label}";

  static String m96(label) => "${label}必须为数字";

  static String m97(from, to) => "端口 ${from} 已被占用，本次会话改用 ${to}";

  static String m98(label) => "${label} 必须在 1024 到 49151 之间，0 为关闭";

  static String m99(name) => "前置与落地代理 · ${name}";

  static String m100(statusCode) =>
      "配置导入失败，请检查网络状况或尝试重置订阅链接( HTTP错误代码: ${statusCode} )";

  static String m101(count) => "${Intl.plural(count, other: '${count} 天前')}";

  static String m102(count) => "${Intl.plural(count, other: '${count} 小时前')}";

  static String m103(count) => "${Intl.plural(count, other: '${count} 分钟前')}";

  static String m104(count) => "${Intl.plural(count, other: '${count} 个月前')}";

  static String m105(count) => "${Intl.plural(count, other: '${count} 年前')}";

  static String m106(count) => "已选择 ${count} 项";

  static String m107(error) => "体检失败：${error}";

  static String m108(name) => "当前仍在使用：${name}";

  static String m109(count) => "已更新 ${count} 个订阅";

  static String m110(index) => "订阅 ${index}";

  static String m111(completed, total) => "已完成 ${completed} / ${total}";

  static String m112(total, success, failed, skipped) =>
      "请求 ${total} · 已更新 ${success} · 失败 ${failed} · 跳过 ${skipped}";

  static String m113(value0) => "答案 ${value0}";

  static String m114(value0) =>
      "${value0}\n应用解析使用此提供商，不启用备用 DNS。仅提供商地址通过当前网络解析；订阅、脚本和 WARP 的其他 DNS 暂停生效，原配置保留。局域网域名可能不可用。此处不表示系统 DoT 已验证。";

  static String m115(number) => "应用 ${number}";

  static String m116(value0) => "缓存 ${value0}";

  static String m117(name, source) => "${name}（来源：${source}）";

  static String m118(average, best) => "响应延迟：最优 ${best} ms · 平均 ${average} ms";

  static String m119(count, names) => "已识别 ${count} 个节点：${names}";

  static String m120(name, role) => "${role}（${name}）探测失败，该段链路不可用。";

  static String m121(action) => "点击下方“${action}”开始体检。";

  static String m122(value0) => "${value0} 项变化";

  static String m123(path) => "节点或组的名称已在 ${path} 定义。";

  static String m124(column, line) => "第 ${line} 行，第 ${column} 列";

  static String m125(count, outcome) => "${outcome} · 共 ${count} 项";

  static String m126(value0) => "显示范围有限，共 ${value0} 项变化。";

  static String m127(feature) => "${feature}标识无效或重复。";

  static String m128(item, limit) => "${item}超过 ${limit} 限制。";

  static String m129(limit) => "备份超过 ${limit} 限制。";

  static String m130(feature) => "${feature}元数据无效。";

  static String m131(milliseconds) => "核心未能在 ${milliseconds} 毫秒内就绪。";

  static String m132(details, operation) => "WebDAV ${operation}失败：${details}";

  static String m133(attempts) => "尝试 ${attempts} 次后，仍无法确认服务器上已保存新的备份。";

  static String m134(coreName, appName) =>
      "无法授权 ${coreName}。如果 macOS 阻止了应用，请运行：xattr -dr com.apple.quarantine /Applications/${appName}.app";

  static String m135(resources, settings) =>
      "MRS 规则尚未缓存。请连接互联网，在${settings} > ${resources}中下载 MRS，然后重试。";

  static String m136(value0) => "节点排除会清空策略组 ${value0}，请缩小匹配范围";

  static String m137(value0) => "本设备 Fluxora 代理用量已达到提醒额度的 ${value0}%。";

  static String m138(value0) => "图标库读取失败，现有数据未覆盖：${value0}";

  static String m139(value) => "${value} ms";

  static String m140(value0) => "显示更多差异（${value0}）";

  static String m141(value0) => "另有 ${value0} 项问题。";

  static String m142(value0) => "显示更多订阅（${value0}）";

  static String m143(value0) => "网络修复失败：${value0}";

  static String m144(value0) => "节点名称 · 0${value0}";

  static String m145(value0) => "已观测末端：${value0}";

  static String m146(value0) => "填充 ${value0} 字节";

  static String m147(value0) => "${value0} 项预检提示";

  static String m148(value0) => "无法修改进程优先级：${value0}";

  static String m149(value0, value1) => "${value0} 个订阅 · ${value1} 个脚本";

  static String m150(value0) => "多个订阅集合含有同名节点 [${value0}]，请使用独立策略组或为节点添加前缀";

  static String m151(value0) => "所选节点存在循环依赖：${value0}";

  static String m152(value0) => "所选节点 [${value0}] 已不在订阅中，请重新选择";

  static String m153(reason) => "启动失败：${reason}";

  static String m154(value0) => "找到 ${value0} 条解析结果";

  static String m155(name) => "脚本“${name}”尚未保存内容。";

  static String m156(value0) => "脚本开头：${value0}";

  static String m157(value0) => "显示更多（${value0}）";

  static String m158(value0) => "使用策略组 ${value0}";

  static String m159(id) => "设备已就绪（ID：${id}），点击可重新生成。";

  static String m160(endpoint, mtu, reserved) =>
      "端点：${endpoint} · MTU：${mtu} · Reserved：${reserved}";

  static String m161(license) => "👑 WARP+（已激活）：${license}";

  static String m162(rule) => "每行输入一条完整的 Clash 规则，例如：\n${rule}";

  static String m163(count) => "已配置 ${count} 条规则";

  static String m164(count) => "已保存 ${count} 条自定义规则";

  static String m165(done, total) => "正在探测 Cloudflare 节点… ${done}/${total}";

  static String m166(node) => "✈️ 指定前置节点：${node}";

  static String m167(label) => "${label}必须为URL";

  static String m168(label) => "已复制 ${label}";

  static String m169(colo, ip) => "🎉 诊断成功！WARP 已生效 (机房: ${colo}, 出口: ${ip})";

  static String m170(name) => "已指定前置跳板为 ${name}";

  static String m171(code) => "边缘节点 ${code}";

  static String m172(ip) => "已选用最快节点 ${ip}";

  static String m173(ip) => "已选用 ${ip}";

  static String m174(ip) => "提示：已连接出口 ${ip}，但未检测到 WARP 签名，请确认跳板配置";

  static String m175(loc) => "归属地: ${loc}";

  static String m176(label) => "已切换为 ${label}";

  static String m177(count) => "${Intl.plural(count, other: '年')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("关于"),
    "accessControl": MessageLookupByLibrary.simpleMessage("访问控制"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "只允许选中的应用进入 VPN",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage("配置应用访问黑白名单"),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "选中的应用将被排除在 VPN 之外",
    ),
    "account": MessageLookupByLibrary.simpleMessage("账号"),
    "action": MessageLookupByLibrary.simpleMessage("操作"),
    "action_mode": MessageLookupByLibrary.simpleMessage("切换模式"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("系统代理"),
    "action_start": MessageLookupByLibrary.simpleMessage("启动/停止"),
    "action_tun": MessageLookupByLibrary.simpleMessage("虚拟网卡"),
    "action_view": MessageLookupByLibrary.simpleMessage("显示/隐藏"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("Goroutines"),
    "add": MessageLookupByLibrary.simpleMessage("添加"),
    "addLandingProxy": MessageLookupByLibrary.simpleMessage("添加落地代理"),
    "addProfile": MessageLookupByLibrary.simpleMessage("添加配置"),
    "addRoleCandidate": m0,
    "addRoleFallbackCandidate": m1,
    "addRule": MessageLookupByLibrary.simpleMessage("添加规则"),
    "addTunnel": MessageLookupByLibrary.simpleMessage("添加转发"),
    "addUser": MessageLookupByLibrary.simpleMessage("添加用户"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage("附加到原始规则"),
    "address": MessageLookupByLibrary.simpleMessage("地址"),
    "addressHelp": MessageLookupByLibrary.simpleMessage("WebDAV 服务器地址"),
    "addressTip": MessageLookupByLibrary.simpleMessage("请输入有效的 WebDAV 地址"),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage("管理员自启动"),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage("使用管理员模式开机自启动"),
    "advancedSettings": MessageLookupByLibrary.simpleMessage("进阶设置"),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage("Age Key 生成"),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "已生成 X25519 密钥对，请妥善保存",
    ),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage("Age 私钥"),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "请先输入正确的 Age 私钥",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Age 公钥"),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入有效的 Age 私钥（必须以 AGE-SECRET-KEY- 开头）",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage("Age 私钥（可选）"),
    "aggregateAddDescription": MessageLookupByLibrary.simpleMessage(
      "以基础订阅为规则，汇集其他订阅的节点",
    ),
    "aggregateApplyNodeOverrides": MessageLookupByLibrary.simpleMessage(
      "应用成员本地节点编辑",
    ),
    "aggregateBaseProfile": MessageLookupByLibrary.simpleMessage("基础订阅"),
    "aggregateCollapseSources": MessageLookupByLibrary.simpleMessage("收起来源订阅"),
    "aggregateConflicts": MessageLookupByLibrary.simpleMessage("合并冲突"),
    "aggregateCurrent": MessageLookupByLibrary.simpleMessage("当前"),
    "aggregateCustom": MessageLookupByLibrary.simpleMessage("自定义合并"),
    "aggregateCustomDesc": MessageLookupByLibrary.simpleMessage(
      "始终合并节点，可单独选择是否合并策略组、规则和规则集",
    ),
    "aggregateDefault": MessageLookupByLibrary.simpleMessage("新聚合的默认设置"),
    "aggregateDelete": MessageLookupByLibrary.simpleMessage("删除聚合"),
    "aggregateDesc": MessageLookupByLibrary.simpleMessage("把多个订阅的节点合并为一个聚合组"),
    "aggregateDiff": MessageLookupByLibrary.simpleMessage("与上次生效对比"),
    "aggregateDiffGroups": m2,
    "aggregateDiffGroupsChanged": m3,
    "aggregateDiffNodes": m4,
    "aggregateDiffNodesChanged": m5,
    "aggregateDiffOrderChanged": m6,
    "aggregateDiffRules": m7,
    "aggregateDroppedProxies": m8,
    "aggregateDroppedRules": m9,
    "aggregateExpandSources": MessageLookupByLibrary.simpleMessage("展开来源订阅"),
    "aggregateFixAliases": MessageLookupByLibrary.simpleMessage("修复重复别名"),
    "aggregateFixAliasesDone": MessageLookupByLibrary.simpleMessage("别名已更新"),
    "aggregateFollowGlobalScript": MessageLookupByLibrary.simpleMessage(
      "跟随全局脚本",
    ),
    "aggregateFullMerge": MessageLookupByLibrary.simpleMessage("完整合并"),
    "aggregateFullMergeDesc": MessageLookupByLibrary.simpleMessage(
      "合并节点、策略组、规则和脚本；冲突自动加成员前缀",
    ),
    "aggregateGroupAuto": MessageLookupByLibrary.simpleMessage("聚合自动选择"),
    "aggregateGroupNodes": MessageLookupByLibrary.simpleMessage("聚合节点"),
    "aggregateGroupRenamed": m10,
    "aggregateHideSources": MessageLookupByLibrary.simpleMessage("在订阅列表中收起来源"),
    "aggregateHideSourcesDesc": MessageLookupByLibrary.simpleMessage(
      "来源订阅仍保留，可在聚合卡片下展开管理。",
    ),
    "aggregateJoin": MessageLookupByLibrary.simpleMessage("参与多订阅聚合"),
    "aggregateJoinDesc": MessageLookupByLibrary.simpleMessage(
      "把本订阅的节点合并进「聚合节点」组",
    ),
    "aggregateLastUpdated": m11,
    "aggregateManage": MessageLookupByLibrary.simpleMessage("管理聚合"),
    "aggregateMemberAuto": m12,
    "aggregateMemberGroup": m13,
    "aggregateMemberScript": MessageLookupByLibrary.simpleMessage("成员脚本"),
    "aggregateMemberScriptNote": MessageLookupByLibrary.simpleMessage(
      "仅当该订阅启用脚本覆写时执行成员脚本；节点池模式不合并成员规则和策略组。",
    ),
    "aggregateMembers": MessageLookupByLibrary.simpleMessage("成员"),
    "aggregateMergeGroups": MessageLookupByLibrary.simpleMessage("合并成员策略组"),
    "aggregateMergeMemberScripts": MessageLookupByLibrary.simpleMessage(
      "应用成员脚本",
    ),
    "aggregateMergeNodes": MessageLookupByLibrary.simpleMessage("单一聚合组（含当前订阅）"),
    "aggregateMergeRuleProviders": MessageLookupByLibrary.simpleMessage(
      "合并成员规则集",
    ),
    "aggregateMergeRules": MessageLookupByLibrary.simpleMessage("合并成员规则"),
    "aggregateMode": MessageLookupByLibrary.simpleMessage("合并模式"),
    "aggregateName": MessageLookupByLibrary.simpleMessage("聚合名称"),
    "aggregateNew": MessageLookupByLibrary.simpleMessage("新建聚合"),
    "aggregateNoConflicts": MessageLookupByLibrary.simpleMessage("没有冲突"),
    "aggregateNoDiff": MessageLookupByLibrary.simpleMessage("没有变化"),
    "aggregateNoMembers": MessageLookupByLibrary.simpleMessage("还没有订阅参与聚合"),
    "aggregateNodePool": MessageLookupByLibrary.simpleMessage("节点池"),
    "aggregateNodePoolDesc": MessageLookupByLibrary.simpleMessage(
      "将成员节点加入基础订阅的策略组，沿用基础规则",
    ),
    "aggregateNodesOffHint": MessageLookupByLibrary.simpleMessage(
      "关闭后分别显示节点选择组和自动选择组",
    ),
    "aggregateNotCurrent": MessageLookupByLibrary.simpleMessage("成员"),
    "aggregateOverride": MessageLookupByLibrary.simpleMessage("聚合覆写"),
    "aggregateOverrideHint": MessageLookupByLibrary.simpleMessage("在合并和脚本之后应用"),
    "aggregatePrefix": MessageLookupByLibrary.simpleMessage("聚合前缀 (留空用订阅名)"),
    "aggregatePreviewFailed": MessageLookupByLibrary.simpleMessage("无法生成生效配置"),
    "aggregatePreviewGroups": MessageLookupByLibrary.simpleMessage("策略组"),
    "aggregatePreviewHint": MessageLookupByLibrary.simpleMessage("这是最终交给内核的配置"),
    "aggregatePreviewLimited": MessageLookupByLibrary.simpleMessage(
      "部分 Provider 内容无法从本地缓存取得，此预览不完整。",
    ),
    "aggregatePreviewNodes": MessageLookupByLibrary.simpleMessage("节点"),
    "aggregatePreviewNote": MessageLookupByLibrary.simpleMessage(
      "端口、TUN、DNS 始终使用当前 App 设置。",
    ),
    "aggregatePreviewOverview": MessageLookupByLibrary.simpleMessage("概览"),
    "aggregatePreviewRules": MessageLookupByLibrary.simpleMessage("规则"),
    "aggregatePreviewSensitive": MessageLookupByLibrary.simpleMessage(
      "此 YAML 包含密码和密钥，复制或分享时请注意。",
    ),
    "aggregatePreviewSourceYaml": MessageLookupByLibrary.simpleMessage(
      "源 YAML",
    ),
    "aggregatePreviewTitle": MessageLookupByLibrary.simpleMessage("生效预览"),
    "aggregatePreviewYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "aggregateProfiles": MessageLookupByLibrary.simpleMessage("聚合列表"),
    "aggregateRename": MessageLookupByLibrary.simpleMessage("重命名聚合"),
    "aggregateScriptAfter": MessageLookupByLibrary.simpleMessage("合并后（推荐）"),
    "aggregateScriptAfterDesc": MessageLookupByLibrary.simpleMessage(
      "先合并全部节点，再对合并后的配置统一执行一次覆写脚本",
    ),
    "aggregateScriptBefore": MessageLookupByLibrary.simpleMessage("合并前"),
    "aggregateScriptOff": MessageLookupByLibrary.simpleMessage("当前未启用覆写脚本"),
    "aggregateScriptSees": m14,
    "aggregateScriptTiming": MessageLookupByLibrary.simpleMessage("脚本执行时机"),
    "aggregateSharedSettings": MessageLookupByLibrary.simpleMessage(
      "多个聚合当前共享同一套合并设置",
    ),
    "aggregateSkippedProviders": m15,
    "aggregateSourceInUse": m16,
    "aggregateSourceMissing": MessageLookupByLibrary.simpleMessage("源订阅已缺失"),
    "aggregateStats": m17,
    "aggregateStatsFailed": MessageLookupByLibrary.simpleMessage("无法读取该订阅"),
    "aggregateTitle": MessageLookupByLibrary.simpleMessage("聚合订阅"),
    "ago": MessageLookupByLibrary.simpleMessage("前"),
    "agree": MessageLookupByLibrary.simpleMessage("同意"),
    "allApps": MessageLookupByLibrary.simpleMessage("所有应用"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("已分配"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("允许绕过VPN"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage("开启后部分应用可绕过 VPN"),
    "allowLan": MessageLookupByLibrary.simpleMessage("局域网代理"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage("允许通过局域网访问代理"),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage("当前应用已在白名单内"),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage("标题按钮"),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "始终显示右上角的标题栏按钮",
    ),
    "amneziaObfsParams": MessageLookupByLibrary.simpleMessage(
      "AmneziaWG 2/3 混淆参数 (Jc / Jmin / Jmax / S1 / S2 / H1-H4)",
    ),
    "app": MessageLookupByLibrary.simpleMessage("应用"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage("应用访问控制"),
    "appDesc": MessageLookupByLibrary.simpleMessage("处理应用相关设置"),
    "application": MessageLookupByLibrary.simpleMessage("应用程序"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage("修改应用程序设置"),
    "ascending": MessageLookupByLibrary.simpleMessage("升序"),
    "authorized": MessageLookupByLibrary.simpleMessage("已授权"),
    "auto": MessageLookupByLibrary.simpleMessage("自动"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("自动检查更新"),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage("应用启动时自动检查更新"),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage("自动关闭连接"),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "切换节点后自动关闭连接",
    ),
    "autoDelayTest": MessageLookupByLibrary.simpleMessage("启动后自动延迟测速"),
    "autoDelayTestDesc": MessageLookupByLibrary.simpleMessage(
      "服务启动成功后，自动对当前节点或链路做一次延迟测试",
    ),
    "autoInjectGroups": MessageLookupByLibrary.simpleMessage("注入策略组"),
    "autoInjectGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "将已启用的落地代理加入策略组",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("开机启动"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage("跟随系统自启动"),
    "autoRun": MessageLookupByLibrary.simpleMessage("自动连接"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage("应用打开后自动连接"),
    "autoScroll": MessageLookupByLibrary.simpleMessage("自动滚动"),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage("自动设置系统 DNS"),
    "autoSetSystemDnsUnsupported": MessageLookupByLibrary.simpleMessage(
      "自动设置 DNS 需要 systemd-resolved（resolvectl），当前系统没有。",
    ),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("自动更新"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage("自动更新间隔（分钟）"),
    "back": MessageLookupByLibrary.simpleMessage("返回"),
    "backup": MessageLookupByLibrary.simpleMessage("备份"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage("备份与恢复"),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "通过 WebDAV 或本地同步数据",
    ),
    "backupCheckDetails": MessageLookupByLibrary.simpleMessage("检查详情"),
    "backupDeviceAccess": MessageLookupByLibrary.simpleMessage(
      "设备密钥仅限本机。换机后需重新授权组网和受保护的 WebDAV 账户。",
    ),
    "backupManualConflict": MessageLookupByLibrary.simpleMessage(
      "本机来源冲突，无法合并。替换会覆盖这些来源。",
    ),
    "backupManualRestorable": MessageLookupByLibrary.simpleMessage(
      "可恢复的手动节点来源",
    ),
    "backupManualSkipped": MessageLookupByLibrary.simpleMessage(
      "无法迁移 · 找不到唯一匹配的节点",
    ),
    "backupPartialHint": MessageLookupByLibrary.simpleMessage(
      "仅合并通过检查的订阅。跳过异常订阅、聚合、脚本和其他设置。",
    ),
    "backupPassword": MessageLookupByLibrary.simpleMessage("备份密码"),
    "backupPreviewValidProfiles": MessageLookupByLibrary.simpleMessage(
      "预览可用订阅",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("备份成功"),
    "basicConfig": MessageLookupByLibrary.simpleMessage("内核配置"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage("全局修改内核配置"),
    "batchCheckingProgress": m18,
    "batchImportLinks": MessageLookupByLibrary.simpleMessage("批量导入链接"),
    "batchImportParseFailed": MessageLookupByLibrary.simpleMessage(
      "未能解析到有效节点链接，请核对格式",
    ),
    "batchImportPasteHint": MessageLookupByLibrary.simpleMessage(
      "在此粘贴节点分享链接或节点配置 (YAML/JSON)...",
    ),
    "batchImportShareLinks": MessageLookupByLibrary.simpleMessage("批量导入分享链接"),
    "batchImportSuccess": m19,
    "batchImportSupportHint": MessageLookupByLibrary.simpleMessage(
      "支持单条/多行链接或 YAML/JSON 节点片段：",
    ),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage("电池优化"),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "请求安卓电池优化白名单权限",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("绑定"),
    "blacklist": MessageLookupByLibrary.simpleMessage("黑名单"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("黑名单模式"),
    "blockComment": MessageLookupByLibrary.simpleMessage("注释"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("排除域名"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage("仅在系统代理启用时生效"),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage("绕过私有网络"),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "自动绕过私有网络 IP 地址",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("缓存算法"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage("缓存已损坏，是否清空？"),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage("相机权限被拒绝"),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "扫描二维码需要相机权限，请在设置中授予相机权限。",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("取消"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage("取消过滤系统应用"),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("取消全选"),
    "cardFollowMain": MessageLookupByLibrary.simpleMessage("跟随主选择"),
    "cardHopValue": m20,
    "cardNodeSelect": MessageLookupByLibrary.simpleMessage("节点选择"),
    "cardSelect": MessageLookupByLibrary.simpleMessage("选择"),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("全部"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("国内直连"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("加密货币"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage("开发者"),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("游戏中心"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("社区平台"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("流媒体"),
    "chainAddRelay": MessageLookupByLibrary.simpleMessage("添加中转服务器"),
    "chainAddRelayDesc": MessageLookupByLibrary.simpleMessage(
      "在现有链路末端、落地出口之前插入一级中转",
    ),
    "chainAvgLatency": MessageLookupByLibrary.simpleMessage("平均延迟"),
    "chainCreateSupportPackage": MessageLookupByLibrary.simpleMessage("创建支持包"),
    "chainCreatingPackage": MessageLookupByLibrary.simpleMessage("创建中…"),
    "chainDecisionSupport": MessageLookupByLibrary.simpleMessage("决策支持"),
    "chainDelete": MessageLookupByLibrary.simpleMessage("删除"),
    "chainDeleteHop": MessageLookupByLibrary.simpleMessage("删除这一跳"),
    "chainDeviceSide": MessageLookupByLibrary.simpleMessage("设备端"),
    "chainDiagnosticPackage": MessageLookupByLibrary.simpleMessage("诊断包"),
    "chainDiagnosticTitle": MessageLookupByLibrary.simpleMessage("链式诊断"),
    "chainDiagnostics": MessageLookupByLibrary.simpleMessage("诊断信息"),
    "chainDiagnosticsFailed": MessageLookupByLibrary.simpleMessage(
      "上次探测失败，展开可看它到底测了什么。",
    ),
    "chainDiagnosticsOk": MessageLookupByLibrary.simpleMessage(
      "已探测过，展开可看它用的拓扑。",
    ),
    "chainDialerValue": m21,
    "chainDisabled": MessageLookupByLibrary.simpleMessage("未启用"),
    "chainEdit": MessageLookupByLibrary.simpleMessage("编辑"),
    "chainEditLanding": MessageLookupByLibrary.simpleMessage("编辑落地代理"),
    "chainEnabled": MessageLookupByLibrary.simpleMessage("已成功启用链式代理模式"),
    "chainEnterServer": MessageLookupByLibrary.simpleMessage("请先输入服务器地址"),
    "chainEnterServerHint": MessageLookupByLibrary.simpleMessage("请输入服务器地址"),
    "chainEventsLabel": MessageLookupByLibrary.simpleMessage("事件"),
    "chainExportReport": MessageLookupByLibrary.simpleMessage("导出报告"),
    "chainExporting": MessageLookupByLibrary.simpleMessage("导出中…"),
    "chainFailed": MessageLookupByLibrary.simpleMessage("失败"),
    "chainFailuresLabel": MessageLookupByLibrary.simpleMessage("失败"),
    "chainFollowMain": MessageLookupByLibrary.simpleMessage("跟随主选择"),
    "chainGeneratedOn": MessageLookupByLibrary.simpleMessage("生成于"),
    "chainHealthLabel": MessageLookupByLibrary.simpleMessage("健康"),
    "chainHealthScore": MessageLookupByLibrary.simpleMessage("健康评分"),
    "chainHelpHop": MessageLookupByLibrary.simpleMessage(
      "• 前置跳板 (Hop)：由本机连接的首级中继节点，负责第一级网络中转。",
    ),
    "chainHelpMultiHop": MessageLookupByLibrary.simpleMessage(
      "• 多跳链路传输：通过前置跳板与落地节点分级路由，实现流量分层转发与网络拓扑解耦。",
    ),
    "chainHelpTitle": MessageLookupByLibrary.simpleMessage("什么是前置跳板与落地节点？"),
    "chainHopExitNode": MessageLookupByLibrary.simpleMessage("第三跳（出口节点）"),
    "chainHopIncomplete": MessageLookupByLibrary.simpleMessage(
      "三跳链路未完整：请选择中转节点与出口节点",
    ),
    "chainHopMode": MessageLookupByLibrary.simpleMessage("链路跳数"),
    "chainHopModeDesc": MessageLookupByLibrary.simpleMessage(
      "二跳为「前置跳板 → 落地出口」；三跳额外插入一个中转节点",
    ),
    "chainHopNotSelected": MessageLookupByLibrary.simpleMessage("未选择"),
    "chainHopRelayNode": MessageLookupByLibrary.simpleMessage("第二跳（中转节点）"),
    "chainHopUnavailable": MessageLookupByLibrary.simpleMessage(
      "无法读取当前可用节点列表，未能完成节点可用性校验",
    ),
    "chainInheritDefault": MessageLookupByLibrary.simpleMessage("留空则继承全局默认跳板"),
    "chainIntelAnalytics": MessageLookupByLibrary.simpleMessage("智能分析"),
    "chainIpOrDomain": MessageLookupByLibrary.simpleMessage("IP 或域名"),
    "chainLandingProxyNone": MessageLookupByLibrary.simpleMessage("默认 (无)"),
    "chainMainTargets": MessageLookupByLibrary.simpleMessage("主流目标服务连通性"),
    "chainNeedLanding": MessageLookupByLibrary.simpleMessage(
      "请先添加并启用至少一个落地代理节点",
    ),
    "chainNoMatch": MessageLookupByLibrary.simpleMessage("当前筛选条件下没有节点"),
    "chainNoResidential": MessageLookupByLibrary.simpleMessage("尚未配置落地住宅节点"),
    "chainNodeDeviceApp": MessageLookupByLibrary.simpleMessage("设备应用"),
    "chainNodeGroupNodes": MessageLookupByLibrary.simpleMessage("本组节点"),
    "chainNodeLocal": MessageLookupByLibrary.simpleMessage("本机"),
    "chainNodePreProxy": MessageLookupByLibrary.simpleMessage("前置代理"),
    "chainNodeReliability": MessageLookupByLibrary.simpleMessage("节点可靠性"),
    "chainNodeSubscription": MessageLookupByLibrary.simpleMessage("订阅节点"),
    "chainNoneDirect": MessageLookupByLibrary.simpleMessage("无（直连订阅节点）"),
    "chainNotProbed": MessageLookupByLibrary.simpleMessage(
      "尚未探测：颜色仅表示配置，不代表链路健康",
    ),
    "chainOpenFolder": MessageLookupByLibrary.simpleMessage("打开文件夹"),
    "chainOptional": MessageLookupByLibrary.simpleMessage("可选"),
    "chainPackageReady": MessageLookupByLibrary.simpleMessage("包已就绪"),
    "chainPartialProbe": MessageLookupByLibrary.simpleMessage(
      "部分链路缺少探测结果：未探测的节点保持中性色",
    ),
    "chainPreProxyNone": MessageLookupByLibrary.simpleMessage("直连 (无)"),
    "chainProbeNow": MessageLookupByLibrary.simpleMessage("探测链路"),
    "chainProbePassed": MessageLookupByLibrary.simpleMessage(
      "逐跳探测通过；端到端出口可用性请以实际访问为准",
    ),
    "chainProbeResult": MessageLookupByLibrary.simpleMessage("探测结果"),
    "chainProbing": MessageLookupByLibrary.simpleMessage("链路探测中…"),
    "chainProtocolWarning": MessageLookupByLibrary.simpleMessage(
      "协议限制：reality / shadowtls / hy2 / tuic 这类协议经中转时可能连不通，也测不出延迟；中转出口建议用 ss / vmess / socks5。",
    ),
    "chainProxy": MessageLookupByLibrary.simpleMessage("链式代理"),
    "chainProxyDesc": MessageLookupByLibrary.simpleMessage("配置前置跳板与落地静态住宅IP代理"),
    "chainReady": MessageLookupByLibrary.simpleMessage("已就绪"),
    "chainRelayIndex": m22,
    "chainResetFilter": MessageLookupByLibrary.simpleMessage("重置筛选"),
    "chainResidentialExample": MessageLookupByLibrary.simpleMessage(
      "例：美国家庭住宅IP 01",
    ),
    "chainResidentialIp": m23,
    "chainSearchNode": MessageLookupByLibrary.simpleMessage("搜索节点"),
    "chainShareLabel": MessageLookupByLibrary.simpleMessage("分享"),
    "chainSpeedTest": MessageLookupByLibrary.simpleMessage("测速"),
    "chainSupportTitle": MessageLookupByLibrary.simpleMessage("链式支持"),
    "chainTargetNet": MessageLookupByLibrary.simpleMessage("目标网络"),
    "chainTimeout": MessageLookupByLibrary.simpleMessage("超时"),
    "chainTopFailureReason": MessageLookupByLibrary.simpleMessage("主要失败原因"),
    "chainTopology": MessageLookupByLibrary.simpleMessage("动态链路拓扑"),
    "chainTopologyPreview": MessageLookupByLibrary.simpleMessage("链式路由拓扑预览"),
    "changesAdded": MessageLookupByLibrary.simpleMessage("新增"),
    "changesAfterCount": MessageLookupByLibrary.simpleMessage("更新后节点（比较范围）"),
    "changesBeforeCount": MessageLookupByLibrary.simpleMessage("更新前节点（比较范围）"),
    "changesCategoryAlpn": MessageLookupByLibrary.simpleMessage("ALPN 配置发生变化"),
    "changesCategoryAuthentication": MessageLookupByLibrary.simpleMessage(
      "认证配置发生变化",
    ),
    "changesCategoryDialer": MessageLookupByLibrary.simpleMessage(
      "拨号或前置配置引用发生变化",
    ),
    "changesCategoryGrpc": MessageLookupByLibrary.simpleMessage("gRPC 配置发生变化"),
    "changesCategoryOther": MessageLookupByLibrary.simpleMessage("节点配置已变化"),
    "changesCategoryPort": MessageLookupByLibrary.simpleMessage("端口发生变化"),
    "changesCategoryProtocol": MessageLookupByLibrary.simpleMessage("协议类型发生变化"),
    "changesCategoryReality": MessageLookupByLibrary.simpleMessage(
      "Reality 配置发生变化",
    ),
    "changesCategoryServer": MessageLookupByLibrary.simpleMessage("服务器地址发生变化"),
    "changesCategorySni": MessageLookupByLibrary.simpleMessage("SNI 配置发生变化"),
    "changesCategoryTls": MessageLookupByLibrary.simpleMessage("TLS 配置发生变化"),
    "changesCategoryTransport": MessageLookupByLibrary.simpleMessage(
      "传输协议配置发生变化",
    ),
    "changesCategoryUdp": MessageLookupByLibrary.simpleMessage("UDP 配置发生变化"),
    "changesCategoryWebSocket": MessageLookupByLibrary.simpleMessage(
      "WebSocket 配置发生变化",
    ),
    "changesEncrypted": MessageLookupByLibrary.simpleMessage("加密配置：无法安全比较"),
    "changesFilterScope": m24,
    "changesFirstImport": MessageLookupByLibrary.simpleMessage("首次更新：没有旧版本基线"),
    "changesFound": MessageLookupByLibrary.simpleMessage("订阅节点有变化"),
    "changesGroupOrder": MessageLookupByLibrary.simpleMessage("策略组顺序已变化"),
    "changesGroups": MessageLookupByLibrary.simpleMessage("策略组有变化"),
    "changesImpact": MessageLookupByLibrary.simpleMessage("可能的使用影响"),
    "changesImpactScope": MessageLookupByLibrary.simpleMessage(
      "以上仅为静态提示。保存的选择不代表实际运行节点或运行故障；未修改任何选择或规则。",
    ),
    "changesInvalidBaseline": MessageLookupByLibrary.simpleMessage("旧配置无法可靠比较"),
    "changesManualKept": MessageLookupByLibrary.simpleMessage("手动节点已保留"),
    "changesManualMatchUnknown": MessageLookupByLibrary.simpleMessage(
      "部分节点与已保存的手动节点相同，因此无法确认节点总数及变化。",
    ),
    "changesMissingBaseline": MessageLookupByLibrary.simpleMessage(
      "旧配置不存在，变化情况未知",
    ),
    "changesModified": MessageLookupByLibrary.simpleMessage("配置变化"),
    "changesNoMatches": MessageLookupByLibrary.simpleMessage("没有匹配的变化详情"),
    "changesNoRetainedMatches": MessageLookupByLibrary.simpleMessage(
      "已保留的详情中没有匹配项；其他变化可能超出详情保留上限。",
    ),
    "changesNone": MessageLookupByLibrary.simpleMessage("节点无变化"),
    "changesOrderOnly": MessageLookupByLibrary.simpleMessage("仅节点或策略组顺序变化"),
    "changesPartial": MessageLookupByLibrary.simpleMessage("部分比较：仅包含能够可靠比较的内容"),
    "changesPreviousName": m25,
    "changesPrivateNode": MessageLookupByLibrary.simpleMessage("已隐藏节点名称"),
    "changesProviderDefinitions": MessageLookupByLibrary.simpleMessage(
      "Provider 定义有变化；未额外获取或比较其内部节点。",
    ),
    "changesReferences": MessageLookupByLibrary.simpleMessage("静态引用可能需要检查"),
    "changesRemoved": MessageLookupByLibrary.simpleMessage("移除"),
    "changesRenamed": MessageLookupByLibrary.simpleMessage("名称变化"),
    "changesResourceLimit": MessageLookupByLibrary.simpleMessage(
      "达到比较资源上限，变化情况未知",
    ),
    "changesSavedModified": MessageLookupByLibrary.simpleMessage(
      "保存的选择引用了配置变化节点",
    ),
    "changesSavedRemoved": MessageLookupByLibrary.simpleMessage(
      "保存的选择可能引用已移除节点",
    ),
    "changesScope": MessageLookupByLibrary.simpleMessage(
      "仅比较订阅文件中可可靠识别的内联节点；不包含 Provider 内部节点、脚本、覆写及实际运行配置。",
    ),
    "changesSelectionImpactUnknown": MessageLookupByLibrary.simpleMessage(
      "无法确认对已保存选择的影响。",
    ),
    "changesSourceChanged": MessageLookupByLibrary.simpleMessage(
      "来源已改变，此比较不再代表当前来源",
    ),
    "changesSyncFound": m26,
    "changesSyncNone": MessageLookupByLibrary.simpleMessage("订阅同步完成，节点无变化"),
    "changesTitle": MessageLookupByLibrary.simpleMessage("订阅变化"),
    "changesTotals": m27,
    "changesTruncated": m28,
    "changesUnavailable": MessageLookupByLibrary.simpleMessage("更新完成，变化比较不可用"),
    "changesView": MessageLookupByLibrary.simpleMessage("查看变化"),
    "checkError": MessageLookupByLibrary.simpleMessage("检测失败"),
    "checkFailed": MessageLookupByLibrary.simpleMessage("超时"),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage("请先添加配置"),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("检查更新"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage("当前应用已经是最新版了"),
    "checkUpdatePrerelease": MessageLookupByLibrary.simpleMessage("预览版"),
    "checkUpdateStable": MessageLookupByLibrary.simpleMessage("正式版"),
    "checking": MessageLookupByLibrary.simpleMessage("检测中..."),
    "cipher": MessageLookupByLibrary.simpleMessage("加密方式"),
    "cipherLabel": MessageLookupByLibrary.simpleMessage("加密方式"),
    "circle": MessageLookupByLibrary.simpleMessage("圆环流转"),
    "clear": MessageLookupByLibrary.simpleMessage("清空"),
    "clearCacheDesc": MessageLookupByLibrary.simpleMessage(
      "是否需要清理 FakeIP & DNS 缓存？",
    ),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("清理缓存"),
    "clearData": MessageLookupByLibrary.simpleMessage("清除数据"),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "此操作将会重置应用程序, 请注意备份, 确定要继续吗？",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage("危险操作"),
    "clearInvalidProxies": MessageLookupByLibrary.simpleMessage("清理不可用节点"),
    "clearedInvalidCount": m29,
    "clipboard": MessageLookupByLibrary.simpleMessage("剪切板"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage("自动获取剪切板订阅链接"),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("导出剪贴板"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("剪贴板导入"),
    "close": MessageLookupByLibrary.simpleMessage("关闭"),
    "closeAll": MessageLookupByLibrary.simpleMessage("关闭全部"),
    "color": MessageLookupByLibrary.simpleMessage("颜色"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("配色方案"),
    "colorSourceSystemUnavailable": MessageLookupByLibrary.simpleMessage(
      "莫奈取色需要 Android 12 及以上，当前设备会回退到系统强调色",
    ),
    "columns": MessageLookupByLibrary.simpleMessage("列数"),
    "compatible": MessageLookupByLibrary.simpleMessage("兼容模式"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "开启将失去部分应用能力，获得全量的 Clash 支持",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage("并发限制"),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage(
      "每批同时测速的节点数量，最多 50 个。低性能设备建议 8–16。",
    ),
    "configAggregateStage": MessageLookupByLibrary.simpleMessage("聚合生成"),
    "configAppliedAt": MessageLookupByLibrary.simpleMessage("Core 上次接受"),
    "configCandidate": MessageLookupByLibrary.simpleMessage("待应用预览"),
    "configConstraints": MessageLookupByLibrary.simpleMessage("客户端约束"),
    "configHistoryChooseSection": MessageLookupByLibrary.simpleMessage(
      "请至少选择一个有变化的配置段。",
    ),
    "configHistoryClear": MessageLookupByLibrary.simpleMessage("清除历史"),
    "configHistoryClearConfirm": MessageLookupByLibrary.simpleMessage(
      "删除此订阅的全部恢复点？",
    ),
    "configHistoryCompareVersions": MessageLookupByLibrary.simpleMessage(
      "对比版本",
    ),
    "configHistoryConflictWarning": MessageLookupByLibrary.simpleMessage(
      "前置规则或缺失的策略组可能影响行为；此处不会模拟复杂规则匹配。",
    ),
    "configHistoryCreate": MessageLookupByLibrary.simpleMessage("创建恢复点"),
    "configHistoryCreated": MessageLookupByLibrary.simpleMessage("已创建恢复点。"),
    "configHistoryCurrentVersion": MessageLookupByLibrary.simpleMessage("当前版本"),
    "configHistoryDelete": MessageLookupByLibrary.simpleMessage("删除恢复点"),
    "configHistoryDeleteConfirm": MessageLookupByLibrary.simpleMessage(
      "删除此恢复点？",
    ),
    "configHistoryDescription": MessageLookupByLibrary.simpleMessage(
      "历史记录按此订阅隔离，仅保存本地规则和 DNS 覆写，不保存订阅内容、Provider 或脚本。",
    ),
    "configHistoryDnsRequiresActive": MessageLookupByLibrary.simpleMessage(
      "只有当前启用的订阅可以恢复 DNS。",
    ),
    "configHistoryEmpty": MessageLookupByLibrary.simpleMessage("暂无恢复点"),
    "configHistoryIdentityChanged": MessageLookupByLibrary.simpleMessage(
      "订阅已变化，请重新加载历史记录后再恢复。",
    ),
    "configHistoryLoadFailed": MessageLookupByLibrary.simpleMessage(
      "无法读取配置历史。",
    ),
    "configHistoryNoDifference": MessageLookupByLibrary.simpleMessage(
      "此配置段没有变化。",
    ),
    "configHistoryOperationBeforeChange": MessageLookupByLibrary.simpleMessage(
      "配置变更前",
    ),
    "configHistoryOperationManual": MessageLookupByLibrary.simpleMessage(
      "手动恢复点",
    ),
    "configHistoryOperationRestore": MessageLookupByLibrary.simpleMessage(
      "恢复后",
    ),
    "configHistoryPreviewImpact": MessageLookupByLibrary.simpleMessage(
      "只会更改所选的用户管理配置段，不会替换订阅、Provider、脚本或 Core 运行状态。",
    ),
    "configHistoryPreviewTitle": MessageLookupByLibrary.simpleMessage("确认恢复内容"),
    "configHistoryRestoreSelected": MessageLookupByLibrary.simpleMessage(
      "恢复所选配置段",
    ),
    "configHistoryRestoreSuccess": MessageLookupByLibrary.simpleMessage(
      "已恢复所选配置段。",
    ),
    "configHistorySavedVersion": MessageLookupByLibrary.simpleMessage("历史版本"),
    "configHistoryScriptRulesBlocked": MessageLookupByLibrary.simpleMessage(
      "当前覆写脚本正在管理这些规则，不能用本地历史替换。",
    ),
    "configHistorySectionDns": MessageLookupByLibrary.simpleMessage(
      "本地 DNS 覆写",
    ),
    "configHistorySectionRules": MessageLookupByLibrary.simpleMessage("本地规则"),
    "configHistorySelectTwoVersions": MessageLookupByLibrary.simpleMessage(
      "选择两个版本进行对比。",
    ),
    "configHistorySource": MessageLookupByLibrary.simpleMessage("来源"),
    "configHistorySourceAutomatic": MessageLookupByLibrary.simpleMessage(
      "变更前自动保存",
    ),
    "configHistorySourceManual": MessageLookupByLibrary.simpleMessage("由你创建"),
    "configHistorySourceRestore": MessageLookupByLibrary.simpleMessage("配置恢复"),
    "configHistoryTitle": MessageLookupByLibrary.simpleMessage("配置历史"),
    "configPrivateDns": MessageLookupByLibrary.simpleMessage("私人 DNS 保护"),
    "configTrail": MessageLookupByLibrary.simpleMessage("配置来源"),
    "configTrailHint": MessageLookupByLibrary.simpleMessage(
      "后续修改优先。预览不展开 Provider，也不执行脚本。",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("确定"),
    "confirmClearInvalid": MessageLookupByLibrary.simpleMessage(
      "确定清理所有检测为不可用的住宅 IP 吗？",
    ),
    "confirmDelete": MessageLookupByLibrary.simpleMessage("确认删除"),
    "confirmDeleteNodeMsg": m30,
    "confirmImport": MessageLookupByLibrary.simpleMessage("确认导入"),
    "confirmPassword": MessageLookupByLibrary.simpleMessage("确认密码"),
    "connection": MessageLookupByLibrary.simpleMessage("活跃连接"),
    "connectionAdvanced": MessageLookupByLibrary.simpleMessage("高级连接信息"),
    "connectionAwaitingCheck": MessageLookupByLibrary.simpleMessage("网络尚待验证"),
    "connectionBrowser": MessageLookupByLibrary.simpleMessage("浏览器环境"),
    "connectionBrowserRequired": MessageLookupByLibrary.simpleMessage(
      "需要浏览器配合 · 未检测",
    ),
    "connectionCheckScope": MessageLookupByLibrary.simpleMessage(
      "延迟与网络检测仅代表所测路径；最近 IP 结果可能早于节点切换。",
    ),
    "connectionConnected": MessageLookupByLibrary.simpleMessage("已连接"),
    "connectionCurrentNode": MessageLookupByLibrary.simpleMessage("当前节点"),
    "connectionDetails": MessageLookupByLibrary.simpleMessage("连接详情"),
    "connectionDetectedAt": MessageLookupByLibrary.simpleMessage("检测时间"),
    "connectionDeviceZone": MessageLookupByLibrary.simpleMessage("设备时区"),
    "connectionDirectScope": MessageLookupByLibrary.simpleMessage(
      "本次检测使用设备网络直连，不代表代理出口。",
    ),
    "connectionDisabled": MessageLookupByLibrary.simpleMessage("已关闭"),
    "connectionDisconnected": MessageLookupByLibrary.simpleMessage("未连接"),
    "connectionDns": MessageLookupByLibrary.simpleMessage("DNS 解析"),
    "connectionDnsConfig": MessageLookupByLibrary.simpleMessage("DNS 覆写摘要"),
    "connectionDnsLookup": MessageLookupByLibrary.simpleMessage("查询 DNS"),
    "connectionDnsScope": MessageLookupByLibrary.simpleMessage(
      "只验证本次域名、记录类型和所选解析源，不代表 DNS 泄漏检测。",
    ),
    "connectionDomesticScope": MessageLookupByLibrary.simpleMessage(
      "国内接口检测结果，使用当前网络规则。",
    ),
    "connectionDownload": MessageLookupByLibrary.simpleMessage("下载速度"),
    "connectionDuration": MessageLookupByLibrary.simpleMessage("连接时长"),
    "connectionEnabled": MessageLookupByLibrary.simpleMessage("已开启"),
    "connectionEnvironment": MessageLookupByLibrary.simpleMessage("网络环境一致性"),
    "connectionExit": MessageLookupByLibrary.simpleMessage("网络出口"),
    "connectionExitScope": MessageLookupByLibrary.simpleMessage(
      "仅代表检测请求的出口；规则模式下其他流量可能使用不同路径。",
    ),
    "connectionExitZone": MessageLookupByLibrary.simpleMessage("出口推定时区"),
    "connectionHealth": MessageLookupByLibrary.simpleMessage("连接健康"),
    "connectionKnownTopology": MessageLookupByLibrary.simpleMessage(
      "已配置拓扑 · 不代表链路已验证",
    ),
    "connectionLastIp": MessageLookupByLibrary.simpleMessage("最近网络检测 IP"),
    "connectionLimited": MessageLookupByLibrary.simpleMessage("连接受限"),
    "connectionNoSelection": MessageLookupByLibrary.simpleMessage("尚未选择节点"),
    "connectionNoSnapshot": MessageLookupByLibrary.simpleMessage("尚无运行快照"),
    "connectionObserved": MessageLookupByLibrary.simpleMessage("检测结果"),
    "connectionOffsetEstimate": MessageLookupByLibrary.simpleMessage(
      "按检测时的偏移估算",
    ),
    "connectionOpenDetails": MessageLookupByLibrary.simpleMessage("查看详情了解错误"),
    "connectionOperationFailed": MessageLookupByLibrary.simpleMessage("操作失败"),
    "connectionPathVerified": MessageLookupByLibrary.simpleMessage("已验证检测路径可用"),
    "connectionProfileDns": MessageLookupByLibrary.simpleMessage(
      "遵循配置与脚本；未读取运行时 DNS",
    ),
    "connectionProxyPath": MessageLookupByLibrary.simpleMessage("代理链路"),
    "connectionRefresh": MessageLookupByLibrary.simpleMessage("重新检测"),
    "connectionRegion": MessageLookupByLibrary.simpleMessage("出口地区"),
    "connectionResolvedNode": MessageLookupByLibrary.simpleMessage("当前解析节点"),
    "connectionSameZone": MessageLookupByLibrary.simpleMessage("当前偏移相同"),
    "connectionSource": MessageLookupByLibrary.simpleMessage("数据来源"),
    "connectionStale": MessageLookupByLibrary.simpleMessage("上次检测 · 已过期"),
    "connectionStatus": MessageLookupByLibrary.simpleMessage("连接状态"),
    "connectionTakeover": MessageLookupByLibrary.simpleMessage("系统网络接管"),
    "connectionUntested": MessageLookupByLibrary.simpleMessage("未检测"),
    "connectionUpload": MessageLookupByLibrary.simpleMessage("上传速度"),
    "connectionZoneDifference": MessageLookupByLibrary.simpleMessage("时区偏差"),
    "connectionZoneNote": MessageLookupByLibrary.simpleMessage(
      "根据出口定位推定，时区不同不代表泄漏。",
    ),
    "connectionZoneUnknown": MessageLookupByLibrary.simpleMessage("无法确定"),
    "connections": MessageLookupByLibrary.simpleMessage("连接"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage("查看当前连接数据"),
    "connectionsSort": MessageLookupByLibrary.simpleMessage("连接排序"),
    "connectivity": MessageLookupByLibrary.simpleMessage("连通性："),
    "contactMe": MessageLookupByLibrary.simpleMessage("联系我"),
    "content": MessageLookupByLibrary.simpleMessage("内容"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("内容主题"),
    "continent": MessageLookupByLibrary.simpleMessage("大洲"),
    "controlNextStart": MessageLookupByLibrary.simpleMessage("服务未启动 · 下次启动时生效"),
    "controlSecret": MessageLookupByLibrary.simpleMessage("控制密码"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "RESTful API 的访问密码",
    ),
    "controllerPortFallback": MessageLookupByLibrary.simpleMessage("控制器端口避让"),
    "controllerPortFallbackDesc": MessageLookupByLibrary.simpleMessage(
      "启动时 9090 被占用就换一个空闲端口，否则通知栏卡片会连不上内核。",
    ),
    "copiedPackageName": MessageLookupByLibrary.simpleMessage("已复制包名"),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage("已复制到剪贴板"),
    "copy": MessageLookupByLibrary.simpleMessage("复制"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("复制环境变量"),
    "copyLink": MessageLookupByLibrary.simpleMessage("复制链接"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("复制成功"),
    "core": MessageLookupByLibrary.simpleMessage("内核"),
    "coreAutoRestart": MessageLookupByLibrary.simpleMessage("内核意外退出，正在自动重启"),
    "coreAutoRestartFailed": MessageLookupByLibrary.simpleMessage(
      "内核反复退出，已停止自动重启",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("已连接"),
    "coreInfo": MessageLookupByLibrary.simpleMessage("内核信息"),
    "coreStatus": MessageLookupByLibrary.simpleMessage("内核负载详情"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("已挂起"),
    "country": MessageLookupByLibrary.simpleMessage("区域"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("国家 / 地区"),
    "crashTest": MessageLookupByLibrary.simpleMessage("崩溃测试"),
    "create": MessageLookupByLibrary.simpleMessage("创建"),
    "createEmptyGroup": MessageLookupByLibrary.simpleMessage("新建空白分组"),
    "createEmptyGroupDesc": MessageLookupByLibrary.simpleMessage(
      "创建一个新的空白配置，支持手动录入与管理全协议自建节点",
    ),
    "createEmptyGroupHint": MessageLookupByLibrary.simpleMessage(
      "创建空白分组后，您可以手动录入各协议节点或一键批量导入分享链接。",
    ),
    "createGroupFailed": m31,
    "createGroupSuccess": m32,
    "creationTime": MessageLookupByLibrary.simpleMessage("创建时间"),
    "custom": MessageLookupByLibrary.simpleMessage("自定义"),
    "customConfigHintText": MessageLookupByLibrary.simpleMessage(
      "在此输入或粘贴完整的节点 YAML 或 JSON 配置片段：",
    ),
    "customConfigLabel": MessageLookupByLibrary.simpleMessage(
      "自定义配置 (YAML / JSON)",
    ),
    "customConfigNode": MessageLookupByLibrary.simpleMessage("自定义配置节点"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage("个性化标题"),
    "customLandingProxyName": MessageLookupByLibrary.simpleMessage("自定义落地节点名称"),
    "customNodesDefaultName": MessageLookupByLibrary.simpleMessage("自建节点"),
    "customPreProxyName": MessageLookupByLibrary.simpleMessage("自定义前置节点名称"),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage("自定义规则开关"),
    "customUrl": MessageLookupByLibrary.simpleMessage("自定义URL"),
    "cut": MessageLookupByLibrary.simpleMessage("剪切"),
    "dark": MessageLookupByLibrary.simpleMessage("深色"),
    "darkIcon": MessageLookupByLibrary.simpleMessage("深色图标"),
    "darkIconDesc": MessageLookupByLibrary.simpleMessage("手动切换深色系桌面 APP 图标"),
    "dashboard": MessageLookupByLibrary.simpleMessage("首页"),
    "davOldKeyNotRemoved": MessageLookupByLibrary.simpleMessage(
      "设置已保存，但未能从密钥库移除旧的 WebDAV 密码。",
    ),
    "davProtectPassword": MessageLookupByLibrary.simpleMessage("将密码存入本机密钥库"),
    "davVaultAddress": MessageLookupByLibrary.simpleMessage(
      "请使用不含账号密码、查询参数或片段的地址。",
    ),
    "davVaultUnavailable": MessageLookupByLibrary.simpleMessage(
      "无法验证密钥库访问权限。请解锁后重试。",
    ),
    "days": m33,
    "dedicatedGroup": MessageLookupByLibrary.simpleMessage("创建专属链式代理组"),
    "dedicatedGroupDesc": MessageLookupByLibrary.simpleMessage(
      "在代理页面生成「🔗 链式代理」独立策略组卡片",
    ),
    "defaultDialerProxy": MessageLookupByLibrary.simpleMessage("默认前置跳板"),
    "defaultDialerProxyDesc": MessageLookupByLibrary.simpleMessage(
      "落地代理默认使用的前置节点或策略组（推荐设置为节点选择组）",
    ),
    "defaultGateway": MessageLookupByLibrary.simpleMessage("默认网关"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("默认域名服务器"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "用于解析 DNS 服务器",
    ),
    "defaultSort": MessageLookupByLibrary.simpleMessage("按默认排序"),
    "defaultText": MessageLookupByLibrary.simpleMessage("默认"),
    "delay": MessageLookupByLibrary.simpleMessage("延迟"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("延迟动画"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage("自定义测试过程中的动画显示"),
    "delaySort": MessageLookupByLibrary.simpleMessage("按延迟排序"),
    "delete": MessageLookupByLibrary.simpleMessage("删除"),
    "deleteMultipTip": m34,
    "deleteNode": MessageLookupByLibrary.simpleMessage("删除节点"),
    "deleteTip": m35,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage("删除转发"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Fluxora 基于强大灵活的 Mihomo (Clash.Meta) 代理内核，致力于更好的体验，我们的愿景: 清晰的路由，平静的掌控",
    ),
    "descending": MessageLookupByLibrary.simpleMessage("降序"),
    "destination": MessageLookupByLibrary.simpleMessage("目标地址"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage("目标地理定位"),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("目标 IP ASN"),
    "details": MessageLookupByLibrary.simpleMessage("详情"),
    "detectionTip": MessageLookupByLibrary.simpleMessage("依赖第三方 API，仅供参考"),
    "developerMode": MessageLookupByLibrary.simpleMessage("开发者模式"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage("开发者模式已启用。"),
    "diagnosticAdvice": MessageLookupByLibrary.simpleMessage("智能排障建议"),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage("启用拨号 IP4P 地址转换"),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "启用拨号器的 IP4P 地址转换功能",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("直连"),
    "directConnection": MessageLookupByLibrary.simpleMessage("DIRECT (直连不走跳板)"),
    "directNameserver": MessageLookupByLibrary.simpleMessage("直连域名服务器"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage("用于解析直连出口的域名"),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "直连DNS遵循规则",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("禁用QUIC"),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "禁用 QUIC 以解决特定网络问题",
    ),
    "disclaimer": MessageLookupByLibrary.simpleMessage("免责声明"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "本软件为开源免费软件，仅供学习交流等非商业性质的个人测试使用，代理服务商的行为均与本软件无关，同意声明代表您已完全知晓并确认了这一点，如不同意，请选择退出！",
    ),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage("发现新版本"),
    "discovery": MessageLookupByLibrary.simpleMessage("发现新版本"),
    "dnsConfigApplied": MessageLookupByLibrary.simpleMessage("DNS 配置已保存并生效"),
    "dnsConfigChanged": MessageLookupByLibrary.simpleMessage(
      "编辑期间 DNS 设置已变更，请重新打开编辑器后保存。",
    ),
    "dnsConfigDiscard": MessageLookupByLibrary.simpleMessage("放弃尚未保存的 DNS 修改？"),
    "dnsConfigEditor": MessageLookupByLibrary.simpleMessage("DNS 配置"),
    "dnsConfigInvalidField": m36,
    "dnsConfigRollbackFailed": MessageLookupByLibrary.simpleMessage(
      "未能恢复原 DNS 配置，请检查设置后重新连接。",
    ),
    "dnsConfigSaved": MessageLookupByLibrary.simpleMessage(
      "DNS 配置已保存，启用 DNS 覆写并启动服务后生效。",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("更新DNS相关设置"),
    "dnsHijack": MessageLookupByLibrary.simpleMessage("DNS 劫持"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage("将解析导入内部 DNS 模块"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS模式"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("是否要通过"),
    "domain": MessageLookupByLibrary.simpleMessage("组织 / 域名"),
    "domainCancelled": MessageLookupByLibrary.simpleMessage("已取消"),
    "domainChainHealthy": MessageLookupByLibrary.simpleMessage("全链路健康就绪。"),
    "domainChainInterrupted": MessageLookupByLibrary.simpleMessage(
      "链路中断，未能完成全跳连通。",
    ),
    "domainChainNodeMissing": MessageLookupByLibrary.simpleMessage(
      "链式中转或出口节点不存在。",
    ),
    "domainChainNotSelected": MessageLookupByLibrary.simpleMessage(
      "链式代理未被选中，已恢复之前的配置。",
    ),
    "domainCheckEntry": MessageLookupByLibrary.simpleMessage("正在检测入口节点连通性…"),
    "domainCheckExit": MessageLookupByLibrary.simpleMessage("正在检测落地出口连通性…"),
    "domainCheckFailedHopsHint": MessageLookupByLibrary.simpleMessage(
      "请根据各跳故障提示检查相关节点配置。",
    ),
    "domainCheckRelay": MessageLookupByLibrary.simpleMessage("正在检测中转节点连通性…"),
    "domainChooseRelay": MessageLookupByLibrary.simpleMessage("请选择中转节点。"),
    "domainColoAms": MessageLookupByLibrary.simpleMessage("荷兰阿姆斯特丹"),
    "domainColoBkk": MessageLookupByLibrary.simpleMessage("泰国曼谷"),
    "domainColoCdg": MessageLookupByLibrary.simpleMessage("法国巴黎"),
    "domainColoDfw": MessageLookupByLibrary.simpleMessage("美国达拉斯"),
    "domainColoFra": MessageLookupByLibrary.simpleMessage("德国法兰克福"),
    "domainColoHkg": MessageLookupByLibrary.simpleMessage("中国香港"),
    "domainColoHnd": MessageLookupByLibrary.simpleMessage("日本东京羽田"),
    "domainColoIad": MessageLookupByLibrary.simpleMessage("美国华盛顿"),
    "domainColoIcn": MessageLookupByLibrary.simpleMessage("韩国首尔仁川"),
    "domainColoJfk": MessageLookupByLibrary.simpleMessage("美国纽约"),
    "domainColoKix": MessageLookupByLibrary.simpleMessage("日本大阪"),
    "domainColoKul": MessageLookupByLibrary.simpleMessage("马来西亚吉隆坡"),
    "domainColoLax": MessageLookupByLibrary.simpleMessage("美国洛杉矶"),
    "domainColoLhr": MessageLookupByLibrary.simpleMessage("英国伦敦"),
    "domainColoMel": MessageLookupByLibrary.simpleMessage("澳大利亚墨尔本"),
    "domainColoNrt": MessageLookupByLibrary.simpleMessage("日本东京成田"),
    "domainColoOrd": MessageLookupByLibrary.simpleMessage("美国芝加哥"),
    "domainColoSea": MessageLookupByLibrary.simpleMessage("美国西雅图"),
    "domainColoSfo": MessageLookupByLibrary.simpleMessage("美国旧金山"),
    "domainColoSin": MessageLookupByLibrary.simpleMessage("新加坡"),
    "domainColoSjc": MessageLookupByLibrary.simpleMessage("美国圣何塞"),
    "domainColoSyd": MessageLookupByLibrary.simpleMessage("澳大利亚悉尼"),
    "domainColoTpe": MessageLookupByLibrary.simpleMessage("中国台湾（台北）"),
    "domainConfigRestoreIncomplete": m37,
    "domainConfigRestored": m38,
    "domainConfigSaveFailed": m39,
    "domainConnectionFailed": m40,
    "domainDecisionMonitor": MessageLookupByLibrary.simpleMessage("密切观察"),
    "domainDecisionMonitorHint": MessageLookupByLibrary.simpleMessage(
      "链路出现延迟突增或零星故障，尚未定位到具体节点。",
    ),
    "domainDecisionNodeHint": m41,
    "domainDecisionOptimal": MessageLookupByLibrary.simpleMessage("运行正常"),
    "domainDecisionOptimalHint": MessageLookupByLibrary.simpleMessage(
      "链式代理运行正常。",
    ),
    "domainDecisionPause": MessageLookupByLibrary.simpleMessage("暂停链式代理"),
    "domainDecisionPauseHint": MessageLookupByLibrary.simpleMessage(
      "链路严重不稳定，可考虑暂停以恢复基础连接。",
    ),
    "domainDecisionReplaceEntry": MessageLookupByLibrary.simpleMessage(
      "更换入口节点",
    ),
    "domainDecisionReplaceExit": MessageLookupByLibrary.simpleMessage("更换落地节点"),
    "domainDecisionReplaceRelay": MessageLookupByLibrary.simpleMessage(
      "更换中转节点",
    ),
    "domainDirectProbeCaveat": m42,
    "domainDuplicateNode": MessageLookupByLibrary.simpleMessage(
      "同一条链路不能重复使用同一个节点。",
    ),
    "domainDynamicExitUnsupported": MessageLookupByLibrary.simpleMessage(
      "动态节点集合暂不能批量作为后置，请选择具体节点。",
    ),
    "domainEntryCheckHint": MessageLookupByLibrary.simpleMessage(
      "请检查第一跳节点服务器状态或本地网络连通性。",
    ),
    "domainEntryGroupCoversAll": MessageLookupByLibrary.simpleMessage(
      "前置策略组覆盖所有节点，请选择独立入口组或使用链式代理入口。",
    ),
    "domainEntryHealthy": MessageLookupByLibrary.simpleMessage("入口连通顺畅。"),
    "domainEntryIpHidden": MessageLookupByLibrary.simpleMessage(
      "第一跳作为前置代理，后续流量经由加密隧道发往中转或落地节点，出口流量未在此处解密观测。",
    ),
    "domainEntryRole": MessageLookupByLibrary.simpleMessage("入口节点"),
    "domainEntryUnavailable": m43,
    "domainExitCheckHint": MessageLookupByLibrary.simpleMessage(
      "请核实落地节点与账号凭据，或选择其他落地节点。",
    ),
    "domainExitFailed": MessageLookupByLibrary.simpleMessage(
      "出口节点连接异常，链路无法访问外网。",
    ),
    "domainExitGroupOverlaps": MessageLookupByLibrary.simpleMessage(
      "后置策略组与入口节点重合，请选择独立后置组或单个节点。",
    ),
    "domainExitHealthy": MessageLookupByLibrary.simpleMessage("落地出口连通顺畅。"),
    "domainExitIpSeeFinal": MessageLookupByLibrary.simpleMessage(
      "最后一跳作为最终出口，请参考下方最终全链路出口观测结果。",
    ),
    "domainExitRole": MessageLookupByLibrary.simpleMessage("落地出口"),
    "domainExplicitHops": MessageLookupByLibrary.simpleMessage(
      "多跳链路需要为每一跳选择明确的节点。",
    ),
    "domainFinalExit": MessageLookupByLibrary.simpleMessage("最终全链路出口"),
    "domainFixUpstream": m44,
    "domainGoogleCheckFailed": m45,
    "domainGoogleConnected": MessageLookupByLibrary.simpleMessage(
      "Google 连接正常。",
    ),
    "domainGoogleRedirect": MessageLookupByLibrary.simpleMessage(
      "Google 返回重定向。",
    ),
    "domainGoogleRegionalRedirect": MessageLookupByLibrary.simpleMessage(
      "Google 返回区域重定向。",
    ),
    "domainGroupStaticFilter": m46,
    "domainHealthChecking": MessageLookupByLibrary.simpleMessage(
      "正在测试各项服务连通性。",
    ),
    "domainHealthHealthy": MessageLookupByLibrary.simpleMessage("全项服务连接顺畅。"),
    "domainHealthLimited": MessageLookupByLibrary.simpleMessage(
      "基础可用，个别目标服务超时。",
    ),
    "domainHealthUnavailable": MessageLookupByLibrary.simpleMessage(
      "无法连通或身份验证失败。",
    ),
    "domainHealthUntested": MessageLookupByLibrary.simpleMessage("尚未进行可用性检测。"),
    "domainHop1Entry": MessageLookupByLibrary.simpleMessage("第一跳（入口／中转）"),
    "domainHop2Exit": MessageLookupByLibrary.simpleMessage("第二跳（出口／落地）"),
    "domainHop2Relay": MessageLookupByLibrary.simpleMessage("第二跳（中转）"),
    "domainHop3Exit": MessageLookupByLibrary.simpleMessage("第三跳（出口／落地）"),
    "domainHopBlockedChain": m47,
    "domainHopRequired": m48,
    "domainHopReserved": m49,
    "domainHopUnavailable": m50,
    "domainHopsDuplicate": m51,
    "domainIndependentProbeRequired": MessageLookupByLibrary.simpleMessage(
      "暂不支持独立提取（需独立回环探针）",
    ),
    "domainInsightBoth": MessageLookupByLibrary.simpleMessage(
      "检测到严重延迟突增及集中故障。",
    ),
    "domainInsightFailures": MessageLookupByLibrary.simpleMessage("检测到集中故障。"),
    "domainInsightInsufficient": MessageLookupByLibrary.simpleMessage(
      "数据不足，无法分析相关性",
    ),
    "domainInsightLatency": MessageLookupByLibrary.simpleMessage("检测到延迟突然恶化。"),
    "domainInsightNoCorrelation": MessageLookupByLibrary.simpleMessage(
      "未发现明显的故障相关性。",
    ),
    "domainInsightNodeCorrelation": m52,
    "domainInternalTunnel": MessageLookupByLibrary.simpleMessage(
      "不可直接观测（内部隧道传输）",
    ),
    "domainIpBlockedByChain": MessageLookupByLibrary.simpleMessage(
      "链路中断，无法检测出口 IP。",
    ),
    "domainIpNoData": MessageLookupByLibrary.simpleMessage(
      "公网 IP 查询服务未返回有效数据。",
    ),
    "domainIpNotProbed": MessageLookupByLibrary.simpleMessage("未执行公网 IP 检测。"),
    "domainIpObserved": MessageLookupByLibrary.simpleMessage(
      "已通过完整链式隧道观测到公网出口 IP。",
    ),
    "domainIpUnavailableReason": MessageLookupByLibrary.simpleMessage(
      "链路传输层畅通，但公网 IP 查询源未能响应有效数据。",
    ),
    "domainIpUnavailableTransportOk": m53,
    "domainLandingEntryMissing": m54,
    "domainLegacyChainIncomplete": MessageLookupByLibrary.simpleMessage(
      "旧版三跳配置不完整，已保留原配置，请检查入口、中转与出口。",
    ),
    "domainLegacyChainMigrationFailed": MessageLookupByLibrary.simpleMessage(
      "旧版链路转换失败，已保留原配置。",
    ),
    "domainName": MessageLookupByLibrary.simpleMessage("域名"),
    "domainNameCollision": m55,
    "domainNoEntryDirectFallback": MessageLookupByLibrary.simpleMessage(
      "入口节点列表为空，不能自动回退到直连。",
    ),
    "domainNoExit": MessageLookupByLibrary.simpleMessage("未配置落地出口节点。"),
    "domainNoExitRelayWorks": MessageLookupByLibrary.simpleMessage(
      "未配置落地出口节点，链路到中转为止是通的。",
    ),
    "domainNodeAuthFailed": m56,
    "domainNodeHandshakeFailed": m57,
    "domainNodeMissing": m58,
    "domainNodeTimeout": m59,
    "domainNotTested": MessageLookupByLibrary.simpleMessage("未测试"),
    "domainObserved": MessageLookupByLibrary.simpleMessage("已观测"),
    "domainProbeCancelled": MessageLookupByLibrary.simpleMessage("检测已取消。"),
    "domainProbeCompleted": MessageLookupByLibrary.simpleMessage("检测完成"),
    "domainProbeException": m60,
    "domainProbeTopologyInvalid": m61,
    "domainProfileNoNodes": MessageLookupByLibrary.simpleMessage(
      "订阅没有可用节点，无法应用链路配置。",
    ),
    "domainProfileNodeMissing": m62,
    "domainProviderMissing": m63,
    "domainProxyCycle": m64,
    "domainRelayCheckHint": MessageLookupByLibrary.simpleMessage(
      "请检查中转节点及其配置，或选择其他中转节点。",
    ),
    "domainRelayHealthy": MessageLookupByLibrary.simpleMessage("中转连通顺畅。"),
    "domainRelayIpHidden": MessageLookupByLibrary.simpleMessage(
      "中转跳的流量全程在隧道内，无法单独观测其出口 IP。",
    ),
    "domainRelayRole": MessageLookupByLibrary.simpleMessage("中转节点"),
    "domainRequestNoResponse": MessageLookupByLibrary.simpleMessage(
      "请求超时或无响应。",
    ),
    "domainResidentialAuthFailed": MessageLookupByLibrary.simpleMessage(
      "代理拒绝了认证，请核对账号密码及供应商访问权限。",
    ),
    "domainResidentialCertificateError": MessageLookupByLibrary.simpleMessage(
      "TLS 握手或证书验证失败。",
    ),
    "domainResidentialHosted": MessageLookupByLibrary.simpleMessage(
      "代理可用，IP 数据源将出口标记为机房或代理。",
    ),
    "domainResidentialInvalidInput": MessageLookupByLibrary.simpleMessage(
      "地址、端口或认证格式无效；SOCKS5 账号密码须各为 1–255 个 UTF-8 字节。",
    ),
    "domainResidentialInvalidResponse": MessageLookupByLibrary.simpleMessage(
      "出口查询服务返回无效响应，可稍后重试。",
    ),
    "domainResidentialMismatch": MessageLookupByLibrary.simpleMessage(
      "代理可用，出口 IP 与预期不一致。",
    ),
    "domainResidentialProtocolError": MessageLookupByLibrary.simpleMessage(
      "代理协议响应无效，请核对协议和端口。",
    ),
    "domainResidentialTargetFailed": MessageLookupByLibrary.simpleMessage(
      "代理无法连接检测目标。",
    ),
    "domainResidentialTimeout": MessageLookupByLibrary.simpleMessage(
      "检测超时，可检查网络或稍后重试。",
    ),
    "domainResidentialUnreachable": MessageLookupByLibrary.simpleMessage(
      "连接失败或被对端关闭，未能完成检测。",
    ),
    "domainResidentialUnsupported": MessageLookupByLibrary.simpleMessage(
      "此检测支持 SOCKS5 和 HTTP Basic；其他协议请用内核节点测试。",
    ),
    "domainResidentialUsable": MessageLookupByLibrary.simpleMessage(
      "代理可用，已通过 HTTPS 获取出口 IP。",
    ),
    "domainRetryAttempt": m65,
    "domainRetryFailed": m66,
    "domainRetryWait": m67,
    "domainTargetAmazon": MessageLookupByLibrary.simpleMessage("跨境电商与海淘支付"),
    "domainTargetCloudflare": MessageLookupByLibrary.simpleMessage(
      "基础网络与 CDN 连通",
    ),
    "domainTargetGoogle": MessageLookupByLibrary.simpleMessage("谷歌搜索与基础生态"),
    "domainTargetOpenai": MessageLookupByLibrary.simpleMessage(
      "ChatGPT 与大模型交互",
    ),
    "domainTargetTiktok": MessageLookupByLibrary.simpleMessage("短视频与社交媒体"),
    "domainTargetYoutube": MessageLookupByLibrary.simpleMessage("4K 流媒体与音视频传输"),
    "domainTargetsLimited": m68,
    "domainTargetsReachable": MessageLookupByLibrary.simpleMessage(
      "检测目标可连接；服务账号可用性与住宅属性仍需分别确认。",
    ),
    "domainTargetsUnreachable": MessageLookupByLibrary.simpleMessage(
      "所有目标服务均不可达。请检查所选前置节点及落地代理；可在编辑窗口测试账号和出口。",
    ),
    "domainThreeHop": MessageLookupByLibrary.simpleMessage("三跳模式"),
    "domainTooManyChains": MessageLookupByLibrary.simpleMessage(
      "后置策略组会生成过多链路，请缩小策略组或选择单个节点。",
    ),
    "domainTopologyValid": MessageLookupByLibrary.simpleMessage("链路拓扑有效。"),
    "domainTransportOkHint": MessageLookupByLibrary.simpleMessage(
      "代理传输畅通，外网流量可正常代理；如需查看公网 IP，请检查查询源连通性。",
    ),
    "domainTwoHop": MessageLookupByLibrary.simpleMessage("两跳模式"),
    "domainUnavailable": MessageLookupByLibrary.simpleMessage("不可用"),
    "domainUnconfigured": MessageLookupByLibrary.simpleMessage("未配置"),
    "domainUpstreamFailed": MessageLookupByLibrary.simpleMessage(
      "上游跳故障，无法建立端到端连接。",
    ),
    "domainUpstreamInterrupted": m69,
    "domainWaitUpstream": MessageLookupByLibrary.simpleMessage("等待前置跳检测完成…"),
    "domainWarning": MessageLookupByLibrary.simpleMessage("告警"),
    "domainWarpApplyFailed": MessageLookupByLibrary.simpleMessage(
      "WARP 配置未能应用，请重试。",
    ),
    "domainWarpCheckFailed": m70,
    "domainWarpDirectHint": MessageLookupByLibrary.simpleMessage(
      "当前网络直接连接 WARP，无需代理跳板。",
    ),
    "domainWarpEntryEmpty": MessageLookupByLibrary.simpleMessage(
      "WARP 前置节点列表为空。",
    ),
    "domainWarpEntryInvalid": m71,
    "domainWarpNameConflict": MessageLookupByLibrary.simpleMessage(
      "WARP 生成名称与现有配置冲突。",
    ),
    "domainWarpNeedConfig": MessageLookupByLibrary.simpleMessage(
      "请先生成 WARP 配置。",
    ),
    "domainWarpRegistrationHttp": m72,
    "domainWarpRegistrationInvalid": MessageLookupByLibrary.simpleMessage(
      "WARP 注册响应不完整，已保留原配置。",
    ),
    "domainWarpRegistrationTimeout": MessageLookupByLibrary.simpleMessage(
      "WARP 注册超时，请检查当前网络后重试。",
    ),
    "domainWarpServiceRequired": MessageLookupByLibrary.simpleMessage(
      "请先启动服务再检测 WARP。",
    ),
    "domainWarpStartFirst": MessageLookupByLibrary.simpleMessage(
      "请先启动服务并启用 WARP。",
    ),
    "domainWarpTunnelFailed": MessageLookupByLibrary.simpleMessage(
      "WARP 隧道未能连通。",
    ),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("双重弹奏"),
    "downLabel": MessageLookupByLibrary.simpleMessage("下行"),
    "download": MessageLookupByLibrary.simpleMessage("下载"),
    "downloadAndInstall": MessageLookupByLibrary.simpleMessage("下载并安装"),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("休眠支持"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "开启后同步系统 Doze 休眠模式",
    ),
    "duplicateNodeSkipped": MessageLookupByLibrary.simpleMessage(
      "已跳过重名节点（落地代理名称必须唯一）",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("编辑"),
    "editTunnel": MessageLookupByLibrary.simpleMessage("编辑转发"),
    "emptyLandingTip": MessageLookupByLibrary.simpleMessage(
      "暂无落地住宅节点。支持主流住宅IP提供商（如 IPRoyal、LunaProxy、Oxylabs 等）常见格式一键粘贴导入。",
    ),
    "emptyTip": m73,
    "enableChainProxy": MessageLookupByLibrary.simpleMessage("启用链式代理"),
    "enableChainProxyDesc": MessageLookupByLibrary.simpleMessage(
      "通过前置节点中转连接落地代理，绕过网络限制并保持真实住宅出口",
    ),
    "enableCrashReport": MessageLookupByLibrary.simpleMessage("应用崩溃分析"),
    "enableCrashReportDesc": MessageLookupByLibrary.simpleMessage(
      "必要时上传应用崩溃日志",
    ),
    "enableOverride": MessageLookupByLibrary.simpleMessage("启用覆写"),
    "enableProfileChain": MessageLookupByLibrary.simpleMessage("启用此订阅的分组链式代理"),
    "enableProfileChainDesc": MessageLookupByLibrary.simpleMessage(
      "支持前置跳板中继与最终落地出口配置",
    ),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("网速显示"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "在菜单栏显示上传和下载速率",
    ),
    "enableUdpForwarding": MessageLookupByLibrary.simpleMessage("启用 UDP 转发"),
    "enableUdpOverTcp": MessageLookupByLibrary.simpleMessage(
      "UDP over TCP（UoT）",
    ),
    "encryptBackup": MessageLookupByLibrary.simpleMessage("加密备份"),
    "encryptBackupDesc": MessageLookupByLibrary.simpleMessage(
      "使用 AES-256-GCM 加密备份内容。密码不会保存，丢失后备份将无法恢复",
    ),
    "endpointIndependentNat": MessageLookupByLibrary.simpleMessage("NAT增强"),
    "endpointIndependentNatConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "启用 Endpoint-Independent NAT 功能，性能可能会略有下降，此功能仅建议您在必要且熟悉的情况下开启",
    ),
    "endpointIndependentNatDesc": MessageLookupByLibrary.simpleMessage(
      "优化 UDP/P2P 应用体验",
    ),
    "entries": MessageLookupByLibrary.simpleMessage("个条目"),
    "exclude": MessageLookupByLibrary.simpleMessage("隐藏最近任务卡片"),
    "excludeChina": MessageLookupByLibrary.simpleMessage("排除国内"),
    "excludeChinaDesc": MessageLookupByLibrary.simpleMessage(
      "放行中国 QUIC 流量而非全部禁用",
    ),
    "excludeDesc": MessageLookupByLibrary.simpleMessage(
      "仅隐藏最近任务卡片，不会停止 VPN 或隐藏服务通知。可从应用图标重新打开。",
    ),
    "existsTip": m74,
    "exit": MessageLookupByLibrary.simpleMessage("退出"),
    "expand": MessageLookupByLibrary.simpleMessage("标准"),
    "experimental": MessageLookupByLibrary.simpleMessage("实验性功能"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage("实验性配置请谨慎使用"),
    "expirationTime": MessageLookupByLibrary.simpleMessage("到期时间"),
    "expired": MessageLookupByLibrary.simpleMessage("已过期"),
    "export": MessageLookupByLibrary.simpleMessage("导出"),
    "exportFile": MessageLookupByLibrary.simpleMessage("导出文件"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("导出日志"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("导出成功"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("表现力"),
    "externalController": MessageLookupByLibrary.simpleMessage("外部控制"),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "通过在线端口控制内核",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部链接"),
    "externalResources": MessageLookupByLibrary.simpleMessage("外部资源"),
    "extraBackupInvalidProfile": MessageLookupByLibrary.simpleMessage(
      "订阅配置未通过预检。",
    ),
    "extraBackupInvalidSettingsSchema": MessageLookupByLibrary.simpleMessage(
      "已保存的设置与支持的格式不符。",
    ),
    "extraBackupMissingAggregateSource": MessageLookupByLibrary.simpleMessage(
      "聚合配置引用的订阅缺失。",
    ),
    "extraBackupMissingBackground": MessageLookupByLibrary.simpleMessage(
      "缺少自定义页面背景图片。",
    ),
    "extraBackupMissingChainProfile": MessageLookupByLibrary.simpleMessage(
      "链路配置引用的订阅缺失。",
    ),
    "extraBackupMissingCurrentAggregate": MessageLookupByLibrary.simpleMessage(
      "选中的聚合配置不存在。",
    ),
    "extraBackupMissingCurrentProfile": MessageLookupByLibrary.simpleMessage(
      "此备份中没有选中的订阅。",
    ),
    "extraBackupMissingCurrentScript": MessageLookupByLibrary.simpleMessage(
      "选中的脚本不存在。",
    ),
    "extraBackupMissingDecryptionKey": MessageLookupByLibrary.simpleMessage(
      "加密订阅缺少已保存的解密密钥。",
    ),
    "extraBackupMissingLocalProvider": MessageLookupByLibrary.simpleMessage(
      "本地文件 Provider 未包含在备份所需路径中。",
    ),
    "extraBackupMissingOverrideProfile": MessageLookupByLibrary.simpleMessage(
      "本地节点覆写引用的订阅缺失。",
    ),
    "extraBackupMissingProfile": MessageLookupByLibrary.simpleMessage(
      "缺少订阅正文。",
    ),
    "extraBackupMissingScript": MessageLookupByLibrary.simpleMessage(
      "缺少脚本正文，无法完整恢复。",
    ),
    "extraBrandAqua": MessageLookupByLibrary.simpleMessage("水色"),
    "extraBrandBlueNight": MessageLookupByLibrary.simpleMessage("蓝夜"),
    "extraBrandClassic": MessageLookupByLibrary.simpleMessage("经典"),
    "extraBrandMinimalF": MessageLookupByLibrary.simpleMessage("极简 F"),
    "extraBrandOfficial": MessageLookupByLibrary.simpleMessage("官方默认"),
    "extraBrandOrbitF": MessageLookupByLibrary.simpleMessage("轨道 F"),
    "extraBrandOutlineF": MessageLookupByLibrary.simpleMessage("线框 F"),
    "extraBrandPremium": MessageLookupByLibrary.simpleMessage("高级版"),
    "extraBrandSky": MessageLookupByLibrary.simpleMessage("天空"),
    "extraBrandSpeed": MessageLookupByLibrary.simpleMessage("极速"),
    "extraBrandSunset": MessageLookupByLibrary.simpleMessage("日落"),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("环影隐渐"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("四方烁动"),
    "failover": MessageLookupByLibrary.simpleMessage("故障转移"),
    "failoverEnableFirst": MessageLookupByLibrary.simpleMessage("请先启用链式代理"),
    "failoverFailed": m75,
    "failoverInProgress": MessageLookupByLibrary.simpleMessage("故障转移执行中..."),
    "failoverManualHint": MessageLookupByLibrary.simpleMessage(
      "检测到链路异常时可手动切换至备用候选节点",
    ),
    "failoverNoCandidates": MessageLookupByLibrary.simpleMessage(
      "尚未配置可用的备用候选节点",
    ),
    "failoverNoCandidatesAdvice": MessageLookupByLibrary.simpleMessage(
      "请在上方为至少一个角色添加备用候选节点，然后重试",
    ),
    "failoverSuccess": m76,
    "failoverTrigger": MessageLookupByLibrary.simpleMessage("立即故障转移"),
    "failoverTriggerReason": MessageLookupByLibrary.simpleMessage("用户手动触发故障转移"),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage("FakeIP过滤模式"),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "指定 FakeIP 过滤模式",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("FakeIP 过滤列表"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("FakeIP 范围"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("FakeIPv6范围"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("FakeIP 有效时间"),
    "fallback": MessageLookupByLibrary.simpleMessage("Fallback"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage("Fallback并发"),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "使用默认 DNS 和 Fallback 同步查询",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage("一般情况下使用境外 DNS"),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("Fallback过滤"),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("FCM优化"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "增强 FCM 直连时的网络稳定性",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "FCM连接和支持取决于设备本身，显示结果仅供参考。因系统权限原因，您需要关闭网络中的\"允许绕过 VPN\"选项，以获得更加准确的结果",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("高保真"),
    "fieldAbuse": MessageLookupByLibrary.simpleMessage("滥用记录"),
    "fieldAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "fieldBlocklists": MessageLookupByLibrary.simpleMessage("黑名单"),
    "fieldMarkers": MessageLookupByLibrary.simpleMessage("风险标记"),
    "fieldNativeType": MessageLookupByLibrary.simpleMessage("原生 IP"),
    "fieldScenarios": MessageLookupByLibrary.simpleMessage("分场景评分"),
    "fieldScore": MessageLookupByLibrary.simpleMessage("纯净度评分"),
    "fieldUnknownNotes": MessageLookupByLibrary.simpleMessage("无法检测的项"),
    "fieldUsageType": MessageLookupByLibrary.simpleMessage("用途类型"),
    "file": MessageLookupByLibrary.simpleMessage("文件"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("直接上传配置文件"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage("文件有修改，是否保存修改"),
    "filterAll": MessageLookupByLibrary.simpleMessage("全部"),
    "filterError": MessageLookupByLibrary.simpleMessage("异常/未测"),
    "filterHealthy": MessageLookupByLibrary.simpleMessage("仅看可用"),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage("过滤系统应用"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("查找进程"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage("开启后可以匹配查找进程"),
    "flagged": MessageLookupByLibrary.simpleMessage("已标记"),
    "followMainSelector": MessageLookupByLibrary.simpleMessage(
      "跟随当前节点选择组 (推荐)",
    ),
    "fontFamily": MessageLookupByLibrary.simpleMessage("字体"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("强制 DNS 映射"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "强制将 DNS 查询结果映射到连接",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("强制嗅探域名"),
    "forceGCDesc": MessageLookupByLibrary.simpleMessage(
      "是否进行强制内核垃圾回收？实验性功能，请谨慎使用",
    ),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage("强制垃圾回收"),
    "formatError": MessageLookupByLibrary.simpleMessage("请检查格式是否正确"),
    "fourColumns": MessageLookupByLibrary.simpleMessage("四列"),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("果缤纷"),
    "general": MessageLookupByLibrary.simpleMessage("常规"),
    "generalCardCoreDesc": MessageLookupByLibrary.simpleMessage(
      "即使关闭外部控制器，内核也会继续在本机回环地址提供接口。",
    ),
    "generalCardCoreTitle": MessageLookupByLibrary.simpleMessage("始终开启本机控制器"),
    "generalDesc": MessageLookupByLibrary.simpleMessage("修改全局通用设置"),
    "generalKeepService": MessageLookupByLibrary.simpleMessage("重启内核时保持服务在线"),
    "generalKeepServiceDesc": MessageLookupByLibrary.simpleMessage(
      "关闭时服务状态跟随内核（通知栏会短暂显示断开）",
    ),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage(
      "从 Age 私钥生成",
    ),
    "generateSecret": MessageLookupByLibrary.simpleMessage("生成"),
    "geoData": MessageLookupByLibrary.simpleMessage("地理数据"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("GEO 节能"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage("使用 GEO 低内存加载器"),
    "geodataUse": MessageLookupByLibrary.simpleMessage("GEO加载"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("GeoIP 代码"),
    "getOriginRules": MessageLookupByLibrary.simpleMessage("获取原始规则"),
    "global": MessageLookupByLibrary.simpleMessage("全局"),
    "go": MessageLookupByLibrary.simpleMessage("前往"),
    "goDownload": MessageLookupByLibrary.simpleMessage("前往下载"),
    "groupName": MessageLookupByLibrary.simpleMessage("分组名称"),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("字体修复"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage("使用内置字体解决显示异常问题"),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("是否缓存修改"),
    "healthCheck": MessageLookupByLibrary.simpleMessage("可用性体检"),
    "healthCheckAll": MessageLookupByLibrary.simpleMessage("全项体检"),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage("超时时间"),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "节点健康检查超时时间",
    ),
    "healthError": MessageLookupByLibrary.simpleMessage("异常不可用"),
    "healthHealthy": MessageLookupByLibrary.simpleMessage("正常可用"),
    "healthReport": MessageLookupByLibrary.simpleMessage("住宅 IP 连通性报告"),
    "healthUntested": MessageLookupByLibrary.simpleMessage("未体检"),
    "healthWarning": MessageLookupByLibrary.simpleMessage("部分受限"),
    "heapObjects": MessageLookupByLibrary.simpleMessage("堆对象"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage("隐藏超时节点"),
    "hideTimeoutProxiesDesc": MessageLookupByLibrary.simpleMessage(
      "不显示上次延迟测试超时的节点",
    ),
    "highPriority": MessageLookupByLibrary.simpleMessage("高优先级"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage("提升主程序和内核进程的优先级"),
    "highRefreshRate": MessageLookupByLibrary.simpleMessage("高刷新率"),
    "highRefreshRateDesc": MessageLookupByLibrary.simpleMessage("启用设备最高刷新率支持"),
    "hop": MessageLookupByLibrary.simpleMessage("跳板"),
    "host": MessageLookupByLibrary.simpleMessage("主机"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("追加当前配置 Hosts"),
    "hotkeyBindingFailed": MessageLookupByLibrary.simpleMessage(
      "快捷键注册失败，请检查按键冲突或桌面环境限制。",
    ),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("快捷键冲突"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage("快捷键管理"),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage("使用键盘控制应用程序"),
    "hours": m77,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage("HTTP 端口嗅探"),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("ICMP转发"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "开启后将支持 ICMP Ping",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("图片"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage("图片配置"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("图标样式"),
    "import": MessageLookupByLibrary.simpleMessage("导入"),
    "importFailed": MessageLookupByLibrary.simpleMessage("导入失败"),
    "importFile": MessageLookupByLibrary.simpleMessage("通过文件导入"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("通过代码导入"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("从 URL 导入"),
    "importShareLinks": MessageLookupByLibrary.simpleMessage("导入分享链接"),
    "importSuccessCount": m78,
    "importUrl": MessageLookupByLibrary.simpleMessage("通过 URL 导入"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("长期有效"),
    "inheritDefaultDialer": MessageLookupByLibrary.simpleMessage("继承全局默认跳板"),
    "init": MessageLookupByLibrary.simpleMessage("初始化"),
    "injectionAuto": MessageLookupByLibrary.simpleMessage("自动选择"),
    "injectionCustom": MessageLookupByLibrary.simpleMessage("自定义"),
    "injectionGroups": MessageLookupByLibrary.simpleMessage("目标策略组"),
    "injectionGroupsHint": MessageLookupByLibrary.simpleMessage(
      "仅对当前配置生效。清空选择并确认，可停止向策略组注入。",
    ),
    "injectionNone": MessageLookupByLibrary.simpleMessage("不注入"),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage("请输入正确的快捷键"),
    "inputProxyTextHint": MessageLookupByLibrary.simpleMessage(
      "粘贴住宅IP信息，例如：\n198.51.100.1:8000:username:password\n或 socks5://user:pass@198.51.100.1:8000\n支持多行批量粘贴",
    ),
    "installPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "请在系统设置中允许 Fluxora 安装应用，然后重试",
    ),
    "installTime": MessageLookupByLibrary.simpleMessage("安装时间"),
    "installerHelperStateUnknown": MessageLookupByLibrary.simpleMessage(
      "安装程序无法读取现有 Fluxora 助手服务的配置，已停止安装。尚未复制文件。",
    ),
    "installerLegacyHelperDetected": m79,
    "installerManagedHelperDetected": MessageLookupByLibrary.simpleMessage(
      "此安装包无法升级现有的受保护 Fluxora 助手服务。安装程序已停止，尚未复制文件。\n\n现有服务程序路径：",
    ),
    "installerRemoveUserDataPrompt": MessageLookupByLibrary.simpleMessage(
      "是否要删除所有用户数据？\n\n这将删除：\n• 配置文件\n• 代理配置与订阅\n• 设置和偏好\n• 注册表记录\n\n此操作无法撤销。",
    ),
    "installerShuttingDownRunningApp": m80,
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("智能选择"),
    "internet": MessageLookupByLibrary.simpleMessage("互联网"),
    "interval": MessageLookupByLibrary.simpleMessage("间隔"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage("内网与网关"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("内网 IP"),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage("无效的 IP 或 CIDR 格式"),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP 地址"),
    "ipCheckCoreNotReady": MessageLookupByLibrary.simpleMessage("无法连接 IP 检测接口"),
    "ipCheckTimeout": MessageLookupByLibrary.simpleMessage("IP 检测超时，请重试"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage("显示切换"),
    "ipInfoFieldsTitle": MessageLookupByLibrary.simpleMessage("显示栏目"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage("隐藏 IP 显示"),
    "ipRiskAbuse": MessageLookupByLibrary.simpleMessage("滥用记录"),
    "ipRiskBlocklists": MessageLookupByLibrary.simpleMessage("黑名单"),
    "ipRiskBogon": MessageLookupByLibrary.simpleMessage("保留地址"),
    "ipRiskEnable": MessageLookupByLibrary.simpleMessage("启用查询"),
    "ipRiskFactors": MessageLookupByLibrary.simpleMessage("扣分依据"),
    "ipRiskFailed": MessageLookupByLibrary.simpleMessage("查询失败"),
    "ipRiskFieldsTitle": MessageLookupByLibrary.simpleMessage("自定义展示字段"),
    "ipRiskHosting": MessageLookupByLibrary.simpleMessage("机房"),
    "ipRiskIntel": MessageLookupByLibrary.simpleMessage("IP 风险情报"),
    "ipRiskLimits": MessageLookupByLibrary.simpleMessage("本数据无法判断"),
    "ipRiskMobile": MessageLookupByLibrary.simpleMessage("移动网络"),
    "ipRiskNativeType": MessageLookupByLibrary.simpleMessage("原生 IP"),
    "ipRiskNoPublicReport": MessageLookupByLibrary.simpleMessage(
      "IPure 暂未提供此地址的匿名报告。",
    ),
    "ipRiskNotFlagged": MessageLookupByLibrary.simpleMessage("未发现"),
    "ipRiskOpenReport": MessageLookupByLibrary.simpleMessage("查看完整报告"),
    "ipRiskPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "查询时会将 IP 地址发送给 IPure／IPQuery。",
    ),
    "ipRiskProxy": MessageLookupByLibrary.simpleMessage("代理"),
    "ipRiskPublicReportNote": MessageLookupByLibrary.simpleMessage(
      "已取得公开风险标记，暂未提供纯净度和场景评分。",
    ),
    "ipRiskRateLimited": MessageLookupByLibrary.simpleMessage("查询次数受限，请稍后重试。"),
    "ipRiskRelay": MessageLookupByLibrary.simpleMessage("中继"),
    "ipRiskScenarios": MessageLookupByLibrary.simpleMessage("分场景评分"),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("源方纯净度"),
    "ipRiskSearchEngineBot": MessageLookupByLibrary.simpleMessage("搜索引擎爬虫"),
    "ipRiskStale": MessageLookupByLibrary.simpleMessage("数据已过期，非实时"),
    "ipRiskTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipRiskUnknownNotes": MessageLookupByLibrary.simpleMessage("无法检测的项"),
    "ipRiskVerdict": MessageLookupByLibrary.simpleMessage("源方评估"),
    "ipRiskVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP / 掩码"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("开启后将可以接收 IPv6 流量"),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage("允许 IPv6 入站"),
    "isp": MessageLookupByLibrary.simpleMessage("运营商"),
    "itemsCount": m81,
    "jcLabel": MessageLookupByLibrary.simpleMessage("Jc (垃圾包数)"),
    "juicityPassword": MessageLookupByLibrary.simpleMessage(
      "Juicity 密码 (上方填写 UUID)",
    ),
    "just": MessageLookupByLibrary.simpleMessage("刚刚"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage("TCP 保持活动间隔"),
    "key": MessageLookupByLibrary.simpleMessage("键"),
    "lanShareAddress": MessageLookupByLibrary.simpleMessage("局域网共享地址"),
    "landingProxies": MessageLookupByLibrary.simpleMessage("落地住宅节点"),
    "landingProxyOptionCustom": MessageLookupByLibrary.simpleMessage(
      "✏️ 手动输入落地节点名称...",
    ),
    "landingProxyOptionNone": MessageLookupByLibrary.simpleMessage(
      "无 (以订阅节点为最终出口)",
    ),
    "landingProxySectionDesc": MessageLookupByLibrary.simpleMessage(
      "订阅节点作为前置跳板，最终以此节点为出口。可用于隐藏机场 IP、套 WARP 防送中、解锁 AI 与流媒体。",
    ),
    "landingProxySectionTitle": MessageLookupByLibrary.simpleMessage("2. 落地代理"),
    "language": MessageLookupByLibrary.simpleMessage("语言"),
    "lastEdit": MessageLookupByLibrary.simpleMessage("上次编辑"),
    "layout": MessageLookupByLibrary.simpleMessage("布局"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("左键点击"),
    "legacyBackup": MessageLookupByLibrary.simpleMessage("旧版备份"),
    "light": MessageLookupByLibrary.simpleMessage("浅色"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("仅自制"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("自动换行"),
    "list": MessageLookupByLibrary.simpleMessage("列表"),
    "listen": MessageLookupByLibrary.simpleMessage("监听"),
    "local": MessageLookupByLibrary.simpleMessage("本地"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage("备份数据到本地"),
    "localFile": MessageLookupByLibrary.simpleMessage("本地文件"),
    "localIpLabel": MessageLookupByLibrary.simpleMessage("本地 IP"),
    "localProxyOnly": MessageLookupByLibrary.simpleMessage("仅本地代理"),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage("通过文件恢复数据"),
    "locate": MessageLookupByLibrary.simpleMessage("定位"),
    "log": MessageLookupByLibrary.simpleMessage("日志"),
    "logLevel": MessageLookupByLibrary.simpleMessage("日志等级"),
    "logcat": MessageLookupByLibrary.simpleMessage("日志捕获"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("开启后将会显示日志入口"),
    "logs": MessageLookupByLibrary.simpleMessage("日志"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("查看日志捕获记录"),
    "logsTest": MessageLookupByLibrary.simpleMessage("日志测试"),
    "loopback": MessageLookupByLibrary.simpleMessage("回环解锁工具"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage("用于 UWP 回环解锁"),
    "loopbackProtection": MessageLookupByLibrary.simpleMessage("回环保护"),
    "loopbackProtectionDesc": MessageLookupByLibrary.simpleMessage(
      "阻断网络错误引起的回环流量",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("宽松"),
    "manualAddNode": MessageLookupByLibrary.simpleMessage("手动添加节点"),
    "manualEntry": MessageLookupByLibrary.simpleMessage("手动录入"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("重新获取 IP"),
    "maximize": MessageLookupByLibrary.simpleMessage("最大化"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("连通性测试"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "默认显示彩色 ICON 图标",
    ),
    "mediaUnlockDetails": MessageLookupByLibrary.simpleMessage("连通性测试详情"),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage("显示设置"),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "返回更多 IP 详细信息",
    ),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage("杂项设置"),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "可选 4 个在小部件常驻展示的项目",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "节点变化时自动刷新检测",
    ),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "最多只能选择 4 个项目",
    ),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("已解锁"),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage("内存与运行时"),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("内存信息"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "当前内存信息数值显示为内核运行时的动态堆栈内存占用，非完整 App 内存统计，仅供参考。",
    ),
    "meshAddress": MessageLookupByLibrary.simpleMessage("本机 IPv4/CIDR（可选）"),
    "meshAdvertiseTags": MessageLookupByLibrary.simpleMessage("通告标签（可选）"),
    "meshAdvertiseTagsHint": MessageLookupByLibrary.simpleMessage(
      "使用 tag:名称；每行一个或用逗号分隔。",
    ),
    "meshApproval": MessageLookupByLibrary.simpleMessage("等待管理员批准"),
    "meshAuthKey": MessageLookupByLibrary.simpleMessage("Auth Key（可选）"),
    "meshBackupBlocked": MessageLookupByLibrary.simpleMessage(
      "配置或订阅可能含有密钥。请启用备份加密后再导出。",
    ),
    "meshBindingInvalid": MessageLookupByLibrary.simpleMessage(
      "当前配置中绑定不可用，请编辑订阅或策略组选择。",
    ),
    "meshCleanupPending": MessageLookupByLibrary.simpleMessage(
      "身份清理待完成，将在内核下次成功应用配置后继续。",
    ),
    "meshClearKey": MessageLookupByLibrary.simpleMessage("移除已保存的密钥"),
    "meshConfirmDelete": MessageLookupByLibrary.simpleMessage("删除此本机节点及其绑定？"),
    "meshConfirmReset": MessageLookupByLibrary.simpleMessage(
      "更换设备身份并清除其凭据？之后可能需要重新授权。",
    ),
    "meshConnected": MessageLookupByLibrary.simpleMessage("已加入 Tailnet"),
    "meshConnecting": MessageLookupByLibrary.simpleMessage("连接中"),
    "meshControlUrl": MessageLookupByLibrary.simpleMessage("控制服务器（HTTPS）"),
    "meshCreate": MessageLookupByLibrary.simpleMessage("添加组网节点"),
    "meshCredentialError": MessageLookupByLibrary.simpleMessage(
      "请检查密钥并解锁系统安全存储后重试。",
    ),
    "meshDenied": MessageLookupByLibrary.simpleMessage("控制器已拒绝授权"),
    "meshDevices": MessageLookupByLibrary.simpleMessage("设备"),
    "meshDisconnected": MessageLookupByLibrary.simpleMessage("未连接"),
    "meshDnsNote": MessageLookupByLibrary.simpleMessage(
      "使用 Tailnet IP 访问。保留系统私人 DNS，不接管 MagicDNS。",
    ),
    "meshDuplicate": MessageLookupByLibrary.simpleMessage("复制节点"),
    "meshEasyInvalid": MessageLookupByLibrary.simpleMessage(
      "请检查网络名称、密钥、IPv4 和固定 TCP 对端。",
    ),
    "meshEasyNote": MessageLookupByLibrary.simpleMessage(
      "仅支持一个固定 IPv4 的加密 TCP 对端，不开放监听或 UDP 对端。",
    ),
    "meshEmpty": MessageLookupByLibrary.simpleMessage("为本机节点选择组网协议。"),
    "meshEnabled": MessageLookupByLibrary.simpleMessage("启用此节点"),
    "meshExit": MessageLookupByLibrary.simpleMessage("固定出口节点"),
    "meshExitUnavailable": MessageLookupByLibrary.simpleMessage(
      "固定出口节点不可用，请手动选择可用出口或仅访问 Tailnet。",
    ),
    "meshFailed": MessageLookupByLibrary.simpleMessage("连接失败"),
    "meshFront": MessageLookupByLibrary.simpleMessage("前置代理"),
    "meshGroups": MessageLookupByLibrary.simpleMessage("绑定策略组"),
    "meshHostname": MessageLookupByLibrary.simpleMessage("设备名称"),
    "meshInvalid": MessageLookupByLibrary.simpleMessage(
      "请检查名称、HTTPS 服务器、子网范围及绑定。",
    ),
    "meshJoin": MessageLookupByLibrary.simpleMessage("加入网络"),
    "meshJoined": MessageLookupByLibrary.simpleMessage("已加入网络"),
    "meshKeepKey": MessageLookupByLibrary.simpleMessage("留空保留已保存的密钥。"),
    "meshLeave": MessageLookupByLibrary.simpleMessage("退出网络"),
    "meshLogin": MessageLookupByLibrary.simpleMessage("登录"),
    "meshLogout": MessageLookupByLibrary.simpleMessage("退出登录"),
    "meshNeedsLogin": MessageLookupByLibrary.simpleMessage("需要登录"),
    "meshNetworkId": MessageLookupByLibrary.simpleMessage("网络 ID（16 位十六进制）"),
    "meshNetworkName": MessageLookupByLibrary.simpleMessage("网络名称"),
    "meshNetworkRoutes": MessageLookupByLibrary.simpleMessage("网络路由"),
    "meshNetworkSecret": MessageLookupByLibrary.simpleMessage("网络密钥"),
    "meshNoCore": MessageLookupByLibrary.simpleMessage("启动服务后可检查协议支持情况。"),
    "meshNoDevices": MessageLookupByLibrary.simpleMessage("暂无设备"),
    "meshNoExit": MessageLookupByLibrary.simpleMessage("仅访问 Tailnet"),
    "meshNoFront": MessageLookupByLibrary.simpleMessage("不使用前置代理"),
    "meshNodeId": MessageLookupByLibrary.simpleMessage("节点 ID"),
    "meshOffline": MessageLookupByLibrary.simpleMessage("离线"),
    "meshOnline": MessageLookupByLibrary.simpleMessage("在线"),
    "meshOpenLogin": MessageLookupByLibrary.simpleMessage("打开登录页面"),
    "meshOperationFailed": MessageLookupByLibrary.simpleMessage(
      "操作失败，请检查绑定、前置代理和认证信息后重试。",
    ),
    "meshPeer": MessageLookupByLibrary.simpleMessage("固定 TCP 对端"),
    "meshPeers": MessageLookupByLibrary.simpleMessage("对端"),
    "meshProfileCount": m82,
    "meshReset": MessageLookupByLibrary.simpleMessage("重置身份"),
    "meshRoutes": MessageLookupByLibrary.simpleMessage("允许的子网 CIDR（每行一个）"),
    "meshRoutesNote": MessageLookupByLibrary.simpleMessage(
      "可选。不添加系统路由，仅允许列出的子网目标使用此节点。",
    ),
    "meshScope": MessageLookupByLibrary.simpleMessage(
      "加入组网不代表所有设备均可访问，连接仍遵循当前代理模式与规则。",
    ),
    "meshSingleActive": MessageLookupByLibrary.simpleMessage(
      "启用此节点会停用当前组网节点，是否继续？",
    ),
    "meshStartService": MessageLookupByLibrary.simpleMessage(
      "启动 Fluxora 服务后可连接。",
    ),
    "meshTailnetNote": MessageLookupByLibrary.simpleMessage(
      "登录或使用 Auth Key，可指定固定出口。",
    ),
    "meshTimeout": MessageLookupByLibrary.simpleMessage("操作超时，可以手动重试。"),
    "meshTitle": MessageLookupByLibrary.simpleMessage("组网"),
    "meshUnsupported": MessageLookupByLibrary.simpleMessage("当前内核不支持此协议。"),
    "meshWaitingPeer": MessageLookupByLibrary.simpleMessage("等待对端连接"),
    "meshZeroInvalid": MessageLookupByLibrary.simpleMessage(
      "请输入有效的 16 位十六进制网络 ID。",
    ),
    "meshZeroNote": MessageLookupByLibrary.simpleMessage(
      "通过网络 ID 加入，可能需要控制器批准。不会创建系统网卡。",
    ),
    "messageTest": MessageLookupByLibrary.simpleMessage("消息测试"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("这是一条消息。"),
    "min": MessageLookupByLibrary.simpleMessage("最小"),
    "minimize": MessageLookupByLibrary.simpleMessage("最小化"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("退出最小化"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage("修改系统默认退出事件"),
    "minutes": m83,
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合端口"),
    "mode": MessageLookupByLibrary.simpleMessage("模式"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("单色"),
    "months": m84,
    "more": MessageLookupByLibrary.simpleMessage("查看"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage("更多 IP 信息"),
    "name": MessageLookupByLibrary.simpleMessage("名称"),
    "nameSort": MessageLookupByLibrary.simpleMessage("按名称排序"),
    "nameserver": MessageLookupByLibrary.simpleMessage("域名服务器"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage("用于解析域名"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("域名服务器策略"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage("指定对应域名服务器策略"),
    "nativeAbout": MessageLookupByLibrary.simpleMessage("关于 Fluxora"),
    "nativeBringAllFront": MessageLookupByLibrary.simpleMessage("前置全部窗口"),
    "nativeCapitalize": MessageLookupByLibrary.simpleMessage("词首字母大写"),
    "nativeCheckDocument": MessageLookupByLibrary.simpleMessage("立即检查文稿"),
    "nativeCheckGrammar": MessageLookupByLibrary.simpleMessage("检查拼写时检查语法"),
    "nativeCheckTyping": MessageLookupByLibrary.simpleMessage("输入时检查拼写"),
    "nativeCloseWindow": MessageLookupByLibrary.simpleMessage("关闭窗口"),
    "nativeCorrectSpelling": MessageLookupByLibrary.simpleMessage("自动纠正拼写"),
    "nativeDataDetectors": MessageLookupByLibrary.simpleMessage("数据检测器"),
    "nativeFind": MessageLookupByLibrary.simpleMessage("查找"),
    "nativeFindNext": MessageLookupByLibrary.simpleMessage("查找下一个"),
    "nativeFindPrevious": MessageLookupByLibrary.simpleMessage("查找上一个"),
    "nativeFindReplace": MessageLookupByLibrary.simpleMessage("查找与替换…"),
    "nativeFindSelection": MessageLookupByLibrary.simpleMessage("使用所选内容查找"),
    "nativeFullScreen": MessageLookupByLibrary.simpleMessage("进入全屏"),
    "nativeHelp": MessageLookupByLibrary.simpleMessage("帮助"),
    "nativeHide": MessageLookupByLibrary.simpleMessage("隐藏 Fluxora"),
    "nativeHideOthers": MessageLookupByLibrary.simpleMessage("隐藏其他"),
    "nativeJumpSelection": MessageLookupByLibrary.simpleMessage("跳到所选内容"),
    "nativeLowerCase": MessageLookupByLibrary.simpleMessage("转换为小写"),
    "nativePasteMatch": MessageLookupByLibrary.simpleMessage("粘贴并匹配样式"),
    "nativeQuit": MessageLookupByLibrary.simpleMessage("退出 Fluxora"),
    "nativeServices": MessageLookupByLibrary.simpleMessage("服务"),
    "nativeShowAll": MessageLookupByLibrary.simpleMessage("全部显示"),
    "nativeShowSpelling": MessageLookupByLibrary.simpleMessage("显示拼写与语法"),
    "nativeShowSubstitutions": MessageLookupByLibrary.simpleMessage("显示替换"),
    "nativeSmartCopy": MessageLookupByLibrary.simpleMessage("智能拷贝与粘贴"),
    "nativeSmartDashes": MessageLookupByLibrary.simpleMessage("智能破折号"),
    "nativeSmartLinks": MessageLookupByLibrary.simpleMessage("智能链接"),
    "nativeSmartQuotes": MessageLookupByLibrary.simpleMessage("智能引号"),
    "nativeSpeech": MessageLookupByLibrary.simpleMessage("语音"),
    "nativeSpelling": MessageLookupByLibrary.simpleMessage("拼写"),
    "nativeSpellingGrammar": MessageLookupByLibrary.simpleMessage("拼写与语法"),
    "nativeStartSpeaking": MessageLookupByLibrary.simpleMessage("开始朗读"),
    "nativeStopSpeaking": MessageLookupByLibrary.simpleMessage("停止朗读"),
    "nativeSubstitutions": MessageLookupByLibrary.simpleMessage("替换"),
    "nativeTextReplacement": MessageLookupByLibrary.simpleMessage("文本替换"),
    "nativeTransformations": MessageLookupByLibrary.simpleMessage("转换"),
    "nativeUpperCase": MessageLookupByLibrary.simpleMessage("转换为大写"),
    "nativeView": MessageLookupByLibrary.simpleMessage("显示"),
    "nativeWindow": MessageLookupByLibrary.simpleMessage("窗口"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage("触感反馈"),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "底部导航栏切换震动反馈",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("连接"),
    "navTools": MessageLookupByLibrary.simpleMessage("更多"),
    "network": MessageLookupByLibrary.simpleMessage("网络"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("修改网络相关设置"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("网络检测"),
    "networkDetectionUrl": MessageLookupByLibrary.simpleMessage("网络检测链接"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "网络异常，请稍后再试",
    ),
    "networkEvidenceCaptureNewRequest": MessageLookupByLibrary.simpleMessage(
      "可在应用中重新发起请求，再查看新连接。",
    ),
    "networkEvidenceChainFailed": MessageLookupByLibrary.simpleMessage(
      "链路探测报告失败。",
    ),
    "networkEvidenceCode": MessageLookupByLibrary.simpleMessage("证据代码"),
    "networkEvidenceDirect": MessageLookupByLibrary.simpleMessage(
      "观测到的路径使用 DIRECT。",
    ),
    "networkEvidenceInsufficient": MessageLookupByLibrary.simpleMessage(
      "现有证据不足以确认此连接的路径。",
    ),
    "networkEvidenceNoSnapshot": MessageLookupByLibrary.simpleMessage(
      "未捕获到连接快照。",
    ),
    "networkEvidenceObserved": MessageLookupByLibrary.simpleMessage(
      "已观测到连接路径；尚未验证端到端可达性。",
    ),
    "networkEvidenceRejected": MessageLookupByLibrary.simpleMessage(
      "观测到的策略拒绝了此连接。",
    ),
    "networkEvidenceReviewRule": MessageLookupByLibrary.simpleMessage(
      "如果与预期不符，请核对命中的规则。",
    ),
    "networkEvidenceSummary": MessageLookupByLibrary.simpleMessage("网络证据"),
    "networkEvidenceTags": MessageLookupByLibrary.simpleMessage("证据标签"),
    "networkEvidenceTimeout": MessageLookupByLibrary.simpleMessage("链路探测超时。"),
    "networkFix": MessageLookupByLibrary.simpleMessage("网络修复"),
    "networkFixClearFlag": MessageLookupByLibrary.simpleMessage("清除本地标记"),
    "networkFixConfirm": MessageLookupByLibrary.simpleMessage(
      "将修改所有用户的 Windows 联网检测，包括 DNS、网页探测、计时和轮询。退出后仍生效，关闭此项仅还原仍由 Fluxora 管理的值。",
    ),
    "networkFixDenied": MessageLookupByLibrary.simpleMessage("未获得管理员权限或已取消授权。"),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage("修复系统网络检测地球图标问题"),
    "networkFixExternal": MessageLookupByLibrary.simpleMessage("已保留其他程序所做的更改。"),
    "networkFixNoSnapshot": MessageLookupByLibrary.simpleMessage(
      "找不到原值记录，已保留 Windows 当前设置。",
    ),
    "networkFixRecovery": MessageLookupByLibrary.simpleMessage(
      "设置已变化或仅部分生效，请先还原剩余修改再重试。",
    ),
    "networkFixUnverified": MessageLookupByLibrary.simpleMessage(
      "无法核实 Windows 联网检测设置。",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage("网卡"),
    "networkLabel": MessageLookupByLibrary.simpleMessage("传输层"),
    "networkMatch": MessageLookupByLibrary.simpleMessage("网络匹配"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "输入 IP、CIDR 或 Gateway:IP/CIDR",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("网络速度"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage("网速通知"),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "在通知栏显示网速和订阅信息",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("网络类型"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("中性"),
    "noAnimation": MessageLookupByLibrary.simpleMessage("默认"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage("未找到备份文件"),
    "noData": MessageLookupByLibrary.simpleMessage("暂无数据"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("暂无快捷键"),
    "noIcon": MessageLookupByLibrary.simpleMessage("无图标"),
    "noInfo": MessageLookupByLibrary.simpleMessage("暂无信息"),
    "noInvalidProxies": MessageLookupByLibrary.simpleMessage("当前没有不可用的失效节点"),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage("暂无更多信息"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("无网络"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("无网络应用"),
    "noNodesInGroup": MessageLookupByLibrary.simpleMessage("当前分组内暂无节点"),
    "noNodesInGroupHint": MessageLookupByLibrary.simpleMessage(
      "点击右下方「手动添加节点」或右上角「批量导入链接」",
    ),
    "noProfileInEffect": MessageLookupByLibrary.simpleMessage("当前没有生效的配置"),
    "noProxy": MessageLookupByLibrary.simpleMessage("暂无代理"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage("请创建配置或者添加有效配置文件"),
    "noResolve": MessageLookupByLibrary.simpleMessage("不解析 IP"),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage("未获取到状态"),
    "noUsageData": MessageLookupByLibrary.simpleMessage("无用量统计"),
    "nodeAdded": m85,
    "nodeAllProtocols": MessageLookupByLibrary.simpleMessage("全部协议"),
    "nodeCleanUnavailable": MessageLookupByLibrary.simpleMessage("清理不可用配置"),
    "nodeCleanUnavailableConfirm": m86,
    "nodeCleanUnavailableNone": MessageLookupByLibrary.simpleMessage(
      "没有可清理的失败节点",
    ),
    "nodeCleanupDifferent": MessageLookupByLibrary.simpleMessage(
      "同一端点，配置不同，已保留",
    ),
    "nodeCleanupFailures": MessageLookupByLibrary.simpleMessage("需连续两次测速失败"),
    "nodeCleanupIdentical": MessageLookupByLibrary.simpleMessage("除名称外配置相同"),
    "nodeCleanupKeep": MessageLookupByLibrary.simpleMessage("保留"),
    "nodeCleanupProtected": MessageLookupByLibrary.simpleMessage(
      "已保留有引用或名称冲突的节点",
    ),
    "nodeCleanupRenewal": MessageLookupByLibrary.simpleMessage(
      "仅修改本地配置，来自订阅的节点下次更新时可能重新出现。",
    ),
    "nodeClearResults": MessageLookupByLibrary.simpleMessage("清理测速结果"),
    "nodeDelayAmbiguous": MessageLookupByLibrary.simpleMessage("来源不明确，未记录"),
    "nodeDelayEmpty": MessageLookupByLibrary.simpleMessage("此目标暂无测速记录"),
    "nodeDelayHistory": MessageLookupByLibrary.simpleMessage("测速记录 · 最近 30 分钟"),
    "nodeDelayInconclusive": MessageLookupByLibrary.simpleMessage("结果未确认"),
    "nodeDelayMedian": MessageLookupByLibrary.simpleMessage("中位数"),
    "nodeDelaySamples": MessageLookupByLibrary.simpleMessage("有效样本"),
    "nodeDeleteDuplicates": MessageLookupByLibrary.simpleMessage("删除重复服务器"),
    "nodeDeleteNoChange": MessageLookupByLibrary.simpleMessage(
      "没有节点被删除（配置文件未改变）",
    ),
    "nodeDeleted": m87,
    "nodeDeletedCount": m88,
    "nodeDetailCancel": MessageLookupByLibrary.simpleMessage("取消"),
    "nodeDetailClose": MessageLookupByLibrary.simpleMessage("关闭"),
    "nodeDetailCopied": MessageLookupByLibrary.simpleMessage("已复制到剪贴板"),
    "nodeDetailCopyConfig": MessageLookupByLibrary.simpleMessage("复制配置"),
    "nodeDetailEdit": MessageLookupByLibrary.simpleMessage("编辑"),
    "nodeDetailEditTitle": m89,
    "nodeDetailMissing": MessageLookupByLibrary.simpleMessage(
      "找不到这个节点的原始配置（可能来自策略组或已被订阅更新替换）",
    ),
    "nodeDetailModified": MessageLookupByLibrary.simpleMessage("已修改"),
    "nodeDetailRestore": MessageLookupByLibrary.simpleMessage("恢复原始配置"),
    "nodeDetailRestored": MessageLookupByLibrary.simpleMessage(
      "已恢复订阅原始配置，重启内核后生效",
    ),
    "nodeDetailSave": MessageLookupByLibrary.simpleMessage("保存"),
    "nodeDetailSaved": MessageLookupByLibrary.simpleMessage("已保存本地修改，重启内核后生效"),
    "nodeDuplicatesDelete": m90,
    "nodeDuplicatesFound": m91,
    "nodeDuplicatesNone": MessageLookupByLibrary.simpleMessage("没有重复服务器"),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("节点排除"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage(
      "按节点名称匹配，如 HK|香港。加 (?i) 可忽略大小写，留空恢复全部节点；不删除订阅内容。",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|香港|🇭🇰",
    ),
    "nodeExport": MessageLookupByLibrary.simpleMessage("导出节点"),
    "nodeExportDone": MessageLookupByLibrary.simpleMessage("已复制到剪贴板"),
    "nodeExportEmpty": MessageLookupByLibrary.simpleMessage("未选择节点"),
    "nodeExportTitle": MessageLookupByLibrary.simpleMessage("导出的链接"),
    "nodeManagement": m92,
    "nodeName": MessageLookupByLibrary.simpleMessage("节点名称"),
    "nodeNameHint": m93,
    "nodeNameLabel": MessageLookupByLibrary.simpleMessage("节点名称"),
    "nodeNoMatches": MessageLookupByLibrary.simpleMessage("没有匹配的节点"),
    "nodeOnlyFailed": MessageLookupByLibrary.simpleMessage("只看失败"),
    "nodeProtocol": MessageLookupByLibrary.simpleMessage("节点协议"),
    "nodeProviderReadOnly": MessageLookupByLibrary.simpleMessage(
      "由订阅源管理，可查看和导出；编辑或删除请在订阅源中操作。",
    ),
    "nodeQualityHistory": MessageLookupByLibrary.simpleMessage("节点质量 · 近 7 天"),
    "nodeSearchHint": MessageLookupByLibrary.simpleMessage("搜索节点名或服务器"),
    "nodeSelectAll": MessageLookupByLibrary.simpleMessage("全选"),
    "nodeSortDefault": MessageLookupByLibrary.simpleMessage("默认顺序"),
    "nodeSortDelay": MessageLookupByLibrary.simpleMessage("按延迟"),
    "nodeSortName": MessageLookupByLibrary.simpleMessage("按名称"),
    "nodeSortProtocol": MessageLookupByLibrary.simpleMessage("按协议"),
    "nodeStandaloneUnsupported": MessageLookupByLibrary.simpleMessage(
      "Core X 不支持独立 ShadowTLS 或 Juicity。请在兼容节点中嵌套使用 ShadowTLS。本次未导入任何节点。",
    ),
    "nodeTestAll": MessageLookupByLibrary.simpleMessage("全部测速"),
    "nodeTestCancel": MessageLookupByLibrary.simpleMessage("取消测速"),
    "nodeTestUnavailable": MessageLookupByLibrary.simpleMessage(
      "请先应用该订阅再进行 URL 测速",
    ),
    "nodeTestingProgress": m94,
    "nodeUnsupportedLegacy": MessageLookupByLibrary.simpleMessage(
      "独立协议不受支持。请编辑配置修正或删除此节点。",
    ),
    "nodeUpdateSubscription": MessageLookupByLibrary.simpleMessage("更新当前组订阅"),
    "none": MessageLookupByLibrary.simpleMessage("无"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("不推荐"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage("当前代理组无法选中"),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("未解锁"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage("高优先级"),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "调整当前通知栏为前台高优先级",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "高优先级通知在有些定制系统上可以缓解后台核心保活的问题，如果你的 VPN 服务当前运行正常，这个选项建议继续保持关闭，确定要开启吗",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("NTP"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage("使用 NTP 时间服务"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("更新时间"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("端口"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("服务器"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("状态"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage("开启 NTP 时间服务"),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage("没有配置文件,请先添加配置文件"),
    "nullTip": m95,
    "numberTip": m96,
    "obfsModeLabel": MessageLookupByLibrary.simpleMessage("混淆模式"),
    "obfsNoneOff": MessageLookupByLibrary.simpleMessage("无 (关闭)"),
    "officialCommunity": MessageLookupByLibrary.simpleMessage("官方社区"),
    "oneColumn": MessageLookupByLibrary.simpleMessage("一列"),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("在线面板"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("仅图标"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage("仅第三方应用"),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage("代理流量统计"),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "开启后将只统计代理流量",
    ),
    "open": MessageLookupByLibrary.simpleMessage("打开"),
    "openDashboard": MessageLookupByLibrary.simpleMessage("打开 Zashboard"),
    "openGateway": MessageLookupByLibrary.simpleMessage("打开网关"),
    "openSettings": MessageLookupByLibrary.simpleMessage("打开设置"),
    "openSubscriptionWebsite": MessageLookupByLibrary.simpleMessage("打开订阅网站"),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("归属 / ASN"),
    "optionalDashboardDescription": MessageLookupByLibrary.simpleMessage(
      "首次打开网页面板时下载，下载后可离线使用。",
    ),
    "optionalMrsDescription": MessageLookupByLibrary.simpleMessage(
      "可选离线规则包。提前下载后，使用包内规则无需再次联网。",
    ),
    "optionalResourceFailed": MessageLookupByLibrary.simpleMessage(
      "下载失败，请检查网络后重试。",
    ),
    "optionalResourceReady": MessageLookupByLibrary.simpleMessage(
      "已下载 · 可离线使用",
    ),
    "options": MessageLookupByLibrary.simpleMessage("选项"),
    "other": MessageLookupByLibrary.simpleMessage("其他"),
    "otherContributors": MessageLookupByLibrary.simpleMessage("其他贡献者(随机排序)"),
    "otherSettings": MessageLookupByLibrary.simpleMessage("增强工具"),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage("修改增强工具设置"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("出站模式"),
    "override": MessageLookupByLibrary.simpleMessage("覆写"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage("覆写代理相关配置"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage("覆盖目标地址"),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "使用嗅探结果覆盖连接目标地址",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("覆写 DNS"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "开启后将覆盖配置中的 DNS 选项",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "覆写Experimental",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "开启后将覆盖配置中的实验性配置",
    ),
    "overrideInvalidTip": MessageLookupByLibrary.simpleMessage("在脚本模式下不生效"),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("覆写 NTP"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "开启后将覆盖配置中的 NTP 选项",
    ),
    "overrideOriginRules": MessageLookupByLibrary.simpleMessage("覆盖原始规则"),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage("覆写 Sniffer"),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "开启后将覆盖配置中的 Sniffer 选项",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage("覆盖配置"),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage("覆写 Tunnel"),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "开启后将覆盖配置中的 Tunnel 选项",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "权限被拒绝。没有权限无法访问应用列表。",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "此功能需要访问已安装应用列表的权限。是否授予此权限？",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("调色板"),
    "parseNoValidNode": MessageLookupByLibrary.simpleMessage(
      "未能识别到有效代理信息，请检查格式",
    ),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("解析纯 IP 连接"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage("解析纯 IP 连接"),
    "password": MessageLookupByLibrary.simpleMessage("密码"),
    "passwordAuth": MessageLookupByLibrary.simpleMessage("密码"),
    "passwordMismatch": MessageLookupByLibrary.simpleMessage("两次输入的密码不一致"),
    "paste": MessageLookupByLibrary.simpleMessage("粘贴"),
    "pasteFromClipboard": MessageLookupByLibrary.simpleMessage("从剪贴板粘贴"),
    "peerPublicKey": MessageLookupByLibrary.simpleMessage("对端公钥"),
    "pickerLatency": MessageLookupByLibrary.simpleMessage("延迟"),
    "pickerName": MessageLookupByLibrary.simpleMessage("名称"),
    "pickerNoDelay": MessageLookupByLibrary.simpleMessage(
      "暂无延迟数据：尚未测得任何节点延迟，当前按名称排序",
    ),
    "pickerProbing": MessageLookupByLibrary.simpleMessage("正在探测节点延迟…"),
    "pickerSmart": MessageLookupByLibrary.simpleMessage("智能"),
    "pin": MessageLookupByLibrary.simpleMessage("置顶"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("请绑定 WebDAV"),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "请先关闭系统代理",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage("请先关闭虚拟网卡"),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage("请输入脚本名称"),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "请输入管理员密码",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage("请上传文件"),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "请上传有效的二维码",
    ),
    "port": MessageLookupByLibrary.simpleMessage("端口"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage("请输入不同的端口"),
    "portFallback": MessageLookupByLibrary.simpleMessage("端口自动避让"),
    "portFallbackDesc": MessageLookupByLibrary.simpleMessage(
      "配置的端口被占用时，临时使用其他端口",
    ),
    "portFallbackNotice": m97,
    "portFallbackNoticeSwitch": MessageLookupByLibrary.simpleMessage("端口避让时通知"),
    "portFallbackNoticeSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "端口被占用、本次会话改用其他端口时弹出提示",
    ),
    "portLabel": MessageLookupByLibrary.simpleMessage("端口"),
    "portTip": m98,
    "powerSwitch": MessageLookupByLibrary.simpleMessage("启动开关"),
    "preProxyOptionCustom": MessageLookupByLibrary.simpleMessage(
      "✏️ 手动输入前置节点名称...",
    ),
    "preProxyOptionNone": MessageLookupByLibrary.simpleMessage("无 (直连订阅节点)"),
    "preProxySectionDesc": MessageLookupByLibrary.simpleMessage(
      "流量进入订阅节点前，先经由前置节点穿透中继。可用于拯救被封锁的节点。",
    ),
    "preProxySectionTitle": MessageLookupByLibrary.simpleMessage("1. 前置代理"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage("优先使用 DoH 的 HTTP/3"),
    "preparingInstall": MessageLookupByLibrary.simpleMessage("正在准备安装包"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("请按下按键"),
    "preventDnsLeak": MessageLookupByLibrary.simpleMessage("防止 DNS 泄露"),
    "preventDnsLeakDesc": MessageLookupByLibrary.simpleMessage(
      "让 DNS 全程在隧道内解析，并把路由器/运营商解析器替换为公共 DoH，避免解析请求被本地网络看到。",
    ),
    "preventWebRtcLeak": MessageLookupByLibrary.simpleMessage(
      "防 WebRTC 真实 IP 泄露",
    ),
    "preventWebRtcLeakDesc": MessageLookupByLibrary.simpleMessage(
      "拦截 STUN/TURN 探测，彻底杜绝真实公网 IP 暴露，保障海外养号与跨境电商安全",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("预览"),
    "privateIp": MessageLookupByLibrary.simpleMessage("私有 / 局域网 IP 地址"),
    "privateKey": MessageLookupByLibrary.simpleMessage("私钥"),
    "processNamesHint": MessageLookupByLibrary.simpleMessage("每行一个应用包名或进程名"),
    "processNamesInvalid": MessageLookupByLibrary.simpleMessage(
      "请输入应用包名或进程名，每行一个，不含逗号或控制字符。",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("配置"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage("配置文件规则"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("请输入有效间隔时间格式"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("请输入自动更新间隔时间"),
    "profileChainChoose": MessageLookupByLibrary.simpleMessage("选择节点"),
    "profileChainDeferredNode": MessageLookupByLibrary.simpleMessage(
      "来自动态配置，将在应用时校验",
    ),
    "profileChainDialogTitle": m99,
    "profileChainDisabledHint": MessageLookupByLibrary.simpleMessage(
      "节点选择保留，应用时不启用链路",
    ),
    "profileChainDraftPreview": MessageLookupByLibrary.simpleMessage("待应用预览"),
    "profileChainEditorTitle": MessageLookupByLibrary.simpleMessage("代理链路配置"),
    "profileChainEmpty": MessageLookupByLibrary.simpleMessage("订阅中暂无节点，请先检查配置"),
    "profileChainEnableHint": MessageLookupByLibrary.simpleMessage(
      "使用所选前置与落地节点",
    ),
    "profileChainEnableTitle": MessageLookupByLibrary.simpleMessage("启用此订阅的链路"),
    "profileChainGlobalOverride": MessageLookupByLibrary.simpleMessage(
      "全局链式代理已启用，此处设置会保留",
    ),
    "profileChainInactive": MessageLookupByLibrary.simpleMessage("未启用"),
    "profileChainInvalidPath": MessageLookupByLibrary.simpleMessage(
      "链路引用存在冲突，请检查所选节点",
    ),
    "profileChainLandingRole": MessageLookupByLibrary.simpleMessage("落地代理"),
    "profileChainLoading": MessageLookupByLibrary.simpleMessage("正在读取订阅节点…"),
    "profileChainMissingNode": MessageLookupByLibrary.simpleMessage(
      "原节点已不在订阅中，请重新选择",
    ),
    "profileChainPolicy": MessageLookupByLibrary.simpleMessage("策略组"),
    "profileChainPreRole": MessageLookupByLibrary.simpleMessage("前置代理"),
    "profileChainProxies": MessageLookupByLibrary.simpleMessage("前置与落地代理"),
    "profileChainSaved": MessageLookupByLibrary.simpleMessage("已保存前置与落地代理设置"),
    "profileChainSaving": MessageLookupByLibrary.simpleMessage("正在保存并应用…"),
    "profileChainUnsaved": MessageLookupByLibrary.simpleMessage("未保存"),
    "profileChainWarpEntry": MessageLookupByLibrary.simpleMessage("WARP 入口"),
    "profileChainWarpExit": MessageLookupByLibrary.simpleMessage("WARP 出口"),
    "profileChainWarpMissing": MessageLookupByLibrary.simpleMessage(
      "请先在 WARP 中配置密钥",
    ),
    "profileDragSort": MessageLookupByLibrary.simpleMessage("拖动卡片排序"),
    "profileDragSortHint": MessageLookupByLibrary.simpleMessage(
      "长按卡片拖动排序，松手后自动保存",
    ),
    "profileFallbackFailed": MessageLookupByLibrary.simpleMessage("旧配置也无法恢复"),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "配置文件已经修改，是否关闭自动更新？",
    ),
    "profileImportFailed": m100,
    "profileManageNodes": MessageLookupByLibrary.simpleMessage("节点管理 / 添加节点"),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入配置名称",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage("配置文件解析错误"),
    "profileSkipCertVerifyHint": MessageLookupByLibrary.simpleMessage(
      "仅此订阅的下载生效，连接可能不安全",
    ),
    "profileSortDone": MessageLookupByLibrary.simpleMessage("完成"),
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入有效配置 URL",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入配置 URL",
    ),
    "profileUserAgent": MessageLookupByLibrary.simpleMessage("订阅 User-Agent"),
    "profileUserAgentHint": MessageLookupByLibrary.simpleMessage("默认（Fluxora）"),
    "profileUserAgentInvalid": MessageLookupByLibrary.simpleMessage(
      "请输入单行英文、数字或符号",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("配置"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("配置排序"),
    "progress": MessageLookupByLibrary.simpleMessage("进程"),
    "project": MessageLookupByLibrary.simpleMessage("项目"),
    "protocol": MessageLookupByLibrary.simpleMessage("代理协议"),
    "providerImportInterrupted": MessageLookupByLibrary.simpleMessage(
      "上次导入未完成，原文件保存在应用数据目录的 .provider-recovery 中。请重新加载配置并检查来源。",
    ),
    "providerImportUnsupported": MessageLookupByLibrary.simpleMessage(
      "仅支持可验证的文本来源，未替换原文件。",
    ),
    "providerImportUnverified": MessageLookupByLibrary.simpleMessage(
      "无法确认更新结果，请重新加载配置并检查来源。",
    ),
    "providers": MessageLookupByLibrary.simpleMessage("提供者"),
    "provinceAndCity": MessageLookupByLibrary.simpleMessage("省份 / 城市"),
    "proxies": MessageLookupByLibrary.simpleMessage("代理"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("代理节点"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("代理设置"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("代理链"),
    "proxyCheckAuthNotRequired": MessageLookupByLibrary.simpleMessage(
      "认证：服务端免密放行，密码未被验证",
    ),
    "proxyCheckAuthRejected": MessageLookupByLibrary.simpleMessage("认证：被服务端拒绝"),
    "proxyCheckAuthUnknown": MessageLookupByLibrary.simpleMessage("认证：尚未验证"),
    "proxyCheckAuthVerified": MessageLookupByLibrary.simpleMessage(
      "认证：账号密码已被服务端接受",
    ),
    "proxyCheckCurrentRoute": MessageLookupByLibrary.simpleMessage("通过当前连接"),
    "proxyCheckCurrentRouteHint": MessageLookupByLibrary.simpleMessage(
      "通过当前运行规则连接此代理，再验证账号密码及 HTTPS 出口；不代表已验证配置中的每个前置跳板。",
    ),
    "proxyCheckDirect": MessageLookupByLibrary.simpleMessage("直接连接"),
    "proxyCheckDirectHint": MessageLookupByLibrary.simpleMessage(
      "直接验证当前填写的账号密码和 HTTPS 出口，不经过前置跳板。",
    ),
    "proxyCheckExit": MessageLookupByLibrary.simpleMessage("出口 IP"),
    "proxyCheckInvalidAddress": MessageLookupByLibrary.simpleMessage(
      "请输入有效的服务器地址和端口（1–65535）。",
    ),
    "proxyCheckResidentialUnknown": MessageLookupByLibrary.simpleMessage(
      "住宅属性：IP 数据源未提供可靠判定",
    ),
    "proxyCheckStartService": MessageLookupByLibrary.simpleMessage(
      "请先启动服务，再通过当前连接测试。",
    ),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("代理组"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("代理组"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("代理域名服务器"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage("用于解析代理节点的域名"),
    "proxyPort": MessageLookupByLibrary.simpleMessage("代理端口"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage("设置 Clash 监听端口"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("代理提供者"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage("代理集"),
    "pskKey": MessageLookupByLibrary.simpleMessage("PSK 预共享密钥"),
    "pulse": MessageLookupByLibrary.simpleMessage("脉冲律动"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("纯黑模式"),
    "qrcode": MessageLookupByLibrary.simpleMessage("二维码"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage("扫描二维码获取配置文件"),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage("禁用 QUIC 显式拥塞通知"),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "禁用 QUIC 的显式拥塞通知功能",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage("禁用 QUIC 通用分段卸载"),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "禁用 QUIC 的通用分段卸载功能",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage("QUIC 端口嗅探"),
    "quickControlApplication": MessageLookupByLibrary.simpleMessage(
      "打开 Fluxora",
    ),
    "quickControlCancelStart": MessageLookupByLibrary.simpleMessage("取消连接"),
    "quickControlConfirmStop": MessageLookupByLibrary.simpleMessage("停止服务前确认"),
    "quickControlDiagnostics": MessageLookupByLibrary.simpleMessage("连接诊断"),
    "quickControlInApp": MessageLookupByLibrary.simpleMessage(
      "此平台在 Fluxora 内打开快捷面板。",
    ),
    "quickControlLegacyClick": MessageLookupByLibrary.simpleMessage("保留原有行为"),
    "quickControlLinuxMenu": MessageLookupByLibrary.simpleMessage(
      "托盘点击由桌面环境管理，可通过菜单或此页面打开快捷控制。",
    ),
    "quickControlMenu": MessageLookupByLibrary.simpleMessage("系统菜单"),
    "quickControlMoreNodes": MessageLookupByLibrary.simpleMessage("更多节点…"),
    "quickControlProxyUnavailable": MessageLookupByLibrary.simpleMessage(
      "当前平台后端未提供系统代理切换。",
    ),
    "quickControlRestore": MessageLookupByLibrary.simpleMessage("恢复快捷控制默认设置"),
    "quickControlSettings": MessageLookupByLibrary.simpleMessage("快捷控制设置"),
    "quickControlShowDiagnostics": MessageLookupByLibrary.simpleMessage(
      "显示连接诊断",
    ),
    "quickControlShowMode": MessageLookupByLibrary.simpleMessage("显示代理模式"),
    "quickControlShowNode": MessageLookupByLibrary.simpleMessage("显示节点切换"),
    "quickControlShowProxy": MessageLookupByLibrary.simpleMessage("显示系统代理"),
    "quickControlShowSpeed": MessageLookupByLibrary.simpleMessage("显示实时流量"),
    "quickControlShowTun": MessageLookupByLibrary.simpleMessage("显示 TUN 开关"),
    "quickControlStopQuestion": MessageLookupByLibrary.simpleMessage("停止当前连接？"),
    "quickControlTileLongPress": MessageLookupByLibrary.simpleMessage(
      "长按磁贴打开快捷控制",
    ),
    "quickControlTileLongPressDescription":
        MessageLookupByLibrary.simpleMessage("关闭后将打开 Fluxora 应用。"),
    "quickControlTitle": MessageLookupByLibrary.simpleMessage("快捷控制"),
    "quickControlUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "系统尚未确认此更改，请查看连接详情。",
    ),
    "quickControlUnknown": MessageLookupByLibrary.simpleMessage("待确认"),
    "quickImport": MessageLookupByLibrary.simpleMessage("快速智能导入"),
    "quickImportDesc": MessageLookupByLibrary.simpleMessage(
      "支持 IP:端口:用户名:密码、链接等格式一键导入",
    ),
    "quickResponse": MessageLookupByLibrary.simpleMessage("快速响应"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage("网络发生变化时主动断开连接"),
    "quickSwitch": MessageLookupByLibrary.simpleMessage("快速切换"),
    "r28AccessType": MessageLookupByLibrary.simpleMessage("系统报告的网络类型"),
    "r28After": MessageLookupByLibrary.simpleMessage("变化后"),
    "r28Background": MessageLookupByLibrary.simpleMessage("后台"),
    "r28Before": MessageLookupByLibrary.simpleMessage("变化前"),
    "r28Bluetooth": MessageLookupByLibrary.simpleMessage("蓝牙网络"),
    "r28Caution": MessageLookupByLibrary.simpleMessage(
      "网络类型不能证明互联网可用，也不能证明流量已由 VPN 接管。",
    ),
    "r28Checks": MessageLookupByLibrary.simpleMessage("可检查的现有项目"),
    "r28ClearConfirm": MessageLookupByLibrary.simpleMessage("清除此应用会话的网络事件记录？"),
    "r28Concurrent": MessageLookupByLibrary.simpleMessage("同一时间段的变化"),
    "r28ConfigChange": MessageLookupByLibrary.simpleMessage("配置代次发生变化"),
    "r28ConnectionChange": MessageLookupByLibrary.simpleMessage("连接检测结果发生变化"),
    "r28Correlation": MessageLookupByLibrary.simpleMessage("证据关联"),
    "r28Detached": MessageLookupByLibrary.simpleMessage("已分离"),
    "r28DirectlyObserved": MessageLookupByLibrary.simpleMessage("直接观测"),
    "r28DnsChange": MessageLookupByLibrary.simpleMessage("DNS 状态发生变化"),
    "r28DnsFailure": MessageLookupByLibrary.simpleMessage("私人 DNS 刷新失败"),
    "r28Empty": MessageLookupByLibrary.simpleMessage("本次应用会话尚无网络变化记录。"),
    "r28Ethernet": MessageLookupByLibrary.simpleMessage("以太网"),
    "r28EvidenceLevel": MessageLookupByLibrary.simpleMessage("证据可确认程度"),
    "r28EvidenceSource": MessageLookupByLibrary.simpleMessage("证据来源"),
    "r28Facts": MessageLookupByLibrary.simpleMessage("已观测事实"),
    "r28FilterAll": MessageLookupByLibrary.simpleMessage("全部"),
    "r28FilterDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "r28FilterFailures": MessageLookupByLibrary.simpleMessage("失败"),
    "r28FilterNetwork": MessageLookupByLibrary.simpleMessage("网络"),
    "r28FilterRecovery": MessageLookupByLibrary.simpleMessage("恢复"),
    "r28FilterTunnel": MessageLookupByLibrary.simpleMessage("VPN / 隧道"),
    "r28Foreground": MessageLookupByLibrary.simpleMessage("前台"),
    "r28Hidden": MessageLookupByLibrary.simpleMessage("隐藏"),
    "r28HistoryLimit": MessageLookupByLibrary.simpleMessage(
      "仅保留在当前会话 · 最多 200 条",
    ),
    "r28Inactive": MessageLookupByLibrary.simpleMessage("非活动"),
    "r28Inconclusive": MessageLookupByLibrary.simpleMessage("无法判定"),
    "r28Initial": MessageLookupByLibrary.simpleMessage("初始观测"),
    "r28LifecycleChange": MessageLookupByLibrary.simpleMessage("应用生命周期发生变化"),
    "r28Missing": MessageLookupByLibrary.simpleMessage("缺少的证据"),
    "r28Mobile": MessageLookupByLibrary.simpleMessage("移动网络"),
    "r28NetworkChange": MessageLookupByLibrary.simpleMessage("网络接入发生变化"),
    "r28NetworkTypes": MessageLookupByLibrary.simpleMessage("网络类型"),
    "r28NoCause": MessageLookupByLibrary.simpleMessage("时间接近不能证明因果关系。"),
    "r28NoNetwork": MessageLookupByLibrary.simpleMessage("无网络"),
    "r28NoProbe": MessageLookupByLibrary.simpleMessage("不会启动额外网络检测。"),
    "r28NodeTest": MessageLookupByLibrary.simpleMessage("已记录节点检测"),
    "r28NotComparable": MessageLookupByLibrary.simpleMessage(
      "无法比较：证据缺失、已过期或属于其他网络代次。",
    ),
    "r28NotMeasured": MessageLookupByLibrary.simpleMessage("尚无观测"),
    "r28OtherNetwork": MessageLookupByLibrary.simpleMessage("其他网络"),
    "r28Overview": MessageLookupByLibrary.simpleMessage("当前环境"),
    "r28Possible": MessageLookupByLibrary.simpleMessage("可能相关"),
    "r28Record": MessageLookupByLibrary.simpleMessage("记录本次会话事件"),
    "r28RecordOff": MessageLookupByLibrary.simpleMessage("事件记录已关闭。"),
    "r28SafeReport": MessageLookupByLibrary.simpleMessage(
      "报告仅包含事件类别和安全状态码，不包含网络标识、地址、主机名或原始错误。",
    ),
    "r28ServiceChange": MessageLookupByLibrary.simpleMessage("服务状态发生变化"),
    "r28SessionChange": MessageLookupByLibrary.simpleMessage("运行会话发生变化"),
    "r28SourceAndroid": MessageLookupByLibrary.simpleMessage("Android VPN 回调"),
    "r28SourceClient": MessageLookupByLibrary.simpleMessage("Fluxora 客户端"),
    "r28SourceConnectivity": MessageLookupByLibrary.simpleMessage("系统网络状态"),
    "r28SourceCore": MessageLookupByLibrary.simpleMessage("Core 状态"),
    "r28SourceDetection": MessageLookupByLibrary.simpleMessage("现有网络检测"),
    "r28SystemReported": MessageLookupByLibrary.simpleMessage("系统报告"),
    "r28TimedOut": MessageLookupByLibrary.simpleMessage("超时"),
    "r28Timeline": MessageLookupByLibrary.simpleMessage("最近变化"),
    "r28Title": MessageLookupByLibrary.simpleMessage("网络环境"),
    "r28TunnelChange": MessageLookupByLibrary.simpleMessage("VPN 或隧道状态发生变化"),
    "r28Uncertain": MessageLookupByLibrary.simpleMessage("不确定"),
    "r28Unknown": MessageLookupByLibrary.simpleMessage("未知"),
    "r28UnknownNetwork": MessageLookupByLibrary.simpleMessage("未知网络"),
    "r28Vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "r28Wifi": MessageLookupByLibrary.simpleMessage("Wi‑Fi"),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("彩虹"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("实时速度"),
    "realityPublicKey": MessageLookupByLibrary.simpleMessage("REALITY 公钥"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("可回收"),
    "recovery": MessageLookupByLibrary.simpleMessage("恢复"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("恢复所有数据"),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage("仅恢复配置文件"),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage("恢复策略"),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage("兼容"),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage("覆盖"),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage("恢复成功"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir端口"),
    "redo": MessageLookupByLibrary.simpleMessage("重做"),
    "refresh": MessageLookupByLibrary.simpleMessage("刷新"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage("刷新应用列表"),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage("是否刷新应用列表？"),
    "regExp": MessageLookupByLibrary.simpleMessage("正则"),
    "relativeDaysAgo": m101,
    "relativeHoursAgo": m102,
    "relativeMinutesAgo": m103,
    "relativeMonthsAgo": m104,
    "relativeYearsAgo": m105,
    "remote": MessageLookupByLibrary.simpleMessage("远程"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage("备份数据到 WebDAV"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage("远程目标"),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "通过 WebDAV 恢复数据",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("移除"),
    "rename": MessageLookupByLibrary.simpleMessage("重命名"),
    "replace": MessageLookupByLibrary.simpleMessage("替换"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("全部替换"),
    "request": MessageLookupByLibrary.simpleMessage("请求"),
    "requests": MessageLookupByLibrary.simpleMessage("请求"),
    "requestsDesc": MessageLookupByLibrary.simpleMessage("查看最近请求记录"),
    "reset": MessageLookupByLibrary.simpleMessage("重置"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage("重置图标缓存"),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "是否重置本地图标缓存？这个操作是安全的，因为应用会再次从远程链接自动获取。",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("确定要重置吗?"),
    "resources": MessageLookupByLibrary.simpleMessage("资源"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage("外部资源相关信息"),
    "respectRules": MessageLookupByLibrary.simpleMessage("遵守规则"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage("DNS 连接跟随 Rules"),
    "restart": MessageLookupByLibrary.simpleMessage("重启"),
    "restartApp": MessageLookupByLibrary.simpleMessage("重启软件"),
    "restartCore": MessageLookupByLibrary.simpleMessage("重启内核"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage("是否手动重启内核？"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "确定要重启内核吗？正在使用的连接会短暂中断。",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("重启内核"),
    "restartTip": MessageLookupByLibrary.simpleMessage("重启 TUN 后生效"),
    "restore": MessageLookupByLibrary.simpleMessage("还原"),
    "retest": MessageLookupByLibrary.simpleMessage("重新体检"),
    "retry": MessageLookupByLibrary.simpleMessage("重试"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("右键点击"),
    "roleEntry": MessageLookupByLibrary.simpleMessage("入口节点"),
    "roleExit": MessageLookupByLibrary.simpleMessage("落地出口"),
    "roleRelay": MessageLookupByLibrary.simpleMessage("中转节点"),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("单圆自转"),
    "rule": MessageLookupByLibrary.simpleMessage("规则"),
    "ruleConflict": MessageLookupByLibrary.simpleMessage("规则重复、无效或已被前置规则覆盖"),
    "ruleContextChanged": MessageLookupByLibrary.simpleMessage(
      "无法确认当前生效配置，请重新打开连接或检查覆写。",
    ),
    "ruleExactHint": MessageLookupByLibrary.simpleMessage(
      "仅匹配此目标。前置规则可能优先，请应用后用新连接核验。",
    ),
    "ruleFirst": MessageLookupByLibrary.simpleMessage("本地规则首位"),
    "ruleFromConnection": MessageLookupByLibrary.simpleMessage("创建精确规则"),
    "ruleHitsUnavailable": MessageLookupByLibrary.simpleMessage("规则不唯一或计数不可用"),
    "ruleLast": MessageLookupByLibrary.simpleMessage("本地规则末尾"),
    "ruleName": MessageLookupByLibrary.simpleMessage("规则名称"),
    "ruleNoReceipt": MessageLookupByLibrary.simpleMessage("尚未确认生效配置，仅可检查当前订阅。"),
    "ruleObservedExact": MessageLookupByLibrary.simpleMessage(
      "新连接的规则和策略组与保存项一致",
    ),
    "ruleProviderWarningsTitle": MessageLookupByLibrary.simpleMessage(
      "部分规则集未加载",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("规则提供者"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage("规则集"),
    "ruleScriptOwner": MessageLookupByLibrary.simpleMessage(
      "脚本或聚合接管了规则，请先检查对应覆写。",
    ),
    "ruleStatsRead": MessageLookupByLibrary.simpleMessage("读取本次配置的规则命中数"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("规则目标"),
    "rulesCount": MessageLookupByLibrary.simpleMessage("路由规则"),
    "runTime": MessageLookupByLibrary.simpleMessage("启动时间"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("运行时配置"),
    "runtimeHopDelay": MessageLookupByLibrary.simpleMessage("节点探测"),
    "runtimeIpDelay": MessageLookupByLibrary.simpleMessage("IP 查询耗时"),
    "runtimeRoutePending": MessageLookupByLibrary.simpleMessage("尚未观测到路径"),
    "safeReport": MessageLookupByLibrary.simpleMessage("脱敏诊断摘要"),
    "save": MessageLookupByLibrary.simpleMessage("保存"),
    "saveAndApply": MessageLookupByLibrary.simpleMessage("保存并应用"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("是否保存更改？"),
    "saveNode": MessageLookupByLibrary.simpleMessage("保存节点"),
    "saveTip": MessageLookupByLibrary.simpleMessage("确定要保存吗？"),
    "scenarioAi": MessageLookupByLibrary.simpleMessage("AI 服务"),
    "scenarioEcommerce": MessageLookupByLibrary.simpleMessage("跨境电商"),
    "scenarioEmail": MessageLookupByLibrary.simpleMessage("邮件发送"),
    "scenarioGaming": MessageLookupByLibrary.simpleMessage("游戏平台"),
    "scenarioSocial": MessageLookupByLibrary.simpleMessage("社交平台注册"),
    "scenarioStreaming": MessageLookupByLibrary.simpleMessage("流媒体 / 短视频"),
    "script": MessageLookupByLibrary.simpleMessage("脚本"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage("配置全局覆写脚本"),
    "scriptSyncRejected": MessageLookupByLibrary.simpleMessage(
      "未收到有效脚本，已保留原脚本。",
    ),
    "scriptUrlNotAScript": MessageLookupByLibrary.simpleMessage(
      "该链接返回的是网页，不是脚本文件。GitHub 请使用 Raw 链接。",
    ),
    "search": MessageLookupByLibrary.simpleMessage("搜索"),
    "seconds": MessageLookupByLibrary.simpleMessage("秒"),
    "secretCopied": MessageLookupByLibrary.simpleMessage("密码已复制到剪贴板"),
    "securityLabel": MessageLookupByLibrary.simpleMessage("安全/TLS"),
    "securityNonePlain": MessageLookupByLibrary.simpleMessage("无 (明文)"),
    "selectAll": MessageLookupByLibrary.simpleMessage("全选"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage("选择备份版本"),
    "selected": MessageLookupByLibrary.simpleMessage("已选择"),
    "selectedCountTitle": m106,
    "serverAddress": MessageLookupByLibrary.simpleMessage("服务器地址"),
    "serverAddressHint": MessageLookupByLibrary.simpleMessage("IP 或域名"),
    "serverAddressLabel": MessageLookupByLibrary.simpleMessage("服务器地址"),
    "serverAddressRequired": MessageLookupByLibrary.simpleMessage("请填写服务器地址"),
    "serviceReady": MessageLookupByLibrary.simpleMessage("服务已就绪"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("服务正在运行中"),
    "setSubscriptionWebsite": MessageLookupByLibrary.simpleMessage("设置快捷链接"),
    "settings": MessageLookupByLibrary.simpleMessage("设置"),
    "show": MessageLookupByLibrary.simpleMessage("显示"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage("显示隐藏项"),
    "showMenu": MessageLookupByLibrary.simpleMessage("打开菜单"),
    "showPanel": MessageLookupByLibrary.simpleMessage("显示窗口"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage("联动开关"),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage("首页显示独立的开关按钮"),
    "shrink": MessageLookupByLibrary.simpleMessage("紧凑"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("静默启动"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage("不打开软件直接在后台启动"),
    "size": MessageLookupByLibrary.simpleMessage("尺寸"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage("跳过证书校验"),
    "skipCertVerifyDesc": MessageLookupByLibrary.simpleMessage(
      "解决自签证书或 TLS 握手报错",
    ),
    "skipDomain": MessageLookupByLibrary.simpleMessage("跳过域名"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage("跳过目标 IP"),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage("跳过本机验证"),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage("允许本机免密访问代理"),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("跳过来源 IP"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("智能启停"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage("连接指定网络后停止代理服务"),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "智能启停服务运行中",
    ),
    "smartCheckFailed": m107,
    "smartCheckNow": MessageLookupByLibrary.simpleMessage("立即体检"),
    "smartChecking": MessageLookupByLibrary.simpleMessage("体检中…"),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("智能延迟"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "仅在网络成功连接以后启动",
    ),
    "smartNeedCurrent": MessageLookupByLibrary.simpleMessage(
      "请先将该节点设为当前链路节点后再体检",
    ),
    "smartNoData": MessageLookupByLibrary.simpleMessage("暂无数据"),
    "smartNoScore": MessageLookupByLibrary.simpleMessage("暂无评分"),
    "smartRecheck": MessageLookupByLibrary.simpleMessage("重新体检"),
    "smartSetAsCurrent": MessageLookupByLibrary.simpleMessage("设为当前链路后体检"),
    "smartSuspect": MessageLookupByLibrary.simpleMessage("疑似不可用"),
    "snellVersion": MessageLookupByLibrary.simpleMessage("Snell 版本"),
    "sniHint": MessageLookupByLibrary.simpleMessage("留空默认与服务器地址一致"),
    "sniLabel": MessageLookupByLibrary.simpleMessage("SNI (ServerName / 伪装域名)"),
    "sniffer": MessageLookupByLibrary.simpleMessage("流量嗅探"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage("每行一个地址"),
    "snifferDesc": MessageLookupByLibrary.simpleMessage("修改域名嗅探配置"),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage("每行一个域名"),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("端口"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "例如: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("状态"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage("开启嗅探服务设置"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks端口"),
    "sort": MessageLookupByLibrary.simpleMessage("排序"),
    "source": MessageLookupByLibrary.simpleMessage("来源"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("源 IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("特殊代理"),
    "specialRules": MessageLookupByLibrary.simpleMessage("特殊规则"),
    "specificDialerProxy": MessageLookupByLibrary.simpleMessage("独立指定跳板"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("流光旋绕"),
    "stCopied": MessageLookupByLibrary.simpleMessage("已复制"),
    "stCopy": MessageLookupByLibrary.simpleMessage("复制结果"),
    "stJitter": MessageLookupByLibrary.simpleMessage("抖动"),
    "stLatency": MessageLookupByLibrary.simpleMessage("延迟"),
    "stPhaseDone": MessageLookupByLibrary.simpleMessage("测试完成"),
    "stPhaseDownload": MessageLookupByLibrary.simpleMessage("测试下行..."),
    "stPhaseFailed": MessageLookupByLibrary.simpleMessage("测试失败"),
    "stPhaseLatency": MessageLookupByLibrary.simpleMessage("测量延迟..."),
    "stPhaseUpload": MessageLookupByLibrary.simpleMessage("测试上行..."),
    "stackMode": MessageLookupByLibrary.simpleMessage("栈模式"),
    "standard": MessageLookupByLibrary.simpleMessage("标准"),
    "start": MessageLookupByLibrary.simpleMessage("启动"),
    "startTest": MessageLookupByLibrary.simpleMessage("延迟测试"),
    "startVpn": MessageLookupByLibrary.simpleMessage("正在启动"),
    "status": MessageLookupByLibrary.simpleMessage("状态"),
    "statusDesc": MessageLookupByLibrary.simpleMessage("关闭后将使用系统 DNS"),
    "stillUsingProfile": m108,
    "stop": MessageLookupByLibrary.simpleMessage("停止"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("正在停止"),
    "storeFix": MessageLookupByLibrary.simpleMessage("商店修复"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "修复 Google Play 商店下载异常",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage("严格路由"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage("使用 TUN 严格路由模式"),
    "style": MessageLookupByLibrary.simpleMessage("风格"),
    "subRule": MessageLookupByLibrary.simpleMessage("子规则"),
    "submit": MessageLookupByLibrary.simpleMessage("提交"),
    "subscriptionWebsite": MessageLookupByLibrary.simpleMessage("订阅网站"),
    "subscriptionWebsiteFromSubscription": MessageLookupByLibrary.simpleMessage(
      "来自订阅",
    ),
    "subscriptionWebsiteHelp": MessageLookupByLibrary.simpleMessage(
      "将在系统浏览器打开，Fluxora 不会读取网页内容。",
    ),
    "subscriptionWebsiteInvalid": MessageLookupByLibrary.simpleMessage(
      "请输入有效的 http/https 链接",
    ),
    "subscriptionWebsiteLabel": MessageLookupByLibrary.simpleMessage(
      "显示名称（可选）",
    ),
    "subscriptionWebsiteLabelHint": MessageLookupByLibrary.simpleMessage(
      "官网 / 续费",
    ),
    "subscriptionWebsiteManual": MessageLookupByLibrary.simpleMessage("手动设置"),
    "subscriptionWebsiteOpenFailed": MessageLookupByLibrary.simpleMessage(
      "无法打开浏览器",
    ),
    "subscriptionWebsiteSuggested": MessageLookupByLibrary.simpleMessage(
      "使用订阅域名",
    ),
    "subscriptionWebsiteTrustDesc": MessageLookupByLibrary.simpleMessage(
      "此链接由订阅提供，请确认域名后再打开。",
    ),
    "subscriptionWebsiteTrustRemember": MessageLookupByLibrary.simpleMessage(
      "不再询问此网站",
    ),
    "subscriptionWebsiteTrustTitle": MessageLookupByLibrary.simpleMessage(
      "打开订阅网站？",
    ),
    "subscriptionWebsiteUrl": MessageLookupByLibrary.simpleMessage("快捷链接"),
    "success": MessageLookupByLibrary.simpleMessage("成功"),
    "switchCard": MessageLookupByLibrary.simpleMessage("切换卡片"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("开关"),
    "switchProfileFailed": MessageLookupByLibrary.simpleMessage("切换订阅失败"),
    "switchProxy": MessageLookupByLibrary.simpleMessage("切换"),
    "switchToDomesticIp": MessageLookupByLibrary.simpleMessage("获取国内 IP"),
    "sync": MessageLookupByLibrary.simpleMessage("同步"),
    "syncAll": MessageLookupByLibrary.simpleMessage("全部同步"),
    "syncAllSucceeded": m109,
    "syncCompletedWithSkips": MessageLookupByLibrary.simpleMessage(
      "同步已完成，部分订阅被跳过",
    ),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage("同步动画到其他页面"),
    "syncFailed": MessageLookupByLibrary.simpleMessage("同步失败"),
    "syncIssueAuth": MessageLookupByLibrary.simpleMessage("服务器拒绝认证或权限不足"),
    "syncIssueFormat": MessageLookupByLibrary.simpleMessage("订阅响应或配置无效"),
    "syncIssueIo": MessageLookupByLibrary.simpleMessage("无法读取或写入文件"),
    "syncIssueNetwork": MessageLookupByLibrary.simpleMessage("连接失败"),
    "syncIssueRateLimited": MessageLookupByLibrary.simpleMessage("服务器请求频率限制"),
    "syncIssueServer": MessageLookupByLibrary.simpleMessage("服务器错误"),
    "syncIssueTimeout": MessageLookupByLibrary.simpleMessage("请求超时"),
    "syncIssueTls": MessageLookupByLibrary.simpleMessage("TLS 或证书错误"),
    "syncIssueUnknown": MessageLookupByLibrary.simpleMessage("无法同步此订阅"),
    "syncItemLabel": m110,
    "syncNotApplied": MessageLookupByLibrary.simpleMessage(
      "更新订阅文件不代表当前运行配置已生效。",
    ),
    "syncNothingToUpdate": MessageLookupByLibrary.simpleMessage("没有需要更新的订阅"),
    "syncProgress": m111,
    "syncProgressTitle": MessageLookupByLibrary.simpleMessage("正在同步订阅"),
    "syncResultTitle": MessageLookupByLibrary.simpleMessage("订阅同步"),
    "syncRetryFailed": MessageLookupByLibrary.simpleMessage("仅重试失败项"),
    "syncSensitiveLabel": MessageLookupByLibrary.simpleMessage("私密订阅"),
    "syncShared": MessageLookupByLibrary.simpleMessage("复用同步任务"),
    "syncSkippedBusy": MessageLookupByLibrary.simpleMessage("其他更新正在进行，暂无可用结果"),
    "syncSkippedLocal": MessageLookupByLibrary.simpleMessage("本地配置，无需远程更新"),
    "syncSourceChanged": MessageLookupByLibrary.simpleMessage(
      "订阅来源已变化，请重新发起同步",
    ),
    "syncSourceRemoved": MessageLookupByLibrary.simpleMessage("订阅已删除"),
    "syncSummary": m112,
    "syncUpdated": MessageLookupByLibrary.simpleMessage("订阅文件已更新"),
    "system": MessageLookupByLibrary.simpleMessage("系统"),
    "systemApp": MessageLookupByLibrary.simpleMessage("系统应用"),
    "systemDns": MessageLookupByLibrary.simpleMessage("系统 DNS"),
    "systemFont": MessageLookupByLibrary.simpleMessage("系统字体"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("系统代理"),
    "systemProxyActualOff": MessageLookupByLibrary.simpleMessage("系统实际代理已关闭"),
    "systemProxyActualOn": MessageLookupByLibrary.simpleMessage("系统实际代理已开启"),
    "systemProxyActualStatus": MessageLookupByLibrary.simpleMessage("系统实际状态"),
    "systemProxyChecking": MessageLookupByLibrary.simpleMessage("正在检测系统实际状态…"),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage("设置系统代理"),
    "systemProxyMismatchOff": MessageLookupByLibrary.simpleMessage(
      "系统代理仍处于开启状态",
    ),
    "systemProxyMismatchOn": MessageLookupByLibrary.simpleMessage(
      "设置已请求开启，但系统实际代理未开启",
    ),
    "systemProxyUnknown": MessageLookupByLibrary.simpleMessage("无法确认系统代理状态"),
    "systemProxyUnsupported": MessageLookupByLibrary.simpleMessage(
      "当前平台不支持系统代理状态检测",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("标签页"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP并发"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage("开启后允许 TCP 并发连接"),
    "telegramChannel": MessageLookupByLibrary.simpleMessage("Telegram 频道"),
    "telegramGroup": MessageLookupByLibrary.simpleMessage("Telegram 群组"),
    "testAll": MessageLookupByLibrary.simpleMessage("全部测速"),
    "testCurrentProxy": MessageLookupByLibrary.simpleMessage("测试可用性"),
    "testUrl": MessageLookupByLibrary.simpleMessage("测试链接"),
    "testing": MessageLookupByLibrary.simpleMessage("检测中"),
    "testingHealth": MessageLookupByLibrary.simpleMessage("正在检测..."),
    "textScale": MessageLookupByLibrary.simpleMessage("文本缩放"),
    "theme": MessageLookupByLibrary.simpleMessage("主题"),
    "themeColor": MessageLookupByLibrary.simpleMessage("主题色彩"),
    "themeDesc": MessageLookupByLibrary.simpleMessage("设置主题色彩及图标"),
    "themeMode": MessageLookupByLibrary.simpleMessage("主题模式"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("灵珠跃动"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("三列"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("三星舒合"),
    "tight": MessageLookupByLibrary.simpleMessage("紧凑"),
    "time": MessageLookupByLibrary.simpleMessage("时间"),
    "timeoutLabel": MessageLookupByLibrary.simpleMessage("超时"),
    "tip": MessageLookupByLibrary.simpleMessage("提示"),
    "titleColor": MessageLookupByLibrary.simpleMessage("标题颜色"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage("太长了，最多支持 20 个字符"),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage("TLS 端口嗅探"),
    "toggle": MessageLookupByLibrary.simpleMessage("切换"),
    "tolerateRuleProviderErrors": MessageLookupByLibrary.simpleMessage(
      "忽略规则集加载失败",
    ),
    "tolerateRuleProviderErrorsDesc": MessageLookupByLibrary.simpleMessage(
      "部分规则集下载失败时仍然应用配置。关闭后，任何规则集失败都会导致整份配置被拒绝",
    ),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("调性点缀"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("最多允许 5 个规则"),
    "tools": MessageLookupByLibrary.simpleMessage("更多"),
    "topologyClient": MessageLookupByLibrary.simpleMessage("本机客户端"),
    "topologyHop": MessageLookupByLibrary.simpleMessage("前置跳板"),
    "topologyLanding": MessageLookupByLibrary.simpleMessage("住宅落地"),
    "topologyRelay": MessageLookupByLibrary.simpleMessage("中转节点"),
    "topologyTarget": MessageLookupByLibrary.simpleMessage("目标服务"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("传输总量"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy端口"),
    "trafficIdentityHint": MessageLookupByLibrary.simpleMessage(
      "仅统计已记录的应用流量。缺失进程信息的历史流量无法补归属。设置影响新连接。",
    ),
    "trafficKnownBytes": MessageLookupByLibrary.simpleMessage("已识别"),
    "trafficScopeLedger": MessageLookupByLibrary.simpleMessage(
      "范围为已记录的应用连接，含直连。“仅统计代理”使用另一组计数。",
    ),
    "trafficSinceStart": MessageLookupByLibrary.simpleMessage("本次运行累计"),
    "trafficUnknownBytes": MessageLookupByLibrary.simpleMessage("未识别"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("流量统计"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage("托盘点击行为"),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("托盘增强"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "在系统托盘区菜单中控制代理组",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage("托盘反转"),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "针对当前托盘图标颜色取反设置",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage("请尝试手动刷新"),
    "tun": MessageLookupByLibrary.simpleMessage("虚拟网卡"),
    "tunActualOff": MessageLookupByLibrary.simpleMessage("系统实际 TUN 未启用"),
    "tunActualOn": MessageLookupByLibrary.simpleMessage("系统实际 TUN 已启用"),
    "tunActualStatus": MessageLookupByLibrary.simpleMessage("TUN 实际状态"),
    "tunChecking": MessageLookupByLibrary.simpleMessage("正在检测 TUN 实际状态…"),
    "tunDesc": MessageLookupByLibrary.simpleMessage("使用 TUN 接管设备流量"),
    "tunDnsMode": MessageLookupByLibrary.simpleMessage("系统 DNS 模式"),
    "tunDnsModeDefault": MessageLookupByLibrary.simpleMessage("跟随内核默认"),
    "tunDnsModeDesc": MessageLookupByLibrary.simpleMessage(
      "TUN 模式下内核如何配置系统 DNS。",
    ),
    "tunDnsModeDisabled": MessageLookupByLibrary.simpleMessage("不修改系统 DNS"),
    "tunDnsModeHijack": MessageLookupByLibrary.simpleMessage("额外拦截发往其他网卡的 DNS"),
    "tunDnsModeNative": MessageLookupByLibrary.simpleMessage(
      "把 TUN 地址设为系统 DNS",
    ),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "启用 TUN 虚拟网卡功能需要管理员或 Root 权限",
    ),
    "tunMismatchOff": MessageLookupByLibrary.simpleMessage("TUN 仍处于启用状态"),
    "tunMismatchOn": MessageLookupByLibrary.simpleMessage(
      "设置已请求开启，但系统实际 TUN 未启用",
    ),
    "tunUnknown": MessageLookupByLibrary.simpleMessage("无法确认 TUN 实际状态"),
    "tunUnsupported": MessageLookupByLibrary.simpleMessage(
      "当前平台不提供 TUN 实际状态检测",
    ),
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage("TUN 虚拟网卡地址"),
    "tunnel": MessageLookupByLibrary.simpleMessage("隧道"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage("监听地址"),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "例如: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage("使用流量转发隧道"),
    "tunnelList": MessageLookupByLibrary.simpleMessage("转发列表"),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("网络协议"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage("例如: tcp, udp"),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("代理名称"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage("例如: proxy (可选)"),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("目标地址"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "例如: 114.114.114.114:53",
    ),
    "tvConfigName": MessageLookupByLibrary.simpleMessage("配置名称（可选）"),
    "tvInvalidRequest": MessageLookupByLibrary.simpleMessage("无法处理此请求。"),
    "tvLocalFile": MessageLookupByLibrary.simpleMessage("本地配置文件"),
    "tvNameHint": MessageLookupByLibrary.simpleMessage("未填写则自动识别"),
    "tvNeedUrl": MessageLookupByLibrary.simpleMessage("请先输入订阅链接"),
    "tvPairConfirm": MessageLookupByLibrary.simpleMessage(
      "仅在确认由自己的手机发送后导入此配置。",
    ),
    "tvPairInstructions": MessageLookupByLibrary.simpleMessage(
      "用手机打开 Fluxora → 添加配置 → 扫一扫。二维码仅可使用一次，2 分钟内有效。",
    ),
    "tvPairLimits": MessageLookupByLibrary.simpleMessage(
      "可发送 HTTPS 链接或不超过 1 MiB 的 YAML 配置。请只扫描自己电视上的二维码。",
    ),
    "tvPairNotConfirmed": MessageLookupByLibrary.simpleMessage(
      "未收到电视导入确认，请先检查电视端再重试。",
    ),
    "tvPairSending": MessageLookupByLibrary.simpleMessage("请在电视上确认导入。"),
    "tvPickFile": MessageLookupByLibrary.simpleMessage(
      "点击选择 .yaml / .yml 配置文件",
    ),
    "tvPushConfig": MessageLookupByLibrary.simpleMessage("🚀 推送配置文件"),
    "tvPushConnectFailed": MessageLookupByLibrary.simpleMessage(
      "❌ 推送失败，无法连接到电视：",
    ),
    "tvPushDoneAuto": MessageLookupByLibrary.simpleMessage(
      "✅ 已成功推送至电视！电视端正在自动导入配置...",
    ),
    "tvPushDoneFile": MessageLookupByLibrary.simpleMessage("✅ 配置文件已成功推送至电视！"),
    "tvPushFailed": MessageLookupByLibrary.simpleMessage("❌ 推送失败："),
    "tvPushSubtitle": MessageLookupByLibrary.simpleMessage("推送配置至 Android TV"),
    "tvPushTitle": MessageLookupByLibrary.simpleMessage("Fluxora 配置推送"),
    "tvPushToTv": MessageLookupByLibrary.simpleMessage("🚀 推送至电视"),
    "tvPushing": MessageLookupByLibrary.simpleMessage("正在推送..."),
    "tvReadFailed": MessageLookupByLibrary.simpleMessage("❌ 读取文件失败"),
    "tvReadingPushing": MessageLookupByLibrary.simpleMessage("正在读取与推送..."),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage("手机浏览器也可直接访问："),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "未检测到可用的局域网，请检查 Wi-Fi",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "确保手机与 TV 连接在同一 Wi-Fi 局域网",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage("使用支持的相机或浏览器以扫描二维码"),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage("在网页中粘贴订阅链接或上传配置并推送"),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage("配置推送成功，正在导入..."),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage("等待手机推送配置中..."),
    "tvSubscriptionUrl": MessageLookupByLibrary.simpleMessage("订阅链接"),
    "tvSubscriptionUrlLabel": MessageLookupByLibrary.simpleMessage(
      "订阅链接 (URL)",
    ),
    "tvUrlHint": MessageLookupByLibrary.simpleMessage(
      "在此粘贴 Clash Meta 订阅链接 (https://...)",
    ),
    "twoColumns": MessageLookupByLibrary.simpleMessage("两列"),
    "udpForwarding": MessageLookupByLibrary.simpleMessage("UDP 转发"),
    "udpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "若住宅IP不支持 UDP 导致异常，可关闭此项",
    ),
    "uiAConfigCouldNotBeParsedAReliable": MessageLookupByLibrary.simpleMessage(
      "配置无法解析，不能计算可靠差异。",
    ),
    "uiAISearch": MessageLookupByLibrary.simpleMessage("AI 搜索"),
    "uiASetWithThisNameAlreadyExists": MessageLookupByLibrary.simpleMessage(
      "已有同名图标集，请先移除旧图标集",
    ),
    "uiAddHomeScreenShortcut": MessageLookupByLibrary.simpleMessage("添加桌面快捷方式"),
    "uiAdvancedCapabilities": MessageLookupByLibrary.simpleMessage("高级能力"),
    "uiAggregateSourceUnreadable": MessageLookupByLibrary.simpleMessage(
      "无法读取此来源订阅",
    ),
    "uiAliasTarget": MessageLookupByLibrary.simpleMessage("别名目标"),
    "uiAllSources": MessageLookupByLibrary.simpleMessage("全部来源"),
    "uiAllTypes": MessageLookupByLibrary.simpleMessage("全部类型"),
    "uiAndroidPrivateDNS": MessageLookupByLibrary.simpleMessage(
      "Android 私人 DNS",
    ),
    "uiAndroidServiceInitFailed": MessageLookupByLibrary.simpleMessage(
      "Android VPN 服务未能完成初始化。",
    ),
    "uiAndroidServiceUnavailable": MessageLookupByLibrary.simpleMessage(
      "Android VPN 服务不可用。请重新连接后重试。",
    ),
    "uiAndroidVpnScopeUnknown": MessageLookupByLibrary.simpleMessage(
      "此流量记录未提供 Android 包身份，因此无法确认该应用是否进入 VPN 接管范围。",
    ),
    "uiAnswers": m113,
    "uiAnyProtocol": MessageLookupByLibrary.simpleMessage("不限协议"),
    "uiAppAttributionThisPeriod": MessageLookupByLibrary.simpleMessage(
      "本期应用识别率",
    ),
    "uiAppIcons": MessageLookupByLibrary.simpleMessage("应用图标"),
    "uiAppIdentitySuppliedByCoreCurrentInstallationIs":
        MessageLookupByLibrary.simpleMessage("来自 Core 的应用身份；当前安装状态未核实。"),
    "uiAppInformation": MessageLookupByLibrary.simpleMessage("应用信息"),
    "uiAppQueriesUseThisProviderWithoutFallbackOnly": m114,
    "uiAppRanking": MessageLookupByLibrary.simpleMessage("应用流量排行"),
    "uiAppUsage": MessageLookupByLibrary.simpleMessage("应用流量"),
    "uiAppearanceControls": MessageLookupByLibrary.simpleMessage("外观与操作"),
    "uiAppearancePreview": MessageLookupByLibrary.simpleMessage("外观预览"),
    "uiApplicationData": MessageLookupByLibrary.simpleMessage("应用与数据"),
    "uiApplicationIdentityUnavailable": MessageLookupByLibrary.simpleMessage(
      "无法确认应用身份",
    ),
    "uiApplicationNetworkActivity": MessageLookupByLibrary.simpleMessage(
      "应用网络活动",
    ),
    "uiApplicationNumber": m115,
    "uiApplicationSource": MessageLookupByLibrary.simpleMessage("应用 / 来源"),
    "uiApplyChangesTheLauncherIconYourLauncherMay":
        MessageLookupByLibrary.simpleMessage("应用后更换桌面图标，启动器可能稍后刷新。"),
    "uiApplyIcon": MessageLookupByLibrary.simpleMessage("应用图标"),
    "uiApplyingConfiguration": MessageLookupByLibrary.simpleMessage("正在应用配置"),
    "uiAutoHideNavigationBar": MessageLookupByLibrary.simpleMessage("自动隐藏导航栏"),
    "uiAutomaticLockCurrentNode": MessageLookupByLibrary.simpleMessage(
      "自动选择 · 锁定当前节点",
    ),
    "uiAutomaticallySelected": MessageLookupByLibrary.simpleMessage("自动选中"),
    "uiAvailable": MessageLookupByLibrary.simpleMessage("可用"),
    "uiAvailableRecords": MessageLookupByLibrary.simpleMessage("可计算记录"),
    "uiBackToRanking": MessageLookupByLibrary.simpleMessage("返回排行榜"),
    "uiBackgroundBlur": MessageLookupByLibrary.simpleMessage("背景模糊"),
    "uiBackgroundLensingAndEdgeDepth": MessageLookupByLibrary.simpleMessage(
      "调节背景折射与边缘厚度",
    ),
    "uiBackgroundShade": MessageLookupByLibrary.simpleMessage("背景遮罩"),
    "uiBackupContents": MessageLookupByLibrary.simpleMessage("备份内容"),
    "uiBackupsContainSubscriptionCredentialsPasswordsAndScriptsKeep":
        MessageLookupByLibrary.simpleMessage(
          "备份包含订阅认证、密码和脚本正文。请妥善保管；密码遗失后无法解密。",
        ),
    "uiBlurTintAndHighlights": MessageLookupByLibrary.simpleMessage(
      "调节模糊、填充与高光",
    ),
    "uiBrandIdentity": MessageLookupByLibrary.simpleMessage("品牌标识"),
    "uiBudgetMayNotReachThisCycle": MessageLookupByLibrary.simpleMessage(
      "按当前速度估算，本周期可能不会达到预算。",
    ),
    "uiBudgetRemaining": MessageLookupByLibrary.simpleMessage("预算剩余"),
    "uiBuiltInIconSets": MessageLookupByLibrary.simpleMessage("内置图标集"),
    "uiBuiltInServices": MessageLookupByLibrary.simpleMessage("内置服务"),
    "uiCache": MessageLookupByLibrary.simpleMessage("缓存"),
    "uiCache2": m116,
    "uiCacheLifetimeUnavailable": MessageLookupByLibrary.simpleMessage(
      "缓存时间未提供",
    ),
    "uiCached": MessageLookupByLibrary.simpleMessage("缓存"),
    "uiCameraError": MessageLookupByLibrary.simpleMessage("相机错误"),
    "uiCameraUnavailable": MessageLookupByLibrary.simpleMessage("相机无法初始化。"),
    "uiCancelled": MessageLookupByLibrary.simpleMessage("已取消"),
    "uiCandidate": MessageLookupByLibrary.simpleMessage("候选"),
    "uiCannotReadSavedConfiguration": MessageLookupByLibrary.simpleMessage(
      "无法读取已保存配置",
    ),
    "uiCardOpacity": MessageLookupByLibrary.simpleMessage("卡片不透明度"),
    "uiCardPreview": MessageLookupByLibrary.simpleMessage("卡片预览"),
    "uiCategory": MessageLookupByLibrary.simpleMessage("分类"),
    "uiChainDefault204": MessageLookupByLibrary.simpleMessage("默认 204 地址"),
    "uiChainExitSource": m117,
    "uiChainFailedHop": MessageLookupByLibrary.simpleMessage("失败跳"),
    "uiChainIpUnavailable": MessageLookupByLibrary.simpleMessage("未取得"),
    "uiChainLandingHelp": MessageLookupByLibrary.simpleMessage(
      "• 落地节点：经由跳板中继后发起网络连接的出口节点，向目标端呈现该出口节点的网络特征。",
    ),
    "uiChainLandingList": MessageLookupByLibrary.simpleMessage("落地节点列表"),
    "uiChainLatencySummary": m118,
    "uiChainParsedNodes": m119,
    "uiChainProbeTarget": MessageLookupByLibrary.simpleMessage("检测目标"),
    "uiChainSegmentFailed": m120,
    "uiChainStartHealthCheck": m121,
    "uiChainThreeHopMode": MessageLookupByLibrary.simpleMessage("三跳模式"),
    "uiChainTwoHopMode": MessageLookupByLibrary.simpleMessage("两跳模式"),
    "uiChangeGroupIcon": MessageLookupByLibrary.simpleMessage("更换分组图标"),
    "uiChangeImage": MessageLookupByLibrary.simpleMessage("更换图片"),
    "uiChanges": m122,
    "uiChanges2": MessageLookupByLibrary.simpleMessage("差异"),
    "uiCheckThatTheFileExistsIsReadableAnd":
        MessageLookupByLibrary.simpleMessage("请检查文件是否存在、可读且不超过 16 MiB。"),
    "uiCheckedWhenThisTrafficPageRefreshesInThe":
        MessageLookupByLibrary.simpleMessage(
          "在流量页面前台刷新时检查，可在应用内查看提醒。后台、息屏或系统通知不可用时不保证及时提醒；记录不完整时不发送超额告警。",
        ),
    "uiCheckingConnection": MessageLookupByLibrary.simpleMessage("正在检查连接…"),
    "uiChooseImage": MessageLookupByLibrary.simpleMessage("选择图片"),
    "uiClarity": MessageLookupByLibrary.simpleMessage("通透度"),
    "uiClassic": MessageLookupByLibrary.simpleMessage("经典"),
    "uiClearAppRecords": MessageLookupByLibrary.simpleMessage("清除应用记录"),
    "uiClearCustomIcons": MessageLookupByLibrary.simpleMessage("清空自定义图标"),
    "uiClearSearch": MessageLookupByLibrary.simpleMessage("清除搜索"),
    "uiClearThisApp": MessageLookupByLibrary.simpleMessage("清除此应用记录"),
    "uiClearTrafficHistory": MessageLookupByLibrary.simpleMessage("清空统计历史"),
    "uiClearsDayWeekMonthAndAllTimeHistory":
        MessageLookupByLibrary.simpleMessage(
          "今日、周、月及累计历史将被清空。本次计数、应用记录和代理连接保持不变。",
        ),
    "uiClearsReminderSettingsAndDeliveryMarkersAndTurns":
        MessageLookupByLibrary.simpleMessage("仅清除提醒设置与提醒记录，恢复为关闭。流量历史保持不变。"),
    "uiCloseConnection": MessageLookupByLibrary.simpleMessage("关闭此连接"),
    "uiCloseTestContinues": MessageLookupByLibrary.simpleMessage("关闭面板，测速继续"),
    "uiClosed": MessageLookupByLibrary.simpleMessage("已结束"),
    "uiCollapseNavigation": MessageLookupByLibrary.simpleMessage("收起导航"),
    "uiColourStudio": MessageLookupByLibrary.simpleMessage("配色工作台"),
    "uiComparisonUnavailable": MessageLookupByLibrary.simpleMessage("暂无法比较"),
    "uiCompatibleLensOnThisDevice": MessageLookupByLibrary.simpleMessage(
      "此设备使用兼容透镜",
    ),
    "uiCompleteRecordsObservedTrafficOnly":
        MessageLookupByLibrary.simpleMessage("完整记录：仅包含已观察到的流量"),
    "uiCompleteWithinTheIncludedScope": MessageLookupByLibrary.simpleMessage(
      "所含范围内可完整恢复",
    ),
    "uiConfigBuiltinNameAdvice": MessageLookupByLibrary.simpleMessage(
      "使用不同名称，避免引用产生歧义。",
    ),
    "uiConfigBuiltinNameMessage": MessageLookupByLibrary.simpleMessage(
      "名称与内置策略重叠。",
    ),
    "uiConfigDnsEnableTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "使用不带引号的 true 或 false。",
    ),
    "uiConfigDnsEnableTypeMessage": MessageLookupByLibrary.simpleMessage(
      "DNS 开关必须是布尔值。",
    ),
    "uiConfigDnsListEntryAdvice": MessageLookupByLibrary.simpleMessage(
      "检查解析器地址或过滤条目。",
    ),
    "uiConfigDnsListEntryMessage": MessageLookupByLibrary.simpleMessage(
      "DNS 列表成员必须是非空文本。",
    ),
    "uiConfigDnsNameserverEmptyAdvice": MessageLookupByLibrary.simpleMessage(
      "应用前检查 DNS 覆写和 Core 默认行为。",
    ),
    "uiConfigDnsNameserverEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "DNS 已启用但没有明确的解析器。",
    ),
    "uiConfigDuplicateNameAdvice": MessageLookupByLibrary.simpleMessage(
      "使用唯一名称，并同步更新引用。",
    ),
    "uiConfigDuplicateNameAt": m123,
    "uiConfigDuplicateNameMessage": MessageLookupByLibrary.simpleMessage(
      "节点或组的名称重复。",
    ),
    "uiConfigDynamicMembersAdvice": MessageLookupByLibrary.simpleMessage(
      "在明确应用后检查实际成员。",
    ),
    "uiConfigDynamicMembersMessage": MessageLookupByLibrary.simpleMessage(
      "最终成员依赖运行时展开与过滤。",
    ),
    "uiConfigEffectiveConfigPartialAdvice":
        MessageLookupByLibrary.simpleMessage("单独核对这些设置；这不是最终 Core 配置。"),
    "uiConfigEffectiveConfigPartialMessage":
        MessageLookupByLibrary.simpleMessage("候选不包含运行时、聚合或平台补丁。"),
    "uiConfigEmptyConfigAdvice": MessageLookupByLibrary.simpleMessage(
      "应用前确认这是预期状态。",
    ),
    "uiConfigEmptyConfigMessage": MessageLookupByLibrary.simpleMessage(
      "配置内容为空。",
    ),
    "uiConfigEmptyGroupAdvice": MessageLookupByLibrary.simpleMessage(
      "添加节点、组或 Provider。",
    ),
    "uiConfigEmptyGroupMessage": MessageLookupByLibrary.simpleMessage(
      "代理组没有成员来源。",
    ),
    "uiConfigEncryptedInputAdvice": MessageLookupByLibrary.simpleMessage(
      "备份时保留解密密钥；结构检查需要解密后的候选。",
    ),
    "uiConfigEncryptedInputMessage": MessageLookupByLibrary.simpleMessage(
      "配置已加密，本次未解密检查。",
    ),
    "uiConfigEntryMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "填写名称、类型和相应设置。",
    ),
    "uiConfigEntryMappingMessage": MessageLookupByLibrary.simpleMessage(
      "条目必须是映射。",
    ),
    "uiConfigGroupTypeUnknownAdvice": MessageLookupByLibrary.simpleMessage(
      "确认当前 Core 支持此类型。",
    ),
    "uiConfigGroupTypeUnknownMessage": MessageLookupByLibrary.simpleMessage(
      "本地检查尚不支持该代理组类型。",
    ),
    "uiConfigInputLimitAdvice": MessageLookupByLibrary.simpleMessage(
      "拆分或缩小配置后再检查。",
    ),
    "uiConfigInputLimitMessage": MessageLookupByLibrary.simpleMessage(
      "配置超过 16 MiB 检查上限。",
    ),
    "uiConfigIssuePosition": m124,
    "uiConfigLanWithoutAuthAdvice": MessageLookupByLibrary.simpleMessage(
      "检查监听地址与认证设置。",
    ),
    "uiConfigLanWithoutAuthMessage": MessageLookupByLibrary.simpleMessage(
      "允许局域网连接，但未配置代理认证。",
    ),
    "uiConfigListTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "改为 YAML 列表，或移除可选字段。",
    ),
    "uiConfigListTypeMessage": MessageLookupByLibrary.simpleMessage(
      "该字段必须是列表。",
    ),
    "uiConfigMappingTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "使用带名称和设置的条目。",
    ),
    "uiConfigMappingTypeMessage": MessageLookupByLibrary.simpleMessage(
      "该字段必须是映射。",
    ),
    "uiConfigMissingProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "补充 Provider 定义或移除此引用。",
    ),
    "uiConfigMissingProviderMessage": MessageLookupByLibrary.simpleMessage(
      "引用的代理 Provider 未定义。",
    ),
    "uiConfigMissingReferenceAdvice": MessageLookupByLibrary.simpleMessage(
      "检查名称拼写或补充目标。",
    ),
    "uiConfigMissingReferenceMessage": MessageLookupByLibrary.simpleMessage(
      "找不到引用的节点或组。",
    ),
    "uiConfigMissingRuleProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "补充 Provider 定义或修正引用。",
    ),
    "uiConfigMissingRuleProviderMessage": MessageLookupByLibrary.simpleMessage(
      "引用的规则 Provider 未定义。",
    ),
    "uiConfigMissingSubRuleAdvice": MessageLookupByLibrary.simpleMessage(
      "补充子规则或修正引用。",
    ),
    "uiConfigMissingSubRuleMessage": MessageLookupByLibrary.simpleMessage(
      "引用的子规则未定义。",
    ),
    "uiConfigPortRangeAdvice": MessageLookupByLibrary.simpleMessage("填写有效端口。"),
    "uiConfigPortRangeMessage": MessageLookupByLibrary.simpleMessage(
      "端口必须是 1 到 65535 的整数。",
    ),
    "uiConfigProviderMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "填写类型和来源。",
    ),
    "uiConfigProviderMappingMessage": MessageLookupByLibrary.simpleMessage(
      "Provider 必须是映射。",
    ),
    "uiConfigProviderReferenceUnknownAdvice":
        MessageLookupByLibrary.simpleMessage("检查名称与 Provider 内容，暂不能判定失效。"),
    "uiConfigProviderReferenceUnknownMessage":
        MessageLookupByLibrary.simpleMessage("本地没有该目标，它可能来自 Provider。"),
    "uiConfigProviderUnloadedAdvice": MessageLookupByLibrary.simpleMessage(
      "检查 Provider 内容；本次检查不会下载它。",
    ),
    "uiConfigProviderUnloadedMessage": MessageLookupByLibrary.simpleMessage(
      "未加载 Provider 内容，运行时节点未知。",
    ),
    "uiConfigReferenceCycleAdvice": MessageLookupByLibrary.simpleMessage(
      "移除一条循环引用。",
    ),
    "uiConfigReferenceCycleMessage": MessageLookupByLibrary.simpleMessage(
      "节点、组或子规则引用形成循环。",
    ),
    "uiConfigReferenceTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "选择已有节点、组或内置策略。",
    ),
    "uiConfigReferenceTypeMessage": MessageLookupByLibrary.simpleMessage(
      "策略引用必须是非空文本。",
    ),
    "uiConfigRelayProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "使用前核对实际链路。",
    ),
    "uiConfigRelayProviderMessage": MessageLookupByLibrary.simpleMessage(
      "Provider 更新可能改变链式组跳数和顺序。",
    ),
    "uiConfigRemovedProxyTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "请删除此节点，或替换为受支持的协议；普通 WireGuard 节点仍可使用。",
    ),
    "uiConfigRemovedProxyTypeMessage": MessageLookupByLibrary.simpleMessage(
      "Fluxora 已移除此代理类型。",
    ),
    "uiConfigRequiredTextAdvice": MessageLookupByLibrary.simpleMessage(
      "填写非空文本。",
    ),
    "uiConfigRequiredTextMessage": MessageLookupByLibrary.simpleMessage(
      "缺少必填文本字段。",
    ),
    "uiConfigReview": MessageLookupByLibrary.simpleMessage("配置检查与差异"),
    "uiConfigReviewSummary": m125,
    "uiConfigRootMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "使用 YAML 映射或 JSON 对象。",
    ),
    "uiConfigRootMappingMessage": MessageLookupByLibrary.simpleMessage(
      "配置根节点必须是文本键的映射。",
    ),
    "uiConfigRuleActionUnknownAdvice": MessageLookupByLibrary.simpleMessage(
      "确认 Core 支持；没有推测其目标。",
    ),
    "uiConfigRuleActionUnknownMessage": MessageLookupByLibrary.simpleMessage(
      "本地解析器无法识别此规则动作。",
    ),
    "uiConfigRuleAliasConflictAdvice": MessageLookupByLibrary.simpleMessage(
      "保留一个 rules 字段，明确规则来源。",
    ),
    "uiConfigRuleAliasConflictMessage": MessageLookupByLibrary.simpleMessage(
      "新旧规则字段同时存在。",
    ),
    "uiConfigRuleProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "填写规则 Provider 的类型、行为和来源。",
    ),
    "uiConfigRuleTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "填写规则动作、匹配内容和目标。",
    ),
    "uiConfigRuleTypeMessage": MessageLookupByLibrary.simpleMessage(
      "规则必须是非空文本。",
    ),
    "uiConfigRuleValueAdvice": MessageLookupByLibrary.simpleMessage(
      "填写域名、网段、条件或 Provider。",
    ),
    "uiConfigRuleValueMessage": MessageLookupByLibrary.simpleMessage(
      "规则缺少匹配内容。",
    ),
    "uiConfigRuntimeNotVerifiedAdvice": MessageLookupByLibrary.simpleMessage(
      "由你明确应用后，再验证实际 Core 和 Provider 行为。",
    ),
    "uiConfigRuntimeNotVerifiedMessage": MessageLookupByLibrary.simpleMessage(
      "只读预检不能证明运行时成功。",
    ),
    "uiConfigScriptNotExecutedAdvice": MessageLookupByLibrary.simpleMessage(
      "当前候选不完整，脚本最终输出尚未验证。",
    ),
    "uiConfigScriptNotExecutedMessage": MessageLookupByLibrary.simpleMessage(
      "存在启用的脚本，本次未执行。",
    ),
    "uiConfigScriptReferenceUnknownAdvice":
        MessageLookupByLibrary.simpleMessage("检查脚本输出后再确认引用是否有效。"),
    "uiConfigScriptReferenceUnknownMessage":
        MessageLookupByLibrary.simpleMessage("目标可能由已启用的脚本生成，本次未执行脚本。"),
    "uiConfigSelfReferenceAdvice": MessageLookupByLibrary.simpleMessage(
      "移除自引用。",
    ),
    "uiConfigSelfReferenceMessage": MessageLookupByLibrary.simpleMessage(
      "策略引用了自身。",
    ),
    "uiConfigSubRuleListAdvice": MessageLookupByLibrary.simpleMessage(
      "将该值改为规则列表。",
    ),
    "uiConfigSubRuleListMessage": MessageLookupByLibrary.simpleMessage(
      "子规则必须包含规则列表。",
    ),
    "uiConfigSyntaxAdvice": MessageLookupByLibrary.simpleMessage(
      "检查缩进、引号、括号及重复字段。",
    ),
    "uiConfigSyntaxMessage": MessageLookupByLibrary.simpleMessage(
      "YAML 或 JSON 语法无法解析。",
    ),
    "uiConfigTlsVerificationDisabledAdvice":
        MessageLookupByLibrary.simpleMessage("服务端支持时开启证书校验。"),
    "uiConfigTlsVerificationDisabledMessage":
        MessageLookupByLibrary.simpleMessage("TLS 证书校验已关闭。"),
    "uiConfigUnsupportedDocumentAdvice": MessageLookupByLibrary.simpleMessage(
      "使用普通映射、列表和标量，移除循环别名。",
    ),
    "uiConfigUnsupportedDocumentMessage": MessageLookupByLibrary.simpleMessage(
      "配置包含不支持或循环引用的数据。",
    ),
    "uiConfigurationQueued": MessageLookupByLibrary.simpleMessage("等待应用配置"),
    "uiConfirmRestore": MessageLookupByLibrary.simpleMessage("确认恢复"),
    "uiConfirmingWritesLocalConfiguration":
        MessageLookupByLibrary.simpleMessage("确认后将写入本地配置。"),
    "uiConnectOverThisNetworkWithoutAProxyHop":
        MessageLookupByLibrary.simpleMessage("使用当前网络连接，无需代理跳板"),
    "uiConnectionActiveStatus": MessageLookupByLibrary.simpleMessage("活跃"),
    "uiConnectionBasics": MessageLookupByLibrary.simpleMessage("连接基础"),
    "uiConnectionClosed": MessageLookupByLibrary.simpleMessage("连接已关闭"),
    "uiConnectionPath": MessageLookupByLibrary.simpleMessage("连接路径"),
    "uiConnectionRouting": MessageLookupByLibrary.simpleMessage("连接与路由"),
    "uiConnectionsUnavailable": MessageLookupByLibrary.simpleMessage(
      "暂时无法读取连接",
    ),
    "uiControllerAccessWasDenied": MessageLookupByLibrary.simpleMessage(
      "控制器拒绝访问（403）。",
    ),
    "uiControllerAuthenticationFailedCheckTheActiveControllerSecret":
        MessageLookupByLibrary.simpleMessage("控制器鉴权失败（401）。请检查当前控制器密钥。"),
    "uiControllerAuthenticationFailedReconnectTheServiceAndRetry":
        MessageLookupByLibrary.simpleMessage("本地控制器鉴权失败，请重新连接服务后重试。"),
    "uiCopyAllResults": MessageLookupByLibrary.simpleMessage("复制全部结果"),
    "uiCoreDirectoryUnavailable": MessageLookupByLibrary.simpleMessage(
      "无法准备内核配置目录。",
    ),
    "uiCoreRouting": MessageLookupByLibrary.simpleMessage("内核路由"),
    "uiCouldNotCopyTryAgain": MessageLookupByLibrary.simpleMessage("无法复制，请重试"),
    "uiCouldNotImportTheIcon": MessageLookupByLibrary.simpleMessage("无法导入图标"),
    "uiCouldNotLoadQureIconSet": MessageLookupByLibrary.simpleMessage(
      "无法加载 Qure 图标集",
    ),
    "uiCouldNotLoadRulesRetry": MessageLookupByLibrary.simpleMessage(
      "读取规则失败 · 重试",
    ),
    "uiCouldNotReachTheControllerCheckThatThe":
        MessageLookupByLibrary.simpleMessage("无法连接当前控制器。请确认内核仍在运行。"),
    "uiCouldNotReadCoreHistoryCheckTheService":
        MessageLookupByLibrary.simpleMessage("无法读取内核记录，状态暂不可用。请检查服务后重试。"),
    "uiCouldNotRemoveSet": MessageLookupByLibrary.simpleMessage("移除失败"),
    "uiCouldNotSavePleaseRetry": MessageLookupByLibrary.simpleMessage(
      "保存失败，请重试。",
    ),
    "uiCouldNotUseTheImageOrSaveSettings": MessageLookupByLibrary.simpleMessage(
      "无法使用这张图片或保存设置。请选择 20 MB 以内的图片，并检查存储空间。",
    ),
    "uiCountsTrafficThroughFluxoraIncludingDirectConnectionsThis":
        MessageLookupByLibrary.simpleMessage(
          "仅统计经过 Fluxora 的流量（含直连），不代表设备总用量、运营商账单或订阅余额。\n\n应用占比以已观察到的应用流量为基准。无法识别的归入“未知来源”，共享身份合并记录。采集暂停、异常退出或日期变化可能造成缺口，显示为部分记录。\n\n记录仅存于本机，不保存访问地址，不随配置备份。按当地日期归档，保留 13 个月每日记录、45 天小时记录；累计总量保留。",
        ),
    "uiCoverageAccuracy": MessageLookupByLibrary.simpleMessage("统计范围与准确性"),
    "uiCreateApplicationRule": MessageLookupByLibrary.simpleMessage("为此应用创建规则"),
    "uiCropIcon": MessageLookupByLibrary.simpleMessage("裁剪图标"),
    "uiCsv": MessageLookupByLibrary.simpleMessage("CSV 文件"),
    "uiCurrentNodeNotInFilter": MessageLookupByLibrary.simpleMessage(
      "当前节点不在筛选结果中。",
    ),
    "uiCurrentNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "当前节点已不存在，请重新选择。",
    ),
    "uiCurrentPeriod": MessageLookupByLibrary.simpleMessage("当前周期"),
    "uiCurrentProfile": MessageLookupByLibrary.simpleMessage("当前配置"),
    "uiCustomIcon": MessageLookupByLibrary.simpleMessage("自定义图标"),
    "uiDNSIsDisabledInTheCurrentCoreConfiguration":
        MessageLookupByLibrary.simpleMessage("当前内核配置未启用 DNS。"),
    "uiDNSLookup": MessageLookupByLibrary.simpleMessage("DNS 查询"),
    "uiDNSOverride": MessageLookupByLibrary.simpleMessage("DNS 覆写"),
    "uiDNSQuery": MessageLookupByLibrary.simpleMessage("DNS 查询"),
    "uiDNSRespondedWithNoRecordsOfThisType":
        MessageLookupByLibrary.simpleMessage(
          "DNS 已响应，但没有此类型的记录。可尝试 IPv4、IPv6 或其他记录类型。",
        ),
    "uiDNSResponseError": MessageLookupByLibrary.simpleMessage("DNS 返回异常"),
    "uiDNSServer": MessageLookupByLibrary.simpleMessage("DNS 服务器"),
    "uiDailyUsage": MessageLookupByLibrary.simpleMessage("每日用量"),
    "uiDay": MessageLookupByLibrary.simpleMessage("日"),
    "uiDaysThisMonth": MessageLookupByLibrary.simpleMessage("月内趋势"),
    "uiDedicatedMonochromeFControlledByTraySettings":
        MessageLookupByLibrary.simpleMessage("专用单色 F，外观由托盘设置控制。"),
    "uiDefaultProfile": MessageLookupByLibrary.simpleMessage("默认配置"),
    "uiDefaultSize": MessageLookupByLibrary.simpleMessage("默认尺寸"),
    "uiDepth": MessageLookupByLibrary.simpleMessage("景深"),
    "uiDevelopmentPreview": MessageLookupByLibrary.simpleMessage("开发预览版"),
    "uiDirectWARP": MessageLookupByLibrary.simpleMessage("直连 WARP"),
    "uiDisplayFilters": MessageLookupByLibrary.simpleMessage("显示与筛选"),
    "uiDisplayIsLimitedTotalChanges": m126,
    "uiDisplayMaterial": MessageLookupByLibrary.simpleMessage("显示与材质"),
    "uiDownloadShare": MessageLookupByLibrary.simpleMessage("下载占比"),
    "uiDragToPreview": MessageLookupByLibrary.simpleMessage("左右拖动预览"),
    "uiDuration": MessageLookupByLibrary.simpleMessage("耗时"),
    "uiEDNSOptions": MessageLookupByLibrary.simpleMessage("EDNS 协议选项"),
    "uiEditorDraft": MessageLookupByLibrary.simpleMessage("编辑器草稿"),
    "uiEnableAppRecording": MessageLookupByLibrary.simpleMessage("开启按应用记录"),
    "uiEnableReminder": MessageLookupByLibrary.simpleMessage("启用提醒"),
    "uiEnableToSeeUsageByApp": MessageLookupByLibrary.simpleMessage(
      "开启后查看各应用用量",
    ),
    "uiEnableTrafficStatistics": MessageLookupByLibrary.simpleMessage("启用流量统计"),
    "uiEnterAPositiveQuotaAStartDayFrom": MessageLookupByLibrary.simpleMessage(
      "请输入正数额度、1–31 的起算日，并至少选择一个提醒阈值。",
    ),
    "uiEnterAUDPTCPDoHDoTOrDoQ": MessageLookupByLibrary.simpleMessage(
      "请输入 DNS 地址，支持 UDP、TCP、DoH、DoT 和 DoQ；请勿包含账号、查询参数或配置片段。",
    ),
    "uiEnterAValidDomainNameIncludingIDNOr":
        MessageLookupByLibrary.simpleMessage("请输入有效域名，可使用中文域名或 Punycode。"),
    "uiEnterAValidHTTPSURL": MessageLookupByLibrary.simpleMessage(
      "请输入有效的 HTTP(S) 地址",
    ),
    "uiEnterAValidPortOrPortRange": MessageLookupByLibrary.simpleMessage(
      "请输入有效端口或端口范围",
    ),
    "uiError": MessageLookupByLibrary.simpleMessage("错误"),
    "uiErrorAgeKeyGeneration": MessageLookupByLibrary.simpleMessage(
      "无法生成 AGE 密钥对。",
    ),
    "uiErrorAndroidStopUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Android 未确认 VPN 服务已停止。",
    ),
    "uiErrorBackupAmbiguousEntry": MessageLookupByLibrary.simpleMessage(
      "备份包含含义不明确或不受支持的 ZIP 条目。",
    ),
    "uiErrorBackupChecksum": MessageLookupByLibrary.simpleMessage(
      "备份文件校验和检查失败。",
    ),
    "uiErrorBackupContentsLimit": MessageLookupByLibrary.simpleMessage(
      "备份内容超过支持的大小限制。",
    ),
    "uiErrorBackupDamaged": MessageLookupByLibrary.simpleMessage("备份已损坏或结构无效。"),
    "uiErrorBackupEmptyOrTooLarge": MessageLookupByLibrary.simpleMessage(
      "备份为空或超过 128 MiB。",
    ),
    "uiErrorBackupEntryCount": MessageLookupByLibrary.simpleMessage(
      "备份包含无效数量的条目。",
    ),
    "uiErrorBackupEntrySize": MessageLookupByLibrary.simpleMessage(
      "备份条目超过声明的大小。",
    ),
    "uiErrorBackupExpandedLimit": MessageLookupByLibrary.simpleMessage(
      "展开后的备份超过支持的大小限制。",
    ),
    "uiErrorBackupIdentity": m127,
    "uiErrorBackupIncomplete": MessageLookupByLibrary.simpleMessage(
      "备份不完整或包含无效引用。未恢复任何内容。",
    ),
    "uiErrorBackupIntegrity": MessageLookupByLibrary.simpleMessage(
      "备份完整性验证失败。",
    ),
    "uiErrorBackupInvalidScriptList": MessageLookupByLibrary.simpleMessage(
      "备份中的脚本列表无效。",
    ),
    "uiErrorBackupInvalidZipEntry": MessageLookupByLibrary.simpleMessage(
      "备份包含无效的 ZIP 条目。",
    ),
    "uiErrorBackupItemLimit": m128,
    "uiErrorBackupLimit": m129,
    "uiErrorBackupManifest": MessageLookupByLibrary.simpleMessage(
      "备份清单与文件不匹配。",
    ),
    "uiErrorBackupMetadata": m130,
    "uiErrorBackupMissingConfig": MessageLookupByLibrary.simpleMessage(
      "备份缺少 config.json。",
    ),
    "uiErrorBackupMultipleProfiles": MessageLookupByLibrary.simpleMessage(
      "某个配置有多个正文。",
    ),
    "uiErrorBackupRequiredScript": MessageLookupByLibrary.simpleMessage(
      "缺少必需的脚本正文。",
    ),
    "uiErrorBackupSettingsObject": MessageLookupByLibrary.simpleMessage(
      "备份设置必须是 JSON 对象。",
    ),
    "uiErrorBackupUnsafePath": MessageLookupByLibrary.simpleMessage(
      "此备份包含不安全的路径。",
    ),
    "uiErrorBackupUnsupportedFormat": MessageLookupByLibrary.simpleMessage(
      "不支持此备份格式或架构版本。",
    ),
    "uiErrorChangeLauncherIcon": MessageLookupByLibrary.simpleMessage(
      "无法更换启动器图标。",
    ),
    "uiErrorCompressedResponse": MessageLookupByLibrary.simpleMessage(
      "压缩响应无效或不完整。",
    ),
    "uiErrorControllerEndpoint": MessageLookupByLibrary.simpleMessage(
      "本机控制器地址无效，请检查控制器设置。",
    ),
    "uiErrorCoreConfigNotApplied": MessageLookupByLibrary.simpleMessage(
      "核心配置未应用。",
    ),
    "uiErrorCoreConfigSetup": MessageLookupByLibrary.simpleMessage(
      "核心未确认配置设置。",
    ),
    "uiErrorCoreConfigUpdate": MessageLookupByLibrary.simpleMessage(
      "核心未确认配置更新。",
    ),
    "uiErrorCoreDestroyed": MessageLookupByLibrary.simpleMessage("核心服务已销毁。"),
    "uiErrorCoreGroupsUnavailable": MessageLookupByLibrary.simpleMessage(
      "核心代理组不可用。",
    ),
    "uiErrorCoreInitUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "核心未确认初始化。",
    ),
    "uiErrorCoreListenerStop": MessageLookupByLibrary.simpleMessage(
      "核心未确认监听器已关闭。",
    ),
    "uiErrorCoreNodeSelection": MessageLookupByLibrary.simpleMessage(
      "核心未确认节点选择。",
    ),
    "uiErrorCoreReadyTimeout": m131,
    "uiErrorCoreStopUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "核心未确认关闭。",
    ),
    "uiErrorCoreSubscriptionRead": MessageLookupByLibrary.simpleMessage(
      "核心未返回订阅配置。",
    ),
    "uiErrorCoreSyncUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "核心未确认状态同步。",
    ),
    "uiErrorCoreTransportDisconnected": MessageLookupByLibrary.simpleMessage(
      "核心传输已断开。",
    ),
    "uiErrorCoreTransportStopping": MessageLookupByLibrary.simpleMessage(
      "核心传输正在关闭。",
    ),
    "uiErrorDavAuthentication": MessageLookupByLibrary.simpleMessage(
      "身份验证失败。请检查用户名和密码。",
    ),
    "uiErrorDavMissingBackup": MessageLookupByLibrary.simpleMessage(
      "服务器上未找到备份文件。",
    ),
    "uiErrorDavNetwork": MessageLookupByLibrary.simpleMessage(
      "网络连接失败。请检查互联网连接和 WebDAV 服务器地址。",
    ),
    "uiErrorDavOperation": m132,
    "uiErrorDavPermission": MessageLookupByLibrary.simpleMessage(
      "访问被拒绝。请检查账号权限。",
    ),
    "uiErrorDavStorage": MessageLookupByLibrary.simpleMessage(
      "服务器存储空间已满。请释放 WebDAV 服务器上的空间。",
    ),
    "uiErrorDavStoreUnconfirmed": m133,
    "uiErrorDavTimeout": MessageLookupByLibrary.simpleMessage(
      "操作超时。请检查网络连接，或稍后重试。",
    ),
    "uiErrorDelayEmpty": MessageLookupByLibrary.simpleMessage("核心返回了空的延迟响应。"),
    "uiErrorIconCollectionCount": MessageLookupByLibrary.simpleMessage(
      "最多可导入 8 个图标集合。",
    ),
    "uiErrorIconCollectionFormat": MessageLookupByLibrary.simpleMessage(
      "图标集合需要名称，以及包含 name 和 url 字段的 icons 列表。",
    ),
    "uiErrorIconCollectionStorage": MessageLookupByLibrary.simpleMessage(
      "请先解决已保存的图标集合错误，再导入其他集合。",
    ),
    "uiErrorIconCollectionTooLarge": MessageLookupByLibrary.simpleMessage(
      "图标集合不能超过 2 MiB。",
    ),
    "uiErrorIconCollectionTotal": MessageLookupByLibrary.simpleMessage(
      "导入的图标集合总大小不能超过 8 MiB。",
    ),
    "uiErrorIconCount": MessageLookupByLibrary.simpleMessage(
      "每个图标集合必须包含 1 至 10,000 个图标。",
    ),
    "uiErrorIconEntry": MessageLookupByLibrary.simpleMessage(
      "每个图标都需要有效名称和 HTTP(S) 地址。",
    ),
    "uiErrorIconUrl": MessageLookupByLibrary.simpleMessage(
      "请输入不含内嵌账号密码的 HTTP 或 HTTPS 地址。",
    ),
    "uiErrorLauncherIconResponse": MessageLookupByLibrary.simpleMessage(
      "系统返回的启动器图标信息无效。",
    ),
    "uiErrorLegacyBackupMetadata": MessageLookupByLibrary.simpleMessage(
      "无法读取旧版备份数据库元数据。",
    ),
    "uiErrorLegacyBackupMissingProfile": MessageLookupByLibrary.simpleMessage(
      "旧版备份缺少必需的配置。",
    ),
    "uiErrorMacCoreAuthorization": m134,
    "uiErrorMrsNotCached": m135,
    "uiErrorNodeOverrides": MessageLookupByLibrary.simpleMessage("本地节点覆写数据无效。"),
    "uiErrorPreviousCoreRunning": MessageLookupByLibrary.simpleMessage(
      "尚未确认上一个核心实例已停止。未启动新的实例。",
    ),
    "uiErrorPrivateDnsHostnameInvalid": MessageLookupByLibrary.simpleMessage(
      "Android 私人 DNS 提供的主机名无效，请检查私人 DNS 设置后重试。",
    ),
    "uiErrorPrivateDnsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Android 私人 DNS 不可用。请重新连接网络并重试，同时保持私人 DNS 启用。",
    ),
    "uiErrorProfileYaml": MessageLookupByLibrary.simpleMessage(
      "现有配置不是有效的 YAML 配置，未保存任何节点。",
    ),
    "uiErrorProviderReadTimeout": MessageLookupByLibrary.simpleMessage(
      "读取提供商节点超时。",
    ),
    "uiErrorResponseEmpty": MessageLookupByLibrary.simpleMessage("服务器返回了空响应。"),
    "uiErrorResponseTooLarge": MessageLookupByLibrary.simpleMessage(
      "响应内容超过 64 MiB 大小限制。",
    ),
    "uiErrorRestoreFailed": MessageLookupByLibrary.simpleMessage(
      "备份恢复失败。未验证的技术细节已隐藏。",
    ),
    "uiErrorRestoreIconSettings": MessageLookupByLibrary.simpleMessage(
      "无法恢复之前的图标设置。",
    ),
    "uiErrorRestoreNotDirectory": MessageLookupByLibrary.simpleMessage(
      "恢复目标不是目录。",
    ),
    "uiErrorRestoreOutsideRoot": MessageLookupByLibrary.simpleMessage(
      "恢复路径超出数据目录。",
    ),
    "uiErrorRestorePreviewFailed": MessageLookupByLibrary.simpleMessage(
      "无法准备可靠的恢复预览。请检查备份格式和本地存储。",
    ),
    "uiErrorRestorePreviewStale": MessageLookupByLibrary.simpleMessage(
      "预览打开期间设置已更改。请重新预览备份。",
    ),
    "uiErrorRestoreRedirectedPath": MessageLookupByLibrary.simpleMessage(
      "恢复目标包含重定向路径。",
    ),
    "uiErrorRestoreRollbackIncomplete": MessageLookupByLibrary.simpleMessage(
      "恢复失败且无法完成回滚。数据目录中保留了恢复快照。",
    ),
    "uiErrorRestoreRolledBack": MessageLookupByLibrary.simpleMessage(
      "恢复失败，已还原之前的文件和设置。",
    ),
    "uiErrorRestoreSaveFailed": MessageLookupByLibrary.simpleMessage(
      "无法保存恢复的设置。",
    ),
    "uiErrorRestoreSnapshotLimit": MessageLookupByLibrary.simpleMessage(
      "本地恢复快照超过 256 MiB。",
    ),
    "uiErrorRestoreSymbolicLink": MessageLookupByLibrary.simpleMessage(
      "恢复目标包含符号链接。",
    ),
    "uiErrorRollbackSaveFailed": MessageLookupByLibrary.simpleMessage(
      "无法保存回滚状态。",
    ),
    "uiErrorSaveIconSettings": MessageLookupByLibrary.simpleMessage(
      "无法保存图标设置。",
    ),
    "uiErrorSaveNodeOverrides": MessageLookupByLibrary.simpleMessage(
      "无法保存本地节点覆写，请重试。",
    ),
    "uiErrorSpeedTestStartService": MessageLookupByLibrary.simpleMessage(
      "请先启动服务，再运行测速。",
    ),
    "uiErrorSpeedTestUnavailable": MessageLookupByLibrary.simpleMessage(
      "测速不可用。",
    ),
    "uiErrorUpdateNotificationIcon": MessageLookupByLibrary.simpleMessage(
      "无法更新通知图标。",
    ),
    "uiErrorWarpProbeTimeout": MessageLookupByLibrary.simpleMessage(
      "WARP 探测超时。",
    ),
    "uiErrorWarpProbeUnavailable": MessageLookupByLibrary.simpleMessage(
      "WARP 探测不可用。",
    ),
    "uiErrorsFound": MessageLookupByLibrary.simpleMessage("发现错误"),
    "uiEstimatedBudgetReached": MessageLookupByLibrary.simpleMessage(
      "预计达到预算的时间",
    ),
    "uiEstimatedDailyAverage": MessageLookupByLibrary.simpleMessage("预计日均用量"),
    "uiEveryday": MessageLookupByLibrary.simpleMessage("日常网络"),
    "uiExactByteDetails": MessageLookupByLibrary.simpleMessage("原始字节明细"),
    "uiExcludesWARPAccountsHelperCredentialsRuntimeHistoryShared":
        MessageLookupByLibrary.simpleMessage(
          "不含 WARP 账户、Helper 凭据、运行记录、共享规则缓存、地理数据文件和系统网络状态。外部 provider 仍可能需要联网。",
        ),
    "uiExclusionEmptyGroup": m136,
    "uiExpandNavigation": MessageLookupByLibrary.simpleMessage("展开导航"),
    "uiExportBackup": MessageLookupByLibrary.simpleMessage("导出备份"),
    "uiExportIncompleteBackup": MessageLookupByLibrary.simpleMessage("导出不完整备份"),
    "uiFallbackGroup": MessageLookupByLibrary.simpleMessage("故障转移组"),
    "uiFileIntegrityVerified": MessageLookupByLibrary.simpleMessage(
      "文件完整性校验通过",
    ),
    "uiFilterDomains": MessageLookupByLibrary.simpleMessage("筛选域名"),
    "uiFluid": MessageLookupByLibrary.simpleMessage("流畅"),
    "uiFluxoraProxyUsageOnThisDeviceReachedOf": m137,
    "uiFontSize": MessageLookupByLibrary.simpleMessage("字体大小"),
    "uiFormattingOnly": MessageLookupByLibrary.simpleMessage("仅格式变化"),
    "uiFreezeView": MessageLookupByLibrary.simpleMessage("暂停刷新"),
    "uiFrostStrength": MessageLookupByLibrary.simpleMessage("磨砂强度"),
    "uiFrostedGlass": MessageLookupByLibrary.simpleMessage("磨砂玻璃"),
    "uiGroupsMatchingCurrentDefinitions": MessageLookupByLibrary.simpleMessage(
      "策略组（匹配当前定义）",
    ),
    "uiH": MessageLookupByLibrary.simpleMessage("小时"),
    "uiHTTPSService": MessageLookupByLibrary.simpleMessage("HTTPS 服务"),
    "uiHaveFun": MessageLookupByLibrary.simpleMessage("畅享 Fluxora"),
    "uiHighLatency": MessageLookupByLibrary.simpleMessage("延迟较高"),
    "uiHistory": MessageLookupByLibrary.simpleMessage("查询记录"),
    "uiHistoryIsReadOnlyOfflineConnectTheService":
        MessageLookupByLibrary.simpleMessage("离线仅查看历史，连接服务后可修改设置。"),
    "uiHit": MessageLookupByLibrary.simpleMessage("命中"),
    "uiHorizontalPosition": MessageLookupByLibrary.simpleMessage("水平位置"),
    "uiHourlyUsage": MessageLookupByLibrary.simpleMessage("时段分布"),
    "uiIConfirmExportingSecretsInPlaintext":
        MessageLookupByLibrary.simpleMessage("我了解未加密备份可能暴露订阅凭据和密码。"),
    "uiIPInformation": MessageLookupByLibrary.simpleMessage("IP 信息"),
    "uiIPv4Address": MessageLookupByLibrary.simpleMessage("IPv4 地址"),
    "uiIPv4IPv6UseSystemResolutionWithoutStartingThe":
        MessageLookupByLibrary.simpleMessage(
          "IPv4 / IPv6 使用系统解析，无需启动服务；其他类型需要内核。结果可能受系统 DNS、Hosts 或 VPN 影响。",
        ),
    "uiIPv6Address": MessageLookupByLibrary.simpleMessage("IPv6 地址"),
    "uiIconImageInvalid": MessageLookupByLibrary.simpleMessage(
      "无法导入图标，请选择 2 MB 以内的图片",
    ),
    "uiIconLibrary": MessageLookupByLibrary.simpleMessage("图标库"),
    "uiIconSetURL": MessageLookupByLibrary.simpleMessage("图标集 URL"),
    "uiIconSetsCouldNotBeRead": MessageLookupByLibrary.simpleMessage("图标库读取失败"),
    "uiIconSetsCouldNotBeReadSavedData": m138,
    "uiIconSettingFailed": MessageLookupByLibrary.simpleMessage("图标设置失败"),
    "uiIdentifiedOnly": MessageLookupByLibrary.simpleMessage("仅可识别"),
    "uiImportFile": MessageLookupByLibrary.simpleMessage("导入文件"),
    "uiImportIconSetFromURL": MessageLookupByLibrary.simpleMessage("从链接导入图标集"),
    "uiImportImage": MessageLookupByLibrary.simpleMessage("导入图片"),
    "uiImportURL": MessageLookupByLibrary.simpleMessage("导入链接"),
    "uiIncludedAndExcludedData": MessageLookupByLibrary.simpleMessage(
      "包含范围与排除项",
    ),
    "uiIncludesSettingsProfileBodiesDownloadedProxyProviderCaches":
        MessageLookupByLibrary.simpleMessage(
          "包含设置、订阅正文、已下载的订阅节点缓存、脚本、链路设置、节点覆写和图标集。",
        ),
    "uiIncompleteBackupOrInvalidConfiguration":
        MessageLookupByLibrary.simpleMessage("备份不完整或含无效配置"),
    "uiIncompleteRecordsQuotaAlertsAreSuppressed":
        MessageLookupByLibrary.simpleMessage("统计不完整，暂停额度告警。"),
    "uiInitiatorNotProvided": MessageLookupByLibrary.simpleMessage("发起来源：未提供"),
    "uiInterfaceMaterial": MessageLookupByLibrary.simpleMessage("界面材质"),
    "uiInvalidRegularExpression": MessageLookupByLibrary.simpleMessage(
      "正则表达式无效",
    ),
    "uiIpSourcesUnavailable": MessageLookupByLibrary.simpleMessage(
      "所有公网 IP 查询源均未响应有效数据",
    ),
    "uiItems": MessageLookupByLibrary.simpleMessage("项"),
    "uiKeepsGlobalHistory": MessageLookupByLibrary.simpleMessage("保留总量历史"),
    "uiKeepsSessionCountersAndAppRecords": MessageLookupByLibrary.simpleMessage(
      "保留本次计数与应用记录",
    ),
    "uiLastObservation": MessageLookupByLibrary.simpleMessage("最后记录"),
    "uiLastSaved": MessageLookupByLibrary.simpleMessage("上次保存"),
    "uiLatencyNotTested": MessageLookupByLibrary.simpleMessage("尚未测试延迟"),
    "uiLatencyTestFailed": MessageLookupByLibrary.simpleMessage("延迟测试失败"),
    "uiLaunchAnimation": MessageLookupByLibrary.simpleMessage("开屏动画"),
    "uiLegacyBackupsFromOtherClientsImportProfilesOnly":
        MessageLookupByLibrary.simpleMessage("其他客户端旧备份仅导入订阅。"),
    "uiLegacyFormatNoIntegrityManifest": MessageLookupByLibrary.simpleMessage(
      "旧格式：没有完整性清单",
    ),
    "uiLensStrength": MessageLookupByLibrary.simpleMessage("透镜强度"),
    "uiLifetimeTraffic": MessageLookupByLibrary.simpleMessage("累计总流量"),
    "uiLightIcon": MessageLookupByLibrary.simpleMessage("浅色图标"),
    "uiLine": MessageLookupByLibrary.simpleMessage("行"),
    "uiLiquidGlass": MessageLookupByLibrary.simpleMessage("液态玻璃"),
    "uiLive": MessageLookupByLibrary.simpleMessage("实时"),
    "uiLiveSpeed": MessageLookupByLibrary.simpleMessage("实时速率"),
    "uiLoadingConfigurationOptions": MessageLookupByLibrary.simpleMessage(
      "正在读取配置选项",
    ),
    "uiLoadingConnections": MessageLookupByLibrary.simpleMessage("正在读取连接…"),
    "uiLocateCurrentNode": MessageLookupByLibrary.simpleMessage("定位当前节点"),
    "uiLockedResumeAutomaticSelection": MessageLookupByLibrary.simpleMessage(
      "已锁定 · 恢复自动选择",
    ),
    "uiLockedTapAgainToResumeAutomaticSelection":
        MessageLookupByLibrary.simpleMessage("已锁定 · 再次点击恢复自动"),
    "uiLookingUp": MessageLookupByLibrary.simpleMessage("正在查询…"),
    "uiLookup": MessageLookupByLibrary.simpleMessage("主动查询"),
    "uiLookupCancelled": MessageLookupByLibrary.simpleMessage("查询已取消。"),
    "uiLookupComplete": MessageLookupByLibrary.simpleMessage("查询完成"),
    "uiMailServer": MessageLookupByLibrary.simpleMessage("邮件服务器"),
    "uiManualLockResumeAutomatic": MessageLookupByLibrary.simpleMessage(
      "手动锁定 · 点击恢复自动",
    ),
    "uiMatchIconByName": MessageLookupByLibrary.simpleMessage("为名称添加图标匹配"),
    "uiMatchedRule": MessageLookupByLibrary.simpleMessage("命中规则"),
    "uiMilliseconds": m139,
    "uiMiss": MessageLookupByLibrary.simpleMessage("未命中"),
    "uiMissingOrInvalidContentsBlockRestore":
        MessageLookupByLibrary.simpleMessage("内容缺失或无效，无法恢复。"),
    "uiMonochromeFTintedByTheSystem": MessageLookupByLibrary.simpleMessage(
      "单色 F，由系统着色。",
    ),
    "uiMonth": MessageLookupByLibrary.simpleMessage("月"),
    "uiMonthlyHistory": MessageLookupByLibrary.simpleMessage("月度趋势"),
    "uiMonthlyStartDay": MessageLookupByLibrary.simpleMessage("每月起算日（1–31）"),
    "uiMoreDifferences": m140,
    "uiMoreIssues": m141,
    "uiMoreProfiles": m142,
    "uiMotion": MessageLookupByLibrary.simpleMessage("界面动效"),
    "uiMotionIntensity": MessageLookupByLibrary.simpleMessage("动效强度"),
    "uiMtuRange": MessageLookupByLibrary.simpleMessage(
      "MTU 必须介于 1280 与 65535 之间",
    ),
    "uiNTPOverride": MessageLookupByLibrary.simpleMessage("NTP 覆写"),
    "uiNXDOMAINTheDomainDoesNotExist": MessageLookupByLibrary.simpleMessage(
      "NXDOMAIN · 域名不存在。",
    ),
    "uiNameNotFound": MessageLookupByLibrary.simpleMessage("域名不存在"),
    "uiNetworkCellular": MessageLookupByLibrary.simpleMessage("移动网络"),
    "uiNetworkEthernet": MessageLookupByLibrary.simpleMessage("有线网络"),
    "uiNetworkFixFailed": m143,
    "uiNextPage": MessageLookupByLibrary.simpleMessage("下一页"),
    "uiNextPeriod": MessageLookupByLibrary.simpleMessage("下一期"),
    "uiNoAppRecords": MessageLookupByLibrary.simpleMessage("暂无应用记录"),
    "uiNoConfirmedErrors": MessageLookupByLibrary.simpleMessage("未发现确定错误"),
    "uiNoDestinationsSavedHistoryIsKeptWhenOff":
        MessageLookupByLibrary.simpleMessage("不记录访问地址，关闭后保留历史"),
    "uiNoIconsFound": MessageLookupByLibrary.simpleMessage("没有找到图标"),
    "uiNoLiveTraffic": MessageLookupByLibrary.simpleMessage("暂无实时流量"),
    "uiNoMatchingObservedConnections": MessageLookupByLibrary.simpleMessage(
      "未观察到匹配的连接",
    ),
    "uiNoMatchingRecords": MessageLookupByLibrary.simpleMessage("没有符合筛选条件的记录。"),
    "uiNoNamedProviderUsesProfileDNSAndroidManages":
        MessageLookupByLibrary.simpleMessage(
          "未指定提供商，使用当前配置的 DNS。系统自动模式仍由 Android 管理。",
        ),
    "uiNoRecords": MessageLookupByLibrary.simpleMessage("无记录"),
    "uiNoRecordsOfThisType": MessageLookupByLibrary.simpleMessage("无此类记录"),
    "uiNoRecordsYet": MessageLookupByLibrary.simpleMessage("尚未记录"),
    "uiNoRecordsYetStartRecordingThenBrowseNormally":
        MessageLookupByLibrary.simpleMessage("暂无记录。开始记录后，正常访问网站即可查看。"),
    "uiNoSettings": MessageLookupByLibrary.simpleMessage("暂无可用设置"),
    "uiNoTrendRecorded": MessageLookupByLibrary.simpleMessage("暂无趋势记录"),
    "uiNode": m144,
    "uiNodePath": MessageLookupByLibrary.simpleMessage("路径"),
    "uiNodesAndProviders": MessageLookupByLibrary.simpleMessage("节点与 Provider"),
    "uiNotAvailableFromOS": MessageLookupByLibrary.simpleMessage("系统未提供"),
    "uiNotCached": MessageLookupByLibrary.simpleMessage("不缓存"),
    "uiNotProvided": MessageLookupByLibrary.simpleMessage("未提供"),
    "uiNotRecorded": MessageLookupByLibrary.simpleMessage("尚未记录"),
    "uiNotificationSmallIcon": MessageLookupByLibrary.simpleMessage("通知小图标"),
    "uiNotifiedThisCycle": MessageLookupByLibrary.simpleMessage("本周期已提醒"),
    "uiNow": MessageLookupByLibrary.simpleMessage("现在"),
    "uiObservedPath": MessageLookupByLibrary.simpleMessage("已观测链路"),
    "uiObservedTerminal": m145,
    "uiOffLiveSpeedIsUnaffected": MessageLookupByLibrary.simpleMessage(
      "已关闭 · 实时网速不受影响",
    ),
    "uiOffThisDeviceOnly": MessageLookupByLibrary.simpleMessage("已关闭 · 仅本设备"),
    "uiOfflineHistory": MessageLookupByLibrary.simpleMessage("离线历史"),
    "uiOmitSecretsAndSubscriptionURLs": MessageLookupByLibrary.simpleMessage(
      "请勿粘贴密钥或订阅链接",
    ),
    "uiOnlyAppAttributionIsClearedGlobalHistoryIs":
        MessageLookupByLibrary.simpleMessage("仅清除本地应用归属历史，总量历史保留。"),
    "uiOnlyFluxoraProxyTrafficOnThisDeviceNot":
        MessageLookupByLibrary.simpleMessage(
          "仅统计本设备的 Fluxora 代理流量，不是运营商套餐或订阅余额。",
        ),
    "uiOnlyFormattingCommentsOrMappingKeyOrderChanged":
        MessageLookupByLibrary.simpleMessage("仅格式、注释或键顺序变化，解析后的内容相同。"),
    "uiOnlyThisAppSHistoryAndSessionCounters":
        MessageLookupByLibrary.simpleMessage("仅清除此应用的历史和本次计数，总量历史保留。"),
    "uiOrderMayAffectBehavior": MessageLookupByLibrary.simpleMessage(
      " · 顺序可能影响行为",
    ),
    "uiOtherRules": MessageLookupByLibrary.simpleMessage("其他规则"),
    "uiOtherSettings": MessageLookupByLibrary.simpleMessage("其他设置"),
    "uiOverrideCandidatePartial": MessageLookupByLibrary.simpleMessage(
      "覆写候选（部分）",
    ),
    "uiPREPreview": MessageLookupByLibrary.simpleMessage("PRE · 预览"),
    "uiPaddingBytes": m146,
    "uiPageBackground": MessageLookupByLibrary.simpleMessage("页面背景"),
    "uiPagePreview": MessageLookupByLibrary.simpleMessage("页面预览"),
    "uiPartial": MessageLookupByLibrary.simpleMessage(" · 部分记录"),
    "uiPartialRecordsObservedTrafficOnly": MessageLookupByLibrary.simpleMessage(
      "部分记录，仅统计已观察到的流量",
    ),
    "uiPathUnavailable": MessageLookupByLibrary.simpleMessage("链路未提供"),
    "uiPause": MessageLookupByLibrary.simpleMessage("暂停记录"),
    "uiPeakDay": MessageLookupByLibrary.simpleMessage("最高用量日"),
    "uiPeakHour": MessageLookupByLibrary.simpleMessage("高峰时段"),
    "uiPeakMonth": MessageLookupByLibrary.simpleMessage("最高月份"),
    "uiPerRecordedDay": MessageLookupByLibrary.simpleMessage("已记录日均"),
    "uiPerRecordedHour": MessageLookupByLibrary.simpleMessage("已记录时段均量"),
    "uiPerRecordedMonth": MessageLookupByLibrary.simpleMessage("已记录月均"),
    "uiPerSecond": MessageLookupByLibrary.simpleMessage("每秒"),
    "uiPeriodChange": MessageLookupByLibrary.simpleMessage("周期变化"),
    "uiPreflightFindings": m147,
    "uiPreviewLaunch": MessageLookupByLibrary.simpleMessage("预览开屏"),
    "uiPreviewOnlyNotApplied": MessageLookupByLibrary.simpleMessage("仅预览，尚未应用"),
    "uiPreviewOnlyNothingApplied": MessageLookupByLibrary.simpleMessage(
      "仅预览，尚未应用",
    ),
    "uiPreviewRestore": MessageLookupByLibrary.simpleMessage("预览恢复"),
    "uiPreviewShortenedCopyTheFullResultsToInspect":
        MessageLookupByLibrary.simpleMessage("预览已截短，可复制完整结果。"),
    "uiPreviousPage": MessageLookupByLibrary.simpleMessage("上一页"),
    "uiPreviousPeriod": MessageLookupByLibrary.simpleMessage("上一期"),
    "uiPriorityFailed": m148,
    "uiPrivateDnsRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "无法更新私人 DNS。请重新连接后重试，并保持私人 DNS 开启。",
    ),
    "uiPrivateNetwork": MessageLookupByLibrary.simpleMessage("局域网／私有网络"),
    "uiProbeResponded": MessageLookupByLibrary.simpleMessage("延迟测试已响应"),
    "uiProcessPath": MessageLookupByLibrary.simpleMessage("进程路径"),
    "uiProcessRuleScope": MessageLookupByLibrary.simpleMessage(
      "Core 匹配此路径时不区分大小写或 UID；其他匹配的进程也可能受影响。",
    ),
    "uiProcessingBackupOperation": MessageLookupByLibrary.simpleMessage(
      "正在处理备份操作",
    ),
    "uiProfilesScripts": m149,
    "uiProtocolDetails": MessageLookupByLibrary.simpleMessage("协议详情"),
    "uiProviderInvalid": MessageLookupByLibrary.simpleMessage("代理集合配置无效"),
    "uiProviderNodeAmbiguous": m150,
    "uiProviderNodeCycle": m151,
    "uiProviderNodeMissing": m152,
    "uiProxyService": MessageLookupByLibrary.simpleMessage("代理服务"),
    "uiProxyUsageReminder": MessageLookupByLibrary.simpleMessage("代理用量提醒"),
    "uiQuery": MessageLookupByLibrary.simpleMessage("查询"),
    "uiQueryDetails": MessageLookupByLibrary.simpleMessage("查询详情"),
    "uiQuerySentToGoogle": MessageLookupByLibrary.simpleMessage(
      "将发送给 Google 的问题",
    ),
    "uiQueryThisDomain": MessageLookupByLibrary.simpleMessage("DNS 查询此域名"),
    "uiQuickSettings": MessageLookupByLibrary.simpleMessage("快捷磁贴"),
    "uiQuickStartFailed": m153,
    "uiREFUSEDTheDNSServerRefusedTheQuery":
        MessageLookupByLibrary.simpleMessage("REFUSED · DNS 服务器拒绝查询。"),
    "uiReading": MessageLookupByLibrary.simpleMessage("阅读体验"),
    "uiReadingSystemSettings": MessageLookupByLibrary.simpleMessage(
      "正在读取系统设置…",
    ),
    "uiRecordAppTraffic": MessageLookupByLibrary.simpleMessage("按应用记录"),
    "uiRecordType": MessageLookupByLibrary.simpleMessage("记录类型"),
    "uiRecorded": MessageLookupByLibrary.simpleMessage("已记录"),
    "uiRecordedByCoreForThisConnectionNotA":
        MessageLookupByLibrary.simpleMessage("来自此连接的 Core 记录，不代表完整物理链路或公网出口。"),
    "uiRecording": MessageLookupByLibrary.simpleMessage("正在记录"),
    "uiRecordingPaused": MessageLookupByLibrary.simpleMessage("已暂停记录"),
    "uiRecordingSince": MessageLookupByLibrary.simpleMessage("开始记录于"),
    "uiRecordsFound": m154,
    "uiRecordsUntilPausedOrTheCoreStopsKeeps":
        MessageLookupByLibrary.simpleMessage(
          "开启后持续记录至手动暂停或内核结束。仅保留内核 DNS 最近 10 分钟、最多 300 条；主动查询与应用自带加密 DNS 不计入。",
        ),
    "uiReducedEffects": MessageLookupByLibrary.simpleMessage("轻量 · 无模糊"),
    "uiRefreshFailedShowingTheLastSnapshot":
        MessageLookupByLibrary.simpleMessage("连接刷新失败，保留上次记录。"),
    "uiRefused": MessageLookupByLibrary.simpleMessage("拒绝查询"),
    "uiRegularExpression": MessageLookupByLibrary.simpleMessage("正则表达式"),
    "uiRejectTarget": MessageLookupByLibrary.simpleMessage("拒绝连接"),
    "uiReminderQuotaGiB": MessageLookupByLibrary.simpleMessage("提醒额度（GiB）"),
    "uiReminderSettingsCouldNotBeReadOrSaved":
        MessageLookupByLibrary.simpleMessage("提醒设置读取或保存失败，可重试。"),
    "uiRemoveCurrentSet": MessageLookupByLibrary.simpleMessage("移除当前图标集"),
    "uiRemoveIconFailed": MessageLookupByLibrary.simpleMessage("无法移除图标"),
    "uiReordered": MessageLookupByLibrary.simpleMessage("顺序变化"),
    "uiReplaceImage": MessageLookupByLibrary.simpleMessage("更换图片"),
    "uiRequestCancelled": MessageLookupByLibrary.simpleMessage("请求已取消"),
    "uiRequired": MessageLookupByLibrary.simpleMessage("不能为空"),
    "uiResetBackground": MessageLookupByLibrary.simpleMessage("恢复默认"),
    "uiResetLocalReminder": MessageLookupByLibrary.simpleMessage("重置本地提醒"),
    "uiResetSession": MessageLookupByLibrary.simpleMessage("重置本次"),
    "uiResolutionFailed": MessageLookupByLibrary.simpleMessage("解析失败"),
    "uiResolutionInspection": MessageLookupByLibrary.simpleMessage("解析与识别"),
    "uiResolutionTimedOut": MessageLookupByLibrary.simpleMessage("解析超时"),
    "uiResolved": MessageLookupByLibrary.simpleMessage("已解析"),
    "uiResolvedRecords": MessageLookupByLibrary.simpleMessage("解析结果"),
    "uiResolver": MessageLookupByLibrary.simpleMessage("解析器"),
    "uiResponseCodeAuthorityAndEDNSOptions":
        MessageLookupByLibrary.simpleMessage("响应码、权威记录与 EDNS 选项"),
    "uiRestorePreview": MessageLookupByLibrary.simpleMessage("恢复预览"),
    "uiResult": MessageLookupByLibrary.simpleMessage("结果"),
    "uiResumeUpdates": MessageLookupByLibrary.simpleMessage("恢复刷新"),
    "uiRetryReadingSystemIcon": MessageLookupByLibrary.simpleMessage(
      "重新读取系统图标",
    ),
    "uiReuseConnections": MessageLookupByLibrary.simpleMessage("复用连接"),
    "uiReviewingConfiguration": MessageLookupByLibrary.simpleMessage("正在检查配置"),
    "uiRoutingModeChanged": MessageLookupByLibrary.simpleMessage(
      "路由模式已改变，请重新打开切换卡片。",
    ),
    "uiRoutingTools": MessageLookupByLibrary.simpleMessage("路由工具"),
    "uiRuleUnavailable": MessageLookupByLibrary.simpleMessage("规则未提供"),
    "uiRulesAndProviders": MessageLookupByLibrary.simpleMessage("规则与提供者"),
    "uiSAgo": MessageLookupByLibrary.simpleMessage("60 秒前"),
    "uiSaveInAppIcon": MessageLookupByLibrary.simpleMessage("保存应用内图标"),
    "uiSavedColours": MessageLookupByLibrary.simpleMessage("已保存配色"),
    "uiSavedLocallyHistoryIsKeptWhenOff": MessageLookupByLibrary.simpleMessage(
      "仅保存在本机，关闭后保留历史",
    ),
    "uiSavedRaw": MessageLookupByLibrary.simpleMessage("已保存原始配置"),
    "uiSavedRawConfigurationEditorDraftOverridesAndRuntime":
        MessageLookupByLibrary.simpleMessage("当前已保存原始配置 → 编辑器草稿。尚未执行覆写与运行期校验。"),
    "uiSavedRawConfigurationLocalOverrideCandidateIncludesNode":
        MessageLookupByLibrary.simpleMessage(
          "已保存原始配置 → 本地覆写候选。已纳入节点、规则及启用的 DNS 等覆写；脚本、聚合和平台补丁未执行。",
        ),
    "uiSavesTheInAppIconDynamicInstalledApp":
        MessageLookupByLibrary.simpleMessage("此平台可保存应用内图标；系统安装图标暂不支持动态更换。"),
    "uiScanForUpToSecondsCancelAnytimeOnly":
        MessageLookupByLibrary.simpleMessage(
          "检测最多 90 秒，可随时取消。仅显示当前网络下已验证的 WARP 出口。",
        ),
    "uiScanUnsupported": MessageLookupByLibrary.simpleMessage("此设备不支持扫码。"),
    "uiSchema": MessageLookupByLibrary.simpleMessage("格式版本"),
    "uiScriptContentMissing": m155,
    "uiScriptExcerpt": m156,
    "uiSearchAppNameOrID": MessageLookupByLibrary.simpleMessage("搜索应用名称或 ID"),
    "uiSearchIcons": MessageLookupByLibrary.simpleMessage("搜索图标"),
    "uiSecretChangedHidden": MessageLookupByLibrary.simpleMessage(
      " · 敏感字段已变更（已隐藏）",
    ),
    "uiSecretChangedValuesAreHidden": MessageLookupByLibrary.simpleMessage(
      "敏感内容已变更，值已隐藏。",
    ),
    "uiSelectThisProfileToTestLatency": MessageLookupByLibrary.simpleMessage(
      "切换到此配置后可测试延迟",
    ),
    "uiSelectedConfirmedByCore": MessageLookupByLibrary.simpleMessage(
      "已选择 · Core 已确认",
    ),
    "uiSelectedNotConfirmedByARunningCore":
        MessageLookupByLibrary.simpleMessage("已选择 · 尚未由运行中的 Core 确认"),
    "uiService": MessageLookupByLibrary.simpleMessage("服务"),
    "uiServiceIcons": MessageLookupByLibrary.simpleMessage("服务图标"),
    "uiServiceLocation": MessageLookupByLibrary.simpleMessage("服务位置"),
    "uiSession": MessageLookupByLibrary.simpleMessage("本次"),
    "uiSessionAppUsage": MessageLookupByLibrary.simpleMessage("本次应用用量"),
    "uiSessionTotal": MessageLookupByLibrary.simpleMessage("本次 · 总流量"),
    "uiSessionTotal2": MessageLookupByLibrary.simpleMessage("本次累计"),
    "uiSettingsAndReferences": MessageLookupByLibrary.simpleMessage("设置与引用"),
    "uiSettingsCouldNotBeSavedPleaseRetry":
        MessageLookupByLibrary.simpleMessage("设置未保存，请重试。"),
    "uiShareOfObservedAppTraffic": MessageLookupByLibrary.simpleMessage(
      "占已观察应用流量",
    ),
    "uiShared": MessageLookupByLibrary.simpleMessage("共享"),
    "uiSharedAcrossHomeProxiesProfilesAndSettings":
        MessageLookupByLibrary.simpleMessage("首页、代理、配置和设置共用背景"),
    "uiSharedUIDRecordedAsAGroupIndividualApps":
        MessageLookupByLibrary.simpleMessage(
          "共享 UID 合并记录，无法拆分到单个应用；当前安装状态未核实。",
        ),
    "uiShowMore": MessageLookupByLibrary.simpleMessage("显示更多"),
    "uiShowMore2": m157,
    "uiShowSelectedNodeInNotification": MessageLookupByLibrary.simpleMessage(
      "通知栏显示当前节点",
    ),
    "uiShowSubscriptionInNotification": MessageLookupByLibrary.simpleMessage(
      "通知栏显示订阅",
    ),
    "uiShowingTheFirstFindings": MessageLookupByLibrary.simpleMessage(
      "此处显示前 20 项。",
    ),
    "uiShownInAboutThemePreviewsAndTheDesktop":
        MessageLookupByLibrary.simpleMessage("用于关于、主题预览及桌面侧栏。"),
    "uiShownInTheAppAndAvailableAsA": MessageLookupByLibrary.simpleMessage(
      "应用内显示，也可添加到桌面快捷方式。",
    ),
    "uiSince": MessageLookupByLibrary.simpleMessage("开始于"),
    "uiSnellV6Mode": MessageLookupByLibrary.simpleMessage("Snell v6 模式"),
    "uiSnellV6PSKMustBeBytes": MessageLookupByLibrary.simpleMessage(
      "Snell v6 的 PSK 须为 12–255 字节",
    ),
    "uiSomeSubscriptionSourcesHaveNoNodesYet":
        MessageLookupByLibrary.simpleMessage("部分订阅源尚无节点"),
    "uiSourceAndLicense": MessageLookupByLibrary.simpleMessage("查看来源与授权"),
    "uiSources": MessageLookupByLibrary.simpleMessage("3 个订阅"),
    "uiSpeedTest": MessageLookupByLibrary.simpleMessage("网络测速"),
    "uiSpeedTestUnanswered": MessageLookupByLibrary.simpleMessage("内核没有响应测速请求"),
    "uiSpeedTrend": MessageLookupByLibrary.simpleMessage("速率趋势"),
    "uiStartRecording": MessageLookupByLibrary.simpleMessage("开始记录"),
    "uiStartTheServiceBeforeRecording": MessageLookupByLibrary.simpleMessage(
      "请先启动服务，再开始记录。",
    ),
    "uiStartsANewSessionDisplayBaselineHistoryAnd":
        MessageLookupByLibrary.simpleMessage("仅从当前时刻重新显示本次计数，历史与代理连接保持不变。"),
    "uiStatisticsAreUnavailableOrOnlyPartlyRecoveredPlease":
        MessageLookupByLibrary.simpleMessage("统计暂时不可用或仅恢复了部分记录，请重试。"),
    "uiStatisticsOptions": MessageLookupByLibrary.simpleMessage("统计选项"),
    "uiStatisticsUnavailableShowingSavedRecords":
        MessageLookupByLibrary.simpleMessage("统计暂时不可用，显示已有记录。"),
    "uiStatusUnknown": MessageLookupByLibrary.simpleMessage("状态未知"),
    "uiSuccessful": MessageLookupByLibrary.simpleMessage("成功"),
    "uiSupportAbout": MessageLookupByLibrary.simpleMessage("支持与关于"),
    "uiSwipeUpToHideDownToShow": MessageLookupByLibrary.simpleMessage(
      "上滑隐藏，下滑显示",
    ),
    "uiTerminalNodeUnknown": MessageLookupByLibrary.simpleMessage("末端节点未知"),
    "uiTestingLatency": MessageLookupByLibrary.simpleMessage("正在测试延迟"),
    "uiTextRecord": MessageLookupByLibrary.simpleMessage("文本记录"),
    "uiTheControllerReturnedAnInvalidDNSResponse":
        MessageLookupByLibrary.simpleMessage("控制器返回的 DNS 数据无法识别。"),
    "uiTheCoreCouldNotCompleteTheLookupCheck":
        MessageLookupByLibrary.simpleMessage("内核未能完成查询，请检查当前 DNS 配置后重试。"),
    "uiTheCoreIsUnavailableLookUpIPv4IPv6":
        MessageLookupByLibrary.simpleMessage(
          "当前没有可查询的内核服务。可以直接使用系统查询 IPv4 / IPv6 地址，或启动服务后查询内核结果。",
        ),
    "uiTheDNSServerFailedToResolveTheName":
        MessageLookupByLibrary.simpleMessage(
          "DNS 服务器解析失败（SERVFAIL）。可换一个服务器对比查询。",
        ),
    "uiTheDisplayLimitWasReachedChecksStillCovered":
        MessageLookupByLibrary.simpleMessage("结果已达到显示上限；检查仍覆盖整份配置。"),
    "uiTheLauncherDeclinedTheShortcutRequest":
        MessageLookupByLibrary.simpleMessage("桌面启动器未接受快捷方式请求"),
    "uiTheLocalControllerIsUnavailableOrItsActive":
        MessageLookupByLibrary.simpleMessage("当前本地控制器不可用，或尚无已生效的地址与鉴权信息。"),
    "uiTheLookupTimedOutRetryOrCheckThe": MessageLookupByLibrary.simpleMessage(
      "查询超时，可重试或检查当前 DNS 配置。",
    ),
    "uiTheOperationDidNotFinishCheckTheFile":
        MessageLookupByLibrary.simpleMessage("操作未完成，请检查文件或存储权限后重试。"),
    "uiTheRequestTimedOutRecordingStatusIsUnavailable":
        MessageLookupByLibrary.simpleMessage("读取超时，记录状态暂不可用，请重试。"),
    "uiTheResponseHasTheTCFlagAnswersMay": MessageLookupByLibrary.simpleMessage(
      "响应带有 TC 标志，答案可能不完整。",
    ),
    "uiTheSourceIsTheAggregateBaseSubscriptionThe":
        MessageLookupByLibrary.simpleMessage("原始版本来自聚合的基础订阅；完整聚合结果未知。"),
    "uiTheSystemCouldNotResolveThisAddressCheck":
        MessageLookupByLibrary.simpleMessage(
          "系统未能解析此地址。可检查网络，尝试另一种地址类型，或启动服务后比较内核与自定义 DNS。",
        ),
    "uiThisCoreDoesNotProvideTheDNSQuery": MessageLookupByLibrary.simpleMessage(
      "当前内核未提供 DNS 查询接口。",
    ),
    "uiThisCoreDoesNotSupportThisRecordType":
        MessageLookupByLibrary.simpleMessage("当前内核不支持此记录类型。"),
    "uiTimeNewestFirst": MessageLookupByLibrary.simpleMessage("时间：从新到旧"),
    "uiTimeOldestFirst": MessageLookupByLibrary.simpleMessage("时间：从旧到新"),
    "uiToolsResources": MessageLookupByLibrary.simpleMessage("工具与资源"),
    "uiTotal": MessageLookupByLibrary.simpleMessage("总量"),
    "uiTraffic": MessageLookupByLibrary.simpleMessage("流量"),
    "uiTrafficSettings": MessageLookupByLibrary.simpleMessage("流量设置"),
    "uiTrafficTrend": MessageLookupByLibrary.simpleMessage("流量趋势"),
    "uiTrafficTrendUseLeftAndRightArrowsTo":
        MessageLookupByLibrary.simpleMessage("流量趋势，可用左右方向键选择"),
    "uiTrayIcon": MessageLookupByLibrary.simpleMessage("托盘图标"),
    "uiType": MessageLookupByLibrary.simpleMessage("类型"),
    "uiUnableToLoadOptions": MessageLookupByLibrary.simpleMessage("读取选项失败"),
    "uiUnableToStartTheProbeCheckThatThe": MessageLookupByLibrary.simpleMessage(
      "无法开始检测，请确认服务已启动且网络正常",
    ),
    "uiUnassignedDateAllTime": MessageLookupByLibrary.simpleMessage(
      "未归属日期（累计）",
    ),
    "uiUnavailableCheckTheNetworkAndTapToRetry":
        MessageLookupByLibrary.simpleMessage("暂时无法读取。检查网络后点击重试。"),
    "uiUnidentifiedTrafficIsNotAssignedToOtherApps":
        MessageLookupByLibrary.simpleMessage("来源无法识别，未分摊给其他应用。"),
    "uiUnknownHelperError": MessageLookupByLibrary.simpleMessage("辅助服务发生未知错误"),
    "uiUnknownSource": MessageLookupByLibrary.simpleMessage("未知来源"),
    "uiUnlimitedTraffic": MessageLookupByLibrary.simpleMessage("不限流量"),
    "uiUnofficialQureStyleSVGSetByAaANDkkReference":
        MessageLookupByLibrary.simpleMessage(
          "Qure Style SVG · aaANDkk · 非官方整理；参考/重绘图标仅供学习交流，不作商业盈利。第三方素材遵循原许可。",
        ),
    "uiUnshaped": MessageLookupByLibrary.simpleMessage("不整形"),
    "uiUpdateTheCoreToAVersionThatSupports":
        MessageLookupByLibrary.simpleMessage("当前内核不支持查询记录，请更新到配套版本。"),
    "uiUpdating": MessageLookupByLibrary.simpleMessage("正在更新"),
    "uiUpstreamDNSNotProvided": MessageLookupByLibrary.simpleMessage(
      "上游 DNS：未提供",
    ),
    "uiUrlTestGroup": MessageLookupByLibrary.simpleMessage("自动延迟选择"),
    "uiUsageAnalysis": MessageLookupByLibrary.simpleMessage("流量使用分析"),
    "uiUseAutomaticMatch": MessageLookupByLibrary.simpleMessage("恢复自动匹配"),
    "uiUseGroup": m158,
    "uiUsePreset": MessageLookupByLibrary.simpleMessage("恢复预设"),
    "uiUseSystemAddressLookup": MessageLookupByLibrary.simpleMessage("用系统查询地址"),
    "uiUsesTheCoreDNSCacheAndPoliciesSee": MessageLookupByLibrary.simpleMessage(
      "使用当前内核 DNS 缓存与策略；Fake-IP 回答请查看查询记录。",
    ),
    "uiUsesTheLastDayOfShorterMonthsCalendar":
        MessageLookupByLibrary.simpleMessage("当月没有该日期时，取当月最后一天。自然月统计不变。"),
    "uiUsesThisResolverForOneLookupWithoutChanging":
        MessageLookupByLibrary.simpleMessage("仅本次查询使用指定服务器，不更改配置。需要内核服务运行。"),
    "uiValidationDoesNotGuaranteeRuntimeSuccessScriptsWere":
        MessageLookupByLibrary.simpleMessage("校验通过不等于运行成功。脚本未执行；请只恢复可信来源。"),
    "uiVerticalPosition": MessageLookupByLibrary.simpleMessage("垂直位置"),
    "uiViewBackup": MessageLookupByLibrary.simpleMessage("查看备份"),
    "uiViewBackups": MessageLookupByLibrary.simpleMessage("查看备份"),
    "uiWaitingForDNSRequests": MessageLookupByLibrary.simpleMessage(
      "等待 DNS 请求…",
    ),
    "uiWaitingForSamples": MessageLookupByLibrary.simpleMessage("等待采样"),
    "uiWakeLock": MessageLookupByLibrary.simpleMessage("保持唤醒"),
    "uiWarning": MessageLookupByLibrary.simpleMessage("警告"),
    "uiWarpActive": MessageLookupByLibrary.simpleMessage("WARP 已启用（warp=on）"),
    "uiWarpAnycastNode": MessageLookupByLibrary.simpleMessage("Anycast 节点"),
    "uiWarpDeviceReady": m159,
    "uiWarpEndpointDetails": m160,
    "uiWarpGuideCheck": MessageLookupByLibrary.simpleMessage(
      "• 连接检测：通过当前 WARP 出站请求 Cloudflare Trace 和 Google 测试地址，显示本次检测的 WARP 状态、出口 IP 和访问结果；不代表所有应用都已通过 WARP 联网。",
    ),
    "uiWarpGuideDirect": MessageLookupByLibrary.simpleMessage(
      "• 直连 WARP：当前网络直接连接 WARP，需要能够访问其 WireGuard UDP 端点。",
    ),
    "uiWarpGuideEndpoints": MessageLookupByLibrary.simpleMessage(
      "• 优选端点：选择可用的 WireGuard 端点并检测连接；低延迟不等于 WARP 握手或目标网站访问成功。",
    ),
    "uiWarpGuideOverProxy": MessageLookupByLibrary.simpleMessage(
      "• 通过代理路由 WARP：先连接所选代理，再接入 WARP；前置代理需要支持 UDP 转发。此路径使用 WARP 出口，网站验证和地区限制仍由目标网站决定。",
    ),
    "uiWarpGuideProxyOver": MessageLookupByLibrary.simpleMessage(
      "• 通过 WARP 路由代理：先连接 WARP，再连接代理节点；最终出口仍是代理节点。此模式作用于未设置前置的普通节点，保留已有链路；能否连接取决于当前网络和节点。",
    ),
    "uiWarpHandshakeCompatibility": MessageLookupByLibrary.simpleMessage(
      "握手兼容",
    ),
    "uiWarpHandshakeCompatibilityHint": MessageLookupByLibrary.simpleMessage(
      "可能改善部分网络的握手超时。",
    ),
    "uiWarpLicensePrompt": MessageLookupByLibrary.simpleMessage(
      "输入您的 WARP+ 许可证密钥。",
    ),
    "uiWarpPlusActive": m161,
    "uiWarpRuleExample": m162,
    "uiWarpRulesConfigured": m163,
    "uiWarpRulesSaved": m164,
    "uiWarpScanningEndpoints": m165,
    "uiWarpSelectedEntry": m166,
    "uiWeek": MessageLookupByLibrary.simpleMessage("周"),
    "uiWidenTheWindowToExpandNavigation": MessageLookupByLibrary.simpleMessage(
      "窗口加宽后可展开导航",
    ),
    "uiWidgetSize": MessageLookupByLibrary.simpleMessage("组件尺寸"),
    "uiZoneInformation": MessageLookupByLibrary.simpleMessage("区域信息"),
    "uiZoom": MessageLookupByLibrary.simpleMessage("缩放"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "无法更新当前配置文件",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("未授权"),
    "undo": MessageLookupByLibrary.simpleMessage("撤销"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("统一延迟"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage("去除握手解析等额外延迟"),
    "unknown": MessageLookupByLibrary.simpleMessage("未知"),
    "unlocked": MessageLookupByLibrary.simpleMessage("已完成"),
    "unnamed": MessageLookupByLibrary.simpleMessage("未命名"),
    "unnamedNode": MessageLookupByLibrary.simpleMessage("未命名节点"),
    "unpin": MessageLookupByLibrary.simpleMessage("取消置顶"),
    "upLabel": MessageLookupByLibrary.simpleMessage("上行"),
    "update": MessageLookupByLibrary.simpleMessage("更新"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage("更新包下载失败"),
    "updateTime": MessageLookupByLibrary.simpleMessage("更新时间"),
    "upload": MessageLookupByLibrary.simpleMessage("上传"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("通过 URL 获取配置文件"),
    "urlTip": m167,
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage("使用全局脚本覆写"),
    "useHosts": MessageLookupByLibrary.simpleMessage("使用Hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("使用系统 Hosts"),
    "userAuth": MessageLookupByLibrary.simpleMessage("用户验证"),
    "username": MessageLookupByLibrary.simpleMessage("用户名"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "用户名不能包含冒号",
    ),
    "usernameOptional": MessageLookupByLibrary.simpleMessage("用户名 (可选)"),
    "value": MessageLookupByLibrary.simpleMessage("值"),
    "viaDirect": MessageLookupByLibrary.simpleMessage("直连"),
    "viaProxy": MessageLookupByLibrary.simpleMessage("经代理"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("活力"),
    "view": MessageLookupByLibrary.simpleMessage("查看"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage("查看详细 IP 数据"),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("修改VPN相关设置"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "通过 VpnService 自动路由系统流量",
    ),
    "vpnSystemProxyConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "非桌面端通常不推荐使用 HTTP 代理，此功能仅建议您在必要且熟悉的情况下开启",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "为 VpnService 附加 HTTP 代理",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage("重启 VPN 后生效"),
    "wakelock": MessageLookupByLibrary.simpleMessage("亮屏锁"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "本功能不需要任何特殊权限，因为它仅启用屏幕唤醒锁，而不是任何 CPU 唤醒锁，应用会在后台保持必要的活跃，且屏幕不会自动熄灭，这在一些场景下会很有用",
    ),
    "warpCopied": m168,
    "warpDedicatedGroup": MessageLookupByLibrary.simpleMessage("创建专属 WARP 组"),
    "warpDedicatedGroupHint": MessageLookupByLibrary.simpleMessage(
      "关闭后，指向该组的 WARP 分流规则将使用 WARP 节点。",
    ),
    "warpDiagOk": m169,
    "warpDialerSet": m170,
    "warpEdgeNode": m171,
    "warpFastestChosen": m172,
    "warpIpChosen": m173,
    "warpModeAll": MessageLookupByLibrary.simpleMessage("全局接管模式"),
    "warpModeAllDesc": MessageLookupByLibrary.simpleMessage(
      "所有代理出站流量全部经过 WARP 进行二次封装，隐藏真实机场落地 IP",
    ),
    "warpModeCustom": MessageLookupByLibrary.simpleMessage("自定义规则分流"),
    "warpModeCustomDesc": MessageLookupByLibrary.simpleMessage(
      "根据指定域名或 IP 规则决定是否通过 WARP 出口",
    ),
    "warpModeSmart": MessageLookupByLibrary.simpleMessage("智能防送中与 AI 解锁 (推荐)"),
    "warpModeSmartDesc": MessageLookupByLibrary.simpleMessage(
      "针对 Google、OpenAI、Claude、Gemini 等平台套 WARP 出口，其余保持机场原生高速",
    ),
    "warpModeTitle": MessageLookupByLibrary.simpleMessage(
      "分流工作模式 (Routing Mode)",
    ),
    "warpNoSignature": m174,
    "warpRegion": m175,
    "warpRouteProxyOverWarp": MessageLookupByLibrary.simpleMessage(
      "通过 WARP 路由代理",
    ),
    "warpRouteProxyOverWarpDesc": MessageLookupByLibrary.simpleMessage(
      "通过 WARP 路由代理 (WARP 作为前置跳板连通被封锁的节点)",
    ),
    "warpRouteWarpOverProxy": MessageLookupByLibrary.simpleMessage(
      "通过代理路由 WARP",
    ),
    "warpRouteWarpOverProxyDesc": MessageLookupByLibrary.simpleMessage(
      "通过代理路由 WARP (推荐: 机场套 WARP 出口，防送中、解锁流媒体与 AI)",
    ),
    "warpStr0": MessageLookupByLibrary.simpleMessage("0 (默认 2408)"),
    "warpStr1": MessageLookupByLibrary.simpleMessage("1280 (推荐，UDP代理最优)"),
    "warpStr10": MessageLookupByLibrary.simpleMessage("MTU 已设为 1420 (标准)"),
    "warpStr100": MessageLookupByLibrary.simpleMessage("通过 WARP 路由代理"),
    "warpStr101": MessageLookupByLibrary.simpleMessage("通过代理路由 WARP"),
    "warpStr102": MessageLookupByLibrary.simpleMessage("重新生成密钥"),
    "warpStr103": MessageLookupByLibrary.simpleMessage("重置"),
    "warpStr104": MessageLookupByLibrary.simpleMessage("重置为默认配置"),
    "warpStr105": MessageLookupByLibrary.simpleMessage("🎉 WARP+ 许可证激活成功！"),
    "warpStr106": MessageLookupByLibrary.simpleMessage("🎉 官方设备与密钥生成成功！"),
    "warpStr107": MessageLookupByLibrary.simpleMessage("👑 WARP+ 极速会员设备"),
    "warpStr108": MessageLookupByLibrary.simpleMessage("💡 使用场景与路由模式原理"),
    "warpStr109": MessageLookupByLibrary.simpleMessage("🛡️ 原生搜索 (极佳)"),
    "warpStr11": MessageLookupByLibrary.simpleMessage("WARP 凭据与高级详情"),
    "warpStr110": MessageLookupByLibrary.simpleMessage("🟢 官方免费设备"),
    "warpStr111": MessageLookupByLibrary.simpleMessage("🟢 畅通无阻"),
    "warpStr12": MessageLookupByLibrary.simpleMessage("WARP 已重置为初始默认配置"),
    "warpStr13": MessageLookupByLibrary.simpleMessage("WARP 路由模式"),
    "warpStr14": MessageLookupByLibrary.simpleMessage(
      "WARP+ 极速加速激活 (warp=plus)",
    ),
    "warpStr15": MessageLookupByLibrary.simpleMessage("WireGuard 密钥信息"),
    "warpStr16": MessageLookupByLibrary.simpleMessage("auto (默认)"),
    "warpStr17": MessageLookupByLibrary.simpleMessage("auto 或例如 162.159.193.1"),
    "warpStr18": MessageLookupByLibrary.simpleMessage("⚠️ 可能送中"),
    "warpStr19": MessageLookupByLibrary.simpleMessage("一键检测 WARP 真实状态"),
    "warpStr2": MessageLookupByLibrary.simpleMessage("1360 (适中)"),
    "warpStr20": MessageLookupByLibrary.simpleMessage("⚡ 跟随后台主选择 (推荐)"),
    "warpStr21": MessageLookupByLibrary.simpleMessage("⚡ 跟随后台主选择 (自动匹配当前机场节点)"),
    "warpStr22": MessageLookupByLibrary.simpleMessage("⚪ 本地密钥对"),
    "warpStr23": MessageLookupByLibrary.simpleMessage("✈️ WARP跳板"),
    "warpStr24": MessageLookupByLibrary.simpleMessage("一键优选"),
    "warpStr25": MessageLookupByLibrary.simpleMessage(
      "一键生成 X25519 密钥对并向 Cloudflare 注册设备",
    ),
    "warpStr26": MessageLookupByLibrary.simpleMessage("一键诊断检测"),
    "warpStr27": MessageLookupByLibrary.simpleMessage("与切换卡片相同的界面，可看到实时延迟"),
    "warpStr28": MessageLookupByLibrary.simpleMessage("从节点列表选择…"),
    "warpStr29": MessageLookupByLibrary.simpleMessage("优选 IP"),
    "warpStr3": MessageLookupByLibrary.simpleMessage("1420 (标准)"),
    "warpStr30": MessageLookupByLibrary.simpleMessage("优选 IP / 域名"),
    "warpStr31": MessageLookupByLibrary.simpleMessage("优选 IP 已保存"),
    "warpStr32": MessageLookupByLibrary.simpleMessage("优选 IP 已重置为 auto"),
    "warpStr33": MessageLookupByLibrary.simpleMessage("优选 IP 扫描"),
    "warpStr34": MessageLookupByLibrary.simpleMessage(
      "优选 IP 改变的是「入口地址」，影响速度与稳定性；",
    ),
    "warpStr35": MessageLookupByLibrary.simpleMessage("使用指南与原理解释"),
    "warpStr36": MessageLookupByLibrary.simpleMessage("使用最快"),
    "warpStr37": MessageLookupByLibrary.simpleMessage("保存"),
    "warpStr38": MessageLookupByLibrary.simpleMessage("关闭"),
    "warpStr39": MessageLookupByLibrary.simpleMessage(
      "出口 IP 由 Cloudflare 就近调度决定，不会因此变化。",
    ),
    "warpStr4": MessageLookupByLibrary.simpleMessage("AI 与流媒体解锁"),
    "warpStr40": MessageLookupByLibrary.simpleMessage("出口真实 IP"),
    "warpStr41": MessageLookupByLibrary.simpleMessage("前置跳板代理 (Dialer-Proxy)"),
    "warpStr42": MessageLookupByLibrary.simpleMessage("取消"),
    "warpStr43": MessageLookupByLibrary.simpleMessage("启用 WARP"),
    "warpStr44": MessageLookupByLibrary.simpleMessage("客户端公钥 (PublicKey)"),
    "warpStr45": MessageLookupByLibrary.simpleMessage("客户端私钥 (PrivateKey)"),
    "warpStr46": MessageLookupByLibrary.simpleMessage("客户端预留字段 (Reserved)"),
    "warpStr47": MessageLookupByLibrary.simpleMessage("尚未添加规则 —— 此模式下规则为空则不分流"),
    "warpStr48": MessageLookupByLibrary.simpleMessage("尚未进行真实有效性检测"),
    "warpStr49": MessageLookupByLibrary.simpleMessage("已保存密钥，将在下次握手或注册时生效"),
    "warpStr5": MessageLookupByLibrary.simpleMessage("Cloudflare 对端公钥"),
    "warpStr50": MessageLookupByLibrary.simpleMessage("已关闭 WARP"),
    "warpStr51": MessageLookupByLibrary.simpleMessage("已启用 Cloudflare WARP"),
    "warpStr52": MessageLookupByLibrary.simpleMessage("已开启 WARP"),
    "warpStr53": MessageLookupByLibrary.simpleMessage("已清除许可证密钥"),
    "warpStr54": MessageLookupByLibrary.simpleMessage("已设为跟随后台主选择"),
    "warpStr55": MessageLookupByLibrary.simpleMessage("已重新生成 Curve25519 密钥对"),
    "warpStr56": MessageLookupByLibrary.simpleMessage("已重置为默认「通过代理路由 WARP」"),
    "warpStr57": MessageLookupByLibrary.simpleMessage(
      "当前为「通过 WARP 路由代理」模式：所有机场代理节点均自动级联经由 WARP 隧道出境连接，能有效拯救被 GFW 阻断的节点，无需额外选择前置跳板。",
    ),
    "warpStr58": MessageLookupByLibrary.simpleMessage("待检测"),
    "warpStr59": MessageLookupByLibrary.simpleMessage("想拿到最干净的数值，可先关闭代理再扫描。"),
    "warpStr6": MessageLookupByLibrary.simpleMessage("DIRECT (直连 Cloudflare)"),
    "warpStr60": MessageLookupByLibrary.simpleMessage("提示：开启代理时测得的延迟包含隧道开销。"),
    "warpStr61": MessageLookupByLibrary.simpleMessage("未启用"),
    "warpStr62": MessageLookupByLibrary.simpleMessage("未设置"),
    "warpStr63": MessageLookupByLibrary.simpleMessage("机场代理节点"),
    "warpStr64": MessageLookupByLibrary.simpleMessage("查看完整 WireGuard 密钥"),
    "warpStr65": MessageLookupByLibrary.simpleMessage("检测中..."),
    "warpStr66": MessageLookupByLibrary.simpleMessage(
      "正在向 Cloudflare 官方注册设备并生成密钥...",
    ),
    "warpStr67": MessageLookupByLibrary.simpleMessage("正在深度诊断..."),
    "warpStr68": MessageLookupByLibrary.simpleMessage(
      "正在生成 X25519 密钥并向 Cloudflare 注册设备...",
    ),
    "warpStr69": MessageLookupByLibrary.simpleMessage("正在通过官方接口绑定密钥..."),
    "warpStr7": MessageLookupByLibrary.simpleMessage("Google 防送中评定"),
    "warpStr70": MessageLookupByLibrary.simpleMessage(
      "没有探测到可用节点。请检查网络，或关闭代理后重试。",
    ),
    "warpStr71": MessageLookupByLibrary.simpleMessage(
      "先经 WARP 连接代理，最终出口仍是代理节点",
    ),
    "warpStr72": MessageLookupByLibrary.simpleMessage(
      "先经支持 UDP 转发的代理，再通过 WARP 访问目标",
    ),
    "warpStr73": MessageLookupByLibrary.simpleMessage("激活绑定"),
    "warpStr74": MessageLookupByLibrary.simpleMessage("点击开启 WARP 功能"),
    "warpStr75": MessageLookupByLibrary.simpleMessage("生成 WARP 配置"),
    "warpStr76": MessageLookupByLibrary.simpleMessage("生成完成（已载入内置合法密钥对）"),
    "warpStr77": MessageLookupByLibrary.simpleMessage("直连或普通代理 (warp=off)"),
    "warpStr78": MessageLookupByLibrary.simpleMessage("确定"),
    "warpStr79": MessageLookupByLibrary.simpleMessage("端口"),
    "warpStr8": MessageLookupByLibrary.simpleMessage("MTU 已设为 1280 (推荐)"),
    "warpStr80": MessageLookupByLibrary.simpleMessage("端口 (Port)"),
    "warpStr81": MessageLookupByLibrary.simpleMessage("端口号"),
    "warpStr82": MessageLookupByLibrary.simpleMessage("端口已更新"),
    "warpStr83": MessageLookupByLibrary.simpleMessage("端口已重置为 0 (默认 2408)"),
    "warpStr84": MessageLookupByLibrary.simpleMessage("策略组"),
    "warpStr85": MessageLookupByLibrary.simpleMessage("绑定 WARP+ 许可证密钥"),
    "warpStr86": MessageLookupByLibrary.simpleMessage("自动匹配您在控制面板中选中的当前机场节点"),
    "warpStr87": MessageLookupByLibrary.simpleMessage("自定义规则"),
    "warpStr88": MessageLookupByLibrary.simpleMessage("虚拟 IPv4"),
    "warpStr89": MessageLookupByLibrary.simpleMessage("虚拟 IPv6"),
    "warpStr9": MessageLookupByLibrary.simpleMessage("MTU 已设为 1360"),
    "warpStr90": MessageLookupByLibrary.simpleMessage("规避验证码/区域锁定"),
    "warpStr91": MessageLookupByLibrary.simpleMessage("解绑"),
    "warpStr92": MessageLookupByLibrary.simpleMessage("许可证密钥"),
    "warpStr93": MessageLookupByLibrary.simpleMessage(
      "设置 WireGuard 端口（0 为默认 2408 端口）：",
    ),
    "warpStr94": MessageLookupByLibrary.simpleMessage(
      "设置连接 Cloudflare WARP 的优选 IP，输入 auto 则自动使用官方最优 IP：",
    ),
    "warpStr95": MessageLookupByLibrary.simpleMessage("跟随跳板"),
    "warpStr96": MessageLookupByLibrary.simpleMessage("边缘机房 (Colo)"),
    "warpStr97": MessageLookupByLibrary.simpleMessage("连接未完成或检测超时"),
    "warpStr98": MessageLookupByLibrary.simpleMessage("选择 WARP 前置跳板"),
    "warpStr99": MessageLookupByLibrary.simpleMessage("选择 WireGuard MTU"),
    "warpSwitchedTo": m176,
    "warpUnknownColo": MessageLookupByLibrary.simpleMessage("未知边缘节点"),
    "wave": MessageLookupByLibrary.simpleMessage("波浪起伏"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage("WebDAV 配置"),
    "whitelist": MessageLookupByLibrary.simpleMessage("白名单"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("白名单模式"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("写入系统"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage("需要管理员权限"),
    "wrongBackupPassword": MessageLookupByLibrary.simpleMessage("密码错误或备份已被篡改"),
    "years": m177,
  };
}
