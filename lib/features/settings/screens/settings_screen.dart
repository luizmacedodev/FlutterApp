import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluxo_caixa/core/constants/app_constants.dart';
import 'package:fluxo_caixa/features/auth/providers/auth_provider.dart';
import 'package:fluxo_caixa/features/settings/providers/settings_provider.dart';
import 'package:fluxo_caixa/shared/widgets/confirm_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
      ),
      body: ListView(
        children: [
          // Seção da Conta do Usuário
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Conta',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.person,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            title: Text(
              user?.displayName ?? 'Usuário Autenticado',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(user?.email ?? 'Sem e-mail cadastrado'),
            trailing: IconButton(
              icon: const Icon(Icons.logout, color: Colors.red),
              tooltip: 'Sair da conta',
              onPressed: () async {
                final confirm = await ConfirmDialog.show(
                  context,
                  title: 'Encerrar sessão',
                  content: 'Deseja realmente sair da sua conta?',
                  confirmText: 'Sair',
                  confirmColor: Colors.red,
                );
                if (confirm == true) {
                  await auth.signOut();
                }
              },
            ),
          ),
          const Divider(),

          // Seção de Aparência
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Aparência',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ),
          ListTile(
            title: const Text('Tema do Sistema'),
            leading: const Icon(Icons.brightness_auto),
            trailing: settings.themeMode == ThemeMode.system
                ? const Icon(Icons.check, color: Colors.green)
                : null,
            onTap: () => settings.setThemeMode(ThemeMode.system),
          ),
          ListTile(
            title: const Text('Tema Claro'),
            leading: const Icon(Icons.light_mode),
            trailing: settings.themeMode == ThemeMode.light
                ? const Icon(Icons.check, color: Colors.green)
                : null,
            onTap: () => settings.setThemeMode(ThemeMode.light),
          ),
          ListTile(
            title: const Text('Tema Escuro'),
            leading: const Icon(Icons.dark_mode),
            trailing: settings.themeMode == ThemeMode.dark
                ? const Icon(Icons.check, color: Colors.green)
                : null,
            onTap: () => settings.setThemeMode(ThemeMode.dark),
          ),
          const Divider(),

          // Seção Sobre
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Sobre',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text(AppConstants.appName),
            subtitle: Text('Versão 1.0.0 • Autenticação com Firebase'),
          ),
          const ListTile(
            leading: Icon(Icons.cloud_done_outlined),
            title: Text('Firebase Authentication'),
            subtitle: Text('Login, cadastro e recuperação de senha'),
          ),
        ],
      ),
    );
  }
}
