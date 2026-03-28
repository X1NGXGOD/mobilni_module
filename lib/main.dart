import 'package:flutter/material.dart';

import 'calculator_widget.dart';
import 'post_api_client.dart';
import 'settings_service.dart';
import 'task_database.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ModularControlApp());
}

class ModularControlApp extends StatefulWidget {
  const ModularControlApp({super.key});

  @override
  State<ModularControlApp> createState() => _ModularControlAppState();
}

class _ModularControlAppState extends State<ModularControlApp> {
  final _settings = SettingsService();
  bool _dark = false;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final dark = await _settings.loadTheme();
    if (mounted) {
      setState(() {
        _dark = dark;
        _ready = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    return MaterialApp(
      title: 'Модульний контроль Flutter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      home: DemoHomePage(
        settings: _settings,
        initialDark: _dark,
        onThemeChanged: (v) => setState(() => _dark = v),
      ),
    );
  }
}

class DemoHomePage extends StatefulWidget {
  const DemoHomePage({
    super.key,
    required this.settings,
    required this.initialDark,
    required this.onThemeChanged,
  });

  final SettingsService settings;
  final bool initialDark;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<DemoHomePage> createState() => _DemoHomePageState();
}

class _DemoHomePageState extends State<DemoHomePage> {
  final _db = TaskDatabase();
  final _api = PostApiClient();
  final _titleController = TextEditingController();

  String _lang = 'uk';
  String? _lastLoginStr;
  List<Map<String, dynamic>> _tasks = [];
  String _apiStatus = 'Натисніть «Завантажити пости»';
  bool _loadingPosts = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await _db.initDb();
    final lang = await widget.settings.loadLanguage();
    final last = await widget.settings.loadLastLogin();
    final tasks = await _db.getAllTasks();
    if (!mounted) return;
    setState(() {
      _lang = lang;
      _lastLoginStr = last?.toLocal().toString();
      _tasks = tasks;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _api.dispose();
    _db.close();
    super.dispose();
  }

  Future<void> _refreshTasks() async {
    final tasks = await _db.getAllTasks();
    if (mounted) setState(() => _tasks = tasks);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Модульний контроль — демо'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Частина 2: практичні завдання (демонстрація)',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _section(
            context,
            '1. SettingsService (SharedPreferences)',
            [
              SwitchListTile(
                title: const Text('Темна тема'),
                value: widget.initialDark,
                onChanged: (v) async {
                  await widget.settings.saveTheme(v);
                  widget.onThemeChanged(v);
                },
              ),
              ListTile(
                title: Text('Мова: $_lang'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      onPressed: () async {
                        await widget.settings.saveLanguage('uk');
                        if (mounted) setState(() => _lang = 'uk');
                      },
                      child: const Text('uk'),
                    ),
                    TextButton(
                      onPressed: () async {
                        await widget.settings.saveLanguage('en');
                        if (mounted) setState(() => _lang = 'en');
                      },
                      child: const Text('en'),
                    ),
                  ],
                ),
              ),
              ListTile(
                title: Text('Останній вхід: ${_lastLoginStr ?? "ще не зберігали"}'),
                trailing: FilledButton(
                  onPressed: () async {
                    final now = DateTime.now();
                    await widget.settings.saveLastLogin(now);
                    if (mounted) {
                      setState(() => _lastLoginStr = now.toLocal().toString());
                    }
                  },
                  child: const Text('Записати зараз'),
                ),
              ),
              OutlinedButton(
                onPressed: () async {
                  await widget.settings.clearAll();
                  await _db.close();
                  await _db.initDb();
                  if (mounted) {
                    widget.onThemeChanged(false);
                    setState(() {
                      _lang = 'uk';
                      _lastLoginStr = null;
                      _tasks = [];
                    });
                  }
                },
                child: const Text('clearAll() — скинути prefs (обережно)'),
              ),
            ],
          ),
          _section(
            context,
            '2. TaskDatabase (sqflite)',
            [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Назва задачі',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () async {
                      try {
                        await _db.addTask(_titleController.text);
                        _titleController.clear();
                        await _refreshTasks();
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('$e')),
                        );
                      }
                    },
                    child: const Text('Додати'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ..._tasks.map((t) {
                final id = t['id'] as int;
                final done = (t['isDone'] as int) == 1;
                return CheckboxListTile(
                  title: Text('${t['title']}'),
                  subtitle: Text('${t['createdAt']}'),
                  value: done,
                  onChanged: (v) async {
                    if (v == null) return;
                    await _db.toggleTask(id, v);
                    await _refreshTasks();
                  },
                  secondary: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      await _db.deleteTask(id);
                      await _refreshTasks();
                    },
                  ),
                );
              }),
            ],
          ),
          _section(
            context,
            '3. PostApiClient (jsonplaceholder)',
            [
              Text(_apiStatus),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _loadingPosts
                    ? null
                    : () async {
                        setState(() {
                          _loadingPosts = true;
                          _apiStatus = 'Завантаження…';
                        });
                        try {
                          final posts = await _api.getPosts();
                          final one = await _api.getPostById(1);
                          if (mounted) {
                            setState(() {
                              _apiStatus =
                                  'getPosts(): ${posts.length} постів; getPostById(1): ${one['title']}';
                            });
                          }
                        } on ApiException catch (e) {
                          if (mounted) {
                            setState(() => _apiStatus = 'Помилка: $e');
                          }
                        } finally {
                          if (mounted) {
                            setState(() => _loadingPosts = false);
                          }
                        }
                      },
                icon: const Icon(Icons.cloud_download_outlined),
                label: const Text('Завантажити пости'),
              ),
            ],
          ),
          _section(
            context,
            '4. CalculatorWidget (тести в test/)',
            const [CalculatorWidget()],
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }
}
