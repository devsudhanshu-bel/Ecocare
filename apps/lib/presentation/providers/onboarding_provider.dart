import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/providers/service_providers.dart';

class OnboardingState {
  final bool seenWelcome;
  final bool seenDashboardTour;

  OnboardingState({
    required this.seenWelcome,
    required this.seenDashboardTour,
  });

  OnboardingState copyWith({
    bool? seenWelcome,
    bool? seenDashboardTour,
  }) {
    return OnboardingState(
      seenWelcome: seenWelcome ?? this.seenWelcome,
      seenDashboardTour: seenDashboardTour ?? this.seenDashboardTour,
    );
  }
}

class OnboardingNotifier extends StateNotifier<OnboardingState> {
  final SharedPreferences _prefs;
  static const String _welcomeKey = 'seen_onboarding';
  static const String _dashboardTourKey = 'seen_dashboard_tour';

  OnboardingNotifier(this._prefs)
      : super(OnboardingState(
          seenWelcome: _prefs.getBool(_welcomeKey) ?? false,
          seenDashboardTour: _prefs.getBool(_dashboardTourKey) ?? false,
        ));

  Future<void> completeOnboarding() async {
    await _prefs.setBool(_welcomeKey, true);
    state = state.copyWith(seenWelcome: true);
  }

  Future<void> completeDashboardTour() async {
    await _prefs.setBool(_dashboardTourKey, true);
    state = state.copyWith(seenDashboardTour: true);
  }
}

final onboardingProvider =
    StateNotifierProvider<OnboardingNotifier, OnboardingState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return OnboardingNotifier(prefs);
});
