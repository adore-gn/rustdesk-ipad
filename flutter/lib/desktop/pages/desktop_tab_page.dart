import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/pages/desktop_home_page.dart';
import 'package:flutter_hbb/desktop/pages/desktop_setting_page.dart';
import 'package:flutter_hbb/desktop/widgets/tabbar_widget.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:flutter_hbb/utils/multi_window_manager.dart';
import 'package:get/get.dart';
import 'package:window_manager/window_manager.dart';

import '../../common/shared_state.dart';
import '../../mobile/ipad_theme.dart';

class DesktopTabPage extends StatefulWidget {
  const DesktopTabPage({Key? key}) : super(key: key);

  @override
  State<DesktopTabPage> createState() => _DesktopTabPageState();

  static void onAddSetting(
      {SettingsTabKey initialPage = SettingsTabKey.general}) {
    try {
      DesktopTabController tabController = Get.find<DesktopTabController>();
      tabController.add(TabInfo(
          key: kTabLabelSettingPage,
          label: kTabLabelSettingPage,
          selectedIcon: Icons.build_sharp,
          unselectedIcon: Icons.build_outlined,
          page: DesktopSettingPage(
            key: const ValueKey(kTabLabelSettingPage),
            initialTabkey: initialPage,
          )));
    } catch (e) {
      debugPrintStack(label: '$e');
    }
  }
}

class _DesktopTabPageState extends State<DesktopTabPage> with WindowListener {
  final tabController = DesktopTabController(tabType: DesktopTabType.main);

  _DesktopTabPageState() {
    RemoteCountState.init();
    Get.put<DesktopTabController>(tabController);
    tabController.add(TabInfo(
        key: kTabLabelHomePage,
        label: kTabLabelHomePage,
        selectedIcon: Icons.home_sharp,
        unselectedIcon: Icons.home_outlined,
        closable: false,
        page: DesktopHomePage(
          key: const ValueKey(kTabLabelHomePage),
        )));
    if (bind.isIncomingOnly()) {
      tabController.onSelected = (key) {
        if (key == kTabLabelHomePage) {
          windowManager.setSize(getIncomingOnlyHomeSize());
          setResizable(false);
        } else {
          windowManager.setSize(getIncomingOnlySettingsSize());
          setResizable(true);
        }
      };
    }
  }

  @override
  void initState() {
    super.initState();
    if (isWindows) {
      windowManager.addListener(this);
      Future.delayed(const Duration(milliseconds: 500), () {
        windowManager.isMaximized().then((maximized) {
          if (mounted && stateGlobal.isMaximized.value != maximized) {
            setState(() => stateGlobal.setMaximized(maximized));
          }
        });
      });
    }
  }

  @override
  void dispose() {
    if (isWindows) {
      windowManager.removeListener(this);
    }
    Get.delete<DesktopTabController>();
    super.dispose();
  }

  Future<void> _saveMainWindowFrame({bool? flush}) async {
    try {
      await saveWindowPosition(WindowType.Main, flush: flush);
    } catch (e) {
      debugPrint('Error saving window position: $e');
    }
  }

  @override
  void onWindowFocus() {
    stateGlobal.isFocused.value = true;
  }

  @override
  void onWindowBlur() {
    stateGlobal.isFocused.value = false;
  }

  @override
  void onWindowMinimize() {
    stateGlobal.setMinimized(true);
    stateGlobal.setMaximized(false);
    super.onWindowMinimize();
  }

  @override
  void onWindowMaximize() {
    stateGlobal.setMinimized(false);
    stateGlobal.setMaximized(true);
    _saveMainWindowFrame();
    if (mounted) setState(() {});
    super.onWindowMaximize();
  }

  @override
  void onWindowUnmaximize() {
    stateGlobal.setMinimized(false);
    stateGlobal.setMaximized(false);
    _saveMainWindowFrame();
    if (mounted) setState(() {});
    super.onWindowUnmaximize();
  }

