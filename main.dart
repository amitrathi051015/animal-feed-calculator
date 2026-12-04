import 'package:flutter/material.dart';

void main() {
  runApp(const FeedApp());
}

class FeedApp extends StatelessWidget {
  const FeedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Animal Feed Calculator',
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      home: const LoginScreen(),
    );
  }
}


// --------------------------------------------------
// SINGLE-USER LOGIN
// --------------------------------------------------

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;
  bool showError = false;

  // Basic project/demo login only. Do not use these hardcoded credentials
  // as security for a publicly deployed application.
  static const String correctUsername = 'admin';
  static const String correctPassword = 'nutrition';

  void login() {
    final username = usernameController.text.trim();
    final password = passwordController.text;

    if (username == correctUsername && password == correctPassword) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (context) => const MainScreen(),
        ),
      );
    } else {
      setState(() {
        showError = true;
      });
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE8F5E9), Color(0xFFF7FAF7)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: Colors.green.shade100,
                        child: Icon(
                          Icons.agriculture,
                          size: 40,
                          color: Colors.green.shade800,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Animal Feed Calculator',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sign in to continue',
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 28),
                      TextField(
                        controller: usernameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Username',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) {
                          if (showError) setState(() => showError = false);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        onSubmitted: (_) => login(),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            tooltip: obscurePassword ? 'Show password' : 'Hide password',
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () {
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                          ),
                        ),
                        onChanged: (_) {
                          if (showError) setState(() => showError = false);
                        },
                      ),
                      if (showError) ...[
                        const SizedBox(height: 12),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Incorrect username or password.',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton.icon(
                          onPressed: login,
                          icon: const Icon(Icons.login),
                          label: const Text('Login'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Return to the login screen and clear the authenticated navigation stack.
void logoutToLogin(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    (route) => false,
  );
}

// --------------------------------------------------
// MAIN SCREEN AND NAVIGATION
// --------------------------------------------------

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;
  int rationRefreshKey = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: [
          const FeedDatabase(),
          AnimalDetailsScreen(
            onSaved: () {
              setState(() {
                rationRefreshKey++;
              });
            },
          ),
          RationFormulatorScreen(key: ValueKey(rationRefreshKey)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grass), label: 'Feed Database'),
          NavigationDestination(icon: Icon(Icons.pets), label: 'Animal Details'),
          NavigationDestination(icon: Icon(Icons.calculate), label: 'Ration'),
        ],
      ),
    );
  }
}

// Shared in-memory animal requirement result used by Animal Details and Ration tabs.
Map<String, dynamic>? sharedAnimalRequirements;

// Shared in-memory feed list used by both the database and ration formulator.
final List<Map<String, dynamic>> sharedFeedIngredients = [
    {
      'name': 'Berseem',
      'dm': 15.0,
      'cp': 18.0,
      'tdn': 60.0,
      'me': 9.0,
      'ca': 1.4,
      'p': 0.3,
      'price': 3.0,
      'min': 0.0,
      'max': 10.0,
      'ownFarm': false,
    },
    {
      'name': 'Maize fodder',
      'dm': 25.0,
      'cp': 9.0,
      'tdn': 60.0,
      'me': 9.0,
      'ca': 0.3,
      'p': 0.2,
      'price': 2.5,
      'min': 0.0,
      'max': 10.0,
      'ownFarm': false,
    },
    {
      'name': 'Wheat straw',
      'dm': 90.0,
      'cp': 3.0,
      'tdn': 40.0,
      'me': 6.0,
      'ca': 0.3,
      'p': 0.1,
      'price': 5.0,
      'min': 0.0,
      'max': 8.0,
      'ownFarm': false,
    },
    {
      'name': 'Maize grain',
      'dm': 90.0,
      'cp': 9.0,
      'tdn': 85.0,
      'me': 13.0,
      'ca': 0.03,
      'p': 0.3,
      'price': 25.0,
      'min': 0.0,
      'max': 5.0,
      'ownFarm': false,
    },
    {
      'name': 'Mustard cake',
      'dm': 90.0,
      'cp': 35.0,
      'tdn': 65.0,
      'me': 10.0,
      'ca': 0.7,
      'p': 1.0,
      'price': 32.0,
      'min': 0.0,
      'max': 4.0,
      'ownFarm': false,
    },
  ];

// --------------------------------------------------
// FEED INGREDIENT DATABASE
// --------------------------------------------------

class FeedDatabase extends StatefulWidget {
  const FeedDatabase({super.key});

  @override
  State<FeedDatabase> createState() => _FeedDatabaseState();
}

class _FeedDatabaseState extends State<FeedDatabase> {
  final List<Map<String, dynamic>> feeds = sharedFeedIngredients;

  final List<String> fields = [
    'name',
    'dm',
    'cp',
    'tdn',
    'me',
    'ca',
    'p',
    'price',
    'min',
    'max',
  ];

  final Map<String, String> labels = {
    'name': 'Ingredient Name',
    'dm': 'Dry Matter (%)',
    'cp': 'Crude Protein (%)',
    'tdn': 'TDN (%)',
    'me': 'ME (MJ/kg DM)',
    'ca': 'Calcium (%)',
    'p': 'Phosphorus (%)',
    'price': 'Price (₹/kg as purchased)',
    'min': 'Minimum inclusion (kg DM/day)',
    'max': 'Maximum inclusion (kg DM/day)',
  };

