import 'package:flutter/material.dart';

void main() {
  runApp(const JurusanKuApp());
}

/// Warna & tema utama aplikasi
class AppColors {
  static const Color primary = Color(0xFF4A3AFF);
  static const Color secondary = Color(0xFFFF6B6B);
  static const Color backgroundDark = Color(0xFF020617);
  static const Color cardDark = Color(0xFF111827);
  static const Color accent = Color(0xFF22C55E);
}

class JurusanKuApp extends StatelessWidget {
  const JurusanKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JurusanKu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: AppColors.backgroundDark,
        cardColor: AppColors.cardDark,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.cardDark,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.transparent),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Colors.transparent),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

/// ====================== MODEL & DATABASE SEDERHANA ======================

class Student {
  final String nik;
  final String name;
  final String email;
  final String username;
  final String password;
  bool isVerified;
  bool hasFilledData;

  double? nilaiRataRata;
  double? minatSains; // 1–10
  double? minatSosial; // 1–10
  double? kemampuanMatematika; // 1–10
  String? bakat;
  String? citaCita;
  String? hobi;

  Student({
    required this.nik,
    required this.name,
    required this.email,
    required this.username,
    required this.password,
    this.isVerified = false,
    this.hasFilledData = false,
    this.nilaiRataRata,
    this.minatSains,
    this.minatSosial,
    this.kemampuanMatematika,
    this.bakat,
    this.citaCita,
    this.hobi,
  });
}

class MajorRecommendation {
  final String namaJurusan;
  final double skor;

  MajorRecommendation({
    required this.namaJurusan,
    required this.skor,
  });
}

/// "Database" di memori (bisa diganti Firebase nanti)
class FakeDatabase {
  FakeDatabase._internal();

  static final FakeDatabase instance = FakeDatabase._internal();

  final List<Student> _students = [];
  final String _adminUsername = 'admin';
  final String _adminPassword = 'admin123';

  List<Student> get students => _students;

  bool validateAdmin(String username, String password) {
    return username == _adminUsername && password == _adminPassword;
  }

  Student? registerStudent({
    required String nik,
    required String name,
    required String email,
    required String username,
    required String password,
  }) {
    final existing =
        _students.where((s) => s.nik == nik || s.username == username);
    if (existing.isNotEmpty) return null;

    final s = Student(
      nik: nik,
      name: name,
      email: email,
      username: username,
      password: password,
    );
    _students.add(s);
    return s;
  }

  Student? loginStudent(String username, String password) {
    try {
      return _students.firstWhere(
        (s) => s.username == username && s.password == password,
      );
    } catch (_) {
      return null;
    }
  }

  List<Student> get unverifiedStudents =>
      _students.where((s) => !s.isVerified).toList();

  List<Student> get verifiedStudents =>
      _students.where((s) => s.isVerified).toList();

  void verifyStudent(Student s, bool approve) {
    if (approve) {
      s.isVerified = true;
    } else {
      _students.remove(s);
    }
  }

  void deleteStudent(Student s) {
    _students.remove(s);
  }

  void updateStudentData(Student oldData, Student updated) {
    final idx = _students.indexOf(oldData);
    if (idx != -1) _students[idx] = updated;
  }

