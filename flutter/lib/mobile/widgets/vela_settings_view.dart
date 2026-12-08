import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../common.dart';
import '../../common/widgets/audio_input.dart';
import '../../common/widgets/dialog.dart';
import '../../common/widgets/login.dart';
import '../../common/widgets/setting_widgets.dart';
import '../../consts.dart';
import '../../desktop/pages/desktop_keyboard_shortcuts_page.dart';
import '../../desktop/pages/desktop_setting_page.dart';
import '../../models/platform_model.dart';
import '../../models/printer_model.dart';
import '../../models/server_model.dart';
import '../../models/shortcut_model.dart';
import '../ipad_theme.dart';
import '../pages/mobile_keyboard_shortcuts_page.dart';

/// Complete 4-tab macOS-inspired Vela Settings page (iPad & Windows).
/// Retains every non-paid RustDesk setting across General/Account/Input/Recording,
/// Display/Codec/Audio, Security/Permissions/2FA/Whitelist, and Network/Server/Printer.
class VelaSettingsView extends StatefulWidget {
  const VelaSettingsView({Key? key}) : super(key: key);

  @override
  State<VelaSettingsView> createState() => _VelaSettingsViewState();
}

class _VelaSettingsViewState extends State<VelaSettingsView> {
  int _selectedTab = 0; // 0: 常规与外观, 1: 画面与音频, 2: 安全与权限, 3: 网络与服务

  // General & Appearance
  late ThemeMode _themeMode;
  bool _winAutoStart = true;
  bool _enableClipboard = true;
  bool _syncClipboardBetweenSessions = false;
  bool _enableUnicodeInput = false;
  bool _keepAwakeOutgoing = false;
  bool _keepAwakeIncoming = false;
  bool _openNewConnInTabs = true;
  bool _confirmClosingTabs = true;
  bool _askForNoteAtEnd = false;
  bool _showTerminalExtraKeys = false;
  bool _enableRecordSession = true;
  bool _autoRecordIncoming = false;
  bool _autoRecordOutgoing = false;

  // Display, Video & Audio
  String _viewStyle = kRemoteViewStyleAdaptive;
  String _imageQuality = kRemoteImageQualityBalanced;
  String _scrollStyle = kRemoteScrollStyleAuto;
  String _codecPref = 'auto';
  String _keyboardMode = kKeyMapMode;
  bool _enableHwcodec = true;
  bool _enableAbr = true;
  bool _enableDirectxCapture = true;
  bool _useTextureRender = false;
  bool _useD3dRender = false;
  bool _alwaysSoftwareRender = false;
  bool _enableAudio = true;
  bool _removeWallpaper = false;

  // Security & Permissions
  String _accessMode = '';
  bool _enableKeyboard = true;
  bool _enableFileTransfer = true;
  bool _enableCamera = true;
  bool _enableTerminal = true;
  bool _enableTunnel = true;
  bool _enableRemoteRestart = true;
  bool _enableBlockInput = true;
  bool _enablePrivacyMode = true;
  bool _enableRemotePrinter = true;
  bool _allowRemoteConfigMod = false;
  bool _enableDirectIp = true;
  bool _enableLanDiscovery = true;
  bool _allowAutoDisconnect = false;

  // Network & Server
  bool _allowWebSocket = false;
  bool _enableTcpPunch = false;
  bool _enableUdpPunch = false;
  bool _enableIpv6Punch = false;
  bool _enableWebrtc = false;
  bool _enablePortForwardMux = false;
  bool _disableUdp = false;
  bool _allowInsecureTlsFallback = false;

