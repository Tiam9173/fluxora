// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ru locale. All the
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
  String get localeName => 'ru';

  static String m0(role) => "Добавить кандидата ${role}";

  static String m1(role) => "Добавить резервного кандидата ${role}";

  static String m2(added, removed) => "Группы +${added} / -${removed}";

  static String m3(count) => "Изменены группы: ${count}";

  static String m4(added, removed) => "Узлы +${added} / -${removed}";

  static String m5(count) => "Изменены конфигурации узлов: ${count}";

  static String m6(nodes, groups, members, rules) =>
      "Изменён порядок: узлы ${nodes}, группы ${groups}, участники ${members}, правила ${rules}";

  static String m7(added, removed) => "Правила +${added} / -${removed}";

  static String m8(count) => "Удалено ссылок на группы: ${count}";

  static String m9(count) => "Удалено правил: ${count}";

  static String m10(from, to) => "${from} → ${to}";

  static String m11(date) => "Обновлено ${date}";

  static String m12(alias) => "Автовыбор ${alias}";

  static String m13(alias) => "Узлы ${alias}";

  static String m14(count) => "Скрипт переопределения увидит ${count} узлов";

  static String m15(count) => "Пропущено наборов правил: ${count}";

  static String m16(names) =>
      "Перед удалением исключите подписку из этих объединений или замените базовую подписку: ${names}";

  static String m17(nodes, groups, rules) =>
      "${nodes} узлов · ${groups} групп · ${rules} правил";

  static String m18(completed, total) => "Проверка (${completed}/${total})...";

  static String m19(count) => "Успешно импортировано узлов: ${count}";

  static String m20(hop) => "🔗 Диалер: ${hop}";

  static String m21(name) => "Диалер: ${name}";

  static String m22(index) => "Релей ${index}";

  static String m23(server, port) => "Домашний IP ${server}:${port}";

  static String m24(count) =>
      "Поиск и фильтры охватывают только ${count} сохранённых записей. Сводные итоги включают и изменения вне этого списка.";

  static String m25(name) => "Прежнее имя: ${name}";

  static String m26(count) =>
      "Синхронизация завершена; подписок с изменениями: ${count}";

  static String m27(before, after) => "Сравнено узлов: ${before} → ${after}";

  static String m28(count) =>
      "Показано не более ${count} деталей. Итоги включают все сравниваемые узлы.";

  static String m29(count) => "Удалено недействительных узлов: ${count}";

  static String m30(name) => "Вы уверены, что хотите удалить узел «${name}»?";

  static String m31(error) => "Не удалось создать группу: ${error}";

  static String m32(name) => "Пустая группа «${name}» создана, добавьте узлы";

  static String m33(count) =>
      "${Intl.plural(count, one: 'день', few: 'дня', many: 'дней', other: 'дней')}";

  static String m34(label) => "Удалить выбранные ${label}?";

  static String m35(label) => "Удалить текущий ${label}?";

  static String m36(field) =>
      "Недопустимая конфигурация DNS в поле ${field}. Проверьте структуру YAML, имена полей и типы значений.";

  static String m37(feature) =>
      "Не удалось полностью восстановить настройки ${feature}. Остановите службу и повторите попытку.";

  static String m38(feature) =>
      "Не удалось применить настройки ${feature}. Предыдущие настройки восстановлены.";

  static String m39(feature) =>
      "Не удалось сохранить настройки ${feature}. Изменения не применены.";

  static String m40(details) => "Ошибка подключения: ${details}";

  static String m41(node) =>
      "Доля сбоев среди недавних событий узла ${node} превышает 60%.";

  static String m42(result) =>
      "${result} Прямая проверка не подтверждает работу входной цепочки. Запустите службу, чтобы проверить выбранный узел.";

  static String m43(node) =>
      "Входной узел ${node} недоступен. Выберите его заново.";

  static String m44(hop) => "Сначала восстановите подключение перехода ${hop}.";

  static String m45(details) =>
      "Ошибка проверки подключения к Google: ${details}";

  static String m46(name) =>
      "Группа ${name} содержит статический фильтр исключения. Используйте её как входную группу.";

  static String m47(details, hop) =>
      "Ошибка перехода ${hop} (${details}) не позволяет подключить последующую цепочку.";

  static String m48(role) => "Выберите узел для ${role}.";

  static String m49(hop, node) =>
      "Переход ${hop} не может использовать зарезервированное имя системной группы или цепочки: ${node}";

  static String m50(hop, node) =>
      "Узел ${node} перехода ${hop} отсутствует в списке доступных прокси.";

  static String m51(first, node, second) =>
      "Переходы ${first} и ${second} не могут использовать один узел: ${node}";

  static String m52(node, role) => "Сбои сильно связаны с ${role}: ${node}";

  static String m53(details) =>
      "Передача по цепочке работает, но сервис публичного IP недоступен или не ответил вовремя: ${details}";

  static String m54(entry, exit) =>
      "Входной узел ${entry} для выходного узла ${exit} отсутствует.";

  static String m55(name) =>
      "Созданное имя конфликтует с существующей конфигурацией: ${name}";

  static String m56(node) =>
      "Не удалось подключиться к узлу ${node} или пройти аутентификацию.";

  static String m57(node) =>
      "Не удалось подключиться к узлу ${node} или завершить рукопожатие.";

  static String m58(name) => "Узел прокси не найден: ${name}";

  static String m59(node) => "Время подключения к узлу ${node} истекло.";

  static String m60(details) => "Ошибка проверки: ${details}";

  static String m61(details) => "Некорректная топология цепочки: ${details}";

  static String m62(node, role) =>
      "Узел ${role} ${node} больше не входит в профиль. Выберите его заново.";

  static String m63(name) => "Провайдер прокси не найден: ${name}";

  static String m64(details) =>
      "Циклическая зависимость в цепочке прокси: ${details}";

  static String m65(attempt, total) => "Проверка (${attempt}/${total})…";

  static String m66(attempts) =>
      "Проверка не удалась после ${attempts} попыток.";

  static String m67(attempt, seconds, total) =>
      "Сеть нестабильна. Повтор через ${seconds} с (${attempt}/${total})…";

  static String m68(targets) =>
      "Доступ к некоторым ресурсам ограничен (${targets}). Базовое подключение работает; используйте доступные сервисы по необходимости.";

  static String m69(hop) =>
      "Этот переход не может подключиться из-за сбоя предыдущего перехода ${hop}.";

  static String m70(details) => "Ошибка проверки WARP: ${details}";

  static String m71(node) =>
      "Входной узел WARP ${node} отсутствует или образует цикл.";

  static String m72(status) =>
      "Ошибка регистрации Cloudflare (HTTP ${status}).";

  static String m73(label) => "${label} не может быть пустым";

  static String m74(label) => "${label} уже существует";

  static String m75(reason) => "Аварийное переключение не удалось: ${reason}";

  static String m76(node) =>
      "Аварийное переключение выполнено, перешли на [${node}]";

  static String m77(count) =>
      "${Intl.plural(count, one: 'час', few: 'часа', many: 'часов', other: 'часов')}";

  static String m78(count) => "Импортировано узлов прокси выхода: ${count}";

  static String m79(helperServiceName) =>
      "Старая вспомогательная служба Fluxora зарегистрирована в папке, доступной пользователю для записи. Такая конфигурация небезопасна, поэтому установщик не будет её перезаписывать.\n\nНичего не изменено. Для исправления выполните следующие команды в командной строке от имени администратора, затем повторите установку:\n\n    sc stop ${helperServiceName}\n    sc delete ${helperServiceName}\n\nИсполняемый файл службы:";

  static String m80(displayName) => "Завершение работы ${displayName}…";

  static String m81(count) => "${count}";

  static String m82(count) => "профилей: ${count}";

  static String m83(count) =>
      "${Intl.plural(count, one: 'минуту', few: 'минуты', many: 'минут', other: 'минут')}";

  static String m84(count) =>
      "${Intl.plural(count, one: 'месяц', few: 'месяца', many: 'месяцев', other: 'месяцев')}";

  static String m85(name) => "Узел добавлен: ${name}";

  static String m86(count) =>
      "Будет удалено узлов, не прошедших последнюю проверку: ${count}";

  static String m87(name) => "Узел удалён: ${name}";

  static String m88(count) => "Удалено узлов: ${count}";

  static String m89(name) => "Изменить ${name}";

  static String m90(count) => "Удалить дубликаты узлов: ${count}";

  static String m91(count) => "Найдено групп дубликатов: ${count}";

  static String m92(name) => "Управление узлами · ${name}";

  static String m93(proto) => "напр. Гонконг 01 - ${proto}";

  static String m94(done, total) => "Проверка ${done}/${total}";

  static String m95(label) => "${label} отсутствует";

  static String m96(label) => "${label} должен быть числом";

  static String m97(from, to) =>
      "Порт ${from} занят; в этом сеансе используется ${to}";

  static String m98(label) =>
      "${label} должен быть от 1024 до 49151, 0 для отключения";

  static String m99(name) => "Предпрокси и прокси-выход · ${name}";

  static String m100(statusCode) =>
      "Не удалось импортировать профиль. Проверьте состояние сети или попробуйте сбросить ссылку подписки ( код ошибки HTTP: ${statusCode} )";

  static String m101(count) =>
      "${Intl.plural(count, one: '${count} день назад', few: '${count} дня назад', many: '${count} дней назад', other: '${count} дня назад')}";

  static String m102(count) =>
      "${Intl.plural(count, one: '${count} час назад', few: '${count} часа назад', many: '${count} часов назад', other: '${count} часа назад')}";

  static String m103(count) =>
      "${Intl.plural(count, one: '${count} минуту назад', few: '${count} минуты назад', many: '${count} минут назад', other: '${count} минуты назад')}";

  static String m104(count) =>
      "${Intl.plural(count, one: '${count} месяц назад', few: '${count} месяца назад', many: '${count} месяцев назад', other: '${count} месяца назад')}";

  static String m105(count) =>
      "${Intl.plural(count, one: '${count} год назад', few: '${count} года назад', many: '${count} лет назад', other: '${count} года назад')}";

  static String m106(count) => "Выбрано: ${count}";

  static String m107(error) => "Проверка не удалась: ${error}";

  static String m108(name) => "Используется: ${name}";

  static String m109(count) => "Обновлено подписок: ${count}";

  static String m110(index) => "Подписка ${index}";

  static String m111(completed, total) => "Завершено ${completed} / ${total}";

  static String m112(total, success, failed, skipped) =>
      "Запрошено ${total} · Обновлено ${success} · Ошибок ${failed} · Пропущено ${skipped}";

  static String m113(value0) => "Ответов: ${value0}";

  static String m114(value0) =>
      "${value0}\nЗапросы приложения используют этого поставщика без резервного DNS. Сетевой DNS используется только для разрешения адреса поставщика. Другие настройки DNS профилей, скриптов и WARP временно приостановлены и сохранены. Имена в локальной сети могут быть недоступны. Проверка DoT системой здесь не подтверждается.";

  static String m115(number) => "Приложение ${number}";

  static String m116(value0) => "Кэш ${value0}";

  static String m117(name, source) => "${name} (источник: ${source})";

  static String m118(average, best) =>
      "Задержка ответа: лучшая ${best} мс · средняя ${average} мс";

  static String m119(count, names) => "Обнаружено узлов: ${count} · ${names}";

  static String m120(name, role) =>
      "Проверка ${role} (${name}) не удалась; этот участок недоступен.";

  static String m121(action) =>
      "Нажмите «${action}» ниже, чтобы начать проверку.";

  static String m122(value0) => "Изменений: ${value0}";

  static String m123(path) => "Имя узла или группы уже определено в ${path}.";

  static String m124(column, line) => "Строка ${line}, столбец ${column}";

  static String m125(count, outcome) => "${outcome} · Замечаний: ${count}";

  static String m126(value0) =>
      "Показана только часть изменений; всего: ${value0}.";

  static String m127(feature) =>
      "Идентификатор ${feature} недействителен или дублируется.";

  static String m128(item, limit) => "${item} превышает ограничение ${limit}.";

  static String m129(limit) =>
      "Резервная копия превышает ограничение ${limit}.";

  static String m130(feature) => "Метаданные ${feature} недействительны.";

  static String m131(milliseconds) =>
      "Ядро не стало готово за ${milliseconds} мс.";

  static String m132(details, operation) =>
      "Ошибка операции WebDAV «${operation}»: ${details}";

  static String m133(attempts) =>
      "Не удалось подтвердить новую резервную копию на сервере после ${attempts} попыток.";

  static String m134(coreName, appName) =>
      "Не удалось авторизовать ${coreName}. Если macOS блокирует приложение, выполните команду: xattr -dr com.apple.quarantine /Applications/${appName}.app";

  static String m135(resources, settings) =>
      "Правила MRS не сохранены в кэше. Подключитесь к Интернету, загрузите MRS в разделе «${settings} > ${resources}» и повторите попытку.";

  static String m136(value0) =>
      "Исключение узлов опустошит группу ${value0}. Сузьте условие.";

  static String m137(value0) =>
      "Расход прокси-трафика Fluxora на этом устройстве достиг ${value0}% заданного для напоминаний лимита.";

  static String m138(value0) =>
      "Не удалось прочитать наборы значков; сохранённые данные не изменены: ${value0}";

  static String m139(value) => "${value} мс";

  static String m140(value0) => "Другие различия (${value0})";

  static String m141(value0) => "Другие проблемы: ${value0}.";

  static String m142(value0) => "Другие профили (${value0})";

  static String m143(value0) => "Не удалось восстановить сеть: ${value0}";

  static String m144(value0) => "Узел · 0${value0}";

  static String m145(value0) => "Наблюдаемый конечный узел: ${value0}";

  static String m146(value0) => "Байт заполнения: ${value0}";

  static String m147(value0) => "Замечаний предварительной проверки: ${value0}";

  static String m148(value0) =>
      "Не удалось изменить приоритет процесса: ${value0}";

  static String m149(value0, value1) =>
      "Профили: ${value0} · Скрипты: ${value1}";

  static String m150(value0) =>
      "Несколько провайдеров содержат [${value0}]. Используйте отдельную группу или префикс узла.";

  static String m151(value0) =>
      "В выбранном узле есть циклическая зависимость: ${value0}";

  static String m152(value0) =>
      "Узла [${value0}] больше нет в подписке. Выберите его заново.";

  static String m153(reason) => "Не удалось запустить: ${reason}";

  static String m154(value0) => "Найдено записей: ${value0}";

  static String m155(name) =>
      "У скрипта «${name}» нет сохранённого содержимого.";

  static String m156(value0) => "Начало скрипта: ${value0}";

  static String m157(value0) => "Показать ещё (${value0})";

  static String m158(value0) => "Использовать группу ${value0}";

  static String m159(id) =>
      "Устройство готово (ID: ${id}); нажмите для повторного создания.";

  static String m160(endpoint, mtu, reserved) =>
      "Адрес: ${endpoint} · MTU: ${mtu} · Reserved: ${reserved}";

  static String m161(license) => "👑 WARP+ (активен): ${license}";

  static String m162(rule) =>
      "Введите по одному полному правилу Clash на строку, например:\n${rule}";

  static String m163(count) => "Настроено правил: ${count}";

  static String m164(count) => "Сохранено пользовательских правил: ${count}";

  static String m165(done, total) =>
      "Проверка адресов Cloudflare… ${done}/${total}";

  static String m166(node) => "✈️ Выбранный входной узел: ${node}";

  static String m167(label) => "${label} должен быть URL";

  static String m168(label) => "Скопировано: ${label}";

  static String m169(colo, ip) =>
      "🎉 Диагностика пройдена. WARP работает (узел: ${colo}, выход: ${ip})";

  static String m170(name) => "Диалер: ${name}";

  static String m171(code) => "Пограничный узел ${code}";

  static String m172(ip) => "Используется самый быстрый узел: ${ip}";

  static String m173(ip) => "Используется ${ip}";

  static String m174(ip) =>
      "Примечание: подключено к выходу ${ip}, но подпись WARP не найдена — проверьте диалер";

  static String m175(loc) => "Регион: ${loc}";

  static String m176(label) => "Переключено на ${label}";

  static String m177(count) =>
      "${Intl.plural(count, one: 'год', few: 'года', many: 'лет', other: 'лет')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("О программе"),
    "accessControl": MessageLookupByLibrary.simpleMessage(
      "Маршрутизация приложений",
    ),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Только выбранные приложения используют VPN",
    ),
    "accessControlDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка доступа приложений к прокси",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "Выбранные приложения исключены из VPN",
    ),
    "account": MessageLookupByLibrary.simpleMessage("Аккаунт"),
    "action": MessageLookupByLibrary.simpleMessage("Действие"),
    "action_mode": MessageLookupByLibrary.simpleMessage("Переключить режим"),
    "action_proxy": MessageLookupByLibrary.simpleMessage("Системный прокси"),
    "action_start": MessageLookupByLibrary.simpleMessage("Запуск/Остановка"),
    "action_tun": MessageLookupByLibrary.simpleMessage("Режим TUN"),
    "action_view": MessageLookupByLibrary.simpleMessage("Показать/Скрыть"),
    "activeGoroutines": MessageLookupByLibrary.simpleMessage("Goroutines"),
    "add": MessageLookupByLibrary.simpleMessage("Добавить"),
    "addLandingProxy": MessageLookupByLibrary.simpleMessage(
      "Добавить прокси выхода",
    ),
    "addProfile": MessageLookupByLibrary.simpleMessage("Добавить профиль"),
    "addRoleCandidate": m0,
    "addRoleFallbackCandidate": m1,
    "addRule": MessageLookupByLibrary.simpleMessage("Добавить правило"),
    "addTunnel": MessageLookupByLibrary.simpleMessage(
      "Добавить перенаправление",
    ),
    "addUser": MessageLookupByLibrary.simpleMessage("Добавить пользователя"),
    "addedOriginRules": MessageLookupByLibrary.simpleMessage(
      "Добавить к исходным правилам",
    ),
    "address": MessageLookupByLibrary.simpleMessage("Адрес"),
    "addressHelp": MessageLookupByLibrary.simpleMessage("Адрес сервера WebDAV"),
    "addressTip": MessageLookupByLibrary.simpleMessage(
      "Введите корректный адрес WebDAV",
    ),
    "adminAutoLaunch": MessageLookupByLibrary.simpleMessage(
      "Автозапуск от администратора",
    ),
    "adminAutoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Автозапуск с правами администратора",
    ),
    "advancedSettings": MessageLookupByLibrary.simpleMessage(
      "Расширенные настройки",
    ),
    "ageKeyGenerateTitle": MessageLookupByLibrary.simpleMessage(
      "Генерация ключа Age",
    ),
    "ageKeyPairGeneratedSuccess": MessageLookupByLibrary.simpleMessage(
      "Пара ключей X25519 создана, сохраните её в надёжном месте",
    ),
    "agePrivateKeyLabel": MessageLookupByLibrary.simpleMessage(
      "Приватный ключ",
    ),
    "agePrivateKeyRequired": MessageLookupByLibrary.simpleMessage(
      "Пожалуйста, сначала введите корректный приватный ключ Age",
    ),
    "agePublicKeyLabel": MessageLookupByLibrary.simpleMessage("Публичный ключ"),
    "ageSecretKeyInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Пожалуйста, введите корректный приватный ключ Age (должен начинаться с AGE-SECRET-KEY-)",
    ),
    "ageSecretKeyOptional": MessageLookupByLibrary.simpleMessage(
      "Приватный ключ Age (необязательно)",
    ),
    "aggregateAddDescription": MessageLookupByLibrary.simpleMessage(
      "Добавить узлы других подписок в основной профиль",
    ),
    "aggregateApplyNodeOverrides": MessageLookupByLibrary.simpleMessage(
      "Применять локальные правки узлов",
    ),
    "aggregateBaseProfile": MessageLookupByLibrary.simpleMessage(
      "Базовая подписка",
    ),
    "aggregateCollapseSources": MessageLookupByLibrary.simpleMessage(
      "Свернуть исходные подписки",
    ),
    "aggregateConflicts": MessageLookupByLibrary.simpleMessage(
      "Конфликты объединения",
    ),
    "aggregateCurrent": MessageLookupByLibrary.simpleMessage("Текущая"),
    "aggregateCustom": MessageLookupByLibrary.simpleMessage(
      "Выборочное объединение",
    ),
    "aggregateCustomDesc": MessageLookupByLibrary.simpleMessage(
      "Узлы объединяются всегда; группы, правила и наборы правил можно выбрать отдельно",
    ),
    "aggregateDefault": MessageLookupByLibrary.simpleMessage(
      "Настройки новых объединений",
    ),
    "aggregateDelete": MessageLookupByLibrary.simpleMessage("Удалить агрегат"),
    "aggregateDesc": MessageLookupByLibrary.simpleMessage(
      "Объединяет узлы нескольких подписок в одну агрегированную группу",
    ),
    "aggregateDiff": MessageLookupByLibrary.simpleMessage(
      "Изменения с прошлого применения",
    ),
    "aggregateDiffGroups": m2,
    "aggregateDiffGroupsChanged": m3,
    "aggregateDiffNodes": m4,
    "aggregateDiffNodesChanged": m5,
    "aggregateDiffOrderChanged": m6,
    "aggregateDiffRules": m7,
    "aggregateDroppedProxies": m8,
    "aggregateDroppedRules": m9,
    "aggregateExpandSources": MessageLookupByLibrary.simpleMessage(
      "Развернуть исходные подписки",
    ),
    "aggregateFixAliases": MessageLookupByLibrary.simpleMessage(
      "Исправить повторяющиеся псевдонимы",
    ),
    "aggregateFixAliasesDone": MessageLookupByLibrary.simpleMessage(
      "Псевдонимы обновлены",
    ),
    "aggregateFollowGlobalScript": MessageLookupByLibrary.simpleMessage(
      "Следовать глобальному скрипту",
    ),
    "aggregateFullMerge": MessageLookupByLibrary.simpleMessage(
      "Полное объединение",
    ),
    "aggregateFullMergeDesc": MessageLookupByLibrary.simpleMessage(
      "Объединяет узлы, группы, правила и скрипты; конфликты получают префикс участника",
    ),
    "aggregateGroupAuto": MessageLookupByLibrary.simpleMessage(
      "Агрегированный автовыбор",
    ),
    "aggregateGroupNodes": MessageLookupByLibrary.simpleMessage(
      "Агрегированные узлы",
    ),
    "aggregateGroupRenamed": m10,
    "aggregateHideSources": MessageLookupByLibrary.simpleMessage(
      "Свернуть исходные подписки в списке",
    ),
    "aggregateHideSourcesDesc": MessageLookupByLibrary.simpleMessage(
      "Исходные подписки сохраняются и доступны для управления под карточкой агрегации.",
    ),
    "aggregateJoin": MessageLookupByLibrary.simpleMessage(
      "Участвовать в общей группе",
    ),
    "aggregateJoinDesc": MessageLookupByLibrary.simpleMessage(
      "Объединяет узлы этой подписки в общую группу",
    ),
    "aggregateLastUpdated": m11,
    "aggregateManage": MessageLookupByLibrary.simpleMessage(
      "Управление агрегацией",
    ),
    "aggregateMemberAuto": m12,
    "aggregateMemberGroup": m13,
    "aggregateMemberScript": MessageLookupByLibrary.simpleMessage(
      "Скрипт участника",
    ),
    "aggregateMemberScriptNote": MessageLookupByLibrary.simpleMessage(
      "Скрипты участников выполняются только при включённом переопределении скрипта; в режиме пула узлов правила и группы участников не объединяются.",
    ),
    "aggregateMembers": MessageLookupByLibrary.simpleMessage("Участники"),
    "aggregateMergeGroups": MessageLookupByLibrary.simpleMessage(
      "Объединять группы участников",
    ),
    "aggregateMergeMemberScripts": MessageLookupByLibrary.simpleMessage(
      "Применять скрипты участников",
    ),
    "aggregateMergeNodes": MessageLookupByLibrary.simpleMessage(
      "Единая группа (включая текущую подписку)",
    ),
    "aggregateMergeRuleProviders": MessageLookupByLibrary.simpleMessage(
      "Объединять наборы правил участников",
    ),
    "aggregateMergeRules": MessageLookupByLibrary.simpleMessage(
      "Объединять правила участников",
    ),
    "aggregateMode": MessageLookupByLibrary.simpleMessage("Режим объединения"),
    "aggregateName": MessageLookupByLibrary.simpleMessage("Название агрегата"),
    "aggregateNew": MessageLookupByLibrary.simpleMessage("Новый агрегат"),
    "aggregateNoConflicts": MessageLookupByLibrary.simpleMessage(
      "Конфликтов нет",
    ),
    "aggregateNoDiff": MessageLookupByLibrary.simpleMessage("Без изменений"),
    "aggregateNoMembers": MessageLookupByLibrary.simpleMessage(
      "Нет подписок в агрегации",
    ),
    "aggregateNodePool": MessageLookupByLibrary.simpleMessage("Пул узлов"),
    "aggregateNodePoolDesc": MessageLookupByLibrary.simpleMessage(
      "Добавляет узлы участников в группы базовой подписки, сохраняя её правила",
    ),
    "aggregateNodesOffHint": MessageLookupByLibrary.simpleMessage(
      "Если выключено, выбор узла и автоматический выбор отображаются отдельными группами",
    ),
    "aggregateNotCurrent": MessageLookupByLibrary.simpleMessage("Участник"),
    "aggregateOverride": MessageLookupByLibrary.simpleMessage(
      "Переопределение агрегата",
    ),
    "aggregateOverrideHint": MessageLookupByLibrary.simpleMessage(
      "Применяется после объединения и скрипта",
    ),
    "aggregatePrefix": MessageLookupByLibrary.simpleMessage(
      "Префикс (пусто — имя подписки)",
    ),
    "aggregatePreviewFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось создать итоговую конфигурацию",
    ),
    "aggregatePreviewGroups": MessageLookupByLibrary.simpleMessage("Группы"),
    "aggregatePreviewHint": MessageLookupByLibrary.simpleMessage(
      "Это конфигурация, передаваемая ядру",
    ),
    "aggregatePreviewLimited": MessageLookupByLibrary.simpleMessage(
      "Некоторые данные провайдеров недоступны в локальном кэше; предварительный просмотр неполный.",
    ),
    "aggregatePreviewNodes": MessageLookupByLibrary.simpleMessage("Узлы"),
    "aggregatePreviewNote": MessageLookupByLibrary.simpleMessage(
      "Порты, TUN и DNS всегда берутся из текущих настроек приложения.",
    ),
    "aggregatePreviewOverview": MessageLookupByLibrary.simpleMessage("Обзор"),
    "aggregatePreviewRules": MessageLookupByLibrary.simpleMessage("Правила"),
    "aggregatePreviewSensitive": MessageLookupByLibrary.simpleMessage(
      "Этот YAML содержит пароли и ключи. Будьте осторожны при копировании и передаче.",
    ),
    "aggregatePreviewSourceYaml": MessageLookupByLibrary.simpleMessage(
      "Исходный YAML",
    ),
    "aggregatePreviewTitle": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр итоговой конфигурации",
    ),
    "aggregatePreviewYaml": MessageLookupByLibrary.simpleMessage("YAML"),
    "aggregateProfiles": MessageLookupByLibrary.simpleMessage("Агрегаты"),
    "aggregateRename": MessageLookupByLibrary.simpleMessage(
      "Переименовать агрегат",
    ),
    "aggregateScriptAfter": MessageLookupByLibrary.simpleMessage(
      "После объединения (рекомендуется)",
    ),
    "aggregateScriptAfterDesc": MessageLookupByLibrary.simpleMessage(
      "Сначала объединить все узлы, затем один раз выполнить скрипт переопределения для объединённой конфигурации",
    ),
    "aggregateScriptBefore": MessageLookupByLibrary.simpleMessage(
      "До объединения",
    ),
    "aggregateScriptOff": MessageLookupByLibrary.simpleMessage(
      "Скрипт переопределения не включён",
    ),
    "aggregateScriptSees": m14,
    "aggregateScriptTiming": MessageLookupByLibrary.simpleMessage(
      "Время выполнения скрипта",
    ),
    "aggregateSharedSettings": MessageLookupByLibrary.simpleMessage(
      "Сейчас все агрегаты используют одни настройки объединения",
    ),
    "aggregateSkippedProviders": m15,
    "aggregateSourceInUse": m16,
    "aggregateSourceMissing": MessageLookupByLibrary.simpleMessage(
      "Исходная подписка отсутствует",
    ),
    "aggregateStats": m17,
    "aggregateStatsFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось прочитать эту подписку",
    ),
    "aggregateTitle": MessageLookupByLibrary.simpleMessage(
      "Агрегированная подписка",
    ),
    "ago": MessageLookupByLibrary.simpleMessage(" назад"),
    "agree": MessageLookupByLibrary.simpleMessage("Согласен"),
    "allApps": MessageLookupByLibrary.simpleMessage("Все приложения"),
    "allocatedMemory": MessageLookupByLibrary.simpleMessage("Выделено"),
    "allowBypass": MessageLookupByLibrary.simpleMessage("Разрешить обход VPN"),
    "allowBypassDesc": MessageLookupByLibrary.simpleMessage(
      "Некоторые приложения смогут обходить VPN",
    ),
    "allowLan": MessageLookupByLibrary.simpleMessage("LAN доступ"),
    "allowLanDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешить доступ из локальной сети",
    ),
    "alreadyInWhitelist": MessageLookupByLibrary.simpleMessage(
      "Уже в белом списке",
    ),
    "alwaysShowTitleBar": MessageLookupByLibrary.simpleMessage(
      "Кнопки заголовка",
    ),
    "alwaysShowTitleBarDesc": MessageLookupByLibrary.simpleMessage(
      "Всегда показывать кнопки в правом верхнем углу",
    ),
    "amneziaObfsParams": MessageLookupByLibrary.simpleMessage(
      "Параметры обфускации AmneziaWG 2/3 (Jc / Jmin / Jmax / S1 / S2 / H1-H4)",
    ),
    "app": MessageLookupByLibrary.simpleMessage("Приложение"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage(
      "Маршрутизация приложений",
    ),
    "appDesc": MessageLookupByLibrary.simpleMessage("Настройки приложения"),
    "application": MessageLookupByLibrary.simpleMessage("Приложение"),
    "applicationDesc": MessageLookupByLibrary.simpleMessage(
      "Настройки приложения",
    ),
    "ascending": MessageLookupByLibrary.simpleMessage("По возрастанию"),
    "authorized": MessageLookupByLibrary.simpleMessage("Авторизован"),
    "auto": MessageLookupByLibrary.simpleMessage("Авто"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("Автообновление"),
    "autoCheckUpdateDesc": MessageLookupByLibrary.simpleMessage(
      "Проверка обновлений при запуске",
    ),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage(
      "Автозакрытие соединений",
    ),
    "autoCloseConnectionsDesc": MessageLookupByLibrary.simpleMessage(
      "Закрывать соединения при смене узла",
    ),
    "autoDelayTest": MessageLookupByLibrary.simpleMessage(
      "Автозамер задержки при запуске",
    ),
    "autoDelayTestDesc": MessageLookupByLibrary.simpleMessage(
      "После запуска службы замерить задержку текущего узла или цепочки",
    ),
    "autoInjectGroups": MessageLookupByLibrary.simpleMessage(
      "Добавлять в группы",
    ),
    "autoInjectGroupsDesc": MessageLookupByLibrary.simpleMessage(
      "Добавлять включённые выходные прокси в группы политик",
    ),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("Автозапуск"),
    "autoLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Запуск при старте системы",
    ),
    "autoRun": MessageLookupByLibrary.simpleMessage("Автоподключение"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage(
      "Подключаться при запуске приложения",
    ),
    "autoScroll": MessageLookupByLibrary.simpleMessage("Автопрокрутка"),
    "autoSetSystemDns": MessageLookupByLibrary.simpleMessage(
      "Автоматически настроить системный DNS",
    ),
    "autoSetSystemDnsUnsupported": MessageLookupByLibrary.simpleMessage(
      "Для автоматической настройки DNS нужен systemd-resolved (resolvectl), которого в системе нет.",
    ),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("Автообновление"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage(
      "Интервал автообновления (минуты)",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Назад"),
    "backup": MessageLookupByLibrary.simpleMessage("Создать копию"),
    "backupAndRecovery": MessageLookupByLibrary.simpleMessage(
      "Резервное копирование",
    ),
    "backupAndRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Синхронизация данных через WebDAV или локально",
    ),
    "backupCheckDetails": MessageLookupByLibrary.simpleMessage(
      "Подробности проверки",
    ),
    "backupDeviceAccess": MessageLookupByLibrary.simpleMessage(
      "Ключи остаются на устройстве. На новом устройстве заново авторизуйте Mesh и защищённые учётные записи WebDAV.",
    ),
    "backupManualConflict": MessageLookupByLibrary.simpleMessage(
      "Конфликт локальных источников. Объединение невозможно. Замена перезапишет эти источники.",
    ),
    "backupManualRestorable": MessageLookupByLibrary.simpleMessage(
      "Ручные узлы для восстановления",
    ),
    "backupManualSkipped": MessageLookupByLibrary.simpleMessage(
      "Не переносятся · нет однозначного соответствия",
    ),
    "backupPartialHint": MessageLookupByLibrary.simpleMessage(
      "Будут объединены только прошедшие проверку профили. Повреждённые и отсутствующие профили, агрегаты, скрипты и другие настройки будут пропущены.",
    ),
    "backupPassword": MessageLookupByLibrary.simpleMessage(
      "Пароль резервной копии",
    ),
    "backupPreviewValidProfiles": MessageLookupByLibrary.simpleMessage(
      "Просмотреть доступные профили",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage(
      "Резервное копирование успешно",
    ),
    "basicConfig": MessageLookupByLibrary.simpleMessage("Конфигурация ядра"),
    "basicConfigDesc": MessageLookupByLibrary.simpleMessage(
      "Глобальное изменение конфигурации ядра",
    ),
    "batchCheckingProgress": m18,
    "batchImportLinks": MessageLookupByLibrary.simpleMessage(
      "Массовый импорт ссылок",
    ),
    "batchImportParseFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось распознать допустимую ссылку на узел. Проверьте формат.",
    ),
    "batchImportPasteHint": MessageLookupByLibrary.simpleMessage(
      "Вставьте сюда ссылки на узлы или конфигурацию узла (YAML/JSON)...",
    ),
    "batchImportShareLinks": MessageLookupByLibrary.simpleMessage(
      "Массовый импорт ссылок",
    ),
    "batchImportSuccess": m19,
    "batchImportSupportHint": MessageLookupByLibrary.simpleMessage(
      "Поддерживаются однострочные/многострочные ссылки или фрагменты узлов YAML/JSON:",
    ),
    "batteryOptimization": MessageLookupByLibrary.simpleMessage(
      "Оптимизация батареи",
    ),
    "batteryOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "Запросить добавление в белый список энергосбережения",
    ),
    "bind": MessageLookupByLibrary.simpleMessage("Привязать"),
    "blacklist": MessageLookupByLibrary.simpleMessage("Чёрный список"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage(
      "Режим чёрного списка",
    ),
    "blockComment": MessageLookupByLibrary.simpleMessage("Комментарий"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("Исключить домены"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "Работает только при включённом системном прокси",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage(
      "Исключить локальные сети (LAN)",
    ),
    "bypassPrivateRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Направлять локальные IP-адреса в обход прокси",
    ),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage(
      "Алгоритм кэширования",
    ),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage(
      "Кэш повреждён. Очистить?",
    ),
    "cameraPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Доступ к камере запрещён",
    ),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "Для сканирования QR-кода требуется доступ к камере. Пожалуйста, предоставьте разрешение в настройках.",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Отмена"),
    "cancelFilterSystemApp": MessageLookupByLibrary.simpleMessage(
      "Показать системные приложения",
    ),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("Отменить выбор"),
    "cardFollowMain": MessageLookupByLibrary.simpleMessage(
      "Следовать основному выбору",
    ),
    "cardHopValue": m20,
    "cardNodeSelect": MessageLookupByLibrary.simpleMessage("Выбор узла"),
    "cardSelect": MessageLookupByLibrary.simpleMessage("Выбрать"),
    "categoryAi": MessageLookupByLibrary.simpleMessage("AI"),
    "categoryAll": MessageLookupByLibrary.simpleMessage("Все"),
    "categoryChina": MessageLookupByLibrary.simpleMessage("Китай (прямой)"),
    "categoryCrypto": MessageLookupByLibrary.simpleMessage("Криптовалюта"),
    "categoryDeveloper": MessageLookupByLibrary.simpleMessage(
      "Для разработчиков",
    ),
    "categoryGaming": MessageLookupByLibrary.simpleMessage("Игровой центр"),
    "categorySocial": MessageLookupByLibrary.simpleMessage("Сообщество"),
    "categoryStreaming": MessageLookupByLibrary.simpleMessage("Стриминг"),
    "chainAddRelay": MessageLookupByLibrary.simpleMessage("Добавить релей"),
    "chainAddRelayDesc": MessageLookupByLibrary.simpleMessage(
      "Вставляет релей в конец цепочки, перед выходом",
    ),
    "chainAvgLatency": MessageLookupByLibrary.simpleMessage("Средняя задержка"),
    "chainCreateSupportPackage": MessageLookupByLibrary.simpleMessage(
      "Создать пакет поддержки",
    ),
    "chainCreatingPackage": MessageLookupByLibrary.simpleMessage("Создание…"),
    "chainDecisionSupport": MessageLookupByLibrary.simpleMessage(
      "Поддержка решений",
    ),
    "chainDelete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "chainDeleteHop": MessageLookupByLibrary.simpleMessage(
      "Удалить этот участок",
    ),
    "chainDeviceSide": MessageLookupByLibrary.simpleMessage("На устройстве"),
    "chainDiagnosticPackage": MessageLookupByLibrary.simpleMessage(
      "Диагностический пакет",
    ),
    "chainDiagnosticTitle": MessageLookupByLibrary.simpleMessage(
      "Диагностика цепочки",
    ),
    "chainDiagnostics": MessageLookupByLibrary.simpleMessage("Диагностика"),
    "chainDiagnosticsFailed": MessageLookupByLibrary.simpleMessage(
      "Последняя проверка не удалась; откройте, чтобы увидеть, что проверялось.",
    ),
    "chainDiagnosticsOk": MessageLookupByLibrary.simpleMessage(
      "Проверка выполнена; откройте, чтобы увидеть топологию.",
    ),
    "chainDialerValue": m21,
    "chainDisabled": MessageLookupByLibrary.simpleMessage("Выключено"),
    "chainEdit": MessageLookupByLibrary.simpleMessage("Изменить"),
    "chainEditLanding": MessageLookupByLibrary.simpleMessage(
      "Изменить прокси выхода",
    ),
    "chainEnabled": MessageLookupByLibrary.simpleMessage(
      "Цепочка прокси включена",
    ),
    "chainEnterServer": MessageLookupByLibrary.simpleMessage(
      "Сначала укажите адрес сервера",
    ),
    "chainEnterServerHint": MessageLookupByLibrary.simpleMessage(
      "Укажите адрес сервера",
    ),
    "chainEventsLabel": MessageLookupByLibrary.simpleMessage("События"),
    "chainExportReport": MessageLookupByLibrary.simpleMessage("Экспорт отчёта"),
    "chainExporting": MessageLookupByLibrary.simpleMessage("Экспорт…"),
    "chainFailed": MessageLookupByLibrary.simpleMessage("Ошибка"),
    "chainFailuresLabel": MessageLookupByLibrary.simpleMessage("Сбои"),
    "chainFollowMain": MessageLookupByLibrary.simpleMessage(
      "Следовать основному выбору",
    ),
    "chainGeneratedOn": MessageLookupByLibrary.simpleMessage("Создан"),
    "chainHealthLabel": MessageLookupByLibrary.simpleMessage("Состояние"),
    "chainHealthScore": MessageLookupByLibrary.simpleMessage(
      "Оценка состояния",
    ),
    "chainHelpHop": MessageLookupByLibrary.simpleMessage(
      "• Диалер (hop): первый релей, к которому подключается устройство.",
    ),
    "chainHelpMultiHop": MessageLookupByLibrary.simpleMessage(
      "• Мультихоп: трафик идёт по этапам через диалер и узел выхода.",
    ),
    "chainHelpTitle": MessageLookupByLibrary.simpleMessage(
      "Что такое диалер и узел выхода?",
    ),
    "chainHopExitNode": MessageLookupByLibrary.simpleMessage(
      "3-й переход (выходной узел)",
    ),
    "chainHopIncomplete": MessageLookupByLibrary.simpleMessage(
      "Цепочка из трёх переходов не полна: выберите транзитный и выходной узлы",
    ),
    "chainHopMode": MessageLookupByLibrary.simpleMessage(
      "Число переходов цепочки",
    ),
    "chainHopModeDesc": MessageLookupByLibrary.simpleMessage(
      "Два перехода: «вход → выход». Три перехода добавляют транзитный узел",
    ),
    "chainHopNotSelected": MessageLookupByLibrary.simpleMessage("Не выбрано"),
    "chainHopRelayNode": MessageLookupByLibrary.simpleMessage(
      "2-й переход (транзитный узел)",
    ),
    "chainHopUnavailable": MessageLookupByLibrary.simpleMessage(
      "Не удалось прочитать список доступных узлов, поэтому проверка доступности узлов не выполнена",
    ),
    "chainInheritDefault": MessageLookupByLibrary.simpleMessage(
      "Пусто — глобальный диалер",
    ),
    "chainIntelAnalytics": MessageLookupByLibrary.simpleMessage(
      "Интеллектуальная аналитика",
    ),
    "chainIpOrDomain": MessageLookupByLibrary.simpleMessage("IP или домен"),
    "chainLandingProxyNone": MessageLookupByLibrary.simpleMessage(
      "По умолчанию (нет)",
    ),
    "chainMainTargets": MessageLookupByLibrary.simpleMessage(
      "Доступность основных сервисов",
    ),
    "chainNeedLanding": MessageLookupByLibrary.simpleMessage(
      "Сначала добавьте и включите хотя бы один прокси выхода",
    ),
    "chainNoMatch": MessageLookupByLibrary.simpleMessage(
      "Нет узлов по фильтру",
    ),
    "chainNoResidential": MessageLookupByLibrary.simpleMessage(
      "Узел выхода не настроен",
    ),
    "chainNodeDeviceApp": MessageLookupByLibrary.simpleMessage(
      "Приложение устройства",
    ),
    "chainNodeGroupNodes": MessageLookupByLibrary.simpleMessage("Узлы группы"),
    "chainNodeLocal": MessageLookupByLibrary.simpleMessage("Локально"),
    "chainNodePreProxy": MessageLookupByLibrary.simpleMessage("Предпрокси"),
    "chainNodeReliability": MessageLookupByLibrary.simpleMessage(
      "Надёжность узлов",
    ),
    "chainNodeSubscription": MessageLookupByLibrary.simpleMessage(
      "Узел подписки",
    ),
    "chainNoneDirect": MessageLookupByLibrary.simpleMessage(
      "Нет (напрямую к узлу подписки)",
    ),
    "chainNotProbed": MessageLookupByLibrary.simpleMessage(
      "Не проверено: цвет отражает настройку, а не состояние",
    ),
    "chainOpenFolder": MessageLookupByLibrary.simpleMessage("Открыть папку"),
    "chainOptional": MessageLookupByLibrary.simpleMessage("Необязательно"),
    "chainPackageReady": MessageLookupByLibrary.simpleMessage("Пакет готов"),
    "chainPartialProbe": MessageLookupByLibrary.simpleMessage(
      "Для части участков нет результата; непроверенные узлы нейтральны",
    ),
    "chainPreProxyNone": MessageLookupByLibrary.simpleMessage("Напрямую (нет)"),
    "chainProbeNow": MessageLookupByLibrary.simpleMessage("Проверить цепочку"),
    "chainProbePassed": MessageLookupByLibrary.simpleMessage(
      "Все участки проверены; реальную доступность проверяйте запросом",
    ),
    "chainProbeResult": MessageLookupByLibrary.simpleMessage("Результаты"),
    "chainProbing": MessageLookupByLibrary.simpleMessage("Проверка цепочки…"),
    "chainProtocolWarning": MessageLookupByLibrary.simpleMessage(
      "Ограничение протокола: reality / shadowtls / hy2 / tuic часто не работают через ретранслятор, задержку измерить нельзя. Для выхода используйте ss / vmess / socks5.",
    ),
    "chainProxy": MessageLookupByLibrary.simpleMessage("Цепочка прокси"),
    "chainProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Настройте входной переход и статический резидентный IP-выход",
    ),
    "chainReady": MessageLookupByLibrary.simpleMessage("Готово"),
    "chainRelayIndex": m22,
    "chainResetFilter": MessageLookupByLibrary.simpleMessage("Сбросить фильтр"),
    "chainResidentialExample": MessageLookupByLibrary.simpleMessage(
      "напр. домашний IP США 01",
    ),
    "chainResidentialIp": m23,
    "chainSearchNode": MessageLookupByLibrary.simpleMessage("Поиск узлов"),
    "chainShareLabel": MessageLookupByLibrary.simpleMessage("Поделиться"),
    "chainSpeedTest": MessageLookupByLibrary.simpleMessage("Тест"),
    "chainSupportTitle": MessageLookupByLibrary.simpleMessage(
      "Поддержка цепочки",
    ),
    "chainTargetNet": MessageLookupByLibrary.simpleMessage("Целевая сеть"),
    "chainTimeout": MessageLookupByLibrary.simpleMessage("Таймаут"),
    "chainTopFailureReason": MessageLookupByLibrary.simpleMessage(
      "Основная причина сбоя",
    ),
    "chainTopology": MessageLookupByLibrary.simpleMessage("Живая топология"),
    "chainTopologyPreview": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр топологии цепной маршрутизации",
    ),
    "changesAdded": MessageLookupByLibrary.simpleMessage("Добавлено"),
    "changesAfterCount": MessageLookupByLibrary.simpleMessage(
      "Сравниваемые узлы после обновления",
    ),
    "changesBeforeCount": MessageLookupByLibrary.simpleMessage(
      "Сравниваемые узлы до обновления",
    ),
    "changesCategoryAlpn": MessageLookupByLibrary.simpleMessage(
      "Настройки ALPN изменены",
    ),
    "changesCategoryAuthentication": MessageLookupByLibrary.simpleMessage(
      "Настройки аутентификации изменены",
    ),
    "changesCategoryDialer": MessageLookupByLibrary.simpleMessage(
      "Изменена ссылка на подключение или прокси",
    ),
    "changesCategoryGrpc": MessageLookupByLibrary.simpleMessage(
      "Настройки gRPC изменены",
    ),
    "changesCategoryOther": MessageLookupByLibrary.simpleMessage(
      "Конфигурация узла изменена",
    ),
    "changesCategoryPort": MessageLookupByLibrary.simpleMessage("Порт изменён"),
    "changesCategoryProtocol": MessageLookupByLibrary.simpleMessage(
      "Протокол изменён",
    ),
    "changesCategoryReality": MessageLookupByLibrary.simpleMessage(
      "Настройки Reality изменены",
    ),
    "changesCategoryServer": MessageLookupByLibrary.simpleMessage(
      "Адрес сервера изменён",
    ),
    "changesCategorySni": MessageLookupByLibrary.simpleMessage(
      "Настройки SNI изменены",
    ),
    "changesCategoryTls": MessageLookupByLibrary.simpleMessage(
      "Настройки TLS изменены",
    ),
    "changesCategoryTransport": MessageLookupByLibrary.simpleMessage(
      "Настройки транспорта изменены",
    ),
    "changesCategoryUdp": MessageLookupByLibrary.simpleMessage(
      "Настройки UDP изменены",
    ),
    "changesCategoryWebSocket": MessageLookupByLibrary.simpleMessage(
      "Настройки WebSocket изменены",
    ),
    "changesEncrypted": MessageLookupByLibrary.simpleMessage(
      "Зашифрованная конфигурация: сравнение недоступно",
    ),
    "changesFilterScope": m24,
    "changesFirstImport": MessageLookupByLibrary.simpleMessage(
      "Первое обновление: нет исходной версии",
    ),
    "changesFound": MessageLookupByLibrary.simpleMessage(
      "Узлы подписки изменились",
    ),
    "changesGroupOrder": MessageLookupByLibrary.simpleMessage(
      "Изменился порядок групп правил",
    ),
    "changesGroups": MessageLookupByLibrary.simpleMessage(
      "Изменены группы политик",
    ),
    "changesImpact": MessageLookupByLibrary.simpleMessage("Возможное влияние"),
    "changesImpactScope": MessageLookupByLibrary.simpleMessage(
      "Это только статические подсказки. Сохранённый выбор не подтверждает активный узел или сбой. Выборы и правила не изменялись.",
    ),
    "changesInvalidBaseline": MessageLookupByLibrary.simpleMessage(
      "Прежнюю конфигурацию нельзя надёжно сравнить",
    ),
    "changesManualKept": MessageLookupByLibrary.simpleMessage(
      "Ручные узлы сохранены",
    ),
    "changesManualMatchUnknown": MessageLookupByLibrary.simpleMessage(
      "Некоторые узлы совпадают с сохранёнными ручными узлами, поэтому их число и изменения нельзя подтвердить.",
    ),
    "changesMissingBaseline": MessageLookupByLibrary.simpleMessage(
      "Прежняя конфигурация отсутствует; изменения неизвестны",
    ),
    "changesModified": MessageLookupByLibrary.simpleMessage(
      "Настройки изменены",
    ),
    "changesNoMatches": MessageLookupByLibrary.simpleMessage(
      "Нет совпадающих записей об изменениях",
    ),
    "changesNoRetainedMatches": MessageLookupByLibrary.simpleMessage(
      "Среди сохранённых записей совпадений нет. Другие изменения могут находиться за пределом подробного списка.",
    ),
    "changesNone": MessageLookupByLibrary.simpleMessage("Узлы не изменились"),
    "changesOrderOnly": MessageLookupByLibrary.simpleMessage(
      "Изменился только порядок узлов или групп правил",
    ),
    "changesPartial": MessageLookupByLibrary.simpleMessage(
      "Частичное сравнение: учтено только достоверно сравнимое содержимое",
    ),
    "changesPreviousName": m25,
    "changesPrivateNode": MessageLookupByLibrary.simpleMessage("Скрытый узел"),
    "changesProviderDefinitions": MessageLookupByLibrary.simpleMessage(
      "Определения Provider изменились; их внутренние узлы не запрашивались и не сравнивались.",
    ),
    "changesReferences": MessageLookupByLibrary.simpleMessage(
      "Статические ссылки могут требовать проверки",
    ),
    "changesRemoved": MessageLookupByLibrary.simpleMessage("Удалено"),
    "changesRenamed": MessageLookupByLibrary.simpleMessage("Переименовано"),
    "changesResourceLimit": MessageLookupByLibrary.simpleMessage(
      "Достигнут предел сравнения; изменения неизвестны",
    ),
    "changesSavedModified": MessageLookupByLibrary.simpleMessage(
      "Сохранённые выборы ссылаются на изменённые узлы",
    ),
    "changesSavedRemoved": MessageLookupByLibrary.simpleMessage(
      "Сохранённые выборы могут ссылаться на удалённые узлы",
    ),
    "changesScope": MessageLookupByLibrary.simpleMessage(
      "Сравниваются только надёжно определённые встроенные узлы файла подписки. Содержимое Provider, скрипты, переопределения и рабочая конфигурация не учитываются.",
    ),
    "changesSelectionImpactUnknown": MessageLookupByLibrary.simpleMessage(
      "Не удалось подтвердить влияние на сохранённые выборы.",
    ),
    "changesSourceChanged": MessageLookupByLibrary.simpleMessage(
      "Источник изменился; сравнение больше не актуально",
    ),
    "changesSyncFound": m26,
    "changesSyncNone": MessageLookupByLibrary.simpleMessage(
      "Синхронизация завершена; узлы не изменились",
    ),
    "changesTitle": MessageLookupByLibrary.simpleMessage("Изменения подписки"),
    "changesTotals": m27,
    "changesTruncated": m28,
    "changesUnavailable": MessageLookupByLibrary.simpleMessage(
      "Обновление завершено; сравнение недоступно",
    ),
    "changesView": MessageLookupByLibrary.simpleMessage("Посмотреть изменения"),
    "checkError": MessageLookupByLibrary.simpleMessage("Ошибка проверки"),
    "checkFailed": MessageLookupByLibrary.simpleMessage("Таймаут"),
    "checkOrAddProfile": MessageLookupByLibrary.simpleMessage(
      "Добавьте профиль",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("Проверить обновления"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage(
      "Установлена последняя версия",
    ),
    "checkUpdatePrerelease": MessageLookupByLibrary.simpleMessage("Превью"),
    "checkUpdateStable": MessageLookupByLibrary.simpleMessage("Стабильная"),
    "checking": MessageLookupByLibrary.simpleMessage("Проверка..."),
    "cipher": MessageLookupByLibrary.simpleMessage("Шифрование"),
    "cipherLabel": MessageLookupByLibrary.simpleMessage("Шифр"),
    "circle": MessageLookupByLibrary.simpleMessage("Круг"),
    "clear": MessageLookupByLibrary.simpleMessage("Очистить"),
    "clearCacheDesc": MessageLookupByLibrary.simpleMessage(
      "Очистить кэш FakeIP и DNS?",
    ),
    "clearCacheTitle": MessageLookupByLibrary.simpleMessage("Очистить кэш"),
    "clearData": MessageLookupByLibrary.simpleMessage("Очистить данные"),
    "clearDataTipDesc": MessageLookupByLibrary.simpleMessage(
      "Это действие сбросит настройки приложения. Пожалуйста, сделайте резервную копию. Вы уверены, что хотите продолжить?",
    ),
    "clearDataTipTitle": MessageLookupByLibrary.simpleMessage(
      "Опасная операция",
    ),
    "clearInvalidProxies": MessageLookupByLibrary.simpleMessage(
      "Удалить недоступные узлы",
    ),
    "clearedInvalidCount": m29,
    "clipboard": MessageLookupByLibrary.simpleMessage("Буфер обмена"),
    "clipboardDesc": MessageLookupByLibrary.simpleMessage(
      "Автоматически получать ссылки из буфера обмена",
    ),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("Экспорт в буфер"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("Импорт из буфера"),
    "close": MessageLookupByLibrary.simpleMessage("Закрыть"),
    "closeAll": MessageLookupByLibrary.simpleMessage("Закрыть все"),
    "color": MessageLookupByLibrary.simpleMessage("Цвет"),
    "colorSchemes": MessageLookupByLibrary.simpleMessage("Цветовые схемы"),
    "colorSourceSystemUnavailable": MessageLookupByLibrary.simpleMessage(
      "Для цветов Monet нужен Android 12 или новее; на этом устройстве используется системный акцент",
    ),
    "columns": MessageLookupByLibrary.simpleMessage("Колонки"),
    "compatible": MessageLookupByLibrary.simpleMessage("Режим совместимости"),
    "compatibleDesc": MessageLookupByLibrary.simpleMessage(
      "Включает полную поддержку Clash с потерей некоторых функций",
    ),
    "concurrencyLimit": MessageLookupByLibrary.simpleMessage(
      "Лимит параллелизма",
    ),
    "concurrencyLimitDesc": MessageLookupByLibrary.simpleMessage(
      "Максимальное количество параллельных тестов задержки",
    ),
    "configAggregateStage": MessageLookupByLibrary.simpleMessage("Объединение"),
    "configAppliedAt": MessageLookupByLibrary.simpleMessage(
      "Последнее принятие ядром",
    ),
    "configCandidate": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр изменений",
    ),
    "configConstraints": MessageLookupByLibrary.simpleMessage(
      "Ограничения клиента",
    ),
    "configHistoryChooseSection": MessageLookupByLibrary.simpleMessage(
      "Выберите хотя бы один изменённый раздел.",
    ),
    "configHistoryClear": MessageLookupByLibrary.simpleMessage(
      "Очистить историю",
    ),
    "configHistoryClearConfirm": MessageLookupByLibrary.simpleMessage(
      "Удалить все точки восстановления этой подписки?",
    ),
    "configHistoryCompareVersions": MessageLookupByLibrary.simpleMessage(
      "Сравнить версии",
    ),
    "configHistoryConflictWarning": MessageLookupByLibrary.simpleMessage(
      "Предыдущие правила или отсутствующие группы политики могут повлиять на работу. Сложное сопоставление правил не моделируется.",
    ),
    "configHistoryCreate": MessageLookupByLibrary.simpleMessage(
      "Создать точку восстановления",
    ),
    "configHistoryCreated": MessageLookupByLibrary.simpleMessage(
      "Точка восстановления создана.",
    ),
    "configHistoryCurrentVersion": MessageLookupByLibrary.simpleMessage(
      "Текущая версия",
    ),
    "configHistoryDelete": MessageLookupByLibrary.simpleMessage(
      "Удалить точку восстановления",
    ),
    "configHistoryDeleteConfirm": MessageLookupByLibrary.simpleMessage(
      "Удалить эту точку восстановления?",
    ),
    "configHistoryDescription": MessageLookupByLibrary.simpleMessage(
      "История хранится отдельно для этой подписки и содержит только локальные правила и переопределение DNS. Данные подписки, Provider и скрипты не сохраняются.",
    ),
    "configHistoryDnsRequiresActive": MessageLookupByLibrary.simpleMessage(
      "DNS можно восстановить только при активной этой подписке.",
    ),
    "configHistoryEmpty": MessageLookupByLibrary.simpleMessage(
      "Точек восстановления пока нет",
    ),
    "configHistoryIdentityChanged": MessageLookupByLibrary.simpleMessage(
      "Подписка изменилась. Перезагрузите историю перед восстановлением.",
    ),
    "configHistoryLoadFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить историю конфигурации.",
    ),
    "configHistoryNoDifference": MessageLookupByLibrary.simpleMessage(
      "В этом разделе нет изменений.",
    ),
    "configHistoryOperationBeforeChange": MessageLookupByLibrary.simpleMessage(
      "Перед изменением конфигурации",
    ),
    "configHistoryOperationManual": MessageLookupByLibrary.simpleMessage(
      "Ручная точка восстановления",
    ),
    "configHistoryOperationRestore": MessageLookupByLibrary.simpleMessage(
      "После восстановления",
    ),
    "configHistoryPreviewImpact": MessageLookupByLibrary.simpleMessage(
      "Изменятся только выбранные пользовательские разделы. Данные подписки, Provider, скрипты и состояние Core не заменяются.",
    ),
    "configHistoryPreviewTitle": MessageLookupByLibrary.simpleMessage(
      "Проверка восстановления",
    ),
    "configHistoryRestoreSelected": MessageLookupByLibrary.simpleMessage(
      "Восстановить выбранные разделы",
    ),
    "configHistoryRestoreSuccess": MessageLookupByLibrary.simpleMessage(
      "Выбранные разделы восстановлены.",
    ),
    "configHistorySavedVersion": MessageLookupByLibrary.simpleMessage(
      "Сохранённая версия",
    ),
    "configHistoryScriptRulesBlocked": MessageLookupByLibrary.simpleMessage(
      "Эти правила управляются активным скриптом переопределения и не могут быть заменены локальной историей.",
    ),
    "configHistorySectionDns": MessageLookupByLibrary.simpleMessage(
      "Локальное переопределение DNS",
    ),
    "configHistorySectionRules": MessageLookupByLibrary.simpleMessage(
      "Локальные правила",
    ),
    "configHistorySelectTwoVersions": MessageLookupByLibrary.simpleMessage(
      "Выберите две версии для сравнения.",
    ),
    "configHistorySource": MessageLookupByLibrary.simpleMessage("Источник"),
    "configHistorySourceAutomatic": MessageLookupByLibrary.simpleMessage(
      "Автоматически сохранено перед изменением",
    ),
    "configHistorySourceManual": MessageLookupByLibrary.simpleMessage(
      "Создано вами",
    ),
    "configHistorySourceRestore": MessageLookupByLibrary.simpleMessage(
      "Восстановление конфигурации",
    ),
    "configHistoryTitle": MessageLookupByLibrary.simpleMessage(
      "История конфигурации",
    ),
    "configPrivateDns": MessageLookupByLibrary.simpleMessage(
      "Защита частного DNS",
    ),
    "configTrail": MessageLookupByLibrary.simpleMessage(
      "Источники конфигурации",
    ),
    "configTrailHint": MessageLookupByLibrary.simpleMessage(
      "Поздние изменения приоритетнее. Предпросмотр не раскрывает провайдеры и не запускает скрипты.",
    ),
    "confirm": MessageLookupByLibrary.simpleMessage("Подтвердить"),
    "confirmClearInvalid": MessageLookupByLibrary.simpleMessage(
      "Удалить все резидентные IP, не прошедшие проверку?",
    ),
    "confirmDelete": MessageLookupByLibrary.simpleMessage(
      "Подтвердите удаление",
    ),
    "confirmDeleteNodeMsg": m30,
    "confirmImport": MessageLookupByLibrary.simpleMessage("Подтвердить импорт"),
    "confirmPassword": MessageLookupByLibrary.simpleMessage(
      "Подтвердите пароль",
    ),
    "connection": MessageLookupByLibrary.simpleMessage("Соединения"),
    "connectionAdvanced": MessageLookupByLibrary.simpleMessage(
      "Дополнительные сведения",
    ),
    "connectionAwaitingCheck": MessageLookupByLibrary.simpleMessage(
      "Сеть ещё не проверена",
    ),
    "connectionBrowser": MessageLookupByLibrary.simpleMessage(
      "Окружение браузера",
    ),
    "connectionBrowserRequired": MessageLookupByLibrary.simpleMessage(
      "Требуется браузер · не проверено",
    ),
    "connectionCheckScope": MessageLookupByLibrary.simpleMessage(
      "Задержка и проверка сети относятся только к проверенному маршруту. IP мог быть получен до смены узла.",
    ),
    "connectionConnected": MessageLookupByLibrary.simpleMessage("Подключено"),
    "connectionCurrentNode": MessageLookupByLibrary.simpleMessage(
      "Текущий узел",
    ),
    "connectionDetails": MessageLookupByLibrary.simpleMessage(
      "Сведения о подключении",
    ),
    "connectionDetectedAt": MessageLookupByLibrary.simpleMessage(
      "Время проверки",
    ),
    "connectionDeviceZone": MessageLookupByLibrary.simpleMessage(
      "Часовой пояс устройства",
    ),
    "connectionDirectScope": MessageLookupByLibrary.simpleMessage(
      "Запрос выполнен напрямую через сеть устройства, а не через прокси.",
    ),
    "connectionDisabled": MessageLookupByLibrary.simpleMessage("Выключено"),
    "connectionDisconnected": MessageLookupByLibrary.simpleMessage("Отключено"),
    "connectionDns": MessageLookupByLibrary.simpleMessage("Разрешение DNS"),
    "connectionDnsConfig": MessageLookupByLibrary.simpleMessage(
      "Сводка переопределения DNS",
    ),
    "connectionDnsLookup": MessageLookupByLibrary.simpleMessage("Запрос DNS"),
    "connectionDnsScope": MessageLookupByLibrary.simpleMessage(
      "Проверены только это имя, тип записи и резолвер. Это не тест на утечку DNS.",
    ),
    "connectionDomesticScope": MessageLookupByLibrary.simpleMessage(
      "Результат регионального запроса с текущими сетевыми правилами.",
    ),
    "connectionDownload": MessageLookupByLibrary.simpleMessage(
      "Скорость загрузки",
    ),
    "connectionDuration": MessageLookupByLibrary.simpleMessage(
      "Длительность подключения",
    ),
    "connectionEnabled": MessageLookupByLibrary.simpleMessage("Включено"),
    "connectionEnvironment": MessageLookupByLibrary.simpleMessage(
      "Сетевое окружение",
    ),
    "connectionExit": MessageLookupByLibrary.simpleMessage("Выход в сеть"),
    "connectionExitScope": MessageLookupByLibrary.simpleMessage(
      "Это выход проверочного запроса. В режиме правил другой трафик может идти иными маршрутами.",
    ),
    "connectionExitZone": MessageLookupByLibrary.simpleMessage(
      "Предполагаемый часовой пояс выхода",
    ),
    "connectionHealth": MessageLookupByLibrary.simpleMessage(
      "Работоспособность подключения",
    ),
    "connectionKnownTopology": MessageLookupByLibrary.simpleMessage(
      "Заданная топология · не проверка маршрута",
    ),
    "connectionLastIp": MessageLookupByLibrary.simpleMessage(
      "IP последней проверки сети",
    ),
    "connectionLimited": MessageLookupByLibrary.simpleMessage(
      "Ограниченное подключение",
    ),
    "connectionNoSelection": MessageLookupByLibrary.simpleMessage(
      "Узел не выбран",
    ),
    "connectionNoSnapshot": MessageLookupByLibrary.simpleMessage(
      "Нет снимка рабочего состояния",
    ),
    "connectionObserved": MessageLookupByLibrary.simpleMessage(
      "Результат проверки",
    ),
    "connectionOffsetEstimate": MessageLookupByLibrary.simpleMessage(
      "Оценка по смещению на момент проверки",
    ),
    "connectionOpenDetails": MessageLookupByLibrary.simpleMessage(
      "Подробнее об ошибке",
    ),
    "connectionOperationFailed": MessageLookupByLibrary.simpleMessage(
      "Операция не выполнена",
    ),
    "connectionPathVerified": MessageLookupByLibrary.simpleMessage(
      "Проверенный маршрут доступен",
    ),
    "connectionProfileDns": MessageLookupByLibrary.simpleMessage(
      "Из профиля и скриптов; рабочие настройки DNS не проверены.",
    ),
    "connectionProxyPath": MessageLookupByLibrary.simpleMessage(
      "Маршрут прокси",
    ),
    "connectionRefresh": MessageLookupByLibrary.simpleMessage(
      "Проверить снова",
    ),
    "connectionRegion": MessageLookupByLibrary.simpleMessage(
      "Местоположение выхода",
    ),
    "connectionResolvedNode": MessageLookupByLibrary.simpleMessage(
      "Определённый узел",
    ),
    "connectionSameZone": MessageLookupByLibrary.simpleMessage(
      "Текущее смещение совпадает",
    ),
    "connectionSource": MessageLookupByLibrary.simpleMessage("Источник"),
    "connectionStale": MessageLookupByLibrary.simpleMessage(
      "Предыдущая проверка · устарела",
    ),
    "connectionStatus": MessageLookupByLibrary.simpleMessage(
      "Состояние подключения",
    ),
    "connectionTakeover": MessageLookupByLibrary.simpleMessage(
      "Перехват системного трафика",
    ),
    "connectionUntested": MessageLookupByLibrary.simpleMessage("Не проверено"),
    "connectionUpload": MessageLookupByLibrary.simpleMessage("Скорость отдачи"),
    "connectionZoneDifference": MessageLookupByLibrary.simpleMessage(
      "Разница во времени",
    ),
    "connectionZoneNote": MessageLookupByLibrary.simpleMessage(
      "Оценка по геолокации IP. Разница часовых поясов не означает утечку.",
    ),
    "connectionZoneUnknown": MessageLookupByLibrary.simpleMessage(
      "Не определено",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("Соединения"),
    "connectionsDesc": MessageLookupByLibrary.simpleMessage(
      "Просмотр текущих соединений",
    ),
    "connectionsSort": MessageLookupByLibrary.simpleMessage(
      "Сортировка соединений",
    ),
    "connectivity": MessageLookupByLibrary.simpleMessage("Подключение: "),
    "contactMe": MessageLookupByLibrary.simpleMessage("Связаться со мной"),
    "content": MessageLookupByLibrary.simpleMessage("Содержимое"),
    "contentScheme": MessageLookupByLibrary.simpleMessage("Контентная тема"),
    "continent": MessageLookupByLibrary.simpleMessage("Континент"),
    "controlNextStart": MessageLookupByLibrary.simpleMessage(
      "Служба остановлена · Применится при следующем запуске",
    ),
    "controlSecret": MessageLookupByLibrary.simpleMessage("Пароль управления"),
    "controlSecretDesc": MessageLookupByLibrary.simpleMessage(
      "Пароль для доступа к RESTful API",
    ),
    "controllerPortFallback": MessageLookupByLibrary.simpleMessage(
      "Резервный порт контроллера",
    ),
    "controllerPortFallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Если порт 9090 занят при запуске, сессия использует свободный порт — иначе карточка в уведомлении не сможет подключиться к ядру.",
    ),
    "copiedPackageName": MessageLookupByLibrary.simpleMessage(
      "Скопировано имя пакета",
    ),
    "copiedToClipboard": MessageLookupByLibrary.simpleMessage(
      "Скопировано в буфер обмена",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("Копировать"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage(
      "Копировать переменные окружения",
    ),
    "copyLink": MessageLookupByLibrary.simpleMessage("Копировать ссылку"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("Скопировано"),
    "core": MessageLookupByLibrary.simpleMessage("Ядро"),
    "coreAutoRestart": MessageLookupByLibrary.simpleMessage(
      "Ядро неожиданно завершилось. Перезапускаем.",
    ),
    "coreAutoRestartFailed": MessageLookupByLibrary.simpleMessage(
      "Ядро завершается постоянно. Автоперезапуск остановлен.",
    ),
    "coreConnected": MessageLookupByLibrary.simpleMessage("Подключено"),
    "coreInfo": MessageLookupByLibrary.simpleMessage("Информация о ядре"),
    "coreStatus": MessageLookupByLibrary.simpleMessage("Статус ядра"),
    "coreSuspended": MessageLookupByLibrary.simpleMessage("Приостановлено"),
    "country": MessageLookupByLibrary.simpleMessage("Регион"),
    "countryOrRegion": MessageLookupByLibrary.simpleMessage("Страна / Регион"),
    "crashTest": MessageLookupByLibrary.simpleMessage("Тест сбоя"),
    "create": MessageLookupByLibrary.simpleMessage("Создать"),
    "createEmptyGroup": MessageLookupByLibrary.simpleMessage(
      "Создать пустую группу",
    ),
    "createEmptyGroupDesc": MessageLookupByLibrary.simpleMessage(
      "Создайте новую пустую конфигурацию с поддержкой ручного ввода и управления собственными узлами всех протоколов",
    ),
    "createEmptyGroupHint": MessageLookupByLibrary.simpleMessage(
      "После создания пустой группы вы можете вручную добавить узлы для каждого протокола или массово импортировать ссылки в один клик.",
    ),
    "createGroupFailed": m31,
    "createGroupSuccess": m32,
    "creationTime": MessageLookupByLibrary.simpleMessage("Время создания"),
    "custom": MessageLookupByLibrary.simpleMessage("Пользовательский"),
    "customConfigHintText": MessageLookupByLibrary.simpleMessage(
      "Введите или вставьте сюда полный фрагмент конфигурации узла YAML или JSON:",
    ),
    "customConfigLabel": MessageLookupByLibrary.simpleMessage(
      "Пользовательская конфигурация (YAML / JSON)",
    ),
    "customConfigNode": MessageLookupByLibrary.simpleMessage(
      "Узел с пользовательской конфигурацией",
    ),
    "customDashboardTitle": MessageLookupByLibrary.simpleMessage(
      "Пользовательский заголовок",
    ),
    "customLandingProxyName": MessageLookupByLibrary.simpleMessage(
      "Своё имя узла прокси-выхода",
    ),
    "customNodesDefaultName": MessageLookupByLibrary.simpleMessage(
      "Собственные узлы",
    ),
    "customPreProxyName": MessageLookupByLibrary.simpleMessage(
      "Своё имя узла предпрокси",
    ),
    "customScriptOptions": MessageLookupByLibrary.simpleMessage("Свои правила"),
    "customUrl": MessageLookupByLibrary.simpleMessage("Пользовательский URL"),
    "cut": MessageLookupByLibrary.simpleMessage("Вырезать"),
    "dark": MessageLookupByLibrary.simpleMessage("Тёмная"),
    "darkIcon": MessageLookupByLibrary.simpleMessage("Тёмная иконка"),
    "darkIconDesc": MessageLookupByLibrary.simpleMessage(
      "Вручную переключить на тёмную иконку приложения",
    ),
    "dashboard": MessageLookupByLibrary.simpleMessage("Главная"),
    "davOldKeyNotRemoved": MessageLookupByLibrary.simpleMessage(
      "Настройки сохранены, но старый пароль WebDAV не удалось удалить из хранилища ключей.",
    ),
    "davProtectPassword": MessageLookupByLibrary.simpleMessage(
      "Хранить пароль в связке ключей устройства",
    ),
    "davVaultAddress": MessageLookupByLibrary.simpleMessage(
      "Укажите адрес без учётных данных, параметров запроса и фрагмента.",
    ),
    "davVaultUnavailable": MessageLookupByLibrary.simpleMessage(
      "Нет доступа к связке ключей. Разблокируйте её и повторите.",
    ),
    "days": m33,
    "dedicatedGroup": MessageLookupByLibrary.simpleMessage(
      "Создать отдельную группу цепочки прокси",
    ),
    "dedicatedGroupDesc": MessageLookupByLibrary.simpleMessage(
      "Создаёт отдельную карточку группы «🔗 Цепочка прокси» на странице прокси",
    ),
    "defaultDialerProxy": MessageLookupByLibrary.simpleMessage(
      "Входной переход по умолчанию",
    ),
    "defaultDialerProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Узел или группа, используемые прокси выхода по умолчанию (рекомендуется группа выбора узла)",
    ),
    "defaultGateway": MessageLookupByLibrary.simpleMessage("Шлюз по умолчанию"),
    "defaultNameserver": MessageLookupByLibrary.simpleMessage(
      "DNS по умолчанию",
    ),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Используется для разрешения DNS-серверов",
    ),
    "defaultSort": MessageLookupByLibrary.simpleMessage("По умолчанию"),
    "defaultText": MessageLookupByLibrary.simpleMessage("По умолчанию"),
    "delay": MessageLookupByLibrary.simpleMessage("Задержка"),
    "delayAnimation": MessageLookupByLibrary.simpleMessage("Анимация задержки"),
    "delayAnimationDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка анимации при тестировании",
    ),
    "delaySort": MessageLookupByLibrary.simpleMessage("По задержке"),
    "delete": MessageLookupByLibrary.simpleMessage("Удалить"),
    "deleteMultipTip": m34,
    "deleteNode": MessageLookupByLibrary.simpleMessage("Удалить узел"),
    "deleteTip": m35,
    "deleteTunnel": MessageLookupByLibrary.simpleMessage(
      "Удалить перенаправление",
    ),
    "desc": MessageLookupByLibrary.simpleMessage(
      "Fluxora основан на мощном и гибком прокси-ядре Mihomo (Clash.Meta) и стремится к созданию лучшего пользовательского опыта. Наше видение: Clear routes, calm control",
    ),
    "descending": MessageLookupByLibrary.simpleMessage("По убыванию"),
    "destination": MessageLookupByLibrary.simpleMessage("Адрес назначения"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage(
      "Геолокация назначения",
    ),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage(
      "IP ASN назначения",
    ),
    "details": MessageLookupByLibrary.simpleMessage("Подробности"),
    "detectionTip": MessageLookupByLibrary.simpleMessage(
      "Зависит от сторонних API, только для справки",
    ),
    "developerMode": MessageLookupByLibrary.simpleMessage("Режим разработчика"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage(
      "Режим разработчика включён.",
    ),
    "diagnosticAdvice": MessageLookupByLibrary.simpleMessage(
      "Умные рекомендации по диагностике",
    ),
    "dialerIp4pConvert": MessageLookupByLibrary.simpleMessage(
      "Включить преобразование IP4P",
    ),
    "dialerIp4pConvertDesc": MessageLookupByLibrary.simpleMessage(
      "Включить преобразование IP4P в диалере",
    ),
    "direct": MessageLookupByLibrary.simpleMessage("Напрямую"),
    "directConnection": MessageLookupByLibrary.simpleMessage(
      "DIRECT (без перехода)",
    ),
    "directNameserver": MessageLookupByLibrary.simpleMessage(
      "DNS для прямого подключения",
    ),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Используется для разрешения доменов с прямым подключением",
    ),
    "directNameserverFollowPolicy": MessageLookupByLibrary.simpleMessage(
      "Прямой DNS учитывает политики DNS",
    ),
    "disableQuic": MessageLookupByLibrary.simpleMessage("Отключить QUIC"),
    "disableQuicDesc": MessageLookupByLibrary.simpleMessage(
      "Отключить QUIC для решения сетевых проблем",
    ),
    "disclaimer": MessageLookupByLibrary.simpleMessage(
      "Отказ от ответственности",
    ),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "Это бесплатное ПО с открытым исходным кодом, предназначенное только для обучения и личного тестирования. Действия прокси-провайдеров не связаны с этим ПО. Соглашаясь, вы подтверждаете, что полностью осведомлены об этом. Если не согласны, пожалуйста, выйдите!",
    ),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage(
      "Доступна новая версия",
    ),
    "discovery": MessageLookupByLibrary.simpleMessage("Доступно обновление"),
    "dnsConfigApplied": MessageLookupByLibrary.simpleMessage(
      "Конфигурация DNS сохранена и применена",
    ),
    "dnsConfigChanged": MessageLookupByLibrary.simpleMessage(
      "Настройки DNS изменились во время редактирования. Откройте редактор заново перед сохранением.",
    ),
    "dnsConfigDiscard": MessageLookupByLibrary.simpleMessage(
      "Отменить несохранённые изменения DNS?",
    ),
    "dnsConfigEditor": MessageLookupByLibrary.simpleMessage("Настройки DNS"),
    "dnsConfigInvalidField": m36,
    "dnsConfigRollbackFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось восстановить прежнюю конфигурацию DNS. Проверьте настройки перед повторным подключением.",
    ),
    "dnsConfigSaved": MessageLookupByLibrary.simpleMessage(
      "Конфигурация DNS сохранена. Она будет применена после включения переопределения DNS и запуска службы.",
    ),
    "dnsDesc": MessageLookupByLibrary.simpleMessage("Настройки DNS"),
    "dnsHijack": MessageLookupByLibrary.simpleMessage("Перехват DNS"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "Перенаправить разбор в модуль DNS",
    ),
    "dnsMode": MessageLookupByLibrary.simpleMessage("Режим DNS"),
    "doYouWantToPass": MessageLookupByLibrary.simpleMessage("Разрешить"),
    "domain": MessageLookupByLibrary.simpleMessage("Домен"),
    "domainCancelled": MessageLookupByLibrary.simpleMessage("Отменено"),
    "domainChainHealthy": MessageLookupByLibrary.simpleMessage(
      "Вся цепочка готова к работе.",
    ),
    "domainChainInterrupted": MessageLookupByLibrary.simpleMessage(
      "Цепочка прервалась до подключения всех переходов.",
    ),
    "domainChainNodeMissing": MessageLookupByLibrary.simpleMessage(
      "Отсутствует узел ретрансляции или выхода цепочки.",
    ),
    "domainChainNotSelected": MessageLookupByLibrary.simpleMessage(
      "Цепочка прокси не выбрана. Предыдущие настройки восстановлены.",
    ),
    "domainCheckEntry": MessageLookupByLibrary.simpleMessage(
      "Проверка подключения входного узла…",
    ),
    "domainCheckExit": MessageLookupByLibrary.simpleMessage(
      "Проверка подключения выходного узла…",
    ),
    "domainCheckFailedHopsHint": MessageLookupByLibrary.simpleMessage(
      "Проверьте настройки проблемных узлов по подсказкам для каждого перехода.",
    ),
    "domainCheckRelay": MessageLookupByLibrary.simpleMessage(
      "Проверка подключения ретранслятора…",
    ),
    "domainChooseRelay": MessageLookupByLibrary.simpleMessage(
      "Выберите узел ретрансляции.",
    ),
    "domainColoAms": MessageLookupByLibrary.simpleMessage(
      "Амстердам, Нидерланды",
    ),
    "domainColoBkk": MessageLookupByLibrary.simpleMessage("Бангкок, Таиланд"),
    "domainColoCdg": MessageLookupByLibrary.simpleMessage("Париж, Франция"),
    "domainColoDfw": MessageLookupByLibrary.simpleMessage("Даллас, США"),
    "domainColoFra": MessageLookupByLibrary.simpleMessage(
      "Франкфурт, Германия",
    ),
    "domainColoHkg": MessageLookupByLibrary.simpleMessage("Гонконг"),
    "domainColoHnd": MessageLookupByLibrary.simpleMessage(
      "Токио Ханэда, Япония",
    ),
    "domainColoIad": MessageLookupByLibrary.simpleMessage("Вашингтон, США"),
    "domainColoIcn": MessageLookupByLibrary.simpleMessage(
      "Сеул Инчхон, Южная Корея",
    ),
    "domainColoJfk": MessageLookupByLibrary.simpleMessage("Нью-Йорк, США"),
    "domainColoKix": MessageLookupByLibrary.simpleMessage("Осака, Япония"),
    "domainColoKul": MessageLookupByLibrary.simpleMessage(
      "Куала-Лумпур, Малайзия",
    ),
    "domainColoLax": MessageLookupByLibrary.simpleMessage("Лос-Анджелес, США"),
    "domainColoLhr": MessageLookupByLibrary.simpleMessage(
      "Лондон, Великобритания",
    ),
    "domainColoMel": MessageLookupByLibrary.simpleMessage(
      "Мельбурн, Австралия",
    ),
    "domainColoNrt": MessageLookupByLibrary.simpleMessage(
      "Токио Нарита, Япония",
    ),
    "domainColoOrd": MessageLookupByLibrary.simpleMessage("Чикаго, США"),
    "domainColoSea": MessageLookupByLibrary.simpleMessage("Сиэтл, США"),
    "domainColoSfo": MessageLookupByLibrary.simpleMessage("Сан-Франциско, США"),
    "domainColoSin": MessageLookupByLibrary.simpleMessage("Сингапур"),
    "domainColoSjc": MessageLookupByLibrary.simpleMessage("Сан-Хосе, США"),
    "domainColoSyd": MessageLookupByLibrary.simpleMessage("Сидней, Австралия"),
    "domainColoTpe": MessageLookupByLibrary.simpleMessage("Тайбэй, Тайвань"),
    "domainConfigRestoreIncomplete": m37,
    "domainConfigRestored": m38,
    "domainConfigSaveFailed": m39,
    "domainConnectionFailed": m40,
    "domainDecisionMonitor": MessageLookupByLibrary.simpleMessage(
      "Внимательно наблюдать",
    ),
    "domainDecisionMonitorHint": MessageLookupByLibrary.simpleMessage(
      "В цепочке наблюдаются скачки задержки или отдельные сбои. Конкретный узел пока не выявлен.",
    ),
    "domainDecisionNodeHint": m41,
    "domainDecisionOptimal": MessageLookupByLibrary.simpleMessage(
      "Работа стабильна",
    ),
    "domainDecisionOptimalHint": MessageLookupByLibrary.simpleMessage(
      "Цепочка прокси работает стабильно.",
    ),
    "domainDecisionPause": MessageLookupByLibrary.simpleMessage(
      "Приостановить цепочку прокси",
    ),
    "domainDecisionPauseHint": MessageLookupByLibrary.simpleMessage(
      "Цепочка крайне нестабильна. Рассмотрите её приостановку для восстановления базового подключения.",
    ),
    "domainDecisionReplaceEntry": MessageLookupByLibrary.simpleMessage(
      "Заменить входной узел",
    ),
    "domainDecisionReplaceExit": MessageLookupByLibrary.simpleMessage(
      "Заменить выходной узел",
    ),
    "domainDecisionReplaceRelay": MessageLookupByLibrary.simpleMessage(
      "Заменить ретранслятор",
    ),
    "domainDirectProbeCaveat": m42,
    "domainDuplicateNode": MessageLookupByLibrary.simpleMessage(
      "В одной цепочке нельзя использовать один узел повторно.",
    ),
    "domainDynamicExitUnsupported": MessageLookupByLibrary.simpleMessage(
      "Динамический набор узлов пока нельзя использовать как группу выходов. Выберите конкретный узел.",
    ),
    "domainEntryCheckHint": MessageLookupByLibrary.simpleMessage(
      "Проверьте входной сервер и подключение к локальной сети.",
    ),
    "domainEntryGroupCoversAll": MessageLookupByLibrary.simpleMessage(
      "Входная группа включает все узлы. Выберите отдельную входную группу или вход цепочки прокси.",
    ),
    "domainEntryHealthy": MessageLookupByLibrary.simpleMessage(
      "Входной узел доступен.",
    ),
    "domainEntryIpHidden": MessageLookupByLibrary.simpleMessage(
      "Вход передаёт дальнейший трафик через зашифрованный туннель. Его выходной трафик здесь не расшифровывается и не наблюдается.",
    ),
    "domainEntryRole": MessageLookupByLibrary.simpleMessage("Входной узел"),
    "domainEntryUnavailable": m43,
    "domainExitCheckHint": MessageLookupByLibrary.simpleMessage(
      "Проверьте выходной узел и учётные данные или выберите другой выход.",
    ),
    "domainExitFailed": MessageLookupByLibrary.simpleMessage(
      "Выходной узел не работает; цепочка не может подключиться к интернету.",
    ),
    "domainExitGroupOverlaps": MessageLookupByLibrary.simpleMessage(
      "Выходная группа пересекается с входными узлами. Выберите отдельную выходную группу или один узел.",
    ),
    "domainExitHealthy": MessageLookupByLibrary.simpleMessage(
      "Выходной узел доступен.",
    ),
    "domainExitIpSeeFinal": MessageLookupByLibrary.simpleMessage(
      "Это последний переход. Его публичный IP указан ниже в результате наблюдения выхода всей цепочки.",
    ),
    "domainExitRole": MessageLookupByLibrary.simpleMessage("Выходной узел"),
    "domainExplicitHops": MessageLookupByLibrary.simpleMessage(
      "Выберите конкретный узел для каждого перехода цепочки.",
    ),
    "domainFinalExit": MessageLookupByLibrary.simpleMessage(
      "Конечный выход цепочки",
    ),
    "domainFixUpstream": m44,
    "domainGoogleCheckFailed": m45,
    "domainGoogleConnected": MessageLookupByLibrary.simpleMessage(
      "Google доступен.",
    ),
    "domainGoogleRedirect": MessageLookupByLibrary.simpleMessage(
      "Google вернул перенаправление.",
    ),
    "domainGoogleRegionalRedirect": MessageLookupByLibrary.simpleMessage(
      "Google вернул региональное перенаправление.",
    ),
    "domainGroupStaticFilter": m46,
    "domainHealthChecking": MessageLookupByLibrary.simpleMessage(
      "Проверяется доступность сервисов.",
    ),
    "domainHealthHealthy": MessageLookupByLibrary.simpleMessage(
      "Все проверенные сервисы доступны.",
    ),
    "domainHealthLimited": MessageLookupByLibrary.simpleMessage(
      "Базовое подключение работает; некоторые сервисы не ответили вовремя.",
    ),
    "domainHealthUnavailable": MessageLookupByLibrary.simpleMessage(
      "Ошибка подключения или аутентификации.",
    ),
    "domainHealthUntested": MessageLookupByLibrary.simpleMessage(
      "Доступность ещё не проверена.",
    ),
    "domainHop1Entry": MessageLookupByLibrary.simpleMessage(
      "Переход 1 (вход / ретранслятор)",
    ),
    "domainHop2Exit": MessageLookupByLibrary.simpleMessage("Переход 2 (выход)"),
    "domainHop2Relay": MessageLookupByLibrary.simpleMessage(
      "Переход 2 (ретранслятор)",
    ),
    "domainHop3Exit": MessageLookupByLibrary.simpleMessage("Переход 3 (выход)"),
    "domainHopBlockedChain": m47,
    "domainHopRequired": m48,
    "domainHopReserved": m49,
    "domainHopUnavailable": m50,
    "domainHopsDuplicate": m51,
    "domainIndependentProbeRequired": MessageLookupByLibrary.simpleMessage(
      "Независимое определение не поддерживается (нужен отдельный loopback-зонд)",
    ),
    "domainInsightBoth": MessageLookupByLibrary.simpleMessage(
      "Обнаружены резкий рост задержки и серия сбоев.",
    ),
    "domainInsightFailures": MessageLookupByLibrary.simpleMessage(
      "Обнаружена внезапная серия сбоев.",
    ),
    "domainInsightInsufficient": MessageLookupByLibrary.simpleMessage(
      "Недостаточно данных для анализа корреляции",
    ),
    "domainInsightLatency": MessageLookupByLibrary.simpleMessage(
      "Обнаружено резкое ухудшение задержки.",
    ),
    "domainInsightNoCorrelation": MessageLookupByLibrary.simpleMessage(
      "Выраженной корреляции сбоев не обнаружено.",
    ),
    "domainInsightNodeCorrelation": m52,
    "domainInternalTunnel": MessageLookupByLibrary.simpleMessage(
      "Прямое наблюдение невозможно (передача внутри туннеля)",
    ),
    "domainIpBlockedByChain": MessageLookupByLibrary.simpleMessage(
      "Цепочка прервана; проверить выходной IP нельзя.",
    ),
    "domainIpNoData": MessageLookupByLibrary.simpleMessage(
      "Сервис публичного IP не вернул корректные данные.",
    ),
    "domainIpNotProbed": MessageLookupByLibrary.simpleMessage(
      "Публичный IP не проверялся.",
    ),
    "domainIpObserved": MessageLookupByLibrary.simpleMessage(
      "Публичный выходной IP определён через туннель всей цепочки.",
    ),
    "domainIpUnavailableReason": MessageLookupByLibrary.simpleMessage(
      "Передача по цепочке работает, но источник публичного IP не вернул корректные данные.",
    ),
    "domainIpUnavailableTransportOk": m53,
    "domainLandingEntryMissing": m54,
    "domainLegacyChainIncomplete": MessageLookupByLibrary.simpleMessage(
      "Старая конфигурация из трёх переходов неполна и сохранена без изменений. Проверьте вход, ретранслятор и выход.",
    ),
    "domainLegacyChainMigrationFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось преобразовать старую цепочку. Исходные настройки сохранены.",
    ),
    "domainName": MessageLookupByLibrary.simpleMessage("Домен"),
    "domainNameCollision": m55,
    "domainNoEntryDirectFallback": MessageLookupByLibrary.simpleMessage(
      "Список входных узлов пуст. Автоматический переход на прямое подключение запрещён.",
    ),
    "domainNoExit": MessageLookupByLibrary.simpleMessage(
      "Выходной узел не настроен.",
    ),
    "domainNoExitRelayWorks": MessageLookupByLibrary.simpleMessage(
      "Выходной узел не настроен. Цепочка работает до ретранслятора.",
    ),
    "domainNodeAuthFailed": m56,
    "domainNodeHandshakeFailed": m57,
    "domainNodeMissing": m58,
    "domainNodeTimeout": m59,
    "domainNotTested": MessageLookupByLibrary.simpleMessage("Не проверено"),
    "domainObserved": MessageLookupByLibrary.simpleMessage("Наблюдается"),
    "domainProbeCancelled": MessageLookupByLibrary.simpleMessage(
      "Проверка отменена.",
    ),
    "domainProbeCompleted": MessageLookupByLibrary.simpleMessage(
      "Проверка завершена",
    ),
    "domainProbeException": m60,
    "domainProbeTopologyInvalid": m61,
    "domainProfileNoNodes": MessageLookupByLibrary.simpleMessage(
      "В профиле нет доступных узлов; применить цепочку нельзя.",
    ),
    "domainProfileNodeMissing": m62,
    "domainProviderMissing": m63,
    "domainProxyCycle": m64,
    "domainRelayCheckHint": MessageLookupByLibrary.simpleMessage(
      "Проверьте узел ретрансляции и его настройки или выберите другой.",
    ),
    "domainRelayHealthy": MessageLookupByLibrary.simpleMessage(
      "Ретранслятор доступен.",
    ),
    "domainRelayIpHidden": MessageLookupByLibrary.simpleMessage(
      "Трафик ретранслятора остаётся внутри туннеля, поэтому его выходной IP нельзя наблюдать отдельно.",
    ),
    "domainRelayRole": MessageLookupByLibrary.simpleMessage(
      "Узел ретрансляции",
    ),
    "domainRequestNoResponse": MessageLookupByLibrary.simpleMessage(
      "Время ожидания запроса истекло или ответ не получен.",
    ),
    "domainResidentialAuthFailed": MessageLookupByLibrary.simpleMessage(
      "Прокси отклонил аутентификацию. Проверьте учётные данные и разрешения провайдера.",
    ),
    "domainResidentialCertificateError": MessageLookupByLibrary.simpleMessage(
      "Ошибка рукопожатия TLS или проверки сертификата.",
    ),
    "domainResidentialHosted": MessageLookupByLibrary.simpleMessage(
      "Прокси работает; источник данных относит выходной IP к дата-центру или прокси.",
    ),
    "domainResidentialInvalidInput": MessageLookupByLibrary.simpleMessage(
      "Некорректный адрес, порт или учётные данные. Имя и пароль SOCKS5 должны занимать по 1–255 байт UTF-8.",
    ),
    "domainResidentialInvalidResponse": MessageLookupByLibrary.simpleMessage(
      "Сервис определения выходного IP вернул некорректный ответ. Повторите попытку позже.",
    ),
    "domainResidentialMismatch": MessageLookupByLibrary.simpleMessage(
      "Прокси работает, но выходной IP отличается от ожидаемого.",
    ),
    "domainResidentialProtocolError": MessageLookupByLibrary.simpleMessage(
      "Некорректный ответ протокола прокси. Проверьте протокол и порт.",
    ),
    "domainResidentialTargetFailed": MessageLookupByLibrary.simpleMessage(
      "Прокси не удалось подключиться к тестовому ресурсу.",
    ),
    "domainResidentialTimeout": MessageLookupByLibrary.simpleMessage(
      "Время проверки истекло. Проверьте сеть или повторите попытку позже.",
    ),
    "domainResidentialUnreachable": MessageLookupByLibrary.simpleMessage(
      "Соединение не установлено или закрыто другой стороной. Проверка не завершена.",
    ),
    "domainResidentialUnsupported": MessageLookupByLibrary.simpleMessage(
      "Проверка поддерживает SOCKS5 и HTTP Basic. Для других протоколов используйте проверку узлов ядром.",
    ),
    "domainResidentialUsable": MessageLookupByLibrary.simpleMessage(
      "Прокси работает; выходной IP получен по HTTPS.",
    ),
    "domainRetryAttempt": m65,
    "domainRetryFailed": m66,
    "domainRetryWait": m67,
    "domainTargetAmazon": MessageLookupByLibrary.simpleMessage(
      "Международные покупки и платежи",
    ),
    "domainTargetCloudflare": MessageLookupByLibrary.simpleMessage(
      "Базовая сеть и подключение к CDN",
    ),
    "domainTargetGoogle": MessageLookupByLibrary.simpleMessage(
      "Поиск Google и основные сервисы",
    ),
    "domainTargetOpenai": MessageLookupByLibrary.simpleMessage(
      "ChatGPT и языковые модели",
    ),
    "domainTargetTiktok": MessageLookupByLibrary.simpleMessage(
      "Короткие видео и социальные сети",
    ),
    "domainTargetYoutube": MessageLookupByLibrary.simpleMessage(
      "Стриминг 4K и передача аудио и видео",
    ),
    "domainTargetsLimited": m68,
    "domainTargetsReachable": MessageLookupByLibrary.simpleMessage(
      "Тестовые ресурсы доступны. Доступ к аккаунтам и принадлежность IP к домашней сети нужно проверить отдельно.",
    ),
    "domainTargetsUnreachable": MessageLookupByLibrary.simpleMessage(
      "Ни один тестовый ресурс недоступен. Проверьте входной и выходной прокси; аккаунт и выход можно проверить в редакторе.",
    ),
    "domainThreeHop": MessageLookupByLibrary.simpleMessage(
      "Режим трёх переходов",
    ),
    "domainTooManyChains": MessageLookupByLibrary.simpleMessage(
      "Выходная группа создаст слишком много цепочек. Уменьшите группу или выберите один узел.",
    ),
    "domainTopologyValid": MessageLookupByLibrary.simpleMessage(
      "Топология цепочки корректна.",
    ),
    "domainTransportOkHint": MessageLookupByLibrary.simpleMessage(
      "Передача через прокси работает. Для просмотра публичного IP проверьте доступ к сервису определения IP.",
    ),
    "domainTwoHop": MessageLookupByLibrary.simpleMessage(
      "Режим двух переходов",
    ),
    "domainUnavailable": MessageLookupByLibrary.simpleMessage("Недоступно"),
    "domainUnconfigured": MessageLookupByLibrary.simpleMessage("Не настроено"),
    "domainUpstreamFailed": MessageLookupByLibrary.simpleMessage(
      "Предыдущий переход не работает; сквозное подключение невозможно.",
    ),
    "domainUpstreamInterrupted": m69,
    "domainWaitUpstream": MessageLookupByLibrary.simpleMessage(
      "Ожидание проверки предыдущих переходов…",
    ),
    "domainWarning": MessageLookupByLibrary.simpleMessage("Предупреждение"),
    "domainWarpApplyFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось применить настройки WARP. Повторите попытку.",
    ),
    "domainWarpCheckFailed": m70,
    "domainWarpDirectHint": MessageLookupByLibrary.simpleMessage(
      "Подключение к WARP напрямую из текущей сети, без входного прокси.",
    ),
    "domainWarpEntryEmpty": MessageLookupByLibrary.simpleMessage(
      "Список входных узлов WARP пуст.",
    ),
    "domainWarpEntryInvalid": m71,
    "domainWarpNameConflict": MessageLookupByLibrary.simpleMessage(
      "Созданное имя WARP конфликтует с существующей конфигурацией.",
    ),
    "domainWarpNeedConfig": MessageLookupByLibrary.simpleMessage(
      "Сначала создайте конфигурацию WARP.",
    ),
    "domainWarpRegistrationHttp": m72,
    "domainWarpRegistrationInvalid": MessageLookupByLibrary.simpleMessage(
      "Ответ регистрации WARP неполон. Исходные настройки сохранены.",
    ),
    "domainWarpRegistrationTimeout": MessageLookupByLibrary.simpleMessage(
      "Время регистрации WARP истекло. Проверьте сеть и повторите попытку.",
    ),
    "domainWarpServiceRequired": MessageLookupByLibrary.simpleMessage(
      "Запустите службу перед проверкой WARP.",
    ),
    "domainWarpStartFirst": MessageLookupByLibrary.simpleMessage(
      "Сначала запустите службу и включите WARP.",
    ),
    "domainWarpTunnelFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось подключить туннель WARP.",
    ),
    "doubleBounce": MessageLookupByLibrary.simpleMessage("Двойной отскок"),
    "downLabel": MessageLookupByLibrary.simpleMessage("Вниз"),
    "download": MessageLookupByLibrary.simpleMessage("Загрузка"),
    "downloadAndInstall": MessageLookupByLibrary.simpleMessage(
      "Скачать и установить",
    ),
    "dozeSuspend": MessageLookupByLibrary.simpleMessage("Поддержка Doze"),
    "dozeSuspendDesc": MessageLookupByLibrary.simpleMessage(
      "Синхронизация с режимом сна Android",
    ),
    "duplicateNodeSkipped": MessageLookupByLibrary.simpleMessage(
      "Пропущены дубликаты имён (имена должны быть уникальны)",
    ),
    "edit": MessageLookupByLibrary.simpleMessage("Редактировать"),
    "editTunnel": MessageLookupByLibrary.simpleMessage(
      "Изменить перенаправление",
    ),
    "emptyLandingTip": MessageLookupByLibrary.simpleMessage(
      "Резидентных узлов выхода пока нет. Вставьте распространённые форматы основных провайдеров резидентных IP (IPRoyal, LunaProxy, Oxylabs и другие) для импорта в один клик.",
    ),
    "emptyTip": m73,
    "enableChainProxy": MessageLookupByLibrary.simpleMessage(
      "Включить цепочку прокси",
    ),
    "enableChainProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Промежуточное подключение через входной узел к прокси выхода, обход сетевых ограничений с сохранением реального резидентного выхода",
    ),
    "enableCrashReport": MessageLookupByLibrary.simpleMessage("Анализ сбоев"),
    "enableCrashReportDesc": MessageLookupByLibrary.simpleMessage(
      "Отправка отчётов о сбоях при необходимости",
    ),
    "enableOverride": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение",
    ),
    "enableProfileChain": MessageLookupByLibrary.simpleMessage(
      "Включить цепной прокси для этой группы подписки",
    ),
    "enableProfileChainDesc": MessageLookupByLibrary.simpleMessage(
      "Поддерживает ретрансляцию через предпрокси и настройку финального прокси-выхода",
    ),
    "enableTraySpeed": MessageLookupByLibrary.simpleMessage("Скорость в трее"),
    "enableTraySpeedDesc": MessageLookupByLibrary.simpleMessage(
      "Отображение скорости отдачи и загрузки в строке меню",
    ),
    "enableUdpForwarding": MessageLookupByLibrary.simpleMessage(
      "Включить пересылку UDP",
    ),
    "enableUdpOverTcp": MessageLookupByLibrary.simpleMessage(
      "UDP через TCP (UoT)",
    ),
    "encryptBackup": MessageLookupByLibrary.simpleMessage(
      "Шифровать резервную копию",
    ),
    "encryptBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Зашифровать содержимое резервной копии с помощью AES-256-GCM. Пароль не сохраняется; при утере восстановление невозможно",
    ),
    "endpointIndependentNat": MessageLookupByLibrary.simpleMessage(
      "Улучшенный NAT",
    ),
    "endpointIndependentNatConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "Включение функции Endpoint-Independent NAT может незначительно снизить производительность. Рекомендуется включать её только в случае необходимости и если вы с ней знакомы.",
    ),
    "endpointIndependentNatDesc": MessageLookupByLibrary.simpleMessage(
      "Оптимизация работы UDP/P2P приложений",
    ),
    "entries": MessageLookupByLibrary.simpleMessage(" записей"),
    "exclude": MessageLookupByLibrary.simpleMessage("Скрыть из недавних"),
    "excludeChina": MessageLookupByLibrary.simpleMessage("Исключить Китай"),
    "excludeChinaDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешить QUIC-трафик Китая вместо полной блокировки",
    ),
    "excludeDesc": MessageLookupByLibrary.simpleMessage(
      "Скрыть приложение из недавних задач",
    ),
    "existsTip": m74,
    "exit": MessageLookupByLibrary.simpleMessage("Выход"),
    "expand": MessageLookupByLibrary.simpleMessage("Максимальная"),
    "experimental": MessageLookupByLibrary.simpleMessage("Экспериментальное"),
    "experimentalDesc": MessageLookupByLibrary.simpleMessage(
      "Экспериментальные настройки, используйте с осторожностью",
    ),
    "expirationTime": MessageLookupByLibrary.simpleMessage("Срок действия"),
    "expired": MessageLookupByLibrary.simpleMessage("Истекший"),
    "export": MessageLookupByLibrary.simpleMessage("Экспорт"),
    "exportFile": MessageLookupByLibrary.simpleMessage("Экспорт файла"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("Экспорт логов"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("Экспорт успешен"),
    "expressiveScheme": MessageLookupByLibrary.simpleMessage("Экспрессивный"),
    "externalController": MessageLookupByLibrary.simpleMessage(
      "Внешнее управление",
    ),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "Управление ядром через REST API",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("Внешняя ссылка"),
    "externalResources": MessageLookupByLibrary.simpleMessage(
      "Внешние ресурсы",
    ),
    "extraBackupInvalidProfile": MessageLookupByLibrary.simpleMessage(
      "Профиль не прошёл предварительную проверку конфигурации.",
    ),
    "extraBackupInvalidSettingsSchema": MessageLookupByLibrary.simpleMessage(
      "Сохранённые настройки не соответствуют поддерживаемому формату.",
    ),
    "extraBackupMissingAggregateSource": MessageLookupByLibrary.simpleMessage(
      "Отсутствует исходный профиль агрегированной конфигурации.",
    ),
    "extraBackupMissingBackground": MessageLookupByLibrary.simpleMessage(
      "Отсутствует пользовательский фон страницы.",
    ),
    "extraBackupMissingChainProfile": MessageLookupByLibrary.simpleMessage(
      "Цепочка ссылается на отсутствующий профиль.",
    ),
    "extraBackupMissingCurrentAggregate": MessageLookupByLibrary.simpleMessage(
      "Выбранная агрегированная конфигурация отсутствует.",
    ),
    "extraBackupMissingCurrentProfile": MessageLookupByLibrary.simpleMessage(
      "Выбранного профиля нет в этой резервной копии.",
    ),
    "extraBackupMissingCurrentScript": MessageLookupByLibrary.simpleMessage(
      "Выбранный скрипт отсутствует.",
    ),
    "extraBackupMissingDecryptionKey": MessageLookupByLibrary.simpleMessage(
      "Для зашифрованного профиля нет сохранённого ключа расшифровки.",
    ),
    "extraBackupMissingLocalProvider": MessageLookupByLibrary.simpleMessage(
      "Локальный файловый поставщик отсутствует по требуемому пути.",
    ),
    "extraBackupMissingOverrideProfile": MessageLookupByLibrary.simpleMessage(
      "Локальные переопределения узлов ссылаются на отсутствующий профиль.",
    ),
    "extraBackupMissingProfile": MessageLookupByLibrary.simpleMessage(
      "Отсутствует содержимое профиля.",
    ),
    "extraBackupMissingScript": MessageLookupByLibrary.simpleMessage(
      "Отсутствует содержимое скрипта; полное восстановление невозможно.",
    ),
    "extraBrandAqua": MessageLookupByLibrary.simpleMessage("Аква"),
    "extraBrandBlueNight": MessageLookupByLibrary.simpleMessage("Синяя ночь"),
    "extraBrandClassic": MessageLookupByLibrary.simpleMessage("Классический"),
    "extraBrandMinimalF": MessageLookupByLibrary.simpleMessage(
      "Минималистичная F",
    ),
    "extraBrandOfficial": MessageLookupByLibrary.simpleMessage("Официальный"),
    "extraBrandOrbitF": MessageLookupByLibrary.simpleMessage("Орбита F"),
    "extraBrandOutlineF": MessageLookupByLibrary.simpleMessage("Контурная F"),
    "extraBrandPremium": MessageLookupByLibrary.simpleMessage("Премиум"),
    "extraBrandSky": MessageLookupByLibrary.simpleMessage("Небо"),
    "extraBrandSpeed": MessageLookupByLibrary.simpleMessage("Скорость"),
    "extraBrandSunset": MessageLookupByLibrary.simpleMessage("Закат"),
    "fadingCircle": MessageLookupByLibrary.simpleMessage("Затухающий круг"),
    "fadingFour": MessageLookupByLibrary.simpleMessage("Затухающие точки"),
    "failover": MessageLookupByLibrary.simpleMessage("Аварийное переключение"),
    "failoverEnableFirst": MessageLookupByLibrary.simpleMessage(
      "Сначала включите цепочку прокси",
    ),
    "failoverFailed": m75,
    "failoverInProgress": MessageLookupByLibrary.simpleMessage(
      "Выполняется аварийное переключение...",
    ),
    "failoverManualHint": MessageLookupByLibrary.simpleMessage(
      "При обнаружении сбоя цепочки можно вручную переключиться на резервный узел",
    ),
    "failoverNoCandidates": MessageLookupByLibrary.simpleMessage(
      "Резервные кандидаты ещё не настроены",
    ),
    "failoverNoCandidatesAdvice": MessageLookupByLibrary.simpleMessage(
      "Добавьте резервного кандидата хотя бы для одной роли выше и повторите попытку",
    ),
    "failoverSuccess": m76,
    "failoverTrigger": MessageLookupByLibrary.simpleMessage(
      "Переключить сейчас",
    ),
    "failoverTriggerReason": MessageLookupByLibrary.simpleMessage(
      "Пользователь запустил переключение вручную",
    ),
    "fakeIpFilterMode": MessageLookupByLibrary.simpleMessage(
      "Режим фильтрации FakeIP",
    ),
    "fakeIpFilterModeDesc": MessageLookupByLibrary.simpleMessage(
      "Указать режим фильтрации FakeIP",
    ),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Фильтр FakeIP"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Диапазон FakeIP"),
    "fakeipRangeV6": MessageLookupByLibrary.simpleMessage("Диапазон FakeIPv6"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("Время жизни FakeIP"),
    "fallback": MessageLookupByLibrary.simpleMessage("Резервный DNS"),
    "fallbackConcurrent": MessageLookupByLibrary.simpleMessage(
      "Параллельный опрос резервного DNS",
    ),
    "fallbackConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Одновременный опрос основного и резервного DNS",
    ),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Обычно используются зарубежные DNS",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage(
      "Фильтр резервного DNS",
    ),
    "fcmOptimization": MessageLookupByLibrary.simpleMessage("Оптимизация FCM"),
    "fcmOptimizationDesc": MessageLookupByLibrary.simpleMessage(
      "Повышает стабильность FCM при прямом подключении",
    ),
    "fcmTip": MessageLookupByLibrary.simpleMessage(
      "FCM зависит от устройства. Для точных результатов отключите \'Разрешить обход VPN\'",
    ),
    "fidelityScheme": MessageLookupByLibrary.simpleMessage("Высокая точность"),
    "fieldAbuse": MessageLookupByLibrary.simpleMessage(
      "Жалобы на злоупотребление",
    ),
    "fieldAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "fieldBlocklists": MessageLookupByLibrary.simpleMessage("Чёрные списки"),
    "fieldMarkers": MessageLookupByLibrary.simpleMessage("Маркеры риска"),
    "fieldNativeType": MessageLookupByLibrary.simpleMessage("Нативный IP"),
    "fieldScenarios": MessageLookupByLibrary.simpleMessage(
      "Оценки по сценариям",
    ),
    "fieldScore": MessageLookupByLibrary.simpleMessage("Оценка чистоты"),
    "fieldUnknownNotes": MessageLookupByLibrary.simpleMessage("Неизвестности"),
    "fieldUsageType": MessageLookupByLibrary.simpleMessage("Тип использования"),
    "file": MessageLookupByLibrary.simpleMessage("Файл"),
    "fileDesc": MessageLookupByLibrary.simpleMessage(
      "Загрузить файл конфигурации",
    ),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage(
      "Файл изменён. Сохранить изменения?",
    ),
    "filterAll": MessageLookupByLibrary.simpleMessage("Все"),
    "filterError": MessageLookupByLibrary.simpleMessage("Сбой/не проверено"),
    "filterHealthy": MessageLookupByLibrary.simpleMessage("Только рабочие"),
    "filterSystemApp": MessageLookupByLibrary.simpleMessage(
      "Скрыть системные приложения",
    ),
    "findProcessMode": MessageLookupByLibrary.simpleMessage(
      "Определение процессов",
    ),
    "findProcessModeDesc": MessageLookupByLibrary.simpleMessage(
      "Включить определение процессов",
    ),
    "flagged": MessageLookupByLibrary.simpleMessage("Помечен"),
    "followMainSelector": MessageLookupByLibrary.simpleMessage(
      "Следовать текущей группе выбора узла (рекомендуется)",
    ),
    "fontFamily": MessageLookupByLibrary.simpleMessage("Шрифт"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage(
      "Принудительное сопоставление DNS",
    ),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "Принудительно сопоставлять результаты DNS-запросов с соединениями",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage(
      "Принудительный сниффинг доменов",
    ),
    "forceGCDesc": MessageLookupByLibrary.simpleMessage(
      "Выполнить сброс мусора ядра? Экспериментально, используйте с осторожностью",
    ),
    "forceGCTitle": MessageLookupByLibrary.simpleMessage("Очистка кеша ядра"),
    "formatError": MessageLookupByLibrary.simpleMessage("Проверьте формат"),
    "fourColumns": MessageLookupByLibrary.simpleMessage("4 колонки"),
    "fruitSaladScheme": MessageLookupByLibrary.simpleMessage("Фруктовый микс"),
    "general": MessageLookupByLibrary.simpleMessage("Общие"),
    "generalCardCoreDesc": MessageLookupByLibrary.simpleMessage(
      "Ядро продолжит слушать адрес обратной петли, даже если внешний контроллер выключен.",
    ),
    "generalCardCoreTitle": MessageLookupByLibrary.simpleMessage(
      "Всегда включать локальный контроллер",
    ),
    "generalDesc": MessageLookupByLibrary.simpleMessage(
      "Изменить глобальные настройки",
    ),
    "generalKeepService": MessageLookupByLibrary.simpleMessage(
      "Не гасить сервис при перезапуске ядра",
    ),
    "generalKeepServiceDesc": MessageLookupByLibrary.simpleMessage(
      "Выкл.: сервис следует за ядром, в уведомлении кратко «отключено»",
    ),
    "generateFromPrivateKey": MessageLookupByLibrary.simpleMessage(
      "Создать из приватного ключа",
    ),
    "generateSecret": MessageLookupByLibrary.simpleMessage("Сгенерировать"),
    "geoData": MessageLookupByLibrary.simpleMessage("Геоданные"),
    "geodataLoader": MessageLookupByLibrary.simpleMessage(
      "Экономия памяти GEO",
    ),
    "geodataLoaderDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать загрузчик GEO с низким потреблением памяти",
    ),
    "geodataUse": MessageLookupByLibrary.simpleMessage("Загрузка GEO"),
    "geoipCode": MessageLookupByLibrary.simpleMessage("Код GeoIP"),
    "getOriginRules": MessageLookupByLibrary.simpleMessage(
      "Получить исходные правила",
    ),
    "global": MessageLookupByLibrary.simpleMessage("Глобально"),
    "go": MessageLookupByLibrary.simpleMessage("Перейти"),
    "goDownload": MessageLookupByLibrary.simpleMessage("Перейти к загрузке"),
    "groupName": MessageLookupByLibrary.simpleMessage("Название группы"),
    "harmonyFont": MessageLookupByLibrary.simpleMessage("Исправление шрифта"),
    "harmonyFontDesc": MessageLookupByLibrary.simpleMessage(
      "Встроенный шрифт для исправления отображения",
    ),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage(
      "Кэшировать изменения?",
    ),
    "healthCheck": MessageLookupByLibrary.simpleMessage("Проверка доступности"),
    "healthCheckAll": MessageLookupByLibrary.simpleMessage("Полная проверка"),
    "healthCheckTimeout": MessageLookupByLibrary.simpleMessage(
      "Таймаут проверки",
    ),
    "healthCheckTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "Таймаут проверки работоспособности узлов",
    ),
    "healthError": MessageLookupByLibrary.simpleMessage("Сбой и недоступен"),
    "healthHealthy": MessageLookupByLibrary.simpleMessage("Работает"),
    "healthReport": MessageLookupByLibrary.simpleMessage(
      "Отчёт о подключении резидентного IP",
    ),
    "healthUntested": MessageLookupByLibrary.simpleMessage("Не проверено"),
    "healthWarning": MessageLookupByLibrary.simpleMessage("Частично ограничен"),
    "heapObjects": MessageLookupByLibrary.simpleMessage("Объекты в куче"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage(
      "Скрыть узлы с тайм-аутом",
    ),
    "hideTimeoutProxiesDesc": MessageLookupByLibrary.simpleMessage(
      "Не показывать узлы, у которых последняя проверка задержки завершилась тайм-аутом",
    ),
    "highPriority": MessageLookupByLibrary.simpleMessage("Высокий приоритет"),
    "highPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "Повысить приоритет процесса приложения и ядра",
    ),
    "highRefreshRate": MessageLookupByLibrary.simpleMessage(
      "Высокая частота обновления",
    ),
    "highRefreshRateDesc": MessageLookupByLibrary.simpleMessage(
      "Включить поддержку максимальной частоты обновления устройства",
    ),
    "hop": MessageLookupByLibrary.simpleMessage("Переход"),
    "host": MessageLookupByLibrary.simpleMessage("Хост"),
    "hostsDesc": MessageLookupByLibrary.simpleMessage(
      "Добавить hosts к текущей конфигурации",
    ),
    "hotkeyBindingFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось назначить сочетание клавиш. Проверьте конфликты и ограничения рабочего стола.",
    ),
    "hotkeyConflict": MessageLookupByLibrary.simpleMessage(
      "Конфликт горячих клавиш",
    ),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage(
      "Управление горячими клавишами",
    ),
    "hotkeyManagementDesc": MessageLookupByLibrary.simpleMessage(
      "Управление приложением с клавиатуры",
    ),
    "hours": m77,
    "httpPortSniffer": MessageLookupByLibrary.simpleMessage(
      "HTTP порты сниффера",
    ),
    "icmpForwarding": MessageLookupByLibrary.simpleMessage("Пересылка ICMP"),
    "icmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "Включить поддержку ICMP Ping",
    ),
    "icon": MessageLookupByLibrary.simpleMessage("Иконка"),
    "iconConfiguration": MessageLookupByLibrary.simpleMessage(
      "Настройка иконки",
    ),
    "iconStyle": MessageLookupByLibrary.simpleMessage("Стиль иконок"),
    "import": MessageLookupByLibrary.simpleMessage("Импорт"),
    "importFailed": MessageLookupByLibrary.simpleMessage("Ошибка импорта"),
    "importFile": MessageLookupByLibrary.simpleMessage("Импорт из файла"),
    "importFromCode": MessageLookupByLibrary.simpleMessage("Импорт из кода"),
    "importFromURL": MessageLookupByLibrary.simpleMessage("Импорт из URL"),
    "importShareLinks": MessageLookupByLibrary.simpleMessage(
      "Импортировать ссылки",
    ),
    "importSuccessCount": m78,
    "importUrl": MessageLookupByLibrary.simpleMessage("Импорт по URL"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("Бессрочно"),
    "inheritDefaultDialer": MessageLookupByLibrary.simpleMessage(
      "Наследовать глобальный переход по умолчанию",
    ),
    "init": MessageLookupByLibrary.simpleMessage("Инициализация"),
    "injectionAuto": MessageLookupByLibrary.simpleMessage("Автоматически"),
    "injectionCustom": MessageLookupByLibrary.simpleMessage("Вручную"),
    "injectionGroups": MessageLookupByLibrary.simpleMessage("Целевые группы"),
    "injectionGroupsHint": MessageLookupByLibrary.simpleMessage(
      "Только для этого профиля. Чтобы не добавлять прокси в группы, снимите все отметки и подтвердите выбор.",
    ),
    "injectionNone": MessageLookupByLibrary.simpleMessage("Не добавлять"),
    "inputCorrectHotkey": MessageLookupByLibrary.simpleMessage(
      "Введите корректное сочетание клавиш",
    ),
    "inputProxyTextHint": MessageLookupByLibrary.simpleMessage(
      "Вставьте данные резидентного IP, например:\n198.51.100.1:8000:username:password\nили socks5://user:pass@198.51.100.1:8000\nПоддерживается вставка нескольких строк сразу",
    ),
    "installPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Разрешите Fluxora устанавливать приложения в системных настройках и повторите попытку",
    ),
    "installTime": MessageLookupByLibrary.simpleMessage("Время установки"),
    "installerHelperStateUnknown": MessageLookupByLibrary.simpleMessage(
      "Установка остановлена: не удалось прочитать конфигурацию существующей вспомогательной службы Fluxora. Файлы не были скопированы.",
    ),
    "installerLegacyHelperDetected": m79,
    "installerManagedHelperDetected": MessageLookupByLibrary.simpleMessage(
      "Установщик не может обновить существующую защищённую вспомогательную службу Fluxora. Установка остановлена до копирования файлов.\n\nИсполняемый файл службы:",
    ),
    "installerRemoveUserDataPrompt": MessageLookupByLibrary.simpleMessage(
      "Удалить все пользовательские данные?\n\nБудут удалены:\n• Файлы конфигурации\n• Профили и подписки\n• Настройки и предпочтения\n• Записи реестра\n\nЭто действие нельзя отменить.",
    ),
    "installerShuttingDownRunningApp": m80,
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("Умный выбор"),
    "internet": MessageLookupByLibrary.simpleMessage("Интернет"),
    "interval": MessageLookupByLibrary.simpleMessage("Интервал"),
    "intranetAndGateway": MessageLookupByLibrary.simpleMessage(
      "Интранет и шлюз",
    ),
    "intranetIP": MessageLookupByLibrary.simpleMessage("Локальный IP"),
    "invalidIpFormat": MessageLookupByLibrary.simpleMessage(
      "Неверный формат IP или CIDR",
    ),
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP-адрес"),
    "ipCheckCoreNotReady": MessageLookupByLibrary.simpleMessage(
      "Ядро не готово",
    ),
    "ipCheckTimeout": MessageLookupByLibrary.simpleMessage("Узел не отвечает"),
    "ipClickBehavior": MessageLookupByLibrary.simpleMessage(
      "Режим отображения",
    ),
    "ipInfoFieldsTitle": MessageLookupByLibrary.simpleMessage(
      "Отображаемые сведения",
    ),
    "ipPrivacyProtection": MessageLookupByLibrary.simpleMessage("Скрыть IP"),
    "ipRiskAbuse": MessageLookupByLibrary.simpleMessage(
      "Жалобы на злоупотребления",
    ),
    "ipRiskBlocklists": MessageLookupByLibrary.simpleMessage("Чёрные списки"),
    "ipRiskBogon": MessageLookupByLibrary.simpleMessage(
      "Зарезервированный адрес",
    ),
    "ipRiskEnable": MessageLookupByLibrary.simpleMessage("Включить запрос"),
    "ipRiskFactors": MessageLookupByLibrary.simpleMessage("Факторы оценки"),
    "ipRiskFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось выполнить запрос",
    ),
    "ipRiskFieldsTitle": MessageLookupByLibrary.simpleMessage(
      "Настройка полей",
    ),
    "ipRiskHosting": MessageLookupByLibrary.simpleMessage("Хостинг/ЦОД"),
    "ipRiskIntel": MessageLookupByLibrary.simpleMessage("IP-репутация"),
    "ipRiskLimits": MessageLookupByLibrary.simpleMessage(
      "Что эти данные не показывают",
    ),
    "ipRiskMobile": MessageLookupByLibrary.simpleMessage("Мобильная сеть"),
    "ipRiskNativeType": MessageLookupByLibrary.simpleMessage("Нативный IP"),
    "ipRiskNoPublicReport": MessageLookupByLibrary.simpleMessage(
      "Для этого адреса отчёт IPure без авторизации недоступен.",
    ),
    "ipRiskNotFlagged": MessageLookupByLibrary.simpleMessage("Не обнаружено"),
    "ipRiskOpenReport": MessageLookupByLibrary.simpleMessage(
      "Открыть полный отчёт",
    ),
    "ipRiskPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "При запросе IP-адрес передаётся IPure / IPQuery.",
    ),
    "ipRiskProxy": MessageLookupByLibrary.simpleMessage("Прокси"),
    "ipRiskPublicReportNote": MessageLookupByLibrary.simpleMessage(
      "Общедоступные признаки риска получены. Оценки чистоты и сценариев не предоставлены.",
    ),
    "ipRiskRateLimited": MessageLookupByLibrary.simpleMessage(
      "Достигнут лимит запросов. Повторите попытку позже.",
    ),
    "ipRiskRelay": MessageLookupByLibrary.simpleMessage("Ретранслятор"),
    "ipRiskScenarios": MessageLookupByLibrary.simpleMessage(
      "Оценки по сценариям",
    ),
    "ipRiskScore": MessageLookupByLibrary.simpleMessage(
      "Оценка чистоты источника",
    ),
    "ipRiskSearchEngineBot": MessageLookupByLibrary.simpleMessage(
      "Поисковый бот",
    ),
    "ipRiskStale": MessageLookupByLibrary.simpleMessage(
      "Устаревшие данные (не в реальном времени)",
    ),
    "ipRiskTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipRiskUnknownNotes": MessageLookupByLibrary.simpleMessage(
      "Неопределённые ограничения",
    ),
    "ipRiskVerdict": MessageLookupByLibrary.simpleMessage("Оценка источника"),
    "ipRiskVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipcidr": MessageLookupByLibrary.simpleMessage("IP/CIDR"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("Включить поддержку IPv6"),
    "ipv6InboundDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешить входящие IPv6",
    ),
    "isp": MessageLookupByLibrary.simpleMessage("Провайдер"),
    "itemsCount": m81,
    "jcLabel": MessageLookupByLibrary.simpleMessage(
      "Jc (число мусорных пакетов)",
    ),
    "juicityPassword": MessageLookupByLibrary.simpleMessage(
      "Пароль Juicity (введите UUID выше)",
    ),
    "just": MessageLookupByLibrary.simpleMessage("Только что"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage(
      "Интервал TCP keep-alive",
    ),
    "key": MessageLookupByLibrary.simpleMessage("Ключ"),
    "lanShareAddress": MessageLookupByLibrary.simpleMessage("Адрес для LAN"),
    "landingProxies": MessageLookupByLibrary.simpleMessage(
      "Резидентные узлы выхода",
    ),
    "landingProxyOptionCustom": MessageLookupByLibrary.simpleMessage(
      "✏️ Ввести имя узла прокси-выхода вручную...",
    ),
    "landingProxyOptionNone": MessageLookupByLibrary.simpleMessage(
      "Нет (использовать узел подписки как финальный выход)",
    ),
    "landingProxySectionDesc": MessageLookupByLibrary.simpleMessage(
      "Узел подписки выступает в роли ретранслятора предпрокси, а этот узел становится финальным выходом. Полезно для сокрытия IP аэропорта, обхода блокировок через WARP и разблокировки AI и стриминга.",
    ),
    "landingProxySectionTitle": MessageLookupByLibrary.simpleMessage(
      "2. Прокси-выход",
    ),
    "language": MessageLookupByLibrary.simpleMessage("Язык"),
    "lastEdit": MessageLookupByLibrary.simpleMessage(
      "Последнее редактирование",
    ),
    "layout": MessageLookupByLibrary.simpleMessage("Ширина"),
    "leftClickBehavior": MessageLookupByLibrary.simpleMessage("Действие ЛКМ"),
    "legacyBackup": MessageLookupByLibrary.simpleMessage(
      "Резервная копия старого формата",
    ),
    "light": MessageLookupByLibrary.simpleMessage("Светлая"),
    "limitedUnlock": MessageLookupByLibrary.simpleMessage("Только оригиналы"),
    "lineWrap": MessageLookupByLibrary.simpleMessage("Перенос строк"),
    "list": MessageLookupByLibrary.simpleMessage("Список"),
    "listen": MessageLookupByLibrary.simpleMessage("Прослушивание"),
    "local": MessageLookupByLibrary.simpleMessage("Локальное хранилище"),
    "localBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Резервное копирование данных в файл",
    ),
    "localFile": MessageLookupByLibrary.simpleMessage("Локальный файл"),
    "localIpLabel": MessageLookupByLibrary.simpleMessage("Локальный IP"),
    "localProxyOnly": MessageLookupByLibrary.simpleMessage(
      "Только локальный прокси",
    ),
    "localRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Восстановление из файла",
    ),
    "locate": MessageLookupByLibrary.simpleMessage("Найти"),
    "log": MessageLookupByLibrary.simpleMessage("Лог"),
    "logLevel": MessageLookupByLibrary.simpleMessage("Уровень логов"),
    "logcat": MessageLookupByLibrary.simpleMessage("Сбор логов"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("Показать раздел логов"),
    "logs": MessageLookupByLibrary.simpleMessage("Логи"),
    "logsDesc": MessageLookupByLibrary.simpleMessage("Просмотр логов"),
    "logsTest": MessageLookupByLibrary.simpleMessage("Тест логов"),
    "loopback": MessageLookupByLibrary.simpleMessage("Разблокировка UWP"),
    "loopbackDesc": MessageLookupByLibrary.simpleMessage(
      "Инструмент для разблокировки UWP loopback",
    ),
    "loopbackProtection": MessageLookupByLibrary.simpleMessage(
      "Защита от закольцовки",
    ),
    "loopbackProtectionDesc": MessageLookupByLibrary.simpleMessage(
      "Блокировать закольцованный трафик из-за ошибок сети",
    ),
    "loose": MessageLookupByLibrary.simpleMessage("Максимальная"),
    "manualAddNode": MessageLookupByLibrary.simpleMessage(
      "Добавить узел вручную",
    ),
    "manualEntry": MessageLookupByLibrary.simpleMessage("Ручной ввод"),
    "manualRefreshIp": MessageLookupByLibrary.simpleMessage("Обновить IP"),
    "maximize": MessageLookupByLibrary.simpleMessage("Развернуть"),
    "mediaUnlock": MessageLookupByLibrary.simpleMessage("Проверка доступности"),
    "mediaUnlockColorfulIcons": MessageLookupByLibrary.simpleMessage(
      "Показывать цветные значки по умолчанию",
    ),
    "mediaUnlockDetails": MessageLookupByLibrary.simpleMessage(
      "Детали проверки доступности",
    ),
    "mediaUnlockDisplaySettings": MessageLookupByLibrary.simpleMessage(
      "Настройки отображения",
    ),
    "mediaUnlockExtraDetails": MessageLookupByLibrary.simpleMessage(
      "Показывать больше сведений об IP",
    ),
    "mediaUnlockMiscSettings": MessageLookupByLibrary.simpleMessage(
      "Прочие настройки",
    ),
    "mediaUnlockPinnedSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Можно выбрать до 4 элементов для закрепления в виджете",
    ),
    "mediaUnlockRefreshOnNodeChange": MessageLookupByLibrary.simpleMessage(
      "Автообновление при смене узла",
    ),
    "mediaUnlockSelectLimit": MessageLookupByLibrary.simpleMessage(
      "Можно выбрать максимум 4 элемента",
    ),
    "mediaUnlocked": MessageLookupByLibrary.simpleMessage("Разблокировано"),
    "memoryAndRuntime": MessageLookupByLibrary.simpleMessage(
      "Память и среда выполнения",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("Память"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage(
      "Текущее значение памяти — это динамическое потребление стека ядра во время выполнения, а не полная статистика памяти приложения, только для справки.",
    ),
    "meshAddress": MessageLookupByLibrary.simpleMessage(
      "Локальный IPv4/CIDR (необязательно)",
    ),
    "meshAdvertiseTags": MessageLookupByLibrary.simpleMessage(
      "Рекламируемые теги (необязательно)",
    ),
    "meshAdvertiseTagsHint": MessageLookupByLibrary.simpleMessage(
      "Используйте tag:имя, по одному в строке или через запятую.",
    ),
    "meshApproval": MessageLookupByLibrary.simpleMessage(
      "Ожидается одобрение администратора",
    ),
    "meshAuthKey": MessageLookupByLibrary.simpleMessage(
      "Auth Key (необязательно)",
    ),
    "meshBackupBlocked": MessageLookupByLibrary.simpleMessage(
      "Настройки или подписки могут содержать ключи. Перед экспортом включите шифрование резервной копии.",
    ),
    "meshBindingInvalid": MessageLookupByLibrary.simpleMessage(
      "Привязка недоступна в текущем профиле. Измените подписку или группу.",
    ),
    "meshCleanupPending": MessageLookupByLibrary.simpleMessage(
      "Очистка идентичности ожидает следующего успешного применения конфигурации ядром.",
    ),
    "meshClearKey": MessageLookupByLibrary.simpleMessage(
      "Удалить сохранённый ключ",
    ),
    "meshConfirmDelete": MessageLookupByLibrary.simpleMessage(
      "Удалить локальный узел и его привязки?",
    ),
    "meshConfirmReset": MessageLookupByLibrary.simpleMessage(
      "Заменить идентификатор устройства и удалить его ключи? Может потребоваться повторное одобрение.",
    ),
    "meshConnected": MessageLookupByLibrary.simpleMessage(
      "Подключено к Tailnet",
    ),
    "meshConnecting": MessageLookupByLibrary.simpleMessage("Подключение"),
    "meshControlUrl": MessageLookupByLibrary.simpleMessage(
      "Сервер управления (HTTPS)",
    ),
    "meshCreate": MessageLookupByLibrary.simpleMessage("Добавить узел"),
    "meshCredentialError": MessageLookupByLibrary.simpleMessage(
      "Проверьте ключ, разблокируйте защищённое хранилище и повторите попытку.",
    ),
    "meshDenied": MessageLookupByLibrary.simpleMessage(
      "Контроллер отказал в доступе",
    ),
    "meshDevices": MessageLookupByLibrary.simpleMessage("Устройства"),
    "meshDisconnected": MessageLookupByLibrary.simpleMessage("Отключено"),
    "meshDnsNote": MessageLookupByLibrary.simpleMessage(
      "Используйте IP Tailnet. Системный частный DNS сохраняется; перехват MagicDNS отключён.",
    ),
    "meshDuplicate": MessageLookupByLibrary.simpleMessage("Дублировать узел"),
    "meshEasyInvalid": MessageLookupByLibrary.simpleMessage(
      "Проверьте имя сети, ключ, IPv4 и адрес TCP-пира.",
    ),
    "meshEasyNote": MessageLookupByLibrary.simpleMessage(
      "Один шифрованный TCP-пир с фиксированным IPv4. Без прослушивания портов и UDP-пиров.",
    ),
    "meshEmpty": MessageLookupByLibrary.simpleMessage(
      "Выберите сеть для первого локального узла.",
    ),
    "meshEnabled": MessageLookupByLibrary.simpleMessage("Включить этот узел"),
    "meshExit": MessageLookupByLibrary.simpleMessage(
      "Фиксированный выходной узел",
    ),
    "meshExitUnavailable": MessageLookupByLibrary.simpleMessage(
      "Фиксированный выходной узел недоступен. Выберите доступный узел вручную или используйте только Tailnet.",
    ),
    "meshFailed": MessageLookupByLibrary.simpleMessage("Ошибка подключения"),
    "meshFront": MessageLookupByLibrary.simpleMessage("Предварительный прокси"),
    "meshGroups": MessageLookupByLibrary.simpleMessage("Привязанные группы"),
    "meshHostname": MessageLookupByLibrary.simpleMessage("Имя устройства"),
    "meshInvalid": MessageLookupByLibrary.simpleMessage(
      "Проверьте имя, HTTPS-сервер, диапазоны подсетей и привязку.",
    ),
    "meshJoin": MessageLookupByLibrary.simpleMessage("Подключиться"),
    "meshJoined": MessageLookupByLibrary.simpleMessage("Подключено к сети"),
    "meshKeepKey": MessageLookupByLibrary.simpleMessage(
      "Оставьте пустым, чтобы сохранить текущий ключ.",
    ),
    "meshLeave": MessageLookupByLibrary.simpleMessage("Покинуть сеть"),
    "meshLogin": MessageLookupByLibrary.simpleMessage("Войти"),
    "meshLogout": MessageLookupByLibrary.simpleMessage("Выйти"),
    "meshNeedsLogin": MessageLookupByLibrary.simpleMessage("Требуется вход"),
    "meshNetworkId": MessageLookupByLibrary.simpleMessage(
      "ID сети (16 шестнадцатеричных цифр)",
    ),
    "meshNetworkName": MessageLookupByLibrary.simpleMessage("Имя сети"),
    "meshNetworkRoutes": MessageLookupByLibrary.simpleMessage("Маршруты сети"),
    "meshNetworkSecret": MessageLookupByLibrary.simpleMessage(
      "Секретный ключ сети",
    ),
    "meshNoCore": MessageLookupByLibrary.simpleMessage(
      "Запустите службу, чтобы проверить поддержку протоколов.",
    ),
    "meshNoDevices": MessageLookupByLibrary.simpleMessage(
      "Нет доступных устройств",
    ),
    "meshNoExit": MessageLookupByLibrary.simpleMessage("Только Tailnet"),
    "meshNoFront": MessageLookupByLibrary.simpleMessage(
      "Без предварительного прокси",
    ),
    "meshNodeId": MessageLookupByLibrary.simpleMessage("ID узла"),
    "meshOffline": MessageLookupByLibrary.simpleMessage("Не в сети"),
    "meshOnline": MessageLookupByLibrary.simpleMessage("В сети"),
    "meshOpenLogin": MessageLookupByLibrary.simpleMessage(
      "Открыть страницу входа",
    ),
    "meshOperationFailed": MessageLookupByLibrary.simpleMessage(
      "Ошибка операции. Проверьте привязки, предварительный прокси и данные входа, затем повторите.",
    ),
    "meshPeer": MessageLookupByLibrary.simpleMessage("Заданный TCP-пир"),
    "meshPeers": MessageLookupByLibrary.simpleMessage("Пиры"),
    "meshProfileCount": m82,
    "meshReset": MessageLookupByLibrary.simpleMessage("Сбросить идентичность"),
    "meshRoutes": MessageLookupByLibrary.simpleMessage(
      "Разрешённые подсети CIDR (по одной в строке)",
    ),
    "meshRoutesNote": MessageLookupByLibrary.simpleMessage(
      "Необязательно. Системные маршруты не добавляются. Только указанные подсети могут использовать этот узел.",
    ),
    "meshScope": MessageLookupByLibrary.simpleMessage(
      "Присоединение не гарантирует доступ ко всем устройствам. Действуют текущий режим прокси и правила.",
    ),
    "meshSingleActive": MessageLookupByLibrary.simpleMessage(
      "Включение этого узла отключит текущий узел сети. Продолжить?",
    ),
    "meshStartService": MessageLookupByLibrary.simpleMessage(
      "Для подключения запустите службу Fluxora.",
    ),
    "meshTailnetNote": MessageLookupByLibrary.simpleMessage(
      "Вход через браузер или по ключу. Можно задать выходной узел.",
    ),
    "meshTimeout": MessageLookupByLibrary.simpleMessage(
      "Время ожидания истекло. Можно повторить вручную.",
    ),
    "meshTitle": MessageLookupByLibrary.simpleMessage("Mesh-сеть"),
    "meshUnsupported": MessageLookupByLibrary.simpleMessage(
      "Эта сборка ядра не поддерживает протокол.",
    ),
    "meshWaitingPeer": MessageLookupByLibrary.simpleMessage("Ожидание пира"),
    "meshZeroInvalid": MessageLookupByLibrary.simpleMessage(
      "Укажите допустимый ID сети из 16 шестнадцатеричных цифр.",
    ),
    "meshZeroNote": MessageLookupByLibrary.simpleMessage(
      "Вход по ID сети. Может потребоваться одобрение контроллера. Системный адаптер не создаётся.",
    ),
    "messageTest": MessageLookupByLibrary.simpleMessage("Тест сообщения"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage(
      "Это тестовое сообщение.",
    ),
    "min": MessageLookupByLibrary.simpleMessage("Минимальная"),
    "minimize": MessageLookupByLibrary.simpleMessage("Свернуть"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage(
      "Сворачивать при выходе",
    ),
    "minimizeOnExitDesc": MessageLookupByLibrary.simpleMessage(
      "Изменить поведение при выходе",
    ),
    "minutes": m83,
    "mixedPort": MessageLookupByLibrary.simpleMessage("Смешанный порт"),
    "mode": MessageLookupByLibrary.simpleMessage("Режим"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("Монохром"),
    "months": m84,
    "more": MessageLookupByLibrary.simpleMessage("Подробности"),
    "moreIpInfo": MessageLookupByLibrary.simpleMessage(
      "Подробная информация об IP",
    ),
    "name": MessageLookupByLibrary.simpleMessage("Имя"),
    "nameSort": MessageLookupByLibrary.simpleMessage("По имени"),
    "nameserver": MessageLookupByLibrary.simpleMessage("Основной DNS"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Используется для разрешения доменов",
    ),
    "nameserverPolicy": MessageLookupByLibrary.simpleMessage("Политика DNS"),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "Указать политику DNS для конкретных доменов",
    ),
    "nativeAbout": MessageLookupByLibrary.simpleMessage("О Fluxora"),
    "nativeBringAllFront": MessageLookupByLibrary.simpleMessage(
      "Все окна на передний план",
    ),
    "nativeCapitalize": MessageLookupByLibrary.simpleMessage(
      "Первые буквы прописные",
    ),
    "nativeCheckDocument": MessageLookupByLibrary.simpleMessage(
      "Проверить документ сейчас",
    ),
    "nativeCheckGrammar": MessageLookupByLibrary.simpleMessage(
      "Проверять грамматику с правописанием",
    ),
    "nativeCheckTyping": MessageLookupByLibrary.simpleMessage(
      "Проверять правописание при вводе",
    ),
    "nativeCloseWindow": MessageLookupByLibrary.simpleMessage("Закрыть окно"),
    "nativeCorrectSpelling": MessageLookupByLibrary.simpleMessage(
      "Исправлять правописание автоматически",
    ),
    "nativeDataDetectors": MessageLookupByLibrary.simpleMessage(
      "Детекторы данных",
    ),
    "nativeFind": MessageLookupByLibrary.simpleMessage("Поиск"),
    "nativeFindNext": MessageLookupByLibrary.simpleMessage("Найти следующее"),
    "nativeFindPrevious": MessageLookupByLibrary.simpleMessage(
      "Найти предыдущее",
    ),
    "nativeFindReplace": MessageLookupByLibrary.simpleMessage(
      "Найти и заменить…",
    ),
    "nativeFindSelection": MessageLookupByLibrary.simpleMessage(
      "Искать выделенное",
    ),
    "nativeFullScreen": MessageLookupByLibrary.simpleMessage(
      "Войти в полноэкранный режим",
    ),
    "nativeHelp": MessageLookupByLibrary.simpleMessage("Справка"),
    "nativeHide": MessageLookupByLibrary.simpleMessage("Скрыть Fluxora"),
    "nativeHideOthers": MessageLookupByLibrary.simpleMessage(
      "Скрыть остальные",
    ),
    "nativeJumpSelection": MessageLookupByLibrary.simpleMessage(
      "Перейти к выделенному",
    ),
    "nativeLowerCase": MessageLookupByLibrary.simpleMessage("Строчные буквы"),
    "nativePasteMatch": MessageLookupByLibrary.simpleMessage(
      "Вставить с сохранением стиля",
    ),
    "nativeQuit": MessageLookupByLibrary.simpleMessage("Завершить Fluxora"),
    "nativeServices": MessageLookupByLibrary.simpleMessage("Службы"),
    "nativeShowAll": MessageLookupByLibrary.simpleMessage("Показать все"),
    "nativeShowSpelling": MessageLookupByLibrary.simpleMessage(
      "Показать правописание и грамматику",
    ),
    "nativeShowSubstitutions": MessageLookupByLibrary.simpleMessage(
      "Показать замены",
    ),
    "nativeSmartCopy": MessageLookupByLibrary.simpleMessage(
      "Смарт-копирование и вставка",
    ),
    "nativeSmartDashes": MessageLookupByLibrary.simpleMessage("Смарт-тире"),
    "nativeSmartLinks": MessageLookupByLibrary.simpleMessage("Смарт-ссылки"),
    "nativeSmartQuotes": MessageLookupByLibrary.simpleMessage("Смарт-кавычки"),
    "nativeSpeech": MessageLookupByLibrary.simpleMessage("Речь"),
    "nativeSpelling": MessageLookupByLibrary.simpleMessage("Правописание"),
    "nativeSpellingGrammar": MessageLookupByLibrary.simpleMessage(
      "Правописание и грамматика",
    ),
    "nativeStartSpeaking": MessageLookupByLibrary.simpleMessage(
      "Начать произнесение",
    ),
    "nativeStopSpeaking": MessageLookupByLibrary.simpleMessage(
      "Остановить произнесение",
    ),
    "nativeSubstitutions": MessageLookupByLibrary.simpleMessage("Замены"),
    "nativeTextReplacement": MessageLookupByLibrary.simpleMessage(
      "Замена текста",
    ),
    "nativeTransformations": MessageLookupByLibrary.simpleMessage(
      "Преобразования",
    ),
    "nativeUpperCase": MessageLookupByLibrary.simpleMessage("Прописные буквы"),
    "nativeView": MessageLookupByLibrary.simpleMessage("Вид"),
    "nativeWindow": MessageLookupByLibrary.simpleMessage("Окно"),
    "navBarHapticFeedback": MessageLookupByLibrary.simpleMessage(
      "Тактильная отдача",
    ),
    "navBarHapticFeedbackDesc": MessageLookupByLibrary.simpleMessage(
      "Вибрация при переключении нижней панели навигации",
    ),
    "navConnections": MessageLookupByLibrary.simpleMessage("Соединения"),
    "navTools": MessageLookupByLibrary.simpleMessage("Еще"),
    "network": MessageLookupByLibrary.simpleMessage("Сеть"),
    "networkDesc": MessageLookupByLibrary.simpleMessage("Настройки сети"),
    "networkDetection": MessageLookupByLibrary.simpleMessage("IP сети"),
    "networkDetectionUrl": MessageLookupByLibrary.simpleMessage(
      "URL определения сети",
    ),
    "networkErrorRetryLater": MessageLookupByLibrary.simpleMessage(
      "Ошибка сети, попробуйте позже",
    ),
    "networkEvidenceCaptureNewRequest": MessageLookupByLibrary.simpleMessage(
      "Создайте новый запрос в приложении и проверьте новое соединение.",
    ),
    "networkEvidenceChainFailed": MessageLookupByLibrary.simpleMessage(
      "Проверка цепочки сообщила об ошибке.",
    ),
    "networkEvidenceCode": MessageLookupByLibrary.simpleMessage(
      "Код диагностики",
    ),
    "networkEvidenceDirect": MessageLookupByLibrary.simpleMessage(
      "Наблюдаемый маршрут использует DIRECT.",
    ),
    "networkEvidenceInsufficient": MessageLookupByLibrary.simpleMessage(
      "Недостаточно данных, чтобы подтвердить маршрут этого соединения.",
    ),
    "networkEvidenceNoSnapshot": MessageLookupByLibrary.simpleMessage(
      "Снимок соединения не получен.",
    ),
    "networkEvidenceObserved": MessageLookupByLibrary.simpleMessage(
      "Путь соединения наблюдался; сквозная доступность не проверена.",
    ),
    "networkEvidenceRejected": MessageLookupByLibrary.simpleMessage(
      "По наблюдаемым данным политика отклонила это соединение.",
    ),
    "networkEvidenceReviewRule": MessageLookupByLibrary.simpleMessage(
      "Если это неожиданно, проверьте совпавшее правило.",
    ),
    "networkEvidenceSummary": MessageLookupByLibrary.simpleMessage(
      "Сетевые данные",
    ),
    "networkEvidenceTags": MessageLookupByLibrary.simpleMessage(
      "Метки свидетельств",
    ),
    "networkEvidenceTimeout": MessageLookupByLibrary.simpleMessage(
      "Время проверки цепочки истекло.",
    ),
    "networkFix": MessageLookupByLibrary.simpleMessage("Исправление сети"),
    "networkFixClearFlag": MessageLookupByLibrary.simpleMessage(
      "Сбросить локальную отметку",
    ),
    "networkFixConfirm": MessageLookupByLibrary.simpleMessage(
      "Изменить проверку подключения Windows для всех пользователей? Пробы DNS и веба, таймеры и опрос сохранятся после выхода. При отключении восстановятся лишь значения под управлением Fluxora.",
    ),
    "networkFixDenied": MessageLookupByLibrary.simpleMessage(
      "Доступ администратора отклонён или отменён.",
    ),
    "networkFixDesc": MessageLookupByLibrary.simpleMessage(
      "Исправляет значок сети в системе",
    ),
    "networkFixExternal": MessageLookupByLibrary.simpleMessage(
      "Изменения, сделанные вне Fluxora, сохранены.",
    ),
    "networkFixNoSnapshot": MessageLookupByLibrary.simpleMessage(
      "Исходные значения не сохранены. Настройки Windows не изменены.",
    ),
    "networkFixRecovery": MessageLookupByLibrary.simpleMessage(
      "Настройки изменились или применены частично. Восстановите оставшиеся изменения перед повтором.",
    ),
    "networkFixUnverified": MessageLookupByLibrary.simpleMessage(
      "Не удалось проверить параметры диагностики подключения Windows.",
    ),
    "networkInterface": MessageLookupByLibrary.simpleMessage("Интерфейс"),
    "networkLabel": MessageLookupByLibrary.simpleMessage("Транспорт"),
    "networkMatch": MessageLookupByLibrary.simpleMessage("Сопоставление сети"),
    "networkMatchHint": MessageLookupByLibrary.simpleMessage(
      "Введите IP или CIDR, максимум 2, через запятую",
    ),
    "networkSpeed": MessageLookupByLibrary.simpleMessage("Скорость сети"),
    "networkSpeedNotification": MessageLookupByLibrary.simpleMessage(
      "Скорость в уведомлениях",
    ),
    "networkSpeedNotificationDesc": MessageLookupByLibrary.simpleMessage(
      "Показывать скорость и подписку в панели уведомлений",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("Тип сети"),
    "neutralScheme": MessageLookupByLibrary.simpleMessage("Нейтральный"),
    "noAnimation": MessageLookupByLibrary.simpleMessage("По умолчанию"),
    "noBackupFileFound": MessageLookupByLibrary.simpleMessage(
      "Файл резервной копии не найден",
    ),
    "noData": MessageLookupByLibrary.simpleMessage("Нет данных"),
    "noHotKey": MessageLookupByLibrary.simpleMessage("Нет горячих клавиш"),
    "noIcon": MessageLookupByLibrary.simpleMessage("Без иконок"),
    "noInfo": MessageLookupByLibrary.simpleMessage("Нет информации"),
    "noInvalidProxies": MessageLookupByLibrary.simpleMessage(
      "Сейчас недоступных узлов нет",
    ),
    "noMoreInfoDesc": MessageLookupByLibrary.simpleMessage(
      "Нет дополнительной информации",
    ),
    "noNetwork": MessageLookupByLibrary.simpleMessage("Нет сети"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("Приложения без сети"),
    "noNodesInGroup": MessageLookupByLibrary.simpleMessage(
      "В этой группе пока нет узлов",
    ),
    "noNodesInGroupHint": MessageLookupByLibrary.simpleMessage(
      "Нажмите «Добавить узел вручную» в правом нижнем углу или «Массовый импорт ссылок» в правом верхнем углу",
    ),
    "noProfileInEffect": MessageLookupByLibrary.simpleMessage(
      "Активная конфигурация отсутствует",
    ),
    "noProxy": MessageLookupByLibrary.simpleMessage("Нет прокси"),
    "noProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Создайте или добавьте профиль",
    ),
    "noResolve": MessageLookupByLibrary.simpleMessage("Не разрешать IP"),
    "noStatusAvailable": MessageLookupByLibrary.simpleMessage(
      "Статус недоступен",
    ),
    "noUsageData": MessageLookupByLibrary.simpleMessage("Нет статистики"),
    "nodeAdded": m85,
    "nodeAllProtocols": MessageLookupByLibrary.simpleMessage("Все протоколы"),
    "nodeCleanUnavailable": MessageLookupByLibrary.simpleMessage(
      "Очистить недоступные конфигурации",
    ),
    "nodeCleanUnavailableConfirm": m86,
    "nodeCleanUnavailableNone": MessageLookupByLibrary.simpleMessage(
      "Нет неудачных узлов для очистки",
    ),
    "nodeCleanupDifferent": MessageLookupByLibrary.simpleMessage(
      "Сохранены разные настройки одного адреса",
    ),
    "nodeCleanupFailures": MessageLookupByLibrary.simpleMessage(
      "Требуются две неудачные проверки подряд",
    ),
    "nodeCleanupIdentical": MessageLookupByLibrary.simpleMessage(
      "Настройки одинаковы, кроме имени",
    ),
    "nodeCleanupKeep": MessageLookupByLibrary.simpleMessage("Оставить"),
    "nodeCleanupProtected": MessageLookupByLibrary.simpleMessage(
      "Сохранены узлы со ссылками или совпадающими именами",
    ),
    "nodeCleanupRenewal": MessageLookupByLibrary.simpleMessage(
      "Изменится только локальный профиль. Узлы из подписки могут вернуться после обновления.",
    ),
    "nodeClearResults": MessageLookupByLibrary.simpleMessage(
      "Очистить результаты",
    ),
    "nodeDelayAmbiguous": MessageLookupByLibrary.simpleMessage(
      "Неоднозначный источник · без записи",
    ),
    "nodeDelayEmpty": MessageLookupByLibrary.simpleMessage(
      "Проверок этой цели ещё нет",
    ),
    "nodeDelayHistory": MessageLookupByLibrary.simpleMessage(
      "История проверок · 30 мин",
    ),
    "nodeDelayInconclusive": MessageLookupByLibrary.simpleMessage(
      "Нет подтверждённого результата",
    ),
    "nodeDelayMedian": MessageLookupByLibrary.simpleMessage("Медиана"),
    "nodeDelaySamples": MessageLookupByLibrary.simpleMessage("Измерения"),
    "nodeDeleteDuplicates": MessageLookupByLibrary.simpleMessage(
      "Удалить дубликаты серверов",
    ),
    "nodeDeleteNoChange": MessageLookupByLibrary.simpleMessage(
      "Ни один узел не удалён (файл профиля не изменился)",
    ),
    "nodeDeleted": m87,
    "nodeDeletedCount": m88,
    "nodeDetailCancel": MessageLookupByLibrary.simpleMessage("Отмена"),
    "nodeDetailClose": MessageLookupByLibrary.simpleMessage("Закрыть"),
    "nodeDetailCopied": MessageLookupByLibrary.simpleMessage("Скопировано"),
    "nodeDetailCopyConfig": MessageLookupByLibrary.simpleMessage(
      "Копировать конфиг",
    ),
    "nodeDetailEdit": MessageLookupByLibrary.simpleMessage("Изменить"),
    "nodeDetailEditTitle": m89,
    "nodeDetailMissing": MessageLookupByLibrary.simpleMessage(
      "Исходный конфиг узла не найден — возможно, он из группы или заменён обновлением",
    ),
    "nodeDetailModified": MessageLookupByLibrary.simpleMessage("Изменено"),
    "nodeDetailRestore": MessageLookupByLibrary.simpleMessage(
      "Восстановить исходный",
    ),
    "nodeDetailRestored": MessageLookupByLibrary.simpleMessage(
      "Исходный конфиг восстановлен; перезапустите ядро",
    ),
    "nodeDetailSave": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "nodeDetailSaved": MessageLookupByLibrary.simpleMessage(
      "Сохранено; перезапустите ядро",
    ),
    "nodeDuplicatesDelete": m90,
    "nodeDuplicatesFound": m91,
    "nodeDuplicatesNone": MessageLookupByLibrary.simpleMessage(
      "Дубликатов серверов нет",
    ),
    "nodeExclusion": MessageLookupByLibrary.simpleMessage("Исключение узлов"),
    "nodeExclusionDesc": MessageLookupByLibrary.simpleMessage(
      "Исключить все узлы, соответствующие шаблону",
    ),
    "nodeExclusionPlaceholder": MessageLookupByLibrary.simpleMessage(
      "HK|Гонконг|🇭🇰",
    ),
    "nodeExport": MessageLookupByLibrary.simpleMessage("Экспорт узлов"),
    "nodeExportDone": MessageLookupByLibrary.simpleMessage("Скопировано"),
    "nodeExportEmpty": MessageLookupByLibrary.simpleMessage(
      "Ничего не выбрано",
    ),
    "nodeExportTitle": MessageLookupByLibrary.simpleMessage(
      "Экспортированные ссылки",
    ),
    "nodeManagement": m92,
    "nodeName": MessageLookupByLibrary.simpleMessage("Имя узла"),
    "nodeNameHint": m93,
    "nodeNameLabel": MessageLookupByLibrary.simpleMessage("Имя узла"),
    "nodeNoMatches": MessageLookupByLibrary.simpleMessage(
      "Нет подходящих узлов",
    ),
    "nodeOnlyFailed": MessageLookupByLibrary.simpleMessage("Только ошибки"),
    "nodeProtocol": MessageLookupByLibrary.simpleMessage("Протокол узла"),
    "nodeProviderReadOnly": MessageLookupByLibrary.simpleMessage(
      "Узел управляется источником подписки. Здесь доступны просмотр и экспорт; изменяйте и удаляйте узлы в источнике.",
    ),
    "nodeQualityHistory": MessageLookupByLibrary.simpleMessage(
      "Качество узла · 7 дней",
    ),
    "nodeSearchHint": MessageLookupByLibrary.simpleMessage(
      "Поиск по имени или серверу",
    ),
    "nodeSelectAll": MessageLookupByLibrary.simpleMessage("Выбрать все"),
    "nodeSortDefault": MessageLookupByLibrary.simpleMessage("По умолчанию"),
    "nodeSortDelay": MessageLookupByLibrary.simpleMessage("По задержке"),
    "nodeSortName": MessageLookupByLibrary.simpleMessage("По имени"),
    "nodeSortProtocol": MessageLookupByLibrary.simpleMessage("По протоколу"),
    "nodeStandaloneUnsupported": MessageLookupByLibrary.simpleMessage(
      "Core X не поддерживает отдельные узлы ShadowTLS и Juicity. Используйте ShadowTLS внутри совместимого узла. Импорт отменён.",
    ),
    "nodeTestAll": MessageLookupByLibrary.simpleMessage("Проверить все"),
    "nodeTestCancel": MessageLookupByLibrary.simpleMessage("Отменить тест"),
    "nodeTestUnavailable": MessageLookupByLibrary.simpleMessage(
      "Сначала примените эту подписку для URL-теста",
    ),
    "nodeTestingProgress": m94,
    "nodeUnsupportedLegacy": MessageLookupByLibrary.simpleMessage(
      "Отдельный протокол не поддерживается. Исправьте профиль или удалите узел.",
    ),
    "nodeUpdateSubscription": MessageLookupByLibrary.simpleMessage(
      "Обновить текущую подписку",
    ),
    "none": MessageLookupByLibrary.simpleMessage("Нет"),
    "notRecommended": MessageLookupByLibrary.simpleMessage("Не рекомендуется"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage(
      "Невозможно выбрать эту группу прокси",
    ),
    "notUnlocked": MessageLookupByLibrary.simpleMessage("Заблокировано"),
    "notificationHighPriority": MessageLookupByLibrary.simpleMessage(
      "Высокий приоритет",
    ),
    "notificationHighPriorityDesc": MessageLookupByLibrary.simpleMessage(
      "Установить высокий приоритет для панели уведомлений",
    ),
    "notificationHighPriorityTip": MessageLookupByLibrary.simpleMessage(
      "Уведомления с высоким приоритетом могут решить проблемы работы в фоне на некоторых кастомных прошивках. Если ваш VPN работает нормально, рекомендуется оставить выключенным. Включить?",
    ),
    "ntp": MessageLookupByLibrary.simpleMessage("NTP"),
    "ntpDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать службу времени NTP",
    ),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("Интервал обновления"),
    "ntpPort": MessageLookupByLibrary.simpleMessage("Порт NTP"),
    "ntpServer": MessageLookupByLibrary.simpleMessage("Сервер NTP"),
    "ntpStatus": MessageLookupByLibrary.simpleMessage("Статус NTP"),
    "ntpStatusDesc": MessageLookupByLibrary.simpleMessage(
      "Включить службу времени NTP",
    ),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Нет профиля, добавьте его",
    ),
    "nullTip": m95,
    "numberTip": m96,
    "obfsModeLabel": MessageLookupByLibrary.simpleMessage("Режим обфускации"),
    "obfsNoneOff": MessageLookupByLibrary.simpleMessage("Нет (выкл.)"),
    "officialCommunity": MessageLookupByLibrary.simpleMessage(
      "Официальное сообщество",
    ),
    "oneColumn": MessageLookupByLibrary.simpleMessage("1 колонка"),
    "onlinePanel": MessageLookupByLibrary.simpleMessage("Онлайн-панель"),
    "onlyIcon": MessageLookupByLibrary.simpleMessage("Только иконки"),
    "onlyOtherApps": MessageLookupByLibrary.simpleMessage("Только сторонние"),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage(
      "Только прокси-трафик",
    ),
    "onlyStatisticsProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Считать только трафик через прокси",
    ),
    "open": MessageLookupByLibrary.simpleMessage("Открыть"),
    "openDashboard": MessageLookupByLibrary.simpleMessage("Открыть Zashboard"),
    "openGateway": MessageLookupByLibrary.simpleMessage("Открыть шлюз"),
    "openSettings": MessageLookupByLibrary.simpleMessage("Открыть настройки"),
    "openSubscriptionWebsite": MessageLookupByLibrary.simpleMessage(
      "Открыть сайт подписки",
    ),
    "operatorOrAsn": MessageLookupByLibrary.simpleMessage("Организация / ASN"),
    "optionalDashboardDescription": MessageLookupByLibrary.simpleMessage(
      "Загружается при первом открытии веб-панели. Сохранённая копия доступна без подключения к сети.",
    ),
    "optionalMrsDescription": MessageLookupByLibrary.simpleMessage(
      "Необязательный набор правил. Загрузите заранее, чтобы использовать правила из набора без подключения к сети.",
    ),
    "optionalResourceFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить. Проверьте подключение и повторите попытку.",
    ),
    "optionalResourceReady": MessageLookupByLibrary.simpleMessage(
      "Загружено · доступно офлайн",
    ),
    "options": MessageLookupByLibrary.simpleMessage("Опции"),
    "other": MessageLookupByLibrary.simpleMessage("Другое"),
    "otherContributors": MessageLookupByLibrary.simpleMessage(
      "Другие участники (в случайном порядке)",
    ),
    "otherSettings": MessageLookupByLibrary.simpleMessage(
      "Расширенные инструменты",
    ),
    "otherSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка расширенных функций",
    ),
    "outboundMode": MessageLookupByLibrary.simpleMessage("Маршрутизация"),
    "override": MessageLookupByLibrary.simpleMessage("Переопределение"),
    "overrideDesc": MessageLookupByLibrary.simpleMessage(
      "Переопределение конфигурации прокси",
    ),
    "overrideDestination": MessageLookupByLibrary.simpleMessage(
      "Переопределить назначение",
    ),
    "overrideDestinationDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать результаты сниффинга для переопределения целевого адреса",
    ),
    "overrideDns": MessageLookupByLibrary.simpleMessage("Переопределить DNS"),
    "overrideDnsDesc": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение настроек DNS в конфигурации",
    ),
    "overrideExperimental": MessageLookupByLibrary.simpleMessage(
      "Переопределить экспериментальное",
    ),
    "overrideExperimentalDesc": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение экспериментальных настроек в конфигурации",
    ),
    "overrideInvalidTip": MessageLookupByLibrary.simpleMessage(
      "Не действует в режиме скрипта",
    ),
    "overrideNtp": MessageLookupByLibrary.simpleMessage("Переопределить NTP"),
    "overrideNtpDesc": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение настроек NTP в конфигурации",
    ),
    "overrideOriginRules": MessageLookupByLibrary.simpleMessage(
      "Переопределить исходные правила",
    ),
    "overrideSniffer": MessageLookupByLibrary.simpleMessage(
      "Переопределить сниффер",
    ),
    "overrideSnifferDesc": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение настроек сниффера в конфигурации",
    ),
    "overrideTestUrl": MessageLookupByLibrary.simpleMessage(
      "Переопределить конфигурацию",
    ),
    "overrideTunnel": MessageLookupByLibrary.simpleMessage(
      "Переопределить туннель",
    ),
    "overrideTunnelDesc": MessageLookupByLibrary.simpleMessage(
      "Включить переопределение настроек туннеля в конфигурации",
    ),
    "packageListPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Разрешение отклонено. Без доступа невозможно получить список приложений.",
    ),
    "packageListPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "Эта функция требует доступа к списку установленных приложений. Предоставить разрешение?",
    ),
    "palette": MessageLookupByLibrary.simpleMessage("Палитра"),
    "parseNoValidNode": MessageLookupByLibrary.simpleMessage(
      "Действительная информация о прокси не найдена. Проверьте формат",
    ),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("Сниффинг прямых IP"),
    "parsePureIpDesc": MessageLookupByLibrary.simpleMessage(
      "Разбирать соединения по чистому IP",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Пароль"),
    "passwordAuth": MessageLookupByLibrary.simpleMessage("Пароль"),
    "passwordMismatch": MessageLookupByLibrary.simpleMessage(
      "Пароли не совпадают",
    ),
    "paste": MessageLookupByLibrary.simpleMessage("Вставить"),
    "pasteFromClipboard": MessageLookupByLibrary.simpleMessage(
      "Вставить из буфера обмена",
    ),
    "peerPublicKey": MessageLookupByLibrary.simpleMessage("Открытый ключ пира"),
    "pickerLatency": MessageLookupByLibrary.simpleMessage("Задержка"),
    "pickerName": MessageLookupByLibrary.simpleMessage("Имя"),
    "pickerNoDelay": MessageLookupByLibrary.simpleMessage(
      "Задержек нет — до первого замера сортировка по имени",
    ),
    "pickerProbing": MessageLookupByLibrary.simpleMessage("Замер задержки…"),
    "pickerSmart": MessageLookupByLibrary.simpleMessage("Умный"),
    "pin": MessageLookupByLibrary.simpleMessage("Закрепить"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage(
      "Привяжите WebDAV",
    ),
    "pleaseCloseSystemProxyFirst": MessageLookupByLibrary.simpleMessage(
      "Сначала отключите системный прокси",
    ),
    "pleaseCloseTunFirst": MessageLookupByLibrary.simpleMessage(
      "Сначала отключите режим TUN",
    ),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage(
      "Введите название скрипта",
    ),
    "pleaseInputAdminPassword": MessageLookupByLibrary.simpleMessage(
      "Введите пароль администратора",
    ),
    "pleaseUploadFile": MessageLookupByLibrary.simpleMessage("Загрузите файл"),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "Загрузите корректный QR-код",
    ),
    "port": MessageLookupByLibrary.simpleMessage("Порт"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage(
      "Введите разные порты",
    ),
    "portFallback": MessageLookupByLibrary.simpleMessage(
      "Обход занятого порта",
    ),
    "portFallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать другой порт, если заданный уже занят",
    ),
    "portFallbackNotice": m97,
    "portFallbackNoticeSwitch": MessageLookupByLibrary.simpleMessage(
      "Уведомлять о смене порта",
    ),
    "portFallbackNoticeSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "Сообщать, когда занятый порт заменён другим на время сеанса",
    ),
    "portLabel": MessageLookupByLibrary.simpleMessage("Порт"),
    "portTip": m98,
    "powerSwitch": MessageLookupByLibrary.simpleMessage("Запуск"),
    "preProxyOptionCustom": MessageLookupByLibrary.simpleMessage(
      "✏️ Ввести имя узла предпрокси вручную...",
    ),
    "preProxyOptionNone": MessageLookupByLibrary.simpleMessage(
      "Нет (подключаться напрямую к узлу подписки)",
    ),
    "preProxySectionDesc": MessageLookupByLibrary.simpleMessage(
      "Перед тем как трафик попадёт на узел подписки, он сначала проходит туннель через узел предпрокси. Полезно для спасения заблокированных узлов.",
    ),
    "preProxySectionTitle": MessageLookupByLibrary.simpleMessage(
      "1. Предпрокси",
    ),
    "preferH3Desc": MessageLookupByLibrary.simpleMessage(
      "Приоритет HTTP/3 для DoH",
    ),
    "preparingInstall": MessageLookupByLibrary.simpleMessage(
      "Подготовка установщика",
    ),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("Нажмите клавиши"),
    "preventDnsLeak": MessageLookupByLibrary.simpleMessage(
      "Защита от утечки DNS",
    ),
    "preventDnsLeakDesc": MessageLookupByLibrary.simpleMessage(
      "DNS разрешается внутри туннеля, а резолверы роутера или провайдера заменяются публичными DoH.",
    ),
    "preventWebRtcLeak": MessageLookupByLibrary.simpleMessage(
      "Предотвратить утечку реального IP WebRTC",
    ),
    "preventWebRtcLeakDesc": MessageLookupByLibrary.simpleMessage(
      "Блокирует запросы STUN/TURN, предотвращая раскрытие реального публичного IP и обеспечивая безопасность зарубежных аккаунтов и кросс-бордер-электронной коммерции",
    ),
    "preview": MessageLookupByLibrary.simpleMessage("Предпросмотр"),
    "privateIp": MessageLookupByLibrary.simpleMessage(
      "Частный / локальный IP-адрес",
    ),
    "privateKey": MessageLookupByLibrary.simpleMessage("Приватный ключ"),
    "processNamesHint": MessageLookupByLibrary.simpleMessage(
      "Одно имя пакета или процесса в строке",
    ),
    "processNamesInvalid": MessageLookupByLibrary.simpleMessage(
      "Введите по одному имени пакета или процесса в строке, без запятых и управляющих символов.",
    ),
    "profile": MessageLookupByLibrary.simpleMessage("Профиль"),
    "profileAndRules": MessageLookupByLibrary.simpleMessage(
      "Профиль и правила",
    ),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage(
          "Введите корректный формат интервала",
        ),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("Введите интервал автообновления"),
    "profileChainChoose": MessageLookupByLibrary.simpleMessage("Выбрать узел"),
    "profileChainDeferredNode": MessageLookupByLibrary.simpleMessage(
      "Динамическая конфигурация; проверка при применении",
    ),
    "profileChainDialogTitle": m99,
    "profileChainDisabledHint": MessageLookupByLibrary.simpleMessage(
      "Выбор сохранён; цепочка не включается",
    ),
    "profileChainDraftPreview": MessageLookupByLibrary.simpleMessage(
      "Черновик маршрута",
    ),
    "profileChainEditorTitle": MessageLookupByLibrary.simpleMessage(
      "Настройки цепочки прокси",
    ),
    "profileChainEmpty": MessageLookupByLibrary.simpleMessage(
      "В профиле нет узлов. Сначала проверьте конфигурацию.",
    ),
    "profileChainEnableHint": MessageLookupByLibrary.simpleMessage(
      "Использовать выбранные вход и выход",
    ),
    "profileChainEnableTitle": MessageLookupByLibrary.simpleMessage(
      "Включить цепочку профиля",
    ),
    "profileChainGlobalOverride": MessageLookupByLibrary.simpleMessage(
      "Глобальная цепочка включена; настройки профиля сохраняются",
    ),
    "profileChainInactive": MessageLookupByLibrary.simpleMessage("Выключено"),
    "profileChainInvalidPath": MessageLookupByLibrary.simpleMessage(
      "В маршруте конфликтующие ссылки. Проверьте выбранные узлы.",
    ),
    "profileChainLandingRole": MessageLookupByLibrary.simpleMessage(
      "Выходной прокси",
    ),
    "profileChainLoading": MessageLookupByLibrary.simpleMessage(
      "Чтение узлов профиля…",
    ),
    "profileChainMissingNode": MessageLookupByLibrary.simpleMessage(
      "Узла больше нет в профиле. Выберите другой.",
    ),
    "profileChainPolicy": MessageLookupByLibrary.simpleMessage(
      "Группа политик",
    ),
    "profileChainPreRole": MessageLookupByLibrary.simpleMessage(
      "Входной прокси",
    ),
    "profileChainProxies": MessageLookupByLibrary.simpleMessage(
      "Прокси входа и выхода",
    ),
    "profileChainSaved": MessageLookupByLibrary.simpleMessage(
      "Настройки предпрокси и прокси-выхода сохранены",
    ),
    "profileChainSaving": MessageLookupByLibrary.simpleMessage(
      "Сохранение и применение…",
    ),
    "profileChainUnsaved": MessageLookupByLibrary.simpleMessage("Не сохранено"),
    "profileChainWarpEntry": MessageLookupByLibrary.simpleMessage(
      "Вход через WARP",
    ),
    "profileChainWarpExit": MessageLookupByLibrary.simpleMessage(
      "Выход через WARP",
    ),
    "profileChainWarpMissing": MessageLookupByLibrary.simpleMessage(
      "Сначала настройте ключ WARP",
    ),
    "profileDragSort": MessageLookupByLibrary.simpleMessage(
      "Сортировать перетаскиванием",
    ),
    "profileDragSortHint": MessageLookupByLibrary.simpleMessage(
      "Удерживайте и перетаскивайте карточку. Изменения сохраняются автоматически.",
    ),
    "profileFallbackFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось восстановить и предыдущую конфигурацию",
    ),
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "Конфигурация изменена. Отключить автообновление?",
    ),
    "profileImportFailed": m100,
    "profileManageNodes": MessageLookupByLibrary.simpleMessage(
      "Узлы: управление и добавление",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Введите имя профиля",
    ),
    "profileParseErrorDesc": MessageLookupByLibrary.simpleMessage(
      "Ошибка чтения профиля",
    ),
    "profileSkipCertVerifyHint": MessageLookupByLibrary.simpleMessage(
      "Только для загрузки этой подписки. Соединение может быть небезопасным.",
    ),
    "profileSortDone": MessageLookupByLibrary.simpleMessage("Готово"),
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Введите корректный URL профиля",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "Введите URL профиля",
    ),
    "profileUserAgent": MessageLookupByLibrary.simpleMessage(
      "User-Agent подписки",
    ),
    "profileUserAgentHint": MessageLookupByLibrary.simpleMessage(
      "По умолчанию (Fluxora)",
    ),
    "profileUserAgentInvalid": MessageLookupByLibrary.simpleMessage(
      "Введите одну строку печатных символов ASCII.",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("Профили"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("Сортировка профилей"),
    "progress": MessageLookupByLibrary.simpleMessage("Процесс"),
    "project": MessageLookupByLibrary.simpleMessage("Проект"),
    "protocol": MessageLookupByLibrary.simpleMessage("Протокол прокси"),
    "providerImportInterrupted": MessageLookupByLibrary.simpleMessage(
      "Импорт прерван. Исходный файл находится в .provider-recovery в каталоге данных приложения. Перезагрузите профиль и проверьте источник.",
    ),
    "providerImportUnsupported": MessageLookupByLibrary.simpleMessage(
      "Доступен импорт только проверяемых текстовых источников. Исходный файл сохранён.",
    ),
    "providerImportUnverified": MessageLookupByLibrary.simpleMessage(
      "Обновление не подтверждено. Перезагрузите профиль и проверьте источник.",
    ),
    "providers": MessageLookupByLibrary.simpleMessage("Провайдеры"),
    "provinceAndCity": MessageLookupByLibrary.simpleMessage(
      "Провинция / Город",
    ),
    "proxies": MessageLookupByLibrary.simpleMessage("Прокси"),
    "proxiesCount": MessageLookupByLibrary.simpleMessage("Прокси"),
    "proxiesSetting": MessageLookupByLibrary.simpleMessage("Настройки прокси"),
    "proxyChains": MessageLookupByLibrary.simpleMessage("Цепочка прокси"),
    "proxyCheckAuthNotRequired": MessageLookupByLibrary.simpleMessage(
      "Авторизация не требуется; пароль не проверен",
    ),
    "proxyCheckAuthRejected": MessageLookupByLibrary.simpleMessage(
      "Авторизация отклонена",
    ),
    "proxyCheckAuthUnknown": MessageLookupByLibrary.simpleMessage(
      "Авторизация не проверена",
    ),
    "proxyCheckAuthVerified": MessageLookupByLibrary.simpleMessage(
      "Авторизация: данные приняты",
    ),
    "proxyCheckCurrentRoute": MessageLookupByLibrary.simpleMessage(
      "Текущее подключение",
    ),
    "proxyCheckCurrentRouteHint": MessageLookupByLibrary.simpleMessage(
      "Подключается к прокси по действующим правилам и проверяет учётные данные и выход HTTPS. Отдельные звенья цепочки не проверяются.",
    ),
    "proxyCheckDirect": MessageLookupByLibrary.simpleMessage(
      "Прямое подключение",
    ),
    "proxyCheckDirectHint": MessageLookupByLibrary.simpleMessage(
      "Проверяет учётные данные и выход HTTPS напрямую, без входного узла.",
    ),
    "proxyCheckExit": MessageLookupByLibrary.simpleMessage("Выходной IP"),
    "proxyCheckInvalidAddress": MessageLookupByLibrary.simpleMessage(
      "Введите корректный сервер и порт (1–65535).",
    ),
    "proxyCheckResidentialUnknown": MessageLookupByLibrary.simpleMessage(
      "Принадлежность домашней сети: источник IP не подтвердил",
    ),
    "proxyCheckStartService": MessageLookupByLibrary.simpleMessage(
      "Запустите службу перед проверкой через текущее подключение.",
    ),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("Группа прокси"),
    "proxyGroupsCount": MessageLookupByLibrary.simpleMessage("Группы"),
    "proxyNameserver": MessageLookupByLibrary.simpleMessage("DNS для прокси"),
    "proxyNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "Используется для разрешения доменов прокси",
    ),
    "proxyPort": MessageLookupByLibrary.simpleMessage("Порт прокси"),
    "proxyPortDesc": MessageLookupByLibrary.simpleMessage(
      "Установить порт прослушивания Clash",
    ),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("Провайдеры прокси"),
    "proxyProvidersCount": MessageLookupByLibrary.simpleMessage(
      "Наборы прокси",
    ),
    "pskKey": MessageLookupByLibrary.simpleMessage(
      "Предварительный общий ключ PSK",
    ),
    "pulse": MessageLookupByLibrary.simpleMessage("Пульсация"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("Чистый чёрный"),
    "qrcode": MessageLookupByLibrary.simpleMessage("QR-код"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage(
      "Сканировать QR для получения профиля",
    ),
    "quicGoDisableEcn": MessageLookupByLibrary.simpleMessage(
      "Отключить ECN QUIC",
    ),
    "quicGoDisableEcnDesc": MessageLookupByLibrary.simpleMessage(
      "Отключить Explicit Congestion Notification для QUIC",
    ),
    "quicGoDisableGso": MessageLookupByLibrary.simpleMessage(
      "Отключить GSO QUIC",
    ),
    "quicGoDisableGsoDesc": MessageLookupByLibrary.simpleMessage(
      "Отключить Generic Segmentation Offload для QUIC",
    ),
    "quicPortSniffer": MessageLookupByLibrary.simpleMessage(
      "QUIC порты сниффера",
    ),
    "quickControlApplication": MessageLookupByLibrary.simpleMessage(
      "Открыть Fluxora",
    ),
    "quickControlCancelStart": MessageLookupByLibrary.simpleMessage(
      "Отменить подключение",
    ),
    "quickControlConfirmStop": MessageLookupByLibrary.simpleMessage(
      "Подтверждать остановку",
    ),
    "quickControlDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Диагностика",
    ),
    "quickControlInApp": MessageLookupByLibrary.simpleMessage(
      "На этой платформе открывается внутри Fluxora.",
    ),
    "quickControlLegacyClick": MessageLookupByLibrary.simpleMessage(
      "Сохранить прежнее поведение",
    ),
    "quickControlLinuxMenu": MessageLookupByLibrary.simpleMessage(
      "Клики по значку определяет среда рабочего стола. Откройте панель через меню или эту страницу.",
    ),
    "quickControlMenu": MessageLookupByLibrary.simpleMessage("Системное меню"),
    "quickControlMoreNodes": MessageLookupByLibrary.simpleMessage(
      "Другие узлы…",
    ),
    "quickControlProxyUnavailable": MessageLookupByLibrary.simpleMessage(
      "На этой платформе переключение системного прокси недоступно.",
    ),
    "quickControlRestore": MessageLookupByLibrary.simpleMessage(
      "Сбросить настройки панели",
    ),
    "quickControlSettings": MessageLookupByLibrary.simpleMessage(
      "Настройки быстрого управления",
    ),
    "quickControlShowDiagnostics": MessageLookupByLibrary.simpleMessage(
      "Показывать диагностику",
    ),
    "quickControlShowMode": MessageLookupByLibrary.simpleMessage(
      "Показывать режим прокси",
    ),
    "quickControlShowNode": MessageLookupByLibrary.simpleMessage(
      "Показывать выбор узла",
    ),
    "quickControlShowProxy": MessageLookupByLibrary.simpleMessage(
      "Показывать системный прокси",
    ),
    "quickControlShowSpeed": MessageLookupByLibrary.simpleMessage(
      "Показывать текущий трафик",
    ),
    "quickControlShowTun": MessageLookupByLibrary.simpleMessage(
      "Показывать переключатель TUN",
    ),
    "quickControlStopQuestion": MessageLookupByLibrary.simpleMessage(
      "Остановить текущее подключение?",
    ),
    "quickControlTileLongPress": MessageLookupByLibrary.simpleMessage(
      "Открывать панель при удержании плитки",
    ),
    "quickControlTileLongPressDescription":
        MessageLookupByLibrary.simpleMessage(
          "Если выключено, открывается приложение Fluxora.",
        ),
    "quickControlTitle": MessageLookupByLibrary.simpleMessage(
      "Быстрое управление",
    ),
    "quickControlUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Система не подтвердила изменение. Проверьте сведения о подключении.",
    ),
    "quickControlUnknown": MessageLookupByLibrary.simpleMessage(
      "Не подтверждено",
    ),
    "quickImport": MessageLookupByLibrary.simpleMessage("Умный быстрый импорт"),
    "quickImportDesc": MessageLookupByLibrary.simpleMessage(
      "Импорт в один клик из IP:порт:логин:пароль, ссылок и других распространённых форматов",
    ),
    "quickResponse": MessageLookupByLibrary.simpleMessage("Быстрый отклик"),
    "quickResponseDesc": MessageLookupByLibrary.simpleMessage(
      "Активно отключать соединения при изменении сети",
    ),
    "quickSwitch": MessageLookupByLibrary.simpleMessage("Быстрое переключение"),
    "r28AccessType": MessageLookupByLibrary.simpleMessage(
      "Определённые типы сети",
    ),
    "r28After": MessageLookupByLibrary.simpleMessage("После"),
    "r28Background": MessageLookupByLibrary.simpleMessage("В фоне"),
    "r28Before": MessageLookupByLibrary.simpleMessage("До"),
    "r28Bluetooth": MessageLookupByLibrary.simpleMessage("Bluetooth"),
    "r28Caution": MessageLookupByLibrary.simpleMessage(
      "Тип сети не подтверждает доступ в Интернет или передачу трафика через VPN.",
    ),
    "r28Checks": MessageLookupByLibrary.simpleMessage("Что можно проверить"),
    "r28ClearConfirm": MessageLookupByLibrary.simpleMessage(
      "Очистить историю сетевых событий этого сеанса приложения?",
    ),
    "r28Concurrent": MessageLookupByLibrary.simpleMessage(
      "Изменения в тот же период",
    ),
    "r28ConfigChange": MessageLookupByLibrary.simpleMessage(
      "Изменилась версия конфигурации",
    ),
    "r28ConnectionChange": MessageLookupByLibrary.simpleMessage(
      "Изменился результат проверки соединения",
    ),
    "r28Correlation": MessageLookupByLibrary.simpleMessage(
      "Связь свидетельств",
    ),
    "r28Detached": MessageLookupByLibrary.simpleMessage("Отключено"),
    "r28DirectlyObserved": MessageLookupByLibrary.simpleMessage(
      "Непосредственно наблюдалось",
    ),
    "r28DnsChange": MessageLookupByLibrary.simpleMessage(
      "Изменилось состояние DNS",
    ),
    "r28DnsFailure": MessageLookupByLibrary.simpleMessage(
      "Не удалось обновить частный DNS",
    ),
    "r28Empty": MessageLookupByLibrary.simpleMessage(
      "В этом сеансе нет записанных изменений сети.",
    ),
    "r28Ethernet": MessageLookupByLibrary.simpleMessage("Ethernet"),
    "r28EvidenceLevel": MessageLookupByLibrary.simpleMessage(
      "Уровень достоверности",
    ),
    "r28EvidenceSource": MessageLookupByLibrary.simpleMessage(
      "Источник свидетельства",
    ),
    "r28Facts": MessageLookupByLibrary.simpleMessage("Наблюдаемые факты"),
    "r28FilterAll": MessageLookupByLibrary.simpleMessage("Все"),
    "r28FilterDns": MessageLookupByLibrary.simpleMessage("DNS"),
    "r28FilterFailures": MessageLookupByLibrary.simpleMessage("Сбои"),
    "r28FilterNetwork": MessageLookupByLibrary.simpleMessage("Сеть"),
    "r28FilterRecovery": MessageLookupByLibrary.simpleMessage("Восстановление"),
    "r28FilterTunnel": MessageLookupByLibrary.simpleMessage("VPN / туннель"),
    "r28Foreground": MessageLookupByLibrary.simpleMessage("На переднем плане"),
    "r28Hidden": MessageLookupByLibrary.simpleMessage("Скрыто"),
    "r28HistoryLimit": MessageLookupByLibrary.simpleMessage(
      "Только текущий сеанс · до 200 событий",
    ),
    "r28Inactive": MessageLookupByLibrary.simpleMessage("Неактивно"),
    "r28Inconclusive": MessageLookupByLibrary.simpleMessage(
      "Нет однозначного результата",
    ),
    "r28Initial": MessageLookupByLibrary.simpleMessage("Первое наблюдение"),
    "r28LifecycleChange": MessageLookupByLibrary.simpleMessage(
      "Изменилось состояние приложения",
    ),
    "r28Missing": MessageLookupByLibrary.simpleMessage("Недостающие данные"),
    "r28Mobile": MessageLookupByLibrary.simpleMessage("Мобильная сеть"),
    "r28NetworkChange": MessageLookupByLibrary.simpleMessage(
      "Изменился сетевой доступ",
    ),
    "r28NetworkTypes": MessageLookupByLibrary.simpleMessage("Типы сети"),
    "r28NoCause": MessageLookupByLibrary.simpleMessage(
      "Совпадение по времени не доказывает причину.",
    ),
    "r28NoNetwork": MessageLookupByLibrary.simpleMessage("Нет сети"),
    "r28NoProbe": MessageLookupByLibrary.simpleMessage(
      "Дополнительные сетевые проверки не запускаются.",
    ),
    "r28NodeTest": MessageLookupByLibrary.simpleMessage(
      "Записана проверка узла",
    ),
    "r28NotComparable": MessageLookupByLibrary.simpleMessage(
      "Сравнение недоступно: данные отсутствуют, устарели или относятся к другой версии сети.",
    ),
    "r28NotMeasured": MessageLookupByLibrary.simpleMessage("Нет наблюдений"),
    "r28OtherNetwork": MessageLookupByLibrary.simpleMessage("Другая сеть"),
    "r28Overview": MessageLookupByLibrary.simpleMessage("Текущее окружение"),
    "r28Possible": MessageLookupByLibrary.simpleMessage("Возможная связь"),
    "r28Record": MessageLookupByLibrary.simpleMessage(
      "Записывать события сеанса",
    ),
    "r28RecordOff": MessageLookupByLibrary.simpleMessage(
      "Запись событий выключена.",
    ),
    "r28SafeReport": MessageLookupByLibrary.simpleMessage(
      "Отчёт содержит только категории событий и безопасные коды состояния. Сетевые идентификаторы, адреса, имена узлов и исходные ошибки исключены.",
    ),
    "r28ServiceChange": MessageLookupByLibrary.simpleMessage(
      "Изменилось состояние службы",
    ),
    "r28SessionChange": MessageLookupByLibrary.simpleMessage(
      "Сессия работы изменена",
    ),
    "r28SourceAndroid": MessageLookupByLibrary.simpleMessage(
      "Обратный вызов Android VPN",
    ),
    "r28SourceClient": MessageLookupByLibrary.simpleMessage("Клиент Fluxora"),
    "r28SourceConnectivity": MessageLookupByLibrary.simpleMessage(
      "Состояние системного подключения",
    ),
    "r28SourceCore": MessageLookupByLibrary.simpleMessage("Состояние Core"),
    "r28SourceDetection": MessageLookupByLibrary.simpleMessage(
      "Существующая проверка сети",
    ),
    "r28SystemReported": MessageLookupByLibrary.simpleMessage(
      "Сообщено системой",
    ),
    "r28TimedOut": MessageLookupByLibrary.simpleMessage(
      "Истекло время ожидания",
    ),
    "r28Timeline": MessageLookupByLibrary.simpleMessage("Последние изменения"),
    "r28Title": MessageLookupByLibrary.simpleMessage("Сетевое окружение"),
    "r28TunnelChange": MessageLookupByLibrary.simpleMessage(
      "Изменилось состояние VPN или туннеля",
    ),
    "r28Uncertain": MessageLookupByLibrary.simpleMessage("Неопределённо"),
    "r28Unknown": MessageLookupByLibrary.simpleMessage("Неизвестно"),
    "r28UnknownNetwork": MessageLookupByLibrary.simpleMessage(
      "Неизвестная сеть",
    ),
    "r28Vpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "r28Wifi": MessageLookupByLibrary.simpleMessage("Wi‑Fi"),
    "rainbowScheme": MessageLookupByLibrary.simpleMessage("Радуга"),
    "realTimeSpeed": MessageLookupByLibrary.simpleMessage("Текущая скорость"),
    "realityPublicKey": MessageLookupByLibrary.simpleMessage(
      "Открытый ключ REALITY",
    ),
    "reclaimableMemory": MessageLookupByLibrary.simpleMessage("К возврату"),
    "recovery": MessageLookupByLibrary.simpleMessage("Восстановить"),
    "recoveryAll": MessageLookupByLibrary.simpleMessage("Все данные"),
    "recoveryProfiles": MessageLookupByLibrary.simpleMessage("Только профили"),
    "recoveryStrategy": MessageLookupByLibrary.simpleMessage(
      "Режим восстановления",
    ),
    "recoveryStrategy_compatible": MessageLookupByLibrary.simpleMessage(
      "Совместимость",
    ),
    "recoveryStrategy_override": MessageLookupByLibrary.simpleMessage(
      "Перезаписать",
    ),
    "recoverySuccess": MessageLookupByLibrary.simpleMessage(
      "Восстановление успешно",
    ),
    "redirPort": MessageLookupByLibrary.simpleMessage("Порт перенаправления"),
    "redo": MessageLookupByLibrary.simpleMessage("Повторить"),
    "refresh": MessageLookupByLibrary.simpleMessage("Обновить"),
    "refreshAppList": MessageLookupByLibrary.simpleMessage(
      "Обновить список приложений",
    ),
    "refreshAppListConfirm": MessageLookupByLibrary.simpleMessage(
      "Обновить список приложений?",
    ),
    "regExp": MessageLookupByLibrary.simpleMessage("Регулярное выражение"),
    "relativeDaysAgo": m101,
    "relativeHoursAgo": m102,
    "relativeMinutesAgo": m103,
    "relativeMonthsAgo": m104,
    "relativeYearsAgo": m105,
    "remote": MessageLookupByLibrary.simpleMessage("Удалённый сервер"),
    "remoteBackupDesc": MessageLookupByLibrary.simpleMessage(
      "Резервное копирование на WebDAV",
    ),
    "remoteDestination": MessageLookupByLibrary.simpleMessage(
      "Удалённое назначение",
    ),
    "remoteRecoveryDesc": MessageLookupByLibrary.simpleMessage(
      "Восстановление с WebDAV",
    ),
    "remove": MessageLookupByLibrary.simpleMessage("Удалить"),
    "rename": MessageLookupByLibrary.simpleMessage("Переименовать"),
    "replace": MessageLookupByLibrary.simpleMessage("Заменить"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("Заменить все"),
    "request": MessageLookupByLibrary.simpleMessage("Запрос"),
    "requests": MessageLookupByLibrary.simpleMessage("Запросы"),
    "requestsDesc": MessageLookupByLibrary.simpleMessage(
      "Просмотр недавних запросов",
    ),
    "reset": MessageLookupByLibrary.simpleMessage("Сброс"),
    "resetIconCache": MessageLookupByLibrary.simpleMessage(
      "Сбросить кэш значков",
    ),
    "resetIconCacheDesc": MessageLookupByLibrary.simpleMessage(
      "Сбросить локальный кэш значков? Это безопасно: приложение автоматически загрузит их заново по удалённым ссылкам.",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("Сбросить настройки?"),
    "resources": MessageLookupByLibrary.simpleMessage("Ресурсы"),
    "resourcesDesc": MessageLookupByLibrary.simpleMessage(
      "Управление внешними ресурсами",
    ),
    "respectRules": MessageLookupByLibrary.simpleMessage("Следовать правилам"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "DNS-запросы следуют правилам маршрутизации",
    ),
    "restart": MessageLookupByLibrary.simpleMessage("Перезапуск"),
    "restartApp": MessageLookupByLibrary.simpleMessage("Перезапустить"),
    "restartCore": MessageLookupByLibrary.simpleMessage("Перезапустить ядро"),
    "restartCoreDesc": MessageLookupByLibrary.simpleMessage(
      "Перезапустить ядро вручную?",
    ),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage(
      "Перезапустить ядро? Активные подключения ненадолго прервутся.",
    ),
    "restartCoreTitle": MessageLookupByLibrary.simpleMessage("Перезапуск ядра"),
    "restartTip": MessageLookupByLibrary.simpleMessage(
      "Изменения вступят в силу после перезапуска TUN",
    ),
    "restore": MessageLookupByLibrary.simpleMessage("Восстановить"),
    "retest": MessageLookupByLibrary.simpleMessage("Проверить снова"),
    "retry": MessageLookupByLibrary.simpleMessage("Повторить"),
    "rightClickBehavior": MessageLookupByLibrary.simpleMessage("Действие ПКМ"),
    "roleEntry": MessageLookupByLibrary.simpleMessage("Входной узел"),
    "roleExit": MessageLookupByLibrary.simpleMessage("Выход"),
    "roleRelay": MessageLookupByLibrary.simpleMessage("Транзитный узел"),
    "rotatingCircle": MessageLookupByLibrary.simpleMessage("Вращающийся круг"),
    "rule": MessageLookupByLibrary.simpleMessage("По правилам"),
    "ruleConflict": MessageLookupByLibrary.simpleMessage(
      "Правило дублируется, неверно или перекрыто",
    ),
    "ruleContextChanged": MessageLookupByLibrary.simpleMessage(
      "Не удалось подтвердить активную конфигурацию. Откройте соединение заново или проверьте переопределения.",
    ),
    "ruleExactHint": MessageLookupByLibrary.simpleMessage(
      "Только эта цель. Предыдущие правила могут иметь приоритет. Проверьте новое соединение.",
    ),
    "ruleFirst": MessageLookupByLibrary.simpleMessage(
      "В начале локальных правил",
    ),
    "ruleFromConnection": MessageLookupByLibrary.simpleMessage(
      "Создать точное правило",
    ),
    "ruleHitsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Правило неоднозначно или счётчик недоступен",
    ),
    "ruleLast": MessageLookupByLibrary.simpleMessage(
      "В конце локальных правил",
    ),
    "ruleName": MessageLookupByLibrary.simpleMessage("Имя правила"),
    "ruleNoReceipt": MessageLookupByLibrary.simpleMessage(
      "Активная конфигурация не подтверждена. Доступен только просмотр профиля.",
    ),
    "ruleObservedExact": MessageLookupByLibrary.simpleMessage(
      "Правило и группа нового соединения совпадают",
    ),
    "ruleProviderWarningsTitle": MessageLookupByLibrary.simpleMessage(
      "Некоторые наборы правил не загружены",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("Провайдеры правил"),
    "ruleProvidersCount": MessageLookupByLibrary.simpleMessage("Наборы правил"),
    "ruleScriptOwner": MessageLookupByLibrary.simpleMessage(
      "Проверьте переопределения скрипта или объединения.",
    ),
    "ruleStatsRead": MessageLookupByLibrary.simpleMessage(
      "Прочитать попадания в этой конфигурации",
    ),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("Цель правила"),
    "rulesCount": MessageLookupByLibrary.simpleMessage("Правила"),
    "runTime": MessageLookupByLibrary.simpleMessage("Время работы"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage(
      "Рантайм-конфигурация",
    ),
    "runtimeHopDelay": MessageLookupByLibrary.simpleMessage("Проверка узла"),
    "runtimeIpDelay": MessageLookupByLibrary.simpleMessage("Время запроса IP"),
    "runtimeRoutePending": MessageLookupByLibrary.simpleMessage(
      "Маршрут пока не определён",
    ),
    "safeReport": MessageLookupByLibrary.simpleMessage("Сводка диагностики"),
    "save": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "saveAndApply": MessageLookupByLibrary.simpleMessage(
      "Сохранить и применить",
    ),
    "saveChanges": MessageLookupByLibrary.simpleMessage("Сохранить изменения?"),
    "saveNode": MessageLookupByLibrary.simpleMessage("Сохранить узел"),
    "saveTip": MessageLookupByLibrary.simpleMessage("Сохранить изменения?"),
    "scenarioAi": MessageLookupByLibrary.simpleMessage("ИИ-сервисы"),
    "scenarioEcommerce": MessageLookupByLibrary.simpleMessage(
      "Электронная коммерция",
    ),
    "scenarioEmail": MessageLookupByLibrary.simpleMessage("Электронная почта"),
    "scenarioGaming": MessageLookupByLibrary.simpleMessage("Игры"),
    "scenarioSocial": MessageLookupByLibrary.simpleMessage(
      "Регистрация в соцсетях",
    ),
    "scenarioStreaming": MessageLookupByLibrary.simpleMessage("Стриминг"),
    "script": MessageLookupByLibrary.simpleMessage("Скрипт"),
    "scriptDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка глобального скрипта переопределения",
    ),
    "scriptSyncRejected": MessageLookupByLibrary.simpleMessage(
      "Не получен корректный скрипт. Сохранена предыдущая версия.",
    ),
    "scriptUrlNotAScript": MessageLookupByLibrary.simpleMessage(
      "Ссылка вернула веб-страницу, а не файл скрипта. На GitHub используйте ссылку Raw.",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Поиск"),
    "seconds": MessageLookupByLibrary.simpleMessage("секунд"),
    "secretCopied": MessageLookupByLibrary.simpleMessage(
      "Пароль скопирован в буфер обмена",
    ),
    "securityLabel": MessageLookupByLibrary.simpleMessage("Безопасность/TLS"),
    "securityNonePlain": MessageLookupByLibrary.simpleMessage(
      "Нет (открытый текст)",
    ),
    "selectAll": MessageLookupByLibrary.simpleMessage("Выбрать все"),
    "selectBackupVersion": MessageLookupByLibrary.simpleMessage(
      "Выберите версию резервной копии",
    ),
    "selected": MessageLookupByLibrary.simpleMessage("Выбрано"),
    "selectedCountTitle": m106,
    "serverAddress": MessageLookupByLibrary.simpleMessage("Адрес сервера"),
    "serverAddressHint": MessageLookupByLibrary.simpleMessage("IP или домен"),
    "serverAddressLabel": MessageLookupByLibrary.simpleMessage("Адрес сервера"),
    "serverAddressRequired": MessageLookupByLibrary.simpleMessage(
      "Введите адрес сервера",
    ),
    "serviceReady": MessageLookupByLibrary.simpleMessage("Служба готова"),
    "serviceRunning": MessageLookupByLibrary.simpleMessage("Служба запущена"),
    "setSubscriptionWebsite": MessageLookupByLibrary.simpleMessage(
      "Настроить быструю ссылку",
    ),
    "settings": MessageLookupByLibrary.simpleMessage("Настройки"),
    "show": MessageLookupByLibrary.simpleMessage("Показать"),
    "showHiddenItems": MessageLookupByLibrary.simpleMessage("Показать скрытые"),
    "showMenu": MessageLookupByLibrary.simpleMessage("Открыть меню"),
    "showPanel": MessageLookupByLibrary.simpleMessage("Показать окно"),
    "showStartSwitch": MessageLookupByLibrary.simpleMessage(
      "Тумблер запуска на главной",
    ),
    "showStartSwitchDesc": MessageLookupByLibrary.simpleMessage(
      "Отображать отдельную кнопку переключения на главной странице",
    ),
    "shrink": MessageLookupByLibrary.simpleMessage("Стандарт"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("Тихий запуск"),
    "silentLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Запуск в фоне без открытия окна",
    ),
    "size": MessageLookupByLibrary.simpleMessage("Высота"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage(
      "Пропустить проверку сертификата",
    ),
    "skipCertVerifyDesc": MessageLookupByLibrary.simpleMessage(
      "Устраняет ошибки самоподписанных сертификатов и TLS-рукопожатия",
    ),
    "skipDomain": MessageLookupByLibrary.simpleMessage("Пропустить домены"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage(
      "Пропустить IP назначения",
    ),
    "skipLocalAuth": MessageLookupByLibrary.simpleMessage(
      "Пропустить локальную аутентификацию",
    ),
    "skipLocalAuthDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешить локальному устройству доступ к прокси без учетных данных",
    ),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage(
      "Пропустить IP источника",
    ),
    "smartAutoStop": MessageLookupByLibrary.simpleMessage("Умная остановка"),
    "smartAutoStopDesc": MessageLookupByLibrary.simpleMessage(
      "Останавливать прокси при подключении к заданной сети",
    ),
    "smartAutoStopServiceRunning": MessageLookupByLibrary.simpleMessage(
      "Служба умной остановки работает",
    ),
    "smartCheckFailed": m107,
    "smartCheckNow": MessageLookupByLibrary.simpleMessage("Проверить"),
    "smartChecking": MessageLookupByLibrary.simpleMessage("Проверка…"),
    "smartDelayLaunch": MessageLookupByLibrary.simpleMessage("Умная задержка"),
    "smartDelayLaunchDesc": MessageLookupByLibrary.simpleMessage(
      "Запуск после успешного подключения к сети",
    ),
    "smartNeedCurrent": MessageLookupByLibrary.simpleMessage(
      "Сначала сделайте узел текущим маршрутом",
    ),
    "smartNoData": MessageLookupByLibrary.simpleMessage("Нет данных"),
    "smartNoScore": MessageLookupByLibrary.simpleMessage("Нет оценки"),
    "smartRecheck": MessageLookupByLibrary.simpleMessage("Проверить снова"),
    "smartSetAsCurrent": MessageLookupByLibrary.simpleMessage(
      "Сначала сделать текущим, затем проверить",
    ),
    "smartSuspect": MessageLookupByLibrary.simpleMessage(
      "Возможно, недоступен",
    ),
    "snellVersion": MessageLookupByLibrary.simpleMessage("Версия Snell"),
    "sniHint": MessageLookupByLibrary.simpleMessage(
      "Оставьте пустым, чтобы использовать адрес сервера",
    ),
    "sniLabel": MessageLookupByLibrary.simpleMessage(
      "SNI (ServerName / маскировочный домен)",
    ),
    "sniffer": MessageLookupByLibrary.simpleMessage("Сниффер"),
    "snifferAddressHint": MessageLookupByLibrary.simpleMessage(
      "Один адрес на строку",
    ),
    "snifferDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка сниффинга доменов",
    ),
    "snifferDomainHint": MessageLookupByLibrary.simpleMessage(
      "Один домен на строку",
    ),
    "snifferPorts": MessageLookupByLibrary.simpleMessage("Порты"),
    "snifferPortsHint": MessageLookupByLibrary.simpleMessage(
      "Например: 80, 8080-8880",
    ),
    "snifferStatus": MessageLookupByLibrary.simpleMessage("Статус сниффера"),
    "snifferStatusDesc": MessageLookupByLibrary.simpleMessage(
      "Включить службу сниффинга",
    ),
    "socksPort": MessageLookupByLibrary.simpleMessage("Порт Socks"),
    "sort": MessageLookupByLibrary.simpleMessage("Сортировка"),
    "source": MessageLookupByLibrary.simpleMessage("Источник"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("IP источника"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("Специальный прокси"),
    "specialRules": MessageLookupByLibrary.simpleMessage("Специальные правила"),
    "specificDialerProxy": MessageLookupByLibrary.simpleMessage(
      "Указать отдельный переход",
    ),
    "spinningLines": MessageLookupByLibrary.simpleMessage("Вращающиеся линии"),
    "stCopied": MessageLookupByLibrary.simpleMessage("Скопировано"),
    "stCopy": MessageLookupByLibrary.simpleMessage("Копировать"),
    "stJitter": MessageLookupByLibrary.simpleMessage("Джиттер"),
    "stLatency": MessageLookupByLibrary.simpleMessage("Задержка"),
    "stPhaseDone": MessageLookupByLibrary.simpleMessage("Готово"),
    "stPhaseDownload": MessageLookupByLibrary.simpleMessage(
      "Измерение загрузки...",
    ),
    "stPhaseFailed": MessageLookupByLibrary.simpleMessage("Ошибка"),
    "stPhaseLatency": MessageLookupByLibrary.simpleMessage(
      "Измерение задержки...",
    ),
    "stPhaseUpload": MessageLookupByLibrary.simpleMessage(
      "Измерение отдачи...",
    ),
    "stackMode": MessageLookupByLibrary.simpleMessage("Режим стека"),
    "standard": MessageLookupByLibrary.simpleMessage("Стандарт"),
    "start": MessageLookupByLibrary.simpleMessage("Запуск"),
    "startTest": MessageLookupByLibrary.simpleMessage("Тест задержки"),
    "startVpn": MessageLookupByLibrary.simpleMessage("Запуск VPN"),
    "status": MessageLookupByLibrary.simpleMessage("Статус"),
    "statusDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать системный DNS при выключении",
    ),
    "stillUsingProfile": m108,
    "stop": MessageLookupByLibrary.simpleMessage("Остановка"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("Остановка VPN"),
    "storeFix": MessageLookupByLibrary.simpleMessage("Исправление Google Play"),
    "storeFixDesc": MessageLookupByLibrary.simpleMessage(
      "Исправляет проблемы загрузки Google Play",
    ),
    "strictRoute": MessageLookupByLibrary.simpleMessage(
      "Строгая маршрутизация",
    ),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать строгий режим маршрутизации TUN",
    ),
    "style": MessageLookupByLibrary.simpleMessage("Стиль"),
    "subRule": MessageLookupByLibrary.simpleMessage("Подправило"),
    "submit": MessageLookupByLibrary.simpleMessage("Отправить"),
    "subscriptionWebsite": MessageLookupByLibrary.simpleMessage(
      "Сайт подписки",
    ),
    "subscriptionWebsiteFromSubscription": MessageLookupByLibrary.simpleMessage(
      "Из подписки",
    ),
    "subscriptionWebsiteHelp": MessageLookupByLibrary.simpleMessage(
      "Откроется в системном браузере. Fluxora не читает содержимое страницы.",
    ),
    "subscriptionWebsiteInvalid": MessageLookupByLibrary.simpleMessage(
      "Введите корректный URL http/https",
    ),
    "subscriptionWebsiteLabel": MessageLookupByLibrary.simpleMessage(
      "Отображаемое имя (необязательно)",
    ),
    "subscriptionWebsiteLabelHint": MessageLookupByLibrary.simpleMessage(
      "Сайт / Продление",
    ),
    "subscriptionWebsiteManual": MessageLookupByLibrary.simpleMessage(
      "Вручную",
    ),
    "subscriptionWebsiteOpenFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось открыть браузер",
    ),
    "subscriptionWebsiteSuggested": MessageLookupByLibrary.simpleMessage(
      "Использовать домен подписки",
    ),
    "subscriptionWebsiteTrustDesc": MessageLookupByLibrary.simpleMessage(
      "Эта ссылка предоставлена подпиской. Проверьте домен перед открытием.",
    ),
    "subscriptionWebsiteTrustRemember": MessageLookupByLibrary.simpleMessage(
      "Больше не спрашивать для этого сайта",
    ),
    "subscriptionWebsiteTrustTitle": MessageLookupByLibrary.simpleMessage(
      "Открыть сайт подписки?",
    ),
    "subscriptionWebsiteUrl": MessageLookupByLibrary.simpleMessage(
      "Быстрая ссылка",
    ),
    "success": MessageLookupByLibrary.simpleMessage("Успех"),
    "switchCard": MessageLookupByLibrary.simpleMessage("Панель переключения"),
    "switchLabel": MessageLookupByLibrary.simpleMessage("Переключатель"),
    "switchProfileFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось переключить подписку",
    ),
    "switchProxy": MessageLookupByLibrary.simpleMessage("Переключить"),
    "switchToDomesticIp": MessageLookupByLibrary.simpleMessage(
      "Получить локальный IP",
    ),
    "sync": MessageLookupByLibrary.simpleMessage("Синхронизировать"),
    "syncAll": MessageLookupByLibrary.simpleMessage("Синхронизировать всё"),
    "syncAllSucceeded": m109,
    "syncCompletedWithSkips": MessageLookupByLibrary.simpleMessage(
      "Синхронизация завершена с пропущенными подписками",
    ),
    "syncDelayAnimation": MessageLookupByLibrary.simpleMessage(
      "Синхронизировать анимацию с другими страницами",
    ),
    "syncFailed": MessageLookupByLibrary.simpleMessage("Ошибка синхронизации"),
    "syncIssueAuth": MessageLookupByLibrary.simpleMessage(
      "Сервер отклонил аутентификацию или доступ",
    ),
    "syncIssueFormat": MessageLookupByLibrary.simpleMessage(
      "Некорректный ответ подписки или конфигурация",
    ),
    "syncIssueIo": MessageLookupByLibrary.simpleMessage(
      "Не удалось прочитать или записать файл",
    ),
    "syncIssueNetwork": MessageLookupByLibrary.simpleMessage(
      "Не удалось подключиться",
    ),
    "syncIssueRateLimited": MessageLookupByLibrary.simpleMessage(
      "Превышен лимит запросов к серверу",
    ),
    "syncIssueServer": MessageLookupByLibrary.simpleMessage("Ошибка сервера"),
    "syncIssueTimeout": MessageLookupByLibrary.simpleMessage(
      "Время ожидания запроса истекло",
    ),
    "syncIssueTls": MessageLookupByLibrary.simpleMessage(
      "Ошибка TLS или сертификата",
    ),
    "syncIssueUnknown": MessageLookupByLibrary.simpleMessage(
      "Не удалось синхронизировать эту подписку",
    ),
    "syncItemLabel": m110,
    "syncNotApplied": MessageLookupByLibrary.simpleMessage(
      "Обновление файла подписки не означает, что изменения применены к работающей конфигурации.",
    ),
    "syncNothingToUpdate": MessageLookupByLibrary.simpleMessage(
      "Нет подписок, требующих обновления",
    ),
    "syncProgress": m111,
    "syncProgressTitle": MessageLookupByLibrary.simpleMessage(
      "Синхронизация подписок",
    ),
    "syncResultTitle": MessageLookupByLibrary.simpleMessage(
      "Синхронизация подписок",
    ),
    "syncRetryFailed": MessageLookupByLibrary.simpleMessage(
      "Повторить только неудачные",
    ),
    "syncSensitiveLabel": MessageLookupByLibrary.simpleMessage(
      "Конфиденциальная подписка",
    ),
    "syncShared": MessageLookupByLibrary.simpleMessage(
      "Совместная задача обновления",
    ),
    "syncSkippedBusy": MessageLookupByLibrary.simpleMessage(
      "Другое обновление ещё выполняется; результат недоступен",
    ),
    "syncSkippedLocal": MessageLookupByLibrary.simpleMessage(
      "Локальная конфигурация — удалённое обновление не требуется",
    ),
    "syncSourceChanged": MessageLookupByLibrary.simpleMessage(
      "Источник подписки изменён; запустите новую синхронизацию",
    ),
    "syncSourceRemoved": MessageLookupByLibrary.simpleMessage(
      "Подписка удалена",
    ),
    "syncSummary": m112,
    "syncUpdated": MessageLookupByLibrary.simpleMessage(
      "Файл подписки обновлён",
    ),
    "system": MessageLookupByLibrary.simpleMessage("Система"),
    "systemApp": MessageLookupByLibrary.simpleMessage("Системные приложения"),
    "systemDns": MessageLookupByLibrary.simpleMessage("Системный DNS"),
    "systemFont": MessageLookupByLibrary.simpleMessage("Системный шрифт"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("Системный прокси"),
    "systemProxyActualOff": MessageLookupByLibrary.simpleMessage(
      "Системный прокси фактически выключен",
    ),
    "systemProxyActualOn": MessageLookupByLibrary.simpleMessage(
      "Системный прокси фактически включён",
    ),
    "systemProxyActualStatus": MessageLookupByLibrary.simpleMessage(
      "Фактическое состояние системы",
    ),
    "systemProxyChecking": MessageLookupByLibrary.simpleMessage(
      "Проверка фактического состояния системы…",
    ),
    "systemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Настроить системный прокси",
    ),
    "systemProxyMismatchOff": MessageLookupByLibrary.simpleMessage(
      "Системный прокси всё ещё включён",
    ),
    "systemProxyMismatchOn": MessageLookupByLibrary.simpleMessage(
      "Настройка требует включения, но системный прокси фактически не включён",
    ),
    "systemProxyUnknown": MessageLookupByLibrary.simpleMessage(
      "Не удаётся определить состояние системного прокси",
    ),
    "systemProxyUnsupported": MessageLookupByLibrary.simpleMessage(
      "Эта платформа не поддерживает определение состояния системного прокси",
    ),
    "tab": MessageLookupByLibrary.simpleMessage("Вкладки"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage(
      "Параллельные TCP-соединения",
    ),
    "tcpConcurrentDesc": MessageLookupByLibrary.simpleMessage(
      "Разрешить параллельные TCP-соединения",
    ),
    "telegramChannel": MessageLookupByLibrary.simpleMessage("Канал Telegram"),
    "telegramGroup": MessageLookupByLibrary.simpleMessage("Группа Telegram"),
    "testAll": MessageLookupByLibrary.simpleMessage("Проверить все"),
    "testCurrentProxy": MessageLookupByLibrary.simpleMessage(
      "Проверить доступность",
    ),
    "testUrl": MessageLookupByLibrary.simpleMessage("URL теста"),
    "testing": MessageLookupByLibrary.simpleMessage("Проверка"),
    "testingHealth": MessageLookupByLibrary.simpleMessage("Проверка..."),
    "textScale": MessageLookupByLibrary.simpleMessage("Масштаб текста"),
    "theme": MessageLookupByLibrary.simpleMessage("Тема"),
    "themeColor": MessageLookupByLibrary.simpleMessage("Цвет темы"),
    "themeDesc": MessageLookupByLibrary.simpleMessage(
      "Настройка темы и иконок",
    ),
    "themeMode": MessageLookupByLibrary.simpleMessage("Режим темы"),
    "threeBounce": MessageLookupByLibrary.simpleMessage("Прыгающие точки"),
    "threeColumns": MessageLookupByLibrary.simpleMessage("3 колонки"),
    "threeInOut": MessageLookupByLibrary.simpleMessage("Три точки"),
    "tight": MessageLookupByLibrary.simpleMessage("Минимальная"),
    "time": MessageLookupByLibrary.simpleMessage("Время"),
    "timeoutLabel": MessageLookupByLibrary.simpleMessage("Таймаут"),
    "tip": MessageLookupByLibrary.simpleMessage("Подсказка"),
    "titleColor": MessageLookupByLibrary.simpleMessage("Цвет заголовка"),
    "titleTooLong": MessageLookupByLibrary.simpleMessage(
      "Слишком длинный, максимум 20 символов",
    ),
    "tlsPortSniffer": MessageLookupByLibrary.simpleMessage(
      "TLS порты сниффера",
    ),
    "toggle": MessageLookupByLibrary.simpleMessage("Переключить"),
    "tolerateRuleProviderErrors": MessageLookupByLibrary.simpleMessage(
      "Игнорировать ошибки загрузки наборов правил",
    ),
    "tolerateRuleProviderErrorsDesc": MessageLookupByLibrary.simpleMessage(
      "Применять конфигурацию, даже если некоторые наборы правил не удалось загрузить. Если выключено, любая ошибка набора правил отклонит всю конфигурацию",
    ),
    "tonalSpotScheme": MessageLookupByLibrary.simpleMessage("Тональный акцент"),
    "tooManyRules": MessageLookupByLibrary.simpleMessage("Максимум 5 правил"),
    "tools": MessageLookupByLibrary.simpleMessage("Инструменты"),
    "topologyClient": MessageLookupByLibrary.simpleMessage("Локальный клиент"),
    "topologyHop": MessageLookupByLibrary.simpleMessage("Входной переход"),
    "topologyLanding": MessageLookupByLibrary.simpleMessage(
      "Резидентный выход",
    ),
    "topologyRelay": MessageLookupByLibrary.simpleMessage("Транзитный узел"),
    "topologyTarget": MessageLookupByLibrary.simpleMessage("Целевой сервис"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("Общий трафик"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Порт Tproxy"),
    "trafficIdentityHint": MessageLookupByLibrary.simpleMessage(
      "Только учтённый трафик приложений. Прошлые данные без процесса нельзя распределить. Настройки действуют для новых соединений.",
    ),
    "trafficKnownBytes": MessageLookupByLibrary.simpleMessage("Определено"),
    "trafficScopeLedger": MessageLookupByLibrary.simpleMessage(
      "Здесь учтены и прямые соединения приложений. Для прокси используется отдельный счётчик.",
    ),
    "trafficSinceStart": MessageLookupByLibrary.simpleMessage(
      "С момента запуска",
    ),
    "trafficUnknownBytes": MessageLookupByLibrary.simpleMessage(
      "Не определено",
    ),
    "trafficUsage": MessageLookupByLibrary.simpleMessage("Трафик"),
    "trayClickBehavior": MessageLookupByLibrary.simpleMessage(
      "Действие при нажатии на значок",
    ),
    "trayEnhancement": MessageLookupByLibrary.simpleMessage("Улучшение трея"),
    "trayEnhancementDesc": MessageLookupByLibrary.simpleMessage(
      "Управление группами прокси в меню системного трея",
    ),
    "trayIconInvert": MessageLookupByLibrary.simpleMessage(
      "Инвертировать значок трея",
    ),
    "trayIconInvertDesc": MessageLookupByLibrary.simpleMessage(
      "Инвертировать цвет текущего значка в трее",
    ),
    "tryManualRefresh": MessageLookupByLibrary.simpleMessage(
      "Обновите вручную",
    ),
    "tun": MessageLookupByLibrary.simpleMessage("Режим TUN"),
    "tunActualOff": MessageLookupByLibrary.simpleMessage(
      "Системный TUN фактически отключён",
    ),
    "tunActualOn": MessageLookupByLibrary.simpleMessage(
      "Системный TUN фактически включён",
    ),
    "tunActualStatus": MessageLookupByLibrary.simpleMessage(
      "Фактическое состояние TUN",
    ),
    "tunChecking": MessageLookupByLibrary.simpleMessage(
      "Проверка фактического состояния TUN…",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать TUN для перехвата трафика устройства",
    ),
    "tunDnsMode": MessageLookupByLibrary.simpleMessage("Режим системного DNS"),
    "tunDnsModeDefault": MessageLookupByLibrary.simpleMessage(
      "По умолчанию ядра",
    ),
    "tunDnsModeDesc": MessageLookupByLibrary.simpleMessage(
      "Как ядро настраивает системный DNS в режиме TUN.",
    ),
    "tunDnsModeDisabled": MessageLookupByLibrary.simpleMessage(
      "Не изменять системный DNS",
    ),
    "tunDnsModeHijack": MessageLookupByLibrary.simpleMessage(
      "Также перехватывать DNS к другим интерфейсам",
    ),
    "tunDnsModeNative": MessageLookupByLibrary.simpleMessage(
      "Использовать адрес TUN как системный DNS",
    ),
    "tunEnableRequireAdmin": MessageLookupByLibrary.simpleMessage(
      "Для включения режима TUN требуются права администратора или ROOT.",
    ),
    "tunMismatchOff": MessageLookupByLibrary.simpleMessage(
      "TUN всё ещё включён",
    ),
    "tunMismatchOn": MessageLookupByLibrary.simpleMessage(
      "Настройка требует включения, но системный TUN фактически не включён",
    ),
    "tunUnknown": MessageLookupByLibrary.simpleMessage(
      "Не удаётся определить фактическое состояние TUN",
    ),
    "tunUnsupported": MessageLookupByLibrary.simpleMessage(
      "Эта платформа не предоставляет фактическое состояние TUN",
    ),
    "tunVirtualAddress": MessageLookupByLibrary.simpleMessage(
      "Адрес виртуального сетевого адаптера TUN",
    ),
    "tunnel": MessageLookupByLibrary.simpleMessage("Туннель"),
    "tunnelAddress": MessageLookupByLibrary.simpleMessage(
      "Адрес прослушивания",
    ),
    "tunnelAddressHint": MessageLookupByLibrary.simpleMessage(
      "Например: 127.0.0.1:6553",
    ),
    "tunnelDesc": MessageLookupByLibrary.simpleMessage(
      "Использовать туннель перенаправления трафика",
    ),
    "tunnelList": MessageLookupByLibrary.simpleMessage(
      "Список перенаправлений",
    ),
    "tunnelNetwork": MessageLookupByLibrary.simpleMessage("Сетевой протокол"),
    "tunnelNetworkHint": MessageLookupByLibrary.simpleMessage(
      "Например: tcp, udp",
    ),
    "tunnelProxy": MessageLookupByLibrary.simpleMessage("Имя прокси"),
    "tunnelProxyHint": MessageLookupByLibrary.simpleMessage(
      "Например: proxy (опционально)",
    ),
    "tunnelTarget": MessageLookupByLibrary.simpleMessage("Целевой адрес"),
    "tunnelTargetHint": MessageLookupByLibrary.simpleMessage(
      "Например: 114.114.114.114:53",
    ),
    "tvConfigName": MessageLookupByLibrary.simpleMessage(
      "Имя конфигурации (необязательно)",
    ),
    "tvInvalidRequest": MessageLookupByLibrary.simpleMessage(
      "Не удалось обработать запрос.",
    ),
    "tvLocalFile": MessageLookupByLibrary.simpleMessage("Локальный файл"),
    "tvNameHint": MessageLookupByLibrary.simpleMessage(
      "Если пусто — определится автоматически",
    ),
    "tvNeedUrl": MessageLookupByLibrary.simpleMessage(
      "Сначала укажите ссылку подписки",
    ),
    "tvPairConfirm": MessageLookupByLibrary.simpleMessage(
      "Импортируйте профиль, только если сами отправили его с телефона.",
    ),
    "tvPairInstructions": MessageLookupByLibrary.simpleMessage(
      "На телефоне откройте Fluxora → Добавить профиль → Сканировать. Код одноразовый и действует 2 минуты.",
    ),
    "tvPairLimits": MessageLookupByLibrary.simpleMessage(
      "Отправьте ссылку HTTPS или профиль YAML до 1 МиБ. Сканируйте код только на своём телевизоре.",
    ),
    "tvPairNotConfirmed": MessageLookupByLibrary.simpleMessage(
      "Нет подтверждения импорта. Проверьте телевизор перед повторной попыткой.",
    ),
    "tvPairSending": MessageLookupByLibrary.simpleMessage(
      "Подтвердите импорт на телевизоре.",
    ),
    "tvPickFile": MessageLookupByLibrary.simpleMessage("Выберите .yaml / .yml"),
    "tvPushConfig": MessageLookupByLibrary.simpleMessage(
      "🚀 Отправить файл конфигурации",
    ),
    "tvPushConnectFailed": MessageLookupByLibrary.simpleMessage(
      "❌ Не удалось: телевизор недоступен:",
    ),
    "tvPushDoneAuto": MessageLookupByLibrary.simpleMessage(
      "✅ Отправлено на ТВ. Идёт импорт конфигурации…",
    ),
    "tvPushDoneFile": MessageLookupByLibrary.simpleMessage(
      "✅ Файл конфигурации отправлен на ТВ",
    ),
    "tvPushFailed": MessageLookupByLibrary.simpleMessage("❌ Ошибка:"),
    "tvPushSubtitle": MessageLookupByLibrary.simpleMessage(
      "Отправка конфигурации на Android TV",
    ),
    "tvPushTitle": MessageLookupByLibrary.simpleMessage(
      "Отправка конфигурации Fluxora",
    ),
    "tvPushToTv": MessageLookupByLibrary.simpleMessage("🚀 Отправить на ТВ"),
    "tvPushing": MessageLookupByLibrary.simpleMessage("Отправка…"),
    "tvReadFailed": MessageLookupByLibrary.simpleMessage(
      "❌ Не удалось прочитать файл",
    ),
    "tvReadingPushing": MessageLookupByLibrary.simpleMessage(
      "Чтение и отправка…",
    ),
    "tvScanManualUrl": MessageLookupByLibrary.simpleMessage(
      "Или введите адрес в браузере телефона:",
    ),
    "tvScanNoNetwork": MessageLookupByLibrary.simpleMessage(
      "Доступная локальная сеть не найдена, проверьте Wi-Fi",
    ),
    "tvScanStep1": MessageLookupByLibrary.simpleMessage(
      "Убедитесь, что телефон и TV подключены к одной сети Wi-Fi",
    ),
    "tvScanStep2": MessageLookupByLibrary.simpleMessage(
      "Отсканируйте QR-код поддерживаемой камерой или браузером",
    ),
    "tvScanStep3": MessageLookupByLibrary.simpleMessage(
      "Вставьте URL подписки или загрузите конфигурацию на веб-странице и отправьте",
    ),
    "tvScanSuccess": MessageLookupByLibrary.simpleMessage(
      "Профиль получен, выполняется импорт...",
    ),
    "tvScanWaiting": MessageLookupByLibrary.simpleMessage(
      "Ожидание отправки профиля с телефона...",
    ),
    "tvSubscriptionUrl": MessageLookupByLibrary.simpleMessage(
      "Ссылка подписки",
    ),
    "tvSubscriptionUrlLabel": MessageLookupByLibrary.simpleMessage(
      "Ссылка подписки (URL)",
    ),
    "tvUrlHint": MessageLookupByLibrary.simpleMessage(
      "Вставьте ссылку подписки Clash Meta (https://…)",
    ),
    "twoColumns": MessageLookupByLibrary.simpleMessage("2 колонки"),
    "udpForwarding": MessageLookupByLibrary.simpleMessage("Пересылка UDP"),
    "udpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "Отключите, если резидентный IP не поддерживает UDP и возникают ошибки",
    ),
    "uiAConfigCouldNotBeParsedAReliable": MessageLookupByLibrary.simpleMessage(
      "Не удалось разобрать конфигурацию; достоверное сравнение недоступно.",
    ),
    "uiAISearch": MessageLookupByLibrary.simpleMessage("Поиск с ИИ"),
    "uiASetWithThisNameAlreadyExists": MessageLookupByLibrary.simpleMessage(
      "Набор с таким именем уже существует. Сначала удалите старый набор",
    ),
    "uiAddHomeScreenShortcut": MessageLookupByLibrary.simpleMessage(
      "Добавить ярлык на главный экран",
    ),
    "uiAdvancedCapabilities": MessageLookupByLibrary.simpleMessage(
      "Расширенные возможности",
    ),
    "uiAggregateSourceUnreadable": MessageLookupByLibrary.simpleMessage(
      "Не удалось прочитать исходную подписку",
    ),
    "uiAliasTarget": MessageLookupByLibrary.simpleMessage("Цель псевдонима"),
    "uiAllSources": MessageLookupByLibrary.simpleMessage("Все источники"),
    "uiAllTypes": MessageLookupByLibrary.simpleMessage("Все типы"),
    "uiAndroidPrivateDNS": MessageLookupByLibrary.simpleMessage(
      "Частный DNS Android",
    ),
    "uiAndroidServiceInitFailed": MessageLookupByLibrary.simpleMessage(
      "Инициализация службы VPN Android не завершена.",
    ),
    "uiAndroidServiceUnavailable": MessageLookupByLibrary.simpleMessage(
      "Служба VPN Android недоступна. Переподключитесь и повторите попытку.",
    ),
    "uiAndroidVpnScopeUnknown": MessageLookupByLibrary.simpleMessage(
      "В этой записи трафика нет идентификатора пакета Android, поэтому участие в VPN нельзя подтвердить.",
    ),
    "uiAnswers": m113,
    "uiAnyProtocol": MessageLookupByLibrary.simpleMessage("Любой протокол"),
    "uiAppAttributionThisPeriod": MessageLookupByLibrary.simpleMessage(
      "Доля распознанного трафика приложений за период",
    ),
    "uiAppIcons": MessageLookupByLibrary.simpleMessage("Значки приложения"),
    "uiAppIdentitySuppliedByCoreCurrentInstallationIs":
        MessageLookupByLibrary.simpleMessage(
          "Идентификатор приложения предоставлен Core; текущий статус установки не проверен.",
        ),
    "uiAppInformation": MessageLookupByLibrary.simpleMessage(
      "Сведения о приложении",
    ),
    "uiAppQueriesUseThisProviderWithoutFallbackOnly": m114,
    "uiAppRanking": MessageLookupByLibrary.simpleMessage(
      "Рейтинг приложений по трафику",
    ),
    "uiAppUsage": MessageLookupByLibrary.simpleMessage("Трафик приложений"),
    "uiAppearanceControls": MessageLookupByLibrary.simpleMessage(
      "Оформление и управление",
    ),
    "uiAppearancePreview": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр оформления",
    ),
    "uiApplicationData": MessageLookupByLibrary.simpleMessage(
      "Приложение и данные",
    ),
    "uiApplicationIdentityUnavailable": MessageLookupByLibrary.simpleMessage(
      "Идентификатор приложения недоступен",
    ),
    "uiApplicationNetworkActivity": MessageLookupByLibrary.simpleMessage(
      "Сетевая активность приложения",
    ),
    "uiApplicationNumber": m115,
    "uiApplicationSource": MessageLookupByLibrary.simpleMessage(
      "Приложение / источник",
    ),
    "uiApplyChangesTheLauncherIconYourLauncherMay":
        MessageLookupByLibrary.simpleMessage(
          "После применения значок в программе запуска изменится. Он может обновиться с задержкой.",
        ),
    "uiApplyIcon": MessageLookupByLibrary.simpleMessage("Применить значок"),
    "uiApplyingConfiguration": MessageLookupByLibrary.simpleMessage(
      "Применение конфигурации",
    ),
    "uiAutoHideNavigationBar": MessageLookupByLibrary.simpleMessage(
      "Автоматически скрывать панель навигации",
    ),
    "uiAutomaticLockCurrentNode": MessageLookupByLibrary.simpleMessage(
      "Автоматически · закрепить текущий узел",
    ),
    "uiAutomaticallySelected": MessageLookupByLibrary.simpleMessage(
      "Выбрано автоматически",
    ),
    "uiAvailable": MessageLookupByLibrary.simpleMessage("Доступно"),
    "uiAvailableRecords": MessageLookupByLibrary.simpleMessage(
      "Доступные записи",
    ),
    "uiBackToRanking": MessageLookupByLibrary.simpleMessage(
      "Вернуться к рейтингу",
    ),
    "uiBackgroundBlur": MessageLookupByLibrary.simpleMessage("Размытие фона"),
    "uiBackgroundLensingAndEdgeDepth": MessageLookupByLibrary.simpleMessage(
      "Преломление фона и глубина краёв",
    ),
    "uiBackgroundShade": MessageLookupByLibrary.simpleMessage(
      "Затемнение фона",
    ),
    "uiBackupContents": MessageLookupByLibrary.simpleMessage(
      "Содержимое резервной копии",
    ),
    "uiBackupsContainSubscriptionCredentialsPasswordsAndScriptsKeep":
        MessageLookupByLibrary.simpleMessage(
          "Резервные копии содержат данные авторизации подписок, пароли и скрипты. Храните их в тайне; утраченный пароль восстановить нельзя.",
        ),
    "uiBlurTintAndHighlights": MessageLookupByLibrary.simpleMessage(
      "Размытие, оттенок и блики",
    ),
    "uiBrandIdentity": MessageLookupByLibrary.simpleMessage("Фирменный стиль"),
    "uiBudgetMayNotReachThisCycle": MessageLookupByLibrary.simpleMessage(
      "При таком темпе лимит может не быть достигнут в этом цикле.",
    ),
    "uiBudgetRemaining": MessageLookupByLibrary.simpleMessage("Остаток лимита"),
    "uiBuiltInIconSets": MessageLookupByLibrary.simpleMessage(
      "Встроенные наборы значков",
    ),
    "uiBuiltInServices": MessageLookupByLibrary.simpleMessage(
      "Встроенные службы",
    ),
    "uiCache": MessageLookupByLibrary.simpleMessage("Кэш"),
    "uiCache2": m116,
    "uiCacheLifetimeUnavailable": MessageLookupByLibrary.simpleMessage(
      "Срок хранения в кэше не указан",
    ),
    "uiCached": MessageLookupByLibrary.simpleMessage("Из кэша"),
    "uiCameraError": MessageLookupByLibrary.simpleMessage("Ошибка камеры"),
    "uiCameraUnavailable": MessageLookupByLibrary.simpleMessage(
      "Не удалось инициализировать камеру.",
    ),
    "uiCancelled": MessageLookupByLibrary.simpleMessage("Отменено"),
    "uiCandidate": MessageLookupByLibrary.simpleMessage("Вариант"),
    "uiCannotReadSavedConfiguration": MessageLookupByLibrary.simpleMessage(
      "Не удалось прочитать сохранённую конфигурацию",
    ),
    "uiCardOpacity": MessageLookupByLibrary.simpleMessage(
      "Непрозрачность карточек",
    ),
    "uiCardPreview": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр карточки",
    ),
    "uiCategory": MessageLookupByLibrary.simpleMessage("Категория"),
    "uiChainDefault204": MessageLookupByLibrary.simpleMessage(
      "Стандартный адрес 204",
    ),
    "uiChainExitSource": m117,
    "uiChainFailedHop": MessageLookupByLibrary.simpleMessage("Сбой на узле"),
    "uiChainIpUnavailable": MessageLookupByLibrary.simpleMessage("Не получен"),
    "uiChainLandingHelp": MessageLookupByLibrary.simpleMessage(
      "• Выходной узел: устанавливает соединение после промежуточных узлов. Целевой сервер видит сетевые характеристики этого выходного узла.",
    ),
    "uiChainLandingList": MessageLookupByLibrary.simpleMessage(
      "Список выходных узлов",
    ),
    "uiChainLatencySummary": m118,
    "uiChainParsedNodes": m119,
    "uiChainProbeTarget": MessageLookupByLibrary.simpleMessage("Цель проверки"),
    "uiChainSegmentFailed": m120,
    "uiChainStartHealthCheck": m121,
    "uiChainThreeHopMode": MessageLookupByLibrary.simpleMessage(
      "Режим трёх узлов",
    ),
    "uiChainTwoHopMode": MessageLookupByLibrary.simpleMessage(
      "Режим двух узлов",
    ),
    "uiChangeGroupIcon": MessageLookupByLibrary.simpleMessage(
      "Изменить значок группы",
    ),
    "uiChangeImage": MessageLookupByLibrary.simpleMessage(
      "Изменить изображение",
    ),
    "uiChanges": m122,
    "uiChanges2": MessageLookupByLibrary.simpleMessage("Различия"),
    "uiCheckThatTheFileExistsIsReadableAnd":
        MessageLookupByLibrary.simpleMessage(
          "Убедитесь, что файл существует, доступен для чтения и не превышает 16 МиБ.",
        ),
    "uiCheckedWhenThisTrafficPageRefreshesInThe":
        MessageLookupByLibrary.simpleMessage(
          "Проверка выполняется при обновлении страницы трафика на переднем плане. Напоминания отображаются в приложении. Своевременная доставка в фоне, при выключенном экране или недоступных системных уведомлениях не гарантируется. При неполных записях предупреждения о лимите не отправляются.",
        ),
    "uiCheckingConnection": MessageLookupByLibrary.simpleMessage(
      "Проверка подключения…",
    ),
    "uiChooseImage": MessageLookupByLibrary.simpleMessage(
      "Выбрать изображение",
    ),
    "uiClarity": MessageLookupByLibrary.simpleMessage("Прозрачность"),
    "uiClassic": MessageLookupByLibrary.simpleMessage("Классический"),
    "uiClearAppRecords": MessageLookupByLibrary.simpleMessage(
      "Очистить записи приложений",
    ),
    "uiClearCustomIcons": MessageLookupByLibrary.simpleMessage(
      "Очистить пользовательские значки",
    ),
    "uiClearSearch": MessageLookupByLibrary.simpleMessage("Очистить поиск"),
    "uiClearThisApp": MessageLookupByLibrary.simpleMessage(
      "Очистить записи этого приложения",
    ),
    "uiClearTrafficHistory": MessageLookupByLibrary.simpleMessage(
      "Очистить историю трафика",
    ),
    "uiClearsDayWeekMonthAndAllTimeHistory":
        MessageLookupByLibrary.simpleMessage(
          "Удаляется история за день, неделю, месяц и всё время. Счётчики сессии, записи приложений и подключение остаются без изменений.",
        ),
    "uiClearsReminderSettingsAndDeliveryMarkersAndTurns":
        MessageLookupByLibrary.simpleMessage(
          "Удаляет настройки напоминаний и отметки об отправке, затем отключает напоминания. История трафика сохраняется.",
        ),
    "uiCloseConnection": MessageLookupByLibrary.simpleMessage(
      "Закрыть соединение",
    ),
    "uiCloseTestContinues": MessageLookupByLibrary.simpleMessage(
      "Закрыть; тест продолжится",
    ),
    "uiClosed": MessageLookupByLibrary.simpleMessage("Закрыто"),
    "uiCollapseNavigation": MessageLookupByLibrary.simpleMessage(
      "Свернуть навигацию",
    ),
    "uiColourStudio": MessageLookupByLibrary.simpleMessage("Настройка цветов"),
    "uiComparisonUnavailable": MessageLookupByLibrary.simpleMessage(
      "Сравнение недоступно",
    ),
    "uiCompatibleLensOnThisDevice": MessageLookupByLibrary.simpleMessage(
      "На этом устройстве используется совместимый эффект линзы",
    ),
    "uiCompleteRecordsObservedTrafficOnly":
        MessageLookupByLibrary.simpleMessage(
          "Полные записи: только наблюдаемый трафик",
        ),
    "uiCompleteWithinTheIncludedScope": MessageLookupByLibrary.simpleMessage(
      "Полное восстановление в пределах включённых данных",
    ),
    "uiConfigBuiltinNameAdvice": MessageLookupByLibrary.simpleMessage(
      "Используйте другое имя, чтобы избежать неоднозначных ссылок на политики.",
    ),
    "uiConfigBuiltinNameMessage": MessageLookupByLibrary.simpleMessage(
      "Это имя совпадает со встроенной политикой.",
    ),
    "uiConfigDnsEnableTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "Используйте true или false без кавычек.",
    ),
    "uiConfigDnsEnableTypeMessage": MessageLookupByLibrary.simpleMessage(
      "Поле включения DNS должно быть логическим значением.",
    ),
    "uiConfigDnsListEntryAdvice": MessageLookupByLibrary.simpleMessage(
      "Проверьте каждый адрес резолвера или элемент фильтра.",
    ),
    "uiConfigDnsListEntryMessage": MessageLookupByLibrary.simpleMessage(
      "Элементы списка DNS должны быть непустым текстом.",
    ),
    "uiConfigDnsNameserverEmptyAdvice": MessageLookupByLibrary.simpleMessage(
      "Перед применением проверьте переопределения DNS и настройки Core по умолчанию.",
    ),
    "uiConfigDnsNameserverEmptyMessage": MessageLookupByLibrary.simpleMessage(
      "DNS включён без явно заданного сервера имён.",
    ),
    "uiConfigDuplicateNameAdvice": MessageLookupByLibrary.simpleMessage(
      "Используйте уникальные имена узлов и групп и обновите ссылки на них.",
    ),
    "uiConfigDuplicateNameAt": m123,
    "uiConfigDuplicateNameMessage": MessageLookupByLibrary.simpleMessage(
      "Имя узла или группы уже определено.",
    ),
    "uiConfigDynamicMembersAdvice": MessageLookupByLibrary.simpleMessage(
      "Проверьте фактический состав после применения конфигурации.",
    ),
    "uiConfigDynamicMembersMessage": MessageLookupByLibrary.simpleMessage(
      "Итоговый состав зависит от развёртывания и фильтров при запуске.",
    ),
    "uiConfigEffectiveConfigPartialAdvice": MessageLookupByLibrary.simpleMessage(
      "Проверьте эти настройки отдельно; это не итоговая конфигурация Core.",
    ),
    "uiConfigEffectiveConfigPartialMessage":
        MessageLookupByLibrary.simpleMessage(
          "Конфигурация не включает изменения времени выполнения, объединения и платформы.",
        ),
    "uiConfigEmptyConfigAdvice": MessageLookupByLibrary.simpleMessage(
      "Перед применением убедитесь, что это сделано намеренно.",
    ),
    "uiConfigEmptyConfigMessage": MessageLookupByLibrary.simpleMessage(
      "Конфигурация пуста.",
    ),
    "uiConfigEmptyGroupAdvice": MessageLookupByLibrary.simpleMessage(
      "Добавьте в группу узлы, группы или провайдер.",
    ),
    "uiConfigEmptyGroupMessage": MessageLookupByLibrary.simpleMessage(
      "У группы прокси нет источника участников.",
    ),
    "uiConfigEncryptedInputAdvice": MessageLookupByLibrary.simpleMessage(
      "Сохраните ключ расшифровки вместе с резервной копией; для проверки структуры нужна расшифрованная конфигурация.",
    ),
    "uiConfigEncryptedInputMessage": MessageLookupByLibrary.simpleMessage(
      "Сохранённый профиль зашифрован и не расшифровывался при проверке.",
    ),
    "uiConfigEntryMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "Укажите имя, тип и настройки элемента.",
    ),
    "uiConfigEntryMappingMessage": MessageLookupByLibrary.simpleMessage(
      "Элемент должен быть отображением.",
    ),
    "uiConfigGroupTypeUnknownAdvice": MessageLookupByLibrary.simpleMessage(
      "Убедитесь, что установленный Core поддерживает этот тип.",
    ),
    "uiConfigGroupTypeUnknownMessage": MessageLookupByLibrary.simpleMessage(
      "Этот тип группы прокси не поддерживается локальной проверкой.",
    ),
    "uiConfigInputLimitAdvice": MessageLookupByLibrary.simpleMessage(
      "Разделите конфигурацию или уменьшите её размер перед проверкой.",
    ),
    "uiConfigInputLimitMessage": MessageLookupByLibrary.simpleMessage(
      "Конфигурация превышает лимит проверки 16 MiB.",
    ),
    "uiConfigIssuePosition": m124,
    "uiConfigLanWithoutAuthAdvice": MessageLookupByLibrary.simpleMessage(
      "Проверьте адрес прослушивания и настройки аутентификации.",
    ),
    "uiConfigLanWithoutAuthMessage": MessageLookupByLibrary.simpleMessage(
      "Доступ из локальной сети включён без аутентификации прокси.",
    ),
    "uiConfigListTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "Замените значение списком YAML или удалите необязательное поле.",
    ),
    "uiConfigListTypeMessage": MessageLookupByLibrary.simpleMessage(
      "Это поле должно быть списком.",
    ),
    "uiConfigMappingTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "Используйте именованные элементы с их настройками.",
    ),
    "uiConfigMappingTypeMessage": MessageLookupByLibrary.simpleMessage(
      "Это поле должно быть отображением.",
    ),
    "uiConfigMissingProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "Добавьте определение провайдера или удалите эту ссылку.",
    ),
    "uiConfigMissingProviderMessage": MessageLookupByLibrary.simpleMessage(
      "Указанный провайдер прокси не определён.",
    ),
    "uiConfigMissingReferenceAdvice": MessageLookupByLibrary.simpleMessage(
      "Проверьте написание имени или добавьте отсутствующий объект.",
    ),
    "uiConfigMissingReferenceMessage": MessageLookupByLibrary.simpleMessage(
      "Указанный узел или группа не определены.",
    ),
    "uiConfigMissingRuleProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "Добавьте определение провайдера правил или исправьте ссылку.",
    ),
    "uiConfigMissingRuleProviderMessage": MessageLookupByLibrary.simpleMessage(
      "Указанный провайдер правил не определён.",
    ),
    "uiConfigMissingSubRuleAdvice": MessageLookupByLibrary.simpleMessage(
      "Добавьте определение подправила или исправьте ссылку.",
    ),
    "uiConfigMissingSubRuleMessage": MessageLookupByLibrary.simpleMessage(
      "Указанное подправило не определено.",
    ),
    "uiConfigPortRangeAdvice": MessageLookupByLibrary.simpleMessage(
      "Укажите допустимый порт сервера.",
    ),
    "uiConfigPortRangeMessage": MessageLookupByLibrary.simpleMessage(
      "Порт должен быть целым числом от 1 до 65535.",
    ),
    "uiConfigProviderMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "Укажите тип провайдера и его источник.",
    ),
    "uiConfigProviderMappingMessage": MessageLookupByLibrary.simpleMessage(
      "Провайдер должен быть отображением.",
    ),
    "uiConfigProviderReferenceUnknownAdvice":
        MessageLookupByLibrary.simpleMessage(
          "Проверьте имя и содержимое провайдера; пока нельзя считать ссылку недействительной.",
        ),
    "uiConfigProviderReferenceUnknownMessage":
        MessageLookupByLibrary.simpleMessage(
          "Ссылка отсутствует локально и может указывать на объект провайдера.",
        ),
    "uiConfigProviderUnloadedAdvice": MessageLookupByLibrary.simpleMessage(
      "Проверьте содержимое провайдера отдельно; эта проверка его не скачивает.",
    ),
    "uiConfigProviderUnloadedMessage": MessageLookupByLibrary.simpleMessage(
      "Содержимое провайдера и развёртывание узлов при запуске не загружались.",
    ),
    "uiConfigReferenceCycleAdvice": MessageLookupByLibrary.simpleMessage(
      "Удалите одну из ссылок, чтобы разорвать цикл.",
    ),
    "uiConfigReferenceCycleMessage": MessageLookupByLibrary.simpleMessage(
      "Ссылки на узлы, группы или подправила образуют цикл.",
    ),
    "uiConfigReferenceTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "Выберите существующий узел, группу или встроенную политику.",
    ),
    "uiConfigReferenceTypeMessage": MessageLookupByLibrary.simpleMessage(
      "Ссылка на политику должна быть непустым текстом.",
    ),
    "uiConfigRelayProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "Перед использованием проверьте фактическую цепочку.",
    ),
    "uiConfigRelayProviderMessage": MessageLookupByLibrary.simpleMessage(
      "Обновления провайдера могут изменить число и порядок промежуточных узлов.",
    ),
    "uiConfigRemovedProxyTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "Удалите этот узел или замените его поддерживаемым протоколом. Обычный WireGuard по-прежнему поддерживается.",
    ),
    "uiConfigRemovedProxyTypeMessage": MessageLookupByLibrary.simpleMessage(
      "Fluxora больше не поддерживает этот тип прокси.",
    ),
    "uiConfigRequiredTextAdvice": MessageLookupByLibrary.simpleMessage(
      "Укажите непустое текстовое значение.",
    ),
    "uiConfigRequiredTextMessage": MessageLookupByLibrary.simpleMessage(
      "Обязательное текстовое поле отсутствует или пусто.",
    ),
    "uiConfigReview": MessageLookupByLibrary.simpleMessage(
      "Проверка и сравнение конфигурации",
    ),
    "uiConfigReviewSummary": m125,
    "uiConfigRootMappingAdvice": MessageLookupByLibrary.simpleMessage(
      "Используйте отображение YAML или объект JSON в корне документа.",
    ),
    "uiConfigRootMappingMessage": MessageLookupByLibrary.simpleMessage(
      "Корень конфигурации должен быть отображением с текстовыми ключами.",
    ),
    "uiConfigRuleActionUnknownAdvice": MessageLookupByLibrary.simpleMessage(
      "Проверьте поддержку в Core; целевой объект правила не определялся.",
    ),
    "uiConfigRuleActionUnknownMessage": MessageLookupByLibrary.simpleMessage(
      "Локальный парсер не распознаёт это действие правила.",
    ),
    "uiConfigRuleAliasConflictAdvice": MessageLookupByLibrary.simpleMessage(
      "Оставьте одно поле rules, чтобы источник правил был однозначным.",
    ),
    "uiConfigRuleAliasConflictMessage": MessageLookupByLibrary.simpleMessage(
      "Одновременно присутствуют старое и новое поля правил.",
    ),
    "uiConfigRuleProviderAdvice": MessageLookupByLibrary.simpleMessage(
      "Укажите тип, поведение и источник провайдера правил.",
    ),
    "uiConfigRuleTypeAdvice": MessageLookupByLibrary.simpleMessage(
      "Укажите поддерживаемое действие, значение для сопоставления и целевой объект.",
    ),
    "uiConfigRuleTypeMessage": MessageLookupByLibrary.simpleMessage(
      "Правило должно быть непустым текстом.",
    ),
    "uiConfigRuleValueAdvice": MessageLookupByLibrary.simpleMessage(
      "Укажите домен, сеть, условие или провайдер, необходимые для этого правила.",
    ),
    "uiConfigRuleValueMessage": MessageLookupByLibrary.simpleMessage(
      "В правиле отсутствует значение для сопоставления.",
    ),
    "uiConfigRuntimeNotVerifiedAdvice": MessageLookupByLibrary.simpleMessage(
      "После явного применения конфигурации проверьте фактическое поведение Core и провайдеров.",
    ),
    "uiConfigRuntimeNotVerifiedMessage": MessageLookupByLibrary.simpleMessage(
      "Предварительная проверка без изменений не подтверждает успешную работу.",
    ),
    "uiConfigScriptNotExecutedAdvice": MessageLookupByLibrary.simpleMessage(
      "Конфигурация неполная; итоговый вывод скрипта не проверен.",
    ),
    "uiConfigScriptNotExecutedMessage": MessageLookupByLibrary.simpleMessage(
      "Активный скрипт не выполнялся при проверке.",
    ),
    "uiConfigScriptReferenceUnknownAdvice": MessageLookupByLibrary.simpleMessage(
      "Проверьте вывод скрипта, прежде чем подтверждать корректность ссылки.",
    ),
    "uiConfigScriptReferenceUnknownMessage":
        MessageLookupByLibrary.simpleMessage(
          "Ссылка может вести к объекту, создаваемому активным скриптом, который не запускался.",
        ),
    "uiConfigSelfReferenceAdvice": MessageLookupByLibrary.simpleMessage(
      "Удалите ссылку на саму себя.",
    ),
    "uiConfigSelfReferenceMessage": MessageLookupByLibrary.simpleMessage(
      "Политика ссылается сама на себя.",
    ),
    "uiConfigSubRuleListAdvice": MessageLookupByLibrary.simpleMessage(
      "Замените это значение списком правил.",
    ),
    "uiConfigSubRuleListMessage": MessageLookupByLibrary.simpleMessage(
      "Подправило должно содержать список правил.",
    ),
    "uiConfigSyntaxAdvice": MessageLookupByLibrary.simpleMessage(
      "Проверьте отступы, кавычки, скобки и повторяющиеся ключи.",
    ),
    "uiConfigSyntaxMessage": MessageLookupByLibrary.simpleMessage(
      "Не удалось разобрать документ YAML или JSON.",
    ),
    "uiConfigTlsVerificationDisabledAdvice":
        MessageLookupByLibrary.simpleMessage(
          "Включите проверку сертификата, если сервер её поддерживает.",
        ),
    "uiConfigTlsVerificationDisabledMessage":
        MessageLookupByLibrary.simpleMessage(
          "Проверка сертификата TLS отключена.",
        ),
    "uiConfigUnsupportedDocumentAdvice": MessageLookupByLibrary.simpleMessage(
      "Используйте обычные отображения, списки и скалярные значения без рекурсивных псевдонимов.",
    ),
    "uiConfigUnsupportedDocumentMessage": MessageLookupByLibrary.simpleMessage(
      "Документ содержит неподдерживаемые или рекурсивные значения.",
    ),
    "uiConfigurationQueued": MessageLookupByLibrary.simpleMessage(
      "Конфигурация ожидает применения",
    ),
    "uiConfirmRestore": MessageLookupByLibrary.simpleMessage(
      "Подтвердить восстановление",
    ),
    "uiConfirmingWritesLocalConfiguration":
        MessageLookupByLibrary.simpleMessage(
          "После подтверждения локальная конфигурация будет записана.",
        ),
    "uiConnectOverThisNetworkWithoutAProxyHop":
        MessageLookupByLibrary.simpleMessage(
          "Подключение через текущую сеть без промежуточного прокси",
        ),
    "uiConnectionActiveStatus": MessageLookupByLibrary.simpleMessage("Активно"),
    "uiConnectionBasics": MessageLookupByLibrary.simpleMessage(
      "Основные параметры подключения",
    ),
    "uiConnectionClosed": MessageLookupByLibrary.simpleMessage(
      "Соединение закрыто",
    ),
    "uiConnectionPath": MessageLookupByLibrary.simpleMessage(
      "Маршрут соединения",
    ),
    "uiConnectionRouting": MessageLookupByLibrary.simpleMessage(
      "Подключение и маршрутизация",
    ),
    "uiConnectionsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Данные о соединениях недоступны",
    ),
    "uiControllerAccessWasDenied": MessageLookupByLibrary.simpleMessage(
      "Доступ к контроллеру запрещён (403).",
    ),
    "uiControllerAuthenticationFailedCheckTheActiveControllerSecret":
        MessageLookupByLibrary.simpleMessage(
          "Аутентификация контроллера не удалась (401). Проверьте секретный ключ активного контроллера.",
        ),
    "uiControllerAuthenticationFailedReconnectTheServiceAndRetry":
        MessageLookupByLibrary.simpleMessage(
          "Не удалось выполнить аутентификацию контроллера. Переподключите службу и повторите попытку.",
        ),
    "uiCopyAllResults": MessageLookupByLibrary.simpleMessage(
      "Скопировать все результаты",
    ),
    "uiCoreDirectoryUnavailable": MessageLookupByLibrary.simpleMessage(
      "Не удалось подготовить каталог конфигурации ядра.",
    ),
    "uiCoreRouting": MessageLookupByLibrary.simpleMessage("Маршрутизация ядра"),
    "uiCouldNotCopyTryAgain": MessageLookupByLibrary.simpleMessage(
      "Не удалось скопировать. Повторите попытку.",
    ),
    "uiCouldNotImportTheIcon": MessageLookupByLibrary.simpleMessage(
      "Не удалось импортировать значок",
    ),
    "uiCouldNotLoadQureIconSet": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить набор значков Qure",
    ),
    "uiCouldNotLoadRulesRetry": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить правила · Повторить",
    ),
    "uiCouldNotReachTheControllerCheckThatThe":
        MessageLookupByLibrary.simpleMessage(
          "Не удалось связаться с контроллером. Убедитесь, что ядро всё ещё работает.",
        ),
    "uiCouldNotReadCoreHistoryCheckTheService":
        MessageLookupByLibrary.simpleMessage(
          "Не удалось прочитать историю ядра. Проверьте службу и повторите попытку.",
        ),
    "uiCouldNotRemoveSet": MessageLookupByLibrary.simpleMessage(
      "Не удалось удалить набор",
    ),
    "uiCouldNotSavePleaseRetry": MessageLookupByLibrary.simpleMessage(
      "Не удалось сохранить. Повторите попытку.",
    ),
    "uiCouldNotUseTheImageOrSaveSettings": MessageLookupByLibrary.simpleMessage(
      "Не удалось использовать изображение или сохранить настройки. Выберите изображение размером менее 20 MB и проверьте свободное место.",
    ),
    "uiCountsTrafficThroughFluxoraIncludingDirectConnectionsThis":
        MessageLookupByLibrary.simpleMessage(
          "Учитывается только трафик, проходящий через Fluxora, включая прямые подключения. Это не расход всего устройства, не счёт оператора и не остаток подписки.\n\nДоли приложений рассчитываются по наблюдаемому трафику приложений. Неопознанный трафик остаётся неизвестным, а общие идентификаторы учитываются вместе. Приостановки записи, неожиданные завершения и изменения даты могут приводить к неполным записям.\n\nДанные хранятся локально без адресов назначения и не включаются в резервные копии конфигурации. Записи группируются по местной дате: ежедневные хранятся 13 месяцев, почасовые — 45 дней. Итоги за всё время сохраняются.",
        ),
    "uiCoverageAccuracy": MessageLookupByLibrary.simpleMessage(
      "Охват и точность",
    ),
    "uiCreateApplicationRule": MessageLookupByLibrary.simpleMessage(
      "Создать правило для приложения",
    ),
    "uiCropIcon": MessageLookupByLibrary.simpleMessage("Обрезать значок"),
    "uiCsv": MessageLookupByLibrary.simpleMessage("CSV"),
    "uiCurrentNodeNotInFilter": MessageLookupByLibrary.simpleMessage(
      "Текущий узел не отображается в отфильтрованных результатах.",
    ),
    "uiCurrentNodeUnavailable": MessageLookupByLibrary.simpleMessage(
      "Текущий узел больше недоступен. Выберите другой узел.",
    ),
    "uiCurrentPeriod": MessageLookupByLibrary.simpleMessage("Текущий период"),
    "uiCurrentProfile": MessageLookupByLibrary.simpleMessage("Текущий профиль"),
    "uiCustomIcon": MessageLookupByLibrary.simpleMessage("Свой значок"),
    "uiDNSIsDisabledInTheCurrentCoreConfiguration":
        MessageLookupByLibrary.simpleMessage(
          "DNS отключён в текущей конфигурации ядра.",
        ),
    "uiDNSLookup": MessageLookupByLibrary.simpleMessage("DNS-запрос"),
    "uiDNSOverride": MessageLookupByLibrary.simpleMessage(
      "Переопределение DNS",
    ),
    "uiDNSQuery": MessageLookupByLibrary.simpleMessage("DNS-запрос"),
    "uiDNSRespondedWithNoRecordsOfThisType":
        MessageLookupByLibrary.simpleMessage(
          "DNS ответил, но записей этого типа нет. Попробуйте IPv4, IPv6 или другой тип записи.",
        ),
    "uiDNSResponseError": MessageLookupByLibrary.simpleMessage(
      "Ошибка ответа DNS",
    ),
    "uiDNSServer": MessageLookupByLibrary.simpleMessage("DNS-сервер"),
    "uiDailyUsage": MessageLookupByLibrary.simpleMessage("Ежедневный расход"),
    "uiDay": MessageLookupByLibrary.simpleMessage("День"),
    "uiDaysThisMonth": MessageLookupByLibrary.simpleMessage(
      "Дни текущего месяца",
    ),
    "uiDedicatedMonochromeFControlledByTraySettings":
        MessageLookupByLibrary.simpleMessage(
          "Отдельная одноцветная буква F, вид которой определяется настройками трея.",
        ),
    "uiDefaultProfile": MessageLookupByLibrary.simpleMessage(
      "Профиль по умолчанию",
    ),
    "uiDefaultSize": MessageLookupByLibrary.simpleMessage(
      "Размер по умолчанию",
    ),
    "uiDepth": MessageLookupByLibrary.simpleMessage("Глубина"),
    "uiDevelopmentPreview": MessageLookupByLibrary.simpleMessage(
      "Предварительная версия для разработки",
    ),
    "uiDirectWARP": MessageLookupByLibrary.simpleMessage(
      "Прямое подключение WARP",
    ),
    "uiDisplayFilters": MessageLookupByLibrary.simpleMessage(
      "Отображение и фильтры",
    ),
    "uiDisplayIsLimitedTotalChanges": m126,
    "uiDisplayMaterial": MessageLookupByLibrary.simpleMessage(
      "Отображение и материалы",
    ),
    "uiDownloadShare": MessageLookupByLibrary.simpleMessage("Доля загрузок"),
    "uiDragToPreview": MessageLookupByLibrary.simpleMessage(
      "Перетащите для предпросмотра",
    ),
    "uiDuration": MessageLookupByLibrary.simpleMessage("Длительность"),
    "uiEDNSOptions": MessageLookupByLibrary.simpleMessage("Параметры EDNS"),
    "uiEditorDraft": MessageLookupByLibrary.simpleMessage("Черновик редактора"),
    "uiEnableAppRecording": MessageLookupByLibrary.simpleMessage(
      "Включить запись по приложениям",
    ),
    "uiEnableReminder": MessageLookupByLibrary.simpleMessage(
      "Включить напоминание",
    ),
    "uiEnableToSeeUsageByApp": MessageLookupByLibrary.simpleMessage(
      "Включите, чтобы видеть расход по приложениям",
    ),
    "uiEnableTrafficStatistics": MessageLookupByLibrary.simpleMessage(
      "Включить статистику трафика",
    ),
    "uiEnterAPositiveQuotaAStartDayFrom": MessageLookupByLibrary.simpleMessage(
      "Укажите положительный лимит, день начала от 1 до 31 и хотя бы один порог уведомления.",
    ),
    "uiEnterAUDPTCPDoHDoTOrDoQ": MessageLookupByLibrary.simpleMessage(
      "Введите резолвер UDP, TCP, DoH, DoT или DoQ без учётных данных, параметров запроса и фрагментов конфигурации.",
    ),
    "uiEnterAValidDomainNameIncludingIDNOr":
        MessageLookupByLibrary.simpleMessage(
          "Введите допустимое доменное имя, включая IDN или Punycode.",
        ),
    "uiEnterAValidHTTPSURL": MessageLookupByLibrary.simpleMessage(
      "Введите допустимый URL HTTP(S)",
    ),
    "uiEnterAValidPortOrPortRange": MessageLookupByLibrary.simpleMessage(
      "Введите допустимый порт или диапазон портов",
    ),
    "uiError": MessageLookupByLibrary.simpleMessage("Ошибка"),
    "uiErrorAgeKeyGeneration": MessageLookupByLibrary.simpleMessage(
      "Не удалось создать пару ключей AGE.",
    ),
    "uiErrorAndroidStopUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Android не подтвердил остановку VPN-сервиса.",
    ),
    "uiErrorBackupAmbiguousEntry": MessageLookupByLibrary.simpleMessage(
      "Резервная копия содержит неоднозначную или неподдерживаемую запись ZIP.",
    ),
    "uiErrorBackupChecksum": MessageLookupByLibrary.simpleMessage(
      "Проверка контрольной суммы файла резервной копии не пройдена.",
    ),
    "uiErrorBackupContentsLimit": MessageLookupByLibrary.simpleMessage(
      "Содержимое резервной копии превышает допустимый размер.",
    ),
    "uiErrorBackupDamaged": MessageLookupByLibrary.simpleMessage(
      "Резервная копия повреждена или имеет недопустимую структуру.",
    ),
    "uiErrorBackupEmptyOrTooLarge": MessageLookupByLibrary.simpleMessage(
      "Резервная копия пуста или превышает 128 МиБ.",
    ),
    "uiErrorBackupEntryCount": MessageLookupByLibrary.simpleMessage(
      "Резервная копия содержит недопустимое число записей.",
    ),
    "uiErrorBackupEntrySize": MessageLookupByLibrary.simpleMessage(
      "Запись резервной копии превышает заявленный размер.",
    ),
    "uiErrorBackupExpandedLimit": MessageLookupByLibrary.simpleMessage(
      "Распакованная резервная копия превышает допустимые размеры.",
    ),
    "uiErrorBackupIdentity": m127,
    "uiErrorBackupIncomplete": MessageLookupByLibrary.simpleMessage(
      "Резервная копия неполна или содержит недопустимые ссылки. Ничего не восстановлено.",
    ),
    "uiErrorBackupIntegrity": MessageLookupByLibrary.simpleMessage(
      "Проверка целостности резервной копии не пройдена.",
    ),
    "uiErrorBackupInvalidScriptList": MessageLookupByLibrary.simpleMessage(
      "Список скриптов в резервной копии недействителен.",
    ),
    "uiErrorBackupInvalidZipEntry": MessageLookupByLibrary.simpleMessage(
      "Резервная копия содержит недопустимую запись ZIP.",
    ),
    "uiErrorBackupItemLimit": m128,
    "uiErrorBackupLimit": m129,
    "uiErrorBackupManifest": MessageLookupByLibrary.simpleMessage(
      "Манифест резервной копии не соответствует файлам.",
    ),
    "uiErrorBackupMetadata": m130,
    "uiErrorBackupMissingConfig": MessageLookupByLibrary.simpleMessage(
      "В резервной копии отсутствует config.json.",
    ),
    "uiErrorBackupMultipleProfiles": MessageLookupByLibrary.simpleMessage(
      "В резервной копии найдено несколько файлов содержимого одного профиля.",
    ),
    "uiErrorBackupRequiredScript": MessageLookupByLibrary.simpleMessage(
      "Отсутствует содержимое обязательного скрипта.",
    ),
    "uiErrorBackupSettingsObject": MessageLookupByLibrary.simpleMessage(
      "Настройки резервной копии должны быть объектом JSON.",
    ),
    "uiErrorBackupUnsafePath": MessageLookupByLibrary.simpleMessage(
      "Эта резервная копия содержит небезопасный путь.",
    ),
    "uiErrorBackupUnsupportedFormat": MessageLookupByLibrary.simpleMessage(
      "Формат или версия схемы резервной копии не поддерживается.",
    ),
    "uiErrorChangeLauncherIcon": MessageLookupByLibrary.simpleMessage(
      "Не удалось изменить значок приложения.",
    ),
    "uiErrorCompressedResponse": MessageLookupByLibrary.simpleMessage(
      "Сжатый ответ повреждён или неполон.",
    ),
    "uiErrorControllerEndpoint": MessageLookupByLibrary.simpleMessage(
      "Адрес локального контроллера недействителен. Проверьте настройки контроллера.",
    ),
    "uiErrorCoreConfigNotApplied": MessageLookupByLibrary.simpleMessage(
      "Конфигурация ядра не применена.",
    ),
    "uiErrorCoreConfigSetup": MessageLookupByLibrary.simpleMessage(
      "Ядро не подтвердило настройку конфигурации.",
    ),
    "uiErrorCoreConfigUpdate": MessageLookupByLibrary.simpleMessage(
      "Ядро не подтвердило обновление конфигурации.",
    ),
    "uiErrorCoreDestroyed": MessageLookupByLibrary.simpleMessage(
      "Сервис ядра уже уничтожен.",
    ),
    "uiErrorCoreGroupsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Группы прокси ядра недоступны.",
    ),
    "uiErrorCoreInitUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Ядро не подтвердило инициализацию.",
    ),
    "uiErrorCoreListenerStop": MessageLookupByLibrary.simpleMessage(
      "Ядро не подтвердило остановку слушателя.",
    ),
    "uiErrorCoreNodeSelection": MessageLookupByLibrary.simpleMessage(
      "Ядро не подтвердило выбор узла.",
    ),
    "uiErrorCoreReadyTimeout": m131,
    "uiErrorCoreStopUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Ядро не подтвердило завершение работы.",
    ),
    "uiErrorCoreSubscriptionRead": MessageLookupByLibrary.simpleMessage(
      "Ядро не вернуло конфигурацию подписки.",
    ),
    "uiErrorCoreSyncUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "Ядро не подтвердило синхронизацию состояния.",
    ),
    "uiErrorCoreTransportDisconnected": MessageLookupByLibrary.simpleMessage(
      "Транспорт ядра отключён.",
    ),
    "uiErrorCoreTransportStopping": MessageLookupByLibrary.simpleMessage(
      "Транспорт ядра завершает работу.",
    ),
    "uiErrorDavAuthentication": MessageLookupByLibrary.simpleMessage(
      "Ошибка аутентификации. Проверьте имя пользователя и пароль.",
    ),
    "uiErrorDavMissingBackup": MessageLookupByLibrary.simpleMessage(
      "Файл резервной копии не найден на сервере.",
    ),
    "uiErrorDavNetwork": MessageLookupByLibrary.simpleMessage(
      "Не удалось подключиться к сети. Проверьте подключение к Интернету и адрес сервера WebDAV.",
    ),
    "uiErrorDavOperation": m132,
    "uiErrorDavPermission": MessageLookupByLibrary.simpleMessage(
      "Доступ запрещён. Проверьте права учётной записи.",
    ),
    "uiErrorDavStorage": MessageLookupByLibrary.simpleMessage(
      "Хранилище сервера заполнено. Освободите место на сервере WebDAV.",
    ),
    "uiErrorDavStoreUnconfirmed": m133,
    "uiErrorDavTimeout": MessageLookupByLibrary.simpleMessage(
      "Истекло время ожидания операции. Проверьте подключение к сети или повторите попытку позже.",
    ),
    "uiErrorDelayEmpty": MessageLookupByLibrary.simpleMessage(
      "Ядро вернуло пустой ответ о задержке.",
    ),
    "uiErrorIconCollectionCount": MessageLookupByLibrary.simpleMessage(
      "Можно импортировать не более 8 наборов значков.",
    ),
    "uiErrorIconCollectionFormat": MessageLookupByLibrary.simpleMessage(
      "Набор значков должен содержать название и список icons с полями name и url.",
    ),
    "uiErrorIconCollectionStorage": MessageLookupByLibrary.simpleMessage(
      "Перед импортом другого набора значков устраните ошибку сохранённого набора.",
    ),
    "uiErrorIconCollectionTooLarge": MessageLookupByLibrary.simpleMessage(
      "Размер набора значков не должен превышать 2 МиБ.",
    ),
    "uiErrorIconCollectionTotal": MessageLookupByLibrary.simpleMessage(
      "Общий размер импортированных наборов значков не должен превышать 8 MiB.",
    ),
    "uiErrorIconCount": MessageLookupByLibrary.simpleMessage(
      "Набор должен содержать от 1 до 10 000 значков.",
    ),
    "uiErrorIconEntry": MessageLookupByLibrary.simpleMessage(
      "Каждому значку нужны допустимое имя и адрес HTTP(S).",
    ),
    "uiErrorIconUrl": MessageLookupByLibrary.simpleMessage(
      "Введите адрес HTTP или HTTPS без встроенных учётных данных.",
    ),
    "uiErrorLauncherIconResponse": MessageLookupByLibrary.simpleMessage(
      "Система вернула некорректные данные значка приложения.",
    ),
    "uiErrorLegacyBackupMetadata": MessageLookupByLibrary.simpleMessage(
      "Не удалось прочитать метаданные базы данных старой копии.",
    ),
    "uiErrorLegacyBackupMissingProfile": MessageLookupByLibrary.simpleMessage(
      "В старой резервной копии отсутствует обязательный профиль.",
    ),
    "uiErrorMacCoreAuthorization": m134,
    "uiErrorMrsNotCached": m135,
    "uiErrorNodeOverrides": MessageLookupByLibrary.simpleMessage(
      "Локальные переопределения узлов недействительны.",
    ),
    "uiErrorPreviousCoreRunning": MessageLookupByLibrary.simpleMessage(
      "Остановка предыдущего экземпляра ядра не подтверждена. Новый экземпляр не запущен.",
    ),
    "uiErrorPrivateDnsHostnameInvalid": MessageLookupByLibrary.simpleMessage(
      "Android Private DNS передал недопустимое имя узла. Проверьте его настройки и повторите попытку.",
    ),
    "uiErrorPrivateDnsUnavailable": MessageLookupByLibrary.simpleMessage(
      "Частный DNS Android недоступен. Подключитесь к сети заново и повторите попытку, оставив частный DNS включённым.",
    ),
    "uiErrorProfileYaml": MessageLookupByLibrary.simpleMessage(
      "Текущий профиль не содержит корректную конфигурацию YAML. Узлы не сохранены.",
    ),
    "uiErrorProviderReadTimeout": MessageLookupByLibrary.simpleMessage(
      "Истекло время ожидания чтения узлов провайдера.",
    ),
    "uiErrorResponseEmpty": MessageLookupByLibrary.simpleMessage(
      "Сервер вернул пустой ответ.",
    ),
    "uiErrorResponseTooLarge": MessageLookupByLibrary.simpleMessage(
      "Размер ответа превышает ограничение в 64 MiB.",
    ),
    "uiErrorRestoreFailed": MessageLookupByLibrary.simpleMessage(
      "Восстановление резервной копии не удалось. Непроверенные технические сведения скрыты.",
    ),
    "uiErrorRestoreIconSettings": MessageLookupByLibrary.simpleMessage(
      "Не удалось восстановить предыдущие настройки значка.",
    ),
    "uiErrorRestoreNotDirectory": MessageLookupByLibrary.simpleMessage(
      "Место восстановления не является каталогом.",
    ),
    "uiErrorRestoreOutsideRoot": MessageLookupByLibrary.simpleMessage(
      "Путь восстановления выходит за пределы каталога данных.",
    ),
    "uiErrorRestorePreviewFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось подготовить надёжный просмотр восстановления. Проверьте формат копии и локальное хранилище.",
    ),
    "uiErrorRestorePreviewStale": MessageLookupByLibrary.simpleMessage(
      "Настройки изменились во время просмотра. Снова просмотрите резервную копию.",
    ),
    "uiErrorRestoreRedirectedPath": MessageLookupByLibrary.simpleMessage(
      "Место восстановления содержит перенаправленный путь.",
    ),
    "uiErrorRestoreRollbackIncomplete": MessageLookupByLibrary.simpleMessage(
      "Восстановление не удалось, и откат не завершён. Снимок восстановления сохранён в каталоге данных.",
    ),
    "uiErrorRestoreRolledBack": MessageLookupByLibrary.simpleMessage(
      "Восстановление не удалось. Предыдущие файлы и настройки восстановлены.",
    ),
    "uiErrorRestoreSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось сохранить восстановленные настройки.",
    ),
    "uiErrorRestoreSnapshotLimit": MessageLookupByLibrary.simpleMessage(
      "Локальный снимок восстановления превышает 256 МиБ.",
    ),
    "uiErrorRestoreSymbolicLink": MessageLookupByLibrary.simpleMessage(
      "Место восстановления содержит символическую ссылку.",
    ),
    "uiErrorRollbackSaveFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось сохранить состояние отката.",
    ),
    "uiErrorSaveIconSettings": MessageLookupByLibrary.simpleMessage(
      "Не удалось сохранить настройки значка.",
    ),
    "uiErrorSaveNodeOverrides": MessageLookupByLibrary.simpleMessage(
      "Не удалось сохранить локальные переопределения узлов. Повторите попытку.",
    ),
    "uiErrorSpeedTestStartService": MessageLookupByLibrary.simpleMessage(
      "Перед проверкой скорости запустите сервис.",
    ),
    "uiErrorSpeedTestUnavailable": MessageLookupByLibrary.simpleMessage(
      "Проверка скорости недоступна.",
    ),
    "uiErrorUpdateNotificationIcon": MessageLookupByLibrary.simpleMessage(
      "Не удалось обновить значок уведомления.",
    ),
    "uiErrorWarpProbeTimeout": MessageLookupByLibrary.simpleMessage(
      "Истекло время ожидания проверки WARP.",
    ),
    "uiErrorWarpProbeUnavailable": MessageLookupByLibrary.simpleMessage(
      "Проверка WARP недоступна.",
    ),
    "uiErrorsFound": MessageLookupByLibrary.simpleMessage("Обнаружены ошибки"),
    "uiEstimatedBudgetReached": MessageLookupByLibrary.simpleMessage(
      "Расчётная дата достижения лимита",
    ),
    "uiEstimatedDailyAverage": MessageLookupByLibrary.simpleMessage(
      "Среднее за день по оценке",
    ),
    "uiEveryday": MessageLookupByLibrary.simpleMessage("Повседневная сеть"),
    "uiExactByteDetails": MessageLookupByLibrary.simpleMessage(
      "Точные значения в байтах",
    ),
    "uiExcludesWARPAccountsHelperCredentialsRuntimeHistoryShared":
        MessageLookupByLibrary.simpleMessage(
          "Не включает учётные записи WARP, данные авторизации вспомогательной службы, историю работы, общие кэши правил, геоданные и состояние сети системы. Внешним поставщикам всё ещё может требоваться доступ к сети.",
        ),
    "uiExclusionEmptyGroup": m136,
    "uiExpandNavigation": MessageLookupByLibrary.simpleMessage(
      "Развернуть навигацию",
    ),
    "uiExportBackup": MessageLookupByLibrary.simpleMessage(
      "Экспортировать резервную копию",
    ),
    "uiExportIncompleteBackup": MessageLookupByLibrary.simpleMessage(
      "Экспортировать неполную резервную копию",
    ),
    "uiFallbackGroup": MessageLookupByLibrary.simpleMessage("Резервная группа"),
    "uiFileIntegrityVerified": MessageLookupByLibrary.simpleMessage(
      "Целостность файлов подтверждена",
    ),
    "uiFilterDomains": MessageLookupByLibrary.simpleMessage("Фильтр доменов"),
    "uiFluid": MessageLookupByLibrary.simpleMessage("Плавность"),
    "uiFluxoraProxyUsageOnThisDeviceReachedOf": m137,
    "uiFontSize": MessageLookupByLibrary.simpleMessage("Размер шрифта"),
    "uiFormattingOnly": MessageLookupByLibrary.simpleMessage(
      "Только форматирование",
    ),
    "uiFreezeView": MessageLookupByLibrary.simpleMessage(
      "Зафиксировать представление",
    ),
    "uiFrostStrength": MessageLookupByLibrary.simpleMessage("Сила матирования"),
    "uiFrostedGlass": MessageLookupByLibrary.simpleMessage("Матовое стекло"),
    "uiGroupsMatchingCurrentDefinitions": MessageLookupByLibrary.simpleMessage(
      "Группы, соответствующие текущим определениям",
    ),
    "uiH": MessageLookupByLibrary.simpleMessage("ч"),
    "uiHTTPSService": MessageLookupByLibrary.simpleMessage("Служба HTTPS"),
    "uiHaveFun": MessageLookupByLibrary.simpleMessage(
      "Приятной работы с Fluxora",
    ),
    "uiHighLatency": MessageLookupByLibrary.simpleMessage("Высокая задержка"),
    "uiHistory": MessageLookupByLibrary.simpleMessage("История запросов"),
    "uiHistoryIsReadOnlyOfflineConnectTheService":
        MessageLookupByLibrary.simpleMessage(
          "В офлайне история доступна только для чтения. Подключитесь к сервису, чтобы изменить настройки.",
        ),
    "uiHit": MessageLookupByLibrary.simpleMessage("Попадание"),
    "uiHorizontalPosition": MessageLookupByLibrary.simpleMessage(
      "Положение по горизонтали",
    ),
    "uiHourlyUsage": MessageLookupByLibrary.simpleMessage("Почасовой расход"),
    "uiIConfirmExportingSecretsInPlaintext":
        MessageLookupByLibrary.simpleMessage(
          "Я понимаю, что в незашифрованной резервной копии могут быть раскрыты учетные данные и пароли.",
        ),
    "uiIPInformation": MessageLookupByLibrary.simpleMessage("Сведения об IP"),
    "uiIPv4Address": MessageLookupByLibrary.simpleMessage("Адрес IPv4"),
    "uiIPv4IPv6UseSystemResolutionWithoutStartingThe":
        MessageLookupByLibrary.simpleMessage(
          "IPv4 / IPv6 разрешаются системой без запуска службы. Для других типов требуется ядро. На результаты могут влиять системный DNS, hosts или VPN.",
        ),
    "uiIPv6Address": MessageLookupByLibrary.simpleMessage("Адрес IPv6"),
    "uiIconImageInvalid": MessageLookupByLibrary.simpleMessage(
      "Выберите доступное изображение размером до 2 МБ",
    ),
    "uiIconLibrary": MessageLookupByLibrary.simpleMessage("Библиотека значков"),
    "uiIconSetURL": MessageLookupByLibrary.simpleMessage("URL набора значков"),
    "uiIconSetsCouldNotBeRead": MessageLookupByLibrary.simpleMessage(
      "Не удалось прочитать наборы значков",
    ),
    "uiIconSetsCouldNotBeReadSavedData": m138,
    "uiIconSettingFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось установить значок",
    ),
    "uiIdentifiedOnly": MessageLookupByLibrary.simpleMessage(
      "Только распознанные",
    ),
    "uiImportFile": MessageLookupByLibrary.simpleMessage("Импорт файла"),
    "uiImportIconSetFromURL": MessageLookupByLibrary.simpleMessage(
      "Импорт набора значков по URL",
    ),
    "uiImportImage": MessageLookupByLibrary.simpleMessage(
      "Импортировать изображение",
    ),
    "uiImportURL": MessageLookupByLibrary.simpleMessage("Импорт по URL"),
    "uiIncludedAndExcludedData": MessageLookupByLibrary.simpleMessage(
      "Включённые и исключённые данные",
    ),
    "uiIncludesSettingsProfileBodiesDownloadedProxyProviderCaches":
        MessageLookupByLibrary.simpleMessage(
          "Включает настройки, содержимое профилей, загруженные кэши поставщиков прокси, скрипты, настройки цепочек, переопределения узлов и наборы значков.",
        ),
    "uiIncompleteBackupOrInvalidConfiguration":
        MessageLookupByLibrary.simpleMessage(
          "Неполная резервная копия или недопустимая конфигурация",
        ),
    "uiIncompleteRecordsQuotaAlertsAreSuppressed":
        MessageLookupByLibrary.simpleMessage(
          "Записи неполные; предупреждения о лимите отключены.",
        ),
    "uiInitiatorNotProvided": MessageLookupByLibrary.simpleMessage(
      "Инициатор: не предоставлен",
    ),
    "uiInterfaceMaterial": MessageLookupByLibrary.simpleMessage(
      "Материал интерфейса",
    ),
    "uiInvalidRegularExpression": MessageLookupByLibrary.simpleMessage(
      "Недопустимое регулярное выражение",
    ),
    "uiIpSourcesUnavailable": MessageLookupByLibrary.simpleMessage(
      "Ни один сервис публичного IP не вернул корректные данные.",
    ),
    "uiItems": MessageLookupByLibrary.simpleMessage("элементов"),
    "uiKeepsGlobalHistory": MessageLookupByLibrary.simpleMessage(
      "Общая история сохраняется",
    ),
    "uiKeepsSessionCountersAndAppRecords": MessageLookupByLibrary.simpleMessage(
      "Счётчики сессии и записи приложений сохраняются",
    ),
    "uiLastObservation": MessageLookupByLibrary.simpleMessage(
      "Последнее наблюдение",
    ),
    "uiLastSaved": MessageLookupByLibrary.simpleMessage("Последнее сохранение"),
    "uiLatencyNotTested": MessageLookupByLibrary.simpleMessage(
      "Задержка не проверена",
    ),
    "uiLatencyTestFailed": MessageLookupByLibrary.simpleMessage(
      "Проверка задержки не удалась",
    ),
    "uiLaunchAnimation": MessageLookupByLibrary.simpleMessage(
      "Анимация запуска",
    ),
    "uiLegacyBackupsFromOtherClientsImportProfilesOnly":
        MessageLookupByLibrary.simpleMessage(
          "Из резервных копий других клиентов в старом формате импортируются только профили.",
        ),
    "uiLegacyFormatNoIntegrityManifest": MessageLookupByLibrary.simpleMessage(
      "Старый формат: нет манифеста целостности",
    ),
    "uiLensStrength": MessageLookupByLibrary.simpleMessage(
      "Сила эффекта линзы",
    ),
    "uiLifetimeTraffic": MessageLookupByLibrary.simpleMessage(
      "Трафик за всё время",
    ),
    "uiLightIcon": MessageLookupByLibrary.simpleMessage("Светлый значок"),
    "uiLine": MessageLookupByLibrary.simpleMessage("строка"),
    "uiLiquidGlass": MessageLookupByLibrary.simpleMessage("Жидкое стекло"),
    "uiLive": MessageLookupByLibrary.simpleMessage("В реальном времени"),
    "uiLiveSpeed": MessageLookupByLibrary.simpleMessage("Текущая скорость"),
    "uiLoadingConfigurationOptions": MessageLookupByLibrary.simpleMessage(
      "Загрузка параметров конфигурации",
    ),
    "uiLoadingConnections": MessageLookupByLibrary.simpleMessage(
      "Загрузка соединений…",
    ),
    "uiLocateCurrentNode": MessageLookupByLibrary.simpleMessage(
      "Найти текущий узел",
    ),
    "uiLockedResumeAutomaticSelection": MessageLookupByLibrary.simpleMessage(
      "Закреплено · вернуться к автоматическому выбору",
    ),
    "uiLockedTapAgainToResumeAutomaticSelection":
        MessageLookupByLibrary.simpleMessage(
          "Закреплено · нажмите ещё раз для автоматического выбора",
        ),
    "uiLookingUp": MessageLookupByLibrary.simpleMessage("Поиск…"),
    "uiLookup": MessageLookupByLibrary.simpleMessage("Ручной запрос"),
    "uiLookupCancelled": MessageLookupByLibrary.simpleMessage("Поиск отменён."),
    "uiLookupComplete": MessageLookupByLibrary.simpleMessage("Поиск завершён"),
    "uiMailServer": MessageLookupByLibrary.simpleMessage("Почтовый сервер"),
    "uiManualLockResumeAutomatic": MessageLookupByLibrary.simpleMessage(
      "Закреплено вручную · вернуться к автоматическому выбору",
    ),
    "uiMatchIconByName": MessageLookupByLibrary.simpleMessage(
      "Подбор значка по имени",
    ),
    "uiMatchedRule": MessageLookupByLibrary.simpleMessage(
      "Сработавшее правило",
    ),
    "uiMilliseconds": m139,
    "uiMiss": MessageLookupByLibrary.simpleMessage("Промах"),
    "uiMissingOrInvalidContentsBlockRestore":
        MessageLookupByLibrary.simpleMessage(
          "Восстановление невозможно: содержимое отсутствует или недопустимо.",
        ),
    "uiMonochromeFTintedByTheSystem": MessageLookupByLibrary.simpleMessage(
      "Одноцветная буква F, цвет которой задаёт система.",
    ),
    "uiMonth": MessageLookupByLibrary.simpleMessage("Месяц"),
    "uiMonthlyHistory": MessageLookupByLibrary.simpleMessage(
      "История по месяцам",
    ),
    "uiMonthlyStartDay": MessageLookupByLibrary.simpleMessage(
      "День начала месяца (1–31)",
    ),
    "uiMoreDifferences": m140,
    "uiMoreIssues": m141,
    "uiMoreProfiles": m142,
    "uiMotion": MessageLookupByLibrary.simpleMessage("Анимация"),
    "uiMotionIntensity": MessageLookupByLibrary.simpleMessage(
      "Интенсивность анимации",
    ),
    "uiMtuRange": MessageLookupByLibrary.simpleMessage(
      "MTU должен быть от 1280 до 65535",
    ),
    "uiNTPOverride": MessageLookupByLibrary.simpleMessage(
      "Переопределение NTP",
    ),
    "uiNXDOMAINTheDomainDoesNotExist": MessageLookupByLibrary.simpleMessage(
      "NXDOMAIN · Домен не существует.",
    ),
    "uiNameNotFound": MessageLookupByLibrary.simpleMessage("Домен не найден"),
    "uiNetworkCellular": MessageLookupByLibrary.simpleMessage("Мобильная сеть"),
    "uiNetworkEthernet": MessageLookupByLibrary.simpleMessage("Проводная сеть"),
    "uiNetworkFixFailed": m143,
    "uiNextPage": MessageLookupByLibrary.simpleMessage("Следующая страница"),
    "uiNextPeriod": MessageLookupByLibrary.simpleMessage("Следующий период"),
    "uiNoAppRecords": MessageLookupByLibrary.simpleMessage(
      "Нет записей о приложениях",
    ),
    "uiNoConfirmedErrors": MessageLookupByLibrary.simpleMessage(
      "Подтверждённых ошибок нет",
    ),
    "uiNoDestinationsSavedHistoryIsKeptWhenOff":
        MessageLookupByLibrary.simpleMessage(
          "Адреса назначения не сохраняются. При отключении история сохраняется.",
        ),
    "uiNoIconsFound": MessageLookupByLibrary.simpleMessage("Значки не найдены"),
    "uiNoLiveTraffic": MessageLookupByLibrary.simpleMessage(
      "Нет текущего трафика",
    ),
    "uiNoMatchingObservedConnections": MessageLookupByLibrary.simpleMessage(
      "Подходящие соединения не обнаружены",
    ),
    "uiNoMatchingRecords": MessageLookupByLibrary.simpleMessage(
      "Подходящих записей нет.",
    ),
    "uiNoNamedProviderUsesProfileDNSAndroidManages":
        MessageLookupByLibrary.simpleMessage(
          "Поставщик не указан. Используется DNS профиля; автоматическим режимом управляет Android.",
        ),
    "uiNoRecords": MessageLookupByLibrary.simpleMessage("Нет записей"),
    "uiNoRecordsOfThisType": MessageLookupByLibrary.simpleMessage(
      "Записей этого типа нет",
    ),
    "uiNoRecordsYet": MessageLookupByLibrary.simpleMessage("Записей пока нет"),
    "uiNoRecordsYetStartRecordingThenBrowseNormally":
        MessageLookupByLibrary.simpleMessage(
          "Записей пока нет. Начните запись и просматривайте сайты как обычно.",
        ),
    "uiNoSettings": MessageLookupByLibrary.simpleMessage(
      "Нет доступных настроек",
    ),
    "uiNoTrendRecorded": MessageLookupByLibrary.simpleMessage(
      "Нет данных о динамике",
    ),
    "uiNode": m144,
    "uiNodePath": MessageLookupByLibrary.simpleMessage("Путь"),
    "uiNodesAndProviders": MessageLookupByLibrary.simpleMessage(
      "Узлы и провайдеры",
    ),
    "uiNotAvailableFromOS": MessageLookupByLibrary.simpleMessage(
      "ОС не предоставляет эти данные",
    ),
    "uiNotCached": MessageLookupByLibrary.simpleMessage("Не кэшируется"),
    "uiNotProvided": MessageLookupByLibrary.simpleMessage("Не предоставлено"),
    "uiNotRecorded": MessageLookupByLibrary.simpleMessage("Не записано"),
    "uiNotificationSmallIcon": MessageLookupByLibrary.simpleMessage(
      "Малый значок уведомления",
    ),
    "uiNotifiedThisCycle": MessageLookupByLibrary.simpleMessage(
      "В этом периоде уже уведомлено",
    ),
    "uiNow": MessageLookupByLibrary.simpleMessage("Сейчас"),
    "uiObservedPath": MessageLookupByLibrary.simpleMessage(
      "Наблюдаемый маршрут",
    ),
    "uiObservedTerminal": m145,
    "uiOffLiveSpeedIsUnaffected": MessageLookupByLibrary.simpleMessage(
      "Выключено · текущая скорость не затрагивается",
    ),
    "uiOffThisDeviceOnly": MessageLookupByLibrary.simpleMessage(
      "Выключено · только на этом устройстве",
    ),
    "uiOfflineHistory": MessageLookupByLibrary.simpleMessage("История офлайн"),
    "uiOmitSecretsAndSubscriptionURLs": MessageLookupByLibrary.simpleMessage(
      "Не вставляйте секреты и URL подписок",
    ),
    "uiOnlyAppAttributionIsClearedGlobalHistoryIs":
        MessageLookupByLibrary.simpleMessage(
          "Удаляется только локальная история распределения трафика по приложениям. Общая история сохраняется.",
        ),
    "uiOnlyFluxoraProxyTrafficOnThisDeviceNot":
        MessageLookupByLibrary.simpleMessage(
          "Учитывается только прокси-трафик Fluxora на этом устройстве. Это не тариф оператора и не остаток подписки.",
        ),
    "uiOnlyFormattingCommentsOrMappingKeyOrderChanged":
        MessageLookupByLibrary.simpleMessage(
          "Изменились только форматирование, комментарии или порядок ключей; разобранное содержимое идентично.",
        ),
    "uiOnlyThisAppSHistoryAndSessionCounters":
        MessageLookupByLibrary.simpleMessage(
          "Удаляются только история и счётчики текущей сессии этого приложения. Общая история сохраняется.",
        ),
    "uiOrderMayAffectBehavior": MessageLookupByLibrary.simpleMessage(
      " · Порядок может повлиять на поведение",
    ),
    "uiOtherRules": MessageLookupByLibrary.simpleMessage("Другие правила"),
    "uiOtherSettings": MessageLookupByLibrary.simpleMessage("Другие настройки"),
    "uiOverrideCandidatePartial": MessageLookupByLibrary.simpleMessage(
      "Вариант с переопределениями (частичный)",
    ),
    "uiPREPreview": MessageLookupByLibrary.simpleMessage(
      "PRE · Предварительная версия",
    ),
    "uiPaddingBytes": m146,
    "uiPageBackground": MessageLookupByLibrary.simpleMessage("Фон страницы"),
    "uiPagePreview": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр страницы",
    ),
    "uiPartial": MessageLookupByLibrary.simpleMessage(" · Неполные данные"),
    "uiPartialRecordsObservedTrafficOnly": MessageLookupByLibrary.simpleMessage(
      "Неполные записи: только наблюдаемый трафик",
    ),
    "uiPathUnavailable": MessageLookupByLibrary.simpleMessage(
      "Маршрут недоступен",
    ),
    "uiPause": MessageLookupByLibrary.simpleMessage("Приостановить запись"),
    "uiPeakDay": MessageLookupByLibrary.simpleMessage(
      "День с наибольшим расходом",
    ),
    "uiPeakHour": MessageLookupByLibrary.simpleMessage("Час пик"),
    "uiPeakMonth": MessageLookupByLibrary.simpleMessage(
      "Месяц с наибольшим расходом",
    ),
    "uiPerRecordedDay": MessageLookupByLibrary.simpleMessage(
      "В среднем за записанный день",
    ),
    "uiPerRecordedHour": MessageLookupByLibrary.simpleMessage(
      "В среднем за записанный час",
    ),
    "uiPerRecordedMonth": MessageLookupByLibrary.simpleMessage(
      "В среднем за записанный месяц",
    ),
    "uiPerSecond": MessageLookupByLibrary.simpleMessage("в секунду"),
    "uiPeriodChange": MessageLookupByLibrary.simpleMessage(
      "Изменение за период",
    ),
    "uiPreflightFindings": m147,
    "uiPreviewLaunch": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр запуска",
    ),
    "uiPreviewOnlyNotApplied": MessageLookupByLibrary.simpleMessage(
      "Только предпросмотр · не применено",
    ),
    "uiPreviewOnlyNothingApplied": MessageLookupByLibrary.simpleMessage(
      "Только предпросмотр — изменения не применены",
    ),
    "uiPreviewRestore": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр восстановления",
    ),
    "uiPreviewShortenedCopyTheFullResultsToInspect":
        MessageLookupByLibrary.simpleMessage(
          "Предпросмотр сокращён. Скопируйте полный результат для проверки.",
        ),
    "uiPreviousPage": MessageLookupByLibrary.simpleMessage(
      "Предыдущая страница",
    ),
    "uiPreviousPeriod": MessageLookupByLibrary.simpleMessage(
      "Предыдущий период",
    ),
    "uiPriorityFailed": m148,
    "uiPrivateDnsRefreshFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось обновить частный DNS. Переподключитесь и повторите попытку, не отключая частный DNS.",
    ),
    "uiPrivateNetwork": MessageLookupByLibrary.simpleMessage(
      "Локальная / частная сеть",
    ),
    "uiProbeResponded": MessageLookupByLibrary.simpleMessage(
      "Получен ответ на проверку задержки",
    ),
    "uiProcessPath": MessageLookupByLibrary.simpleMessage("Путь к процессу"),
    "uiProcessRuleScope": MessageLookupByLibrary.simpleMessage(
      "Core сопоставляет этот путь без учета регистра и UID; правило может затронуть и другие совпадающие процессы.",
    ),
    "uiProcessingBackupOperation": MessageLookupByLibrary.simpleMessage(
      "Выполняется операция с резервной копией",
    ),
    "uiProfilesScripts": m149,
    "uiProtocolDetails": MessageLookupByLibrary.simpleMessage(
      "Подробности протокола",
    ),
    "uiProviderInvalid": MessageLookupByLibrary.simpleMessage(
      "Недопустимая конфигурация провайдера прокси",
    ),
    "uiProviderNodeAmbiguous": m150,
    "uiProviderNodeCycle": m151,
    "uiProviderNodeMissing": m152,
    "uiProxyService": MessageLookupByLibrary.simpleMessage("Служба прокси"),
    "uiProxyUsageReminder": MessageLookupByLibrary.simpleMessage(
      "Напоминание о расходе прокси-трафика",
    ),
    "uiQuery": MessageLookupByLibrary.simpleMessage("Запрос"),
    "uiQueryDetails": MessageLookupByLibrary.simpleMessage(
      "Подробности запроса",
    ),
    "uiQuerySentToGoogle": MessageLookupByLibrary.simpleMessage(
      "Запрос для отправки в Google",
    ),
    "uiQueryThisDomain": MessageLookupByLibrary.simpleMessage(
      "Запросить DNS для этого домена",
    ),
    "uiQuickSettings": MessageLookupByLibrary.simpleMessage(
      "Быстрые настройки",
    ),
    "uiQuickStartFailed": m153,
    "uiREFUSEDTheDNSServerRefusedTheQuery":
        MessageLookupByLibrary.simpleMessage(
          "REFUSED · DNS-сервер отклонил запрос.",
        ),
    "uiReading": MessageLookupByLibrary.simpleMessage("Удобство чтения"),
    "uiReadingSystemSettings": MessageLookupByLibrary.simpleMessage(
      "Чтение системных настроек…",
    ),
    "uiRecordAppTraffic": MessageLookupByLibrary.simpleMessage(
      "Записывать трафик приложений",
    ),
    "uiRecordType": MessageLookupByLibrary.simpleMessage("Тип записи"),
    "uiRecorded": MessageLookupByLibrary.simpleMessage("Записано"),
    "uiRecordedByCoreForThisConnectionNotA":
        MessageLookupByLibrary.simpleMessage(
          "Записано ядром для этого соединения; это не полный физический маршрут и не точка выхода в публичную сеть.",
        ),
    "uiRecording": MessageLookupByLibrary.simpleMessage("Запись"),
    "uiRecordingPaused": MessageLookupByLibrary.simpleMessage(
      "Запись приостановлена",
    ),
    "uiRecordingSince": MessageLookupByLibrary.simpleMessage("Начало записи"),
    "uiRecordsFound": m154,
    "uiRecordsUntilPausedOrTheCoreStopsKeeps":
        MessageLookupByLibrary.simpleMessage(
          "Записывает запросы до паузы или остановки ядра. В памяти хранится до 300 DNS-запросов ядра за последние 10 минут. Ручные запросы и зашифрованный DNS самих приложений не учитываются.",
        ),
    "uiReducedEffects": MessageLookupByLibrary.simpleMessage(
      "Меньше эффектов · без размытия",
    ),
    "uiRefreshFailedShowingTheLastSnapshot":
        MessageLookupByLibrary.simpleMessage(
          "Не удалось обновить данные. Показан последний снимок состояния.",
        ),
    "uiRefused": MessageLookupByLibrary.simpleMessage("Запрос отклонён"),
    "uiRegularExpression": MessageLookupByLibrary.simpleMessage(
      "Регулярное выражение",
    ),
    "uiRejectTarget": MessageLookupByLibrary.simpleMessage("Отклонить"),
    "uiReminderQuotaGiB": MessageLookupByLibrary.simpleMessage(
      "Лимит для напоминаний (GiB)",
    ),
    "uiReminderSettingsCouldNotBeReadOrSaved":
        MessageLookupByLibrary.simpleMessage(
          "Не удалось прочитать или сохранить настройки напоминаний. Повторите попытку.",
        ),
    "uiRemoveCurrentSet": MessageLookupByLibrary.simpleMessage(
      "Удалить текущий набор",
    ),
    "uiRemoveIconFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось удалить значок",
    ),
    "uiReordered": MessageLookupByLibrary.simpleMessage("Порядок изменён"),
    "uiReplaceImage": MessageLookupByLibrary.simpleMessage(
      "Заменить изображение",
    ),
    "uiRequestCancelled": MessageLookupByLibrary.simpleMessage(
      "Запрос отменён",
    ),
    "uiRequired": MessageLookupByLibrary.simpleMessage("Обязательное поле"),
    "uiResetBackground": MessageLookupByLibrary.simpleMessage("Сбросить фон"),
    "uiResetLocalReminder": MessageLookupByLibrary.simpleMessage(
      "Сбросить локальные напоминания",
    ),
    "uiResetSession": MessageLookupByLibrary.simpleMessage("Сбросить сессию"),
    "uiResolutionFailed": MessageLookupByLibrary.simpleMessage(
      "Ошибка разрешения",
    ),
    "uiResolutionInspection": MessageLookupByLibrary.simpleMessage(
      "Разрешение имён и распознавание",
    ),
    "uiResolutionTimedOut": MessageLookupByLibrary.simpleMessage(
      "Истекло время разрешения",
    ),
    "uiResolved": MessageLookupByLibrary.simpleMessage("Имя разрешено"),
    "uiResolvedRecords": MessageLookupByLibrary.simpleMessage(
      "Полученные записи",
    ),
    "uiResolver": MessageLookupByLibrary.simpleMessage("Резолвер"),
    "uiResponseCodeAuthorityAndEDNSOptions":
        MessageLookupByLibrary.simpleMessage(
          "Код ответа, записи авторитетных серверов и параметры EDNS",
        ),
    "uiRestorePreview": MessageLookupByLibrary.simpleMessage(
      "Предпросмотр восстановления",
    ),
    "uiResult": MessageLookupByLibrary.simpleMessage("Результат"),
    "uiResumeUpdates": MessageLookupByLibrary.simpleMessage(
      "Возобновить обновления",
    ),
    "uiRetryReadingSystemIcon": MessageLookupByLibrary.simpleMessage(
      "Повторить чтение системного значка",
    ),
    "uiReuseConnections": MessageLookupByLibrary.simpleMessage(
      "Повторное использование соединений",
    ),
    "uiReviewingConfiguration": MessageLookupByLibrary.simpleMessage(
      "Проверка конфигурации",
    ),
    "uiRoutingModeChanged": MessageLookupByLibrary.simpleMessage(
      "Режим маршрутизации изменился. Откройте карточку переключения заново.",
    ),
    "uiRoutingTools": MessageLookupByLibrary.simpleMessage(
      "Инструменты маршрутизации",
    ),
    "uiRuleUnavailable": MessageLookupByLibrary.simpleMessage(
      "Правило недоступно",
    ),
    "uiRulesAndProviders": MessageLookupByLibrary.simpleMessage(
      "Правила и провайдеры",
    ),
    "uiSAgo": MessageLookupByLibrary.simpleMessage("60 с назад"),
    "uiSaveInAppIcon": MessageLookupByLibrary.simpleMessage(
      "Сохранить значок в приложении",
    ),
    "uiSavedColours": MessageLookupByLibrary.simpleMessage("Сохранённые цвета"),
    "uiSavedLocallyHistoryIsKeptWhenOff": MessageLookupByLibrary.simpleMessage(
      "Сохраняется локально. При отключении история сохраняется.",
    ),
    "uiSavedRaw": MessageLookupByLibrary.simpleMessage(
      "Сохранённая исходная конфигурация",
    ),
    "uiSavedRawConfigurationEditorDraftOverridesAndRuntime":
        MessageLookupByLibrary.simpleMessage(
          "Сохранённая исходная конфигурация → черновик редактора. Переопределения и проверка во время выполнения ещё не выполнялись.",
        ),
    "uiSavedRawConfigurationLocalOverrideCandidateIncludesNode":
        MessageLookupByLibrary.simpleMessage(
          "Сохранённая исходная конфигурация → локальный вариант с переопределениями. Включает переопределения узлов, правил и включённые переопределения DNS; скрипты, объединение и исправления для платформы ещё не выполнялись.",
        ),
    "uiSavesTheInAppIconDynamicInstalledApp":
        MessageLookupByLibrary.simpleMessage(
          "Сохраняет значок внутри приложения. На этой платформе динамическая смена системного значка установленного приложения недоступна.",
        ),
    "uiScanForUpToSecondsCancelAnytimeOnly":
        MessageLookupByLibrary.simpleMessage(
          "Сканирование длится до 90 секунд. Его можно отменить в любой момент. Показываются только проверенные в текущей сети выходные узлы WARP.",
        ),
    "uiScanUnsupported": MessageLookupByLibrary.simpleMessage(
      "Сканирование на этом устройстве не поддерживается.",
    ),
    "uiSchema": MessageLookupByLibrary.simpleMessage("Версия формата"),
    "uiScriptContentMissing": m155,
    "uiScriptExcerpt": m156,
    "uiSearchAppNameOrID": MessageLookupByLibrary.simpleMessage(
      "Поиск по названию или ID приложения",
    ),
    "uiSearchIcons": MessageLookupByLibrary.simpleMessage("Поиск значков"),
    "uiSecretChangedHidden": MessageLookupByLibrary.simpleMessage(
      " · Секретные данные изменены (скрыто)",
    ),
    "uiSecretChangedValuesAreHidden": MessageLookupByLibrary.simpleMessage(
      "Секретные данные изменены; значения скрыты.",
    ),
    "uiSelectThisProfileToTestLatency": MessageLookupByLibrary.simpleMessage(
      "Выберите этот профиль для проверки задержки",
    ),
    "uiSelectedConfirmedByCore": MessageLookupByLibrary.simpleMessage(
      "Выбрано · подтверждено Core",
    ),
    "uiSelectedNotConfirmedByARunningCore":
        MessageLookupByLibrary.simpleMessage(
          "Выбрано · работающий Core ещё не подтвердил",
        ),
    "uiService": MessageLookupByLibrary.simpleMessage("Служба"),
    "uiServiceIcons": MessageLookupByLibrary.simpleMessage("Значки сервисов"),
    "uiServiceLocation": MessageLookupByLibrary.simpleMessage(
      "Расположение службы",
    ),
    "uiSession": MessageLookupByLibrary.simpleMessage("Сессия"),
    "uiSessionAppUsage": MessageLookupByLibrary.simpleMessage(
      "Трафик приложений за сессию",
    ),
    "uiSessionTotal": MessageLookupByLibrary.simpleMessage(
      "Сеанс · общий трафик",
    ),
    "uiSessionTotal2": MessageLookupByLibrary.simpleMessage("Всего за сессию"),
    "uiSettingsAndReferences": MessageLookupByLibrary.simpleMessage(
      "Настройки и ссылки",
    ),
    "uiSettingsCouldNotBeSavedPleaseRetry":
        MessageLookupByLibrary.simpleMessage(
          "Не удалось сохранить настройки. Повторите попытку.",
        ),
    "uiShareOfObservedAppTraffic": MessageLookupByLibrary.simpleMessage(
      "Доля наблюдаемого трафика приложений",
    ),
    "uiShared": MessageLookupByLibrary.simpleMessage("Общий"),
    "uiSharedAcrossHomeProxiesProfilesAndSettings":
        MessageLookupByLibrary.simpleMessage(
          "Общий фон для главной страницы, прокси, профилей и настроек",
        ),
    "uiSharedUIDRecordedAsAGroupIndividualApps":
        MessageLookupByLibrary.simpleMessage(
          "Приложения с общим UID записываются вместе и не разделяются; текущий статус установки не проверен.",
        ),
    "uiShowMore": MessageLookupByLibrary.simpleMessage("Показать ещё"),
    "uiShowMore2": m157,
    "uiShowSelectedNodeInNotification": MessageLookupByLibrary.simpleMessage(
      "Показывать выбранный узел в уведомлении",
    ),
    "uiShowSubscriptionInNotification": MessageLookupByLibrary.simpleMessage(
      "Показывать подписку в уведомлении",
    ),
    "uiShowingTheFirstFindings": MessageLookupByLibrary.simpleMessage(
      "Показаны первые 20 замечаний.",
    ),
    "uiShownInAboutThemePreviewsAndTheDesktop":
        MessageLookupByLibrary.simpleMessage(
          "Отображается в разделе «О приложении», при просмотре тем и на боковой панели настольной версии.",
        ),
    "uiShownInTheAppAndAvailableAsA": MessageLookupByLibrary.simpleMessage(
      "Отображается в приложении и доступен для ярлыка на главном экране.",
    ),
    "uiSince": MessageLookupByLibrary.simpleMessage("Начиная с"),
    "uiSnellV6Mode": MessageLookupByLibrary.simpleMessage("Режим Snell v6"),
    "uiSnellV6PSKMustBeBytes": MessageLookupByLibrary.simpleMessage(
      "PSK для Snell v6 должен содержать 12–255 байт",
    ),
    "uiSomeSubscriptionSourcesHaveNoNodesYet":
        MessageLookupByLibrary.simpleMessage(
          "В некоторых источниках подписок ещё нет узлов",
        ),
    "uiSourceAndLicense": MessageLookupByLibrary.simpleMessage(
      "Источник и лицензия",
    ),
    "uiSources": MessageLookupByLibrary.simpleMessage("3 источника"),
    "uiSpeedTest": MessageLookupByLibrary.simpleMessage("Тест скорости"),
    "uiSpeedTestUnanswered": MessageLookupByLibrary.simpleMessage(
      "Ядро не ответило на запрос проверки скорости.",
    ),
    "uiSpeedTrend": MessageLookupByLibrary.simpleMessage("Динамика скорости"),
    "uiStartRecording": MessageLookupByLibrary.simpleMessage("Начать запись"),
    "uiStartTheServiceBeforeRecording": MessageLookupByLibrary.simpleMessage(
      "Запустите службу перед началом записи.",
    ),
    "uiStartsANewSessionDisplayBaselineHistoryAnd":
        MessageLookupByLibrary.simpleMessage(
          "Счётчики текущей сессии начинают отображаться заново с этого момента. История и подключение сохраняются.",
        ),
    "uiStatisticsAreUnavailableOrOnlyPartlyRecoveredPlease":
        MessageLookupByLibrary.simpleMessage(
          "Статистика недоступна или восстановлена лишь частично. Повторите попытку.",
        ),
    "uiStatisticsOptions": MessageLookupByLibrary.simpleMessage(
      "Параметры статистики",
    ),
    "uiStatisticsUnavailableShowingSavedRecords":
        MessageLookupByLibrary.simpleMessage(
          "Статистика недоступна. Показаны сохранённые записи.",
        ),
    "uiStatusUnknown": MessageLookupByLibrary.simpleMessage(
      "Статус неизвестен",
    ),
    "uiSuccessful": MessageLookupByLibrary.simpleMessage("Успешно"),
    "uiSupportAbout": MessageLookupByLibrary.simpleMessage(
      "Поддержка и сведения",
    ),
    "uiSwipeUpToHideDownToShow": MessageLookupByLibrary.simpleMessage(
      "Свайп вверх — скрыть, вниз — показать",
    ),
    "uiTerminalNodeUnknown": MessageLookupByLibrary.simpleMessage(
      "Конечный узел неизвестен",
    ),
    "uiTestingLatency": MessageLookupByLibrary.simpleMessage(
      "Проверка задержки",
    ),
    "uiTextRecord": MessageLookupByLibrary.simpleMessage("Текстовая запись"),
    "uiTheControllerReturnedAnInvalidDNSResponse":
        MessageLookupByLibrary.simpleMessage(
          "Контроллер вернул недопустимый ответ DNS.",
        ),
    "uiTheCoreCouldNotCompleteTheLookupCheck":
        MessageLookupByLibrary.simpleMessage(
          "Ядру не удалось завершить поиск. Проверьте конфигурацию DNS и повторите попытку.",
        ),
    "uiTheCoreIsUnavailableLookUpIPv4IPv6":
        MessageLookupByLibrary.simpleMessage(
          "Ядро недоступно. Найдите адреса IPv4 / IPv6 через системный резолвер или запустите службу для получения результатов ядра.",
        ),
    "uiTheDNSServerFailedToResolveTheName":
        MessageLookupByLibrary.simpleMessage(
          "DNS-сервер не смог разрешить имя (SERVFAIL). Сравните с другим резолвером.",
        ),
    "uiTheDisplayLimitWasReachedChecksStillCovered":
        MessageLookupByLibrary.simpleMessage(
          "Достигнут предел отображения; проверка всё равно охватила всю конфигурацию.",
        ),
    "uiTheLauncherDeclinedTheShortcutRequest":
        MessageLookupByLibrary.simpleMessage(
          "Программа запуска отклонила запрос на создание ярлыка",
        ),
    "uiTheLocalControllerIsUnavailableOrItsActive":
        MessageLookupByLibrary.simpleMessage(
          "Локальный контроллер недоступен либо его активная конечная точка и данные авторизации не готовы.",
        ),
    "uiTheLookupTimedOutRetryOrCheckThe": MessageLookupByLibrary.simpleMessage(
      "Время поиска истекло. Повторите попытку или проверьте текущую конфигурацию DNS.",
    ),
    "uiTheOperationDidNotFinishCheckTheFile":
        MessageLookupByLibrary.simpleMessage(
          "Операция не завершена. Проверьте файл и права доступа к хранилищу, затем повторите попытку.",
        ),
    "uiTheRequestTimedOutRecordingStatusIsUnavailable":
        MessageLookupByLibrary.simpleMessage(
          "Время ожидания запроса истекло. Статус записи недоступен; повторите попытку.",
        ),
    "uiTheResponseHasTheTCFlagAnswersMay": MessageLookupByLibrary.simpleMessage(
      "В ответе установлен флаг TC; ответы могут быть неполными.",
    ),
    "uiTheSourceIsTheAggregateBaseSubscriptionThe":
        MessageLookupByLibrary.simpleMessage(
          "Источник — базовая подписка для объединения; полный результат объединения неизвестен.",
        ),
    "uiTheSystemCouldNotResolveThisAddressCheck":
        MessageLookupByLibrary.simpleMessage(
          "Системе не удалось разрешить этот адрес. Проверьте сеть, попробуйте другой тип адреса или запустите службу для сравнения DNS-резолверов.",
        ),
    "uiThisCoreDoesNotProvideTheDNSQuery": MessageLookupByLibrary.simpleMessage(
      "Это ядро не предоставляет API DNS-запросов.",
    ),
    "uiThisCoreDoesNotSupportThisRecordType":
        MessageLookupByLibrary.simpleMessage(
          "Это ядро не поддерживает данный тип записи.",
        ),
    "uiTimeNewestFirst": MessageLookupByLibrary.simpleMessage(
      "Время: сначала новые",
    ),
    "uiTimeOldestFirst": MessageLookupByLibrary.simpleMessage(
      "Время: сначала старые",
    ),
    "uiToolsResources": MessageLookupByLibrary.simpleMessage(
      "Инструменты и ресурсы",
    ),
    "uiTotal": MessageLookupByLibrary.simpleMessage("Всего"),
    "uiTraffic": MessageLookupByLibrary.simpleMessage("Трафик"),
    "uiTrafficSettings": MessageLookupByLibrary.simpleMessage(
      "Настройки трафика",
    ),
    "uiTrafficTrend": MessageLookupByLibrary.simpleMessage("Динамика трафика"),
    "uiTrafficTrendUseLeftAndRightArrowsTo":
        MessageLookupByLibrary.simpleMessage(
          "Динамика трафика. Для выбора используйте стрелки влево и вправо.",
        ),
    "uiTrayIcon": MessageLookupByLibrary.simpleMessage("Значок в трее"),
    "uiType": MessageLookupByLibrary.simpleMessage("Тип"),
    "uiUnableToLoadOptions": MessageLookupByLibrary.simpleMessage(
      "Не удалось загрузить параметры",
    ),
    "uiUnableToStartTheProbeCheckThatThe": MessageLookupByLibrary.simpleMessage(
      "Не удалось начать проверку. Убедитесь, что сервис запущен и сеть доступна.",
    ),
    "uiUnassignedDateAllTime": MessageLookupByLibrary.simpleMessage(
      "Без даты (за всё время)",
    ),
    "uiUnavailableCheckTheNetworkAndTapToRetry":
        MessageLookupByLibrary.simpleMessage(
          "Недоступно. Проверьте сеть и нажмите, чтобы повторить попытку.",
        ),
    "uiUnidentifiedTrafficIsNotAssignedToOtherApps":
        MessageLookupByLibrary.simpleMessage(
          "Неопознанный трафик не распределяется между другими приложениями.",
        ),
    "uiUnknownHelperError": MessageLookupByLibrary.simpleMessage(
      "Неизвестная ошибка вспомогательной службы",
    ),
    "uiUnknownSource": MessageLookupByLibrary.simpleMessage(
      "Неизвестный источник",
    ),
    "uiUnlimitedTraffic": MessageLookupByLibrary.simpleMessage(
      "Без ограничений",
    ),
    "uiUnofficialQureStyleSVGSetByAaANDkkReference":
        MessageLookupByLibrary.simpleMessage(
          "Неофициальный набор Qure Style SVG от aaANDkk. Заимствованные и перерисованные значки предназначены для обучения, а не для коммерческого использования; сторонние материалы сохраняют свои лицензии.",
        ),
    "uiUnshaped": MessageLookupByLibrary.simpleMessage(
      "Без формирования трафика",
    ),
    "uiUpdateTheCoreToAVersionThatSupports":
        MessageLookupByLibrary.simpleMessage(
          "Обновите ядро до версии с поддержкой истории DNS.",
        ),
    "uiUpdating": MessageLookupByLibrary.simpleMessage("Обновление"),
    "uiUpstreamDNSNotProvided": MessageLookupByLibrary.simpleMessage(
      "Вышестоящий DNS: не предоставлен",
    ),
    "uiUrlTestGroup": MessageLookupByLibrary.simpleMessage(
      "Автовыбор по задержке",
    ),
    "uiUsageAnalysis": MessageLookupByLibrary.simpleMessage(
      "Анализ использования",
    ),
    "uiUseAutomaticMatch": MessageLookupByLibrary.simpleMessage(
      "Использовать автоматический подбор",
    ),
    "uiUseGroup": m158,
    "uiUsePreset": MessageLookupByLibrary.simpleMessage(
      "Использовать готовый вариант",
    ),
    "uiUseSystemAddressLookup": MessageLookupByLibrary.simpleMessage(
      "Использовать системный поиск адресов",
    ),
    "uiUsesTheCoreDNSCacheAndPoliciesSee": MessageLookupByLibrary.simpleMessage(
      "Использует кэш DNS и политики ядра. Ответы Fake-IP смотрите в истории.",
    ),
    "uiUsesTheLastDayOfShorterMonthsCalendar":
        MessageLookupByLibrary.simpleMessage(
          "Если в месяце нет указанной даты, используется его последний день. Статистика календарных месяцев не меняется.",
        ),
    "uiUsesThisResolverForOneLookupWithoutChanging":
        MessageLookupByLibrary.simpleMessage(
          "Использует этот резолвер для одного поиска без изменения профиля. Требуется служба ядра.",
        ),
    "uiValidationDoesNotGuaranteeRuntimeSuccessScriptsWere":
        MessageLookupByLibrary.simpleMessage(
          "Проверка не гарантирует успешную работу. Скрипты не выполнялись; восстанавливайте только доверенные резервные копии.",
        ),
    "uiVerticalPosition": MessageLookupByLibrary.simpleMessage(
      "Положение по вертикали",
    ),
    "uiViewBackup": MessageLookupByLibrary.simpleMessage(
      "Просмотреть резервную копию",
    ),
    "uiViewBackups": MessageLookupByLibrary.simpleMessage(
      "Просмотреть резервные копии",
    ),
    "uiWaitingForDNSRequests": MessageLookupByLibrary.simpleMessage(
      "Ожидание DNS-запросов…",
    ),
    "uiWaitingForSamples": MessageLookupByLibrary.simpleMessage(
      "Ожидание замеров",
    ),
    "uiWakeLock": MessageLookupByLibrary.simpleMessage(
      "Не переходить в спящий режим",
    ),
    "uiWarning": MessageLookupByLibrary.simpleMessage("Предупреждение"),
    "uiWarpActive": MessageLookupByLibrary.simpleMessage(
      "WARP активен (warp=on)",
    ),
    "uiWarpAnycastNode": MessageLookupByLibrary.simpleMessage("Узел Anycast"),
    "uiWarpDeviceReady": m159,
    "uiWarpEndpointDetails": m160,
    "uiWarpGuideCheck": MessageLookupByLibrary.simpleMessage(
      "• Проверка соединения: запросы к Cloudflare Trace и тестовому адресу Google через текущий выход WARP показывают состояние WARP, выходной IP и результат доступа. Это не означает, что все приложения используют WARP.",
    ),
    "uiWarpGuideDirect": MessageLookupByLibrary.simpleMessage(
      "• Прямое подключение WARP: через текущую сеть; требуется доступ к адресу WireGuard по UDP.",
    ),
    "uiWarpGuideEndpoints": MessageLookupByLibrary.simpleMessage(
      "• Предпочтительный адрес: выберите доступный адрес WireGuard и проверьте соединение. Низкая задержка не подтверждает успешное рукопожатие WARP или доступ к сайту.",
    ),
    "uiWarpGuideOverProxy": MessageLookupByLibrary.simpleMessage(
      "• WARP через прокси: сначала выбранный прокси, затем WARP. Входной прокси должен поддерживать передачу UDP. Выходом будет WARP; проверки сайта и региональные ограничения определяет сам сайт.",
    ),
    "uiWarpGuideProxyOver": MessageLookupByLibrary.simpleMessage(
      "• Прокси через WARP: сначала WARP, затем прокси; конечным выходом остаётся прокси. Режим применяется к обычным узлам без входного прокси и сохраняет существующие цепочки. Доступность зависит от сети и узла.",
    ),
    "uiWarpHandshakeCompatibility": MessageLookupByLibrary.simpleMessage(
      "Совместимость рукопожатия",
    ),
    "uiWarpHandshakeCompatibilityHint": MessageLookupByLibrary.simpleMessage(
      "Может помочь при тайм-аутах рукопожатия в некоторых сетях.",
    ),
    "uiWarpLicensePrompt": MessageLookupByLibrary.simpleMessage(
      "Введите лицензионный ключ WARP+.",
    ),
    "uiWarpPlusActive": m161,
    "uiWarpRuleExample": m162,
    "uiWarpRulesConfigured": m163,
    "uiWarpRulesSaved": m164,
    "uiWarpScanningEndpoints": m165,
    "uiWarpSelectedEntry": m166,
    "uiWeek": MessageLookupByLibrary.simpleMessage("Неделя"),
    "uiWidenTheWindowToExpandNavigation": MessageLookupByLibrary.simpleMessage(
      "Увеличьте ширину окна, чтобы развернуть навигацию",
    ),
    "uiWidgetSize": MessageLookupByLibrary.simpleMessage("Размер виджета"),
    "uiZoneInformation": MessageLookupByLibrary.simpleMessage(
      "Сведения о зоне",
    ),
    "uiZoom": MessageLookupByLibrary.simpleMessage("Масштаб"),
    "unableToUpdateCurrentProfileDesc": MessageLookupByLibrary.simpleMessage(
      "Невозможно обновить текущий профиль",
    ),
    "unauthorized": MessageLookupByLibrary.simpleMessage("Не авторизован"),
    "undo": MessageLookupByLibrary.simpleMessage("Отменить"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage(
      "Унифицированная задержка",
    ),
    "unifiedDelayDesc": MessageLookupByLibrary.simpleMessage(
      "Убрать задержку рукопожатия и разбора",
    ),
    "unknown": MessageLookupByLibrary.simpleMessage("Неизвестно"),
    "unlocked": MessageLookupByLibrary.simpleMessage("Завершено"),
    "unnamed": MessageLookupByLibrary.simpleMessage("Без имени"),
    "unnamedNode": MessageLookupByLibrary.simpleMessage("Узел без имени"),
    "unpin": MessageLookupByLibrary.simpleMessage("Открепить"),
    "upLabel": MessageLookupByLibrary.simpleMessage("Вверх"),
    "update": MessageLookupByLibrary.simpleMessage("Обновить"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage(
      "Не удалось скачать обновление",
    ),
    "updateTime": MessageLookupByLibrary.simpleMessage("Время обновления"),
    "upload": MessageLookupByLibrary.simpleMessage("Отправка"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlDesc": MessageLookupByLibrary.simpleMessage("Получить профиль по URL"),
    "urlTip": m167,
    "useGlobalScriptOverride": MessageLookupByLibrary.simpleMessage(
      "Глобальное переопределение",
    ),
    "useHosts": MessageLookupByLibrary.simpleMessage("Использовать hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage(
      "Использовать системные hosts",
    ),
    "userAuth": MessageLookupByLibrary.simpleMessage(
      "Аутентификация пользователей",
    ),
    "username": MessageLookupByLibrary.simpleMessage("Имя пользователя"),
    "usernameCannotContainColon": MessageLookupByLibrary.simpleMessage(
      "Имя пользователя не может содержать двоеточие",
    ),
    "usernameOptional": MessageLookupByLibrary.simpleMessage(
      "Имя пользователя (необязательно)",
    ),
    "value": MessageLookupByLibrary.simpleMessage("Значение"),
    "viaDirect": MessageLookupByLibrary.simpleMessage("напрямую"),
    "viaProxy": MessageLookupByLibrary.simpleMessage("через прокси"),
    "vibrantScheme": MessageLookupByLibrary.simpleMessage("Яркий"),
    "view": MessageLookupByLibrary.simpleMessage("Просмотр"),
    "viewDetailedIpData": MessageLookupByLibrary.simpleMessage(
      "Посмотреть подробные данные IP",
    ),
    "vpnDesc": MessageLookupByLibrary.simpleMessage("Настройки VPN"),
    "vpnEnableDesc": MessageLookupByLibrary.simpleMessage(
      "Автоматическая маршрутизация всего трафика через VpnService",
    ),
    "vpnSystemProxyConfirmDesc": MessageLookupByLibrary.simpleMessage(
      "HTTP-прокси обычно не рекомендуется на мобильных платформах. Включайте эту функцию только при необходимости и если вы осознаёте возможные последствия.",
    ),
    "vpnSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "Добавить HTTP-прокси к VPN",
    ),
    "vpnTip": MessageLookupByLibrary.simpleMessage(
      "Перезапустите VPN для применения изменений",
    ),
    "wakelock": MessageLookupByLibrary.simpleMessage("Блокировка сна"),
    "wakelockDescription": MessageLookupByLibrary.simpleMessage(
      "Эта функция не требует специальных разрешений, так как использует только блокировку пробуждения экрана, а не CPU. Приложение остаётся активным в фоне, экран не гаснет автоматически, что полезно в некоторых сценариях.",
    ),
    "warpCopied": m168,
    "warpDedicatedGroup": MessageLookupByLibrary.simpleMessage(
      "Создать отдельную группу WARP",
    ),
    "warpDedicatedGroupHint": MessageLookupByLibrary.simpleMessage(
      "Если выключить, правила WARP для этой группы будут использовать узел WARP.",
    ),
    "warpDiagOk": m169,
    "warpDialerSet": m170,
    "warpEdgeNode": m171,
    "warpFastestChosen": m172,
    "warpIpChosen": m173,
    "warpModeAll": MessageLookupByLibrary.simpleMessage(
      "Весь трафик через WARP",
    ),
    "warpModeAllDesc": MessageLookupByLibrary.simpleMessage(
      "Весь прокси-трафик инкапсулируется через WARP, скрывая реальный выходной IP провайдера",
    ),
    "warpModeCustom": MessageLookupByLibrary.simpleMessage(
      "Свои правила маршрутизации",
    ),
    "warpModeCustomDesc": MessageLookupByLibrary.simpleMessage(
      "По правилам домена или IP решает, идти ли через WARP",
    ),
    "warpModeSmart": MessageLookupByLibrary.simpleMessage(
      "Умный: разблокировка ИИ (рекомендуется)",
    ),
    "warpModeSmartDesc": MessageLookupByLibrary.simpleMessage(
      "Google, OpenAI, Claude и Gemini идут через WARP; остальное сохраняет скорость провайдера",
    ),
    "warpModeTitle": MessageLookupByLibrary.simpleMessage(
      "Режим маршрутизации",
    ),
    "warpNoSignature": m174,
    "warpRegion": m175,
    "warpRouteProxyOverWarp": MessageLookupByLibrary.simpleMessage(
      "Прокси через WARP",
    ),
    "warpRouteProxyOverWarpDesc": MessageLookupByLibrary.simpleMessage(
      "Прокси через WARP (WARP как диалер для заблокированных узлов)",
    ),
    "warpRouteWarpOverProxy": MessageLookupByLibrary.simpleMessage(
      "WARP через прокси",
    ),
    "warpRouteWarpOverProxyDesc": MessageLookupByLibrary.simpleMessage(
      "WARP через прокси (рекомендуется: провайдер плюс выход WARP)",
    ),
    "warpStr0": MessageLookupByLibrary.simpleMessage("0 (по умолчанию 2408)"),
    "warpStr1": MessageLookupByLibrary.simpleMessage(
      "1280 (рекомендуется, лучше для UDP)",
    ),
    "warpStr10": MessageLookupByLibrary.simpleMessage(
      "MTU установлен на 1420 (стандарт)",
    ),
    "warpStr100": MessageLookupByLibrary.simpleMessage("Прокси через WARP"),
    "warpStr101": MessageLookupByLibrary.simpleMessage("WARP через прокси"),
    "warpStr102": MessageLookupByLibrary.simpleMessage("Пересоздать ключи"),
    "warpStr103": MessageLookupByLibrary.simpleMessage("Сброс"),
    "warpStr104": MessageLookupByLibrary.simpleMessage(
      "Сбросить к настройкам по умолчанию",
    ),
    "warpStr105": MessageLookupByLibrary.simpleMessage(
      "🎉 Лицензия WARP+ активирована",
    ),
    "warpStr106": MessageLookupByLibrary.simpleMessage(
      "🎉 Устройство и ключи созданы",
    ),
    "warpStr107": MessageLookupByLibrary.simpleMessage("👑 Устройство WARP+"),
    "warpStr108": MessageLookupByLibrary.simpleMessage(
      "💡 Когда какой режим использовать",
    ),
    "warpStr109": MessageLookupByLibrary.simpleMessage(
      "🛡️ Нативный поиск (отлично)",
    ),
    "warpStr11": MessageLookupByLibrary.simpleMessage(
      "Учётные данные и детали WARP",
    ),
    "warpStr110": MessageLookupByLibrary.simpleMessage(
      "🟢 Официальное бесплатное устройство",
    ),
    "warpStr111": MessageLookupByLibrary.simpleMessage("🟢 Без ограничений"),
    "warpStr12": MessageLookupByLibrary.simpleMessage(
      "WARP сброшен к настройкам по умолчанию",
    ),
    "warpStr13": MessageLookupByLibrary.simpleMessage(
      "Режим маршрутизации WARP",
    ),
    "warpStr14": MessageLookupByLibrary.simpleMessage(
      "Активация ускорения WARP+ (warp=plus)",
    ),
    "warpStr15": MessageLookupByLibrary.simpleMessage("Ключи WireGuard"),
    "warpStr16": MessageLookupByLibrary.simpleMessage("auto (по умолчанию)"),
    "warpStr17": MessageLookupByLibrary.simpleMessage(
      "auto или, например, 162.159.193.1",
    ),
    "warpStr18": MessageLookupByLibrary.simpleMessage(
      "⚠️ Регион может раскрыться",
    ),
    "warpStr19": MessageLookupByLibrary.simpleMessage(
      "Проверить состояние WARP",
    ),
    "warpStr2": MessageLookupByLibrary.simpleMessage("1360 (сбалансировано)"),
    "warpStr20": MessageLookupByLibrary.simpleMessage(
      "⚡ Следовать основному выбору (рекомендуется)",
    ),
    "warpStr21": MessageLookupByLibrary.simpleMessage(
      "⚡ Следовать основному выбору (используется активный узел провайдера)",
    ),
    "warpStr22": MessageLookupByLibrary.simpleMessage(
      "⚪ Локальная пара ключей",
    ),
    "warpStr23": MessageLookupByLibrary.simpleMessage("✈️ WARP-диалер"),
    "warpStr24": MessageLookupByLibrary.simpleMessage("Оптимизировать"),
    "warpStr25": MessageLookupByLibrary.simpleMessage(
      "Создать пару ключей X25519 и зарегистрировать устройство в Cloudflare",
    ),
    "warpStr26": MessageLookupByLibrary.simpleMessage("Запустить диагностику"),
    "warpStr27": MessageLookupByLibrary.simpleMessage(
      "Тот же экран, что и карточка переключения, с задержкой в реальном времени",
    ),
    "warpStr28": MessageLookupByLibrary.simpleMessage(
      "Выбрать из списка узлов…",
    ),
    "warpStr29": MessageLookupByLibrary.simpleMessage("Предпочтительный IP"),
    "warpStr3": MessageLookupByLibrary.simpleMessage("1420 (стандарт)"),
    "warpStr30": MessageLookupByLibrary.simpleMessage(
      "Предпочтительный IP / домен",
    ),
    "warpStr31": MessageLookupByLibrary.simpleMessage(
      "Предпочтительный IP сохранён",
    ),
    "warpStr32": MessageLookupByLibrary.simpleMessage(
      "Предпочтительный IP сброшен на auto",
    ),
    "warpStr33": MessageLookupByLibrary.simpleMessage(
      "Сканирование предпочтительного IP",
    ),
    "warpStr34": MessageLookupByLibrary.simpleMessage(
      "Предпочтительный IP — это адрес входа; он влияет на скорость и стабильность.",
    ),
    "warpStr35": MessageLookupByLibrary.simpleMessage("Как это работает"),
    "warpStr36": MessageLookupByLibrary.simpleMessage(
      "Использовать самый быстрый",
    ),
    "warpStr37": MessageLookupByLibrary.simpleMessage("Сохранить"),
    "warpStr38": MessageLookupByLibrary.simpleMessage("Закрыть"),
    "warpStr39": MessageLookupByLibrary.simpleMessage(
      "Выходной IP определяется ближайшей маршрутизацией Cloudflare и не меняется.",
    ),
    "warpStr4": MessageLookupByLibrary.simpleMessage(
      "Разблокировка ИИ и стриминга",
    ),
    "warpStr40": MessageLookupByLibrary.simpleMessage("Реальный выходной IP"),
    "warpStr41": MessageLookupByLibrary.simpleMessage("Прокси-диалер"),
    "warpStr42": MessageLookupByLibrary.simpleMessage("Отмена"),
    "warpStr43": MessageLookupByLibrary.simpleMessage("Включить WARP"),
    "warpStr44": MessageLookupByLibrary.simpleMessage("Публичный ключ клиента"),
    "warpStr45": MessageLookupByLibrary.simpleMessage("Приватный ключ клиента"),
    "warpStr46": MessageLookupByLibrary.simpleMessage(
      "Зарезервированные байты клиента",
    ),
    "warpStr47": MessageLookupByLibrary.simpleMessage(
      "Правил пока нет — в этом режиме без правил трафик не разделяется",
    ),
    "warpStr48": MessageLookupByLibrary.simpleMessage("Ещё не проверено"),
    "warpStr49": MessageLookupByLibrary.simpleMessage(
      "Ключ сохранён; он применится при следующем рукопожатии или регистрации",
    ),
    "warpStr5": MessageLookupByLibrary.simpleMessage(
      "Публичный ключ узла Cloudflare",
    ),
    "warpStr50": MessageLookupByLibrary.simpleMessage("WARP выключен"),
    "warpStr51": MessageLookupByLibrary.simpleMessage(
      "Cloudflare WARP включён",
    ),
    "warpStr52": MessageLookupByLibrary.simpleMessage("WARP включён"),
    "warpStr53": MessageLookupByLibrary.simpleMessage(
      "Лицензионный ключ очищен",
    ),
    "warpStr54": MessageLookupByLibrary.simpleMessage(
      "Установлено следование основному выбору",
    ),
    "warpStr55": MessageLookupByLibrary.simpleMessage(
      "Пара ключей Curve25519 создана заново",
    ),
    "warpStr56": MessageLookupByLibrary.simpleMessage(
      "Сброшено к значению по умолчанию: WARP через прокси",
    ),
    "warpStr57": MessageLookupByLibrary.simpleMessage(
      "Режим «прокси через WARP»: все узлы провайдера подключаются через туннель WARP, что спасает узлы, заблокированные GFW. Выбирать диалер не нужно.",
    ),
    "warpStr58": MessageLookupByLibrary.simpleMessage("Не проверено"),
    "warpStr59": MessageLookupByLibrary.simpleMessage(
      "Для самых чистых значений отключите прокси перед сканированием.",
    ),
    "warpStr6": MessageLookupByLibrary.simpleMessage(
      "DIRECT (подключение к Cloudflare напрямую)",
    ),
    "warpStr60": MessageLookupByLibrary.simpleMessage(
      "Примечание: задержка при включённом прокси включает накладные расходы туннеля.",
    ),
    "warpStr61": MessageLookupByLibrary.simpleMessage("Не включено"),
    "warpStr62": MessageLookupByLibrary.simpleMessage("Не задано"),
    "warpStr63": MessageLookupByLibrary.simpleMessage("Узлы провайдера"),
    "warpStr64": MessageLookupByLibrary.simpleMessage(
      "Показать все ключи WireGuard",
    ),
    "warpStr65": MessageLookupByLibrary.simpleMessage("Проверка…"),
    "warpStr66": MessageLookupByLibrary.simpleMessage(
      "Регистрация устройства в Cloudflare и создание ключей…",
    ),
    "warpStr67": MessageLookupByLibrary.simpleMessage("Глубокая диагностика…"),
    "warpStr68": MessageLookupByLibrary.simpleMessage(
      "Создание ключа X25519 и регистрация устройства…",
    ),
    "warpStr69": MessageLookupByLibrary.simpleMessage(
      "Привязка ключа через официальный API…",
    ),
    "warpStr7": MessageLookupByLibrary.simpleMessage(
      "Проверка утечки региона Google",
    ),
    "warpStr70": MessageLookupByLibrary.simpleMessage(
      "Доступных узлов не найдено. Проверьте сеть или отключите прокси и повторите попытку.",
    ),
    "warpStr71": MessageLookupByLibrary.simpleMessage(
      "Подключение к прокси через WARP; выходным узлом остаётся прокси",
    ),
    "warpStr72": MessageLookupByLibrary.simpleMessage(
      "Подключение к WARP через прокси с поддержкой пересылки UDP",
    ),
    "warpStr73": MessageLookupByLibrary.simpleMessage(
      "Активировать и привязать",
    ),
    "warpStr74": MessageLookupByLibrary.simpleMessage(
      "Нажмите, чтобы включить WARP",
    ),
    "warpStr75": MessageLookupByLibrary.simpleMessage(
      "Создать конфигурацию WARP",
    ),
    "warpStr76": MessageLookupByLibrary.simpleMessage(
      "Готово (загружена встроенная действующая пара ключей)",
    ),
    "warpStr77": MessageLookupByLibrary.simpleMessage(
      "Напрямую или обычный прокси (warp=off)",
    ),
    "warpStr78": MessageLookupByLibrary.simpleMessage("ОК"),
    "warpStr79": MessageLookupByLibrary.simpleMessage("Порт"),
    "warpStr8": MessageLookupByLibrary.simpleMessage(
      "MTU установлен на 1280 (рекомендуется)",
    ),
    "warpStr80": MessageLookupByLibrary.simpleMessage("Порт"),
    "warpStr81": MessageLookupByLibrary.simpleMessage("Номер порта"),
    "warpStr82": MessageLookupByLibrary.simpleMessage("Порт обновлён"),
    "warpStr83": MessageLookupByLibrary.simpleMessage(
      "Порт сброшен на 0 (по умолчанию 2408)",
    ),
    "warpStr84": MessageLookupByLibrary.simpleMessage("Группы политик"),
    "warpStr85": MessageLookupByLibrary.simpleMessage(
      "Привязать лицензионный ключ WARP+",
    ),
    "warpStr86": MessageLookupByLibrary.simpleMessage(
      "Используется узел провайдера, выбранный на панели",
    ),
    "warpStr87": MessageLookupByLibrary.simpleMessage("Свои правила"),
    "warpStr88": MessageLookupByLibrary.simpleMessage("Виртуальный IPv4"),
    "warpStr89": MessageLookupByLibrary.simpleMessage("Виртуальный IPv6"),
    "warpStr9": MessageLookupByLibrary.simpleMessage("MTU установлен на 1360"),
    "warpStr90": MessageLookupByLibrary.simpleMessage(
      "Обход капчи и региональных блокировок",
    ),
    "warpStr91": MessageLookupByLibrary.simpleMessage("Отвязать"),
    "warpStr92": MessageLookupByLibrary.simpleMessage("Лицензионный ключ"),
    "warpStr93": MessageLookupByLibrary.simpleMessage(
      "Задайте порт WireGuard (0 — порт по умолчанию 2408):",
    ),
    "warpStr94": MessageLookupByLibrary.simpleMessage(
      "Задайте предпочтительный IP для Cloudflare WARP; введите auto, чтобы использовать официальный лучший IP:",
    ),
    "warpStr95": MessageLookupByLibrary.simpleMessage("Следовать диалеру"),
    "warpStr96": MessageLookupByLibrary.simpleMessage(
      "Пограничный узел (Colo)",
    ),
    "warpStr97": MessageLookupByLibrary.simpleMessage(
      "Соединение не завершено или проверка истекла",
    ),
    "warpStr98": MessageLookupByLibrary.simpleMessage("Выберите WARP-диалер"),
    "warpStr99": MessageLookupByLibrary.simpleMessage("Выберите MTU WireGuard"),
    "warpSwitchedTo": m176,
    "warpUnknownColo": MessageLookupByLibrary.simpleMessage("Неизвестный узел"),
    "wave": MessageLookupByLibrary.simpleMessage("Волна"),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage(
      "Настройки WebDAV",
    ),
    "whitelist": MessageLookupByLibrary.simpleMessage("Белый список"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage(
      "Режим белого списка",
    ),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("Записать в систему"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "Требуются права администратора",
    ),
    "wrongBackupPassword": MessageLookupByLibrary.simpleMessage(
      "Неверный пароль или резервная копия изменена",
    ),
    "years": m177,
  };
}