  /// Contoh perhitungan SAW sederhana
  List<MajorRecommendation> calculateRecommendations(Student s) {
    if (s.nilaiRataRata == null ||
        s.minatSains == null ||
        s.minatSosial == null ||
        s.kemampuanMatematika == null) {
      return [];
    }

    final nilai = s.nilaiRataRata!;
    final sa = s.minatSains!;
    final so = s.minatSosial!;
    final mt = s.kemampuanMatematika!;

    final nNilai = (nilai / 100.0) * 10;
    final nSains = sa;
    final nSosial = so;
    final nMtk = mt;

    const wNilai = 0.35;
    const wSains = 0.30;
    const wSosial = 0.15;
    const wMtk = 0.20;

    double score(double bNilai, double bSains, double bSosial, double bMtk) {
      return (nNilai * wNilai * bNilai) +
          (nSains * wSains * bSains) +
          (nSosial * wSosial * bSosial) +
          (nMtk * wMtk * bMtk);
    }

    final list = <MajorRecommendation>[
      MajorRecommendation(
        namaJurusan: 'Teknik Informatika',
        skor: score(1.0, 1.0, 0.4, 1.0),
      ),
      MajorRecommendation(
        namaJurusan: 'Sistem Informasi',
        skor: score(1.0, 0.8, 0.7, 0.8),
      ),
      MajorRecommendation(
        namaJurusan: 'Manajemen',
        skor: score(0.9, 0.4, 1.0, 0.6),
      ),
      MajorRecommendation(
        namaJurusan: 'Akuntansi',
        skor: score(0.9, 0.3, 0.9, 0.7),
      ),
    ];

    list.sort((a, b) => b.skor.compareTo(a.skor));
    return list;
  }
}

/// ====================== SPLASH SCREEN AESTHETIC ======================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _logoScale;
  late Animation<double> _contentOpacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();

    _logoScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
    );

    _contentOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
    );

    Future.delayed(const Duration(milliseconds: 1900), () {
      if (!mounted) return;
      Navigator.of(context)
          .pushReplacement(_fadeRoute(const RoleSelectionScreen()));
    });
  }

  PageRouteBuilder _fadeRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, animation, __) => FadeTransition(
        opacity: animation,
        child: page,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF020617), Color(0xFF111827)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: -120,
                  left: -40,
                  child: _BlurCircle(
                    size: 260,
                    color: AppColors.primary.withOpacity(0.35),
                  ),
                ),
                Positioned(
                  bottom: -120,
                  right: -40,
                  child: _BlurCircle(
                    size: 260,
                    color: AppColors.secondary.withOpacity(0.35),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ScaleTransition(
                        scale: _logoScale,
                        child: Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [AppColors.primary, AppColors.secondary],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.55),
                                blurRadius: 40,
                                spreadRadius: 4,
                              )
                            ],
                          ),
                          child: const Icon(
                            Icons.school_rounded,
                            size: 72,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      FadeTransition(
                        opacity: _contentOpacity,
                        child: Column(
                          children: [
                            const Text(
                              'JurusanKu',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Bantu kamu menemukan\njurusan kuliah yang paling cocok.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.72),
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                color: Colors.white.withOpacity(0.04),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.1),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.accent,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Smart Assessment • SAW Method',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BlurCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _BlurCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: 80,
            spreadRadius: 10,
          )
        ],
      ),
    );
  }
}

