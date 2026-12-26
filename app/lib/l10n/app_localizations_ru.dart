// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Wardkeep';

  @override
  String get actionSave => 'Сохранить';

  @override
  String get actionCancel => 'Отмена';

  @override
  String get actionDelete => 'Удалить';

  @override
  String get actionEdit => 'Изменить';

  @override
  String get actionReset => 'Сбросить';

  @override
  String get actionSkip => 'Пропустить';

  @override
  String get actionNext => 'Далее';

  @override
  String get actionImport => 'Импорт';

  @override
  String get actionDownload => 'Скачать';

  @override
  String get actionCopyAll => 'Копировать всё';

  @override
  String get actionClear => 'Очистить';

  @override
  String get tooltipMore => 'Ещё';

  @override
  String get tooltipShow => 'Показать';

  @override
  String get tooltipHide => 'Скрыть';

  @override
  String get searchHint => 'Поиск';

  @override
  String get tooltipLogs => 'Журнал';

  @override
  String get tooltipSettings => 'Настройки';

  @override
  String get statusConnected => 'Подключено';

  @override
  String get statusConnecting => 'Подключение…';

  @override
  String get statusDisconnecting => 'Отключение…';

  @override
  String get statusError => 'Не удалось подключиться';

  @override
  String get statusNoInternet => 'Нет подключения к интернету';

  @override
  String get statusDisconnected => 'Не подключено';

  @override
  String get stagePermission => 'Ожидание разрешения VPN';

  @override
  String get stageNetworkCheck => 'Проверка подключения к интернету';

  @override
  String get stagePrepare => 'Подготовка конфигурации';

  @override
  String get stageEngineStart => 'Запуск ядра';

  @override
  String get stageTunnelUp => 'Открытие туннеля';

  @override
  String get stageHandshake => 'Связь с сервером';

  @override
  String get stageConnected => 'Подключено';

  @override
  String get buttonConnect => 'Подключить';

  @override
  String get buttonDisconnect => 'Отключить';

  @override
  String get buttonCancel => 'Отмена';

  @override
  String get locationLabel => 'Расположение';

  @override
  String get noServers => 'Нет серверов';

  @override
  String get noServersHint => 'Добавьте сервер, чтобы начать';

  @override
  String get automatic => 'Автоматически';

  @override
  String get automaticHint => 'Самый быстрый сервер, меняется при сбое';

  @override
  String get anyServerInCountry => 'Любой сервер в этой стране';

  @override
  String get torNetwork => 'Сеть Tor';

  @override
  String get torHopBridge => 'Мост';

  @override
  String get torHopEntry => 'Вход';

  @override
  String get torHopRelay => 'Узел';

  @override
  String get torHopExit => 'Выход';

  @override
  String get torHopHidden => 'Скрыто';

  @override
  String get torHopUnknown => 'Неизвестно';

  @override
  String get hopYou => 'Вы';

  @override
  String get hopYouNote =>
      'Здесь вы находитесь на самом деле. Отсюда начинается ваш трафик.';

  @override
  String get hopServer => 'Сервер';

  @override
  String get hopServerNote =>
      'Ваш трафик идёт в зашифрованном виде до этого сервера и выходит здесь, поэтому сайты видят его адрес, а не ваш.';

  @override
  String get hopBridgeNote =>
      'Ваш первый узел. Мост скрывает от вашей сети, что вы пользуетесь Tor. Он знает, кто вы, но не знает, куда вы идёте.';

  @override
  String get hopEntryNote =>
      'Первый узел. Он знает ваш адрес, но не знает, что вы посещаете.';

  @override
  String get hopRelayNote =>
      'Средний узел. Он не знает ни кто вы, ни что вы посещаете; он лишь передаёт трафик дальше.';

  @override
  String get hopExitNote =>
      'Последний узел. Он видит, куда вы идёте, но не знает, кто вы, а сайты видят его адрес.';

  @override
  String get hopHiddenNote =>
      'Местоположение моста скрыто его транспортом, поэтому его нельзя показать на карте.';

  @override
  String get hopTransport => 'Транспорт';

  @override
  String get hopProtocol => 'Протокол';

  @override
  String get hopAddress => 'Адрес';

  @override
  String get hopLatency => 'Задержка';

  @override
  String get hopExitAddress => 'Адрес выхода';

  @override
  String get menuNewGroup => 'Новая группа';

  @override
  String get groupNameHint => 'Название группы';

  @override
  String get groupCreate => 'Создать';

  @override
  String get menuMoveToGroup => 'Переместить в группу';

  @override
  String get groupMoveTitle => 'Переместить в';

  @override
  String get menuRenameGroup => 'Переименовать';

  @override
  String get menuDeleteGroup => 'Удалить группу';

  @override
  String get groupDeleteTitle => 'Удалить эту группу?';

  @override
  String groupDeleteBody(String name) {
    return 'Её серверы не удаляются. Они вернутся в «$name».';
  }

  @override
  String get groupEmptyHint =>
      'Серверов пока нет. Откройте меню сервера и выберите «Переместить в группу».';

  @override
  String get menuShareGroupFile => 'Сохранить как текстовый файл';

  @override
  String get menuCopyGroupLinks => 'Копировать ссылки';

  @override
  String groupSavedToast(String servers) {
    return 'Сохранено: $servers';
  }

  @override
  String groupCopiedToast(String servers) {
    return 'Скопировано: $servers';
  }

  @override
  String get groupNothingToShare =>
      'Ни у одного из этих серверов нет ссылки для обмена.';

  @override
  String groupSkipped(String servers) {
    return 'Пропущены, нет ссылки для обмена: $servers';
  }

  @override
  String get emptyTitle => 'Профилей пока нет';

  @override
  String get emptyHint => 'Импортируйте конфигурацию, ссылку или подписку.';

  @override
  String get importConfig => 'Импорт конфигурации';

  @override
  String failoverToast(String to, String from) {
    return 'Переключено на $to — $from перестал отвечать';
  }

  @override
  String get unknownLocation => 'Неизвестное расположение';

  @override
  String errorFailed(String stage, String reason) {
    return '$stage: не удалось — $reason';
  }

  @override
  String get errTimeout => 'сервер не ответил вовремя';

  @override
  String get errRefused => 'сервер отклонил соединение';

  @override
  String get errReset => 'соединение было сброшено сетью';

  @override
  String get errNoRoute => 'сервер недоступен из этой сети';

  @override
  String get errNetworkUnreachable => 'сеть недоступна';

  @override
  String get errDns => 'не удалось определить адрес сервера';

  @override
  String get errTls => 'сертификат безопасности сервера отклонён';

  @override
  String get errAuth => 'имя пользователя или пароль отклонены';

  @override
  String get errClosed => 'сервер закрыл соединение';

  @override
  String get errCertDate =>
      'сертификат сервера просрочен или ещё не действует (проверьте также дату и время на телефоне)';

  @override
  String get errCertUntrusted =>
      'сертификат сервера подписан недоверенным центром';

  @override
  String get errCertName =>
      'сертификат сервера выдан для другого имени, чем то, к которому вы подключаетесь';

  @override
  String get errTlsKeys =>
      'общий ключ (tls-auth или tls-crypt) не совпадает с ключом сервера';

  @override
  String get errReality =>
      'сервер отклонил рукопожатие Reality (проверьте публичный ключ, short ID и имя сервера)';

  @override
  String get errNoHandshake =>
      'сервер не ответил на рукопожатие (проверьте ключи, адрес и открыт ли UDP-порт)';

  @override
  String get errUdpBlocked =>
      'сервер не ответил по UDP; сеть может блокировать его, попробуйте сервер на TCP';

  @override
  String get errPortInUse => 'локальный порт занят другим приложением';

  @override
  String get errTorTimeout =>
      'Tor не успел подключиться. Возможно, эта сеть блокирует Tor; используйте мост (Snowflake или obfs4)';

  @override
  String get errTorBridgeTimeout =>
      'Tor не успел подключиться. Мост может быть заблокирован или перегружен; попробуйте другой тип моста (Snowflake или obfs4)';

  @override
  String get errTorBadBridge =>
      'строка моста Tor недействительна (нужны транспорт, адрес и отпечаток)';

  @override
  String get errTorMeek =>
      'мосты meek больше не поддерживаются; выберите в профиле Snowflake или obfs4';

  @override
  String get errTorMissing => 'в этой сборке нет клиента Tor';

  @override
  String get errPermission => 'разрешение VPN не выдано';

  @override
  String get errCoreLost => 'потеряно соединение со службой ядра';

  @override
  String get selectLocation => 'Выбор расположения';

  @override
  String get testSpeedTooltip => 'Проверить скорость всех серверов';

  @override
  String get addServersTooltip => 'Добавить серверы';

  @override
  String get menuImport => 'Импорт конфигурации, ссылки или QR';

  @override
  String get menuNewServer => 'Добавить сервер вручную';

  @override
  String get menuSubscription => 'Добавить подписку';

  @override
  String get menuManage => 'Серверы и подписки';

  @override
  String get menuSetDefault => 'Сделать основным';

  @override
  String get badgeDefault => 'Основной';

  @override
  String get menuDeleteAll => 'Удалить все серверы';

  @override
  String get deleteAllTitle => 'Удалить все серверы?';

  @override
  String get deleteAllBody =>
      'Все добавленные вами серверы и подписки будут удалены. Встроенное подключение Tor останется, и приложение вернётся к нему.';

  @override
  String get menuRestoreTor => 'Восстановить Tor по умолчанию';

  @override
  String get deletedAllToast => 'Все серверы удалены';

  @override
  String defaultSetToast(String name) {
    return '$name теперь основной';
  }

  @override
  String serversCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сервера',
      many: '$count серверов',
      few: '$count сервера',
      one: '$count сервер',
    );
    return '$_temp0';
  }

  @override
  String get otherGroup => 'Другие';

  @override
  String get torGroup => 'Tor';

  @override
  String get noServersYet => 'Серверов пока нет';

  @override
  String get importHintShort =>
      'Импортируйте файл конфигурации, ссылку или подписку.';

  @override
  String get showServers => 'Показать серверы';

  @override
  String get hideServers => 'Скрыть серверы';

  @override
  String get menuEditServer => 'Изменить';

  @override
  String get menuBridgeSettings => 'Настройки мостов';

  @override
  String get menuShare => 'Поделиться ссылкой или QR';

  @override
  String get menuSetCountry => 'Указать страну';

  @override
  String get menuCredentials => 'Имя пользователя и пароль';

  @override
  String needsSignIn(String address) {
    return '$address · нужен вход';
  }

  @override
  String get countryOfServer => 'Страна этого сервера';

  @override
  String get guessFromName => 'Определить по названию';

  @override
  String get latencyNotTested => 'Не проверялся';

  @override
  String get latencyUnreachable => 'Недоступен';

  @override
  String get latencyTimeout => 'таймаут';

  @override
  String latencyMs(int ms) {
    return '$ms мс';
  }

  @override
  String get unknownCountry => 'Неизвестная страна';

  @override
  String get addServerTitle => 'Добавить сервер';

  @override
  String get addServerIntro =>
      'Выберите протокол. Ссылка или QR быстрее: используйте «Импорт».';

  @override
  String newServerTitle(String label) {
    return 'Новый сервер $label';
  }

  @override
  String get editServerTitle => 'Изменение сервера';

  @override
  String get torBridgesTitle => 'Мосты Tor';

  @override
  String get subscriptionEditNote =>
      'Этот сервер из подписки: ваши изменения будут заменены при её обновлении.';

  @override
  String get moreOptions => 'Дополнительно';

  @override
  String get countryRow => 'Страна';

  @override
  String get countryAuto => 'Определяется по названию и адресу';

  @override
  String get alreadyInList => 'Этот сервер уже есть в списке';

  @override
  String get choiceDefault => 'По умолчанию';

  @override
  String get torBridgesNone => 'Нет (напрямую или строки ниже)';

  @override
  String get torBridgesSnowflake => 'Snowflake';

  @override
  String get torBridgesObfs4 => 'obfs4 (встроенные мосты)';

  @override
  String get listHelper => 'Разделяйте значения запятыми';

  @override
  String get fillPaste => 'Вставить';

  @override
  String get fillFile => 'Файл';

  @override
  String get fillScanQr => 'Сканировать QR';

  @override
  String get openTextFile => 'Открыть текстовый файл';

  @override
  String couldNotReadFile(String error) {
    return 'Не удалось прочитать файл: $error';
  }

  @override
  String fieldRequired(String label) {
    return '$label *';
  }

  @override
  String formNoEditor(String protocol) {
    return 'Нет редактора для $protocol';
  }

  @override
  String get shareScanHint => 'Отсканируйте в Wardkeep или скопируйте ссылку.';

  @override
  String get shareCopy => 'Копировать ссылку';

  @override
  String get shareCopied => 'Ссылка скопирована';

  @override
  String get shareWarning =>
      'Содержит пароль или ключ сервера. Делитесь осторожно.';

  @override
  String shareFailed(String reason) {
    return 'Этим сервером нельзя поделиться ссылкой: $reason';
  }

  @override
  String get shareTooLong => 'Слишком длинно для QR-кода: скопируйте ссылку';

  @override
  String get obTitle1 => 'Приватно и просто';

  @override
  String get obText1 =>
      'Один спокойный экран для VPN, прокси и Tor. Выберите место и нажмите «Подключить».';

  @override
  String get obTitle2 => 'Добавьте серверы';

  @override
  String get obText2 =>
      'Импортируйте ссылку, QR-код, файл конфигурации или подписку. Или добавьте сервер вручную.';

  @override
  String get obTitle3Android => 'Android спросит один раз';

  @override
  String get obText3Android =>
      'Android попросит разрешить VPN-соединение. Разрешите, чтобы быть защищённым.';

  @override
  String get obTitle3Desktop => 'Всё готово';

  @override
  String get obText3Desktop =>
      'Запускается в режиме прокси без особых прав. Включите режим VPN в настройках, чтобы перехватывать весь трафик.';

  @override
  String get obAddFirst => 'Добавить первый сервер';

  @override
  String get bypassTitle => 'Списки исключений';

  @override
  String get bypassAddTooltip => 'Добавить список';

  @override
  String get bypassFromClipboard => 'Вставить из буфера обмена';

  @override
  String get bypassFromFile => 'Открыть файл .txt';

  @override
  String get bypassFromUrl => 'Скачать по ссылке';

  @override
  String get bypassType => 'Ввести вручную';

  @override
  String get bypassClipboardEmpty => 'Буфер обмена пуст';

  @override
  String get bypassPickFile => 'Открыть список исключений (.txt)';

  @override
  String bypassDownloadFailed(String error) {
    return 'Не удалось скачать список: $error';
  }

  @override
  String get bypassIntro =>
      'Сайты и адреса мимо VPN. По одному в строке: example.com, full:www.example.com, keyword:bank, regexp:…, 203.0.113.7 или 10.0.0.0/8. Строки с # игнорируются.';

  @override
  String get bypassNoLists => 'Списков пока нет.';

  @override
  String get bypassTypeList => 'Ввести список';

  @override
  String entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи',
      many: '$count записей',
      few: '$count записи',
      one: '$count запись',
    );
    return '$_temp0';
  }

  @override
  String get bypassOnlyTitle => 'Через VPN только из списков';

  @override
  String get bypassOnlyOn => 'Остальное идёт напрямую.';

  @override
  String get bypassOnlyOff => 'Из списков — напрямую, остальное — через VPN.';

  @override
  String get bypassNothing => 'Ни один список не включён.';

  @override
  String bypassInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записи используются',
      many: '$count записей используются',
      few: '$count записи используются',
      one: '$count запись используется',
    );
    return '$_temp0. Применится при следующем подключении.';
  }

  @override
  String get bypassHttpLink => 'Введите ссылку http(s)';

  @override
  String bypassServerAnswered(int code) {
    return 'сервер ответил $code';
  }

  @override
  String get bypassTooLarge => 'список больше 5 МБ';

  @override
  String get bypassDownloadTitle => 'Скачать список';

  @override
  String get bypassNewList => 'Новый список';

  @override
  String get bypassEditList => 'Изменение списка';

  @override
  String get bypassName => 'Название';

  @override
  String get bypassEntriesLabel => 'Записи, по одной в строке';

  @override
  String get bypassNoUsable => 'Пригодных записей пока нет.';

  @override
  String bypassSummary(String entries, String names, String ranges) {
    return '$entries · $names, $ranges.';
  }

  @override
  String bypassNames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count имени',
      many: '$count имён',
      few: '$count имени',
      one: '$count имя',
    );
    return '$_temp0';
  }

  @override
  String bypassRanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count адреса или диапазона',
      many: '$count адресов или диапазонов',
      few: '$count адреса или диапазона',
      one: '$count адрес или диапазон',
    );
    return '$_temp0';
  }

  @override
  String bypassIgnored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count строки будут проигнорированы:',
      many: '$count строк будут проигнорированы:',
      few: '$count строки будут проигнорированы:',
      one: '$count строка будет проигнорирована:',
    );
    return '$_temp0';
  }

  @override
  String bypassMoreIssues(int count) {
    return '… и ещё $count';
  }

  @override
  String get bypassReconnect =>
      'Переподключитесь, чтобы применить новый список';

  @override
  String get bypassDefaultName => 'Мой список';

  @override
  String get bypassPastedName => 'Вставленный список';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsServers => 'Серверы';

  @override
  String get manageServers => 'Серверы и подписки';

  @override
  String get manageServersHint => 'Серверы и подписки';

  @override
  String get settingsConnection => 'Подключение';

  @override
  String get vpnMode => 'Режим VPN (весь трафик)';

  @override
  String get vpnModeHint => 'Выкл.: только прокси, без разрешения VPN';

  @override
  String get systemProxy => 'Задать системный прокси';

  @override
  String get systemProxyHint =>
      'Включить системный прокси на время подключения';

  @override
  String get autoSwitch => 'Автопереключение при сбое';

  @override
  String get autoSwitchHint => 'При сбое пробовать следующий сервер';

  @override
  String get bypassLan => 'Локальная сеть мимо VPN';

  @override
  String get bypassLanHint =>
      'Локальные устройства напрямую (192.168.x.x, 10.x.x.x)';

  @override
  String get bypassListsHint => 'Сайты и адреса, которые идут мимо VPN';

  @override
  String bypassListsInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Используются $count записи',
      many: 'Используются $count записей',
      few: 'Используются $count записи',
      one: 'Используется $count запись',
    );
    return '$_temp0';
  }

  @override
  String get alwaysOnTitle => 'Постоянный VPN и блокировка без VPN';

  @override
  String get alwaysOnHint =>
      'Подключаться при загрузке и блокировать трафик, если VPN упал. Включите в настройках VPN Android (шестерёнка у Wardkeep).';

  @override
  String get openVpnSettingsFallback =>
      'Настройки → Сеть → VPN → шестерёнка у Wardkeep';

  @override
  String get splitTunneling => 'Раздельное туннелирование';

  @override
  String splitSummaryOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Через VPN работают только $count выбранных приложения',
      many: 'Через VPN работают только $count выбранных приложений',
      few: 'Через VPN работают только $count выбранных приложения',
      one: 'Через VPN работает только $count выбранное приложение',
    );
    return '$_temp0';
  }

  @override
  String splitSummaryBypass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count приложения работают без VPN',
      many: '$count приложений работают без VPN',
      few: '$count приложения работают без VPN',
      one: '$count приложение работает без VPN',
    );
    return '$_temp0';
  }

  @override
  String get splitSummaryOff => 'Все приложения используют VPN';

  @override
  String get remoteDns => 'Удалённый DNS';

  @override
  String get remoteDnsHelp =>
      'DNS через туннель, например https://1.1.1.1/dns-query или tls://1.1.1.1';

  @override
  String get settingsApp => 'Приложение';

  @override
  String get appearance => 'Оформление';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeSystem => 'Как в системе';

  @override
  String get language => 'Язык';

  @override
  String get languageSystem => 'Как в системе';

  @override
  String get stopOnClose => 'Отключать VPN при закрытии приложения';

  @override
  String get splitTitle => 'Раздельное туннелирование';

  @override
  String get splitAll => 'Все приложения';

  @override
  String get splitOnlySelected => 'Только выбранные';

  @override
  String get splitBypassSelected => 'Выбранные мимо VPN';

  @override
  String get splitHelpOffMode => 'Все приложения используют VPN.';

  @override
  String get splitHelpOnlyNone => 'Приложения не выбраны: все используют VPN.';

  @override
  String splitHelpOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Через VPN только $count приложения.',
      many: 'Через VPN только $count приложений.',
      few: 'Через VPN только $count приложения.',
      one: 'Через VPN только $count приложение.',
    );
    return '$_temp0';
  }

  @override
  String splitHelpBypass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count приложения идут напрямую.',
      many: '$count приложений идут напрямую.',
      few: '$count приложения идут напрямую.',
      one: '$count приложение идёт напрямую.',
    );
    return '$_temp0';
  }

  @override
  String get searchApps => 'Поиск приложений';

  @override
  String get showSystemApps => 'Показывать системные приложения';

  @override
  String couldNotListApps(String error) {
    return 'Не удалось получить список приложений: $error';
  }

  @override
  String get scanTitle => 'Сканирование QR-кода';

  @override
  String get scanTorch => 'Фонарик';

  @override
  String scanCameraUnavailable(String code) {
    return 'Камера недоступна: $code';
  }

  @override
  String get scanPoint => 'Наведите камеру на QR-код конфигурации';

  @override
  String get credTitle => 'Вход';

  @override
  String credNeeds(String name) {
    return 'Для $name нужны имя пользователя и пароль.';
  }

  @override
  String get credUsername => 'Имя пользователя';

  @override
  String get credPassword => 'Пароль';

  @override
  String get logsEmpty => 'Записей в журнале пока нет.';

  @override
  String get profilesTitle => 'Серверы и подписки';

  @override
  String get addSubscriptionTooltip => 'Добавить подписку';

  @override
  String get testLatencyTooltip => 'Проверить задержку';

  @override
  String get profilesEmptyHint =>
      'Профилей нет. Нажмите «Импорт», чтобы добавить.';

  @override
  String get profilesDragHint =>
      'Удерживайте и перетащите, чтобы изменить порядок. Переключение идёт в этом порядке.';

  @override
  String get myProfiles => 'Мои профили';

  @override
  String subRefreshed(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count профиля',
      many: '$count профилей',
      few: '$count профиля',
      one: '$count профиль',
    );
    return '$name: $_temp0';
  }

  @override
  String get refreshTooltip => 'Обновить';

  @override
  String get subDeleteWithProfiles => 'Удалить подписку и её профили';

  @override
  String subUsageOf(String used, String total) {
    return '$used из $total';
  }

  @override
  String subUsed(String used) {
    return 'использовано $used';
  }

  @override
  String get subExpired => 'истекла';

  @override
  String get subExpiresToday => 'истекает сегодня';

  @override
  String subExpiresIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'истекает через $days дня',
      many: 'истекает через $days дней',
      few: 'истекает через $days дня',
      one: 'истекает через $days день',
    );
    return '$_temp0';
  }

  @override
  String subUpdated(String ago) {
    return 'обновлено $ago';
  }

  @override
  String get agoJustNow => 'только что';

  @override
  String agoMinutes(int count) {
    return '$count мин назад';
  }

  @override
  String agoHours(int count) {
    return '$count ч назад';
  }

  @override
  String agoDays(int count) {
    return '$count дн назад';
  }

  @override
  String subRefreshFailed(String error) {
    return 'Последнее обновление не удалось: $error';
  }

  @override
  String get importTitle => 'Импорт конфигурации';

  @override
  String get importDescription =>
      'Вставьте ссылку, конфигурацию или подписку — или откройте файл или отсканируйте QR-код.';

  @override
  String get importScanQr => 'Сканировать QR';

  @override
  String get importOpenFile => 'Открыть файл';

  @override
  String get importPaste => 'Вставить';

  @override
  String get importSubscription => 'Подписка';

  @override
  String get importTor => 'Tor';

  @override
  String get importAddTor => 'Добавить Tor';

  @override
  String get importTorDirect => 'Tor (напрямую)';

  @override
  String get importTorSnowflake => 'Tor + мост Snowflake';

  @override
  String get importTorObfs4 => 'Tor + мосты obfs4';

  @override
  String importedProfiles(int added, int dupes) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'Импортировано $added профиля',
      many: 'Импортировано $added профилей',
      few: 'Импортировано $added профиля',
      one: 'Импортирован $added профиль',
    );
    String _temp1 = intl.Intl.pluralLogic(
      dupes,
      locale: localeName,
      other: ', уже были: $dupes',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String importNothing(String reason) {
    return 'Ничего не импортировано: $reason';
  }

  @override
  String importPartial(int added, int failed) {
    return 'Импортировано $added, не удалось $failed';
  }

  @override
  String get subAddTitle => 'Добавить подписку';

  @override
  String get subEditTitle => 'Изменение подписки';

  @override
  String get subUrlLabel => 'Ссылка подписки';

  @override
  String get subUrlHint =>
      'https://provider.example/sub/… или nordvpn://<токен>';

  @override
  String get subNameLabel => 'Название (необязательно)';

  @override
  String get subNameHelp => 'По умолчанию — название провайдера или имя хоста';

  @override
  String get subAuthLabel => 'Аутентификация';

  @override
  String get authNone => 'Нет';

  @override
  String get authBasic => 'Имя и пароль (Basic)';

  @override
  String get authBearer => 'Токен Bearer';

  @override
  String get authHeader => 'Свой заголовок';

  @override
  String get authQuery => 'Токен в ссылке';

  @override
  String get subUsername => 'Имя пользователя';

  @override
  String get subPassword => 'Пароль';

  @override
  String get subHeaderName => 'Имя заголовка';

  @override
  String get subHeaderValue => 'Значение заголовка';

  @override
  String get subParamName => 'Имя параметра';

  @override
  String get subToken => 'Токен';

  @override
  String get subDownloadLabel => 'Загрузка';

  @override
  String get subDownloadHelp =>
      'Провайдер заблокирован? VPN всё равно загрузит';

  @override
  String get subViaDirect => 'Напрямую';

  @override
  String get subViaAuto => 'Напрямую или через VPN, если заблокировано';

  @override
  String get subViaTunnel => 'Всегда через VPN (сначала подключитесь)';

  @override
  String get subErrUrl =>
      'Введите ссылку подписки http(s) (или nordvpn://<токен доступа>)';

  @override
  String get subErrHeader => 'Введите имя заголовка';

  @override
  String get subErrToken => 'Введите токен';

  @override
  String get subAddAndDownload => 'Добавить и скачать';

  @override
  String get subSaveAndRefresh => 'Сохранить и обновить';

  @override
  String subUpdatedToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count профиля',
      many: '$count профилей',
      few: '$count профиля',
      one: '$count профиль',
    );
    return 'Подписка обновлена: $_temp0';
  }

  @override
  String get flName => 'Название';

  @override
  String get flServer => 'Сервер';

  @override
  String get flPort => 'Порт';

  @override
  String get flPassword => 'Пароль';

  @override
  String get flUsername => 'Имя пользователя';

  @override
  String get flUuid => 'UUID';

  @override
  String get flSecurity => 'Защита';

  @override
  String get flFlow => 'Flow';

  @override
  String get flCipher => 'Шифр';

  @override
  String get flEncryption => 'Шифрование';

  @override
  String get flAlterId => 'Alter id';

  @override
  String get flTlsServerName => 'Имя сервера TLS (SNI)';

  @override
  String get flTlsFingerprint => 'Отпечаток TLS';

  @override
  String get flAlpn => 'ALPN';

  @override
  String get flSkipCertCheck => 'Не проверять сертификат';

  @override
  String get flPinnedCert => 'Закреплённый сертификат (PEM)';

  @override
  String get flRealityPublicKey => 'Открытый ключ Reality';

  @override
  String get flRealityShortId => 'Короткий id Reality';

  @override
  String get flTransport => 'Транспорт';

  @override
  String get flHostHeader => 'Заголовок Host';

  @override
  String get flPath => 'Путь';

  @override
  String get flGrpcService => 'Имя службы gRPC';

  @override
  String get flPlugin => 'Плагин';

  @override
  String get flPluginOptions => 'Параметры плагина';

  @override
  String get flObfuscation => 'Обфускация';

  @override
  String get flObfsPassword => 'Пароль обфускации';

  @override
  String get flUploadMbps => 'Отдача (Мбит/с)';

  @override
  String get flDownloadMbps => 'Загрузка (Мбит/с)';

  @override
  String get flCongestion => 'Управление перегрузкой';

  @override
  String get flUdpRelay => 'Режим ретрансляции UDP';

  @override
  String get flUseQuic => 'Использовать HTTP/3 (QUIC)';

  @override
  String get flTunnelAddress => 'Ваш адрес в туннеле';

  @override
  String get flRoutedNetworks => 'Маршрутизируемые сети';

  @override
  String get flDnsServers => 'Серверы DNS';

  @override
  String get flMtu => 'MTU';

  @override
  String get flKeepalive => 'Keepalive (секунды)';

  @override
  String get flPrivateKey => 'Закрытый ключ';

  @override
  String get flServerPublicKey => 'Открытый ключ сервера';

  @override
  String get flPresharedKey => 'Предварительный общий ключ';

  @override
  String get flReservedBytes => 'Зарезервированные байты';

  @override
  String get flAuthDigest => 'Дайджест аутентификации';

  @override
  String get flCaCert => 'Сертификат CA (PEM)';

  @override
  String get flClientCert => 'Сертификат клиента (PEM)';

  @override
  String get flClientKey => 'Ключ клиента (PEM)';

  @override
  String get flControlWrap => 'Защита канала управления';

  @override
  String get flControlWrapKey => 'Ключ канала управления';

  @override
  String get flKeyDirection => 'Направление ключа';

  @override
  String get flRemoteCertType => 'Тип сертификата сервера';

  @override
  String get flVerifyServerName => 'Проверять имя сервера';

  @override
  String get flHostKeys => 'Ключи хоста';

  @override
  String get flPrivateKeyPem => 'Закрытый ключ (PEM)';

  @override
  String get flKeyPassphrase => 'Парольная фраза ключа';

  @override
  String get flBridges => 'Мосты';

  @override
  String get flBridgeLines => 'Строки мостов';

  @override
  String get flJc => 'Jc (число мусорных пакетов)';

  @override
  String get flSignaturePacket => 'I1 (пакет-подпись)';

  @override
  String get hpAuthorizedKeys =>
      'Формат authorized_keys; пусто — принимается любой ключ';

  @override
  String get hpDefaultsToServer => 'По умолчанию — адрес сервера';

  @override
  String get hpTorBridges =>
      'Пусто — прямое подключение к Tor или мосты из строк ниже';

  @override
  String get hpExampleAddress => 'Например, 10.8.0.2/32';

  @override
  String get hpExamplePlugin => 'Например, shadow-tls или v2ray-plugin';

  @override
  String get hpHostOrIp => 'Имя хоста или IP-адрес';

  @override
  String get hpNeededReality => 'Нужно, когда защита — reality';

  @override
  String get hpOnlySelfSigned =>
      'Только для серверов с самоподписанным сертификатом, который нельзя закрепить';

  @override
  String get hpHysteriaObfs =>
      'salamander для Hysteria 2; пароль обфускации для Hysteria 1';

  @override
  String get hpTrustCert =>
      'Доверять этому сертификату вместо системных центров';

  @override
  String get hpWhichBrowser => 'Рукопожатие TLS какого браузера имитировать';

  @override
  String get hpWarpReserved => 'Три числа, как в конфигурациях WARP';

  @override
  String get hpOneBridgePerLine =>
      'Один мост на строку, как в torrc, но без «Bridge »';

  @override
  String get exitTitle => 'Показывать адрес и страну выхода';

  @override
  String get exitHint =>
      'Спрашивать у Cloudflare (1.1.1.1) / api.country.is ваш адрес и страну, в том числе без подключения.';

  @override
  String exitIpLabel(String ip) {
    return 'IP $ip';
  }

  @override
  String connectedTo(String place) {
    return 'Подключено: $place';
  }

  @override
  String formRequired(String label) {
    return 'Поле «$label» обязательно';
  }

  @override
  String formNotNumber(String label) {
    return 'Поле «$label» должно быть целым числом';
  }

  @override
  String formNotBool(String label) {
    return 'Поле «$label» должно быть включено или выключено';
  }

  @override
  String formBadChoice(String label, String value, String choices) {
    return '$label: «$value» нет среди вариантов: $choices';
  }

  @override
  String get formRealityOnlyVless => 'Reality доступен только для VLESS';

  @override
  String formUnknownSecurity(String value) {
    return 'Неизвестная защита: $value';
  }

  @override
  String get formReservedBytes =>
      'Зарезервированные байты должны быть числами от 0 до 255';

  @override
  String get formRealityKeyRequired =>
      'При защите Reality нужен открытый ключ Reality';

  @override
  String get importUnsupported =>
      'Это не ссылка на сервер, не подписка и не конфигурация, которую Wardkeep может прочитать';

  @override
  String importUnsupportedScheme(String scheme) {
    return 'Ссылки, начинающиеся с $scheme://, не поддерживаются';
  }

  @override
  String get importXrayServer =>
      'Это конфигурация сервера Xray. Импортируйте её на сервере (wardkeep-server import xray), а не как клиентский профиль';

  @override
  String get subAuthFailed =>
      'Подписка отклонила вход. Проверьте имя пользователя, пароль или токен';

  @override
  String subHttp(String status) {
    return 'Сервер подписки ответил HTTP $status';
  }

  @override
  String get subTooLarge => 'Подписка больше 10 МБ';

  @override
  String get subBadUrl => 'Это не похоже на адрес подписки';

  @override
  String get bypassIssueEmptyExpression => 'пустое выражение';

  @override
  String get bypassIssueBadExpression => 'недопустимое выражение';

  @override
  String get bypassIssueBadName => 'недопустимое имя';

  @override
  String get bypassIssueGeo =>
      'гео-списки не поддерживаются; перечислите домены или диапазоны';

  @override
  String get bypassIssueBadEntry => 'это не домен, не адрес и не диапазон';

  @override
  String bypassIssueTooMany(int limit) {
    return 'больше $limit записей: остальные игнорируются';
  }

  @override
  String get torStarting => 'Запуск Tor';

  @override
  String torBootstrap(int percent) {
    return 'Подключение к Tor: $percent%';
  }

  @override
  String get torCircuit => 'Построение цепочки Tor';

  @override
  String torRetry(int attempt, int attempts) {
    return 'Повторная попытка Tor ($attempt/$attempts)';
  }

  @override
  String get importNoServer =>
      'В этом тексте нет ни одного подходящего сервера';

  @override
  String importJsonSyntax(String found, int line, int column) {
    return 'Это некорректный JSON: неожиданный символ $found в строке $line, столбец $column.';
  }

  @override
  String importJsonEnd(int line, int column) {
    return 'Это некорректный JSON: текст обрывается слишком рано, в строке $line, столбец $column. Возможно, не хватает закрывающей скобки или кавычки.';
  }

  @override
  String get importJsonNoServer =>
      'Этот JSON корректен, но в нём нет ни одного прокси-сервера. Используйте клиентскую конфигурацию с исходящим подключением VLESS, VMess, Trojan, Shadowsocks или подобным.';

  @override
  String importJsonNoServerFound(String found) {
    return 'Этот JSON корректен, но в нём нет ни одного прокси-сервера (есть только $found). Используйте клиентскую конфигурацию с исходящим подключением VLESS, VMess, Trojan, Shadowsocks или подобным.';
  }

  @override
  String importTooLarge(int limit) {
    return 'Слишком большой объём для импорта (предел — $limit МБ).';
  }

  @override
  String get importFileEmpty => 'Файл пуст.';

  @override
  String get importFileNotText =>
      'Файл не является текстом, который Wardkeep может прочитать (похоже на двоичный или в неизвестной кодировке). Используйте текстовый файл в UTF-8 или UTF-16.';

  @override
  String get importFileNoPermission =>
      'У Wardkeep нет разрешения читать этот файл.';

  @override
  String get importFileMissing =>
      'Файл не найден. Возможно, его переместили или удалили.';

  @override
  String get importDetails => 'Подробности';

  @override
  String get importJsonNote =>
      'Подойдёт и JSON-конфигурация (Xray, sing-box, SIP008) или их список — текстом или файлом.';

  @override
  String get ipdbTitle => 'Офлайн-база стран';

  @override
  String get ipdbIntro =>
      'Скачайте базу один раз, и Wardkeep сам определит страну сервера или адреса, не обращаясь к сайтам.';

  @override
  String ipdbSizeNote(String size) {
    return 'Около $size · свободные данные (общественное достояние)';
  }

  @override
  String get ipdbDownload => 'Скачать';

  @override
  String get ipdbContinue => 'Продолжить';

  @override
  String get ipdbPause => 'Пауза';

  @override
  String get ipdbUpdate => 'Обновить';

  @override
  String get ipdbDelete => 'Удалить';

  @override
  String get ipdbDeleteTitle => 'Удалить базу?';

  @override
  String get ipdbUse => 'Использовать базу';

  @override
  String get ipdbStepV4 => 'IPv4';

  @override
  String get ipdbStepV6 => 'IPv6';

  @override
  String get ipdbStepPrepare => 'Подготовка';

  @override
  String get ipdbPreparing => 'Подготовка…';

  @override
  String get ipdbReady => 'Готово';

  @override
  String ipdbStoppedAt(int percent) {
    return 'Остановлено на $percent%. «Продолжить» начнёт с того же места.';
  }

  @override
  String ipdbFailed(String reason) {
    return 'Не удалось скачать: $reason';
  }

  @override
  String ipdbReadyLine(String ranges, String size) {
    return '$ranges диапазонов · $size';
  }

  @override
  String ipdbVersion(String version, String date) {
    return 'Версия $version · $date';
  }

  @override
  String ipdbLeft(String time) {
    return 'Осталось $time';
  }

  @override
  String get ipdbSource =>
      'Данные: региональные интернет-реестры и анонсы ASN (CC0), проект ip-location-db.';

  @override
  String get ipdbSubNone => 'Определять страны, не обращаясь к сайтам';

  @override
  String ipdbSubReady(String size) {
    return 'Вкл. · $size';
  }

  @override
  String ipdbSubOff(String size) {
    return 'Выкл. · $size';
  }

  @override
  String ipdbSubDownloading(int percent) {
    return 'Загрузка $percent%';
  }

  @override
  String ipdbSubStopped(int percent) {
    return 'Остановлено на $percent%';
  }

  @override
  String get ipdbErrNetwork => 'нет соединения с серверами данных';

  @override
  String get ipdbErrMirrors => 'серверы данных прислали не тот файл';

  @override
  String get bypassCountriesTitle => 'Страны';

  @override
  String get bypassCountriesNone => 'Страны не выбраны';

  @override
  String bypassCountriesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String get bypassCountriesIntro =>
      'Трафик в выбранные страны идёт напрямую в интернет, минуя VPN. Диапазоны их адресов берутся из офлайн-базы стран.';

  @override
  String get bypassCountriesGetDb => 'Скачать базу стран';

  @override
  String get bypassCountriesSearch => 'Поиск стран';

  @override
  String get windowMinimize => 'Свернуть';

  @override
  String get windowMaximize => 'Развернуть';

  @override
  String get windowRestore => 'Восстановить';

  @override
  String get windowClose => 'Закрыть';

  @override
  String get windowFullScreen => 'Полный экран';

  @override
  String get windowExitFullScreen => 'Выйти из полноэкранного режима';

  @override
  String get globeRecenter => 'Вернуть Землю';

  @override
  String get bypassCountriesZoneIntro =>
      'Для каждой отмеченной страны скачиваются её диапазоны адресов (несколько килобайт). Полная офлайн-база точнее и не требует загрузки.';

  @override
  String get bypassCountriesDownloading => 'Загрузка…';

  @override
  String get bypassCountriesFailed =>
      'Не удалось скачать. Нажмите, чтобы повторить.';

  @override
  String get bypassCountriesYourServer =>
      'Здесь ваш выбранный сервер: его трафик тоже пойдёт мимо VPN.';

  @override
  String get ipv6Title => 'IPv6';

  @override
  String get ipv6Hint =>
      'Выкл.: только IPv4; соединения IPv6 отклоняются, а не идут в обход VPN.';

  @override
  String get mtuTitle => 'MTU';

  @override
  String get mtuAuto => 'По умолчанию';

  @override
  String get mtuHelp =>
      'Размер пакета в туннеле (только режим VPN). Если на мобильной сети часть сайтов зависает, попробуйте от 1280 до 1420. Пусто — по умолчанию.';

  @override
  String mtuInvalid(int min, int max) {
    return 'Введите число от $min до $max.';
  }

  @override
  String get trayOpen => 'Открыть Wardkeep';

  @override
  String get trayQuit => 'Выход';

  @override
  String get traySwitchServer => 'Сменить сервер';

  @override
  String get keepInTray => 'Работать в трее';

  @override
  String get keepInTrayHint =>
      'Закрытие окна только скрывает его. Чтобы завершить приложение и VPN, выберите «Выход» в меню значка.';

  @override
  String usageUsed(String size) {
    return 'Использовано $size';
  }

  @override
  String get menuResetUsage => 'Сбросить счётчик данных';

  @override
  String get dnsPickerHelp =>
      'Имена сайтов разрешаются через VPN выбранным вами резолвером. DNSCrypt также доказывает, что ответ пришёл именно от него.';

  @override
  String get dnsDefault => 'По умолчанию';

  @override
  String get dnsSectionDnscrypt =>
      'DNSCrypt · DNSSEC, без логов, без фильтрации';

  @override
  String get dnsCustom => 'Свой адрес';

  @override
  String get dnsCustomLabel => 'Адрес или DNS-штамп';

  @override
  String get dnsAnonymized => 'Анонимный DNSCrypt';

  @override
  String get dnsAnonymizedHint =>
      'Запросы идут через ретранслятор, поэтому резолвер не видит, откуда они';

  @override
  String get dnsAnonymizedNeedsDnscrypt =>
      'Выберите резолвер DNSCrypt, чтобы включить это';

  @override
  String get dnsRelay => 'Ретранслятор';

  @override
  String get dnsRelayChoose => 'Выберите ретранслятор';

  @override
  String get dnsRelayAutomatic => 'Автоматически (другой оператор)';

  @override
  String get dnsErrAddress =>
      'Введите адрес, начинающийся с https://, tls://, tcp:// или udp://, либо штамп sdns://';

  @override
  String get dnsErrDamaged =>
      'Штамп повреждён или обрезан. Скопируйте его заново.';

  @override
  String get dnsErrUnsupported => 'Этот тип штампа не поддерживается';

  @override
  String get dnsErrRelayStamp => 'Это штамп ретранслятора, а не резолвера';

  @override
  String dnsLine(String resolver) {
    return 'DNS: $resolver';
  }

  @override
  String get dnsLimits =>
      'Это защищает имена, которые вы запрашиваете. Оно не скрывает, к каким сайтам вы потом подключаетесь.';

  @override
  String get dnsAnonymizedShort => 'анонимно';

  @override
  String get flAuthKey => 'Ключ авторизации';

  @override
  String get flControlServer => 'Сервер управления';

  @override
  String get flDeviceName => 'Имя устройства';

  @override
  String get flExitDevice => 'Устройство выхода';

  @override
  String get flUseSubnets => 'Использовать подсети других устройств';

  @override
  String get flTempDevice => 'Временное устройство';

  @override
  String get hpAuthKey =>
      'Заранее авторизованный ключ со страницы администратора Tailscale или созданный командой headscale preauthkeys create';

  @override
  String get hpControlServer =>
      'Пусто — Tailscale; для Headscale — его адрес, например https://hs.example.com';

  @override
  String get hpDeviceName =>
      'Имя этого устройства в сети; пусто — собственное имя устройства';

  @override
  String get hpExitDevice =>
      'Имя или адрес устройства, чьё интернет-соединение использовать; пусто — доступ только к вашим устройствам';

  @override
  String get hpTempDevice => 'Удаляется из сети, когда перестаёт быть на связи';

  @override
  String get devicesTitle => 'Мои устройства';

  @override
  String get devicesNotConnected =>
      'Подключите профиль Tailscale или Headscale, чтобы увидеть свои устройства.';

  @override
  String get devicesJoining => 'Подключение к сети…';

  @override
  String get devicesLoginNeeded =>
      'Сеть не приняла ключ этого устройства. Создайте новый ключ и измените профиль.';

  @override
  String get devicesEmpty => 'В этой сети пока нет других устройств.';

  @override
  String get devicesThisDevice => 'Это устройство';

  @override
  String get deviceOnline => 'В сети';

  @override
  String get deviceOffline => 'Не в сети';

  @override
  String deviceLastSeen(String when) {
    return 'Был в сети $when';
  }

  @override
  String get deviceUseAsExit => 'Использовать как выход';

  @override
  String get deviceStopExit => 'Больше не использовать как выход';

  @override
  String get deviceIsExit => 'Используется как выход';

  @override
  String get devicesExitHint =>
      'Используйте одно из своих устройств как выход: весь ваш трафик пойдёт через его соединение.';

  @override
  String get deviceCopyName => 'Копировать имя';

  @override
  String get deviceCopyAddress => 'Копировать адрес';

  @override
  String get deviceCopied => 'Скопировано';

  @override
  String get errMeshExit =>
      'Сейчас это устройство нельзя использовать как выход. Оно должно быть в сети и предоставлять своё соединение.';

  @override
  String get wnTlsInsecure =>
      'Сертификат сервера не проверяется. Любой на пути может читать или менять ваш трафик.';

  @override
  String get wnNoTls =>
      'Трафик не обёрнут в TLS. Его легко распознать, и он может быть прочитан по пути.';

  @override
  String get wnVmessLegacy =>
      'VMess — устаревший протокол, его легко распознать. VLESS с Reality — лучший выбор.';

  @override
  String get wnSsPlain =>
      'Без плагина вроде shadow-tls трафик выглядит как случайные байты, и некоторые сети блокируют такой шаблон.';

  @override
  String get wnHysteria1 =>
      'Hysteria 1 устарел. Используйте Hysteria 2, если сервер её поддерживает.';

  @override
  String get wnDpiVisible =>
      'Этот протокол легко опознаётся и часто блокируется в строгих сетях.';

  @override
  String get wnSshVisible => 'SSH-туннели легко опознаются.';

  @override
  String get wnDnsttSlow =>
      'Медленно (обычно намного меньше 1 Мбит/с) и только TCP. Отправляет много DNS-запросов, которые видит сеть. Используйте, когда ничего другого не работает.';

  @override
  String get wnDnsttOpen =>
      'Нет имени пользователя и пароля: любой, у кого есть эта ссылка, может пользоваться сервером.';

  @override
  String get wnMuxLossy =>
      'Мультиплексирование собирает много соединений в одно. Плохой канал может замедлить их все.';

  @override
  String get wnFragmentSide =>
      'Фрагментация рукопожатия помогает против одних фильтров, может ломаться на других и добавляет задержку.';

  @override
  String get wnEchServer =>
      'Нужен сервер с поддержкой ECH. Иначе соединение не установится.';

  @override
  String get wnWgChain =>
      'WireGuard внутри прокси: если прокси медленный, туннель может зависать. Прокси должен передавать UDP.';

  @override
  String get wnSubUnsigned =>
      'Этот список не подписан, поэтому подмену списка не обнаружить.';

  @override
  String get choiceOff => 'Выкл.';

  @override
  String get flMultiplexing => 'Мультиплексирование';

  @override
  String get flMuxPadding => 'Заполнение при мультиплексировании';

  @override
  String get flMuxMaxConnections => 'Макс. соединений';

  @override
  String get flMuxMinStreams => 'Мин. потоков в соединении';

  @override
  String get flMuxMaxStreams => 'Макс. потоков в соединении';

  @override
  String get hpMultiplexing =>
      'Много соединений в одном; сервер должен это разрешать. Не работает с flow VLESS';

  @override
  String get hpMuxMaxStreams => 'Вместо двух предыдущих';

  @override
  String get flTlsFragment => 'Фрагментировать рукопожатие TLS';

  @override
  String get flTlsRecordFragment => 'Фрагментировать записи TLS';

  @override
  String get flEch => 'Зашифрованный Client Hello (ECH)';

  @override
  String get flEchConfig => 'Конфигурация ECH (PEM)';

  @override
  String get flEchQueryName => 'Имя для поиска ECH';

  @override
  String get hpTlsFragment =>
      'Делит первый пакет, чтобы фильтр не мог прочитать имя сервера';

  @override
  String get hpTlsRecordFragment => 'Делит записи, а не пакеты';

  @override
  String get hpEch => 'Скрывает имя сервера; нужен сервер с поддержкой';

  @override
  String get hpEchConfig => 'Если пусто, ищется в DNS';

  @override
  String get hpEchQueryName => 'По умолчанию — имя сервера';

  @override
  String get flWgVia => 'Через прокси (ссылка)';

  @override
  String get hpWgVia =>
      'Пропускает WireGuard внутри этого прокси, для сетей, блокирующих UDP. Прокси должен передавать UDP';

  @override
  String get subSigned => 'Подписано';

  @override
  String get subKeyLabel => 'Ключ подписи (необязательно)';

  @override
  String get subKeyHelp =>
      'Открытый ключ провайдера. Ответ без верной подписи этим ключом отклоняется';

  @override
  String get subBackupLabel => 'Резервные адреса (необязательно)';

  @override
  String get subBackupHelp =>
      'По одному в строке. Пробуются по порядку, если первый недоступен';

  @override
  String get subErrKey => 'Ключ подписи не является верным открытым ключом';

  @override
  String get subUnsigned =>
      'Подписка не подписана, а ключ подписи задан, поэтому она отклонена';

  @override
  String get subBadSignature =>
      'Подпись подписки неверна: её могли изменить по пути, или ключ устарел';

  @override
  String get subStale =>
      'Этот ответ старше последнего принятого, поэтому он отклонён. Если провайдер восстановил старую копию, откройте подписку и сохраните её снова.';

  @override
  String get flTunnelDomain => 'Домен туннеля';

  @override
  String get flServerKey => 'Ключ сервера';

  @override
  String get flResolvers => 'DNS-резолверы';

  @override
  String get hpTunnelDomain =>
      'Зона, делегированная серверу туннеля, например t.example.com';

  @override
  String get hpServerKey => '64 шестнадцатеричные цифры; сервер выводит его';

  @override
  String get hpResolvers =>
      'Пробуются по порядку: udp://IP:port, tls://host:port или https://host/path';

  @override
  String get hpTunnelLogin =>
      'Логин SOCKS5-апстрима сервера; пусто, если его нет';

  @override
  String get scanFind => 'Найти рабочие резолверы';

  @override
  String get scanBusy => 'Проверяю резолверы…';

  @override
  String scanFound(int count) {
    return 'Найдено рабочих резолверов: $count';
  }

  @override
  String get scanNone =>
      'Ни один резолвер не сработал. Проверьте домен и ключ и что сервер запущен.';

  @override
  String get scanConnected =>
      'Сначала отключитесь: проверка должна идти напрямую, а не через VPN.';

  @override
  String get scanNeedsFields => 'Сначала введите домен туннеля и ключ сервера.';

  @override
  String get settingsLogging => 'Журнал и ошибки';

  @override
  String get debugLogging => 'Подробный журнал';

  @override
  String get debugLoggingOff => 'Выкл.';

  @override
  String debugLoggingUntil(String level, String time) {
    return '$level до $time';
  }

  @override
  String debugLoggingCore(String level, String mode) {
    return 'Ядро пишет: $level (сборка $mode)';
  }

  @override
  String get debugLoggingWarning =>
      'Подробный журнал замедляет соединения, расходует больше заряда и сохраняет больше подробностей. Он выключится сам через 24 часа.';

  @override
  String get logLevelInfo => 'Информация';

  @override
  String get logLevelDebug => 'Отладка';

  @override
  String get logLevelTrace => 'Трассировка (всё)';

  @override
  String get notifyErrors => 'Сообщать об ошибках';

  @override
  String get notifyErrorsHint =>
      'Когда что-то сломалось и приложение не смогло это исправить: красное уведомление в приложении и уведомление системы, когда приложение в фоне';

  @override
  String get logsView => 'Открыть журнал';

  @override
  String get logsExport => 'Сохранить как JSON Lines';

  @override
  String get logsSaved => 'Журнал сохранён';

  @override
  String get logsLevel => 'Уровень';

  @override
  String get logsLevelAll => 'Все уровни';

  @override
  String logsConnection(String conn) {
    return 'Соединение $conn';
  }

  @override
  String get logsNoMatch => 'Нет записей, подходящих под фильтр.';

  @override
  String logsDropped(int count, int max) {
    return 'Более старые записи не показаны ($count): страница хранит последние $max записей sing-box и Tor. Шаги подключения, предупреждения и ошибки хранятся дольше.';
  }

  @override
  String get errTorExited =>
      'Tor неожиданно остановился. Подключитесь снова; если это повторяется, посмотрите журнал.';

  @override
  String get errDnsttExited =>
      'DNS-туннель неожиданно остановился. Подключитесь снова; если это повторяется, посмотрите журнал.';

  @override
  String get errEngineFatal =>
      'Движок соединения остановился с ошибкой. Подключитесь снова; если это повторяется, посмотрите журнал.';

  @override
  String get errPanic =>
      'Внутри Wardkeep произошла ошибка, и соединение остановлено. Подробности в журнале.';

  @override
  String get errTorStreamFailed =>
      'Tor не смог открыть соединение с этим сайтом через сеть Tor.';

  @override
  String aboutVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get aboutLicense => 'Лицензия MIT';

  @override
  String get privacyTitle => 'Политика конфиденциальности';

  @override
  String get privacyIntro =>
      'У Wardkeep нет аккаунтов, рекламы, аналитики и отчётов о сбоях. У разработчиков нет сервера, которому приложение что-либо отправляет, поэтому ваши данные к нам никогда не попадают.';

  @override
  String get privacyDeviceTitle => 'Что остаётся на устройстве';

  @override
  String get privacyDevice =>
      'Ваши серверы (с паролями и ключами), подписки, настройки и счётчики трафика хранятся в закрытом хранилище приложения на этом устройстве. Они покидают его, только если вы сами их экспортируете или отправите.';

  @override
  String get privacyLogsTitle => 'Журналы';

  @override
  String get privacyLogs =>
      'Журналы хранятся только на этом устройстве. В них никогда нет посещаемых сайтов, IP-адресов, имён хостов и названий приложений: всё это удаляется до записи. Копировать, сохранять или отправлять их — решаете вы.';

  @override
  String get privacyAutoTitle => 'С чем приложение связывается само';

  @override
  String get privacyAutoCheck =>
      'Перед подключением: быстрая проверка, что интернет работает (публичные DNS-серверы Cloudflare, Google, Quad9 и OpenDNS и поиск имён microsoft.com и apple.com).';

  @override
  String get privacyAutoProbe =>
      'После подключения: тестовый запрос к Google (gstatic.com) через VPN, чтобы проверить, что сервер работает.';

  @override
  String get privacyAutoExit =>
      '«Показывать адрес и страну выхода» (включено, пока вы не выключите): Cloudflare (1.1.1.1) или api.country.is, которые видят адрес, с которого вы подключаетесь: ваш без подключения, адрес сервера при подключении.';

  @override
  String get privacyAutoDns =>
      'DNS: имена разрешает выбранный вами DNS-сервер (по умолчанию Cloudflare).';

  @override
  String get privacyAskTitle => 'Только по вашему запросу';

  @override
  String get privacyAskSubs =>
      'Добавленные вами подписки, которые обновляются со своего адреса (по умолчанию раз в день).';

  @override
  String get privacyAskIpdb =>
      'Офлайн-база стран (с jsDelivr или unpkg) и списки адресов стран, которые идут мимо VPN (с ipdeny.com или jsDelivr).';

  @override
  String get privacyAskNord =>
      'Список серверов NordVPN, если вы добавили аккаунт NordVPN.';

  @override
  String get privacyAskTor => 'Каталог и узлы Tor, когда вы пользуетесь Tor.';

  @override
  String get privacyServersTitle => 'Ваши VPN-серверы';

  @override
  String get privacyServers =>
      'Ваш трафик идёт через добавленные вами серверы, и приложение связывается с ними, чтобы проверять и использовать их. Их владельцы могут видеть ваш трафик, как любой VPN-провайдер; действует их собственная политика конфиденциальности, а не эта.';

  @override
  String get privacyPermsTitle => 'Разрешения (Android)';

  @override
  String get privacyPermVpn => 'VPN: чтобы направлять ваш трафик.';

  @override
  String get privacyPermNotify =>
      'Уведомления: чтобы показывать подключение и ошибки.';

  @override
  String get privacyPermCamera =>
      'Камера: только пока вы сканируете QR-код. Изображение не покидает устройство, сервисы Google не используются.';

  @override
  String get privacyPermApps =>
      'Список установленных приложений: только чтобы выбрать приложения для раздельного туннелирования.';

  @override
  String get privacyChangesTitle => 'Изменения и связь';

  @override
  String get privacyChanges =>
      'Wardkeep — открытый проект (MIT), поэтому всё это можно проверить в его коде. Если политика изменится, новая версия придёт с обновлением приложения. Вопросы: создайте issue на github.com/NoobforAl/wardkeep.';

  @override
  String privacyUpdated(String date) {
    return 'Последнее обновление: $date';
  }

  @override
  String get settingsNetwork => 'Сеть';

  @override
  String get settingsRouting => 'Маршрутизация';

  @override
  String get settingsPrivacy => 'Конфиденциальность';

  @override
  String get menuSelect => 'Выбрать';

  @override
  String selectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get selectAll => 'Выбрать все';

  @override
  String get bulkDeleteTitle => 'Удалить выбранные серверы?';

  @override
  String bulkDeleteBody(String servers) {
    return 'Будет удалено с этого устройства: $servers. Сервер из подписки вернётся при следующем обновлении подписки.';
  }

  @override
  String bulkDeletedToast(String servers) {
    return 'Удалено: $servers';
  }

  @override
  String bulkMovedToast(String servers, String group) {
    return 'Перемещено: $servers → $group';
  }

  @override
  String get profilesHintActions =>
      'Нажмите, чтобы выбрать сервер, удерживайте — меню, перетащите значок справа, чтобы изменить порядок. Переключение при сбое идёт в этом порядке.';

  @override
  String get reorderHandle => 'Перетащите, чтобы изменить порядок';

  @override
  String get importScanQrTitle => 'Сканировать QR-код';

  @override
  String get importScanQrHint => 'Наведите камеру на QR-код';

  @override
  String get importPasteTitle => 'Вставить из буфера обмена';

  @override
  String get importPasteHint =>
      'Импортирует скопированную ссылку или конфигурацию';

  @override
  String get importOpenFileHint => 'Файл .conf, .ovpn, .json, .yaml или .txt';

  @override
  String get importSubscriptionTitle => 'Добавить подписку';

  @override
  String get importSubscriptionHint =>
      'Адрес, по которому список серверов обновляется сам';

  @override
  String get importTorHint => 'Сеть Tor, напрямую или через мост';

  @override
  String get importTextLabel => 'Вставьте или введите конфигурацию';

  @override
  String get importClipboardEmpty => 'В буфере обмена нет текста.';

  @override
  String get importFormatsTitle => 'Поддерживаемые форматы';

  @override
  String get importFormatsLinks => 'Ссылки для обмена';

  @override
  String get importFormatsSubscriptions =>
      'Адреса подписок (список ссылок, обычный или base64)';

  @override
  String get importFormatsConfigs =>
      'Конфигурации Xray, sing-box, Clash и SIP008 (JSON или YAML)';

  @override
  String get importFormatsWireGuard => 'Файлы .conf WireGuard и AmneziaWG';

  @override
  String get importFormatsOpenVpn => 'Файлы OpenVPN .ovpn';

  @override
  String get importFormatsTorBridges => 'Строки мостов Tor';

  @override
  String get importRvpnNeedsServer =>
      'Это ключ сервера rVPN (prekey-bundle.json) без адреса сервера. Вместо него отсканируйте QR-код rVPN или вставьте ссылку rvpn:// из rvpn.txt.';

  @override
  String get errRvpnMissing => 'Клиент rVPN (wardkeep-rvpn) не установлен';

  @override
  String get errRvpnHandshake =>
      'Сервер rVPN отклонил рукопожатие: возможно, QR-код устарел (ключи сервера сменились); попросите новый';

  @override
  String get errRvpnUpgrade =>
      'Сервер rVPN не открыл туннель: путь в адресе неверен или мешает прокси';

  @override
  String get errRvpnExited => 'Клиент rVPN неожиданно остановился';

  @override
  String get wnRvpnTcpOnly =>
      'Только TCP: приложения, которым нужен UDP (звонки, некоторые игры), через него не работают. Любой, у кого есть эта ссылка, может пользоваться сервером.';

  @override
  String get flRvpnBundle => 'Ключ сервера (prekey-bundle.json)';

  @override
  String get flFallbackServers => 'Запасные серверы';

  @override
  String get hpRvpnPath =>
      'Секретный путь WebSocket сервера, например /api/v1/ws';

  @override
  String get hpRvpnBundle => 'Содержимое файла prekey-bundle.json сервера';

  @override
  String get hpRvpnAlt =>
      'Другие имена того же сервера; пробуются по порядку, если первое не отвечает';

  @override
  String get errRvpnDesktopTun =>
      'На компьютере rVPN работает в режиме прокси (а на Android — в режиме VPN)';

  @override
  String get wnSshNoHostKey =>
      'Ключ хоста не задан, поэтому принимается любой сервер. Кто-то на пути может выдать себя за ваш сервер и получить пароль и трафик.';

  @override
  String get wnOvpnNoServerCheck =>
      'Конфигурация не проверяет, что сертификат принадлежит серверу. Другой пользователь этого VPN может выдать себя за сервер.';

  @override
  String get wnNoEncryption =>
      'Этот профиль не шифрует. Любой на пути может читать и менять ваш трафик.';

  @override
  String get subInsecureRedirect =>
      'Провайдер перенаправляет эту защищённую ссылку (https) на незащищённую (http), поэтому она отклонена. Попросите у провайдера правильную ссылку.';

  @override
  String get usageTitle => 'Расход данных';

  @override
  String get usageToday => 'Сегодня';

  @override
  String get usageMonth => 'В этом месяце';

  @override
  String get usageTotal => 'Всего';

  @override
  String get usageAllServers => 'Все серверы';

  @override
  String get usageProvider => 'Лимит провайдера';

  @override
  String usageLastDays(int days) {
    return 'Последние $days дн.';
  }

  @override
  String get usageNote =>
      'Считается на этом устройстве, отправленное и полученное вместе.';

  @override
  String limitLeft(String size) {
    return 'Осталось $size';
  }

  @override
  String get limitResetsMidnight => 'сброс в полночь';

  @override
  String limitResetsOn(String date) {
    return 'сброс $date';
  }

  @override
  String get limitReached => 'Лимит исчерпан';

  @override
  String get limitNear => 'Почти исчерпан';

  @override
  String get limitSet => 'Задать лимит данных';

  @override
  String get limitChange => 'Изменить лимит';

  @override
  String get limitRemove => 'Убрать лимит';

  @override
  String get limitAmount => 'Объём';

  @override
  String get limitPerDay => 'В день';

  @override
  String get limitPerMonth => 'В месяц';

  @override
  String get limitWhenReached => 'Когда лимит исчерпан';

  @override
  String get limitStop => 'Не использовать этот сервер';

  @override
  String get limitStopHint =>
      'Если включено автопереключение, подключится другой сервер. Иначе VPN отключится, и трафик больше не будет защищён.';

  @override
  String get limitWarn => 'Только показать';

  @override
  String get limitBadAmount => 'Введите число больше 0';

  @override
  String limitReachedText(String name, String used, String total) {
    return '$name: израсходовано $used из $total. «Всё равно подключиться» снимает лимит до его сброса.';
  }

  @override
  String get limitConnectAnyway => 'Всё равно подключиться';

  @override
  String get limitPaused => 'Лимит снят до сброса';

  @override
  String limitSwitchedToast(String to, String from) {
    return 'Переключено на $to — $from исчерпал лимит данных';
  }

  @override
  String get errDataLimit => 'Этот сервер исчерпал заданный вами лимит данных';
}
