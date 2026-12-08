import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/common/widgets/save_button.dart';
import 'package:keep_links/features/home/constants/constants.dart';
import 'package:keep_links/features/settings/bloc/app_settings_bloc.dart';
import 'package:keep_links/features/settings/bloc/app_settings_event.dart';
import 'package:keep_links/features/settings/bloc/app_settings_state.dart';
import 'package:keep_links/features/settings/service/app_settings_service.dart';
import 'package:keep_links/features/settings/view/widgets/erase_all_confirmation_widget.dart';
import 'package:keep_links/features/theme/colors.dart';
import 'package:keep_links/features/theme/theme.dart';
import 'package:keep_links/utils/utils.dart';

class AppSettingsPage extends StatelessWidget {
  const AppSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AppSettingsBloc(
        appSettingsService: GetIt.instance.get<AppSettingsService>(),
        urlStoreProvider: GetIt.instance.get<UrlStore>,
      ),
      child: AppSettingsView(),
    );
  }
}

class AppSettingsView extends StatelessWidget {
  const AppSettingsView({super.key});

  /// Nothing is deleted from the trash automatically in version 1, so the card
  /// is hidden.
  static const bool _showTrashRetentionCard = false;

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
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: SaveButton(
                  isEnabled: state.hasUnsavedChanges,
                  isLoading: state.isSaving,
                  onPressed: () {
                    context.read<AppSettingsBloc>().add(
                      const SaveSettingsRequested(),
                    );
                  },
                ),
              ),
            ],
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
                  const SizedBox(height: 4),
                  Text(
                    'Manage your digital library preferences.',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: KeepLinksColors.headerSubTitleColor,
                    ),
                  ),
                  const SizedBox(height: 32),
                  if (_showTrashRetentionCard) ...[
                    _buildTrashRetentionCard(
                      context,
                      retentionPeriod: state.newAppSettings.retentionPeriod,
                    ),
                    const SizedBox(height: 16),
                  ],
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

  Widget _buildTrashRetentionCard(
    BuildContext context, {
    required int retentionPeriod,
  }) {
    const sliderThumbColor = Color(0xFF7A3E26);
    const rangeLabelTextColor = Color(0xFF85736C);

    return _buildCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Trash Retention'),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Auto-delete after',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF52443D),
                ),
              ),
              Text(
                '$retentionPeriod Days',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF895032),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: const Color(0xFFC7B8AD),
              inactiveTrackColor: const Color(0xFFEFE6DF),
              thumbColor: sliderThumbColor,
              overlayColor: sliderThumbColor.withValues(alpha: 0.1),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
              trackShape: const RoundedRectSliderTrackShape(),
              padding: EdgeInsets.zero,
            ),
            child: Slider(
              value: retentionPeriod.toDouble(),
              min: 1,
              max: 90,
              onChanged: (value) {
                final days = value.toInt();
                if (days == retentionPeriod) return;
                context.read<AppSettingsBloc>().add(
                  TrashRetentionChanged(days),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '1 day',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: rangeLabelTextColor,
                ),
              ),
              Text(
                '90 days',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: rangeLabelTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D2926).withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Color(0xFF9E8E85),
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
