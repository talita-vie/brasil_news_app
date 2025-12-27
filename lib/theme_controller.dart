import 'package:flutter/material.dart';
import 'services/db_service.dart';

class ThemeController {
  // Criação do Singleton (para garantir que só existe UM controle no app todo)
  static final ThemeController instance = ThemeController._internal();
  factory ThemeController() => instance;
  ThemeController._internal();

  // Essa variável é "mágica": quem estiver ouvindo ela vai saber quando muda
  final ValueNotifier<bool> isDarkNotifier = ValueNotifier<bool>(false);

  // Carrega o tema salvo no banco assim que o app abre
  Future<void> loadTheme() async {
    bool isDark = await DBService().getTheme();
    isDarkNotifier.value = isDark;
  }

  // Troca o tema, atualiza a tela e salva no banco
  void toggleTheme(bool isDark) {
    isDarkNotifier.value = isDark; // Avisa o app
    DBService().saveTheme(isDark); // Salva no banco
  }
}