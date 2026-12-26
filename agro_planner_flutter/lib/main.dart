import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:table_calendar/table_calendar.dart';

const green = Color(0xFF245B45);
const statuses = ['Новая', 'В работе', 'На проверке', 'Завершена'];
const priorities = ['Низкий', 'Обычный', 'Высокий', 'Критический'];
const roles = ['Руководитель', 'Специалист', 'Наблюдатель'];
String hashPass(String s) => sha256.convert(utf8.encode(s)).toString();
String dateTimeText(Object? s) => s == null
    ? '—'
    : DateFormat('dd.MM.yyyy HH:mm').format(DateTime.parse('$s'));
String dateKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
int daysTo(String raw) {
  final d = DateTime.parse(raw), n = DateTime.now();
  return DateTime(d.year, d.month, d.day)
      .difference(DateTime(n.year, n.month, n.day))
      .inDays;
}

bool get isAndroid =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (defaultTargetPlatform == TargetPlatform.windows) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  await DB.i.database;
  runApp(const AgroApp());
}

class DB {
  DB._();
  static final DB i = DB._();
  Database? _db;
  Future<Database> get database async {
    if (_db != null) return _db!;
    final base = await getDatabasesPath();
    _db = await openDatabase(p.join(base, 'agro_planner.db'), version: 1,
        onCreate: (d, _) async {
      await d.execute(
          'CREATE TABLE profiles(id INTEGER PRIMARY KEY AUTOINCREMENT,name TEXT NOT NULL,role TEXT NOT NULL,password_hash TEXT NOT NULL DEFAULT \'\',allow_view INTEGER NOT NULL DEFAULT 0)');
      await d.execute(
          'CREATE TABLE projects(id INTEGER PRIMARY KEY AUTOINCREMENT,name TEXT NOT NULL,description TEXT NOT NULL,owner_id INTEGER NOT NULL,start_at TEXT NOT NULL,end_at TEXT NOT NULL)');
      await d.execute(
          '''CREATE TABLE tasks(id INTEGER PRIMARY KEY AUTOINCREMENT,project_id INTEGER NOT NULL,parent_id INTEGER,title TEXT NOT NULL,description TEXT NOT NULL,owner_id INTEGER NOT NULL,assignee_id INTEGER NOT NULL,place TEXT NOT NULL,due_at TEXT NOT NULL,priority TEXT NOT NULL,status TEXT NOT NULL,allow_view INTEGER NOT NULL DEFAULT 0,allow_comments INTEGER NOT NULL DEFAULT 0,deleted_at TEXT)''');
      await d.execute(
          'CREATE TABLE comments(id INTEGER PRIMARY KEY AUTOINCREMENT,task_id INTEGER NOT NULL,profile_id INTEGER NOT NULL,body TEXT NOT NULL,created_at TEXT NOT NULL)');
      final now = DateTime.now();
      final boss = await d
          .insert('profiles', {'name': 'Алексей', 'role': 'Руководитель'});
      final worker =
          await d.insert('profiles', {'name': 'Мария', 'role': 'Специалист'});
      await d.insert('profiles', {'name': 'Иван', 'role': 'Наблюдатель'});
      final project = await d.insert('projects', {
        'name': 'Подготовка к посевной кампании',
        'description':
            'Планирование полевых работ и подготовка производственных участков.',
        'owner_id': boss,
        'start_at': now.toIso8601String(),
        'end_at': now.add(const Duration(days: 25)).toIso8601String()
      });
      final task = await d.insert('tasks', {
        'project_id': project,
        'parent_id': null,
        'title': 'Подготовить поле № 4 к посеву',
        'description':
            'Проверить готовность участка и организовать подготовительные работы.',
        'owner_id': boss,
        'assignee_id': worker,
        'place': 'Поле № 4',
        'due_at': now.add(const Duration(days: 2)).toIso8601String(),
        'priority': 'Высокий',
        'status': 'В работе',
        'allow_view': 1,
        'allow_comments': 1
      });
      await d.insert('tasks', {
        'project_id': project,
        'parent_id': task,
        'title': 'Осмотреть участок',
        'description': 'Осмотреть поле и записать замечания.',
        'owner_id': boss,
        'assignee_id': worker,
        'place': 'Поле № 4',
        'due_at': now.add(const Duration(days: 1)).toIso8601String(),
        'priority': 'Обычный',
        'status': 'Новая',
        'allow_view': 1,
        'allow_comments': 1
      });
    });
    return _db!;
  }

  Future<List<Map<String, Object?>>> list(String table,
          {String? where, List<Object?>? args, String? order}) async =>
      (await database)
          .query(table, where: where, whereArgs: args, orderBy: order);
  Future<int> insert(String table, Map<String, Object?> values) async =>
      (await database).insert(table, values);
  Future<int> update(String table, int id, Map<String, Object?> values) async =>
      (await database).update(table, values, where: 'id=?', whereArgs: [id]);
  Future<int> delete(String table, int id) async =>
      (await database).delete(table, where: 'id=?', whereArgs: [id]);
}

class AgroApp extends StatelessWidget {
  const AgroApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'AgroPlanner',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: green),
          scaffoldBackgroundColor: const Color(0xFFF3F6F2),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFF3F6F2),
            foregroundColor: green,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E7E2), width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E7E2), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: green, width: 1.5),
            ),
          ),
        ),
        home: const ProfilePicker(),
      );
}

Widget _fieldLabel(String text) => Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.grey.shade700,
        ),
      ),
    );

// Освобождает контроллеры, когда диалог полностью убран с экрана.
class DisposeWith extends StatefulWidget {
  final List<ChangeNotifier> items;
  final Widget child;
  const DisposeWith({super.key, required this.items, required this.child});
  @override
  State<DisposeWith> createState() => _DisposeWithState();
}

