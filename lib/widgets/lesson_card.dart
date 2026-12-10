
import 'package:material_ui/material_ui.dart';

class LessonCard extends StatelessWidget {
  final String lesson;
  final String page;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const LessonCard({
  super.key,
  required this.lesson,
  required this.page,
  required this.onEdit,
  required this.onDelete,
});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFF1EEE5),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    lesson,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF30352E),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Edit lesson',
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Delete lesson',
                ),
              ],
            ),

            if (page.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Page $page',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF77776F),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
