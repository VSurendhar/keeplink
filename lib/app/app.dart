import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:keep_links/features/home/view/home_page.dart';
import 'package:keep_links/features/settings/service/app_settings_service.dart';
import 'package:keep_links/features/skin/cubit/skin_cubit.dart';
import 'package:keep_links/features/skin/cubit/skin_state.dart';
import 'package:keep_links/features/skin/service/launcher_skin_service.dart';
import 'package:keep_links/utils/utils.dart';
import 'package:keep_links/features/link_form/view/link_form_page.dart';
import 'package:keep_links/features/logger/logger.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:keep_links/features/theme/theme.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final StreamSubscription<List<SharedMediaFile>> _intentSubscription;

  @override
  void initState() {
    super.initState();
    _intentSubscription = ReceiveSharingIntent.instance.getMediaStream().listen(
      _handleSharedMedia,
      onError: (Object err) {
        logError("getIntentDataStream error", err);
      },
    );

    ReceiveSharingIntent.instance.getInitialMedia().then(
      (value) {
        if (value.isEmpty) return;
        _handleSharedMedia(value);
        ReceiveSharingIntent.instance.reset();
      },
      onError: (Object err) {
        logError("getInitialMedia error", err);
      },
    );
  }

  void _handleSharedMedia(List<SharedMediaFile> files) {
    final sharedText = files.firstOrNull?.path ?? '';
    if (sharedText.isEmpty || !mounted) return;

    void pushLinkForm() {
      final navigator = _navigatorKey.currentState;
      if (navigator == null) return;
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => LinkFormPage(initialUrlString: sharedText),
        ),
      );
    }

    if (_navigatorKey.currentState != null) {
      pushLinkForm();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        pushLinkForm();
      });
    }
  }

  @override
  void dispose() {
    _intentSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SkinCubit(
        appSettingsService: GetIt.instance.get<AppSettingsService>(),
        launcherSkinService: GetIt.instance.get<LauncherSkinService>(),
      ),
      child: BlocListener<SkinCubit, SkinState>(
        listenWhen: (previous, current) =>
            current.action != null && previous.action != current.action,
        listener: _onSkinAction,
        child: AppView(navigatorKey: _navigatorKey),
      ),
    );
  }

  void _onSkinAction(BuildContext context, SkinState state) {
    final action = state.action;
    if (action == null) return;

    if (action is ShowToast) Utils.showToast(action.message);
    context.read<SkinCubit>().onActionHandled();
  }
}

class AppView extends StatelessWidget {
  const AppView({super.key, this.navigatorKey});

  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  Widget build(BuildContext context) {
    final skin = context.select((SkinCubit cubit) => cubit.state.skin);

    return MaterialApp(
      navigatorKey: navigatorKey,
      theme: KeepLinksTheme.light(KeepLinksColors.of(skin)),
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: KeepLinksTheme.systemOverlayStyle(context.colors),
        child: child ?? const SizedBox.shrink(),
      ),
      home: const HomePage(),
    );
  }
}