class _DisposeWithState extends State<DisposeWith> {
  @override
  void dispose() {
    for (final item in widget.items) {
      item.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class ProfilePicker extends StatefulWidget {
  const ProfilePicker({super.key});
  @override
  State<ProfilePicker> createState() => _ProfilePickerState();
}

class _ProfilePickerState extends State<ProfilePicker> {
  Future<List<Map<String, Object?>>> get profiles =>
      DB.i.list('profiles', order: 'id');

  Future<void> deleteProfile(Map<String, Object?> profile) async {
    final allProfiles = await DB.i.list('profiles', order: 'id');
    if (!mounted) return;

    if (allProfiles.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Нельзя удалить последний профиль.')),
      );
      return;
    }

    final profileId = profile['id'] as int;
    final replacements =
        allProfiles.where((item) => item['id'] != profileId).toList();
    int replacementId = replacements.first['id'] as int;

    final confirmedReplacementId = await showDialog<int>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Удалить профиль?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Профиль «${profile['name']}» будет удалён. '
                'Его проекты и задачи будут переданы выбранному профилю. '
                'Комментарии сохранятся.',
              ),
              const SizedBox(height: 16),
              _fieldLabel('Кому передать данные?'),
              DropdownButtonFormField<int>(
                initialValue: replacementId,
                isExpanded: true,
                items: replacements
                    .map(
                      (item) => DropdownMenuItem<int>(
                        value: item['id'] as int,
                        child: Text(
                          '${item['name']} — ${item['role']}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => replacementId = value);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Отмена'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade700,
              ),
              onPressed: () => Navigator.pop(dialogContext, replacementId),
              child: const Text('Удалить профиль'),
            ),
          ],
        ),
      ),
    );

    if (confirmedReplacementId == null) return;

    try {
      final db = await DB.i.database;
      await db.transaction((txn) async {
        await txn.update(
          'projects',
          {'owner_id': confirmedReplacementId},
          where: 'owner_id = ?',
          whereArgs: [profileId],
        );
        await txn.update(
          'tasks',
          {'owner_id': confirmedReplacementId},
          where: 'owner_id = ?',
          whereArgs: [profileId],
        );
        await txn.update(
          'tasks',
          {'assignee_id': confirmedReplacementId},
          where: 'assignee_id = ?',
          whereArgs: [profileId],
        );
        await txn.delete(
          'profiles',
          where: 'id = ?',
          whereArgs: [profileId],
        );
      });

      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Профиль «${profile['name']}» удалён.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не удалось удалить профиль: $error')),
        );
      }
    }
  }

  Future<void> enter(Map<String, Object?> profile) async {
    final hash = profile['password_hash'] as String;
    if (hash.isNotEmpty) {
      final c = TextEditingController();
      final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => DisposeWith(
              items: [c],
              child: AlertDialog(
                  title: Text('Профиль ${profile['name']}'),
                  content: TextField(
                      controller: c,
                      obscureText: true,
                      decoration: const InputDecoration(hintText: 'Пароль')),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Отмена')),
                    FilledButton(
                        onPressed: () =>
                            Navigator.pop(ctx, hashPass(c.text) == hash),
                        child: const Text('Войти'))
                  ])));
      if (ok != true) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Неверный пароль')));
        }
        return;
      }
    }
    if (mounted) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => Shell(profile: profile)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: FutureBuilder<List<Map<String, Object?>>>(
            future: profiles,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = snapshot.data!;
              return ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(24),
                children: [
                  const Icon(Icons.agriculture, color: green, size: 64),
                  const Text('AgroPlanner',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: green)),
                  const Text('Планировщик проектов и задач для АПК',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 22),
                  const Text('Выберите профиль',
                      style:
                          TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                  ...items.map((pr) => Card(
                        child: ListTile(
                          leading:
                              const CircleAvatar(child: Icon(Icons.person)),
                          title: Text(pr['name'] as String),
                          subtitle: Text(pr['role'] as String),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon((pr['password_hash'] as String).isEmpty
                                  ? Icons.login
                                  : Icons.lock),
                              IconButton(
                                tooltip: 'Удалить профиль',
                                color: Colors.red.shade700,
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => deleteProfile(pr),
                              ),
                            ],
                          ),
                          onTap: () => enter(pr),
                        ),
                      )),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await profileDialog(context);
                      if (mounted) setState(() {});
                    },
                    icon: const Icon(Icons.person_add),
                    label: const Text('Создать профиль'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class Shell extends StatefulWidget {
  final Map<String, Object?> profile;
  const Shell({super.key, required this.profile});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0, version = 0;
  void reload() => setState(() => version++);
  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    final pages = [
      Overview(profile: p, key: ValueKey('o$version')),
      Projects(profile: p, onChanged: reload, key: ValueKey('p$version')),
      // Постоянный ключ: вкладка не пересоздаётся после изменений.
      Tasks(profile: p, onChanged: reload, key: const ValueKey('tasks')),
      CalendarPage(profile: p, key: ValueKey('c$version')),
      Trash(profile: p, onChanged: reload, key: ValueKey('r$version')),
      Alerts(profile: p, key: ValueKey('a$version')),
      ProfileSettings(profile: p, key: ValueKey('s$version'))
    ];
    const labels = [
      'Обзор',
      'Проекты',
      'Задачи',
      'Календарь',
      'Корзина',
      'Сроки',
      'Профиль'
    ];
    const icons = [
      Icons.dashboard,
      Icons.folder,
      Icons.task_alt,
      Icons.calendar_month,
      Icons.delete_outline,
      Icons.notifications,
      Icons.person
    ];
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth > 850;
      return Scaffold(
          appBar: AppBar(
              title: Text('AgroPlanner · ${p['name']}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              actions: [
                IconButton(
                    tooltip: 'Сменить профиль',
                    onPressed: () => Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ProfilePicker()),
                        (_) => false),
                    icon: const Icon(Icons.switch_account))
              ]),
          body: Row(children: [
            if (wide)
              NavigationRail(
                  selectedIndex: tab,
                  onDestinationSelected: (v) => setState(() => tab = v),
                  labelType: NavigationRailLabelType.all,
                  destinations: List.generate(
                      labels.length,
                      (i) => NavigationRailDestination(
                          icon: Icon(icons[i]), label: Text(labels[i])))),
            if (wide) const VerticalDivider(width: 1),
            Expanded(child: IndexedStack(index: tab, children: pages))
          ]),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: tab > 3 ? 0 : tab,
                  onDestinationSelected: (v) => setState(() => tab = v),
                  destinations: const [
                      NavigationDestination(
                          icon: Icon(Icons.dashboard), label: 'Обзор'),
                      NavigationDestination(
                          icon: Icon(Icons.folder), label: 'Проекты'),
                      NavigationDestination(
                          icon: Icon(Icons.task_alt), label: 'Задачи'),
                      NavigationDestination(
                          icon: Icon(Icons.calendar_month), label: 'Календарь')
                    ]));
    });
  }
}

