import 'package:flutter/material.dart';

void main() {
  runApp(const ReminderTugasApp());
}

// ─────────────────────────────────────────
// MODEL
// ─────────────────────────────────────────
class Tugas {
  final int id;
  String title;
  String description;
  DateTime deadline;
  String priority; // 'Tinggi' | 'Sedang' | 'Rendah'
  bool completed;

  Tugas({
    required this.id,
    required this.title,
    required this.description,
    required this.deadline,
    required this.priority,
    this.completed = false,
  });
}

// ─────────────────────────────────────────
// HELPERS
// ─────────────────────────────────────────
const Map<String, Color> _priorityColor = {
  'Tinggi': Color(0xFFFF4757),
  'Sedang': Color(0xFFFFA502),
  'Rendah': Color(0xFF2ED573),
};

Color getPriorityColor(String p) =>
    _priorityColor[p] ?? const Color(0xFF2ED573);

String formatDeadline(DateTime dt) {
  const months = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];
  final h = dt.hour.toString().padLeft(2, '0');
  final m = dt.minute.toString().padLeft(2, '0');
  return '${dt.day} ${months[dt.month]} ${dt.year}  $h:$m';
}

bool isOverdue(Tugas t) =>
    !t.completed && t.deadline.isBefore(DateTime.now());

// ─────────────────────────────────────────
// APP ROOT
// ─────────────────────────────────────────
class ReminderTugasApp extends StatelessWidget {
  const ReminderTugasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reminder Tugas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0F0F19),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

