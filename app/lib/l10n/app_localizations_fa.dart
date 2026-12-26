// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appName => 'Wardkeep';

  @override
  String get actionSave => 'ذخیره';

  @override
  String get actionCancel => 'لغو';

  @override
  String get actionDelete => 'حذف';

  @override
  String get actionEdit => 'ویرایش';

  @override
  String get actionReset => 'بازنشانی';

  @override
  String get actionSkip => 'رد شدن';

  @override
  String get actionNext => 'بعدی';

  @override
  String get actionImport => 'وارد کردن';

  @override
  String get actionDownload => 'دانلود';

  @override
  String get actionCopyAll => 'کپی همه';

  @override
  String get actionClear => 'پاک کردن';

  @override
  String get tooltipMore => 'بیشتر';

  @override
  String get tooltipShow => 'نمایش';

  @override
  String get tooltipHide => 'پنهان کردن';

  @override
  String get searchHint => 'جستجو';

  @override
  String get tooltipLogs => 'گزارش‌ها';

  @override
  String get tooltipSettings => 'تنظیمات';

  @override
  String get statusConnected => 'متصل است';

  @override
  String get statusConnecting => 'در حال اتصال…';

  @override
  String get statusDisconnecting => 'در حال قطع اتصال…';

  @override
  String get statusError => 'اتصال ناموفق بود';

  @override
  String get statusNoInternet => 'اینترنت در دسترس نیست';

  @override
  String get statusDisconnected => 'متصل نیست';

  @override
  String get stagePermission => 'در انتظار مجوز VPN';

  @override
  String get stageNetworkCheck => 'بررسی اتصال اینترنت';

  @override
  String get stagePrepare => 'آماده‌سازی پیکربندی';

  @override
  String get stageEngineStart => 'راه‌اندازی موتور';

  @override
  String get stageTunnelUp => 'باز کردن تونل';

  @override
  String get stageHandshake => 'برقراری ارتباط با سرور';

  @override
  String get stageConnected => 'متصل است';

  @override
  String get buttonConnect => 'اتصال';

  @override
  String get buttonDisconnect => 'قطع اتصال';

  @override
  String get buttonCancel => 'لغو';

  @override
  String get locationLabel => 'مکان';

  @override
  String get noServers => 'سروری وجود ندارد';

  @override
  String get noServersHint => 'برای شروع یکی اضافه کنید';

  @override
  String get automatic => 'خودکار';

  @override
  String get automaticHint => 'سریع‌ترین سرور؛ در صورت خرابی عوض می‌شود';

  @override
  String get anyServerInCountry => 'هر سروری در این کشور';

  @override
  String get torNetwork => 'شبکه Tor';

  @override
  String get torHopBridge => 'پل';

  @override
  String get torHopEntry => 'ورودی';

  @override
  String get torHopRelay => 'رله';

  @override
  String get torHopExit => 'خروجی';

  @override
  String get torHopHidden => 'پنهان';

  @override
  String get torHopUnknown => 'نامشخص';

  @override
  String get hopYou => 'شما';

  @override
  String get hopYouNote =>
      'اینجا جای واقعی شماست. ترافیک شما از همین‌جا شروع می‌شود.';

  @override
  String get hopServer => 'سرور';

  @override
  String get hopServerNote =>
      'ترافیک شما رمزگذاری‌شده به این سرور می‌رود و از اینجا خارج می‌شود، پس وب‌سایت‌ها نشانی آن را می‌بینند نه نشانی شما را.';

  @override
  String get hopBridgeNote =>
      'اولین جهش شما. پل از شبکه‌تان پنهان می‌کند که از Tor استفاده می‌کنید. می‌داند شما کیستید، اما نمی‌داند به کجا می‌روید.';

  @override
  String get hopEntryNote =>
      'اولین رله. نشانی شما را می‌داند، اما نمی‌داند چه چیزی را می‌بینید.';

  @override
  String get hopRelayNote =>
      'رلهٔ میانی. نه می‌داند شما کیستید و نه اینکه چه می‌بینید؛ فقط ترافیک را عبور می‌دهد.';

  @override
  String get hopExitNote =>
      'آخرین رله. می‌بیند به کجا می‌روید، اما نمی‌داند شما کیستید، و وب‌سایت‌ها نشانی آن را می‌بینند.';

  @override
  String get hopHiddenNote =>
      'مکان پل را شیوهٔ انتقال آن پنهان کرده، پس روی نقشه نشان داده نمی‌شود.';

  @override
  String get hopTransport => 'شیوهٔ انتقال';

  @override
  String get hopProtocol => 'پروتکل';

  @override
  String get hopAddress => 'نشانی';

  @override
  String get hopLatency => 'تأخیر';

  @override
  String get hopExitAddress => 'نشانی خروج';

  @override
  String get menuNewGroup => 'گروه جدید';

  @override
  String get groupNameHint => 'نام گروه';

  @override
  String get groupCreate => 'ایجاد';

  @override
  String get menuMoveToGroup => 'انتقال به گروه';

  @override
  String get groupMoveTitle => 'انتقال به';

  @override
  String get menuRenameGroup => 'تغییر نام';

  @override
  String get menuDeleteGroup => 'حذف گروه';

  @override
  String get groupDeleteTitle => 'این گروه حذف شود؟';

  @override
  String groupDeleteBody(String name) {
    return 'سرورهای آن حذف نمی‌شوند و به «$name» برمی‌گردند.';
  }

  @override
  String get groupEmptyHint =>
      'هنوز سروری نیست. منوی یک سرور را باز کنید و «انتقال به گروه» را بزنید.';

  @override
  String get menuShareGroupFile => 'ذخیره به‌صورت فایل متنی';

  @override
  String get menuCopyGroupLinks => 'کپی پیوندها';

  @override
  String groupSavedToast(String servers) {
    return 'ذخیره شد: $servers';
  }

  @override
  String groupCopiedToast(String servers) {
    return 'کپی شد: $servers';
  }

  @override
  String get groupNothingToShare =>
      'هیچ‌کدام از این سرورها پیوند اشتراک‌گذاری ندارند.';

  @override
  String groupSkipped(String servers) {
    return 'کنار گذاشته شد، بدون پیوند اشتراک‌گذاری: $servers';
  }

  @override
  String get emptyTitle => 'هنوز پروفایلی نیست';

  @override
  String get emptyHint => 'یک پیکربندی، لینک یا اشتراک وارد کنید.';

  @override
  String get importConfig => 'وارد کردن پیکربندی';

  @override
  String failoverToast(String to, String from) {
    return 'به $to تغییر کرد — $from پاسخ نمی‌داد';
  }

  @override
  String get unknownLocation => 'مکان نامشخص';

  @override
  String errorFailed(String stage, String reason) {
    return '$stage ناموفق بود: $reason';
  }

  @override
  String get errTimeout => 'سرور به‌موقع پاسخ نداد';

  @override
  String get errRefused => 'سرور اتصال را نپذیرفت';

  @override
  String get errReset => 'اتصال توسط شبکه قطع شد';

  @override
  String get errNoRoute => 'از این شبکه نمی‌توان به سرور رسید';

  @override
  String get errNetworkUnreachable => 'شبکه در دسترس نیست';

  @override
  String get errDns => 'نام سرور پیدا نشد';

  @override
  String get errTls => 'گواهی امنیتی سرور پذیرفته نشد';

  @override
  String get errAuth => 'نام کاربری یا گذرواژه پذیرفته نشد';

  @override
  String get errClosed => 'سرور اتصال را بست';

  @override
  String get errCertDate =>
      'گواهی سرور منقضی شده یا هنوز معتبر نیست (تاریخ و ساعت گوشی را هم بررسی کنید)';

  @override
  String get errCertUntrusted => 'گواهی سرور را مرجع معتبری امضا نکرده است';

  @override
  String get errCertName => 'گواهی سرور برای نامی غیر از نام اتصال شماست';

  @override
  String get errTlsKeys =>
      'کلید مشترک (tls-auth یا tls-crypt) با کلید سرور یکی نیست';

  @override
  String get errReality =>
      'سرور دست‌دهی Reality را نپذیرفت (کلید عمومی، short ID و نام سرور را بررسی کنید)';

  @override
  String get errNoHandshake =>
      'سرور به دست‌دهی پاسخ نداد (کلیدها، آدرس و باز بودن پورت UDP را بررسی کنید)';

  @override
  String get errUdpBlocked =>
      'سرور از طریق UDP پاسخ نداد؛ این شبکه ممکن است UDP را مسدود کرده باشد، سرور مبتنی بر TCP را امتحان کنید';

  @override
  String get errPortInUse => 'پورت محلی را برنامه دیگری استفاده می‌کند';

  @override
  String get errTorTimeout =>
      'Tor به‌موقع وصل نشد. ممکن است این شبکه Tor را مسدود کرده باشد؛ از پل (Snowflake یا obfs4) استفاده کنید';

  @override
  String get errTorBridgeTimeout =>
      'Tor به‌موقع وصل نشد. ممکن است پل مسدود یا شلوغ باشد؛ نوع دیگری از پل (Snowflake یا obfs4) را امتحان کنید';

  @override
  String get errTorBadBridge =>
      'خط پل Tor معتبر نیست (باید نوع انتقال، نشانی و اثر انگشت داشته باشد)';

  @override
  String get errTorMeek =>
      'پل‌های meek دیگر پشتیبانی نمی‌شوند؛ در پروفایل Snowflake یا obfs4 را انتخاب کنید';

  @override
  String get errTorMissing => 'این نسخه شامل برنامه Tor نیست';

  @override
  String get errPermission => 'مجوز VPN داده نشد';

  @override
  String get errCoreLost => 'ارتباط با سرویس هسته قطع شد';

  @override
  String get selectLocation => 'انتخاب مکان';

  @override
  String get testSpeedTooltip => 'آزمایش سرعت همه سرورها';

  @override
  String get addServersTooltip => 'افزودن سرور';

  @override
  String get menuImport => 'وارد کردن پیکربندی، لینک یا QR';

  @override
  String get menuNewServer => 'افزودن دستی سرور';

  @override
  String get menuSubscription => 'افزودن اشتراک';

  @override
  String get menuManage => 'مدیریت سرورها و اشتراک‌ها';

  @override
  String get menuSetDefault => 'پیش‌فرض شود';

  @override
  String get badgeDefault => 'پیش‌فرض';

  @override
  String get menuDeleteAll => 'حذف همه سرورها';

  @override
  String get deleteAllTitle => 'همه سرورها حذف شوند؟';

  @override
  String get deleteAllBody =>
      'همه سرورها و اشتراک‌هایی که اضافه کرده‌اید حذف می‌شوند. اتصال Tor داخلی می‌ماند و برنامه به آن برمی‌گردد.';

  @override
  String get menuRestoreTor => 'بازگرداندن Tor پیش‌فرض';

  @override
  String get deletedAllToast => 'همه سرورها حذف شدند';

  @override
  String defaultSetToast(String name) {
    return '$name اکنون پیش‌فرض است';
  }

  @override
  String serversCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سرور',
      one: '$count سرور',
    );
    return '$_temp0';
  }

  @override
  String get otherGroup => 'سایر';

  @override
  String get torGroup => 'Tor';

  @override
  String get noServersYet => 'هنوز سروری نیست';

  @override
  String get importHintShort => 'یک فایل پیکربندی، لینک یا اشتراک وارد کنید.';

  @override
  String get showServers => 'نمایش سرورها';

  @override
  String get hideServers => 'پنهان کردن سرورها';

  @override
  String get menuEditServer => 'ویرایش';

  @override
  String get menuBridgeSettings => 'تنظیمات پل';

  @override
  String get menuShare => 'اشتراک‌گذاری لینک یا QR';

  @override
  String get menuSetCountry => 'تعیین کشور';

  @override
  String get menuCredentials => 'نام کاربری و گذرواژه';

  @override
  String needsSignIn(String address) {
    return '$address · نیاز به ورود';
  }

  @override
  String get countryOfServer => 'کشور این سرور';

  @override
  String get guessFromName => 'تشخیص از روی نام';

  @override
  String get latencyNotTested => 'آزمایش نشده';

  @override
  String get latencyUnreachable => 'در دسترس نیست';

  @override
  String get latencyTimeout => 'زمان‌بر';

  @override
  String latencyMs(int ms) {
    return '$ms میلی‌ثانیه';
  }

  @override
  String get unknownCountry => 'کشور نامشخص';

  @override
  String get addServerTitle => 'افزودن سرور';

  @override
  String get addServerIntro =>
      'پروتکل را انتخاب کنید. لینک یا QR سریع‌تر است: از «وارد کردن» استفاده کنید.';

  @override
  String newServerTitle(String label) {
    return 'سرور $label جدید';
  }

  @override
  String get editServerTitle => 'ویرایش سرور';

  @override
  String get torBridgesTitle => 'پل‌های Tor';

  @override
  String get subscriptionEditNote =>
      'این سرور از یک اشتراک آمده است: با به‌روزرسانی اشتراک، تغییرات شما جایگزین می‌شود.';

  @override
  String get moreOptions => 'گزینه‌های بیشتر';

  @override
  String get countryRow => 'کشور';

  @override
  String get countryAuto => 'از روی نام و نشانی تشخیص داده می‌شود';

  @override
  String get alreadyInList => 'این سرور از قبل در فهرست است';

  @override
  String get choiceDefault => 'پیش‌فرض';

  @override
  String get torBridgesNone => 'هیچ (مستقیم، یا خط‌های زیر)';

  @override
  String get torBridgesSnowflake => 'Snowflake';

  @override
  String get torBridgesObfs4 => 'obfs4 (پل‌های داخلی)';

  @override
  String get listHelper => 'مقدارها را با ویرگول جدا کنید';

  @override
  String get fillPaste => 'چسباندن';

  @override
  String get fillFile => 'فایل';

  @override
  String get fillScanQr => 'اسکن QR';

  @override
  String get openTextFile => 'باز کردن فایل متنی';

  @override
  String couldNotReadFile(String error) {
    return 'خواندن فایل ممکن نشد: $error';
  }

  @override
  String fieldRequired(String label) {
    return '$label *';
  }

  @override
  String formNoEditor(String protocol) {
    return 'ویرایشگری برای $protocol وجود ندارد';
  }

  @override
  String get shareScanHint => 'با Wardkeep اسکن کنید یا لینک را کپی کنید.';

  @override
  String get shareCopy => 'کپی لینک';

  @override
  String get shareCopied => 'لینک کپی شد';

  @override
  String get shareWarning =>
      'شامل گذرواژه یا کلید سرور است. با احتیاط به اشتراک بگذارید.';

  @override
  String shareFailed(String reason) {
    return 'این سرور را نمی‌توان به‌صورت لینک به اشتراک گذاشت: $reason';
  }

  @override
  String get shareTooLong =>
      'برای کد QR بیش از حد طولانی است: لینک را کپی کنید';

  @override
  String get obTitle1 => 'خصوصی و ساده';

  @override
  String get obText1 =>
      'یک صفحه آرام برای VPN، پروکسی و Tor. مکانی انتخاب کنید و «اتصال» را بزنید.';

  @override
  String get obTitle2 => 'سرورهایتان را اضافه کنید';

  @override
  String get obText2 =>
      'لینک، کد QR، فایل پیکربندی یا اشتراک را وارد کنید. یا سرور را دستی اضافه کنید.';

  @override
  String get obTitle3Android => 'اندروید یک بار اجازه می‌پرسد';

  @override
  String get obText3Android =>
      'اندروید اجازه‌ی اتصال VPN را می‌پرسد. برای محافظت، آن را بپذیرید.';

  @override
  String get obTitle3Desktop => 'آماده‌ایم';

  @override
  String get obText3Desktop =>
      'در حالت پروکسی و بدون دسترسی ویژه شروع می‌شود. برای عبور همه ترافیک، حالت VPN را در تنظیمات روشن کنید.';

  @override
  String get obAddFirst => 'افزودن اولین سرور';

  @override
  String get bypassTitle => 'فهرست‌های بدون VPN';

  @override
  String get bypassAddTooltip => 'افزودن فهرست';

  @override
  String get bypassFromClipboard => 'چسباندن از کلیپ‌بورد';

  @override
  String get bypassFromFile => 'باز کردن فایل txt.';

  @override
  String get bypassFromUrl => 'دانلود از یک لینک';

  @override
  String get bypassType => 'تایپ کردن';

  @override
  String get bypassClipboardEmpty => 'کلیپ‌بورد خالی است';

  @override
  String get bypassPickFile => 'باز کردن فهرست (txt.)';

  @override
  String bypassDownloadFailed(String error) {
    return 'دانلود فهرست ممکن نشد: $error';
  }

  @override
  String get bypassIntro =>
      'سایت‌ها و نشانی‌هایی که از VPN رد می‌شوند. هر خط یک مورد: ‎example.com‎، ‎full:www.example.com‎، ‎keyword:bank‎، ‎regexp:…‎، ‎203.0.113.7‎ یا ‎10.0.0.0/8‎. خط‌های شروع‌شونده با # نادیده گرفته می‌شوند.';

  @override
  String get bypassNoLists => 'هنوز فهرستی نیست.';

  @override
  String get bypassTypeList => 'تایپ یک فهرست';

  @override
  String entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مورد',
      one: '$count مورد',
    );
    return '$_temp0';
  }

  @override
  String get bypassOnlyTitle => 'فقط موارد فهرست از VPN استفاده کنند';

  @override
  String get bypassOnlyOn => 'بقیه مستقیم می‌روند.';

  @override
  String get bypassOnlyOff => 'موارد فهرست مستقیم؛ بقیه از VPN.';

  @override
  String get bypassNothing => 'هیچ فهرستی روشن نیست.';

  @override
  String bypassInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مورد در استفاده',
      one: '$count مورد در استفاده',
    );
    return '$_temp0. در اتصال بعدی اعمال می‌شود.';
  }

  @override
  String get bypassHttpLink => 'یک لینک http(s) وارد کنید';

  @override
  String bypassServerAnswered(int code) {
    return 'سرور پاسخ $code داد';
  }

  @override
  String get bypassTooLarge => 'فهرست بزرگ‌تر از ۵ مگابایت است';

  @override
  String get bypassDownloadTitle => 'دانلود فهرست';

  @override
  String get bypassNewList => 'فهرست جدید';

  @override
  String get bypassEditList => 'ویرایش فهرست';

  @override
  String get bypassName => 'نام';

  @override
  String get bypassEntriesLabel => 'موردها، هر خط یکی';

  @override
  String get bypassNoUsable => 'هنوز موردِ قابل‌استفاده‌ای نیست.';

  @override
  String bypassSummary(String entries, String names, String ranges) {
    return '$entries · $names، $ranges.';
  }

  @override
  String bypassNames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نام',
      one: '$count نام',
    );
    return '$_temp0';
  }

  @override
  String bypassRanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نشانی یا محدوده',
      one: '$count نشانی یا محدوده',
    );
    return '$_temp0';
  }

  @override
  String bypassIgnored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خط نادیده گرفته می‌شود:',
      one: '$count خط نادیده گرفته می‌شود:',
    );
    return '$_temp0';
  }

  @override
  String bypassMoreIssues(int count) {
    return '… و $count مورد دیگر';
  }

  @override
  String get bypassReconnect => 'برای استفاده از فهرست جدید دوباره وصل شوید';

  @override
  String get bypassDefaultName => 'فهرست من';

  @override
  String get bypassPastedName => 'فهرست چسبانده‌شده';

  @override
  String get settingsTitle => 'تنظیمات';

  @override
  String get settingsServers => 'سرورها';

  @override
  String get manageServers => 'مدیریت سرورها';

  @override
  String get manageServersHint => 'سرورها و اشتراک‌ها';

  @override
  String get settingsConnection => 'اتصال';

  @override
  String get vpnMode => 'حالت VPN (همه ترافیک)';

  @override
  String get vpnModeHint => 'خاموش: فقط پروکسی، بدون مجوز VPN';

  @override
  String get systemProxy => 'تنظیم پروکسی سیستم';

  @override
  String get systemProxyHint => 'تنظیم پروکسی سیستم هنگام اتصال';

  @override
  String get autoSwitch => 'تغییر خودکار هنگام خرابی';

  @override
  String get autoSwitchHint => 'اگر سروری خراب شد، سرور بعدی امتحان شود';

  @override
  String get bypassLan => 'عبور مستقیم شبکه محلی';

  @override
  String get bypassLanHint =>
      'دستگاه‌های محلی مستقیم در دسترس‌اند (‎192.168.x.x‎، ‎10.x.x.x‎)';

  @override
  String get bypassListsHint =>
      'وب‌سایت‌ها و نشانی‌هایی که از VPN عبور نمی‌کنند';

  @override
  String bypassListsInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مورد در حال استفاده',
      one: '$count مورد در حال استفاده',
    );
    return '$_temp0';
  }

  @override
  String get alwaysOnTitle => 'VPN همیشه روشن و کلید قطع اضطراری';

  @override
  String get alwaysOnHint =>
      'اتصال دوباره هنگام راه‌اندازی و مسدود کردن ترافیک در صورت قطع VPN. در تنظیمات VPN اندروید (چرخ‌دنده کنار Wardkeep) روشن کنید.';

  @override
  String get openVpnSettingsFallback =>
      'تنظیمات ← شبکه ← VPN ← چرخ‌دنده کنار Wardkeep';

  @override
  String get splitTunneling => 'تونل تفکیکی';

  @override
  String splitSummaryOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فقط $count برنامه‌ی انتخاب‌شده از VPN استفاده می‌کنند',
      one: 'فقط $count برنامه‌ی انتخاب‌شده از VPN استفاده می‌کند',
    );
    return '$_temp0';
  }

  @override
  String splitSummaryBypass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count برنامه بدون VPN هستند',
      one: '$count برنامه بدون VPN است',
    );
    return '$_temp0';
  }

  @override
  String get splitSummaryOff => 'همه برنامه‌ها از VPN استفاده می‌کنند';

  @override
  String get remoteDns => 'DNS راه دور';

  @override
  String get remoteDnsHelp =>
      'DNS مورد استفاده در تونل، مثلاً ‎https://1.1.1.1/dns-query‎ یا ‎tls://1.1.1.1‎';

  @override
  String get settingsApp => 'برنامه';

  @override
  String get appearance => 'ظاهر';

  @override
  String get themeDark => 'تیره';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeSystem => 'مطابق سیستم';

  @override
  String get language => 'زبان';

  @override
  String get languageSystem => 'پیش‌فرض سیستم';

  @override
  String get stopOnClose => 'قطع VPN هنگام بستن برنامه';

  @override
  String get splitTitle => 'تونل تفکیکی';

  @override
  String get splitAll => 'همه برنامه‌ها';

  @override
  String get splitOnlySelected => 'فقط انتخاب‌شده‌ها';

  @override
  String get splitBypassSelected => 'بدون VPN برای انتخاب‌شده‌ها';

  @override
  String get splitHelpOffMode => 'همه برنامه‌ها از VPN استفاده می‌کنند.';

  @override
  String get splitHelpOnlyNone =>
      'برنامه‌ای انتخاب نشده: همه از VPN استفاده می‌کنند.';

  @override
  String splitHelpOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فقط $count برنامه از VPN استفاده می‌کنند.',
      one: 'فقط $count برنامه از VPN استفاده می‌کند.',
    );
    return '$_temp0';
  }

  @override
  String splitHelpBypass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count برنامه مستقیم وصل می‌شوند.',
      one: '$count برنامه مستقیم وصل می‌شود.',
    );
    return '$_temp0';
  }

  @override
  String get searchApps => 'جستجوی برنامه‌ها';

  @override
  String get showSystemApps => 'نمایش برنامه‌های سیستمی';

  @override
  String couldNotListApps(String error) {
    return 'فهرست برنامه‌ها ممکن نشد: $error';
  }

  @override
  String get scanTitle => 'اسکن کد QR';

  @override
  String get scanTorch => 'چراغ‌قوه';

  @override
  String scanCameraUnavailable(String code) {
    return 'دوربین در دسترس نیست: $code';
  }

  @override
  String get scanPoint => 'دوربین را روی کد QR پیکربندی بگیرید';

  @override
  String get credTitle => 'ورود';

  @override
  String credNeeds(String name) {
    return '$name به نام کاربری و گذرواژه نیاز دارد.';
  }

  @override
  String get credUsername => 'نام کاربری';

  @override
  String get credPassword => 'گذرواژه';

  @override
  String get logsEmpty => 'هنوز گزارشی ثبت نشده است.';

  @override
  String get profilesTitle => 'مدیریت سرورها';

  @override
  String get addSubscriptionTooltip => 'افزودن اشتراک';

  @override
  String get testLatencyTooltip => 'آزمایش تأخیر';

  @override
  String get profilesEmptyHint =>
      'پروفایلی نیست. برای افزودن، «وارد کردن» را بزنید.';

  @override
  String get profilesDragHint =>
      'برای تغییر ترتیب نگه دارید و بکشید. تعویض خودکار به همین ترتیب است.';

  @override
  String get myProfiles => 'پروفایل‌های من';

  @override
  String subRefreshed(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count پروفایل',
      one: '$count پروفایل',
    );
    return '$name: $_temp0';
  }

  @override
  String get refreshTooltip => 'به‌روزرسانی';

  @override
  String get subDeleteWithProfiles => 'حذف اشتراک و پروفایل‌هایش';

  @override
  String subUsageOf(String used, String total) {
    return '$used از $total';
  }

  @override
  String subUsed(String used) {
    return '$used مصرف شده';
  }

  @override
  String get subExpired => 'منقضی شده';

  @override
  String get subExpiresToday => 'امروز منقضی می‌شود';

  @override
  String subExpiresIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days روز دیگر منقضی می‌شود',
      one: '$days روز دیگر منقضی می‌شود',
    );
    return '$_temp0';
  }

  @override
  String subUpdated(String ago) {
    return 'به‌روزرسانی: $ago';
  }

  @override
  String get agoJustNow => 'همین الان';

  @override
  String agoMinutes(int count) {
    return '$count دقیقه پیش';
  }

  @override
  String agoHours(int count) {
    return '$count ساعت پیش';
  }

  @override
  String agoDays(int count) {
    return '$count روز پیش';
  }

  @override
  String subRefreshFailed(String error) {
    return 'آخرین به‌روزرسانی ناموفق بود: $error';
  }

  @override
  String get importTitle => 'وارد کردن پیکربندی';

  @override
  String get importDescription =>
      'لینک، پیکربندی یا اشتراک را بچسبانید — یا فایلی باز کنید یا کد QR اسکن کنید.';

  @override
  String get importScanQr => 'اسکن QR';

  @override
  String get importOpenFile => 'باز کردن فایل';

  @override
  String get importPaste => 'چسباندن';

  @override
  String get importSubscription => 'اشتراک';

  @override
  String get importTor => 'Tor';

  @override
  String get importAddTor => 'افزودن Tor';

  @override
  String get importTorDirect => 'Tor (مستقیم)';

  @override
  String get importTorSnowflake => 'Tor + پل Snowflake';

  @override
  String get importTorObfs4 => 'Tor + پل‌های obfs4';

  @override
  String importedProfiles(int added, int dupes) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '$added پروفایل وارد شد',
      one: '$added پروفایل وارد شد',
    );
    String _temp1 = intl.Intl.pluralLogic(
      dupes,
      locale: localeName,
      other: '، $dupes مورد از قبل بود',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String importNothing(String reason) {
    return 'چیزی وارد نشد: $reason';
  }

  @override
  String importPartial(int added, int failed) {
    return '$added مورد وارد شد، $failed مورد ناموفق بود';
  }

  @override
  String get subAddTitle => 'افزودن اشتراک';

  @override
  String get subEditTitle => 'ویرایش اشتراک';

  @override
  String get subUrlLabel => 'نشانی اشتراک';

  @override
  String get subUrlHint =>
      'https://provider.example/sub/… یا nordvpn://<token>';

  @override
  String get subNameLabel => 'نام (اختیاری)';

  @override
  String get subNameHelp => 'به‌طور پیش‌فرض عنوان ارائه‌دهنده یا نام میزبان';

  @override
  String get subAuthLabel => 'احراز هویت';

  @override
  String get authNone => 'هیچ';

  @override
  String get authBasic => 'نام کاربری و گذرواژه (Basic)';

  @override
  String get authBearer => 'توکن Bearer';

  @override
  String get authHeader => 'سرآیند سفارشی';

  @override
  String get authQuery => 'توکن در نشانی';

  @override
  String get subUsername => 'نام کاربری';

  @override
  String get subPassword => 'گذرواژه';

  @override
  String get subHeaderName => 'نام سرآیند';

  @override
  String get subHeaderValue => 'مقدار سرآیند';

  @override
  String get subParamName => 'نام پارامتر';

  @override
  String get subToken => 'توکن';

  @override
  String get subDownloadLabel => 'دانلود';

  @override
  String get subDownloadHelp => 'ارائه‌دهنده مسدود است؟ VPN باز هم می‌رسد';

  @override
  String get subViaDirect => 'مستقیم';

  @override
  String get subViaAuto => 'مستقیم، یا با VPN اگر مسدود بود';

  @override
  String get subViaTunnel => 'همیشه از طریق VPN (ابتدا وصل شوید)';

  @override
  String get subErrUrl =>
      'نشانی http(s) اشتراک (یا nordvpn://<توکن دسترسی>) را وارد کنید';

  @override
  String get subErrHeader => 'نام سرآیند را وارد کنید';

  @override
  String get subErrToken => 'توکن را وارد کنید';

  @override
  String get subAddAndDownload => 'افزودن و دانلود';

  @override
  String get subSaveAndRefresh => 'ذخیره و به‌روزرسانی';

  @override
  String subUpdatedToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count پروفایل',
      one: '$count پروفایل',
    );
    return 'اشتراک به‌روز شد: $_temp0';
  }

  @override
  String get flName => 'نام';

  @override
  String get flServer => 'سرور';

  @override
  String get flPort => 'پورت';

  @override
  String get flPassword => 'گذرواژه';

  @override
  String get flUsername => 'نام کاربری';

  @override
  String get flUuid => 'UUID';

  @override
  String get flSecurity => 'امنیت';

  @override
  String get flFlow => 'Flow';

  @override
  String get flCipher => 'رمز';

  @override
  String get flEncryption => 'رمزگذاری';

  @override
  String get flAlterId => 'Alter id';

  @override
  String get flTlsServerName => 'نام سرور TLS (SNI)';

  @override
  String get flTlsFingerprint => 'اثر انگشت TLS';

  @override
  String get flAlpn => 'ALPN';

  @override
  String get flSkipCertCheck => 'رد کردن بررسی گواهی';

  @override
  String get flPinnedCert => 'گواهی پین‌شده (PEM)';

  @override
  String get flRealityPublicKey => 'کلید عمومی Reality';

  @override
  String get flRealityShortId => 'شناسه کوتاه Reality';

  @override
  String get flTransport => 'انتقال';

  @override
  String get flHostHeader => 'سرآیند میزبان';

  @override
  String get flPath => 'مسیر';

  @override
  String get flGrpcService => 'نام سرویس gRPC';

  @override
  String get flPlugin => 'افزونه';

  @override
  String get flPluginOptions => 'گزینه‌های افزونه';

  @override
  String get flObfuscation => 'مخفی‌سازی';

  @override
  String get flObfsPassword => 'گذرواژه مخفی‌سازی';

  @override
  String get flUploadMbps => 'آپلود (مگابیت بر ثانیه)';

  @override
  String get flDownloadMbps => 'دانلود (مگابیت بر ثانیه)';

  @override
  String get flCongestion => 'کنترل ازدحام';

  @override
  String get flUdpRelay => 'حالت رله UDP';

  @override
  String get flUseQuic => 'استفاده از HTTP/3 (QUIC)';

  @override
  String get flTunnelAddress => 'نشانی تونل شما';

  @override
  String get flRoutedNetworks => 'شبکه‌های مسیردهی‌شده';

  @override
  String get flDnsServers => 'سرورهای DNS';

  @override
  String get flMtu => 'MTU';

  @override
  String get flKeepalive => 'Keepalive (ثانیه)';

  @override
  String get flPrivateKey => 'کلید خصوصی';

  @override
  String get flServerPublicKey => 'کلید عمومی سرور';

  @override
  String get flPresharedKey => 'کلید از پیش‌اشتراکی';

  @override
  String get flReservedBytes => 'بایت‌های رزرو';

  @override
  String get flAuthDigest => 'چکیده احراز هویت';

  @override
  String get flCaCert => 'گواهی CA (PEM)';

  @override
  String get flClientCert => 'گواهی کلاینت (PEM)';

  @override
  String get flClientKey => 'کلید کلاینت (PEM)';

  @override
  String get flControlWrap => 'محافظت کانال کنترل';

  @override
  String get flControlWrapKey => 'کلید کانال کنترل';

  @override
  String get flKeyDirection => 'جهت کلید';

  @override
  String get flRemoteCertType => 'نوع گواهی سرور';

  @override
  String get flVerifyServerName => 'بررسی نام سرور';

  @override
  String get flHostKeys => 'کلیدهای میزبان';

  @override
  String get flPrivateKeyPem => 'کلید خصوصی (PEM)';

  @override
  String get flKeyPassphrase => 'عبارت عبور کلید';

  @override
  String get flBridges => 'پل‌ها';

  @override
  String get flBridgeLines => 'خط‌های پل';

  @override
  String get flJc => 'Jc (تعداد بسته‌های زائد)';

  @override
  String get flSignaturePacket => 'I1 (بسته امضا)';

  @override
  String get hpAuthorizedKeys =>
      'قالب authorized_keys؛ خالی یعنی هر کلیدی پذیرفته می‌شود';

  @override
  String get hpDefaultsToServer => 'به‌طور پیش‌فرض نشانی سرور';

  @override
  String get hpTorBridges =>
      'خالی یعنی اتصال مستقیم به Tor، یا استفاده از خط‌های پل زیر';

  @override
  String get hpExampleAddress => 'برای مثال 10.8.0.2/32';

  @override
  String get hpExamplePlugin => 'برای مثال shadow-tls یا v2ray-plugin';

  @override
  String get hpHostOrIp => 'نام میزبان یا نشانی IP';

  @override
  String get hpNeededReality => 'وقتی امنیت روی reality است لازم است';

  @override
  String get hpOnlySelfSigned =>
      'فقط برای سرورهایی با گواهی خودامضا که نمی‌توانید پین کنید';

  @override
  String get hpHysteriaObfs =>
      'salamander برای Hysteria 2؛ گذرواژه‌ی مخفی‌سازی برای Hysteria 1';

  @override
  String get hpTrustCert => 'به‌جای مراجع سیستم، به این گواهی اعتماد کن';

  @override
  String get hpWhichBrowser => 'هندشیک TLS کدام مرورگر تقلید شود';

  @override
  String get hpWarpReserved =>
      'سه عدد، همان‌طور که در پیکربندی‌های WARP آمده است';

  @override
  String get hpOneBridgePerLine =>
      'در هر خط یک پل، مانند torrc ولی بدون «Bridge »';

  @override
  String get exitTitle => 'نمایش نشانی و کشور خروجی';

  @override
  String get exitHint =>
      'نشانی و کشور شما را از Cloudflare (1.1.1.1) / api.country.is می‌پرسد، حتی بدون اتصال.';

  @override
  String exitIpLabel(String ip) {
    return 'IP‎ $ip';
  }

  @override
  String connectedTo(String place) {
    return 'متصل به $place';
  }

  @override
  String formRequired(String label) {
    return '$label الزامی است';
  }

  @override
  String formNotNumber(String label) {
    return '$label باید یک عدد صحیح باشد';
  }

  @override
  String formNotBool(String label) {
    return '$label باید روشن یا خاموش باشد';
  }

  @override
  String formBadChoice(String label, String value, String choices) {
    return '$label: ‎$value‎ جزو $choices نیست';
  }

  @override
  String get formRealityOnlyVless => 'Reality‎ فقط برای VLESS‎ در دسترس است';

  @override
  String formUnknownSecurity(String value) {
    return 'امنیت ناشناخته: ‎$value';
  }

  @override
  String get formReservedBytes =>
      'بایت‌های رزرو باید عددهایی از ۰ تا ۲۵۵ باشند';

  @override
  String get formRealityKeyRequired =>
      'وقتی امنیت روی Reality‎ است، کلید عمومی آن الزامی است';

  @override
  String get importUnsupported =>
      'این پیوند سرور، اشتراک یا پیکربندی‌ای نیست که Wardkeep‎ بتواند بخواند';

  @override
  String importUnsupportedScheme(String scheme) {
    return 'پیوندهایی که با ‎$scheme://‎ شروع می‌شوند پشتیبانی نمی‌شوند';
  }

  @override
  String get importXrayServer =>
      'این پیکربندی سرور Xray‎ است. آن را روی سرور وارد کنید (‎wardkeep-server import xray‎)، نه به‌عنوان نمایه کلاینت';

  @override
  String get subAuthFailed =>
      'اشتراک ورود را نپذیرفت. نام کاربری، گذرواژه یا توکن را بررسی کنید';

  @override
  String subHttp(String status) {
    return 'سرور اشتراک با ‎HTTP $status‎ پاسخ داد';
  }

  @override
  String get subTooLarge => 'اشتراک بزرگ‌تر از ۱۰ مگابایت است';

  @override
  String get subBadUrl => 'این نشانی اشتراک معتبر نیست';

  @override
  String get bypassIssueEmptyExpression => 'عبارت خالی است';

  @override
  String get bypassIssueBadExpression => 'عبارت معتبر نیست';

  @override
  String get bypassIssueBadName => 'نام معتبر نیست';

  @override
  String get bypassIssueGeo =>
      'فهرست‌های جغرافیایی پشتیبانی نمی‌شوند؛ دامنه‌ها یا بازه‌ها را بنویسید';

  @override
  String get bypassIssueBadEntry => 'دامنه، نشانی یا بازه نیست';

  @override
  String bypassIssueTooMany(int limit) {
    return 'بیش از $limit مورد: بقیه نادیده گرفته می‌شود';
  }

  @override
  String get torStarting => 'در حال راه‌اندازی ‎Tor';

  @override
  String torBootstrap(int percent) {
    return 'در حال اتصال به ‎Tor‎ $percent%';
  }

  @override
  String get torCircuit => 'در حال ساختن مسیر ‎Tor';

  @override
  String torRetry(int attempt, int attempts) {
    return 'تلاش دوباره برای ‎Tor‎ ($attempt/$attempts)';
  }

  @override
  String get importNoServer => 'در این متن هیچ سرور معتبری پیدا نشد';

  @override
  String importJsonSyntax(String found, int line, int column) {
    return 'این JSON معتبر نیست: نویسهٔ غیرمنتظرهٔ $found در خط $line، ستون $column.';
  }

  @override
  String importJsonEnd(int line, int column) {
    return 'این JSON معتبر نیست: متن زودتر از حد انتظار تمام می‌شود (خط $line، ستون $column). ممکن است یک کروشه، آکولاد یا نقل‌قول بسته‌کننده کم باشد.';
  }

  @override
  String get importJsonNoServer =>
      'این JSON معتبر است، اما هیچ سرور پروکسی‌ای در آن نیست. از پیکربندی کلاینتی استفاده کنید که خروجی VLESS، VMess، Trojan، Shadowsocks یا مشابه آن داشته باشد.';

  @override
  String importJsonNoServerFound(String found) {
    return 'این JSON معتبر است، اما هیچ سرور پروکسی‌ای در آن نیست (فقط $found دارد). از پیکربندی کلاینتی استفاده کنید که خروجی VLESS، VMess، Trojan، Shadowsocks یا مشابه آن داشته باشد.';
  }

  @override
  String importTooLarge(int limit) {
    return 'برای درون‌ریزی بیش از حد بزرگ است (حداکثر $limit مگابایت).';
  }

  @override
  String get importFileEmpty => 'فایل خالی است.';

  @override
  String get importFileNotText =>
      'این فایل متنی نیست که Wardkeep بتواند بخواند (دودویی به نظر می‌رسد یا کدگذاری ناشناخته دارد). از فایل متنی UTF-8 یا UTF-16 استفاده کنید.';

  @override
  String get importFileNoPermission =>
      'Wardkeep اجازهٔ خواندن این فایل را ندارد.';

  @override
  String get importFileMissing =>
      'فایل پیدا نشد. شاید جابه‌جا یا حذف شده باشد.';

  @override
  String get importDetails => 'جزئیات';

  @override
  String get importJsonNote =>
      'پیکربندی JSON (Xray، sing-box، SIP008) یا فهرستی از آن‌ها نیز، به‌صورت متن یا فایل، پذیرفته می‌شود.';

  @override
  String get ipdbTitle => 'پایگاه‌داده‌ی کشور (آفلاین)';

  @override
  String get ipdbIntro =>
      'یک بار پایگاه‌داده را دانلود کنید تا Wardkeep کشورِ سرور یا نشانی را خودش و بدون پرسیدن از وب‌سایت پیدا کند.';

  @override
  String ipdbSizeNote(String size) {
    return 'حدود $size · داده‌ی رایگان (دامنه‌ی عمومی)';
  }

  @override
  String get ipdbDownload => 'دانلود';

  @override
  String get ipdbContinue => 'ادامه';

  @override
  String get ipdbPause => 'توقف';

  @override
  String get ipdbUpdate => 'به‌روزرسانی';

  @override
  String get ipdbDelete => 'حذف';

  @override
  String get ipdbDeleteTitle => 'پایگاه‌داده حذف شود؟';

  @override
  String get ipdbUse => 'استفاده از پایگاه‌داده';

  @override
  String get ipdbStepV4 => 'IPv4';

  @override
  String get ipdbStepV6 => 'IPv6';

  @override
  String get ipdbStepPrepare => 'آماده‌سازی';

  @override
  String get ipdbPreparing => 'در حال آماده‌سازی…';

  @override
  String get ipdbReady => 'آماده';

  @override
  String ipdbStoppedAt(int percent) {
    return 'در $percent% متوقف شد. «ادامه» از همان‌جا پیش می‌رود.';
  }

  @override
  String ipdbFailed(String reason) {
    return 'دانلود ناموفق بود: $reason';
  }

  @override
  String ipdbReadyLine(String ranges, String size) {
    return '$ranges بازه · $size';
  }

  @override
  String ipdbVersion(String version, String date) {
    return 'نسخه‌ی $version · $date';
  }

  @override
  String ipdbLeft(String time) {
    return '$time مانده';
  }

  @override
  String get ipdbSource =>
      'داده: ثبت‌کنندگان منطقه‌ای اینترنت و اعلان‌های ASN (CC0)، از پروژه‌ی ip-location-db.';

  @override
  String get ipdbSubNone => 'یافتن کشور بدون پرسیدن از وب‌سایت';

  @override
  String ipdbSubReady(String size) {
    return 'روشن · $size';
  }

  @override
  String ipdbSubOff(String size) {
    return 'خاموش · $size';
  }

  @override
  String ipdbSubDownloading(int percent) {
    return 'در حال دانلود $percent%';
  }

  @override
  String ipdbSubStopped(int percent) {
    return 'متوقف در $percent%';
  }

  @override
  String get ipdbErrNetwork => 'اتصال به سرورهای داده برقرار نشد';

  @override
  String get ipdbErrMirrors => 'سرورهای داده فایل درست را نفرستادند';

  @override
  String get bypassCountriesTitle => 'کشورها';

  @override
  String get bypassCountriesNone => 'کشوری انتخاب نشده';

  @override
  String bypassCountriesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String get bypassCountriesIntro =>
      'ترافیک به کشورهای انتخاب‌شده مستقیم به اینترنت می‌رود، نه از طریق VPN. بازه‌های نشانی آن‌ها از پایگاه‌داده آفلاین کشورها می‌آید.';

  @override
  String get bypassCountriesGetDb => 'دریافت پایگاه‌داده کشورها';

  @override
  String get bypassCountriesSearch => 'جستجوی کشورها';

  @override
  String get windowMinimize => 'کوچک‌کردن';

  @override
  String get windowMaximize => 'بزرگ‌کردن';

  @override
  String get windowRestore => 'بازگردانی';

  @override
  String get windowClose => 'بستن';

  @override
  String get windowFullScreen => 'تمام‌صفحه';

  @override
  String get windowExitFullScreen => 'خروج از تمام‌صفحه';

  @override
  String get globeRecenter => 'برگرداندن زمین';

  @override
  String get bypassCountriesZoneIntro =>
      'برای هر کشوری که انتخاب می‌کنید بازه‌های نشانی‌اش دانلود می‌شود (چند کیلوبایت). پایگاه‌داده کامل آفلاین دقیق‌تر است و به دانلود نیاز ندارد.';

  @override
  String get bypassCountriesDownloading => 'در حال دانلود…';

  @override
  String get bypassCountriesFailed => 'دانلود نشد. برای تلاش دوباره بزنید.';

  @override
  String get bypassCountriesYourServer =>
      'سرور انتخاب‌شده شما اینجاست: ترافیک آن هم از VPN رد نمی‌شود.';

  @override
  String get ipv6Title => 'IPv6';

  @override
  String get ipv6Hint =>
      'خاموش: فقط IPv4 استفاده می‌شود؛ اتصال‌های IPv6 رد می‌شوند و بیرون از VPN نمی‌روند.';

  @override
  String get mtuTitle => 'MTU';

  @override
  String get mtuAuto => 'پیش‌فرض';

  @override
  String get mtuHelp =>
      'اندازهٔ بسته‌های تونل (فقط حالت VPN). اگر در شبکهٔ موبایل بعضی سایت‌ها گیر می‌کنند، ۱۲۸۰ تا ۱۴۲۰ را امتحان کنید. خالی یعنی پیش‌فرض.';

  @override
  String mtuInvalid(int min, int max) {
    return 'عددی از $min تا $max وارد کنید.';
  }

  @override
  String get trayOpen => 'باز کردن Wardkeep';

  @override
  String get trayQuit => 'خروج';

  @override
  String get traySwitchServer => 'تغییر سرور';

  @override
  String get keepInTray => 'ادامهٔ اجرا در سینی سیستم';

  @override
  String get keepInTrayHint =>
      'بستن پنجره فقط آن را پنهان می‌کند. برای پایان دادن به برنامه و VPN از «خروج» در منوی سینی استفاده کنید.';

  @override
  String usageUsed(String size) {
    return '$size مصرف شده';
  }

  @override
  String get menuResetUsage => 'صفر کردن مصرف داده';

  @override
  String get dnsPickerHelp =>
      'نام وب‌سایت‌ها از طریق VPN و توسط حل‌کننده‌ای که انتخاب می‌کنید جست‌وجو می‌شوند. DNSCrypt همچنین ثابت می‌کند که پاسخ از همان حل‌کننده آمده است.';

  @override
  String get dnsDefault => 'پیش‌فرض';

  @override
  String get dnsSectionDnscrypt => 'DNSCrypt · DNSSEC، بدون لاگ، بدون فیلتر';

  @override
  String get dnsCustom => 'سفارشی';

  @override
  String get dnsCustomLabel => 'نشانی یا DNS stamp';

  @override
  String get dnsAnonymized => 'DNSCrypt ناشناس';

  @override
  String get dnsAnonymizedHint =>
      'پرس‌وجوها از یک رله می‌گذرند، پس حل‌کننده هرگز مبدأ آن‌ها را نمی‌بیند';

  @override
  String get dnsAnonymizedNeedsDnscrypt =>
      'برای استفاده از این گزینه یک حل‌کننده DNSCrypt انتخاب کنید';

  @override
  String get dnsRelay => 'رله';

  @override
  String get dnsRelayChoose => 'یک رله انتخاب کنید';

  @override
  String get dnsRelayAutomatic => 'خودکار (اپراتور دیگر)';

  @override
  String get dnsErrAddress =>
      'نشانی‌ای که با https://‎ یا tls://‎ یا tcp://‎ یا udp://‎ شروع می‌شود، یا یک stamp از نوع sdns://‎ وارد کنید';

  @override
  String get dnsErrDamaged =>
      'این stamp خراب یا ناقص است. دوباره آن را کپی کنید.';

  @override
  String get dnsErrUnsupported => 'این نوع stamp پشتیبانی نمی‌شود';

  @override
  String get dnsErrRelayStamp =>
      'این stamp مربوط به یک رله است، نه یک حل‌کننده';

  @override
  String dnsLine(String resolver) {
    return 'DNS: $resolver';
  }

  @override
  String get dnsLimits =>
      'این گزینه از نام‌هایی که جست‌وجو می‌کنید محافظت می‌کند. اینکه پس از آن به کدام سایت‌ها وصل می‌شوید را پنهان نمی‌کند.';

  @override
  String get dnsAnonymizedShort => 'ناشناس';

  @override
  String get flAuthKey => 'کلید احراز هویت';

  @override
  String get flControlServer => 'سرور کنترل';

  @override
  String get flDeviceName => 'نام دستگاه';

  @override
  String get flExitDevice => 'دستگاه خروجی';

  @override
  String get flUseSubnets => 'استفاده از زیرشبکه‌های دستگاه‌های دیگر';

  @override
  String get flTempDevice => 'دستگاه موقت';

  @override
  String get hpAuthKey =>
      'کلید از پیش مجاز از صفحهٔ مدیریت Tailscale، یا ساخته‌شده با headscale preauthkeys create';

  @override
  String get hpControlServer =>
      'خالی یعنی Tailscale؛ برای Headscale نشانی آن، مثلاً https://hs.example.com';

  @override
  String get hpDeviceName =>
      'نامی که این دستگاه در شبکه دارد؛ خالی یعنی نام خود دستگاه';

  @override
  String get hpExitDevice =>
      'نام یا نشانی دستگاهی که اتصال اینترنتش استفاده شود؛ خالی یعنی فقط دسترسی به دستگاه‌های خودتان';

  @override
  String get hpTempDevice => 'هنگام آفلاین شدن از شبکه حذف می‌شود';

  @override
  String get devicesTitle => 'دستگاه‌های من';

  @override
  String get devicesNotConnected =>
      'برای دیدن دستگاه‌هایتان به یک نمایهٔ Tailscale یا Headscale وصل شوید.';

  @override
  String get devicesJoining => 'در حال پیوستن به شبکه…';

  @override
  String get devicesLoginNeeded =>
      'شبکه کلید این دستگاه را نپذیرفت. کلید تازه بسازید و نمایه را ویرایش کنید.';

  @override
  String get devicesEmpty => 'هنوز دستگاه دیگری در این شبکه نیست.';

  @override
  String get devicesThisDevice => 'این دستگاه';

  @override
  String get deviceOnline => 'آنلاین';

  @override
  String get deviceOffline => 'آفلاین';

  @override
  String deviceLastSeen(String when) {
    return 'آخرین بازدید $when';
  }

  @override
  String get deviceUseAsExit => 'استفاده به‌عنوان خروجی';

  @override
  String get deviceStopExit => 'توقف استفاده به‌عنوان خروجی';

  @override
  String get deviceIsExit => 'خروجی در حال استفاده';

  @override
  String get devicesExitHint =>
      'یکی از دستگاه‌هایتان را خروجی کنید: تمام ترافیک شما از اتصال آن بیرون می‌رود.';

  @override
  String get deviceCopyName => 'کپی نام';

  @override
  String get deviceCopyAddress => 'کپی نشانی';

  @override
  String get deviceCopied => 'کپی شد';

  @override
  String get errMeshExit =>
      'اکنون نمی‌توان از آن دستگاه به‌عنوان خروجی استفاده کرد. باید آنلاین باشد و اتصالش را ارائه کند.';

  @override
  String get wnTlsInsecure =>
      'گواهی سرور بررسی نمی‌شود. هر کسی در مسیر می‌تواند ترافیک شما را بخواند یا تغییر دهد.';

  @override
  String get wnNoTls =>
      'ترافیک داخل TLS قرار نگرفته است. شناسایی آن آسان است و ممکن است در مسیر خوانده شود.';

  @override
  String get wnVmessLegacy =>
      'VMess پروتکلی قدیمی است و به‌آسانی شناسایی می‌شود. VLESS با Reality انتخاب بهتری است.';

  @override
  String get wnSsPlain =>
      'بدون افزونه‌ای مانند shadow-tls، ترافیک شبیه بایت‌های تصادفی دیده می‌شود و برخی شبکه‌ها این الگو را مسدود می‌کنند.';

  @override
  String get wnHysteria1 =>
      'Hysteria 1 منسوخ شده است. اگر سرور پشتیبانی می‌کند از Hysteria 2 استفاده کنید.';

  @override
  String get wnDpiVisible =>
      'این پروتکل به‌آسانی شناسایی می‌شود و در شبکه‌های سخت‌گیر اغلب مسدود است.';

  @override
  String get wnSshVisible => 'تونل‌های SSH به‌آسانی شناسایی می‌شوند.';

  @override
  String get wnDnsttSlow =>
      'کند (معمولاً خیلی کمتر از ۱ مگابیت بر ثانیه) و فقط TCP. تعداد زیادی پرس‌وجوی DNS می‌فرستد که شبکه می‌تواند ببیند. فقط وقتی چیز دیگری کار نمی‌کند از آن استفاده کنید.';

  @override
  String get wnDnsttOpen =>
      'بدون نام کاربری و گذرواژه: هر کسی که این پیوند را دارد می‌تواند از سرور استفاده کند.';

  @override
  String get wnMuxLossy =>
      'چندگانه‌سازی چند اتصال را روی یک اتصال می‌گذارد. یک خط بد می‌تواند همه را کند کند.';

  @override
  String get wnFragmentSide =>
      'تکه‌تکه کردن دست‌دهی در برابر برخی فیلترها کمک می‌کند، ممکن است روی برخی شبکه‌ها خراب شود و تأخیر اضافه می‌کند.';

  @override
  String get wnEchServer =>
      'به سروری نیاز دارد که ECH را پشتیبانی کند، وگرنه اتصال برقرار نمی‌شود.';

  @override
  String get wnWgChain =>
      'WireGuard درون یک پروکسی: اگر پروکسی کند باشد، تونل می‌تواند گیر کند. پروکسی باید UDP را عبور دهد.';

  @override
  String get wnSubUnsigned =>
      'این فهرست امضا نشده است، پس تغییر آن قابل تشخیص نیست.';

  @override
  String get choiceOff => 'خاموش';

  @override
  String get flMultiplexing => 'چندگانه‌سازی';

  @override
  String get flMuxPadding => 'پدینگ چندگانه‌سازی';

  @override
  String get flMuxMaxConnections => 'بیشترین اتصال';

  @override
  String get flMuxMinStreams => 'کمترین جریان در هر اتصال';

  @override
  String get flMuxMaxStreams => 'بیشترین جریان در هر اتصال';

  @override
  String get hpMultiplexing =>
      'چند اتصال روی یک اتصال؛ سرور باید اجازه دهد. با flow در VLESS کار نمی‌کند';

  @override
  String get hpMuxMaxStreams => 'به‌جای دو مورد بالا';

  @override
  String get flTlsFragment => 'تکه‌تکه کردن دست‌دهی TLS';

  @override
  String get flTlsRecordFragment => 'تکه‌تکه کردن رکوردهای TLS';

  @override
  String get flEch => 'Client Hello رمزگذاری‌شده (ECH)';

  @override
  String get flEchConfig => 'پیکربندی ECH (PEM)';

  @override
  String get flEchQueryName => 'نام جست‌وجوی ECH';

  @override
  String get hpTlsFragment =>
      'اولین بسته را تقسیم می‌کند تا فیلتر نتواند نام سرور را بخواند';

  @override
  String get hpTlsRecordFragment => 'به‌جای بسته‌ها، رکوردها را تقسیم می‌کند';

  @override
  String get hpEch =>
      'نام سرور را پنهان می‌کند؛ به سروری نیاز دارد که پشتیبانی کند';

  @override
  String get hpEchConfig => 'اگر خالی باشد از DNS جست‌وجو می‌شود';

  @override
  String get hpEchQueryName => 'پیش‌فرض نام سرور است';

  @override
  String get flWgVia => 'از طریق یک پروکسی (پیوند اشتراک)';

  @override
  String get hpWgVia =>
      'WireGuard را درون این پروکسی می‌برد، برای شبکه‌هایی که UDP را می‌بندند. پروکسی باید UDP را عبور دهد';

  @override
  String get subSigned => 'امضاشده';

  @override
  String get subKeyLabel => 'کلید امضا (اختیاری)';

  @override
  String get subKeyHelp =>
      'کلید عمومی ارائه‌دهنده. پاسخی که امضای معتبر با این کلید نداشته باشد رد می‌شود';

  @override
  String get subBackupLabel => 'نشانی‌های پشتیبان (اختیاری)';

  @override
  String get subBackupHelp =>
      'در هر خط یکی. اگر نشانی اول در دسترس نبود، به ترتیب امتحان می‌شوند';

  @override
  String get subErrKey => 'کلید امضا یک کلید عمومی معتبر نیست';

  @override
  String get subUnsigned =>
      'اشتراک امضا نشده، ولی کلید امضا تنظیم شده است؛ بنابراین رد شد';

  @override
  String get subBadSignature =>
      'امضای اشتراک نادرست است: ممکن است در مسیر تغییر کرده باشد، یا کلید قدیمی است';

  @override
  String get subStale =>
      'این پاسخ از آخرین پاسخ پذیرفته‌شده قدیمی‌تر است، پس رد شد. اگر ارائه‌دهنده نسخه پشتیبان قدیمی را بازگردانده، اشتراک را ویرایش و دوباره ذخیره کنید.';

  @override
  String get flTunnelDomain => 'دامنهٔ تونل';

  @override
  String get flServerKey => 'کلید سرور';

  @override
  String get flResolvers => 'حل‌کننده‌های DNS';

  @override
  String get hpTunnelDomain =>
      'ناحیه‌ای که به سرور تونل واگذار کرده‌اید، مثل t.example.com';

  @override
  String get hpServerKey => '۶۴ رقم هگزادسیمال؛ سرور آن را چاپ می‌کند';

  @override
  String get hpResolvers =>
      'به ترتیب امتحان می‌شوند: udp://IP:port، tls://host:port یا https://host/path';

  @override
  String get hpTunnelLogin =>
      'ورود به بالادست SOCKS5 سرور؛ اگر ندارد خالی بگذارید';

  @override
  String get scanFind => 'یافتن حل‌کننده‌های کارا';

  @override
  String get scanBusy => 'در حال آزمودن حل‌کننده‌ها…';

  @override
  String scanFound(int count) {
    return 'حل‌کننده‌های کارای پیداشده: $count';
  }

  @override
  String get scanNone =>
      'هیچ حل‌کننده‌ای کار نکرد. دامنه و کلید را بررسی کنید و ببینید سرور در حال اجراست.';

  @override
  String get scanConnected =>
      'ابتدا قطع کنید: بررسی باید مستقیماً از شبکه استفاده کند، نه از طریق VPN.';

  @override
  String get scanNeedsFields => 'ابتدا دامنهٔ تونل و کلید سرور را وارد کنید.';

  @override
  String get settingsLogging => 'گزارش‌ها و خطاها';

  @override
  String get debugLogging => 'گزارش اشکال‌زدایی';

  @override
  String get debugLoggingOff => 'خاموش';

  @override
  String debugLoggingUntil(String level, String time) {
    return '$level تا $time';
  }

  @override
  String debugLoggingCore(String level, String mode) {
    return 'سطح گزارش هسته: $level (نسخهٔ $mode)';
  }

  @override
  String get debugLoggingWarning =>
      'گزارش اشکال‌زدایی اتصال‌ها را کند می‌کند، باتری بیشتری مصرف می‌کند و جزئیات بیشتری در گزارش نگه می‌دارد. پس از ۲۴ ساعت خودش خاموش می‌شود.';

  @override
  String get logLevelInfo => 'اطلاعات';

  @override
  String get logLevelDebug => 'اشکال‌زدایی';

  @override
  String get logLevelTrace => 'ردیابی (همه چیز)';

  @override
  String get notifyErrors => 'خطاها را به من بگو';

  @override
  String get notifyErrorsHint =>
      'وقتی چیزی خراب شود که برنامه نتوانست درستش کند: اعلان قرمز در برنامه، و اعلان سیستم وقتی برنامه در پس‌زمینه است';

  @override
  String get logsView => 'دیدن گزارش‌ها';

  @override
  String get logsExport => 'ذخیره به صورت JSON Lines';

  @override
  String get logsSaved => 'گزارش ذخیره شد';

  @override
  String get logsLevel => 'سطح';

  @override
  String get logsLevelAll => 'همهٔ سطح‌ها';

  @override
  String logsConnection(String conn) {
    return 'اتصال $conn';
  }

  @override
  String get logsNoMatch => 'هیچ گزارشی با این فیلتر جور نیست.';

  @override
  String logsDropped(int count, int max) {
    return '$count گزارش قدیمی‌تر نشان داده نمی‌شود: این صفحه فقط $max گزارش آخر sing-box و Tor را نگه می‌دارد. مراحل اتصال، هشدارها و خطاها بیشتر نگه داشته می‌شوند.';
  }

  @override
  String get errTorExited =>
      'Tor به‌طور غیرمنتظره متوقف شد. دوباره وصل شوید؛ اگر تکرار شد، گزارش‌ها را ببینید.';

  @override
  String get errDnsttExited =>
      'تونل DNS به‌طور غیرمنتظره متوقف شد. دوباره وصل شوید؛ اگر تکرار شد، گزارش‌ها را ببینید.';

  @override
  String get errEngineFatal =>
      'موتور اتصال با خطا متوقف شد. دوباره وصل شوید؛ اگر تکرار شد، گزارش‌ها را ببینید.';

  @override
  String get errPanic =>
      'در درون Wardkeep مشکلی پیش آمد و اتصال متوقف شد. جزئیات در گزارش‌هاست.';

  @override
  String get errTorStreamFailed =>
      'Tor نتوانست از طریق شبکهٔ Tor به آن سایت وصل شود.';

  @override
  String aboutVersion(String version) {
    return 'نسخه $version';
  }

  @override
  String get aboutLicense => 'مجوز MIT';

  @override
  String get privacyTitle => 'سیاست حریم خصوصی';

  @override
  String get privacyIntro =>
      'Wardkeep حساب کاربری، تبلیغ، آمارگیری و گزارش خرابی ندارد. توسعه‌دهندگان آن هیچ سروری ندارند که برنامه به آن گزارش بدهد، پس داده‌های شما هرگز به ما نمی‌رسد.';

  @override
  String get privacyDeviceTitle => 'آنچه روی دستگاه شما می‌ماند';

  @override
  String get privacyDevice =>
      'سرورهای شما (با رمزها و کلیدهایشان)، اشتراک‌ها، تنظیمات و شمارنده‌های ترافیک در فضای خصوصی برنامه روی همین دستگاه نگه داشته می‌شوند. فقط وقتی خودتان آن‌ها را خروجی بگیرید یا هم‌رسانی کنید از دستگاه خارج می‌شوند.';

  @override
  String get privacyLogsTitle => 'گزارش‌ها';

  @override
  String get privacyLogs =>
      'گزارش‌ها فقط روی همین دستگاه نگه داشته می‌شوند. هرگز سایت‌هایی که باز می‌کنید، نشانی‌های IP، نام میزبان‌ها یا نام برنامه‌ها در آن‌ها نیست: این‌ها پیش از نوشتن هر رکورد حذف می‌شوند. کپی، ذخیره یا هم‌رسانی آن‌ها با خودتان است.';

  @override
  String get privacyAutoTitle => 'آنچه برنامه خودش با آن تماس می‌گیرد';

  @override
  String get privacyAutoCheck =>
      'پیش از اتصال: بررسی کوتاهی که اینترنت کار می‌کند (سرورهای DNS عمومی Cloudflare، Google، Quad9 و OpenDNS، و جست‌وجوی نام microsoft.com و apple.com).';

  @override
  String get privacyAutoProbe =>
      'پس از اتصال: یک درخواست آزمایشی به Google (gstatic.com) از راه VPN، برای اطمینان از کار کردن سرور.';

  @override
  String get privacyAutoExit =>
      '«نمایش نشانی و کشور خروجی» (روشن است مگر خاموشش کنید): Cloudflare (1.1.1.1) یا api.country.is، که نشانی اتصال شما را می‌بینند: وقتی وصل نیستید نشانی خودتان، وقتی وصلید نشانی سرور.';

  @override
  String get privacyAutoDns =>
      'DNS: نام‌ها را سرور DNS انتخابی شما ترجمه می‌کند (به‌طور پیش‌فرض Cloudflare).';

  @override
  String get privacyAskTitle => 'فقط وقتی خودتان بخواهید';

  @override
  String get privacyAskSubs =>
      'اشتراک‌هایی که اضافه می‌کنید، که از نشانی خودشان به‌روز می‌شوند (به‌طور پیش‌فرض روزی یک بار).';

  @override
  String get privacyAskIpdb =>
      'پایگاه داده آفلاین کشورها (از jsDelivr یا unpkg) و فهرست نشانی‌های کشورهایی که از VPN عبور نمی‌دهید (از ipdeny.com یا jsDelivr).';

  @override
  String get privacyAskNord =>
      'فهرست سرورهای NordVPN، اگر حساب NordVPN اضافه کنید.';

  @override
  String get privacyAskTor =>
      'فهرست و رله‌های Tor، وقتی از Tor استفاده می‌کنید.';

  @override
  String get privacyServersTitle => 'سرورهای VPN شما';

  @override
  String get privacyServers =>
      'ترافیک شما از سرورهایی که اضافه می‌کنید می‌گذرد و برنامه برای آزمودن و استفاده با آن‌ها تماس می‌گیرد. گردانندگان آن‌ها مانند هر ارائه‌دهنده VPN می‌توانند ترافیک شما را ببینند؛ سیاست حریم خصوصی خودشان برقرار است، نه این یکی.';

  @override
  String get privacyPermsTitle => 'مجوزها (اندروید)';

  @override
  String get privacyPermVpn => 'VPN: برای عبور دادن ترافیک شما.';

  @override
  String get privacyPermNotify => 'اعلان‌ها: برای نمایش اتصال و خطاها.';

  @override
  String get privacyPermCamera =>
      'دوربین: فقط هنگام اسکن کد QR. تصویر هرگز از دستگاه خارج نمی‌شود و از هیچ سرویس Google استفاده نمی‌شود.';

  @override
  String get privacyPermApps =>
      'فهرست برنامه‌های نصب‌شده: فقط برای انتخاب برنامه‌ها در تونل‌زنی جداگانه.';

  @override
  String get privacyChangesTitle => 'تغییرات و تماس';

  @override
  String get privacyChanges =>
      'Wardkeep متن‌باز (MIT) است، پس همه این‌ها را می‌توان در کد آن بررسی کرد. اگر این سیاست تغییر کند، نسخه تازه با به‌روزرسانی برنامه می‌آید. پرسش‌ها: در github.com/NoobforAl/wardkeep یک issue باز کنید.';

  @override
  String privacyUpdated(String date) {
    return 'آخرین به‌روزرسانی: $date';
  }

  @override
  String get settingsNetwork => 'شبکه';

  @override
  String get settingsRouting => 'مسیریابی';

  @override
  String get settingsPrivacy => 'حریم خصوصی';

  @override
  String get menuSelect => 'انتخاب';

  @override
  String selectedCount(int count) {
    return '$count مورد انتخاب شد';
  }

  @override
  String get selectAll => 'انتخاب همه';

  @override
  String get bulkDeleteTitle => 'سرورهای انتخاب‌شده حذف شوند؟';

  @override
  String bulkDeleteBody(String servers) {
    return '$servers از این دستگاه حذف می‌شود. سروری که از اشتراک آمده باشد، دفعهٔ بعد که اشتراک به‌روز شود دوباره برمی‌گردد.';
  }

  @override
  String bulkDeletedToast(String servers) {
    return '$servers حذف شد';
  }

  @override
  String bulkMovedToast(String servers, String group) {
    return '$servers به $group منتقل شد';
  }

  @override
  String get profilesHintActions =>
      'برای انتخاب سرور بزنید، برای منوی آن نگه دارید و برای تغییر ترتیب دستگیره را بکشید. جابه‌جایی خودکار طبق همین ترتیب است.';

  @override
  String get reorderHandle => 'برای تغییر ترتیب بکشید';

  @override
  String get importScanQrTitle => 'اسکن کد QR';

  @override
  String get importScanQrHint => 'دوربین را روی یک کد QR بگیرید';

  @override
  String get importPasteTitle => 'چسباندن از کلیپ‌بورد';

  @override
  String get importPasteHint => 'لینک یا پیکربندی کپی‌شده را وارد می‌کند';

  @override
  String get importOpenFileHint =>
      'یک فایل ‎.conf، ‎.ovpn، ‎.json، ‎.yaml یا ‎.txt';

  @override
  String get importSubscriptionTitle => 'افزودن اشتراک';

  @override
  String get importSubscriptionHint =>
      'نشانی‌ای که فهرست سرورها را به‌روز نگه می‌دارد';

  @override
  String get importTorHint => 'شبکه Tor، مستقیم یا از راه پل';

  @override
  String get importTextLabel => 'پیکربندی را بچسبانید یا بنویسید';

  @override
  String get importClipboardEmpty => 'کلیپ‌بورد متنی ندارد.';

  @override
  String get importFormatsTitle => 'قالب‌های پشتیبانی‌شده';

  @override
  String get importFormatsLinks => 'لینک‌های اشتراک‌گذاری';

  @override
  String get importFormatsSubscriptions =>
      'نشانی‌های اشتراک (فهرستی از لینک‌ها، ساده یا base64)';

  @override
  String get importFormatsConfigs =>
      'پیکربندی‌های Xray، sing-box، Clash و SIP008 (JSON یا YAML)';

  @override
  String get importFormatsWireGuard => 'فایل‌های ‎.conf وایرگارد و AmneziaWG';

  @override
  String get importFormatsOpenVpn => 'فایل‌های ‎.ovpn اوپن‌وی‌پی‌ان';

  @override
  String get importFormatsTorBridges => 'خطوط پل Tor';

  @override
  String get importRvpnNeedsServer =>
      'این کلید سرور rVPN (prekey-bundle.json) است و نشانی سرور را ندارد. به‌جای آن کد QR مربوط به rVPN را اسکن کنید یا لینک rvpn:// را از rvpn.txt بچسبانید.';

  @override
  String get errRvpnMissing => 'برنامه rVPN (wardkeep-rvpn) نصب نیست';

  @override
  String get errRvpnHandshake =>
      'سرور rVPN دست‌دهی را رد کرد: شاید کد QR قدیمی باشد (سرور عوض شده است)؛ کد تازه بخواهید';

  @override
  String get errRvpnUpgrade =>
      'سرور rVPN تونل را باز نکرد: مسیر نشانی اشتباه است یا یک پراکسی سر راه است';

  @override
  String get errRvpnExited => 'برنامه rVPN به‌طور غیرمنتظره متوقف شد';

  @override
  String get wnRvpnTcpOnly =>
      'فقط TCP: برنامه‌هایی که به UDP نیاز دارند (تماس‌ها، برخی بازی‌ها) از راه آن کار نمی‌کنند. هر کسی این لینک را داشته باشد می‌تواند از سرور استفاده کند.';

  @override
  String get flRvpnBundle => 'کلید سرور (prekey-bundle.json)';

  @override
  String get flFallbackServers => 'سرورهای جایگزین';

  @override
  String get hpRvpnPath => 'مسیر مخفی WebSocket سرور، مانند /api/v1/ws';

  @override
  String get hpRvpnBundle => 'محتوای فایل prekey-bundle.json سرور';

  @override
  String get hpRvpnAlt =>
      'نام‌های دیگر همین سرور، که وقتی اولی پاسخ ندهد به ترتیب امتحان می‌شوند';

  @override
  String get errRvpnDesktopTun =>
      'rVPN روی رایانه در حالت پراکسی کار می‌کند (و روی اندروید در حالت VPN)';

  @override
  String get wnSshNoHostKey =>
      'کلید میزبان تنظیم نشده است، پس هر سروری پذیرفته می‌شود. کسی در مسیر می‌تواند خود را جای سرور شما بزند و رمز و ترافیک شما را بگیرد.';

  @override
  String get wnOvpnNoServerCheck =>
      'این پیکربندی بررسی نمی‌کند که گواهی متعلق به سرور باشد. کاربر دیگری از همین VPN می‌تواند خود را جای سرور بزند.';

  @override
  String get wnNoEncryption =>
      'این پروفایل رمزنگاری نمی‌کند. هر کسی در مسیر می‌تواند ترافیک شما را بخواند و تغییر دهد.';

  @override
  String get subInsecureRedirect =>
      'ارائه‌دهنده این پیوند امن (https) را به پیوندی ناامن (http) هدایت می‌کند، پس رد شد. پیوند درست را از ارائه‌دهنده بخواهید.';

  @override
  String get usageTitle => 'مصرف داده';

  @override
  String get usageToday => 'امروز';

  @override
  String get usageMonth => 'این ماه';

  @override
  String get usageTotal => 'در مجموع';

  @override
  String get usageAllServers => 'همهٔ سرورها';

  @override
  String get usageProvider => 'سهمیهٔ ارائه‌دهنده';

  @override
  String usageLastDays(int days) {
    return '$days روز گذشته';
  }

  @override
  String get usageNote => 'در همین دستگاه شمرده می‌شود؛ ارسال و دریافت با هم.';

  @override
  String limitLeft(String size) {
    return '$size باقی مانده';
  }

  @override
  String get limitResetsMidnight => 'نیمه‌شب از نو';

  @override
  String limitResetsOn(String date) {
    return '$date از نو';
  }

  @override
  String get limitReached => 'به سقف رسید';

  @override
  String get limitNear => 'رو به اتمام';

  @override
  String get limitSet => 'تعیین سقف مصرف';

  @override
  String get limitChange => 'تغییر سقف';

  @override
  String get limitRemove => 'حذف سقف';

  @override
  String get limitAmount => 'مقدار';

  @override
  String get limitPerDay => 'در روز';

  @override
  String get limitPerMonth => 'در ماه';

  @override
  String get limitWhenReached => 'وقتی به سقف رسید';

  @override
  String get limitStop => 'توقف استفاده از این سرور';

  @override
  String get limitStopHint =>
      'اگر تعویض خودکار روشن باشد، سرور دیگری جایگزین می‌شود. وگرنه VPN قطع می‌شود و ترافیک شما دیگر محافظت نمی‌شود.';

  @override
  String get limitWarn => 'فقط نمایش بده';

  @override
  String get limitBadAmount => 'مقداری بیشتر از ۰ وارد کنید';

  @override
  String limitReachedText(String name, String used, String total) {
    return '$name مقدار $used از $total را مصرف کرده است. «به هر حال وصل شو» سقف را تا شروع دورهٔ بعد برمی‌دارد.';
  }

  @override
  String get limitConnectAnyway => 'به هر حال وصل شو';

  @override
  String get limitPaused => 'سقف تا شروع دورهٔ بعد خاموش است';

  @override
  String limitSwitchedToast(String to, String from) {
    return 'به $to تغییر کرد — $from به سقف مصرف رسید';
  }

  @override
  String get errDataLimit =>
      'این سرور به سقف مصرفی که تعیین کرده‌اید رسیده است';
}
