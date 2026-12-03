import 'package:food_delivery_app/features/order/cubit/orders_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as flutter_l10n hide GlobalMaterialLocalizations;
import 'package:food_delivery_app/features/cart/bloc/cart_bloc.dart';
import 'package:food_delivery_app/features/catalog/cubit/menu_cubit.dart';
import 'global_cubits.dart';
import 'locale_cubit.dart';
import 'router.dart';
import 'theme.dart';

class FoodOrderingApp extends StatefulWidget {
  const FoodOrderingApp({super.key});

  @override
  State<FoodOrderingApp> createState() => _FoodOrderingAppState();
}

class _FoodOrderingAppState extends State<FoodOrderingApp> {
  late final ThemeCubit _themeCubit;
  late final LocaleCubit _localeCubit;
  late final OnboardingCubit _onboardingCubit;
  late final AuthCubit _authCubit;
  late final CartBloc _cartCubit;
  late final OrdersCubit _ordersCubit;
  late final MenuCubit _menuCubit;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _themeCubit = ThemeCubit();
    _localeCubit = LocaleCubit();
    _onboardingCubit = OnboardingCubit();
    _authCubit = AuthCubit();
    _cartCubit = CartBloc();
    _ordersCubit = OrdersCubit();
    _menuCubit = MenuCubit();
    _appRouter = AppRouter(
      onboardingCubit: _onboardingCubit,
      authCubit: _authCubit,
    );
  }

  @override
  void dispose() {
    _themeCubit.close();
    _localeCubit.close();
    _onboardingCubit.close();
    _authCubit.close();
    _cartCubit.close();
    _ordersCubit.close();
    _menuCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _themeCubit),
        BlocProvider.value(value: _localeCubit),
        BlocProvider.value(value: _onboardingCubit),
        BlocProvider.value(value: _authCubit),
        BlocProvider.value(value: _cartCubit),
        BlocProvider.value(value: _ordersCubit),
        BlocProvider.value(value: _menuCubit),
      ],
      child: Builder(
        builder: (context) {
          final themeMode = context.watch<ThemeCubit>().state;
          final locale = context.watch<LocaleCubit>().state;

          return MaterialApp.router(
            title: 'Food Ordering App',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            locale: locale,
            supportedLocales: const [
              Locale('en'),
              Locale('de'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              flutter_l10n.GlobalWidgetsLocalizations.delegate,
              flutter_l10n.GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: _appRouter.router,
          );
        },
      ),
    );
  }
}