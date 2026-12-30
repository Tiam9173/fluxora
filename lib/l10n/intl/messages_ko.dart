// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ko locale. All the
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
  String get localeName => 'ko';

  static String m0(role) => "${role} 후보 추가";

  static String m1(role) => "${role} 예비 후보 추가";

  static String m2(added, removed) => "그룹 +${added} / -${removed}";

  static String m3(count) => "그룹 변경: ${count}";

  static String m4(added, removed) => "노드 +${added} / -${removed}";

  static String m5(count) => "노드 구성 변경: ${count}";

  static String m6(nodes, groups, members, rules) =>
      "순서 변경: 노드 ${nodes}, 그룹 ${groups}, 구성원 ${members}, 규칙 ${rules}";

  static String m7(added, removed) => "규칙 +${added} / -${removed}";

  static String m8(count) => "그룹 참조 ${count}개 삭제";

  static String m9(count) => "규칙 ${count}개 삭제";

  static String m10(from, to) => "${from} → ${to}";

  static String m11(date) => "${date}에 업데이트됨";

  static String m12(alias) => "${alias} 자동 선택";

  static String m13(alias) => "${alias} 노드";

  static String m14(count) => "재정의 스크립트가 ${count}개 노드를 인식합니다";

  static String m15(count) => "규칙 공급자 ${count}개 건너뜀";

  static String m16(names) =>
      "삭제하기 전에 다음 통합에서 이 구독을 제거하거나 기본 구독을 변경하세요: ${names}";

  static String m17(nodes, groups, rules) =>
      "${nodes} 노드 · ${groups} 그룹 · ${rules} 규칙";

  static String m18(completed, total) => "검사 중 (${completed}/${total})...";

  static String m19(count) => "노드 ${count}개를 가져왔습니다";

  static String m20(hop) => "🔗 다이얼러: ${hop}";

  static String m21(name) => "다이얼러: ${name}";

  static String m22(index) => "중계 노드 ${index}";

  static String m23(server, port) => "주거용 IP ${server}:${port}";

  static String m24(count) =>
      "검색과 필터는 보관된 세부 정보 ${count}개에만 적용됩니다. 요약 합계에는 이 목록 밖의 변경도 포함됩니다.";

  static String m25(name) => "이전 이름: ${name}";

  static String m26(count) => "동기화 완료: 구독 ${count}개 변경됨";

  static String m27(before, after) => "비교한 노드: ${before} → ${after}";

  static String m28(count) => "세부 정보는 최대 ${count}개입니다. 합계에는 비교한 모든 노드가 포함됩니다.";

  static String m29(count) => "유효하지 않은 노드 ${count}개를 정리했습니다";

  static String m30(name) => "노드 \"${name}\"을(를) 삭제하시겠습니까?";

  static String m31(error) => "그룹 생성 실패: ${error}";

  static String m32(name) => "빈 그룹 \"${name}\"이(가) 생성되었습니다. 노드를 추가하세요";

  static String m33(count) => "${Intl.plural(count, other: '일')}";

  static String m34(label) => "선택한 ${label} 항목들을 삭제하시겠습니까?";

  static String m35(label) => "선택한 ${label} 항목을 삭제하시겠습니까?";

  static String m36(field) =>
      "DNS 설정의 ${field}이(가) 잘못되었습니다. YAML 구조, 필드 이름 및 값 유형을 확인하세요.";

  static String m37(feature) =>
      "${feature} 설정 복원이 완료되지 않았습니다. 서비스를 중지한 후 다시 시도하세요.";

  static String m38(feature) => "${feature} 설정을 적용하지 못했습니다. 이전 설정으로 복원했습니다.";

  static String m39(feature) => "${feature} 설정을 저장하지 못했습니다. 변경 사항이 적용되지 않았습니다.";

  static String m40(details) => "연결 실패: ${details}";

  static String m41(node) => "노드 ${node}의 최근 이벤트에서 실패율이 60%를 넘습니다.";

  static String m42(result) =>
      "${result} 직접 연결 검사는 상위 체인의 동작을 확인하지 않습니다. 서비스를 시작한 후 선택한 노드를 검사하세요.";

  static String m43(node) => "입구 노드 ${node}을(를) 사용할 수 없습니다. 다시 선택하세요.";

  static String m44(hop) => "먼저 ${hop}번 홉의 연결을 복구하세요.";

  static String m45(details) => "Google 연결 검사 실패: ${details}";

  static String m46(name) => "정책 그룹 ${name}에 정적 제외 필터가 있습니다. 입구 그룹으로 사용하세요.";

  static String m47(details, hop) =>
      "${hop}번 홉 실패(${details})로 이후 체인을 연결할 수 없습니다.";

  static String m48(role) => "${role}의 노드를 선택하세요.";

  static String m49(hop, node) =>
      "${hop}번 홉에 시스템 예약 이름 또는 체인 그룹 이름을 사용할 수 없습니다: ${node}";

  static String m50(hop, node) =>
      "${hop}번 홉 노드 ${node}이(가) 사용 가능한 프록시 목록에 없습니다.";

  static String m51(first, node, second) =>
      "${first}번과 ${second}번 홉에 같은 노드를 사용할 수 없습니다: ${node}";

  static String m52(node, role) => "오류가 ${role}와(과) 높은 상관관계를 보입니다: ${node}";

  static String m53(details) =>
      "체인 전송은 정상이지만 공인 IP 서비스 시간이 초과되었거나 사용할 수 없습니다: ${details}";

  static String m54(entry, exit) => "출구 노드 ${exit}의 입구 노드 ${entry}이(가) 없습니다.";

  static String m55(name) => "생성된 이름이 기존 설정과 충돌합니다: ${name}";

  static String m56(node) => "노드 ${node} 연결 또는 인증에 실패했습니다.";

  static String m57(node) => "노드 ${node} 연결 또는 핸드셰이크에 실패했습니다.";

  static String m58(name) => "프록시 노드를 찾을 수 없습니다: ${name}";

  static String m59(node) => "노드 ${node} 연결 시간이 초과되었습니다.";

  static String m60(details) => "검사 실패: ${details}";

  static String m61(details) => "체인 토폴로지가 잘못되었습니다: ${details}";

  static String m62(node, role) =>
      "${role} 노드 ${node}이(가) 현재 프로필에 없습니다. 다시 선택하세요.";

  static String m63(name) => "프록시 제공자를 찾을 수 없습니다: ${name}";

  static String m64(details) => "프록시 체인에 순환 종속성이 있습니다: ${details}";

  static String m65(attempt, total) => "검사 중 (${attempt}/${total})…";

  static String m66(attempts) => "${attempts}회 시도 후 검사에 실패했습니다.";

  static String m67(attempt, seconds, total) =>
      "네트워크가 불안정합니다. ${seconds}초 후 재시도 (${attempt}/${total})…";

  static String m68(targets) =>
      "일부 대상 접근이 제한됩니다(${targets}). 기본 연결은 정상입니다. 필요에 따라 사용 가능한 서비스를 선택하세요.";

  static String m69(hop) => "상위 ${hop}번 홉이 실패하여 이 홉을 연결할 수 없습니다.";

  static String m70(details) => "WARP 검사 실패: ${details}";

  static String m71(node) => "WARP 입구 노드 ${node}이(가) 없거나 순환을 만듭니다.";

  static String m72(status) => "Cloudflare 등록 실패 (HTTP ${status}).";

  static String m73(label) => "${label} 항목은 비워둘 수 없습니다";

  static String m74(label) => "${label} 항목이 이미 존재합니다";

  static String m75(reason) => "장애 조치 실패: ${reason}";

  static String m76(node) => "장애 조치 성공, [${node}]로 원활하게 전환했습니다";

  static String m77(count) => "${Intl.plural(count, other: '시간')}";

  static String m78(count) => "랜딩 프록시 노드 ${count}개를 가져왔습니다";

  static String m79(helperServiceName) =>
      "이전 버전의 Fluxora 도우미 서비스가 사용자가 쓸 수 있는 폴더에 등록되어 있습니다. 안전하지 않은 구성이므로 덮어쓰지 않습니다.\n\n변경된 내용은 없습니다. 복구하려면 관리자 권한 명령 프롬프트에서 다음 명령을 실행한 후 다시 설치하세요:\n\n    sc stop ${helperServiceName}\n    sc delete ${helperServiceName}\n\n기존 서비스 실행 파일:";

  static String m80(displayName) => "실행 중인 ${displayName} 종료 중…";

  static String m81(count) => "${count}";

  static String m82(count) => "프로필 ${count}개";

  static String m83(count) => "${Intl.plural(count, other: '분')}";

  static String m84(count) => "${Intl.plural(count, other: '개월')}";

  static String m85(name) => "노드를 추가했습니다: ${name}";

  static String m86(count) => "마지막 테스트에 실패한 노드 ${count}개를 삭제합니다";

  static String m87(name) => "노드를 삭제했습니다: ${name}";

  static String m88(count) => "노드 ${count}개 삭제됨";

  static String m89(name) => "${name} 편집";

  static String m90(count) => "중복 노드 ${count}개 삭제";

  static String m91(count) => "중복 ${count}개 그룹 발견";

  static String m92(name) => "노드 관리 · ${name}";

  static String m93(proto) => "예: 홍콩 01 - ${proto}";

  static String m94(done, total) => "테스트 중 ${done}/${total}";

  static String m95(label) => "${label} 항목이 없습니다";

  static String m96(label) => "${label} 항목은 숫자여야 합니다";

  static String m97(from, to) =>
      "포트 ${from}이(가) 사용 중이라 이번 세션에서는 ${to}을(를) 사용합니다";

  static String m98(label) => "${label} 항목은 1024~49151 사이여야 합니다 (0은 비활성화)";

  static String m99(name) => "사전 프록시 및 랜딩 프록시 · ${name}";

  static String m100(statusCode) =>
      "프로필 가져오기에 실패했습니다. 네트워크 상태를 확인하거나 구독 링크를 재설정해 보세요 ( HTTP 오류 코드: ${statusCode} )";

  static String m101(count) => "${Intl.plural(count, other: '${count}일 전')}";

  static String m102(count) => "${Intl.plural(count, other: '${count}시간 전')}";

  static String m103(count) => "${Intl.plural(count, other: '${count}분 전')}";

  static String m104(count) => "${Intl.plural(count, other: '${count}개월 전')}";

  static String m105(count) => "${Intl.plural(count, other: '${count}년 전')}";

  static String m106(count) => "${count}개 선택됨";

  static String m107(error) => "검사 실패: ${error}";

  static String m108(name) => "사용 중: ${name}";

  static String m109(count) => "구독 ${count}개를 업데이트했습니다";

  static String m110(index) => "구독 ${index}";

  static String m111(completed, total) => "완료 ${completed} / ${total}";

  static String m112(total, success, failed, skipped) =>
      "요청 ${total} · 업데이트 ${success} · 실패 ${failed} · 건너뜀 ${skipped}";

  static String m113(value0) => "답변 ${value0}개";

  static String m114(value0) =>
      "${value0}\n앱의 쿼리는 대체 DNS 없이 이 제공자를 사용합니다. 제공자 주소를 확인할 때만 네트워크 DNS를 사용합니다. 프로필, 스크립트 및 WARP의 다른 DNS 설정은 일시 중단되며 기존 설정은 보존됩니다. LAN 이름을 해석하지 못할 수 있습니다. 여기서는 시스템의 DoT 검증 여부를 확인하지 않습니다.";

  static String m115(number) => "앱 ${number}";

  static String m116(value0) => "캐시 ${value0}";

  static String m117(name, source) => "${name} (소스: ${source})";

  static String m118(average, best) =>
      "응답 지연: 최저 ${best} ms · 평균 ${average} ms";

  static String m119(count, names) => "감지한 노드: ${count} · ${names}";

  static String m120(name, role) =>
      "${role} (${name}) 검사에 실패했습니다. 이 구간을 사용할 수 없습니다.";

  static String m121(action) => "아래의 “${action}”을 눌러 상태 검사를 시작하세요.";

  static String m122(value0) => "변경 사항 ${value0}개";

  static String m123(path) => "이 노드 또는 그룹 이름은 ${path}에 이미 정의되어 있습니다.";

  static String m124(column, line) => "${line}행, ${column}열";

  static String m125(count, outcome) => "${outcome} · 발견 항목: ${count}";

  static String m126(value0) => "일부만 표시됩니다. 전체 변경 사항은 ${value0}개입니다.";

  static String m127(feature) => "${feature} 식별자가 잘못되었거나 중복되었습니다.";

  static String m128(item, limit) => "${item}이(가) ${limit} 제한을 초과합니다.";

  static String m129(limit) => "백업이 ${limit} 제한을 초과합니다.";

  static String m130(feature) => "${feature} 메타데이터가 올바르지 않습니다.";

  static String m131(milliseconds) => "코어가 ${milliseconds}ms 안에 준비되지 않았습니다.";

  static String m132(details, operation) =>
      "WebDAV ${operation} 실패: ${details}";

  static String m133(attempts) => "${attempts}번 시도한 후에도 서버에서 새 백업을 확인할 수 없습니다.";

  static String m134(coreName, appName) =>
      "${coreName}을(를) 승인할 수 없습니다. macOS가 앱을 차단한 경우 다음 명령을 실행하세요: xattr -dr com.apple.quarantine /Applications/${appName}.app";

  static String m135(resources, settings) =>
      "MRS 규칙이 캐시되지 않았습니다. 인터넷에 연결하여 ${settings} > ${resources}에서 MRS를 다운로드한 후 다시 시도하세요.";

  static String m136(value0) => "노드 제외 시 그룹 ${value0}이 비게 됩니다. 일치 범위를 줄이세요.";

  static String m137(value0) =>
      "이 기기의 Fluxora 프록시 사용량이 알림 한도의 ${value0}%에 도달했습니다.";

  static String m138(value0) =>
      "아이콘 모음을 읽지 못했습니다. 저장된 데이터는 변경되지 않았습니다: ${value0}";

  static String m139(value) => "${value} ms";

  static String m140(value0) => "차이점 더 보기 (${value0})";

  static String m141(value0) => "문제가 ${value0}개 더 있습니다.";

  static String m142(value0) => "프로필 더 보기 (${value0})";

  static String m143(value0) => "네트워크 복구 실패: ${value0}";

  static String m144(value0) => "노드 · 0${value0}";

  static String m145(value0) => "관측된 최종 노드: ${value0}";

  static String m146(value0) => "패딩 ${value0}바이트";

  static String m147(value0) => "사전 검사 알림 ${value0}개";

  static String m148(value0) => "프로세스 우선순위를 변경할 수 없습니다: ${value0}";

  static String m149(value0, value1) => "프로필 ${value0}개 · 스크립트 ${value1}개";

  static String m150(value0) =>
      "여러 제공자에 [${value0}]이 있습니다. 별도 그룹이나 노드 접두사를 사용하세요.";

  static String m151(value0) => "선택한 노드에 순환 종속성이 있습니다: ${value0}";

  static String m152(value0) => "노드 [${value0}]이 구독에 없습니다. 다시 선택하세요.";

  static String m153(reason) => "시작할 수 없습니다: ${reason}";

  static String m154(value0) => "레코드 ${value0}개 찾음";

  static String m155(name) => "스크립트 \"${name}\"에 저장된 내용이 없습니다.";

  static String m156(value0) => "스크립트 앞부분: ${value0}";

  static String m157(value0) => "더 보기(${value0})";

  static String m158(value0) => "그룹 ${value0} 사용";

  static String m159(id) => "기기 준비 완료 (ID: ${id}). 눌러서 다시 생성하세요.";

  static String m160(endpoint, mtu, reserved) =>
      "엔드포인트: ${endpoint} · MTU: ${mtu} · Reserved: ${reserved}";

  static String m161(license) => "👑 WARP+ (활성화됨): ${license}";

  static String m162(rule) => "한 줄에 완전한 Clash 규칙 하나를 입력하세요. 예:\n${rule}";

  static String m163(count) => "설정된 규칙: ${count}";

  static String m164(count) => "사용자 지정 규칙 저장됨: ${count}";

  static String m165(done, total) => "Cloudflare 엔드포인트 검사 중… ${done}/${total}";

  static String m166(node) => "✈️ 선택한 진입 노드: ${node}";

  static String m167(label) => "${label} 항목은 올바른 URL이어야 합니다";

  static String m168(label) => "${label}을(를) 복사했습니다";

  static String m169(colo, ip) =>
      "🎉 진단 성공! WARP가 적용되었습니다 (거점: ${colo}, 출구: ${ip})";

  static String m170(name) => "다이얼러를 ${name}(으)로 설정했습니다";

  static String m171(code) => "엣지 노드 ${code}";

  static String m172(ip) => "가장 빠른 노드 ${ip}을(를) 사용합니다";

  static String m173(ip) => "${ip}을(를) 사용합니다";

  static String m174(ip) =>
      "참고: 출구 ${ip}에 연결되었지만 WARP 서명이 없습니다. 다이얼러 설정을 확인하세요";

  static String m175(loc) => "지역: ${loc}";

  static String m176(label) => "${label}(으)로 전환했습니다";

  static String m177(count) => "${Intl.plural(count, other: '년')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("정보"),
    "accessControl": MessageLookupByLibrary.simpleMessage("액세스 제어"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "선택한 앱만 VPN을 통해 연결",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage(
      "앱 블랙리스트/화이트리스트 설정",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "선택한 앱은 VPN 연결에서 제외",
    ),
    "account": MessageLookupByLibrary.simpleMessage("계정"),
    "action": MessageLookupByLibrary.simpleMessage("작업"),
    "action_mode": MessageLookupByLibrary.simpleMessage("모드 전환"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("시스템 프록시"),
    "action_start": MessageLookupByLibrary.simpleMessage("시작 / 정지"),
    "action_tun": MessageLookupByLibrary.simpleMessage("가상 어댑터 (TUN)"),
    "action_view": MessageLookupByLibrary.simpleMessage("표시 / 숨기기"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("Goroutines"),
    "add": MessageLookupByLibrary.simpleMessage("추가"),
    "addLandingProxy": MessageLookupByLibrary.simpleMessage("랜딩 프록시 추가"),
    "addProfile": MessageLookupByLibrary.simpleMessage("프로필 추가"),
    "addRoleCandidate": m0,
    "addRoleFallbackCandidate": m1,
    "addRule": MessageLookupByLibrary.simpleMessage("규칙 추가"),
    "addTunnel": MessageLookupByLibrary.simpleMessage("포워딩 추가"),
    "addUser": MessageLookupByLibrary.simpleMessage("사용자 추가"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage("원래 규칙에 추가"),
    "address": MessageLookupByLibrary.simpleMessage("주소"),
    "addressHelp": MessageLookupByLibrary.simpleMessage("WebDAV 서버 주소"),
    "addressTip": MessageLookupByLibrary.simpleMessage("유효한 WebDAV 주소를 입력하세요"),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage("관리자 권한 자동 시작"),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "관리자 모드로 부팅 시 자동 실행",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage("고급 설정"),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage("Age Key 생성"),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "X25519 키 쌍이 생성되었습니다. 잘 보관하세요",
    ),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage("Age 개인키"),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "올바른 Age 개인키를 먼저 입력하세요",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Age 공개키"),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "유효한 Age 개인키를 입력하세요 (AGE-SECRET-KEY-로 시작해야 함)",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage(
      "Age 개인키 (선택사항)",
    ),
    "aggregateAddDescription": MessageLookupByLibrary.simpleMessage(
      "기본 프로필에 다른 구독의 노드를 추가합니다",
    ),
    "aggregateApplyNodeOverrides": MessageLookupByLibrary.simpleMessage(
      "구성원 노드 편집 적용",
    ),
    "aggregateBaseProfile": MessageLookupByLibrary.simpleMessage("기본 구독"),
    "aggregateCollapseSources": MessageLookupByLibrary.simpleMessage(
      "원본 구독 접기",
    ),
    "aggregateConflicts": MessageLookupByLibrary.simpleMessage("병합 충돌"),
    "aggregateCurrent": MessageLookupByLibrary.simpleMessage("현재"),
    "aggregateCustom": MessageLookupByLibrary.simpleMessage("사용자 지정 병합"),
    "aggregateCustomDesc": MessageLookupByLibrary.simpleMessage(
      "노드는 항상 병합하고 그룹, 규칙, 규칙 공급자는 개별 선택합니다",
    ),
    "aggregateDefault": MessageLookupByLibrary.simpleMessage("새 통합의 기본 설정"),
    "aggregateDelete": MessageLookupByLibrary.simpleMessage("집계 삭제"),
    "aggregateDesc": MessageLookupByLibrary.simpleMessage(
      "여러 구독의 노드를 하나의 집계 그룹으로 병합합니다",
    ),
    "aggregateDiff": MessageLookupByLibrary.simpleMessage("이전 적용 이후 변경"),
    "aggregateDiffGroups": m2,
    "aggregateDiffGroupsChanged": m3,
    "aggregateDiffNodes": m4,
    "aggregateDiffNodesChanged": m5,
    "aggregateDiffOrderChanged": m6,
    "aggregateDiffRules": m7,
    "aggregateDroppedProxies": m8,
    "aggregateDroppedRules": m9,
    "aggregateExpandSources": MessageLookupByLibrary.simpleMessage("원본 구독 펼치기"),
    "aggregateFixAliases": MessageLookupByLibrary.simpleMessage("중복 별칭 수정"),
    "aggregateFixAliasesDone": MessageLookupByLibrary.simpleMessage(
      "별칭이 업데이트되었습니다",
    ),
    "aggregateFollowGlobalScript": MessageLookupByLibrary.simpleMessage(
      "전역 스크립트 따르기",
    ),
    "aggregateFullMerge": MessageLookupByLibrary.simpleMessage("전체 병합"),
    "aggregateFullMergeDesc": MessageLookupByLibrary.simpleMessage(
      "노드, 그룹, 규칙, 스크립트를 병합하고 충돌 시 구성원 접두사를 붙입니다",
    ),
    "aggregateGroupAuto": MessageLookupByLibrary.simpleMessage("집계 자동 선택"),
    "aggregateGroupNodes": MessageLookupByLibrary.simpleMessage("집계 노드"),
    "aggregateGroupRenamed": m10,
    "aggregateHideSources": MessageLookupByLibrary.simpleMessage(
      "목록에서 원본 구독 접기",
    ),
    "aggregateHideSourcesDesc": MessageLookupByLibrary.simpleMessage(
      "원본 구독은 유지되며 집계 카드에서 펼쳐 관리할 수 있습니다.",
    ),
    "aggregateJoin": MessageLookupByLibrary.simpleMessage("통합 그룹에 참여"),
    "aggregateJoinDesc": MessageLookupByLibrary.simpleMessage(
      "이 구독의 노드를 통합 그룹에 합칩니다",
    ),
    "aggregateLastUpdated": m11,
    "aggregateManage": MessageLookupByLibrary.simpleMessage("집계 관리"),
    "aggregateMemberAuto": m12,
    "aggregateMemberGroup": m13,
    "aggregateMemberScript": MessageLookupByLibrary.simpleMessage("구성원 스크립트"),
    "aggregateMemberScriptNote": MessageLookupByLibrary.simpleMessage(
      "구성원 스크립트는 해당 구독에서 스크립트 재정의가 활성화된 경우에만 실행됩니다. 노드 풀 모드에서는 구성원 규칙과 그룹을 병합하지 않습니다.",
    ),
    "aggregateMembers": MessageLookupByLibrary.simpleMessage("구성원"),
    "aggregateMergeGroups": MessageLookupByLibrary.simpleMessage("구성원 그룹 병합"),
    "aggregateMergeMemberScripts": MessageLookupByLibrary.simpleMessage(
      "구성원 스크립트 적용",
    ),
    "aggregateMergeNodes": MessageLookupByLibrary.simpleMessage(
      "단일 집계 그룹(현재 구독 포함)",
    ),
    "aggregateMergeRuleProviders": MessageLookupByLibrary.simpleMessage(
      "구성원 규칙 공급자 병합",
    ),
    "aggregateMergeRules": MessageLookupByLibrary.simpleMessage("구성원 규칙 병합"),
    "aggregateMode": MessageLookupByLibrary.simpleMessage("병합 모드"),
    "aggregateName": MessageLookupByLibrary.simpleMessage("집계 이름"),
    "aggregateNew": MessageLookupByLibrary.simpleMessage("새 집계"),
    "aggregateNoConflicts": MessageLookupByLibrary.simpleMessage("충돌 없음"),
    "aggregateNoDiff": MessageLookupByLibrary.simpleMessage("변경 없음"),
    "aggregateNoMembers": MessageLookupByLibrary.simpleMessage(
      "아직 집계에 참여한 구독이 없습니다",
    ),
    "aggregateNodePool": MessageLookupByLibrary.simpleMessage("노드 풀"),
    "aggregateNodePoolDesc": MessageLookupByLibrary.simpleMessage(
      "구성원 노드를 기본 구독의 그룹에 추가하고 기본 규칙을 유지합니다",
    ),
    "aggregateNodesOffHint": MessageLookupByLibrary.simpleMessage(
      "끄면 노드 선택 그룹과 자동 선택 그룹을 따로 표시합니다",
    ),
    "aggregateNotCurrent": MessageLookupByLibrary.simpleMessage("구성원"),
    "aggregateOverride": MessageLookupByLibrary.simpleMessage("집계 재정의"),
    "aggregateOverrideHint": MessageLookupByLibrary.simpleMessage(
      "병합과 스크립트 이후에 적용됩니다",
    ),
    "aggregatePrefix": MessageLookupByLibrary.simpleMessage(
      "통합 접두사 (비우면 구독 이름)",
    ),
    "aggregatePreviewFailed": MessageLookupByLibrary.simpleMessage(
      "적용 설정을 생성할 수 없습니다",
    ),
    "aggregatePreviewGroups": MessageLookupByLibrary.simpleMessage("그룹"),
    "aggregatePreviewHint": MessageLookupByLibrary.simpleMessage(
      "이것은 커널에 전달되는 최종 설정입니다",
    ),
    "aggregatePreviewLimited": MessageLookupByLibrary.simpleMessage(
      "일부 Provider 내용을 로컬 캐시에서 사용할 수 없어 미리보기가 일부만 표시됩니다.",
    ),
    "aggregatePreviewNodes": MessageLookupByLibrary.simpleMessage("노드"),
    "aggregatePreviewNote": MessageLookupByLibrary.simpleMessage(
      "포트, TUN, DNS는 항상 현재 앱 설정을 사용합니다.",
    ),
    "aggregatePreviewOverview": MessageLookupByLibrary.simpleMessage("개요"),
    "aggregatePreviewRules": MessageLookupByLibrary.simpleMessage("규칙"),
    "aggregatePreviewSensitive": MessageLookupByLibrary.simpleMessage(
      "이 YAML에는 비밀번호와 키가 포함되어 있습니다. 복사하거나 공유할 때 주의하세요.",
    ),
    "aggregatePreviewSourceYaml": MessageLookupByLibrary.simpleMessage(
      "원본 YAML",
    ),
    "aggregatePreviewTitle": MessageLookupByLibrary.simpleMessage("적용 설정 미리보기"),
    "aggregatePreviewYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "aggregateProfiles": MessageLookupByLibrary.simpleMessage("집계 목록"),
    "aggregateRename": MessageLookupByLibrary.simpleMessage("집계 이름 변경"),
    "aggregateScriptAfter": MessageLookupByLibrary.simpleMessage("병합 후(권장)"),
    "aggregateScriptAfterDesc": MessageLookupByLibrary.simpleMessage(
      "모든 노드를 병합한 뒤 병합된 구성에 재정의 스크립트를 한 번 실행합니다",
    ),
    "aggregateScriptBefore": MessageLookupByLibrary.simpleMessage("병합 전"),
    "aggregateScriptOff": MessageLookupByLibrary.simpleMessage(
      "재정의 스크립트가 활성화되지 않았습니다",
    ),
    "aggregateScriptSees": m14,
    "aggregateScriptTiming": MessageLookupByLibrary.simpleMessage("스크립트 실행 시점"),
    "aggregateSharedSettings": MessageLookupByLibrary.simpleMessage(
      "현재 여러 집계가 동일한 병합 설정을 공유합니다",
    ),
    "aggregateSkippedProviders": m15,
    "aggregateSourceInUse": m16,
    "aggregateSourceMissing": MessageLookupByLibrary.simpleMessage(
      "원본 구독이 없습니다",
    ),
    "aggregateStats": m17,
    "aggregateStatsFailed": MessageLookupByLibrary.simpleMessage(
      "이 구독을 읽을 수 없습니다",
    ),
    "aggregateTitle": MessageLookupByLibrary.simpleMessage("집계 구독"),
    "ago": MessageLookupByLibrary.simpleMessage(" 전"),
    "agree": MessageLookupByLibrary.simpleMessage("동의함"),
    "allApps": MessageLookupByLibrary.simpleMessage("모든 앱"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("할당됨"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("VPN 우회 허용"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "특정 앱의 VPN 우회 연결 허용",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("LAN 허용"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage(
      "로컬 네트워크(LAN)를 통한 프록시 접속 허용",
    ),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage(
      "이미 배터리 최적화 예외 목록에 등록되어 있습니다",
    ),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage("제목 표시줄 버튼"),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "상단 오른쪽 제목 표시줄 버튼 항상 표시",
    ),
    "amneziaObfsParams": MessageLookupByLibrary.simpleMessage(
      "AmneziaWG 2/3 난독화 매개변수 (Jc / Jmin / Jmax / S1 / S2 / H1-H4)",
    ),
    "app": MessageLookupByLibrary.simpleMessage("앱"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage("앱 액세스 제어"),
    "appDesc": MessageLookupByLibrary.simpleMessage("앱 관련 설정 관리"),
    "application": MessageLookupByLibrary.simpleMessage("애플리케이션"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage("앱 설정 변경"),
    "ascending": MessageLookupByLibrary.simpleMessage("오름차순"),
    "authorized": MessageLookupByLibrary.simpleMessage("인증됨"),
    "auto": MessageLookupByLibrary.simpleMessage("자동"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("자동 업데이트 확인"),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "앱 실행 시 업데이트 자동 확인",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage("연결 자동 종료"),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "노드 변경 시 기존 연결 자동 끊기",
    ),
    "autoDelayTest": MessageLookupByLibrary.simpleMessage("시작 후 자동 지연 테스트"),
    "autoDelayTestDesc": MessageLookupByLibrary.simpleMessage(
      "서비스 시작 후 현재 노드 또는 체인의 지연을 한 번 측정합니다",
    ),
    "autoInjectGroups": MessageLookupByLibrary.simpleMessage("정책 그룹에 추가"),
    "autoInjectGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "활성화된 출구 프록시를 정책 그룹에 추가합니다",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("자동 시작"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage("시스템 부팅 시 앱 자동 시작"),
    "autoRun": MessageLookupByLibrary.simpleMessage("자동 연결"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage("앱 실행 시 자동으로 프록시 연결"),
    "autoScroll": MessageLookupByLibrary.simpleMessage("자동 스크롤"),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage("시스템 DNS 자동 설정"),
    "autoSetSystemDnsUnsupported": MessageLookupByLibrary.simpleMessage(
      "DNS 자동 설정에는 systemd-resolved(resolvectl)가 필요하지만 이 시스템에는 없습니다.",
    ),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("자동 업데이트"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "자동 업데이트 간격 (분)",
    ),
    "back": MessageLookupByLibrary.simpleMessage("뒤로"),
    "backup": MessageLookupByLibrary.simpleMessage("백업"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage("백업 및 복구"),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAV 또는 로컬로 데이터 동기화",
    ),
    "backupCheckDetails": MessageLookupByLibrary.simpleMessage("검사 세부 정보"),
    "backupDeviceAccess": MessageLookupByLibrary.simpleMessage(
      "기기 키는 이전되지 않습니다. 새 기기에서 Mesh와 보호된 WebDAV 계정을 다시 인증하세요.",
    ),
    "backupManualConflict": MessageLookupByLibrary.simpleMessage(
      "로컬 원본이 충돌하여 병합할 수 없습니다. 교체하면 원본을 덮어씁니다.",
    ),
    "backupManualRestorable": MessageLookupByLibrary.simpleMessage(
      "복원 가능한 수동 노드 원본",
    ),
    "backupManualSkipped": MessageLookupByLibrary.simpleMessage(
      "이전 불가 · 일치하는 노드가 고유하지 않음",
    ),
    "backupPartialHint": MessageLookupByLibrary.simpleMessage(
      "검사를 통과한 프로필만 병합합니다. 손상되거나 누락된 프로필, 집계, 스크립트 및 기타 설정은 건너뜁니다.",
    ),
    "backupPassword": MessageLookupByLibrary.simpleMessage("백업 비밀번호"),
    "backupPreviewValidProfiles": MessageLookupByLibrary.simpleMessage(
      "복원 가능한 프로필 미리보기",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("백업 성공"),
    "basicConfig": MessageLookupByLibrary.simpleMessage("코어 설정"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage("글로벌 코어 설정 변경"),
    "batchCheckingProgress": m18,
    "batchImportLinks": MessageLookupByLibrary.simpleMessage("링크 일괄 가져오기"),
    "batchImportParseFailed": MessageLookupByLibrary.simpleMessage(
      "유효한 노드 링크를 해석할 수 없습니다. 형식을 확인하세요.",
    ),
    "batchImportPasteHint": MessageLookupByLibrary.simpleMessage(
      "여기에 노드 공유 링크 또는 노드 구성(YAML/JSON)을 붙여넣으세요...",
    ),
    "batchImportShareLinks": MessageLookupByLibrary.simpleMessage(
      "공유 링크 일괄 가져오기",
    ),
    "batchImportSuccess": m19,
    "batchImportSupportHint": MessageLookupByLibrary.simpleMessage(
      "단일/여러 줄 링크 또는 YAML/JSON 노드 조각을 지원합니다:",
    ),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage("배터리 최적화"),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "배터리 최적화 예외 권한 요청",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("연결"),
    "blacklist": MessageLookupByLibrary.simpleMessage("블랙리스트"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("블랙리스트 모드"),
    "blockComment": MessageLookupByLibrary.simpleMessage("주석"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("우회 도메인"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "시스템 프록시 활성화 시에만 적용",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage("사설 네트워크 우회"),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "사설 네트워크 IP 주소 자동 우회",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("캐시 알고리즘"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "캐시가 손상되었습니다. 초기화하시겠습니까?",
    ),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "카메라 권한 거부됨",
    ),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "QR 코드 스캔을 위해 카메라 권한이 필요합니다. 설정에서 권한을 허용해 주세요.",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("취소"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage(
      "시스템 앱 제외 해제",
    ),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("전체 선택 해제"),
    "cardFollowMain": MessageLookupByLibrary.simpleMessage("메인 선택 따르기"),
    "cardHopValue": m20,
    "cardNodeSelect": MessageLookupByLibrary.simpleMessage("노드 선택"),
    "cardSelect": MessageLookupByLibrary.simpleMessage("선택"),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("전체"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("중국 다이렉트"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("암호화폐"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage("개발자"),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("게임 센터"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("커뮤니티 플랫폼"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("스트리밍"),
    "chainAddRelay": MessageLookupByLibrary.simpleMessage("중계 서버 추가"),
    "chainAddRelayDesc": MessageLookupByLibrary.simpleMessage(
      "기존 체인 끝, 출구 앞에 중계를 삽입합니다",
    ),
    "chainAvgLatency": MessageLookupByLibrary.simpleMessage("평균 지연"),
    "chainCreateSupportPackage": MessageLookupByLibrary.simpleMessage(
      "지원 패키지 만들기",
    ),
    "chainCreatingPackage": MessageLookupByLibrary.simpleMessage("만드는 중…"),
    "chainDecisionSupport": MessageLookupByLibrary.simpleMessage("의사결정 지원"),
    "chainDelete": MessageLookupByLibrary.simpleMessage("삭제"),
    "chainDeleteHop": MessageLookupByLibrary.simpleMessage("이 홉 삭제"),
    "chainDeviceSide": MessageLookupByLibrary.simpleMessage("기기 측"),
    "chainDiagnosticPackage": MessageLookupByLibrary.simpleMessage("진단 패키지"),
    "chainDiagnosticTitle": MessageLookupByLibrary.simpleMessage("체인 진단"),
    "chainDiagnostics": MessageLookupByLibrary.simpleMessage("진단 정보"),
    "chainDiagnosticsFailed": MessageLookupByLibrary.simpleMessage(
      "지난 검사가 실패했습니다. 실제로 무엇을 측정했는지 확인하세요.",
    ),
    "chainDiagnosticsOk": MessageLookupByLibrary.simpleMessage(
      "검사 완료. 사용한 토폴로지를 확인할 수 있습니다.",
    ),
    "chainDialerValue": m21,
    "chainDisabled": MessageLookupByLibrary.simpleMessage("사용 안 함"),
    "chainEdit": MessageLookupByLibrary.simpleMessage("편집"),
    "chainEditLanding": MessageLookupByLibrary.simpleMessage("랜딩 프록시 편집"),
    "chainEnabled": MessageLookupByLibrary.simpleMessage("체인 프록시를 활성화했습니다"),
    "chainEnterServer": MessageLookupByLibrary.simpleMessage("먼저 서버 주소를 입력하세요"),
    "chainEnterServerHint": MessageLookupByLibrary.simpleMessage("서버 주소 입력"),
    "chainEventsLabel": MessageLookupByLibrary.simpleMessage("이벤트"),
    "chainExportReport": MessageLookupByLibrary.simpleMessage("보고서 내보내기"),
    "chainExporting": MessageLookupByLibrary.simpleMessage("내보내는 중…"),
    "chainFailed": MessageLookupByLibrary.simpleMessage("실패"),
    "chainFailuresLabel": MessageLookupByLibrary.simpleMessage("실패"),
    "chainFollowMain": MessageLookupByLibrary.simpleMessage("메인 선택 따르기"),
    "chainGeneratedOn": MessageLookupByLibrary.simpleMessage("생성일"),
    "chainHealthLabel": MessageLookupByLibrary.simpleMessage("상태"),
    "chainHealthScore": MessageLookupByLibrary.simpleMessage("상태 점수"),
    "chainHelpHop": MessageLookupByLibrary.simpleMessage(
      "• 다이얼러(Hop): 기기가 가장 먼저 연결하는 중계 노드로 첫 구간을 담당합니다.",
    ),
    "chainHelpMultiHop": MessageLookupByLibrary.simpleMessage(
      "• 멀티홉: 다이얼러와 랜딩 노드를 거쳐 단계적으로 라우팅해 토폴로지를 분리합니다.",
    ),
    "chainHelpTitle": MessageLookupByLibrary.simpleMessage("다이얼러와 랜딩 노드란?"),
    "chainHopExitNode": MessageLookupByLibrary.simpleMessage("3번째 홉(출구 노드)"),
    "chainHopIncomplete": MessageLookupByLibrary.simpleMessage(
      "3홉 체인이 불완전합니다: 중계 노드와 출구 노드를 선택하세요",
    ),
    "chainHopMode": MessageLookupByLibrary.simpleMessage("체인 홉 수"),
    "chainHopModeDesc": MessageLookupByLibrary.simpleMessage(
      "2홉은 입구 노드에서 출구 노드로 연결합니다. 3홉은 중간에 중계 노드를 추가합니다.",
    ),
    "chainHopNotSelected": MessageLookupByLibrary.simpleMessage("선택 안 함"),
    "chainHopRelayNode": MessageLookupByLibrary.simpleMessage("2번째 홉(중계 노드)"),
    "chainHopUnavailable": MessageLookupByLibrary.simpleMessage(
      "사용 가능한 노드 목록을 읽지 못해 노드 가용성을 검증하지 못했습니다",
    ),
    "chainInheritDefault": MessageLookupByLibrary.simpleMessage(
      "비우면 전역 기본 다이얼러 사용",
    ),
    "chainIntelAnalytics": MessageLookupByLibrary.simpleMessage("인텔리전스 분석"),
    "chainIpOrDomain": MessageLookupByLibrary.simpleMessage("IP 또는 도메인"),
    "chainLandingProxyNone": MessageLookupByLibrary.simpleMessage("기본 (없음)"),
    "chainMainTargets": MessageLookupByLibrary.simpleMessage("주요 서비스 연결성"),
    "chainNeedLanding": MessageLookupByLibrary.simpleMessage(
      "먼저 랜딩 프록시를 하나 이상 추가하고 활성화하세요",
    ),
    "chainNoMatch": MessageLookupByLibrary.simpleMessage("필터에 맞는 노드가 없습니다"),
    "chainNoResidential": MessageLookupByLibrary.simpleMessage("랜딩 주거용 노드 미설정"),
    "chainNodeDeviceApp": MessageLookupByLibrary.simpleMessage("장치 앱"),
    "chainNodeGroupNodes": MessageLookupByLibrary.simpleMessage("그룹 노드"),
    "chainNodeLocal": MessageLookupByLibrary.simpleMessage("로컬"),
    "chainNodePreProxy": MessageLookupByLibrary.simpleMessage("사전 프록시"),
    "chainNodeReliability": MessageLookupByLibrary.simpleMessage("노드 신뢰도"),
    "chainNodeSubscription": MessageLookupByLibrary.simpleMessage("구독 노드"),
    "chainNoneDirect": MessageLookupByLibrary.simpleMessage("없음 (구독 노드 직접 사용)"),
    "chainNotProbed": MessageLookupByLibrary.simpleMessage(
      "미확인: 색상은 설정만 나타내며 상태를 뜻하지 않습니다",
    ),
    "chainOpenFolder": MessageLookupByLibrary.simpleMessage("폴더 열기"),
    "chainOptional": MessageLookupByLibrary.simpleMessage("선택"),
    "chainPackageReady": MessageLookupByLibrary.simpleMessage("패키지 준비 완료"),
    "chainPartialProbe": MessageLookupByLibrary.simpleMessage(
      "일부 홉에 결과가 없습니다. 미확인 노드는 중립색으로 표시됩니다",
    ),
    "chainPreProxyNone": MessageLookupByLibrary.simpleMessage("직접 (없음)"),
    "chainProbeNow": MessageLookupByLibrary.simpleMessage("체인 검사"),
    "chainProbePassed": MessageLookupByLibrary.simpleMessage(
      "각 홉 확인 통과. 실제 도달 여부는 직접 접속으로 확인하세요",
    ),
    "chainProbeResult": MessageLookupByLibrary.simpleMessage("측정 결과"),
    "chainProbing": MessageLookupByLibrary.simpleMessage("체인 확인 중…"),
    "chainProtocolWarning": MessageLookupByLibrary.simpleMessage(
      "프로토콜 제한: reality / shadowtls / hy2 / tuic 은 중계 시 연결이 안 되거나 지연을 측정할 수 없습니다. 중계 출구에는 ss / vmess / socks5 를 권장합니다.",
    ),
    "chainProxy": MessageLookupByLibrary.simpleMessage("체인 프록시"),
    "chainProxyDesc": MessageLookupByLibrary.simpleMessage(
      "입구 노드와 고정 주거용 IP 출구 프록시를 설정합니다",
    ),
    "chainReady": MessageLookupByLibrary.simpleMessage("준비됨"),
    "chainRelayIndex": m22,
    "chainResetFilter": MessageLookupByLibrary.simpleMessage("필터 초기화"),
    "chainResidentialExample": MessageLookupByLibrary.simpleMessage(
      "예: 미국 주거용 IP 01",
    ),
    "chainResidentialIp": m23,
    "chainSearchNode": MessageLookupByLibrary.simpleMessage("노드 검색"),
    "chainShareLabel": MessageLookupByLibrary.simpleMessage("공유"),
    "chainSpeedTest": MessageLookupByLibrary.simpleMessage("속도 테스트"),
    "chainSupportTitle": MessageLookupByLibrary.simpleMessage("체인 지원"),
    "chainTargetNet": MessageLookupByLibrary.simpleMessage("대상 네트워크"),
    "chainTimeout": MessageLookupByLibrary.simpleMessage("시간 초과"),
    "chainTopFailureReason": MessageLookupByLibrary.simpleMessage("주요 실패 원인"),
    "chainTopology": MessageLookupByLibrary.simpleMessage("실시간 토폴로지"),
    "chainTopologyPreview": MessageLookupByLibrary.simpleMessage(
      "체인 라우팅 토폴로지 미리보기",
    ),
    "changesAdded": MessageLookupByLibrary.simpleMessage("추가"),
    "changesAfterCount": MessageLookupByLibrary.simpleMessage("업데이트 후 비교 노드"),
    "changesBeforeCount": MessageLookupByLibrary.simpleMessage("업데이트 전 비교 노드"),
    "changesCategoryAlpn": MessageLookupByLibrary.simpleMessage("ALPN 구성 변경"),
    "changesCategoryAuthentication": MessageLookupByLibrary.simpleMessage(
      "인증 구성 변경",
    ),
    "changesCategoryDialer": MessageLookupByLibrary.simpleMessage(
      "다이얼러 또는 프록시 참조 변경",
    ),
    "changesCategoryGrpc": MessageLookupByLibrary.simpleMessage("gRPC 구성 변경"),
    "changesCategoryOther": MessageLookupByLibrary.simpleMessage("노드 구성 변경"),
    "changesCategoryPort": MessageLookupByLibrary.simpleMessage("포트 변경"),
    "changesCategoryProtocol": MessageLookupByLibrary.simpleMessage("프로토콜 변경"),
    "changesCategoryReality": MessageLookupByLibrary.simpleMessage(
      "Reality 구성 변경",
    ),
    "changesCategoryServer": MessageLookupByLibrary.simpleMessage("서버 주소 변경"),
    "changesCategorySni": MessageLookupByLibrary.simpleMessage("SNI 구성 변경"),
    "changesCategoryTls": MessageLookupByLibrary.simpleMessage("TLS 구성 변경"),
    "changesCategoryTransport": MessageLookupByLibrary.simpleMessage(
      "전송 구성 변경",
    ),
    "changesCategoryUdp": MessageLookupByLibrary.simpleMessage("UDP 구성 변경"),
    "changesCategoryWebSocket": MessageLookupByLibrary.simpleMessage(
      "WebSocket 구성 변경",
    ),
    "changesEncrypted": MessageLookupByLibrary.simpleMessage(
      "암호화된 구성: 비교할 수 없음",
    ),
    "changesFilterScope": m24,
    "changesFirstImport": MessageLookupByLibrary.simpleMessage(
      "첫 업데이트: 이전 기준 없음",
    ),
    "changesFound": MessageLookupByLibrary.simpleMessage("구독 노드가 변경됨"),
    "changesGroupOrder": MessageLookupByLibrary.simpleMessage("정책 그룹 순서가 변경됨"),
    "changesGroups": MessageLookupByLibrary.simpleMessage("정책 그룹 변경"),
    "changesImpact": MessageLookupByLibrary.simpleMessage("가능한 영향"),
    "changesImpactScope": MessageLookupByLibrary.simpleMessage(
      "정적 정보에 기반한 안내입니다. 저장된 선택은 활성 노드나 실행 오류를 뜻하지 않습니다. 선택과 규칙은 변경되지 않았습니다.",
    ),
    "changesInvalidBaseline": MessageLookupByLibrary.simpleMessage(
      "이전 구성을 신뢰성 있게 비교할 수 없음",
    ),
    "changesManualKept": MessageLookupByLibrary.simpleMessage("수동 노드 유지됨"),
    "changesManualMatchUnknown": MessageLookupByLibrary.simpleMessage(
      "저장된 수동 노드와 일치하는 노드가 있어 노드 수와 변경 사항을 확인할 수 없습니다.",
    ),
    "changesMissingBaseline": MessageLookupByLibrary.simpleMessage(
      "이전 구성이 없어 변경을 알 수 없음",
    ),
    "changesModified": MessageLookupByLibrary.simpleMessage("구성 변경"),
    "changesNoMatches": MessageLookupByLibrary.simpleMessage(
      "일치하는 변경 세부 정보 없음",
    ),
    "changesNoRetainedMatches": MessageLookupByLibrary.simpleMessage(
      "보관된 세부 정보에 일치하는 항목이 없습니다. 다른 변경은 세부 정보 제한 밖에 있을 수 있습니다.",
    ),
    "changesNone": MessageLookupByLibrary.simpleMessage("노드 변경 없음"),
    "changesOrderOnly": MessageLookupByLibrary.simpleMessage(
      "노드 또는 정책 그룹 순서만 변경됨",
    ),
    "changesPartial": MessageLookupByLibrary.simpleMessage(
      "부분 비교: 신뢰성 있게 비교할 수 있는 내용만 포함",
    ),
    "changesPreviousName": m25,
    "changesPrivateNode": MessageLookupByLibrary.simpleMessage("비공개 노드"),
    "changesProviderDefinitions": MessageLookupByLibrary.simpleMessage(
      "Provider 정의가 변경되었습니다. 내부 노드는 추가로 가져오거나 비교하지 않았습니다.",
    ),
    "changesReferences": MessageLookupByLibrary.simpleMessage(
      "정적 참조 검토가 필요할 수 있음",
    ),
    "changesRemoved": MessageLookupByLibrary.simpleMessage("제거"),
    "changesRenamed": MessageLookupByLibrary.simpleMessage("이름 변경"),
    "changesResourceLimit": MessageLookupByLibrary.simpleMessage(
      "비교 제한에 도달하여 변경을 알 수 없음",
    ),
    "changesSavedModified": MessageLookupByLibrary.simpleMessage(
      "저장된 선택이 변경된 노드를 참조함",
    ),
    "changesSavedRemoved": MessageLookupByLibrary.simpleMessage(
      "저장된 선택이 제거된 노드를 참조할 수 있음",
    ),
    "changesScope": MessageLookupByLibrary.simpleMessage(
      "구독 파일에서 확실히 식별되는 인라인 노드만 비교합니다. Provider 내부, 스크립트, 재정의, 실행 중인 구성은 제외됩니다.",
    ),
    "changesSelectionImpactUnknown": MessageLookupByLibrary.simpleMessage(
      "저장된 선택에 미치는 영향을 확인할 수 없습니다.",
    ),
    "changesSourceChanged": MessageLookupByLibrary.simpleMessage(
      "소스가 변경되어 이 비교는 더 이상 최신이 아님",
    ),
    "changesSyncFound": m26,
    "changesSyncNone": MessageLookupByLibrary.simpleMessage("동기화 완료: 노드 변경 없음"),
    "changesTitle": MessageLookupByLibrary.simpleMessage("구독 변경"),
    "changesTotals": m27,
    "changesTruncated": m28,
    "changesUnavailable": MessageLookupByLibrary.simpleMessage(
      "업데이트 완료, 변경 비교 사용 불가",
    ),
    "changesView": MessageLookupByLibrary.simpleMessage("변경 보기"),
    "checkError": MessageLookupByLibrary.simpleMessage("확인 실패"),
    "checkFailed": MessageLookupByLibrary.simpleMessage("시간 초과"),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage(
      "먼저 프로필을 추가해 주세요",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("업데이트 확인"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "현재 최신 버전을 사용 중입니다",
    ),
    "checkUpdatePrerelease": MessageLookupByLibrary.simpleMessage("미리보기"),
    "checkUpdateStable": MessageLookupByLibrary.simpleMessage("정식판"),
    "checking": MessageLookupByLibrary.simpleMessage("확인 중..."),
    "cipher": MessageLookupByLibrary.simpleMessage("암호화 방식"),
    "cipherLabel": MessageLookupByLibrary.simpleMessage("암호화 방식"),
    "circle": MessageLookupByLibrary.simpleMessage("서클"),
    "clear": MessageLookupByLibrary.simpleMessage("지우기"),
    "clearCacheDesc": MessageLookupByLibrary.simpleMessage(
      "FakeIP 및 DNS 캐시를 지우시겠습니까?",
    ),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("캐시 지우기"),
    "clearData": MessageLookupByLibrary.simpleMessage("데이터 삭제"),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "앱의 모든 설정이 초기화됩니다. 백업을 확인하세요. 계속하시겠습니까?",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage("위험한 작업"),
    "clearInvalidProxies": MessageLookupByLibrary.simpleMessage("사용 불가 노드 정리"),
    "clearedInvalidCount": m29,
    "clipboard": MessageLookupByLibrary.simpleMessage("클립보드"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage(
      "클립보드에서 구독 링크 자동 가져오기",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("클립보드로 내보내기"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("클립보드에서 가져오기"),
    "close": MessageLookupByLibrary.simpleMessage("닫기"),
    "closeAll": MessageLookupByLibrary.simpleMessage("모두 닫기"),
    "color": MessageLookupByLibrary.simpleMessage("색상"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("색상 팔레트"),
    "colorSourceSystemUnavailable": MessageLookupByLibrary.simpleMessage(
      "머티리얼 유 색상에는 Android 12 이상이 필요합니다. 이 기기에서는 시스템 강조 색을 사용합니다",
    ),
    "columns": MessageLookupByLibrary.simpleMessage("열 수"),
    "compatible": MessageLookupByLibrary.simpleMessage("호환 모드"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "일부 자체 기능을 비활성화하고 완벽한 Clash 호환성 제공",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage("동시 테스트 제한"),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage(
      "지연 시간 테스트 최대 동시 실행 수",
    ),
    "configAggregateStage": MessageLookupByLibrary.simpleMessage("구독 병합"),
    "configAppliedAt": MessageLookupByLibrary.simpleMessage("코어가 마지막으로 수락한 시각"),
    "configCandidate": MessageLookupByLibrary.simpleMessage("적용 전 미리보기"),
    "configConstraints": MessageLookupByLibrary.simpleMessage("클라이언트 제약"),
    "configHistoryChooseSection": MessageLookupByLibrary.simpleMessage(
      "변경된 섹션을 하나 이상 선택하세요.",
    ),
    "configHistoryClear": MessageLookupByLibrary.simpleMessage("기록 삭제"),
    "configHistoryClearConfirm": MessageLookupByLibrary.simpleMessage(
      "이 구독의 모든 복원 지점을 삭제할까요?",
    ),
    "configHistoryCompareVersions": MessageLookupByLibrary.simpleMessage(
      "버전 비교",
    ),
    "configHistoryConflictWarning": MessageLookupByLibrary.simpleMessage(
      "앞선 규칙이나 없는 정책 그룹이 동작에 영향을 줄 수 있습니다. 복잡한 규칙 일치는 시뮬레이션하지 않습니다.",
    ),
    "configHistoryCreate": MessageLookupByLibrary.simpleMessage("복원 지점 만들기"),
    "configHistoryCreated": MessageLookupByLibrary.simpleMessage(
      "복원 지점을 만들었습니다.",
    ),
    "configHistoryCurrentVersion": MessageLookupByLibrary.simpleMessage(
      "현재 버전",
    ),
    "configHistoryDelete": MessageLookupByLibrary.simpleMessage("복원 지점 삭제"),
    "configHistoryDeleteConfirm": MessageLookupByLibrary.simpleMessage(
      "이 복원 지점을 삭제할까요?",
    ),
    "configHistoryDescription": MessageLookupByLibrary.simpleMessage(
      "기록은 이 구독별로 분리되며 로컬 규칙과 DNS 재정의만 저장합니다. 구독 내용, Provider, 스크립트는 저장하지 않습니다.",
    ),
    "configHistoryDnsRequiresActive": MessageLookupByLibrary.simpleMessage(
      "DNS는 이 구독이 활성 상태일 때만 복원할 수 있습니다.",
    ),
    "configHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "저장된 복원 지점이 없습니다",
    ),
    "configHistoryIdentityChanged": MessageLookupByLibrary.simpleMessage(
      "구독이 변경되었습니다. 기록을 새로고침한 후 복원하세요.",
    ),
    "configHistoryLoadFailed": MessageLookupByLibrary.simpleMessage(
      "구성 기록을 불러오지 못했습니다.",
    ),
    "configHistoryNoDifference": MessageLookupByLibrary.simpleMessage(
      "이 섹션에는 변경 사항이 없습니다.",
    ),
    "configHistoryOperationBeforeChange": MessageLookupByLibrary.simpleMessage(
      "구성 변경 전",
    ),
    "configHistoryOperationManual": MessageLookupByLibrary.simpleMessage(
      "수동 복원 지점",
    ),
    "configHistoryOperationRestore": MessageLookupByLibrary.simpleMessage(
      "복원 후",
    ),
    "configHistoryPreviewImpact": MessageLookupByLibrary.simpleMessage(
      "선택한 사용자 관리 섹션만 변경됩니다. 구독 데이터, Provider, 스크립트 및 Core 실행 상태는 교체되지 않습니다.",
    ),
    "configHistoryPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "복원 내용 확인",
    ),
    "configHistoryRestoreSelected": MessageLookupByLibrary.simpleMessage(
      "선택한 섹션 복원",
    ),
    "configHistoryRestoreSuccess": MessageLookupByLibrary.simpleMessage(
      "선택한 섹션을 복원했습니다.",
    ),
    "configHistorySavedVersion": MessageLookupByLibrary.simpleMessage("저장된 버전"),
    "configHistoryScriptRulesBlocked": MessageLookupByLibrary.simpleMessage(
      "현재 재정의 스크립트가 규칙을 관리합니다. 로컬 기록으로 대체할 수 없습니다.",
    ),
    "configHistorySectionDns": MessageLookupByLibrary.simpleMessage(
      "로컬 DNS 재정의",
    ),
    "configHistorySectionRules": MessageLookupByLibrary.simpleMessage("로컬 규칙"),
    "configHistorySelectTwoVersions": MessageLookupByLibrary.simpleMessage(
      "비교할 버전 두 개를 선택하세요.",
    ),
    "configHistorySource": MessageLookupByLibrary.simpleMessage("출처"),
    "configHistorySourceAutomatic": MessageLookupByLibrary.simpleMessage(
      "변경 전에 자동 저장",
    ),
    "configHistorySourceManual": MessageLookupByLibrary.simpleMessage(
      "사용자가 생성",
    ),
    "configHistorySourceRestore": MessageLookupByLibrary.simpleMessage("구성 복원"),
    "configHistoryTitle": MessageLookupByLibrary.simpleMessage("구성 기록"),
    "configPrivateDns": MessageLookupByLibrary.simpleMessage("비공개 DNS 보호"),
    "configTrail": MessageLookupByLibrary.simpleMessage("설정 출처"),
    "configTrailHint": MessageLookupByLibrary.simpleMessage(
      "나중 변경이 우선합니다. 미리보기에서는 공급자를 펼치거나 스크립트를 실행하지 않습니다.",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("확인"),
    "confirmClearInvalid": MessageLookupByLibrary.simpleMessage(
      "검사에서 사용 불가로 판정된 주거용 IP를 모두 정리하시겠습니까?",
    ),
    "confirmDelete": MessageLookupByLibrary.simpleMessage("삭제 확인"),
    "confirmDeleteNodeMsg": m30,
    "confirmImport": MessageLookupByLibrary.simpleMessage("가져오기 확인"),
    "confirmPassword": MessageLookupByLibrary.simpleMessage("비밀번호 확인"),
    "connection": MessageLookupByLibrary.simpleMessage("활성 연결"),
    "connectionAdvanced": MessageLookupByLibrary.simpleMessage("고급 연결 정보"),
    "connectionAwaitingCheck": MessageLookupByLibrary.simpleMessage(
      "네트워크 확인 전",
    ),
    "connectionBrowser": MessageLookupByLibrary.simpleMessage("브라우저 환경"),
    "connectionBrowserRequired": MessageLookupByLibrary.simpleMessage(
      "브라우저 필요 · 검사 전",
    ),
    "connectionCheckScope": MessageLookupByLibrary.simpleMessage(
      "지연 시간과 네트워크 검사는 검사한 경로만 나타냅니다. IP 결과는 노드 변경 전의 값일 수 있습니다.",
    ),
    "connectionConnected": MessageLookupByLibrary.simpleMessage("연결됨"),
    "connectionCurrentNode": MessageLookupByLibrary.simpleMessage("현재 노드"),
    "connectionDetails": MessageLookupByLibrary.simpleMessage("연결 세부 정보"),
    "connectionDetectedAt": MessageLookupByLibrary.simpleMessage("검사 시각"),
    "connectionDeviceZone": MessageLookupByLibrary.simpleMessage("기기 시간대"),
    "connectionDirectScope": MessageLookupByLibrary.simpleMessage(
      "이 검사는 기기 네트워크에 직접 연결했습니다. 프록시 출구가 아닙니다.",
    ),
    "connectionDisabled": MessageLookupByLibrary.simpleMessage("꺼짐"),
    "connectionDisconnected": MessageLookupByLibrary.simpleMessage("연결 끊김"),
    "connectionDns": MessageLookupByLibrary.simpleMessage("DNS 조회"),
    "connectionDnsConfig": MessageLookupByLibrary.simpleMessage("DNS 재정의 요약"),
    "connectionDnsLookup": MessageLookupByLibrary.simpleMessage("DNS 조회하기"),
    "connectionDnsScope": MessageLookupByLibrary.simpleMessage(
      "이 도메인, 레코드 유형, 리졸버만 검사했습니다. DNS 유출 검사는 아닙니다.",
    ),
    "connectionDomesticScope": MessageLookupByLibrary.simpleMessage(
      "현재 네트워크 규칙을 사용한 국내 조회 결과입니다.",
    ),
    "connectionDownload": MessageLookupByLibrary.simpleMessage("다운로드 속도"),
    "connectionDuration": MessageLookupByLibrary.simpleMessage("연결 시간"),
    "connectionEnabled": MessageLookupByLibrary.simpleMessage("켜짐"),
    "connectionEnvironment": MessageLookupByLibrary.simpleMessage("네트워크 환경"),
    "connectionExit": MessageLookupByLibrary.simpleMessage("네트워크 출구"),
    "connectionExitScope": MessageLookupByLibrary.simpleMessage(
      "이 IP는 검사 요청의 출구입니다. 규칙 모드에서는 다른 트래픽이 다른 경로를 사용할 수 있습니다.",
    ),
    "connectionExitZone": MessageLookupByLibrary.simpleMessage("추정 출구 시간대"),
    "connectionHealth": MessageLookupByLibrary.simpleMessage("연결 상태 점검"),
    "connectionKnownTopology": MessageLookupByLibrary.simpleMessage(
      "설정된 토폴로지 · 경로 검증 아님",
    ),
    "connectionLastIp": MessageLookupByLibrary.simpleMessage("마지막 네트워크 검사 IP"),
    "connectionLimited": MessageLookupByLibrary.simpleMessage("연결 제한됨"),
    "connectionNoSelection": MessageLookupByLibrary.simpleMessage("선택한 노드 없음"),
    "connectionNoSnapshot": MessageLookupByLibrary.simpleMessage("실행 상태 정보 없음"),
    "connectionObserved": MessageLookupByLibrary.simpleMessage("검사 결과"),
    "connectionOffsetEstimate": MessageLookupByLibrary.simpleMessage(
      "검사 당시 시차로 추정",
    ),
    "connectionOpenDetails": MessageLookupByLibrary.simpleMessage(
      "세부 정보에서 오류 확인",
    ),
    "connectionOperationFailed": MessageLookupByLibrary.simpleMessage("작업 실패"),
    "connectionPathVerified": MessageLookupByLibrary.simpleMessage(
      "검사한 경로에 연결 가능",
    ),
    "connectionProfileDns": MessageLookupByLibrary.simpleMessage(
      "프로필과 스크립트를 따릅니다. 실행 중인 DNS는 확인하지 않았습니다.",
    ),
    "connectionProxyPath": MessageLookupByLibrary.simpleMessage("프록시 경로"),
    "connectionRefresh": MessageLookupByLibrary.simpleMessage("다시 검사"),
    "connectionRegion": MessageLookupByLibrary.simpleMessage("출구 위치"),
    "connectionResolvedNode": MessageLookupByLibrary.simpleMessage("확인된 노드"),
    "connectionSameZone": MessageLookupByLibrary.simpleMessage("현재 시차 동일"),
    "connectionSource": MessageLookupByLibrary.simpleMessage("출처"),
    "connectionStale": MessageLookupByLibrary.simpleMessage("이전 검사 · 만료됨"),
    "connectionStatus": MessageLookupByLibrary.simpleMessage("연결 상태"),
    "connectionTakeover": MessageLookupByLibrary.simpleMessage("시스템 네트워크 처리"),
    "connectionUntested": MessageLookupByLibrary.simpleMessage("검사 전"),
    "connectionUpload": MessageLookupByLibrary.simpleMessage("업로드 속도"),
    "connectionZoneDifference": MessageLookupByLibrary.simpleMessage("시차"),
    "connectionZoneNote": MessageLookupByLibrary.simpleMessage(
      "IP 위치에 따른 추정값입니다. 시간대 차이가 정보 유출을 의미하지는 않습니다.",
    ),
    "connectionZoneUnknown": MessageLookupByLibrary.simpleMessage("확인할 수 없음"),
    "connections": MessageLookupByLibrary.simpleMessage("연결"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage("현재 연결 데이터 보기"),
    "connectionsSort": MessageLookupByLibrary.simpleMessage("연결 정렬"),
    "connectivity": MessageLookupByLibrary.simpleMessage("연결 상태:"),
    "contactMe": MessageLookupByLibrary.simpleMessage("문의하기"),
    "content": MessageLookupByLibrary.simpleMessage("내용"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("콘텐츠 테마"),
    "continent": MessageLookupByLibrary.simpleMessage("대륙"),
    "controlNextStart": MessageLookupByLibrary.simpleMessage(
      "서비스 중지됨 · 다음 시작 시 적용",
    ),
    "controlSecret": MessageLookupByLibrary.simpleMessage("제어 비밀번호"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "RESTful API 접근 비밀번호",
    ),
    "controllerPortFallback": MessageLookupByLibrary.simpleMessage(
      "컨트롤러 포트 대체",
    ),
    "controllerPortFallbackDesc": MessageLookupByLibrary.simpleMessage(
      "시작 시 9090이 사용 중이면 빈 포트로 대체합니다. 그렇지 않으면 알림 카드가 코어에 연결할 수 없습니다.",
    ),
    "copiedPackageName": MessageLookupByLibrary.simpleMessage(
      "패키지 이름이 복사되었습니다",
    ),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage("클립보드에 복사되었습니다"),
    "copy": MessageLookupByLibrary.simpleMessage("복사"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("환경 변수 복사"),
    "copyLink": MessageLookupByLibrary.simpleMessage("링크 복사"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("복사 성공"),
    "core": MessageLookupByLibrary.simpleMessage("코어"),
    "coreAutoRestart": MessageLookupByLibrary.simpleMessage(
      "코어가 예기치 않게 종료되어 자동으로 다시 시작합니다",
    ),
    "coreAutoRestartFailed": MessageLookupByLibrary.simpleMessage(
      "코어가 반복 종료되어 자동 재시작을 중단했습니다",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("연결됨"),
    "coreInfo": MessageLookupByLibrary.simpleMessage("코어 정보"),
    "coreStatus": MessageLookupByLibrary.simpleMessage("코어 부하 상세"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("일시 중지됨"),
    "country": MessageLookupByLibrary.simpleMessage("지역"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("국가 / 지역"),
    "crashTest": MessageLookupByLibrary.simpleMessage("크래시 테스트"),
    "create": MessageLookupByLibrary.simpleMessage("생성"),
    "createEmptyGroup": MessageLookupByLibrary.simpleMessage("빈 그룹 만들기"),
    "createEmptyGroupDesc": MessageLookupByLibrary.simpleMessage(
      "새 빈 구성을 만들고 모든 프로토콜의 자체 호스팅 노드를 수동으로 입력하고 관리할 수 있습니다",
    ),
    "createEmptyGroupHint": MessageLookupByLibrary.simpleMessage(
      "빈 그룹을 만든 후 각 프로토콜의 노드를 수동으로 입력하거나 공유 링크를 한 번에 가져올 수 있습니다.",
    ),
    "createGroupFailed": m31,
    "createGroupSuccess": m32,
    "creationTime": MessageLookupByLibrary.simpleMessage("생성 시간"),
    "custom": MessageLookupByLibrary.simpleMessage("사용자 지정"),
    "customConfigHintText": MessageLookupByLibrary.simpleMessage(
      "여기에 전체 노드 YAML 또는 JSON 구성 조각을 입력하거나 붙여넣으세요:",
    ),
    "customConfigLabel": MessageLookupByLibrary.simpleMessage(
      "사용자 지정 구성 (YAML / JSON)",
    ),
    "customConfigNode": MessageLookupByLibrary.simpleMessage("사용자 지정 구성 노드"),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage("사용자 지정 제목"),
    "customLandingProxyName": MessageLookupByLibrary.simpleMessage(
      "사용자 지정 랜딩 노드 이름",
    ),
    "customNodesDefaultName": MessageLookupByLibrary.simpleMessage("자체 노드"),
    "customPreProxyName": MessageLookupByLibrary.simpleMessage(
      "사용자 지정 사전 프록시 노드 이름",
    ),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage("커스텀 규칙"),
    "customUrl": MessageLookupByLibrary.simpleMessage("사용자 지정 URL"),
    "cut": MessageLookupByLibrary.simpleMessage("잘라내기"),
    "dark": MessageLookupByLibrary.simpleMessage("다크"),
    "darkIcon": MessageLookupByLibrary.simpleMessage("다크 아이콘"),
    "darkIconDesc": MessageLookupByLibrary.simpleMessage("앱 아이콘을 어두운 색계열로 전환"),
    "dashboard": MessageLookupByLibrary.simpleMessage("홈"),
    "davOldKeyNotRemoved": MessageLookupByLibrary.simpleMessage(
      "설정을 저장했지만 키체인에서 이전 WebDAV 비밀번호를 삭제하지 못했습니다.",
    ),
    "davProtectPassword": MessageLookupByLibrary.simpleMessage(
      "기기 키체인에 비밀번호 저장",
    ),
    "davVaultAddress": MessageLookupByLibrary.simpleMessage(
      "인증 정보, 쿼리, 프래그먼트가 없는 주소를 사용하세요.",
    ),
    "davVaultUnavailable": MessageLookupByLibrary.simpleMessage(
      "키체인 접근을 확인할 수 없습니다. 잠금 해제 후 다시 시도하세요.",
    ),
    "days": m33,
    "dedicatedGroup": MessageLookupByLibrary.simpleMessage("전용 체인 프록시 그룹 생성"),
    "dedicatedGroupDesc": MessageLookupByLibrary.simpleMessage(
      "프록시 페이지에 「🔗 체인 프록시」 독립 정책 그룹 카드를 생성합니다",
    ),
    "defaultDialerProxy": MessageLookupByLibrary.simpleMessage("기본 입구 노드"),
    "defaultDialerProxyDesc": MessageLookupByLibrary.simpleMessage(
      "출구 프록시가 기본으로 사용하는 입구 노드 또는 정책 그룹입니다. 노드 선택 그룹을 권장합니다.",
    ),
    "defaultGateway": MessageLookupByLibrary.simpleMessage("기본 게이트웨이"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage("기본 네임서버"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "DNS 서버의 도메인 이름 해석에 사용",
    ),
    "defaultSort": MessageLookupByLibrary.simpleMessage("기본순 정렬"),
    "defaultText": MessageLookupByLibrary.simpleMessage("기본값"),
    "delay": MessageLookupByLibrary.simpleMessage("지연 시간"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("테스트 애니메이션"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "테스트 진행 중 표시할 애니메이션 변경",
    ),
    "delaySort": MessageLookupByLibrary.simpleMessage("지연 시간순 정렬"),
    "delete": MessageLookupByLibrary.simpleMessage("삭제"),
    "deleteMultipTip": m34,
    "deleteNode": MessageLookupByLibrary.simpleMessage("노드 삭제"),
    "deleteTip": m35,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage("포워딩 삭제"),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Fluxora는 강력하고 유연한 Mihomo(Clash.Meta) 코어를 기반으로 개발된 사용자 친화적 프록시 클라이언트입니다. 우리의 비전: Clear routes, calm control",
    ),
    "descending": MessageLookupByLibrary.simpleMessage("내림차순"),
    "destination": MessageLookupByLibrary.simpleMessage("목적지 주소"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage("목적지 GeoIP"),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("목적지 IP ASN"),
    "details": MessageLookupByLibrary.simpleMessage("상세 정보"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "타사 API를 사용하므로 참고용으로만 확인하세요",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("개발자 모드"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "개발자 모드가 활성화되었습니다.",
    ),
    "diagnosticAdvice": MessageLookupByLibrary.simpleMessage("스마트 진단 제안"),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage("IP4P 변환 활성화"),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "다이얼러의 IP4P 주소 변환 기능 활성화",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("직접 연결"),
    "directConnection": MessageLookupByLibrary.simpleMessage(
      "DIRECT(입구 노드 없이 직접 연결)",
    ),
    "directNameserver": MessageLookupByLibrary.simpleMessage("직접 연결용 네임서버"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "직접 연결할 도메인 이름 해석에 사용",
    ),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "직접 연결 DNS도 정책 준수",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("QUIC 비활성화"),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "특정 네트워크 문제를 해결하기 위해 QUIC 비활성화",
    ),
    "disclaimer": MessageLookupByLibrary.simpleMessage("면책 조항"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "본 소프트웨어는 오픈 소스 무료 소프트웨어이며, 학습 및 테스트 목적으로만 제공됩니다. 프록시 제공업체의 행위는 본 소프트웨어와 무관합니다.",
    ),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "새로운 버전을 발견했습니다",
    ),
    "discovery": MessageLookupByLibrary.simpleMessage("새 버전 발견"),
    "dnsConfigApplied": MessageLookupByLibrary.simpleMessage(
      "DNS 설정을 저장하고 적용했습니다",
    ),
    "dnsConfigChanged": MessageLookupByLibrary.simpleMessage(
      "편집 중에 DNS 설정이 변경되었습니다. 편집기를 다시 열고 저장하세요.",
    ),
    "dnsConfigDiscard": MessageLookupByLibrary.simpleMessage(
      "저장하지 않은 DNS 변경 사항을 버릴까요?",
    ),
    "dnsConfigEditor": MessageLookupByLibrary.simpleMessage("DNS 설정"),
    "dnsConfigInvalidField": m36,
    "dnsConfigRollbackFailed": MessageLookupByLibrary.simpleMessage(
      "이전 DNS 설정을 복원하지 못했습니다. 설정을 확인한 후 다시 연결하세요.",
    ),
    "dnsConfigSaved": MessageLookupByLibrary.simpleMessage(
      "DNS 설정을 저장했습니다. DNS 덮어쓰기와 서비스를 켜면 적용됩니다.",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("DNS 관련 설정 업데이트"),
    "dnsHijack": MessageLookupByLibrary.simpleMessage("DNS 하이재킹"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "DNS 쿼리를 내부 DNS 모듈로 유입",
    ),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS 모드"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("다음 요청을 허용하시겠습니까:"),
    "domain": MessageLookupByLibrary.simpleMessage("조직 / 도메인"),
    "domainCancelled": MessageLookupByLibrary.simpleMessage("취소됨"),
    "domainChainHealthy": MessageLookupByLibrary.simpleMessage(
      "전체 체인이 정상적으로 준비되었습니다.",
    ),
    "domainChainInterrupted": MessageLookupByLibrary.simpleMessage(
      "모든 홉이 연결되기 전에 체인이 중단되었습니다.",
    ),
    "domainChainNodeMissing": MessageLookupByLibrary.simpleMessage(
      "체인의 중계 또는 출구 노드가 없습니다.",
    ),
    "domainChainNotSelected": MessageLookupByLibrary.simpleMessage(
      "체인 프록시가 선택되지 않아 이전 설정으로 복원했습니다.",
    ),
    "domainCheckEntry": MessageLookupByLibrary.simpleMessage("입구 노드 연결 검사 중…"),
    "domainCheckExit": MessageLookupByLibrary.simpleMessage("출구 노드 연결 검사 중…"),
    "domainCheckFailedHopsHint": MessageLookupByLibrary.simpleMessage(
      "각 홉의 문제 해결 안내에 따라 해당 노드 설정을 확인하세요.",
    ),
    "domainCheckRelay": MessageLookupByLibrary.simpleMessage("중계 노드 연결 검사 중…"),
    "domainChooseRelay": MessageLookupByLibrary.simpleMessage("중계 노드를 선택하세요."),
    "domainColoAms": MessageLookupByLibrary.simpleMessage("암스테르담, 네덜란드"),
    "domainColoBkk": MessageLookupByLibrary.simpleMessage("방콕, 태국"),
    "domainColoCdg": MessageLookupByLibrary.simpleMessage("파리, 프랑스"),
    "domainColoDfw": MessageLookupByLibrary.simpleMessage("댈러스, 미국"),
    "domainColoFra": MessageLookupByLibrary.simpleMessage("프랑크푸르트, 독일"),
    "domainColoHkg": MessageLookupByLibrary.simpleMessage("홍콩"),
    "domainColoHnd": MessageLookupByLibrary.simpleMessage("도쿄 하네다, 일본"),
    "domainColoIad": MessageLookupByLibrary.simpleMessage("워싱턴, 미국"),
    "domainColoIcn": MessageLookupByLibrary.simpleMessage("서울 인천, 대한민국"),
    "domainColoJfk": MessageLookupByLibrary.simpleMessage("뉴욕, 미국"),
    "domainColoKix": MessageLookupByLibrary.simpleMessage("오사카, 일본"),
    "domainColoKul": MessageLookupByLibrary.simpleMessage("쿠알라룸푸르, 말레이시아"),
    "domainColoLax": MessageLookupByLibrary.simpleMessage("로스앤젤레스, 미국"),
    "domainColoLhr": MessageLookupByLibrary.simpleMessage("런던, 영국"),
    "domainColoMel": MessageLookupByLibrary.simpleMessage("멜버른, 호주"),
    "domainColoNrt": MessageLookupByLibrary.simpleMessage("도쿄 나리타, 일본"),
    "domainColoOrd": MessageLookupByLibrary.simpleMessage("시카고, 미국"),
    "domainColoSea": MessageLookupByLibrary.simpleMessage("시애틀, 미국"),
    "domainColoSfo": MessageLookupByLibrary.simpleMessage("샌프란시스코, 미국"),
    "domainColoSin": MessageLookupByLibrary.simpleMessage("싱가포르"),
    "domainColoSjc": MessageLookupByLibrary.simpleMessage("산호세, 미국"),
    "domainColoSyd": MessageLookupByLibrary.simpleMessage("시드니, 호주"),
    "domainColoTpe": MessageLookupByLibrary.simpleMessage("타이베이, 대만"),
    "domainConfigRestoreIncomplete": m37,
    "domainConfigRestored": m38,
    "domainConfigSaveFailed": m39,
    "domainConnectionFailed": m40,
    "domainDecisionMonitor": MessageLookupByLibrary.simpleMessage("주의 깊게 관찰"),
    "domainDecisionMonitorHint": MessageLookupByLibrary.simpleMessage(
      "체인에 지연 급증 또는 산발적인 오류가 발생하고 있습니다. 특정 노드는 아직 확인되지 않았습니다.",
    ),
    "domainDecisionNodeHint": m41,
    "domainDecisionOptimal": MessageLookupByLibrary.simpleMessage("정상 작동"),
    "domainDecisionOptimalHint": MessageLookupByLibrary.simpleMessage(
      "체인 프록시가 정상적으로 작동하고 있습니다.",
    ),
    "domainDecisionPause": MessageLookupByLibrary.simpleMessage("체인 프록시 일시 중지"),
    "domainDecisionPauseHint": MessageLookupByLibrary.simpleMessage(
      "체인이 매우 불안정합니다. 기본 연결 복구를 위해 일시 중지를 고려하세요.",
    ),
    "domainDecisionReplaceEntry": MessageLookupByLibrary.simpleMessage(
      "입구 노드 교체",
    ),
    "domainDecisionReplaceExit": MessageLookupByLibrary.simpleMessage(
      "출구 노드 교체",
    ),
    "domainDecisionReplaceRelay": MessageLookupByLibrary.simpleMessage(
      "중계 노드 교체",
    ),
    "domainDirectProbeCaveat": m42,
    "domainDuplicateNode": MessageLookupByLibrary.simpleMessage(
      "한 체인에서 같은 노드를 여러 번 사용할 수 없습니다.",
    ),
    "domainDynamicExitUnsupported": MessageLookupByLibrary.simpleMessage(
      "동적 제공자 노드를 일괄 출구로 사용할 수 없습니다. 특정 노드를 선택하세요.",
    ),
    "domainEntryCheckHint": MessageLookupByLibrary.simpleMessage(
      "입구 서버와 로컬 네트워크 연결을 확인하세요.",
    ),
    "domainEntryGroupCoversAll": MessageLookupByLibrary.simpleMessage(
      "입구 그룹에 모든 노드가 포함되어 있습니다. 별도 입구 그룹이나 체인 프록시 입구를 선택하세요.",
    ),
    "domainEntryHealthy": MessageLookupByLibrary.simpleMessage("입구 연결이 정상입니다."),
    "domainEntryIpHidden": MessageLookupByLibrary.simpleMessage(
      "입구는 후속 트래픽을 암호화 터널로 전달합니다. 여기서는 출구 트래픽을 복호화하거나 관측하지 않습니다.",
    ),
    "domainEntryRole": MessageLookupByLibrary.simpleMessage("입구 노드"),
    "domainEntryUnavailable": m43,
    "domainExitCheckHint": MessageLookupByLibrary.simpleMessage(
      "출구 노드와 계정 정보를 확인하거나 다른 출구를 선택하세요.",
    ),
    "domainExitFailed": MessageLookupByLibrary.simpleMessage(
      "출구 노드 장애로 체인이 인터넷에 연결할 수 없습니다.",
    ),
    "domainExitGroupOverlaps": MessageLookupByLibrary.simpleMessage(
      "출구 그룹이 입구 노드와 겹칩니다. 별도 출구 그룹이나 단일 노드를 선택하세요.",
    ),
    "domainExitHealthy": MessageLookupByLibrary.simpleMessage("출구 연결이 정상입니다."),
    "domainExitIpSeeFinal": MessageLookupByLibrary.simpleMessage(
      "마지막 홉입니다. 공인 IP는 아래 전체 체인의 최종 출구 관측 결과를 확인하세요.",
    ),
    "domainExitRole": MessageLookupByLibrary.simpleMessage("출구 노드"),
    "domainExplicitHops": MessageLookupByLibrary.simpleMessage(
      "다중 홉 체인의 각 홉에 특정 노드를 선택하세요.",
    ),
    "domainFinalExit": MessageLookupByLibrary.simpleMessage("전체 체인의 최종 출구"),
    "domainFixUpstream": m44,
    "domainGoogleCheckFailed": m45,
    "domainGoogleConnected": MessageLookupByLibrary.simpleMessage(
      "Google에 연결할 수 있습니다.",
    ),
    "domainGoogleRedirect": MessageLookupByLibrary.simpleMessage(
      "Google이 리디렉션을 반환했습니다.",
    ),
    "domainGoogleRegionalRedirect": MessageLookupByLibrary.simpleMessage(
      "Google이 지역 리디렉션을 반환했습니다.",
    ),
    "domainGroupStaticFilter": m46,
    "domainHealthChecking": MessageLookupByLibrary.simpleMessage(
      "대상 서비스 연결을 검사하고 있습니다.",
    ),
    "domainHealthHealthy": MessageLookupByLibrary.simpleMessage(
      "검사한 모든 서비스에 연결할 수 있습니다.",
    ),
    "domainHealthLimited": MessageLookupByLibrary.simpleMessage(
      "기본 연결은 작동하지만 일부 대상 시간이 초과되었습니다.",
    ),
    "domainHealthUnavailable": MessageLookupByLibrary.simpleMessage(
      "연결 또는 인증에 실패했습니다.",
    ),
    "domainHealthUntested": MessageLookupByLibrary.simpleMessage(
      "아직 가용성을 검사하지 않았습니다.",
    ),
    "domainHop1Entry": MessageLookupByLibrary.simpleMessage("1번 홉 (입구 / 중계)"),
    "domainHop2Exit": MessageLookupByLibrary.simpleMessage("2번 홉 (출구)"),
    "domainHop2Relay": MessageLookupByLibrary.simpleMessage("2번 홉 (중계)"),
    "domainHop3Exit": MessageLookupByLibrary.simpleMessage("3번 홉 (출구)"),
    "domainHopBlockedChain": m47,
    "domainHopRequired": m48,
    "domainHopReserved": m49,
    "domainHopUnavailable": m50,
    "domainHopsDuplicate": m51,
    "domainIndependentProbeRequired": MessageLookupByLibrary.simpleMessage(
      "독립 추출 미지원 (별도 루프백 프로브 필요)",
    ),
    "domainInsightBoth": MessageLookupByLibrary.simpleMessage(
      "심각한 지연 급증과 집중적인 오류가 감지되었습니다.",
    ),
    "domainInsightFailures": MessageLookupByLibrary.simpleMessage(
      "갑작스러운 오류 급증이 감지되었습니다.",
    ),
    "domainInsightInsufficient": MessageLookupByLibrary.simpleMessage(
      "상관관계 분석에 필요한 데이터가 부족합니다",
    ),
    "domainInsightLatency": MessageLookupByLibrary.simpleMessage(
      "갑작스러운 지연 악화가 감지되었습니다.",
    ),
    "domainInsightNoCorrelation": MessageLookupByLibrary.simpleMessage(
      "강한 오류 상관관계가 발견되지 않았습니다.",
    ),
    "domainInsightNodeCorrelation": m52,
    "domainInternalTunnel": MessageLookupByLibrary.simpleMessage(
      "직접 관측 불가 (내부 터널 전송)",
    ),
    "domainIpBlockedByChain": MessageLookupByLibrary.simpleMessage(
      "체인이 중단되어 출구 IP를 검사할 수 없습니다.",
    ),
    "domainIpNoData": MessageLookupByLibrary.simpleMessage(
      "공인 IP 서비스가 유효한 데이터를 반환하지 않았습니다.",
    ),
    "domainIpNotProbed": MessageLookupByLibrary.simpleMessage(
      "공인 IP를 검사하지 않았습니다.",
    ),
    "domainIpObserved": MessageLookupByLibrary.simpleMessage(
      "전체 체인 터널을 통해 공인 출구 IP를 관측했습니다.",
    ),
    "domainIpUnavailableReason": MessageLookupByLibrary.simpleMessage(
      "체인 전송은 정상이지만 공인 IP 조회 소스가 유효한 데이터를 반환하지 않았습니다.",
    ),
    "domainIpUnavailableTransportOk": m53,
    "domainLandingEntryMissing": m54,
    "domainLegacyChainIncomplete": MessageLookupByLibrary.simpleMessage(
      "기존 3홉 설정이 불완전하여 원래 설정을 유지했습니다. 입구, 중계, 출구를 확인하세요.",
    ),
    "domainLegacyChainMigrationFailed": MessageLookupByLibrary.simpleMessage(
      "기존 체인을 변환하지 못해 원래 설정을 유지했습니다.",
    ),
    "domainName": MessageLookupByLibrary.simpleMessage("도메인"),
    "domainNameCollision": m55,
    "domainNoEntryDirectFallback": MessageLookupByLibrary.simpleMessage(
      "입구 노드 목록이 비어 있습니다. 직접 연결로 자동 전환할 수 없습니다.",
    ),
    "domainNoExit": MessageLookupByLibrary.simpleMessage("출구 노드가 설정되지 않았습니다."),
    "domainNoExitRelayWorks": MessageLookupByLibrary.simpleMessage(
      "출구 노드가 설정되지 않았습니다. 중계까지의 체인은 연결됩니다.",
    ),
    "domainNodeAuthFailed": m56,
    "domainNodeHandshakeFailed": m57,
    "domainNodeMissing": m58,
    "domainNodeTimeout": m59,
    "domainNotTested": MessageLookupByLibrary.simpleMessage("검사하지 않음"),
    "domainObserved": MessageLookupByLibrary.simpleMessage("관측됨"),
    "domainProbeCancelled": MessageLookupByLibrary.simpleMessage(
      "검사가 취소되었습니다.",
    ),
    "domainProbeCompleted": MessageLookupByLibrary.simpleMessage("검사 완료"),
    "domainProbeException": m60,
    "domainProbeTopologyInvalid": m61,
    "domainProfileNoNodes": MessageLookupByLibrary.simpleMessage(
      "프로필에 사용 가능한 노드가 없어 체인 설정을 적용할 수 없습니다.",
    ),
    "domainProfileNodeMissing": m62,
    "domainProviderMissing": m63,
    "domainProxyCycle": m64,
    "domainRelayCheckHint": MessageLookupByLibrary.simpleMessage(
      "중계 노드와 설정을 확인하거나 다른 중계를 선택하세요.",
    ),
    "domainRelayHealthy": MessageLookupByLibrary.simpleMessage("중계 연결이 정상입니다."),
    "domainRelayIpHidden": MessageLookupByLibrary.simpleMessage(
      "중계 트래픽은 터널 내부에 있어 출구 IP를 별도로 관측할 수 없습니다.",
    ),
    "domainRelayRole": MessageLookupByLibrary.simpleMessage("중계 노드"),
    "domainRequestNoResponse": MessageLookupByLibrary.simpleMessage(
      "요청 시간이 초과되었거나 응답이 없습니다.",
    ),
    "domainResidentialAuthFailed": MessageLookupByLibrary.simpleMessage(
      "프록시가 인증을 거부했습니다. 계정 정보와 제공자 접근 권한을 확인하세요.",
    ),
    "domainResidentialCertificateError": MessageLookupByLibrary.simpleMessage(
      "TLS 핸드셰이크 또는 인증서 검증에 실패했습니다.",
    ),
    "domainResidentialHosted": MessageLookupByLibrary.simpleMessage(
      "프록시가 작동하며 IP 데이터 소스가 출구를 데이터 센터 또는 프록시로 분류합니다.",
    ),
    "domainResidentialInvalidInput": MessageLookupByLibrary.simpleMessage(
      "주소, 포트 또는 인증 형식이 잘못되었습니다. SOCKS5 사용자 이름과 비밀번호는 각각 UTF-8 기준 1~255바이트여야 합니다.",
    ),
    "domainResidentialInvalidResponse": MessageLookupByLibrary.simpleMessage(
      "출구 IP 조회 서비스가 잘못된 응답을 반환했습니다. 나중에 다시 시도하세요.",
    ),
    "domainResidentialMismatch": MessageLookupByLibrary.simpleMessage(
      "프록시는 작동하지만 출구 IP가 예상 IP와 다릅니다.",
    ),
    "domainResidentialProtocolError": MessageLookupByLibrary.simpleMessage(
      "프록시 프로토콜 응답이 잘못되었습니다. 프로토콜과 포트를 확인하세요.",
    ),
    "domainResidentialTargetFailed": MessageLookupByLibrary.simpleMessage(
      "프록시가 검사 대상에 연결할 수 없습니다.",
    ),
    "domainResidentialTimeout": MessageLookupByLibrary.simpleMessage(
      "검사 시간이 초과되었습니다. 네트워크를 확인하거나 나중에 다시 시도하세요.",
    ),
    "domainResidentialUnreachable": MessageLookupByLibrary.simpleMessage(
      "연결에 실패했거나 상대 측이 연결을 닫아 검사를 완료하지 못했습니다.",
    ),
    "domainResidentialUnsupported": MessageLookupByLibrary.simpleMessage(
      "이 검사는 SOCKS5와 HTTP Basic을 지원합니다. 다른 프로토콜은 코어 노드 검사를 사용하세요.",
    ),
    "domainResidentialUsable": MessageLookupByLibrary.simpleMessage(
      "프록시가 작동하며 HTTPS로 출구 IP를 확인했습니다.",
    ),
    "domainRetryAttempt": m65,
    "domainRetryFailed": m66,
    "domainRetryWait": m67,
    "domainTargetAmazon": MessageLookupByLibrary.simpleMessage("해외 쇼핑 및 결제"),
    "domainTargetCloudflare": MessageLookupByLibrary.simpleMessage(
      "기본 네트워크 및 CDN 연결",
    ),
    "domainTargetGoogle": MessageLookupByLibrary.simpleMessage(
      "Google 검색 및 기본 서비스",
    ),
    "domainTargetOpenai": MessageLookupByLibrary.simpleMessage(
      "ChatGPT 및 언어 모델 서비스",
    ),
    "domainTargetTiktok": MessageLookupByLibrary.simpleMessage(
      "짧은 동영상 및 소셜 미디어",
    ),
    "domainTargetYoutube": MessageLookupByLibrary.simpleMessage(
      "4K 스트리밍 및 오디오/비디오 전송",
    ),
    "domainTargetsLimited": m68,
    "domainTargetsReachable": MessageLookupByLibrary.simpleMessage(
      "검사 대상에 연결할 수 있습니다. 서비스 계정 접근과 주거용 IP 속성은 별도로 확인해야 합니다.",
    ),
    "domainTargetsUnreachable": MessageLookupByLibrary.simpleMessage(
      "모든 대상 서비스에 연결할 수 없습니다. 입구와 출구 프록시를 확인하고 편집 화면에서 계정과 출구를 검사하세요.",
    ),
    "domainThreeHop": MessageLookupByLibrary.simpleMessage("3홉 모드"),
    "domainTooManyChains": MessageLookupByLibrary.simpleMessage(
      "출구 그룹에서 너무 많은 체인이 생성됩니다. 그룹을 줄이거나 단일 노드를 선택하세요.",
    ),
    "domainTopologyValid": MessageLookupByLibrary.simpleMessage(
      "체인 토폴로지가 유효합니다.",
    ),
    "domainTransportOkHint": MessageLookupByLibrary.simpleMessage(
      "프록시 전송이 정상입니다. 공인 IP를 보려면 IP 조회 서비스 연결을 확인하세요.",
    ),
    "domainTwoHop": MessageLookupByLibrary.simpleMessage("2홉 모드"),
    "domainUnavailable": MessageLookupByLibrary.simpleMessage("사용 불가"),
    "domainUnconfigured": MessageLookupByLibrary.simpleMessage("설정되지 않음"),
    "domainUpstreamFailed": MessageLookupByLibrary.simpleMessage(
      "상위 홉 장애로 종단 간 연결을 설정할 수 없습니다.",
    ),
    "domainUpstreamInterrupted": m69,
    "domainWaitUpstream": MessageLookupByLibrary.simpleMessage(
      "상위 홉 검사 완료 대기 중…",
    ),
    "domainWarning": MessageLookupByLibrary.simpleMessage("경고"),
    "domainWarpApplyFailed": MessageLookupByLibrary.simpleMessage(
      "WARP 설정을 적용하지 못했습니다. 다시 시도하세요.",
    ),
    "domainWarpCheckFailed": m70,
    "domainWarpDirectHint": MessageLookupByLibrary.simpleMessage(
      "현재 네트워크에서 입구 프록시 없이 WARP에 직접 연결합니다.",
    ),
    "domainWarpEntryEmpty": MessageLookupByLibrary.simpleMessage(
      "WARP 입구 노드 목록이 비어 있습니다.",
    ),
    "domainWarpEntryInvalid": m71,
    "domainWarpNameConflict": MessageLookupByLibrary.simpleMessage(
      "생성된 WARP 이름이 기존 설정과 충돌합니다.",
    ),
    "domainWarpNeedConfig": MessageLookupByLibrary.simpleMessage(
      "먼저 WARP 설정을 생성하세요.",
    ),
    "domainWarpRegistrationHttp": m72,
    "domainWarpRegistrationInvalid": MessageLookupByLibrary.simpleMessage(
      "WARP 등록 응답이 불완전하여 원래 설정을 유지했습니다.",
    ),
    "domainWarpRegistrationTimeout": MessageLookupByLibrary.simpleMessage(
      "WARP 등록 시간이 초과되었습니다. 네트워크를 확인하고 다시 시도하세요.",
    ),
    "domainWarpServiceRequired": MessageLookupByLibrary.simpleMessage(
      "WARP를 검사하기 전에 서비스를 시작하세요.",
    ),
    "domainWarpStartFirst": MessageLookupByLibrary.simpleMessage(
      "먼저 서비스를 시작하고 WARP를 활성화하세요.",
    ),
    "domainWarpTunnelFailed": MessageLookupByLibrary.simpleMessage(
      "WARP 터널을 연결하지 못했습니다.",
    ),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("더블 바운스"),
    "downLabel": MessageLookupByLibrary.simpleMessage("다운로드"),
    "download": MessageLookupByLibrary.simpleMessage("다운로드"),
    "downloadAndInstall": MessageLookupByLibrary.simpleMessage("다운로드 및 설치"),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("절전 모드 연동"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "시스템 Doze 절전 모드와 동기화",
    ),
    "duplicateNodeSkipped": MessageLookupByLibrary.simpleMessage(
      "중복된 노드 이름을 건너뛰었습니다(이름은 고유해야 합니다)",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("편집"),
    "editTunnel": MessageLookupByLibrary.simpleMessage("포워딩 편집"),
    "emptyLandingTip": MessageLookupByLibrary.simpleMessage(
      "랜딩 주거용 노드가 없습니다. 주요 주거용 IP 제공업체(IPRoyal, LunaProxy, Oxylabs 등)의 일반 형식을 한 번에 붙여넣어 가져올 수 있습니다.",
    ),
    "emptyTip": m73,
    "enableChainProxy": MessageLookupByLibrary.simpleMessage("체인 프록시 사용"),
    "enableChainProxyDesc": MessageLookupByLibrary.simpleMessage(
      "입구 노드를 경유해 출구 프록시에 연결하여 네트워크 제한을 우회하면서 주거용 IP 출구를 유지합니다",
    ),
    "enableCrashReport": MessageLookupByLibrary.simpleMessage("크래시 분석"),
    "enableCrashReportDesc": MessageLookupByLibrary.simpleMessage(
      "필요 시 앱 크래시 로그 전송",
    ),
    "enableOverride": MessageLookupByLibrary.simpleMessage("오버라이드 활성화"),
    "enableProfileChain": MessageLookupByLibrary.simpleMessage(
      "이 구독의 그룹 체인 프록시 사용",
    ),
    "enableProfileChainDesc": MessageLookupByLibrary.simpleMessage(
      "사전 프록시 중계 홉과 최종 랜딩 출구 구성을 지원합니다",
    ),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("속도 표시"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "메뉴 막대에 업로드 및 다운로드 속도 표시",
    ),
    "enableUdpForwarding": MessageLookupByLibrary.simpleMessage("UDP 포워딩 사용"),
    "enableUdpOverTcp": MessageLookupByLibrary.simpleMessage(
      "UDP over TCP (UoT)",
    ),
    "encryptBackup": MessageLookupByLibrary.simpleMessage("백업 암호화"),
    "encryptBackupDesc": MessageLookupByLibrary.simpleMessage(
      "AES-256-GCM으로 백업 내용을 암호화합니다. 비밀번호는 저장되지 않으며, 분실 시 복원할 수 없습니다",
    ),
    "endpointIndependentNat": MessageLookupByLibrary.simpleMessage("NAT 향상"),
    "endpointIndependentNatConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "Endpoint-Independent NAT를 활성화하면 성능이 약간 저하될 수 있습니다. 필요한 경우에만 설정하세요",
    ),
    "endpointIndependentNatDesc": MessageLookupByLibrary.simpleMessage(
      "UDP / P2P 앱의 네트워크 환경 최적화",
    ),
    "entries": MessageLookupByLibrary.simpleMessage("개 항목"),
    "exclude": MessageLookupByLibrary.simpleMessage("최근 앱 목록에서 숨기기"),
    "excludeChina": MessageLookupByLibrary.simpleMessage("중국 트래픽 제외"),
    "excludeChinaDesc": MessageLookupByLibrary.simpleMessage(
      "전면 차단 대신 중국 QUIC 트래픽 허용",
    ),
    "excludeDesc": MessageLookupByLibrary.simpleMessage("최근 실행 앱 목록에서 앱 숨기기"),
    "existsTip": m74,
    "exit": MessageLookupByLibrary.simpleMessage("종료"),
    "expand": MessageLookupByLibrary.simpleMessage("표준"),
    "experimental": MessageLookupByLibrary.simpleMessage("실험적 기능"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage(
      "실험적 설정 (주의해서 사용하세요)",
    ),
    "expirationTime": MessageLookupByLibrary.simpleMessage("만료 시간"),
    "expired": MessageLookupByLibrary.simpleMessage("만료됨"),
    "export": MessageLookupByLibrary.simpleMessage("내보내기"),
    "exportFile": MessageLookupByLibrary.simpleMessage("파일 내보내기"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("로그 내보내기"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("내보내기 성공"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("익스프레시브"),
    "externalController": MessageLookupByLibrary.simpleMessage("외부 제어"),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "온라인 포트를 통해 코어 제어",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("외부 링크"),
    "externalResources": MessageLookupByLibrary.simpleMessage("외부 리소스"),
    "extraBackupInvalidProfile": MessageLookupByLibrary.simpleMessage(
      "프로필이 설정 사전 검사를 통과하지 못했습니다.",
    ),
    "extraBackupInvalidSettingsSchema": MessageLookupByLibrary.simpleMessage(
      "저장된 설정이 지원되는 형식과 일치하지 않습니다.",
    ),
    "extraBackupMissingAggregateSource": MessageLookupByLibrary.simpleMessage(
      "집계 설정이 참조하는 프로필이 없습니다.",
    ),
    "extraBackupMissingBackground": MessageLookupByLibrary.simpleMessage(
      "사용자 지정 페이지 배경 이미지가 없습니다.",
    ),
    "extraBackupMissingChainProfile": MessageLookupByLibrary.simpleMessage(
      "체인이 참조하는 프로필이 없습니다.",
    ),
    "extraBackupMissingCurrentAggregate": MessageLookupByLibrary.simpleMessage(
      "선택한 집계 설정이 없습니다.",
    ),
    "extraBackupMissingCurrentProfile": MessageLookupByLibrary.simpleMessage(
      "선택한 프로필이 이 백업에 없습니다.",
    ),
    "extraBackupMissingCurrentScript": MessageLookupByLibrary.simpleMessage(
      "선택한 스크립트가 없습니다.",
    ),
    "extraBackupMissingDecryptionKey": MessageLookupByLibrary.simpleMessage(
      "암호화된 프로필의 복호화 키가 저장되어 있지 않습니다.",
    ),
    "extraBackupMissingLocalProvider": MessageLookupByLibrary.simpleMessage(
      "로컬 파일 제공자가 필요한 경로에 포함되어 있지 않습니다.",
    ),
    "extraBackupMissingOverrideProfile": MessageLookupByLibrary.simpleMessage(
      "로컬 노드 재정의가 참조하는 프로필이 없습니다.",
    ),
    "extraBackupMissingProfile": MessageLookupByLibrary.simpleMessage(
      "프로필 본문이 없습니다.",
    ),
    "extraBackupMissingScript": MessageLookupByLibrary.simpleMessage(
      "스크립트 본문이 없어 완전히 복원할 수 없습니다.",
    ),
    "extraBrandAqua": MessageLookupByLibrary.simpleMessage("아쿠아"),
    "extraBrandBlueNight": MessageLookupByLibrary.simpleMessage("푸른 밤"),
    "extraBrandClassic": MessageLookupByLibrary.simpleMessage("클래식"),
    "extraBrandMinimalF": MessageLookupByLibrary.simpleMessage("미니멀 F"),
    "extraBrandOfficial": MessageLookupByLibrary.simpleMessage("공식"),
    "extraBrandOrbitF": MessageLookupByLibrary.simpleMessage("궤도 F"),
    "extraBrandOutlineF": MessageLookupByLibrary.simpleMessage("윤곽 F"),
    "extraBrandPremium": MessageLookupByLibrary.simpleMessage("프리미엄"),
    "extraBrandSky": MessageLookupByLibrary.simpleMessage("하늘"),
    "extraBrandSpeed": MessageLookupByLibrary.simpleMessage("스피드"),
    "extraBrandSunset": MessageLookupByLibrary.simpleMessage("일몰"),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("페이딩 서클"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("페이딩 포 스퀘어"),
    "failover": MessageLookupByLibrary.simpleMessage("장애 조치"),
    "failoverEnableFirst": MessageLookupByLibrary.simpleMessage(
      "먼저 체인 프록시를 사용 설정하세요",
    ),
    "failoverFailed": m75,
    "failoverInProgress": MessageLookupByLibrary.simpleMessage("장애 조치 실행 중..."),
    "failoverManualHint": MessageLookupByLibrary.simpleMessage(
      "체인 이상 감지 시 수동으로 예비 후보 노드로 전환할 수 있습니다",
    ),
    "failoverNoCandidates": MessageLookupByLibrary.simpleMessage(
      "아직 사용 가능한 예비 후보 노드가 설정되지 않았습니다",
    ),
    "failoverNoCandidatesAdvice": MessageLookupByLibrary.simpleMessage(
      "위에서 최소 하나의 역할에 예비 후보 노드를 추가한 후 다시 시도하세요",
    ),
    "failoverSuccess": m76,
    "failoverTrigger": MessageLookupByLibrary.simpleMessage("즉시 장애 조치"),
    "failoverTriggerReason": MessageLookupByLibrary.simpleMessage(
      "사용자가 수동으로 장애 조치 실행",
    ),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage("FakeIP 필터 모드"),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "FakeIP 필터 동작 모드 지정",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("FakeIP 필터 목록"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("FakeIP 범위"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("FakeIPv6 범위"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("FakeIP TTL"),
    "fallback": MessageLookupByLibrary.simpleMessage("폴백 DNS"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage("폴백 동시 쿼리"),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "기본 DNS와 폴백 DNS 동시 조회",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage("주로 해외 도메인 해석에 사용"),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("폴백 필터"),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("FCM 최적화"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "FCM 직접 연결 시 네트워크 안정성 향상",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "FCM 연결은 기기 환경에 따라 달라집니다. 테스트 결과는 참고용입니다. 정확한 측정을 위해 \'VPN 우회 허용\' 옵션을 끄세요",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("피델리티"),
    "fieldAbuse": MessageLookupByLibrary.simpleMessage("악용 신고"),
    "fieldAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "fieldBlocklists": MessageLookupByLibrary.simpleMessage("블랙리스트"),
    "fieldMarkers": MessageLookupByLibrary.simpleMessage("위험 표시"),
    "fieldNativeType": MessageLookupByLibrary.simpleMessage("네이티브 IP"),
    "fieldScenarios": MessageLookupByLibrary.simpleMessage("시나리오별 점수"),
    "fieldScore": MessageLookupByLibrary.simpleMessage("순도 점수"),
    "fieldUnknownNotes": MessageLookupByLibrary.simpleMessage("확인 불가"),
    "fieldUsageType": MessageLookupByLibrary.simpleMessage("사용 유형"),
    "file": MessageLookupByLibrary.simpleMessage("파일"),
    "fileDesc": MessageLookupByLibrary.simpleMessage("로컬 프로필 파일 업로드"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "파일이 수정되었습니다. 저장하시겠습니까?",
    ),
    "filterAll": MessageLookupByLibrary.simpleMessage("전체"),
    "filterError": MessageLookupByLibrary.simpleMessage("비정상/미측정"),
    "filterHealthy": MessageLookupByLibrary.simpleMessage("사용 가능만"),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage("시스템 앱 제외"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("프로세스 검색"),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "활성화 시 프로세스 매칭 검색 가능",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("표시됨"),
    "followMainSelector": MessageLookupByLibrary.simpleMessage(
      "현재 노드 선택 그룹 따르기(권장)",
    ),
    "fontFamily": MessageLookupByLibrary.simpleMessage("글꼴"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("강제 DNS 매핑"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "DNS 쿼리 결과를 연결에 강제 매핑",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("강제 스니핑 도메인"),
    "forceGCDesc": MessageLookupByLibrary.simpleMessage(
      "코어 메모리 가비지 컬렉션을 강제 실행하시겠습니까? (실험적 기능)",
    ),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage("강제 가비지 컬렉션"),
    "formatError": MessageLookupByLibrary.simpleMessage("형식이 올바른지 확인해 주세요"),
    "fourColumns": MessageLookupByLibrary.simpleMessage("4열"),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("프루트 샐러드"),
    "general": MessageLookupByLibrary.simpleMessage("일반"),
    "generalCardCoreDesc": MessageLookupByLibrary.simpleMessage(
      "외부 컨트롤러를 꺼도 코어가 루프백 주소에서 계속 수신합니다.",
    ),
    "generalCardCoreTitle": MessageLookupByLibrary.simpleMessage(
      "로컬 컨트롤러 항상 켜기",
    ),
    "generalDesc": MessageLookupByLibrary.simpleMessage("글로벌 일반 설정 변경"),
    "generalKeepService": MessageLookupByLibrary.simpleMessage(
      "코어 재시작 중 서비스 유지",
    ),
    "generalKeepServiceDesc": MessageLookupByLibrary.simpleMessage(
      "끔: 서비스가 코어를 따르며 알림에 잠시 끊김이 표시됩니다",
    ),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage("개인키에서 생성"),
    "generateSecret": MessageLookupByLibrary.simpleMessage("생성"),
    "geoData": MessageLookupByLibrary.simpleMessage("Geo 데이터"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage("GEO 절전 메모리"),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "메모리 사용량이 적은 GEO 로더 사용",
    ),
    "geodataUse": MessageLookupByLibrary.simpleMessage("GEO로드"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("GeoIP 코드"),
    "getOriginRules": MessageLookupByLibrary.simpleMessage("원래 규칙 가져오기"),
    "global": MessageLookupByLibrary.simpleMessage("글로벌"),
    "go": MessageLookupByLibrary.simpleMessage("이동"),
    "goDownload": MessageLookupByLibrary.simpleMessage("다운로드 이동"),
    "groupName": MessageLookupByLibrary.simpleMessage("그룹 이름"),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("글꼴 복구"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage(
      "표시 이상 해결을 위해 내장 글꼴 사용",
    ),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("수정 사항을 캐시하시겠습니까?"),
    "healthCheck": MessageLookupByLibrary.simpleMessage("가용성 검사"),
    "healthCheckAll": MessageLookupByLibrary.simpleMessage("전체 항목 검사"),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage("타임아웃 시간"),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "노드 상태 점검 타임아웃 시간",
    ),
    "healthError": MessageLookupByLibrary.simpleMessage("비정상·사용 불가"),
    "healthHealthy": MessageLookupByLibrary.simpleMessage("정상·사용 가능"),
    "healthReport": MessageLookupByLibrary.simpleMessage("주거용 IP 연결성 보고서"),
    "healthUntested": MessageLookupByLibrary.simpleMessage("미검사"),
    "healthWarning": MessageLookupByLibrary.simpleMessage("일부 제한"),
    "heapObjects": MessageLookupByLibrary.simpleMessage("힙 객체"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage("시간 초과 노드 숨기기"),
    "hideTimeoutProxiesDesc": MessageLookupByLibrary.simpleMessage(
      "지난 지연 테스트가 시간 초과된 노드를 표시하지 않습니다",
    ),
    "highPriority": MessageLookupByLibrary.simpleMessage("높은 우선순위"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "메인 프로세스 및 코어 프로세스 우선순위 상향",
    ),
    "highRefreshRate": MessageLookupByLibrary.simpleMessage("고주사율"),
    "highRefreshRateDesc": MessageLookupByLibrary.simpleMessage(
      "디스플레이 최대 주사율 지원 활성화",
    ),
    "hop": MessageLookupByLibrary.simpleMessage("입구 노드"),
    "host": MessageLookupByLibrary.simpleMessage("호스트"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage("현재 프로필 Hosts 추가"),
    "hotkeyBindingFailed": MessageLookupByLibrary.simpleMessage(
      "단축키를 등록할 수 없습니다. 키 충돌 또는 데스크톱 제한을 확인하세요.",
    ),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage("단축키 충돌"),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage("단축키 관리"),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage(
      "키보드로 애플리케이션 제어",
    ),
    "hours": m77,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage("HTTP 포트 스니핑"),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("ICMP 포워딩"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "활성화 시 ICMP Ping 지원",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("이미지"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage("이미지 설정"),
    "iconStyle": MessageLookupByLibrary.simpleMessage("아이콘 스타일"),
    "import": MessageLookupByLibrary.simpleMessage("가져오기"),
    "importFailed": MessageLookupByLibrary.simpleMessage("가져오기 실패"),
    "importFile": MessageLookupByLibrary.simpleMessage("파일에서 가져오기"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("코드로 가져오기"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("URL에서 가져오기"),
    "importShareLinks": MessageLookupByLibrary.simpleMessage("공유 링크 가져오기"),
    "importSuccessCount": m78,
    "importUrl": MessageLookupByLibrary.simpleMessage("URL에서 가져오기"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("무제한"),
    "inheritDefaultDialer": MessageLookupByLibrary.simpleMessage(
      "전역 기본 입구 노드 사용",
    ),
    "init": MessageLookupByLibrary.simpleMessage("초기화"),
    "injectionAuto": MessageLookupByLibrary.simpleMessage("자동 선택"),
    "injectionCustom": MessageLookupByLibrary.simpleMessage("직접 선택"),
    "injectionGroups": MessageLookupByLibrary.simpleMessage("대상 그룹"),
    "injectionGroupsHint": MessageLookupByLibrary.simpleMessage(
      "현재 프로필에만 적용됩니다. 그룹에 추가하지 않으려면 모두 선택 해제한 후 확인하세요.",
    ),
    "injectionNone": MessageLookupByLibrary.simpleMessage("추가 안 함"),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage(
      "올바른 단축키를 입력하세요",
    ),
    "inputProxyTextHint": MessageLookupByLibrary.simpleMessage(
      "주거용 IP 정보를 붙여넣으세요. 예:\n198.51.100.1:8000:username:password\n또는 socks5://user:pass@198.51.100.1:8000\n여러 줄 일괄 붙여넣기 지원",
    ),
    "installPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "시스템 설정에서 Fluxora의 앱 설치를 허용한 뒤 다시 시도하세요",
    ),
    "installTime": MessageLookupByLibrary.simpleMessage("설치 시간"),
    "installerHelperStateUnknown": MessageLookupByLibrary.simpleMessage(
      "기존 Fluxora 도우미 서비스의 설정을 읽을 수 없어 설치가 중지되었습니다. 복사된 파일은 없습니다.",
    ),
    "installerLegacyHelperDetected": m79,
    "installerManagedHelperDetected": MessageLookupByLibrary.simpleMessage(
      "이 설치 프로그램은 기존의 보호된 Fluxora 도우미 서비스를 업데이트할 수 없습니다. 파일을 복사하기 전에 설치가 중지되었습니다.\n\n기존 서비스 실행 파일:",
    ),
    "installerRemoveUserDataPrompt": MessageLookupByLibrary.simpleMessage(
      "모든 사용자 데이터를 삭제하시겠습니까?\n\n다음 항목이 삭제됩니다:\n• 구성 파일\n• 프로필 및 구독\n• 설정 및 환경설정\n• 레지스트리 항목\n\n이 작업은 되돌릴 수 없습니다.",
    ),
    "installerShuttingDownRunningApp": m80,
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("스마트 선택"),
    "internet": MessageLookupByLibrary.simpleMessage("인터넷"),
    "interval": MessageLookupByLibrary.simpleMessage("간격"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage("인트라넷 및 게이트웨이"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("내부 IP"),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage(
      "유효하지 않은 IP 또는 CIDR 형식입니다",
    ),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP 주소"),
    "ipCheckCoreNotReady": MessageLookupByLibrary.simpleMessage(
      "코어가 준비되지 않았습니다",
    ),
    "ipCheckTimeout": MessageLookupByLibrary.simpleMessage("노드가 응답하지 않습니다"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage("표시 전환"),
    "ipInfoFieldsTitle": MessageLookupByLibrary.simpleMessage("표시할 정보"),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage("IP 표시 숨기기"),
    "ipRiskAbuse": MessageLookupByLibrary.simpleMessage("악용 신고"),
    "ipRiskBlocklists": MessageLookupByLibrary.simpleMessage("차단 목록"),
    "ipRiskBogon": MessageLookupByLibrary.simpleMessage("예약 주소"),
    "ipRiskEnable": MessageLookupByLibrary.simpleMessage("조회 사용"),
    "ipRiskFactors": MessageLookupByLibrary.simpleMessage("점수 요인"),
    "ipRiskFailed": MessageLookupByLibrary.simpleMessage("조회 실패"),
    "ipRiskFieldsTitle": MessageLookupByLibrary.simpleMessage("표시 항목 사용자 지정"),
    "ipRiskHosting": MessageLookupByLibrary.simpleMessage("호스팅/데이터센터"),
    "ipRiskIntel": MessageLookupByLibrary.simpleMessage("IP 위험 정보"),
    "ipRiskLimits": MessageLookupByLibrary.simpleMessage("이 데이터로 알 수 없는 것"),
    "ipRiskMobile": MessageLookupByLibrary.simpleMessage("모바일"),
    "ipRiskNativeType": MessageLookupByLibrary.simpleMessage("네이티브 IP"),
    "ipRiskNoPublicReport": MessageLookupByLibrary.simpleMessage(
      "이 주소는 IPure에서 익명으로 열람할 수 있는 보고서가 없습니다.",
    ),
    "ipRiskNotFlagged": MessageLookupByLibrary.simpleMessage("발견되지 않음"),
    "ipRiskOpenReport": MessageLookupByLibrary.simpleMessage("전체 보고서 열기"),
    "ipRiskPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "조회할 때 IP 주소가 IPure／IPQuery로 전송됩니다.",
    ),
    "ipRiskProxy": MessageLookupByLibrary.simpleMessage("프록시"),
    "ipRiskPublicReportNote": MessageLookupByLibrary.simpleMessage(
      "공개 위험 정보를 가져왔습니다. 순도 및 용도별 점수는 제공되지 않습니다.",
    ),
    "ipRiskRateLimited": MessageLookupByLibrary.simpleMessage(
      "조회 한도를 초과했습니다. 잠시 후 다시 시도하세요.",
    ),
    "ipRiskRelay": MessageLookupByLibrary.simpleMessage("릴레이"),
    "ipRiskScenarios": MessageLookupByLibrary.simpleMessage("시나리오별 점수"),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage("제공자 순도 점수"),
    "ipRiskSearchEngineBot": MessageLookupByLibrary.simpleMessage("검색 엔진 봇"),
    "ipRiskStale": MessageLookupByLibrary.simpleMessage("오래된 데이터(실시간 아님)"),
    "ipRiskTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipRiskUnknownNotes": MessageLookupByLibrary.simpleMessage("확인 불가 항목"),
    "ipRiskVerdict": MessageLookupByLibrary.simpleMessage("제공자 평가"),
    "ipRiskVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP / 서브넷 마스크"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("활성화 시 IPv6 트래픽 수신 허용"),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage("IPv6 인바운드 허용"),
    "isp": MessageLookupByLibrary.simpleMessage("통신사"),
    "itemsCount": m81,
    "jcLabel": MessageLookupByLibrary.simpleMessage("Jc (정크 패킷 수)"),
    "juicityPassword": MessageLookupByLibrary.simpleMessage(
      "Juicity 비밀번호 (위에 UUID 입력)",
    ),
    "just": MessageLookupByLibrary.simpleMessage("방금 전"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "TCP Keep-Alive 간격",
    ),
    "key": MessageLookupByLibrary.simpleMessage("키"),
    "lanShareAddress": MessageLookupByLibrary.simpleMessage("LAN 공유 주소"),
    "landingProxies": MessageLookupByLibrary.simpleMessage("랜딩 주거용 노드"),
    "landingProxyOptionCustom": MessageLookupByLibrary.simpleMessage(
      "✏️ 랜딩 노드 이름 수동 입력...",
    ),
    "landingProxyOptionNone": MessageLookupByLibrary.simpleMessage(
      "없음 (구독 노드를 최종 출구로 사용)",
    ),
    "landingProxySectionDesc": MessageLookupByLibrary.simpleMessage(
      "구독 노드를 사전 프록시 홉으로 삼고 최종적으로 이 노드를 출구로 사용합니다. 공항 IP 숨기기, WARP 중첩으로 차단 회피, AI 및 스트리밍 차단 해제에 사용할 수 있습니다.",
    ),
    "landingProxySectionTitle": MessageLookupByLibrary.simpleMessage(
      "2. 랜딩 프록시",
    ),
    "language": MessageLookupByLibrary.simpleMessage("언어"),
    "lastEdit": MessageLookupByLibrary.simpleMessage("마지막 수정"),
    "layout": MessageLookupByLibrary.simpleMessage("레이아웃"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("좌클릭"),
    "legacyBackup": MessageLookupByLibrary.simpleMessage("이전 형식 백업"),
    "light": MessageLookupByLibrary.simpleMessage("라이트"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("오리지널만"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("자동 줄바꿈"),
    "list": MessageLookupByLibrary.simpleMessage("목록"),
    "listen": MessageLookupByLibrary.simpleMessage("수신"),
    "local": MessageLookupByLibrary.simpleMessage("로컬"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage("로컬 파일로 데이터 백업"),
    "localFile": MessageLookupByLibrary.simpleMessage("로컬 파일"),
    "localIpLabel": MessageLookupByLibrary.simpleMessage("로컬 IP"),
    "localProxyOnly": MessageLookupByLibrary.simpleMessage("로컬 프록시만 사용"),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage("파일에서 데이터 복구"),
    "locate": MessageLookupByLibrary.simpleMessage("위치"),
    "log": MessageLookupByLibrary.simpleMessage("로그"),
    "logLevel": MessageLookupByLibrary.simpleMessage("로그 수준"),
    "logcat": MessageLookupByLibrary.simpleMessage("로그 캡처"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("활성화 시 로그 진입점 표시"),
    "logs": MessageLookupByLibrary.simpleMessage("로그"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("캡처된 로그 기록 보기"),
    "logsTest": MessageLookupByLibrary.simpleMessage("로그 테스트"),
    "loopback": MessageLookupByLibrary.simpleMessage("루프백 해제 도구"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage("UWP 앱 루프백 제한 해제"),
    "loopbackProtection": MessageLookupByLibrary.simpleMessage("루프백 보호"),
    "loopbackProtectionDesc": MessageLookupByLibrary.simpleMessage(
      "네트워크 오류로 인한 루프백 차단",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("여유있게"),
    "manualAddNode": MessageLookupByLibrary.simpleMessage("노드 수동 추가"),
    "manualEntry": MessageLookupByLibrary.simpleMessage("수동 입력"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("IP 다시 가져오기"),
    "maximize": MessageLookupByLibrary.simpleMessage("최대화"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("연결성 테스트"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "기본적으로 컬러 아이콘 표시",
    ),
    "mediaUnlockDetails": MessageLookupByLibrary.simpleMessage("연결성 테스트 상세"),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage("표시 설정"),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "IP 상세 정보 더 보기",
    ),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage("기타 설정"),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "위젯에 고정 표시할 항목을 최대 4개 선택할 수 있습니다",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "노드 변경 시 자동 새로고침",
    ),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "최대 4개 항목까지 선택할 수 있습니다",
    ),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("잠금 해제됨"),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage("메모리 및 런타임"),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("메모리 정보"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "표시되는 메모리 값은 코어 동적 힙 점유량이며, 전체 앱 메모리 통계가 아닙니다 (참고용).",
    ),
    "meshAddress": MessageLookupByLibrary.simpleMessage("로컬 IPv4/CIDR(선택)"),
    "meshAdvertiseTags": MessageLookupByLibrary.simpleMessage("광고 태그(선택 사항)"),
    "meshAdvertiseTagsHint": MessageLookupByLibrary.simpleMessage(
      "tag:이름 형식을 사용하고 한 줄에 하나씩 또는 쉼표로 구분하세요.",
    ),
    "meshApproval": MessageLookupByLibrary.simpleMessage("관리자 승인 대기 중"),
    "meshAuthKey": MessageLookupByLibrary.simpleMessage("Auth Key(선택 사항)"),
    "meshBackupBlocked": MessageLookupByLibrary.simpleMessage(
      "설정이나 구독에 키가 포함될 수 있습니다. 백업 암호화를 켠 후 내보내세요.",
    ),
    "meshBindingInvalid": MessageLookupByLibrary.simpleMessage(
      "현재 프로필에서 연결 설정을 사용할 수 없습니다. 구독 또는 그룹 선택을 수정하세요.",
    ),
    "meshCleanupPending": MessageLookupByLibrary.simpleMessage(
      "ID 정리가 대기 중입니다. Core가 다음 설정을 적용하면 계속됩니다.",
    ),
    "meshClearKey": MessageLookupByLibrary.simpleMessage("저장된 키 삭제"),
    "meshConfirmDelete": MessageLookupByLibrary.simpleMessage(
      "이 로컬 노드와 연결 설정을 삭제할까요?",
    ),
    "meshConfirmReset": MessageLookupByLibrary.simpleMessage(
      "기기 ID를 교체하고 인증 정보를 삭제할까요? 다시 승인을 받아야 할 수 있습니다.",
    ),
    "meshConnected": MessageLookupByLibrary.simpleMessage("Tailnet 참여 완료"),
    "meshConnecting": MessageLookupByLibrary.simpleMessage("연결 중"),
    "meshControlUrl": MessageLookupByLibrary.simpleMessage("제어 서버(HTTPS)"),
    "meshCreate": MessageLookupByLibrary.simpleMessage("메시 노드 추가"),
    "meshCredentialError": MessageLookupByLibrary.simpleMessage(
      "키를 확인하고 보안 저장소의 잠금을 해제한 후 다시 시도하세요.",
    ),
    "meshDenied": MessageLookupByLibrary.simpleMessage("컨트롤러에서 승인을 거부했습니다"),
    "meshDevices": MessageLookupByLibrary.simpleMessage("기기"),
    "meshDisconnected": MessageLookupByLibrary.simpleMessage("연결 안 됨"),
    "meshDnsNote": MessageLookupByLibrary.simpleMessage(
      "Tailnet IP를 사용하세요. 시스템 비공개 DNS를 유지하며 MagicDNS를 적용하지 않습니다.",
    ),
    "meshDuplicate": MessageLookupByLibrary.simpleMessage("노드 복제"),
    "meshEasyInvalid": MessageLookupByLibrary.simpleMessage(
      "네트워크 이름, 키, IPv4 및 고정 TCP 피어를 확인하세요.",
    ),
    "meshEasyNote": MessageLookupByLibrary.simpleMessage(
      "고정 IPv4의 암호화된 TCP 피어 하나만 지원합니다. 수신 대기 및 UDP 피어는 지원하지 않습니다.",
    ),
    "meshEmpty": MessageLookupByLibrary.simpleMessage(
      "로컬 노드에 사용할 네트워크를 선택하세요.",
    ),
    "meshEnabled": MessageLookupByLibrary.simpleMessage("이 노드 사용"),
    "meshExit": MessageLookupByLibrary.simpleMessage("고정 출구 노드"),
    "meshExitUnavailable": MessageLookupByLibrary.simpleMessage(
      "고정 출구 노드를 사용할 수 없습니다. 사용 가능한 출구를 직접 선택하거나 Tailnet만 사용하세요.",
    ),
    "meshFailed": MessageLookupByLibrary.simpleMessage("연결 실패"),
    "meshFront": MessageLookupByLibrary.simpleMessage("앞단 프록시"),
    "meshGroups": MessageLookupByLibrary.simpleMessage("연결할 정책 그룹"),
    "meshHostname": MessageLookupByLibrary.simpleMessage("기기 이름"),
    "meshInvalid": MessageLookupByLibrary.simpleMessage(
      "이름, HTTPS 서버, 서브넷 범위 및 연결 설정을 확인하세요.",
    ),
    "meshJoin": MessageLookupByLibrary.simpleMessage("네트워크 참여"),
    "meshJoined": MessageLookupByLibrary.simpleMessage("네트워크에 참여함"),
    "meshKeepKey": MessageLookupByLibrary.simpleMessage("비워 두면 저장된 키가 유지됩니다."),
    "meshLeave": MessageLookupByLibrary.simpleMessage("네트워크 나가기"),
    "meshLogin": MessageLookupByLibrary.simpleMessage("로그인"),
    "meshLogout": MessageLookupByLibrary.simpleMessage("로그아웃"),
    "meshNeedsLogin": MessageLookupByLibrary.simpleMessage("로그인 필요"),
    "meshNetworkId": MessageLookupByLibrary.simpleMessage("네트워크 ID(16자리 16진수)"),
    "meshNetworkName": MessageLookupByLibrary.simpleMessage("네트워크 이름"),
    "meshNetworkRoutes": MessageLookupByLibrary.simpleMessage("네트워크 경로"),
    "meshNetworkSecret": MessageLookupByLibrary.simpleMessage("네트워크 키"),
    "meshNoCore": MessageLookupByLibrary.simpleMessage(
      "서비스를 시작하면 프로토콜 지원을 확인할 수 있습니다.",
    ),
    "meshNoDevices": MessageLookupByLibrary.simpleMessage("사용 가능한 기기 없음"),
    "meshNoExit": MessageLookupByLibrary.simpleMessage("Tailnet만 사용"),
    "meshNoFront": MessageLookupByLibrary.simpleMessage("앞단 프록시 없음"),
    "meshNodeId": MessageLookupByLibrary.simpleMessage("노드 ID"),
    "meshOffline": MessageLookupByLibrary.simpleMessage("오프라인"),
    "meshOnline": MessageLookupByLibrary.simpleMessage("온라인"),
    "meshOpenLogin": MessageLookupByLibrary.simpleMessage("로그인 페이지 열기"),
    "meshOperationFailed": MessageLookupByLibrary.simpleMessage(
      "작업에 실패했습니다. 연결 설정, 앞단 프록시, 인증 정보를 확인하고 다시 시도하세요.",
    ),
    "meshPeer": MessageLookupByLibrary.simpleMessage("고정 TCP 피어"),
    "meshPeers": MessageLookupByLibrary.simpleMessage("피어"),
    "meshProfileCount": m82,
    "meshReset": MessageLookupByLibrary.simpleMessage("ID 초기화"),
    "meshRoutes": MessageLookupByLibrary.simpleMessage("허용할 서브넷 CIDR(한 줄에 하나)"),
    "meshRoutesNote": MessageLookupByLibrary.simpleMessage(
      "선택 사항입니다. 시스템 경로를 추가하지 않습니다. 나열된 서브넷 대상만 이 노드를 사용할 수 있습니다.",
    ),
    "meshScope": MessageLookupByLibrary.simpleMessage(
      "네트워크에 참여해도 모든 기기에 접근할 수 있는 것은 아닙니다. 현재 프록시 모드와 규칙이 적용됩니다.",
    ),
    "meshSingleActive": MessageLookupByLibrary.simpleMessage(
      "이 노드를 켜면 현재 메시 노드가 꺼집니다. 계속할까요?",
    ),
    "meshStartService": MessageLookupByLibrary.simpleMessage(
      "연결하려면 Fluxora 서비스를 시작하세요.",
    ),
    "meshTailnetNote": MessageLookupByLibrary.simpleMessage(
      "로그인하거나 인증 키를 사용하세요. 출구 노드를 고정할 수 있습니다.",
    ),
    "meshTimeout": MessageLookupByLibrary.simpleMessage(
      "작업 시간이 초과되었습니다. 수동으로 다시 시도할 수 있습니다.",
    ),
    "meshTitle": MessageLookupByLibrary.simpleMessage("메시 네트워크"),
    "meshUnsupported": MessageLookupByLibrary.simpleMessage(
      "현재 코어는 이 프로토콜을 지원하지 않습니다.",
    ),
    "meshWaitingPeer": MessageLookupByLibrary.simpleMessage("피어 연결 대기 중"),
    "meshZeroInvalid": MessageLookupByLibrary.simpleMessage(
      "유효한 16자리 16진수 네트워크 ID를 입력하세요.",
    ),
    "meshZeroNote": MessageLookupByLibrary.simpleMessage(
      "네트워크 ID로 참여하며 컨트롤러 승인이 필요할 수 있습니다. 시스템 어댑터는 생성되지 않습니다.",
    ),
    "messageTest": MessageLookupByLibrary.simpleMessage("메시지 테스트"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("테스트 메시지입니다."),
    "min": MessageLookupByLibrary.simpleMessage("최소"),
    "minimize": MessageLookupByLibrary.simpleMessage("최소화"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("종료 시 최소화"),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage("기본 창 닫기 동작 변경"),
    "minutes": m83,
    "mixedPort": MessageLookupByLibrary.simpleMessage("혼합 포트 (Mixed)"),
    "mode": MessageLookupByLibrary.simpleMessage("모드"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("모노크롬"),
    "months": m84,
    "more": MessageLookupByLibrary.simpleMessage("더보기"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage("상세 IP 정보"),
    "name": MessageLookupByLibrary.simpleMessage("이름"),
    "nameSort": MessageLookupByLibrary.simpleMessage("이름순 정렬"),
    "nameserver": MessageLookupByLibrary.simpleMessage("네임서버"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage("도메인 이름 해석에 사용"),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("네임서버 정책"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "특정 도메인용 DNS 정책 지정",
    ),
    "nativeAbout": MessageLookupByLibrary.simpleMessage("Fluxora 정보"),
    "nativeBringAllFront": MessageLookupByLibrary.simpleMessage("모두 앞으로 가져오기"),
    "nativeCapitalize": MessageLookupByLibrary.simpleMessage("첫 글자를 대문자로 변경"),
    "nativeCheckDocument": MessageLookupByLibrary.simpleMessage("지금 문서 검사"),
    "nativeCheckGrammar": MessageLookupByLibrary.simpleMessage("맞춤법과 문법 함께 검사"),
    "nativeCheckTyping": MessageLookupByLibrary.simpleMessage("입력하는 동안 맞춤법 검사"),
    "nativeCloseWindow": MessageLookupByLibrary.simpleMessage("윈도우 닫기"),
    "nativeCorrectSpelling": MessageLookupByLibrary.simpleMessage(
      "자동으로 맞춤법 수정",
    ),
    "nativeDataDetectors": MessageLookupByLibrary.simpleMessage("데이터 탐색기"),
    "nativeFind": MessageLookupByLibrary.simpleMessage("찾기"),
    "nativeFindNext": MessageLookupByLibrary.simpleMessage("다음 찾기"),
    "nativeFindPrevious": MessageLookupByLibrary.simpleMessage("이전 찾기"),
    "nativeFindReplace": MessageLookupByLibrary.simpleMessage("찾기 및 대치…"),
    "nativeFindSelection": MessageLookupByLibrary.simpleMessage("선택 부분으로 찾기"),
    "nativeFullScreen": MessageLookupByLibrary.simpleMessage("전체 화면 시작"),
    "nativeHelp": MessageLookupByLibrary.simpleMessage("도움말"),
    "nativeHide": MessageLookupByLibrary.simpleMessage("Fluxora 가리기"),
    "nativeHideOthers": MessageLookupByLibrary.simpleMessage("기타 가리기"),
    "nativeJumpSelection": MessageLookupByLibrary.simpleMessage("선택 부분으로 이동"),
    "nativeLowerCase": MessageLookupByLibrary.simpleMessage("소문자로 변경"),
    "nativePasteMatch": MessageLookupByLibrary.simpleMessage("붙여넣고 스타일 일치시킴"),
    "nativeQuit": MessageLookupByLibrary.simpleMessage("Fluxora 종료"),
    "nativeServices": MessageLookupByLibrary.simpleMessage("서비스"),
    "nativeShowAll": MessageLookupByLibrary.simpleMessage("모두 보기"),
    "nativeShowSpelling": MessageLookupByLibrary.simpleMessage("맞춤법 및 문법 보기"),
    "nativeShowSubstitutions": MessageLookupByLibrary.simpleMessage("대치 보기"),
    "nativeSmartCopy": MessageLookupByLibrary.simpleMessage("스마트 복사/붙여넣기"),
    "nativeSmartDashes": MessageLookupByLibrary.simpleMessage("스마트 대시"),
    "nativeSmartLinks": MessageLookupByLibrary.simpleMessage("스마트 링크"),
    "nativeSmartQuotes": MessageLookupByLibrary.simpleMessage("스마트 인용 부호"),
    "nativeSpeech": MessageLookupByLibrary.simpleMessage("말하기"),
    "nativeSpelling": MessageLookupByLibrary.simpleMessage("맞춤법"),
    "nativeSpellingGrammar": MessageLookupByLibrary.simpleMessage("맞춤법 및 문법"),
    "nativeStartSpeaking": MessageLookupByLibrary.simpleMessage("말하기 시작"),
    "nativeStopSpeaking": MessageLookupByLibrary.simpleMessage("말하기 중단"),
    "nativeSubstitutions": MessageLookupByLibrary.simpleMessage("대치"),
    "nativeTextReplacement": MessageLookupByLibrary.simpleMessage("텍스트 대치"),
    "nativeTransformations": MessageLookupByLibrary.simpleMessage("변환"),
    "nativeUpperCase": MessageLookupByLibrary.simpleMessage("대문자로 변경"),
    "nativeView": MessageLookupByLibrary.simpleMessage("보기"),
    "nativeWindow": MessageLookupByLibrary.simpleMessage("윈도우"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage("진동 피드백"),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "하단 탭 전환 시 진동 피드백",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("연결"),
    "navTools": MessageLookupByLibrary.simpleMessage("도구"),
    "network": MessageLookupByLibrary.simpleMessage("네트워크"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("네트워크 관련 설정 변경"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("네트워크 진단"),
    "networkDetectionUrl": MessageLookupByLibrary.simpleMessage("네트워크 감지 URL"),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "네트워크 오류가 발생했습니다. 나중에 다시 시도해 주세요",
    ),
    "networkEvidenceCaptureNewRequest": MessageLookupByLibrary.simpleMessage(
      "앱에서 새 요청을 시작한 뒤 새 연결을 확인하세요.",
    ),
    "networkEvidenceChainFailed": MessageLookupByLibrary.simpleMessage(
      "체인 탐지에서 실패가 보고되었습니다.",
    ),
    "networkEvidenceCode": MessageLookupByLibrary.simpleMessage("증거 코드"),
    "networkEvidenceDirect": MessageLookupByLibrary.simpleMessage(
      "관측된 경로는 DIRECT를 사용합니다.",
    ),
    "networkEvidenceInsufficient": MessageLookupByLibrary.simpleMessage(
      "이 연결의 경로를 확인하기에 증거가 부족합니다.",
    ),
    "networkEvidenceNoSnapshot": MessageLookupByLibrary.simpleMessage(
      "연결 스냅샷이 수집되지 않았습니다.",
    ),
    "networkEvidenceObserved": MessageLookupByLibrary.simpleMessage(
      "연결 경로가 관측되었습니다. 종단 간 연결 가능성은 확인되지 않았습니다.",
    ),
    "networkEvidenceRejected": MessageLookupByLibrary.simpleMessage(
      "관측된 정책이 이 연결을 거부했습니다.",
    ),
    "networkEvidenceReviewRule": MessageLookupByLibrary.simpleMessage(
      "예상과 다르면 일치한 규칙을 확인하세요.",
    ),
    "networkEvidenceSummary": MessageLookupByLibrary.simpleMessage("네트워크 증거"),
    "networkEvidenceTags": MessageLookupByLibrary.simpleMessage("증거 태그"),
    "networkEvidenceTimeout": MessageLookupByLibrary.simpleMessage(
      "체인 탐지가 시간 초과되었습니다.",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("네트워크 복구"),
    "networkFixClearFlag": MessageLookupByLibrary.simpleMessage("로컬 표시 지우기"),
    "networkFixConfirm": MessageLookupByLibrary.simpleMessage(
      "모든 사용자의 Windows 연결 확인 설정을 변경할까요? DNS 및 웹 검사, 타이머, 폴링 설정은 종료 후에도 유지됩니다. 끄면 Fluxora가 계속 관리하는 값만 복원합니다.",
    ),
    "networkFixDenied": MessageLookupByLibrary.simpleMessage(
      "관리자 권한이 거부되었거나 취소되었습니다.",
    ),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage(
      "시스템 네트워크 상태 아이콘 문제 복구",
    ),
    "networkFixExternal": MessageLookupByLibrary.simpleMessage(
      "다른 프로그램에서 변경한 설정은 유지했습니다.",
    ),
    "networkFixNoSnapshot": MessageLookupByLibrary.simpleMessage(
      "저장된 원래 값이 없어 Windows 설정을 변경하지 않았습니다.",
    ),
    "networkFixRecovery": MessageLookupByLibrary.simpleMessage(
      "설정이 변경되었거나 일부만 적용되었습니다. 남은 변경 사항을 복원한 후 다시 시도하세요.",
    ),
    "networkFixUnverified": MessageLookupByLibrary.simpleMessage(
      "Windows 연결 확인 설정을 검증할 수 없습니다.",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage("인터페이스"),
    "networkLabel": MessageLookupByLibrary.simpleMessage("전송 계층"),
    "networkMatch": MessageLookupByLibrary.simpleMessage("네트워크 일치"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "IP, CIDR 또는 Gateway:IP/CIDR 입력",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("네트워크 속도"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage("속도 알림"),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "알림 표시줄에 속도 및 구독 정보 표시",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("네트워크 유형"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("뉴트럴"),
    "noAnimation": MessageLookupByLibrary.simpleMessage("기본값"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage(
      "백업 파일을 찾을 수 없습니다",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("데이터가 없습니다"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("단축키 없음"),
    "noIcon": MessageLookupByLibrary.simpleMessage("아이콘 없음"),
    "noInfo": MessageLookupByLibrary.simpleMessage("정보 없음"),
    "noInvalidProxies": MessageLookupByLibrary.simpleMessage(
      "현재 사용 불가한 유효하지 않은 노드가 없습니다",
    ),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage("추가 정보가 없습니다"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("네트워크 없음"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("네트워크 미사용 앱"),
    "noNodesInGroup": MessageLookupByLibrary.simpleMessage("이 그룹에 아직 노드가 없습니다"),
    "noNodesInGroupHint": MessageLookupByLibrary.simpleMessage(
      "오른쪽 아래의 \"노드 수동 추가\" 또는 오른쪽 위의 \"링크 일괄 가져오기\"를 탭하세요",
    ),
    "noProfileInEffect": MessageLookupByLibrary.simpleMessage("활성 설정이 없습니다"),
    "noProxy": MessageLookupByLibrary.simpleMessage("프록시 없음"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage(
      "프로필을 생성하거나 유효한 프로필을 추가하세요",
    ),
    "noResolve": MessageLookupByLibrary.simpleMessage("IP 해동 안 함"),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage("상태를 가져올 수 없습니다"),
    "noUsageData": MessageLookupByLibrary.simpleMessage("사용량 통계 없음"),
    "nodeAdded": m85,
    "nodeAllProtocols": MessageLookupByLibrary.simpleMessage("모든 프로토콜"),
    "nodeCleanUnavailable": MessageLookupByLibrary.simpleMessage("사용 불가 설정 정리"),
    "nodeCleanUnavailableConfirm": m86,
    "nodeCleanUnavailableNone": MessageLookupByLibrary.simpleMessage(
      "정리할 실패 노드가 없습니다",
    ),
    "nodeCleanupDifferent": MessageLookupByLibrary.simpleMessage(
      "같은 엔드포인트의 다른 설정 유지",
    ),
    "nodeCleanupFailures": MessageLookupByLibrary.simpleMessage(
      "연속으로 두 번 테스트에 실패해야 합니다",
    ),
    "nodeCleanupIdentical": MessageLookupByLibrary.simpleMessage(
      "이름 외에는 설정이 동일함",
    ),
    "nodeCleanupKeep": MessageLookupByLibrary.simpleMessage("유지"),
    "nodeCleanupProtected": MessageLookupByLibrary.simpleMessage(
      "참조 중이거나 이름이 중복된 노드를 유지했습니다",
    ),
    "nodeCleanupRenewal": MessageLookupByLibrary.simpleMessage(
      "로컬 설정만 변경됩니다. 다음 업데이트 시 구독 노드가 다시 나타날 수 있습니다.",
    ),
    "nodeClearResults": MessageLookupByLibrary.simpleMessage("테스트 결과 지우기"),
    "nodeDelayAmbiguous": MessageLookupByLibrary.simpleMessage(
      "출처가 불분명하여 기록하지 않음",
    ),
    "nodeDelayEmpty": MessageLookupByLibrary.simpleMessage("이 대상의 테스트 기록 없음"),
    "nodeDelayHistory": MessageLookupByLibrary.simpleMessage("테스트 기록 · 최근 30분"),
    "nodeDelayInconclusive": MessageLookupByLibrary.simpleMessage("확인된 결과 없음"),
    "nodeDelayMedian": MessageLookupByLibrary.simpleMessage("중앙값"),
    "nodeDelaySamples": MessageLookupByLibrary.simpleMessage("표본 수"),
    "nodeDeleteDuplicates": MessageLookupByLibrary.simpleMessage("중복 서버 삭제"),
    "nodeDeleteNoChange": MessageLookupByLibrary.simpleMessage(
      "삭제된 노드가 없습니다(프로필 파일이 변경되지 않음)",
    ),
    "nodeDeleted": m87,
    "nodeDeletedCount": m88,
    "nodeDetailCancel": MessageLookupByLibrary.simpleMessage("취소"),
    "nodeDetailClose": MessageLookupByLibrary.simpleMessage("닫기"),
    "nodeDetailCopied": MessageLookupByLibrary.simpleMessage("클립보드에 복사했습니다"),
    "nodeDetailCopyConfig": MessageLookupByLibrary.simpleMessage("설정 복사"),
    "nodeDetailEdit": MessageLookupByLibrary.simpleMessage("편집"),
    "nodeDetailEditTitle": m89,
    "nodeDetailMissing": MessageLookupByLibrary.simpleMessage(
      "이 노드의 원래 설정을 찾을 수 없습니다 (그룹에서 왔거나 구독 업데이트로 교체되었을 수 있음)",
    ),
    "nodeDetailModified": MessageLookupByLibrary.simpleMessage("수정됨"),
    "nodeDetailRestore": MessageLookupByLibrary.simpleMessage("원래 설정으로 복원"),
    "nodeDetailRestored": MessageLookupByLibrary.simpleMessage(
      "원래 설정으로 되돌렸습니다. 코어를 다시 시작하면 적용됩니다",
    ),
    "nodeDetailSave": MessageLookupByLibrary.simpleMessage("저장"),
    "nodeDetailSaved": MessageLookupByLibrary.simpleMessage(
      "저장했습니다. 코어를 다시 시작하면 적용됩니다",
    ),
    "nodeDuplicatesDelete": m90,
    "nodeDuplicatesFound": m91,
    "nodeDuplicatesNone": MessageLookupByLibrary.simpleMessage("중복 서버 없음"),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("노드 제외"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage(
      "지정한 키워드와 일치하는 노드 제외",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|홍콩|🇭🇰",
    ),
    "nodeExport": MessageLookupByLibrary.simpleMessage("노드 내보내기"),
    "nodeExportDone": MessageLookupByLibrary.simpleMessage("클립보드에 복사됨"),
    "nodeExportEmpty": MessageLookupByLibrary.simpleMessage("선택된 노드 없음"),
    "nodeExportTitle": MessageLookupByLibrary.simpleMessage("내보낸 링크"),
    "nodeManagement": m92,
    "nodeName": MessageLookupByLibrary.simpleMessage("노드 이름"),
    "nodeNameHint": m93,
    "nodeNameLabel": MessageLookupByLibrary.simpleMessage("노드 이름"),
    "nodeNoMatches": MessageLookupByLibrary.simpleMessage("일치하는 노드 없음"),
    "nodeOnlyFailed": MessageLookupByLibrary.simpleMessage("실패만"),
    "nodeProtocol": MessageLookupByLibrary.simpleMessage("노드 프로토콜"),
    "nodeProviderReadOnly": MessageLookupByLibrary.simpleMessage(
      "구독 제공자가 관리하는 노드입니다. 여기서는 보기와 내보내기가 가능하며, 편집과 삭제는 구독 원본에서 진행하세요.",
    ),
    "nodeQualityHistory": MessageLookupByLibrary.simpleMessage("노드 품질 · 최근 7일"),
    "nodeSearchHint": MessageLookupByLibrary.simpleMessage("이름 또는 서버 검색"),
    "nodeSelectAll": MessageLookupByLibrary.simpleMessage("전체 선택"),
    "nodeSortDefault": MessageLookupByLibrary.simpleMessage("기본 순서"),
    "nodeSortDelay": MessageLookupByLibrary.simpleMessage("지연순"),
    "nodeSortName": MessageLookupByLibrary.simpleMessage("이름순"),
    "nodeSortProtocol": MessageLookupByLibrary.simpleMessage("프로토콜순"),
    "nodeStandaloneUnsupported": MessageLookupByLibrary.simpleMessage(
      "Core X는 독립형 ShadowTLS와 Juicity를 지원하지 않습니다. 지원되는 노드 안에서 ShadowTLS를 사용하세요. 가져온 노드가 없습니다.",
    ),
    "nodeTestAll": MessageLookupByLibrary.simpleMessage("전체 테스트"),
    "nodeTestCancel": MessageLookupByLibrary.simpleMessage("테스트 취소"),
    "nodeTestUnavailable": MessageLookupByLibrary.simpleMessage(
      "URL 테스트 전에 이 구독을 적용하세요",
    ),
    "nodeTestingProgress": m94,
    "nodeUnsupportedLegacy": MessageLookupByLibrary.simpleMessage(
      "독립 프로토콜이 지원되지 않습니다. 프로필을 수정하거나 노드를 삭제하세요.",
    ),
    "nodeUpdateSubscription": MessageLookupByLibrary.simpleMessage(
      "현재 구독 업데이트",
    ),
    "none": MessageLookupByLibrary.simpleMessage("없음"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("권장하지 않음"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "현재 프록시 그룹은 선택할 수 없습니다",
    ),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("잠김"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage("높은 우선순위"),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "현재 알림 표시줄을 포그라운드 높은 우선순위로 조정",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "높은 우선순위 알림은 일부 커스텀 OS에서 백그라운드 코어 유지 문제를 완화할 수 있습니다. 현재 VPN 서비스가 정상 작동 중이라면 비활성화를 유지하는 것이 좋습니다. 활성화하시겠습니까?",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("NTP 시간 동기화"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage("NTP 시간 동기화 서비스 사용"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("업데이트 간격"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("포트"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("서버"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("상태"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage("NTP 시간 동기화 서비스 활성화"),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "프로필이 없습니다. 프로필을 추가해주세요",
    ),
    "nullTip": m95,
    "numberTip": m96,
    "obfsModeLabel": MessageLookupByLibrary.simpleMessage("난독화 모드"),
    "obfsNoneOff": MessageLookupByLibrary.simpleMessage("없음 (끔)"),
    "officialCommunity": MessageLookupByLibrary.simpleMessage("공식 커뮤니티"),
    "oneColumn": MessageLookupByLibrary.simpleMessage("1열"),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("온라인 패널"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("아이콘만"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage("제3자 앱만"),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage("프록시 트래픽만 집계"),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "프록시를 통과하는 트래픽만 계산",
    ),
    "open": MessageLookupByLibrary.simpleMessage("열기"),
    "openDashboard": MessageLookupByLibrary.simpleMessage("Zashboard 열기"),
    "openGateway": MessageLookupByLibrary.simpleMessage("게이트웨이 열기"),
    "openSettings": MessageLookupByLibrary.simpleMessage("설정 열기"),
    "openSubscriptionWebsite": MessageLookupByLibrary.simpleMessage(
      "구독 웹사이트 열기",
    ),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("소속 / ASN"),
    "optionalDashboardDescription": MessageLookupByLibrary.simpleMessage(
      "웹 대시보드를 처음 열 때 다운로드합니다. 저장된 파일은 오프라인에서도 사용할 수 있습니다.",
    ),
    "optionalMrsDescription": MessageLookupByLibrary.simpleMessage(
      "선택적 오프라인 규칙입니다. 미리 다운로드하면 인터넷 연결 없이 번들 규칙을 사용할 수 있습니다.",
    ),
    "optionalResourceFailed": MessageLookupByLibrary.simpleMessage(
      "다운로드하지 못했습니다. 연결을 확인하고 다시 시도하세요.",
    ),
    "optionalResourceReady": MessageLookupByLibrary.simpleMessage(
      "다운로드됨 · 오프라인 사용 가능",
    ),
    "options": MessageLookupByLibrary.simpleMessage("옵션"),
    "other": MessageLookupByLibrary.simpleMessage("기타"),
    "otherContributors": MessageLookupByLibrary.simpleMessage(
      "기타 기여자 (무작위 정렬)",
    ),
    "otherSettings": MessageLookupByLibrary.simpleMessage("향상된 도구"),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage("향상된 도구 설정 수정"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("아웃바운드 모드"),
    "override": MessageLookupByLibrary.simpleMessage("오버라이드"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage("프록시 관련 설정 오버라이드"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage("대상 주소 덮어쓰기"),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "스니핑 결과로 대상 주소 대체",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("DNS 오버라이드"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "프로필의 DNS 설정을 덮어씁니다",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "실험적 기능 오버라이드",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "프로필의 실험적 설정을 덮어씁니다",
    ),
    "overrideInvalidTip": MessageLookupByLibrary.simpleMessage(
      "스크립트 모드에서는 적용되지 않습니다",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("NTP 오버라이드"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "프로필의 NTP 설정을 덮어씁니다",
    ),
    "overrideOriginRules": MessageLookupByLibrary.simpleMessage("원래 규칙 덮어쓰기"),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage("스니퍼 오버라이드"),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "프로필의 스니퍼 설정을 덮어씁니다",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage("테스트 URL 덮어쓰기"),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage("터널 오버라이드"),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "프로필의 터널 설정을 덮어씁니다",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "권한이 거부되었습니다. 앱 목록에 접근할 수 없습니다.",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "설치된 앱 목록을 확인하려면 권한이 필요합니다. 허용하시겠습니까?",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("팔레트"),
    "parseNoValidNode": MessageLookupByLibrary.simpleMessage(
      "유효한 프록시 정보를 인식하지 못했습니다. 형식을 확인하세요",
    ),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("순수 IP 연결 분석"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage("순수 IP 연결 분석"),
    "password": MessageLookupByLibrary.simpleMessage("비밀번호"),
    "passwordAuth": MessageLookupByLibrary.simpleMessage("비밀번호"),
    "passwordMismatch": MessageLookupByLibrary.simpleMessage("비밀번호가 일치하지 않습니다"),
    "paste": MessageLookupByLibrary.simpleMessage("붙여넣기"),
    "pasteFromClipboard": MessageLookupByLibrary.simpleMessage("클립보드에서 붙여넣기"),
    "peerPublicKey": MessageLookupByLibrary.simpleMessage("피어 공개 키"),
    "pickerLatency": MessageLookupByLibrary.simpleMessage("지연"),
    "pickerName": MessageLookupByLibrary.simpleMessage("이름"),
    "pickerNoDelay": MessageLookupByLibrary.simpleMessage(
      "지연 데이터 없음. 측정 전까지 이름순으로 표시합니다",
    ),
    "pickerProbing": MessageLookupByLibrary.simpleMessage("지연 측정 중…"),
    "pickerSmart": MessageLookupByLibrary.simpleMessage("스마트"),
    "pin": MessageLookupByLibrary.simpleMessage("고정"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("WebDAV를 연결해 주세요"),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "먼저 시스템 프록시를 꺼주세요",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage(
      "먼저 TUN 모드를 꺼주세요",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "스크립트 이름을 입력하세요",
    ),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "관리자 비밀번호를 입력하세요",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage("파일을 업로드해 주세요"),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "유효한 QR 코드 이미지를 업로드해 주세요",
    ),
    "port": MessageLookupByLibrary.simpleMessage("포트"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "중복되지 않는 포트를 입력하세요",
    ),
    "portFallback": MessageLookupByLibrary.simpleMessage("포트 자동 회피"),
    "portFallbackDesc": MessageLookupByLibrary.simpleMessage(
      "설정한 포트가 사용 중이면 다른 포트를 임시로 사용합니다",
    ),
    "portFallbackNotice": m97,
    "portFallbackNoticeSwitch": MessageLookupByLibrary.simpleMessage(
      "포트 회피 알림",
    ),
    "portFallbackNoticeSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "포트가 사용 중이라 다른 포트로 전환되었을 때 알립니다",
    ),
    "portLabel": MessageLookupByLibrary.simpleMessage("포트"),
    "portTip": m98,
    "powerSwitch": MessageLookupByLibrary.simpleMessage("전원 스위치"),
    "preProxyOptionCustom": MessageLookupByLibrary.simpleMessage(
      "✏️ 사전 프록시 노드 이름 수동 입력...",
    ),
    "preProxyOptionNone": MessageLookupByLibrary.simpleMessage(
      "없음 (구독 노드에 직접 연결)",
    ),
    "preProxySectionDesc": MessageLookupByLibrary.simpleMessage(
      "트래픽이 구독 노드로 들어가기 전에 먼저 사전 프록시 노드를 통해 중계를 통과합니다. 차단된 노드를 복구하는 데 사용할 수 있습니다.",
    ),
    "preProxySectionTitle": MessageLookupByLibrary.simpleMessage("1. 사전 프록시"),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage("DoH에서 HTTP/3 우선 사용"),
    "preparingInstall": MessageLookupByLibrary.simpleMessage("설치 파일 준비 중"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("키를 누르세요"),
    "preventDnsLeak": MessageLookupByLibrary.simpleMessage("DNS 유출 방지"),
    "preventDnsLeakDesc": MessageLookupByLibrary.simpleMessage(
      "DNS를 터널 안에서 해석하고 라우터/ISP 리졸버를 공개 DoH로 교체합니다.",
    ),
    "preventWebRtcLeak": MessageLookupByLibrary.simpleMessage(
      "WebRTC 실제 IP 유출 방지",
    ),
    "preventWebRtcLeakDesc": MessageLookupByLibrary.simpleMessage(
      "STUN/TURN 프로브를 차단하여 실제 공용 IP 노출을 완전히 막고 해외 계정 운영과 크로스보더 이커머스 보안을 지킵니다",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("미리보기"),
    "privateIp": MessageLookupByLibrary.simpleMessage("사설 / LAN IP 주소"),
    "privateKey": MessageLookupByLibrary.simpleMessage("개인 키"),
    "processNamesHint": MessageLookupByLibrary.simpleMessage(
      "한 줄에 패키지 또는 프로세스 이름 하나",
    ),
    "processNamesInvalid": MessageLookupByLibrary.simpleMessage(
      "쉼표나 제어 문자 없이 한 줄에 패키지 또는 프로세스 이름 하나를 입력하세요.",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("프로필"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage("프로필 및 규칙"),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("올바른 시간 형식을 입력하세요"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("업데이트 간격을 입력하세요"),
    "profileChainChoose": MessageLookupByLibrary.simpleMessage("노드 선택"),
    "profileChainDeferredNode": MessageLookupByLibrary.simpleMessage(
      "동적 설정: 적용 시 확인",
    ),
    "profileChainDialogTitle": m99,
    "profileChainDisabledHint": MessageLookupByLibrary.simpleMessage(
      "선택은 유지되며 체인은 활성화되지 않습니다",
    ),
    "profileChainDraftPreview": MessageLookupByLibrary.simpleMessage("경로 초안"),
    "profileChainEditorTitle": MessageLookupByLibrary.simpleMessage(
      "프록시 체인 설정",
    ),
    "profileChainEmpty": MessageLookupByLibrary.simpleMessage(
      "이 프로필에 노드가 없습니다. 설정을 먼저 확인하세요.",
    ),
    "profileChainEnableHint": MessageLookupByLibrary.simpleMessage(
      "선택한 진입 및 출구 사용",
    ),
    "profileChainEnableTitle": MessageLookupByLibrary.simpleMessage(
      "이 프로필의 체인 사용",
    ),
    "profileChainGlobalOverride": MessageLookupByLibrary.simpleMessage(
      "전역 체인이 활성화되어 있습니다. 이 프로필의 설정은 유지됩니다",
    ),
    "profileChainInactive": MessageLookupByLibrary.simpleMessage("꺼짐"),
    "profileChainInvalidPath": MessageLookupByLibrary.simpleMessage(
      "경로 참조가 충돌합니다. 선택한 노드를 확인하세요.",
    ),
    "profileChainLandingRole": MessageLookupByLibrary.simpleMessage("출구 프록시"),
    "profileChainLoading": MessageLookupByLibrary.simpleMessage("프로필 노드 읽는 중…"),
    "profileChainMissingNode": MessageLookupByLibrary.simpleMessage(
      "이 노드는 프로필에 없습니다. 다른 노드를 선택하세요.",
    ),
    "profileChainPolicy": MessageLookupByLibrary.simpleMessage("정책 그룹"),
    "profileChainPreRole": MessageLookupByLibrary.simpleMessage("진입 프록시"),
    "profileChainProxies": MessageLookupByLibrary.simpleMessage("프론트 및 랜딩 프록시"),
    "profileChainSaved": MessageLookupByLibrary.simpleMessage(
      "사전 프록시 및 랜딩 프록시 설정을 저장했습니다",
    ),
    "profileChainSaving": MessageLookupByLibrary.simpleMessage("저장 및 적용 중…"),
    "profileChainUnsaved": MessageLookupByLibrary.simpleMessage("저장 안 됨"),
    "profileChainWarpEntry": MessageLookupByLibrary.simpleMessage("WARP 진입"),
    "profileChainWarpExit": MessageLookupByLibrary.simpleMessage("WARP 출구"),
    "profileChainWarpMissing": MessageLookupByLibrary.simpleMessage(
      "먼저 WARP 키를 설정하세요",
    ),
    "profileDragSort": MessageLookupByLibrary.simpleMessage("카드를 끌어서 정렬"),
    "profileDragSortHint": MessageLookupByLibrary.simpleMessage(
      "카드를 길게 누른 후 이동하세요. 변경 사항은 자동 저장됩니다.",
    ),
    "profileFallbackFailed": MessageLookupByLibrary.simpleMessage(
      "이전 설정도 복원하지 못했습니다",
    ),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "프로필이 수정되었습니다. 자동 업데이트를 끄시겠습니까?",
    ),
    "profileImportFailed": m100,
    "profileManageNodes": MessageLookupByLibrary.simpleMessage("노드 관리 / 노드 추가"),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "프로필 이름을 입력하세요",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "프로필 구문 분석 오류",
    ),
    "profileSkipCertVerifyHint": MessageLookupByLibrary.simpleMessage(
      "이 구독 다운로드에만 적용됩니다. 연결이 안전하지 않을 수 있습니다.",
    ),
    "profileSortDone": MessageLookupByLibrary.simpleMessage("완료"),
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "유효한 URL을 입력하세요",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "프로필 URL을 입력하세요",
    ),
    "profileUserAgent": MessageLookupByLibrary.simpleMessage("구독 User-Agent"),
    "profileUserAgentHint": MessageLookupByLibrary.simpleMessage(
      "기본값 (Fluxora)",
    ),
    "profileUserAgentInvalid": MessageLookupByLibrary.simpleMessage(
      "출력 가능한 ASCII 문자를 한 줄로 입력하세요.",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("프로필"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("프로필 정렬"),
    "progress": MessageLookupByLibrary.simpleMessage("프로세스"),
    "project": MessageLookupByLibrary.simpleMessage("프로젝트"),
    "protocol": MessageLookupByLibrary.simpleMessage("프록시 프로토콜"),
    "providerImportInterrupted": MessageLookupByLibrary.simpleMessage(
      "가져오기가 중단되었습니다. 원본은 앱 데이터 폴더의 .provider-recovery 에 있습니다. 프로필을 다시 불러와 공급자를 확인하세요.",
    ),
    "providerImportUnsupported": MessageLookupByLibrary.simpleMessage(
      "검증 가능한 텍스트 공급자만 가져올 수 있습니다. 원본 파일은 유지했습니다.",
    ),
    "providerImportUnverified": MessageLookupByLibrary.simpleMessage(
      "업데이트를 확인할 수 없습니다. 프로필을 다시 불러와 공급자를 확인하세요.",
    ),
    "providers": MessageLookupByLibrary.simpleMessage("프로바이더"),
    "provinceAndCity": MessageLookupByLibrary.simpleMessage("시 / 도 / 도시"),
    "proxies": MessageLookupByLibrary.simpleMessage("프록시"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("프록시 노드"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("프록시 설정"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("프록시 체인"),
    "proxyCheckAuthNotRequired": MessageLookupByLibrary.simpleMessage(
      "인증: 필요 없음, 비밀번호는 확인되지 않음",
    ),
    "proxyCheckAuthRejected": MessageLookupByLibrary.simpleMessage("인증: 거부됨"),
    "proxyCheckAuthUnknown": MessageLookupByLibrary.simpleMessage("인증: 확인 전"),
    "proxyCheckAuthVerified": MessageLookupByLibrary.simpleMessage(
      "인증: 인증 정보 승인됨",
    ),
    "proxyCheckCurrentRoute": MessageLookupByLibrary.simpleMessage("현재 연결"),
    "proxyCheckCurrentRouteHint": MessageLookupByLibrary.simpleMessage(
      "실행 중인 규칙으로 이 프록시에 연결한 후 인증 정보와 HTTPS 출구를 확인합니다. 설정된 모든 홉을 검사하지는 않습니다.",
    ),
    "proxyCheckDirect": MessageLookupByLibrary.simpleMessage("직접 연결"),
    "proxyCheckDirectHint": MessageLookupByLibrary.simpleMessage(
      "진입 노드를 거치지 않고 인증 정보와 HTTPS 출구를 직접 확인합니다.",
    ),
    "proxyCheckExit": MessageLookupByLibrary.simpleMessage("출구 IP"),
    "proxyCheckInvalidAddress": MessageLookupByLibrary.simpleMessage(
      "올바른 서버와 포트(1–65535)를 입력하세요.",
    ),
    "proxyCheckResidentialUnknown": MessageLookupByLibrary.simpleMessage(
      "주거용 IP 여부: IP 데이터 출처에서 확인되지 않음",
    ),
    "proxyCheckStartService": MessageLookupByLibrary.simpleMessage(
      "현재 연결로 검사하려면 먼저 서비스를 시작하세요.",
    ),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("프록시 그룹"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("프록시 그룹"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("프록시용 네임서버"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "프록시 노드의 도메인 이름 해석에 사용",
    ),
    "proxyPort": MessageLookupByLibrary.simpleMessage("프록시 포트"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage("Clash 수신 포트 설정"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("프록시 프로바이더"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage("프록시 세트"),
    "pskKey": MessageLookupByLibrary.simpleMessage("PSK 사전 공유 키"),
    "pulse": MessageLookupByLibrary.simpleMessage("펄스"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("트루 블랙 모드"),
    "qrcode": MessageLookupByLibrary.simpleMessage("QR 코드"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage("QR 코드를 스캔하여 프로필 가져오기"),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage("QUIC ECN 비활성화"),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC ECN(Explicit Congestion Notification) 기능 비활성화",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage("QUIC GSO 비활성화"),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "QUIC GSO(Generic Segmentation Offload) 기능 비활성화",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage("QUIC 포트 스니핑"),
    "quickControlApplication": MessageLookupByLibrary.simpleMessage(
      "Fluxora 열기",
    ),
    "quickControlCancelStart": MessageLookupByLibrary.simpleMessage("연결 취소"),
    "quickControlConfirmStop": MessageLookupByLibrary.simpleMessage("중지 전 확인"),
    "quickControlDiagnostics": MessageLookupByLibrary.simpleMessage("연결 진단"),
    "quickControlInApp": MessageLookupByLibrary.simpleMessage(
      "이 플랫폼에서는 Fluxora 안에서 열립니다.",
    ),
    "quickControlLegacyClick": MessageLookupByLibrary.simpleMessage("기존 동작 유지"),
    "quickControlLinuxMenu": MessageLookupByLibrary.simpleMessage(
      "트레이 클릭은 데스크톱 환경에서 관리합니다. 메뉴나 이 페이지에서 빠른 제어를 여세요.",
    ),
    "quickControlMenu": MessageLookupByLibrary.simpleMessage("시스템 메뉴"),
    "quickControlMoreNodes": MessageLookupByLibrary.simpleMessage("더 많은 노드…"),
    "quickControlProxyUnavailable": MessageLookupByLibrary.simpleMessage(
      "이 플랫폼에서는 시스템 프록시 전환을 지원하지 않습니다.",
    ),
    "quickControlRestore": MessageLookupByLibrary.simpleMessage("빠른 제어 기본값 복원"),
    "quickControlSettings": MessageLookupByLibrary.simpleMessage("빠른 제어 설정"),
    "quickControlShowDiagnostics": MessageLookupByLibrary.simpleMessage(
      "연결 진단 표시",
    ),
    "quickControlShowMode": MessageLookupByLibrary.simpleMessage("프록시 모드 표시"),
    "quickControlShowNode": MessageLookupByLibrary.simpleMessage("노드 전환 표시"),
    "quickControlShowProxy": MessageLookupByLibrary.simpleMessage("시스템 프록시 표시"),
    "quickControlShowSpeed": MessageLookupByLibrary.simpleMessage("실시간 트래픽 표시"),
    "quickControlShowTun": MessageLookupByLibrary.simpleMessage("TUN 스위치 표시"),
    "quickControlStopQuestion": MessageLookupByLibrary.simpleMessage(
      "현재 연결을 중지할까요?",
    ),
    "quickControlTileLongPress": MessageLookupByLibrary.simpleMessage(
      "타일을 길게 눌러 빠른 제어 열기",
    ),
    "quickControlTileLongPressDescription":
        MessageLookupByLibrary.simpleMessage("끄면 Fluxora 앱을 엽니다."),
    "quickControlTitle": MessageLookupByLibrary.simpleMessage("빠른 제어"),
    "quickControlUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "시스템이 변경을 확인하지 않았습니다. 연결 세부 정보를 확인하세요.",
    ),
    "quickControlUnknown": MessageLookupByLibrary.simpleMessage("미확인"),
    "quickImport": MessageLookupByLibrary.simpleMessage("스마트 빠른 가져오기"),
    "quickImportDesc": MessageLookupByLibrary.simpleMessage(
      "IP:포트:사용자:비밀번호, 링크 등 형식을 한 번에 가져오기",
    ),
    "quickResponse": MessageLookupByLibrary.simpleMessage("빠른 응답"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "네트워크 변경 시 기존 연결 즉시 끊기",
    ),
    "quickSwitch": MessageLookupByLibrary.simpleMessage("빠른 전환"),
    "r28AccessType": MessageLookupByLibrary.simpleMessage("보고된 네트워크 유형"),
    "r28After": MessageLookupByLibrary.simpleMessage("이후"),
    "r28Background": MessageLookupByLibrary.simpleMessage("백그라운드"),
    "r28Before": MessageLookupByLibrary.simpleMessage("이전"),
    "r28Bluetooth": MessageLookupByLibrary.simpleMessage("블루투스"),
    "r28Caution": MessageLookupByLibrary.simpleMessage(
      "네트워크 유형만으로 인터넷 연결 또는 VPN 트래픽 처리를 확인할 수 없습니다.",
    ),
    "r28Checks": MessageLookupByLibrary.simpleMessage("확인할 기존 검사"),
    "r28ClearConfirm": MessageLookupByLibrary.simpleMessage(
      "이 앱 세션의 네트워크 이벤트 기록을 지울까요?",
    ),
    "r28Concurrent": MessageLookupByLibrary.simpleMessage("같은 시간대의 변경"),
    "r28ConfigChange": MessageLookupByLibrary.simpleMessage("구성 세대 변경"),
    "r28ConnectionChange": MessageLookupByLibrary.simpleMessage("연결 검사 변경"),
    "r28Correlation": MessageLookupByLibrary.simpleMessage("증거 연관성"),
    "r28Detached": MessageLookupByLibrary.simpleMessage("분리됨"),
    "r28DirectlyObserved": MessageLookupByLibrary.simpleMessage("직접 관측"),
    "r28DnsChange": MessageLookupByLibrary.simpleMessage("DNS 상태 변경"),
    "r28DnsFailure": MessageLookupByLibrary.simpleMessage("비공개 DNS 새로고침 실패"),
    "r28Empty": MessageLookupByLibrary.simpleMessage(
      "이 세션에 기록된 네트워크 변경이 없습니다.",
    ),
    "r28Ethernet": MessageLookupByLibrary.simpleMessage("이더넷"),
    "r28EvidenceLevel": MessageLookupByLibrary.simpleMessage("증거 수준"),
    "r28EvidenceSource": MessageLookupByLibrary.simpleMessage("증거 출처"),
    "r28Facts": MessageLookupByLibrary.simpleMessage("관측된 사실"),
    "r28FilterAll": MessageLookupByLibrary.simpleMessage("전체"),
    "r28FilterDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "r28FilterFailures": MessageLookupByLibrary.simpleMessage("실패"),
    "r28FilterNetwork": MessageLookupByLibrary.simpleMessage("네트워크"),
    "r28FilterRecovery": MessageLookupByLibrary.simpleMessage("복구"),
    "r28FilterTunnel": MessageLookupByLibrary.simpleMessage("VPN / 터널"),
    "r28Foreground": MessageLookupByLibrary.simpleMessage("포그라운드"),
    "r28Hidden": MessageLookupByLibrary.simpleMessage("숨김"),
    "r28HistoryLimit": MessageLookupByLibrary.simpleMessage(
      "세션 내 기록 · 최대 200개 이벤트",
    ),
    "r28Inactive": MessageLookupByLibrary.simpleMessage("비활성"),
    "r28Inconclusive": MessageLookupByLibrary.simpleMessage("판단 불가"),
    "r28Initial": MessageLookupByLibrary.simpleMessage("최초 관측"),
    "r28LifecycleChange": MessageLookupByLibrary.simpleMessage("앱 수명 주기 변경"),
    "r28Missing": MessageLookupByLibrary.simpleMessage("부족한 증거"),
    "r28Mobile": MessageLookupByLibrary.simpleMessage("모바일 네트워크"),
    "r28NetworkChange": MessageLookupByLibrary.simpleMessage("네트워크 연결 변경"),
    "r28NetworkTypes": MessageLookupByLibrary.simpleMessage("네트워크 유형"),
    "r28NoCause": MessageLookupByLibrary.simpleMessage(
      "시간이 겹친다고 원인이 입증되는 것은 아닙니다.",
    ),
    "r28NoNetwork": MessageLookupByLibrary.simpleMessage("네트워크 없음"),
    "r28NoProbe": MessageLookupByLibrary.simpleMessage(
      "추가 네트워크 검사를 시작하지 않습니다.",
    ),
    "r28NodeTest": MessageLookupByLibrary.simpleMessage("노드 검사 기록"),
    "r28NotComparable": MessageLookupByLibrary.simpleMessage(
      "비교할 수 없습니다. 증거가 없거나 오래되었거나 다른 네트워크 버전의 데이터입니다.",
    ),
    "r28NotMeasured": MessageLookupByLibrary.simpleMessage("관측되지 않음"),
    "r28OtherNetwork": MessageLookupByLibrary.simpleMessage("기타 네트워크"),
    "r28Overview": MessageLookupByLibrary.simpleMessage("현재 환경"),
    "r28Possible": MessageLookupByLibrary.simpleMessage("가능한 연관"),
    "r28Record": MessageLookupByLibrary.simpleMessage("세션 이벤트 기록"),
    "r28RecordOff": MessageLookupByLibrary.simpleMessage("이벤트 기록이 꺼져 있습니다."),
    "r28SafeReport": MessageLookupByLibrary.simpleMessage(
      "보고서에는 이벤트 유형과 안전한 상태 코드만 포함됩니다. 네트워크 식별자, 주소, 호스트 이름 및 원본 오류는 제외됩니다.",
    ),
    "r28ServiceChange": MessageLookupByLibrary.simpleMessage("서비스 상태 변경"),
    "r28SessionChange": MessageLookupByLibrary.simpleMessage("실행 세션 변경"),
    "r28SourceAndroid": MessageLookupByLibrary.simpleMessage("Android VPN 콜백"),
    "r28SourceClient": MessageLookupByLibrary.simpleMessage("Fluxora 클라이언트"),
    "r28SourceConnectivity": MessageLookupByLibrary.simpleMessage("시스템 연결 상태"),
    "r28SourceCore": MessageLookupByLibrary.simpleMessage("Core 상태"),
    "r28SourceDetection": MessageLookupByLibrary.simpleMessage("기존 네트워크 검사"),
    "r28SystemReported": MessageLookupByLibrary.simpleMessage("시스템 보고"),
    "r28TimedOut": MessageLookupByLibrary.simpleMessage("시간 초과"),
    "r28Timeline": MessageLookupByLibrary.simpleMessage("최근 변경"),
    "r28Title": MessageLookupByLibrary.simpleMessage("네트워크 환경"),
    "r28TunnelChange": MessageLookupByLibrary.simpleMessage("VPN 또는 터널 상태 변경"),
    "r28Uncertain": MessageLookupByLibrary.simpleMessage("불확실"),
    "r28Unknown": MessageLookupByLibrary.simpleMessage("알 수 없음"),
    "r28UnknownNetwork": MessageLookupByLibrary.simpleMessage("알 수 없는 네트워크"),
    "r28Vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "r28Wifi": MessageLookupByLibrary.simpleMessage("Wi-Fi"),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("레인보우"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("실시간 속도"),
    "realityPublicKey": MessageLookupByLibrary.simpleMessage("REALITY 공개 키"),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("회수 가능"),
    "recovery": MessageLookupByLibrary.simpleMessage("복구"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("모든 데이터 복구"),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage("프로필만 복구"),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage("복구 전략"),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage("호환"),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage("덮어쓰기"),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage("복구 성공"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir 포트"),
    "redo": MessageLookupByLibrary.simpleMessage("다시 실행"),
    "refresh": MessageLookupByLibrary.simpleMessage("새로 고침"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage("앱 목록 새로고침"),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "앱 목록을 새로고치시겠습니까?",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("정규식"),
    "relativeDaysAgo": m101,
    "relativeHoursAgo": m102,
    "relativeMinutesAgo": m103,
    "relativeMonthsAgo": m104,
    "relativeYearsAgo": m105,
    "remote": MessageLookupByLibrary.simpleMessage("원격"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage("WebDAV로 데이터 백업"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage("원격 목적지"),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "WebDAV에서 데이터 복구",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("제거"),
    "rename": MessageLookupByLibrary.simpleMessage("이름 변경"),
    "replace": MessageLookupByLibrary.simpleMessage("바꾸기"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("모두 바꾸기"),
    "request": MessageLookupByLibrary.simpleMessage("요청"),
    "requests": MessageLookupByLibrary.simpleMessage("요청"),
    "requestsDesc": MessageLookupByLibrary.simpleMessage("최근 요청 기록 보기"),
    "reset": MessageLookupByLibrary.simpleMessage("초기화"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage("아이콘 캐시 초기화"),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "로컬 아이콘 캐시를 초기화하시겠습니까? 앱이 원격 링크에서 자동으로 다시 가져오므로 안전한 작업입니다.",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("정말 초기화하시겠습니까?"),
    "resources": MessageLookupByLibrary.simpleMessage("리소스"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage("외부 리소스 정보"),
    "respectRules": MessageLookupByLibrary.simpleMessage("규칙 준수"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS 연결 시 Rules 설정 적용",
    ),
    "restart": MessageLookupByLibrary.simpleMessage("재시작"),
    "restartApp": MessageLookupByLibrary.simpleMessage("앱 재시작"),
    "restartCore": MessageLookupByLibrary.simpleMessage("코어 재시작"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage(
      "코어를 수동으로 재시작하시겠습니까?",
    ),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "코어를 재시작할까요? 사용 중인 연결이 잠시 끊깁니다.",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("코어 재시작"),
    "restartTip": MessageLookupByLibrary.simpleMessage("TUN 재시작 후 적용됩니다"),
    "restore": MessageLookupByLibrary.simpleMessage("이전 크기로"),
    "retest": MessageLookupByLibrary.simpleMessage("다시 검사"),
    "retry": MessageLookupByLibrary.simpleMessage("재시도"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("우클릭"),
    "roleEntry": MessageLookupByLibrary.simpleMessage("입구 노드"),
    "roleExit": MessageLookupByLibrary.simpleMessage("출구 노드"),
    "roleRelay": MessageLookupByLibrary.simpleMessage("중계 노드"),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("단일 회전"),
    "rule": MessageLookupByLibrary.simpleMessage("규칙"),
    "ruleConflict": MessageLookupByLibrary.simpleMessage("중복, 무효 또는 앞선 규칙과 충돌"),
    "ruleContextChanged": MessageLookupByLibrary.simpleMessage(
      "적용된 설정을 확인할 수 없습니다. 연결을 다시 열거나 재정의를 확인하세요.",
    ),
    "ruleExactHint": MessageLookupByLibrary.simpleMessage(
      "이 대상만 해당합니다. 앞선 규칙이 우선할 수 있으니 적용 후 새 연결에서 확인하세요.",
    ),
    "ruleFirst": MessageLookupByLibrary.simpleMessage("로컬 규칙 맨 앞"),
    "ruleFromConnection": MessageLookupByLibrary.simpleMessage(
      "정확히 일치하는 규칙 만들기",
    ),
    "ruleHitsUnavailable": MessageLookupByLibrary.simpleMessage(
      "규칙이 고유하지 않거나 집계 없음",
    ),
    "ruleLast": MessageLookupByLibrary.simpleMessage("로컬 규칙 맨 뒤"),
    "ruleName": MessageLookupByLibrary.simpleMessage("규칙 이름"),
    "ruleNoReceipt": MessageLookupByLibrary.simpleMessage(
      "적용된 설정을 확인할 수 없습니다. 현재 프로필만 검토할 수 있습니다.",
    ),
    "ruleObservedExact": MessageLookupByLibrary.simpleMessage(
      "새 연결의 규칙과 그룹이 일치합니다",
    ),
    "ruleProviderWarningsTitle": MessageLookupByLibrary.simpleMessage(
      "일부 규칙 세트가 로드되지 않음",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("규칙 프로바이더"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage("규칙 세트"),
    "ruleScriptOwner": MessageLookupByLibrary.simpleMessage(
      "스크립트 또는 병합 재정의를 먼저 확인하세요.",
    ),
    "ruleStatsRead": MessageLookupByLibrary.simpleMessage("현재 설정의 규칙 적중 수 읽기"),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("규칙 목적지"),
    "rulesCount": MessageLookupByLibrary.simpleMessage("라우팅 규칙"),
    "runTime": MessageLookupByLibrary.simpleMessage("실행 시간"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("런타임 설정"),
    "runtimeHopDelay": MessageLookupByLibrary.simpleMessage("노드 측정"),
    "runtimeIpDelay": MessageLookupByLibrary.simpleMessage("IP 조회 시간"),
    "runtimeRoutePending": MessageLookupByLibrary.simpleMessage(
      "아직 경로가 확인되지 않음",
    ),
    "safeReport": MessageLookupByLibrary.simpleMessage("진단 요약"),
    "save": MessageLookupByLibrary.simpleMessage("저장"),
    "saveAndApply": MessageLookupByLibrary.simpleMessage("저장 및 적용"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("변경사항을 저장하시겠습니까?"),
    "saveNode": MessageLookupByLibrary.simpleMessage("노드 저장"),
    "saveTip": MessageLookupByLibrary.simpleMessage("저장하시겠습니까?"),
    "scenarioAi": MessageLookupByLibrary.simpleMessage("AI 서비스"),
    "scenarioEcommerce": MessageLookupByLibrary.simpleMessage("전자상거래"),
    "scenarioEmail": MessageLookupByLibrary.simpleMessage("이메일"),
    "scenarioGaming": MessageLookupByLibrary.simpleMessage("게임"),
    "scenarioSocial": MessageLookupByLibrary.simpleMessage("SNS 가입"),
    "scenarioStreaming": MessageLookupByLibrary.simpleMessage("스트리밍"),
    "script": MessageLookupByLibrary.simpleMessage("스크립트"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage("글로벌 오버라이드 스크립트 설정"),
    "scriptSyncRejected": MessageLookupByLibrary.simpleMessage(
      "유효한 스크립트를 받지 못해 이전 스크립트를 유지했습니다.",
    ),
    "scriptUrlNotAScript": MessageLookupByLibrary.simpleMessage(
      "이 링크는 스크립트 파일이 아니라 웹 페이지를 반환했습니다. GitHub에서는 Raw 링크를 사용하세요.",
    ),
    "search": MessageLookupByLibrary.simpleMessage("검색"),
    "seconds": MessageLookupByLibrary.simpleMessage("초"),
    "secretCopied": MessageLookupByLibrary.simpleMessage("비밀번호가 클립보드에 복사되었습니다"),
    "securityLabel": MessageLookupByLibrary.simpleMessage("보안/TLS"),
    "securityNonePlain": MessageLookupByLibrary.simpleMessage("없음 (일반 텍스트)"),
    "selectAll": MessageLookupByLibrary.simpleMessage("전체 선택"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage("백업 버전 선택"),
    "selected": MessageLookupByLibrary.simpleMessage("선택됨"),
    "selectedCountTitle": m106,
    "serverAddress": MessageLookupByLibrary.simpleMessage("서버 주소"),
    "serverAddressHint": MessageLookupByLibrary.simpleMessage("IP 또는 도메인"),
    "serverAddressLabel": MessageLookupByLibrary.simpleMessage("서버 주소"),
    "serverAddressRequired": MessageLookupByLibrary.simpleMessage(
      "서버 주소를 입력하세요",
    ),
    "serviceReady": MessageLookupByLibrary.simpleMessage("서비스 준비 완료"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("서비스 실행 중"),
    "setSubscriptionWebsite": MessageLookupByLibrary.simpleMessage("빠른 링크 설정"),
    "settings": MessageLookupByLibrary.simpleMessage("설정"),
    "show": MessageLookupByLibrary.simpleMessage("표시"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage("숨겨진 항목 표시"),
    "showMenu": MessageLookupByLibrary.simpleMessage("메뉴 열기"),
    "showPanel": MessageLookupByLibrary.simpleMessage("창 표시"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage("스위치 버튼 표시"),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "홈 화면에 독립된 시작/정지 스위치 표시",
    ),
    "shrink": MessageLookupByLibrary.simpleMessage("축소"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("백그라운드 시작"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "화면을 열지 않고 백그라운드에서 실행",
    ),
    "size": MessageLookupByLibrary.simpleMessage("크기"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage("인증서 검증 건너뛰기"),
    "skipCertVerifyDesc": MessageLookupByLibrary.simpleMessage(
      "자체 서명 인증서 또는 TLS 핸드셰이크 오류를 해결합니다",
    ),
    "skipDomain": MessageLookupByLibrary.simpleMessage("제외 도메인"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage("제외 목적지 IP"),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage("로컬 인증 건너뛰기"),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage(
      "로컬 기기에서 인증 없이 프록시 접근 허용",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("제외 출발지 IP"),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("스마트 자동 정지"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage(
      "지정된 네트워크 연결 시 프록시 서비스 정지",
    ),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "스마트 자동 정지 서비스 실행 중",
    ),
    "smartCheckFailed": m107,
    "smartCheckNow": MessageLookupByLibrary.simpleMessage("지금 검사"),
    "smartChecking": MessageLookupByLibrary.simpleMessage("검사 중…"),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("지연 시작"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "네트워크 연결 완료 후 시작",
    ),
    "smartNeedCurrent": MessageLookupByLibrary.simpleMessage(
      "이 노드를 현재 경로로 설정한 뒤 검사하세요",
    ),
    "smartNoData": MessageLookupByLibrary.simpleMessage("데이터 없음"),
    "smartNoScore": MessageLookupByLibrary.simpleMessage("점수 없음"),
    "smartRecheck": MessageLookupByLibrary.simpleMessage("다시 검사"),
    "smartSetAsCurrent": MessageLookupByLibrary.simpleMessage(
      "현재 경로로 설정한 뒤 검사",
    ),
    "smartSuspect": MessageLookupByLibrary.simpleMessage("사용 불가 의심"),
    "snellVersion": MessageLookupByLibrary.simpleMessage("Snell 버전"),
    "sniHint": MessageLookupByLibrary.simpleMessage("비워 두면 서버 주소와 동일하게 설정됩니다"),
    "sniLabel": MessageLookupByLibrary.simpleMessage(
      "SNI (ServerName / 위장 도메인)",
    ),
    "sniffer": MessageLookupByLibrary.simpleMessage("스니퍼"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage("줄당 1개 주소"),
    "snifferDesc": MessageLookupByLibrary.simpleMessage("도메인 스니핑 설정 변경"),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage("줄당 1개 도메인"),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("포트"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "예: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("상태"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage("스니핑 서비스 활성화"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks 포트"),
    "sort": MessageLookupByLibrary.simpleMessage("정렬"),
    "source": MessageLookupByLibrary.simpleMessage("출처"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("출발지 IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("특수 프록시"),
    "specialRules": MessageLookupByLibrary.simpleMessage("특수 규칙"),
    "specificDialerProxy": MessageLookupByLibrary.simpleMessage("전용 입구 노드 지정"),
    "spinningLines": MessageLookupByLibrary.simpleMessage("스핀 라인"),
    "stCopied": MessageLookupByLibrary.simpleMessage("복사됨"),
    "stCopy": MessageLookupByLibrary.simpleMessage("복사"),
    "stJitter": MessageLookupByLibrary.simpleMessage("지터"),
    "stLatency": MessageLookupByLibrary.simpleMessage("지연"),
    "stPhaseDone": MessageLookupByLibrary.simpleMessage("측정 완료"),
    "stPhaseDownload": MessageLookupByLibrary.simpleMessage("다운로드 측정 중..."),
    "stPhaseFailed": MessageLookupByLibrary.simpleMessage("측정 실패"),
    "stPhaseLatency": MessageLookupByLibrary.simpleMessage("지연 측정 중..."),
    "stPhaseUpload": MessageLookupByLibrary.simpleMessage("업로드 측정 중..."),
    "stackMode": MessageLookupByLibrary.simpleMessage("스택 모드"),
    "standard": MessageLookupByLibrary.simpleMessage("표준"),
    "start": MessageLookupByLibrary.simpleMessage("시작"),
    "startTest": MessageLookupByLibrary.simpleMessage("지연 시간 테스트"),
    "startVpn": MessageLookupByLibrary.simpleMessage("시작 중..."),
    "status": MessageLookupByLibrary.simpleMessage("상태"),
    "statusDesc": MessageLookupByLibrary.simpleMessage("끄면 시스템 DNS를 사용합니다"),
    "stillUsingProfile": m108,
    "stop": MessageLookupByLibrary.simpleMessage("정지"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("정지 중..."),
    "storeFix": MessageLookupByLibrary.simpleMessage("스토어 복구"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "Google Play 스토어 다운로드 오류 복구",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage("엄격한 라우팅"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "TUN 엄격한 라우팅 모드 사용",
    ),
    "style": MessageLookupByLibrary.simpleMessage("스타일"),
    "subRule": MessageLookupByLibrary.simpleMessage("하위 규칙"),
    "submit": MessageLookupByLibrary.simpleMessage("제출"),
    "subscriptionWebsite": MessageLookupByLibrary.simpleMessage("구독 웹사이트"),
    "subscriptionWebsiteFromSubscription": MessageLookupByLibrary.simpleMessage(
      "구독에서 제공",
    ),
    "subscriptionWebsiteHelp": MessageLookupByLibrary.simpleMessage(
      "시스템 브라우저에서 열립니다. Fluxora는 페이지 내용을 읽지 않습니다.",
    ),
    "subscriptionWebsiteInvalid": MessageLookupByLibrary.simpleMessage(
      "유효한 http/https URL을 입력하세요",
    ),
    "subscriptionWebsiteLabel": MessageLookupByLibrary.simpleMessage(
      "표시 이름(선택)",
    ),
    "subscriptionWebsiteLabelHint": MessageLookupByLibrary.simpleMessage(
      "웹사이트 / 갱신",
    ),
    "subscriptionWebsiteManual": MessageLookupByLibrary.simpleMessage("수동 설정"),
    "subscriptionWebsiteOpenFailed": MessageLookupByLibrary.simpleMessage(
      "브라우저를 열 수 없습니다",
    ),
    "subscriptionWebsiteSuggested": MessageLookupByLibrary.simpleMessage(
      "구독 도메인 사용",
    ),
    "subscriptionWebsiteTrustDesc": MessageLookupByLibrary.simpleMessage(
      "이 링크는 구독에서 제공됩니다. 도메인을 확인한 후 여세요.",
    ),
    "subscriptionWebsiteTrustRemember": MessageLookupByLibrary.simpleMessage(
      "이 사이트는 다시 묻지 않기",
    ),
    "subscriptionWebsiteTrustTitle": MessageLookupByLibrary.simpleMessage(
      "구독 웹사이트를 열까요?",
    ),
    "subscriptionWebsiteUrl": MessageLookupByLibrary.simpleMessage("빠른 링크"),
    "success": MessageLookupByLibrary.simpleMessage("성공"),
    "switchCard": MessageLookupByLibrary.simpleMessage("전환 카드"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("스위치"),
    "switchProfileFailed": MessageLookupByLibrary.simpleMessage("구독 전환 실패"),
    "switchProxy": MessageLookupByLibrary.simpleMessage("전환"),
    "switchToDomesticIp": MessageLookupByLibrary.simpleMessage("국내 IP 가져오기"),
    "sync": MessageLookupByLibrary.simpleMessage("동기화"),
    "syncAll": MessageLookupByLibrary.simpleMessage("모두 동기화"),
    "syncAllSucceeded": m109,
    "syncCompletedWithSkips": MessageLookupByLibrary.simpleMessage(
      "일부 구독을 건너뛰고 동기화를 완료했습니다",
    ),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage(
      "다른 페이지에 애니메이션 동기화",
    ),
    "syncFailed": MessageLookupByLibrary.simpleMessage("동기화 실패"),
    "syncIssueAuth": MessageLookupByLibrary.simpleMessage(
      "서버가 인증 또는 접근 권한을 거부했습니다",
    ),
    "syncIssueFormat": MessageLookupByLibrary.simpleMessage(
      "구독 응답 또는 구성이 올바르지 않습니다",
    ),
    "syncIssueIo": MessageLookupByLibrary.simpleMessage("파일을 읽거나 쓸 수 없습니다"),
    "syncIssueNetwork": MessageLookupByLibrary.simpleMessage("연결에 실패했습니다"),
    "syncIssueRateLimited": MessageLookupByLibrary.simpleMessage(
      "서버 요청 한도에 도달했습니다",
    ),
    "syncIssueServer": MessageLookupByLibrary.simpleMessage("서버 오류"),
    "syncIssueTimeout": MessageLookupByLibrary.simpleMessage("요청 시간이 초과되었습니다"),
    "syncIssueTls": MessageLookupByLibrary.simpleMessage("TLS 또는 인증서 오류"),
    "syncIssueUnknown": MessageLookupByLibrary.simpleMessage(
      "이 구독을 동기화할 수 없습니다",
    ),
    "syncItemLabel": m110,
    "syncNotApplied": MessageLookupByLibrary.simpleMessage(
      "구독 파일을 업데이트해도 실행 중인 구성에 적용되었다고 볼 수는 없습니다.",
    ),
    "syncNothingToUpdate": MessageLookupByLibrary.simpleMessage(
      "업데이트할 구독이 없습니다",
    ),
    "syncProgress": m111,
    "syncProgressTitle": MessageLookupByLibrary.simpleMessage("구독 동기화 중"),
    "syncResultTitle": MessageLookupByLibrary.simpleMessage("구독 동기화"),
    "syncRetryFailed": MessageLookupByLibrary.simpleMessage("실패한 항목만 재시도"),
    "syncSensitiveLabel": MessageLookupByLibrary.simpleMessage("비공개 구독"),
    "syncShared": MessageLookupByLibrary.simpleMessage("기존 동기화 작업 공유"),
    "syncSkippedBusy": MessageLookupByLibrary.simpleMessage(
      "다른 업데이트가 진행 중이어서 결과를 확인할 수 없습니다",
    ),
    "syncSkippedLocal": MessageLookupByLibrary.simpleMessage(
      "로컬 구성으로, 원격 업데이트가 필요하지 않습니다",
    ),
    "syncSourceChanged": MessageLookupByLibrary.simpleMessage(
      "구독 소스가 변경되었습니다. 새로 동기화해 주세요",
    ),
    "syncSourceRemoved": MessageLookupByLibrary.simpleMessage("구독이 삭제되었습니다"),
    "syncSummary": m112,
    "syncUpdated": MessageLookupByLibrary.simpleMessage("구독 파일이 업데이트되었습니다"),
    "system": MessageLookupByLibrary.simpleMessage("시스템"),
    "systemApp": MessageLookupByLibrary.simpleMessage("시스템 앱"),
    "systemDns": MessageLookupByLibrary.simpleMessage("시스템 DNS"),
    "systemFont": MessageLookupByLibrary.simpleMessage("시스템 글꼴"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("시스템 프록시"),
    "systemProxyActualOff": MessageLookupByLibrary.simpleMessage(
      "시스템 실제 프록시가 꺼져 있습니다",
    ),
    "systemProxyActualOn": MessageLookupByLibrary.simpleMessage(
      "시스템 실제 프록시가 켜져 있습니다",
    ),
    "systemProxyActualStatus": MessageLookupByLibrary.simpleMessage(
      "시스템 실제 상태",
    ),
    "systemProxyChecking": MessageLookupByLibrary.simpleMessage(
      "시스템 실제 상태 확인 중…",
    ),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage("시스템 프록시 설정"),
    "systemProxyMismatchOff": MessageLookupByLibrary.simpleMessage(
      "시스템 프록시가 아직 켜져 있습니다",
    ),
    "systemProxyMismatchOn": MessageLookupByLibrary.simpleMessage(
      "설정은 켜기를 요청했지만 시스템 프록시가 실제로 켜져 있지 않습니다",
    ),
    "systemProxyUnknown": MessageLookupByLibrary.simpleMessage(
      "시스템 프록시 상태를 확인할 수 없습니다",
    ),
    "systemProxyUnsupported": MessageLookupByLibrary.simpleMessage(
      "이 플랫폼은 시스템 프록시 상태 감지를 지원하지 않습니다",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("탭"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP 동시 연결"),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "TCP 동시 다중 연결 허용",
    ),
    "telegramChannel": MessageLookupByLibrary.simpleMessage("Telegram 채널"),
    "telegramGroup": MessageLookupByLibrary.simpleMessage("Telegram 그룹"),
    "testAll": MessageLookupByLibrary.simpleMessage("전체 측정"),
    "testCurrentProxy": MessageLookupByLibrary.simpleMessage("가용성 테스트"),
    "testUrl": MessageLookupByLibrary.simpleMessage("테스트 URL"),
    "testing": MessageLookupByLibrary.simpleMessage("검사 중"),
    "testingHealth": MessageLookupByLibrary.simpleMessage("확인 중..."),
    "textScale": MessageLookupByLibrary.simpleMessage("텍스트 배율"),
    "theme": MessageLookupByLibrary.simpleMessage("테마"),
    "themeColor": MessageLookupByLibrary.simpleMessage("테마 색상"),
    "themeDesc": MessageLookupByLibrary.simpleMessage("테마 색상 및 아이콘 설정"),
    "themeMode": MessageLookupByLibrary.simpleMessage("테마 모드"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("트리플 바운스"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("3열"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("트리플 인아웃"),
    "tight": MessageLookupByLibrary.simpleMessage("조밀하게"),
    "time": MessageLookupByLibrary.simpleMessage("시간"),
    "timeoutLabel": MessageLookupByLibrary.simpleMessage("시간 초과"),
    "tip": MessageLookupByLibrary.simpleMessage("알림"),
    "titleColor": MessageLookupByLibrary.simpleMessage("제목 색상"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage("제목이 너무 깁니다 (최대 20자)"),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage("TLS 포트 스니핑"),
    "toggle": MessageLookupByLibrary.simpleMessage("전환"),
    "tolerateRuleProviderErrors": MessageLookupByLibrary.simpleMessage(
      "규칙 세트 로드 실패 무시",
    ),
    "tolerateRuleProviderErrorsDesc": MessageLookupByLibrary.simpleMessage(
      "일부 규칙 세트 다운로드가 실패해도 설정을 적용합니다. 끄면 규칙 세트 실패 시 전체 설정이 거부됩니다",
    ),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("토널 스팟"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("규칙은 최대 5개까지 허용됩니다"),
    "tools": MessageLookupByLibrary.simpleMessage("도구"),
    "topologyClient": MessageLookupByLibrary.simpleMessage("로컬 클라이언트"),
    "topologyHop": MessageLookupByLibrary.simpleMessage("입구 노드"),
    "topologyLanding": MessageLookupByLibrary.simpleMessage("주거용 랜딩"),
    "topologyRelay": MessageLookupByLibrary.simpleMessage("중계 노드"),
    "topologyTarget": MessageLookupByLibrary.simpleMessage("대상 서비스"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("전체 전송량"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy 포트"),
    "trafficIdentityHint": MessageLookupByLibrary.simpleMessage(
      "기록된 앱 트래픽만 집계합니다. 프로세스 정보가 없던 기록은 소급되지 않습니다. 설정은 새 연결에 적용됩니다.",
    ),
    "trafficKnownBytes": MessageLookupByLibrary.simpleMessage("식별됨"),
    "trafficScopeLedger": MessageLookupByLibrary.simpleMessage(
      "기록된 앱 연결에 직접 연결도 포함됩니다. 프록시 전용 집계는 별도입니다.",
    ),
    "trafficSinceStart": MessageLookupByLibrary.simpleMessage("이번 실행 누적"),
    "trafficUnknownBytes": MessageLookupByLibrary.simpleMessage("미확인"),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("트래픽 사용량"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage("트레이 클릭 동작"),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("트레이 기능 향상"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "시스템 트레이 메뉴에서 프록시 그룹 제어",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage("트레이 아이콘 반전"),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "현재 트레이 아이콘 색상 반전 설정",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage(
      "수동 새로고침을 시도해 보세요",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("가상 어댑터 (TUN)"),
    "tunActualOff": MessageLookupByLibrary.simpleMessage(
      "시스템 실제 TUN이 비활성화되어 있습니다",
    ),
    "tunActualOn": MessageLookupByLibrary.simpleMessage(
      "시스템 실제 TUN이 활성화되어 있습니다",
    ),
    "tunActualStatus": MessageLookupByLibrary.simpleMessage("TUN 실제 상태"),
    "tunChecking": MessageLookupByLibrary.simpleMessage("TUN 실제 상태 확인 중…"),
    "tunDesc": MessageLookupByLibrary.simpleMessage("TUN 모드로 기기 전체 트래픽 제어"),
    "tunDnsMode": MessageLookupByLibrary.simpleMessage("시스템 DNS 모드"),
    "tunDnsModeDefault": MessageLookupByLibrary.simpleMessage("코어 기본값"),
    "tunDnsModeDesc": MessageLookupByLibrary.simpleMessage(
      "TUN 사용 시 코어가 시스템 DNS를 설정하는 방식입니다.",
    ),
    "tunDnsModeDisabled": MessageLookupByLibrary.simpleMessage(
      "시스템 DNS를 변경하지 않음",
    ),
    "tunDnsModeHijack": MessageLookupByLibrary.simpleMessage(
      "다른 인터페이스로 가는 DNS도 가로챔",
    ),
    "tunDnsModeNative": MessageLookupByLibrary.simpleMessage(
      "TUN 주소를 시스템 DNS로 설정",
    ),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "TUN 가상 어댑터 기능을 사용하려면 관리자(ROOT) 권한이 필요합니다",
    ),
    "tunMismatchOff": MessageLookupByLibrary.simpleMessage(
      "TUN이 아직 활성화되어 있습니다",
    ),
    "tunMismatchOn": MessageLookupByLibrary.simpleMessage(
      "설정은 켜기를 요청했지만 시스템 TUN이 실제로 활성화되어 있지 않습니다",
    ),
    "tunUnknown": MessageLookupByLibrary.simpleMessage("TUN 실제 상태를 확인할 수 없습니다"),
    "tunUnsupported": MessageLookupByLibrary.simpleMessage(
      "이 플랫폼은 TUN 실제 상태를 제공하지 않습니다",
    ),
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage(
      "TUN 가상 네트워크 어댑터",
    ),
    "tunnel": MessageLookupByLibrary.simpleMessage("터널"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage("바인딩 주소"),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "예: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage("포트 포워딩 터널 사용"),
    "tunnelList": MessageLookupByLibrary.simpleMessage("포워딩 목록"),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("네트워크 프로토콜"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage("예: tcp, udp"),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("프록시 이름"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage("예: proxy (선택사항)"),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("목적지 주소"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "예: 114.114.114.114:53",
    ),
    "tvConfigName": MessageLookupByLibrary.simpleMessage("설정 이름 (선택)"),
    "tvInvalidRequest": MessageLookupByLibrary.simpleMessage("요청을 처리할 수 없습니다."),
    "tvLocalFile": MessageLookupByLibrary.simpleMessage("로컬 설정 파일"),
    "tvNameHint": MessageLookupByLibrary.simpleMessage("비우면 자동으로 인식합니다"),
    "tvNeedUrl": MessageLookupByLibrary.simpleMessage("먼저 구독 링크를 입력하세요"),
    "tvPairConfirm": MessageLookupByLibrary.simpleMessage(
      "본인의 휴대폰에서 전송한 경우에만 이 프로필을 가져오세요.",
    ),
    "tvPairInstructions": MessageLookupByLibrary.simpleMessage(
      "휴대폰에서 Fluxora → 프로필 추가 → 스캔을 여세요. 이 코드는 2분 동안 한 번만 사용할 수 있습니다.",
    ),
    "tvPairLimits": MessageLookupByLibrary.simpleMessage(
      "HTTPS 링크 또는 1 MiB 이하의 YAML 프로필을 보낼 수 있습니다. 본인의 TV에 표시된 코드만 스캔하세요.",
    ),
    "tvPairNotConfirmed": MessageLookupByLibrary.simpleMessage(
      "TV에서 가져오기가 확인되지 않았습니다. 다시 시도하기 전에 TV를 확인하세요.",
    ),
    "tvPairSending": MessageLookupByLibrary.simpleMessage("TV에서 가져오기를 확인하세요."),
    "tvPickFile": MessageLookupByLibrary.simpleMessage(".yaml / .yml 설정 선택"),
    "tvPushConfig": MessageLookupByLibrary.simpleMessage("🚀 설정 파일 보내기"),
    "tvPushConnectFailed": MessageLookupByLibrary.simpleMessage(
      "❌ 전송 실패: TV에 연결할 수 없습니다:",
    ),
    "tvPushDoneAuto": MessageLookupByLibrary.simpleMessage(
      "✅ TV로 보냈습니다. 설정을 가져오는 중입니다…",
    ),
    "tvPushDoneFile": MessageLookupByLibrary.simpleMessage(
      "✅ 설정 파일을 TV로 보냈습니다",
    ),
    "tvPushFailed": MessageLookupByLibrary.simpleMessage("❌ 전송 실패:"),
    "tvPushSubtitle": MessageLookupByLibrary.simpleMessage(
      "Android TV에 설정 보내기",
    ),
    "tvPushTitle": MessageLookupByLibrary.simpleMessage("Fluxora 설정 전송"),
    "tvPushToTv": MessageLookupByLibrary.simpleMessage("🚀 TV로 보내기"),
    "tvPushing": MessageLookupByLibrary.simpleMessage("전송 중…"),
    "tvReadFailed": MessageLookupByLibrary.simpleMessage("❌ 파일을 읽을 수 없습니다"),
    "tvReadingPushing": MessageLookupByLibrary.simpleMessage("읽고 전송 중…"),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage(
      "스마트폰 브라우저에 직접 입력할 수도 있습니다:",
    ),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "사용 가능한 LAN을 찾을 수 없습니다. Wi-Fi를 확인하세요",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "스마트폰과 TV가 동일한 Wi-Fi 네트워크에 연결되어 있는지 확인",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage(
      "지원되는 카메라 또는 브라우저로 QR 코드를 스캔하세요",
    ),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage(
      "웹페이지에서 구독 링크를 붙여넣거나 프로필을 업로드하여 푸시하세요",
    ),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage(
      "프로필이 푸시되었습니다. 가져오는 중...",
    ),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage(
      "스마트폰에서 프로필 푸시 대기 중...",
    ),
    "tvSubscriptionUrl": MessageLookupByLibrary.simpleMessage("구독 링크"),
    "tvSubscriptionUrlLabel": MessageLookupByLibrary.simpleMessage(
      "구독 링크 (URL)",
    ),
    "tvUrlHint": MessageLookupByLibrary.simpleMessage(
      "Clash Meta 구독 링크를 붙여넣으세요 (https://…)",
    ),
    "twoColumns": MessageLookupByLibrary.simpleMessage("2열"),
    "udpForwarding": MessageLookupByLibrary.simpleMessage("UDP 포워딩"),
    "udpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "주거용 IP가 UDP를 지원하지 않아 오류가 발생하면 이 항목을 끌 수 있습니다",
    ),
    "uiAConfigCouldNotBeParsedAReliable": MessageLookupByLibrary.simpleMessage(
      "설정을 분석할 수 없어 신뢰할 수 있는 차이를 표시할 수 없습니다.",
    ),
    "uiAISearch": MessageLookupByLibrary.simpleMessage("AI 검색"),
    "uiASetWithThisNameAlreadyExists": MessageLookupByLibrary.simpleMessage(
      "같은 이름의 아이콘 모음이 이미 있습니다. 기존 모음을 먼저 제거하세요",
    ),
    "uiAddHomeScreenShortcut": MessageLookupByLibrary.simpleMessage(
      "홈 화면 바로가기 추가",
    ),
    "uiAdvancedCapabilities": MessageLookupByLibrary.simpleMessage("고급 기능"),
    "uiAggregateSourceUnreadable": MessageLookupByLibrary.simpleMessage(
      "원본 구독을 읽을 수 없습니다",
    ),
    "uiAliasTarget": MessageLookupByLibrary.simpleMessage("별칭 대상"),
    "uiAllSources": MessageLookupByLibrary.simpleMessage("모든 출처"),
    "uiAllTypes": MessageLookupByLibrary.simpleMessage("모든 유형"),
    "uiAndroidPrivateDNS": MessageLookupByLibrary.simpleMessage(
      "Android 비공개 DNS",
    ),
    "uiAndroidServiceInitFailed": MessageLookupByLibrary.simpleMessage(
      "Android VPN 서비스 초기화가 완료되지 않았습니다.",
    ),
    "uiAndroidServiceUnavailable": MessageLookupByLibrary.simpleMessage(
      "Android VPN 서비스를 사용할 수 없습니다. 다시 연결한 후 재시도하세요.",
    ),
    "uiAndroidVpnScopeUnknown": MessageLookupByLibrary.simpleMessage(
      "이 트래픽 기록에는 Android 패키지 ID가 없어 VPN 포함 여부를 확인할 수 없습니다.",
    ),
    "uiAnswers": m113,
    "uiAnyProtocol": MessageLookupByLibrary.simpleMessage("모든 프로토콜"),
    "uiAppAttributionThisPeriod": MessageLookupByLibrary.simpleMessage(
      "이 기간의 앱 식별률",
    ),
    "uiAppIcons": MessageLookupByLibrary.simpleMessage("앱 아이콘"),
    "uiAppIdentitySuppliedByCoreCurrentInstallationIs":
        MessageLookupByLibrary.simpleMessage(
          "앱 식별 정보는 Core에서 제공하며, 현재 설치 상태는 확인되지 않았습니다.",
        ),
    "uiAppInformation": MessageLookupByLibrary.simpleMessage("앱 정보"),
    "uiAppQueriesUseThisProviderWithoutFallbackOnly": m114,
    "uiAppRanking": MessageLookupByLibrary.simpleMessage("앱 트래픽 순위"),
    "uiAppUsage": MessageLookupByLibrary.simpleMessage("앱 사용량"),
    "uiAppearanceControls": MessageLookupByLibrary.simpleMessage("모양 및 조작"),
    "uiAppearancePreview": MessageLookupByLibrary.simpleMessage("모양 미리 보기"),
    "uiApplicationData": MessageLookupByLibrary.simpleMessage("앱 및 데이터"),
    "uiApplicationIdentityUnavailable": MessageLookupByLibrary.simpleMessage(
      "앱 식별 정보를 사용할 수 없음",
    ),
    "uiApplicationNetworkActivity": MessageLookupByLibrary.simpleMessage(
      "앱 네트워크 활동",
    ),
    "uiApplicationNumber": m115,
    "uiApplicationSource": MessageLookupByLibrary.simpleMessage("앱 / 출처"),
    "uiApplyChangesTheLauncherIconYourLauncherMay":
        MessageLookupByLibrary.simpleMessage(
          "적용하면 런처 아이콘이 변경됩니다. 런처에 반영되기까지 시간이 걸릴 수 있습니다.",
        ),
    "uiApplyIcon": MessageLookupByLibrary.simpleMessage("아이콘 적용"),
    "uiApplyingConfiguration": MessageLookupByLibrary.simpleMessage("설정 적용 중"),
    "uiAutoHideNavigationBar": MessageLookupByLibrary.simpleMessage(
      "탐색 표시줄 자동 숨기기",
    ),
    "uiAutomaticLockCurrentNode": MessageLookupByLibrary.simpleMessage(
      "자동 선택 · 현재 노드 고정",
    ),
    "uiAutomaticallySelected": MessageLookupByLibrary.simpleMessage("자동 선택됨"),
    "uiAvailable": MessageLookupByLibrary.simpleMessage("사용 가능"),
    "uiAvailableRecords": MessageLookupByLibrary.simpleMessage("사용 가능한 기록"),
    "uiBackToRanking": MessageLookupByLibrary.simpleMessage("순위로 돌아가기"),
    "uiBackgroundBlur": MessageLookupByLibrary.simpleMessage("배경 흐림"),
    "uiBackgroundLensingAndEdgeDepth": MessageLookupByLibrary.simpleMessage(
      "배경 굴절과 가장자리 깊이 조정",
    ),
    "uiBackgroundShade": MessageLookupByLibrary.simpleMessage("배경 음영"),
    "uiBackupContents": MessageLookupByLibrary.simpleMessage("백업 내용"),
    "uiBackupsContainSubscriptionCredentialsPasswordsAndScriptsKeep":
        MessageLookupByLibrary.simpleMessage(
          "백업에는 구독 인증 정보, 비밀번호 및 스크립트가 포함됩니다. 외부에 노출되지 않도록 보관하세요. 분실한 비밀번호는 복구할 수 없습니다.",
        ),
    "uiBlurTintAndHighlights": MessageLookupByLibrary.simpleMessage(
      "흐림, 색조 및 하이라이트 조정",
    ),
    "uiBrandIdentity": MessageLookupByLibrary.simpleMessage("브랜드 아이덴티티"),
    "uiBudgetMayNotReachThisCycle": MessageLookupByLibrary.simpleMessage(
      "현재 속도라면 이번 주기에 예산에 도달하지 않을 수 있습니다.",
    ),
    "uiBudgetRemaining": MessageLookupByLibrary.simpleMessage("남은 예산"),
    "uiBuiltInIconSets": MessageLookupByLibrary.simpleMessage("기본 제공 아이콘 모음"),
    "uiBuiltInServices": MessageLookupByLibrary.simpleMessage("기본 제공 서비스"),
    "uiCache": MessageLookupByLibrary.simpleMessage("캐시"),
    "uiCache2": m116,
    "uiCacheLifetimeUnavailable": MessageLookupByLibrary.simpleMessage(
      "캐시 유효 시간 정보 없음",
    ),
    "uiCached": MessageLookupByLibrary.simpleMessage("캐시됨"),
    "uiCameraError": MessageLookupByLibrary.simpleMessage("카메라 오류"),
    "uiCameraUnavailable": MessageLookupByLibrary.simpleMessage(
      "카메라를 초기화할 수 없습니다.",
    ),
    "uiCancelled": MessageLookupByLibrary.simpleMessage("취소됨"),
    "uiCandidate": MessageLookupByLibrary.simpleMessage("후보"),
    "uiCannotReadSavedConfiguration": MessageLookupByLibrary.simpleMessage(
      "저장된 구성을 읽을 수 없습니다",
    ),
    "uiCardOpacity": MessageLookupByLibrary.simpleMessage("카드 불투명도"),
    "uiCardPreview": MessageLookupByLibrary.simpleMessage("카드 미리 보기"),
    "uiCategory": MessageLookupByLibrary.simpleMessage("분류"),
    "uiChainDefault204": MessageLookupByLibrary.simpleMessage("기본 204 엔드포인트"),
    "uiChainExitSource": m117,
    "uiChainFailedHop": MessageLookupByLibrary.simpleMessage("실패한 홉"),
    "uiChainIpUnavailable": MessageLookupByLibrary.simpleMessage("가져오지 못함"),
    "uiChainLandingHelp": MessageLookupByLibrary.simpleMessage(
      "• 출구 노드: 중계 홉을 거친 뒤 연결을 시작하는 노드입니다. 대상에는 이 출구 노드의 네트워크 특성이 표시됩니다.",
    ),
    "uiChainLandingList": MessageLookupByLibrary.simpleMessage("출구 노드 목록"),
    "uiChainLatencySummary": m118,
    "uiChainParsedNodes": m119,
    "uiChainProbeTarget": MessageLookupByLibrary.simpleMessage("검사 대상"),
    "uiChainSegmentFailed": m120,
    "uiChainStartHealthCheck": m121,
    "uiChainThreeHopMode": MessageLookupByLibrary.simpleMessage("3홉 모드"),
    "uiChainTwoHopMode": MessageLookupByLibrary.simpleMessage("2홉 모드"),
    "uiChangeGroupIcon": MessageLookupByLibrary.simpleMessage("그룹 아이콘 변경"),
    "uiChangeImage": MessageLookupByLibrary.simpleMessage("이미지 변경"),
    "uiChanges": m122,
    "uiChanges2": MessageLookupByLibrary.simpleMessage("차이점"),
    "uiCheckThatTheFileExistsIsReadableAnd":
        MessageLookupByLibrary.simpleMessage(
          "파일이 존재하고 읽을 수 있으며 16 MiB 이하인지 확인하세요.",
        ),
    "uiCheckedWhenThisTrafficPageRefreshesInThe":
        MessageLookupByLibrary.simpleMessage(
          "트래픽 페이지가 화면에 표시된 상태로 새로 고쳐질 때 확인하며, 알림은 앱 안에 표시됩니다. 백그라운드, 화면 꺼짐 또는 시스템 알림을 사용할 수 없는 상태에서는 제때 전달된다고 보장하지 않습니다. 기록이 불완전하면 한도 알림을 보내지 않습니다.",
        ),
    "uiCheckingConnection": MessageLookupByLibrary.simpleMessage("연결 확인 중…"),
    "uiChooseImage": MessageLookupByLibrary.simpleMessage("이미지 선택"),
    "uiClarity": MessageLookupByLibrary.simpleMessage("선명도"),
    "uiClassic": MessageLookupByLibrary.simpleMessage("클래식"),
    "uiClearAppRecords": MessageLookupByLibrary.simpleMessage("앱 기록 지우기"),
    "uiClearCustomIcons": MessageLookupByLibrary.simpleMessage(
      "사용자 지정 아이콘 지우기",
    ),
    "uiClearSearch": MessageLookupByLibrary.simpleMessage("검색 지우기"),
    "uiClearThisApp": MessageLookupByLibrary.simpleMessage("이 앱 기록 지우기"),
    "uiClearTrafficHistory": MessageLookupByLibrary.simpleMessage("트래픽 기록 지우기"),
    "uiClearsDayWeekMonthAndAllTimeHistory":
        MessageLookupByLibrary.simpleMessage(
          "일별, 주별, 월별 및 전체 누적 기록을 지웁니다. 이번 세션의 카운터, 앱 기록 및 연결은 유지됩니다.",
        ),
    "uiClearsReminderSettingsAndDeliveryMarkersAndTurns":
        MessageLookupByLibrary.simpleMessage(
          "알림 설정과 전송 기록을 지우고 알림을 끕니다. 트래픽 기록은 유지됩니다.",
        ),
    "uiCloseConnection": MessageLookupByLibrary.simpleMessage("연결 닫기"),
    "uiCloseTestContinues": MessageLookupByLibrary.simpleMessage(
      "닫기, 테스트는 계속 진행",
    ),
    "uiClosed": MessageLookupByLibrary.simpleMessage("종료됨"),
    "uiCollapseNavigation": MessageLookupByLibrary.simpleMessage("탐색 메뉴 접기"),
    "uiColourStudio": MessageLookupByLibrary.simpleMessage("색상 편집"),
    "uiComparisonUnavailable": MessageLookupByLibrary.simpleMessage("비교할 수 없음"),
    "uiCompatibleLensOnThisDevice": MessageLookupByLibrary.simpleMessage(
      "이 기기에서는 호환 렌즈 효과 사용",
    ),
    "uiCompleteRecordsObservedTrafficOnly":
        MessageLookupByLibrary.simpleMessage("완전한 기록: 관측된 트래픽만"),
    "uiCompleteWithinTheIncludedScope": MessageLookupByLibrary.simpleMessage(
      "포함된 범위 내에서 완전히 복원 가능",
    ),
    "uiConfigBuiltinNameAdvice": MessageLookupByLibrary.simpleMessage(
      "정책 참조가 모호해지지 않도록 다른 이름을 사용하세요.",
    ),
    "uiConfigBuiltinNameMessage": MessageLookupByLibrary.simpleMessage(
      "이 이름은 기본 제공 정책과 중복됩니다.",
    ),
    "uiConfigDnsEnableTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "따옴표 없이 true 또는 false를 사용하세요.",
    ),
    "uiConfigDnsEnableTypeMessage": MessageLookupByLibrary.simpleMessage(
      "DNS 활성화 필드는 불리언이어야 합니다.",
    ),
    "uiConfigDnsListEntryAdvice": MessageLookupByLibrary.simpleMessage(
      "각 리졸버 주소 또는 필터 항목을 확인하세요.",
    ),
    "uiConfigDnsListEntryMessage": MessageLookupByLibrary.simpleMessage(
      "DNS 목록 항목은 비어 있지 않은 텍스트여야 합니다.",
    ),
    "uiConfigDnsNameserverEmptyAdvice": MessageLookupByLibrary.simpleMessage(
      "적용하기 전에 DNS 덮어쓰기와 Core 기본 동작을 확인하세요.",
    ),
    "uiConfigDnsNameserverEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "DNS가 켜져 있지만 네임서버가 명시되어 있지 않습니다.",
    ),
    "uiConfigDuplicateNameAdvice": MessageLookupByLibrary.simpleMessage(
      "각 노드와 그룹에 고유한 이름을 사용하고 참조도 갱신하세요.",
    ),
    "uiConfigDuplicateNameAt": m123,
    "uiConfigDuplicateNameMessage": MessageLookupByLibrary.simpleMessage(
      "이 노드 또는 그룹 이름은 이미 정의되어 있습니다.",
    ),
    "uiConfigDynamicMembersAdvice": MessageLookupByLibrary.simpleMessage(
      "설정을 적용한 뒤 실제 구성원을 확인하세요.",
    ),
    "uiConfigDynamicMembersMessage": MessageLookupByLibrary.simpleMessage(
      "최종 구성원은 실행 시 확장 및 필터에 따라 달라집니다.",
    ),
    "uiConfigEffectiveConfigPartialAdvice":
        MessageLookupByLibrary.simpleMessage(
          "해당 설정은 별도로 확인하세요. 최종 Core 설정이 아닙니다.",
        ),
    "uiConfigEffectiveConfigPartialMessage":
        MessageLookupByLibrary.simpleMessage(
          "이 후보에는 실행 시점, 통합 및 플랫폼 패치가 포함되지 않습니다.",
        ),
    "uiConfigEmptyConfigAdvice": MessageLookupByLibrary.simpleMessage(
      "적용하기 전에 의도한 상태인지 확인하세요.",
    ),
    "uiConfigEmptyConfigMessage": MessageLookupByLibrary.simpleMessage(
      "설정이 비어 있습니다.",
    ),
    "uiConfigEmptyGroupAdvice": MessageLookupByLibrary.simpleMessage(
      "노드, 그룹 또는 프로바이더를 추가하세요.",
    ),
    "uiConfigEmptyGroupMessage": MessageLookupByLibrary.simpleMessage(
      "프록시 그룹에 구성원 소스가 없습니다.",
    ),
    "uiConfigEncryptedInputAdvice": MessageLookupByLibrary.simpleMessage(
      "백업과 함께 복호화 키를 보관하세요. 구조 검사에는 복호화된 후보가 필요합니다.",
    ),
    "uiConfigEncryptedInputMessage": MessageLookupByLibrary.simpleMessage(
      "저장된 프로필은 암호화되어 있으며 검사 중에 복호화하지 않았습니다.",
    ),
    "uiConfigEntryMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "이름, 유형 및 해당 설정을 입력하세요.",
    ),
    "uiConfigEntryMappingMessage": MessageLookupByLibrary.simpleMessage(
      "항목은 매핑이어야 합니다.",
    ),
    "uiConfigGroupTypeUnknownAdvice": MessageLookupByLibrary.simpleMessage(
      "설치된 Core가 이 유형을 지원하는지 확인하세요.",
    ),
    "uiConfigGroupTypeUnknownMessage": MessageLookupByLibrary.simpleMessage(
      "이 프록시 그룹 유형은 로컬 검사 대상이 아닙니다.",
    ),
    "uiConfigInputLimitAdvice": MessageLookupByLibrary.simpleMessage(
      "설정을 나누거나 크기를 줄인 뒤 검사하세요.",
    ),
    "uiConfigInputLimitMessage": MessageLookupByLibrary.simpleMessage(
      "설정이 검사 한도인 16 MiB를 초과합니다.",
    ),
    "uiConfigIssuePosition": m124,
    "uiConfigLanWithoutAuthAdvice": MessageLookupByLibrary.simpleMessage(
      "바인딩 주소와 인증 설정을 확인하세요.",
    ),
    "uiConfigLanWithoutAuthMessage": MessageLookupByLibrary.simpleMessage(
      "프록시 인증 없이 LAN 접근이 허용되어 있습니다.",
    ),
    "uiConfigListTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "YAML 목록으로 바꾸거나 선택 사항인 필드를 제거하세요.",
    ),
    "uiConfigListTypeMessage": MessageLookupByLibrary.simpleMessage(
      "이 필드는 목록이어야 합니다.",
    ),
    "uiConfigMappingTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "이름과 설정이 있는 항목을 사용하세요.",
    ),
    "uiConfigMappingTypeMessage": MessageLookupByLibrary.simpleMessage(
      "이 필드는 매핑이어야 합니다.",
    ),
    "uiConfigMissingProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "프로바이더 정의를 추가하거나 이 참조를 제거하세요.",
    ),
    "uiConfigMissingProviderMessage": MessageLookupByLibrary.simpleMessage(
      "참조한 프록시 프로바이더가 정의되어 있지 않습니다.",
    ),
    "uiConfigMissingReferenceAdvice": MessageLookupByLibrary.simpleMessage(
      "이름의 철자를 확인하거나 누락된 대상을 추가하세요.",
    ),
    "uiConfigMissingReferenceMessage": MessageLookupByLibrary.simpleMessage(
      "참조한 노드 또는 그룹이 정의되어 있지 않습니다.",
    ),
    "uiConfigMissingRuleProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "규칙 프로바이더 정의를 추가하거나 참조를 수정하세요.",
    ),
    "uiConfigMissingRuleProviderMessage": MessageLookupByLibrary.simpleMessage(
      "참조한 규칙 프로바이더가 정의되어 있지 않습니다.",
    ),
    "uiConfigMissingSubRuleAdvice": MessageLookupByLibrary.simpleMessage(
      "하위 규칙 정의를 추가하거나 참조를 수정하세요.",
    ),
    "uiConfigMissingSubRuleMessage": MessageLookupByLibrary.simpleMessage(
      "참조한 하위 규칙이 정의되어 있지 않습니다.",
    ),
    "uiConfigPortRangeAdvice": MessageLookupByLibrary.simpleMessage(
      "유효한 포트를 입력하세요.",
    ),
    "uiConfigPortRangeMessage": MessageLookupByLibrary.simpleMessage(
      "포트는 1부터 65535까지의 정수여야 합니다.",
    ),
    "uiConfigProviderMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "유형과 소스를 입력하세요.",
    ),
    "uiConfigProviderMappingMessage": MessageLookupByLibrary.simpleMessage(
      "프로바이더는 매핑이어야 합니다.",
    ),
    "uiConfigProviderReferenceUnknownAdvice":
        MessageLookupByLibrary.simpleMessage(
          "이름과 프로바이더 내용을 확인하세요. 아직 유효하지 않다고 판단할 수 없습니다.",
        ),
    "uiConfigProviderReferenceUnknownMessage":
        MessageLookupByLibrary.simpleMessage(
          "이 참조 대상은 로컬에 없으며 프로바이더에서 제공될 수 있습니다.",
        ),
    "uiConfigProviderUnloadedAdvice": MessageLookupByLibrary.simpleMessage(
      "프로바이더 내용은 별도로 확인하세요. 이 검사에서는 다운로드하지 않습니다.",
    ),
    "uiConfigProviderUnloadedMessage": MessageLookupByLibrary.simpleMessage(
      "프로바이더 내용과 실행 시 확장되는 노드는 불러오지 않았습니다.",
    ),
    "uiConfigReferenceCycleAdvice": MessageLookupByLibrary.simpleMessage(
      "참조 하나를 제거해 순환을 끊으세요.",
    ),
    "uiConfigReferenceCycleMessage": MessageLookupByLibrary.simpleMessage(
      "노드, 그룹 또는 하위 규칙 참조가 순환합니다.",
    ),
    "uiConfigReferenceTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "기존 노드, 그룹 또는 기본 제공 정책을 선택하세요.",
    ),
    "uiConfigReferenceTypeMessage": MessageLookupByLibrary.simpleMessage(
      "정책 참조는 비어 있지 않은 텍스트여야 합니다.",
    ),
    "uiConfigRelayProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "사용 전에 실제 체인을 확인하세요.",
    ),
    "uiConfigRelayProviderMessage": MessageLookupByLibrary.simpleMessage(
      "프로바이더 업데이트로 중계 홉 수와 순서가 바뀔 수 있습니다.",
    ),
    "uiConfigRemovedProxyTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "이 노드를 삭제하거나 지원되는 프로토콜로 바꾸세요. 일반 WireGuard는 계속 지원됩니다.",
    ),
    "uiConfigRemovedProxyTypeMessage": MessageLookupByLibrary.simpleMessage(
      "Fluxora에서 이 프록시 유형이 제거되었습니다.",
    ),
    "uiConfigRequiredTextAdvice": MessageLookupByLibrary.simpleMessage(
      "비어 있지 않은 텍스트를 입력하세요.",
    ),
    "uiConfigRequiredTextMessage": MessageLookupByLibrary.simpleMessage(
      "필수 텍스트 필드가 없거나 비어 있습니다.",
    ),
    "uiConfigReview": MessageLookupByLibrary.simpleMessage("설정 검토 및 비교"),
    "uiConfigReviewSummary": m125,
    "uiConfigRootMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "문서 루트에 YAML 매핑 또는 JSON 객체를 사용하세요.",
    ),
    "uiConfigRootMappingMessage": MessageLookupByLibrary.simpleMessage(
      "설정의 루트는 텍스트 키가 있는 매핑이어야 합니다.",
    ),
    "uiConfigRuleActionUnknownAdvice": MessageLookupByLibrary.simpleMessage(
      "Core의 지원 여부를 확인하세요. 이 규칙의 대상은 추정하지 않았습니다.",
    ),
    "uiConfigRuleActionUnknownMessage": MessageLookupByLibrary.simpleMessage(
      "로컬 파서가 이 규칙 동작을 인식하지 못합니다.",
    ),
    "uiConfigRuleAliasConflictAdvice": MessageLookupByLibrary.simpleMessage(
      "규칙 소스가 명확하도록 rules 필드 하나만 남기세요.",
    ),
    "uiConfigRuleAliasConflictMessage": MessageLookupByLibrary.simpleMessage(
      "이전 형식과 현재 형식의 규칙 필드가 함께 있습니다.",
    ),
    "uiConfigRuleProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "규칙 프로바이더의 유형, 동작 및 소스를 입력하세요.",
    ),
    "uiConfigRuleTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "지원되는 규칙 동작, 일치 값 및 대상을 입력하세요.",
    ),
    "uiConfigRuleTypeMessage": MessageLookupByLibrary.simpleMessage(
      "규칙은 비어 있지 않은 텍스트여야 합니다.",
    ),
    "uiConfigRuleValueAdvice": MessageLookupByLibrary.simpleMessage(
      "이 규칙에 필요한 도메인, 네트워크, 조건 또는 프로바이더를 입력하세요.",
    ),
    "uiConfigRuleValueMessage": MessageLookupByLibrary.simpleMessage(
      "규칙에 일치 값이 없습니다.",
    ),
    "uiConfigRuntimeNotVerifiedAdvice": MessageLookupByLibrary.simpleMessage(
      "설정을 명시적으로 적용한 뒤 실제 Core와 프로바이더 동작을 확인하세요.",
    ),
    "uiConfigRuntimeNotVerifiedMessage": MessageLookupByLibrary.simpleMessage(
      "읽기 전용 사전 검사로 실행 성공을 입증할 수는 없습니다.",
    ),
    "uiConfigScriptNotExecutedAdvice": MessageLookupByLibrary.simpleMessage(
      "이 후보는 일부만 포함합니다. 최종 스크립트 출력은 검증되지 않았습니다.",
    ),
    "uiConfigScriptNotExecutedMessage": MessageLookupByLibrary.simpleMessage(
      "활성 스크립트를 검사 중에 실행하지 않았습니다.",
    ),
    "uiConfigScriptReferenceUnknownAdvice":
        MessageLookupByLibrary.simpleMessage("스크립트 출력을 확인한 뒤 참조가 유효한지 판단하세요."),
    "uiConfigScriptReferenceUnknownMessage":
        MessageLookupByLibrary.simpleMessage(
          "참조 대상이 활성 스크립트에서 생성될 수 있지만 이번에는 실행하지 않았습니다.",
        ),
    "uiConfigSelfReferenceAdvice": MessageLookupByLibrary.simpleMessage(
      "자기 참조를 제거하세요.",
    ),
    "uiConfigSelfReferenceMessage": MessageLookupByLibrary.simpleMessage(
      "이 정책은 자기 자신을 참조합니다.",
    ),
    "uiConfigSubRuleListAdvice": MessageLookupByLibrary.simpleMessage(
      "이 값을 규칙 목록으로 바꾸세요.",
    ),
    "uiConfigSubRuleListMessage": MessageLookupByLibrary.simpleMessage(
      "하위 규칙은 규칙 목록을 포함해야 합니다.",
    ),
    "uiConfigSyntaxAdvice": MessageLookupByLibrary.simpleMessage(
      "들여쓰기, 따옴표, 괄호 및 중복 키를 확인하세요.",
    ),
    "uiConfigSyntaxMessage": MessageLookupByLibrary.simpleMessage(
      "YAML 또는 JSON 문서를 해석할 수 없습니다.",
    ),
    "uiConfigTlsVerificationDisabledAdvice":
        MessageLookupByLibrary.simpleMessage("서버가 지원하면 인증서 검증을 켜세요."),
    "uiConfigTlsVerificationDisabledMessage":
        MessageLookupByLibrary.simpleMessage("TLS 인증서 검증이 꺼져 있습니다."),
    "uiConfigUnsupportedDocumentAdvice": MessageLookupByLibrary.simpleMessage(
      "일반 매핑, 목록, 스칼라 값을 사용하고 순환 별칭을 제거하세요.",
    ),
    "uiConfigUnsupportedDocumentMessage": MessageLookupByLibrary.simpleMessage(
      "문서에 지원하지 않는 값이나 순환 참조가 있습니다.",
    ),
    "uiConfigurationQueued": MessageLookupByLibrary.simpleMessage("설정 적용 대기 중"),
    "uiConfirmRestore": MessageLookupByLibrary.simpleMessage("복원 확인"),
    "uiConfirmingWritesLocalConfiguration":
        MessageLookupByLibrary.simpleMessage("확인하면 로컬 설정에 기록됩니다."),
    "uiConnectOverThisNetworkWithoutAProxyHop":
        MessageLookupByLibrary.simpleMessage("프록시를 거치지 않고 현재 네트워크로 연결합니다"),
    "uiConnectionActiveStatus": MessageLookupByLibrary.simpleMessage("활성"),
    "uiConnectionBasics": MessageLookupByLibrary.simpleMessage("기본 연결 설정"),
    "uiConnectionClosed": MessageLookupByLibrary.simpleMessage("연결이 닫혔습니다"),
    "uiConnectionPath": MessageLookupByLibrary.simpleMessage("연결 경로"),
    "uiConnectionRouting": MessageLookupByLibrary.simpleMessage("연결 및 라우팅"),
    "uiConnectionsUnavailable": MessageLookupByLibrary.simpleMessage(
      "연결 정보를 사용할 수 없습니다",
    ),
    "uiControllerAccessWasDenied": MessageLookupByLibrary.simpleMessage(
      "컨트롤러 액세스가 거부되었습니다(403).",
    ),
    "uiControllerAuthenticationFailedCheckTheActiveControllerSecret":
        MessageLookupByLibrary.simpleMessage(
          "컨트롤러 인증 실패(401). 현재 활성 컨트롤러의 인증 키를 확인하세요.",
        ),
    "uiControllerAuthenticationFailedReconnectTheServiceAndRetry":
        MessageLookupByLibrary.simpleMessage(
          "컨트롤러 인증에 실패했습니다. 서비스에 다시 연결한 후 재시도하세요.",
        ),
    "uiCopyAllResults": MessageLookupByLibrary.simpleMessage("모든 결과 복사"),
    "uiCoreDirectoryUnavailable": MessageLookupByLibrary.simpleMessage(
      "코어 설정 디렉터리를 준비할 수 없습니다.",
    ),
    "uiCoreRouting": MessageLookupByLibrary.simpleMessage("코어 라우팅"),
    "uiCouldNotCopyTryAgain": MessageLookupByLibrary.simpleMessage(
      "복사할 수 없습니다. 다시 시도하세요.",
    ),
    "uiCouldNotImportTheIcon": MessageLookupByLibrary.simpleMessage(
      "아이콘을 가져올 수 없습니다",
    ),
    "uiCouldNotLoadQureIconSet": MessageLookupByLibrary.simpleMessage(
      "Qure 아이콘 모음을 불러오지 못했습니다",
    ),
    "uiCouldNotLoadRulesRetry": MessageLookupByLibrary.simpleMessage(
      "규칙을 불러오지 못함 · 다시 시도",
    ),
    "uiCouldNotReachTheControllerCheckThatThe":
        MessageLookupByLibrary.simpleMessage(
          "컨트롤러에 연결할 수 없습니다. 코어가 계속 실행 중인지 확인하세요.",
        ),
    "uiCouldNotReadCoreHistoryCheckTheService":
        MessageLookupByLibrary.simpleMessage(
          "코어 기록을 읽을 수 없습니다. 서비스를 확인한 후 다시 시도하세요.",
        ),
    "uiCouldNotRemoveSet": MessageLookupByLibrary.simpleMessage(
      "아이콘 모음을 제거하지 못했습니다",
    ),
    "uiCouldNotSavePleaseRetry": MessageLookupByLibrary.simpleMessage(
      "저장하지 못했습니다. 다시 시도하세요.",
    ),
    "uiCouldNotUseTheImageOrSaveSettings": MessageLookupByLibrary.simpleMessage(
      "이미지를 사용하거나 설정을 저장할 수 없습니다. 20 MB 미만의 이미지를 선택하고 저장 공간을 확인하세요.",
    ),
    "uiCountsTrafficThroughFluxoraIncludingDirectConnectionsThis":
        MessageLookupByLibrary.simpleMessage(
          "직접 연결을 포함하여 Fluxora를 통과하는 트래픽만 집계합니다. 기기 전체 사용량, 통신사 청구액 또는 구독 잔여량을 나타내지 않습니다.\n\n앱별 비율은 관측된 앱 트래픽을 기준으로 계산합니다. 식별되지 않은 트래픽은 \'알 수 없음\'으로 남고, 공유 식별 정보는 하나로 기록됩니다. 기록 일시 중지, 예기치 않은 종료 및 날짜 변경으로 일부 기록이 누락될 수 있습니다.\n\n기록은 기기에만 저장되며 접속 주소를 포함하지 않고 설정 백업에서도 제외됩니다. 현지 날짜를 기준으로 보관하며 일별 기록은 13개월, 시간별 기록은 45일 동안 유지합니다. 전체 누적 합계는 계속 보존됩니다.",
        ),
    "uiCoverageAccuracy": MessageLookupByLibrary.simpleMessage("통계 범위 및 정확도"),
    "uiCreateApplicationRule": MessageLookupByLibrary.simpleMessage(
      "이 앱 규칙 만들기",
    ),
    "uiCropIcon": MessageLookupByLibrary.simpleMessage("아이콘 자르기"),
    "uiCsv": MessageLookupByLibrary.simpleMessage("CSV"),
    "uiCurrentNodeNotInFilter": MessageLookupByLibrary.simpleMessage(
      "현재 노드는 필터 결과에 없습니다.",
    ),
    "uiCurrentNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "현재 노드를 사용할 수 없습니다. 다른 노드를 선택하세요.",
    ),
    "uiCurrentPeriod": MessageLookupByLibrary.simpleMessage("현재 기간"),
    "uiCurrentProfile": MessageLookupByLibrary.simpleMessage("현재 프로필"),
    "uiCustomIcon": MessageLookupByLibrary.simpleMessage("사용자 지정 아이콘"),
    "uiDNSIsDisabledInTheCurrentCoreConfiguration":
        MessageLookupByLibrary.simpleMessage("현재 코어 구성에서 DNS가 비활성화되어 있습니다."),
    "uiDNSLookup": MessageLookupByLibrary.simpleMessage("DNS 조회"),
    "uiDNSOverride": MessageLookupByLibrary.simpleMessage("DNS 재정의"),
    "uiDNSQuery": MessageLookupByLibrary.simpleMessage("DNS 조회"),
    "uiDNSRespondedWithNoRecordsOfThisType":
        MessageLookupByLibrary.simpleMessage(
          "DNS가 응답했지만 이 유형의 레코드가 없습니다. IPv4, IPv6 또는 다른 레코드 유형을 시도하세요.",
        ),
    "uiDNSResponseError": MessageLookupByLibrary.simpleMessage("DNS 응답 오류"),
    "uiDNSServer": MessageLookupByLibrary.simpleMessage("DNS 서버"),
    "uiDailyUsage": MessageLookupByLibrary.simpleMessage("일별 사용량"),
    "uiDay": MessageLookupByLibrary.simpleMessage("일"),
    "uiDaysThisMonth": MessageLookupByLibrary.simpleMessage("이번 달 일별 추이"),
    "uiDedicatedMonochromeFControlledByTraySettings":
        MessageLookupByLibrary.simpleMessage("트레이 전용 단색 F이며 모양은 트레이 설정을 따릅니다."),
    "uiDefaultProfile": MessageLookupByLibrary.simpleMessage("기본 프로필"),
    "uiDefaultSize": MessageLookupByLibrary.simpleMessage("기본 크기"),
    "uiDepth": MessageLookupByLibrary.simpleMessage("깊이"),
    "uiDevelopmentPreview": MessageLookupByLibrary.simpleMessage("개발 미리 보기"),
    "uiDirectWARP": MessageLookupByLibrary.simpleMessage("WARP 직접 연결"),
    "uiDisplayFilters": MessageLookupByLibrary.simpleMessage("표시 및 필터"),
    "uiDisplayIsLimitedTotalChanges": m126,
    "uiDisplayMaterial": MessageLookupByLibrary.simpleMessage("표시 및 재질"),
    "uiDownloadShare": MessageLookupByLibrary.simpleMessage("다운로드 비율"),
    "uiDragToPreview": MessageLookupByLibrary.simpleMessage("드래그하여 미리 보기"),
    "uiDuration": MessageLookupByLibrary.simpleMessage("소요 시간"),
    "uiEDNSOptions": MessageLookupByLibrary.simpleMessage("EDNS 옵션"),
    "uiEditorDraft": MessageLookupByLibrary.simpleMessage("편집기 초안"),
    "uiEnableAppRecording": MessageLookupByLibrary.simpleMessage("앱별 기록 활성화"),
    "uiEnableReminder": MessageLookupByLibrary.simpleMessage("알림 활성화"),
    "uiEnableToSeeUsageByApp": MessageLookupByLibrary.simpleMessage(
      "앱별 사용량을 보려면 활성화하세요",
    ),
    "uiEnableTrafficStatistics": MessageLookupByLibrary.simpleMessage(
      "트래픽 통계 활성화",
    ),
    "uiEnterAPositiveQuotaAStartDayFrom": MessageLookupByLibrary.simpleMessage(
      "0보다 큰 한도와 1–31일 사이의 시작일을 입력하고 알림 임계값을 하나 이상 선택하세요.",
    ),
    "uiEnterAUDPTCPDoHDoTOrDoQ": MessageLookupByLibrary.simpleMessage(
      "인증 정보, 쿼리 매개변수 또는 구성 조각 없이 UDP, TCP, DoH, DoT 또는 DoQ 리졸버를 입력하세요.",
    ),
    "uiEnterAValidDomainNameIncludingIDNOr":
        MessageLookupByLibrary.simpleMessage(
          "IDN 또는 Punycode를 포함한 유효한 도메인 이름을 입력하세요.",
        ),
    "uiEnterAValidHTTPSURL": MessageLookupByLibrary.simpleMessage(
      "유효한 HTTP(S) URL을 입력하세요",
    ),
    "uiEnterAValidPortOrPortRange": MessageLookupByLibrary.simpleMessage(
      "유효한 포트 또는 포트 범위를 입력하세요",
    ),
    "uiError": MessageLookupByLibrary.simpleMessage("오류"),
    "uiErrorAgeKeyGeneration": MessageLookupByLibrary.simpleMessage(
      "AGE 키 쌍을 생성하지 못했습니다.",
    ),
    "uiErrorAndroidStopUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Android에서 VPN 서비스 중지를 확인하지 못했습니다.",
    ),
    "uiErrorBackupAmbiguousEntry": MessageLookupByLibrary.simpleMessage(
      "백업에 모호하거나 지원되지 않는 ZIP 항목이 있습니다.",
    ),
    "uiErrorBackupChecksum": MessageLookupByLibrary.simpleMessage(
      "백업 파일의 체크섬 확인에 실패했습니다.",
    ),
    "uiErrorBackupContentsLimit": MessageLookupByLibrary.simpleMessage(
      "백업 내용이 지원되는 크기 제한을 초과합니다.",
    ),
    "uiErrorBackupDamaged": MessageLookupByLibrary.simpleMessage(
      "백업이 손상되었거나 구조가 올바르지 않습니다.",
    ),
    "uiErrorBackupEmptyOrTooLarge": MessageLookupByLibrary.simpleMessage(
      "백업이 비어 있거나 128MiB를 초과합니다.",
    ),
    "uiErrorBackupEntryCount": MessageLookupByLibrary.simpleMessage(
      "백업 항목 수가 올바르지 않습니다.",
    ),
    "uiErrorBackupEntrySize": MessageLookupByLibrary.simpleMessage(
      "백업 항목이 선언된 크기를 초과합니다.",
    ),
    "uiErrorBackupExpandedLimit": MessageLookupByLibrary.simpleMessage(
      "압축을 푼 백업이 지원되는 크기 제한을 초과합니다.",
    ),
    "uiErrorBackupIdentity": m127,
    "uiErrorBackupIncomplete": MessageLookupByLibrary.simpleMessage(
      "백업이 불완전하거나 잘못된 참조가 있습니다. 아무것도 복원되지 않았습니다.",
    ),
    "uiErrorBackupIntegrity": MessageLookupByLibrary.simpleMessage(
      "백업 무결성 확인에 실패했습니다.",
    ),
    "uiErrorBackupInvalidScriptList": MessageLookupByLibrary.simpleMessage(
      "백업 스크립트 목록이 올바르지 않습니다.",
    ),
    "uiErrorBackupInvalidZipEntry": MessageLookupByLibrary.simpleMessage(
      "백업에 잘못된 ZIP 항목이 있습니다.",
    ),
    "uiErrorBackupItemLimit": m128,
    "uiErrorBackupLimit": m129,
    "uiErrorBackupManifest": MessageLookupByLibrary.simpleMessage(
      "백업 매니페스트가 파일과 일치하지 않습니다.",
    ),
    "uiErrorBackupMetadata": m130,
    "uiErrorBackupMissingConfig": MessageLookupByLibrary.simpleMessage(
      "백업에 config.json이 없습니다.",
    ),
    "uiErrorBackupMultipleProfiles": MessageLookupByLibrary.simpleMessage(
      "프로필에 본문이 두 개 이상 있습니다.",
    ),
    "uiErrorBackupRequiredScript": MessageLookupByLibrary.simpleMessage(
      "필수 스크립트 본문이 없습니다.",
    ),
    "uiErrorBackupSettingsObject": MessageLookupByLibrary.simpleMessage(
      "백업 설정은 JSON 객체여야 합니다.",
    ),
    "uiErrorBackupUnsafePath": MessageLookupByLibrary.simpleMessage(
      "이 백업에 안전하지 않은 경로가 있습니다.",
    ),
    "uiErrorBackupUnsupportedFormat": MessageLookupByLibrary.simpleMessage(
      "이 백업 형식 또는 스키마 버전은 지원되지 않습니다.",
    ),
    "uiErrorChangeLauncherIcon": MessageLookupByLibrary.simpleMessage(
      "런처 아이콘을 변경하지 못했습니다.",
    ),
    "uiErrorCompressedResponse": MessageLookupByLibrary.simpleMessage(
      "압축된 응답이 올바르지 않거나 불완전합니다.",
    ),
    "uiErrorControllerEndpoint": MessageLookupByLibrary.simpleMessage(
      "로컬 컨트롤러 주소가 올바르지 않습니다. 컨트롤러 설정을 확인하세요.",
    ),
    "uiErrorCoreConfigNotApplied": MessageLookupByLibrary.simpleMessage(
      "코어 구성이 적용되지 않았습니다.",
    ),
    "uiErrorCoreConfigSetup": MessageLookupByLibrary.simpleMessage(
      "코어가 구성 설정을 확인하지 않았습니다.",
    ),
    "uiErrorCoreConfigUpdate": MessageLookupByLibrary.simpleMessage(
      "코어가 구성 업데이트를 확인하지 않았습니다.",
    ),
    "uiErrorCoreDestroyed": MessageLookupByLibrary.simpleMessage(
      "코어 서비스가 이미 종료되었습니다.",
    ),
    "uiErrorCoreGroupsUnavailable": MessageLookupByLibrary.simpleMessage(
      "코어 프록시 그룹을 사용할 수 없습니다.",
    ),
    "uiErrorCoreInitUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "코어가 초기화를 확인하지 않았습니다.",
    ),
    "uiErrorCoreListenerStop": MessageLookupByLibrary.simpleMessage(
      "코어가 리스너 종료를 확인하지 않았습니다.",
    ),
    "uiErrorCoreNodeSelection": MessageLookupByLibrary.simpleMessage(
      "코어가 노드 선택을 확인하지 않았습니다.",
    ),
    "uiErrorCoreReadyTimeout": m131,
    "uiErrorCoreStopUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "코어가 종료를 확인하지 않았습니다.",
    ),
    "uiErrorCoreSubscriptionRead": MessageLookupByLibrary.simpleMessage(
      "코어가 구독 구성을 반환하지 않았습니다.",
    ),
    "uiErrorCoreSyncUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "코어가 상태 동기화를 확인하지 않았습니다.",
    ),
    "uiErrorCoreTransportDisconnected": MessageLookupByLibrary.simpleMessage(
      "코어 전송 연결이 끊겼습니다.",
    ),
    "uiErrorCoreTransportStopping": MessageLookupByLibrary.simpleMessage(
      "코어 전송이 종료되는 중입니다.",
    ),
    "uiErrorDavAuthentication": MessageLookupByLibrary.simpleMessage(
      "인증에 실패했습니다. 사용자 이름과 비밀번호를 확인하세요.",
    ),
    "uiErrorDavMissingBackup": MessageLookupByLibrary.simpleMessage(
      "서버에서 백업 파일을 찾을 수 없습니다.",
    ),
    "uiErrorDavNetwork": MessageLookupByLibrary.simpleMessage(
      "네트워크 연결에 실패했습니다. 인터넷 연결과 WebDAV 서버 주소를 확인하세요.",
    ),
    "uiErrorDavOperation": m132,
    "uiErrorDavPermission": MessageLookupByLibrary.simpleMessage(
      "접근이 거부되었습니다. 계정 권한을 확인하세요.",
    ),
    "uiErrorDavStorage": MessageLookupByLibrary.simpleMessage(
      "서버 저장 공간이 가득 찼습니다. WebDAV 서버의 공간을 확보하세요.",
    ),
    "uiErrorDavStoreUnconfirmed": m133,
    "uiErrorDavTimeout": MessageLookupByLibrary.simpleMessage(
      "작업 시간이 초과되었습니다. 네트워크 연결을 확인하거나 나중에 다시 시도하세요.",
    ),
    "uiErrorDelayEmpty": MessageLookupByLibrary.simpleMessage(
      "코어가 빈 지연 응답을 반환했습니다.",
    ),
    "uiErrorIconCollectionCount": MessageLookupByLibrary.simpleMessage(
      "아이콘 모음은 최대 8개까지 가져올 수 있습니다.",
    ),
    "uiErrorIconCollectionFormat": MessageLookupByLibrary.simpleMessage(
      "아이콘 모음에는 이름과 name 및 url 필드가 있는 icons 목록이 필요합니다.",
    ),
    "uiErrorIconCollectionStorage": MessageLookupByLibrary.simpleMessage(
      "다른 아이콘 모음을 가져오기 전에 저장된 아이콘 모음 오류를 해결하세요.",
    ),
    "uiErrorIconCollectionTooLarge": MessageLookupByLibrary.simpleMessage(
      "아이콘 모음은 2 MiB 이하여야 합니다.",
    ),
    "uiErrorIconCollectionTotal": MessageLookupByLibrary.simpleMessage(
      "가져온 아이콘 모음의 총 크기는 8 MiB 이하여야 합니다.",
    ),
    "uiErrorIconCount": MessageLookupByLibrary.simpleMessage(
      "아이콘 모음에는 1~10,000개의 아이콘이 있어야 합니다.",
    ),
    "uiErrorIconEntry": MessageLookupByLibrary.simpleMessage(
      "각 아이콘에는 유효한 이름과 HTTP(S) URL이 필요합니다.",
    ),
    "uiErrorIconUrl": MessageLookupByLibrary.simpleMessage(
      "인증 정보가 포함되지 않은 HTTP 또는 HTTPS URL을 입력하세요.",
    ),
    "uiErrorLauncherIconResponse": MessageLookupByLibrary.simpleMessage(
      "시스템에서 유효하지 않은 런처 아이콘 응답을 반환했습니다.",
    ),
    "uiErrorLegacyBackupMetadata": MessageLookupByLibrary.simpleMessage(
      "레거시 백업 데이터베이스 메타데이터를 읽을 수 없습니다.",
    ),
    "uiErrorLegacyBackupMissingProfile": MessageLookupByLibrary.simpleMessage(
      "레거시 백업에 필요한 프로필이 없습니다.",
    ),
    "uiErrorMacCoreAuthorization": m134,
    "uiErrorMrsNotCached": m135,
    "uiErrorNodeOverrides": MessageLookupByLibrary.simpleMessage(
      "로컬 노드 덮어쓰기 데이터가 올바르지 않습니다.",
    ),
    "uiErrorPreviousCoreRunning": MessageLookupByLibrary.simpleMessage(
      "이전 코어 인스턴스의 중지가 확인되지 않았습니다. 새 인스턴스는 시작되지 않았습니다.",
    ),
    "uiErrorPrivateDnsHostnameInvalid": MessageLookupByLibrary.simpleMessage(
      "Android 비공개 DNS 호스트 이름이 올바르지 않습니다. 비공개 DNS 설정을 확인하고 다시 시도하세요.",
    ),
    "uiErrorPrivateDnsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Android 비공개 DNS를 사용할 수 없습니다. 비공개 DNS를 켠 상태로 네트워크에 다시 연결한 후 재시도하세요.",
    ),
    "uiErrorProfileYaml": MessageLookupByLibrary.simpleMessage(
      "기존 프로필이 올바른 YAML 설정이 아닙니다. 노드가 저장되지 않았습니다.",
    ),
    "uiErrorProviderReadTimeout": MessageLookupByLibrary.simpleMessage(
      "프로바이더 노드 읽기 시간이 초과되었습니다.",
    ),
    "uiErrorResponseEmpty": MessageLookupByLibrary.simpleMessage(
      "서버가 빈 응답을 반환했습니다.",
    ),
    "uiErrorResponseTooLarge": MessageLookupByLibrary.simpleMessage(
      "응답이 64 MiB 크기 제한을 초과합니다.",
    ),
    "uiErrorRestoreFailed": MessageLookupByLibrary.simpleMessage(
      "백업 복원에 실패했습니다. 확인되지 않은 기술 세부 정보는 숨겨집니다.",
    ),
    "uiErrorRestoreIconSettings": MessageLookupByLibrary.simpleMessage(
      "이전 아이콘 설정을 복원하지 못했습니다.",
    ),
    "uiErrorRestoreNotDirectory": MessageLookupByLibrary.simpleMessage(
      "복원 대상이 디렉터리가 아닙니다.",
    ),
    "uiErrorRestoreOutsideRoot": MessageLookupByLibrary.simpleMessage(
      "복원 경로가 데이터 디렉터리를 벗어납니다.",
    ),
    "uiErrorRestorePreviewFailed": MessageLookupByLibrary.simpleMessage(
      "신뢰할 수 있는 복원 미리보기를 준비할 수 없습니다. 백업 형식과 로컬 저장소를 확인하세요.",
    ),
    "uiErrorRestorePreviewStale": MessageLookupByLibrary.simpleMessage(
      "미리보기가 열려 있는 동안 설정이 변경되었습니다. 백업을 다시 미리 보세요.",
    ),
    "uiErrorRestoreRedirectedPath": MessageLookupByLibrary.simpleMessage(
      "복원 대상에 리디렉션된 경로가 있습니다.",
    ),
    "uiErrorRestoreRollbackIncomplete": MessageLookupByLibrary.simpleMessage(
      "복원에 실패했고 롤백을 완료할 수 없습니다. 데이터 디렉터리에 복구 스냅샷을 보관했습니다.",
    ),
    "uiErrorRestoreRolledBack": MessageLookupByLibrary.simpleMessage(
      "복원에 실패했습니다. 이전 파일과 설정을 복원했습니다.",
    ),
    "uiErrorRestoreSaveFailed": MessageLookupByLibrary.simpleMessage(
      "복원한 설정을 저장할 수 없습니다.",
    ),
    "uiErrorRestoreSnapshotLimit": MessageLookupByLibrary.simpleMessage(
      "로컬 복원 스냅샷이 256MiB를 초과합니다.",
    ),
    "uiErrorRestoreSymbolicLink": MessageLookupByLibrary.simpleMessage(
      "복원 대상에 심볼릭 링크가 있습니다.",
    ),
    "uiErrorRollbackSaveFailed": MessageLookupByLibrary.simpleMessage(
      "롤백 상태를 저장할 수 없습니다.",
    ),
    "uiErrorSaveIconSettings": MessageLookupByLibrary.simpleMessage(
      "아이콘 설정을 저장하지 못했습니다.",
    ),
    "uiErrorSaveNodeOverrides": MessageLookupByLibrary.simpleMessage(
      "로컬 노드 덮어쓰기를 저장하지 못했습니다. 다시 시도하세요.",
    ),
    "uiErrorSpeedTestStartService": MessageLookupByLibrary.simpleMessage(
      "속도 테스트를 실행하기 전에 서비스를 시작하세요.",
    ),
    "uiErrorSpeedTestUnavailable": MessageLookupByLibrary.simpleMessage(
      "속도 테스트를 사용할 수 없습니다.",
    ),
    "uiErrorUpdateNotificationIcon": MessageLookupByLibrary.simpleMessage(
      "알림 아이콘을 업데이트하지 못했습니다.",
    ),
    "uiErrorWarpProbeTimeout": MessageLookupByLibrary.simpleMessage(
      "WARP 프로브 시간이 초과되었습니다.",
    ),
    "uiErrorWarpProbeUnavailable": MessageLookupByLibrary.simpleMessage(
      "WARP 프로브를 사용할 수 없습니다.",
    ),
    "uiErrorsFound": MessageLookupByLibrary.simpleMessage("오류 발견"),
    "uiEstimatedBudgetReached": MessageLookupByLibrary.simpleMessage(
      "예산 도달 예상 시점",
    ),
    "uiEstimatedDailyAverage": MessageLookupByLibrary.simpleMessage("하루 예상 평균"),
    "uiEveryday": MessageLookupByLibrary.simpleMessage("일상 네트워크"),
    "uiExactByteDetails": MessageLookupByLibrary.simpleMessage("정확한 바이트 세부 정보"),
    "uiExcludesWARPAccountsHelperCredentialsRuntimeHistoryShared":
        MessageLookupByLibrary.simpleMessage(
          "WARP 계정, 헬퍼 인증 정보, 실행 기록, 공유 규칙 캐시, 지리 데이터 및 시스템 네트워크 상태는 제외됩니다. 외부 제공자는 여전히 네트워크 연결이 필요할 수 있습니다.",
        ),
    "uiExclusionEmptyGroup": m136,
    "uiExpandNavigation": MessageLookupByLibrary.simpleMessage("탐색 메뉴 펼치기"),
    "uiExportBackup": MessageLookupByLibrary.simpleMessage("백업 내보내기"),
    "uiExportIncompleteBackup": MessageLookupByLibrary.simpleMessage(
      "불완전한 백업 내보내기",
    ),
    "uiFallbackGroup": MessageLookupByLibrary.simpleMessage("폴백 그룹"),
    "uiFileIntegrityVerified": MessageLookupByLibrary.simpleMessage(
      "파일 무결성 확인 완료",
    ),
    "uiFilterDomains": MessageLookupByLibrary.simpleMessage("도메인 필터"),
    "uiFluid": MessageLookupByLibrary.simpleMessage("부드러움"),
    "uiFluxoraProxyUsageOnThisDeviceReachedOf": m137,
    "uiFontSize": MessageLookupByLibrary.simpleMessage("글꼴 크기"),
    "uiFormattingOnly": MessageLookupByLibrary.simpleMessage("서식만 변경"),
    "uiFreezeView": MessageLookupByLibrary.simpleMessage("보기 고정"),
    "uiFrostStrength": MessageLookupByLibrary.simpleMessage("반투명 효과 강도"),
    "uiFrostedGlass": MessageLookupByLibrary.simpleMessage("반투명 유리"),
    "uiGroupsMatchingCurrentDefinitions": MessageLookupByLibrary.simpleMessage(
      "현재 정의와 일치하는 그룹",
    ),
    "uiH": MessageLookupByLibrary.simpleMessage("시간"),
    "uiHTTPSService": MessageLookupByLibrary.simpleMessage("HTTPS 서비스"),
    "uiHaveFun": MessageLookupByLibrary.simpleMessage("Fluxora를 즐겨보세요"),
    "uiHighLatency": MessageLookupByLibrary.simpleMessage("높은 지연 시간"),
    "uiHistory": MessageLookupByLibrary.simpleMessage("조회 기록"),
    "uiHistoryIsReadOnlyOfflineConnectTheService":
        MessageLookupByLibrary.simpleMessage(
          "오프라인에서는 기록을 볼 수만 있습니다. 설정을 변경하려면 서비스에 연결하세요.",
        ),
    "uiHit": MessageLookupByLibrary.simpleMessage("적중"),
    "uiHorizontalPosition": MessageLookupByLibrary.simpleMessage("가로 위치"),
    "uiHourlyUsage": MessageLookupByLibrary.simpleMessage("시간대별 사용량"),
    "uiIConfirmExportingSecretsInPlaintext":
        MessageLookupByLibrary.simpleMessage(
          "암호화하지 않은 백업에 인증 정보와 비밀번호가 노출될 수 있음을 이해했습니다.",
        ),
    "uiIPInformation": MessageLookupByLibrary.simpleMessage("IP 정보"),
    "uiIPv4Address": MessageLookupByLibrary.simpleMessage("IPv4 주소"),
    "uiIPv4IPv6UseSystemResolutionWithoutStartingThe":
        MessageLookupByLibrary.simpleMessage(
          "IPv4 / IPv6은 서비스를 시작하지 않고 시스템 해석을 사용합니다. 다른 유형에는 코어가 필요합니다. 결과는 시스템 DNS, hosts 또는 VPN의 영향을 받을 수 있습니다.",
        ),
    "uiIPv6Address": MessageLookupByLibrary.simpleMessage("IPv6 주소"),
    "uiIconImageInvalid": MessageLookupByLibrary.simpleMessage(
      "읽을 수 있는 2 MB 미만 이미지를 선택하세요",
    ),
    "uiIconLibrary": MessageLookupByLibrary.simpleMessage("아이콘 라이브러리"),
    "uiIconSetURL": MessageLookupByLibrary.simpleMessage("아이콘 모음 URL"),
    "uiIconSetsCouldNotBeRead": MessageLookupByLibrary.simpleMessage(
      "아이콘 모음을 읽지 못했습니다",
    ),
    "uiIconSetsCouldNotBeReadSavedData": m138,
    "uiIconSettingFailed": MessageLookupByLibrary.simpleMessage("아이콘 설정 실패"),
    "uiIdentifiedOnly": MessageLookupByLibrary.simpleMessage("식별된 항목만"),
    "uiImportFile": MessageLookupByLibrary.simpleMessage("파일 가져오기"),
    "uiImportIconSetFromURL": MessageLookupByLibrary.simpleMessage(
      "URL에서 아이콘 모음 가져오기",
    ),
    "uiImportImage": MessageLookupByLibrary.simpleMessage("이미지 가져오기"),
    "uiImportURL": MessageLookupByLibrary.simpleMessage("URL 가져오기"),
    "uiIncludedAndExcludedData": MessageLookupByLibrary.simpleMessage(
      "포함 및 제외 데이터",
    ),
    "uiIncludesSettingsProfileBodiesDownloadedProxyProviderCaches":
        MessageLookupByLibrary.simpleMessage(
          "설정, 프로필 본문, 다운로드된 프록시 제공자 캐시, 스크립트, 체인 설정, 노드 재정의 및 아이콘 모음이 포함됩니다.",
        ),
    "uiIncompleteBackupOrInvalidConfiguration":
        MessageLookupByLibrary.simpleMessage("백업이 불완전하거나 설정이 유효하지 않습니다"),
    "uiIncompleteRecordsQuotaAlertsAreSuppressed":
        MessageLookupByLibrary.simpleMessage("기록이 불완전하여 한도 알림이 중지됩니다."),
    "uiInitiatorNotProvided": MessageLookupByLibrary.simpleMessage(
      "시작자: 제공되지 않음",
    ),
    "uiInterfaceMaterial": MessageLookupByLibrary.simpleMessage("인터페이스 재질"),
    "uiInvalidRegularExpression": MessageLookupByLibrary.simpleMessage(
      "유효하지 않은 정규 표현식",
    ),
    "uiIpSourcesUnavailable": MessageLookupByLibrary.simpleMessage(
      "공인 IP 서비스에서 유효한 데이터를 받지 못했습니다.",
    ),
    "uiItems": MessageLookupByLibrary.simpleMessage("개"),
    "uiKeepsGlobalHistory": MessageLookupByLibrary.simpleMessage("전체 기록 유지"),
    "uiKeepsSessionCountersAndAppRecords": MessageLookupByLibrary.simpleMessage(
      "이번 세션의 카운터와 앱 기록 유지",
    ),
    "uiLastObservation": MessageLookupByLibrary.simpleMessage("마지막 관측"),
    "uiLastSaved": MessageLookupByLibrary.simpleMessage("마지막 저장"),
    "uiLatencyNotTested": MessageLookupByLibrary.simpleMessage("지연 시간 테스트 안 함"),
    "uiLatencyTestFailed": MessageLookupByLibrary.simpleMessage("지연 시간 테스트 실패"),
    "uiLaunchAnimation": MessageLookupByLibrary.simpleMessage("시작 애니메이션"),
    "uiLegacyBackupsFromOtherClientsImportProfilesOnly":
        MessageLookupByLibrary.simpleMessage(
          "다른 클라이언트의 이전 형식 백업에서는 프로필만 가져옵니다.",
        ),
    "uiLegacyFormatNoIntegrityManifest": MessageLookupByLibrary.simpleMessage(
      "이전 형식: 무결성 매니페스트 없음",
    ),
    "uiLensStrength": MessageLookupByLibrary.simpleMessage("렌즈 효과 강도"),
    "uiLifetimeTraffic": MessageLookupByLibrary.simpleMessage("누적 총 트래픽"),
    "uiLightIcon": MessageLookupByLibrary.simpleMessage("밝은 아이콘"),
    "uiLine": MessageLookupByLibrary.simpleMessage("줄"),
    "uiLiquidGlass": MessageLookupByLibrary.simpleMessage("리퀴드 글래스"),
    "uiLive": MessageLookupByLibrary.simpleMessage("실시간"),
    "uiLiveSpeed": MessageLookupByLibrary.simpleMessage("실시간 속도"),
    "uiLoadingConfigurationOptions": MessageLookupByLibrary.simpleMessage(
      "설정 옵션 불러오는 중",
    ),
    "uiLoadingConnections": MessageLookupByLibrary.simpleMessage("연결 불러오는 중…"),
    "uiLocateCurrentNode": MessageLookupByLibrary.simpleMessage("현재 노드 찾기"),
    "uiLockedResumeAutomaticSelection": MessageLookupByLibrary.simpleMessage(
      "고정됨 · 자동 선택 재개",
    ),
    "uiLockedTapAgainToResumeAutomaticSelection":
        MessageLookupByLibrary.simpleMessage("고정됨 · 다시 누르면 자동 선택 재개"),
    "uiLookingUp": MessageLookupByLibrary.simpleMessage("조회 중…"),
    "uiLookup": MessageLookupByLibrary.simpleMessage("수동 조회"),
    "uiLookupCancelled": MessageLookupByLibrary.simpleMessage("조회가 취소되었습니다."),
    "uiLookupComplete": MessageLookupByLibrary.simpleMessage("조회 완료"),
    "uiMailServer": MessageLookupByLibrary.simpleMessage("메일 서버"),
    "uiManualLockResumeAutomatic": MessageLookupByLibrary.simpleMessage(
      "수동 고정 · 자동 선택 재개",
    ),
    "uiMatchIconByName": MessageLookupByLibrary.simpleMessage("이름으로 아이콘 매칭"),
    "uiMatchedRule": MessageLookupByLibrary.simpleMessage("일치한 규칙"),
    "uiMilliseconds": m139,
    "uiMiss": MessageLookupByLibrary.simpleMessage("미적중"),
    "uiMissingOrInvalidContentsBlockRestore":
        MessageLookupByLibrary.simpleMessage("내용이 누락되었거나 유효하지 않아 복원할 수 없습니다."),
    "uiMonochromeFTintedByTheSystem": MessageLookupByLibrary.simpleMessage(
      "단색 F이며 시스템이 색상을 지정합니다.",
    ),
    "uiMonth": MessageLookupByLibrary.simpleMessage("월"),
    "uiMonthlyHistory": MessageLookupByLibrary.simpleMessage("월별 기록"),
    "uiMonthlyStartDay": MessageLookupByLibrary.simpleMessage("매월 시작일(1–31)"),
    "uiMoreDifferences": m140,
    "uiMoreIssues": m141,
    "uiMoreProfiles": m142,
    "uiMotion": MessageLookupByLibrary.simpleMessage("동작 효과"),
    "uiMotionIntensity": MessageLookupByLibrary.simpleMessage("동작 효과 강도"),
    "uiMtuRange": MessageLookupByLibrary.simpleMessage(
      "MTU는 1280에서 65535 사이여야 합니다",
    ),
    "uiNTPOverride": MessageLookupByLibrary.simpleMessage("NTP 재정의"),
    "uiNXDOMAINTheDomainDoesNotExist": MessageLookupByLibrary.simpleMessage(
      "NXDOMAIN · 도메인이 존재하지 않습니다.",
    ),
    "uiNameNotFound": MessageLookupByLibrary.simpleMessage("도메인이 존재하지 않음"),
    "uiNetworkCellular": MessageLookupByLibrary.simpleMessage("모바일 네트워크"),
    "uiNetworkEthernet": MessageLookupByLibrary.simpleMessage("유선 네트워크"),
    "uiNetworkFixFailed": m143,
    "uiNextPage": MessageLookupByLibrary.simpleMessage("다음 페이지"),
    "uiNextPeriod": MessageLookupByLibrary.simpleMessage("다음 기간"),
    "uiNoAppRecords": MessageLookupByLibrary.simpleMessage("앱 기록 없음"),
    "uiNoConfirmedErrors": MessageLookupByLibrary.simpleMessage("확인된 오류 없음"),
    "uiNoDestinationsSavedHistoryIsKeptWhenOff":
        MessageLookupByLibrary.simpleMessage("접속 주소는 저장하지 않습니다. 꺼도 기록은 유지됩니다."),
    "uiNoIconsFound": MessageLookupByLibrary.simpleMessage("아이콘을 찾을 수 없습니다"),
    "uiNoLiveTraffic": MessageLookupByLibrary.simpleMessage("실시간 트래픽 없음"),
    "uiNoMatchingObservedConnections": MessageLookupByLibrary.simpleMessage(
      "일치하는 관측 연결이 없습니다",
    ),
    "uiNoMatchingRecords": MessageLookupByLibrary.simpleMessage(
      "일치하는 기록이 없습니다.",
    ),
    "uiNoNamedProviderUsesProfileDNSAndroidManages":
        MessageLookupByLibrary.simpleMessage(
          "지정된 제공자가 없습니다. 프로필의 DNS를 사용하며 자동 모드는 Android가 관리합니다.",
        ),
    "uiNoRecords": MessageLookupByLibrary.simpleMessage("기록 없음"),
    "uiNoRecordsOfThisType": MessageLookupByLibrary.simpleMessage(
      "이 유형의 레코드 없음",
    ),
    "uiNoRecordsYet": MessageLookupByLibrary.simpleMessage("아직 기록 없음"),
    "uiNoRecordsYetStartRecordingThenBrowseNormally":
        MessageLookupByLibrary.simpleMessage(
          "아직 기록이 없습니다. 기록을 시작한 후 평소처럼 탐색하세요.",
        ),
    "uiNoSettings": MessageLookupByLibrary.simpleMessage("사용 가능한 설정이 없습니다"),
    "uiNoTrendRecorded": MessageLookupByLibrary.simpleMessage("추이 기록 없음"),
    "uiNode": m144,
    "uiNodePath": MessageLookupByLibrary.simpleMessage("경로"),
    "uiNodesAndProviders": MessageLookupByLibrary.simpleMessage("노드 및 제공자"),
    "uiNotAvailableFromOS": MessageLookupByLibrary.simpleMessage(
      "운영체제에서 제공하지 않음",
    ),
    "uiNotCached": MessageLookupByLibrary.simpleMessage("캐시하지 않음"),
    "uiNotProvided": MessageLookupByLibrary.simpleMessage("제공되지 않음"),
    "uiNotRecorded": MessageLookupByLibrary.simpleMessage("기록되지 않음"),
    "uiNotificationSmallIcon": MessageLookupByLibrary.simpleMessage(
      "알림 작은 아이콘",
    ),
    "uiNotifiedThisCycle": MessageLookupByLibrary.simpleMessage("이번 주기에 알림 완료"),
    "uiNow": MessageLookupByLibrary.simpleMessage("지금"),
    "uiObservedPath": MessageLookupByLibrary.simpleMessage("관측된 경로"),
    "uiObservedTerminal": m145,
    "uiOffLiveSpeedIsUnaffected": MessageLookupByLibrary.simpleMessage(
      "꺼짐 · 실시간 속도에는 영향 없음",
    ),
    "uiOffThisDeviceOnly": MessageLookupByLibrary.simpleMessage("꺼짐 · 이 기기만"),
    "uiOfflineHistory": MessageLookupByLibrary.simpleMessage("오프라인 기록"),
    "uiOmitSecretsAndSubscriptionURLs": MessageLookupByLibrary.simpleMessage(
      "비밀 정보와 구독 URL을 포함하지 마세요",
    ),
    "uiOnlyAppAttributionIsClearedGlobalHistoryIs":
        MessageLookupByLibrary.simpleMessage(
          "로컬 앱별 분류 기록만 지웁니다. 전체 기록은 유지됩니다.",
        ),
    "uiOnlyFluxoraProxyTrafficOnThisDeviceNot":
        MessageLookupByLibrary.simpleMessage(
          "이 기기의 Fluxora 프록시 트래픽만 집계합니다. 통신사 요금제나 구독 잔여량이 아닙니다.",
        ),
    "uiOnlyFormattingCommentsOrMappingKeyOrderChanged":
        MessageLookupByLibrary.simpleMessage(
          "서식, 주석 또는 매핑 키 순서만 변경되었으며, 분석된 내용은 동일합니다.",
        ),
    "uiOnlyThisAppSHistoryAndSessionCounters":
        MessageLookupByLibrary.simpleMessage(
          "이 앱의 기록과 이번 세션의 카운터만 지웁니다. 전체 기록은 유지됩니다.",
        ),
    "uiOrderMayAffectBehavior": MessageLookupByLibrary.simpleMessage(
      " · 순서가 동작에 영향을 줄 수 있음",
    ),
    "uiOtherRules": MessageLookupByLibrary.simpleMessage("기타 규칙"),
    "uiOtherSettings": MessageLookupByLibrary.simpleMessage("기타 설정"),
    "uiOverrideCandidatePartial": MessageLookupByLibrary.simpleMessage(
      "덮어쓰기 후보(일부)",
    ),
    "uiPREPreview": MessageLookupByLibrary.simpleMessage("PRE · 미리 보기"),
    "uiPaddingBytes": m146,
    "uiPageBackground": MessageLookupByLibrary.simpleMessage("페이지 배경"),
    "uiPagePreview": MessageLookupByLibrary.simpleMessage("페이지 미리보기"),
    "uiPartial": MessageLookupByLibrary.simpleMessage(" · 일부 기록"),
    "uiPartialRecordsObservedTrafficOnly": MessageLookupByLibrary.simpleMessage(
      "일부 기록: 관측된 트래픽만 포함",
    ),
    "uiPathUnavailable": MessageLookupByLibrary.simpleMessage("경로 정보 없음"),
    "uiPause": MessageLookupByLibrary.simpleMessage("기록 일시 중지"),
    "uiPeakDay": MessageLookupByLibrary.simpleMessage("최대 사용 일"),
    "uiPeakHour": MessageLookupByLibrary.simpleMessage("최대 사용 시간대"),
    "uiPeakMonth": MessageLookupByLibrary.simpleMessage("최대 사용 월"),
    "uiPerRecordedDay": MessageLookupByLibrary.simpleMessage("기록된 일의 평균"),
    "uiPerRecordedHour": MessageLookupByLibrary.simpleMessage("기록된 시간대의 평균"),
    "uiPerRecordedMonth": MessageLookupByLibrary.simpleMessage("기록된 월의 평균"),
    "uiPerSecond": MessageLookupByLibrary.simpleMessage("초당"),
    "uiPeriodChange": MessageLookupByLibrary.simpleMessage("기간 변화"),
    "uiPreflightFindings": m147,
    "uiPreviewLaunch": MessageLookupByLibrary.simpleMessage("시작 화면 미리 보기"),
    "uiPreviewOnlyNotApplied": MessageLookupByLibrary.simpleMessage(
      "미리 보기 전용 · 적용되지 않음",
    ),
    "uiPreviewOnlyNothingApplied": MessageLookupByLibrary.simpleMessage(
      "미리보기만 표시하며 아직 적용되지 않았습니다",
    ),
    "uiPreviewRestore": MessageLookupByLibrary.simpleMessage("복원 미리보기"),
    "uiPreviewShortenedCopyTheFullResultsToInspect":
        MessageLookupByLibrary.simpleMessage(
          "미리보기가 축약되었습니다. 확인하려면 전체 결과를 복사하세요.",
        ),
    "uiPreviousPage": MessageLookupByLibrary.simpleMessage("이전 페이지"),
    "uiPreviousPeriod": MessageLookupByLibrary.simpleMessage("이전 기간"),
    "uiPriorityFailed": m148,
    "uiPrivateDnsRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "비공개 DNS를 업데이트하지 못했습니다. 비공개 DNS를 켜 둔 상태에서 다시 연결한 후 재시도하세요.",
    ),
    "uiPrivateNetwork": MessageLookupByLibrary.simpleMessage("LAN / 사설 네트워크"),
    "uiProbeResponded": MessageLookupByLibrary.simpleMessage("지연 시간 테스트 응답 수신"),
    "uiProcessPath": MessageLookupByLibrary.simpleMessage("프로세스 경로"),
    "uiProcessRuleScope": MessageLookupByLibrary.simpleMessage(
      "Core는 대소문자나 UID를 구분하지 않고 이 경로와 일치합니다. 다른 일치 프로세스에도 영향을 줄 수 있습니다.",
    ),
    "uiProcessingBackupOperation": MessageLookupByLibrary.simpleMessage(
      "백업 작업 처리 중",
    ),
    "uiProfilesScripts": m149,
    "uiProtocolDetails": MessageLookupByLibrary.simpleMessage("프로토콜 세부정보"),
    "uiProviderInvalid": MessageLookupByLibrary.simpleMessage(
      "프록시 제공자 설정이 잘못되었습니다",
    ),
    "uiProviderNodeAmbiguous": m150,
    "uiProviderNodeCycle": m151,
    "uiProviderNodeMissing": m152,
    "uiProxyService": MessageLookupByLibrary.simpleMessage("프록시 서비스"),
    "uiProxyUsageReminder": MessageLookupByLibrary.simpleMessage("프록시 사용량 알림"),
    "uiQuery": MessageLookupByLibrary.simpleMessage("쿼리"),
    "uiQueryDetails": MessageLookupByLibrary.simpleMessage("조회 세부정보"),
    "uiQuerySentToGoogle": MessageLookupByLibrary.simpleMessage(
      "Google로 보낼 쿼리",
    ),
    "uiQueryThisDomain": MessageLookupByLibrary.simpleMessage("이 도메인 DNS 조회"),
    "uiQuickSettings": MessageLookupByLibrary.simpleMessage("빠른 설정"),
    "uiQuickStartFailed": m153,
    "uiREFUSEDTheDNSServerRefusedTheQuery":
        MessageLookupByLibrary.simpleMessage("REFUSED · DNS 서버가 쿼리를 거부했습니다."),
    "uiReading": MessageLookupByLibrary.simpleMessage("읽기 환경"),
    "uiReadingSystemSettings": MessageLookupByLibrary.simpleMessage(
      "시스템 설정 읽는 중…",
    ),
    "uiRecordAppTraffic": MessageLookupByLibrary.simpleMessage("앱 트래픽 기록"),
    "uiRecordType": MessageLookupByLibrary.simpleMessage("레코드 유형"),
    "uiRecorded": MessageLookupByLibrary.simpleMessage("기록됨"),
    "uiRecordedByCoreForThisConnectionNotA":
        MessageLookupByLibrary.simpleMessage(
          "이 연결에 대해 코어가 기록한 정보이며 전체 물리 경로나 공용망 출구를 나타내지는 않습니다.",
        ),
    "uiRecording": MessageLookupByLibrary.simpleMessage("기록 중"),
    "uiRecordingPaused": MessageLookupByLibrary.simpleMessage("기록 일시 중지됨"),
    "uiRecordingSince": MessageLookupByLibrary.simpleMessage("기록 시작 시점"),
    "uiRecordsFound": m154,
    "uiRecordsUntilPausedOrTheCoreStopsKeeps":
        MessageLookupByLibrary.simpleMessage(
          "일시 중지하거나 코어가 중지할 때까지 기록합니다. 최근 10분 동안의 코어 DNS 요청을 최대 300개까지 메모리에 보관합니다. 수동 조회와 앱 자체 암호화 DNS는 제외됩니다.",
        ),
    "uiReducedEffects": MessageLookupByLibrary.simpleMessage("효과 줄이기 · 흐림 없음"),
    "uiRefreshFailedShowingTheLastSnapshot":
        MessageLookupByLibrary.simpleMessage("새로고침에 실패했습니다. 마지막 상태를 표시합니다."),
    "uiRefused": MessageLookupByLibrary.simpleMessage("조회 거부됨"),
    "uiRegularExpression": MessageLookupByLibrary.simpleMessage("정규 표현식"),
    "uiRejectTarget": MessageLookupByLibrary.simpleMessage("거부"),
    "uiReminderQuotaGiB": MessageLookupByLibrary.simpleMessage("알림 한도(GiB)"),
    "uiReminderSettingsCouldNotBeReadOrSaved":
        MessageLookupByLibrary.simpleMessage(
          "알림 설정을 읽거나 저장하지 못했습니다. 다시 시도하세요.",
        ),
    "uiRemoveCurrentSet": MessageLookupByLibrary.simpleMessage("현재 아이콘 모음 제거"),
    "uiRemoveIconFailed": MessageLookupByLibrary.simpleMessage(
      "아이콘을 제거할 수 없습니다",
    ),
    "uiReordered": MessageLookupByLibrary.simpleMessage("순서 변경"),
    "uiReplaceImage": MessageLookupByLibrary.simpleMessage("이미지 교체"),
    "uiRequestCancelled": MessageLookupByLibrary.simpleMessage("요청이 취소됨"),
    "uiRequired": MessageLookupByLibrary.simpleMessage("필수"),
    "uiResetBackground": MessageLookupByLibrary.simpleMessage("배경 초기화"),
    "uiResetLocalReminder": MessageLookupByLibrary.simpleMessage("로컬 알림 초기화"),
    "uiResetSession": MessageLookupByLibrary.simpleMessage("이번 세션 초기화"),
    "uiResolutionFailed": MessageLookupByLibrary.simpleMessage("해석 실패"),
    "uiResolutionInspection": MessageLookupByLibrary.simpleMessage(
      "이름 해석 및 식별",
    ),
    "uiResolutionTimedOut": MessageLookupByLibrary.simpleMessage("해석 시간 초과"),
    "uiResolved": MessageLookupByLibrary.simpleMessage("해석 완료"),
    "uiResolvedRecords": MessageLookupByLibrary.simpleMessage("조회된 레코드"),
    "uiResolver": MessageLookupByLibrary.simpleMessage("리졸버"),
    "uiResponseCodeAuthorityAndEDNSOptions":
        MessageLookupByLibrary.simpleMessage("응답 코드, 권한 있는 DNS 레코드 및 EDNS 옵션"),
    "uiRestorePreview": MessageLookupByLibrary.simpleMessage("복원 미리보기"),
    "uiResult": MessageLookupByLibrary.simpleMessage("결과"),
    "uiResumeUpdates": MessageLookupByLibrary.simpleMessage("업데이트 재개"),
    "uiRetryReadingSystemIcon": MessageLookupByLibrary.simpleMessage(
      "시스템 아이콘 다시 읽기",
    ),
    "uiReuseConnections": MessageLookupByLibrary.simpleMessage("연결 재사용"),
    "uiReviewingConfiguration": MessageLookupByLibrary.simpleMessage("구성 검토 중"),
    "uiRoutingModeChanged": MessageLookupByLibrary.simpleMessage(
      "라우팅 모드가 변경되었습니다. 전환 카드를 다시 여세요.",
    ),
    "uiRoutingTools": MessageLookupByLibrary.simpleMessage("라우팅 도구"),
    "uiRuleUnavailable": MessageLookupByLibrary.simpleMessage("규칙 정보 없음"),
    "uiRulesAndProviders": MessageLookupByLibrary.simpleMessage("규칙 및 제공자"),
    "uiSAgo": MessageLookupByLibrary.simpleMessage("60초 전"),
    "uiSaveInAppIcon": MessageLookupByLibrary.simpleMessage("앱 내부 아이콘 저장"),
    "uiSavedColours": MessageLookupByLibrary.simpleMessage("저장된 색상"),
    "uiSavedLocallyHistoryIsKeptWhenOff": MessageLookupByLibrary.simpleMessage(
      "기기에 저장됩니다. 꺼도 기록은 유지됩니다.",
    ),
    "uiSavedRaw": MessageLookupByLibrary.simpleMessage("저장된 원본 설정"),
    "uiSavedRawConfigurationEditorDraftOverridesAndRuntime":
        MessageLookupByLibrary.simpleMessage(
          "저장된 원본 설정 → 편집기 초안. 덮어쓰기 및 실행 시 검증은 아직 수행되지 않았습니다.",
        ),
    "uiSavedRawConfigurationLocalOverrideCandidateIncludesNode":
        MessageLookupByLibrary.simpleMessage(
          "저장된 원본 설정 → 로컬 덮어쓰기 후보. 노드, 규칙 및 활성화된 DNS 덮어쓰기를 포함합니다. 스크립트, 통합 및 플랫폼 패치는 아직 실행되지 않았습니다.",
        ),
    "uiSavesTheInAppIconDynamicInstalledApp":
        MessageLookupByLibrary.simpleMessage(
          "앱 내부 아이콘을 저장합니다. 이 플랫폼에서는 설치된 앱의 시스템 아이콘을 동적으로 변경할 수 없습니다.",
        ),
    "uiScanForUpToSecondsCancelAnytimeOnly":
        MessageLookupByLibrary.simpleMessage(
          "최대 90초 동안 검사하며 언제든 취소할 수 있습니다. 현재 네트워크에서 확인된 WARP 출구만 표시합니다.",
        ),
    "uiScanUnsupported": MessageLookupByLibrary.simpleMessage(
      "이 기기에서는 스캔을 지원하지 않습니다.",
    ),
    "uiSchema": MessageLookupByLibrary.simpleMessage("형식 버전"),
    "uiScriptContentMissing": m155,
    "uiScriptExcerpt": m156,
    "uiSearchAppNameOrID": MessageLookupByLibrary.simpleMessage(
      "앱 이름 또는 ID 검색",
    ),
    "uiSearchIcons": MessageLookupByLibrary.simpleMessage("아이콘 검색"),
    "uiSecretChangedHidden": MessageLookupByLibrary.simpleMessage(
      " · 민감한 정보 변경됨(숨김)",
    ),
    "uiSecretChangedValuesAreHidden": MessageLookupByLibrary.simpleMessage(
      "비밀 정보가 변경되었습니다. 값은 숨겨져 있습니다.",
    ),
    "uiSelectThisProfileToTestLatency": MessageLookupByLibrary.simpleMessage(
      "이 프로필을 선택하면 지연 시간을 테스트할 수 있습니다",
    ),
    "uiSelectedConfirmedByCore": MessageLookupByLibrary.simpleMessage(
      "선택됨 · Core에서 확인됨",
    ),
    "uiSelectedNotConfirmedByARunningCore":
        MessageLookupByLibrary.simpleMessage("선택됨 · 실행 중인 Core에서 아직 확인되지 않음"),
    "uiService": MessageLookupByLibrary.simpleMessage("서비스"),
    "uiServiceIcons": MessageLookupByLibrary.simpleMessage("서비스 아이콘"),
    "uiServiceLocation": MessageLookupByLibrary.simpleMessage("서비스 위치"),
    "uiSession": MessageLookupByLibrary.simpleMessage("이번 세션"),
    "uiSessionAppUsage": MessageLookupByLibrary.simpleMessage("이번 세션의 앱 사용량"),
    "uiSessionTotal": MessageLookupByLibrary.simpleMessage("현재 세션 · 총 트래픽"),
    "uiSessionTotal2": MessageLookupByLibrary.simpleMessage("이번 세션 합계"),
    "uiSettingsAndReferences": MessageLookupByLibrary.simpleMessage("설정 및 참조"),
    "uiSettingsCouldNotBeSavedPleaseRetry":
        MessageLookupByLibrary.simpleMessage("설정을 저장하지 못했습니다. 다시 시도하세요."),
    "uiShareOfObservedAppTraffic": MessageLookupByLibrary.simpleMessage(
      "관측된 앱 트래픽의 비율",
    ),
    "uiShared": MessageLookupByLibrary.simpleMessage("공유"),
    "uiSharedAcrossHomeProxiesProfilesAndSettings":
        MessageLookupByLibrary.simpleMessage("홈, 프록시, 프로필, 설정에서 배경 공유"),
    "uiSharedUIDRecordedAsAGroupIndividualApps":
        MessageLookupByLibrary.simpleMessage(
          "공유 UID는 하나로 기록되어 개별 앱으로 구분할 수 없습니다. 현재 설치 상태는 확인되지 않았습니다.",
        ),
    "uiShowMore": MessageLookupByLibrary.simpleMessage("더 보기"),
    "uiShowMore2": m157,
    "uiShowSelectedNodeInNotification": MessageLookupByLibrary.simpleMessage(
      "알림에 선택한 노드 표시",
    ),
    "uiShowSubscriptionInNotification": MessageLookupByLibrary.simpleMessage(
      "알림에 구독 표시",
    ),
    "uiShowingTheFirstFindings": MessageLookupByLibrary.simpleMessage(
      "처음 20개 항목을 표시합니다.",
    ),
    "uiShownInAboutThemePreviewsAndTheDesktop":
        MessageLookupByLibrary.simpleMessage(
          "앱 정보, 테마 미리보기, 데스크톱 사이드바에 표시됩니다.",
        ),
    "uiShownInTheAppAndAvailableAsA": MessageLookupByLibrary.simpleMessage(
      "앱 안에 표시되며 홈 화면 바로가기로도 추가할 수 있습니다.",
    ),
    "uiSince": MessageLookupByLibrary.simpleMessage("시작 시점"),
    "uiSnellV6Mode": MessageLookupByLibrary.simpleMessage("Snell v6 모드"),
    "uiSnellV6PSKMustBeBytes": MessageLookupByLibrary.simpleMessage(
      "Snell v6 PSK는 12–255바이트여야 합니다",
    ),
    "uiSomeSubscriptionSourcesHaveNoNodesYet":
        MessageLookupByLibrary.simpleMessage("일부 구독 소스에 아직 노드가 없습니다"),
    "uiSourceAndLicense": MessageLookupByLibrary.simpleMessage("출처 및 라이선스"),
    "uiSources": MessageLookupByLibrary.simpleMessage("구독 3개"),
    "uiSpeedTest": MessageLookupByLibrary.simpleMessage("속도 테스트"),
    "uiSpeedTestUnanswered": MessageLookupByLibrary.simpleMessage(
      "코어가 속도 테스트에 응답하지 않았습니다.",
    ),
    "uiSpeedTrend": MessageLookupByLibrary.simpleMessage("속도 추이"),
    "uiStartRecording": MessageLookupByLibrary.simpleMessage("기록 시작"),
    "uiStartTheServiceBeforeRecording": MessageLookupByLibrary.simpleMessage(
      "기록을 시작하기 전에 서비스를 시작하세요.",
    ),
    "uiStartsANewSessionDisplayBaselineHistoryAnd":
        MessageLookupByLibrary.simpleMessage(
          "현재 시점을 기준으로 이번 세션의 표시 카운터를 다시 시작합니다. 기록과 연결은 유지됩니다.",
        ),
    "uiStatisticsAreUnavailableOrOnlyPartlyRecoveredPlease":
        MessageLookupByLibrary.simpleMessage(
          "통계를 사용할 수 없거나 일부만 복구되었습니다. 다시 시도하세요.",
        ),
    "uiStatisticsOptions": MessageLookupByLibrary.simpleMessage("통계 옵션"),
    "uiStatisticsUnavailableShowingSavedRecords":
        MessageLookupByLibrary.simpleMessage("통계를 사용할 수 없습니다. 저장된 기록을 표시합니다."),
    "uiStatusUnknown": MessageLookupByLibrary.simpleMessage("상태 알 수 없음"),
    "uiSuccessful": MessageLookupByLibrary.simpleMessage("성공"),
    "uiSupportAbout": MessageLookupByLibrary.simpleMessage("지원 및 정보"),
    "uiSwipeUpToHideDownToShow": MessageLookupByLibrary.simpleMessage(
      "위로 밀면 숨기고 아래로 밀면 표시",
    ),
    "uiTerminalNodeUnknown": MessageLookupByLibrary.simpleMessage(
      "최종 노드 알 수 없음",
    ),
    "uiTestingLatency": MessageLookupByLibrary.simpleMessage("지연 시간 테스트 중"),
    "uiTextRecord": MessageLookupByLibrary.simpleMessage("텍스트 레코드"),
    "uiTheControllerReturnedAnInvalidDNSResponse":
        MessageLookupByLibrary.simpleMessage("컨트롤러가 잘못된 DNS 응답을 반환했습니다."),
    "uiTheCoreCouldNotCompleteTheLookupCheck":
        MessageLookupByLibrary.simpleMessage(
          "코어에서 조회를 완료할 수 없습니다. DNS 구성을 확인한 후 다시 시도하세요.",
        ),
    "uiTheCoreIsUnavailableLookUpIPv4IPv6": MessageLookupByLibrary.simpleMessage(
      "코어를 사용할 수 없습니다. 시스템 리졸버로 IPv4 / IPv6 주소를 조회하거나 서비스를 시작해 코어 결과를 확인하세요.",
    ),
    "uiTheDNSServerFailedToResolveTheName":
        MessageLookupByLibrary.simpleMessage(
          "DNS 서버가 이름을 해석하지 못했습니다(SERVFAIL). 다른 리졸버와 비교해 보세요.",
        ),
    "uiTheDisplayLimitWasReachedChecksStillCovered":
        MessageLookupByLibrary.simpleMessage(
          "표시 한도에 도달했지만 검사는 전체 설정을 대상으로 수행되었습니다.",
        ),
    "uiTheLauncherDeclinedTheShortcutRequest":
        MessageLookupByLibrary.simpleMessage("런처가 바로가기 생성 요청을 거부했습니다"),
    "uiTheLocalControllerIsUnavailableOrItsActive":
        MessageLookupByLibrary.simpleMessage(
          "로컬 컨트롤러를 사용할 수 없거나 활성 엔드포인트와 자격 증명이 준비되지 않았습니다.",
        ),
    "uiTheLookupTimedOutRetryOrCheckThe": MessageLookupByLibrary.simpleMessage(
      "조회 시간이 초과되었습니다. 다시 시도하거나 현재 DNS 구성을 확인하세요.",
    ),
    "uiTheOperationDidNotFinishCheckTheFile":
        MessageLookupByLibrary.simpleMessage(
          "작업이 완료되지 않았습니다. 파일과 저장소 권한을 확인한 후 다시 시도하세요.",
        ),
    "uiTheRequestTimedOutRecordingStatusIsUnavailable":
        MessageLookupByLibrary.simpleMessage(
          "요청 시간이 초과되었습니다. 기록 상태를 사용할 수 없습니다. 다시 시도하세요.",
        ),
    "uiTheResponseHasTheTCFlagAnswersMay": MessageLookupByLibrary.simpleMessage(
      "응답에 TC 플래그가 있어 답변이 불완전할 수 있습니다.",
    ),
    "uiTheSourceIsTheAggregateBaseSubscriptionThe":
        MessageLookupByLibrary.simpleMessage(
          "원본은 통합의 기본 구독이며, 전체 통합 결과는 아직 알 수 없습니다.",
        ),
    "uiTheSystemCouldNotResolveThisAddressCheck":
        MessageLookupByLibrary.simpleMessage(
          "시스템에서 이 주소를 해석할 수 없습니다. 네트워크를 확인하거나 다른 주소 유형을 시도하거나 서비스를 시작해 DNS 리졸버를 비교하세요.",
        ),
    "uiThisCoreDoesNotProvideTheDNSQuery": MessageLookupByLibrary.simpleMessage(
      "이 코어는 DNS 쿼리 API를 제공하지 않습니다.",
    ),
    "uiThisCoreDoesNotSupportThisRecordType":
        MessageLookupByLibrary.simpleMessage("이 코어는 이 레코드 유형을 지원하지 않습니다."),
    "uiTimeNewestFirst": MessageLookupByLibrary.simpleMessage("시간: 최신순"),
    "uiTimeOldestFirst": MessageLookupByLibrary.simpleMessage("시간: 오래된 순"),
    "uiToolsResources": MessageLookupByLibrary.simpleMessage("도구 및 리소스"),
    "uiTotal": MessageLookupByLibrary.simpleMessage("합계"),
    "uiTraffic": MessageLookupByLibrary.simpleMessage("트래픽"),
    "uiTrafficSettings": MessageLookupByLibrary.simpleMessage("트래픽 설정"),
    "uiTrafficTrend": MessageLookupByLibrary.simpleMessage("트래픽 추이"),
    "uiTrafficTrendUseLeftAndRightArrowsTo":
        MessageLookupByLibrary.simpleMessage(
          "트래픽 추이입니다. 왼쪽 및 오른쪽 화살표 키로 선택하세요.",
        ),
    "uiTrayIcon": MessageLookupByLibrary.simpleMessage("트레이 아이콘"),
    "uiType": MessageLookupByLibrary.simpleMessage("유형"),
    "uiUnableToLoadOptions": MessageLookupByLibrary.simpleMessage(
      "옵션을 불러올 수 없음",
    ),
    "uiUnableToStartTheProbeCheckThatThe": MessageLookupByLibrary.simpleMessage(
      "검사를 시작할 수 없습니다. 서비스가 실행 중이고 네트워크를 사용할 수 있는지 확인하세요.",
    ),
    "uiUnassignedDateAllTime": MessageLookupByLibrary.simpleMessage(
      "날짜 미지정(누적)",
    ),
    "uiUnavailableCheckTheNetworkAndTapToRetry":
        MessageLookupByLibrary.simpleMessage(
          "현재 읽을 수 없습니다. 네트워크를 확인한 후 탭하여 다시 시도하세요.",
        ),
    "uiUnidentifiedTrafficIsNotAssignedToOtherApps":
        MessageLookupByLibrary.simpleMessage("식별되지 않은 트래픽은 다른 앱에 할당하지 않습니다."),
    "uiUnknownHelperError": MessageLookupByLibrary.simpleMessage(
      "보조 서비스에서 알 수 없는 오류 발생",
    ),
    "uiUnknownSource": MessageLookupByLibrary.simpleMessage("알 수 없는 출처"),
    "uiUnlimitedTraffic": MessageLookupByLibrary.simpleMessage("무제한 트래픽"),
    "uiUnofficialQureStyleSVGSetByAaANDkkReference":
        MessageLookupByLibrary.simpleMessage(
          "aaANDkk의 비공식 Qure Style SVG 모음입니다. 참조하거나 다시 그린 아이콘은 학습용이며 상업적으로 사용할 수 없습니다. 제3자 자료에는 각 자료의 라이선스가 적용됩니다.",
        ),
    "uiUnshaped": MessageLookupByLibrary.simpleMessage("트래픽 셰이핑 안 함"),
    "uiUpdateTheCoreToAVersionThatSupports":
        MessageLookupByLibrary.simpleMessage("DNS 기록을 지원하는 버전으로 코어를 업데이트하세요."),
    "uiUpdating": MessageLookupByLibrary.simpleMessage("업데이트 중"),
    "uiUpstreamDNSNotProvided": MessageLookupByLibrary.simpleMessage(
      "업스트림 DNS: 제공되지 않음",
    ),
    "uiUrlTestGroup": MessageLookupByLibrary.simpleMessage("지연 시간에 따른 자동 선택"),
    "uiUsageAnalysis": MessageLookupByLibrary.simpleMessage("사용량 분석"),
    "uiUseAutomaticMatch": MessageLookupByLibrary.simpleMessage("자동 매칭 사용"),
    "uiUseGroup": m158,
    "uiUsePreset": MessageLookupByLibrary.simpleMessage("프리셋 사용"),
    "uiUseSystemAddressLookup": MessageLookupByLibrary.simpleMessage(
      "시스템 주소 조회 사용",
    ),
    "uiUsesTheCoreDNSCacheAndPoliciesSee": MessageLookupByLibrary.simpleMessage(
      "코어 DNS 캐시와 정책을 사용합니다. Fake-IP 응답은 기록에서 확인하세요.",
    ),
    "uiUsesTheLastDayOfShorterMonthsCalendar":
        MessageLookupByLibrary.simpleMessage(
          "해당 날짜가 없는 달에는 마지막 날을 사용합니다. 달력 기준 월별 통계는 유지됩니다.",
        ),
    "uiUsesThisResolverForOneLookupWithoutChanging":
        MessageLookupByLibrary.simpleMessage(
          "프로필을 변경하지 않고 한 번의 조회에 이 리졸버를 사용합니다. 코어 서비스가 필요합니다.",
        ),
    "uiValidationDoesNotGuaranteeRuntimeSuccessScriptsWere":
        MessageLookupByLibrary.simpleMessage(
          "검증을 통과해도 정상 실행이 보장되지는 않습니다. 스크립트는 실행하지 않았습니다. 신뢰할 수 있는 백업만 복원하세요.",
        ),
    "uiVerticalPosition": MessageLookupByLibrary.simpleMessage("세로 위치"),
    "uiViewBackup": MessageLookupByLibrary.simpleMessage("백업 보기"),
    "uiViewBackups": MessageLookupByLibrary.simpleMessage("백업 보기"),
    "uiWaitingForDNSRequests": MessageLookupByLibrary.simpleMessage(
      "DNS 요청 대기 중…",
    ),
    "uiWaitingForSamples": MessageLookupByLibrary.simpleMessage("샘플 대기 중"),
    "uiWakeLock": MessageLookupByLibrary.simpleMessage("절전 방지"),
    "uiWarning": MessageLookupByLibrary.simpleMessage("경고"),
    "uiWarpActive": MessageLookupByLibrary.simpleMessage("WARP 활성화됨 (warp=on)"),
    "uiWarpAnycastNode": MessageLookupByLibrary.simpleMessage("Anycast 노드"),
    "uiWarpDeviceReady": m159,
    "uiWarpEndpointDetails": m160,
    "uiWarpGuideCheck": MessageLookupByLibrary.simpleMessage(
      "• 연결 검사: 현재 WARP 아웃바운드로 Cloudflare Trace와 Google 테스트 주소를 요청해 WARP 상태, 출구 IP 및 접근 결과를 표시합니다. 모든 앱이 WARP를 사용한다는 뜻은 아닙니다.",
    ),
    "uiWarpGuideDirect": MessageLookupByLibrary.simpleMessage(
      "• WARP에 직접 연결: 현재 네트워크에서 연결하며 WireGuard UDP 엔드포인트에 접근할 수 있어야 합니다.",
    ),
    "uiWarpGuideEndpoints": MessageLookupByLibrary.simpleMessage(
      "• 우선 엔드포인트: 사용 가능한 WireGuard 엔드포인트를 선택하고 연결을 검사합니다. 지연이 낮아도 WARP 핸드셰이크나 웹사이트 접근 성공을 보장하지는 않습니다.",
    ),
    "uiWarpGuideOverProxy": MessageLookupByLibrary.simpleMessage(
      "• 프록시를 통한 WARP: 선택한 프록시에 연결한 뒤 WARP에 연결합니다. 진입 프록시는 UDP 전달을 지원해야 합니다. WARP 출구를 사용하지만 웹사이트 인증과 지역 제한은 대상 사이트에 따라 달라집니다.",
    ),
    "uiWarpGuideProxyOver": MessageLookupByLibrary.simpleMessage(
      "• WARP를 통한 프록시: WARP에 연결한 뒤 프록시 노드에 연결합니다. 최종 출구는 프록시 노드입니다. 진입 프록시가 없는 일반 노드에 적용되며 기존 체인은 유지됩니다. 연결 여부는 네트워크와 노드에 따라 달라집니다.",
    ),
    "uiWarpHandshakeCompatibility": MessageLookupByLibrary.simpleMessage(
      "핸드셰이크 호환성",
    ),
    "uiWarpHandshakeCompatibilityHint": MessageLookupByLibrary.simpleMessage(
      "일부 네트워크의 핸드셰이크 시간 초과를 개선할 수 있습니다.",
    ),
    "uiWarpLicensePrompt": MessageLookupByLibrary.simpleMessage(
      "WARP+ 라이선스 키를 입력하세요.",
    ),
    "uiWarpPlusActive": m161,
    "uiWarpRuleExample": m162,
    "uiWarpRulesConfigured": m163,
    "uiWarpRulesSaved": m164,
    "uiWarpScanningEndpoints": m165,
    "uiWarpSelectedEntry": m166,
    "uiWeek": MessageLookupByLibrary.simpleMessage("주"),
    "uiWidenTheWindowToExpandNavigation": MessageLookupByLibrary.simpleMessage(
      "창 너비를 넓히면 탐색 메뉴를 펼칠 수 있습니다",
    ),
    "uiWidgetSize": MessageLookupByLibrary.simpleMessage("위젯 크기"),
    "uiZoneInformation": MessageLookupByLibrary.simpleMessage("영역 정보"),
    "uiZoom": MessageLookupByLibrary.simpleMessage("확대/축소"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "현재 프로필을 업데이트할 수 없습니다",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("인증 안 됨"),
    "undo": MessageLookupByLibrary.simpleMessage("실행 취소"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("통합 지연 시간"),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "핸드셰이크 등 추가 지연 시간 제외",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("알 수 없음"),
    "unlocked": MessageLookupByLibrary.simpleMessage("완료됨"),
    "unnamed": MessageLookupByLibrary.simpleMessage("제목 없음"),
    "unnamedNode": MessageLookupByLibrary.simpleMessage("이름 없는 노드"),
    "unpin": MessageLookupByLibrary.simpleMessage("고정 해제"),
    "upLabel": MessageLookupByLibrary.simpleMessage("업로드"),
    "update": MessageLookupByLibrary.simpleMessage("업데이트"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "업데이트 다운로드 실패",
    ),
    "updateTime": MessageLookupByLibrary.simpleMessage("업데이트 시간"),
    "upload": MessageLookupByLibrary.simpleMessage("업로드"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("URL 주소로 프로필 가져오기"),
    "urlTip": m167,
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage(
      "글로벌 스크립트 오버라이드 사용",
    ),
    "useHosts": MessageLookupByLibrary.simpleMessage("Hosts 사용"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("시스템 Hosts 사용"),
    "userAuth": MessageLookupByLibrary.simpleMessage("사용자 인증"),
    "username": MessageLookupByLibrary.simpleMessage("사용자 이름"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "사용자 이름에는 콜론(:)을 포함할 수 없습니다",
    ),
    "usernameOptional": MessageLookupByLibrary.simpleMessage("사용자 이름 (선택 사항)"),
    "value": MessageLookupByLibrary.simpleMessage("값"),
    "viaDirect": MessageLookupByLibrary.simpleMessage("직접 연결"),
    "viaProxy": MessageLookupByLibrary.simpleMessage("프록시 경유"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("바이브런트"),
    "view": MessageLookupByLibrary.simpleMessage("보기"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage("상세 IP 데이터 보기"),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("VPN 관련 설정 변경"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "VpnService를 통해 시스템 트래픽 라우팅",
    ),
    "vpnSystemProxyConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "모바일 환경에서는 HTTP 프록시 병용을 권장하지 않습니다. 필요한 경우에만 켜세요",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "VpnService에 HTTP 프록시 연결",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage("VPN 재시작 후 적용됩니다"),
    "wakelock": MessageLookupByLibrary.simpleMessage("화면 켜짐 고정"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "화면 자동 꺼짐을 방지하는 스크린 웨이크록을 활성화합니다. 백그라운드 작업을 유지할 때 유용합니다.",
    ),
    "warpCopied": m168,
    "warpDedicatedGroup": MessageLookupByLibrary.simpleMessage(
      "WARP 전용 그룹 만들기",
    ),
    "warpDedicatedGroupHint": MessageLookupByLibrary.simpleMessage(
      "끄면 이 그룹을 지정한 WARP 규칙은 WARP 노드를 사용합니다.",
    ),
    "warpDiagOk": m169,
    "warpDialerSet": m170,
    "warpEdgeNode": m171,
    "warpFastestChosen": m172,
    "warpIpChosen": m173,
    "warpModeAll": MessageLookupByLibrary.simpleMessage("모든 트래픽을 WARP 경유"),
    "warpModeAllDesc": MessageLookupByLibrary.simpleMessage(
      "모든 프록시 트래픽을 WARP로 다시 캡슐화하여 프로바이더의 실제 출구 IP를 숨깁니다",
    ),
    "warpModeCustom": MessageLookupByLibrary.simpleMessage("사용자 지정 규칙 분기"),
    "warpModeCustomDesc": MessageLookupByLibrary.simpleMessage(
      "지정한 도메인 또는 IP 규칙에 따라 WARP 경유 여부를 결정합니다",
    ),
    "warpModeSmart": MessageLookupByLibrary.simpleMessage("스마트: AI 차단 해제 (권장)"),
    "warpModeSmartDesc": MessageLookupByLibrary.simpleMessage(
      "Google, OpenAI, Claude, Gemini 등은 WARP를 거치고 나머지는 프로바이더 원래 속도를 유지합니다",
    ),
    "warpModeTitle": MessageLookupByLibrary.simpleMessage(
      "분기 모드 (Routing Mode)",
    ),
    "warpNoSignature": m174,
    "warpRegion": m175,
    "warpRouteProxyOverWarp": MessageLookupByLibrary.simpleMessage(
      "WARP를 통한 프록시",
    ),
    "warpRouteProxyOverWarpDesc": MessageLookupByLibrary.simpleMessage(
      "WARP를 통한 프록시 (WARP를 다이얼러로 사용해 차단된 노드 연결)",
    ),
    "warpRouteWarpOverProxy": MessageLookupByLibrary.simpleMessage(
      "프록시를 통한 WARP",
    ),
    "warpRouteWarpOverProxyDesc": MessageLookupByLibrary.simpleMessage(
      "프록시를 통한 WARP (권장: 프로바이더 + WARP 출구로 지역 노출 방지, 스트리밍과 AI 해제)",
    ),
    "warpStr0": MessageLookupByLibrary.simpleMessage("0 (기본 2408)"),
    "warpStr1": MessageLookupByLibrary.simpleMessage("1280 (권장, UDP 최적)"),
    "warpStr10": MessageLookupByLibrary.simpleMessage("MTU를 1420으로 설정 (표준)"),
    "warpStr100": MessageLookupByLibrary.simpleMessage("WARP를 통해 프록시에 연결"),
    "warpStr101": MessageLookupByLibrary.simpleMessage("프록시를 통해 WARP에 연결"),
    "warpStr102": MessageLookupByLibrary.simpleMessage("키 다시 생성"),
    "warpStr103": MessageLookupByLibrary.simpleMessage("초기화"),
    "warpStr104": MessageLookupByLibrary.simpleMessage("기본 설정으로 초기화"),
    "warpStr105": MessageLookupByLibrary.simpleMessage(
      "🎉 WARP+ 라이선스가 활성화되었습니다",
    ),
    "warpStr106": MessageLookupByLibrary.simpleMessage("🎉 공식 기기와 키를 생성했습니다"),
    "warpStr107": MessageLookupByLibrary.simpleMessage("👑 WARP+ 기기"),
    "warpStr108": MessageLookupByLibrary.simpleMessage("💡 모드별 사용 상황"),
    "warpStr109": MessageLookupByLibrary.simpleMessage("🛡️ 네이티브 검색 (최상)"),
    "warpStr11": MessageLookupByLibrary.simpleMessage("WARP 자격 증명 및 상세 정보"),
    "warpStr110": MessageLookupByLibrary.simpleMessage("🟢 공식 무료 기기"),
    "warpStr111": MessageLookupByLibrary.simpleMessage("🟢 제한 없음"),
    "warpStr12": MessageLookupByLibrary.simpleMessage("WARP를 기본 설정으로 초기화했습니다"),
    "warpStr13": MessageLookupByLibrary.simpleMessage("WARP 라우팅 모드"),
    "warpStr14": MessageLookupByLibrary.simpleMessage(
      "WARP+ 고속화 활성화 (warp=plus)",
    ),
    "warpStr15": MessageLookupByLibrary.simpleMessage("WireGuard 키 정보"),
    "warpStr16": MessageLookupByLibrary.simpleMessage("auto (기본)"),
    "warpStr17": MessageLookupByLibrary.simpleMessage(
      "auto 또는 예: 162.159.193.1",
    ),
    "warpStr18": MessageLookupByLibrary.simpleMessage("⚠️ 지역이 노출될 수 있음"),
    "warpStr19": MessageLookupByLibrary.simpleMessage("WARP 실제 상태 확인"),
    "warpStr2": MessageLookupByLibrary.simpleMessage("1360 (균형)"),
    "warpStr20": MessageLookupByLibrary.simpleMessage("⚡ 메인 선택 따르기 (권장)"),
    "warpStr21": MessageLookupByLibrary.simpleMessage(
      "⚡ 메인 선택 따르기 (현재 프로바이더 노드 사용)",
    ),
    "warpStr22": MessageLookupByLibrary.simpleMessage("⚪ 로컬 키 쌍"),
    "warpStr23": MessageLookupByLibrary.simpleMessage("✈️ WARP 다이얼러"),
    "warpStr24": MessageLookupByLibrary.simpleMessage("최적화"),
    "warpStr25": MessageLookupByLibrary.simpleMessage(
      "X25519 키 쌍을 생성하고 Cloudflare에 등록",
    ),
    "warpStr26": MessageLookupByLibrary.simpleMessage("진단 실행"),
    "warpStr27": MessageLookupByLibrary.simpleMessage(
      "전환 카드와 동일한 화면, 실시간 지연 표시",
    ),
    "warpStr28": MessageLookupByLibrary.simpleMessage("노드 목록에서 선택…"),
    "warpStr29": MessageLookupByLibrary.simpleMessage("우선 IP"),
    "warpStr3": MessageLookupByLibrary.simpleMessage("1420 (표준)"),
    "warpStr30": MessageLookupByLibrary.simpleMessage("우선 IP / 호스트 이름"),
    "warpStr31": MessageLookupByLibrary.simpleMessage("우선 IP를 저장했습니다"),
    "warpStr32": MessageLookupByLibrary.simpleMessage("우선 IP를 auto로 되돌렸습니다"),
    "warpStr33": MessageLookupByLibrary.simpleMessage("우선 IP 스캔"),
    "warpStr34": MessageLookupByLibrary.simpleMessage(
      "우선 IP는 진입 주소이며 속도와 안정성에 영향을 줍니다.",
    ),
    "warpStr35": MessageLookupByLibrary.simpleMessage("사용법과 원리"),
    "warpStr36": MessageLookupByLibrary.simpleMessage("가장 빠른 것 사용"),
    "warpStr37": MessageLookupByLibrary.simpleMessage("저장"),
    "warpStr38": MessageLookupByLibrary.simpleMessage("닫기"),
    "warpStr39": MessageLookupByLibrary.simpleMessage(
      "출구 IP는 Cloudflare의 최근접 라우팅으로 정해지며 바뀌지 않습니다.",
    ),
    "warpStr4": MessageLookupByLibrary.simpleMessage("AI 및 스트리밍 차단 해제"),
    "warpStr40": MessageLookupByLibrary.simpleMessage("실제 출구 IP"),
    "warpStr41": MessageLookupByLibrary.simpleMessage("다이얼러 프록시"),
    "warpStr42": MessageLookupByLibrary.simpleMessage("취소"),
    "warpStr43": MessageLookupByLibrary.simpleMessage("WARP 활성화"),
    "warpStr44": MessageLookupByLibrary.simpleMessage("클라이언트 공개 키"),
    "warpStr45": MessageLookupByLibrary.simpleMessage("클라이언트 비밀 키"),
    "warpStr46": MessageLookupByLibrary.simpleMessage("클라이언트 예약 바이트"),
    "warpStr47": MessageLookupByLibrary.simpleMessage(
      "아직 규칙 없음 — 이 모드에서는 규칙이 비면 분기되지 않습니다",
    ),
    "warpStr48": MessageLookupByLibrary.simpleMessage("아직 검증하지 않음"),
    "warpStr49": MessageLookupByLibrary.simpleMessage(
      "키를 저장했습니다. 다음 핸드셰이크 또는 등록 시 적용됩니다",
    ),
    "warpStr5": MessageLookupByLibrary.simpleMessage("Cloudflare 피어 공개 키"),
    "warpStr50": MessageLookupByLibrary.simpleMessage("WARP를 껐습니다"),
    "warpStr51": MessageLookupByLibrary.simpleMessage("Cloudflare WARP를 켰습니다"),
    "warpStr52": MessageLookupByLibrary.simpleMessage("WARP를 켰습니다"),
    "warpStr53": MessageLookupByLibrary.simpleMessage("라이선스 키를 지웠습니다"),
    "warpStr54": MessageLookupByLibrary.simpleMessage("메인 선택 따르기로 설정했습니다"),
    "warpStr55": MessageLookupByLibrary.simpleMessage(
      "Curve25519 키 쌍을 다시 생성했습니다",
    ),
    "warpStr56": MessageLookupByLibrary.simpleMessage(
      "기본값인 \'프록시를 통한 WARP\'로 되돌렸습니다",
    ),
    "warpStr57": MessageLookupByLibrary.simpleMessage(
      "\'WARP를 통한 프록시\' 모드: 모든 제공자 노드가 WARP 터널을 통해 연결되어 GFW에 차단된 노드에 접근할 수 있게 합니다. 입구 노드를 별도로 선택할 필요가 없습니다.",
    ),
    "warpStr58": MessageLookupByLibrary.simpleMessage("확인 안 됨"),
    "warpStr59": MessageLookupByLibrary.simpleMessage(
      "가장 깨끗한 값을 얻으려면 스캔 전에 프록시를 끄세요.",
    ),
    "warpStr6": MessageLookupByLibrary.simpleMessage(
      "DIRECT (Cloudflare 직접 연결)",
    ),
    "warpStr60": MessageLookupByLibrary.simpleMessage(
      "참고: 프록시를 켠 상태의 지연에는 터널 오버헤드가 포함됩니다.",
    ),
    "warpStr61": MessageLookupByLibrary.simpleMessage("활성화 안 됨"),
    "warpStr62": MessageLookupByLibrary.simpleMessage("설정 안 됨"),
    "warpStr63": MessageLookupByLibrary.simpleMessage("프로바이더 노드"),
    "warpStr64": MessageLookupByLibrary.simpleMessage("WireGuard 키 전체 보기"),
    "warpStr65": MessageLookupByLibrary.simpleMessage("확인 중…"),
    "warpStr66": MessageLookupByLibrary.simpleMessage(
      "Cloudflare에 기기를 등록하고 키를 생성하는 중…",
    ),
    "warpStr67": MessageLookupByLibrary.simpleMessage("정밀 진단 실행 중…"),
    "warpStr68": MessageLookupByLibrary.simpleMessage(
      "X25519 키를 생성하고 기기를 등록하는 중…",
    ),
    "warpStr69": MessageLookupByLibrary.simpleMessage("공식 API로 키를 연결하는 중…"),
    "warpStr7": MessageLookupByLibrary.simpleMessage("Google 지역 노출 판정"),
    "warpStr70": MessageLookupByLibrary.simpleMessage(
      "사용 가능한 노드를 찾지 못했습니다. 네트워크를 확인하거나 프록시를 끄고 다시 시도하세요.",
    ),
    "warpStr71": MessageLookupByLibrary.simpleMessage(
      "WARP를 통해 프록시에 연결하며, 최종 출구는 프록시 노드입니다",
    ),
    "warpStr72": MessageLookupByLibrary.simpleMessage(
      "UDP 전달을 지원하는 프록시를 통해 WARP에 연결합니다",
    ),
    "warpStr73": MessageLookupByLibrary.simpleMessage("활성화하고 연결"),
    "warpStr74": MessageLookupByLibrary.simpleMessage("탭하여 WARP 켜기"),
    "warpStr75": MessageLookupByLibrary.simpleMessage("WARP 설정 생성"),
    "warpStr76": MessageLookupByLibrary.simpleMessage(
      "생성 완료 (내장된 유효한 키 쌍을 불러왔습니다)",
    ),
    "warpStr77": MessageLookupByLibrary.simpleMessage(
      "직접 또는 일반 프록시 (warp=off)",
    ),
    "warpStr78": MessageLookupByLibrary.simpleMessage("확인"),
    "warpStr79": MessageLookupByLibrary.simpleMessage("포트"),
    "warpStr8": MessageLookupByLibrary.simpleMessage("MTU를 1280으로 설정 (권장)"),
    "warpStr80": MessageLookupByLibrary.simpleMessage("포트"),
    "warpStr81": MessageLookupByLibrary.simpleMessage("포트 번호"),
    "warpStr82": MessageLookupByLibrary.simpleMessage("포트를 업데이트했습니다"),
    "warpStr83": MessageLookupByLibrary.simpleMessage(
      "포트를 0으로 되돌렸습니다 (기본 2408)",
    ),
    "warpStr84": MessageLookupByLibrary.simpleMessage("정책 그룹"),
    "warpStr85": MessageLookupByLibrary.simpleMessage("WARP+ 라이선스 키 연결"),
    "warpStr86": MessageLookupByLibrary.simpleMessage(
      "패널에서 현재 선택된 프로바이더 노드를 사용합니다",
    ),
    "warpStr87": MessageLookupByLibrary.simpleMessage("사용자 지정 규칙"),
    "warpStr88": MessageLookupByLibrary.simpleMessage("가상 IPv4"),
    "warpStr89": MessageLookupByLibrary.simpleMessage("가상 IPv6"),
    "warpStr9": MessageLookupByLibrary.simpleMessage("MTU를 1360으로 설정"),
    "warpStr90": MessageLookupByLibrary.simpleMessage("캡차와 지역 잠금 회피"),
    "warpStr91": MessageLookupByLibrary.simpleMessage("연결 해제"),
    "warpStr92": MessageLookupByLibrary.simpleMessage("라이선스 키"),
    "warpStr93": MessageLookupByLibrary.simpleMessage(
      "WireGuard 포트 설정 (0은 기본 2408):",
    ),
    "warpStr94": MessageLookupByLibrary.simpleMessage(
      "Cloudflare WARP 연결용 우선 IP를 설정하세요. auto 입력 시 공식 최적 IP를 사용합니다:",
    ),
    "warpStr95": MessageLookupByLibrary.simpleMessage("다이얼러 따르기"),
    "warpStr96": MessageLookupByLibrary.simpleMessage("엣지 거점 (Colo)"),
    "warpStr97": MessageLookupByLibrary.simpleMessage("연결 미완료 또는 확인 시간 초과"),
    "warpStr98": MessageLookupByLibrary.simpleMessage("WARP 다이얼러 선택"),
    "warpStr99": MessageLookupByLibrary.simpleMessage("WireGuard MTU 선택"),
    "warpSwitchedTo": m176,
    "warpUnknownColo": MessageLookupByLibrary.simpleMessage("알 수 없는 엣지 노드"),
    "wave": MessageLookupByLibrary.simpleMessage("웨이브"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage("WebDAV 설정"),
    "whitelist": MessageLookupByLibrary.simpleMessage("화이트리스트"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("화이트리스트 모드"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("시스템 적용"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage("관리자 권한이 필요합니다"),
    "wrongBackupPassword": MessageLookupByLibrary.simpleMessage(
      "비밀번호가 틀리거나 백업이 변조되었습니다",
    ),
    "years": m177,
  };
}