// ─────────────────────────────────────────
// 1. HOME SCREEN
// ─────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Tugas> _tasks = [
    Tugas(
      id: 1,
      title: 'Tugas Pemrograman Flutter',
      description:
          'Membuat aplikasi Reminder Tugas menggunakan Flutter. Fitur meliputi tambah tugas, detail tugas, dan pengingat deadline.',
      deadline: DateTime(2024, 5, 25, 23, 59),
      priority: 'Tinggi',
    ),
    Tugas(
      id: 2,
      title: 'Tugas Basis Data',
      description:
          'Membuat ERD dan normalisasi untuk sistem manajemen perpustakaan digital.',
      deadline: DateTime(2024, 5, 20, 23, 59),
      priority: 'Sedang',
      completed: true,
    ),
    Tugas(
      id: 3,
      title: 'Tugas Jaringan Komputer',
      description:
          'Membuat laporan topologi jaringan kampus beserta analisis keamanan.',
      deadline: DateTime(2024, 5, 30, 23, 59),
      priority: 'Rendah',
    ),
    Tugas(
      id: 4,
      title: 'Tugas UI/UX',
      description:
          'Membuat desain aplikasi mobile menggunakan Figma dengan prinsip HCD.',
      deadline: DateTime(2024, 5, 18, 23, 59),
      priority: 'Tinggi',
      completed: true,
    ),
  ];

  String _filter = 'Semua';

  List<Tugas> get _filtered {
    if (_filter == 'Belum') return _tasks.where((t) => !t.completed).toList();
    if (_filter == 'Selesai') return _tasks.where((t) => t.completed).toList();
    return _tasks;
  }

  int get _completedCount => _tasks.where((t) => t.completed).length;
  double get _progress =>
      _tasks.isEmpty ? 0 : _completedCount / _tasks.length;

  void _toggleTask(int id) {
    setState(() {
      final t = _tasks.firstWhere((t) => t.id == id);
      t.completed = !t.completed;
    });
  }

  void _deleteTask(int id) {
    setState(() => _tasks.removeWhere((t) => t.id == id));
  }

  void _showSnack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _goToAdd() async {
    final newTask = await Navigator.push<Tugas>(
      context,
      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
    );
    if (newTask != null) {
      setState(() => _tasks.insert(0, newTask));
      _showSnack('✓ Tugas berhasil ditambahkan!', const Color(0xFF2ED573));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.8, -0.8),
            radius: 1.2,
            colors: [Color(0x266366F1), Color(0xFF0F0F19)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              CustomScrollView(
                slivers: [
                  // ── Header ──
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'SELAMAT DATANG',
                                style: TextStyle(
                                  fontSize: 10,
                                  letterSpacing: 1.5,
                                  color: Colors.white.withOpacity(0.4),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Halo, Mahasiswa! 👋',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: const Color(0xFF6366F1).withOpacity(0.25),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.search_rounded,
                                color: Colors.white70, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Progress Card ──
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF6366F1).withOpacity(0.45),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'PROGRESS TUGAS',
                                      style: TextStyle(
                                        fontSize: 10,
                                        letterSpacing: 1.5,
                                        color: Colors.white.withOpacity(0.7),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '$_completedCount/${_tasks.length} Selesai',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '${(_progress * 100).round()}%',
                                  style: const TextStyle(
                                    fontSize: 36,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: _progress,
                                backgroundColor:
                                    Colors.white.withOpacity(0.2),
                                valueColor:
                                    const AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                minHeight: 7,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // ── Filter Tabs ──
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                      child: Row(
                        children:
                            ['Semua', 'Belum', 'Selesai'].map((f) {
                          final selected = _filter == f;
                          return Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: GestureDetector(
                                onTap: () => setState(() => _filter = f),
                                child: AnimatedContainer(
                                  duration:
                                      const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 10),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? const Color(0xFF6366F1)
                                        : Colors.white.withOpacity(0.07),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: selected
                                        ? [
                                            BoxShadow(
                                              color: const Color(0xFF6366F1)
                                                  .withOpacity(0.4),
                                              blurRadius: 12,
                                            )
                                          ]
                                        : [],
                                  ),
                                  child: Text(
                                    f,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? Colors.white
                                          : Colors.white38,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  // ── Task List ──
                  _filtered.isEmpty
                      ? SliverToBoxAdapter(
                          child: SizedBox(
                            height: 200,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('📭',
                                    style: TextStyle(fontSize: 48)),
                                const SizedBox(height: 12),
                                Text(
                                  'Tidak ada tugas di sini',
                                  style: TextStyle(
                                      color: Colors.white.withOpacity(0.3),
                                      fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, i) {
                              final task = _filtered[i];
                              return Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(24, 6, 24, 6),
                                child: _TaskCard(
                                  task: task,
                                  onTap: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DetailTaskScreen(
                                          task: task,
                                          onToggle: () => setState(
                                              () => _toggleTask(task.id)),
                                          onDelete: () {
                                            _deleteTask(task.id);
                                            _showSnack('🗑 Tugas dihapus',
                                                const Color(0xFFFF4757));
                                          },
                                          onEdit: (updated) {
                                            setState(() {
                                              task.title = updated.title;
                                              task.description =
                                                  updated.description;
                                              task.deadline =
                                                  updated.deadline;
                                              task.priority =
                                                  updated.priority;
                                            });
                                          },
                                        ),
                                      ),
                                    );
                                    setState(() {});
                                  },
                                  onToggle: () => _toggleTask(task.id),
                                ),
                              );
                            },
                            childCount: _filtered.length,
                          ),
                        ),

                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),

              // ── FAB ──
              Positioned(
                bottom: 28,
                right: 24,
                child: GestureDetector(
                  onTap: _goToAdd,
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6366F1).withOpacity(0.6),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.add_rounded,
                        color: Colors.white, size: 28),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// TASK CARD WIDGET
// ─────────────────────────────────────────
class _TaskCard extends StatelessWidget {
  final Tugas task;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  const _TaskCard({
    required this.task,
    required this.onTap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final color = getPriorityColor(task.priority);
    final overdue = isOverdue(task);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: task.completed ? 0.55 : 1.0,
        child: Container(
          padding: const EdgeInsets.fromLTRB(0, 14, 14, 14),
          decoration: BoxDecoration(
            color: task.completed
                ? Colors.white.withOpacity(0.03)
                : Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: task.completed
                  ? Colors.white.withOpacity(0.06)
                  : Colors.white.withOpacity(0.1),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Priority accent line
              Container(
                width: 4,
                height: 70,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(4),
                    bottomRight: Radius.circular(4),
                  ),
                ),
              ),

              // Checkbox
              GestureDetector(
                onTap: onToggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 24,
                  height: 24,
                  margin: const EdgeInsets.only(top: 2, right: 12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: task.completed ? color : Colors.transparent,
                    border: Border.all(
                      color: task.completed ? color : Colors.white30,
                      width: 2,
                    ),
                  ),
                  child: task.completed
                      ? const Icon(Icons.check_rounded,
                          color: Colors.white, size: 14)
                      : null,
                ),
              ),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              decoration: task.completed
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: Colors.white54,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            task.priority,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: color,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.description,
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.4)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 12,
                          color: overdue
                              ? const Color(0xFFFF4757)
                              : Colors.white30,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${overdue ? '⚠ ' : ''}${formatDeadline(task.deadline)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: overdue
                                ? const Color(0xFFFF4757)
                                : Colors.white30,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────
// 2. ADD TASK SCREEN
// ─────────────────────────────────────────
class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  DateTime? _deadline;
  String _priority = '';
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme:
              const ColorScheme.dark(primary: Color(0xFF6366F1)),
        ),
        child: child!,
      ),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 23, minute: 59),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme:
              const ColorScheme.dark(primary: Color(0xFF6366F1)),
        ),
        child: child!,
      ),
    );
    if (time == null) return;

    setState(() {
      _deadline = DateTime(
          date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_deadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('⚠ Deadline wajib diisi!'),
        backgroundColor: const Color(0xFFFF4757),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
      ));
      return;
    }
    if (_priority.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('⚠ Pilih prioritas terlebih dahulu!'),
        backgroundColor: const Color(0xFFFF4757),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
      ));
      return;
    }
    Navigator.pop(
      context,
      Tugas(
        id: DateTime.now().millisecondsSinceEpoch,
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        deadline: _deadline!,
        priority: _priority,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.8, -0.8),
            radius: 1.2,
            colors: [Color(0x196366F1), Color(0xFF0F0F19)],
          ),
        ),
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white70,
                              size: 16),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Tambah Tugas',
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white)),
                          Text('Isi detail tugas baru kamu',
                              style: TextStyle(
                                  fontSize: 12,
                                  color:
                                      Colors.white.withOpacity(0.4))),
                        ],
                      ),
                    ],
                  ),
                ),

                // Form
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('JUDUL TUGAS'),
                        _textField(
                          controller: _titleCtrl,
                          hint: 'Masukkan judul tugas...',
                          validator: (v) =>
                              (v == null || v.trim().isEmpty)
                                  ? '⚠ Judul wajib diisi'
                                  : null,
                        ),
                        const SizedBox(height: 20),
                        _label('DESKRIPSI'),
                        _textField(
                          controller: _descCtrl,
                          hint: 'Deskripsikan tugasmu secara detail...',
                          maxLines: 4,
                        ),
                        const SizedBox(height: 20),
                        _label('DEADLINE'),
                        GestureDetector(
                          onTap: _pickDeadline,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color:
                                      Colors.white.withOpacity(0.12)),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _deadline == null
                                        ? 'Pilih tanggal & waktu...'
                                        : formatDeadline(_deadline!),
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: _deadline == null
                                          ? Colors.white30
                                          : Colors.white,
                                    ),
                                  ),
                                ),
                                Icon(Icons.calendar_month_rounded,
                                    color:
                                        Colors.white.withOpacity(0.4),
                                    size: 18),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _label('PRIORITAS'),
                        Row(
                          children: ['Tinggi', 'Sedang', 'Rendah']
                              .map((p) {
                            final c = getPriorityColor(p);
                            final sel = _priority == p;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 4),
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _priority = p),
                                  child: AnimatedContainer(
                                    duration: const Duration(
                                        milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    decoration: BoxDecoration(
                                      color: sel
                                          ? c.withOpacity(0.15)
                                          : Colors.white
                                              .withOpacity(0.05),
                                      borderRadius:
                                          BorderRadius.circular(12),
                                      border: Border.all(
                                          color: sel
                                              ? c
                                              : Colors.white
                                                  .withOpacity(0.12),
                                          width: 1.5),
                                    ),
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 7,
                                          height: 7,
                                          decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: sel
                                                  ? c
                                                  : Colors.white24),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(p,
                                            style: TextStyle(
                                                fontSize: 12,
                                                fontWeight:
                                                    FontWeight.w700,
                                                color: sel
                                                    ? c
                                                    : Colors.white38)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),

                // Save Button
                Container(
                  padding:
                      const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F0F19).withOpacity(0.95),
                    border: Border(
                        top: BorderSide(
                            color: Colors.white.withOpacity(0.06))),
                  ),
                  child: GestureDetector(
                    onTap: _save,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(0xFF6366F1).withOpacity(0.5),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_rounded,
                              color: Colors.white, size: 18),
                          SizedBox(width: 8),
                          Text('Simpan Tugas',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                        ],
                      ),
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

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: Colors.white.withOpacity(0.5))),
      );

  Widget _textField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
              color: Colors.white.withOpacity(0.25), fontSize: 14),
          filled: true,
          fillColor: Colors.white.withOpacity(0.06),
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  BorderSide(color: Colors.white.withOpacity(0.12))),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  BorderSide(color: Colors.white.withOpacity(0.12))),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                  color: Color(0xFF6366F1), width: 1.5)),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFFFF4757))),
          focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                  color: Color(0xFFFF4757), width: 1.5)),
          errorStyle: const TextStyle(color: Color(0xFFFF4757)),
        ),
      );
}