Future<List<Map<String, Object?>>> visibleTasks(Map<String, Object?> profile,
    {bool trash = false}) async {
  final rows = await DB.i.list('tasks',
      where: trash ? 'deleted_at IS NOT NULL' : 'deleted_at IS NULL',
      order: 'due_at');
  final result = <Map<String, Object?>>[];
  final id = profile['id'];
  for (final t in rows) {
    if (t['owner_id'] == id || t['assignee_id'] == id) {
      result.add(t);
      continue;
    }
    if (t['allow_view'] == 1) {
      final owner =
          await DB.i.list('profiles', where: 'id=?', args: [t['owner_id']]);
      if (owner.isNotEmpty && owner.first['allow_view'] == 1) result.add(t);
    }
  }
  return result;
}

class Overview extends StatelessWidget {
  final Map<String, Object?> profile;
  const Overview({super.key, required this.profile});
  @override
  Widget build(BuildContext context) => FutureBuilder(
      future: Future.wait([DB.i.list('projects'), visibleTasks(profile)]),
      builder: (context, s) {
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        final projects = s.data![0], tasks = s.data![1];
        final late = tasks
            .where((t) =>
                t['status'] != 'Завершена' && daysTo(t['due_at'] as String) < 0)
            .length;
        final soon = tasks
            .where((t) =>
                t['status'] != 'Завершена' &&
                daysTo(t['due_at'] as String) >= 0 &&
                daysTo(t['due_at'] as String) <= 3)
            .length;
        return ListView(padding: const EdgeInsets.all(18), children: [
          Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                  color: green, borderRadius: BorderRadius.circular(18)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Рабочая панель',
                        style: TextStyle(color: Colors.white70)),
                    Text('Здравствуйте, ${profile['name']}!',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold)),
                    const Text(
                        'Планируйте производственные работы и контролируйте сроки.',
                        style: TextStyle(color: Colors.white70))
                  ])),
          const SizedBox(height: 14),
          GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: MediaQuery.sizeOf(context).width > 700 ? 4 : 2,
              childAspectRatio: 1.5,
              children: [
                Metric('Проекты', '${projects.length}', Icons.folder),
                Metric('Задачи', '${tasks.length}', Icons.task),
                Metric('Скоро срок', '$soon', Icons.notifications_active),
                Metric('Просрочено', '$late', Icons.warning)
              ]),
          const Text('Ближайшие задачи',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          ...tasks
              .where((t) =>
                  t['status'] != 'Завершена' &&
                  daysTo(t['due_at'] as String) <= 3)
              .take(8)
              .map((t) => TaskCard(task: t, profile: profile))
        ]);
      });
}

class Metric extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const Metric(this.label, this.value, this.icon, {super.key});
  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: green),
                Text(value,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold)),
                Text(label)
              ])));
}

class Projects extends StatelessWidget {
  final Map<String, Object?> profile;
  final VoidCallback onChanged;
  const Projects({super.key, required this.profile, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, Object?>>>(
      future: DB.i.list('projects', order: 'id DESC'),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final projects = snapshot.data!;
        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () =>
                projectEditor(context, profile: profile, onSaved: onChanged),
            icon: const Icon(Icons.add),
            label: const Text('Проект'),
          ),
          body: projects.isEmpty
              ? const Center(child: Text('Проектов пока нет'))
              : ListView(
                  padding: const EdgeInsets.all(12),
                  children: projects
                      .map((pr) => Card(
                            child: ListTile(
                              leading: const CircleAvatar(
                                  child: Icon(Icons.agriculture, color: green)),
                              title: Text(pr['name'] as String),
                              subtitle: Text(pr['description'] as String,
                                  maxLines: 2, overflow: TextOverflow.ellipsis),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ProjectDetail(
                                        project: pr,
                                        profile: profile,
                                        onChanged: onChanged),
                                  )),
                            ),
                          ))
                      .toList(),
                ),
        );
      },
    );
  }
}

class ProjectDetail extends StatefulWidget {
  final Map<String, Object?> project, profile;
  final VoidCallback onChanged;
  const ProjectDetail(
      {super.key,
      required this.project,
      required this.profile,
      required this.onChanged});
  @override
  State<ProjectDetail> createState() => _ProjectDetailState();
}

class _ProjectDetailState extends State<ProjectDetail>
    with SingleTickerProviderStateMixin {
  late TabController tabs;
  @override
  void initState() {
    super.initState();
    tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
          title: Text(widget.project['name'] as String),
          bottom: TabBar(controller: tabs, tabs: const [
            Tab(text: 'Обзор'),
            Tab(text: 'Задачи и подзадачи')
          ])),
      floatingActionButton: FloatingActionButton.extended(
          onPressed: () => taskEditor(context,
                  profile: widget.profile,
                  projectId: widget.project['id'] as int, onSaved: () {
                setState(() {});
                widget.onChanged();
              }),
          icon: const Icon(Icons.add),
          label: const Text('Задача')),
      body: TabBarView(controller: tabs, children: [
        ListView(padding: const EdgeInsets.all(16), children: [
          Text(widget.project['description'] as String),
          const SizedBox(height: 12),
          Text('Начало: ${dateTimeText(widget.project['start_at'])}'),
          Text('Окончание: ${dateTimeText(widget.project['end_at'])}'),
          OutlinedButton(
              onPressed: () => projectEditor(context,
                      profile: widget.profile,
                      project: widget.project, onSaved: () {
                    setState(() {});
                    widget.onChanged();
                  }),
              child: const Text('Редактировать проект'))
        ]),
        ProjectTree(
            projectId: widget.project['id'] as int,
            profile: widget.profile,
            onChanged: () {
              setState(() {});
              widget.onChanged();
            })
      ]));
}

