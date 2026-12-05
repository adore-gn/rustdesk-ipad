import 'package:flutter/material.dart';

import '../../common.dart';
import '../../consts.dart';
import '../../models/platform_model.dart';
import '../ipad_theme.dart';

/// Full-featured 4-tab macOS-inspired Vela Settings page (iPad & Windows).
/// Keeps every practical RustDesk setting in unified Dark/Light Vela cards.
class VelaSettingsView extends StatefulWidget {
  const VelaSettingsView({Key? key}) : super(key: key);

  @override
  State<VelaSettingsView> createState() => _VelaSettingsViewState();
}

class _VelaSettingsViewState extends State<VelaSettingsView> {
  int _selectedTab = 0; // 0: 常规与外观, 1: 画面与音频, 2: 安全与权限, 3: 网络与服务器

  // Appearance & General
  late ThemeMode _themeMode;
  bool _enableClipboard = true;
  bool _syncClipboardBetweenSessions = false;
  bool _enableRecordSession = true;
  bool _autoRecordIncoming = false;
  bool _autoRecordOutgoing = false;

  // Video & Audio
  bool _enableHwcodec = true;
  bool _enableAbr = true;
  bool _enableDirectxCapture = true;
  bool _enableAudio = true;
  bool _removeWallpaper = false;

  // Security & Permissions
  String _verificationMethod = 'use-both-passwords';
  bool _enableDirectIp = true;
  bool _enablePrivacyMode = true;
  bool _enableLanDiscovery = true;

  // Network & Server
  bool _allowWebSocket = false;
  bool _enableTcpPunch = false;
  bool _enableUdpPunch = false;
  bool _disableUdp = false;

  final TextEditingController _idServerCtrl = TextEditingController();
  final TextEditingController _relayServerCtrl = TextEditingController();
  final TextEditingController _keyCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  @override
  void dispose() {
    _idServerCtrl.dispose();
    _relayServerCtrl.dispose();
    _keyCtrl.dispose();
    super.dispose();
  }

  void _loadOptions() {
    _themeMode = MyTheme.getThemeModePreference();
    _enableClipboard = option2bool(kOptionEnableClipboard,
        bind.mainGetOptionSync(key: kOptionEnableClipboard));
    _syncClipboardBetweenSessions = mainGetLocalBoolOptionSync(
        kOptionAllowSyncClipboardBetweenSessions);
    _enableRecordSession = option2bool(kOptionEnableRecordSession,
        bind.mainGetOptionSync(key: kOptionEnableRecordSession));
    _autoRecordIncoming = option2bool(kOptionAllowAutoRecordIncoming,
        bind.mainGetOptionSync(key: kOptionAllowAutoRecordIncoming));
    _autoRecordOutgoing = option2bool(kOptionAllowAutoRecordOutgoing,
        bind.mainGetLocalOption(key: kOptionAllowAutoRecordOutgoing));

    _enableHwcodec = option2bool(
        kOptionEnableHwcodec, bind.mainGetOptionSync(key: kOptionEnableHwcodec));
    _enableAbr = option2bool(
        kOptionEnableAbr, bind.mainGetOptionSync(key: kOptionEnableAbr));
    _enableDirectxCapture = option2bool(kOptionDirectxCapture,
        bind.mainGetOptionSync(key: kOptionDirectxCapture));
    _enableAudio = option2bool(
        kOptionEnableAudio, bind.mainGetOptionSync(key: kOptionEnableAudio));
    _removeWallpaper = mainGetBoolOptionSync(kOptionAllowRemoveWallpaper);

    final vm = bind.mainGetOptionSync(key: kOptionVerificationMethod);
    _verificationMethod = vm.isEmpty ? 'use-both-passwords' : vm;
    _enableDirectIp = option2bool(
        kOptionDirectServer, bind.mainGetOptionSync(key: kOptionDirectServer));
    _enablePrivacyMode = option2bool(kOptionEnablePrivacyMode,
        bind.mainGetOptionSync(key: kOptionEnablePrivacyMode));
    _enableLanDiscovery = option2bool(kOptionEnableLanDiscovery,
        bind.mainGetOptionSync(key: kOptionEnableLanDiscovery));

    _allowWebSocket = mainGetBoolOptionSync(kOptionAllowWebSocket);
    _enableTcpPunch = mainGetLocalBoolOptionSync(kOptionEnableTcpPunch);
    _enableUdpPunch = mainGetLocalBoolOptionSync(kOptionEnableUdpPunch);
    _disableUdp = bind.mainGetOptionSync(key: kOptionDisableUdp) == 'Y';

    _idServerCtrl.text =
        bind.mainGetOptionSync(key: 'custom-rendezvous-server');
    _relayServerCtrl.text = bind.mainGetOptionSync(key: 'relay-server');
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
    if (mounted) setState(() {});
  }

