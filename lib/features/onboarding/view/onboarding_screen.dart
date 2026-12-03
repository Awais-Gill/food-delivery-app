import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../../../app/global_cubits.dart';
import '../../../app/locale_cubit.dart';
import '../../../core/app_strings.dart';

class _OnboardingPageData {
  final IconData icon;
  final String titleEn;
  final String titleDe;
  final String descEn;
  final String descDe;

  const _OnboardingPageData({
    required this.icon,
    required this.titleEn,
    required this.titleDe,
    required this.descEn,
    required this.descDe,
  });
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;

  static const _pages = [
    _OnboardingPageData(
      icon: Icons.fastfood_rounded,
      titleEn: 'Discover Local Favorites',
      titleDe: 'Lokale Favoriten entdecken',
      descEn: 'Browse top-rated restaurants and filter dishes by taste, rating, or veg.',
      descDe: 'Entdecke Top-Restaurants und filtere Gerichte nach Geschmack, Bewertung oder vegetarisch.',
    ),
    _OnboardingPageData(
      icon: Icons.tune_rounded,
      titleEn: 'Customize Every Bite',
      titleDe: 'Jeden Bissen anpassen',
      descEn: 'Pick sizes, add extra toppings, and apply promo codes in seconds.',
      descDe: 'Wähle Größen, füge Extras hinzu und löse Gutscheincodes in Sekunden ein.',
    ),
    _OnboardingPageData(
      icon: Icons.delivery_dining_rounded,
      titleEn: 'Track Live Delivery',
      titleDe: 'Lieferung live verfolgen',
      descEn: 'Follow your order step-by-step from kitchen prep to your doorstep.',
      descDe: 'Verfolge deine Bestellung Schritt für Schritt von der Küche bis an die Tür.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final isGerman = strings.isGerman;
    final colorScheme = Theme.of(context).colorScheme;

    return BlocListener<OnboardingCubit, OnboardingState>(
      listenWhen: (prev, curr) => prev.pageIndex != curr.pageIndex,
      listener: (context, state) {
        if (_pageController.hasClients &&
            _pageController.page?.round() != state.pageIndex) {
          _pageController.animateToPage(
            state.pageIndex,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          actions: [
            TextButton.icon(
              onPressed: () => context.read<LocaleCubit>().toggleLanguage(),
              icon: const Icon(Icons.language, size: 18),
              label: Text(isGerman ? 'DE' : 'EN'),
            ),
            TextButton(
              onPressed: () => context.read<OnboardingCubit>().skip(),
              child: Text(isGerman ? 'Überspringen' : 'Skip'),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) =>
                    context.read<OnboardingCubit>().setPage(index),
                itemBuilder: (context, index) {
                  final item = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 64,
                          backgroundColor: colorScheme.primaryContainer,
                          child: Icon(
                            item.icon,
                            size: 64,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 36),
                        Text(
                          isGerman ? item.titleDe : item.titleEn,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          isGerman ? item.descDe : item.descEn,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            BlocSelector<OnboardingCubit, OnboardingState, int>(
              selector: (state) => state.pageIndex,
              builder: (context, currentIndex) {
                final isLast = currentIndex == _pages.length - 1;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(_pages.length, (index) {
                          final active = index == currentIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.only(right: 8),
                            height: 8,
                            width: active ? 24 : 8,
                            decoration: BoxDecoration(
                              color: active
                                  ? colorScheme.primary
                                  : colorScheme.outlineVariant,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                      FilledButton(
                        onPressed: () => context.read<OnboardingCubit>().next(),
                        child: Text(
                          isLast
                              ? (isGerman ? 'Loslegen' : 'Get Started')
                              : (isGerman ? 'Weiter' : 'Next'),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}