  @override
  void onWindowMoved() {
    _saveMainWindowFrame();
    super.onWindowMoved();
  }

  @override
  void onWindowResized() {
    _saveMainWindowFrame();
    super.onWindowResized();
  }

  @override
  void onWindowClose() async {
    await _saveMainWindowFrame(flush: true);
    if (rustDeskWinManager.getActiveWindows().contains(kMainWindowId)) {
      await rustDeskWinManager.unregisterActiveWindow(kMainWindowId);
    }
    await windowManager.hide();
    super.onWindowClose();
  }

  @override
  Widget build(BuildContext context) {
    if (isWindows) {
      final p = VelaPalette.of(context);
      final velaWindow = Scaffold(
        backgroundColor: p.bgMain,
        body: Column(
          children: [
            _buildVelaWindowsTitleBar(p),
            const Expanded(child: DesktopHomePage()),
          ],
        ),
      );
      return Obx(
        () => DragToResizeArea(
          resizeEdgeSize: stateGlobal.resizeEdgeSize.value,
          enableResizeEdges: windowManagerEnableResizeEdges,
          child: velaWindow,
        ),
      );
    }

    final tabWidget = Container(
        child: Scaffold(
            backgroundColor: Theme.of(context).colorScheme.background,
            body: DesktopTab(
              controller: tabController,
              tail: Offstage(
                offstage: bind.isIncomingOnly() || bind.isDisableSettings(),
                child: ActionIcon(
                  message: 'Settings',
                  icon: IconFont.menu,
                  onTap: DesktopTabPage.onAddSetting,
                  isClose: false,
                ),
              ),
            )));
    return isMacOS || kUseCompatibleUiMode
        ? tabWidget
        : Obx(
            () => DragToResizeArea(
              resizeEdgeSize: stateGlobal.resizeEdgeSize.value,
              enableResizeEdges: windowManagerEnableResizeEdges,
              child: tabWidget,
            ),
          );
  }

  Widget _buildVelaWindowsTitleBar(VelaPalette p) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: p.bgMain,
        border: Border(
          bottom: BorderSide(color: p.borderHairline, width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: DragToMoveArea(
              child: Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Row(
                  children: [
                    const VelaLogoMark(size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Vela',
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _VelaWinCaptionButton(
            p: p,
            icon: Icons.remove_rounded,
            onTap: () => windowManager.minimize(),
          ),
          Obx(
            () => _VelaWinCaptionButton(
              p: p,
              icon: stateGlobal.isMaximized.isTrue
                  ? Icons.filter_none_rounded
                  : Icons.crop_square_rounded,
              size: 14,
              onTap: () async {
                if (await windowManager.isMaximized()) {
                  await windowManager.unmaximize();
                } else {
                  await windowManager.maximize();
                }
              },
            ),
          ),
          _VelaWinCaptionButton(
            p: p,
            icon: Icons.close_rounded,
            isClose: true,
            onTap: () {
              Future.delayed(Duration.zero, () async {
                await windowManager.close();
              });
            },
          ),
        ],
      ),
    );
  }
}

class _VelaWinCaptionButton extends StatefulWidget {
  final VelaPalette p;
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final bool isClose;

  const _VelaWinCaptionButton({
    required this.p,
    required this.icon,
    required this.onTap,
    this.size = 16,
    this.isClose = false,
  });

  @override
  State<_VelaWinCaptionButton> createState() => _VelaWinCaptionButtonState();
}

class _VelaWinCaptionButtonState extends State<_VelaWinCaptionButton> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final bg = _hovering
        ? (widget.isClose ? const Color(0xFFE81123) : widget.p.subtleChipBg)
        : Colors.transparent;
    final fg = (_hovering && widget.isClose)
        ? Colors.white
        : widget.p.textSecondary;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 44,
          height: 36,
          color: bg,
          alignment: Alignment.center,
          child: Icon(
            widget.icon,
            size: widget.size,
            color: fg,
          ),
        ),
      ),
    );
  }
}