  Future<void> editFeed({int? index}) async {
    final old = index == null ? null : feeds[index];
    bool ownFarm = old?['ownFarm'] == true;

    final controllers = <String, TextEditingController>{};

    for (final field in fields) {
      controllers[field] = TextEditingController(
        text: old == null
            ? (field == 'name' ? '' : '0')
            : old[field].toString(),
      );
    }

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(
                index == null ? 'Add Feed Ingredient' : 'Edit Feed Ingredient',
              ),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      ...fields.map((field) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TextField(
                            controller: controllers[field],
                            enabled: field != 'price' || !ownFarm,
                            keyboardType: field == 'name'
                                ? TextInputType.text
                                : const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                            decoration: InputDecoration(
                              labelText: labels[field],
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        );
                      }),
                      const Divider(),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Produced on own farm',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: const Text(
                          'No purchase payment for this ingredient',
                        ),
                        value: ownFarm,
                        onChanged: (value) {
                          setDialogState(() {
                            ownFarm = value ?? false;
                            if (ownFarm) {
                              controllers['price']!.text = '0';
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Enter nutrient values on a dry matter basis. '
                        'DM itself is the percentage of the fresh ingredient.',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = controllers['name']!.text.trim();
                    final values = <String, double>{};

                    for (final field in fields.skip(1)) {
                      final value = double.tryParse(
                        controllers[field]!.text.trim(),
                      );

                      if (value == null || value < 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Enter a valid value for ${labels[field]}',
                            ),
                          ),
                        );
                        return;
                      }

                      values[field] = value;
                    }

                    if (name.isEmpty ||
                        values['dm']! <= 0 ||
                        values['dm']! > 100 ||
                        values['cp']! > 100 ||
                        values['tdn']! > 100 ||
                        values['min']! > values['max']!) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please check ingredient values and limits',
                          ),
                        ),
                      );
                      return;
                    }

                    if (ownFarm) {
                      values['price'] = 0;
                    }

                    final item = <String, dynamic>{
                      'name': name,
                      ...values,
                      'ownFarm': ownFarm,
                    };

                    setState(() {
                      if (index == null) {
                        feeds.add(item);
                      } else {
                        feeds[index] = item;
                      }
                    });

                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    for (final controller in controllers.values) {
      controller.dispose();
    }
  }

  void deleteFeed(int index) {
    setState(() {
      feeds.removeAt(index);
    });
  }

  double getCostPerKgDM(Map<String, dynamic> feed) {
    if (feed['ownFarm'] == true) return 0.0;
    return feed['price'] / (feed['dm'] / 100);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feed Ingredient Database'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => logoutToLogin(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => editFeed(),
        icon: const Icon(Icons.add),
        label: const Text('Add Ingredient'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${feeds.length} Feed Ingredients',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Manage feed composition, prices and availability limits.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          ...feeds.asMap().entries.map((entry) {
            final index = entry.key;
            final feed = entry.value;
            final costDM = getCostPerKgDM(feed);

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundColor: feed['ownFarm'] == true
                      ? Colors.green
                      : Colors.blue,
                  child: const Icon(Icons.grass, color: Colors.white),
                ),
                title: Text(
                  feed['name'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('DM: ${feed['dm']}% | CP: ${feed['cp']}%'),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('TDN: ${feed['tdn']}%'),
                        Text('ME: ${feed['me']} MJ/kg DM'),
                        Text('Calcium: ${feed['ca']}%'),
                        Text('Phosphorus: ${feed['p']}%'),
                        const Divider(),
                        Text(
                          feed['ownFarm'] == true
                              ? 'Source: Own farm production'
                              : 'Source: Purchased feed',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text('Purchase price: ₹${feed['price']}/kg'),
                        Text('Cost: ₹${costDM.toStringAsFixed(2)}/kg DM'),
                        const Divider(),
                        Text('Minimum: ${feed['min']} kg DM/day'),
                        Text('Maximum: ${feed['max']} kg DM/day'),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () => editFeed(index: index),
                              icon: const Icon(Icons.edit),
                              label: const Text('Edit'),
                            ),
                            TextButton.icon(
                              onPressed: () => deleteFeed(index),
                              icon: const Icon(Icons.delete, color: Colors.red),
                              label: const Text('Delete'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

// Pure-Dart two-phase simplex solver for linear programming.
// Maximises c.x subject to A.x <= b and x >= 0.
class _LinearProgramSolver {
  static const double eps = 1e-9;
  final int m;
  final int n;
  late final List<int> basic;
  late final List<int> nonBasic;
  late final List<List<double>> tableau;

  _LinearProgramSolver(List<List<double>> a, List<double> b, List<double> c)
      : m = b.length,
        n = c.length {
    basic = List<int>.generate(m, (i) => n + i);
    nonBasic = List<int>.generate(n + 1, (j) => j);
    nonBasic[n] = -1;
    tableau = List.generate(m + 2, (_) => List<double>.filled(n + 2, 0));
    for (var i = 0; i < m; i++) {
      for (var j = 0; j < n; j++) { tableau[i][j] = a[i][j]; }
      tableau[i][n] = -1;
      tableau[i][n + 1] = b[i];
    }
    for (var j = 0; j < n; j++) { tableau[m][j] = -c[j]; }
    tableau[m + 1][n] = 1;
  }

  void _pivot(int r, int s) {
    final inverse = 1 / tableau[r][s];
    for (var i = 0; i < m + 2; i++) {
      if (i == r) continue;
      for (var j = 0; j < n + 2; j++) {
        if (j == s) continue;
        tableau[i][j] -= tableau[r][j] * tableau[i][s] * inverse;
      }
    }
    for (var j = 0; j < n + 2; j++) {
      if (j != s) tableau[r][j] *= inverse;
    }
    for (var i = 0; i < m + 2; i++) {
      if (i != r) tableau[i][s] *= -inverse;
    }
    tableau[r][s] = inverse;
    final temp = basic[r];
    basic[r] = nonBasic[s];
    nonBasic[s] = temp;
  }

  bool _simplex(int phase) {
    final objectiveRow = phase == 1 ? m + 1 : m;

    // Bland's anti-cycling rule: choose the eligible variable with the
    // smallest index. A hard iteration limit also prevents a browser hang
    // if floating-point arithmetic causes the tableau to behave unexpectedly.
    const maxPivotIterations = 2000;
    for (var iteration = 0; iteration < maxPivotIterations; iteration++) {
      var entering = -1;
      for (var j = 0; j <= n; j++) {
        if (phase == 2 && nonBasic[j] == -1) continue;
        if (tableau[objectiveRow][j] < -eps &&
            (entering == -1 || nonBasic[j] < nonBasic[entering])) {
          entering = j;
        }
      }
      if (entering == -1) return true;

      var leaving = -1;
      for (var i = 0; i < m; i++) {
        if (tableau[i][entering] <= eps) continue;
        if (leaving == -1) {
          leaving = i;
        } else {
          final ratio = tableau[i][n + 1] / tableau[i][entering];
          final oldRatio = tableau[leaving][n + 1] / tableau[leaving][entering];
          if (ratio < oldRatio - eps ||
              ((ratio - oldRatio).abs() <= eps && basic[i] < basic[leaving])) {
            leaving = i;
          }
        }
      }
      if (leaving == -1) return false; // Unbounded objective.
      _pivot(leaving, entering);
    }

    // Treat failure to converge as an unsuccessful solve, never as a reason
    // to keep the DartPad browser thread running indefinitely.
    return false;
  }

  List<double>? solve() {
    if (m == 0) return List<double>.filled(n, 0);
    var row = 0;
    for (var i = 1; i < m; i++) {
      if (tableau[i][n + 1] < tableau[row][n + 1]) row = i;
    }
    if (tableau[row][n + 1] < -eps) {
      _pivot(row, n);
      if (!_simplex(1) || tableau[m + 1][n + 1] < -eps) return null;
      if (tableau[m + 1][n + 1].abs() > eps) return null;
      for (var i = 0; i < m; i++) {
        if (basic[i] == -1) {
          var entering = 0;
          for (var j = 1; j <= n; j++) {
            if (tableau[i][j] < tableau[i][entering] - eps ||
                ((tableau[i][j] - tableau[i][entering]).abs() <= eps && nonBasic[j] < nonBasic[entering])) {
              entering = j;
            }
          }
          _pivot(i, entering);
        }
      }
    }
    if (!_simplex(2)) return null;
    final solution = List<double>.filled(n, 0);
    for (var i = 0; i < m; i++) {
      if (basic[i] >= 0 && basic[i] < n) {
        solution[basic[i]] = tableau[i][n + 1];
      }
    }
    return solution;
  }
}

// --------------------------------------------------
// RATION FORMULATOR
// --------------------------------------------------

class RationFormulatorScreen extends StatefulWidget {
  const RationFormulatorScreen({super.key});

  @override
  State<RationFormulatorScreen> createState() => _RationFormulatorScreenState();
}

class _RationFormulatorScreenState extends State<RationFormulatorScreen> {
  final formKey = GlobalKey<FormState>();
  final dm = TextEditingController();
  final cp = TextEditingController();
  final tdn = TextEditingController();
  final me = TextEditingController();
  final ca = TextEditingController();
  final phosphorus = TextEditingController();
  List<Map<String, dynamic>>? result;
  String? resultMessage;
  double totalCost = 0;
  Map<String, double> achieved = {};

  @override
  void dispose() {
    dm.dispose(); cp.dispose(); tdn.dispose(); me.dispose(); ca.dispose(); phosphorus.dispose();
    super.dispose();
  }

  double _n(Map<String, dynamic> f, String key) => (f[key] as num).toDouble();
  double _target(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  void formulate() {
    final req = sharedAnimalRequirements;
    if (req == null) {
      setState(() { result = []; resultMessage = 'Save animal details first. The app has no calculated requirements to formulate against.'; });
      return;
    }
    final missing = List<String>.from(req['missing'] as List);
    final rawValues = Map<String, double>.from(req['totals'] as Map);
    // Only optimise nutrients for which a positive, numeric requirement exists.
    // Unknown Ca/P or missing category tables are reported, never assumed to be zero.
    final targets = <String, double>{
      for (final key in ['cp', 'tdn', 'me'])
        if ((rawValues[key] ?? 0) > 0) key: rawValues[key]!,
    };
    final dmTarget = rawValues['dm'] ?? 0;
    if (dmTarget <= 0) {
      setState(() {
        result = [];
        resultMessage = 'A ration cannot be calculated yet because this animal category has no validated daily dry-matter target in the integrated reference data. Missing information: ${missing.join('; ')}';
      });
      return;
    }
    final feeds = sharedFeedIngredients.where((f) => _n(f, 'dm') > 0 && _n(f, 'max') >= _n(f, 'min')).toList();
    if (feeds.isEmpty) {
      setState(() { result = []; resultMessage = 'Add feed ingredients with valid DM and inclusion limits in Feed Database.'; });
      return;
    }
    final lower = feeds.map((f) => _n(f, 'min')).toList();
    final upper = feeds.map((f) => _n(f, 'max')).toList();
    final baseDm = lower.fold<double>(0, (a, b) => a + b);
    final remainingDm = dmTarget - baseDm;
    if (remainingDm < -1e-7) {
      setState(() { result = []; resultMessage = 'The sum of ingredient minimum inclusions exceeds the calculated DM target. Reduce one or more minimum limits.'; });
      return;
    }

    double coefficient(Map<String, dynamic> feed, String nutrient) {
      if (nutrient == 'dm') return 1.0;
      if (nutrient == 'me') return _n(feed, 'me');
      return _n(feed, nutrient) / 100.0;
    }
    final nutrientKeys = targets.keys.toList();
    final baseSupply = <String, double>{};
    for (final key in nutrientKeys) {
      var total = 0.0;
      for (var i = 0; i < feeds.length; i++) { total += lower[i] * coefficient(feeds[i], key); }
      baseSupply[key] = total;
    }

    // Add one shortfall variable per known nutrient. The solver therefore
    // finds the closest attainable ration when feed limits make full coverage
    // impossible, rather than failing outright. Shortfall penalty is scaled
    // by each target so nutrients are compared as proportions of requirement.
    final feedCount = feeds.length;
    final variableCount = feedCount + nutrientKeys.length;
    final a = <List<double>>[];
    final b = <double>[];
    void addConstraint(List<double> row, double rhs) { a.add(row); b.add(rhs); }
    addConstraint(List<double>.generate(variableCount, (i) => i < feedCount ? 1.0 : 0.0), remainingDm);
    addConstraint(List<double>.generate(variableCount, (i) => i < feedCount ? -1.0 : 0.0), -remainingDm);
    for (var k = 0; k < nutrientKeys.length; k++) {
      final key = nutrientKeys[k];
      final row = List<double>.filled(variableCount, 0);
      for (var i = 0; i < feedCount; i++) row[i] = -coefficient(feeds[i], key);
      row[feedCount + k] = -1.0; // kg nutrient or MJ shortfall
      addConstraint(row, -(targets[key]! - baseSupply[key]!));
      // A shortfall cannot exceed the complete requirement.
      final cap = List<double>.filled(variableCount, 0);
      cap[feedCount + k] = 1.0;
      addConstraint(cap, targets[key]!);
    }
    for (var i = 0; i < feedCount; i++) {
      final row = List<double>.filled(variableCount, 0);
      row[i] = 1;
      addConstraint(row, upper[i] - lower[i]);
    }
    final objective = List<double>.filled(variableCount, 0);
    for (var i = 0; i < feedCount; i++) {
      final f = feeds[i];
      final costPerKgDm = f['ownFarm'] == true ? 0.0 : _n(f, 'price') / (_n(f, 'dm') / 100.0);
      objective[i] = -costPerKgDm;
    }
    for (var k = 0; k < nutrientKeys.length; k++) {
      objective[feedCount + k] = -1000.0 / targets[nutrientKeys[k]]!;
    }
    final solution = _LinearProgramSolver(a, b, objective).solve();
    if (solution == null) {
      setState(() { result = []; resultMessage = 'The closest-ration solver could not converge. Check feed inclusion limits and ingredient data.'; });
      return;
    }
    final amounts = <Map<String, dynamic>, double>{};
    for (var i = 0; i < feedCount; i++) {
      amounts[feeds[i]] = lower[i] + solution[i].clamp(0.0, upper[i] - lower[i]).toDouble();
    }
    double supply(String key) {
      if (key == 'dm') return amounts.values.fold<double>(0, (a, v) => a + v);
      var total = 0.0;
      for (final f in feeds) { total += (amounts[f] ?? 0) * coefficient(f, key); }
      return total;
    }
    final rows = <Map<String, dynamic>>[];
    var cost = 0.0;
    for (final f in feeds) {
      final kgDm = amounts[f] ?? 0;
      if (kgDm <= 0.0001) continue;
      final fresh = kgDm / (_n(f, 'dm') / 100.0);
      final lineCost = f['ownFarm'] == true ? 0.0 : fresh * _n(f, 'price');
      cost += lineCost;
      rows.add({'name': f['name'], 'dm': kgDm, 'fresh': fresh, 'cost': lineCost, 'ownFarm': f['ownFarm'] == true});
    }
    final actual = <String, double>{
      'dm': supply('dm'), 'cp': supply('cp'), 'tdn': supply('tdn'),
      'me': supply('me'), 'ca': supply('ca'), 'p': supply('p'),
    };
    final deficits = <String, double>{};
    for (final key in targets.keys) {
      deficits[key] = (targets[key]! - actual[key]!).clamp(0.0, double.infinity).toDouble();
    }
    final unmet = deficits.entries.where((e) => e.value > (targets[e.key]! * 0.005)).map((e) => e.key.toUpperCase()).toList();
    final unassessed = <String>[];
    if (!rawValues.containsKey('ca') || rawValues['ca']! <= 0) unassessed.add('Ca requirement unavailable');
    if (!rawValues.containsKey('p') || rawValues['p']! <= 0) unassessed.add('P requirement unavailable');
    setState(() {
      result = rows;
      totalCost = cost;
      achieved = actual;
      resultMessage = [
        'Closest attainable ration calculated using the available requirement targets. It is not necessarily fully balanced.',
        if (unmet.isNotEmpty) 'Below target: ${unmet.join(', ')}. See the shortfall report and manage these nutrients.',
        if (unassessed.isNotEmpty) 'Not assessed: ${unassessed.join('; ')}.',
        if (missing.isNotEmpty) 'Reference-data limitations: ${missing.join('; ')}.'
      ].join('\n');
    });
  }

  Widget _field(String label, TextEditingController controller, String unit) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: '$label ($unit)', border: const OutlineInputBorder()),
      validator: (v) {
        final n = double.tryParse((v ?? '').trim());
        if (n == null || n < 0) return 'Enter a valid number (0 or more)';
        return null;
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ration Formulator'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => logoutToLogin(context),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Automatic ration formulation', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('Requirements are taken automatically from the saved animal profile. You do not need to enter DM, CP, TDN, ME, calcium or phosphorus manually.'),
        const SizedBox(height: 14),
        if (sharedAnimalRequirements == null)
          const Card(child: Padding(padding: EdgeInsets.all(14), child: Text('No saved animal profile. Open Animal Details, enter the animal information and press Save Animal.')))
        else ...[
          Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${sharedAnimalRequirements!['species']} • ${sharedAnimalRequirements!['category']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            ...(sharedAnimalRequirements!['breakdown'] as Map<String, Map<String, double>>).entries.map((e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Text('${e.key.toUpperCase()}: maintenance ${e.value['maintenance']!.toStringAsFixed(2)} + production ${e.value['production']!.toStringAsFixed(2)} + pregnancy ${e.value['pregnancy']!.toStringAsFixed(2)} = ${e.value['total']!.toStringAsFixed(2)} ${e.key == 'cp' ? 'kg/day' : e.key == 'me' ? 'MJ/day' : 'kg/day'}'),
            )),
            const Divider(),
            if ((sharedAnimalRequirements!['missing'] as List).isNotEmpty)
              Text('Not available / not validated: ${(sharedAnimalRequirements!['missing'] as List).join('; ')}', style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.w600))
            else
              const Text('All required nutrient targets are available.', style: TextStyle(color: Colors.green)),
          ]))),
          SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: formulate, icon: const Icon(Icons.auto_fix_high), label: const Text('Formulate ration automatically'))),
        ],
        const SizedBox(height: 16),
        if (resultMessage != null) Card(color: Colors.orange.shade50, child: Padding(padding: const EdgeInsets.all(12), child: Text(resultMessage!))),
        if (result != null && result!.isNotEmpty) ...[
          Text('Suggested ingredient quantities', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          ...result!.map((r) => Card(child: ListTile(
            title: Text(r['name'].toString()),
            subtitle: Text('${(r['dm'] as double).toStringAsFixed(2)} kg DM/day  •  ${(r['fresh'] as double).toStringAsFixed(2)} kg fresh/day${r['ownFarm'] == true ? '  •  Own farm' : ''}'),
            trailing: Text('₹${(r['cost'] as double).toStringAsFixed(2)}'),
          ))),
          Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Estimated daily cash cost: ₹${totalCost.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const Divider(),
            const Text('Achieved nutrient supply', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('DM supplied: ${achieved['dm']!.toStringAsFixed(2)} kg/day'),
            Text('CP supplied: ${achieved['cp']!.toStringAsFixed(3)} kg/day'),
            Text('TDN supplied: ${achieved['tdn']!.toStringAsFixed(2)} kg/day'),
            Text('ME supplied: ${achieved['me']!.toStringAsFixed(2)} MJ/day'),
            Text('Ca supplied: ${achieved['ca']!.toStringAsFixed(3)} kg/day (requirement not assessed if unavailable)'),
            Text('P supplied: ${achieved['p']!.toStringAsFixed(3)} kg/day (requirement not assessed if unavailable)'),
            const Divider(),
            const Text('Nutrient shortfall management', style: TextStyle(fontWeight: FontWeight.bold)),
            ...(['cp','tdn','me'].where((k) => (sharedAnimalRequirements?['totals'] as Map?)?.containsKey(k) == true).map((k) {
              final target = ((sharedAnimalRequirements!['totals'] as Map)[k] as num).toDouble();
              final supplied = achieved[k] ?? 0;
              final deficit = (target - supplied).clamp(0.0, double.infinity).toDouble();
              final unit = k == 'me' ? 'MJ/day' : 'kg/day';
              return Text('${k.toUpperCase()}: target ${target.toStringAsFixed(3)}, supplied ${supplied.toStringAsFixed(3)}, short by ${deficit.toStringAsFixed(3)} $unit');
            })),
          ]))),
        ],
        const SizedBox(height: 12),
        const Text('Important limitations', style: TextStyle(fontWeight: FontWeight.bold)),
        const Text('''• This uses a pure-Dart linear-programming solver to prioritise nutrient target coverage and then cash cost, with shortfall variables when available feeds cannot meet every target. It is a closest-fit mathematical estimate, not a complete biological feeding model.
• CP, TDN, Ca and P are entered as percentages of dry matter; ME is entered as MJ/kg DM. Ingredient inclusion limits are kg DM/day.
• Ingredient maximums are daily inclusion limits, not an automatic field-stock availability check.
• It does not yet enforce roughage:concentrate ratio, physically effective fibre, starch, fat, maximum intake, mineral-vitamin premix rules or ingredient interactions.
• Own-farm feeds are assigned zero cash purchase cost; this does not mean their production is economically free.
• Initial feed composition values are illustrative. Replace them with lab or trusted feed-table values before using the output for actual animals.'''),
      ]),
    );
  }
}

