import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/data/models/contact/contact_message_source.dart';
import 'package:paga_aqui/data/repositories/contact/contact_message_repository.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/contact/presentation/contact_write_button.dart';
import 'package:paga_aqui/features/license/bloc/license_bloc.dart';
import 'package:paga_aqui/generated/fonts.gen.dart';

class TrialIntroPage extends StatelessWidget {
  const TrialIntroPage({super.key, this.contactMessageRepository});

  final ContactMessageRepository? contactMessageRepository;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colorScheme;
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 44,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.trialIntroEyebrow,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.trialIntroAccent,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.8,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.trialIntroTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontFamily: FontFamily.fraunces,
                            fontWeight: FontWeight.w600,
                            height: 1.12,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.trialIntroBody,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.inputLabel,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Semantics(
                          label: l10n.trialIntroHeroSemantics,
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: colors.trialIntroCard,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: colors.trialIntroAccent.withValues(
                                  alpha: 0.28,
                                ),
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.hourglass_top_rounded,
                                  color: colors.trialIntroAccent,
                                  size: 34,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.trialIntroDurationTitle,
                                  style: theme.textTheme.displaySmall?.copyWith(
                                    color: colors.trialIntroAccent,
                                    fontFamily: FontFamily.fraunces,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  l10n.trialIntroDurationBody,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.inputLabel,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Divider(
                                  color: colors.trialIntroAccent.withValues(
                                    alpha: 0.18,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.map_outlined,
                                      color: colors.trialIntroAccent,
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                      child: Text(
                                        l10n.trialIntroAccessTitle,
                                        style: theme.textTheme.bodyLarge
                                            ?.copyWith(
                                              color: colors.inputLabel,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.cloud_done_outlined,
                              size: 18,
                              color: colors.inputLabel,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                l10n.trialIntroOnlineNote,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.inputLabel,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        const SizedBox(height: 28),
                        BlocSelector<LicenseBloc, LicenseState, bool>(
                          selector: (state) => state.isClaimingTrial,
                          builder: (context, isClaiming) {
                            return PrimaryButton(
                              key: const Key('trial-start-button'),
                              label: l10n.trialStart,
                              isLoading: isClaiming,
                              onPressed: () => context.read<LicenseBloc>().add(
                                const LicenseEvent.startTrialPressed(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          key: const Key('trial-buy-button'),
                          onPressed: () =>
                              const LicenseRoute(manage: true).push(context),
                          child: Text(l10n.licensePurchase),
                        ),
                        ContactWriteButton(
                          source: ContactMessageSource.trial,
                          repository: contactMessageRepository,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