  Future<void> _toggleLocalOption(
      String key, bool value, void Function(bool) updateState) async {
    updateState(value);
    await bind.mainSetLocalOption(key: key, value: bool2option(key, value));
    if (mounted) setState(() {});
  }

  Future<void> _setVerificationMethod(String method) async {
    setState(() => _verificationMethod = method);
    await bind.mainSetOption(key: kOptionVerificationMethod, value: method);
    showToast('密码验证方式已更新');
  }

  Future<void> _saveServerConfig() async {
    await bind.mainSetOption(
        key: 'custom-rendezvous-server', value: _idServerCtrl.text.trim());
    await bind.mainSetOption(
        key: 'relay-server', value: _relayServerCtrl.text.trim());
    await bind.mainSetOption(key: 'key', value: _keyCtrl.text.trim());
    showToast('服务器配置已保存');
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
                final ok = await bind.mainSetPermanentPasswordWithResult(
                    password: pwd);
                if (ctx.mounted) Navigator.of(ctx).pop();
                showToast(ok ? '固定访问密码已更新' : '密码保存失败，请确认管理员权限');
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
        // 4-tab macOS segmented strip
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
                _tabPill(p, 3, Icons.hub_outlined, '网络与服务器'),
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
        return [
          _buildGroupCard(
            p: p,
            header: '外观与主题',
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: p.bgMain,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: p.borderHairline, width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _themeSegment(p, '深色', ThemeMode.dark),
                          _themeSegment(p, '浅色', ThemeMode.light),
                          _themeSegment(p, '跟随系统', ThemeMode.system),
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
            header: '剪贴板与录屏',
            children: [
              _buildSwitchRow(
                p: p,
                title: '启用剪贴板共享',
                subtitle: '允许在 iPad 与 Windows 之间自由复制粘贴文本',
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
              Divider(height: 1, color: p.borderHairline),
              _buildSwitchRow(
                p: p,
                title: '允许录制会话',
                subtitle: '允许在远控过程中录制操作视频',
                value: _enableRecordSession,
                onChanged: (v) => _toggleMainOption(kOptionEnableRecordSession,
                    v, (nv) => _enableRecordSession = nv),
              ),
              Divider(height: 1, color: p.borderHairline),
              _buildSwitchRow(
                p: p,
                title: '自动录制传入会话',
                subtitle: '作为被控端被连接时自动开始录屏',
                value: _autoRecordIncoming,
                onChanged: (v) => _toggleMainOption(
                    kOptionAllowAutoRecordIncoming,
                    v,
                    (nv) => _autoRecordIncoming = nv),
              ),
              Divider(height: 1, color: p.borderHairline),
              _buildSwitchRow(
                p: p,
                title: '自动录制传出会话',
                subtitle: '主动发起远程控制时自动开始录屏',
                value: _autoRecordOutgoing,
                onChanged: (v) => _toggleLocalOption(
                    kOptionAllowAutoRecordOutgoing,
                    v,
                    (nv) => _autoRecordOutgoing = nv),
              ),
            ],
          ),
        ];

      case 1:
        return [
          _buildGroupCard(
            p: p,
            header: '视频编码与极速传输',
            children: [
              _buildSwitchRow(
                p: p,
                title: '硬件编解码加速 (H.265 / H.264)',
                subtitle: '优先调用电脑 GPU 与 iPad M1 硬件编解码，显著降低延迟',
                value: _enableHwcodec,
                onChanged: (v) => _toggleMainOption(
                    kOptionEnableHwcodec, v, (nv) => _enableHwcodec = nv),
              ),
              Divider(height: 1, color: p.borderHairline),
              _buildSwitchRow(
                p: p,
                title: '自适应码率 (ABR)',
                subtitle: '网络波动时自动平衡清晰度与跟手帧率',
                value: _enableAbr,
                onChanged: (v) => _toggleMainOption(
                    kOptionEnableAbr, v, (nv) => _enableAbr = nv),
              ),
              if (isWindows) ...[
                Divider(height: 1, color: p.borderHairline),
                _buildSwitchRow(
                  p: p,
                  title: 'DirectX 硬件采集',
                  subtitle: 'Windows 下优先采用 DXGI 高帧率画面采集',
                  value: _enableDirectxCapture,
                  onChanged: (v) => _toggleMainOption(kOptionDirectxCapture, v,
                      (nv) => _enableDirectxCapture = nv),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          _buildGroupCard(
            p: p,
            header: '音频与显示体验',
            children: [
              _buildSwitchRow(
                p: p,
                title: '启用远程音频传输',
                subtitle: '将电脑端系统声音实时传回 iPad 播放',
                value: _enableAudio,
                onChanged: (v) => _toggleMainOption(
                    kOptionEnableAudio, v, (nv) => _enableAudio = nv),
              ),
              Divider(height: 1, color: p.borderHairline),
              _buildSwitchRow(
                p: p,
                title: '接受会话时移除桌面壁纸',
                subtitle: '弱网环境下可减少带宽消耗、提升文字清晰度',
                value: _removeWallpaper,
                onChanged: (v) => _toggleMainOption(kOptionAllowRemoveWallpaper,
                    v, (nv) => _removeWallpaper = nv),
              ),
            ],
          ),
        ];

      case 2:
        return [
          if (isWindows) ...[
            _buildGroupCard(
              p: p,
              header: '密码与访问验证',
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '验证方式',
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '选择远程连接时允许使用的密码类型',
                              style:
                                  TextStyle(color: p.textMuted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: p.bgMain,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: p.borderHairline, width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _verifySegment(p, '一次性', 'use-temporary-password'),
                            _verifySegment(p, '固定密码', 'use-permanent-password'),
                            _verifySegment(p, '两者并用', 'use-both-passwords'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: p.borderHairline),
                InkWell(
                  onTap: () => _showPermanentPasswordDialog(p),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '设置固定（永久）访问密码',
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '设置后 iPad 记住一次即可免密一键直连',
                                style:
                                    TextStyle(color: p.textMuted, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: p.subtleChipBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: p.borderHairline),
                          ),
                          child: Text(
                            '修改密码',
                            style: TextStyle(
                              color: p.accentBlue,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          _buildGroupCard(
            p: p,
            header: '远控权限与直连安全',
            children: [
              _buildSwitchRow(
                p: p,
                title: '允许 IP 直接访问',
                subtitle: '局域网直连或节点小宝异地组网直连必备开关',
                value: _enableDirectIp,
                onChanged: (v) => _toggleMainOption(
                    kOptionDirectServer, v, (nv) => _enableDirectIp = nv),
              ),
              Divider(height: 1, color: p.borderHairline),
              _buildSwitchRow(
                p: p,
                title: '启用局域网设备发现',
                subtitle: '自动在同一 Wi-Fi 下发现并列出局域网在线设备',
                value: _enableLanDiscovery,
                onChanged: (v) => _toggleMainOption(kOptionEnableLanDiscovery,
                    v, (nv) => _enableLanDiscovery = nv),
              ),
              if (isWindows) ...[
                Divider(height: 1, color: p.borderHairline),
                _buildSwitchRow(
                  p: p,
                  title: '允许隐私屏模式',
                  subtitle: '允许主控端在远控时隐藏电脑物理显示器画面',
                  value: _enablePrivacyMode,
                  onChanged: (v) => _toggleMainOption(kOptionEnablePrivacyMode,
                      v, (nv) => _enablePrivacyMode = nv),
                ),
              ],
            ],
          ),
        ];

      default:
        return [
          _buildGroupCard(
            p: p,
            header: '自建 ID / 中继服务器（留空即使用默认）',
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
                    _serverInput(p, 'Key 公钥', _keyCtrl, '自建服务器生成的公钥字符串'),
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: p.accentBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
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
          const SizedBox(height: 16),
          _buildGroupCard(
            p: p,
            header: '高级传输协议',
            children: [
              _buildSwitchRow(
                p: p,
                title: '允许 WebSocket 连接',
                subtitle: '在严格防火墙环境下通过 WebSocket 穿透',
                value: _allowWebSocket,
                onChanged: (v) => _toggleMainOption(
                    kOptionAllowWebSocket, v, (nv) => _allowWebSocket = nv),
              ),
              Divider(height: 1, color: p.borderHairline),
              _buildSwitchRow(
                p: p,
                title: '启用 TCP 打洞',
                subtitle: '提升复杂 NAT 网络下的 P2P 直连成功率',
                value: _enableTcpPunch,
                onChanged: (v) => _toggleLocalOption(
                    kOptionEnableTcpPunch, v, (nv) => _enableTcpPunch = nv),
              ),
              Divider(height: 1, color: p.borderHairline),
              _buildSwitchRow(
                p: p,
                title: '启用 UDP 打洞',
                subtitle: '优先尝试低延迟 UDP P2P 通道',
                value: _enableUdpPunch,
                onChanged: (v) => _toggleLocalOption(
                    kOptionEnableUdpPunch, v, (nv) => _enableUdpPunch = nv),
              ),
              Divider(height: 1, color: p.borderHairline),
              _buildSwitchRow(
                p: p,
                title: '禁用 UDP（强制走 TCP）',
                subtitle: '仅在 UDP 严重丢包或受校园网限速时开启',
                value: _disableUdp,
                onChanged: (v) => _toggleMainOption(
                    kOptionDisableUdp, v, (nv) => _disableUdp = nv),
              ),
            ],
          ),
        ];
    }
  }

  Widget _verifySegment(VelaPalette p, String label, String value) {
    final active = _verificationMethod == value;
    return GestureDetector(
      onTap: () => _setVerificationMethod(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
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

  Widget _themeSegment(VelaPalette p, String label, ThemeMode mode) {
    final active = _themeMode == mode;
    return GestureDetector(
      onTap: () => _setThemeMode(mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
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
