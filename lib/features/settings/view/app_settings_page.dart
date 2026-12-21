import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/features/home/constants/constants.dart';
import 'package:keep_links/features/privacy_policy/bloc/privacy_policy_bloc.dart';
import 'package:keep_links/features/privacy_policy/bloc/privacy_policy_event.dart';
import 'package:keep_links/features/settings/bloc/app_settings_bloc.dart';
import 'package:keep_links/features/settings/bloc/app_settings_event.dart';
import 'package:keep_links/features/settings/bloc/app_settings_state.dart';
import 'package:keep_links/features/settings/view/widgets/erase_all_confirmation_widget.dart';
import 'package:keep_links/features/theme/colors.dart';
import 'package:keep_links/features/theme/theme.dart';
import 'package:keep_links/utils/utils.dart';

class AppSettingsPage extends StatelessWidget {
  const AppSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          AppSettingsBloc(urlStoreProvider: GetIt.instance.get<UrlStore>),
      child: AppSettingsView(),
    );
  }
}

class AppSettingsView extends StatelessWidget {
  const AppSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AppSettingsBloc, AppSettingsState>(
      listenWhen: (previous, current) =>
          current.action != null && previous.action != current.action,
      listener: (context, state) {
        final action = state.action;
        if (action == null) return;

        if (action is ShowToast) {
          Utils.showToast(action.message);
        } else if (action is ShowEraseDialog) {
          _showEraseDataConfirmation(context);
        }

        // Clear the action immediately so the same action can be re-triggered.
        context.read<AppSettingsBloc>().add(const ActionHandled());
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: KeepLinksTheme.secondaryLight,
          appBar: AppBar(
            backgroundColor: KeepLinksTheme.secondaryLight,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: true,
            title: Text(
              'Keep Links',
              style: TextStyle(
                color: KeepLinksColors.appBarTitleColor,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ),
          body: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: KeepLinksColors.headerTitleColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPrivacyPolicyCard(context),
                  const SizedBox(height: 16),
                  _buildEraseDataCard(context),
                  const SizedBox(height: paddingForBottomNavBar),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPrivacyPolicyCard(BuildContext context) {
    final borderRadius = BorderRadius.circular(24);

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(
          color: KeepLinksColors.appBarTitleColor.withValues(alpha: 0.2),
        ),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Icon(
          Symbols.privacy_tip,
          color: KeepLinksColors.appBarTitleColor,
        ),
        title: Text(
          'Privacy Policy',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: KeepLinksColors.headerTitleColor,
          ),
        ),
        trailing: Icon(
          Symbols.open_in_new,
          size: 20,
          color: KeepLinksColors.headerSubTitleColor,
        ),
        onTap: () {
          context.read<PrivacyPolicyBloc>().add(const OnVisitClicked());
        },
      ),
    );
  }

  Widget _buildEraseDataCard(BuildContext context) {
    const dangerActionColor = Color(0xFFBA1A1A);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          context.read<AppSettingsBloc>().add(const ShowEraseDialogRequested());
        },
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF5F3),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: dangerActionColor.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFFDE4E1),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Symbols.delete_forever,
                  color: dangerActionColor,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Erase All Data',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: dangerActionColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEraseDataConfirmation(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => EraseAllConfirmationWidget(
        onErase: () {
          context.read<AppSettingsBloc>().add(const EraseAllRequested());
        },
      ),
    );
  }
}