// --------------------------------------------------
// ANIMAL DETAILS SCREEN
// --------------------------------------------------

class AnimalDetailsScreen extends StatefulWidget {
  const AnimalDetailsScreen({super.key, this.onSaved});

  final VoidCallback? onSaved;

  @override
  State<AnimalDetailsScreen> createState() => _AnimalDetailsScreenState();
}

class _AnimalDetailsScreenState extends State<AnimalDetailsScreen> {
  final formKey = GlobalKey<FormState>();

  String species = 'Cow';
  String category = 'Lactating';
  String calfMilkType = 'Whole milk';
  String growingSex = 'Female';

  bool lactatingAnimalAlsoPregnant = false;

  final nameController = TextEditingController();
  final weightController = TextEditingController();
  final milkController = TextEditingController();
  final fatController = TextEditingController();
  final daysInMilkController = TextEditingController();
  final pregnancyMonthController = TextEditingController();
  final daysToCalvingController = TextEditingController();
  final ageController = TextEditingController();
  final gainController = TextEditingController();
  final calfAgeDaysController = TextEditingController();
  final calfMilkController = TextEditingController();
  final calfStarterController = TextEditingController();
  final calfForageController = TextEditingController();

  Map<String, String>? savedAnimal;

  @override
  void dispose() {
    nameController.dispose();
    weightController.dispose();
    milkController.dispose();
    fatController.dispose();
    daysInMilkController.dispose();
    pregnancyMonthController.dispose();
    daysToCalvingController.dispose();
    ageController.dispose();
    gainController.dispose();
    calfAgeDaysController.dispose();
    calfMilkController.dispose();
    calfStarterController.dispose();
    calfForageController.dispose();
    super.dispose();
  }

