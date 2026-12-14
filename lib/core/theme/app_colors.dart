import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Cores Oficiais Vice City
  static const Color neonPink = Color(0xFFF45BB5);      // Rosa Neon
  static const Color electricPurple = Color(0xFF8C52D9); // Roxo Elétrico
  static const Color tropicalTeal = Color(0xFF25C9C3);   // Turquesa Tropical
  static const Color coralSunset = Color(0xFF17243A);    // Coral Sunset (Noite Azulada)

  // Cores complementares Sunset / Neon 80s
  static const Color sunsetOrange = Color(0xFFFF6F59);   // Laranja Pôr do Sol
  static const Color sunYellow = Color(0xFFFFD166);      // Amarelo Neon
  static const Color deepNight = Color(0xFF0D1322);      // Fundo Noturno
  static const Color nightCard = Color(0xFF1A263D);      // Card Noturno
  static const Color nightCardLight = Color(0xFF243452); // Borda / Destaque

  // Semântica de finanças no estilo Vice City
  static const Color income = Color(0xFF25C9C3);         // Receita = Turquesa Neon
  static const Color expense = Color(0xFFF45BB5);        // Despesa = Rosa Neon
  static const Color pending = Color(0xFFFFD166);        // Pendente = Amarelo Sunset
  static const Color alert = Color(0xFFFF6F59);          // Alerta = Laranja Sunset

  // Gradientes Vice City
  static const LinearGradient viceCityGradient = LinearGradient(
    colors: [neonPink, electricPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sunsetGradient = LinearGradient(
    colors: [neonPink, sunsetOrange, sunYellow],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient oceanGradient = LinearGradient(
    colors: [electricPurple, tropicalTeal],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1F2E4A), Color(0xFF141F32)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
