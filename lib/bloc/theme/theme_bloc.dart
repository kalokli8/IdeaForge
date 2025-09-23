import 'package:bloc/bloc.dart';
import '../../helper/pref.dart';
import 'theme_event.dart';
import 'theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc() : super(ThemeState(isDarkMode: Pref.isDarkMode)) {
    on<ThemeToggled>(_onThemeToggled);
    on<ThemeChanged>(_onThemeChanged);
  }

  void _onThemeToggled(ThemeToggled event, Emitter<ThemeState> emit) {
    final newIsDarkMode = !state.isDarkMode;
    emit(state.copyWith(isDarkMode: newIsDarkMode));
    Pref.isDarkMode = newIsDarkMode;
  }

  void _onThemeChanged(ThemeChanged event, Emitter<ThemeState> emit) {
    emit(state.copyWith(isDarkMode: event.isDarkMode));
    Pref.isDarkMode = event.isDarkMode;
  }
}