  Widget numberField(
    String label,
    TextEditingController controller, {
    bool required = true,
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          final text = value?.trim() ?? '';

          if (text.isEmpty) {
            return required ? 'This field is required' : null;
          }

          final number = double.tryParse(text);

          if (number == null || number < 0) {
            return 'Enter a valid positive number';
          }

          if (required && number == 0) {
            return 'Value must be greater than zero';
          }

          return null;
        },
      ),
    );
  }

  Widget textField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Map<String, dynamic> buildSharedRequirementResult() {
    final bw = double.tryParse(weightController.text.trim()) ?? 0;
    final zero = <String, double>{'dm': 0, 'cp': 0, 'tdn': 0, 'me': 0};
    final breakdown = <String, Map<String, double>>{};
    final missing = <String>[];
    void put(String key, double maintenance, double production, double pregnancy) {
      breakdown[key] = {'maintenance': maintenance, 'production': production,
        'pregnancy': pregnancy, 'total': maintenance + production + pregnancy};
    }
    const maintenance = <List<double>>[
      [200,4.32,1.92,6.94,259],[250,5.40,2.28,8.24,306],[300,6.48,2.62,9.47,351],
      [350,7.56,2.95,10.67,394],[400,8.64,3.27,11.82,436],[450,9.72,3.58,12.94,476],
      [500,10.80,3.88,14.04,515],[550,11.88,4.18,15.10,553],[600,12.96,4.47,16.15,591],
      [650,14.04,4.75,17.18,627],[700,15.12,5.03,18.19,663],[750,16.20,5.31,19.19,698],[800,17.28,5.58,20.17,733],
    ];
    double interp(List<List<double>> table, double x, int col) {
      if (x < table.first[0] || x > table.last[0]) return double.nan;
      for (final r in table) { if ((r[0]-x).abs()<0.000001) return r[col]; }
      for (var i=0;i<table.length-1;i++) {
        final a=table[i], b=table[i+1];
        if (x>a[0] && x<b[0]) { final f=(x-a[0])/(b[0]-a[0]); return a[col]+f*(b[col]-a[col]); }
      }
      return double.nan;
    }
    double pregDm=0, pregTdn=0, pregMe=0, pregCp=0;
    int? month;
    if (category == 'Pregnant') month=int.tryParse(pregnancyMonthController.text.trim());
    if (category == 'Lactating' && lactatingAnimalAlsoPregnant) month=int.tryParse(pregnancyMonthController.text.trim());
    if (category == 'Dry') month=null; // Dry form currently records days-to-calving, not a verified gestation month.
    if (month != null) {
      final rows = species == 'Cow'
        ? <List<double>>[[6,.85,.64,2.30,169],[7,.99,.74,2.67,216],[8,1.13,.84,3.05,263]]
        : <List<double>>[[6,1.00,.80,2.76,203],[7,1.20,.90,3.21,259],[8,1.40,1.00,3.66,316],[9,1.50,1.10,4.11,373]];
      final row = rows.where((r)=>r[0]==month).toList();
      if (row.isEmpty) { missing.add('pregnancy increment for month $month is outside the integrated ${species.toLowerCase()} reference table'); }
      else { pregDm=row[0][1]; pregTdn=row[0][2]; pregMe=row[0][3]*4.184; pregCp=row[0][4]/1000; }
    }
    final canUseAdultBase = bw>=200 && bw<=800 && (category=='Lactating' || category=='Dry' || category=='Pregnant');
    if (canUseAdultBase) {
      final mDm=interp(maintenance,bw,1), mTdn=interp(maintenance,bw,2), mMe=interp(maintenance,bw,3)*4.184, mCp=interp(maintenance,bw,4)/1000;
      var pDm=0.0, pTdn=0.0, pMe=0.0, pCp=0.0;
      if (category=='Lactating') {
        final milk=double.tryParse(milkController.text.trim()) ?? 0;
        final fat=double.tryParse(fatController.text.trim()) ?? 0;
        final cow=<List<double>>[[3,.450,.290,1.05,96],[4,.510,.330,1.20,96],[5,.570,.370,1.34,96],[6,.640,.410,1.50,96],[7,.700,.460,1.64,96]];
        final buffalo=<List<double>>[[4,.550,.360,1.29,124],[5,.610,.400,1.43,124],[6,.670,.440,1.58,124],[7,.740,.480,1.73,124],[8,.800,.520,1.88,124],[9,.860,.560,2.02,124],[10,.930,.600,2.17,124]];
        final table=species=='Cow'?cow:buffalo;
        if (fat<table.first[0] || fat>(species=='Cow'?10:10)) {
          missing.add('milk-production values outside supported fat range');
        } else {
          double per(int col) {
            if (fat<=table.last[0]) return interp(table,fat,col);
            final a=table[table.length-2], b=table.last;
            return b[col]+(fat-b[0])*(b[col]-a[col])/(b[0]-a[0]);
          }
          pDm=milk*per(1); pTdn=milk*per(2); pMe=milk*per(3)*4.184; pCp=milk*per(4)/1000;
          if (species=='Cow' && fat>7) missing.add('cow milk fat above 7% uses extrapolated estimates; verify before ration use');
        }
      }
      put('dm',mDm,pDm,pregDm); put('tdn',mTdn,pTdn,pregTdn); put('me',mMe,pMe,pregMe); put('cp',mCp,pCp,pregCp);
    } else {
      // No numeric zeroes are displayed when a category lacks a validated table.
      breakdown.clear();
      if (category=='Growing calf / heifer') missing.add('validated complete nutrient requirement table for growing heifers is not integrated');
      else if (category=='Young calf (0–3 months)') missing.add('calf feeding schedule is not a complete DM, CP, TDN, ME, Ca and P nutrient balance');
      else if (category=='Growing male') missing.add('validated complete nutrient requirements for this category are not integrated');
      else missing.add('adult maintenance reference is only available for 200–800 kg body weight');
    }
    if (category=='Dry') missing.add('dry-animal pregnancy stage is not captured as a gestation month; enter a validated pregnancy stage before calculation');
    if (category=='Lactating' || category=='Pregnant' || category=='Dry') {
      missing.add('calcium (Ca) and phosphorus (P) daily requirements are not available in the integrated reference tables');
    }
    if (category=='Growing calf / heifer' || category=='Young calf (0–3 months)') {
      missing.add('complete verified Ca and P targets are not integrated');
    }
    return {'species':species,'category':category,'breakdown':breakdown,
      'totals':{for(final e in breakdown.entries)e.key:e.value['total']!},'missing':missing.toSet().toList()};
  }

  void saveAnimal() {
    if (!formKey.currentState!.validate()) return;

    if (category == 'Young calf (0–3 months)') {
      final ageDays = double.tryParse(calfAgeDaysController.text.trim()) ?? 0;
      if (ageDays > 90 || ageDays != ageDays.roundToDouble()) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enter the calf age as a whole number from 1 to 90 days'),
          ),
        );
        return;
      }
    }

    if (category == 'Pregnant' ||
        (category == 'Lactating' && lactatingAnimalAlsoPregnant)) {
      final month = double.tryParse(pregnancyMonthController.text.trim()) ?? 0;
      if (month < 1 || month > 9 || month != month.roundToDouble()) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pregnancy month must be a whole number from 1 to 9')),
        );
        return;
      }
    }

    final details = <String, String>{
      'Animal name / ID': nameController.text.trim().isEmpty
          ? 'Not entered'
          : nameController.text.trim(),
      'Species': species,
      'Category': category,
      'Body weight': '${weightController.text} kg',
    };

    if (category == 'Lactating') {
      details['Milk production'] = '${milkController.text} litres/day';
      details['Milk fat'] = '${fatController.text}%';
      details['Days in milk'] = daysInMilkController.text;

      if (lactatingAnimalAlsoPregnant) {
        details['Pregnancy month'] = pregnancyMonthController.text;
      }
    } else if (category == 'Dry') {
      if (daysToCalvingController.text.trim().isNotEmpty) {
        details['Expected days to calving'] = daysToCalvingController.text;
      }
    } else if (category == 'Pregnant') {
      details['Pregnancy month'] = pregnancyMonthController.text;
    } else if (category == 'Young calf (0–3 months)') {
      details['Age'] = '${calfAgeDaysController.text} days';
      details['Milk type'] = calfMilkType;
      details['Milk / reconstituted milk replacer'] =
          '${calfMilkController.text} litres/day';
      if (calfStarterController.text.trim().isNotEmpty) {
        details['Calf starter'] = '${calfStarterController.text} kg/day';
      }
      if (calfForageController.text.trim().isNotEmpty) {
        details['Forage'] = '${calfForageController.text} kg/day';
      }
    } else if (category == 'Growing calf / heifer') {
      details['Age'] = '${ageController.text} months';
      details['Sex'] = growingSex;
      details['Target daily weight gain'] = '${gainController.text} kg/day';
    }

    setState(() {
      savedAnimal = details;
      sharedAnimalRequirements = buildSharedRequirementResult();
    });

    // Notify the parent so the Ration tab is rebuilt with the newly
    // calculated sharedAnimalRequirements.
    widget.onSaved?.call();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Animal details saved successfully')),
    );
  }

  // Reference feeding schedules for young calves.
  // Cow schedule: ICAR-CCARI, Goa.
  // Buffalo schedule: ICAR-CIRB, Hisar (adapted from Mandal et al., 2003).
  Map<String, dynamic> getCalfTargets(int ageDays) {
    if (ageDays <= 3) {
      return {
        'colostrum': 3.0,
        'milk': null,
        'starter': null,
        'forage': null,
        'starterNote': 'Do not use the routine starter schedule during the colostrum period.',
        'forageNote': 'No forage target in this early neonatal period.',
        'sourceNote': 'Days 1–3: prioritise prompt, adequate colostrum feeding and neonatal care.',
      };
    }

    if (species == 'Cow') {
      if (ageDays <= 15) {
        return {
          'milk': 3.0,
          'starter': null,
          'forage': null,
          'starterNote': 'The ICAR-CCARI schedule does not specify a starter quantity for this age band.',
          'forageNote': 'The ICAR-CCARI schedule does not specify a forage quantity for this age band.',
          'sourceNote': 'ICAR-CCARI cow-calf schedule: days 4–15.',
        };
      } else if (ageDays <= 30) {
        return {
          'milk': 3.5,
          'starter': null,
          'forage': null,
          'starterNote': 'Offer good-quality calf starter; the source schedule says ad libitum, not a fixed kg target.',
          'forageNote': 'Offer suitable green fodder; the source schedule says ad libitum, not a fixed kg target.',
          'sourceNote': 'ICAR-CCARI cow-calf schedule: days 16–30.',
        };
      } else if (ageDays <= 60) {
        return {
          'milk': 2.5,
          'starter': 0.25,
          'forage': null,
          'starterNote': 'Reference starter amount from the 1–2 month age band.',
          'forageNote': 'Offer suitable legume green fodder; the source schedule says ad libitum.',
          'sourceNote': 'ICAR-CCARI cow-calf schedule: 1–2 months.',
        };
      } else {
        return {
          'milk': 2.0,
          'starter': 0.5,
          'forageMin': 2.0,
          'forageMax': 3.0,
          'starterNote': 'Reference starter amount from the 2–3 month age band.',
          'forageNote': 'Reference legume green fodder range from the 2–3 month age band.',
          'sourceNote': 'ICAR-CCARI cow-calf schedule: 2–3 months.',
        };
      }
    }

    // ICAR-CIRB weekly schedule for buffalo calves.
    const buffaloSchedule = [
      [4, 7, 2.50, 0.00, 0.00],
      [8, 14, 2.50, 0.05, 0.25],
      [15, 21, 3.00, 0.10, 0.35],
      [22, 28, 3.50, 0.20, 0.50],
      [29, 35, 3.50, 0.40, 0.55],
      [36, 42, 3.00, 0.60, 0.60],
      [43, 49, 3.00, 0.70, 0.70],
      [50, 56, 2.00, 0.80, 0.80],
      [57, 63, 1.50, 1.00, 1.00],
      [64, 70, 1.50, 1.20, 1.10],
      [71, 77, 1.00, 1.30, 1.20],
      [78, 84, 0.50, 1.40, 1.40],
      [85, 90, 0.00, 1.70, 1.90],
    ];

    for (final row in buffaloSchedule) {
      final start = row[0] as int;
      final end = row[1] as int;
      if (ageDays >= start && ageDays <= end) {
        return {
          'milk': row[2],
          'starter': row[3],
          'forage': row[4],
          'starterNote': 'Reference daily calf-starter quantity.',
          'forageNote': 'Reference daily green-roughage quantity.',
          'sourceNote': 'ICAR-CIRB buffalo-calf schedule: days $start–$end.',
        };
      }
    }
    return {};
  }

  String comparisonText({
    required String label,
    required double? actual,
    required double? target,
    required String unit,
  }) {
    if (target == null) return '$label: no fixed quantity specified in this reference schedule.';
    if (actual == null) return '$label: target ${target.toStringAsFixed(2)} $unit; actual intake not entered.';
    final difference = actual - target;
    if (difference.abs() < 0.01) {
      return '$label: actual ${actual.toStringAsFixed(2)} $unit — matches reference ${target.toStringAsFixed(2)} $unit.';
    }
    if (difference < 0) {
      return '$label: actual ${actual.toStringAsFixed(2)} $unit — ${(-difference).toStringAsFixed(2)} $unit below reference ${target.toStringAsFixed(2)} $unit.';
    }
    return '$label: actual ${actual.toStringAsFixed(2)} $unit — ${difference.toStringAsFixed(2)} $unit above reference ${target.toStringAsFixed(2)} $unit.';
  }

  Widget calfFeedingRecommendationCard() {
    final ageDays = int.tryParse(calfAgeDaysController.text.trim()) ?? 0;
    final targets = getCalfTargets(ageDays);
    final milkActual = double.tryParse(calfMilkController.text.trim());
    final starterActual = double.tryParse(calfStarterController.text.trim());
    final forageActual = double.tryParse(calfForageController.text.trim());
    final milkTarget = targets['milk'] as double?;
    final starterTarget = targets['starter'] as double?;
    final forageTarget = targets['forage'] as double?;
    final isWholeMilk = calfMilkType == 'Whole milk';

    return Card(
      margin: const EdgeInsets.only(top: 16, bottom: 24),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Young Calf Feeding Guide',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Reference schedule for ${species.toLowerCase()} calf, age $ageDays days.'),
            const Divider(height: 24),
            if (ageDays <= 3) ...[
              const Text(
                'Colostrum period',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Text(
                'Feed good-quality colostrum promptly after birth. The 3.0 kg/day figure shown in the ICAR-CCARI cow schedule is a reference only; assess the calf, colostrum quality and local veterinary guidance. Do not delay the first colostrum feeding.',
              ),
              if (species == 'Cow')
                Text(comparisonText(
                  label: 'Colostrum',
                  actual: milkActual,
                  target: targets['colostrum'] as double?,
                  unit: 'litres/day (approx.)',
                )),
            ] else ...[
              Text(
                'Milk reference: ${milkTarget == null ? 'not specified' : '${milkTarget.toStringAsFixed(2)} litres/day (approximately)'}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              if (isWholeMilk)
                Text(comparisonText(
                  label: 'Whole milk',
                  actual: milkActual,
                  target: milkTarget,
                  unit: 'litres/day',
                ))
              else
                const Text(
                  'You selected milk replacer or both. The reference schedule is expressed as whole milk, so this app will not compare liquid volume as if it were nutritionally equivalent. Mix milk replacer exactly according to its manufacturer’s directions.',
                ),
              const SizedBox(height: 10),
              Text(
                'Calf starter: ${starterTarget == null ? (targets['starterNote'] ?? 'No fixed amount specified.') : '${starterTarget.toStringAsFixed(2)} kg/day'}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (starterTarget != null)
                Text(comparisonText(
                  label: 'Starter',
                  actual: starterActual,
                  target: starterTarget,
                  unit: 'kg/day',
                ))
              else
                Text(targets['starterNote'] ?? ''),
              const SizedBox(height: 10),
              Text(
                'Green forage: ${forageTarget != null ? '${forageTarget.toStringAsFixed(2)} kg/day' : (targets['forageMin'] != null ? '${(targets['forageMin'] as double).toStringAsFixed(1)}–${(targets['forageMax'] as double).toStringAsFixed(1)} kg/day' : 'no fixed amount specified')}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (forageTarget != null)
                Text(comparisonText(
                  label: 'Forage',
                  actual: forageActual,
                  target: forageTarget,
                  unit: 'kg/day (fresh)',
                ))
              else if (targets['forageMin'] != null)
                Text('Compare the actual forage intake with the reference range shown above.')
              else
                Text(targets['forageNote'] ?? ''),
            ],
            const Divider(height: 24),
            Text(targets['sourceNote'] ?? ''),
            const SizedBox(height: 8),
            const Text(
              'Important: This is an age-based reference feeding guide, not a complete nutrient-balance or disease assessment. Keep clean drinking water available. Introduce starter and forage gradually, monitor actual intake and growth, and seek veterinary advice for scours, poor suckling or failure to gain weight.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }


  double interpolateTable(List<List<double>> table, double x, int xColumn, int yColumn) {
    if (x < table.first[xColumn] || x > table.last[xColumn]) {
      throw RangeError('Input outside reference table');
    }
    for (var i = 0; i < table.length - 1; i++) {
      final x1 = table[i][xColumn];
      final x2 = table[i + 1][xColumn];
      if (x >= x1 && x <= x2) {
        final y1 = table[i][yColumn];
        final y2 = table[i + 1][yColumn];
        return y1 + ((x - x1) / (x2 - x1)) * (y2 - y1);
      }
    }
    return table.last[yColumn];
  }

  // Used only when the cow fat value is above the published ICAR (2013)
  // range. This is an estimate based on the slope between the final two
  // reference rows, not a directly published ICAR value.
  double extrapolateFromLastTwoRows(
    List<List<double>> table,
    double x,
    int xColumn,
    int yColumn,
  ) {
    final previous = table[table.length - 2];
    final last = table.last;
    final x1 = previous[xColumn];
    final x2 = last[xColumn];
    final y1 = previous[yColumn];
    final y2 = last[yColumn];
    return y2 + ((x - x2) / (x2 - x1)) * (y2 - y1);
  }

  Widget lactatingRequirementsCard() {
    final bw = double.tryParse(weightController.text.trim());
    final milk = double.tryParse(milkController.text.trim());
    final fat = double.tryParse(fatController.text.trim());

    if (bw == null || milk == null || fat == null) return const SizedBox.shrink();

    // ICAR (2013) maintenance table: BW, DM kg, TDN kg, ME Mcal, CP g.
    const maintenance = <List<double>>[
      [200, 4.32, 1.92, 6.94, 259],
      [250, 5.40, 2.28, 8.24, 306],
      [300, 6.48, 2.62, 9.47, 351],
      [350, 7.56, 2.95, 10.67, 394],
      [400, 8.64, 3.27, 11.82, 436],
      [450, 9.72, 3.58, 12.94, 476],
      [500, 10.80, 3.88, 14.04, 515],
      [550, 11.88, 4.18, 15.10, 553],
      [600, 12.96, 4.47, 16.15, 591],
      [650, 14.04, 4.75, 17.18, 627],
      [700, 15.12, 5.03, 18.19, 663],
      [750, 16.20, 5.31, 19.19, 698],
      [800, 17.28, 5.58, 20.17, 733],
    ];

    // Each row: milk fat %, DM kg/kg milk, TDN kg/kg milk,
    // ME Mcal/kg milk, CP g/kg milk.
    const cowMilk = <List<double>>[
      [3, .450, .290, 1.05, 96],
      [4, .510, .330, 1.20, 96],
      [5, .570, .370, 1.34, 96],
      [6, .640, .410, 1.50, 96],
      [7, .700, .460, 1.64, 96],
    ];
    const buffaloMilk = <List<double>>[
      [4, .550, .360, 1.29, 124],
      [5, .610, .400, 1.43, 124],
      [6, .670, .440, 1.58, 124],
      [7, .740, .480, 1.73, 124],
      [8, .800, .520, 1.88, 124],
      [9, .860, .560, 2.02, 124],
      [10, .930, .600, 2.17, 124],
    ];

    final milkTable = species == 'Cow' ? cowMilk : buffaloMilk;
    final minFat = milkTable.first[0];
    // ICAR (2013) cow table ends at 7%; allow estimates up to 10% by
    // extrapolating the last two cow rows. Buffalo reference data ends at 10%.
    final maxFat = species == 'Cow' ? 10.0 : milkTable.last[0];
    final isCowFatEstimate = species == 'Cow' && fat > milkTable.last[0];

    if (bw < 200 || bw > 800 || fat < minFat || fat > maxFat) {
      return Card(
        margin: const EdgeInsets.only(top: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Nutrient calculation is not available for these inputs. '
            'The ICAR (2013) reference table used here covers body weights '
            '200–800 kg and milk fat ${minFat.toStringAsFixed(0)}–'
            '${maxFat.toStringAsFixed(0)}% for ${species.toLowerCase()}s.',
          ),
        ),
      );
    }

    final base = List<double>.generate(
      4,
      (i) => interpolateTable(maintenance, bw, 0, i + 1),
    );
    final perMilk = List<double>.generate(4, (i) {
      if (isCowFatEstimate) {
        return extrapolateFromLastTwoRows(milkTable, fat, 0, i + 1);
      }
      return interpolateTable(milkTable, fat, 0, i + 1);
    });

    final totalDm = base[0] + milk * perMilk[0];
    final totalTdn = base[1] + milk * perMilk[1];
    final totalMeMcal = base[2] + milk * perMilk[2];
    final totalCpG = base[3] + milk * perMilk[3];

    Widget resultLine(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );

    return Card(
      margin: const EdgeInsets.only(top: 16, bottom: 24),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Daily Nutrient Requirements',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text('ICAR (2013) reference calculation for ${species.toLowerCase()}'),
            if (isCowFatEstimate) ...[
              const SizedBox(height: 8),
              const Text(
                'ESTIMATED VALUE: ICAR (2013) cow milk table ends at 7% fat. '
                'For values above 7% and up to 10%, milk-production values are '
                'extrapolated from the 6–7% rows. These are estimates, not '
                'direct ICAR table values; verify with a nutritionist before '
                'using them for final ration formulation.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const Divider(height: 24),
            resultLine('Dry matter (DM)', '${totalDm.toStringAsFixed(2)} kg/day'),
            resultLine('Crude protein (CP)', '${(totalCpG / 1000).toStringAsFixed(3)} kg/day'),
            resultLine('Total digestible nutrients (TDN)', '${totalTdn.toStringAsFixed(2)} kg/day'),
            resultLine('Metabolizable energy (ME)', '${(totalMeMcal * 4.184).toStringAsFixed(2)} MJ/day'),
            const Divider(height: 20),
            const Text(
              'Calculation method',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Text(
              'Total = maintenance requirement interpolated by body weight '
              '+ milk-production requirement per kg of milk interpolated by fat %. '
              'Milk litres are treated as approximately equal to kg of milk. '
              'ME is converted from Mcal to MJ (1 Mcal = 4.184 MJ).',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 10),
            const Text(
              'Calcium and phosphorus are not calculated in this version because '
              'the ICAR (2013) tables used for these calculations do not provide '
              'the corresponding values. Do not treat this as a complete balanced '
              'ration or use it as the sole basis for mineral supplementation.',
              style: TextStyle(fontSize: 12, color: Colors.deepOrange),
            ),
            const SizedBox(height: 8),
            const Text(
              'This nutrient calculation card is for lactating adult animals. '
              'Dry-animal feeding guidance and late-pregnancy increments are '
              'shown separately in their respective categories. Complete nutrient '
              'calculations for growing stock and young calves are still pending.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }


  Widget requirementBreakdownCard() {
    final req=sharedAnimalRequirements!;
    final breakdown=req['breakdown'] as Map<String, Map<String,double>>;
    final missing=List<String>.from(req['missing'] as List);
    String unit(String key)=>key=='cp'?'kg/day':key=='me'?'MJ/day':'kg/day';
    return Card(margin: const EdgeInsets.only(top:16), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
      const Text('Requirement breakdown',style:TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
      const SizedBox(height:6),
      const Text('Maintenance + production + pregnancy = total. Values are shown only where a reference calculation is available.'),
      const SizedBox(height:10),
      ...breakdown.entries.map((e)=>Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Text('${e.key.toUpperCase()} (${unit(e.key)}): ${e.value['maintenance']!.toStringAsFixed(2)} + ${e.value['production']!.toStringAsFixed(2)} + ${e.value['pregnancy']!.toStringAsFixed(2)} = ${e.value['total']!.toStringAsFixed(2)}'))),
      const Divider(),
      const Text('Not yet validated / unavailable',style:TextStyle(fontWeight:FontWeight.bold,color:Colors.deepOrange)),
      ...missing.map((m)=>Padding(padding:const EdgeInsets.only(top:4),child:Text('• $m',style:const TextStyle(fontSize:12,color:Colors.deepOrange)))),
      const SizedBox(height:6),
      const Text('The ration tool can calculate a closest-possible ration from available validated targets. Nutrients without a verified requirement are clearly marked as not assessed; do not treat the ration as fully balanced.',style:TextStyle(fontSize:12,fontWeight:FontWeight.w600)),
    ])));
  }

  Widget pregnancyRequirementsCard() {
    final month = int.tryParse(pregnancyMonthController.text.trim());
    if (month == null) return const SizedBox.shrink();

    // ICAR (2013) pregnancy increments. DM, TDN in kg/day;
    // ME in Mcal/day; protein fractions in g/day.
    final List<List<double>> table;
    final String stage;
    if (species == 'Cow') {
      const cowTable = <List<double>>[
        [6, 0.85, 0.64, 2.30, 109, 96, 56, 169],
        [7, 0.99, 0.74, 2.67, 143, 112, 85, 216],
        [8, 1.13, 0.84, 3.05, 178, 128, 113, 263],
      ];
      if (month < 6 || month > 8) {
        return _pregnancyNotAvailableCard(
          'The ICAR (2013) cattle pregnancy table used here provides '
          'increments for months 6–9 only (shown as 6–7, 7–8 and 8–9). '
          'For this selected month, no numeric increment is displayed. '
          'This does not mean the animal has no nutrient requirement.',
        );
      }
      table = cowTable;
      stage = '${month}–${month + 1} months';
    } else {
      const buffaloTable = <List<double>>[
        [6, 1.00, 0.80, 2.76, 131, 115.4, 67, 203],
        [7, 1.20, 0.90, 3.21, 172, 134.2, 101, 259],
        [8, 1.40, 1.00, 3.66, 214, 153.0, 136, 316],
        [9, 1.50, 1.10, 4.11, 255, 171.8, 171, 373],
      ];
      if (month < 6 || month > 9) {
        return _pregnancyNotAvailableCard(
          'The ICAR (2013) buffalo pregnancy table used here provides '
          'increments for months 6–10 only (shown as 6–7, 7–8, 8–9 and 9–10). '
          'For this selected month, no numeric increment is displayed. '
          'This does not mean the animal has no nutrient requirement.',
        );
      }
      table = buffaloTable;
      stage = '${month}–${month + 1} months';
    }

    final row = table.firstWhere((r) => r[0] == month);
    Widget line(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 10),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );

    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Late-Pregnancy Nutrient Increment',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text('ICAR (2013) • ${species.toLowerCase()} • $stage'),
            const SizedBox(height: 10),
            line('Dry matter (DM)', '${row[1].toStringAsFixed(2)} kg/day'),
            line('TDN', '${row[2].toStringAsFixed(2)} kg/day'),
            line('ME', '${(row[3] * 4.184).toStringAsFixed(2)} MJ/day'),
            line('Metabolizable protein (MP)', '${row[4].toStringAsFixed(0)} g/day'),
            line('Rumen degradable protein (RDP)', '${row[5].toStringAsFixed(1)} g/day'),
            line('Rumen undegradable protein (RUP)', '${row[6].toStringAsFixed(0)} g/day'),
            line('Crude protein (CP)', '${row[7].toStringAsFixed(0)} g/day'),
            const Divider(height: 22),
            const Text(
              'Important: These are pregnancy-related increments, not total '
              'daily requirements. The base maintenance requirement must also '
              'be met. The ICAR table footnote expresses DM against a concentrate '
              'having 75% TDN (2.71 Mcal ME/kg DM). Do not add these figures '
              'directly to a ration without checking the complete diet.',
              style: TextStyle(fontSize: 12, color: Colors.deepOrange),
            ),
            const SizedBox(height: 6),
            const Text(
              'Calcium and phosphorus increments are not included in this card.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pregnancyNotAvailableCard(String message) {
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(message, style: const TextStyle(color: Colors.deepOrange)),
      ),
    );
  }

  Widget dryFeedingGuidanceCard() {
    final bw = double.tryParse(weightController.text.trim());
    if (bw == null) return const SizedBox.shrink();

    Widget note(String text) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(text, style: const TextStyle(fontSize: 12)),
    );

    if (species == 'Cow') {
      if (bw < 250 || bw > 350) {
        return Card(
          margin: const EdgeInsets.only(top: 16),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Dry-cow green-fodder guidance in the selected reference is '
              'available for 250–350 kg body weight only. No extrapolated '
              'quantity is shown outside this range.',
              style: TextStyle(color: Colors.deepOrange),
            ),
          ),
        );
      }
      // PVNRTVU guidance: 25, 30 and 35 kg green grass for 250, 300 and 350 kg.
      final greenFodder = 25.0 + ((bw - 250.0) / 10.0);
      return Card(
        margin: const EdgeInsets.only(top: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Dry-Cow Feeding Guidance',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text('PVNRTVU cattle and buffalo feeding guidance'),
              const SizedBox(height: 10),
              Text(
                'Green fodder / green grass: approximately '
                '${greenFodder.toStringAsFixed(1)} kg/day',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              note(
                'This is a practical green-fodder guideline interpolated '
                'between the source values for 250, 300 and 350 kg cows.',
              ),
              note(
                'For a non-pregnant dry cow, the source says no concentrate '
                'is required. Up to 1 kg/day may be considered if body condition '
                'is poor or fodder quality is inferior.',
              ),
              note(
                'This is a feeding guideline, not a calculated complete ration. '
                'Provide adequate clean water and suitable dry roughage, and '
                'assess body condition regularly.',
              ),
              note(
                'If this dry cow is pregnant, select the Pregnant category '
                'to view the late-gestation nutrient increment separately.',
              ),
            ],
          ),
        ),
      );
    }

    // PVNRTVU buffalo maintenance examples are based on a 450 kg animal.
    // The published adjustment is applied only from 450 to 550 kg here;
    // lower weights would make the straw example negative, so no extrapolation
    // is shown for them.
    if (bw < 450 || bw > 550) {
      return Card(
        margin: const EdgeInsets.only(top: 16),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'The buffalo dry-feeding example is based on 450 kg, with a '
            'published adjustment for each 50 kg above that. This app shows '
            'the example only for 450–550 kg and does not extrapolate outside '
            'that range.',
            style: TextStyle(color: Colors.deepOrange),
          ),
        ),
      );
    }
    final steps = (bw - 450.0) / 50.0;
    final straw = 5.0 + (7.0 * steps);
    final oilCake = 0.7 + (0.055 * steps);
    final berseem = 10.0 + (3.0 * steps);
    final cereal = 28.0 + (2.5 * steps);

    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dry-Buffalo Feeding Guidance',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text('PVNRTVU cattle and buffalo feeding guidance'),
            const SizedBox(height: 10),
            const Text(
              'For a 450 kg dry, non-pregnant buffalo, the source gives '
              'these alternative example combinations:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text('• ${straw.toStringAsFixed(2)} kg straw + '
                '${oilCake.toStringAsFixed(2)} kg groundnut/soybean cake'),
            Text('• ${berseem.toStringAsFixed(1)} kg berseem (about 15% DM)'),
            Text('• ${cereal.toStringAsFixed(1)} kg cereal fodder (about 20% DM)'),
            note(
              'Quantities are adjusted using the source guideline of adding '
              'or subtracting feed for each 50 kg body-weight difference from '
              '450 kg. These are alternative examples, not ingredients to feed '
              'all together.',
            ),
            note(
              'This is a practical feeding guide, not a complete nutrient '
              'calculation. Confirm actual fodder dry matter and quality before '
              'using the quantities.',
            ),
            note(
              'If this dry buffalo is pregnant, select the Pregnant category '
              'to view the late-gestation nutrient increment separately.',
            ),
          ],
        ),
      ),
    );
  }

  Widget growingAnimalGuidanceCard() {
    final bw = double.tryParse(weightController.text.trim());
    final adg = double.tryParse(gainController.text.trim());
    if (bw == null || adg == null) return const SizedBox.shrink();

    if (growingSex == 'Male') {
      // MANAGE/ICAR-NIANP 2021: growing male cattle and buffaloes.
      // Rows: BW kg, ADG kg/day, DM kg/day, TDN kg/day, CP g/day.
      const data = <List<double>>[
        [70,.2,1.6,1.14,287], [70,.3,1.8,1.25,378], [70,.4,1.8,1.36,467],
        [100,.2,2.6,1.46,309], [100,.3,2.7,1.58,395], [100,.4,2.8,1.70,480], [100,.5,3.0,1.83,562], [100,.6,3.1,1.96,641], [100,.7,3.2,2.08,718],
        [200,.3,4.6,2.54,446], [200,.4,5.0,2.70,518], [200,.5,5.2,2.87,588], [200,.6,5.2,3.05,655], [200,.7,5.4,3.22,721], [200,.8,5.6,3.40,783],
        [300,.3,6.3,3.38,512], [300,.4,6.6,3.58,563], [300,.5,6.9,3.79,617], [300,.6,6.9,4.00,675], [300,.7,7.5,4.22,731], [300,.8,7.5,4.44,784], [300,.9,7.8,4.66,836],
        [400,.4,8.8,4.39,639], [400,.5,8.8,4.63,687], [400,.6,9.2,4.88,733], [400,.7,9.2,5.14,779], [400,.8,9.2,5.39,823], [400,.9,9.2,5.65,866], [400,1.0,9.6,5.91,908],
        [500,.4,10.5,5.14,715], [500,.5,10.5,5.42,762], [500,.6,11.0,5.71,808], [500,.7,11.0,6.00,852], [500,.8,11.0,6.29,896], [500,.9,11.0,6.58,938], [500,1.0,11.0,6.88,980],
        [600,.6,13.2,6.49,886], [600,.7,13.2,6.81,931], [600,.8,13.2,7.14,975], [600,.9,13.2,7.47,1018], [600,1.0,13.2,7.80,1059], [600,1.1,13.2,8.14,1100],
      ];

      List<double>? atWeight(double weight) {
        final rows = data.where((r) => r[0] == weight).toList()..sort((a,b) => a[1].compareTo(b[1]));
        if (rows.isEmpty || adg < rows.first[1] || adg > rows.last[1]) return null;
        for (final r in rows) { if ((r[1] - adg).abs() < 0.0001) return r.sublist(2); }
        for (var i=0; i<rows.length-1; i++) {
          final a=rows[i], b=rows[i+1];
          if (adg >= a[1] && adg <= b[1]) {
            final f=(adg-a[1])/(b[1]-a[1]);
            return List<double>.generate(3, (j) => a[j+2] + f*(b[j+2]-a[j+2]));
          }
        }
        return null;
      }

      final weights = data.map((r) => r[0]).toSet().toList()..sort();
      final valid = <MapEntry<double,List<double>>>[];
      for (final w in weights) { final v=atWeight(w); if (v != null) valid.add(MapEntry(w,v)); }
      List<double>? requirement;
      if (valid.isNotEmpty && bw >= valid.first.key && bw <= valid.last.key) {
        for (final e in valid) { if ((e.key-bw).abs()<0.0001) requirement=e.value; }
        if (requirement == null) {
          for (var i=0;i<valid.length-1;i++) {
            final a=valid[i], b=valid[i+1];
            if (bw >= a.key && bw <= b.key) {
              final f=(bw-a.key)/(b.key-a.key);
              requirement=List<double>.generate(3,(j)=>a.value[j]+f*(b.value[j]-a.value[j]));
              break;
            }
          }
        }
      }
      if (requirement == null) {
        return Card(margin: const EdgeInsets.only(top:16), child: const Padding(padding: EdgeInsets.all(16), child: Text('No growing-male reference value is available for this combination of body weight and daily gain. The source table covers 70–600 kg, with growth-rate ranges that vary by body weight. No extrapolation is performed.', style: TextStyle(color: Colors.deepOrange))));
      }
      return Card(margin: const EdgeInsets.only(top:16), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Growing Male Animal: Daily Requirements', style: TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
        const SizedBox(height:6),
        const Text('Source: ICAR-NIANP / MANAGE, 2021 • growing male cattle and buffaloes'),
        const SizedBox(height:10),
        Text('Dry matter: ${requirement[0].toStringAsFixed(2)} kg/day'),
        Text('TDN: ${requirement[1].toStringAsFixed(2)} kg/day'),
        Text('Crude protein: ${(requirement[2]/1000).toStringAsFixed(3)} kg/day'),
        const Divider(),
        const Text('The source table does not provide ME, calcium or phosphorus in this table. These values are not inferred. Interpolation is used only between tabulated body weights and growth rates; no extrapolation is made.', style: TextStyle(fontSize:12,color:Colors.deepOrange)),
      ])));
    }

    if (species == 'Buffalo' && bw >= 100 && bw <= 250) {
      final concentrate = 1.5 + ((bw - 100.0) / 50.0) * 0.5;
      return Card(margin: const EdgeInsets.only(top:16), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Growing Buffalo Heifer: Feeding Guide', style: TextStyle(fontSize:19,fontWeight:FontWeight.bold)),
        const SizedBox(height:6),
        const Text('Source: ICAR-CIRB, Hisar • buffalo heifer guidance'),
        const SizedBox(height:10),
        Text('Concentrate mixture: approximately ${concentrate.toStringAsFixed(2)} kg/day'),
        const Text('Green fodder: about 10 kg/day'),
        const Text('Straw: ad libitum'),
        const Text('Suggested concentrate mixture: 20% CP and 63% TDN; source guidance is associated with approximately 450–500 g daily gain.'),
        const SizedBox(height:8),
        const Text('This is a feeding guide, not a complete nutrient calculation. The source does not give exact ME, Ca and P daily requirements for each weight in this guide. Do not use this as a validated ration without checking actual feed composition.', style: TextStyle(fontSize:12,color:Colors.deepOrange)),
      ])));
    }

    return Card(margin: const EdgeInsets.only(top:16), child: const Padding(padding: EdgeInsets.all(16), child: Text('A validated numeric nutrient table for this female growing animal category is not integrated for the selected species. For cow heifers, or buffalo heifers outside the 100–250 kg range, use the Ration tab with nutrient targets confirmed from a suitable feeding standard or animal nutritionist. The app will not invent DM, CP, energy, Ca or P targets.', style: TextStyle(color:Colors.deepOrange))));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animal Details'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => logoutToLogin(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Select Animal',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  value: species,
                  decoration: const InputDecoration(
                    labelText: 'Species',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Cow', child: Text('Cow')),
                    DropdownMenuItem(value: 'Buffalo', child: Text('Buffalo')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      species = value!;
                      savedAnimal = null;
                    });
                  },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  value: category,
                  decoration: const InputDecoration(
                    labelText: 'Animal Category',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Lactating',
                      child: Text('Lactating'),
                    ),
                    DropdownMenuItem(value: 'Dry', child: Text('Dry')),
                    DropdownMenuItem(
                      value: 'Pregnant',
                      child: Text('Pregnant (non-lactating)'),
                    ),
                    DropdownMenuItem(
                      value: 'Young calf (0–3 months)',
                      child: Text('Young calf (0–3 months)'),
                    ),
                    DropdownMenuItem(
                      value: 'Growing calf / heifer',
                      child: Text('Growing calf / heifer'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      category = value!;
                      savedAnimal = null;
                    });
                  },
                ),

                const SizedBox(height: 20),

                const Text(
                  'Animal Information',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                textField('Animal name / ID (optional)', nameController),

                numberField(
                  'Body weight (kg)',
                  weightController,
                  hint: 'Example: 450',
                ),

                if (category == 'Lactating') ...[
                  numberField('Daily milk production (litres)', milkController),
                  numberField('Milk fat (%)', fatController),
                  numberField('Days in milk', daysInMilkController),

                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Animal is also pregnant'),
                    value: lactatingAnimalAlsoPregnant,
                    onChanged: (value) {
                      setState(() {
                        lactatingAnimalAlsoPregnant = value ?? false;
                      });
                    },
                  ),

                  if (lactatingAnimalAlsoPregnant)
                    numberField(
                      'Pregnancy month (1–9)',
                      pregnancyMonthController,
                    ),
                ],

                if (category == 'Dry') ...[
                  numberField(
                    'Days remaining until calving (optional)',
                    daysToCalvingController,
                    required: false,
                    hint: 'Leave blank if unknown',
                  ),
                ],

                if (category == 'Pregnant') ...[
                  numberField(
                    'Pregnancy month (1–9)',
                    pregnancyMonthController,
                  ),
                ],

                if (category == 'Young calf (0–3 months)') ...[
                  numberField(
                    'Age (days, maximum 90)',
                    calfAgeDaysController,
                    hint: 'Example: 45',
                  ),
                  DropdownButtonFormField<String>(
                    value: calfMilkType,
                    decoration: const InputDecoration(
                      labelText: 'Milk source',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Whole milk',
                        child: Text('Whole milk'),
                      ),
                      DropdownMenuItem(
                        value: 'Milk replacer',
                        child: Text('Milk replacer'),
                      ),
                      DropdownMenuItem(
                        value: 'Both',
                        child: Text('Both'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        calfMilkType = value ?? 'Whole milk';
                        savedAnimal = null;
                      });
                    },
                  ),
                  const SizedBox(height: 14),
                  numberField(
                    'Milk / reconstituted milk replacer (litres/day)',
                    calfMilkController,
                    hint: 'Enter daily liquid volume',
                  ),
                  numberField(
                    'Calf starter intake (kg/day, optional)',
                    calfStarterController,
                    required: false,
                    hint: 'Leave blank if not eating starter yet',
                  ),
                  numberField(
                    'Forage intake (kg/day, optional)',
                    calfForageController,
                    required: false,
                    hint: 'Leave blank if not eating forage',
                  ),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Young calves need a separate feeding calculation. '
                      'Keep clean drinking water available. Starter and forage '
                      'intakes should reflect what the calf actually consumes.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],

                if (category == 'Growing calf / heifer') ...[
                  DropdownButtonFormField<String>(
                    value: growingSex,
                    decoration: const InputDecoration(labelText: 'Sex', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'Female', child: Text('Female / heifer')),
                      DropdownMenuItem(value: 'Male', child: Text('Male calf / bull')),
                    ],
                    onChanged: (value) => setState(() { growingSex = value ?? 'Female'; savedAnimal = null; }),
                  ),
                  const SizedBox(height: 14),
                  numberField('Age (months)', ageController),
                  numberField('Target daily weight gain (kg/day)', gainController, hint: 'Example: 0.5'),
                ],

                const SizedBox(height: 8),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: saveAnimal,
                    icon: const Icon(Icons.save),
                    label: const Text('Save Animal Details'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (savedAnimal != null) ...[
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Saved Animal Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    ...savedAnimal!.entries.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Text('${entry.key}: ${entry.value}'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (sharedAnimalRequirements != null)
              requirementBreakdownCard(),
            if (category == 'Young calf (0–3 months)')
              calfFeedingRecommendationCard(),
            if (category == 'Lactating')
              lactatingRequirementsCard(),
            if (category == 'Lactating' && lactatingAnimalAlsoPregnant)
              pregnancyRequirementsCard(),
            if (category == 'Pregnant')
              pregnancyRequirementsCard(),
            if (category == 'Dry')
              dryFeedingGuidanceCard(),
            if (category == 'Growing calf / heifer')
              growingAnimalGuidanceCard(),
          ],
        ],
      ),
    );
  }
}
