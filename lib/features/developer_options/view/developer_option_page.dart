import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:keep_links/core/analytics/app_analytics.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/features/link_form/view/link_form_page.dart';
import 'package:keep_links/features/developer_options/cubit/developer_options_cubit.dart';
import 'package:keep_links/features/developer_options/cubit/developer_options_state.dart';
import 'package:keep_links/features/home/constants/constants.dart';
import 'package:keep_links/features/settings/service/app_settings_service.dart';
import 'package:keep_links/features/settings/view/app_settings_page.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:keep_links/features/trash/view/trash_page.dart';
import 'package:keep_links/utils/utils.dart';

class DeveloperOptionPage extends StatelessWidget {
  const DeveloperOptionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DeveloperOptionsCubit(
        appSettingsService: GetIt.instance.get<AppSettingsService>(),
        appAnalytics: GetIt.instance.get<AppAnalytics>(),
        urlStoreProvider: GetIt.instance.get<UrlStore>,
      ),
      child: const DeveloperOptionView(),
    );
  }
}

class DeveloperOptionView extends StatelessWidget {
  const DeveloperOptionView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<DeveloperOptionsCubit, DeveloperOptionsState>(
      listenWhen: (previous, current) =>
          current.action != null && previous.action != current.action,
      listener: (context, state) {
        final action = state.action;
        if (action == null) return;

        switch (action) {
          case ShowToast():
            Utils.showToast(action.message);
        }

        context.read<DeveloperOptionsCubit>().actionHandled();
      },
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final cubit = context.read<DeveloperOptionsCubit>();

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          'Developer Option',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: context.colors.title,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: paddingForBottomNavBar,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildSectionHeader(context, 'Data Store'),
              BlocSelector<DeveloperOptionsCubit, DeveloperOptionsState, bool>(
                selector: (state) => state.isMockStore,
                builder: (context, isMock) => _buildStoreToggleCard(
                  context,
                  isMock: isMock,
                  onChanged: cubit.setMockStore,
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionHeader(context, 'Pages'),
              _buildButton(
                context,
                title: 'Settings page',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AppSettingsPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildButton(
                context,
                title: 'Add Link URL Page',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LinkFormPage(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _buildButton(
                context,
                title: 'Trash Page',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const TrashPage()),
                  );
                },
              ),
              const SizedBox(height: 24),
              _buildSectionHeader(context, 'Setup & Seeding'),
              _buildButton(
                context,
                title: 'Initialize Database Setup',
                onPressed: cubit.initialDatabaseSetup,
              ),
              const SizedBox(height: 12),
              _buildButton(
                context,
                title: 'Initialize App Settings',
                onPressed: cubit.initialAppSettings,
              ),
              const SizedBox(height: 24),
              _buildSectionHeader(context, 'Analytics'),
              _buildButton(
                context,
                title: 'Trigger a Test Analytics',
                onPressed: cubit.onTestAnalyticsClicked,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 8),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: context.colors.textDisabled,
          ),
        ),
      ),
    );
  }

  Widget _buildStoreToggleCard(
    BuildContext context, {
    required bool isMock,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.divider, width: 1),
        boxShadow: [
          BoxShadow(
            color: context.colors.shadow.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mock URL Store',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: context.colors.title,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isMock
                      ? 'Using in-memory mock store'
                      : 'Using real database store',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: context.colors.subtitle,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isMock,
            activeThumbColor: context.colors.primaryDark,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildButton(
    BuildContext context, {
    required String title,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: context.colors.primary,
          foregroundColor: context.colors.accentStrong,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