class ProjectTree extends StatelessWidget {
  final int projectId;
  final Map<String, Object?> profile;
  final VoidCallback onChanged;
  const ProjectTree(
      {super.key,
      required this.projectId,
      required this.profile,
      required this.onChanged});
  @override
  Widget build(BuildContext context) => FutureBuilder(
      future: visibleTasks(profile),
      builder: (context, s) {
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        final list =
            s.data!.where((t) => t['project_id'] == projectId).toList();
        final ids = list.map((t) => t['id']).toSet();
        final roots =
            list.where((t) => !ids.contains(t['parent_id'])).toList();
        if (roots.isEmpty) return const Center(child: Text('Задач нет'));
        return ListView(
            padding: const EdgeInsets.all(10),
            children: roots
                .map((t) => TreeNode(
                    task: t, all: list, profile: profile, onChanged: onChanged))
                .toList());
      });
}

class TreeNode extends StatelessWidget {
  final Map<String, Object?> task, profile;
  final List<Map<String, Object?>> all;
  final VoidCallback onChanged;
  const TreeNode(
      {super.key,
      required this.task,
      required this.all,
      required this.profile,
      required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final children = all.where((t) => t['parent_id'] == task['id']).toList();
    return Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Column(children: [
          TaskCard(task: task, profile: profile, onChanged: onChanged),
          if (children.isNotEmpty)
            Padding(
                padding: const EdgeInsets.only(left: 20),
                child: Column(
                    children: children
                        .map((t) => TreeNode(
                            task: t,
                            all: all,
                            profile: profile,
                            onChanged: onChanged))
                        .toList()))
        ]));
  }
}

class Tasks extends StatefulWidget {
  final Map<String, Object?> profile;
  final VoidCallback onChanged;
  const Tasks({super.key, required this.profile, required this.onChanged});
  @override
  State<Tasks> createState() => _TasksState();
}

class _TasksState extends State<Tasks> {
  String grouping = 'По сроку', filter = 'Все', query = '';
  late Future<List<List<Map<String, Object?>>>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // Shell перестроился (изменение данных или смена вкладки): читаем базу заново.
  @override
  void didUpdateWidget(covariant Tasks oldWidget) {
    super.didUpdateWidget(oldWidget);
    _load();
  }

  void _load() {
    _dataFuture = Future.wait([
      visibleTasks(widget.profile),
      visibleTasks(widget.profile, trash: true),
    ]);
  }

  bool _matches(Map<String, Object?> t) => '${t['title']} ${t['place']}'
      .toLowerCase()
      .contains(query.toLowerCase());

  Future<void> _trashAction(String action, int id) async {
    if (action == 'restore') {
      await DB.i.update('tasks', id, {'deleted_at': null});
    } else {
      final db = await DB.i.database;
      await db.transaction((txn) async {
        // Подзадачи не теряются, а становятся обычными задачами.
        await txn.update('tasks', {'parent_id': null},
            where: 'parent_id = ?', whereArgs: [id]);
        await txn.delete('comments', where: 'task_id = ?', whereArgs: [id]);
        await txn.delete('tasks', where: 'id = ?', whereArgs: [id]);
      });
    }
    if (mounted) widget.onChanged();
  }

  Widget _header(String text) => Padding(
        padding: const EdgeInsets.all(8),
        child: Text(text,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
      );

  Widget _card(Map<String, Object?> t) => TaskCard(
      task: t, profile: widget.profile, onChanged: widget.onChanged);

  Widget _trashSection(List<Map<String, Object?>> trash) {
    final shape = RoundedRectangleBorder(
      side: const BorderSide(color: Colors.black, width: 1.5),
      borderRadius: BorderRadius.circular(12),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(trash.isEmpty ? 'Корзина' : 'Корзина (${trash.length})'),
        if (trash.isEmpty)
          Card(
            elevation: 0,
            color: Colors.transparent,
            shape: shape,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Пустая',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          )
        else
          ...trash.map((t) => Card(
                elevation: 0,
                color: Colors.transparent,
                shape: shape,
                child: ListTile(
                  // Пустое место вместо значка, как на черновике.
                  leading: const SizedBox(width: 24),
                  title: Text(t['title'] as String,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                      '${t['status']} · ${t['priority']}\n${dateTimeText(t['due_at'])} · ${t['place']}'),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.black),
                    onSelected: (v) => _trashAction(v, t['id'] as int),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                          value: 'restore', child: Text('Восстановить')),
                      PopupMenuItem(
                          value: 'delete', child: Text('Удалить навсегда')),
                    ],
                  ),
                ),
              )),
      ],
    );
  }

  Widget _dropdown(String value, String hint, List<String> values,
          ValueChanged<String> onChanged) =>
      Expanded(
          child: DropdownButtonFormField<String>(
              initialValue: value,
              isExpanded: true,
              decoration: InputDecoration(hintText: hint),
              items: values
                  .map((x) => DropdownMenuItem(
                      value: x,
                      child: Text(x, overflow: TextOverflow.ellipsis)))
                  .toList(),
              onChanged: (v) {
                if (v != null) onChanged(v);
              }));

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
          padding: const EdgeInsets.all(10),
          child: TextField(
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search), hintText: 'Поиск задач'),
              onChanged: (v) => setState(() => query = v))),
      Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(children: [
            _dropdown(filter, 'Фильтр', ['Все', 'Выполненные', 'Невыполненные'],
                (v) => setState(() => filter = v)),
            const SizedBox(width: 8),
            _dropdown(
                grouping,
                'Группировка',
                ['Без группировки', 'По статусу', 'По сроку'],
                (v) => setState(() => grouping = v)),
          ])),
      Expanded(
          child: FutureBuilder<List<List<Map<String, Object?>>>>(
              future: _dataFuture,
              builder: (context, s) {
                if (!s.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final list = s.data![0].where((t) {
                  final done = t['status'] == 'Завершена';
                  if (filter == 'Выполненные' && !done) return false;
                  if (filter == 'Невыполненные' && done) return false;
                  return _matches(t);
                }).toList();
                final trash = s.data![1].where(_matches).toList();

                final groups = <String, List<Map<String, Object?>>>{};
                if (grouping != 'Без группировки') {
                  for (final t in list) {
                    final key = grouping == 'По статусу'
                        ? t['status'] as String
                        : t['status'] == 'Завершена'
                            ? 'Выполненные'
                            : daysTo(t['due_at'] as String) < 0
                                ? 'Просроченные'
                                : daysTo(t['due_at'] as String) <= 3
                                    ? 'Ближайшие 3 дня'
                                    : 'Позже';
                    groups.putIfAbsent(key, () => []).add(t);
                  }
                }

                return ListView(padding: const EdgeInsets.all(10), children: [
                  if (grouping == 'Без группировки')
                    ...list.map(_card)
                  else
                    for (final e in groups.entries) ...[
                      _header('${e.key} (${e.value.length})'),
                      ...e.value.map(_card),
                    ],
                  if (isAndroid) _trashSection(trash),
                ]);
              }))
    ]);
  }
}