/// ====================== HALAMAN PILIH PERAN ======================

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  PageRouteBuilder _fadeRoute(Widget page) {
    return PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (_, animation, __) => FadeTransition(
        opacity: animation,
        child: page,
      ),
    );
  }

  void _navigate(BuildContext context, Widget page) {
    Navigator.of(context).push(_fadeRoute(page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF020617), Color(0xFF020617)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: Colors.white.withOpacity(0.04),
                      ),
                      child: const Icon(Icons.school_rounded, size: 24),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'JurusanKu',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Pilih cara masuk',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Login sebagai siswa untuk mendapat rekomendasi,\natau sebagai admin untuk memverifikasi data.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      label: const Text('Rekomendasi jurusan'),
                      avatar: const Icon(Icons.auto_awesome, size: 16),
                      backgroundColor: Colors.white.withOpacity(0.06),
                    ),
                    Chip(
                      label: const Text('Metode SAW'),
                      avatar: const Icon(Icons.functions, size: 16),
                      backgroundColor: Colors.white.withOpacity(0.06),
                    ),
                    Chip(
                      label: const Text('Data siswa terkelola'),
                      avatar: const Icon(Icons.shield, size: 16),
                      backgroundColor: Colors.white.withOpacity(0.06),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                _RoleCard(
                  title: 'Masuk sebagai Siswa',
                  description:
                      'Isi data akademik & minat, lalu dapatkan rekomendasi jurusan yang sesuai.',
                  icon: Icons.person_rounded,
                  gradientColors: const [
                    AppColors.primary,
                    AppColors.secondary
                  ],
                  onTap: () => _navigate(
                    context,
                    const StudentLoginScreen(),
                  ),
                  actionText: 'Login Siswa',
                  tag: 'Untuk pelajar',
                ),
                const SizedBox(height: 18),
                _RoleCard(
                  title: 'Masuk sebagai Admin',
                  description:
                      'Verifikasi akun siswa, kelola data, dan pantau hasil rekomendasi.',
                  icon: Icons.admin_panel_settings_rounded,
                  gradientColors: const [
                    AppColors.secondary,
                    AppColors.accent
                  ],
                  onTap: () => _navigate(
                    context,
                    const AdminLoginScreen(),
                  ),
                  actionText: 'Login Admin',
                  tag: 'Guru BK / Operator',
                ),
                const Spacer(),
                Align(
                  alignment: Alignment.center,
                  child: TextButton(
                    onPressed: () => _navigate(
                      context,
                      const StudentRegisterScreen(),
                    ),
                    child: const Text(
                      'Belum punya akun? Daftar sebagai siswa',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final List<Color> gradientColors;
  final VoidCallback onTap;
  final String actionText;
  final String tag;

  const _RoleCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.gradientColors,
    required this.onTap,
    required this.actionText,
    required this.tag,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: LinearGradient(
            colors: [
              gradientColors.first.withOpacity(0.12),
              gradientColors.last.withOpacity(0.04),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: Colors.white.withOpacity(0.08),
          ),
          boxShadow: [
            BoxShadow(
              color: gradientColors.first.withOpacity(0.35),
              blurRadius: 26,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 20, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: Colors.white.withOpacity(0.08),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        actionText,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                      ),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

/// ====================== AUTH SISWA ======================

class StudentLoginScreen extends StatefulWidget {
  const StudentLoginScreen({super.key});

  @override
  State<StudentLoginScreen> createState() => _StudentLoginScreenState();
}

class _StudentLoginScreenState extends State<StudentLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameC = TextEditingController();
  final _passwordC = TextEditingController();
  bool _isLoading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _usernameC.dispose();
    _passwordC.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final db = FakeDatabase.instance;
    final student = db.loginStudent(
      _usernameC.text.trim(),
      _passwordC.text.trim(),
    );

    Future.delayed(const Duration(milliseconds: 500), () {
      setState(() => _isLoading = false);
      if (student == null) {
        _showSnackBar('Username atau password salah.');
        return;
      }
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (_, animation, __) => FadeTransition(
            opacity: animation,
            child: StudentDashboardScreen(student: student),
          ),
        ),
      );
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login Siswa'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 16),
            const _AuthHeader(
              title: 'Halo, Siswa 👋',
              subtitle:
                  'Masuk untuk mulai mengisi data dan melihat rekomendasi jurusan.',
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _usernameC,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordC,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () =>
                            setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _login,
                      child: _isLoading
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Masuk'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        PageRouteBuilder(
                          transitionDuration:
                              const Duration(milliseconds: 450),
                          pageBuilder: (_, animation, __) => FadeTransition(
                            opacity: animation,
                            child: const StudentRegisterScreen(),
                          ),
                        ),
                      );
                    },
                    child: const Text('Belum punya akun? Daftar di sini'),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _AuthHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}

class StudentRegisterScreen extends StatefulWidget {
  const StudentRegisterScreen({super.key});

  @override
  State<StudentRegisterScreen> createState() => _StudentRegisterScreenState();
}

class _StudentRegisterScreenState extends State<StudentRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nikC = TextEditingController();
  final _nameC = TextEditingController();
  final _emailC = TextEditingController();
  final _usernameC = TextEditingController();
  final _passwordC = TextEditingController();
  bool _isLoading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _nikC.dispose();
    _nameC.dispose();
    _emailC.dispose();
    _usernameC.dispose();
    _passwordC.dispose();
    super.dispose();
  }

  void _register() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final db = FakeDatabase.instance;
    final s = db.registerStudent(
      nik: _nikC.text.trim(),
      name: _nameC.text.trim(),
      email: _emailC.text.trim(),
      username: _usernameC.text.trim(),
      password: _passwordC.text.trim(),
    );

    Future.delayed(const Duration(milliseconds: 600), () {
      setState(() => _isLoading = false);
      if (s == null) {
        _showSnackBar('NIK atau Username sudah digunakan.');
        return;
      }
      _showSnackBar(
        'Registrasi berhasil. Tunggu verifikasi admin sebelum login.',
      );
      Navigator.of(context).pop();
    });
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(msg),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrasi Siswa'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const _AuthHeader(
              title: 'Daftar Akun Siswa',
              subtitle: 'Isi data dengan benar sesuai identitas Anda.',
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nikC,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'NIK',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameC,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailC,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _usernameC,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      prefixIcon: Icon(Icons.account_circle_outlined),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordC,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () =>
                            setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) => v == null || v.length < 4
                        ? 'Minimal 4 karakter'
                        : null,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _register,
                      child: _isLoading
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Daftar'),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

/// ====================== AUTH ADMIN ======================

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameC = TextEditingController(text: 'admin');
  final _passwordC = TextEditingController(text: 'admin123');
  bool _isLoading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _usernameC.dispose();
    _passwordC.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final db = FakeDatabase.instance;
    final isValid = db.validateAdmin(
      _usernameC.text.trim(),
      _passwordC.text.trim(),
    );

    Future.delayed(const Duration(milliseconds: 600), () {
      setState(() => _isLoading = false);
      if (!isValid) {
        _showSnackBar('Username atau password admin salah.');
        return;
      }
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (_, animation, __) => FadeTransition(
            opacity: animation,
            child: const AdminDashboardScreen(),
          ),
        ),
      );
    });
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(msg),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login Admin'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const _AuthHeader(
              title: 'Panel Admin JurusanKu',
              subtitle:
                  'Masuk sebagai Guru BK / Operator untuk mengelola data siswa.',
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _usernameC,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      prefixIcon: Icon(Icons.admin_panel_settings_outlined),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordC,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () =>
                            setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Wajib diisi' : null,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _login,
                      child: _isLoading
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Masuk sebagai Admin'),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

