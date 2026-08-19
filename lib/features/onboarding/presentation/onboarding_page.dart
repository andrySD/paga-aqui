import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paga_aqui/extensions/build_context_extension.dart';
import 'package:paga_aqui/features/app/navigation/app_page_transitions.dart';
import 'package:paga_aqui/features/license/bloc/license_bloc.dart';
import 'package:paga_aqui/features/app/navigation/app_routes.dart';
import 'package:paga_aqui/features/app/widgets/primary_button.dart';
import 'package:paga_aqui/features/onboarding/bloc/onboarding_bloc.dart';
import 'package:paga_aqui/features/onboarding/presentation/dotlottie_decoder.dart';
import 'package:paga_aqui/generated/assets.gen.dart';
import 'package:paga_aqui/generated/fonts.gen.dart';
import 'package:paga_aqui/l10n/app_localizations.dart';

/// First-run carousel: Lottie page, title, subtitle, skip / next / get started.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = context.colorScheme;

    return BlocListener<OnboardingBloc, OnboardingState>(
      listenWhen: (previous, current) =>
          !previous.completed && current.completed,
      listener: (context, state) {
        const LicenseStartupRoute().go(context);
        context.read<LicenseBloc>().add(
          const LicenseEvent.onboardingCompleted(),
        );
      },
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          context.read<OnboardingBloc>().add(
            const OnboardingEvent.backPressed(),
          );
        },
        child: Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: BlocBuilder<OnboardingBloc, OnboardingState>(
                builder: (context, state) {
                  final titleStyle = theme.textTheme.headlineSmall?.copyWith(
                    fontFamily: FontFamily.fraunces,
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                    letterSpacing: -0.5,
                  );
                  final subtitleStyle = theme.textTheme.titleMedium?.copyWith(
                    fontFamily: FontFamily.fraunces,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                    color: colors.inputHint,
                  );

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: state.completed
                              ? null
                              : () => context.read<OnboardingBloc>().add(
                                  const OnboardingEvent.skipPressed(),
                                ),
                          child: Text(l10n.onboardingSkip),
                        ),
                      ),
                      Expanded(
                        child: _OnboardingPager(
                          titleStyle: titleStyle,
                          subtitleStyle: subtitleStyle,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _PageDots(pageIndex: state.pageIndex),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: state.isLastPage
                            ? l10n.onboardingGetStarted
                            : l10n.onboardingNext,
                        onPressed: state.completed
                            ? null
                            : () {
                                final bloc = context.read<OnboardingBloc>();
                                if (state.isLastPage) {
                                  bloc.add(
                                    const OnboardingEvent.getStartedPressed(),
                                  );
                                } else {
                                  bloc.add(const OnboardingEvent.nextPressed());
                                }
                              },
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPager extends StatefulWidget {
  const _OnboardingPager({
    required this.titleStyle,
    required this.subtitleStyle,
  });

  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;

  @override
  State<_OnboardingPager> createState() => _OnboardingPagerState();
}

class _OnboardingPagerState extends State<_OnboardingPager> {
  late final PageController _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocListener<OnboardingBloc, OnboardingState>(
      listenWhen: (previous, current) =>
          previous.pageIndex != current.pageIndex,
      listener: (context, state) {
        if (!_controller.hasClients) return;
        final current = _controller.page?.round() ?? _controller.initialPage;
        if (current == state.pageIndex) return;
        _controller.animateToPage(
          state.pageIndex,
          duration: AppPageTransitions.duration,
          curve: AppPageTransitions.curve,
        );
      },
      child: PageView.builder(
        controller: _controller,
        itemCount: OnboardingBloc.pageCount,
        onPageChanged: (index) {
          context.read<OnboardingBloc>().add(
            OnboardingEvent.pageChanged(index: index),
          );
        },
        itemBuilder: (context, index) {
          final copy = _copyFor(l10n, index);
          return Column(
            children: [
              Expanded(
                child: Assets.onboarding.values[index].lottie(
                  decoder: decodeDotLottie,
                  repeat: true,
                  fit: BoxFit.contain,
                  frameBuilder: (context, child, composition) {
                    if (composition != null) return child;
                    return Center(
                      child: CircularProgressIndicator(
                        color: context.colorScheme.markerColor,
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.expand(),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                copy.title,
                style: widget.titleStyle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                copy.subtitle,
                style: widget.subtitleStyle,
                textAlign: TextAlign.center,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.pageIndex});

  final int pageIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < OnboardingBloc.pageCount; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i == pageIndex
                  ? colors.markerColor
                  : colors.navBarUnselected,
            ),
            child: const SizedBox(width: 8, height: 8),
          ),
        ],
      ],
    );
  }
}

({String title, String subtitle}) _copyFor(AppLocalizations l10n, int index) {
  switch (index) {
    case 0:
      return (
        title: l10n.onboardingPage1Title,
        subtitle: l10n.onboardingPage1Subtitle,
      );
    case 1:
      return (
        title: l10n.onboardingPage2Title,
        subtitle: l10n.onboardingPage2Subtitle,
      );
    case 2:
      return (
        title: l10n.onboardingPage3Title,
        subtitle: l10n.onboardingPage3Subtitle,
      );
    default:
      return (
        title: l10n.onboardingPage4Title,
        subtitle: l10n.onboardingPage4Subtitle,
      );
  }
}
