import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/common/formatter/id_formatter.dart';
import 'package:flutter_hbb/common/widgets/address_book.dart';
import 'package:flutter_hbb/common/widgets/peers_view.dart';
import 'package:flutter_hbb/models/model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../../common.dart';
import '../ipad_theme.dart';
import '../widgets/vela_settings_view.dart';
import 'settings_page.dart';

enum _IpadNavTab {
  connection,
  myDevices,
  favorites,
  settings,
  about,
}

class IpadMacShell extends StatefulWidget {
  const IpadMacShell({Key? key}) : super(key: key);

  @override
  State<IpadMacShell> createState() => _IpadMacShellState();
}

class _IpadMacShellState extends State<IpadMacShell> {
  _IpadNavTab _currentNav = _IpadNavTab.connection;
  int _connectionSubTab = 0; // 0: 最近会话, 1: 已保存的设备
  bool _showAdvancedSettings = false;

  final IDTextEditingController _idController = IDTextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _idFocusNode = FocusNode();

  bool _useAccessPassword = false;
  String _myId = '';
  String _buildDate = '';
  StreamSubscription? _uniLinksSubscription;

  @override
  void initState() {
    super.initState();
    stateGlobal.isInMainPage = true;
    if (!isWeb) {
      _uniLinksSubscription = listenUniLinks();
    }
    if (!Get.isRegistered<IDTextEditingController>()) {
      Get.put<IDTextEditingController>(_idController);
    }
    _loadInitialInfo();
  }

