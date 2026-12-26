import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keep_links/features/home/cubit/home_cubit.dart';

import 'bottom_nav_icon.dart';

import 'package:keep_links/features/theme/keep_links_colors.dart';

class HomeBottomNavBar extends StatelessWidget {
  const HomeBottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedTab = context.select((HomeCubit cubit) => cubit.state.tab);
    final bottomNavItems = context.select(
      (HomeCubit cubit) => cubit.bottomNavItems,
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                color: KeepLinksColors.current.surface,
                boxShadow: [
                  BoxShadow(
                    color: KeepLinksColors.current.overlay.withValues(
                      alpha: 0.05,
                    ),
                    blurRadius: 20,
                    spreadRadius: 1,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 16,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ...bottomNavItems.map(
                      (tab) => BottomNavIcon(
                        filledIcon: tab.filledIcon,
                        unfilledIcon: tab.unfilledIcon,
                        isSelected: selectedTab == tab,
                        onPressed: () {
                          context.read<HomeCubit>().setTab(tab);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
