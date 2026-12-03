import 'package:material_ui/material_ui.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

class LocaleCubit extends HydratedCubit<Locale> {
  LocaleCubit() : super(const Locale('en'));

  void setLocale(Locale locale) {
    if (locale.languageCode == 'en' || locale.languageCode == 'de') {
      emit(locale);
    }
  }

  void toggleLanguage() {
    emit(
      state.languageCode == 'en'
          ? const Locale('de')
          : const Locale('en'),
    );
  }

  @override
  Locale? fromJson(Map<String, dynamic> json) {
    final code = json['languageCode'] as String?;
    if (code == 'de') return const Locale('de');
    if (code == 'en') return const Locale('en');
    return null;
  }

  @override
  Map<String, dynamic>? toJson(Locale state) => {
        'languageCode': state.languageCode,
      };
}