/// ====================== DASHBOARD SISWA ======================

class StudentDashboardScreen extends StatefulWidget {
  final Student student;

  const StudentDashboardScreen({super.key, required this.student});

  @override
  State<StudentDashboardScreen> createState() =>
      _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends State<StudentDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final s = widget.student;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Siswa'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const RoleSelectionScreen(),
                ),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StudentHeaderCard(student: s),
            const SizedBox(height: 24),
            if (!s.isVerified)
              const _StatusChip(
                icon: Icons.hourglass_empty_rounded,
                label:
                    'Akun Anda masih menunggu verifikasi admin. Anda belum dapat mengisi data.',
                color: Colors.orangeAccent,
              )
            else if (!s.hasFilledData)
              const _StatusChip(
                icon: Icons.edit_document,
                label:
                    'Akun sudah terverifikasi. Silakan isi data akademik & minat Anda.',
                color: AppColors.accent,
              )
            else
              const _StatusChip(
                icon: Icons.check_circle_outline_rounded,
                label:
                    'Data sudah diisi. Anda dapat melihat hasil rekomendasi.',
                color: AppColors.accent,
              ),
            const SizedBox(height: 24),
            if (s.isVerified && !s.hasFilledData)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.edit_note_rounded),
                  label: const Text('Isi Data Akademik & Minat'),
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => StudentFormScreen(student: s),
                      ),
                    );
                    setState(() {});
                  },
                ),
              ),
            if (s.hasFilledData)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan Data Anda',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SummaryTile(
                    title: 'Nilai Rata-rata',
                    value: s.nilaiRataRata?.toStringAsFixed(2) ?? '-',
                    icon: Icons.grade_rounded,
                  ),
                  _SummaryTile(
                    title: 'Minat Sains',
                    value: '${s.minatSains?.toStringAsFixed(1) ?? '-'} / 10',
                    icon: Icons.science_rounded,
                  ),
                  _SummaryTile(
                    title: 'Minat Sosial',
                    value: '${s.minatSosial?.toStringAsFixed(1) ?? '-'} / 10',
                    icon: Icons.group_rounded,
                  ),
                  _SummaryTile(
                    title: 'Kemampuan Matematika',
                    value:
                        '${s.kemampuanMatematika?.toStringAsFixed(1) ?? '-'} / 10',
                    icon: Icons.calculate_rounded,
                  ),
                  if (s.citaCita != null && s.citaCita!.isNotEmpty)
                    _SummaryTile(
                      title: 'Cita-cita',
                      value: s.citaCita!,
                      icon: Icons.flag_rounded,
                    ),
                  if (s.bakat != null && s.bakat!.isNotEmpty)
                    _SummaryTile(
                      title: 'Bakat',
                      value: s.bakat!,
                      icon: Icons.star_rounded,
                    ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: const Text('Lihat Rekomendasi Jurusan'),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                RecommendationScreen(student: s),
                          ),
                        );
                      },
                    ),
                  )
                ],
              )
          ],
        ),
      ),
    );
  }
}

