import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/di/service_locator.dart';
import 'core/router/app_router.dart';

import 'l10n/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/connectivity_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await setupServiceLocator();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final connectivityState = ref.watch(connectivityStatusProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'EcoCare',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (context, child) {
        return Stack(
          children: [
            child!,
            connectivityState.when(
              data: (status) => status == ConnectivityStatus.isDisconnected
                  ? Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Material(
                        child: Container(
                          color: Colors.red,
                          padding: const EdgeInsets.only(top: 40, bottom: 8),
                          child: Center(
                            child: Text(
                              AppLocalizations.of(context)?.noInternet ??
                                  'No Internet Connection',
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }
}
