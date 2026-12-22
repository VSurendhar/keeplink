import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/features/dashboard/view/dashboard_page.dart';
import 'package:keep_links/features/developer_options/view/developer_option_page.dart';
import 'package:keep_links/features/folder/view/folder_page.dart';
import 'package:keep_links/features/home/cubit/home_cubit.dart';
import 'package:keep_links/features/home/cubit/home_state.dart';
import 'package:keep_links/features/home/view/widgets/home_bottom_nav_bar.dart';
import 'package:keep_links/features/privacy_policy/bloc/privacy_policy_bloc.dart';
import 'package:keep_links/features/privacy_policy/bloc/privacy_policy_event.dart';
import 'package:keep_links/features/privacy_policy/bloc/privacy_policy_state.dart';
import 'package:keep_links/features/privacy_policy/view/show_privacy_policy_sheet.dart';
import 'package:keep_links/features/settings/service/app_settings_service.dart';
import 'package:keep_links/features/startup_sweep/bloc/startup_sweep_bloc.dart';
import 'package:keep_links/features/startup_sweep/bloc/startup_sweep_event.dart';
import 'package:keep_links/features/settings/view/app_settings_page.dart';
import 'package:keep_links/utils/utils.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => HomeCubit()),
        BlocProvider(
          create: (_) => PrivacyPolicyBloc(
            appSettingsService: GetIt.instance.get<AppSettingsService>(),
          )..add(const OnInitEvent()),
        ),
        BlocProvider(
          // Lazy would skip the sweep: nothing reads this bloc.
          lazy: false,
          create: (_) => StartupSweepBloc(
            previewImageStorage: GetIt.instance.get<PreviewImageStorage>(),
            urlStore: GetIt.instance.get<UrlStore>(),
          )..add(const OnSweepRequested()),
        ),
      ],
      child: const HomeView(),
    );
  }
}

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedTab = context.select((HomeCubit cubit) => cubit.state.tab);
    final bottomNavItems = context.select(
      (HomeCubit cubit) => cubit.bottomNavItems,
    );

    final currentIndex = bottomNavItems.contains(selectedTab)
        ? bottomNavItems.indexOf(selectedTab)
        : 0;

    final scaffold = Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: currentIndex,
            children: bottomNavItems.map(_pageForTab).toList(),
          ),
          const Align(
            alignment: Alignment.bottomCenter,
            child: HomeBottomNavBar(),
          ),
        ],
      ),
    );

    return BlocListener<PrivacyPolicyBloc, PrivacyPolicyState>(
      listenWhen: (previous, current) =>
          current.action != null && previous.action != current.action,
      listener: _onPrivacyPolicyAction,
      child: scaffold,
    );
  }

  static Future<void> _onPrivacyPolicyAction(
    BuildContext context,
    PrivacyPolicyState state,
  ) async {
    final action = state.action;
    if (action == null) return;

    final bloc = context.read<PrivacyPolicyBloc>();
    // Cleared first, so the same action can be triggered again.
    bloc.add(const OnActionHandled());

    switch (action) {
      case ShowToast():
        Utils.showToast(action.message);
      case ShowPrivacyPolicySheet():
        final isVisitTapped = await showPrivacyPolicySheet(context);
        bloc.add(
          isVisitTapped == true
              ? const OnVisitClicked()
              : const OnSheetDismissed(),
        );
    }
  }

  static Widget _pageForTab(HomeTab tab) {
    return switch (tab) {
      HomeTab.home => const DashboardPage(),
      HomeTab.folder => const FolderPage(),
      HomeTab.settings => const AppSettingsPage(),
      HomeTab.developerOption => const DeveloperOptionPage(),
    };
  }
}