class _StudentHeaderCard extends StatelessWidget {
  final Student student;

  const _StudentHeaderCard({required this.student});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.primary,
            blurRadius: 22,
            offset: Offset(0, 14),
          )
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.person_rounded,
              size: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'NIK: ${student.nik}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  student.email,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatusChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: color.withOpacity(0.06),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: color),
            ),
          )
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _SummaryTile({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(icon),
        ),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }
}

/// ====================== FORM SISWA ======================

class StudentFormScreen extends StatefulWidget {
  final Student student;

  const StudentFormScreen({super.key, required this.student});

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nilaiC = TextEditingController();
  final _minatSainsC = TextEditingController();
  final _minatSosialC = TextEditingController();
  final _mtkC = TextEditingController();
  final _bakatC = TextEditingController();
  final _citaCitaC = TextEditingController();
  final _hobiC = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    if (s.hasFilledData) {
      _nilaiC.text = (s.nilaiRataRata ?? '').toString();
      _minatSainsC.text = (s.minatSains ?? '').toString();
      _minatSosialC.text = (s.minatSosial ?? '').toString();
      _mtkC.text = (s.kemampuanMatematika ?? '').toString();
      _bakatC.text = s.bakat ?? '';
      _citaCitaC.text = s.citaCita ?? '';
      _hobiC.text = s.hobi ?? '';
    }
  }

  @override
  void dispose() {
    _nilaiC.dispose();
    _minatSainsC.dispose();
    _minatSosialC.dispose();
    _mtkC.dispose();
    _bakatC.dispose();
    _citaCitaC.dispose();
    _hobiC.dispose();
    super.dispose();
  }

  String? _validateScale(String? v) {
    if (v == null || v.isEmpty) return 'Wajib diisi';
    final value = double.tryParse(v);
    if (value == null) return 'Harus berupa angka';
    if (value < 1 || value > 10) return 'Isi antara 1–10';
    return null;
  }

  String? _validateNilai(String? v) {
    if (v == null || v.isEmpty) return 'Wajib diisi';
    final value = double.tryParse(v);
    if (value == null) return 'Harus berupa angka';
    if (value < 0 || value > 100) return 'Isi antara 0–100';
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (widget.student.hasFilledData) {
      _showSnackBar(
        'Anda sudah pernah mengisi data. Data hanya dapat diisi satu kali.',
      );
      return;
    }

    setState(() => _isSaving = true);

    final updated = Student(
      nik: widget.student.nik,
      name: widget.student.name,
      email: widget.student.email,
      username: widget.student.username,
      password: widget.student.password,
      isVerified: widget.student.isVerified,
      hasFilledData: true,
      nilaiRataRata: double.parse(_nilaiC.text.trim()),
      minatSains: double.parse(_minatSainsC.text.trim()),
      minatSosial: double.parse(_minatSosialC.text.trim()),
      kemampuanMatematika: double.parse(_mtkC.text.trim()),
      bakat: _bakatC.text.trim(),
      citaCita: _citaCitaC.text.trim(),
      hobi: _hobiC.text.trim(),
    );

    FakeDatabase.instance.updateStudentData(widget.student, updated);

    Future.delayed(const Duration(milliseconds: 700), () {
      setState(() => _isSaving = false);
      _showSnackBar('Data berhasil disimpan. Terima kasih.');
      Navigator.of(context).pop();
    });
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(msg),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Akademik & Minat'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Isi data berikut dengan jujur agar rekomendasi jurusan lebih sesuai.',
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 18),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nilaiC,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nilai rata-rata rapor (%)',
                      prefixIcon: Icon(Icons.grade_outlined),
                    ),
                    validator: _validateNilai,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _minatSainsC,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Minat bidang sains (1–10)',
                      prefixIcon: Icon(Icons.science_outlined),
                    ),
                    validator: _validateScale,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _minatSosialC,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Minat bidang sosial (1–10)',
                      prefixIcon: Icon(Icons.group_outlined),
                    ),
                    validator: _validateScale,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _mtkC,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Kemampuan matematika (1–10)',
                      prefixIcon: Icon(Icons.calculate_outlined),
                    ),
                    validator: _validateScale,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _bakatC,
                    decoration: const InputDecoration(
                      labelText: 'Bakat utama (mis. desain, menulis)',
                      prefixIcon: Icon(Icons.star_border_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _citaCitaC,
                    decoration: const InputDecoration(
                      labelText: 'Cita-cita (mis. programmer, akuntan)',
                      prefixIcon: Icon(Icons.flag_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _hobiC,
                    decoration: const InputDecoration(
                      labelText: 'Hobi',
                      prefixIcon: Icon(Icons.favorite_border_rounded),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.save_rounded),
                      label: _isSaving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Simpan Sekali Saja'),
                      onPressed: _isSaving ? null : _save,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Catatan: Data hanya dapat diisi satu kali untuk menjaga kejujuran dan objektivitas.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.6),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

/// ====================== HASIL REKOMENDASI ======================

class RecommendationScreen extends StatelessWidget {
  final Student student;

  const RecommendationScreen({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    final db = FakeDatabase.instance;
    final recs = db.calculateRecommendations(student);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Rekomendasi Jurusan'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: recs.isEmpty
            ? const Center(
                child: Text(
                  'Data akademik dan minat belum lengkap.\nSilakan kembali dan lengkapi terlebih dahulu.',
                  textAlign: TextAlign.center,
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rekomendasi untuk ${student.name}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Berikut urutan jurusan yang paling sesuai berdasarkan metode SAW sederhana.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView.separated(
                      itemCount: recs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final r = recs[index];
                        final isTop = index == 0;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOut,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: isTop
                                ? const LinearGradient(
                                    colors: [
                                      AppColors.primary,
                                      AppColors.secondary
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: isTop ? null : AppColors.cardDark,
                            border: Border.all(
                              color: isTop
                                  ? Colors.transparent
                                  : Colors.white.withOpacity(0.1),
                            ),
                            boxShadow: isTop
                                ? [
                                    BoxShadow(
                                      color:
                                          AppColors.primary.withOpacity(0.4),
                                      blurRadius: 18,
                                      offset: const Offset(0, 10),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: Colors.black.withOpacity(0.2),
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      r.namaJurusan,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Skor kecocokan: ${r.skor.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.8),
                                      ),
                                    ),
                                    if (isTop) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        'Ini adalah rekomendasi utama untuk Anda. Pertimbangkan jurusan ini secara serius.',
                                        style: TextStyle(
                                          color:
                                              Colors.white.withOpacity(0.9),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (isTop)
                                const Icon(
                                  Icons.emoji_events_rounded,
                                  color: Colors.amber,
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  )
                ],
              ),
      ),
    );
  }
}

/// ====================== DASHBOARD ADMIN ======================

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const AdminVerifyPage(),
      const AdminStudentListPage(),
      const AdminResultPage(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Admin JurusanKu'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const RoleSelectionScreen(),
                ),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          )
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: pages[_currentIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.verified_user_outlined),
            selectedIcon: Icon(Icons.verified_user),
            label: 'Verifikasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Data Siswa',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Hasil',
          ),
        ],
      ),
    );
  }
}

