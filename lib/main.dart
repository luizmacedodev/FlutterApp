import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:fluxo_caixa/app.dart';
import 'package:fluxo_caixa/core/database/database_helper.dart';
import 'package:fluxo_caixa/core/services/notification_service.dart';
import 'package:fluxo_caixa/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR', null);

  // Inicialização do Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Inicialização das notificações locais (Contas a pagar)
  await NotificationService.instance.initialize();

  // Inicialização do banco SQLite local
  await DatabaseHelper.instance.database;

  runApp(const FluxoCaixaApp());
}
