
import 'package:material_ui/material_ui.dart';

class LessonCard extends StatelessWidget {
  final String lesson;
  final String page;
  final String? heading;
  final VoidCallback onEdit;
  final VoidCallback onTap;
  final VoidCallback onDelete;

const LessonCard({
  super.key,
  required this.lesson,
  required this.page,
  this.heading,
  required this.onTap,
  required this.onEdit,
  required this.onDelete,
});


String get displayHeading {
  if (heading != null && heading!.trim().isNotEmpty) {
    return heading!.trim();
  }

  final words = lesson.trim().split(RegExp(r'\s+'));

  if (words.length <= 20) {
    return words.join(' ');
  }

  return '${words.take(20).join(' ')}...';
}


  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFFF5F1E8),
      elevation: 2,
      shadowColor: const Color(0xFF30352E).withValues(alpha: 0.08),
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      displayHeading,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: Color(0xFF30352E),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 20,
                  ),
                  color: const Color(0xFF77776F),
                  tooltip: 'Edit lesson',
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 20,
                  ),
                  color: const Color(0xFF9A7770),
                  tooltip: 'Delete lesson',
                ),
              ],
            ),

            if (page.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'PAGE $page',
                style: const TextStyle(
                  fontSize: 11,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF858478),
                ),
              ),
            ],
          ],
        ),
      ),
      ),
    );
  }
}