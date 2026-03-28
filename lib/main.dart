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
  String _lang = 'uk';
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final dark = await _settings.loadTheme();
    final lang = await _settings.loadLanguage();
    if (mounted) {
      setState(() {
        _dark = dark;
        _lang = lang;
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
    final appTitle = _lang == 'en' ? 'Flutter modular control' : 'Модульний контроль Flutter';
    return MaterialApp(
      title: appTitle,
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
        lang: _lang,
        initialDark: _dark,
        onThemeChanged: (v) => setState(() => _dark = v),
        onLangChanged: (code) => setState(() => _lang = code),
      ),
    );
  }
}

class DemoHomePage extends StatefulWidget {
  const DemoHomePage({
    super.key,
    required this.settings,
    required this.lang,
    required this.initialDark,
    required this.onThemeChanged,
    required this.onLangChanged,
  });

  final SettingsService settings;
  final String lang;
  final bool initialDark;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<String> onLangChanged;

  @override
  State<DemoHomePage> createState() => _DemoHomePageState();
}

class _DemoHomePageState extends State<DemoHomePage> {
  final _db = TaskDatabase();
  final _api = PostApiClient();
  final _titleController = TextEditingController();

  String? _lastLoginStr;
  List<Map<String, dynamic>> _tasks = [];
  bool _loadingPosts = false;
  int? _fetchedPostsCount;
  String? _fetchedPostTitle;
  String? _apiErrorText;

  bool get _en => widget.lang == 'en';

  String _t(String uk, String en) => _en ? en : uk;

  String _idleApiMessage() =>
      _en ? 'Tap «Load posts»' : 'Натисніть «Завантажити пости»';

  String _apiDisplayText() {
    if (_loadingPosts) return _t('Завантаження…', 'Loading…');
    if (_apiErrorText != null) {
      return '${_t('Помилка', 'Error')}: $_apiErrorText';
    }
    if (_fetchedPostsCount != null && _fetchedPostTitle != null) {
      return _en
          ? 'getPosts(): $_fetchedPostsCount posts; getPostById(1): $_fetchedPostTitle'
          : 'getPosts(): $_fetchedPostsCount постів; getPostById(1): $_fetchedPostTitle';
    }
    return _idleApiMessage();
  }

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await _db.initDb();
    final last = await widget.settings.loadLastLogin();
    final tasks = await _db.getAllTasks();
    if (!mounted) return;
    setState(() {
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
        title: Text(_t('Модульний контроль — демо', 'Modular control — demo')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            _t(
              'Частина 2: практичні завдання (демонстрація)',
              'Part 2: practical tasks (demo)',
            ),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          _section(
            context,
            _t('1. SettingsService (SharedPreferences)', '1. SettingsService (SharedPreferences)'),
            [
              SwitchListTile(
                title: Text(_t('Темна тема', 'Dark theme')),
                value: widget.initialDark,
                onChanged: (v) async {
                  await widget.settings.saveTheme(v);
                  widget.onThemeChanged(v);
                },
              ),
              ListTile(
                title: Text('${_t('Мова', 'Language')}: ${widget.lang}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      onPressed: () async {
                        await widget.settings.saveLanguage('uk');
                        if (mounted) widget.onLangChanged('uk');
                      },
                      child: const Text('uk'),
                    ),
                    TextButton(
                      onPressed: () async {
                        await widget.settings.saveLanguage('en');
                        if (mounted) widget.onLangChanged('en');
                      },
                      child: const Text('en'),
                    ),
                  ],
                ),
              ),
              ListTile(
                title: Text(
                  '${_t('Останній вхід', 'Last login')}: ${_lastLoginStr ?? _t('ще не зберігали', 'not saved yet')}',
                ),
                trailing: FilledButton(
                  onPressed: () async {
                    final now = DateTime.now();
                    await widget.settings.saveLastLogin(now);
                    if (mounted) {
                      setState(() => _lastLoginStr = now.toLocal().toString());
                    }
                  },
                  child: Text(_t('Записати зараз', 'Save now')),
                ),
              ),
              OutlinedButton(
                onPressed: () async {
                  await widget.settings.clearAll();
                  await _db.close();
                  await _db.initDb();
                  if (mounted) {
                    widget.onThemeChanged(false);
                    widget.onLangChanged('uk');
                    setState(() {
                      _lastLoginStr = null;
                      _tasks = [];
                      _fetchedPostsCount = null;
                      _fetchedPostTitle = null;
                      _apiErrorText = null;
                    });
                  }
                },
                child: Text(
                  _t(
                    'clearAll() — скинути prefs (обережно)',
                    'clearAll() — reset prefs (careful)',
                  ),
                ),
              ),
            ],
          ),
          _section(
            context,
            _t('2. TaskDatabase (sqflite)', '2. TaskDatabase (sqflite)'),
            [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: _t('Назва задачі', 'Task title'),
                        border: const OutlineInputBorder(),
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
                    child: Text(_t('Додати', 'Add')),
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
            _t('3. PostApiClient (jsonplaceholder)', '3. PostApiClient (jsonplaceholder)'),
            [
              Text(_apiDisplayText()),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _loadingPosts
                    ? null
                    : () async {
                        setState(() {
                          _loadingPosts = true;
                          _apiErrorText = null;
                          _fetchedPostsCount = null;
                          _fetchedPostTitle = null;
                        });
                        try {
                          final posts = await _api.getPosts();
                          final one = await _api.getPostById(1);
                          if (mounted) {
                            setState(() {
                              _fetchedPostsCount = posts.length;
                              _fetchedPostTitle = '${one['title']}';
                            });
                          }
                        } on ApiException catch (e) {
                          if (mounted) {
                            setState(() => _apiErrorText = '$e');
                          }
                        } finally {
                          if (mounted) {
                            setState(() => _loadingPosts = false);
                          }
                        }
                      },
                icon: const Icon(Icons.cloud_download_outlined),
                label: Text(_t('Завантажити пости', 'Load posts')),
              ),
            ],
          ),
          _section(
            context,
            _t('4. CalculatorWidget (тести в test/)', '4. CalculatorWidget (tests in test/)'),
            [CalculatorWidget(locale: widget.lang)],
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
