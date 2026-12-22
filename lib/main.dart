
import 'package:flutter/material.dart';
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
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE50914),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF101010),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF101010),
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1D1D1D),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1D1D1D),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      home: const ZinexShell(),
    );
  }
}

// ============================================================
// MAIN APPLICATION NAVIGATION
// ============================================================

class ZinexShell extends StatefulWidget {
  const ZinexShell({super.key});

  @override
  State<ZinexShell> createState() => _ZinexShellState();
}

class _ZinexShellState extends State<ZinexShell> {
  int _index = 0;

  final List<Widget> _pages = const [
    TitlesCatalogPage(),
    OperatorAuthPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) {
          setState(() {
            _index = index;
          });
        },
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

// ============================================================
// TITLES CATALOG
// ============================================================

class TitlesCatalogPage extends StatefulWidget {
  const TitlesCatalogPage({super.key});

  @override
  State<TitlesCatalogPage> createState() =>
      _TitlesCatalogPageState();
}

class _TitlesCatalogPageState extends State<TitlesCatalogPage> {
  late Future<List<Map<String, dynamic>>> _titlesFuture;

  @override
  void initState() {
    super.initState();
    _titlesFuture = _fetchTitles();
  }

  Future<List<Map<String, dynamic>>> _fetchTitles() async {
    final rows = await supabase
        .from('titles')
        .select()
        .limit(50);

    return rows
        .map<Map<String, dynamic>>(
          (row) => Map<String, dynamic>.from(row),
        )
        .toList();
  }

  void _reload() {
    setState(() {
      _titlesFuture = _fetchTitles();
    });
  }

  Future<void> _refresh() async {
    final future = _fetchTitles();

    setState(() {
      _titlesFuture = future;
    });

    try {
      await future;
    } catch (_) {
      // FutureBuilder displays the error.
    }
  }

  Widget _buildLogo() {
    return Padding(
      padding: const EdgeInsets.all(5),
      child: Image.asset(
        'assets/image_9db191c3.jpg',
        width: 40,
        height: 40,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.movie_creation_outlined,
            size: 32,
            color: Color(0xFFE50914),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: _buildLogo(),
        title: const Text(
          'Zinex',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh catalog',
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _titlesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 100),
                const Icon(
                  Icons.cloud_off_outlined,
                  size: 55,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Could not load titles from Supabase.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: FilledButton.icon(
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try again'),
                  ),
                ),
              ],
            );
          }

          final titles = snapshot.data ?? [];

          if (titles.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                const SizedBox(height: 140),
                const Icon(
                  Icons.video_library_outlined,
                  size: 65,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    'No titles in Supabase yet.',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(height: 15),
                Center(
                  child: OutlinedButton.icon(
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh catalog'),
                  ),
                ),
              ],
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: titles.length,
              separatorBuilder: (context, index) {
                return const SizedBox(height: 8);
              },
              itemBuilder: (context, index) {
                final item = titles[index];

                final name = (
                  item['title'] ??
                  item['name'] ??
                  'Untitled'
                ).toString();

                final subtitle = (
                  item['description'] ??
                  item['genre'] ??
                  item['id'] ??
                  ''
                ).toString();

                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFF3A1518),
                      child: Icon(
                        Icons.movie_outlined,
                        color: Color(0xFFE50914),
                      ),
                    ),
                    title: Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: subtitle.isEmpty
                        ? null
                        : Text(
                            subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                    trailing: const Icon(
                      Icons.chevron_right,
                      color: Colors.grey,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ============================================================
// STUDIO OPERATOR AUTHENTICATION
// ============================================================

class OperatorAuthPage extends StatefulWidget {
  const OperatorAuthPage({super.key});

  @override
  State<OperatorAuthPage> createState() =>
      _OperatorAuthPageState();
}

class _OperatorAuthPageState extends State<OperatorAuthPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _loading = false;
  bool _obscurePassword = true;

  String? _status;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ----------------------------------------------------------
  // OPERATOR SIGN IN
  // ----------------------------------------------------------

  Future<void> _signIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _status = 'Please enter your email and password.';
      });
      return;
    }

    if (!email.contains('@')) {
      setState(() {
        _status = 'Please enter a valid email address.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _status = null;
    });

    try {
      await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (!mounted) return;

      setState(() {
        _status = 'Successfully signed in.';
      });
    } on AuthException catch (error) {
      if (!mounted) return;

      setState(() {
        _status = error.message;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _status = 'Unable to sign in. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // ----------------------------------------------------------
  // OPERATOR SIGN OUT
  // ----------------------------------------------------------

  Future<void> _signOut() async {
    setState(() {
      _loading = true;
      _status = null;
    });

    try {
      await supabase.auth.signOut();

      if (!mounted) return;

      setState(() {
        _status = 'Signed out successfully.';
      });
    } on AuthException catch (error) {
      if (!mounted) return;

      setState(() {
        _status = error.message;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _status = 'Unable to sign out. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // ----------------------------------------------------------
  // OPERATOR LOGIN SCREEN
  // ----------------------------------------------------------

  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.admin_panel_settings_outlined,
          size: 75,
          color: Color(0xFFE50914),
        ),

        const SizedBox(height: 20),

        const Text(
          'Studio Operator',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Sign in to access your operator account.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.grey,
            fontSize: 14,
          ),
        ),

        const SizedBox(height: 30),

        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: 'Email address',
            prefixIcon: Icon(Icons.email_outlined),
            border: OutlineInputBorder(),
          ),
        ),

        const SizedBox(height: 16),

        TextField(
          controller: _passwordController,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) {
            if (!_loading) {
              _signIn();
            }
          },
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline),
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
        ),

        const SizedBox(height: 22),

        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: _loading ? null : _signIn,
            child: _loading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Sign in',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),

        if (_status != null) ...[
          const SizedBox(height: 18),
          Text(
            _status!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.orangeAccent,
            ),
          ),
        ],
      ],
    );
  }

  // ----------------------------------------------------------
  // SIGNED-IN OPERATOR SCREEN
  // ----------------------------------------------------------

  Widget _buildOperatorDashboard(User user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.verified_user_outlined,
          size: 75,
          color: Colors.green,
        ),

        const SizedBox(height: 20),

        const Text(
          'Account signed in',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        const Text(
          'Authenticated account:',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),

        const SizedBox(height: 8),

        SelectableText(
          user.email ?? user.id,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 8),

        SelectableText(
          'User ID: ${user.id}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.grey,
          ),
        ),

        const SizedBox(height: 25),

        SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            onPressed: _loading ? null : _signOut,
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
        ),

        if (_status != null) ...[
          const SizedBox(height: 15),
          Text(
            _status!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.greenAccent,
            ),
          ),
        ],
      ],
    );
  }

  // ----------------------------------------------------------
  // MAIN OPERATOR PAGE
  // ----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Operator',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 450,
            ),
            child: user != null
                ? _buildOperatorDashboard(user)
                : _buildLoginForm(),
          ),
        ),
      ),
    );
  }
}
