import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../widgets/task_card.dart';
import '../widgets/add_task_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().fetchTasks();
    });
  }

  Future<void> _openAddDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const AddTaskDialog(),
    );
    if (result != null && mounted) {
      context.read<TaskProvider>().addTask(
            result['title'] as String,
            result['priority'] as Priority,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF13131F),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddDialog,
        backgroundColor: const Color(0xFF7C7CDB),
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Добавить задачу',
          style: GoogleFonts.manrope(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<TaskProvider>(builder: (_, provider, __) {
      final total = provider.tasks.length;
      final done = provider.tasks.where((t) => t.completed).length;

      return Container(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C7CDB).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.check_circle_outline_rounded,
                    color: Color(0xFF7C7CDB),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Taskly',
                  style: GoogleFonts.manrope(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFE2E2F0),
                  ),
                ),
              ],
            ),
            if (provider.state == LoadingState.success) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  _statChip('Всего', total.toString(), const Color(0xFF7C7CDB)),
                  const SizedBox(width: 8),
                  _statChip('Выполнено', done.toString(), const Color(0xFF34D399)),
                  const SizedBox(width: 8),
                  _statChip('Осталось', (total - done).toString(), const Color(0xFFFBBF24)),
                ],
              ),
            ],
          ],
        ),
      );
    });
  }

  Widget _statChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Text(
            value,
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return Consumer<TaskProvider>(
      builder: (_, provider, __) {
        switch (provider.state) {
          case LoadingState.loading:
          case LoadingState.idle:
            return _buildLoader();
          case LoadingState.error:
            return _buildError(provider);
          case LoadingState.success:
            return _buildList(provider);
        }
      },
    );
  }

  Widget _buildLoader() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            color: Color(0xFF7C7CDB),
            strokeWidth: 3,
          ),
          const SizedBox(height: 16),
          Text(
            'Загружаем задачи...',
            style: GoogleFonts.manrope(
              color: const Color(0xFF6B6B8A),
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(TaskProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFF87171).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                color: Color(0xFFF87171),
                size: 36,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Ошибка загрузки',
              style: GoogleFonts.manrope(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFE2E2F0),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 14,
                color: const Color(0xFF6B6B8A),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: provider.fetchTasks,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C7CDB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(
                'Попробовать снова',
                style: GoogleFonts.manrope(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(TaskProvider provider) {
    if (provider.tasks.isEmpty) {
      return Center(
        child: Text(
          'Задач нет. Добавьте первую!',
          style: GoogleFonts.manrope(
            color: const Color(0xFF6B6B8A),
            fontSize: 16,
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 100),
      itemCount: provider.tasks.length,
      itemBuilder: (_, i) {
        final task = provider.tasks[i];
        return TaskCard(
          key: ValueKey(task.id),
          task: task,
          onToggle: () => provider.toggleTask(task.id),
          onDelete: () => provider.removeTask(task.id),
        );
      },
    );
  }
}
