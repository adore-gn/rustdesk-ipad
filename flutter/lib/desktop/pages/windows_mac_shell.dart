import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common/formatter/id_formatter.dart';
import 'package:flutter_hbb/common/widgets/address_book.dart';
import 'package:flutter_hbb/common/widgets/peers_view.dart';
import 'package:flutter_hbb/desktop/pages/desktop_setting_page.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/server_model.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../common.dart';
import '../../mobile/ipad_theme.dart';

enum _WinNavTab {
  connection,
  myDevices,
  favorites,
  about,
}

class WindowsMacShell extends StatefulWidget {
  const WindowsMacShell({Key? key}) : super(key: key);

  @override
  State<WindowsMacShell> createState() => _WindowsMacShellState();
}

class _WindowsMacShellState extends State<WindowsMacShell> {
  _WinNavTab _currentNav = _WinNavTab.connection;
  int _connectionSubTab = 0; // 0: 最近会话, 1: 已保存的设备

  final IDTextEditingController _idController = IDTextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _idFocusNode = FocusNode();

  bool _useAccessPassword = false;
  String _buildDate = '';
  Timer? _svcStatusTimer;

  @override
  void initState() {
    super.initState();
    stateGlobal.isInMainPage = true;
    if (!Get.isRegistered<IDTextEditingController>()) {
      Get.put<IDTextEditingController>(_idController);
    }
    _loadInitialInfo();
    _svcStatusTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  Future<void> _loadInitialInfo() async {
    try {
      final lastId = await bind.mainGetLastRemoteId();
      final buildDate = await bind.mainGetBuildDate();
      if (!mounted) return;
      setState(() {
        if (_idController.text.isEmpty && lastId.isNotEmpty) {
          _idController.id = lastId;
        }
        _buildDate = buildDate;
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _svcStatusTimer?.cancel();
    _idFocusNode.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onConnect() {
    final id = _idController.id.trim();
    if (id.isEmpty) {
      showToast('请输入远程设备 ID');
      return;
    }
    final pwd = _useAccessPassword && _passwordController.text.isNotEmpty
        ? _passwordController.text
        : null;
    connect(context, id, password: pwd);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Container(
        color: IpadMacColors.bgMain,
        child: Row(
          children: [
            _buildSidebar(context),
            Expanded(
              child: Container(
                color: IpadMacColors.bgMain,
                child: _buildMainContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar(BuildContext context) {
    return SizedBox(
      width: 236,
      child: FrostedGlassContainer(
        color: IpadMacColors.sidebarGlass,
        blurSigma: 24,
        border: const Border(
          right: BorderSide(color: IpadMacColors.borderHairline, width: 1),
        ),
        padding: const EdgeInsets.fromLTRB(14, 22, 14, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Brand header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF33A1FF), Color(0xFF0A66FF)],
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x440A84FF),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.sync_rounded,
                      color: Colors.white,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'RustDesk',
                      style: TextStyle(
                        color: IpadMacColors.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _buildNavItem(
              selected: _currentNav == _WinNavTab.connection,
              icon: Icons.connected_tv_rounded,
              label: '连接',
              onTap: () => setState(() => _currentNav = _WinNavTab.connection),
            ),
            _buildNavItem(
              selected: _currentNav == _WinNavTab.myDevices,
              icon: Icons.devices_rounded,
              label: '我的设备',
              onTap: () {
                setState(() => _currentNav = _WinNavTab.myDevices);
                gFFI.abModel.pullAb(force: null, quiet: true);
              },
            ),
            _buildNavItem(
              selected: _currentNav == _WinNavTab.favorites,
              icon: Icons.star_border_rounded,
              activeIcon: Icons.star_rounded,
              label: '收藏夹',
              onTap: () => setState(() => _currentNav = _WinNavTab.favorites),
            ),
            _buildNavItem(
              selected: false,
              icon: Icons.settings_outlined,
              label: '设置',
              onTap: () {
                if (DesktopSettingPage.tabKeys.isNotEmpty) {
                  DesktopSettingPage.switch2page(DesktopSettingPage.tabKeys[0]);
                } else {
                  DesktopSettingPage.switch2page(SettingsTabKey.general);
                }
              },
            ),
            _buildNavItem(
              selected: _currentNav == _WinNavTab.about,
              icon: Icons.info_outline_rounded,
              activeIcon: Icons.info_rounded,
              label: '关于',
              onTap: () => setState(() => _currentNav = _WinNavTab.about),
            ),
            const Spacer(),
            _buildLocalIdCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required bool selected,
    required IconData icon,
    IconData? activeIcon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: selected
                  ? IpadMacColors.sidebarActivePill
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected
                    ? IpadMacColors.borderHairline
                    : Colors.transparent,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected ? (activeIcon ?? icon) : icon,
                  size: 19,
                  color: selected
                      ? IpadMacColors.accentBlue
                      : IpadMacColors.textSecondary,
                ),
                const SizedBox(width: 11),
                Text(
                  label,
                  style: TextStyle(
                    color: selected
                        ? IpadMacColors.textPrimary
                        : IpadMacColors.textSecondary,
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLocalIdCard() {
    return Consumer<ServerModel>(
      builder: (context, model, _) {
        final rawId = model.serverId.text.trim();
        final displayId = rawId.isEmpty ? '--- --- ---' : formatID(rawId);
        final passwd = model.serverPasswd.text.trim();
        final isReady = stateGlobal.svcStatus.value == SvcStatus.ready;

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: IpadMacColors.idCardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: IpadMacColors.borderHairline, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '本机 ID',
                style: TextStyle(
                  color: IpadMacColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      displayId,
                      style: const TextStyle(
                        color: IpadMacColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      if (rawId.isEmpty) return;
                      Clipboard.setData(ClipboardData(text: rawId));
                      showToast('已复制本机 ID');
                    },
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.copy_rounded,
                        size: 16,
                        color: IpadMacColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(color: IpadMacColors.borderHairline, height: 1),
              const SizedBox(height: 9),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '一次性密码',
                          style: TextStyle(
                            color: IpadMacColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          passwd.isEmpty ? '-' : passwd,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: IpadMacColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () => bind.mainUpdateTemporaryPassword(),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.refresh_rounded,
                        size: 16,
                        color: IpadMacColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () => DesktopSettingPage.switch2page(
                        SettingsTabKey.safety),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.edit_outlined,
                        size: 15,
                        color: IpadMacColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: isReady ? null : () => start_service(true),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isReady
                            ? IpadMacColors.onlineGreen
                            : const Color(0xFFFF9F0A),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        isReady ? '就绪，可连接' : '服务未运行 · 点击启动',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isReady
                              ? IpadMacColors.onlineGreen
                              : const Color(0xFFFF9F0A),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMainContent() {
    switch (_currentNav) {
      case _WinNavTab.connection:
        return _buildConnectionWorkspace();
      case _WinNavTab.myDevices:
        final isAbLoggedIn = gFFI.userModel.isLogin && !bind.isDisableAb();
        return _buildSectionWrapper(
          title: '我的设备',
          subtitle: isAbLoggedIn
              ? '已登录账户与地址簿设备'
              : '局域网内自动发现的设备（点击卡片即可直连）',
          child: isAbLoggedIn ? const AddressBook() : DiscoveredPeersView(),
        );
      case _WinNavTab.favorites:
        return _buildSectionWrapper(
          title: '收藏夹',
          subtitle: '常用远程设备快捷入口',
          child: FavoritePeersView(),
        );
      case _WinNavTab.about:
        return _buildAboutPage();
    }
  }

  Widget _buildConnectionWorkspace() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildConnectSearchBar(),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text(
                '访问密码',
                style: TextStyle(
                  color: IpadMacColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 6),
              Transform.scale(
                scale: 0.78,
                child: Switch(
                  value: _useAccessPassword,
                  activeColor: IpadMacColors.accentBlue,
                  onChanged: (v) => setState(() => _useAccessPassword = v),
                ),
              ),
            ],
          ),
          if (_useAccessPassword) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: 340,
              child: TextField(
                controller: _passwordController,
                obscureText: true,
                style: const TextStyle(
                  color: IpadMacColors.textPrimary,
                  fontSize: 14,
                ),
                decoration: InputDecoration(
                  hintText: '输入访问密码（留空则连接时再输入）',
                  hintStyle: const TextStyle(
                    color: IpadMacColors.textMuted,
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: IpadMacColors.inputBg,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: IpadMacColors.borderHairline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: IpadMacColors.borderHairline),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: IpadMacColors.accentBlue),
                  ),
                ),
                onSubmitted: (_) => _onConnect(),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              _buildSubTabButton('最近会话', 0),
              const SizedBox(width: 24),
              _buildSubTabButton('已保存的设备', 1),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _connectionSubTab == 0
                ? RecentPeersView()
                : FavoritePeersView(),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectSearchBar() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: IpadMacColors.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: IpadMacColors.borderMedium, width: 1),
      ),
      padding: const EdgeInsets.only(left: 16, right: 6),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            color: IpadMacColors.textMuted,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _idController,
              focusNode: _idFocusNode,
              autocorrect: false,
              enableSuggestions: false,
              style: const TextStyle(
                color: IpadMacColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.4,
              ),
              decoration: const InputDecoration(
                hintText: '输入远程设备 ID 进行连接...',
                hintStyle: TextStyle(
                  color: IpadMacColors.textMuted,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
              onSubmitted: (_) => _onConnect(),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 36,
            decoration: BoxDecoration(
              color: IpadMacColors.accentBlue,
              borderRadius: BorderRadius.circular(9),
              boxShadow: const [
                BoxShadow(
                  color: IpadMacColors.accentBlueGlow,
                  blurRadius: 14,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(9),
                onTap: _onConnect,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '连接',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 5),
                      Icon(
                        Icons.north_east_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubTabButton(String label, int index) {
    final active = _connectionSubTab == index;
    return GestureDetector(
      onTap: () => setState(() => _connectionSubTab = index),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: active
                    ? IpadMacColors.textPrimary
                    : IpadMacColors.textMuted,
                fontSize: 15,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              height: 2,
              width: active ? 28 : 0,
              decoration: BoxDecoration(
                color: IpadMacColors.accentBlue,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionWrapper({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: IpadMacColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: IpadMacColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildAboutPage() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '关于',
            style: TextStyle(
              color: IpadMacColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            constraints: const BoxConstraints(maxWidth: 520),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: IpadMacColors.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: IpadMacColors.borderHairline, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'RustDesk 深空灰定制版 (Windows)',
                  style: TextStyle(
                    color: IpadMacColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '版本：$version${_buildDate.isNotEmpty ? '  ($_buildDate)' : ''}',
                  style: const TextStyle(
                    color: IpadMacColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(color: IpadMacColors.borderHairline, height: 1),
                const SizedBox(height: 16),
                const Text(
                  '• 深空灰毛玻璃双栏现代桌面界面\n'
                  '• 完整保留 RustDesk 原生被控服务、隐私屏、IP 直连与文件传输\n'
                  '• 与 iPad 定制版无缝联动，连接自动适配 2304×1600 满屏并自动恢复',
                  style: TextStyle(
                    color: IpadMacColors.textSecondary,
                    fontSize: 13.5,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
