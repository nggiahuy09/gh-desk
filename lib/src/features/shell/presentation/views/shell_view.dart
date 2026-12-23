import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/feature_registry/presentation/feature_pages.dart';
import '../../../../shared/helpers/layout/gd_layout.dart';
import '../../../home/presentation/views/home_page.dart';
import '../../../reminders/presentation/widgets/reminder_card_overlay_widget.dart';
import '../blocs/shell_bloc.dart';
import '../widgets/shell_page_indicator_widget.dart';

// Home, then the page of every active module, swiped sideways, under the card of a fired reminder.
final class ShellView extends StatelessWidget {
  const ShellView({required this.pages, super.key});

  final FeaturePages pages;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      fit: StackFit.expand,
      children: [
        BlocSelector<ShellBloc, ShellState, List<String>>(
          selector: (state) => state.moduleIds,
          builder: (_, moduleIds) => _ShellPager(moduleIds: moduleIds, pages: pages),
        ),
        const ReminderCardOverlayWidget(),
      ],
    ),
  );
}

final class _ShellPager extends StatefulWidget {
  const _ShellPager({required this.moduleIds, required this.pages});

  final List<String> moduleIds;
  final FeaturePages pages;

  @override
  State<_ShellPager> createState() => _ShellPagerState();
}

final class _ShellPagerState extends State<_ShellPager> {
  final _controller = PageController();

  // Canvas distance from the bottom edge to the indicator.
  static const double _indicatorBottom = 7.0;

  // The module whose page is showing; null while Home is.
  String? _currentModuleId;
  int _currentIndex = 0;

  @override
  void didUpdateWidget(_ShellPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.moduleIds, widget.moduleIds)) _followCurrentPage();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Pages before the current one may have come or gone, so it is found again by module id.
  // A page that is gone falls back to Home. The jump waits for the new pages to be laid out.
  void _followCurrentPage() {
    final currentModuleId = _currentModuleId;
    final index = currentModuleId == null ? 0 : widget.moduleIds.indexOf(currentModuleId) + 1;
    if (index == 0) _currentModuleId = null;
    _currentIndex = index;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _controller.hasClients) _controller.jumpToPage(index);
    });
  }

  // Page 0 is Home; module pages follow in the order of moduleIds.
  void _onPageChanged(int index) => setState(() {
    _currentIndex = index;
    _currentModuleId = index == 0 ? null : widget.moduleIds.elementAtOrNull(index - 1);
  });

  @override
  Widget build(BuildContext context) {
    final pageCount = widget.moduleIds.length + 1;

    return Stack(
      children: [
        PageView(
          controller: _controller,
          onPageChanged: _onPageChanged,
          children: [
            const HomePage(),
            for (final moduleId in widget.moduleIds)
              KeyedSubtree(
                key: ValueKey(moduleId),
                child: Builder(builder: widget.pages.builderOf(moduleId)!),
              ),
          ],
        ),
        if (pageCount > 1)
          Positioned(
            left: 0.0,
            right: 0.0,
            bottom: context.gdLayout.scaled(_indicatorBottom),
            child: Center(
              child: ShellPageIndicatorWidget(currentIndex: _currentIndex.clamp(0, pageCount - 1), pageCount: pageCount),
            ),
          ),
      ],
    );
  }
}
