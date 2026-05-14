import 'dart:math' as math;
import 'package:example/widget/skeleton_item.dart';
import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart';
import 'package:flutter/material.dart';
import 'package:easy_refresh/easy_refresh.dart';
import 'package:get/get.dart';

class SecondaryTabBarViewPage extends StatefulWidget {
  const SecondaryTabBarViewPage({super.key});

  @override
  State<SecondaryTabBarViewPage> createState() =>
      _SecondaryTabBarViewPageState();
}

class _SecondaryTabBarViewPageState extends State<SecondaryTabBarViewPage>
    with SingleTickerProviderStateMixin {
  late EasyRefreshController _controller;
  final _listenable = IndicatorStateListenable();
  late TabController _tabController;
  int _listCount = 20;
  int _gridCount = 20;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _controller = EasyRefreshController();
  }

  @override
  void dispose() {
    _controller.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final themeData = Theme.of(context);
    return Scaffold(
      body: EasyRefresh.builder(
          controller: _controller,
          canInitializeIndicatorInNested: true,
          isNested: true,
          footer: ClassicFooter(
            position: IndicatorPosition.locator,
            dragText: 'Pull to load'.tr,
            armedText: 'Release ready'.tr,
            readyText: 'Loading...'.tr,
            processingText: 'Loading...'.tr,
            processedText: 'Succeeded'.tr,
            noMoreText: 'No more'.tr,
            failedText: 'Failed'.tr,
            messageText: 'Last updated at %T'.tr,
          ),
          header: SecondaryBuilderHeader(
              secondaryDimension: mediaQuery.size.height -
                  kToolbarHeight -
                  mediaQuery.padding.top -
                  100,
              listenable: _listenable,
              header: ClassicHeader(
                  mainAxisAlignment: MainAxisAlignment.end,
                  position: IndicatorPosition.locator,
                  clipBehavior: Clip.none,
                  dragText: 'Pull to refresh'.tr,
                  armedText: 'Release ready'.tr,
                  readyText: 'Refreshing...'.tr,
                  processingText: 'Refreshing...'.tr,
                  processedText: 'Succeeded'.tr,
                  noMoreText: 'No more'.tr,
                  failedText: 'Failed'.tr,
                  messageText: 'Last updated at %T'.tr,
                  safeArea: false,
                  clamping: true),
              builder: (BuildContext context, IndicatorState state,
                  Indicator indicator) {
                final mode = state.mode;
                final offset = state.offset;
                final actualSecondaryTriggerOffset =
                    state.actualSecondaryTriggerOffset!;
                final actualTriggerOffset = state.actualTriggerOffset;

                double scale = 1;
                if (state.offset > state.actualTriggerOffset) {
                  scale = math.max(
                      0.0,
                      (actualSecondaryTriggerOffset - offset) /
                          (actualSecondaryTriggerOffset - actualTriggerOffset));
                }

                return Stack(clipBehavior: Clip.none, children: [
                  SizedBox(
                      height: math.max(state.offset, 0.01),
                      width: double.infinity),
                  Positioned(
                      right: 0,
                      left: 0,
                      bottom: 0,
                      height: mediaQuery.size.height,
                      child: Container(
                        color: Colors.yellow,
                        child: Placeholder(color: Colors.red),
                      )),
                  Opacity(
                    opacity: (mode == IndicatorMode.secondaryReady ||
                            mode == IndicatorMode.secondaryOpen ||
                            mode == IndicatorMode.secondaryClosing)
                        ? 0
                        : scale,
                    child: indicator.build(context, state),
                  ),
                ]);
              },
              secondaryTriggerOffset: 120),
          onRefresh: () async {
            await Future.delayed(const Duration(seconds: 2), () {
              if (mounted) {
                setState(() {
                  if (_tabController.index == 0) {
                    _listCount = 20;
                  } else {
                    _gridCount = 20;
                  }
                });
              }
              _controller.finishRefresh();
            });
          },
          onLoad: () async {
            await Future.delayed(const Duration(seconds: 2), () {
              if (mounted) {
                setState(() {
                  if (_tabController.index == 0) {
                    _listCount += 10;
                  } else {
                    _gridCount += 10;
                  }
                });
                _controller.finishLoad();
              }
            });
          },
          childBuilder: (context, physics) => ScrollConfiguration(
                behavior: const ERScrollBehavior(),
                child: ExtendedNestedScrollView(
                  physics: physics,
                  onlyOneScrollInBody: true,
                  pinnedHeaderSliverHeightBuilder: () {
                    return MediaQuery.of(context).padding.top +
                        kToolbarHeight +
                        46.0;
                  },
                  headerSliverBuilder: (context, innerBoxIsScrolled) => [
                    ValueListenableBuilder<IndicatorState?>(
                        valueListenable: _listenable,
                        builder: (context, state, child) {
                          final mode = state?.mode;

                          final isSecondaryForeground =
                              mode == IndicatorMode.secondaryOpen ||
                                  mode == IndicatorMode.secondaryClosing;

                          return SliverAppBar(
                            pinned: true,
                            title: Text("个人主页"),
                            backgroundColor: Colors.transparent,
                            forceMaterialTransparency: true,
                            automaticallyImplyLeading: !isSecondaryForeground,
                            expandedHeight: kToolbarHeight + 100,
                            flexibleSpace: FlexibleSpaceBar(),
                            leading: isSecondaryForeground
                                ? BackButton(
                                    onPressed: _controller.closeHeaderSecondary,
                                  )
                                : null,
                            actions: [
                              if (!isSecondaryForeground)
                                IconButton(
                                  onPressed: () async {
                                    await _controller.openHeaderSecondary();
                                  },
                                  icon: const Icon(Icons.more_horiz),
                                ),
                            ],
                          );
                        }),
                    const HeaderLocator.sliver(clearExtent: false),
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _TabBarSliverDelegate(
                        TabBar(
                          controller: _tabController,
                          labelColor: themeData.colorScheme.primary,
                          indicatorColor: themeData.colorScheme.primary,
                          tabs: const <Widget>[
                            Tab(
                              text: 'List',
                            ),
                            Tab(
                              text: 'Grid',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  body: TabBarView(
                    controller: _tabController,
                    children: <Widget>[
                      ExtendedVisibilityDetector(
                        uniqueKey: const Key('Tab0'),
                        child: _AutomaticKeepAlive(
                          child: CustomScrollView(
                            physics: physics,
                            slivers: [
                              SliverList(
                                  delegate: SliverChildBuilderDelegate(
                                      (context, index) {
                                return const SkeletonItem();
                              }, childCount: _listCount)),
                              const FooterLocator.sliver(),
                            ],
                          ),
                        ),
                      ),
                      ExtendedVisibilityDetector(
                        uniqueKey: const Key('Tab1'),
                        child: _AutomaticKeepAlive(
                          child: CustomScrollView(
                            physics: physics,
                            slivers: [
                              SliverGrid(
                                  delegate: SliverChildBuilderDelegate(
                                      (context, index) {
                                    return const SkeletonItem(
                                      direction: Axis.horizontal,
                                    );
                                  }, childCount: _gridCount),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    childAspectRatio: 6 / 7,
                                  )),
                              const FooterLocator.sliver(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )),
    );
  }
}

class _TabBarSliverDelegate extends SliverPersistentHeaderDelegate {
  _TabBarSliverDelegate(this.tabBar);

  final TabBar tabBar;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _TabBarSliverDelegate oldDelegate) {
    return oldDelegate.tabBar != tabBar;
  }
}

class _AutomaticKeepAlive extends StatefulWidget {
  final Widget child;

  const _AutomaticKeepAlive({
    required this.child,
  });

  @override
  State<_AutomaticKeepAlive> createState() => _AutomaticKeepAliveState();
}

class _AutomaticKeepAliveState extends State<_AutomaticKeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }

  @override
  bool get wantKeepAlive => true;
}
