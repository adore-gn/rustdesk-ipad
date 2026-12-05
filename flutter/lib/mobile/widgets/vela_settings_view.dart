import 'package:flutter/material.dart';

import '../../common.dart';
import '../../consts.dart';
import '../../models/platform_model.dart';
import '../ipad_theme.dart';

/// Unified macOS-inspired grouped card Settings view for Vela (iPad & Windows).
///
/// Covers Dark/Light/System theme switching, hardware codec acceleration,
/// adaptive bitrate, direct IP access, and provides an inline/sheet escape hatch
/// to the full native RustDesk settings page for advanced server/security tuning.
class VelaSettingsView extends StatefulWidget {
  final VoidCallback onOpenAdvancedSettings;
  final String advancedLabel;

  const VelaSettingsView({
    Key? key,
    required this.onOpenAdvancedSettings,
    this.advancedLabel = '全部高级设置（ID/中继服务器、安全锁、隐私权限）',
  }) : super(key: key);

  @override
  State<VelaSettingsView> createState() => _VelaSettingsViewState();
}

class _VelaSettingsViewState extends State<VelaSettingsView> {
  late ThemeMode _themeMode;
  bool _enableHwcodec = true;
  bool _enableAbr = true;
  bool _enableDirectIp = true;

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  void _loadOptions() {
    _themeMode = MyTheme.getThemeModePreference();
    _enableHwcodec = option2bool(
        kOptionEnableHwcodec, bind.mainGetOptionSync(key: kOptionEnableHwcodec));
    _enableAbr = option2bool(
        kOptionEnableAbr, bind.mainGetOptionSync(key: kOptionEnableAbr));
    _enableDirectIp = option2bool(
        kOptionDirectServer, bind.mainGetOptionSync(key: kOptionDirectServer));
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

  @override
  Widget build(BuildContext context) {
    final p = VelaPalette.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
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
          ],
        ),
        const SizedBox(height: 16),
        _buildGroupCard(
          p: p,
          header: '网络直连与高级配置',
          children: [
            _buildSwitchRow(
              p: p,
              title: '允许 IP 直接访问',
              subtitle: '局域网直连或节点小宝异地组网直连必备开关',
              value: _enableDirectIp,
              onChanged: (v) => _toggleOption(
                  kOptionDirectServer, v, (nv) => _enableDirectIp = nv),
            ),
            Divider(height: 1, color: p.borderHairline),
            InkWell(
              onTap: widget.onOpenAdvancedSettings,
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
                            widget.advancedLabel,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '完整保留原版自建服务器、安全密码、快捷键与服务管理',
                            style: TextStyle(color: p.textMuted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        color: p.accentBlue, size: 20),
                  ],
                ),
              ),
            ),
          ],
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
