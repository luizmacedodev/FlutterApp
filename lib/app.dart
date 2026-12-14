import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:fluxo_caixa/core/theme/app_theme.dart';
import 'package:fluxo_caixa/features/auth/providers/auth_provider.dart';
import 'package:fluxo_caixa/features/auth/widgets/auth_wrapper.dart';
import 'package:fluxo_caixa/features/bills/providers/bill_provider.dart';
import 'package:fluxo_caixa/features/settings/providers/settings_provider.dart';
import 'package:fluxo_caixa/features/transaction/providers/transaction_provider.dart';

class FluxoCaixaApp extends StatelessWidget {
  const FluxoCaixaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProxyProvider<AuthProvider, TransactionProvider>(
          create: (context) => TransactionProvider(
            userId: context.read<AuthProvider>().user?.uid,
          ),
          update: (context, auth, previousTransactionProvider) {
            final provider = previousTransactionProvider ?? TransactionProvider();
            provider.updateUserId(auth.user?.uid);
            return provider;
          },
        ),
        ChangeNotifierProxyProvider<AuthProvider, BillProvider>(
          create: (context) => BillProvider(
            userId: context.read<AuthProvider>().user?.uid,
          ),
          update: (context, auth, previousBillProvider) {
            final provider = previousBillProvider ?? BillProvider();
            provider.updateUserId(auth.user?.uid);
            return provider;
          },
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'Fluxo de Caixa • Vice City',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('pt', 'BR'),
              Locale('en', 'US'),
            ],
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}
