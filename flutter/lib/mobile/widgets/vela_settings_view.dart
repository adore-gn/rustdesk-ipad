import 'package:flutter/material.dart';

import '../../common.dart';
import '../../consts.dart';
import '../../models/platform_model.dart';
import '../ipad_theme.dart';

/// Complete, self-contained macOS-inspired Vela Settings page (iPad & Windows).
/// Replaces legacy RustDesk settings screens with clean grouped rounded cards.
class VelaSettingsView extends StatefulWidget {
  const VelaSettingsView({Key? key}) : super(key: key);

  @override
  State<VelaSettingsView> createState() => _VelaSettingsViewState();
}

class _VelaSettingsViewState extends State<VelaSettingsView> {
  late ThemeMode _themeMode;
  bool _enableHwcodec = true;
  bool _enableAbr = true;
  bool _enableDirectxCapture = true;
  bool _enableDirectIp = true;
  bool _enablePrivacyMode = true;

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
    _enableHwcodec = option2bool(
        kOptionEnableHwcodec, bind.mainGetOptionSync(key: kOptionEnableHwcodec));
    _enableAbr = option2bool(
        kOptionEnableAbr, bind.mainGetOptionSync(key: kOptionEnableAbr));
    _enableDirectxCapture = option2bool(kOptionDirectxCapture,
        bind.mainGetOptionSync(key: kOptionDirectxCapture));
    _enableDirectIp = option2bool(
        kOptionDirectServer, bind.mainGetOptionSync(key: kOptionDirectServer));
    _enablePrivacyMode = option2bool(kOptionEnablePrivacyMode,
        bind.mainGetOptionSync(key: kOptionEnablePrivacyMode));

    _idServerCtrl.text =
        bind.mainGetOptionSync(key: 'custom-rendezvous-server');
    _relayServerCtrl.text = bind.mainGetOptionSync(key: 'relay-server');
    _keyCtrl.text = bind.mainGetOptionSync(key: 'key');
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    await MyTheme.changeDarkMode(mode);
  }

  Future<void> _toggleOption(
      String key, bool value, void Function(bool) updateState) async {
    updateState(value);
    await bind.mainSetOption(key: key, value: bool2option(key, value));
    if (mounted) setState(() {});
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
    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        _buildGroupCard(
          p: p,
          header: '外观与主题',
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
          header: '画质与极速传输',
          children: [
            _buildSwitchRow(
              p: p,
              title: '硬件编解码加速 (H.265 / H.264)',
              subtitle: '优先调用设备 GPU / Apple M1 硬件加速，显著降低延迟并提升帧率',
              value: _enableHwcodec,
              onChanged: (v) => _toggleOption(
                  kOptionEnableHwcodec, v, (nv) => _enableHwcodec = nv),
            ),
            Divider(height: 1, color: p.borderHairline),
            _buildSwitchRow(
              p: p,
              title: '自适应码率 (ABR)',
              subtitle: '网络波动时自动平衡清晰度与跟手响应速度',
              value: _enableAbr,
              onChanged: (v) =>
                  _toggleOption(kOptionEnableAbr, v, (nv) => _enableAbr = nv),
            ),
            if (isWindows) ...[
              Divider(height: 1, color: p.borderHairline),
              _buildSwitchRow(
                p: p,
                title: 'DirectX 硬件采集',
                subtitle: 'Windows 下优先使用 DXGI 采集画面，提高帧率并降低 CPU 占用',
                value: _enableDirectxCapture,
                onChanged: (v) => _toggleOption(kOptionDirectxCapture, v,
                    (nv) => _enableDirectxCapture = nv),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        _buildGroupCard(
          p: p,
          header: '安全与隐私控制',
          children: [
            _buildSwitchRow(
              p: p,
              title: '允许 IP 直接访问',
              subtitle: '局域网直连或节点小宝异地组网直连必备开关',
              value: _enableDirectIp,
              onChanged: (v) => _toggleOption(
                  kOptionDirectServer, v, (nv) => _enableDirectIp = nv),
            ),
            if (isWindows) ...[
              Divider(height: 1, color: p.borderHairline),
              _buildSwitchRow(
                p: p,
                title: '允许隐私屏模式',
                subtitle: '允许主控端在远控时隐藏电脑物理显示器画面',
                value: _enablePrivacyMode,
                onChanged: (v) => _toggleOption(kOptionEnablePrivacyMode, v,
                    (nv) => _enablePrivacyMode = nv),
              ),
              Divider(height: 1, color: p.borderHairline),
              InkWell(
                onTap: () => _showPermanentPasswordDialog(p),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
          ],
        ),
        const SizedBox(height: 16),
        _buildGroupCard(
          p: p,
          header: '自建中继服务器（可选，留空即使用默认）',
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _serverInput(p, 'ID 服务器', _idServerCtrl, '例如：39.97.225.105'),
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
      ],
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