// ─────────────────────────────────────────
// 3. DETAIL TASK SCREEN
// ─────────────────────────────────────────
class DetailTaskScreen extends StatefulWidget {
  final Tugas task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final void Function(Tugas) onEdit;

  const DetailTaskScreen({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  State<DetailTaskScreen> createState() => _DetailTaskScreenState();
}

class _DetailTaskScreenState extends State<DetailTaskScreen> {
  late Tugas _task;

  @override
  void initState() {
    super.initState();
    _task = widget.task;
  }

  void _handleDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Tugas?',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700)),
        content: Text(
          'Tugas "${_task.title}" akan dihapus secara permanen.',
          style: TextStyle(color: Colors.white.withOpacity(0.6)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal',
                style:
                    TextStyle(color: Colors.white.withOpacity(0.5))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              widget.onDelete();
              Navigator.pop(context);
            },
            child: const Text('Hapus',
                style: TextStyle(
                    color: Color(0xFFFF4757),
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Future<void> _goToEdit() async {
    final updated = await Navigator.push<Tugas>(
      context,
      MaterialPageRoute(builder: (_) => EditTaskScreen(task: _task)),
    );
    if (updated != null) {
      setState(() => _task = updated);
      widget.onEdit(updated);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('✓ Tugas berhasil diperbarui!'),
          backgroundColor: const Color(0xFF6366F1),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = getPriorityColor(_task.priority);
    final overdue = isOverdue(_task);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.8, -0.8),
            radius: 1.2,
            colors: [
              color.withOpacity(0.1),
              const Color(0xFF0F0F19)
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white70,
                            size: 16),
                      ),
                    ),
                    const Spacer(),
                    const Text('Detail Tugas',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    const Spacer(),
                    const SizedBox(width: 38),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: color.withOpacity(0.2)),
                        ),
                        child: Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.15),
                                borderRadius:
                                    BorderRadius.circular(14),
                              ),
                              child: Icon(Icons.description_rounded,
                                  color: color, size: 24),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(_task.title,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white)),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 6,
                                    children: [
                                      _chip(_task.priority, color,
                                          color.withOpacity(0.15)),
                                      _chip(
                                        _task.completed
                                            ? '✓ Selesai'
                                            : overdue
                                                ? '⚠ Terlambat'
                                                : '○ Belum Selesai',
                                        _task.completed
                                            ? const Color(0xFF2ED573)
                                            : overdue
                                                ? const Color(
                                                    0xFFFF4757)
                                                : const Color(
                                                    0xFFFFA502),
                                        (_task.completed
                                                ? const Color(
                                                    0xFF2ED573)
                                                : overdue
                                                    ? const Color(
                                                        0xFFFF4757)
                                                    : const Color(
                                                        0xFFFFA502))
                                            .withOpacity(0.15),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      _infoRow(
                        icon: Icons.calendar_today_rounded,
                        label: 'DEADLINE',
                        value: formatDeadline(_task.deadline),
                        valueColor: overdue && !_task.completed
                            ? const Color(0xFFFF4757)
                            : null,
                      ),
                      _infoRow(
                        icon: Icons.star_rounded,
                        label: 'PRIORITAS',
                        value: _task.priority,
                        valueColor: color,
                      ),
                      if (_task.description.isNotEmpty)
                        _infoRow(
                          icon: Icons.notes_rounded,
                          label: 'DESKRIPSI',
                          value: _task.description,
                        ),

                      // Status Toggle
                      Container(
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          border: Border(
                              bottom: BorderSide(
                                  color: Colors.white
                                      .withOpacity(0.06))),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              margin:
                                  const EdgeInsets.only(right: 14),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.06),
                                borderRadius:
                                    BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                  Icons.check_circle_outline_rounded,
                                  color: Colors.white60,
                                  size: 18),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text('STATUS',
                                      style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.8,
                                          color: Colors.white
                                              .withOpacity(0.4))),
                                  const SizedBox(height: 2),
                                  Text(
                                    _task.completed
                                        ? 'Selesai'
                                        : 'Belum Selesai',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: _task.completed
                                          ? const Color(0xFF2ED573)
                                          : const Color(0xFFFFA502),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                setState(() => _task.completed =
                                    !_task.completed);
                                widget.onToggle();
                              },
                              child: AnimatedContainer(
                                duration:
                                    const Duration(milliseconds: 300),
                                width: 52,
                                height: 30,
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: _task.completed
                                      ? const Color(0xFF2ED573)
                                      : Colors.white.withOpacity(0.15),
                                  borderRadius:
                                      BorderRadius.circular(15),
                                ),
                                child: AnimatedAlign(
                                  duration:
                                      const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                  alignment: _task.completed
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: Container(
                                    width: 24,
                                    height: 24,
                                    decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: _handleDelete,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF4757)
                                      .withOpacity(0.1),
                                  borderRadius:
                                      BorderRadius.circular(14),
                                  border: Border.all(
                                      color: const Color(0xFFFF4757)
                                          .withOpacity(0.4)),
                                ),
                                child: const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.delete_outline_rounded,
                                        color: Color(0xFFFF4757),
                                        size: 18),
                                    SizedBox(width: 6),
                                    Text('Hapus',
                                        style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFFFF4757))),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap: _goToEdit,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF6366F1),
                                        Color(0xFF8B5CF6)
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight),
                                  borderRadius:
                                      BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                        color: const Color(0xFF6366F1)
                                            .withOpacity(0.4),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6))
                                  ],
                                ),
                                child: const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.edit_rounded,
                                        color: Colors.white, size: 18),
                                    SizedBox(width: 6),
                                    Text('Edit Tugas',
                                        style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String text, Color textColor, Color bgColor) =>
      Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(6)),
        child: Text(text,
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: textColor,
                letterSpacing: 0.3)),
      );

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) =>
      Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
            border: Border(
                bottom: BorderSide(
                    color: Colors.white.withOpacity(0.06)))),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              margin: const EdgeInsets.only(right: 14),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: Colors.white60, size: 18),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                          color: Colors.white.withOpacity(0.4))),
                  const SizedBox(height: 3),
                  Text(value,
                      style: TextStyle(
                          fontSize: 14,
                          color: valueColor ?? Colors.white,
                          fontWeight: FontWeight.w500,
                          height: 1.5)),
                ],
              ),
            ),
          ],
        ),
      );
}

