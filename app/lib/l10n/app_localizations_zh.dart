// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Wardkeep';

  @override
  String get actionSave => '保存';

  @override
  String get actionCancel => '取消';

  @override
  String get actionDelete => '删除';

  @override
  String get actionEdit => '编辑';

  @override
  String get actionReset => '重置';

  @override
  String get actionSkip => '跳过';

  @override
  String get actionNext => '下一步';

  @override
  String get actionImport => '导入';

  @override
  String get actionDownload => '下载';

  @override
  String get actionCopyAll => '全部复制';

  @override
  String get actionClear => '清除';

  @override
  String get tooltipMore => '更多';

  @override
  String get tooltipShow => '显示';

  @override
  String get tooltipHide => '隐藏';

  @override
  String get searchHint => '搜索';

  @override
  String get tooltipLogs => '日志';

  @override
  String get tooltipSettings => '设置';

  @override
  String get statusConnected => '已连接';

  @override
  String get statusConnecting => '正在连接…';

  @override
  String get statusDisconnecting => '正在断开…';

  @override
  String get statusError => '连接失败';

  @override
  String get statusNoInternet => '没有互联网连接';

  @override
  String get statusDisconnected => '未连接';

  @override
  String get stagePermission => '等待 VPN 权限';

  @override
  String get stageNetworkCheck => '正在检查互联网连接';

  @override
  String get stagePrepare => '正在准备配置';

  @override
  String get stageEngineStart => '正在启动引擎';

  @override
  String get stageTunnelUp => '正在打开隧道';

  @override
  String get stageHandshake => '正在联系服务器';

  @override
  String get stageConnected => '已连接';

  @override
  String get buttonConnect => '连接';

  @override
  String get buttonDisconnect => '断开连接';

  @override
  String get buttonCancel => '取消';

  @override
  String get locationLabel => '位置';

  @override
  String get noServers => '没有服务器';

  @override
  String get noServersHint => '添加一个即可开始';

  @override
  String get automatic => '自动';

  @override
  String get automaticHint => '最快的服务器，故障时自动切换';

  @override
  String get anyServerInCountry => '该国家的任意服务器';

  @override
  String get torNetwork => 'Tor 网络';

  @override
  String get torHopBridge => '网桥';

  @override
  String get torHopEntry => '入口';

  @override
  String get torHopRelay => '中继';

  @override
  String get torHopExit => '出口';

  @override
  String get torHopHidden => '已隐藏';

  @override
  String get torHopUnknown => '未知';

  @override
  String get hopYou => '你';

  @override
  String get hopYouNote => '这是你真实所在的位置。你的流量从这里开始。';

  @override
  String get hopServer => '服务器';

  @override
  String get hopServerNote => '你的流量加密后发往此服务器并从这里出去，因此网站看到的是它的地址而不是你的。';

  @override
  String get hopBridgeNote => '你的第一跳。网桥向你的网络隐藏你在使用 Tor。它知道你是谁，但不知道你要去哪里。';

  @override
  String get hopEntryNote => '第一个中继。它知道你的地址，但不知道你访问什么。';

  @override
  String get hopRelayNote => '中间中继。它既不知道你是谁，也不知道你访问什么；只负责转发流量。';

  @override
  String get hopExitNote => '最后一个中继。它能看到你要去哪里，但不知道你是谁，网站看到的是它的地址。';

  @override
  String get hopHiddenNote => '网桥的位置被其传输方式隐藏，因此无法显示在地图上。';

  @override
  String get hopTransport => '传输方式';

  @override
  String get hopProtocol => '协议';

  @override
  String get hopAddress => '地址';

  @override
  String get hopLatency => '延迟';

  @override
  String get hopExitAddress => '出口地址';

  @override
  String get menuNewGroup => '新建分组';

  @override
  String get groupNameHint => '分组名称';

  @override
  String get groupCreate => '创建';

  @override
  String get menuMoveToGroup => '移动到分组';

  @override
  String get groupMoveTitle => '移动到';

  @override
  String get menuRenameGroup => '重命名';

  @override
  String get menuDeleteGroup => '删除分组';

  @override
  String get groupDeleteTitle => '删除此分组？';

  @override
  String groupDeleteBody(String name) {
    return '其中的服务器不会被删除，会回到“$name”。';
  }

  @override
  String get groupEmptyHint => '还没有服务器。打开某个服务器的菜单，选择“移动到分组”。';

  @override
  String get menuShareGroupFile => '保存为文本文件';

  @override
  String get menuCopyGroupLinks => '复制链接';

  @override
  String groupSavedToast(String servers) {
    return '已保存：$servers';
  }

  @override
  String groupCopiedToast(String servers) {
    return '已复制：$servers';
  }

  @override
  String get groupNothingToShare => '这些服务器都没有分享链接。';

  @override
  String groupSkipped(String servers) {
    return '已跳过（没有分享链接）：$servers';
  }

  @override
  String get emptyTitle => '还没有配置';

  @override
  String get emptyHint => '导入配置、链接或订阅。';

  @override
  String get importConfig => '导入配置';

  @override
  String failoverToast(String to, String from) {
    return '已切换到 $to — $from 不再响应';
  }

  @override
  String get unknownLocation => '未知位置';

  @override
  String errorFailed(String stage, String reason) {
    return '$stage失败：$reason';
  }

  @override
  String get errTimeout => '服务器没有及时响应';

  @override
  String get errRefused => '服务器拒绝了连接';

  @override
  String get errReset => '连接被网络重置';

  @override
  String get errNoRoute => '无法从此网络访问该服务器';

  @override
  String get errNetworkUnreachable => '网络不可达';

  @override
  String get errDns => '无法解析服务器名称';

  @override
  String get errTls => '服务器的安全证书被拒绝';

  @override
  String get errAuth => '用户名或密码被拒绝';

  @override
  String get errClosed => '服务器关闭了连接';

  @override
  String get errCertDate => '服务器证书已过期或尚未生效（也请检查手机的日期和时间）';

  @override
  String get errCertUntrusted => '服务器证书不是由受信任的机构签发的';

  @override
  String get errCertName => '服务器证书对应的名称与您连接的名称不一致';

  @override
  String get errTlsKeys => '共享密钥（tls-auth 或 tls-crypt）与服务器的不匹配';

  @override
  String get errReality => '服务器拒绝了 Reality 握手（请检查公钥、short ID 和服务器名称）';

  @override
  String get errNoHandshake => '服务器没有响应握手（请检查密钥、地址以及 UDP 端口是否开放）';

  @override
  String get errUdpBlocked => '服务器没有通过 UDP 响应；此网络可能屏蔽了 UDP，请尝试基于 TCP 的服务器';

  @override
  String get errPortInUse => '本地端口已被其他应用占用';

  @override
  String get errTorTimeout =>
      'Tor 没有及时连接完成。此网络可能屏蔽了 Tor；请使用网桥（Snowflake 或 obfs4）';

  @override
  String get errTorBridgeTimeout =>
      'Tor 没有及时连接完成。网桥可能被屏蔽或过载；请尝试其他类型的网桥（Snowflake 或 obfs4）';

  @override
  String get errTorBadBridge => 'Tor 网桥行无效（需要传输方式、地址和指纹）';

  @override
  String get errTorMeek => '已不再支持 meek 网桥；请在配置中选择 Snowflake 或 obfs4';

  @override
  String get errTorMissing => '此版本不包含 Tor 客户端';

  @override
  String get errPermission => '未授予 VPN 权限';

  @override
  String get errCoreLost => '与核心服务的连接已断开';

  @override
  String get selectLocation => '选择位置';

  @override
  String get testSpeedTooltip => '测试所有服务器的速度';

  @override
  String get addServersTooltip => '添加服务器';

  @override
  String get menuImport => '导入配置、链接或二维码';

  @override
  String get menuNewServer => '手动添加服务器';

  @override
  String get menuSubscription => '添加订阅';

  @override
  String get menuManage => '管理服务器和订阅';

  @override
  String get menuSetDefault => '设为默认';

  @override
  String get badgeDefault => '默认';

  @override
  String get menuDeleteAll => '删除所有服务器';

  @override
  String get deleteAllTitle => '删除所有服务器？';

  @override
  String get deleteAllBody => '您添加的所有服务器和订阅都将被删除。内置的 Tor 连接会保留，应用将回到它。';

  @override
  String get menuRestoreTor => '恢复默认 Tor';

  @override
  String get deletedAllToast => '所有服务器已删除';

  @override
  String defaultSetToast(String name) {
    return '$name 现在是默认';
  }

  @override
  String serversCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 台服务器',
    );
    return '$_temp0';
  }

  @override
  String get otherGroup => '其他';

  @override
  String get torGroup => 'Tor';

  @override
  String get noServersYet => '还没有服务器';

  @override
  String get importHintShort => '导入配置文件、链接或订阅。';

  @override
  String get showServers => '显示服务器';

  @override
  String get hideServers => '隐藏服务器';

  @override
  String get menuEditServer => '编辑';

  @override
  String get menuBridgeSettings => '网桥设置';

  @override
  String get menuShare => '分享链接或二维码';

  @override
  String get menuSetCountry => '设置国家';

  @override
  String get menuCredentials => '用户名和密码';

  @override
  String needsSignIn(String address) {
    return '$address · 需要登录';
  }

  @override
  String get countryOfServer => '此服务器所在国家';

  @override
  String get guessFromName => '根据名称判断';

  @override
  String get latencyNotTested => '未测试';

  @override
  String get latencyUnreachable => '无法连接';

  @override
  String get latencyTimeout => '超时';

  @override
  String latencyMs(int ms) {
    return '$ms 毫秒';
  }

  @override
  String get unknownCountry => '未知国家';

  @override
  String get addServerTitle => '添加服务器';

  @override
  String get addServerIntro => '选择协议。链接或二维码更快：请用导入。';

  @override
  String newServerTitle(String label) {
    return '新建 $label 服务器';
  }

  @override
  String get editServerTitle => '编辑服务器';

  @override
  String get torBridgesTitle => 'Tor 网桥';

  @override
  String get subscriptionEditNote => '此服务器来自订阅：订阅刷新时，你的更改会被替换。';

  @override
  String get moreOptions => '更多选项';

  @override
  String get countryRow => '国家';

  @override
  String get countryAuto => '根据名称和地址判断';

  @override
  String get alreadyInList => '此服务器已在列表中';

  @override
  String get choiceDefault => '默认';

  @override
  String get torBridgesNone => '无（直连，或使用下面的网桥行）';

  @override
  String get torBridgesSnowflake => 'Snowflake';

  @override
  String get torBridgesObfs4 => 'obfs4（内置网桥）';

  @override
  String get listHelper => '用逗号分隔多个值';

  @override
  String get fillPaste => '粘贴';

  @override
  String get fillFile => '文件';

  @override
  String get fillScanQr => '扫描二维码';

  @override
  String get openTextFile => '打开文本文件';

  @override
  String couldNotReadFile(String error) {
    return '无法读取文件：$error';
  }

  @override
  String fieldRequired(String label) {
    return '$label *';
  }

  @override
  String formNoEditor(String protocol) {
    return '没有 $protocol 的编辑器';
  }

  @override
  String get shareScanHint => '用 Wardkeep 扫描，或复制链接。';

  @override
  String get shareCopy => '复制链接';

  @override
  String get shareCopied => '链接已复制';

  @override
  String get shareWarning => '包含服务器密码或密钥，请谨慎分享。';

  @override
  String shareFailed(String reason) {
    return '此服务器无法以链接形式分享：$reason';
  }

  @override
  String get shareTooLong => '内容过长，无法生成二维码：请复制链接';

  @override
  String get obTitle1 => '私密而简单';

  @override
  String get obText1 => 'VPN、代理和 Tor，一个简洁界面。选择位置，点按连接。';

  @override
  String get obTitle2 => '添加你的服务器';

  @override
  String get obText2 => '导入链接、二维码、配置文件或订阅，也可手动添加服务器。';

  @override
  String get obTitle3Android => 'Android 只会询问一次';

  @override
  String get obText3Android => 'Android 会请求允许 VPN 连接，请接受以获得保护。';

  @override
  String get obTitle3Desktop => '随时可用';

  @override
  String get obText3Desktop => '以代理模式启动，无需特殊权限。在设置中开启 VPN 模式可接管全部流量。';

  @override
  String get obAddFirst => '添加第一台服务器';

  @override
  String get bypassTitle => '绕过列表';

  @override
  String get bypassAddTooltip => '添加列表';

  @override
  String get bypassFromClipboard => '从剪贴板粘贴';

  @override
  String get bypassFromFile => '打开 .txt 文件';

  @override
  String get bypassFromUrl => '从链接下载';

  @override
  String get bypassType => '手动输入';

  @override
  String get bypassClipboardEmpty => '剪贴板为空';

  @override
  String get bypassPickFile => '打开绕过列表（.txt）';

  @override
  String bypassDownloadFailed(String error) {
    return '无法下载列表：$error';
  }

  @override
  String get bypassIntro =>
      '不走 VPN 的网站和地址。每行一条：example.com、full:www.example.com、keyword:bank、regexp:…、203.0.113.7 或 10.0.0.0/8。以 # 开头的行会被忽略。';

  @override
  String get bypassNoLists => '还没有列表。';

  @override
  String get bypassTypeList => '输入列表';

  @override
  String entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 条',
    );
    return '$_temp0';
  }

  @override
  String get bypassOnlyTitle => '仅列表内走 VPN';

  @override
  String get bypassOnlyOn => '其余直连。';

  @override
  String get bypassOnlyOff => '列表内直连，其余走 VPN。';

  @override
  String get bypassNothing => '未启用任何列表。';

  @override
  String bypassInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '使用中 $count 条',
    );
    return '$_temp0。下次连接时生效。';
  }

  @override
  String get bypassHttpLink => '请输入 http(s) 链接';

  @override
  String bypassServerAnswered(int code) {
    return '服务器返回了 $code';
  }

  @override
  String get bypassTooLarge => '列表超过 5 MB';

  @override
  String get bypassDownloadTitle => '下载列表';

  @override
  String get bypassNewList => '新建列表';

  @override
  String get bypassEditList => '编辑列表';

  @override
  String get bypassName => '名称';

  @override
  String get bypassEntriesLabel => '条目，每行一条';

  @override
  String get bypassNoUsable => '还没有可用的条目。';

  @override
  String bypassSummary(String entries, String names, String ranges) {
    return '$entries · $names，$ranges。';
  }

  @override
  String bypassNames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个域名',
    );
    return '$_temp0';
  }

  @override
  String bypassRanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个地址或地址段',
    );
    return '$_temp0';
  }

  @override
  String bypassIgnored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '将忽略 $count 行：',
    );
    return '$_temp0';
  }

  @override
  String bypassMoreIssues(int count) {
    return '… 还有 $count 行';
  }

  @override
  String get bypassReconnect => '重新连接以使用新列表';

  @override
  String get bypassDefaultName => '我的列表';

  @override
  String get bypassPastedName => '粘贴的列表';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsServers => '服务器';

  @override
  String get manageServers => '管理服务器';

  @override
  String get manageServersHint => '服务器和订阅';

  @override
  String get settingsConnection => '连接';

  @override
  String get vpnMode => 'VPN 模式（所有流量）';

  @override
  String get vpnModeHint => '关闭：仅代理，无需 VPN 权限';

  @override
  String get systemProxy => '设置系统代理';

  @override
  String get systemProxyHint => '连接时设置系统代理';

  @override
  String get autoSwitch => '故障时自动切换';

  @override
  String get autoSwitchHint => '服务器失效时尝试下一个';

  @override
  String get bypassLan => '绕过本地网络';

  @override
  String get bypassLanHint => '直接访问本地设备（192.168.x.x、10.x.x.x）';

  @override
  String get bypassListsHint => '不走 VPN 的网站和地址';

  @override
  String bypassListsInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '正在使用 $count 条',
    );
    return '$_temp0';
  }

  @override
  String get alwaysOnTitle => '始终开启的 VPN 与断网保护';

  @override
  String get alwaysOnHint =>
      '开机重连，VPN 断开时阻止流量。请在 Android VPN 设置中开启（Wardkeep 旁的齿轮）。';

  @override
  String get openVpnSettingsFallback => '设置 → 网络 → VPN → Wardkeep 旁的齿轮';

  @override
  String get splitTunneling => '分应用隧道';

  @override
  String splitSummaryOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '仅 $count 个所选应用使用 VPN',
    );
    return '$_temp0';
  }

  @override
  String splitSummaryBypass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个应用绕过 VPN',
    );
    return '$_temp0';
  }

  @override
  String get splitSummaryOff => '所有应用都使用 VPN';

  @override
  String get remoteDns => '远程 DNS';

  @override
  String get remoteDnsHelp =>
      '隧道内使用的 DNS，例如 https://1.1.1.1/dns-query 或 tls://1.1.1.1';

  @override
  String get settingsApp => '应用';

  @override
  String get appearance => '外观';

  @override
  String get themeDark => '深色';

  @override
  String get themeLight => '浅色';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get language => '语言';

  @override
  String get languageSystem => '跟随系统';

  @override
  String get stopOnClose => '关闭应用时停止 VPN';

  @override
  String get splitTitle => '分应用隧道';

  @override
  String get splitAll => '所有应用';

  @override
  String get splitOnlySelected => '仅所选';

  @override
  String get splitBypassSelected => '所选绕过';

  @override
  String get splitHelpOffMode => '所有应用都走 VPN。';

  @override
  String get splitHelpOnlyNone => '未选应用：全部走 VPN。';

  @override
  String splitHelpOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '仅 $count 个应用走 VPN。',
    );
    return '$_temp0';
  }

  @override
  String splitHelpBypass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个应用直连。',
    );
    return '$_temp0';
  }

  @override
  String get searchApps => '搜索应用';

  @override
  String get showSystemApps => '显示系统应用';

  @override
  String couldNotListApps(String error) {
    return '无法列出应用：$error';
  }

  @override
  String get scanTitle => '扫描二维码';

  @override
  String get scanTorch => '手电筒';

  @override
  String scanCameraUnavailable(String code) {
    return '相机不可用：$code';
  }

  @override
  String get scanPoint => '将相机对准配置二维码';

  @override
  String get credTitle => '登录';

  @override
  String credNeeds(String name) {
    return '$name 需要用户名和密码。';
  }

  @override
  String get credUsername => '用户名';

  @override
  String get credPassword => '密码';

  @override
  String get logsEmpty => '还没有日志。';

  @override
  String get profilesTitle => '管理服务器';

  @override
  String get addSubscriptionTooltip => '添加订阅';

  @override
  String get testLatencyTooltip => '测试延迟';

  @override
  String get profilesEmptyHint => '没有配置。点击“导入”添加。';

  @override
  String get profilesDragHint => '长按拖动排序。故障切换按此顺序。';

  @override
  String get myProfiles => '我的配置';

  @override
  String subRefreshed(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个配置',
    );
    return '$name：$_temp0';
  }

  @override
  String get refreshTooltip => '刷新';

  @override
  String get subDeleteWithProfiles => '删除订阅及其配置';

  @override
  String subUsageOf(String used, String total) {
    return '$used / $total';
  }

  @override
  String subUsed(String used) {
    return '已用 $used';
  }

  @override
  String get subExpired => '已过期';

  @override
  String get subExpiresToday => '今天到期';

  @override
  String subExpiresIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天后到期',
    );
    return '$_temp0';
  }

  @override
  String subUpdated(String ago) {
    return '$ago更新';
  }

  @override
  String get agoJustNow => '刚刚';

  @override
  String agoMinutes(int count) {
    return '$count 分钟前';
  }

  @override
  String agoHours(int count) {
    return '$count 小时前';
  }

  @override
  String agoDays(int count) {
    return '$count 天前';
  }

  @override
  String subRefreshFailed(String error) {
    return '上次刷新失败：$error';
  }

  @override
  String get importTitle => '导入配置';

  @override
  String get importDescription => '粘贴链接、配置或订阅，或打开文件、扫描二维码。';

  @override
  String get importScanQr => '扫描二维码';

  @override
  String get importOpenFile => '打开文件';

  @override
  String get importPaste => '粘贴';

  @override
  String get importSubscription => '订阅';

  @override
  String get importTor => 'Tor';

  @override
  String get importAddTor => '添加 Tor';

  @override
  String get importTorDirect => 'Tor（直连）';

  @override
  String get importTorSnowflake => 'Tor + Snowflake 网桥';

  @override
  String get importTorObfs4 => 'Tor + obfs4 网桥';

  @override
  String importedProfiles(int added, int dupes) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '$added 个配置',
    );
    String _temp1 = intl.Intl.pluralLogic(
      dupes,
      locale: localeName,
      other: '，其中 $dupes 个已存在',
      zero: '',
    );
    return '已导入 $_temp0$_temp1';
  }

  @override
  String importNothing(String reason) {
    return '没有导入任何内容：$reason';
  }

  @override
  String importPartial(int added, int failed) {
    return '已导入 $added 个，失败 $failed 个';
  }

  @override
  String get subAddTitle => '添加订阅';

  @override
  String get subEditTitle => '编辑订阅';

  @override
  String get subUrlLabel => '订阅链接';

  @override
  String get subUrlHint => 'https://provider.example/sub/… 或 nordvpn://<令牌>';

  @override
  String get subNameLabel => '名称（可选）';

  @override
  String get subNameHelp => '默认使用服务商的标题或主机名';

  @override
  String get subAuthLabel => '身份验证';

  @override
  String get authNone => '无';

  @override
  String get authBasic => '用户名和密码（Basic）';

  @override
  String get authBearer => 'Bearer 令牌';

  @override
  String get authHeader => '自定义请求头';

  @override
  String get authQuery => '链接中的令牌';

  @override
  String get subUsername => '用户名';

  @override
  String get subPassword => '密码';

  @override
  String get subHeaderName => '请求头名称';

  @override
  String get subHeaderValue => '请求头的值';

  @override
  String get subParamName => '参数名称';

  @override
  String get subToken => '令牌';

  @override
  String get subDownloadLabel => '下载方式';

  @override
  String get subDownloadHelp => '提供商被屏蔽？VPN 仍可获取';

  @override
  String get subViaDirect => '直接下载';

  @override
  String get subViaAuto => '直连，被屏蔽时走 VPN';

  @override
  String get subViaTunnel => '始终通过 VPN（需先连接）';

  @override
  String get subErrUrl => '请输入 http(s) 订阅链接（或 nordvpn://<访问令牌>）';

  @override
  String get subErrHeader => '请输入请求头名称';

  @override
  String get subErrToken => '请输入令牌';

  @override
  String get subAddAndDownload => '添加并下载';

  @override
  String get subSaveAndRefresh => '保存并刷新';

  @override
  String subUpdatedToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个配置',
    );
    return '订阅已更新：$_temp0';
  }

  @override
  String get flName => '名称';

  @override
  String get flServer => '服务器';

  @override
  String get flPort => '端口';

  @override
  String get flPassword => '密码';

  @override
  String get flUsername => '用户名';

  @override
  String get flUuid => 'UUID';

  @override
  String get flSecurity => '安全性';

  @override
  String get flFlow => 'Flow';

  @override
  String get flCipher => '加密算法';

  @override
  String get flEncryption => '加密方式';

  @override
  String get flAlterId => 'Alter id';

  @override
  String get flTlsServerName => 'TLS 服务器名称 (SNI)';

  @override
  String get flTlsFingerprint => 'TLS 指纹';

  @override
  String get flAlpn => 'ALPN';

  @override
  String get flSkipCertCheck => '跳过证书检查';

  @override
  String get flPinnedCert => '固定证书 (PEM)';

  @override
  String get flRealityPublicKey => 'Reality 公钥';

  @override
  String get flRealityShortId => 'Reality 短 ID';

  @override
  String get flTransport => '传输方式';

  @override
  String get flHostHeader => 'Host 请求头';

  @override
  String get flPath => '路径';

  @override
  String get flGrpcService => 'gRPC 服务名';

  @override
  String get flPlugin => '插件';

  @override
  String get flPluginOptions => '插件选项';

  @override
  String get flObfuscation => '混淆';

  @override
  String get flObfsPassword => '混淆密码';

  @override
  String get flUploadMbps => '上传 (Mbps)';

  @override
  String get flDownloadMbps => '下载 (Mbps)';

  @override
  String get flCongestion => '拥塞控制';

  @override
  String get flUdpRelay => 'UDP 中继模式';

  @override
  String get flUseQuic => '使用 HTTP/3 (QUIC)';

  @override
  String get flTunnelAddress => '你的隧道地址';

  @override
  String get flRoutedNetworks => '路由的网络';

  @override
  String get flDnsServers => 'DNS 服务器';

  @override
  String get flMtu => 'MTU';

  @override
  String get flKeepalive => 'Keepalive（秒）';

  @override
  String get flPrivateKey => '私钥';

  @override
  String get flServerPublicKey => '服务器公钥';

  @override
  String get flPresharedKey => '预共享密钥';

  @override
  String get flReservedBytes => '保留字节';

  @override
  String get flAuthDigest => '验证摘要';

  @override
  String get flCaCert => 'CA 证书 (PEM)';

  @override
  String get flClientCert => '客户端证书 (PEM)';

  @override
  String get flClientKey => '客户端密钥 (PEM)';

  @override
  String get flControlWrap => '控制通道保护';

  @override
  String get flControlWrapKey => '控制通道密钥';

  @override
  String get flKeyDirection => '密钥方向';

  @override
  String get flRemoteCertType => '远端证书类型';

  @override
  String get flVerifyServerName => '验证服务器名称';

  @override
  String get flHostKeys => '主机密钥';

  @override
  String get flPrivateKeyPem => '私钥 (PEM)';

  @override
  String get flKeyPassphrase => '密钥口令';

  @override
  String get flBridges => '网桥';

  @override
  String get flBridgeLines => '网桥行';

  @override
  String get flJc => 'Jc（垃圾包数量）';

  @override
  String get flSignaturePacket => 'I1（签名包）';

  @override
  String get hpAuthorizedKeys => 'authorized_keys 格式；留空则接受任何密钥';

  @override
  String get hpDefaultsToServer => '默认使用服务器地址';

  @override
  String get hpTorBridges => '留空则直连 Tor，或使用下面的网桥行';

  @override
  String get hpExampleAddress => '例如 10.8.0.2/32';

  @override
  String get hpExamplePlugin => '例如 shadow-tls 或 v2ray-plugin';

  @override
  String get hpHostOrIp => '主机名或 IP 地址';

  @override
  String get hpNeededReality => '当安全性为 reality 时需要';

  @override
  String get hpOnlySelfSigned => '仅适用于使用自签名证书且无法固定的服务器';

  @override
  String get hpHysteriaObfs => 'Hysteria 2 填 salamander；Hysteria 1 填混淆密码';

  @override
  String get hpTrustCert => '信任此证书，而不是系统的证书颁发机构';

  @override
  String get hpWhichBrowser => '模仿哪个浏览器的 TLS 握手';

  @override
  String get hpWarpReserved => '三个数字，与 WARP 配置中的写法一致';

  @override
  String get hpOneBridgePerLine => '每行一个网桥，与 torrc 相同但不带“Bridge ”';

  @override
  String get exitTitle => '显示出口地址和国家';

  @override
  String get exitHint =>
      '向 Cloudflare (1.1.1.1) / api.country.is 查询你的地址和国家，未连接时也会查询。';

  @override
  String exitIpLabel(String ip) {
    return 'IP $ip';
  }

  @override
  String connectedTo(String place) {
    return '已连接到 $place';
  }

  @override
  String formRequired(String label) {
    return '$label为必填项';
  }

  @override
  String formNotNumber(String label) {
    return '$label必须是整数';
  }

  @override
  String formNotBool(String label) {
    return '$label必须为开或关';
  }

  @override
  String formBadChoice(String label, String value, String choices) {
    return '$label：$value 不在 $choices 之中';
  }

  @override
  String get formRealityOnlyVless => 'Reality 仅适用于 VLESS';

  @override
  String formUnknownSecurity(String value) {
    return '未知的安全方式：$value';
  }

  @override
  String get formReservedBytes => '保留字节必须是 0 到 255 之间的数字';

  @override
  String get formRealityKeyRequired => '安全方式为 Reality 时必须填写 Reality 公钥';

  @override
  String get importUnsupported => '这不是 Wardkeep 能读取的服务器链接、订阅或配置';

  @override
  String importUnsupportedScheme(String scheme) {
    return '不支持以 $scheme:// 开头的链接';
  }

  @override
  String get importXrayServer =>
      '这是 Xray 服务器配置。请在服务器上导入（wardkeep-server import xray），不要作为客户端配置导入';

  @override
  String get subAuthFailed => '订阅拒绝了登录。请检查用户名、密码或令牌';

  @override
  String subHttp(String status) {
    return '订阅服务器返回了 HTTP $status';
  }

  @override
  String get subTooLarge => '订阅超过 10 MB';

  @override
  String get subBadUrl => '这不是有效的订阅地址';

  @override
  String get bypassIssueEmptyExpression => '表达式为空';

  @override
  String get bypassIssueBadExpression => '不是有效的表达式';

  @override
  String get bypassIssueBadName => '不是有效的名称';

  @override
  String get bypassIssueGeo => '不支持地理列表；请列出域名或地址段';

  @override
  String get bypassIssueBadEntry => '不是域名、地址或地址段';

  @override
  String bypassIssueTooMany(int limit) {
    return '超过 $limit 条：其余的被忽略';
  }

  @override
  String get torStarting => '正在启动 Tor';

  @override
  String torBootstrap(int percent) {
    return '正在连接 Tor $percent%';
  }

  @override
  String get torCircuit => '正在建立 Tor 线路';

  @override
  String torRetry(int attempt, int attempts) {
    return '重试 Tor（$attempt/$attempts）';
  }

  @override
  String get importNoServer => '在这段文字中没有找到有效的服务器';

  @override
  String importJsonSyntax(String found, int line, int column) {
    return '这不是有效的 JSON：第 $line 行第 $column 列出现意外字符 $found。';
  }

  @override
  String importJsonEnd(int line, int column) {
    return '这不是有效的 JSON：文本在第 $line 行第 $column 列处过早结束。可能缺少右括号、右花括号或引号。';
  }

  @override
  String get importJsonNoServer =>
      '此 JSON 有效，但其中没有任何代理服务器。请使用包含 VLESS、VMess、Trojan、Shadowsocks 等出站的客户端配置。';

  @override
  String importJsonNoServerFound(String found) {
    return '此 JSON 有效，但其中没有任何代理服务器（只有 $found）。请使用包含 VLESS、VMess、Trojan、Shadowsocks 等出站的客户端配置。';
  }

  @override
  String importTooLarge(int limit) {
    return '太大，无法导入（上限为 $limit MB）。';
  }

  @override
  String get importFileEmpty => '文件为空。';

  @override
  String get importFileNotText =>
      '该文件不是 Wardkeep 能读取的文本（看起来是二进制文件，或编码未知）。请使用 UTF-8 或 UTF-16 文本文件。';

  @override
  String get importFileNoPermission => 'Wardkeep 无权读取此文件。';

  @override
  String get importFileMissing => '找不到该文件。它可能已被移动或删除。';

  @override
  String get importDetails => '详情';

  @override
  String get importJsonNote =>
      '也可以使用 JSON 配置（Xray、sing-box、SIP008）或它们的列表，文本或文件均可。';

  @override
  String get ipdbTitle => '离线国家数据库';

  @override
  String get ipdbIntro => '下载一次数据库，Wardkeep 就能自己判断服务器或地址所在的国家，无需询问网站。';

  @override
  String ipdbSizeNote(String size) {
    return '约 $size · 免费数据（公有领域）';
  }

  @override
  String get ipdbDownload => '下载';

  @override
  String get ipdbContinue => '继续';

  @override
  String get ipdbPause => '暂停';

  @override
  String get ipdbUpdate => '更新';

  @override
  String get ipdbDelete => '删除';

  @override
  String get ipdbDeleteTitle => '删除数据库？';

  @override
  String get ipdbUse => '使用数据库';

  @override
  String get ipdbStepV4 => 'IPv4';

  @override
  String get ipdbStepV6 => 'IPv6';

  @override
  String get ipdbStepPrepare => '准备';

  @override
  String get ipdbPreparing => '正在准备…';

  @override
  String get ipdbReady => '就绪';

  @override
  String ipdbStoppedAt(int percent) {
    return '停在 $percent%。点“继续”从该处接着下载。';
  }

  @override
  String ipdbFailed(String reason) {
    return '下载失败：$reason';
  }

  @override
  String ipdbReadyLine(String ranges, String size) {
    return '$ranges 个区段 · $size';
  }

  @override
  String ipdbVersion(String version, String date) {
    return '版本 $version · $date';
  }

  @override
  String ipdbLeft(String time) {
    return '剩余 $time';
  }

  @override
  String get ipdbSource => '数据来源：各区域互联网注册机构与 ASN 公告（CC0），ip-location-db 项目。';

  @override
  String get ipdbSubNone => '无需询问网站即可查国家';

  @override
  String ipdbSubReady(String size) {
    return '已开启 · $size';
  }

  @override
  String ipdbSubOff(String size) {
    return '已关闭 · $size';
  }

  @override
  String ipdbSubDownloading(int percent) {
    return '正在下载 $percent%';
  }

  @override
  String ipdbSubStopped(int percent) {
    return '停在 $percent%';
  }

  @override
  String get ipdbErrNetwork => '无法连接数据服务器';

  @override
  String get ipdbErrMirrors => '数据服务器返回的文件不正确';

  @override
  String get bypassCountriesTitle => '国家和地区';

  @override
  String get bypassCountriesNone => '未选择国家';

  @override
  String bypassCountriesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String get bypassCountriesIntro => '前往所选国家的流量将绕过 VPN，直接访问互联网。其地址范围来自离线国家数据库。';

  @override
  String get bypassCountriesGetDb => '获取国家数据库';

  @override
  String get bypassCountriesSearch => '搜索国家';

  @override
  String get windowMinimize => '最小化';

  @override
  String get windowMaximize => '最大化';

  @override
  String get windowRestore => '还原';

  @override
  String get windowClose => '关闭';

  @override
  String get windowFullScreen => '全屏';

  @override
  String get windowExitFullScreen => '退出全屏';

  @override
  String get globeRecenter => '还原地球';

  @override
  String get bypassCountriesZoneIntro =>
      '勾选的每个国家会下载其地址范围（几千字节）。完整的离线数据库更精确，且无需下载。';

  @override
  String get bypassCountriesDownloading => '正在下载…';

  @override
  String get bypassCountriesFailed => '下载失败，点按重试。';

  @override
  String get bypassCountriesYourServer => '您选择的服务器在这里：其流量也将绕过 VPN。';

  @override
  String get ipv6Title => 'IPv6';

  @override
  String get ipv6Hint => '关闭：只用 IPv4；IPv6 连接会被拒绝，而不是绕过 VPN。';

  @override
  String get mtuTitle => 'MTU';

  @override
  String get mtuAuto => '默认';

  @override
  String get mtuHelp =>
      '隧道的数据包大小（仅 VPN 模式）。如果在移动网络上有些网站卡住，试试 1280 到 1420。留空为默认值。';

  @override
  String mtuInvalid(int min, int max) {
    return '请输入 $min 到 $max 之间的数字。';
  }

  @override
  String get trayOpen => '打开 Wardkeep';

  @override
  String get trayQuit => '退出';

  @override
  String get traySwitchServer => '切换服务器';

  @override
  String get keepInTray => '在托盘中继续运行';

  @override
  String get keepInTrayHint => '关闭窗口只会将其隐藏。要结束应用和 VPN，请使用托盘菜单中的“退出”。';

  @override
  String usageUsed(String size) {
    return '已用 $size';
  }

  @override
  String get menuResetUsage => '重置流量统计';

  @override
  String get dnsPickerHelp => '网站域名通过 VPN 由你选择的解析器查询。DNSCrypt 还能证明答复确实来自该解析器。';

  @override
  String get dnsDefault => '默认';

  @override
  String get dnsSectionDnscrypt => 'DNSCrypt · DNSSEC、无日志、无过滤';

  @override
  String get dnsCustom => '自定义';

  @override
  String get dnsCustomLabel => '地址或 DNS stamp';

  @override
  String get dnsAnonymized => '匿名 DNSCrypt';

  @override
  String get dnsAnonymizedHint => '查询经由中继转发，解析器看不到请求来自何处';

  @override
  String get dnsAnonymizedNeedsDnscrypt => '请先选择一个 DNSCrypt 解析器';

  @override
  String get dnsRelay => '中继';

  @override
  String get dnsRelayChoose => '选择中继';

  @override
  String get dnsRelayAutomatic => '自动（其他运营方）';

  @override
  String get dnsErrAddress =>
      '请输入以 https://、tls://、tcp:// 或 udp:// 开头的地址，或 sdns:// stamp';

  @override
  String get dnsErrDamaged => '此 stamp 已损坏或被截断，请重新复制。';

  @override
  String get dnsErrUnsupported => '不支持此类 stamp';

  @override
  String get dnsErrRelayStamp => '这是中继的 stamp，不是解析器';

  @override
  String dnsLine(String resolver) {
    return 'DNS：$resolver';
  }

  @override
  String get dnsLimits => '这保护的是你查询的域名，并不会隐藏你随后连接的网站。';

  @override
  String get dnsAnonymizedShort => '匿名';

  @override
  String get flAuthKey => '认证密钥';

  @override
  String get flControlServer => '控制服务器';

  @override
  String get flDeviceName => '设备名称';

  @override
  String get flExitDevice => '出口设备';

  @override
  String get flUseSubnets => '使用其他设备的子网';

  @override
  String get flTempDevice => '临时设备';

  @override
  String get hpAuthKey =>
      '来自 Tailscale 管理页面的预授权密钥，或由 headscale preauthkeys create 生成';

  @override
  String get hpControlServer =>
      '留空使用 Tailscale；使用 Headscale 时填写其地址，如 https://hs.example.com';

  @override
  String get hpDeviceName => '此设备在网络中的名称；留空则使用设备自己的名称';

  @override
  String get hpExitDevice => '要使用其网络连接的设备的名称或地址；留空则只访问您自己的设备';

  @override
  String get hpTempDevice => '离线后会从网络中移除';

  @override
  String get devicesTitle => '我的设备';

  @override
  String get devicesNotConnected => '连接 Tailscale 或 Headscale 配置后即可查看您的设备。';

  @override
  String get devicesJoining => '正在加入网络…';

  @override
  String get devicesLoginNeeded => '网络未接受此设备的密钥。请生成新密钥并编辑配置。';

  @override
  String get devicesEmpty => '此网络中还没有其他设备。';

  @override
  String get devicesThisDevice => '本设备';

  @override
  String get deviceOnline => '在线';

  @override
  String get deviceOffline => '离线';

  @override
  String deviceLastSeen(String when) {
    return '最后在线 $when';
  }

  @override
  String get deviceUseAsExit => '用作出口';

  @override
  String get deviceStopExit => '不再用作出口';

  @override
  String get deviceIsExit => '正用作出口';

  @override
  String get devicesExitHint => '把您的某台设备用作出口：您的所有流量都将从它的网络出去。';

  @override
  String get deviceCopyName => '复制名称';

  @override
  String get deviceCopyAddress => '复制地址';

  @override
  String get deviceCopied => '已复制';

  @override
  String get errMeshExit => '目前无法把该设备用作出口。它必须在线并共享其网络连接。';

  @override
  String get wnTlsInsecure => '不会检查服务器证书。路径上的任何人都可以读取或修改你的流量。';

  @override
  String get wnNoTls => '流量没有包裹在 TLS 中，容易被识别，也可能在途中被读取。';

  @override
  String get wnVmessLegacy => 'VMess 是较旧的协议，容易被识别。使用 VLESS 加 Reality 更好。';

  @override
  String get wnSsPlain => '没有 shadow-tls 之类的插件时，流量看起来像随机字节，有些网络会屏蔽这种特征。';

  @override
  String get wnHysteria1 => 'Hysteria 1 已被弃用。服务器支持时请使用 Hysteria 2。';

  @override
  String get wnDpiVisible => '此协议很容易被识别，在严格的网络中经常被屏蔽。';

  @override
  String get wnSshVisible => 'SSH 隧道很容易被识别。';

  @override
  String get wnDnsttSlow =>
      '速度慢（通常远低于 1 Mbit/s），且仅支持 TCP。它会发出大量网络可见的 DNS 查询。仅在其他方式都不可用时使用。';

  @override
  String get wnDnsttOpen => '没有用户名和密码：任何拿到此链接的人都可以使用该服务器。';

  @override
  String get wnMuxLossy => '多路复用把许多连接放进一个连接。线路差时，它们可能全部变慢。';

  @override
  String get wnFragmentSide => '分片握手能对付某些过滤，但在另一些网络上可能失效，并增加延迟。';

  @override
  String get wnEchServer => '需要支持 ECH 的服务器，否则连接会失败。';

  @override
  String get wnWgChain => 'WireGuard 在代理内部运行：代理慢时隧道可能卡住。代理必须能传输 UDP。';

  @override
  String get wnSubUnsigned => '此列表未签名，因此无法发现列表被篡改。';

  @override
  String get choiceOff => '关闭';

  @override
  String get flMultiplexing => '多路复用';

  @override
  String get flMuxPadding => '多路复用填充';

  @override
  String get flMuxMaxConnections => '最大连接数';

  @override
  String get flMuxMinStreams => '每个连接的最少流数';

  @override
  String get flMuxMaxStreams => '每个连接的最多流数';

  @override
  String get hpMultiplexing => '多个连接合并为一个；服务器必须允许。不能与 VLESS 的 flow 同时使用';

  @override
  String get hpMuxMaxStreams => '代替上面两项';

  @override
  String get flTlsFragment => '分片 TLS 握手';

  @override
  String get flTlsRecordFragment => '分片 TLS 记录';

  @override
  String get flEch => '加密客户端问候 (ECH)';

  @override
  String get flEchConfig => 'ECH 配置 (PEM)';

  @override
  String get flEchQueryName => 'ECH 查询名称';

  @override
  String get hpTlsFragment => '拆分第一个数据包，使过滤器读不到服务器名称';

  @override
  String get hpTlsRecordFragment => '拆分记录而不是数据包';

  @override
  String get hpEch => '隐藏服务器名称；需要服务器支持';

  @override
  String get hpEchConfig => '留空则通过 DNS 查询';

  @override
  String get hpEchQueryName => '默认为服务器名称';

  @override
  String get flWgVia => '通过代理（分享链接）';

  @override
  String get hpWgVia => '在此代理内传输 WireGuard，适用于封锁 UDP 的网络。代理必须能传输 UDP';

  @override
  String get subSigned => '已签名';

  @override
  String get subKeyLabel => '签名密钥（可选）';

  @override
  String get subKeyHelp => '提供商的公钥。没有用它生成的有效签名的响应会被拒绝';

  @override
  String get subBackupLabel => '备用地址（可选）';

  @override
  String get subBackupHelp => '每行一个。第一个地址无法访问时按顺序尝试';

  @override
  String get subErrKey => '签名密钥不是有效的公钥';

  @override
  String get subUnsigned => '订阅没有签名，但设置了签名密钥，因此被拒绝';

  @override
  String get subBadSignature => '订阅的签名不正确：可能在传输中被修改，或密钥已过期';

  @override
  String get subStale => '此响应比上次接受的更旧，因此被拒绝。如果提供商恢复了旧备份，请编辑订阅并重新保存。';

  @override
  String get flTunnelDomain => '隧道域名';

  @override
  String get flServerKey => '服务器密钥';

  @override
  String get flResolvers => '解析器';

  @override
  String get hpTunnelDomain => '委派给隧道服务器的区域，例如 t.example.com';

  @override
  String get hpServerKey => '64 位十六进制数字；服务器会打印出来';

  @override
  String get hpResolvers =>
      '按顺序尝试：udp://IP:port、tls://host:port 或 https://host/path';

  @override
  String get hpTunnelLogin => '服务器 SOCKS5 上游的登录名；没有则留空';

  @override
  String get scanFind => '查找可用的解析器';

  @override
  String get scanBusy => '正在尝试解析器…';

  @override
  String scanFound(int count) {
    return '找到可用的解析器：$count';
  }

  @override
  String get scanNone => '没有可用的解析器。请检查域名和密钥，并确认服务器正在运行。';

  @override
  String get scanConnected => '请先断开连接：扫描必须直接使用网络，而不是通过 VPN。';

  @override
  String get scanNeedsFields => '请先填写隧道域名和服务器密钥。';

  @override
  String get settingsLogging => '日志与错误';

  @override
  String get debugLogging => '调试日志';

  @override
  String get debugLoggingOff => '关闭';

  @override
  String debugLoggingUntil(String level, String time) {
    return '$level，直到 $time';
  }

  @override
  String debugLoggingCore(String level, String mode) {
    return '核心日志级别：$level（$mode 版本）';
  }

  @override
  String get debugLoggingWarning => '调试日志会减慢连接、更耗电，并在日志中保留更多细节。24 小时后会自动关闭。';

  @override
  String get logLevelInfo => '信息';

  @override
  String get logLevelDebug => '调试';

  @override
  String get logLevelTrace => '跟踪（全部）';

  @override
  String get notifyErrors => '出错时通知我';

  @override
  String get notifyErrorsHint => '出现应用无法自行修复的故障时：在应用中显示红色提示，应用在后台时显示系统通知';

  @override
  String get logsView => '查看日志';

  @override
  String get logsExport => '另存为 JSON Lines';

  @override
  String get logsSaved => '日志已保存';

  @override
  String get logsLevel => '级别';

  @override
  String get logsLevelAll => '所有级别';

  @override
  String logsConnection(String conn) {
    return '连接 $conn';
  }

  @override
  String get logsNoMatch => '没有符合筛选条件的日志。';

  @override
  String logsDropped(int count, int max) {
    return '未显示 $count 条较早的记录：此页只保留 sing-box 和 Tor 的最新 $max 条。连接步骤、警告和错误会保留更久。';
  }

  @override
  String get errTorExited => 'Tor 意外停止。请重新连接；如果反复出现，请查看日志。';

  @override
  String get errDnsttExited => 'DNS 隧道意外停止。请重新连接；如果反复出现，请查看日志。';

  @override
  String get errEngineFatal => '连接引擎因错误停止。请重新连接；如果反复出现，请查看日志。';

  @override
  String get errPanic => 'Wardkeep 内部出错，连接已停止。详情见日志。';

  @override
  String get errTorStreamFailed => 'Tor 无法通过 Tor 网络连接到该网站。';

  @override
  String aboutVersion(String version) {
    return '版本 $version';
  }

  @override
  String get aboutLicense => 'MIT 许可证';

  @override
  String get privacyTitle => '隐私政策';

  @override
  String get privacyIntro =>
      'Wardkeep 没有账户、广告、统计分析或崩溃报告。开发者没有任何接收应用报告的服务器，因此我们永远不会收到你的数据。';

  @override
  String get privacyDeviceTitle => '留在你设备上的内容';

  @override
  String get privacyDevice =>
      '你的服务器（包括密码和密钥）、订阅、设置和流量计数保存在本设备上应用的私有存储中。只有在你导出或分享时才会离开设备。';

  @override
  String get privacyLogsTitle => '日志';

  @override
  String get privacyLogs =>
      '日志只保存在本设备上。日志中绝不包含你访问的网站、IP 地址、主机名或应用名称：这些在写入记录前就会被移除。是否复制、保存或分享由你决定。';

  @override
  String get privacyAutoTitle => '应用自动联系的对象';

  @override
  String get privacyAutoCheck =>
      '连接前：快速检查网络是否可用（Cloudflare、Google、Quad9 和 OpenDNS 的公共 DNS 服务器，以及查询 microsoft.com 和 apple.com 的域名）。';

  @override
  String get privacyAutoProbe =>
      '连接后：通过 VPN 向 Google（gstatic.com）发送一次测试请求，以确认服务器可用。';

  @override
  String get privacyAutoExit =>
      '“显示出口地址和国家”（默认开启，可关闭）：Cloudflare（1.1.1.1）或 api.country.is，它们会看到你连接时的地址：未连接时是你自己的，连接后是服务器的。';

  @override
  String get privacyAutoDns => 'DNS：域名由你选择的 DNS 服务器解析（默认是 Cloudflare）。';

  @override
  String get privacyAskTitle => '仅在你要求时';

  @override
  String get privacyAskSubs => '你添加的订阅，从其地址刷新（默认每天一次）。';

  @override
  String get privacyAskIpdb =>
      '离线国家数据库（来自 jsDelivr 或 unpkg）以及你设为绕过 VPN 的国家的地址列表（来自 ipdeny.com 或 jsDelivr）。';

  @override
  String get privacyAskNord => '如果你添加了 NordVPN 账户，则获取 NordVPN 的服务器列表。';

  @override
  String get privacyAskTor => '使用 Tor 时，Tor 的目录和中继。';

  @override
  String get privacyServersTitle => '你的 VPN 服务器';

  @override
  String get privacyServers =>
      '你的流量经过你添加的服务器，应用也会联系它们以进行测试和使用。其运营者可以像任何 VPN 提供商一样看到你的流量；适用的是他们自己的隐私政策，而不是本政策。';

  @override
  String get privacyPermsTitle => '权限（Android）';

  @override
  String get privacyPermVpn => 'VPN：用于转发你的流量。';

  @override
  String get privacyPermNotify => '通知：用于显示连接状态和错误。';

  @override
  String get privacyPermCamera => '相机：仅在你扫描二维码时使用。图像绝不会离开设备，也不使用任何 Google 服务。';

  @override
  String get privacyPermApps => '已安装应用列表：仅用于为分应用代理选择应用。';

  @override
  String get privacyChangesTitle => '变更与联系';

  @override
  String get privacyChanges =>
      'Wardkeep 是开源软件（MIT），以上所有内容都可以在代码中查证。如果本政策有变，新版本会随应用更新一起发布。如有疑问：请在 github.com/NoobforAl/wardkeep 提交 issue。';

  @override
  String privacyUpdated(String date) {
    return '最后更新：$date';
  }

  @override
  String get settingsNetwork => '网络';

  @override
  String get settingsRouting => '路由';

  @override
  String get settingsPrivacy => '隐私';

  @override
  String get menuSelect => '选择';

  @override
  String selectedCount(int count) {
    return '已选择 $count 项';
  }

  @override
  String get selectAll => '全选';

  @override
  String get bulkDeleteTitle => '删除所选服务器？';

  @override
  String bulkDeleteBody(String servers) {
    return '将从此设备删除 $servers。订阅中的服务器会在订阅下次刷新时恢复。';
  }

  @override
  String bulkDeletedToast(String servers) {
    return '已删除 $servers';
  }

  @override
  String bulkMovedToast(String servers, String group) {
    return '已将 $servers 移到 $group';
  }

  @override
  String get profilesHintActions => '点按选择服务器，长按打开菜单，拖动手柄调整顺序。故障切换按此顺序进行。';

  @override
  String get reorderHandle => '拖动以调整顺序';

  @override
  String get importScanQrTitle => '扫描二维码';

  @override
  String get importScanQrHint => '将相机对准二维码';

  @override
  String get importPasteTitle => '从剪贴板粘贴';

  @override
  String get importPasteHint => '导入你复制的链接或配置';

  @override
  String get importOpenFileHint => '.conf、.ovpn、.json、.yaml 或 .txt 文件';

  @override
  String get importSubscriptionTitle => '添加订阅';

  @override
  String get importSubscriptionHint => '一个让服务器列表保持更新的网址';

  @override
  String get importTorHint => 'Tor 网络，直连或通过网桥';

  @override
  String get importTextLabel => '粘贴或输入配置';

  @override
  String get importClipboardEmpty => '剪贴板中没有文本。';

  @override
  String get importFormatsTitle => '支持的格式';

  @override
  String get importFormatsLinks => '分享链接';

  @override
  String get importFormatsSubscriptions => '订阅网址（链接列表，明文或 base64）';

  @override
  String get importFormatsConfigs =>
      'Xray、sing-box、Clash 和 SIP008 配置（JSON 或 YAML）';

  @override
  String get importFormatsWireGuard => 'WireGuard 和 AmneziaWG 的 .conf 文件';

  @override
  String get importFormatsOpenVpn => 'OpenVPN .ovpn 文件';

  @override
  String get importFormatsTorBridges => 'Tor 网桥行';

  @override
  String get importRvpnNeedsServer =>
      '这是不含服务器地址的 rVPN 服务器密钥（prekey-bundle.json）。请改为扫描 rVPN 二维码，或粘贴 rvpn.txt 中的 rvpn:// 链接。';

  @override
  String get errRvpnMissing => '未安装 rVPN 客户端（wardkeep-rvpn）';

  @override
  String get errRvpnHandshake => 'rVPN 服务器拒绝了握手：二维码可能已过期（服务器已轮换），请索取新的二维码';

  @override
  String get errRvpnUpgrade => 'rVPN 服务器没有打开隧道：地址路径错误，或中间有代理阻挡';

  @override
  String get errRvpnExited => 'rVPN 客户端意外停止';

  @override
  String get wnRvpnTcpOnly =>
      '仅 TCP：需要 UDP 的应用（通话、部分游戏）无法通过它使用。任何拥有此链接的人都能使用该服务器。';

  @override
  String get flRvpnBundle => '服务器密钥（prekey-bundle.json）';

  @override
  String get flFallbackServers => '备用服务器';

  @override
  String get hpRvpnPath => '服务器的秘密 WebSocket 路径，例如 /api/v1/ws';

  @override
  String get hpRvpnBundle => '服务器 prekey-bundle.json 的内容';

  @override
  String get hpRvpnAlt => '同一服务器的其他名称，第一个无响应时按顺序尝试';

  @override
  String get errRvpnDesktopTun => 'rVPN 在电脑上以代理模式运行（在 Android 上以 VPN 模式运行）';

  @override
  String get wnSshNoHostKey => '未设置主机密钥，因此会接受任何服务器。线路上的人可以冒充您的服务器，获取您的密码和流量。';

  @override
  String get wnOvpnNoServerCheck => '此配置不检查证书是否属于服务器。同一 VPN 的其他用户可能冒充服务器。';

  @override
  String get wnNoEncryption => '此配置不加密。线路上的任何人都可以读取和篡改您的流量。';

  @override
  String get subInsecureRedirect =>
      '提供商将此安全链接 (https) 重定向到不安全的链接 (http)，因此已拒绝。请向提供商索取正确的链接。';

  @override
  String get usageTitle => '流量使用情况';

  @override
  String get usageToday => '今天';

  @override
  String get usageMonth => '本月';

  @override
  String get usageTotal => '总计';

  @override
  String get usageAllServers => '所有服务器';

  @override
  String get usageProvider => '服务商流量配额';

  @override
  String usageLastDays(int days) {
    return '最近 $days 天';
  }

  @override
  String get usageNote => '在本设备上统计，上传与下载合计。';

  @override
  String limitLeft(String size) {
    return '剩余 $size';
  }

  @override
  String get limitResetsMidnight => '午夜重置';

  @override
  String limitResetsOn(String date) {
    return '$date 重置';
  }

  @override
  String get limitReached => '已达上限';

  @override
  String get limitNear => '即将用完';

  @override
  String get limitSet => '设置流量限制';

  @override
  String get limitChange => '更改限制';

  @override
  String get limitRemove => '取消限制';

  @override
  String get limitAmount => '流量';

  @override
  String get limitPerDay => '每天';

  @override
  String get limitPerMonth => '每月';

  @override
  String get limitWhenReached => '达到上限时';

  @override
  String get limitStop => '停止使用此服务器';

  @override
  String get limitStopHint => '若已开启自动切换，将改用其他服务器；否则 VPN 会断开，您的流量将不再受保护。';

  @override
  String get limitWarn => '仅提示';

  @override
  String get limitBadAmount => '请输入大于 0 的数值';

  @override
  String limitReachedText(String name, String used, String total) {
    return '$name 已使用 $used（共 $total）。“仍然连接”会在重置前暂停该限制。';
  }

  @override
  String get limitConnectAnyway => '仍然连接';

  @override
  String get limitPaused => '限制已暂停，直至重置';

  @override
  String limitSwitchedToast(String to, String from) {
    return '已切换到 $to — $from 已达流量上限';
  }

  @override
  String get errDataLimit => '此服务器已达到您设置的流量上限';
}