class TaskCard extends StatelessWidget {
  final Map<String, Object?> task, profile;
  final VoidCallback? onChanged;
  const TaskCard(
      {super.key, required this.task, required this.profile, this.onChanged});
  @override
  Widget build(BuildContext context) {
    final late =
        task['status'] != 'Завершена' && daysTo(task['due_at'] as String) < 0;
    return Card(
        child: ListTile(
            leading: Icon(late ? Icons.warning_amber : Icons.task_alt,
                color: late ? Colors.deepOrange : green),
            title: Text(task['title'] as String,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
                '${task['status']} · ${task['priority']}\n${dateTimeText(task['due_at'])} · ${task['place']}'),
            isThreeLine: true,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => TaskDetail(
                        task: task,
                        profile: profile,
                        onChanged: onChanged ?? () {})))));
  }
}

class TaskDetail extends StatefulWidget {
  final Map<String, Object?> task, profile;
  final VoidCallback onChanged;
  const TaskDetail(
      {super.key,
      required this.task,
      required this.profile,
      required this.onChanged});
  @override
  State<TaskDetail> createState() => _TaskDetailState();
}

class _TaskDetailState extends State<TaskDetail> {
  late String status;
  bool get owner => widget.task['owner_id'] == widget.profile['id'];
  bool get mayComment => owner || widget.task['allow_comments'] == 1;
  @override
  void initState() {
    super.initState();
    status = widget.task['status'] as String;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Карточка задачи'), actions: [
        if (owner)
          PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'edit') {
                  await taskEditor(context,
                      profile: widget.profile,
                      projectId: widget.task['project_id'] as int,
                      task: widget.task,
                      onSaved: widget.onChanged);
                }
                if (v == 'delete') {
                  await DB.i.update('tasks', widget.task['id'] as int,
                      {'deleted_at': DateTime.now().toIso8601String()});
                  widget.onChanged();
                  if (context.mounted) Navigator.pop(context);
                }
              },
              itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Изменить')),
                    PopupMenuItem(
                        value: 'delete', child: Text('Удалить в корзину'))
                  ])
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(widget.task['title'] as String,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Text('Место: ${widget.task['place']}'),
        Text('Срок: ${dateTimeText(widget.task['due_at'])}'),
        Text('Приоритет: ${widget.task['priority']}'),
        Text('Исполнитель: профиль №${widget.task['assignee_id']}'),
        const SizedBox(height: 10),
        Text(widget.task['description'] as String),
        const SizedBox(height: 12),
        DropdownButtonFormField(
            initialValue: status,
            isExpanded: true,
            decoration: const InputDecoration(hintText: 'Статус'),
            items: statuses
                .map((s) => DropdownMenuItem(
                    value: s, child: Text(s, overflow: TextOverflow.ellipsis)))
                .toList(),
            onChanged: (v) async {
              if (v == null) return;
              await DB.i
                  .update('tasks', widget.task['id'] as int, {'status': v});
              setState(() => status = v);
              widget.onChanged();
            }),
        if (owner)
          SwitchListTile(
              title: const Text('Разрешить просмотр другим профилям'),
              value: widget.task['allow_view'] == 1,
              onChanged: (v) async {
                await DB.i.update('tasks', widget.task['id'] as int,
                    {'allow_view': v ? 1 : 0});
                setState(() {});
              }),
        if (owner)
          SwitchListTile(
              title: const Text('Разрешить комментарии'),
              value: widget.task['allow_comments'] == 1,
              onChanged: (v) async {
                await DB.i.update('tasks', widget.task['id'] as int,
                    {'allow_comments': v ? 1 : 0});
                setState(() {});
              }),
        if (owner)
          OutlinedButton.icon(
              onPressed: () =>
                  transferDialog(context, widget.task, widget.onChanged),
              icon: const Icon(Icons.swap_horiz),
              label: const Text('Передать другому профилю')),
        if (owner)
          OutlinedButton.icon(
              onPressed: () => taskEditor(context,
                  profile: widget.profile,
                  projectId: widget.task['project_id'] as int,
                  parentId: widget.task['id'] as int,
                  onSaved: widget.onChanged),
              icon: const Icon(Icons.account_tree),
              label: const Text('Добавить подзадачу')),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Комментарии',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          if (mayComment)
            TextButton.icon(
                onPressed: () => commentEditor(
                    context,
                    widget.task['id'] as int,
                    widget.profile,
                    () => setState(() {})),
                icon: const Icon(Icons.add),
                label: const Text('Добавить'))
        ]),
        CommentList(
            taskId: widget.task['id'] as int,
            key: ValueKey(
                '${widget.task['id']}-${DateTime.now().millisecondsSinceEpoch}'))
      ]));
}

