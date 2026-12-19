import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:project_tweety/data/repositories/auth/profile.model.dart';
import 'package:project_tweety/l10n/app_localizations.dart';
import 'package:project_tweety/presentation/widgets/page_scaffold.widget.dart';

import '../../widgets/account/account.cubit.dart';
import '../../widgets/account/account_avatar.widget.dart';
import '../../widgets/account/account_modal.widget.dart';
import 'bloc/home.bloc.dart';

class Home extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => GetIt.I<HomeBloc>()..add(const HomeStarted()),
        ),
        BlocProvider(create: (_) => GetIt.I<AccountCubit>()),
      ],
      child: const _HomeView(),
    );
  }
}

/// The Home tab: the page chrome with the account action, over an empty body.
class _HomeView extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PageScaffold(
      title: l10n.homeTab,
      kind: PageKind.display,
      trailingAction: ToolBarAction.avatar(
        avatar: BlocSelector<AccountCubit, AccountState, Profile>(
          selector: (state) => state.profile,
          builder: (context, profile) =>
              AccountAvatar(profile: profile, size: 32),
        ),
        tooltip: l10n.accountAvatarLabel,
        onPressed: () => unawaited(showAccountModal(context)),
      ),
      body: const SizedBox.shrink(),
    );
  }
}
