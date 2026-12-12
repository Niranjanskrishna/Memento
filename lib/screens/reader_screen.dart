
import 'package:material_ui/material_ui.dart';


class ReaderScreen extends StatefulWidget {
  final String heading;
  final String lesson;
  final String page;

  const ReaderScreen({
    super.key,
    required this.heading,
    required this.lesson,
    required this.page,
  });

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  int currentPage = 0;

  List<String> splitIntoPages(
  String text,
  double maxWidth,
  double maxHeight,
) {
  final List<String> pages = [];
  int start = 0;

  const textStyle = TextStyle(
    fontSize: 19,
    height: 1.8,
    color: Color(0xFF30352E),
  );

  while (start < text.length) {
    int low = start + 1;
    int high = text.length;
    int bestEnd = start;

    while (low <= high) {
      final mid = (low + high) ~/ 2;

      final painter = TextPainter(
        text: TextSpan(
          text: text.substring(start, mid),
          style: textStyle,
        ),
        textDirection: TextDirection.ltr,
      );

      painter.layout(maxWidth: maxWidth);

      if (painter.height <= maxHeight) {
        bestEnd = mid;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }

    if (bestEnd == start) {
      bestEnd = start + 1;
    }

    if (bestEnd < text.length) {
      final breakPoint = text.lastIndexOf(
        RegExp(r'\s'),
        bestEnd - 1,
      );

      if (breakPoint > start) {
        bestEnd = breakPoint + 1;
      }
    }

    pages.add(text.substring(start, bestEnd));
    start = bestEnd;
  }

  return pages;
}

  String get displayHeading {
  if (widget.heading.trim().isNotEmpty) {
    return widget.heading.trim();
  }

  final words = widget.lesson.trim().split(RegExp(r'\s+'));

  if (words.length <= 20) {
    return words.join(' ');
  }

  return '${words.take(20).join(' ')}...';
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF8F3),
        elevation: 0,
        title: Text(
          displayHeading,
          style: const TextStyle(
            color: Color(0xFF30352E),
            fontSize: 18,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 28,
          vertical: 24,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final availableHeight = constraints.maxHeight;
            final availableWidth = constraints.maxWidth;
            final readingHeight = availableHeight - 40;
            
            final pages = splitIntoPages(
              widget.lesson,
              availableWidth,
              readingHeight,
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Expanded(
              child: PageView.builder(
                itemCount: pages.length,
                onPageChanged: (index) {
                  setState(() {
                    currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  return Text(
                    pages[index],
                    style: const TextStyle(
                      fontSize: 19,
                      height: 1.8,
                      color: Color(0xFF30352E),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                '${currentPage + 1} / ${pages.length}',
                style: const TextStyle(
                  fontSize: 12,
                  letterSpacing: 1,
                  color: Color(0xFF858478),
                ),
              ),
            ),
            if (widget.page.isNotEmpty)
              Text(
                'BOOK PAGE ${widget.page}',
                style: const TextStyle(
                  fontSize: 12,
                  letterSpacing: 1,
                  color: Color(0xFF858478),
                ),
              ),
                    ],
        );
      },
    ),
  ),
    );
  }
}