class CommentList extends StatelessWidget {
  final int taskId;
  const CommentList({super.key, required this.taskId});
  @override
  Widget build(BuildContext context) => FutureBuilder(
      future: DB.i.list('comments',
          where: 'task_id=?', args: [taskId], order: 'id DESC'),
      builder: (context, s) => !s.hasData
          ? const LinearProgressIndicator()
          : s.data!.isEmpty
              ? const Text('Комментариев пока нет')
              : Column(
                  children: s.data!
                      .map((c) => Card(
                          child: ListTile(
                              leading: const Icon(Icons.comment),
                              title: Text('Профиль ${c['profile_id']}'),
                              subtitle: Text(
                                  '${c['body']}\n${dateTimeText(c['created_at'])}'))))
                      .toList()));
}

Future<void> commentEditor(BuildContext context, int taskId,
    Map<String, Object?> profile, VoidCallback saved) async {
  final c = TextEditingController();
  await showDialog<void>(
      context: context,
      builder: (ctx) => DisposeWith(
              items: [c],
              child: AlertDialog(
              title: const Text('Комментарий'),
              content: TextField(
                  controller: c,
                  maxLines: 4,
                  decoration: const InputDecoration(hintText: 'Текст...')),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Отмена')),
                FilledButton(
                    onPressed: () async {
                      if (c.text.trim().isEmpty) return;
                      await DB.i.insert('comments', {
                        'task_id': taskId,
                        'profile_id': profile['id'],
                        'body': c.text.trim(),
                        'created_at': DateTime.now().toIso8601String()
                      });
                      saved();
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Отправить'))
              ])));
}

Future<void> transferDialog(
    BuildContext context, Map<String, Object?> task, VoidCallback saved) async {
  final profiles = await DB.i.list('profiles');
  if (!context.mounted) return;
  int selected = task['assignee_id'] as int;
  await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
          builder: (ctx, setD) => AlertDialog(
                  title: const Text('Передать задачу'),
                  content: DropdownButtonFormField<int>(
                      initialValue: selected,
                      isExpanded: true,
                      items: profiles
                          .map((p) => DropdownMenuItem(
                              value: p['id'] as int,
                              child: Text(
                                  '${p['name']} — ${p['role']}',
                                  overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (v) => setD(() => selected = v ?? selected)),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Отмена')),
                    FilledButton(
                        onPressed: () async {
                          await DB.i.update('tasks', task['id'] as int,
                              {'assignee_id': selected});
                          saved();
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: const Text('Передать'))
                  ])));
}

class CalendarPage extends StatefulWidget {
  final Map<String, Object?> profile;
  const CalendarPage({super.key, required this.profile});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime focused = DateTime.now();
  DateTime selected = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, Object?>>>(
      future: visibleTasks(widget.profile),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final tasks = snapshot.data!;
        final dayTasks = tasks
            .where((task) =>
                dateKey(DateTime.parse(task['due_at'] as String)) ==
                dateKey(selected))
            .toList();
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Card(
              child: TableCalendar<Map<String, Object?>>(
                firstDay: DateTime.utc(2020),
                lastDay: DateTime.utc(2100),
                focusedDay: focused,
                selectedDayPredicate: (day) => isSameDay(day, selected),
                eventLoader: (day) => tasks
                    .where((task) =>
                        dateKey(DateTime.parse(task['due_at'] as String)) ==
                        dateKey(day))
                    .toList(),
                onDaySelected: (day, focus) => setState(() {
                  selected = day;
                  focused = focus;
                }),
                onPageChanged: (day) => focused = day,
                calendarStyle: const CalendarStyle(
                  markerDecoration:
                      BoxDecoration(color: green, shape: BoxShape.circle),
                  selectedDecoration:
                      BoxDecoration(color: green, shape: BoxShape.circle),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                  'Задачи на ${DateFormat('dd.MM.yyyy').format(selected)}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            if (dayTasks.isEmpty)
              const Text('На эту дату задач нет')
            else
              ...dayTasks
                  .map((task) => TaskCard(task: task, profile: widget.profile)),
          ],
        );
      },
    );
  }
}

class Trash extends StatelessWidget {
  final Map<String, Object?> profile;
  final VoidCallback onChanged;
  const Trash({super.key, required this.profile, required this.onChanged});
  @override
  Widget build(BuildContext context) => FutureBuilder(
      future: visibleTasks(profile, trash: true),
      builder: (context, s) => !s.hasData
          ? const Center(child: CircularProgressIndicator())
          : s.data!.isEmpty
              ? const Center(child: Text('Корзина пуста'))
              : ListView(
                  children: s.data!
                      .map((t) => Card(
                          child: ListTile(
                              title: Text(t['title'] as String),
                              subtitle: Text(
                                  'Удалено: ${dateTimeText(t['deleted_at'])}'),
                              trailing: PopupMenuButton<String>(
                                  onSelected: (v) async {
                                    if (v == 'restore') {
                                      await DB.i.update('tasks', t['id'] as int,
                                          {'deleted_at': null});
                                    } else {
                                      await DB.i
                                          .delete('tasks', t['id'] as int);
                                    }
                                    onChanged();
                                  },
                                  itemBuilder: (_) => const [
                                        PopupMenuItem(
                                            value: 'restore',
                                            child: Text('Восстановить')),
                                        PopupMenuItem(
                                            value: 'delete',
                                            child: Text('Удалить навсегда'))
                                      ]))))
                      .toList()));
}

class Alerts extends StatelessWidget {
  final Map<String, Object?> profile;
  const Alerts({super.key, required this.profile});
  @override
  Widget build(BuildContext context) => FutureBuilder(
      future: visibleTasks(profile),
      builder: (context, s) {
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        final a = s.data!
            .where((t) =>
                t['status'] != 'Завершена' &&
                daysTo(t['due_at'] as String) <= 3)
            .toList();
        return ListView(padding: const EdgeInsets.all(12), children: [
          const Text('Напоминания о сроках',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const Text(
              'Задачи с дедлайном в ближайшие 3 дня и просроченные задачи.'),
          if (a.isEmpty) const Text('Нет актуальных напоминаний'),
          ...a.map((t) => TaskCard(task: t, profile: profile))
        ]);
      });
}

class ProfileSettings extends StatelessWidget {
  final Map<String, Object?> profile;
  const ProfileSettings({super.key, required this.profile});
  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.all(18), children: [
        const CircleAvatar(radius: 34, child: Icon(Icons.person, size: 36)),
        Text(profile['name'] as String,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        Text(profile['role'] as String, textAlign: TextAlign.center),
        SwitchListTile(
            title: const Text('Разрешить просмотр моих задач другим профилям'),
            value: profile['allow_view'] == 1,
            onChanged: (v) async {
              await DB.i.update(
                  'profiles', profile['id'] as int, {'allow_view': v ? 1 : 0});
            }),
        ListTile(
            leading: const Icon(Icons.password),
            title: const Text('Установить пароль профиля'),
            onTap: () => passwordDialog(context, profile)),
        ListTile(
            leading: const Icon(Icons.person_add),
            title: const Text('Создать профиль'),
            onTap: () => profileDialog(context))
      ]);
}

Future<void> passwordDialog(
    BuildContext context, Map<String, Object?> profile) async {
  final a = TextEditingController(), b = TextEditingController();
  await showDialog<void>(
      context: context,
      builder: (ctx) => DisposeWith(
              items: [a, b],
              child: AlertDialog(
              title: const Text('Пароль профиля'),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(
                    controller: a,
                    obscureText: true,
                    decoration:
                        const InputDecoration(hintText: 'Новый пароль')),
                const SizedBox(height: 12),
                TextField(
                    controller: b,
                    obscureText: true,
                    decoration:
                        const InputDecoration(hintText: 'Повтор пароля'))
              ]),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Отмена')),
                FilledButton(
                    onPressed: () async {
                      if (a.text.length < 4 || a.text != b.text) return;
                      await DB.i.update('profiles', profile['id'] as int,
                          {'password_hash': hashPass(a.text)});
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Сохранить'))
              ])));
}

Future<void> profileDialog(BuildContext context) async {
  final name = TextEditingController();
  String role = roles[1];
  await showDialog<void>(
      context: context,
      builder: (ctx) => DisposeWith(
              items: [name],
              child: StatefulBuilder(
          builder: (ctx, setD) => AlertDialog(
                  title: const Text('Новый профиль'),
                  content: Column(mainAxisSize: MainAxisSize.min, children: [
                    TextField(
                        controller: name,
                        decoration: const InputDecoration(hintText: 'Имя')),
                    const SizedBox(height: 12),
                    _fieldLabel('Роль'),
                    DropdownButtonFormField(
                        initialValue: role,
                        isExpanded: true,
                        items: roles
                            .map((r) => DropdownMenuItem(
                                value: r,
                                child: Text(r,
                                    overflow: TextOverflow.ellipsis)))
                            .toList(),
                        onChanged: (v) => setD(() => role = v ?? roles[1]))
                  ]),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Отмена')),
                    FilledButton(
                        onPressed: () async {
                          if (name.text.trim().isEmpty) return;
                          await DB.i.insert('profiles', {
                            'name': name.text.trim(),
                            'role': role,
                            'password_hash': '',
                            'allow_view': 0
                          });
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: const Text('Создать'))
                  ]))));
}

Future<void> projectEditor(BuildContext context,
    {required Map<String, Object?> profile,
    Map<String, Object?>? project,
    required VoidCallback onSaved}) async {
  final name = TextEditingController(text: project?['name'] as String? ?? '');
  final desc =
      TextEditingController(text: project?['description'] as String? ?? '');
  DateTime start = project == null
      ? DateTime.now()
      : DateTime.parse(project['start_at'] as String);
  DateTime end = project == null
      ? DateTime.now().add(const Duration(days: 30))
      : DateTime.parse(project['end_at'] as String);
  await showDialog<void>(
      context: context,
      builder: (ctx) => DisposeWith(
              items: [name, desc],
              child: StatefulBuilder(
          builder: (ctx, setD) => AlertDialog(
                  title: Text(project == null
                      ? 'Новый проект'
                      : 'Редактировать проект'),
                  content: SingleChildScrollView(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                    TextField(
                        controller: name,
                        decoration:
                            const InputDecoration(hintText: 'Название')),
                    const SizedBox(height: 12),
                    TextField(
                        controller: desc,
                        maxLines: 3,
                        decoration:
                            const InputDecoration(hintText: 'Описание')),
                    const SizedBox(height: 8),
                    TextButton(
                        onPressed: () async {
                          final d = await showDatePicker(
                              context: ctx,
                              initialDate: start,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100));
                          if (d != null) setD(() => start = d);
                        },
                        child: Text(
                            'Начало: ${DateFormat('dd.MM.yyyy').format(start)}')),
                    TextButton(
                        onPressed: () async {
                          final d = await showDatePicker(
                              context: ctx,
                              initialDate: end,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2100));
                          if (d != null) setD(() => end = d);
                        },
                        child: Text(
                            'Окончание: ${DateFormat('dd.MM.yyyy').format(end)}'))
                  ])),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Отмена')),
                    FilledButton(
                        onPressed: () async {
                          if (name.text.trim().isEmpty) return;
                          final data = {
                            'name': name.text.trim(),
                            'description': desc.text.trim(),
                            'owner_id': profile['id'],
                            'start_at': start.toIso8601String(),
                            'end_at': end.toIso8601String()
                          };
                          if (project == null) {
                            await DB.i.insert('projects', data);
                          } else {
                            await DB.i
                                .update('projects', project['id'] as int, data);
                          }
                          onSaved();
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: const Text('Сохранить'))
                  ]))));
}