class AdminVerifyPage extends StatefulWidget {
  const AdminVerifyPage({super.key});

  @override
  State<AdminVerifyPage> createState() => _AdminVerifyPageState();
}

class _AdminVerifyPageState extends State<AdminVerifyPage> {
  @override
  Widget build(BuildContext context) {
    final unverified = FakeDatabase.instance.unverifiedStudents;
    if (unverified.isEmpty) {
      return const Center(
        child: Text('Tidak ada siswa yang menunggu verifikasi.'),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: unverified.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final s = unverified[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(s.name),
            subtitle: Text('NIK: ${s.nik}\n${s.email}'),
            isThreeLine: true,
            trailing: Wrap(
              spacing: 4,
              children: [
                IconButton(
                  icon: const Icon(Icons.clear_rounded, color: Colors.red),
                  tooltip: 'Tolak',
                  onPressed: () {
                    FakeDatabase.instance.verifyStudent(s, false);
                    setState(() {});
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.check_circle_rounded,
                      color: AppColors.accent),
                  tooltip: 'Setujui',
                  onPressed: () {
                    FakeDatabase.instance.verifyStudent(s, true);
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class AdminStudentListPage extends StatefulWidget {
  const AdminStudentListPage({super.key});

  @override
  State<AdminStudentListPage> createState() => _AdminStudentListPageState();
}

class _AdminStudentListPageState extends State<AdminStudentListPage> {
  @override
  Widget build(BuildContext context) {
    final students = FakeDatabase.instance.students;
    if (students.isEmpty) {
      return const Center(
        child: Text('Belum ada data siswa.'),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: students.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final s = students[index];
        return Card(
          child: ListTile(
            leading: Icon(
              Icons.person,
              color: s.isVerified ? AppColors.accent : Colors.orange,
            ),
            title: Text(s.name),
            subtitle: Text(
              'NIK: ${s.nik}\nStatus: ${s.isVerified ? 'Terverifikasi' : 'Belum verifikasi'}',
            ),
            isThreeLine: true,
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () {
                FakeDatabase.instance.deleteStudent(s);
                setState(() {});
              },
            ),
          ),
        );
      },
    );
  }
}

class AdminResultPage extends StatefulWidget {
  const AdminResultPage({super.key});

  @override
  State<AdminResultPage> createState() => _AdminResultPageState();
}

class _AdminResultPageState extends State<AdminResultPage> {
  @override
  Widget build(BuildContext context) {
    final students = FakeDatabase.instance.verifiedStudents;
    if (students.isEmpty) {
      return const Center(
        child: Text('Belum ada siswa terverifikasi.'),
      );
    }

 return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: students.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final s = students[index];
        final recs = FakeDatabase.instance.calculateRecommendations(s);
        final top = recs.isNotEmpty ? recs.first : null;
        return Card(
          child: ListTile(
            leading: const Icon(Icons.school_outlined),
            title: Text(s.name),
            subtitle: Text(
              s.hasFilledData
                  ? (top != null
                      ? 'Rekomendasi utama: ${top.namaJurusan}\nSkor: ${top.skor.toStringAsFixed(2)}'
                      : 'Data belum lengkap.')
                  : 'Belum mengisi data.',
            ),
          ),
        );    
      },
    );
  }
}
