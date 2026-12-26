// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Wardkeep';

  @override
  String get actionSave => 'Salvar';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionDelete => 'Excluir';

  @override
  String get actionEdit => 'Editar';

  @override
  String get actionReset => 'Redefinir';

  @override
  String get actionSkip => 'Pular';

  @override
  String get actionNext => 'Avançar';

  @override
  String get actionImport => 'Importar';

  @override
  String get actionDownload => 'Baixar';

  @override
  String get actionCopyAll => 'Copiar tudo';

  @override
  String get actionClear => 'Limpar';

  @override
  String get tooltipMore => 'Mais';

  @override
  String get tooltipShow => 'Mostrar';

  @override
  String get tooltipHide => 'Ocultar';

  @override
  String get searchHint => 'Pesquisar';

  @override
  String get tooltipLogs => 'Registros';

  @override
  String get tooltipSettings => 'Configurações';

  @override
  String get statusConnected => 'Conectado';

  @override
  String get statusConnecting => 'Conectando…';

  @override
  String get statusDisconnecting => 'Desconectando…';

  @override
  String get statusError => 'Falha na conexão';

  @override
  String get statusNoInternet => 'Sem conexão com a internet';

  @override
  String get statusDisconnected => 'Não conectado';

  @override
  String get stagePermission => 'Aguardando permissão de VPN';

  @override
  String get stageNetworkCheck => 'Verificando a conexão com a internet';

  @override
  String get stagePrepare => 'Preparando a configuração';

  @override
  String get stageEngineStart => 'Iniciando o motor';

  @override
  String get stageTunnelUp => 'Abrindo o túnel';

  @override
  String get stageHandshake => 'Contatando o servidor';

  @override
  String get stageConnected => 'Conectado';

  @override
  String get buttonConnect => 'Conectar';

  @override
  String get buttonDisconnect => 'Desconectar';

  @override
  String get buttonCancel => 'Cancelar';

  @override
  String get locationLabel => 'Local';

  @override
  String get noServers => 'Nenhum servidor';

  @override
  String get noServersHint => 'Adicione um para começar';

  @override
  String get automatic => 'Automático';

  @override
  String get automaticHint => 'O servidor mais rápido; troca em caso de falha';

  @override
  String get anyServerInCountry => 'Qualquer servidor deste país';

  @override
  String get torNetwork => 'Rede Tor';

  @override
  String get torHopBridge => 'Ponte';

  @override
  String get torHopEntry => 'Entrada';

  @override
  String get torHopRelay => 'Retransmissor';

  @override
  String get torHopExit => 'Saída';

  @override
  String get torHopHidden => 'Oculto';

  @override
  String get torHopUnknown => 'Desconhecido';

  @override
  String get hopYou => 'Você';

  @override
  String get hopYouNote =>
      'É aqui que você realmente está. Seu tráfego começa aqui.';

  @override
  String get hopServer => 'Servidor';

  @override
  String get hopServerNote =>
      'Seu tráfego viaja criptografado até este servidor e sai por aqui, então os sites veem o endereço dele, não o seu.';

  @override
  String get hopBridgeNote =>
      'Seu primeiro salto. Uma ponte esconde da sua rede que você usa o Tor. Ela sabe quem você é, mas não para onde você vai.';

  @override
  String get hopEntryNote =>
      'O primeiro retransmissor. Ele conhece seu endereço, mas não o que você visita.';

  @override
  String get hopRelayNote =>
      'O retransmissor do meio. Ele não sabe quem você é nem o que você visita; apenas repassa o tráfego.';

  @override
  String get hopExitNote =>
      'O último retransmissor. Ele vê para onde você vai, mas não quem você é, e os sites veem o endereço dele.';

  @override
  String get hopHiddenNote =>
      'A localização da ponte é escondida pelo transporte, então não pode ser mostrada no mapa.';

  @override
  String get hopTransport => 'Transporte';

  @override
  String get hopProtocol => 'Protocolo';

  @override
  String get hopAddress => 'Endereço';

  @override
  String get hopLatency => 'Latência';

  @override
  String get hopExitAddress => 'Endereço de saída';

  @override
  String get menuNewGroup => 'Novo grupo';

  @override
  String get groupNameHint => 'Nome do grupo';

  @override
  String get groupCreate => 'Criar';

  @override
  String get menuMoveToGroup => 'Mover para um grupo';

  @override
  String get groupMoveTitle => 'Mover para';

  @override
  String get menuRenameGroup => 'Renomear';

  @override
  String get menuDeleteGroup => 'Excluir grupo';

  @override
  String get groupDeleteTitle => 'Excluir este grupo?';

  @override
  String groupDeleteBody(String name) {
    return 'Os servidores dele não são excluídos. Eles voltam para $name.';
  }

  @override
  String get groupEmptyHint =>
      'Ainda não há servidores. Abra o menu de um servidor e escolha Mover para um grupo.';

  @override
  String get menuShareGroupFile => 'Salvar como arquivo de texto';

  @override
  String get menuCopyGroupLinks => 'Copiar links';

  @override
  String groupSavedToast(String servers) {
    return 'Salvo: $servers';
  }

  @override
  String groupCopiedToast(String servers) {
    return 'Copiado: $servers';
  }

  @override
  String get groupNothingToShare =>
      'Nenhum destes servidores tem link de compartilhamento.';

  @override
  String groupSkipped(String servers) {
    return 'Ignorados, sem link de compartilhamento: $servers';
  }

  @override
  String get emptyTitle => 'Nenhum perfil ainda';

  @override
  String get emptyHint => 'Importe uma configuração, link ou assinatura.';

  @override
  String get importConfig => 'Importar configuração';

  @override
  String failoverToast(String to, String from) {
    return 'Trocado para $to — $from parou de responder';
  }

  @override
  String get unknownLocation => 'Local desconhecido';

  @override
  String errorFailed(String stage, String reason) {
    return 'Falha em «$stage»: $reason';
  }

  @override
  String get errTimeout => 'o servidor não respondeu a tempo';

  @override
  String get errRefused => 'o servidor recusou a conexão';

  @override
  String get errReset => 'a conexão foi redefinida pela rede';

  @override
  String get errNoRoute =>
      'não é possível alcançar o servidor a partir desta rede';

  @override
  String get errNetworkUnreachable => 'a rede está inacessível';

  @override
  String get errDns => 'não foi possível resolver o nome do servidor';

  @override
  String get errTls => 'o certificado de segurança do servidor foi rejeitado';

  @override
  String get errAuth => 'o nome de usuário ou a senha foi rejeitado';

  @override
  String get errClosed => 'o servidor encerrou a conexão';

  @override
  String get errCertDate =>
      'o certificado do servidor expirou ou ainda não é válido (verifique também a data e a hora deste telefone)';

  @override
  String get errCertUntrusted =>
      'o certificado do servidor não é assinado por uma autoridade confiável';

  @override
  String get errCertName =>
      'o certificado do servidor é de um nome diferente do usado na conexão';

  @override
  String get errTlsKeys =>
      'a chave compartilhada (tls-auth ou tls-crypt) não corresponde à do servidor';

  @override
  String get errReality =>
      'o servidor rejeitou o handshake do Reality (verifique a chave pública, o short ID e o nome do servidor)';

  @override
  String get errNoHandshake =>
      'o servidor não respondeu ao handshake (verifique as chaves, o endpoint e se a porta UDP está aberta)';

  @override
  String get errUdpBlocked =>
      'o servidor não respondeu por UDP; esta rede pode bloqueá-lo, tente um servidor baseado em TCP';

  @override
  String get errPortInUse => 'a porta local já está em uso por outro app';

  @override
  String get errTorTimeout =>
      'O Tor não terminou de conectar a tempo. Esta rede pode bloquear o Tor; use uma ponte (Snowflake ou obfs4)';

  @override
  String get errTorBridgeTimeout =>
      'O Tor não terminou de conectar a tempo. A ponte pode estar bloqueada ou sobrecarregada; tente outro tipo de ponte (Snowflake ou obfs4)';

  @override
  String get errTorBadBridge =>
      'uma linha de ponte do Tor não é válida (precisa de transporte, endereço e impressão digital)';

  @override
  String get errTorMeek =>
      'as pontes meek não são mais compatíveis; escolha Snowflake ou obfs4 no perfil';

  @override
  String get errTorMissing => 'esta versão não inclui o cliente Tor';

  @override
  String get errPermission => 'a permissão de VPN não foi concedida';

  @override
  String get errCoreLost => 'Conexão com o serviço principal perdida';

  @override
  String get selectLocation => 'Selecionar local';

  @override
  String get testSpeedTooltip => 'Testar a velocidade de todos os servidores';

  @override
  String get addServersTooltip => 'Adicionar servidores';

  @override
  String get menuImport => 'Importar configuração, link ou QR';

  @override
  String get menuNewServer => 'Adicionar um servidor manualmente';

  @override
  String get menuSubscription => 'Adicionar uma assinatura';

  @override
  String get menuManage => 'Gerenciar servidores e assinaturas';

  @override
  String get menuSetDefault => 'Tornar padrão';

  @override
  String get badgeDefault => 'Padrão';

  @override
  String get menuDeleteAll => 'Excluir todos os servidores';

  @override
  String get deleteAllTitle => 'Excluir todos os servidores?';

  @override
  String get deleteAllBody =>
      'Todos os servidores e assinaturas adicionados serão removidos. A conexão Tor integrada permanece, e o app volta a ela.';

  @override
  String get menuRestoreTor => 'Restaurar padrões do Tor';

  @override
  String get deletedAllToast => 'Todos os servidores excluídos';

  @override
  String defaultSetToast(String name) {
    return '$name agora é o padrão';
  }

  @override
  String serversCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servidores',
      many: '$count servidores',
      one: '$count servidor',
    );
    return '$_temp0';
  }

  @override
  String get otherGroup => 'Outros';

  @override
  String get torGroup => 'Tor';

  @override
  String get noServersYet => 'Nenhum servidor ainda';

  @override
  String get importHintShort =>
      'Importe um arquivo de configuração, link ou assinatura.';

  @override
  String get showServers => 'Mostrar servidores';

  @override
  String get hideServers => 'Ocultar servidores';

  @override
  String get menuEditServer => 'Editar';

  @override
  String get menuBridgeSettings => 'Configurações das pontes';

  @override
  String get menuShare => 'Compartilhar link ou QR';

  @override
  String get menuSetCountry => 'Definir país';

  @override
  String get menuCredentials => 'Usuário e senha';

  @override
  String needsSignIn(String address) {
    return '$address · requer login';
  }

  @override
  String get countryOfServer => 'País deste servidor';

  @override
  String get guessFromName => 'Deduzir pelo nome';

  @override
  String get latencyNotTested => 'Não testado';

  @override
  String get latencyUnreachable => 'Inacessível';

  @override
  String get latencyTimeout => 'tempo esgotado';

  @override
  String latencyMs(int ms) {
    return '$ms ms';
  }

  @override
  String get unknownCountry => 'País desconhecido';

  @override
  String get addServerTitle => 'Adicionar um servidor';

  @override
  String get addServerIntro =>
      'Escolha um protocolo. Um link ou QR é mais rápido: use Importar.';

  @override
  String newServerTitle(String label) {
    return 'Novo servidor $label';
  }

  @override
  String get editServerTitle => 'Editar servidor';

  @override
  String get torBridgesTitle => 'Pontes do Tor';

  @override
  String get subscriptionEditNote =>
      'Este servidor vem de uma assinatura: as alterações são substituídas quando ela é atualizada.';

  @override
  String get moreOptions => 'Mais opções';

  @override
  String get countryRow => 'País';

  @override
  String get countryAuto => 'Deduzido pelo nome e endereço';

  @override
  String get alreadyInList => 'Este servidor já está na lista';

  @override
  String get choiceDefault => 'Padrão';

  @override
  String get torBridgesNone => 'Nenhuma (direto, ou as linhas abaixo)';

  @override
  String get torBridgesSnowflake => 'Snowflake';

  @override
  String get torBridgesObfs4 => 'obfs4 (pontes integradas)';

  @override
  String get listHelper => 'Separe os valores com vírgulas';

  @override
  String get fillPaste => 'Colar';

  @override
  String get fillFile => 'Arquivo';

  @override
  String get fillScanQr => 'Escanear QR';

  @override
  String get openTextFile => 'Abrir um arquivo de texto';

  @override
  String couldNotReadFile(String error) {
    return 'Não foi possível ler o arquivo: $error';
  }

  @override
  String fieldRequired(String label) {
    return '$label *';
  }

  @override
  String formNoEditor(String protocol) {
    return 'Não há editor para $protocol';
  }

  @override
  String get shareScanHint => 'Escaneie com o Wardkeep ou copie o link.';

  @override
  String get shareCopy => 'Copiar link';

  @override
  String get shareCopied => 'Link copiado';

  @override
  String get shareWarning =>
      'Contém a senha ou a chave do servidor. Compartilhe com cuidado.';

  @override
  String shareFailed(String reason) {
    return 'Este servidor não pode ser compartilhado como link: $reason';
  }

  @override
  String get shareTooLong => 'Longo demais para um código QR: copie o link';

  @override
  String get obTitle1 => 'Privado e simples';

  @override
  String get obText1 =>
      'Uma tela tranquila para VPN, proxy e Tor. Escolha um lugar e toque em Conectar.';

  @override
  String get obTitle2 => 'Adicione seus servidores';

  @override
  String get obText2 =>
      'Importe um link, código QR, arquivo de configuração ou assinatura. Ou adicione um servidor manualmente.';

  @override
  String get obTitle3Android => 'O Android vai perguntar uma vez';

  @override
  String get obText3Android =>
      'O Android vai pedir permissão para uma conexão VPN. Aceite para ficar protegido.';

  @override
  String get obTitle3Desktop => 'Pronto quando precisar';

  @override
  String get obText3Desktop =>
      'Inicia no modo proxy, sem permissões especiais. Ative o modo VPN em Configurações para capturar todo o tráfego.';

  @override
  String get obAddFirst => 'Adicionar meu primeiro servidor';

  @override
  String get bypassTitle => 'Listas de exceção';

  @override
  String get bypassAddTooltip => 'Adicionar uma lista';

  @override
  String get bypassFromClipboard => 'Colar da área de transferência';

  @override
  String get bypassFromFile => 'Abrir um arquivo .txt';

  @override
  String get bypassFromUrl => 'Baixar de um link';

  @override
  String get bypassType => 'Digitar';

  @override
  String get bypassClipboardEmpty => 'A área de transferência está vazia';

  @override
  String get bypassPickFile => 'Abrir uma lista de exceção (.txt)';

  @override
  String bypassDownloadFailed(String error) {
    return 'Não foi possível baixar a lista: $error';
  }

  @override
  String get bypassIntro =>
      'Sites e endereços que não passam pela VPN. Um por linha: example.com, full:www.example.com, keyword:bank, regexp:…, 203.0.113.7 ou 10.0.0.0/8. Linhas que começam com # são ignoradas.';

  @override
  String get bypassNoLists => 'Nenhuma lista ainda.';

  @override
  String get bypassTypeList => 'Digitar uma lista';

  @override
  String entriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas',
      many: '$count entradas',
      one: '$count entrada',
    );
    return '$_temp0';
  }

  @override
  String get bypassOnlyTitle => 'Só os listados usam a VPN';

  @override
  String get bypassOnlyOn => 'Todo o resto vai direto.';

  @override
  String get bypassOnlyOff => 'Os listados vão direto; o resto usa a VPN.';

  @override
  String get bypassNothing => 'Nenhuma lista ativada.';

  @override
  String bypassInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas em uso',
      many: '$count entradas em uso',
      one: '$count entrada em uso',
    );
    return '$_temp0. Vale a partir da próxima conexão.';
  }

  @override
  String get bypassHttpLink => 'Digite um link http(s)';

  @override
  String bypassServerAnswered(int code) {
    return 'o servidor respondeu $code';
  }

  @override
  String get bypassTooLarge => 'a lista é maior que 5 MB';

  @override
  String get bypassDownloadTitle => 'Baixar uma lista';

  @override
  String get bypassNewList => 'Nova lista';

  @override
  String get bypassEditList => 'Editar lista';

  @override
  String get bypassName => 'Nome';

  @override
  String get bypassEntriesLabel => 'Entradas, uma por linha';

  @override
  String get bypassNoUsable => 'Nenhuma entrada utilizável ainda.';

  @override
  String bypassSummary(String entries, String names, String ranges) {
    return '$entries · $names, $ranges.';
  }

  @override
  String bypassNames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nomes',
      many: '$count nomes',
      one: '$count nome',
    );
    return '$_temp0';
  }

  @override
  String bypassRanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count endereços ou intervalos',
      many: '$count endereços ou intervalos',
      one: '$count endereço ou intervalo',
    );
    return '$_temp0';
  }

  @override
  String bypassIgnored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count linhas serão ignoradas:',
      many: '$count linhas serão ignoradas:',
      one: '$count linha será ignorada:',
    );
    return '$_temp0';
  }

  @override
  String bypassMoreIssues(int count) {
    return '… e mais $count';
  }

  @override
  String get bypassReconnect => 'Reconecte para usar a nova lista';

  @override
  String get bypassDefaultName => 'Minha lista';

  @override
  String get bypassPastedName => 'Lista colada';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsServers => 'Servidores';

  @override
  String get manageServers => 'Gerenciar servidores';

  @override
  String get manageServersHint => 'Servidores e assinaturas';

  @override
  String get settingsConnection => 'Conexão';

  @override
  String get vpnMode => 'Modo VPN (todo o tráfego)';

  @override
  String get vpnModeHint => 'Desativado: só proxy, sem permissão de VPN';

  @override
  String get systemProxy => 'Definir o proxy do sistema';

  @override
  String get systemProxyHint =>
      'Define o proxy do sistema enquanto estiver conectado';

  @override
  String get autoSwitch => 'Troca automática em caso de falha';

  @override
  String get autoSwitchHint => 'Tenta o próximo servidor se um falhar';

  @override
  String get bypassLan => 'Ignorar a rede local';

  @override
  String get bypassLanHint =>
      'Acesse diretamente os dispositivos locais (192.168.x.x, 10.x.x.x)';

  @override
  String get bypassListsHint => 'Sites e endereços que não passam pela VPN';

  @override
  String bypassListsInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas em uso',
      many: '$count entradas em uso',
      one: '$count entrada em uso',
    );
    return '$_temp0';
  }

  @override
  String get alwaysOnTitle => 'VPN sempre ativa e kill switch';

  @override
  String get alwaysOnHint =>
      'Reconecta na inicialização e bloqueia vazamentos. Defina nas configurações de VPN do Android.';

  @override
  String get openVpnSettingsFallback =>
      'Configurações → Rede → VPN → engrenagem ao lado de Wardkeep';

  @override
  String get splitTunneling => 'Tunelamento dividido';

  @override
  String splitSummaryOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Só $count apps selecionados usam a VPN',
      many: 'Só $count apps selecionados usam a VPN',
      one: 'Só $count app selecionado usa a VPN',
    );
    return '$_temp0';
  }

  @override
  String splitSummaryBypass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps ignoram a VPN',
      many: '$count apps ignoram a VPN',
      one: '$count app ignora a VPN',
    );
    return '$_temp0';
  }

  @override
  String get splitSummaryOff => 'Todos os apps usam a VPN';

  @override
  String get remoteDns => 'DNS remoto';

  @override
  String get remoteDnsHelp =>
      'DNS usado pelo túnel, p. ex. https://1.1.1.1/dns-query ou tls://1.1.1.1';

  @override
  String get settingsApp => 'App';

  @override
  String get appearance => 'Aparência';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeSystem => 'Seguir o sistema';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Padrão do sistema';

  @override
  String get stopOnClose => 'Parar a VPN ao fechar o app';

  @override
  String get splitTitle => 'Tunelamento dividido';

  @override
  String get splitAll => 'Todos os apps';

  @override
  String get splitOnlySelected => 'Só os selecionados';

  @override
  String get splitBypassSelected => 'Ignorar os selecionados';

  @override
  String get splitHelpOffMode => 'Todos os apps usam a VPN.';

  @override
  String get splitHelpOnlyNone => 'Nenhum app escolhido: todos usam a VPN.';

  @override
  String splitHelpOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Só $count apps usam a VPN.',
      many: 'Só $count apps usam a VPN.',
      one: 'Só $count app usa a VPN.',
    );
    return '$_temp0';
  }

  @override
  String splitHelpBypass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps vão direto.',
      many: '$count apps vão direto.',
      one: '$count app vai direto.',
    );
    return '$_temp0';
  }

  @override
  String get searchApps => 'Pesquisar apps';

  @override
  String get showSystemApps => 'Mostrar apps do sistema';

  @override
  String couldNotListApps(String error) {
    return 'Não foi possível listar os apps: $error';
  }

  @override
  String get scanTitle => 'Escanear código QR';

  @override
  String get scanTorch => 'Lanterna';

  @override
  String scanCameraUnavailable(String code) {
    return 'Câmera indisponível: $code';
  }

  @override
  String get scanPoint => 'Aponte a câmera para um código QR de configuração';

  @override
  String get credTitle => 'Entrar';

  @override
  String credNeeds(String name) {
    return '$name precisa de nome de usuário e senha.';
  }

  @override
  String get credUsername => 'Usuário';

  @override
  String get credPassword => 'Senha';

  @override
  String get logsEmpty => 'Nenhuma entrada no registro ainda.';

  @override
  String get profilesTitle => 'Gerenciar servidores';

  @override
  String get addSubscriptionTooltip => 'Adicionar assinatura';

  @override
  String get testLatencyTooltip => 'Testar latência';

  @override
  String get profilesEmptyHint =>
      'Nenhum perfil. Toque em Importar para adicionar um.';

  @override
  String get profilesDragHint =>
      'Mantenha pressionado e arraste para reordenar. A troca automática segue esta ordem.';

  @override
  String get myProfiles => 'Meus perfis';

  @override
  String subRefreshed(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perfis',
      many: '$count perfis',
      one: '$count perfil',
    );
    return '$name: $_temp0';
  }

  @override
  String get refreshTooltip => 'Atualizar';

  @override
  String get subDeleteWithProfiles => 'Excluir a assinatura e seus perfis';

  @override
  String subUsageOf(String used, String total) {
    return '$used de $total';
  }

  @override
  String subUsed(String used) {
    return '$used usados';
  }

  @override
  String get subExpired => 'expirada';

  @override
  String get subExpiresToday => 'expira hoje';

  @override
  String subExpiresIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'expira em $days dias',
      many: 'expira em $days dias',
      one: 'expira em $days dia',
    );
    return '$_temp0';
  }

  @override
  String subUpdated(String ago) {
    return 'atualizada $ago';
  }

  @override
  String get agoJustNow => 'agora mesmo';

  @override
  String agoMinutes(int count) {
    return 'há $count min';
  }

  @override
  String agoHours(int count) {
    return 'há $count h';
  }

  @override
  String agoDays(int count) {
    return 'há $count d';
  }

  @override
  String subRefreshFailed(String error) {
    return 'A última atualização falhou: $error';
  }

  @override
  String get importTitle => 'Importar configuração';

  @override
  String get importDescription =>
      'Cole um link, configuração ou assinatura — ou abra um arquivo ou escaneie um código QR.';

  @override
  String get importScanQr => 'Escanear QR';

  @override
  String get importOpenFile => 'Abrir arquivo';

  @override
  String get importPaste => 'Colar';

  @override
  String get importSubscription => 'Assinatura';

  @override
  String get importTor => 'Tor';

  @override
  String get importAddTor => 'Adicionar Tor';

  @override
  String get importTorDirect => 'Tor (direto)';

  @override
  String get importTorSnowflake => 'Tor + ponte Snowflake';

  @override
  String get importTorObfs4 => 'Tor + pontes obfs4';

  @override
  String importedProfiles(int added, int dupes) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '$added perfis importados',
      many: '$added perfis importados',
      one: '$added perfil importado',
    );
    String _temp1 = intl.Intl.pluralLogic(
      dupes,
      locale: localeName,
      other: ', $dupes já existentes',
      many: ', $dupes já existentes',
      one: ', $dupes já existente',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String importNothing(String reason) {
    return 'Nada foi importado: $reason';
  }

  @override
  String importPartial(int added, int failed) {
    return 'Importados $added, com falha $failed';
  }

  @override
  String get subAddTitle => 'Adicionar assinatura';

  @override
  String get subEditTitle => 'Editar assinatura';

  @override
  String get subUrlLabel => 'URL da assinatura';

  @override
  String get subUrlHint =>
      'https://provider.example/sub/… ou nordvpn://<token>';

  @override
  String get subNameLabel => 'Nome (opcional)';

  @override
  String get subNameHelp => 'Padrão: o título do provedor ou o nome do host';

  @override
  String get subAuthLabel => 'Autenticação';

  @override
  String get authNone => 'Nenhuma';

  @override
  String get authBasic => 'Usuário e senha (Basic)';

  @override
  String get authBearer => 'Token Bearer';

  @override
  String get authHeader => 'Cabeçalho personalizado';

  @override
  String get authQuery => 'Token na URL';

  @override
  String get subUsername => 'Usuário';

  @override
  String get subPassword => 'Senha';

  @override
  String get subHeaderName => 'Nome do cabeçalho';

  @override
  String get subHeaderValue => 'Valor do cabeçalho';

  @override
  String get subParamName => 'Nome do parâmetro';

  @override
  String get subToken => 'Token';

  @override
  String get subDownloadLabel => 'Download';

  @override
  String get subDownloadHelp => 'Provedor bloqueado? A VPN ainda pode baixá-la';

  @override
  String get subViaDirect => 'Diretamente';

  @override
  String get subViaAuto => 'Direto, ou pela VPN se bloqueado';

  @override
  String get subViaTunnel => 'Sempre pela VPN (conecte primeiro)';

  @override
  String get subErrUrl =>
      'Digite uma URL de assinatura http(s) (ou nordvpn://<access token>)';

  @override
  String get subErrHeader => 'Digite o nome do cabeçalho';

  @override
  String get subErrToken => 'Digite o token';

  @override
  String get subAddAndDownload => 'Adicionar e baixar';

  @override
  String get subSaveAndRefresh => 'Salvar e atualizar';

  @override
  String subUpdatedToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perfis',
      many: '$count perfis',
      one: '$count perfil',
    );
    return 'Assinatura atualizada: $_temp0';
  }

  @override
  String get flName => 'Nome';

  @override
  String get flServer => 'Servidor';

  @override
  String get flPort => 'Porta';

  @override
  String get flPassword => 'Senha';

  @override
  String get flUsername => 'Usuário';

  @override
  String get flUuid => 'UUID';

  @override
  String get flSecurity => 'Segurança';

  @override
  String get flFlow => 'Flow';

  @override
  String get flCipher => 'Cifra';

  @override
  String get flEncryption => 'Criptografia';

  @override
  String get flAlterId => 'Alter id';

  @override
  String get flTlsServerName => 'Nome do servidor TLS (SNI)';

  @override
  String get flTlsFingerprint => 'Impressão digital TLS';

  @override
  String get flAlpn => 'ALPN';

  @override
  String get flSkipCertCheck => 'Ignorar a verificação do certificado';

  @override
  String get flPinnedCert => 'Certificado fixado (PEM)';

  @override
  String get flRealityPublicKey => 'Chave pública do Reality';

  @override
  String get flRealityShortId => 'Short id do Reality';

  @override
  String get flTransport => 'Transporte';

  @override
  String get flHostHeader => 'Cabeçalho Host';

  @override
  String get flPath => 'Caminho';

  @override
  String get flGrpcService => 'Nome do serviço gRPC';

  @override
  String get flPlugin => 'Plugin';

  @override
  String get flPluginOptions => 'Opções do plugin';

  @override
  String get flObfuscation => 'Ofuscação';

  @override
  String get flObfsPassword => 'Senha de ofuscação';

  @override
  String get flUploadMbps => 'Upload (Mbps)';

  @override
  String get flDownloadMbps => 'Download (Mbps)';

  @override
  String get flCongestion => 'Controle de congestionamento';

  @override
  String get flUdpRelay => 'Modo de retransmissão UDP';

  @override
  String get flUseQuic => 'Usar HTTP/3 (QUIC)';

  @override
  String get flTunnelAddress => 'Seu endereço de túnel';

  @override
  String get flRoutedNetworks => 'Redes roteadas';

  @override
  String get flDnsServers => 'Servidores DNS';

  @override
  String get flMtu => 'MTU';

  @override
  String get flKeepalive => 'Keepalive (segundos)';

  @override
  String get flPrivateKey => 'Chave privada';

  @override
  String get flServerPublicKey => 'Chave pública do servidor';

  @override
  String get flPresharedKey => 'Chave pré-compartilhada';

  @override
  String get flReservedBytes => 'Bytes reservados';

  @override
  String get flAuthDigest => 'Digest de autenticação';

  @override
  String get flCaCert => 'Certificado da CA (PEM)';

  @override
  String get flClientCert => 'Certificado do cliente (PEM)';

  @override
  String get flClientKey => 'Chave do cliente (PEM)';

  @override
  String get flControlWrap => 'Proteção do canal de controle';

  @override
  String get flControlWrapKey => 'Chave do canal de controle';

  @override
  String get flKeyDirection => 'Direção da chave';

  @override
  String get flRemoteCertType => 'Tipo de certificado remoto';

  @override
  String get flVerifyServerName => 'Verificar o nome do servidor';

  @override
  String get flHostKeys => 'Chaves do host';

  @override
  String get flPrivateKeyPem => 'Chave privada (PEM)';

  @override
  String get flKeyPassphrase => 'Frase secreta da chave';

  @override
  String get flBridges => 'Pontes';

  @override
  String get flBridgeLines => 'Linhas de ponte';

  @override
  String get flJc => 'Jc (quantidade de pacotes lixo)';

  @override
  String get flSignaturePacket => 'I1 (pacote de assinatura)';

  @override
  String get hpAuthorizedKeys =>
      'formato authorized_keys; vazio aceita qualquer chave';

  @override
  String get hpDefaultsToServer => 'Padrão: o endereço do servidor';

  @override
  String get hpTorBridges =>
      'Vazio: conecta ao Tor diretamente ou usa as linhas de ponte abaixo';

  @override
  String get hpExampleAddress => 'Por exemplo 10.8.0.2/32';

  @override
  String get hpExamplePlugin => 'Por exemplo shadow-tls ou v2ray-plugin';

  @override
  String get hpHostOrIp => 'Nome do host ou endereço IP';

  @override
  String get hpNeededReality => 'Necessário quando Segurança é reality';

  @override
  String get hpOnlySelfSigned =>
      'Só para servidores com certificado autoassinado que não pode ser fixado';

  @override
  String get hpHysteriaObfs =>
      'salamander para Hysteria 2; a senha de ofuscação para Hysteria 1';

  @override
  String get hpTrustCert =>
      'Confia neste certificado em vez das autoridades do sistema';

  @override
  String get hpWhichBrowser => 'O handshake TLS de qual navegador imitar';

  @override
  String get hpWarpReserved =>
      'Três números, como listados nas configurações do WARP';

  @override
  String get hpOneBridgePerLine =>
      'Uma ponte por linha, como em um torrc sem \"Bridge \"';

  @override
  String get exitTitle => 'Mostrar endereço de saída e país';

  @override
  String get exitHint =>
      'Consulta Cloudflare (1.1.1.1) / api.country.is para obter seu IP e país, também sem conexão.';

  @override
  String exitIpLabel(String ip) {
    return 'IP $ip';
  }

  @override
  String connectedTo(String place) {
    return 'Conectado a $place';
  }

  @override
  String formRequired(String label) {
    return '$label é obrigatório';
  }

  @override
  String formNotNumber(String label) {
    return '$label deve ser um número inteiro';
  }

  @override
  String formNotBool(String label) {
    return '$label deve estar ativado ou desativado';
  }

  @override
  String formBadChoice(String label, String value, String choices) {
    return '$label: $value não está entre $choices';
  }

  @override
  String get formRealityOnlyVless => 'O Reality só está disponível para VLESS';

  @override
  String formUnknownSecurity(String value) {
    return 'Segurança desconhecida: $value';
  }

  @override
  String get formReservedBytes =>
      'Os bytes reservados devem ser números de 0 a 255';

  @override
  String get formRealityKeyRequired =>
      'A chave pública do Reality é obrigatória quando Segurança é Reality';

  @override
  String get importUnsupported =>
      'Isto não é um link de servidor, assinatura ou configuração que o Wardkeep consiga ler';

  @override
  String importUnsupportedScheme(String scheme) {
    return 'Links que começam com $scheme:// não são suportados';
  }

  @override
  String get importXrayServer =>
      'Esta é uma configuração de servidor Xray. Importe-a no servidor (wardkeep-server import xray), não como perfil de cliente';

  @override
  String get subAuthFailed =>
      'A assinatura rejeitou o login. Verifique o usuário, a senha ou o token';

  @override
  String subHttp(String status) {
    return 'O servidor da assinatura respondeu HTTP $status';
  }

  @override
  String get subTooLarge => 'A assinatura é maior que 10 MB';

  @override
  String get subBadUrl => 'Esse não é um endereço de assinatura válido';

  @override
  String get bypassIssueEmptyExpression => 'expressão vazia';

  @override
  String get bypassIssueBadExpression => 'não é uma expressão válida';

  @override
  String get bypassIssueBadName => 'não é um nome válido';

  @override
  String get bypassIssueGeo =>
      'listas geo não são suportadas; liste os domínios ou intervalos';

  @override
  String get bypassIssueBadEntry => 'não é um domínio, endereço ou intervalo';

  @override
  String bypassIssueTooMany(int limit) {
    return 'mais de $limit entradas: o resto é ignorado';
  }

  @override
  String get torStarting => 'Iniciando o Tor';

  @override
  String torBootstrap(int percent) {
    return 'Conectando ao Tor $percent%';
  }

  @override
  String get torCircuit => 'Construindo um circuito do Tor';

  @override
  String torRetry(int attempt, int attempts) {
    return 'Tentando o Tor novamente ($attempt/$attempts)';
  }

  @override
  String get importNoServer =>
      'Nenhum servidor válido foi encontrado neste texto';

  @override
  String importJsonSyntax(String found, int line, int column) {
    return 'Isto não é um JSON válido: caractere inesperado $found na linha $line, coluna $column.';
  }

  @override
  String importJsonEnd(int line, int column) {
    return 'Isto não é um JSON válido: o texto termina cedo demais, na linha $line, coluna $column. Pode faltar um colchete, uma chave ou aspas de fechamento.';
  }

  @override
  String get importJsonNoServer =>
      'Este JSON é válido, mas não contém nenhum servidor proxy. Use uma configuração de cliente com uma saída VLESS, VMess, Trojan, Shadowsocks ou semelhante.';

  @override
  String importJsonNoServerFound(String found) {
    return 'Este JSON é válido, mas não contém nenhum servidor proxy (contém $found). Use uma configuração de cliente com uma saída VLESS, VMess, Trojan, Shadowsocks ou semelhante.';
  }

  @override
  String importTooLarge(int limit) {
    return 'É grande demais para importar (o limite é $limit MB).';
  }

  @override
  String get importFileEmpty => 'O arquivo está vazio.';

  @override
  String get importFileNotText =>
      'O arquivo não é um texto que o Wardkeep consiga ler (parece binário ou está em uma codificação desconhecida). Use um arquivo de texto UTF-8 ou UTF-16.';

  @override
  String get importFileNoPermission =>
      'O Wardkeep não tem permissão para ler este arquivo.';

  @override
  String get importFileMissing =>
      'O arquivo não foi encontrado. Pode ter sido movido ou excluído.';

  @override
  String get importDetails => 'Detalhes';

  @override
  String get importJsonNote =>
      'Uma configuração JSON (Xray, sing-box, SIP008) ou uma lista delas também funciona, como texto ou como arquivo.';

  @override
  String get ipdbTitle => 'Banco de dados de países offline';

  @override
  String get ipdbIntro =>
      'Baixe um banco de dados uma vez e o Wardkeep descobre sozinho o país de um servidor ou endereço, sem consultar um site.';

  @override
  String ipdbSizeNote(String size) {
    return 'Cerca de $size · dados livres (domínio público)';
  }

  @override
  String get ipdbDownload => 'Baixar';

  @override
  String get ipdbContinue => 'Continuar';

  @override
  String get ipdbPause => 'Pausar';

  @override
  String get ipdbUpdate => 'Atualizar';

  @override
  String get ipdbDelete => 'Excluir';

  @override
  String get ipdbDeleteTitle => 'Excluir o banco de dados?';

  @override
  String get ipdbUse => 'Usar o banco de dados';

  @override
  String get ipdbStepV4 => 'IPv4';

  @override
  String get ipdbStepV6 => 'IPv6';

  @override
  String get ipdbStepPrepare => 'Preparar';

  @override
  String get ipdbPreparing => 'Preparando…';

  @override
  String get ipdbReady => 'Pronto';

  @override
  String ipdbStoppedAt(int percent) {
    return 'Parou em $percent%. Continuar retoma exatamente daí.';
  }

  @override
  String ipdbFailed(String reason) {
    return 'Falha no download: $reason';
  }

  @override
  String ipdbReadyLine(String ranges, String size) {
    return '$ranges intervalos · $size';
  }

  @override
  String ipdbVersion(String version, String date) {
    return 'Versão $version · $date';
  }

  @override
  String ipdbLeft(String time) {
    return 'Faltam $time';
  }

  @override
  String get ipdbSource =>
      'Dados: registros regionais de internet e anúncios de ASN (CC0), do projeto ip-location-db.';

  @override
  String get ipdbSubNone => 'Encontre países sem consultar um site';

  @override
  String ipdbSubReady(String size) {
    return 'Ativado · $size';
  }

  @override
  String ipdbSubOff(String size) {
    return 'Desativado · $size';
  }

  @override
  String ipdbSubDownloading(int percent) {
    return 'Baixando $percent%';
  }

  @override
  String ipdbSubStopped(int percent) {
    return 'Parou em $percent%';
  }

  @override
  String get ipdbErrNetwork => 'sem conexão com os servidores de dados';

  @override
  String get ipdbErrMirrors =>
      'os servidores de dados não enviaram o arquivo correto';

  @override
  String get bypassCountriesTitle => 'Países';

  @override
  String get bypassCountriesNone => 'Nenhum país escolhido';

  @override
  String bypassCountriesMore(String names, int count) {
    return '$names +$count';
  }

  @override
  String get bypassCountriesIntro =>
      'O tráfego para os países escolhidos vai direto à internet, sem passar pela VPN. Os intervalos de endereços vêm do banco de dados de países offline.';

  @override
  String get bypassCountriesGetDb => 'Obter o banco de dados de países';

  @override
  String get bypassCountriesSearch => 'Pesquisar países';

  @override
  String get windowMinimize => 'Minimizar';

  @override
  String get windowMaximize => 'Maximizar';

  @override
  String get windowRestore => 'Restaurar';

  @override
  String get windowClose => 'Fechar';

  @override
  String get windowFullScreen => 'Tela cheia';

  @override
  String get windowExitFullScreen => 'Sair da tela cheia';

  @override
  String get globeRecenter => 'Centralizar a Terra';

  @override
  String get bypassCountriesZoneIntro =>
      'Cada país marcado baixa seus intervalos de endereços (alguns quilobytes). O banco de dados offline completo é mais exato e não precisa de download.';

  @override
  String get bypassCountriesDownloading => 'Baixando…';

  @override
  String get bypassCountriesFailed =>
      'Não foi possível baixar. Toque para tentar novamente.';

  @override
  String get bypassCountriesYourServer =>
      'Seu servidor selecionado está aqui: o tráfego dele também ignoraria a VPN.';

  @override
  String get ipv6Title => 'IPv6';

  @override
  String get ipv6Hint =>
      'Desativado: só IPv4 é usado; conexões IPv6 são recusadas, não enviadas fora da VPN.';

  @override
  String get mtuTitle => 'MTU';

  @override
  String get mtuAuto => 'Padrão';

  @override
  String get mtuHelp =>
      'Tamanho do pacote do túnel (somente modo VPN). Tente de 1280 a 1420 se alguns sites travarem na rede móvel. Vazio é o padrão.';

  @override
  String mtuInvalid(int min, int max) {
    return 'Digite um número de $min a $max.';
  }

  @override
  String get trayOpen => 'Abrir o Wardkeep';

  @override
  String get trayQuit => 'Sair';

  @override
  String get traySwitchServer => 'Trocar de servidor';

  @override
  String get keepInTray => 'Continuar na bandeja do sistema';

  @override
  String get keepInTrayHint =>
      'Fechar a janela apenas a oculta. Use “Sair” no menu da bandeja para encerrar o app e a VPN.';

  @override
  String usageUsed(String size) {
    return '$size usados';
  }

  @override
  String get menuResetUsage => 'Zerar uso de dados';

  @override
  String get dnsPickerHelp =>
      'Os nomes de sites são consultados pela VPN no resolvedor que você escolher. O DNSCrypt também comprova que a resposta veio desse resolvedor.';

  @override
  String get dnsDefault => 'Padrão';

  @override
  String get dnsSectionDnscrypt =>
      'DNSCrypt · DNSSEC, sem registros, sem filtragem';

  @override
  String get dnsCustom => 'Personalizado';

  @override
  String get dnsCustomLabel => 'Endereço ou DNS stamp';

  @override
  String get dnsAnonymized => 'DNSCrypt anonimizado';

  @override
  String get dnsAnonymizedHint =>
      'As consultas passam por um relay, então o resolvedor nunca vê de onde vêm';

  @override
  String get dnsAnonymizedNeedsDnscrypt =>
      'Escolha um resolvedor DNSCrypt para usar isto';

  @override
  String get dnsRelay => 'Relay';

  @override
  String get dnsRelayChoose => 'Escolha um relay';

  @override
  String get dnsRelayAutomatic => 'Automático (outro operador)';

  @override
  String get dnsErrAddress =>
      'Use um endereço que comece com https://, tls://, tcp:// ou udp://, ou um stamp sdns://';

  @override
  String get dnsErrDamaged =>
      'Este stamp está danificado ou cortado. Copie-o novamente.';

  @override
  String get dnsErrUnsupported => 'Este tipo de stamp não é compatível';

  @override
  String get dnsErrRelayStamp =>
      'Este é o stamp de um relay, não de um resolvedor';

  @override
  String dnsLine(String resolver) {
    return 'DNS: $resolver';
  }

  @override
  String get dnsLimits =>
      'Isto protege os nomes que você consulta. Não esconde a quais sites você se conecta depois.';

  @override
  String get dnsAnonymizedShort => 'anonimizado';

  @override
  String get flAuthKey => 'Chave de autenticação';

  @override
  String get flControlServer => 'Servidor de controle';

  @override
  String get flDeviceName => 'Nome do dispositivo';

  @override
  String get flExitDevice => 'Dispositivo de saída';

  @override
  String get flUseSubnets => 'Usar as sub-redes de outros dispositivos';

  @override
  String get flTempDevice => 'Dispositivo temporário';

  @override
  String get hpAuthKey =>
      'Uma chave pré-autorizada da página de administração do Tailscale ou criada com headscale preauthkeys create';

  @override
  String get hpControlServer =>
      'Vazio usa o Tailscale; para o Headscale, o endereço dele, como https://hs.example.com';

  @override
  String get hpDeviceName =>
      'O nome deste dispositivo na rede; vazio usa o nome do próprio dispositivo';

  @override
  String get hpExitDevice =>
      'Nome ou endereço do dispositivo cuja conexão de internet usar; vazio alcança só os seus dispositivos';

  @override
  String get hpTempDevice => 'Removido da rede quando fica offline';

  @override
  String get devicesTitle => 'Meus dispositivos';

  @override
  String get devicesNotConnected =>
      'Conecte um perfil Tailscale ou Headscale para ver seus dispositivos.';

  @override
  String get devicesJoining => 'Entrando na rede…';

  @override
  String get devicesLoginNeeded =>
      'A rede não aceitou a chave deste dispositivo. Crie uma nova chave e edite o perfil.';

  @override
  String get devicesEmpty => 'Ainda não há outros dispositivos nesta rede.';

  @override
  String get devicesThisDevice => 'Este dispositivo';

  @override
  String get deviceOnline => 'Online';

  @override
  String get deviceOffline => 'Offline';

  @override
  String deviceLastSeen(String when) {
    return 'Visto pela última vez $when';
  }

  @override
  String get deviceUseAsExit => 'Usar como saída';

  @override
  String get deviceStopExit => 'Parar de usar como saída';

  @override
  String get deviceIsExit => 'Saída em uso';

  @override
  String get devicesExitHint =>
      'Use um dos seus dispositivos como saída: todo o seu tráfego sai pela conexão dele.';

  @override
  String get deviceCopyName => 'Copiar nome';

  @override
  String get deviceCopyAddress => 'Copiar endereço';

  @override
  String get deviceCopied => 'Copiado';

  @override
  String get errMeshExit =>
      'Esse dispositivo não pode ser usado como saída agora. Ele precisa estar online e oferecer a conexão.';

  @override
  String get wnTlsInsecure =>
      'O certificado do servidor não é verificado. Qualquer pessoa no caminho pode ler ou alterar seu tráfego.';

  @override
  String get wnNoTls =>
      'O tráfego não está dentro de TLS. É fácil de reconhecer e pode ser lido pelo caminho.';

  @override
  String get wnVmessLegacy =>
      'VMess é um protocolo antigo e fácil de reconhecer. VLESS com Reality é uma escolha melhor.';

  @override
  String get wnSsPlain =>
      'Sem um plugin como shadow-tls, o tráfego parece bytes aleatórios, e algumas redes bloqueiam esse padrão.';

  @override
  String get wnHysteria1 =>
      'O Hysteria 1 está obsoleto. Use o Hysteria 2 se o servidor suportar.';

  @override
  String get wnDpiVisible =>
      'Este protocolo é fácil de identificar e costuma ser bloqueado em redes rígidas.';

  @override
  String get wnSshVisible => 'Túneis SSH são fáceis de identificar.';

  @override
  String get wnDnsttSlow =>
      'Lento (em geral bem abaixo de 1 Mbit/s) e só TCP. Envia muitas consultas DNS que a rede pode ver. Use quando nada mais funcionar.';

  @override
  String get wnDnsttOpen =>
      'Sem usuário nem senha: qualquer pessoa com este link pode usar o servidor.';

  @override
  String get wnMuxLossy =>
      'A multiplexação junta várias conexões em uma. Um link ruim pode deixar todas lentas.';

  @override
  String get wnFragmentSide =>
      'Fragmentar o handshake ajuda contra alguns filtros, pode falhar em outros e acrescenta atraso.';

  @override
  String get wnEchServer =>
      'Precisa de um servidor com suporte a ECH. Caso contrário, a conexão falha.';

  @override
  String get wnWgChain =>
      'WireGuard dentro de um proxy: se o proxy for lento, o túnel pode travar. O proxy precisa transportar UDP.';

  @override
  String get wnSubUnsigned =>
      'Esta lista não é assinada, então uma alteração não pode ser detectada.';

  @override
  String get choiceOff => 'Desligado';

  @override
  String get flMultiplexing => 'Multiplexação';

  @override
  String get flMuxPadding => 'Preenchimento da multiplexação';

  @override
  String get flMuxMaxConnections => 'Máximo de conexões';

  @override
  String get flMuxMinStreams => 'Mínimo de fluxos por conexão';

  @override
  String get flMuxMaxStreams => 'Máximo de fluxos por conexão';

  @override
  String get hpMultiplexing =>
      'Várias conexões em uma; o servidor precisa permitir. Não com o flow do VLESS';

  @override
  String get hpMuxMaxStreams => 'No lugar dos dois acima';

  @override
  String get flTlsFragment => 'Fragmentar o handshake TLS';

  @override
  String get flTlsRecordFragment => 'Fragmentar os registros TLS';

  @override
  String get flEch => 'Client Hello criptografado (ECH)';

  @override
  String get flEchConfig => 'Configuração ECH (PEM)';

  @override
  String get flEchQueryName => 'Nome de busca do ECH';

  @override
  String get hpTlsFragment =>
      'Divide o primeiro pacote para que um filtro não leia o nome do servidor';

  @override
  String get hpTlsRecordFragment => 'Divide os registros em vez dos pacotes';

  @override
  String get hpEch =>
      'Oculta o nome do servidor; precisa de um servidor com suporte';

  @override
  String get hpEchConfig => 'Vazio: procurado no DNS';

  @override
  String get hpEchQueryName => 'Por padrão, o nome do servidor';

  @override
  String get flWgVia => 'Através de um proxy (link)';

  @override
  String get hpWgVia =>
      'Leva o WireGuard dentro deste proxy, para redes que bloqueiam UDP. O proxy precisa passar UDP';

  @override
  String get subSigned => 'Assinada digitalmente';

  @override
  String get subKeyLabel => 'Chave de assinatura (opcional)';

  @override
  String get subKeyHelp =>
      'A chave pública do provedor. Uma resposta sem assinatura digital válida feita com ela é recusada';

  @override
  String get subBackupLabel => 'Endereços de reserva (opcional)';

  @override
  String get subBackupHelp =>
      'Um por linha. Tentados em ordem quando o primeiro não responde';

  @override
  String get subErrKey =>
      'A chave de assinatura não é uma chave pública válida';

  @override
  String get subUnsigned =>
      'A lista não está assinada digitalmente, mas há uma chave de assinatura, então foi recusada';

  @override
  String get subBadSignature =>
      'A assinatura digital da lista está errada: ela pode ter sido alterada no caminho, ou a chave é antiga';

  @override
  String get subStale =>
      'Esta resposta é mais antiga que a última aceita, por isso foi recusada. Se o provedor restaurou um backup antigo, edite a lista e salve de novo.';

  @override
  String get flTunnelDomain => 'Domínio do túnel';

  @override
  String get flServerKey => 'Chave do servidor';

  @override
  String get flResolvers => 'Resolvedores';

  @override
  String get hpTunnelDomain =>
      'A zona delegada ao servidor do túnel, como t.example.com';

  @override
  String get hpServerKey => '64 dígitos hexadecimais; o servidor o mostra';

  @override
  String get hpResolvers =>
      'Tentados em ordem: udp://IP:port, tls://host:port ou https://host/path';

  @override
  String get hpTunnelLogin =>
      'O login do upstream SOCKS5 do servidor; vazio se não houver';

  @override
  String get scanFind => 'Encontrar resolvedores que funcionam';

  @override
  String get scanBusy => 'Testando resolvedores…';

  @override
  String scanFound(int count) {
    return 'Resolvedores que funcionam: $count';
  }

  @override
  String get scanNone =>
      'Nenhum resolvedor funcionou. Confira o domínio e a chave, e se o servidor está rodando.';

  @override
  String get scanConnected =>
      'Desconecte primeiro: a busca precisa usar a rede diretamente, não a VPN.';

  @override
  String get scanNeedsFields =>
      'Preencha primeiro o domínio do túnel e a chave do servidor.';

  @override
  String get settingsLogging => 'Registros e erros';

  @override
  String get debugLogging => 'Registro de depuração';

  @override
  String get debugLoggingOff => 'Desligado';

  @override
  String debugLoggingUntil(String level, String time) {
    return '$level até $time';
  }

  @override
  String debugLoggingCore(String level, String mode) {
    return 'O núcleo registra: $level (versão $mode)';
  }

  @override
  String get debugLoggingWarning =>
      'O registro de depuração deixa as conexões mais lentas, gasta mais bateria e guarda mais detalhes. Ele se desliga sozinho após 24 horas.';

  @override
  String get logLevelInfo => 'Informação';

  @override
  String get logLevelDebug => 'Depuração';

  @override
  String get logLevelTrace => 'Rastreamento (tudo)';

  @override
  String get notifyErrors => 'Avisar sobre erros';

  @override
  String get notifyErrorsHint =>
      'Quando algo falha e o app não conseguiu resolver: um aviso vermelho no app e uma notificação do sistema com o app em segundo plano';

  @override
  String get logsView => 'Ver registros';

  @override
  String get logsExport => 'Salvar como JSON Lines';

  @override
  String get logsSaved => 'Registro salvo';

  @override
  String get logsLevel => 'Nível';

  @override
  String get logsLevelAll => 'Todos os níveis';

  @override
  String logsConnection(String conn) {
    return 'Conexão $conn';
  }

  @override
  String get logsNoMatch => 'Nenhuma entrada corresponde ao filtro.';

  @override
  String logsDropped(int count, int max) {
    return '$count entradas mais antigas não são mostradas: a página guarda as últimas $max do fluxo do sing-box e do Tor. Os passos da conexão, avisos e erros ficam guardados por mais tempo.';
  }

  @override
  String get errTorExited =>
      'O Tor parou inesperadamente. Conecte de novo; se continuar, veja os registros.';

  @override
  String get errDnsttExited =>
      'O túnel DNS parou inesperadamente. Conecte de novo; se continuar, veja os registros.';

  @override
  String get errEngineFatal =>
      'O motor de conexão parou com um erro. Conecte de novo; se continuar, veja os registros.';

  @override
  String get errPanic =>
      'Algo deu errado dentro do Wardkeep e a conexão foi interrompida. Os registros têm os detalhes.';

  @override
  String get errTorStreamFailed =>
      'O Tor não conseguiu abrir uma conexão com esse site pela rede Tor.';

  @override
  String aboutVersion(String version) {
    return 'Versão $version';
  }

  @override
  String get aboutLicense => 'Licença MIT';

  @override
  String get privacyTitle => 'Política de privacidade';

  @override
  String get privacyIntro =>
      'O Wardkeep não tem conta, anúncios, análises nem relatórios de falhas. Seus desenvolvedores não mantêm nenhum servidor para o qual o app envie relatórios, então nunca recebemos seus dados.';

  @override
  String get privacyDeviceTitle => 'O que fica no seu dispositivo';

  @override
  String get privacyDevice =>
      'Seus servidores (com senhas e chaves), assinaturas, configurações e contadores de tráfego ficam no armazenamento privado do app neste dispositivo. Eles só saem dele quando você os exporta ou compartilha.';

  @override
  String get privacyLogsTitle => 'Registros';

  @override
  String get privacyLogs =>
      'Os registros ficam apenas neste dispositivo. Eles nunca contêm os sites que você visita, endereços IP, nomes de host ou nomes de apps: isso é removido antes de cada registro ser gravado. Você decide se quer copiá-los, salvá-los ou compartilhá-los.';

  @override
  String get privacyAutoTitle => 'O que o app contata por conta própria';

  @override
  String get privacyAutoCheck =>
      'Antes de conectar: uma verificação rápida de que a internet funciona (os DNS públicos da Cloudflare, Google, Quad9 e OpenDNS, e uma consulta dos nomes microsoft.com e apple.com).';

  @override
  String get privacyAutoProbe =>
      'Depois de conectado: uma requisição de teste ao Google (gstatic.com) pela VPN, para verificar se o servidor funciona.';

  @override
  String get privacyAutoExit =>
      '\"Mostrar endereço e país de saída\" (ligado, a menos que você desligue): Cloudflare (1.1.1.1) ou api.country.is, que veem o endereço de onde você se conecta: o seu sem conexão, o do servidor com conexão.';

  @override
  String get privacyAutoDns =>
      'DNS: os nomes são resolvidos pelo servidor DNS que você escolher (Cloudflare por padrão).';

  @override
  String get privacyAskTitle => 'Só quando você pede';

  @override
  String get privacyAskSubs =>
      'As assinaturas que você adiciona, atualizadas a partir do endereço delas (por padrão uma vez por dia).';

  @override
  String get privacyAskIpdb =>
      'O banco de dados de países offline (do jsDelivr ou unpkg) e as listas de endereços dos países que você exclui da VPN (do ipdeny.com ou jsDelivr).';

  @override
  String get privacyAskNord =>
      'A lista de servidores da NordVPN, se você adicionar uma conta NordVPN.';

  @override
  String get privacyAskTor =>
      'O diretório e os relays do Tor, quando você usa o Tor.';

  @override
  String get privacyServersTitle => 'Seus servidores VPN';

  @override
  String get privacyServers =>
      'Seu tráfego passa pelos servidores que você adiciona, e o app os contata para testá-los e usá-los. Os operadores deles podem ver seu tráfego como qualquer provedor de VPN; vale a política de privacidade deles, não esta.';

  @override
  String get privacyPermsTitle => 'Permissões (Android)';

  @override
  String get privacyPermVpn => 'VPN: para encaminhar seu tráfego.';

  @override
  String get privacyPermNotify =>
      'Notificações: para mostrar a conexão e os erros.';

  @override
  String get privacyPermCamera =>
      'Câmera: só enquanto você lê um código QR. A imagem nunca sai do dispositivo e nenhum serviço do Google é usado.';

  @override
  String get privacyPermApps =>
      'A lista de apps instalados: só para escolher apps no túnel dividido.';

  @override
  String get privacyChangesTitle => 'Mudanças e contato';

  @override
  String get privacyChanges =>
      'O Wardkeep é de código aberto (MIT), então tudo isso pode ser verificado no código. Se esta política mudar, a nova versão chega com uma atualização do app. Dúvidas: abra uma issue em github.com/NoobforAl/wardkeep.';

  @override
  String privacyUpdated(String date) {
    return 'Última atualização: $date';
  }

  @override
  String get settingsNetwork => 'Rede';

  @override
  String get settingsRouting => 'Roteamento';

  @override
  String get settingsPrivacy => 'Privacidade';

  @override
  String get menuSelect => 'Selecionar';

  @override
  String selectedCount(int count) {
    return '$count selecionados';
  }

  @override
  String get selectAll => 'Selecionar tudo';

  @override
  String get bulkDeleteTitle => 'Excluir os servidores selecionados?';

  @override
  String bulkDeleteBody(String servers) {
    return '$servers serão removidos deste dispositivo. Um servidor de uma assinatura volta na próxima atualização da assinatura.';
  }

  @override
  String bulkDeletedToast(String servers) {
    return '$servers excluídos';
  }

  @override
  String bulkMovedToast(String servers, String group) {
    return '$servers movidos para $group';
  }

  @override
  String get profilesHintActions =>
      'Toque para escolher um servidor, mantenha pressionado para o menu e arraste a alça para reordenar. A troca em caso de falha segue esta ordem.';

  @override
  String get reorderHandle => 'Arraste para reordenar';

  @override
  String get importScanQrTitle => 'Ler código QR';

  @override
  String get importScanQrHint => 'Aponte a câmera para um código QR';

  @override
  String get importPasteTitle => 'Colar da área de transferência';

  @override
  String get importPasteHint =>
      'Importa o link ou a configuração que você copiou';

  @override
  String get importOpenFileHint =>
      'Um arquivo .conf, .ovpn, .json, .yaml ou .txt';

  @override
  String get importSubscriptionTitle => 'Adicionar assinatura';

  @override
  String get importSubscriptionHint =>
      'Uma URL que mantém uma lista de servidores atualizada';

  @override
  String get importTorHint => 'A rede Tor, direta ou por uma ponte';

  @override
  String get importTextLabel => 'Cole ou digite uma configuração';

  @override
  String get importClipboardEmpty => 'A área de transferência não tem texto.';

  @override
  String get importFormatsTitle => 'Formatos aceitos';

  @override
  String get importFormatsLinks => 'Links de compartilhamento';

  @override
  String get importFormatsSubscriptions =>
      'URLs de assinatura (uma lista de links, em texto ou base64)';

  @override
  String get importFormatsConfigs =>
      'Configurações Xray, sing-box, Clash e SIP008 (JSON ou YAML)';

  @override
  String get importFormatsWireGuard =>
      'Arquivos .conf do WireGuard e AmneziaWG';

  @override
  String get importFormatsOpenVpn => 'Arquivos .ovpn do OpenVPN';

  @override
  String get importFormatsTorBridges => 'Linhas de pontes Tor';

  @override
  String get importRvpnNeedsServer =>
      'Esta é uma chave de servidor rVPN (prekey-bundle.json) sem o endereço do servidor. Leia o código QR do rVPN ou cole o link rvpn:// de rvpn.txt.';

  @override
  String get errRvpnMissing =>
      'O cliente rVPN (wardkeep-rvpn) não está instalado';

  @override
  String get errRvpnHandshake =>
      'O servidor rVPN recusou o handshake: o código QR pode ser antigo (o servidor foi renovado); peça um novo';

  @override
  String get errRvpnUpgrade =>
      'O servidor rVPN não abriu o túnel: o caminho do endereço está errado ou há um proxy no meio';

  @override
  String get errRvpnExited => 'O cliente rVPN parou inesperadamente';

  @override
  String get wnRvpnTcpOnly =>
      'Só TCP: apps que precisam de UDP (chamadas, alguns jogos) não funcionam por ele. Qualquer pessoa com este link pode usar o servidor.';

  @override
  String get flRvpnBundle => 'Chave do servidor (prekey-bundle.json)';

  @override
  String get flFallbackServers => 'Servidores alternativos';

  @override
  String get hpRvpnPath =>
      'O caminho WebSocket secreto do servidor, como /api/v1/ws';

  @override
  String get hpRvpnBundle => 'O conteúdo do prekey-bundle.json do servidor';

  @override
  String get hpRvpnAlt =>
      'Outros nomes do mesmo servidor, tentados em ordem quando o primeiro não responde';

  @override
  String get errRvpnDesktopTun =>
      'O rVPN funciona no modo proxy num computador (e no modo VPN no Android)';

  @override
  String get wnSshNoHostKey =>
      'Nenhuma chave de host foi definida, então qualquer servidor é aceito. Alguém no caminho pode se passar pelo seu e obter sua senha e seu tráfego.';

  @override
  String get wnOvpnNoServerCheck =>
      'A configuração não verifica se o certificado pertence a um servidor. Outro usuário da mesma VPN poderia se passar pelo servidor.';

  @override
  String get wnNoEncryption =>
      'Este perfil não criptografa. Qualquer pessoa no caminho pode ler e alterar seu tráfego.';

  @override
  String get subInsecureRedirect =>
      'O provedor redireciona este link seguro (https) para um inseguro (http), por isso foi recusado. Peça um link correto ao provedor.';

  @override
  String get usageTitle => 'Uso de dados';

  @override
  String get usageToday => 'Hoje';

  @override
  String get usageMonth => 'Este mês';

  @override
  String get usageTotal => 'No total';

  @override
  String get usageAllServers => 'Todos os servidores';

  @override
  String get usageProvider => 'Cota do provedor';

  @override
  String usageLastDays(int days) {
    return 'Últimos $days dias';
  }

  @override
  String get usageNote =>
      'Contado neste dispositivo, enviado e recebido juntos.';

  @override
  String limitLeft(String size) {
    return 'Restam $size';
  }

  @override
  String get limitResetsMidnight => 'reinicia à meia-noite';

  @override
  String limitResetsOn(String date) {
    return 'reinicia em $date';
  }

  @override
  String get limitReached => 'Limite atingido';

  @override
  String get limitNear => 'Quase esgotado';

  @override
  String get limitSet => 'Definir limite de dados';

  @override
  String get limitChange => 'Alterar o limite';

  @override
  String get limitRemove => 'Remover o limite';

  @override
  String get limitAmount => 'Quantidade';

  @override
  String get limitPerDay => 'Por dia';

  @override
  String get limitPerMonth => 'Por mês';

  @override
  String get limitWhenReached => 'Quando o limite for atingido';

  @override
  String get limitStop => 'Parar de usar este servidor';

  @override
  String get limitStopHint =>
      'Outro servidor assume se a troca automática estiver ativada. Caso contrário, a VPN se desconecta e seu tráfego deixa de estar protegido.';

  @override
  String get limitWarn => 'Apenas mostrar';

  @override
  String get limitBadAmount => 'Digite uma quantidade maior que 0';

  @override
  String limitReachedText(String name, String used, String total) {
    return '$name usou $used de $total. “Conectar mesmo assim” suspende o limite até ele reiniciar.';
  }

  @override
  String get limitConnectAnyway => 'Conectar mesmo assim';

  @override
  String get limitPaused => 'Limite suspenso até reiniciar';

  @override
  String limitSwitchedToast(String to, String from) {
    return 'Trocado para $to — $from atingiu o limite de dados';
  }

  @override
  String get errDataLimit =>
      'Este servidor atingiu o limite de dados que você definiu';
}