  final TextEditingController _idServerCtrl = TextEditingController();
  final TextEditingController _relayServerCtrl = TextEditingController();
  final TextEditingController _apiServerCtrl = TextEditingController();
  final TextEditingController _keyCtrl = TextEditingController();
  final TextEditingController _directPortCtrl = TextEditingController();
  final TextEditingController _autoDisconnectMinCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadOptions();
    if (isWindows) {
      _loadWinAutoStart();
    }
  }

  Future<void> _loadWinAutoStart() async {
    try {
      final res = await Process.run('sc', ['qc', 'RustDesk']);
      if (res.exitCode == 0) {
        final out = res.stdout.toString();
        final isAuto = out.contains('AUTO_START');
        if (mounted && _winAutoStart != isAuto) {
          setState(() => _winAutoStart = isAuto);
        }
      }
    } catch (_) {}
  }

  Future<void> _setWinAutoStart(bool enable) async {
    final mode = enable ? 'auto' : 'demand';
    try {
      var res = await Process.run('sc', ['config', 'RustDesk', 'start=', mode]);
      if (res.exitCode != 0) {
        // Request UAC elevation when running as standard user
        res = await Process.run('powershell', [
          '-NoProfile',
          '-WindowStyle',
          'Hidden',
          '-Command',
          "Start-Process sc.exe -ArgumentList 'config RustDesk start= $mode' -Verb RunAs -Wait",
        ]);
      }
      await _loadWinAutoStart();
      showToast(_winAutoStart ? '已开启开机自启动（后台系统服务）' : '已切换为手动启动');
    } catch (_) {
      showToast('修改开机自启动失败，请确认已授权管理员权限');
    }
  }

  @override
  void dispose() {
    _idServerCtrl.dispose();
    _relayServerCtrl.dispose();
    _apiServerCtrl.dispose();
    _keyCtrl.dispose();
    _directPortCtrl.dispose();
    _autoDisconnectMinCtrl.dispose();
    super.dispose();
  }

  void _loadOptions() {
    _themeMode = MyTheme.getThemeModePreference();
    _enableClipboard = option2bool(kOptionEnableClipboard,
        bind.mainGetOptionSync(key: kOptionEnableClipboard));
    _syncClipboardBetweenSessions = mainGetLocalBoolOptionSync(
        kOptionAllowSyncClipboardBetweenSessions);
    _enableUnicodeInput = mainGetLocalBoolOptionSync(kOptionAllowUnicodeInput);
    _keepAwakeOutgoing =
        mainGetLocalBoolOptionSync(kOptionKeepAwakeDuringOutgoingSessions);
    _keepAwakeIncoming =
        mainGetBoolOptionSync(kOptionKeepAwakeDuringIncomingSessions);
    _openNewConnInTabs = mainGetLocalBoolOptionSync(kOptionOpenNewConnInTabs);
    _confirmClosingTabs =
        mainGetLocalBoolOptionSync(kOptionEnableConfirmClosingTabs);
    _askForNoteAtEnd =
        mainGetLocalBoolOptionSync(kOptionAllowAskForNoteAtEndOfConnection);
    _showTerminalExtraKeys =
        mainGetLocalBoolOptionSync(kOptionEnableShowTerminalExtraKeys);
    _enableRecordSession = option2bool(kOptionEnableRecordSession,
        bind.mainGetOptionSync(key: kOptionEnableRecordSession));
    _autoRecordIncoming = option2bool(kOptionAllowAutoRecordIncoming,
        bind.mainGetOptionSync(key: kOptionAllowAutoRecordIncoming));
    _autoRecordOutgoing = option2bool(kOptionAllowAutoRecordOutgoing,
        bind.mainGetLocalOption(key: kOptionAllowAutoRecordOutgoing));

    final vs = bind.mainGetUserDefaultOption(key: kOptionViewStyle);
    _viewStyle = vs.isEmpty ? kRemoteViewStyleAdaptive : vs;
    final iq = bind.mainGetUserDefaultOption(key: kOptionImageQuality);
    _imageQuality = iq.isEmpty ? kRemoteImageQualityBalanced : iq;
    final ss = bind.mainGetUserDefaultOption(key: kOptionScrollStyle);
    _scrollStyle = ss.isEmpty ? kRemoteScrollStyleAuto : ss;
    final cp = bind.mainGetUserDefaultOption(key: kOptionCodecPreference);
    _codecPref = cp.isEmpty ? 'auto' : cp;
    final km = bind.mainGetUserDefaultOption(key: kOptionKeyboardMode);
    _keyboardMode = km.isEmpty ? kKeyMapMode : km;

    _enableHwcodec = option2bool(
        kOptionEnableHwcodec, bind.mainGetOptionSync(key: kOptionEnableHwcodec));
    _enableAbr = option2bool(
        kOptionEnableAbr, bind.mainGetOptionSync(key: kOptionEnableAbr));
    _enableDirectxCapture = option2bool(kOptionDirectxCapture,
        bind.mainGetOptionSync(key: kOptionDirectxCapture));
    _useTextureRender = bind.mainGetUseTextureRender();
    _useD3dRender = mainGetLocalBoolOptionSync(kOptionD3DRender);
    _alwaysSoftwareRender =
        mainGetBoolOptionSync(kOptionAllowAlwaysSoftwareRender);
    _enableAudio = option2bool(
        kOptionEnableAudio, bind.mainGetOptionSync(key: kOptionEnableAudio));
    _removeWallpaper = mainGetBoolOptionSync(kOptionAllowRemoveWallpaper);

    _accessMode = bind.mainGetOptionSync(key: kOptionAccessMode);
    _enableKeyboard = mainGetBoolOptionSync(kOptionEnableKeyboard);
    _enableFileTransfer = mainGetBoolOptionSync(kOptionEnableFileTransfer);
    _enableCamera = mainGetBoolOptionSync(kOptionEnableCamera);
    _enableTerminal = mainGetBoolOptionSync(kOptionEnableTerminal);
    _enableTunnel = mainGetBoolOptionSync(kOptionEnableTunnel);
    _enableRemoteRestart = mainGetBoolOptionSync(kOptionEnableRemoteRestart);
    _enableBlockInput = mainGetBoolOptionSync(kOptionEnableBlockInput);
    _enablePrivacyMode = option2bool(kOptionEnablePrivacyMode,
        bind.mainGetOptionSync(key: kOptionEnablePrivacyMode));
    _enableRemotePrinter = mainGetBoolOptionSync(kOptionEnableRemotePrinter);
    _allowRemoteConfigMod =
        mainGetBoolOptionSync(kOptionAllowRemoteConfigModification);

    _enableDirectIp = option2bool(
        kOptionDirectServer, bind.mainGetOptionSync(key: kOptionDirectServer));
    _directPortCtrl.text =
        bind.mainGetOptionSync(key: kOptionDirectAccessPort);
    _enableLanDiscovery = option2bool(kOptionEnableLanDiscovery,
        bind.mainGetOptionSync(key: kOptionEnableLanDiscovery));
    _allowAutoDisconnect = option2bool(kOptionAllowAutoDisconnect,
        bind.mainGetOptionSync(key: kOptionAllowAutoDisconnect));
    _autoDisconnectMinCtrl.text =
        bind.mainGetOptionSync(key: kOptionAutoDisconnectTimeout);

    _allowWebSocket = mainGetBoolOptionSync(kOptionAllowWebSocket);
    _enableTcpPunch = mainGetLocalBoolOptionSync(kOptionEnableTcpPunch);
    _enableUdpPunch = mainGetLocalBoolOptionSync(kOptionEnableUdpPunch);
    _enableIpv6Punch = mainGetLocalBoolOptionSync(kOptionEnableIpv6Punch);
    _enableWebrtc = mainGetLocalBoolOptionSync(kOptionEnableWebrtc);
    _enablePortForwardMux =
        mainGetLocalBoolOptionSync(kOptionEnablePortForwardMux);
    _disableUdp = bind.mainGetOptionSync(key: kOptionDisableUdp) == 'Y';
    _allowInsecureTlsFallback =
        mainGetBoolOptionSync(kOptionAllowInsecureTLSFallback);

    _idServerCtrl.text =
        bind.mainGetOptionSync(key: 'custom-rendezvous-server');
    _relayServerCtrl.text = bind.mainGetOptionSync(key: 'relay-server');
    _apiServerCtrl.text = bind.mainGetOptionSync(key: 'api-server');
    _keyCtrl.text = bind.mainGetOptionSync(key: 'key');
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    await MyTheme.changeDarkMode(mode);
  }

  Future<void> _toggleMainOption(
      String key, bool value, void Function(bool) updateState) async {
    updateState(value);
    await bind.mainSetOption(key: key, value: bool2option(key, value));
    if (key == kOptionEnableHwcodec && value) {
      bind.mainCheckHwcodec();
    }
    if (mounted) setState(() {});
  }

  Future<void> _toggleLocalOption(
      String key, bool value, void Function(bool) updateState) async {
    updateState(value);
    await bind.mainSetLocalOption(key: key, value: bool2option(key, value));
    if (mounted) setState(() {});
  }

  Future<void> _setUserDefault(
      String key, String value, void Function(String) updateState) async {
    updateState(value);
    await bind.mainSetUserDefaultOption(key: key, value: value);
    if (mounted) setState(() {});
  }

  Future<void> _saveServerConfig() async {
    await bind.mainSetOption(
        key: 'custom-rendezvous-server', value: _idServerCtrl.text.trim());
    await bind.mainSetOption(
        key: 'relay-server', value: _relayServerCtrl.text.trim());
    await bind.mainSetOption(
        key: 'api-server', value: _apiServerCtrl.text.trim());
    await bind.mainSetOption(key: 'key', value: _keyCtrl.text.trim());
    showToast('服务器配置已保存并生效');
  }

  Future<void> _importServerFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final raw = data?.text?.trim() ?? '';
    if (raw.isEmpty) {
      showToast('剪贴板为空');
      return;
    }
    try {
      final cfg = ServerConfig.decode(raw);
      setState(() {
        _idServerCtrl.text = cfg.idServer;
        _relayServerCtrl.text = cfg.relayServer;
        _apiServerCtrl.text = cfg.apiServer;
        _keyCtrl.text = cfg.key;
      });
      showToast('已从剪贴板导入服务器配置，请点击保存并应用');
    } catch (_) {
      showToast('剪贴板未识别到有效的服务器配置');
    }
  }

  void _exportServerToClipboard() {
    final encoded = ServerConfig(
      idServer: _idServerCtrl.text.trim(),
      relayServer: _relayServerCtrl.text.trim(),
      apiServer: _apiServerCtrl.text.trim(),
      key: _keyCtrl.text.trim(),
    ).encode();
    Clipboard.setData(ClipboardData(text: encoded));
    showToast('服务器配置已复制到剪贴板');
  }

  Future<void> _showPermanentPasswordDialog(VelaPalette p) async {
    final ctrl1 = TextEditingController();
    final ctrl2 = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: p.cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: p.borderMedium, width: 1),
          ),
          title: Text(
            '设置固定访问密码',
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: SizedBox(
            width: 340,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dialogField(p, ctrl1, '输入新的固定密码（至少 6 位）'),
                const SizedBox(height: 10),
                _dialogField(p, ctrl2, '再次确认密码'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('取消', style: TextStyle(color: p.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: p.accentBlue,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                final pwd = ctrl1.text.trim();
                if (pwd.length < 6) {
                  showToast('密码长度至少需要 6 位');
                  return;
                }
                if (pwd != ctrl2.text.trim()) {
                  showToast('两次输入的密码不一致');
                  return;
                }
                final ok =
                    await bind.mainSetPermanentPasswordWithResult(password: pwd);
                await gFFI.serverModel.updatePasswordModel();
                if (ctx.mounted) Navigator.of(ctx).pop();
                showToast(ok ? '固定访问密码已更新' : '密码保存失败，请确认服务已启动');
              },
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
    ctrl1.dispose();
    ctrl2.dispose();
  }

  Widget _dialogField(
      VelaPalette p, TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      obscureText: true,
      style: TextStyle(color: p.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: p.textMuted, fontSize: 13),
        filled: true,
        fillColor: p.bgMain,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: p.borderHairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: p.borderHairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: p.accentBlue),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = VelaPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.borderHairline, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _tabPill(p, 0, Icons.palette_outlined, '常规与外观'),
                _tabPill(p, 1, Icons.tune_rounded, '画面与音频'),
                _tabPill(p, 2, Icons.shield_outlined, '安全与权限'),
                _tabPill(p, 3, Icons.hub_outlined, '网络与打印'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 28),
            children: _buildActiveTabCards(p),
          ),
        ),
      ],
    );
  }

  Widget _tabPill(VelaPalette p, int index, IconData icon, String label) {
    final active = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? p.accentBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: active ? Colors.white : p.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : p.textSecondary,
                fontSize: 13,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildActiveTabCards(VelaPalette p) {
    switch (_selectedTab) {
      case 0:
        return _buildGeneralTab(p);
      case 1:
        return _buildDisplayAudioTab(p);
      case 2:
        return _buildSecurityTab(p);
      default:
        return _buildNetworkPrinterTab(p);
    }
  }

  // ==================== TAB 0: 常规与外观 ====================
  List<Widget> _buildGeneralTab(VelaPalette p) {
    return [
      _buildGroupCard(
        p: p,
        header: '外观与多语言',
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '界面外观',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '深空灰 / 晨雾白双套毛玻璃主题实时切换',
                        style: TextStyle(color: p.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _segmentedStrip(p, [
                  _segBtn(p, '深色', _themeMode == ThemeMode.dark,
                      () => _setThemeMode(ThemeMode.dark)),
                  _segBtn(p, '浅色', _themeMode == ThemeMode.light,
                      () => _setThemeMode(ThemeMode.light)),
                  _segBtn(p, '跟随系统', _themeMode == ThemeMode.system,
                      () => _setThemeMode(ThemeMode.system)),
                ]),
              ],
            ),
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildLanguageRow(p),
          if (isIOS) ...[
            Divider(height: 1, color: p.borderHairline),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '远控悬浮球配色与玻璃质感',
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '自定义 iPad 远控悬浮球的颜色与毛玻璃通透度',
                          style: TextStyle(color: p.textMuted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ValueListenableBuilder<Color>(
                    valueListenable: VelaOrbStyle.colorNotifier,
                    builder: (ctx, orbColor, _) {
                      VelaOrbStyle.ensureLoaded();
                      return ValueListenableBuilder<double>(
                        valueListenable: VelaOrbStyle.opacityNotifier,
                        builder: (ctx, orbOp, _) {
                          return InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () => showVelaOrbColorPickerDialog(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: p.subtleChipBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: p.borderHairline),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  VelaGlassOrb(
                                    size: 20,
                                    color: orbColor,
                                    opacity: orbOp,
                                    child: const VelaLogoMark(
                                      size: 10,
                                      withBadge: false,
                                      sailColor: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '调色板',
                                    style: TextStyle(
                                      color: p.accentBlue,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
          if (isWindows) ...[
            Divider(height: 1, color: p.borderHairline),
            _buildSwitchRow(
              p: p,
              title: '开机自动启动（后台系统服务）',
              subtitle: '开机自动在后台静默运行，电脑处于锁屏界面也可被 iPad 远程连接',
              value: _winAutoStart,
              onChanged: (v) => _setWinAutoStart(v),
            ),
          ],
        ],
      ),
      if (!bind.isDisableAccount()) ...[
        const SizedBox(height: 16),
        _buildAccountCard(p),
      ],
      const SizedBox(height: 16),
      _buildGroupCard(
        p: p,
        header: '剪贴板、键盘与快捷键',
        children: [
          _buildSwitchRow(
            p: p,
            title: '启用剪贴板共享',
            subtitle: '允许在 iPad 与电脑之间自由复制粘贴文本',
            value: _enableClipboard,
            onChanged: (v) => _toggleMainOption(
                kOptionEnableClipboard, v, (nv) => _enableClipboard = nv),
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '跨会话同步剪贴板',
            subtitle: '多台设备同时连接时自动同步剪贴板内容',
            value: _syncClipboardBetweenSessions,
            onChanged: (v) => _toggleLocalOption(
                kOptionAllowSyncClipboardBetweenSessions,
                v,
                (nv) => _syncClipboardBetweenSessions = nv),
          ),
          if (isWindows) ...[
            Divider(height: 1, color: p.borderHairline),
            _buildSwitchRow(
              p: p,
              title: '启用 Unicode 输入',
              subtitle: '解决跨语言输入法或特殊符号输入异常',
              value: _enableUnicodeInput,
              onChanged: (v) => _toggleLocalOption(kOptionAllowUnicodeInput, v,
                  (nv) => _enableUnicodeInput = nv),
            ),
          ],
          Divider(height: 1, color: p.borderHairline),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '默认键盘映射模式',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '物理妙控键盘或外接键盘按键传递策略',
                        style: TextStyle(color: p.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                _segmentedStrip(p, [
                  _segBtn(
                    p,
                    '映射',
                    _keyboardMode == kKeyMapMode,
                    () => _setUserDefault(kOptionKeyboardMode, kKeyMapMode,
                        (v) => _keyboardMode = v),
                  ),
                  _segBtn(
                    p,
                    '转换',
                    _keyboardMode == kKeyTranslateMode,
                    () => _setUserDefault(kOptionKeyboardMode,
                        kKeyTranslateMode, (v) => _keyboardMode = v),
                  ),
                  _segBtn(
                    p,
                    '传统',
                    _keyboardMode == kKeyLegacyMode,
                    () => _setUserDefault(kOptionKeyboardMode, kKeyLegacyMode,
                        (v) => _keyboardMode = v),
                  ),
                ]),
              ],
            ),
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildShortcutsRows(p),
          if (!isDesktop) ...[
            Divider(height: 1, color: p.borderHairline),
            _buildSwitchRow(
              p: p,
              title: '远程终端显示扩展按键栏',
              subtitle: '在 iPad 远程 SSH 终端顶部显示 Ctrl / Esc / Tab 等快捷按键',
              value: _showTerminalExtraKeys,
              onChanged: (v) => _toggleLocalOption(
                  kOptionEnableShowTerminalExtraKeys,
                  v,
                  (nv) => _showTerminalExtraKeys = nv),
            ),
          ],
        ],
      ),
      const SizedBox(height: 16),
      _buildGroupCard(
        p: p,
        header: '会话保活、窗口与录屏',
        children: [
          _buildSwitchRow(
            p: p,
            title: '主动远控期间保持屏幕常亮 / 防休眠',
            subtitle: '控制远程设备时防止本机自动息屏休眠',
            value: _keepAwakeOutgoing,
            onChanged: (v) => _toggleLocalOption(
                kOptionKeepAwakeDuringOutgoingSessions,
                v,
                (nv) => _keepAwakeOutgoing = nv),
          ),
          if (isWindows) ...[
            Divider(height: 1, color: p.borderHairline),
            _buildSwitchRow(
              p: p,
              title: '被远控期间防止电脑休眠',
              subtitle: '有传入远程连接时保持系统唤醒状态',
              value: _keepAwakeIncoming,
              onChanged: (v) => _toggleMainOption(
                  kOptionKeepAwakeDuringIncomingSessions,
                  v,
                  (nv) => _keepAwakeIncoming = nv),
            ),
            Divider(height: 1, color: p.borderHairline),
            _buildSwitchRow(
              p: p,
              title: '在新标签页打开远程连接',
              subtitle: '关闭后每次连接将开启独立远程窗口',
              value: _openNewConnInTabs,
              onChanged: (v) => _toggleLocalOption(kOptionOpenNewConnInTabs, v,
                  (nv) => _openNewConnInTabs = nv),
            ),
            Divider(height: 1, color: p.borderHairline),
            _buildSwitchRow(
              p: p,
              title: '关闭多个远程标签页前向我确认',
              subtitle: '防止误触一次性断开多个活动会话',
              value: _confirmClosingTabs,
              onChanged: (v) => _toggleLocalOption(
                  kOptionEnableConfirmClosingTabs,
                  v,
                  (nv) => _confirmClosingTabs = nv),
            ),
          ],
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '允许录制会话',
            subtitle: '允许在远控过程中录制操作视频',
            value: _enableRecordSession,
            onChanged: (v) => _toggleMainOption(kOptionEnableRecordSession, v,
                (nv) => _enableRecordSession = nv),
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '自动录制传入会话',
            subtitle: '作为被控端被连接时自动开始录屏',
            value: _autoRecordIncoming,
            onChanged: (v) => _toggleMainOption(kOptionAllowAutoRecordIncoming,
                v, (nv) => _autoRecordIncoming = nv),
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '自动录制传出会话',
            subtitle: '主动发起远程控制时自动开始录屏',
            value: _autoRecordOutgoing,
            onChanged: (v) => _toggleLocalOption(kOptionAllowAutoRecordOutgoing,
                v, (nv) => _autoRecordOutgoing = nv),
          ),
          if (isDesktop) ...[
            Divider(height: 1, color: p.borderHairline),
            _buildRecordDirectoryRow(p),
          ],
        ],
      ),
    ];
  }

  Widget _buildLanguageRow(VelaPalette p) {
    return futureBuilder(
      future: bind.mainGetLangs(),
      hasData: (raw) {
        final List<dynamic> langsList = jsonDecode(raw as String);
        final Map<String, String> langsMap = {
          defaultOptionLang: '跟随系统默认',
          for (final item in langsList) item[0] as String: item[1] as String,
        };
        String currentKey = bind.mainGetLocalOption(key: kCommConfKeyLang);
        if (!langsMap.containsKey(currentKey)) {
          currentKey = defaultOptionLang;
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '界面语言',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '切换客户端菜单与提示文本语言',
                      style: TextStyle(color: p.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: p.bgMain,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: p.borderHairline),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: currentKey,
                    dropdownColor: p.cardBg,
                    style: TextStyle(color: p.textPrimary, fontSize: 13),
                    items: langsMap.entries
                        .map((e) => DropdownMenuItem<String>(
                              value: e.key,
                              child: Text(e.value),
                            ))
                        .toList(),
                    onChanged: (key) async {
                      if (key == null) return;
                      await bind.mainSetLocalOption(
                          key: kCommConfKeyLang, value: key);
                      reloadAllWindows();
                      bind.mainChangeLanguage(lang: key);
                      if (mounted) setState(() {});
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAccountCard(VelaPalette p) {
    return _buildGroupCard(
      p: p,
      header: '账户与地址簿同步（支持自建 API 服务器）',
      children: [
        Obx(() {
          final loggedIn = gFFI.userModel.userName.value.isNotEmpty;
          final displayName = loggedIn
              ? '${gFFI.userModel.displayNameOrUserName} (@${gFFI.userModel.userName.value})'
              : '未登录账户';
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        loggedIn
                            ? '已开启跨设备地址簿与标签云同步'
                            : '登录后可在 iPad 与电脑间同步「我的设备」地址簿',
                        style: TextStyle(color: p.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                _actionBtn(
                  p: p,
                  label: loggedIn ? '退出登录' : '登录账户',
                  danger: loggedIn,
                  onTap: () {
                    if (loggedIn) {
                      logOutConfirmDialog();
                    } else {
                      loginDialog();
                    }
                  },
                ),
              ],
            ),
          );
        }),
        Divider(height: 1, color: p.borderHairline),
        _buildSwitchRow(
          p: p,
          title: '连接结束时提示填写会话备注',
          subtitle: '断开远控后快捷记录本次操作备注',
          value: _askForNoteAtEnd,
          onChanged: (v) async {
            if (v && !gFFI.userModel.isLogin) {
              final res = await loginDialog();
              if (res != true) return;
            }
            await mainSetLocalBoolOption(
                kOptionAllowAskForNoteAtEndOfConnection, v);
            if (mounted) setState(() => _askForNoteAtEnd = v);
          },
        ),
      ],
    );
  }

  Widget _buildShortcutsRows(VelaPalette p) {
    final enabled = ShortcutModel.isEnabled();
    final passThrough = ShortcutModel.isPassThrough();
    return Column(
      children: [
        _buildSwitchRow(
          p: p,
          title: '启用远程会话本地快捷键',
          subtitle: '支持自定义切换全屏、显示工具栏等本地组合键',
          value: enabled,
          onChanged: (v) async {
            await ShortcutModel.setEnabled(v);
            if (mounted) setState(() {});
          },
        ),
        if (enabled) ...[
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '将快捷键同时透传给被控电脑',
            subtitle: '触发本地快捷键后仍将按键发送至远程系统',
            value: passThrough,
            onChanged: (v) async {
              await ShortcutModel.setPassThrough(v);
              if (mounted) setState(() {});
            },
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildActionRow(
            p: p,
            title: '自定义远程快捷键绑定',
            subtitle: '查看、修改或重置全部快捷键组合',
            buttonText: '配置快捷键',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => isDesktop
                      ? const DesktopKeyboardShortcutsPage()
                      : const MobileKeyboardShortcutsPage(),
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildRecordDirectoryRow(VelaPalette p) {
    final userDir = bind.mainVideoSaveDirectory(root: false);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '录屏文件保存目录',
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                GestureDetector(
                  onTap: () async {
                    if (await Directory(userDir).exists()) {
                      launchUrl(Uri.file(userDir));
                    }
                  },
                  child: Text(
                    userDir,
                    style: TextStyle(
                      color: p.accentBlue,
                      fontSize: 12,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _actionBtn(
            p: p,
            label: '更改目录',
            onTap: () async {
              String? initialDir;
              if (await Directory(userDir).exists()) {
                initialDir = userDir;
              }
              final selected = await FilePicker.platform
                  .getDirectoryPath(initialDirectory: initialDir);
              if (selected != null) {
                await bind.mainSetLocalOption(
                    key: kOptionVideoSaveDirectory, value: selected);
                if (mounted) setState(() {});
              }
            },
          ),
        ],
      ),
    );
  }

  // ==================== TAB 1: 画面与音频 ====================
  List<Widget> _buildDisplayAudioTab(VelaPalette p) {
    return [
      _buildGroupCard(
        p: p,
        header: '默认画面比例与画质预设',
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '默认画面缩放方式',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '新建远程连接时的画面铺满策略',
                        style: TextStyle(color: p.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                _segmentedStrip(p, [
                  _segBtn(
                    p,
                    '自适应铺满',
                    _viewStyle == kRemoteViewStyleAdaptive,
                    () => _setUserDefault(kOptionViewStyle,
                        kRemoteViewStyleAdaptive, (v) => _viewStyle = v),
                  ),
                  _segBtn(
                    p,
                    '原始 1:1',
                    _viewStyle == kRemoteViewStyleOriginal,
                    () => _setUserDefault(kOptionViewStyle,
                        kRemoteViewStyleOriginal, (v) => _viewStyle = v),
                  ),
                ]),
              ],
            ),
          ),
          Divider(height: 1, color: p.borderHairline),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '默认画质与帧率档位',
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '可选自动档位或手动拉满码率与 60/120FPS 帧率',
                            style: TextStyle(color: p.textMuted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    _segmentedStrip(p, [
                      _segBtn(
                        p,
                        '最佳画质',
                        _imageQuality == kRemoteImageQualityBest,
                        () => _setUserDefault(kOptionImageQuality,
                            kRemoteImageQualityBest, (v) => _imageQuality = v),
                      ),
                      _segBtn(
                        p,
                        '平衡',
                        _imageQuality == kRemoteImageQualityBalanced,
                        () => _setUserDefault(
                            kOptionImageQuality,
                            kRemoteImageQualityBalanced,
                            (v) => _imageQuality = v),
                      ),
                      _segBtn(
                        p,
                        '极速响应',
                        _imageQuality == kRemoteImageQualityLow,
                        () => _setUserDefault(kOptionImageQuality,
                            kRemoteImageQualityLow, (v) => _imageQuality = v),
                      ),
                      _segBtn(
                        p,
                        '自定义',
                        _imageQuality == kRemoteImageQualityCustom,
                        () => _setUserDefault(
                            kOptionImageQuality,
                            kRemoteImageQualityCustom,
                            (v) => _imageQuality = v),
                      ),
                    ]),
                  ],
                ),
                if (_imageQuality == kRemoteImageQualityCustom) ...[
                  const SizedBox(height: 10),
                  customImageQualitySetting(),
                ],
              ],
            ),
          ),
          if (isDesktop) ...[
            Divider(height: 1, color: p.borderHairline),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '超出窗口时默认滚动方式',
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '1:1 原始比例下远端画面大于窗口时的视野移动模式',
                          style: TextStyle(color: p.textMuted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  _segmentedStrip(p, [
                    _segBtn(
                      p,
                      '自动跟随',
                      _scrollStyle == kRemoteScrollStyleAuto,
                      () => _setUserDefault(kOptionScrollStyle,
                          kRemoteScrollStyleAuto, (v) => _scrollStyle = v),
                    ),
                    _segBtn(
                      p,
                      '滚动条',
                      _scrollStyle == kRemoteScrollStyleBar,
                      () => _setUserDefault(kOptionScrollStyle,
                          kRemoteScrollStyleBar, (v) => _scrollStyle = v),
                    ),
                    _segBtn(
                      p,
                      '边缘触发',
                      _scrollStyle == kRemoteScrollStyleEdge,
                      () => _setUserDefault(kOptionScrollStyle,
                          kRemoteScrollStyleEdge, (v) => _scrollStyle = v),
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 16),
      _buildGroupCard(
        p: p,
        header: '视频编码与硬件渲染',
        children: [
          _buildSwitchRow(
            p: p,
            title: '硬件编解码加速 (H.265 / H.264 / AV1)',
            subtitle: '优先调用电脑独显/核显与 iPad M1 媒体引擎，显著降低延迟',
            value: _enableHwcodec,
            onChanged: (v) => _toggleMainOption(
                kOptionEnableHwcodec, v, (nv) => _enableHwcodec = nv),
          ),
          Divider(height: 1, color: p.borderHairline),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '首选视频编码格式',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'M1 iPad + RTX 3060 推荐保持自动或 H265',
                        style: TextStyle(color: p.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                _segmentedStrip(p, [
                  for (final item in const [
                    ('自动', 'auto'),
                    ('H265', 'h265'),
                    ('H264', 'h264'),
                    ('AV1', 'av1'),
                    ('VP9', 'vp9'),
                    ('VP8', 'vp8'),
                  ])
                    _segBtn(
                      p,
                      item.$1,
                      _codecPref == item.$2,
                      () => _setUserDefault(kOptionCodecPreference, item.$2,
                          (v) => _codecPref = v),
                    ),
                ]),
              ],
            ),
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '自适应码率 (ABR)',
            subtitle: '网络波动时动态平衡画面清晰度与跟手帧率',
            value: _enableAbr,
            onChanged: (v) => _toggleMainOption(
                kOptionEnableAbr, v, (nv) => _enableAbr = nv),
          ),
          if (isWindows) ...[
            Divider(height: 1, color: p.borderHairline),
            _buildSwitchRow(
              p: p,
              title: 'DirectX (DXGI) 高速画面采集',
              subtitle: 'Windows 下优先通过显卡通道低开销抓取桌面',
              value: _enableDirectxCapture,
              onChanged: (v) => _toggleMainOption(kOptionDirectxCapture, v,
                  (nv) => _enableDirectxCapture = nv),
            ),
            Divider(height: 1, color: p.borderHairline),
            _buildSwitchRow(
              p: p,
              title: '使用纹理渲染 (Texture Render)',
              subtitle: '提升桌面客户端解码渲染流畅度',
              value: _useTextureRender,
              onChanged: (v) async {
                setState(() => _useTextureRender = v);
                await bind.mainSetLocalOption(
                    key: kOptionTextureRender, value: v ? 'Y' : 'N');
              },
            ),
            Divider(height: 1, color: p.borderHairline),
            _buildSwitchRow(
              p: p,
              title: '使用 D3D 硬件渲染',
              subtitle: 'Windows 下启用 Direct3D 画面合成',
              value: _useD3dRender,
              onChanged: (v) => _toggleLocalOption(
                  kOptionD3DRender, v, (nv) => _useD3dRender = nv),
            ),
          ],
          if (isLinux) ...[
            Divider(height: 1, color: p.borderHairline),
            _buildSwitchRow(
              p: p,
              title: '始终使用软件渲染',
              subtitle: '仅在显卡驱动出现黑屏或花屏时开启',
              value: _alwaysSoftwareRender,
              onChanged: (v) => _toggleMainOption(
                  kOptionAllowAlwaysSoftwareRender,
                  v,
                  (nv) => _alwaysSoftwareRender = nv),
            ),
          ],
        ],
      ),
      const SizedBox(height: 16),
      _buildGroupCard(
        p: p,
        header: '音频设备与被控显示',
        children: [
          _buildSwitchRow(
            p: p,
            title: '允许传输被控电脑声音',
            subtitle: '将电脑端系统声音实时传回主控端播放',
            value: _enableAudio,
            onChanged: (v) => _toggleMainOption(
                kOptionEnableAudio, v, (nv) => _enableAudio = nv),
          ),
          if (isDesktop) ...[
            AudioInput(
              isCm: false,
              isVoiceCall: false,
              builder: (devices, currentDevice, setDevice) {
                final selected =
                    devices.contains(currentDevice) ? currentDevice : devices.first;
                return Column(
                  children: [
                    Divider(height: 1, color: p.borderHairline),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '音频采集输入源',
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '默认采集系统音频，也可切换麦克风',
                                  style: TextStyle(
                                      color: p.textMuted, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: p.bgMain,
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(color: p.borderHairline),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selected,
                                dropdownColor: p.cardBg,
                                style: TextStyle(
                                    color: p.textPrimary, fontSize: 13),
                                items: devices
                                    .map((d) => DropdownMenuItem<String>(
                                          value: d,
                                          child: Text(d),
                                        ))
                                    .toList(),
                                onChanged: (val) {
                                  if (val == null) return;
                                  setDevice(val);
                                  setState(() {});
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '接受远控会话时自动隐藏桌面壁纸',
            subtitle: '弱网环境下减少静态背景带宽占用',
            value: _removeWallpaper,
            onChanged: (v) => _toggleMainOption(kOptionAllowRemoveWallpaper, v,
                (nv) => _removeWallpaper = nv),
          ),
          ..._buildPrivacyImplRows(p),
        ],
      ),
      const SizedBox(height: 16),
      _buildOtherDefaultOptionsCard(p),
    ];
  }

  List<Widget> _buildPrivacyImplRows(VelaPalette p) {
    if (!isWindows) return const [];
    try {
      final List<dynamic> impls =
          jsonDecode(bind.mainSupportedPrivacyModeImpls());
      if (impls.length < 2) return const [];
      const key = 'privacy-mode-impl-key';
      String current = bind.mainGetOptionSync(key: key);
      if (current.isEmpty) {
        current = bind.mainDefaultPrivacyModeImpl();
      }
      return [
        Divider(height: 1, color: p.borderHairline),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Windows 默认隐私屏实现方案',
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '模式 1（推荐）：保持当前 2304×1600 原生比例直接黑屏防窥；模式 2：切换虚拟显示器',
                style: TextStyle(color: p.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: impls.map((raw) {
                  final pair = raw as List<dynamic>;
                  final implKey = pair[0] as String;
                  final implLabel = translate(pair[1] as String);
                  final active = current == implKey;
                  return ChoiceChip(
                    label: Text(implLabel),
                    selected: active,
                    selectedColor: p.accentBlue,
                    backgroundColor: p.bgMain,
                    labelStyle: TextStyle(
                      color: active ? Colors.white : p.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                    onSelected: (_) async {
                      await bind.mainSetOption(key: key, value: implKey);
                      if (mounted) setState(() {});
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ];
    } catch (_) {
      return const [];
    }
  }

  Widget _buildOtherDefaultOptionsCard(VelaPalette p) {
    final items = otherDefaultSettings();
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final label = translate(items[i].$1);
      final key = items[i].$2;
      final checked = getOtherDefaultSettingOption(key) == 'Y';
      final readOnly = isOtherDefaultSettingReadOnly(key);
      if (i > 0) {
        children.add(Divider(height: 1, color: p.borderHairline));
      }
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: readOnly ? p.textMuted : p.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Switch.adaptive(
                value: checked,
                activeColor: p.accentBlue,
                onChanged: readOnly
                    ? null
                    : (b) async {
                        await setOtherDefaultSettingOption(
                          key,
                          b
                              ? 'Y'
                              : (key == kOptionEnableFileCopyPaste
                                  ? 'N'
                                  : defaultOptionNo),
                        );
                        if (mounted) setState(() {});
                      },
              ),
            ],
          ),
        ),
      );
    }
    return _buildGroupCard(
      p: p,
      header: '新建远程连接的默认开关偏好',
      children: children,
    );
  }

  // ==================== TAB 2: 安全与权限 ====================
  List<Widget> _buildSecurityTab(VelaPalette p) {
    final bool? permFakeValue = _accessMode == 'full'
        ? true
        : (_accessMode == 'view' ? false : null);

    final lockAfterEnd =
        getOtherDefaultSettingOption(kOptionLockAfterSessionEnd) == 'Y';
    final autoPrivacy = getOtherDefaultSettingOption(kOptionPrivacyMode) == 'Y';

    return [
      _buildGroupCard(
        p: p,
        header: '无人值守防窥与自动锁屏',
        children: [
          _buildSwitchRow(
            p: p,
            title: '断开远控后自动锁定电脑屏幕',
            subtitle: '远程会话结束时自动触发 Windows 锁屏，保护桌面隐私',
            value: lockAfterEnd,
            onChanged: (v) async {
              await setOtherDefaultSettingOption(
                  kOptionLockAfterSessionEnd, v ? 'Y' : defaultOptionNo);
              if (mounted) setState(() {});
            },
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '连接成功后默认自动开启隐私屏',
            subtitle: '每次连上电脑自动触发黑屏防窥（无需每次手动点击工具栏）',
            value: autoPrivacy,
            onChanged: (v) async {
              await setOtherDefaultSettingOption(
                  kOptionPrivacyMode, v ? 'Y' : defaultOptionNo);
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      const SizedBox(height: 16),
      if (isWindows) ...[
        ChangeNotifierProvider.value(
          value: gFFI.serverModel,
          child: Consumer<ServerModel>(
            builder: (context, model, _) {
              final approveMode = [
                'password',
                'click',
                defaultOptionApproveMode,
              ].contains(model.approveMode)
                  ? model.approveMode
                  : defaultOptionApproveMode;
              final usePassword = approveMode != 'click';
              final tmpEnabled =
                  model.verificationMethod != kUsePermanentPassword;
              return _buildGroupCard(
                p: p,
                header: '会话批准、访问密码与双重认证 (2FA)',
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '传入连接批准方式',
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '允许通过密码免确认直连、仅手动点击接受或两者皆可',
                                style:
                                    TextStyle(color: p.textMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        _segmentedStrip(p, [
                          _segBtn(
                            p,
                            '密码直连',
                            approveMode == 'password',
                            () => model.setApproveMode('password'),
                          ),
                          _segBtn(
                            p,
                            '手动点击',
                            approveMode == 'click',
                            () => model.setApproveMode('click'),
                          ),
                          _segBtn(
                            p,
                            '密码或点击',
                            approveMode == defaultOptionApproveMode,
                            () =>
                                model.setApproveMode(defaultOptionApproveMode),
                          ),
                        ]),
                      ],
                    ),
                  ),
                  if (usePassword) ...[
                    Divider(height: 1, color: p.borderHairline),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '允许使用的密码类型',
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '选择一次性动态密码、固定密码或同时生效',
                                  style: TextStyle(
                                      color: p.textMuted, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          _segmentedStrip(p, [
                            _segBtn(
                              p,
                              '一次性',
                              model.verificationMethod == kUseTemporaryPassword,
                              () async {
                                await model.setVerificationMethod(
                                    kUseTemporaryPassword);
                                await model.updatePasswordModel();
                              },
                            ),
                            _segBtn(
                              p,
                              '固定密码',
                              model.verificationMethod == kUsePermanentPassword,
                              () async {
                                await model.setVerificationMethod(
                                    kUsePermanentPassword);
                                await model.updatePasswordModel();
                              },
                            ),
                            _segBtn(
                              p,
                              '两者并用',
                              model.verificationMethod == kUseBothPasswords,
                              () async {
                                await model
                                    .setVerificationMethod(kUseBothPasswords);
                                await model.updatePasswordModel();
                              },
                            ),
                          ]),
                        ],
                      ),
                    ),
                    if (tmpEnabled) ...[
                      Divider(height: 1, color: p.borderHairline),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '一次性密码位数',
                                    style: TextStyle(
                                      color: p.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '动态密码字符长度（6 / 8 / 10 位）',
                                    style: TextStyle(
                                        color: p.textMuted, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            _segmentedStrip(p, [
                              for (final len in const ['6', '8', '10'])
                                _segBtn(
                                  p,
                                  '$len 位',
                                  model.temporaryPasswordLength == len,
                                  () async {
                                    await model.setTemporaryPasswordLength(len);
                                    await model.updatePasswordModel();
                                  },
                                ),
                            ]),
                          ],
                        ),
                      ),
                      Divider(height: 1, color: p.borderHairline),
                      _buildSwitchRow(
                        p: p,
                        title: '使用纯数字一次性密码',
                        subtitle: '方便在移动端数字小键盘快速输入',
                        value: model.allowNumericOneTimePassword,
                        onChanged: (_) =>
                            model.switchAllowNumericOneTimePassword(),
                      ),
                    ],
                    Divider(height: 1, color: p.borderHairline),
                    _buildActionRow(
                      p: p,
                      title: '设置固定（永久）访问密码',
                      subtitle: '设置后 iPad 记住一次即可随时一键免输密码直连',
                      buttonText: '修改密码',
                      onTap: () => _showPermanentPasswordDialog(p),
                    ),
                  ],
                  Divider(height: 1, color: p.borderHairline),
                  _build2faRows(p),
                  Divider(height: 1, color: p.borderHairline),
                  _buildActionRow(
                    p: p,
                    title: '自定义本机设备 ID',
                    subtitle: '支持修改本机在自建服务器上的设备编号',
                    buttonText: '修改 ID',
                    onTap: changeIdDialog,
                  ),
                  if (bind.mainIsInstalled()) ...[
                    Divider(height: 1, color: p.borderHairline),
                    _buildActionRow(
                      p: p,
                      title: '配置安全解锁 PIN 码',
                      subtitle: bind.mainGetUnlockPin().isNotEmpty
                          ? '已设置设置页保护 PIN 码'
                          : '未设置 PIN 码（可选）',
                      buttonText: '设置 PIN',
                      onTap: () {
                        changeUnlockPinDialog(bind.mainGetUnlockPin(), () {
                          if (mounted) setState(() {});
                        });
                      },
                    ),
                  ],
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        _buildGroupCard(
          p: p,
          header: '被控端细粒度功能权限',
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '被控权限总预设',
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '可一键设为完全访问、仅观看屏幕或按下方开关逐项定制',
                          style: TextStyle(color: p.textMuted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  _segmentedStrip(p, [
                    _segBtn(p, '自定义', _accessMode.isEmpty, () async {
                      await bind.mainSetOption(
                          key: kOptionAccessMode, value: '');
                      setState(() => _accessMode = '');
                    }),
                    _segBtn(p, '完全控制', _accessMode == 'full', () async {
                      await bind.mainSetOption(
                          key: kOptionAccessMode, value: 'full');
                      setState(() => _accessMode = 'full');
                    }),
                    _segBtn(p, '仅共享画面', _accessMode == 'view', () async {
                      await bind.mainSetOption(
                          key: kOptionAccessMode, value: 'view');
                      setState(() => _accessMode = 'view');
                    }),
                  ]),
                ],
              ),
            ),
            Divider(height: 1, color: p.borderHairline),
            _permRow(p, '允许键盘与鼠标控制', kOptionEnableKeyboard, _enableKeyboard,
                permFakeValue, (v) => _enableKeyboard = v),
            Divider(height: 1, color: p.borderHairline),
            _permRow(p, '允许文件传输', kOptionEnableFileTransfer,
                _enableFileTransfer, permFakeValue, (v) => _enableFileTransfer = v),
            Divider(height: 1, color: p.borderHairline),
            _permRow(p, '允许查看摄像头', kOptionEnableCamera, _enableCamera,
                permFakeValue, (v) => _enableCamera = v),
            Divider(height: 1, color: p.borderHairline),
            _permRow(p, '允许打开远程终端', kOptionEnableTerminal, _enableTerminal,
                permFakeValue, (v) => _enableTerminal = v),
            Divider(height: 1, color: p.borderHairline),
            _permRow(p, '允许 TCP 端口转发隧道', kOptionEnableTunnel, _enableTunnel,
                permFakeValue, (v) => _enableTunnel = v),
            Divider(height: 1, color: p.borderHairline),
            _permRow(p, '允许远程重启电脑', kOptionEnableRemoteRestart,
                _enableRemoteRestart, permFakeValue,
                (v) => _enableRemoteRestart = v),
            Divider(height: 1, color: p.borderHairline),
            _permRow(p, '允许锁定/屏蔽本机物理键鼠输入', kOptionEnableBlockInput,
                _enableBlockInput, permFakeValue, (v) => _enableBlockInput = v),
            Divider(height: 1, color: p.borderHairline),
            _permRow(p, '允许开启隐私屏模式', kOptionEnablePrivacyMode,
                _enablePrivacyMode, permFakeValue, (v) => _enablePrivacyMode = v),
            Divider(height: 1, color: p.borderHairline),
            _permRow(p, '允许远程打印', kOptionEnableRemotePrinter,
                _enableRemotePrinter, permFakeValue,
                (v) => _enableRemotePrinter = v),
            Divider(height: 1, color: p.borderHairline),
            _permRow(
                p,
                '允许主控端远程修改配置',
                kOptionAllowRemoteConfigModification,
                _allowRemoteConfigMod,
                permFakeValue,
                (v) => _allowRemoteConfigMod = v),
          ],
        ),
        const SizedBox(height: 16),
      ],
      _buildGroupCard(
        p: p,
        header: '直连端口、白名单与自动断开',
        children: [
          _buildSwitchRow(
            p: p,
            title: '允许 IP 直接访问',
            subtitle: '局域网直连或节点小宝 / Tailscale 异地组网直连开关',
            value: _enableDirectIp,
            onChanged: (v) => _toggleMainOption(
                kOptionDirectServer, v, (nv) => _enableDirectIp = nv),
          ),
          if (_enableDirectIp) ...[
            Divider(height: 1, color: p.borderHairline),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'IP 直连监听端口（默认 21118）',
                      style: TextStyle(color: p.textSecondary, fontSize: 13),
                    ),
                  ),
                  SizedBox(
                    width: 96,
                    child: _compactNumberField(p, _directPortCtrl, '21118'),
                  ),
                  const SizedBox(width: 8),
                  _actionBtn(
                    p: p,
                    label: '应用',
                    onTap: () async {
                      await bind.mainSetOption(
                          key: kOptionDirectAccessPort,
                          value: _directPortCtrl.text.trim());
                      showToast('直连端口已更新');
                    },
                  ),
                ],
              ),
            ),
          ],
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '启用局域网设备发现',
            subtitle: '自动在同一局域网下发现并列出在线设备',
            value: _enableLanDiscovery,
            onChanged: (v) => _toggleMainOption(
                kOptionEnableLanDiscovery, v, (nv) => _enableLanDiscovery = nv),
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildActionRow(
            p: p,
            title: 'IP 访问白名单',
            subtitle: whitelistNotEmpty()
                ? '已启用 IP 白名单过滤'
                : '当前允许任意 IP 连接（未限制）',
            buttonText: '配置 IP 白名单',
            onTap: () {
              changeWhiteList(callback: () {
                if (mounted) setState(() {});
              });
            },
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildActionRow(
            p: p,
            title: '设备 ID 访问白名单',
            subtitle: idWhitelistNotEmpty()
                ? '已启用主控设备 ID 白名单过滤'
                : '当前允许任意知道密码的设备连接',
            buttonText: '配置 ID 白名单',
            onTap: () {
              changeIdWhiteList(callback: () {
                if (mounted) setState(() {});
              });
            },
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '无操作超时自动断开传入连接',
            subtitle: '长时间无键鼠输入时自动结束被控会话',
            value: _allowAutoDisconnect,
            onChanged: (v) => _toggleMainOption(kOptionAllowAutoDisconnect, v,
                (nv) => _allowAutoDisconnect = nv),
          ),
          if (_allowAutoDisconnect) ...[
            Divider(height: 1, color: p.borderHairline),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '无操作超时分钟数（默认 10 分钟）',
                      style: TextStyle(color: p.textSecondary, fontSize: 13),
                    ),
                  ),
                  SizedBox(
                    width: 96,
                    child:
                        _compactNumberField(p, _autoDisconnectMinCtrl, '10'),
                  ),
                  const SizedBox(width: 8),
                  _actionBtn(
                    p: p,
                    label: '应用',
                    onTap: () async {
                      await bind.mainSetOption(
                          key: kOptionAutoDisconnectTimeout,
                          value: _autoDisconnectMinCtrl.text.trim());
                      showToast('自动断开超时时间已更新');
                    },
                  ),
                ],
              ),
            ),
          ],
          if (isWindows && bind.mainIsInstalled()) ...[
            Divider(height: 1, color: p.borderHairline),
            _buildSwitchRow(
              p: p,
              title: '共享 Windows RDP 远程桌面会话',
              subtitle: '接入系统已有活动 RDP 会话而非新建桌面',
              value: bind.mainIsShareRdp(),
              onChanged: (v) async {
                await bind.mainSetShareRdp(enable: v);
                if (mounted) setState(() {});
              },
            ),
          ],
        ],
      ),
    ];
  }

  Widget _build2faRows(VelaPalette p) {
    final has2fa = bind.mainHasValid2FaSync();
    final hasBot = bind.mainHasValidBotSync();
    final trustedEnabled = mainGetBoolOptionSync(kOptionEnableTrustedDevices);
    return Column(
      children: [
        _buildActionRow(
          p: p,
          title: '双重认证 (TOTP 2FA)',
          subtitle: has2fa
              ? '已开启身份验证器动态验证码保护'
              : '可选绑定身份验证器 App 进一步加固无人值守访问',
          buttonText: has2fa ? '管理 / 关闭' : '启用 2FA',
          onTap: () {
            change2fa(callback: () {
              if (mounted) setState(() {});
            });
          },
        ),
        if (has2fa) ...[
          Divider(height: 1, color: p.borderHairline),
          _buildActionRow(
            p: p,
            title: 'Telegram 机器人通知验证',
            subtitle: hasBot ? '已绑定 Telegram Bot' : '可选通过 Telegram 审批登录',
            buttonText: hasBot ? '修改 / 关闭' : '配置 Bot',
            onTap: () {
              changeBot(callback: () {
                if (mounted) setState(() {});
              });
            },
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '记住受信任设备（免重复输入 2FA）',
            subtitle: '已验证过的自用 iPad 在有效期内免二次输入验证码',
            value: trustedEnabled,
            onChanged: (v) async {
              await mainSetBoolOption(kOptionEnableTrustedDevices, v);
              if (mounted) setState(() {});
            },
          ),
          if (trustedEnabled) ...[
            Divider(height: 1, color: p.borderHairline),
            _buildActionRow(
              p: p,
              title: '受信任设备列表',
              subtitle: '查看或撤销已授权免 2FA 的主控设备',
              buttonText: '管理设备',
              onTap: manageTrustedDeviceDialog,
            ),
          ],
        ],
      ],
    );
  }

  Widget _permRow(VelaPalette p, String label, String key, bool currentValue,
      bool? fakeValue, void Function(bool) updateLocal) {
    final effective = fakeValue ?? currentValue;
    final lockedByPreset = fakeValue != null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: lockedByPreset ? p.textMuted : p.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Switch.adaptive(
            value: effective,
            activeColor: p.accentBlue,
            onChanged: lockedByPreset
                ? null
                : (v) => _toggleMainOption(key, v, updateLocal),
          ),
        ],
      ),
    );
  }

  // ==================== TAB 3: 网络与打印 ====================
  List<Widget> _buildNetworkPrinterTab(VelaPalette p) {
    return [
      _buildGroupCard(
        p: p,
        header: '自建 ID / 中继 / API 服务器（留空即使用公共节点）',
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _serverInput(
                    p, 'ID 服务器', _idServerCtrl, '例如：39.97.225.105'),
                const SizedBox(height: 10),
                _serverInput(
                    p, '中继服务器', _relayServerCtrl, '通常与 ID 服务器相同（可留空）'),
                const SizedBox(height: 10),
                _serverInput(
                    p, 'API 服务器', _apiServerCtrl, '自建地址簿 API 地址（可选）'),
                const SizedBox(height: 10),
                _serverInput(p, 'Key 公钥', _keyCtrl, '自建服务器生成的公钥字符串'),
                const SizedBox(height: 16),
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      SizedBox(
                        height: 36,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: p.subtleChipBg,
                            foregroundColor: p.accentBlue,
                            side: BorderSide(color: p.borderHairline, width: 1),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: _importServerFromClipboard,
                          child: const Text(
                            '从剪贴板导入',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 36,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: p.subtleChipBg,
                            foregroundColor: p.accentBlue,
                            side: BorderSide(color: p.borderHairline, width: 1),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: _exportServerToClipboard,
                          child: const Text(
                            '复制配置串',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 36,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: p.accentBlue,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: _saveServerConfig,
                          child: const Text(
                            '保存并应用',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      _buildGroupCard(
        p: p,
        header: '代理与 P2P 穿透协议',
        children: [
          _buildActionRow(
            p: p,
            title: 'Socks5 / HTTP(S) 网络代理',
            subtitle: '在受限内网或企业防火墙环境下配置代理服务器',
            buttonText: '配置代理',
            onTap: changeSocks5Proxy,
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '允许 WebSocket 传输',
            subtitle: '在严格防火墙环境下通过 WebSocket 隧道连接',
            value: _allowWebSocket,
            onChanged: (v) => _toggleMainOption(
                kOptionAllowWebSocket, v, (nv) => _allowWebSocket = nv),
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '启用 TCP 打洞 (Hole Punching)',
            subtitle: '提升复杂 NAT 网络下的 TCP P2P 直连成功率',
            value: _enableTcpPunch,
            onChanged: (v) => _toggleLocalOption(
                kOptionEnableTcpPunch, v, (nv) => _enableTcpPunch = nv),
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '启用 UDP 打洞',
            subtitle: '优先建立超低延迟 UDP P2P 通道',
            value: _enableUdpPunch,
            onChanged: (v) => _toggleLocalOption(
                kOptionEnableUdpPunch, v, (nv) => _enableUdpPunch = nv),
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '启用 IPv6 点对点直连',
            subtitle: '双端拥有公网 IPv6 时直接建立端到端高速连接',
            value: _enableIpv6Punch,
            onChanged: (v) => _toggleLocalOption(
                kOptionEnableIpv6Punch, v, (nv) => _enableIpv6Punch = nv),
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '启用 WebRTC 点对点连接',
            subtitle: '辅助跨运营商 NAT 穿透协商',
            value: _enableWebrtc,
            onChanged: (v) => _toggleLocalOption(
                kOptionEnableWebrtc, v, (nv) => _enableWebrtc = nv),
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '端口转发复用单一连接',
            subtitle: '多个 TCP 隧道共用同一条底层传输通道',
            value: _enablePortForwardMux,
            onChanged: (v) => _toggleLocalOption(kOptionEnablePortForwardMux, v,
                (nv) => _enablePortForwardMux = nv),
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '禁用 UDP（强制全程 TCP）',
            subtitle: '仅在校园网/运营商严重丢弃 UDP 包时开启',
            value: _disableUdp,
            onChanged: (v) async {
              setState(() => _disableUdp = v);
              await bind.mainSetOption(
                  key: kOptionDisableUdp, value: v ? 'Y' : 'N');
            },
          ),
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '允许不安全的 TLS 回退',
            subtitle: '自建服务器证书异常时允许降级连接',
            value: _allowInsecureTlsFallback,
            onChanged: (v) => _toggleMainOption(kOptionAllowInsecureTLSFallback,
                v, (nv) => _allowInsecureTlsFallback = nv),
          ),
        ],
      ),
      if (isWindows) ...[
        const SizedBox(height: 16),
        _buildPrinterCard(p),
      ],
    ];
  }

  Widget _buildPrinterCard(VelaPalette p) {
    final printerOptions = PrinterOptions.load();
    final isInstalled = bind.mainIsInstalled();
    final isPrinterInstalled =
        bind.mainGetCommonSync(key: 'is-printer-installed') == 'true';
    final autoPrint = mainGetLocalBoolOptionSync(kKeyPrinterAllowAutoPrint);

    return _buildGroupCard(
      p: p,
      header: 'Windows 远程打印（被控传出 & 本机接收打印）',
      children: [
        _buildActionRow(
          p: p,
          title: '虚拟远程打印机驱动',
          subtitle: !isInstalled
              ? '需在安装版服务模式下使用虚拟打印机驱动'
              : (isPrinterInstalled ? '虚拟打印驱动已就绪' : '尚未安装虚拟远程打印机驱动'),
          buttonText: isPrinterInstalled ? '重新安装驱动' : '安装打印驱动',
          onTap: !isInstalled
              ? () => showToast('请先以系统服务目录运行客户端')
              : () {
                  bind.mainSetCommon(key: 'install-printer', value: '');
                  showToast('正在请求安装虚拟打印机驱动...');
                },
        ),
        Divider(height: 1, color: p.borderHairline),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '收到远端打印任务时的响应动作',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '选择忽略、走本机默认打印机或指定打印机输出',
                      style: TextStyle(color: p.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              _segmentedStrip(p, [
                _segBtn(
                  p,
                  '忽略',
                  printerOptions.action == kValuePrinterIncomingJobDismiss,
                  () async {
                    await bind.mainSetLocalOption(
                        key: kKeyPrinterIncomingJobAction,
                        value: kValuePrinterIncomingJobDismiss);
                    if (mounted) setState(() {});
                  },
                ),
                _segBtn(
                  p,
                  '默认打印机',
                  printerOptions.action == kValuePrinterIncomingJobDefault,
                  () async {
                    await bind.mainSetLocalOption(
                        key: kKeyPrinterIncomingJobAction,
                        value: kValuePrinterIncomingJobDefault);
                    if (mounted) setState(() {});
                  },
                ),
                _segBtn(
                  p,
                  '指定打印机',
                  printerOptions.action == kValuePrinterIncomingJobSelected,
                  () async {
                    await bind.mainSetLocalOption(
                        key: kKeyPrinterIncomingJobAction,
                        value: kValuePrinterIncomingJobSelected);
                    if (mounted) setState(() {});
                  },
                ),
              ]),
            ],
          ),
        ),
        if (printerOptions.action == kValuePrinterIncomingJobSelected &&
            printerOptions.printerNames.isNotEmpty) ...[
          Divider(height: 1, color: p.borderHairline),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '选择目标物理打印机',
                    style: TextStyle(color: p.textSecondary, fontSize: 13),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: p.bgMain,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: p.borderHairline),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: printerOptions.printerNames
                              .contains(printerOptions.printerName)
                          ? printerOptions.printerName
                          : printerOptions.printerNames.first,
                      dropdownColor: p.cardBg,
                      style: TextStyle(color: p.textPrimary, fontSize: 13),
                      items: printerOptions.printerNames
                          .map((n) => DropdownMenuItem<String>(
                                value: n,
                                child: Text(n),
                              ))
                          .toList(),
                      onChanged: (val) async {
                        if (val == null) return;
                        await bind.mainSetLocalOption(
                            key: kKeyPrinterSelected, value: val);
                        if (mounted) setState(() {});
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (printerOptions.action != kValuePrinterIncomingJobDismiss) ...[
          Divider(height: 1, color: p.borderHairline),
          _buildSwitchRow(
            p: p,
            title: '免弹窗自动执行打印',
            subtitle: '收到被控端发来的打印作业后直接静默打印',
            value: autoPrint,
            onChanged: (v) async {
              await mainSetLocalBoolOption(kKeyPrinterAllowAutoPrint, v);
              if (mounted) setState(() {});
            },
          ),
        ],
      ],
    );
  }

  // ==================== SHARED UI HELPERS ====================
  Widget _segmentedStrip(VelaPalette p, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.bgMain,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.borderHairline, width: 1),
      ),
      child: Wrap(
        spacing: 2,
        runSpacing: 2,
        children: children,
      ),
    );
  }

  Widget _segBtn(
      VelaPalette p, String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? p.accentBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : p.textSecondary,
            fontSize: 12,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _actionBtn({
    required VelaPalette p,
    required String label,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    final fg = danger ? p.dangerRed : p.accentBlue;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: p.subtleChipBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: p.borderHairline),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: fg,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildActionRow({
    required VelaPalette p,
    required String title,
    required String subtitle,
    required String buttonText,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(color: p.textMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _actionBtn(p: p, label: buttonText, onTap: onTap),
          ],
        ),
      ),
    );
  }

  Widget _compactNumberField(
      VelaPalette p, TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: TextStyle(color: p.textPrimary, fontSize: 13),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
        filled: true,
        fillColor: p.bgMain,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.borderHairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.borderHairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: p.accentBlue),
        ),
      ),
    );
  }

  Widget _serverInput(VelaPalette p, String label,
      TextEditingController controller, String hint) {
    return Row(
      children: [
        SizedBox(
          width: 84,
          child: Text(
            label,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: TextField(
            controller: controller,
            style: TextStyle(color: p.textPrimary, fontSize: 13),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: p.textMuted, fontSize: 12),
              filled: true,
              fillColor: p.bgMain,
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide(color: p.borderHairline),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide(color: p.borderHairline),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide(color: p.accentBlue),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGroupCard({
    required VelaPalette p,
    required String header,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: p.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.borderHairline, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: p.borderHairline, width: 1),
              ),
            ),
            child: Text(
              header,
              style: TextStyle(
                color: p.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchRow({
    required VelaPalette p,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(color: p.textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch.adaptive(
            value: value,
            activeColor: p.accentBlue,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