Future<void> taskEditor(BuildContext context,
    {required Map<String, Object?> profile,
    required int projectId,
    int? parentId,
    Map<String, Object?>? task,
    required VoidCallback onSaved}) async {
  final projects = await DB.i.list('projects'),
      profiles = await DB.i.list('profiles');
  if (!context.mounted || projects.isEmpty || profiles.isEmpty) return;
  final title = TextEditingController(text: task?['title'] as String? ?? ''),
      desc = TextEditingController(text: task?['description'] as String? ?? ''),
      place = TextEditingController(text: task?['place'] as String? ?? '');
  int proj = task?['project_id'] as int? ?? projectId,
      assignee = task?['assignee_id'] as int? ?? profile['id'] as int;
  String priority = task?['priority'] as String? ?? priorities[1],
      status = task?['status'] as String? ?? statuses[0];
  DateTime due = task == null
      ? DateTime.now().add(const Duration(days: 3))
      : DateTime.parse(task['due_at'] as String);
  await showDialog<void>(
      context: context,
      builder: (ctx) => DisposeWith(
              items: [title, desc, place],
              child: StatefulBuilder(
          builder: (ctx, setD) => AlertDialog(
                  title: Text(parentId != null
                      ? 'Новая подзадача'
                      : task == null
                          ? 'Новая задача'
                          : 'Редактировать задачу'),
                  content: SizedBox(
                      width: double.maxFinite,
                      child: SingleChildScrollView(
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                        TextField(
                            controller: title,
                            decoration:
                                const InputDecoration(hintText: 'Название')),
                        const SizedBox(height: 12),
                        TextField(
                            controller: desc,
                            maxLines: 3,
                            decoration:
                                const InputDecoration(hintText: 'Описание')),
                        const SizedBox(height: 12),
                        _fieldLabel('Проект'),
                        DropdownButtonFormField<int>(
                            initialValue: proj,
                            isExpanded: true,
                            items: projects
                                .map((x) => DropdownMenuItem(
                                    value: x['id'] as int,
                                    child: Text(x['name'] as String,
                                        overflow: TextOverflow.ellipsis)))
                                .toList(),
                            onChanged: (v) => setD(() => proj = v ?? proj)),
                        const SizedBox(height: 12),
                        _fieldLabel('Исполнитель'),
                        DropdownButtonFormField<int>(
                            initialValue: assignee,
                            isExpanded: true,
                            items: profiles
                                .map((x) => DropdownMenuItem(
                                    value: x['id'] as int,
                                    child: Text('${x['name']} · ${x['role']}',
                                        overflow: TextOverflow.ellipsis)))
                                .toList(),
                            onChanged: (v) =>
                                setD(() => assignee = v ?? assignee)),
                        const SizedBox(height: 12),
                        TextField(
                            controller: place,
                            decoration: const InputDecoration(
                                hintText: 'Место работ / поле')),
                        const SizedBox(height: 12),
                        _fieldLabel('Приоритет'),
                        DropdownButtonFormField<String>(
                            initialValue: priority,
                            isExpanded: true,
                            items: priorities
                                .map((x) => DropdownMenuItem(
                                    value: x,
                                    child: Text(x,
                                        overflow: TextOverflow.ellipsis)))
                                .toList(),
                            onChanged: (v) =>
                                setD(() => priority = v ?? priority)),
                        if (task != null) ...[
                          const SizedBox(height: 12),
                          _fieldLabel('Статус'),
                          DropdownButtonFormField<String>(
                              initialValue: status,
                              isExpanded: true,
                              items: statuses
                                  .map((x) => DropdownMenuItem(
                                      value: x,
                                      child: Text(x,
                                          overflow: TextOverflow.ellipsis)))
                                  .toList(),
                              onChanged: (v) =>
                                  setD(() => status = v ?? status)),
                        ],
                        const SizedBox(height: 8),
                        TextButton.icon(
                            icon: const Icon(Icons.schedule),
                            label: Text(
                                'Срок: ${dateTimeText(due.toIso8601String())}'),
                            onPressed: () async {
                              final d = await showDatePicker(
                                  context: ctx,
                                  initialDate: due,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2100));
                              if (d == null) return;
                              if (!ctx.mounted) return;
                              final t = await showTimePicker(
                                  context: ctx,
                                  initialTime: TimeOfDay.fromDateTime(due));
                              if (t != null) {
                                setD(() => due = DateTime(
                                    d.year, d.month, d.day, t.hour, t.minute));
                              }
                            })
                      ]))),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Отмена')),
                    FilledButton(
                        onPressed: () async {
                          if (title.text.trim().isEmpty) return;
                          final data = <String, Object?>{
                            'project_id': proj,
                            'parent_id': parentId ?? task?['parent_id'],
                            'title': title.text.trim(),
                            'description': desc.text.trim(),
                            'owner_id': task?['owner_id'] ?? profile['id'],
                            'assignee_id': assignee,
                            'place': place.text.trim(),
                            'due_at': due.toIso8601String(),
                            'priority': priority,
                            'status': status,
                            'allow_view': task?['allow_view'] ?? 0,
                            'allow_comments': task?['allow_comments'] ?? 0,
                            'deleted_at': null
                          };
                          if (task == null) {
                            await DB.i.insert('tasks', data);
                          } else {
                            await DB.i.update('tasks', task['id'] as int, data);
                          }
                          onSaved();
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        child: const Text('Сохранить'))
                  ]))));
}