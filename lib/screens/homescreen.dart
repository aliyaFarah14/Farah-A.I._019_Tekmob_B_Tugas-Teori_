import 'package:flutter/material.dart';
import '../models/task.dart';
import 'addtask.dart';
import 'detailtask.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Data disimpan di memory
  final List<Task> _tasks = [
    Task(
      id: '1',
      title: 'Tugas Pemrograman Flutter',
      description:
          'Membuat aplikasi Reminder Tugas menggunakan Flutter. Fitur meliputi tambah tugas, detail tugas, dan pengingat deadline.',
      deadline: DateTime(2024, 5, 25, 23, 59),
      priority: 'Tinggi',
    ),
    Task(
      id: '2',
      title: 'Tugas Arsitektur Enterprise',
      description:
          'Mengindentifikasi CRU, membuat ERD.',
      deadline: DateTime(2024, 5, 20, 23, 59),
      priority: 'Tinggi',
      isDone: true,
    ),
    Task(
      id: '3',
      title: 'Tugas Jaringan Komputer',
      description:
          'Membuat laporan topologi jaringan dan konfigurasi subnetting.',
      deadline: DateTime(2024, 5, 30, 23, 59),
      priority: 'Rendah',
    ),
    Task(
      id: '4',
      title: 'Tugas UI/UX',
      description: 'Membuat desain aplikasi mobile menggunakan Figma.',
      deadline: DateTime(2024, 5, 18, 23, 59),
      priority: 'Sedang',
      isDone: true,
    ),
  ];

  String _activeFilter = 'Semua';

  List<Task> get _filteredTasks {
    if (_activeFilter == 'Belum Selesai') {
      return _tasks.where((t) => !t.isDone).toList();
    } else if (_activeFilter == 'Selesai') {
      return _tasks.where((t) => t.isDone).toList();
    }
    return _tasks;
  }

  // Navigasi ke AddTaskScreen, lalu terima task baru
  void _goToAddTask() async {
    final newTask = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (context) => const AddTaskScreen()),
    );

    if (newTask != null) {
      setState(() => _tasks.add(newTask));
    }
  }

  // Navigasi ke DetailTaskScreen
  void _goToDetailTask(Task task) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => DetailTaskScreen(task: task),
      ),
    );

    if (result != null && result['action'] == 'delete') {
      setState(() => _tasks.removeWhere((t) => t.id == result['id']));
    } else {
      setState(() {}); // refresh jika ada perubahan status
    }
  }

  String _formatDeadline(DateTime deadline) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${deadline.day} ${months[deadline.month]} ${deadline.year} '
        '${deadline.hour.toString().padLeft(2, '0')}:'
        '${deadline.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {},
        ),
        title: const Text(
          'Reminder Tugas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFFFFDDD6)),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Text(
                      'Halo, Mahasiswa!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Jangan lupa selesaikan tugas hari ini',
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Filter Tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: ['Semua', 'Belum Selesai', 'Selesai'].map((label) {
                final isActive = _activeFilter == label;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _activeFilter = label),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isActive
                            ? const Color(0xFFE8735A)
                            : const Color(0xFFFFF0ED),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isActive
                              ? Colors.white
                              : const Color(0xFFE8735A),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),

          // Daftar Tugas
          Expanded(
            child: _filteredTasks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.task_alt,
                            size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text(
                          'Tidak ada tugas',
                          style: TextStyle(
                              color: Colors.grey[500], fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                    itemCount: _filteredTasks.length,
                    itemBuilder: (context, index) {
                      final task = _filteredTasks[index];
                      return _TaskCard(
                        task: task,
                        formattedDeadline: _formatDeadline(task.deadline),
                        onTap: () => _goToDetailTask(task),
                        onToggle: () =>
                            setState(() => task.isDone = !task.isDone),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _goToAddTask,
        backgroundColor: const Color(0xFFE8735A),
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final Task task;
  final String formattedDeadline;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  const _TaskCard({
    required this.task,
    required this.formattedDeadline,
    required this.onTap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              GestureDetector(
                onTap: onToggle,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: task.isDone
                        ? const Color(0xFFE8735A)
                        : Colors.transparent,
                    border: Border.all(
                      color: task.isDone
                          ? const Color(0xFFE8735A)
                          : const Color(0xFFCBD5E1),
                      width: 2,
                    ),
                  ),
                  child: task.isDone
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: task.isDone
                            ? Colors.grey
                            : const Color(0xFF1E293B),
                        decoration:
                            task.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      task.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 12, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 4),
                        Text(
                          formattedDeadline,
                          style: const TextStyle(
                              fontSize: 11, color: Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  color: Color(0xFFCBD5E1), size: 20),
            ],
          ),
        ),
      ),
    );
  }
}