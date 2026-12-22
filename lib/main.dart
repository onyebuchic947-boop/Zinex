import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://czcxzmaeiimxnruzeyux.supabase.co',
    publishableKey: 'sb_publishable_a4SAFF_6lziRCBBd2YU00Q_3caI7aUC',
  );

  runApp(const ZinexApp());
}

final supabase = Supabase.instance.client;

class ZinexApp extends StatelessWidget {
  const ZinexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zinex',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const ZinexShell(),
    );
  }
}

class ZinexShell extends StatefulWidget {
  const ZinexShell({super.key});

  @override
  State<ZinexShell> createState() => _ZinexShellState();
}

class _ZinexShellState extends State<ZinexShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _index == 0 ? const TitlesCatalogPage() : const OperatorAuthPage(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.video_library_outlined),
            selectedIcon: Icon(Icons.video_library),
            label: 'Catalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Operator',
          ),
        ],
      ),
    );
  }
}

class TitlesCatalogPage extends StatefulWidget {
  const TitlesCatalogPage({super.key});

  @override
  State<TitlesCatalogPage> createState() => _TitlesCatalogPageState();
}

class _TitlesCatalogPageState extends State<TitlesCatalogPage> {
  late Future<List<dynamic>> _titlesFuture;

  @override
  void initState() {
    super.initState();
    _titlesFuture = _fetchTitles();
  }

  Future<List<dynamic>> _fetchTitles() async {
    final rows = await supabase.from('titles').select().limit(50);
    return List<dynamic>.from(rows);
  }

  void _reload() {
    setState(() {
      _titlesFuture = _fetchTitles();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zinex'),
        actions: [
          IconButton(
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh catalog',
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _titlesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Could not load titles from Supabase.',
                      style: TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _reload,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final titles = snapshot.data ?? [];
          if (titles.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No titles in Supabase yet.'),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _reload,
                    child: const Text('Refresh'),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: titles.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = Map<String, dynamic>.from(titles[index] as Map);
              final name =
                  (item['title'] ?? item['name'] ?? 'Untitled').toString();
              final subtitle =
                  (item['description'] ?? item['genre'] ?? item['id'] ?? '')
                      .toString();

              return Card(
                child: ListTile(
                  title: Text(name),
                  subtitle: subtitle.isEmpty
                      ? null
                      : Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class OperatorAuthPage extends StatefulWidget {
  const OperatorAuthPage({super.key});

  @override
  State<OperatorAuthPage> createState() => _OperatorAuthPageState();
}

class _OperatorAuthPageState extends State<OperatorAuthPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _status;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    setState(() {
      _loading = true;
      _status = null;
    });
    try {
      await supabase.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (mounted) setState(() => _status = 'Signed in.');
    } on AuthException catch (e) {
      if (mounted) setState(() => _status = e.message);
    } catch (e) {
      if (mounted) setState(() => _status = 'Error: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signOut() async {
    await supabase.auth.signOut();
    if (mounted) setState(() => _status = 'Signed out.');
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Operator')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: user != null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Signed in as: ${user.email ?? user.id}'),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _signOut,
                    child: const Text('Sign out'),
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _loading ? null : _signIn,
                    child: _loading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Sign in'),
                  ),
                  if (_status != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _status!,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