// ─────────────────────────────────────────
// 4. EDIT TASK SCREEN
// ─────────────────────────────────────────
class EditTaskScreen extends StatefulWidget {
  final Tugas task;
  const EditTaskScreen({super.key, required this.task});

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  late DateTime _deadline;
  late String _priority;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.task.title);
    _descCtrl = TextEditingController(text: widget.task.description);
    _deadline = widget.task.deadline;
    _priority = widget.task.priority;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme:
              const ColorScheme.dark(primary: Color(0xFF6366F1)),
        ),
        child: child!,
      ),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime:
          TimeOfDay(hour: _deadline.hour, minute: _deadline.minute),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme:
              const ColorScheme.dark(primary: Color(0xFF6366F1)),
        ),
        child: child!,
      ),
    );
    if (time == null) return;
    setState(() => _deadline = DateTime(
        date.year, date.month, date.day, time.hour, time.minute));
  }

  void _save() {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('⚠ Judul wajib diisi!'),
        backgroundColor: const Color(0xFFFF4757),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
      ));
      return;
    }
    Navigator.pop(
      context,
      Tugas(
        id: widget.task.id,
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        deadline: _deadline,
        priority: _priority,
        completed: widget.task.completed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.8, -0.8),
            radius: 1.2,
            colors: [Color(0x196366F1), Color(0xFF0F0F19)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding:
                    const EdgeInsets.fromLTRB(24, 20, 24, 20),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white70,
                            size: 16),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Edit Tugas',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white)),
                        Text('Perbarui detail tugas',
                            style: TextStyle(
                                fontSize: 12,
                                color:
                                    Colors.white.withOpacity(0.4))),
                      ],
                    ),
                  ],
                ),
              ),

              // Form
              Expanded(
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('JUDUL TUGAS'),
                      _field(
                          controller: _titleCtrl,
                          hint: 'Masukkan judul tugas...'),
                      const SizedBox(height: 20),
                      _label('DESKRIPSI'),
                      _field(
                          controller: _descCtrl,
                          hint: 'Deskripsikan tugasmu...',
                          maxLines: 4),
                      const SizedBox(height: 20),
                      _label('DEADLINE'),
                      GestureDetector(
                        onTap: _pickDeadline,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color:
                                    Colors.white.withOpacity(0.12)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                  child: Text(
                                      formatDeadline(_deadline),
                                      style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.white))),
                              Icon(Icons.calendar_month_rounded,
                                  color:
                                      Colors.white.withOpacity(0.4),
                                  size: 18),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _label('PRIORITAS'),
                      Row(
                        children: ['Tinggi', 'Sedang', 'Rendah']
                            .map((p) {
                          final c = getPriorityColor(p);
                          final sel = _priority == p;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4),
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _priority = p),
                                child: AnimatedContainer(
                                  duration: const Duration(
                                      milliseconds: 200),
                                  padding:
                                      const EdgeInsets.symmetric(
                                          vertical: 12),
                                  decoration: BoxDecoration(
                                    color: sel
                                        ? c.withOpacity(0.15)
                                        : Colors.white
                                            .withOpacity(0.05),
                                    borderRadius:
                                        BorderRadius.circular(12),
                                    border: Border.all(
                                        color: sel
                                            ? c
                                            : Colors.white
                                                .withOpacity(0.12),
                                        width: 1.5),
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 7,
                                        height: 7,
                                        decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: sel
                                                ? c
                                                : Colors.white24),
                                      ),
                                      const SizedBox(height: 5),
                                      Text(p,
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontWeight:
                                                  FontWeight.w700,
                                              color: sel
                                                  ? c
                                                  : Colors.white38)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),

              // Save Button
              Container(
                padding:
                    const EdgeInsets.fromLTRB(24, 16, 24, 32),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F0F19).withOpacity(0.95),
                  border: Border(
                      top: BorderSide(
                          color: Colors.white.withOpacity(0.06))),
                ),
                child: GestureDetector(
                  onTap: _save,
                  child: Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [
                            Color(0xFF6366F1),
                            Color(0xFF8B5CF6)
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                            color: const Color(0xFF6366F1)
                                .withOpacity(0.5),
                            blurRadius: 20,
                            offset: const Offset(0, 8))
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_rounded,
                            color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text('Simpan Perubahan',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: Colors.white.withOpacity(0.5))),
      );

  Widget _field({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) =>
      TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
              color: Colors.white.withOpacity(0.25), fontSize: 14),
          filled: true,
          fillColor: Colors.white.withOpacity(0.06),
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  BorderSide(color: Colors.white.withOpacity(0.12))),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  BorderSide(color: Colors.white.withOpacity(0.12))),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                  color: Color(0xFF6366F1), width: 1.5)),
        ),
      );
}