  Future<void> _loadInitialInfo() async {
    try {
      final lastId = await bind.mainGetLastRemoteId();
      final myId = await bind.mainGetMyId();
      final buildDate = await bind.mainGetBuildDate();
      if (!mounted) return;
      setState(() {
        if (_idController.text.isEmpty && lastId.isNotEmpty) {
          _idController.id = lastId;
        }
        _myId = myId;
        _buildDate = buildDate;
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _uniLinksSubscription?.cancel();
    _idFocusNode.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onConnect() {
    final id = _idController.id.trim();
    if (id.isEmpty) {
      showToast('请输入远程设备 ID 或 IP');
      return;
    }
    final pwd = _useAccessPassword && _passwordController.text.isNotEmpty
        ? _passwordController.text
        : null;
    connect(context, id, password: pwd);
  }

  void _copyMyId() {
    if (_myId.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _myId));
    showToast('已复制本机 ID');
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<FfiModel>(context);
    final p = VelaPalette.of(context);
    return Scaffold(
      backgroundColor: p.bgMain,
      body: SafeArea(
        child: Row(
          children: [
            _buildSidebar(p),
            Expanded(
              child: Container(
                color: p.bgMain,
                child: _buildMainContent(p),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar(VelaPalette p) {
    return SizedBox(
      width: 232,
      child: FrostedGlassContainer(
        color: p.sidebarGlass,
        blurSigma: 26,
        border: Border(
          right: BorderSide(color: p.borderHairline, width: 1),
        ),
        padding: const EdgeInsets.fromLTRB(14, 24, 14, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  const VelaLogoMark(size: 38),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vela',
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                        Text(
                          '极速远控',
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildNavItem(
              p: p,
              tab: _IpadNavTab.connection,
              icon: Icons.connected_tv_rounded,
              label: '连接',
            ),
            _buildNavItem(
              p: p,
              tab: _IpadNavTab.myDevices,
              icon: Icons.devices_rounded,
              label: '我的设备',
            ),
            _buildNavItem(
              p: p,
              tab: _IpadNavTab.favorites,
              icon: Icons.star_border_rounded,
              activeIcon: Icons.star_rounded,
              label: '收藏夹',
            ),
            _buildNavItem(
              p: p,
              tab: _IpadNavTab.settings,
              icon: Icons.settings_outlined,
              activeIcon: Icons.settings_rounded,
              label: '设置',
            ),
            _buildNavItem(
              p: p,
              tab: _IpadNavTab.about,
              icon: Icons.info_outline_rounded,
              activeIcon: Icons.info_rounded,
              label: '关于 Vela',
            ),
            const Spacer(),
            _buildLocalIdCard(p),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required VelaPalette p,
    required _IpadNavTab tab,
    required IconData icon,
    IconData? activeIcon,
    required String label,
  }) {
    final selected = _currentNav == tab;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            setState(() {
              _currentNav = tab;
              if (tab != _IpadNavTab.settings) {
                _showAdvancedSettings = false;
              }
            });
            if (tab == _IpadNavTab.myDevices) {
              gFFI.abModel.pullAb(force: null, quiet: true);
            }
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? p.sidebarActivePill : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? p.borderHairline : Colors.transparent,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected ? (activeIcon ?? icon) : icon,
                  size: 19,
                  color: selected ? p.accentBlue : p.textSecondary,
                ),
                const SizedBox(width: 11),
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? p.textPrimary : p.textSecondary,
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

  Widget _buildLocalIdCard(VelaPalette p) {
    final displayId = _myId.isEmpty ? '--- --- ---' : formatID(_myId);
    final isReady = _myId.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.idCardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.borderHairline, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '本机 ID',
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  displayId,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: _copyMyId,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.copy_rounded,
                    size: 17,
                    color: p.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isReady ? p.onlineGreen : p.offlineGray,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                isReady ? '就绪，可连接' : '正在初始化...',
                style: TextStyle(
                  color: isReady ? p.onlineGreen : p.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(VelaPalette p) {
    switch (_currentNav) {
      case _IpadNavTab.connection:
        return _buildConnectionWorkspace(p);
      case _IpadNavTab.myDevices:
        final isAbLoggedIn = gFFI.userModel.isLogin && !bind.isDisableAb();
        return _buildSectionWrapper(
          p: p,
          title: '我的设备',
          subtitle: isAbLoggedIn
              ? '已登录账户与地址簿设备'
              : '局域网内自动发现的设备（点击卡片即可直连）',
          child: isAbLoggedIn ? const AddressBook() : DiscoveredPeersView(),
        );
      case _IpadNavTab.favorites:
        return _buildSectionWrapper(
          p: p,
          title: '收藏夹',
          subtitle: '常用远程设备快捷入口',
          child: FavoritePeersView(),
        );
      case _IpadNavTab.settings:
        if (_showAdvancedSettings) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton.icon(
                  onPressed: () =>
                      setState(() => _showAdvancedSettings = false),
                  icon: Icon(Icons.arrow_back_ios_new_rounded,
                      size: 15, color: p.accentBlue),
                  label: Text('返回 Vela 设置',
                      style: TextStyle(
                          color: p.accentBlue, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 6),
                Expanded(child: SettingsPage()),
              ],
            ),
          );
        }
        return _buildSectionWrapper(
          p: p,
          title: '设置',
          subtitle: '深浅外观、硬件加速与网络偏好',
          child: VelaSettingsView(
            onOpenAdvancedSettings: () =>
                setState(() => _showAdvancedSettings = true),
          ),
        );
      case _IpadNavTab.about:
        return _buildAboutPage(p);
    }
  }

  Widget _buildConnectionWorkspace(VelaPalette p) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildConnectSearchBar(p),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '访问密码',
                style: TextStyle(
                  color: p.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 6),
              Transform.scale(
                scale: 0.8,
                child: Switch.adaptive(
                  value: _useAccessPassword,
                  activeColor: p.accentBlue,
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
                style: TextStyle(color: p.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: '输入访问密码（留空则连接时再输入）',
                  hintStyle: TextStyle(color: p.textMuted, fontSize: 13),
                  filled: true,
                  fillColor: p.inputBg,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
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
                onSubmitted: (_) => _onConnect(),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              _buildSubTabButton(p, '最近会话', 0),
              const SizedBox(width: 24),
              _buildSubTabButton(p, '已保存的设备', 1),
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

  Widget _buildConnectSearchBar(VelaPalette p) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: p.inputBg,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: p.borderMedium, width: 1),
      ),
      padding: const EdgeInsets.only(left: 16, right: 6),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: p.textMuted, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _idController,
              focusNode: _idFocusNode,
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: TextInputType.visiblePassword,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.4,
              ),
              decoration: InputDecoration(
                hintText: '输入远程设备 ID 或 IP 进行连接...',
                hintStyle: TextStyle(
                  color: p.textMuted,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onSubmitted: (_) => _onConnect(),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 38,
            decoration: BoxDecoration(
              color: p.accentBlue,
              borderRadius: BorderRadius.circular(9),
              boxShadow: [
                BoxShadow(
                  color: p.accentBlueGlow,
                  blurRadius: 14,
                  offset: const Offset(0, 3),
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
                      Icon(Icons.north_east_rounded,
                          color: Colors.white, size: 16),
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

  Widget _buildSubTabButton(VelaPalette p, String label, int index) {
    final active = _connectionSubTab == index;
    return GestureDetector(
      onTap: () => setState(() => _connectionSubTab = index),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: active ? p.textPrimary : p.textMuted,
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
              color: p.accentBlue,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionWrapper({
    required VelaPalette p,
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
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(color: p.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 18),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildAboutPage(VelaPalette p) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '关于 Vela',
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            constraints: const BoxConstraints(maxWidth: 540),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: p.cardBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.borderHairline, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const VelaLogoMark(size: 42),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vela for iPad',
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '内核版本 $version${_buildDate.isNotEmpty ? '  ($_buildDate)' : ''}',
                          style:
                              TextStyle(color: p.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Divider(color: p.borderHairline, height: 1),
                const SizedBox(height: 16),
                Text(
                  '• 深空灰 / 晨雾白双套毛玻璃主题，随时一键切换\n'
                  '• 内置连接自动匹配 iPad 屏幕比例，断开自动恢复原分辨率\n'
                  '• 悬浮毛玻璃圆球自动吸附屏幕左右边缘，展开居中展示完整控制条\n'
                  '• 完整保留加密传输、硬件加速、自建服务器与局域网直连',
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 13.5,
                    height: 1.75,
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
