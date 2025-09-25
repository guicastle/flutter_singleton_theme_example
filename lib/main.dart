import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// --- 1. Implementação do Singleton: ThemeManager ---

/// Um singleton que gerencia o tema atual do aplicativo.
/// Ele estende ChangeNotifier para notificar os ouvintes sobre mudanças no tema.
class ThemeManager extends ChangeNotifier {
  // Construtor privado para garantir uma única instância.
  ThemeManager._privateConstructor();

  // A única instância estática da classe.
  static final ThemeManager _instance = ThemeManager._privateConstructor();

  // Ponto de acesso global ao singleton.
  factory ThemeManager() {
    return _instance;
  }

  // Tema padrão inicial.
  ThemeMode _currentThemeMode = ThemeMode.light;

  ThemeMode get currentThemeMode => _currentThemeMode;

  // Método para alternar o tema e notificar os ouvintes.
  void toggleTheme() {
    _currentThemeMode =
        _currentThemeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners(); // Notifica todos os widgets que estão ouvindo esta instância.
    print('Tema alterado para: $_currentThemeMode');
  }
}

// --- 2. Provedor Riverpod para o Singleton ---

// Usamos um ChangeNotifierProvider para expor nosso ThemeManager.
// Isso permite que os widgets do Riverpod ouçam as mudanças no tema.
final themeManagerProvider = ChangeNotifierProvider<ThemeManager>((ref) {
  return ThemeManager(); // Retorna a instância única do singleton.
});

// --- 3. Aplicação Flutter Principal ---

void main() {
  runApp(
    // ProviderScope é necessário para que os provedores Riverpod funcionem.
    const ProviderScope(child: MyApp()),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Observa o ThemeManager para reconstruir quando o tema mudar.
    final themeManager = ref.watch(themeManagerProvider);

    return MaterialApp(
      title: 'Singleton Theme Example',
      debugShowCheckedModeBanner: false,
      // Define o tema baseado no estado atual do ThemeManager.
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode:
          themeManager.currentThemeMode, // Usa o tema atual do singleton.
      home: const HomeScreen(),
      routes: {'/second': (context) => const SecondScreen()},
    );
  }
}

// --- 4. Primeira Tela: HomeScreen ---

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeManager = ref.watch(
      themeManagerProvider,
    ); // Observa o ThemeManager.

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tela Principal'),
        actions: [
          IconButton(
            icon: Icon(
              themeManager.currentThemeMode == ThemeMode.light
                  ? Icons.dark_mode
                  : Icons.light_mode,
            ),
            onPressed: () {
              themeManager.toggleTheme(); // Altera o tema via singleton.
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'O tema atual é: ${themeManager.currentThemeMode == ThemeMode.light ? "Claro" : "Escuro"}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/second',
                ); // Navega para a segunda tela.
              },
              child: const Text('Ir para a Segunda Tela'),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 5. Segunda Tela: SecondScreen ---

class SecondScreen extends ConsumerWidget {
  const SecondScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeManager = ref.watch(
      themeManagerProvider,
    ); // Também observa o ThemeManager.

    return Scaffold(
      appBar: AppBar(
        title: const Text('Segunda Tela'),
        actions: [
          IconButton(
            icon: Icon(
              themeManager.currentThemeMode == ThemeMode.light
                  ? Icons.dark_mode
                  : Icons.light_mode,
            ),
            onPressed: () {
              themeManager
                  .toggleTheme(); // Altera o tema via singleton (reflete na HomeScreen também).
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'O tema aqui também é: ${themeManager.currentThemeMode == ThemeMode.light ? "Claro" : "Escuro"}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Volta para a tela anterior.
              },
              child: const Text('Voltar para a Tela Principal'),
            ),
          ],
        ),
      ),
    );
  }
}
